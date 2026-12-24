"""Which pavements of the town are laid in chequers: a first guess from the houses' own front photos.

    python tools/aceras_tipo.py            -> logs/aspecto063/aceras_casas.json {house: [saddles, a, b, dark, light]}

A chessboard has a saddle in its brightness wherever four tiles meet; plain slabs, setts and asphalt have next to none.
Counts them in the bottom of each fachada.jpg. Only a guess, per house: hojas (sheets) are looked at before use.
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
BASE = ROOT / 'tools' / 'casas'


def blur(g, s):
    """a gaussian in floats: numpy's own convolution, one axis and then the other"""
    r = int(s * 3)
    k = np.exp(-(np.arange(-r, r + 1) ** 2) / (2 * s * s)).astype(np.float32)
    k /= k.sum()
    p = np.pad(g, r, mode='edge')
    p = sum(k[i] * p[i:i + g.shape[0], :] for i in range(2 * r + 1))
    return sum(k[i] * p[:, i:i + g.shape[1]] for i in range(2 * r + 1))


def peaks(r, n):
    q = Image.fromarray(np.clip(r * 8, 0, 60000).astype(np.int32), 'I')
    m = np.asarray(q.convert('F'), dtype=np.float32)
    o = m.copy()
    for ax in (0, 1):
        o = np.max([np.roll(o, d, ax) for d in range(-n, n + 1)], axis=0)
    return (m == o) & (m > 0)


def saddles(rc: str):
    try:
        im = Image.open(BASE / rc / 'fachada.jpg').convert('RGB')
    except OSError:
        return rc, None
    im = im.resize((420, max(1, round(im.height * 420 / im.width))))
    w, h = im.size
    lab = np.asarray(im.crop((0, int(h * 0.74), w, h)).convert('LAB'), dtype=np.float32)
    g = lab[..., 0]
    best = 0
    for s in (1.8, 3.0):
        f = blur(g, s)
        dy, dx = np.gradient(f)
        xy, xx = (v * s * s for v in np.gradient(dx))
        yy = np.gradient(dy, axis=0) * s * s
        r = xy * xy - xx * yy
        pk = peaks(r, int(s * 2)) & (r > 14)
        # a true saddle: as far up one way as down the other
        tr = np.abs(xx + yy)
        pk &= tr < 0.45 * np.sqrt(np.maximum(r, 1e-6)) * 2
        best = max(best, int(pk.sum()))
    f = blur(g, 1.5)
    dark, light = f < np.percentile(f, 35), f > np.percentile(f, 65)
    if not dark.any() or not light.any():
        return rc, None
    a, b = np.asarray(lab[..., 1], dtype=np.int16), np.asarray(lab[..., 2], dtype=np.int16)
    sg = lambda c: ((c + 128) % 256) - 128
    return rc, [best, round(float(sg(a)[dark].mean()), 1), round(float(sg(b)[dark].mean()), 1), round(float(f[dark].mean())), round(float(f[light].mean()))]


if __name__ == '__main__':
    houses = json.load(open(BASE / 'calles.json', encoding='utf8'))
    rcs = sorted({v['rc'] for v in houses.values() if v.get('front') and v.get('rc')})
    with ProcessPoolExecutor(10) as ex:
        got = dict(ex.map(saddles, rcs, chunksize=40))
    out = {k: got[v['rc']] for k, v in houses.items() if v.get('front') and got.get(v.get('rc'))}
    json.dump(out, open(ROOT / 'logs/aspecto063/aceras_casas.json', 'w'))
    n = np.array([v[0] for v in out.values()])
    print(len(out), np.percentile(n, [10, 25, 50, 75, 90, 97]))
