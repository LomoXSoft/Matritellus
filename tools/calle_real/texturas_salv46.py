"""Paints the walls of houses 4 and 6 of the pedestrian Calle del Salvador (salv_cuatro.gd, salv_bar.gd) by code, after
the user's photos of them (Street View, March 2013, sent 2 Dec 2026): nothing in the library of photo textures looks
like them.

  gres_salv4.png    the ground floor of house 4: square tiles of speckled brown-red stoneware, 20 cm, thin pale
                    joints (tiles; 1.0 m: 5 x 5)
  rotulo_salv6.png  the bar's board: cream at the left fading to salmon at the right, a thin dark rim (stretched over
                    the board; the words are the game's own, put on in salv_bar.gd)

Run:  python tools/calle_real/texturas_salv46.py   (writes into godot/assets/calle_real/)"""
import os
import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets', 'calle_real')
rng = np.random.default_rng(46)


def save(a, name):
    p = os.path.normpath(os.path.join(OUT, name))
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB').save(p, optimize=True)
    print('wrote', p, a.shape[1], 'x', a.shape[0])


# ---------------- the speckled stoneware tiles ----------------
def gres(n=320, cells=5):
    step = n // cells                                   # (64 px a tile: the tile repeats with no seam)
    a = np.zeros((n, n, 3))
    base = np.array([124.0, 70.0, 60.0])
    for i in range(cells):
        for j in range(cells):
            tone = base + rng.uniform(-9, 9) + rng.uniform(-4, 4, 3)
            a[j * step:(j + 1) * step, i * step:(i + 1) * step] = tone
    # the speckle of the stone in it: dark and pale grains
    g = rng.random((n, n))
    a[g < 0.10] *= 0.72
    a[g > 0.93] = a[g > 0.93] * 0.6 + np.array([200.0, 170.0, 150.0]) * 0.4
    a += rng.normal(0, 5, (n, n, 1))
    # the joints: thin and pale
    for k in range(cells):
        s = k * step
        a[:, s:s + 2] = (168, 150, 136)
        a[s:s + 2, :] = (168, 150, 136)
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGB').filter(ImageFilter.SMOOTH)
    save(np.asarray(im).astype(float), 'gres_salv4.png')


# ---------------- the bar's board ----------------
def rotulo(w=512, h=96):
    t = np.linspace(0.0, 1.0, w)[None, :, None]
    left = np.array([242.0, 234.0, 176.0])
    right = np.array([238.0, 146.0, 104.0])
    a = left * (1 - t) + right * t
    a = np.repeat(a, h, axis=0)
    a += rng.normal(0, 2.0, (h, w, 1))
    a[:4, :] = (60, 52, 44)
    a[-4:, :] = (60, 52, 44)
    a[:, :4] = (60, 52, 44)
    a[:, -4:] = (60, 52, 44)
    save(a, 'rotulo_salv6.png')


gres()
rotulo()
