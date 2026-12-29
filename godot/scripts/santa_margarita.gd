extends "res://scripts/ortega.gd"
## The Calle de Santa Margarita, before the row of three-storey houses, and the bare ground at its end (fourth tour with
## Street View, the eighth place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras Sistemas suelta Godot»). The
## map had the houses standing in open field. From Street View (November 2024) and today's aerial:
##   jardines    the pavement, the drives of concrete and the gardens between them: purple plums, a tall cypress, an olive,
##               borders of stones, the black shelter with its cars, the four tall lamps
##   vallas      what shuts the houses' front yards: brick posts and rails, gates, the two garages that stand forward
##   descampado  the gravel where they park, the lane on to the Camino Viejo de Tembleque, the paths across the field
## The houses are casas_calles.gd's (mar_*, hum_42, cer_37), and none is moved.
## Everything is told in [t, d]: metres down the street from its west end, metres out from its middle to the north.

const PARTES_SM := ["jardines", "vallas", "descampado"]
const CERO := Vector2(-104.5, -732.8)
const RUMBO := Vector2(0.9675, 0.2529)
const BORDE_SM := 3.78                                 # where the asphalt ends
const LOSAS_D := 5.0                                   # the pavement's back
const FONDO_SM := 9.5                                  # the gardens' back
const VALLA_D := 12.35                                 # the yards' fence
const LARGO_SM := [23.2, 80.2]
## [from, to, grass colour key]: the drives are what is left between them
const JARDINES := [[17.3, 23.2, "hojarasca"], [29.0, 36.5, "cesped_sm"], [42.2, 47.9, "tierra_jardin"], [56.6, 63.2, "cesped_sm"], [69.2, 80.2, "cesped_sm"]]
const ENTRADAS := [[23.2, 29.0], [36.5, 42.2], [47.9, 56.6], [63.2, 69.2]]
## the purple plums: [t, d, how wide the crown is, how tall]
const CIRUELOS := [[70.8, 6.1, 4.3, 4.6], [78.2, 6.3, 4.4, 4.7], [72.4, 8.6, 2.2, 3.0], [61.2, 7.7, 3.4, 3.9], [57.7, 6.6, 2.6, 3.3], [43.3, 8.5, 3.2, 3.8], [30.4, 6.5, 4.2, 4.5], [31.6, 8.9, 2.8, 3.7], [35.4, 8.7, 2.6, 3.5]]
const FAROLAS_SM := [[21.5, 5.35], [42.75, 5.35], [59.5, 5.35], [75.3, 5.35]]
const TECHO := [48.3, 56.5, 5.5, 10.7]                 # the shelter: from, to, front, back
const CASAS_V := [18.9, 25.3, 31.7, 38.0, 44.5, 50.9, 57.2]     # the party walls of the row, along the street
const PARKING := [[-11.02, -3.42], [-11.02, -7.25], [-9.05, -7.25], [-9.05, -2.9], [-8.5, -1.2], [-7.5, -0.1], [-6.2, 0.75], [-4.0, 1.85], [-1.5, 2.9], [0.1, 3.35], [2.6, 3.6], [17.27, 3.65], [17.25, 5.6], [16.2, 5.6], [13.8, 8.9], [7.8, 13.6], [1, 12.7], [-6.4, 9.3], [-8.5, 7.4], [-22, 5.6], [-28, 2.6], [-39, 3.6], [-44.1, 3.5], [-44.1, -5.5], [-42.6, -5.6], [-34, -6.7], [-33.8, -5.6], [-30.8, -4.4], [-30.8, -7.42], [-30.38, -7.42], [-30.13, -5.63], [-27.91, -3.94], [-25.15, -4.33], [-23.47, -6.55], [-23.59, -7.42], [-23.2, -7.42], [-23.2, -3.5], [-19.7, -3.3], [-12.2, -4.2]]
const SENDAS := [[Vector2(-105.6, -745.3), Vector2(-106.0, -754.8), Vector2(-107.7, -766.2), Vector2(-110.6, -777.5), Vector2(-113.6, -790.5)],
	[Vector2(-92.4, -745.9), Vector2(-90.2, -752.0), Vector2(-87.8, -757.0), Vector2(-82.2, -762.8), Vector2(-74.2, -767.9), Vector2(-65.1, -769.6), Vector2(-53.8, -770.7), Vector2(-41.2, -771.3)]]
## the neighbours' cars: [t, d, 1 nose in, -1 nose out]
const SITIOS_SM := {
	"jardines": [[50.5, 8.1, 1], [54.2, 8.0, 1], [26.3, 7.9, 1], [39.4, 7.7, -1], [66.2, 7.9, 1]],
	"descampado": [[11.0, 8.4, 1], [6.6, 9.0, 1], [1.8, 8.6, -1], [-3.4, 6.6, 1]]}

static func sm(t: float, d := 0.0) -> Vector2:
	return CERO + RUMBO * t + Vector2(RUMBO.y, -RUMBO.x) * d

static func trozo(t0: float, t1: float, d0: float, d1: float) -> Array:
	return [sm(t0, d0), sm(t1, d0), sm(t1, d1), sm(t0, d1)]

static func puntos(l: Array) -> Array:
	return l.map(func(q): return sm(q[0], q[1]))

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_SM:
		var place = load("res://scripts/santa_margarita.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "SantaMargarita_" + which
	what = "the Calle de Santa Margarita, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["hormigon_sm"] = W._tmat(0xc6bfb0, "asphalt", 3.6)
	_mats["losas"] = W._tmat(0xdcd2bf, "pavement", 1.6)
	_mats["cesped_sm"] = W._tmat(0x8a9258, "tierra", 1.7)
	_mats["tierra_jardin"] = W._tmat(0xb9a67f, "tierra", 1.7)
	_mats["hojarasca"] = W._tmat(0xa08a62, "tierra", 1.7)
	_mats["grava_sm"] = W._tmat(0xc6b89f, "tierra", 2.6)
	_mats["senda"] = W._tmat(0xcdb794, "tierra", 1.6)
	_mats["arcen"] = W._tmat(0xa8926c, "tierra", 1.6)
	_mats["ciruelo"] = W._tmat(0x6d3a47, "leaf", 1.2)
	_mats["mata_verde"] = W._tmat(0x64793f, "leaf", 1.2)
	_mats["mata_oscura"] = W._tmat(0x4c6138, "leaf", 1.2)
	_mats["broza"] = W._tmat(0x8c7c66, "leaf", 1.2)
	_mats["chapa_negra"] = _sheets(Color(0.3, 0.3, 0.31))
	_mats["ladrillo_sm"] = Tex.mat(Tex.pick("brick_orange"), Color(1.16, 0.98, 0.84) if Tex.info(String(Tex.pick("brick_orange")).get_slice("@", 0))["tint"] else Color.WHITE)
	_mats["blanco_sm"] = _glow(Tex.mat("painted_plaster_wall", Color(1.16, 1.15, 1.1)), 0.08)
	lane = [[CERO, sm(90.0), 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for f: Array in (FAROLAS_SM if parte == "jardines" else []):
		var p := sm(f[0], f[1])
		if _farola_cabe_sm(p):
			_lamp(p)
			home()
			_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _farola_cabe_sm(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 10.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 10.0:
			return false
	return true

# ---------------- the floors ----------------
func _suelo_jardines() -> void:
	for j: Array in JARDINES:
		var from: float = LOSAS_D if j[2] != "hojarasca" else BORDE_SM
		_plancha(trozo(j[0], j[1], from, FONDO_SM), j[2], 0.02, "margarita_jardin")
		if j[2] != "hojarasca":
			_plancha(trozo(j[0], j[1], BORDE_SM, LOSAS_D), "losas", 0.02, "margarita_acera")
	for e: Array in ENTRADAS:
		_plancha(trozo(e[0], e[1], BORDE_SM, FONDO_SM), "hormigon_sm", 0.02, "margarita_entrada")
	# (under the houses' own slabs, which lie a centimetre and more higher)
	_plancha(puntos([[18.95, FONDO_SM], [80.2, FONDO_SM], [79.27, 11.45], [57.2, 12.05], [57.2, 14.9], [51.0, 15.06], [44.3, 15.22], [44.2, 15.66], [38.0, 15.81], [31.85, 15.98], [31.75, 15.55], [25.25, 15.7], [18.95, 15.86]]), "hormigon_sm", 0.02, "margarita_fondo")
	_lay_map(ccw(trozo(LARGO_SM[0], LARGO_SM[1], BORDE_SM, BORDE_SM + 0.14)), 0.034, 0xb7b1a5)          # the kerb
	for e: Array in ENTRADAS:                             # the joints of the drives
		for d: float in [6.6]:
			_lay_map(ccw(trozo(e[0] + 0.1, e[1] - 0.1, d, d + 0.03)), 0.03, 0x99917f)
		var mid: float = (float(e[0]) + float(e[1])) / 2.0
		_lay_map(ccw(trozo(mid, mid + 0.03, BORDE_SM + 0.2, FONDO_SM + 2.6)), 0.031, 0x99917f)

func _suelo_vallas() -> void:
	pass

func _suelo_descampado() -> void:
	_plancha(puntos(PARKING), "grava_sm", 0.02, "margarita_parking")
	for i in SENDAS.size():
		_plancha(_tira_senda(SENDAS[i], 0.5), "senda", 0.02, "margarita_senda%d" % i)

static func _tira_senda(l: Array, half: float) -> Array:
	var left: Array = []
	var right: Array = []
	for i in l.size():
		var u: Vector2 = ((l[mini(i + 1, l.size() - 1)] as Vector2) - l[maxi(i - 1, 0)]).normalized()
		left.append((l[i] as Vector2) + Vector2(u.y, -u.x) * half)
		right.push_front((l[i] as Vector2) - Vector2(u.y, -u.x) * half)
	return left + right

# ---------------- pieces ----------------
## a plum of purple leaves: its trunk forks low, and the crown is wide and uneven
func _ciruelo(p: Vector2, wide: float, tall: float, seed_n: int) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var o := MapData.at(p)
	var r := wide / 2.0
	var fork := o + Vector3(rng.randf_range(-0.12, 0.12), tall * 0.3, rng.randf_range(-0.12, 0.12))
	bar(o - Vector3.UP * 0.2, fork, 0.2, 0.2, 0x4d3f37)
	var turn := rng.randf() * TAU
	for i in 4:
		var a := turn + i * TAU / 4.0 + rng.randf_range(-0.3, 0.3)
		var q := fork + Vector3(cos(a) * r * 0.52, tall * rng.randf_range(0.24, 0.36), sin(a) * r * 0.52)
		bar(fork, q, 0.09, 0.09, 0x4d3f37)
		ball(q + Vector3.UP * tall * 0.06, r * rng.randf_range(0.5, 0.6), "ciruelo", 0.86, 7, 5)
	ball(o + Vector3.UP * tall * 0.78, r * 0.66, "ciruelo", 0.8, 8, 5)
	solid(o + Vector3.UP * 1.0, Vector3(0.26, 2.2, 0.26))
	feet.append(p)

func _arbusto(p: Vector2, r: float, key: String, squash := 1.0) -> void:
	home()
	var o := MapData.at(p, 0.02)
	ball(o + Vector3(0, r * 0.75 * squash, 0), r, key, squash, 8, 5)
	ball(o + Vector3(r * 0.55, r * 0.5 * squash, -r * 0.4), r * 0.7, key, squash, 7, 4)
	ball(o + Vector3(-r * 0.5, r * 0.45 * squash, r * 0.42), r * 0.62, key, squash, 7, 4)

## loose stones along a line, no two alike
func _piedras(a: Vector2, b: Vector2, rng: RandomNumberGenerator, step := 0.4, big := 0.15) -> void:
	home()
	var n := roundi(a.distance_to(b) / step)
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n) + Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
		var r := big * rng.randf_range(0.7, 1.15)
		ball(MapData.at(p, 0.02 + r * 0.4), r, [0xcabda8, 0xbba98c, 0xd6cdbd, 0xb39478][rng.randi() % 4], 0.75, 5, 3)

func _aro(p: Vector2, r: float, rng: RandomNumberGenerator) -> void:
	home()
	var n := roundi(TAU * r / 0.26)
	for i in n:
		var a := TAU * i / n
		ball(MapData.at(p + Vector2(cos(a), sin(a)) * r, 0.07), 0.13 * rng.randf_range(0.85, 1.1), 0xe4dfd3, 0.8, 5, 3)

# ---------------- the gardens ----------------
func _obra_jardines() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8101
	for i in CIRUELOS.size():
		var c: Array = CIRUELOS[i]
		_ciruelo(sm(c[0], c[1]), c[2], c[3], 8120 + i)
	for j: Array in [JARDINES[3], JARDINES[4]]:            # the two that are edged with stones
		var t0: float = float(j[0]) + 0.14
		var t1: float = float(j[1]) - 0.14
		_piedras(sm(t0, LOSAS_D + 0.14), sm(t1, LOSAS_D + 0.14), rng)
		_piedras(sm(t0, LOSAS_D + 0.4), sm(t0, FONDO_SM - 0.1), rng)
		_piedras(sm(t1, LOSAS_D + 0.4), sm(t1, FONDO_SM - 0.1), rng)
	# the cypress, the olive, and the two leafy ones at the west end
	for a: Array in [[34.6, 6.0, 2, 0.95, 0.0], [45.9, 7.5, 1, 0.62, 0.7], [20.9, 7.3, 0, 0.62, 0.4], [22.3, 9.0, 0, 0.56, 2.2]]:
		var p := sm(a[0], a[1])
		trees_put.append([p.x, p.y, a[2], a[3], a[4]])
	_arbusto(sm(18.6, 6.4), 1.75, "mata_oscura", 1.05)
	_arbusto(sm(19.0, 9.0), 1.2, "mata_oscura")
	_arbusto(sm(33.0, 7.2), 0.85, "mata_verde")
	_arbusto(sm(45.0, 5.75), 0.5, "broza", 0.8)
	_arbusto(sm(61.7, 6.3), 1.0, "mata_verde", 0.95)
	_arbusto(sm(58.9, 8.5), 0.4, "mata_verde", 0.8)
	_arbusto(sm(76.0, 7.0), 0.55, "mata_verde", 0.8)
	_arbusto(sm(74.7, 8.0), 0.55, "mata_oscura", 1.5)      # the little conifer
	_arbusto(sm(71.4, 8.0), 0.4, "mata_verde", 0.8)
	for q: Array in [[58.9, 6.3], [60.3, 5.95]]:             # two saplings on their canes, in rings of white stones
		var p := sm(q[0], q[1])
		home()
		bar(MapData.at(p, -0.1), MapData.at(p, 1.7), 0.035, 0.035, 0x7a6a50)
		ball(MapData.at(p, 0.35), 0.24, "mata_verde", 0.9, 6, 4)
		_aro(p, 0.55, rng)
	for i in 26:                                             # the yellow flowers at the corner
		var p := sm(rng.randf_range(69.9, 72.6), rng.randf_range(5.35, 5.85))
		ball(MapData.at(p, rng.randf_range(0.06, 0.13)), 0.05, 0xf0c52c, 0.7, 5, 3)
	# the post grown over with ivy, by the shelter
	var ivy := sm(47.15, 5.75)
	home()
	for y: float in [0.45, 1.1, 1.75]:
		ball(MapData.at(ivy, y), 0.62 - y * 0.06, "mata_oscura", 1.05, 8, 5)
	solid(MapData.at(ivy, 1.0), Vector3(0.7, 2.2, 0.7))
	for j: Array in [[JARDINES[1], 150, 0.9], [JARDINES[2], 45, 0.35], [JARDINES[3], 110, 0.95], [JARDINES[4], 170, 0.95], [JARDINES[0], 60, 0.6]]:
		var g: Array = j[0]
		var from := LOSAS_D + 0.4 if g[2] != "hojarasca" else BORDE_SM + 1.7
		_prado(Array(ccw(trozo(float(g[0]) + 0.4, float(g[1]) - 0.4, from, FONDO_SM - 0.3))), j[1], 8140 + int(g[0]), 0.1, 0.32 if g[2] == "cesped_sm" else 0.42, j[2])
	_techado()

## the shelter for the cars: six thin black posts, their beams, the dark ribbed sheet a little fallen to the back
func _techado() -> void:
	var a := sm(TECHO[0], TECHO[2])
	var b := sm(TECHO[1], TECHO[2])
	var ln := face(a, b)
	var y := _h(sm((TECHO[0] + TECHO[1]) / 2.0, (TECHO[2] + TECHO[3]) / 2.0))
	_xf.origin.y = y
	var deep: float = float(TECHO[3]) - float(TECHO[2])
	for x: float in [0.25, ln / 2.0, ln - 0.25]:
		for z: float in [-0.45, -deep + 0.45]:
			box(x - 0.045, -0.4, z - 0.045, 0.09, 2.92, 0.09, 0x2b2c2e)
	var top := func(z: float) -> float: return 2.62 + z * 0.035          # (z runs back, less than nought)
	for z: float in [-0.45, -deep + 0.45]:
		box(0.0, top.call(z) - 0.12, z - 0.04, ln, 0.12, 0.08, 0x2b2c2e)
	for i in 4:
		var z0 := -deep * i / 4.0
		var z1 := -deep * (i + 1) / 4.0
		for s: float in [1.0, -1.0]:
			var lift := 0.02 * s
			quad(Vector3(0, top.call(z0) + 0.02 + lift, z0), Vector3(ln, top.call(z0) + 0.02 + lift, z0), Vector3(ln, top.call(z1) + 0.02 + lift, z1), Vector3(0, top.call(z1) + 0.02 + lift, z1), "chapa_negra", Vector3.UP * s,
				[Vector2(0, -z0), Vector2(ln, -z0), Vector2(ln, -z1), Vector2(0, -z1)])
	box(-0.03, top.call(0.0) - 0.1, -0.03, ln + 0.06, 0.16, 0.05, 0x232426)
	box(-0.03, top.call(-deep) - 0.1, -deep - 0.02, ln + 0.06, 0.16, 0.05, 0x232426)
	var turn := _xf.basis.get_euler().y
	solid(_xf * Vector3(ln / 2.0, 2.57, -deep / 2.0), Vector3(ln, 0.12, deep), turn)
	for x: float in [0.25, ln / 2.0, ln - 0.25]:
		for z: float in [-0.45, -deep + 0.45]:
			solid(_xf * Vector3(x, 1.2, z), Vector3(0.1, 2.6, 0.1), turn)
	home()

# ---------------- the front yards ----------------
## the frame of the fence line from t0 to t1, x to the east and z out to the street; the floor is y = 0
func _frente_v(t0: float, t1: float, d := VALLA_D) -> float:
	var a := sm(t0, d)
	var b := sm(t1, d)
	var ln := face(a, b)
	_xf.origin.y = _span(a, b).y
	return ln

func _cierra(ln: float, tall: float, thick := 0.2) -> void:
	solid(_xf * Vector3(ln / 2.0, tall / 2.0 - 0.2, -thick / 2.0), Vector3(ln + 0.02, tall + 0.4, thick), _xf.basis.get_euler().y)

func _poste(t: float, tall := 1.55) -> void:
	_frente_v(t, t + 0.36)
	box(0.0, -0.4, -0.3, 0.36, tall + 0.4, 0.36, "ladrillo_sm")
	box(-0.04, tall, -0.34, 0.44, 0.07, 0.44, 0xb8694a)
	_cierra(0.36, tall, 0.36)
	home()

## a low wall of brick with its rail over it
func _murete_sm(t0: float, t1: float, low := 0.75, hex := 0x3c4147) -> void:
	var ln := _frente_v(t0, t1)
	box(0.0, -0.4, -0.2, ln, low + 0.4, 0.2, "ladrillo_sm")
	box(0.0, low, -0.22, ln, 0.05, 0.24, 0xcfc8b8)
	var n := maxi(2, roundi(ln / 0.14))
	for i in n:
		box(ln * (i + 0.5) / n - 0.01, low + 0.05, -0.11, 0.02, 0.62, 0.02, hex)
	box(0.0, low + 0.66, -0.115, ln, 0.035, 0.03, hex)
	_cierra(ln, low + 0.7)
	home()

## a gate of metal, `leaves` of them, with the frame round each; `slats`: of level slats one over another
func _verja_sm(t0: float, t1: float, tall: float, hex: int, leaves: int, slats := false) -> void:
	var ln := _frente_v(t0, t1)
	var w := ln / leaves
	for i in leaves:
		var x := i * w + 0.02
		if slats:
			for k in int(tall / 0.17):
				box(x, 0.06 + k * 0.17, -0.12, w - 0.04, 0.13, 0.03, hex)
		else:
			box(x, 0.06, -0.12, w - 0.04, tall * 0.56, 0.025, hex)
			var n := maxi(2, roundi(w / 0.15))
			for k in n:
				box(x + (w - 0.04) * (k + 0.5) / n - 0.01, 0.06 + tall * 0.56, -0.115, 0.02, tall * 0.44, 0.02, hex)
		for e: float in [x, x + w - 0.09]:
			box(e, 0.04, -0.14, 0.05, tall + 0.04, 0.06, hex)
		box(x, tall + 0.02, -0.14, w - 0.04, 0.05, 0.06, hex)
	_cierra(ln, tall)
	home()

## the brown boards on their foot of brick, before the last house
func _tablas(t0: float, t1: float) -> void:
	var ln := _frente_v(t0, t1)
	box(0.0, -0.4, -0.2, ln, 0.62, 0.2, "ladrillo_sm")
	var n := maxi(1, roundi(ln / 1.5))
	for i in n:
		var x := ln * i / n
		for k in 7:
			box(x + 0.05, 0.27 + k * 0.17, -0.12, ln / n - 0.1, 0.14, 0.03, 0x5b3d2c)
		box(x, 0.2, -0.15, 0.06, 1.3, 0.07, 0x432c20)
	box(ln - 0.06, 0.2, -0.15, 0.06, 1.3, 0.07, 0x432c20)
	_cierra(ln, 1.5)
	home()

## a garage that stands forward to the line of the fences: its walls, its flat roof with a rail, the hood of tiles
func _garaje(t0: float, t1: float, back: float, key: String, puerta: Array, hex: int, windows: bool) -> void:
	var ln := _frente_v(t0, t1)
	var deep := back - VALLA_D
	var tall := 2.72
	box(0.0, -0.4, -deep, ln, tall + 0.4, deep, key)
	box(-0.012, -0.4, -deep - 0.01, ln + 0.024, 0.72, deep + 0.025, 0xb9b0a0)
	var x: float = float(puerta[0]) - t0
	var w: float = float(puerta[1]) - float(puerta[0])
	box(x - 0.07, 0.0, 0.0, w + 0.14, 2.32, 0.03, 0xd9d3c6)
	box(x, 0.0, 0.03, w, 2.25, 0.02, hex)
	var dark: int = ((hex >> 1) & 0x7f7f7f) + ((hex >> 3) & 0x1f1f1f)
	for k in 4:
		box(x, 0.46 + k * 0.45, 0.05, w, 0.025, 0.008, dark)
	if windows:
		for k in 3:
			box(x + w * (0.14 + k * 0.28), 1.93, 0.05, w * 0.17, 0.2, 0.01, 0x2a3540)
	if ln > 5.0:                                             # (the house's own door beside it, of glass in a wooden frame)
		box(ln - 1.75, 0.0, 0.0, 1.3, 2.3, 0.03, 0x6b4326)
		for k in 2:
			box(ln - 1.67 + k * 0.6, 0.1, 0.03, 0.52, 2.1, 0.02, 0x3a3f42)
	# (the hood, out over the door, with its boards under it)
	roof([Vector3(-0.12, tall + 0.42, -0.62), Vector3(ln + 0.12, tall + 0.42, -0.62), Vector3(ln + 0.12, tall + 0.02, 0.42), Vector3(-0.12, tall + 0.02, 0.42)])
	for x1: float in [-0.12, ln + 0.12]:
		tri(Vector3(x1, tall + 0.42, -0.62), Vector3(x1, tall + 0.0, -0.62), Vector3(x1, tall + 0.02, 0.42), key, Vector3(signf(x1), 0, 0))
	quad(Vector3(-0.12, tall, -0.62), Vector3(ln + 0.12, tall, -0.62), Vector3(ln + 0.12, tall + 0.42, -0.62), Vector3(-0.12, tall + 0.42, -0.62), key, Vector3(0, 0, -1))
	box(-0.12, tall - 0.06, -0.62, ln + 0.24, 0.07, 1.04, 0xd6cfc0)
	box(0.0, tall, -deep, ln, 0.08, deep - 0.6, 0xc9b9a0)
	for i in maxi(2, roundi(ln / 0.16)):
		box(0.05 + i * 0.16, tall + 0.44, -0.68, 0.02, 0.6, 0.02, 0x4a4038)
	box(0.0, tall + 1.03, -0.69, ln, 0.04, 0.04, 0x4a4038)
	solid(_xf * Vector3(ln / 2.0, tall / 2.0, -deep / 2.0), Vector3(ln, tall + 0.6, deep), _xf.basis.get_euler().y)
	home()

func _obra_vallas() -> void:
	# (from the west; each house as Street View shows it)
	_poste(18.95)
	_murete_sm(19.31, 20.2)
	_verja_sm(20.2, 22.7, 1.45, 0x8c9296, 2)
	_poste(22.7)
	_verja_sm(23.06, 24.1, 1.35, 0xe8e6df, 1)
	_murete_sm(24.1, 25.45, 0.95)
	_garaje(25.45, 31.65, 15.6, "ladrillo_sm", [26.6, 29.2], 0x9a5f2e, true)
	_poste(31.7)
	_verja_sm(32.06, 33.5, 1.95, 0x2d3238, 1, true)
	_poste(33.5)
	_murete_sm(33.86, 34.6, 0.95)
	_garaje(34.6, 37.95, 15.85, "blanco_sm", [35.1, 37.6], 0x4a525a, true)
	_poste(38.0)
	_murete_sm(38.36, 39.5)
	_verja_sm(39.5, 42.0, 1.5, 0x9aa0a4, 2)
	_poste(42.0)
	_murete_sm(42.36, 43.35)
	_verja_sm(43.35, 44.4, 1.35, 0x3c4147, 1)
	_poste(44.4)
	_murete_sm(44.76, 47.2)
	_poste(47.2)
	_verja_sm(47.56, 50.2, 1.45, 0x55606c, 2)
	_poste(50.2)
	_murete_sm(50.56, 52.2)
	_tablas(52.2, 57.2)
	# the roses over the wall of the fourth house, the pots of the last
	for q: Array in [[38.9, 12.75, 0.42], [39.2, 12.8, 0.3]]:
		_arbusto(sm(q[0], q[1]), q[2], "mata_verde", 1.5)
	home()
	for q: Array in [[38.7, 1.0], [39.1, 0.8], [38.95, 0.6]]:
		ball(MapData.at(sm(q[0], 12.15), q[1]), 0.07, 0xf3efe4, 0.9, 5, 3)
	# the plain end of the row's west yard
	_pared(sm(18.95, 15.6), sm(18.95, VALLA_D - 0.1), 1.5, "blanco_sm", 0xc9c3b6, 0.2)

# ---------------- the bare ground ----------------
func _obra_descampado() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8160
	# rubble and stones by the Camino Viejo, against the end house's side
	for q: Array in [[-40.8, -4.3, 0.34], [-40.1, -3.7, 0.24], [-41.6, -3.6, 0.27], [-39.2, -4.4, 0.2], [-38.6, -3.9, 0.15], [-41.0, -2.9, 0.16]]:
		home()
		ball(MapData.at(sm(q[0], q[1]), float(q[2]) * 0.35), q[2], [0xb9ac97, 0xb58a70, 0xa89c88][rng.randi() % 3], 0.6, 6, 4)
	# the green line where the field begins, and the taller scrub by the shrubs
	_prado(Array(ccw(puntos([[-39.5, 4.2], [-28.0, 3.2], [-21.5, 6.2], [-9.0, 8.0], [-9.8, 10.2], [-22.5, 9.2], [-28.5, 6.4], [-39.0, 7.0]]))), 170, 8161, 0.3, 0.75, 0.75)
	_prado(Array(ccw(puntos([[9.0, 14.0], [14.6, 9.6], [17.0, 6.2], [18.0, 15.4], [15.0, 18.0]]))), 130, 8162, 0.35, 0.95, 0.6)

# ---------------- the neighbours' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return SITIOS_SM.has(parte)

func makes() -> Array:
	return ["z15", "panda", "julietta", "panda", "cuatrolatas"]

func bays() -> int:
	return SITIOS_SM[parte].size()

func wanted(hour: float) -> int:
	var day := hour >= 8.0 and hour < 20.0
	return (3 if day else 5) if parte == "jardines" else (2 if day else 3)

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_SM[parte][i]
	var u := Vector2(RUMBO.y, -RUMBO.x) * float(q[2])
	return [sm(q[0], q[1]), atan2(u.x, u.y)]

## the tall lamp with its arm bent out over the road (as curtidores_calles.gd's, lower)
func _lamp(p: Vector2) -> void:
	var to := Vector2.ZERO
	var near := INF
	for q: Array in lane:
		var c := Geometry2D.get_closest_point_to_segment(p, q[0], q[1])
		if c.distance_to(p) < near:
			near = c.distance_to(p)
			to = c - p
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 95
	mast.position = MapData.at(p, 0.02)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 7.2
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 3.6
	mast.add_child(shaft)
	home()
	cbox(Vector3(0, 0.02, 0), Vector3(0.36, 0.05, 0.36), 0x84888a)
	drum(Vector3.ZERO, 0.11, 0.055, 7.0, 0x9fa3a5, 8)
	var from := Vector3(0, 6.95, 0)
	for i in range(1, 6):                                  # the bend
		var a := i / 5.0 * PI / 2.0 * 0.86
		var q := Vector3(0, 6.95 + sin(a) * 1.0, (1.0 - cos(a)) * 1.7)
		bar(from, q, 0.07, 0.07, 0x9fa3a5)
		from = q
	bar(from, from + Vector3(0, 0.07, 0.55), 0.06, 0.06, 0x9fa3a5)
	var head := from + Vector3(0, 0.07, 0.8)
	cbox(head, Vector3(0.27, 0.12, 0.66), 0x7c8184)
	var pane := Parts.part("box", 0xfff2ca, head + Vector3.DOWN * 0.075, Vector3(0.2, 0.035, 0.5))
	mast.add_child(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.26})
	masts.append(mast)
	feet.append(p)
