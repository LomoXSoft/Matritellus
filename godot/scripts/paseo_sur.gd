extends "res://scripts/parcela.gd"
## The far end of the Paseo del Cristo, from the sports ground of Oasis out to the fields (the user, 23 Dec 2026:
## «Date una vuelta por el pueblo y compara con el juego con street view, buscamos zonas que no se parezcan en nada al
## pueblo y mejorarlas»). It was a bare field with weeds, white pavements and blank grey sheds. From Street View
## (November 2024) and the IGN's aerial photo:
##   west: the low ochre house with its garage, the white two-storey one, the two gabled blue and grey warehouses, then
##         a long low wall with a wire fence behind a thick row of trees, and the empty lot;
##   east: the little store, the peeling wall of the yard with its two gates, and the long low warehouse;
##   both sides: earth where the game had slabs, wooden poles with their wires, trees out to the fields.
## No company's name: only the trade («HIERROS Y FERRALLA»).
##
## Three nodes (LADOS), so that the dry plants keep off each one's own ground and not off everything between them.
## Frame: x along the avenue from ORIGIN, southwards; +z to the WEST of its middle. y is the world's own height.

const ORIGIN := Vector2(403.0, 763.0)
const ALONG := Vector2(-0.36491, 0.93104)
const LADOS := ["oeste", "este", "campo"]
const EDGE := 3.8                     # the asphalt ends at 3.75
const FRONT := 11.42                  # the west fronts: 0.3 m out of the automatic ones (11.6 to 12.0)
const LIFT := 0.022                   # the laid ground, over the street's own pavement sheet

## The automatic sheds of the east side that this replaces (map.json's walls and flat roofs, as they are baked). The
## block's collision stays as it was; world.gd only leaves them unpainted.
const HIDDEN := {
	Vector4(345.26, 950.09, 349.05, 940.45): true, Vector4(349.05, 940.45, 360.77, 945.01): true,
	Vector4(360.77, 945.01, 356.72, 954.59): true, Vector4(360.99, 944.49, 349.52, 940.12): true,
	Vector4(349.52, 940.12, 354.11, 928.27): true, Vector4(365.92, 932.78, 360.99, 944.49): true,
	Vector4(365.97, 932.66, 354.61, 928.18): true, Vector4(354.61, 928.18, 360.63, 913.09): true,
	Vector4(360.63, 913.09, 372.01, 917.62): true, Vector4(372.01, 917.62, 365.97, 932.66): true,
	Vector4(342.57, 957.05, 342.89, 955.97): true, Vector4(342.89, 955.97, 340.9, 955.39): true,
	Vector4(340.9, 955.39, 343.63, 949.45): true, Vector4(356.72, 954.59, 354.28, 960.39): true,
	Vector4(354.28, 960.39, 342.57, 957.05): true, Vector4(395.48, 854.66, 382.13, 849.89): true,
	Vector4(382.13, 849.89, 385.19, 841.73): true, Vector4(385.19, 841.73, 398.23, 846.59): true,
	Vector4(398.23, 846.59, 395.48, 854.66): true,
}
const HIDDEN_ROOFS := {
	Vector2(345.26, 950.09): true, Vector2(360.99, 944.49): true, Vector2(365.97, 932.66): true,
	Vector2(342.57, 957.05): true, Vector2(395.48, 854.66): true,
}
static func hides(ends: Vector4) -> bool:
	return HIDDEN.has(ends) and MapData.town == ""
static func hides_roof(r: Array) -> bool:
	return MapData.town == "" and HIDDEN_ROOFS.has(Vector2(r[2], r[3]))

const BLUE := 0x2b5196
const BLUE_RIB := 0x22427c
const SHEET := 0xc9c5b8               # the warehouses' pale sheet
const OCHRE := 0xc08c42
const BROWN := 0x4a3026
const LIME := 0xe9e4d8
const PEEL := 0xb08a6e
const GREY := 0x8b8a86
const RUST := 0x7c4a30
const BLACK := 0x24262a
const WOOD := 0x7a6248
const ROOF := 0x9da0a0
const PANEL := 0xbdb6a6

var lado := ""
var trees_put: Array = []             # [x, z, kind, size, turn]
var masts: Array = []
var poles: Array = []

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in LADOS:
		var place = load("res://scripts/paseo_sur.gd").new()
		place.build(world, which)
		out.append(place)
	return out

func build(world, which: String) -> void:
	W = world
	lado = which
	name = "PaseoSur_" + which
	what = "the end of the Paseo del Cristo, " + which
	W.add_child(self)
	_frame(ORIGIN, ALONG.normalized(), 0.0)
	_mats["tierra_paseo"] = W._tmat(0xa58a68, "tierra", 3.1)
	_mats["tierra_clara"] = W._tmat(0xcdbb9b, "tierra", 4.4)
	_mats["hormigon_viejo"] = W._tmat(0xbdb5a4, "asphalt", 3.4)
	# the laid ground first, on its own, so that the feet know it (MapData.slabs)
	match lado:
		"oeste": _suelo_oeste()
		"este": _suelo_este()
		_: _suelo_campo()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	match lado:
		"oeste": _oeste()
		"este": _este()
		_: _campo()
	home()
	_commit()
	W.add_trees(trees_put)

# ---------------- helpers ----------------
func _g(s: float, z: float) -> float:
	return ground(s, z)

## the lowest and the highest ground along a line of the frame
func _span(a: Vector2, b: Vector2) -> Vector2:
	var lo := INF
	var hi := -INF
	for i in 9:
		var q := a.lerp(b, i / 8.0)
		var h := _g(q.x, q.y)
		lo = minf(lo, h)
		hi = maxf(hi, h)
	return Vector2(lo, hi)

func _rect(s0: float, s1: float, z0: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([spot(s0, z0), spot(s1, z0), spot(s1, z1), spot(s0, z1)])

func _floor(s0: float, s1: float, z0: float, z1: float, key, lift := LIFT) -> void:
	paved += _lay_map(_rect(s0, s1, z0, z1), lift, key)

## the frame of a west front (seen from the avenue: x runs north from s1), and of an east one (x runs south from s0)
func _west(s1: float, z := FRONT) -> void:
	face(Vector2(s1, z), Vector2(s1 - 1.0, z))
func _east(s0: float, z: float) -> void:
	face(Vector2(s0, -z), Vector2(s0 + 1.0, -z))

## a stretch of wall on the ground, solid, following it in steps: `tall` over the highest ground of each step
func _tapia(a: Vector2, b: Vector2, tall: float, thick: float, key, cope = null, step := 8.0) -> void:
	var ln := a.distance_to(b)
	var n := maxi(1, roundi(ln / step))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var run := face(p, q)
		box(0.0, y.x - 0.4, -thick / 2.0, run, y.y + tall - y.x + 0.4, thick, key)
		if cope != null:
			box(0.0, y.y + tall, -thick / 2.0 - 0.03, run, 0.06, thick + 0.06, cope)
		solid(_xf * Vector3(run / 2.0, (y.x + y.y + tall) / 2.0, 0.0), Vector3(run, y.y + tall - y.x + 0.8, thick), _xf.basis.get_euler().y)
	home()
	feet.append(spot(a.x, a.y))
	feet.append(spot(b.x, b.y))

func _tree(s: float, z: float, size: float, kind := 0) -> void:
	var p := spot(s, z)
	trees_put.append([p.x, p.y, kind, size, fposmod(s * 2.17 + z, TAU)])

## a window of the plain sort on a painted front (the front is a skin: the glass lies on it, the frame round it)
func _ventana(x: float, y: float, w: float, h: float, frame_key, bars := 0, sill = null) -> void:
	box(x, y, 0.0, w, h, 0.02, 0x232c34)
	box(x - 0.07, y - 0.07, 0.0, 0.07, h + 0.14, 0.05, frame_key)
	box(x + w, y - 0.07, 0.0, 0.07, h + 0.14, 0.05, frame_key)
	box(x, y + h, 0.0, w, 0.07, 0.05, frame_key)
	box(x, y - 0.07, 0.0, w, 0.07, 0.05, frame_key)
	box(x + w / 2.0 - 0.025, y, 0.02, 0.05, h, 0.02, frame_key)
	if sill != null:
		box(x - 0.12, y - 0.14, 0.0, w + 0.24, 0.07, 0.13, sill)
	for i in bars:
		box(x + w * (i + 0.5) / bars - 0.01, y - 0.04, 0.07, 0.02, h + 0.08, 0.02, IRON)
	if bars > 0:
		for v: float in [0.1, 0.9]:
			box(x - 0.03, y + h * v, 0.05, w + 0.06, 0.03, 0.02, IRON)

## a door of vertical sheet: `n` ribs, in a frame
func _porton(x: float, y: float, w: float, h: float, key, rib, n: int, leaves := 2, out := 0.05) -> void:
	box(x, y, -0.012, w, h, out + 0.012, key)
	for i in n:
		box(x + w * (i + 0.5) / n - 0.02, y + 0.03, out, 0.04, h - 0.06, 0.025, rib)
	for i in range(1, leaves):
		box(x + w * i / leaves - 0.012, y, out - 0.012, 0.024, h, 0.057, BLACK)

## a gable of sheet on a front: from `base` up to the eave, and to the ridge in the middle; vertical ribs
func _hastial(x0: float, x1: float, base: float, eave: float, ridge_y: float, key, rib, gap: float) -> void:
	var mid := (x0 + x1) / 2.0
	slab(PackedVector2Array([Vector2(x0, base), Vector2(x1, base), Vector2(x1, eave), Vector2(mid, ridge_y), Vector2(x0, eave)]), 0.0, 0.3, key)
	var n := roundi((x1 - x0) / gap)
	for i in n:
		var x := x0 + (x1 - x0) * (i + 0.5) / n
		var top := lerpf(eave, ridge_y, 1.0 - absf(x - mid) / (mid - x0))
		box(x - 0.045, base, 0.0, 0.09, top - base - 0.06, 0.03, rib)
	for s: float in [-1.0, 1.0]:                 # the trim up the two slopes
		bar(Vector3(mid - s * (mid - x0), eave - 0.02, 0.02), Vector3(mid, ridge_y - 0.02, 0.02), 0.12, 0.17, rib)

## a tuft of dry grass or of weeds: three blades seen from both sides
func _mata(s: float, z: float, h: float, hex: int, rng: RandomNumberGenerator) -> void:
	var y := _g(s, z) + 0.01
	pieces += 1
	for i in 4:
		var t := rng.randf() * TAU
		var d := Vector3(cos(t), 0.0, sin(t))
		var w := Vector3(-d.z, 0.0, d.x) * h * 0.16
		var o := Vector3(s, y, z) + d * h * 0.1
		var tip := o + d * h * 0.55 + Vector3.UP * h * rng.randf_range(0.75, 1.1)
		tri(o - w, o + w, tip, hex, (d + Vector3.UP * 0.4).normalized())
		tri(o - w, o + w, tip, hex, (-d + Vector3.UP * 0.4).normalized())

func _matas(s0: float, s1: float, z0: float, z1: float, every: float, sown: int) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = sown
	var s := s0
	while s < s1:
		_mata(s, rng.randf_range(z0, z1), rng.randf_range(0.18, 0.46), [0xa8985a, 0x8b8f4c, 0x6f7f40, 0xb59a58][rng.randi() % 4], rng)
		s += every * rng.randf_range(0.5, 1.5)

## a wooden pole with its insulators; the wires go on to the next one (_cables)
func _poste(s: float, z: float) -> void:
	home()
	var y := _g(s, z)
	drum(Vector3(s, y - 0.3, z), 0.14, 0.1, 7.6, WOOD, 7)
	box(s - 0.05, y + 6.85, z - 0.42, 0.1, 0.09, 0.84, WOOD)
	for d: float in [-0.36, 0.36]:
		drum(Vector3(s, y + 6.94, z + d), 0.04, 0.03, 0.12, 0xd8d8d0, 6)
	solid(Vector3(s, y + 3.6, z), Vector3(0.26, 7.6, 0.26))
	poles.append(Vector3(s, y + 7.05, z))
	feet.append(spot(s, z))

func _cables() -> void:
	home()
	for i in range(1, poles.size()):
		for d: float in [-0.36, 0.36]:
			var a: Vector3 = poles[i - 1] + Vector3(0, 0, d)
			var b: Vector3 = poles[i] + Vector3(0, 0, d)
			var prev := a
			for k in range(1, 9):
				var t := k / 8.0
				var next := a.lerp(b, t) - Vector3.UP * 3.4 * t * (1.0 - t)
				bar(prev, next, 0.03, 0.03, BLACK)
				prev = next

## a street lamp with one arm towards the road, on a mast that can be knocked down like the town's
func _farola(s: float, z: float) -> void:
	_commit()                          # (what is built so far is the place's own, not the mast's)
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = Vector3(s, _g(s, z), z)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 7.4
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 3.7
	mast.add_child(shaft)
	home()
	var to := -signf(z)
	drum(Vector3.ZERO, 0.17, 0.13, 0.5, 0x9a9d9e, 8)
	drum(Vector3.UP * 0.48, 0.09, 0.055, 6.9, 0x9a9d9e, 8)
	bar(Vector3(0, 7.3, 0), Vector3(0, 7.62, to * 1.5), 0.06, 0.06, 0x9a9d9e)
	cbox(Vector3(0, 7.66, to * 1.75), Vector3(0.24, 0.12, 0.62), 0x70757a)
	var pane := Parts.part("box", 0xfff2ca, Vector3(0, 7.585, to * 1.75), Vector3(0.18, 0.035, 0.5))
	mast.add_child(pane)
	_commit_merged(mast)
	# the light is the lamp's head, out on its arm (the user, 24 Dec 2026: «La luz de las farolas no viene de las bombillas»)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.28})
	masts.append(mast)
	feet.append(spot(s, z))

# ---------------- west ----------------
const LOT_WALL := 11.2               # the low wall of the empty lot
const LOT_END := 226.0

func _suelo_oeste() -> void:
	# old concrete from the asphalt to the fronts, as far as the warehouses go; then earth under the trees
	_floor(54.0, 130.4, EDGE, FRONT + 0.1, "hormigon_viejo")
	_floor(130.4, LOT_END + 2.0, EDGE, LOT_WALL, "tierra_paseo")
	_floor(130.4, LOT_END, LOT_WALL, 72.0, "tierra_clara", -0.06)
	# the slab of something pulled down, at the far end of the lot
	_floor(196.0, 224.0, 20.0, 70.0, "hormigon_viejo", -0.035)
	_no_furniture(_rect(54.0, LOT_END + 2.0, EDGE, FRONT))

func _oeste() -> void:
	_casa_baja()
	_casa_alta()
	_naves()
	_solar()
	for s: float in [62.0, 107.0, 153.4, 202.0]:
		_farola(s, 5.75)
	var p := spot(57.6, 6.6)
	W.extra_props.append(["container", p, atan2(ALONG.y, -ALONG.x), 0])
	_matas(54.5, 87.0, FRONT - 0.35, FRONT - 0.12, 1.3, 311)
	_matas(131.0, LOT_END, EDGE + 0.5, LOT_WALL - 0.4, 0.42, 312)
	_matas(131.0, LOT_END, LOT_WALL - 0.5, LOT_WALL - 0.2, 0.7, 313)
	_matas(134.0, LOT_END, LOT_WALL + 1.0, 60.0, 0.8, 314)

## the low ochre house (its automatic front is 20 m long, 55.0 to 75.3) and the garage at its end, up to the next house
func _casa_baja() -> void:
	var y := _span(Vector2(55.0, FRONT), Vector2(77.4, FRONT))
	var eave := -15.24
	_west(77.45)
	var ln := 77.45 - 54.8
	box(0.0, y.x - 0.5, -0.32, ln, eave - y.x + 0.5, 0.32, OCHRE)
	box(6.95, y.x - 0.5, 0.0, ln - 6.95, y.y + 0.34 - y.x + 0.5, 0.04, 0xa0743a)               # a darker foot
	solid(_xf * Vector3(1.05, (y.x + eave) / 2.0, -0.4), Vector3(2.1, eave - y.x + 0.6, 0.8), _xf.basis.get_euler().y)
	# the garage's front, of stone round the wicket, and its tiled lip
	box(0.15, y.x - 0.5, 0.0, 6.7, y.y + 2.75 - y.x + 0.5, 0.16, 0xc9b491)
	_xf = _xf.translated_local(Vector3(0, 0, 0.16))
	_porton(0.6, y.x, 3.3, y.y + 2.4 - y.x, BROWN, 0x3a251d, 11, 1)
	box(4.75, y.x, 0.0, 0.95, y.y + 1.75 - y.x, 0.05, BROWN)
	slab(arched_pts(5.225, y.y + 1.75, 0.475), 0.05, 0.05, BROWN)
	box(5.5, y.y + 1.0, 0.05, 0.05, 0.14, 0.05, 0xc7a24a)
	box(4.1, y.y + 1.3, 0.0, 0.34, 0.24, 0.08, BLACK)                                            # the letter box
	_xf = _xf.translated_local(Vector3(0, 0, -0.16))
	roof([Vector3(-0.0, y.y + 3.3, 0.0), Vector3(7.1, y.y + 3.3, 0.0), Vector3(7.1, y.y + 2.78, 0.72), Vector3(-0.0, y.y + 2.78, 0.72)])
	box(0.0, y.y + 2.68, -0.012, 7.1, 0.08, 0.692, BROWN)
	# the three small windows with their brown frames, high up
	for s: float in [67.7, 63.9, 59.1]:
		_ventana(77.45 - s - 0.5, y.y + 1.35, 1.0, 1.05, BROWN, 0, 0xa0743a)
	# its tiled edge and the white chimney
	for i in roundi(ln / 0.21):
		box(i * 0.21 + 0.02, eave - 0.07, -0.1, 0.15, 0.1, 0.42, 0xb0633f if i % 3 else 0xc27a50)
	box(ln - 2.4, eave - 0.1, -3.2, 0.62, 3.1, 0.62, LIME)
	box(ln - 2.47, eave + 3.0, -3.27, 0.76, 0.12, 0.76, 0xb0633f)
	# its north side, and the cypress of its yard
	face(Vector2(54.98, FRONT), Vector2(54.98, 16.6))
	box(0.0, y.x - 0.5, -0.1, 16.6 - FRONT, eave - y.x + 0.44, 0.16, OCHRE)
	home()
	_tree(63.5, 25.5, 1.25, 2)

static func arched_pts(cx: float, y: float, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 13:
		var t := PI * i / 12.0
		pts.append(Vector2(cx + cos(t) * r, y + sin(t) * r))
	return pts

## the white house of two storeys: its front, and the ochre side that shows over the low one
func _casa_alta() -> void:
	var y := _span(Vector2(77.5, FRONT), Vector2(88.0, FRONT))
	var top := -12.2
	_west(87.98)
	var ln := 87.98 - 77.45
	box(0.0, y.x - 0.5, -0.3, ln, top - y.x + 0.5, 0.3, "white")
	box(0.0, y.x - 0.5, 0.0, ln, y.y + 0.75 - y.x + 0.5, 0.06, 0xa39c8f)
	for q: Array in [[1.5, 1.3, 2.3, 1.45], [6.4, 1.3, 2.3, 1.45], [1.5, 4.55, 2.3, 1.35], [6.4, 4.55, 2.3, 1.35]]:
		_ventana(q[0], y.y + q[1], q[2], q[3], 0x3b3f44, 9 if q[1] < 2.0 else 0, 0xd8d3c8)
	box(0.0, y.y + 3.7, 0.0, ln, 0.12, 0.05, 0xd8d3c8)
	box(-0.05, top - 0.12, 0.0, ln + 0.1, 0.16, 0.36, 0x8a5a3c)
	face(Vector2(77.42, FRONT + 0.03), Vector2(77.42, 30.93))
	box(0.0, y.x - 0.5, -0.12, 30.9 - FRONT, top - y.x + 0.42, 0.14, OCHRE)
	home()

const NAVES := [[88.0, 108.7], [108.7, 129.55]]
const EAVE := -12.1
const RIDGE := -9.75

## the two warehouses: blue doors all along, the pale gable of sheet over them
func _naves() -> void:
	var blue := 4.75
	for i in 2:
		var s0: float = NAVES[i][0]
		var s1: float = NAVES[i][1]
		var ln := s1 - s0
		var y := _span(Vector2(s0, FRONT), Vector2(s1, FRONT))
		_west(s1)
		box(0.0, y.x - 0.5, -0.3, ln, y.y + 0.12 - y.x + 0.5, 0.33, 0x9b968b)
		box(0.0, y.y + 0.12, -0.3, ln, blue - 0.12, 0.3, BLUE)
		var n := roundi(ln / 0.34)
		for k in n:
			box((k + 0.5) * ln / n - 0.05, y.y + 0.12, 0.0, 0.1, blue - 0.12, 0.035, BLUE_RIB)
		box(0.0, y.y + blue, -0.3, ln, 0.16, 0.42, 0x7d8286)                                       # the doors' rail
		for x: float in [ln * 0.25, ln * 0.5, ln * 0.75]:
			box(x - 0.03, y.y + 0.12, -0.015, 0.06, blue - 0.12, 0.075, BLACK)
		_xf = _xf.translated_local(Vector3(0, 0, -0.12))
		_hastial(0.0, ln, y.y + blue + 0.16, EAVE, RIDGE, SHEET, 0xb2aea1, 0.5)
		_xf = _xf.translated_local(Vector3(0, 0, 0.12))
		if i == 0:
			var l := _sign("HIERROS", Vector3(ln * 0.5, y.y + blue + 1.75, -0.05), 64, 0x8e3a34, 0.0158)
			l.name = "Rotulo"
			_sign("Y FERRALLA", Vector3(ln * 0.5, y.y + blue + 0.78, -0.05), 64, 0x34373b, 0.01025)
		home()
		# its roof: two slopes of sheet back into the block, with strips of clear sheet
		var back := 60.0 if i == 0 else 78.5
		var mid := (s0 + s1) / 2.0
		for side: float in [-1.0, 1.0]:
			var e := mid + side * ln / 2.0
			var nr := Vector3(side * (RIDGE - EAVE), ln / 2.0, 0.0).normalized()
			var lay := nr * 0.045
			quad(Vector3(mid, RIDGE, FRONT - 0.12) + lay, Vector3(e, EAVE, FRONT - 0.12) + lay, Vector3(e, EAVE, back) + lay, Vector3(mid, RIDGE, back) + lay, ROOF, nr)
			var up := nr * 0.08
			for k in 6:
				var z := FRONT + 6.0 + k * 8.4
				if z + 1.0 > back:
					break
				var a := Vector3(mid, RIDGE, 0).lerp(Vector3(e, EAVE, 0), 0.3) + up
				var b := Vector3(mid, RIDGE, 0).lerp(Vector3(e, EAVE, 0), 0.7) + up
				quad(a + Vector3(0, 0, z), b + Vector3(0, 0, z), b + Vector3(0, 0, z + 1.0), a + Vector3(0, 0, z + 1.0), 0xd7dcda, nr)
		face(Vector2(s1, back), Vector2(s0, back))
		# (the back gable, seen from the fields)
		_xf = Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(s0, 0, back - 0.02))
		slab(PackedVector2Array([Vector2(0, EAVE - 3.0), Vector2(ln, EAVE - 3.0), Vector2(ln, EAVE), Vector2(ln / 2.0, RIDGE), Vector2(0, EAVE)]), -0.2, 0.2, SHEET)
	home()
	# the downpipe and the electric box between the two
	var yy := _g(NAVES[0][1], FRONT)
	_west(NAVES[0][1])
	drum(Vector3(0.0, yy, 0.12), 0.07, 0.07, EAVE - yy, 0xa89f90, 8)
	box(0.35, yy + 1.1, 0.03, 0.42, 0.62, 0.2, 0xd2ccbd)
	# the south side: a long white wall
	var y2 := _span(Vector2(129.6, FRONT), Vector2(129.6, 78.5))
	face(Vector2(129.6, 78.5), Vector2(129.6, FRONT))
	box(0.0, y2.x - 0.5, -0.12, 78.47 - FRONT, EAVE - y2.x + 0.5, 0.2, LIME)
	box(0.0, y2.x - 0.5, 0.08, 78.5 - FRONT, y2.y + 0.4 - y2.x + 0.5, 0.03, 0xa8a294)
	for k in 13:
		box(2.5 + k * 5.15, y2.x, 0.06, 0.22, EAVE - y2.x - 0.1, 0.06, 0xdad4c6)
	box(-0.012, EAVE - 0.04, -0.135, 78.497 - FRONT, 0.14, 0.33, 0x8f9596)
	home()
	# and the north one, over the yard behind the white house
	face(Vector2(87.95, 25.2), Vector2(87.95, 60.0))
	var y3 := _span(Vector2(87.95, 25.2), Vector2(87.95, 60.0))
	box(0.0, y3.x - 0.5, -0.1, 34.8, EAVE - y3.x + 0.5, 0.14, SHEET)
	home()

## the empty lot: the brick gateposts and their gate, the low wall with its fence, the white walls behind
func _solar() -> void:
	var y := _g(133.4, LOT_WALL)
	for s: float in [130.6, 136.2]:
		box(s - 0.28, y - 0.5, LOT_WALL - 0.28, 0.56, 2.85, 0.56, "brick")
		box(s - 0.35, y + 2.35, LOT_WALL - 0.35, 0.7, 0.1, 0.7, 0xb9b0a0)
		solid(Vector3(s, y + 1.0, LOT_WALL), Vector3(0.56, 3.0, 0.56))
	_west(135.92, LOT_WALL)
	for x: float in [0.0, 2.52]:
		for v: float in [0.12, 1.0, 1.98]:
			box(x + 0.02, y + v, -0.02, 2.48, 0.05, 0.05, IRON)
		for k in 17:
			box(x + 0.05 + k * 0.151, y + 0.12, -0.005, 0.022, 1.95, 0.022, IRON)
	home()
	solid(Vector3(133.4, y + 1.0, LOT_WALL), Vector3(5.1, 2.4, 0.12))
	_mats["malla"] = _malla()
	var s := 136.5
	while s < LOT_END - 0.1:
		var e := minf(s + 2.5 * 6, LOT_END)
		_fence(spot(s, LOT_WALL), spot(e, LOT_WALL), 0.55, 1.15, 0x8d8579, 0x7f8584)
		s = e
	_tapia(Vector2(LOT_END, LOT_WALL), Vector2(LOT_END, 72.0), 1.45, 0.24, LIME, 0xb9b3a4, 7.6)
	_tapia(Vector2(LOT_END, 72.0), Vector2(150.0, 72.0), 1.45, 0.24, LIME, 0xb9b3a4, 7.6)
	# the row of trees, their crowns touching
	var at := [139.6, 149.6, 156.4, 163.0, 169.8, 176.6, 183.6, 190.4, 197.4, 205.6, 212.4, 219.6]
	for i in at.size():
		_tree(at[i], 7.35 + 0.5 * sin(i * 2.3), 1.42 + 0.2 * sin(i * 1.7 + 0.6))
	for q: Array in [[157.0, 69.0, 1.1], [176.0, 69.5, 1.45], [189.0, 69.0, 1.0], [214.0, 14.6, 0.55]]:
		_tree(q[0], q[1], q[2])

static func _malla() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.65, 0.64, 0.24)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	return m

# ---------------- east ----------------
const YARD := 12.35                  # the line of the east fronts
const NAVE0 := 155.0
const NAVE1 := 220.0

func _suelo_este() -> void:
	_floor(79.8, NAVE1 + 8.0, -YARD, -EDGE, "tierra_paseo")
	_floor(88.6, 129.0, -36.0, -YARD, "tierra_clara", -0.06)
	_no_furniture(_rect(79.8, NAVE1 + 8.0, -YARD, -EDGE))

func _este() -> void:
	_almacen()
	_corral()
	_nave_larga()
	# the poles go on from the sports ground's last one (oasis_deportes.gd: at 66.9, 6.82 up)
	poles.append(Vector3(66.9, _g(66.9, -11.6) + 6.82, -11.6))
	for s: float in [98.4, 137.4, 177.6, 224.6]:
		_poste(s, -10.6)
	_cables()
	for q: Array in [[93.6, 8.7, 1.05], [117.0, 8.6, 1.6], [125.2, 8.9, 1.75], [131.6, 8.4, 1.2], [140.6, 8.5, 1.55], [167.4, 8.7, 1.3], [201.0, 8.8, 1.35], [211.4, 8.6, 1.2]]:
		_tree(q[0], -float(q[1]), q[2])
	for q: Array in [[97.4, 16.0, 0.95], [126.5, 33.5, 1.0]]:      # those inside the yard
		_tree(q[0], -float(q[1]), q[2])
	for i in 9:                                                       # and the young orchard beside it
		_tree(135.4 + (i % 3) * 6.2, -(17.0 + floorf(i / 3.0) * 6.4), 0.5 + 0.08 * sin(i * 2.1), 1)
	_matas(80.5, NAVE1 + 7.0, -YARD + 0.2, -YARD + 0.5, 0.7, 321)
	_matas(110.0, NAVE1 + 7.0, -YARD + 0.8, -EDGE - 0.6, 0.5, 322)
	_matas(89.5, 128.0, -33.0, -YARD - 1.0, 0.7, 323)

## the store at the corner of the sports ground: white, a grey foot, a wide grey-blue door, a low roof of sheet
func _almacen() -> void:
	var s0 := 79.8
	var s1 := 88.6
	var y := _span(Vector2(s0, -YARD), Vector2(s1, -26.0))
	var eave := y.y + 3.15
	_cuerpo(s0, s1, -26.3, -YARD, y.x, eave, 1.0, "white", ROOF)
	_east(s0, YARD)
	box(0.0, y.x - 0.5, 0.0, s1 - s0, y.y + 0.5 - y.x + 0.5, 0.04, GREY)
	_porton(2.4, y.x + 0.02, 4.0, y.y + 2.7 - y.x, 0x71858f, 0x5f727c, 13)
	box(2.25, y.y + 2.7, 0.0, 4.3, 0.18, 0.09, GREY)
	home()
	_solido(s0, s1, -26.3, -YARD, y.x, eave)

## four walls and a gable roof whose ridge runs along the avenue
func _cuerpo(s0: float, s1: float, z0: float, z1: float, lo: float, eave: float, rise: float, key, roof_key, ends := [true, true]) -> void:
	var ln := s1 - s0
	var dp := z1 - z0
	var zm := (z0 + z1) / 2.0
	home()
	box(s0, lo - 0.5, z1 - 0.25, ln, eave - lo + 0.5, 0.25, key)
	box(s0, lo - 0.5, z0, ln, eave - lo + 0.5, 0.25, key)
	for i in 2:
		if not ends[i]:
			continue
		# (a gable: its outline in the plane across the avenue)
		_xf = Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(s0, 0, z0 + 0.25)) if i == 0 else Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3(s1, 0, z1 - 0.25))
		var w := dp - 0.5
		slab(PackedVector2Array([Vector2(0, lo - 0.5), Vector2(w, lo - 0.5), Vector2(w, eave), Vector2(w / 2.0, eave + rise), Vector2(0, eave)]), 0.0, 0.25, key)
	home()
	for side: float in [-1.0, 1.0]:
		var e := zm + side * (dp / 2.0 + 0.3)
		var ye := eave - rise * 0.3 / (dp / 2.0)
		var nr := Vector3(0, dp / 2.0, side * rise).normalized()
		var up := nr * 0.09
		quad(Vector3(s0 - 0.15, eave + rise, zm) + up, Vector3(s1 + 0.15, eave + rise, zm) + up, Vector3(s1 + 0.15, ye, e) + up, Vector3(s0 - 0.15, ye, e) + up, roof_key, nr)
		bar(Vector3(s0 - 0.15, ye, e) + up * 0.2, Vector3(s1 + 0.15, ye, e) + up * 0.2, 0.07, 0.1, 0x7f8486)
		for s: float in [s0 - 0.15, s1 + 0.15]:
			bar(Vector3(s, eave + rise, zm) + up * 0.2, Vector3(s, ye, e) + up * 0.2, 0.07, 0.1, 0x7f8486)

func _solido(s0: float, s1: float, z0: float, z1: float, lo: float, top: float) -> void:
	home()
	solid(Vector3((s0 + s1) / 2.0, (lo + top) / 2.0, (z0 + z1) / 2.0), Vector3(s1 - s0, top - lo + 0.8, z1 - z0))
	feet.append(spot(s0, z1))
	feet.append(spot(s1, z1))

## the yard's wall: whitewash come off in patches, two blind openings, the black gate between its raised ends, more wall
## of blocks and the rusted gate
func _corral() -> void:
	var a := 88.6
	var g0 := 101.6
	var g1 := 104.6
	var y := _span(Vector2(a, -YARD), Vector2(g0, -YARD))
	var top := y.y + 2.25
	_east(a, YARD)
	box(0.0, y.x - 0.5, -0.24, g0 - a, top - y.x + 0.5, 0.24, LIME)
	box(0.0, top, -0.28, g0 - a - 0.012, 0.08, 0.32, 0xa87a5c)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 11:                                                      # the plaster gone, the earth of the wall showing
		var cx := 0.9 + i * 1.12 + rng.randf_range(-0.2, 0.2)
		var cy := y.y + (1.75 if i % 3 else 0.5) + rng.randf_range(-0.12, 0.2)
		var rx := rng.randf_range(0.35, 0.62)
		var ry := rng.randf_range(0.14, 0.3)
		var pts := PackedVector2Array()
		for k in 9:
			var t := TAU * k / 9.0
			var f := rng.randf_range(0.72, 1.12)
			pts.append(Vector2(clampf(cx + cos(t) * rx * f, 0.05, g0 - a - 0.05), minf(cy + sin(t) * ry * f, top - 0.03)))
		slab(pts, 0.012, 0.012, [PEEL, 0x9c7458, 0xc3a083][i % 3])
	for x: float in [7.0, 10.6]:
		box(x, y.y + 0.25, 0.0, 0.75, 1.35, 0.045, 0x4e4a45)
		box(x - 0.08, y.y + 1.6, 0.0, 0.91, 0.1, 0.06, 0x8c7a66)
	home()
	solid(Vector3((a + g0) / 2.0, (y.x + top) / 2.0, -YARD - 0.12), Vector3(g0 - a, top - y.x + 0.8, 0.24))
	# the black gate, the wall climbing to each side of it
	var yg := _g(103.1, -YARD)
	_east(g0 - 1.3, YARD)
	slab(PackedVector2Array([Vector2(0, top), Vector2(1.3, top), Vector2(1.3, top + 0.75)]), 0.0, 0.24, LIME)
	_east(g1, YARD)
	slab(PackedVector2Array([Vector2(0, yg + 2.1), Vector2(1.3, yg + 2.1), Vector2(0, top + 0.75)]), 0.0, 0.24, 0xd9d2c4)
	_east(g0, YARD)
	box(0.03, yg + 0.05, -0.14, g1 - g0 - 0.06, 1.75, 0.05, BLACK)
	for k in 19:
		box(0.07 + k * 0.155, yg + 1.8, -0.13, 0.025, 0.55, 0.025, BLACK)
	box(0.03, yg + 2.3, -0.135, g1 - g0 - 0.06, 0.05, 0.04, BLACK)
	box((g1 - g0) / 2.0 - 0.02, yg + 0.05, -0.09, 0.04, 2.25, 0.03, 0x3b3e43)
	home()
	solid(Vector3((g0 + g1) / 2.0, yg + 1.0, -YARD - 0.12), Vector3(g1 - g0, 2.8, 0.2))
	# blocks, the rusted gate, blocks to the corner; round the yard
	_tapia(Vector2(g1, -YARD - 0.12), Vector2(117.6, -YARD - 0.12), 2.0, 0.22, 0xd3ccbe, 0xa39c8f, 6.5)
	var yr := _g(119.7, -YARD)
	_east(117.6, YARD)
	for x: float in [0.0, 4.0]:
		box(x, yr - 0.5, -0.24, 0.22, 2.95, 0.24, 0xa39c8f)
	_xf = _xf.translated_local(Vector3(0, 0, -0.16))
	_porton(0.22, yr + 0.06, 3.78, 2.2, RUST, 0x63382a, 13)
	home()
	solid(Vector3(119.7, yr + 1.0, -YARD - 0.12), Vector3(4.2, 2.8, 0.2))
	_tapia(Vector2(121.82, -YARD - 0.12), Vector2(129.2, -YARD - 0.12), 2.0, 0.22, 0xd3ccbe, 0xa39c8f, 7.4)
	_tapia(Vector2(129.2, -YARD - 0.12), Vector2(131.0, -36.4), 1.7, 0.2, LIME, 0xa39c8f, 8.0)
	_tapia(Vector2(131.0, -36.4), Vector2(80.3, -36.0), 1.7, 0.2, 0xc9b79c, null, 8.5)
	# the lean-to at the back of the yard
	var yb := _span(Vector2(89.0, -35.6), Vector2(108.0, -35.6))
	for s: float in [92.0, 97.5, 103.0, 108.4]:
		box(s - 0.08, yb.x - 0.4, -30.4, 0.16, yb.y + 2.3 - yb.x + 0.4, 0.16, WOOD)
	quad(Vector3(91.6, yb.y + 2.95, -35.8), Vector3(108.8, yb.y + 2.95, -35.8), Vector3(108.8, yb.y + 2.36, -30.0), Vector3(91.6, yb.y + 2.36, -30.0), ROOF, Vector3(0, 1, 0.1).normalized())
	quad(Vector3(91.6, yb.y + 2.91, -35.8), Vector3(108.8, yb.y + 2.91, -35.8), Vector3(108.8, yb.y + 2.32, -30.0), Vector3(91.6, yb.y + 2.32, -30.0), 0x6f7270, Vector3(0, -1, -0.1).normalized())

## the long warehouse: a white part with its grey foot and dark door, the brown gate between brick pillars, and the rest of
## concrete panels with small high windows; grey sheet on the first half of the roof, blue on the other
func _nave_larga() -> void:
	var cut := 181.5
	var ya := _span(Vector2(NAVE0, -YARD), Vector2(cut, -28.0))
	var yb := _span(Vector2(cut, -YARD), Vector2(NAVE1, -28.0))
	var ea := -20.0 + 3.7
	var eb := -20.45 + 3.55
	_cuerpo(NAVE0, cut, -28.0, -YARD, ya.x, ea, 1.55, PANEL, ROOF)
	_cuerpo(cut, NAVE1, -28.0, -YARD, yb.x, eb, 1.55, PANEL, 0x4d7fae, [false, true])
	_solido(NAVE0, cut, -28.0, -YARD, ya.x, ea)
	_solido(cut, NAVE1, -28.0, -YARD, yb.x, eb)
	_east(NAVE0, YARD)
	var g := _span(Vector2(NAVE0, -YARD), Vector2(168.0, -YARD))
	box(0.0, g.x - 0.5, 0.0, 12.9, ea - g.x + 0.44, 0.05, LIME)
	box(0.0, g.x - 0.5, 0.05, 12.9, g.y + 0.85 - g.x + 0.5, 0.04, GREY)
	_xf = _xf.translated_local(Vector3(0, 0, 0.05))
	_porton(5.6, g.x + 0.05, 4.6, g.y + 3.05 - g.x, 0x4d5358, 0x3e4347, 15)
	box(5.45, g.y + 3.1, 0.0, 4.9, 0.14, 0.12, 0x33373a)
	_xf = _xf.translated_local(Vector3(0, 0, -0.05))
	# the brown gate
	var gy := _span(Vector2(168.0, -YARD), Vector2(173.0, -YARD))
	box(12.9, gy.x - 0.5, 0.0, 4.7, ea - gy.x + 0.42, 0.06, 0xc79a63)
	for x: float in [12.9, 17.05]:
		box(x, gy.x - 0.5, 0.06, 0.55, gy.y + 2.9 - gy.x + 0.5, 0.08, "brick")
	_xf = _xf.translated_local(Vector3(0, 0, 0.06))
	_porton(13.45, gy.x + 0.04, 3.6, gy.y + 2.6 - gy.x, 0x5b3a28, 0x4a2e20, 13)
	_xf = _xf.translated_local(Vector3(0, 0, -0.06))
	# the panels: a joint every four metres, a door of pale sheet, the small windows
	var pg := _g(175.5, -YARD)
	_porton(18.2, pg + 0.03, 3.7, 2.75, 0xb9c9d3, 0x9fb1bd, 9)
	box(18.05, pg + 2.78, 0.0, 4.0, 0.12, 0.09, 0x6f8da3)
	var x := 22.4
	while x < NAVE1 - NAVE0 - 0.3:
		var e := ea if NAVE0 + x < cut else eb
		var gg := _g(NAVE0 + x, -YARD)
		box(x, gg - 0.4, -0.012, 0.05, e - gg + 0.3, 0.03, 0x9b9484)
		x += 4.02
	var w := 24.0
	while w < NAVE1 - NAVE0 - 2.0:
		var e := ea if NAVE0 + w < cut else eb
		_ventana(w, e - 1.35, 1.1, 0.62, 0x55585a, 6)
		w += 8.04
	home()
	# the foot of the panels, damp and grey
	for i in 6:
		var s0 := 177.2 + i * (NAVE1 - 177.2) / 6.0
		var s1 := s0 + (NAVE1 - 177.2) / 6.0
		var q := _span(Vector2(s0, -YARD), Vector2(s1, -YARD))
		box(s0, q.x - 0.4, -YARD, s1 - s0, q.y + 0.3 - q.x + 0.4, 0.035, 0xa09a8c)

# ---------------- out to the fields ----------------
func _suelo_campo() -> void:
	_floor(LOT_END + 2.0, 292.0, EDGE, 9.6, "tierra_paseo")
	_floor(NAVE1 + 8.0, 292.0, -11.4, -EDGE, "tierra_paseo")
	_no_furniture(_rect(LOT_END + 2.0, 292.0, EDGE, 9.6))
	_no_furniture(_rect(NAVE1 + 8.0, 292.0, -11.4, -EDGE))

func _campo() -> void:
	for q: Array in [[232.6, 1.5], [239.8, 1.35], [248.6, 1.25], [262.0, 1.3], [269.6, 1.15], [276.8, 1.6], [284.4, 1.75]]:
		_tree(q[0], 7.1 + 0.4 * sin(q[0]), q[1])
	for q: Array in [[232.4, 1.1], [238.6, 1.3], [250.4, 1.35], [256.8, 1.5], [263.4, 1.2], [270.6, 1.55], [277.4, 1.65], [284.8, 1.4]]:
		_tree(q[0], -7.6 - 0.4 * sin(q[0]), q[1])
	poles.append(Vector3(224.6, _g(224.6, -10.6) + 7.05, -10.6))        # (the last of the east side's)
	_poste(264.0, -10.6)
	_poste(289.0, -10.6)
	_cables()
	_matas(228.5, 291.0, EDGE + 0.5, 9.3, 0.36, 331)
	_matas(228.5, 291.0, -11.2, -EDGE - 0.5, 0.36, 332)
