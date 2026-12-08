extends "res://scripts/parcela.gd"
## The public school of Santa Ana by the Calle del Ruiseñor (Catastro 5087001; the user, 6 Dec 2026: «Si, Santa Ana para
## Pretil»; 8 Dec: «Si, ves con el colegio»). By hand, as Street View 2024 (Pretil's notes, colegio_santa_ana/) and the
## orthophoto show it, and the user's two photos of the way in (8 Dec: «Falta el balconcillo, el estandarte y una de las
## banderas»; «Añade el SANTANA»). No saffron here («Sin azafrán»).
##   - the main block (Catastro part 4): two floors of red brick, bands of white-framed windows between brick piers, some
##     of their white blinds down, a thick grey coping on a flat roof with a long skylight; the way in on the west face
##     to the Ruiseñor, in a recess under a little balcony with «C.P. Santona» on it (the user: «Decía de cambiarle el nombre
##     a Santona»), the town's crest on a plaque
##     and three flags (La Mancha's, Spain's, Europe's) on upright poles in it;
##   - the two one-floor wings of brick under hipped tile roofs with a concrete eave (parts 2, north, and 1, south) and the
##     white annex east of the south one (not in Catastro; as big as its white roof on the orthophoto); the open porch
##     west of the north wing (not in Catastro either): a flat concrete roof on brick piers, open to the yard;
##   - the yard: concrete round the buildings, the blue court with its lines, goals and hoops, the sand of the north yard
##     (Catastro's part 3, no floors) with its trees, the garden of cypresses south-west of the main block, benches;
##   - the railing on its low white wall along the Ruiseñor, the Calle de Santa Ana and the little street to the south,
##     with the open gate before the way in; brick walls to the neighbours. The sports hall north of the court is
##     Texturas's house (ats_pab) and the little hut by the Ruiseñor (rui_x27) too: they are left as they are.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "5087001VJ5658N"

# the frame: the main block's north-west corner, along its north face (x, east-south-east), across (z, down the Ruiseñor)
const O := Vector2(769.8, 316.5)
const U := Vector2(0.894427, 0.447214)
# the buildings (frame)
const MAIN := [Vector2(21.6, 0.6), Vector2(14.7, 0.6), Vector2(14.7, 3.8), Vector2(7.6, 3.8), Vector2(7.6, 0.0), Vector2(0.0, 0.0),
	Vector2(0.0, 35.45), Vector2(7.95, 35.45), Vector2(7.95, 32.5), Vector2(14.3, 32.5), Vector2(14.3, 35.5), Vector2(21.6, 35.5)]
const NORTH_W := Rect2(9.3, -28.5, 13.3, 17.95)            # the north wing (part 2)...
const NORTH_LOW := Rect2(9.3, -10.55, 7.3, 4.2)            # ...and its low end towards the main block
const SOUTH_W := Rect2(28.05, 41.7, 19.4, 13.6)            # the south wing (part 1)...
const SOUTH_LOW := Rect2(23.8, 42.0, 4.25, 6.75)           # ...and its low piece to the west
const ANNEX := Rect2(47.45, 39.0, 10.55, 17.5)             # the white annex (against the south wing's east face)
const PORCH := Rect2(-8.5, -28.5, 17.8, 9.0)               # the open porch (against the north wing's west face)
const HALL := [Vector2(56.62, -84.66), Vector2(26.65, -82.2), Vector2(30.72, -32.47), Vector2(60.69, -34.93)]   # Texturas's sports hall (ats_pab)
const SKY := Rect2(7.2, 14.0, 3.2, 15.0)                   # the skylight on the main block's roof
const COURT := Rect2(28.5, 0.5, 20.0, 33.5)
# the plot's edge: the railing from the Calle de Santa Ana round to the little south street (6.2 m off Santa Ana's middle,
# 6 m off the Ruiseñor's, 3.6 m off the little street's), stepping round the hut; the walls to the neighbours
const RING := [Vector2(-12.13, -93.5), Vector2(18.71, -100.86), Vector2(33.92, -102.66), Vector2(45.01, -104.18), Vector2(54.0, -104.3),
	Vector2(54.0, -84.6), Vector2(56.62, -84.66), Vector2(60.69, -34.93), Vector2(58.0, -34.71), Vector2(58.0, -17.4), Vector2(58.5, -16.73),
	Vector2(58.72, 0.94), Vector2(58.0, 1.2), Vector2(58.0, 56.5), Vector2(47.5, 56.5), Vector2(47.45, 55.1), Vector2(40.25, 55.23),
	Vector2(28.04, 55.41), Vector2(28.07, 52.56), Vector2(-11.1, 53.42), Vector2(-9.29, -25.28), Vector2(-10.36, -50.6), Vector2(-9.7, -50.6),
	Vector2(-9.7, -57.6), Vector2(-10.66, -57.6)]
const SAND_Z := -31.0               # the north yard's sand from here north
const GARDEN := Rect2(-12.0, 37.0, 35.5, 17.0)             # the cypresses' garden (cut by the plot's edge)
const GATE := [12.0, 15.0]          # the gate before the way in (z, on the Ruiseñor)
const DOOR := [12.4, 14.8]          # the way in (z along the west face)
const CAR_GATE := [-42.0, -37.5]    # the yard's gate for vans on the Ruiseñor (z), shut
const NORTH_GATE := [24.0, 28.5]    # and its gate on the Calle de Santa Ana (x), shut
const FL := 0.3                     # the floor inside over the ground at the way in
const STOREY := 3.3
const TOP := 6.95                   # the main block's walls' top over its floor...
const COPE := 0.45                  # ...and its coping
const WING_TOP := 3.3               # the wings' eaves over their floor
const R_LOW := 0.45                 # the railing's low wall...
const R_TALL := 1.55                # ...and its bars over it
const LIFT := 0.015

const WHITE := 0xf2f1ec
const BARS := 0x4a4038              # the railing's dark bronze
const CONCRETE := 0xb8b2a6          # the main block's coping
const BLIND := 0xe9e7e1
const FRAME_W := 0xf4f4f0

var parts_built: Array = []         # (self-test)
var windows := 0
var trees := 0
var benches := 0
var rail_m := 0.0                   # metres of railing
var wall_m := 0.0                   # metres of wall to the neighbours
var sand := 0.0                     # square metres of the north yard's sand
var court_m2 := 0.0
var name_spot := Vector2.ZERO       # (self-test: the name over the way in, on the map)
var gate_spot := Vector2.ZERO       # (self-test: the open gate's middle, on the map)
var door_spot := Vector2.ZERO       # (self-test: before the way in, on the map)
var flags: Array = []               # the three flags (cloths that move)

## builds the school's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("cpsana.gd: the map still has Catastro's boxes on the school of Santa Ana (rebake with CPSANA_RC)")
		return []
	var out: Array = []
	for k: String in ["edificio", "alas", "patio", "vallas"]:
		var s = load("res://scripts/cpsana.gd").new()
		s.build(world, k)
		out.append(s)
	return out

static func _generic_here() -> bool:
	var probe := _w(Vector2(3.5, 18.0))
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

static func _w(q: Vector2) -> Vector2:
	return O + U * q.x + Vector2(-U.y, U.x) * q.y

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"azotea":           # the flat roof's gravel, brownish (the orthophoto)
			m = Tex.mat("granular_concrete", Color(0.6, 0.48, 0.4))
		"arena":            # the north yard's sand
			m = _glow(Tex.mat("granular_concrete", Color(0.8, 0.7, 0.55)), 0.05)
		"pista":            # the court's blue
			m = _glow(Tex.mat("granular_concrete", Color(0.33, 0.5, 0.66)), 0.05)
		"linea":
			m = _glow(Tex.mat("granular_concrete", Color(0.95, 0.95, 0.93)), 0.1)
		"hoja":
			m = _glow(Tex.mat("granular_concrete", Color(0.27, 0.42, 0.18)), 0.04)
		"cipres":
			m = _glow(Tex.mat("granular_concrete", Color(0.15, 0.29, 0.13)), 0.03)
		"palma":
			m = _glow(Tex.mat("granular_concrete", Color(0.3, 0.48, 0.18)), 0.05)
		"eave":             # the wings' concrete eaves
			m = Tex.mat("granular_concrete", Color(0.72, 0.7, 0.66))
		"lucernario":       # the skylight's ribbed glass
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.82, 0.86, 0.88)
			gm.roughness = 0.3
			gm.metallic_specular = 0.6
			m = _glow(gm, 0.1)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "CPSantaAna_" + k
	var pts: Array = []
	match k:
		"edificio":
			pts = MAIN
		"alas":
			pts = _corners([NORTH_W, SOUTH_W, ANNEX])
		_:
			pts = RING
	var wp: Array = []
	for q: Vector2 in pts:
		wp.append(_w(q))
	_frame(O, U, _mean_ground(wp))
	W.add_child(self)
	match k:
		"edificio":
			_bloque()
		"alas":
			_ala_norte()
			_ala_sur()
			_anexo()
		"patio":
			_suelos()
			_pista()
			_arboles()
			_bancos()
		"vallas":
			_rejas()
			_tapias()
	home()
	_commit()
	parts_built.append(k)
	fits = true

func _corners(rects: Array) -> Array:
	var out: Array = []
	for r: Rect2 in rects:
		out.append_array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	return out

## the frame's floor over the ground at a spot of the frame (the way in: FL over the ground there)
func _floor_at(q: Vector2) -> float:
	return ground(q.x, q.y) + FL

# ---------------- the main block ----------------
## its walls: each face with its windows, the way in on the west one; the piers, the coping, the roof and its skylight
func _bloque() -> void:
	var fl := _floor_at(Vector2(-1.0, (float(DOOR[0]) + float(DOOR[1])) / 2.0))
	var top := fl + TOP
	var g := _low(MAIN)
	var n := MAIN.size()
	for i in range(n):
		var a: Vector2 = MAIN[i]
		var b: Vector2 = MAIN[(i + 1) % n]
		var ln := face(a, b)
		if ln < 0.5:
			continue
		var holes: Array = []                  # [Rect2, kind]
		if i == 5:                              # the west face, to the Ruiseñor: six bays between piers
			holes = _front_holes(ln, fl)
		elif ln > 6.0:                          # the long faces to the yard: a window each 3.6 m, on both floors; the east
			var k := int((ln - 1.6) / 3.6)      # one (i 11) has a door to the yard in the middle of its ground floor
			var x0 := (ln - k * 3.6) / 2.0 + 0.5
			for j in range(k):
				for y: float in [fl + 0.95, fl + STOREY + 0.95]:
					if i == 11 and j == k / 2 and y < fl + STOREY:
						holes.append([Rect2(x0 + j * 3.6 + 0.4, fl, 1.8, 2.4), "door"])
					else:
						holes.append([Rect2(x0 + j * 3.6, y, 2.6, 1.45), "blind" if (i + j) % 4 == 0 else "win"])
		var rects: Array = []
		for h: Array in holes:
			rects.append(h[0])
		masonry(0.0, ln, g, top, rects, [], "brick", "brick")
		for h: Array in holes:
			_hole(h[0], String(h[1]))
		# the piers on the front, and the coping on every face (each 4 mm higher than the one before where they meet)
		if i == 5:
			for j in range(7):
				var px := ln * j / 6.0
				box(px - 0.3, g, 0.0, 0.6, top - g, 0.14, "brick")
		box(-0.15, top, -0.2, ln + 0.3, COPE + i * 0.004, 0.3, CONCRETE)
		home()
	# the roof: gravel inside the coping, the skylight
	var inner := PackedVector2Array()
	for q: Vector2 in MAIN:
		inner.append(q)
	if Geometry2D.is_polygon_clockwise(inner):
		inner.reverse()
	flat(inner, top + 0.08, "azotea")
	var s := SKY
	var ry := top + 0.08
	box(s.position.x, ry, s.position.y, s.size.x, 0.35, s.size.y, CONCRETE)
	var mx := s.position.x + s.size.x / 2.0
	for e: Array in [[s.position.x + 0.1, mx], [s.end.x - 0.1, mx]]:
		var x0: float = e[0]
		var x1: float = e[1]
		var nn := Vector3(signf(x0 - x1) * 0.6, 1.0, 0.0).normalized()
		if x0 < x1:
			quad(Vector3(x0, ry + 0.35, s.end.y - 0.1), Vector3(x1, ry + 1.0, s.end.y - 0.1), Vector3(x1, ry + 1.0, s.position.y + 0.1), Vector3(x0, ry + 0.35, s.position.y + 0.1), "lucernario", nn)
		else:
			quad(Vector3(x0, ry + 0.35, s.position.y + 0.1), Vector3(x1, ry + 1.0, s.position.y + 0.1), Vector3(x1, ry + 1.0, s.end.y - 0.1), Vector3(x0, ry + 0.35, s.end.y - 0.1), "lucernario", nn)
	for z: float in [s.position.y + 0.1, s.end.y - 0.1]:
		tri(Vector3(s.position.x + 0.1, ry + 0.35, z), Vector3(mx, ry + 1.0, z), Vector3(s.end.x - 0.1, ry + 0.35, z), "lucernario", Vector3(0, 0, signf(z - s.get_center().y)))
	# the way in: its recess, the glass doors, the name over it, the flags over that
	_entrada(fl)
	# its solids: three boxes over its plan
	for r: Rect2 in [Rect2(0.0, 0.0, 7.6, 35.45), Rect2(7.6, 3.8, 7.1, 28.7), Rect2(14.7, 0.6, 6.9, 34.9)]:
		solid(Vector3(r.get_center().x, (g + top) / 2.0, r.get_center().y), Vector3(r.size.x, top - g, r.size.y))
	for q: Vector2 in MAIN:
		feet.append(spot(q.x, q.y))

## the front's holes: in each bay one window on each floor; in the second the way in below and the name band
func _front_holes(ln: float, fl: float) -> Array:
	var out: Array = []
	var bay := ln / 6.0
	for j in range(6):
		var cx := bay * (j + 0.5)
		for y: float in [fl + 0.95, fl + STOREY + 0.95]:
			if j == 2 and y < fl + STOREY:
				continue
			out.append([Rect2(cx - 1.3, y, 2.6, 1.45), "blind" if (j + int(y > fl + 2.0)) % 3 == 0 else "win"])
	out.append([Rect2(float(DOOR[0]) - 0.2, fl - 0.02, float(DOOR[1]) - float(DOOR[0]) + 0.4, 2.75), "porch"])
	return out

## what goes in a hole of the wall being built
func _hole(r: Rect2, kind: String) -> void:
	match kind:
		"win":
			window(r, FRAME_W, 0x2a3540, 0)
			_sill(r)
			windows += 1
		"blind":
			_window_shut(r, 0.55, BLIND, FRAME_W)
			windows += 1
		"blind_full":
			_window_shut(r, 0.92, BLIND, FRAME_W)
			windows += 1
		"door":
			_door_leaf(r, 0x6a5a4a)
		"porch":
			pass

func _sill(r: Rect2) -> void:
	box(r.position.x - 0.04, r.position.y - 0.046, -0.02, r.size.x + 0.08, 0.05, 0.1, 0xd8d2c6)

## the way in: a recess 1.6 m deep in the west face, its glass doors at the back, the floor of it, its ceiling; the
## little balcony over it with the name, the crest and the flags
func _entrada(fl: float) -> void:
	var z0 := float(DOOR[0]) - 0.2
	var z1 := float(DOOR[1]) + 0.2
	var deep := 1.6
	var hy := fl + 2.73
	# its sides, back and ceiling (the frame's x is into the block)
	box(0.0, fl - 0.3, z0 - 0.12, deep, hy - fl + 0.3, 0.12, "brick")
	box(0.0, fl - 0.3, z1, deep, hy - fl + 0.3, 0.12, "brick")
	quad(Vector3(0.0, hy - 0.004, z0), Vector3(deep, hy - 0.004, z0), Vector3(deep, hy - 0.004, z1), Vector3(0.0, hy - 0.004, z1), WHITE, Vector3.DOWN)
	box(0.004, fl - 0.3, z0, deep - 0.004, 0.3, z1 - z0, 0xb9b3a7)                           # its floor (4 mm behind the wall's face)
	var gw := (z1 - z0 - 0.2) / 2.0
	for k in range(2):                                                                     # the two glass leaves, in dark frames
		var lz := z0 + 0.1 + k * gw
		box(deep - 0.055, fl + 0.004, lz + 0.004, 0.03, 2.492, gw - 0.008, "vidrio")      # (inside its frame, off the frame's faces)
		for q: Array in [[lz, 0.06], [lz + gw - 0.06, 0.06]]:
			box(deep - 0.08, fl, float(q[0]), 0.06, 2.5, float(q[1]), 0x3a3836)
		box(deep - 0.08, fl + 2.44, lz, 0.06, 0.06, gw, 0x3a3836)
	box(deep - 0.02, fl + 2.5, z0, 0.02, hy - fl - 2.5, z1 - z0, 0x3a3836)
	quad(Vector3(0.6, hy - 0.008, z0 + 0.6), Vector3(1.0, hy - 0.008, z0 + 0.6), Vector3(1.0, hy - 0.008, z1 - 0.6), Vector3(0.6, hy - 0.008, z1 - 0.6), "foco", Vector3.DOWN)
	# two steps up to it from the forecourt
	var gy := ground(-0.6, (z0 + z1) / 2.0)
	if fl - gy > 0.05:
		for i in range(2):
			box(-0.4 - (1 - i) * 0.35, gy - 0.2, z0 - 0.2, 0.396 + (1 - i) * 0.35, (fl - gy) * (i + 1) / 2.0 + 0.2, z1 - z0 + 0.4, 0xd8d4cc)
	# the little balcony over it (the user's photos): a concrete slab out from the wall between the two piers of the bay,
	# its grey edge showing under a brick parapet with a stone coping; «C.P.» and «Santona» in dark letters on its front,
	# the town's crest on a plaque at its left end; the three flags on upright poles standing in it (the frame's -x is out)
	var bz0 := 35.45 * 2.0 / 6.0 + 0.3 + 0.004               # (between the bay's piers: 0.6 wide on the bay lines)
	var bz1 := 35.45 * 3.0 / 6.0 - 0.3 - 0.004
	var bc := (bz0 + bz1) / 2.0
	var D := 1.3                                             # how far it stands out
	var bt := fl + 4.3                                       # the parapet's top, under the upper window's sill
	box(-D - 0.1, hy, bz0, D + 0.096, 0.3, bz1 - bz0, 0xd6d2c8)                          # the slab (its edge, its underside)
	box(-D, hy + 0.3, bz0, 0.2, bt - hy - 0.3, bz1 - bz0, "brick")                       # the parapet's front...
	for wz: float in [bz0, bz1 - 0.2]:                                                    # ...and its sides
		box(-D + 0.2, hy + 0.3, wz, D - 0.204, bt - hy - 0.3, 0.2, "brick")
	box(-D - 0.03, bt, bz0, 0.26, 0.06, bz1 - bz0, 0xd8d4cc)                             # the coping
	for cz: float in [bz0, bz1 - 0.23]:
		box(-D + 0.23, bt, cz, D - 0.234, 0.06, 0.23, 0xd8d4cc)
	solid(Vector3(-D / 2.0 - 0.05, (hy + bt) / 2.0, bc), Vector3(D + 0.1, bt - hy, bz1 - bz0))
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif", "DejaVu Serif"])
	serif.font_weight = 700
	var keep := _xf
	_xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-D - 0.006, 0.0, 0.0))     # (facing -x: out to the street; its x runs south)
	var cp := _sign("C.P.", Vector3(bc - 1.0, fl + 3.95, 0.0), 56, 0x3b3a3c, 0.0058, false, serif)
	var l := _sign("Santona", Vector3(bc + 0.75, fl + 3.45, 0.0), 56, 0x3b3a3c, 0.0058, false, serif)
	_xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-D - 0.04, 0.0, 0.0))
	_sign("MATRITELLUS", Vector3(bc - 2.2, fl + 3.95, 0.0), 20, 0xf0e2c0, 0.0026, false, _letra())
	_xf = keep
	cp.name = "SiglasColegio"
	l.name = "NombreColegio"
	name_spot = spot(-D - 0.2, bc)
	door_spot = spot(-1.5, (z0 + z1) / 2.0)
	# the crest («el estandarte»): a red-brown plaque with the town's shield, wrought iron over it
	box(-D - 0.034, fl + 3.15, bc - 2.45, 0.03, 0.9, 0.5, 0x6e2f22)
	var shield := Sprite3D.new()
	shield.texture = _escudo()
	shield.pixel_size = 0.0066
	shield.position = Vector3(-D - 0.04, fl + 3.52, bc - 2.2)
	shield.rotation.y = -PI / 2.0
	shield.double_sided = false
	shield.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(shield)
	var iron := 0x1e1e1e
	var ix := -D - 0.06
	bar(Vector3(ix, fl + 4.08, bc - 2.48), Vector3(ix, fl + 4.08, bc - 1.92), 0.014, 0.014, iron)
	bar(Vector3(ix, fl + 4.08, bc - 2.48), Vector3(ix, fl + 4.2, bc - 2.2), 0.014, 0.014, iron)
	bar(Vector3(ix, fl + 4.08, bc - 1.92), Vector3(ix, fl + 4.2, bc - 2.2), 0.014, 0.014, iron)
	for bq: float in [bc - 2.48, bc - 1.92]:
		ball(Vector3(ix, fl + 4.08, bq), 0.03, iron, 1.0, 8, 5)
	ball(Vector3(ix, fl + 4.22, bc - 2.2), 0.035, iron, 1.0, 8, 5)
	# the flags, left to right as you face it: La Mancha's, Spain's, Europe's, hanging from upright poles
	var tex_es: Texture2D = load("res://assets/rotonda/bandera.png")
	for e: Array in [[bc - 0.75, _clm_flag()], [bc - 0.1, tex_es], [bc + 0.55, _eu_flag()]]:
		var pz: float = e[0]
		var root := Vector3(-D + 0.45, hy + 0.3, pz)
		var tip := Vector3(root.x, fl + 5.75, pz)
		bar(root, tip, 0.04, 0.04, 0xdadada)
		ball(tip + Vector3(0.0, 0.03, 0.0), 0.045, 0xd9b84a, 1.0, 8, 5)
		_flag(tip, e[1], true)

## a flag hanging from the tip of its pole, the cloth moving (rotonda.gd's shader): 1.2 by 0.8 out over the street, or
## (`hang`, an upright pole) 0.55 by 0.9 hanging down by it, its face to the street, its fly to the south
func _flag(tip: Vector3, tex: Texture2D, hang := false) -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.55, 0.9) if hang else Vector2(1.2, 0.8)
	mesh.subdivide_width = 12
	mesh.subdivide_depth = 4
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = load("res://scripts/rotonda.gd").SHADER
	sm.shader = sh
	sm.set_shader_parameter("tex", tex)
	sm.set_shader_parameter("amp", 0.04 if hang else 0.12)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var holder := Node3D.new()
	holder.position = tip + Vector3(0.0, -0.5 if hang else -0.45, 0.0)
	holder.rotation.y = -PI / 2.0 if hang else PI      # (hanging: its face out to the street; flying: out over it, -x)
	mi.position = Vector3(0.3 if hang else 0.62, 0.0, 0.0)
	holder.add_child(mi)
	add_child(holder)
	flags.append(mi)

## Europe's flag drawn at once: blue, the twelve gold stars in a ring
func _eu_flag() -> Texture2D:
	var img := Image.create_empty(96, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.2, 0.58))
	var gold := Color(1.0, 0.8, 0.0)
	for k in range(12):
		var sx := 48 + int(round(cos(k * TAU / 12.0) * 20.0))
		var sy := 32 + int(round(sin(k * TAU / 12.0) * 20.0))
		img.fill_rect(Rect2i(sx - 1, sy - 3, 3, 7), gold)
		img.fill_rect(Rect2i(sx - 3, sy - 1, 7, 3), gold)
	return ImageTexture.create_from_image(img)

## the town's crest on the school's plaque, drawn at once (not the real one): a shield with a gold rim, quartered --
## a gold castle on red, a green tree on white, white waves on blue, a red tower on gold
func _escudo() -> Texture2D:
	var img := Image.create_empty(64, 80, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for py in range(80):
		for qx in range(64):
			var rim := _en_escudo(qx, py, 0.0)
			if not rim:
				continue
			var c := Color(0.85, 0.68, 0.2)
			if _en_escudo(qx, py, 3.0):
				if qx < 32 and py < 38:
					c = Color(0.72, 0.1, 0.12)
					if (qx >= 10 and qx < 25 and py >= 20 and py < 32) or (qx >= 15 and qx < 20 and py >= 13 and py < 20) or (py >= 17 and py < 20 and qx >= 10 and qx < 25 and (qx - 10) % 5 < 3):
						c = Color(0.95, 0.76, 0.15)
				elif py < 38:
					c = Color(0.95, 0.94, 0.9)
					if Vector2(qx - 47, py - 19).length() < 8.0:
						c = Color(0.18, 0.5, 0.2)
					elif qx >= 46 and qx < 49 and py >= 26 and py < 33:
						c = Color(0.45, 0.3, 0.15)
				elif qx < 32:
					c = Color(0.15, 0.3, 0.65) if int(py / 4.0) % 2 == 0 else Color(0.95, 0.95, 0.95)
				else:
					c = Color(0.93, 0.78, 0.3)
					if qx >= 42 and qx < 52 and py >= 44 and py < 62:
						c = Color(0.72, 0.1, 0.12)
			img.set_pixel(qx, py, c)
	return ImageTexture.create_from_image(img)

## inside the shield (square top, round foot), `inset` pixels in from its rim
func _en_escudo(qx: int, py: int, inset: float) -> bool:
	var fx := float(qx) + 0.5
	var fy := float(py) + 0.5
	if fx < 2.0 + inset or fx > 62.0 - inset or fy < 2.0 + inset:
		return false
	if fy < 48.0:
		return true
	return Vector2((fx - 32.0) / (30.0 - inset), (fy - 48.0) / (30.0 - inset)).length() <= 1.0

## La Mancha's flag drawn at once: crimson by the pole with the yellow castle, white to the fly
func _clm_flag() -> Texture2D:
	var img := Image.create_empty(96, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.97, 0.97, 0.96))
	img.fill_rect(Rect2i(0, 0, 48, 64), Color(0.66, 0.06, 0.15))
	var gold := Color(0.95, 0.74, 0.12)
	img.fill_rect(Rect2i(10, 30, 28, 20), gold)              # the castle's wall...
	img.fill_rect(Rect2i(19, 18, 10, 14), gold)              # ...its keep...
	for tx: int in [10, 16, 22, 28, 34]:                     # ...the merlons
		img.fill_rect(Rect2i(tx, 26, 4, 4), gold)
	img.fill_rect(Rect2i(21, 40, 6, 10), Color(0.66, 0.06, 0.15))     # its door
	return ImageTexture.create_from_image(img)

# ---------------- the wings ----------------
## brick walls round a rectangle of the frame with windows each 3.4 m (their blinds), its doors ([face, slot]); `plain`:
## the faces with no holes (against another piece); the concrete eave; a hipped tile roof, its ridge along the longer side
## (faces: 0 north, 1 west, 2 south, 3 east)
func _wing(r: Rect2, top: float, doors: Array, plain: Array) -> float:
	var fl := _floor_at(r.get_center()) - 0.1
	var g := _low([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var y1 := fl + top
	var c: Array = [Vector2(r.end.x, r.position.y), r.position, Vector2(r.position.x, r.end.y), r.end]     # NE, NW, SW, SE
	for i in range(4):
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 4]
		var ln := face(a, b)
		var holes: Array = []
		var k := int((ln - 1.2) / 3.4) if not plain.has(i) else 0
		var x0 := (ln - k * 3.4) / 2.0 + 0.6
		for j in range(k):
			var at := x0 + j * 3.4
			var is_door := false
			for d: Array in doors:
				if int(d[0]) == i and int(d[1]) == j:
					is_door = true
			if is_door:
				holes.append([Rect2(at + 0.4, fl, 1.4, 2.3), "door"])
			else:
				holes.append([Rect2(at, fl + 0.95, 2.2, 1.3), ["blind_full", "blind", "win"][(i + j) % 3]])
		var rects: Array = []
		for h: Array in holes:
			rects.append(h[0])
		masonry(0.0, ln, g, y1, rects, [], "brick", "brick")
		for h: Array in holes:
			_hole(h[0], String(h[1]))
		box(-0.35, y1 - 0.25 + i * 0.004, -0.36, ln + 0.7, 0.25, 0.4, "eave")      # (4 cm proud of the wall, not on its face)
		home()
	var rise := minf(1.6, minf(r.size.x, r.size.y) * 0.22)
	if r.size.y >= r.size.x:
		_hip(r.position.x, r.end.x, r.position.y, r.end.y, y1, rise, 0.4, r.size.y - r.size.x)
	else:                                                   # (the ridge along x: _hip builds it along z, so turn the frame)
		var keep := _xf
		_xf = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3.ZERO)
		_hip(-r.end.y, -r.position.y, r.position.x, r.end.x, y1, rise, 0.4, r.size.x - r.size.y)
		_xf = keep
	solid(Vector3(r.get_center().x, (g + y1) / 2.0, r.get_center().y), Vector3(r.size.x, y1 - g, r.size.y))
	for q: Vector2 in c:
		feet.append(spot(q.x, q.y))
	return y1

func _ala_norte() -> void:
	_wing(NORTH_W, WING_TOP, [[3, 1]], [2])               # (its south face stands over the low end's roof)
	_wing(NORTH_LOW, WING_TOP - 0.5, [[2, 0]], [0])
	_porche()

## the open porch west of the north wing (the orthophoto: a flat roof as high as the wing's walls, its shadow along the
## same north line, from near the railing to the wing's west face): a concrete slab with a grey edge on square brick
## piers along its west and south sides, open between them; the wing's west windows look out under it
func _porche() -> void:
	home()
	var r := PORCH
	var fl := _floor_at(NORTH_W.get_center()) - 0.1         # (the wing's own floor, so its roof meets the wing's wall)
	var sy := fl + 2.7                                      # the slab's underside, under the wing's eave (fl + 3.05)
	box(r.position.x, sy, r.position.y, r.size.x - 0.004, 0.3, r.size.y, 0xc9c5bc)
	box(r.position.x - 0.03, sy + 0.3, r.position.y - 0.03, r.size.x + 0.026, 0.1, r.size.y + 0.06, 0xb9b3a7)   # its edge
	solid(Vector3(r.get_center().x - 0.002, sy + 0.2, r.get_center().y), Vector3(r.size.x - 0.004, 0.4, r.size.y))
	var piers: Array = []
	for k in range(4):                                       # along the west side, north to south
		piers.append(Vector2(r.position.x + 0.3, r.position.y + 0.3 + k * (r.size.y - 0.6) / 3.0))
	for k in range(1, 4):                                    # along the south side, west to east (the wing's wall ends it)
		piers.append(Vector2(r.position.x + 0.3 + k * (r.size.x - 1.2) / 3.5, r.end.y - 0.3))
	for q: Vector2 in piers:
		var gq := ground(q.x, q.y) - 0.1
		box(q.x - 0.175, gq, q.y - 0.175, 0.35, sy - gq - 0.004, 0.35, "brick")
		solid(Vector3(q.x, (gq + sy) / 2.0, q.y), Vector3(0.35, sy - gq, 0.35))
	for c: Vector2 in [r.position, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y)]:
		feet.append(spot(c.x, c.y))

func _ala_sur() -> void:
	_wing(SOUTH_W, WING_TOP, [[0, 2], [0, 4]], [1, 3])    # (its west face against the low piece, its east one against the annex)
	_wing(SOUTH_LOW, WING_TOP - 0.5, [], [3])

## the white annex east of the south wing: rendered walls, its windows, a door to the yard, a flat roof with a coping
func _anexo() -> void:
	var r := ANNEX
	var fl := _floor_at(r.get_center()) - 0.1
	var g := _low([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var y1 := fl + 3.6
	var c: Array = [Vector2(r.end.x, r.position.y), r.position, Vector2(r.position.x, r.end.y), r.end]
	for i in range(4):
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 4]
		var ln := face(a, b)
		var holes: Array = []
		if i == 0:                                      # the north face, to the yard: a door and two windows
			holes = [[Rect2(1.2, fl + 0.95, 2.0, 1.3), "win"], [Rect2(4.3, fl, 1.5, 2.3), "door"], [Rect2(6.9, fl + 0.95, 2.0, 1.3), "win"]]
		elif i == 1:                                    # the west face: only the bit north of the south wing, a high window
			holes = [[Rect2(0.5, fl + 1.6, 1.6, 0.8), "win"]]
		var rects: Array = []
		for h: Array in holes:
			rects.append(h[0])
		masonry(0.0, ln, g, y1, rects, [], "white", "white")
		for h: Array in holes:
			_hole(h[0], String(h[1]))
		box(-0.08, y1 + i * 0.004, -0.08, ln + 0.16, 0.18, 0.28, 0xdedcd6)
		home()
	var lid := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	if Geometry2D.is_polygon_clockwise(lid):
		lid.reverse()
	flat(lid, y1 + 0.05, 0xd9d8d2)
	solid(Vector3(r.get_center().x, (g + y1) / 2.0, r.get_center().y), Vector3(r.size.x, y1 - g, r.size.y))
	for q: Vector2 in c:
		feet.append(spot(q.x, q.y))

# ---------------- the yard ----------------
func _poly(pts: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(_w(q))
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

func _rect_poly(r: Rect2) -> PackedVector2Array:
	return _poly([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])

## what is built on (the buildings, the sports hall), on the map
func _built() -> Array:
	return [_poly(MAIN), _rect_poly(NORTH_W), _rect_poly(NORTH_LOW), _rect_poly(SOUTH_W), _rect_poly(SOUTH_LOW), _rect_poly(ANNEX), _poly(HALL)]

## the ground inside the plot: the north yard's sand, the garden's earth, concrete elsewhere (the court laid apart)
func _suelos() -> void:
	var ring := _poly(RING)
	var free: Array = _minus([ring], _built())
	var north := _rect_poly(Rect2(-30.0, -130.0, 110.0, 130.0 + SAND_Z))
	var court := _rect_poly(COURT)
	var garden := _rect_poly(GARDEN)
	for p: PackedVector2Array in _clip_all(free, north):
		sand += _lay_map(p, LIFT, "arena")
		_no_furniture(p)
	for p: PackedVector2Array in _clip_all(free, garden):
		_lay_map(p, LIFT, "tierra")
		_no_furniture(p)
	for p: PackedVector2Array in _minus(free, [north, court, garden]):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)

func _clip_all(polys: Array, by: PackedVector2Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in polys:
		out.append_array(_outer(Geometry2D.intersect_polygons(p, by)))
	return out

## the court: blue, its white lines (the touch lines, halfway, the centre circle, the areas), a goal at each end with a
## hoop on its post behind it
func _pista() -> void:
	court_m2 = _lay_map(_rect_poly(COURT), LIFT, "pista")
	_no_furniture(_rect_poly(COURT))
	var p0 := COURT.position + Vector2(0.5, 0.5)
	var p1 := COURT.end - Vector2(0.5, 0.5)
	var mx := (p0.x + p1.x) / 2.0
	var mz := (p0.y + p1.y) / 2.0
	for ln: Array in [[Vector2(p0.x, p0.y), Vector2(p0.x, p1.y)], [Vector2(p1.x, p0.y), Vector2(p1.x, p1.y)],
			[Vector2(p0.x, p0.y), Vector2(p1.x, p0.y)], [Vector2(p0.x, p1.y), Vector2(p1.x, p1.y)], [Vector2(p0.x, mz), Vector2(p1.x, mz)]]:
		_line(ln[0], ln[1])
	var circle: Array = []
	for i in range(25):
		circle.append(Vector2(mx, mz) + Vector2(cos(TAU * i / 24.0), sin(TAU * i / 24.0)) * 3.0)
	for i in range(24):
		_line(circle[i], circle[i + 1])
	for s: float in [-1.0, 1.0]:
		var gz: float = p0.y if s < 0.0 else p1.y
		var arc: Array = []
		for i in range(13):
			var t := PI * i / 12.0
			arc.append(Vector2(mx + cos(t) * 6.0, gz - s * sin(t) * 6.0))
		for i in range(12):
			_line(arc[i], arc[i + 1])
		# the goal: white posts and bar, a net of a few cords, opening to the court
		var gy := ground(mx, gz)                        # (s: -1 at the north end, out of the court is s's way)
		for zz: float in [-1.5, 1.5]:
			box(mx + zz - 0.04, gy, gz - 0.04, 0.08, 2.0, 0.08, WHITE)
			bar(Vector3(mx + zz, gy + 2.0, gz), Vector3(mx + zz, gy + 0.05, gz + s * 0.9), 0.03, 0.03, 0xd9d6cc)
		box(mx - 1.54, gy + 1.96, gz - 0.04, 3.08, 0.08, 0.08, WHITE)
		bar(Vector3(mx - 1.5, gy + 0.05, gz + s * 0.9), Vector3(mx + 1.5, gy + 0.05, gz + s * 0.9), 0.03, 0.03, 0xd9d6cc)
		for k in range(1, 6):
			bar(Vector3(mx - 1.5 + k * 0.5, gy + 2.0, gz), Vector3(mx - 1.5 + k * 0.5, gy + 0.05, gz + s * 0.9), 0.012, 0.012, 0xd9d6cc)
		solid(Vector3(mx, gy + 1.0, gz + s * 0.3), Vector3(3.2, 2.0, 0.6))
		feet.append(spot(mx, gz))
		# the hoop: a blue post 1.2 m behind the goal line, its arm back over the goal, the board and the ring
		var hz := gz + s * 1.2
		var hy := ground(mx, hz)
		box(mx - 0.08, hy, hz - 0.08, 0.16, 3.3, 0.16, 0x2a5fb0)
		bar(Vector3(mx, hy + 3.2, hz), Vector3(mx, hy + 3.2, hz - s * 1.0), 0.1, 0.1, 0x2a5fb0)
		box(mx - 0.9, hy + 2.9, hz - s * 1.0 - 0.025, 1.8, 1.05, 0.05, WHITE)
		box(mx - 0.3, hy + 3.05, hz - s * 1.0 - s * 0.03 - 0.01, 0.6, 0.45, 0.02, 0xd8243a)
		drum(Vector3(mx, hy + 3.05, hz - s * 1.3), 0.23, 0.23, 0.03, 0xe0602a, 12)
		solid(Vector3(mx, hy + 1.6, hz), Vector3(0.2, 3.2, 0.2))
		feet.append(spot(mx, hz))

## a white line on the court, 8 cm wide, laid on the court's own cells 6 mm over it
func _line(a: Vector2, b: Vector2) -> void:
	var dd := (b - a).normalized()
	var nn := Vector2(-dd.y, dd.x) * 0.04
	_lay_map(_poly([a - nn, b - nn, b + nn, a + nn]), LIFT + 0.006, "linea")

## the trees: the big ones of the yard and the north yard (the orthophoto), the cypresses and the palm of the gardens
func _arboles() -> void:
	for q: Vector2 in [Vector2(30.6, -8.5), Vector2(47.0, -9.7), Vector2(19.4, -42.1), Vector2(-5.0, -65.2), Vector2(17.8, -65.4),
			Vector2(10.2, -86.3), Vector2(-4.5, -88.5), Vector2(35.3, -95.5), Vector2(4.5, -46.0)]:
		_tree(q, 7.0, 2.6)
	for q: Vector2 in [Vector2(1.0, 42.0), Vector2(6.5, 47.5), Vector2(12.0, 41.5)]:
		_tree(q, 6.0, 2.3)
	for q: Vector2 in [Vector2(-7.5, -1.5), Vector2(-7.5, 31.0), Vector2(-6.5, 45.0), Vector2(-2.0, 50.0), Vector2(17.0, 48.5), Vector2(21.0, 44.0)]:
		_cipres(q, 8.5)
	_palmera(Vector2(-3.2, 9.6))
	for q: Vector2 in [Vector2(-1.2, 4.5), Vector2(-1.2, 20.0), Vector2(-1.2, 27.0)]:
		_maceta(q)

func _tree(at: Vector2, tall: float, crown: float) -> void:
	var o := Vector3(at.x, ground(at.x, at.y), at.y)
	drum(o - Vector3(0, 0.1, 0), 0.22, 0.15, tall * 0.55, 0x6b5a45, 7)
	ball(o + Vector3(0, tall * 0.72, 0), crown, "hoja", 0.85, 9, 5)
	ball(o + Vector3(crown * 0.55, tall * 0.64, -crown * 0.3), crown * 0.7, "hoja", 0.85, 8, 5)
	ball(o + Vector3(-crown * 0.5, tall * 0.62, crown * 0.35), crown * 0.68, "hoja", 0.85, 8, 5)
	solid(o + Vector3(0, 1.0, 0), Vector3(0.4, 2.2, 0.4))
	feet.append(spot(at.x, at.y))
	trees += 1

func _cipres(at: Vector2, tall: float) -> void:
	var o := Vector3(at.x, ground(at.x, at.y), at.y)
	drum(o - Vector3(0, 0.1, 0), 0.15, 0.12, 0.8, 0x5a4632, 7)
	drum(o + Vector3(0, 0.5, 0), 0.75, 0.95, tall * 0.35, "cipres", 10)
	drum(o + Vector3(0, 0.5 + tall * 0.35, 0), 0.95, 0.75, tall * 0.3, "cipres", 10)
	drum(o + Vector3(0, 0.5 + tall * 0.65, 0), 0.75, 0.08, tall * 0.35, "cipres", 10)
	solid(o + Vector3(0, 1.2, 0), Vector3(1.2, 2.4, 1.2))
	feet.append(spot(at.x, at.y))
	trees += 1

func _palmera(at: Vector2) -> void:
	var gy := ground(at.x, at.y)
	drum(Vector3(at.x, gy - 0.1, at.y), 0.24, 0.17, 4.5, 0x7a6248, 8)             # (a tall slim trunk, the fronds well over the way in)
	ball(Vector3(at.x, gy + 4.4, at.y), 0.28, 0x6a5a3a, 1.0, 8, 5)
	for k in range(11):
		var ang := k * TAU / 11.0 + 0.2 * (k % 2)
		var tip := Vector3(at.x + cos(ang) * 2.1, gy + 3.55 + 0.25 * (k % 2), at.y + sin(ang) * 2.1)
		bar(Vector3(at.x, gy + 4.45, at.y), tip, 0.36, 0.05, "palma")
	solid(Vector3(at.x, gy + 2.2, at.y), Vector3(0.45, 4.4, 0.45))
	feet.append(spot(at.x, at.y))
	trees += 1

## a big clay pot with a shrub, against the front
func _maceta(at: Vector2) -> void:
	var gy := ground(at.x, at.y)
	drum(Vector3(at.x, gy - 0.05, at.y), 0.28, 0.4, 0.6, 0xb0704a, 10)
	ball(Vector3(at.x, gy + 0.85, at.y), 0.45, "arbusto", 0.8, 8, 5)
	solid(Vector3(at.x, gy + 0.35, at.y), Vector3(0.7, 0.7, 0.7))
	feet.append(spot(at.x, at.y))

## benches of concrete and wood round the yard: under the big trees, along the main block's east face
func _bancos() -> void:
	for e: Array in [[Vector2(24.0, 6.0), 0.0], [Vector2(24.0, 14.0), 0.0], [Vector2(24.0, 22.0), 0.0], [Vector2(33.0, -12.5), PI / 2.0], [Vector2(15.0, -40.0), PI / 2.0], [Vector2(13.5, -62.0), PI / 2.0]]:
		var at: Vector2 = e[0]
		var keep := _xf
		_xf = Transform3D(Basis(Vector3.UP, float(e[1])), Vector3(at.x, ground(at.x, at.y), at.y))
		for z: float in [-0.75, 0.75]:
			box(-0.2, 0.0, z - 0.12, 0.4, 0.42, 0.24, 0xbdb8ae)
		box(-0.24, 0.42, -1.0, 0.48, 0.06, 2.0, "wood")
		_xf = keep
		solid(Vector3(at.x, ground(at.x, at.y) + 0.23, at.y), Vector3(0.5, 0.46, 2.0), float(e[1]))
		feet.append(spot(at.x, at.y))
		benches += 1

# ---------------- the fences ----------------
## the railing round the streets' sides, with its gates; the leg of each run on the map
func _rejas() -> void:
	var r: Array = []
	for q: Vector2 in RING:
		r.append(_w(q))
	# the Calle de Santa Ana: RING[0] → RING[4], its gate for vans shut
	_reja_run([r[0], r[1], r[2], r[3], r[4]])
	# the little south street: RING[18] → RING[19]
	_reja_run([r[18], r[19]])
	# the Ruiseñor, south to north: RING[19] → RING[20] (the gate before the way in, open; the vans' gate, shut), round the hut,
	# RING[24] → RING[0]
	_reja_run([r[19], r[20], r[21], r[22], r[23], r[24], r[0]])
	_gate_open()
	_gate_shut(_w(Vector2(_x_on_rui(float(CAR_GATE[0])), float(CAR_GATE[0]))), _w(Vector2(_x_on_rui(float(CAR_GATE[1])), float(CAR_GATE[1]))))
	_gate_shut(_w(_on_north(float(NORTH_GATE[0]))), _w(_on_north(float(NORTH_GATE[1]))))

## the Ruiseñor's railing line at z (frame), between RING[19] and RING[20] or RING[20] and RING[21]
func _x_on_rui(z: float) -> float:
	var a: Vector2 = RING[19]
	var b: Vector2 = RING[20]
	if z < b.y:
		a = RING[20]
		b = RING[21]
	return lerpf(a.x, b.x, (z - a.y) / (b.y - a.y))

func _on_north(x: float) -> Vector2:
	for i in range(4):
		var a: Vector2 = RING[i]
		var b: Vector2 = RING[i + 1]
		if x >= a.x and x <= b.x:
			return a.lerp(b, (x - a.x) / (b.x - a.x))
	return RING[0]

## a run of railing through map points: its legs cut where the gates go (the open one on the Ruiseñor, the two shut ones
## stand in the railing's line and are drawn apart)
func _reja_run(pts: Array) -> void:
	var gaps: Array = [[_w(Vector2(_x_on_rui(float(GATE[1])), float(GATE[1]))), _w(Vector2(_x_on_rui(float(GATE[0])), float(GATE[0])))],
		[_w(Vector2(_x_on_rui(float(CAR_GATE[1])), float(CAR_GATE[1]))), _w(Vector2(_x_on_rui(float(CAR_GATE[0])), float(CAR_GATE[0])))],
		[_w(_on_north(float(NORTH_GATE[0]))), _w(_on_north(float(NORTH_GATE[1])))]]
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var segs: Array = [[a, b]]
		for gp: Array in gaps:
			var kept: Array = []
			for sg: Array in segs:
				kept.append_array(_minus_gap(sg[0], sg[1], gp[0], gp[1]))
			segs = kept
		for sg: Array in segs:
			_reja(sg[0], sg[1])

## a leg a→b less the gap g0–g1 when the gap lies on it (within 0.3 m of its line)
func _minus_gap(a: Vector2, b: Vector2, g0: Vector2, g1: Vector2) -> Array:
	var ln := a.distance_to(b)
	if ln < 0.05:
		return []
	var d := (b - a) / ln
	var nrm := Vector2(-d.y, d.x)
	if absf((g0 - a).dot(nrm)) > 0.3 or absf((g1 - a).dot(nrm)) > 0.3:
		return [[a, b]]
	var t0 := minf((g0 - a).dot(d), (g1 - a).dot(d)) - 0.3
	var t1 := maxf((g0 - a).dot(d), (g1 - a).dot(d)) + 0.3
	if t1 <= 0.0 or t0 >= ln:
		return [[a, b]]
	var out: Array = []
	if t0 > 0.05:
		out.append([a, a + d * t0])
	if t1 < ln - 0.05:
		out.append([a + d * t1, b])
	return out

## the railing from a to b on the map: a low white wall whose top follows the ground, a coping, the dark flat bars over it
## with two rails, a post each 2.5 m. Solid.
func _reja(a: Vector2, b: Vector2) -> void:
	var ln := a.distance_to(b)
	if ln < 0.1:
		return
	var n := maxi(1, int(ceil(ln / 2.5)))
	var d := (b - a) / ln
	for j in range(n):
		var p0 := a + d * (ln * j / n)
		var p1 := a + d * (ln * (j + 1) / n)
		var f0 := _to_frame(p0)
		var f1 := _to_frame(p1)
		var y0 := MapData.height(p0) - level
		var y1 := MapData.height(p1) - level
		var run := f0.distance_to(f1)
		face(f0, f1, 0.0)
		var yb := minf(y0, y1) - 0.3
		var t0 := y0 + R_LOW
		var t1 := y1 + R_LOW
		quad(Vector3(0.0, yb, 0.1), Vector3(run, yb, 0.1), Vector3(run, t1, 0.1), Vector3(0.0, t0, 0.1), WHITE, Vector3(0, 0, 1))
		quad(Vector3(run, yb, -0.1), Vector3(0.0, yb, -0.1), Vector3(0.0, t0, -0.1), Vector3(run, t1, -0.1), WHITE, Vector3(0, 0, -1))
		quad(Vector3(0.0, t0 + 0.04, -0.12), Vector3(run, t1 + 0.04, -0.12), Vector3(run, t1 + 0.04, 0.12), Vector3(0.0, t0 + 0.04, 0.12), 0xdedcd6, Vector3.UP)
		quad(Vector3(0.0, t0 - 0.01, 0.12), Vector3(run, t1 - 0.01, 0.12), Vector3(run, t1 + 0.04, 0.12), Vector3(0.0, t0 + 0.04, 0.12), 0xdedcd6, Vector3(0, 0, 1))
		quad(Vector3(run, t1 - 0.01, -0.12), Vector3(0.0, t0 - 0.01, -0.12), Vector3(0.0, t0 + 0.04, -0.12), Vector3(run, t1 + 0.04, -0.12), 0xdedcd6, Vector3(0, 0, -1))
		for h: float in [0.3, R_TALL - 0.2]:
			bar(Vector3(0.0, t0 + h, 0.0), Vector3(run, t1 + h, 0.0), 0.05, 0.02, BARS)
		var nb := int(run / 0.15)
		for k in range(1, nb):
			var x := run * k / nb
			var yy := lerpf(t0, t1, x / run)
			box(x - 0.025, yy + 0.04, -0.008, 0.05, R_TALL, 0.016, BARS)
		box(-0.04, t0 + 0.04, -0.04, 0.08, R_TALL + 0.04, 0.08, BARS)              # the post at its start
		home()
		solid(Vector3((f0.x + f1.x) / 2.0, (yb + maxf(t0, t1) + R_TALL) / 2.0, (f0.y + f1.y) / 2.0), Vector3(run, maxf(t0, t1) + R_TALL - yb, 0.24), -atan2(f1.y - f0.y, f1.x - f0.x))
		rail_m += run
	feet.append(a)
	feet.append(b)

## the gate before the way in: two white pillars, the two leaves open in against the railing
func _gate_open() -> void:
	var ps := _w(Vector2(_x_on_rui(float(GATE[1])), float(GATE[1])))
	var pn := _w(Vector2(_x_on_rui(float(GATE[0])), float(GATE[0])))
	var fs := _to_frame(ps)
	var fn := _to_frame(pn)
	var ln := face(fn, fs)                      # (seen from the street: x from the north pillar to the south one, +z out)
	var ys := MapData.height(ps) - level
	var yn := MapData.height(pn) - level
	for e: Array in [[-0.25, yn], [ln + 0.25, ys]]:
		var px: float = e[0]
		var py: float = e[1]
		box(px - 0.25, py - 0.3, -0.25, 0.5, R_LOW + R_TALL + 0.65, 0.5, WHITE)
		box(px - 0.28, py + R_LOW + R_TALL + 0.35, -0.28, 0.56, 0.06, 0.56, 0xdedcd6)
	for e: Array in [[0.05, yn, 1.0], [ln - 0.05, ys, -1.0]]:          # the leaves, swung in (to -z of this face: into the plot)
		var lx: float = e[0]
		var ly: float = e[1] + 0.05
		var lw := ln / 2.0 - 0.1
		for h: float in [0.1, 1.0, 1.85]:
			box(lx - 0.02, ly + h, -lw, 0.04, 0.05, lw, BARS)
		var nb := int(lw / 0.15)
		for k in range(nb + 1):
			box(lx - 0.008, ly + 0.08, -lw + k * lw / nb - 0.025, 0.016, 1.85, 0.05, BARS)
	home()
	for q: Vector2 in [ps, pn]:
		var f := _to_frame(q)
		solid(Vector3(f.x, MapData.height(q) - level + 1.0, f.y), Vector3(0.5, 2.6, 0.5))
		feet.append(q)
	gate_spot = (ps + pn) / 2.0

## a shut gate in the railing's line from p to q: white pillars, a frame of bars as tall as the railing's top
func _gate_shut(p: Vector2, q: Vector2) -> void:
	var fp := _to_frame(p)
	var fq := _to_frame(q)
	var ln := face(fp, fq)
	var yp := MapData.height(p) - level
	var yq := MapData.height(q) - level
	for e: Array in [[-0.25, yp], [ln + 0.25, yq]]:
		box(float(e[0]) - 0.25, float(e[1]) - 0.3, -0.25, 0.5, R_LOW + R_TALL + 0.65, 0.5, WHITE)
	var gy := minf(yp, yq) + 0.05
	for h: float in [0.1, 1.0, R_LOW + R_TALL - 0.1]:
		box(0.0, gy + h, -0.02, ln, 0.06, 0.04, BARS)
	var nb := int(ln / 0.15)
	for k in range(1, nb):
		box(ln * k / nb - 0.025, gy + 0.08, -0.008, 0.05, R_LOW + R_TALL - 0.1, 0.016, BARS)
	home()
	solid(Vector3((fp.x + fq.x) / 2.0, gy + 1.1, (fp.y + fq.y) / 2.0), Vector3(ln + 1.0, 2.6, 0.3), -atan2(fq.y - fp.y, fq.x - fp.x))
	feet.append(p)
	feet.append(q)

## the brick walls to the neighbours: north-east of the north yard (to the sports hall), east of the yard (both sides of
## the bar's back wall), to the white annex
func _tapias() -> void:
	for leg: Array in [[RING[4], RING[5]], [RING[8], RING[9]], [RING[12], Vector2(58.0, ANNEX.position.y)]]:
		_tapia(leg[0], leg[1], 2.2)

func _tapia(a: Vector2, b: Vector2, h: float) -> void:
	var wa := _w(a)
	var wb := _w(b)
	var ln := wa.distance_to(wb)
	var n := maxi(1, int(ceil(ln / 3.0)))
	for j in range(n):
		var p0 := wa.lerp(wb, float(j) / n)
		var p1 := wa.lerp(wb, float(j + 1) / n)
		var f0 := _to_frame(p0)
		var f1 := _to_frame(p1)
		var y0 := MapData.height(p0) - level
		var y1 := MapData.height(p1) - level
		var run := face(f0, f1, 0.0)
		var yb := minf(y0, y1) - 0.3
		quad(Vector3(0.0, yb, 0.12), Vector3(run, yb, 0.12), Vector3(run, y1 + h, 0.12), Vector3(0.0, y0 + h, 0.12), "brick", Vector3(0, 0, 1))
		quad(Vector3(run, yb, -0.12), Vector3(0.0, yb, -0.12), Vector3(0.0, y0 + h, -0.12), Vector3(run, y1 + h, -0.12), "brick", Vector3(0, 0, -1))
		quad(Vector3(0.0, y0 + h + 0.05, -0.15), Vector3(run, y1 + h + 0.05, -0.15), Vector3(run, y1 + h + 0.05, 0.15), Vector3(0.0, y0 + h + 0.05, 0.15), 0xc9c4b8, Vector3.UP)
		quad(Vector3(0.0, y0 + h - 0.01, 0.15), Vector3(run, y1 + h - 0.01, 0.15), Vector3(run, y1 + h + 0.05, 0.15), Vector3(0.0, y0 + h + 0.05, 0.15), 0xc9c4b8, Vector3(0, 0, 1))
		quad(Vector3(run, y1 + h - 0.01, -0.15), Vector3(0.0, y0 + h - 0.01, -0.15), Vector3(0.0, y0 + h + 0.05, -0.15), Vector3(run, y1 + h + 0.05, -0.15), 0xc9c4b8, Vector3(0, 0, -1))
		home()
		solid(Vector3((f0.x + f1.x) / 2.0, (yb + maxf(y0, y1) + h) / 2.0, (f0.y + f1.y) / 2.0), Vector3(run, maxf(y0, y1) + h - yb, 0.24), -atan2(f1.y - f0.y, f1.x - f0.x))
		wall_m += run
	feet.append(wa)
	feet.append(wb)
