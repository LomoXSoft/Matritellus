extends "res://scripts/ortega.gd"
## The Calle de Dulcinea del Toboso, between its houses (fourth tour with Street View, second place; the user, 28 Dec
## 2026: «Sigue con Dulcinea del Toboso mientras esperas el turno»). Its houses had their fronts and between them there
## was nothing. From Street View (the street: November 2024; its north end: March 2021 and 2013) and today's aerial:
##   sur     the open field by the Calle de Consuegra, the brick enclosure with its grey gate, the old brick wall across
##   medio   the old brick wall between two houses, the plot, the corral's front with its dark gate beside the windmill's
##   norte   the wall of concrete panels with its tall sheet gate, the open field, the brick wall with the gate in its frame
##   cruce   the fork: the islet of earth, the brick yard to the west, the cream wall and its hut to the east, the wire
##   nave    the low brick store with its blue door out in the field (the map's own outline 476)
## The dul_* and co_* houses are casas_calles.gd's; the windmill is molino.gd's: nothing here moves them.

const PARTES_DU := ["sur", "medio", "norte", "cruce", "nave"]
const A_DU := Vector2(-314.0, -625.1)            # the street's middle: from the Calle de Consuegra...
const B_DU := Vector2(-280.8, -801.9)            # ...to the fork
# where the new walls meet the houses' own corners
const T1B := Vector2(-312.76, -654.85)           # dul_1b, north
const T1A_S := Vector2(-309.3, -670.97)          # dul_1a, south...
const T1A_N := Vector2(-307.89, -681.47)         # ...and north
const T3B := Vector2(-304.51, -699.94)           # dul_3b, south
const T122 := Vector2(-296.79, -742.21)          # dul_r122, north
const T4 := Vector2(-303.19, -663.45)            # dul_4, south, on the street...
const T4_E := Vector2(-291.62, -660.86)          # ...and behind
const MOL := Vector2(-295.01, -703.23)           # the windmill's corral, its south-west corner
const T16 := Vector2(-283.06, -763.84)           # dul_16, north
const T18 := Vector2(-279.14, -783.97)           # dul_18, south
const CERCADO_DU := [Vector2(-305.8, -643.9), Vector2(-283.5, -639.6), Vector2(-280.93, -658.44)]     # the brick enclosure: street corner, field corner, back
const CORRAL := [Vector2(-296.4, -690.6), Vector2(-287.24, -690.45)]                             # the corral's concrete side, to the map's own building
const PANEL := [Vector2(-294.4, -754.9), Vector2(-319.5, -758.6), Vector2(-317.9, -744.9)]       # the concrete wall: the gate's corner, the back
# the brick yard west of the fork, west to east: from the map's own building to its corner
const OBRADOR := [Vector2(-307.4, -838.6), Vector2(-302.6, -834.2), Vector2(-299.4, -832.6), Vector2(-288.9, -826.9), Vector2(-285.3, -824.5), Vector2(-283.6, -823.8)]
const OBRADOR_N := [Vector2(-284.18, -841.14), Vector2(-283.42, -850.35), Vector2(-281.8, -868.0)]
const CREMA := [Vector2(-273.9, -821.2), Vector2(-265.0, -819.4), Vector2(-271.0, -846.0)]       # the cream wall: its corner, the hut, along the lane
const CHOZA := [Vector2(-265.0, -819.4), Vector2(-260.0, -818.3), Vector2(-259.1, -828.0), Vector2(-264.2, -829.0)]
const ISLOTE := [Vector2(-284.7, -804.6), Vector2(-283.4, -812.0), Vector2(-285.4, -814.6), Vector2(-293.4, -817.2), Vector2(-292.0, -811.6)]
const ALAMBRE := [Vector2(-245.9, -813.7), Vector2(-231.2, -813.8)]
# the low store: its long piece and its short one, and the map's own faces, left out
const AZUL_T := [Vector2(-338.2, -758.96), Vector2(-334.45, -779.29), Vector2(-342.69, -779.86), Vector2(-346.67, -759.74)]
const AZUL_T2 := [Vector2(-336.47, -779.42), Vector2(-335.22, -785.6), Vector2(-341.51, -785.82), Vector2(-342.69, -779.86)]
const CARAS_DU := [
	[-336.47, -779.42, -342.69, -779.86], [-342.69, -779.86, -341.51, -785.82], [-341.51, -785.82, -335.22, -785.6], [-335.22, -785.6, -336.47, -779.42],
	[-334.45, -779.29, -338.2, -758.96], [-338.2, -758.96, -346.67, -759.74], [-346.67, -759.74, -342.69, -779.86],
]
const TECHOS_DU := [Vector2(-336.47, -779.42), Vector2(-334.45, -779.29)]
# the pavements along the open plots: [from, to, side (1 west, -1 east)]
const ACERAS_DU := [[-12.0, 19.8, -1], [46.7, 67.2, -1], [131.4, 175.6, 1]]
const BORDE := 3.72
const FONDO_AC := 5.25

static func quita_du(ends: Vector4) -> bool:
	if ends.x > -334.0 or ends.x < -347.0 or ends.y > -758.0 or ends.y < -787.0 or MapData.town != "":
		return false
	for q: Array in CARAS_DU:
		if absf(q[0] - ends.x) < 0.02 and absf(q[1] - ends.y) < 0.02 and absf(q[2] - ends.z) < 0.02 and absf(q[3] - ends.w) < 0.02:
			return true
	return false
static func quita_techo_du(r: Array) -> bool:
	var p := Vector2(r[2], r[3])
	return MapData.town == "" and p.x < -334.0 and p.x > -337.0 and TECHOS_DU.any(func(q: Vector2) -> bool: return q.distance_to(p) < 0.03)

## `s` metres north along the street from the Calle de Consuegra's field, `w` out from its middle (+ west, - east)
static func du(s: float, w := 0.0) -> Vector2:
	var u := (B_DU - A_DU).normalized()
	return A_DU + u * s + Vector2(u.y, -u.x) * w
## the point of the line a-b that lies `s` metres along the street
static func corte(a: Vector2, b: Vector2, s: float) -> Vector2:
	var u := (B_DU - A_DU).normalized()
	var s0 := (a - A_DU).dot(u)
	var s1 := (b - A_DU).dot(u)
	return a.lerp(b, (s - s0) / (s1 - s0))

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_DU:
		var place = load("res://scripts/dulcinea.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Dulcinea_" + which
	what = "the Calle de Dulcinea del Toboso, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc9b797, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	_mats["isla"] = W._tmat(0xb98a5e, "tierra", 1.8)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(1.16, 1.09, 0.88)), 0.05)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["hormigon_bajo"] = Tex.mat("painted_plaster_wall", Color(0.62, 0.6, 0.55))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.72, 0.69, 0.63))
	_mats["revoco_claro"] = Tex.mat("painted_plaster_wall", Color(0.86, 0.79, 0.66))
	_mats["bloque"] = _glow(_blocks(Color(1.06, 1.02, 0.95)), 0.08)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["red"] = _alambre()
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	_mats["ladrillo_viejo"] = Tex.mat(orange, Color(0.93, 0.78, 0.7) if tints else Color(0.92, 0.9, 0.88))
	lane = [[du(-20.0), du(186.0), 3.75]]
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

# ---------------- pieces ----------------
func _acera_du(i: int) -> void:
	var q: Array = ACERAS_DU[i]
	var k: float = q[2]
	_anden(PackedVector2Array([du(q[0], BORDE * k), du(q[1], BORDE * k), du(q[1], FONDO_AC * k), du(q[0], FONDO_AC * k)]), ALZA, "losas")

## a wall of old bare brick: patches of cement, the darker courses at its foot, `beams`: the concrete lintels let into it
func _tapia_vieja(a: Vector2, b: Vector2, tall: float, seed_n: int, beams := false) -> void:
	_pared(a, b, tall, "ladrillo_viejo", 0x9c5f45, 0.26)
	var ln := a.distance_to(b)
	_desconchones(a, b, 0.35, tall - 0.7, "revoco", maxi(1, roundi(ln / 5.5)), seed_n)
	if not beams:
		return
	var x := 1.3
	while x + 1.9 < ln - 0.6:
		_cinta(pt([a, b], x), pt([a, b], x + 1.8), tall - 0.42, tall - 0.27, 0.022, "hormigon")
		x += 4.1

## the wall's brick steps up to a higher neighbour, over its end `b`
func _escalones(a: Vector2, b: Vector2, tall: float, up: float) -> void:
	var ln := face(a, b)
	var g := _h(b)
	for k in 4:
		box(ln - 0.22 * (4 - k), g + tall - 0.05, -0.25, 0.22, 0.12 + up * (k + 1) / 4.0, 0.24, "ladrillo_viejo")
	home()

## a gate of corrugated sheet in its iron frame, open work over it: `frame_h` the whole of it, `h` the sheet's
func _chapa_ondulada(a: Vector2, b: Vector2, h: float, frame_h: float, hex: int, iron: int, wicket := true) -> void:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b)
	for x: float in [0.0, ln - 0.1]:
		box(x, y.x - 0.3, -0.12, 0.1, y.y - y.x + frame_h + 0.3, 0.14, iron)
	box(0.1, y.y + frame_h - 0.1, -0.12, ln - 0.2, 0.1, 0.14, iron)
	box(0.1, y.x + 0.03, -0.08, ln - 0.2, y.y - y.x + h - 0.03, 0.05, hex)
	var n := roundi((ln - 0.2) / 0.15)
	for i in n:                                   # (the sheet's waves)
		box(0.1 + (ln - 0.2) * (i + 0.25) / n, y.x + 0.05, -0.03, (ln - 0.2) / n * 0.5, y.y - y.x + h - 0.07, 0.022, hex + 0x0a0a0a)
	box(ln / 2.0 - 0.025, y.x + 0.05, -0.02, 0.05, y.y - y.x + h, 0.035, iron)
	if frame_h - h > 0.2:
		for i in roundi((ln - 0.2) / 0.17):
			box(0.18 + i * 0.17, y.y + h, -0.06, 0.022, frame_h - h - 0.1, 0.022, iron)
	if wicket and ln > 2.2:
		var x0 := ln / 2.0 + 0.3
		for r: Rect2 in [Rect2(x0, 0.12, 0.035, 1.9), Rect2(x0 + 0.85, 0.12, 0.035, 1.9), Rect2(x0, 2.02, 0.885, 0.035)]:
			box(r.position.x, y.y + r.position.y, -0.02, r.size.x, r.size.y, 0.03, iron)
	solid(_xf * Vector3(ln / 2.0, (y.x + y.y + frame_h) / 2.0, -0.05), Vector3(ln, y.y - y.x + frame_h + 0.5, 0.16), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## a run of cable that hangs between two points
func _cable(a: Vector3, b: Vector3, sag: float) -> void:
	var prev := a
	for k in range(1, 7):
		var t := k / 6.0
		var next := a.lerp(b, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t)
		bar(prev, next, 0.03, 0.03, 0x232326)
		prev = next

# ---------------- the south ----------------
func _suelo_sur() -> void:
	_acera_du(0)
	# the pavement of the Calle de Consuegra along the field
	_anden(PackedVector2Array([Vector2(-299.1, -611.5), Vector2(-285.36, -614.2), Vector2(-274.5, -614.92), Vector2(-251.5, -614.02), Vector2(-243.6, -613.05), Vector2(-243.6, -614.55), Vector2(-251.4, -615.52), Vector2(-274.5, -616.42), Vector2(-285.55, -615.7), Vector2(-299.4, -613.0)]), ALZA, "losas")
	# the two ruts across the field, to the enclosure's back
	for d: float in [0.0, 1.7]:
		var l: Array = [Vector2(-276.6 + d, -616.8), Vector2(-277.6 + d, -626.0), Vector2(-279.6 + d, -636.0), Vector2(-279.4 + d, -648.0)]
		for i in 3:
			_lay([l[i], l[i + 1], l[i + 1] + Vector2(0.55, 0), l[i] + Vector2(0.55, 0)], "arcen", 0.012)

func _obra_sur() -> void:
	# across the street: old brick from the long yard wall to the tall house
	_tapia_vieja(T1B, T1A_S, 2.45, 6001, true)
	_escalones(T1B, T1A_S, 2.45, 0.75)
	_tapia_vieja(Vector2(-333.0, -671.2), Vector2(-326.5, -657.35), 2.1, 6002)      # its back, on the lane
	_pared(Vector2(-320.7, -673.1), Vector2(-333.0, -671.2), 2.1, "ladrillo_viejo", 0x9c5f45, 0.26)
	# the enclosure. Seen from the street its north end is on the left
	var c: Vector2 = CERCADO_DU[0]
	var g0 := corte(c, T4, 22.8)
	var g1 := corte(c, T4, 20.35)
	var m := corte(c, T4, 29.2)
	_chapa_ondulada(g0, g1, 2.75, 2.85, 0x8d959b, 0x737b81, false)
	_ladrillo(m, g0, 2.95, 20.0, false, 40.0)
	_pared(g1, c, 2.95, "ladrillo_tapia", 0xa5634a, 0.14)
	_ladrillo(c, CERCADO_DU[1], 2.95, 4.4, false, 4.2)
	_ladrillo(CERCADO_DU[1], CERCADO_DU[2], 2.7, 4.6, false, 2.0)
	# the shed of cement along the street, up to the grey store
	var e: Vector2 = (T4_E - T4).normalized() * 11.0
	_bloque([m, T4 + Vector2(-0.01, 0.03), T4 + e + Vector2(0, 0.03), m + e], 2.95, "revoco", "fibro")
	var run := face(T4 + Vector2(-0.01, 0.03), m)
	var y := _span(T4, m)
	box(-0.02, y.y + 2.95, 0.0, run + 0.04, 0.1, 0.12, 0xd6d2c8)
	for q: Array in [[0.5, 3.4, 1.7], [4.6, 2.5, 1.9], [7.6, 2.3, 1.5]]:      # the paler squares where the render was patched
		box(q[0], y.y + 0.55, 0.0, q[1], q[2], 0.012, "revoco_claro")
	home()
	# the field: weeds, the broken trough, what is left of a wall, a heap of stones
	_ruina()
	_prado([du(-9.0, -5.8), du(18.6, -5.8), Vector2(-284.0, -637.6), Vector2(-262.0, -636.0), Vector2(-250.0, -618.0), Vector2(-275.0, -618.0), Vector2(-298.0, -615.0)], 420, 6011, 0.2, 0.7, 0.45)
	_matas([[c + Vector2(0.8, 0.5), CERCADO_DU[1] + Vector2(-0.3, 0.35), 1.2]], 6012)
	for q: Array in [[-289.4, -649.6, 0, 0.95, 0.8], [-256.0, -631.0, 1, 0.7, 2.0]]:
		trees_put.append(q)

func _ruina() -> void:
	var p := Vector2(-300.0, -634.4)
	_xf = Transform3D(Basis(Vector3.UP, 0.25), MapData.at(p, 0.0))
	for q: Array in [[-1.6, -0.55, 3.2, 0.16, 0.62], [-1.6, 0.4, 2.3, 0.16, 0.55], [-1.6, -0.39, 0.16, 0.79, 0.62], [1.44, -0.39, 0.16, 0.5, 0.4]]:
		box(q[0], -0.25, q[1], q[2], q[4] + 0.25, q[3], "hormigon")
	box(-1.44, -0.2, -0.39, 2.88, 0.3, 0.79, "hormigon_bajo")
	for q: Array in [[0.9, 0.75, 0.5, 0.45], [1.35, 0.6, 0.4, 0.75], [1.7, 0.85, 0.45, 0.3]]:
		box(q[0], -0.2, q[1] - 0.2, 0.34, q[3] + 0.2, 0.34, "ladrillo_viejo")
	home()
	solid(MapData.at(p, 0.25), Vector3(3.3, 0.8, 1.2), 0.25)
	for q: Array in [[Vector2(-297.4, -633.6), Vector2(-292.6, -631.0)], [Vector2(-296.8, -631.2), Vector2(-291.4, -629.2)]]:
		bar(MapData.at(q[0], 0.1), MapData.at(q[1], 0.12), 0.32, 0.28, "hormigon")
	for q: Array in [[-302.2, -640.2, 1.1, 0.5], [-300.9, -640.9, 0.8, 0.38], [-303.3, -640.8, 0.7, 0.3]]:
		_monton_s(Vector2(q[0], q[1]), q[2], q[3], "escombro")

# ---------------- the middle ----------------
func _suelo_medio() -> void:
	_acera_du(1)

func _obra_medio() -> void:
	_tapia_vieja(T1A_N, T3B, 2.5, 6101)
	_escalones(T3B, T1A_N, 2.5, 0.0)
	# the garden behind it: a chimney of cement, the trees
	home()
	var p := Vector2(-309.2, -694.6)
	box(p.x - 0.15, _h(p) - 0.3, p.y - 0.15, 0.3, 3.7, 0.3, "hormigon")
	for q: Array in [[-313.6, -687.4, 0, 1.0, 0.4], [-317.5, -693.8, 0, 1.15, 1.9], [-311.6, -696.4, 1, 0.85, 3.1]]:
		trees_put.append(q)
	# the corral's front by the windmill's: brick, the dark gate, a little window
	var c: Vector2 = CORRAL[0]
	var g0 := corte(c, MOL, 71.6)
	var g1 := corte(c, MOL, 68.8)
	var top := 3.3
	_pared(MOL, g0, top, "ladrillo_viejo", 0xb9b2a5, 0.26)
	_pared(g1, c, top, "ladrillo_viejo", 0xb9b2a5, 0.26)
	_desconchones(MOL, g0, 0.5, 2.0, "revoco_claro", 2, 6102)
	_portalon(g0, g1, 2.6, 0x33353b, 0x2a2c31, 0.0, 0.12)
	face(g0, g1)
	var y := _span(g0, g1).y
	var ln := g0.distance_to(g1)
	box(-0.01, y + 2.62, -0.26, ln + 0.02, top - 2.6, 0.26, "ladrillo_viejo")
	box(-0.25, y + 2.6, 0.0, ln + 0.5, 0.2, 0.03, "hormigon")
	box(-0.01, y + top + 0.02, -0.295, ln + 0.02, 0.06, 0.33, 0xb9b2a5)
	face(MOL, g0)
	y = _span(MOL, g0).y
	ln = MOL.distance_to(g0)
	box(ln - 3.9, y + 1.15, 0.0, 0.85, 1.05, 0.03, "revoco_claro")
	box(ln - 3.75, y + 1.28, 0.012, 0.55, 0.8, 0.04, 0x3a4048)
	for x: float in [0.12, 0.28, 0.44]:
		box(ln - 3.75 + x, y + 1.28, 0.055, 0.022, 0.8, 0.02, 0x22252a)
	home()
	# its long side of cement, on the plot
	_pared(c, CORRAL[1], 3.1, "hormigon", 0xb9b2a5, 0.22)
	for k: float in [0.33, 0.68]:
		var a := c.lerp(CORRAL[1], k)
		_cinta(a, a + (CORRAL[1] - c).normalized() * 0.05, 0.0, 3.0, 0.012, "hormigon_bajo")
	_cinta(c, CORRAL[1], -0.4, 0.35, 0.012, "hormigon_bajo")
	_prado([du(48.0, -5.8), du(66.6, -5.8), Vector2(-284.0, -686.8), Vector2(-266.0, -680.0), Vector2(-262.0, -664.0), Vector2(-279.0, -666.0)], 260, 6111, 0.15, 0.5, 0.75)
	_matas([[c + Vector2(0.4, 0.3), CORRAL[1] + Vector2(-0.3, 0.3), 0.9]], 6112)
	trees_put.append([-283.2, -684.6, 0, 1.1, 1.3])

# ---------------- the north ----------------
func _suelo_norte() -> void:
	_acera_du(2)

func _obra_norte() -> void:
	# the wall of concrete panels and its tall gate of sheet
	var c: Vector2 = PANEL[0]
	var g0 := corte(T122, c, 126.9)
	var g1 := corte(T122, c, 130.75)
	_paneles(T122, g0, 3.2)
	_chapa_ondulada(g0, g1, 3.05, 3.45, 0x9da6ab, 0x7a4a34)
	_pared(g1, c, 3.5, "hormigon", 0xb4b0a7, 0.3)
	_paneles(c, PANEL[1], 3.2)
	_paneles(PANEL[1], PANEL[2], 3.2)
	# across: brick on a foot of cement, the dark gate in its frame, up to the long store
	var h0 := corte(T16, T18, 162.4)
	var h1 := corte(T16, T18, 159.75)
	_chapa_ondulada(h0, h1, 2.4, 3.1, 0x565b61, 0x3a2e2a)
	_pared(h1, T16, 2.5, "ladrillo_tapia", 0xa5634a, 0.14)
	_cinta(h1, T16, -0.45, 0.5, 0.02, "hormigon_bajo")
	_desconchones(h1, T16, 0.7, 1.7, "revoco", 2, 6201)
	_prado([du(133.0, 5.9), du(174.0, 5.9), Vector2(-296.0, -797.0), Vector2(-311.0, -780.0), Vector2(-321.0, -762.0)], 420, 6211, 0.2, 0.62, 0.5)
	_prado([Vector2(-330.0, -764.0), Vector2(-312.0, -786.0), Vector2(-296.0, -803.0), Vector2(-298.0, -816.0), Vector2(-322.0, -838.0), Vector2(-344.0, -806.0), Vector2(-334.0, -790.0)], 420, 6212, 0.2, 0.62, 0.4)
	_matas([[du(132.0, 5.6), du(175.0, 5.6), 1.1], [c + Vector2(-0.5, -0.35), PANEL[1] + Vector2(0.4, -0.35), 1.0]], 6213)

## concrete panels between their posts, two rows of them
func _paneles(a: Vector2, b: Vector2, tall: float) -> void:
	_pared(a, b, tall, "hormigon", 0xb4b0a7, 0.16)
	_cinta(a, b, tall * 0.5 - 0.012, tall * 0.5 + 0.012, 0.011, 0x8c8880)
	var ln := face(a, b)
	var n := maxi(1, roundi(ln / 4.0))
	for i in range(1, n):
		var x := ln * i / n
		box(x - 0.09, _h(a.lerp(b, x / ln)) - 0.3, 0.0, 0.18, tall + 0.3, 0.05, 0xa9a59c)
	home()

# ---------------- the fork ----------------
func _suelo_cruce() -> void:
	_anden(PackedVector2Array(ISLOTE), ALZA + 0.03, "isla")

func _obra_cruce() -> void:
	for q: Array in [[-287.0, -808.4, 1.5, 0.3], [-289.4, -813.6, 1.2, 0.26]]:
		_monton_s(Vector2(q[0], q[1]), q[2], q[3], "isla")
	# the yard to the west: old brick, the brown door, the grey gate between its pillars
	var l := OBRADOR
	_tapia_vieja(l[0], l[1], 2.3, 6301)
	_portalon(l[1], l[2], 2.7, 0x6b4030, 0x523024, 0.0, 0.05)
	face(l[1], l[2])
	var y := _span(l[1], l[2])
	for x: float in [-0.2, (l[1] as Vector2).distance_to(l[2]) - 0.2]:
		box(x, y.x - 0.4, -0.3, 0.4, y.y - y.x + 3.45, 0.42, "ladrillo_viejo")
	box(-0.2, y.y + 2.72, -0.29, (l[1] as Vector2).distance_to(l[2]) + 0.4, 0.3, 0.4, "ladrillo_viejo")
	home()
	_tapia_vieja(l[2], l[3], 2.55, 6302)
	_chapa_ondulada(l[3], l[4], 2.8, 2.9, 0x9fa7a9, 0x7b8486)
	for p: Vector2 in [l[3], l[4]]:
		home()
		box(p.x - 0.28, _h(p) - 0.4, p.y - 0.28, 0.56, 3.6, 0.56, "ladrillo_viejo")
		box(p.x - 0.32, _h(p) + 3.2, p.y - 0.32, 0.64, 0.08, 0.64, 0xa8a094)
		solid(MapData.at(p, 1.6), Vector3(0.56, 3.6, 0.56))
	_tapia_vieja(l[4], l[5], 2.55, 6303)
	_tapia_vieja(l[5], OBRADOR_N[0], 2.55, 6304)
	_tapia_vieja(OBRADOR_N[1], OBRADOR_N[2], 2.4, 6305)
	# the meters' little doors by the corner
	face(l[5], OBRADOR_N[0])
	y = _span(l[5], (l[5] as Vector2).lerp(OBRADOR_N[0], 0.1))
	box(0.7, y.y + 1.0, 0.0, 0.75, 0.55, 0.05, 0xb9bcb8)
	box(1.3, y.y + 1.85, 0.0, 0.8, 0.45, 0.03, 0xd8d6cd)
	home()
	# the cream wall to the east, its lime gone at the foot, the barred window; the hut of blocks
	for q: Array in [[CREMA[0], CREMA[1]], [CREMA[2], CREMA[0]]]:
		_pared(q[0], q[1], 2.6, "crema", 0xc9c0a6, 0.24)
		_cinta(q[0], q[1], -0.4, 0.42, 0.012, "blanco")
		_desconchones(q[0], q[1], 0.15, 0.7, "revoco_claro", 4, 6310 + int((q[0] as Vector2).x))
	face(CREMA[0], CREMA[1])
	y = _span(CREMA[0], CREMA[1])
	box(2.3, y.y + 0.95, 0.0, 1.5, 1.2, 0.03, 0xf0eee6)
	box(2.4, y.y + 1.05, 0.012, 1.3, 1.0, 0.03, 0x5b7c9a)
	for k in 9:
		box(2.42 + k * 0.155, y.y + 0.98, 0.06, 0.022, 1.14, 0.022, 0xe4e6e4)
	for h: float in [1.0, 1.5, 2.06]:
		box(2.36, y.y + h, 0.055, 1.38, 0.03, 0.022, 0xe4e6e4)
	home()
	_choza()
	# the wire before the scrap yard, with its bushes and its stacks of old beams
	_alambrada(ALAMBRE[0], ALAMBRE[1], 0.05, 1.9, false, 2.9, 0.0)
	_macizo(ALAMBRE[0], ALAMBRE[1], 1.9, 0.1)
	runs.append(ALAMBRE)
	for q: Array in [[Vector2(-240.4, -818.4), 0.3], [Vector2(-236.2, -819.6), -0.2]]:
		_maderos(q[0], q[1])
	for q: Array in [[-243.2, -816.6, 1, 1.15, 0.7], [-247.0, -823.0, 0, 1.35, 2.4], [-234.0, -816.2, 1, 0.95, 1.2], [-268.6, -826.2, 0, 1.0, 3.3], [-289.6, -833.6, 0, 0.9, 0.3]]:
		trees_put.append(q)
	_prado([Vector2(-283.0, -822.6), Vector2(-280.4, -822.4), Vector2(-280.0, -846.0), Vector2(-282.6, -846.0)], 80, 6321, 0.2, 0.55, 0.9)
	_prado([Vector2(-245.0, -812.9), Vector2(-232.0, -812.9), Vector2(-232.0, -824.0), Vector2(-246.0, -826.0)], 110, 6322, 0.2, 0.6, 0.85)
	_matas([[l[2] + Vector2(0.2, 0.32), l[3] + Vector2(-0.3, 0.32), 1.0], [CREMA[0] + Vector2(0.4, 0.4), CREMA[1] + Vector2(-0.3, 0.4), 1.2]], 6323)
	# the wooden poles and their cables
	var a := Vector2(-291.6, -826.6)
	var b := Vector2(-274.5, -819.9)
	for p: Vector2 in [a, b]:
		_pole(p)
	home()
	for s: float in [-0.36, 0.36]:
		var o := Vector2(0.36, -0.93) * s
		_cable(MapData.at(a + o, 7.2), MapData.at(b + o, 7.2), 0.5)
	_cable(MapData.at(b, 7.0), MapData.at(Vector2(-273.0, -811.4), 3.9), 0.2)

func _choza() -> void:
	var ring := CHOZA.duplicate()
	var top := _bloque(ring, 2.45, "revoco", "fibro")
	home()
	face(ring[0], ring[1])
	var y := _span(ring[0], ring[1]).y
	_puerta(0.35, y, 0.85, 2.0, 0xe9e8e0, 0xc9c0a6, 0.003)
	box(3.2, y + 0.9, 0.0, 0.8, 1.05, 0.03, 0xe9e8e0)
	box(3.28, y + 0.98, 0.012, 0.64, 0.89, 0.03, 0x39434d)
	for k in 5:
		box(3.3 + k * 0.145, y + 0.94, 0.05, 0.02, 0.97, 0.02, 0xd9dbd8)
	for k in 5:                                   # (its courses of blocks)
		box(0.0, y + 0.3 + k * 0.4, 0.0, 0.3, 0.012, 0.011, 0x8c867a)
		box(1.35, y + 0.3 + k * 0.4, 0.0, 1.75, 0.012, 0.011, 0x8c867a)
	box(-0.05, top - 0.02, 0.0, (ring[0] as Vector2).distance_to(ring[1]) + 0.1, 0.12, 0.14, 0x9b8f80)
	home()

func _maderos(p: Vector2, turn: float) -> void:
	_xf = Transform3D(Basis(Vector3.UP, turn), MapData.at(p, 0.0))
	for k in 4:
		for i in 6 - k:
			box(-1.9 + 0.12 * ((k + i) % 3), 0.02 + k * 0.2, -0.75 + i * 0.27 + k * 0.12, 3.8, 0.18, 0.2, [0x7f6a50, 0x6d5a45, 0x8f7a5e][(k * 2 + i) % 3])
	home()
	solid(MapData.at(p, 0.4), Vector3(3.9, 0.9, 1.7), turn)
	feet.append(p)

# ---------------- the low store ----------------
func _suelo_nave() -> void:
	pass

func _obra_nave() -> void:
	var top := _bloque(AZUL_T.duplicate(), 2.75, "ladrillo_tapia", "fibro")
	_bloque(AZUL_T2.duplicate(), 2.45, "revoco", "fibro")
	var a: Vector2 = AZUL_T[0]
	var b: Vector2 = AZUL_T[1]
	var ln := face(a, b)
	var y := _span(a, b).y
	box(-0.05, top - 0.05, 0.0, ln + 0.1, 0.14, 0.16, 0x9b8f80)
	var x := 15.3
	box(x - 0.12, y - 0.4, 0.0, 3.84, 2.95, 0.035, "hormigon")
	box(x, y - 0.35, 0.012, 3.6, 2.75, 0.05, 0x3f66b0)
	for k in 14:
		box(x + 0.12 + k * 0.252, y - 0.3, 0.062, 0.05, 2.65, 0.018, 0x365a9d)
	box(x + 1.78, y - 0.3, 0.062, 0.04, 2.65, 0.03, 0x2b4a86)
	home()
	runs.append([a, b])
