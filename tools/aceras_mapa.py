"""Town pavement plan. Run python tools/aceras_mapa.py OUT to rebuild
godot/assets/aspecto/aceras_mapa.png and OUT/mapa_vista.png.
Pass --preview after OUT to write both to OUT without installing.

One byte per metre. The high bit selects chequers and the low seven bits are
the street heading modulo 90 degrees. Keep the two lists of observations by
front ID, not by contact sheet number. New houses change the order of the
sheets. In particular a photo of a through lot is not evidence for its back.
The observations come from aceras_detalle.py, 23 Dec 2026. Unreadable fronts
inherit the nearest observation on their street.
"""
import collections
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'tools/casas'
DATA = ROOT / 'godot/data'
out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
town = json.loads((DATA / 'map.json').read_text(encoding='utf8'))
nodes = town['nodes']
if isinstance(nodes[0], (float, int)):
    nodes = list(zip(nodes[::2], nodes[1::2]))
houses = json.loads((BASE / 'calles.json').read_text(encoding='utf8'))
checks = json.loads((BASE / 'aceras_damero.json').read_text(encoding='utf8'))
plain = json.loads((BASE / 'aceras_lisas.json').read_text(encoding='utf8'))
# The old photo shows concrete at the garage. Keep the observation on
# file, but join the two neighbouring chequered fronts in the game.
continuous = {'real_69'}
fronts = collections.defaultdict(list)
for k, street in checks:
    assert k not in plain.get(street, []), k
    fronts[street].append((*houses[k]['front'], True))
for street, keys in plain.items():
    for k in keys:
        fronts[street].append((*houses[k]['front'], k in continuous))

# Fixed extent so adding a facade doesn't shift or resize the texture.
layout = json.loads((DATA / 'aceras_tipo.json').read_text(encoding='utf8'))
x0, z0 = layout['o']
w, h = layout['n']
REACH = 16.0
RETURN = 2.50       # typical width to the first doorway on the adjoining street
THRESHOLD = 1.5    # the observed strip immediately outside each facade
ACROSS = 10.0      # prefer a same-side observation up to this much farther away

# each street's segments, those that run on nearly straight given one direction
runs = []
for r in town['roads']:
    if r['k'] != 0:
        continue
    P = [nodes[i] for i in r['p']]
    seg = [(a, b) for a, b in zip(P, P[1:]) if math.dist(a, b) > .05]
    group, base = [], None
    for a, b in seg + [(None, None)]:
        ang = math.atan2(b[1] - a[1], b[0] - a[0]) if a else None
        if group and (a is None or abs((ang - base + math.pi) % (2 * math.pi) - math.pi) > math.radians(5)):
            p, q = group[0][0], group[-1][1]
            whole = math.atan2(q[1] - p[1], q[0] - p[0])
            runs += [(c, e, r['n'], whole, r['w'] / 2) for c, e in group]
            group = []
        if a:
            if not group:
                base = ang
            group.append((a, b))

near = np.full((h, w), 1e9, np.float32)
who = np.zeros((h, w), np.int32)


def dist(X, Z, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = np.clip(((X - a[0]) * dx + (Z - a[1]) * dz) / ((dx * dx + dz * dz) or 1), 0, 1)
    return np.hypot(X - a[0] - t * dx, Z - a[1] - t * dz)


def window(a, b, r):
    i0, i1 = max(0, int(min(a[0], b[0]) - r - x0)), min(w, int(max(a[0], b[0]) + r - x0) + 1)
    j0, j1 = max(0, int(min(a[1], b[1]) - r - z0)), min(h, int(max(a[1], b[1]) + r - z0) + 1)
    if i0 >= i1 or j0 >= j1:
        return None
    Z, X = np.mgrid[j0:j1, i0:i1]
    return (slice(j0, j1), slice(i0, i1)), X + x0 + .5, Z + z0 + .5


names = sorted({r[2] for r in runs})
for i, (a, b, n, ang, hw) in enumerate(runs):
    g = window(a, b, REACH + hw)
    if g:
        e = dist(g[1], g[2], a, b) - hw           # (from its edge: a wide street does not lose its pavement to a side one)
        m = e < near[g[0]]
        near[g[0]][m] = e[m]
        who[g[0]][m] = i + 1
street_of = np.array([0] + [names.index(r[2]) + 1 for r in runs])[who]
quarter = np.array([0.] + [(math.degrees(r[3]) % 90) for r in runs])[who]
# Give each stretch its own decision *before* cutting at intersections.
# A lateral street used to bite diagonally into the main pavement halfway
# between the two kerbs, even between matching frontages on the same block.
direction = np.minimum(127, np.round(quarter / 90 * 128)).astype(np.uint8)
damero = np.zeros((h, w), bool)
margin = np.full((h, w), np.inf, np.float32)
for sid, n in enumerate(names, 1):
    if n not in fronts:
        continue
    segments = [r for r in runs if r[2] == n]
    # Local work area around this street. Allow a short return around the
    # corner, never a continuation along the entire cross street.
    ends = np.array([p for r in segments for p in r[:2]])
    lo, hi = ends.min(0), ends.max(0)
    region = window(lo, hi, REACH + max(r[4] for r in segments))
    if region is None:
        continue
    sl, X, Z = region
    edge = np.full(X.shape, np.inf)
    angle = np.zeros_like(edge)
    side = np.zeros_like(edge)
    for a, b, _, ang, hw in segments:
        e = dist(X, Z, a, b) - hw
        take = e < edge
        angle[take] = math.degrees(ang) % 90
        side[take] = np.sign((b[0]-a[0])*(Z[take]-a[1]) - (b[1]-a[1])*(X[take]-a[0]))
        edge[take] = e[take]
    # Work only on the two pavements, including a narrow band of the
    # adjoining street. An observation across the carriageway is a fallback.
    own = street_of[sl] == sid
    corner = edge <= RETURN
    use = (own | corner) & (edge <= REACH)
    x, z, bank = X[use], Z[use], side[use]
    # Compare sides only on a continuous, consistently directed axis.
    coherent = all(p[1] == q[0] for p, q in zip(segments, segments[1:]))
    best = np.full(x.shape, np.inf)
    checked = np.zeros(x.shape, bool)
    for a, b, c in fronts[n]:
        e = dist(x, z, a, b)
        within = e < 32
        if coherent:
            i = round((a[0]+b[0])/2 - X[0, 0])
            j = round((a[1]+b[1])/2 - Z[0, 0])
            if 0 <= i < X.shape[1] and 0 <= j < X.shape[0]:
                e = e + ACROSS * (bank * side[j, i] < 0)
        take = (e < best) & within
        checked[take] = c
        best[take] = e[take]
    priority = np.where(checked & corner[use], edge[use], np.inf)
    priority[checked & own[use]] = -np.inf
    keep = priority < margin[sl][use]
    selected = use.copy()
    selected[use] = keep
    damero[sl][selected] = True
    direction[sl][selected] = np.minimum(127, np.round(angle[selected] * 128 / 90)).astype(np.uint8)
    margin[sl][selected] = priority[keep]

# At acute or offset junctions the returns meet on a straight joint.
# Centre of junction, heading code, which local axis crosses the road,
# metres to either side and how far along the front to square it off.
# Keep the layout local: in particular the road into Alemania stays grey.
for x, z, code, axis, half, length in [
    (78.3, -303.1, 110, 1, 7.5, 10),   # Constitución and Alemania
    (427.3, 143.5, 18, 1, 7, 11),      # Santa Ana between Juan XXIII and Cristo
    (-1.6, -274.9, 35, 0, 6, 10),      # Real and the two travesías
]:
    sl, X, Z = window((x, z), (x, z), 17)
    a = code * math.pi / 256
    co, si = math.cos(a), math.sin(a)
    u, v = co*(X-x) + si*(Z-z), co*(Z-z) - si*(X-x)
    normal, along = (u, v) if axis == 0 else (v, u)
    band = (abs(along) < length) & (abs(normal) < half + 1.2)
    # If the side street also has chequers (Travesía de Zaragoza),
    # preserve its return instead of carving a grey strip across it.
    band &= ~damero[sl] | (direction[sl] == code)
    direction[sl][band] = code
    damero[sl][band] = False
    # Invert the shader's lookup at whole joint centres, not the centres
    # of world texels. These are different on every diagonal street.
    us, vs = np.mgrid[-16:17, -16:17] + .5
    u0, v0 = co*x + si*z, co*z - si*x
    us += math.floor(u0)
    vs += math.floor(v0)
    across, lengthwise = (us-u0, vs-v0) if axis == 0 else (vs-v0, us-u0)
    inside = (abs(across) < half) & (abs(lengthwise) < length + .5)
    i = np.floor(co*us[inside] - si*vs[inside]).astype(int) - x0
    j = np.floor(si*us[inside] + co*vs[inside]).astype(int) - z0
    damero[j, i] = True
    direction[j, i] = code

# Fill the last row round the obtuse, red corner of Real 65 where
# the skew grids of Real and Travesía de Zaragoza meet.
sl, X, Z = window((-10.9, -270.0), (-10.9, -270.0), 5)
damero[sl][np.hypot(X + 10.9, Z + 270.0) < 3.6] = True

# The paved wedge between Castilla-La Mancha and Los Arcos belongs to
# the avenue all the way to its point. Don't leave a plain island in it.
sl, X, Z = window((110, 227), (110, 227), 15)
wedge = (X >= 100) & (X <= 116) & (Z >= 218) & (Z < 238)
direction[sl][wedge] = 93
damero[sl][wedge] = True

# Direct observations win at a threshold even when the map assigns that
# side to another street (El Salvador's pedestrian section, Santa Ana and
# the two unnamed returns of Constitución at cons_s1 and cons_s24).
margin.fill(np.inf)
for group in fronts.values():
    for a, b, checked in group:
        sl, X, Z = window(a, b, THRESHOLD)
        e = dist(X, Z, a, b)
        close = (e < THRESHOLD) & (e < margin[sl])
        damero[sl][close] = checked
        margin[sl][close] = e[close]

# Full-width aprons and returns. Bounds are whole metre joints in the
# shader's rotated street grid, independent of the street's centre line.
# A cell can be read twice: at the foot and at the rotated joint centre.
# Paint both sets, giving the first plain row the very same orientation.
aprons = [
    ('Constitución', 18, -97, -79, -1341, -1333),
    ('Real 69', 35, -125, -115, -267, -255),
    ('Arroyuelo / Toledo', 38, -232, -207, -105, -70),
    ('Arroyuelo / La Palma', 38, -220, -211, -63, -40),
    ('Arcos 30–34', 125, 281, 304, -101, -89),
    ('Arcos 34–40', 116, 319, 350, -67, -56),
]
for name, code, u1, u2, v1, v2 in aprons:
    angle = code * math.pi / 256
    co, si = math.cos(angle), math.sin(angle)
    u, v = (u1 + u2) / 2, (v1 + v2) / 2
    centre = (co*u - si*v, si*u + co*v)
    sl, X, Z = window(centre, centre, math.hypot(u2-u1, v2-v1)/2 + 2)
    U, V = co*X + si*Z, co*Z - si*X
    band = (U > u1-1) & (U < u2+1) & (V > v1-1) & (V < v2+1)
    direction[sl][band] = code
    # Keep any existing chequers beyond the apron; a one-metre guard
    # must never introduce a new plain seam along the same pavement.
    us, vs = np.mgrid[u1:u2, v1:v2] + .5
    i = np.floor(co*us - si*vs).astype(int) - x0
    j = np.floor(si*us + co*vs).astype(int) - z0
    damero[j, i] = True

# At a change of paving the shader samples a whole metre of tiles in the
# direction of the street. Give the first plain row the same heading so
# both sides measure from the same joint (no half-tile slivers).
padded = np.pad(damero, 1)
pending = ~damero
for dx, dz in [(1, 0), (0, 1), (-1, 0), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)]:
    adjacent = padded[1+dz:1+dz+h, 1+dx:1+dx+w] & pending
    j, i = np.nonzero(adjacent)
    direction[j, i] = direction[j+dz, i+dx]
    pending[adjacent] = False


# At the fork in Los Arcos the current paving is pale stone, including
# the shop aprons across the avenue (Street View, November 2024).
# Keep older observations for the rest of each street. Whole-metre
# returns avoid cutting tiles, and stop before MaxiPrecio's own frontage.
plain_returns = [
    ('Plazoleta de los Arcos', 100, 115, 222, 247),
    ('Los Arcos 26', 112, 115, 202, 222),
    ('Calzados', 91, 103, 221, 247),
    ('Molino, esquina norte', 118, 124, 209, 225),
]
for name, x1, x2, z1, z2 in plain_returns:
    sl = np.s_[z1-z0:z2-z0, x1-x0:x2-x0]
    damero[sl] = False
    direction[sl] = 0

byte = direction + damero.astype(np.uint8) * 128
byte[near > REACH] = 0


def check_point(k, x, z, expected, raw=True):
    # Test the actual byte read at the centre of the joint-aligned metre
    # (aspecto.gd). A raw texel alone can pass while the pavement is wrong.
    i, j = math.floor(x) - x0, math.floor(z) - z0
    assert 0 <= i < w and 0 <= j < h, k
    angle = int(byte[j, i] & 127) * math.pi / 256
    co, si = math.cos(angle), math.sin(angle)
    u = math.floor(co*x + si*z) + .5
    v = math.floor(-si*x + co*z) + .5
    col = math.floor(co*u - si*v) - x0
    row = math.floor(si*u + co*v) - z0
    assert (byte[row, col] >= 128) == expected, (k, x, z)
    if raw:
        assert (byte[j, i] >= 128) == expected, k


def check_front(k, expected):
    a, b = houses[k]['front']
    check_point(k, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, expected)


for k, n in checks:
    check_front(k, k not in {"acm_24", "acm_26", "acm_28"})
for keys in plain.values():
    for k in keys:
        check_front(k, k in continuous)

# Walk across the width, including the wall and kerb, not just the door.
for name, code, u1, u2, v1, v2 in aprons:
    angle = code * math.pi / 256
    co, si = math.cos(angle), math.sin(angle)
    for u in np.arange(u1 + .125, u2, .25):
        for v in np.arange(v1 + .125, v2, .25):
            check_point(name, co*u - si*v, si*u + co*v, True, raw=False)

for name, x1, x2, z1, z2 in plain_returns:
    for x in np.arange(x1 + .125, x2, .25):
        for z in np.arange(z1 + .125, z2, .25):
            check_point(name, x, z, False)

dest = out if '--preview' in sys.argv else ROOT / 'godot/assets/aspecto'
Image.fromarray(byte).save(dest / 'aceras_mapa.png', optimize=True)
print('%d x %d m, %d chequered cells, %d fronts' % (w, h, damero.sum(), len(checks)))
Image.fromarray(np.where(damero, 255, np.where(near < 0, 40, np.where(near < 4, 120, 0))).astype(np.uint8)).resize((w // 2, h // 2)).save(out / 'mapa_vista.png')
