extends "res://scripts/parcela.gd"
## The boulevard of the Calle de Santa Ana, from the Fray Petronilo to the Ruiseñor (Street View and the aerial photo,
## November 2024): the low median of pale kerbs, brick setts and strips of artificial grass between the two ways, its
## lamps of two arms every eighteen metres and a half, and the rows of clipped trees along the chequered pavements.
## salida_santa_ana.gd goes on from here to the roundabout. The median is a step of 14 cm with sloping sides: a car
## driven over it bumps and goes on, as in the street; it is broken at the crossings and at the side streets.
## The street, its two lines and the traffic are the map's own: nothing is narrowed.

const OFF := -0.9                  # the median from the middle of the two lines (north is less), as where it goes on east
const HALF := 0.75
const TOP := 0.13
const KERB := 0.155
const KERB_W := 0.15
const AvenidaNorteS := preload("res://scripts/avenida_norte.gd")
# the map's two lines, west to east
const NORTE := [Vector2(498.3, 158.1), Vector2(513.2, 157.8), Vector2(555.8, 166.2), Vector2(647.3, 184.1), Vector2(798.4, 215.4), Vector2(837.2, 223.7)]
const SUR := [Vector2(498.3, 158.1), Vector2(511.4, 165.4), Vector2(553.2, 173.4), Vector2(646.1, 191.2), Vector2(688.0, 199.7), Vector2(797.4, 220.3), Vector2(833.4, 228.7)]
# from x to x: the median, and the grass in it
const TRAMOS := [[516.0, 547.0], [562.0, 641.5], [661.0, 783.0]]
const CESPED := [[516.6, 522.7], [532.1, 538.0], [570.0, 578.6], [590.5, 597.2], [609.7, 616.4], [628.4, 635.3], [667.4, 674.6], [686.2, 692.9], [705.0, 711.6],
	[723.1, 729.4], [741.6, 748.6], [759.0, 765.4], [777.3, 782.4]]
const FAROLAS := [527.5, 545.6, 564.0, 583.4, 602.7, 621.5, 639.2, 662.0, 680.4, 699.0, 717.2, 735.4, 753.6, 771.8]
# the trees: x, how wide the crown is (metres), as the aerial photo has them
const ARBOLES_N := [Vector2(508.8, 2.7), Vector2(513.9, 3.2), Vector2(517.6, 1.5), Vector2(520.8, 1.9), Vector2(525.1, 2.4), Vector2(563.9, 2.9), Vector2(568.0, 1.5), Vector2(576.1, 1.5), Vector2(579.4, 1.5), Vector2(584.3, 3.1), Vector2(588.5, 1.9), Vector2(600.0, 2.4), Vector2(607.1, 1.5), Vector2(610.4, 1.7), Vector2(612.1, 1.7), Vector2(615.2, 1.5), Vector2(618.7, 1.6), Vector2(630.4, 1.6), Vector2(641.7, 1.7), Vector2(659.1, 2.7), Vector2(663.0, 1.5), Vector2(666.7, 1.5), Vector2(670.8, 2.4), Vector2(675.0, 1.5), Vector2(678.8, 1.8), Vector2(683.6, 2.1), Vector2(688.1, 2.4), Vector2(692.0, 1.8), Vector2(700.2, 2.1), Vector2(703.9, 2.3), Vector2(708.9, 1.8), Vector2(712.3, 1.5), Vector2(716.0, 1.5), Vector2(719.6, 2.9), Vector2(724.4, 1.5), Vector2(728.0, 1.9), Vector2(732.0, 1.5), Vector2(735.9, 1.5), Vector2(743.8, 1.5), Vector2(747.6, 1.7), Vector2(751.0, 1.5), Vector2(756.3, 3.4), Vector2(759.9, 1.5), Vector2(763.2, 1.5), Vector2(767.5, 2.0), Vector2(771.3, 1.5), Vector2(775.6, 1.5), Vector2(782.6, 1.9), Vector2(786.9, 2.2), Vector2(791.6, 2.3)]
const ARBOLES_S := [Vector2(558.0, 2.3), Vector2(562.4, 3.3), Vector2(570.2, 1.8), Vector2(583.5, 1.5), Vector2(588.3, 2.3), Vector2(592.2, 1.8), Vector2(598.6, 2.1), Vector2(606.4, 1.6), Vector2(611.2, 3.3), Vector2(621.9, 2.9), Vector2(629.3, 2.3), Vector2(643.4, 1.9), Vector2(653.6, 1.8), Vector2(657.5, 2.1), Vector2(661.9, 2.3), Vector2(750.2, 2.5), Vector2(766.8, 1.5), Vector2(772.9, 4.3)]

var masts: Array[RigidBody3D] = []
var planted: Array = []
var skipped: Array = []                       # the trees with no room for them
var zebras: Array = []                        # the crossings that cut it
var tops: Array[PackedVector2Array] = []      # the outlines raised (the self-test)

static func _z(line: Array, x: float) -> float:
	for i in line.size() - 1:
		if x <= line[i + 1].x:
			return lerpf(line[i].y, line[i + 1].y, (x - line[i].x) / (line[i + 1].x - line[i].x))
	return line[-1].y

## the median's middle there, moved `d` metres to the south
static func punto(x: float, d := 0.0) -> Vector2:
	var mid := func(q: float) -> Vector2: return Vector2(q, (_z(NORTE, q) + _z(SUR, q)) * 0.5)
	var u: Vector2 = (mid.call(x - 6.0) as Vector2).direction_to(mid.call(x + 6.0))      # (its turns, softened)
	return (mid.call(x) as Vector2) + Vector2(-u.y, u.x) * (d + OFF)

## from p straight across the road along `side`: the metres to the foot of the median, 9 if it is not that way. (For the
## races: it is too low for the rays that look for walls, and the rivals raced along it and through its lamps.)
static func hasta(p: Vector2, side: Vector2) -> float:
	if not TRAMOS.any(func(t): return p.x > t[0] - 0.5 and p.x < t[1] + 0.5):
		return 9.0
	var c := punto(p.x)
	var to := punto(p.x, 1.0) - c
	var off := (p - c).dot(to)
	if absf(off) > 9.0 + HALF or side.dot(to) * off >= 0.0:
		return 9.0
	return maxf(0.0, absf(off) - HALF)

func build(world) -> void:
	W = world
	name = "Bulevar"
	set_meta("landscaped_outdoors", true)
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	home()
	var setts: StandardMaterial3D = W._tmat(0xffffff, "brickpave", 1.0).duplicate()      # (paler and browner than the squares' own red)
	setts.albedo_color = Color(0.76, 0.98, 1.05)
	_mats["adoquin"] = setts
	_mats["cesped"] = W._tmat(0x5f9440, "leaf", 1.3)
	_mats["canto"] = W._tmat(0xcfc6b2, "asphalt", 2.0)
	_mats["alcorque"] = W._tmat(0x92755c, "tierra", 1.2)
	for t in _tramos():
		_mediana(t[0], t[1])
	_commit()
	for t in TRAMOS:                                   # no bin or sign in the middle of the two ways (each line has its own pavements)
		var x0: float = t[0]
		while x0 < t[1]:
			var x1 := minf(x0 + 20.0, t[1])
			_no_furniture(PackedVector2Array([punto(x0, -3.4), punto(x1, -3.4), punto(x1, 3.4), punto(x0, 3.4)]))
			x0 = x1
	for x in FAROLAS:
		_farola(punto(x))
	_arboles()

## the stretches of the median, open at the zebra crossings the game paints there (pasos_cebra.gd)
func _tramos() -> Array:
	var out := TRAMOS.duplicate(true)
	if W.pasos == null:
		return out
	for z in W.pasos.crossings:
		var u := (punto(z.centre.x + 1.0) - punto(z.centre.x)).normalized()
		if z.centre.x < TRAMOS[0][0] - 3.0 or z.centre.x > TRAMOS[-1][1] + 3.0 or absf(u.dot(z.along)) < 0.7:
			continue
		if punto(z.centre.x).distance_to(z.centre) > z.span() + 1.5:
			continue
		zebras.append(z)
		var lo: float = z.centre.x - 1.9
		var hi: float = z.centre.x + 1.9
		var next := []
		for t in out:
			if hi <= t[0] or lo >= t[1]:
				next.append(t)
				continue
			if lo - float(t[0]) > 2.5:
				next.append([t[0], lo])
			if float(t[1]) - hi > 2.5:
				next.append([hi, t[1]])
		out = next
	print("BULEVAR %d crossings through the median: %s" % [zebras.size(), str(out)])
	return out

func _mediana(x0: float, x1: float) -> void:
	var cuts := [x0, x1]
	var beds := []
	for c in CESPED:
		var lo := maxf(c[0], x0 + 0.6)
		var hi := minf(c[1], x1 - 0.6)
		if hi - lo > 1.5:
			beds.append([lo, hi])
			cuts.append_array([lo, hi])
	cuts.sort()
	var xs := []
	for i in cuts.size() - 1:
		var n := maxi(1, ceili((cuts[i + 1] - cuts[i]) / 3.0))
		for k in n:
			xs.append(lerpf(cuts[i], cuts[i + 1], float(k) / n))
	xs.append(x1)
	var inside := HALF - KERB_W
	var faces := PackedVector3Array()
	for i in xs.size() - 1:
		var a: float = xs[i]
		var b: float = xs[i + 1]
		var grass := false
		for c in beds:
			grass = grass or ((a + b) * 0.5 > c[0] and (a + b) * 0.5 < c[1])
		_lay_map(PackedVector2Array([punto(a, -inside), punto(b, -inside), punto(b, inside), punto(a, inside)]), TOP, "cesped" if grass else "adoquin")
		for s: float in [-1.0, 1.0]:
			_canto(punto(a, s * HALF), punto(b, s * HALF), punto(a, s * inside), punto(b, s * inside))
			faces.append_array(_cuesta(punto(a, s * HALF), punto(b, s * HALF), punto(a, s * (HALF + 0.3)), punto(b, s * (HALF + 0.3))))
		var top := PackedVector2Array([punto(a, -HALF), punto(b, -HALF), punto(b, HALF), punto(a, HALF)])
		tops.append(top)
		_firme(top, faces)
	for e in [[x0, -1.0], [x1, 1.0]]:
		var o := punto(e[0], -HALF)
		var q := punto(e[0], HALF)
		var out: Vector2 = (punto(e[0] + 1.0) - punto(e[0])).normalized() * float(e[1])
		_canto(o, q, o - out * KERB_W, q - out * KERB_W, 0.004)
		faces.append_array(_cuesta(o, q, o + out * 0.3, q + out * 0.3))
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)

## a stretch of kerb: its face to the asphalt and its top, from the outer edge a-b to the inner one c-d
func _canto(a: Vector2, b: Vector2, c: Vector2, d: Vector2, up := 0.0) -> void:
	var n := (a - c).normalized()
	var high := KERB + up
	quad(MapData.at(a, -0.1), MapData.at(b, -0.1), MapData.at(b, high), MapData.at(a, high), "canto", Vector3(n.x, 0, n.y))
	quad(MapData.at(a, high), MapData.at(b, high), MapData.at(d, high), MapData.at(c, high), "canto", Vector3.UP)

func _cuesta(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Array:
	return [MapData.at(a, TOP), MapData.at(c, -0.04), MapData.at(d, -0.04), MapData.at(a, TOP), MapData.at(d, -0.04), MapData.at(b, TOP)]

## what is walked and driven on: the top, cut on the relief's own triangles, for the bodies and for MapData.foot
## (as acceso_sur.gd's)
func _firme(poly: PackedVector2Array, faces: PackedVector3Array) -> void:
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var bx := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(floori((bx.position.x - MapData.rx0) / g), floori((bx.end.x - MapData.rx0) / g) + 1):
		for j in range(floori((bx.position.y - MapData.rz0) / g), floori((bx.end.y - MapData.rz0) / g) + 1):
			var c := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for t in [PackedVector2Array([c, c + Vector2(g, 0), c + Vector2(g, g)]), PackedVector2Array([c, c + Vector2(g, g), c + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(t):
					t.reverse()
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(poly, t):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					for k in range(1, piece.size() - 1):
						for q in [piece[0], piece[k], piece[k + 1]]:
							faces.append(MapData.at(q, TOP))
					var pa: Vector2 = t[0] * 0.98 + (t[1] + t[2]) * 0.01
					var v1: Vector2 = t[1] * 0.98 + (t[0] + t[2]) * 0.01 - pa
					var v2: Vector2 = t[2] * 0.98 + (t[0] + t[1]) * 0.01 - pa
					var ha := MapData.height(pa)
					var hb := MapData.height(pa + v1) - ha
					var hc := MapData.height(pa + v2) - ha
					var grad := Vector2(hb * v2.y - hc * v1.y, v1.x * hc - v2.x * hb) / v1.cross(v2)
					var o := Vector2.ZERO
					for q in piece:
						o += q / piece.size()
					var r2 := 0.0
					for q in piece:
						r2 = maxf(r2, o.distance_squared_to(q))
					MapData.decks.append({"o": o, "poly": piece, "r2": r2 + 1.0, "top": ha + grad.dot(o - pa) + TOP, "grad": grad})

## A lamp of the median: nine metres, an arm over each way. It falls when hit, like the others.
func _farola(p: Vector2) -> void:
	var to := punto(p.x, 1.0) - punto(p.x)
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = MapData.at(p, TOP)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 8.6
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 4.3
	mast.add_child(shaft)
	home()
	cbox(Vector3(0, 0.02, 0), Vector3(0.4, 0.04, 0.4), 0x8b9092)
	drum(Vector3.ZERO, 0.115, 0.095, 0.9, 0xa3a7a9, 10)
	drum(Vector3.UP * 0.88, 0.075, 0.05, 7.85, 0xa3a7a9, 10)
	var glasses := []
	for s: float in [-1.0, 1.0]:
		bar(Vector3(0, 8.55, 0), Vector3(0, 8.8, s * 1.55), 0.05, 0.05, 0xa3a7a9)
		cbox(Vector3(0, 8.81, s * 1.86), Vector3(0.25, 0.1, 0.66), 0x70757a)
		var pane := Parts.part("box", 0xfff2ca, Vector3(0, 8.747, s * 1.86), Vector3(0.19, 0.03, 0.52))
		mast.add_child(pane)
		glasses.append(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": mast.global_position + Vector3.UP * 8.5, "body": mast, "glass": glasses, "rad": 0.28})
	masts.append(mast)
	feet.append(p)

func _arboles() -> void:
	for row in [[ARBOLES_N, -1.0], [ARBOLES_S, 1.0]]:
		for t: Vector2 in row[0]:
			var d := 5.0                                   # (out to the kerb of its pavement, and a step in)
			while d < 13.0 and MapData.road_edge_dist(punto(t.x, d * row[1])) < 1.0:
				d += 0.1
			var p := punto(t.x, d * row[1])
			var room := AvenidaNorteS.clear_of_walls(p)
			if d >= 13.0 or room < 1.0:
				skipped.append(p)
				continue
			var wide := minf(t.y, 2.0 * room + 0.3)
			var clipped := t.y >= 2.2                       # (the big ones, cut flat like boxes; the small ones round)
			planted.append([p.x, p.y, 4 if clipped else 0, wide / (3.4 if clipped else 4.4), (-punto(t.x - 0.5).direction_to(punto(t.x + 0.5)).angle()) if clipped else p.x * 0.68])      # (cut flat along the kerb)
			var u := punto(t.x, 1.0) - punto(t.x)
			var v := Vector2(u.y, -u.x)
			_lay_map(PackedVector2Array([p + (u + v) * 0.5, p + (u - v) * 0.5, p - (u + v) * 0.5, p - (u - v) * 0.5]), 0.055, "alcorque")
	_commit()
	W.add_trees(planted)
