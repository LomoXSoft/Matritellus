extends "res://scripts/traseras_bodega.gd"
## The way out by the Carretera de Villacañas, past the petrol station by the roundabout (point 15 of the third round,
## guion/tercera_vuelta_urbana.html, for 0.6.4). The map had bare field on both sides. From Street View (November 2024),
## the IGN's aerial photo and Catastro's plots:
##   arboleda  the row of trees in its bed before the big white shed, the asphalt behind it, the white wall, the gate
##             between stone piers and the yard; the pairs of white bands across the lane that comes into town
##   campo     the farm tracks along the road, the mouth of the paved way, the scrub with its old trailer
##   nave_ne   the grey nave off that way, its dark yard and its stacks of wrapped goods
## The petrol station, its red marker, the parts shop and the roundabout with its two races are not touched. No rebake.

const PARTES_S := ["arboleda", "campo", "nave_ne"]
const EJE_S := [Vector2(574.4, -784.8), Vector2(622.3, -828.0), Vector2(729.6, -923.6)]     # the road, 10 m wide
const BANDAS_S := [36.5, 48.5, 86.7, 108.7, 137.8]          # along the road, from the roundabout's mouth (one more would fall between the map's two zebras)
const HILERA := [43.0, 48.6, 53.7, 59.4, 64.6, 70.3, 75.6, 81.0, 86.4, 90.6]
const NAVE_S := [Vector2(700.5, -788.0), Vector2(733.8, -803.8), Vector2(750.6, -772.3), Vector2(716.3, -754.8)]
const PATIO_S := [Vector2(682.0, -813.3), Vector2(714.9, -838.8), Vector2(719.5, -831.8), Vector2(730.6, -810.8), Vector2(734.2, -804.6)]
const FONDO_S := [Vector2(679.2, -794.7), Vector2(684.4, -780.0), Vector2(691.1, -764.9), Vector2(706.6, -770.9)]
const COBERTIZO_S := [Vector2(573.6, -869.5), Vector2(576.6, -878.9), Vector2(587.8, -874.9), Vector2(584.5, -865.6)]
const FAROLAS_S := [52.0, 86.0, 120.0]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_S:
		var place = load("res://scripts/salida_villacanas.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	_mats["asfalto_oscuro"] = W._tmat(0x4d5359, "asphalt", 3.4)
	_mats["chapa_nave"] = _glow(Tex.mat("painted_plaster_wall", Color(1.02, 1.08, 1.14)), 0.07)
	_mats["techo_nave"] = _sheets(Color(1.05, 1.12, 1.18))
	_mats["tapia_blanca"] = _glow(_blocks(Color(1.5, 1.47, 1.4)), 0.16)
	_mats["piedra"] = Tex.mat("painted_plaster_wall", Color(0.62, 0.54, 0.43))
	for i in range(1, EJE_S.size()):
		lane.append([EJE_S[i - 1], EJE_S[i], 5.0])
	super.build_part(world, which)
	name = "SalidaVillacanas_" + which
	what = "the way out to Villacañas, " + which

## `s` metres along the road from the roundabout's mouth, `n` metres to the left of who leaves the town (the north-west)
static func v(s: float, n: float) -> Vector2:
	var a: Vector2 = EJE_S[0]
	var b: Vector2 = EJE_S[1]
	var first := a.distance_to(b)
	if s > first:
		s -= first
		a = EJE_S[1]
		b = EJE_S[2]
	var u := (b - a).normalized()
	return a + u * s + Vector2(u.y, -u.x) * n

# ---------------- the trees, the white wall and the yard ----------------
func _suelo_arboleda() -> void:
	var front := [v(38.3, 13.3), v(64.4, 13.3), v(91.4, 13.3), v(94.5, 5.25), v(108.0, 5.25), Vector2(632.0, -866.0), Vector2(624.7, -863.4), Vector2(625.5, -856.9), Vector2(612.5, -845.4), v(64.5, 19.2), v(38.3, 19.2)]
	_lay(front, "asfalto_viejo", 0.02)
	_no_furniture(ccw(front))
	var bed := [v(41.0, 8.75), v(64.4, 8.75), v(91.0, 8.75), v(91.0, 12.9), v(64.4, 12.9), v(41.0, 12.9)]
	_lay(bed, "arcen", 0.03)
	_no_furniture(ccw(bed))
	var yard := [Vector2(612.1, -845.8), Vector2(624.6, -857.2), Vector2(623.5, -861.9), Vector2(604.2, -868.7), Vector2(588.0, -874.5), Vector2(584.7, -865.3), Vector2(584.4, -851.4), Vector2(590.0, -851.6), Vector2(599.6, -841.0), Vector2(608.9, -849.0)]
	_lay(yard, "tierra_n4", 0.02)
	_no_furniture(ccw(yard))
	for s: float in BANDAS_S:                     # (paint: over the asphalt, on the lane that comes in)
		for k: float in [0.0, 1.15]:
			home()
			_lay_map(ccw([v(s + k, 0.45), v(s + k + 0.5, 0.45), v(s + k + 0.5, 4.6), v(s + k, 4.6)]), 0.022, "blanco")

func _obra_arboleda() -> void:
	# the bed: a low wall of concrete to the road, kerbstones to the asphalt behind, the rail before its far half
	_pared(v(41.0, 8.72), v(64.3, 8.72), 0.42, "gris", 0xa9a498, 0.2)
	_pared(v(64.6, 8.72), v(91.0, 8.72), 0.42, "gris", 0xa9a498, 0.2)
	for i in 50:
		var a := v(41.0 + i, 13.05)
		var b := v(41.94 + i, 13.05)
		var y := _span(a, b)
		var ln := face(a, b)
		box(0.0, y.x - 0.2, -0.13, ln, y.y - y.x + 0.38, 0.13, 0xb4afa3 if i % 3 else 0xa39e92)
	home()
	_quitamiedos(v(66.0, 8.45), v(90.0, 8.45))
	for i in HILERA.size():
		var p := v(HILERA[i], 10.6 + 0.35 * sin(i * 2.3))
		trees_put.append([p.x, p.y, 0, 0.86 + 0.13 * sin(i * 4.1), float(i) * 1.7])
	# the white wall of the yard, the gate between its two stone piers, the wall round the back
	_pared(Vector2(612.55, -845.4), Vector2(624.6, -856.1), 2.75, "tapia_blanca", 0xb9b5aa)
	_pilar(Vector2(624.55, -856.05), Vector2(625.6, -857.0), 0.95, 3.1, 0.9, "piedra", 0x8f8674)
	_portalon(Vector2(625.05, -857.35), Vector2(624.2, -861.2), 2.6, 0xe6e6e1, 0xb9bcbe)
	_pilar(Vector2(624.3, -861.2), Vector2(624.0, -862.1), 0.95, 3.1, 0.9, "piedra", 0x8f8674)
	_pared(Vector2(623.3, -862.35), Vector2(604.27, -869.1), 2.3, "revoco")
	_pared(Vector2(604.2, -869.12), Vector2(588.0, -874.85), 2.3, "revoco")
	var hi := -INF
	for p: Vector2 in COBERTIZO_S:
		hi = maxf(hi, _h(p))
	_caja(COBERTIZO_S, hi + 3.2, "gris", "fibro", 0x8b9396)
	_camion(v(74.0, 16.9), v(82.4, 16.9))
	# a board on two posts, its back to the town, and the rubbish container
	var c := v(93.2, 10.6)
	home()
	var u := (v(93.2, 11.6) - v(93.2, 10.6)).normalized()
	var y0 := _h(c)
	for k: float in [-1.3, 1.3]:
		var q := c + u * k
		drum(Vector3(q.x, y0 - 0.3, q.y), 0.06, 0.06, 3.5, 0x7f878a, 7)
		feet.append(q)
	face(c - u * 1.6, c + u * 1.6)
	box(0.0, y0 + 1.15, 0.07, 3.2, 2.0, 0.05, 0xe4e4de)
	box(0.0, y0 + 1.15, 0.12, 3.2, 2.0, 0.03, 0x4d6a55)
	solid(_xf * Vector3(1.6, y0 + 1.6, 0.0), Vector3(3.2, 3.2, 0.3), _xf.basis.get_euler().y)
	home()
	var d := v(91.6, 14.2)
	var yd := _h(d)
	face(v(90.7, 14.2), v(92.5, 14.2))
	box(0.0, yd + 0.12, -1.1, 1.8, 1.15, 1.1, 0xb8b096)
	box(-0.04, yd + 1.27, -1.14, 1.88, 0.16, 1.18, 0x3f8a4a)
	solid(_xf * Vector3(0.9, yd + 0.7, -0.55), Vector3(1.8, 1.4, 1.1), _xf.basis.get_euler().y)
	home()
	_matas([[v(42.0, 9.4), v(63.8, 9.4), 0.7], [v(65.0, 9.5), v(90.4, 9.5), 0.7], [Vector2(612.8, -846.0) + Vector2(0.35, 0.05), Vector2(624.0, -856.0) + Vector2(0.35, 0.05), 1.0], [Vector2(622.0, -863.2), Vector2(590.0, -874.6), 0.7], [Vector2(590.0, -871.5), Vector2(618.0, -861.8), 0.8]], 1501)

## the guard rail from a to b, its face to who has a on the left
func _quitamiedos(a: Vector2, b: Vector2) -> void:
	var parts := maxi(1, roundi(a.distance_to(b) / 4.0))
	for k in parts:
		var p := a.lerp(b, float(k) / parts)
		var q := a.lerp(b, float(k + 1) / parts)
		var w2 := (q - p).normalized()
		w2 = Vector2(-w2.y, w2.x)
		var out := Vector3(w2.x, 0, w2.y)
		var p3 := MapData.at(p)
		var q3 := MapData.at(q)
		home()
		bar(p3 + Vector3.UP * 0.6, q3 + Vector3.UP * 0.6, 0.022, 0.31, 0x9aa2a5)
		for h: float in [0.51, 0.69]:
			bar(p3 + Vector3.UP * h + out * 0.03, q3 + Vector3.UP * h + out * 0.03, 0.05, 0.1, 0xb3babc)
		cbox(p3 - out * 0.075 + Vector3.UP * 0.2, Vector3(0.09, 1.1, 0.09), 0x8b9396)
		solid(MapData.at((p + q) * 0.5, 0.35), Vector3(p.distance_to(q) + 0.03, 1.1, 0.14), -(q - p).angle())
	runs.append([a, b])

## a parked lorry with a flat bed, its cab at b
func _camion(a: Vector2, b: Vector2) -> void:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b).x
	box(0.0, y + 0.95, -2.3, ln - 2.4, 0.16, 2.3, 0x5b6064)
	box(0.0, y + 0.86, 0.005, ln - 2.4, 0.12, 0.03, 0xb8463a)
	box(0.2, y + 0.6, -1.6, ln - 0.8, 0.3, 0.9, 0x34373a)
	box(ln - 2.2, y + 0.55, -2.25, 2.1, 2.05, 2.2, 0xdfe1de)
	box(ln - 0.13, y + 1.6, -2.1, 0.05, 0.75, 1.9, 0x2f3a42)
	box(ln - 1.5, y + 1.6, -0.06, 1.0, 0.7, 0.03, 0x2f3a42)
	for x: float in [1.3, ln - 1.5]:
		for z: float in [-2.2, -0.42]:
			box(x - 0.42, y + 0.02, z, 0.84, 0.84, 0.32, 0x26282a)
	solid(_xf * Vector3(ln / 2.0 - 1.1, y + 0.6, -1.15), Vector3(ln - 2.2, 1.1, 2.3), _xf.basis.get_euler().y)
	solid(_xf * Vector3(ln - 1.15, y + 1.3, -1.15), Vector3(2.1, 2.6, 2.3), _xf.basis.get_euler().y)
	home()

# ---------------- the fields ----------------
func _suelo_campo() -> void:
	# the farm tracks beyond the ditch, on both sides
	for r: Array in [[76.0, 205.0, -9.6, -13.2], [113.0, 205.0, 13.0, 9.6]]:
		var one: Array = []
		var two: Array = []
		for i in 6:
			var s := lerpf(r[0], r[1], i / 5.0)
			one.append(v(s, r[2]))
			two.push_front(v(s, r[3]))
		_lay(one + two, "tierra_n4", 0.02)
		_no_furniture(ccw(one + two))
	var mouth := [v(55.0, -5.25), v(64.4, -5.25), v(74.5, -5.25), v(74.0, -9.4), Vector2(641.0, -820.2), Vector2(646.6, -813.7), Vector2(643.3, -809.9), Vector2(635.6, -814.9), Vector2(627.3, -819.3), v(57.5, -8.8)]
	_lay(mouth, "cemento_viejo", 0.02)
	_no_furniture(ccw(mouth))
	var bare := [Vector2(617.0, -809.5), Vector2(626.6, -817.0), Vector2(635.2, -813.0), Vector2(642.6, -808.4), Vector2(650.0, -801.6), Vector2(640.0, -799.0), Vector2(628.0, -793.0), Vector2(618.0, -800.0)]
	_lay(bare, "tierra_n4", 0.02)
	_no_furniture(ccw(bare))

func _obra_campo() -> void:
	for q: Array in [[Vector2(624.5, -802.5), 3.6, 1.0], [Vector2(632.0, -800.5), 2.8, 0.8], [Vector2(628.0, -809.0), 2.3, 0.6]]:
		var p: Vector2 = q[0]
		ball(Vector3(p.x, _h(p) - 0.2, p.y), q[1], "tierra_n4", float(q[2]) / float(q[1]), 12, 6)
		solid(Vector3(p.x, _h(p) + float(q[2]) * 0.3, p.y), Vector3(float(q[1]) * 1.2, float(q[2]) * 0.8, float(q[1]) * 1.2))
	# green posts with their white bands at the mouth of the paved way
	for p: Vector2 in [v(54.4, -8.7), v(75.2, -8.7)]:
		home()
		var y := _h(p)
		drum(Vector3(p.x, y - 0.2, p.y), 0.1, 0.1, 1.15, 0x2f7a4c, 9)
		for h: float in [0.45, 0.72]:
			drum(Vector3(p.x, y + h, p.y), 0.108, 0.108, 0.12, 0xf1f1ea, 9)
		solid(Vector3(p.x, y + 0.45, p.y), Vector3(0.2, 1.1, 0.2))
		feet.append(p)
	# the old low trailer left in the scrub
	var a := Vector2(623.0, -769.9)
	var b := Vector2(636.0, -777.7)
	var ln := face(a, b)
	var g := _span(a, b)
	box(0.0, g.y + 0.62, -2.4, ln, 0.18, 2.4, 0x7d5a44)
	for z: float in [-2.0, -0.6]:
		box(0.15, g.y + 0.4, z, ln - 0.3, 0.22, 0.16, 0x5d4538)
	for x: float in [1.0, 2.1, ln - 1.4]:
		box(x, g.x - 0.1, -2.1, 0.5, g.y - g.x + 0.55, 1.8, 0x3d342e)
	box(ln - 0.3, g.y + 0.8, -2.4, 0.1, 1.1, 2.4, 0x6d5140)
	solid(_xf * Vector3(ln / 2.0, (g.x + g.y) / 2.0 + 0.4, -1.2), Vector3(ln, g.y - g.x + 1.0, 2.4), _xf.basis.get_euler().y)
	home()
	for q: Array in [[613.0, -792.0, 0.6], [608.5, -781.0, 0.75], [641.0, -789.0, 0.55]]:
		trees_put.append([q[0], q[1], 0, q[2], float(q[0])])
	for s: float in FAROLAS_S:
		var p := v(s, -8.75)
		var taken := false
		for l: Vector3 in W.lamp_spots:
			taken = taken or Vector2(l.x, l.z).distance_to(p) < 12.0
		for l: Dictionary in W.lamp_bodies:
			taken = taken or Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 12.0
		if not taken:
			_commit()
			_lamp(p)
			home()
			_commit()
	_matas([[v(78.0, -9.0), v(203.0, -9.0), 0.7], [v(80.0, -14.0), v(203.0, -14.0), 0.6], [v(112.0, 9.0), v(203.0, 9.0), 0.7], [v(114.0, 13.6), v(203.0, 13.6), 0.6], [v(44.0, -9.2), v(53.5, -9.2), 0.5], [v(42.0, -12.0), v(52.0, -12.5), 0.6],
		[Vector2(622.0, -768.0), Vector2(637.0, -776.6), 0.6], [Vector2(645.0, -796.0), Vector2(660.0, -784.0), 0.7], [Vector2(612.0, -775.0), Vector2(640.0, -765.0), 0.8]], 1502)

# ---------------- the nave ----------------
func _suelo_nave_ne() -> void:
	var yard := [Vector2(679.0, -810.2), PATIO_S[0], PATIO_S[1], PATIO_S[2], PATIO_S[3], PATIO_S[4], NAVE_S[1], NAVE_S[0], Vector2(706.6, -770.9), FONDO_S[2], FONDO_S[1], FONDO_S[0], Vector2(677.5, -801.7)]
	_lay(yard, "asfalto_oscuro", 0.02)
	_no_furniture(ccw(yard))
	var gravel := [Vector2(657.4, -803.0), Vector2(661.0, -804.6), Vector2(668.0, -810.0), Vector2(678.9, -813.0), Vector2(678.9, -810.2), Vector2(677.4, -801.7), Vector2(678.9, -794.8), Vector2(681.0, -787.4), Vector2(678.4, -776.6), Vector2(669.2, -791.6)]
	_lay(gravel, "cemento_viejo", 0.02)
	_no_furniture(ccw(gravel))
	_no_furniture(ccw(NAVE_S))

func _obra_nave_ne() -> void:
	var hi := -INF
	for p: Vector2 in NAVE_S:
		hi = maxf(hi, _h(p))
	var top := hi + 6.4
	_caja(NAVE_S, top, "chapa_nave", "techo_nave", 0xb9c2c8)
	var mid: Vector2 = ((NAVE_S[0] as Vector2) + NAVE_S[2]) / 2.0
	# to the yard: three wide mouths, one of them open and dark; to the way: a door and its row of windows
	var l := _lado(NAVE_S[0], NAVE_S[1], mid)
	var ln := face(l[0], l[1])
	var y := _span(l[0], l[1]).y
	for i in 3:
		_chapa(3.0 + i * 11.4, y + 0.04, 6.4, 4.4, [0x2f3336, 0x8d9aa3, 0x8d9aa3][i], 0x6d787f, 0.03)
	l = _lado(NAVE_S[3], NAVE_S[0], mid)
	ln = face(l[0], l[1])
	y = _span(l[0], l[1]).y
	for i in 6:
		box(3.0 + i * 4.3, y + 2.2, 0.005, 2.5, 1.1, 0.03, 0x33414b)
		box(2.92 + i * 4.3, y + 2.1, 0.005, 2.66, 0.08, 0.06, 0xd7dadb)
	_chapa(ln - 6.6, y + 0.04, 4.6, 4.0, 0x2f3336, 0x6d787f, 0.03)
	home()
	for r: Array in [[0.3, 0.46], [0.56, 0.72]]:                    # the two strips of skylights
		var a: Vector2 = (NAVE_S[0] as Vector2).lerp(NAVE_S[1], 0.5).lerp((NAVE_S[3] as Vector2).lerp(NAVE_S[2], 0.5), r[0])
		var b: Vector2 = (NAVE_S[0] as Vector2).lerp(NAVE_S[1], 0.5).lerp((NAVE_S[3] as Vector2).lerp(NAVE_S[2], 0.5), r[1])
		var rn := face(a, b)
		box(0.0, top + 0.03, -0.45, rn, 0.1, 0.9, 0x5f6b74)
	home()
	# the walls of the yard, open to the way by its apron
	_pared(PATIO_S[1], PATIO_S[0], 1.9, "tapia_blanca", 0xb9b5aa)
	for i in range(4, 1, -1):
		_pared(PATIO_S[i], PATIO_S[i - 1], 1.9, "tapia_blanca", 0xb9b5aa)
	for i in range(1, 4):
		_pared(FONDO_S[i - 1], FONDO_S[i], 1.9, "tapia_blanca", 0xb9b5aa)
	# the stacks, wrapped in white and blue
	var rng := RandomNumberGenerator.new()
	rng.seed = 1503
	for r: Array in [[Vector2(688.2, -811.6), Vector2(709.6, -828.2), 13], [Vector2(718.9, -826.6), Vector2(727.6, -810.6), 9]]:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var step: float = a.distance_to(b) / float(r[2])
		for i in int(r[2]):
			var p := a + (b - a).normalized() * step * i
			var q := a + (b - a).normalized() * (step * i + step - 0.16)
			var rn := face(p, q)
			var g := _span(p, q).x
			var h := 1.05 * rng.randi_range(1, 3)
			var hex: int = [0xe9ecec, 0xdfe6ea, 0xc3d6e4, 0xe9ecec][rng.randi() % 4]
			box(0.0, g + 0.16, -0.95, rn, h, 1.9, hex)
			box(-0.02, g + 0.02, -0.97, rn + 0.04, 0.14, 1.94, 0x9b7a56)
		var whole := face(a, b)
		solid(_xf * Vector3(whole / 2.0, _h(a.lerp(b, 0.5)) + 1.0, 0.0), Vector3(whole, 2.4, 1.9), _xf.basis.get_euler().y)
		home()
	var ca := Vector2(683.4, -811.2)
	var cb := Vector2(687.7, -807.2)
	var cn := face(ca, cb)
	var cy := _span(ca, cb).x
	box(0.0, cy + 0.02, -1.2, cn, 2.6, 2.4, 0x8f8374)
	for i in 8:
		box(0.2 + i * 0.7, cy + 0.15, 1.2, 0.3, 2.3, 0.04, 0x7f7466)
	solid(_xf * Vector3(cn / 2.0, cy + 1.3, 0), Vector3(cn, 2.6, 2.4), _xf.basis.get_euler().y)
	home()
	_matas([[Vector2(713.6, -838.6), Vector2(683.0, -814.4), 0.7], [Vector2(679.0, -793.0), Vector2(683.6, -780.0), 0.8], [Vector2(692.0, -764.2), Vector2(706.0, -769.7), 0.6]], 1504)
