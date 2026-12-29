extends "res://scripts/segadores_fin.gd"
## The Calle de los Labradores, the one beside the Segadores (the user, 28 Dec 2026: «Creo que por ahí cerca está la calle
## labradores sin hacer, paralela con Segadores»). The map had its houses with bare field between them. From today's
## aerial and Street View from the Camino de Toledo (November 2024) and from the field (March 2013): no car of Google's
## ever went down it, so what stands in the gap between two of its houses is a guess but for its roof:
##   solar    the big sandy plot half way along, open to the street and to the Camino de Toledo
##   obra     the building plot on the corner: walls of precast panels, earth moved, the low shed with its brown doors
##   casa     the low house with the dark roof, missing from the map (Catastro had not drawn it yet)
##   puntas   the pavements at both ends, their clipped shrubs, the scrub on the corner, the walls that shut the yards
## The houses are casas_calles.gd's and none is moved; the lamps by the Cipreses resto_n4.gd's.
## lb(s, d): metres up the street from its crossing, metres out from its middle to the Camino de Toledo (< 0: the terrace).

const PARTES_LB := ["solar", "obra", "casa", "puntas"]
const LB0 := Vector2(-769.6, -418.3)
const LB_U := Vector2(-0.7965, -0.60464)
const SOLAR_LB := [[36.15, 3.8], [60.15, 3.8], [60.15, 23.8], [56.1, 23.8], [56.0, 28.7], [47.95, 28.7], [47.7, 23.7], [43.65, 23.7], [43.55, 43.9], [36.15, 43.9]]
const ACERA_SOLAR := [36.1, 60.2, 5.25]                 # the pavement before it: from, to, how far out
const OBRA_LB := [9.0, 35.9, 24.2, 43.45]               # the building plot: s from, to, d from, to
const COBERTIZO_LB := [20.0, 27.2]                      # the shed on its corner, along d
const CASA_LB := [77.05, 84.85, 4.35]
const SETOS_LB := [[6.4, 6.6, 0.62], [6.7, 13.6, 0.6], [7.0, 18.9, 0.6], [7.3, 34.4, 0.6]]
const FAROLAS_LB := [[46.0, 4.5], [73.3, 4.0], [103.4, 4.45]]
const FAROLAS_CAM := [[11.5, -4.5], [34.3, -4.5]]       # (in cam(): the street down to the Segadores)
const PATIOS_LB := [[8.4, 1.0], [109.3, -1.0]]          # the walls that shut the yards of the terrace: where, looking which way
const SITIOS_LB := {"solar": [[54.6, 10.4, 1]]}

static func lb(s: float, d := 0.0) -> Vector2:
	return LB0 + LB_U * s + Vector2(-LB_U.y, LB_U.x) * d

static func anillo_lb(l: Array) -> Array:
	return l.map(func(q): return lb(q[0], q[1]))

## the pavement of the corner by the crossing: along the other street's asphalt as far as the wall of panels
static func acera_se() -> Array:
	return [cam(47.0, -3.82), lb(5.1, 3.85), lb(8.9, 3.85), lb(8.9, 43.4), cam(8.8, -3.82)]

static func acera_so() -> Array:
	return [cam(57.2, -3.82), cam(95.6, -3.82), lb(7.85, -44.7), lb(7.95, -5.1)]

static func acera_no() -> Array:
	return [lb(101.6, 3.8), lb(108.6, 3.8), lb(109.6, 4.9), lb(109.5, 44.0), lb(106.9, 44.0), lb(106.9, 5.4), lb(101.6, 5.4)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_LB:
		var place = load("res://scripts/calle_labradores.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Labradores_" + which
	what = "the Calle de los Labradores, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["losas_sg"] = W._tmat(0xd0c6b2, "pavement", 1.6)
	_mats["hormigon_sg"] = W._tmat(0xbdb5a6, "asphalt", 3.6)
	_mats["firme_sg"] = W._tmat(0x77727a, "asphalt", 3.0)
	_mats["arcen"] = W._tmat(0xa8926c, "tierra", 1.6)
	_mats["arena_lb"] = W._tmat(0xcdb48a, "tierra", 2.8)
	_mats["rodada_lb"] = W._tmat(0xbfa377, "tierra", 1.7)
	_mats["roja_lb"] = W._tmat(0xa9754e, "tierra", 1.7)
	_mats["seto_sg"] = W._tmat(0x4a5f33, "leaf", 1.2)
	_mats["panel_lb"] = Tex.mat("painted_plaster_wall", Color(0.9, 0.86, 0.78))
	_mats["ocre_lb"] = Tex.mat("painted_plaster_wall", Color(0.84, 0.64, 0.27))
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.2, 1.19, 1.15)), 0.08)
	_mats["pizarra_lb"] = _sheets(Color(0.27, 0.28, 0.31))
	_mats["red"] = _alambre()
	lane = [[lb(0.0), lb(113.6), 3.75], [cam(0.0), cam(116.5), 3.75], [lb(113.6), lb(113.3, 54.0), 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	var luces: Array = []
	if parte == "puntas":
		luces = FAROLAS_LB.map(func(q): return lb(q[0], q[1])) + FAROLAS_CAM.map(func(q): return cam(q[0], q[1]))
	for p: Vector2 in luces:
		if _farola_cabe_sg(p):
			_lamp(p)
			home()
			_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

# ---------------- the sandy plot ----------------
func _suelo_solar() -> void:
	_plancha(anillo_lb(SOLAR_LB), "arena_lb", 0.02, "labradores_solar")
	for l: Array in [[[45.0, 5.4], [44.2, 12.0], [41.0, 20.0], [39.2, 30.0], [39.0, 43.4]], [[52.5, 5.4], [51.0, 11.0], [46.5, 17.0], [41.4, 23.0]]]:      # where the cars cut across
		_lay_map(ccw(_tira_sg(anillo_lb(l), 1.25)), 0.032 if l.size() == 5 else 0.044, "rodada_lb")
	_lay_map(ccw(anillo_lb([[ACERA_SOLAR[0], 3.8], [ACERA_SOLAR[1], 3.8], [ACERA_SOLAR[1], ACERA_SOLAR[2]], [ACERA_SOLAR[0], ACERA_SOLAR[2]]])), 0.056, "losas_sg")
	_lay_map(ccw(anillo_lb([[ACERA_SOLAR[0], 3.8], [ACERA_SOLAR[1], 3.8], [ACERA_SOLAR[1], 3.94], [ACERA_SOLAR[0], 3.94]])), 0.068, 0xb7b1a5)

func _obra_solar() -> void:
	home()
	for q: Array in [[57.6, 20.8, 1.5, 0.6], [55.2, 22.0, 1.1, 0.42], [37.8, 18.6, 1.2, 0.4]]:
		_monton_s(lb(q[0], q[1]), q[2], q[3], "arena_lb")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9901
	for i in 34:                                             # rubble
		var p := lb(rng.randf_range(37.0, 59.4), rng.randf_range(6.0, 23.0))
		var r := rng.randf_range(0.05, 0.14)
		ball(Vector3(p.x, _h(p) + r * 0.3, p.y), r, [0xcfc6b4, 0xb98d6c, 0xb9b1a2][i % 3], 0.6, 6, 4)
	home()
	_contador_lb(35.5, 44.1)
	_prado(anillo_lb([[36.4, 6.0], [38.2, 6.0], [37.8, 23.0], [37.4, 43.0], [36.4, 43.0]]), 150, 9902, 0.12, 0.42, 0.3)
	_prado(anillo_lb([[58.4, 6.4], [59.9, 6.4], [59.9, 23.4], [48.4, 28.2], [48.4, 25.6], [57.4, 21.4]]), 150, 9903, 0.12, 0.45, 0.3)
	_prado(anillo_lb([[42.2, 24.4], [43.3, 24.4], [43.3, 43.0], [42.2, 43.0]]), 70, 9904, 0.15, 0.5, 0.4)
	_prado(anillo_lb([[38.0, 6.0], [58.0, 6.0], [58.0, 22.0], [38.0, 22.0]]), 90, 9905, 0.07, 0.2, 0.25)

## the grey pillar for the meters, on the Camino de Toledo
func _contador_lb(s: float, d: float) -> void:
	face(lb(s, d), lb(s + 0.7, d))
	_xf.origin.y = _h(lb(s, d))
	box(0.0, -0.3, -0.36, 0.7, 1.75, 0.36, 0xcfcbc0)
	box(-0.03, 1.45, -0.39, 0.76, 0.06, 0.42, 0xb9b5aa)
	for x: float in [0.06, 0.38]:
		box(x, 0.6, 0.0, 0.26, 0.6, 0.015, 0x8f9496)
	solid(_xf * Vector3(0.35, 0.65, -0.18), Vector3(0.7, 1.8, 0.36), _xf.basis.get_euler().y)
	home()

# ---------------- the building plot on the corner ----------------
func _suelo_obra() -> void:
	var s0: float = OBRA_LB[0]
	var s1: float = OBRA_LB[1]
	_plancha(anillo_lb([[s0 + 0.3, 27.4], [13.3, 27.4], [13.3, 24.8], [s1 - 0.3, 24.8], [s1 - 0.3, 43.1], [s0 + 0.3, 43.1]]), "roja_lb", 0.02, "labradores_obra")
	_lay_map(ccw(anillo_lb([[21.4, 38.6], [23.6, 38.6], [23.6, 43.04], [21.4, 43.04]])), 0.036, "hormigon_sg")

func _obra_obra() -> void:
	var s0: float = OBRA_LB[0]
	var s1: float = OBRA_LB[1]
	var d0: float = OBRA_LB[2]
	var d1: float = OBRA_LB[3]
	_paneles_lb(lb(s0, COBERTIZO_LB[1]), lb(s0, d1))
	_paneles_lb(lb(s1 - 0.26, d0), lb(13.3, d0))
	_paneles_lb(lb(s1, d1), lb(s1, d0 + 0.02))
	_cobertizo_lb()
	# the mesh of the works: one panel across half the way in, the other left leaning inside
	_alambrada(lb(21.45, 43.75), lb(22.05, 43.75), 0.06, 1.95, false, 0.6)
	_alambrada(lb(24.2, 42.6), lb(25.0, 39.4), 0.06, 1.95, false, 1.7)
	_tope(lb(24.2, 42.6), lb(25.0, 39.4), 1.95)
	for q: Array in [[14.6, 33.0, 2.1, 0.95], [17.2, 31.2, 1.6, 0.7], [30.6, 29.0, 2.3, 1.1], [32.6, 31.6, 1.5, 0.6]]:
		_monton_s(lb(q[0], q[1]), q[2], q[3], "roja_lb")
	home()
	# two pallets of blocks and some pipes
	for q: Array in [[28.4, 39.6, 1.05], [30.0, 40.4, 0.65]]:
		face(lb(float(q[0]) + 1.1, q[1]), lb(q[0], q[1]))
		_xf.origin.y = _h(lb(q[0], q[1]))
		box(0.0, 0.02, -1.0, 1.1, 0.13, 1.0, 0x9a7a55)
		box(0.05, 0.15, -0.95, 1.0, q[2], 0.9, 0xb9b3a8)
		for k in int(float(q[2]) / 0.2):
			box(0.04, 0.33 + k * 0.2, -0.96, 1.02, 0.015, 0.92, 0x98938a)
		solid(_xf * Vector3(0.55, 0.5 * (0.15 + float(q[2])), -0.5), Vector3(1.1, 0.15 + float(q[2]), 1.0), _xf.basis.get_euler().y)
	home()
	for i in 3:
		var a := lb(16.0 + i * 0.3, 38.0)
		var b := lb(16.4 + i * 0.3, 41.8)
		bar(Vector3(a.x, _h(a) + 0.12, a.y), Vector3(b.x, _h(b) + 0.12, b.y), 0.2, 0.2, 0xb5652f)
	_prado(anillo_lb([[s0 + 0.7, 28.0], [12.0, 28.0], [12.0, 42.0], [s0 + 0.7, 42.0]]), 60, 9911, 0.12, 0.4, 0.35)

## a wall of precast panels between its posts of steel, on a darker foot
func _paneles_lb(a: Vector2, b: Vector2) -> void:
	_pared(a, b, 2.4, "panel_lb", 0xc9bda6, 0.2)
	_cinta(a, b, -0.4, 0.5, 0.012, 0xb8ab90)
	var n := maxi(1, roundi(a.distance_to(b) / 3.2))
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		face(p, b)
		_xf.origin.y = _h(p)
		box(-0.06, -0.4, -0.24, 0.12, 2.8, 0.28, 0x8d9092)
	home()

func _cobertizo_lb() -> void:
	var a := lb(9.05, COBERTIZO_LB[0])
	var b := lb(9.05, COBERTIZO_LB[1])
	var ln := face(a, b)
	var y := _span(a, b)
	_xf.origin.y = y.x
	var up := y.y - y.x
	box(0.0, -0.5, -4.1, ln, up + 2.95, 4.1, "panel_lb")
	box(-0.05, up + 2.45, -4.15, ln + 0.1, 0.12, 4.25, 0xb0a48f)
	for i in 3:
		var x := 0.55 + i * 2.2
		box(x - 0.08, up - 0.02, 0.0, 1.76, 2.18, 0.03, 0xc9bda6)
		box(x, up - 0.02, 0.03, 1.6, 2.1, 0.02, 0x7d4c34)
		for k in 4:
			box(x + 0.2 + k * 0.4, up, 0.05, 0.02, 2.05, 0.01, 0x5f3826)
	solid(_xf * Vector3(ln / 2.0, up / 2.0 + 1.0, -2.05), Vector3(ln, up + 3.0, 4.1), _xf.basis.get_euler().y)
	home()
	var plot := ccw([lb(9.05, COBERTIZO_LB[0]), lb(13.15, COBERTIZO_LB[0]), lb(13.15, COBERTIZO_LB[1]), lb(9.05, COBERTIZO_LB[1])])
	W.street_plots.append({"id": "labradores_cobertizo", "cleared": plot})
	MapData.keep_walk_clear(plot)

# ---------------- the house the map had not ----------------
func _suelo_casa() -> void:
	# (props.gd does not know of this house nor of the shed: no benches, bins or signs of its own against them)
	_no_furniture(ccw(anillo_lb([[CASA_LB[0] - 0.6, 3.0], [CASA_LB[1] + 0.6, 3.0], [CASA_LB[1] + 0.6, 22.4], [CASA_LB[0] - 0.6, 22.4]])))
	_no_furniture(ccw(anillo_lb([[8.0, COBERTIZO_LB[0] - 0.5], [13.6, COBERTIZO_LB[0] - 0.5], [13.6, COBERTIZO_LB[1] + 0.5], [8.0, COBERTIZO_LB[1] + 0.5]])))

func _obra_casa() -> void:
	var a := lb(CASA_LB[1], CASA_LB[2])
	var b := lb(CASA_LB[0], CASA_LB[2])
	var ln := face(a, b)
	var y := _span(a, b)
	_xf.origin.y = y.y + 0.06
	var under := y.x - y.y - 0.5
	var mid := -8.6                                          # where the slope of the roof ends
	var back := -17.6
	quad(Vector3(0, under, 0), Vector3(ln, under, 0), Vector3(ln, 3.1, 0), Vector3(0, 3.1, 0), "blanco", Vector3(0, 0, 1))
	quad(Vector3(ln, under, back), Vector3(0, under, back), Vector3(0, 3.75, back), Vector3(ln, 3.75, back), "blanco", Vector3(0, 0, -1))
	quad(Vector3(ln, 3.5, mid), Vector3(0, 3.5, mid), Vector3(0, 4.55, mid), Vector3(ln, 4.55, mid), "blanco", Vector3(0, 0, -1))
	for x: float in [0.0, ln]:
		var out := Vector3(-1 if x == 0.0 else 1, 0, 0)
		quad(Vector3(x, under, mid), Vector3(x, under, 0), Vector3(x, 3.1, 0), Vector3(x, 4.55, mid), "blanco", out)
		quad(Vector3(x, under, back), Vector3(x, under, mid), Vector3(x, 3.75, mid), Vector3(x, 3.75, back), "blanco", out)
	var k := 1.45 / -mid
	for s: float in [1.0, -1.0]:
		quad(Vector3(0, 3.16 - 0.35 * k + s * 0.02, 0.35), Vector3(ln, 3.16 - 0.35 * k + s * 0.02, 0.35), Vector3(ln, 4.61 + s * 0.02, mid - 0.05), Vector3(0, 4.61 + s * 0.02, mid - 0.05), "pizarra_lb", Vector3(0, s, 0),
			[Vector2(0, 0), Vector2(ln, 0), Vector2(ln, -mid), Vector2(0, -mid)])
	box(0.0, 3.16 - 0.35 * k - 0.1, 0.33, ln, 0.12, 0.09, 0x3a3d42)
	quad(Vector3(0, 3.5, mid), Vector3(ln, 3.5, mid), Vector3(ln, 3.5, back), Vector3(0, 3.5, back), 0x9a9b9c, Vector3.UP)
	for i in 2:                                              # the solar panels on its flat roof
		var z := -10.8 - i * 3.2
		for s: float in [1.0, -1.0]:
			quad(Vector3(0.8, 3.62 + s * 0.015, z + 1.0), Vector3(ln - 0.8, 3.62 + s * 0.015, z + 1.0), Vector3(ln - 0.8, 4.3 + s * 0.015, z - 0.7), Vector3(0.8, 4.3 + s * 0.015, z - 0.7), 0x1b2130, Vector3(0, s, 0.3 * s))
	_chapa(0.6, 0.02, 3.3, 2.4, 0x55595e, 0xe9e6dd)
	box(4.62, 0.0, 0.0, 1.16, 2.26, 0.03, 0xe9e6dd)
	box(4.7, 0.0, 0.03, 1.0, 2.18, 0.02, 0x3a3d40)
	box(6.17, 0.95, 0.0, 1.06, 1.26, 0.03, 0xe9e6dd)
	box(6.25, 1.03, 0.03, 0.9, 1.1, 0.015, 0x2f3a40)
	box(0.0, under, 0.0, 0.55, 0.45 - under, 0.018, 0x8a8580)
	box(3.98, under, 0.0, 0.6, 0.45 - under, 0.018, 0x8a8580)
	box(5.82, under, 0.0, ln - 5.82, 0.45 - under, 0.018, 0x8a8580)
	for q: Array in [[0.0, mid, 3.1, 4.6], [mid, back, 3.6, 3.6]]:
		var hull := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for x: float in [0.0, ln]:
			for v: Vector3 in [Vector3(x, under, q[0]), Vector3(x, under, q[1]), Vector3(x, q[2], q[0]), Vector3(x, q[3], q[1])]:
				pts.append(_xf * v)
		hull.points = pts
		var shape := CollisionShape3D.new()
		shape.shape = hull
		_solids().add_child(shape)
	home()
	var plot := ccw([lb(CASA_LB[1], CASA_LB[2]), lb(CASA_LB[0], CASA_LB[2]), lb(CASA_LB[0], 21.95), lb(CASA_LB[1], 21.95)])
	W.street_plots.append({"id": "labradores_casa", "cleared": plot})
	MapData.keep_walk_clear(plot)

# ---------------- both ends ----------------
func _suelo_puntas() -> void:
	_plancha(acera_se(), "losas_sg", 0.02, "labradores_acera_se")
	_plancha(acera_so(), "losas_sg", 0.02, "labradores_acera_so")
	_plancha(acera_no(), "losas_sg", 0.02, "labradores_acera_no")
	for l: Array in [[cam(47.0, -3.82), cam(8.8, -3.82), cam(8.8, -3.96), cam(47.0, -3.96)], [cam(57.2, -3.82), cam(95.6, -3.82), cam(95.6, -3.96), cam(57.2, -3.96)],
			[lb(101.6, 3.8), lb(108.5, 3.8), lb(108.5, 3.94), lb(101.6, 3.94)], [lb(109.6, 5.0), lb(109.5, 44.0), lb(109.36, 44.0), lb(109.46, 5.0)]]:
		_lay_map(ccw(l), 0.034, 0xb7b1a5)
	for l: Array in [[[5.4, 4.02], [8.3, 4.02], [8.3, 5.5], [5.4, 5.5]], [[104.6, 4.02], [107.6, 4.02], [107.6, 5.2], [104.6, 5.2]]]:      # the red slabs at the zebras
		_lay_map(ccw(anillo_lb(l)), 0.034, 0xb5705c)

func _obra_puntas() -> void:
	for q: Array in SETOS_LB:
		_seto_sg(lb(q[0], q[1]), q[2])
	# the yards of the terrace, shut at both ends but for a way in
	for q: Array in PATIOS_LB:
		var s: float = q[0]
		for r: Array in [[-30.1, -25.9], [-24.7, -19.6]]:
			if float(q[1]) > 0.0:
				_pared(lb(s, r[0]), lb(s, r[1]), 2.3, "ocre_lb", 0xd9cdb4, 0.2)
			else:
				_pared(lb(s, r[1]), lb(s, r[0]), 2.3, "ocre_lb", 0xd9cdb4, 0.2)
	_ceda(cam(7.4, 4.5), atan2(CAM_U.x, CAM_U.y))
	home()
	_prado(anillo_lb([[102.0, 5.9], [106.5, 5.9], [106.5, 43.6], [102.0, 43.6]]), 420, 9921, 0.2, 0.7, 0.45)
	for q: Array in [[103.6, 14.0, 0.8], [105.2, 21.5, 1.0], [103.2, 30.0, 0.7]]:
		_arbusto(lb(q[0], q[1]), q[2], "seto_sg")

# ---------------- the neighbours' car ----------------
func has_cars() -> bool:
	return SITIOS_LB.has(parte)

func bays() -> int:
	return SITIOS_LB[parte].size()

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_LB[parte][i]
	var u := Vector2(-LB_U.y, LB_U.x) * float(q[2])
	return [lb(q[0], q[1]), atan2(u.x, u.y)]
