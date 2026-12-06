"""The mural on the low wall behind the west play area of the Calle de las Viñas (vinas_parque.gd): our own drawing,
in a child's way -- the sky, the fields of La Mancha, windmills on a hill, saffron flowers along the foot, the sun, birds,
a kite. (The real wall has children's paintings of its own; this copies none of them.)

    python tools/vinas_parque/mural.py        -> godot/assets/vinas_parque/mural.png  (then Godot --import)
"""
import math, os, random
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'godot', 'assets', 'vinas_parque', 'mural.png')
W, H = 2560, 160                        # 32 m x 2 m at 80 px a metre
random.seed(20261205)
im = Image.new('RGB', (W, H), (168, 214, 236))
d = ImageDraw.Draw(im)
for y in range(H):                      # the sky, paler down to the fields
    t = y / H
    d.line([(0, y), (W, y)], fill=(int(150 + 60 * t), int(200 + 35 * t), int(232 + 12 * t)))
# clouds
for k in range(14):
    cx, cy = random.randint(40, W - 40), random.randint(12, 48)
    for j in range(4):
        r = random.randint(10, 18)
        d.ellipse([cx + j * 16 - r, cy - r + (j % 2) * 4, cx + j * 16 + r, cy + r], fill=(250, 250, 252))
# the sun
d.ellipse([300, 14, 352, 66], fill=(250, 206, 70))
for a in range(12):
    an = a * math.pi / 6
    d.line([(326 + 32 * math.cos(an), 40 + 32 * math.sin(an)), (326 + 44 * math.cos(an), 40 + 44 * math.sin(an))], fill=(250, 190, 60), width=4)
# the fields: rolling bands of ochre, green and brown
cols = [(196, 160, 86), (120, 158, 72), (176, 128, 80), (206, 178, 100), (98, 140, 64)]
for b in range(5):
    base = 92 + b * 13
    pts = [(0, H)]
    for x in range(0, W + 40, 40):
        pts.append((x, base + 7 * math.sin(x / (170 + 30 * b) + b)))
    pts.append((W, H))
    d.polygon(pts, fill=cols[b])
# a row of vines on one band
for x in range(30, W, 26):
    yy = 128 + 7 * math.sin(x / 230 + 2)
    d.ellipse([x - 5, yy - 4, x + 5, yy + 4], fill=(70, 110, 50))
# windmills on the hill
for mx in (620, 760, 900, 1820, 1960):
    top = 52 + (mx % 3) * 4
    d.polygon([(mx - 16, 104), (mx + 16, 104), (mx + 11, top), (mx - 11, top)], fill=(246, 244, 238), outline=(90, 90, 90))
    d.polygon([(mx - 14, top + 2), (mx + 14, top + 2), (mx, top - 14)], fill=(60, 62, 70))
    d.rectangle([mx - 3, 88, mx + 3, 104], fill=(80, 60, 40))
    for a in range(4):
        an = math.radians(25 + a * 90)
        d.line([(mx, top + 2), (mx + 34 * math.cos(an), top + 2 + 34 * math.sin(an))], fill=(70, 60, 50), width=3)
        px, py = mx + 30 * math.cos(an), top + 2 + 30 * math.sin(an)
        d.line([(mx + 10 * math.cos(an), top + 2 + 10 * math.sin(an)), (px, py)], fill=(230, 226, 214), width=7)
# birds
for k in range(18):
    bx, by = random.randint(20, W - 20), random.randint(10, 60)
    d.line([(bx - 7, by - 3), (bx, by), (bx + 7, by - 3)], fill=(50, 50, 60), width=2)
# a kite with its tail
kx, ky = 1400, 30
d.polygon([(kx, ky - 16), (kx + 12, ky), (kx, ky + 18), (kx - 12, ky)], fill=(230, 60, 60), outline=(60, 30, 30))
for j in range(8):
    d.line([(kx + j * 6, ky + 18 + j * 5), (kx + j * 6 + 6, ky + 18 + j * 5 + 5)], fill=(60, 60, 60), width=2)
# saffron flowers along the foot
for x in range(10, W, 14):
    y = H - 6 - random.randint(0, 8)
    d.line([(x, H), (x, y + 6)], fill=(70, 120, 50), width=2)
    for a in range(6):
        an = a * math.pi / 3
        d.ellipse([x + 5 * math.cos(an) - 4, y + 5 * math.sin(an) - 4, x + 5 * math.cos(an) + 4, y + 5 * math.sin(an) + 4], fill=(150, 100, 200))
    d.line([(x, y), (x + 2, y - 5)], fill=(220, 40, 30), width=2)
# a dark foot (the splashes of the pavement)
d.rectangle([0, H - 3, W, H], fill=(110, 110, 112))
os.makedirs(os.path.dirname(OUT), exist_ok=True)
im.save(OUT)
print(OUT, im.size)
