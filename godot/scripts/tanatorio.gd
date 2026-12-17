extends "res://scripts/parcela.gd"
## The Tanatorio on the Carretera Antigua, just south of the north roundabout (Catastro 4898006; the user, 6 Dec 2026:
## «Tanatorio y Gasolinera para Pretil»). By hand, as Street View 2023-2026 shows it (Pretil's notes,
## tanatorio_coop/) and the orthophoto:
##   - the body (Catastro part 1): one storey of peach render on a darker pink plinth, brown roller shutters, wooden
##     doors on the back street, a tiled roof all round it and a taller hall rising from its middle;
##   - the front wing (part 2) to the service lane: its glazed door, windows, a tiled lean-to with hipped ends, the
##     walled garden before it (low walls, railings, bushes, a cypress), a bench; the garage beside it;
##   - the two-storey building of the «Acceso a salones» (not in Catastro) between it and the co-op: brick over
##     peach, two shop windows under white awnings, a barred window, a barred door with its plaque, a hipped roof;
##   - the concrete forecourt and car park to the lane, the lane's asphalt, the car park's walls;
##   - its sign by the lane (the name only: no phones).
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own
## turned its own way (levantar() hangs them on the world).

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4898006VJ5649N"

# the body (part 1): its four corners, south-east, south-west (the co-op's), north-west, north-east
const P1 := [Vector2(587.4, -627.5), Vector2(569.4, -620.1), Vector2(562.0, -650.9), Vector2(573.5, -656.4)]
# the front wing (part 2): its front from south to north, its back on the body's east side
const T7 := Vector2(588.3, -635.1)
const T6 := Vector2(579.1, -654.1)
const T5 := Vector2(575.4, -652.4)
const T8 := Vector2(584.6, -633.4)
const G := Vector2(589.23, -633.16)          # the garage's front, against the office's side
# the office «Acceso a salones»: its back (north, south) and its front (north, south)
const OB0 := Vector2(587.26, -632.39)
const OB1 := Vector2(593.27, -617.02)
const OF0 := Vector2(597.51, -636.4)
const OF1 := Vector2(603.51, -621.03)
const O_DEEP := 11.0
# the road (Carretera Antigua) along the plot: a point, its way north, the side toward the plot
const R0 := Vector2(621.5, -619.1)
const RD := Vector2(-0.39982, -0.91659)
const RN := Vector2(-0.91659, 0.39982)
const RIB := 8.7                    # its pavement ribbon reaches this far from its middle...
const LANE := 13.2                  # ...the service lane's asphalt from there to here
const T_SOUTH := 8.96               # (along the road: the office's front south corner)
const T_OFFICE := 25.45             # (and its north corner)
const T_NORTH := 59.72              # (where the car park's north wall meets the lane)
const W1 := Vector2(560.5, -658.1)  # the car park's corner on the back street
const P3 := Vector2(585.52, -668.56)        # its north wall at the lane
const EAVE1 := 4.3                  # the body's eaves
const EAVE2 := 3.2                  # the wing's
const BACK2 := 4.25                 # (the wing's roof against the body)
const HALL := Vector2(574.5, -638.5)        # the taller hall's middle
const LIFT := 0.015
const KERB := 0.1

const PEACH := 0xe2ad8f
const SLAT := 0x5c3d2c              # the brown roller shutters
const WOOD := 0x7a4a2e
const IRON_DARK := 0x262626
const WHITE := 0xf2f1ec

var parts_built: Array = []         # (self-test)
var windows := 0
var doors := 0
var garden := 0.0
var walls_m := 0.0
var _parking_outline := PackedVector2Array(P1)

## The hand-built body replaces the cadastral footprint, so its back wall
## is missing from MapData.room_at along the bend behind the funeral home.
func parking_clear(point: Vector2, margin: float) -> bool:
	if Geometry2D.is_point_in_polygon(point, _parking_outline):
		return false
	for i in P1.size():
		var closest := Geometry2D.get_closest_point_to_segment(point, P1[i - 1], P1[i])
		if point.distance_squared_to(closest) < margin * margin:
			return false
	return true

## builds the Tanatorio's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("tanatorio.gd: the map still has Catastro's box on the Tanatorio (rebake with TANATORIO_RC)")
		return []
	var out: Array = []
	for k: String in ["cuerpo", "oficina", "explanada"]:
		var s = load("res://scripts/tanatorio.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the body (a roof of the old bake there)
static func _generic_here() -> bool:
	var probe := Vector2(572.0, -640.0)
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the peach render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.98, 0.74, 0.6)), 0.1)
		"zocalo":           # the plinth of pink granite chippings
			m = Tex.mat("granite_tile_04", Color(0.86, 0.6, 0.56))
		"ladrillo":         # the smooth orange brick of the office's upper floor
			m = Tex.mat("brick_wall_003@1.15", Color(1.12, 0.9, 0.82))
		"piedra":
			m = Tex.mat("stone_wall", Color(0.9, 0.86, 0.8))
		"alero":            # the eaves' underside and board
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.86, 0.78)), 0.1)
		"azotea":           # the flat roof inside the tiles (seen from above)
			m = Tex.mat("granular_concrete", Color(0.5, 0.38, 0.32))
		"cipres":
			m = _glow(Tex.mat("granular_concrete", Color(0.16, 0.3, 0.14)), 0.03)
		"ladrillo_tapia":   # the car park's north wall
			m = Tex.mat("brick_wall_003", Color(1.0, 0.86, 0.76))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "Tanatorio_" + k
	match k:
		"cuerpo":
			var along := (T6 - T7).normalized()
			_frame(T7, along, _mean_ground([T7, T6, P1[0], P1[1], P1[2], P1[3]]))
			W.add_child(self)
			_cuerpo()
			_ala()
			_cochera()
			_jardin()
		"oficina":
			_frame(OF1, (OF0 - OF1).normalized(), _mean_ground([OF0, OF1, OB0, OB1]))
			W.add_child(self)
			_oficina()
		"explanada":
			_frame(T7, Vector2(1, 0), MapData.height(T7))
			W.add_child(self)
			_explanada()
			_tapias()
			_letrero()
	home()
	_commit()
	parts_built.append(k)
	fits = true

func _road(t: float, off: float) -> Vector2:
	return R0 + RD * t + RN * off

# ---------------- the body ----------------
func _cuerpo() -> void:
	var p1 := _frame_pts(P1)                 # SE, SW, NW, NE
	var g := _low(p1)
	var nw: Vector2 = p1[2]
	var sw: Vector2 = p1[1]
	var ne: Vector2 = p1[3]
	var se: Vector2 = p1[0]
	# the back street's side (west), from its north end
	var holes: Array = []
	var shut: Array = []
	for w: Array in [[2.0, 1.0], [3.8, 1.0], [9.2, 1.5], [13.6, 1.0], [15.4, 1.0], [22.0, 1.5], [26.6, 1.0], [28.4, 1.0]]:
		var r := Rect2(float(w[0]), 1.3, float(w[1]), 1.1)
		holes.append(r)
		shut.append(r)
	var dr: Array = [Rect2(6.4, 0.0, 1.0, 2.2), Rect2(19.0, 0.0, 1.0, 2.2)]
	var low := Rect2(0.6, 0.15, 1.1, 0.42)           # a basement window behind a grille, by the corner
	holes.append_array(dr)
	holes.append(low)
	var ln := _wall(nw, sw, g, EAVE1, holes, "revoco", "zocalo", 0.9)
	walls_m += ln
	for r: Rect2 in shut:
		_window_shut(r, 0.7, SLAT)
		windows += 1
	for r: Rect2 in dr:
		_door_leaf(r, WOOD)
		doors += 1
	box(low.position.x + 0.02, low.position.y + 0.02, -DEEP + 0.04, low.size.x - 0.04, low.size.y - 0.04, 0.02, 0x1c1c1c)
	grille(low, 0.06)
	box(4.95, 2.75, 0.0, 0.8, 0.55, 0.28, 0xe9e9e4)                  # an air unit
	box(10.8, 2.2, 0.0, 0.22, 0.3, 0.012, 0xf4f4f0)                  # a little notice by the door
	# the north end (to the car park), from its east corner
	var nh: Array = [Rect2(1.6, 1.3, 1.0, 1.1), Rect2(4.4, 1.3, 1.0, 1.1), Rect2(8.5, 1.3, 1.2, 1.1)]
	ln = _wall(ne, nw, g, EAVE1, nh, "revoco", "zocalo", 0.9)
	walls_m += ln
	for r: Rect2 in nh:
		_window_shut(r, 0.7, SLAT)
		windows += 1
	box(6.3, 2.9, 0.0, 0.8, 0.55, 0.28, 0xe9e9e4)
	# the east side, behind the wing (plain: where it shows is the notch at the north end and over the wing's roof)
	walls_m += _wall(se, ne, g, EAVE1, [], "revoco")
	home()
	# the roof all round, tight on the co-op's party wall and over the wing; its flat top; the taller hall on it
	var top := _band_roof(p1, EAVE1, 3.2, 1.25, 0.45, [0, 3], "azotea", "alero")
	var hc := _to_frame(HALL)
	var hall_pts: Array = [hc + Vector2(-3.5, -3.0), hc + Vector2(3.5, -3.0), hc + Vector2(3.5, 3.0), hc + Vector2(-3.5, 3.0)]
	var y0 := EAVE1 + 0.9
	_wall(hall_pts[0], hall_pts[3], y0, 6.9, [], "revoco")
	_wall(hall_pts[3], hall_pts[2], y0, 6.9, [], "revoco")
	_wall(hall_pts[2], hall_pts[1], y0, 6.9, [], "revoco")
	_wall(hall_pts[1], hall_pts[0], y0, 6.9, [], "revoco")
	home()
	_band_roof(hall_pts, 6.9, 0.9, 0.3, 0.3, [], "azotea", "alero")
	box(hc.x - 5.6, EAVE1 + 1.25, hc.y - 1.0, 1.1, 0.6, 0.8, 0xe2e2dd)   # air units on the flat top
	box(hc.x - 5.6, EAVE1 + 1.25, hc.y + 0.6, 1.1, 0.6, 0.8, 0xe2e2dd)
	_prism(p1, g, EAVE1 + 1.25)
	_prism(hall_pts, EAVE1, 6.9)
	for q: Vector2 in P1:
		feet.append(q)
	if top.is_empty():
		push_warning("tanatorio.gd: the body's roof has no top")

# ---------------- the front wing ----------------
func _ala() -> void:
	var ln := T7.distance_to(T6)                 # (the frame's x runs along it, from T7; z out of its front)
	var depth := -_to_frame(T5).y                # (its back, on the body's east side)
	var g := _low([Vector2(0, 0), Vector2(ln, 0), Vector2(0, -depth), Vector2(ln, -depth)])
	# the front, from its south end
	var win: Array = [Rect2(1.6, 0.9, 1.4, 1.4), Rect2(4.3, 0.9, 1.2, 1.4), Rect2(11.2, 0.9, 1.4, 1.4), Rect2(14.2, 0.9, 1.2, 1.4), Rect2(17.2, 0.9, 1.4, 1.4)]
	var door := Rect2(7.6, 0.0, 2.0, 2.45)
	var holes: Array = win.duplicate()
	holes.append(door)
	walls_m += _wall(Vector2(0, 0), Vector2(ln, 0), g, EAVE2, holes, "revoco", "zocalo", 0.6)
	for r: Rect2 in win:
		window(r, 0xe8e6e0, 0x22303a, 1)
		box(r.position.x - 0.04, r.position.y - 0.046, -0.02, r.size.x + 0.08, 0.05, 0.1, 0xd8d2c6)
		windows += 1
	# the glazed double door, a transom over it, a little canopy of tiles over the way in
	for s: float in [0.0, 1.0]:
		var lx := door.position.x + s * door.size.x / 2.0
		box(lx + 0.03, 0.0, -DEEP + 0.03, door.size.x / 2.0 - 0.06, 2.05, 0.05, 0xd9d6cf)
		box(lx + 0.12, 0.12, -DEEP + 0.083, door.size.x / 2.0 - 0.24, 1.8, 0.01, "vidrio")
	box(door.position.x + 0.03, 2.1, -DEEP + 0.03, door.size.x - 0.06, 0.32, 0.05, "vidrio")
	box(door.position.x - 0.35, 2.62, 0.0, door.size.x + 0.7, 0.1, 0.8, "alero")
	roof([Vector3(door.position.x - 0.45, 2.72, 0.9), Vector3(door.end.x + 0.45, 2.72, 0.9), Vector3(door.end.x + 0.45, 2.98, 0.012), Vector3(door.position.x - 0.45, 2.98, 0.012)])
	doors += 1
	# the north end
	var nh: Array = [Rect2(1.4, 0.9, 1.2, 1.4)]
	walls_m += _wall(Vector2(ln, 0), Vector2(ln, -depth), g, EAVE2, nh, "revoco", "zocalo", 0.6)
	_window_shut(nh[0], 0.4, SLAT)
	windows += 1
	home()
	# the lean-to roof, its ends hipped: from the front's eaves up to the body's wall
	var out := 0.45
	var run := depth + out
	var a := Vector3(-out, EAVE2, out)
	var b := Vector3(ln + out, EAVE2, out)
	var bk0 := Vector3(-out + run, BACK2, -depth + 0.03)
	var bk1 := Vector3(ln + out - run, BACK2, -depth + 0.03)
	roof([a, b, bk1, bk0])
	roof([Vector3(-out, EAVE2, -depth + 0.03), a, bk0])
	roof([b, Vector3(ln + out, EAVE2, -depth + 0.03), bk1])
	ridge(a, bk0)
	ridge(b, bk1)
	for q: Array in [[Vector3(0, EAVE2 - 0.012, 0), Vector3(ln, EAVE2 - 0.012, 0), Vector3(ln + out, EAVE2 - 0.012, out), Vector3(-out, EAVE2 - 0.012, out)]]:
		quad(q[0], q[1], q[2], q[3], "alero", Vector3.DOWN)
	quad(Vector3(ln, EAVE2 - 0.012, 0), Vector3(ln, EAVE2 - 0.012, -depth), Vector3(ln + out, EAVE2 - 0.012, -depth), Vector3(ln + out, EAVE2 - 0.012, out), "alero", Vector3.DOWN)
	quad(Vector3(-out, EAVE2 - 0.14, out + 0.012), Vector3(ln + out, EAVE2 - 0.14, out + 0.012), Vector3(ln + out, EAVE2 + 0.03, out + 0.012), Vector3(-out, EAVE2 + 0.03, out + 0.012), "alero", Vector3.BACK)
	_prism([Vector2(0, 0), Vector2(ln, 0), Vector2(ln, -depth), Vector2(0, -depth)], g, EAVE2)
	feet.append(T7)
	feet.append(T6)

# ---------------- the garage beside it ----------------
func _cochera() -> void:
	var q := _frame_pts([T8, T7, G, OB0])
	var g := _low(q)
	var top := EAVE2 - 0.15
	# its front, the garage door: a sectional door of brown panels
	var ln := _wall(q[2], q[1], g, top, [Rect2(0.12, 0.0, 1.92, 2.2)], "revoco", "zocalo", 0.6)
	box(0.14, 0.0, -DEEP + 0.03, 1.88, 2.18, 0.05, 0x4c3a2e)
	for i in range(1, 5):
		box(0.14, i * 0.44, -DEEP + 0.083, 1.88, 0.02, 0.01, 0x3a2c22)
	box(-0.004, top - 0.1, -0.01, ln + 0.008, 0.12, 0.1, "alero")     # its coping
	doors += 1
	# its side to the little yard inside
	_wall(q[0], q[3], g, top, [], "revoco")
	home()
	var roof_pts := PackedVector2Array()
	for p: Vector2 in q:
		roof_pts.append(p)
	if Geometry2D.is_polygon_clockwise(roof_pts):
		roof_pts.reverse()
	flat(roof_pts, top - 0.02, "azotea")
	_prism(q, g, top)

# ---------------- the walled garden before the wing ----------------
func _jardin() -> void:
	var g := _low([Vector2(0, 0), Vector2(21.1, 0), Vector2(0, 4.4), Vector2(21.1, 4.4)])
	var wall_h := 0.55
	for pl: Array in [[0.35, 7.3], [9.9, 20.75]]:
		var x0: float = pl[0]
		var x1: float = pl[1]
		box(x0, g, 4.1, x1 - x0, wall_h - g, 0.2, 0xe6d6b8)                 # the outer wall
		box(x0, g, 0.06, 0.2, wall_h - g, 4.04, 0xe6d6b8)                   # its ends
		box(x1 - 0.2, g, 0.06, 0.2, wall_h - g, 4.04, 0xe6d6b8)
		box(x0 - 0.02, wall_h, 4.08, x1 - x0 + 0.04, 0.05, 0.24, 0xcfc6b4)  # its coping
		quad(Vector3(x0 + 0.2, wall_h - 0.1, 0.06), Vector3(x1 - 0.2, wall_h - 0.1, 0.06), Vector3(x1 - 0.2, wall_h - 0.1, 4.1), Vector3(x0 + 0.2, wall_h - 0.1, 4.1), "tierra", Vector3.UP)
		garden += (x1 - x0 - 0.4) * 4.04
		# its railing: posts, a top rail, bars
		var x := x0 + 0.1
		while x < x1 - 0.05:
			box(x - 0.012, wall_h + 0.05, 4.19, 0.024, 0.88, 0.024, IRON_DARK)
			x += 0.15
		box(x0, wall_h + 0.92, 4.17, x1 - x0, 0.05, 0.06, IRON_DARK)
		box(x0, wall_h + 0.12, 4.18, x1 - x0, 0.03, 0.04, IRON_DARK)
		solid(Vector3((x0 + x1) / 2.0, (g + wall_h + 0.97) / 2.0, 4.2), Vector3(x1 - x0, wall_h + 0.97 - g, 0.2))
		solid(Vector3((x0 + x1) / 2.0, (g + wall_h) / 2.0, 2.1), Vector3(x1 - x0, wall_h - g, 4.0))
		# bushes, round and trimmed
		var bx := x0 + 1.0
		var i := 0
		while bx < x1 - 0.6:
			ball(Vector3(bx, wall_h + 0.1, 1.2 + (i % 2) * 1.6), 0.45 + (i % 3) * 0.08, "arbusto", 0.8, 8, 5)
			bx += 1.5
			i += 1
	# the cypress at the south end, tall and narrow
	drum(Vector3(2.2, wall_h + 0.25, 2.3), 0.62, 0.05, 7.23, "cipres", 10)          # (over its trunk)
	drum(Vector3(2.2, wall_h - 0.12, 2.3), 0.12, 0.1, 0.6, 0x5a4632, 6)
	solid(Vector3(2.2, 3.5, 2.3), Vector3(0.9, 7.0, 0.9))
	# the way in between them, paved, a step at the door
	var gp := maxf(maxf(ground(7.3, 0.0), ground(9.9, 0.0)), maxf(ground(7.3, 4.3), ground(9.9, 4.3))) + 0.035
	quad(Vector3(7.3, gp, 0.0), Vector3(9.9, gp, 0.0), Vector3(9.9, gp, 4.3), Vector3(7.3, gp, 4.3), "acera", Vector3.UP)
	box(7.45, gp, 0.0, 2.3, 0.12, 0.45, 0xcfc6b4)
	# a bench by the north planter, white concrete
	box(15.6, g, 4.55, 0.25, 0.45 - g, 0.4, 0xe0ddd4)
	box(17.35, g, 4.55, 0.25, 0.45 - g, 0.4, 0xe0ddd4)
	box(15.5, 0.45, 4.5, 2.2, 0.08, 0.5, 0xeae7df)
	solid(Vector3(16.6, 0.25, 4.75), Vector3(2.2, 0.55, 0.5))
	feet.append(spot(16.6, 4.75))
	feet.append(spot(2.2, 2.3))

# ---------------- the office «Acceso a salones» ----------------
func _oficina() -> void:
	var ln := OF1.distance_to(OF0)
	var d := O_DEEP
	var g := _low([Vector2(0, 0), Vector2(ln, 0), Vector2(0, -d), Vector2(ln, -d)])
	var mid := 3.3                       # where the brick begins
	var top := 6.35
	# the front: two shop windows, the barred window, the barred door; three windows above
	var shops: Array = [Rect2(0.9, 0.35, 2.7, 2.25), Rect2(4.6, 0.35, 2.7, 2.25)]
	var barred := Rect2(9.4, 1.0, 1.0, 1.2)
	var door := Rect2(11.6, 0.0, 1.2, 2.3)
	var low_holes: Array = shops.duplicate()
	low_holes.append(barred)
	low_holes.append(door)
	_wall(Vector2(0, 0), Vector2(ln, 0), g, mid, low_holes, "revoco", "piedra", 0.35)
	var ups: Array = [Rect2(1.2, 4.1, 1.4, 1.3), Rect2(5.0, 4.1, 2.6, 1.3), Rect2(10.6, 4.1, 2.5, 1.3)]
	masonry(0.0, ln, mid, top, ups, [], "ladrillo", "ladrillo")
	for r: Rect2 in shops:
		box(r.position.x + 0.02, r.position.y + 0.02, -DEEP + 0.01, r.size.x - 0.04, r.size.y - 0.04, 0.03, "vidrio")
		box(r.position.x, r.position.y, -DEEP + 0.04, 0.06, r.size.y, 0.06, 0xb7bbbd)
		box(r.end.x - 0.06, r.position.y, -DEEP + 0.04, 0.06, r.size.y, 0.06, 0xb7bbbd)
		box(r.position.x, r.end.y - 0.06, -DEEP + 0.04, r.size.x, 0.06, 0.06, 0xb7bbbd)
		box(r.position.x, r.position.y, -DEEP + 0.04, r.size.x, 0.06, 0.06, 0xb7bbbd)
		box(r.position.x - 0.12, r.end.y + 0.08, 0.0, r.size.x + 0.24, 0.16, 0.42, WHITE)       # its white awning
		windows += 1
	_window_shut(barred, 0.0, SLAT, 0xf1efe9)
	grille(barred, 0.12)
	windows += 1
	_door_leaf(door, 0x1e1e1e, true)
	grille(Rect2(door.position.x + 0.1, door.position.y + 0.15, door.size.x - 0.2, door.size.y - 0.3), 0.02)
	doors += 1
	# the plaque by the door: «Acceso a salones», white on a dark board (a centimetre and a half proud)
	box(10.72, 1.42, 0.0, 0.66, 0.4, 0.02, 0x1b1b1b)
	var pl := _sign("Acceso\na salones", Vector3(11.05, 1.62, 0.035), 26, 0xefefef, 0.0038, false, _letra())
	pl.line_spacing = -6
	for r: Rect2 in ups:
		_window_shut(r, 0.55, 0xf0efe8)
		windows += 1
	box(-0.03, top - 0.12, -0.03, ln + 0.06, 0.14, 0.08, 0xe9e2d6)                # a white band under the eaves
	# its south-east side (to the co-op's yard): peach below, brick above, a window up
	_wall(Vector2(0, -d + 0.025), Vector2(0, 0), g, mid, [], "revoco", "piedra", 0.35)
	masonry(0.0, d - 0.025, mid, top, [Rect2(4.5, 4.1, 1.2, 1.2)], [], "ladrillo", "ladrillo")
	_window_shut(Rect2(4.5, 4.1, 1.2, 1.2), 0.5, 0xf0efe8)
	windows += 1
	# its north-west side (over the garage and the garden: plain peach) and its back (against the co-op)
	_wall(Vector2(ln, 0), Vector2(ln, -d + 0.025), g, top, [], "revoco", "zocalo", 0.6)
	_wall(Vector2(ln, -d + 0.025), Vector2(0, -d + 0.025), g, top, [], "revoco")
	home()
	_hip_x(0.0, ln, -d + 0.025, 0.0, top, 2.2, [0.4, 0.0, 0.4, 0.4])
	_prism([Vector2(0, 0), Vector2(ln, 0), Vector2(ln, -d), Vector2(0, -d)], g, top)
	walls_m += ln
	feet.append(OF0)
	feet.append(OF1)

## a four-sided roof with its ridge along x: eaves `outs` beyond the walls (front +z, back -z, left -x, right +x)
func _hip_x(x0: float, x1: float, z0: float, z1: float, y: float, rise: float, outs: Array) -> void:
	var of: float = outs[0]
	var ob: float = outs[1]
	var ol: float = outs[2]
	var orr: float = outs[3]
	var a := Vector3(x0 - ol, y, z1 + of)
	var b := Vector3(x1 + orr, y, z1 + of)
	var c := Vector3(x1 + orr, y, z0 - ob)
	var dd := Vector3(x0 - ol, y, z0 - ob)
	var half := (z1 + of - (z0 - ob)) / 2.0
	var mz := (z1 + of + z0 - ob) / 2.0
	var t0 := Vector3(x0 - ol + half, y + rise, mz)
	var t1 := Vector3(x1 + orr - half, y + rise, mz)
	roof([a, b, t1, t0])
	roof([c, dd, t0, t1])
	roof([dd, a, t0])
	roof([b, c, t1])
	for q: Array in [[a, t0], [b, t1], [c, t1], [dd, t0], [t0, t1]]:
		ridge(q[0], q[1])
	var yb := y - 0.012
	quad(Vector3(x0, yb, z1), Vector3(x1, yb, z1), Vector3(b.x, yb, b.z), Vector3(a.x, yb, a.z), "alero", Vector3.DOWN)
	quad(Vector3(x0, yb, z0), Vector3(x0, yb, z1), Vector3(a.x, yb, a.z), Vector3(dd.x, yb, dd.z), "alero", Vector3.DOWN)
	quad(Vector3(x1, yb, z1), Vector3(x1, yb, z0), Vector3(c.x, yb, c.z), Vector3(b.x, yb, b.z), "alero", Vector3.DOWN)

# ---------------- the forecourt, the lane ----------------
func _explanada() -> void:
	var cutters: Array = _caps(Vector2(585.0, -640.0), 90.0)
	var fore := ccw([P1[2], W1, P3, _road(T_SOUTH, LANE), OF1, OF0, G, T7, T6, T5, P1[3]])
	for p: PackedVector2Array in _minus([fore], cutters):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)
	var lane := ccw([_road(T_SOUTH, RIB), _road(T_NORTH, RIB), _road(T_NORTH, LANE), _road(T_SOUTH, LANE)])
	for p: PackedVector2Array in _minus([lane], cutters):
		paved += _lay_map(p, LIFT, "asfalto")
	# the lane's kerb before the office (the car park's mouth beyond it is flush)
	_kerb(T_SOUTH, T_OFFICE + 4.0)

## a kerb along the lane's edge between t0 and t1 along the road: its top and its face to the lane
func _kerb(t0: float, t1: float) -> void:
	var k := ccw([_road(t0, LANE), _road(t1, LANE), _road(t1, LANE + 0.25), _road(t0, LANE + 0.25)])
	_lay_map(k, KERB, "bordillo")
	var n := maxi(1, int(ceil((t1 - t0) / 1.5)))
	for i in range(n):
		var a := _road(t0 + (t1 - t0) * i / n, LANE)
		var b := _road(t0 + (t1 - t0) * (i + 1) / n, LANE)
		var nn := Vector3(-RN.x, 0.0, -RN.y)
		var fa := _on(a, LIFT)
		var fb := _on(b, LIFT)
		quad(fa, fb, fb + Vector3(0, KERB - LIFT, 0), fa + Vector3(0, KERB - LIFT, 0), "bordillo", nn)

## the car park's walls: peach on the back street (as the body's), brick with a coping to the north
func _tapias() -> void:
	_tapia(W1, P1[2], 2.0, "revoco", 0xcfc6b4, "zocalo")
	_tapia(P3 - (P3 - W1).normalized() * 0.4, W1 + (P3 - W1).normalized() * 0.13, 1.05, "ladrillo_tapia", 0xb9b3a7, null)

## a free-standing wall on the map from a to b (seen from outside a is its left end), `h` over the ground, 0.25 thick
## inward; stepped in runs as the ground falls
func _tapia(a: Vector2, b: Vector2, h: float, key, top_hex: int, foot) -> void:
	var ln := a.distance_to(b)
	var n := maxi(1, int(ceil(ln / 3.0)))
	var d := (b - a) / ln
	for i in range(n):
		var p0 := a + d * (ln * i / n)
		var p1 := a + d * (ln * (i + 1) / n)
		var f0 := _to_frame(p0)
		var f1 := _to_frame(p1)
		var lo := minf(MapData.height(p0), MapData.height(p1)) - level
		var hi := maxf(MapData.height(p0), MapData.height(p1)) - level + h + i * 0.004
		face(f0, f1, 0.0)
		var run := f0.distance_to(f1)
		box(0.0, lo - 0.3, -0.25, run, hi - lo + 0.3, 0.25, key)
		box(-0.004, hi, -0.27, run + 0.008, 0.05, 0.29, top_hex)
		if foot != null:
			plinth(0.0, run, lo + 0.8, lo + 0.8, foot, 0.03, lo - 0.3)
		solid(Vector3((f0.x + f1.x) / 2.0, (lo + hi) / 2.0, (f0.y + f1.y) / 2.0) + Vector3(0, 0, 0), Vector3(run, hi - lo, 0.25), -atan2(f1.y - f0.y, f1.x - f0.x))
		walls_m += run
	home()
	feet.append(a)
	feet.append(b)

## the sign by the garden's south corner, to the lane: a white board on two posts, the name, a red band (no phones)
func _letrero() -> void:
	var at := _wing_spot(0.25, 4.75)
	var f := _to_frame(at)
	var dir := (T6 - T7).normalized()
	var g := MapData.height(at) - level
	var keep := _xf
	face(f - Vector2(dir.x, dir.y) * 0.5, f + Vector2(dir.x, dir.y) * 0.5, g)
	for x: float in [0.04, 0.9]:
		box(x, -0.3, -0.035, 0.06, 3.4, 0.05, 0xe2e2df)
	box(-0.02, 1.9, -0.06, 1.04, 1.3, 0.08, WHITE)
	box(-0.02, 1.9, 0.024, 1.04, 0.22, 0.01, 0xc4262c)
	_sign("TANATORIO", Vector3(0.5, 2.62, 0.034), 40, 0x2a2a2a, 0.0042)
	_sign("TANATORIO", Vector3(0.5, 2.62, -0.074), 40, 0x2a2a2a, 0.0042, true)
	solid(Vector3(0.5, 1.6, 0.0), Vector3(1.04, 3.2, 0.1))
	_xf = keep
	home()
	feet.append(at)

## a spot of the wing's frame (x along its front from its south end, z out of it), on the map
func _wing_spot(x: float, z: float) -> Vector2:
	var along := (T6 - T7).normalized()
	var out := Vector2(-along.y, along.x)
	return T7 + along * x + out * z
