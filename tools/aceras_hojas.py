"""Sheets to read by eye which pavement each street has: the feet of up to N of its houses, spread along it.

    python tools/aceras_hojas.py OUT_FOLDER [N=8]     -> OUT/hoja_00.jpg..., OUT/hojas.json {street: [houses shown]}
"""
import collections
import json
import math
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw, ImageFile, ImageFont

ImageFile.LOAD_TRUNCATED_IMAGES = True      # (a few of the photos lack their last bytes)

ROOT = Path(__file__).resolve().parent.parent
BASE = ROOT / 'tools' / 'casas'
OUT = Path(sys.argv[1])
N = int(sys.argv[2]) if len(sys.argv) > 2 else 8
TW, TH, ROWS = 200, 104, 17

m = json.load(open(ROOT / 'godot/data/map.json', encoding='utf8'))
nodes = m['nodes']
if isinstance(nodes[0], (int, float)):
    nodes = list(zip(nodes[::2], nodes[1::2]))
segs = [(nodes[a], nodes[b], r['n']) for r in m['roads'] if r['k'] in (0, 2) and r['n'] for a, b in zip(r['p'], r['p'][1:])]
grid = collections.defaultdict(list)
for s in segs:
    n = max(1, int(math.dist(s[0], s[1]) / 20))
    for c in {(int((s[0][0] + (s[1][0] - s[0][0]) * i / n) // 40), int((s[0][1] + (s[1][1] - s[0][1]) * i / n) // 40)) for i in range(n + 1)}:
        grid[c].append(s)


def dist(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    u = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / ((dx * dx + dy * dy) or 1)))
    return math.hypot(p[0] - a[0] - u * dx, p[1] - a[1] - u * dy)


def street(p):
    c = (int(p[0] // 40), int(p[1] // 40))
    near = [(dist(p, a, b), n) for i in (-1, 0, 1) for j in (-1, 0, 1) for a, b, n in grid.get((c[0] + i, c[1] + j), [])]
    return min(near) if near else (99, '')


houses = json.load(open(BASE / 'calles.json', encoding='utf8'))
by = collections.defaultdict(list)
for k, v in houses.items():
    f = v.get('front')
    if not f or not (BASE / str(v.get('rc')) / 'fachada.jpg').exists():
        continue
    p = ((f[0][0] + f[1][0]) / 2, (f[0][1] + f[1][1]) / 2)
    d, n = street(p)
    if n and d < 16:
        by[n].append((p, k, v['rc']))


def thumb(rc):
    try:
        im = Image.open(BASE / rc / 'fachada.jpg')
    except OSError:
        return Image.new('RGB', (TW, TH))
    im.draft('RGB', (400, 400))
    im = im.convert('RGB')
    return im.crop((0, int(im.height * .66), im.width, im.height)).resize((TW, TH))


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    font = ImageFont.truetype('arial.ttf', 13)
    rows, shown = [], {}
    for n in sorted(by):
        l = by[n]
        ax = 0 if max(p[0][0] for p in l) - min(p[0][0] for p in l) > max(p[0][1] for p in l) - min(p[0][1] for p in l) else 1
        l.sort(key=lambda q: q[0][ax])
        l = l if len(l) <= N else [l[round(i * (len(l) - 1) / (N - 1))] for i in range(N)]
        shown[n] = [q[1] for q in l]
        rows.append((n, l, len(by[n])))
    json.dump(shown, open(OUT / 'hojas.json', 'w', encoding='utf8'), ensure_ascii=False, indent=0)
    with ThreadPoolExecutor(12) as ex:
        pics = list(ex.map(lambda r: [thumb(q[2]) for q in r[1]], rows))
    for s in range(0, len(rows), ROWS):
        W = Image.new('RGB', (150 + N * TW, ROWS * TH), (20, 20, 20))
        d = ImageDraw.Draw(W)
        for i, (n, l, tot) in enumerate(rows[s:s + ROWS]):
            words, y = n.split(), i * TH + 4
            for j in range(0, len(words), 3):
                d.text((4, y), ' '.join(words[j:j + 3]), fill=(255, 230, 90), font=font)
                y += 16
            d.text((4, y), '%d casas' % tot, fill=(200, 200, 200), font=font)
            for j, im in enumerate(pics[s + i]):
                W.paste(im, (150 + j * TW, i * TH))
        W.save(OUT / ('hoja_%02d.jpg' % (s // ROWS)), quality=84)
    print(len(rows), 'streets,', sum(len(b) for b in by.values()), 'houses,', (len(rows) + ROWS - 1) // ROWS, 'sheets')
