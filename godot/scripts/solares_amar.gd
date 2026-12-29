extends "res://scripts/ortega.gd"
## The two empty plots of the Calle del Amarguillo, before the Calle Oasis (fourth tour with Street View, sixth place; the
## user, 28 Dec 2026: «Sigue con la Calle del Amarguillo mientras terminan las pruebas»). The map had the houses and bare
## field between them. From Street View (November 2024) and today's aerial:
##   este     the plot with the farmer's gear: the ploughs and the white tank by the far wall, the tall scrub by the street
##   oeste    the green plot through to the Calle de la Rosa del Azafrán, crossed by a path, and the wall of panels
## The houses (ama_*, rza_*) are casas_calles.gd's; the red rails of the youth centre, juventud.gd's: none is moved.

const PARTES_AM := ["este", "oeste"]
const EJE_AM := [Vector2(332.5, 630.3), Vector2(317.2, 674.7), Vector2(300.2, 724.6)]       # the middle of the street, southwards
# walls: seen from the plot the first point is on the left
const FONDO_N := [Vector2(350.4, 644.35), Vector2(360.9, 647.75)]
const FONDO_E := [Vector2(354.2, 663.0), Vector2(342.6, 690.4), Vector2(339.9, 700.5)]
const PANELES_AM := [Vector2(310.6, 642.75), Vector2(320.0, 645.65)]
const SOLAR_E := [Vector2(335.4, 640.6), Vector2(350.0, 645.3), Vector2(359.0, 648.4), Vector2(357.6, 653.6), Vector2(353.2, 662.8), Vector2(341.6, 690.2), Vector2(338.6, 699.4), Vector2(317.9, 691.8), Vector2(324.0, 673.9)]
const SOLAR_O := [Vector2(299.2, 639.7), Vector2(310.4, 643.6), Vector2(319.2, 646.6), Vector2(320.0, 647.8), Vector2(311.3, 672.7), Vector2(310.4, 675.5), Vector2(299.2, 672.0), Vector2(295.0, 672.5), Vector2(288.2, 669.9), Vector2(296.1, 646.0)]
const SENDA_AM := [Vector2(296.8, 645.4), Vector2(304.0, 652.6), Vector2(309.4, 659.8), Vector2(314.6, 664.4)]
const CUADROS := [[Vector2(334.6, 646.6), Vector2(-0.95, -0.33)], [Vector2(329.6, 659.6), Vector2(-0.95, -0.33)], [Vector2(320.4, 687.0), Vector2(-0.95, -0.33)], [Vector2(315.6, 658.2), Vector2(0.95, 0.33)], [Vector2(318.6, 648.4), Vector2(0.95, 0.33)]]
const APEROS := [[Vector2(355.2, 650.6), 0.4, 0x6b4a34], [Vector2(353.6, 653.8), 1.1, 0x7b4b30], [Vector2(346.9, 668.4), 2.0, 0xa8382c]]
const FAROLAS_AM := [[18.5, 5.1], [43.5, 5.1]]             # [metres down the street, out to the west]: the lamps stand on that side alone

## the spot `s` metres down the street and `w` out to its west (east: less than nought)
static func am(s: float, w: float) -> Vector2:
	var left := s
	for i in 2:
		var a: Vector2 = EJE_AM[i]
		var b: Vector2 = EJE_AM[i + 1]
		var ln := a.distance_to(b)
		if left <= ln or i == 1:
			var u := (b - a) / ln
			return a + u * left + Vector2(-u.y, u.x) * w
		left -= ln
	return Vector2.ZERO

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_AM:
		var place = load("res://scripts/solares_amar.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "SolaresAmar_" + which
	what = "the plots of the Calle del Amarguillo, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["bloque"] = _glow(_blocks(Color(1.42, 1.32, 1.14)), 0.14)
	_mats["panel"] = Tex.mat("painted_plaster_wall", Color(0.98, 0.98, 0.95))
	_mats["arcen"] = W._tmat(0xb89c72, "tierra", 1.6)            # (the slope of its edge, ortega.gd _talud)
	_mats["senda"] = W._tmat(0xcdb48c, "tierra", 1.6)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["broza"] = W._tmat(0x8c7c66, "leaf", 1.2)
	_mats["mata_verde"] = W._tmat(0x64793f, "leaf", 1.2)
	lane = [[EJE_AM[0], EJE_AM[1], 3.75], [EJE_AM[1], EJE_AM[2], 3.75]]
	W.street_plots.append({"id": "solares_amar_" + parte, "cleared": ccw((SOLAR_E if parte == "este" else SOLAR_O).duplicate())})      # (matojos.gd: no dry plants on it, their own grass instead)
	call("_obra_" + parte)
	home()
	_commit()
	for f: Array in (FAROLAS_AM if parte == "oeste" else []):
		var p := am(f[0], f[1])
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
func _cuadro(p: Vector2, to: Vector2) -> void:
	var side := Vector2(to.y, -to.x)
	face(p - side * 0.36, p + side * 0.36)
	var y := _h(p)
	box(-0.02, y - 0.4, -0.32, 0.76, 0.72, 0.36, "hormigon")
	box(0.0, y + 0.32, -0.3, 0.72, 0.62, 0.3, 0xdad8d0)
	for x: float in [0.1, 0.31, 0.52]:
		box(x, y + 0.6, 0.0, 0.11, 0.13, 0.008, 0xb89a4a)
	box(-0.04, y + 0.94, -0.33, 0.8, 0.05, 0.36, 0xc6c4bb)
	home()
	solid(Vector3(p.x, y + 0.4, p.y) - Vector3(to.x, 0, to.y) * 0.14, Vector3(0.76, 1.2, 0.36), atan2(-side.y, side.x))
	feet.append(p)

func _mata_am(p: Vector2, r: float, key: String) -> void:
	home()
	var o := MapData.at(p)
	ball(o + Vector3(0, r * 0.75, 0), r, key, 1.0, 7, 4)
	ball(o + Vector3(r * 0.55, r * 0.5, -r * 0.4), r * 0.7, key, 0.9, 6, 4)

## a plough lying by the wall: a frame, its curved tines, the hitch
func _apero(p: Vector2, turn: float, hex: int) -> void:
	home()
	var u := Vector2(cos(turn), sin(turn))
	var v := Vector2(-u.y, u.x)
	for k: float in [-0.45, 0.45]:
		bar(MapData.at(p - u * 1.1 + v * k, 0.62), MapData.at(p + u * 1.1 + v * k, 0.62), 0.09, 0.09, hex)
	for i in 5:
		var q := p + u * (-1.0 + i * 0.5)
		bar(MapData.at(q - v * 0.45, 0.62), MapData.at(q + v * 0.45, 0.62), 0.06, 0.06, hex)
		bar(MapData.at(q + v * 0.45, 0.62), MapData.at(q + v * 0.68, 0.34), 0.05, 0.05, hex)
		bar(MapData.at(q + v * 0.68, 0.34), MapData.at(q + v * 0.5, 0.0), 0.05, 0.05, 0x4c4038)
	for k: float in [-0.35, 0.35]:
		bar(MapData.at(p + u * k - v * 0.45, 0.62), MapData.at(p - v * 0.62, 1.15), 0.06, 0.06, hex)
	solid(MapData.at(p, 0.5), Vector3(2.3, 1.1, 1.2), -turn)

## the white tank on its two wheels, with its drawbar
func _cuba(p: Vector2, turn: float) -> void:
	home()
	var o := MapData.at(p)
	_xf = Transform3D(Basis(Vector3.UP, -turn), o)
	var hull := Basis(Vector3.BACK, PI / 2.0)
	var stand := _xf
	_xf = stand * Transform3D(hull, Vector3(1.25, 1.12, 0.0))
	drum(Vector3.ZERO, 0.62, 0.62, 2.5, 0xe6e5df, 14)
	_xf = stand * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 0.42, -0.72))
	drum(Vector3.ZERO, 0.42, 0.42, 0.2, 0x2a2a2c, 12)
	_xf = stand * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 0.42, 0.52))
	drum(Vector3.ZERO, 0.42, 0.42, 0.2, 0x2a2a2c, 12)
	_xf = stand
	box(-1.2, 0.42, -0.4, 2.4, 0.1, 0.8, 0x6d7074)
	bar(Vector3(1.2, 0.46, 0.0), Vector3(2.3, 0.3, 0.0), 0.08, 0.08, 0x6d7074)
	bar(Vector3(2.15, 0.32, 0.0), Vector3(2.15, 0.0, 0.0), 0.05, 0.05, 0x6d7074)
	box(-0.2, 1.7, -0.2, 0.4, 0.12, 0.4, 0xc9c8c2)
	home()
	solid(o + Vector3.UP * 0.9, Vector3(2.6, 1.8, 1.5), -turn)

# ---------------- the plot of the ploughs ----------------
func _obra_este() -> void:
	_pared(FONDO_N[0], FONDO_N[1], 2.2, "hormigon", 0xb4b0a7, 0.2)
	for i in 2:
		_pared(FONDO_E[i], FONDO_E[i + 1], 2.0, "bloque", 0xcfc4ac, 0.2)
	trees_put.append([353.8, 658.4, 0, 1.55, 0.8])
	for q: Array in APEROS:
		_apero(q[0], q[1], q[2])
	_cuba(Vector2(349.6, 662.4), 1.25)
	# the green skip-bin by the wall
	_xf = Transform3D(Basis(Vector3.UP, 1.17), MapData.at(Vector2(345.4, 675.6), 0.0))
	box(-0.9, 0.0, -0.45, 1.8, 0.95, 0.9, 0x2f6b45)
	box(-0.96, 0.95, -0.51, 1.92, 0.08, 1.02, 0x275a3a)
	home()
	solid(MapData.at(Vector2(345.4, 675.6), 0.5), Vector3(1.9, 1.1, 1.0), 1.17)
	_monton_s(Vector2(339.4, 660.6), 1.5, 0.45, "escombro")
	_mata_am(Vector2(338.0, 662.2), 0.7, "broza")
	_mata_am(Vector2(340.8, 659.0), 0.6, "broza")
	for i in 3:
		_cuadro(CUADROS[i][0], CUADROS[i][1])
	_prado(SOLAR_E.duplicate(), 300, 7301, 0.12, 0.4, 0.75)
	# the scrub along the street, tall and green, and the bare way in by the house
	_prado([am(22.0, -6.4), am(22.0, -13.6), am(46.0, -12.4), am(46.0, -6.4)], 260, 7302, 0.5, 1.05, 0.95)
	_prado([am(13.0, -7.4), am(13.0, -10.4), am(20.0, -11.0), am(20.0, -6.6)], 60, 7303, 0.5, 1.0, 0.95)
	for q: Array in [[am(17.4, -8.6), 0.85], [am(29.0, -9.4), 0.7], [am(38.6, -8.4), 0.75], [am(58.0, -9.0), 0.7]]:
		_mata_am(q[0], q[1], "mata_verde")

# ---------------- the green plot ----------------
func _obra_oeste() -> void:
	_pared(PANELES_AM[0], PANELES_AM[1], 3.1, "panel", 0xc9c8c2, 0.2)
	var ln := face(PANELES_AM[0], PANELES_AM[1])
	var y := _span(PANELES_AM[0], PANELES_AM[1])
	for x: float in [0.0, ln / 2.0 - 0.08, ln - 0.16]:
		box(x, y.x - 0.3, 0.0, 0.16, y.y - y.x + 3.42, 0.035, 0xb7b6b0)
	home()
	# the path worn across, and grass on both sides of it, never on it
	var left: Array = []
	var right: Array = []
	for i in SENDA_AM.size():
		var u: Vector2 = ((SENDA_AM[mini(i + 1, SENDA_AM.size() - 1)] as Vector2) - SENDA_AM[maxi(i - 1, 0)]).normalized()
		left.append((SENDA_AM[i] as Vector2) + Vector2(u.y, -u.x) * 0.6)
		right.push_front((SENDA_AM[i] as Vector2) - Vector2(u.y, -u.x) * 0.6)
	_plancha(left + right, "senda", 0.02, "senda_amar")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7311
	var ring := PackedVector2Array(SOLAR_O)
	var box_o := Rect2(ring[0], Vector2.ZERO)
	for p: Vector2 in ring:
		box_o = box_o.expand(p)
	var n := 0
	for i in 3600:
		if n >= 900:
			break
		var p := box_o.position + Vector2(rng.randf(), rng.randf()) * box_o.size
		if not Geometry2D.is_point_in_polygon(p, ring) or _senda_dist(p) < 1.1:
			continue
		_tuft(p, rng.randf_range(0.2, 0.55) if _senda_dist(p) < 2.2 else rng.randf_range(0.35, 0.95), rng)
		n += 1
	for q: Array in [[307.4, 643.9, 1.05, "mata_verde"], [303.6, 642.6, 0.7, "mata_verde"], [316.4, 652.6, 0.75, "broza"], [309.0, 671.6, 1.0, "mata_verde"], [304.8, 670.8, 0.85, "mata_verde"], [292.6, 662.4, 0.75, "broza"]]:
		_mata_am(Vector2(q[0], q[1]), q[2], q[3])
	_monton_s(Vector2(294.6, 656.2), 0.95, 0.4, "escombro")
	for i in range(3, 5):
		_cuadro(CUADROS[i][0], CUADROS[i][1])

static func _senda_dist(p: Vector2) -> float:
	var best := INF
	for i in SENDA_AM.size() - 1:
		best = minf(best, Geometry2D.get_closest_point_to_segment(p, SENDA_AM[i], SENDA_AM[i + 1]).distance_to(p))
	return best
