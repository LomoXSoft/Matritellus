extends "res://scripts/corrales.gd"
## The way out to the north, west side of the Camino Viejo de Tembleque (from the house of the corner, co_2, to the last
## nave, which is entradas_norte.gd's "cobertizos"), and the white house of the Calle de Tembleque the Catastro does not
## have. The map had bare ground and seven loose blocks. From the IGN's aerial photo (where everything stands) and Street
## View (November 2024: what it looks like). Parts, from the south:
##   sur_tb     the plot with the pool, the dirt lane that goes round the yards, the block shed and the two brick naves
##   medio_tb   the grey gates, the small house with its porch, the big sheds behind
##   norte_tb   the last yards, and the pavement on to the last nave
##   blanca_tb  the white house and the wall of the empty lot beside it
## The map's own blocks are left unpainted (quita_tb) and stand here with their own shape; their solids are the map's.
## No rebake. (Texturas, 28 Dec 2026, for 0.7.1)

const PARTES_TB := ["sur_tb", "medio_tb", "norte_tb", "blanca_tb"]
## metres along the front (s, to the north) and out of it (d, + to the road)
const A_TB := Vector2(-192.9, -636.5)
const U_TB := Vector2(0.28163, -0.95952)
const N_TB := Vector2(0.95952, 0.28163)
const FRENTE_TB := [Vector2(-11.75, 0.02), Vector2(0.0, 0.02), Vector2(17.4, -0.35), Vector2(33.0, -0.72), Vector2(38.0, -0.8), Vector2(46.0, -1.0), Vector2(57.0, -1.15),
	Vector2(65.4, -0.97), Vector2(72.7, -1.1), Vector2(82.0, -0.86), Vector2(89.2, -0.6), Vector2(133.75, 0.55)]
const EJE_TB := [Vector2(-24.1, 5.1), Vector2(0.42, 7.48), Vector2(174.95, 8.78)]          # the road's middle, in s and d
const NORTH_POLES := [88.3, 111.6]        # also used by alumbrado.gd
const NAVE_TB := [Vector2(-154.63, -764.71), Vector2(-152.25, -764.72), Vector2(-142.12, -798.15)]        # (SHEDS of entradas_norte.gd)
## the dirt lane round the back of the yards, to the track of the north
const CALLEJA_TB := [Vector2(-201.6, -660.6), Vector2(-206.8, -661.5), Vector2(-213.9, -663.9), Vector2(-221.0, -667.0), Vector2(-228.0, -676.2), Vector2(-228.4, -690.0), Vector2(-227.0, -705.0), Vector2(-224.0, -735.0),
	Vector2(-221.5, -752.0), Vector2(-213.0, -768.0), Vector2(-207.0, -790.0), Vector2(-203.0, -806.6)]
## the white house: metres to the south along its street (t) and in from it (w)
const A2_TB := Vector2(-239.93, -521.5)
const U2_TB := Vector2(-0.41756, 0.90865)
const W2_TB := Vector2(-0.90865, -0.41756)
## the corners of the map's own blocks that stand here with another face, and the middles of their two sloping roofs
const ESQUINAS_TB := [Vector2(-211.26, -648.65), Vector2(-209.82, -655.76), Vector2(-207.46, -647.97), Vector2(-207.01, -650.83), Vector2(-203.87, -650.32), Vector2(-203.08, -655.07),
	Vector2(-202.13, -635.18), Vector2(-201.26, -638.58), Vector2(-193.8, -633.11), Vector2(-192.88, -636.46),
	Vector2(-212.22, -679.77), Vector2(-210.85, -688.17), Vector2(-203.45, -677.78), Vector2(-201.59, -686.04),
	Vector2(-198.81, -671.97), Vector2(-198.49, -676.64), Vector2(-192.38, -683.92), Vector2(-190.34, -674.78), Vector2(-190.27, -692.94), Vector2(-188.44, -683.02), Vector2(-184.39, -668.11), Vector2(-183.04, -673.11), Vector2(-180.84, -681.27), Vector2(-178.47, -689.94),
	Vector2(-223.18, -701.32), Vector2(-218.95, -718.45), Vector2(-217.46, -699.86), Vector2(-214.82, -709.86), Vector2(-203.87, -701.18), Vector2(-202.43, -706.62), Vector2(-191.31, -697.88), Vector2(-188.02, -710.34),
	Vector2(-181.96, -701.27), Vector2(-180.11, -708.26), Vector2(-175.44, -699.55), Vector2(-173.52, -706.53),
	Vector2(-178.34, -717.63), Vector2(-176.27, -724.69), Vector2(-170.67, -715.45), Vector2(-168.38, -722.3),
	Vector2(-190.68, -755.13), Vector2(-187.25, -766.57), Vector2(-182.93, -755.5), Vector2(-181.65, -752.31), Vector2(-181.64, -762.17), Vector2(-180.77, -754.72), Vector2(-175.03, -761.52), Vector2(-174.72, -764.71)]
const AGUAS_TB := [Vector2(-197.51, -635.82), Vector2(-207.15, -682.97), Vector2(-185.59, -678.03), Vector2(-191.34, -672.35), Vector2(-173.35, -720.0)]

var tops: Array = []                 # the poles' heads

# ---------------- what of the map is not painted ----------------
static func _de_tb(p: Vector2) -> bool:
	for c: Vector2 in ESQUINAS_TB:
		if absf(c.x - p.x) < 0.06 and absf(c.y - p.y) < 0.06:
			return true
	return false
static func quita_tb(ends: Vector4) -> bool:
	return ends.x < -168.0 and ends.x > -224.0 and ends.y < -632.0 and ends.y > -768.0 and MapData.town == "" and _de_tb(Vector2(ends.x, ends.y)) and _de_tb(Vector2(ends.z, ends.w))
static func quita_techo_tb(r: Array) -> bool:
	return MapData.town == "" and _de_tb(Vector2(r[2], r[3])) and _de_tb(Vector2(r[4], r[5]))
static func quita_aguas_tb(r: Array) -> bool:
	return MapData.town == "" and AGUAS_TB.any(func(c: Vector2) -> bool: return c.distance_to(Vector2(r[0], r[1])) < 0.1)

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_TB:
		var place = load("res://scripts/tembleque_norte.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	_mats["ladrillo_tb"] = _tinte_o(Color(0.96, 0.98, 1.22))      # (faded by the weather, as in the street's photos)
	var m := _blocks(Color(0.86, 0.81, 0.71))
	m.uv1_triplanar = true                        # (these walls carry no UVs: laid by where they stand, as the bricks are)
	m.uv1_scale = Vector3.ONE / 1.6
	m.uv1_triplanar_sharpness = 8.0
	_mats["bloque_tb"] = _glow(m, 0.04)
	_mats["calle_tb"] = W._tmat(0x77727a, "asphalt", 3.0)      # (the street's own: world.gd, _ground_list)
	super.build_part(world, which)
	name = "TemblequeNorte_" + which
	what = "the way out to the north by the Camino Viejo de Tembleque, " + which

# ---------------- where things are ----------------
static func pt(s: float, d: float) -> Vector2:
	return A_TB + U_TB * s + N_TB * d
static func _entre_tb(l: Array, s: float) -> float:
	for i in range(1, l.size()):
		if s <= (l[i] as Vector2).x or i == l.size() - 1:
			return lerpf(l[i - 1].y, l[i].y, (s - l[i - 1].x) / (l[i].x - l[i - 1].x))
	return 0.0
## the front's own line at s; the road's edge; the kerb
static func fr(s: float) -> float:
	return _entre_tb(FRENTE_TB, s)
static func filo(s: float) -> float:
	return _entre_tb(EJE_TB, s) - 3.79
static func canto(s: float) -> float:
	return minf(fr(s) + 3.4, filo(s))
static func qt(t: float, w: float) -> Vector2:
	return A2_TB + U2_TB * t + W2_TB * w

## the points of the front from s0 to s1, its bends with them, `d` out of it
static func linea(s0: float, s1: float, d := 0.0) -> Array:
	var out: Array = [pt(s0, fr(s0) + d)]
	for k: Vector2 in FRENTE_TB:
		if k.x > s0 + 0.4 and k.x < s1 - 0.4:
			out.append(pt(k.x, k.y + d))
	out.append(pt(s1, fr(s1) + d))
	return out

# ---------------- pieces ----------------
func _muro_tb(s0: float, s1: float, tall: float, key = "ladrillo_tb", cap := 0x9c8672, foot := 0.0) -> void:
	var l := linea(s0, s1)
	for i in range(1, l.size()):
		_pared(l[i - 1], l[i], tall, key, cap)
		if foot > 0.0:
			_cinta(l[i - 1], l[i], -0.4, foot, 0.02, "cemento_o")
			_canto(l[i - 1], l[i], foot, 0.0, 0.02, "cemento_o")

func _porton_tb(s0: float, s1: float, tall: float, hex: int, frame: int, back := 0.06) -> void:
	_portalon(pt(s0, fr(s0)), pt(s1, fr(s1)), tall, hex, frame, 0.0, back)
	ways_in.append(pt((s0 + s1) / 2.0, fr((s0 + s1) / 2.0) + 1.5))

func _machon_tb(s0: float, wide: float, tall: float, key = "ladrillo_tb", cap := 0xb0a898) -> void:
	_pilar(pt(s0, fr(s0)), pt(s0 + wide, fr(s0 + wide)), wide, tall, 0.4, key, cap)

## a building's face with its level top, from a to b, and the doorways in it: [from, to, how tall, colour, frame], the
## gate standing 12 cm in. Returns how high its top is.
func _cara_tb(a: Vector2, b: Vector2, tall: float, key, cap: int, doors: Array = []) -> float:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b)
	var top := y.y + tall
	var x := 0.0
	for d: Array in doors + [[ln, ln, 0.0]]:
		if float(d[0]) - x > 0.01:
			box(x, y.x - 0.5, -0.24, float(d[0]) - x, top - y.x + 0.5, 0.24, key)
		if float(d[1]) > float(d[0]):
			var w := float(d[1]) - float(d[0])
			var g := _span(a.lerp(b, float(d[0]) / ln), a.lerp(b, float(d[1]) / ln)).y
			box(d[0], g + float(d[2]), -0.24, w, top - g - float(d[2]), 0.24, key)
			_delante(-0.16)
			for q: float in [float(d[0]), float(d[1]) - 0.08]:
				box(q, y.x - 0.4, -0.05, 0.08, g + float(d[2]) - y.x + 0.4, 0.13, d[4])
			_gate(float(d[0]) + 0.08, g + 0.05, w - 0.16, float(d[2]) - 0.05, d[3])
			_delante(0.16)
			var m := a.lerp(b, (float(d[0]) + float(d[1])) / 2.0 / ln)
			ways_in.append(m + Vector2(-(b - a).y, (b - a).x).normalized() * 1.5)
		x = float(d[1])
	box(-0.03, top, -0.27, ln + 0.06, 0.07, 0.31, cap)
	solid(_xf * Vector3(ln / 2.0, (y.x + top) / 2.0 - 0.25, -0.12), Vector3(ln, top - y.x + 0.5, 0.24), _xf.basis.get_euler().y)
	runs.append([a, b])
	return top

## the same on the front's line, with the shed's body behind down to d1
func _nave_tb(s0: float, s1: float, d1: float, tall: float, key, cap: int, doors: Array = [], lid := "fibro") -> float:
	var a := pt(s0, fr(s0))
	var b := pt(s1, fr(s1))
	_galpon_tb([pt(s0, fr(s0) - 0.26), pt(s1, fr(s1) - 0.26), pt(s1, d1), pt(s0, d1)], tall - 0.12, key, lid, cap, false)
	var l: Array = []
	for d: Array in doors:
		l.append([float(d[0]) - s0, float(d[1]) - s0, d[2], d[3], d[4]])
	return _cara_tb(a, b, tall, key, cap, l)

## a shed of the yards; on the little map too if the map has not got it
func _galpon_tb(ring: Array, tall: float, key, lid := "fibro", cap := 0x7d7468, new := true) -> void:
	_cobertizo_o(ring, tall, key, lid, cap)
	if new:
		MapData.outlines.append(PackedVector2Array(ring))
func _bloque_tb(s0: float, s1: float, d0: float, d1: float, tall: float, key = "ladrillo_tb", lid := "fibro", new := true) -> void:
	_galpon_tb([pt(s0, d0), pt(s1, d0), pt(s1, d1), pt(s0, d1)], tall, key, lid, 0x7d7468, new)

func _huecos_tb(a: Vector2, b: Vector2, top: float) -> void:
	var ln := face(a, b)
	var n := roundi(ln / 0.42)
	for i in n:
		box((i + 0.5) * ln / n - 0.07, top - 0.52, 0.004, 0.14, 0.22, 0.012, 0x35291f)
	home()

## a window with its bars, as they are here: no frame, or a patch of plaster round it (`round_it`)
func _reja_tb(x: float, y: float, w: float, h: float, inside: int, round_it := -1, z := 0.004) -> void:
	if round_it >= 0:
		box(x - 0.16, y - 0.2, z, w + 0.33, h + 0.34, 0.016, round_it)
	box(x, y, z, w, h, 0.03, inside)
	if inside > 0x808080:                         # (a blind, down)
		for k in range(1, roundi(h / 0.14)):
			box(x + 0.02, y + k * 0.14, z + 0.026, w - 0.04, 0.012, 0.008, inside - 0x181818)
	box(x - 0.05, y - 0.07, z, w + 0.1, 0.06, 0.07, 0xc4c0b6)
	var n := roundi(w / 0.13)
	for k in n + 1:
		box(x - 0.03 + (w + 0.04) * k / n, y - 0.04, z + 0.12, 0.02, h + 0.08, 0.02, 0x2c2c2e)
	for yy: float in [y + 0.04, y + h - 0.12]:
		box(x - 0.05, yy, z + 0.1, w + 0.1, 0.03, 0.022, 0x2c2c2e)

func _ventana_tb(s: float, wide: float, up: float, tall: float, round_it := -1) -> void:
	face(pt(s, fr(s)), pt(s + wide, fr(s + wide)))
	_reja_tb(0.0, _h(pt(s, fr(s))) + up, wide, tall, 0x2b2f33, round_it)
	home()

func _contador_tb(s: float, up := 1.05) -> void:
	face(pt(s, fr(s)), pt(s + 0.5, fr(s + 0.5)))
	var y := _h(pt(s, fr(s))) + up
	box(0.0, y, 0.004, 0.46, 0.62, 0.06, 0xd9d6cb)
	box(0.05, y + 0.08, 0.05, 0.36, 0.46, 0.022, 0xbfbdb3)
	home()

func _chimenea_tb(s: float, d: float, tall: float, wide := 0.7, key = "revoco") -> void:
	var g := _h(pt(s, d))
	face(pt(s, d), pt(s + wide, d))
	box(0.0, g - 0.4, -0.6, wide, tall + 0.4, 0.6, key)
	box(-0.06, g + tall, -0.66, wide + 0.12, 0.08, 0.72, 0xa79c8b)
	for x: float in [0.04, wide - 0.14]:
		box(x, g + tall + 0.08, -0.5, 0.1, 0.22, 0.4, 0x8f8577)
	box(-0.04, g + tall + 0.3, -0.62, wide + 0.08, 0.06, 0.64, 0xa79c8b)
	home()
func _tubo_tb(s: float, d: float, tall: float) -> void:
	home()
	var g := MapData.at(pt(s, d), 0.0)
	drum(g, 0.09, 0.09, tall, 0x2b2a29, 8)
	drum(g + Vector3.UP * (tall + 0.06), 0.2, 0.03, 0.15, 0x2b2a29, 8)

## the two little slopes of tiles over a wall or a porch from a to b, their top at y
func _tejadillo_tb(a: Vector2, b: Vector2, y: float, z0: float, z1: float, rise: float) -> void:
	var ln := face(a, b)
	var m := (z0 + z1) / 2.0
	roof([Vector3(-0.12, y, z1), Vector3(ln + 0.12, y, z1), Vector3(ln + 0.12, y + rise, m), Vector3(-0.12, y + rise, m)])
	roof([Vector3(ln + 0.12, y, z0), Vector3(-0.12, y, z0), Vector3(-0.12, y + rise, m), Vector3(ln + 0.12, y + rise, m)])
	for k: float in [-0.12, ln + 0.12]:
		tri(Vector3(k, y, z0), Vector3(k, y, z1), Vector3(k, y + rise, m), "revoco", Vector3(signf(k), 0, 0))
	box(-0.12, y - 0.07, z0, ln + 0.24, 0.07, z1 - z0, 0x9b5a40)
	home()

func _tapia_tb(l: Array, tall: float, key = "ladrillo_tb", cap := 0x9c8672) -> void:
	for i in range(1, l.size()):
		_pared(pt(l[i - 1].x, l[i - 1].y), pt(l[i].x, l[i].y), tall, key, cap)

func _poste_tb(s: float, d := 0.42) -> void:
	var p := pt(s, fr(s) + d)
	var y := _h(p)
	home()
	drum(Vector3(p.x, y - 0.4, p.y), 0.13, 0.085, 7.4, 0x675349, 8)
	face(p - U_TB * 0.5, p + U_TB * 0.5)
	box(0.46, y + 6.62, -0.45, 0.08, 0.1, 0.9, 0x555353)
	for z: float in [-0.38, 0.38]:
		drum(Vector3(0.5, y + 6.72, z), 0.045, 0.03, 0.14, 0xd8d8d0, 6)
	tops.append([_xf * Vector3(0.5, y + 6.84, 0.38), _xf * Vector3(0.5, y + 6.84, -0.38)])
	home()
	solid(Vector3(p.x, y + 3.4, p.y), Vector3(0.22, 7.2, 0.22), 0.0)
	feet.append(p)
func _cables_tb(l: Array) -> void:
	home()
	for i in range(1, l.size()):
		for k in 2:
			var a: Vector3 = l[i - 1][k]
			var b: Vector3 = l[i][k]
			var last := a
			for j in range(1, 9):
				var u := j / 8.0
				var next := a.lerp(b, u) - Vector3.UP * a.distance_to(b) * 0.1 * u * (1.0 - u)
				bar(last, next, 0.024, 0.024, 0x29272b)
				last = next

## a strip `wide` across along those points
static func _cinta_suelo_tb(l: Array, wide: float) -> Array:
	var left: Array = []
	var right: Array = []
	for i in l.size():
		var a: Vector2 = l[maxi(i - 1, 0)]
		var b: Vector2 = l[mini(i + 1, l.size() - 1)]
		var n := (b - a).normalized().orthogonal() * wide / 2.0
		left.append((l[i] as Vector2) + n)
		right.push_front((l[i] as Vector2) - n)
	return left + right

## the raised pavement before the fronts, and the worn asphalt between its kerb and the road
func _acera_tb(s0: float, s1: float, more: Array = []) -> void:
	var near: Array = []
	var gutter: Array = []
	var n := maxi(1, roundi((s1 - s0) / 9.0))
	for i in n + 1:
		var s := lerpf(s1, s0, float(i) / n)
		near.append(pt(s, canto(s)))
		if filo(s) - canto(s) > 0.05:
			gutter.append(s)
	_anden(PackedVector2Array(linea(s0, s1, 0.012) + more + near), ALZA, "losas")
	if gutter.size() > 1:
		var l: Array = []
		for s: float in gutter:
			l.append(pt(s, canto(s) + 0.02))
		gutter.reverse()
		for s: float in gutter:
			l.append(pt(s, filo(s) + 0.3))      # (well over the street: it lies a little higher, and from the road one sees under its edge)
		_lay(l, "calle_tb", 0.008)
## the gate's concrete on it
func _vado_tb(s0: float, s1: float) -> void:
	_lay([pt(s0, fr(s0) + 0.03), pt(s1, fr(s1) + 0.03), pt(s1, canto(s1) - 0.17), pt(s0, canto(s0) - 0.17)], "cemento_viejo", ALZA + 0.012)

# ---------------- the south: the pool, the lane, the brick naves ----------------
func _suelo_sur_tb() -> void:
	_acera_tb(-9.3, 17.3)
	_acera_tb(25.7, 57.0)
	for r: Array in [[-9.2, -7.4], [0.4, 4.4], [39.6, 43.5], [48.7, 51.6]]:
		_vado_tb(r[0], r[1])
	# the mouth of the lane: broken concrete, then earth all the way round the yards
	var mouth := [pt(17.5, filo(17.5)), pt(17.5, -0.8), pt(16.9, -5.0), pt(24.0, -5.0), pt(25.4, -0.8), pt(25.4, filo(25.4))]
	_lay(mouth, "cemento_viejo", 0.02)
	_no_furniture(ccw(mouth))
	var lane_tb := [pt(20.4, -5.05)] + CALLEJA_TB
	var dirt := _cinta_suelo_tb(lane_tb, 5.0)
	_lay(dirt, "tierra_n4", 0.02)
	_no_furniture(ccw(dirt))
	_lay([pt(-11.4, -0.4), pt(-0.6, -0.4), pt(-3.4, -16.0), pt(-3.4, -34.3), pt(-11.6, -34.3)], "cemento_viejo", 0.02)
	_lay([pt(0.3, -0.4), pt(17.0, -0.8), pt(14.8, -15.0), pt(0.3, -15.6)], "losas", 0.02)
	_lay([pt(38.0, -9.3), pt(45.7, -9.3), pt(45.7, -30.6), pt(45.4, -30.6), pt(45.4, -21.6), pt(38.0, -21.4)], "cemento_viejo", 0.02)
	for r: Array in [[-11.4, 17.0, -1.0, -34.0], [25.0, 55.0, -1.5, -33.0]]:
		_no_furniture(ccw([pt(r[0], r[2]), pt(r[1], r[2]), pt(r[1], r[3]), pt(r[0], r[3])]))

func _obra_sur_tb() -> void:
	# the plot of the green gate
	_machon_tb(-11.65, 0.45, 3.1)
	_porton_tb(-11.2, -7.75, 3.0, 0x3f7550, 0x2f5a3c)
	_muro_tb(-7.75, -0.55, 2.9)
	_contador_tb(-6.6)
	_machon_tb(-0.55, 0.75, 3.35, "ladrillo_tb", 0x9c8672)
	_porton_tb(0.2, 4.3, 2.85, 0x7f96a6, 0x5f7584)
	_machon_tb(4.3, 0.42, 3.1)
	_muro_tb(4.72, 17.4, 3.05, "ladrillo_tb", 0x9c8672, 0.42)
	_contador_tb(6.1)
	_chimenea_tb(-1.6, -1.2, 4.1)
	_tubo_tb(12.4, -1.0, 4.3)
	_tapia_tb([Vector2(17.38, -0.62), Vector2(15.0, -15.0), Vector2(13.75, -21.6)], 2.8)
	_tapia_tb([Vector2(-0.18, -8.705), Vector2(-0.18, -16.095)], 2.4)
	_bloque_tb(-3.75, -0.32, -0.45, -8.7, 2.6, "ladrillo_tb", "fibro", false)
	_galpon_tb([pt(10.0, -14.9), pt(14.6, -15.35), pt(13.5, -21.6), pt(6.6, -21.3), pt(6.6, -17.5)], 2.6, "crema_o", "tiles", 0xa65f45, false)
	_bloque_tb(-3.2, 3.5, -16.1, -41.5, 4.3, "ladrillo_tb")
	_bloque_tb(-14.2, -3.35, -34.6, -41.3, 3.4, "ladrillo_tb")
	_tapia_tb([Vector2(6.5, -17.3), Vector2(3.65, -16.2)], 2.3)
	# the pool, round and standing on the ground, two loungers
	home()
	var g := MapData.at(pt(8.2, -6.0), 0.0)
	var low := g.y                                # (level with the highest ground under it, its side down to the lowest)
	for k in 12:
		var hk := _h(pt(8.2, -6.0) + Vector2.from_angle(k * PI / 6.0) * 2.6)
		g.y = maxf(g.y, hk)
		low = minf(low, hk)
	print("TEMBLEQUE pool: the ground under it falls %.2f m" % (g.y - low))
	drum(Vector3(g.x, low - 0.2, g.z), 2.6, 2.6, g.y + 1.2 - low + 0.2, 0xcfd9dd, 20)
	drum(g + Vector3.UP * 1.2, 2.68, 2.68, 0.06, 0x9fb0b8, 20)
	drum(g + Vector3.UP * 1.262, 2.4, 2.4, 0.004, 0x4aa0c4, 20)
	solid(g + Vector3.UP * 0.6, Vector3(4.2, 1.5, 4.2), 0.3)
	for s: float in [12.6, 14.0]:
		face(pt(s, -6.4), pt(s + 0.6, -6.4))
		var hs: Array = [pt(s, -6.4), pt(s + 0.6, -6.4), pt(s, -8.3), pt(s + 0.6, -8.3)].map(_h)
		var y: float = hs.max()
		var foot: float = float(hs.min()) - 0.05
		box(0.0, y + 0.3, -1.9, 0.6, 0.06, 1.9, 0xe9e6dc)
		for q: Vector2 in [Vector2(0.03, -0.1), Vector2(0.51, -0.1), Vector2(0.03, -1.8), Vector2(0.51, -1.8)]:
			box(q.x, foot, q.y, 0.06, y + 0.3 - foot, 0.06, 0xd0cdc2)
	home()
	# the corner of the lane: grey blocks, the shed with its edge of tiles that rises to the north, the brick naves
	_muro_tb(25.75, 33.395, 2.95, "bloque_tb", 0x8f887b)
	_tapia_tb([Vector2(32.2, -15.7), Vector2(23.0, -14.0), Vector2(25.75, -0.82)], 2.2, "bloque_tb", 0x8f887b)
	var a := pt(33.4, fr(33.4))
	var b := pt(39.05, fr(39.05))
	_galpon_tb([pt(33.4, fr(33.4) - 0.26), pt(39.05, fr(39.05) - 0.26), pt(39.05, -8.8), pt(33.4, -8.8)], 2.85, "bloque_tb", "fibro", 0x7d7468, false)
	_bloque_tb(32.35, 37.3, -8.9, -16.3, 2.7, "bloque_tb", "fibro", false)
	var top := _cara_tb(a, b, 2.95, "bloque_tb", 0x8f887b)
	var ln := face(a, b)
	for z: float in [-0.23, -0.004]:                    # the slope of its top, over the level part
		quad(Vector3(0, top, z), Vector3(ln, top, z), Vector3(ln, top + 0.8, z), Vector3(0, top + 0.08, z), "bloque_tb", Vector3.BACK if z > -0.1 else Vector3.FORWARD)
	quad(Vector3(ln, top, -0.23), Vector3(ln, top, -0.004), Vector3(ln, top + 0.8, -0.004), Vector3(ln, top + 0.8, -0.23), "bloque_tb", Vector3.RIGHT)
	bar(Vector3(-0.05, top + 0.1, -0.1), Vector3(ln + 0.05, top + 0.84, -0.1), 0.42, 0.09, 0xa65f45)
	home()
	_ventana_tb(35.6, 0.75, 1.35, 0.7, 0xa99a83)
	top = _nave_tb(39.055, 47.85, -8.85, 4.3, "ladrillo_tb", 0x9c8672, [[39.7, 43.4, 3.55, 0xb78a4a, 0x8d6a38]])
	_huecos_tb(pt(39.055, fr(39.055)), pt(47.85, fr(47.85)), top)
	_ventana_tb(45.2, 0.95, 1.3, 1.0)
	top = _nave_tb(47.855, 56.35, -13.3, 4.0, "ladrillo_tb", 0x9c8672, [[48.8, 51.5, 2.9, 0x3f7550, 0x2f5a3c]])
	_huecos_tb(pt(47.855, fr(47.855)), pt(56.35, fr(56.35)), top)
	_contador_tb(53.0)
	_contador_tb(53.7)
	# behind: the shed of the bottom and the walls
	_galpon_tb([pt(37.1, -21.8), pt(45.1, -22.1), pt(44.7, -31.7), pt(36.4, -30.9)], 2.7, "bloque_tb", "fibro", 0x7d7468, false)
	_tapia_tb([Vector2(37.6, -16.4), Vector2(37.9, -21.7)], 2.2, "bloque_tb", 0x8f887b)
	_tapia_tb([Vector2(46.0, -31.6), Vector2(46.0, -13.4)], 2.3)
	_tapia_tb([Vector2(54.4, -41.3), Vector2(55.4, -13.4)], 2.3)
	_tapia_tb([Vector2(54.6, -31.9), Vector2(46.0, -31.8)], 2.2)
	# the old fold by the lane, four walls of rough stone and no roof
	_tapia_tb([Vector2(23.6, -27.2), Vector2(29.3, -21.4), Vector2(36.3, -29.0)], 1.7, "piedra_o", 0x857a69)
	_tapia_tb([Vector2(35.9, -30.6), Vector2(30.7, -35.4), Vector2(23.6, -27.3)], 1.5, "piedra_o", 0x857a69)
	for s: float in [26.35, 56.75]:
		_poste_tb(s)
	_cables_tb(tops)
	for q: Array in [[-8.2, -20.4, 0.75], [-8.6, -9.6, 0.6], [51.0, -28.0, 1.1], [27.0, -28.8, 0.8]]:
		var p := pt(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], q[0]])
	_matas([[pt(5.0, 0.32), pt(17.0, -0.05), 1.3], [pt(26.8, -0.3), pt(38.8, -0.55), 0.9], [pt(43.9, -0.7), pt(48.4, -0.8), 0.9], [pt(16.6, -6.0), pt(14.9, -14.5), 0.6], [pt(23.4, -13.0), pt(21.6, -30.0), 0.7]], 7101)

# ---------------- the middle: grey gates, the small house, the big sheds behind ----------------
func _suelo_medio_tb() -> void:
	_acera_tb(57.0, 101.6)
	for r: Array in [[57.3, 65.6], [74.5, 77.0], [90.8, 96.0]]:
		_vado_tb(r[0], r[1])
	_lay([pt(57.0, -1.5), pt(65.3, -1.4), pt(65.3, -15.8), pt(56.2, -15.8)], "cemento_viejo", 0.02)
	_no_furniture(ccw([pt(57.0, -1.4), pt(101.0, -1.0), pt(101.0, -47.0), pt(55.0, -46.0)]))

func _obra_medio_tb() -> void:
	_machon_tb(56.355, 0.84, 3.7)
	_porton_tb(57.2, 61.4, 3.55, 0x9aa3a7, 0x79838a)
	_machon_tb(61.4, 0.6, 3.8, "beis", 0xb7a581)
	_porton_tb(62.0, 65.55, 3.35, 0x9aa3a7, 0x79838a)
	var top := _nave_tb(65.555, 72.65, -8.3, 3.95, "ladrillo_tb", 0x9c8672)
	_huecos_tb(pt(65.555, fr(65.555)), pt(72.65, fr(72.65)), top)
	_muro_tb(72.65, 74.15, 3.1)
	_chimenea_tb(70.2, -3.2, 5.2)
	# the little porch with its tiles, over the dark gate
	top = _cara_tb(pt(74.15, fr(74.15)), pt(77.3, fr(77.3)), 3.0, "revoco", 0x9b5a40, [[0.45, 2.75, 2.6, 0x4a4f53, 0x33383a]])
	_tejadillo_tb(pt(74.15, fr(74.15)), pt(77.3, fr(77.3)), top + 0.14, -0.5, 0.28, 0.24)
	_muro_tb(77.3, 82.045, 3.0)
	_contador_tb(80.4)
	_bloque_tb(77.6, 81.2, -1.5, -5.2, 3.3)
	_tubo_tb(80.2, -2.2, 4.9)
	# the small grey house: its front steps down to the north
	_galpon_tb([pt(82.05, fr(82.05) - 0.26), pt(88.25, fr(88.25) - 0.26), pt(88.9, -9.0), pt(81.7, -9.0)], 3.25, "revoco", "blanco_o", 0xb0a898, false)
	_cara_tb(pt(82.05, fr(82.05)), pt(85.5, fr(85.5)), 3.8, "gris", 0xb0a898)
	_cara_tb(pt(85.5, fr(85.5)), pt(88.25, fr(88.25)), 3.4, "gris", 0xb0a898)
	_ventana_tb(82.9, 1.4, 1.15, 1.15)
	_cinta(pt(82.05, fr(82.05)), pt(88.25, fr(88.25)), -0.4, 0.55, 0.012, "cemento_o")
	_canto(pt(82.05, fr(82.05)), pt(88.25, fr(88.25)), 0.55, 0.0, 0.012, "cemento_o")
	# its porch, wider, with the dark gate
	top = _cara_tb(pt(88.255, fr(88.255)), pt(93.05, fr(93.05)), 3.0, "revoco", 0x9b5a40, [[2.645, 4.595, 2.55, 0x43484b, 0x2f3335]])
	_tejadillo_tb(pt(88.255, fr(88.255)), pt(93.05, fr(93.05)), top + 0.14, -2.2, 0.34, 0.55)
	_machon_tb(93.05, 0.5, 2.8)
	_porton_tb(93.55, 95.95, 2.5, 0x6f93b5, 0x587893)
	_muro_tb(95.95, 101.45, 3.05)
	face(pt(96.0, fr(96.0)), pt(99.0, fr(99.0)))           # the ivy over the wall
	var y := _h(pt(96.5, fr(96.5)))
	for q: Rect2 in [Rect2(0.05, 1.1, 1.5, 2.25), Rect2(1.4, 1.9, 0.9, 1.4), Rect2(2.2, 2.5, 0.6, 0.75)]:
		box(q.position.x, y + q.position.y, -0.34, q.size.x, q.size.y, 0.46 + 0.05 * q.size.x, "seto_o")
	home()
	# the sheds behind the small house, and the big ones across the yards
	_bloque_tb(81.7, 87.0, -9.1, -17.4, 3.0, "revoco")
	_galpon_tb([pt(59.0, -16.1), pt(72.2, -16.2), pt(71.95, -28.4), pt(58.8, -28.4)], 4.5, "ladrillo_tb", "fibro", 0x7d7468, false)
	_galpon_tb([pt(64.7, -28.5), pt(71.9, -28.5), pt(71.4, -47.9), pt(64.4, -47.5)], 3.9, "ladrillo_tb", "fibro", 0x7d7468, false)
	_galpon_tb([pt(54.5, -41.6), pt(64.3, -41.8), pt(64.2, -47.4), pt(54.1, -47.0)], 2.8, "ladrillo_tb", "fibro", 0x7d7468, false)
	_bloque_tb(72.4, 88.8, -17.8, -34.9, 4.7)
	_bloque_tb(88.95, 101.2, -17.8, -31.2, 4.2, "ladrillo_tb", "blanco_o")
	home()
	var up := maxf(_h(pt(72.4, -17.8)), _h(pt(88.8, -17.8))) + 4.7
	for r: Array in [[80.2, 83.4], [84.4, 85.6], [86.4, 87.4]]:       # the strips of red sheet of the big roof
		roof([_t3(pt(r[0], -24.0), up + 0.05), _t3(pt(r[1], -24.0), up + 0.05), _t3(pt(r[1], -34.6), up + 0.05), _t3(pt(r[0], -34.6), up + 0.05)], "rojo_o")
	_tapia_tb([Vector2(61.3, -15.9), Vector2(61.75, -1.6)], 2.3)
	_tapia_tb([Vector2(72.9, -17.6), Vector2(73.3, -1.5)], 2.4)
	_tapia_tb([Vector2(89.6, -17.6), Vector2(89.6, -9.0)], 2.3)
	_tapia_tb([Vector2(101.0, -48.3), Vector2(89.2, -47.6), Vector2(71.6, -48.1)], 2.2)
	_tapia_tb([Vector2(89.2, -47.4), Vector2(89.2, -35.1)], 2.2)
	_tapia_tb([Vector2(101.5, -48.2), Vector2(101.5, -31.4)], 2.2)
	_poste_tb(NORTH_POLES[0])
	for q: Array in [[94.0, -15.2, 0.9], [97.0, -3.9, 0.7], [79.4, -13.6, 0.8], [67.6, -12.4, 0.8], [93.0, -39.5, 0.8]]:
		var p := pt(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], q[0]])
	_matas([[pt(66.0, -0.65), pt(74.0, -0.8), 0.9], [pt(77.6, -0.65), pt(81.8, -0.55), 0.8], [pt(96.4, -0.1), pt(101.2, 0.05), 0.7]], 7102)

static func _t3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- the last yards ----------------
func _suelo_norte_tb() -> void:
	# the pavement goes on, narrower, before the last nave, which comes further out
	var u := (NAVE_TB[2] - NAVE_TB[1] as Vector2).normalized()
	var out := Vector2(-u.y, u.x)
	var more := [NAVE_TB[0] + Vector2(0.0, 0.03), NAVE_TB[1] + out * 0.045 + Vector2(0.0, 0.03), NAVE_TB[1] + out * 0.045 + u * 28.8]
	var s1: float = (more[2] - A_TB).dot(U_TB)
	var near: Array = []
	for i in 9:
		var s := lerpf(s1, 101.6, i / 8.0)
		near.append(pt(s, canto(s) if s < 130.0 else filo(s)))
	_anden(PackedVector2Array(linea(101.6, 133.7, 0.012) + more + near), ALZA, "losas")
	var l: Array = []
	for s: float in [101.6, 110.0, 120.0, 129.8]:
		l.append(pt(s, canto(s) + 0.02))
	for s: float in [129.8, 101.6]:
		l.append(pt(s, filo(s) + 0.3))      # (well over the street: it lies a little higher, and from the road one sees under its edge)
	_lay(l, "calle_tb", 0.008)
	# (the cement of the last nave, 2.1 m wide and 14 mm up: entradas_norte.gd, lies over the edge of the street)
	l = []
	for s: float in [129.8, s1]:
		l.append(pt(s, filo(s) + 0.02))
	for s: float in [s1, 129.8]:
		l.append(pt(s, filo(s) + 0.75))
	_lay(l, "calle_tb", 0.022)
	for r: Array in [[102.0, 104.4], [116.6, 119.1], [130.7, 133.5]]:
		_vado_tb(r[0], r[1])
	_no_furniture(ccw([pt(101.6, -0.8), pt(130.0, 0.0), pt(126.0, -48.0), pt(101.6, -47.0)]))

func _obra_norte_tb() -> void:
	_machon_tb(101.45, 0.55, 3.2)
	_porton_tb(102.0, 104.4, 2.75, 0x2f5a46, 0x234536)
	_machon_tb(104.4, 0.7, 3.2)
	_muro_tb(105.1, 111.895, 3.15)
	_contador_tb(106.4)
	_nave_tb(111.9, 116.15, -6.4, 4.0, "ladrillo_tb", 0x9c8672)
	_chimenea_tb(113.0, -2.6, 5.1)
	_machon_tb(116.15, 0.45, 3.1)
	_porton_tb(116.6, 119.1, 2.65, 0x9aa3a7, 0xe4e6e2)
	_machon_tb(119.1, 0.45, 3.1)
	_muro_tb(119.55, 130.2, 3.15, "ladrillo_tb", 0x9c8672, 0.4)
	_contador_tb(121.2)
	_machon_tb(130.2, 0.5, 3.3)
	_porton_tb(130.7, 133.35, 2.95, 0x9aa3a7, 0x79838a)
	_machon_tb(133.35, 0.4, 3.3)
	# behind
	_bloque_tb(101.75, 114.2, -17.8, -31.9, 4.3)
	_galpon_tb([pt(114.35, -24.4), pt(124.5, -24.7), pt(126.1, -31.4), pt(114.35, -31.4)], 3.7, "ladrillo_tb", "cemento_viejo", 0x8f887b, false)
	_galpon_tb([pt(124.4, -18.5), pt(127.8, -18.8), pt(126.7, -24.5), pt(123.7, -24.5)], 2.8, "ladrillo_tb", "blanco_o", 0x8f887b, false)
	_bloque_tb(113.0, 125.6, -31.6, -39.9, 3.6)
	_bloque_tb(112.6, 117.4, -40.0, -49.6, 3.2)
	_tapia_tb([Vector2(101.95, -17.7), Vector2(101.95, -0.9)], 2.4)
	_tapia_tb([Vector2(114.7, -24.3), Vector2(115.6, -6.5)], 2.4)
	_tapia_tb([Vector2(128.1, -18.8), Vector2(130.4, -0.1)], 2.5)
	_tapia_tb([Vector2(124.4, -50.0), Vector2(125.8, -40.0)], 2.3)
	_tapia_tb([Vector2(126.3, -39.8), Vector2(127.3, -24.6)], 2.3)
	_tapia_tb([Vector2(112.4, -49.4), Vector2(101.7, -48.4)], 2.2)
	_tapia_tb([Vector2(124.3, -50.2), Vector2(117.6, -49.7)], 2.2)
	for s: float in NORTH_POLES:
		if s > 100.0:
			_poste_tb(s)
		else:                                            # (the middle's own pole: only where its wires end)
			var p := pt(s, fr(s) + 0.42)
			tops.append([_t3(p + N_TB * 0.38, _h(p) + 6.84), _t3(p - N_TB * 0.38, _h(p) + 6.84)])
	var q0 := pt(56.75, fr(56.75) + 0.42)
	var first := [_t3(q0 + N_TB * 0.38, _h(q0) + 6.84), _t3(q0 - N_TB * 0.38, _h(q0) + 6.84)]
	var end := (NAVE_TB[1] as Vector2).move_toward(NAVE_TB[2], 0.08)
	var last := [_t3(end + N_TB * 0.3, _h(end) + 6.1), _t3(end - N_TB * 0.3, _h(end) + 6.1)]
	_cables_tb([first] + tops + [last])
	for q: Array in [[118.4, -15.6, 1.0], [122.4, -20.2, 0.9], [126.0, -13.6, 0.9], [105.0, -41.6, 1.4], [109.6, -45.0, 0.9], [106.4, -9.0, 0.6]]:
		var p := pt(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], q[0]])
	_matas([[pt(105.4, 0.2), pt(111.6, 0.3), 0.9], [pt(119.8, 0.5), pt(130.0, 0.75), 0.8]], 7103)

# ---------------- the white house of the Calle de Tembleque ----------------
func _suelo_blanca_tb() -> void:
	var near: Array = []
	var c: Array[Vector2] = [Vector2(-262.6, -462.6), Vector2(-232.4, -526.0)]
	var side: Vector2 = (c[1] - c[0]).normalized().orthogonal()
	if side.dot(W2_TB) < 0.0:
		side = -side
	for t: float in [12.05, 28.6]:
		var q := Geometry2D.get_closest_point_to_segment(qt(t, 0.0), c[0], c[1])
		near.append(q + side * (lerpf(3.2, 3.75, q.distance_to(c[0]) / c[0].distance_to(c[1])) + 0.02))      # (the asphalt narrows to the south: world.gd, _ribbon)
	_anden(PackedVector2Array([qt(28.6, -0.012), qt(12.05, -0.012), near[0], near[1]]), ALZA, "losas")
	_lay([qt(16.9, 0.4), qt(9.4, 0.4), qt(11.0, 14.6), qt(16.9, 14.6)], "tierra_n4", 0.02)
	_lay([qt(27.5, 0.3), qt(24.3, 0.3), qt(24.3, 13.2), qt(17.4, 13.2), qt(17.1, 26.0), qt(26.2, 26.0), qt(27.4, 13.0)], "losas", 0.02)
	_no_furniture(ccw([qt(27.9, 0.2), qt(9.0, 0.2), qt(12.0, 14.0), qt(16.4, 27.0), qt(26.2, 28.0)]))

func _obra_blanca_tb() -> void:
	# from the north: the brick wall of the yard next door, its dark green gate, the white house, its grey gate
	_pared(qt(13.1, 0.0), qt(8.95, 0.0), 2.95, "ladrillo_tb")
	_pilar(qt(13.85, 0.0), qt(13.1, 0.0), 0.75, 2.75, 0.4, "revoco")
	face(qt(13.85, 0.0), qt(13.1, 0.0))                # (the pier's head is of brick)
	box(0.02, _span(qt(13.85, 0.0), qt(13.1, 0.0)).y + 2.823, -0.34, 0.71, 0.36, 0.38, "ladrillo_tb")
	home()
	_portalon(qt(17.0, 0.0), qt(13.85, 0.0), 2.75, 0x2c6b45, 0x234f36, 0.0, 0.06)
	_pilar(qt(17.435, 0.0), qt(17.0, 0.0), 0.435, 3.1, 0.4, "beis", 0xb7a581)
	ways_in.append(qt(15.4, -0.45))
	var a := qt(24.2, 0.0)
	var b := qt(17.44, 0.0)
	_galpon_tb([qt(24.2, 0.26), qt(17.44, 0.26), qt(17.44, 13.2), qt(24.2, 13.2)], 3.8, "revoco", "blanco_o", 0xdedbd2)
	var top := _cara_tb(a, b, 3.9, "blanco", 0xe6e3da)
	var ln := face(a, b)
	# its roof is one slope, up to the north: the wedge over the walls, the sheet with its edge, the gutter of the low side
	var hi := 0.68
	var deep := 13.15
	quad(Vector3(0, top + 0.07, 0.0), Vector3(ln, top + 0.07, 0.0), Vector3(ln, top + hi, 0.0), Vector3(0, top + 0.09, 0.0), "blanco", Vector3.BACK)
	quad(Vector3(0, top + 0.07, -deep), Vector3(ln, top + 0.07, -deep), Vector3(ln, top + hi, -deep), Vector3(0, top + 0.09, -deep), "revoco", Vector3.FORWARD)
	quad(Vector3(ln, top - 0.12, 0.0), Vector3(ln, top - 0.12, -deep), Vector3(ln, top + hi, -deep), Vector3(ln, top + hi, 0.0), "revoco", Vector3.RIGHT)
	quad(Vector3(0, top + 0.0, 0.0), Vector3(0, top + 0.0, -deep), Vector3(0, top + 0.09, -deep), Vector3(0, top + 0.09, 0.0), "revoco", Vector3.LEFT)
	roof([Vector3(-0.14, top + 0.1, 0.09), Vector3(ln + 0.09, top + hi + 0.03, 0.09), Vector3(ln + 0.09, top + hi + 0.03, -deep - 0.1), Vector3(-0.14, top + 0.1, -deep - 0.1)], "blanco_o")
	bar(Vector3(-0.14, top + 0.07, 0.07), Vector3(ln + 0.09, top + hi, 0.07), 0.05, 0.12, 0xcfd2d0)
	bar(Vector3(-0.2, top + 0.02, 0.1), Vector3(-0.2, top + 0.02, -deep), 0.12, 0.1, 0xd9dcda)
	var y := _span(a, b)
	box(0.0, y.x - 0.4, 0.004, ln, y.y - y.x + 0.75, 0.025, 0x8e9092)
	for t: float in [21.95, 19.0]:                     # two windows, their blinds down, black bars
		_reja_tb(24.2 - t, _h(qt(t, 0.0)) + 0.98, 1.27, 1.45, 0xd3d6d8)
	var g0 := _h(qt(22.6, 0.0))                        # the meter, the cable's box and its tube, up over the roof
	box(1.45, g0 + 1.2, 0.004, 0.4, 0.32, 0.05, 0xd9d6cb)
	box(1.5, g0 + 1.26, 0.05, 0.13, 0.14, 0.012, 0x2f3134)
	box(1.67, g0 + 1.26, 0.05, 0.13, 0.14, 0.012, 0x2f3134)
	box(1.4, g0 + 0.4, 0.004, 0.36, 0.26, 0.012, 0x9b9a92)
	box(1.2, g0 + 2.55, 0.004, 0.2, 0.34, 0.12, 0xb9bcb8)
	box(1.04, g0 + 2.7, 0.03, 0.09, 3.1, 0.09, 0x8b9094)
	home()
	_pilar(qt(24.5, 0.0), qt(24.205, 0.0), 0.295, 3.45, 0.4, "blanco", 0xdedbd2)
	_portalon(qt(27.6, 0.0), qt(24.5, 0.0), 2.75, 0x8b9599, 0x6f787c, 0.0, 0.06)
	_pilar(qt(28.02, 0.0), qt(27.6, 0.0), 0.42, 3.55, 0.45, "blanco", 0xdedbd2)
	face(qt(28.02, 0.0), qt(27.6, 0.0))
	box(-0.012, _span(qt(28.02, 0.0), qt(27.6, 0.0)).x - 0.4, 0.054, 0.444, 0.85, 0.012, 0x8e9092)
	home()
	ways_in.append(qt(26.0, -0.45))
	# the wooden pole of the corner
	var pole := qt(28.32, 0.1)
	drum(MapData.at(pole, -0.4), 0.12, 0.085, 7.6, 0x6b5240, 8)
	solid(MapData.at(pole, 3.4), Vector3(0.22, 7.2, 0.22))
	feet.append(pole)
	# the long bare wall of the empty lot, and round the back
	_pared(qt(26.9, 23.6), qt(27.98, 0.45), 2.7, "ladrillo_tb")
	_pared(qt(26.2, 29.4), qt(26.9, 23.6), 2.7, "ladrillo_tb")
	_pared(qt(16.3, 27.4), qt(26.2, 29.4), 2.2, "ladrillo_tb")
	_pared(qt(17.1, 13.4), qt(16.3, 27.4), 2.2, "ladrillo_tb")
	# the pool in its lawn
	face(qt(22.6, 16.4), qt(18.4, 16.4))
	var g := maxf(_span(qt(22.6, 16.4), qt(22.6, 23.8)).y, _span(qt(18.4, 16.4), qt(18.4, 23.8)).y) + 0.05
	box(0.0, g - 0.5, -7.4, 4.2, 0.55, 7.4, 0xe6dccb)
	box(0.5, g + 0.051, -6.9, 3.2, 0.02, 6.4, 0x3f8fb8)
	home()
	_matas([[qt(28.4, 2.0), qt(27.4, 22.0), 0.8], [qt(12.9, -0.2), qt(9.2, -0.2), 1.0]], 7104)
	var p := qt(13.0, 8.5)
	trees_put.append([p.x, p.y, 0, 0.8, 1.0])
