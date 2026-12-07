extends "res://scripts/obra.gd"
## The traffic island across the Calle del Arroyuelo Medio from the wall of palo_muro.gd: the triangle between the
## Arroyuelo's two branches (one down to the Calle de Matías Pérez, one up to the Calle del Palo's side) and the one-way
## link road between them. The map leaves it bare earth inside a ring of pavement; in reality it is asphalt with an
## island painted on it, hatched in white, a few bollards on it, a planter and a STOP. The user, 6 December 2026, on
## the picture of the corner (a red circle round it): «Y además poner la isleta de tráfico que falta».
##
## Sources: Street View from the corner (November 2024, looking west) and the IGN's aerial photo (tools/ign/
## calasanz_wmts.jpg): the island is paint, not a kerb; its tip by the Palo; the planter, bollards and the STOP on it.
## The bollards are props.gd's green ones with white bands (variant 2, as in the photo).
##
## Frame: the map's own (the node stands at the world's origin, level 0). Asphalt 1 cm over the ground (the streets'
## own is at the ground), its paint 3 cm over it, both laid in cells of a metre that follow the ground.

const MID := [Vector2(-124.9, -218.6), Vector2(-137.4, -205.3), Vector2(-148.7, -190.7), Vector2(-149.5, -198.1), Vector2(-136.3, -238.3)]
	# the middle lines round the triangle (map.json): the tip where the Palo comes in, up the Arroyuelo, the link road's
	# end, its bend, its start on the Arroyuelo
const HALF := 3.75                         # the three streets' half width (7.5 m on the map)
const INTO_ROAD := 0.55                    # the asphalt runs this far over the streets' edges (1 cm over their asphalt: no seam of earth)
const CELL := 1.0
const LIFT := 0.01                         # the asphalt over the ground...
const PAINT_UP := 0.03                     # ...and its paint
const EDGE_IN := 0.15                      # the island's white edge: this far in from the streets' edge...
const EDGE_W := 0.12                       # ...this wide
const HATCH_IN := 0.45                     # the hatching inside it
const HATCH_W := 0.3
const HATCH_GAP := 1.3                     # (from one stripe to the next, along the island)
const PLANTER := Vector2(-136.0, -216.5)   # the planter (the aerial photo)
const BOLLARD_GAP := 3.0
const PINTURA := 0xeeebe2

var fits := false
var island: PackedVector2Array            # the triangle's ground between the streets' edges
var island_area := 0.0
var asphalt := 0.0                         # m2 laid
var paint := 0.0
var stripes := 0
var cells := 0                             # (cells of a metre laid: asphalt and paint)
var asphalt_cells := 0
var furniture: Array = []                  # [kind, where] handed to props.gd
var tip := Vector2.ZERO
var axis := Vector2.LEFT                   # from the tip into the island

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"asfalto":          # the streets' own (world.gd's ribbon)
			m = W._tmat(0x77727a, "asphalt", 3.0)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	var mid := PackedVector2Array(MID)
	island = _biggest(Geometry2D.offset_polygon(mid, -HALF, Geometry2D.JOIN_MITER))
	if island.size() < 3:
		return
	island_area = _area(island)
	fits = island_area > 60.0 and island_area < 200.0
	if not fits:
		return
	tip = MID[0]
	var a: Vector2 = (MID[1] - tip).normalized()
	var b: Vector2 = (MID[4] - tip).normalized()
	axis = (a + b).normalized()
	_asfalto(_biggest(Geometry2D.offset_polygon(mid, -(HALF - INTO_ROAD), Geometry2D.JOIN_MITER)))
	_raya()
	_rayado()
	_muebles()
	_commit()

# ---------------- helpers ----------------
func _g(q: Vector2) -> float:
	return MapData.height(q)

static func _area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(poly.size()):
		s += poly[i].cross(poly[(i + 1) % poly.size()])
	return absf(s) / 2.0

static func _biggest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	for p: PackedVector2Array in polys:            # (a simple outline shrunk or cut: no holes come back)
		if _area(p) > _area(best):
			best = p
	return best

## a flat piece of this outline laid on the ground, `up` over it, in cells of a metre (each vertex on the ground)
func _lay(poly: PackedVector2Array, up: float, key) -> float:
	var lo := Vector2(INF, INF)
	var hi := -lo
	for q in poly:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	var laid := 0.0
	var x0 := floorf(lo.x / CELL) * CELL
	var z0 := floorf(lo.y / CELL) * CELL
	var x := x0
	while x < hi.x:
		var z := z0
		while z < hi.y:
			var sq := PackedVector2Array([Vector2(x, z), Vector2(x + CELL, z), Vector2(x + CELL, z + CELL), Vector2(x, z + CELL)])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, sq):
				var idx := Geometry2D.triangulate_polygon(part)
				for t in range(0, idx.size(), 3):
					var p0 := part[idx[t]]
					var p1 := part[idx[t + 1]]
					var p2 := part[idx[t + 2]]
					tri(Vector3(p0.x, _g(p0) + up, p0.y), Vector3(p1.x, _g(p1) + up, p1.y), Vector3(p2.x, _g(p2) + up, p2.y), key, Vector3.UP)
					laid += absf((p1 - p0).cross(p2 - p0)) / 2.0
				cells += 1
			z += CELL
		x += CELL
	return laid

# ---------------- the asphalt and its paint ----------------
func _asfalto(poly: PackedVector2Array) -> void:
	home()
	asphalt = _lay(poly, LIFT, "asfalto")
	asphalt_cells = cells
	pieces += 1

## the island's white edge
func _raya() -> void:
	var outer := _biggest(Geometry2D.offset_polygon(island, -EDGE_IN, Geometry2D.JOIN_MITER))
	var inner := _biggest(Geometry2D.offset_polygon(island, -(EDGE_IN + EDGE_W), Geometry2D.JOIN_MITER))
	if outer.size() < 3 or inner.size() < 3:
		return
	# (a ring: laid side by side, each a strip from corner to corner of both outlines, so the strips meet and never
	# overlap)
	var n := outer.size()
	for i in range(n):
		var p := outer[i]
		var q := outer[(i + 1) % n]
		paint += _lay(PackedVector2Array([p, q, _nearest(inner, q), _nearest(inner, p)]), PAINT_UP, PINTURA)
	pieces += 1

static func _nearest(poly: PackedVector2Array, p: Vector2) -> Vector2:
	var best := poly[0]
	for q in poly:
		if q.distance_to(p) < best.distance_to(p):
			best = q
	return best

## the hatching: chevrons pointing at the tip, each half of the island its own slant
func _rayado() -> void:
	var field := _biggest(Geometry2D.offset_polygon(island, -HATCH_IN, Geometry2D.JOIN_MITER))
	if field.size() < 3:
		return
	var side := Vector2(-axis.y, axis.x)
	var reach := 40.0
	for half: float in [1.0, -1.0]:
		# this half of the field: the side of the axis through the tip
		var cut := PackedVector2Array([tip - axis * 2.0, tip + axis * reach, tip + axis * reach + side * half * reach, tip - axis * 2.0 + side * half * reach])
		var halves := Geometry2D.intersect_polygons(field, cut)
		var slant := (axis + side * half).normalized()           # (45 degrees off the axis, back from the tip outwards)
		var across := Vector2(-slant.y, slant.x)
		var k := 0.0
		while k < reach:
			var c := tip + axis * k
			var strip := PackedVector2Array([c - across * HATCH_W / 2.0 - slant * reach, c + across * HATCH_W / 2.0 - slant * reach,
				c + across * HATCH_W / 2.0 + slant * reach, c - across * HATCH_W / 2.0 + slant * reach])
			for hp: PackedVector2Array in halves:
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(hp, strip):
					paint += _lay(piece, PAINT_UP, PINTURA)
					stripes += 1
			k += HATCH_GAP
	pieces += 1

# ---------------- on the island: handed to props.gd (to be knocked over like the rest) ----------------
func _muebles() -> void:
	if not ("extra_props" in W):
		return
	var safe := _biggest(Geometry2D.offset_polygon(island, -0.7, Geometry2D.JOIN_MITER))
	var mid := Vector2.ZERO
	for q in safe:
		mid += q / safe.size()
	var spot_ok := func(p: Vector2) -> Vector2:
		var q := p
		var k := 0
		while not Geometry2D.is_point_in_polygon(q, safe) and k < 20:
			q = q.lerp(mid, 0.15)
			k += 1
		return q
	_put("maceton", spot_ok.call(PLANTER), 0.0, 1)
	# the bollards: one at the tip, then down both its sides
	var near := _nearest(safe, tip)
	_put("bollard", near, 0.0, 2)
	var i0 := 0
	for i in range(safe.size()):
		if safe[i] == near:
			i0 = i
	for dirn in [1, -1]:
		var p: Vector2 = safe[i0]
		var q: Vector2 = safe[(i0 + dirn + safe.size()) % safe.size()]
		var ln := p.distance_to(q)
		var s := BOLLARD_GAP
		while s < minf(ln, 12.5):
			_put("bollard", p.lerp(q, s / ln), 0.0, 2)
			s += BOLLARD_GAP
	# the STOP at the island's broad end, facing up the Arroyuelo (to the west, the cars coming down to the tip)
	var far := safe[0]
	for q in safe:
		if (q - tip).dot(axis) > (far - tip).dot(axis):
			far = q
	_put("stop", spot_ok.call(far.lerp(mid, 0.3)), atan2(-1.0, 0.0), 0)
	if W.get("sin_muebles") != null:                # (no random bench or bin on it: props.gd, detalles.gd)
		var lo := Vector2(INF, INF)
		var hi := -lo
		for q in island:
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		W.sin_muebles.append(Rect2(lo, hi - lo))

func _put(kind: String, p: Vector2, heading: float, variant: int) -> void:
	W.extra_props.append([kind, p, heading, variant])
	furniture.append([kind, p])
	yard.append(p)
