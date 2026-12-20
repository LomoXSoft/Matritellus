extends "res://scripts/parcela.gd"
## The petrol station with the self-service car wash on the Carretera de Villacañas, at the north end of the Carretera
## Antigua's stations (Catastro 4697038; the user, 8 Dec 2026: «Vamos con ellas»; Texturas's brief and Street View
## 2019 and 2024, Pretil's notes gasolineras_antigua/). By hand; no brand anywhere. Catastro's four parts:
##   - part 1 (no floors): the pumps' canopy on the road, against the nave to its south: red fascia with a white line at
##     its foot, a white ceiling with its lights, one island along the road with two red columns and two pumps; the
##     prices' post in front of it;
##   - part 2: the shop behind the canopy, white over a red foot, its glass door to the pumps, a red awning over its
##     side door to the forecourt, the sun panels on its roof;
##   - part 3: the car wash: three bays under a flat roof with a blue fascia, «AUTOLAVADO» over two of them and
##     «SURTIDOR 2» on a red board over the third, the one by the shop, where a pump stands on a little island; white
##     panels between the bays, a closed back with a blue foot, the coin boxes and the lances' booms;
##   - part 4: the long open shelter at the back with its vacuum posts, its back to the nave east of it;
##   - the forecourt of concrete round it all. The map's service lane is redrawn to a short loop in front of the shop
##     and the car wash (tools/bake_godot.py, RESHAPE).
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4697038VJ5649N"

# Catastro's corners on the map
const CA := Vector2(475.95, -686.73)    # part 1, the canopy: its west corner (on the road, at the nave's front)...
const CB := Vector2(483.55, -693.58)    # ...its north corner on the road...
const CC := Vector2(487.84, -688.97)    # ...the shop's west corner...
const CD := Vector2(486.88, -684.5)     # ...and the nave's front again
const TE := Vector2(492.75, -688.01)    # part 2, the shop: CD, CC, TE, TF, TG
const TF := Vector2(497.58, -685.49)
const TG := Vector2(496.0, -682.64)
const LH := Vector2(499.89, -701.34)    # part 3, the car wash: TE, LH, LI, TF
const LI := Vector2(504.63, -698.96)
const AJ := Vector2(506.54, -680.49)    # part 4, the shelter: AJ, AK, AL, AM
const AK := Vector2(512.06, -703.78)
const AL := Vector2(515.98, -702.98)
const AM := Vector2(510.46, -679.69)
# the forecourt: from the road's middle along the nave's front, under the shelter, to the nave on the north corner
const YARD := [Vector2(471.12, -692.16), CA, CD, TG, Vector2(497.12, -682.41), Vector2(501.22, -681.14), Vector2(502.56, -681.3), AM, AL, Vector2(498.03, -706.64), Vector2(493.33, -711.91)]

const UNDER := 4.9                  # the canopy's ceiling...
const FASCIA := 0.9                 # ...and its fascia over it
const ISLE_Z := 3.6                 # the island along the road (canopy frame), its columns and pumps
const ISLE_X0 := 3.6
const ISLE_X1 := 9.4
const COLS := [4.2, 8.8]
const PUMPS := [5.55, 7.45]
const TOTEM := Vector2(1.0, -1.6)   # the prices' post (canopy frame)
const SHOP_H := 3.8
const WASH_D := 5.3                 # the car wash: three bays along its front, this deep...
const WASH_H := 3.9                 # ...its roof's underside...
const WASH_F := 0.8                 # ...its fascia
const SHED_D := 4.0                 # the shelter: this deep, its roof from the front to the back
const SHED_FRONT := 3.3
const SHED_BACK := 3.0
const LIFT := 0.015

const NAME := "ALI-OLI"             # the user, 8 Dec 2026: «Podriamos llamarlas Ali-Oli» (this one and gasolinera_europa.gd)
const RED := 0xc8232b
const LED_RED := 0xff3a22           # the prices: red figures on black screens (the user, same day)
const WHITE := 0xf2f1ec
const BLUE := 0x1f4f9e
const GREY_FOOT := 0x8e8f8c
const STEEL := 0xb9bcbe

var parts_built: Array = []         # (self-test)
var pumps := 0
var columns := 0
var bays := 0
var vacuums := 0
var canopy_tops: Array = []         # [spot, height of its deck over the floor] (self-test)
var tablero = null                  # the prices that change each day (precios.gd), on the totem's piece
var saffron_spot := Vector2.ZERO    # the hidden saffron (the user, 8 Dec 2026: «Con azafrán propuesto»), on the map

## builds the station's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("autolavado.gd: the map still has Catastro's boxes on the car wash's station (rebake with GASLAV_RC)")
		return []
	var out: Array = []
	for k: String in ["marquesina", "tienda", "lavado", "aspiradores", "suelo"]:
		var s = load("res://scripts/autolavado.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the shop (a roof of the old bake there)
static func _generic_here() -> bool:
	var probe := Vector2(491.6, -685.9)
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
		"blanco":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.965, 0.95)), 0.12)
		"techo":            # a ceiling lit from the floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.94)), 0.3)
		"isla":
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"azotea":
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		"panel":            # the car wash's white sandwich panels
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.93, 0.94, 0.94)
			pm.roughness = 0.55
			m = _glow(pm, 0.1)
		"chapa":            # the metal roofs, seen from above
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.7, 0.72, 0.73)
			cm.roughness = 0.6
			cm.metallic = 0.3
			m = cm
		"solar":            # the sun panels' glass
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.1, 0.14, 0.24)
			sm.roughness = 0.15
			sm.metallic_specular = 0.8
			m = sm
		"led":
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.05, 0.06, 0.06)
			lm.roughness = 0.3
			m = lm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "Autolavado_" + k
	match k:
		"marquesina", "suelo":
			_frame(CA, (CB - CA).normalized(), _mean_ground([CA, CB, CC, CD]))
		"tienda":
			_frame(CC, (TE - CC).normalized(), _mean_ground([CD, CC, TE, TF, TG]))
		"lavado":
			_frame(TE, (LH - TE).normalized(), _mean_ground([TE, LH, LI, TF]))
		"aspiradores":
			_frame(AJ, (AK - AJ).normalized(), _mean_ground([AJ, AK, AL, AM]))
	W.add_child(self)
	match k:
		"marquesina":
			_marquesina()
			_totem()
		"tienda":
			_tienda()
		"lavado":
			_lavado()
		"aspiradores":
			_aspiradores()
		"suelo":
			_suelo()
	home()
	_commit()
	parts_built.append(k)
	fits = true

## the grey foot along a face, cut round the holes that reach it
func _foot(x0: float, x1: float, holes: Array, hex := GREY_FOOT, tall := 0.4) -> void:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < tall:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, tall, tall, hex, 0.03, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, tall, tall, hex, 0.03, -1.5)

## the coping along the top of a face (each one 4 mm higher than the one before: no two tops on one plane)
var _cop := 0
func _coping(ln: float, h: float, hex := 0xdedcd6) -> void:
	box(-0.04, h - 0.12 + _cop * 0.004, -0.02, ln + 0.08, 0.14, 0.08, hex)
	_cop += 1

## a flat roof a little under the coping of the walls round it
func _flat_top(pts: Array, h: float, key = "azotea") -> void:
	flat(ccw(pts), h - 0.25, key)

## a flat ceiling seen from under it
func _ceiling(pts: Array, y: float, key) -> void:
	var p := ccw(pts)
	var idx := Geometry2D.triangulate_polygon(p)
	for t in range(0, idx.size(), 3):
		tri(Vector3(p[idx[t]].x, y, p[idx[t]].y), Vector3(p[idx[t + 1]].x, y, p[idx[t + 1]].y), Vector3(p[idx[t + 2]].x, y, p[idx[t + 2]].y), key, Vector3.DOWN)

# ---------------- the canopy (part 1) ----------------
func _marquesina() -> void:
	var a := _to_frame(CA)
	var b := _to_frame(CB)
	var c := _to_frame(CC)
	var d := _to_frame(CD)
	# its deck: Catastro's outline, 15 cm off the shop's wall and the nave's front behind it
	var deck: Array = offset_ring([a, b, c, d], [0.0, 0.0, -0.15, -0.15])
	var top := UNDER + FASCIA
	var n := deck.size()
	for i in range(n):
		var p0: Vector2 = deck[i]
		var p1: Vector2 = deck[(i + 1) % n]
		var ln := face(p1, p0)               # (the outline turns from x to z: p1 to p0 is seen from outside)
		box(0.0, UNDER, -0.12, ln, FASCIA, 0.12, RED)
		box(-0.01, UNDER + 0.06, -0.002, ln + 0.02, 0.12, 0.012, WHITE)
		if i == 0:                           # the side on the road: its name (the user, 8 Dec 2026: «Ali-Oli»)
			_sign(NAME, Vector3(ln / 2.0, UNDER + 0.5, 0.016), 110, 0xffffff, 0.0058)
		if i == 1:                           # the side to the forecourt and the car wash
			_sign("AUTOSERVICIO 24 H", Vector3(ln / 2.0, UNDER + 0.52, 0.016), 80, 0xffffff, 0.0056)
		home()
	var inner: Array = offset_ring(deck, [-0.12, -0.12, -0.12, -0.12])
	_ceiling(inner, UNDER + 0.05, "techo")
	flat(ccw(inner), top - 0.2, 0x9fa3a5)
	# its lights, in rows along the island
	for lx: float in [2.0, 4.6, 7.2, 9.4]:
		for lz: float in [1.4, 4.4]:
			if Geometry2D.is_point_in_polygon(Vector2(lx, lz), ccw(offset_ring(inner, [-0.5, -0.5, -0.5, -0.5]))):
				quad(Vector3(lx - 0.3, UNDER + 0.04, lz - 0.3), Vector3(lx + 0.3, UNDER + 0.04, lz - 0.3), Vector3(lx + 0.3, UNDER + 0.04, lz + 0.3), Vector3(lx - 0.3, UNDER + 0.04, lz + 0.3), "foco", Vector3.DOWN)
	var mid := Vector2.ZERO
	for dq: Vector2 in deck:
		mid += dq / deck.size()
	_hull_deck(deck, UNDER, top)
	canopy_tops.append([spot(mid.x, mid.y), top])
	# the island along the road, its columns and pumps (in a frame of its own: x along it, z across it)
	var g := _low([Vector2(ISLE_X0, ISLE_Z - 0.65), Vector2(ISLE_X1, ISLE_Z - 0.65), Vector2(ISLE_X0, ISLE_Z + 0.65), Vector2(ISLE_X1, ISLE_Z + 0.65)])
	var ih := 0.17
	face(Vector2(0.0, ISLE_Z), Vector2(1.0, ISLE_Z))
	box(ISLE_X0 + 0.4, g, -0.65, ISLE_X1 - ISLE_X0 - 0.8, ih - g, 1.3, "isla")
	box(ISLE_X0, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	box(ISLE_X1 - 0.4, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	for cx: float in COLS:
		box(cx - 0.26, ih + 0.45, -0.26, 0.52, UNDER + 0.05 - ih - 0.45, 0.52, RED)
		box(cx - 0.3, ih, -0.3, 0.6, 0.45, 0.6, 0xd9dcde)
		columns += 1
	for px: float in PUMPS:
		_surtidor(px, ih)
	home()
	solid(Vector3((ISLE_X0 + ISLE_X1) / 2.0, (g + ih) / 2.0, ISLE_Z), Vector3(ISLE_X1 - ISLE_X0, ih - g, 1.3))
	for sx: float in COLS:
		solid(Vector3(sx, (ih + UNDER) / 2.0, ISLE_Z), Vector3(0.52, UNDER - ih, 0.52))
		feet.append(spot(sx, ISLE_Z))
	for qx: float in PUMPS:
		solid(Vector3(qx, ih + 1.06, ISLE_Z), Vector3(1.1, 2.12, 0.56))
		feet.append(spot(qx, ISLE_Z))
	# the air and water post and the bin at the canopy's north end
	var ap := Vector2(b.x - 0.9, 1.0)
	box(ap.x - 0.2, 0.0, ap.y - 0.15, 0.4, 1.4, 0.3, 0x2a63b5)
	box(ap.x - 0.16, 1.0, ap.y - 0.162, 0.32, 0.25, 0.012, 0xe8e8e4)
	solid(Vector3(ap.x, 0.7, ap.y), Vector3(0.4, 1.4, 0.3))
	drum(Vector3(ISLE_X0 - 0.7, 0.0, ISLE_Z), 0.2, 0.22, 0.75, 0x3d5d3a, 10)

## the deck's solid: a prism between its underside and its top
func _hull_deck(pts: Array, y0: float, y1: float) -> void:
	_prism(pts, y0, y1)

## a pump on an island (in the island's frame: x along it, z across), its two faces across it
func _surtidor(cx: float, y0: float) -> void:
	var w := 1.1
	var dd := 0.56
	var xa := cx - w / 2.0
	box(xa, y0, -dd / 2.0, w, 0.55, dd, RED)
	box(xa + 0.02, y0 + 0.55, -dd / 2.0 + 0.02, w - 0.04, 1.25, dd - 0.04, 0xd5d8da)
	box(xa, y0 + 1.8, -dd / 2.0, w, 0.32, dd, RED)
	for s: float in [-1.0, 1.0]:
		var zf := s * (dd / 2.0 - 0.02 + 0.006)
		var nn := Vector3(0, 0, s)
		for r: Array in [[y0 + 1.32, y0 + 1.62, "pantalla"], [y0 + 0.95, y0 + 1.22, 0x1d1f21]]:
			var ya: float = r[0]
			var yb: float = r[1]
			quad(Vector3(xa + 0.22, ya, zf), Vector3(xa + w - 0.22, ya, zf), Vector3(xa + w - 0.22, yb, zf), Vector3(xa + 0.22, yb, zf), r[2], nn)
		for k in range(2):
			var hx := xa + 0.25 + k * 0.6
			var hz := s * (dd / 2.0 + 0.04)
			box(hx - 0.06, y0 + 0.95, hz - 0.05, 0.12, 0.22, 0.1, 0x2a2a2a if k == 0 else 0x1f7a3a)
			bar(Vector3(hx, y0 + 2.0, s * 0.2), Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), 0.035, 0.035, 0x161616)
			bar(Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), Vector3(hx, y0 + 1.05, hz), 0.035, 0.035, 0x161616)
	pumps += 1

## the prices' post in front of the canopy, its two faces up and down the road: no name on it, the three fuels
func _totem() -> void:
	var tw := 1.2
	var td := 0.36
	var th := 6.2
	var g := _low([TOTEM + Vector2(-0.4, -0.7), TOTEM + Vector2(0.4, 0.7), TOTEM + Vector2(-0.4, 0.7), TOTEM + Vector2(0.4, -0.7)])
	# (its own frame: x across the road's way, z along it, so its faces look up and down the road)
	_xf = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(TOTEM.x, 0.0, TOTEM.y))
	box(-0.7, g, -0.4, 1.4, 0.12 - g, 0.8, 0xa8a5a0)
	box(-tw / 2.0, 0.12, -td / 2.0, tw, th - 0.12, td, RED)
	box(-tw / 2.0 - 0.01, th, -td / 2.0 - 0.01, tw + 0.02, 0.05, td + 0.02, 0xb51f26)
	# its name on top, then each fuel: its name on a white plate, its price in red on a black screen, a new one each
	# day (precios.gd; the user, 8 Dec 2026: «que el cartel alto muestre el precio... en pantalla negra y números rojos»)
	if tablero == null:
		tablero = load("res://scripts/precios.gd").new()
		tablero.game = W.get_parent()
		add_child(tablero)
	var rows: Array = [["GASÓLEO A", "gasoleo_a"], ["GASÓLEO B", "gasoleo_b"], ["SIN PLOMO 95", "sp95"]]
	for s: float in [1.0, -1.0]:
		var keep := _xf
		_xf = _xf * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO)
		var z := td / 2.0 + 0.006
		_sign(NAME, Vector3(0.0, th - 0.42, z + 0.004), 52, WHITE, 0.0042)
		for i in range(rows.size()):
			var y1 := th - 0.85 - i * 1.15
			quad(Vector3(-tw / 2.0 + 0.08, y1 - 0.3, z), Vector3(tw / 2.0 - 0.08, y1 - 0.3, z), Vector3(tw / 2.0 - 0.08, y1, z), Vector3(-tw / 2.0 + 0.08, y1, z), WHITE, Vector3.BACK)
			_sign(rows[i][0], Vector3(0.0, y1 - 0.15, z + 0.004), 38, 0x1d1d1d, 0.0028)
			quad(Vector3(-tw / 2.0 + 0.08, y1 - 0.95, z), Vector3(tw / 2.0 - 0.08, y1 - 0.95, z), Vector3(tw / 2.0 - 0.08, y1 - 0.36, z), Vector3(-tw / 2.0 + 0.08, y1 - 0.36, z), "led", Vector3.BACK)
			tablero.add(_sign("1.000", Vector3(0.0, y1 - 0.655, z + 0.004), 72, LED_RED, 0.004, false, _cifras()), "lavado_" + String(rows[i][1]))
		_sign("24 H", Vector3(0.0, 1.05, z + 0.004), 80, WHITE, 0.0044)
		_xf = keep
	home()
	solid(Vector3(TOTEM.x, th / 2.0, TOTEM.y), Vector3(td, th, tw))
	feet.append(spot(TOTEM.x, TOTEM.y))
	if W.get("sin_muebles") != null:
		var c := _w(TOTEM)
		W.sin_muebles.append(Rect2(c - Vector2(1.5, 1.5), Vector2(3.0, 3.0)))

static var _digits: SystemFont = null
static func _cifras() -> SystemFont:
	if _digits == null:
		_digits = SystemFont.new()
		_digits.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono"])
		_digits.font_weight = 700
	return _digits

## a spot of the canopy's frame on the map
static func _w(q: Vector2) -> Vector2:
	var u := (CB - CA).normalized()
	return CA + u * q.x + Vector2(-u.y, u.x) * q.y

# ---------------- the shop (part 2) ----------------
func _tienda() -> void:
	var c := _to_frame(CC)              # (0, 0)
	var e := _to_frame(TE)
	var f := _to_frame(TF)
	var gg := _to_frame(TG)
	var d := _to_frame(CD)
	# its walls: off the nave's front behind it by 12 cm (that side has none of its own)
	var ring: Array = offset_ring([d, c, e, f, gg], [0.0, 0.0, 0.0, 0.0, -0.12])
	var g := _low(ring)
	var p_d: Vector2 = ring[0]
	var p_c: Vector2 = ring[1]
	var p_e: Vector2 = ring[2]
	var p_f: Vector2 = ring[3]
	var p_g: Vector2 = ring[4]
	# to the pumps, under the canopy: the glass door and a window (seen from the canopy its left end is the north one)
	var ln := face(p_c, p_d)
	var door := Rect2(1.9, 0.0, 1.5, 2.4)
	var win := Rect2(0.4, 0.9, 1.2, 1.4)
	var holes: Array = [door, win]
	masonry(0.0, ln, g, SHOP_H, holes, [], "blanco", "blanco")
	_foot(0.0, ln, holes, RED, 0.9)
	box(win.position.x + 0.02, win.position.y + 0.02, -DEEP + 0.01, win.size.x - 0.04, win.size.y - 0.04, 0.03, "vidrio")
	_frame_hole(win)
	for k in range(2):                       # the sliding door: two glass leaves in grey frames
		var lx := door.position.x + 0.03 + k * (door.size.x - 0.06) / 2.0
		var lw := (door.size.x - 0.06) / 2.0
		box(lx, 0.02, -DEEP + 0.02, lw, door.size.y - 0.05, 0.03, "vidrio")
		box(lx, 0.02, -DEEP + 0.05, 0.05, door.size.y - 0.05, 0.04, 0xb7bbbd)
		box(lx + lw - 0.05, 0.02, -DEEP + 0.05, 0.05, door.size.y - 0.05, 0.04, 0xb7bbbd)
	box(door.position.x - 0.1, door.end.y, 0.0, door.size.x + 0.2, 0.3, 0.16, 0x9a9d9f)
	box(-0.02, 2.62, -0.003, ln + 0.04, 0.1, 0.033, RED)               # the red line round it
	_coping(ln, SHOP_H)
	# to the forecourt: the side door under its red awning, a window, the board of the farmers' diesel
	ln = face(p_e, p_c)
	var sd := Rect2(0.6, 0.0, 0.95, 2.15)
	var sw := Rect2(2.4, 1.0, 1.4, 1.2)
	masonry(0.0, ln, g, SHOP_H, [sd, sw], [], "blanco", "blanco")
	_foot(0.0, ln, [sd, sw], RED, 0.9)
	_door_leaf(sd, 0x6e7276, true)
	window(sw, 0xd8d8d4, 0x1f2a33, 1)
	grille(sw, 0.12)
	box(-0.02, 2.62, 0.0, ln + 0.04, 0.1, 0.03, RED)
	_toldo(Rect2(sd.position.x - 0.25, 2.3, sd.size.x + 0.5, 0.0))
	box(ln - 1.25, 0.95, 0.0, 1.05, 1.3, 0.04, RED)                    # the red board, white words
	_sign("GASÓLEO B", Vector3(ln - 0.725, 1.85, 0.045), 30, 0xffffff, 0.0034)
	_sign("AGRÍCOLA Y", Vector3(ln - 0.725, 1.55, 0.045), 26, 0xffffff, 0.0034)
	_sign("CALEFACCIÓN", Vector3(ln - 0.725, 1.27, 0.045), 26, 0xffffff, 0.0034)
	_coping(ln, SHOP_H)
	# its side in the car wash's first bay (the bay's wall), and its end to the lane behind with a back door
	ln = face(p_f, p_e)
	masonry(0.0, ln, g, SHOP_H, [], [], "blanco", "blanco")
	_foot(0.0, ln, [], BLUE, 0.9)
	_coping(ln, SHOP_H)
	ln = face(p_g, p_f)
	var bd := Rect2(0.9, 0.0, 0.95, 2.1)
	masonry(0.0, ln, g, SHOP_H, [bd], [], "blanco", "blanco")
	_foot(0.0, ln, [bd], RED, 0.9)
	_door_leaf(bd, 0x6e7276)
	box(ln - 1.1, 2.2, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)                # an air unit
	_coping(ln, SHOP_H)
	home()
	_flat_top(ring, SHOP_H)
	_prism(ring, g, SHOP_H)
	# the sun panels on its roof: three in a row, tipped to the south, their tank behind
	var mid := Vector2.ZERO
	for rq: Vector2 in ring:
		mid += rq / ring.size()
	for j in range(3):
		var px := mid.x - 2.0 + j * 1.35
		var pz := mid.y - 0.4
		var y0 := SHOP_H - 0.25
		var lo := Vector3(px, y0 + 0.35, pz + 0.55)
		var hi := Vector3(px, y0 + 1.15, pz - 0.55)
		quad(lo, lo + Vector3(1.2, 0, 0), hi + Vector3(1.2, 0, 0), hi, "solar", Vector3(0, 0.81, 0.59))
		bar(Vector3(px + 0.1, y0, pz + 0.55), Vector3(px + 0.1, y0 + 0.34, pz + 0.55), 0.04, 0.04, STEEL)
		bar(Vector3(px + 1.1, y0, pz + 0.55), Vector3(px + 1.1, y0 + 0.34, pz + 0.55), 0.04, 0.04, STEEL)
		bar(Vector3(px + 0.1, y0, pz - 0.55), Vector3(px + 0.1, y0 + 1.14, pz - 0.55), 0.04, 0.04, STEEL)
		bar(Vector3(px + 1.1, y0, pz - 0.55), Vector3(px + 1.1, y0 + 1.14, pz - 0.55), 0.04, 0.04, STEEL)
	bar(Vector3(mid.x - 1.9, SHOP_H - 0.25 + 1.3, mid.y - 1.05), Vector3(mid.x + 1.9, SHOP_H - 0.25 + 1.3, mid.y - 1.05), 0.38, 0.38, 0xd9dcde)    # the tank
	for q: Vector2 in ring:
		feet.append(spot(q.x, q.y))

## a window's grey frame in its hole
func _frame_hole(r: Rect2) -> void:
	for q: Array in [[r.position.x, r.position.y, 0.06, r.size.y], [r.end.x - 0.06, r.position.y, 0.06, r.size.y], [r.position.x, r.end.y - 0.06, r.size.x, 0.06], [r.position.x, r.position.y, r.size.x, 0.06]]:
		box(q[0], q[1], -DEEP + 0.04, q[2], q[3], 0.06, 0xb7bbbd)

## a red awning over a door: sloping out 0.7 m, its valance
func _toldo(r: Rect2) -> void:
	var y := r.position.y
	quad(Vector3(r.position.x, y + 0.55, 0.02), Vector3(r.end.x, y + 0.55, 0.02), Vector3(r.end.x, y, 0.72), Vector3(r.position.x, y, 0.72), RED, Vector3(0, 0.79, 0.62))
	quad(Vector3(r.position.x, y + 0.55, 0.02), Vector3(r.end.x, y + 0.55, 0.02), Vector3(r.end.x, y, 0.72), Vector3(r.position.x, y, 0.72), 0xa81c22, Vector3(0, -0.79, -0.62))
	box(r.position.x, y - 0.2, 0.71, r.size.x, 0.2, 0.012, RED)
	for x: float in [r.position.x, r.end.x - 0.012]:
		tri(Vector3(x, y + 0.55, 0.02), Vector3(x, y, 0.72), Vector3(x, y - 0.2, 0.72), RED, Vector3(1, 0, 0) if x > r.position.x else Vector3(-1, 0, 0))

# ---------------- the car wash (part 3) ----------------
func _lavado() -> void:
	var ln := _to_frame(LH).x               # its front along x (z 0), its back at WASH_D
	var g := _low([Vector2(0.0, 0.0), Vector2(ln, 0.0), Vector2(0.0, WASH_D), Vector2(ln, WASH_D)])
	var pad := 0.05
	var bw := ln / 3.0
	# the bays' floor, a drain down each
	box(0.12, g, 0.0, ln - 0.12, pad - g, WASH_D, "isla")
	solid(Vector3(ln / 2.0, (g + pad) / 2.0, WASH_D / 2.0), Vector3(ln, pad - g, WASH_D))
	for b0 in range(3):
		var dx := (b0 + 0.5) * bw
		box(dx - 0.15, pad - 0.003, 0.8, 0.3, 0.009, WASH_D - 1.4, 0x3a3c3e)
	# the closed back: white panels on a blue foot (seen from the bays)
	box(0.12, pad, WASH_D - 0.14, ln - 0.12, WASH_H - pad, 0.14, "panel")
	box(0.123, pad - 0.003, WASH_D - 0.152, ln - 0.126, 0.903, 0.015, BLUE)    # (3 mm into the floor, the panels and the last partition)
	solid(Vector3(ln / 2.0 + 0.06, WASH_H / 2.0, WASH_D - 0.07), Vector3(ln - 0.12, WASH_H, 0.14))
	# the panels between the bays and at the north end, low at their mouths
	for b1 in range(1, 4):
		var x0 := b1 * bw - (0.07 if b1 < 3 else 0.14)
		box(x0, pad, 1.0, 0.14, 2.6 - pad, WASH_D - 1.14, "panel")
		box(x0 - 0.006, pad - 0.003, 0.994, 0.152, 0.603, WASH_D - 1.14, BLUE)
		solid(Vector3(x0 + 0.07, 1.3, (1.0 + WASH_D - 0.14) / 2.0), Vector3(0.14, 2.6, WASH_D - 1.14))
	box(ln - 0.14, 2.6, 1.0, 0.14, WASH_H - 2.6, WASH_D - 1.14, "panel")
	# the posts at the front, the roof, its fascia round three sides
	for b2 in range(4):
		var px := clampf(b2 * bw, 0.205, ln - 0.205)     # (5 mm in from the floor's ends)
		box(px - 0.08, g, 0.12, 0.16, WASH_H - g, 0.16, STEEL)
		solid(Vector3(px, (g + WASH_H) / 2.0, 0.2), Vector3(0.16, WASH_H - g, 0.16))
		feet.append(spot(px, 0.2))
	var top := WASH_H + WASH_F
	_ceiling([Vector2(0.0, 0.0), Vector2(ln - 0.12, 0.0), Vector2(ln - 0.12, WASH_D), Vector2(0.0, WASH_D)], WASH_H, "techo")    # (up to the north fascia)
	flat(ccw([Vector2(0.0, 0.0), Vector2(ln, 0.0), Vector2(ln, WASH_D), Vector2(0.0, WASH_D)]), top - 0.15, "chapa")
	box(0.0, WASH_H, -0.12, ln, WASH_F, 0.12, BLUE)                    # the front...
	box(ln - 0.12, WASH_H, 0.0, 0.12, WASH_F, WASH_D, BLUE)            # ...the north end...
	box(0.0, WASH_H, WASH_D, ln, WASH_F, 0.12, BLUE)                    # ...the back
	box(-0.01, WASH_H + 0.02, -0.132, ln + 0.02, 0.08, 0.012, WHITE)
	solid(Vector3(ln / 2.0, WASH_H + WASH_F / 2.0, WASH_D / 2.0), Vector3(ln, WASH_F, WASH_D))
	# the words on the front: «SURTIDOR 2» on a red board over the bay by the shop, «AUTOLAVADO» over the other two
	face(Vector2(ln, -0.12), Vector2(0.0, -0.12))
	box(ln - bw + 0.1, WASH_H + 0.16, 0.0, bw - 0.2, 0.52, 0.012, RED)
	_sign("SURTIDOR 2", Vector3(ln - bw / 2.0, WASH_H + WASH_F / 2.0, 0.016), 72, 0xffffff, 0.0058)
	_sign("AUTOLAVADO", Vector3(bw, WASH_H + WASH_F / 2.0, 0.016), 96, 0xffffff, 0.0064)
	home()
	# the two washing bays (1, 2): the coin box at the mouth of each, the lance's boom over it
	for i in range(1, 3):
		var xb := i * bw + 0.2
		box(xb, pad, 0.45, 0.42, 1.55, 0.55, 0x2a63b5)
		box(xb + 0.42, pad + 0.9, 0.48, 0.012, 0.45, 0.5, 0xe8e8e4)
		box(xb + 0.42, pad + 0.55, 0.6, 0.012, 0.25, 0.25, RED)
		solid(Vector3(xb + 0.21, 0.8, 0.725), Vector3(0.42, 1.55, 0.55))
		var xm := (i + 0.5) * bw
		bar(Vector3(xm, WASH_H - 0.05, 1.2), Vector3(xm, WASH_H - 0.05, WASH_D - 1.0), 0.08, 0.08, STEEL)
		bar(Vector3(xm, WASH_H - 0.1, 2.6), Vector3(xm + 0.2, 1.2, 2.2), 0.03, 0.03, 0x161616)
		bays += 1
	# the first bay, by the shop: a pump on its little island
	var ix := bw / 2.0 + 0.3
	box(ix - 0.6, pad, 1.9, 1.2, 0.15, 2.3, "isla")
	box(ix - 0.6, pad, 1.6, 1.2, 0.15, 0.3, 0xe2b81f)
	solid(Vector3(ix, pad + 0.075, 2.9), Vector3(1.2, 0.15, 2.6))
	face(Vector2(ix, 4.2), Vector2(ix, 0.0))                 # (the island's frame: x along it, toward the front)
	_surtidor(1.6, pad + 0.15)
	home()
	solid(Vector3(ix, pad + 0.15 + 1.06, 2.6), Vector3(0.56, 2.12, 1.1))
	bays += 1
	for fq: Vector2 in [Vector2(0.0, WASH_D), Vector2(ln, WASH_D), Vector2(ln, 0.0)]:
		feet.append(spot(fq.x, fq.y))

# ---------------- the shelter (part 4) ----------------
func _aspiradores() -> void:
	var ln := _to_frame(AK).x               # along the lane (x), open to it (z 0), its back at SHED_D
	var g := _low([Vector2(0.0, 0.0), Vector2(ln, 0.0), Vector2(0.0, SHED_D), Vector2(ln, SHED_D)])
	var back := SHED_D - 0.28                # (its back wall stands off the nave's wall behind it)
	# the back wall: white on a blue foot, seen from the lane
	face(Vector2(0.0, back), Vector2(ln, back))
	box(0.0, g, -0.16, ln, SHED_BACK - g, 0.16, "blanco")
	box(0.0, g, -0.172, ln, 0.9 - g, 0.012, BLUE)
	home()
	solid(Vector3(ln / 2.0, (g + SHED_BACK) / 2.0, back - 0.08), Vector3(ln, SHED_BACK - g, 0.16))
	# the posts along the front, the roof sloping back, its blue fascia
	var n := 5
	for p0 in range(n + 1):
		var px := clampf(ln * p0 / n, 0.15, ln - 0.15)
		box(px - 0.08, g, 0.17, 0.16, SHED_FRONT - 0.07 - g, 0.16, STEEL)
		solid(Vector3(px, (g + SHED_FRONT) / 2.0, 0.25), Vector3(0.16, SHED_FRONT - g, 0.16))
		feet.append(spot(px, 0.25))
	var a := Vector3(0.0, SHED_FRONT, -0.1)
	var b := Vector3(ln, SHED_FRONT, -0.1)
	var c := Vector3(ln, SHED_BACK + 0.02, back)
	var d := Vector3(0.0, SHED_BACK + 0.02, back)
	roof([a, b, c, d], "chapa")
	var dn := (b - a).cross(d - a).normalized()
	if dn.y > 0.0:
		dn = -dn
	quad(a + Vector3(0, -0.03, 0), b + Vector3(0, -0.03, 0), c + Vector3(0, -0.03, 0), d + Vector3(0, -0.03, 0), "techo", dn)
	box(0.0, SHED_FRONT - 0.35, -0.22, ln, 0.4, 0.12, BLUE)
	box(-0.01, SHED_FRONT - 0.3, -0.232, ln + 0.02, 0.08, 0.012, WHITE)
	# the vacuum posts, one in each bay against the back, a hose hung on each; the bays' lines on the floor
	for v0 in range(n):
		var vx := ln * (v0 + 0.5) / n - 0.8
		box(vx - 0.2, g, back - 0.6, 0.4, 1.6 - g, 0.4, BLUE)
		box(vx - 0.21, 1.6, back - 0.61, 0.42, 0.18, 0.42, 0xe2b81f)
		box(vx - 0.12, 1.0, back - 0.612, 0.24, 0.3, 0.012, 0xe8e8e4)
		bar(Vector3(vx, 1.55, back - 0.62), Vector3(vx + 0.35, 0.9, back - 0.95), 0.06, 0.06, 0x161616)
		bar(Vector3(vx + 0.35, 0.9, back - 0.95), Vector3(vx + 0.45, 0.3, back - 0.85), 0.06, 0.06, 0x161616)
		solid(Vector3(vx, (g + 1.78) / 2.0, back - 0.4), Vector3(0.4, 1.78 - g, 0.4))
		feet.append(spot(vx, back - 0.4))
		vacuums += 1
	for l0 in range(1, n):
		var x := ln * l0 / n
		var w0 := _w4(Vector2(x - 0.05, 0.4))
		var w1 := _w4(Vector2(x + 0.05, 0.4))
		var w2 := _w4(Vector2(x + 0.05, back - 1.0))
		var w3 := _w4(Vector2(x - 0.05, back - 1.0))
		_lay_map(ccw([w0, w1, w2, w3]), LIFT + 0.006, WHITE)
	home()
	_azafran(Vector2(ln - 0.45, back - 0.4))

## A saffron flower in a little clay pot at the far end of the shelter, against its back wall past the last vacuum post
## (the user, 8 Dec 2026: «Con azafrán propuesto», to Pretil's proposal). The flower is the game's to take away; the
## pot stays.
func _azafran(at: Vector2) -> void:
	var g: float = ground(at.x, at.y) + 0.02
	drum(Vector3(at.x, g, at.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(at.x, g + 0.15, at.y), 0.12, 0.12, 0.022, 0x5a3a26, 10)      # (the earth: 12 mm over the pot's own top)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, g + 0.12, at.y)
	add_child(flower)
	saffron_spot = spot(at.x, at.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "autolavado", "hidden": true})      # (hidden: Sistemas keeps count of these)

## a spot of the shelter's frame on the map
func _w4(q: Vector2) -> Vector2:
	var p := transform * Vector3(q.x, 0.0, q.y)
	return Vector2(p.x, p.z)

# ---------------- the forecourt ----------------
func _suelo() -> void:
	var cutters: Array = _caps((CB + TF) / 2.0, 90.0)
	# the shop and the car wash stand on their own floors
	cutters.append(ccw([CD, CC, TE, TF, TG]))
	cutters.append(ccw([TE, LH, LI, TF]))
	for p: PackedVector2Array in _minus([ccw(YARD)], cutters):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)

## Where a car stops to fill its tank at this station's pumps (Sistemas's tank, 0.4.3; the user, 8 Dec 2026: «un cilindro
## de objetivo... más pequeño y al lado de los surtidores»): one {"p": the stopped car's middle on the map, beside an
## island, "key": the precios.gd key of the station's unleaded 95} per island. Only the piece that built the pumps
## answers; the others give none. Sistemas's props.gd puts the small cylinder there.
func surtidores() -> Array:
	var out: Array = []
	if parts_built.has("marquesina") and pumps > 0:            # (on the road's side of the island, between its pumps)
		out.append({"p": _w(Vector2((float(PUMPS[0]) + float(PUMPS[1])) / 2.0, ISLE_Z - 1.9)), "key": "lavado_sp95"})
	if parts_built.has("lavado") and pumps > 0:                # (the car wash's first bay, by the shop: beside its little island)
		var su := (LH - TE).normalized()
		var sbw := TE.distance_to(LH) / 3.0
		var sq := Vector2((0.12 + sbw / 2.0 + 0.3 - 0.6) / 2.0, 2.7)
		out.append({"p": TE + su * sq.x + Vector2(-su.y, su.x) * sq.y, "key": "lavado_sp95"})
	return out

## Keep the pump providers in scene order across arrivals and changes of town.
func _enter_tree() -> void:
	if not is_in_group(&"matritellus_fuel_stations"):
		add_to_group(&"matritellus_fuel_stations")
