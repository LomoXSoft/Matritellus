extends "res://scripts/obra.gd"
## The wall of the empty plot across the Calle del Palo from the nursery school (calasanz.gd), on the corner of the
## Calle del Arroyuelo Medio (the user, 6 December 2026: «Para la siguiente versión, antes de seguir con lo que estamos,
## podrías hacer el muro de ladrillo de enfrente de calasanz»). The map has no house there: the plot is shut to both
## streets by a wall built here by hand, no rebake.
##
##   - along the Palo, from the grey nave (palo_8) to the corner: first a run of black sheet metal, a gate and a fixed
##     panel on a concrete sill, then bare red brick 2.15 m high, its bays between pilasters a little proud, coped with
##     a course of bricks on edge; two of its bays painted (Street View shows graffiti there: the walls are handed to
##     props.gd for the peñas' own tags, world.hand_tags);
##   - a pier at the corner;
##   - along the Arroyuelo Medio, down to the block of flats (toledo_4): bays of a brick plinth, white render and a band
##     of brick, 2 m high, stepping down with the street at the pilasters;
##   - its own pavement before both, from the wall to the kerb (casas.gd lays none where the map has no house).
##
## Sources: Street View, November 2024 («2 C. Palo», «59 C. Arroyuelo Medio», «22 C. Arroyuelo Medio»): the wall's
## height against the people walking by, the pilasters, the black metal by the nave, the white stretch round the
## corner. The map: palo_8's front corner and toledo_4's corner on the Arroyuelo; the corner of the two streets is mine
## (6.2 m off the Palo's middle line, 6.6 m off the Arroyuelo's). Left out: the half-built block behind, the bins
## (detalles.gd sets its own), the poles.
##
## Added at the user's word (6 December 2026, on the picture of the corner: «En la realidad ahí hay aparcamiento y
## arbolitos recortados... Tampoco he puesto la farola y la señal de paso de peatones de la esquina»):
##   - along the Arroyuelo, past the first bays, the pavement narrows to 1.8 m and a row of bays for parking side by
##     side (2.5 m each, painted) opens between its kerb and the street;
##   - small clipped trees, a round head on a thin trunk, each in its pit;
##   - a lamp (a lantern, as the user likes them: farola_calle.gd) on the Palo's pavement by the corner, and the blue
##     sign of a pedestrian crossing at the corner (props.gd, world.extra_props).
## The traffic island across the Arroyuelo is palo_isleta.gd's.
##
## Frame: the map's own (the node stands at the world's origin, level 0); each leg and each bay is built in a frame of
## its own (face(): x along the wall, +z out to the street).

const FarolaS = preload("res://scripts/farola_calle.gd")

const P8 := Vector2(-99.34, -183.59)       # palo_8's front corner (the grey nave): the wall starts at it
const KC := Vector2(-124.62, -209.55)      # the corner of the two streets
const T4 := Vector2(-141.9, -180.9)        # toledo_4's corner on the Arroyuelo Medio: the wall ends at it
const THICK := 0.24                        # the wall's thickness
const TOP := 2.15                          # the brick wall's top over the street (under its coping)
const COPE := 0.11                         # the coping: a course of bricks on edge, 2 cm proud both sides
const PIL_HALF := 0.18                     # a pilaster's half width...
const PIL_OUT := 0.06                      # ...and how far proud of both faces it stands
const PIL_UP := 0.05                       # its top over the coping
const CORNER_LEG := 0.5                    # how far the corner's pier runs along each leg
const GATE_X := [0.09, 2.8, 5.45]          # the black metal by the nave: the gate's leaf, then a fixed sheet, to the pier
const PIER_X := 5.65                       # the pier between the metal and the brick (0.4 wide)
const GATE_H := 1.95
const BAYS_PALO := 8
const BAYS_ARR := 8
const PLINTH := 0.75                       # the white stretch: its brick plinth...
const RENDER_TOP := 1.7                    # ...its render up to here...
const WHITE_TOP := 2.0                     # ...a band of brick to its top (under the coping)
const TAG_BAYS := [2, 5]                   # the Palo's bays with graffiti (counted from the pier by the metal)
const TAG_ROOM := 1.65                     # (so that the squarest of the peñas' logos, 0.55 m up, stays under the coping)
const BAY_X0 := 16.0                       # the parking bays along the Arroyuelo: from here along the leg (past the bins of detalles.gd)...
const BAY_END := 0.6                       # ...to this short of its end (the block of flats)
const BAY_PAVE := 1.8                      # the pavement left before them (the wall to the kerb)
const BAY_W := 2.5                         # a bay's width...
const BAY_LONG := 4.5                      # ...and its length, out from the kerb (its painted lines)
const KERB_W := 0.22                       # (casas.gd's kerb: a contract with MapData.SLAB_EDGE)
const TREES := [[4.5, 1.3], [18.0, 1.0], [21.0, 1.0], [27.5, 1.0], [29.8, 1.0]]   # the clipped trees on the Arroyuelo: along, out (the containers of detalles.gd stand at 10 to 15.5; the zebras land at 22.3-25.7 and 31.6 on)
const ZEBRA_CLEAR := 0.3                   # the bays keep this far off the landing of a zebra crossing
const LAMP_BACK := 2.4                     # the lamp on the Palo: this far back from the corner...
const SIGN_IN := 0.45                      # ...and it and the crossing's sign this far in from the kerb
const BORDILLO := 0xb9b4a8                 # the kerb (casas.gd's)
const PINTURA := 0xeeebe2                  # the bays' white lines
const TRONCO := 0x6b5a45
const TIERRA := 0x4e3d2c
const METAL := 0x1e1e20
const METAL_D := 0x121214
const RUST := 0x5a3a2a
const SILL := 0x8e8e8a

var fits := false
var bays := 0
var pilasters := 0
var corners := 0
var tags := 0
var gate := false
var paved := 0.0
var pave_min := 99.0                       # the narrowest pavement left before the wall (m)
var pave_min_at := Vector2.ZERO
var tops: Array = []                       # per bay: [its middle on the map, its coping's top over the street at its ends (lower, higher)]
var legs: Array = []                       # per leg: [from, to]
var ground_lo := 99.0                      # the street's ground before the wall, at the lowest and the highest
var ground_hi := -99.0
var tag_spots: Array = []                  # where the wall was handed to props.gd for a peña's tag
var bay_lines := 0                         # the parking: its painted lines, its asphalt (m2)
var bay_area := 0.0
var bay_spots: Array = []                  # the middle of each bay, on the map
var bay_runs: Array = []                   # the runs of bays along the Arroyuelo: [from, to] along the leg
var zebra_spans: Array = []                # where world.gd's zebra crossings land on the Arroyuelo's pavement: [from, to] along the leg
var trees := 0
var tree_spots: Array = []
var lamp_at := Vector2.INF                 # the lamp and the crossing's sign, on the map
var sign_at := Vector2.INF

var _fa := Vector2.ZERO                    # the leg being built: its start, along, out
var _fd := Vector2.RIGHT
var _fo := Vector2.DOWN

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the bare red brick (as the Teniente Infante's walled plot)
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.72, 0.38, 0.28)
				m = tm
		"revoco":           # the white render of the stretch on the Arroyuelo, a little grubby
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.99, 0.96)), 0.24)      # (white in the shade too: it faces north-west)
		"acera":
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"asfalto":          # the bays' asphalt: the street's own (world.gd's ribbon)
			m = W._tmat(0x77727a, "asphalt", 3.0)
		"copa":             # the clipped trees' heads
			m = W._tmat(0x587f38, "leaf", 1.2)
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
		if id == "palo_8" or id == "toledo_4":
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				var p := Vector2(float(raw[i]), float(raw[i + 1]))
				if p.distance_to(P8) < 0.05 or p.distance_to(T4) < 0.05:
					found += 1
	fits = found == 2
	if not fits:
		return
	legs = [[P8, KC], [KC, T4]]
	_palo()
	_arroyuelo()
	_esquina()
	_farola()
	_commit()

# ---------------- the frame of a leg ----------------
func _leg(a: Vector2, b: Vector2) -> float:
	_fa = a
	_fd = (b - a).normalized()
	_fo = Vector2(-_fd.y, _fd.x)
	return a.distance_to(b)

func _on(x: float, z: float) -> Vector2:
	return _fa + _fd * x + _fo * z

func _g(q: Vector2) -> float:
	return MapData.height(q)

## the street's ground before the wall at x along the leg
func _gs(x: float) -> float:
	var y := _g(_on(x, 0.4))
	ground_lo = minf(ground_lo, y)
	ground_hi = maxf(ground_hi, y)
	return y

# ---------------- the Palo ----------------
func _palo() -> void:
	var ln := _leg(P8, KC)
	var foot := _gs(PIER_X)
	_gate(_gs((GATE_X[0] + GATE_X[2]) / 2.0))
	var w := (ln - PIER_X) / BAYS_PALO
	for i in range(BAYS_PALO):
		var xa := PIER_X + w * i
		var xb := xa + w
		var f := (_gs(xa) + _gs(xb)) / 2.0
		var top := f + TOP
		_bay(xa, xb if i < BAYS_PALO - 1 else ln - CORNER_LEG / 2.0, f, top, false)
		if i > 0:
			var prev := (_gs(xa - w) + _gs(xa)) / 2.0 + TOP
			_pilaster(xa, minf(_gs(xa - w), _gs(xb)) - 0.62, maxf(prev, top) + COPE + PIL_UP, PIL_HALF)
		if TAG_BAYS.has(i):
			var at := _on((xa + xb) / 2.0, 0.0)
			if "hand_tags" in W:
				W.hand_tags.append([at, _fo, TAG_ROOM, _gs((xa + xb) / 2.0)])
				tag_spots.append(at)
				tags += 1
	# the pier between the metal and the brick
	_pilaster(PIER_X, minf(_gs(GATE_X[2]), _gs(PIER_X + w)) - 0.62, foot + TOP + COPE + PIL_UP, 0.2)
	_acera(0.0, ln)
	MapData.keep_walk_clear(PackedVector2Array([_on(0.0, 0.08), _on(ln, 0.08), _on(ln, -THICK - 0.08), _on(0.0, -THICK - 0.08)]))

## the black metal by the nave: a gate's leaf, then a fixed sheet, on a concrete sill, set back in the wall's line
func _gate(foot: float) -> void:
	face(_on(0.0, 0.0), _on(1.0, 0.0))
	box(0.0, foot - 0.3, -THICK, GATE_X[2] + 0.15, 0.38, THICK + 0.02, SILL)       # the sill (on into the pier)
	var y0 := foot + 0.08
	# the posts
	box(0.01, y0 - 0.02, -0.17, 0.08, GATE_H + 0.02, 0.1, METAL_D)
	box(GATE_X[1] - 0.04, y0 - 0.02, -0.17, 0.08, GATE_H + 0.02, 0.1, METAL_D)
	# the leaf: a sheet, its frame, its upright ribs, rust along its foot, a lock
	var x0: float = GATE_X[0] - 0.005
	var x1: float = GATE_X[1] - 0.035
	box(x0, y0 + 0.02, -0.13, x1 - x0, GATE_H - 0.04, 0.025, METAL)
	for r: Array in [[y0 + 0.04, 0.06], [y0 + GATE_H - 0.1, 0.06], [y0 + GATE_H * 0.5, 0.05]]:
		box(x0 + 0.01, r[0], -0.118, x1 - x0 - 0.02, r[1], 0.026, METAL_D)
	for x in [x0 + 0.01, x1 - 0.07]:                             # (each detail's back and front 3 mm or more from the others')
		box(x, y0 + 0.03, -0.121, 0.06, GATE_H - 0.06, 0.032, METAL_D)
	var rx := x0 + 0.25
	while rx < x1 - 0.2:
		box(rx, y0 + 0.19, -0.115, 0.025, GATE_H - 0.3, 0.017, METAL_D)
		rx += 0.25
	box(x0 + 0.08, y0 + 0.03, -0.111, x1 - x0 - 0.16, 0.13, 0.0095, RUST)
	box(x1 - 0.2, y0 + 1.0, -0.124, 0.06, 0.1, 0.041, 0x58585a)
	# the fixed sheet: lower, three rails across it
	var s0: float = GATE_X[1] + 0.035
	var s1: float = GATE_X[2] + 0.02
	var sh := GATE_H - 0.07
	box(s0, y0 + 0.02, -0.13, s1 - s0, sh, 0.025, METAL)
	for k in range(3):
		box(s0 + 0.01, y0 + 0.2 + (sh - 0.35) * k / 2.0, -0.118, s1 - s0 - 0.03, 0.05, 0.024, METAL_D)
	box(s0 + 0.05, y0 + 0.03, -0.111, s1 - s0 - 0.1, 0.1, 0.0095, RUST)
	home()
	_prism([_on(0.0, 0.03), _on(GATE_X[2] + 0.1, 0.03), _on(GATE_X[2] + 0.1, -0.2), _on(0.0, -0.2)], foot - 0.5, foot + GATE_H + 0.06)
	yard.append(_on(GATE_X[1], 0.0))
	gate = true

# ---------------- the Arroyuelo Medio ----------------
func _arroyuelo() -> void:
	var ln := _leg(KC, T4)
	var w := ln / BAYS_ARR
	var prev_top := -99.0
	var prev_lo := 99.0
	for i in range(BAYS_ARR):
		var xa := w * i
		var xb := xa + w
		var f := maxf(_gs(xa), _gs(xb)) - 0.08            # (its top 2 m over the street at its higher end; more at its lower)
		var top := f + WHITE_TOP
		var lo := minf(_gs(xa), _gs(xb)) - 0.62
		_bay(xa if i > 0 else CORNER_LEG / 2.0, xb, f, top, true, i == BAYS_ARR - 1)
		if i > 0:
			_pilaster(xa, minf(prev_lo, lo), maxf(prev_top, top) + COPE + PIL_UP, PIL_HALF)
		prev_top = top
		prev_lo = lo
	bay_runs = _runs(BAY_X0, ln - BAY_END, ln)
	_acera(0.0, ln, bay_runs)
	MapData.keep_walk_clear(PackedVector2Array([_on(0.0, 0.08), _on(ln, 0.08), _on(ln, -THICK - 0.08), _on(0.0, -THICK - 0.08)]))
	for t: Array in TREES:
		_leg(KC, T4)
		_arbolito(_on(float(t[0]), float(t[1])))

# ---------------- the pieces ----------------
## One bay of the wall from xa to xb along the leg, standing on `foot`, its top (under the coping) at `top`; `white`:
## the Arroyuelo's (a brick plinth, white render, a band of brick) rather than bare brick; `last`: it ends against the
## next house (its coping a little short of it)
func _bay(xa: float, xb: float, foot: float, top: float, white: bool, last := false) -> void:
	var lo := minf(_gs(xa), _gs(xb)) - 0.6
	var ln := face(_on(xa, 0.0), _on(xb, 0.0))
	if white:
		masonry(0.0, ln, lo, top, [], [Rect2(0.0, foot + PLINTH, ln, RENDER_TOP - PLINTH)], "ladrillo", "revoco")
	else:
		masonry(0.0, ln, lo, top, [], [], "ladrillo", "ladrillo")
	quad(Vector3(ln, lo, -THICK), Vector3(0.0, lo, -THICK), Vector3(0.0, top, -THICK), Vector3(ln, top, -THICK), "ladrillo", Vector3(0, 0, -1))
	# the coping (its ends a hair inside the pilasters: two bays' copings never meet face to face)
	var c0 := 0.004
	var c1 := ln - (0.03 if last else 0.004)
	box(c0, top, -THICK - 0.02, c1 - c0, COPE, THICK + 0.04, "ladrillo")
	home()
	_prism([_on(xa, 0.02), _on(xb, 0.02), _on(xb, -THICK - 0.02), _on(xa, -THICK - 0.02)], lo - 0.4, top + COPE)
	tops.append([_on((xa + xb) / 2.0, 0.0), top + COPE - maxf(_gs(xa), _gs(xb)), top + COPE - minf(_gs(xa), _gs(xb))])
	yard.append(_on((xa + xb) / 2.0, 0.0))
	bays += 1

## a pilaster of brick at x along the leg, proud of both faces, from lo to top
func _pilaster(x: float, lo: float, top: float, half: float) -> void:
	face(_on(x - half, 0.0), _on(x + half, 0.0))
	box(0.0, lo, -THICK - PIL_OUT, half * 2.0, top - lo, THICK + PIL_OUT * 2.0, "ladrillo")
	home()
	yard.append(_on(x, 0.0))
	pilasters += 1

## the pier at the corner: round both legs' ends, as high as the higher of them
func _esquina() -> void:
	_leg(P8, KC)
	var d1 := _fd
	var o1 := _fo
	var ln1 := P8.distance_to(KC)
	var top1 := (_gs(ln1 - 2.0) + _gs(ln1)) / 2.0 + TOP
	var lo := _gs(ln1) - 0.62
	_leg(KC, T4)
	var d2 := _fd
	var o2 := _fo
	var top2 := maxf(_gs(0.0), _gs(KC.distance_to(T4) / BAYS_ARR)) - 0.08 + WHITE_TOP
	lo = minf(lo, _gs(0.0) - 0.62)
	var top := maxf(top1, top2) + COPE + PIL_UP
	var pts := PackedVector2Array([KC + (o1 + o2) * PIL_OUT / (1.0 + o1.dot(o2)),
		KC - d1 * CORNER_LEG + o1 * PIL_OUT, KC - d1 * CORNER_LEG - o1 * (THICK + PIL_OUT),
		KC + d2 * CORNER_LEG - o2 * (THICK + PIL_OUT), KC + d2 * CORNER_LEG + o2 * PIL_OUT])
	var hull := Geometry2D.convex_hull(pts)
	var n := hull.size() - 1                 # (convex_hull closes the ring: its last is its first)
	var mid := Vector2.ZERO
	for i in range(n):
		mid += hull[i] / n
	home()
	for i in range(n):
		var p: Vector2 = hull[i]
		var q: Vector2 = hull[i + 1]
		var e := (q - p).normalized()
		var nn := Vector2(-e.y, e.x)
		if nn.dot((p + q) / 2.0 - mid) < 0.0:
			nn = -nn
		quad(Vector3(p.x, lo, p.y), Vector3(q.x, lo, q.y), Vector3(q.x, top, q.y), Vector3(p.x, top, p.y), "ladrillo", Vector3(nn.x, 0, nn.y))
	for i in range(1, n - 1):
		tri(Vector3(hull[0].x, top, hull[0].y), Vector3(hull[i].x, top, hull[i].y), Vector3(hull[i + 1].x, top, hull[i + 1].y), "ladrillo", Vector3.UP)
	var pier: Array = []
	for i in range(n):
		pier.append(hull[i])
	_prism(pier, lo - 0.4, top)
	MapData.keep_walk_clear(PackedVector2Array(pier))
	yard.append(KC)
	corners += 1
	pieces += 1
	# the pavement round the corner: a fan from the corner out to the kerb
	var steps := 6
	var outs: Array = []
	for i in range(steps + 1):
		var dir := o1.slerp(o2, float(i) / steps).normalized()
		var dd := MapData.road_edge_dist(KC + dir * 0.3) + 0.3
		outs.append([dir, dd])
	for i in range(steps):
		var da: float = outs[i][1]
		var db: float = outs[i + 1][1]
		if da > 11.0 or db > 11.0 or da < 0.5 or db < 0.5:
			continue
		var ua: Vector2 = outs[i][0]
		var ub: Vector2 = outs[i + 1][0]
		var ka := KC + ua * (da - 0.2)
		var kb := KC + ub * (db - 0.2)
		tri(Vector3(KC.x, _g(KC) + 0.03, KC.y), Vector3(ka.x, _g(ka) + 0.03, ka.y), Vector3(kb.x, _g(kb) + 0.03, kb.y), "acera", Vector3.UP)
		paved += absf((ka - KC).cross(kb - KC)) / 2.0
		_pave(ka, kb, KC + ub * (db + 0.02), KC + ua * (da + 0.02), 0.05, BORDILLO)

# ---------------- the pavement ----------------
## a piece of pavement on the ground, its four corners on the map, `lift` over the ground
func _pave(a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, key) -> void:
	quad(Vector3(a.x, _g(a) + lift, a.y), Vector3(b.x, _g(b) + lift, b.y), Vector3(c.x, _g(c) + lift, c.y), Vector3(d.x, _g(d) + lift, d.y), key, Vector3.UP)
	if key is String and key == "acera":
		paved += absf((b - a).cross(d - a)) / 2.0 + absf((c - b).cross(d - b)) / 2.0

## the pavement along the leg being built, from the wall to the kerb, as casas.gd lays it: 3 cm over the ground, the
## kerb 5 cm, 22 cm wide; from bx0 to bx1 (where there is room) the parking bays: the pavement BAY_PAVE wide, its kerb,
## then asphalt 1 cm over the ground out over the street's edge, painted lines across it every BAY_W, a kerb across each end;
## `runs`: [from, to] along the leg (_runs: not where a zebra crossing lands)
func _acera(x0: float, x1: float, runs: Array = []) -> void:
	home()
	var n := maxi(1, int(ceil((x1 - x0) / 2.0)))
	var xs: Array = []
	for i in range(n + 1):
		xs.append(lerpf(x0, x1, float(i) / n))
	for r: Array in runs:
		for b: float in r:
			if b > x0 + 0.3 and b < x1 - 0.3 and not xs.has(b):
				xs.append(b)
	xs.sort()
	var deep: Array = []
	var room := BAY_PAVE + KERB_W + 2.0                   # (no bays where the street leaves less than 2 m for them)
	for x: float in xs:
		var dd := MapData.road_edge_dist(_on(x, 0.3)) + 0.3
		deep.append(dd if dd > 0.5 and dd < 11.0 else 0.0)
		var left := BAY_PAVE + KERB_W if _in_runs(runs, x, x) and dd > room else dd
		if dd < 11.0 and left < pave_min:
			pave_min = left
			pave_min_at = _on(x, 0.0)
	var spans := {}                                     # per run: [its first and last x with bays]
	for i in range(xs.size() - 1):
		if float(deep[i]) <= 0.0 or float(deep[i + 1]) <= 0.0:
			continue
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		var da: float = deep[i]
		var db: float = deep[i + 1]
		var run := _run_of(runs, xa, xb)
		if run >= 0 and da > room and db > room:
			var k0 := BAY_PAVE
			var k1 := BAY_PAVE + KERB_W
			_pave(_on(xa, 0.0), _on(xb, 0.0), _on(xb, k0), _on(xa, k0), 0.03, "acera")
			_pave(_on(xa, k0), _on(xb, k0), _on(xb, k1), _on(xa, k1), 0.05, BORDILLO)
			for h in range(2):                              # (in two strips out, to follow the ground; on 30 cm over the street's edge, 1 cm over its asphalt: no seam)
				var za := lerpf(k1, da + 0.3, h / 2.0)
				var zb := lerpf(k1, db + 0.3, h / 2.0)
				var za2 := lerpf(k1, da + 0.3, (h + 1) / 2.0)
				var zb2 := lerpf(k1, db + 0.3, (h + 1) / 2.0)
				_pave(_on(xa, za), _on(xb, zb), _on(xb, zb2), _on(xa, za2), 0.01, "asfalto")
				bay_area += absf((xb - xa) * ((za2 - za + zb2 - zb) / 2.0))
			var sp: Array = spans.get(run, [99.0, -99.0])
			spans[run] = [minf(sp[0], xa), maxf(sp[1], xb)]
		else:
			_pave(_on(xa, 0.0), _on(xb, 0.0), _on(xb, db - 0.2), _on(xa, da - 0.2), 0.03, "acera")
			_pave(_on(xa, da - 0.2), _on(xb, db - 0.2), _on(xb, db + 0.02), _on(xa, da + 0.02), 0.05, BORDILLO)
	for run in spans:
		_plazas(float(spans[run][0]), float(spans[run][1]))

## where along [a, b] of the Arroyuelo there are bays: all of it but the landings of the zebra crossings world.gd paints
## at every junction (its _zebras: 4.6 m from the junction, 2.6 m wide, across the whole street), which stay pavement
func _runs(a: float, b: float, ln: float) -> Array:
	zebra_spans.clear()
	for s in MapData.segs:
		var h: String = s.road["h"]
		if s.road["k"] != 0 or h.begins_with("motorway") or h == "service":
			continue
		var d: Vector2 = s.b - s.a
		var length := d.length()
		var hw := MapData.fitted_hw(s)
		if length < 14.0 or hw < 2.4:
			continue
		var u := d / length
		var nn := Vector2(-u.y, u.x)
		for end: Array in [[s.na, s.a, 1.0], [s.nb, s.b, -1.0]]:
			if MapData.degree(end[0]) < 3:
				continue
			var c: Vector2 = (end[1] as Vector2) + u * float(end[2]) * 4.6
			var t := (c - _fa).dot(_fd)
			var out := (c - _fa).dot(_fo)
			if out > 0.0 and out < 15.0 and t > -3.0 and t < ln + 3.0:
				var half := 1.3 * absf(u.dot(_fd)) + hw * absf(nn.dot(_fd)) + ZEBRA_CLEAR
				zebra_spans.append([t - half, t + half])
	var runs: Array = [[a, b]]
	for z: Array in zebra_spans:
		var kept: Array = []
		for r: Array in runs:
			if float(z[1]) <= float(r[0]) or float(z[0]) >= float(r[1]):
				kept.append(r)
				continue
			if float(z[0]) - float(r[0]) >= BAY_W + 2.0 * KERB_W + 0.1:
				kept.append([float(r[0]), float(z[0])])
			if float(r[1]) - float(z[1]) >= BAY_W + 2.0 * KERB_W + 0.1:
				kept.append([float(z[1]), float(r[1])])
		runs = kept
	return runs

static func _in_runs(runs: Array, xa: float, xb: float) -> bool:
	return _run_of(runs, xa, xb) >= 0

static func _run_of(runs: Array, xa: float, xb: float) -> int:
	for i in range(runs.size()):
		if xa >= float(runs[i][0]) - 0.01 and xb <= float(runs[i][1]) + 0.01:
			return i
	return -1

## the kerbs across both ends of a run of bays and its painted lines
func _plazas(b_lo: float, b_hi: float) -> void:
	# a kerb across each end of the bays, from the pavement's kerb out to the street
	for e: Array in [[b_lo, b_lo + KERB_W], [b_hi - KERB_W, b_hi]]:
		var ea: float = e[0]
		var eb: float = e[1]
		var de := MapData.road_edge_dist(_on((ea + eb) / 2.0, 0.3)) + 0.3
		_pave(_on(ea, BAY_PAVE + KERB_W + 0.004), _on(eb, BAY_PAVE + KERB_W + 0.004), _on(eb, de + 0.02), _on(ea, de + 0.02), 0.05, BORDILLO)
	# the painted lines between the bays (and at both ends), 10 cm wide, 1.5 cm over the asphalt
	var lx := b_lo + KERB_W + 0.05
	while lx <= b_hi - KERB_W - 0.05 + 0.01:
		var de := MapData.road_edge_dist(_on(lx, 0.3)) + 0.3
		var z0 := BAY_PAVE + KERB_W + 0.1
		var z1 := minf(de - 0.1, BAY_PAVE + KERB_W + BAY_LONG)
		var steps := maxi(1, int(ceil((z1 - z0) / 1.0)))
		for k in range(steps):
			var za := lerpf(z0, z1, float(k) / steps)
			var zb := lerpf(z0, z1, float(k + 1) / steps)
			_pave(_on(lx - 0.05, za), _on(lx + 0.05, za), _on(lx + 0.05, zb), _on(lx - 0.05, zb), 0.025, PINTURA)
		bay_lines += 1
		if lx + BAY_W <= b_hi - KERB_W - 0.04:
			bay_spots.append(_on(lx + BAY_W / 2.0, (z0 + z1) / 2.0))
		lx += BAY_W

## a small clipped tree at p on the map, in its pit on the pavement: a thin trunk, a round head
func _arbolito(p: Vector2) -> void:
	home()
	var g := _g(p)
	var gp := g + 0.03
	# the pit: a kerb round it, earth in it (a little over the pavement: the pavement runs on under it)
	for side: Array in [[-0.55, -0.55, 1.1, 0.08], [-0.55, 0.47, 1.1, 0.08], [-0.55, -0.465, 0.08, 0.93], [0.47, -0.465, 0.08, 0.93]]:
		box(p.x + float(side[0]), gp - 0.05, p.y + float(side[1]), float(side[2]), 0.11, float(side[3]), BORDILLO)
	box(p.x - 0.46, gp - 0.03, p.y - 0.46, 0.92, 0.055, 0.92, TIERRA)
	var o := Vector3(p.x, gp + 0.02, p.y)
	drum(o, 0.065, 0.045, 1.75, TRONCO, 8)
	ball(o + Vector3(0, 2.15, 0), 0.72, "copa", 0.92, 12, 7)
	ball(o + Vector3(0.12, 2.42, -0.08), 0.5, "copa", 0.9, 10, 6)
	home()
	_prism([p + Vector2(-0.12, -0.12), p + Vector2(0.12, -0.12), p + Vector2(0.12, 0.12), p + Vector2(-0.12, 0.12)], g - 0.3, g + 2.4)
	MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.56, -0.56), p + Vector2(0.56, -0.56), p + Vector2(0.56, 0.56), p + Vector2(-0.56, 0.56)]))
	yard.append(p)
	tree_spots.append(p)
	trees += 1

## the lamp on the Palo's pavement by the corner, and the pedestrian crossing's sign at the corner (to be knocked over)
func _farola() -> void:
	_leg(P8, KC)
	var ln := P8.distance_to(KC)
	var x := ln - LAMP_BACK
	var dd := MapData.road_edge_dist(_on(x, 0.3)) + 0.3
	if dd > 1.0 and dd < 11.0:
		lamp_at = _on(x, dd - 0.2 - SIGN_IN)
		FarolaS.make(W, lamp_at, FarolaS.KIND_LANTERN, _fo)
	var o1 := _fo
	_leg(KC, T4)
	var bis := (o1 + _fo).normalized()
	var db := MapData.road_edge_dist(KC + bis * 0.3) + 0.3
	if db > 1.0 and db < 11.0 and "extra_props" in W:
		sign_at = KC + bis * (db - 0.2 - SIGN_IN)
		W.extra_props.append(["paso", sign_at, atan2(bis.x, bis.y), 0])
