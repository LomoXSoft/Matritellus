extends "res://scripts/parcela.gd"
## The petrol station on the Carretera de Villacañas by the roundabout of the Carretera Antigua (Catastro 4800011,
## "Av. Europa"; the user, 8 Dec 2026: «Vamos con ellas»; Texturas's brief and Street View 2024, Pretil's notes
## gasolineras_antigua/). By hand; no brand anywhere. Catastro's two parts:
##   - part 1 (no floors): the canopy, set back behind a wide forecourt to the road, against the car parts shop behind
##     it (Texturas's atr_0013): a red fascia with a white line at its foot, a white ceiling with its lights, two islands
##     across it, each with two red columns and a pump; the self-service till at its front;
##   - part 2: the shop at its north-east end, white, taller than the canopy and banded red along its top: a grey
##     shutter and the glass door to the road under a band of dark glass, the shop's window and door under the canopy;
##   - the tall red mast in front of the shop with its «24 H» box at the top, the prices' post at the canopy's south-west
##     end, the old tree in its raised bed of kerbstones by the road, the forecourt of concrete.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4800011VJ5740S"

# the frame of it all: the canopy's east corner on its front, along the front to the south-west (x), into the plot (z)
const O := Vector2(585.06, -820.83)
const U := Vector2(-0.7455, 0.6669)
# Catastro's parts (in the frame)
const CANOPY := [Vector2(0.0, 0.0), Vector2(14.51, 0.0), Vector2(14.59, 9.98), Vector2(0.08, 10.06)]
const SHOP := [Vector2(0.0, 0.0), Vector2(-5.93, 0.0), Vector2(-5.86, 10.09), Vector2(0.08, 10.06)]
const UNDER := 5.0                  # the canopy's ceiling...
const FASCIA := 1.1                 # ...and its fascia over it
const ISLES := [4.6, 10.0]          # the islands across the canopy (x), from z ISLE_Z0 to ISLE_Z1
const ISLE_Z0 := 2.2
const ISLE_Z1 := 7.6
const COLS := [2.75, 7.05]
const PUMP_Z := 4.9
const SHOP_H := 6.0
const MAST := Vector2(-0.9, -1.6)   # the red mast
const MAST_H := 16.0
const TOTEM := Vector2(16.0, -1.2)  # the prices' post
const BED := Rect2(-4.6, -10.4, 3.8, 3.8)   # the tree's raised bed (x, z)
# the forecourt (in the frame): from the road's middle to the canopy's back, past it to the south-west only by the road
const YARD := [Vector2(-6.0, -20.0), Vector2(17.5, -20.0), Vector2(17.5, 5.0), Vector2(14.6, 5.0), Vector2(14.6, 9.9), Vector2(-6.0, 9.9)]
const LIFT := 0.015

const NAME := "ALI-OLI"             # the user, 8 Dec 2026: «Podriamos llamarlas Ali-Oli» (this one and autolavado.gd)
const RED := 0xc8232b
const LED_RED := 0xff3a22           # the prices: red figures on black screens (the user, same day)
const WHITE := 0xf2f1ec
const GREY_FOOT := 0x8e8f8c

var parts_built: Array = []         # (self-test)
var pumps := 0
var columns := 0
var canopy_tops: Array = []         # [spot, height of its deck over the floor] (self-test)
var tablero = null                  # the prices that change each day (precios.gd), on the mast's piece

## builds the station's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("gasolinera_europa.gd: the map still has Catastro's box on the station by the roundabout (rebake with GASEUR_RC)")
		return []
	var out: Array = []
	for k: String in ["marquesina", "tienda", "suelo"]:
		var s = load("res://scripts/gasolinera_europa.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the shop (a roof of the old bake there)
static func _generic_here() -> bool:
	var probe := _w(Vector2(-3.0, 5.0))
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

## a spot of the frame on the map
static func _w(q: Vector2) -> Vector2:
	return O + U * q.x + Vector2(-U.y, U.x) * q.y

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.965, 0.95)), 0.12)
		"techo":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.94)), 0.3)
		"isla":
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"azotea":
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		"persiana":         # the shutter's grey slats
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.55, 0.57, 0.58)
			pm.roughness = 0.5
			pm.metallic = 0.3
			m = pm
		"hoja":
			m = W._tmat(0x5f8a3e, "leaf", 1.5)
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
	name = "GasolineraEuropa_" + k
	var pts: Array = []
	for q: Vector2 in CANOPY + SHOP:
		pts.append(_w(q))
	_frame(O, U, _mean_ground(pts))
	W.add_child(self)
	match k:
		"marquesina":
			_marquesina()
			_mastil()
			_totem()
		"tienda":
			_tienda()
		"suelo":
			_suelo()
			_parterre()
	home()
	_commit()
	parts_built.append(k)
	fits = true

## the grey foot along a face, cut round the holes that reach it
func _foot(x0: float, x1: float, holes: Array) -> void:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < 0.4:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, 0.4, 0.4, GREY_FOOT, 0.03, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, 0.4, 0.4, GREY_FOOT, 0.03, -1.5)

## a flat ceiling seen from under it
func _ceiling(pts: Array, y: float, key) -> void:
	var p := ccw(pts)
	var idx := Geometry2D.triangulate_polygon(p)
	for t in range(0, idx.size(), 3):
		tri(Vector3(p[idx[t]].x, y, p[idx[t]].y), Vector3(p[idx[t + 1]].x, y, p[idx[t + 1]].y), Vector3(p[idx[t + 2]].x, y, p[idx[t + 2]].y), key, Vector3.DOWN)

# ---------------- the canopy (part 1) ----------------
func _marquesina() -> void:
	# its deck: Catastro's outline, 12 cm off the shop's wall and 16 cm off the car parts shop behind it
	var deck: Array = offset_ring(CANOPY, [0.0, 0.0, -0.16, -0.12])
	var top := UNDER + FASCIA
	var n := deck.size()
	for i in range(n):
		var p0: Vector2 = deck[i]
		var p1: Vector2 = deck[(i + 1) % n]
		var ln := face(p1, p0)               # (the outline turns from x to z: p1 to p0 is seen from outside)
		box(0.0, UNDER, -0.12, ln, FASCIA, 0.12, RED)
		box(-0.01, UNDER + 0.06, -0.002, ln + 0.02, 0.12, 0.012, WHITE)
		if i == 0 or i == 1:                 # to the road and to the roundabout: its name (the user, 8 Dec 2026: «Ali-Oli»)
			_sign(NAME, Vector3(ln / 2.0, UNDER + 0.6, 0.016), 130, 0xffffff, 0.0062)
		home()
	var inner: Array = offset_ring(deck, [-0.12, -0.12, -0.12, -0.12])
	_ceiling(inner, UNDER + 0.05, "techo")
	flat(ccw(inner), top - 0.2, 0x9fa3a5)
	for lx: float in [2.0, 4.6, 7.3, 10.0, 12.6]:
		for lz: float in [1.6, 4.9, 8.2]:
			quad(Vector3(lx - 0.3, UNDER + 0.04, lz - 0.3), Vector3(lx + 0.3, UNDER + 0.04, lz - 0.3), Vector3(lx + 0.3, UNDER + 0.04, lz + 0.3), Vector3(lx - 0.3, UNDER + 0.04, lz + 0.3), "foco", Vector3.DOWN)
	_prism(deck, UNDER, top)
	canopy_tops.append([spot(7.3, 5.0), top])
	# the islands across it (each in a frame of its own: x along it, toward the road; z across it)
	for ix: float in ISLES:
		var g := _low([Vector2(ix - 0.65, ISLE_Z0), Vector2(ix + 0.65, ISLE_Z0), Vector2(ix - 0.65, ISLE_Z1), Vector2(ix + 0.65, ISLE_Z1)])
		var ih := 0.17
		face(Vector2(ix, ISLE_Z1), Vector2(ix, ISLE_Z0))
		var il := ISLE_Z1 - ISLE_Z0
		box(0.4, g, -0.65, il - 0.8, ih - g, 1.3, "isla")
		box(0.0, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
		box(il - 0.4, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
		for cz: float in COLS:
			var cx := ISLE_Z1 - cz
			box(cx - 0.24, ih + 0.45, -0.24, 0.48, UNDER + 0.05 - ih - 0.45, 0.48, RED)
			box(cx - 0.28, ih, -0.28, 0.56, 0.45, 0.56, 0xd9dcde)
			columns += 1
		_surtidor(ISLE_Z1 - PUMP_Z, ih)
		drum(Vector3(3.95, ih, 0.0), 0.2, 0.22, 0.75, 0x3d5d3a, 10)      # (the bin, between the pump and a column)
		home()
		solid(Vector3(ix, (g + ih) / 2.0, (ISLE_Z0 + ISLE_Z1) / 2.0), Vector3(1.3, ih - g, il))
		for sz: float in COLS:
			solid(Vector3(ix, (ih + UNDER) / 2.0, sz), Vector3(0.48, UNDER - ih, 0.48))
			feet.append(spot(ix, sz))
		solid(Vector3(ix, ih + 1.06, PUMP_Z), Vector3(0.56, 2.12, 1.1))
		feet.append(spot(ix, PUMP_Z))
	# the self-service till at the front, by the second island: a red cabinet, its screen and slot to the road
	var tx := float(ISLES[1]) + 2.4
	box(tx - 0.45, -0.2, 0.9, 0.9, 1.95, 0.55, RED)
	box(tx - 0.3, 1.05, 0.888, 0.6, 0.45, 0.012, "pantalla")
	box(tx - 0.3, 0.6, 0.888, 0.6, 0.3, 0.012, 0x1d1f21)
	box(tx - 0.47, 1.75, 0.86, 0.94, 0.12, 0.62, 0xa81c22)
	solid(Vector3(tx, 0.88, 1.175), Vector3(0.9, 1.75, 0.55))
	feet.append(spot(tx, 1.175))
	# the air and water post at the canopy's south-west end
	box(13.6, -0.2, 8.6, 0.4, 1.6, 0.3, 0x2a63b5)
	box(13.64, 1.0, 8.588, 0.32, 0.25, 0.012, 0xe8e8e4)
	solid(Vector3(13.8, 0.7, 8.75), Vector3(0.4, 1.4, 0.3))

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

## the tall red mast: its tube, the rings round it, the ladder up its back, the platform and the «24 H» box on top
func _mastil() -> void:
	var g := _low([MAST + Vector2(-0.5, -0.5), MAST + Vector2(0.5, 0.5), MAST + Vector2(-0.5, 0.5), MAST + Vector2(0.5, -0.5)])
	box(MAST.x - 0.55, g, MAST.y - 0.55, 1.1, 0.18 - g, 1.1, 0xa8a5a0)          # its concrete foot
	drum(Vector3(MAST.x, 0.18, MAST.y), 0.3, 0.22, MAST_H - 0.18, RED, 14)
	for k in range(1, 4):
		var ry := 0.18 + (MAST_H - 0.18) * k / 4.0
		var rr := 0.3 - 0.08 * k / 4.0 + 0.025
		drum(Vector3(MAST.x, ry - 0.06, MAST.y), rr, rr, 0.12, 0xa81c22, 14)
	# the ladder on its back (the side away from the road)
	var lz := MAST.y + 0.36
	for sx: float in [-0.2, 0.2]:
		bar(Vector3(MAST.x + sx, 2.5, lz), Vector3(MAST.x + sx, MAST_H - 0.4, lz), 0.04, 0.04, 0x8f9294)
	var y := 2.8
	while y < MAST_H - 0.6:
		box(MAST.x - 0.2, y, lz - 0.015, 0.4, 0.03, 0.03, 0x8f9294)
		y += 0.4
	box(MAST.x - 0.06, 2.5, MAST.y + 0.22, 0.12, 0.06, 0.14, 0x8f9294)        # (its stays to the tube)
	box(MAST.x - 0.06, MAST_H - 0.5, MAST.y + 0.22, 0.12, 0.06, 0.14, 0x8f9294)
	# the platform and the box: red, «24 H» in white to the road and away from it
	box(MAST.x - 0.8, MAST_H, MAST.y - 0.8, 1.6, 0.08, 1.6, 0x6e7276)
	for q: Vector2 in [Vector2(-0.8, -0.8), Vector2(0.75, -0.8), Vector2(-0.8, 0.75), Vector2(0.75, 0.75)]:
		box(MAST.x + q.x, MAST_H + 0.08, MAST.y + q.y, 0.05, 0.9, 0.05, 0x6e7276)
	# the box on top shows the name and the prices, to the road and away from it: each fuel's name on a white plate and
	# its price in red on a black screen, a new one each day (precios.gd; the user, 8 Dec 2026: «que el cartel alto
	# muestre el precio (como la otra gasolinera), pero está en pantalla negra y números rojos»)
	var by := MAST_H + 1.1
	var bh := 3.7
	drum(Vector3(MAST.x, MAST_H + 0.08, MAST.y), 0.15, 0.15, by - MAST_H - 0.08, RED, 10)
	box(MAST.x - 1.3, by, MAST.y - 0.3, 2.6, bh, 0.6, RED)
	box(MAST.x - 1.31, by - 0.057, MAST.y - 0.31, 2.62, 0.06, 0.62, WHITE)
	box(MAST.x - 1.31, by + bh - 0.003, MAST.y - 0.31, 2.62, 0.06, 0.62, WHITE)
	if tablero == null:
		tablero = load("res://scripts/precios.gd").new()
		tablero.game = W.get_parent()
		add_child(tablero)
	for mf: Array in [[Vector2(MAST.x - 1.3, MAST.y - 0.3), Vector2(MAST.x + 1.3, MAST.y - 0.3)], [Vector2(MAST.x + 1.3, MAST.y + 0.3), Vector2(MAST.x - 1.3, MAST.y + 0.3)]]:
		face(mf[0], mf[1])                  # (its z runs into the box: what stands before a face is at z < 0)
		_sign(NAME, Vector3(1.3, by + 3.2, -0.006), 100, 0xffffff, 0.0055, true)
		var mrows: Array = [["GASÓLEO A", "europa_gasoleo_a"], ["SIN PLOMO 95", "europa_sp95"]]
		for r0 in range(mrows.size()):
			var top_y := by + 2.75 - r0 * 1.3
			box(0.15, top_y - 0.3, -0.012, 2.3, 0.3, 0.015, WHITE)
			_sign(String(mrows[r0][0]), Vector3(1.3, top_y - 0.15, -0.018), 44, 0x1d1d1d, 0.004, true)
			box(0.15, top_y - 1.2, -0.012, 2.3, 0.85, 0.015, "led")
			tablero.add(_sign("1.000", Vector3(1.3, top_y - 0.775, -0.018), 120, LED_RED, 0.006, true, _cifras()), String(mrows[r0][1]))
	home()
	solid(Vector3(MAST.x, MAST_H / 2.0, MAST.y), Vector3(0.6, MAST_H, 0.6))
	feet.append(spot(MAST.x, MAST.y))
	if W.get("sin_muebles") != null:
		var c := _w(MAST)
		W.sin_muebles.append(Rect2(c - Vector2(1.5, 1.5), Vector2(3.0, 3.0)))

## the prices' post at the canopy's south-west end, its two faces up and down the road
func _totem() -> void:
	var tw := 1.2
	var td := 0.36
	var th := 4.4
	var g := _low([TOTEM + Vector2(-0.4, -0.7), TOTEM + Vector2(0.4, 0.7), TOTEM + Vector2(-0.4, 0.7), TOTEM + Vector2(0.4, -0.7)])
	_xf = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(TOTEM.x, 0.0, TOTEM.y))
	box(-0.7, g, -0.4, 1.4, 0.12 - g, 0.8, 0xa8a5a0)
	box(-tw / 2.0, 0.12, -td / 2.0, tw, th - 0.12, td, RED)
	box(-tw / 2.0 - 0.01, th, -td / 2.0 - 0.01, tw + 0.02, 0.05, td + 0.02, 0xa81c22)
	var rows: Array = [["GASÓLEO A", "europa_gasoleo_a"], ["SIN PLOMO 95", "europa_sp95"]]      # (the mast's own prices, the same each day)
	if tablero == null:
		tablero = load("res://scripts/precios.gd").new()
		tablero.game = W.get_parent()
		add_child(tablero)
	for s: float in [1.0, -1.0]:
		var keep := _xf
		_xf = _xf * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO)
		var z := td / 2.0 + 0.006
		for i in range(rows.size()):
			var y1 := th - 0.3 - i * 1.15
			quad(Vector3(-tw / 2.0 + 0.08, y1 - 0.3, z), Vector3(tw / 2.0 - 0.08, y1 - 0.3, z), Vector3(tw / 2.0 - 0.08, y1, z), Vector3(-tw / 2.0 + 0.08, y1, z), WHITE, Vector3.BACK)
			_sign(rows[i][0], Vector3(0.0, y1 - 0.15, z + 0.004), 38, 0x1d1d1d, 0.0028)
			quad(Vector3(-tw / 2.0 + 0.08, y1 - 0.95, z), Vector3(tw / 2.0 - 0.08, y1 - 0.95, z), Vector3(tw / 2.0 - 0.08, y1 - 0.36, z), Vector3(-tw / 2.0 + 0.08, y1 - 0.36, z), "led", Vector3.BACK)
			tablero.add(_sign("1.000", Vector3(0.0, y1 - 0.655, z + 0.004), 72, LED_RED, 0.004, false, _cifras()), String(rows[i][1]))
		_sign("AUTOSERVICIO", Vector3(0.0, 1.2, z + 0.004), 40, WHITE, 0.0028)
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

# ---------------- the shop (part 2) ----------------
func _tienda() -> void:
	# its walls: off the workshop's wall to the north-east and the car parts shop's behind by 12 cm
	var ring: Array = offset_ring(SHOP, [0.0, -0.12, -0.12, 0.0])
	var g := _low(ring)
	var r0: Vector2 = ring[0]
	var r1: Vector2 = ring[1]
	var r2: Vector2 = ring[2]
	var r3: Vector2 = ring[3]
	# to the road: the grey shutter and the glass door under the band of dark glass, red along its top
	var ln := face(r0, r1)
	var shut := Rect2(0.5, 0.0, 3.1, 3.2)
	var door := Rect2(4.2, 0.0, 1.2, 2.5)
	var band := Rect2(0.4, 3.7, ln - 0.8, 1.45)
	masonry(0.0, ln, g, SHOP_H, [shut, door, band], [], "blanco", "blanco")
	_foot(0.0, ln, [shut, door])
	box(shut.position.x, 0.02, -DEEP + 0.02, shut.size.x, shut.size.y - 0.02, 0.04, "persiana")
	var sy := 0.25
	while sy < shut.size.y - 0.1:
		box(shut.position.x, sy, -DEEP + 0.06, shut.size.x, 0.025, 0.012, 0x7b7f82)
		sy += 0.25
	box(shut.position.x - 0.08, shut.end.y, 0.0, shut.size.x + 0.16, 0.32, 0.2, 0x8f9294)        # its box
	_door_leaf(door, 0x6e7276, true)
	box(band.position.x + 0.02, band.position.y + 0.02, -DEEP + 0.01, band.size.x - 0.04, band.size.y - 0.04, 0.03, "vidrio")
	for k in range(4):
		var mx := band.position.x + band.size.x * k / 3.0 - (0.06 if k == 3 else 0.0)
		box(mx, band.position.y, -DEEP + 0.04, 0.06, band.size.y, 0.06, 0x2b2d2f)
	box(band.position.x, band.position.y, -DEEP + 0.04, band.size.x, 0.06, 0.06, 0x2b2d2f)
	box(band.position.x, band.end.y - 0.06, -DEEP + 0.04, band.size.x, 0.06, 0.06, 0x2b2d2f)
	box(-0.02, SHOP_H - 0.6, 0.0, ln + 0.04, 0.6, 0.04, RED)
	box(ln - 0.9, 2.2, 0.0, 0.55, 0.5, 0.26, 0xe9e9e4)                          # an air unit
	# under the canopy: the shop's window and door, «TIENDA» over the door
	ln = face(r3, r0)
	var win := Rect2(1.2, 0.8, 3.6, 1.7)
	var sd := Rect2(6.3, 0.0, 1.6, 2.4)
	masonry(0.0, ln, g, SHOP_H, [win, sd], [], "blanco", "blanco")
	_foot(0.0, ln, [win, sd])
	box(win.position.x + 0.02, win.position.y + 0.02, -DEEP + 0.01, win.size.x - 0.04, win.size.y - 0.04, 0.03, "vidrio")
	for q: Array in [[win.position.x, win.position.y, 0.06, win.size.y], [win.end.x - 0.06, win.position.y, 0.06, win.size.y], [win.position.x, win.end.y - 0.06, win.size.x, 0.06], [win.position.x, win.position.y, win.size.x, 0.06], [win.position.x + win.size.x / 2.0 - 0.03, win.position.y, 0.06, win.size.y]]:
		box(q[0], q[1], -DEEP + 0.04, q[2], q[3], 0.06, 0xb7bbbd)
	for j in range(2):
		var lx := sd.position.x + 0.03 + j * (sd.size.x - 0.06) / 2.0
		var lw := (sd.size.x - 0.06) / 2.0
		box(lx, 0.02, -DEEP + 0.02, lw, sd.size.y - 0.05, 0.03, "vidrio")
		box(lx, 0.02, -DEEP + 0.05, 0.05, sd.size.y - 0.05, 0.04, 0xb7bbbd)
		box(lx + lw - 0.05, 0.02, -DEEP + 0.05, 0.05, sd.size.y - 0.05, 0.04, 0xb7bbbd)
	box(sd.position.x - 0.1, sd.end.y, 0.0, sd.size.x + 0.2, 0.3, 0.16, 0x9a9d9f)
	box(sd.position.x - 0.6, 2.95, 0.0, sd.size.x + 1.2, 0.7, 0.06, WHITE)
	box(sd.position.x - 0.6, 2.98, 0.06, sd.size.x + 1.2, 0.08, 0.012, RED)
	_sign("TIENDA", Vector3(sd.position.x + sd.size.x / 2.0, 3.33, 0.075), 72, RED, 0.006)
	box(-0.02, SHOP_H - 0.597, 0.0, ln + 0.04, 0.594, 0.04, RED)       # (3 mm inside the front's band where they meet)
	# its north-east wall, 12 cm off the workshop next door (whole height: the workshop's own wall may not be there)
	ln = face(r1, r2)
	masonry(0.0, ln, 0.0, SHOP_H, [], [], "blanco", "blanco")
	home()
	flat(ccw(ring), SHOP_H - 0.25, "azotea")
	_prism(ring, g, SHOP_H)
	for rq: Vector2 in ring:
		feet.append(spot(rq.x, rq.y))

# ---------------- the forecourt ----------------
func _suelo() -> void:
	var cutters: Array = _caps(_w(Vector2(6.0, -10.0)), 90.0)
	cutters.append(ccw([_w(Vector2(0.0, -0.05)), _w(Vector2(-5.98, -0.05)), _w(Vector2(-5.98, 10.2)), _w(Vector2(0.0, 10.2))]))    # (the shop's floor)
	cutters.append(ccw([_w(BED.position), _w(Vector2(BED.end.x, BED.position.y)), _w(BED.end), _w(Vector2(BED.position.x, BED.end.y))]))
	var world_pts: Array = []
	for q: Vector2 in YARD:
		world_pts.append(_w(q))
	for p: PackedVector2Array in _minus([ccw(world_pts)], cutters):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)

## the old tree by the road in its raised bed of kerbstones, the earth inside
func _parterre() -> void:
	var r := BED
	var g := _low([r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)])
	var hi := 0.0
	for q: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
		hi = maxf(hi, ground(q.x, q.y))
	var top := hi + 0.45
	var t := 0.2
	box(r.position.x, g, r.position.y, r.size.x, top - g, t, "bordillo")
	box(r.position.x, g, r.end.y - t, r.size.x, top - g, t, "bordillo")
	box(r.position.x, g, r.position.y + t, t, top - g, r.size.y - 2.0 * t, "bordillo")
	box(r.end.x - t, g, r.position.y + t, t, top - g, r.size.y - 2.0 * t, "bordillo")
	flat(ccw([Vector2(r.position.x + t, r.position.y + t), Vector2(r.end.x - t, r.position.y + t), Vector2(r.end.x - t, r.end.y - t), Vector2(r.position.x + t, r.end.y - t)]), top - 0.08, "tierra")
	solid(Vector3(r.get_center().x, (g + top) / 2.0, r.get_center().y), Vector3(r.size.x, top - g, r.size.y))
	var c := r.get_center()
	var o := Vector3(c.x, top - 0.08, c.y)
	drum(o - Vector3(0, 0.1, 0), 0.22, 0.14, 3.6, 0x6b5a45, 8)
	bar(o + Vector3(0.0, 2.6, 0.0), o + Vector3(1.1, 4.2, -0.6), 0.14, 0.14, 0x6b5a45)
	ball(o + Vector3(0.2, 5.6, -0.2), 2.6, "hoja", 0.8, 10, 6)
	ball(o + Vector3(1.6, 5.0, -1.0), 1.8, "hoja", 0.85, 9, 5)
	ball(o + Vector3(-1.3, 4.9, 1.0), 1.7, "hoja", 0.85, 9, 5)
	solid(o + Vector3(0, 1.5, 0), Vector3(0.4, 3.0, 0.4))
	feet.append(spot(c.x, c.y))

## Where a car stops to fill its tank at this station's pumps (Sistemas's tank, 0.4.3; the user, 8 Dec 2026: «un cilindro
## de objetivo... más pequeño y al lado de los surtidores»): one {"p": the stopped car's middle on the map, beside an
## island, "key": the precios.gd key of the station's unleaded 95} per island. Only the piece that built the pumps
## answers; the others give none. Sistemas's props.gd puts the small cylinder there.
func surtidores() -> Array:
	if not parts_built.has("marquesina") or pumps == 0:
		return []
	return [{"p": _w(Vector2(float(ISLES[0]) - 1.9, PUMP_Z)), "key": "europa_sp95"},                              # (west of the first island)
		{"p": _w(Vector2((float(ISLES[0]) + float(ISLES[1])) / 2.0, PUMP_Z)), "key": "europa_sp95"}]          # (between the two)

## Keep the pump providers in scene order across arrivals and changes of town.
func _enter_tree() -> void:
	if not is_in_group(&"matritellus_fuel_stations"):
		add_to_group(&"matritellus_fuel_stations")
