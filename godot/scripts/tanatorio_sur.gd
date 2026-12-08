extends "res://scripts/parcela.gd"
## The second funeral home, at the south end of the Carretera Antigua across from the blue nave (Catastro 4402072; the
## user, 6 Dec 2026: «Pasárselos también»; 7 Dec: «Si, vamos con eso»). By hand, as Street View 2024 shows it (Pretil's
## notes, gasolinera_sur/) and the orthophoto. Its boards say «TANATORIO» only: no firm, no phones.
##   - the main block (north): a glass front to its car park under a white fascia with the name; the way in on its east
##     side, glass doors under a white porch on two columns, steps; white render elsewhere on a grey foot;
##   - the wing (south-east): white, the garage's wide grey shutter to the lane; a taller peach block at its north end
##     beside the way in;
##   - the front garden: a lawn with palms, an olive and round trees, a path to the porch, a low wall with a mesh fence
##     on the lane; the lane between it and the road's pavement;
##   - the car park north of it: asphalt, white bays, white walls round it, a cedar;
##   - the steel silos behind it (the neighbour's, x 305-335; nobody else builds them): three tall, three lower, rails
##     round their tops.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4402072VJ5740S"

# the frame: the main block's north-west corner, along its north face (x, east), across (z, south)
const O := Vector2(314.36, -1204.15)
const U := Vector2(0.97612, 0.21723)
const MAIN := [Vector2(0, 0), Vector2(25.09, 0), Vector2(25.13, 9.98), Vector2(22.9, 9.98), Vector2(22.9, 20.24), Vector2(-0.96, 19.64)]
const WING := [Vector2(22.925, 9.98), Vector2(25.13, 9.98), Vector2(31.69, 9.52), Vector2(31.72, 22.36), Vector2(22.73, 23.02), Vector2(22.925, 20.24)]
const TOWER := [Vector2(25.15, 9.97), Vector2(29.0, 9.7), Vector2(29.0, 13.2), Vector2(25.15, 13.2)]       # the peach block
const MAIN_H := 4.6
const WING_H := 5.0
const TOWER_H := 6.3
const FLOOR := 0.45                 # the floor inside, over the ground at the door (the steps)
const DOOR_Z := [3.6, 6.4]          # the glass doors in the east face (z)
const PORCH := [2.6, 7.6, 2.7]      # the porch: from z, to z, how far out (x)
# the road (Carretera Antigua) along the plot: its middle, its way north, out to the west
const R0 := Vector2(391.0, -1147.0)
const RD := Vector2(-0.40867, -0.91268)
const RN := Vector2(-0.91268, 0.40867)
const RIB := 8.7                    # its pavement ribbon reaches this far from its middle...
const LANE := 14.6                  # ...the lane's asphalt from there to here, then the kerb, the fence
const FENCE := 15.0
const T0 := 28.0                    # (along the road: where the lane begins and ends)
const T1 := 88.0
const PARK_V := -19.0               # the car park's north wall (z of the frame)
const GARDEN_S := 22.4              # the garden's south end (z), the wing's south face
const GATE_V := [3.2, 6.8]          # the path from the porch to the gateway (z)
const MOUTH_V := [-12.5, -6.0]      # the car park's mouth on the lane (z)
const V_LOW := 0.5                  # the fence's low wall over the ground...
const V_RAIL := 1.0                 # ...and its railing over that
const BAY_W := 2.5                  # the car park's bays: their width; the lines along the west wall (z, from, to)...
const BAYS_W := [-5.0, -15.0]
const BAYS_N := [4.5, 22.0]         # ...and along the north one (x, from, to)
const CarS = preload("res://scripts/car.gd")
const MAKES := ["panda", "panda", "cuatrolatas", "z15", "z15", "julietta"]
const UNSEEN := 40.0                # cars come and go where you are not looking
# the silos (frame): middle, radius, height of the drum
const SILOS := [[Vector2(4.5, 28.6), 3.1, 13.0], [Vector2(11.4, 28.6), 3.1, 13.0], [Vector2(18.3, 28.6), 3.1, 13.0],
	[Vector2(3.5, 35.2), 2.2, 10.0], [Vector2(8.6, 35.2), 2.2, 10.0], [Vector2(13.7, 35.2), 2.2, 10.0]]
const LIFT := 0.015
const KERB := 0.1

const WHITE := 0xf2f1ec
const GREY_FOOT := 0x8e8f8c
const LETTERS := 0x1f4fa0
const IRON_DARK := 0x2a2c2e

var parts_built: Array = []         # (self-test)
var silos := 0
var trees := 0
var lawn := 0.0
var walls_m := 0.0
var name_spot := Vector2.ZERO       # (self-test: where the name is, on the east fascia)
var gate_spot := Vector2.ZERO       # (self-test: the gateway's middle, on the map)
var bay_spots: Array = []           # [where the nose goes (map), which way it points (map)]
var parked: Array = []              # the cars it has parked: {"car", "at"}
var door_at := Vector2.ZERO         # before the porch (the bays nearer it fill first)
var _cars_t := 0.0

## builds the funeral home's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("tanatorio_sur.gd: the map still has Catastro's box on the second funeral home (rebake with TANSUR_RC)")
		return []
	var out: Array = []
	for k: String in ["edificio", "jardin", "aparcamiento", "silos"]:
		var s = load("res://scripts/tanatorio_sur.gd").new()
		s.build(world, k)
		out.append(s)
	return out

static func _generic_here() -> bool:
	var probe := _w(Vector2(12.0, 10.0))
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.965, 0.95)), 0.12)
		"melocoton":        # the peach block
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.74, 0.6)), 0.1)
		"azotea":
			m = Tex.mat("granular_concrete", Color(0.66, 0.65, 0.62))
		"muro":             # the curtain wall's blue glass
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.24, 0.36, 0.46)
			gm.roughness = 0.15
			gm.metallic_specular = 0.7
			m = gm
		"cesped":
			m = _glow(Tex.mat("granular_concrete", Color(0.36, 0.55, 0.22)), 0.04)
		"palma":
			m = _glow(Tex.mat("granular_concrete", Color(0.3, 0.48, 0.18)), 0.05)
		"cipres":
			m = _glow(Tex.mat("granular_concrete", Color(0.16, 0.3, 0.14)), 0.03)
		"olivo":
			m = _glow(Tex.mat("granular_concrete", Color(0.45, 0.52, 0.36)), 0.05)
		"cedro":
			m = _glow(Tex.mat("granular_concrete", Color(0.18, 0.33, 0.22)), 0.03)
		"acero":            # the silos' steel
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.86, 0.87, 0.88)
			sm.roughness = 0.6
			sm.metallic = 0.25
			m = _glow(sm, 0.08)
		"patio":
			m = W._tmat(0x5e6062, "asphalt", 3.8)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "TanatorioSur_" + k
	var pts: Array = []
	for q: Vector2 in MAIN + WING:
		pts.append(_w(q))
	_frame(O, U, _mean_ground(pts))
	W.add_child(self)
	match k:
		"edificio":
			_bloque()
			_ala()
		"jardin":
			_jardin()
			_carril()
		"aparcamiento":
			_aparcamiento()
		"silos":
			_silos()
	home()
	_commit()
	parts_built.append(k)
	fits = true

static func _w(q: Vector2) -> Vector2:
	return O + U * q.x + Vector2(-U.y, U.x) * q.y

func _road(t: float, off: float) -> Vector2:
	return R0 + RD * t + RN * off

## the coping along the top of a face (each one 4 mm higher than the one before: no two tops on one plane where they meet)
var _cop := 0
func _coping(ln: float, h: float, hex := 0xdedcd6) -> void:
	box(-0.04, h - 0.12 + _cop * 0.004, -0.02, ln + 0.08, 0.14, 0.08, hex)
	_cop += 1

## the grey foot along a face, cut round the holes that reach it
func _foot(x0: float, x1: float, holes: Array, h := 0.45) -> void:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < h:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, h, h, GREY_FOOT, 0.03, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, h, h, GREY_FOOT, 0.03, -1.5)

func _flat_top(pts: Array, h: float) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(q)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	var idx := Geometry2D.triangulate_polygon(p)
	for t in range(0, idx.size(), 3):
		var a := p[idx[t]]
		var b := p[idx[t + 1]]
		var c := p[idx[t + 2]]
		tri(Vector3(a.x, h - 0.25, a.y), Vector3(b.x, h - 0.25, b.y), Vector3(c.x, h - 0.25, c.y), "azotea", Vector3.UP)

# ---------------- the main block ----------------
func _bloque() -> void:
	var g := _low(MAIN)
	var nw: Vector2 = MAIN[0]
	var ne: Vector2 = MAIN[1]
	var e1: Vector2 = MAIN[2]
	var sw: Vector2 = MAIN[5]
	var s1: Vector2 = MAIN[4]
	# the north front: the curtain wall from its foot to the fascia, the name on the fascia
	var ln := face(ne, nw)
	var glass_top := 3.55
	masonry(0.0, ln, g, MAIN_H, [Rect2(0.8, 0.45, ln - 1.6, glass_top - 0.45)], [], "blanco", "blanco")
	_foot(0.0, ln, [])
	_curtain(Rect2(0.8, 0.45, ln - 1.6, glass_top - 0.45))
	var nl := _sign("TANATORIO", Vector3(ln * 0.5, 4.08, 0.03), 150, LETTERS, 0.0068)
	nl.font = _letra()
	_coping(ln, MAIN_H)
	# the east face: the glass doors, glass on either side, the name over them; the porch before it
	ln = face(e1, ne)                          # (seen from the east: x from its south end)
	var dz0 := ln - float(DOOR_Z[1])
	var dz1 := ln - float(DOOR_Z[0])
	var gl := Rect2(dz0 - 2.2, 0.45, (dz1 - dz0) + 4.4, glass_top - 0.45)
	masonry(0.0, ln, g, MAIN_H, [gl], [], "blanco", "blanco")
	_foot(0.0, ln, [gl])
	_curtain(gl)
	for k in range(2):                          # the doors: two dark leaves of glass in steel frames
		var lx := dz0 + 0.1 + k * (dz1 - dz0 - 0.2) / 2.0
		var lw := (dz1 - dz0 - 0.2) / 2.0
		box(lx, FLOOR + 0.006, -DEEP + 0.2, lw, 2.49, 0.04, "vidrio")      # (its foot over the curtain's bottom rail)
		for q: Array in [[lx, 0.05], [lx + lw - 0.05, 0.05]]:
			box(q[0], FLOOR + 0.004, -DEEP + 0.24, q[1], 2.492, 0.04, 0x9a9d9f)
		box(lx, FLOOR + 2.45, -DEEP + 0.24, lw, 0.05, 0.04, 0x9a9d9f)
	var el := _sign("TANATORIO", Vector3((dz0 + dz1) / 2.0, 4.27, 0.03), 84, LETTERS, 0.0068)      # (over the porch's slab)
	el.font = _letra()
	name_spot = spot(e1.x, (float(DOOR_Z[0]) + float(DOOR_Z[1])) / 2.0)
	_coping(ln, MAIN_H)
	# the porch: a white slab on two columns, the steps up to the doors
	var px := float(PORCH[2])
	var pz0 := ln - float(PORCH[1])
	var pz1 := ln - float(PORCH[0])
	box(pz0, 3.55, 0.0, pz1 - pz0, 0.4, px, WHITE)
	quad(Vector3(pz0 + 0.1, 3.548, 0.1), Vector3(pz1 - 0.1, 3.548, 0.1), Vector3(pz1 - 0.1, 3.548, px - 0.1), Vector3(pz0 + 0.1, 3.548, px - 0.1), "foco", Vector3.DOWN)
	for cx: float in [pz0 + 0.35, pz1 - 0.35]:
		box(cx - 0.18, g, px - 0.55, 0.36, 3.55 - g, 0.36, WHITE)
	var gs := ground(e1.x + 1.0, (float(DOOR_Z[0]) + float(DOOR_Z[1])) / 2.0)
	for i in range(3):
		var sy := gs + FLOOR * (i + 1) / 3.0
		box(pz0 + 0.4, g, i * 0.4, pz1 - pz0 - 0.8, sy - g, px - 0.6 - i * 0.4 + 0.0, 0xd8d4cc)
	home()
	# the steps' and the columns' solids (in the frame: x out of the east face, z along it)
	for cz: float in [float(PORCH[0]) + 0.35, float(PORCH[1]) - 0.35]:
		solid(Vector3(e1.x + px - 0.37, (g + 3.55) / 2.0, cz), Vector3(0.36, 3.55 - g, 0.36))
		feet.append(spot(e1.x + px - 0.37, cz))
	# the west end and the south side to the silos' yard: white, a few windows
	ln = face(nw, sw)
	var wh: Array = [Rect2(3.0, 1.2, 1.4, 1.2), Rect2(8.0, 1.2, 1.4, 1.2), Rect2(14.0, 1.2, 1.4, 1.2)]
	masonry(0.0, ln, g, MAIN_H, wh, [], "blanco", "blanco")
	_foot(0.0, ln, wh)
	for r: Rect2 in wh:
		_window_shut(r, 0.0, 0xd8d8d4, 0xd8d8d4)
	_coping(ln, MAIN_H)
	ln = face(sw, s1)
	var sh: Array = [Rect2(4.0, 1.2, 1.4, 1.2), Rect2(11.0, 0.0, 1.0, 2.2), Rect2(16.0, 1.2, 1.4, 1.2)]
	masonry(0.0, ln, g, MAIN_H, sh, [], "blanco", "blanco")
	_foot(0.0, ln, sh)
	_window_shut(sh[0], 0.0, 0xd8d8d4, 0xd8d8d4)
	_window_shut(sh[2], 0.0, 0xd8d8d4, 0xd8d8d4)
	_door_leaf(sh[1], 0x6e7276)
	_coping(ln, MAIN_H)
	# its wall over the wing's roof, between the wing and the peach block (what the taller wing leaves: nothing; the
	# wing stands higher, so the main block's east end above it is the wing's own west wall)
	home()
	_flat_top(MAIN, MAIN_H)
	for q: Vector2 in [Vector2(6.0, 6.0), Vector2(12.0, 12.0), Vector2(17.0, 5.0)]:     # air units on the roof
		box(q.x, MAIN_H - 0.25, q.y, 1.6, 0.9, 1.1, 0xe2e0da)
		box(q.x + 0.4, MAIN_H + 0.65, q.y + 0.25, 0.8, 0.06, 0.6, 0x6e7276)
	_prism([MAIN[0], MAIN[1], MAIN[2], MAIN[3]] as Array, g, MAIN_H)
	_prism([Vector2(-0.96, 9.98), MAIN[3], MAIN[4], MAIN[5]] as Array, g, MAIN_H)
	_prism([MAIN[0], Vector2(0, 9.98), Vector2(-0.96, 9.98), MAIN[5]] as Array, g, MAIN_H)
	for q: Vector2 in MAIN:
		feet.append(spot(q.x, q.y))

## a curtain wall in a hole: blue glass, grey mullions every 1.25 m, a transom at 2.6
func _curtain(r: Rect2) -> void:
	box(r.position.x, r.position.y, -DEEP + 0.1, r.size.x, r.size.y, 0.03, "muro")
	var n := maxi(1, int(round(r.size.x / 1.25)))
	for i in range(n + 1):
		var x := r.position.x + r.size.x * i / n
		box(clampf(x - 0.04, r.position.x, r.end.x - 0.08), r.position.y, -DEEP + 0.13, 0.08, r.size.y, 0.08, 0x9a9d9f)
	box(r.position.x, r.position.y + 2.6, -DEEP + 0.13, r.size.x, 0.07, 0.07, 0x9a9d9f)
	box(r.position.x, r.position.y, -DEEP + 0.13, r.size.x, 0.08, 0.08, 0x9a9d9f)

# ---------------- the wing ----------------
func _ala() -> void:
	var g := _low(WING)
	var n0: Vector2 = WING[1]
	var n1: Vector2 = WING[2]
	var se: Vector2 = WING[3]
	var sw: Vector2 = WING[4]
	var s1: Vector2 = WING[5]
	# its east face to the lane: the garage's grey shutter, a door, white; the peach block's end at its north
	var ln := face(se, n1)
	var gar := Rect2(3.2, 0.0, 3.6, 3.2)
	var dr := Rect2(8.6, 0.0, 1.0, 2.2)
	masonry(0.0, ln, g, WING_H, [gar, dr], [], "blanco", "blanco")
	_foot(0.0, ln, [gar, dr])
	box(gar.position.x + 0.03, 0.0, -DEEP + 0.04, gar.size.x - 0.06, gar.size.y - 0.02, 0.05, 0x6d7d8e)       # the shutter
	for i in range(1, int(gar.size.y / 0.12)):
		box(gar.position.x + 0.03, i * 0.12, -DEEP + 0.093, gar.size.x - 0.06, 0.012, 0.008, 0x5d6d7e)
	box(gar.position.x - 0.1, gar.end.y, 0.0, gar.size.x + 0.2, 0.3, 0.2, 0x9a9d9f)
	_door_leaf(dr, 0x6e7276)
	_coping(ln, WING_H)
	# its north face, to the way in (peach) and the south one to the silos' yard (white, a door)
	ln = face(n1, n0)
	masonry(0.0, ln, g, WING_H, [Rect2(0.9, 1.4, 0.6, 2.4)], [], "melocoton", "melocoton")
	_foot(0.0, ln, [])
	window(Rect2(0.9, 1.4, 0.6, 2.4), 0x9a9d9f, 0x1f2a33, 2)
	_coping(ln, WING_H)
	ln = face(sw, se)
	var sd := Rect2(4.0, 0.0, 1.1, 2.2)
	masonry(0.0, ln, g, WING_H, [sd], [], "blanco", "blanco")
	_foot(0.0, ln, [sd])
	_door_leaf(sd, 0x6e7276)
	_coping(ln, WING_H)
	ln = face(s1, sw)                              # (the stub at its south-west corner)
	masonry(0.0, ln, g, WING_H, [], [], "blanco", "blanco")
	_coping(ln, WING_H)
	# the wing stands higher than the main block: its west wall over the main block's roof
	ln = face(s1 + Vector2(0.025, 0.0), WING[0] + Vector2(0.025, 0.0))
	masonry(0.0, ln, MAIN_H - 0.3, WING_H, [], [], "blanco", "blanco")
	_coping(ln, WING_H)
	home()
	_flat_top(WING, WING_H)
	_prism([WING[1], WING[2], WING[3], Vector2(22.925, 22.9)] as Array, g, WING_H)
	_prism([WING[0], WING[1], Vector2(22.925, 22.9), WING[5]] as Array, g, WING_H)
	# the peach block over its north end, and its face on the way in
	var tg := g
	var t0: Vector2 = TOWER[0]
	var t1: Vector2 = TOWER[1]
	var t2: Vector2 = TOWER[2]
	var t3: Vector2 = TOWER[3]
	for pr: Array in [[t1, t0], [t2, t1], [t3, t2], [t0, t3]]:
		ln = face(pr[0], pr[1])
		var lo := WING_H - 0.3 if pr[0] != t1 else tg
		masonry(0.0, ln, lo, TOWER_H, [], [], "melocoton", "melocoton")
		_coping(ln, TOWER_H, 0xe9d8c6)
	home()
	_flat_top(TOWER, TOWER_H)
	_prism(TOWER, tg, TOWER_H)
	for q: Vector2 in WING:
		feet.append(spot(q.x, q.y))

# ---------------- the front garden and the lane ----------------
## The garden, the car park and the fence are all laid out on the frame's lines (the user, 8 Dec 2026: «La valla y el
## suelo del tanatorio salen raros, le falta césped, no hay portada, y parece cortado a trozos»): the garden from the
## north face's line (z -0.3) to the wing's south end (GARDEN_S), the car park north of that line, both out to the
## fence's line on the lane; one fence along it, white pillars, a sloping low wall and black railings; a gateway at
## the path to the porch.
func _jardin() -> void:
	var cutters: Array = _caps(_road(58.0, 20.0), 90.0)
	var ring := ccw([_w(Vector2(25.3, -0.3)), _fence_at(-0.3, FENCE), _fence_at(GARDEN_S, FENCE), _w(Vector2(31.92, GARDEN_S)),
		_w(Vector2(31.89, 9.3)), _w(Vector2(25.33, 9.76))])
	var path := ccw([_w(Vector2(25.1, float(GATE_V[0]))), _w(Vector2(25.1, float(GATE_V[1]))), _fence_at(float(GATE_V[1]), LANE), _fence_at(float(GATE_V[0]), LANE)])
	var porch := ccw([_w(Vector2(25.1, 2.3)), _w(Vector2(28.2, 2.3)), _w(Vector2(28.2, 7.9)), _w(Vector2(25.1, 7.9))])
	var paved_parts: Array = _union_all([path, porch])
	for p: PackedVector2Array in _minus(_minus([ring], cutters), paved_parts):
		lawn += _lay_map(p, LIFT + 0.01, "cesped")
		_no_furniture(p)
	for p: PackedVector2Array in _minus(paved_parts, cutters):
		paved += _lay_map(p, LIFT + 0.014, "acera")
		_no_furniture(p)
	# the border between the lawn and the car park: a flat kerb
	var edge := ccw([_w(Vector2(25.3, -0.42)), _fence_at(-0.42, FENCE), _fence_at(-0.12, FENCE), _w(Vector2(25.3, -0.12))])
	for p: PackedVector2Array in _minus([edge], cutters):
		_lay_map(p, LIFT + 0.022, "bordillo")
	# palms, an olive, round trees and bushes on it (frame spots)
	for q: Vector2 in [Vector2(29.6, 1.0), Vector2(36.0, 12.8), Vector2(44.0, 17.5)]:
		_palmera(q)
	_olivo(Vector2(37.0, 19.8))
	for q: Vector2 in [Vector2(30.8, 8.2), Vector2(36.6, 1.2), Vector2(43.0, 8.6)]:
		_redondo(q)
	for q: Vector2 in [Vector2(26.4, 1.2), Vector2(26.4, 8.8), Vector2(32.6, 11.0), Vector2(32.6, 15.0), Vector2(29.0, 2.0), Vector2(29.0, 7.6)]:
		ball(Vector3(q.x, ground(q.x, q.y) + 0.2, q.y), 0.45, "arbusto", 0.75, 8, 5)

## the polygons' union (one list of PackedVector2Array)
func _union_all(polys: Array) -> Array:
	var out: Array = [polys[0]]
	for i in range(1, polys.size()):
		var merged: Array = []
		var acc: PackedVector2Array = polys[i]
		for p: PackedVector2Array in out:
			var u: Array = Geometry2D.merge_polygons(acc, p)
			if u.size() == 1:
				acc = u[0]
			else:
				merged.append(p)
		merged.append(acc)
		out = merged
	return out

## where the frame's line z = v meets the line `off` metres from the road's middle (on the map)
func _fence_at(v: float, off: float) -> Vector2:
	return _cross_fence(Vector2(0.0, v), Vector2(1.0, 0.0), off)

## how far along the road a point of the map is
func _t_of(p: Vector2) -> float:
	return (p - R0).dot(RD)

func _palmera(at: Vector2) -> void:
	var gy := ground(at.x, at.y)
	drum(Vector3(at.x, gy - 0.1, at.y), 0.24, 0.2, 1.4, 0x7a6248, 8)
	for k in range(9):
		var ang := k * TAU / 9.0
		var tip := Vector3(at.x + cos(ang) * 1.3, gy + 1.0, at.y + sin(ang) * 1.3)
		bar(Vector3(at.x, gy + 1.35, at.y), tip, 0.32, 0.05, "palma")
	solid(Vector3(at.x, gy + 0.7, at.y), Vector3(0.45, 1.4, 0.45))
	feet.append(spot(at.x, at.y))
	trees += 1

func _olivo(at: Vector2) -> void:
	var gy := ground(at.x, at.y)
	drum(Vector3(at.x, gy - 0.1, at.y), 0.16, 0.12, 1.3, 0x6a5a48, 7)
	ball(Vector3(at.x, gy + 1.9, at.y), 1.2, "olivo", 0.75, 10, 6)
	solid(Vector3(at.x, gy + 0.65, at.y), Vector3(0.3, 1.3, 0.3))
	feet.append(spot(at.x, at.y))
	trees += 1

func _redondo(at: Vector2) -> void:
	var gy := ground(at.x, at.y)
	drum(Vector3(at.x, gy - 0.1, at.y), 0.1, 0.08, 1.6, 0x6a5a48, 7)
	ball(Vector3(at.x, gy + 2.1, at.y), 0.75, "arbusto", 1.0, 10, 6)
	solid(Vector3(at.x, gy + 0.8, at.y), Vector3(0.22, 1.6, 0.22))
	feet.append(spot(at.x, at.y))
	trees += 1

## the lane's asphalt along the road's pavement and its kerb; the fence along it from the wing's south end to the car
## park's north wall, with the gateway at the path and the car park's mouth open; the fence's return to the wing
func _carril() -> void:
	var cutters: Array = _caps(_road(58.0, 20.0), 90.0)
	var lane := ccw([_road(T0, RIB), _road(T1, RIB), _road(T1, LANE), _road(T0, LANE)])
	for p: PackedVector2Array in _minus([lane], cutters):
		paved += _lay_map(p, LIFT, "asfalto")
	var t_s := _t_of(_fence_at(GARDEN_S, LANE))
	var t_g0 := _t_of(_fence_at(float(GATE_V[1]), LANE))
	var t_g1 := _t_of(_fence_at(float(GATE_V[0]), LANE))
	var t_m0 := _t_of(_fence_at(float(MOUTH_V[1]), LANE))
	var t_m1 := _t_of(_fence_at(float(MOUTH_V[0]), LANE))
	var t_n := _t_of(_fence_at(PARK_V, LANE))
	_kerb(t_s - 1.0, t_g0)
	_kerb(t_g1, t_m0)
	_kerb(t_m1, t_n + 1.0)
	# the fence: wing → its south corner on the lane → the gateway; the gateway → the mouth; the mouth → the north wall
	_verja([_w(Vector2(31.92, GARDEN_S)), _fence_at(GARDEN_S, FENCE), _fence_at(float(GATE_V[1]) + 0.3, FENCE)])
	_verja([_fence_at(float(GATE_V[0]) - 0.3, FENCE), _fence_at(float(MOUTH_V[1]), FENCE)])
	_verja([_fence_at(float(MOUTH_V[0]), FENCE), _fence_at(PARK_V + 0.15, FENCE)])
	_portada()

func _kerb(t0: float, t1: float) -> void:
	var k := ccw([_road(t0, LANE), _road(t1, LANE), _road(t1, LANE + 0.25), _road(t0, LANE + 0.25)])
	_lay_map(k, KERB, "bordillo")
	var n := maxi(1, int(ceil((t1 - t0) / 1.5)))
	for i in range(n):
		var a := _road(t0 + (t1 - t0) * i / n, LANE)
		var b := _road(t0 + (t1 - t0) * (i + 1) / n, LANE)
		var fa := _on(a, LIFT)
		var fb := _on(b, LIFT)
		var nn := Vector3(-RN.x, 0.0, -RN.y)
		var fn := (transform.basis.inverse() * nn).normalized()
		quad(fa, fb, fb + Vector3(0, KERB - LIFT, 0), fa + Vector3(0, KERB - LIFT, 0), "bordillo", fn)

## a fence through the map points `pts`: white pillars at most 2.6 m apart, a low white wall between them whose top
## follows the ground (no steps), a coping, black railings over it
func _verja(pts: Array) -> void:
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ln := a.distance_to(b)
		var n := maxi(1, int(ceil(ln / 2.6)))
		var d := (b - a) / ln
		for j in range(n):
			var p0 := a + d * (ln * j / n)
			var p1 := a + d * (ln * (j + 1) / n)
			_verja_tramo(p0, p1, j == 0 and i == 0, true)
	home()
	feet.append(pts[0])
	feet.append(pts[-1])

func _verja_tramo(p0: Vector2, p1: Vector2, first_post: bool, last_post: bool) -> void:
	var f0 := _to_frame(p0)
	var f1 := _to_frame(p1)
	var y0 := MapData.height(p0) - level
	var y1 := MapData.height(p1) - level
	var run := f0.distance_to(f1)
	face(f0, f1, 0.0)
	var yb := minf(y0, y1) - 0.3
	var t0 := y0 + V_LOW
	var t1 := y1 + V_LOW
	# the wall's two faces (no top: the coping covers it)
	quad(Vector3(0.0, yb, 0.11), Vector3(run, yb, 0.11), Vector3(run, t1, 0.11), Vector3(0.0, t0, 0.11), WHITE, Vector3(0, 0, 1))
	quad(Vector3(run, yb, -0.11), Vector3(0.0, yb, -0.11), Vector3(0.0, t0, -0.11), Vector3(run, t1, -0.11), WHITE, Vector3(0, 0, -1))
	# the coping, sloping with it
	quad(Vector3(0.0, t0 + 0.05, -0.13), Vector3(run, t1 + 0.05, -0.13), Vector3(run, t1 + 0.05, 0.13), Vector3(0.0, t0 + 0.05, 0.13), 0xdedcd6, Vector3.UP)
	quad(Vector3(0.0, t0 - 0.01, 0.13), Vector3(run, t1 - 0.01, 0.13), Vector3(run, t1 + 0.05, 0.13), Vector3(0.0, t0 + 0.05, 0.13), 0xdedcd6, Vector3(0, 0, 1))
	quad(Vector3(run, t1 - 0.01, -0.13), Vector3(0.0, t0 - 0.01, -0.13), Vector3(0.0, t0 + 0.05, -0.13), Vector3(run, t1 + 0.05, -0.13), 0xdedcd6, Vector3(0, 0, -1))
	# the railing: two rails and the bars
	for h: float in [0.12, V_RAIL - 0.04]:
		bar(Vector3(0.1, t0 + h, 0.0), Vector3(run - 0.1, t1 + h, 0.0), 0.04, 0.04, IRON_DARK)
	var nb := int(run / 0.13)
	for k in range(1, nb):
		var x := run * k / nb
		var yy := lerpf(t0, t1, x / run)
		bar(Vector3(x, yy + 0.06, 0.0), Vector3(x, yy + V_RAIL, 0.0), 0.022, 0.022, IRON_DARK)
	# the pillars at its ends
	for e: Array in [[0.0, y0, first_post], [run, y1, last_post]]:
		if not bool(e[2]):
			continue
		var py: float = e[1]
		box(float(e[0]) - 0.17, py - 0.3, -0.17, 0.34, V_LOW + V_RAIL + 0.45, 0.34, WHITE)
		box(float(e[0]) - 0.2, py + V_LOW + V_RAIL + 0.15, -0.2, 0.4, 0.06, 0.4, 0xdedcd6)
	home()
	solid(Vector3((f0.x + f1.x) / 2.0, (yb + maxf(t0, t1) + V_RAIL) / 2.0, (f0.y + f1.y) / 2.0), Vector3(run, maxf(t0, t1) + V_RAIL - yb, 0.3), -atan2(f1.y - f0.y, f1.x - f0.x))
	walls_m += run

## the gateway at the path: two big white pillars, a lintel with the name to the lane, the two black leaves open inwards
func _portada() -> void:
	var ps := _fence_at(float(GATE_V[1]) + 0.3, FENCE)       # (the south pillar's middle)
	var pn := _fence_at(float(GATE_V[0]) - 0.3, FENCE)
	var fs := _to_frame(ps)
	var fn := _to_frame(pn)
	var ys := MapData.height(ps) - level
	var yn := MapData.height(pn) - level
	var ln := face(fs, fn)                      # (seen from the lane: x from the south pillar to the north one)
	var top := maxf(ys, yn) + 2.75
	for e: Array in [[0.0, ys], [ln, yn]]:
		var px: float = e[0]
		var py: float = e[1]
		box(px - 0.3, py - 0.3, -0.3, 0.6, top - py + 0.3, 0.6, WHITE)
		box(px - 0.34, py - 0.3, -0.34, 0.68, 0.75, 0.68, GREY_FOOT)              # its grey foot
	box(-0.36, top, -0.36, ln + 0.72, 0.5, 0.72, WHITE)                           # the lintel
	box(-0.4, top + 0.5, -0.4, ln + 0.8, 0.07, 0.8, 0xdedcd6)                     # its cap
	_sign("TANATORIO", Vector3(ln / 2.0, top + 0.25, 0.38), 52, LETTERS, 0.0068, false, _letra())
	_sign("TANATORIO", Vector3(ln / 2.0, top + 0.25, -0.38), 52, LETTERS, 0.0068, true, _letra())
	# the leaves, open against the path's edges (inwards: -z)
	for e: Array in [[0.33, ys], [ln - 0.33, yn]]:
		var lx: float = e[0]
		var ly: float = e[1] + 0.05
		for h: float in [0.06, 0.9, 1.7]:
			box(lx - 0.02, ly + h, -2.0, 0.04, 0.04, 1.7, IRON_DARK)
		for k in range(14):
			var z := -0.36 - k * 0.12
			box(lx - 0.011, ly + 0.06, z - 0.011, 0.022, 1.66, 0.022, IRON_DARK)
	home()
	for q: Vector2 in [ps, pn]:
		var f := _to_frame(q)
		solid(Vector3(f.x, MapData.height(q) - level + 1.2, f.y), Vector3(0.6, 3.0, 0.6))
		feet.append(q)
	gate_spot = (ps + pn) / 2.0

# ---------------- the car park ----------------
func _aparcamiento() -> void:
	var cutters: Array = _caps(_road(72.0, 20.0), 90.0)
	var ring := ccw([_w(Vector2(-0.96, -0.12)), _w(Vector2(-0.96, PARK_V)), _fence_at(PARK_V, LANE), _fence_at(-0.12, LANE)])
	for p: PackedVector2Array in _minus([ring], cutters):
		paved += _lay_map(p, LIFT, "patio")
		_no_furniture(p)
	# the bays: along the west wall (noses to it) and along the north one; their white lines
	var z := float(BAYS_W[0])
	while z >= float(BAYS_W[1]) - 0.01:
		_linea(Vector2(-0.6, z), Vector2(4.4, z))
		if z - BAY_W >= float(BAYS_W[1]) - 0.01:
			bay_spots.append([_w(Vector2(-0.4, z - BAY_W / 2.0)), -U])
		z -= BAY_W
	var x := float(BAYS_N[0])
	while x <= float(BAYS_N[1]) + 0.01:
		_linea(Vector2(x, PARK_V + 0.4), Vector2(x, PARK_V + 5.4))
		if x + BAY_W <= float(BAYS_N[1]) + 0.01:
			bay_spots.append([_w(Vector2(x + BAY_W / 2.0, PARK_V + 0.55)), Vector2(U.y, -U.x)])
		x += BAY_W
	door_at = _w(Vector2(25.6, 5.0))
	# its white walls: the west one and the north one (to the fence's last pillar)
	_tapia([_w(Vector2(-0.96, -0.3)), _w(Vector2(-0.96, PARK_V)), _fence_at(PARK_V, FENCE)], 2.4)
	# the cedar by the glass front's west end
	var cd := Vector2(2.5, -3.6)
	var gy := ground(cd.x, cd.y)
	drum(Vector3(cd.x, gy - 0.1, cd.y), 0.9, 0.95, 0.45, 0xd8d4cc, 12)          # its round planter
	drum(Vector3(cd.x, gy + 0.3, cd.y), 0.82, 0.82, 0.02, "tierra", 12)
	drum(Vector3(cd.x, gy + 0.25, cd.y), 0.25, 0.2, 2.05, 0x5a4632, 7)
	for k in range(5):
		var r := 3.2 - k * 0.6
		drum(Vector3(cd.x, gy + 1.8 + k * 1.5, cd.y), r, r * 0.35, 1.8, "cedro", 10)
	solid(Vector3(cd.x, gy + 0.6, cd.y), Vector3(1.8, 1.2, 1.8))
	feet.append(spot(cd.x, cd.y))
	trees += 1

## where a line of the frame from `from` along `dir` meets the line `off` metres from the road's middle
func _cross_fence(from: Vector2, dir: Vector2, off: float) -> Vector2:
	var p := _w(from)
	var d := _w(from + dir) - p
	var o := (p - R0).dot(RN)
	var rate := d.dot(RN)
	if absf(rate) < 1e-4:
		return p
	return p + d * ((off - o) / rate)

## a white line painted on the car park, laid on the same cells as its asphalt (so it follows it exactly), 6 mm over it
func _linea(a: Vector2, b: Vector2) -> void:
	var dd := (b - a).normalized()
	var nn := Vector2(-dd.y, dd.x) * 0.06
	_lay_map(ccw([_w(a - nn), _w(b - nn), _w(b + nn), _w(a + nn)]), LIFT + 0.006, WHITE)

## a white wall on the map through the points `pts`, `h` over the ground, 0.25 thick to the right of each leg; its top
## and its grey foot slope with the ground (no steps); a coping
func _tapia(pts: Array, h: float) -> void:
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ln := a.distance_to(b)
		var n := maxi(1, int(ceil(ln / 3.0)))
		var d := (b - a) / ln
		for j in range(n):
			var p0 := a + d * (ln * j / n)
			var p1 := a + d * (ln * (j + 1) / n)
			var f0 := _to_frame(p0)
			var f1 := _to_frame(p1)
			var y0 := MapData.height(p0) - level
			var y1 := MapData.height(p1) - level
			var run := f0.distance_to(f1)
			var yb := minf(y0, y1) - 0.3
			face(f0, f1, 0.0)
			for s: Array in [[0.0, Vector3(0, 0, 1), WHITE, h], [-0.25, Vector3(0, 0, -1), WHITE, h]]:
				var zz: float = s[0]
				quad(Vector3(0.0, yb, zz), Vector3(run, yb, zz), Vector3(run, y1 + h, zz), Vector3(0.0, y0 + h, zz), s[2], s[1])
			for s: Array in [[0.012, Vector3(0, 0, 1)], [-0.262, Vector3(0, 0, -1)]]:          # the grey foot, a centimetre proud
				var zf: float = s[0]
				quad(Vector3(0.0, yb, zf), Vector3(run, yb, zf), Vector3(run, y1 + 0.5, zf), Vector3(0.0, y0 + 0.5, zf), GREY_FOOT, s[1])
			quad(Vector3(0.0, y0 + h + 0.05, -0.27), Vector3(run, y1 + h + 0.05, -0.27), Vector3(run, y1 + h + 0.05, 0.02), Vector3(0.0, y0 + h + 0.05, 0.02), 0xdedcd6, Vector3.UP)
			quad(Vector3(0.0, y0 + h - 0.01, 0.02), Vector3(run, y1 + h - 0.01, 0.02), Vector3(run, y1 + h + 0.05, 0.02), Vector3(0.0, y0 + h + 0.05, 0.02), 0xdedcd6, Vector3(0, 0, 1))
			quad(Vector3(0.0, y0 + h - 0.01, -0.27), Vector3(run, y1 + h - 0.01, -0.27), Vector3(run, y1 + h + 0.05, -0.27), Vector3(0.0, y0 + h + 0.05, -0.27), 0xdedcd6, Vector3(0, 0, -1))
			if j == 0 and i == 0:
				quad(Vector3(0.0, yb, 0.0), Vector3(0.0, yb, -0.25), Vector3(0.0, y0 + h, -0.25), Vector3(0.0, y0 + h, 0.0), WHITE, Vector3(-1, 0, 0))
			if j == n - 1 and i == pts.size() - 2:
				quad(Vector3(run, yb, -0.25), Vector3(run, yb, 0.0), Vector3(run, y1 + h, 0.0), Vector3(run, y1 + h, -0.25), WHITE, Vector3(1, 0, 0))
			home()
			solid(Vector3((f0.x + f1.x) / 2.0, (yb + maxf(y0, y1) + h) / 2.0, (f0.y + f1.y) / 2.0), Vector3(run, maxf(y0, y1) + h - yb, 0.25), -atan2(f1.y - f0.y, f1.x - f0.x))
			walls_m += run
	feet.append(pts[0])
	feet.append(pts[-1])

# ---------------- the cars in its car park ----------------
## One or two cars in its bays (the user, 8 Dec 2026: «tiene un parking así que debería haber uno o dos coches»): two by
## day, one at night, the nearer the door the likelier; they come and go where you are not looking (as at the
## Polideportivo).
func cars_wanted(hour: float) -> int:
	return 2 if hour >= 8.0 and hour < 22.0 else 1

func _bay_place(bi: int, kind: String) -> Array:
	var s: Array = bay_spots[bi]
	var nose: Vector2 = s[0]
	var dir: Vector2 = s[1]
	var ln: float = float(CarS.SPECS[kind]["len"])
	return [nose - dir * (ln / 2.0), atan2(dir.x, dir.y)]

func _free_bay(G) -> int:
	var total := 0.0
	var free: Array = []
	for bi in range(bay_spots.size()):
		var at: Vector2 = _bay_place(bi, "z15")[0]
		if G.cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(at) < 2.2):
			continue
		var wt: float = 1.0 / (1.0 + at.distance_to(door_at) / 10.0)
		free.append([bi, wt])
		total += wt
	if free.is_empty():
		return -1
	var roll := randf() * total
	for e in free:
		roll -= float(e[1])
		if roll <= 0.0:
			return int(e[0])
	return int(free[-1][0])

func _tend_cars(G, now := false) -> void:
	if G.player == null or not ("cars" in G):
		return
	var keep: Array = []
	for e in parked:
		var c = e["car"]
		if is_instance_valid(c) and c != G.in_car and c.p.distance_to(e["at"]) < 3.0:
			keep.append(e)
	parked = keep
	var want := cars_wanted(float(G.clock))
	if parked.size() < want:
		var bi := _free_bay(G)
		if bi < 0:
			return
		var kind: String = String(MAKES.pick_random())
		var place: Array = _bay_place(bi, kind)
		var at: Vector2 = place[0]
		if not now and (G.player.p.distance_to(at) < UNSEEN or G.sees(at)):
			return
		var c = CarS.new()
		G.add_child(c)
		c.setup(kind, 0, at, place[1])
		c.park()
		G.cars.append(c)
		parked.append({"car": c, "at": at})
	elif parked.size() > want:
		for e in parked:
			var c = e["car"]
			if now or (G.player.p.distance_to(c.p) > UNSEEN and not G.sees(c.p)):
				G.cars.erase(c)
				c.queue_free()
				parked.erase(e)
				return

## (the self-test's pictures: the car park as it should be by now)
func settle_cars(G) -> void:
	for i in range(10):
		_tend_cars(G, true)

func _process(delta: float) -> void:
	if what != "aparcamiento":
		return
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game:
		_cars_t -= delta
		if _cars_t <= 0.0:
			_cars_t = 1.0
			_tend_cars(game)

# ---------------- the silos ----------------
func _silos() -> void:
	var lo := INF
	for s: Array in SILOS:
		var c: Vector2 = s[0]
		lo = minf(lo, ground(c.x, c.y))
	for s: Array in SILOS:
		var c: Vector2 = s[0]
		var r: float = s[1]
		var h: float = s[2]
		var gy := ground(c.x, c.y)
		drum(Vector3(c.x, gy - 0.3, c.y), r + 0.35, r + 0.35, 0.7, 0xc8c4bc, 18)       # its concrete foot
		drum(Vector3(c.x, gy + 0.4, c.y), r, r, h, "acero", 20)
		for k in range(1, int(h / 2.2)):                                                  # the steel's rings
			drum(Vector3(c.x, gy + 0.4 + k * 2.2, c.y), r + 0.02, r + 0.02, 0.06, 0xb8babc, 20)
		drum(Vector3(c.x, gy + 0.4 + h, c.y), r, 0.5, 0.9, "acero", 20)                  # the cone
		var ty := gy + 0.4 + h
		for k in range(16):                                                               # the rail round the top
			var ang := k * TAU / 16.0
			var p := Vector3(c.x + cos(ang) * (r - 0.15), ty, c.y + sin(ang) * (r - 0.15))
			box(p.x - 0.02, ty, p.z - 0.02, 0.04, 1.0, 0.04, 0xe4e4e2)
		drum(Vector3(c.x, ty + 0.95, c.y), r - 0.13, r - 0.13, 0.05, 0xe4e4e2, 16)
		bar(Vector3(c.x + r + 0.05, gy + 0.6, c.y), Vector3(c.x + r + 0.05, ty + 0.9, c.y), 0.4, 0.06, 0xb8babc)      # its ladder
		solid(Vector3(c.x, gy + 0.4 + h / 2.0, c.y), Vector3(r * 1.7, h, r * 1.7))
		feet.append(spot(c.x, c.y))
		silos += 1
	# the walkway between the tall ones' tops
	var a0: Array = SILOS[0]
	var a2: Array = SILOS[2]
	var c0: Vector2 = a0[0]
	var c2: Vector2 = a2[0]
	var ty0 := ground(c0.x, c0.y) + 0.4 + float(a0[2]) + 0.9
	box(c0.x, ty0 - 0.1, c0.y - 0.4, c2.x - c0.x, 0.08, 0.8, 0xb8babc)
	box(c0.x, ty0 - 0.02, c0.y - 0.42, c2.x - c0.x, 1.0, 0.03, 0xe4e4e2)
	box(c0.x, ty0 - 0.02, c0.y + 0.39, c2.x - c0.x, 1.0, 0.03, 0xe4e4e2)
	# the concrete yard under them
	var ring := ccw([_w(Vector2(-1.5, 24.0)), _w(Vector2(22.4, 24.0)), _w(Vector2(22.4, 39.0)), _w(Vector2(-1.5, 39.0))])
	for p: PackedVector2Array in _minus([ring], _caps(_w(Vector2(10.0, 30.0)), 60.0)):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)
