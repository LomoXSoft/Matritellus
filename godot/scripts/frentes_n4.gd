extends "res://scripts/camino_hondo.gd"
## The fronts of the old Madrid–Cádiz road at the Calle de Pedro Salinas, fifth place of the tour with Street View (the
## user, 23 Dec 2026: «Visto bueno. Siguiente»). From Street View (November 2024) and the IGN's aerial photo: the road
## side of the three-floor flats (casas_calles.gd's psa_e3 left it blank), the earth forecourt before them with their
## cars and the row of bins, the ochre workshop with its yard and trees, the white posts of vista_alegre.gd carried on up
## to it, the canes and the pylons across the road, and the service lane and the lorries' earth further north.
## Three nodes, so that matojos.gd keeps the dry plants and the avenue's trees out of the first two and nowhere else: the
## trees the user asked for on 24 Nov 2026 stay along the rest of the road.
## It shares camino_hondo.gd's materials, poles, lamps and sheds.

const CarS := preload("res://scripts/car.gd")
const PARTES := ["pisos", "canas", "campo"]
## the middle of the road, northwards from the corner of the Calle de Vista Alegre
const ROAD := [Vector2(809.7, 691.8), Vector2(817.9, 646.0), Vector2(826.8, 599.7), Vector2(853.2, 458.3)]
const FLATS_A := Vector2(803.4, 589.64)          # the flats' road side, seen from the road: its left end
const FLATS_B := Vector2(808.17, 562.14)
const EAVE := -2.15
const LAMPS := {"pisos": [[122.0, 6.7]], "canas": [[95.5, -6.7]], "campo": [[181.8, 7.2], [151.2, -6.6]]}      # [along the road, out from its middle: + west]
const SHOP := [Vector2(800.1, 609.2), Vector2(797.6, 621.2), Vector2(784.2, 617.4), Vector2(785.0, 608.6)]      # the ochre workshop
const PYLONS := [[Vector2(847.8, 652.0), 9.0, false], [Vector2(849.2, 630.0), 11.0, true], [Vector2(850.6, 573.0), 14.0, true]]
const BINS := [[104.5, 1], [107.0, 2], [110.2, 0], [114.6, 0]]
const BAYS := [5.3, 8.9, 12.8, 16.6, 20.6]       # metres along the flats where the cars stand, nose to the wall
const MAKES := ["panda", "cuatrolatas", "z15", "z15", "julietta"]
const UNSEEN := 40.0

var parte := ""
var _street_paving := 0
var trees_put: Array = []
var parked: Array = []
var laid: Array = []                             # the polygons of ground laid, for the self-test
var _cars_t := 0.0

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES:
		var place = load("res://scripts/frentes_n4.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `s` metres along the road northwards, `d` metres out from its middle (+ west, - east)
static func at(s: float, d: float) -> Vector2:
	var left := s
	for i in range(1, ROAD.size()):
		var a: Vector2 = ROAD[i - 1]
		var b: Vector2 = ROAD[i]
		var ln := a.distance_to(b)
		if left <= ln or i == ROAD.size() - 1:
			var u := (b - a) / ln
			return a + u * left + Vector2(u.y, -u.x) * d
		left -= ln
	return Vector2.ZERO

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "FrentesN4_" + which
	what = "the fronts of the old Madrid–Cádiz road, " + which
	if parte == "campo":
		set_meta("weeds_by_ring", true)          # (matojos.gd: its box would leave the open fields bare)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0xa8957a, "tierra", 2.7)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["asfalto_viejo"] = W._tmat(0x8b8884, "asphalt", 3.8)
	var rosa: String = Tex.pick("brick_rose")          # (as casas.gd dresses the rest of the house)
	_mats["ladrillo_piso"] = Tex.mat(rosa, Color(1.2, 1.3, 1.5) if Tex.info(rosa.get_slice("@", 0))["tint"] else Color.WHITE)
	_mats["ocre"] = _glow(Tex.mat("painted_plaster_wall", Color(0.98, 0.74, 0.27)), 0.06)
	_mats["cemento"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.71, 0.66))
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["hoja_n4"] = W._tmat(0x55803a, "leaf", 1.2)
	_mats["hoja_n4b"] = W._tmat(0x7a9440, "leaf", 1.3)
	var net := StandardMaterial3D.new()
	net.albedo_color = Color(0.72, 0.73, 0.7, 0.3)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["malla"] = net
	for i in range(1, ROAD.size()):
		lane.append([ROAD[i - 1], ROAD[i], 5.5])
	match parte:
		"pisos": _ground_flats()
		"canas": _ground_canes()
		_: _ground_north()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	match parte:
		"pisos":
			_flats()
			_workshop()
			_rail()
			_yard()
			for b: Array in BINS:
				var p := at(b[0], 7.35)
				var to := at(b[0], 0.0) - p
				W.extra_props.append(["container", p, atan2(to.x, to.y), b[1]])
		"canas":
			_canes()
			_verge_weeds()
		_:
			for q: Array in PYLONS:
				_pylon(q[0], q[1], q[2])
			_wires()
	home()
	_commit()
	for l: Array in LAMPS[parte]:
		_lamp(at(l[0], l[1]))
	W.add_trees(trees_put)

# ---------------- the ground ----------------
func _lay(pts: Array, key: String, lift := 0.02) -> void:
	home()
	var poly := ccw(pts)
	paved += _lay_map(poly.duplicate(), lift, key)
	laid.append(poly)

func _ground_flats() -> void:
	# round the flats, from the Calle de Pedro Salinas' pavement up to the pale concrete of the next way in
	var front: Array = [at(99.8, 5.58), at(118.0, 5.58), at(135.0, 5.58)]
	_lay(front + [Vector2(809.2, 557.4), Vector2(808.3, 562.1), Vector2(803.52, 589.55)], "tierra_n4")
	_lay([at(135.0, 5.58), at(145.5, 5.58), Vector2(811.0, 546.9), Vector2(809.2, 557.4)], "cemento_viejo")
	# the verge before the workshop, and its yard of worn cement
	_lay([at(64.0, 5.58), at(76.0, 5.58), at(88.4, 5.58), Vector2(812.2, 604.35), at(83.0, 13.0), at(71.0, 11.4), at(64.0, 9.0)], "tierra_n4")
	_lay([at(71.0, 11.4), at(83.0, 13.0), Vector2(812.2, 604.35), Vector2(803.3, 600.95), Vector2(800.3, 608.7), SHOP[0], SHOP[1]], "cemento_viejo")
	for p: PackedVector2Array in laid:
		_no_furniture(p.duplicate())
	_shelf([Vector2(811.0, 546.9), Vector2(809.2, 557.4), Vector2(808.3, 562.1)], Vector2(-1.0, -0.16))
	_shelf([at(145.5, 5.58), Vector2(811.0, 546.9)], Vector2(0.16, -1.0))

func _ground_canes() -> void:
	var inner: Array = []
	var outer: Array = []
	for i in 9:
		var s := 63.5 + i * 9.5
		if s > 86.0 and s < 99.0:                 # (the zebra crossing)
			s = 86.0 if i == 2 else 99.0
		inner.append(at(s, -5.58))
		outer.append(at(s, -8.3))
	var back := outer.duplicate()
	back.reverse()
	_lay(inner + back, "arcen")
	for q: Vector2 in [Vector2(63.5, 83.0), Vector2(103.0, 139.5)]:           # (between them the crossing keeps its sign: senales_urbanas.gd)
		_no_furniture(ccw([at(q.x, -5.58), at(q.y, -5.58), at(q.y, -8.3), at(q.x, -8.3)]))
	_shelf(outer, Vector2(0.98, 0.18))

func _ground_north() -> void:
	# west, the lane of old asphalt beside the road; east, the earth where the lorries stop before the walls
	var a: Array = []
	var b: Array = []
	for i in 7:
		a.append(at(145.6 + i * 9.0, 9.2))
		b.append(at(145.6 + i * 9.0, 14.0))
	var back := b.duplicate()
	back.reverse()
	_lay(a + back, "asfalto_viejo")
	_shelf(a, Vector2(0.98, 0.18))
	_shelf(b, Vector2(-0.98, -0.18))
	var road: Array = []
	for i in 9:
		road.append(at(146.0 + i * 10.5, -7.75))
	var far: Array = [Vector2(872.8, 466.0), Vector2(871.0, 482.0), Vector2(866.0, 527.0), Vector2(858.0, 543.0)]
	_lay(road + far, "tierra_n4")
	_shelf(far + [road[0]], Vector2(0.98, 0.18))

## from the edge of what is laid down to the field, drawn 0.18 m under the ground you walk on
func _shelf(line: Array, out: Vector2) -> void:
	home()
	for i in range(1, line.size()):
		var a: Vector2 = line[i - 1]
		var b: Vector2 = line[i]
		var n := maxi(1, roundi(a.distance_to(b) / 2.5))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			tri(MapData.at(p, 0.02), MapData.at(q, 0.02), MapData.at(q + out * 0.9, -0.24), "arcen", Vector3.UP)
			tri(MapData.at(p, 0.02), MapData.at(q + out * 0.9, -0.24), MapData.at(p + out * 0.9, -0.24), "arcen", Vector3.UP)

# ---------------- the flats ----------------
## a window with its white frame and its blind down to `shut` of it, on a face `z` out
func _win(x: float, y: float, w: float, h: float, shut: float, z := 0.0, bars := false) -> void:
	box(x - 0.09, y - 0.09, z, w + 0.18, h + 0.18, 0.03, 0xb98f76)
	box(x - 0.13, y - 0.15, z, w + 0.26, 0.07, 0.1, 0xc9a58d)
	box(x, y, z + 0.01, w, h, 0.035, 0xf1f1ec)
	var half := (w - 0.15) / 2.0
	for k in 2:
		box(x + 0.05 + k * (half + 0.05), y + 0.06, z + 0.02, half, h - 0.12, 0.034, 0x2d3a46)
	if shut > 0.0:
		box(x + 0.03, y + h * (1.0 - shut), z + 0.03, w - 0.06, h * shut - 0.02, 0.036, 0xf4f3ee)
	if bars:
		for k in roundi(w / 0.17) + 1:
			box(x + (w - 0.025) * k / roundi(w / 0.17), y - 0.04, z + 0.12, 0.025, h + 0.08, 0.025, 0x2c2c2e)
		for yy: float in [y + 0.05, y + h - 0.08]:
			box(x - 0.03, yy, z + 0.1, w + 0.06, 0.035, 0.025, 0x2c2c2e)

## the top of the brick wall there: casas.gd gives this side the end of a two-slope roof
static func _crest(x: float) -> float:
	return lerpf(EAVE, -0.1, x / 6.6) if x < 6.6 else lerpf(-0.1, EAVE, (x - 6.6) / 21.3)

func _flats() -> void:
	var ln := face(FLATS_A, FLATS_B)
	pieces += 1
	# the third floor stands out over the others, but for two recesses
	for q: Array in [[0.3, 4.7], [6.4, 21.7], [24.7, ln - 0.15]]:
		box(q[0], -5.2, 0.0, q[1] - q[0], 5.2 + EAVE - 0.2, 0.42, "ladrillo_piso")
		box(q[0] - 0.03, -5.28, 0.0, q[1] - q[0] + 0.06, 0.09, 0.46, 0xb08067)
	# [x, width, y of its sill, height, blind, bars]
	for w: Array in [[1.6, 2.5, 0.55], [6.95, 1.15, 0.6], [8.4, 1.75, 0.8], [12.8, 1.2, 1.0], [14.9, 1.1, 1.0], [18.1, 1.5, 0.0], [20.3, 0.85, 0.0], [25.3, 1.85, 0.35]]:
		_win(w[0], -4.0, w[1], 1.35, w[2], 0.42)
	_win(23.0, -4.0, 0.95, 1.3, 1.0)
	for w: Array in [[1.35, 3.3, 0.6], [6.95, 1.15, 0.7], [8.4, 1.75, 0.5], [12.8, 1.2, 1.0], [14.9, 1.1, 1.0], [18.0, 1.5, 0.0], [20.3, 0.9, 0.3], [23.1, 0.95, 1.0], [25.0, 2.4, 0.9]]:
		_win(w[0], -6.95, w[1], 1.35, w[2])
	for w: Array in [[4.6, 1.5, 0.3], [8.1, 1.95, 0.5], [12.6, 1.5, 0.3], [14.5, 1.6, 0.6], [18.0, 1.65, 0.5], [20.3, 1.15, 0.0], [23.4, 1.1, 0.0], [25.0, 2.4, 0.3]]:
		_win(w[0], -9.45, w[1], 1.15, w[2], 0.0, true)
	# the white shutter at the corner
	box(0.8, -11.45, 0.0, 3.0, 2.85, 0.05, 0xb98f76)
	box(0.9, -11.45, 0.02, 2.8, 2.75, 0.05, 0xecebe6)
	for k in 13:
		box(0.93, -11.2 + k * 0.2, 0.05, 2.74, 0.02, 0.03, 0xd2d1cb)
	for q: Vector2 in [Vector2(5.0, -4.15), Vector2(5.4, -7.6)]:                 # two air conditioners
		box(q.x, q.y + 0.9, 0.0, 0.85, 0.6, 0.34, 0xe8e8e2)
		box(q.x + 0.12, q.y + 0.98, 0.335, 0.44, 0.44, 0.02, 0x55585a)
	# the eaves all along and the end of the roof
	box(-0.15, EAVE - 0.2, 0.0, ln + 0.3, 0.12, 0.98, 0xd9cdb8)
	box(-0.15, EAVE - 0.1, 0.9, ln + 0.3, 0.1, 0.1, 0xb77a55)
	var xs := [-0.15, 3.0, 6.6, 12.0, 18.0, 23.0, ln + 0.15]
	for i in range(1, xs.size()):
		var x0: float = xs[i - 1]
		var x1: float = xs[i]
		roof([Vector3(x0, _crest(maxf(x0, 0.0)) + 0.12, -0.12), Vector3(x1, _crest(minf(x1, ln)) + 0.12, -0.12), Vector3(x1, EAVE - 0.02, 1.02), Vector3(x0, EAVE - 0.02, 1.02)])
	for x: float in [11.2, 17.1, 22.6]:           # its three dormers
		var y := _crest(x) - 0.35
		var low := maxf(y - 0.6, EAVE + 0.02)
		box(x - 0.6, low, -1.5, 1.2, y + 0.85 - low, 2.05, "ladrillo_piso")
		box(x - 0.42, y + 0.02, 0.55, 0.84, 0.62, 0.03, 0xf1f1ec)
		for k in 2:
			box(x - 0.36 + k * 0.38, y + 0.08, 0.57, 0.33, 0.5, 0.025, 0x2d3a46)
		tri(Vector3(x - 0.6, y + 0.85, 0.55), Vector3(x + 0.6, y + 0.85, 0.55), Vector3(x, y + 1.2, 0.55), "ladrillo_piso", Vector3(0, 0, 1))
		for s: float in [-1.0, 1.0]:
			roof([Vector3(x, y + 1.27, -1.7), Vector3(x, y + 1.27, 0.72), Vector3(x + s * 0.78, y + 0.78, 0.72), Vector3(x + s * 0.78, y + 0.78, -1.7)])
	box(8.2, -1.2, -1.9, 0.75, 2.5, 0.75, "ladrillo_piso")
	box(8.12, 1.3, -1.98, 0.91, 0.08, 0.91, 0xb08067)
	runs.append([FLATS_A, FLATS_B])
	home()

# ---------------- the workshop ----------------
func _workshop() -> void:
	home()
	var top := _h(SHOP[0]) + 4.75
	_walls_under(SHOP, "ocre", func(_q: Vector2) -> float: return top)
	var ln := face(SHOP[1], SHOP[0])
	var y := _span(SHOP[1], SHOP[0])
	box(-0.05, top - 0.28, 0.0, ln + 0.1, 0.36, 0.09, 0x8f7a58)
	box(0.0, y.x - 0.4, 0.0, ln, 0.75, 0.035, 0x9a7a5a)
	box(1.7, y.x - 0.1, 0.0, 3.3, 3.35, 0.05, 0x8a6a3c)
	box(1.85, y.x - 0.1, 0.02, 3.0, 3.15, 0.05, 0xecebe6)
	for k in 14:
		box(1.88, y.x + 0.2 + k * 0.2, 0.05, 2.94, 0.02, 0.03, 0xd2d1cb)
	box(7.6, y.x + 1.25, 0.0, 2.3, 1.5, 0.05, 0xf1f1ec)
	for k in 2:
		box(7.7 + k * 1.1, y.x + 1.35, 0.03, 1.0, 1.3, 0.035, 0x2d3a46)
	for k in 14:
		box(7.65 + k * 0.17, y.x + 1.25, 0.11, 0.025, 1.5, 0.025, 0x4a4a48)
	home()
	var mid: Vector2 = ((SHOP[0] as Vector2) + SHOP[1] + SHOP[2] + SHOP[3]) / 4.0
	var u: Vector2 = (SHOP[1] - SHOP[0]).normalized()
	solid(Vector3(mid.x, y.x + 2.3, mid.y), Vector3(ln - 0.1, 7.0, 13.4), -atan2(u.y, u.x))
	runs.append([SHOP[1], SHOP[0]])

## the yard: a mesh fence with its gateway open, and its trees along the verge
func _yard() -> void:
	home()
	var corner := at(71.0, 11.4)
	_fence(SHOP[1] + Vector2(0.4, 0.0), corner, 0.18, 1.6, 0xb3ada0, 0xb9bbb6)
	_fence(corner, at(74.0, 11.8), 0.18, 1.6, 0xb3ada0, 0xb9bbb6)
	_fence(at(79.0, 12.47), at(83.0, 13.0), 0.18, 1.6, 0xb3ada0, 0xb9bbb6)
	var ln := face(at(79.0, 12.47), at(79.0, 12.47) + Vector2(-0.94, 0.34) * 2.3)       # the leaf of the gate, folded in
	var y := _h(at(79.0, 12.47))
	for yy: float in [0.12, 0.95, 1.75]:
		box(0.0, y + yy, -0.02, ln, 0.05, 0.05, 0xb9bbb6)
	for k in 9:
		box(ln * k / 8.0 - 0.015, y + 0.12, -0.012, 0.03, 1.66, 0.03, 0xb9bbb6)
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 822
	for q: Array in [[84.0, 14.2, 1.5], [86.2, 14.9, 1.75], [84.9, 16.6, 1.6]]:
		var p := at(q[0], q[1])
		var g := _h(p)
		var r: float = q[2]
		drum(Vector3(p.x, g - 0.1, p.y), 0.14, 0.1, 1.5, 0x6b5744, 7)
		for i in 5:
			var a := i * TAU / 5.0 + rng.randf()
			var d := Vector2(cos(a), sin(a)) * r * (0.0 if i == 0 else 0.55)
			ball(Vector3(p.x + d.x, g + 1.3 + r * (1.0 if i == 0 else rng.randf_range(0.35, 0.8)), p.y + d.y), r * (0.95 if i == 0 else rng.randf_range(0.55, 0.75)), "hoja_n4" if i % 3 else "hoja_n4b", 0.95, 9, 6)
		solid(Vector3(p.x, g + 0.9, p.y), Vector3(0.35, 2.0, 0.35))
		feet.append(p)
	# what stands about the yard: a skip and two pallets of tiles
	var o := at(82.0, 19.0)
	_xf = Transform3D(Basis(Vector3.UP, 0.35), MapData.at(o))
	box(-1.5, 0.12, -0.8, 3.0, 1.1, 1.6, 0x3f6fa5)
	box(-1.56, 1.16, -0.86, 3.12, 0.1, 1.72, 0x355f8f)
	box(-1.4, 1.2, -0.7, 2.8, 0.09, 1.4, 0x8d7f6b)
	solid(_xf * Vector3(0, 0.65, 0), Vector3(3.0, 1.4, 1.6), 0.35)
	home()
	for s: float in [66.6, 69.2]:
		var p := at(s, 14.0 + (s - 66.6) * 2.2)
		trees_put.append([p.x, p.y, 3, 1.05, s])

## the white posts and their tube, from where vista_alegre.gd leaves them up to the yard
func _rail() -> void:
	home()
	var n := 5
	var prev := Vector3.ZERO
	for i in n:
		var p := at(57.3, 8.32).lerp(at(70.6, 11.1), float(i) / (n - 1))
		var y := _h(p)
		if i > 0:                                  # (the first one is already there)
			_xf = Transform3D(Basis(Vector3.UP, -0.18 + PI / 4.0), Vector3(p.x, y, p.y))
			drum(Vector3(0, -0.2, 0), 0.27, 0.42, 0.83, 0xded7c6, 4)
			_xf = Transform3D(Basis(Vector3.UP, -0.18), Vector3(p.x, y, p.y))
			box(-0.31, 0.62, -0.31, 0.62, 0.055, 0.62, 0xf0ede2)
			home()
			bar(prev, Vector3(p.x, y + 0.74, p.y), 0.1, 0.1, 0xd7d8ce)
			var m := (prev + Vector3(p.x, y + 0.74, p.y)) / 2.0
			var d := Vector2(p.x - prev.x, p.y - prev.z)
			solid(Vector3(m.x, m.y - 0.3, m.z), Vector3(d.length() + 0.3, 1.0, 0.4), -atan2(d.y, d.x))
			feet.append(p)
		prev = Vector3(p.x, y + 0.74, p.y)

# ---------------- across the road ----------------
func _canes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	pieces += 1
	for i in 300:
		var s := rng.randf_range(100.5, 127.0)
		var p := at(s, -rng.randf_range(8.6, 11.6 if s < 122.0 else 10.4))
		var foot := MapData.at(p, -0.2)
		var tall := rng.randf_range(2.3, 3.7) * (0.75 if s > 123.0 or s < 102.5 else 1.0)
		var hex: int = [0x6f8a45, 0x86994d, 0x5f7a3d, 0xa39c5c][rng.randi() % 4]
		for k in 5:
			var t := rng.randf() * TAU
			var d := Vector3(cos(t), 0.0, sin(t))
			var w := Vector3(-d.z, 0.0, d.x) * 0.13
			var o := foot + d * rng.randf_range(0.05, 0.4)
			var mid := o + d * 0.22 + Vector3.UP * tall * 0.62
			var tip := o + d * rng.randf_range(0.5, 1.0) + Vector3.UP * tall * rng.randf_range(0.85, 1.05)
			var n := (d + Vector3.UP * 0.6).normalized()
			tri(o - w * 0.7, o + w * 0.7, mid + w, hex, n)
			tri(o - w * 0.7, mid + w, mid - w, hex, n)
			tri(mid - w, mid + w, tip, hex, n)
			tri(mid + w, mid - w, tip, hex, n)

func _verge_weeds() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 405
	var s := 64.0
	while s < 139.0:
		if s < 86.5 or s > 98.5:
			_tuft(at(s, -rng.randf_range(7.3, 9.0)), rng.randf_range(0.2, 0.6), rng)
		s += rng.randf_range(0.35, 1.0)

## a lattice mast of the power line (or a concrete one), its crossarm and what hangs from it
func _pylon(p: Vector2, tall: float, lattice: bool) -> void:
	home()
	var y := _h(p)
	var turn := 1.38
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	if lattice:
		var hex := 0x8d7a6c
		var n := roundi(tall / 1.5)
		for i in n:
			var y0 := tall * i / n
			var y1 := tall * (i + 1) / n
			var r0 := lerpf(0.55, 0.17, float(i) / n)
			var r1 := lerpf(0.55, 0.17, float(i + 1) / n)
			for k in 4:
				var c0 := Vector2(1, 1).rotated(k * TAU / 4.0)
				var c1 := Vector2(1, 1).rotated((k + 1) * TAU / 4.0)
				bar(Vector3(c0.x * r0, y0 - (0.4 if i == 0 else 0.0), c0.y * r0), Vector3(c0.x * r1, y1, c0.y * r1), 0.07, 0.07, hex)
				var from := c0 if (i + k) % 2 else c1
				var to := c1 if (i + k) % 2 else c0
				bar(Vector3(from.x * r0, y0, from.y * r0), Vector3(to.x * r1, y1, to.y * r1), 0.04, 0.04, hex)
		cbox(Vector3(0.62, 1.1, 0), Vector3(0.45, 1.1, 0.6), 0xa9b1b4)
		solid(Vector3(p.x, y + tall / 2.0, p.y), Vector3(1.05, tall, 1.05), turn)
	else:
		drum(Vector3(0, -0.3, 0), 0.2, 0.12, tall + 0.3, 0xcac5b9, 8)
		solid(Vector3(p.x, y + tall / 2.0, p.y), Vector3(0.4, tall, 0.4), turn)
	box(-0.05, tall - 0.55, -1.05, 0.1, 0.1, 2.1, 0x7d746b)
	for z: float in [-0.95, 0.95]:
		drum(Vector3(0, tall - 0.45, z), 0.07, 0.05, 0.22, 0x9aa7a4, 6)
	poles.append([_xf * Vector3(0, tall - 0.22, -0.95), _xf * Vector3(0, tall - 0.22, 0.95)])
	home()
	feet.append(p)

# ---------------- the neighbours' cars ----------------
## As in polideportivo.gd's car park: they come and go where you are not looking, more of them at night
static func cars_wanted(hour: float) -> int:
	return 3 if hour >= 9.0 and hour < 19.0 else 5

## (what explanadas_n4.gd answers its own way)
func has_cars() -> bool:
	return parte == "pisos"

func makes() -> Array:
	return MAKES

func bays() -> int:
	return BAYS.size()

func wanted(hour: float) -> int:
	return cars_wanted(hour)

func bay(i: int, kind: String) -> Array:
	var u := (FLATS_B - FLATS_A).normalized()
	var out := Vector2(-u.y, u.x)
	if out.dot(at(110.0, 0.0) - FLATS_A) < 0.0:
		out = -out
	return [FLATS_A + u * float(BAYS[i]) + out * (0.9 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-out.x, -out.y)]

func _tend_cars(G, now := false) -> void:
	if G.get("player") == null or not ("cars" in G):
		return
	parked = parked.filter(func(e): return is_instance_valid(e["car"]) and e["car"] != G.in_car and e["car"].p.distance_to(e["at"]) < 3.0)
	var want := wanted(float(G.clock))
	if parked.size() < want:
		var free: Array = []
		for i in bays():
			var q: Vector2 = bay(i, "z15")[0]
			if not G.cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(q) < 2.4):
				free.append(i)
		if free.is_empty():
			return
		var kind: String = makes().pick_random()
		var place := bay(free.pick_random(), kind)
		if not now and (G.player.p.distance_to(place[0]) < UNSEEN or G.sees(place[0])):
			return
		var c = CarS.new()
		G.add_child(c)
		c.setup(kind, 0, place[0], place[1])
		c.park()
		G.cars.append(c)
		parked.append({"car": c, "at": place[0]})
	elif parked.size() > want:
		for e: Dictionary in parked:
			var c = e["car"]
			if now or (G.player.p.distance_to(c.p) > UNSEEN and not G.sees(c.p)):
				G.cars.erase(c)
				c.queue_free()
				parked.erase(e)
				return

## (the self-test and the pictures: the forecourt as it should be by now)
func settle_cars(G) -> void:
	for i in 12:
		_tend_cars(G, true)

func _process(delta: float) -> void:
	if W == null or not has_cars():
		return
	_cars_t -= delta
	if _cars_t <= 0.0:
		_cars_t = 1.0
		var game = W.get_parent()
		if game != null and "clock" in game:
			_tend_cars(game)


## Preserve the original split between the walkable surface and the scenery.
## The caller still installs the lamps, trees and paths after both passes.
func _build_street_shell(with_floor := true) -> void:
	var cache = load("res://scripts/sitios_cache.gd")
	cache.street(self, _make_street_shell.bind(with_floor))

func _make_street_shell(with_floor: bool) -> void:
	if with_floor:
		call("_suelo_" + parte)
		_commit()
		_street_paving = get_child_count()
		_register_street_floor()
	call("_obra_" + parte)
	home()
	_commit()

func _register_street_floor() -> void:
	for i in _street_paving:
		var c := get_child(i)
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
