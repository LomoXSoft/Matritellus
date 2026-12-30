extends "res://scripts/parcela.gd"
## The trees, shrubs and lamps of the Avenida de la Constitución, from the roundabout of the Tricornios out to the north
## (the user, 23 Dec 2026, on the third place of the tour with Street View: «Y siguiente objetivo»). The avenue was bare
## between the stretches already done by hand (coop.gd's pavement, entradas_norte.gd's «damero» and «isleta»). From the
## IGN's aerial photo and Street View (November 2024): pines along the east pavement; on the west an earth verge with its
## oleanders, some big trees and the street lamps; the block wall round the empty lot of the last side street.
## Each tree goes where the photo has it, set beside the game's own asphalt; where another already stands, it is left out.

const SilosS := preload("res://scripts/silos.gd")
const EDGE := 4.5                     # the avenue's half width
const PINE := 3
const BALL := 0
## [x, z of the photo, side of the street (1 east, -1 west), kind, size, metres from the middle of the street]
const TREES := [
	[-6.8, -650.0, -1, 0, 1.25, 6.0], [-10.8, -680.0, -1, 0, 1.15, 6.0], [7.5, -639.9, 1, 0, 1.1, 6.2], [14.7, -613.0, 1, 0, 1.25, 6.2],
	[0.6, -787.9, 1, 3, 1.35, 5.9], [4.9, -798.8, 1, 3, 1.1, 5.9], [8.6, -825.7, 1, 3, 1.2, 5.9], [18.3, -845.6, 1, 3, 1.2, 5.9], [23.4, -860.8, 1, 3, 1.1, 5.9],
	[27.0, -868.0, 1, 3, 1.2, 5.9], [29.2, -875.4, 1, 0, 0.75, 5.8], [35.0, -891.4, 1, 0, 0.9, 5.8], [46.3, -922.0, 1, 3, 1.0, 5.9],
	[9.6, -864.5, -1, 0, 0.9, 7.2], [14.7, -879.8, -1, 0, 1.3, 7.6], [15.4, -887.0, -1, 0, 1.4, 7.9], [19.0, -896.5, -1, 0, 1.35, 7.6], [18.3, -904.5, -1, 0, 0.9, 7.6],
	[36.5, -929.2, -1, 0, 1.1, 7.2], [40.8, -937.2, -1, 0, 1.5, 7.2],
	[87.1, -1027.0, 1, 3, 1.15, 6.0], [88.6, -1035.9, 1, 3, 1.2, 6.0], [92.2, -1046.0, 1, 3, 1.05, 6.0], [97.3, -1057.0, 1, 3, 1.25, 6.0], [101.6, -1065.7, 1, 3, 1.15, 6.0],
	[83.5, -1053.0, -1, 0, 1.35, 7.6],
	[120.3, -1128.3, 1, 3, 1.1, 6.0], [124.7, -1133.0, 1, 3, 1.2, 6.0], [129.7, -1148.0, 1, 3, 1.2, 6.0], [135.6, -1161.8, 1, 3, 1.15, 6.0], [140.0, -1171.0, 1, 3, 1.1, 6.0],
	[142.1, -1178.5, 1, 3, 1.0, 6.0], [152.3, -1204.7, 1, 3, 1.15, 6.0], [155.9, -1213.4, 1, 3, 1.2, 6.0], [159.6, -1222.0, 1, 3, 1.0, 6.0],
	[180.5, -1287.6, 1, 3, 1.2, 6.0], [185.6, -1294.0, 1, 3, 1.1, 6.0], [189.9, -1299.0, 1, 3, 1.05, 6.0], [191.4, -1309.6, 1, 0, 0.85, 6.0],
	[171.8, -1294.0, -1, 0, 1.0, 7.0], [187.0, -1336.4, -1, 0, 0.65, 6.6], [191.4, -1347.3, -1, 0, 1.55, 7.4],
	[195.0, -1328.4, 1, 3, 1.15, 6.0], [197.9, -1334.0, 1, 3, 1.1, 6.0], [201.6, -1341.0, 1, 3, 1.25, 6.0], [205.0, -1354.0, 1, 3, 1.2, 6.0], [209.5, -1361.9, 1, 3, 1.05, 6.0],
	[214.6, -1375.7, 1, 3, 1.15, 6.0], [217.6, -1386.0, 1, 3, 1.2, 6.0], [221.9, -1394.0, 1, 3, 1.1, 6.0], [227.7, -1408.0, 1, 3, 1.2, 6.0], [229.9, -1420.3, 1, 3, 1.25, 6.0],
	[237.2, -1440.7, 1, 0, 1.05, 6.0], [242.3, -1454.5, 1, 0, 0.8, 6.0], [210.0, -1400.0, -1, 0, 0.8, 7.0],
]
## the west side's earth verge and its oleanders, from one z to another
const VERGES := [[-882.0, -925.0], [-1032.0, -1318.0], [-1414.0, -1460.0]]
## the empty lot's wall of blocks: along the avenue up to the corner, and along the side street
const LOT := [Vector2(184.4, -1279.4), Vector2(195.1, -1308.6), Vector2(258.0, -1294.2)]

var axis: Array = []                  # the avenue, south to north
var trees_put: Array = []
var skipped := 0
var shrubs: Array = []
var masts: Array = []
var hedge: Array = []
var edges: Array = []                 # the outer edge of each verge
var _pavements := 0

func build(world) -> void:
	build_exterior(world)
	finish_exterior()

func bind_avenue() -> void:
	set_meta("weeds_by_ring", true)
	_mats["tierra_avenida"] = W._tmat(0xb39470, "tierra", 2.6)
	_mats["adelfa"] = W._tmat(0x4f7a3c, "leaf", 1.1)
	_mats["adelfa_clara"] = W._tmat(0x6d9248, "leaf", 1.3)
	_mats["bloque"] = Tex.mat("granular_concrete", Color(0.97, 0.93, 0.86))
	for sg in MapData.segs:
		if String(sg.road["n"]) == "Avenida de la Constitución":
			axis.append(sg)

func build_exterior(world) -> void:
	W = world
	name = "AvenidaNorte"
	what = "the north of the Avenida de la Constitución"
	W.add_child(self)
	bind_avenue()
	for q: Array in VERGES:
		_verge(q[0], q[1])
	_commit()
	_pavements = get_child_count()
	for e: PackedVector2Array in edges:
		_slope(e)
	for t: Array in TREES:
		_tree(t)
	_wall_of_lot()
	_median()
	_commit()

func finish_exterior() -> void:
	for i in _pavements:
		var c := get_child(i)
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_lamps()
	home()
	_commit()
	W.add_trees(trees_put)

## the point of the avenue nearest a spot, and the way north there: [point, north]
func _at(p: Vector2) -> Array:
	var best := INF
	var out: Array = []
	for sg in axis:
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, sg.a, sg.b)
		var d := q.distance_to(p)
		if d < best:
			best = d
			var u: Vector2 = (sg.b - sg.a).normalized()
			out = [q, u if u.y < 0.0 else -u]
	return out

## a spot `off` metres from the middle of the avenue on that side (1 east, -1 west), level with `p`
func _beside(p: Vector2, side: int, off: float) -> Vector2:
	var q := _at(p)
	var u: Vector2 = q[1]
	return (q[0] as Vector2) + Vector2(-u.y, u.x) * off * side

## how far a spot is from the walls of the buildings (0 inside one)
static func clear_of_walls(p: Vector2) -> float:
	var best := INF
	for poly in MapData.outlines:
		var n: int = poly.size()
		if n < 3 or absf(poly[0].x - p.x) + absf(poly[0].y - p.y) > 260.0:
			continue
		if Geometry2D.is_point_in_polygon(p, poly):
			return 0.0
		for i in n:
			best = minf(best, Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % n]).distance_to(p))
	return best

func _tree(t: Array) -> void:
	var p := _beside(Vector2(t[0], t[1]), t[2], t[5])
	for off: float in [5.7, 5.5, 6.4, 6.8, 7.3]:       # (where a wall or another street is too near, a little nearer the kerb or further in)
		if _room(p):
			break
		p = _beside(Vector2(t[0], t[1]), t[2], off)
	for o: Dictionary in W.tree_info:
		if (o["p"] as Vector2).distance_to(p) < 4.6:
			skipped += 1
			return
	for plot: Dictionary in W.street_plots:            # (the groves of the hand-made stretches are planted after everything else)
		for o: Array in plot.get("grove", []):
			if Vector2(o[0], o[1]).distance_to(p) < 4.6:
				skipped += 1
				return
	for o: Array in trees_put:
		if Vector2(o[0], o[1]).distance_to(p) < 4.0:
			skipped += 1
			return
	if not _room(p):
		print("AVENIDA NORTE no room for the tree of (%.0f, %.0f)" % [t[0], t[1]])
		skipped += 1
		return
	trees_put.append([p.x, p.y, t[3], t[4], fposmod(p.x * 2.1 + p.y, TAU)])

## the bank from the edge of the verge down to the field, which is drawn 0.18 m under the ground you walk on
func _slope(e: PackedVector2Array) -> void:
	home()
	for i in range(1, e.size()):
		var steps := 3
		for k in steps:
			var a := e[i - 1].lerp(e[i], float(k) / steps)
			var b := e[i - 1].lerp(e[i], float(k + 1) / steps)
			if MapData.road_edge_dist((a + b) / 2.0) < 1.2:
				continue
			var out := _beside(a, -1, 9.5) - _beside(a, -1, 8.6)
			var p0 := MapData.at(a, 0.02)
			var p1 := MapData.at(b, 0.02)
			var q0 := MapData.at(a + out, -0.24)
			var q1 := MapData.at(b + out, -0.24)
			tri(p0, p1, q1, "tierra_avenida", Vector3.UP)
			tri(p0, q1, q0, "tierra_avenida", Vector3.UP)

func _room(p: Vector2) -> bool:
	return MapData.road_edge_dist(p) >= 0.9 and clear_of_walls(p) >= 0.7

## the low hedge of the tongue between the two carriageways, where they part before the roundabout of the Tricornios
func _median() -> void:
	var a := Vector2(9.0, -606.0)
	var b := Vector2(19.6, -578.0)
	for i in 34:
		var p := a.lerp(b, i / 33.0)
		var best := p
		for k in range(-8, 9):                        # (its middle: the spot furthest from both)
			var q := p + Vector2(0.93, -0.35) * k * 0.3
			if MapData.road_edge_dist(q) > MapData.road_edge_dist(best):
				best = q
		var r := minf(0.55, MapData.road_edge_dist(best) - 0.2)
		if r < 0.3:
			continue
		ball(Vector3(best.x, MapData.height(best) + r * 0.75, best.y), r, "adelfa" if i % 3 else "adelfa_clara", 1.0, 7, 4)
		hedge.append(best)

func _verge(z0: float, z1: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9100 + int(-z0)
	var z := z0
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	while z > z1:
		var p: Vector2 = _axis_at(z)
		inner.append(_beside(p, -1, EDGE + 0.06))
		outer.append(_beside(p, -1, 8.6))
		z -= 6.0
	var e: Vector2 = _axis_at(z1)
	inner.append(_beside(e, -1, EDGE + 0.06))
	outer.append(_beside(e, -1, 8.6))
	edges.append(outer)
	for i in range(1, inner.size()):
		if MapData.road_edge_dist((inner[i - 1] + outer[i]) / 2.0) < 1.2:      # (a side street comes out here)
			continue
		paved += _lay_map(ccw([inner[i - 1], inner[i], outer[i], outer[i - 1]]), 0.02, "tierra_avenida")
	z = z0 - 3.0
	while z > z1 + 2.0:
		var s := _beside(_axis_at(z), -1, rng.randf_range(6.5, 7.2))
		var free := MapData.road_edge_dist(s) > 1.4 and clear_of_walls(s) > 1.2
		for t: Array in TREES:
			if int(t[2]) < 0 and _beside(Vector2(t[0], t[1]), -1, t[5]).distance_to(s) < 2.6:
				free = false
		if free and not SilosS.paso_si(s):      # (nor before the gates of the silos' yard and its neighbours)
			_oleander(s, rng.randf_range(0.6, 1.15), rng)
		z -= rng.randf_range(5.0, 12.5)

## where the avenue passes at that z
func _axis_at(z: float) -> Vector2:
	for sg in axis:
		var lo: float = minf(sg.a.y, sg.b.y)
		var hi: float = maxf(sg.a.y, sg.b.y)
		if z >= lo and z <= hi and hi - lo > 0.01 and (sg.a as Vector2).y < -690.0:
			return (sg.a as Vector2).lerp(sg.b, (z - sg.a.y) / (sg.b.y - sg.a.y))
	return Vector2.ZERO

func _oleander(p: Vector2, r: float, rng: RandomNumberGenerator) -> void:
	var y: float = MapData.height(p)
	for i in 3:
		var a := rng.randf() * TAU
		var d := Vector2(cos(a), sin(a)) * r * (0.0 if i == 0 else 0.55)
		var k := r * (1.0 if i == 0 else rng.randf_range(0.55, 0.75))
		ball(Vector3(p.x + d.x, y + k * 0.82, p.y + d.y), k, "adelfa_clara" if i == 2 else "adelfa", 1.05, 8, 5)
	shrubs.append(p)

func _wall_of_lot() -> void:
	for i in range(1, LOT.size()):
		var a: Vector2 = LOT[i - 1]
		var b: Vector2 = LOT[i]
		var n := roundi(a.distance_to(b) / 6.0)
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			var lo := minf(MapData.height(p), MapData.height(q))
			var hi := maxf(MapData.height(p), MapData.height(q))
			var ln := face(q, p)
			box(0.0, lo - 0.4, -0.1, ln, hi + 1.75 - lo + 0.4, 0.2, "bloque")
			box(0.012, lo - 0.42, -0.125, ln - 0.024, hi + 0.35 - lo + 0.42, 0.25, 0xa09a90)
			box(0.012, hi + 1.74, -0.125, ln - 0.024, 0.07, 0.25, 0xaaa396)
			solid(_xf * Vector3(ln / 2.0, (lo + hi + 1.75) / 2.0, 0.0), Vector3(ln, hi + 1.75 - lo + 0.6, 0.25), _xf.basis.get_euler().y)
		home()
		feet.append(a)
		feet.append(b)

## the lamps of the west side: a tall mast with one arm over the street, every forty metres or so
func _lamps() -> void:
	var z := -838.0
	while z > -1462.0:
		for dz: float in [0.0, 4.0, -4.0, 8.0, -8.0]:         # (a few metres either way, clear of the crowns of the trees)
			var c := _axis_at(z + dz)
			var p := _beside(c, -1, 5.75)
			if _lamp_fits(p) and not SilosS.paso_si(p):
				_farola(p, c - p)
				break
		z -= 41.0

func _lamp_fits(p: Vector2) -> bool:
	if MapData.road_edge_dist(p) < 0.9 or clear_of_walls(p) < 0.8:
		return false
	for t: Dictionary in W.tree_info:
		if (t["p"] as Vector2).distance_to(p) < 3.4:
			return false
	for t: Array in trees_put:
		if Vector2(t[0], t[1]).distance_to(p) < 3.4:
			return false
	for plot: Dictionary in W.street_plots:
		for t: Array in plot.get("grove", []):
			if Vector2(t[0], t[1]).distance_to(p) < 3.4:
				return false
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 14.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 14.0:
			return false
	for q: Vector2 in shrubs:
		if q.distance_to(p) < 1.3:
			return false
	return true

func _farola(p: Vector2, to: Vector2) -> void:
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = MapData.at(p)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 7.4
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 3.7
	mast.add_child(shaft)
	home()
	drum(Vector3.ZERO, 0.17, 0.13, 0.5, 0x9a9d9e, 8)
	drum(Vector3.UP * 0.48, 0.09, 0.055, 6.9, 0x9a9d9e, 8)
	bar(Vector3(0, 7.3, 0), Vector3(0, 7.85, 0.55), 0.06, 0.06, 0x9a9d9e)
	bar(Vector3(0, 7.84, 0.53), Vector3(0, 8.0, 1.5), 0.06, 0.06, 0x9a9d9e)
	cbox(Vector3(0, 8.0, 1.75), Vector3(0.24, 0.12, 0.62), 0x70757a)
	var pane := Parts.part("box", 0xfff2ca, Vector3(0, 7.925, 1.75), Vector3(0.18, 0.035, 0.5))
	mast.add_child(pane)
	_commit_merged(mast)
	# the light is the lamp's head, out on its arm (the user, 24 Dec 2026: «La luz de las farolas no viene de las bombillas»)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.28})
	masts.append(mast)
	feet.append(p)
