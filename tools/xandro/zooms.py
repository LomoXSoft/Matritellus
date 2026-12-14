import sys, json, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hojas
from PIL import Image, ImageDraw, ImageFont
# python tools/xandro/zooms.py DATA.json OUT_DIR  (DATA from: run_tests.py xandro_hojas out=DATA propuestas=tools/xandro/propuestas.json)
D = json.load(open(sys.argv[1], encoding="utf-8")); out = sys.argv[2]
roads, outl = hojas.load_map()
A = {a["id"]: a for a in D["atajos"]}; P = {p["id"]: p for p in D["proposals"]}; R = {r["id"]: r for r in D["routes"]}
cases = [("sol", "rondas", "Atajo del Sol en Las Rondas: ahorra ~65 m"),
         ("clavel", "rondas", "Atajo del Clavel en Las Rondas: ahorra ~25 m"),
         ("pinta", "avenidas", "Atajo de la Pinta en Las Avenidas: ahorra ~20 m"),
         ("sopiss", "avenidas", "Seguros Sopiss en Las Avenidas: casi nada, es espectáculo"),
         ("sanfrancisco", "avenidas", "Atajo de San Francisco en Las Avenidas: ahorra ~55 m"),
         ("bienvenida", "estacion", "Bienvenida en la Estación (al revés): ahorra ~30 m")]
made = []
for at, rid, title in cases:
    ln = A[at]["lane"]; cx = sum(p[0] for p in ln) / len(ln); cz = sum(p[1] for p in ln) / len(ln)
    box = [cx - 140, cz - 140, cx + 140, cz + 140]
    made.append(hojas.sheet(os.path.join(out, "zoom_%s.png" % at), title, "Amarillo: ruta propuesta   ·   Verde: atajo   ·   Rojo: ruta de ahora",
                            [R[rid]], [P[rid]], D["atajos"], roads, outl, box=box, px=760))
ims = [Image.open(m) for m in made]
w = max(i.width for i in ims); h = max(i.height for i in ims)
M = Image.new("RGB", (w * 3, h * 2), (255, 255, 255))
for k, i in enumerate(ims):
    M.paste(i, ((k % 3) * w, (k // 3) * h))
M.save(os.path.join(out, "xandro_atajos_zoom.png")); print(os.path.join(out, "xandro_atajos_zoom.png"))
