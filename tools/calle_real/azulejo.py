"""The panel of nine painted tiles on the tall house of the Calle Real (real_porton.gd): our own drawing of what the
user's photo shows (30 Nov 2026: "Trata de reproducir la imagen de la virgen que hay"): the Virgin in a blue mantle
in a glory of gold among clouds, a shepherd on his knees with his crook, his dog and his sheep, a church on a hill,
all in a border of blue and yellow scrolls. Drawn with flat shapes, no photo in it.
  python tools/calle_real/azulejo.py   ->   godot/assets/calle_real/azulejo_porton.png (512 x 512)"""
import math, os, sys
from PIL import Image, ImageDraw, ImageFilter

S = 2048                      # drawn big, then brought down
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets', 'calle_real', 'azulejo_porton.png')
if len(sys.argv) > 1:
    OUT = sys.argv[1]

img = Image.new('RGB', (S, S), (255, 255, 255))
d = ImageDraw.Draw(img)


def P(x, y):
    return (x * S / 100.0, y * S / 100.0)


def ell(cx, cy, rx, ry, fill, outline=None, w=0):
    d.ellipse([P(cx - rx, cy - ry), P(cx + rx, cy + ry)], fill=fill, outline=outline, width=int(w * S / 100.0))


def poly(pts, fill, outline=None, w=0.0):
    q = [P(x, y) for x, y in pts]
    d.polygon(q, fill=fill)
    if outline:
        d.line(q + [q[0]], fill=outline, width=max(1, int(w * S / 100.0)), joint='curve')


def line(pts, fill, w):
    d.line([P(x, y) for x, y in pts], fill=fill, width=max(1, int(w * S / 100.0)), joint='curve')


INK = (28, 52, 120)           # the dark blue the painter outlines with
SKY0 = (58, 104, 178)
SKY1 = (170, 205, 232)
CLOUD = (244, 242, 236)
CLOUD_S = (196, 208, 226)
GOLD = (236, 178, 44)
GOLD_L = (250, 222, 120)
MANTLE = (40, 84, 170)
MANTLE_L = (84, 130, 206)
DRESS = (242, 234, 210)
SKIN = (232, 190, 160)
GREEN = (86, 132, 124)
GREEN_D = (38, 84, 124)
EARTH = (204, 184, 136)
EARTH_D = (150, 126, 86)
STONE = (214, 196, 160)
WOOL = (240, 238, 230)
WOOL_S = (200, 200, 198)

# ---- the sky
for y in range(S):
    t = y / S
    c = tuple(int(SKY0[k] + (SKY1[k] - SKY0[k]) * min(1.0, t * 1.5)) for k in range(3))
    d.line([(0, y), (S, y)], fill=c)


def cloud(cx, cy, r, n=6, squash=0.7):
    for k in range(n):
        a = math.pi * (1.1 + 0.8 * k / (n - 1))
        ell(cx + math.cos(a) * r * 1.2, cy + math.sin(a) * r * 0.5 + r * 0.25, r * 0.62, r * 0.62 * squash, CLOUD_S)
    for k in range(n):
        a = math.pi * (1.1 + 0.8 * k / (n - 1))
        ell(cx + math.cos(a) * r * 1.1, cy + math.sin(a) * r * 0.5, r * 0.6, r * 0.6 * squash, CLOUD)
    ell(cx, cy + r * 0.1, r * 1.3, r * 0.45, CLOUD)


cloud(15, 44, 7)
cloud(8, 30, 4)

# ---- the far hills and the ground
poly([(0, 62), (12, 56), (26, 60), (40, 64), (60, 70), (100, 66), (100, 100), (0, 100)], (124, 156, 196))
poly([(0, 70), (20, 64), (40, 70), (62, 74), (100, 70), (100, 100), (0, 100)], GREEN)
poly([(0, 84), (30, 80), (55, 86), (100, 82), (100, 100), (0, 100)], EARTH)
poly([(0, 78), (10, 76), (22, 84), (8, 92), (0, 90)], (120, 170, 200))       # water at the left
for (x, y, r) in [(86, 90, 5), (93, 86, 4), (78, 93, 3.5), (70, 95, 3)]:           # rocks at the right
    ell(x, y, r, r * 0.6, STONE, INK, 0.25)
for (x, y, r) in [(60, 90, 3), (97, 78, 4), (4, 96, 4), (52, 96, 3)]:              # bushes
    ell(x, y, r, r * 0.7, GREEN_D)

# ---- the church on its hill
poly([(3, 62), (10, 53), (24, 53), (30, 62)], (128, 162, 168))
poly([(8, 56), (8, 50), (22, 50), (22, 56)], STONE, INK, 0.2)                      # its body
poly([(8, 50), (15, 46.5), (22, 50)], (190, 110, 80), INK, 0.2)                    # its roof
for tx in (9.5, 18.5):                                                           # its two towers
    poly([(tx, 56), (tx, 44), (tx + 3, 44), (tx + 3, 56)], STONE, INK, 0.2)
    poly([(tx - 0.3, 44), (tx + 1.5, 40.5), (tx + 3.3, 44)], (190, 110, 80), INK, 0.2)
    d.rectangle([P(tx + 1.0, 46), P(tx + 2.0, 48.5)], fill=INK)
d.rectangle([P(14.2, 52.5), P(15.8, 56)], fill=INK)

# ---- the trees between the church and the glory
for (x, y, r) in [(30, 50, 6), (36, 44, 5.5), (33, 57, 5), (40, 52, 4.5), (27, 58, 4)]:
    ell(x, y, r, r * 0.85, GREEN_D)
for (x, y, r) in [(29, 48.5, 4), (35.5, 42.5, 3.6), (39.5, 50.8, 3)]:
    ell(x, y, r, r * 0.8, GREEN)
line([(33, 62), (33.5, 68)], (70, 60, 60), 0.9)

# ---- the glory: gold rays behind, clouds round
GX, GY = 63, 40
for k in range(72):
    a = 2 * math.pi * k / 72
    r1 = 25 if k % 2 == 0 else 19
    poly([(GX + math.cos(a - 0.05) * 6, GY + math.sin(a - 0.05) * 6), (GX + math.cos(a) * r1, GY + math.sin(a) * r1 * 1.08),
          (GX + math.cos(a + 0.05) * 6, GY + math.sin(a + 0.05) * 6)], GOLD if k % 2 == 0 else GOLD_L)
ell(GX, GY - 3, 12.5, 13.5, GOLD)
ell(GX, GY - 3, 10.0, 11.0, GOLD_L)
ell(GX, GY - 6, 6.5, 6.5, (255, 240, 180))
for (x, y, r) in [(84, 30, 6), (88, 42, 7), (86, 54, 6), (42, 28, 5), (80, 19, 5), (43, 47, 4.5), (45, 58, 4)]:
    cloud(x, y, r, 5)
# the bank of clouds she stands on
for (x, y, r) in [(48, 64, 6), (58, 67, 7), (70, 67, 7), (80, 63, 6.5), (64, 62, 8)]:
    ell(x, y + 1.2, r, r * 0.62, CLOUD_S)
for (x, y, r) in [(48, 63, 6), (58, 66, 7), (70, 66, 7), (80, 62, 6.5), (64, 61, 8)]:
    ell(x, y, r, r * 0.6, CLOUD)

# ---- the Virgin: the mantle a tall triangle, the dress within, hands joined, a crown
poly([(GX, 27), (GX + 3.6, 31), (GX + 12.5, 58), (GX, 61.5), (GX - 12.5, 58), (GX - 3.6, 31)], MANTLE, INK, 0.3)
poly([(GX + 3.0, 33), (GX + 9.5, 56.5), (GX + 6.5, 58)], MANTLE_L)
poly([(GX - 3.0, 33), (GX - 9.5, 56.5), (GX - 6.5, 58)], MANTLE_L)
poly([(GX, 34), (GX + 5.6, 57.5), (GX, 60), (GX - 5.6, 57.5)], DRESS, INK, 0.2)
for k in range(5):                                                               # gold on the dress
    yy = 42 + k * 3.6
    ww = 1.0 + k * 0.75
    line([(GX - ww, yy), (GX, yy + 1.2), (GX + ww, yy)], GOLD, 0.45)
for (dx, dy) in [(-7.2, 50), (7.2, 50), (-5.4, 43), (5.4, 43), (-8.8, 55.5), (8.8, 55.5), (-4.2, 37), (4.2, 37)]:      # gold on the mantle
    ell(GX + dx, dy, 0.75, 0.75, GOLD)
line([(GX - 12.5, 58), (GX, 61.5), (GX + 12.5, 58)], GOLD, 0.6)
ell(GX, 30.6, 2.5, 3.0, DRESS, INK, 0.2)                                         # the veil round the face
ell(GX, 31.0, 1.75, 2.2, SKIN, INK, 0.15)
line([(GX - 0.8, 30.6), (GX - 0.3, 30.6)], INK, 0.22)
line([(GX + 0.3, 30.6), (GX + 0.8, 30.6)], INK, 0.22)
line([(GX - 0.45, 32.0), (GX + 0.45, 32.0)], (170, 70, 70), 0.22)
poly([(GX - 1.1, 38.6), (GX, 35.2), (GX + 1.1, 38.6)], SKIN, INK, 0.15)            # the hands
poly([(GX - 3.0, 27.6), (GX - 3.4, 23.2), (GX - 1.6, 25.6), (GX, 22.0), (GX + 1.6, 25.6), (GX + 3.4, 23.2), (GX + 3.0, 27.6)], GOLD, (150, 96, 20), 0.2)      # the crown
for (dx, dy) in [(-3.4, 23.2), (0, 22.0), (3.4, 23.2)]:
    ell(GX + dx, dy, 0.6, 0.6, GOLD_L, (150, 96, 20), 0.12)
line([(GX, 22.0), (GX, 19.6)], GOLD, 0.4)
line([(GX - 1.0, 20.5), (GX + 1.0, 20.5)], GOLD, 0.4)


# ---- the sheep
def sheep(x, y, s, flip=1):
    for lx in (-2.6, -1.4, 1.6, 2.8):
        line([(x + lx * s * flip, y + 1.5 * s), (x + lx * s * flip, y + 5.2 * s)], (90, 90, 96), 0.55 * s)
    ell(x, y, 4.6 * s, 2.9 * s, WOOL_S)
    ell(x, y - 0.4 * s, 4.4 * s, 2.7 * s, WOOL, INK, 0.2)
    hx = x + 4.6 * s * flip
    ell(hx, y - 2.2 * s, 1.7 * s, 1.4 * s, WOOL, INK, 0.2)
    ell(hx + 0.9 * s * flip, y - 1.9 * s, 0.9 * s, 0.75 * s, (214, 200, 190), INK, 0.12)
    ell(hx + 0.3 * s * flip, y - 2.5 * s, 0.22 * s, 0.22 * s, INK)


sheep(60, 73, 1.0, 1)
sheep(72, 76, 1.15, -1)
sheep(84, 71, 0.95, -1)
sheep(11, 80, 1.1, 1)

# ---- the shepherd on his knees, looking up, his crook in his hand
SX, SY = 31, 70
poly([(SX - 3.0, SY + 6), (SX + 3.4, SY + 7), (SX + 5.5, SY + 15), (SX + 1.0, SY + 18.5), (SX - 4.8, SY + 18), (SX - 1.0, SY + 13)], (206, 170, 92), INK, 0.25)      # his legs, folded
poly([(SX - 4.8, SY + 18), (SX - 6.2, SY + 21), (SX - 1.2, SY + 21), (SX + 1.0, SY + 18.5)], (120, 80, 50), INK, 0.2)                                          # his boot
poly([(SX - 3.6, SY - 2.4), (SX + 2.6, SY - 2.8), (SX + 4.6, SY + 7.5), (SX - 4.6, SY + 8.5)], (196, 84, 54), INK, 0.25)                                         # his cape
poly([(SX - 3.6, SY - 2.4), (SX - 6.0, SY + 4.0), (SX - 4.6, SY + 8.5)], (160, 60, 44))
line([(SX + 2.2, SY + 0.5), (SX + 6.2, SY - 0.6), (SX + 8.4, SY - 3.4)], (232, 190, 160), 1.3)                                                                  # his arm, up to the crook
ell(SX + 0.4, SY - 5.6, 2.8, 3.0, SKIN, INK, 0.18)                                                                                                             # his head, turned up
poly([(SX - 2.3, SY - 5.4), (SX - 2.0, SY - 8.4), (SX + 1.4, SY - 8.8), (SX + 2.6, SY - 7.0), (SX + 0.4, SY - 7.2), (SX - 1.0, SY - 4.2)], (110, 70, 44), INK, 0.15)    # his hair
ell(SX + 1.5, SY - 6.0, 0.24, 0.24, INK)
CX = SX + 8.6                                                                                                                                                   # the crook
line([(CX, SY + 20), (CX, SY - 9)], (120, 86, 50), 0.7)
d.arc([P(CX - 3.2, SY - 12.6), P(CX, SY - 6.6)], 150, 400, fill=(120, 86, 50), width=int(0.7 * S / 100.0))

# ---- his dog, sitting, looking up
DX, DY = 46, 84
poly([(DX - 3.0, DY + 6), (DX - 2.2, DY - 2.0), (DX + 1.4, DY - 3.2), (DX + 3.2, DY + 6)], WOOL, INK, 0.22)
ell(DX - 1.2, DY + 1.5, 1.6, 2.4, (150, 96, 60))
ell(DX + 0.6, DY - 5.0, 2.3, 2.0, WOOL, INK, 0.2)
poly([(DX - 1.6, DY - 6.0), (DX - 2.6, DY - 3.2), (DX - 0.6, DY - 4.6)], (150, 96, 60), INK, 0.15)
poly([(DX + 2.0, DY - 5.8), (DX + 4.6, DY - 6.6), (DX + 3.0, DY - 4.2)], WOOL, INK, 0.18)
ell(DX + 4.4, DY - 6.4, 0.35, 0.35, INK)
ell(DX + 1.3, DY - 5.6, 0.25, 0.25, INK)
line([(DX - 3.0, DY + 5.4), (DX - 5.6, DY + 3.4)], WOOL, 0.9)

# ---- the border: white, with scrolls of blue and touches of yellow, a blue line each side of it
B = 6.0
frame = Image.new('RGB', (S, S), (246, 244, 238))
fd = ImageDraw.Draw(frame)
mask = Image.new('L', (S, S), 255)
ImageDraw.Draw(mask).rectangle([P(B, B), P(100 - B, 100 - B)], fill=0)
img.paste(frame, (0, 0), mask)
d = ImageDraw.Draw(img)
d.rectangle([P(0.5, 0.5), P(99.5, 99.5)], outline=INK, width=int(0.5 * S / 100.0))
d.rectangle([P(B - 0.5, B - 0.5), P(100 - B + 0.5, 100 - B + 0.5)], outline=INK, width=int(0.5 * S / 100.0))
n = 11
step = (100 - 2 * 1.2) / n
for side in range(4):
    for k in range(n):
        t = 1.2 + (k + 0.5) * step
        c = B / 2.0 + 0.2
        if side == 0:
            cx, cy = t, c
        elif side == 1:
            cx, cy = t, 100 - c
        elif side == 2:
            cx, cy = c, t
        else:
            cx, cy = 100 - c, t
        r = 1.7
        a0 = 200 if k % 2 == 0 else 20
        if side >= 2:
            a0 += 90
        d.arc([P(cx - r * 1.5, cy - r), P(cx + r * 1.5, cy + r)] if side < 2 else [P(cx - r, cy - r * 1.5), P(cx + r, cy + r * 1.5)], a0, a0 + 230, fill=(52, 96, 176), width=int(0.6 * S / 100.0))
        ell(cx, cy, 0.55, 0.55, GOLD)
for (cx, cy) in [(B / 2, B / 2), (100 - B / 2, B / 2), (B / 2, 100 - B / 2), (100 - B / 2, 100 - B / 2)]:
    ell(cx, cy, 1.6, 1.6, (52, 96, 176))
    ell(cx, cy, 0.8, 0.8, GOLD)

# ---- the joints between the nine tiles
for k in (1, 2):
    v = 100.0 * k / 3.0
    d.line([P(v, 0), P(v, 100)], fill=(226, 224, 216), width=int(0.35 * S / 100.0))
    d.line([P(0, v), P(100, v)], fill=(226, 224, 216), width=int(0.35 * S / 100.0))

out = img.resize((512, 512), Image.LANCZOS)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
out.save(OUT)
print('wrote', os.path.normpath(OUT), out.size)
