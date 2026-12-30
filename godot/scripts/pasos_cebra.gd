extends RefCounted
## Road paint for Madridejos. Work in map metres, before world.gd drapes
## the two sheets over the relief. The road graph and its widths stay intact.

const INSET := 4.6
const HALF := 1.3
const GAP := 0.28
const CELL := 16.0

class Crossing:
	var centre: Vector2
	var along: Vector2
	var width: float   # half of the carriageway, for the landing on the pavement
	var count: int
	var room: float
	var sources: Array[Vector2i] = []

	func _init(a: int, b: int, hw: float) -> void:
		var start: Vector2 = MapData.nodes[a]
		var leg: Vector2 = MapData.nodes[b] - start
		along = leg.normalized()
		centre = start + along * INSET
		width = hw
		count = floori(2.0 * hw - 0.15 + 0.00001)
		# Keep space for a crossing coming towards us on a short block.
		var limit := leg.length() * 0.5 - HALF - GAP if MapData.degree(b) >= 3 else leg.length() - 3.0
		room = minf(11.0, limit) - INSET
		# Santa Ana: cross both carriageways before the fork. The short
		# approaches 78-79 and 979-980 are too short to get their own bars.
		if a == 76 and b == 77 and start.distance_squared_to(Vector2(886.4, 239.4)) < 1.0:
			centre = Vector2(853.0, 232.15)
			along = Vector2(-1, -0.312).normalized()
			count = 16
			width = 8.0
			room = 0.0
		# The crossing lands between the first two pollards, beyond
		# the curve of the red garage, on the straight part of the avenue.
		if a==1103 and b==1104 and start.distance_to(Vector2(42.2,-494.6))<.1:
			centre = Vector2(43.47,-483.93)
			count = 10
			width = 5.0
			room = 0.0
		if a==1105 and b==1106 and start.distance_to(Vector2(57.4,-403.2))<.1:
			centre = Vector2(54.65,-399.1)
			along = Vector2(.022,1).normalized()
			count = 8
			width = 4.0
			room = 0.0
		sources.append(Vector2i(a, b))

	func span() -> float:
		return count * 0.5 - 0.25   # 50 cm of paint every metre, centred

	func reach(axis: Vector2) -> float:
		return HALF * absf(axis.dot(along)) + span() * absf(axis.cross(along))

	# Test all four separating axes of the two rectangles, including the
	# spaces between stripes. An end cannot slip into the next set of bars.
	func touches(other: Crossing) -> bool:
		var d := centre - other.centre
		for axis: Vector2 in [along, along.orthogonal(), other.along, other.along.orthogonal()]:
			if absf(d.dot(axis)) >= reach(axis) + other.reach(axis) + GAP:
				return false
		return true

	# Bounds on the common transverse axis that stay on this road at
	# BOTH ends of the stripes, including the narrower side of a fork.
	func bounds(origin: Vector2, axis: Vector2) -> Vector2:
		var k := axis.dot(along)
		var shift := (centre - origin).dot(along.orthogonal()) / k
		var extent := (width - absf(axis.cross(along)) * HALF) / k
		return Vector2(shift - extent, shift + extent)

	func join(other: Crossing) -> void:
		var axis := (along + other.along).normalized()
		var origin := (centre + other.centre) * 0.5
		var a := bounds(origin, axis)
		var b := other.bounds(origin, axis)
		var lo := minf(a.x, b.x)
		var hi := maxf(a.y, b.y)
		centre = origin + axis.orthogonal() * ((lo + hi) * 0.5)
		along = axis
		width = (hi - lo) * 0.5
		count = floori(2.0 * width + 0.05)
		room = 0.0   # that width is valid at this particular slice of the fork
		sources.append_array(other.sources)

	func advance() -> void:
		var step := minf(room, 0.2)
		centre += along * step
		room -= step

	# Some walls cut diagonally across the asphalt ribbon between road
	# nodes. Keep whole bars on the street side of those corners.
	var trim_left := 0
	var trim_right := 0
	var half_length := HALF

	func avoid_wall(a: Vector2, b: Vector2) -> void:
		var x := along.dot(a - centre)
		var y := along.dot(b - centre)
		if minf(x, y) > HALF or maxf(x, y) < -HALF:
			return
		var n := along.orthogonal()
		var p := n.dot(a - centre)
		var q := n.dot(b - centre)
		if absf(x - y) > 0.00001:
			var slope := (q - p) / (y - x)
			p += slope * (clampf(x, -HALF, HALF) - x)
			q += slope * (clampf(y, -HALF, HALF) - y)
		var lo := minf(p, q)
		var hi := maxf(p, q)
		if lo > span() + 0.06 or hi < -span() - 0.06:
			return
		if lo > 1.5:
			trim_right = maxi(trim_right, ceili(span() + 0.06 - lo))
		elif hi < -1.5:
			trim_left = maxi(trim_left, ceili(span() + 0.06 + hi))
		else:
			# A wall across the end of the road, very nearly parallel
			# to the crossing. Pull back the ends of the stripes.
			half_length = minf(half_length, 0.85)

	func fit() -> void:
		centre += along.orthogonal() * (0.5 * (trim_left - trim_right))
		count -= trim_left + trim_right

var crossings: Array[Crossing] = []
var _cells := {}
var _report := OS.get_cmdline_user_args().has("--pasos-cebra")
var _dashes := 0

# Only compare neighbours. Each entry covers the footprint and a 1 m
# margin for testing a centre-line dash by its midpoint.
func _index(z: Crossing) -> void:
	var r := Vector2(z.reach(Vector2.RIGHT), z.reach(Vector2.DOWN)) + Vector2.ONE * (1.1 + GAP)
	var lo := Vector2i(((z.centre - r) / CELL).floor())
	var hi := Vector2i(((z.centre + r) / CELL).floor())
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			var key := Vector2i(x, y)
			if not _cells.has(key):
				_cells[key] = []
			_cells[key].append(z)

const AccesoSur := preload("res://scripts/acceso_sur.gd")
## where the tracks meet the road to the hermitage (valdehierro.gd): no zebra bars in the country
const CAMINO_ERMITA := [Vector2(-528.7,497.9),Vector2(-668.6,807.7),Vector2(-845.9,1729.6)]
static func en_ermita(p: Vector2) -> bool:
	return CAMINO_ERMITA.any(func(q: Vector2) -> bool: return q.distance_squared_to(p) < 1.0)
const CorralesS := preload("res://scripts/corrales.gd")

func _init() -> void:
	for s in MapData.segs:
		var h: String = s.road["h"]
		if s.road["k"] != 0 or h.begins_with("motorway") or h == "service":
			continue
		var hw := MapData.fitted_hw(s)
		if hw < 2.4 or s.a.distance_squared_to(s.b) < 196.0:
			continue
		# There are no zebra bars at Vista Alegre's exit onto the highway.
		# The stop line is drawn by the street plot.
		# The south access has one zebra only, drawn by its own plot (acceso_sur.gd).
		if s.na != 296 and MapData.degree(s.na) >= 3 and not AccesoSur.sin_paso(s.a) and not en_ermita(s.a) and not CorralesS.sin_paso(s.a):
			crossings.append(Crossing.new(s.na, s.nb, hw))
		if s.nb != 296 and MapData.degree(s.nb) >= 3 and not AccesoSur.sin_paso(s.b) and not en_ermita(s.b) and not CorralesS.sin_paso(s.b):
			crossings.append(Crossing.new(s.nb, s.na, hw))
	# One raised crossing at Covadonga. No painted crossings at La Parra / Las Delicias (770) or the travesías (771) or Madrid (773).
	if MapData.town=="":
		crossings = crossings.filter(func(z):
			return z.sources[0].x not in [770,771,773] and z.sources[0] not in [Vector2i(768,1104),Vector2i(768,769),Vector2i(1105,1239)])
	# Nearly parallel arms share one mouth (e.g. the two halves of Santa
	# Ana). Resolve them first, then move perpendicular crossings apart.
	for merging in [true, false]:
		_cells.clear()
		for z in crossings:
			_index(z)
		for group: Array in _cells.values():
			for i in group.size():
				var a: Crossing = group[i]
				for j in i:
					var b: Crossing = group[j]
					if a.count == 0 or b.count == 0 or not a.touches(b):
						continue
					if merging:
						if a.along.dot(b.along) > 0.75:
							b.join(a)
							a.count = 0
					else:
						while a.room + b.room > 0.0 and a.touches(b):
							a.advance()
							b.advance()
		if merging:
			crossings = crossings.filter(func(z): return z.count > 0)
	_cells.clear()
	for z in crossings:
		_index(z)

	# Use the same small index to test the block outlines. Each wall
	# only visits crossings in the cells touched by its bounding box.
	for ring: PackedVector2Array in MapData.outlines:
		for i in ring.size():
			var a := ring[i - 1]
			var b := ring[i]
			var lo := Vector2i((a.min(b) / CELL).floor())
			var hi := Vector2i((a.max(b) / CELL).floor())
			for x in range(lo.x, hi.x + 1):
				for y in range(lo.y, hi.y + 1):
					var key := Vector2i(x, y)
					if _cells.has(key):
						for z: Crossing in _cells[key]:
							z.avoid_wall(a, b)
	for z in crossings:
		# The handmade pavement beside the phone on Regidor projects
		# beyond the block outline. Stop at its actual kerb.
		if z.centre.distance_squared_to(Vector2(107, -105)) < 36.0:
			const Phones = preload("res://scripts/red_cabinas.gd")
			for row in 18:
				z.avoid_wall(Phones.kerb(row), Phones.kerb(row + 1))
		if z.centre.distance_squared_to(Vector2(-96.6,-140.7)) < 36.0:
			var edge := preload("res://scripts/zaragoza_toledo.gd").kerbs()
			z.avoid_wall(edge[0],edge[1])
			z.avoid_wall(edge[2],edge[3])
		if Rect2(-108,-239,56,102).has_point(z.centre):
			preload("res://scripts/zaragoza_alameda.gd").paint(z)
		if Rect2(5,-532,53,122).has_point(z.centre):
			const Fork := preload("res://scripts/isleta_alto.gd")
			for kerb in [Fork.WEST,Fork.EAST]:
				for i in range(1,kerb.size()):
					z.avoid_wall(kerb[i-1],kerb[i])
		if Rect2(40,-445,36,90).has_point(z.centre):
			for line in preload("res://scripts/cruce_real.gd").LINES:
				for i in range(1,line.size()):
					z.avoid_wall(line[i-1],line[i])
		z.fit()

func blocks_dash(a: Vector2, b: Vector2) -> bool:
	var mid := (a + b) * 0.5
	var key := Vector2i((mid / CELL).floor())
	if _cells.has(key):
		var half := (b - a) * 0.5
		for z: Crossing in _cells[key]:
			var d := mid - z.centre
			if absf(d.dot(z.along)) < HALF + absf(half.dot(z.along)) + GAP and absf(d.cross(z.along)) < z.span() + absf(half.cross(z.along)) + GAP:
				return true
	if _report:
		_dashes += 1
		print("RAYA ", a, " ", b)
	return false

func paint(v: PackedVector3Array, idx: PackedInt32Array) -> void:
	_cells.clear()
	for z in crossings:
		var n := z.along.orthogonal()
		var front := z.along * z.half_length
		var side := n * 0.25
		if _report:
			print("CEBRA ", z.sources, " ", z.centre, " ", z.along, " ", z.count, " ", z.half_length)
		for i in z.count:
			var m := z.centre + n * (i - (z.count - 1) * 0.5)
			var q := v.size()
			for w: Vector2 in [m - front + side, m + front + side, m + front - side, m - front - side]:
				v.append(Vector3(w.x, 0, w.y))
			for o in [0, 1, 2, 0, 2, 3]:
				idx.append(q + o)
	if _report:
		print("PASOS ", crossings.size(), " crossings, ", idx.size() / 6, " bars, ", _dashes, " dashes")
