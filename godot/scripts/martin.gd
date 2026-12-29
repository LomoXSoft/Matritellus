extends "res://scripts/ortega.gd"
## The Avenida de Martín Descalzo and the Calle de Camilo José Cela (fourth tour with Street View, third place; the user,
## 28 Dec 2026: «Sigue con Martín Descalzo mientras esperas el turno»). The avenue had its fronts; the block between the
## two streets, the plots and the lanes behind were bare ground. From Street View (the avenue: November 2024; the Calle
## de Camilo José Cela has only pictures of 2013, before the park) and today's aerial:
##   parque   the little park: beds of red volcanic stone and of grey gravel, cypresses, round bushes, the ring of
##            paving, the yellow court with its bars to exercise, benches, lamps like mushrooms
##   solar    the open plot to the north, its wall of blocks under a white strip
##   cela     the pavements of the Calle de Camilo José Cela and the walls behind the avenue's houses (from the air only)
##   caminos  the two dirt lanes to the west, with their walls of blocks, their poles and the weeds between them
## The md_* houses are casas_calles.gd's; the walls beyond the Calle de Camilo José Cela are ortega.gd's.

const PARTES_MD := ["parque", "solar", "cela", "caminos"]
# the park, fitted from the aerial onto the streets as the map has them
const BLOQUE_MD := [Vector2(278.30, -988.80), Vector2(314.26, -969.16), Vector2(324.61, -989.90), Vector2(294.56, -1018.67)]
const PICON := [Vector2(292.39, -1001.38), Vector2(297.27, -1002.88), Vector2(303.34, -1000.22), Vector2(307.61, -997.17), Vector2(311.50, -992.75), Vector2(313.28, -986.66), Vector2(313.81, -983.44), Vector2(317.66, -979.79), Vector2(322.53, -989.54), Vector2(295.21, -1015.69), Vector2(288.57, -1003.51)]
const GRAVA := [Vector2(312.68, -979.12), Vector2(308.44, -979.77), Vector2(305.00, -980.98), Vector2(299.79, -983.29), Vector2(294.73, -985.78), Vector2(292.88, -989.88), Vector2(292.11, -994.91), Vector2(290.09, -999.02), Vector2(287.28, -1001.13), Vector2(280.04, -987.85), Vector2(312.77, -969.98), Vector2(316.11, -976.67)]
const PASEO := [Vector2(287.28, -1001.15), Vector2(290.09, -999.02), Vector2(292.11, -994.91), Vector2(292.88, -989.88), Vector2(294.74, -985.78), Vector2(299.79, -983.29), Vector2(305.00, -980.98), Vector2(308.44, -979.77), Vector2(312.68, -979.12), Vector2(316.11, -976.69), Vector2(317.66, -979.79), Vector2(313.81, -983.44), Vector2(313.28, -986.66), Vector2(311.50, -992.74), Vector2(307.61, -997.17), Vector2(303.34, -1000.22), Vector2(297.27, -1002.87), Vector2(292.39, -1001.38), Vector2(288.58, -1003.51)]
const PISTA := [Vector2(298.39, -999.52), Vector2(310.03, -992.34), Vector2(306.79, -981.57), Vector2(294.98, -988.76)]
const TAPIA_P := [Vector2(313.32, -969.69), Vector2(278.3, -988.8)]                        # the walls south of the park, east to west
# the pavement round the open plot and down the far side of the Calle de Camilo José Cela, in one piece
const ACERA_N := [Vector2(299.19, -1024.57), Vector2(329.71, -1063.90), Vector2(331.28, -1062.69), Vector2(301.95, -1024.85), Vector2(301.91, -1024.16), Vector2(335.69, -991.83), Vector2(287.35, -894.98), Vector2(284.64, -893.09), Vector2(333.75, -991.49), Vector2(300.82, -1023.02)]
const ACERA_C := [Vector2(275.31, -891.06), Vector2(274.32, -891.55), Vector2(282.05, -907.53), Vector2(285.27, -914.96), Vector2(290.57, -925.16), Vector2(296.87, -937.46), Vector2(298.57, -940.76), Vector2(313.22, -969.70), Vector2(314.24, -969.13)]
const BLOQUES_MD := [Vector2(331.9, -1062.3), Vector2(340.5, -1047.0), Vector2(361.7, -1008.3), Vector2(368.5, -1005.95)]     # the wall of blocks, up to the one of ortega.gd
# the walls along that street, south to north, from corner to corner of the two houses the map has on it
const CELA_S := [Vector2(282.18, -907.47), Vector2(285.4, -914.9)]
const CELA_M := [Vector2(290.7, -925.1), Vector2(297.0, -937.4)]
const CELA_N := [Vector2(298.7, -940.7), Vector2(313.32, -969.69)]
const PORTADAS := [[CELA_M, 5.0, 8.6], [CELA_N, 6.0, 9.2]]
const SUR := [Vector2(248.1, -914.1), Vector2(264.5, -912.2), Vector2(282.18, -907.47)]     # ...and on the field, west to east
# the lanes
const VILLA := [Vector2(264.0, -980.2), Vector2(256.6, -982.0), Vector2(246.0, -985.6), Vector2(240.5, -987.0), Vector2(235.0, -987.4), Vector2(230.6, -985.6), Vector2(226.0, -982.2), Vector2(220.0, -978.6), Vector2(213.8, -974.2), Vector2(207.5, -968.1), Vector2(203.0, -962.5), Vector2(197.0, -954.0), Vector2(189.8, -943.0), Vector2(183.0, -925.0), Vector2(176.7, -911.0), Vector2(173.5, -903.0), Vector2(175.5, -895.5), Vector2(181.0, -890.0), Vector2(193.0, -880.0)]
const MORA := [Vector2(193.0, -880.0), Vector2(208.0, -869.5)]
const TAPIA_V := [Vector2(238.4, -992.2), Vector2(260.2, -986.1)]
const TAPIA_F := [Vector2(178.0, -997.0), Vector2(231.2, -990.1), Vector2(232.4, -994.0)]
const TAPIA_M := [Vector2(202.7, -866.8), Vector2(187.5, -877.5), Vector2(170.5, -890.5)]
const TAPIA_29 := [Vector2(184.0, -910.5), Vector2(201.2, -902.2)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_MD:
		var place = load("res://scripts/martin.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## the street lamps that part puts up
static func farolas_md(which: String) -> Array:
	match which:
		"solar":
			return [Vector2(300.9, -1024.4), Vector2(319.4, -1006.8), Vector2(334.6, -991.6), Vector2(320.9, -1051.6)]
		"cela":
			return [Vector2(322.6, -967.2), Vector2(310.0, -942.0), Vector2(297.4, -916.8)]
	return []

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Martin_" + which
	what = "the Avenida de Martín Descalzo, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc9b797, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	_mats["cemento_viejo"] = W._tmat(0xb9b2a5, "asphalt", 3.4)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["picon"] = W._tmat(0x7d4038, "tierra", 0.9)
	_mats["gravilla"] = W._tmat(0x8d8c8e, "tierra", 0.8)
	_mats["paseo"] = W._tmat(0xd9c6a6, "pavement", 1.1)
	_mats["caucho"] = W._tmat(0xb09a4a, "asphalt", 1.4)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["seto_md"] = W._tmat(0x3f5a34, "leaf", 1.1)
	_mats["olivilla"] = W._tmat(0x9aa596, "leaf", 0.9)
	_mats["cipres"] = W._tmat(0x34502f, "leaf", 1.2)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(1.12, 1.05, 0.9)), 0.05)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.72, 0.69, 0.63))
	_mats["bloque"] = _glow(_blocks(Color(0.98, 0.95, 0.9)), 0.05)
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	_mats["ladrillo_viejo"] = Tex.mat(orange, Color(0.93, 0.78, 0.7) if tints else Color(0.92, 0.9, 0.88))
	lane = [[Vector2(291.5, -1020.9), Vector2(230.6, -909.2), 3.75], [Vector2(294.2, -1024.2), Vector2(352.0, -1098.7), 3.75], [Vector2(294.2, -1024.2), Vector2(329.2, -990.7), 3.75], [Vector2(329.2, -990.7), Vector2(274.8, -881.7), 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	if parte == "parque":
		for p: Vector2 in SETAS:
			_seta(p)
	for p: Vector2 in farolas_md(parte):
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

# ---------------- the park ----------------
const L_CAMA := 0.15            # the beds and the court, over the block's paving at ALZA...
const L_PASEO := 0.134          # ...and the ring round the court
const SETAS := [Vector2(291.6, -1000.6), Vector2(311.9, -988.4), Vector2(294.6, -986.9), Vector2(311.3, -980.6), Vector2(304.4, -998.5)]
const BANCOS := [[Vector2(293.3, -991.6), Vector2(1.0, 0.2)], [Vector2(301.3, -983.6), Vector2(0.45, -0.9)], [Vector2(309.4, -994.0), Vector2(-0.75, 0.66)], [Vector2(296.0, -1001.3), Vector2(0.3, 0.95)]]
const CIPRESES_MD := [[289.9, -1003.6, 5.2], [291.7, -1006.9, 4.7], [294.0, -1011.2, 5.6], [297.3, -1012.0, 4.9], [312.9, -996.4, 4.6]]
# the bushes: [x, z, radius, the grey one]
const MATAS_P := [[290.2, -1004.9, 0.72, 1], [291.4, -1003.0, 0.6, 1], [292.9, -1004.6, 0.7, 1], [294.6, -1003.9, 0.62, 1], [292.8, -1009.2, 0.6, 1],
	[286.9, -998.9, 0.66, 1], [285.9, -996.9, 0.76, 1], [284.8, -994.9, 0.74, 1], [283.6, -992.9, 0.66, 1], [288.2, -999.3, 0.66, 1], [289.6, -996.8, 0.72, 1], [287.2, -996.3, 0.62, 1], [290.4, -994.0, 0.6, 1],
	[295.6, -1013.6, 0.75, 0], [296.4, -1009.3, 0.7, 0], [299.4, -1010.0, 0.62, 0], [298.6, -1006.2, 0.7, 0], [301.8, -1007.6, 0.66, 0], [300.8, -1003.4, 0.6, 0], [306.2, -1003.6, 0.72, 0], [306.4, -1000.0, 0.62, 0],
	[309.4, -1000.6, 0.7, 0], [310.8, -996.8, 0.6, 0], [315.2, -995.2, 0.7, 0], [314.0, -991.8, 0.62, 0], [317.4, -992.4, 0.72, 0], [316.4, -988.6, 0.6, 0], [319.8, -989.6, 0.7, 0], [317.0, -984.4, 0.66, 0], [319.0, -986.0, 0.6, 0],
	[284.4, -988.2, 0.62, 0], [296.4, -982.4, 0.6, 0], [301.6, -978.4, 0.66, 0], [308.6, -975.6, 0.62, 0], [310.8, -977.4, 0.6, 1]]

func _suelo_parque() -> void:
	_anden(PackedVector2Array(BLOQUE_MD), ALZA, "losas")
	_lay(PASEO.duplicate(), "paseo", L_PASEO)
	_lay(PICON.duplicate(), "picon", L_CAMA)
	_lay(GRAVA.duplicate(), "gravilla", L_CAMA)
	_lay(PISTA.duplicate(), "caucho", L_CAMA)
	W.street_plots.append({"id": "martin_parque", "cleared": ccw(BLOQUE_MD.duplicate())})      # (matojos.gd: no dry plants on it)

func _obra_parque() -> void:
	for r: Array in [PICON, GRAVA]:
		for i in r.size():
			_bordillo_md(r[i], r[(i + 1) % r.size()], 0xb9b0a2)
	for i in PISTA.size():
		_bordillo_md(PISTA[i], PISTA[(i + 1) % 4], 0x8d7c3c)
	for q: Array in MATAS_P:
		_mata_md(Vector2(q[0], q[1]), q[2], q[3] == 1)
	for q: Array in CIPRESES_MD:
		_cipres_md(Vector2(q[0], q[1]), q[2])
	for q: Array in BANCOS:
		_banco_md(q[0], (q[1] as Vector2).normalized())
	_barras()
	_cartel_md(Vector2(298.6, -1000.6), Vector2(-0.52, -0.85))
	# a few big stones on the red bed, the irrigation's black pipe across it
	for q: Array in [[Vector2(305.8, -997.2), 0.34], [Vector2(308.9, -994.6), 0.28], [Vector2(312.5, -987.2), 0.3], [Vector2(299.6, -1003.0), 0.26]]:
		ball(MapData.at(q[0], L_CAMA + (q[1] as float) * 0.35), q[1], 0xc3ad8b, 0.7, 7, 4)
	for l: Array in [[Vector2(290.6, -1003.4), Vector2(296.6, -1012.8)], [Vector2(300.4, -1005.0), Vector2(315.8, -990.4)]]:
		for i in 6:
			bar(MapData.at((l[0] as Vector2).lerp(l[1], i / 6.0), L_CAMA + 0.02), MapData.at((l[0] as Vector2).lerp(l[1], (i + 1) / 6.0), L_CAMA + 0.02), 0.03, 0.03, 0x2a2a2c)
	for q: Array in [[304.2, -1005.1, 0, 1.45, 0.6], [298.0, -1007.9, 0, 0.8, 2.2], [286.6, -990.6, 0, 1.3, 1.1], [298.4, -980.4, 0, 1.15, 2.9], [304.8, -977.4, 0, 1.2, 0.2], [313.0, -973.4, 1, 0.9, 1.7], [288.4, -993.4, 1, 0.75, 0.9]]:
		trees_put.append(q)

func _bordillo_md(a: Vector2, b: Vector2, hex: int) -> void:
	home()
	bar(MapData.at(a, L_CAMA + 0.01), MapData.at(b, L_CAMA + 0.01), 0.09, 0.07, hex)

func _mata_md(p: Vector2, r: float, grey: bool) -> void:
	home()
	var key := "olivilla" if grey else "seto_md"
	var o := MapData.at(p, L_CAMA)
	ball(o + Vector3(0, r * 0.62, 0), r, key, 0.85, 8, 5)
	ball(o + Vector3(r * 0.4, r * 0.5, r * 0.32), r * 0.68, key, 0.9, 7, 4)

func _cipres_md(p: Vector2, tall: float) -> void:
	home()
	var o := MapData.at(p, L_CAMA)
	drum(o - Vector3.UP * 0.1, 0.1, 0.08, 0.7, 0x5a4a3a, 6)
	ball(o + Vector3.UP * (0.35 + tall * 0.44), 0.48, "cipres", tall * 0.44 / 0.48, 8, 7)
	ball(o + Vector3.UP * (0.35 + tall * 0.74), 0.3, "cipres", tall * 0.26 / 0.3, 7, 5)
	solid(o + Vector3.UP * 1.1, Vector3(0.4, 2.2, 0.4))
	feet.append(p)

## a bench of black iron, its seat towards `to`
func _banco_md(p: Vector2, to: Vector2) -> void:
	var side := Vector2(to.y, -to.x)
	var a := p - side * 0.8
	var b := p + side * 0.8
	face(a, b)
	var y := _h(p) + L_PASEO
	for k in 4:
		box(0.0, y + 0.42, -0.2 + k * 0.11, 1.6, 0.03, 0.07, 0x26272a)
	for k in 3:
		box(0.0, y + 0.55 + k * 0.13, -0.27 - k * 0.03, 1.6, 0.06, 0.025, 0x26272a)
	for x: float in [0.06, 1.48]:
		box(x, y - 0.1, -0.24, 0.05, 1.0, 0.05, 0x1c1d1f)
		box(x, y - 0.1, 0.17, 0.05, 0.72, 0.05, 0x1c1d1f)
		box(x, y + 0.6, -0.24, 0.05, 0.04, 0.46, 0x1c1d1f)
	seat(0.8, y + 0.45, 0.0, 0.7)
	home()
	solid(Vector3(p.x, y + 0.25, p.y), Vector3(1.6, 0.6, 0.45), atan2(-(b - a).y, (b - a).x))
	feet.append(p)

## the bars to exercise: grey posts with green rails, on the yellow court
func _barras() -> void:
	var e: Vector2 = ((PISTA[2] as Vector2) - PISTA[3]).normalized()
	var mid: Vector2 = ((PISTA[0] as Vector2) + PISTA[1] + PISTA[2] + PISTA[3]) / 4.0
	var turn := atan2(-e.y, e.x)
	_xf = Transform3D(Basis(Vector3.UP, turn), MapData.at(mid, L_CAMA))
	var posts: Array = []
	for x: float in [-4.2, -2.4, -0.6, 1.2]:        # the double row, with the ladder overhead between its first two pairs
		for z: float in [-2.4, -1.1]:
			posts.append([x, z, 2.75])
	for x: float in [-3.6, -1.6, 0.4]:              # the row of bars at three heights
		posts.append([x, 1.6, [2.1, 2.4, 2.75][posts.size() % 3]])
	posts.append([2.4, 1.6, 2.75])
	for x: float in [3.4, 4.9]:                     # the parallel bars
		for z: float in [-1.9, -1.3]:
			posts.append([x, z, 1.25])
	for q: Array in posts:
		drum(Vector3(q[0], -0.4, q[1]), 0.055, 0.055, q[2] + 0.4, 0x8b9094, 8)
		drum(Vector3(q[0], q[2], q[1]), 0.065, 0.05, 0.04, 0x6d7276, 8)
	for z: float in [-2.4, -1.1]:
		bar(Vector3(-4.2, 2.6, z), Vector3(1.2, 2.6, z), 0.05, 0.05, 0x7fb03a)
	for i in 10:
		bar(Vector3(-4.05 + i * 0.36, 2.6, -2.4), Vector3(-4.05 + i * 0.36, 2.6, -1.1), 0.035, 0.035, 0x9aa0a4)
	for x: float in [-0.6, 1.2]:
		bar(Vector3(x, 2.35, -2.4), Vector3(x, 2.35, -1.1), 0.04, 0.04, 0x7fb03a)
	var hs: Array = [1.95, 2.3, 2.6]
	for i in 3:
		bar(Vector3(-3.6 + i * 2.0, hs[i], 1.6), Vector3(-1.6 + i * 2.0, hs[i], 1.6), 0.04, 0.04, 0x7fb03a)
	for z: float in [-1.9, -1.3]:
		bar(Vector3(3.2, 1.22, z), Vector3(5.1, 1.22, z), 0.05, 0.05, 0x7fb03a)
	for i in 7:                                     # the wall bars, across the end of the double row
		bar(Vector3(1.2, 0.35 + i * 0.3, -2.4), Vector3(1.2, 0.35 + i * 0.3, -1.1), 0.035, 0.035, 0x9aa0a4)
	for q: Array in posts:
		solid(_xf * Vector3(q[0], 1.0, q[1]), Vector3(0.13, 2.2, 0.13), turn)
	home()

## the green board with the exercises (drawn little men, no words)
func _cartel_md(p: Vector2, to: Vector2) -> void:
	var side := Vector2(to.y, -to.x).normalized()
	face(p - side * 0.62, p + side * 0.62)
	var y := _h(p) + L_CAMA
	for x: float in [0.06, 1.12]:
		box(x, y - 0.3, -0.05, 0.06, 2.0, 0.06, 0x8b9094)
	box(0.0, y + 0.85, 0.015, 1.24, 0.82, 0.03, 0x7fc043)
	box(0.06, y + 1.52, 0.046, 1.12, 0.1, 0.004, 0x3f7a26)
	for i in 4:
		for j in 2:
			box(0.12 + i * 0.27, y + 0.93 + j * 0.28, 0.046, 0.19, 0.2, 0.004, 0xeef4e4)
			box(0.19 + i * 0.27, y + 0.96 + j * 0.28, 0.051, 0.045, 0.14, 0.004, 0x33402c)
	home()
	solid(Vector3(p.x, y + 0.8, p.y), Vector3(1.24, 1.8, 0.12), atan2(-side.y, side.x))
	feet.append(p)

## a lamp of the park, like a mushroom, on a post that can be knocked down
func _seta(p: Vector2) -> void:
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 60
	mast.position = MapData.at(p, L_PASEO)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 3.8
	shape.radius = 0.07
	shaft.shape = shape
	shaft.position.y = 1.9
	mast.add_child(shaft)
	home()
	drum(Vector3.DOWN * 0.1, 0.1, 0.08, 0.5, 0x7d8286, 8)
	drum(Vector3.UP * 0.4, 0.05, 0.04, 3.45, 0x7d8286, 8)
	drum(Vector3.UP * 3.84, 0.34, 0.3, 0.05, 0x5d6266, 12)
	drum(Vector3.UP * 3.89, 0.3, 0.06, 0.16, 0x5d6266, 12)
	var pane := Parts.part("box", 0xfff2ca, Vector3(0, 3.81, 0), Vector3(0.34, 0.035, 0.34))
	mast.add_child(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.26})
	masts.append(mast)
	feet.append(p)

# ---------------- the open plot ----------------
func _suelo_solar() -> void:
	_anden(PackedVector2Array(ACERA_N), ALZA, "losas")

func _obra_solar() -> void:
	var b := BLOQUES_MD
	for i in 3:
		_pared(b[i], b[i + 1], 2.0, "bloque", 0xb4aea2, 0.24)
	for i in 2:
		for back: bool in [false, true]:
			_cinta(b[i], b[i + 1], 2.05, 2.62, -0.14 if back else -0.1, "blanco", back)
		_postes(b[i], b[i + 1], 2.7, 0x9aa0a4)
	# the meters' white cabinets along the avenue, on their feet of cement
	for q: Array in [[Vector2(309.6, -1035.2)], [Vector2(325.5, -1055.6)]]:
		_armario(q[0], Vector2(-0.79, -0.613))
	for q: Array in [[Vector2(322.0, -1034.0), 1.9, 0.5], [Vector2(338.4, -1019.6), 1.5, 0.4]]:
		_monton_s(q[0], q[1], q[2], "escombro")
	_prado([Vector2(304.0, -1025.2), Vector2(331.4, -1060.2), Vector2(339.4, -1045.6), Vector2(359.6, -1009.0), Vector2(337.2, -992.6)], 330, 7011, 0.15, 0.5, 0.45)
	for q: Array in [[306.6, -1025.6, 0.55], [311.2, -1031.4, 0.7], [315.0, -1036.8, 0.5], [313.4, -1019.4, 0.6], [324.6, -1008.6, 0.75], [327.0, -1005.2, 0.6]]:
		_retama(Vector2(q[0], q[1]), q[2])
	for q: Array in [[327.6, -1013.4, 1, 1.0, 0.4], [333.6, -1006.8, 0, 0.9, 2.0], [343.2, -1034.6, 0, 1.4, 1.2], [348.6, -1023.4, 0, 1.3, 2.7], [352.6, -1010.8, 0, 1.25, 0.1], [337.2, -1046.0, 1, 1.0, 3.0], [341.6, -999.6, 1, 0.95, 1.6]]:
		trees_put.append(q)

func _postes(a: Vector2, b: Vector2, tall: float, hex: int) -> void:
	home()
	var n := maxi(1, roundi(a.distance_to(b) / 2.8))
	var d := (b - a).normalized()
	for i in n + 1:
		var p := a.lerp(b, float(i) / n) - Vector2(-d.y, d.x) * 0.12
		box(p.x - 0.025, _h(p) + 1.9, p.y - 0.025, 0.05, tall - 1.9, 0.05, hex)

func _armario(p: Vector2, to: Vector2) -> void:
	var side := Vector2(to.y, -to.x)
	face(p - side * 0.32, p + side * 0.32)
	var y := _h(p)
	box(-0.04, y - 0.4, -0.3, 0.72, 0.75, 0.34, "hormigon")
	box(0.0, y + 0.35, -0.28, 0.64, 0.8, 0.28, 0xe2e1da)
	box(0.05, y + 0.42, 0.0, 0.54, 0.66, 0.008, 0xd2d1c9)
	box(-0.03, y + 1.15, -0.31, 0.7, 0.05, 0.34, 0xcfcdc4)
	home()
	solid(Vector3(p.x, y + 0.5, p.y) - Vector3(to.x, 0, to.y) * 0.13, Vector3(0.7, 1.4, 0.34), atan2(-side.y, side.x))
	feet.append(p)

## a wild bush of the plots, greyish green
func _retama(p: Vector2, r: float) -> void:
	home()
	var o := MapData.at(p)
	ball(o + Vector3(0, r * 0.6, 0), r, "seto_md", 0.9, 7, 4)
	ball(o + Vector3(-r * 0.5, r * 0.45, r * 0.4), r * 0.7, "olivilla", 0.85, 7, 4)

# ---------------- the Calle de Camilo José Cela ----------------
func _suelo_cela() -> void:
	_anden(PackedVector2Array(ACERA_C), ALZA, "losas")

func _obra_cela() -> void:
	# south of the park: the concrete panels of the first yard, the white store, the cream house
	var t := TAPIA_P
	var ln: float = (t[0] as Vector2).distance_to(t[1])
	_pared(t[0], pt(t, 17.0), 2.7, "crema", 0xc9c0a6, 0.24)
	_pared(pt(t, 17.0), pt(t, 26.0), 3.3, "blanco", 0xd8d5cc, 0.24)
	_paneles_md(pt(t, 26.0), pt(t, ln), 2.6)
	# along the street, south to north
	var m := CELA_M
	var c := CELA_N
	ln = (c[0] as Vector2).distance_to(c[1])
	_pared(CELA_S[0], CELA_S[1], 2.4, "blanco", 0xd8d5cc, 0.2)
	_pared(m[0], pt(m, 5.0), 2.4, "blanco", 0xd8d5cc, 0.2)
	_portalon(pt(m, 5.0), pt(m, 8.6), 2.4, 0x4a4d52, 0x33353a, 0.0, 0.05)
	_pared(pt(m, 8.6), m[1], 2.4, "blanco", 0xd8d5cc, 0.2)
	_pared(c[0], pt(c, 6.0), 2.3, "crema", 0xc9c0a6, 0.2)
	_portalon(pt(c, 6.0), pt(c, 9.2), 2.5, 0x9a9fa3, 0x7b8084, 0.0, 0.05)
	_pared(pt(c, 9.2), pt(c, 18.0), 2.3, "bloque", 0xb4aea2, 0.2)
	_pared(pt(c, 18.0), c[1], 2.7, "crema", 0xc9c0a6, 0.2)
	# on the field: old brick, then white
	_ladrillo(SUR[0], SUR[1], 2.3, 4.0, false, 40.0)
	_pared(SUR[1], SUR[2], 2.0, "blanco", 0xd8d5cc, 0.2)
	_prado([Vector2(302.0, -920.0), Vector2(330.6, -932.0), Vector2(328.6, -975.0)], 190, 7021, 0.2, 0.6, 0.6)
	_matas([[SUR[0] + Vector2(0.4, 0.5), SUR[1] + Vector2(-0.2, 0.45), 0.9], [SUR[1] + Vector2(0.4, 0.45), SUR[2] + Vector2(-0.6, 0.6), 1.2]], 7022)

func _paneles_md(a: Vector2, b: Vector2, tall: float) -> void:
	_pared(a, b, tall, "hormigon", 0xb4b0a7, 0.16)
	for k: float in [0.25, 0.5, 0.75]:
		_cinta(a, b, tall * k - 0.012, tall * k + 0.012, 0.011, 0x8c8880)
	var ln := face(a, b)
	var n := maxi(1, roundi(ln / 3.2))
	for i in n + 1:
		var x := clampf(ln * i / n, 0.1, ln - 0.1)
		box(x - 0.09, _h(a.lerp(b, x / ln)) - 0.3, 0.0, 0.18, tall + 0.34, 0.05, 0x8a96a4)
	home()

# ---------------- the lanes to the west ----------------
func _suelo_caminos() -> void:
	_camino(VILLA, 1.8, "arcen", 0.02)
	_camino(MORA, 2.3, "cemento_viejo", 0.03)

## a lane of `half` metres each side of the line `l`, joined at its bends
func _camino(l: Array, half: float, key: String, lift: float) -> void:
	var left: Array = []
	var right: Array = []
	for i in l.size():
		var p: Vector2 = l[i]
		var d0: Vector2 = (p - l[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var d1: Vector2 = ((l[i + 1] as Vector2) - p).normalized() if i < l.size() - 1 else Vector2.ZERO
		var d := (d0 + d1).normalized()
		var n := Vector2(-d.y, d.x) * half / (maxf(0.5, d.dot(d1 if d1 != Vector2.ZERO else d0)))
		left.append(p + n)
		right.append(p - n)
	for i in l.size() - 1:
		_lay([left[i], left[i + 1], right[i + 1], right[i]], key, lift)
	# (the field is drawn lower than the ground you walk on: the lane's edges come down to it)
	right.reverse()
	_talud(ccw(left + right), lift)

func _obra_caminos() -> void:
	# the lane of the Villacañas: blocks on its north, a pier of render at the avenue
	_pared(TAPIA_V[0], TAPIA_V[1], 2.3, "bloque", 0xb4aea2, 0.24)
	home()
	var p: Vector2 = TAPIA_V[1]
	box(p.x - 0.5, _h(p) - 0.3, p.y - 0.32, 0.55, 2.8, 0.34, "revoco")
	for i in 2:
		_pared(TAPIA_F[i], TAPIA_F[i + 1], 1.9, "revoco", 0xb0a898, 0.24)
	# the lane of the Mora: blocks on its south; the concrete wall behind the last houses
	for i in 2:
		_pared(TAPIA_M[i], TAPIA_M[i + 1], 2.2, "bloque", 0xb4aea2, 0.24)
	_paneles_md(TAPIA_29[0], TAPIA_29[1], 3.0)
	# rubble at the mouth, the two old poles and their cables
	for q: Array in [[Vector2(258.4, -985.1), 0.8, 0.3], [Vector2(252.6, -987.3), 1.1, 0.35], [Vector2(203.8, -883.4), 1.6, 0.4]]:
		_monton_s(q[0], q[1], q[2], "escombro")
	var a := Vector2(258.9, -979.0)
	var b := Vector2(262.2, -986.4)
	_pole(a)
	_pole(b)
	home()
	for s: float in [-0.3, 0.3]:
		_cable_md(MapData.at(a + Vector2(s, 0), 7.2), MapData.at(b + Vector2(s, 0), 7.2), 0.25)
	_cable_md(MapData.at(b, 7.0), MapData.at(Vector2(268.6, -1000.6), 5.2), 0.3)
	_prado([Vector2(211.0, -873.0), Vector2(219.6, -893.4), Vector2(213.0, -895.6), Vector2(202.6, -901.2), Vector2(182.0, -908.0), Vector2(178.6, -899.0), Vector2(196.0, -881.4)], 330, 7031, 0.25, 0.75, 0.25)
	_prado([Vector2(240.0, -969.0), Vector2(254.6, -979.0), Vector2(243.6, -982.6)], 60, 7032, 0.2, 0.6, 0.6)
	_matas([[TAPIA_V[0] + Vector2(0.4, 0.5), TAPIA_V[1] + Vector2(-0.9, 0.5), 0.8], [TAPIA_M[1] + Vector2(-0.3, -0.5), TAPIA_M[0] + Vector2(-0.5, -0.4), 0.9]], 7033)
	for q: Array in [[251.8, -991.6, 2, 1.2, 0.3], [246.4, -977.4, 1, 0.9, 1.4]]:
		trees_put.append(q)

func _cable_md(a: Vector3, b: Vector3, sag: float) -> void:
	var prev := a
	for k in range(1, 6):
		var t := k / 5.0
		var next := a.lerp(b, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		bar(prev, next, 0.03, 0.03, 0x232326)
		prev = next
