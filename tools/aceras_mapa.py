"""The town's pavement map: which stretch is laid in chequers, and which way each street runs.

    python tools/aceras_mapa.py LOGS/aceras     -> godot/assets/aspecto/aceras_mapa.png (one grey byte a metre)
                                                   godot/data/aceras_tipo.json {o: [x, z], n: [w, h]}
                                                   tools/casas/aceras_damero.json [[house, street], ...]

A byte: 128 if chequered, plus the street's direction, 0-127 for 0-90 degrees (slabs look the same every 90).
Read by eye, house by house, from the houses' own front photos (tools/aceras_detalle.py), 23 Dec 2026, after the user:
«algunas aceras son de cuadrados grises y otras de damero». D: chequers seen. U: hidden (a car, the dark): as its
nearest neighbour in the street. Everything else: plain slabs.
"""
import collections
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

import aceras_hojas as H

D = """0-2 4 5 7-10 12-17 20-23 25-30 32-38 59-62 65-75 77 79-90 93-107 109-126 128-144 176 180-191 193 194 196 197
199-217 219-229 231-239 241-252 285-297 299 308 309 332 333 347 350-355 359 361-366 373 375 377-381 383-386 388 406 418-420
426 442 450 454-456 481-487 490-494 496 499 502-505 510-512 514 516 519 521-524 526 573 574 576 577 579-581 585-591 593 594
596 597 599 681-776 777-779 781 783 785 788 790 791 806 807 855 856 860 861 891 893-896 898 900 914 920 922 965 969 970 978
1012 1014 1016 1017 1041-1043 1046 1047 1049-1056 1058 1059 1089-1093 1095-1100 1102 1104-1110 1112 1113 1115-1119
1136-1140 1142 1144-1147 1150 1151 1153 1155 1156 1157 1175 1181 1206 1219-1221 1223-1225 1227-1229 1235 1236 1250 1252
1254-1258 1259 1260 1304 1314 1327 1363 1365-1372 1374-1377 1379-1392 1394-1396 1398 1400 1402 1404-1407 1409 1412-1417 1419
1424-1426 1437 1438 1459 1461-1472 1474 1476 1477 1484 1485 1487-1490 1492 1493 1509 1525"""
U = """3 6 11 18 19 24 31 39 41-53 56-58 63 64 76 78 91 92 108 127 177-179 192 195 198 230 253-260 298 307 310 311 316 346
348 349 360 374 376 382 457 458 488 489 495 497 498 500 501 506-509 513 515 517 518 575 578 582-584 595 598 805 820 826 828
830 832 840 842 844 852 854 857 859 862 863 892 899 921 923 1015 1020 1024 1025 1034 1040 1057 1060 1061 1094 1101 1103 1111
1114 1120 1123 1135 1141 1143 1148 1149 1152 1154 1178-1180 1249 1251 1253 1307 1373 1378 1393 1397 1399 1401 1403 1411 1420
1422 1460 1473 1475 1478-1483 1486 1491 1495-1499"""


def nums(s):
    out = set()
    for t in s.split():
        a, _, b = t.partition('-')
        out |= set(range(int(a), int(b or a) + 1))
    return out


REACH = 16.0           # how far from a street's middle its pavement may lie
d, u = nums(D), nums(U)
assert not d & u, d & u
det = json.load(open(Path(sys.argv[1]) / 'detalle.json', encoding='utf8'))
label = {}
for n, k, street, x, z in det:
    if n not in u:
        label[(k, street)] = n in d
fronts = collections.defaultdict(list)      # street -> [(a, b, chequered)]
for street, l in H.by.items():
    for p, k, rc in l:
        if street in {e[2] for e in det} and (k, street) not in label:
            continue
        a, b = H.houses[k]['front']
        fronts[street].append((a, b, label.get((k, street), False)))

# each street's segments, those that run on nearly straight given one direction
runs = []
for r in H.m['roads']:
    if r['k'] != 0:
        continue
    P = [H.nodes[i] for i in r['p']]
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

pts = np.array([p for l in H.by.values() for p, _, _ in l])
x0, z0 = (np.floor(pts.min(0)) - 60).astype(int)
x1, z1 = (np.ceil(pts.max(0)) + 60).astype(int)
w, h = int(x1 - x0), int(z1 - z0)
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
best = np.full((h, w), 1e9, np.float32)
damero = np.zeros((h, w), bool)
for n, l in fronts.items():
    if n not in names or not any(c for _, _, c in l):
        continue
    s = names.index(n) + 1
    for a, b, c in l:
        g = window(a, b, 32)
        if g:
            e = dist(g[1], g[2], a, b)
            m = (e < best[g[0]]) & (street_of[g[0]] == s) & (e < 32)
            best[g[0]][m] = e[m]
            damero[g[0]][m] = c
byte = np.minimum(127, np.round(quarter / 90 * 128)).astype(np.uint8) + damero.astype(np.uint8) * 128
byte[(near > REACH)] = 0
Image.fromarray(byte, 'L').save(H.ROOT / 'godot/assets/aspecto/aceras_mapa.png', optimize=True)
json.dump({'o': [int(x0), int(z0)], 'n': [w, h]}, open(H.ROOT / 'godot/data/aceras_tipo.json', 'w', encoding='utf8'))
json.dump(sorted([k, s] for (k, s), c in label.items() if c), open(H.BASE / 'aceras_damero.json', 'w', encoding='utf8'), ensure_ascii=False, indent=0)
tot = {n: (sum(c for *_, c in l), len(l)) for n, l in fronts.items() if any(c for *_, c in l)}
print('%d x %d m from (%d, %d); chequered %d m2 of %d; %d houses on %d streets' % (w, h, x0, z0, damero.sum(), (near < REACH).sum(), len([1 for c in label.values() if c]), len(tot)))
print('; '.join('%s %d/%d' % (n, *c) for n, c in sorted(tot.items(), key=lambda e: -e[1][0])))
Image.fromarray(np.where(damero, 255, np.where(near < 0, 40, np.where(near < 4, 120, 0))).astype(np.uint8)).resize((w // 2, h // 2)).save(Path(sys.argv[1]) / 'mapa_vista.png')
