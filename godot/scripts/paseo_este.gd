extends "res://scripts/villacanas_norte.gd"
## The Paseo del Cristo, its east side between the fork of the Calle de Jose Maria Sevilla and the sports courts
## (oasis_deportes.gd). The user, 28 Dec 2026: «Paseo del Cristo». The map had two generic blocks there, bare earth up to
## the asphalt and none of the corner house. From Street View (November 2024) and the IGN's aerial photo:
##   norte_pe   the strip where the cars stand and its trees, the pavement; the long low house of the two wide windows,
##              and the two brick houses of two floors, that were two low walls
##   bar_pe     the walled garden with its big trees, the ochre house on the corner with the terrace before it
##   solar_pe   the low brick house over its garage, the plot with the works begun, its mesh, the pine
## The corner house stands 4.4 m further north than the real one, in its own garden: the game's Calle de Don Antonio de
## la Osa is wider than the real street and is not narrowed.
## No real name is painted: only what is sold. No rebake: the map's two blocks are left unpainted (quita_pe) and stand
## here with their own shape; their solids are the map's.

const PARTES_PE := ["norte_pe", "bar_pe", "solar_pe"]
## metres along the Paseo to the south (s) and out of its middle to the east (d)
const A_PE := Vector2(446.2, 650.2)
const S_PE := Vector2(-0.3555, 0.93467)
const N_PE := Vector2(0.93467, 0.3555)
const FACHADA_PE := 11.3                     # where the pavement ends
const LOSA_PE := {"norte_pe": [-25.3, 5.0, 8.6], "bar_pe": [5.0, 24.9, 9.7], "solar_pe": [44.62, 83.95, 9.3]}      # [from, to, where the pavement starts]
const CASA_PE := [44.56, 54.22, 11.25, 22.2]                    # the low brick house: s0, s1, d0, d1
const NAVE_PE := [-25.08, -15.32, 11.85, 26.3]
const BAR_PE := [15.12, 24.55, 11.6, 21.9]
const HUECOS_PE := {"norte_pe": [-20.4, -12.6, -10.0, -7.4, -1.7, 0.9], "bar_pe": [12.0], "solar_pe": [49.6, 55.4, 61.4, 67.4, 76.8]}
const LLENOS_PE := {"norte_pe": [4, 3], "bar_pe": [1, 1], "solar_pe": [3, 2]}      # [by day, at night]
const ARBOLES_PE := {                        # [s, d, kind, size, in a round pit]
	"norte_pe": [[-23.4, 5.9, 0, 1.0, true], [-4.55, 5.9, 0, 0.95, true]],
	"bar_pe": [[9.1, 6.3, 0, 1.3, true], [8.2, 15.0, 0, 1.05, false], [11.2, 14.2, 0, 1.15, false], [7.9, 20.2, 2, 1.0, false], [11.9, 20.6, 0, 1.15, false], [8.4, 25.4, 0, 0.95, false]],
	"solar_pe": [[63.4, 8.25, 0, 0.9, false], [67.9, 8.25, 0, 0.95, false], [72.5, 8.25, 3, 1.2, false], [80.6, 8.25, 0, 0.8, false]]}
const FAROLAS_PE := {"norte_pe": [Vector2(-14.6, 8.25)], "solar_pe": [Vector2(59.6, 8.9), Vector2(82.6, 8.9)]}
const POSTES_PE := [Vector2(-18.2, 9.0), Vector2(14.62, 10.5), Vector2(57.2, 10.6), Vector2(83.4, 10.7)]
## the corners of the map's two generic blocks, and the middle of the sloping roof of one
const ESQUINAS_PE := [Vector2(479.68, 636.22), Vector2(476.19, 645.29), Vector2(462.68, 640.07), Vector2(466.24, 631.02),
	Vector2(447.74, 708.73), Vector2(437.44, 704.95), Vector2(440.8, 695.8), Vector2(454.6, 700.85), Vector2(453.3, 704.38), Vector2(449.83, 703.11)]
const AGUAS_PE := Vector2(471.19, 638.14)

var mesas := 0

# ---------------- what of the map is not painted ----------------
static func _de_pe(p: Vector2) -> bool:
	for c: Vector2 in ESQUINAS_PE:
		if absf(c.x - p.x) < 0.06 and absf(c.y - p.y) < 0.06:
			return true
	return false
static func quita_pe(ends: Vector4) -> bool:
	return ends.x > 437.0 and ends.x < 480.0 and ends.y > 631.0 and ends.y < 709.0 and MapData.town == "" and _de_pe(Vector2(ends.x, ends.y)) and _de_pe(Vector2(ends.z, ends.w))
static func quita_techo_pe(r: Array) -> bool:
	return MapData.town == "" and _de_pe(Vector2(r[2], r[3])) and _de_pe(Vector2(r[4], r[5]))
static func quita_aguas_pe(r: Array) -> bool:
	return MapData.town == "" and AGUAS_PE.distance_to(Vector2(r[0], r[1])) < 0.1

static func pp(s: float, d := 0.0) -> Vector2:
	return A_PE + S_PE * s + N_PE * d

static func build_all(world) -> Array:
	var out: Array = []
	if MapData.town != "":
		return out
	for which: String in PARTES_PE:
		var place = load("res://scripts/paseo_este.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	_mats["cemento_pe"] = W._tmat(0xbdb7ab, "asphalt", 3.4)
	_mats["losas_pe"] = W._tmat(0xc9c3b6, "pavement", 1.6)
	_mats["ocre_pe"] = _glow(Tex.mat("painted_plaster_wall", Color(1.1, 0.8, 0.36)), 0.05)
	_mats["crema_pe"] = _glow(Tex.mat("painted_plaster_wall", Color(1.05, 0.96, 0.8)), 0.05)
	_mats["pie_pe"] = Tex.mat("granular_concrete", Color(0.92, 0.8, 0.68))
	var tile: String = Tex.pick("tiles") if Tex.pick("tiles") != "" else "clay_roof_tiles_02"
	_mats["teja_pe"] = Tex.mat(tile, Color(0.8, 0.72, 0.68), true, 1.6).duplicate()      # (weathered, as the roofs beside them)
	_mats["teja_pe"].cull_mode = BaseMaterial3D.CULL_DISABLED
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_pe"] = Tex.mat(orange, Color(1.32, 1.45, 1.5) if Tex.info(orange.get_slice("@", 0))["tint"] else Color(1.0, 0.95, 0.85))
	_mats["ladrillo_rosa"] = Tex.mat(orange, Color(1.24, 1.2, 1.24) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	lane.append([pp(-36.0), pp(100.0), 3.75])
	super.build_part(world, which)
	name = "PaseoEste_" + which
	what = "the east side of the Paseo del Cristo, " + which
	for q: Vector2 in FAROLAS_PE.get(which, []):
		var p := pp(q.x, q.y)
		var taken := false
		for l: Vector3 in W.lamp_spots:
			taken = taken or Vector2(l.x, l.z).distance_to(p) < 12.0
		if not taken:
			_lamp(p)
			home()
			_commit()

# ---------------- the ground ----------------
## the slope from the road up to the strip
func _subida_pe(s0: float, s1: float) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 3.0))
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		for r: Array in [[3.78, 0.012, 4.05, ALTO_VN - 0.012], [4.05, ALTO_VN - 0.012, 4.9, ALTO_VN - 0.012]]:
			var p := MapData.at(pp(a, r[0]), r[1])
			var q := MapData.at(pp(b, r[0]), r[1])
			var q2 := MapData.at(pp(b, r[2]), r[3])
			var p2 := MapData.at(pp(a, r[2]), r[3])
			tri(p, q, q2, "cemento_pe", Vector3.UP)
			tri(p, q2, p2, "cemento_pe", Vector3.UP)

## a flush kerb along the Paseo, its middle at `d`
func _bordillo_pe(s0: float, s1: float, d: float, high := 0.045) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 2.5))
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		var y0 := ALTO_VN - 0.06
		var y1 := ALTO_VN + high
		var u := Vector3(N_PE.x, 0, N_PE.y)
		quad(MapData.at(pp(a, d - 0.07), y1), MapData.at(pp(b, d - 0.07), y1), MapData.at(pp(b, d + 0.07), y1), MapData.at(pp(a, d + 0.07), y1), 0xb7b1a5, Vector3.UP)
		quad(MapData.at(pp(a, d - 0.07), y0), MapData.at(pp(b, d - 0.07), y0), MapData.at(pp(b, d - 0.07), y1), MapData.at(pp(a, d - 0.07), y1), 0xaaa498, -u)
		quad(MapData.at(pp(a, d + 0.07), y0), MapData.at(pp(b, d + 0.07), y0), MapData.at(pp(b, d + 0.07), y1), MapData.at(pp(a, d + 0.07), y1), 0xaaa498, u)

## the kerb on the asphalt's edge, as wide as aceras_esquinas.gd lays it before the neighbours; 3 mm over the two ends it leaves here
func _canto_pe(s0: float, s1: float) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 2.5))
	var out := -Vector3(N_PE.x, 0, N_PE.y)
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		quad(MapData.at(pp(a, 3.756), 0.052), MapData.at(pp(b, 3.756), 0.052), MapData.at(pp(b, 3.97), 0.079), MapData.at(pp(a, 3.97), 0.079), 0xcec8bb, Vector3.UP)
		quad(MapData.at(pp(a, 3.756), -0.075), MapData.at(pp(b, 3.756), -0.075), MapData.at(pp(b, 3.756), 0.052), MapData.at(pp(a, 3.756), 0.052), 0xcec8bb, out)
		quad(MapData.at(pp(a, 3.97), 0.05), MapData.at(pp(b, 3.97), 0.05), MapData.at(pp(b, 3.97), 0.079), MapData.at(pp(a, 3.97), 0.079), 0xcec8bb, -out)

func _suelo_norte_pe() -> void:
	_subida_pe(-25.3, 5.0)
	_lay([pp(-25.3, 4.1), pp(5.0, 4.1), pp(5.0, 8.6), pp(-25.3, 8.6)], "cemento_pe", ALTO_VN)
	_lay([pp(-25.3, 8.6), pp(5.0, 8.6), pp(5.0, FACHADA_PE + 0.4), pp(-4.9, FACHADA_PE + 0.4), pp(-4.9, 14.3), pp(-10.1, 14.3), pp(-10.1, FACHADA_PE + 0.4), pp(-25.3, FACHADA_PE + 0.5)], "losas_pe", ALTO_VN)
	_falda(pp(-25.3, 3.85), pp(-25.3, FACHADA_PE + 0.4), -S_PE * 0.7, ALTO_VN, -0.19, "cemento_pe")
	_no_furniture(ccw([pp(-25.3, 3.8), pp(5.0, 3.8), pp(5.0, FACHADA_PE), pp(-25.3, FACHADA_PE)]))

func _suelo_bar_pe() -> void:
	_subida_pe(5.0, 23.4)
	_lay([pp(5.0, 4.1), pp(23.4, 4.1), pp(24.9, 5.6), pp(24.9, 9.7), pp(5.0, 9.7)], "cemento_pe", ALTO_VN)
	_lay([pp(5.0, 9.7), pp(24.9, 9.7), pp(24.9, 11.75), pp(5.0, 11.75)], "losas_pe", ALTO_VN)
	_falda(pp(23.4, 4.1), pp(24.9, 5.6), (S_PE - N_PE) * 0.22, ALTO_VN, 0.008, "cemento_pe")
	_falda(pp(24.9, 5.6), pp(24.9, 11.75), S_PE * 0.28, ALTO_VN, 0.008, "cemento_pe")
	_lay([pp(5.3, 11.8), pp(15.1, 11.8), pp(15.0, 26.1), pp(15.0, 31.5), pp(9.5, 31.5), pp(5.3, 31.0)], "arcen", 0.02)
	_lay([pp(15.3, 21.8), pp(24.5, 21.8), pp(24.5, 26.2), pp(15.3, 26.2)], "patio_vn", 0.02)
	_no_furniture(ccw([pp(5.0, 3.8), pp(24.9, 3.8), pp(24.9, FACHADA_PE), pp(5.0, FACHADA_PE)]))

func _suelo_solar_pe() -> void:
	_subida_pe(44.62, 83.95)
	_lay([pp(44.62, 4.1), pp(83.95, 4.1), pp(83.95, 7.2), pp(44.62, 7.2)], "cemento_pe", ALTO_VN)
	_lay([pp(44.62, 7.2), pp(83.95, 7.2), pp(83.95, 9.3), pp(44.62, 9.3)], "arcen", ALTO_VN)
	_lay([pp(44.62, 9.3), pp(83.95, 9.3), pp(83.95, FACHADA_PE + 0.1), pp(44.62, FACHADA_PE + 0.1)], "losas_pe", ALTO_VN)
	_falda(pp(44.62, 3.9), pp(44.62, FACHADA_PE), -S_PE * 0.35, ALTO_VN, 0.02, "cemento_pe")
	_falda(pp(83.95, 3.9), pp(83.95, FACHADA_PE), S_PE * 0.35, ALTO_VN, 0.02, "cemento_pe")
	_lay([pp(54.3, FACHADA_PE + 0.1), pp(83.9, FACHADA_PE + 0.1), pp(83.9, 26.1), pp(48.3, 26.1), pp(48.3, 22.3), pp(54.3, 22.3)], "patio_vn", 0.03)
	_no_furniture(ccw([pp(44.62, 3.8), pp(83.95, 3.8), pp(83.95, FACHADA_PE), pp(44.62, FACHADA_PE)]))

# ---------------- pieces ----------------
## The roof of a house of four sides over the frame its front has set (x0..x1 along it, `deep` in), with its eaves
func _tejado_pe(ln: float, deep: float, top: float, rise: float, out := 0.42) -> void:
	box(-out, top - 0.02, -deep - out, ln + 2.0 * out, 0.07, deep + 2.0 * out, 0xc9b79c)
	_hip(0.0, ln, -deep, 0.0, top + 0.07, rise, out, maxf(0.0, deep - ln), "teja_pe")

func _pinta_arboles() -> void:
	for q: Array in ARBOLES_PE[parte]:
		var p := pp(q[0], q[1])
		if q[4]:
			_hoyo_vn(p)
		trees_put.append([p.x, p.y, q[2], q[3], q[0]])

# ---------------- the strip, and the low house ----------------
func _obra_norte_pe() -> void:
	_bordillo_pe(-25.3, 5.0, 8.6)
	_pinta_arboles()
	var a := pp(NAVE_PE[0], NAVE_PE[2])
	var b := pp(NAVE_PE[1], NAVE_PE[2])
	var deep: float = NAVE_PE[3] - NAVE_PE[2]
	var ln := face(a, b)
	var y := _span(a, b)
	var lo := minf(y.x, _span(pp(NAVE_PE[0], NAVE_PE[3]), pp(NAVE_PE[1], NAVE_PE[3])).x) - 0.6
	var g := y.y + ALTO_VN
	var top := g + 3.65
	pieces += 1
	box(0.0, lo, -deep, ln, top - lo, deep, "crema_pe")
	box(0.1, top - 0.02, -deep + 0.1, ln - 0.2, 0.06, deep - 0.2, "fibro_vn")
	for q: Array in [[-0.03, -0.22, ln + 0.06, 0.28], [-0.03, -deep - 0.03, ln + 0.06, 0.25]]:
		box(q[0], top, q[1], q[2], 0.1, q[3], 0xa9694c)
	# brick up to the ledge, the cream band over it
	for q: Array in [[0.0, 0.3], [2.9, 0.2], [4.3, 0.4], [6.0, 0.9], [9.3, ln - 9.3]]:
		box(q[0], lo + 0.3, 0.0, q[1], g + 2.8 - lo - 0.3, 0.05, "ladrillo_pe")
	box(-0.02, g + 2.8, 0.0, ln + 0.04, 0.1, 0.14, 0xa9694c)
	# two wide windows over their stone foot, the white door between them, the wide white gate
	for q: Array in [[0.3, 2.6], [4.7, 1.3]]:
		box(q[0], lo + 0.3, 0.0, q[1], g + 0.6 - lo - 0.3, 0.06, "pie_pe")
		box(q[0], g + 0.6, 0.0, q[1], 2.2, 0.03, 0xe3dfd3)
		box(float(q[0]) + 0.08, g + 0.68, 0.01, float(q[1]) - 0.16, 1.9, 0.035, 0x2d3a46)
		if float(q[1]) > 2.0:
			box(float(q[0]) + float(q[1]) / 2.0 - 0.03, g + 0.68, 0.02, 0.06, 1.9, 0.04, 0xe3dfd3)
	_puerta(3.22, g + 0.02, 0.96, 2.2, 0xf0efe9, 0xd9d2c2)
	_chapa(7.0, g + 0.02, 2.2, 2.6, 0xe9e7e0, 0xcfcabd)
	home()
	_chale_norte()
	_chale_sur()
	_hierbas([[pp(-25.0, 11.5), pp(-20.0, 11.5), 0.1]], 1.6, 81)

## a body of the brick houses: from `s0` to `s1`, `d0` to `d1`, `tall` over `g`; leaves its front's frame set
func _cuerpo_pe(s0: float, s1: float, d0: float, d1: float, g: float, tall: float, key) -> float:
	var ln := face(pp(s0, d0), pp(s1, d0))
	box(0.0, g - 1.2, -(d1 - d0), ln, tall + 1.2, d1 - d0, key)
	pieces += 1
	return ln

## a barred window with its frame of pale stone
func _ventana_pe(x: float, y: float, w: float, h: float, stone := 0xd9d2c2) -> void:
	box(x - 0.2, y - 0.17, 0.0, w + 0.4, h + 0.37, 0.028, stone)
	_win(x, y, w, h, 0.25, 0.03, true)

## a roof of one slope, from the eave (z1, y1) up to the wall behind (z0, y0), with its edge
func _faldon_pe(x0: float, x1: float, z0: float, y0: float, z1: float, y1: float) -> void:
	roof([Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)], "teja_pe")
	box(x0, y1 - 0.14, z1 - 0.1, x1 - x0, 0.12, 0.1, 0x8a4a30)

## The two brick houses of two floors side by side; the map has a low block for each, that stays inside
func _chale_norte() -> void:
	var g := _span(pp(-15.2, 11.75), pp(-4.85, 11.75)).y + ALTO_VN
	var ln := _cuerpo_pe(-15.24, -4.84, 14.3, 26.9, g, 6.5, "ladrillo_pe")
	_tejado_pe(ln, 12.6, g + 6.5, 1.7)
	for x: float in [1.3, 5.6, 8.2]:
		_ventana_pe(x, g + 4.75, 1.15, 1.2)
	# the porch between the front room and the neighbour: the door, a window, its brick post
	_puerta(5.65, g + 0.12, 1.0, 2.2, 0x6d4a30, 0xd9d2c2)
	_ventana_pe(7.6, g + 1.05, 1.5, 1.25)
	# (the front room and its roof well clear of the map's block, 3.2 m up and its own eaves over that)
	_cuerpo_pe(-15.24, -10.1, 11.7, 14.32, g, 3.5, "ladrillo_pe")
	box(0.0, g - 1.0, 0.0, 5.14, 1.45, 0.05, 0xb7b1a5)
	_ventana_pe(1.25, g + 1.05, 2.3, 1.3)
	box(6.9, g - 0.3, -0.4, 0.4, 3.4, 0.4, "ladrillo_pe")
	box(9.95, g - 0.3, -0.4, 0.42, 3.4, 0.4, "ladrillo_pe")
	box(5.14, g + 3.1, -0.38, 5.22, 0.4, 0.36, "ladrillo_pe")
	_faldon_pe(-0.02, 10.36, -2.6, g + 4.42, 0.42, g + 3.55)
	for q: Array in [[0.004, -1.0], [10.355, 1.0]]:
		quad(Vector3(q[0], g + 3.5, -2.6), Vector3(q[0], g + 3.5, 0.0), Vector3(q[0], g + 3.64, 0.0), Vector3(q[0], g + 4.38, -2.6), "ladrillo_pe", Vector3(q[1], 0, 0))
	home()

func _chale_sur() -> void:
	var g := _span(pp(-4.8, 11.75), pp(5.2, 11.75)).y + ALTO_VN
	var ln := _cuerpo_pe(-4.8, 2.5, 12.85, 26.95, g, 6.2, "ladrillo_rosa")
	_tejado_pe(ln, 14.1, g + 6.2, 1.6)
	for x: float in [0.95, 4.2]:
		_ventana_pe(x, g + 4.5, 1.45, 1.25, 0xb9a48c)
	_ventana_pe(0.95, g + 1.05, 1.9, 1.35, 0xb9a48c)
	var side := face(pp(2.5, 12.85), pp(2.5, 26.95))                  # (its bare white side, over the wing)
	box(0.02, g + 3.2, 0.0, side - 0.04, 3.0, 0.02, "blanco")
	# the wing on the right, a floor high
	_cuerpo_pe(2.48, 5.26, 14.0, 26.9, g, 3.4, "ladrillo_rosa")
	_ventana_pe(0.75, g + 1.05, 1.2, 1.3, 0xb9a48c)
	_faldon_pe(0.0, 3.05, -6.5, g + 5.45, 0.4, g + 3.45)
	tri(Vector3(2.776, g + 3.4, -6.5), Vector3(2.776, g + 3.4, 0.0), Vector3(2.776, g + 5.4, -6.5), "ladrillo_rosa", Vector3(1, 0, 0))
	# the porch, its two twisted columns and its little roof
	_cuerpo_pe(-0.3, 1.5, 11.5, 12.9, g, 3.35, "ladrillo_rosa")
	_puerta(0.4, g + 0.12, 1.0, 2.15, 0x5d3f2a, 0xb9a48c)
	for x: float in [-0.35, 2.15]:
		box(x - 0.17, g - 0.3, 0.33, 0.34, 0.75, 0.34, "ladrillo_rosa")
		for k in 14:
			var t := k * 0.9
			drum(Vector3(x + cos(t) * 0.035, g + 0.45 + k * 0.165, 0.5 + sin(t) * 0.035), 0.12, 0.12, 0.166, 0xa9694c, 8)
		box(x - 0.17, g + 2.76, 0.33, 0.34, 0.6, 0.34, "ladrillo_rosa")
	box(-0.55, g + 3.35, -1.35, 2.9, 0.1, 2.05, 0x8a4a30)
	_hip(-0.55, 2.35, -1.35, 0.7, g + 3.45, 0.8, 0.12, 0.0, "teja_pe")
	# the iron railing before the house, over its low wall
	for q: Array in [[-4.75, -0.9], [2.1, 5.2]]:
		var a := pp(q[0], 11.45)
		var b := pp(q[1], 11.45)
		var run := face(a, b)
		box(0.0, g - 0.8, -0.2, run, 1.2, 0.2, "ladrillo_rosa")
		box(-0.02, g + 0.4, -0.22, run + 0.04, 0.05, 0.24, 0xb9ab98)
		for h: float in [0.55, 1.7]:
			box(0.0, g + h, -0.12, run, 0.035, 0.035, 0x2c2c2e)
		var n := roundi(run / 0.16)
		for k in n + 1:
			box((run - 0.022) * k / n, g + 0.452, -0.113, 0.022, 1.38, 0.022, 0x2c2c2e)
		solid(_xf * Vector3(run / 2.0, g + 0.9, -0.1), Vector3(run, 2.0, 0.2), _xf.basis.get_euler().y)
		home()
		runs.append([a, b])
	home()

# ---------------- the garden, the corner house and its terrace ----------------
func _obra_bar_pe() -> void:
	_bordillo_pe(5.0, 14.6, 9.7)
	_pinta_arboles()
	# the garden's wall over its rubble foot, and the green door
	for q: Array in [[5.25, 12.95], [14.15, 15.12]]:
		_pared(pp(q[0], 11.55), pp(q[1], 11.55), 1.95, "revoco", 0xa39d91)
		_cinta(pp(q[0], 11.55), pp(q[1], 11.55), -0.4, 0.55, 0.05, "pie_pe")
		_canto(pp(q[0], 11.55), pp(q[1], 11.55), 0.55, 0.0, 0.05, "pie_pe")
	_portalon(pp(12.95, 11.68), pp(14.15, 11.68), 2.0, 0x3f6b4c, 0x2f523a)
	_pared(pp(5.3, 31.2), pp(9.6, 31.75), 2.1, "revoco", 0xa39d91)
	_bar_pe()
	_terraza_pe()
	# its yard behind, shut towards the side street
	_pared(pp(24.55, 21.9), pp(24.55, 26.25), 2.3, "ocre_pe", 0xb9ab98)
	_hierbas([[pp(5.6, 12.4), pp(14.6, 12.4), 0.5], [pp(5.8, 17.0), pp(14.4, 18.0), 1.0], [pp(6.0, 23.0), pp(14.4, 23.0), 1.0]], 0.9, 82)

func _bar_pe() -> void:
	var a := pp(BAR_PE[0], BAR_PE[2])
	var b := pp(BAR_PE[1], BAR_PE[2])
	var deep: float = BAR_PE[3] - BAR_PE[2]
	var ln := face(a, b)
	var y := _span(a, b)
	var lo := minf(y.x, _span(pp(BAR_PE[0], BAR_PE[3]), pp(BAR_PE[1], BAR_PE[3])).x) - 0.6
	var g := y.y + ALTO_VN
	var top := g + 6.05
	pieces += 1
	box(0.0, lo, -deep, ln, top - lo, deep, "ocre_pe")
	solid(_xf * Vector3(ln / 2.0, (lo + top) / 2.0, -deep / 2.0), Vector3(ln, top - lo, deep), _xf.basis.get_euler().y)
	_tejado_pe(ln, deep, top, 1.9, 0.5)
	# below: a small window, the white door, a barred window, the entrance under its white board, the wide barred window
	box(0.0, lo + 0.3, 0.0, 1.95, g + 0.5 - lo - 0.3, 0.05, "pie_pe")
	box(3.05, lo + 0.3, 0.0, 2.35, g + 0.5 - lo - 0.3, 0.05, "pie_pe")
	box(7.05, lo + 0.3, 0.0, ln - 7.05, g + 0.5 - lo - 0.3, 0.05, "pie_pe")
	_win(0.55, g + 1.35, 0.75, 0.75, 0.0, 0.0, true)
	box(0.5, g + 2.3, 0.0, 0.85, 0.55, 0.32, 0xe4e3dc)
	box(0.62, g + 2.36, 0.325, 0.42, 0.42, 0.015, 0x5a5d5f)
	_puerta(2.05, g + 0.02, 0.9, 2.1, 0xf1f0ea, 0xd8c08c)
	_win(3.65, g + 0.95, 1.2, 1.35, 0.0, 0.0, true)
	_win(7.5, g + 0.95, 1.55, 1.35, 0.0, 0.0, true)
	box(5.45, g - 0.1, 0.004, 1.5, 2.5, 0.035, 0xf1f0ea)
	box(5.57, g + 0.04, 0.02, 0.6, 2.16, 0.045, 0x27323a)
	box(6.23, g + 0.04, 0.02, 0.6, 2.16, 0.045, 0x1f272d)
	for k in 5:
		box(5.6 + k * 0.13, g + 0.75, 0.066, 0.02, 1.4, 0.02, 0xe9e8e2)
	box(5.6, g + 0.1, 0.066, 0.54, 0.62, 0.02, 0xe9e8e2)
	_cartel("BAR", 5.4, g + 2.5, 1.6, 0.42, 0xf0efe8, 0x3a3f42, 0.02)
	# above: the balcony's solid wall along most of the front, three windows with their blinds
	box(0.95, g + 3.0, 0.0, 7.5, 0.16, 0.95, 0xcdb47c)
	box(0.95, g + 3.16, 0.83, 7.5, 0.85, 0.12, "ocre_pe")
	for x: float in [0.95, 8.33]:
		box(x, g + 3.16, 0.0, 0.12, 0.85, 0.83, "ocre_pe")
	box(0.9, g + 4.01, 0.8, 7.6, 0.06, 0.18, 0xe6d9b4)
	_win(1.35, g + 4.0, 1.0, 1.25, 0.55)
	_win(4.0, g + 3.25, 1.3, 2.0, 0.6)
	_win(6.6, g + 4.0, 1.6, 1.25, 0.85)
	drum(Vector3(9.2, g - 0.05, 0.07), 0.045, 0.045, 6.0, 0xc7a85e, 7)
	# the side of the street of Don Antonio de la Osa
	var c := pp(BAR_PE[1], BAR_PE[2])
	var e := pp(BAR_PE[1], BAR_PE[3])
	var l2 := face(c, e)
	box(0.06, lo + 0.3, 0.0, l2 - 0.06, g + 0.5 - lo - 0.3, 0.05, "pie_pe")
	for q: Array in [[1.2, 1.1, 1.2], [4.4, 1.1, 1.2], [7.6, 0.9, 0.9]]:
		_win(q[0], g + 1.1, q[1], q[2], 0.4, 0.0, true)
		_win(q[0], g + 4.05, q[1], 1.2, 0.5)
	home()
	runs.append([a, b])
	runs.append([c, e])

## the terrace: grey posts, the pale sheets over them, the green cloth with what is served; white tables and chairs
func _terraza_pe() -> void:
	var a := pp(15.4, 5.3)
	var b := pp(22.3, 5.3)
	var ln := face(a, b)
	var y := _span(pp(15.4, 9.6), b).y + ALTO_VN
	var deep := 4.3
	for x: float in [0.0, ln / 2.0 - 0.04, ln - 0.08]:
		for z: float in [-deep, -0.08]:
			box(x, y - 0.3, z, 0.08, 2.92, 0.08, 0x8d9296)
			var s: Vector3 = _xf * Vector3(x + 0.04, y + 1.2, z + 0.04)
			solid(s, Vector3(0.1, 2.6, 0.1), _xf.basis.get_euler().y)
			feet.append(Vector2(s.x, s.z))
		box(x + 0.008, y + 2.62, -deep, 0.064, 0.07, deep, 0x8d9296)
	for z: float in [-deep, -deep / 2.0, -0.08]:
		box(0.0, y + 2.69, z, ln, 0.06, 0.07, 0x9aa0a4)
	box(-0.12, y + 2.752, -deep - 0.12, ln + 0.24, 0.035, deep + 0.24, 0xdcdcd4)
	for k in 9:
		box(0.35 + k * (ln - 0.7) / 8.0 - 0.02, y + 2.787, -deep - 0.12, 0.04, 0.02, deep + 0.24, 0xc6c6bd)
	box(-0.02, y + 2.2, 0.002, ln + 0.04, 0.48, 0.03, 0x1f5c49)
	_sign("TAPAS Y RACIONES", Vector3(ln / 2.0, y + 2.44, 0.045), 64, 0xf0ead2, 0.0052)
	home()
	for q: Array in [[16.9, 6.6, 0.1], [20.4, 6.7, -0.2], [17.0, 8.7, 0.3], [20.5, 8.8, 0.05], [23.35, 9.3, 0.7]]:
		_mesa_pe(pp(q[0], q[1]), q[2])

func _mesa_pe(p: Vector2, turn: float) -> void:
	mesas += 1
	var y := MapData.at(p, ALTO_VN).y
	var base := Transform3D(Basis(Vector3.UP, atan2(-S_PE.y, S_PE.x) + turn), Vector3(p.x, y, p.y))
	_xf = base
	box(-0.4, 0.7, -0.4, 0.8, 0.035, 0.8, 0xf0f0ec)
	box(-0.035, 0.03, -0.035, 0.07, 0.67, 0.07, 0xb9bcbd)
	box(-0.28, 0.0, -0.035, 0.56, 0.03, 0.07, 0xb9bcbd)
	box(-0.035, 0.0, -0.28, 0.07, 0.029, 0.56, 0xb9bcbd)
	solid(base * Vector3(0, 0.4, 0), Vector3(0.8, 0.8, 0.8), base.basis.get_euler().y)
	for k in 4:
		_xf = base * Transform3D(Basis(Vector3.UP, k * PI / 2.0 + 0.12 * (k % 3 - 1)), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.72))
		box(-0.22, 0.42, -0.21, 0.44, 0.035, 0.42, 0xf4f4f0)
		for v: Vector2 in [Vector2(-0.2, -0.19), Vector2(0.165, -0.19), Vector2(-0.2, 0.155), Vector2(0.165, 0.155)]:
			box(v.x, 0.0, v.y, 0.035, 0.42, 0.035, 0xe6e6e1)
		for x: float in [-0.21, -0.085, 0.04, 0.165]:
			box(x, 0.455, 0.18, 0.045, 0.36, 0.025, 0xf4f4f0)
		box(-0.22, 0.8, 0.175, 0.44, 0.06, 0.035, 0xf4f4f0)
	home()

# ---------------- the brick house, and the works begun ----------------
func _obra_solar_pe() -> void:
	_bordillo_pe(44.62, 83.95, 7.2)
	_canto_pe(44.3, 84.35)
	_bordillo_pe(44.62, 83.95, 9.3, 0.02)
	_pinta_arboles()
	_casa_pe()
	var d := FACHADA_PE + 0.1
	_pared(pp(54.3, d), pp(58.4, d), 2.3, "ladrillo_tapia", 0xa99480)
	_portalon(pp(58.4, d + 0.1), pp(60.4, d + 0.1), 2.15, 0x2f4a3a, 0x24392d)
	_pared(pp(60.4, d), pp(62.9, d), 2.3, "ladrillo_tapia", 0xa99480)
	face(pp(58.4, d + 0.1), pp(60.4, d + 0.1))
	var y := _span(pp(58.4, d), pp(60.4, d)).y
	box(0.2, y + 0.95, 0.09, 1.6, 0.8, 0.05, 0xe8ebe2)
	_sign("REFORMAS", Vector3(1.0, y + 1.52, 0.156), 64, 0x2c6a45, 0.0036)
	_sign("Y OBRAS", Vector3(1.0, y + 1.18, 0.156), 64, 0x2c6a45, 0.0036)
	home()
	_valla_pe(pp(62.9, d - 0.05), pp(83.85, d - 0.05))
	_pared(pp(54.2, 26.1), pp(74.25, 26.1), 2.2, "ladrillo_tapia", 0xa99480)
	_obra_empezada()
	for q: Array in [[63.35, 0.62, 1.25], [75.2, 0.7, 1.35]]:      # the meters' boxes of concrete
		face(pp(q[0], d + 0.45), pp(q[0] + 1.0, d + 0.45))
		var h := _h(pp(q[0], d + 0.45))
		box(0.0, h - 0.3, -0.35, q[1], float(q[2]) + 0.3, 0.35, 0xc3bcae)
		box(0.08, h + 0.45, 0.0, float(q[1]) - 0.16, 0.62, 0.015, 0x9b958a)
		solid(_xf * Vector3(float(q[1]) / 2.0, h + 0.5, -0.17), Vector3(q[1], 1.6, 0.35), _xf.basis.get_euler().y)
	home()
	var along := S_PE
	for q: Vector2 in POSTES_PE:
		_poste_vn(pp(q.x, q.y), along)
	_wires()
	_hierbas([[pp(45.5, 8.2), pp(83.0, 8.2), 0.8], [pp(63.5, 12.2), pp(83.0, 12.2), 0.5], [pp(69.0, 15.0), pp(83.0, 16.0), 1.6], [pp(69.0, 20.0), pp(83.0, 21.0), 1.8], [pp(55.0, 25.4), pp(83.0, 25.4), 0.5]], 0.7, 83)

## the low brick house over its garage: the stair to its door goes up between its two bodies, behind an iron gate
func _casa_pe() -> void:
	var a := pp(CASA_PE[0], CASA_PE[2])
	var b := pp(CASA_PE[1], CASA_PE[2])
	var deep: float = CASA_PE[3] - CASA_PE[2]
	var ln := face(a, b)
	var y := _span(a, b)
	var lo := minf(y.x, _span(pp(CASA_PE[0], CASA_PE[3]), pp(CASA_PE[1], CASA_PE[3])).x) - 0.6
	var g := y.y + ALTO_VN
	var top := g + 4.85
	var in_z := 2.4
	pieces += 1
	box(0.0, lo, -in_z, 4.7, top - lo, in_z, "ladrillo_pe")
	box(6.7, lo, -in_z, ln - 6.7, top - lo, in_z, "ladrillo_pe")
	box(0.0, lo, -deep, ln, top - lo, deep - in_z, "ladrillo_pe")
	_tejado_pe(ln, deep, top, 1.7)
	box(7.4, top + 0.6, -5.2, 0.62, 1.5, 0.62, "ladrillo_pe")
	box(7.34, top + 2.1, -5.26, 0.74, 0.08, 0.74, 0xb9ab98)
	box(4.7, g + 3.25, -0.26, 2.0, top - g - 3.27, 0.26, "ladrillo_pe")      # (the beam over the stair)
	# the left body: the grey foot with the cellar's window, the wide barred window
	box(0.0, lo + 0.3, 0.0, 4.7, g + 0.85 - lo - 0.3, 0.05, 0xa9a69d)
	_win(1.15, g + 0.28, 2.1, 0.42, 0.0, 0.05, true)
	_win(1.1, g + 2.55, 2.3, 1.2, 0.3, 0.0, true)
	# the right one: the garage under the window
	box(6.7, lo + 0.3, 0.0, 0.25, g + 0.85 - lo - 0.3, 0.05, 0xa9a69d)
	box(9.32, lo + 0.3, 0.0, ln - 9.32, g + 0.85 - lo - 0.3, 0.05, 0xa9a69d)
	_chapa(7.05, g + 0.02, 2.15, 2.05, 0x4a3a30, 0x7d6a58, 0.0)
	_win(7.5, g + 2.75, 1.25, 1.1, 0.0, 0.0, true)
	box(9.36, g + 1.0, 0.0, 0.26, 0.42, 0.07, 0xe5e4dd)
	# the stair, the door behind its curtain, the iron gate
	for k in 6:
		box(4.7, g - 0.1 + k * 0.18, -in_z, 2.0, 0.18, in_z - 0.25 - k * 0.27, 0xb98a68)
	box(5.15, g + 0.98, -in_z, 1.05, 2.15, 0.05, 0x6d4a30)
	box(5.21, g + 1.0, -in_z + 0.052, 0.93, 2.05, 0.02, 0xe7ddc4)
	box(4.72, g + 0.06, 0.0, 1.96, 0.045, 0.045, 0x26262a)
	box(4.72, g + 1.1, 0.0, 1.96, 0.045, 0.045, 0x26262a)
	for k in 13:
		var x := 4.74 + k * 0.157
		var t := (x - 5.68) / 0.98
		box(x, g + 0.107, 0.012, 0.022, 0.992, 0.022, 0x26262a)
		box(x, g + 1.146, 0.012, 0.022, 0.25 + 0.5 * sqrt(maxf(0.0, 1.0 - t * t)), 0.022, 0x26262a)
	# the part behind
	var c := pp(44.5, 22.2)
	var e := pp(48.15, 22.2)
	var l2 := face(c, e)
	box(0.0, lo, -3.65, l2, g + 3.7 - lo, 3.64, "ladrillo_pe")
	box(-0.05, g + 3.7, -3.7, l2 + 0.1, 0.1, 3.69, 0xc9b79c)
	home()

## the mesh along the plot, over its thin posts
func _valla_pe(a: Vector2, b: Vector2) -> void:
	pieces += 1
	var n := roundi(a.distance_to(b) / 2.6)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var h0 := _h(p)
		var h1 := _h(q)
		quad(Vector3(0, h0 + 0.08, 0), Vector3(run, h1 + 0.08, 0), Vector3(run, h1 + 1.75, 0), Vector3(0, h0 + 1.75, 0), "malla", Vector3(0, 0, 1))
		for v: float in [0.1, 0.6, 1.17, 1.75]:
			bar(Vector3(0, h0 + v, 0), Vector3(run, h1 + v, 0), 0.02, 0.02, 0x8f9494)
		for k in range(1, 8):
			var t := k / 8.0
			bar(Vector3(run * t, lerpf(h0, h1, t) + 0.1, 0), Vector3(run * t, lerpf(h0, h1, t) + 1.75, 0), 0.01, 0.01, 0x8f9494)
		for x: float in ([0.0, run] if i == n - 1 else [0.0]):
			box(x - 0.025, lerpf(h0, h1, x / run) - 0.3, -0.045, 0.05, 2.12, 0.05, 0x7d8383)
		solid(_xf * Vector3(run / 2.0, (h0 + h1) / 2.0 + 0.9, 0.0), Vector3(run + 0.02, 2.0, 0.1), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## a house begun and left at its first slab: brick walls, an opening held up with timbers
func _obra_empezada() -> void:
	var a := pp(56.0, 14.6)
	var b := pp(68.2, 14.6)
	var ln := face(a, b)
	var deep := 8.4
	var y := _span(a, b)
	var lo := minf(y.x, _span(pp(56.0, 23.0), pp(68.2, 23.0)).x) - 0.5
	var g := y.y + 0.1
	pieces += 1
	box(0.0, lo, -deep, ln, g - lo, deep, "hormigon")
	for q: Array in [[0.0, 2.9, 2.75], [2.9, 1.5, 1.0], [4.4, 3.4, 2.75]]:
		box(q[0], g, -0.24, q[1], q[2], 0.24, "ladrillo_tapia")
	box(2.8, g + 2.1, -0.235, 1.7, 0.65, 0.23, "hormigon")
	box(0.0, g, -deep, 0.24, 2.75, deep - 0.24, "ladrillo_tapia")
	box(ln - 0.24, g, -deep, 0.24, 2.75, deep - 0.3, "ladrillo_tapia")
	box(0.24, g, -deep, ln - 0.48, 2.75, 0.24, "ladrillo_tapia")
	box(7.56, g, -deep + 0.24, 0.24, 2.75, deep - 0.48, "ladrillo_tapia")
	box(-0.25, g + 2.75, -deep - 0.25, ln + 0.5, 0.28, deep + 0.5, "hormigon")
	for x: float in [0.0, 3.9, 7.6, ln - 0.26]:                    # (the pillars' beginnings over the slab, with their iron)
		for z: float in [-deep, -0.28]:
			box(x, g + 3.03, z, 0.26, 0.55, 0.26, "hormigon")
			for w: float in [0.05, 0.19]:
				box(x + w, g + 3.58, z + w, 0.02, 0.6, 0.02, 0x7a4a34)
	for i in 5:                                                    # the timbers
		for z: float in [-0.35, -2.4]:
			box(8.1 + i * 0.86, g, z, 0.09, 2.62, 0.09, [0xb08a58, 0xa07a4a][i % 2])
	for z: float in [-0.38, -2.43]:
		box(7.82, g + 2.62, z, ln - 8.08, 0.125, 0.15, 0xa8824f)
	solid(_xf * Vector3(ln / 2.0, g + 1.4, -deep / 2.0), Vector3(ln, 3.6, deep), _xf.basis.get_euler().y)
	home()
	# what lies about: pallets of bricks, sand, concrete rings, boards
	for q: Array in [[70.6, 14.6, 1.1, 1.0, 0.95, 0xa8553a], [72.3, 14.9, 1.1, 1.0, 0.6, 0xa8553a], [71.4, 18.6, 2.6, 0.9, 0.35, 0xa88a5c], [79.0, 23.6, 1.2, 1.0, 0.9, 0xb9b3a7]]:
		var p := pp(q[0], q[1])
		_bulto(p, q[2], q[3], q[4], q[5])
	for q: Array in [[77.2, 15.4], [78.7, 15.9]]:
		var p := pp(q[0], q[1])
		var o := MapData.at(p, -0.05)
		drum(o, 0.55, 0.55, 0.85, 0xbdb7ab, 14)
		drum(o + Vector3.UP * 0.85, 0.44, 0.44, 0.012, 0x4a4742, 14)
		solid(o + Vector3.UP * 0.4, Vector3(0.95, 1.0, 0.95))
	var s := pp(75.2, 20.6)
	ball(MapData.at(s, -0.25), 1.7, 0xc9b184, 0.55, 14, 7)
	solid(MapData.at(s, 0.2), Vector3(2.4, 0.9, 2.4))

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return not HUECOS_PE[parte].is_empty()

func makes() -> Array:
	return ["panda", "julietta", "cuatrolatas"]

func bays() -> int:
	return HUECOS_PE[parte].size()

func wanted(hour: float) -> int:
	return LLENOS_PE[parte][0 if hour >= 8.0 and hour < 22.0 else 1]

## nose to the pavement; before the plot, one behind the other along the kerb
func bay(i: int, kind: String) -> Array:
	var s: float = HUECOS_PE[parte][i]
	if parte == "solar_pe":
		return [pp(s, 5.75), atan2(S_PE.x, S_PE.y)]
	return [pp(s, 8.45 - float(CarS.SPECS[kind]["len"]) / 2.0), atan2(N_PE.x, N_PE.y)]
