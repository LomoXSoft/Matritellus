extends "res://scripts/obra.gd"
## The kit of the concrete frames nobody finished that stand on a house's plot, between other houses (the user, 13
## December 2026, through Texturas, of the two at the foot of the Calle de Toledo: «se parece más bien poco por el
## lado de calle toledo»; toledo_15.gd and arroyuelo_55.gd are built with it). The one of the Calle de Don Pedro de
## Castilla (dpc_esqueleto.gd) stands alone on an empty, level plot and keeps its own code.
##
## What it gives: square pillars floor by floor from under the ground, the slabs as plates of any outline with the
## joists' ribs under them, the beams from pillar to pillar, the hollow bricks between the pillars with their air
## holes in a chequer along the top, a hoarding of galvanised sheet with builder's mesh over it, and the blind
## walls where a neighbour stands (the map does not draw a house's wall where the house that stood here hid it:
## without them the open floors would look into nothing).
##
## Everything is given in the building's own frame (`_marco`): x along its main front from its left end as the
## street sees it, +z out to the street, the plot at z < 0; a stretch of its outline from a to b has its outside
## on (-d.y, d.x), as obra.gd's face() has it. Heights are over `level`, the lowest ground along its fronts; the
## feet of everything are taken from the ground where they stand, for the streets here climb.

const PIL := 0.3                           # a pillar's side
const SLAB := 0.3                          # a slab's thickness
const BEAM := 0.22                         # how far the beams hang under the slabs
const BEAM_W := 0.26
const WALL_IN := 0.05                      # the bricks' outer face this far behind the pillars'
const WALL_T := 0.12
const HUECO := 0x1c1612                    # the dark of an air hole
const HIERRO_O := 0x6a3e26                 # rusted iron
const CHAPA := 0xb6babb                    # galvanised sheet...
const CHAPA_S := 0x9da2a4                  # ...and the shade of its ribs
const MALLA := 0x5e4a3a                    # builder's mesh, rusted

var fits := true
var clear_by := 99.0                       # how far it keeps from its neighbours' walls (m)
var pillars := 0
var slabs := 0
var beams := 0
var ribs := 0
var panos := 0
var air_holes := 0
var blind := 0
var irons := 0
var marco := Transform3D.IDENTITY          # the building's own frame

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"hormigon":         # the bare concrete of the frame
			m = _glow(Tex.mat("granular_concrete", Color(0.84, 0.82, 0.78)), 0.06)
		"techo":            # the same concrete from below, in the shade of its own floor (an open floor seen from the
			m = Tex.mat("granular_concrete", Color(0.55, 0.54, 0.52))        # street is all ceiling: as light as the pillars, it read as a blank wall)
		"bovedilla":        # the clay vaults between the joists, from below
			m = Tex.mat("brick_wall_003@2.6", Color(0.7, 0.58, 0.54))
		"ladrillo":         # the hollow red bricks between the pillars
			m = Tex.mat("brick_wall_003@1.7", Color(1.0, 0.9, 0.9))
		"medianera":        # a neighbour's blind wall, rendered and never painted
			m = Tex.mat("painted_plaster_wall", Color(0.74, 0.72, 0.68))
		"bloque":           # a neighbour's blind wall of grey blocks
			m = Tex.mat("granular_concrete", Color(0.6, 0.6, 0.58))
		_:
			return super(key)
	_mats[key] = m
	return m

# ---------------- the plot ----------------
## a house of the map by its name ({} if the map has none)
func _casa(id: String) -> Dictionary:
	for hd: Dictionary in MapData.houses:
		if String(hd["id"]) == id:
			return hd
	return {}

## its outline on the map (its first piece), as the map has it
func _anillo(id: String) -> PackedVector2Array:
	var res := PackedVector2Array()
	var hd := _casa(id)
	if hd.is_empty():
		return res
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		res.append(Vector2(float(raw[i]), float(raw[i + 1])))
	return res

## how high a house of the map stands (the town's height of its top; `otherwise` if the map has none)
func _cima(id: String, otherwise: float) -> float:
	var hd := _casa(id)
	if hd.is_empty():
		return otherwise
	return float(hd["base"]) + float(hd["h"])

## whether what is built (its outline on the map) keeps off every other house: `own` is the plot's own house,
## `beside` the ones it stands against (how far from their outlines its corners keep goes to clear_by)
func _encaja(mine: PackedVector2Array, own: String, beside: Array, script_name: String) -> void:
	fits = true
	for hd: Dictionary in MapData.houses:
		var hid := String(hd["id"])
		if hid == own:
			continue
		for pc: Dictionary in hd["pieces"]:
			var raw: Array = pc["ring"]
			var other := PackedVector2Array()
			var near := false
			for i in range(0, raw.size(), 2):
				var q := Vector2(float(raw[i]), float(raw[i + 1]))
				other.append(q)
				if q.distance_to(mine[0]) < 60.0:
					near = true
			if not near:
				continue
			var over := 0.0
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(mine, other):
				var a2 := 0.0
				for i in range(piece.size()):
					a2 += piece[i].x * piece[(i + 1) % piece.size()].y - piece[(i + 1) % piece.size()].x * piece[i].y
				over += absf(a2) / 2.0
			if over > 0.1:
				fits = false
				push_warning("%s: the frame runs %.2f m2 into the house %s" % [script_name, over, hid])
			if hid in beside:
				for i in range(other.size()):
					for c: Vector2 in mine:
						clear_by = minf(clear_by, Geometry2D.get_closest_point_to_segment(c, other[i], other[(i + 1) % other.size()]).distance_to(c))

# ---------------- the frames ----------------
## the building's frame: x along its main front from `a` (its left end from the street) to `b`, +z out to the street
func _marco(a: Vector2, b: Vector2) -> float:
	var ln := face(a, b)
	marco = _xf
	return ln

func _en_marco() -> void:
	_xf = marco

## the frame of a stretch from a to b (given in the building's frame): x along it, +z out of the building
func _tramo(a: Vector2, b: Vector2) -> float:
	var d := (b - a).normalized()
	_xf = marco * Transform3D(Basis(Vector3(d.x, 0.0, d.y), Vector3.UP, Vector3(-d.y, 0.0, d.x)), Vector3(a.x, 0.0, a.y))
	return a.distance_to(b)

## a point of the building's frame on the map, and a point of the map in the building's frame
func _mapa(q: Vector2) -> Vector2:
	var p: Vector3 = marco * Vector3(q.x, 0.0, q.y)
	return Vector2(p.x, p.z)

func _propio(p: Vector2) -> Vector2:
	var q: Vector3 = marco.affine_inverse() * Vector3(p.x, 0.0, p.y)
	return Vector2(q.x, q.z)

## the ground there over the level, and the pavement (or whatever one stands on) there
func _tierra(q: Vector2) -> float:
	return MapData.height(_mapa(q)) - level

func _acera(q: Vector2) -> float:
	return MapData.foot(_mapa(q)) - level

## a corner of an outline moved `k` in from its two sides (out with k < 0); the outline as _tramo wants it
func _dentro(poly: PackedVector2Array, i: int, k: float) -> Vector2:
	var n := poly.size()
	var v := poly[i]
	var d0 := (v - poly[(i + n - 1) % n]).normalized()
	var d1 := (poly[(i + 1) % n] - v).normalized()
	var n0 := Vector2(d0.y, -d0.x)                 # inwards
	var n1 := Vector2(d1.y, -d1.x)
	return v + (n0 + n1) * (k / maxf(1.0 + n0.dot(n1), 0.3))

# ---------------- the pieces ----------------
## a pillar at q, from under the ground up to the last slab, cut where each slab passes
func _pilar(q: Vector2, tops: Array, side := PIL) -> void:
	_en_marco()
	var y := _tierra(q) - 1.2
	for k in range(tops.size()):
		var top: float = float(tops[k]) - SLAB
		box(q.x - side / 2.0, y, q.y - side / 2.0, side, top - y, side, "hormigon")
		y = float(tops[k])
	pillars += 1

## a beam under the slab whose top is `top`, from one pillar's middle to another's (a hair under the plate, its
## ends a little way into the pillars: nothing of it lies in a face of theirs)
func _viga(a: Vector2, b: Vector2, top: float) -> void:
	_en_marco()
	var d := (b - a).normalized()
	var p := a + d * (PIL / 2.0 - 0.02)
	var q := b - d * (PIL / 2.0 - 0.02)
	var y := top - SLAB - 0.003 - BEAM / 2.0
	bar(Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), BEAM_W, BEAM, "hormigon")
	beams += 1

## a slab as a plate of any outline: its top, its underside (`under`: the vaults between the joists show there)
## and its edge all round
func _losa(poly: PackedVector2Array, top: float, under = "techo") -> void:
	_en_marco()
	var y0 := top - SLAB
	var idx := Geometry2D.triangulate_polygon(poly)
	for t in range(0, idx.size(), 3):
		var a := poly[idx[t]]
		var b := poly[idx[t + 1]]
		var c := poly[idx[t + 2]]
		tri(Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(c.x, top, c.y), "hormigon", Vector3.UP)
		tri(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), under, Vector3.DOWN)
	var turn := 0.0
	for i in range(poly.size()):
		turn += poly[i].x * poly[(i + 1) % poly.size()].y - poly[(i + 1) % poly.size()].x * poly[i].y
	for i in range(poly.size()):
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if a.distance_to(b) < 0.001:
			continue
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x) if turn < 0.0 else Vector2(d.y, -d.x)      # (out of the plate: an outline that goes round as _tramo wants it has turn < 0)
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y), "hormigon", Vector3(n.x, 0.0, n.y))
	slabs += 1

## the joists' ribs under a plate: front to back every `step` of x, cut to the plate's outline `keep` in from its
## edge, none along a line of pillars (`avoid`: their middles); their tops in the plate, as they hang from it
func _nervios(poly: PackedVector2Array, top: float, avoid: Array, step := 0.72, keep := 0.3) -> void:
	_en_marco()
	var y0 := top - SLAB
	var x0 := 1.0e9
	var x1 := -1.0e9
	var z0 := 1.0e9
	var z1 := -1.0e9
	for q: Vector2 in poly:
		x0 = minf(x0, q.x)
		x1 = maxf(x1, q.x)
		z0 = minf(z0, q.y)
		z1 = maxf(z1, q.y)
	var x := x0 + 0.6
	while x < x1 - 0.35:
		var near := false
		for p: Vector2 in avoid:
			if absf(x - p.x) < 0.3:
				near = true
		if not near:
			var line := PackedVector2Array([Vector2(x, z0 - 1.0), Vector2(x, z1 + 1.0)])
			for piece: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(line, poly):
				if piece.size() < 2:
					continue
				var za := minf(piece[0].y, piece[piece.size() - 1].y) + keep
				var zb := maxf(piece[0].y, piece[piece.size() - 1].y) - keep
				if zb - za > 0.3:
					box(x - 0.06, y0 - 0.07, za, 0.12, 0.074, zb - za, "techo")
					ribs += 1
		x += step

## the hollow bricks between two pillars (their middles, the left one first as one sees them from outside): from
## under the ground up to `top`, `rows` rows of air holes in a chequer along the top
func _pano(a: Vector2, b: Vector2, top: float, rows := 4, key = "ladrillo") -> void:
	var ln := _tramo(a, b)
	var xa := PIL / 2.0 - 0.03                    # (a little way into the pillars)
	var xb := ln - PIL / 2.0 + 0.03
	var foot := minf(_tierra(a), _tierra(b)) - 1.0
	var zf := PIL / 2.0 - WALL_IN                 # its outer face
	if xb - xa > 0.1:
		box(xa, foot, zf - WALL_T, xb - xa, top - foot, WALL_T, key)
		var h0 := PIL / 2.0 + 0.1
		var h1 := ln - PIL / 2.0 - 0.1
		var pitch := 0.24
		var n := int((h1 - h0) / pitch)
		var lead := (h1 - h0 - n * pitch) / 2.0 + 0.06
		for row in range(rows):
			var y := top - 0.24 - row * 0.19
			for t in range(n):
				if (t + row) % 2 == 1:
					continue
				var s := h0 + lead + t * pitch
				quad(Vector3(s, y, zf + 0.003), Vector3(s + 0.12, y, zf + 0.003), Vector3(s + 0.12, y + 0.11, zf + 0.003), Vector3(s, y + 0.11, zf + 0.003), HUECO, Vector3(0, 0, 1))
				air_holes += 1
		panos += 1
	_en_marco()

## a hoarding between two pillars: ribbed galvanised sheet up to `sheet_top`, builder's mesh from there to `top`
func _valla(a: Vector2, b: Vector2, sheet_top: float, top: float) -> void:
	var ln := _tramo(a, b)
	var xa := PIL / 2.0
	var xb := ln - PIL / 2.0
	var foot := minf(_tierra(a), _tierra(b)) - 0.4
	box(xa + 0.004, foot, 0.05, xb - xa - 0.008, sheet_top - foot, 0.02, CHAPA)
	var n := int((xb - xa - 0.1) / 0.16)
	for t in range(n):
		var s := xa + 0.05 + (xb - xa - 0.1) * (t + 0.5) / n
		box(s - 0.03, foot + 0.01, 0.07, 0.06, sheet_top - foot - 0.02, 0.012, CHAPA_S)
	box((xa + xb) / 2.0 - 0.02, foot + 0.01, 0.083, 0.04, sheet_top - foot - 0.02, 0.006, 0x8a9092)      # where its two sheets meet
	# the mesh: its upright rods behind, the level ones before them
	var m := int((xb - xa) / 0.15)
	for t in range(1, m):
		box(xa + (xb - xa) * t / m - 0.006, sheet_top + 0.004, 0.052, 0.012, top - sheet_top - 0.008, 0.012, MALLA)
	var rows := int((top - sheet_top) / 0.15)
	for r in range(1, rows):
		box(xa + 0.004, sheet_top + (top - sheet_top) * r / rows - 0.006, 0.066, xb - xa - 0.008, 0.012, 0.012, MALLA)
	_en_marco()

## a neighbour's blind wall along a stretch of the outline itself (a first as one sees it from outside), from
## under the ground up to y1: a hand's breadth thick, three fingers inside the line
func _ciega(a: Vector2, b: Vector2, y1: float, key = "medianera") -> void:
	var ln := _tramo(a, b)
	var foot := minf(_tierra(a), _tierra(b)) - 1.0
	box(0.0, foot, -0.14, ln, y1 - foot, 0.105, key)       # (its outer face a centimetre in from the beams')
	blind += 1
	_en_marco()

## the iron left sticking up from a pillar's head for the floor that never came, rusted
func _esperas(q: Vector2, y: float) -> void:
	_en_marco()
	for k: Array in [[-0.09, -0.09], [0.09, -0.09], [0.09, 0.09], [-0.09, 0.09]]:
		var h := 0.65 + 0.12 * sin(q.x * 3.1 + q.y * 1.7 + float(k[0]) * 20.0)
		bar(Vector3(q.x + float(k[0]), y, q.y + float(k[1])), Vector3(q.x + float(k[0]) * 1.4, y + h, q.y + float(k[1]) * 1.4), 0.018, 0.018, HIERRO_O)
		irons += 1

## what cars and people run into: the outline on the map (any shape), from under the ground up to y1
func _macizo(mine: PackedVector2Array, y1: float) -> void:
	home()
	var idx := Geometry2D.triangulate_polygon(mine)
	for t in range(0, idx.size(), 3):
		_prism([mine[idx[t]], mine[idx[t + 1]], mine[idx[t + 2]]], -3.0, y1)
