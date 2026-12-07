extends "res://scripts/obra.gd"
## The empty plot on the east side of the Calle Real, a little up from the Calle del Palo, between the shop of real_44
## and the brick corner house of real_38: the map has no house there (the user, 6 December 2026: «hay dos terrenos
## subiendo la calle real en los que no aparece ninguna casa... otra en la otra acera un poco más arriba»). In reality
## it is a plot of weeds shut to the street by a fence of galvanised corrugated sheet, in line with both fronts.
##
## Sources: Street View, November 2024 («42 C. Real», «40 C. Real» and «43 C. Real», across the street): the sheets
## about 2.3 m high (against a parked car), in panels joined edge to edge, grey and clean, weeds along their foot, the
## pavement before them like the street's. The map: the corners of real_44 and real_38 on the street.
##
## Frame: the map's own (the node stands at the world's origin, level 0); the fence is built in its own frame (face():
## x along it, from real_44 to real_38, +z out to the street).

const A44 := Vector2(-40.96, -176.14)      # real_44's front corner on the plot: the fence starts at it
const B38 := Vector2(-44.97, -159.61)      # real_38's: it ends at it
const TALL := 2.3                          # the sheets over the street
const SUNK := 0.12                         # ...and how far down past it they reach (the ground falls a little)
const PANEL := 3.3                         # a sheet's width, about (the panels share the length out evenly)
const RIB := 0.1                           # the corrugation: from crest to crest...
const RIB_DEEP := 0.022                    # ...and its depth
const SKIN := 0.004                        # the sheet's two faces this far apart
const POST_GAP := 1.7                      # the posts behind, about this far apart
const BORDILLO := 0xb9b4a8                 # the kerb (casas.gd's)
const HIERBA := [0x7d8a3c, 0x96924a, 0x6a7a34]   # the weeds along its foot
const POSTE := 0x5b5d5f

var fits := false
var panels := 0
var ribs := 0
var posts := 0
var weeds := 0
var paved := 0.0
var pave_min := 99.0
var pave_min_at := Vector2.ZERO
var ground_lo := 99.0
var ground_hi := -99.0
var top_lo := 99.0                         # the fence's top over the street, at the lowest and the highest
var top_hi := -99.0
var span := 0.0
var earth := 0.0                           # m2 of earth laid inside over the pavement's sheet
var back_max := 0.0                        # how far in the street's pavement sheet reached behind the fence

var _fa := Vector2.ZERO
var _fd := Vector2.RIGHT
var _fo := Vector2.DOWN

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"chapa", "chapa_b":  # galvanised steel: a little metallic, the odd sheet a shade darker
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color8(0xa9, 0xad, 0xb0) if key == "chapa" else Color8(0x9c, 0xa0, 0xa3)
			sm.metallic = 0.35
			sm.roughness = 0.5
			m = sm
		"acera":
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"tierra":           # the town's own bare earth (world.gd: in world space, so it runs on seamless into the lot's)
			m = W._earth_mat()
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	var found := 0
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id == "real_44" or id == "real_38":
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				var p := Vector2(float(raw[i]), float(raw[i + 1]))
				if p.distance_to(A44) < 0.05 or p.distance_to(B38) < 0.05:
					found += 1
	var no_house := true                    # (and still no house of the map on the plot)
	var mid := (A44 + B38) / 2.0
	for hd in MapData.houses:
		var raw: Array = hd["pieces"][0]["ring"]
		var poly := PackedVector2Array()
		for i in range(0, raw.size(), 2):
			poly.append(Vector2(float(raw[i]), float(raw[i + 1])))
		if Geometry2D.is_point_in_polygon(mid + Vector2(4.0, 1.0), poly):
			no_house = false
	fits = found == 2 and no_house
	if not fits:
		return
	span = _leg(A44, B38)
	_valla(span)
	_acera(0.0, span)
	_dentro(span)
	_hierbas(span)
	MapData.keep_walk_clear(PackedVector2Array([_on(0.0, 0.08), _on(span, 0.08), _on(span, -0.25), _on(0.0, -0.25)]))
	_commit()

# ---------------- the frame ----------------
func _leg(a: Vector2, b: Vector2) -> float:
	_fa = a
	_fd = (b - a).normalized()
	_fo = Vector2(-_fd.y, _fd.x)
	return a.distance_to(b)

func _on(x: float, z: float) -> Vector2:
	return _fa + _fd * x + _fo * z

func _g(q: Vector2) -> float:
	return MapData.height(q)

## how far a spot is from the street's asphalt as world.gd lays it (fitted between the real facades: here the Calle Real
## is narrower than the map's 7.5 m), negative in it
func _edge(q: Vector2) -> float:
	var d := MapData.road_edge_dist(q)
	var s = MapData.road_hit
	if s == null:
		return d
	return d + float(s.hw) - MapData.fitted_hw(s)

func _gs(x: float) -> float:
	var y := _g(_on(x, 0.4))
	ground_lo = minf(ground_lo, y)
	ground_hi = maxf(ground_hi, y)
	return y

# ---------------- the fence ----------------
## the sheets, panel by panel: each corrugated (its crests out and in), standing on the street's ground at its higher
## end; the posts and two rails behind, inside the plot
func _valla(ln: float) -> void:
	var n := maxi(1, int(round(ln / PANEL)))
	var w := ln / n
	for i in range(n):
		var xa := w * i
		var xb := w * (i + 1)
		var foot := maxf(_gs(xa), _gs(xb))
		var top := foot + TALL
		var lo := minf(_gs(xa), _gs(xb)) - SUNK
		_panel(xa + (0.0 if i == 0 else 0.003), xb - (0.0 if i == n - 1 else 0.003), lo, top, "chapa" if i % 2 == 0 else "chapa_b")
		top_lo = minf(top_lo, top - maxf(_gs(xa), _gs(xb)))
		top_hi = maxf(top_hi, top - minf(_gs(xa), _gs(xb)))
	# behind: square posts and two rails (seen from the plot)
	var m := maxi(2, int(round(ln / POST_GAP)) + 1)
	face(_on(0.0, 0.0), _on(1.0, 0.0))
	for k in range(m):
		var x := clampf(ln * k / (m - 1), 0.05, ln - 0.05)
		var g := _gs(x)
		box(x - 0.03, g - 0.2, -RIB_DEEP - SKIN - 0.065, 0.06, TALL + 0.1, 0.06, POSTE)
		posts += 1
	for ry: float in [0.35, TALL - 0.3]:
		var g0 := _gs(0.0)
		var g1 := _gs(ln)
		var y0 := maxf(g0, g1) + ry
		box(0.06, y0, -RIB_DEEP - SKIN - 0.11, ln - 0.12, 0.05, 0.04, POSTE)
	home()
	_prism([_on(0.0, 0.02), _on(ln, 0.02), _on(ln, -0.15), _on(0.0, -0.15)], ground_lo - 0.4, ground_hi + TALL + 0.2)
	yard.append(_on(ln / 2.0, 0.0))

## one sheet from xa to xb, its foot at lo and its top at top: crests 0..-RIB_DEEP, front and back faces
func _panel(xa: float, xb: float, lo: float, top: float, key: String) -> void:
	var ln := face(_on(xa, 0.0), _on(xb, 0.0))
	var k := maxi(2, int(round(ln / RIB)))
	var p := ln / k
	for j in range(k):
		var x0 := p * j
		var x1 := x0 + p
		# the profile: a crest (out), a slope in, a trough, a slope out: four strips; front then back (SKIN behind)
		var prof := [[x0, 0.0], [x0 + p * 0.3, 0.0], [x0 + p * 0.5, -RIB_DEEP], [x0 + p * 0.8, -RIB_DEEP], [x1, 0.0]]
		for s in range(prof.size() - 1):
			var a: Array = prof[s]
			var b: Array = prof[s + 1]
			var ax: float = a[0]
			var az: float = a[1]
			var bx: float = b[0]
			var bz: float = b[1]
			var e := Vector2(bx - ax, bz - az).normalized()
			var nf := Vector3(-e.y, 0, e.x)
			if nf.z < 0.0:
				nf = -nf
			quad(Vector3(ax, lo, az), Vector3(bx, lo, bz), Vector3(bx, top, bz), Vector3(ax, top, az), key, nf)
			quad(Vector3(bx, lo, bz - SKIN), Vector3(ax, lo, az - SKIN), Vector3(ax, top, az - SKIN), Vector3(bx, top, bz - SKIN), key, -nf)
			quad(Vector3(ax, top, az), Vector3(bx, top, bz), Vector3(bx, top, bz - SKIN), Vector3(ax, top, az - SKIN), key, Vector3.UP)   # (its top edge, closed)
		ribs += 1
	home()
	panels += 1
	pieces += 1

# ---------------- the pavement and the weeds ----------------
func _pave(a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, key) -> void:
	quad(Vector3(a.x, _g(a) + lift, a.y), Vector3(b.x, _g(b) + lift, b.y), Vector3(c.x, _g(c) + lift, c.y), Vector3(d.x, _g(d) + lift, d.y), key, Vector3.UP)
	if key is String and key == "acera":
		paved += absf((b - a).cross(d - a)) / 2.0 + absf((c - b).cross(d - b)) / 2.0

## the pavement before the fence, from it to the kerb, as casas.gd lays it: 3 cm over the ground, the kerb 5 cm, 22 cm wide
func _acera(x0: float, x1: float) -> void:
	home()
	var n := maxi(1, int(ceil((x1 - x0) / 2.0)))
	var xs: Array = []
	var deep: Array = []
	for i in range(n + 1):
		var x := lerpf(x0, x1, float(i) / n)
		var dd := _edge(_on(x, 0.3)) + 0.3
		xs.append(x)
		deep.append(dd if dd > 0.5 and dd < 11.0 else 0.0)
		if dd < 11.0 and dd < pave_min:
			pave_min = dd
			pave_min_at = _on(x, 0.0)
	for i in range(n):
		if float(deep[i]) <= 0.0 or float(deep[i + 1]) <= 0.0:
			continue
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		var da: float = deep[i]
		var db: float = deep[i + 1]
		_pave(_on(xa, 0.0), _on(xb, 0.0), _on(xb, db - 0.2), _on(xa, da - 0.2), 0.03, "acera")
		_pave(_on(xa, da - 0.2), _on(xb, db - 0.2), _on(xb, db + 0.02), _on(xa, da + 0.02), 0.05, BORDILLO)

## inside the plot: world.gd's sheet of pavement (the map's street 7.5 m wide and 1.6 m more each side, not fitted)
## runs on behind the fence; bare earth over it, in cells of a metre, cut to the plot between the neighbours' sides
func _dentro(ln: float) -> void:
	home()
	var s44 := Vector2.ZERO
	var s38 := Vector2.ZERO
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id != "real_44" and id != "real_38":
			continue
		var raw: Array = hd["pieces"][0]["ring"]
		var ring: Array = []
		for i in range(0, raw.size(), 2):
			ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
		for i in range(ring.size()):
			var p: Vector2 = ring[i]
			var corner := A44 if id == "real_44" else B38
			if p.distance_to(corner) < 0.05:
				# its side: the neighbour along the ring that is not on the street
				var nb: Vector2 = ring[(i + 1) % ring.size()]
				var na: Vector2 = ring[(i - 1 + ring.size()) % ring.size()]
				var side: Vector2 = na if absf((na - p).normalized().dot(_fd)) < absf((nb - p).normalized().dot(_fd)) else nb
				if id == "real_44":
					s44 = (side - p).normalized()
				else:
					s38 = (side - p).normalized()
	if s44 == Vector2.ZERO or s38 == Vector2.ZERO:
		return
	var reach := 0.0
	for k in range(5):
		var x := ln * k / 4.0
		var red := MapData.road_edge_dist(_on(x, 0.0))
		var s = MapData.road_hit
		var sheet := (float(s.hw) + 1.6) if s != null else 5.35
		var dcen := red + (float(s.hw) if s != null else 3.75)
		reach = maxf(reach, sheet - dcen + 0.4)
	back_max = reach
	if reach <= 0.0:
		return
	var plot := PackedVector2Array([_on(0.0, -0.03), _on(ln, -0.03), B38 + s38 * (reach / maxf(0.3, s38.dot(-_fo))), A44 + s44 * (reach / maxf(0.3, s44.dot(-_fo)))])
	var strip := PackedVector2Array([_on(-1.0, -0.03), _on(ln + 1.0, -0.03), _on(ln + 1.0, -reach), _on(-1.0, -reach)])
	for part: PackedVector2Array in Geometry2D.intersect_polygons(plot, strip):
		earth += _lay(part, -0.02, "tierra")

## a flat piece of this outline laid on the ground, `up` over it, in cells of a metre (each corner on the ground)
func _lay(poly: PackedVector2Array, up: float, key) -> float:
	var lo := Vector2(INF, INF)
	var hi := -lo
	for q in poly:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	var laid := 0.0
	var x := floorf(lo.x)
	while x < hi.x:
		var z := floorf(lo.y)
		while z < hi.y:
			var sq := PackedVector2Array([Vector2(x, z), Vector2(x + 1.0, z), Vector2(x + 1.0, z + 1.0), Vector2(x, z + 1.0)])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, sq):
				var idx := Geometry2D.triangulate_polygon(part)
				for t in range(0, idx.size(), 3):
					var p0 := part[idx[t]]
					var p1 := part[idx[t + 1]]
					var p2 := part[idx[t + 2]]
					tri(Vector3(p0.x, _g(p0) + up, p0.y), Vector3(p1.x, _g(p1) + up, p1.y), Vector3(p2.x, _g(p2) + up, p2.y), key, Vector3.UP)
					laid += absf((p1 - p0).cross(p2 - p0)) / 2.0
			z += 1.0
		x += 1.0
	return laid

## tufts of weeds along the fence's foot, on both sides (the same each time: a seeded draw)
func _hierbas(ln: float) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4401
	var x := 0.3
	while x < ln - 0.3:
		for side: float in [1.0, -1.0]:
			if rng.randf() < 0.65:
				var z := (0.09 + rng.randf() * 0.12) * side - (0.0 if side > 0.0 else RIB_DEEP + SKIN)
				var q := _on(x + rng.randf_range(-0.2, 0.2), z)
				var r := rng.randf_range(0.07, 0.16)
				var lift := 0.03 if side > 0.0 else 0.0
				ball(Vector3(q.x, _g(q) + lift + r * 0.35, q.y), r, HIERBA[rng.randi() % HIERBA.size()], rng.randf_range(0.6, 1.1), 6, 4)
				weeds += 1
		x += rng.randf_range(0.35, 0.8)
