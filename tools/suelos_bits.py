"""data/aceras_suelos.json (godot/scripts/cuadros.gd): the squares of half a metre that something built by hand lies
over a pavement in ("cells", a bit each) and how many millimetres up its floor is ("up", a byte each), by blocks of
32 by 32 squares, deflated, in base64. The self-test writes it: run_tests.py "aceras-suelos escribe".
    python tools/suelos_bits.py [file...]      puts one kept as a plain list, as it was up to 0.6.4, into this form
"""
import base64
import json
import sys
import zlib
from pathlib import Path

SIDE = 32
DATA = Path(__file__).resolve().parents[1] / 'godot/data'


def unpack(part, bits):
    """{(x, y): number}"""
    out = {}
    size = SIDE * SIDE // 8 if bits else SIDE * SIDE
    blocks = list(zip(part['blocks'][::2], part['blocks'][1::2]))
    data = zlib.decompress(base64.b64decode(part['data'])) if part['n'] else b''
    assert len(data) == len(blocks) * size
    for i, (bx, by) in enumerate(blocks):
        block = data[i * size:(i + 1) * size]
        for k in range(SIDE * SIDE):
            v = block[k >> 3] >> (k & 7) & 1 if bits else block[k]
            if v:
                out[bx * SIDE + k % SIDE, by * SIDE + k // SIDE] = v
    assert len(out) == part['n']
    return out


def pack(values, bits):
    size = SIDE * SIDE // 8 if bits else SIDE * SIDE
    blocks = sorted({(x // SIDE, y // SIDE) for x, y in values})
    at = {b: i * size for i, b in enumerate(blocks)}
    data = bytearray(len(blocks) * size)
    for (x, y), v in values.items():
        assert 0 < v < 256
        k = y % SIDE * SIDE + x % SIDE
        a = at[x // SIDE, y // SIDE]
        if bits:
            data[a + (k >> 3)] |= 1 << (k & 7)
        else:
            data[a + k] = v
    return {'n': len(values), 'blocks': [n for b in blocks for n in b],
            'data': base64.b64encode(zlib.compress(bytes(data), 9)).decode() if values else ''}


def squares(floors):
    """the squares something is built over, sorted: [(x, y)]"""
    return sorted(unpack(floors['cells'], True))


def convert(path):
    path = Path(path)
    raw = path.read_bytes()
    old = json.loads(raw)
    if isinstance(old['cells'], dict):
        print(path.name, 'already as bits')
        return
    c, u = old['cells'], old['up']
    cells = {p: 1 for p in zip(c[::2], c[1::2])}
    ups = {(x, y): v for x, y, v in zip(u[::3], u[1::3], u[2::3])}
    new = {'cell': old['cell'], 'cells': pack(cells, True), 'up': pack(ups, False)}
    text = json.dumps(new, separators=(',', ':')) + '\n'
    back = json.loads(text)
    assert unpack(back['cells'], True) == cells and unpack(back['up'], False) == ups
    path.write_bytes(text.encode())
    print('%s: %d and %d squares, %.0f KB -> %.0f KB' % (path, len(cells), len(ups), len(raw) / 1024, len(text) / 1024))


if __name__ == '__main__':
    for name in sys.argv[1:] or [DATA / 'aceras_suelos.json', DATA / 'camunas/aceras_suelos.json']:
        convert(name)
