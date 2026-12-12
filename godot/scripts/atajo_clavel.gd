extends "res://scripts/obra.gd"
## The first shortcut (atajo.gd): the yard behind the corner of the Avenida de la Constitución with the Calle del
## Clavel. On the map it was open ground, a way through for cars; in the town it is shut, by a new wall of orange brick
## along the Clavel with its narrow grey door, and on the Avenida by a gate in the passage between two houses (the
## user, 12 Dec 2026, with two pictures from Street View and the map: «En esta zona Texturas la ha dejado pasable y
## libre para circular, en la realidad está bloqueada por muros», «Un camino bloqueado por barreras rompibles que
## permiten atajar una calle. Se podría hacer aquí?»). Both ways in are the shortcuts' rusted gate, the same as every
## shortcut's: driven at hard, it bursts.
##
## Inside, one lane (the user, after the first try: «Me gustaría que fuese más encauzado, casi sobre railes, más
## pasillero ... ahí veo muchos recovecos y curvas cerradas donde te puedes quedar atrapado, además de portones muy
## estrechos»): 4.6 m wide, straight in from the Avenida and then one open curve out onto the Clavel, between smooth
## unbroken walls you slide along; the rest of the yard is shut off behind them. The walls are the backs of the
## neighbours' patios, each its own («que parezcan patios orgánicos, aunque sin colisión (puertas, persianas, con
## suelo, ...)»): whitewash with its painted plinth, old brick, ochre and pink plaster, cement block; their doors,
## windows with roller blinds and shutters, pots, a gas bottle, the floor of each patio under the lane. Only the walls'
## smooth solids stop you; the rest is paint. Across the lane, washing lines; on it, a table and chairs and the like,
## that fly off as you go through (atajo.gd).
##
## Lined up with the Travesía de Alemania across the Avenida, and out onto the Clavel heading east (the user, after
## the lane: «me faltaría quizás nivelarlo para que lo puedas coger directamente viniendo de travesía Alemania
## (izquierda) y quitarle un poco el borde en calle clavel para poder salir más en dirección a la calle y no perder
## velocidad»): the mouth 7.5 m wide where the Travesía's line crosses the Avenida, the curve an 18 m radius, the last
## stretch 36° east of north and the Clavel's gate 2 m longer towards cla_6.
##
## The houses round it are Texturas's (constitucion_*, cla_6, clavel_604); this builds only in the two gaps and the
## yard, on the corners of their rings in map.json. constitucion_54's north edge was pulled back to widen the Avenida's
## mouth (Texturas, at the user's word: «Si, pídeselo»), and cut again to line the mouth up with the Travesía. No rebake: the yard is the map's own ground.
##
## Frame: the town's own (x, z on the map, y the height), this place standing at its origin.

const Atajo = preload("res://scripts/atajo.gd")

# the wall along the Clavel: from constitucion_60's corner to cla_6's (the corners of their rings in map.json)
const WALL_A := Vector2(96.8, -235.89)
const WALL_B := Vector2(121.56, -229.36)
const WALL_IN := 0.03                     # its street face this far behind the houses' fronts
const WALL_T := 0.25
const WALL_H := 2.4
const DOOR_AT := 6.6                      # the narrow grey door of the picture
const DOOR_W := 0.9
# the mouth on the Avenida: from constitucion_58's corner to constitucion_54's (its north-west corner cut off square to
# its front, where the Travesía de Alemania's line, (80.8,-218.2) to (90.0,-216.3), comes across the Avenida)
const PASS_A := Vector2(91.69, -221.7)
const PASS_B := Vector2(92.65, -214.22)
const CORNER_58 := Vector2(97.56, -222.32)  # where the mouth's two sides end and the lane's walls begin
const CORNER_54 := Vector2(100.54, -215.22)  # (the end of 54's cut edge, on its old north wall)
# the lane: its middle a curve from the end of the mouth round to the Clavel, 4.6 m wide (5.2 m by the mouth),
# opening to 6 m at the end, where it leaves 36° east of north, towards the Clavel's way east
const LANE := [Vector2(97.0, -217.5), Vector2(108.0, -217.8), Vector2(112.5, -224.0), Vector2(117.07, -230.38)]
const HALF := 2.3
const HALF_START := 2.6
const HALF_END := 3.0
const INNER_FROM := 6.0                   # the inner wall from 58's corner to the lane this far in: a long taper
const SIDE_T := 0.22                      # the patio walls' thickness
const STEPS := 40

var shortcut: Node3D                       # the atajo.gd that does the gates and the things
var gate_clavel: Dictionary = {}
var gate_avenida: Dictionary = {}
var walls := 0
var path: Array[Vector2] = []              # the lane's middle, the Avenida's gate to the Clavel's (for the tests)
var halves: Array[float] = []
var patios := 0
var gate_t := Vector2.ZERO                 # the Clavel's gate along the wall: from, to
var _first_in := Vector2.ZERO              # the inner wall's first point past 58's corner (the mouth's floor reaches it)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the new orange brick of the Clavel's wall, bare
			m = Tex.mat("red_brick_03", Color(1.2, 0.78, 0.56))
		"albardilla":       # its coping of fired clay
			m = Tex.mat("granular_concrete", Color(0.78, 0.5, 0.34))
		"cal":              # the patios' walls: whitewash
			m = Tex.mat("white_plaster_02", Color(1.08, 1.08, 1.04))
		"zocalo":           # its plinth, painted
			m = Tex.mat("painted_plaster_wall", Color(0.52, 0.6, 0.7))
		"ocre":
			m = Tex.mat("painted_plaster_wall", Color(1.15, 0.86, 0.56))
		"rosa":
			m = Tex.mat("painted_plaster_wall", Color(1.12, 0.8, 0.76))
		"viejo":            # old brick, darker than the Clavel's
			m = Tex.mat("medieval_red_brick", Color(0.95, 0.9, 0.88))
		"bloque":           # cement block, and every wall's back
			m = Tex.mat("granular_concrete", Color(0.82, 0.82, 0.79))
		"remate":           # the plastered walls' white top
			m = Tex.mat("granular_concrete", Color(0.97, 0.96, 0.92))
		"suelo_a":          # the patios' floors
			m = Tex.mat("granite_tile_04", Color(1.0, 0.95, 0.9))
		"suelo_b":
			m = Tex.mat("square_cobblestone", Color(0.95, 0.92, 0.88))
		"suelo_c":
			m = Tex.mat("granular_concrete", Color(0.78, 0.77, 0.74))
		"suelo_d":
			m = Tex.mat("granite_tile_03", Color(1.05, 0.9, 0.8))
		_:
			return super(key)
	_mats[key] = m
	return m

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_clavel.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "AtajoClavel"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	var sides := _lane()
	_wall()
	_patios(sides)
	_commit()
	shortcut = Atajo.make(W, "clavel")
	var d := (WALL_B - WALL_A).normalized()
	var into := Vector2(-d.y, d.x)                 # (south, into the yard)
	var mid_t := WALL_IN + WALL_T / 2.0
	gate_clavel = shortcut.gate(WALL_A + d * gate_t.x + into * mid_t, WALL_A + d * gate_t.y + into * mid_t, -into)
	var pd := (PASS_B - PASS_A).normalized()
	var east := Vector2(pd.y, -pd.x)
	gate_avenida = shortcut.gate(PASS_A + pd * 0.02 + east * 0.1, PASS_B - pd * 0.02 + east * 0.1, east)
	_garden()
	# the streets keep their benches, bins and parked cars out of the two gates' way, along the lines in and out
	if W.get("sin_muebles") != null:
		var n_ := path.size()
		var ins := path[0] - (path[1] - path[0]).normalized() * 3.0
		var outs := path[n_ - 1] + (path[n_ - 1] - path[n_ - 3]).normalized() * 3.0
		for q: Vector2 in [ins, outs]:
			W.sin_muebles.append(Rect2(q - Vector2(3.5, 3.5), Vector2(7.0, 7.0)))

# ================= the lane =================
func _bez(t: float) -> Vector2:
	var u := 1.0 - t
	return u * u * u * LANE[0] + 3.0 * u * u * t * LANE[1] + 3.0 * u * t * t * LANE[2] + t * t * t * LANE[3]

## how far into the yard a point stands from the Clavel wall's middle line (negative: in the wall or the street)
func _from_wall(p: Vector2) -> float:
	var d := (WALL_B - WALL_A).normalized()
	return (p - WALL_A).dot(Vector2(-d.y, d.x)) - (WALL_IN + WALL_T / 2.0)

func _wall_t(p: Vector2) -> float:
	return (p - WALL_A).dot((WALL_B - WALL_A).normalized())

## The lane's middle and its two walls: the inner one (constitucion_58's side, then 60's) and the outer one (54's,
## then cla_6's), each from the mouth's corner to the Clavel wall's middle line, smooth all the way.
func _lane() -> Array:
	var mids: Array[Vector2] = []
	for i in range(STEPS + 1):
		mids.append(_bez(float(i) / STEPS))
	# the last stretch reaches the Clavel wall's middle line exactly
	var cut := mids.size() - 1
	for i in range(1, mids.size()):
		if _from_wall(mids[i]) <= 0.0:
			var f := _from_wall(mids[i - 1]) / (_from_wall(mids[i - 1]) - _from_wall(mids[i]))
			mids[i] = mids[i - 1].lerp(mids[i], f)
			cut = i
			break
	mids.resize(cut + 1)
	var inner: Array[Vector2] = [CORNER_58]
	var outer: Array[Vector2] = [CORNER_54]
	var run := 0.0
	var total := 0.0
	for i in range(1, mids.size()):
		total += mids[i].distance_to(mids[i - 1])
	path.clear()
	path.append(PASS_A.lerp(PASS_B, 0.5))
	for i in range(mids.size()):
		if i > 0:
			run += mids[i].distance_to(mids[i - 1])
		var tg := (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var to_in := Vector2(tg.y, -tg.x)                  # (towards 58's side: the inside of the curve)
		var h := HALF + (HALF_START - HALF) * (1.0 - smoothstep(0.0, 8.0, run)) + (HALF_END - HALF) * smoothstep(total - 4.0, total, run)
		path.append(mids[i])
		halves.append(h)
		var pi_ := mids[i] + to_in * h
		var po := mids[i] - to_in * h
		# (the walls start from the mouth's corners, then follow: the inner one a long taper, the outer one from 54's cut)
		var in_ok := run >= INNER_FROM
		var out_ok := (po - CORNER_54).dot(tg) > 0.5
		if not in_ok and not out_ok:
			continue
		if i == mids.size() - 1:                       # (and meet the Clavel wall on its middle line)
			inner.append(_onto_wall(pi_, tg))
			outer.append(_onto_wall(po, tg))
			continue
		if in_ok and _from_wall(pi_) > 0.1:            # (none past it: the wall meets the Clavel's at a slant)
			inner.append(pi_)
		if out_ok and _from_wall(po) > 0.1:
			outer.append(po)
	_first_in = inner[1]
	var ti := _wall_t(inner[inner.size() - 1])
	var to_ := _wall_t(outer[outer.size() - 1])
	gate_t = Vector2(minf(ti, to_), maxf(ti, to_))
	return [inner, outer]

## from p along the lane's way (tg), the point where it meets the Clavel wall's middle line
func _onto_wall(p: Vector2, tg: Vector2) -> Vector2:
	var a := _from_wall(p)
	var b := _from_wall(p + tg)
	if absf(a - b) < 0.0001:
		return p
	return p + tg * (a / (a - b))

# ================= the Clavel's wall =================
## the wall along the Clavel, in stretches that follow the ground, broken by the gate
func _wall() -> void:
	var L := face(WALL_A, WALL_B)
	var cuts: Array = [[0.0, gate_t.x - 0.04], [gate_t.y + 0.04, L]]
	for c: Array in cuts:
		var x0: float = c[0]
		var x1: float = c[1]
		var n := int(ceil((x1 - x0) / 1.5))
		for k in range(n):
			var a := lerpf(x0, x1, float(k) / n)
			var b := lerpf(x0, x1, float(k + 1) / n)
			var ga := _g(a)
			var gb := _g(b)
			var z0 := WALL_IN
			var z1 := WALL_IN + WALL_T
			quad(Vector3(a, ga - 0.3, z0), Vector3(b, gb - 0.3, z0), Vector3(b, gb + WALL_H, z0), Vector3(a, ga + WALL_H, z0), "ladrillo", Vector3(0, 0, -1))
			quad(Vector3(b, gb - 0.3, z1), Vector3(a, ga - 0.3, z1), Vector3(a, ga + WALL_H, z1), Vector3(b, gb + WALL_H, z1), "ladrillo", Vector3(0, 0, 1))
			# the coping: a row of clay hanging over both faces a little
			quad(Vector3(a, ga + WALL_H + 0.06, z0 - 0.04), Vector3(b, gb + WALL_H + 0.06, z0 - 0.04), Vector3(b, gb + WALL_H + 0.06, z1 + 0.04), Vector3(a, ga + WALL_H + 0.06, z1 + 0.04), "albardilla", Vector3.UP)
			quad(Vector3(a, ga + WALL_H, z0 - 0.04), Vector3(b, gb + WALL_H, z0 - 0.04), Vector3(b, gb + WALL_H + 0.06, z0 - 0.04), Vector3(a, ga + WALL_H + 0.06, z0 - 0.04), "albardilla", Vector3(0, 0, -1))
			quad(Vector3(b, gb + WALL_H, z1 + 0.04), Vector3(a, ga + WALL_H, z1 + 0.04), Vector3(a, ga + WALL_H + 0.06, z1 + 0.04), Vector3(b, gb + WALL_H + 0.06, z1 + 0.04), "albardilla", Vector3(0, 0, 1))
			quad(Vector3(a, ga + WALL_H - 0.004, z0 - 0.04), Vector3(a, ga + WALL_H - 0.004, z1 + 0.04), Vector3(b, gb + WALL_H - 0.004, z1 + 0.04), Vector3(b, gb + WALL_H - 0.004, z0 - 0.04), "albardilla", Vector3.DOWN)
			walls += 1
		# the stretch's two ends (by the gate; the others are inside the houses' walls)
		for e: float in [x0, x1]:
			if e <= 0.001 or e >= L - 0.001:
				continue
			var ge := _g(e)
			var z1 := WALL_IN + WALL_T
			if e == x1:                                # (facing +x, into the gap)
				quad(Vector3(e, ge - 0.3, z1), Vector3(e, ge - 0.3, WALL_IN), Vector3(e, ge + WALL_H, WALL_IN), Vector3(e, ge + WALL_H, z1), "ladrillo", Vector3(1, 0, 0))
			else:
				quad(Vector3(e, ge - 0.3, WALL_IN), Vector3(e, ge - 0.3, z1), Vector3(e, ge + WALL_H, z1), Vector3(e, ge + WALL_H, WALL_IN), "ladrillo", Vector3(-1, 0, 0))
	# the narrow door of grey sheet in its frame, 3 mm proud of the street face
	var gd := _g(DOOR_AT + DOOR_W / 2.0)
	box(DOOR_AT, gd, WALL_IN - 0.05, DOOR_W, 2.05, 0.047, 0x8c8f8f)
	box(DOOR_AT - 0.06, gd, WALL_IN - 0.06, 0.06, 2.11, 0.057, 0x6a6d6e)
	box(DOOR_AT + DOOR_W, gd, WALL_IN - 0.06, 0.06, 2.11, 0.057, 0x6a6d6e)
	box(DOOR_AT - 0.06, gd + 2.05, WALL_IN - 0.06, DOOR_W + 0.12, 0.06, 0.057, 0x6a6d6e)
	box(DOOR_AT + DOOR_W - 0.16, gd + 1.0, WALL_IN - 0.08, 0.05, 0.12, 0.03, 0x2a2a2a)       # (its handle)
	home()
	# the solids: each stretch one box along the wall
	var d := (WALL_B - WALL_A).normalized()
	var into := Vector2(-d.y, d.x)
	var turn := atan2(-d.y, d.x)
	for c: Array in cuts:
		var m: float = (float(c[0]) + float(c[1])) / 2.0
		var q := WALL_A + d * m + into * (WALL_IN + WALL_T / 2.0)
		solid(Vector3(q.x, MapData.height(q) + 1.2, q.y), Vector3(float(c[1]) - float(c[0]), 3.4, WALL_T), turn)
		yard.append(WALL_A + d * float(c[0]) + into * 0.2)
		yard.append(WALL_A + d * float(c[1]) + into * 0.2)

## the ground's height under a point x along the wall (its street face)
func _g(x: float) -> float:
	var d := (WALL_B - WALL_A).normalized()
	return MapData.height(WALL_A + d * x)

# ================= the patios =================
## each patio: how long a stretch of wall (m), its face, its height, what is on it
const INNER_PATIOS := [
	[6.5, "cal", 2.15, "puerta_verde"],
	[7.0, "viejo", 2.3, "ventana_reja"],
	[99.0, "ocre", 2.05, "persiana"],
]
const OUTER_PATIOS := [
	[7.5, "bloque", 2.2, "puerta_azul"],
	[8.0, "rosa", 2.1, "contraventanas"],
	[7.0, "cal", 2.3, "persiana"],
	[99.0, "viejo", 2.25, "macetas"],
]
const FLOORS := ["suelo_c", "suelo_a", "suelo_b", "suelo_d", "suelo_a"]

## The lane's two walls as the backs of the patios round it, and the patios' floors under it.
func _patios(sides: Array) -> void:
	_side(sides[0], true, INNER_PATIOS)
	_side(sides[1], false, OUTER_PATIOS)
	_floor()

## One side's wall along its points, in patios: the lane's face in the patio's finish, the back in block, a top.
## Walked so that the right hand (obra's +z) is away from the lane: the inner side backwards.
func _side(pts_in: Array, inner: bool, kinds: Array) -> void:
	var pts: Array[Vector2] = []
	for p: Vector2 in pts_in:
		pts.append(p)
	if inner:
		pts.reverse()
	# where along the wall each patio starts, from the lane's start (the mouth)
	var lens: Array[float] = [0.0]
	for i in range(1, pts.size()):
		lens.append(lens[i - 1] + pts[i].distance_to(pts[i - 1]))
	var full: float = lens[lens.size() - 1]
	var from_mouth := func(s: float) -> float: return full - s if inner else s
	var kind_at := func(s: float) -> int:
		var m: float = from_mouth.call(s)
		var acc := 0.0
		for k in range(kinds.size()):
			acc += float(kinds[k][0])
			if m < acc:
				return k
		return kinds.size() - 1
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		var seg := a.distance_to(b)
		if seg < 0.01:
			continue
		var k: int = kind_at.call((lens[i - 1] + lens[i]) / 2.0)
		var kind: Array = kinds[k]
		var hgt: float = kind[2]
		var key: String = kind[1]
		face(a, b)
		var ga := MapData.height(a)
		var gb := MapData.height(b)
		var e := 0.004 * (1 if i % 2 == 0 else -1)      # (neighbouring segments' faces never on one plane)
		quad(Vector3(0, ga - 0.3, e), Vector3(seg, gb - 0.3, e), Vector3(seg, gb + hgt, e), Vector3(0, ga + hgt, e), key, Vector3(0, 0, -1))
		quad(Vector3(seg, gb - 0.3, SIDE_T), Vector3(0, ga - 0.3, SIDE_T), Vector3(0, ga + hgt, SIDE_T), Vector3(seg, gb + hgt, SIDE_T), "bloque", Vector3(0, 0, 1))
		var top := "albardilla" if key == "viejo" else "remate"
		quad(Vector3(0, ga + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, SIDE_T + 0.03), Vector3(0, ga + hgt + 0.05, SIDE_T + 0.03), top, Vector3.UP)
		quad(Vector3(0, ga + hgt, e - 0.03), Vector3(seg, gb + hgt, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(0, ga + hgt + 0.05, e - 0.03), top, Vector3(0, 0, -1))
		if key == "cal":                                # (whitewash keeps its painted plinth)
			quad(Vector3(0, ga - 0.1, e - 0.006), Vector3(seg, gb - 0.1, e - 0.006), Vector3(seg, gb + 0.55, e - 0.006), Vector3(0, ga + 0.55, e - 0.006), "zocalo", Vector3(0, 0, -1))
		walls += 1
		home()
	# each patio's door or window, in the middle of its stretch, on the chord there (the wall bends 2–5 cm under it)
	var start := 0.0
	for k in range(kinds.size()):
		var stop: float = minf(start + float(kinds[k][0]), full)
		if stop - start > 2.5:
			var what := String(kinds[k][3])
			var wide := 2.2 if what == "contraventanas" else (3.0 if what == "macetas" else 1.4)
			var mid: float = (start + stop) / 2.0
			var sc: float = full - mid if inner else mid
			var a2 := _along(pts, lens, sc - wide / 2.0)
			var b2 := _along(pts, lens, sc + wide / 2.0)
			face(a2, b2)
			_feature(what, a2.distance_to(b2), MapData.height(a2.lerp(b2, 0.5)), float(kinds[k][2]), -0.004)
			home()
			patios += 1
		start = stop
	# the solids: one smooth box per segment, its face on the lane's face
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		var seg := a.distance_to(b)
		if seg < 0.01:
			continue
		var d := (b - a) / seg
		var away := Vector2(-d.y, d.x)
		var q := (a + b) / 2.0 + away * (SIDE_T / 2.0)
		solid(Vector3(q.x, MapData.height(q) + 1.2, q.y), Vector3(seg + 0.06, 3.0, SIDE_T), atan2(-d.y, d.x))

## the point s metres along a wall's points (lens: how far along each point is)
func _along(pts: Array[Vector2], lens: Array[float], s_: float) -> Vector2:
	for i in range(1, pts.size()):
		if lens[i] >= s_:
			return pts[i - 1].lerp(pts[i], clampf((s_ - lens[i - 1]) / maxf(lens[i] - lens[i - 1], 0.001), 0.0, 1.0))
	return pts[pts.size() - 1]

## A door, a window, pots: on the lane's face of the segment being built (obra's frame, the face at z = e), no solid.
func _feature(what: String, seg: float, y0: float, hgt: float, e: float) -> void:
	var x := seg / 2.0
	var z := e - 0.05                                    # (out from the face, toward the lane)
	match what:
		"puerta_verde", "puerta_azul":                   # a patio door of painted sheet with its step
			var c := 0x3f7a4a if what == "puerta_verde" else 0x2f5f8f
			box(x - 0.45, y0, z, 0.9, minf(2.0, hgt - 0.1), 0.046, c)
			box(x - 0.51, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.45, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.3, y0 + 0.98, z - 0.03, 0.05, 0.12, 0.027, 0xc9b26a)
			box(x - 0.55, y0 - 0.02, z - 0.25, 1.1, 0.1, 0.29, 0x9a9590)          # (the step)
			if what == "puerta_azul":                    # (and the butane bottle by it)
				add_child(Parts.part("cyl", 0xe06a1c, _xf * Vector3(x + 0.85, y0 + 0.3, z - 0.22), Vector3(0.3, 0.6, 0.3)))
		"ventana_reja", "persiana", "contraventanas":    # the window of the room behind
			var y := y0 + 1.0
			var ww := 1.0
			box(x - ww / 2.0, y, z + 0.02, ww, 0.9, 0.027, 0x1c2630)                # (the dark glass)
			box(x - ww / 2.0 - 0.06, y - 0.06, z - 0.05, ww + 0.12, 0.06, 0.097, 0xd8d2c6)   # (its sill)
			if what == "persiana":                       # a roller blind half down, its box on top
				box(x - ww / 2.0, y + 0.42, z, ww, 0.48, 0.017, 0xe8e2d0)
				for r in range(6):
					box(x - ww / 2.0, y + 0.45 + r * 0.075, z - 0.004, ww, 0.012, 0.004, 0xc9c2ae)
				box(x - ww / 2.0 - 0.03, y + 0.9, z - 0.04, ww + 0.06, 0.18, 0.087, 0xe8e2d0)
			elif what == "contraventanas":               # two wooden shutters open against the wall
				box(x - ww / 2.0 - 0.5, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				box(x + ww / 2.0 + 0.02, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				for r in range(8):
					box(x - ww / 2.0 - 0.5, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
					box(x + ww / 2.0 + 0.02, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
			else:                                        # a grille of bars
				for r in range(6):
					box(x - ww / 2.0 + 0.08 + r * 0.168, y, z - 0.03, 0.02, 0.9, 0.02, 0x222222)
				box(x - ww / 2.0, y + 0.42, z - 0.035, ww, 0.025, 0.025, 0x222222)
		"macetas":                                       # pots hung along the wall on their rings
			for r in range(5):
				var px := x - 1.4 + r * 0.7
				box(px - 0.1, y0 + 1.3, z - 0.18, 0.2, 0.18, 0.177, [0xb5562e, 0x2f6fae, 0xd9c23a, 0xb5562e, 0x3f8f4a][r])
				box(px - 0.12, y0 + 1.48, z - 0.2, 0.24, 0.12, 0.197, 0x4c8a2e)
				box(px - 0.01, y0 + 1.36, z - 0.003, 0.02, 0.1, 0.05, 0x333333)

## The patios' floors under the lane, one after another (each its own), a hand's breadth over the ground, under the
## walls' feet; and the mouth's, between the two houses.
func _floor() -> void:
	home()
	var ends: Array = []                                 # each cross-section: the lane's two edges, 25 cm under the walls
	for i in range(1, path.size()):
		var j := mini(i + 1, path.size() - 1)
		var tg := (path[j] - path[i - 1]).normalized()
		var to_in := Vector2(tg.y, -tg.x)
		var h: float = halves[i - 1] + 0.2
		ends.append([path[i] + to_in * h, path[i] - to_in * h])
	# the mouth: from the gate to the lane's first section
	_floor_quad(PASS_A, ends[0][0], ends[0][1], PASS_B, "suelo_c")      # (clockwise from above: Godot's front)
	# and the corner between 58's wall and the inner wall's taper, 4 mm under the lane's floor where they overlap
	_floor_quad(PASS_A, CORNER_58, _first_in, ends[0][0], "suelo_c", 0.031)
	var run := 0.0
	var per := 7.0
	for i in range(1, ends.size()):
		run += path[i + 1].distance_to(path[i])
		var key: String = FLOORS[mini(int(run / per), FLOORS.size() - 1)]
		_floor_quad(ends[i - 1][0], ends[i][0], ends[i][1], ends[i - 1][1], key)

func _floor_quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, key: String, lift := 0.035) -> void:
	quad(Vector3(a.x, MapData.height(a) + lift, a.y), Vector3(b.x, MapData.height(b) + lift, b.y), Vector3(c.x, MapData.height(c) + lift, c.y), Vector3(d.x, MapData.height(d) + lift, d.y), key, Vector3.UP)

# ================= the things =================
## the lane's point s metres along it, and its sideways (towards the inside of the curve)
func _at(s: float) -> Array:
	var run := 0.0
	for i in range(1, path.size()):
		var seg := path[i].distance_to(path[i - 1])
		if run + seg >= s:
			var tg := (path[i] - path[i - 1]).normalized()
			return [path[i - 1].lerp(path[i], (s - run) / maxf(seg, 0.001)), Vector2(tg.y, -tg.x), tg]
		run += seg
	var tl := (path[path.size() - 1] - path[path.size() - 2]).normalized()
	return [path[path.size() - 1], Vector2(tl.y, -tl.x), tl]

## On the lane, all of it where the car goes: three lines of washing across, a table and its chairs in the middle of the
## curve, the paddling pool by its outside, buckets and pots along the walls.
func _garden() -> void:
	var s = shortcut
	for at: float in [9.0, 15.5, 22.0]:
		var q: Array = _at(at)
		var c: Vector2 = q[0]
		var side: Vector2 = q[1]
		s.tendedero(c + side * (HALF - 0.05), c - side * (HALF - 0.05), 2.0)
	var t: Array = _at(20.5)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc, atan2(mt.x, mt.y))
	s.silla(mc + ms * 0.95, atan2(-ms.x, -ms.y))
	s.silla(mc - ms * 0.95, atan2(ms.x, ms.y))
	s.silla(mc + mt * 0.95, atan2(-mt.x, -mt.y), true)
	var bq: Array = _at(3.2)                              # (the washing basket just in from the Avenida, in your way)
	s.cubo((bq[0] as Vector2) + (bq[1] as Vector2) * 0.4, true)
	var pq: Array = _at(13.0)
	s.piscina((pq[0] as Vector2) - (pq[1] as Vector2) * 1.2)
	for k in range(6):
		var w: Array = _at(4.0 + k * 4.6)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 0:
			s.cubo(by, k == 3)
		else:
			s.maceta(by)
