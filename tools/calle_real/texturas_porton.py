"""Paints the three wall textures of the tall house of the gate on the pedestrian Calle Real (real_porton.gd), by
code, after the user's capture of the house (30 Nov 2026): nothing in the library of photo textures looks like them.

  lajas_porton.png      the ground floor: irregular flagstones of tan sandstone in wide pale joints (tiles; 2.0 m)
  ladrillo_porton.png   the upper floors: long thin pale bricks, the bed joints raked deep (tiles; 0.72 m: 3 x 12)
  sardinel_porton.png   a soldier course: eight bricks on end side by side (tiles sideways; 0.52 m long)

Run:  python tools/calle_real/texturas_porton.py   (writes into godot/assets/calle_real/)"""
import os
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets', 'calle_real')
rng = np.random.default_rng(17)


def save(a, name):
    p = os.path.normpath(os.path.join(OUT, name))
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB').save(p, optimize=True)
    print('wrote', p, a.shape[1], 'x', a.shape[0])


# ---------------- the flagstones ----------------
def lajas(n=768, cells=6):
    step = n / cells
    seeds = []
    for i in range(cells):
        for j in range(cells):
            if rng.random() < 0.12:
                continue                                    # a gap now and then: a bigger stone beside it
            seeds.append(((i + 0.5 + rng.uniform(-0.36, 0.36)) * step, (j + 0.5 + rng.uniform(-0.36, 0.36)) * step))
    seeds = np.array(seeds)
    k = len(seeds)
    palette = np.array([(214, 186, 140), (200, 168, 118), (224, 202, 162), (192, 160, 118), (208, 178, 130), (230, 212, 176), (204, 172, 132), (218, 190, 150)], float)
    tone = palette[rng.integers(0, len(palette), k)] + rng.uniform(-8, 8, (k, 1))
    grain = rng.uniform(0, np.pi, k)                        # which way each stone's bands run...
    freq = rng.uniform(0.05, 0.11, k)                       # ...and how tight they are
    amp = rng.uniform(2, 6, k)
    yy, xx = np.mgrid[0:n, 0:n].astype(float)
    d1 = np.full((n, n), 1e9)
    d2 = np.full((n, n), 1e9)
    who = np.zeros((n, n), int)
    for s in range(k):
        dx = np.abs(xx - seeds[s, 0])
        dx = np.minimum(dx, n - dx)                         # (it tiles: distances go round the edges)
        dy = np.abs(yy - seeds[s, 1])
        dy = np.minimum(dy, n - dy)
        d = np.hypot(dx, dy)
        nearer = d < d1
        d2 = np.where(nearer, d1, np.minimum(d2, d))
        who = np.where(nearer, s, who)
        d1 = np.where(nearer, d, d1)
    edge = d2 - d1                                          # 0 on the line between two stones
    band = np.sin((xx * np.cos(grain[who]) + yy * np.sin(grain[who])) * freq[who] * 2 * np.pi / 4.0 + who) * amp[who]
    stone = tone[who] + band[..., None] + rng.normal(0, 3.5, (n, n, 1))
    stone -= (np.clip(1.0 - (edge - 9.0) / 10.0, 0, 1) * 16.0)[..., None]      # each stone a little darker at its rim
    mortar = np.array([228, 216, 198], float) + rng.normal(0, 4.0, (n, n, 1))
    t = np.clip((edge - 7.0) / 3.0, 0, 1)[..., None]        # the joint: about 2.5 cm wide
    save(mortar * (1 - t) + stone * t, 'lajas_porton.png')


# ---------------- the brick ----------------
BRICK = np.array([222, 172, 138], float)


def brick_tone():
    return BRICK + rng.uniform(-9, 9) + np.array([rng.uniform(-4, 6), rng.uniform(-3, 3), rng.uniform(-6, 3)])


def ladrillo(course=40, length=160, rows=12, cols=3):
    h, w = course * rows, length * cols
    a = np.zeros((h, w, 3))
    for r in range(rows):
        y0 = r * course
        off = (length // 2) if r % 2 else 0
        for c in range(cols + 1):
            x0 = c * length - off
            tone = brick_tone()
            for x in range(max(0, x0), min(w, x0 + length)):
                a[y0:y0 + course, x] = tone
            for x in (x0 % w, (x0 + 1) % w):                 # the upright joint: thin
                a[y0:y0 + course, x] = tone * 0.84
        a[y0:y0 + 2] = np.array([232, 190, 158])            # the brick's lit top edge...
        a[y0 + course - 9:y0 + course - 4] = np.array([132, 94, 72])       # ...the raked joint under it: its shadow...
        a[y0 + course - 4:y0 + course] = np.array([170, 140, 118])         # ...and what light reaches its mortar
    a += rng.normal(0, 3.0, (h, w, 1))
    img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB').resize((512, 512), Image.LANCZOS)
    save(np.asarray(img).astype(float), 'ladrillo_porton.png')


def sardinel(bricks=8, bw=64, bh=128):
    a = np.zeros((bh, bw * bricks, 3))
    for b in range(bricks):
        tone = brick_tone() * 0.98
        a[:, b * bw:(b + 1) * bw] = tone
        a[:, b * bw:b * bw + 6] = np.array([118, 84, 64])   # the joint between two: in shadow
        a[:, b * bw + 6:b * bw + 9] = np.array([230, 188, 156])
    a += rng.normal(0, 3.0, (bh, bw * bricks, 1))
    save(a, 'sardinel_porton.png')


lajas()
ladrillo()
sardinel()
