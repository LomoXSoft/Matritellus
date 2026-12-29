extends "res://scripts/clavel_cruce.gd"
## The old Madrid road between San Juan de Dios and the furniture houses, north of the Clavel's crossing (fourth tour
## with Street View, the thirteenth place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras esperas el turno»).
## The map had a plain ribbon of pavement, and to the east alone matojos.gd's trees of the avenue, all alike (it leaves
## its own out where these strips lie). From Street View (November 2024) and today's aerial:
##   franjas  clavel_cruce.gd's strips carried on to the north: gravel with its trees, the pavement of concrete, a bench, two bins
##   pasto    the field to the east: the red earth along the pavement, the grass, heaps of soil, the white wall of the
##            track, the scrub and the sign tower beside the furniture house
## In [s, d] as clavel_cruce.gd has them, s < 0: it goes only where that place is in. The yard's wall is
## solares_bordes.gd's, the forecourts muebleria.gd's and casas_calles.gd's, the lamps alumbrado.gd's: none is moved.
## As there, nothing solid but trees and lamps stands within nine metres of the road's middle, save the bench by the wall.

const PARTES_CN := ["franjas", "pasto"]
## [from, to, side, where the pavement ends]: to the west it has the yard's wall behind it, and ends at the forecourt
const FRANJAS_CN := [[-57.0, -9.3, -1.0, 8.75], [-57.2, 10.5, 1.0, 9.3]]
const ARBOLES_CN := [[-47.6, -1.0, 0.9], [-36.3, -1.0, 1.1], [-25.4, -1.0, 1.15], [-14.4, -1.0, 1.1], [-50.4, 1.0, 0.95], [-39.9, 1.0, 0.8], [-26.9, 1.0, 0.85], [-12.1, 1.0, 1.1], [0.3, 1.0, 0.6]]
const BANCO_CN := [-19.6, -8.4]
const CUBOS_CN := [[-12.6, -10.6, 1], [-10.9, -10.6, 2]]
const TIERRA_CN := [-56.0, 5.0]                        # the red earth behind the pavement
const PASTOS_CN := [[-42.0, 22.0, 6.5, 4.6], [-26.0, 27.0, 7.5, 6.4], [-12.0, 21.0, 4.6, 4.0], [-36.0, 38.0, 6.0, 5.4]]
const MONTONES_CN := [[Vector2(842.0, -205.6), 2.0, 0.75], [Vector2(845.2, -203.6), 1.6, 0.55], [Vector2(838.4, -204.0), 1.5, 0.5]]
const TORRE_CN := [-1.2, 14.8]
const MATAS_CN := [[Vector2(850.2, -180.0), 1.3], [Vector2(853.4, -181.9), 1.5], [Vector2(856.9, -183.8), 1.4], [Vector2(860.2, -185.7), 1.2]]
const ARBOLITOS_CN := [[-2.9, 18.2, 0.65], [-3.9, 23.4, 0.8]]
const POSTE_CN := Vector2(857.6, -192.6)

static func tapia_cn() -> Array:
	return [cv(-57.4, 17.8), cv(-57.1, 21.0)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_CN:
		var place = load("res://scripts/clavel_norte.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "ClavelNorte_" + which
	what = "the old Madrid road north of the Clavel, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["asfalto_cv"] = W._tmat(0x77727a, "asphalt", 3.0)
	_mats["hormigon_cv"] = W._tmat(0xc9c1b0, "asphalt", 3.6)
	_mats["grava_cv"] = W._tmat(0x9c9080, "tierra", 1.1)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	if parte == "franjas":                                 # (their ends go down to the other pavements: of earth they drew an ochre step)
		_mats["arcen"] = _mats["hormigon_cv"]
	_mats["roja_cn"] = W._tmat(0xb98a66, "tierra", 2.1)
	_mats["pasto_cn"] = W._tmat(0x9f9a63, "tierra", 1.8)
	_mats["monton_cn"] = W._tmat(0x8f7455, "tierra", 1.2)
	_mats["mata_cv"] = W._tmat(0x4f6236, "leaf", 1.1)
	_mats["cal_cn"] = Tex.mat("painted_plaster_wall", Color(0.94, 0.93, 0.89))
	_mats["banco_cn"] = Tex.mat("painted_plaster_wall", Color(1.02, 1.0, 0.95))
	lane = [[cv(-63.8), cv(0.0), 5.5], [cv(0.0), cv(67.0), 5.5]]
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

# ---------------- the strips along the road ----------------
func _suelo_franjas() -> void:
	for a: Array in FRANJAS_CN:
		var sg: float = a[2]
		var fin: float = a[3]
		_plancha(franja(a[0], a[1], sg * GRAVA_D, sg * fin), "grava_cv", 0.076, "clavel_norte")
		_lay(franja(float(a[0]) + 0.12, float(a[1]) - 0.12, sg * LOSA_D, sg * (fin - 0.1)), "hormigon_cv", 0.089)
		var s: float = float(a[0]) + 3.0                    # the joints of the pavement
		while s < float(a[1]) - 1.0:
			_lay_map(ccw(franja(s, s + 0.03, sg * (LOSA_D + 0.12), sg * (fin - 0.22))), 0.099, 0x958d7e)
			s += 3.0
	_huecos_farolas()

## alumbrado.gd stands its lamps after this, where nothing keeps the furniture off (props.gd bare): a hole a hand wide is
## left for each of the three that fall on these strips, in the places it tries first
func _huecos_farolas() -> void:
	if W.get("sin_muebles") == null:
		return
	var u := Vector2(737.7, -354.2).direction_to(Vector2(821.1, -164.8))
	for i: int in [6, 7, 8]:
		var p := Vector2(737.7, -354.2) + u * (8.0 + i * 24.0) + u.orthogonal() * (1.0 if i % 2 == 0 else -1.0) * 6.32
		for k in range(W.sin_muebles.size() - 1, -1, -1):
			if not (W.sin_muebles[k] is Rect2) or not (W.sin_muebles[k] as Rect2).has_point(p):
				continue
			var r: Rect2 = W.sin_muebles[k]
			W.sin_muebles.remove_at(k)
			for q: Rect2 in [Rect2(r.position, Vector2(r.size.x, p.y - 0.12 - r.position.y)), Rect2(Vector2(r.position.x, p.y + 0.12), Vector2(r.size.x, r.end.y - p.y - 0.12)),
					Rect2(Vector2(r.position.x, p.y - 0.12), Vector2(p.x - 0.12 - r.position.x, 0.24)), Rect2(Vector2(p.x + 0.12, p.y - 0.12), Vector2(r.end.x - p.x - 0.12, 0.24))]:
				if q.size.x > 0.0 and q.size.y > 0.0:
					W.sin_muebles.append(q)

func _obra_franjas() -> void:
	for a: Array in FRANJAS_CN:
		var sg: float = a[2]
		var fin: float = a[3]
		for d: float in [GRAVA_D + 0.08, LOSA_D - 0.04, fin - 0.06]:
			var ss := quiebros(a[0], a[1])
			for i in ss.size() - 1:
				_bordillo_cv(cv(ss[i], sg * d), cv(ss[i + 1], sg * d), 0.05 if d < 8.0 else 0.03)
		for s: float in [float(a[0]) + 0.06, float(a[1]) - 0.06]:
			_bordillo_cv(cv(s, sg * GRAVA_D), cv(s, sg * fin))
	for t: Array in ARBOLES_CN:
		var p := cv(t[0], float(t[1]) * ARBOL_D)
		trees_put.append([p.x, p.y, 0, t[2], float(t[0])])
	for q: Array in CUBOS_CN:
		_bin(cv(q[0], q[1]), cv(q[0]), q[2])
	_banco_cn(cv(BANCO_CN[0], BANCO_CN[1]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9801
	home()
	for a: Array in FRANJAS_CN:                            # dry leaves and tufts in the gravel
		var s: float = float(a[0]) + 0.8
		while s < float(a[1]) - 0.6:
			if rng.randf() < 0.55:
				_tuft(cv(s, float(a[2]) * rng.randf_range(GRAVA_D + 0.35, LOSA_D - 0.35)), rng.randf_range(0.12, 0.3), rng)
			s += rng.randf_range(0.7, 1.9)

## the bench of white concrete, its back to the yard's wall
func _banco_cn(p: Vector2) -> void:
	var u := rumbo_cv(-20.0)
	_xf = Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), Vector3(p.x, _h(p) + 0.08, p.y))
	box(-0.95, 0.39, -0.23, 1.9, 0.09, 0.46, "banco_cn")
	for x: float in [-0.72, 0.5]:
		box(x, -0.05, -0.18, 0.22, 0.44, 0.36, "banco_cn")
	home()
	solid(MapData.at(p, 0.32), Vector3(1.9, 0.5, 0.46), atan2(-u.y, u.x))

# ---------------- the field ----------------
static func mancha_cn(q: Array) -> Array:
	var out: Array = []
	for i in 28:
		var t := TAU * i / 28.0
		var k := 1.0 + 0.14 * sin(t * 3.0 + float(q[0])) + 0.09 * sin(t * 5.0 + float(q[1]))
		out.append(cv(float(q[0]) + cos(t) * float(q[2]) * k, float(q[1]) + sin(t) * float(q[3]) * k))
	return out

static func tierra_cn() -> Array:
	var out: Array = [cv(TIERRA_CN[0], 9.35), cv(TIERRA_CN[1], 9.35)]
	for i in 41:
		var s := lerpf(TIERRA_CN[1], TIERRA_CN[0], i / 40.0)
		out.append(cv(s, 12.6 + 0.7 * sin(s * 0.31) + 0.45 * sin(s * 0.83)))
	return out

func _suelo_pasto() -> void:
	_plancha(tierra_cn(), "roja_cn", 0.02, "clavel_tierra")
	for q: Array in PASTOS_CN:
		_plancha(mancha_cn(q), "pasto_cn", 0.02, "clavel_pasto")

func _obra_pasto() -> void:
	var t := tapia_cn()
	_pared(t[1], t[0], 2.3, "cal_cn", 0xa8806a, 0.25)
	for q: Array in MONTONES_CN:
		_monton_s(q[0], q[1], q[2], "monton_cn")
	for q: Array in MATAS_CN:
		_arbusto(q[0], q[1], "mata_cv")
	for q: Array in ARBOLITOS_CN:
		var p := cv(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], float(q[1])])
	_pole(POSTE_CN)
	_torre_cn(cv(TORRE_CN[0], TORRE_CN[1]))
	for i in PASTOS_CN.size():
		_prado(mancha_cn(PASTOS_CN[i]), 130, 9811 + i, 0.1, 0.34, 0.75)
	_prado([cv(-54.0, 12.6), cv(-7.0, 12.6), cv(-8.0, 40.0), cv(-30.0, 46.0), cv(-52.0, 44.0)], 620, 9821, 0.12, 0.42, 0.4)
	_prado(tierra_cn(), 70, 9822, 0.08, 0.24, 0.5)

## the tower of the sign: two dark posts with a white panel between them, the trade's name from top to bottom
func _torre_cn(p: Vector2) -> void:
	var u := rumbo_cv(-1.0)
	var to := Vector2(-u.y, u.x)                           # (it looks at the road)
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), Vector3(p.x, _h(p), p.y))
	box(-0.75, -0.2, -0.4, 1.5, 0.3, 0.8, 0xb7ae9e)
	for x: float in [-0.55, 0.43]:
		box(x, 0.0, -0.06, 0.12, 6.9, 0.12, 0x3a332e)
	box(-0.44, 1.2, -0.04, 0.88, 5.5, 0.08, 0xeeeae0)
	for i in 10:                                             # its round top
		var a := PI * i / 10.0
		var b := PI * (i + 1) / 10.0
		var m := Vector3(0, 6.85, 0)
		for z: float in [0.06, -0.06]:
			tri(m + Vector3(0, 0, z), m + Vector3(cos(a) * 0.55, sin(a) * 0.5, z), m + Vector3(cos(b) * 0.55, sin(b) * 0.5, z), 0x3a332e, Vector3(0, 0, signf(z)))
		quad(m + Vector3(cos(a) * 0.55, sin(a) * 0.5, 0.06), m + Vector3(cos(a) * 0.55, sin(a) * 0.5, -0.06), m + Vector3(cos(b) * 0.55, sin(b) * 0.5, -0.06), m + Vector3(cos(b) * 0.55, sin(b) * 0.5, 0.06), 0x3a332e, Vector3(cos((a + b) / 2.0), sin((a + b) / 2.0), 0))
	var word := "MUEBLES"
	for i in word.length():
		_text(word[i], Vector3(0, 6.2 - i * 0.74, 0.055), 72, 0x3a332e, 0.0075)
	home()
	solid(MapData.at(p, 3.3), Vector3(1.1, 7.0, 0.3), atan2(to.x, to.y))
	feet.append(p)

func has_cars() -> bool:
	return false
