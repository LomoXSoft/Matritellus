extends "res://scripts/ortega.gd"
## The empty streets of the Curtidores estate, south of its first row of naves (fourth tour with Street View, the seventh
## place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras Sistemas graba el tráiler»). The map had four bare
## roads over the field. From Street View (November 2024) and today's aerial: along both kerbs a strip of concrete to
## park on, level with the asphalt; behind it the pavement of grey slabs with its raised kerb; the tall lamps, by turns on
## one side and the other; the white transformer huts, the meter boxes, the crossings with their blue signs, the broken
## lines at the edges and the arrows. No nave was ever built on these plots: they stay as bare earth.
## The floors' outlines are curtidores_trazo.gd's (tools/curtidores_traza.py). The naves and their yards on the north
## street are Texturas's (casas_calles.gd cur_*, curtidores.gd): none is moved, and nothing is laid north of them.

const TrazoPn := preload("res://scripts/curtidores_trazo.gd")
const PARTES_PN := ["a", "b", "c", "s"]
const FRANJA := 0.015                                 # the concrete, over the asphalt
const RAYA_PN := 0xf1eee4
const RAYA_ALTO := 0.02
const OLIVO_FUERA := Vector2(592.8, -1631.6)        # the first olive of the grove to the east: the map has it on the new pavement
const VALLADO := 8.35                                 # the meter boxes, out from the middle, behind the pavement
const MASTIL := 6.45                                  # the lamps' feet
# [metres down the street...], + west of a, b, c and south of s, - the other side
const FAROLAS_PN := {
	"a": [54, 92, 134, 174, 212, -74, -108, -146, -198],
	"b": [58, 96, 138, 176, 212, 256, -78, -112, -146, -188],
	"c": [58, 94, 132, 176, 204, -76, -110, -148, -190],
	"s": [-44, -86, -146, -186, -240, -278, 68, 106, 146, 186, 258, 300]}
const ARMARIOS := {
	"a": [68, 106, 152, 194, -58, -94, -142, -170, -206],
	"b": [70, 108, 150, 192, -62, -98, -136, -174, -206],
	"c": [72, 108, 146, 190, -60, -98, -134, -172, -200],
	"s": [-62, -98, -160, -200, -252, 84, 124, 164, 200]}
const CASETAS := [["a", -123.5], ["a", -185.6], ["b", -159.7], ["c", 160.5], ["c", 52.0], ["s", 50.7]]
## the crossings painted here: [street, metres]. (Those at the junctions' mouths are pasos_cebra.gd's.) Each one is
## centred on a dash of the street's middle line, which so lies whole under its middle bar
const PASOS_PN := [["a", 119.73], ["b", 122.05], ["c", 118.94], ["c", 213.94], ["s", 54.99], ["s", 289.22]]
## the mouths, for their stop lines, arrows and signs: [street, metres of the crossing, the way you come, +1 onwards]
const BOCAS := [["a", 229.7, 1], ["s", 121.5, 1], ["s", 130.7, -1], ["s", 216.6, 1], ["s", 225.8, -1], ["b", 230.4, 1], ["b", 239.6, -1]]
## the broken edge lines and the joints of the concrete: [from, to, side]
const ORILLAS := {
	"a": [[48, 222, 1], [48, 222, -1]],
	"b": [[50, 223, 1], [50, 223, -1], [248, 272, 1], [248, 272, -1]],
	"c": [[48, 226, 1], [48, 226, -1]],
	"s": [[38, 114, -1], [138, 209, -1], [233, 302, -1], [38, 209, 1], [233, 302, 1]]}

## the spot `s` metres down a street and `d` out from its middle (+ on the right hand as you go down it)
static func pn(via: String, s: float, d := 0.0) -> Vector2:
	var l: Array = TrazoPn.VIAS[via]
	var left := s
	for i in l.size() - 1:
		var a: Vector2 = l[i]
		var b: Vector2 = l[i + 1]
		var ln := a.distance_to(b)
		if left <= ln or i == l.size() - 2:
			var u := (b - a) / ln
			return a + u * left + Vector2(-u.y, u.x) * d
		left -= ln
	return Vector2.ZERO

static func rumbo_pn(via: String, s: float) -> Vector2:
	return (pn(via, s + 0.25) - pn(via, s - 0.25)).normalized()

static func largo_pn(via: String) -> float:
	var l: Array = TrazoPn.VIAS[via]
	var out := 0.0
	for i in l.size() - 1:
		out += (l[i] as Vector2).distance_to(l[i + 1])
	return out

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_PN:
		var place = load("res://scripts/curtidores_calles.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "CurtidoresCalles_" + which
	what = "the empty streets of the Curtidores estate, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["franja"] = W._tmat(0xd3cdbf, "asphalt", 3.4)
	_mats["losas"] = W._tmat(0xcfcbc1, "pavement", 1.6)
	_mats["arcen"] = W._tmat(0xb89c72, "tierra", 1.6)
	_mats["broza"] = W._tmat(0x8c7c66, "leaf", 1.2)
	for via: String in TrazoPn.VIAS:                       # (all four: a lamp by a corner looks at the nearest)
		var l: Array = TrazoPn.VIAS[via]
		for i in l.size() - 1:
			lane.append([l[i], l[i + 1], 3.75])
	if parte == "c":
		for i in W.tree_info.size():
			var t: Dictionary = W.tree_info[i]
			if not t["down"] and t.has("tm") and (t["p"] as Vector2).distance_to(OLIVO_FUERA) < 0.5:
				W.fell_tree(i)
	# the concrete, which people stand on: no deck of its own, so it is told to the map as the houses' slabs are
	for q: Array in TrazoPn.FRANJAS:
		if q[0] == parte:
			var ring := pts(q[1])
			_lay(Array(ring), "franja", FRANJA)
			W.street_plots.append({"id": "curtidores_franja", "cleared": ccw(Array(ring))})
	home()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	for q: Array in TrazoPn.ACERAS:
		if q[0] == parte:
			var ring := pts(q[1])
			W.street_plots.append({"id": "curtidores_acera", "cleared": ccw(Array(ring))})
			_anden(ring.duplicate(), ALZA, "losas")
	_puntas()
	_pintura()
	for c: Array in CASETAS:
		if c[0] == parte:
			_caseta(c[1])
	for s in ARMARIOS[parte]:
		_armario(absf(s), signf(s))
	home()
	_commit()
	for s in FAROLAS_PN[parte]:
		_lamp(pn(parte, absf(s), MASTIL * signf(s)))
		home()
		_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))

# ---------------- the floors' ends and the paint ----------------
func _puntas() -> void:
	home()
	for q: Array in TrazoPn.PUNTAS:
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		if _via_de((a + b) / 2.0) == parte:
			_falda(a, b, Vector2(q[4], q[5]) * 0.8, FRANJA, -0.24, "arcen")

## the street a spot is by
static func _via_de(p: Vector2) -> String:
	var best := INF
	var out := ""
	for via: String in TrazoPn.VIAS:
		var l: Array = TrazoPn.VIAS[via]
		for i in l.size() - 1:
			var d := Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1]).distance_to(p)
			if d < best:
				best = d
				out = via
	return out

func _tira(s0: float, d0: float, s1: float, d1: float, wide: float, key, lift := RAYA_ALTO) -> void:
	var a := pn(parte, s0, d0)
	var b := pn(parte, s1, d1)
	var n := (b - a).normalized().orthogonal() * wide / 2.0
	paved += _lay_map(ccw([a + n, b + n, b - n, a - n]), lift, key)

## whether a stretch of the edge line falls on a crossing of its street
func _en_paso(s: float, room: float) -> bool:
	for z: Array in PASOS_PN:
		if z[0] == parte and absf(float(z[1]) - s) < room:
			return true
	return false

func _pintura() -> void:
	home()
	for t: Array in ORILLAS[parte]:
		var k: float = t[2]
		var s: float = t[0]
		while s + 1.5 <= float(t[1]):                      # the broken line where the concrete begins
			if not _en_paso(s + 0.75, 2.6):
				_tira(s, k * 3.6, s + 1.5, k * 3.6, 0.1, RAYA_PN)
			s += 4.0
		s = float(t[0]) + 3.0
		while s < float(t[1]):                             # the joints of the concrete
			_tira(s, k * 3.82, s, k * 5.9, 0.035, 0x8d887c, FRANJA + 0.01)
			s += 6.0
	for z: Array in PASOS_PN:
		if z[0] == parte:
			for i in 7:                                      # the bars, as pasos_cebra.gd's
				_tira(float(z[1]) - 1.3, i - 3.0, float(z[1]) + 1.3, i - 3.0, 0.5, RAYA_PN)
			for way: float in [1.0, -1.0]:
				_llegada(z[1], way)
	for z: Array in BOCAS:
		if z[0] == parte:
			_llegada(z[1], float(z[2]))

## what you find on coming to a crossing: the arrow, the stop line and the blue sign
func _llegada(at: float, way: float) -> void:
	var stop := at - way * 2.35
	_tira(stop, way * 0.2, stop, way * 3.42, 0.4, RAYA_PN)
	var tip := at - way * 6.6
	var d := way * 1.85
	_tira(tip - way * 3.4, d, tip - way * 1.3, d, 0.16, RAYA_PN)
	paved += _lay_map(ccw([pn(parte, tip, d), pn(parte, tip - way * 1.3, d + 0.36), pn(parte, tip - way * 1.3, d - 0.36)]), RAYA_ALTO, RAYA_PN)
	_senal_paso(pn(parte, at - way * 1.9, way * 6.3), -rumbo_pn(parte, at) * way)

func _senal_paso(p: Vector2, to: Vector2) -> void:
	_street_post(_draw_senal_paso.bind(p,to))

func _draw_senal_paso(p: Vector2, to: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), Vector3(p.x, _h(p) + ALZA, p.y))
	box(-0.03, -0.3, -0.07, 0.06, 3.05, 0.05, 0x9a9d9e)
	box(-0.3, 2.12, -0.02, 0.6, 0.6, 0.02, 0x1f58a8)
	tri(Vector3(-0.23, 2.2, 0.01), Vector3(0.23, 2.2, 0.01), Vector3(0, 2.62, 0.01), 0xf4f3ee, Vector3(0, 0, 1))
	# (somebody walking over the bars)
	box(-0.028, 2.33, 0.012, 0.056, 0.13, 0.006, 0x1d1f22)
	box(-0.075, 2.225, 0.012, 0.045, 0.1, 0.006, 0x1d1f22)
	box(0.03, 2.225, 0.012, 0.045, 0.1, 0.006, 0x1d1f22)
	home()
	solid(MapData.at(p, 1.4), Vector3(0.08, 2.8, 0.08))
	feet.append(p)

# ---------------- what stands along them ----------------
## a hut of the transformers: white panels under a flat lid that stands out, two louvred doors, on its slab
func _caseta(s0: float) -> void:
	var s := absf(s0)
	var k := signf(s0)
	var c := pn(parte, s, k * 9.55)
	var to := -(pn(parte, s, k) - pn(parte, s)).normalized()
	var turn := atan2(to.x, to.y)
	var y := -INF
	for q: Vector2 in [Vector2(-1.9, -1.55), Vector2(1.9, -1.55), Vector2(1.9, 1.55), Vector2(-1.9, 1.55)]:
		y = maxf(y, _h(c + Vector2(to.y, -to.x) * q.x + to * q.y))
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(c.x, y, c.y))
	box(-1.9, -0.9, -1.55, 3.8, 1.0, 3.1, 0xb9b3a5)
	box(-1.5, 0.1, -1.1, 3.0, 2.0, 2.2, 0xe6e4db)
	box(-1.5, 0.1, -1.115, 3.0, 0.16, 2.23, 0xc4c0b4)
	box(-1.68, 2.1, -1.28, 3.36, 0.14, 2.56, 0xd2cfc5)
	for x: float in [-1.28, 0.06]:
		box(x, 0.2, 1.1, 1.22, 1.78, 0.03, 0xb9bdbd)
		for i in 6:
			box(x + 0.12, 0.42 + i * 0.09, 1.13, 0.98, 0.03, 0.012, 0x6f7475)
			box(x + 0.12, 1.32 + i * 0.09, 1.13, 0.98, 0.03, 0.012, 0x6f7475)
		tri(Vector3(x + 0.49, 1.02, 1.142), Vector3(x + 0.73, 1.02, 1.142), Vector3(x + 0.61, 1.23, 1.142), 0xf0c21c, Vector3(0, 0, 1))
	box(-0.02, 1.0, 1.13, 0.04, 0.16, 0.03, 0x4c5052)
	for x: float in [-1.512, 1.5]:                       # the vents of its sides
		for i in 5:
			box(x, 1.5 + i * 0.09, -0.6, 0.012, 0.03, 1.2, 0x8b8f8f)
	home()
	solid(Vector3(c.x, y + 1.05, c.y), Vector3(3.0, 2.3, 2.2), turn)
	solid(Vector3(c.x, y - 0.4, c.y), Vector3(3.8, 1.0, 3.1), turn)
	var side := Vector2(to.y, -to.x)
	for q: Array in [[2.9, 0.2, 0.62], [-2.8, -0.7, 0.75], [3.4, -1.0, 0.5]]:
		var p: Vector2 = c + side * float(q[0]) + to * float(q[1])
		var r: float = q[2]
		var o := MapData.at(p, -0.1)
		ball(o + Vector3(0, r * 0.7, 0), r, "broza", 1.0, 7, 4)
		ball(o + Vector3(r * 0.55, r * 0.5, -r * 0.4), r * 0.7, "broza", 0.9, 6, 4)

## a meter box on its foot of concrete, behind the pavement, its door to the street
func _armario(s: float, k: float) -> void:
	var c := pn(parte, s, k * VALLADO)
	var to := -(pn(parte, s, k) - pn(parte, s)).normalized()
	var turn := atan2(to.x, to.y)
	var y := _h(c) + 0.08
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(c.x, y, c.y))
	box(-0.44, -0.6, -0.21, 0.88, 0.92, 0.42, 0xaeaa9f)
	box(-0.4, 0.32, -0.18, 0.8, 1.12, 0.36, 0xe4e2da)
	box(-0.44, 1.44, -0.21, 0.88, 0.05, 0.42, 0xcac8bf)
	box(-0.005, 0.36, 0.18, 0.012, 1.04, 0.004, 0x8f8d86)
	box(0.05, 0.86, 0.18, 0.05, 0.1, 0.015, 0x55585a)
	home()
	solid(Vector3(c.x, y + 0.5, c.y), Vector3(0.86, 2.0, 0.42), turn)

## the tall lamp of the estate: nine metres, its arm bent out over the road
func _lamp(p: Vector2) -> void:
	var to := Vector2.ZERO
	var near := INF
	for q: Array in lane:
		var c := Geometry2D.get_closest_point_to_segment(p, q[0], q[1])
		if c.distance_to(p) < near:
			near = c.distance_to(p)
			to = c - p
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 95
	mast.position = MapData.at(p, ALZA)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 8.2
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 4.1
	mast.add_child(shaft)
	home()
	cbox(Vector3(0, 0.02, 0), Vector3(0.36, 0.05, 0.36), 0x84888a)
	drum(Vector3.ZERO, 0.11, 0.055, 8.0, 0x9fa3a5, 8)
	var from := Vector3(0, 7.95, 0)
	for i in range(1, 6):                                  # the bend
		var a := i / 5.0 * PI / 2.0 * 0.86
		var q := Vector3(0, 7.95 + sin(a) * 1.0, (1.0 - cos(a)) * 1.7)
		bar(from, q, 0.07, 0.07, 0x9fa3a5)
		from = q
	bar(from, from + Vector3(0, 0.07, 0.55), 0.06, 0.06, 0x9fa3a5)
	var head := from + Vector3(0, 0.07, 0.8)
	cbox(head, Vector3(0.27, 0.12, 0.66), 0x7c8184)
	var pane := Parts.part("box", 0xfff2ca, head + Vector3.DOWN * 0.075, Vector3(0.2, 0.035, 0.5))
	mast.add_child(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.26})
	masts.append(mast)
	feet.append(p)
