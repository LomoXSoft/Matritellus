"""Sheets for redesigning Xandro's street races around the shortcuts (the user, 14 Dec 2026: «Sí, las hojas»).

    python tools/xandro/hojas.py DATA.json [OUT_DIR]

DATA.json comes from the game: tools/run_tests.py xandro_hojas out=DATA.json [propuestas=PROPOSALS.json]
(godot/scripts/xandro_hojas.gd builds every route with xandro.gd's own build_route). One PNG per route, north up:
the streets and buildings of godot/data/map.json, the route as it is (red, its start and checkpoints), the proposal
with the same id if there is one (yellow), and the seven shortcuts (green lanes, their gates as white bars).
A last sheet, xandro_hoja_todas.png, has every route on the whole town.
"""
import json, math, os, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MAP = os.path.join(ROOT, "godot", "data", "map.json")
FONT = "C:/Windows/Fonts/arial.ttf"
FONT_B = "C:/Windows/Fonts/arialbd.ttf"
NAMES = {"clavel": "Clavel", "sanfrancisco": "San Francisco", "pinta": "Pinta", "plata": "Plata", "sopiss": "Sopiss",
         "sol": "Sol", "bienvenida": "Bienvenida"}
RED, YEL, GRN = (214, 40, 40), (255, 196, 0), (30, 170, 70)


def load_map():
    d = json.load(open(MAP, encoding="utf-8"))
    f = d["nodes"]
    nodes = [(f[i], f[i + 1]) for i in range(0, len(f), 2)]
    roads = [(r, [nodes[i] for i in r["p"]]) for r in d["roads"]]
    outl = [[(o[i], o[i + 1]) for i in range(0, len(o), 2)] for o in d["outlines"]]
    return roads, outl


def sheet(path, title, lines, routes, props, atajos, roads, outl, box=None, px=1700):
    pts = [p for r in routes + props for p in r["pts"]]
    if box is None:
        xs = [p[0] for p in pts]; zs = [p[1] for p in pts]
        box = [min(xs) - 60, min(zs) - 60, max(xs) + 60, max(zs) + 60]
    x0, z0, x1, z1 = box
    s = px / max(x1 - x0, z1 - z0)
    W, H = int((x1 - x0) * s) + 1, int((z1 - z0) * s) + 70
    im = Image.new("RGB", (W, H), (246, 242, 232))
    dr = ImageDraw.Draw(im)
    T = lambda p: ((p[0] - x0) * s, (p[1] - z0) * s + 70)
    for o in outl:
        if len(o) > 2 and any(x0 - 50 < q[0] < x1 + 50 and z0 - 50 < q[1] < z1 + 50 for q in o):
            dr.polygon([T(q) for q in o], fill=(222, 214, 200))
    for r, ps in roads:
        if len(ps) < 2 or not any(x0 - 100 < q[0] < x1 + 100 and z0 - 100 < q[1] < z1 + 100 for q in ps):
            continue
        col = (190, 160, 120) if r["k"] == 1 else (170, 170, 170) if r["k"] == 2 else (120, 120, 128)
        dr.line([T(q) for q in ps], fill=col, width=max(1, int(r["w"] * s)))
    f12 = ImageFont.truetype(FONT, max(12, int(px / 120)))
    fb = ImageFont.truetype(FONT_B, max(14, int(px / 90)))
    # street names (once each, at a long stretch's middle)
    seen = set()
    for r, ps in sorted(roads, key=lambda t: -len(t[1])):
        n = r.get("n") or ""
        if not n or n in seen or len(ps) < 2:
            continue
        mid = ps[len(ps) // 2]
        if not (x0 < mid[0] < x1 and z0 < mid[1] < z1):
            continue
        seen.add(n)
        x, y = T(mid)
        dr.text((x + 3, y + 3), n.replace("Calle de ", "C/ ").replace("Calle del ", "C/ ").replace("Avenida de la ", "Av. "), fill=(70, 70, 80), font=f12)
    for a in atajos:
        if len(a["lane"]) > 1:
            dr.line([T(q) for q in a["lane"]], fill=GRN, width=max(4, int(4.6 * s)))
        for g in a["gates"]:
            x, y = T(g)
            dr.rectangle([x - 5, y - 5, x + 5, y + 5], fill=(255, 255, 255), outline=GRN, width=2)
        if a["lane"]:
            x, y = T(a["lane"][len(a["lane"]) // 2])
            dr.text((x + 8, y - 22), "ATAJO " + NAMES.get(a["id"], a["id"]), fill=(10, 110, 40), font=fb)

    def route(r, col, w):
        q = [T(p) for p in r["pts"]]
        if r.get("closed") and q:
            q = q + [q[0]]
        dr.line(q, fill=col, width=w, joint="curve")
        for k in range(8, len(q) - 1, 9):            # arrows along it
            (ax, ay), (bx, by) = q[k - 1], q[k]
            L = math.hypot(bx - ax, by - ay) or 1
            ux, uy = (bx - ax) / L, (by - ay) / L
            dr.polygon([(bx + ux * 9, by + uy * 9), (bx - uy * 7, by + ux * 7), (bx + uy * 7, by - ux * 7)], fill=col)
        for sh in r.get("short", []):
            dr.line([T(p) for p in sh["pts"]], fill=col, width=max(2, w // 2))
        if r.get("jump"):
            x, y = T(r["jump"])
            dr.ellipse([x - 9, y - 9, x + 9, y + 9], outline=col, width=3)
        if q:
            dr.ellipse([q[0][0] - 10, q[0][1] - 10, q[0][0] + 10, q[0][1] + 10], fill=col, outline=(0, 0, 0), width=2)
            dr.rectangle([q[-1][0] - 8, q[-1][1] - 8, q[-1][0] + 8, q[-1][1] + 8], fill=(0, 0, 0), outline=col, width=3)

    for r in routes:
        route(r, RED, 6)
    for r in props:
        route(r, YEL, 5)
    dr.rectangle([0, 0, W, 66], fill=(30, 26, 40))
    dr.text((14, 8), title, fill=(255, 255, 255), font=ImageFont.truetype(FONT_B, 26))
    dr.text((14, 40), lines, fill=(220, 220, 220), font=f12)
    # north and a 100 m bar
    dr.text((W - 40, 76), "N", fill=(0, 0, 0), font=fb)
    dr.line([(W - 32, 120), (W - 32, 96)], fill=(0, 0, 0), width=3)
    dr.line([(20, H - 20), (20 + 100 * s, H - 20)], fill=(0, 0, 0), width=4)
    dr.text((20, H - 44), "100 m", fill=(0, 0, 0), font=f12)
    im.save(path)
    return path


def main():
    data = json.load(open(sys.argv[1], encoding="utf-8"))
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "godot", "shots")
    os.makedirs(out, exist_ok=True)
    roads, outl = load_map()
    props = {p["id"]: p for p in data.get("proposals", [])}
    made = []
    for r in data["routes"]:
        p = props.get(r["id"])
        leg = "Rojo: como está, %.0f m%s" % (r["len"], " x %d vueltas" % r["laps"] if r["laps"] > 1 else "")
        if p:
            leg += "   ·   Amarillo: propuesta, %.0f m" % p["len"]
        leg += "   ·   Verde: atajos (cuadros blancos: portones)   ·   círculo: salida, cuadro negro: meta"
        made.append(sheet(os.path.join(out, "xandro_hoja_%s.png" % r["id"]), r["name"], leg, [r], [p] if p else [], data["atajos"], roads, outl))
    for p in data.get("proposals", []):
        if p["id"] not in {r["id"] for r in data["routes"]}:
            made.append(sheet(os.path.join(out, "xandro_hoja_%s.png" % p["id"]), p["name"] + " (nueva)", "Amarillo: propuesta, %.0f m   ·   Verde: atajos" % p["len"],
                              [], [p], data["atajos"], roads, outl))
    allp = [q for r in data["routes"] for q in r["pts"]]
    xs = [q[0] for q in allp]; zs = [q[1] for q in allp]
    made.append(sheet(os.path.join(out, "xandro_hoja_todas.png"), "Las carreras del Xandro y los atajos", "Rojo: las rutas como están   ·   Amarillo: propuestas   ·   Verde: atajos",
                      data["routes"], data.get("proposals", []), data["atajos"], roads, outl, box=[min(xs) - 80, min(zs) - 80, max(xs) + 80, max(zs) + 80], px=2000))
    for m in made:
        print(m)


if __name__ == "__main__":
    main()
