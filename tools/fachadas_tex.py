"""The wear on the houses' walls, 0.6.4: godot/assets/aspecto/desgaste.png, seamless, 6 m a side (up = up the wall).

    python tools/fachadas_tex.py

Three greys in one picture (aspecto.gd, WEAR): red, soft blotches of dust and sun; green, the streaks the rain leaves
down a wall; blue, where the paint lets go first (its highest places are bare first, with cracks running between).
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / 'godot' / 'assets' / 'aspecto'
N = 1024
rng = np.random.default_rng(6404)


def noise(beta, lo=0, sx=1.0, sy=1.0):
    """seamless noise from its spectrum, 0 to 1; sx, sy: stretched that many times along x or y"""
    f = np.fft.fft2(rng.standard_normal((N, N)))
    kx, ky = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N)
    k = np.hypot(kx * sx, ky * sy)
    k[0, 0] = 1
    a = k ** (-beta / 2)
    a[k < lo] = 0
    a[0, 0] = 0
    v = np.real(np.fft.ifft2(f * a))
    r = np.argsort(np.argsort(v.ravel())).reshape(N, N) / (N * N - 1)      # (evenly spread: a threshold of t bares 1 - t of the wall)
    return r


def wrapped(draw_fn, blur=0.0):
    im = Image.new('L', (3 * N, 3 * N))
    d = ImageDraw.Draw(im)
    for ox in (0, N, 2 * N):
        for oy in (0, N, 2 * N):
            draw_fn(d, ox, oy)
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im.crop((N, N, 2 * N, 2 * N)), dtype=np.float32) / 255


def crack(x, y, ang, steps):
    pts = [(x, y)]
    for _ in range(steps):
        ang += rng.normal(0, 0.45)
        x += np.cos(ang) * 9
        y += np.sin(ang) * 9
        pts.append((x, y))
    return pts


blot = 0.5 + (noise(2.6, 1) - 0.5) * 0.8 + (noise(1.2, 12) - 0.5) * 0.2
run = noise(2.2, 3, sx=1.0, sy=14.0)                         # long down the wall, narrow across it
fine = noise(1.4, 24, sx=1.0, sy=26.0)
streak = np.clip((run - 0.55) / 0.45, 0, 1) ** 1.3 * (0.45 + 0.55 * fine)
peel = noise(2.9, 2) * 0.86 + noise(1.0, 30) * 0.14
lines = [crack(rng.uniform(0, N), rng.uniform(0, N), rng.uniform(0, 6.3), int(rng.integers(20, 60))) for _ in range(9)]
cr = wrapped(lambda d, ox, oy: [d.line([(a + ox, b + oy) for a, b in l], fill=255, width=3) for l in lines], 0.8)
peel = np.clip(peel + cr * 0.22, 0, 1)
rgb = np.stack([blot, streak, peel], -1)
Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)).save(OUT / 'desgaste.png', optimize=True)
print('desgaste', rgb.reshape(-1, 3).mean(0).round(3))

# the tiles: each sheet of roof greyer, browner or browner still, with lichen; multiplies the photo, 11 m a side
t = 0.80 + (noise(2.4, 1) - 0.5) * 0.24 + (noise(1.0, 20) - 0.5) * 0.14
warm = (noise(2.4, 1) - 0.5) * 0.16
lich = np.clip((noise(2.0, 6) - 0.86) / 0.14, 0, 1)[..., None]
c = np.stack([t * (0.90 + warm), t * (1.02 + warm * 0.2), t * (1.13 - warm)], -1)
c = c * (1 - lich * 0.55) + np.array([0.86, 0.98, 0.94]) * lich * 0.55
Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).resize((512, 512), Image.LANCZOS).save(OUT / 'tejas_edad.png', optimize=True)
print('tejas', c.reshape(-1, 3).mean(0).round(3))
