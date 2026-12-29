extends "res://scripts/juan_buen.gd"
## The Calle de San Rafael by Fray Petronilo Cobo and the Clavel (third tour with Street View, second place; the user,
## 28 Dec 2026: «Sigue con San Rafael mientras esperas el turno»). The map had open plots here; the real ones are walled.
## From Street View (November 2024), Catastro and the aerial picture:
##   placas   the big plot between the three streets: a wall of concrete panels between posts, dry grass inside, the row of
##            bins with the glass igloo on the Clavel, the yield sign
##   sur      San Rafael, south: the grey garage, the low store and its gate, the block wall with trees behind; the red
##            brick wall with its sheet gate; the green gate of Fray Petronilo Cobo
##   oeste    Fray Petronilo Cobo, west: the yard of grey blocks round the corner, its rusted green gate; the rendered
##            wall with the green screen on the Clavel
## The long walls keep the pavement the map has; the short ones stand in line with the houses on both sides.

const PARTES_SR := ["placas", "sur", "oeste"]
const EJES := [[Vector2(474.1, -75.1), Vector2(586.5, -51.3)], [Vector2(586.5, -51.3), Vector2(653.3, -36.4)], [Vector2(564.8, 5.0), Vector2(586.5, -51.3)], [Vector2(586.5, -51.3), Vector2(601.3, -93.1)], [Vector2(558.2, -105.7), Vector2(601.3, -93.1)], [Vector2(601.3, -93.1), Vector2(639.4, -81.9)], [Vector2(639.4, -81.9), Vector2(661.1, -76.5)]]
# the plot of the panels, 1.2 m off the asphalt: San Rafael | Fray Petronilo | Clavel, and the houses' corners it ends at
const PL := [Vector2(631.5, -46.32), Vector2(593.03, -54.91), Vector2(604.4, -87.03), Vector2(638.1, -77.12), Vector2(640.68, -76.45)]
const HUECO := [Vector2(636.17, -61.36), Vector2(635.04, -57.69)]                    # the gap between the two houses in the east
const SUR := [Vector2(620.73, -39.76), Vector2(597.22, -45.31)]                      # rafael_68a to rafael_fp28b
const ROJA := [Vector2(646.46, -33.7), Vector2(637.53, -35.84)]                      # rafael_68 to rafael_68a
const VERDE := [Vector2(583.42, -34.62), Vector2(581.45, -29.7)]                     # rafael_fp28b to fpc_26
const OE := [Vector2(565.19, -60.87), Vector2(583.28, -57.04), Vector2(590.4, -77.16)]
const CLAVEL := [Vector2(582.62, -94.13), Vector2(573.32, -96.98)]                   # clavel_fp31a to clavel_72
const ALTO_PL := 2.4

var bins := 0

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_SR:
		var place = load("res://scripts/san_rafael.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `t` metres along from a towards b
static func pt(l: Array, t: float) -> Vector2:
	return (l[0] as Vector2) + ((l[1] as Vector2) - l[0]).normalized() * t
## the same, moved `d` out of the wall (to the side it is seen from)
static func fuera(l: Array, t: float, d: float) -> Vector2:
	var u: Vector2 = ((l[1] as Vector2) - l[0]).normalized()
	return pt(l, t) + Vector2(-u.y, u.x) * d

static func faroles(which: String) -> Array:
	match which:
		"sur":
			return [fuera(SUR, 2.4, -0.5)]
		"oeste":
			return [fuera([OE[1], OE[2]], 19.7, 0.16), fuera([OE[0], OE[1]], 17.6, 0.2), fuera(CLAVEL, 0.3, 0.2)]
	return []

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "SanRafael_" + which
	what = "the Calle de San Rafael, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["placa"] = Tex.mat("painted_plaster_wall", Color(1.16, 1.03, 0.82))
	_mats["placa_sucia"] = Tex.mat("painted_plaster_wall", Color(0.9, 0.79, 0.63))
	_mats["poste"] = Tex.mat("painted_plaster_wall", Color(0.94, 0.82, 0.66))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.92, 0.84, 0.71))
	_mats["revoco_bajo"] = Tex.mat("painted_plaster_wall", Color(0.76, 0.69, 0.58))
	_mats["rosado"] = Tex.mat("painted_plaster_wall", Color(0.93, 0.83, 0.75))
	_mats["bloque"] = _glow(_blocks(Color(0.88, 0.86, 0.82)), 0.06)
	_mats["bloque_claro"] = _glow(_blocks(Color(1.02, 0.98, 0.9)), 0.08)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.8, 0.68) if tints else Color.WHITE)
	lane = []
	for e: Array in EJES:
		lane.append([e[0], e[1], 3.75])
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in faroles(parte):
		_lamp(p)
		home()
		_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

# ---------------- pieces ----------------
## a wall of concrete panels, three to a bay, between H posts: every bay level, stepping down with the street
func _placas_sr(a: Vector2, b: Vector2, seed_n: int, bay := 4.9) -> void:
	pieces += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var n := maxi(1, roundi(a.distance_to(b) / bay))
	var tops: Array[float] = []
	for i in n:
		var y := _span(a.lerp(b, float(i) / n), a.lerp(b, float(i + 1) / n))
		tops.append((y.x + y.y) / 2.0 + ALTO_PL)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y0 := _span(p, q).x - 0.4
		var top: float = tops[i]
		for back: bool in [false, true]:
			var run := face(q, p) if back else face(p, q)
			var z := 0.12 if back else 0.0
			_piel(0.0, run, y0, top, z, "placa", 2.2)
			if back:
				continue
			for k in [1, 2]:                       # the joints between the panels, and what the rain leaves under them
				box(0.1, top - ALTO_PL / 3.0 * k - 0.012, 0.0, run - 0.2, 0.024, 0.012, 0x9a907c)
			_piel(0.1, run - 0.1, top - 0.07, top, 0.012, "placa_sucia", 1.7)
			var x := 0.2                           # (thin runs of dirt down from the top)
			while x < run - 0.3:
				_piel(x, x + rng.randf_range(0.04, 0.11), top - rng.randf_range(0.15, 0.62), top - 0.07, 0.012, "placa_sucia", 1.7)
				x += rng.randf_range(0.14, 0.42)
		face(p, q)
		box(0.0, top, -0.13, p.distance_to(q), 0.03, 0.14, 0xb3a88f)
		solid(_xf * Vector3(p.distance_to(q) / 2.0, (y0 + top) / 2.0, -0.06), Vector3(p.distance_to(q) + 0.02, top - y0, 0.14), _xf.basis.get_euler().y)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		face(p, p + (b - a).normalized())
		var top := maxf(tops[maxi(0, i - 1)], tops[mini(i, n - 1)]) + 0.05
		box(-0.1, _h(p) - 0.4, -0.18, 0.2, top - _h(p) + 0.4, 0.24, "poste")
	home()
	runs.append([a, b])

## a drawing in black spray that says nothing: strokes from point to point (x from a, y over the ground)
func _garabato(a: Vector2, b: Vector2, x: float, lines: Array) -> void:
	face(a, b)
	var y := _h(pt([a, b], x))
	for l: Array in lines:
		for i in range(1, l.size()):
			var p: Vector2 = l[i - 1]
			var q: Vector2 = l[i]
			bar(Vector3(x + p.x, y + p.y, 0.012), Vector3(x + q.x, y + q.y, 0.012), 0.035, 0.012, 0x2b2b2f)
	home()

## the green igloo for glass
func _iglu(p: Vector2, front: Vector2) -> void:
	pieces += 1
	home()
	var y := _h(p)
	drum(Vector3(p.x, y - 0.05, p.y), 0.72, 0.69, 0.75, 0x2f8a63, 16)
	ball(Vector3(p.x, y + 0.68, p.y), 0.695, 0x2f8a63, 1.18, 16, 8)
	drum(Vector3(p.x, y + 0.66, p.y), 0.725, 0.725, 0.05, 0x26704f, 16)
	drum(Vector3(p.x, y + 1.46, p.y), 0.05, 0.05, 0.12, 0x5d6365, 6)
	var f := (front - p).normalized()
	face(p + f * 0.69 + Vector2(f.y, -f.x) * -0.5, p + f * 0.69 + Vector2(f.y, -f.x) * 0.5)
	var g := _xf.basis.z.dot(Vector3(f.x, 0, f.y))
	if g < 0.0:
		face(p + f * 0.69 + Vector2(f.y, -f.x) * 0.5, p + f * 0.69 + Vector2(f.y, -f.x) * -0.5)
	box(0.3, y + 0.2, -0.02, 0.4, 0.5, 0.05, 0xe9e7d8)
	home()
	for k in 2:                              # the two round mouths
		var s := 1.0 if k == 0 else -1.0
		ball(Vector3(p.x + f.x * 0.45 - f.y * 0.2 * s, y + 1.13, p.y + f.y * 0.45 + f.x * 0.2 * s), 0.13, 0x20242a, 1.0, 8, 5)
	solid(Vector3(p.x, y + 0.75, p.y), Vector3(1.25, 1.6, 1.25))

## a low building behind its front: render, a sheet roof falling to the back
func _cobertizo(a: Vector2, b: Vector2, deep: float, front: float, back: float, key: String) -> void:
	var u := (b - a).normalized()
	var into := -Vector2(-u.y, u.x) * deep
	_pared(a, b, front, key, 0x9b9488)
	_pared(b + into, a + into, back, key, 0x9b9488)
	for q: Array in [[a + into, a], [b, b + into]]:
		_pared(q[0], q[1], back, key, 0x9b9488)
		var p0: Vector2 = q[0]
		var p1: Vector2 = q[1]
		var hi := p1 if p1.is_equal_approx(a) or p1.is_equal_approx(b) else p0
		var ln := face(p0, p1)
		var x := ln if hi == p1 else 0.0
		var g := _h(hi)
		tri(Vector3(0, _h(p0) + back, 0), Vector3(ln, _h(p1) + back, 0), Vector3(x, g + front, 0), key, Vector3(0, 0, 1))
	home()
	var o := -into.normalized() * 0.22
	var l: Array = [MapData.at(a - u * 0.15 + o, front + 0.13), MapData.at(b + u * 0.15 + o, front + 0.13), MapData.at(b + u * 0.15 + into, back + 0.13), MapData.at(a - u * 0.15 + into, back + 0.13)]
	var uv := [Vector2(0, 0), Vector2(a.distance_to(b), 0), Vector2(a.distance_to(b), deep), Vector2(0, deep)]
	quad(l[0], l[1], l[2], l[3], "fibro", Vector3.UP, uv)
	quad(l[0] - Vector3.UP * 0.04, l[1] - Vector3.UP * 0.04, l[2] - Vector3.UP * 0.04, l[3] - Vector3.UP * 0.04, 0x8d8b86, Vector3.DOWN)
	bar(l[0] - Vector3.UP * 0.02, l[1] - Vector3.UP * 0.02, 0.05, 0.05, 0x9c9a94)

# ---------------- the plot of the panels ----------------
func _suelo_placas() -> void:
	home()
	_no_furniture(ccw([PL[0], PL[1], PL[2], PL[3], PL[4], HUECO[0], HUECO[1]]))

func _obra_placas() -> void:
	_placas_sr(PL[1], PL[0], 3001)
	_placas_sr(PL[2], PL[1], 3002)
	_placas_sr(PL[3], PL[2], 3003)
	_placas_sr(PL[4], PL[3], 3004)
	_tapia(HUECO[0], HUECO[1], 2.6, false, "bloque", 4.0)
	runs.append([HUECO[0], HUECO[1]])
	# the drawings on the Clavel's side and one on San Rafael
	_garabato(PL[3], PL[2], 5.6, [[Vector2(0, 1.2), Vector2(0.1, 1.55), Vector2(0.35, 1.6), Vector2(0.4, 1.3), Vector2(0.15, 1.15)], [Vector2(0.5, 1.15), Vector2(0.7, 1.6), Vector2(0.9, 1.15), Vector2(0.6, 1.33)]])
	_garabato(PL[3], PL[2], 12.4, [[Vector2(0, 1.3), Vector2(0.3, 1.75), Vector2(0.35, 1.3), Vector2(0.65, 1.7), Vector2(0.75, 1.25), Vector2(1.2, 1.4)]])
	_garabato(PL[3], PL[2], 20.3, [[Vector2(0, 1.35), Vector2(0.25, 1.62), Vector2(0.6, 1.62), Vector2(0.8, 1.35), Vector2(0, 1.35)], [Vector2(0.2, 1.33), Vector2(0.2, 1.22)], [Vector2(0.6, 1.33), Vector2(0.6, 1.22)]])
	_garabato(PL[1], PL[0], 13.0, [[Vector2(0, 0.9), Vector2(0.2, 1.4), Vector2(0.45, 1.5), Vector2(0.55, 1.1), Vector2(0.3, 0.8), Vector2(0.7, 0.75)], [Vector2(0.1, 1.1), Vector2(0.6, 1.25)]])
	# the bins, east to west: brown, blue, the igloo, yellow, green
	for q: Array in [[8.6, 0], [10.7, 2], [16.4, 1], [18.7, 3]]:
		var at := fuera([PL[3], PL[2]], q[0], 0.82)
		_bin(at, fuera([PL[3], PL[2]], q[0], 4.0), q[1])
		bins += 1
	_iglu(fuera([PL[3], PL[2]], 13.6, 0.85), fuera([PL[3], PL[2]], 13.6, 4.0))
	_ceda(fuera([PL[1], PL[0]], 1.9, 0.75), 1.35)
	_prado([Vector2(594.2, -55.6), Vector2(630.6, -47.4), Vector2(639.6, -76.0), Vector2(604.8, -86.0)], 260, 3005, 0.2, 0.55, 0.35)
	_matas([[fuera([PL[1], PL[0]], 0.5, 0.1), fuera([PL[1], PL[0]], 38.0, 0.1), 2.6], [fuera([PL[2], PL[1]], 0.5, 0.1), fuera([PL[2], PL[1]], 33.0, 0.1), 3.4], [fuera([PL[3], PL[2]], 0.5, 0.1), fuera([PL[3], PL[2]], 33.0, 0.1), 3.0]], 3006)

# ---------------- San Rafael, south ----------------
func _suelo_sur() -> void:
	_suelo([VERDE[0], VERDE[1], VERDE[1] + Vector2(4.6, 1.2), VERDE[0] + Vector2(4.6, 1.2)], "cemento_viejo", 0.03, "verde")
	_no_furniture(ccw([SUR[0], SUR[1], Vector2(594.2, -32.16), Vector2(600.0, -26.4), Vector2(616.4, -23.3), Vector2(617.7, -28.4)]))

func _obra_sur() -> void:
	var ln: float = SUR[0].distance_to(SUR[1])
	# the block wall, then the low store with its gate, then the grey garage against the brick house
	_tapia(pt(SUR, 0.02), pt(SUR, 12.4), 2.3, false, "bloque", 6.2)
	runs.append([pt(SUR, 0.02), pt(SUR, 12.4)])
	var into := fuera(SUR, 0.0, -1.0) - pt(SUR, 0.0)
	_pared(pt(SUR, 12.4), pt(SUR, 13.1), 2.75, "revoco", 0x9b9488)
	_pared(pt(SUR, 15.9), pt(SUR, 19.0), 2.75, "revoco", 0x9b9488)
	_portalon(pt(SUR, 13.1), pt(SUR, 15.9), 2.45, 0x8d9396, 0x6c7174, 0.0, 0.08)
	face(pt(SUR, 13.1), pt(SUR, 15.9))
	var y := _span(pt(SUR, 13.1), pt(SUR, 15.9))
	box(-0.05, y.x + 2.45, -0.24, 2.9, y.y - y.x + 0.37, 0.26, 0xb9b2a4)
	home()
	_cobertizo(pt(SUR, 19.0), pt(SUR, ln - 0.03), 5.6, 3.45, 2.8, "revoco")
	_cinta(pt(SUR, 15.9), pt(SUR, 19.0), -0.4, 0.45, 0.02, "revoco_bajo")
	_cinta(pt(SUR, 19.0), pt(SUR, ln - 0.03), -0.4, 0.55, 0.02, "revoco_bajo")
	# the store's roof, over its two bits of wall
	var a := pt(SUR, 12.35)
	var b := pt(SUR, 18.95)
	var l: Array = [MapData.at(a - into * 0.2, 2.98), MapData.at(b - into * 0.2, 2.98), MapData.at(b + into * 4.4, 2.55), MapData.at(a + into * 4.4, 2.55)]
	quad(l[0], l[1], l[2], l[3], "fibro", Vector3.UP, [Vector2(0, 0), Vector2(6.6, 0), Vector2(6.6, 4.6), Vector2(0, 4.6)])
	quad(l[0] - Vector3.UP * 0.04, l[1] - Vector3.UP * 0.04, l[2] - Vector3.UP * 0.04, l[3] - Vector3.UP * 0.04, 0x8d8b86, Vector3.DOWN)
	_pared(b + into * 4.3, a + into * 4.3, 2.42, "revoco", 0x9b9488)
	_pared(a + into * 4.3, a + into * 0.24, 2.42, "revoco", 0x9b9488)
	# the black cable along the blocks
	var prev := MapData.at(fuera(SUR, 0.1, 0.13), 1.95)
	for k in range(1, 13):
		var next := MapData.at(fuera(SUR, k * 1.03, 0.13), 1.95 - 0.13 * absf(sin(k * 1.1)))
		bar(prev, next, 0.03, 0.03, 0x232326)
		prev = next
	# the yard behind: its trees show over the wall
	for q: Array in [[611.0, -36.6, 0.85, 0.4], [615.2, -33.6, 0.95, 1.9], [607.6, -31.0, 0.8, 2.7], [602.2, -31.8, 0.75, 4.0]]:
		trees_put.append([q[0], q[1], 0, q[2], q[3]])
	_prado([Vector2(598.0, -36.6), Vector2(617.4, -36.4), Vector2(615.6, -25.0), Vector2(600.0, -27.6)], 90, 3012, 0.2, 0.6, 0.7)
	# the red brick wall and its gate under a concrete lintel
	_pared(ROJA[0], pt(ROJA, 4.95), 2.75, "ladrillo_tapia", 0xa5634a)
	_pared(pt(ROJA, 8.05), ROJA[1], 2.75, "ladrillo_tapia", 0xa5634a)
	_portalon(pt(ROJA, 4.95), pt(ROJA, 8.05), 2.5, 0xa9afb1, 0x7d8385, 0.0, 0.08)
	face(pt(ROJA, 4.6), pt(ROJA, 8.45))
	y = _span(pt(ROJA, 4.6), pt(ROJA, 8.45))
	box(0.0, y.x + 2.5, -0.23, 3.85, y.y - y.x + 0.17, 0.26, 0xbdb7aa)
	home()
	face(ROJA[0], ROJA[1])
	box(2.6, _h(pt(ROJA, 2.8)) + 0.45, 0.0, 0.42, 0.3, 0.014, 0xc9c6bd)
	home()
	# the green gate on Fray Petronilo Cobo, between two blue-grey piers
	var v1: float = VERDE[0].distance_to(VERDE[1])
	_pilar(pt(VERDE, 0.03), VERDE[1], 0.75, 2.55, 0.45, 0x8b93a3, 0x7b8393)
	_pilar(pt(VERDE, v1 - 0.63), VERDE[1], 0.6, 2.7, 0.45, 0x8b93a3, 0x7b8393)
	_portalon(pt(VERDE, 0.78), pt(VERDE, v1 - 0.63), 2.4, 0x2c6b33, 0x28602e, 0.0, 0.12)
	_matas([[fuera(ROJA, 0.3, 0.12), fuera(ROJA, 8.6, 0.12), 0.45], [fuera(SUR, 0.4, 0.12), fuera(SUR, 12.2, 0.12), 1.6]], 3013)

# ---------------- Fray Petronilo Cobo, west ----------------
func _suelo_oeste() -> void:
	home()
	_no_furniture(ccw([OE[0], OE[1], OE[2], Vector2(578.6, -80.8), Vector2(566.9, -68.0)]))
	_no_furniture(ccw([CLAVEL[0], CLAVEL[1], Vector2(571.0, -88.0), Vector2(580.4, -86.6)]))

func _obra_oeste() -> void:
	var sr := [OE[0], OE[1]]
	var fp := [OE[1], OE[2]]
	var l0: float = OE[0].distance_to(OE[1])
	var l1: float = OE[1].distance_to(OE[2])
	_tapia(pt(sr, 0.05), pt(sr, l0 + 0.1), 2.4, false, "bloque", 6.2)
	_tapia(pt(fp, 0.0), pt(fp, 13.3), 2.25, false, "bloque_claro", 6.6)
	runs.append([pt(sr, 0.05), pt(sr, l0)])
	runs.append([pt(fp, 0.12), pt(fp, 13.3)])
	# the gate: eaten green paint, more rust than green, between two rendered piers and under a lintel
	_pilar(pt(fp, 13.3), OE[2], 0.55, 2.6, 0.34, "revoco", 0xa79f92)
	_pilar(pt(fp, 18.1), OE[2], 0.55, 2.6, 0.34, "revoco", 0xa79f92)
	var g0 := pt(fp, 13.85)
	var g1 := pt(fp, 18.1)
	_portalon(g0, g1, 2.45, 0x6f4029, 0x5d4530, 0.0, 0.06)
	face(g0, g1)
	var y := _span(g0, g1)
	box(-0.55, y.x + 2.62, -0.28, 5.35, y.y - y.x + 0.14, 0.34, 0xaaa294)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3021
	for i in 46:                             # (what is left of the green paint hangs in streaks from the top)
		var x := 0.2 + i * 0.084
		var tall := rng.randf_range(0.35, 2.15) * lerpf(1.0, 0.62, absf(x / 4.25 - 0.55) * 1.6)
		box(x, y.y + 2.36 - tall, -0.02, rng.randf_range(0.045, 0.078), tall, 0.045, 0x66703a if i % 4 else 0x747c46)
	home()
	_tapia(pt(fp, 18.65), pt(fp, 20.3), 2.25, false, "bloque_claro", 6.0)
	_pared(pt(fp, 20.3), pt(fp, l1 + 0.02), 2.25, "ladrillo_tapia", 0xa5634a)
	runs.append([pt(fp, 18.65), pt(fp, 20.3)])
	for q: Array in [[582.6, -66.5, 0.95, 0.3], [585.0, -72.6, 0.8, 1.4], [575.4, -64.0, 0.8, 2.6], [580.8, -61.4, 0.7, 3.7]]:
		trees_put.append([q[0], q[1], 0, q[2], q[3]])
	_prado([Vector2(568.4, -61.6), Vector2(582.6, -58.4), Vector2(588.6, -75.8), Vector2(578.0, -79.0)], 120, 3022, 0.25, 0.65, 0.8)
	# the rendered wall on the Clavel, the green screen over it
	_pared(CLAVEL[0], CLAVEL[1], 2.45, "rosado", 0xb9ada0)
	_cinta(CLAVEL[0], CLAVEL[1], -0.4, 0.3, 0.02, "revoco_bajo")
	var ln: float = CLAVEL[0].distance_to(CLAVEL[1])
	_cinta(CLAVEL[0], CLAVEL[1], 2.6, 3.4, -0.1, 0x35564a)
	_cinta(CLAVEL[0], CLAVEL[1], 2.6, 3.4, -0.13, 0x35564a, true)
	for h: float in [2.58, 2.86, 3.13, 3.4]:
		_cinta(CLAVEL[0], CLAVEL[1], h - 0.02, h + 0.02, -0.085, 0x24403a)
	home()
	for i in 6:
		var p := pt(CLAVEL, clampf(ln * i / 5.0, 0.06, ln - 0.06))
		var q := p - (fuera(CLAVEL, 0.0, 0.17) - pt(CLAVEL, 0.0))
		bar(MapData.at(q, 2.4), MapData.at(q, 3.45), 0.05, 0.05, 0x24403a)
	prev_cable(CLAVEL, 2.2, 3023)
	_matas([[fuera(fp, 0.4, 0.12), fuera(fp, 13.0, 0.12), 2.2], [fuera(sr, 0.6, 0.12), fuera(sr, 18.0, 0.12), 1.9]], 3024)

## a cable stapled along a wall
func prev_cable(l: Array, h: float, seed_n: int) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var ln: float = (l[0] as Vector2).distance_to(l[1])
	var n := maxi(2, roundi(ln / 1.4))
	var prev := MapData.at(fuera(l, 0.05, 0.045), h)
	for i in range(1, n + 1):
		var next := MapData.at(fuera(l, (ln - 0.1) * i / n + 0.05, 0.045), h - rng.randf_range(0.0, 0.06))
		bar(prev, next, 0.03, 0.03, 0x232326)
		prev = next
