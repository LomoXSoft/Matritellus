extends "res://scripts/obra.gd"
## The corner of the Calle Real and the Calle del Palo on the Real's west side, up from the crossing: the map has no
## house on it (the user, 6 December 2026, on a picture of the bare corner taken in the game: «la de la esquina parece
## que falta en el juego», and then «Hazla a mano»). Built here by hand: three houses and a walled gap.
##
## Sources: Street View, November 2024 («10 C. Palo» before it, «40 C. Real» and «43 C. Real» across and up the Real,
## «9 C. Palo» across the crossing):
## - the Real's whole front from the sharp corner up to the gap: a brownish beige house of two floors under a range of
##   tiles: four balconies with green railings and wooden blinds, a door with a curtain and the meter box by it, a
##   broad opening shut by a wooden roller blind, barred windows;
## - the Palo's front from the corner: a cream house, two floors, a cornice of tiles under the eaves, blank its last
##   metres to the corner; a window behind a grille and over it one with a wooden roller blind. The two share the
##   point (their lots part on a slant from it) and one roof: a range down to each street, a hip over the corner;
## - between it and the brick house real_43, a narrow gap shut by a wall of brick, the beige house's old side wall over it;
## - down the Palo, between the corner house and palo_3, a low white house of one floor: a window and a door.
## Mine: where each opening stands (measured roughly from the views), the shades, how deep each house goes.
##
## Frame: the map's own (the node stands at the world's origin, level 0); each front is built in its own frame (face():
## x along it, +z out to the street, y the world's height). The ground falls 2.4 m down the Palo: each house has its own
## floor, and the ground floor's openings stand on the ground before them.

const A43 := Vector2(-48.4, -176.04)       # real_43's front corner on the plot (the Real's fronts run through it...)
const A43_FAR := Vector2(-46.78, -183.12)  # ...and its other one)
const S43 := Vector2(-52.52, -176.96)      # the back of real_43's side to the plot
const T43 := Vector2(-61.06, -181.06)      # and the next corner of its ring (the block's yards behind)
const P3 := Vector2(-67.21, -166.22)       # palo_3's front corner on the plot (the Palo's fronts run through it...)
const P3_FAR := Vector2(-80.21, -178.6)    # ...and its other one)
const Q3 := Vector2(-61.4, -174.16)        # the back of palo_3's side to the plot
const DEPTH_E := 8.0                       # the cream house: how deep from the Palo at its party wall with the white one
                                           # (its party wall with the beige house runs from the sharp corner on the slant)
const HUECO := 1.6                         # the walled gap beside real_43

const E_F1 := 3.15                         # the corner's two houses: the upper floor over their floor...
const E_TOP := 6.0                         # ...and their walls' top, under the cornice of tiles (one for both: one roof)
const B_F1 := 3.2
const W_TOP := 3.6                         # the low white house
const PITCH := 0.34
const RH := 2.0                            # the corner house's range of tiles: from its eaves to its ridge, in from the walls
const EAVE := 0.35
const W_RH := 1.6
const W_EAVE := 0.3
const PROUD := 0.04                        # the plinths over the walls
const HUECO_TALL := 2.6                    # the gap's wall over the street

## openings, each [from, to, what, a, b] along its front: "v" a window (a its sill, b its head over the ground before
## it), "p" a door (b its head), "g" a broad opening shut by a roller blind, "va" an upper window and "b" a balcony's
## door (a, b over the upper floor)
const ESQ_PALO_OPS := [[1.6, 2.6, "p", 0.0, 2.25], [4.9, 5.9, "v", 0.95, 2.3], [1.6, 2.6, "va", 0.15, 1.55], [4.9, 5.9, "va", 0.15, 1.55]]
const BEIS_OPS := [[2.6, 3.4, "v", 1.0, 2.2], [5.6, 6.6, "v", 0.95, 2.3], [9.4, 10.4, "p", 0.0, 2.3], [12.4, 14.6, "g", 0.0, 2.4],
	[17.2, 18.2, "v", 0.95, 2.3], [2.5, 3.5, "b", 0.0, 2.1], [5.5, 6.7, "b", 0.0, 2.15], [9.1, 11.1, "b", 0.0, 2.2],
	[17.0, 18.4, "b", 0.0, 2.15]]
const METER := 10.85                       # the meter box, by the door (Street View)
const BLANCA_OPS := [[0.9, 1.9, "v", 1.0, 2.2], [3.2, 4.2, "p", 0.0, 2.2]]

const TEJA := 0xa95f3c                     # the cornice's tiles
const MADERA := 0x6a4a30                   # the corner house's wood (its grille, its door)
const MADERA_D := 0x4a3222
const VERDE := 0x3c5a3a                    # the beige house's iron
const NEGRO := 0x26262a
const GLASS := 0x1f2a33
const BLIND := 0x9a7650                    # wooden roller blinds
const BLIND_D := 0x6e5238
const LOSA := 0xd4cfc4
const BORDILLO := 0xb9b4a8
const CAJA := 0xe6e3dc                     # the meter box
const HIERBA := [0x7d8a3c, 0x96924a, 0x6a7a34]

var fits := false
var corner := Vector2.ZERO                 # the sharp corner of the two streets' fronts
var u_real := Vector2.ZERO                 # up the Real from it
var u_palo := Vector2.ZERO                 # down the Palo from it
var out_real := Vector2.ZERO               # out of the fronts to each street
var out_palo := Vector2.ZERO
var angle := 0.0                           # the corner's, in degrees
var p_end := Vector2.ZERO                  # the cream house's end on the Palo...
var back := Vector2.ZERO                   # ...and where its two party walls meet inside (on the corner's bisector)
var g_end := Vector2.ZERO                  # where the gap begins on the Real
var g_back := Vector2.ZERO                 # its back corner on the beige house
var esq: Array = []                        # the four outlines on the map (the cream house's a triangle)
var beis: Array = []
var blanca: Array = []
var hueco: Array = []
var floors := {}                           # each house's floor
var tops := {}                             # each house's walls' top
var fronts: Array = []                     # [name, a, b, foot, top] of every front built
var openings := 0
var bal_y: Array = []                      # the balconies' floors, one line in a house
var doors: Array = []                      # [where, threshold over the ground before it]
var sills: Array = []                      # [where, foot over the ground before it] of the ground floor's windows
var balconies := 0
var grilles := 0
var roof_faces := 0
var ridges := 0
var ridge_y := 0.0
var paved := 0.0
var pave_min := {"Calle Real": 99.0, "Calle del Palo": 99.0}
var pave_at := {}
var wedge := 0.0                           # m2 of pavement laid before the sharp corner
var earth := 0.0
var weeds := 0
var _kt := 1.0                             # how far a thing standing out of one front runs on past the corner, per metre out

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the corner house
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.93, 0.7)), 0.08)
		"zocalo":           # its plinth, a shade greyer
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.8, 0.78, 0.72)), 0.06)
		"beis":             # the beige house
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.78, 0.66, 0.5)), 0.06)
		"beis_d":           # its band and its parapet's coping
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.7, 0.62, 0.5)), 0.05)
		"blanca":           # the low house
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.93)), 0.08)
		"piedra":           # a grey plinth
			m = _glow(Tex.mat("granular_concrete", Color(0.72, 0.7, 0.66)), 0.05)
		"medianera":        # the party walls standing over the neighbours
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.82, 0.78, 0.7)), 0.15)
		"vieja":            # the beige house's old side wall over the gap
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.72, 0.62, 0.48)), 0.1)
		"ladrillo":         # the gap's wall
			m = _glow(Tex.mat("red_brick_03@0.9", Color(1.0, 0.92, 0.86)), 0.04)
		"acera":
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"damero":
			m = preload("res://scripts/isleta_alto.gd").paving_at(W,true,148,Vector2(-65,-222))
		"tierra":           # the town's own bare earth (world.gd: in world space)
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
		if id != "real_43" and id != "palo_3":
			continue
		var raw: Array = hd["pieces"][0]["ring"]
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			for c: Vector2 in [A43, A43_FAR, S43, T43, P3, P3_FAR, Q3]:
				if p.distance_to(c) < 0.05:
					found += 1
	_geometria()
	var free := true                       # (and still no house of the map on the plot)
	for hd in MapData.houses:
		var raw: Array = hd["pieces"][0]["ring"]
		var poly := PackedVector2Array()
		for i in range(0, raw.size(), 2):
			poly.append(Vector2(float(raw[i]), float(raw[i + 1])))
		for pl: Array in [esq, beis, blanca]:
			if Geometry2D.is_point_in_polygon(_mid(pl), poly):
				free = false
	fits = found == 7 and free and angle > 40.0 and angle < 80.0
	if not fits:
		return
	_suelos()
	_esquina()
	_beis()
	_tejados()
	_blanca()
	_hueco()
	_aceras()
	_solidos()
	_commit()

# ---------------- where everything stands ----------------
func _geometria() -> void:
	u_real = (A43_FAR - A43).normalized()
	u_palo = (P3_FAR - P3).normalized()
	corner = A43 + u_real * ((P3 - A43).cross(u_palo) / u_real.cross(u_palo))
	out_real = Vector2(-u_real.y, u_real.x)               # (face(a, b) along u_real: its +z)
	out_palo = Vector2(u_palo.y, -u_palo.x)               # (face(a, b) along -u_palo)
	if out_real.dot(P3 - corner) > 0.0:
		out_real = -out_real
	if out_palo.dot(A43 - corner) > 0.0:
		out_palo = -out_palo
	angle = rad_to_deg(acos(clampf(u_real.dot(u_palo), -1.0, 1.0)))
	_kt = 1.0 / tan(deg_to_rad(angle) / 2.0)
	p_end = corner + u_palo * (DEPTH_E * _kt)
	back = p_end - out_palo * DEPTH_E
	g_end = A43 - u_real * HUECO
	g_back = g_end - out_real * (S43 - A43).dot(-out_real)
	esq = [corner, back, p_end]
	beis = [corner, g_end, g_back, S43, T43, Q3, back]
	blanca = [P3, p_end, back, Q3]
	hueco = [g_end, A43, S43, g_back]

static func _cruce(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.cross(e)
	if absf(den) < 0.0001:
		return p
	return p + d * ((q - p).cross(e) / den)

static func _mid(pl: Array) -> Vector2:
	var m := Vector2.ZERO
	for q: Vector2 in pl:
		m += q / pl.size()
	return m

func _g(q: Vector2) -> float:
	return MapData.height(q)

## the ground along a front, at x
func _gx(a: Vector2, b: Vector2, x: float) -> float:
	return _g(a + (b - a).normalized() * x)

## [lowest, highest] ground along a front
func _span(a: Vector2, b: Vector2) -> Vector2:
	var lo := 99.0
	var hi := -99.0
	var ln := a.distance_to(b)
	var n := maxi(2, int(ceil(ln / 0.5)))
	for k in range(n + 1):
		var y := _gx(a, b, ln * k / n)
		lo = minf(lo, y)
		hi = maxf(hi, y)
	return Vector2(lo, hi)

## each house's floor: at the highest ground before its front (no door sunk under it); the corner's two houses under
## one roof, their walls' top the same
func _suelos() -> void:
	floors["esq"] = _span(p_end, corner).y + 0.02
	floors["beis"] = _span(corner, g_end).y + 0.02
	floors["blanca"] = _span(P3, p_end).y + 0.02
	var top := maxf(float(floors["esq"]), float(floors["beis"])) + E_TOP
	tops["esq"] = top
	tops["beis"] = top
	tops["blanca"] = float(floors["blanca"]) + W_TOP

# ---------------- a front and its openings ----------------
## the openings of one front resolved to the world's heights: [x0, x1, what, y0, y1]
func _huecos(a: Vector2, b: Vector2, ops: Array, f1: float) -> Array:
	var out: Array = []
	for q: Array in ops:
		var x0: float = q[0]
		var x1: float = q[1]
		var what := String(q[2])
		var g := _gx(a, b, (x0 + x1) / 2.0)
		var y0 := 0.0
		var y1 := 0.0
		if what == "v" or what == "p" or what == "g":
			y0 = g + float(q[3])
			y1 = g + float(q[4])
		else:
			y0 = f1 + float(q[3])                 # (the upper floor is one level in each house: its balconies in one line)
			y1 = f1 + float(q[4])
		out.append([x0, x1, what, y0, y1, g])
	return out

## a front's wall: from under the lowest ground before it to `top`, with its openings cut
func _muro(nm: String, a: Vector2, b: Vector2, top: float, ops: Array, key) -> float:
	var ln := face(a, b)
	var sp := _span(a, b)
	var foot := sp.x - 0.6
	var holes: Array = []
	for q: Array in ops:
		holes.append(Rect2(float(q[0]), float(q[3]), float(q[1]) - float(q[0]), float(q[4]) - float(q[3])))
	masonry(0.0, ln, foot, top, holes, [], key, key)
	fronts.append([nm, a, b, foot, top])
	home()
	return ln

## the plinth along a front: `tall` over the ground on the wall's line, broken by the doors; at a sharp corner (m0 at
## its start, m1 at its end) its outer face runs on to meet the other street's
func _zocalo(a: Vector2, b: Vector2, tall: float, key, ops: Array, m0: bool, m1: bool, trim0 := 0.0, trim1 := 0.0) -> void:
	var ln := face(a, b)
	var foot := _span(a, b).x - 0.6
	var cuts: Array = []
	for q: Array in ops:
		if String(q[2]) == "p":
			cuts.append(Vector2(float(q[0]) - 0.02, float(q[1]) + 0.02))
	var runs: Array = []
	var x := trim0
	for c: Vector2 in cuts:
		if c.x > x:
			runs.append(Vector2(x, c.x))
		x = c.y
	if ln - trim1 > x:
		runs.append(Vector2(x, ln - trim1))
	for r: Vector2 in runs:
		var n := maxi(1, int(ceil((r.y - r.x) / 1.0)))
		for k in range(n):
			var xa := lerpf(r.x, r.y, float(k) / n)
			var xb := lerpf(r.x, r.y, float(k + 1) / n)
			var ya := _gx(a, b, xa) + tall
			var yb := _gx(a, b, xb) + tall
			var oa := xa - (PROUD * _kt if m0 and xa < 0.001 else 0.0)
			var ob := xb + (PROUD * _kt if m1 and xb > ln - 0.001 else 0.0)
			quad(Vector3(oa, foot, PROUD), Vector3(ob, foot, PROUD), Vector3(ob, yb, PROUD), Vector3(oa, ya, PROUD), key, Vector3(0, 0, 1))
			quad(Vector3(xa, ya, 0.0), Vector3(xb, yb, 0.0), Vector3(ob, yb, PROUD), Vector3(oa, ya, PROUD), key, Vector3.UP)
			if k == 0 and not (m0 and xa < 0.001):
				quad(Vector3(xa, foot, 0.0), Vector3(xa, foot, PROUD), Vector3(xa, ya, PROUD), Vector3(xa, ya, 0.0), key, Vector3(-1, 0, 0))
			if k == n - 1 and not (m1 and xb > ln - 0.001):
				quad(Vector3(xb, foot, 0.0), Vector3(xb, foot, PROUD), Vector3(xb, yb, PROUD), Vector3(xb, yb, 0.0), key, Vector3(1, 0, 0))
	pieces += 1
	home()

## a straight moulding along the front being built (its frame set): y0..y1, standing `out`; at a sharp corner its outer
## edge runs on to the other street's (m0 at x 0, m1 at x ln)
func _tira(ln: float, y0: float, y1: float, out: float, m0: bool, m1: bool, key, x0 := 0.0) -> void:
	var a0 := x0 - out * _kt if m0 else x0
	var a1 := ln + out * _kt if m1 else ln
	quad(Vector3(a0, y0, out), Vector3(a1, y0, out), Vector3(a1, y1, out), Vector3(a0, y1, out), key, Vector3(0, 0, 1))
	quad(Vector3(x0, y1, 0.0), Vector3(ln, y1, 0.0), Vector3(a1, y1, out), Vector3(a0, y1, out), key, Vector3.UP)
	quad(Vector3(x0, y0, 0.0), Vector3(ln, y0, 0.0), Vector3(a1, y0, out), Vector3(a0, y0, out), key, Vector3.DOWN)
	if not m0:
		quad(Vector3(x0, y0, 0.0), Vector3(x0, y0, out), Vector3(x0, y1, out), Vector3(x0, y1, 0.0), key, Vector3(-1, 0, 0))
	if not m1:
		quad(Vector3(ln, y0, 0.0), Vector3(ln, y0, out), Vector3(ln, y1, out), Vector3(ln, y1, 0.0), key, Vector3(1, 0, 0))
	pieces += 1

## the corner house's cornice of tiles: two courses of flat tiles and between them the ends of a row of round ones,
## stepping out under the eaves (the frame of its front set; `top` the walls' top)
func _alero(ln: float, top: float, m0: bool, m1: bool) -> void:
	_tira(ln, top - 0.34, top - 0.27, 0.07, m0, m1, TEJA)
	var x := (0.16 * _kt + 0.06) if m0 else 0.08
	var end := ln - ((0.16 * _kt + 0.06) if m1 else 0.08)
	var n := maxi(1, int((end - x) / 0.17))
	for k in range(n):
		var c := lerpf(x, end, (k + 0.5) / n)
		box(c - 0.06, top - 0.265, 0.0, 0.12, 0.07, 0.15, TEJA)
		box(c - 0.035, top - 0.255, 0.153, 0.07, 0.05, 0.004, 0x5a3222)    # (the hollow of the tile's end)
	_tira(ln, top - 0.19, top - 0.12, 0.19, m0, m1, TEJA)
	_tira(ln, top - 0.115, top + 0.06, 0.29, m0, m1, TEJA)

## a roller blind part way down inside an opening (`drop` of its height)
func _persiana(x0: float, x1: float, y0: float, y1: float, drop: float) -> void:
	box(x0, y1 - 0.18, -0.23, x1 - x0, 0.177, 0.05, BLIND_D)
	if drop <= 0.01:
		return
	var top := y1 - 0.18
	var d := (top - y0) * drop
	box(x0, top - d, -0.23, x1 - x0, d, 0.02, BLIND)
	var y := top - d + 0.04
	while y < top - 0.03:
		box(x0, y, -0.21, x1 - x0, 0.014, 0.01, BLIND_D)
		y += 0.08

## a door of two wooden leaves with panels, a step down to the street if the ground falls across it
func _puerta(x0: float, x1: float, y0: float, y1: float, g_lo: float, wood: int, wood_d: int) -> void:
	var w := (x1 - x0) / 2.0
	for k in range(2):
		var a := x0 + k * w
		box(a + 0.01, y0 + 0.01, -DEEP + 0.02, w - 0.02, y1 - y0 - 0.03, 0.05, wood)
		for j in range(3):
			var py := y0 + 0.22 + j * 0.66
			if py + 0.52 < y1 - 0.08:
				box(a + 0.08, py, -DEEP + 0.073, w - 0.16, 0.52, 0.02, wood_d)
	box(x0 + w - 0.01, y0 + 0.01, -DEEP + 0.073, 0.02, y1 - y0 - 0.03, 0.02, wood_d)
	box(x0 + w - 0.12, y0 + 1.1, -DEEP + 0.09, 0.05, 0.1, 0.03, 0xc9a24a)
	box(x0 - 0.06, minf(g_lo, y0) - 0.3, 0.0, x1 - x0 + 0.12, y0 - minf(g_lo, y0) + 0.36, 0.1, 0xb9b4a8)   # the step (3 cm over the pavement)

## the beige house's door: a curtain of broad stripes hung in the doorway, a dark door folded back behind it
func _cortina(x0: float, x1: float, y0: float, y1: float) -> void:
	box(x0 + 0.02, y0 + 0.01, -DEEP + 0.01, x1 - x0 - 0.04, y1 - y0 - 0.02, 0.03, 0x2a2420)
	var cols := [0x6a3a2a, 0xd9cdb4, 0x3f5a3c, 0xd9cdb4, 0x8a5a2a]
	var n := 10
	for k in range(n):
		var a := lerpf(x0 + 0.04, x1 - 0.04, float(k) / n)
		var b := lerpf(x0 + 0.04, x1 - 0.04, float(k + 1) / n)
		var fold := 0.025 if k % 2 == 0 else 0.0
		box(a, y0 + 0.05, -0.12 + fold, b - a, y1 - y0 - 0.175, 0.01, cols[k % cols.size()])
	box(x0, y1 - 0.12, -0.13, x1 - x0, 0.03, 0.03, 0x5a5a58)      # its rod
	box(x0 - 0.06, y0 - 0.3, 0.0, x1 - x0 + 0.12, 0.36, 0.1, 0xb9b4a8)

## a balcony: a thin slab with a moulded edge and an iron railing (bars between a top rail and a foot rail)
func _balcon(x0: float, x1: float, f: float, iron: int, out := 0.42) -> void:
	box(x0, f - 0.1 + 0.004, -0.03, x1 - x0, 0.1, out + 0.03, LOSA)
	box(x0 - 0.02, f - 0.14, out - 0.06, x1 - x0 + 0.04, 0.05, 0.08, LOSA)
	var z := out - 0.04
	var runs := [[Vector3(x0 + 0.03, 0, 0.02), Vector3(x0 + 0.03, 0, z)], [Vector3(x0 + 0.03, 0, z), Vector3(x1 - 0.03, 0, z)],
		[Vector3(x1 - 0.03, 0, z), Vector3(x1 - 0.03, 0, 0.02)]]
	for q: Array in runs:
		var p: Vector3 = q[0]
		var e: Vector3 = q[1]
		bar(p + Vector3(0, f + 0.95, 0), e + Vector3(0, f + 0.95, 0), 0.04, 0.02, iron)
		bar(p + Vector3(0, f + 0.06, 0), e + Vector3(0, f + 0.06, 0), 0.025, 0.02, iron)
		var run := p.distance_to(e)
		var n := maxi(1, int(round(run / 0.11)))
		for i in range(n + 1):
			var c := p.lerp(e, float(i) / n)
			box(c.x - 0.008, f + 0.06, c.z - 0.008, 0.016, 0.89, 0.016, iron)
	balconies += 1

## the openings of a front, each dressed: windows (glass, a blind, a grille on the ground floor), doors, balconies
func _vestir(ops: Array, grille_iron: int, door_kind: String, blinds: Array, bal_iron: int) -> void:
	var i := 0
	for q: Array in ops:
		var x0: float = q[0]
		var x1: float = q[1]
		var what := String(q[2])
		var y0: float = q[3]
		var y1: float = q[4]
		var g: float = q[5]
		var drop: float = blinds[i % blinds.size()]
		i += 1
		openings += 1
		match what:
			"v":
				window(Rect2(x0, y0, x1 - x0, y1 - y0), 0x3a2a1e, GLASS, 1)
				_persiana(x0, x1, y0, y1, drop)
				box(x0 - 0.05, y0 - 0.05, 0.0, x1 - x0 + 0.1, 0.05, 0.07, LOSA)
				grille(Rect2(x0, y0, x1 - x0, y1 - y0), 0.14, grille_iron)
				grilles += 1
				sills.append([x0, y0 - g])
			"p":
				if door_kind == "cortina":
					_cortina(x0, x1, y0, y1)
				else:
					_puerta(x0, x1, y0, y1, g, MADERA if door_kind == "madera" else 0x7a4a2c, MADERA_D)
				doors.append([x0, y0 - g])
			"g":
				_persiana(x0, x1, y0, y1, 1.0)
				box(x0 - 0.08, y0, 0.004, 0.08, y1 - y0, 0.04, MADERA_D)          # (off the wall's face)
				box(x1, y0, 0.004, 0.08, y1 - y0, 0.04, MADERA_D)
				box(x0 - 0.08, y1, 0.004, x1 - x0 + 0.16, 0.1, 0.05, MADERA_D)
				doors.append([x0, y0 - g])
			"va":
				window(Rect2(x0, y0, x1 - x0, y1 - y0), 0x3a2a1e, GLASS, 1)
				_persiana(x0, x1, y0, y1, drop)
				box(x0 - 0.05, y0 - 0.05, 0.0, x1 - x0 + 0.1, 0.05, 0.07, LOSA)
			"b":
				window(Rect2(x0, y0, x1 - x0, y1 - y0), 0x3a2a1e, GLASS, 1)
				_persiana(x0, x1, y0, y1, drop)
				_balcon(x0 - 0.3, x1 + 0.3, y0, bal_iron)
				bal_y.append(y0)

# ---------------- the cream house on the Palo ----------------
func _esquina() -> void:
	var top: float = tops["esq"]
	var f1: float = float(floors["esq"]) + E_F1
	var palo_ops := _huecos(p_end, corner, ESQ_PALO_OPS, f1)
	var ln := _muro("esquina, Palo", p_end, corner, top + 0.18, palo_ops, "crema")
	face(p_end, corner)
	_vestir(palo_ops, MADERA, "madera", [0.0, 0.5, 0.7, 0.3], NEGRO)
	_alero(ln, top, false, true)
	home()
	_zocalo(p_end, corner, 0.6, "zocalo", palo_ops, false, true, 0.005, 0.0)
	# its party walls over the neighbours
	ring_walls(esq, _span(p_end, corner).x - 0.6, top + 0.07, "medianera", [2])
	flat(PackedVector2Array(esq), top - 0.02, 0x8f8a80)

## The roof of the corner's two houses: a range of tiles down to each street meeting in a hip over the sharp corner, a
## hip at each end (over the gap, over the white house); laid over each house's piece (both convex), the same planes
func _tejados() -> void:
	var top: float = tops["esq"]
	var y0 := top + 0.08
	var e_r := corner + out_real * EAVE
	var e_p := corner + out_palo * EAVE
	var tip := _cruce(e_r, u_real, e_p, u_palo)
	var dd := 2.0 * (RH + EAVE)
	var planes := [_slope(e_r, -out_real, y0, 0), _slope(e_p, -out_palo, y0, 0), _back(e_r, -out_real, y0, dd), _back(e_p, -out_palo, y0, dd),
		_slope(g_end, -u_real, y0, 2), _slope(p_end, -u_palo, y0, 2)]
	var on_beis := PackedVector2Array([tip, g_end + out_real * EAVE, g_back, back])
	var on_esq := PackedVector2Array([tip, back, p_end + out_palo * EAVE])
	_tejado([[on_beis, [0, 2, 4]], [on_esq, [1, 3, 5]]], planes, y0)   # (each range under its own planes: the Palo's back would sink the beige)
	ridge_y = maxf(ridge_y, y0 + PITCH * (dd / 2.0))

## a plane of roof rising at PITCH from the line through `e` inwards (`v`), y0 on it: [c, gradient, kind]
func _slope(e: Vector2, v: Vector2, y0: float, kind: int) -> Array:
	return [y0 - PITCH * e.dot(v), v * PITCH, kind]

## the back of a range: falling inwards to y0 at `dd` in from `e`
func _back(e: Vector2, v: Vector2, y0: float, dd: float) -> Array:
	return [y0 + PITCH * dd + PITCH * e.dot(v), -v * PITCH, 1]

func _h(pl: Array, p: Vector2) -> float:
	return float(pl[0]) + (pl[1] as Vector2).dot(p)

## keep of a convex outline what lies where c + g.p <= 0
static func _corta(poly: PackedVector2Array, c: float, g: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := poly.size()
	for i in range(n):
		var p := poly[i]
		var q := poly[(i + 1) % n]
		var fp := c + g.dot(p)
		var fq := c + g.dot(q)
		if fp <= 0.0:
			if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.0005:
				out.append(p)
		if (fp < 0.0 and fq > 0.0) or (fp > 0.0 and fq < 0.0):
			var r := p.lerp(q, fp / (fp - fq))
			if out.is_empty() or out[out.size() - 1].distance_to(r) > 0.0005:
				out.append(r)
	if out.size() > 1 and out[0].distance_to(out[out.size() - 1]) < 0.0005:
		out.remove_at(out.size() - 1)
	return out

## A roof of tiles over convex outlines (sharing edges), each [outline, the indices of its planes]: at each spot the
## lowest of its planes (so the ranges meet in ridges and hips by themselves), nothing under y0 (the flat roof is
## there); ridge tiles along the creases, but not where two backs meet
func _tejado(foots: Array, planes: Array, y0: float) -> void:
	home()
	var regions: Array = []                  # [outline, its plane's index]
	var rims: Array = []                     # the outlines' edges not shared with another
	for fo: Array in foots:
		var f: PackedVector2Array = fo[0]
		for e in range(f.size()):
			var a := f[e]
			var b := f[(e + 1) % f.size()]
			var shared := false
			for go: Array in foots:
				var g2: PackedVector2Array = go[0]
				if g2 == f:
					continue
				for k in range(g2.size()):
					if g2[k].distance_to(b) < 0.001 and g2[(k + 1) % g2.size()].distance_to(a) < 0.001:
						shared = true
			if not shared:
				rims.append([a, b])
	for fo: Array in foots:
		var foot: PackedVector2Array = fo[0]
		var own: Array = fo[1]
		for i: int in own:
			var pa: Array = planes[i]
			var poly := foot
			for j: int in own:
				if j != i:
					var pb: Array = planes[j]
					poly = _corta(poly, float(pa[0]) - float(pb[0]), (pa[1] as Vector2) - (pb[1] as Vector2))
			poly = _corta(poly, y0 - float(pa[0]), -(pa[1] as Vector2))
			regions.append([poly, i])
			if poly.size() >= 3:
				_tejas(poly, pa)
	var done := {}
	for r: Array in regions:
		var poly: PackedVector2Array = r[0]
		var i: int = r[1]
		if poly.size() < 3:
			continue
		var pa: Array = planes[i]
		for k in range(poly.size()):
			var p := poly[k]
			var q := poly[(k + 1) % poly.size()]
			if p.distance_to(q) < 0.05 or maxf(_h(pa, p), _h(pa, q)) < y0 + 0.1:
				continue
			var m := (p + q) / 2.0
			var near := {}                       # the planes of the outlines this edge lies in or on
			for fo: Array in foots:
				var f: PackedVector2Array = fo[0]
				var inside := Geometry2D.is_point_in_polygon(m, f)
				for k2 in range(f.size()):
					if Geometry2D.get_closest_point_to_segment(m, f[k2], f[(k2 + 1) % f.size()]).distance_to(m) < 0.01:
						inside = true
				if inside:
					for j: int in fo[1]:
						near[j] = true
			var rim := false
			for e: Array in rims:
				if Geometry2D.get_closest_point_to_segment(m, e[0], e[1]).distance_to(m) < 0.01:
					rim = true
			if rim:
				continue
			for j: int in near.keys():
				if j == i:
					continue
				var pb: Array = planes[j]
				if absf(_h(pb, m) - _h(pa, m)) > 0.004:
					continue
				if int(pa[2]) == 1 and int(pb[2]) == 1:
					continue
				var key := "%d_%d_%.1f_%.1f" % [mini(i, j), maxi(i, j), m.x, m.y]
				if done.has(key):
					continue
				done[key] = true
				ridge(Vector3(p.x, _h(pa, p), p.y), Vector3(q.x, _h(pa, q), q.y))
				ridges += 1

## one plane's piece of a roof, laid in tiles
func _tejas(poly: PackedVector2Array, pa: Array) -> void:
	var laid := false
	for k in range(1, poly.size() - 1):
		var a := poly[0]
		var b := poly[k]
		var c := poly[k + 1]
		if absf((b - a).cross(c - a)) < 0.0004:
			continue
		roof([Vector3(a.x, _h(pa, a), a.y), Vector3(b.x, _h(pa, b), b.y), Vector3(c.x, _h(pa, c), c.y)])
		laid = true
	if laid:
		roof_faces += 1

# ---------------- the beige house on the Real ----------------
func _beis() -> void:
	var top: float = tops["beis"]
	var f1: float = float(floors["beis"]) + B_F1
	var ops := _huecos(corner, g_end, BEIS_OPS, f1)
	var ln := _muro("beis", corner, g_end, top + 0.18, ops, "beis")
	face(corner, g_end)
	_vestir(ops, VERDE, "cortina", [0.5, 0.75, 0.0, 1.0, 0.45, 0.3, 0.65, 0.2, 0.55], VERDE)
	_tira(ln, f1 - 0.28, f1 - 0.16, 0.035, true, false, "beis_d")               # the band under the upper floor
	_alero(ln, top, true, false)
	var door_g: float = ops[2][5]
	box(METER - 0.21, door_g + 1.25, 0.0, 0.42, 0.5, 0.13, CAJA)               # the meter box by the door
	box(METER - 0.17, door_g + 1.29, 0.133, 0.34, 0.42, 0.004, 0xd2cec6)
	home()
	_zocalo(corner, g_end, 0.6, "piedra", ops, true, false, 0.0, 0.0)
	# its walls round the plot, the old side one over the gap (showing over its wall)
	var lo := _span(corner, g_end).x - 0.6
	ring_walls(beis, lo, top + 0.07, "medianera", [0, 1])
	_pared(g_end, g_back, lo, top + 0.07, "vieja")
	flat(PackedVector2Array(beis), top - 0.02, 0x8f8a80)

## one face of wall from a to b, facing out of the house on its left (the side away from the house's middle)
func _pared(a: Vector2, b: Vector2, y0: float, y1: float, key) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	var mid := _mid(beis)
	var aa := a
	var bb := b
	if n.dot(mid - a) > 0.0:                         # (face() turns +z to the left of a->b: away from the house)
		aa = b
		bb = a
		d = -d
	var inward := Vector2(d.y, -d.x)
	aa += inward * 0.025
	bb += inward * 0.025
	var ln := face(aa, bb)
	pieces += 1
	quad(Vector3(0, y0, 0), Vector3(ln, y0, 0), Vector3(ln, y1, 0), Vector3(0, y1, 0), key, Vector3(0, 0, 1))
	home()

# ---------------- the low white house ----------------
func _blanca() -> void:
	var top: float = tops["blanca"]
	var ops := _huecos(P3, p_end, BLANCA_OPS, top)
	var ln := _muro("blanca", P3, p_end, top + 0.16, ops, "blanca")
	face(P3, p_end)
	_vestir(ops, NEGRO, "chapa", [0.4], NEGRO)
	_tira(ln, top - 0.12, top + 0.02, 0.12, false, false, TEJA)                  # a course of tiles under its eaves
	home()
	_zocalo(P3, p_end, 0.5, "piedra", ops, false, false, 0.0, 0.005)
	ring_walls(blanca, _span(P3, p_end).x - 0.6, top + 0.07, "medianera", [0])
	flat(PackedVector2Array(blanca), top - 0.02, 0x8f8a80)
	var y0 := top + 0.08
	var e := P3 + out_palo * W_EAVE
	var foot := PackedVector2Array([P3 + out_palo * W_EAVE, p_end + out_palo * W_EAVE, back, Q3])
	_tejado([[foot, [0, 1]]], [_slope(e, -out_palo, y0, 0), _back(e, -out_palo, y0, 2.0 * (W_RH + W_EAVE))], y0)

# ---------------- the walled gap ----------------
func _hueco() -> void:
	var ln := face(g_end, A43)
	var sp := _span(g_end, A43)
	var top := sp.y + HUECO_TALL
	box(0.0, sp.x - 0.6, -0.22, ln, top - sp.x + 0.6, 0.22, "ladrillo")
	box(-0.0, top, -0.25, ln, 0.06, 0.29, LOSA)                                  # its coping
	fronts.append(["hueco", g_end, A43, sp.x - 0.6, top])
	home()
	# inside: earth over the street's sheet of pavement, a few weeds at the foot of the walls
	earth += _lay(PackedVector2Array(hueco), -0.02, "tierra")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4413
	for k in range(14):
		var q := _mid(hueco).lerp(hueco[k % 4], rng.randf_range(0.55, 0.9))
		var r := rng.randf_range(0.08, 0.2)
		ball(Vector3(q.x, _g(q) + r * 0.3, q.y), r, HIERBA[rng.randi() % HIERBA.size()], rng.randf_range(0.6, 1.1), 6, 4)
		weeds += 1

# ---------------- the pavements ----------------
## how far a spot is from the asphalt of one street as world.gd lays it (fitted between the facades), negative on it
func _edge_on(q: Vector2, street: String) -> float:
	var best := 99.0
	for s in MapData.segs:
		if String(s.road.get("n", "")) != street:
			continue
		best = minf(best, MapData.seg_point(s, q).distance_to(q) - MapData.fitted_hw(s))
	return best

## how far from any street's asphalt
func _edge(q: Vector2) -> float:
	return minf(_edge_on(q, "Calle Real"), _edge_on(q, "Calle del Palo"))

## the pavement before the fronts from a to b along `street` (3 cm over the ground, its kerb 5 cm and 22 cm wide, as
## casas.gd lays them); returns [its width at a, at b]
func _acera(a: Vector2, b: Vector2, o: Vector2, street: String) -> Vector2:
	var ln := a.distance_to(b)
	var d := (b - a) / ln
	var n := maxi(1, int(ceil(ln / 1.0)))
	var deep: Array = []
	for i in range(n + 1):
		var p := a + d * (ln * i / n)
		var dd := _edge_on(p + o * 0.3, street) + 0.3
		if dd < 0.3:
			dd = 0.0
		deep.append(minf(dd, 4.0))
		if dd > 0.0 and dd < float(pave_min[street]):
			pave_min[street] = dd
			pave_at[street] = p
	for i in range(n):
		var da: float = deep[i]
		var db: float = deep[i + 1]
		if da <= 0.0 or db <= 0.0:
			continue
		var pa := a + d * (ln * i / n)
		var pb := a + d * (ln * (i + 1) / n)
		paved += _lay(PackedVector2Array([pa, pb, pb + o * (db - 0.2), pa + o * (da - 0.2)]), 0.03, "damero" if street=="Calle Real" else "acera")
		_bordillo(pa + o * (da - 0.2), pb + o * (db - 0.2), pb + o * (db + 0.02), pa + o * (da + 0.02))
	return Vector2(float(deep[0]), float(deep[n]))

## a stretch of kerb: its top 5 cm over the ground, its face down to the asphalt along the outer edge c -> d
func _bordillo(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	_lay(PackedVector2Array([a, b, c, d]), 0.05, BORDILLO)
	home()
	var n := Vector3(c.x - d.x, 0, c.y - d.y).cross(Vector3.UP).normalized()
	if Vector2(n.x, n.z).dot(c - b) < 0.0:
		n = -n
	quad(Vector3(d.x, _g(d) - 0.03, d.y), Vector3(c.x, _g(c) - 0.03, c.y), Vector3(c.x, _g(c) + 0.05, c.y), Vector3(d.x, _g(d) + 0.05, d.y), BORDILLO, n)

func _aceras() -> void:
	home()
	var wr := _acera(corner, A43, out_real, "Calle Real")
	var wp := _acera(P3, corner, out_palo, "Calle del Palo")
	# before the sharp corner: the wedge between the two pavements, to where their kerbs meet
	var dr := wr.x
	var dp := wp.y
	if dr <= 0.0 or dp <= 0.0:
		return
	var ir := corner + out_real * (dr - 0.2)
	var ip := corner + out_palo * (dp - 0.2)
	var c_in := _cruce(ir, u_real, ip, u_palo)
	var orr := corner + out_real * (dr + 0.02)
	var op := corner + out_palo * (dp + 0.02)
	var c_out := _cruce(orr, u_real, op, u_palo)
	var w := PackedVector2Array([corner, ip, c_in, ir])
	if Geometry2D.triangulate_polygon(w).is_empty():
		w.reverse()
	wedge = _lay(w, 0.03, "damero")
	paved += wedge
	_bordillo(ir, c_in, c_out, orr)
	_bordillo(c_in, ip, op, c_out)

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

# ---------------- what stops you, and what keeps clear of it ----------------
func _solidos() -> void:
	var lo := minf(_span(P3, p_end).x, _span(corner, A43).x) - 1.0
	for pr: Array in [[esq, float(tops["esq"]) + 0.2], [beis, float(tops["beis"]) + 0.2], [blanca, float(tops["blanca"]) + 0.2], [hueco, _span(g_end, A43).y + HUECO_TALL]]:
		var pl: Array = pr[0]
		var poly := PackedVector2Array(pl)
		for part in Geometry2D.decompose_polygon_in_convex(poly):
			var pts: Array = []
			for q: Vector2 in part:
				pts.append(q)
			_prism(pts, lo, float(pr[1]))
		MapData.keep_walk_clear(poly)
	# the fronts' feet, for the self-test's check that nothing stands in a street
	for f: Array in fronts:
		var a: Vector2 = f[1]
		var b: Vector2 = f[2]
		for t: float in [0.05, 0.5, 0.95]:
			yard.append(a.lerp(b, t))
	# no bench, bin or parked car at random in the houses' first metres (props.gd, detalles.gd)
	if W.get("sin_muebles") != null:
		for f: Array in fronts:
			var a: Vector2 = f[1]
			var b: Vector2 = f[2]
			var ln := a.distance_to(b)
			var d := (b - a) / ln
			var o := Vector2(-d.y, d.x)
			var x := 0.5
			while x < ln:
				for z: float in [-0.5, -1.3]:
					var q := a + d * x + o * z
					W.sin_muebles.append(Rect2(q - Vector2(0.5, 0.5), Vector2(1.0, 1.0)))
				x += 1.0
