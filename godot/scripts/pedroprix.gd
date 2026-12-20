extends "res://scripts/obra.gd"
## Pedroprix: the petrol station on the Carretera Antigua, just south of the roundabout at the Calle de Santa Ana
## (Catastro 5087002; the user, 6 December 2026: «El Petroprix déjaselo a Pretil, la gasolinera pasará a llamarse
## Pedroprix»). By hand, as Street View 2024-11 shows it (Pretil's notes, pedroprix/) and the orthophoto:
##   - the canopy (Catastro part 1): a flat grey slab on four dark grey columns, its fascia light grey with a thin dark
##     edge, «Pedroprix» in red on the north fascia at its east end (the east and south faces are plain), white ceiling
##     with square lights; two pump islands under it, each with its pump, a bin and a paper-towel post;
##   - the shop (part 2) against the canopy's west edge: white, a red band, its glazed front under the canopy;
##   - the car wash («LAVADO») against the front of the school's sports hall (ats_pab): white, a dark grey board along
##     its top, grilles over its bays, a blue token machine, a barred gate;
##   - the red price totem by the road (two faces, north and south): the name, Diésel and Gasolina 95 with their prices
##     in green figures, «24 HORAS», «ABIERTO» at its foot, a round bush beside it;
##   - the forecourt's concrete from the hall's front to the service road, and on to the main road's kerb.
## Catastro's part 3 (a "car wash" north-west of the canopy) is not there: open forecourt with parked cars. The map
## leaves the parcel to this script once READY says so (tools/bake_godot.py). No real name, logo, card marks or number.
##
## Each piece is a place of its own turned its own way (levantar() hangs them on the world), so that the dry plants of
## matojos.gd keep off each one's box and not off a box round the whole lot.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "5087002VJ5658N"
# the canopy's frame: its north-west corner, along its north edge (u, to the east) and down its east edge (v, south)
const CO := Vector2(853.51, 304.83)
const CU := Vector2(0.98588, 0.16764)
const CV := Vector2(-0.16764, 0.98588)
const C_LEN := 14.02                # along u
const C_WID := 15.87                # along v
const UNDER := 5.0                  # the canopy's ceiling
const FASCIA := 1.1                 # its edge board
const RIM := 0.12                   # the dark strip along the board's foot
const COLS := [Vector2(4.6, 3.4), Vector2(9.6, 3.4), Vector2(4.6, 12.45), Vector2(9.6, 12.45)]
const ISLAND_U := [4.6, 9.6]        # the pump islands' middles (u), from v ISLAND_V0 to ISLAND_V1
const ISLAND_V0 := 2.5
const ISLAND_V1 := 13.35
const ISLAND_W := 1.3
const ISLAND_H := 0.17
# the shop (Catastro part 2) in the canopy's frame: west of it
const SHOP_U0 := -4.63
const SHOP_V0 := 1.65
const SHOP_V1 := 13.86
const SHOP_H := 3.7
const SHOP_RING := [Vector2(853.23, 306.46), Vector2(851.17, 318.49), Vector2(846.61, 317.72), Vector2(848.67, 305.68)]
# the car wash: its front from the south end to the north end, out of the sports hall's front
const LS := Vector2(855.0, 290.6)
const LN := Vector2(860.9, 275.7)
const L_BACK := -6.25               # its back (z), inside the hall's front (6.0-6.1 m behind its own)
const L_H := 4.2
# the price totem: its foot on the map; it is turned across the road, so its faces look up and down it
const TOTEM := Vector2(877.0, 282.6)
const T_ACROSS := Vector2(0.9812, 0.1932)
const T_W := 1.8
const T_D := 0.5
const T_H := 7.6
# the forecourt: from the hall's front (0.1 m under its wall) out over the streets, which are then cut out of it
const HALL_N := Vector2(858.3, 266.1)       # ats_pab's front, its north corner...
const HALL_S := Vector2(839.7, 312.4)       # ...and its south one
const FORE := [Vector2(858.21, 266.06), Vector2(884.0, 266.06), Vector2(884.0, 336.8), Vector2(852.43, 330.81),
		Vector2(845.5, 329.5), Vector2(845.0, 317.6), Vector2(842.31, 305.66)]
const SEEDS := [Vector2(860.0, 292.0), Vector2(877.0, 305.0), Vector2(876.5, 288.0)]       # the pieces kept: the forecourt, the strip by the road south of the way in, and north of it
const STRIP_N := 276.0              # the strip north of the way in: only south of this (the trees' bed is north of it)
const LIFT := 0.015                 # the concrete over the ground
const KERB_LIFT := 0.1              # the main road's kerb
const PALM := Vector2(872.6, 313.2)
const NAME_RED := 0xd3232b
const DARK := 0x55595d              # the columns
const PALE := 0xc9cdcf              # the canopy's board
const WHITE := 0xf2f1ec

var fits := false
var what := ""
var generic_shop := false           # the map still has Catastro's box of the shop (not rebaked yet): no shop of ours
var pumps := 0
var columns := 0
var paved := 0.0                    # square metres of concrete laid
var kerbed := 0.0
var feet: Array = []                # where the islands, columns, totem and car wash stand on the map (self-test: off the asphalt)
var cover := PackedVector2Array()   # the forecourt's pieces' outlines... (self-test)
var pieces_kept: Array = []
var tablero = null                  # its two prices, a new pair each day (precios.gd; the user, 8 Dec 2026: «Que el precio de la gasolina varíe aleatoriamente cada día entre 1.19 y 1.99»)
var saffron_spot := Vector2.ZERO    # the hidden saffron (the user, 7 Dec 2026: «Visto bueno y al azafrán»), on the map

## builds the station's pieces on the world; [] if the map is not the expected one
static func levantar(world) -> Array:
	var near := false
	for hd in MapData.houses:
		if String(hd["id"]) == "ats_pab":
			for pc in hd["pieces"]:
				var raw: Array = pc["ring"]
				for i in range(0, raw.size(), 2):
					var p := Vector2(float(raw[i]), float(raw[i + 1]))
					if p.distance_to(HALL_N) < 0.15:
						near = true
	if not near:
		push_warning("pedroprix.gd: the sports hall ats_pab is not where the station expects it")
		return []
	var out: Array = []
	for k: String in ["marquesina", "lavado", "totem", "explanada"]:
		var s = load("res://scripts/pedroprix.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the shop's footprint (a roof of the old bake there)
static func _generic_here() -> bool:
	var probe := Vector2(850.0, 312.0)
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
		"techo":            # the canopy's ceiling: white panels, lit from the floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.94)), 0.3)
		"hormigon":         # the forecourt's concrete, pale and worn
			m = W._tmat(0xc3c0b8, "asphalt", 3.2)
		"bordillo":
			m = Tex.mat("granular_concrete", Color(0.84, 0.82, 0.78))
		"isla":             # the islands' concrete
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"vidrio":
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.22, 0.28, 0.32)
			gm.roughness = 0.2
			gm.metallic_specular = 0.6
			m = gm
		"foco":
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.99, 0.95)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.98, 0.92)
			fm.emission_energy_multiplier = 1.4
			m = fm
		"led":              # the totem's black panels
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.05, 0.06, 0.06)
			lm.roughness = 0.3
			m = lm
		"pantalla":         # the pumps' screens
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.1, 0.16, 0.14)
			sm.emission_enabled = true
			sm.emission = Color(0.2, 0.45, 0.35)
			sm.emission_energy_multiplier = 0.5
			m = sm
		"palma":
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.42, 0.55, 0.2)
			pm.cull_mode = BaseMaterial3D.CULL_DISABLED
			pm.roughness = 0.85
			m = pm
		"arbusto":
			m = _glow(Tex.mat("granular_concrete", Color(0.36, 0.55, 0.22)), 0.04)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "Pedroprix_" + k
	match k:
		"marquesina":
			_frame(CO, CU, _mean_ground([CO, CO + CU * C_LEN, CO + CV * C_WID, CO + CU * C_LEN + CV * C_WID]))
			W.add_child(self)
			generic_shop = _generic_here()
			_canopy()
			_islands()
			if not generic_shop:
				_shop()
		"lavado":
			var d := (LN - LS).normalized()
			_frame(LS, d, _mean_ground([LS, LN]))
			W.add_child(self)
			_car_wash()
		"totem":
			_frame(TOTEM, T_ACROSS, MapData.height(TOTEM))
			W.add_child(self)
			_totem()
		"explanada":
			var d := (HALL_N - HALL_S).normalized()
			_frame(HALL_S, d, MapData.height(HALL_S))
			W.add_child(self)
			_forecourt()
			_palm(PALM, 1.7)
	home()
	_commit()
	fits = true

## this piece's frame: x along `along` from `o`, z to its right (out of a front, as face() does), floor at `y`
func _frame(o: Vector2, along: Vector2, y: float) -> void:
	level = y
	transform = Transform3D(Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(-along.y, 0, along.x)), Vector3(o.x, y, o.y))

func _mean_ground(pts: Array) -> float:
	var s := 0.0
	for q: Vector2 in pts:
		s += MapData.height(q)
	return s / pts.size()

## the lowest ground under these spots of the frame (where a thing's foot goes down to), a little under it
func _low(pts: Array) -> float:
	var lo := INF
	for q: Vector2 in pts:
		lo = minf(lo, ground(q.x, q.y))
	return lo - 0.25

func _map(x: float, z: float) -> Vector2:
	return spot(x, z)

## a bold font for the signs
static var _bold: SystemFont = null
static func _negrita() -> SystemFont:
	if _bold == null:
		_bold = SystemFont.new()
		_bold.font_names = PackedStringArray(["Arial Black", "Arial", "Liberation Sans"])
		_bold.font_weight = 900
	return _bold

static var _digits: SystemFont = null
static func _cifras() -> SystemFont:
	if _digits == null:
		_digits = SystemFont.new()
		_digits.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono"])
		_digits.font_weight = 700
	return _digits

## a sign's words on a face of the frame: facing +z, or -z if `back`
func _sign(s: String, at: Vector3, px: int, hex: int, pixel: float, back := false, font: Font = null) -> Label3D:
	var l := _text(s, at, px, hex, pixel)
	if back:
		l.transform = _xf * Transform3D(Basis(Vector3.UP, PI), at)
	l.font = font if font != null else _negrita()
	l.double_sided = false
	return l

# ---------------- the canopy ----------------
func _canopy() -> void:
	var top := UNDER + FASCIA
	# the board round it, and the dark strip at its foot (a centimetre proud of it)
	box(0.0, UNDER, 0.0, C_LEN, FASCIA, 0.12, PALE)                                 # north
	box(0.0, UNDER, C_WID - 0.12, C_LEN, FASCIA, 0.12, PALE)                        # south
	box(0.0, UNDER, 0.12, 0.12, FASCIA, C_WID - 0.24, PALE)                         # west
	box(C_LEN - 0.12, UNDER, 0.12, 0.12, FASCIA, C_WID - 0.24, PALE)                # east
	box(-0.01, UNDER - 0.012, -0.01, C_LEN + 0.02, RIM, 0.14, 0x3f4245)           # (a centimetre proud of the board all round, under and in)
	box(-0.01, UNDER - 0.012, C_WID - 0.13, C_LEN + 0.02, RIM, 0.14, 0x3f4245)
	box(-0.01, UNDER - 0.012, 0.13, 0.14, RIM, C_WID - 0.26, 0x3f4245)
	box(C_LEN - 0.13, UNDER - 0.012, 0.13, 0.14, RIM, C_WID - 0.26, 0x3f4245)
	# the ceiling, the deck over it (a little under the board's top), the lights
	quad(Vector3(0.12, UNDER + 0.08, 0.12), Vector3(C_LEN - 0.12, UNDER + 0.08, 0.12), Vector3(C_LEN - 0.12, UNDER + 0.08, C_WID - 0.12), Vector3(0.12, UNDER + 0.08, C_WID - 0.12), "techo", Vector3.DOWN)
	quad(Vector3(0.12, top - 0.06, 0.12), Vector3(0.12, top - 0.06, C_WID - 0.12), Vector3(C_LEN - 0.12, top - 0.06, C_WID - 0.12), Vector3(C_LEN - 0.12, top - 0.06, 0.12), 0x9fa3a5, Vector3.UP)
	for i in range(4):
		for j in range(5):
			var cx := 1.9 + i * 3.4
			var cz := 1.8 + j * 3.07
			quad(Vector3(cx - 0.32, UNDER + 0.07, cz - 0.32), Vector3(cx + 0.32, UNDER + 0.07, cz - 0.32), Vector3(cx + 0.32, UNDER + 0.07, cz + 0.32), Vector3(cx - 0.32, UNDER + 0.07, cz + 0.32), "foco", Vector3.DOWN)
	# the name on the north board, at its east end (looking north, to the roundabout)
	_sign("Pedroprix", Vector3(10.35, UNDER + FASCIA / 2.0 + 0.02, -0.006), 110, NAME_RED, 0.0068, true)
	# the columns, standing on the islands
	for c: Vector2 in COLS:
		var g := _low([c + Vector2(-0.4, -0.4), c + Vector2(0.4, 0.4), c + Vector2(-0.4, 0.4), c + Vector2(0.4, -0.4)])
		box(c.x - 0.36, g, c.y - 0.36, 0.72, UNDER + 0.08 - g, 0.72, DARK)
		solid(Vector3(c.x, (g + UNDER) / 2.0, c.y), Vector3(0.72, UNDER - g, 0.72))
		feet.append(_map(c.x, c.y))
		columns += 1
	# its deck, solid (the camera stays under it, the car's roof bumps it)
	solid(Vector3(C_LEN / 2.0, UNDER + FASCIA / 2.0, C_WID / 2.0), Vector3(C_LEN, FASCIA, C_WID))

func _islands() -> void:
	for ux: float in ISLAND_U:
		var x0 := ux - ISLAND_W / 2.0
		var g := _low([Vector2(x0, ISLAND_V0), Vector2(x0 + ISLAND_W, ISLAND_V1), Vector2(x0, ISLAND_V1), Vector2(x0 + ISLAND_W, ISLAND_V0)])
		box(x0, g, ISLAND_V0 + 0.4, ISLAND_W, ISLAND_H - g, ISLAND_V1 - ISLAND_V0 - 0.8, "isla")
		box(x0, g, ISLAND_V0, ISLAND_W, ISLAND_H - g, 0.4, 0xe2b81f)           # its ends painted yellow...
		box(x0, g, ISLAND_V1 - 0.4, ISLAND_W, ISLAND_H - g, 0.4, 0xe2b81f)
		box(x0 + 0.2, ISLAND_H, ISLAND_V0 + 0.06, ISLAND_W - 0.4, 0.004, 0.12, 0x2a2a2a)     # ...with a black band
		box(x0 + 0.2, ISLAND_H, ISLAND_V1 - 0.18, ISLAND_W - 0.4, 0.004, 0.12, 0x2a2a2a)
		solid(Vector3(ux, (g + ISLAND_H) / 2.0, (ISLAND_V0 + ISLAND_V1) / 2.0), Vector3(ISLAND_W, ISLAND_H - g, ISLAND_V1 - ISLAND_V0))
		for q: Vector2 in [Vector2(x0, ISLAND_V0), Vector2(x0 + ISLAND_W, ISLAND_V0), Vector2(x0, ISLAND_V1), Vector2(x0 + ISLAND_W, ISLAND_V1)]:
			feet.append(_map(q.x, q.y))
		_pump(ux, (ISLAND_V0 + ISLAND_V1) / 2.0)
		# a bin at one end, a post of paper towels at the other
		drum(Vector3(ux, ISLAND_H, ISLAND_V0 + 1.0), 0.22, 0.24, 0.75, 0x3d5d3a, 10)
		drum(Vector3(ux, ISLAND_H + 0.75, ISLAND_V0 + 1.0), 0.25, 0.25, 0.05, 0x2c2c2c, 10)
		box(ux - 0.06, ISLAND_H, ISLAND_V1 - 1.1, 0.12, 1.15, 0.12, 0x8a8f93)
		box(ux - 0.16, ISLAND_H + 0.85, ISLAND_V1 - 1.2, 0.32, 0.42, 0.32, 0xb0b4b7)

## a pump with its two faces to the lanes (±u)
func _pump(ux: float, vz: float) -> void:
	var y0 := ISLAND_H
	var w := 0.56                  # across (u)
	var dd := 1.1                  # along (v)
	var z0 := vz - dd / 2.0
	box(ux - w / 2.0, y0, z0, w, 0.55, dd, 0xc4262c)                     # its red foot
	box(ux - w / 2.0 + 0.02, y0 + 0.55, z0 + 0.02, w - 0.04, 1.25, dd - 0.04, 0xd5d8da)
	box(ux - w / 2.0, y0 + 1.8, z0, w, 0.32, dd, 0x5b5f63)               # its head
	box(ux - w / 2.0 - 0.004, y0 + 1.84, z0 + 0.05, w + 0.008, 0.06, dd - 0.1, 0xc4262c)
	for s: float in [-1.0, 1.0]:
		var xf := ux + s * (w / 2.0 - 0.02 + 0.006)
		# the screen and the price window, a centimetre proud
		var za := z0 + 0.22
		var zb := z0 + dd - 0.22
		_face_rect(xf, y0 + 1.32, y0 + 1.62, za, zb, s, "pantalla")
		_face_rect(xf, y0 + 0.95, y0 + 1.22, za + 0.1, zb - 0.1, s, 0x1d1f21)
		# the nozzles in their holsters, the hoses hanging in a loop
		for k in range(2):
			var hz := z0 + 0.25 + k * 0.6
			var hx := ux + s * (w / 2.0 + 0.04)
			box(hx - 0.05, y0 + 0.95, hz - 0.06, 0.1, 0.22, 0.12, 0x2a2a2a if k == 0 else 0x1f7a3a)
			bar(Vector3(ux + s * 0.2, y0 + 2.0, hz), Vector3(hx + s * 0.18, y0 + 0.75, hz + 0.05), 0.035, 0.035, 0x161616)
			bar(Vector3(hx + s * 0.18, y0 + 0.75, hz + 0.05), Vector3(hx, y0 + 1.05, hz), 0.035, 0.035, 0x161616)
	solid(Vector3(ux, y0 + 1.06, vz), Vector3(w, 2.12, dd))
	pumps += 1

## a rectangle on the plane x = xf facing +x (s 1) or -x (s -1), from z za to zb and y y0 to y1
func _face_rect(xf: float, y0: float, y1: float, za: float, zb: float, s: float, key) -> void:
	if s > 0.0:
		quad(Vector3(xf, y0, zb), Vector3(xf, y0, za), Vector3(xf, y1, za), Vector3(xf, y1, zb), key, Vector3(1, 0, 0))
	else:
		quad(Vector3(xf, y0, za), Vector3(xf, y0, zb), Vector3(xf, y1, zb), Vector3(xf, y1, za), key, Vector3(-1, 0, 0))

# ---------------- the shop ----------------
func _shop() -> void:
	var g := _low([Vector2(SHOP_U0, SHOP_V0), Vector2(0.0, SHOP_V0), Vector2(0.0, SHOP_V1), Vector2(SHOP_U0, SHOP_V1)])
	var x0 := SHOP_U0 + 0.02
	var x1 := -0.02
	var z0 := SHOP_V0 + 0.02
	var z1 := SHOP_V1 - 0.02
	box(x0, g, z0, x1 - x0, SHOP_H - g, z1 - z0, "blanco")
	box(x0 - 0.03, 2.95, z0 - 0.03, x1 - x0 + 0.06, 0.38, z1 - z0 + 0.06, 0xc4262c)           # the red band round it
	box(x0 - 0.05, SHOP_H, z0 - 0.05, x1 - x0 + 0.1, 0.12, z1 - z0 + 0.1, 0xb9bcbe)          # its coping
	box(x0 - 0.012, g, z0 - 0.012, x1 - x0 + 0.024, 0.3 - g, z1 - z0 + 0.024, 0x8c8f91)        # a grey plinth
	# the glazed front, under the canopy (east, +u): a sliding door in the middle, windows either side
	var fx := x1 + 0.006
	var door := [6.2, 7.9]
	for r: Array in [[SHOP_V0 + 0.5, door[0] - 0.25, 0.6], [door[0], door[1], 0.33], [door[1] + 0.25, SHOP_V1 - 0.6, 0.6]]:
		var za: float = r[0]
		var zb: float = r[1]
		var lo: float = r[2]
		_face_rect(fx, lo, 2.6, za, zb, 1.0, "vidrio")
		# the frame: aluminium round it and a mullion every metre and a half
		box(fx - 0.004, lo - 0.05, za - 0.05, 0.05, 0.05, zb - za + 0.1, 0xb7bbbd)
		box(fx - 0.004, 2.6, za - 0.05, 0.05, 0.05, zb - za + 0.1, 0xb7bbbd)
		box(fx - 0.004, lo, za - 0.05, 0.05, 2.6 - lo, 0.05, 0xb7bbbd)
		box(fx - 0.004, lo, zb, 0.05, 2.6 - lo, 0.05, 0xb7bbbd)
		var k := int(floor((zb - za) / 1.5))
		for i in range(1, k + 1):
			var mz := za + (zb - za) * i / (k + 1)
			box(fx - 0.004, lo, mz - 0.025, 0.05, 2.6 - lo, 0.05, 0xb7bbbd)
	var tienda := _sign("TIENDA", Vector3.ZERO, 64, WHITE, 0.0034)          # (on the red band, facing the pumps: +u)
	tienda.transform = _xf * Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(x1 + 0.045, 3.14, (door[0] + door[1]) / 2.0))
	# a small window on the north end, to the way in
	quad(Vector3(-1.2, 1.1, z0 - 0.006), Vector3(-2.6, 1.1, z0 - 0.006), Vector3(-2.6, 2.2, z0 - 0.006), Vector3(-1.2, 2.2, z0 - 0.006), "vidrio", Vector3.FORWARD)
	_prism([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)], g, SHOP_H)
	# two air units on its roof
	box(-3.6, SHOP_H + 0.12, 3.0, 0.9, 0.6, 0.7, 0xdcdcd8)
	box(-3.6, SHOP_H + 0.12, 9.5, 0.9, 0.6, 0.7, 0xdcdcd8)

# ---------------- the car wash ----------------
func _car_wash() -> void:
	var ln := LS.distance_to(LN)
	var g := _low([Vector2(0.0, 0.5), Vector2(ln, 0.5), Vector2(0.0, L_BACK), Vector2(ln, L_BACK)])
	box(0.0, g, L_BACK, ln, L_H - g, -L_BACK, "blanco")
	box(-0.05, 3.35, -0.2, ln + 0.1, 0.9, 0.32, 0x3d3f42)                  # the dark board along its top
	_sign("LAVADO", Vector3(1.9, 3.8, 0.126), 96, WHITE, 0.0046)
	box(-0.012, g, -0.012, ln + 0.024, 0.25 - g, 0.024, 0x9a9c9c)           # a grey foot
	# the bays behind their grilles (south part), with a little visor over them
	var bays := [[0.35, 4.45], [4.6, 8.6]]
	for b: Array in bays:
		var xa: float = b[0]
		var xb: float = b[1]
		quad(Vector3(xa, 0.25, 0.012), Vector3(xb, 0.25, 0.012), Vector3(xb, 2.95, 0.012), Vector3(xa, 2.95, 0.012), 0x2d2f31, Vector3.BACK)
		var x := xa + 0.06
		while x < xb - 0.04:
			box(x, 0.25, 0.02, 0.025, 2.7, 0.02, 0x9da2a5)
			x += 0.13
		for yy: float in [0.3, 1.6, 2.88]:
			box(xa, yy, 0.04, xb - xa, 0.06, 0.03, 0x8c9195)
	box(0.3, 2.98, 0.0, 8.35, 0.06, 0.42, 0xa9adaf)
	box(4.45, 0.25, 0.0, 0.15, 2.73, 0.06, 0xdcdcd8)                         # the post between them
	# the blue token machine
	box(9.45, g, 0.0, 0.9, 1.78 - g, 0.55, 0x2f6db5)
	box(9.43, 1.78, -0.02, 0.94, 0.08, 0.6, 0xe6e6e2)
	quad(Vector3(9.62, 1.2, 0.556), Vector3(10.18, 1.2, 0.556), Vector3(10.18, 1.55, 0.556), Vector3(9.62, 1.55, 0.556), "pantalla", Vector3.BACK)
	solid(Vector3(9.9, 0.9, 0.275), Vector3(0.9, 1.8, 0.55))
	feet.append(_map(9.9, 0.6))
	_azafran(Vector2(10.83, 0.3))
	# the barred gate to the north bay
	quad(Vector3(11.3, 0.25, 0.012), Vector3(14.0, 0.25, 0.012), Vector3(14.0, 2.75, 0.012), Vector3(11.3, 2.75, 0.012), 0x232527, Vector3.BACK)
	var gx := 11.38
	while gx < 13.95:
		box(gx, 0.25, 0.02, 0.03, 2.5, 0.03, 0x7e8387)
		gx += 0.12
	for yy: float in [0.35, 1.5, 2.65]:
		box(11.3, yy, 0.05, 2.7, 0.06, 0.04, 0x6f7478)
	_prism([Vector2(0.0, L_BACK), Vector2(ln, L_BACK), Vector2(ln, 0.0), Vector2(0.0, 0.0)], g, L_H)
	for q: Vector2 in [Vector2(0.0, 0.0), Vector2(ln, 0.0), Vector2(ln * 0.5, 0.0)]:
		feet.append(_map(q.x, q.y))

## A saffron flower in a little clay pot, tucked behind the blue token machine against the wall, before the barred
## gate (the user, 7 Dec 2026: «Visto bueno y al azafrán», to Pretil's proposal). The flower is the game's to take away;
## the pot stays.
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
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "pedroprix", "hidden": true})      # (hidden: Sistemas keeps count of these)

# ---------------- the price totem ----------------
func _totem() -> void:
	var g := _low([Vector2(-1.0, -0.3), Vector2(1.0, 0.3), Vector2(-1.0, 0.3), Vector2(1.0, -0.3)])
	box(-1.0, g, -0.32, 2.0, 0.1 - g, 0.64, 0xa8a5a0)                     # its concrete foot
	box(-T_W / 2.0, 0.1, -T_D / 2.0, T_W, T_H - 0.1, T_D, 0xd5262b)
	if tablero == null:
		tablero = load("res://scripts/precios.gd").new()
		tablero.game = W.get_parent()
		add_child(tablero)
	box(-T_W / 2.0 - 0.02, 0.6, -T_D / 2.0 - 0.02, T_W + 0.04, 0.85, T_D + 0.04, 0xc8212a)     # the «ABIERTO» box, a hair wider
	box(-T_W / 2.0 - 0.01, T_H, -T_D / 2.0 - 0.01, T_W + 0.02, 0.05, T_D + 0.02, 0xb51f26)
	for s: float in [1.0, -1.0]:
		_xf = Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO)
		var z := T_D / 2.0 + 0.006
		_sign("Pedroprix", Vector3(0.0, 7.22, z + 0.004), 72, WHITE, 0.0042)
		_plate(6.55, 6.92, z, WHITE)
		_sign("Diésel", Vector3(-0.2, 6.735, z + 0.004), 56, 0x1d1d1d, 0.0034)
		_plate_x(0.48, 0.78, 6.58, 6.89, z + 0.003, 0xe9c21b)
		_plate(5.62, 6.47, z, "led")
		tablero.add(_sign("1.000", Vector3(0.0, 6.045, z + 0.004), 120, 0x46ff6e, 0.0052, false, _cifras()), "pedroprix_diesel")
		_plate(5.04, 5.41, z, WHITE)
		_sign("Gasolina", Vector3(-0.2, 5.225, z + 0.004), 56, 0x1d1d1d, 0.0034)
		_plate_x(0.48, 0.78, 5.07, 5.38, z + 0.003, 0x3fae3a)
		_sign("95", Vector3(0.63, 5.225, z + 0.007), 48, WHITE, 0.0034)
		_plate(4.1, 4.95, z, "led")
		tablero.add(_sign("1.000", Vector3(0.0, 4.525, z + 0.004), 120, 0x46ff6e, 0.0052, false, _cifras()), "pedroprix_sp95")
		_sign("24", Vector3(-0.42, 3.62, z + 0.004), 96, WHITE, 0.0042)
		_sign("HORAS", Vector3(0.28, 3.62, z + 0.004), 48, WHITE, 0.0034)
		_plate(2.95, 3.2, z, 0x3a3a3c)
		_sign("ABIERTO", Vector3(0.0, 1.02, T_D / 2.0 + 0.026), 96, WHITE, 0.0044)
	home()
	solid(Vector3(0.0, T_H / 2.0, 0.0), Vector3(T_W, T_H, T_D))
	# the round bush at its foot, to the south
	ball(Vector3(0.25, 0.5, 1.15), 0.62, "arbusto", 0.85, 10, 6)
	for q: Vector2 in [Vector2(-T_W / 2.0, -T_D / 2.0), Vector2(T_W / 2.0, -T_D / 2.0), Vector2(-T_W / 2.0, T_D / 2.0), Vector2(T_W / 2.0, T_D / 2.0)]:
		feet.append(_map(q.x, q.y))
	if W.get("sin_muebles") != null:
		var c := TOTEM
		W.sin_muebles.append(Rect2(c - Vector2(2.0, 2.0), Vector2(4.0, 4.0)))

## a plate across the totem's face, from y0 to y1, at z
func _plate(y0: float, y1: float, z: float, key) -> void:
	_plate_x(-T_W / 2.0 + 0.1, T_W / 2.0 - 0.1, y0, y1, z, key)

func _plate_x(x0: float, x1: float, y0: float, y1: float, z: float, key) -> void:
	quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), key, Vector3.BACK)

# ---------------- the forecourt ----------------
func _to_frame(w: Vector2) -> Vector2:
	var p := transform.affine_inverse() * Vector3(w.x, 0.0, w.y)
	return Vector2(p.x, p.z)

func _on(w: Vector2, lift: float) -> Vector3:
	var f := _to_frame(w)
	return Vector3(f.x, MapData.height(w) - level + lift, f.y)

## the streets' asphalt round it (and the main road's, `main`), each stretch a capsule on the map
func _caps(main: bool, grow := 0.0) -> Array:
	var out: Array = []
	var mid := Vector2(866.0, 300.0)
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0:
			continue
		if (String(sg.road["h"]) == "service") == main:
			continue
		if MapData.seg_point(sg, mid).distance_to(mid) > 80.0:
			continue
		var d: Vector2 = sg.b - sg.a
		if d.length() < 0.01:
			continue
		var hw: float = MapData.fitted_hw(sg) + grow
		var th := atan2(d.y, d.x)
		var poly := PackedVector2Array()
		for k in range(9):
			var t := th - PI / 2.0 + PI * k / 8.0
			poly.append(sg.b + Vector2(cos(t), sin(t)) * hw)
		for k in range(9):
			var t := th + PI / 2.0 + PI * k / 8.0
			poly.append(sg.a + Vector2(cos(t), sin(t)) * hw)
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		out.append(poly)
	return out

func _forecourt() -> void:
	var fore := PackedVector2Array(FORE)
	if Geometry2D.is_polygon_clockwise(fore):
		fore.reverse()
	var cutters: Array = _caps(false) + _caps(true)
	var shop := PackedVector2Array(SHOP_RING)
	if Geometry2D.is_polygon_clockwise(shop):
		shop.reverse()
	if not _generic_here():
		cutters.append(shop)
	var lav := PackedVector2Array()
	var d := (LN - LS).normalized()
	var nn := Vector2(-d.y, d.x)
	for q: Vector2 in [LS + nn * L_BACK, LN + nn * L_BACK, LN, LS]:
		lav.append(q)
	if Geometry2D.is_polygon_clockwise(lav):
		lav.reverse()
	cutters.append(lav)
	var north := PackedVector2Array([Vector2(860.0, STRIP_N), Vector2(900.0, STRIP_N), Vector2(900.0, 400.0), Vector2(860.0, 400.0)])
	for p: PackedVector2Array in _minus([fore], cutters):
		var keep := -1
		for i in range(SEEDS.size()):
			if Geometry2D.is_point_in_polygon(SEEDS[i], p):
				keep = i
		if keep < 0:
			continue
		var parts: Array = [p]
		if keep == 2:
			parts = _outer(Geometry2D.intersect_polygons(p, north))
		for q: PackedVector2Array in parts:
			pieces_kept.append(q)
			paved += _lay_map(q, LIFT, "hormigon")
			if keep == 0:
				_no_furniture(q)
	# the main road's kerb: what of the strip by it lies within a hand of its asphalt
	for q: PackedVector2Array in pieces_kept:
		for c: PackedVector2Array in _caps(true, 0.28):
			for k: PackedVector2Array in _outer(Geometry2D.intersect_polygons(q, c)):
				kerbed += _lay_map(k, KERB_LIFT, "bordillo")

## a polygon on the map laid over the ground `lift` up, cut on the relief's own cells so that it follows the ground;
## how many square metres it laid (as estacion.gd's)
func _lay_map(wpoly: PackedVector2Array, lift: float, key) -> float:
	var laid := 0.0
	if wpoly.size() < 3:
		return laid
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var cell := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet in [PackedVector2Array([cell, cell + Vector2(g, 0), cell + Vector2(g, g)]), PackedVector2Array([cell, cell + Vector2(g, g), cell + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for piece in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					if idx.is_empty():
						for part: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(piece):
							for t in range(1, part.size() - 1):
								tri(_on(part[0], lift), _on(part[t], lift), _on(part[t + 1], lift), key, Vector3.UP)
								laid += absf((part[t] - part[0]).cross(part[t + 1] - part[0])) / 2.0
						continue
					for t in range(0, idx.size(), 3):
						tri(_on(piece[idx[t]], lift), _on(piece[idx[t + 1]], lift), _on(piece[idx[t + 2]], lift), key, Vector3.UP)
						laid += absf((piece[idx[t + 1]] - piece[idx[t]]).cross(piece[idx[t + 2]] - piece[idx[t]])) / 2.0
	return laid

## no random furniture on that ground, no car parked at random (world.sin_muebles), in bands two metres deep
func _no_furniture(ground_poly: PackedVector2Array) -> void:
	if W.get("sin_muebles") == null or ground_poly.size() < 3:
		return
	var lo := ground_poly[0]
	var hi := ground_poly[0]
	for q in ground_poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var z := lo.y
	while z < hi.y:
		var mid := z + 1.0
		var x0 := INF
		var x1 := -INF
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ground_poly, PackedVector2Array([Vector2(lo.x - 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid + 0.01), Vector2(lo.x - 1.0, mid + 0.01)])):
			for q in part:
				x0 = minf(x0, q.x)
				x1 = maxf(x1, q.x)
		if x1 - x0 > 1.0:
			W.sin_muebles.append(Rect2(Vector2(x0 + 0.3, z), Vector2(x1 - x0 - 0.6, 2.0)))
		z += 2.0

func _outer(list: Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in list:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			out.append(p)
	return out

func _minus(polys: Array, cutters: Array) -> Array:
	for c: PackedVector2Array in cutters:
		var kept: Array = []
		for p: PackedVector2Array in polys:
			kept.append_array(_cut(p, c))
		polys = kept
	return polys

## one piece less one cutter; a cutter wholly inside splits the piece through its middle first (estacion.gd's)
func _cut(p: PackedVector2Array, c: PackedVector2Array, depth := 0) -> Array:
	var res := Geometry2D.clip_polygons(p, c)
	var hole := false
	for r in res:
		if Geometry2D.is_polygon_clockwise(r):
			hole = true
	if not hole or depth > 3:
		return _outer(res)
	var lo := c[0]
	var hi := c[0]
	for q in c:
		lo = lo.min(q)
		hi = hi.max(q)
	var mx := (lo.x + hi.x) / 2.0
	var out: Array = []
	for half in [PackedVector2Array([Vector2(mx - 1e5, -1e5), Vector2(mx, -1e5), Vector2(mx, 1e5), Vector2(mx - 1e5, 1e5)]), PackedVector2Array([Vector2(mx, -1e5), Vector2(mx + 1e5, -1e5), Vector2(mx + 1e5, 1e5), Vector2(mx, 1e5)])]:
		for h: PackedVector2Array in _outer(Geometry2D.intersect_polygons(p, half)):
			out.append_array(_cut(h, c, depth + 1))
	return out

## the palm by the road (a low one, its fronds wide)
func _palm(p: Vector2, tall: float) -> void:
	var f := _to_frame(p)
	var o := Vector3(f.x, MapData.height(p) - level, f.y)
	drum(o - Vector3(0, 0.2, 0), 0.5, 0.42, tall + 0.2, 0x7a6448, 10)
	var top := o + Vector3(0, tall, 0)
	for i in range(30):
		var a := TAU * i / 30.0 + 0.3
		var up := 0.4 if (i % 2 == 0) else 0.0
		var dir := Vector3(cos(a), 0, sin(a))
		var ln := 3.0
		var mid := top + dir * ln * 0.5 + Vector3(0, ln * (0.3 + up * 0.5), 0)
		bar(top, mid, 0.38, 0.04, "palma")
		bar(mid, top + dir * ln + Vector3(0, -ln * (0.3 - up), 0), 0.26, 0.035, "palma")
	ball(top, 0.55, 0x6a5a3a, 0.8, 8, 4)
	solid(o + Vector3(0, 1.2, 0), Vector3(1.0, 2.4, 1.0))
	feet.append(p)

## Where a car stops to fill its tank at this station's pumps (Sistemas's tank, 0.4.3; the user, 8 Dec 2026: «un cilindro
## de objetivo... más pequeño y al lado de los surtidores»): one {"p": the stopped car's middle on the map, beside an
## island, "key": the precios.gd key of the station's unleaded 95} per island. Only the piece that built the pumps
## answers; the others give none. Sistemas's props.gd puts the small cylinder there.
func surtidores() -> Array:
	if pumps == 0:
		return []
	var sv := (ISLAND_V0 + ISLAND_V1) / 2.0                         # (level with the pumps)
	var su0 := float(ISLAND_U[0]) - ISLAND_W / 2.0 - 1.25           # (beside the first island, on the shop's side)...
	var su1 := (float(ISLAND_U[0]) + float(ISLAND_U[1])) / 2.0      # (...and between the two)
	return [{"p": CO + CU * su0 + CV * sv, "key": "pedroprix_sp95"}, {"p": CO + CU * su1 + CV * sv, "key": "pedroprix_sp95"}]

## Keep the pump providers in scene order across arrivals and changes of town.
func _enter_tree() -> void:
	if not is_in_group(&"matritellus_fuel_stations"):
		add_to_group(&"matritellus_fuel_stations")
