extends "res://scripts/traseras_bodega.gd"
## The Carretera de Villacañas, its north side between the oil mill (almazara.gd) and the Paraje Carril de Cantarranas
## (cantarranas.gd). The user, 28 Dec 2026: «empieza con Villacañas». The map had bare field there: Catastro has no
## building on that front. From Street View (November 2024) and the IGN's aerial photo:
##   taller   the band of concrete where the cars stand, with its round pits and its pines, and the pavement behind it;
##            the white wall over its blue foot with what is sold painted on it, its two gates of white sheet, the mesh
##            with the heap of tyres behind; the yard
##   huerta   the wall of grey blocks, the gate between two brick piers, open; the sown plot behind
##   carril   the dirt lane that goes from there to the Calle del Triunfo, and the walls along it
## No real name, telephone nor number is painted: only what is sold. No rebake: the walls of the map stay.

const CaS := preload("res://scripts/cantarranas.gd")
const PARTES_VN := ["taller", "huerta", "carril"]
const LARGO := 272.47                        # from the road's start (275.4, -517.7) to where cantarranas.gd counts from
const S0_VN := 168.5                         # the band's start, past the mill's fence...
const BOCA_VN := 270.2                       # ...the wall's end: the lane's mouth...
const S1_VN := 282.47                        # ...and cantarranas.gd's own band, at the same height
const FONDO_VN := 10.7
const TAPIA_VN := 13.2                       # the walls' line, out of the road's middle
const ALTO_VN := 0.09                        # (cantarranas.gd's ALTO and ACERA)
const ACERA_VN := 0.2
const AZUL_VN := 0x2f57a6
const ROJO_VN := 0xb8432f
const LETRA_VN := 0x3a5dab
const PUERTA_VN := [223.3, 227.9]            # the open way between the brick piers
const ESQUINA_VN := Vector2(467.6, -706.7)   # the walls' corner with the lane
## the lane: its middle, from the road to the Triunfo; its south edge and its north one
const CARRIL_VN := [Vector2(474.5, -706.0), Vector2(462.0, -715.0), Vector2(398.0, -741.6), Vector2(345.9, -764.0)]
const SUR_VN := [Vector2(467.9, -707.0), Vector2(400.4, -735.7), Vector2(393.6, -738.45), Vector2(341.8, -759.6)]
const NORTE_VN := [Vector2(348.3, -769.9), Vector2(353.9, -766.85), Vector2(377.6, -755.45), Vector2(392.0, -749.4), Vector2(401.4, -745.4), Vector2(415.6, -739.5), Vector2(420.6, -739.3), Vector2(456.5, -722.7), Vector2(468.9, -717.6), Vector2(469.5, -717.2)]
const HOYOS_VN := [[184.4, 8.0, 0.42], [211.0, 7.7, 0.72], [219.0, 7.4, 0.0], [236.2, 7.6, 0.8], [251.4, 7.3, 0.74], [259.0, 7.3, 0.82]]      # [s, d, the tree's size (0: an empty pit)]: pines, the first a sapling
const HUECOS_VN := {"taller": [177.6, 180.2, 187.4, 190.0, 204.0, 206.6, 214.2, 216.7], "huerta": [229.9, 233.6, 239.4, 242.0, 244.6, 247.2, 254.1, 256.5, 261.3], "carril": []}
const LLENOS_VN := {"taller": [6, 2], "huerta": [6, 3], "carril": [0, 0]}      # [by day, at night]
const FAROLAS_VN := [Vector2(449.5, -715.9), Vector2(421.9, -727.6), Vector2(387.0, -742.3), Vector2(359.2, -753.7)]

static func build_all(world) -> Array:
	var out: Array = []
	if MapData.town != "":
		return out
	for which: String in PARTES_VN:
		var place = load("res://scripts/villacanas_norte.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `s` metres along the road from (275.4, -517.7), `d` out of its middle (+ north-west)
static func vv(s: float, d := 0.0) -> Vector2:
	return CaS.cv(s - LARGO, d)

func build_part(world, which: String) -> void:
	W = world
	_mats["malla"] = _red()
	_mats["cemento_vn"] = W._tmat(0xc6c0b3, "asphalt", 3.4)      # (cantarranas.gd's own tint: one band)
	_mats["cemento_acera"] = W._tmat(0xb7b5a8, "asphalt", 2.6)
	_mats["bloque_vn"] = _glow(_blocks(Color(1.08, 1.04, 0.97)), 0.08)
	_mats["fibro_vn"] = _sheets(Color(0.84, 0.85, 0.84))
	_mats["chapa_vn"] = _glow(_sheets(Color(1.5, 1.52, 1.52)), 0.1)
	_mats["patio_vn"] = W._tmat(0xb7ab98, "tierra", 3.3)
	_mats["labrado"] = W._tmat(0xb99f78, "tierra", 2.4)
	for i in range(1, CARRIL_VN.size()):
		lane.append([CARRIL_VN[i - 1], CARRIL_VN[i], 2.8])
	super.build_part(world, which)
	name = "VillacanasNorte_" + which
	what = "the north side of the Carretera de Villacañas, " + which
	if which == "carril":
		for p: Vector2 in FAROLAS_VN:
			_lamp(p)
			home()
			_commit()

func _red() -> StandardMaterial3D:
	var net := StandardMaterial3D.new()
	net.albedo_color = Color(0.62, 0.64, 0.62, 0.28)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	return net

# ---------------- pieces (the first three as cantarranas.gd's, so that both bands are one) ----------------
func _subida(s0: float, s1: float) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 3.0))
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		for r: Array in [[3.8, 0.015, 4.03, ALTO_VN - 0.012], [4.03, ALTO_VN - 0.012, 4.9, ALTO_VN - 0.012]]:
			var p := MapData.at(vv(a, r[0]), r[1])
			var q := MapData.at(vv(b, r[0]), r[1])
			var q2 := MapData.at(vv(b, r[2]), r[3])
			var p2 := MapData.at(vv(a, r[2]), r[3])
			tri(p, q, q2, "cemento_vn", Vector3.UP)
			tri(p, q2, p2, "cemento_vn", Vector3.UP)

## a round kerb of concrete with its earth and the pine's dry needles round it
func _hoyo_vn(p: Vector2, r := 0.78) -> void:
	home()
	var y := MapData.at(p, ALTO_VN).y
	var n := 14
	var at := func(v: Vector2, k: float, h: float) -> Vector3: return Vector3(p.x + v.x * k, h, p.y + v.y * k)
	for i in n:
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		var out := Vector3((a + b).x, 0, (a + b).y).normalized()
		quad(at.call(a, r, y - 0.1), at.call(b, r, y - 0.1), at.call(b, r, y + 0.1), at.call(a, r, y + 0.1), 0xb4aea2, out)
		quad(at.call(a, r, y + 0.1), at.call(b, r, y + 0.1), at.call(b, r - 0.14, y + 0.1), at.call(a, r - 0.14, y + 0.1), 0xc4beb1, Vector3.UP)
		quad(at.call(a, r - 0.14, y + 0.012), at.call(b, r - 0.14, y + 0.012), at.call(b, r - 0.14, y + 0.1), at.call(a, r - 0.14, y + 0.1), 0xa39d91, -out)
		tri(at.call(a, r - 0.14, y + 0.02), at.call(b, r - 0.14, y + 0.02), Vector3(p.x, y + 0.05, p.y), "arcen", Vector3.UP)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(p.x * 7.0))
	for i in 34:
		var t := rng.randf() * TAU
		var q := MapData.at(p + Vector2.from_angle(t) * rng.randf_range(0.95, 2.4), ALTO_VN + 0.02)
		var u := Vector3(cos(t * 3.0), 0, sin(t * 3.0)) * 0.08
		var v := Vector3(-u.z, 0, u.x) * 0.7
		tri(q - u - v, q + u - v, q + v, [0x8a5e3a, 0x74502f, 0x9b7145][i % 3], Vector3.UP)
	for i in 3:
		_tuft(p + Vector2(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4)), 0.22, rng)

## a pole of concrete with its square holes, along `u`
func _poste_vn(p: Vector2, u: Vector2, tall := 8.4) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)), Vector3(p.x, y, p.y))
	for x: float in [-0.15, 0.07]:
		box(x, -0.3, -0.11, 0.08, tall + 0.3, 0.22, 0xc4bfb2)
	box(-0.07, -0.3, -0.05, 0.14, tall + 0.3, 0.1, 0xb1ac9f)
	for k in 12:
		box(-0.07, 0.6 + k * 0.62, -0.1, 0.14, 0.2, 0.2, 0xc4bfb2)
	box(-0.5, tall - 0.4, -0.05, 1.0, 0.09, 0.1, 0x6d7072)
	for x: float in [-0.42, 0.42]:
		drum(Vector3(x, tall - 0.31, 0), 0.045, 0.03, 0.14, 0xd8d8d0, 6)
	poles.append([_xf * Vector3(-0.42, tall - 0.18, 0), _xf * Vector3(0.42, tall - 0.18, 0)])
	home()
	solid(Vector3(p.x, y + tall / 2.0, p.y), Vector3(0.32, tall + 0.4, 0.32), 0.0)
	feet.append(p)

## the white wall over its blue foot, a red line between them
func _blanca_vn(s0: float, s1: float, tall := 2.65) -> void:
	var a := vv(s0, TAPIA_VN)
	var b := vv(s1, TAPIA_VN)
	_pared(a, b, tall, "blanco", 0xc9c4b8)
	_cinta(a, b, -0.5, 0.86, 0.012, AZUL_VN)
	_cinta(a, b, 0.86, 0.93, 0.014, ROJO_VN)

## what is sold, painted on the wall: `s` its middle, `h` over the ground there
func _pintado(text: String, s: float, h: float, tall: float, hex: int) -> void:
	face(vv(s - 1.0, TAPIA_VN), vv(s + 1.0, TAPIA_VN))
	var y := _h(vv(s, TAPIA_VN))
	_sign(text, Vector3(1.0, y + h, 0.03), 64, hex, tall / 46.0)
	home()

## the gates of white sheet, with the rust run down them
func _puerta_vn(s0: float, s1: float, tall: float, rust: int) -> void:
	var a := vv(s0, TAPIA_VN - 0.12)
	var b := vv(s1, TAPIA_VN - 0.12)
	_portalon(a, b, tall, 0xdcdad2, 0xc6c3ba)
	if rust > 0:
		var ln := face(a, b)
		var y := _span(a, b)
		var rng := RandomNumberGenerator.new()
		rng.seed = rust
		for i in 16:
			var x := (0.4 + 0.2 * rng.randf()) * ln if i < 9 else rng.randf_range(0.3, ln - 0.4)
			var h := rng.randf_range(0.25, 1.3)
			var top := y.y + tall - rng.randf_range(0.1, 0.7)
			box(x, top - h, 0.074, rng.randf_range(0.04, 0.13), h, 0.006, [0xc2a48c, 0xb48d70, 0xcdb9a6][i % 3])
		home()

func _paneles_vn(a: Vector2, b: Vector2, tall := 2.6) -> void:
	pieces += 1
	var n := maxi(1, roundi(a.distance_to(b) / 5.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var y := _span(p, q)
		var top := y.y + tall
		box(0.0, y.x - 0.4, -0.05, run, top - y.x + 0.4, 0.1, 0x9f9e97)
		for k in 3:
			box(0.1, y.y + 0.05 + k * tall / 3.0, -0.062, run - 0.2, tall / 3.0 - 0.05, 0.124, [0xb3b1a8, 0xaaa8a0, 0xb8b6ad][(i + k) % 3])
		box(-0.09, y.x - 0.4, -0.1, 0.18, top - y.x + 0.46, 0.2, 0x75818c)
		if i == n - 1:
			box(run - 0.09, y.x - 0.4, -0.1, 0.18, top - y.x + 0.46, 0.2, 0x75818c)
		solid(_xf * Vector3(run / 2.0, (y.x + top) / 2.0, 0.0), Vector3(run, top - y.x + 0.9, 0.2), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

# ---------------- the ground ----------------
func _banda(s0: float, s1: float) -> void:
	_subida(s0, s1)
	var l := [vv(s0, 4.1), vv(s1, 4.1), vv(s1, FONDO_VN), vv(s0, FONDO_VN)]
	_lay(l, "cemento_vn", ALTO_VN)
	_no_furniture(ccw([vv(s0, 3.8), vv(s1, 3.8), vv(s1, FONDO_VN), vv(s0, FONDO_VN)]))

func _suelo_taller() -> void:
	_banda(S0_VN, 218.0)
	var u := (vv(1.0) - vv(0.0)).normalized()
	_falda(vv(S0_VN, 3.85), vv(S0_VN, FONDO_VN), -u * 0.7, ALTO_VN, -0.12, "cemento_vn")
	_anden(PackedVector2Array([vv(S0_VN, FONDO_VN), vv(218.0, FONDO_VN), vv(218.0, TAPIA_VN - 0.1), vv(S0_VN, TAPIA_VN - 0.1)]), ACERA_VN, "cemento_acera")
	# the yard behind the wall
	_lay([vv(167.7, 13.4), vv(217.1, 13.4), Vector2(380.4, -678.8), Vector2(376.9, -679.3), Vector2(375.0, -673.0), Vector2(373.4, -660.4), Vector2(372.6, -643.4), Vector2(390.4, -640.7)], "patio_vn", 0.03)

func _suelo_huerta() -> void:
	_banda(218.0, S1_VN)
	_anden(PackedVector2Array([vv(218.0, FONDO_VN), vv(262.0, FONDO_VN), vv(264.6, 8.5), vv(267.0, 7.4), vv(269.0, 7.9), vv(270.2, 9.6), vv(270.3, 11.6), vv(269.4, TAPIA_VN - 0.1), vv(218.0, TAPIA_VN - 0.1)]), ACERA_VN, "cemento_acera")
	# the lane's mouth: concrete up to the walls' line, then earth
	_lay([vv(269.0, FONDO_VN), vv(S1_VN, FONDO_VN), vv(282.2, 11.85), vv(270.0, 13.3)], "cemento_vn", ALTO_VN)
	_falda(vv(270.0, 13.3), vv(282.2, 11.85), (vv(0.0, 1.0) - vv(0.0, 0.0)) * 0.8, ALTO_VN, -0.05, "cemento_vn")
	# the sown plot
	_lay([vv(217.5, 13.4), vv(269.0, 13.4), Vector2(400.3, -735.2), Vector2(396.2, -725.0), Vector2(398.4, -723.8), Vector2(380.6, -679.4)], "labrado", 0.025)

func _suelo_carril() -> void:
	var l: Array = SUR_VN.duplicate()
	l.append_array(NORTE_VN)
	l.append_array([vv(282.2, 11.8), vv(270.0, 13.25)])
	_lay(l, "tierra_n4", 0.02)
	_falda(SUR_VN[-1], NORTE_VN[0], Vector2(-0.837, -0.547) * 0.6, 0.02, -0.09, "tierra_n4")
	# over the tip of the corner house's own pavement, that ran on before the brick wall
	var tip := [Vector2(354.6, -766.4), Vector2(365.0, -761.4), Vector2(364.4, -759.9), Vector2(355.6, -763.4)]
	_lay(tip, "tierra_n4", 0.065)
	for i in [1, 2, 3]:
		_falda(tip[i], tip[(i + 1) % 4], [Vector2.ZERO, Vector2(0.5, 0.2), Vector2(-0.15, 0.5), Vector2(-0.5, 0.1)][i], 0.065, 0.021, "tierra_n4")
	_no_furniture(ccw(l))

# ---------------- the parts and tyres' yard ----------------
func _obra_taller() -> void:
	# from the mill's fence to the first gate, and the gate itself
	_pared(Vector2(390.5, -640.35), vv(167.9, TAPIA_VN), 2.65, "blanco", 0xc9c4b8)
	_puerta_vn(168.0, 174.6, 2.55, 0)
	_pilar(vv(174.6, TAPIA_VN), vv(176.0, TAPIA_VN), 0.5, 2.72, 0.4, "blanco", 0xc9c4b8)
	_blanca_vn(175.1, 195.7)
	_pintado("RECAMBIOS AGRÍCOLAS", 185.0, 2.05, 0.42, ROJO_VN)
	_pintado("MANGUERAS · FILTROS · CORREAS · RODAMIENTOS", 183.2, 1.4, 0.27, LETRA_VN)
	face(vv(190.4, TAPIA_VN), vv(192.0, TAPIA_VN))                    # (the meter's box and its pipe)
	var y := _h(vv(190.4, TAPIA_VN))
	box(0.0, y + 1.55, 0.0, 0.34, 0.42, 0.14, 0xd3d1c8)
	box(0.13, y + 1.97, 0.0, 0.05, 1.5, 0.05, 0x8d8a82)
	home()
	_puerta_vn(195.7, 201.5, 2.55, 71)
	# the mesh over its blue foot, the tyres behind
	var a := vv(201.5, TAPIA_VN)
	var b := vv(207.5, TAPIA_VN)
	_pared(a, b, 0.86, "blanco", AZUL_VN)
	_cinta(a, b, -0.5, 0.86, 0.012, AZUL_VN)
	for i in 3:
		var p := a.lerp(b, i / 3.0)
		var q := a.lerp(b, (i + 1) / 3.0)
		var run := face(p, q)
		var h0 := _h(p) + 0.93
		var h1 := _h(q) + 0.93
		quad(Vector3(0, h0, -0.12), Vector3(run, h1, -0.12), Vector3(run, h1 + 1.75, -0.12), Vector3(0, h0 + 1.75, -0.12), "malla", Vector3(0, 0, 1))
		for v: float in [0.03, 0.6, 1.17, 1.75]:
			bar(Vector3(0, h0 + v, -0.12), Vector3(run, h1 + v, -0.12), 0.025, 0.025, 0xa4a8a8)
		for k in range(1, 9):
			var t := k / 9.0
			bar(Vector3(run * t, lerpf(h0, h1, t), -0.12), Vector3(run * t, lerpf(h0, h1, t) + 1.75, -0.12), 0.014, 0.014, 0xa4a8a8)
		for x: float in ([0.0, run] if i == 2 else [0.0]):
			box(x - 0.03, lerpf(h0, h1, x / run) - 0.1, -0.15, 0.06, 1.9, 0.06, 0xa4a8a8)
		solid(_xf * Vector3(run / 2.0, (h0 + h1) / 2.0 + 0.9, -0.12), Vector3(run, 1.9, 0.12), _xf.basis.get_euler().y)
	home()
	_blanca_vn(207.5, 217.9)
	_pintado("POZOS Y SONDEOS", 210.4, 2.05, 0.36, ROJO_VN)
	_pintado("BOMBAS Y RIEGOS", 210.4, 1.45, 0.36, LETRA_VN)
	_neumaticos()
	# its wall with the plot beside it; the white nave at the back, and its lean-to
	_tapia(vv(217.4, 13.45), Vector2(380.3, -679.15), 2.3, false, "bloque_vn")
	_bloque([Vector2(345.7, -664.2), Vector2(373.2, -660.6), Vector2(372.4, -643.3), Vector2(337.6, -643.9)], 6.4, "blanco", "chapa_vn")
	_cobertizo_vn()
	_torre_sondeo(vv(187.0, 23.5))
	for q: Array in [[Vector2(405.5, -655.6), 2.4, 1.2, 1.1, 0xd6d4cc], [Vector2(401.0, -656.6), 1.6, 1.3, 0.9, 0x8f9aa2], [Vector2(396.6, -657.0), 2.8, 1.1, 1.4, 0xe3e1da], [Vector2(391.8, -657.9), 1.5, 1.5, 1.2, 0xb0563a],
			[Vector2(387.6, -658.2), 2.2, 1.2, 0.8, 0x5d7a4a], [Vector2(396.0, -669.8), 5.4, 2.2, 2.3, 0xdedfda], [Vector2(386.4, -669.9), 4.2, 2.1, 1.9, 0x3f6a94], [Vector2(389.0, -648.0), 3.0, 1.4, 0.5, 0x8b6f4d]]:
		_bulto(q[0], q[1], q[2], q[3], q[4])
	_arboles_banda(0.0, 218.0)
	_bin(vv(192.7, 6.2), vv(192.7, 0.0), 0)
	_hierbas([[vv(168.8, 13.0), vv(174.0, 13.0), 0.0], [Vector2(389.0, -641.4), Vector2(374.0, -642.9), 0.3], [vv(208.0, 14.2), Vector2(384.0, -678.0), 0.5]], 0.9, 71)

## the heap of worn tyres behind the mesh, stacked flat, lower towards its edge
func _neumaticos() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 212
	for row in 4:
		for i in 13:
			var s := 201.9 + i * 1.12 + (row % 2) * 0.55 + rng.randf_range(-0.1, 0.1)
			var p := vv(s, 14.35 + row * 1.02 + rng.randf_range(-0.08, 0.08))
			var many := clampi(roundi(7.5 - absf(i - 5.0) * 0.45 - absf(row - 1.0) * 0.5 + rng.randf_range(-1.2, 1.2)), 3, 9)
			var y := _h(p) + 0.03
			for k in many:
				var r := rng.randf_range(0.42, 0.54)
				var o := Vector3(p.x + rng.randf_range(-0.06, 0.06), y, p.y + rng.randf_range(-0.06, 0.06))
				var h := rng.randf_range(0.2, 0.27)
				var tone: int = [0x2a2b2d, 0x3b3c3e, 0x323335][rng.randi() % 3]
				if row > 1:
					drum(o, r, r, h, tone, 9)
				else:                             # (what is seen through the mesh: each with its round shoulders)
					drum(o, r * 0.84, r, h * 0.32, 0x18191a, 12)
					drum(o + Vector3.UP * h * 0.32, r, r, h * 0.36, tone, 12)
					drum(o + Vector3.UP * h * 0.68, r, r * 0.84, h * 0.32, tone, 12)
				if k == many - 1:
					drum(o + Vector3.UP * h, r * 0.5, r * 0.5, 0.006, 0x0e0f10, 12)
				y += h
			# some stand on the front stacks, their hole to the road
			if row == 0 and i % 3 != 1:
				var out := (vv(s, 0.0) - vv(s, 1.0)).normalized().rotated(rng.randf_range(-0.45, 0.45))
				_rueda_vn(Vector3(p.x, y, p.y), Vector3(out.x, 0.0, out.y), rng.randf_range(0.43, 0.52), rng.randf_range(0.18, 0.24))
	var mid := vv(208.9, 15.9)
	face(vv(202.0, 15.9), vv(215.8, 15.9))
	solid(MapData.at(mid, 0.8), Vector3(13.9, 2.2, 4.0), _xf.basis.get_euler().y)
	home()

## a worn tyre standing on `foot`, its side facing `out`: tread, wall and the hole one sees through
func _rueda_vn(foot: Vector3, out: Vector3, r: float, wide: float) -> void:
	pieces += 1
	var side := out.cross(Vector3.UP).normalized()
	var mid := foot + Vector3.UP * r
	for i in 14:
		var ring: Array = []
		for a: float in [TAU * i / 14.0, TAU * (i + 1) / 14.0]:
			ring.append(side * cos(a) + Vector3.UP * sin(a))
		var u: Vector3 = ring[0]
		var v: Vector3 = ring[1]
		var n := (u + v).normalized()
		var f := out * wide * 0.5
		quad(mid + u * r - f, mid + v * r - f, mid + v * r + f, mid + u * r + f, 0x2a2b2d, n)
		for w: float in [1.0, -1.0]:
			quad(mid + u * r + f * w, mid + v * r + f * w, mid + v * r * 0.78 + f * w * 1.15, mid + u * r * 0.78 + f * w * 1.15, 0x4a4b4d, out * w)
			quad(mid + u * r * 0.78 + f * w * 1.15, mid + v * r * 0.78 + f * w * 1.15, mid + v * r * 0.56 + f * w, mid + u * r * 0.56 + f * w, 0x37383a, out * w)
		quad(mid + u * r * 0.56 - f, mid + v * r * 0.56 - f, mid + v * r * 0.56 + f, mid + u * r * 0.56 + f, 0x161718, -n)

## the grey lean-to between the white nave and the first gate, open in front on its posts
func _cobertizo_vn() -> void:
	var a := Vector2(373.45, -660.2)
	var b := Vector2(382.6, -651.2)
	var c := Vector2(381.4, -643.6)
	var d := Vector2(372.7, -643.5)
	home()
	var y := maxf(maxf(_h(a), _h(b)), maxf(_h(c), _h(d)))
	var l := [Vector3(a.x, y + 4.6, a.y), Vector3(b.x, y + 3.6, b.y), Vector3(c.x, y + 3.6, c.y), Vector3(d.x, y + 4.6, d.y)]
	for t: Array in [[0, 1, 2], [0, 2, 3]]:
		tri(l[t[0]], l[t[1]], l[t[2]], "fibro_vn", Vector3.UP)
		tri(l[t[0]] - Vector3.UP * 0.06, l[t[1]] - Vector3.UP * 0.06, l[t[2]] - Vector3.UP * 0.06, 0x8d918f, Vector3.DOWN)
	for k in 3:
		bar(l[k] - Vector3.UP * 0.08, l[k + 1] - Vector3.UP * 0.08, 0.1, 0.16, 0x8d9294)
	for p: Vector2 in [b, b.lerp(c, 0.5), c]:
		var g := _h(p)
		box(p.x - 0.07, g - 0.4, p.y - 0.07, 0.14, y + 3.55 - g + 0.4, 0.14, 0x8d9294)
		solid(Vector3(p.x, g + 1.6, p.y), Vector3(0.2, 3.6, 0.2), 0.0)

## a rig for boring wells, laid up in the yard: its green mast over the wall, as from the road
func _torre_sondeo(p: Vector2) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, 0.73), Vector3(p.x, y, p.y))
	box(-2.4, 0.55, -0.8, 4.8, 0.3, 1.6, 0x4c5a3e)
	for x: float in [-1.7, 1.7]:
		for z: float in [-0.85, 0.65]:
			_rueda(Vector3(x, 0.42, z))
	for x: float in [-1.9, -0.7, 0.7, 1.9]:
		box(x - 0.05, 0.85, -0.05, 0.1, 3.6 if absf(x) < 1.0 else 3.1, 0.1, 0x7f9b3f)
	box(-1.95, 3.0, -0.04, 3.9, 0.09, 0.08, 0x7f9b3f)
	box(-0.75, 4.1, -0.04, 1.5, 0.09, 0.08, 0x7f9b3f)
	for k in 5:
		bar(Vector3(-2.2, 1.0 + k * 0.12, 0.3 - k * 0.1), Vector3(2.3, 1.0 + k * 0.12, 0.3 - k * 0.1), 0.09, 0.09, 0x8a8f90)
	solid(_xf * Vector3(0, 1.2, 0), Vector3(4.8, 2.4, 1.7), 0.73)
	home()

func _rueda(at: Vector3) -> void:
	box(at.x - 0.4, at.y - 0.4, at.z, 0.8, 0.8, 0.2, 0x232426)

## something big put down in the yard, along its longer wall
func _bulto(p: Vector2, w: float, d: float, h: float, hex: int) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, -0.14), Vector3(p.x, y, p.y))
	box(-w / 2.0, 0.12, -d / 2.0, w, h, d, hex)
	box(-w / 2.0 - 0.03, 0.12 + h * 0.62, -d / 2.0 - 0.03, w + 0.06, 0.07, d + 0.06, hex - 0x0c0c0c)
	for x: float in [-w * 0.38, w * 0.38 - 0.12]:
		box(x, -0.2, -d / 2.0 + 0.08, 0.12, 0.33, d - 0.16, 0x5f5a52)
	solid(_xf * Vector3(0, h / 2.0, 0), Vector3(w, h + 0.6, d), -0.14)
	home()

func _arboles_banda(s0: float, s1: float) -> void:
	for q: Array in HOYOS_VN:
		if q[0] < s0 or q[0] >= s1:
			continue
		var p := vv(q[0], q[1])
		_hoyo_vn(p)
		if q[2] > 0.0:
			trees_put.append([p.x, p.y, 3 if q[2] > 0.5 else 0, q[2], q[0]])

## tufts along each line [a, b, how far out they stray]
func _hierbas(l: Array, step: float, seed_n: int) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	for q: Array in l:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var d := (b - a).normalized()
		var s := 0.3
		while s < a.distance_to(b):
			_tuft(a + d * s + d.orthogonal() * rng.randf_range(-1.0, 1.0) * float(q[2]), rng.randf_range(0.14, 0.42), rng)
			s += step * rng.randf_range(0.5, 1.6)

# ---------------- the walled plot ----------------
func _obra_huerta() -> void:
	_tapia(vv(217.9, TAPIA_VN - 0.1), vv(222.6, TAPIA_VN - 0.1), 2.5, false, "bloque_vn", 5.0)
	for s: float in [222.6, 227.9]:
		_pilar(vv(s, TAPIA_VN), vv(s + 2.0, TAPIA_VN), 0.7, 3.45, 0.6, "ladrillo_tapia", 0xb9ab98)
	# the green leaf, swung in against the plot; its fellow behind the first pier
	var hinge := vv(227.8, TAPIA_VN + 0.45)
	var tip := vv(226.6, TAPIA_VN + 2.55)
	for q: Array in [[hinge, tip], [vv(223.4, TAPIA_VN + 0.45), vv(222.9, TAPIA_VN + 2.8)]]:
		var ln := face(q[0], q[1])
		var y := _span(q[0], q[1]).y
		box(0.0, y + 0.1, -0.03, ln, 2.75, 0.06, 0x35614e)
		for k in roundi(ln / 0.26):
			box(0.1 + k * 0.26, y + 0.14, -0.042, 0.05, 2.67, 0.084, 0x2d5544)
			box(0.1 + k * 0.26, y + 2.85, -0.015, 0.03, 0.42, 0.03, 0x24303a)
		box(0.0, y + 3.2, -0.02, ln, 0.04, 0.04, 0x24303a)
		solid(_xf * Vector3(ln / 2.0, y + 1.5, 0.0), Vector3(ln, 3.4, 0.1), _xf.basis.get_euler().y)
		home()
	_tapia(vv(228.6, TAPIA_VN - 0.1), ESQUINA_VN, 2.65, false, "bloque_vn", 6.8)
	# the coat of plaster by the pier, the white patch, the corner's pier
	for q: Array in [[228.62, 229.5, "beis", 0.0, 2.45], [232.5, 236.0, 0xe6e4dc, 0.1, 1.75]]:
		_cinta(vv(q[0], TAPIA_VN - 0.1), vv(q[1], TAPIA_VN - 0.1), q[3], q[4], 0.13, q[2])
	_pilar(vv(269.05, TAPIA_VN + 0.05), vv(271.0, TAPIA_VN + 0.05), 0.42, 2.85, 0.42, "bloque_vn")
	# towards the yard of the tyres, the long wall with its low shed
	_tapia(vv(222.4, 13.5), Vector2(386.6, -695.25), 2.2, false, "bloque_vn")
	_bloque([Vector2(393.15, -692.35), Vector2(418.5, -681.5), Vector2(419.5, -679.1), Vector2(394.15, -689.95)], 2.1, "bloque_vn", "fibro_vn")
	_bloque([Vector2(417.6, -722.8), Vector2(420.4, -722.0), Vector2(419.8, -719.6), Vector2(417.0, -720.4)], 2.2, "blanco", "fibro_vn")
	for t: Array in [[404.5, -729.0, 0, 1.15], [409.8, -722.4, 0, 0.95], [413.6, -716.6, 0, 0.8], [424.0, -721.4, 0, 0.7], [403.0, -718.6, 1, 0.9]]:
		trees_put.append([t[0], t[1], t[2], t[3], t[0]])
	# the furrows
	var u := (ESQUINA_VN - Vector2(400.3, -735.2)).normalized()
	home()
	for k in 13:
		var a := vv(231.0 + k * 2.6, 17.0)
		var b := a - u * (46.0 - k * 1.1)
		var n := 6
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			var w := u.orthogonal() * 0.16
			tri(MapData.at(p - w, 0.035), MapData.at(p + w, 0.035), MapData.at(q + w, 0.035), "arcen", Vector3.UP)
			tri(MapData.at(p - w, 0.035), MapData.at(q + w, 0.035), MapData.at(q - w, 0.035), "arcen", Vector3.UP)
	_arboles_banda(218.0, 300.0)
	var along := (vv(1.0) - vv(0.0)).normalized()
	_pole(vv(193.5, 8.75))
	_poste_vn(vv(231.75, 7.05), along)
	_poste_vn(vv(268.0, 8.6), along)
	_poste_vn(Vector2(464.6, -709.0), (SUR_VN[1] - SUR_VN[0]).normalized(), 7.2)
	_wires()
	_hierbas([[vv(229.0, 13.6), vv(268.0, 13.6), 0.4], [vv(223.6, 14.6), vv(227.4, 16.0), 1.2], [Vector2(402.0, -733.4), Vector2(460.0, -708.8), 0.6], [vv(222.6, 14.4), Vector2(396.0, -693.6), 0.4]], 1.0, 72)

# ---------------- the dirt lane ----------------
func _obra_carril() -> void:
	# its south side: the plot's wall, and past the long nave the grey panels up to the Triunfo
	_tapia(ESQUINA_VN + Vector2(-0.12, -0.05), Vector2(400.55, -735.4), 2.6, false, "bloque_vn", 6.8)
	_paneles_vn(Vector2(393.4, -738.4), Vector2(342.4, -759.2))
	# its north side, from the Triunfo: brick, a yard's wall with its brown door, the creeper
	_pared(Vector2(353.95, -766.95), Vector2(377.6, -755.6), 2.35, "ladrillo_tapia", 0xa99480)
	_pared(Vector2(392.05, -749.45), Vector2(394.2, -748.55), 2.5, "ladrillo_tapia", 0xa99480)
	_portalon(Vector2(394.2, -748.55), Vector2(398.4, -746.75), 2.6, 0x6b3f30, 0x54301f)
	_pared(Vector2(398.4, -746.75), Vector2(401.35, -745.5), 2.5, "ladrillo_tapia", 0xa99480)
	var a := Vector2(420.65, -739.35)
	var b := Vector2(456.45, -722.9)
	_pared(a, b, 2.3, "beis", 0xb9ab98)
	var rng := RandomNumberGenerator.new()
	rng.seed = 455
	var d := (b - a).normalized()
	var out := Vector2(-d.y, d.x)
	home()
	for i in 46:                                   # (the creeper, red in November, over the half nearer the road)
		var p := a + d * (17.0 + 22.0 * float(i) / 46.0) + out * 0.1
		var r := rng.randf_range(0.42, 0.7)
		ball(MapData.at(p, rng.randf_range(1.2, 2.15)), r, [0x7d3a2a, 0x8f4a2c, 0x6a4a2c, 0x5f6a34][rng.randi() % 4], 0.85, 7, 5)
	trees_put.append([452.0, -727.6, 0, 1.0, 452.0])
	_hierbas([[Vector2(466.0, -708.4), Vector2(403.0, -735.3), 0.5], [Vector2(391.0, -740.2), Vector2(345.0, -759.0), 0.4], [Vector2(355.0, -765.8), Vector2(377.0, -755.2), 0.4], [Vector2(422.0, -738.0), Vector2(468.0, -717.4), 0.3]], 0.55, 73)

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return not HUECOS_VN[parte].is_empty()

func makes() -> Array:
	return ["z15", "panda", "cuatrolatas", "julietta", "panda", "z15", "cuatrolatas"]

func bays() -> int:
	return HUECOS_VN[parte].size()

func wanted(hour: float) -> int:
	return LLENOS_VN[parte][0 if hour >= 8.0 and hour < 21.0 else 1]

## nose to the pavement
func bay(i: int, kind: String) -> Array:
	var s: float = HUECOS_VN[parte][i]
	var out := vv(s, 0.0) - vv(s, 1.0)
	return [vv(s, FONDO_VN - 0.1) + out * (0.3 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-out.x, -out.y)]
