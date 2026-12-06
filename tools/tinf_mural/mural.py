"""The pictures of the walled corner of the Calle del Teniente Infante and the Avenida de Castilla-La Mancha
(godot/scripts/tinf_mural.gd; the user, 5 December 2026: «Falta el muro con mural de la esquina» and «En la esquina tiene
normalmente dos carteles, podríamos hacer una versión vertical del cartel que estamos colgando para tener uno a pie de
calle (ahora mismo "jornadas del azafrán")»).

The real wall is painted with scenes of well-known films; the user, 5 Dec 2026: «Copia las escenas pero hazlas a
nuestro estilo, con personajes tipo NPC». So the same scenes in the same places, played by neighbours of the game posed
in it (selftest.gd --mural-figuras renders them; their pictures are kept in figuras/), the toys and the beast our own
designs, not the films': the same film strip along the street, the same black night on the avenue, the same blue
corner panel of the town's film club with its two poster frames.

    python tools/tinf_mural/mural.py

ti.png       the Teniente Infante's wall, 13.66 x 2.1 m: a grey start with a white arrow, then a film strip of five frames:
             four walking down a yellow road (a girl with a basket, a scarecrow, a tin man, a lion), a couple in hats
             in black and white, a man dancing in the rain off a lamp post (in blues), an ape raising a bone, two toys
             flying (a cowboy and a spaceman)
av.png       the avenue's black stretch, 4.86 x 2.1 m: stars, a girl seen from behind looking at a big white furry beast
             lying on a rock, «NUNCA DEJES QUE NADIE ROBE TUS SUEÑOS» over them (as on the real wall)
panel.png    the blue panel of the corner's chamfer, 2.80 x 2.1 m: «Foro de cine», the town's name in neon letters,
             «PRÓXIMAS PROYECCIONES» under the frames; the two frames are built in the game over the two pale places left for them
flor.png     the saffron flower of the street-level poster of the fair (its words are the game's: data/pancarta.json)
roto.png     the other frame: an old poster torn off, scraps of it left and the grey board behind
senal.png    the no-parking sign on the electricity pole (see-through round the disc)
After adding or changing them: Godot --headless --path godot --import.
"""
import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'godot', 'assets', 'tinf_mural')
FONTS = os.path.join(HERE, '..', '..', 'godot', 'assets', 'fuentes')
os.makedirs(OUT, exist_ok=True)

BLACK = (18, 18, 20)
WHITE = (240, 240, 236)
BOLD = ['segoeuib.ttf', 'arialbd.ttf', 'DejaVuSans-Bold.ttf']
SCRIPT = [os.path.join(FONTS, 'KaushanScript-Regular.ttf'), 'segoescb.ttf', 'ariali.ttf']


def font(names, size):
    for n in names:
        try:
            return ImageFont.truetype(n, size)
        except Exception:
            pass
    return ImageFont.load_default()


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def vgrad(d, box, top, bottom):
    x0, y0, x1, y1 = box
    for y in range(int(y0), int(y1)):
        d.line([(x0, y), (x1, y)], fill=lerp(top, bottom, (y - y0) / max(1, y1 - y0)))


def molino(d, x, base, h, col, sails=0.3):
    """a windmill's outline: the white tower narrowing, the cone of its cap, four sails turned by `sails`"""
    w0, w1 = h * 0.36, h * 0.26
    d.polygon([(x - w0 / 2, base), (x + w0 / 2, base), (x + w1 / 2, base - h * 0.72), (x - w1 / 2, base - h * 0.72)], fill=col)
    d.polygon([(x - w1 * 0.62, base - h * 0.72), (x + w1 * 0.62, base - h * 0.72), (x, base - h * 0.98)], fill=col)
    c = (x, base - h * 0.78)
    for k in range(4):
        a = sails + k * math.pi / 2
        e = (c[0] + math.cos(a) * h * 0.62, c[1] + math.sin(a) * h * 0.62)
        d.line([c, e], fill=col, width=max(2, int(h * 0.025)))
        # the sail's lattice: a long narrow board along one side of the arm
        n = (-math.sin(a), math.cos(a))
        p0 = (c[0] + math.cos(a) * h * 0.18, c[1] + math.sin(a) * h * 0.18)
        q = [p0, e, (e[0] + n[0] * h * 0.1, e[1] + n[1] * h * 0.1), (p0[0] + n[0] * h * 0.1, p0[1] + n[1] * h * 0.1)]
        d.polygon(q, outline=col, width=max(1, int(h * 0.012)))
        for t in (0.35, 0.55, 0.75, 0.92):
            m = (c[0] + math.cos(a) * h * 0.62 * t, c[1] + math.sin(a) * h * 0.62 * t)
            d.line([m, (m[0] + n[0] * h * 0.1, m[1] + n[1] * h * 0.1)], fill=col, width=max(1, int(h * 0.01)))


# ---------------- the Teniente Infante's film strip ----------------
def ti():
    S = 2
    L, H = 13.66, 2.1
    w, h = 2048, 316
    W, Hh = w * S, h * S
    px = W / L                          # pixels a metre (along); the height is H over Hh
    img = Image.new('RGB', (W, Hh), (150, 150, 146))
    d = ImageDraw.Draw(img)
    rnd = random.Random(5122026)
    # the grey start: old grey paint, a white arrow pointing back up the street, a scrawl or two
    for _ in range(60):
        x = rnd.uniform(0, 1.3 * px)
        y = rnd.uniform(0, Hh)
        r = rnd.uniform(8, 40)
        d.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=lerp((150, 150, 146), (128, 128, 126), rnd.random()))
    ay = Hh * 0.42
    d.polygon([(0.12 * px, ay), (0.55 * px, ay - Hh * 0.16), (0.55 * px, ay - Hh * 0.06), (1.05 * px, ay - Hh * 0.06),
               (1.05 * px, ay + Hh * 0.06), (0.55 * px, ay + Hh * 0.06), (0.55 * px, ay + Hh * 0.16)], fill=WHITE)
    for k in range(3):
        x0 = rnd.uniform(0.1, 0.9) * px
        y0 = Hh * rnd.uniform(0.65, 0.85)
        pts = [(x0 + i * 14, y0 + math.sin(i * 1.7 + k) * 22) for i in range(14)]
        d.line(pts, fill=(60, 50, 70), width=6)
    # the strip: black top and bottom bands with the sprocket holes, black bars between the frames
    band = Hh * 0.13
    x_start = 1.3 * px
    d.rectangle([x_start, 0, W, band], fill=BLACK)
    d.rectangle([x_start, Hh - band, W, Hh], fill=BLACK)
    hole_w, hole_h = 0.09 * px, band * 0.42
    x = x_start + 0.06 * px
    while x < W - hole_w:
        for y in (band * 0.29, Hh - band * 0.71):
            d.rounded_rectangle([x, y, x + hole_w, y + hole_h], radius=6, fill=(236, 236, 230))
        x += 0.2 * px
    frames = [(1.3, 3.65), (3.65, 5.95), (5.95, 8.6), (8.6, 11.1), (11.1, 13.66)]
    top, bot = band, Hh - band
    for i, (a, b) in enumerate(frames):
        x0, x1 = a * px + (0.07 * px if i > 0 else 0), b * px - 0.07 * px
        sub = Image.new('RGB', (int(x1 - x0), int(bot - top)))           # (each scene on its own, cut at the frame)
        [frame_camino, frame_pareja, frame_lluvia, frame_mono, frame_juguetes][i](sub, ImageDraw.Draw(sub), (0, 0, sub.width, sub.height), rnd)
        img.paste(sub, (int(x0), int(top)))
        if i > 0:
            d.rectangle([a * px - 0.07 * px, top, a * px + 0.07 * px, bot], fill=BLACK)
    d.rectangle([W - 0.07 * px, top, W, bot], fill=BLACK)
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(OUT, 'ti.png'))


FIGS = os.path.join(HERE, 'figuras')        # the neighbours posed in the game (selftest.gd --mural-figuras), copied here


def fig(name):
    """a render of the neighbours of one scene, cut to what is drawn"""
    im = Image.open(os.path.join(FIGS, 'mural_fig_%s.png' % name)).convert('RGBA')
    return im.crop(im.getbbox())


def put(img, im, cx, bottom, tall):
    """paste a figure `tall` pixels high, its middle at cx, its foot at bottom"""
    k = tall / im.height
    im = im.resize((max(1, int(im.width * k)), max(1, int(tall))), Image.LANCZOS)
    img.paste(im, (int(cx - im.width / 2), int(bottom - im.height)), im)


def tone(im, dark, light, contrast=1.0):
    """the figure in two colours (black and white, or blue), its see-through kept"""
    a = im.getchannel('A')
    g = im.convert('L')
    if contrast != 1.0:
        g = g.point(lambda v: max(0, min(255, int((v - 128) * contrast + 128))))
    out = Image.merge('RGB', [g.point(lambda v, i=i: int(dark[i] + (light[i] - dark[i]) * v / 255)) for i in range(3)])
    out.putalpha(a)
    return out


def nubes(d, box, rnd, n, col, size):
    x0, y0, x1, y1 = box
    for _ in range(n):
        cx, cy = rnd.uniform(x0, x1), rnd.uniform(y0, y0 + (y1 - y0) * 0.55)
        for k in range(5):
            r = size * rnd.uniform(0.5, 1.0)
            ox = (k - 2) * size * 0.55
            d.ellipse([cx + ox - r, cy - r * 0.7, cx + ox + r, cy + r * 0.5], fill=col)


def frame_camino(img, d, box, rnd):
    """four walking down a yellow road to a green city: a girl with a basket, a scarecrow, a tin man, a lion"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    vgrad(d, (x0, y0, x1, y0 + h * 0.55), (120, 186, 236), (206, 230, 244))
    nubes(d, box, rnd, 3, (250, 250, 250), h * 0.07)
    for k, c in enumerate(((0.75, 0.2), (0.82, 0.14), (0.88, 0.22), (0.93, 0.17))):           # the green city far away
        cx = x0 + w * c[0]
        d.rectangle([cx - w * 0.02, y0 + h * c[1], cx + w * 0.02, y0 + h * 0.55], fill=(60, 170, 100))
        d.polygon([(cx - w * 0.025, y0 + h * c[1]), (cx + w * 0.025, y0 + h * c[1]), (cx, y0 + h * (c[1] - 0.08))], fill=(40, 140, 80))
    d.rectangle([x0, y0 + h * 0.5, x1, y1], fill=(110, 170, 70))
    for _ in range(40):                                    # flowers in the fields
        fx, fy = rnd.uniform(x0, x1), rnd.uniform(y0 + h * 0.55, y1)
        d.ellipse([fx - 5, fy - 4, fx + 5, fy + 4], fill=rnd.choice(((230, 60, 70), (250, 220, 80), (250, 250, 250))))
    road = [(x0 + w * 0.0, y1), (x0 + w * 0.55, y1), (x0 + w * 0.82, y0 + h * 0.52), (x0 + w * 0.78, y0 + h * 0.52)]
    d.polygon(road, fill=(236, 196, 60))
    for k in range(14):                                    # its bricks
        t = k / 14
        ya = y1 - (y1 - (y0 + h * 0.52)) * t
        xa = x0 + w * (0.0 + 0.78 * t)
        xb = x0 + w * (0.55 + 0.27 * t)
        d.line([(xa, ya), (xb, ya)], fill=(196, 150, 40), width=3)
    put(img, fig('camino'), x0 + w * 0.5, y1 - h * 0.03, h * 0.62)


def frame_pareja(img, d, box, rnd):
    """the couple in hats, close, black and white"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    vgrad(d, box, (70, 70, 72), (150, 150, 150))
    fog = Image.new('L', img.size, 0)
    ImageDraw.Draw(fog).ellipse([x0 + w * 0.1, y0 + h * 0.1, x1 - w * 0.1, y1], fill=120)
    img.paste((200, 200, 198), (0, 0), fog.filter(ImageFilter.GaussianBlur(40)))
    put(img, tone(fig('pareja'), (12, 12, 14), (246, 246, 240), 1.25), x0 + w * 0.5, y1 + h * 0.28, h * 1.25)


def frame_lluvia(img, d, box, rnd):
    """dancing in the rain off a lamp post, all in blues"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    vgrad(d, box, (22, 50, 104), (36, 82, 150))
    for row in range(14):                                  # a wall of brick behind, dark blue
        yy = y0 + h * row / 14
        d.line([(x0, yy), (x1, yy)], fill=(18, 40, 86), width=3)
        off = (row % 2) * w * 0.05
        for col in range(11):
            xx = x0 + off + w * col / 10
            d.line([(xx, yy), (xx, yy + h / 14)], fill=(18, 40, 86), width=3)
    glow = Image.new('L', img.size, 0)
    ImageDraw.Draw(glow).ellipse([x0 + w * 0.35, y0 - h * 0.05, x0 + w * 0.85, y0 + h * 0.4], fill=150)
    img.paste((190, 214, 250), (0, 0), glow.filter(ImageFilter.GaussianBlur(40)))
    put(img, tone(fig('lluvia'), (10, 24, 60), (226, 236, 252), 1.1), x0 + w * 0.42, y1 + h * 0.2, h * 1.32)
    for _ in range(260):                                   # the rain
        rx, ry = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        d.line([(rx, ry), (rx - 6, ry + 26)], fill=(170, 196, 236), width=2)


def frame_mono(img, d, box, rnd):
    """the ape raising the bone against a blue sky"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    vgrad(d, box, (60, 120, 200), (170, 206, 236))
    nubes(d, box, rnd, 4, (246, 248, 250), h * 0.1)
    rocks = [(x0, y1)] + [(x0 + w * k / 12, y1 - h * (0.12 + 0.05 * math.sin(k * 1.7))) for k in range(13)] + [(x1, y1)]
    d.polygon(rocks, fill=(150, 130, 104))
    for _ in range(10):                                    # old bones on the ground
        bx, by = rnd.uniform(x0, x1), rnd.uniform(y1 - h * 0.1, y1 - h * 0.02)
        d.line([(bx, by), (bx + 30, by + 4)], fill=(232, 226, 208), width=6)
    put(img, fig('mono'), x0 + w * 0.5, y1 - h * 0.04, h * 0.9)


def frame_juguetes(img, d, box, rnd):
    """two toys flying: a cowboy and a spaceman of our own, over a sky of clouds and stars"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    vgrad(d, box, (70, 140, 220), (120, 186, 240))
    nubes(d, box, rnd, 6, (246, 248, 252), h * 0.08)
    for _ in range(14):
        sx, sy = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        r = rnd.uniform(6, 12)
        d.polygon([(sx + r * math.cos(a) * (1 if k % 2 == 0 else 0.45), sy + r * math.sin(a) * (1 if k % 2 == 0 else 0.45)) for k, a in ((k, -math.pi / 2 + k * math.pi / 5) for k in range(10))], fill=(252, 222, 90))
    for k in range(5):                                     # the trails of their flight
        d.line([(x0 + w * (0.0 + 0.1 * k), y1), (x0 + w * (0.3 + 0.1 * k), y0 + h * 0.6)], fill=(240, 244, 250), width=5)
    put(img, fig('juguetes'), x0 + w * 0.52, y1 - h * 0.05, h * 0.86)


# ---------------- the avenue's black stretch ----------------
def av():
    S = 2
    w, h = 1024, 442
    W, Hh = w * S, h * S
    img = Image.new('RGB', (W, Hh), (14, 14, 18))
    d = ImageDraw.Draw(img)
    rnd = random.Random(4862026)
    for _ in range(220):
        x, y = rnd.uniform(0, W), rnd.uniform(0, Hh * 0.7)
        r = rnd.choice((1.5, 2, 2, 3, 4))
        d.ellipse([x - r, y - r, x + r, y + r], fill=lerp((140, 140, 150), (250, 250, 240), rnd.random()))
    # the phrase, white capitals over the middle
    f = font(BOLD, int(Hh * 0.06))
    for k, t in enumerate(('NUNCA DEJES QUE NADIE', 'ROBE TUS SUEÑOS')):
        tw = d.textlength(t, font=f)
        d.text((W * 0.52 - tw / 2, Hh * (0.1 + 0.075 * k)), t, font=f, fill=(236, 236, 230))
    rocks = [(0, Hh)] + [(W * k / 40, Hh * (0.86 - 0.05 * math.sin(k * 0.9) - 0.03 * math.sin(k * 2.3))) for k in range(41)] + [(W, Hh)]
    d.polygon(rocks, fill=(150, 150, 150))
    for _ in range(40):
        x, y = rnd.uniform(0, W), rnd.uniform(Hh * 0.86, Hh)
        d.ellipse([x - 30, y - 10, x + 30, y + 10], fill=lerp((120, 120, 120), (176, 176, 176), rnd.random()))
    # the white beast lying along the rock, ours and in the game's way: a long furry body of tufts, a round head with
    # the neighbours' big eyes, two little horns, a fringe of fur down its back
    by = Hh * 0.72
    spine = [(W * (0.42 + 0.56 * t), by - Hh * 0.05 * math.sin(t * math.pi * 1.3)) for t in [k / 30 for k in range(31)]]
    for (x, y) in spine:
        for _ in range(4):
            r = Hh * rnd.uniform(0.07, 0.1)
            ox, oy = rnd.uniform(-r * 0.4, r * 0.4), rnd.uniform(-r * 0.3, r * 0.5)
            d.ellipse([x + ox - r, y + oy - r * 0.8, x + ox + r, y + oy + r * 0.8], fill=lerp((206, 206, 202), (246, 246, 242), rnd.random()))
    for (x, y) in spine[::2]:
        d.polygon([(x - 14, y - Hh * 0.07), (x + 14, y - Hh * 0.07), (x + 4, y - Hh * 0.12)], fill=(226, 224, 220))
    hx, hy, hr = W * 0.4, by - Hh * 0.06, Hh * 0.16
    d.ellipse([hx - hr * 1.1, hy - hr, hx + hr * 1.1, hy + hr], fill=(240, 238, 234))
    d.ellipse([hx - hr * 1.45, hy - hr * 0.05, hx - hr * 0.35, hy + hr * 0.75], fill=(232, 230, 226))     # its snout
    d.ellipse([hx - hr * 1.4, hy + hr * 0.12, hx - hr * 1.2, hy + hr * 0.28], fill=(70, 66, 66))
    for ex in (-0.55, 0.05):                                # the big eyes
        cx, cy = hx + hr * ex, hy - hr * 0.25
        d.ellipse([cx - hr * 0.2, cy - hr * 0.26, cx + hr * 0.2, cy + hr * 0.26], fill=(250, 250, 250), outline=(30, 30, 30), width=4)
        d.ellipse([cx - hr * 0.12, cy - hr * 0.14, cx + hr * 0.08, cy + hr * 0.2], fill=(70, 50, 40))
        d.ellipse([cx - hr * 0.06, cy - hr * 0.08, cx, cy - hr * 0.02], fill=(250, 250, 250))
    d.ellipse([hx - hr * 0.9, hy + hr * 0.2, hx - hr * 0.6, hy + hr * 0.4], fill=(244, 170, 160))         # its cheek
    for sx in (-0.3, 0.4):
        d.polygon([(hx + hr * sx - 10, hy - hr * 0.85), (hx + hr * sx + 10, hy - hr * 0.85), (hx + hr * (sx + 0.15), hy - hr * 1.35)], fill=(214, 200, 170))
    for k in range(9):                                     # its ear of fur hanging down
        d.ellipse([hx + hr * 0.5 + k * 6, hy - hr * 0.2 + k * 14, hx + hr * 0.9 + k * 6, hy + k * 14], fill=(222, 220, 216))
    put(img, tone(fig('chica'), (20, 20, 22), (232, 232, 228), 1.15), W * 0.2, Hh * 0.86, Hh * 0.42)
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(OUT, 'av.png'))


# ---------------- the corner's blue panel ----------------
POSTERS = [(0.48, 0.62, 0.88), (-0.48, 0.62, 0.88)]        # (tinf_mural.gd POSTERS: centre from the middle, width, height)
POSTER_TOP = 0.74                                           # (from the panel's top, m)


def panel():
    S = 2
    Lm, Hm = 2.80, 2.1
    w, h = 1024, 768
    W, Hh = w * S, h * S
    px = W / Lm
    img = Image.new('RGB', (W, Hh))
    d = ImageDraw.Draw(img)
    vgrad(d, (0, 0, W, Hh), (28, 92, 170), (14, 56, 120))
    for k in range(16):                                    # its brush strokes
        y = Hh * k / 16
        d.line([(0, y), (W, y + 30)], fill=(30, 98, 178), width=6)
    # a film strip across the very top
    d.rectangle([0, 0, W, Hh * 0.05], fill=BLACK)
    x = 10
    while x < W:
        d.rounded_rectangle([x, Hh * 0.012, x + 24, Hh * 0.035], radius=4, fill=(230, 230, 224))
        x += 56
    f = font(SCRIPT, int(Hh * 0.11))
    t = 'Foro de cine'
    d.text(((W - d.textlength(t, font=f)) / 2, Hh * 0.05), t, font=f, fill=WHITE)
    # the town's name in neon: a soft pink glow round thin white-pink capitals
    f2 = font(BOLD, int(Hh * 0.08))
    t2 = 'MADRIDEJOS'
    tw = d.textlength(t2, font=f2)
    glow = Image.new('L', img.size, 0)
    ImageDraw.Draw(glow).text(((W - tw) / 2, Hh * 0.19), t2, font=f2, fill=255)
    img.paste((255, 70, 190), (0, 0), glow.filter(ImageFilter.GaussianBlur(16)))
    img.paste((255, 120, 220), (0, 0), glow.filter(ImageFilter.GaussianBlur(5)))
    d.text(((W - tw) / 2, Hh * 0.19), t2, font=f2, fill=(255, 228, 248))
    f3 = font(BOLD, int(Hh * 0.04))
    t3 = 'PRÓXIMAS PROYECCIONES'
    d.text(((W - d.textlength(t3, font=f3)) / 2, (POSTER_TOP + POSTERS[0][2] + 0.07) * px), t3, font=f3, fill=(250, 214, 90))
    # the two pale places the frames are screwed over (a little bigger than them)
    for cx, pw, ph in POSTERS:
        x0 = W / 2 + (cx - pw / 2 - 0.03) * px
        x1 = W / 2 + (cx + pw / 2 + 0.03) * px
        y0 = (POSTER_TOP - 0.03) * px
        y1 = (POSTER_TOP + ph + 0.03) * px
        d.rectangle([x0, y0, x1, y1], fill=(22, 72, 140))
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(OUT, 'panel.png'))


# ---------------- the saffron flower of the poster ----------------
def flor():
    S = 2
    n = 512
    N = n * S
    img = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = (N * 0.5, N * 0.52)
    # its long thin leaves, from the foot
    for a, l in ((-0.5, 0.48), (-0.25, 0.5), (0.2, 0.5), (0.45, 0.46), (0.05, 0.42)):
        tip = (c[0] + math.sin(a) * N * l, N * 0.98 - math.cos(a) * N * l * 0.9)
        d.line([(N * 0.5, N * 0.98), tip], fill=(60, 120, 50, 255), width=int(N * 0.018))
        d.line([(N * 0.5, N * 0.98), tip], fill=(200, 230, 180, 255), width=int(N * 0.004))
    d.line([(N * 0.5, N * 0.98), (c[0], c[1] + N * 0.1)], fill=(214, 220, 196, 255), width=int(N * 0.03))
    # six violet petals, the back three darker, veins of deeper purple
    for k in range(6):
        a = k * math.tau / 6 + (0.0 if k % 2 == 0 else 0.0)
        back = k % 2 == 1
        L = N * (0.3 if not back else 0.27)
        Wp = N * 0.12
        col = (148, 94, 196, 255) if not back else (120, 70, 170, 255)
        p = []
        for t in range(21):
            u = t / 20
            r = math.sin(u * math.pi) * Wp
            along = u * L
            x = c[0] + math.sin(a) * along + math.cos(a) * r
            y = c[1] - math.cos(a) * along * 0.9 + math.sin(a) * r
            p.append((x, y))
        for t in range(21):
            u = 1 - t / 20
            r = -math.sin(u * math.pi) * Wp
            along = u * L
            x = c[0] + math.sin(a) * along + math.cos(a) * r
            y = c[1] - math.cos(a) * along * 0.9 + math.sin(a) * r
            p.append((x, y))
        d.polygon(p, fill=col)
        for v in (-0.3, 0.0, 0.3):
            d.line([(c[0], c[1]), (c[0] + math.sin(a + v * 0.3) * L * 0.85, c[1] - math.cos(a + v * 0.3) * L * 0.8)], fill=(96, 46, 140, 255), width=4)
    # three red stigmas falling out over the petals, yellow stamens between them
    for a in (-0.55, 0.15, 0.85):
        tip = (c[0] + math.sin(a) * N * 0.3, c[1] - math.cos(a) * N * 0.16 + N * 0.12)
        d.line([c, tip], fill=(200, 30, 20, 255), width=int(N * 0.018))
        d.ellipse([tip[0] - N * 0.02, tip[1] - N * 0.02, tip[0] + N * 0.02, tip[1] + N * 0.02], fill=(220, 50, 24, 255))
    for a in (-0.2, 0.5, 1.2):
        tip = (c[0] + math.sin(a) * N * 0.14, c[1] - math.cos(a) * N * 0.14)
        d.line([c, tip], fill=(240, 196, 40, 255), width=int(N * 0.014))
    img = img.resize((n, n), Image.LANCZOS)
    img.save(os.path.join(OUT, 'flor.png'))


# ---------------- the torn poster ----------------
def roto():
    S = 2
    w, h = 352, 500
    W, Hh = w * S, h * S
    img = Image.new('RGB', (W, Hh), (150, 152, 150))
    d = ImageDraw.Draw(img)
    rnd = random.Random(1612)
    for _ in range(400):                                   # the grey board's grain
        x, y = rnd.uniform(0, W), rnd.uniform(0, Hh)
        d.point((x, y), fill=lerp((130, 132, 130), (170, 172, 170), rnd.random()))

    def ragged(pts_top, y_bottom_fn, fill):
        p = list(pts_top)
        p.append((pts_top[-1][0], y_bottom_fn))
        d.polygon(p, fill=fill)

    # what is left of an old film poster: its dark blue top with the edge of a yellow title, torn off in a jag
    jag = [(0, 0), (W, 0)]
    y = Hh * 0.34
    edge = []
    for k in range(25):
        x = W - W * k / 24
        y += rnd.uniform(-Hh * 0.04, Hh * 0.04)
        edge.append((x, max(Hh * 0.18, min(Hh * 0.5, y))))
    d.polygon(jag + edge, fill=(24, 34, 70))
    d.polygon([(W * 0.1, Hh * 0.08), (W * 0.9, Hh * 0.08), (W * 0.9, Hh * 0.16), (W * 0.1, Hh * 0.16)], fill=(236, 190, 60))
    # its white backing paper left in a band under the tear, then nothing but the board
    under = [(x, yy + rnd.uniform(Hh * 0.02, Hh * 0.08)) for x, yy in edge]
    d.polygon(edge + under[::-1], fill=(226, 224, 214))
    # scraps at the corners where the frame held it, and a strip at the foot
    for cx, cy in ((0, Hh), (W, Hh)):
        p = [(cx, cy)]
        for k in range(8):
            a = k / 7 * math.pi / 2
            r = rnd.uniform(Hh * 0.04, Hh * 0.1)
            p.append((cx + (r * math.cos(a) if cx == 0 else -r * math.cos(a)), cy - r * math.sin(a)))
        d.polygon(p, fill=(28, 36, 72))
    d.rectangle([W * 0.3, Hh * 0.93, W * 0.62, Hh], fill=(236, 190, 60))
    img = img.resize((w, h), Image.LANCZOS)
    img.save(os.path.join(OUT, 'roto.png'))


# ---------------- the no-parking sign ----------------
def senal():
    S = 2
    n = 256
    N = n * S
    img = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2, 2, N - 2, N - 2], fill=(196, 28, 34, 255))
    r = N * 0.38
    c = N / 2
    d.ellipse([c - r, c - r, c + r, c + r], fill=(24, 74, 160, 255))
    k = r * 0.71
    d.line([(c - k, c - k), (c + k, c + k)], fill=(196, 28, 34, 255), width=int(N * 0.12))
    img = img.resize((n, n), Image.LANCZOS)
    img.save(os.path.join(OUT, 'senal.png'))


if __name__ == '__main__':
    ti()
    av()
    panel()
    flor()
    roto()
    senal()
    print('drawn in', os.path.normpath(OUT))
