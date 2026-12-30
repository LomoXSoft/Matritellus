extends "res://scripts/resto_n4.gd"
## The passage of the Calle de la Rosa (Street View, November 2024, and the aerial photo). Where the street bends, the
## map had bare ground between the last terraced house and the corner ones; in the town a paved footway goes down there,
## between a dark red garden wall with a big tree over it and an orange yard wall, two striped bollards at its mouth,
## and comes out narrow into a lane with no name that ends at the Calle del Santo: a pink house of two floors along one
## side, a house across its end. Also the side yards of the two corner houses (rosa_12, rosa_15), walled in, and the
## street's lamps. The terraced houses are casas.gd's (_rosa); the map's own two plain blocks on the lane are dressed.
## The frame is the map itself: x east, z south, y the world's own height.

const ROJA := [Vector2(-358.1, -122.95), Vector2(-359.6, -121.5), Vector2(-357.2, -113.6)]      # the garden's wall, from the corner house down the footway...
const FIN := [Vector2(-357.2, -113.6), Vector2(-359.2, -112.0), Vector2(-354.5, -104.5)]         # ...and the orange one that shuts it and turns into the lane
const TRAS := [Vector2(-351.6, -117.1), Vector2(-349.85, -112.2)]                                 # the garden's back, between the two houses
const PATIO5 := [Vector2(-364.2, -117.86), Vector2(-362.4, -117.35), Vector2(-361.0, -114.1), Vector2(-361.25, -112.0)]      # the yard wall of the last terraced house
const ANEJO := [Vector2(-366.38, -96.64), Vector2(-361.61, -102.41), Vector2(-362.76, -104.75), Vector2(-361.28, -112.0), Vector2(-365.53, -113.19)]      # the block behind it (the map's), seen from outside, from the lane's end round to its north side
const ANEJO_TOP := 12.67
const CASA_ROSA := [Vector2(-347.03, -85.4), Vector2(-359.34, -92.55)]                            # the pink house's front (the map's block)
const CASA_ROSA_TOP := 10.94
const FONDO := [Vector2(-359.42, -92.52), Vector2(-362.7, -86.1), Vector2(-369.6, -90.2), Vector2(-366.32, -96.62)]      # the house across the lane's end
const PATIO12 := [Vector2(-393.85, -135.45), Vector2(-389.41, -134.6)]      # (from the left as the street sees them)
const PATIO15 := [Vector2(-393.53, -125.28), Vector2(-396.8, -126.86)]
const BOLARDOS := [Vector2(-360.5, -120.3), Vector2(-361.5, -119.0)]
const ARBOL := Vector2(-356.5, -117.2)
const LUCES := [Vector2(-389.4, -134.1), Vector2(-364.6, -126.9)]      # about where each lamp stands
const CREMA := 0xe6dcc6
const ALTO := 0.062                       # the floors, over the slabs and kerbs that the corner houses lay across both mouths (casas.gd: 3 and 5 cm)

var suelo_paso: Array = []
var alumbran: Array = []
var saffron_spot := Vector2.INF     # the hidden saffron, on the map (id "rosa"; the user, 25 Dec 2026: «Pon un azafrán en el callejón»)
var frentes: Array = []             # the fronts of what is solid right through (the self-test: only from the outside)

func build(world) -> void:
	W = world
	parte = "rosa"
	name = "Rosa"
	what = "the passage of the Calle de la Rosa"
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["roja"] = _glow(Tex.mat("painted_plaster_wall", Color(0.62, 0.17, 0.12)), 0.06)
	_mats["naranja"] = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.47, 0.23)), 0.06)
	_mats["ocre"] = _glow(Tex.mat("painted_plaster_wall", Color(1.05, 0.83, 0.5)), 0.06)
	_mats["rosa"] = _glow(Tex.mat("painted_plaster_wall", Color(1.02, 0.77, 0.64)), 0.06)
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(1.08, 0.98, 0.82)), 0.06)
	_mats["zocalo"] = Tex.mat("painted_plaster_wall", Color(0.45, 0.27, 0.2))
	_mats["losa"] = W._tmat(0xc6beb0, "pavement", 2.0)
	_mats["callejon"] = W._tmat(0x8f8a86, "asphalt", 3.4)
	_mats["patio"] = W._tmat(0xc99270, "pavement", 1.6)
	_mats["jardin"] = W._tmat(0x7a6148, "tierra", 1.9)
	suelo_paso = [ROJA[0], ROJA[1], ROJA[2], FIN[1], ANEJO[3], PATIO5[2], PATIO5[1], PATIO5[0], Vector2(-364.6, -119.6), Vector2(-361.4, -121.6)]
	_lay(suelo_paso, "losa", ALTO)
	_lay(callejon(), "callejon", ALTO)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_lay([ROJA[0], ROJA[1], ROJA[2], FIN[1], FIN[2], TRAS[1], TRAS[0]], "jardin", 0.02)
	_lay([PATIO5[0], PATIO5[1], PATIO5[2], PATIO5[3], ANEJO[4], Vector2(-365.6, -117.0)], "patio", 0.03)
	_lay([PATIO12[1], PATIO12[0], Vector2(-391.4, -143.3), Vector2(-386.4, -142.2)], "patio", 0.03)
	_lay([PATIO15[1], PATIO15[0], Vector2(-396.4, -115.6), Vector2(-399.1, -118.3)], "patio", 0.03)
	_no_furniture(ccw(suelo_paso))
	_no_furniture(ccw(callejon()))
	MapData.keep_walk_clear(ccw([ROJA[0], ROJA[1], ROJA[2], TRAS[0]]))
	_tapias()
	_jardin()
	_anejo()
	_casa_rosa()
	_fondo()
	_macetas()
	_patios()
	for b: Vector2 in BOLARDOS:
		_bolardo(b)
	home()
	_commit()
	for f: Vector2 in LUCES:
		_farola_en(f)
	var first: int = W.tree_info.size()
	W.add_trees(trees_put)
	for i in range(first, W.tree_info.size()):
		W.tree_info[i]["outdoor_verge"] = true

## the lane's floor, from the footway to the pavement of the Calle del Santo
static func callejon() -> Array:
	return [FIN[1], ANEJO[3], ANEJO[2], ANEJO[1], ANEJO[0], FONDO[0], CASA_ROSA[0], Vector2(-341.0, -81.9), Vector2(-340.5, -81.45), Vector2(-338.05, -83.95), Vector2(-338.6, -84.35), Vector2(-342.0, -86.6),
		Vector2(-345.1, -88.65), Vector2(-351.7, -94.1), Vector2(-354.2, -96.1), Vector2(-354.7, -98.5), Vector2(-355.35, -101.3), Vector2(-353.8, -103.9), FIN[2]]

# ---------------- the walls ----------------
## a rendered wall with its pale coping, following the slope in steps
func _tapial(a: Vector2, b: Vector2, tall: float, key, step := 3.2) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / step))
	for i in n:
		_muro(a.lerp(b, float(i) / n), a.lerp(b, float(i + 1) / n), tall, key, CREMA)
	home()

func _tapias() -> void:
	# (each from its left end as seen from where it is walked past: _muro stands them back of the line)
	_tapial(ROJA[0], ROJA[1], 2.26, "roja")
	var r := face(ROJA[0], ROJA[1])                     # the meters' white cupboard
	var y := _span(ROJA[0], ROJA[1])
	box(r * 0.5 - 0.46, y.y + 0.42, 0.0, 0.92, 0.6, 0.05, 0xe9e6dc)
	box(r * 0.5 - 0.5, y.y + 1.02, -0.01, 1.0, 0.05, 0.09, 0xcfcabd)
	box(r * 0.5 - 0.38, y.y + 0.66, 0.05, 0.05, 0.1, 0.01, 0x2a2a2c)
	_tapial(ROJA[1], ROJA[2], 2.26, "roja")
	_tapial(FIN[0], FIN[1], 2.26, "naranja")
	_tapial(FIN[1], FIN[2], 2.26, "naranja")
	_tapial(TRAS[1], TRAS[0], 2.1, "crema")
	for i in range(PATIO5.size() - 1, 0, -1):
		_tapial(PATIO5[i], PATIO5[i - 1], 2.3 if i > 1 else 2.1, "naranja")

func _jardin() -> void:
	home()
	trees_put.append([ARBOL.x, ARBOL.y, 0, 1.75, 0.7])
	trees_put.append([-353.6, -110.6, 0, 1.0, 2.1])
	var rng := RandomNumberGenerator.new()
	rng.seed = 1999
	for q: Array in [[-357.7, -120.9, 0.8], [-356.9, -121.3, 0.6], [-355.9, -113.9, 0.75], [-356.3, -112.2, 0.8], [-355.4, -109.6, 0.8], [-354.4, -107.4, 0.65], [-352.6, -115.0, 0.7]]:
		var g: float = q[2]
		ball(MapData.at(Vector2(q[0], q[1]), g * 0.75 + 0.5), g, [0x4f7034, 0x5f7d38, 0x456030][rng.randi() % 3], 1.15, 9, 6)

func _bolardo(p: Vector2) -> void:
	_street_post(_draw_bolardo.bind(p),"bollard")

func _draw_bolardo(p: Vector2) -> void:
	home()
	var o := MapData.at(p, 0.0)
	for k in 5:
		drum(o + Vector3.UP * (0.18 * k - (0.1 if k == 0 else 0.0)), 0.05, 0.05, 0.18 + (0.1 if k == 0 else 0.0), 0xb23a2c if k % 2 == 0 else 0xece8df, 9)
	drum(o + Vector3.UP * 0.9, 0.05, 0.03, 0.03, 0xb23a2c, 9)
	solid(o + Vector3.UP * 0.45, Vector3(0.12, 1.0, 0.12))
	feet.append(p)

# ---------------- the map's plain blocks, dressed ----------------
## a coat of render over a wall of the map's, from under the ground up to its eaves; the frame of that wall is left set
func _revoco(a: Vector2, b: Vector2, top: float, key, foot = null, foot_h := 0.0) -> Vector2:
	var y := _span(a, b)
	var ln := face(a, b)
	box(-0.1, y.x - 0.3, 0.02, ln + 0.2, top - y.x + 0.3, 0.1, key)
	if foot != null:
		box(-0.12, y.x - 0.3, 0.02, ln + 0.24, y.y - y.x + foot_h + 0.3, 0.13, foot)
	return y

func _baranda(x0: float, x1: float, y: float, z0: float, z1: float, hex: int, tall := 1.0) -> void:
	var n := roundi((x1 - x0) / 0.12)
	for i in n + 1:
		box(x0 + (x1 - x0 - 0.02) * i / n, y, z1 - 0.02, 0.02, tall, 0.02, hex)
	for x: float in [x0, x1 - 0.02]:
		for k in range(1, maxi(2, roundi((z1 - z0) / 0.12))):
			box(x, y, z1 - 0.02 - 0.12 * k, 0.02, tall, 0.02, hex)
	for yy: float in [0.08, tall - 0.02]:
		box(x0, y + yy, z1 - 0.035, x1 - x0, 0.04, 0.05, hex)
		for x: float in [x0 - 0.01, x1 - 0.03]:
			box(x, y + yy, z0, 0.04, 0.04, z1 - z0, hex)

func _anejo() -> void:
	# its north side, over the yard: a balcony with a green awning
	var y := _revoco(ANEJO[3], ANEJO[4], ANEJO_TOP, "ocre")
	var ln := (ANEJO[3] as Vector2).distance_to(ANEJO[4])
	var fy := y.y + 2.95
	box(0.5, fy - 0.2, 0.12, ln - 0.7, 0.2, 1.0, 0xe9d3a0)
	_baranda(0.5, ln - 0.2, fy, 0.12, 1.12, 0xf1efe6)
	_win(1.35, fy + 0.03, 1.35, 2.15, 0.28, 0.12)
	var aw := fy + 2.62
	quad(Vector3(0.95, aw, 0.14), Vector3(3.15, aw, 0.14), Vector3(3.15, aw - 0.42, 1.0), Vector3(0.95, aw - 0.42, 1.0), 0x1f5a45, Vector3(0, 0.9, 0.44))
	quad(Vector3(0.95, aw - 0.01, 0.14), Vector3(3.15, aw - 0.01, 0.14), Vector3(3.15, aw - 0.43, 1.0), Vector3(0.95, aw - 0.43, 1.0), 0x1a4a39, Vector3(0, -0.9, -0.44))
	box(0.95, aw - 0.58, 0.985, 2.2, 0.17, 0.015, 0x1f5a45)
	for q: Vector2 in [Vector2(0.75, 1.5), Vector2(3.35, 1.45), Vector2(3.62, 1.75)]:                  # the plates on the wall
		_xf = _xf * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(q.x, fy + q.y, 0.12))
		drum(Vector3.ZERO, 0.14, 0.12, 0.03, 0xe8e2d2, 10)
		drum(Vector3.UP * 0.03, 0.06, 0.06, 0.004, 0x9c4a3a, 8)
		face(ANEJO[3], ANEJO[4])
	# the sides on the lane: ochre on a foot of terracotta, a white garage door, windows
	y = _revoco(ANEJO[2], ANEJO[3], ANEJO_TOP, "ocre", "naranja", 0.5)
	_win(1.2, y.y + 3.9, 1.0, 1.2, 0.5, 0.12)
	_win(4.9, y.y + 3.9, 1.0, 1.2, 0.8, 0.12)
	_win(4.8, y.y + 1.15, 1.1, 1.1, 0.4, 0.12, true)
	_revoco(ANEJO[1], ANEJO[2], ANEJO_TOP, "ocre", "naranja", 0.5)
	y = _revoco(ANEJO[0], ANEJO[1], ANEJO_TOP, "ocre", "naranja", 0.5)
	_chapa(0.9, y.x + 0.03, 2.5, 2.35, 0xeeece4, 0xd9d4c6, 0.13)
	_puerta(4.6, y.x + 0.05, 0.95, 0x6a4428)
	for x: float in [1.4, 4.7]:
		_win(x, y.y + 3.7, 1.1, 1.25, 0.45, 0.12)
	home()

func _puerta(x: float, y: float, w: float, hex: int, z := 0.13) -> void:
	box(x - 0.08, y - 0.02, z, w + 0.16, 2.2, 0.03, 0xcdb9a0)
	box(x, y, z + 0.01, w, 2.1, 0.045, hex)
	for k in 2:
		box(x + 0.13, y + 0.2 + k * 0.95, z + 0.055, w - 0.26, 0.75, 0.012, hex - 0x0d0b08)
	box(x + w - 0.13, y + 1.0, z + 0.055, 0.04, 0.12, 0.05, 0xb6b2a6)

func _casa_rosa() -> void:
	var y := _revoco(CASA_ROSA[0], CASA_ROSA[1], CASA_ROSA_TOP, "rosa", "zocalo", 0.75)
	var ln := (CASA_ROSA[0] as Vector2).distance_to(CASA_ROSA[1])
	box(-0.12, CASA_ROSA_TOP - 0.2, 0.1, ln + 0.24, 0.12, 0.12, 0xe9d2bd)
	box(-0.12, CASA_ROSA_TOP - 0.08, 0.1, ln + 0.24, 0.1, 0.24, 0xe9d2bd)
	var fy := y.y + 3.35
	box(-0.1, fy - 0.35, 0.1, ln + 0.2, 0.09, 0.05, 0xd9a98f)
	for x: float in [1.7, 4.6, 7.9, 11.4]:                       # upstairs, tall windows with their low iron rails
		_win(x, fy, 1.0, 1.95, 0.35, 0.12)
		_baranda(x - 0.12, x + 1.12, fy - 0.05, 0.12, 0.34, HIERRO_R, 0.85)
	for x: float in [2.6, 6.5]:                                   # their air conditioning
		box(x + 0.4, fy + 1.0, 0.12, 0.8, 0.55, 0.32, 0xe6e4dc)
		_xf = _xf * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x + 0.7, fy + 1.27, 0.44))
		drum(Vector3.ZERO, 0.2, 0.2, 0.012, 0x8c8c88, 12)
		face(CASA_ROSA[0], CASA_ROSA[1])
	for x: float in [1.75, 6.2, 7.95, 11.45]:
		_win(x, y.y + 0.95, 0.95, 1.5, 0.3, 0.12, true)
	_puerta(4.4, y.y + 0.06, 1.0, 0x4b3226, 0.14)
	box(4.25, y.x - 0.3, 0.12, 1.3, y.y - y.x + 0.34, 0.32, 0xb9b1a4)
	home()

const HIERRO_R := 0x2b2a2c

## the house across the end of the lane: nothing of it is seen from any street, so it is a plain one like its neighbours
func _fondo() -> void:
	home()
	var hi := -INF
	var lo := INF
	for q: Vector2 in FONDO:
		hi = maxf(hi, _h(q))
		lo = minf(lo, _h(q))
	var eave := hi + 6.1
	_barn(FONDO, eave, 1.5, "crema", "tiles")
	var hull := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for q: Vector2 in FONDO:
		pts.append(Vector3(q.x, lo - 1.0, q.y))
		pts.append(Vector3(q.x, eave, q.y))
	hull.points = pts
	var shape := CollisionShape3D.new()
	shape.shape = hull
	_solids().add_child(shape)
	var a: Vector2 = FONDO[0]
	var b: Vector2 = FONDO[3]
	var y := _span(a, b)
	var ln := face(a, b)
	frentes.append([a, b])
	box(0.0, y.x - 0.3, 0.0, ln, y.y - y.x + 0.95, 0.04, "zocalo")
	_chapa(0.7, y.x + 0.03, 2.6, 2.4, 0x7a5236, 0x9a8a78, 0.04)
	_puerta(3.95, y.y + 0.05, 0.95, 0x5a3a26, 0.04)
	_win(5.75, y.y + 1.05, 1.1, 1.25, 0.3, 0.03, true)
	for x: float in [1.3, 3.9, 5.9]:
		_win(x, y.y + 3.75, 1.0, 1.3, 0.4, 0.03)
	home()

## The hidden saffron, where the user marked the lane: at the foot of the wall between the pink house's last window and
## the garage of the house at the end, behind three big pots of green plants. The flower is the game's to take away.
func _macetas() -> void:
	face(CASA_ROSA[0], CASA_ROSA[1])
	var out := func(x: float, z: float) -> Vector3:          # (a spot of the wall's frame, on the lane's floor)
		var w: Vector3 = _xf * Vector3(x, 0, z)
		return Vector3(x, _h(Vector2(w.x, w.z)) + ALTO, z)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2512
	for q: Array in [[12.85, 0.46, 0.25, 0.46, 0.36], [13.5, 0.86, 0.2, 0.36, 0.27], [14.2, 0.5, 0.23, 0.42, 0.33]]:      # [along, out, radius, height, its plant's radius]
		var o: Vector3 = out.call(q[0], q[1])
		drum(o - Vector3.UP * 0.05, q[2] * 0.72, q[2], q[3] + 0.05, 0xa9603c, 12)
		drum(o + Vector3.UP * (q[3] - 0.07), q[2] * 1.12, q[2] * 1.12, 0.085, 0xb96c45, 12)
		for k in 4:
			var t := TAU * k / 4.0 + rng.randf() * 0.8
			var d: float = q[4] * (0.0 if k == 0 else 0.42)
			ball(o + Vector3(cos(t) * d, q[3] + q[4] * (0.95 if k == 0 else 0.5), sin(t) * d), q[4] * (0.8 if k == 0 else 0.62), [0x4f7034, 0x5f7d38, 0x456030, 0x567a3a][k], 1.1, 8, 5)
		solid(_xf * (o + Vector3.UP * 0.4), Vector3(q[2] * 1.6, 0.9, q[2] * 1.6), _xf.basis.get_euler().y)
	var at: Vector3 = out.call(13.52, 0.33)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in 5:
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = _xf * at
	add_child(flower)
	saffron_spot = Vector2(flower.position.x, flower.position.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "rosa", "hidden": true})      # (hidden: Sistemas keeps count of these)
	home()

# ---------------- the side yards of the two corner houses ----------------
func _patios() -> void:
	_patio(PATIO12[0], PATIO12[1], true)
	_patio(PATIO15[0], PATIO15[1], false)

## across the gap between a corner house and the terrace: a low orange wall with its coping, the gate and its porch,
## and behind, a taller wall that shuts the yard
func _patio(a: Vector2, b: Vector2, izquierda: bool) -> void:
	var ln := face(a, b)
	var y := _span(a, b)
	var top := y.y + 1.25
	var g0 := 0.95 if izquierda else ln - 1.95                                           # the gate, beside the corner house
	var g1 := g0 + 1.0
	for q: Array in [[0.0, g0 - 0.3], [g1 + 0.3, ln]]:
		if q[1] - q[0] > 0.05:
			box(q[0], y.x - 0.4, -0.24, q[1] - q[0], top - y.x + 0.4, 0.22, "naranja")
			box(q[0], top, -0.27, q[1] - q[0], 0.06, 0.28, CREMA)
	for x: float in [g0 - 0.3, g1]:
		box(x, y.x - 0.4, -0.28, 0.3, top - y.x + 0.72, 0.28, "naranja")
		box(x - 0.02, top + 0.32, -0.3, 0.34, 0.05, 0.32, CREMA)
	box(g0, y.x - 0.3, -0.24, 1.0, y.y - y.x + 0.32, 0.22, 0xb9ab98)
	for i in 8:
		box(g0 + 0.06 + 0.125 * i, y.y + 0.05, -0.15, 0.03, 1.3, 0.03, 0xf1efe6)
	for yy: float in [0.06, 1.32]:
		box(g0, y.y + yy, -0.16, 1.0, 0.05, 0.05, 0xf1efe6)
	box(ln - 0.85 if izquierda else 0.35, y.y + 0.35, -0.02, 0.5, 0.72, 0.025, 0xeceae2)      # the meter's little door
	_porche(g0 - 0.55, g1 + 0.55, top + 0.37)
	solid(_xf * Vector3(ln / 2.0, y.y + 0.7, -0.13), Vector3(ln, 2.2, 0.28), _xf.basis.get_euler().y)
	runs.append([a, b])
	home()
	# the yard's back, so that nobody goes on into the middle of the block
	var back := _hueco(a, b)
	_tapial(back[0], back[1], 2.2, "naranja")

## where each yard ends: from the terrace's back corner to the corner house's
static func _hueco(a: Vector2, _b: Vector2) -> Array:
	return [Vector2(-386.4, -142.0), Vector2(-391.35, -143.3)] if a.y < -130.0 else [Vector2(-399.2, -118.35), Vector2(-395.8, -117.2)]

## the little roof of tiles over a gate, two slopes on white struts, its ridge along the wall
func _porche(x0: float, x1: float, foot: float) -> void:
	var w := 0.72                                                 # each slope, out from the ridge
	var ey := foot + 0.62
	var ry := ey + 0.36
	var mz := -0.14
	for x: float in [x0 + 0.12, x1 - 0.18]:                       # the two white trusses
		bar(Vector3(x + 0.03, ey - 0.08, mz - w), Vector3(x + 0.03, ey - 0.08, mz + w), 0.07, 0.08, 0xf3f1ea)
		for s: float in [-1.0, 1.0]:
			bar(Vector3(x + 0.03, ey - 0.08, mz + s * w), Vector3(x + 0.03, ry - 0.05, mz), 0.07, 0.08, 0xf3f1ea)
			bar(Vector3(x + 0.03, foot, mz), Vector3(x + 0.03, ey - 0.08, mz + s * w * 0.62), 0.07, 0.07, 0xf3f1ea)
		bar(Vector3(x + 0.03, foot - 0.05, mz), Vector3(x + 0.03, ry - 0.05, mz), 0.08, 0.08, 0xf3f1ea)
	for s: float in [-1.0, 1.0]:
		var e := Vector3(0, ey - 0.03, mz + s * (w + 0.08))
		var u := (x1 - x0) / 1.6
		quad(Vector3(x0, e.y, e.z), Vector3(x1, e.y, e.z), Vector3(x1, ry + 0.07, mz), Vector3(x0, ry + 0.07, mz), "tiles", Vector3(0, 0.9, s * 0.45), [Vector2(0, 0.5), Vector2(u, 0.5), Vector2(u, 0), Vector2(0, 0)])
	bar(Vector3(x0, ry + 0.08, mz), Vector3(x1, ry + 0.08, mz), 0.16, 0.08, 0xb0603e)

# ---------------- the lamps ----------------
const AvenidaNorteR := preload("res://scripts/avenida_norte.gd")
## a tall grey lamp with its hooked arm: by the kerb nearest to where the photo has it
func _farola_en(cerca: Vector2) -> void:
	var best := Vector2.INF
	var to := Vector2.ZERO
	var near := INF
	for sg in MapData.segs:
		if String(sg.road["n"]) != "Calle de la Rosa de Santa María":
			continue
		var c: Vector2 = MapData.seg_point(sg, cerca)
		if c.distance_to(cerca) < near:
			near = c.distance_to(cerca)
			var u: Vector2 = (sg.b - sg.a).normalized()
			var n := Vector2(-u.y, u.x)
			if n.dot(cerca - c) < 0.0:
				n = -n
			best = c + n * (MapData.fitted_hw(sg) + 0.45)
			to = -n
	if best == Vector2.INF or AvenidaNorteR.clear_of_walls(best) < 0.3:
		return
	alumbran.append(best)
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = MapData.at(best)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 6.8
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 3.4
	mast.add_child(shaft)
	home()
	drum(Vector3.ZERO, 0.1, 0.09, 1.0, 0xa3a7a9, 9)
	drum(Vector3.UP * 0.98, 0.065, 0.05, 5.4, 0xa3a7a9, 9)
	var prev := Vector3(0, 6.35, 0)
	for k in range(1, 6):                                          # the crook
		var t := PI / 2.0 * k / 5.0
		var q := Vector3(0, 6.35 + 0.85 * sin(t), 1.0 * (1.0 - cos(t)))
		bar(prev, q, 0.055, 0.055, 0xa3a7a9)
		prev = q
	bar(prev, Vector3(0, 7.17, 1.35), 0.05, 0.05, 0xa3a7a9)
	cbox(Vector3(0, 7.15, 1.62), Vector3(0.22, 0.11, 0.58), 0x55595c)
	var pane := Parts.part("box", 0xfff2ca, Vector3(0, 7.08, 1.62), Vector3(0.17, 0.035, 0.46))
	mast.add_child(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.28})
	masts.append(mast)
	feet.append(best)
