"""The mass veil ("velo de misa", a black mantilla) for Matritellus's round heads: Eventos, 14 Dec 2026, one of the
Sunday clothes (the user: «Me parece bien, hazlas»). Made from scratch as the hats of sombreros.py are (the free pack's
wedding veil spreads out like a wing on our heads), and written the same way: its helpers are sombreros.py's.

    blender.exe -b --python tools/creador/mantilla.py -- OUT_DIR

It lies on the head from the forehead over the crown to the back (a hood: rows from front to back, each across from
ear to ear), and from the level of the head's middle it hangs, a little in, to the shoulders: lower at the middle of
the back, with a scalloped hem. Two shells (it is seen from inside where it hangs), one surface for the cloth and one
for the band along its edge. godot/assets/creador/pelo/gorro_mantilla.glb; chara.gd wears it with no hair under it.
"""
import bpy, bmesh, sys, os, math
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sombreros as S

C = S.C
R = S.R
OFF = 0.032                 # off the head
THICK = 0.012
N_A = 16                    # across, from ear to ear
CAP = 7                     # rows on the head
HANG = 6                    # rows hanging
A_MAX = math.radians(80.0)
T_FRONT = math.radians(-40.0)       # the front edge: this far forward of the crown


def point(i, j, inner):
    a = -A_MAX + 2.0 * A_MAX * j / N_A
    r = R + OFF - (THICK if inner else 0.0)
    if i <= CAP:
        t = T_FRONT + (math.pi / 2.0 - T_FRONT) * i / CAP
        d = Vector((math.sin(a), math.cos(a) * math.sin(t), math.cos(a) * math.cos(t)))
        lift = 0.012 * (1.0 - S.smoothstep(0.0, 0.35, i / CAP)) * math.cos(a)      # the front edge stands a little off the forehead
        return C + d * (r + lift)
    k = (i - CAP) / HANG                                    # 0 at the head's middle, 1 at the hem
    b = a * (1.0 + 0.2 * S.smoothstep(0.0, 1.0, k))         # round to the front of the shoulders as it falls
    long = 0.50 + 0.14 * math.cos(a) ** 2                   # longer down the middle of the back
    scallop = 0.028 * abs(math.sin(j * math.pi / 2.0)) if i == CAP + HANG else 0.0
    rho = r * (1.0 - 0.13 * S.smoothstep(0.0, 0.7, k) + 0.05 * k * k)
    z = C.z - long * k + scallop
    return Vector((math.sin(b) * rho, math.cos(b) * rho, z))


def build():
    bm = bmesh.new()
    rows = CAP + HANG
    out_g = [[bm.verts.new(point(i, j, False)) for j in range(N_A + 1)] for i in range(rows + 1)]
    in_g = [[bm.verts.new(point(i, j, True)) for j in range(N_A + 1)] for i in range(rows + 1)]
    edge = lambda i, j: 1 if (i == 0 or i >= rows - 1 or j == 0 or j == N_A - 1) else 0       # the band along the edge
    for i in range(rows):
        for j in range(N_A):
            f = bm.faces.new((out_g[i][j], out_g[i][j + 1], out_g[i + 1][j + 1], out_g[i + 1][j]))
            f.smooth = True
            f.material_index = edge(i, j)
            g = bm.faces.new((in_g[i][j + 1], in_g[i][j], in_g[i + 1][j], in_g[i + 1][j + 1]))
            g.smooth = True
            g.material_index = edge(i, j)
    for j in range(N_A):                                    # the rims: front and hem
        bm.faces.new((in_g[0][j], in_g[0][j + 1], out_g[0][j + 1], out_g[0][j])).material_index = 1
        bm.faces.new((out_g[rows][j], out_g[rows][j + 1], in_g[rows][j + 1], in_g[rows][j])).material_index = 1
    for i in range(rows):                                   # ...and the two sides
        bm.faces.new((out_g[i][0], out_g[i + 1][0], in_g[i + 1][0], in_g[i][0])).material_index = 1
        bm.faces.new((in_g[i][N_A], in_g[i + 1][N_A], out_g[i + 1][N_A], out_g[i][N_A])).material_index = 1
    return bm, [('mantilla', (0.06, 0.06, 0.07, 1.0)), ('encaje', (0.10, 0.10, 0.115, 1.0))]


if __name__ == '__main__':
    out_dir = sys.argv[sys.argv.index('--') + 1]
    bm, mats = build()
    S.bake_ao_and_export(bm, 'gorro_mantilla', mats, out_dir)
