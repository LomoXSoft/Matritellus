extends "res://scripts/obra.gd"
## House 22 of the Calle del Teniente Infante, the corner with the Calle Cervantes (the narrow street running south):
## house tinf_c22 of the map (the user, 6 December 2026: «A mano. Llámalo tatuajes veneno»). A cream block of three
## floors from about 2010, its corner cut off on every floor:
##   - below: the tattoo shop «Tatuajes Veneno» in the cut corner: two glazed leaves under a transom, papered with
##     designs, its louvred wooden shutters folded open out of the jambs, and its board over it in one line (the real
##     shop's name and skull left out: the board and its emblem -- a green drop -- are the game's); its window on the
##     Teniente Infante with more designs behind the glass (no people in them); round the corner on the Cervantes its
##     other window, glass shelves of rings and studs behind words etched on the pane («tatuajes», «piercings»,
##     «dilataciones»); the house's own door deep in a porch behind a low iron gate with a round head, a curtain hung in
##     it; a foot of sandy stone blocks all along, the windows' sills on it;
##   - above: French doors behind brown roller blinds, each on a little balcony of dark brown bars over a panel of pale
##     grey sheet with leaves cut out; before the cut corner a balcony squared off to the corner the streets would make,
##     on each floor: the lower one on a thick ochre slab, the shop's canopy; a tall band of ochre under the first
##     floor, a narrow one under the second and another under the eaves;
##   - a roof of tiles hipped all round, overhanging the three street fronts; the curved tile-ends along their eaves;
##   - behind, the rest of the plot low and flat (not seen from any street: mine).
## The house's door is shut to walkers; the shop's is walked into by the green arrow before it (entradas.gd), its
## inside a set of its own (tinf_c22_dentro.gd), open by its hours (HOURS: mine). No house number, no plaques; the
## street's signs, the no-entry sign and the mirror by the gate are not this script's (detalles.gd, tinf_c20.gd).
##
## Sources: the user's photo of the corner (6 December 2026, guion/fotos/teniente_infante/tinf_c22_foto_usuario.jpg:
## the shop's window on the Cervantes, the door's shutters, the board, the balconies' colours, the stone foot);
## Street View, November 2024 («7 C. Cervantes» at the corner -- the squared balconies --, «20 C. Cervantes» along the
## front, «48 C. Cervantes» from the east). The columns along the front follow Texturas's generic line (measured from the
## Catastro's photo); heights and the rest from the photos' proportions.
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground. Each front has its own face():
## the Teniente Infante's from the corner westwards, the cut corner's from the Cervantes's side, the Cervantes's from
## the back northwards; +z comes out to the street.

const HOUSE := "tinf_c22"
const F0 := Vector2(61.64, 83.4)          # the front's west end (tinf_c20's corner)...
const F1 := Vector2(68.95, 82.51)         # ...its east end, where the corner is cut...
const C1 := Vector2(70.36, 83.55)         # ...the cut's other end, on the Cervantes...
const E1 := Vector2(70.99, 88.99)         # ...and the Cervantes front's south end (cerv_b005's party wall)
const B1 := Vector2(67.36, 89.47)         # the tall block's back, at cerv_b005
const JOG := Vector2(61.99, 87.69)        # the west side's step (tinf_c20's back is lower)
const REAR := [Vector2(67.38, 90.29), Vector2(63.52, 90.98), Vector2(64.35, 94.36), Vector2(61.73, 94.73), Vector2(61.46, 87.91)]

const FL1 := 3.2                          # the floors over the level
const FL2 := 6.1
const EAVE_Y := 9.0                       # the eaves' line (the soffit's underside)
const PITCH := 0.36
const EO := 0.4                           # the overhang over the three street fronts
const PLINTH_H := 0.8                     # the foot of sandy stone blocks (the windows' sills on it)
const SILL := 0.85                        # the shop windows' foot...
const HEAD := 2.42                        # ...and their head and the shop door's, in one line
const BO := 0.32                          # how far the corner's balconies come out of the two streets' fronts
const SLAB1 := 0.38                       # the first floor's corner slab, thick (the shop's canopy)
const REAR_TOP := 3.3                     # the low part behind
## the openings, along each front: [x0, x1, what], "s" a shop window, "p" the porch, "d" the shop's door, "v" a small
## window, "n" a narrow French door on its balcony, "w" a wide one, "c" the corner's balcony door
const FRONT_OPS := [[1.5, 3.7, "s"], [5.2, 6.6, "p"]]
const FRONT_UP := [[1.95, 2.85, "n"], [5.15, 6.65, "w"]]
const EAST_OPS := [[3.25, 4.5, "v"]]
const EAST_UP := [[0.85, 1.65, "n"], [3.2, 4.0, "n"]]
const CORNER_DOOR := [0.33, 1.42]
const PORCH_IN := 0.85                    # how deep the porch goes in
const SIGN := "TATUAJES VENENO"
const DentroS = preload("res://scripts/tinf_c22_dentro.gd")
## the shop's hours (day: 0 Monday ... 6 Sunday): mine, the real one shows none
const HOURS := {0: [Vector2(10.5, 14.0), Vector2(17.0, 20.5)], 1: [Vector2(10.5, 14.0), Vector2(17.0, 20.5)],
		2: [Vector2(10.5, 14.0), Vector2(17.0, 20.5)], 3: [Vector2(10.5, 14.0), Vector2(17.0, 20.5)],
		4: [Vector2(10.5, 14.0), Vector2(17.0, 20.5)], 5: [Vector2(10.5, 14.0)]}

const CREMA := 0xeadcbc
const OCRE := 0xc9a46a
const LOSA := 0xd8d0c0
const CHAPA := 0xbdbab3                   # the balconies' panel of pale grey sheet...
const CHAPA_L := 0x2a2622                 # ...and its leaves cut out (dark)
const RAIL := 0x33261c                    # their bars, dark brown
const NEGRO := 0x1c1c1e
const PERSIANA := 0x5e4632
const PERSIANA_D := 0x463424
const MARCO := 0x3a2c22
const MADERA := 0x4e301e                  # the shop's door and shutters, brown wood
const GLASS := 0x1f2a33
const TEJA := 0xa8623f

var fits := false
var openings := 0
var balconies := 0
var bal_y: Array = []                     # every balcony's floor, over the level (one line a floor)
var door_feet: Array = []                 # [the door's middle on the map, its sill over the level]
var letters := 0
var tile_ends := 0
var roof_faces := 0
var ridges := 0
var ridge_top := 0.0
var y_eave := 0.0                         # the roof's lowest line
var main_pts: Array = []                  # the tall block's outline...
var rear_pts: Array = []                  # ...and the low part's
var dentro                                # the shop's inside (tinf_c22_dentro.gd)
var is_open := false
var shop_door := Vector2.ZERO             # the shop door's middle on the map...
var shop_out := Vector2.ZERO              # ...and where you come out, 1.25 m before it
var _ring: Array = []
var _k1 := 0.0                            # the corners' mitres: how far a thing standing out runs on past them, per metre out
var _k2 := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.98, 0.9, 0.74)), 0.08)
		"ocre":             # the ochre bands
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.66, 0.4)), 0.06)
		"piedra":           # the foot's sandy stone blocks
			m = _glow(Tex.mat("stone_tile_wall", Color(1.0, 0.86, 0.64)), 0.07)
		"vidrio":           # the Cervantes window's pane, seen through
			var v := StandardMaterial3D.new()
			v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			v.albedo_color = Color(0.55, 0.66, 0.72, 0.22)
			v.roughness = 0.08
			v.metallic = 0.3
			m = v
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.88, 0.84, 0.76)), 0.08)
		"rotulo":           # the shop's board
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.95, 0.92)), 0.15)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
	var found := 0
	for q: Vector2 in [F0, F1, C1, E1, B1, JOG] + REAR:
		for p: Vector2 in _ring:
			if p.distance_to(q) < 0.05:
				found += 1
				break
	fits = found == 6 + REAR.size() and _ring.size() == 11
	if not fits:
		push_warning("tinf_c22.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	# the tall block's back corner on the west side: where the line from the front's end through the step meets the back
	var wq := _cruce(F0, (JOG - F0).normalized(), B1, (Vector2(61.55, 90.2) - B1).normalized())
	main_pts = [F0, F1, C1, E1, B1, wq]
	rear_pts = [JOG, wq, B1] + REAR
	_k1 = _mitre(F0, F1, C1)
	_k2 = _mitre(F1, C1, E1)
	var lows := 99.0
	var highs := -99.0
	for t in range(9):
		var hh := MapData.height(F0.lerp(F1, t / 8.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	for p: Vector2 in [C1, E1]:
		lows = minf(lows, MapData.height(p))
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	y_eave = EAVE_Y + 0.02
	_frente()
	_chaflan()
	_cervantes()
	_traseras()
	_tejado()
	home()
	_commit()
	# the shop's inside, through the cut corner's door
	if "sin_muebles" in W:
		var side := Vector2(shop_out - shop_door).normalized().orthogonal()
		var r := Rect2(shop_door + side * 0.9, Vector2.ZERO).expand(shop_door - side * 0.9)
		r = r.expand(shop_out + side * 0.9).expand(shop_out - side * 0.9)
		W.sin_muebles.append(r)
	var away := (shop_out - shop_door).normalized()
	dentro = DentroS.new()
	dentro.build(W, shop_door, shop_out, atan2(away.x, away.y))
	set_open(false)
	_prism(main_pts, -2.0, ridge_top)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(rear_pts)):
		var pts: Array = []
		for p2: Vector2 in part:
			pts.append(p2)
		_prism(pts, -2.0, REAR_TOP)

## whether the shop is open then (day: 0 Monday ... 6 Sunday)
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night)
		return true
	var d := posmod(day, 7)
	if not HOURS.has(d):
		return false
	for h: Vector2 in HOURS[d]:
		if hour >= h.x and hour < h.y:
			return true
	return false

func set_open(on: bool) -> void:
	is_open = on
	if dentro != null:
		dentro.open = on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

static func _cruce(p: Vector2, u: Vector2, r: Vector2, v: Vector2) -> Vector2:
	var t := (r - p).cross(v) / u.cross(v)
	return p + u * t

## at a corner b between fronts a->b and b->c: cot(half the angle inside)
static func _mitre(a: Vector2, b: Vector2, c: Vector2) -> float:
	var ang := (a - b).angle_to(c - b)
	return 1.0 / tan(absf(ang) / 2.0)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## where people stand before a front at x (0.3 m out), over the level
func _pie(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.3)
	return MapData.foot(Vector2(p.x, p.z)) - level

func _map(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

# ---------------- pieces shared by the fronts ----------------
## a band standing out along a front, mitred round the corners (k0/k1: the corner's mitre at each end, -1 none)
func _tira(ln: float, y0: float, y1: float, out: float, k0: float, k1: float, key) -> void:
	var a0 := -out * k0 if k0 >= 0.0 else 0.0
	var a1 := ln + out * k1 if k1 >= 0.0 else ln
	quad(Vector3(a0, y0, out), Vector3(a1, y0, out), Vector3(a1, y1, out), Vector3(a0, y1, out), key, Vector3(0, 0, 1))
	quad(Vector3(0.0, y1, 0.0), Vector3(ln, y1, 0.0), Vector3(a1, y1, out), Vector3(a0, y1, out), key, Vector3.UP)
	quad(Vector3(0.0, y0, 0.0), Vector3(ln, y0, 0.0), Vector3(a1, y0, out), Vector3(a0, y0, out), key, Vector3.DOWN)
	if k0 < 0.0:
		quad(Vector3(0.0, y0, 0.0), Vector3(0.0, y0, out), Vector3(0.0, y1, out), Vector3(0.0, y1, 0.0), key, Vector3(-1, 0, 0))
	if k1 < 0.0:
		quad(Vector3(ln, y0, 0.0), Vector3(ln, y0, out), Vector3(ln, y1, out), Vector3(ln, y1, 0.0), key, Vector3(1, 0, 0))
	pieces += 1

## the bands of a front: the foot of stone slabs (broken by the doors), the ochre under each floor's sills and under
## the eaves; `cuts` the doors' [x0, x1]
func _bandas(ln: float, k0: float, k1: float, cuts: Array) -> void:
	var xs := [0.0]
	for c: Array in cuts:
		xs.append(float(c[0]))
		xs.append(float(c[1]))
	xs.append(ln)
	for i in range(0, xs.size(), 2):
		var a: float = xs[i]
		var b: float = xs[i + 1]
		if b - a < 0.02:
			continue
		var m0 := k0 if i == 0 else -1.0
		var m1 := k1 if i == xs.size() - 2 else -1.0
		var foot := minf(_pie(a), _pie(b)) - 0.3
		_tira_x(a, b, foot, PLINTH_H, 0.025, m0, m1, "piedra")
	_tira(ln, FL1 - 0.42, FL1 - 0.02, 0.05, k0, k1, "ocre")
	_tira(ln, FL2 - 0.24, FL2 - 0.02, 0.05, k0, k1, "ocre")
	_tira(ln, EAVE_Y - 0.34, EAVE_Y - 0.04, 0.06, k0, k1, "ocre")

## a band from a to b (not the whole front)
func _tira_x(a: float, b: float, y0: float, y1: float, out: float, k0: float, k1: float, key) -> void:
	var keep := _xf
	_xf = _xf * Transform3D(Basis(), Vector3(a, 0.0, 0.0))
	_tira(b - a, y0, y1, out, k0, k1, key)
	_xf = keep

## a roller blind of brown slats part way down inside an opening (`drop` of its height), its box at the head
func _persiana(x0: float, x1: float, y0: float, y1: float, drop: float) -> void:
	x0 += 0.004                     # (off the frame's sides)
	x1 -= 0.004
	box(x0, y1 - 0.2, -0.24, x1 - x0, 0.197, 0.06, PERSIANA_D)
	var top := y1 - 0.2
	var d := (top - y0) * drop
	if d < 0.02:
		return
	box(x0, top - d, -0.25, x1 - x0, d, 0.02, PERSIANA)
	var y := top - d + 0.04
	while y < top - 0.03:
		box(x0, y, -0.228, x1 - x0, 0.012, 0.006, PERSIANA_D)
		y += 0.065

## a little balcony before a French door: its slab, the panel of pale sheet at the rail's foot with leaves cut out
## (on the front and the ends), the dark brown bars over it
func _balconcillo(x0: float, x1: float, f: float, out: float) -> void:
	var a := x0 - 0.12
	var b := x1 + 0.12
	box(a, f - 0.12, 0.004, b - a, 0.12, out - 0.004, LOSA)                              # the slab
	box(a, f, out - 0.02, b - a, 0.24, 0.02, CHAPA)                                        # the panel, before...
	for s: float in [-1.0, 1.0]:                                                           # ...and at its ends
		var e := a if s < 0.0 else b - 0.02
		box(e, f, 0.004, 0.02, 0.24, out - 0.024 - 0.004, CHAPA)
	var n := maxi(2, int((b - a) / 0.22))
	for k in range(n):
		var c := lerpf(a + 0.06, b - 0.06, (k + 0.5) / n)
		_hoja(c, f + 0.12, out + 0.003)
	_barandilla([Vector3(a + 0.03, 0, 0.03), Vector3(a + 0.03, 0, out - 0.04), Vector3(b - 0.03, 0, out - 0.04), Vector3(b - 0.03, 0, 0.03)], f, 0.24)
	balconies += 1
	bal_y.append(f)

## a leaf cut out of a balcony's panel, its middle at (x, y), on the plane z (two dark bits: a lozenge, roughly)
func _hoja(x: float, y: float, z: float) -> void:
	box(x - 0.05, y - 0.017, z, 0.1, 0.035, 0.003, CHAPA_L)
	box(x - 0.025, y - 0.042, z + 0.0035, 0.05, 0.085, 0.003, CHAPA_L)

## bars between a top rail and a foot rail, along a run of points (x, z), the floor at f, the bars from `base` over it
func _barandilla(pts: Array, f: float, base := 0.0) -> void:
	for i in range(pts.size() - 1):
		var p: Vector3 = pts[i]
		var e: Vector3 = pts[i + 1]
		bar(p + Vector3(0, f + 0.98, 0), e + Vector3(0, f + 0.98, 0), 0.04, 0.025, RAIL)
		bar(p + Vector3(0, f + base + 0.04, 0), e + Vector3(0, f + base + 0.04, 0), 0.03, 0.02, RAIL)
		var run := p.distance_to(e)
		var n := maxi(1, int(round(run / 0.11)))
		for j in range(n + 1):
			if i > 0 and j == 0:
				continue
			var c := p.lerp(e, float(j) / n)
			box(c.x - 0.008, f + base + 0.05, c.z - 0.008, 0.016, 0.92 - base, 0.016, RAIL)

## a French door behind its blind, on its balcony
func _puerta_balcon(x0: float, x1: float, f: float, drop: float, out: float) -> void:
	var r := Rect2(x0, f, x1 - x0, 2.15)
	window(r, MARCO, GLASS, 1)
	_persiana(x0, x1, f, f + 2.15, drop)
	box(x0 - 0.03, f - 0.026, -DEEP, x1 - x0 + 0.06, 0.03, DEEP - 0.006, LOSA)               # the threshold (a hair over the hole's floor)
	if out > 0.0:
		_balconcillo(x0, x1, f, out)
	openings += 1

## designs papered behind a pane (no people): a rose, a snake, a dagger, a swallow, an anchor; each piece of a design a
## few millimetres over the one before
func _disenos(x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	var n := maxi(1, int((x1 - x0) / 0.42))
	var w := (x1 - x0) / n
	for k in range(n):
		for row in range(2):
			var px := x0 + k * w + 0.05
			var py := y0 + 0.3 + row * (y1 - y0 - 0.6) / 2.0
			var pw := w - 0.1
			var ph := minf(0.5, (y1 - y0 - 0.7) / 2.0)
			box(px, py, z, pw, ph, 0.004, 0xf0ebe0)
			var cx := px + pw / 2.0
			var cy := py + ph / 2.0
			var bits: Array = []         # [x, y, w, h, colour] round the middle
			match (k + row * 2) % 5:
				0:      # a rose
					bits = [[-0.01, -0.17, 0.02, 0.15, 0x3c6a34], [-0.07, -0.02, 0.14, 0.12, 0xb02a2a], [-0.04, 0.02, 0.08, 0.06, 0x7a1a1a]]
				1:      # a snake
					for sg in range(5):
						bits.append([-0.12 + sg * 0.05, -0.06 + (0.05 if sg % 2 == 0 else -0.02), 0.06, 0.035, 0x2f7a3a])
					bits.append([0.12, -0.01, 0.05, 0.04, 0x1e4a24])
				2:      # a dagger
					bits = [[-0.012, -0.12, 0.024, 0.2, 0x9aa0a6], [-0.06, 0.08, 0.12, 0.022, 0x2a2a2c], [-0.015, 0.1, 0.03, 0.07, 0x5a3a24]]
				3:      # a swallow
					bits = [[-0.1, 0.0, 0.2, 0.04, 0x23407a], [-0.03, -0.06, 0.06, 0.1, 0x23407a], [-0.02, -0.03, 0.04, 0.03, 0xc23a2a]]
				_:      # an anchor
					bits = [[-0.012, -0.1, 0.024, 0.2, 0x1c1c1e], [-0.08, -0.1, 0.16, 0.024, 0x1c1c1e], [-0.05, 0.07, 0.1, 0.02, 0x1c1c1e]]
			for b in range(bits.size()):
				var q: Array = bits[b]
				box(cx + float(q[0]), cy + float(q[1]), z + 0.004 + b * 0.0032, float(q[2]), float(q[3]), 0.002, int(q[4]))

# ---------------- the Teniente Infante's front ----------------
func _frente() -> void:
	var ln := face(F1, F0)
	var holes: Array = []
	for q: Array in FRONT_OPS:
		var x0: float = q[0]
		var x1: float = q[1]
		if String(q[2]) == "s":
			holes.append(Rect2(x0, SILL, x1 - x0, HEAD - SILL))
		else:
			holes.append(Rect2(x0, _pie((x0 + x1) / 2.0) - 0.3, x1 - x0, 2.55 - _pie((x0 + x1) / 2.0) + 0.3))
	for fl: float in [FL1, FL2]:
		for q: Array in FRONT_UP:
			holes.append(Rect2(float(q[0]), fl, float(q[1]) - float(q[0]), 2.15))
	masonry(0.0, ln, -1.5, y_eave + PITCH * EO - 0.005, holes, [], "crema", "crema")
	var cuts: Array = []
	for q: Array in FRONT_OPS:
		if String(q[2]) == "p":
			cuts.append([float(q[0]), float(q[1])])
	_bandas(ln, _k1, -1.0, cuts)
	for q: Array in FRONT_OPS:
		var x0: float = q[0]
		var x1: float = q[1]
		if String(q[2]) == "s":
			_escaparate(x0, x1, SILL, HEAD)
		else:
			_portal(x0, x1)
	var drops := [0.85, 0.6, 0.95, 0.4]
	var i := 0
	for fl: float in [FL1, FL2]:
		for q: Array in FRONT_UP:
			_puerta_balcon(float(q[0]), float(q[1]), fl, drops[i % drops.size()], 0.3 if String(q[2]) == "n" else 0.42)
			i += 1
	home()

## the shop's window: a dark frame deep in, the designs behind the glass, its sill
func _escaparate(x0: float, x1: float, y0: float, y1: float) -> void:
	var z := -0.16
	box(x0, y0, z - 0.12, x1 - x0, y1 - y0, 0.02, 0x2c2a28)                             # the room behind, dark
	box(x0, y0, z - 0.012, x1 - x0, y1 - y0, 0.008, GLASS)
	_disenos(x0 + 0.06, x1 - 0.06, y0, y1, z - 0.0)                                       # (taped to the glass)
	for q in [[x0, y0, 0.06, y1 - y0], [x1 - 0.06, y0, 0.06, y1 - y0], [x0, y0, x1 - x0, 0.06], [x0, y1 - 0.06, x1 - x0, 0.06]]:
		box(float(q[0]), float(q[1]), z - 0.004, float(q[2]), float(q[3]), 0.05, MARCO)
	box(x0 - 0.04, y0 - 0.046, -0.16, x1 - x0 + 0.08, 0.05, 0.2, LOSA)                   # its sill (a hair over the hole's floor)
	openings += 1

## the house's door, deep in a porch: the porch's sides and ceiling in cream, the door with a curtain at the back, a
## low iron gate with a round head at the front, a little lantern on the side
func _portal(x0: float, x1: float) -> void:
	var g := _pie((x0 + x1) / 2.0) + 0.005
	var top := 2.55
	var zb := -PORCH_IN
	box(x0, g - 0.3, zb - 0.06, x1 - x0, 0.3, PORCH_IN + 0.06 - 0.004, LOSA)            # its floor, a hair over the pavement
	box(x0 - 0.096, g, zb - 0.05, 0.1, top - g + 0.1, PORCH_IN + 0.05 - 0.003, "crema")  # its sides (a hair inside the hole's)
	box(x1 - 0.004, g, zb - 0.05, 0.1, top - g + 0.1, PORCH_IN + 0.05 - 0.003, "crema")
	box(x0, top - 0.004, zb - 0.05, x1 - x0, 0.1, PORCH_IN + 0.05 - 0.003, "crema")      # its ceiling
	box(x0, g, zb - 0.08, x1 - x0, top - g, 0.03, "crema")                               # its back wall
	var d0 := (x0 + x1) / 2.0 - 0.48
	var d1 := (x0 + x1) / 2.0 + 0.48
	box(d0, g, zb - 0.049, d1 - d0, 2.25, 0.002, 0x241c16)                               # the doorway, dark (3 mm off the wall)
	var n := 14
	for k in range(n):                                                                    # its curtain, a flowered pattern
		var a := lerpf(d0 + 0.03, d1 - 0.03, float(k) / n)
		var b := lerpf(d0 + 0.03, d1 - 0.03, float(k + 1) / n)
		box(a, g + 0.04, zb - 0.045 + (0.012 if k % 2 == 0 else 0.0), b - a, 2.12, 0.006, 0xd8d0c0 if k % 3 != 1 else 0xb8a890)
	box(d0 - 0.05, g + 2.2, zb - 0.04, d1 - d0 + 0.1, 0.05, 0.04, MARCO)                 # the rod's box
	# the lantern on the west side, at the head
	box(x1 - 0.104, 1.95, zb + 0.32, 0.1, 0.22, 0.12, 0x2a2622)                            # (on the porch's side)
	box(x1 - 0.107, 1.98, zb + 0.33, 0.003, 0.15, 0.1, 0xd9c48a)                           # its panes, out of the box
	box(x1 - 0.094, 1.98, zb + 0.443, 0.08, 0.15, 0.003, 0xd9c48a)
	# the gate: two leaves of bars, a round head
	var zg := -0.06
	var gh := 1.45
	var gx := [x0 + 0.03, x1 - 0.03]
	bar(Vector3(gx[0], g + 0.06, zg), Vector3(gx[1], g + 0.06, zg), 0.035, 0.025, NEGRO)
	var steps := 10
	var prev := Vector3(gx[0], g + gh - 0.15, zg)
	for k in range(1, steps + 1):
		var t := float(k) / steps
		var x := lerpf(float(gx[0]), float(gx[1]), t)
		var y := g + gh - 0.15 + 0.15 * sin(PI * t)
		var p := Vector3(x, y, zg)
		bar(prev, p, 0.035, 0.025, NEGRO)
		prev = p
	var nb := int((float(gx[1]) - float(gx[0])) / 0.11)
	for k in range(nb + 1):
		var t := float(k) / nb
		var x := lerpf(float(gx[0]), float(gx[1]), t)
		var y := g + gh - 0.15 + 0.15 * sin(PI * t)
		box(x - 0.008, g + 0.06, zg - 0.008, 0.016, y - g - 0.06, 0.016, NEGRO)
	box((x0 + x1) / 2.0 - 0.01, g + 0.06, zg - 0.012, 0.02, gh - 0.06, 0.024, NEGRO)    # where its leaves meet
	door_feet.append([_map((x0 + x1) / 2.0, 0.0), g])
	openings += 1

# ---------------- the cut corner ----------------
func _chaflan() -> void:
	var ln := face(C1, F1)
	var d0: float = CORNER_DOOR[0]
	var d1: float = CORNER_DOOR[1]
	var g := _pie((d0 + d1) / 2.0) + 0.005
	var holes := [Rect2(d0, g - 0.3, d1 - d0, HEAD - g + 0.3)]
	for fl: float in [FL1, FL2]:
		holes.append(Rect2(d0, fl, d1 - d0, 2.15))
	masonry(0.0, ln, -1.5, y_eave + PITCH * EO - 0.005, holes, [], "crema", "crema")
	_bandas(ln, _k2, _k1, [[d0, d1]])
	# the shop's door: two glazed leaves papered with designs under a transom, in a brown frame
	var z := -0.2
	var tr := HEAD - 0.4                                                                   # the transom's bar
	var mid := (d0 + d1) / 2.0
	box(d0, g, z - 0.06, d1 - d0, HEAD - g, 0.02, 0x2c2a28)                               # the shop behind, dark
	box(d0 + 0.06, g + 0.06, z - 0.012, d1 - d0 - 0.12, tr - g - 0.06, 0.008, GLASS)
	_disenos(d0 + 0.08, d1 - 0.08, g + 0.2, tr - 0.05, z)                                  # (taped to the glass)
	for q in [[d0, g, 0.07, HEAD - g], [d1 - 0.07, g, 0.07, HEAD - g], [d0, HEAD - 0.07, d1 - d0, 0.07], [d0, g, d1 - d0, 0.07],
			[d0, tr - 0.035, d1 - d0, 0.07], [mid - 0.03, g, 0.06, tr - g]]:
		box(float(q[0]), float(q[1]), z - 0.004, float(q[2]), float(q[3]), 0.05, MADERA)
	box(d0 + 0.07, tr + 0.035, z - 0.012, mid - d0 - 0.07, HEAD - 0.07 - tr - 0.035, 0.008, GLASS)    # the transom: glass...
	var y := tr + 0.05                                                                     # ...and a louvre
	while y < HEAD - 0.1:
		box(mid, y, z - 0.03, d1 - 0.07 - mid, 0.03, 0.03, MADERA)
		y += 0.05
	box(mid, tr + 0.035, z - 0.045, d1 - 0.07 - mid, HEAD - 0.07 - tr - 0.035, 0.01, 0x241a12)
	for hx: float in [mid - 0.07, mid + 0.04]:                                            # its handles
		box(hx, g + 1.0, z + 0.046, 0.03, 0.2, 0.03, 0xb0b0b0)
	# the shutters, louvred, folded open out of the jambs (a hand off the stone foot); each half folds in two leaves,
	# so it stands out a quarter of the doorway (the user's photo)
	var sw := (d1 - d0) / 4.0
	for s: float in [-1.0, 1.0]:
		var sx := d0 - 0.035 if s < 0.0 else d1
		box(sx, g + 0.02, 0.03, 0.035, HEAD - g - 0.04, sw, MADERA)
		var ly := g + 0.15
		while ly < HEAD - 0.15:
			for side: float in [-1.0, 1.0]:
				var fx := sx - 0.006 if side < 0.0 else sx + 0.035
				box(fx, ly, 0.08, 0.006, 0.025, sw - 0.1, 0x3e2616)
			ly += 0.075
	box(d0 - 0.04, g - 0.3, -0.2, d1 - d0 + 0.08, 0.3, 0.26, LOSA)                       # its step, flush with the pavement
	door_feet.append([_map(mid, 0.0), g])
	shop_door = _map(mid, 0.0)
	shop_out = _map(mid, 1.25)
	openings += 1
	# the board over it, white in a black frame, the name in one line with a green drop between the words
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Rockwell", "Georgia", "DejaVu Serif", "serif"])
	font.font_weight = 700
	var bt := HEAD + 0.34
	box(0.06, HEAD + 0.04, 0.006, ln - 0.12, bt - HEAD - 0.04, 0.06, NEGRO)
	box(0.09, HEAD + 0.07, 0.066, ln - 0.18, bt - HEAD - 0.1, 0.006, "rotulo")
	var words := SIGN.split(" ")
	var px := 0.0019                                                                     # (each word its own width away from the drop)
	for i in range(2):
		var wide := font.get_string_size(words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * px
		var cx := ln / 2.0 + (0.09 + wide / 2.0) * (-1.0 if i == 0 else 1.0)
		var l := _text(words[i], Vector3(cx, (HEAD + bt) / 2.0 + 0.005, 0.076), 64, 0x141414, px)
		l.font = font
		l.double_sided = false
		letters += words[i].length()
	ball(Vector3(ln / 2.0, (HEAD + bt) / 2.0 - 0.01, 0.084), 0.055, 0x2f8a3a, 1.35, 10, 6)              # the drop
	box(ln / 2.0 - 0.025, (HEAD + bt) / 2.0 + 0.035, 0.074, 0.05, 0.05, 0.012, 0x2f8a3a)
	# the upper floors: doors behind blinds, on the squared balconies (the lower one's slab the shop's canopy)
	var i2 := 0
	for fl: float in [FL1, FL2]:
		_puerta_balcon(d0, d1, fl, 0.7 if i2 == 0 else 0.9, 0.0)
		i2 += 1
	home()
	_balcon_esquina(FL1, SLAB1, "ocre")
	_balcon_esquina(FL2, 0.12, LOSA)

## the corner's balcony on the floor at f: squared off to the corner the two streets' fronts would make, BO out of
## each; its slab `thick` below the floor (its underside the shop's canopy on the first floor), the pale panel with
## its leaves round the four free sides, the bars over it. Built on the town's frame.
func _balcon_esquina(f: float, thick: float, key) -> void:
	var dt := (F1 - F0).normalized()                  # along the Teniente Infante, towards the corner...
	var dc := (C1 - E1).normalized()                  # ...and along the Cervantes
	var nt := Vector2(dt.y, -dt.x)                    # out of the Teniente Infante's front (north)...
	var nc := Vector2(-dc.y, dc.x)                    # ...and out of the Cervantes's (east)
	if nt.dot(F1 - E1) < 0.0:
		nt = -nt
	if nc.dot(C1 - F0) < 0.0:
		nc = -nc
	var co := C1 + nc * BO
	var fo := F1 + nt * BO
	var po := _cruce(co, dc, fo, dt)
	var outline := [C1, co, po, fo, F1]
	# the slab: its top, its underside, its four free sides
	for k in range(1, 4):
		var a: Vector2 = outline[0]
		var b: Vector2 = outline[k]
		var c: Vector2 = outline[k + 1]
		tri(Vector3(a.x, f, a.y), Vector3(b.x, f, b.y), Vector3(c.x, f, c.y), LOSA, Vector3.UP)
		tri(Vector3(a.x, f - thick, a.y), Vector3(b.x, f - thick, b.y), Vector3(c.x, f - thick, c.y), key, Vector3.DOWN)
	for k in range(4):
		var a: Vector2 = outline[k]
		var b: Vector2 = outline[k + 1]
		var u := (b - a).normalized()
		var o := Vector2(u.y, -u.x)
		if o.dot((a + b) / 2.0 - (C1 + co + po + fo + F1) / 5.0) < 0.0:
			o = -o
		quad(Vector3(a.x, f - thick, a.y), Vector3(b.x, f - thick, b.y), Vector3(b.x, f, b.y), Vector3(a.x, f, a.y), key, Vector3(o.x, 0, o.y))
	# the panel round its four free sides, a hair proud of the slab's edge, the leaves on it (the returns and the
	# second front stop short of the corner the panel before them turns)
	var cen := (C1 + co + po + fo + F1) / 5.0
	var trims := [[0.0, 0.02], [0.0, 0.0], [0.02, 0.0], [0.02, 0.0]]
	for k in range(4):
		var u := (Vector2(outline[k + 1]) - Vector2(outline[k])).normalized()
		var a: Vector2 = Vector2(outline[k]) + u * float(trims[k][0])
		var b: Vector2 = Vector2(outline[k + 1]) - u * float(trims[k][1])
		var o := Vector2(-u.y, u.x)
		if o.dot((a + b) / 2.0 - cen) < 0.0:
			o = -o
		face(a, b)
		if Vector2(_xf.basis.z.x, _xf.basis.z.z).dot(o) < 0.0:
			face(b, a)
		var lnk := a.distance_to(b)
		box(0.0, f, -0.016, lnk, 0.24, 0.02, CHAPA)
		var n := maxi(1, int(lnk / 0.22))
		for j in range(n):
			_hoja(lerpf(0.06, lnk - 0.06, (j + 0.5) / n), f + 0.12, 0.007)
		home()
	# the bars, a little in from the edges
	var a1 := C1 + dc * 0.03 + nc * 0.03
	var a2 := C1 + dc * 0.03 + nc * (BO - 0.03)
	var a4 := F1 + dt * 0.03 + nt * (BO - 0.03)
	var a5 := F1 + dt * 0.03 + nt * 0.03
	var a3 := _cruce(a2, dc, a4, dt)
	var run: Array = []
	for q: Vector2 in [a1, a2, a3, a4, a5]:
		run.append(Vector3(q.x, 0.0, q.y))
	_barandilla(run, f, 0.24)
	balconies += 1
	bal_y.append(f)

# ---------------- the Cervantes's front ----------------
func _cervantes() -> void:
	var ln := face(E1, C1)
	var holes: Array = []
	for q: Array in EAST_OPS:
		holes.append(Rect2(float(q[0]), SILL, float(q[1]) - float(q[0]), HEAD - SILL))
	for fl: float in [FL1, FL2]:
		for q: Array in EAST_UP:
			holes.append(Rect2(float(q[0]), fl, float(q[1]) - float(q[0]), 2.15))
	masonry(0.0, ln, -1.5, y_eave + PITCH * EO - 0.005, holes, [], "crema", "crema")
	_bandas(ln, -1.0, _k2, [])
	for q: Array in EAST_OPS:
		var x0: float = q[0]
		var x1: float = q[1]
		_vitrina(x0, x1, SILL, HEAD)
	var drops := [0.9, 0.75, 0.5, 0.95]
	var i := 0
	for fl: float in [FL1, FL2]:
		for q: Array in EAST_UP:
			_puerta_balcon(float(q[0]), float(q[1]), fl, drops[i % drops.size()], 0.3)
			i += 1
	home()

## the shop's window on the Cervantes: a raised surround, a brown frame, the pane seen through, the words etched on
## it; behind, glass shelves of rings, studs and little bottles, a white sheet over the top
func _vitrina(x0: float, x1: float, y0: float, y1: float) -> void:
	for q in [[x0 - 0.1, y0, 0.1, y1 - y0 + 0.1], [x1, y0, 0.1, y1 - y0 + 0.1], [x0, y1, x1 - x0, 0.1]]:   # the surround
		box(float(q[0]), float(q[1]), 0.0, float(q[2]), float(q[3]), 0.03, "crema")
	box(x0 - 0.12, y0 - 0.046, -0.1, x1 - x0 + 0.24, 0.05, 0.17, LOSA)                      # the sill, on the foot (a hair over the hole's floor)
	var z := -0.12
	box(x0, y0, -0.33, x1 - x0, y1 - y0, 0.01, 0x2a2826)                                   # the shop behind
	box(x0, y1 - 0.5, -0.3, x1 - x0, 0.5, 0.01, 0xf2f0ea)                                  # the white sheet
	for k in range(3):
		var sy: float = [y0 + 0.12, y1 - 0.97, y1 - 0.69][k]                                 # the shelves between the words, not through them
		box(x0 + 0.04, sy, -0.3, x1 - x0 - 0.08, 0.012, 0.16, 0xd8e4e6)
		for j in range(9):
			var kx := x0 + 0.1 + j * (x1 - x0 - 0.2) / 8.0
			box(kx - 0.02, sy + 0.012, -0.25, 0.04, 0.04 + 0.015 * ((j + k) % 3), 0.04, [0xd9a520, 0xc0c0c8, 0x1c1c1e][(j + k) % 3])
	quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), "vidrio", Vector3(0, 0, 1))
	for q in [[x0, y0, 0.06, y1 - y0], [x1 - 0.06, y0, 0.06, y1 - y0], [x0, y0, x1 - x0, 0.06], [x0, y1 - 0.06, x1 - x0, 0.06]]:
		box(float(q[0]), float(q[1]), z - 0.03, float(q[2]), float(q[3]), 0.06, MADERA)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Papyrus", "Georgia", "DejaVu Serif", "serif"])
	var words := ["tatuajes", "piercings", "dilataciones"]
	for i in range(words.size()):
		var l := _text(words[i], Vector3((x0 + x1) / 2.0, y1 - 0.55 - i * 0.28, z + 0.004), 64, 0xf4f4f0, 0.0022)
		l.font = font
		l.double_sided = false
		l.modulate = Color(0.96, 0.96, 0.94, 0.8)
	openings += 1

# ---------------- the walls behind ----------------
## the tall block's other sides in plain render (to tinf_c20, to cerv_b005, over the low part); the low part's walls
## and its flat roof
func _traseras() -> void:
	ring_walls(main_pts, -1.5, y_eave + PITCH * EO - 0.005, "medianera", [0, 1, 2])
	ring_walls(rear_pts, -1.5, REAR_TOP, "medianera", [0, 1])
	flat(PackedVector2Array(rear_pts), REAR_TOP - 0.03, 0x8f8d88)

# ---------------- the roof ----------------
## hipped all round: the lowest of the planes rising from each side (over the three street fronts from the eaves'
## line, EO out), laid in tiles; ridge tiles along the creases; the cream soffit under the overhang; the curved
## tile-ends along the street eaves
func _tejado() -> void:
	home()
	var pts: Array = [F0, F1, C1, E1, main_pts[5]]       # (B1 left out: it stands nearly in line with its neighbours)
	var outs := [EO, EO, EO, 0.0, 0.0]
	var lines: Array = []                     # each side's line, moved out by its overhang: [point, along]
	for i in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var u := (b - a).normalized()
		var o := Vector2(u.y, -u.x)                 # (out of the block, the way its outline runs)
		lines.append([a + o * float(outs[i]), u, o])
	var foot := PackedVector2Array()
	for i in range(lines.size()):
		var l0: Array = lines[(i - 1 + lines.size()) % lines.size()]
		var l1: Array = lines[i]
		foot.append(_cruce(l0[0], l0[1], l1[0], l1[1]))
	var planes: Array = []                    # [c, gradient]: h = c + g . p
	for l: Array in lines:
		var p0: Vector2 = l[0]
		var o: Vector2 = l[2]
		planes.append([y_eave + PITCH * p0.dot(o), -o * PITCH])
	for i in range(3, planes.size()):         # (the party sides' planes from the walls' top, as the fronts' are there)
		planes[i][0] = float(planes[i][0]) + PITCH * EO
	ridge_top = y_eave
	var regions: Array = []
	for i in range(planes.size()):
		var pa: Array = planes[i]
		var poly := foot
		for j in range(planes.size()):
			if j != i:
				var pb: Array = planes[j]
				poly = _corta(poly, float(pa[0]) - float(pb[0]), (pa[1] as Vector2) - (pb[1] as Vector2))
		regions.append([poly, i])
		if poly.size() >= 3:
			for k in range(1, poly.size() - 1):
				var a := poly[0]
				var b := poly[k]
				var c := poly[k + 1]
				if absf((b - a).cross(c - a)) < 0.0004:
					continue
				roof([Vector3(a.x, _h(pa, a), a.y), Vector3(b.x, _h(pa, b), b.y), Vector3(c.x, _h(pa, c), c.y)])
			roof_faces += 1
			for p: Vector2 in poly:
				ridge_top = maxf(ridge_top, _h(pa, p))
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
			if p.distance_to(q) < 0.05:
				continue
			var m := (p + q) / 2.0
			var rim := false
			for e in range(foot.size()):
				if Geometry2D.get_closest_point_to_segment(m, foot[e], foot[(e + 1) % foot.size()]).distance_to(m) < 0.01:
					rim = true
			if rim:
				continue
			for j in range(planes.size()):
				if j == i or absf(_h(planes[j], m) - _h(pa, m)) > 0.004:
					continue
				var key := "%d_%d_%.1f_%.1f" % [mini(i, j), maxi(i, j), m.x, m.y]
				if done.has(key):
					continue
				done[key] = true
				ridge(Vector3(p.x, _h(pa, p), p.y), Vector3(q.x, _h(pa, q), q.y))
				ridges += 1
	# the soffit under the overhang of the three street fronts, and the tile-ends along their eaves
	for i in range(3):
		var a: Vector2 = main_pts[i]
		var b: Vector2 = main_pts[i + 1]
		var ea: Vector2 = foot[i]
		var eb: Vector2 = foot[i + 1]
		quad(Vector3(a.x, y_eave - 0.012, a.y), Vector3(b.x, y_eave - 0.012, b.y), Vector3(eb.x, y_eave - 0.012, eb.y), Vector3(ea.x, y_eave - 0.012, ea.y), "crema", Vector3.DOWN)
		var n := maxi(1, int(ea.distance_to(eb) / 0.22))
		for k in range(n):
			var p := ea.lerp(eb, (k + 0.5) / n)
			ball(Vector3(p.x, y_eave + 0.025, p.y), 0.075, TEJA, 0.7, 8, 4)
			tile_ends += 1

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
