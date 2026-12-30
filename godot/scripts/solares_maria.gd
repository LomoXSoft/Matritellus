extends "res://scripts/antigua_buen.gd"
## The two empty plots at the north end of the Calle de la Santa María, between the Pinta, San Juan de Dios and Benito
## Pérez Galdós (fourth tour with Street View, the twelfth place; the user, 28 Dec 2026: «Sigue con lo siguiente
## mientras esperas el turno»). The map had plain field on both. From Street View (November 2024) and today's aerial:
##   oeste    from the Pinta to Santa María: earth with green patches, the grey yard behind Pinta 12, the bin on the corner
##   este     from Santa María to Galdós: dry grass and a wide stain of grey gravel, the brush along the kerbs
## The houses and the white garden wall to the south are casas_calles.gd's (pin_12, maria_18, gal_11n), and none is moved.

const PARTES_MG := ["oeste", "este"]
const VIAS_MG := [[Vector2(729.7, -201.1), Vector2(740.5, -68.7)], [Vector2(761.1, -211.2), Vector2(776.9, -64.9)],
	[Vector2(701.4, -192.0), Vector2(761.1, -211.2)], [Vector2(701.4, -192.0), Vector2(701.8, -174.2)], [Vector2(701.8, -174.2), Vector2(701.8, -137.6)]]
const SUELO_O := [Vector2(707.2, -162.95), Vector2(707.15, -185.4), Vector2(707.9, -187.1), Vector2(709.6, -188.8), Vector2(722.2, -192.85), Vector2(723.9, -192.6),
	Vector2(724.8, -191.2), Vector2(727.8, -155.4), Vector2(728.65, -154.9), Vector2(729.55, -142.3), Vector2(719.2, -142.0), Vector2(718.7, -152.6), Vector2(718.55, -162.95)]
const SUELO_E := [Vector2(738.2, -163.85), Vector2(735.7, -194.4), Vector2(736.1, -196.4), Vector2(737.9, -197.95), Vector2(754.3, -203.2), Vector2(756.0, -202.7),
	Vector2(756.75, -200.6), Vector2(762.3, -148.0), Vector2(751.55, -147.6), Vector2(751.35, -151.2), Vector2(750.8, -158.0), Vector2(750.4, -164.7)]
## green patches of the west plot: [middle, half across, half along]
const VERDES := [[Vector2(713.4, -181.0), 4.6, 4.9], [Vector2(721.6, -173.6), 3.4, 6.6], [Vector2(712.6, -169.0), 3.8, 3.6], [Vector2(723.6, -152.0), 3.0, 5.6]]
const VERDES_E := [[Vector2(740.8, -188.2), 3.4, 5.4], [Vector2(742.2, -171.6), 3.0, 4.6]]
const GRAVA := [Vector2(749.4, -194.8), Vector2(755.6, -196.4), Vector2(757.6, -180.0), Vector2(760.0, -161.0), Vector2(761.1, -149.6), Vector2(753.0, -149.4), Vector2(752.3, -163.6), Vector2(748.2, -172.4), Vector2(747.2, -185.6)]
const PATIO_MG := [Vector2(718.2, -156.0), Vector2(718.2, -162.7), Vector2(709.7, -162.7)]        # the yard behind Pinta 12
const PATIO_ALTO_MG := 3.0
const CEDA_MG := Vector2(706.45, -186.6)
const PROHIBIDO := Vector2(725.5, -190.2)
const CUBO := Vector2(716.2, -191.25)
const FUERA := [Vector2(760.4, -173.9), Vector2(761.0, -164.1)]                                 # map trees that are not there
const COCHE_MG := [Vector2(737.0, -172.4), Vector2(-0.0813, -0.9967)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_MG:
		var place = load("res://scripts/solares_maria.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "SolaresMaria_" + which
	what = "the empty plots of the Calle de la Santa María, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_mg"] = Tex.mat(orange, Color(1.02, 0.78, 0.66) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	_mats["gris_mg"] = Tex.mat("painted_plaster_wall", Color(0.62, 0.61, 0.59))
	_mats["tierra_mg"] = W._tmat(0xbfa67c, "tierra", 2.2)
	_mats["seco_mg"] = W._tmat(0xc3b083, "tierra", 2.4)
	_mats["verde_mg"] = W._tmat(0x9c9a62, "tierra", 1.7)
	_mats["grava_mg"] = W._tmat(0x9d9a93, "tierra", 1.4)
	_mats["arcen"] = W._tmat(0xb39a70, "tierra", 1.6)
	_mats["mata_mg"] = W._tmat(0x85704f, "leaf", 1.2)
	_mats["mata_verde"] = W._tmat(0x647a3e, "leaf", 1.2)
	for v: Array in VIAS_MG:
		lane.append([v[0], v[1], 3.75])
	# These two trees belong to the world, outside the cached street meshes.
	if which == "este":
		_clear_trees()
	_build_street_shell()
	if parte == "oeste":
		_ceda(CEDA_MG, 0.0)
		_prohibido(PROHIBIDO, Vector2(0.95, -0.3))
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

## a stain with no straight edge
static func mancha(c: Vector2, rx: float, rz: float) -> Array:
	var out: Array = []
	for i in 26:
		var t := TAU * i / 26.0
		var k := 1.0 + 0.13 * sin(t * 3.0 + c.x) + 0.08 * sin(t * 5.0 + c.y)
		out.append(c + Vector2(cos(t) * rx, sin(t) * rz) * k)
	return out

## the same, for a ring of corners: its sides bent to and fro
static func ondas(ring: Array, amp: float) -> Array:
	var out: Array = []
	for i in ring.size():
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % ring.size()]
		var u := (b - a).normalized()
		var n := maxi(2, roundi(a.distance_to(b) / 1.6))
		for k in n:
			var f := float(k) / n
			out.append(a.lerp(b, f) + Vector2(-u.y, u.x) * amp * sin(PI * f) * (sin(k * 1.9 + i * 2.3) + 0.5 * sin(k * 3.1 + i)))
	return out

func _obra_comun(edges: Array, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	home()
	for e: Array in edges:                                   # the brush that grows along the kerbs: [from, to, bushes, how much of it is green]
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var u := (b - a).normalized()
		var out := Vector2(-u.y, u.x)
		for i in int(e[2]):
			var p := a.lerp(b, rng.randf()) + out * rng.randf_range(-0.45, 0.45)
			var r := rng.randf_range(0.2, 0.5)
			_arbusto(p, r, "mata_verde" if rng.randf() < float(e[3]) else "mata_mg")
		for i in int(e[2]) * 4:
			var p := a.lerp(b, rng.randf()) + out * rng.randf_range(-0.7, 0.6)
			if rng.randf() < float(e[3]):
				_verde(p, rng.randf_range(0.12, 0.38), rng)
			else:
				_tuft(p, rng.randf_range(0.12, 0.38), rng)

func _piedras(ring: Array, n: int, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var poly := PackedVector2Array(ring)
	var bx := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bx = bx.expand(q)
	home()
	for i in n:
		var p := bx.position + Vector2(rng.randf() * bx.size.x, rng.randf() * bx.size.y)
		if Geometry2D.is_point_in_polygon(p, poly):
			var r := rng.randf_range(0.05, 0.13)
			ball(MapData.at(p, 0.03 + r * 0.3), r, [0xb9b3a6, 0xa39c8e, 0xc9c1b0][rng.randi() % 3], 0.6, 5, 3)

# ---------------- from the Pinta to Santa María ----------------
func _suelo_oeste() -> void:
	_plancha(SUELO_O, "tierra_mg", 0.02, "maria_oeste")
	for q: Array in VERDES:
		_lay(mancha(q[0], q[1], q[2]), "verde_mg", 0.034)
	W.street_plots.append({"id": "maria_patio", "cleared": ccw([Vector2(709.8, -162.6), Vector2(718.1, -162.6), Vector2(718.1, -156.1), Vector2(711.9, -156.1), Vector2(710.9, -158.8), Vector2(709.8, -158.8)])})

func _obra_oeste() -> void:
	_pared(PATIO_MG[0], PATIO_MG[1], PATIO_ALTO_MG, "ladrillo_mg", 0xa39c92, 0.22)
	_pared(PATIO_MG[1], PATIO_MG[2], PATIO_ALTO_MG, "gris_mg", 0xa39c92, 0.22)
	_bin(CUBO, CUBO + Vector2(-0.3063, -0.9519), 0)
	for q: Array in VERDES:
		_prado(mancha(q[0], q[1] * 1.05, q[2] * 1.05), int(q[1] * q[2] * 9.0), 9601 + int(q[1] * 10.0), 0.06, 0.2, 0.92)
	_prado(SUELO_O.map(func(p): return (p as Vector2).lerp(Vector2(717.0, -172.0), 0.04)), 230, 9611, 0.08, 0.3, 0.45)
	_obra_comun([[Vector2(707.4, -164.0), Vector2(707.4, -184.0), 9, 0.6], [Vector2(710.5, -188.7), Vector2(714.2, -189.9), 4, 0.7], [Vector2(718.4, -191.2), Vector2(722.0, -192.4), 4, 0.6],
		[Vector2(725.05, -188.0), Vector2(727.5, -158.0), 26, 0.3], [Vector2(709.9, -163.15), Vector2(718.2, -163.15), 6, 0.5]], 9621)
	_piedras(SUELO_O, 46, 9631)

## no parking: the blue disc with its red ring and bar
func _prohibido(p: Vector2, to: Vector2) -> void:
	_street_post(_draw_prohibido.bind(p,to))

func _draw_prohibido(p: Vector2, to: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), Vector3(p.x, _h(p), p.y))
	box(-0.03, -0.3, -0.07, 0.06, 2.85, 0.05, 0x9a9d9e)
	for back: bool in [false, true]:
		for ring_: Array in ([[0.3, -0.012, 0x9a9d9e]] if back else [[0.3, 0.0, 0xc1272d], [0.235, 0.012, 0x1f58a8]]):
			var o := Vector3(0, 2.25, float(ring_[1]))
			for i in 18:
				var a := i * TAU / 18.0
				var b := (i + 1) * TAU / 18.0
				tri(o, o + Vector3(cos(a), sin(a), 0) * float(ring_[0]), o + Vector3(cos(b), sin(b), 0) * float(ring_[0]), ring_[2], Vector3(0, 0, -1 if back else 1))
	var d := Vector3(0.7071, -0.7071, 0)
	var w := Vector3(0.7071, 0.7071, 0) * 0.032
	var m := Vector3(0, 2.25, 0.024)
	quad(m - d * 0.24 - w, m + d * 0.24 - w, m + d * 0.24 + w, m - d * 0.24 + w, 0xc1272d, Vector3(0, 0, 1))
	home()
	solid(MapData.at(p, 1.3), Vector3(0.08, 2.6, 0.08))
	feet.append(p)

# ---------------- from Santa María to Galdós ----------------
func _clear_trees() -> void:
	for i in W.tree_info.size():
		var t: Dictionary = W.tree_info[i]
		if not t["down"] and t.has("tm"):
			for q: Vector2 in FUERA:
				if (t["p"] as Vector2).distance_to(q) < 0.5:
					W.fell_tree(i)
					break

func _suelo_este() -> void:
	_plancha(SUELO_E, "seco_mg", 0.02, "maria_este")
	_lay(ondas(GRAVA, 0.32), "grava_mg", 0.034)
	for q: Array in VERDES_E:
		_lay(mancha(q[0], q[1], q[2]), "verde_mg", 0.034)

func _obra_este() -> void:
	for q: Array in VERDES_E:
		_prado(mancha(q[0], q[1] * 1.05, q[2] * 1.05), int(q[1] * q[2] * 7.0), 9701 + int(q[1] * 10.0), 0.06, 0.2, 0.85)
	_prado([Vector2(736.6, -195.0), Vector2(754.6, -201.6), Vector2(755.8, -197.4), Vector2(748.4, -196.0), Vector2(746.0, -185.0), Vector2(747.2, -171.6), Vector2(750.6, -165.4), Vector2(739.0, -164.6)], 330, 9711, 0.08, 0.3, 0.35)
	_prado(GRAVA, 70, 9712, 0.06, 0.2, 0.5)
	_obra_comun([[Vector2(755.95, -200.0), Vector2(761.35, -150.0), 40, 0.45], [Vector2(738.6, -197.9), Vector2(754.0, -202.8), 14, 0.5], [Vector2(736.0, -193.6), Vector2(738.1, -166.0), 14, 0.35],
		[Vector2(751.2, -160.0), Vector2(752.0, -148.4), 6, 0.6]], 9721)
	_piedras(SUELO_E, 60, 9731)

# ---------------- a neighbour's car (frentes_n4.gd looks after it) ----------------
func has_cars() -> bool:
	return parte == "este"

func makes() -> Array:
	return ["panda", "julietta", "z15"]

func bays() -> int:
	return 1

func wanted(hour: float) -> int:
	return 0 if hour > 9.0 and hour < 14.0 else 1

func bay(_i: int, _kind: String) -> Array:
	var u: Vector2 = COCHE_MG[1]
	return [COCHE_MG[0], atan2(u.x, u.y)]
