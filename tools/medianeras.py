"""Audit fronts against their measured plots. Run after a new map bake.
python tools/medianeras.py [--write]   (Shapely >= 2.0)
"""
import json
import sys
from pathlib import Path

import numpy as np
from shapely import Point, Polygon, STRtree

DATA = Path(__file__).resolve().parents[1] / "godot/data"
# Front edges reviewed on the ground plan, in ring order (the reverse of
# house-local X). Never snap every inset: some houses have gardens or porches.
FRONTS = {
    "constitucion_34": 1, "paz_50": 0, "paz_52": 0, "paz_54": 0,
    "paz_56": 2, "ctol_41b": 2,
}
# The inside of the wall and the store facing the yard, and the party
# wall shared by the two houses on Constitucion. No automatic street here.
PRIVATE = {"sancho_9": 1, "constitucion_34": 0}


def yard_back(h, entry, spec):
    # Only the small purpose-built strips ("deep" in calles.json). Never
    # infer an enclosure from depth alone, nor replace a designed side.
    if (entry.get("rc") or not 0.61 <= entry.get("deep", 0) <= 1.4
            or h["h"] > 3.1 or not spec or '"obra"' in spec or '"lado ' in spec):
        return None
    normal = np.array(h["u"])[::-1] * [-1, 1]
    for e in h["pieces"][0]["edges"]:
        if e[5] and not e[4] and np.linalg.norm(np.subtract(e[:2], e[2:4])) >= 3:
            if max((np.array(e[:4]).reshape(2, 2) - h["o"]) @ normal) < -0.61:
                return e[:4]
    return None


def exposed(edge, house, blocks):
    # A missing return is visible from the street if there is pavement or
    # walkable ground on its outside but a solid block on its inside. Probe
    # twice near the front corner, past the 5 cm outline buffer.
    if not edge[4]:
        return False
    a, b = np.array(edge[:4]).reshape(2, 2)
    length = np.linalg.norm(b - a)
    if length < 0.65:
        return False
    outside = (b - a)[::-1] * [1, -1] / length
    u = np.array(house["u"])
    if abs((b - a) @ u) > 0.6 * length:
        return False
    normal = u[::-1] * [-1, 1]
    if abs((a - house["o"]) @ normal) > abs((b - house["o"]) @ normal):
        a, b = b, a
    if abs((a - house["o"]) @ normal) > 0.11:
        return False
    for d in (0.25, 0.53):
        p = a + d * (b - a) / length
        if not len(blocks.query(Point(p - 0.22 * outside), predicate="within")):
            return False
        if len(blocks.query(Point(p + 0.22 * outside), predicate="within")):
            return False
    return True


# At these two corners the outline pinches back on itself. The Godot
# triangulator needs two simple roofs. Keep the original flags on each
# wall, snapping the 6 cm crossover on mh_2b to the common corner.
def split_plot(h, start, end):
    piece = h["pieces"][0]
    edges = piece["edges"]
    assert np.linalg.norm(np.subtract(edges[start][:2], edges[end][:2])) < 0.07
    parts = []
    for loop in [edges[start:end], edges[end:] + edges[:start]]:
        ring = [e[:2] for e in loop]
        assert Polygon(ring).is_valid and Polygon(ring).exterior.is_ccw
        walls = [a + b + e[4:] for a, b, e in zip(ring, ring[1:] + ring[:1], loop)]
        parts.append({"ring": sum(ring, []), "edges": walls})
    return {"original": piece["ring"], "parts": parts}


def survey(data):
    blocks = STRtree([Polygon(np.array(q).reshape(-1, 2)) for q in data["outlines"]])
    street = json.loads((Path(__file__).parent / "casas/calles.json").read_bytes())
    lines = (DATA.parent / "scripts/casas_calles.gd").read_text(encoding="utf-8").splitlines()
    specs = {line.split('"')[1]: line for line in lines if line.strip().startswith('"')}
    fixes = {}
    for h in data["houses"]:
        key = h["id"]
        if key == "sancho_s":  # modelled separately ("obra")
            continue
        edges = h["pieces"][0]["edges"]
        fix = {}
        if key == "mh_2b":
            fix["split"] = split_plot(h, 1, 5)
            fix["front"] = fix["split"]["parts"][0]["edges"][3][:4]
        elif key == "pas_4":
            fix["split"] = split_plot(h, 7, 11)
        elif key in FRONTS:
            edge = edges[FRONTS[key]]
            fix["front"] = edge[:4]
        back = yard_back(h, street.get(key, {}), specs.get(key))
        if back:
            fix["private"] = back
        if key in PRIVATE:
            fix["private"] = edges[PRIVATE[key]][:4]
        sides = [e[:4] for p in h["pieces"] for e in p["edges"] if exposed(e, h, blocks)]
        if sides:
            fix["sides"] = sides
        if fix:
            fixes[key] = fix
    assert set(FRONTS) <= fixes.keys() and set(PRIVATE) <= fixes.keys()
    return fixes


if __name__ == "__main__":
    fixes = survey(json.loads((DATA / "map.json").read_bytes()))
    print(len(fixes), "houses,", sum(len(f.get("sides", [])) for f in fixes.values()), "exposed returns,",
          sum("private" in f for f in fixes.values()), "private edges")
    target = DATA / "medianeras.json"
    if "--write" in sys.argv:
        target.write_bytes((json.dumps(fixes, indent=1) + "\n").encode())
    elif fixes != json.loads(target.read_bytes()):
        sys.exit("Survey differs. Review the new lots before replacing the list.")
