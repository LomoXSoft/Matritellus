extends "res://scripts/antigua_buen.gd"
## The old Madrid–Cádiz road from the inn by the north roundabout down to the south funeral home, past the side street of
## the new terraces (fourth tour with Street View, the tenth place; the user, 28 Dec 2026: «Sigue con lo siguiente
## mientras Sistemas suelta Godot»). The map had the long white stores and the nave alone on bare ground, and nothing at
## all across the road. From Street View (November 2024) and today's aerial:
##   aceras    the wide pavements of greenish concrete, broken where one drives in, their planes in round pits, the benches
##   hostal    the gravel where the inn's guests park, the earth before the long whitewashed stores, the ivy
##   muebles   the gravel before the furniture shop, the iron gate beside the stores, the plot full of weeds behind its low wall
##   senorio   the earth before the grey nave, the walls from it to the side street with their gates, the yard inside
##   solar     the old asphalt lane by the wired plot: its brick wall, its rusty gate, the wire on its foot, the pines
##   campo     the ploughed edge and the scrub across the road, the gravel before the blue nave, its round clipped trees
## The houses are casas_calles.gd's (atq_*), the inn and its paving trasgo.gd's, the lamps resto_n4.gd's, the funeral home
## tanatorio_sur.gd's, the wall of the empty lot avenida_norte.gd's: none of them is moved.
## Races run along this road: but for the trees and lamps nothing solid stands within nine metres of its middle.
## Along the road everything is told in [s, d]: metres down it from (281.7, -1496.0), metres out to the east (west: < 0).

const TrazoSN := preload("res://scripts/senorio_trazo.gd")
const PARTES_SN := ["aceras", "hostal", "muebles", "senorio", "solar", "campo"]
const EJE_SN := [Vector2(281.7, -1496.0), Vector2(284.2, -1477.6), Vector2(285.5, -1467.8), Vector2(287.2, -1457.8), Vector2(291.6, -1434.0), Vector2(295.9, -1413.0), Vector2(301.6, -1386.9), Vector2(308.3, -1360.1),
	Vector2(320.1, -1319.1), Vector2(326.0, -1300.7), Vector2(330.4, -1288.7), Vector2(339.0, -1265.7), Vector2(346.1, -1249.0), Vector2(361.2, -1214.3), Vector2(390.6, -1147.1)]
const ACERAS_SN := [[46.0, 82.0, -1.0], [90.5, 121.0, -1.0], [136.5, 157.5, -1.0], [167.0, 184.5, -1.0], [189.0, 201.5, -1.0], [218.8, 278.5, -1.0], [3.0, 341.0, 1.0]]
const DENTRO_D := 5.5
const FUERA_D := 10.2
const ARBOL_SN := 7.0
## [s, side, size]
const ARBOLES_SN := [[52.4, -1.0, 1.0], [62.4, -1.0, 1.15], [72.8, -1.0, 1.2], [97.3, -1.0, 0.5], [107.1, -1.0, 1.0], [117.8, -1.0, 0.95], [143.9, -1.0, 1.0], [155.8, -1.0, 1.3], [173.6, -1.0, 1.0], [182.4, -1.0, 1.0], [192.4, -1.0, 0.7], [199.7, -1.0, 1.35],
	[219.8, -1.0, 1.15], [229.0, -1.0, 0.95], [240.5, -1.0, 1.05], [253.4, -1.0, 0.9], [264.2, -1.0, 0.8], [276.8, -1.0, 0.85],
	[27.2, 1.0, 0.8], [36.8, 1.0, 1.2], [51.9, 1.0, 0.7], [64.8, 1.0, 1.05], [74.8, 1.0, 0.75], [103.9, 1.0, 0.95], [146.5, 1.0, 0.9], [160.7, 1.0, 0.95], [172.4, 1.0, 1.0], [184.5, 1.0, 1.0], [197.6, 1.0, 1.05], [214.9, 1.0, 0.55], [228.2, 1.0, 1.15], [242.4, 1.0, 1.35], [256.2, 1.0, 1.2],
	[271.1, 1.0, 1.0], [281.6, 1.0, 0.95], [313.2, 1.0, 0.8], [322.8, 1.0, 1.0], [335.2, 1.0, 0.8]]
const BANCOS_SN := [58.6, 170.3, 230.6]
const MACHONES := [0.55, 3.75, 4.3, 14.4, 15.2, 18.3]          # along the front by the nave, from the corner of the side street
const PUERTA_S := [299.0, 302.0]                                # the gate in the south wall of the side street (x)
const BIDON := [149.0, -6.7]
## the neighbours' cars: where, and the way they look
const SITIOS_SN := {
	"hostal": [[47.2, -11.5, -1.0], [49.9, -11.6, -1.0], [52.6, -11.4, -1.0], [55.3, -11.5, -1.0]],
	"muebles": [[131.6, -13.4, -1.0], [134.6, -13.2, -1.0], [139.0, -13.6, -1.0]],
	"campo": [[296.6, 17.3, 1.0], [299.3, 17.1, 1.0]]}

static func largos_sn() -> Array:
	var out: Array = [0.0]
	for i in EJE_SN.size() - 1:
		out.append(float(out[i]) + (EJE_SN[i] as Vector2).distance_to(EJE_SN[i + 1]))
	return out

## the spot s metres down the road and d out to the east; at a bend it lies on the line that halves the corner
static func sn(s: float, d := 0.0) -> Vector2:
	var ls := largos_sn()
	var n := EJE_SN.size()
	var i := 0
	while i < n - 2 and s > float(ls[i + 1]):
		i += 1
	var u: Vector2 = ((EJE_SN[i + 1] as Vector2) - (EJE_SN[i] as Vector2)).normalized()
	for j: int in [i, i + 1]:
		if j > 0 and j < n - 1 and absf(s - float(ls[j])) < 0.001:
			var v: Vector2 = ((EJE_SN[j] as Vector2) - (EJE_SN[j - 1] as Vector2)).normalized()
			var w: Vector2 = ((EJE_SN[j + 1] as Vector2) - (EJE_SN[j] as Vector2)).normalized()
			var mid := (v + w).normalized()
			return (EJE_SN[j] as Vector2) + Vector2(mid.y, -mid.x) * d
	return (EJE_SN[i] as Vector2) + u * (s - float(ls[i])) + Vector2(u.y, -u.x) * d

## the way down the road there
static func rumbo_sn(s: float) -> Vector2:
	return (sn(s + 0.4) - sn(s - 0.4)).normalized()

## the places along the road where a line from s0 to s1 has to bend
static func quiebros_sn(s0: float, s1: float) -> Array:
	var out: Array = [s0]
	for l: float in largos_sn():
		if l > s0 + 0.05 and l < s1 - 0.05:
			out.append(l)
	out.append(s1)
	return out

static func franja_sn(s0: float, s1: float, d0: float, d1: float) -> Array:
	var ss := quiebros_sn(s0, s1)
	var out: Array = []
	for s: float in ss:
		out.append(sn(s, d0))
	ss.reverse()
	for s: float in ss:
		out.append(sn(s, d1))
	return out

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_SN:
		var place = load("res://scripts/senorio.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Senorio_" + which
	what = "the old Madrid road by the north inn, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["acera_sn"] = W._tmat(0xbfc0ab, "asphalt", 3.8)
	_mats["boca_sn"] = W._tmat(0xb7ab98, "asphalt", 3.0)
	_mats["asfalto_sn"] = W._tmat(0x837d76, "asphalt", 2.7)
	_mats["terrizo_sn"] = W._tmat(0xbfa684, "tierra", 2.9)
	_mats["grava_sn"] = W._tmat(0xa39d92, "tierra", 1.0)
	_mats["labor_sn"] = W._tmat(0xa97a52, "tierra", 1.7)
	_mats["firme_sn"] = W._tmat(0x77727a, "asphalt", 3.0)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	_mats["hiedra_sn"] = W._tmat(0x4f7a34, "leaf", 1.0)
	_mats["mata_sn"] = W._tmat(0x87884f, "leaf", 1.0)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.76, 0.73, 0.67))
	_mats["bloque"] = _glow(_blocks(Color(0.93, 0.92, 0.89)), 0.05)
	_mats["red"] = _alambre()
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	lane = []
	for i in EJE_SN.size() - 1:
		lane.append([EJE_SN[i], EJE_SN[i + 1], 5.5])
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

## the slope round a floor (ortega.gd), of asphalt where it gives on to a street: of earth it drew an
## ochre line there
func _talud(ring: PackedVector2Array, lift: float) -> void:
	home()
	var n := ring.size()
	var far: Array[Vector2] = []
	for i in n:
		var p := ring[i]
		var u := (p - ring[posmod(i - 1, n)]).normalized()
		var v := (ring[(i + 1) % n] - p).normalized()
		var w := (Vector2(u.y, -u.x) + Vector2(v.y, -v.x)).normalized() * 0.8
		if Geometry2D.is_point_in_polygon(p + w * 0.05, ring):
			w = -w
		far.append(p + w)
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var m := maxi(1, roundi(a.distance_to(b) / 2.5))
		for k in m:
			var p := a.lerp(b, float(k) / m)
			var q := a.lerp(b, float(k + 1) / m)
			var r := far[i].lerp(far[(i + 1) % n], float(k) / m)
			var t := far[i].lerp(far[(i + 1) % n], float(k + 1) / m)
			var out := r.lerp(t, 0.5)
			var street: bool = MapData.road_edge_dist(out) < 0.1 and int(MapData.road_hit.road["k"]) == 0
			var key := "firme_sn" if street else "arcen"
			tri(MapData.at(p, lift), MapData.at(q, lift), MapData.at(t, -0.24), key, Vector3.UP)
			tri(MapData.at(p, lift), MapData.at(t, -0.24), MapData.at(r, -0.24), key, Vector3.UP)

# ---------------- the pavements ----------------
func _suelo_aceras() -> void:
	for a: Array in ACERAS_SN:
		var sg: float = a[2]
		_plancha(franja_sn(a[0], a[1], sg * DENTRO_D, sg * FUERA_D), "acera_sn", 0.08, "senorio_acera")
		var s: float = float(a[0]) + 3.0                     # its joints
		while s < float(a[1]) - 1.0:
			_lay_map(ccw(franja_sn(s, s + 0.03, sg * (DENTRO_D + 0.2), sg * (FUERA_D - 0.1))), 0.09, 0x98988a)
			s += 3.0
	for t: Array in ARBOLES_SN:                              # the round pits
		var p := sn(t[0], float(t[1]) * ARBOL_SN)
		var ring := PackedVector2Array()
		for i in 12:
			ring.append(p + Vector2(cos(i * TAU / 12.0), sin(i * TAU / 12.0)) * 0.46)
		_lay_map(ccw(Array(ring)), 0.1, "arcen")

func _bordillo_sn(a: Vector2, b: Vector2, up := 0.05, high := 0.14, hex := 0xb9b5a2) -> void:
	home()
	var n := maxi(1, ceili(a.distance_to(b) / 3.0))
	for i in n:
		bar(MapData.at(a.lerp(b, float(i) / n), up), MapData.at(a.lerp(b, float(i + 1) / n), up), 0.15, high, hex)

func _obra_aceras() -> void:
	for a: Array in ACERAS_SN:
		var sg: float = a[2]
		var ss := quiebros_sn(a[0], a[1])
		for i in ss.size() - 1:
			_bordillo_sn(sn(ss[i], sg * (DENTRO_D + 0.09)), sn(ss[i + 1], sg * (DENTRO_D + 0.09)))
		for s: float in [float(a[0]) + 0.07, float(a[1]) - 0.07]:
			_bordillo_sn(sn(s, sg * DENTRO_D), sn(s, sg * FUERA_D))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9301
	for t: Array in ARBOLES_SN:
		var p := sn(t[0], float(t[1]) * ARBOL_SN)
		trees_put.append([p.x, p.y, 0, t[2], float(t[0])])
		_tuft(p + Vector2(0.28, 0.1), rng.randf_range(0.1, 0.2), rng)
	_hojas_sn(rng)
	for s: float in BANCOS_SN:
		_banco_sn(sn(s, -9.5), rumbo_sn(s))
	var e := rumbo_sn(BIDON[0])                              # (the town's own bin, props.gd: it can be knocked over)
	W.extra_props.append(["container", sn(BIDON[0], BIDON[1]), atan2(e.y, -e.x), 0])
	_disco_sn(sn(45.2, -10.6), rumbo_sn(45.2), 40)
	_disco_sn(sn(104.9, -9.6), rumbo_sn(104.9), 0)
	_disco_sn(sn(188.0, 9.6), -rumbo_sn(188.0), 40)

## the dry leaves of the planes, thickest at the foot of the kerb
func _hojas_sn(rng: RandomNumberGenerator) -> void:
	home()
	pieces += 1
	for t: Array in ARBOLES_SN:
		for i in 26:
			var s := float(t[0]) + rng.randf_range(-3.4, 3.4)
			var d := rng.randf_range(DENTRO_D + 0.25, FUERA_D - 0.2) if i % 3 else rng.randf_range(DENTRO_D + 0.2, DENTRO_D + 0.6)
			var on := false                                  # (only over a pavement: on the ground beside it they would sink)
			for a: Array in ACERAS_SN:
				on = on or (a[2] == t[1] and s > float(a[0]) + 0.2 and s < float(a[1]) - 0.2)
			if not on:
				continue
			var o := MapData.at(sn(s, float(t[1]) * d), 0.095)
			var g := rng.randf() * TAU
			var r := rng.randf_range(0.05, 0.1)
			tri(o + Vector3(cos(g), 0, sin(g)) * r, o + Vector3(cos(g + 2.2), 0.12, sin(g + 2.2)) * r, o + Vector3(cos(g + 4.1), 0, sin(g + 4.1)) * r, [0xa8703a, 0xc08a48, 0x8a5a30, 0xb59a52][rng.randi() % 4], Vector3.UP)

## a bench of white concrete, its back to nobody
func _banco_sn(p: Vector2, u: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), MapData.at(p, 0.08))
	box(-0.95, 0.36, -0.24, 1.9, 0.09, 0.48, 0xe9e7df)
	for x: float in [-0.62, 0.44]:
		box(x, -0.1, -0.16, 0.18, 0.46, 0.32, 0xdedbd1)
		box(x - 0.05, -0.1, -0.2, 0.28, 0.16, 0.4, 0xdedbd1)
	home()
	solid(MapData.at(p, 0.3), Vector3(1.9, 0.5, 0.48), atan2(-u.y, u.x))
	feet.append(p)

## a round sign on its post that looks to `to`: the limit, or 0 for «no overtaking»
func _disco_sn(p: Vector2, to: Vector2, kmh: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), MapData.at(p, 0.05))
	box(-0.03, -0.3, -0.07, 0.06, 2.8, 0.05, 0x9a9d9e)
	for ring: Array in [[0.3, 0.0, 0xc1272d, 1.0], [0.225, 0.012, 0xf4f3ee, 1.0], [0.3, -0.012, 0x9a9d9e, -1.0]]:
		var o := Vector3(0, 2.2, float(ring[1]))
		for i in 16:
			var a := i * TAU / 16.0
			var b := (i + 1) * TAU / 16.0
			tri(o, o + Vector3(cos(a), sin(a), 0) * float(ring[0]), o + Vector3(cos(b), sin(b), 0) * float(ring[0]), ring[2], Vector3(0, 0, ring[3]))
	if kmh > 0:
		_text(str(kmh), Vector3(0, 2.2, 0.03), 48, 0x1d1f22, 0.0052)
	else:
		for q: Array in [[-0.165, 0xc1272d], [0.025, 0x1d1f22]]:      # the two cars, the red one passing
			box(q[0], 2.13, 0.014, 0.14, 0.08, 0.006, q[1])
			box(float(q[0]) + 0.025, 2.21, 0.014, 0.09, 0.05, 0.006, q[1])
	home()
	solid(MapData.at(p, 1.3), Vector3(0.08, 2.6, 0.08))
	feet.append(p)

# ---------------- the inn's gravel and the long white stores ----------------
func _suelo_hostal() -> void:
	_plancha(TrazoSN.GRAVA_H, "grava_sn", 0.052, "senorio_grava_h")
	_plancha(TrazoSN.TERRIZO_A, "terrizo_sn", 0.052, "senorio_terrizo_a")
	_lay(TrazoSN.BOCA_1, "boca_sn", 0.066)

func _obra_hostal() -> void:
	# (the big iron gate of the stores is casas_calles.gd's, atq_084: only the way in to it is here)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9311
	for i in 17:                                             # the ivy at the foot of the south end
		var s := lerpf(108.0, 123.2, i / 16.0)
		_arbusto(sn(s, -12.75 + rng.randf_range(-0.12, 0.25)), rng.randf_range(0.42, 0.72), "hiedra_sn" if rng.randf() < 0.75 else "mata_sn")
	for i in 40:
		_tuft(sn(rng.randf_range(63.0, 107.0), rng.randf_range(-13.2, -12.7)), rng.randf_range(0.12, 0.3), rng)
	for i in 34:
		_tuft(sn(rng.randf_range(63.0, 121.0), rng.randf_range(-11.4, -10.4)), rng.randf_range(0.1, 0.22), rng)

# ---------------- the furniture shop ----------------
func _suelo_muebles() -> void:
	_plancha(TrazoSN.GRAVA_M, "grava_sn", 0.052, "senorio_grava_m")
	_lay(TrazoSN.MANCHA, "asfalto_sn", 0.066)

func _obra_muebles() -> void:
	var y := -14.0
	_portalon(sn(128.6, y), sn(125.4, y), 2.5, 0x9ba3a5, 0x6b7072)
	_pared(sn(125.35, y), sn(124.5, -13.85), 2.5, "blanco", 0xcfc8b8, 0.24)
	_pared(sn(129.05, y), sn(128.65, y), 2.5, "blanco", 0xcfc8b8, 0.24)
	_pared(TrazoSN.SHOP_N, sn(128.95, y - 0.3), 2.3, "blanco", 0xcfc8b8, 0.2)
	_ladrillo(TrazoSN.HUECO[0], TrazoSN.HUECO[1], 1.7, 3.2)
	_prado([sn(142.2, -16.2), sn(151.0, -16.0), sn(147.4, -24.6), sn(141.8, -24.9)], 130, 9321, 0.25, 0.65, 0.3)

# ---------------- the grey nave and the side street ----------------
func _suelo_senorio() -> void:
	_plancha(TrazoSN.TERRIZO_B, "terrizo_sn", 0.052, "senorio_terrizo_b")
	for r: Array in [TrazoSN.BOCA_2, TrazoSN.BOCA_3, TrazoSN.BOCA_4]:
		_lay(r, "boca_sn", 0.066)

func _obra_senorio() -> void:
	var l: Array = [TrazoSN.ESQ_N, TrazoSN.CASA_S]           # seen from the road the corner of the side street is on the left
	var m := MACHONES
	var end: float = TrazoSN.ESQ_N.distance_to(TrazoSN.CASA_S)
	for x: float in [0.0, m[1]]:                             # the brick gateway
		_pared(pt(l, x), pt(l, x + 0.55), 3.0, "ladrillo_tapia", 0xa5634a, 0.4)
	_portalon(pt(l, m[0]), pt(l, m[1]), 2.55, 0x77703f, 0x5d5a3a)
	face(l[0], l[1])
	var y := _span(pt(l, 0.0), pt(l, m[2])).y
	box(m[0], y + 2.62, -0.36, m[1] - m[0], 0.38, 0.32, "ladrillo_tapia")
	home()
	_ladrillo(pt(l, m[2]), pt(l, m[3]), 2.0, 5.0, false, 5.0)
	_pilar(pt(l, m[3]), l[1], m[4] - m[3], 2.6, 0.3, "revoco")
	_portalon(pt(l, m[4]), pt(l, m[5]), 2.4, 0x8f9aa0, 0x6d777c)
	_pared(pt(l, m[5]), pt(l, end - 0.03), 2.6, "revoco", 0xa8a297, 0.24)
	# the side street's north wall, to the terraces
	var n: Array = TrazoSN.CALLE_N
	_hiladas(n[1], n[0], -0.4, 1.95)
	_macizo(n[1], n[0], 1.95, 0.2)
	_hiladas(n[2], n[1], -0.4, 1.95)
	_macizo(n[2], n[1], 1.95, 0.2)
	runs.append([n[1], n[0]])
	# inside: the white box where they keep their tools, and the grass
	face(Vector2(303.0, -1301.9), Vector2(301.4, -1308.0))
	var g := _h(Vector2(301.0, -1304.8))
	box(0.0, g - 0.1, -2.4, 6.3, 2.6, 2.4, 0xdfe1de)
	box(-0.04, g + 2.5, -2.44, 6.38, 0.06, 2.48, 0xb9bcba)
	for k in 20:
		box(0.16 + k * 0.31, g + 0.12, 0.0, 0.07, 2.25, 0.025, 0xcfd2cf)
	solid(_xf * Vector3(3.15, g + 1.2, -1.2), Vector3(6.3, 2.6, 2.4), _xf.basis.get_euler().y)
	home()
	_prado([Vector2(272.0, -1310.5), Vector2(306.4, -1297.6), Vector2(302.2, -1317.0), Vector2(284.0, -1320.5), Vector2(268.0, -1315.0)], 190, 9331, 0.25, 0.7, 0.75)
	_disco_sn(sn(202.0, -13.4), sn(202.0, 0.0) - sn(202.0, -1.0), 30)

# ---------------- the lane, the wired plot ----------------
func _suelo_solar() -> void:
	_plancha(TrazoSN.TERRIZO_S, "terrizo_sn", 0.03, "senorio_terrizo_s")
	_lay(TrazoSN.CARRIL, "asfalto_sn", 0.05)

func _obra_solar() -> void:
	var l: Array = TrazoSN.ESTE_S                            # from the corner down the road: seen from it each b is on the left
	_ladrillo(l[1], l[0], 1.9, 4.2)
	_reja_ca(l[2], l[1], 0.05, 1.7, 0x7a4630, 0.15)
	home()
	for p: Vector2 in [l[1], l[2]]:
		box(p.x - 0.09, _h(p) - 0.3, p.y - 0.09, 0.18, 2.15, 0.18, 0x5b3527)
	runs.append([l[2], l[1]])
	for i in range(3, l.size()):
		_pared(l[i], l[i - 1], 0.55, "ladrillo_tapia", 0xa5634a, 0.14)
		_alambrada(l[i], l[i - 1], 0.6, 1.7, false, 3.0, -0.07)
		_tope(l[i], l[i - 1], 1.7)
	# the side street's south wall, its grey gate; the wall that parts the two plots
	var c: Array = TrazoSN.CALLE_S
	var w: Vector2 = c[0]
	var e: Vector2 = c[1]
	var k := e.distance_to(w) / (e.x - w.x)
	var g0 := e.lerp(w, (e.x - float(PUERTA_S[1])) * k / e.distance_to(w))
	var g1 := e.lerp(w, (e.x - float(PUERTA_S[0])) * k / e.distance_to(w))
	for q: Array in [[e, g0], [g1, w]]:
		_hiladas(q[0], q[1], -0.4, 2.0)
		_macizo(q[0], q[1], 2.0, 0.2)
		runs.append(q)
	_portalon(g0, g1, 2.3, 0x9aa2a4, 0x6b7072)
	var t: Array = TrazoSN.DENTRO
	_hiladas(t[0], t[1], -0.4, 1.7)
	_macizo(t[0], t[1], 1.7, 0.2)
	# the old kerb between the pavement and the lane
	var ss := quiebros_sn(236.0, 278.0)
	for i in ss.size() - 1:
		_bordillo_sn(sn(ss[i], -10.55), sn(ss[i + 1], -10.55), 0.08, 0.3, 0xa9a08e)
	for p: Vector2 in TrazoSN.PINOS:
		trees_put.append([p.x, p.y, 3, 0.85 + 0.12 * sin(p.x), p.y])
	for p: Vector2 in TrazoSN.OLIVOS:
		trees_put.append([p.x, p.y, 1, 0.8 + 0.1 * sin(p.x), p.y])
	_prado([sn(224.6, -25.5), sn(234.0, -25.0), sn(252.0, -26.0), sn(266.0, -27.5), sn(266.0, -58.0), sn(226.0, -58.0)], 260, 9341, 0.25, 0.7, 0.35)
	_prado([sn(213.5, -22.5), sn(221.0, -24.4), sn(207.0, -52.0), sn(200.0, -52.0)], 120, 9342, 0.25, 0.6, 0.8)
	_prado([sn(219.5, -17.2), sn(226.0, -17.2), sn(226.0, -21.2), sn(219.5, -20.4)], 40, 9343, 0.12, 0.35, 0.3)
	_prado([sn(234.0, -17.0), sn(256.0, -16.6), sn(269.0, -16.2), sn(267.0, -23.4), sn(252.0, -22.9), sn(234.0, -21.8)], 120, 9344, 0.12, 0.42, 0.3)

# ---------------- across the road ----------------
func _suelo_campo() -> void:
	_plancha(TrazoSN.BANDA, "labor_sn", 0.03, "senorio_banda")
	_plancha(TrazoSN.GRAVA_N, "grava_sn", 0.056, "senorio_grava_n")

func _obra_campo() -> void:
	for p: Vector2 in TrazoSN.REDONDOS:                      # the three round trees, clipped close
		home()
		var o := MapData.at(p, 0.05)
		drum(o - Vector3.UP * 0.2, 0.13, 0.1, 2.2, 0x6b5138, 8)
		ball(o + Vector3.UP * 2.95, 1.5, "hiedra_sn", 0.72, 12, 7)
		solid(o + Vector3.UP * 1.0, Vector3(0.26, 2.4, 0.26))
		feet.append(p)
	_prado(franja_sn(4.0, 45.0, 10.6, 12.6), 40, 9351, 0.1, 0.3, 0.5)
	_prado(franja_sn(45.0, 190.0, 10.5, 12.6), 130, 9352, 0.1, 0.35, 0.35)
	_prado(franja_sn(46.0, 118.0, 12.9, 34.0), 300, 9353, 0.25, 0.75, 0.25)
	_prado(franja_sn(118.0, 188.0, 12.9, 32.0), 300, 9354, 0.25, 0.75, 0.25)
	_prado(franja_sn(190.0, 282.0, 10.6, 12.8), 80, 9355, 0.1, 0.35, 0.45)

# ---------------- the neighbours' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return SITIOS_SN.has(parte)

func makes() -> Array:
	return ["z15", "panda", "julietta", "panda", "cuatrolatas"]

func bays() -> int:
	return SITIOS_SN[parte].size()

func wanted(hour: float) -> int:
	var day := hour >= 8.5 and hour < 20.0
	match parte:
		"hostal":
			return 4 if hour >= 12.0 and hour < 24.0 else 3
		"muebles":
			return 3 if day else 0
	return 2 if day else 0

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_SN[parte][i]
	var p := sn(q[0], q[1])
	var u := (sn(q[0], float(q[1]) + float(q[2])) - p).normalized()
	return [p, atan2(u.x, u.y)]
