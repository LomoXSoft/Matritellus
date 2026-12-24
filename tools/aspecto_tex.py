"""The street surfaces of the 0.6.3 look: godot/assets/aspecto/{asfalto,acera,manchas}.png, all seamless.

    python tools/aspecto_tex.py

Near-white and hue-less (or nearly): the material's colour multiplies in, as with world.gd's painted textures.
asfalto 16 m a side: grit, old repairs, sealed cracks, oil. acera 8 m a side: 0.5 m slabs (world.gd's 2 m tile has
four), each of its own shade, a few cracked or replaced, dirt in the joints. manchas: big soft blotches, 47 m, laid
over both on a computer so that the 16 and 8 m do not show as a pattern.
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / 'godot' / 'assets' / 'aspecto'
N = 1024
rng = np.random.default_rng(1605)


def noise(beta, lo=0, n=N):
    """seamless noise from its spectrum (1/f^beta), between 0 and 1; lo: no waves longer than n/lo"""
    f = np.fft.fft2(rng.standard_normal((n, n)))
    k = np.hypot(*np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n))
    k[0, 0] = 1
    a = k ** (-beta / 2)
    a[k < lo] = 0
    v = np.real(np.fft.ifft2(f * a))
    v = (v - v.mean()) / v.std()
    return np.clip(0.5 + v * 0.2, 0, 1)


def wrapped(draw_fn, blur=0.0):
    """what draw_fn paints (white on black), going on across the edges"""
    im = Image.new('L', (3 * N, 3 * N))
    d = ImageDraw.Draw(im)
    for ox in (0, N, 2 * N):
        for oy in (0, N, 2 * N):
            draw_fn(d, ox, oy)
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im.crop((N, N, 2 * N, 2 * N)), dtype=np.float32) / 255


def crack(x, y, ang, steps, step=11, turn=0.35):
    pts = [(x, y)]
    for _ in range(steps):
        ang += rng.normal(0, turn)
        x += np.cos(ang) * step
        y += np.sin(ang) * step
        pts.append((x, y))
    return pts


def save(name, v, warm=0.0):
    rgb = np.stack([v * (1 + warm), v, v * (1 - warm * 1.6)], -1)
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)).save(OUT / (name + '.png'), optimize=True)
    print(name, 'mean %.3f' % v.mean(), 'std %.3f' % v.std())


def asfalto():
    v = 0.93 + (noise(0.4, 40) - 0.5) * 0.20 + (noise(2.0, 3) - 0.5) * 0.15
    stones = rng.random((N, N))
    v += (stones < 0.010) * 0.10 - (stones > 0.990) * 0.10
    for (x, y, w, h, t) in [(150, 200, 170, 84, -.05), (620, 640, 230, 110, .035), (60, 850, 300, 44, -.045)]:
        m = wrapped(lambda d, ox, oy: d.rectangle([x + ox, y + oy, x + w + ox, y + h + oy], fill=255), 1.2)
        edge = wrapped(lambda d, ox, oy: d.rectangle([x + ox, y + oy, x + w + ox, y + h + oy], outline=255, width=3), 0.8)
        v = v + m * t - edge * 0.05
    lines = [crack(rng.uniform(0, N), rng.uniform(0, N), rng.uniform(0, 6.3), int(rng.integers(18, 46))) for _ in range(6)]
    seal = wrapped(lambda d, ox, oy: [d.line([(a + ox, b + oy) for a, b in l], fill=255, width=4, joint='curve') for l in lines[:2]], 0.9)
    thin = wrapped(lambda d, ox, oy: [d.line([(a + ox, b + oy) for a, b in l], fill=255, width=2) for l in lines[2:]], 0.5)
    v -= seal * 0.11 + thin * 0.13
    spots = [(rng.uniform(0, N), rng.uniform(0, N), rng.uniform(6, 26)) for _ in range(16)]
    oil = wrapped(lambda d, ox, oy: [d.ellipse([a - r + ox, b - r * .8 + oy, a + r + ox, b + r * .8 + oy], fill=150) for a, b, r in spots], 5)
    save('asfalto', v - oil * 0.07, 0.012)


def acera():
    s = N // 16
    shade = rng.normal(0, 0.016, (16, 16))
    for _ in range(5):
        shade[rng.integers(16), rng.integers(16)] += rng.choice([-0.05, 0.04])
    y, x = np.mgrid[0:N, 0:N]
    v = 0.88 + shade[y // s, x // s] + (noise(0.6, 24) - 0.5) * 0.09 + (noise(2.0, 2) - 0.5) * 0.15
    fx, fy = np.minimum(x % s, s - 1 - x % s), np.minimum(y % s, s - 1 - y % s)
    e = np.minimum(fx, fy)
    v -= np.exp(-(e / 5.0) ** 2) * 0.07                      # the dirt that gathers by the joints
    v = np.where(e < 1, v * 0.80, v)
    lines = []
    for _ in range(6):
        cx, cy = rng.integers(16) * s, rng.integers(16) * s
        a = crack(cx + rng.uniform(4, s - 4), cy + 2, 1.57, 6, 10, 0.4)
        lines.append([(np.clip(p, cx + 1, cx + s - 2), np.clip(q, cy + 1, cy + s - 2)) for p, q in a])
    v -= wrapped(lambda d, ox, oy: [d.line([(a + ox, b + oy) for a, b in l], fill=255, width=2) for l in lines], 0.5) * 0.15
    gum = [(rng.uniform(0, N), rng.uniform(0, N), rng.uniform(1.5, 3.5)) for _ in range(70)]
    v -= wrapped(lambda d, ox, oy: [d.ellipse([a - r + ox, b - r + oy, a + r + ox, b + r + oy], fill=255) for a, b, r in gum], 0.7) * 0.08
    save('acera', v, 0.018)


def manchas():
    im = 0.90 + (noise(2.6, 1) - 0.5) * 0.42
    v = np.asarray(Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).resize((256, 256), Image.BOX)) / 255
    save('manchas', v, 0.02)


OUT.mkdir(exist_ok=True)
asfalto(); acera(); manchas()
