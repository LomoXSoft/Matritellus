extends "res://scripts/obra.gd"
## The second shortcut (atajo.gd): through the San Francisco block, from the end of the Travesía de San Francisco to
## the Calle de Ramón y Cajal (the user, 12 Dec 2026, with two pictures from Street View, the house's gate at the end
## of the Travesía and the walled plot on Ramón y Cajal: «si corres recto por la travesía San Francisco hasta la calle
## das justo con el portón de una casa que podemos hacer la entrada del atajo y se puede hacer para que salgas casi
## recto conduciendo por Ramón y Cajal»).
##
## In: the Travesía's line runs on across the Calle de San Francisco into a house's gate. The house is built here, on
## the plot Texturas left free between sfran_14 and sfran_12 (the user: «Quizás se podría estirar un poco más el
## portón?»): two floors of brick with panels of pale stone, a balcony over the gate, and on the ground floor a passage
## (the "zaguán" of the town's farmhouses) as wide as the house leaves, shut by the shortcuts' rusted gate, with the
## grille of bars over it of the picture.
## Through: the yards behind, one lane 4.6 m wide between the backs of the patios round it, as the Clavel's (atajo_clavel.gd,
## «casi sobre railes»), its curves 19 m in radius. Where the backs of the block's buildings stood in its way they
## were cut back (the user: «Creo que se podrían abrir sin problemas no? El jugador no vería nunca los cortes»):
## tools/atajos/sanfrancisco.json "cut", which the bake takes off every piece (Texturas, bake_godot.py).
## Out: the open plot on Ramón y Cajal, shut along the street by a wall of cream block like the picture's, with the
## shortcuts' gate in it where the lane comes out 48° west of north, heading up the street; behind the wall the ruins
## of the old house of the plot.
##
## Frame: the town's own (x, z on the map, y the height), this place standing at its origin.

const Atajo = preload("res://scripts/atajo.gd")

# ---- the house of the gate, on the plot between sfran_14 (south) and sfran_12 (north): its four corners
const HOUSE_A := Vector2(-103.34, 201.87)    # its front's south corner (where sfran_14's front ends)
const HOUSE_B := Vector2(-102.23, 195.9)     # its front's north corner (where sfran_12's cut front begins)
const HOUSE_C := Vector2(-111.96, 194.09)    # back, north (square to the front, as sfran_12's side)
const HOUSE_D := Vector2(-112.95, 200.56)    # back, south (on sfran_14's north edge)
const PASS_H := 3.0                          # the passage's ceiling, and the top of the gate's opening
const HOUSE_H := 6.4                         # its parapet's top (sfran_14 is 4.6, sfran_12 6.8)
const UPPER := 3.3                           # the upper floor
# ---- the plot on Ramón y Cajal: its front from cajal_25's corner to cajal_29's (their rings in map.json)
const WALL_A := Vector2(-153.99, 148.74)
const WALL_B := Vector2(-153.97, 164.96)
const WALL_IN := 0.03                        # its street face this far behind the houses' fronts
const WALL_T := 0.22
const WALL_H := 2.3
# ---- the lane: its middle through these points (a Catmull-Rom curve), the same as the bake's cut
const LANE := [Vector2(-103.25, 198.8), Vector2(-108.4, 197.75),      # (its first two in the house, 20 cm north of the bake's: the gate between pillars of 40 cm)
	Vector2(-113.6, 196.8), Vector2(-121.14, 194.01),
	Vector2(-127.05, 189.61), Vector2(-131.54, 183.61), Vector2(-135.71, 173.13), Vector2(-140.28, 165.39),
	Vector2(-149.39, 157.36), Vector2(-153.3, 153.86)]
const HALF := 2.3
const HALF_HOUSE := 2.65                     # the passage under the house (its gate 5.3 m, as wide as the house leaves: «estirar un poco más el portón»)
const HALF_END := 2.7                        # opening out to the plot's gate
const SIDE_T := 0.22
const PER_SEG := 10

var shortcut: Node3D
var gate_house: Dictionary = {}
var gate_cajal: Dictionary = {}
var walls := 0
var patios := 0
var path: Array[Vector2] = []                # the lane's middle, the house's gate to the plot's (for the tests)
var halves: Array[float] = []
var runs: Array[float] = []
var gate_t := Vector2.ZERO                   # the plot's gate along its wall: from, to
var house_run := 0.0                         # how far along the lane the house's back is
var house_g := 0.0                           # the house's floor (the lower corner of its front)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the house's brick
			m = Tex.mat("red_brick_03", Color(1.05, 0.8, 0.66))
		"piedra":           # its panels of pale rubble
			m = Tex.mat("stone_wall", Color(1.2, 1.18, 1.12))
		"cal":
			m = Tex.mat("white_plaster_02", Color(1.08, 1.08, 1.04))
		"zocalo":
			m = Tex.mat("painted_plaster_wall", Color(0.62, 0.62, 0.6))
		"ocre":
			m = Tex.mat("painted_plaster_wall", Color(1.15, 0.86, 0.56))
		"rosa":
			m = Tex.mat("painted_plaster_wall", Color(1.12, 0.8, 0.76))
		"viejo":
			m = Tex.mat("medieval_red_brick", Color(0.95, 0.9, 0.88))
		"bloque":           # cement block, and every wall's back
			m = Tex.mat("granular_concrete", Color(0.82, 0.82, 0.79))
		"crema":            # the plot's wall of cream block
			m = Tex.mat("painted_plaster_wall", Color(1.22, 1.1, 0.82))
		"remate":
			m = Tex.mat("granular_concrete", Color(0.97, 0.96, 0.92))
		"albardilla":
			m = Tex.mat("granular_concrete", Color(0.78, 0.5, 0.34))
		"tapial":           # the ruins' rammed earth
			m = Tex.mat("painted_plaster_wall", Color(0.86, 0.66, 0.46))
		"techo":            # the passage's ceiling of old boards
			m = Tex.mat("old_planks_02", Color(0.55, 0.45, 0.36))
		"suelo_a":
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
	var e = load("res://scripts/atajo_sanfrancisco.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "AtajoSanFrancisco"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	var sides := _lane()
	_house(sides)
	_wall()
	_patios(sides)
	_ruins()
	_commit()
	shortcut = Atajo.make(W, "sanfrancisco")
	# the house's gate: across the passage, 30 cm in from the front
	var fd := (HOUSE_B - HOUSE_A).normalized()
	var out := Vector2(-fd.y, fd.x)                          # (east, out to the Calle de San Francisco)
	var e0: Vector2 = (sides[0] as Array)[0]
	var e1: Vector2 = (sides[1] as Array)[0]
	gate_house = shortcut.gate(e0 - out * 0.3, e1 - out * 0.3, -out)
	var d := (WALL_B - WALL_A).normalized()
	var into := Vector2(d.y, -d.x)                          # (east, into the plot)
	var mid_t := WALL_IN + WALL_T / 2.0
	gate_cajal = shortcut.gate(WALL_A + d * gate_t.x + into * mid_t, WALL_A + d * gate_t.y + into * mid_t, -into)
	_garden()
	if W.get("sin_muebles") != null:                         # (no bench, bin or parked car in the gates' way)
		var n_ := path.size()
		var ins := path[0] - (path[1] - path[0]).normalized() * 3.0
		var outs := path[n_ - 1] + (path[n_ - 1] - path[n_ - 3]).normalized() * 3.0
		for q: Vector2 in [ins, outs]:
			W.sin_muebles.append(Rect2(q - Vector2(3.5, 3.5), Vector2(7.0, 7.0)))

# ================= the lane =================
func _curve() -> Array[Vector2]:
	var P: Array[Vector2] = []
	P.append(LANE[0])
	for q: Vector2 in LANE:
		P.append(q)
	P.append(LANE[LANE.size() - 1])
	var out: Array[Vector2] = []
	for i in range(1, P.size() - 2):
		var p0 := P[i - 1]
		var p1 := P[i]
		var p2 := P[i + 1]
		var p3 := P[i + 2]
		for k in range(PER_SEG):
			var t := float(k) / PER_SEG
			out.append(0.5 * ((2.0 * p1) + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t))
	out.append(LANE[LANE.size() - 1])
	return out

## how far into the plot a point stands from the plot wall's middle line (negative: in the wall or the street)
func _from_wall(p: Vector2) -> float:
	var d := (WALL_B - WALL_A).normalized()
	return (p - WALL_A).dot(Vector2(d.y, -d.x)) - (WALL_IN + WALL_T / 2.0)

func _wall_t(p: Vector2) -> float:
	return (p - WALL_A).dot((WALL_B - WALL_A).normalized())

## where a point from p along tg meets the line of the house's front
func _onto_front(p: Vector2, tg: Vector2) -> Vector2:
	var fd := (HOUSE_B - HOUSE_A).normalized()
	var out := Vector2(-fd.y, fd.x)
	var a := (p - HOUSE_A).dot(out)
	var b := (p + tg - HOUSE_A).dot(out)
	if absf(a - b) < 0.0001:
		return p
	return p + tg * (a / (a - b))

func _onto_wall(p: Vector2, tg: Vector2) -> Vector2:
	var a := _from_wall(p)
	var b := _from_wall(p + tg)
	if absf(a - b) < 0.0001:
		return p
	return p + tg * (a / (a - b))

## The lane's middle, from the house's front to the plot wall's middle line, and its two sides (left as you go in:
## the south and west one; right: the north and east one), each running from the house's front to the plot's wall.
func _lane() -> Array:
	var mids := _curve()
	# from the house's front (the curve begins half a metre in from it)...
	var t0 := (mids[1] - mids[0]).normalized()
	mids.insert(0, _onto_front(mids[0], -t0))
	# ...to the plot wall's middle line
	var cut := mids.size() - 1
	for i in range(1, mids.size()):
		if _from_wall(mids[i]) <= 0.0:
			var f := _from_wall(mids[i - 1]) / (_from_wall(mids[i - 1]) - _from_wall(mids[i]))
			mids[i] = mids[i - 1].lerp(mids[i], f)
			cut = i
			break
	mids.resize(cut + 1)
	var total := 0.0
	for i in range(1, mids.size()):
		total += mids[i].distance_to(mids[i - 1])
	var hd := (HOUSE_D - HOUSE_A + HOUSE_C - HOUSE_B).length() / 2.0      # (the house's depth)
	house_run = hd
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	path.clear()
	halves.clear()
	runs.clear()
	var run := 0.0
	for i in range(mids.size()):
		if i > 0:
			run += mids[i].distance_to(mids[i - 1])
		var tg := (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)                     # (left of the way in)
		var h := HALF + (HALF_HOUSE - HALF) * (1.0 - smoothstep(hd, hd + 6.0, run)) + (HALF_END - HALF) * smoothstep(total - 6.0, total, run)
		path.append(mids[i])
		halves.append(h)
		runs.append(run)
		var pl := mids[i] + lft * h
		var pr := mids[i] - lft * h
		if i == 0:
			left.append(_onto_front(pl, tg))
			right.append(_onto_front(pr, tg))
			continue
		if i == mids.size() - 1:
			left.append(_onto_wall(pl, tg))
			right.append(_onto_wall(pr, tg))
			continue
		if _from_wall(pl) > 0.1:
			left.append(pl)
		if _from_wall(pr) > 0.1:
			right.append(pr)
	var tl := _wall_t(left[left.size() - 1])
	var tr := _wall_t(right[right.size() - 1])
	gate_t = Vector2(minf(tl, tr), maxf(tl, tr))
	return [left, right]

# ================= the house of the gate =================
## Its front of brick and stone with the gate's opening and the grille over it, a balcony and a barred window above;
## the passage's walls of whitewash and its ceiling of boards; its back to the yard with the same opening; its two
## sides against the neighbours; a flat roof behind a parapet, with a row of tiles over the street.
func _house(sides: Array) -> void:
	var la: Array = sides[0]
	var ra: Array = sides[1]
	var g := minf(MapData.height(HOUSE_A), MapData.height(HOUSE_B))
	house_g = g
	# --- the front
	var L := face(HOUSE_A, HOUSE_B, g)
	var x0 := (( la[0] as Vector2) - HOUSE_A).dot((HOUSE_B - HOUSE_A).normalized())
	var x1 := ((ra[0] as Vector2) - HOUSE_A).dot((HOUSE_B - HOUSE_A).normalized())
	var o0 := minf(x0, x1)
	var o1 := maxf(x0, x1)
	var door := Rect2(L * 0.32 - 0.5, UPPER + 0.05, 1.0, 2.15)
	var win := Rect2(L * 0.72 - 0.5, UPPER + 0.75, 1.0, 1.25)
	var holes := [Rect2(o0 - 0.01, -0.5, o1 - o0 + 0.02, PASS_H + 0.5), door, win]     # (1 cm wider than the passage: its reveals clear of the passage's walls)
	var panels := [Rect2(0.0, PASS_H + 0.1, L, HOUSE_H - PASS_H - 0.9)]
	var around := [Rect2(door.position.x - 0.25, door.position.y - 0.1, door.size.x + 0.5, door.size.y + 0.3),
		Rect2(win.position.x - 0.25, win.position.y - 0.25, win.size.x + 0.5, win.size.y + 0.45)]
	masonry(0.0, L, -0.4, HOUSE_H, holes, panels, "ladrillo", "piedra", around)
	window(door)
	window(win)
	grille(win)
	# the balcony: its slab and its railing
	box(door.position.x - 0.35, UPPER - 0.08, 0.0, door.size.x + 0.7, 0.12, 0.62, 0xb9b2a6)
	for k in range(13):
		box(door.position.x - 0.3 + k * (door.size.x + 0.6) / 12.0 - 0.01, UPPER + 0.04, 0.55, 0.02, 0.95, 0.02, IRON)
	box(door.position.x - 0.33, UPPER + 0.97, 0.53, door.size.x + 0.66, 0.04, 0.05, IRON)
	# the plinth of grey either side of the gate, the lintel over it and the grille of bars between it and the gate
	plinth(0.0, o0, 0.7, 0.7, "zocalo", 0.04, -0.4)
	plinth(o1, L, 0.7, 0.7, "zocalo", 0.04, -0.4)
	box(o0 - 0.05, PASS_H - 0.224, -0.05, o1 - o0 + 0.1, 0.22, 0.09, 0x4a4440)
	var top := Atajo.GATE_H + 0.12
	box(o0 + 0.004, top, -0.33, o1 - o0 - 0.008, 0.05, 0.06, 0x3a2418)
	box(o0 + 0.004, PASS_H - 0.27, -0.33, o1 - o0 - 0.008, 0.05, 0.06, 0x3a2418)
	var nb := int((o1 - o0) / 0.14)
	for k in range(1, nb):
		box(o0 + k * (o1 - o0) / nb - 0.012, top, -0.32, 0.024, PASS_H - 0.27 - top, 0.024, 0x3a2418)
	# the eaves: a row of tiles over the street on a brick cornice, the parapet behind
	cornice(-0.02, L + 0.02, HOUSE_H - 0.55, false, "ladrillo", 0.8)
	roof([Vector3(-0.02, HOUSE_H - 0.5, 0.0), Vector3(L + 0.02, HOUSE_H - 0.5, 0.0), Vector3(L + 0.02, HOUSE_H - 0.72, 0.5), Vector3(-0.02, HOUSE_H - 0.72, 0.5)])
	home()
	# --- the back, to the yard: whitewash, the same opening, a window upstairs
	var Lb := face(HOUSE_C, HOUSE_D, g)
	var bd := (HOUSE_D - HOUSE_C).normalized()
	var lb: Vector2 = _cross_line(la, HOUSE_C, HOUSE_D)
	var rb: Vector2 = _cross_line(ra, HOUSE_C, HOUSE_D)
	var b0 := minf((lb - HOUSE_C).dot(bd), (rb - HOUSE_C).dot(bd))
	var b1 := maxf((lb - HOUSE_C).dot(bd), (rb - HOUSE_C).dot(bd))
	var bwin := Rect2(Lb * 0.5 - 0.45, UPPER + 0.8, 0.9, 1.1)
	masonry(0.0, Lb, -0.4, HOUSE_H - 0.4, [Rect2(b0 - 0.01, -0.5, b1 - b0 + 0.02, PASS_H + 0.5), bwin], [], "cal", "cal")
	window(bwin)
	box(b0 - 0.05, PASS_H - 0.204, -0.05, b1 - b0 + 0.1, 0.2, 0.08, 0x4a4440)
	plinth(0.0, b0, 0.55, 0.55, "zocalo", 0.03, -0.4)
	plinth(b1, Lb, 0.55, 0.55, "zocalo", 0.03, -0.4)
	home()
	# --- its sides against the neighbours (2.5 cm in from their party walls), plastered, from the ground to the roof
	for pair: Array in [[HOUSE_B, HOUSE_C], [HOUSE_D, HOUSE_A]]:
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		var ls := face(a, b, g)
		quad(Vector3(0, -0.4, -0.025), Vector3(ls, -0.4, -0.025), Vector3(ls, HOUSE_H - 0.4, -0.025), Vector3(0, HOUSE_H - 0.4, -0.025), "bloque", Vector3(0, 0, 1))
		home()
	# --- the roof: flat, behind a parapet 40 cm high
	var rf := g + HOUSE_H - 0.4
	quad(Vector3(HOUSE_A.x, rf, HOUSE_A.y), Vector3(HOUSE_D.x, rf, HOUSE_D.y), Vector3(HOUSE_C.x, rf, HOUSE_C.y), Vector3(HOUSE_B.x, rf, HOUSE_B.y), "suelo_c", Vector3.UP)
	# --- the passage: its ceiling of boards on dark beams, its walls (_side does them, as the lane's, with the house's finish)
	var i := 0
	while i < la.size() and runs[mini(i, runs.size() - 1)] <= house_run + 0.01:
		i += 1
	var n_in := maxi(2, i)
	for k in range(n_in - 1):
		var a := Vector3(la[k].x, g + PASS_H, la[k].y)
		var b := Vector3(la[k + 1].x, g + PASS_H, la[k + 1].y)
		var c := Vector3(ra[k + 1].x, g + PASS_H, ra[k + 1].y)
		var d := Vector3(ra[k].x, g + PASS_H, ra[k].y)
		quad(a, d, c, b, "techo", Vector3.DOWN)
	for k in range(0, n_in, 2):
		bar(Vector3(la[k].x, g + PASS_H - 0.095, la[k].y), Vector3(ra[k].x, g + PASS_H - 0.095, ra[k].y), 0.14, 0.18, 0x3a2a1e)
	# the solids: the upper floor over the passage (for whoever stands on it or jumps), its front's two pillars
	var mid := (HOUSE_A + HOUSE_B + HOUSE_C + HOUSE_D) / 4.0
	var fd := (HOUSE_B - HOUSE_A).normalized()
	solid(Vector3(mid.x, g + (PASS_H + HOUSE_H) / 2.0, mid.y), Vector3(L, HOUSE_H - PASS_H, hd_len()), atan2(-fd.y, fd.x))
	for seg: Array in [[0.0, o0], [o1, L]]:
		var w: float = float(seg[1]) - float(seg[0])
		if w < 0.05:
			continue
		var q := HOUSE_A + fd * (float(seg[0]) + w / 2.0) - Vector2(-fd.y, fd.x) * 0.2
		solid(Vector3(q.x, g + PASS_H / 2.0, q.y), Vector3(w, PASS_H + 0.8, 0.4), atan2(-fd.y, fd.x))
	yard.append(HOUSE_A)
	yard.append(HOUSE_B)

func hd_len() -> float:
	return (HOUSE_D - HOUSE_A + HOUSE_C - HOUSE_B).length() / 2.0

## where a side's points cross the line from a to b (the house's back)
func _cross_line(pts: Array, a: Vector2, b: Vector2) -> Vector2:
	for i in range(1, pts.size()):
		var hit = Geometry2D.segment_intersects_segment(pts[i - 1], pts[i], a - (b - a) * 0.5, b + (b - a) * 0.5)
		if hit != null:
			return hit
	return pts[0]

# ================= the plot's wall on Ramón y Cajal =================
func _wall() -> void:
	var L := face(WALL_A, WALL_B)
	var cuts: Array = [[0.0, gate_t.x - 0.04], [gate_t.y + 0.04, L]]
	var z0 := -WALL_IN                           # (its street face; +z is the street here)
	var z1 := -WALL_IN - WALL_T
	for c: Array in cuts:
		var x0: float = c[0]
		var x1: float = c[1]
		if x1 - x0 < 0.05:
			continue
		var n := int(ceil((x1 - x0) / 1.5))
		for k in range(n):
			var a := lerpf(x0, x1, float(k) / n)
			var b := lerpf(x0, x1, float(k + 1) / n)
			var ga := _g(a)
			var gb := _g(b)
			quad(Vector3(a, ga - 0.3, z0), Vector3(b, gb - 0.3, z0), Vector3(b, gb + WALL_H, z0), Vector3(a, ga + WALL_H, z0), "crema", Vector3(0, 0, 1))
			quad(Vector3(b, gb - 0.3, z1), Vector3(a, ga - 0.3, z1), Vector3(a, ga + WALL_H, z1), Vector3(b, gb + WALL_H, z1), "bloque", Vector3(0, 0, -1))
			quad(Vector3(a, ga + WALL_H + 0.05, z0 + 0.03), Vector3(a, ga + WALL_H + 0.05, z1 - 0.03), Vector3(b, gb + WALL_H + 0.05, z1 - 0.03), Vector3(b, gb + WALL_H + 0.05, z0 + 0.03), "remate", Vector3.UP)
			quad(Vector3(a, ga + WALL_H, z0 + 0.03), Vector3(b, gb + WALL_H, z0 + 0.03), Vector3(b, gb + WALL_H + 0.05, z0 + 0.03), Vector3(a, ga + WALL_H + 0.05, z0 + 0.03), "remate", Vector3(0, 0, 1))
			walls += 1
		# a pillar of block at each end by the gate (the picture's), 6 cm proud and 20 cm higher
		for e: float in [x0, x1]:
			if e <= 0.001 or e >= L - 0.001:
				continue
			var ge := _g(e)
			box(e - 0.42 if e == x1 else e, ge - 0.3, z1 - 0.03, 0.42, WALL_H + 0.5, WALL_T + 0.09, "crema")
	home()
	var d := (WALL_B - WALL_A).normalized()
	var into := Vector2(d.y, -d.x)
	var turn := atan2(-d.y, d.x)
	for c: Array in cuts:
		if float(c[1]) - float(c[0]) < 0.05:
			continue
		var m: float = (float(c[0]) + float(c[1])) / 2.0
		var q := WALL_A + d * m + into * (WALL_IN + WALL_T / 2.0)
		solid(Vector3(q.x, MapData.height(q) + 1.2, q.y), Vector3(float(c[1]) - float(c[0]), 3.4, WALL_T), turn)
		yard.append(WALL_A + d * float(c[0]) + into * 0.2)
		yard.append(WALL_A + d * float(c[1]) + into * 0.2)

func _g(x: float) -> float:
	return MapData.height(WALL_A + (WALL_B - WALL_A).normalized() * x)

# ================= the patios =================
## each patio along a side, from the house's back: how long, its face, its height, what is on it
const LEFT_PATIOS := [
	[8.0, "cal", 2.2, "puerta_verde"],
	[9.0, "ocre", 2.1, "persiana"],
	[10.0, "viejo", 2.3, "ventana_reja"],
	[8.0, "bloque", 2.2, "puerta_azul"],
	[99.0, "tapial", 2.4, ""],
]
const RIGHT_PATIOS := [
	[7.0, "rosa", 2.1, "contraventanas"],
	[9.0, "cal", 2.25, "macetas"],
	[8.0, "bloque", 2.2, "persiana"],
	[9.0, "viejo", 2.3, "puerta_verde"],
	[99.0, "tapial", 2.4, ""],
]
const FLOORS := ["suelo_b", "suelo_c", "suelo_a", "suelo_d", "suelo_c", "suelo_a", ""]

func _patios(sides: Array) -> void:
	_side(sides[0], true, LEFT_PATIOS)
	_side(sides[1], false, RIGHT_PATIOS)
	_floor()

## One side's wall: in the house, the passage's whitewash up to its ceiling; past it, the patios' backs. Walked so that
## obra's +z is away from the lane: the left side as it goes in, the right one backwards.
func _side(pts_in: Array, is_left: bool, kinds: Array) -> void:
	var pts: Array[Vector2] = []
	for p: Vector2 in pts_in:
		pts.append(p)
	if is_left:
		pts.reverse()
	var lens: Array[float] = [0.0]
	for i in range(1, pts.size()):
		lens.append(lens[i - 1] + pts[i].distance_to(pts[i - 1]))
	var full: float = lens[lens.size() - 1]
	var from_front := func(s: float) -> float: return full - s if is_left else s
	var hd := house_run
	var kind_at := func(s: float) -> int:
		var m: float = from_front.call(s) - hd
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
		var s_mid: float = from_front.call((lens[i - 1] + lens[i]) / 2.0)
		var in_house: bool = s_mid < hd
		var key := "cal"
		var hgt := PASS_H
		if not in_house:
			var kind: Array = kinds[kind_at.call((lens[i - 1] + lens[i]) / 2.0)]
			key = kind[1]
			hgt = kind[2]
		face(a, b)
		var ga := MapData.height(a)
		var gb := MapData.height(b)
		var e := 0.004 * (1 if i % 2 == 0 else -1)
		var ta := house_g + PASS_H if in_house else ga + hgt      # (in the passage, up to its ceiling)
		var tb := house_g + PASS_H if in_house else gb + hgt
		var o := 0.012                                            # (each stretch's face runs 12 mm into the next: no hairline at the bends; they stand 8 mm apart)
		quad(Vector3(-o, ga - 0.3, e), Vector3(seg + o, gb - 0.3, e), Vector3(seg + o, tb, e), Vector3(-o, ta, e), key, Vector3(0, 0, -1))
		if not in_house:
			quad(Vector3(seg, gb - 0.3, SIDE_T), Vector3(0, ga - 0.3, SIDE_T), Vector3(0, ga + hgt, SIDE_T), Vector3(seg, gb + hgt, SIDE_T), "bloque", Vector3(0, 0, 1))
			var top := "albardilla" if key == "viejo" or key == "tapial" else "remate"
			quad(Vector3(0, ga + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, SIDE_T + 0.03), Vector3(0, ga + hgt + 0.05, SIDE_T + 0.03), top, Vector3.UP)
			quad(Vector3(0, ga + hgt, e - 0.03), Vector3(seg, gb + hgt, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(0, ga + hgt + 0.05, e - 0.03), top, Vector3(0, 0, -1))
		if key == "cal":
			quad(Vector3(-o, ga - 0.1, e - 0.006), Vector3(seg + o, gb - 0.1, e - 0.006), Vector3(seg + o, gb + 0.55, e - 0.006), Vector3(-o, ga + 0.55, e - 0.006), "zocalo", Vector3(0, 0, -1))
		walls += 1
		home()
	# each patio's door or window, in the middle of its stretch
	var start := hd
	for k in range(kinds.size()):
		var stop: float = minf(start + float(kinds[k][0]), full)
		var what := String(kinds[k][3])
		if stop - start > 2.5 and what != "":
			var wide := 2.2 if what == "contraventanas" else (3.0 if what == "macetas" else 1.4)
			var mid: float = (start + stop) / 2.0
			var sc: float = full - mid if is_left else mid
			var a2 := _along(pts, lens, sc - wide / 2.0)
			var b2 := _along(pts, lens, sc + wide / 2.0)
			face(a2, b2)
			_feature(what, a2.distance_to(b2), MapData.height(a2.lerp(b2, 0.5)), float(kinds[k][2]), -0.004)
			home()
			patios += 1
		start = stop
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

func _along(pts: Array[Vector2], lens: Array[float], s_: float) -> Vector2:
	for i in range(1, pts.size()):
		if lens[i] >= s_:
			return pts[i - 1].lerp(pts[i], clampf((s_ - lens[i - 1]) / maxf(lens[i] - lens[i - 1], 0.001), 0.0, 1.0))
	return pts[pts.size() - 1]

## A door, a window, pots: on the lane's face (as the Clavel's, atajo_clavel.gd)
func _feature(what: String, seg: float, y0: float, hgt: float, e: float) -> void:
	var x := seg / 2.0
	var z := e - 0.05
	match what:
		"puerta_verde", "puerta_azul":
			var c := 0x3f7a4a if what == "puerta_verde" else 0x2f5f8f
			box(x - 0.45, y0, z, 0.9, minf(2.0, hgt - 0.1), 0.046, c)
			box(x - 0.51, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.45, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.3, y0 + 0.98, z - 0.03, 0.05, 0.12, 0.027, 0xc9b26a)
			box(x - 0.55, y0 - 0.02, z - 0.25, 1.1, 0.1, 0.29, 0x9a9590)
			if what == "puerta_azul":
				add_child(Parts.part("cyl", 0xe06a1c, _xf * Vector3(x + 0.85, y0 + 0.3, z - 0.22), Vector3(0.3, 0.6, 0.3)))
		"ventana_reja", "persiana", "contraventanas":
			var y := y0 + 1.0
			var ww := 1.0
			box(x - ww / 2.0, y, z + 0.02, ww, 0.9, 0.027, 0x1c2630)
			box(x - ww / 2.0 - 0.06, y - 0.06, z - 0.05, ww + 0.12, 0.06, 0.097, 0xd8d2c6)
			if what == "persiana":
				box(x - ww / 2.0, y + 0.42, z, ww, 0.48, 0.017, 0xe8e2d0)
				for r in range(6):
					box(x - ww / 2.0, y + 0.45 + r * 0.075, z - 0.004, ww, 0.012, 0.004, 0xc9c2ae)
				box(x - ww / 2.0 - 0.03, y + 0.9, z - 0.04, ww + 0.06, 0.18, 0.087, 0xe8e2d0)
			elif what == "contraventanas":
				box(x - ww / 2.0 - 0.5, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				box(x + ww / 2.0 + 0.02, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				for r in range(8):
					box(x - ww / 2.0 - 0.5, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
					box(x + ww / 2.0 + 0.02, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
			else:
				for r in range(6):
					box(x - ww / 2.0 + 0.08 + r * 0.168, y, z - 0.03, 0.02, 0.9, 0.02, 0x222222)
				box(x - ww / 2.0, y + 0.42, z - 0.035, ww, 0.025, 0.025, 0x222222)
		"macetas":
			for r in range(5):
				var px := x - 1.4 + r * 0.7
				box(px - 0.1, y0 + 1.3, z - 0.18, 0.2, 0.18, 0.177, [0xb5562e, 0x2f6fae, 0xd9c23a, 0xb5562e, 0x3f8f4a][r])
				box(px - 0.12, y0 + 1.48, z - 0.2, 0.24, 0.12, 0.197, 0x4c8a2e)
				box(px - 0.01, y0 + 1.36, z - 0.003, 0.02, 0.1, 0.05, 0x333333)

## The floor under the lane: the passage's cobbles, the patios' floors after it, the plot's own earth at the end ("").
func _floor() -> void:
	home()
	var ends: Array = []
	for i in range(path.size()):
		var tg := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h: float = halves[i] + 0.2
		ends.append([path[i] + lft * h, path[i] - lft * h])        # (left, right: clockwise from above, as the Clavel's)
	var per := (runs[runs.size() - 1] - house_run) / float(FLOORS.size() - 1)
	for i in range(1, ends.size()):
		var r_mid: float = (runs[i] + runs[i - 1]) / 2.0
		var key: String = FLOORS[0] if r_mid < house_run else FLOORS[mini(1 + int((r_mid - house_run) / per), FLOORS.size() - 1)]
		if key == "":
			continue
		_floor_quad(ends[i - 1][0], ends[i][0], ends[i][1], ends[i - 1][1], key)

func _floor_quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, key: String, lift := 0.035) -> void:
	quad(Vector3(a.x, MapData.height(a) + lift, a.y), Vector3(b.x, MapData.height(b) + lift, b.y), Vector3(c.x, MapData.height(c) + lift, c.y), Vector3(d.x, MapData.height(d) + lift, d.y), key, Vector3.UP)

# ================= the ruins in the plot =================
## What is left of the plot's old house, seen over the wall from the street (the user's picture): two walls of rammed
## earth on courses of brick, their tops broken, in the plot's south corner, off the lane.
const RUINS := [[Vector2(-152.6, 160.6), Vector2(-152.8, 164.35), 4.2], [Vector2(-152.8, 164.35), Vector2(-147.2, 164.53), 3.6]]

func _ruins() -> void:
	var n := 0
	for r: Array in RUINS:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var tall: float = r[2]
		var L := face(a, b)
		var cols := int(ceil(L / 0.55))
		var g0 := minf(MapData.height(a), MapData.height(b)) - 0.3     # (its foot, under the ground all along)
		var tops: Array[float] = []
		for k in range(cols):
			# (its broken top: highest in the middle of the wall, worn down to the ends, notched here and there)
			var f := sin(PI * (k + 0.5) / cols)
			tops.append(g0 + 0.3 + tall * (0.45 + 0.55 * f) - (0.6 if (k * 7 + n * 3) % 5 == 0 else 0.0) - (0.25 if (k * 3) % 4 == 1 else 0.0))
		# one skin of faces, not a box per column (their touching ends fought)
		for k in range(cols):
			var x0 := L * k / cols
			var x1 := L * (k + 1) / cols
			var hk: float = tops[k]
			quad(Vector3(x0, g0, -0.25), Vector3(x1, g0, -0.25), Vector3(x1, hk, -0.25), Vector3(x0, hk, -0.25), "tapial", Vector3(0, 0, -1))
			quad(Vector3(x1, g0, 0.25), Vector3(x0, g0, 0.25), Vector3(x0, hk, 0.25), Vector3(x1, hk, 0.25), "tapial", Vector3(0, 0, 1))
			quad(Vector3(x0, hk, -0.25), Vector3(x0, hk, 0.25), Vector3(x1, hk, 0.25), Vector3(x1, hk, -0.25), "tapial", Vector3.UP)
			if k + 1 < cols and absf(tops[k + 1] - hk) > 0.01:          # (the step up or down to the next column)
				var lo := minf(hk, tops[k + 1])
				var hi := maxf(hk, tops[k + 1])
				var nx := 1.0 if hk > tops[k + 1] else -1.0
				quad(Vector3(x1, lo, -0.25), Vector3(x1, lo, 0.25), Vector3(x1, hi, 0.25), Vector3(x1, hi, -0.25), "tapial", Vector3(nx, 0, 0))
			for row: float in [0.3, 1.4, 2.5]:                        # (the courses of brick, 2 cm proud on both faces)
				var y0 := g0 + row
				if y0 + 0.4 < hk:
					quad(Vector3(x0, y0, -0.27), Vector3(x1, y0, -0.27), Vector3(x1, y0 + 0.18, -0.27), Vector3(x0, y0 + 0.18, -0.27), "viejo", Vector3(0, 0, -1))
					quad(Vector3(x1, y0, 0.27), Vector3(x0, y0, 0.27), Vector3(x0, y0 + 0.18, 0.27), Vector3(x1, y0 + 0.18, 0.27), "viejo", Vector3(0, 0, 1))
					quad(Vector3(x0, y0 + 0.18, -0.27), Vector3(x1, y0 + 0.18, -0.27), Vector3(x1, y0 + 0.18, -0.25), Vector3(x0, y0 + 0.18, -0.25), "viejo", Vector3.UP)
					quad(Vector3(x1, y0 + 0.18, 0.27), Vector3(x0, y0 + 0.18, 0.27), Vector3(x0, y0 + 0.18, 0.25), Vector3(x1, y0 + 0.18, 0.25), "viejo", Vector3.UP)
		for e: Array in [[0.0, tops[0], -1.0], [L, tops[cols - 1], 1.0]]:      # (its two ends)
			var ex: float = e[0]
			quad(Vector3(ex, g0, -0.25), Vector3(ex, g0, 0.25), Vector3(ex, float(e[1]), 0.25), Vector3(ex, float(e[1]), -0.25), "tapial", Vector3(float(e[2]), 0, 0))
		n += 1
		home()
		yard.append(a)
		yard.append(b)

# ================= the things =================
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

## Washing across the lane in the patios, a table and its chairs, the paddling pool, buckets and pots by the walls;
## nothing in the passage nor in the plot.
func _garden() -> void:
	var s = shortcut
	var h0 := house_run
	for at: float in [h0 + 5.0, h0 + 14.0, h0 + 27.0]:
		var q: Array = _at(at)
		var c: Vector2 = q[0]
		var sd: Vector2 = q[1]
		s.tendedero(c + sd * (HALF - 0.05), c - sd * (HALF - 0.05), 2.0)
	var t: Array = _at(h0 + 20.5)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc, atan2(mt.x, mt.y))
	s.silla(mc + ms * 0.95, atan2(-ms.x, -ms.y))
	s.silla(mc - ms * 0.95, atan2(ms.x, ms.y))
	s.silla(mc + mt * 0.95, atan2(-mt.x, -mt.y), true)
	var bq: Array = _at(h0 + 2.0)                              # (the washing basket just out of the passage)
	s.cubo((bq[0] as Vector2) + (bq[1] as Vector2) * 0.4, true)
	var pq: Array = _at(h0 + 10.0)
	s.piscina((pq[0] as Vector2) - (pq[1] as Vector2) * 1.2)
	for k in range(8):
		var w: Array = _at(h0 + 3.5 + k * 4.4)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 0:
			s.cubo(by, k == 3)
		else:
			s.maceta(by)
