extends "res://scripts/ortega.gd"
## The old Madrid–Cádiz road from the peat yard to the lane past the furniture works, where the Calle del Buen Suceso and
## the Calle del Sol come out (fourth tour with Street View, fourth place; the user, 28 Dec 2026: «Sigue con lo siguiente
## mientras esperas el turno»). The map had the four big buildings, the trees and bare field between them. From Street
## View (November 2024) and today's aerial:
##   valla     the wire fence on its kerb before the brick wall of the peat yard, and the wall that ends that plot
##   parking   the asphalt before the long inn, its white wall with the painted trade, the sheet canopy behind it
##   corral    the green plot by the long store: its low wall and wire round the corner, the black gate; the store
##             with the green doors behind its low wall
##   arroyo    the hedge along the field, the hollow of the stream with its parapet and rusty rail, the wire past the lane
##   muebles   the white-railed yard of the furniture works, its sheds and yard behind, the wired plot with old slabs
## bs_e85, bs_e83, atn_5005 and atn_5501 are casas_calles.gd's, the brick wall of the peat yard industrial_antigua.gd's,
## the avenue's trees matojos.gd's, the lamps south of the Buen Suceso alumbrado.gd's: none of them is moved.
## Four races run along this road: nothing solid stands within nine metres of its middle.

const PARTES_CA := ["valla", "parking", "corral", "arroyo", "muebles"]
const EJE_CA := [Vector2(678.1, -490.1), Vector2(795.5, -223.3)]       # the road's middle, north to south
# the walls and fences; seen from the street the first point is on the left
const VALLA := [Vector2(706.1, -387.4), Vector2(697.2, -407.8), Vector2(687.2, -434.4), Vector2(674.9, -463.0), Vector2(660.4, -466.3)]      # (before industrial_antigua.gd's brick wall: agreed with Texturas, 28 Dec)
const FONDO_V := [Vector2(686.7, -402.7), Vector2(699.3, -402.5)]
const SETO_P := [Vector2(700.2, -385.7), Vector2(707.8, -387.9), Vector2(712.9, -390.2)]
const LETRERO := [Vector2(706.2, -361.7), Vector2(717.0, -367.1), Vector2(721.8, -370.3), Vector2(720.4, -373.6)]
const ASFALTO := [Vector2(696.3, -384.0), Vector2(700.0, -385.6), Vector2(707.8, -387.8), Vector2(713.3, -390.4), Vector2(722.1, -370.6), Vector2(717.1, -367.3), Vector2(706.3, -361.9), Vector2(705.5, -361.3)]
const CORRAL_S := [Vector2(736.6, -317.7), Vector2(735.0, -322.2), Vector2(730.3, -335.2)]
const VERJA := [Vector2(730.3, -335.2), Vector2(728.3, -339.9)]
const CORRAL_CA := [Vector2(728.3, -339.9), Vector2(727.2, -343.3), Vector2(724.8, -346.7), Vector2(721.0, -348.9), Vector2(706.5, -351.0)]
const BLANCA_CA := [Vector2(736.6, -317.7), Vector2(723.0, -315.7)]
const HUERTO := [Vector2(707.7, -312.1), Vector2(672.3, -304.1)]
const MURETE := [[217.4, 196.8], [192.0, 181.6]]                    # the low wall before the green doors: metres along the road
const MURETE_W := 15.7
const MURETE_SOL := [Vector2(742.6, -277.6), Vector2(753.9, -279.4)]
const BARRANCO := [Vector2(745.5, -373.0), Vector2(750.0, -375.0), Vector2(757.5, -366.0), Vector2(752.5, -361.4), Vector2(747.6, -362.0), Vector2(744.2, -367.3)]
const PRETIL := [Vector2(740.98, -370.93), Vector2(744.61, -362.69)]
const BARANDA := [Vector2(744.95, -362.3), Vector2(746.6, -358.6), Vector2(757.5, -359.9)]
const ALAMBRE_T := [Vector2(816.5, -342.6), Vector2(787.6, -350.9), Vector2(759.5, -353.4), Vector2(769.6, -329.0)]
const YARDA_N := [Vector2(776.9, -327.3), Vector2(769.6, -329.0)]
const YARDA_W := [Vector2(769.6, -329.0), Vector2(778.3, -307.9)]
const YARDA_P := [10.0, 15.2]                                       # its white gate, metres along
const YARDA_S := [Vector2(778.3, -307.9), Vector2(783.2, -309.3)]
const NAVE_N := [Vector2(789.0, -331.9), Vector2(817.4, -341.3), Vector2(820.6, -332.6), Vector2(792.2, -323.2)]
const NAVE_E := [Vector2(815.6, -330.9), Vector2(820.6, -332.5), Vector2(825.3, -317.4), Vector2(819.8, -315.6)]
const PATIO_S := [Vector2(801.4, -297.6), Vector2(821.6, -300.1)]
const PATIO_E := [Vector2(826.2, -307.6), Vector2(825.4, -317.2)]
const PARCELA := [Vector2(787.6, -288.9), Vector2(811.0, -233.6), Vector2(829.0, -238.8), Vector2(829.0, -256.0), Vector2(824.3, -268.0), Vector2(806.5, -293.0), Vector2(787.6, -288.9)]
const TERRIZO := [219.0, 284.0, 11.4, 16.6]                         # the red dirt between the pavement and that fence
const SETO_L := [20.0, 126.0, 14.7]                                 # the hedge along the field

## the spot `s` metres down the road from its north end and `w` out to the west of its middle (east: less than nought)
static func ca(s: float, w: float) -> Vector2:
	var u: Vector2 = ((EJE_CA[1] as Vector2) - (EJE_CA[0] as Vector2)).normalized()
	return (EJE_CA[0] as Vector2) + u * s + Vector2(-u.y, u.x) * w

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_CA:
		var place = load("res://scripts/antigua_buen.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

static func farolas_ca(which: String) -> Array:
	match which:
		"arroyo":
			return [ca(65.6, -6.9), ca(94.0, -6.9), ca(128.4, -6.9)]
	return []

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "AntiguaBuen_" + which
	what = "the old Madrid road by the Calle del Buen Suceso, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc9b797, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	_mats["terrizo"] = W._tmat(0xb98a62, "tierra", 2.9)
	_mats["barro"] = W._tmat(0x6a6350, "tierra", 1.9)
	_mats["asfalto_ca"] = W._tmat(0x77747a, "asphalt", 3.1)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["seto_ca"] = W._tmat(0x5d6f3a, "leaf", 1.2)
	_mats["seto_seco"] = W._tmat(0x9a8f55, "leaf", 1.2)
	_mats["olivilla"] = W._tmat(0x7f9068, "leaf", 1.0)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.78, 0.72, 0.62))
	_mats["bloque"] = _glow(_blocks(Color(0.98, 0.95, 0.9)), 0.05)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["red"] = _alambre()
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	lane = [[EJE_CA[0], EJE_CA[1], 5.5]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in farolas_ca(parte):
		if _hueco_farola(p):
			_lamp(p)
			home()
			_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _hueco_farola(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 12.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 12.0:
			return false
	return true

# ---------------- pieces ----------------
## a wire fence on a kerb `foot` high, along that line, and what stops you: as tall as the wire
func _valla(l: Array, foot: float, hi: float, every := 3.0) -> void:
	for i in l.size() - 1:
		_pared(l[i], l[i + 1], foot, "hormigon", 0xb4aea2, 0.2)
		_alambrada(l[i], l[i + 1], foot, hi, false, every, -0.1)
		_tope(l[i], l[i + 1], hi)

## the same without the kerb, its posts in the ground
func _cerca_campo(a: Vector2, b: Vector2, hi: float) -> void:
	_alambrada(a, b, 0.12, hi, false, 3.6, 0.0)
	_tope(a, b, hi)
	runs.append([a, b])

func _tope(a: Vector2, b: Vector2, hi: float) -> void:
	home()
	var d := b - a
	var n := maxi(1, ceili(d.length() / 4.0))
	var turn := atan2(-d.y, d.x)
	for i in n:
		var m := a.lerp(b, (i + 0.5) / n)
		solid(Vector3(m.x, _h(m) + hi / 2.0 - 0.1, m.y), Vector3(d.length() / n, hi + 0.3, 0.1), turn)

## upright bars on a foot `lo` high
func _reja_ca(a: Vector2, b: Vector2, lo: float, hi: float, hex: int, step := 0.2) -> void:
	var ln := face(a, b)
	var y := _span(a, b).y
	for h: float in [lo + 0.08, hi - 0.12]:
		box(0.0, y + h, -0.12, ln, 0.05, 0.04, hex)
	var posts := maxi(1, roundi(ln / 2.6))
	for i in posts + 1:
		box(clampf(ln * i / posts - 0.03, 0.0, ln - 0.06), y + lo - 0.1, -0.13, 0.06, hi - lo + 0.1, 0.06, hex)
	var n := maxi(1, roundi(ln / step))
	for i in range(1, n):
		box(ln * i / n - 0.012, y + lo + 0.06, -0.112, 0.024, hi - lo - 0.1, 0.024, hex)
	home()
	_tope(a, b, hi)

func _arbusto(p: Vector2, r: float, key: String) -> void:
	home()
	var o := MapData.at(p)
	ball(o + Vector3(0, r * 0.75, 0), r, key, 1.0, 7, 4)
	ball(o + Vector3(r * 0.55, r * 0.5, -r * 0.4), r * 0.7, key, 0.9, 6, 4)

# ---------------- the fence before the peat yard ----------------
func _suelo_valla() -> void:
	pass

func _obra_valla() -> void:
	_valla(VALLA, 0.3, 1.9)
	_pared(FONDO_V[0], FONDO_V[1], 1.8, "bloque", 0xb4aea2, 0.2)
	_prado([Vector2(686.0, -400.6), Vector2(698.0, -400.8), Vector2(704.0, -388.6), Vector2(697.0, -386.4)], 90, 7101, 0.2, 0.55, 0.7)
	_prado([Vector2(688.4, -404.4), Vector2(696.2, -407.6), Vector2(686.2, -434.2), Vector2(674.2, -461.8), Vector2(664.0, -464.6)], 240, 7102, 0.2, 0.6, 0.6)
	_arbusto(Vector2(700.4, -391.0), 0.8, "olivilla")

# ---------------- the inn's asphalt ----------------
func _suelo_parking() -> void:
	_plancha(ASFALTO, "asfalto_ca", 0.05, "parking_ca")

func _obra_parking() -> void:
	_valla(SETO_P, 0.5, 1.4, 2.6)
	for q: Array in [[701.8, -384.9, 0.7], [704.2, -385.6, 0.85], [706.9, -386.4, 0.7], [710.2, -387.6, 0.75], [700.7, -380.6, 0.6], [702.6, -375.6, 0.7], [706.6, -365.6, 0.65]]:
		_arbusto(Vector2(q[0], q[1]), q[2], "seto_ca")
	trees_put.append([704.6, -370.4, 2, 0.9, 0.4])
	# the white wall round the corner, its piers and green rails
	var l := LETRERO
	for i in 3:
		_pared(l[i], l[i + 1], 1.15, "blanco", 0xe4e2da, 0.22)
		var ln := face(l[i], l[i + 1])
		var y := _span(l[i], l[i + 1]).y
		var n := maxi(1, roundi(ln / 3.0))
		for k in n + 1:
			box(clampf(ln * k / n - 0.17, 0.0, ln - 0.34), y - 0.2, -0.29, 0.34, 2.3, 0.33, "blanco")
		for h: float in [1.45, 1.85]:
			box(0.0, y + h, -0.16, ln, 0.06, 0.06, 0x3f5a48)
		home()
		_tope(l[i], l[i + 1], 1.9)
	face(l[0], l[1])
	var y0 := _span(l[0], l[1]).y
	_cartel("AZULEJOS  PAVIMENTOS", 6.3, y0 + 0.62, 5.2, 0.42, 0xf4f3ee, 0x2b2b30, 0.05)
	_cartel("ESTUFAS Y CHIMENEAS", 6.3, y0 + 0.16, 5.2, 0.42, 0xf4f3ee, 0x2b2b30, 0.05)
	home()
	# the canopy of brown sheet over the places behind it
	var d: Vector2 = ((l[1] as Vector2) - (l[0] as Vector2)).normalized()
	var back := Vector2(d.y, -d.x)
	var a: Vector2 = pt([l[0], l[1]], 4.9) + back * 0.35
	var b: Vector2 = (l[1] as Vector2) + back * 0.35
	var c := b + back * 4.7
	var e := a + back * 4.7
	var top := maxf(_h(a), _h(c)) + 2.45
	for q: Array in [[a, 0.0], [b, 0.0], [c, 0.45], [e, 0.45]]:
		var p: Vector2 = q[0]
		bar(Vector3(p.x, _h(p) - 0.2, p.y), Vector3(p.x, top + (q[1] as float), p.y), 0.09, 0.09, 0x4c5a4c)
		solid(Vector3(p.x, _h(p) + 1.2, p.y), Vector3(0.14, 2.4, 0.14))
		feet.append(p)
	var over := d * 0.4
	var eaves := back * 0.4
	var r: Array = [a - over - eaves, b + over - eaves, c + over + eaves, e - over + eaves]
	var v: Array = []
	for i in 4:
		v.append(Vector3(r[i].x, top + (0.0 if i < 2 else 0.5), r[i].y))
	quad(v[0], v[1], v[2], v[3], 0x9c9078, Vector3.UP)
	quad(v[0] - Vector3.UP * 0.06, v[1] - Vector3.UP * 0.06, v[2] - Vector3.UP * 0.06, v[3] - Vector3.UP * 0.06, 0x6e6555, Vector3.DOWN)
	for i in 4:
		bar(v[i] - Vector3.UP * 0.03, v[(i + 1) % 4] - Vector3.UP * 0.03, 0.1, 0.06, 0xb7ab92)
	for k in range(1, 9):
		bar((v[0] as Vector3).lerp(v[1], k / 9.0) + Vector3.UP * 0.02, (v[3] as Vector3).lerp(v[2], k / 9.0) + Vector3.UP * 0.02, 0.05, 0.03, 0xb0a58d)

# ---------------- the green plot and the green doors ----------------
func _suelo_corral() -> void:
	pass

func _obra_corral() -> void:
	_valla(CORRAL_S, 0.45, 1.8)
	_valla(CORRAL_CA, 0.95, 2.1)
	_reja_ca(VERJA[0], VERJA[1], 0.1, 1.95, 0x1f2022, 0.16)
	runs.append([VERJA[0], VERJA[1]])
	_pared(BLANCA_CA[0], BLANCA_CA[1], 2.0, "blanco", 0xd8d5cc, 0.2)
	_ladrillo(HUERTO[0], HUERTO[1], 2.1, 4.0, false, 40.0)
	for m: Array in MURETE:
		_valla([ca(m[0], MURETE_W), ca(m[1], MURETE_W)], 0.45, 1.6, 4.2)
	_valla([MURETE_SOL[0], MURETE_SOL[1]], 0.45, 1.6, 4.2)
	_prado([Vector2(708.4, -349.4), Vector2(720.8, -347.4), Vector2(726.0, -342.6), Vector2(734.4, -320.2), Vector2(722.0, -317.6), Vector2(708.6, -314.4), Vector2(680.0, -308.4), Vector2(676.0, -330.0), Vector2(714.6, -335.4)], 420, 7121, 0.18, 0.5, 0.92)
	for q: Array in [[690.4, -320.6, 0, 0.9, 0.3], [701.0, -317.8, 0, 1.05, 1.4], [712.4, -323.0, 0, 1.0, 2.2], [722.6, -324.4, 1, 1.0, 0.8], [680.6, -315.4, 1, 0.95, 2.7], [723.2, -344.0, 1, 1.25, 1.0]]:
		trees_put.append(q)

# ---------------- the stream ----------------
func _suelo_arroyo() -> void:
	_plancha(BARRANCO, "barro", 0.02, "barranco_ca")
	var libre := BARRANCO.duplicate()                # (short of the avenue's trees, as the strip of dirt)
	libre[4] = Vector2(748.8, -362.5)
	libre[5] = Vector2(746.3, -368.2)
	(W.street_plots.back() as Dictionary)["cleared"] = ccw(libre)

func _obra_arroyo() -> void:
	_pared(PRETIL[0], PRETIL[1], 0.7, "hormigon", 0xc2b9a8, 0.36)
	for i in 2:
		var a: Vector2 = BARANDA[i]
		var b: Vector2 = BARANDA[i + 1]
		home()
		var n := maxi(1, roundi(a.distance_to(b) / 1.8))
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			bar(MapData.at(p, -0.3), MapData.at(p, 1.0), 0.05, 0.05, 0x7a4632)
		for h: float in [0.52, 0.98]:
			bar(MapData.at(a, h), MapData.at(b, h), 0.045, 0.045, 0x7a4632)
		_tope(a, b, 1.0)
		runs.append([a, b])
	_prado(BARRANCO.duplicate(), 90, 7131, 0.5, 1.25, 0.75)
	for q: Array in [[743.8, -371.6, 0, 0.95, 0.4], [754.6, -368.4, 0, 1.0, 1.9], [751.6, -361.2, 0, 0.85, 2.8]]:
		trees_put.append(q)
	# the hedge gone wild along the field
	var rng := RandomNumberGenerator.new()
	rng.seed = 7132
	var s: float = SETO_L[0]
	var k := 0
	while s < SETO_L[1]:
		var p := ca(s, -SETO_L[2] + rng.randf_range(-0.7, 0.7))
		_arbusto(p, rng.randf_range(0.75, 1.35), ["seto_ca", "olivilla", "seto_seco"][[0, 0, 1, 0, 2][k % 5]])
		if k % 6 == 3:
			var b := ca(s, -17.3)                     # (behind the hedge: within 9.5 m of an avenue tree, matojos.gd would leave that one out)
			trees_put.append([b.x, b.y, 0, rng.randf_range(0.6, 0.8), rng.randf() * TAU])
		s += rng.randf_range(1.9, 3.1)
		k += 1
	for i in 3:
		_cerca_campo(ALAMBRE_T[i], ALAMBRE_T[i + 1], 1.5)
	_prado([Vector2(761.0, -352.0), Vector2(787.4, -349.6), Vector2(814.6, -342.4), Vector2(789.0, -333.6), Vector2(777.0, -328.6), Vector2(770.6, -330.4)], 300, 7133, 0.2, 0.6, 0.6)

# ---------------- the furniture works ----------------
func _suelo_muebles() -> void:
	_plancha([ca(TERRIZO[0], -TERRIZO[2]), ca(TERRIZO[0], -TERRIZO[3]), ca(TERRIZO[1], -TERRIZO[3]), ca(TERRIZO[1], -TERRIZO[2])], "terrizo", 0.02, "terrizo_ca")
	# (matojos.gd plants no tree of the avenue with one of these rings six metres behind it: this one starts past that)
	(W.street_plots.back() as Dictionary)["cleared"] = ccw([ca(TERRIZO[0], -13.2), ca(TERRIZO[0], -TERRIZO[3]), ca(TERRIZO[1], -TERRIZO[3]), ca(TERRIZO[1], -13.2)])

func _obra_muebles() -> void:
	for l: Array in [YARDA_N, [YARDA_W[0], pt(YARDA_W, YARDA_P[0])], [pt(YARDA_W, YARDA_P[1]), YARDA_W[1]], YARDA_S]:
		_pared(l[0], l[1], 0.4, "ladrillo_tapia", 0xb9a58e, 0.24)
		_reja_ca(l[0], l[1], 0.42, 1.55, 0xeceae2)
	var g := [pt(YARDA_W, YARDA_P[0]), pt(YARDA_W, YARDA_P[1])]
	_reja_ca(g[0], g[1], 0.08, 1.6, 0xeceae2, 0.14)
	runs.append(g)
	_bloque(NAVE_N, 3.3, "bloque", "fibro")
	_bloque(NAVE_E, 2.9, "bloque", "fibro")
	_pared(PATIO_S[0], PATIO_S[1], 2.0, "hormigon", 0xb4b0a7, 0.2)
	_pared(PATIO_E[0], PATIO_E[1], 2.0, "hormigon", 0xb4b0a7, 0.2)
	for q: Array in [[Vector2(806.0, -309.0), 1.3, 0.6], [Vector2(812.0, -304.6), 1.6, 0.5], [Vector2(818.6, -308.4), 1.2, 0.7]]:
		_monton_s(q[0], q[1], q[2], "escombro")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7141
	for i in 9:                                    # boards and boxes in the yard, by the wall
		_trasto(Vector2(804.0 + i * 1.75, -301.3 - (i % 3) * 1.4), rng, [0x8a6a48, 0xb09a78, 0xd8d4c8][i % 3], Vector3(1.3, 0.5, 0.9))
	_prado([Vector2(803.0, -300.0), Vector2(819.0, -302.4), Vector2(823.0, -308.0), Vector2(818.0, -314.6), Vector2(814.0, -328.0), Vector2(796.0, -322.6)], 150, 7142, 0.2, 0.7, 0.7)
	# the wired plot and its old slabs
	for i in PARCELA.size() - 1:
		_cerca_campo(PARCELA[i], PARCELA[i + 1], 1.4)
	for i in 11:
		_trasto(Vector2(804.6 + i * 1.85, -264.4 - i * 0.42 + (i % 3) * 0.9), rng, [0xb9b4a8, 0xa9a498, 0xc8c3b6][i % 3], Vector3(2.0, 0.32, 1.2))
	_prado([Vector2(789.6, -287.6), Vector2(811.8, -235.2), Vector2(827.6, -239.8), Vector2(827.6, -256.0), Vector2(822.8, -267.4), Vector2(806.0, -291.2)], 420, 7143, 0.2, 0.6, 0.55)

## one lying thing of about that size, turned at random
func _trasto(p: Vector2, rng: RandomNumberGenerator, hex: int, size: Vector3) -> void:
	var turn := rng.randf() * TAU
	var big := size * rng.randf_range(0.7, 1.2)
	_xf = Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, rng.randf_range(-0.07, 0.07)), MapData.at(p, -0.08))
	box(-big.x / 2.0, 0.0, -big.z / 2.0, big.x, big.y, big.z, hex)
	home()
	solid(MapData.at(p, big.y / 2.0 - 0.08), big, turn)
