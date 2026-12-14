# Mockup of «el viaje en el mapa»: the loading board of a trip between towns, as a map painted on the menu's wall.
import math, random, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

S = 2                                   # supersampling
W, H = 1400, 636
FONT = "X:/MatritellusGPT/godot/assets/fuentes/KaushanScript-Regular.ttf"
INK, LIME, ANIL, ALMAGRE, MUTED = "#2a221c", "#f8f5ec", "#3f5fae", "#b0452a", "#7a6a58"
TEJA = ["#c8623a", "#d27445", "#b9552f", "#cf6a3c"]
OUT = sys.argv[1]

def f(px): return ImageFont.truetype(FONT, int(px * S))
def P(x, y): return (x * S, y * S)

def catmull(pts, n=40):
    out = []
    p = [pts[0]] + pts + [pts[-1]]
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1], p[i], p[i + 1], p[i + 2]
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * ((2 * b[j]) + (-a[j] + c[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (-a[j] + 3 * b[j] - 3 * c[j] + d[j]) * t ** 3) for j in (0, 1)))
    out.append(pts[-1])
    return out

# the road, from Camuñas (right) to Madridejos (left): the way back, the long load
ROAD = catmull([(1040, 442), (975, 456), (890, 400), (790, 428), (700, 352), (590, 296), (480, 330), (388, 288)])
LEN = [0.0]
for i in range(1, len(ROAD)):
    LEN.append(LEN[-1] + math.dist(ROAD[i - 1], ROAD[i]))
def at(t):
    d = max(0.0, min(1.0, t)) * LEN[-1]
    for i in range(1, len(ROAD)):
        if LEN[i] >= d:
            u = (d - LEN[i - 1]) / max(1e-6, LEN[i] - LEN[i - 1])
            a, b = ROAD[i - 1], ROAD[i]
            return (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u), math.atan2(b[1] - a[1], b[0] - a[0])
    return ROAD[-1], 0.0

def wall():
    random.seed(7)
    im = Image.new("RGB", (W * S, H * S), LIME)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(2600):                                   # the whitewash: faint blotches
        x, y, r = random.uniform(0, W), random.uniform(0, H), random.uniform(6, 60)
        c = random.choice([(255, 255, 255, 16), (214, 202, 178, 9), (190, 176, 150, 6)])
        d.ellipse([*P(x - r, y - r * 0.6), *P(x + r, y + r * 0.6)], fill=c)
    im = im.filter(ImageFilter.GaussianBlur(3 * S))
    d = ImageDraw.Draw(im, "RGBA")
    # cracks
    for (x, y, way) in [(96, 70, 1), (1300, 96, -1), (1010, 520, 1), (1250, 300, 1)]:
        pts = [(x, y)]
        for k in range(7):
            x += random.uniform(2, 9) * way * (1 if k % 3 else -1)
            y += random.uniform(8, 15)
            pts.append((x, y))
        d.line([P(*p) for p in pts], fill=(42, 34, 28, 150), width=S)
        d.line([P(*pts[3]), P(pts[3][0] + 14 * way, pts[3][1] + 9)], fill=(42, 34, 28, 120), width=S)
    # bricks showing through
    for (bx, by, rows) in [(170, 470, 3), (1228, 150, 3), (60, 250, 2), (1330, 505, 2)]:
        for r in range(rows):
            for c in range(3 if (r + rows) % 2 else 4):
                x0 = bx + c * 21 + (10 if r % 2 else 0) + random.uniform(-1, 1)
                y0 = by + r * 11
                if random.random() < 0.85:
                    d.rounded_rectangle([*P(x0, y0), *P(x0 + 19, y0 + 9)], radius=S, fill=random.choice(["#b5523a", "#c26245", "#a9482f"]))
    # the indigo dado
    d.rectangle([*P(0, H - 58), *P(W, H)], fill=ANIL)
    d.rectangle([*P(0, H - 58), *P(W, H - 54)], fill="#35519a")
    for x in range(30, W, 118):
        d.rounded_rectangle([*P(x + (x * 7) % 40, H - 30 - (x % 3) * 6), *P(x + (x * 7) % 40 + 16, H - 27 - (x % 3) * 6)], radius=S, fill=(210, 220, 245, 190))
    # the eaves: a row of tiles
    for i, x in enumerate(range(-6, W + 20, 26)):
        col = TEJA[(i * 5 + i // 3) % 4]
        d.ellipse([*P(x, -14 + (i % 2) * 2), *P(x + 30, 20 + (i % 2) * 2)], fill=col, outline="#8f3f22", width=S)
    d.rectangle([*P(0, 0), *P(W, 3)], fill="#8f3f22")
    return im

def stroke(d, pts, col, w):
    d.line([P(*p) for p in pts], fill=col, width=int(w * S), joint="curve")
    r = w * S / 2
    for p in (pts[0], pts[-1]):
        d.ellipse([p[0] * S - r, p[1] * S - r, p[0] * S + r, p[1] * S + r], fill=col)

def house(d, x, y, w, h, wallc="#efe6d2"):
    d.rectangle([*P(x, y - h), *P(x + w, y)], fill=wallc, outline=INK, width=S)
    d.polygon([P(x - 3, y - h), P(x + w + 3, y - h), P(x + w - 2, y - h - 8), P(x + 2, y - h - 8)], fill=TEJA[0], outline=INK)
    d.rectangle([*P(x + w * 0.38, y - 9), *P(x + w * 0.62, y)], fill="#5a4a3a")
    if w > 20:
        d.rectangle([*P(x + 4, y - h + 5), *P(x + 9, y - h + 11)], fill="#5b6f95")

def madridejos(d, x, y):
    for (dx, w, h) in [(-58, 24, 20), (-32, 20, 27), (14, 26, 22), (42, 22, 17), (-84, 20, 15)]:
        house(d, x + dx, y, w, h)
    # the parish church's brick tower, slate spire
    d.rectangle([*P(x - 10, y - 66), *P(x + 10, y)], fill="#c98a5a", outline=INK, width=S)
    d.rectangle([*P(x - 12, y - 70), *P(x + 12, y - 64)], fill="#d79a68", outline=INK, width=S)
    for wy in (y - 58, y - 44):
        d.rounded_rectangle([*P(x - 4, wy), *P(x + 4, wy + 9)], radius=3 * S, fill="#3a2a22")
    d.polygon([P(x - 10, y - 70), P(x + 10, y - 70), P(x, y - 98)], fill="#4a4f5c", outline=INK)
    d.line([P(x, y - 98), P(x, y - 106)], fill=INK, width=S)
    d.line([P(x - 3, y - 103), P(x + 3, y - 103)], fill=INK, width=S)

def camunas(d, x, y):
    for (dx, w, h) in [(-52, 22, 18), (-28, 20, 22), (14, 24, 19), (40, 20, 15)]:
        house(d, x + dx, y, w, h, "#f3efe4")
        d.rectangle([*P(x + dx, y - 5), *P(x + dx + w, y)], fill=ANIL)          # (the indigo skirting of its houses)
    # the Reloj: a whitewashed clock tower with a little belfry
    d.rectangle([*P(x - 9, y - 54), *P(x + 9, y)], fill="#f6f2e8", outline=INK, width=S)
    d.ellipse([*P(x - 6, y - 48), *P(x + 6, y - 36)], fill="#fffdf6", outline=INK, width=S)
    d.line([P(x, y - 42), P(x, y - 46)], fill=INK, width=S)
    d.line([P(x, y - 42), P(x + 3, y - 41)], fill=INK, width=S)
    d.rectangle([*P(x - 6, y - 66), *P(x + 6, y - 54)], fill="#f6f2e8", outline=INK, width=S)
    d.rounded_rectangle([*P(x - 3, y - 63), *P(x + 3, y - 55)], radius=3 * S, fill="#3a2a22")
    d.polygon([P(x - 8, y - 66), P(x + 8, y - 66), P(x, y - 76)], fill=TEJA[2], outline=INK)

def windmill(d, x, y, k=1.0):
    d.polygon([P(x - 13 * k, y), P(x + 13 * k, y), P(x + 10 * k, y - 34 * k), P(x - 10 * k, y - 34 * k)], fill="#fbf9f2", outline=INK)
    d.polygon([P(x - 12 * k, y - 34 * k), P(x + 12 * k, y - 34 * k), P(x, y - 50 * k)], fill="#3a302a", outline=INK)
    d.rectangle([*P(x - 3 * k, y - 10 * k), *P(x + 3 * k, y)], fill="#5a4a3a")
    cx, cy = x, y - 38 * k
    for a in (0.35, 0.35 + math.pi / 2, 0.35 + math.pi, 0.35 + 1.5 * math.pi):
        ex, ey = cx + math.cos(a) * 34 * k, cy + math.sin(a) * 34 * k
        d.line([P(cx, cy), P(ex, ey)], fill=INK, width=int(1.5 * S))
        nx, ny = -math.sin(a) * 7 * k, math.cos(a) * 7 * k
        d.polygon([P(cx + math.cos(a) * 9 * k, cy + math.sin(a) * 9 * k), P(ex, ey), P(ex + nx, ey + ny), P(cx + math.cos(a) * 9 * k + nx, cy + math.sin(a) * 9 * k + ny)], fill=(122, 106, 88, 110), outline=INK)

BULL = [(2, 22), (8, 12), (28, 7), (58, 9), (74, 3), (88, 5), (94, -3), (100, -9), (103, -5), (99, 1), (106, 6), (112, 16), (110, 23), (101, 24), (95, 21), (90, 32),
        (88, 46), (89, 70), (83, 70), (81, 48), (72, 42), (46, 43), (32, 46), (31, 70), (25, 70), (24, 48), (16, 42), (11, 70), (5, 70), (6, 44), (1, 36)]
def bull(d, x, y, k=0.62):
    d.polygon([P(x + px * k, y + (py - 70) * k) for (px, py) in BULL], fill="#17120f")
    d.line([P(x + 2 * k, y - 48 * k), P(x - 5 * k, y - 22 * k)], fill="#17120f", width=int(1.5 * S))
    d.line([P(x - 6, y + 1), P(x + 78, y + 1)], fill=(42, 34, 28, 120), width=S)

def bus_img(left=True):
    k = 4
    im = Image.new("RGBA", (86 * k, 44 * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([10 * k, 34 * k, 78 * k, 42 * k], fill=(42, 34, 28, 60))                      # its shadow
    d.rounded_rectangle([8 * k, 6 * k, 78 * k, 34 * k], radius=6 * k, fill="#fbf9f2", outline=INK, width=int(1.2 * k))
    d.rectangle([9 * k, 22 * k, 77 * k, 28 * k], fill=ANIL)
    d.rectangle([9 * k, 28 * k, 77 * k, 30 * k], fill=ALMAGRE)
    for wx in range(14, 62, 10):
        d.rounded_rectangle([wx * k, 10 * k, (wx + 8) * k, 19 * k], radius=k, fill="#33485f")
    d.polygon([(64 * k, 10 * k), (75 * k, 10 * k), (77 * k, 20 * k), (64 * k, 20 * k)], fill="#4a6582")      # the windscreen, at the front
    for wx in (22, 62):
        d.ellipse([(wx - 6) * k, 27 * k, (wx + 6) * k, 39 * k], fill="#1c1714")
        d.ellipse([(wx - 2.5) * k, 30.5 * k, (wx + 2.5) * k, 35.5 * k], fill="#a8a39a")
    return im.transpose(Image.FLIP_LEFT_RIGHT) if left else im

def stamp(im, fn, x, y, k):
    global S
    was = S
    big = int(round(was * k))
    S = big
    lay = Image.new("RGBA", (260 * S, 200 * S), (0, 0, 0, 0))
    fn(ImageDraw.Draw(lay, "RGBA"), 130, 170)
    S = was
    im.paste(lay, (int(x * S - 130 * big), int(y * S - 170 * big)), lay)

def frame(base, t, chore, title="De camino a Madridejos"):
    im = base.copy()
    d = ImageDraw.Draw(im, "RGBA")
    # the country, painted: the sierras, far
    ridge = [(120, 176), (210, 150), (268, 162), (330, 138), (420, 168), (520, 150), (640, 172), (760, 148), (860, 166), (980, 142), (1100, 164), (1260, 150)]
    d.line([P(*p) for p in catmull(ridge, 12)], fill=(122, 106, 88, 105), width=int(2.2 * S))
    for (mx, my) in ((148, 170), (170, 163), (193, 156)):     # Consuegra's mills on the ridge, tiny
        windmill(d, mx, my, 0.22)
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).text(P(1120, 214), "La Mancha", font=f(62), fill=(122, 106, 88, 78), anchor="mm")
    im.paste(lay, (0, 0), lay)
    d = ImageDraw.Draw(im, "RGBA")
    # vines in rows, olives
    random.seed(3)
    for r in range(6):
        for c in range(11):
            x, y = 842 + c * 19 + r * 7, 248 + r * 15
            d.line([P(x - 4, y - 4), P(x, y), P(x + 4, y - 4)], fill=(96, 132, 70, 220), width=int(1.6 * S))
    for _ in range(34):
        x, y = random.uniform(480, 690), random.uniform(408, 520)
        if y > 470 and x > 610:
            continue
        d.line([P(x, y), P(x, y + 6)], fill=INK, width=S)
        d.ellipse([*P(x - 7, y - 8), *P(x + 7, y + 2)], fill=(147, 160, 112, 235), outline=(74, 84, 56, 200))
    for r in range(4):
        for c in range(9):
            x, y = 150 + c * 19 + r * 8, 400 + r * 15
            d.line([P(x - 4, y - 4), P(x, y), P(x + 4, y - 4)], fill=(96, 132, 70, 200), width=int(1.6 * S))
    # a hill and its mill
    d.arc([*P(690, 196), *P(850, 286)], 195, 345, fill=(122, 106, 88, 170), width=int(1.6 * S))
    windmill(d, 770, 204, 1.25)
    bull(d, 398, 392, 0.8)
    # the road: what is left of it in dashes, what is done in a stroke of almagre
    here, ang = at(t)
    k = max(1, min(len(ROAD) - 1, next(i for i in range(len(ROAD)) if LEN[i] >= t * LEN[-1])))
    i = k
    on = True
    while i < len(ROAD) - 1:
        j = i
        while j < len(ROAD) - 1 and LEN[j] - LEN[i] < (15 if on else 10):
            j += 1
        if on:
            stroke(d, ROAD[i:j + 1], INK, 3.4)
        on = not on
        i = j
    if k > 1:
        stroke(d, ROAD[:k] + [here], ALMAGRE, 6.5)
    stamp(im, camunas, 1124, 446, 1.55)
    stamp(im, madridejos, 296, 292, 1.5)
    d = ImageDraw.Draw(im, "RGBA")
    name = f(38)
    d.text(P(1124, 456), "Camuñas", font=name, fill=INK, anchor="ma")
    d.text(P(250, 302), "Madridejos", font=name, fill=INK, anchor="ma")
    # the coach
    climb = max(-15.0, min(15.0, math.degrees(math.atan2(-math.sin(ang), -math.cos(ang)))))      # (it goes leftwards: up is its nose up)
    b = bus_img(True).rotate(-climb, resample=Image.BICUBIC, expand=True)
    b = b.resize((int(b.width * S * 1.15 / 4), int(b.height * S * 1.15 / 4)), Image.LANCZOS)
    im.paste(b, (int(here[0] * S - b.width / 2), int(here[1] * S - b.height / 2 - 12 * S)), b)
    d = ImageDraw.Draw(im, "RGBA")
    # the words
    tf = f(50)
    d.text(P(700, 74), title, font=tf, fill=INK, anchor="mm")
    tw = d.textlength(title, font=tf) / S
    d.polygon([P(700 - tw / 2 - 6, 104), P(700 + tw / 2 + 10, 99), P(700 + tw / 2 + 4, 106), P(700 - tw / 2 + 2, 110)], fill=ALMAGRE)
    d.text(P(700, 548), chore + "…", font=f(25), fill=MUTED, anchor="mm")
    return im.resize((W, H), Image.LANCZOS)

if __name__ == "__main__":
    base = wall()
    frame(base, 0.46, "preparando el mojete").save(OUT + "/viaje_mapa.png")
    frame(base, 0.0, "echando los lenzones al remolque").save(OUT + "/viaje_mapa_salida.png")
    # the load as it goes on a phone: steps of different size, some of them long
    steps = [0.0, 0.0, 0.02, 0.04, 0.04, 0.07, 0.11, 0.11, 0.11, 0.15, 0.2, 0.24, 0.24, 0.29, 0.33, 0.36, 0.36, 0.36, 0.41, 0.46, 0.5, 0.53, 0.53, 0.58, 0.62,
             0.62, 0.66, 0.7, 0.74, 0.74, 0.74, 0.79, 0.83, 0.86, 0.9, 0.9, 0.94, 0.97, 1.0, 1.0]
    chores = ["echando los lenzones al remolque", "montando el maquinillo", "preparando el mojete", "buscando palos pa la lumbre"]
    fr, dur = [], []
    for n, t in enumerate(steps):
        fr.append(frame(base, t, chores[min(3, n * 4 // len(steps))]).resize((1120, 509), Image.LANCZOS).convert("P", palette=Image.ADAPTIVE, colors=255))
        dur.append(900 if (n + 1 < len(steps) and steps[n + 1] == t) else 260)
    dur[-1] = 2200
    fr[0].save(OUT + "/viaje_mapa.gif", save_all=True, append_images=fr[1:], duration=dur, loop=0)
    print("ok")
