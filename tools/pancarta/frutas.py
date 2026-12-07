"""The market's fruit and vegetables for the fair banners on Tuesdays (pancarta.gd, the market's look): a heap drawn
here from plain shapes (no picture taken from anywhere), on a clear ground.
The user, 7 Dec 2026, over the real market's poster: «que tenga colores completamente distintos para llamar la
atención, te paso la que suelen usar de verdad» -- the poster is only the model for the colours and the idea.

    python tools/pancarta/frutas.py   ->  godot/assets/pancarta/frutas.png  (then Godot --headless --path godot --import)
"""
import math, os
from PIL import Image, ImageDraw, ImageFilter

S = 4                                  # drawn this much bigger, then shrunk (smooth edges)
W, H = 512 * S, 256 * S
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'godot', 'assets', 'pancarta', 'frutas.png')
LINE = (40, 36, 30, 255)
img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

def P(x, y):
    return (x * S, y * S)

def ell(cx, cy, rx, ry, fill, w=3):
    d.ellipse([P(cx - rx, cy - ry), P(cx + rx, cy + ry)], fill=fill, outline=LINE, width=w * S)

def poly(pts, fill, w=3):
    d.polygon([P(x, y) for x, y in pts], fill=fill, outline=LINE, width=w * S)

# lettuce behind, a few leaves
for cx, cy, r in [(330, 120, 62), (380, 100, 58), (430, 125, 56), (300, 150, 50)]:
    ell(cx, cy, r, r * 0.85, (92, 160, 64, 255))
    d.line([P(cx, cy + r * 0.6), P(cx - r * 0.2, cy - r * 0.5)], fill=(190, 225, 150, 255), width=3 * S)
# the watermelon, a slice standing
d.pieslice([P(30, 40), P(250, 260)], 180, 360, fill=(46, 120, 52, 255), outline=LINE, width=3 * S)
d.pieslice([P(44, 54), P(236, 246)], 180, 360, fill=(240, 240, 200, 255))
d.pieslice([P(52, 62), P(228, 238)], 180, 360, fill=(222, 52, 58, 255))
d.line([P(32, 150), P(248, 150)], fill=LINE, width=3 * S)
for k in range(9):
    a = math.radians(200 + k * 17.5)
    r = 60 + (k % 3) * 12
    x, y = 140 + math.cos(a) * r, 150 + math.sin(a) * r
    d.ellipse([P(x - 4, y - 6), P(x + 4, y + 6)], fill=(30, 26, 22, 255))
# the banana, a crescent along the foot
outer = [(60 + 220 * t, 168 + 62 * math.sin(math.pi * t)) for t in [i / 20 for i in range(21)]]
inner = [(60 + 220 * t, 168 + 34 * math.sin(math.pi * t)) for t in [i / 20 for i in range(20, -1, -1)]]
poly(outer + inner, (250, 210, 60, 255))
d.line([P(58, 166), P(46, 156)], fill=(110, 90, 40, 255), width=7 * S)
# the pepper
poly([(300, 150), (360, 140), (392, 170), (386, 236), (352, 250), (318, 244), (296, 210)], (210, 40, 36, 255))
d.line([P(345, 140), P(352, 112)], fill=(60, 120, 50, 255), width=8 * S)
# the tomato
ell(250, 196, 58, 52, (230, 60, 44, 255))
for k in range(5):
    a = math.radians(-90 + k * 72)
    poly([(250, 146), (250 + math.cos(a) * 26, 150 + math.sin(a) * 14), (250 + math.cos(a + 0.6) * 10, 150 + math.sin(a + 0.6) * 6)], (70, 130, 50, 255), 2)
d.ellipse([P(222, 168), P(240, 184)], fill=(255, 170, 150, 200))
# the kiwi and the carrot in front, right
ell(440, 214, 44, 38, (120, 88, 52, 255))
ell(470, 206, 30, 30, (130, 190, 60, 255))
ell(470, 206, 9, 9, (240, 240, 210, 255), 1)
poly([(380, 250), (470, 170), (490, 190), (392, 254)], (240, 120, 40, 255))
for k in range(4):
    d.line([P(404 + k * 20, 236 - k * 18), P(412 + k * 20, 244 - k * 18)], fill=(170, 80, 30, 255), width=2 * S)
for k in range(3):
    d.line([P(480, 178), P(474 + 8 * k, 146 - 4 * k)], fill=(70, 140, 50, 255), width=5 * S)
img = img.resize((512, 256), Image.LANCZOS)
img.save(OUT)
print('frutas.png', img.size)
