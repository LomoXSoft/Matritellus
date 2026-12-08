extends "res://scripts/parcela.gd"
## The roadside cafe-bar beside the south petrol station, on the corner of the Carretera Antigua with the Avenida de
## Martín Descalzo (Catastro 4602020; the user, 6 Dec 2026: «Pasárselos también»; 7 Dec: «Si, vamos con eso»). By hand,
## as Street View 2024 shows it (Pretil's notes, gasolinera_sur/) and the orthophoto. Its board says «CAFÉ-BAR» only.
##   - the bar (Catastro part 3) with its two annexes (parts 2 and 4): a brown front with wide windows and red awnings
##     under the porch, white sides on a red foot, flat roofs;
##   - the great porch (part 1, an L of 440 m² that Catastro counts at half: «soportal»): a sheet roof on posts, red
##     ones along its front, and on its front edge the long white board with «CAFÉ-BAR» and a cup; tables and red chairs;
##   - the Martín Descalzo side: the white lattice-block wall on a red foot under the porch's edge, the car park's mesh
##     fence on a low red wall to the corner, and the tall sign on its two lattice towers there;
##   - the carport with solar panels south of the petrol station (part 5, «soportal» too);
##   - the car park's asphalt before it all, its bays.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4602020VJ5740S"

# the frame: the bar's north-west corner, along its north face (x, to the east), across it (z, to the south)
const A := Vector2(360.67, -1079.63)
const U := Vector2(0.8946, -0.447)
const BAR := [Vector2(0, 0), Vector2(14.14, 0), Vector2(14.14, 10.88), Vector2(0, 10.88)]
const WEST := [Vector2(-3.91, 0.17), Vector2(-0.025, 0.0), Vector2(-0.025, 10.88), Vector2(-3.59, 10.88), Vector2(-3.59, 8.2)]
const SOUTH := [Vector2(0.3, 10.905), Vector2(9.77, 10.905), Vector2(9.77, 15.18), Vector2(0.3, 15.18)]
const BAR_H := 3.6
const ANNEX_H := 3.2
# the porch: its L (from the bar's corner round by Martín Descalzo to its front)
const PORCH := [Vector2(0, 0), Vector2(-0.225, -6.6), Vector2(-0.469, -13.74), Vector2(20.11, -22.9), Vector2(20.19, 10.9), Vector2(14.16, 10.9), Vector2(14.14, 0)]
const P_FRONT := 20.15              # its front edge (x)...
const P_LOW := 3.3                  # ...its eaves there and at the back, under its sheets
const P_HIGH := 3.95
const P_BACK := 3.45
const BOARD := [-12.0, 10.6]        # the board along the front (z)
const BOARD_LO := 4.02
const BOARD_HI := 5.75
# on the map: the porch's corner on Martín Descalzo, its west corner there, the car park's corner, the fence's end
const MD_N := Vector2(368.42, -1109.11)
const MD_S := Vector2(354.11, -1091.71)
const MD_W2 := Vector2(357.52, -1085.43)
const MD_END := Vector2(352.85, -1090.33)     # (where Texturas's wall md_80 begins: the lattice reaches it)
const Short = preload("res://scripts/casas_calles.gd")
const CORNER := Vector2(376.43, -1120.03)
const JUNCTION := Vector2(0.783, 0.622)     # along the car park's north edge, from the corner to the service lane
# the carport with the solar panels (part 5): its corner, along its long side, its size
const CP := Vector2(386.89, -1045.54)
const CP_U := Vector2(0.4622, 0.8868)
const CP_SIZE := Vector2(25.2, 6.78)
const LIFT := 0.015

const BROWN := 0x9c5a36
const RED := 0xc4262c
const FOOT_RED := 0xa4442e
const WHITE := 0xf2f1ec
const POST := 0xb9bcbe
const RUST := 0x7a4a2e
const SIGN_BLUE := 0x1f4fa0
const NAME := "LA LLANA"            # (the user, 8 Dec 2026: «Lo podemos llamar "La Llana" en vez de "Lohana", con su cartel y todo»)
const LETTERS := 0xd8741f             # the board's orange letters...
const LETTERS_EDGE := 0x5a2a12        # ...edged in dark brown

var parts_built: Array = []         # (self-test)
var posts := 0
var chairs := 0
var panels := 0
var lattice_m := 0.0
var fence_m := 0.0
var porch_top := 0.0                # (self-test: the porch's sheets over its front)
var board_spot := Vector2.ZERO

## builds the cafe's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("cafebar.gd: the map still has Catastro's boxes on the cafe-bar (rebake with CAFEBAR_RC)")
		return []
	var out: Array = []
	for k: String in ["bar", "porche", "calle", "placas", "aparcamiento"]:
		var s = load("res://scripts/cafebar.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the bar (a roof of the old bake there)
## the wall along the Martín Descalzo is ours once Texturas hands her md_80t over as ["obra"] (casas_calles.gd); until
## then hers stands there and ours is not built (no two walls on one line)
static func _md_wall_mine() -> bool:
	var h = Short.HOUSES.get("md_80t")
	return h == null or (h is Array and h.size() == 1 and String(h[0]) == "obra")

static func _generic_here() -> bool:
	var probe := _w(Vector2(7.0, 5.4))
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
		"frente":           # the bar's brown front
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.66, 0.4, 0.27)), 0.1)
		"azotea":
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		"chapa":            # the porch's grey sheets
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.62, 0.64, 0.65)
			cm.roughness = 0.5
			cm.metallic = 0.35
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"tablero":          # the board's white ribbed sheet
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.95, 0.93)), 0.2)
		"celosia":          # the lattice blocks: see-through where the blocks are open
			var lm := StandardMaterial3D.new()
			lm.albedo_texture = Parts.texture("res://assets/cafebar/celosia.png")
			lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			lm.alpha_scissor_threshold = 0.5
			lm.cull_mode = BaseMaterial3D.CULL_DISABLED
			lm.roughness = 0.9
			m = _glow(lm, 0.12)
		"panel":
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.1, 0.14, 0.26)
			pm.roughness = 0.25
			pm.metallic_specular = 0.7
			m = pm
		"patio":            # the car park's asphalt
			m = W._tmat(0x6a6b6c, "asphalt", 3.8)
		"toldo":            # the red awnings over the windows
			var tm := StandardMaterial3D.new()
			tm.albedo_color = Parts.col(0xb8322a)
			tm.roughness = 0.85
			tm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = tm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "CafeBar_" + k
	match k:
		"placas":
			_frame(CP, CP_U, _mean_ground([CP, CP + CP_U * CP_SIZE.x, CP + Vector2(-CP_U.y, CP_U.x) * CP_SIZE.y]))
		_:
			var pts: Array = []
			for q: Vector2 in BAR + PORCH:
				pts.append(_w(q))
			_frame(A, U, _mean_ground(pts))
	W.add_child(self)
	match k:
		"bar":
			_bar()
			_anexos()
		"porche":
			_porche()
			_terraza()
		"calle":
			if _md_wall_mine():
				_celosia()
			_valla()
			_letrero()
		"placas":
			_placas()
		"aparcamiento":
			_aparcamiento()
	home()
	_commit()
	parts_built.append(k)
	fits = true

## a spot of the frame on the map (before the frame is set: the constants' own)
static func _w(q: Vector2) -> Vector2:
	return A + U * q.x + Vector2(-U.y, U.x) * q.y

# ---------------- the bar and its annexes ----------------
func _bar() -> void:
	var g := _low(BAR)
	var nw: Vector2 = BAR[0]
	var ne: Vector2 = BAR[1]
	var se: Vector2 = BAR[2]
	# the front to the porch and the road (seen from the east its left end is the south one)
	var ln := face(se, ne)
	var wins: Array = [Rect2(0.7, 0.9, 2.6, 1.6), Rect2(3.9, 0.9, 2.6, 1.6), Rect2(9.6, 0.9, 2.6, 1.6)]
	var door := Rect2(7.2, 0.0, 1.8, 2.4)
	var holes: Array = wins.duplicate()
	holes.append(door)
	masonry(0.0, ln, g, BAR_H, holes, [], "frente", "frente")
	_foot(0.0, ln, holes, 0x6e3a22, 0.5)
	for r: Rect2 in wins:
		window(r, 0x5a3a26, 0x1f2a33, 1)
		_toldo(r)
	_glass_door(door)
	_toldo(door)
	box(-0.04, BAR_H - 0.14, -0.02, ln + 0.08, 0.14, 0.1, 0xdedcd6)
	# its north face, to the porch's back: a door, two windows
	ln = face(ne, nw)
	var nh: Array = [Rect2(2.0, 0.9, 2.2, 1.4), Rect2(6.5, 0.0, 1.6, 2.3), Rect2(10.0, 0.9, 2.2, 1.4)]
	masonry(0.0, ln, g, BAR_H, nh, [], "frente", "frente")
	_foot(0.0, ln, nh, 0x6e3a22, 0.5)
	window(nh[0], 0x5a3a26, 0x1f2a33, 1)
	window(nh[2], 0x5a3a26, 0x1f2a33, 1)
	_glass_door(nh[1])
	box(-0.04, BAR_H - 0.14 + 0.004, -0.02, ln + 0.08, 0.14, 0.1, 0xdedcd6)
	home()
	_flat_top(BAR, BAR_H)
	box(5.0, BAR_H - 0.25, 3.5, 2.4, 0.9, 1.8, 0xe2e0da)          # a box on the roof (the kitchen's hood)
	box(5.9, BAR_H + 0.65, 4.0, 0.5, 0.6, 0.5, 0x9a9d9f)
	_prism(BAR, g, BAR_H)
	for q: Vector2 in BAR:
		feet.append(spot(q.x, q.y))

## a glass door in its hole: two leaves in brown frames
func _glass_door(r: Rect2) -> void:
	for k in range(2):
		var lw := (r.size.x - 0.06) / 2.0
		var lx := r.position.x + 0.03 + k * lw
		box(lx, 0.02, -DEEP + 0.02, lw, r.size.y - 0.05, 0.03, "vidrio")
		box(lx, 0.02, -DEEP + 0.05, 0.06, r.size.y - 0.05, 0.04, 0x5a3a26)
		box(lx + lw - 0.06, 0.02, -DEEP + 0.05, 0.06, r.size.y - 0.05, 0.04, 0x5a3a26)
		box(lx, r.size.y - 0.1, -DEEP + 0.05, lw, 0.07, 0.04, 0x5a3a26)
		box(lx, 0.9, -DEEP + 0.05, lw, 0.06, 0.04, 0x5a3a26)

## a red awning over a hole, rolled half down
func _toldo(r: Rect2) -> void:
	var y := r.end.y + 0.12
	box(r.position.x - 0.15, y + 0.28, 0.0, r.size.x + 0.3, 0.14, 0.16, 0x7a2a22)       # its box
	quad(Vector3(r.position.x - 0.12, y + 0.3, 0.12), Vector3(r.end.x + 0.12, y + 0.3, 0.12), Vector3(r.end.x + 0.12, y - 0.05, 0.75), Vector3(r.position.x - 0.12, y - 0.05, 0.75), "toldo", Vector3(0, 0.87, 0.5))
	box(r.position.x - 0.12, y - 0.25, 0.74, r.size.x + 0.24, 0.22, 0.012, "toldo")

## the grey or red foot along a face, cut round the holes that reach it
func _foot(x0: float, x1: float, holes: Array, hex: int, h: float) -> void:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < h:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, h, h, hex, 0.03, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, h, h, hex, 0.03, -1.5)

func _flat_top(pts: Array, h: float) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(q)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	flat(p, h - 0.2, "azotea")

## the two annexes: the store to the west (its back on the neighbour's yard), the one to the south
func _anexos() -> void:
	var g := _low(WEST + SOUTH)
	# the west one: white on a red foot; its long face to the porch's back corner and the neighbour
	var w0: Vector2 = WEST[0]
	var w1: Vector2 = WEST[1]
	var w2: Vector2 = WEST[2]
	var w3: Vector2 = WEST[3]
	var w4: Vector2 = WEST[4]
	var ln := face(w1, w0)                       # (its north end, under the porch)
	var dn := Rect2(1.2, 0.0, 1.1, 2.1)
	masonry(0.0, ln, g, ANNEX_H, [dn], [], "blanco", "blanco")
	_foot(0.0, ln, [dn], FOOT_RED, 0.6)
	_door_leaf(dn, 0x6e7276)
	_coping(ln, ANNEX_H)
	for pr: Array in [[w0, w4], [w4, w3], [w3, w2]]:
		ln = face(pr[0], pr[1])
		masonry(0.0, ln, g, ANNEX_H, [], [], "blanco", "blanco")
		_foot(0.0, ln, [], FOOT_RED, 0.6)
		_coping(ln, ANNEX_H)
	home()
	_flat_top(WEST, ANNEX_H)
	_prism(WEST, g, ANNEX_H)
	# the south one: white on a red foot, a door and a window to the east
	var s0: Vector2 = SOUTH[0]
	var s1: Vector2 = SOUTH[1]
	var s2: Vector2 = SOUTH[2]
	var s3: Vector2 = SOUTH[3]
	ln = face(s2, s1)
	var sh: Array = [Rect2(0.8, 0.0, 1.0, 2.1), Rect2(2.4, 1.2, 1.0, 0.9)]
	masonry(0.0, ln, g, ANNEX_H, sh, [], "blanco", "blanco")
	_foot(0.0, ln, sh, FOOT_RED, 0.6)
	_door_leaf(sh[0], 0x6e7276)
	window(sh[1], 0xd8d8d4, 0x1f2a33, 1)
	grille(sh[1], 0.12)
	_coping(ln, ANNEX_H)
	for pr: Array in [[s3, s2], [s0, s3]]:
		ln = face(pr[0], pr[1])
		masonry(0.0, ln, g, ANNEX_H, [], [], "blanco", "blanco")
		_foot(0.0, ln, [], FOOT_RED, 0.6)
		_coping(ln, ANNEX_H)
	home()
	_flat_top(SOUTH, ANNEX_H)
	_prism(SOUTH, g, ANNEX_H)
	for q: Vector2 in WEST + SOUTH:
		feet.append(spot(q.x, q.y))

## the coping along the top of a face (each one 4 mm higher than the one before: no two tops on one plane where they meet)
var _cop := 0
func _coping(ln: float, h: float) -> void:
	box(-0.04, h - 0.12 + _cop * 0.004, -0.02, ln + 0.08, 0.14, 0.08, 0xdedcd6)
	_cop += 1

# ---------------- the porch ----------------
## the porch's sheets: a plane from its back (x 0) at P_BACK up to its front (P_FRONT) at P_HIGH
func _sheet_y(x: float) -> float:
	return P_BACK + (P_HIGH - P_BACK) * clampf(x / P_FRONT, 0.0, 1.0)

func _porche() -> void:
	# the sheets over the L (its outline a little beyond the posts), their ribs
	var outline: Array = []
	for q: Vector2 in PORCH:
		outline.append(q)
	var p := PackedVector2Array()
	for q: Vector2 in outline:
		p.append(q)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	var idx := Geometry2D.triangulate_polygon(p)
	for t in range(0, idx.size(), 3):
		var a := p[idx[t]]
		var b := p[idx[t + 1]]
		var c := p[idx[t + 2]]
		roof([Vector3(a.x, _sheet_y(a.x), a.y), Vector3(b.x, _sheet_y(b.x), b.y), Vector3(c.x, _sheet_y(c.x), c.y)], "chapa")
	var z := -22.6
	while z < 10.8:
		var x_lo := 0.0 if z < 0.0 else 14.16
		var x_from := maxf(x_lo, _md_x(z))
		if x_from < P_FRONT - 0.2:
			bar(Vector3(x_from, _sheet_y(x_from) + 0.025, z), Vector3(P_FRONT - 0.05, _sheet_y(P_FRONT - 0.05) + 0.025, z), 0.05, 0.03, "chapa")
		z += 0.6
	porch_top = P_HIGH
	# the front's fascia (a band of the same sheet) under the board and along the Martín Descalzo edge
	var f0 := Vector2(P_FRONT, 10.9)
	var f1 := Vector2(P_FRONT, -22.8)
	var ln := face(f0, f1)
	box(0.0, P_LOW, 0.0, ln, P_HIGH - P_LOW + 0.05, 0.06, 0xd9dbdc)
	for i in range(int(ln / 0.25)):
		box(i * 0.25, P_LOW, 0.06, 0.06, P_HIGH - P_LOW + 0.05, 0.02, 0xc4c6c8)
	home()
	var m0 := _md_pt(0.6)
	var m1 := _md_pt(P_FRONT - 0.1)
	ln = face(m1, m0)
	var y1 := _sheet_y(m1.x)
	var y0 := _sheet_y(m0.x)
	quad(Vector3(0.0, y1 - 0.5, 0.03), Vector3(ln, y0 - 0.5, 0.03), Vector3(ln, y0 + 0.02, 0.03), Vector3(0.0, y1 + 0.02, 0.03), 0xd9dbdc, Vector3(0, 0, 1))
	quad(Vector3(ln, y0 - 0.5, 0.03), Vector3(0.0, y1 - 0.5, 0.03), Vector3(0.0, y1 + 0.02, 0.03), Vector3(ln, y0 + 0.02, 0.03), 0xd9dbdc, Vector3(0, 0, -1))
	home()
	# the board on the front: white ribbed sheet, the letters, a cup; a frame round it; its struts behind
	var b0 := Vector2(P_FRONT + 0.06, float(BOARD[1]))
	var b1 := Vector2(P_FRONT + 0.06, float(BOARD[0]))
	ln = face(b0, b1)
	box(0.0, BOARD_LO, -0.08, ln, BOARD_HI - BOARD_LO, 0.08, "tablero")
	for i in range(int(ln / 0.3)):
		box(i * 0.3 + 0.1, BOARD_LO + 0.05, 0.0, 0.05, BOARD_HI - BOARD_LO - 0.1, 0.015, 0xdedfdd)
	box(-0.05, BOARD_HI - 0.08, -0.09, ln + 0.1, 0.1, 0.12, 0xbfc1c3)
	box(-0.05, BOARD_LO - 0.004, -0.09, ln + 0.1, 0.08, 0.12, 0xbfc1c3)
	var my := (BOARD_LO + BOARD_HI) / 2.0
	var cx := ln * 0.42
	var bl := _sign(NAME, Vector3(cx, my + 0.3, 0.034), 150, LETTERS, 0.0078)      # (the user, 8 Dec: «La Llana» in place of the real name)
	bl.outline_size = 22
	bl.outline_modulate = Parts.col(LETTERS_EDGE)
	var bs := _sign("CAFÉ-BAR", Vector3(cx, my - 0.5, 0.034), 62, LETTERS, 0.0078)
	bs.outline_size = 12
	bs.outline_modulate = Parts.col(LETTERS_EDGE)
	_taza(Vector2(cx + 4.3, my - 0.05))
	board_spot = spot(P_FRONT, (float(BOARD[0]) + float(BOARD[1])) / 2.0)
	for k in range(int(ln / 3.0) + 1):
		var x := minf(k * 3.0 + 0.3, ln - 0.3)
		bar(Vector3(x, BOARD_LO + 0.1, -0.1), Vector3(x, P_HIGH + 0.02, -1.6), 0.06, 0.06, POST)
	home()
	solid(Vector3(P_FRONT, (BOARD_LO + BOARD_HI) / 2.0, (float(BOARD[0]) + float(BOARD[1])) / 2.0), Vector3(0.2, BOARD_HI - BOARD_LO, float(BOARD[1]) - float(BOARD[0])))
	# the posts: red along the front, grey ones inside (not in the bar, not on its front's walk)
	var zf := -22.2
	while zf <= 10.6:
		_post(Vector2(P_FRONT - 0.2, zf), RED)
		zf += 5.47
	for q: Vector2 in [Vector2(7.0, -4.5), Vector2(13.5, -4.5), Vector2(7.0, -11.0), Vector2(13.5, -11.0), Vector2(13.5, -17.0)]:
		if q.y > _md_z(q.x) + 0.6:
			_post(q, POST)
	# the beams from post to post along the front, under the sheets
	var fb := face(Vector2(P_FRONT - 0.2, 10.75), Vector2(P_FRONT - 0.2, -22.4))
	box(0.0, P_LOW - 0.22, -0.07, fb, 0.2, 0.14, POST)          # (a centimetre inside the posts' faces)
	home()

## the porch's edge on Martín Descalzo: its point at x, its z at x, its x at z
func _md_pt(x: float) -> Vector2:
	return Vector2(x, _md_z(x))

func _md_z(x: float) -> float:
	var a: Vector2 = PORCH[2]
	var b: Vector2 = PORCH[3]
	return a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x)

func _md_x(z: float) -> float:
	var a: Vector2 = PORCH[2]
	var b: Vector2 = PORCH[3]
	if z >= a.y:
		return 0.0
	return a.x + (b.x - a.x) * (z - a.y) / (b.y - a.y)

## a post of the porch from the floor to its sheets
func _post(at: Vector2, hex: int) -> void:
	var g := ground(at.x, at.y) - 0.2
	var top := _sheet_y(at.x) - 0.03
	box(at.x - 0.08, g, at.y - 0.08, 0.16, top - g, 0.16, hex)
	solid(Vector3(at.x, (g + top) / 2.0, at.y), Vector3(0.16, top - g, 0.16))
	feet.append(spot(at.x, at.y))
	posts += 1

## the cup on the board: a brown cup on its saucer, the steam over it (in the board's frame)
func _taza(at: Vector2) -> void:
	box(at.x - 0.45, at.y - 0.4, 0.02, 0.9, 0.08, 0.02, LETTERS_EDGE)
	box(at.x - 0.3, at.y - 0.32, 0.02, 0.6, 0.55, 0.02, LETTERS_EDGE)
	box(at.x - 0.25, at.y - 0.27, 0.035, 0.5, 0.45, 0.012, LETTERS)
	box(at.x + 0.3, at.y - 0.18, 0.02, 0.18, 0.06, 0.02, LETTERS_EDGE)
	box(at.x + 0.42, at.y - 0.18, 0.02, 0.06, 0.28, 0.02, LETTERS_EDGE)
	box(at.x + 0.3, at.y + 0.04, 0.02, 0.18, 0.06, 0.02, LETTERS_EDGE)
	for k in range(3):
		box(at.x - 0.17 + k * 0.15, at.y + 0.33 + (k % 2) * 0.06, 0.02, 0.04, 0.3, 0.012, LETTERS_EDGE)

## the tables and chairs before the bar's front, under the porch
func _terraza() -> void:
	for z: float in [1.2, 3.6, 6.0, 8.4]:
		for x: float in [16.0, 18.3]:
			var gy := ground(x, z)
			drum(Vector3(x, gy, z), 0.06, 0.04, 0.72, 0x8a8f93, 8)
			drum(Vector3(x, gy + 0.72, z), 0.38, 0.38, 0.03, 0xe8e6e0, 14)
			solid(Vector3(x, gy + 0.37, z), Vector3(0.7, 0.75, 0.7))
			feet.append(spot(x, z))
			for s: float in [-1.0, 1.0]:
				_silla(Vector2(x, z + s * 0.62), s)

## a red plastic chair, its seat toward the table (z of the table is at -side), its back away
func _silla(at: Vector2, side: float) -> void:
	var gy := ground(at.x, at.y)
	box(at.x - 0.22, gy + 0.42, at.y - 0.21, 0.44, 0.04, 0.42, RED)
	for q: Vector2 in [Vector2(-0.2, -0.19), Vector2(0.17, -0.19), Vector2(-0.2, 0.16), Vector2(0.17, 0.16)]:
		box(at.x + q.x, gy, at.y + q.y, 0.03, 0.42, 0.03, RED)
	box(at.x - 0.22, gy + 0.46, at.y + side * 0.2 - 0.015, 0.44, 0.42, 0.03, RED)
	chairs += 1

# ---------------- the Martín Descalzo side ----------------
## the lattice wall on its red foot under the porch's edge, from the porch's corner on the street to its west corner;
## and the party wall from there round the neighbour's yard
func _celosia() -> void:
	var a := MD_N
	var b := MD_END
	var fa := _to_frame(a)
	var fb := _to_frame(b)
	var ln := face(fa, fb)
	var foot := 0.45
	var top := 1.95
	var gl := minf(MapData.height(a), MapData.height(b)) - level
	box(0.0, gl - 0.3, -0.2, ln, foot - gl + 0.3, 0.2, FOOT_RED)                      # the red foot
	var x := 0.0
	var piers: Array = []
	while x < ln - 0.1:
		piers.append(x)
		x += 2.4
	piers.append(ln - 0.3)
	for px: float in piers:
		box(px, foot, -0.2, 0.3, top - foot, 0.2, "blanco")
	for i in range(piers.size() - 1):
		var x0: float = piers[i] + 0.3
		var x1: float = piers[i + 1]
		if x1 - x0 < 0.1:
			continue
		var uvs: Array = [Vector2(x0 / 0.4, (top - foot) / 0.4), Vector2(x1 / 0.4, (top - foot) / 0.4), Vector2(x1 / 0.4, 0.0), Vector2(x0 / 0.4, 0.0)]
		quad(Vector3(x0, foot, -0.1), Vector3(x1, foot, -0.1), Vector3(x1, top, -0.1), Vector3(x0, top, -0.1), "celosia", Vector3(0, 0, 1), uvs)
	box(-0.02, top, -0.22, ln + 0.04, 0.06, 0.24, 0xdedcd6)                            # its coping
	solid(Vector3((fa.x + fb.x) / 2.0, (gl + top) / 2.0, (fa.y + fb.y) / 2.0), Vector3(ln, top - gl + 0.3, 0.2), -atan2(fb.y - fa.y, fb.x - fa.x))
	lattice_m += ln
	home()
	feet.append(a)
	feet.append(b)
	# the party wall: white on its red foot, as high as the porch's back
	for pr: Array in [[MD_S, MD_W2], [MD_W2, A]]:
		var pa: Vector2 = pr[0]
		var pb: Vector2 = pr[1]
		var qa := _to_frame(pa)
		var qb := _to_frame(pb)
		var l2 := face(qa, qb)
		var lo := minf(MapData.height(pa), MapData.height(pb)) - level
		box(0.0, lo - 0.3, -0.2, l2, P_BACK - 0.05 - lo + 0.3, 0.2, "blanco")
		plinth(0.0, l2, lo + 0.6, lo + 0.6, FOOT_RED, 0.03, lo - 0.3)
		solid(Vector3((qa.x + qb.x) / 2.0, (lo + P_BACK) / 2.0, (qa.y + qb.y) / 2.0), Vector3(l2, P_BACK - lo, 0.2), -atan2(qb.y - qa.y, qb.x - qa.x))
		home()
		feet.append(pa)

## the car park's mesh fence on its low red wall, from the porch's corner to the corner of the streets; a low white
## wall along the car park's north edge from there, round the sign's foot
func _valla() -> void:
	var a := CORNER
	var b := MD_N + (CORNER - MD_N).normalized() * 0.3
	if _md_wall_mine():
		_fence(a + (b - a).normalized() * 0.3, b, 0.5, 1.6, FOOT_RED, 0x6a6d70)
		fence_m += a.distance_to(b)
	# the low white wall along the north edge (8 m)
	var c := CORNER + JUNCTION * 8.0
	var fa := _to_frame(CORNER + JUNCTION * 0.25)
	var fc := _to_frame(c)
	var ln := face(fa, fc)
	var lo := minf(MapData.height(CORNER), MapData.height(c)) - level
	box(0.0, lo - 0.3, -0.25, ln, 0.75, 0.25, "blanco")
	box(-0.02, lo + 0.45, -0.27, ln + 0.04, 0.05, 0.29, 0xdedcd6)
	solid(Vector3((fa.x + fc.x) / 2.0, lo + 0.1, (fa.y + fc.y) / 2.0), Vector3(ln, 0.8, 0.25), -atan2(fc.y - fa.y, fc.x - fa.x))
	home()
	feet.append(c)

## the tall sign at the car park's corner: two lattice towers, a white board with «CAFÉ-BAR» in blue in a blue frame,
## a walkway under it, two floodlights on top. It faces the junction (north-east).
func _letrero() -> void:
	var t0 := CORNER + JUNCTION * 1.2
	var t1 := CORNER + JUNCTION * 7.6
	var f0 := _to_frame(t0)
	var f1 := _to_frame(t1)
	var ln := face(f1, f0)                       # (seen from the junction: x from the east tower to the corner one)
	var g := minf(MapData.height(t0), MapData.height(t1)) - level
	var tall := g + 7.4                  # (the towers' tops, in the frame)
	for tx: float in [0.0, ln]:
		_torre(tx, g, tall)
	var b0 := tall - 1.7
	box(-0.6, b0 - 0.1, -0.4, ln + 1.2, 1.7, 0.3, SIGN_BLUE)
	box(-0.45, b0 + 0.05, -0.1, ln + 0.9, 1.4, 0.02, WHITE)
	box(-0.45, b0 + 0.05, -0.42, ln + 0.9, 1.4, 0.02, WHITE)                        # (its back the same)
	for side: Array in [[-0.065, false], [-0.435, true]]:                    # (both faces: the name, «CAFÉ-BAR» under it)
		_sign(NAME, Vector3(ln / 2.0, b0 + 0.97, float(side[0])), 112, SIGN_BLUE, 0.0072, bool(side[1]))
		_sign("CAFÉ-BAR", Vector3(ln / 2.0, b0 + 0.36, float(side[0])), 62, SIGN_BLUE, 0.0072, bool(side[1]))
	box(-0.7, b0 - 0.35, -0.75, ln + 1.4, 0.06, 0.9, 0x8a8f93)                      # the walkway
	box(-0.7, b0 - 0.35, -0.77, ln + 1.4, 0.5, 0.02, 0x6a6d70)
	for tx: float in [0.3, ln - 0.3]:
		bar(Vector3(tx, tall + 0.3, -0.2), Vector3(tx, tall + 1.3, -0.2), 0.06, 0.06, RUST)
		box(tx - 0.25, tall + 1.3, -0.45, 0.5, 0.3, 0.35, 0x2a2a2a)
		quad(Vector3(tx - 0.2, tall + 1.31, 0.0 - 0.1), Vector3(tx + 0.2, tall + 1.31, -0.1), Vector3(tx + 0.2, tall + 1.31, -0.4), Vector3(tx - 0.2, tall + 1.31, -0.4), "foco", Vector3.DOWN)
	home()
	solid(Vector3((f0.x + f1.x) / 2.0, tall - 0.85, (f0.y + f1.y) / 2.0), Vector3(ln + 1.2, 1.7, 0.4), -atan2(f0.y - f1.y, f0.x - f1.x))
	for q: Vector2 in [t0, t1]:
		var fq := _to_frame(q)
		solid(Vector3(fq.x, (g + tall) / 2.0, fq.y), Vector3(0.55, tall - g, 0.55))
		feet.append(q)
	# the concrete feet of the towers
	face(f1, f0)
	for tx: float in [0.0, ln]:
		box(tx - 0.45, g - 0.2, -0.66, 0.9, 0.55, 0.904, 0xd0cdc6)      # (its near side 6 mm inside the low wall's face)
	home()

## a tower of the sign at x along it: four angle posts, rings and crossed bars, rusty brown
func _torre(x: float, g: float, tall: float) -> void:
	var h := 0.24
	for q: Vector2 in [Vector2(-h, -h), Vector2(h, -h), Vector2(-h, h), Vector2(h, h)]:
		box(x + q.x - 0.03, g + 0.3, -0.2 + q.y - 0.03, 0.06, tall - g - 0.3, 0.06, RUST)
	var y := g + 0.6
	var i := 0
	while y < tall - 0.2:
		for s: Array in [[Vector3(-h, 0, -h), Vector3(h, 0, -h)], [Vector3(-h, 0, h), Vector3(h, 0, h)], [Vector3(-h, 0, -h), Vector3(-h, 0, h)], [Vector3(h, 0, -h), Vector3(h, 0, h)]]:
			var pa: Vector3 = s[0]
			var pb: Vector3 = s[1]
			bar(Vector3(x + pa.x, y, -0.2 + pa.z), Vector3(x + pb.x, y, -0.2 + pb.z), 0.03, 0.03, RUST)
		var d := 1 if i % 2 == 0 else -1
		bar(Vector3(x - h, y, -0.2 - h), Vector3(x + h, y + 0.7, -0.2 - h * d), 0.025, 0.025, RUST)
		bar(Vector3(x - h, y, -0.2 + h), Vector3(x + h, y + 0.7, -0.2 + h * d), 0.025, 0.025, RUST)
		y += 0.7
		i += 1

# ---------------- the carport with the solar panels ----------------
func _placas() -> void:
	var lx := CP_SIZE.x
	var lz := CP_SIZE.y
	var g := _low([Vector2(0, 0), Vector2(lx, 0), Vector2(0, lz), Vector2(lx, lz)])
	var lo := 2.7                         # the roof falls to the long side at z 0
	var hi := 3.3
	var x := 0.3
	while x < lx:
		for z: float in [0.4, lz - 0.4]:
			var top := lo + (hi - lo) * z / lz
			box(minf(x, lx - 0.3) - 0.09, g, z - 0.09, 0.18, top - g, 0.18, WHITE)
			solid(Vector3(minf(x, lx - 0.3), (g + top) / 2.0, z), Vector3(0.18, top - g, 0.18))
			feet.append(spot(minf(x, lx - 0.3), z))
		x += 5.0
	for z: float in [0.4, lz - 0.4]:
		var top := lo + (hi - lo) * z / lz
		box(-0.1, top, z - 0.1, lx + 0.2, 0.22, 0.2, WHITE)
	var nr := Vector3(0, lz, -(hi - lo)).normalized()
	if nr.y < 0.0:
		nr = -nr
	var a := Vector3(-0.2, lo - 0.02 + 0.22, -0.3)
	var b := Vector3(lx + 0.2, lo - 0.02 + 0.22, -0.3)
	var c := Vector3(lx + 0.2, hi + 0.04 + 0.22, lz + 0.3)
	var d := Vector3(-0.2, hi + 0.04 + 0.22, lz + 0.3)
	quad(a, b, c, d, 0xe4e4e0, nr)
	quad(a, d, c, b, 0xe4e4e0, -nr)
	# the panels in six groups along it
	for k in range(6):
		var x0 := 0.6 + k * (lx - 1.2) / 6.0
		var x1 := x0 + (lx - 1.2) / 6.0 - 0.3
		var z0 := 0.3
		var z1 := lz - 0.3
		var y0 := lo + 0.22 + (hi - lo) * z0 / lz + 0.08
		var y1 := lo + 0.22 + (hi - lo) * z1 / lz + 0.08
		quad(Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), "panel", nr)
		for j in range(1, 4):
			var zz := z0 + (z1 - z0) * j / 4.0
			var yy := y0 + (y1 - y0) * j / 4.0
			box(x0, yy + 0.003, zz - 0.012, x1 - x0, 0.01, 0.024, 0x9a9d9f)
		panels += 1
	solid(Vector3(lx / 2.0, (lo + hi) / 2.0 + 0.22, lz / 2.0), Vector3(lx, 0.3, lz))
	# the concrete under it
	var cut := _caps(spot(lx / 2.0, lz / 2.0), 60.0)
	var ring := ccw([spot(-1.0, -1.0), spot(lx + 1.0, -1.0), spot(lx + 1.0, lz + 1.0), spot(-1.0, lz + 1.0)])
	for p: PackedVector2Array in _minus([ring], cut):
		paved += _lay_map(p, LIFT + 0.002, "hormigon")
		_no_furniture(p)

# ---------------- the car park ----------------
func _aparcamiento() -> void:
	var cutters: Array = _caps(_w(Vector2(25.0, -8.0)), 100.0)
	var ring: Array = [CORNER, MD_N, _w(Vector2(P_FRONT + 0.1, -22.9)), _w(Vector2(P_FRONT + 0.1, 10.9)), _w(BAR[2]), _w(Vector2(9.77, 15.18)),
		Vector2(382.78, -1070.59), Vector2(403.72, -1079.59), Vector2(404.0, -1100.0), Vector2(397.0, -1116.0), CORNER + JUNCTION * 12.0]
	for p: PackedVector2Array in _minus([ccw(ring)], cutters):
		paved += _lay_map(p, LIFT, "patio")
		_no_furniture(p)
	# under the porch: grey concrete
	var under: Array = []
	for q: Vector2 in PORCH:
		under.append(_w(q))
	for p: PackedVector2Array in _minus([ccw(under)], cutters):
		paved += _lay_map(p, LIFT + 0.004, "hormigon")      # (over the car park's asphalt where they meet)
		_no_furniture(p)
	# the bays before the porch's front, white lines across
	var z := -20.0
	while z < 9.5:
		var a := Vector2(P_FRONT + 1.0, z)
		var b := Vector2(P_FRONT + 5.8, z)
		var ga := ground(a.x, a.y) + LIFT + 0.006
		var gb := ground(b.x, b.y) + LIFT + 0.006
		quad(Vector3(a.x, ga, z - 0.06), Vector3(b.x, gb, z - 0.06), Vector3(b.x, gb, z + 0.06), Vector3(a.x, ga, z + 0.06), WHITE, Vector3.UP)
		z += 2.6
