extends "res://scripts/ortega.gd"
## The Calle de Pedro Salinas, between the Calle de Federico García Lorca and the old Madrid road (fourth tour with Street
## View, fifth place; the user, 28 Dec 2026: «Sigue con Pedro Salinas mientras terminan las pruebas»). The map had the
## houses, and the two big plots of the bend were field up to the houses' bare backs. From Street View (November 2024)
## and today's aerial:
##   norte   the walls and the grey gate round the bend, the backyards' brick wall with its row of low sheds
##   sur     the plot inside the bend with its dry scrub, the brick wall of the yard with the fir, the meter boxes
##   chopos  the edge of the grove on the Calle de Miguel Hernández: the bed rimmed with blocks, the fenced hole
## The houses (psa_*, fgl_*, mh_*) are casas_calles.gd's, the grove's trees the map's, the ochre workshop and the white
## rail by the old road frentes_n4.gd's: none of them is moved. No floors of its own.

const PARTES_PS := ["norte", "sur", "chopos"]
const LORCA := [Vector2(717.0, 564.4), Vector2(701.8, 595.6)]        # the middle of both streets, from the bend
const SALINAS := [Vector2(717.0, 564.4), Vector2(762.6, 581.4)]
# walls: seen from the street the first point is on the left
const ESQ_PS := [Vector2(714.3, 557.1), Vector2(715.9, 557.6), Vector2(719.8, 559.05), Vector2(721.1, 559.5)]      # its middle stretch is the gate
const LORCA_W := 5.6
const LORCA_S := [27.6, 17.0, 13.5, 3.0]                             # metres down the Calle de García Lorca where that wall changes
const MEDIANA := [Vector2(721.1, 559.5), Vector2(729.8, 541.6)]
const TRASERA := [Vector2(729.8, 541.6), Vector2(761.5, 553.85)]
const CHOZAS := [0.4, 30.6, 2.5]                                     # the sheds before it: from, to, how deep
const POYETE := [1.6, 25.0, 4.2]                                     # the kerb of concrete before them
const BLANCA_PS := [Vector2(761.3, 554.0), Vector2(760.9, 561.9), Vector2(770.0, 567.3)]
const CORRAL_PS := [Vector2(759.55, 584.4), Vector2(756.0, 609.9), Vector2(783.6, 615.5)]
const SOLAR_NORTE := [Vector2(723.4, 560.0), Vector2(729.6, 547.6), Vector2(756.0, 558.0), Vector2(760.2, 563.0), Vector2(768.6, 567.9), Vector2(765.6, 571.8), Vector2(762.3, 574.5)]
const SOLAR_SUR := [Vector2(720.2, 572.3), Vector2(758.7, 586.6), Vector2(755.4, 604.8), Vector2(744.7, 602.6), Vector2(721.4, 597.5), Vector2(708.7, 596.0)]
const ARMARIOS := [[Vector2(740.5, 566.1), Vector2(-0.349, 0.937)], [Vector2(720.9, 573.0), Vector2(0.349, -0.937)], [Vector2(749.8, 606.4), Vector2(-0.98, 0.2)], [Vector2(749.7, 615.2), Vector2(-0.98, 0.2)]]
const ARRIATE := [Vector2(752.6, 613.9), Vector2(758.4, 615.6), Vector2(757.4, 620.4), Vector2(751.6, 618.8)]
const VALLAS := [[Vector2(747.0, 634.0), Vector2(749.2, 633.2)], [Vector2(749.5, 633.4), Vector2(750.1, 635.6)], [Vector2(746.9, 634.4), Vector2(747.5, 636.6)]]
const FAROLAS_PS := [[1, 18.0, -5.0], [0, 13.0, -5.0]]               # [the street, metres from the bend, out of its middle]

## the spot `s` metres from the bend down that street, `w` out to its outer side (the inside of the bend: less than nought)
static func ps(line: Array, s: float, w: float) -> Vector2:
	var a: Vector2 = line[0]
	var b: Vector2 = line[1]
	var u: Vector2 = (b - a).normalized()
	var n := Vector2(u.y, -u.x)
	if n.dot(Vector2(-0.4, -0.9)) < 0.0:
		n = -n
	return a + u * s + n * w

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_PS:
		var place = load("res://scripts/salinas.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Salinas_" + which
	what = "the Calle de Pedro Salinas, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["bloque"] = _glow(_blocks(Color(0.98, 0.95, 0.9)), 0.05)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["seto_seco"] = W._tmat(0x9a8456, "leaf", 1.2)
	_mats["seto_ca"] = W._tmat(0x6f7c45, "leaf", 1.2)
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	lane = [[LORCA[0], LORCA[1], 3.75], [SALINAS[0], SALINAS[1], 3.75]]
	call("_obra_" + parte)
	home()
	_commit()
	if parte == "sur":
		for f: Array in FAROLAS_PS:
			var p := ps([LORCA, SALINAS][int(f[0])], f[1], f[2])
			if _farola_cabe(p):
				_lamp(p)
				home()
				_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _farola_cabe(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 12.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 12.0:
			return false
	return true

# ---------------- pieces ----------------
func _porton_gris(a: Vector2, b: Vector2, tall: float, hex: int) -> void:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b)
	box(0.0, y.x + 0.03, -0.14, ln, y.y - y.x + tall - 0.03, 0.06, hex)
	var n := roundi(ln / 0.16)
	for i in n:
		box(ln * (i + 0.25) / n, y.x + 0.06, -0.08, ln / n * 0.5, y.y - y.x + tall - 0.1, 0.02, hex - 0x0c0c0c)
	box(ln / 2.0 - 0.025, y.x + 0.05, -0.08, 0.05, y.y - y.x + tall, 0.035, 0x7d8286)
	box(0.0, y.y + tall, -0.18, ln, 0.14, 0.16, 0xb9b2a5)
	solid(_xf * Vector3(ln / 2.0, (y.x + y.y + tall) / 2.0, -0.1), Vector3(ln, y.y - y.x + tall + 0.5, 0.16), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

func _armario_ps(p: Vector2, to: Vector2) -> void:
	var side := Vector2(to.y, -to.x)
	face(p - side * 0.32, p + side * 0.32)
	var y := _h(p)
	box(-0.04, y - 0.4, -0.3, 0.72, 0.95, 0.34, "hormigon")
	box(0.0, y + 0.55, -0.28, 0.64, 0.62, 0.28, 0xcfcdc4)
	for x: float in [0.08, 0.27, 0.46]:
		box(x, y + 0.82, 0.0, 0.11, 0.12, 0.008, 0x4a4438)
	box(-0.03, y + 1.17, -0.31, 0.7, 0.05, 0.34, 0xbfbdb4)
	home()
	solid(Vector3(p.x, y + 0.5, p.y) - Vector3(to.x, 0, to.y) * 0.13, Vector3(0.7, 1.4, 0.34), atan2(-side.y, side.x))
	feet.append(p)

func _arbusto_ps(p: Vector2, r: float, key: String) -> void:
	home()
	var o := MapData.at(p)
	ball(o + Vector3(0, r * 0.75, 0), r, key, 1.0, 7, 4)
	ball(o + Vector3(r * 0.55, r * 0.5, -r * 0.4), r * 0.7, key, 0.9, 6, 4)

# ---------------- the bend and the backyards ----------------
func _obra_norte() -> void:
	# the Calle de García Lorca, from the house to the bend: brick on stone, a white bit with its door, brick, concrete
	var l: Array = []
	for s: float in LORCA_S:
		l.append(ps(LORCA, s, LORCA_W))
	l.append(ESQ_PS[0])
	_pared(l[0], l[1], 2.2, "ladrillo_tapia", 0xa5634a, 0.24)
	_cinta(l[0], l[1], 0.0, 0.7, 0.012, "hormigon")
	_pared(l[1], l[2], 2.5, "blanco", 0xd8d5cc, 0.24)
	var ln := face(l[1], l[2])
	_puerta(ln / 2.0 - 0.45, _span(l[1], l[2]).y, 0.9, 2.05, 0xdedcd4, 0x9a968c)
	home()
	_pared(l[2], l[3], 2.4, "ladrillo_tapia", 0xa5634a, 0.24)
	_desconchones(l[2], l[3], 0.4, 1.7, "hormigon", 4, 7201)
	_pared(l[3], l[4], 2.9, "bloque", 0xa9a498, 0.24)
	_pared(ESQ_PS[0], ESQ_PS[1], 2.6, "ladrillo_tapia", 0xa5634a, 0.24)
	_porton_gris(ESQ_PS[1], ESQ_PS[2], 2.35, 0xc6c8c8)
	_pared(ESQ_PS[2], ESQ_PS[3], 2.6, "ladrillo_tapia", 0xa5634a, 0.24)
	# the plot: brick on both sides, the sheds against the far one
	_pared(MEDIANA[0], MEDIANA[1], 2.7, "ladrillo_tapia", 0x8a5442, 0.24)
	_pared(TRASERA[0], TRASERA[1], 3.0, "ladrillo_tapia", 0xa5634a, 0.24)
	_cinta(pt(TRASERA, 12.4), pt(TRASERA, 17.2), 2.2, 2.92, 0.012, "hormigon")
	var u: Vector2 = ((TRASERA[1] as Vector2) - (TRASERA[0] as Vector2)).normalized()
	var o := Vector2(-u.y, u.x)
	var a := pt(TRASERA, CHOZAS[0]) + o * float(CHOZAS[2])
	var b := pt(TRASERA, CHOZAS[1]) + o * float(CHOZAS[2])
	_pared(a, b, 1.7, "ladrillo_tapia", 0xa5634a, 0.14)
	_pared(b, pt(TRASERA, CHOZAS[1]) + o * 0.02, 1.7, "ladrillo_tapia", 0xa5634a, 0.14)
	var n := 8
	for i in n:                                    # (the sheet over them, a length at a time down the slope of the ground)
		var p := a.lerp(b, float(i) / n) + o * 0.18
		var q := a.lerp(b, float(i + 1) / n) + o * 0.18
		var r := q - o * (float(CHOZAS[2]) + 0.16)
		var s := p - o * (float(CHOZAS[2]) + 0.16)
		var w := p.distance_to(q)
		var lo := maxf(_h(p), _h(q)) + 1.8
		var hi := lo + 0.42
		var up := Vector3(o.x * 0.16, 1.0, o.y * 0.16).normalized()
		quad(Vector3(p.x, lo, p.y), Vector3(q.x, lo, q.y), Vector3(r.x, hi, r.y), Vector3(s.x, hi, s.y), "fibro", up, [Vector2(0, 2.7), Vector2(w, 2.7), Vector2(w, 0), Vector2(0, 0)])
		bar(Vector3(p.x, lo - 0.03, p.y), Vector3(q.x, lo - 0.03, q.y), 0.05, 0.06, 0x8f8d88)
	# the vents of the sheds, bricks set apart
	face(a, b)
	for x: float in [1.2, 7.4, 10.2, 17.6, 20.6, 26.4]:
		var g := _h(pt([a, b], x + 0.9))
		box(x, g + 0.95, 0.001, 1.8, 0.5, 0.012, 0x2e2420)
		for k in 9:
			for j in 3:
				if (k + j) % 2 == 0:
					box(x + 0.2 * k, g + 0.95 + j * 0.17, 0.004, 0.2, 0.16, 0.03, 0xb4694c)
	home()
	_pared(pt(TRASERA, POYETE[0]) + o * float(POYETE[2]), pt(TRASERA, POYETE[1]) + o * float(POYETE[2]), 0.32, "hormigon", 0xb9b2a5, 0.3)
	_pared(BLANCA_PS[0], BLANCA_PS[1], 2.7, "blanco", 0xd8d5cc, 0.2)
	_pared(BLANCA_PS[1], BLANCA_PS[2], 1.9, "blanco", 0xb9b5aa, 0.2)
	_prado(SOLAR_NORTE.duplicate(), 170, 7202, 0.15, 0.45, 0.6)
	_prado([Vector2(755.0, 571.6), Vector2(757.2, 562.0), Vector2(760.0, 563.4), Vector2(768.4, 568.0), Vector2(765.4, 571.8), Vector2(762.3, 574.5)], 130, 7203, 0.3, 0.75, 0.95)
	_arbusto_ps(Vector2(726.6, 557.2), 0.95, "seto_seco")
	_arbusto_ps(Vector2(757.0, 559.6), 0.9, "seto_ca")
	_armario_ps(ARMARIOS[0][0], ARMARIOS[0][1])

# ---------------- the plot inside the bend ----------------
func _obra_sur() -> void:
	_pared(CORRAL_PS[0], CORRAL_PS[1], 2.5, "ladrillo_tapia", 0xa5634a, 0.2)
	_pared(CORRAL_PS[1], CORRAL_PS[2], 2.5, "ladrillo_tapia", 0xa5634a, 0.2)
	trees_put.append([765.0, 590.4, 2, 1.25, 0.6])                    # the fir of the yard
	_prado(SOLAR_SUR.duplicate(), 420, 7211, 0.15, 0.45, 0.5)
	_prado([Vector2(719.0, 574.6), Vector2(726.6, 577.8), Vector2(717.4, 596.2), Vector2(709.6, 595.4)], 300, 7212, 0.55, 1.15, 0.45)
	_arbusto_ps(Vector2(737.0, 595.6), 1.25, "seto_ca")
	_arbusto_ps(Vector2(713.6, 590.4), 0.7, "seto_seco")
	for i in range(1, 3):
		_armario_ps(ARMARIOS[i][0], ARMARIOS[i][1])
	# the row of loose blocks between this plot and the next
	var rng := RandomNumberGenerator.new()
	rng.seed = 7213
	_bloques([Vector2(750.6, 606.9), Vector2(755.4, 608.6)], rng)

## concrete blocks laid end to end along that line, each a little out of true
func _bloques(l: Array, rng: RandomNumberGenerator) -> void:
	for i in l.size() - 1:
		var a: Vector2 = l[i]
		var b: Vector2 = l[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 0.72))
		for k in n:
			var p := a.lerp(b, (k + 0.5) / n)
			var d := b - a
			_xf = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x) + rng.randf_range(-0.12, 0.12)) * Basis(Vector3.RIGHT, rng.randf_range(-0.12, 0.12)), MapData.at(p, -0.12))
			box(-0.33, 0.0, -0.09, 0.66, rng.randf_range(0.3, 0.38), 0.18, "hormigon")
	home()

# ---------------- the edge of the grove ----------------
func _obra_chopos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7221
	_bloques(ARRIATE + [ARRIATE[0]], rng)
	trees_put.append([754.0, 616.2, 0, 0.42, 0.5])
	trees_put.append([756.4, 618.2, 0, 0.36, 2.1])
	_armario_ps(ARMARIOS[3][0], ARMARIOS[3][1])
	# the plot's board, on its post
	var p := Vector2(752.2, 611.2)
	var to := Vector2(-0.97, 0.24)
	face(p - Vector2(to.y, -to.x) * 0.36, p + Vector2(to.y, -to.x) * 0.36)
	var g := _h(p)
	box(0.33, g - 0.3, -0.05, 0.06, 1.5, 0.05, 0x5c5f63)
	_cartel("SE VENDE", 0.0, g + 0.75, 0.72, 0.6, 0xf4f3ee, 0x2b2b30, 0.0)
	home()
	feet.append(p)
	# the hole in the ground and its three fences of works
	for v: Array in VALLAS:
		_valla_obra(v[0], v[1])
	_arbusto_ps(Vector2(748.6, 631.4), 0.7, "seto_seco")
	_arbusto_ps(Vector2(750.2, 630.4), 0.6, "seto_seco")
	_prado([Vector2(750.4, 621.4), Vector2(757.4, 622.4), Vector2(756.0, 640.0), Vector2(751.0, 640.0)], 90, 7222, 0.2, 0.6, 0.55)

func _valla_obra(a: Vector2, b: Vector2) -> void:
	home()
	const AMARILLO := 0xe0a21c
	for h: float in [0.18, 1.02]:
		bar(MapData.at(a, h), MapData.at(b, h), 0.045, 0.045, AMARILLO)
	for k in 9:
		var p := a.lerp(b, k / 8.0)
		var thick := 0.045 if k in [0, 8] else 0.022
		bar(MapData.at(p, 0.0 if k in [0, 8] else 0.18), MapData.at(p, 1.02), thick, thick, AMARILLO)
	var m := (a + b) / 2.0
	solid(MapData.at(m, 0.5), Vector3(a.distance_to(b), 1.1, 0.12), atan2(-(b - a).y, (b - a).x))
	runs.append([a, b])
