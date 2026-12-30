extends "res://scripts/antigua_buen.gd"
## The Calle de los Ángeles where the town ends, between the Calle de Santiago Apóstol and the Bajada del Florido (fourth
## tour with Street View, the eleventh place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras esperas el turno»).
## The map had the street running between two bare fields. From Street View (November 2024) and today's aerial:
##   tapial       the wall of rammed earth on the corner, with its tiles on top, and the grey shed with the sheet gate
##   solar        the fenced plot: its low wall, the wire with the green cloth, the dry grass, the hedge of the next garden
##   talud        the cut of earth across the street with its dry bushes, the ploughed field above it, the crossing
##   ladrillo     the long brick wall that goes off to the fields beside the terrace
##   descampado   the plot of weeds after the terrace, its path, its post and its sign
## The houses are casas_calles.gd's (sap_*, ang4_*, ang_26...), and none is moved.
## an(s, d): metres up the street from its crossing with Santiago Apóstol, metres out from its middle to the east.

const PARTES_AN := ["tapial", "solar", "talud", "ladrillo", "descampado"]
const AN0 := Vector2(-688.0, -122.5)
const AN_U := Vector2(0.656646, -0.754199)
const TAPIA_D := 5.75                                  # the line of the walls to the east (that of ang4_27v's)
const TAPIAL_S := [1.2, 20.62]
const TAPIAL_ALTO := 2.7
const ESQUINA_AN := [3.2, 12.82]                       # where the corner's wall meets sap_24
const COBERTIZO_AN := [20.62, 27.7, 9.2]               # the grey shed: from, to, its back
const PORTON_AN := [23.3, 26.35]
const MALLA_S := [27.74, 72.76]
const PASTO := [[28.9, 6.2], [72.3, 6.2], [74.2, 40.5], [70.0, 52.4], [63.0, 56.6], [54.0, 57.0], [43.5, 42.0], [31.2, 20.0], [28.9, 10.5]]
const LINDE_AN := [[73.2, 6.75], [75.2, 38.5]]         # the next garden's edge
const HIGUERAS := [[56.5, 38.0], [63.0, 45.8], [58.2, 47.4]]
const PALMERAS_AN := [[76.0, 8.2, 4.3], [87.4, 7.85, 4.7]]
const TALUD_S := [5.4, 53.4]
## across the bank: [d, how high over the ground]
const PERFIL_AN := [[-5.35, -0.22], [-5.85, 0.42], [-6.5, 0.92], [-7.4, 1.14], [-9.5, 1.0], [-12.5, 0.52], [-15.4, -0.1]]
const LABOR_AN := [[11.5, -16.3], [34.0, -16.3], [30.5, -55.0], [17.0, -53.5], [11.5, -45.5]]
const PASO_AN := 51.5
const LADRILLO_AN := [[43.7, -52.6], [55.5, -6.2], [70.05, -6.2]]
const LADRILLO_ALTO := 3.0
const JARDIN_AN := [[53.5, -35.3], [60.4, -33.0], [58.7, -10.2]]
const DESCAMPADO_AN := [[90.0, -5.7], [106.6, -5.9], [106.6, -9.4], [100.0, -11.6], [90.0, -10.0]]
const SENDA_AN := [[103.6, -6.2], [104.6, -14.5], [109.6, -27.5], [111.4, -40.0]]
const POSTE_AN := [106.9, -6.7]
const FAROLA_AN := [14.6, 5.2]
## the neighbours' cars: [s, d, 1 up the street, -1 down it]
const SITIOS_AN := {"descampado": [[92.4, -4.95, 1]]}

static func an(s: float, d := 0.0) -> Vector2:
	return AN0 + AN_U * s + Vector2(-AN_U.y, AN_U.x) * d

static func puntos_an(l: Array) -> Array:
	return l.map(func(q): return an(q[0], q[1]))

## how high the bank stands over the ground there
static func alto_an(s: float, i: int) -> float:
	var up: float = PERFIL_AN[i][1]
	if up <= 0.0:
		return up
	var k := smoothstep(float(TALUD_S[0]), float(TALUD_S[0]) + 4.5, s) * (1.0 - smoothstep(float(TALUD_S[1]) - 5.0, float(TALUD_S[1]), s))
	return lerpf(-0.12, up + 0.13 * sin(s * 0.55 + i * 1.3) + 0.08 * sin(s * 1.7 + i * 2.1), k)

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_AN:
		var place = load("res://scripts/angeles_fin.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Angeles_" + which
	what = "the end of the Calle de los Ángeles, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.02, 0.78, 0.66) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	_mats["tapial_an"] = W._tmat(0xb58258, "tierra", 1.9)
	_mats["junta_an"] = W._tmat(0xc9a47c, "tierra", 0.8)
	_mats["zocalo_an"] = W._tmat(0xc4a583, "tierra", 1.2)
	_mats["revoco_an"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.66, 0.56))
	_mats["gris_an"] = Tex.mat("painted_plaster_wall", Color(0.7, 0.66, 0.6))
	_mats["pasto_an"] = W._tmat(0xcbb483, "tierra", 2.4)
	_mats["tierra_an"] = W._tmat(0xcaa873, "tierra", 2.1)
	_mats["corte_an"] = W._tmat(0xcfa970, "tierra", 1.5)
	_mats["labor_an"] = W._tmat(0xb89a68, "tierra", 1.6)
	_mats["senda_an"] = W._tmat(0xcdb38a, "tierra", 1.7)
	_mats["arcen"] = W._tmat(0xb39a70, "tierra", 1.6)
	_mats["seto_an"] = W._tmat(0x3f5a2e, "leaf", 1.2)
	_mats["mata_an"] = W._tmat(0x8b7d55, "leaf", 1.2)
	_mats["mata_verde"] = W._tmat(0x6f7a44, "leaf", 1.2)
	_mats["palma_an"] = W._tmat(0x557536, "leaf", 1.2)
	_mats["malla_verde_an"] = Tex.mat("painted_plaster_wall", Color(0.13, 0.5, 0.37))
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["red"] = _alambre()
	lane = [[an(0.0), an(95.3), 3.75], [an(95.3), an(111.7, -1.4), 3.75]]
	_build_street_shell()
	if parte == "tapial":
		_senal_an(an(2.4, 5.2), -AN_U, "aviso", 30)
	if parte == "solar":
		_senal_an(an(48.2, 5.15), -AN_U, "peatones")
	if parte == "talud":
		_senal_an(an(54.9, -4.95), AN_U, "peatones")
	if parte == "descampado":
		_senal_an(an(100.6, -5.75), AN_U, "aviso", 30)
	if parte == "tapial" and _farola_cabe_an(an(FAROLA_AN[0], FAROLA_AN[1])):
		_lamp(an(FAROLA_AN[0], FAROLA_AN[1]))
		home()
		_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _farola_cabe_an(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 10.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 10.0:
			return false
	return true

## old tiles laid across the top of a wall, two to each course, falling to both sides
func _tejas_an(a: Vector2, b: Vector2, tall: float, thick: float) -> void:
	home()
	var u := (b - a).normalized()
	var out := Vector2(-u.y, u.x)
	var ln := a.distance_to(b)
	var n := maxi(1, roundi(ln / 0.24))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9511
	for i in n:
		var p := a + u * ln * (i + 0.5) / n
		var y := _h(p) + tall + 0.07
		var mid := p - out * thick / 2.0
		var hex: int = [0xa9764f, 0x9a6a49, 0xb58a63, 0x8d7258][rng.randi() % 4]
		var sway := rng.randf_range(-0.015, 0.015)
		for s: float in [1.0, -1.0]:
			var q := mid + out * s * (thick / 2.0 + 0.16)
			bar(Vector3(mid.x, y + 0.15 + sway, mid.y), Vector3(q.x, y + 0.02 + sway, q.y), 0.19, 0.06, hex)

# ---------------- the corner of rammed earth and the shed ----------------
func _suelo_tapial() -> void:
	pass

func _obra_tapial() -> void:
	var a := an(TAPIAL_S[1], TAPIA_D)
	var b := an(TAPIAL_S[0], TAPIA_D)
	var c := an(ESQUINA_AN[0], ESQUINA_AN[1])
	for w: Array in [[a, b], [b, c]]:
		_pared(w[0], w[1], TAPIAL_ALTO, "tapial_an", 0xa08a70, 0.4)
		_tejas_an(w[0], w[1], TAPIAL_ALTO, 0.4)
		_cinta(w[0], w[1], -0.3, 0.72, 0.03, "zocalo_an")
		_canto(w[0], w[1], 0.72, 0.0, 0.03, "zocalo_an")
		var u: Vector2 = ((w[1] as Vector2) - w[0]).normalized()
		var ln: float = (w[0] as Vector2).distance_to(w[1])
		for k in 2:                                          # the courses of the mould, and its joints
			_cinta(w[0], w[1], 1.36 + k * 0.68, 1.4 + k * 0.68, 0.01, "junta_an")
		for k in 3:
			var x := 0.7 + (k % 2) * 0.75
			while x < ln - 0.4:
				var lo := 0.74 + k * 0.68 - (0.02 if k == 0 else 0.0)
				_cinta((w[0] as Vector2) + u * x, (w[0] as Vector2) + u * (x + 0.05), lo, minf(lo + 0.62, 2.68), 0.01, "junta_an")
				x += 1.5
	for q: Array in [[17.6, 18.5, 0.75], [11.4, 12.6, 0.75], [7.3, 7.9, 0.75], [3.1, 4.6, 1.42]]:      # where it was mended with mortar
		_cinta(an(q[1], TAPIA_D), an(q[0], TAPIA_D), q[2], 2.62, 0.022, "revoco_an")
	_cobertizo_an()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9501
	for i in 22:                                             # what grows at the wall's foot
		_tuft(an(rng.randf_range(2.0, 22.5), TAPIA_D - rng.randf_range(0.12, 0.24)), rng.randf_range(0.07, 0.2), rng)

func _cobertizo_an() -> void:
	var s0: float = COBERTIZO_AN[0]
	var s1: float = COBERTIZO_AN[1]
	var back: float = COBERTIZO_AN[2]
	var tall := 3.02
	_pared(an(s1, TAPIA_D), an(PORTON_AN[1], TAPIA_D), tall, "gris_an", 0x9c9284, 0.24)
	_pared(an(PORTON_AN[0], TAPIA_D), an(s0, TAPIA_D), tall, "gris_an", 0x9c9284, 0.24)
	_portalon(an(PORTON_AN[1], TAPIA_D + 0.12), an(PORTON_AN[0], TAPIA_D + 0.12), 2.8, 0x9ba4a9, 0x5d3b2c)
	var ln := face(an(PORTON_AN[1], TAPIA_D), an(PORTON_AN[0], TAPIA_D))
	var y := _span(an(PORTON_AN[1], TAPIA_D), an(PORTON_AN[0], TAPIA_D)).y
	box(0.0, y + 2.82, -0.23, ln, 0.27, 0.22, "gris_an")
	for x: float in [ln * 0.26, ln * 0.5, ln * 0.74]:        # its four leaves
		box(x - 0.025, y + 0.08, -0.04, 0.05, 2.68, 0.03, 0x5d3b2c)
	home()
	_pared(an(s0 + 0.02, TAPIA_D + 0.26), an(s0 + 0.02, back), 2.7, "gris_an", 0x9c9284, 0.2)
	_pared(an(s1 - 0.02, back), an(s1 - 0.02, TAPIA_D + 0.26), 2.7, "gris_an", 0x9c9284, 0.2)
	_pared(an(s0, back), an(s1, back), 2.7, "gris_an", 0x9c9284, 0.2)
	var top := -INF                                          # one sheet of uralita over it, falling to the back
	for q: Array in [[s0, TAPIA_D], [s1, TAPIA_D], [s0, back], [s1, back]]:
		top = maxf(top, _h(an(q[0], q[1])))
	var f0 := an(s0 - 0.1, TAPIA_D - 0.22)
	var f1 := an(s1 + 0.1, TAPIA_D - 0.22)
	var r0 := an(s0 - 0.1, back + 0.2)
	var r1 := an(s1 + 0.1, back + 0.2)
	for s: float in [1.0, -1.0]:
		var o := Vector3.UP * s * 0.015
		quad(Vector3(f0.x, top + 3.3, f0.y) + o, Vector3(f1.x, top + 3.3, f1.y) + o, Vector3(r1.x, top + 2.95, r1.y) + o, Vector3(r0.x, top + 2.95, r0.y) + o, "fibro", Vector3.UP * s,
			[Vector2(0, 0), Vector2(s1 - s0, 0), Vector2(s1 - s0, back - TAPIA_D), Vector2(0, back - TAPIA_D)])
	var turn := atan2(-AN_U.y, AN_U.x)
	var m := an((s0 + s1) / 2.0, (TAPIA_D + back) / 2.0)
	solid(Vector3(m.x, top + 3.1, m.y), Vector3(s1 - s0, 0.3, back - TAPIA_D), turn)
	W.street_plots.append({"id": "angeles_cobertizo", "cleared": ccw([an(s0, TAPIA_D), an(s1, TAPIA_D), an(s1, back), an(s0, back)])})

# ---------------- the fenced plot ----------------
func _suelo_solar() -> void:
	_plancha(puntos_an(PASTO), "pasto_an", 0.02, "angeles_solar")

func _obra_solar() -> void:
	var a := an(MALLA_S[1], TAPIA_D)
	var b := an(MALLA_S[0], TAPIA_D)
	_pared(a, b, 1.05, "revoco_an", 0x9a8871, 0.24)
	_alambrada(a, b, 1.12, 2.45, true, 2.9, -0.12)
	_cinta(a, b, 1.13, 1.98, -0.07, "malla_verde_an")
	_cinta(a, b, 1.13, 1.98, -0.17, "malla_verde_an", true)
	var in_ := Vector2(-AN_U.y, AN_U.x) * 0.12
	_tope(a + in_, b + in_, 2.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9521
	var c := an(LINDE_AN[0][0], LINDE_AN[0][1])
	var e := an(LINDE_AN[1][0], LINDE_AN[1][1])
	_pared(e, c, 1.0, "revoco_an", 0x9a8871, 0.2)
	_seto_an(c + AN_U * 0.75, e + AN_U * 0.75, 0.6, 1.9, rng)
	for q: Array in PALMERAS_AN:
		_palmera_an(an(q[0], q[1]), q[2])
	for q: Array in HIGUERAS:
		var p := an(q[0], q[1])
		trees_put.append([p.x, p.y, 0, 0.62, 1.1])
	_prado(puntos_an([[29.6, 6.8], [71.6, 6.8], [73.0, 38.0], [56.0, 38.0], [44.0, 38.0], [32.0, 18.0]]), 380, 9522, 0.12, 0.4, 0.1)
	home()
	for i in 34:
		_tuft(an(rng.randf_range(28.5, 72.0), TAPIA_D - rng.randf_range(0.1, 0.22)), rng.randf_range(0.06, 0.17), rng)

## a hedge let grow, in lumps
func _seto_an(a: Vector2, b: Vector2, r: float, tall: float, rng: RandomNumberGenerator) -> void:
	home()
	var ln := a.distance_to(b)
	var n := maxi(2, roundi(ln / (r * 1.3)))
	for i in n:
		var o := MapData.at(a.lerp(b, (i + 0.5) / n) + Vector2(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.1, 0.1)))
		var h := tall * rng.randf_range(0.82, 1.12)
		ball(o + Vector3.UP * h * 0.45, r * rng.randf_range(0.9, 1.1), "seto_an", h * 0.55 / r, 8, 5)
	var d := b - a
	var m := maxi(1, ceili(ln / 4.0))
	for i in m:
		solid(MapData.at(a.lerp(b, (i + 0.5) / m), tall * 0.45), Vector3(ln / m, tall, r * 1.4), atan2(-d.y, d.x))

func _palmera_an(p: Vector2, tall: float) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9531
	var o := MapData.at(p)
	drum(o - Vector3.UP * 0.2, 0.34, 0.27, tall + 0.2, 0x7d6448, 9)
	for k in 6:
		drum(o + Vector3.UP * (0.4 + k * tall / 6.5), 0.37 - k * 0.012, 0.31 - k * 0.012, 0.2, 0x6a543c, 9)
	var top := o + Vector3.UP * tall
	ball(top, 0.42, "palma_an", 0.8, 7, 4)
	for i in 24:
		var t := TAU * i / 24.0 + rng.randf_range(-0.1, 0.1)
		var up := rng.randf_range(0.0, 1.0)
		var out := Vector3(cos(t), 0, sin(t))
		var side := Vector3(-out.z, 0, out.x)
		var spine: Array = [top, top + out * 0.9 + Vector3.UP * (0.3 + up * 0.7), top + out * 1.8 + Vector3.UP * (up * 0.8), top + out * 2.5 + Vector3.UP * (up * 0.8 - 1.0)]
		var half: Array = [0.05, 0.24, 0.27, 0.03]
		for k in 3:
			for s: float in [1.0, -1.0]:
				quad(spine[k] - side * half[k], spine[k] + side * half[k], spine[k + 1] + side * half[k + 1], spine[k + 1] - side * half[k + 1], "palma_an", (Vector3.UP + out * 0.3) * s,
					[Vector2(0, k), Vector2(1, k), Vector2(1, k + 1), Vector2(0, k + 1)] if _con_uv("palma_an") else null)
	solid(o + Vector3.UP * tall / 2.0, Vector3(0.55, tall, 0.55))
	feet.append(p)

## the signs on their galvanised posts: the bump with its speed, the crossing
func _senal_an(p: Vector2, to: Vector2, kind: String, kmh := 0) -> void:
	_street_post(_draw_senal_an.bind(p,to,kind,kmh))

func _draw_senal_an(p: Vector2, to: Vector2, kind: String, kmh := 0) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), Vector3(p.x, _h(p) + 0.05, p.y))
	box(-0.03, -0.3, -0.07, 0.06, 2.95, 0.05, 0x9a9d9e)
	if kind == "peatones":
		box(-0.33, 2.02, -0.02, 0.66, 0.66, 0.02, 0xf1f0ea)
		box(-0.3, 2.05, 0.0, 0.6, 0.6, 0.008, 0x1f58a8)
		tri(Vector3(-0.24, 2.12, 0.018), Vector3(0.24, 2.12, 0.018), Vector3(0, 2.58, 0.018), 0xf4f3ee, Vector3(0, 0, 1))
		box(-0.028, 2.27, 0.02, 0.056, 0.13, 0.008, 0x1d1f22)
		box(-0.075, 2.155, 0.02, 0.045, 0.1, 0.008, 0x1d1f22)
		box(0.03, 2.155, 0.02, 0.045, 0.1, 0.008, 0x1d1f22)
	else:
		for ring_: Array in [[0.42, 0.0, 0xc1272d], [0.29, 0.012, 0xf4f3ee]]:
			var o := Vector3(0, 2.52, float(ring_[1]))
			var r: float = ring_[0]
			tri(o + Vector3(-r * 0.87, -r * 0.5, 0), o + Vector3(r * 0.87, -r * 0.5, 0), o + Vector3(0, r, 0), ring_[2], Vector3(0, 0, 1))
		tri(Vector3(-0.365, 2.31, -0.012), Vector3(0.365, 2.31, -0.012), Vector3(0, 2.94, -0.012), 0x9a9d9e, Vector3(0, 0, -1))
		tri(Vector3(-0.12, 2.42, 0.022), Vector3(0.12, 2.42, 0.022), Vector3(0, 2.52, 0.022), 0x1d1f22, Vector3(0, 0, 1))
	if kmh > 0:
		for back: bool in [false, true]:
			for i in 16:
				var a := i * TAU / 16.0
				var b := (i + 1) * TAU / 16.0
				for ring_: Array in ([[0.29, -0.012, 0x9a9d9e]] if back else [[0.29, 0.0, 0xc1272d], [0.215, 0.012, 0xf4f3ee]]):
					var o := Vector3(0, 1.98, float(ring_[1]))
					tri(o, o + Vector3(cos(a), sin(a), 0) * float(ring_[0]), o + Vector3(cos(b), sin(b), 0) * float(ring_[0]), ring_[2], Vector3(0, 0, -1 if back else 1))
		_text(str(kmh), Vector3(0, 1.98, 0.03), 48, 0x1d1f22, 0.0052)
	home()
	solid(MapData.at(p, 1.4), Vector3(0.08, 2.8, 0.08))
	feet.append(p)

# ---------------- the bank across the street ----------------
func _suelo_talud() -> void:
	_plancha(puntos_an(LABOR_AN), "labor_an", 0.02, "angeles_labor")
	# the earth the rain brings down, over half the pavement
	var borde: Array = []
	for i in 21:
		var s := lerpf(6.0, 69.0, i / 20.0)
		borde.append([s, -4.62 - 0.16 * sin(s * 0.9) - 0.1 * sin(s * 2.3)])
	_plancha(puntos_an(borde + [[69.0, -5.5], [6.0, -5.5]]), "tierra_an", -0.045, "angeles_derrame")

func _obra_talud() -> void:
	_monte_an()
	home()
	for k in 7:                                              # the crossing's bars
		var d := -3.15 + k * 1.05
		paved += _lay_map(ccw([an(PASO_AN - 1.8, d - 0.25), an(PASO_AN + 1.8, d - 0.25), an(PASO_AN + 1.8, d + 0.25), an(PASO_AN - 1.8, d + 0.25)]), 0.02, 0xe9e6dc)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9541
	for i in 40:                                             # the dry bushes of its edge
		var s := rng.randf_range(8.5, 50.5)
		var j: int = [2, 3, 3, 4, 5][rng.randi() % 5]
		var r := rng.randf_range(0.3, 0.72) * (0.7 if j == 2 else 1.0)
		var o := MapData.at(an(s, PERFIL_AN[j][0]), alto_an(s, j))
		var key: String = "mata_verde" if rng.randf() < 0.3 else "mata_an"
		ball(o + Vector3.UP * r * 0.45, r, key, 0.72, 7, 4)
		ball(o + Vector3(r * 0.6, r * 0.3, r * 0.35), r * 0.65, key, 0.8, 6, 4)
	for i in 150:                                            # and its grass
		var s := rng.randf_range(7.5, 52.0)
		var j := rng.randi_range(3, 5)
		_hierba_an(MapData.at(an(s, PERFIL_AN[j][0]), alto_an(s, j) - 0.03), rng.randf_range(0.2, 0.5), rng)
	for q: Array in [[8.4, -17.4, 1.3], [8.8, -21.0, 1.1], [8.0, -25.0, 1.2]]:                            # by the track
		_arbusto(an(q[0], q[1]), q[2], "seto_an")
	_prado(puntos_an([[36.5, -16.4], [53.0, -16.4], [43.4, -50.0], [33.5, -54.0]]), 430, 9542, 0.3, 0.95, 0.65)

func _hierba_an(o: Vector3, tall: float, rng: RandomNumberGenerator) -> void:
	var hex: int = [0xb9a566, 0xa8985a, 0xc4b277, 0x8f9150][rng.randi() % 4]
	for i in 4:
		var t := rng.randf() * TAU
		var d := Vector3(cos(t), 0.0, sin(t))
		var w := Vector3(-d.z, 0.0, d.x) * tall * 0.15
		var tip := o + d * tall * 0.5 + Vector3.UP * tall * rng.randf_range(0.75, 1.1)
		for s: float in [1.0, -1.0]:
			tri(o - w, o + w, tip, hex, (d * s + Vector3.UP * 0.4).normalized())

func _monte_an() -> void:
	pieces += 1
	var s0: float = TALUD_S[0]
	var s1: float = TALUD_S[1]
	var n := ceili((s1 - s0) / 1.3)
	var rows := PERFIL_AN.size()
	var grid: Array = []
	for i in n + 1:
		var s := lerpf(s0, s1, float(i) / n)
		for j in rows:
			var d: float = PERFIL_AN[j][0]
			if j > 0 and j < rows - 1:
				d += 0.14 * sin(s * 0.8 + j)
			grid.append(MapData.at(an(s, d), alto_an(s, j)))
	var faces := PackedVector3Array()
	for i in n:
		for j in rows - 1:
			var a := i * rows + j
			for t: Array in [[a, a + rows, a + rows + 1], [a, a + rows + 1, a + 1]]:
				var v: Array = [grid[t[0]], grid[t[1]], grid[t[2]]]
				var nn: Vector3 = ((v[1] as Vector3) - v[0]).cross((v[2] as Vector3) - v[0]).normalized()
				tri(v[0], v[1], v[2], "corte_an" if j < 3 else "pasto_an", nn if nn.y > 0.0 else -nn)
				faces.append_array(PackedVector3Array(v))
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)
	var foot := ccw([an(s0, -5.35), an(s1, -5.35), an(s1, -15.4), an(s0, -15.4)])
	W.street_plots.append({"id": "angeles_talud", "cleared": foot})
	MapData.keep_walk_clear(foot)

# ---------------- the brick wall ----------------
func _suelo_ladrillo() -> void:
	pass

func _obra_ladrillo() -> void:
	var l := puntos_an(LADRILLO_AN)
	_ladrillo(l[0], l[1], LADRILLO_ALTO, 3.9, false, 0.2)
	_ladrillo(l[1], l[2], LADRILLO_ALTO, 3.6, false, 0.2)
	for q: Array in JARDIN_AN:
		var p := an(q[0], q[1])
		trees_put.append([p.x, p.y, 0, 0.75, 1.25])
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9551
	for i in 13:
		var r := rng.randf_range(0.22, 0.42)
		ball(MapData.at(an(rng.randf_range(56.2, 69.0), -5.72), r * 0.4), r, "mata_an" if i % 3 else "mata_verde", 0.8, 7, 4)
	for i in 40:
		_tuft(an(rng.randf_range(55.8, 69.4), -rng.randf_range(5.45, 5.95)), rng.randf_range(0.15, 0.4), rng)

# ---------------- the plot of weeds ----------------
func _suelo_descampado() -> void:
	_plancha(puntos_an(DESCAMPADO_AN), "tierra_an", 0.02, "angeles_descampado")
	_plancha(_tira_an(puntos_an(SENDA_AN), 0.45), "senda_an", 0.034, "angeles_senda")

static func _tira_an(l: Array, half: float) -> Array:
	var left: Array = []
	var right: Array = []
	for i in l.size():
		var u: Vector2 = ((l[mini(i + 1, l.size() - 1)] as Vector2) - l[maxi(i - 1, 0)]).normalized()
		left.append((l[i] as Vector2) + Vector2(u.y, -u.x) * half)
		right.push_front((l[i] as Vector2) - Vector2(u.y, -u.x) * half)
	return left + right

func _obra_descampado() -> void:
	_pole(an(POSTE_AN[0], POSTE_AN[1]))
	_bin(an(97.6, -5.6), an(97.6), 0)
	home()
	for q: Array in [[96.4, -8.1, 0.6], [99.6, -8.8, 0.8], [101.3, -8.0, 0.55], [92.4, -8.6, 0.5], [105.9, -10.6, 0.7], [106.2, -12.6, 0.8]]:
		_arbusto(an(q[0], q[1]), q[2], "mata_verde" if q[2] > 0.65 else "mata_an")
	_prado(puntos_an([[90.6, -7.2], [102.6, -7.2], [103.4, -14.6], [107.4, -28.0], [91.0, -28.0], [90.4, -14.6]]), 420, 9561, 0.2, 0.75, 0.6)
	_prado(puntos_an([[105.4, -8.0], [107.2, -8.6], [107.0, -15.0], [105.6, -14.0]]), 45, 9562, 0.3, 0.9, 0.8)

# ---------------- the neighbours' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return SITIOS_AN.has(parte)

func makes() -> Array:
	return ["panda", "julietta", "z15"]

func bays() -> int:
	return SITIOS_AN[parte].size()

func wanted(hour: float) -> int:
	return 0 if hour > 9.0 and hour < 14.0 else 1

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_AN[parte][i]
	var u := AN_U * float(q[2])
	return [an(q[0], q[1]), atan2(u.x, u.y)]
