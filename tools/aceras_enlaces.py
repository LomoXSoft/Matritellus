"""Fill small, enclosed gaps between the kerbs, existing slabs and block outlines.

On Windows, run from the project root after changes to map.json or casas.gd:
    python tools/run_tests.py aceras aceras-base cache-casas --headless
    python tools/aceras_enlaces.py --write
Without --write this checks the committed geometry. Requires NumPy and Shapely 2.1+.
"""
import json
import os
import sys
from itertools import pairwise
from pathlib import Path

import numpy as np
import suelos_bits
from shapely import (Point, Polygon, STRtree, area, box, constrained_delaunay_triangles,
                     get_parts, points, polygons, union_all)

DATA = Path(__file__).resolve().parents[1] / "godot/data"
OUT = DATA / "aceras_enlaces.json"


def polygon(row):
    return Polygon(list(zip(*[iter(row)] * 2))).buffer(0)


def ribbons(data, kind, extra):
    """Match the octagonal ends and widths of world.gd _ribbon."""
    nodes = [complex(*p) for p in zip(*[iter(data["nodes"])] * 2)]
    shapes, ends = [], {}
    for road in data["roads"]:
        if road["k"] != kind:
            continue
        hw = (road["w"] + extra) * 0.5
        for i in road["p"]:
            ends[i] = max(hw, ends.get(i, 0))
        for i, j in pairwise(road["p"]):
            a, b = nodes[i], nodes[j]
            if abs(a - b) < 0.01:
                continue
            n = 1j * (b-a) / abs(b-a) * hw
            shapes.append(Polygon([(p.real, p.imag) for p in (a+n, b+n, b-n, a-n)]))
    return shapes + [Point(nodes[i].real, nodes[i].imag).buffer(w, quad_segs=2) for i, w in ends.items()]


def nearby(tree, p, distance):
    return tree.query(p, predicate="dwithin", distance=distance)


def share(tree, p):
    nearby_edges = tree.geometries[nearby(tree, p, 0.05)]
    return p.boundary.intersection(union_all(nearby_edges).buffer(0.03)).length / p.length


def build():
    data = json.loads((DATA / "map.json").read_text(encoding="utf-8"))
    src = Path(os.environ["APPDATA"]) / "Godot/app_userdata/Matritellus/aceras_base.bin"
    slabs = polygons(np.fromfile(src, dtype="<f4").reshape(-1, 3, 2))
    if not len(slabs):
        raise ValueError("Missing house slabs. Run aceras aceras-base cache-casas first.")
    streets = ribbons(data, 0, 3.2)
    blocks = [polygon(r) for r in data["outlines"] if len(r) >= 6]
    paved = union_all(streets + blocks + list(slabs[area(slabs) > 0.0001]), grid_size=0.005)
    roads, walls = STRtree(streets), STRtree(blocks)
    floors = json.loads((DATA / "aceras_suelos.json").read_text(encoding="utf-8"))
    handmade = STRtree(points((np.array(suelos_bits.squares(floors)) + 0.5) * floors["cell"]))
    protected = ribbons(data, 1, 0.2) + ribbons(data, 2, 0)
    protected += [polygon(a["p"]) for a in data["areas"] if a["k"] in (0, 1, 2, 5) and len(a["p"]) >= 6]
    # The setbacks of the terraced houses, gardens on Sierras, a walled
    # courtyard on La Paz and the handmade corners of the pedestrian area.
    protected += [box(-880, -490, -780, -390), box(-120, -72, -115, -65), box(-452, 279, -393, 356),
                  box(-490, -469, -479, -463),  # yard behind the ochre gate on Sancho Panza
                  box(407, 316, 419, 329), box(-145, -14, -133, -4), box(-30, 15, -17, 26)]
    # Do not lay a new patch where the back of a yard wall used to
    # produce a second pavement. Ring edges have the yard on their right.
    for fix in json.loads((DATA / "medianeras.json").read_bytes()).values():
        if "private" in fix:
            a, b = np.array(fix["private"]).reshape(2, 2)
            v = (b - a) / np.linalg.norm(b - a)
            n = v[::-1] * [1, -1]
            a, b = a + 0.1 * v, b - 0.1 * v
            protected.append(Polygon([a, b, b + 2.5 * n, a + 2.5 * n]))
    keep = STRtree(protected)
    # Wider forecourts and triangles checked from the game's street views.
    reviewed = [Point(*p) for p in [(475, 144), (-808, -528), (324, 346), (832, -91),
                                     (-176, -609), (25, -528.3), (875, 218)]]

    def fits(p):
        if not p.is_valid or p.area < 0.15 or p.area > 300 or p.buffer(-0.055).is_empty:
            return False
        if len(nearby(keep, p, 0.03)) or not len(nearby(roads, p, 0.05)):
            return False
        if len(nearby(handmade, p, 0)) * floors["cell"]**2 > p.area * 0.2:
            return False
        if any(p.distance(q) < 0.4 for q in reviewed):
            return True
        if not len(nearby(walls, p, 1.0)) or p.area > 85 or not p.buffer(-2.2).is_empty:
            return False
        edge = share(roads, p)
        if edge < 0.16 or (edge < (0.24 if p.area <= 14 else 0.32) and (p.area > 5 or share(walls, p) < 0.2)):
            return False
        if p.area > 12 and share(walls, p) < 0.04:
            return False
        return all(len(nearby(roads, Point(v), 5)) for v in p.exterior.coords)

    patches = []
    for part in get_parts(paved):
        if part.geom_type == "Polygon":
            for ring in part.interiors:
                p = Polygon(ring)
                if fits(p):
                    patches.append(p)
    # Clip surveyed aprons to the actual edge of the road ribbon, walls
    # and existing house paving. Keep the plot behind each front bare.
    for corners in [[(443.44, 153.97), (461.41, 158.56), (462, 155), (444, 152)],
                    [(850.84, 214.52), (867.29, 213.91), (868, 226), (848, 223)],
                    # Los Arcos: blue plinths, then the line joining 34 to 40.
                    [(100.3, 279.7), (107, 278.9), (108, 298.5), (102.4, 298.9)],
                    [(104.5, 311), (109.3, 310), (111.2, 323), (106.45, 323.4)]]:
        patches.extend(p for p in get_parts(Polygon(corners).difference(paved)) if p.area > 0.1)
    # Arroyuelo Medio / Toledo. Carry the landing over the lower 1.6 m
    # ribbon to the asphalt so the 6 cm step falls at the kerb, not in
    # the middle of the pavement. Ends under the bottom stair riser.
    landing = Polygon([(-165.77, -184.52), (-161.79, -192.16), (-161.64, -192.42),
                       (-152.792, -193.525), (-152.562, -191.403),
                       (-158.675, -179.323), (-165.82, -184.455)])
    patches.append(landing)
    # Keep islands inside the gaps clear. Round to mm, then triangulate
    # offline, avoiding a polygon union or a scan of all houses at boot.
    mesh = []
    total = 0
    for p in sorted(patches, key=lambda g: g.bounds):
        q = p if p is landing else p.difference(paved)
        if q.area < 0.1:
            continue
        if len(nearby(keep, q, 0)):
            raise ValueError(f"Touches a protected area {q.bounds}")
        faces = []
        for tri in get_parts(constrained_delaunay_triangles(q)):
            if tri.area > 0.00001:
                # Match _ribbon in XZ, including faces that _drape does not split.
                ring = tri.exterior
                vertices = ring.coords[:3]
                if not ring.is_ccw:
                    vertices.reverse()
                faces.extend(round(c, 3) for xy in vertices for c in xy)
        if faces:
            mesh.append(faces)
            total += q.area
    # Validate the actual rounded triangles, including the manual pieces.
    triangles = polygons(np.concatenate(mesh).reshape(-1, 3, 2))
    surface = union_all(triangles)
    if abs(surface.area - sum(area(triangles))) > 0.001 or abs(surface.area - total) > 0.1:
        raise ValueError("Overlapping infill or a hole left during triangulation")
    if len(nearby(STRtree(ribbons(data, 0, 0)), surface, 0)):
        raise ValueError("Infill touches asphalt")
    if not surface.contains(Point(467, 142)) or not surface.contains(Point(858, 220)):
        raise ValueError("Missing frontage on Santa Ana")
    for x, z in [(105, 289), (108, 316), (-160, -188), (-159, -181)]:
        if not surface.contains(Point(x, z)):
            raise ValueError(f"Missing paving at {(x, z)}")
    print(f"{len(mesh)} patches, {total:.1f} m2, {sum(map(len, mesh))//6} triangles")
    return mesh


if __name__ == "__main__":
    result = build()
    if "--write" in sys.argv:
        OUT.write_bytes(("[\n" + ",\n".join(json.dumps(row, separators=(",", ":")) for row in result) + "\n]\n").encode())
    elif result != json.loads(OUT.read_text(encoding="utf-8")):
        raise SystemExit("Pavement geometry changed. Review before writing.")
    else:
        print("ACERAS ENLACES OK")
