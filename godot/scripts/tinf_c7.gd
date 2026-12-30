extends "res://scripts/obra.gd"
## The two old houses on the corner of the Calle del Teniente Infante with the Calle del Salvador, north side, across
## from Tatuajes Veneno (tinf_c22.gd): houses tinf_c7 (the corner) and tinf_c7b (the long one east of it) of the map
## (the user, 8 December 2026: «Si, esas dos»). Both of 1900, renovated: two floors of ochre-beige render on a grey
## skirting, tiled roofs falling to the street with the curved tile-ends along the eaves. One script, two nodes: each
## house is built by its own call (`build(world, hd)` with the map's house), on one level for both (their eaves run on
## as one).
##   - tinf_c7, to the Salvador (from the brick block's party wall to the corner): above, two small windows with brown
##     blinds and the white arms of rolled awnings, then a French window on a little iron balcony with a pot of
##     plants; below, a barred window under a lean-to of white tiles, the meter box, the big brown garage door, the
##     corner's pier;
##   - tinf_c7 round the corner, on the Teniente Infante: one straight front from the corner to tinf_c7b (the map and
##     the Catastro step it out twice; the user, 9 December 2026: «Esta fachada no debería tener 3 niveles»); below,
##     a barred window by the corner (the round traffic mirror on its post before it), a second barred window and the
##     recessed door of wood, then the wide window whose grille bulges out, and the meter box; above, windows with
##     their blinds half down, and the air-conditioner box;
##   - tinf_c7b: a door of wood under a little wall lamp, barred windows, two doors behind striped curtains, the big
##     barred window with its pots of plants, another door at the east end; above, a row of windows with blinds;
##   - a black cable along every front; the roof one band down the Salvador and along the Teniente Infante, hipped
##     where it turns the corner (the town's rule: no sloped side gables, no saw-teeth), cut against the tall brick
##     block to the north and between the two houses.
## The doors are the houses': shut to walkers. No house numbers, no plaques, no shop sign (the real corner has one).
##
## The fifth shortcut comes out here (atajo_sopiss.gd; the user, 13 Dec 2026: «salir por detrás del siguiente
## edificio»): from the yard behind, under tinf_c7 by its old garage, out through the shortcuts' rusted gate on the
## Salvador. So the garage's door is that gate's hole (2.9 m high, about 5.3 m wide; the barred window and the meter
## box moved north of it), the walls the lane crosses have their holes up to the passage's ceiling, the solids leave
## the lane, and tinf_c7b's back corner the lane takes is cut off its outline (its new back wall along the lane).
##
## Sources: Street View, November 2024 (the corner from the Teniente Infante's west stretch, the corner itself, and
## the long fronts from the car before them), and the Catastro (4391003VJ5649S, 4391006VJ5649S: 1900, two floors;
## the corner's open bit of floors 0 is the pavement). Measured on the photos' proportions.
##
## Frame: the town's own (x east, z south), lifted to the level of the fronts' ground: points of the map are points
## here. Along each front (face(a, b)) x runs from a to b and +z comes out to the street.

const HOUSE := "tinf_c7"
const HOUSE_B := "tinf_c7b"
# the map's rings (the self-test and `fits` check them point by point)
const RING_A := [Vector2(72.74, 75.21), Vector2(70.35, 75.49), Vector2(71.88, 66.53), Vector2(77.28, 67.1),
	Vector2(76.39, 71.5), Vector2(81.08, 71.47), Vector2(81.97, 67.6), Vector2(81.3, 70.66), Vector2(84.68, 71.14),
	Vector2(85.41, 75.44), Vector2(75.82, 76.73), Vector2(75.92, 75.79), Vector2(72.71, 76.28)]
const RING_B := [Vector2(85.41, 75.44), Vector2(84.68, 71.14), Vector2(81.3, 70.66), Vector2(81.97, 67.6),
	Vector2(88.69, 68.33), Vector2(88.23, 70.59), Vector2(93.21, 69.81), Vector2(93.34, 71.94), Vector2(97.02, 71.29),
	Vector2(96.95, 68.56), Vector2(103.7, 68.43), Vector2(103.82, 72.76)]
# tinf_c7 as it is built: the map's ring without its steps on the Teniente Infante (the user, 9 December 2026: «Esta
# fachada no debería tener 3 niveles»): from the corner to the party wall with tinf_c7b the front is one straight wall
const FROM_A := 1                         # the shape is RING_A[1 .. 9]: the corner, the Salvador, the yards, the joint
const TO_A := 9
# the shape's edges (i -> i + 1) that face a street, and those shared by the two houses (no wall: one house inside)
const STREET_A := [0, 8]
const SHARED_A := [5, 6, 7]
const STREET_B := [11]
const SHARED_B := [0, 1, 2]
# the street walls, in face order (+z out to the street)
const SALV_N := Vector2(71.88, 66.53)     # the Salvador's wall: its north end (the brick block's party wall)...
const CORNER := Vector2(70.35, 75.49)     # ...and the corner
const JOINT := Vector2(85.41, 75.44)      # the Teniente Infante's front runs straight to the party wall with tinf_c7b...
const JOINT_N := Vector2(84.68, 71.14)    # (the party wall's other end)
const B_END := Vector2(103.82, 72.76)     # ...and tinf_c7b's front to its east party wall
const NORTH_DIR := Vector2(5.4, 0.57)     # the party wall with the brick block (the Salvador's band is cut along it)

const EAVE := 6.0                         # the walls' tops, the eaves (over the level)
const OVER := 0.3                         # the eaves' overhang
const HALF := 1.3                         # from the eaves to the ridge, on the plan
const SLOPE := 0.45                       # the roofs' pitch
const ZOC := 0.9                          # the grey skirting's top
const UPS := 3.85                         # the upper windows' sills
const CABLE := 3.15

const OCRE := 0xd4b48a
const TEJA := 0xa8623f
const HIERRO := 0x1c1c1e
const MADERA := 0x5a3a26
const GLASS := 0x4f5a58
const BLANCO := 0xe8e6e0
const PERSIANA := 0x7a5236               # the brown blinds of the Salvador's side
const PERSIANA_C := 0xb9a27e             # the beige ones of the Teniente Infante

var fits := false
var which := ""                           # HOUSE or HOUSE_B
var openings := 0
var doors := 0
var balconies := 0
var tile_ends := 0
var mirror_at := Vector3.ZERO             # the traffic mirror's post, in the world (the self-test: on the pavement)
var door_spots: Array = []                # [middle on the map, out (unit), sill over the level] of each door
var _ring: Array = []
const LANE := "res://scripts/atajo_sopiss.gd"
const PASS_H := 2.9                       # the shortcut's passage under tinf_c7: its ceiling, over the level
var gate_span := Vector2(1.0, 0.0)        # the shortcut's gate along the Salvador's wall, from SALV_N
const GAR_H := 2.24                       # the garage's opening, over its sill: just over the gate's posts (atajo.gd's leaves are 2.1, the posts 2.2)
const REV := 0.3                          # how deep its jambs are: the gate hangs in the wall, not on it
const GATE_IN := 0.17                     # how far in from the front it hangs (atajo_sopiss.gd's GATE_IN)
var gar_top := 0.0                        # the opening's head, in the world (atajo_sopiss.gd builds the passage's face over it)
var gar_sill := 0.0                       # its sill's top, in the world: the gate stands on it (atajo_sopiss.gd)
var lane_holes := 0                       # (the self-test) the walls the lane goes through
var cut_parts := 0                        # (the self-test) what is left of the outline, once the lane is out of it

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ocre":             # the ochre-beige render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.87, 0.74, 0.56)), 0.08)
		"zocalo":           # the grey skirting
			m = Tex.mat("painted_plaster_wall", Color(0.6, 0.57, 0.52))
		"medianera":        # the party walls and the yards' walls
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.84, 0.77, 0.66)), 0.05)
		"azotea":           # the flat roofs behind the tiles
			m = Tex.mat("painted_plaster_wall", Color(0.55, 0.53, 0.5))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	which = String(hd["id"])
	var want: Array = RING_A if which == HOUSE else RING_B
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
	fits = _ring.size() == want.size()
	if fits:
		for i in range(want.size()):
			if (_ring[i] as Vector2).distance_to(want[i]) > 0.05:
				fits = false
	if not fits:
		push_warning("tinf_c7.gd: the map's ring of %s is not the expected one" % which)
		return
	# one level for both houses: the middle of their fronts' ground
	var lows := 99.0
	var highs := -99.0
	for seg: Array in [[SALV_N, CORNER], [CORNER, JOINT], [JOINT, B_END]]:
		for t in range(5):
			var hh := MapData.height((seg[0] as Vector2).lerp(seg[1], t / 4.0))
			lows = minf(lows, hh)
			highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	var skip: Array = (STREET_A + SHARED_A) if which == HOUSE else (STREET_B + SHARED_B)
	if which == HOUSE:
		_ring = _ring.slice(FROM_A, TO_A + 1)
	var lane = load(LANE)
	var band: PackedVector2Array = lane.band() if lane != null else PackedVector2Array()
	var solids: Array = [PackedVector2Array(_ring)]
	if band.size() > 2:
		solids = []
		for q: PackedVector2Array in Geometry2D.clip_polygons(PackedVector2Array(_ring), band):
			solids.append(q)                       # (the lane runs right across: no holes, only pieces)
		cut_parts = solids.size()
	if which == HOUSE:
		_walls_holed(_ring, skip, lane)               # (the house stands over the passage: holes under its ceiling)
		flat(PackedVector2Array(_ring), EAVE - 0.18, "azotea")
	elif solids.size() > 0:
		var keep: Array = []                           # (tinf_c7b: its back corner off; what of the old outline stays shared or a street)
		for i: int in skip:
			keep.append([_ring[i], _ring[(i + 1) % _ring.size()]])
		var big: PackedVector2Array = solids[0]
		for q: PackedVector2Array in solids:
			if absf(_area(q)) > absf(_area(big)):
				big = q
		_ring = Array(big)
		var skip2: Array = []
		for i in range(_ring.size()):
			var m: Vector2 = ((_ring[i] as Vector2) + (_ring[(i + 1) % _ring.size()] as Vector2)) / 2.0
			for e: Array in keep:
				if Geometry2D.get_closest_point_to_segment(m, e[0], e[1]).distance_to(m) < 0.03:
					skip2.append(i)
					break
		ring_walls(_ring, -1.5, EAVE - 0.14, "medianera", skip2)
		flat(PackedVector2Array(_ring), EAVE - 0.18, "azotea")
		solids = [big]
	if which == HOUSE:
		_salvador()
		_frente()
		_espejo()
		# one band: down the Salvador, hipped round the corner, along the Teniente Infante to the joint
		_band([SALV_N, CORNER, JOINT], ["cut", NORTH_DIR], ["cut", JOINT_N - JOINT], 0)
	else:
		_frente_b()
		_band([JOINT, B_END], ["cut", JOINT_N - JOINT], ["hip0"], 3)
	home()
	_commit()
	for piece: PackedVector2Array in solids:             # (the solids: the outline but for the lane)
		var parts := Geometry2D.decompose_polygon_in_convex(piece)
		if parts.is_empty():                  # (a ring Godot cannot split: its triangles)
			var idx := Geometry2D.triangulate_polygon(piece)
			for t in range(0, idx.size(), 3):
				parts.append(PackedVector2Array([piece[idx[t]], piece[idx[t + 1]], piece[idx[t + 2]]]))
		for part in parts:
			var pts: Array = []
			for q: Vector2 in part:
				pts.append(q)
			_prism(pts, -2.0, EAVE)

func _area(q: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(q.size()):
		s += q[i].x * q[(i + 1) % q.size()].y - q[(i + 1) % q.size()].x * q[i].y
	return s / 2.0

## ring_walls (the inner walls round the ring, out from it, 2.5 cm in), but for the shortcut's lane: under the
## passage's ceiling a hole where it crosses; a shared wall it crosses keeps only its strip over the passage (the
## house next door is gone there); the street fronts are built by hand
func _walls_holed(pts: Array, skip: Array, lane) -> void:
	var area2 := 0.0
	for i in range(pts.size()):
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[(i + 1) % pts.size()]
		area2 += p.x * q.y - q.x * p.y
	var out_as_given := area2 < 0.0
	var top := EAVE - 0.14
	for i in range(pts.size()):
		if i in STREET_A:
			continue
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[(i + 1) % pts.size()]
		var a: Vector2 = p if out_as_given else q
		var b: Vector2 = q if out_as_given else p
		if a.distance_to(b) < 0.001:
			continue
		var d := (b - a).normalized()
		a += Vector2(d.y, -d.x) * 0.025
		b += Vector2(d.y, -d.x) * 0.025
		var sp: Vector2 = lane.span_on_line(a, b, 0.1) if lane != null else Vector2(1.0, 0.0)
		var ln := face(a, b)
		var s0 := clampf(sp.x, 0.0, ln)
		var s1 := clampf(sp.y, 0.0, ln)
		var crossed := sp.y > sp.x and s1 - s0 > 0.01
		if crossed:
			lane_holes += 1
			pieces += 1
			quad(Vector3(s0, PASS_H, 0), Vector3(s1, PASS_H, 0), Vector3(s1, top, 0), Vector3(s0, top, 0), "medianera", Vector3(0, 0, 1))
		if not (i in skip):
			for r: Vector2 in ([Vector2(0.0, s0), Vector2(s1, ln)] if crossed else [Vector2(0.0, ln)]):
				if r.y - r.x > 0.001:
					pieces += 1
					quad(Vector3(r.x, -1.5, 0), Vector3(r.y, -1.5, 0), Vector3(r.y, top, 0), Vector3(r.x, top, 0), "medianera", Vector3(0, 0, 1))
		home()

## where people stand before the wall being built, x along it, `out` m out (on the pavement), over the level
func _pie(x: float, out := 0.4) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, out)
	return MapData.foot(Vector2(p.x, p.z)) - level

# ---------------- the pieces of every front ----------------
## a street wall from a to b with these holes, its grey skirting (cut at the doors) and the cable along it; leaves
## the wall's frame set. `lift`: the skirting's top a hair higher (where it meets another at a convex corner)
func _muro(a: Vector2, b: Vector2, holes: Array, cuts: Array, lift := 0.0, cable := true) -> float:
	var ln := face(a, b)
	masonry(0.0, ln, -1.5, EAVE - 0.05, holes, [], "ocre", "ocre")
	var x := 0.0
	var spans: Array = []
	for c: Vector2 in cuts:
		spans.append([x, c.x])
		x = c.y
	spans.append([x, ln])
	for s: Array in spans:
		if float(s[1]) - float(s[0]) > 0.01:
			box(float(s[0]), -1.0, 0.0, float(s[1]) - float(s[0]), 1.0 + ZOC + lift, 0.02, "zocalo")
	if cable:
		var pts: Array = []
		for k in range(5):
			pts.append(Vector3(ln * k / 4.0, CABLE - 0.04 * sin(PI * k / 4.0), 0.035))
		for k in range(4):
			bar(pts[k], pts[k + 1], 0.022, 0.022, 0x141414)
	return ln

## a barred window below: its frame and glass deep in, the iron cage out, a sill of grey stone
func _reja(r: Rect2) -> void:
	window(r, 0x6a5440, GLASS, 1)
	box(r.position.x + 0.03, r.position.y + 0.03, -DEEP + 0.047, r.size.x - 0.06, r.size.y * 0.55, 0.01, 0xd8d2c4)    # a net curtain behind
	grille(r, 0.12, HIERRO)
	box(r.position.x - 0.05, r.position.y - 0.05, -0.1, r.size.x + 0.1, 0.055, 0.16, 0x8e8a82)
	openings += 1

## a window above: white frames, the blind drawn `drop` of the way down, a thin sill
func _ventana(r: Rect2, blind: int, drop := 0.45) -> void:
	window(r, BLANCO, GLASS, 0)
	var zb := -DEEP + 0.11
	var bh := r.size.y * drop
	box(r.position.x + 0.03, r.end.y - bh, zb, r.size.x - 0.06, bh - 0.03, 0.012, blind)
	var y := r.end.y - bh + 0.04
	while y < r.end.y - 0.06:
		box(r.position.x + 0.04, y, zb + 0.012, r.size.x - 0.08, 0.008, 0.005, (blind & 0xfefefe) >> 1 | 0x202020)
		y += 0.05
	box(r.position.x - 0.04, r.position.y - 0.05, -0.08, r.size.x + 0.08, 0.055, 0.12, 0xbab4a8)
	openings += 1

## the white arms of a rolled-up awning over a window, the awning's roll on top
func _toldo(r: Rect2) -> void:
	var y := r.end.y + 0.12
	box(r.position.x - 0.12, y, 0.02, r.size.x + 0.24, 0.1, 0.1, 0xdedcd4)
	for x: float in [r.position.x - 0.06, r.end.x + 0.06]:
		bar(Vector3(x, r.position.y + r.size.y * 0.35, 0.02), Vector3(x, y + 0.02, 0.55), 0.025, 0.025, 0xf0f0ec)
	bar(Vector3(r.position.x - 0.06, y + 0.02, 0.55), Vector3(r.end.x + 0.06, y + 0.02, 0.55), 0.03, 0.03, 0xf0f0ec)

## a door of wood, deep in its hole: two leaves of panels, a dark gap between, the stone sill flush with the pavement
func _puerta(r: Rect2, hex := MADERA) -> void:
	var z := -DEEP + 0.06
	box(r.position.x, r.position.y, z - 0.06, r.size.x, r.size.y, 0.05, hex)
	var lw := r.size.x / 2.0
	for k in range(2):
		var x0 := r.position.x + k * lw
		for q in [[0.08, 0.25, 0.75], [0.08, 0.95, 0.75], [0.08, 1.6, 0.5]]:
			var ph: float = minf(float(q[2]), r.size.y - float(q[1]) - 0.1)
			if ph > 0.1:
				box(x0 + float(q[0]), r.position.y + float(q[1]), z - 0.012, lw - 2.0 * float(q[0]), ph, 0.012, (hex & 0xfefefe) >> 1 | 0x101010)
	box(r.position.x + lw - 0.008, r.position.y, z - 0.015, 0.016, r.size.y, 0.02, 0x141210)
	box(r.position.x + lw - 0.12, r.position.y + 1.05, z - 0.005, 0.04, 0.12, 0.03, 0xb8a060)      # the knob
	box(r.position.x - 0.03, r.position.y - 0.025, -0.07, r.size.x + 0.06, 0.03, 0.1, 0x9a968e)
	doors += 1
	openings += 1

## a door's hole with the striped curtain hanging in it (the town's summer doors)
func _cortina(r: Rect2, stripes: Array) -> void:
	var z := -DEEP + 0.06
	box(r.position.x, r.position.y, z - 0.06, r.size.x, r.size.y, 0.02, 0x15110d)
	for q in [[r.position.x, 0.06], [r.end.x - 0.06, 0.06]]:
		box(float(q[0]), r.position.y, z - 0.04, float(q[1]), r.size.y, 0.06, MADERA)
	box(r.position.x, r.end.y - 0.07, z - 0.04, r.size.x, 0.07, 0.06, MADERA)
	var n := 12
	var sw := (r.size.x - 0.12) / n
	for k in range(n):
		var sz := z + 0.03 + (0.015 if k % 2 == 0 else 0.0)
		box(r.position.x + 0.06 + k * sw, r.position.y + 0.04, sz, sw, r.size.y - 0.13, 0.012, stripes[k % stripes.size()])
	box(r.position.x + 0.04, r.end.y - 0.1, z + 0.06, r.size.x - 0.08, 0.025, 0.025, 0x9a9a98)
	box(r.position.x - 0.03, r.position.y - 0.025, -0.07, r.size.x + 0.06, 0.03, 0.1, 0x9a968e)
	doors += 1
	openings += 1

## the meter box on the wall, white
func _contador(x: float, y: float) -> void:
	box(x, y, 0.0, 0.34, 0.42, 0.08, 0xe6e4de)
	box(x + 0.03, y + 0.03, 0.08, 0.28, 0.36, 0.006, 0xd2d0ca)

# ---------------- tinf_c7: to the Salvador ----------------
func _salvador() -> void:
	var w1 := Rect2(1.6, 1.05, 1.3, 1.1)                  # the barred window under its lean-to (north of the gate)
	var lane = load(LANE)
	gate_span = Vector2(3.54, 8.82)
	var ends: Array = lane.gate_ends() if lane != null else []
	if ends.size() == 3:                                  # (where the lane's sides end on this front: the opening is theirs)
		var fdg := (CORNER - SALV_N).normalized()
		gate_span = Vector2(((ends[0] as Vector2) - SALV_N).dot(fdg), ((ends[1] as Vector2) - SALV_N).dot(fdg))
	if gate_span.y <= gate_span.x:
		gate_span = Vector2(3.37, 8.63)
	# the old garage, now the shortcut's gate (atajo_sopiss.gd): an opening as wide as the lane and as tall as the gate
	# (the user, 13 Dec 2026: «parece pegado encima de mala manera, no queda muy orgánico con el resto del edificio»)
	var gf := 1.0e9                                       # (the pavement's top along the opening: its lowest, the sill on it)
	for k in range(5):
		gf = minf(gf, _pie(lerpf(gate_span.x, gate_span.y, k / 4.0), 0.06) + 0.005)
	var gar := Rect2(gate_span.x, gf, gate_span.y - gate_span.x, GAR_H)
	gar_top = level + gar.end.y
	# the passage's floor behind it is the yard's, lower than the pavement: the sill slopes down to it, worn, as a
	# garage's does (the gate stands on it where it hangs)
	var fdm := (CORNER - SALV_N).normalized()
	var y_in := MapData.height(SALV_N + fdm * gar.get_center().x + Vector2(fdm.y, -fdm.x) * REV) - level + 0.035
	var y_gate := lerpf(gar.position.y, y_in, GATE_IN / REV)
	gar_sill = level + y_gate + 0.002
	var u1 := Rect2(1.05, UPS, 0.75, 1.25)
	var u2 := Rect2(3.3, UPS, 0.75, 1.25)
	var fw := Rect2(6.4, 3.25, 0.95, 2.25)                # the French window over the garage
	var ln := _muro(SALV_N, CORNER, [w1, gar, u1, u2, fw], [Vector2(gar.position.x, gar.end.x)], 0.0)
	_reja(w1)
	# the lean-to of white tiles over it, on thin white arms
	var tw := w1.size.x + 0.5
	var t0 := w1.position.x - 0.25
	var ty := w1.end.y + 0.3
	quad(Vector3(t0, ty, 0.01), Vector3(t0 + tw, ty, 0.01), Vector3(t0 + tw, ty - 0.14, 0.42), Vector3(t0, ty - 0.14, 0.42), 0xf2f0ea, Vector3(0, 0.95, 0.3).normalized())
	quad(Vector3(t0, ty - 0.03, 0.01), Vector3(t0, ty - 0.17, 0.42), Vector3(t0 + tw, ty - 0.17, 0.42), Vector3(t0 + tw, ty - 0.03, 0.01), 0xd8d6d0, Vector3(0, -0.95, -0.3).normalized())
	box(t0, ty - 0.19, 0.4, tw, 0.05, 0.03, 0xe0ded8)
	for x: float in [t0 + 0.12, t0 + tw - 0.12]:
		bar(Vector3(x, ty - 0.5, 0.01), Vector3(x, ty - 0.16, 0.38), 0.02, 0.02, 0xf0f0ec)
	_contador(0.5, 1.25)
	# the opening: the steel beam it was widened under, painted dark, its face just out of the render; a concrete sill
	# the gate stands on, worn to the pavement; the jambs rendered and skirted as the front is, along the lane
	box(gar.position.x - 0.14, gar.end.y - 0.004, -REV + 0.004, gar.size.x + 0.28, 0.164, REV + 0.008, 0x3e3936)      # (4 mm under the opening's head)
	var s0 := gar.position.x + 0.004
	var s1 := gar.end.x - 0.004
	var ys := gar.position.y + 0.002
	quad(Vector3(s0, ys, 0.03), Vector3(s1, ys, 0.03), Vector3(s1, y_in, -REV), Vector3(s0, y_in, -REV), 0x86827a, Vector3(0, REV, ys - y_in + 0.001).normalized())
	quad(Vector3(s0 - 0.004, ys - 0.6, 0.03), Vector3(s1 + 0.004, ys - 0.6, 0.03), Vector3(s1 + 0.004, ys, 0.03), Vector3(s0 - 0.004, ys, 0.03), "zocalo", Vector3(0, 0, 1))      # (its face down to the pavement, skirted as the front)
	# the gate's head: a flat bar of the same dark iron as its frame, from its leaves' top to the beam, where it hangs
	box(gar.position.x + 0.004, y_gate + 2.172, -GATE_IN - 0.03, gar.size.x - 0.008, gar.end.y - y_gate - 2.18, 0.06, 0x3a2e28)
	_jambas(gar, lane)
	face(SALV_N, CORNER)                                   # (back on the front: _jambas works on the map)
	doors += 1
	openings += 1
	# above: the two small windows with their awnings' arms, the French window on its balcony
	_ventana(u1, PERSIANA, 0.5)
	_toldo(u1)
	_ventana(u2, PERSIANA, 0.5)
	_toldo(u2)
	_balcon(fw, 1.45, 0.38)
	if ln < 9.0:
		fits = false

## the garage's two jambs, REV deep into the wall along the lane (the passage's walls run at a slant to the front):
## render over them, the grey skirting at their foot, a few mm into the opening off the passage's own walls
func _jambas(gar: Rect2, lane) -> void:
	var fd := (CORNER - SALV_N).normalized()
	var inn := Vector2(fd.y, -fd.x)                       # (into the house: the front's -z)
	var tg := inn
	var ends: Array = lane.gate_ends() if lane != null else []
	if ends.size() == 3:
		tg = -(ends[2] as Vector2)                         # (in from the street, along the passage's walls)
	var dep := REV / maxf(tg.dot(inn), 0.3)
	home()
	for e: float in [gar.position.x, gar.end.x]:
		var into_gap := fd if e == gar.position.x else -fd
		for lay: Array in [[0.012, ZOC, gar.end.y + 0.02, "ocre"], [0.016, gar.position.y - 0.05, ZOC, "zocalo"]]:
			var p0: Vector2 = SALV_N + fd * e + into_gap * float(lay[0]) - tg * 0.02      # (2 cm out: over the passage wall's own end)
			var p1: Vector2 = p0 + tg * (dep + 0.02)
			var y0: float = lay[1]
			var y1: float = lay[2]
			quad(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, y1, p1.y), Vector3(p0.x, y1, p0.y), lay[3], Vector3(into_gap.x, 0.0, into_gap.y))

## a French window on a little balcony of iron: the slab, the rail with its curls, a pot of plants
func _balcon(r: Rect2, bw: float, out: float) -> void:
	window(r, BLANCO, GLASS, 0)
	var zb := -DEEP + 0.11
	box(r.position.x + 0.03, r.end.y - 0.6, zb, r.size.x - 0.06, 0.57, 0.012, PERSIANA_C)               # its blind, up
	openings += 1
	var c := r.position.x + r.size.x / 2.0
	var b0 := c - bw / 2.0
	var y0 := r.position.y
	box(b0, y0 - 0.12, 0.004, bw, 0.12, out, 0xb6b0a4)
	var top := 0.95
	var zf := out - 0.04
	box(b0 + 0.02, y0 + top - 0.03, zf - 0.02, bw - 0.04, 0.03, 0.04, HIERRO)
	box(b0 + 0.02, y0 + 0.04, zf - 0.012, bw - 0.04, 0.02, 0.024, HIERRO)
	var nr := int((bw - 0.04) / 0.11)
	for i in range(nr + 1):
		var x := b0 + 0.02 + (bw - 0.04) * i / nr
		box(x - 0.006, y0 + 0.04, zf - 0.006, 0.012, top - 0.07, 0.012, HIERRO)
	for i in range(nr):                                    # the curls under the handrail
		var x := b0 + 0.02 + (bw - 0.04) * (i + 0.5) / nr
		_anillo(Vector3(x, y0 + top - 0.13, zf), 0.045)
	for x: float in [b0 + 0.02, b0 + bw - 0.02]:
		box(x - 0.012, y0 + top - 0.03, 0.0, 0.024, 0.03, zf, HIERRO)
		box(x - 0.006, y0 + 0.04, 0.0, 0.012, top - 0.07, zf, HIERRO)
	# the pot hung on the rail, its plants spilling over
	box(c - 0.2, y0 + top - 0.3, zf + 0.02, 0.4, 0.2, 0.16, 0x9a5a3a)
	for q in [[-0.14, 0.13], [0.0, 0.16], [0.13, 0.12], [-0.05, 0.1]]:
		ball(Vector3(c + float(q[0]), y0 + top - 0.08, zf + 0.1), float(q[1]), 0x4e7a34, 0.8, 8, 5)
	ball(Vector3(c + 0.05, y0 + top - 0.42, zf + 0.16), 0.11, 0x5a8a3c, 1.3, 8, 5)
	balconies += 1

## a little ring of iron facing out (the rails' curls), its middle at c
func _anillo(c: Vector3, r: float) -> void:
	var n := 8
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		bar(Vector3(c.x + r * cos(a0), c.y + r * sin(a0), c.z), Vector3(c.x + r * cos(a1), c.y + r * sin(a1), c.z), 0.011, 0.011, HIERRO)

# ---------------- tinf_c7: the Teniente Infante ----------------
## one straight front from the corner to the joint: below, a barred window by the corner (the traffic mirror before
## it), a second barred window and the recessed door of wood, then the wide window with the bulging grille and the
## meter box; above, windows with their blinds half down and the air-conditioner box
func _frente() -> void:
	var r1 := Rect2(1.15, 1.05, 0.95, 1.1)
	var r2 := Rect2(2.7, 1.05, 0.9, 1.1)
	var dx := 4.5
	var df := _pie(dx + 0.45) + 0.005
	var dr := Rect2(dx, df, 0.9, 2.25 - df)
	var bw := Rect2(10.7, 1.0, 2.0, 1.25)                 # the wide window with the bulging grille
	var u1 := Rect2(1.2, UPS, 0.8, 1.2)
	var u2 := Rect2(2.75, UPS, 0.8, 1.2)
	var u3 := Rect2(7.6, UPS, 0.9, 1.2)
	var u4 := Rect2(11.35, 3.7, 1.5, 1.35)
	_muro(CORNER, JOINT, [r1, r2, dr, bw, u1, u2, u3, u4], [Vector2(dr.position.x, dr.end.x)])
	_reja(r1)
	_reja(r2)
	_puerta(dr, 0x6a4a34)
	_spot(dr)
	_abombada(bw, [0x3e6a2e, 0x6a8a3a])
	_contador(13.25, 1.25)
	_ventana(u1, PERSIANA_C, 0.4)
	_ventana(u2, PERSIANA_C, 0.35)
	_ventana(u3, PERSIANA_C, 0.4)
	_ventana(u4, PERSIANA_C, 0.55)
	box(3.95, 4.15, 0.0, 0.8, 0.56, 0.28, 0xe2e2de)                     # the air-conditioner box on its brackets
	box(4.0, 4.2, 0.28, 0.7, 0.46, 0.004, 0xcfcfcb)
	box(4.17, 4.25, 0.284, 0.36, 0.36, 0.004, 0x9a9a98)                               # its fan's grille
	for x: float in [4.02, 4.68]:
		bar(Vector3(x, 4.15, 0.0), Vector3(x, 4.15, 0.3), 0.03, 0.03, 0x8a8a88)
	bar(Vector3(4.0, 4.3, 0.05), Vector3(3.8, 2.6, 0.05), 0.03, 0.03, 0xdedcd6)                         # its pipe down

## the wide window with the grille that bulges out: its frame and glass deep in, the cage curving out, a band of
## white squares along its head; pots on the sill behind the bars if `plants`
func _abombada(r: Rect2, plants: Array) -> void:
	window(r, 0x6a5440, GLASS, 1)
	box(r.position.x + 0.03, r.position.y + 0.03, -DEEP + 0.047, r.size.x - 0.06, r.size.y * 0.6, 0.01, 0xd8d2c4)
	box(r.position.x - 0.05, r.position.y - 0.05, -0.1, r.size.x + 0.1, 0.055, 0.45, 0x8e8a82)            # the sill, out under the bulge
	var x0 := r.position.x - 0.06
	var x1 := r.end.x + 0.06
	var y0 := r.position.y + 0.02
	var y1 := r.end.y + 0.05
	var n := int((x1 - x0) / 0.12)
	for i in range(n + 1):                                 # the uprights, bowed out at the foot
		var x := x0 + (x1 - x0) * i / n
		bar(Vector3(x, y0, 0.3), Vector3(x, y0 + 0.45, 0.3), 0.022, 0.022, HIERRO)
		bar(Vector3(x, y0 + 0.45, 0.3), Vector3(x, y1, 0.12), 0.022, 0.022, HIERRO)
	for q in [[y0, 0.3], [y0 + 0.45, 0.3], [y1 - 0.25, 0.12 + 0.18 * 0.25 / (y1 - y0 - 0.45)], [y1, 0.12]]:
		box(x0, float(q[0]) - 0.006, float(q[1]) - 0.02, x1 - x0, 0.012, 0.04, HIERRO)
	for y: float in [y0, y0 + 0.45]:                       # the cage's returns to the wall
		for x: float in [x0, x1]:
			box(x - 0.011, y - 0.006, 0.0, 0.022, 0.012, 0.3, HIERRO)
	for x: float in [x0, x1]:
		box(x - 0.011, y1 - 0.006, 0.0, 0.022, 0.012, 0.12, HIERRO)
	var ns := int((x1 - x0) / 0.16)                        # the band of white squares along the head
	for i in range(ns):
		box(x0 + (x1 - x0) * (i + 0.15) / ns, y1 - 0.2, 0.125, (x1 - x0) * 0.7 / ns, 0.12, 0.012, 0xecebe6)
	for k in range(plants.size() + 1):
		var px := r.position.x + 0.3 + (r.size.x - 0.6) * k / maxf(1.0, plants.size())
		box(px - 0.1, r.position.y, 0.06, 0.2, 0.18, 0.18, 0x9a5a3a)
		ball(Vector3(px, r.position.y + 0.3, 0.15), 0.16, plants[k % plants.size()], 0.9, 8, 5)
	openings += 1

# ---------------- tinf_c7b: its front ----------------
func _frente_b() -> void:
	var holes: Array = []
	var cuts: Array = []
	var ds: Array = []
	for q in [[0.35, "puerta"], [4.4, "cortina"], [10.6, "cortina"], [15.25, "puerta"]]:
		var dx: float = float(q[0])
		var df := 0.0
		face(JOINT, B_END)
		df = _pie(dx + 0.45) + 0.005
		var r := Rect2(dx, df, 0.9, 2.25 - df)
		holes.append(r)
		cuts.append(Vector2(r.position.x, r.end.x))
		ds.append([r, q[1]])
	var bars := [Rect2(2.4, 1.05, 0.95, 1.15), Rect2(12.8, 1.05, 0.95, 1.15), Rect2(17.0, 1.05, 0.9, 1.1)]
	var big := Rect2(6.9, 1.0, 2.1, 1.3)
	var ups := [Rect2(0.4, UPS, 0.85, 1.2), Rect2(2.45, UPS, 0.85, 1.2), Rect2(4.45, UPS, 0.85, 1.2),
		Rect2(7.25, 3.7, 1.45, 1.35), Rect2(10.65, UPS, 0.85, 1.2), Rect2(12.85, UPS, 0.85, 1.2),
		Rect2(15.3, UPS, 0.85, 1.2), Rect2(17.05, UPS, 0.8, 1.2)]
	_muro(JOINT, B_END, holes + bars + [big] + ups, cuts)
	var stripes := [[0x2e5a8a, 0xe6e2d8, 0x2e5a8a, 0xd8b84a, 0xe6e2d8, 0x8a2a2a], [0x6a3a6a, 0xe6e2d8, 0x3a7a5a, 0xe6e2d8, 0xc8a050, 0xe6e2d8]]
	var nc := 0
	for e: Array in ds:
		var r: Rect2 = e[0]
		if String(e[1]) == "puerta":
			_puerta(r, 0x5e4a3c if r.position.x < 1.0 else MADERA)
		else:
			_cortina(r, stripes[nc % 2])
			nc += 1
		_spot(r)
	for r: Rect2 in bars:
		_reja(r)
	_abombada(big, [0x3e6a2e, 0x7a9a40, 0x4a7a30])
	for i in range(ups.size()):
		_ventana(ups[i], PERSIANA_C, [0.4, 0.55, 0.3, 0.5, 0.45, 0.35, 0.6, 0.4][i])
	_contador(1.45, 1.25)
	# the little wall lamp over the first door
	box(0.72, 2.42, 0.0, 0.16, 0.08, 0.06, 0x2a2a2a)
	box(0.74, 2.5, 0.02, 0.12, 0.2, 0.12, 0xe8e4d0)
	box(0.72, 2.7, 0.0, 0.16, 0.04, 0.16, 0x2a2a2a)

## the self-test's record of a door: its middle on the map, out from it, and its sill over the level
func _spot(r: Rect2) -> void:
	var m: Vector3 = _xf * Vector3(r.position.x + r.size.x / 2.0, 0.0, 0.0)
	var o: Vector3 = _xf.basis * Vector3(0.0, 0.0, 1.0)
	door_spots.append([Vector2(m.x, m.z), Vector2(o.x, o.z).normalized(), r.position.y])

# ---------------- the traffic mirror on the corner ----------------
## the round convex mirror on its grey post, on the pavement before the first stretch, looking down the Salvador
func _espejo() -> void:
	_street_post(_draw_espejo,"espejo")

func _draw_espejo() -> void:
	face(CORNER, JOINT)
	var p: Vector3 = _xf * Vector3(0.55, 0.0, 0.55)
	home()
	var g := MapData.foot(Vector2(p.x, p.z)) - level
	mirror_at = Vector3(p.x, g + level, p.z)
	drum(Vector3(p.x, g, p.z), 0.04, 0.035, 2.75, 0x8c8e90, 10)
	# the mirror's own frame: its y looks south-west, along the corner's diagonal
	var look := Vector3(-0.6, 0.0, 0.8).normalized()
	var side := Vector3.UP.cross(look).normalized()
	_xf = Transform3D(Basis(side, look, Vector3.DOWN), Vector3(p.x, g + 2.45, p.z) + look * 0.06)
	drum(Vector3(0.0, -0.05, 0.0), 0.31, 0.31, 0.06, 0xd8d6d0, 18)
	ball(Vector3(0.0, 0.0, 0.0), 0.28, 0xc4ccd0, 0.28, 16, 6)
	home()
	bar(Vector3(p.x, g + 2.45, p.z), Vector3(p.x, g + 2.45, p.z) + look * 0.04, 0.06, 0.06, 0x8c8e90)
	solid(Vector3(p.x, g + 1.4, p.z), Vector3(0.09, 2.8, 0.09))

# ---------------- the roofs ----------------
## A band of tiled roof along the street walls `chain` (points in face order: the street on +z of face(a, b)): its
## eaves OVER out from the walls, its ridge HALF in from the eaves, its back eaves HALF further; where the chain turns
## a corner the two slopes meet on the hip over it. `start` and `finish`: how each end finishes --
##   ["hip", wall]  a hip over the end, OVER beyond it (wall: how long the end's own wall to the street is, for the
##                  soffit under the overhang);
##   ["hip0"]       a hip right at the end (a party wall);
##   ["cut", dir]   cut along the line through the end point running `dir` (against a taller neighbour, or where the
##                  next house's band carries on).
## `k` lifts this band's soffits apart from the others' (no two coplanar). `shown`: where the last stretch's wall
## ends, if the band runs on beyond it: its eaves' soffit and tile-ends stop there.
func _band(chain: Array, start: Array, finish: Array, k: int, shown := Vector2.INF) -> void:
	home()                                                     # (the town's frame: the chain's points are the map's)
	var n := chain.size() - 1
	var ds: Array = []
	var os: Array = []
	for i in range(n):
		var d: Vector2 = ((chain[i + 1] as Vector2) - (chain[i] as Vector2)).normalized()
		ds.append(d)
		os.append(Vector2(-d.y, d.x))
	var offs := [OVER, OVER - HALF, OVER - 2.0 * HALF]       # the eaves, the ridge, the back eaves (out from the walls)
	var ye := EAVE - OVER * SLOPE
	var ys := [ye, ye + HALF * SLOPE, ye]
	var lines: Array = [[], [], []]
	for j in range(3):
		var off: float = offs[j]
		for v in range(n + 1):
			var p: Vector2 = chain[v]
			var q: Vector2
			if v == 0:
				q = _end(p, ds[0], os[0], off, start, -1.0, j)
			elif v == n:
				q = _end(p, ds[n - 1], os[n - 1], off, finish, 1.0, j)
			else:
				var a: Vector2 = p + (os[v - 1] as Vector2) * off
				var b: Vector2 = p + (os[v] as Vector2) * off
				var x = Geometry2D.line_intersects_line(a, ds[v - 1], b, ds[v])
				q = x if x != null else (a + b) / 2.0
			(lines[j] as Array).append(Vector3(q.x, ys[j], q.y))
	var E: Array = lines[0]
	var R: Array = lines[1]
	var B: Array = lines[2]
	# a ridge that ends before it begins (a stretch too short for its hips) becomes a point
	for i in range(n):
		var a3: Vector3 = R[i]
		var b3: Vector3 = R[i + 1]
		if Vector2(b3.x - a3.x, b3.z - a3.z).dot(ds[i]) < 0.0:
			if i == n - 1:
				R[i + 1] = a3
			elif i == 0:
				R[i] = b3
	for i in range(n):
		roof([E[i], E[i + 1], R[i + 1], R[i]])
		roof([R[i], R[i + 1], B[i + 1], B[i]])
		if (R[i] as Vector3).distance_to(R[i + 1]) > 0.1:
			ridge(R[i], R[i + 1])
	for v in range(1, n):                                      # the hips over the corners
		ridge(E[v], R[v])
	for e: Array in [[start, 0], [finish, n]]:
		var mode: String = String((e[0] as Array)[0])
		var v: int = e[1]
		if mode == "hip" or mode == "hip0":
			roof([E[v], R[v], B[v]])
			ridge(E[v], R[v])
			ridge(B[v], R[v])
	# the soffits under the eaves, and the tile-ends along them
	var sy := ye - 0.02 - 0.005 * k
	for i in range(n):
		var w0: Vector2 = chain[i]
		var w1: Vector2 = chain[i + 1]
		if i == 0 and String(start[0]) == "hip":
			w0 -= (ds[0] as Vector2) * OVER
		if i == n - 1 and String(finish[0]) == "hip":
			w1 += (ds[n - 1] as Vector2) * OVER
		var e0: Vector3 = E[i]
		var e1: Vector3 = E[i + 1]
		if i == n - 1 and shown != Vector2.INF:
			w1 = shown
			var es: Vector2 = shown + (os[i] as Vector2) * OVER
			e1 = Vector3(es.x, ye, es.y)
		quad(Vector3(w0.x, sy, w0.y), Vector3(w1.x, sy, w1.y), Vector3(e1.x, sy, e1.z), Vector3(e0.x, sy, e0.z), "ocre", Vector3.DOWN)
		var run := Vector2(e1.x - e0.x, e1.z - e0.z)
		var nt := int(run.length() / 0.22)
		var o2: Vector2 = os[i]
		for t in range(nt):
			var p2 := Vector2(e0.x, e0.z) + run * (t + 0.5) / nt + o2 * 0.02
			ball(Vector3(p2.x, ye + 0.02, p2.y), 0.075, TEJA, 0.7, 8, 4)
			tile_ends += 1
	for e: Array in [[start, 0, -1.0], [finish, n - 1, 1.0]]:
		var sp: Array = e[0]
		if String(sp[0]) != "hip" or float(sp[1]) <= 0.0:
			continue
		var i: int = e[1]
		var p: Vector2 = chain[0] if i == 0 and float(e[2]) < 0.0 else chain[n]
		var d: Vector2 = (ds[i] as Vector2) * float(e[2])
		var inn: Vector2 = -(os[i] as Vector2) * (float(sp[1]) + OVER)
		var q0 := p + d * OVER
		quad(Vector3(p.x, sy, p.y), Vector3(q0.x, sy, q0.y), Vector3(q0.x + inn.x, sy, q0.y + inn.y), Vector3(p.x + inn.x, sy, p.y + inn.y), "ocre", Vector3.DOWN)

## a band's line at one of its ends: `off` out from the wall's line through p (running d, out o); sgn -1 at the
## start, +1 at the finish; j: 0 the eaves, 1 the ridge, 2 the back eaves
func _end(p: Vector2, d: Vector2, o: Vector2, off: float, mode: Array, sgn: float, j: int) -> Vector2:
	var base := p + o * off
	match String(mode[0]):
		"hip":
			return base + d * sgn * (OVER - HALF if j == 1 else OVER)
		"hip0":
			return base - d * sgn * (HALF if j == 1 else 0.0)
		"cut":
			var x = Geometry2D.line_intersects_line(base, d, p, (mode[1] as Vector2).normalized())
			return x if x != null else base
	return base
