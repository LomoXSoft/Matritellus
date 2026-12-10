"""Builds the «Volsvaguen Fiambre», the village hearse: a long, low 1990s-2000s European estate turned into a
funeral car (made-up make, no real badges or lettering), from scratch in Blender 4.5.9, and exports it to
godot/assets/vehiculos/sk/fiambre.glb, with a preview picture (3/4 front and 3/4 rear, workbench) in
godot/shots/fiambre_preview.png.

Run (Blender lives in C:/Users/luis_/Fable/tools/blender/blender-4.5.9-windows-x64/blender.exe):
    blender.exe -b --factory-startup --python tools/blender/make_fiambre.py [-- PREVIEW.png [DIAG_FOLDER]]

Conventions matching Modelos.SK (modelos.gd), as tools/blender/make_cuatrolatas.py:
  - 6 mesh objects, none parented: `body`, `wheel_fl`, `wheel_fr`, `wheel_bl`, `wheel_br` and `cargo` (the coffin and
    its wreath, so the game can hide them). Each wheel has its origin on its axle; `body` and `cargo` sit at (0, 0, 0).
  - glTF (+Y up, +Z forward, +X left): helper V(x, y, z) maps Godot (left, up, fwd) -> Blender (x, -z, y).
  - Built at its real size, standing on y = 0 and centred in x and z: 5.30 long (bumper to bumper), 1.85 wide
    (mirror to mirror), 1.51 high, wheels of 0.33.
  - Materials: `Carpaint` (repainted in Godot: black lacquer or silver-grey), `Window` (replaced with glass),
    `Plastic`, `Chrome`, `Steel`, `Headlight`, `Taillight`, `Indicator`, `Plate`, `Tyre`, `Interior`, `Curtain`
    (the grey pleated curtains), and in `cargo`: `Wood`, `Chrome`, `Flowers` (white), `Flowers_Purple`, `Leaves`.
"""
import bpy
import bmesh
import math
import os
import sys
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_GLB = os.path.join(ROOT, "godot", "assets", "vehiculos", "sk", "fiambre.glb")
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREVIEW = ARGS[0] if len(ARGS) > 0 else os.path.join(ROOT, "godot", "shots", "fiambre_preview.png")
DIAG = ARGS[1] if len(ARGS) > 1 else None      # extra check pictures (side, low, back faces culled)


# ------------------------------------------------------------------ helpers (as make_cuatrolatas.py)
def V(x: float, y: float, z: float) -> Vector:
    """Godot car frame (x=left, y=up, z=forward) -> Blender (x, -z, y)."""
    return Vector((x, -z, y))


def make_mat(name: str, rgba, roughness=0.5, metallic=0.0):
    m = bpy.data.materials.new(name=name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    m.diffuse_color = rgba          # (what the workbench preview shows)
    return m


def add_box(bm, mat_idx, center, size, rot_xyz=(0.0, 0.0, 0.0), bevel=0.0):
    sx, sy, sz = size
    cx, cy, cz = center
    rx, ry, rz = rot_xyz
    R = Matrix.Rotation(rz, 3, 'Z') @ Matrix.Rotation(ry, 3, 'Y') @ Matrix.Rotation(rx, 3, 'X')
    hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
    corners = [
        Vector((-hx, -hy, -hz)), Vector((hx, -hy, -hz)), Vector((hx, hy, -hz)), Vector((-hx, hy, -hz)),
        Vector((-hx, -hy,  hz)), Vector((hx, -hy,  hz)), Vector((hx, hy,  hz)), Vector((-hx, hy,  hz)),
    ]
    bvs = []
    for c in corners:
        p = R @ c + Vector((cx, cy, cz))
        bvs.append(bm.verts.new(V(p.x, p.y, p.z)))
    faces = []
    edges = set()
    for fi in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (0, 4, 7, 3), (1, 2, 6, 5)):
        f = bm.faces.new([bvs[i] for i in fi])
        f.material_index = mat_idx
        faces.append(f)
        edges.update(f.edges)
    if bevel > 0.0:
        bmesh.ops.bevel(bm, geom=list(edges), offset=bevel, segments=1, affect='EDGES', clamp_overlap=True)
    return faces


def add_cyl(bm, mat_idx, center, radius, length, axis='Z', segs=12, r_end=None):
    if r_end is None:
        r_end = radius
    cx, cy, cz = center
    hl = length * 0.5
    ra, rb = [], []
    for i in range(segs):
        a = 2.0 * math.pi * i / segs
        ca, sa = math.cos(a), math.sin(a)
        if axis == 'Z':
            pa, pb = (cx + radius * ca, cy + radius * sa, cz - hl), (cx + r_end * ca, cy + r_end * sa, cz + hl)
        elif axis == 'Y':
            pa, pb = (cx + radius * ca, cy - hl, cz + radius * sa), (cx + r_end * ca, cy + hl, cz + r_end * sa)
        else:
            pa, pb = (cx - hl, cy + radius * ca, cz + radius * sa), (cx + hl, cy + r_end * ca, cz + r_end * sa)
        ra.append(bm.verts.new(V(*pa)))
        rb.append(bm.verts.new(V(*pb)))
    for i in range(segs):
        j = (i + 1) % segs
        bm.faces.new([ra[i], ra[j], rb[j], rb[i]]).material_index = mat_idx
    bm.faces.new(list(reversed(ra))).material_index = mat_idx
    bm.faces.new(rb).material_index = mat_idx


def add_rounded_rect_loop(pts_corners, r_corner=0.05, segs=2):
    """4 corner points (in loop order) -> a loop with each corner rounded."""
    out = []
    vs = [Vector(p) for p in pts_corners]
    n = len(vs)
    for i in range(n):
        p_prev, p_cur, p_next = vs[(i - 1) % n], vs[i], vs[(i + 1) % n]
        d1, d2 = p_prev - p_cur, p_next - p_cur
        rc = min(r_corner, d1.length * 0.35, d2.length * 0.35)
        a = p_cur + d1.normalized() * rc
        b = p_cur + d2.normalized() * rc
        for k in range(segs + 1):
            t = k / segs
            q = ((1.0 - t) ** 2) * a + 2.0 * (1.0 - t) * t * p_cur + (t * t) * b
            out.append((q.x, q.y, q.z))
    return out


def add_poly_pane(bm, mat_idx, pts, thick_vec):
    """A thin closed slab from a loop of points (Godot coords), pushed by thick_vec."""
    v0 = [bm.verts.new(V(*p)) for p in pts]
    tv = Vector(thick_vec)
    v1 = [bm.verts.new(V(p[0] + tv.x, p[1] + tv.y, p[2] + tv.z)) for p in pts]
    bm.faces.new(v0).material_index = mat_idx
    bm.faces.new(list(reversed(v1))).material_index = mat_idx
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([v0[i], v0[j], v1[j], v1[i]]).material_index = mat_idx


def add_tube(bm, mat_idx, pts, r, segs=6, cap=True, closed=False):
    """A round tube along a polyline (or closed loop) in Godot coords."""
    rings = []
    n = len(pts)
    for idx, pt in enumerate(pts):
        p = Vector(pt)
        if closed:
            t = (Vector(pts[(idx + 1) % n]) - Vector(pts[(idx - 1) % n])).normalized()
        elif idx == 0:
            t = (Vector(pts[1]) - p).normalized()
        elif idx == n - 1:
            t = (p - Vector(pts[idx - 1])).normalized()
        else:
            t = (Vector(pts[idx + 1]) - Vector(pts[idx - 1])).normalized()
        ref = Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((1, 0, 0))
        u = t.cross(ref).normalized()
        w = t.cross(u).normalized()
        ring = []
        for k in range(segs):
            a = 2.0 * math.pi * k / segs
            q = p + (u * math.cos(a) + w * math.sin(a)) * r
            ring.append(bm.verts.new(V(q.x, q.y, q.z)))
        rings.append(ring)
    count = n if closed else n - 1
    for i in range(count):
        r0, r1 = rings[i], rings[(i + 1) % n]
        for k in range(segs):
            kn = (k + 1) % segs
            bm.faces.new([r0[k], r0[kn], r1[kn], r1[k]]).material_index = mat_idx
    if cap and not closed:
        bm.faces.new(list(reversed(rings[0]))).material_index = mat_idx
        bm.faces.new(rings[-1]).material_index = mat_idx


def add_blob(bm, mat_idx, center, r, flat=0.7):
    """An octahedron: a flower head (8 triangles)."""
    cx, cy, cz = center
    pts = [(cx + r, cy, cz), (cx - r, cy, cz), (cx, cy + r * flat, cz), (cx, cy - r * flat, cz), (cx, cy, cz + r), (cx, cy, cz - r)]
    v = [bm.verts.new(V(*p)) for p in pts]
    for a, b, c in ((0, 2, 4), (4, 2, 1), (1, 2, 5), (5, 2, 0), (4, 3, 0), (1, 3, 4), (5, 3, 1), (0, 3, 5)):
        bm.faces.new([v[a], v[b], v[c]]).material_index = mat_idx


def add_pleats(bm, mat_idx, a, b, y0, y1, place, depth=0.028, step=0.04):
    """A pleated curtain: a zig-zag strip from a to b (along one axis), hanging from y1 down to y0.
    place(s, y, d) -> the 3D point at s along the strip, height y, pushed d away from the glass."""
    n = max(2, int(abs(b - a) / step))
    prev = None
    for i in range(n + 1):
        s = a + (b - a) * i / n
        d = depth if i % 2 else 0.0
        cur = (bm.verts.new(V(*place(s, y0, d))), bm.verts.new(V(*place(s, y1, d))))
        if prev:
            bm.faces.new([prev[0], cur[0], cur[1], prev[1]]).material_index = mat_idx
        prev = cur


def finish(name, bm, mats, skin=(), sharp_deg=34.0):
    """Normals out, flat-or-smooth by angle, into the scene."""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # the open sheets of the bodywork: their faces point away from the car's middle line
    bm.normal_update()
    for f in skin:
        if not f.is_valid:
            continue
        c = f.calc_center_median()
        gc = Vector((c.x, c.z, -c.y))
        ref = Vector((0.0, 0.75, max(-2.2, min(2.1, gc.z))))
        n = f.normal
        if Vector((n.x, n.z, -n.y)).dot(gc - ref) < 0.0:
            f.normal_flip()
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    for p in me.polygons:
        p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(sharp_deg))
    obj = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(obj)
    return obj


def lerp(a, b, t):
    return a + (b - a) * t


def clamp01(t):
    return max(0.0, min(1.0, t))


# ------------------------------------------------------------------ the measures (Godot frame, metres)
WHEEL_R = 0.33
TRACK_X = 0.760                  # wheel centres out from the middle
WF_Z, WR_Z = 1.70, -1.55         # axles: 3.25 of wheelbase
ARCH_R = 0.405
Y_SILL = 0.27
Y_BELT = 0.96
Y_ROOF = 1.47                    # the roof's side edge (its crown is 0.04 higher)
HW = 0.875                       # half width at the belt
Z_F, Z_R = 2.58, -2.58           # the body's nose and tail (the bumpers stand out to +-2.65)
Z_COWL = 1.18                    # where the bonnet meets the windscreen
Y_WB, Y_WT = 0.995, 1.415        # side windows: bottom and top
Z_B0, Z_B1 = 0.03, -0.09         # B pillar (front door glass ahead of it, the long funeral glass behind)
Z_LANDAU = -1.86                 # the blind rear quarter with the landau bar starts here
SEAT_X, SEAT_Z, SEAT_Y = 0.40, 0.33, 0.56   # driver's cushion (top), left-hand drive: +x


def hw(z, y):
    """Half width of the lower body at length z and height y (rounded corners, slight tumble-under)."""
    w = HW
    if z > 2.15:
        w -= 0.085 * clamp01((z - 2.15) / 0.45) ** 2.2
    elif z < -2.30:
        w -= 0.05 * clamp01((-2.30 - z) / 0.28) ** 2.0
    u = clamp01((y - Y_SILL) / (Y_BELT - Y_SILL))
    return w + 0.012 * math.sin(u * math.pi) - 0.035 * (1.0 - u) ** 2


def bonnet_y(x, z):
    t = clamp01((z - Z_COWL) / (Z_F - Z_COWL))
    base = 0.978 - 0.10 * t - 0.075 * (max(0.0, (t - 0.8) / 0.2) ** 2)
    ax = min(1.0, abs(x) / hw(z, Y_BELT))
    return base + 0.018 * (1.0 - ax * ax) - 0.02 * ax ** 6


def front_z(y):
    u = clamp01((y - 0.30) / (0.80 - 0.30))
    return Z_F - 0.035 * (1.0 - u) ** 2


def rear_z(y):            # lower tail, bumper to belt
    u = clamp01((y - 0.30) / (Y_BELT - 0.30))
    return Z_R + 0.02 * u


def z_ru(y):              # the tall rear door above the belt, leaning in a little
    return Z_R + 0.02 + 0.06 * clamp01((y - Y_BELT) / (Y_ROOF - Y_BELT))


def pill_x(y):            # the side of the glasshouse, narrowing to the roof
    u = clamp01((y - Y_BELT) / (Y_ROOF - Y_BELT))
    return HW - 0.11 * u ** 1.15


def z_a(y):               # A pillar line, windscreen base to roof
    return lerp(Z_COWL, 0.44, clamp01((y - 0.975) / (1.465 - 0.975)))


def arch_bottom_y(z):
    y = Y_SILL
    for wz in (WF_Z, WR_Z):
        d = abs(z - wz)
        if d < ARCH_R:
            y = max(y, WHEEL_R + math.sqrt(max(0.0, ARCH_R * ARCH_R - d * d)))
    if z > 2.30:
        y = max(y, Y_SILL + 0.04 * (z - 2.30) / 0.28)
    return y


# ------------------------------------------------------------------ wheels
def build_wheel(name, pos, is_left, mats, M):
    """A 15-16" tyre with a plain 90s steel hub cover (no badge)."""
    bm = bmesh.new()
    segs = 16
    sgn = 1.0 if is_left else -1.0

    def ring(ax, rr):
        return [bm.verts.new(V(sgn * ax, rr * math.cos(2.0 * math.pi * i / segs), rr * math.sin(2.0 * math.pi * i / segs)))
                for i in range(segs)]

    def bands(prof, mat, close=False):
        rings = [ring(ax, rr) for ax, rr in prof]
        last = len(rings) if close else len(rings) - 1
        for p in range(last):
            r0, r1 = rings[p], rings[(p + 1) % len(rings)]
            for i in range(segs):
                j = (i + 1) % segs
                bm.faces.new([r0[i], r0[j], r1[j], r1[i]]).material_index = mat
        return rings

    bands([(-0.094, 0.212), (-0.105, 0.262), (-0.097, 0.312), (-0.068, 0.330),
           (0.068, 0.330), (0.097, 0.312), (0.105, 0.262), (0.094, 0.212)], M["Tyre"], close=True)
    cover = bands([(0.090, 0.214), (0.084, 0.180), (0.070, 0.140), (0.082, 0.100), (0.094, 0.046)], M["Steel"])
    bm.faces.new(cover[-1]).material_index = M["Plastic"]                  # dark centre cap
    bm.faces.new(list(reversed(ring(-0.088, 0.214)))).material_index = M["Plastic"]     # the back, closed
    obj = finish(name, bm, mats, sharp_deg=50.0)
    obj.location = V(*pos)
    return obj


# ------------------------------------------------------------------ body
def build_body(mats, M):
    bm = bmesh.new()
    skin = []
    C = M["Carpaint"]

    def quad(a, b, c, d, mat=C, sk=True):
        f = bm.faces.new([a, b, c, d])
        f.material_index = mat
        if sk:
            skin.append(f)
        return f

    # ---- 1) bonnet and nose
    z_bon = [Z_COWL, 1.36, 1.56, 1.78, 1.98, 2.16, 2.31, 2.43, 2.52, Z_F]
    xf_b = [-1.0, -0.9, -0.72, -0.48, -0.24, 0.0, 0.24, 0.48, 0.72, 0.9, 1.0]
    grid = []
    for z in z_bon:
        w = hw(z, Y_BELT)
        grid.append([bm.verts.new(V(xf * w, bonnet_y(xf * w, z), z)) for xf in xf_b])
    for zi in range(len(grid) - 1):
        for xi in range(len(xf_b) - 1):
            quad(grid[zi][xi], grid[zi][xi + 1], grid[zi + 1][xi + 1], grid[zi + 1][xi])
    nose = [grid[-1]]
    for yn, bulge in ((0.66, 0.012), (0.48, 0.010), (0.30, 0.0)):
        ze = front_z(yn)
        w = hw(ze, yn)
        nose.append([bm.verts.new(V(xf * w, yn, ze + bulge * (1.0 - abs(xf) ** 2))) for xf in xf_b])
    for ri in range(len(nose) - 1):
        for xi in range(len(xf_b) - 1):
            quad(nose[ri][xi], nose[ri][xi + 1], nose[ri + 1][xi + 1], nose[ri + 1][xi])

    # ---- 2) the two sides below the belt, with the wheel arches
    def side_top(z):
        return bonnet_y(hw(z, Y_BELT), z) if z > Z_COWL else Y_BELT

    zs = [-2.46, -2.30, -2.12]
    for wz in (WR_Z, WF_Z):
        zs += [wz + ARCH_R * math.cos(math.pi * (1.0 - k / 10.0)) for k in range(11)]
    zs += [-0.80, -0.35, 0.10, 0.55, 0.95, 2.22, 2.36, 2.47]
    zs = sorted(set(round(v, 4) for v in zs))
    y_top_f = bonnet_y(hw(Z_F, Y_BELT), Z_F)
    for sgn in (1.0, -1.0):
        cols = []
        ys = [lerp(0.30, Y_BELT, k / 3.0) for k in range(4)]
        cols.append([bm.verts.new(V(sgn * hw(rear_z(y), y), y, rear_z(y))) for y in ys])
        for z in zs:
            y0, y1 = arch_bottom_y(z), side_top(z)
            col = []
            for k in range(4):
                y = lerp(y0, y1, k / 3.0)
                x = hw(z, Y_BELT) if (k == 3 and z > Z_COWL) else hw(z, y)
                col.append(bm.verts.new(V(sgn * x, y, z)))
            cols.append(col)
        ys = [0.30, 0.48, 0.66, y_top_f]
        cols.append([bm.verts.new(V(sgn * (hw(Z_F, Y_BELT) if k == 3 else hw(front_z(y), y)), y,
                                     Z_F if k == 3 else front_z(y))) for k, y in enumerate(ys)])
        for ci in range(len(cols) - 1):
            for k in range(3):
                quad(cols[ci][k], cols[ci + 1][k], cols[ci + 1][k + 1], cols[ci][k + 1])

        # dark wheel-well liners
        for wz in (WF_Z, WR_Z):
            out_, in_ = [], []
            for k in range(13):
                ang = math.pi * k / 12.0
                az = wz + ARCH_R * math.cos(ang)
                ay = max(Y_SILL, WHEEL_R + ARCH_R * math.sin(ang))
                out_.append(bm.verts.new(V(sgn * (hw(az, ay) - 0.004), ay, az)))
                in_.append(bm.verts.new(V(sgn * (hw(az, ay) - 0.27), ay, az)))
            for k in range(12):
                bm.faces.new([out_[k], out_[k + 1], in_[k + 1], in_[k]]).material_index = M["Plastic"]
            bm.faces.new(in_).material_index = M["Plastic"]

        # black rubbing strip, door shut lines, chrome belt trim, handle, repeater
        P = M["Plastic"]
        for z0, z1 in ((-2.42, -1.99), (-1.11, 1.26), (2.13, 2.46)):
            add_tube(bm, P, [(sgn * (hw(z0, 0.56) + 0.010), 0.56, z0), (sgn * (hw(z1, 0.56) + 0.010), 0.56, z1)], 0.020, segs=4)
        for dz in (1.20, Z_B0 - 0.04, Z_B1 - 0.01):
            add_tube(bm, P, [(sgn * (hw(dz, Y_BELT) + 0.003), Y_BELT - 0.01, dz), (sgn * (hw(dz, 0.29) + 0.003), 0.29, dz)], 0.004, segs=4)
        add_tube(bm, M["Chrome"], [(sgn * (hw(z, 0.95) + 0.006), 0.95, z) for z in (z_ru(0.95) + 0.02, -1.0, 0.0, 1.17)], 0.008, segs=5)
        add_box(bm, P, (sgn * (hw(0.12, 0.87) + 0.012), 0.87, 0.12), (0.018, 0.028, 0.13))
        add_box(bm, M["Indicator"], (sgn * (hw(2.20, 0.80) + 0.004), 0.80, 2.20), (0.012, 0.024, 0.07))

    # ---- 3) the lower tail (bumper to belt)
    xf_t = [-1.0, -0.8, -0.5, -0.2, 0.2, 0.5, 0.8, 1.0]
    tail = []
    for k in range(4):
        y = lerp(0.30, Y_BELT, k / 3.0)
        z = rear_z(y)
        w = hw(z, y)
        tail.append([bm.verts.new(V(xf * w, y, z - 0.012 * (1.0 - abs(xf) ** 2))) for xf in xf_t])
    for k in range(3):
        for xi in range(len(xf_t) - 1):
            quad(tail[k][xi], tail[k + 1][xi], tail[k + 1][xi + 1], tail[k][xi + 1])
    for sgn in (1.0, -1.0):     # rear door shut lines
        add_tube(bm, M["Plastic"], [(sgn * 0.70, 0.36, rear_z(0.36) - 0.004), (sgn * 0.70, Y_BELT - 0.005, rear_z(Y_BELT) - 0.004)], 0.004, segs=4)

    # ---- 4) underbody, sill to sill and out to both bumpers (tyres left clear)
    U = M["Plastic"]
    za0, za1 = WR_Z + ARCH_R, WF_Z - ARCH_R                                        # between the arches
    add_box(bm, U, (0.0, 0.26, (za0 + za1) / 2), (2 * 0.86, 0.03, za1 - za0))      # between the wheels, full width
    add_box(bm, U, (0.0, 0.26, 0.0), (2 * 0.60, 0.03, 2 * 2.60))                   # the middle, end to end
    add_box(bm, U, (0.0, 0.26, (-2.60 + WR_Z - ARCH_R) / 2), (2 * 0.85, 0.03, (WR_Z - ARCH_R) + 2.60))   # behind the rear wheels
    add_box(bm, U, (0.0, 0.26, (2.64 + WF_Z + ARCH_R) / 2), (2 * 0.80, 0.03, 2.64 - (WF_Z + ARCH_R)))    # ahead of the front wheels

    # ---- 5) glasshouse: bands of paint round the glass, the roof, the pillars
    W = M["Window"]
    for sgn in (1.0, -1.0):
        def S(z, y, d=0.0):
            return (sgn * (pill_x(y) - d), y, z)
        inward = lambda y: (-sgn * 0.012, 0.0, 0.0)
        # belt band, cant band, B pillar, blind landau quarter (all painted, 12 mm thick)
        add_poly_pane(bm, C, [S(z_a(0.955), 0.955), S(z_ru(0.955), 0.955), S(z_ru(Y_WB), Y_WB), S(z_a(Y_WB), Y_WB)], inward(0))
        add_poly_pane(bm, C, [S(z_a(Y_WT), Y_WT), S(z_ru(Y_WT), Y_WT), S(z_ru(Y_ROOF), Y_ROOF), S(z_a(Y_ROOF), Y_ROOF)], inward(0))
        add_poly_pane(bm, C, [S(Z_B0, Y_WB), S(Z_B1, Y_WB), S(Z_B1, Y_WT), S(Z_B0, Y_WT)], inward(0))
        add_poly_pane(bm, C, [S(Z_LANDAU, Y_WB), S(z_ru(Y_WB), Y_WB), S(z_ru(Y_WT), Y_WT), S(Z_LANDAU, Y_WT)], inward(0))
        # glass: the front door, and the long funeral window (tucked 8 mm in, 10 mm under the bands)
        e, d = 0.010, 0.008
        for loop in ([S(z_a(Y_WB - e) - 0.01, Y_WB - e, d), S(Z_B0 - e, Y_WB - e, d), S(Z_B0 - e, Y_WT + e, d), S(z_a(Y_WT + e) - 0.01, Y_WT + e, d)],
                     [S(Z_B1 + e, Y_WB - e, d), S(Z_LANDAU - e, Y_WB - e, d), S(Z_LANDAU - e, Y_WT + e, d), S(Z_B1 + e, Y_WT + e, d)]):
            add_poly_pane(bm, W, loop, (-sgn * 0.005, 0.0, 0.0))
        # black seals round both
        for zf, z1 in ((z_a, Z_B0), (lambda y: Z_B1, Z_LANDAU)):
            seal = add_rounded_rect_loop([S(zf(Y_WB), Y_WB, -0.002), S(z1, Y_WB, -0.002),
                                          S(z1, Y_WT, -0.002), S(zf(Y_WT), Y_WT, -0.002)], 0.02, 1)
            add_tube(bm, M["Plastic"], seal, 0.008, segs=4, closed=True)

        # A pillar, D pillar and the roof's side rail (painted tubes over the corners)
        add_tube(bm, C, [(sgn * (pill_x(0.975) - 0.02), 0.975, Z_COWL - 0.005), (sgn * (pill_x(1.462) - 0.02), 1.462, 0.445)], 0.036, segs=6)
        add_tube(bm, C, [(sgn * (pill_x(y) - 0.022), y, z_ru(y) + 0.022) for y in (0.955, 1.20, 1.458)], 0.030, segs=6)
        add_tube(bm, C, [(sgn * (pill_x(1.462) - 0.012), 1.462, z) for z in (0.43, -1.0, z_ru(1.462) + 0.02)], 0.026, segs=6)

        # the chrome landau "S" bar on the blind quarter (a long S: forward-low, curling up and back)
        p0, p1, p2, p3 = Vector((-1.94, 1.07)), Vector((-2.56, 1.02)), Vector((-1.85, 1.40)), Vector((-2.46, 1.355))
        sb = []
        for k in range(15):
            t = k / 14.0
            q = ((1 - t) ** 3) * p0 + 3 * ((1 - t) ** 2) * t * p1 + 3 * (1 - t) * t * t * p2 + (t ** 3) * p3
            sb.append((sgn * (pill_x(q.y) + 0.012), q.y, q.x))
        add_tube(bm, M["Chrome"], sb, 0.021, segs=6)
        for (ez, ey) in ((p0.x, p0.y), (p3.x, p3.y)):
            add_cyl(bm, M["Chrome"], (sgn * (pill_x(ey) + 0.008), ey, ez), 0.032, 0.028, axis='X', segs=8)

        # grey pleated curtains, drawn halfway: bunched at both ends of the long window, a valance on top
        def place(s, y, dd, sgn=sgn):
            return (sgn * (pill_x(y) - 0.045 - dd), y, s)
        add_pleats(bm, M["Curtain"], Z_B1 - 0.02, -0.52, Y_WB + 0.005, Y_WT - 0.005, place)
        add_pleats(bm, M["Curtain"], -1.42, Z_LANDAU + 0.02, Y_WB + 0.005, Y_WT - 0.005, place)
        add_pleats(bm, M["Curtain"], Z_B1 - 0.02, Z_LANDAU + 0.02, Y_WT - 0.11, Y_WT - 0.005, place, depth=0.018, step=0.05)
        for tz in (-0.52, -1.42):        # the tie-backs
            add_box(bm, M["Chrome"], (sgn * (pill_x(1.15) - 0.06), 1.15, tz), (0.03, 0.02, 0.05))

        # mirror (both sides, so the box stays centred), on a black arm
        add_tube(bm, M["Plastic"], [(sgn * 0.855, 1.00, 1.10), (sgn * 0.875, 1.03, 1.06)], 0.012, segs=4)
        add_box(bm, M["Plastic"], (sgn * 0.868, 1.055, 1.045), (0.114, 0.12, 0.06), rot_xyz=(0.0, sgn * -0.12, 0.0), bevel=0.012)
        add_box(bm, M["Chrome"], (sgn * 0.868, 1.055, 1.012), (0.096, 0.10, 0.006), rot_xyz=(0.0, sgn * -0.12, 0.0))

    # roof: one crowned panel
    xf_r = [-1.0, -0.8, -0.5, -0.2, 0.2, 0.5, 0.8, 1.0]
    z_roof = [0.44, 0.20, -0.40, -1.10, -1.80, -2.30, z_ru(Y_ROOF)]
    rg = []
    for z in z_roof:
        rg.append([bm.verts.new(V(xf * pill_x(Y_ROOF), Y_ROOF - 0.004 + 0.042 * math.cos(xf * math.pi * 0.5), z)) for xf in xf_r])
    for zi in range(len(rg) - 1):
        for xi in range(len(xf_r) - 1):
            quad(rg[zi][xi], rg[zi][xi + 1], rg[zi + 1][xi + 1], rg[zi + 1][xi])
    # windscreen and rear headers
    add_tube(bm, C, [(xf * (pill_x(1.462) - 0.02), 1.462 + 0.03 * math.cos(xf * math.pi * 0.5), 0.445) for xf in (-1.0, -0.5, 0.0, 0.5, 1.0)], 0.030, segs=6)
    add_tube(bm, C, [(xf * (pill_x(1.458) - 0.02), 1.458 + 0.03 * math.cos(xf * math.pi * 0.5), z_ru(1.458) + 0.02) for xf in (-1.0, -0.5, 0.0, 0.5, 1.0)], 0.028, segs=6)

    # windscreen + seal, cowl vent, wipers
    ws = add_rounded_rect_loop([(0.83, 0.985, 1.165), (-0.83, 0.985, 1.165), (-0.725, 1.445, 0.458), (0.725, 1.445, 0.458)], 0.05, 2)
    add_poly_pane(bm, W, ws, (0.0, -0.004, -0.004))
    add_tube(bm, M["Plastic"], ws, 0.010, segs=4, closed=True)
    add_box(bm, M["Plastic"], (0.0, 0.985, 1.215), (1.62, 0.03, 0.09), rot_xyz=(0.2, 0.0, 0.0))
    for wx in (0.10, -0.42):
        add_tube(bm, M["Plastic"], [(wx, 1.000, 1.16), (wx + 0.25, 1.030, 1.12), (wx + 0.50, 1.055, 1.085)], 0.007, segs=4)

    # the tall rear door: glass framed by painted strips (nothing opaque behind the glass)
    def R(x, y, d=0.0):
        return (x, y, z_ru(y) + d)
    gx0, gx1 = 0.61, 0.57         # glass half width at the bottom and the top
    add_poly_pane(bm, C, [R(-pill_x(0.955), 0.955), R(pill_x(0.955), 0.955), R(pill_x(Y_WB), Y_WB), R(-pill_x(Y_WB), Y_WB)], (0.0, 0.0, 0.012))
    add_poly_pane(bm, C, [R(-pill_x(Y_WT), Y_WT), R(pill_x(Y_WT), Y_WT), R(pill_x(Y_ROOF), Y_ROOF), R(-pill_x(Y_ROOF), Y_ROOF)], (0.0, 0.0, 0.012))
    for sgn in (1.0, -1.0):
        add_poly_pane(bm, C, [R(sgn * gx0, Y_WB), R(sgn * pill_x(Y_WB), Y_WB), R(sgn * pill_x(Y_WT), Y_WT), R(sgn * gx1, Y_WT)], (0.0, 0.0, 0.012))
    rgl = add_rounded_rect_loop([R(gx0 + 0.01, Y_WB - 0.01, 0.006), R(-gx0 - 0.01, Y_WB - 0.01, 0.006),
                                 R(-gx1 - 0.01, Y_WT + 0.01, 0.006), R(gx1 + 0.01, Y_WT + 0.01, 0.006)], 0.015, 1)
    add_poly_pane(bm, W, rgl, (0.0, 0.0, 0.004))
    add_tube(bm, M["Plastic"], add_rounded_rect_loop([R(gx0, Y_WB, -0.002), R(-gx0, Y_WB, -0.002), R(-gx1, Y_WT, -0.002), R(gx1, Y_WT, -0.002)], 0.02, 1),
             0.008, segs=4, closed=True)
    for sgn in (1.0, -1.0):        # curtains bunched at the sides of the rear glass, and its valance
        def placer(s, y, dd):
            return (s, y, z_ru(y) + 0.05 + dd)
        add_pleats(bm, M["Curtain"], sgn * 0.60, sgn * 0.34, Y_WB + 0.005, Y_WT - 0.005, placer)
    add_pleats(bm, M["Curtain"], -0.60, 0.60, Y_WT - 0.10, Y_WT - 0.005, lambda s, y, dd: (s, y, z_ru(y) + 0.05 + dd), depth=0.018, step=0.05)
    add_box(bm, M["Chrome"], (0.0, 0.90, rear_z(0.90) - 0.012), (0.20, 0.03, 0.02))      # rear door handle

    # ---- 6) front face: made-up grille, square lamps, black bumper
    gz = front_z(0.62) + 0.004
    add_box(bm, M["Plastic"], (0.0, 0.625, gz), (0.74, 0.15, 0.02))
    gl = add_rounded_rect_loop([(0.37, 0.55, gz + 0.010), (-0.37, 0.55, gz + 0.010), (-0.37, 0.70, gz + 0.010), (0.37, 0.70, gz + 0.010)], 0.03, 1)
    add_tube(bm, M["Chrome"], gl, 0.011, segs=4, closed=True)
    for k in range(4):
        add_box(bm, M["Chrome"], (0.0, 0.575 + 0.033 * k, gz + 0.012), (0.70, 0.008, 0.008))
    add_box(bm, M["Chrome"], (0.0, 0.625, gz + 0.016), (0.11, 0.04, 0.012))           # a plain plate in the middle, no badge
    for sgn in (1.0, -1.0):
        hx = sgn * 0.585
        hz = front_z(0.63)
        add_box(bm, M["Plastic"], (hx, 0.63, hz), (0.36, 0.16, 0.03))
        add_box(bm, M["Headlight"], (hx - sgn * 0.02, 0.632, hz + 0.012), (0.27, 0.13, 0.016))
        add_box(bm, M["Indicator"], (sgn * 0.80, 0.63, hz - 0.06), (0.05, 0.12, 0.10))
    add_box(bm, M["Plastic"], (0.0, 0.40, 2.585), (1.78, 0.24, 0.11), bevel=0.03)       # front bumper (to 2.63)
    for sgn in (1.0, -1.0):
        add_box(bm, M["Plastic"], (sgn * 0.825, 0.40, 2.36), (0.10, 0.22, 0.38), bevel=0.02)
        add_box(bm, M["Plastic"], (sgn * 0.50, 0.335, 2.638), (0.30, 0.05, 0.01))        # air slots
    add_box(bm, M["Chrome"], (0.0, 0.47, 2.642), (1.40, 0.016, 0.006))
    add_box(bm, M["Plate"], (0.0, 0.38, 2.644), (0.52, 0.11, 0.012))

    # ---- 7) the back: tall estate lamps, plate, bumper, exhaust
    for sgn in (1.0, -1.0):
        tx = sgn * 0.735
        add_box(bm, M["Plastic"], (tx, 0.74, rear_z(0.74) - 0.010), (0.21, 0.40, 0.025))
        add_box(bm, M["Taillight"], (tx, 0.79, rear_z(0.79) - 0.020), (0.18, 0.26, 0.016))
        add_box(bm, M["Indicator"], (tx, 0.615, rear_z(0.615) - 0.020), (0.18, 0.07, 0.016))
        add_box(bm, M["Headlight"], (tx, 0.555, rear_z(0.555) - 0.020), (0.18, 0.04, 0.016))
    add_box(bm, M["Plate"], (0.0, 0.56, rear_z(0.56) - 0.012), (0.52, 0.11, 0.012))
    add_box(bm, M["Plastic"], (0.0, 0.40, -2.585), (1.78, 0.24, 0.11), bevel=0.03)      # rear bumper (to -2.63)
    for sgn in (1.0, -1.0):
        add_box(bm, M["Plastic"], (sgn * 0.825, 0.40, -2.38), (0.10, 0.22, 0.34), bevel=0.02)
    add_box(bm, M["Chrome"], (0.0, 0.47, -2.647), (1.40, 0.016, 0.006))
    add_cyl(bm, M["Steel"], (0.52, 0.235, -2.50), 0.028, 0.20, axis='Z', segs=8)

    # ---- 8) inside: cab and funeral compartment
    I = M["Interior"]
    add_box(bm, I, (0.0, 0.33, 0.50), (1.68, 0.06, 1.40))                               # cab floor
    add_box(bm, I, (0.0, 0.47, -1.36), (1.16, 0.30, 2.32))                              # the deck (top at 0.62), between the wheel wells
    add_box(bm, I, (0.0, 0.76, -0.205), (1.68, 0.80, 0.04))                              # partition behind the seats
    add_box(bm, I, (0.0, 1.448, -1.03), (1.48, 0.016, 2.90))                             # headliner
    add_box(bm, I, (0.0, 0.79, -2.53), (1.60, 0.34, 0.02))                               # inside of the rear door
    for sgn in (1.0, -1.0):
        add_box(bm, I, (sgn * 0.835, 0.860, -1.36), (0.02, 0.20, 2.30))                  # compartment side liners (above the wheels)
        add_box(bm, I, (sgn * 0.70, 0.750, -1.36), (0.26, 0.02, 2.30))                   # shelves over the wheel wells
        add_box(bm, I, (sgn * 0.840, 0.65, 0.48), (0.02, 0.60, 1.34))                    # door cards
    for sgn in (1.0, -1.0):                                                              # chrome coffin rails with rollers
        rx = sgn * 0.24
        add_tube(bm, M["Chrome"], [(rx, 0.640, -0.30), (rx, 0.640, -2.44)], 0.014, segs=6)
        for rz in (-0.55, -1.05, -1.55, -2.05):
            add_cyl(bm, M["Chrome"], (rx, 0.645, rz), 0.020, 0.05, axis='X', segs=8)
        add_box(bm, M["Chrome"], (rx, 0.665, -0.28), (0.05, 0.05, 0.03))                 # stop pins
    # seats
    for sx in (SEAT_X, -SEAT_X):
        add_box(bm, I, (sx, 0.42, SEAT_Z), (0.44, 0.12, 0.30))
        add_box(bm, I, (sx, SEAT_Y - 0.06, SEAT_Z), (0.50, 0.12, 0.50), bevel=0.02)
        add_box(bm, I, (sx, 0.86, 0.045), (0.50, 0.62, 0.12), rot_xyz=(-0.20, 0.0, 0.0), bevel=0.02)
        add_box(bm, I, (sx, 1.25, -0.02), (0.26, 0.15, 0.09), rot_xyz=(-0.20, 0.0, 0.0))
    # dashboard, binnacle, steering wheel (left-hand drive), gear lever
    add_box(bm, I, (0.0, 0.86, 1.02), (1.66, 0.22, 0.34))
    add_box(bm, I, (0.0, 0.66, 0.98), (0.30, 0.40, 0.26))
    add_box(bm, M["Plastic"], (SEAT_X, 1.000, 0.86), (0.30, 0.09, 0.08))
    swc = Vector((SEAT_X, 0.96, 0.74))
    tilt = math.radians(28.0)
    ax_u = Vector((1.0, 0.0, 0.0))
    ax_v = Vector((0.0, math.cos(tilt), math.sin(tilt)))         # wheel plane leans back toward the driver
    rim = [tuple(swc + (ax_u * math.cos(2 * math.pi * k / 14) + ax_v * math.sin(2 * math.pi * k / 14)) * 0.19) for k in range(14)]
    add_tube(bm, M["Plastic"], rim, 0.018, segs=5, closed=True)
    add_tube(bm, M["Plastic"], [tuple(swc - ax_u * 0.18), tuple(swc + ax_u * 0.18)], 0.016, segs=4)
    n_axis = ax_u.cross(ax_v)
    add_tube(bm, M["Plastic"], [tuple(swc), tuple(swc + n_axis * 0.26)], 0.03, segs=6)
    add_box(bm, M["Plastic"], (0.0, 0.88, 0.65), (0.04, 0.16, 0.04), rot_xyz=(0.3, 0.0, 0.0))

    return finish("body", bm, mats, skin=skin)


# ------------------------------------------------------------------ cargo: the coffin and its wreath
def build_cargo(mats, M):
    bm = bmesh.new()
    # coffin, head forward: a hexagon in plan, lid raised and bevelled
    hex_pts = [(0.22, -0.34), (0.30, -0.80), (0.19, -2.30), (-0.19, -2.30), (-0.30, -0.80), (-0.22, -0.34)]
    zc = -1.32
    loops = []
    for sc, y in ((0.95, 0.660), (1.0, 0.690), (1.0, 1.035), (1.045, 1.047), (1.045, 1.072), (0.86, 1.15)):
        loops.append([bm.verts.new(V(x * sc, y, zc + (z - zc) * (1.0 + (sc - 1.0) * 0.08))) for x, z in hex_pts])
    for li in range(len(loops) - 1):
        for i in range(6):
            j = (i + 1) % 6
            bm.faces.new([loops[li][i], loops[li][j], loops[li + 1][j], loops[li + 1][i]]).material_index = M["Wood"]
    bm.faces.new(list(reversed(loops[0]))).material_index = M["Wood"]
    bm.faces.new(loops[-1]).material_index = M["Wood"]
    # chrome handle bars along both sides
    for sgn in (1.0, -1.0):
        for (x0, z0), (x1, z1) in (((0.22, -0.40), (0.30, -0.80)), ((0.30, -0.86), (0.195, -2.20))):
            a = Vector((sgn * x0, 0.86, z0))
            b = Vector((sgn * x1, 0.86, z1))
            nrm = Vector((sgn * (z1 - z0), 0.0, -sgn * (x1 - x0))).normalized()
            if nrm.x * sgn < 0:
                nrm = -nrm
            add_tube(bm, M["Chrome"], [tuple(a + nrm * 0.03), tuple(b + nrm * 0.03)], 0.011, segs=5)
    # the wreath: a ring of leaves lying on the lid, white and purple flowers round it
    wc = Vector((0.0, 1.185, -1.05))
    R0, r0 = 0.20, 0.045
    segs, tsegs = 14, 5
    rings = []
    for i in range(segs):
        a = 2 * math.pi * i / segs
        dirv = Vector((math.cos(a), 0.0, math.sin(a)))
        ring = []
        for k in range(tsegs):
            b = 2 * math.pi * k / tsegs
            p = wc + dirv * (R0 + r0 * math.cos(b)) + Vector((0.0, r0 * math.sin(b) * 0.8, 0.0))
            ring.append(bm.verts.new(V(*p)))
        rings.append(ring)
    for i in range(segs):
        for k in range(tsegs):
            r_a, r_b = rings[i], rings[(i + 1) % segs]
            kn = (k + 1) % tsegs
            bm.faces.new([r_a[k], r_b[k], r_b[kn], r_a[kn]]).material_index = M["Leaves"]
    for i in range(16):
        a = 2 * math.pi * (i + 0.5) / 16
        rr = R0 + (0.022 if i % 2 else -0.018)
        p = wc + Vector((math.cos(a) * rr, 0.034, math.sin(a) * rr))
        add_blob(bm, M["Flowers"] if i % 3 else M["Flowers_Purple"], tuple(p), 0.040)
    # a small spray at the foot of the lid
    sc = Vector((0.0, 1.165, -1.95))
    add_box(bm, M["Leaves"], tuple(sc), (0.22, 0.04, 0.30), bevel=0.0)
    for k, (dx, dz) in enumerate(((0.0, 0.0), (0.07, 0.08), (-0.07, 0.08), (0.07, -0.08), (-0.07, -0.08), (0.0, 0.13), (0.0, -0.13))):
        add_blob(bm, M["Flowers_Purple"] if k % 2 else M["Flowers"], (sc.x + dx, sc.y + 0.035, sc.z + dz), 0.042)
    return finish("cargo", bm, mats, sharp_deg=40.0)


# ------------------------------------------------------------------ measures, for the report
def godot_box(objs):
    lo = Vector((1e9, 1e9, 1e9))
    hi = -lo
    for o in objs:
        for v in o.data.vertices:
            w = o.matrix_world @ v.co
            g = Vector((w.x, w.z, -w.y))
            lo = Vector((min(lo[i], g[i]) for i in range(3)))
            hi = Vector((max(hi[i], g[i]) for i in range(3)))
    return lo, hi


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


# ------------------------------------------------------------------ preview
def look_at(cam_obj, target):
    d = Vector(target) - cam_obj.location
    cam_obj.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()


def render_view(path, loc, target, lens=40, ortho=None, res=(900, 560), cull=False):
    scn = bpy.context.scene
    cam = bpy.data.objects.get("prev_cam")
    if cam is None:
        cd = bpy.data.cameras.new("prev_cam")
        cam = bpy.data.objects.new("prev_cam", cd)
        scn.collection.objects.link(cam)
        scn.camera = cam
    cam.location = Vector(loc)
    look_at(cam, target)
    if ortho:
        cam.data.type = 'ORTHO'
        cam.data.ortho_scale = ortho
    else:
        cam.data.type = 'PERSP'
        cam.data.lens = lens
    scn.render.resolution_x, scn.render.resolution_y = res
    scn.display.shading.show_backface_culling = cull
    scn.render.filepath = path
    bpy.ops.render.render(write_still=True)


def preview(out_png, diag):
    import numpy as np
    scn = bpy.context.scene
    scn.render.engine = 'BLENDER_WORKBENCH'
    scn.render.image_settings.file_format = 'PNG'
    scn.render.film_transparent = False
    sh = scn.display.shading
    sh.light = 'STUDIO'
    sh.color_type = 'MATERIAL'
    sh.show_cavity = True
    sh.show_shadows = False
    w = bpy.data.worlds.new("prev_world")
    w.color = (0.62, 0.66, 0.70)
    scn.world = w
    # preview-only looks (after the export): see-through glass, a mid-grey paint
    for m in bpy.data.materials:
        if m.name == "Window":
            m.diffuse_color = (0.20, 0.28, 0.32, 0.28)
            try:
                m.surface_render_method = 'BLENDED'
            except Exception:
                pass
            try:
                m.blend_method = 'BLEND'
            except Exception:
                pass
        if m.name == "Carpaint":
            m.diffuse_color = (0.30, 0.31, 0.33, 1.0)
    me = bpy.data.meshes.new("prev_ground")
    bm = bmesh.new()
    vs = [bm.verts.new((x, y, -0.001)) for x, y in ((-6, -6), (6, -6), (6, 6), (-6, 6))]
    bm.faces.new(vs)
    bm.to_mesh(me)
    bm.free()
    g = bpy.data.objects.new("prev_ground", me)
    gm = bpy.data.materials.new("prev_ground")
    gm.diffuse_color = (0.55, 0.53, 0.48, 1.0)
    me.materials.append(gm)
    scn.collection.objects.link(g)

    tmp = diag or os.path.dirname(out_png)
    os.makedirs(tmp, exist_ok=True)
    a = os.path.join(tmp, "_fiambre_a.png")
    b = os.path.join(tmp, "_fiambre_b.png")
    tgt = (0.0, 0.0, 0.70)
    # Blender frame: the nose is -Y, the car's left (+x in Godot) is +X
    render_view(a, (6.2, -6.6, 2.3), tgt, lens=52)
    render_view(b, (-6.2, 6.6, 2.5), tgt, lens=52)
    imgs = [bpy.data.images.load(p) for p in (a, b)]
    W0, H0 = imgs[0].size
    arr = []
    for im in imgs:
        px = np.empty(W0 * H0 * 4, dtype=np.float32)
        im.pixels.foreach_get(px)
        arr.append(px.reshape(H0, W0, 4))
    both = np.concatenate(arr, axis=1)
    out = bpy.data.images.new("fiambre_preview", width=2 * W0, height=H0, alpha=True)
    out.pixels.foreach_set(both.ravel())
    out.filepath_raw = out_png
    out.file_format = 'PNG'
    out.save()
    if diag:
        render_view(os.path.join(diag, "side.png"), (11.0, 0.0, 0.75), (0.0, 0.0, 0.75), ortho=6.0, res=(1400, 520))
        render_view(os.path.join(diag, "low.png"), (4.5, -5.5, 0.15), (0.0, 0.0, 0.45), lens=35)
        render_view(os.path.join(diag, "cull_a.png"), (6.2, -6.6, 2.3), tgt, cull=True)
        render_view(os.path.join(diag, "cull_b.png"), (-6.2, 6.6, 2.5), tgt, cull=True)
        render_view(os.path.join(diag, "top.png"), (0.0, 0.0, 12.0), (0.0, 0.0, 0.0), ortho=6.0, res=(700, 1000))
        render_view(os.path.join(diag, "rear.png"), (0.0, 9.0, 1.0), (0.0, 0.0, 0.8), lens=60)
        g.hide_render = True
        render_view(os.path.join(diag, "under.png"), (0.0, 0.0, -9.0), (0.0, 0.0, 0.0), ortho=6.0, res=(700, 1000))
        g.hide_render = False
        render_view(os.path.join(diag, "quarter.png"), (3.0, 3.2, 1.2), (0.76, 1.9, 0.75), lens=50)
        render_view(os.path.join(diag, "front.png"), (0.0, -9.0, 1.0), (0.0, 0.0, 0.8), lens=60)
    else:
        for p in (a, b):
            os.remove(p)


# ------------------------------------------------------------------ main
def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mat_specs = [
        ("Carpaint",       (0.05, 0.05, 0.06, 1.0), 0.18, 0.30),      # black lacquer by default (repainted in Godot)
        ("Window",         (0.08, 0.12, 0.15, 1.0), 0.15, 0.10),
        ("Plastic",        (0.07, 0.07, 0.08, 1.0), 0.80, 0.02),
        ("Chrome",         (0.86, 0.87, 0.90, 1.0), 0.15, 0.90),
        ("Steel",          (0.66, 0.68, 0.71, 1.0), 0.40, 0.55),
        ("Headlight",      (0.96, 0.95, 0.90, 1.0), 0.12, 0.05),
        ("Taillight",      (0.76, 0.08, 0.08, 1.0), 0.18, 0.05),
        ("Indicator",      (0.92, 0.52, 0.08, 1.0), 0.20, 0.05),
        ("Plate",          (0.92, 0.91, 0.88, 1.0), 0.50, 0.00),
        ("Tyre",           (0.09, 0.09, 0.10, 1.0), 0.90, 0.00),
        ("Interior",       (0.12, 0.12, 0.13, 1.0), 0.85, 0.00),
        ("Curtain",        (0.56, 0.57, 0.59, 1.0), 0.90, 0.00),
        ("Wood",           (0.20, 0.09, 0.04, 1.0), 0.35, 0.00),
        ("Flowers",        (0.95, 0.95, 0.92, 1.0), 0.70, 0.00),
        ("Flowers_Purple", (0.42, 0.16, 0.55, 1.0), 0.70, 0.00),
        ("Leaves",         (0.13, 0.32, 0.12, 1.0), 0.80, 0.00),
    ]
    mats = [make_mat(*sp) for sp in mat_specs]
    M = {sp[0]: i for i, sp in enumerate(mat_specs)}

    body = build_body(mats, M)
    cargo = build_cargo(mats, M)
    wheels = [
        build_wheel("wheel_fl", ( TRACK_X, WHEEL_R, WF_Z), True,  mats, M),
        build_wheel("wheel_fr", (-TRACK_X, WHEEL_R, WF_Z), False, mats, M),
        build_wheel("wheel_bl", ( TRACK_X, WHEEL_R, WR_Z), True,  mats, M),
        build_wheel("wheel_br", (-TRACK_X, WHEEL_R, WR_Z), False, mats, M),
    ]

    os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format='GLB',
        export_yup=True,
        export_apply=True,
        export_normals=True,
    )
    objs = [body, cargo] + wheels
    lo, hi = godot_box(objs)
    lo_b, hi_b = godot_box([body])
    print("EXPORTED", OUT_GLB)
    for o in objs:
        g = o.location
        print(f"  {o.name:9s} tris={tris(o):5d}  origin(godot)=({g.x:.3f}, {g.z:.3f}, {-g.y:.3f})")
    print(f"  TOTAL tris={sum(tris(o) for o in objs)}")
    print(f"  AABB all  lo=({lo.x:.3f},{lo.y:.3f},{lo.z:.3f}) hi=({hi.x:.3f},{hi.y:.3f},{hi.z:.3f}) size=({hi.x-lo.x:.3f},{hi.y-lo.y:.3f},{hi.z-lo.z:.3f})")
    print(f"  AABB body lo=({lo_b.x:.3f},{lo_b.y:.3f},{lo_b.z:.3f}) hi=({hi_b.x:.3f},{hi_b.y:.3f},{hi_b.z:.3f})")
    print("  materials:", [m.name for m in bpy.data.materials])

    preview(PREVIEW, DIAG)
    print("PREVIEW", PREVIEW)


if __name__ == "__main__":
    main()
