extends "res://scripts/traseras_bodega.gd"
## The yards along the road to the hermitage, where the town ends in the south-west (the Camino de las Sierras, from the
## fork of the dirt track to the last nave: z 880 to 1185). The map had bare field there and a few loose blocks. From the
## IGN's aerial photo (where everything stands) and Street View (November 2024: what it looks like):
##   huerto_o  the plot in the fork, with its hedge and its pool; the long wall across the track; the hut on the east side
##   azul_o    the nave with the blue roof and its yard of concrete
##   norte_o   the brick yards, from the salmon shed to the nave with the grey gate
##   sur_o     the yards after it, the shed with the dark red gate, the cement house, the lane and the last nave
##   levante_o the east side: the walls of grey block, the sheds behind them, the corner of the lane and the white nave
## The map's own blocks there are left unpainted (quita_o) and stand here with their own shape; their solids are the
## map's. No rebake. (Texturas, 26 Dec 2026, for 0.6.7)

const PARTES_O := ["huerto_o", "azul_o", "norte_o", "sur_o", "levante_o"]
const CTRA_O := [Vector2(-681.7, 864.3), Vector2(-683.7, 887.1), Vector2(-694.3, 1085.3), Vector2(-702.9, 1262.9)]       # its middle, 7.5 m wide
const RAMAL_O := [Vector2(-694.3, 1085.3), Vector2(-682.5, 1100.4), Vector2(-515.3, 1175.2)]                               # the dirt lane to the east, 4 m
const PISTA_O := [Vector2(-683.7, 887.1), Vector2(-702.5, 908.6), Vector2(-726.5, 929.7), Vector2(-763.4, 943.5)]          # ...and the one to the west
## the line of the fronts, every one on it: west and east of the road, from the north down
const PONIENTE_O := [Vector2(-690.9, 906.2), Vector2(-692.6, 935.0), Vector2(-693.6, 948.5), Vector2(-694.6, 963.9), Vector2(-697.15, 1003.3), Vector2(-699.2, 1003.4), Vector2(-700.4, 1020.0), Vector2(-701.35, 1048.2),
	Vector2(-701.87, 1062.98), Vector2(-703.2, 1077.0), Vector2(-704.2, 1090.0), Vector2(-704.38, 1094.66), Vector2(-704.69, 1116.83), Vector2(-704.77, 1120.7), Vector2(-704.98, 1128.93), Vector2(-706.77, 1137.32), Vector2(-707.68, 1153.4), Vector2(-709.6, 1185.0)]
const LEVANTE_O := [Vector2(-681.6, 963.5), Vector2(-682.6, 994.0), Vector2(-682.71, 1001.98), Vector2(-681.9, 1006.0), Vector2(-681.77, 1011.1), Vector2(-681.6, 1014.97), Vector2(-682.45, 1026.55), Vector2(-684.17, 1046.0), Vector2(-685.27, 1064.39), Vector2(-686.4, 1070.5), Vector2(-687.4, 1081.6)]
## the corners of the map's own blocks that stand here with another face, and the middles of their two sloping roofs
const ESQUINAS_O := [Vector2(-669.27, 941.16), Vector2(-669.31, 934.32), Vector2(-660.21, 934.27), Vector2(-660.17, 941.1), Vector2(-680.56, 994.5), Vector2(-653.67, 1002.17), Vector2(-655.81, 1009.65), Vector2(-682.71, 1001.98),
	Vector2(-671.11, 1055.29), Vector2(-679.52, 1052.72), Vector2(-680.24, 1064.69), Vector2(-685.27, 1064.39), Vector2(-684.17, 1046), Vector2(-669.02, 1050.07), Vector2(-662.4, 1032.25), Vector2(-682.45, 1026.55),
	Vector2(-681.6, 1014.97), Vector2(-677.1, 1015.3), Vector2(-676.81, 1021.52), Vector2(-660.58, 1026.44), Vector2(-666.33, 1009.35), Vector2(-667.74, 1014.76), Vector2(-681.77, 1011.1), Vector2(-680.35, 1005.69),
	Vector2(-707.68, 1153.4), Vector2(-720.12, 1153.06), Vector2(-719.83, 1137.08), Vector2(-706.77, 1137.32), Vector2(-701.42, 1052.03), Vector2(-701.87, 1062.98), Vector2(-721.84, 1062.16), Vector2(-721.38, 1051.21),
	Vector2(-704.69, 1116.83), Vector2(-729.28, 1115.73), Vector2(-728.32, 1094.26), Vector2(-704.38, 1094.66), Vector2(-704.52, 1101.11), Vector2(-672.88, 1082.71), Vector2(-641.47, 1095.6), Vector2(-647.17, 1109.43),
	Vector2(-678.58, 1096.52), Vector2(-708.81, 1128.76), Vector2(-713.54, 1128.55), Vector2(-713.33, 1120.48), Vector2(-704.77, 1120.7), Vector2(-704.85, 1123.77), Vector2(-708.65, 1123.67), Vector2(-704.98, 1128.93)]
const AGUAS_O := [Vector2(-664.74, 937.71), Vector2(-706.83, 1126.3)]
const LUCES_O := {"azul_o": [Vector2(-695.75, 962.4)], "norte_o": [Vector2(-698.4, 1002.0), Vector2(-699.9, 1031.2)], "sur_o": [Vector2(-701.0, 1075.8), Vector2(-703.3, 1110.9), Vector2(-705.4, 1136.4)]}
## the trees along the road [z, how wide its crown is], each at its place in the aerial photo
const ARBOLES_O := {
	"huerto_o": [[941.4, 5.2, -1], [951.1, 7.0, -1], [960.0, 5.4, -1], [881.75, 7.0, 1], [895.6, 7.6, 1], [906.9, 5.4, 1], [915.0, 7.0, 1], [924.5, 5.4, 1], [934.25, 7.0, 1]],
	"azul_o": [[971.6, 6.4, -1], [985.2, 6.0, -1], [992.75, 6.8, -1], [1000.0, 6.0, -1]],
	"norte_o": [[1009.4, 4.0, -1], [1017.7, 6.6, -1], [1027.0, 6.6, -1], [1035.0, 4.4, -1], [1044.6, 5.2, -1], [1058.6, 4.4, -1]],
	"sur_o": [[1064.9, 7.2, -1], [1079.85, 4.0, -1], [1088.7, 6.6, -1], [1099.0, 5.2, -1], [1106.5, 5.8, -1], [1121.0, 5.6, -1], [1139.6, 7.2, -1], [1163.3, 6.2, -1], [1182.0, 6.8, -1]],
	"levante_o": [[981.9, 4.4, 1], [1003.8, 6.8, 1], [1016.0, 5.2, 1], [1023.8, 6.6, 1], [1034.8, 4.0, 1], [1056.35, 5.2, 1], [1064.0, 6.6, 1], [1075.3, 7.0, 1], [1110.0, 4.2, 1], [1121.0, 5.0, 1], [1133.2, 6.2, 1], [1153.9, 5.4, 1], [1163.3, 3.8, 1]]}
const CREMA_O := 0xd8cbb0

var ways_in: Array = []              # (the self-test) the spots before the gates, which must be open ground

# ---------------- what of the map is not painted ----------------
static func _de_o(p: Vector2) -> bool:
	for c: Vector2 in ESQUINAS_O:
		if absf(c.x - p.x) < 0.06 and absf(c.y - p.y) < 0.06:
			return true
	return false
static func quita_o(ends: Vector4) -> bool:
	return ends.x < -640.0 and ends.y > 930.0 and ends.y < 1160.0 and MapData.town == "" and _de_o(Vector2(ends.x, ends.y)) and _de_o(Vector2(ends.z, ends.w))
static func quita_techo_o(r: Array) -> bool:
	return MapData.town == "" and _de_o(Vector2(r[2], r[3])) and _de_o(Vector2(r[4], r[5]))
static func quita_aguas_o(r: Array) -> bool:
	return MapData.town == "" and AGUAS_O.any(func(c: Vector2) -> bool: return c.distance_to(Vector2(r[0], r[1])) < 0.1)

## where a dirt track meets this road there are no white bars (pasos_cebra.gd asks)
static func sin_paso(p: Vector2) -> bool:
	return MapData.town == "" and (p.distance_squared_to(CTRA_O[1]) < 1.0 or p.distance_squared_to(CTRA_O[2]) < 1.0)

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_O:
		var place = load("res://scripts/corrales.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	_mats["seto_o"] = W._tmat(0x476b35, "leaf", 1.1)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["malla_o"] = _velo_o(Color(0.16, 0.34, 0.24, 0.32))
	_mats["malla_gris_o"] = _velo_o(Color(0.6, 0.62, 0.6, 0.2))
	_mats["bloque_o"] = _glow(_blocks(Color(0.98, 0.95, 0.9)), 0.04)
	_mats["bloque_beis_o"] = _glow(_blocks(Color(1.34, 1.14, 0.84)), 0.06)
	_mats["ladrillo_o"] = _tinte_o(Color(1.0, 0.83, 0.74))
	_mats["zocalo_o"] = _tinte_o(Color(0.74, 0.8, 0.96))          # (the old brick at the foot of the cream nave)
	_mats["salmon_o"] = _tinte_o(Color(1.1, 1.12, 1.16))
	_mats["crema_o"] = _glow(Tex.mat("painted_plaster_wall", Color(1.02, 0.95, 0.8)), 0.05)
	_mats["cemento_o"] = Tex.mat("painted_plaster_wall", Color(0.7, 0.67, 0.6))
	_mats["piedra_o"] = Tex.mat("painted_plaster_wall", Color(0.6, 0.53, 0.43))
	_mats["azul_o"] = _sheets(Color(0.5, 0.74, 1.02))
	_mats["rojo_o"] = _sheets(Color(0.74, 0.42, 0.4))
	_mats["blanco_o"] = _sheets(Color(1.3, 1.32, 1.34))
	for l: Array in [CTRA_O, RAMAL_O, PISTA_O]:
		for i in range(1, l.size()):
			lane.append([l[i - 1], l[i], 3.75 if l == CTRA_O else 2.0])
	for q: Array in ARBOLES_O.get(which, []):
		var side := int(q[2])
		var edge := borde(q[0], side)
		trees_put.append([edge + 1.75 * side, q[0], 0, clampf(float(q[1]) / 4.4, 0.8, 1.55), fmod(float(q[0]) * 1.7, TAU)])
	super.build_part(world, which)
	name = "Corrales_" + which
	what = "the yards along the road to the hermitage, " + which
	for p: Vector2 in LUCES_O.get(which, []):
		_lamp(p)
		home()
		_commit()

static func _velo_o(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	return m
static func _tinte_o(c: Color) -> StandardMaterial3D:
	var orange: String = Tex.pick("brick_orange")
	return Tex.mat(orange, c if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)

# ---------------- where things are ----------------
static func _en_linea(l: Array, z: float) -> Vector2:
	for i in range(1, l.size()):
		if z <= (l[i] as Vector2).y or i == l.size() - 1:
			var a: Vector2 = l[i - 1]
			var b: Vector2 = l[i]
			return a.lerp(b, (z - a.y) / (b.y - a.y))
	return l[0]
## the front's line at that z: west, east
static func po(z: float) -> Vector2:
	return _en_linea(PONIENTE_O, z)
static func le(z: float) -> Vector2:
	return _en_linea(LEVANTE_O, z)
## the x of the asphalt's edge there (side -1 west, 1 east)
static func borde(z: float, side: int) -> float:
	return _en_linea(CTRA_O, z).x + 3.76 * side

## the front's line from z0 to z1, its corners with it, the left end first as it is seen from the road
static func tramo(side: int, z0: float, z1: float) -> Array:
	var l: Array = PONIENTE_O if side < 0 else LEVANTE_O
	var out: Array = [_en_linea(l, z0)]
	for p: Vector2 in l:
		if p.y > z0 + 0.3 and p.y < z1 - 0.3:
			out.append(p)
	out.append(_en_linea(l, z1))
	if side < 0:
		out.reverse()
	return out

# ---------------- pieces ----------------
func _muro_o(side: int, z0: float, z1: float, tall: float, key, cap := 0x9c8672) -> void:
	var l := tramo(side, z0, z1)
	for i in range(1, l.size()):
		_pared(l[i - 1], l[i], tall, key, cap)

## the gate from z0 to z1 of the line, shut; the concrete before it down to the road
func _porton_o(side: int, z0: float, z1: float, tall: float, hex: int, frame: int, back := 0.06) -> void:
	var l := tramo(side, z0, z1)
	_portalon(l[0], l[-1], tall, hex, frame, 0.0, back)
	ways_in.append(((l[0] as Vector2) + l[-1]) / 2.0 + Vector2(-1.5 * side, 0.0))

## a pier on the line, `wide` along it from z0
func _machon_o(side: int, z0: float, wide: float, tall: float, key, cap := 0xb0a898) -> void:
	var l := tramo(side, z0, z0 + wide)
	_pilar(l[0], l[-1], (l[0] as Vector2).distance_to(l[-1]), tall, 0.4, key, cap)

## the ground from the road's edge to the fronts; a strip of it (a gate's concrete) goes a little higher
func _anden_o(side: int, z0: float, z1: float, key: String, lift := 0.02) -> void:
	var l: Array = []
	var far := tramo(side, z0, z1)
	if side < 0:
		far.reverse()
	for q: Vector2 in far:
		l.append(q)
	var near: Array = []
	for z: float in [z1] + [1085.3, 887.1].filter(func(k): return k < z1 - 0.3 and k > z0 + 0.3) + [z0]:
		near.append(Vector2(borde(z, side), z))
	_lay(l + near, key, lift)
	if lift < 0.025:
		_no_furniture(ccw(l + near))

## the road's own earth verge, over the strip of paving the map draws beside every road, and its slope down to the field
func _arcen_o(side: int, z0: float, z1: float, key := "arcen", lift := 0.02, bank := true) -> void:
	var near: Array = []
	var far: Array = []
	var stops: Array = [z0]
	for k: float in [887.1, 1085.3]:
		if k > z0 + 0.3 and k < z1 - 0.3:
			stops.append(k)
	stops.append(z1)
	for z: float in stops:
		near.append(Vector2(borde(z, side), z))
		far.append(Vector2(borde(z, side) + 2.1 * side, z))
	if bank:
		_bank(far.duplicate(), Vector2(side, 0.0), key)
	far.reverse()
	_lay(near + far, key, lift)

func _seto_o(a: Vector2, b: Vector2, h: float, back: float, deep := 0.7) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.6))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var run := face(p, q)
		var up := h + 0.13 * sin(i * 2.1 + a.y)
		box(-0.02, y.x - 0.3, -back - deep, run + 0.04, y.y - y.x + up + 0.16, deep, "seto_o")
		box(0.04, y.y + up - 0.14, -back - deep * 0.86, run - 0.08, 0.16, deep * 0.74, "seto_o")
	home()

## posts and green mesh on a low wall, along a-b
func _malla_o(a: Vector2, b: Vector2, low: float, tall: float, key := "malla_o", iron := 0x27503a) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.6))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q).y
		var run := face(p, q)
		_delante(-0.12)
		quad(Vector3(0, y + low, 0), Vector3(run, y + low, 0), Vector3(run, y + tall, 0), Vector3(0, y + tall, 0), key, Vector3.BACK)
		for v: float in [low + 0.08, (low + tall) / 2.0, tall - 0.03]:
			box(0.0, y + v, -0.012, run, 0.03, 0.024, iron)
		box(-0.03, y + low - 0.25, -0.03, 0.06, tall - low + 0.3, 0.06, iron)
		if i == n - 1:
			box(run - 0.03, y + low - 0.25, -0.031, 0.06, tall - low + 0.3, 0.062, iron)
		solid(_xf * Vector3(run / 2.0, y + tall / 2.0, 0), Vector3(run, tall, 0.1), _xf.basis.get_euler().y)
	home()

func _alto_o(ring: Array) -> float:
	var hi := -INF
	for p: Vector2 in ring:
		hi = maxf(hi, _h(p))
	return hi

## a shed `tall` over the highest ground of its front (its first two corners)
func _cobertizo_o(ring: Array, tall: float, key, lid: String, cap := 0x6a5f55) -> float:
	var top := maxf(_h(ring[0]), _h(ring[1])) + tall
	_caja(ring, top, key, lid, cap)
	return top

## a nave with its two slopes, solid
func _nave_o(ring: Array, tall: float, rise: float, key, lid: String) -> float:
	var eave := _alto_o(ring) + tall
	_barn(ring, eave, rise, key, lid)
	var lo := INF
	for p: Vector2 in ring:
		lo = minf(lo, _h(p))
	var list := PackedVector3Array()
	for p: Vector2 in ring:
		list.append(Vector3(p.x, lo - 1.0, p.y))
		list.append(Vector3(p.x, eave, p.y))
	var hull := ConvexPolygonShape3D.new()
	hull.points = list
	var shape := CollisionShape3D.new()
	shape.shape = hull
	_solids().add_child(shape)
	return eave

func _matas_o(side: int, z0: float, z1: float, d0: float, step: float, seed_n: int) -> void:
	var l: Array = []
	var z := z0
	while z < z1:
		var to := minf(z + 12.0, z1)
		l.append([Vector2(borde(z, side) + d0 * side, z), Vector2(borde(to, side) + d0 * side, to), step])
		z = to
	_matas(l, seed_n)

# ---------------- the plot in the fork ----------------
func _suelo_huerto_o() -> void:
	_anden_o(-1, 906.4, 963.9, "tierra_n4")
	var mouth := [Vector2(-690.9, 906.0), Vector2(-694.0, 906.9), Vector2(-696.6, 904.4), Vector2(-690.3, 897.6), Vector2(-688.3, 900.5)]
	_lay(mouth, "cemento_viejo", 0.034)
	_arcen_o(-1, 867.0, 905.9, "tierra_n4", 0.02, false)
	_arcen_o(1, 867.0, 962.0)
	_no_furniture(ccw(mouth))
	_lay([Vector2(-714.0, 939.6), Vector2(-698.4, 939.6), Vector2(-699.0, 960.9), Vector2(-713.9, 960.9)], "losas", 0.02)

func _obra_huerto_o() -> void:
	# along the road: a low wall of beige blocks, the hedge behind its green mesh
	var l := tramo(-1, 906.6, 963.6)
	for i in range(1, l.size()):
		_pared(l[i - 1], l[i], 0.85, "bloque_beis_o", 0xb7a581)
		_malla_o(l[i - 1], l[i], 0.92, 1.95)
		_seto_o(l[i - 1], l[i], 2.15, 0.34)
	# the brown gate in the corner and the wall along the track; behind it, three big bushes
	_pilar(Vector2(-693.95, 906.6), Vector2(-690.9, 906.3), 0.4, 2.35, 0.4, "bloque_beis_o", 0xb7a581)
	_portalon(Vector2(-693.55, 906.55), Vector2(-691.3, 906.33), 2.1, 0x6b4c38, 0x4d372a)
	_pilar(Vector2(-691.3, 906.33), Vector2(-690.9, 906.3), 0.4, 2.35, 0.4, "bloque_beis_o", 0xb7a581)
	var back := [Vector2(-711.1, 924.9), Vector2(-710.5, 923.0), Vector2(-699.2, 914.7), Vector2(-694.0, 907.0)]
	for i in range(1, back.size()):
		_pared(back[i - 1], back[i], 2.1, "bloque_beis_o", 0xb7a581)
	for i in range(1, 4):
		var side := [Vector2(-714.3, 960.9), Vector2(-712.6, 943.0), Vector2(-712.0, 937.2), Vector2(-711.1, 924.9)]
		_pared(side[i - 1], side[i], 1.7, "crema_o", 0xb7a581)
	for q: Array in [[-701.7, 917.8, 1.0], [-705.6, 921.4, 1.1], [-709.0, 925.4, 0.7]]:
		trees_put.append([q[0], q[1], 0, q[2], q[1]])
	# the pool, and the long low annex by the hedge
	home()
	var hs: Array = [Vector2(-709.6, 942.2), Vector2(-702.3, 942.2), Vector2(-702.3, 953.0), Vector2(-709.6, 953.0), Vector2(-706.0, 947.5)].map(_h)
	var g: float = float(hs.max()) + 0.03         # (level with its highest corner: the plot slopes, and the paving came over the water)
	var foot: float = float(hs.min()) - 0.3
	box(-709.6, foot, 942.2, 7.3, g + 0.06 - foot, 10.8, 0xe6dccb)
	box(-709.1, g + 0.055, 942.7, 6.3, 0.02, 9.8, 0x3f8fb8)
	_cobertizo_o([Vector2(-694.9, 955.2), Vector2(-694.35, 942.4), Vector2(-697.6, 942.4), Vector2(-698.1, 955.2)], 2.3, "crema_o", "blanco_o", 0xd8d2c4)
	# across the track: the salmon wall with its two gates, the silos behind
	var w := [Vector2(-722.8, 922.5), Vector2(-720.25, 920.0), Vector2(-712.8, 913.1), Vector2(-703.9, 904.6), Vector2(-697.0, 893.75), Vector2(-690.9, 883.3)]
	for i in range(1, w.size()):
		var a: Vector2 = w[i - 1]
		var b: Vector2 = w[i]
		if i == 3 or i == 5:                      # (the gates: a green one on the bend, a grey one by the road)
			var u := (b - a).normalized()
			var m := a.distance_to(b) / 2.0
			_pared(a, a + u * (m - 1.9), 2.2, "salmon_o")
			_portalon(a + u * (m - 1.9), a + u * (m + 1.9), 2.15, 0x3f7550 if i == 3 else 0x8c959a, 0x5b6468)
			_pared(a + u * (m + 1.9), b, 2.2, "salmon_o")
		else:
			_pared(a, b, 2.2, "salmon_o")
	_pared(Vector2(-690.9, 883.25), Vector2(-694.7, 880.35), 2.2, "salmon_o")
	for t: Array in [[-712.4, 890.6, 1.25, 5.2], [-714.9, 895.4, 1.05, 4.4]]:
		home()
		var y := _h(Vector2(t[0], t[1]))
		for k in 4:
			drum(Vector3(float(t[0]) + 0.75 * float(t[2]) * cos(k * PI / 2.0 + 0.6), y - 0.3, float(t[1]) + 0.75 * float(t[2]) * sin(k * PI / 2.0 + 0.6)), 0.06, 0.06, 1.8, ACERO, 6)
		drum(Vector3(t[0], y + 0.7, t[1]), 0.2, t[2], 1.1, 0x9aa5ad, 14)
		drum(Vector3(t[0], y + 1.8, t[1]), t[2], t[2], float(t[3]) - 1.8, 0xb4bdc2, 14)
		drum(Vector3(t[0], y + float(t[3]), t[1]), t[2], 0.2, 0.7, 0xa3aeb5, 14)
		solid(Vector3(t[0], y + 2.4, t[1]), Vector3(float(t[2]) * 1.8, 5.4, float(t[2]) * 1.8))
	# the hut on the east side, on its foot of stone
	var hut := [Vector2(-669.31, 934.32), Vector2(-669.27, 941.16), Vector2(-660.17, 941.1), Vector2(-660.21, 934.27)]
	var eave := _nave_o(hut, 2.55, 0.95, "crema_o", "rojo_o")
	for i in 4:
		var s := _lado(hut[i], hut[(i + 1) % 4], Vector2(-664.7, 937.7))
		var run := face(s[0], s[1])
		box(-0.05, _span(s[0], s[1]).x - 0.4, 0.004, run + 0.1, _span(s[0], s[1]).y - _span(s[0], s[1]).x + 0.95, 0.05, "piedra_o")
		if i == 0:
			_win(run / 2.0 - 0.6, eave - 1.75, 1.2, 1.0, 0.35, 0.0, true)
		elif i == 3:
			_puerta(run / 2.0 - 0.45, _span(s[0], s[1]).y + 0.05, 0.9, 2.05, 0x5d4332, 0xc9bda5)
			_win(1.4, eave - 1.75, 1.0, 1.0, 0.6, 0.0, true)
	home()
	_matas_o(1, 878.0, 961.0, 1.0, 0.75, 6701)
	_matas_o(1, 878.0, 930.0, 3.0, 0.8, 6702)
	_matas_o(-1, 908.0, 963.0, 0.5, 1.1, 6703)
	_matas([[Vector2(-711.6, 912.6), Vector2(-697.2, 895.4), 0.9], [Vector2(-698.8, 913.9), Vector2(-710.0, 922.1), 0.9]], 6704)

# ---------------- the nave with the blue roof ----------------
const AZUL_R_O := [Vector2(-717.1, 961.7), Vector2(-701.9, 963.2), Vector2(-704.5, 994.4), Vector2(-719.2, 992.7)]
func _suelo_azul_o() -> void:
	_anden_o(-1, 963.9, 973.4, "tierra_n4")
	_anden_o(-1, 973.4, 983.75, "cemento_viejo", 0.024)
	_anden_o(-1, 983.75, 1003.2, "tierra_n4")
	var yard := [po(964.2), po(983.0), po(1003.2), Vector2(-719.9, 1002.6), Vector2(-719.2, 992.7), Vector2(-704.5, 994.4), Vector2(-701.9, 963.2)]
	_lay(yard, "cemento_viejo", 0.024)
	_no_furniture(ccw(yard))
	_no_furniture(ccw(AZUL_R_O))

func _obra_azul_o() -> void:
	for r: Array in [[964.3, 973.0], [984.15, 1003.0]]:
		_muro_o(-1, r[0], r[1], 0.7, "crema_o", 0xb7a581)
		var l := tramo(-1, r[0], r[1])
		_malla_o(l[0], l[-1], 0.77, 1.95)
	for z: float in [973.0, 983.75]:
		_machon_o(-1, z, 0.42, 2.2, "crema_o", 0xb7a581)
	ways_in.append(po(978.4) + Vector2(2.0, 0.0))
	ways_in.append(po(978.4) + Vector2(-2.5, 0.0))
	_pared(Vector2(-701.7, 962.9), po(964.0), 1.6, "crema_o", 0xb7a581)
	_pared(po(1003.1), Vector2(-719.9, 1002.6), 1.9, "salmon_o")
	MapData.outlines.append(PackedVector2Array(AZUL_R_O))          # (the little map, and the dry plants)
	var eave := _nave_o(AZUL_R_O, 4.75, 0.95, "crema_o", "azul_o")
	var s := _lado(AZUL_R_O[1], AZUL_R_O[2], Vector2(-711.0, 978.0))
	var ln := face(s[0], s[1])
	var y := _span(s[0], s[1])
	box(-0.1, eave - 0.32, 0.004, ln + 0.2, 0.34, 0.1, 0x2f62a8)
	for v: float in [0.0, 4.55, 9.1, 12.6, 17.0, 21.9, 26.6, ln - 0.18]:
		box(v, y.x - 0.3, 0.004, 0.18, eave - y.x, 0.07, 0x2f62a8)
	for q: Array in [[4.73, 4.37], [12.78, 4.22], [17.18, 4.72]]:
		_chapa(float(q[0]) + 0.1, y.y - 0.12, float(q[1]) - 0.2, 3.75, 0x3a78c0, 0x2f62a8, 0.012)
	for x: float in [1.7, 10.4, 23.6, 28.4]:
		_win(x, y.y + 1.15, 1.15, 0.95, 0.0, 0.0, true)
	home()
	_matas_o(-1, 964.0, 972.6, 0.6, 1.0, 6711)
	_matas_o(-1, 984.6, 1003.0, 0.6, 1.0, 6712)

# ---------------- the brick yards ----------------
const PIE_N_O := [[1010.4, 1014.0], [1039.6, 1042.8], [1049.9, 1053.7]]       # the gates' concrete
func _suelo_norte_o() -> void:
	_anden_o(-1, 1003.5, 1063.0, "tierra_n4")
	for r: Array in PIE_N_O:
		_anden_o(-1, r[0], r[1], "cemento_viejo", 0.034)
	for r: Array in [[Vector2(-700.3, 1009.6), Vector2(-701.6, 1047.6), Vector2(-720.6, 1046.8), Vector2(-724.3, 1021.0), Vector2(-724.6, 1009.0)]]:
		_lay(r, "tierra_n4", 0.02)
		_no_furniture(ccw(r))

func _obra_norte_o() -> void:
	# the salmon shed with its tiled edge and its window
	var a := po(1009.4)
	var b := po(1003.45)
	var top := _cobertizo_o([a, b, Vector2(-724.3, 1002.4), Vector2(-724.6, 1008.7)], 2.9, "salmon_o", "fibro", 0xa65f45)
	var ln := face(a, b)
	box(-0.05, top - 0.1, 0.004, ln + 0.1, 0.17, 0.16, 0xa65f45)
	_win(ln * 0.46, top - 2.05, 1.2, 1.0, 0.5, 0.0, true)
	home()
	_machon_o(-1, 1009.4, 1.0, 2.6, "ladrillo_o")
	_porton_o(-1, 1010.4, 1014.0, 2.35, 0x3f7550, 0x2f5a3c)
	_muro_o(-1, 1014.0, 1019.6, 2.4, "ladrillo_o")
	# the taller shed in the wall, a row of gaps under its roof
	a = po(1030.0)
	b = po(1019.6)
	top = _cobertizo_o([a, b, Vector2(-707.4, 1019.3), Vector2(-707.9, 1029.8)], 3.75, "ladrillo_o", "fibro", 0x7d7468)
	ln = face(a, b)
	for i in 14:
		box(0.35 + i * (ln - 0.7) / 14.0, top - 0.5, 0.004, 0.3, 0.2, 0.012, 0x3a2f2a)
	home()
	_muro_o(-1, 1030.0, 1039.1, 2.45, "ladrillo_o")
	_machon_o(-1, 1039.1, 0.5, 2.75, "cemento_o")
	_porton_o(-1, 1039.6, 1042.8, 2.5, 0x2f6a44, 0x25523a)
	_machon_o(-1, 1042.8, 0.5, 2.75, "cemento_o")
	_muro_o(-1, 1043.3, 1048.2, 2.45, "ladrillo_o")
	# the pinkish nave: its grey gate, a barred window
	a = po(1063.0)
	b = po(1048.2)
	top = _cobertizo_o([a, b, Vector2(-721.2, 1047.3), Vector2(-721.88, 1062.2)], 3.45, "salmon_o", "fibro", 0x4c423c)
	ln = face(a, b)
	var y := _span(a, b).y
	_chapa(ln - 5.5, _h(b) + 0.02, 3.7, 3.0, 0x8b949a, 0x6b7479, 0.012)
	ways_in.append(po(1051.9) + Vector2(1.5, 0.0))
	_win(2.4, y + 1.25, 1.5, 1.05, 0.0, 0.0, true)
	home()
	# the sheds at the back of the yards, their wall to the fields
	_cobertizo_o([Vector2(-720.0, 1046.6), Vector2(-720.0, 1028.2), Vector2(-726.2, 1028.0), Vector2(-726.9, 1046.6)], 2.7, "ladrillo_o", "fibro")
	_cobertizo_o([Vector2(-721.95, 1058.3), Vector2(-721.4, 1049.8), Vector2(-727.3, 1049.5), Vector2(-727.7, 1058.2)], 2.7, "ladrillo_o", "rojo_o")
	_pared(Vector2(-724.65, 1008.8), Vector2(-725.6, 1028.0), 2.3, "ladrillo_o")
	trees_put.append([-714.6, 1031.6, 0, 1.0, 1.0])
	_matas_o(-1, 1004.0, 1062.0, 0.5, 1.0, 6721)
	_matas([[po(1019.0) + Vector2(0.3, 0), po(1014.4) + Vector2(0.3, 0), 0.7], [po(1038.8) + Vector2(0.3, 0), po(1020.0) + Vector2(0.3, 0), 0.8], [po(1062.5) + Vector2(0.3, 0), po(1054.4) + Vector2(0.3, 0), 0.7]], 6722)

# ---------------- the yards after it ----------------
## the front of the cream nave: the corrugated edge of its roof, the cream sheet over the gate with its lamp, the gate's
## row of panes and its wicket, the gutter's pipes and the brick that shows at the foot (x from its south corner)
func _nave_crema_o(ln: float, y: Vector2, top: float) -> void:
	var x0 := 5.0
	var w := 4.6
	var g := y.y - 0.05
	var iron := 0x8d989f
	box(-0.14, top - 0.05, 0.036, ln + 0.28, 0.07, 0.17, 0x4c423c)
	for k in roundi(ln / 0.3):
		box(k * 0.3 + 0.06, top + 0.02, 0.037, 0.16, 0.06, 0.2, 0x6b625a)
	_chapa(x0, g, w, 3.05, 0x98a3aa, iron, 0.012)
	for k in 18:                                       # the row of panes at the top of the gate
		box(x0 + 0.12 + k * 0.245 + (0.06 if k > 8 else 0.0), g + 2.72, 0.06, 0.19, 0.26, 0.03, 0x59656b if k % 4 else 0xb9b7a4)
	box(x0 + w / 2.0 - 0.04, g, 0.06, 0.08, 3.05, 0.035, iron)
	for q: Rect2 in [Rect2(0.42, 0.06, 0.05, 2.0), Rect2(1.35, 0.06, 0.05, 2.0), Rect2(0.42, 2.06, 0.98, 0.06)]:      # the wicket
		box(x0 + q.position.x, g + q.position.y, 0.062, q.size.x, q.size.y, 0.036, 0xc3cacd)
	box(x0 + 1.24, g + 0.95, 0.063, 0.06, 0.16, 0.06, 0x3a3d3f)
	var h0 := g + 3.16
	box(x0, h0, 0.004, w, top - 0.06 - h0, 0.03, 0xd9cf9f)
	for k in 23:
		box(x0 + 0.05 + k * 0.2, h0 + 0.02, 0.034, 0.08, top - 0.1 - h0, 0.018, 0xe6ddb2)
	for x: float in [x0 - 0.15, x0 + w + 0.02]:         # the two steel posts
		box(x, y.x - 0.3, 0.007, 0.13, top - 0.06 - y.x + 0.3, 0.07, iron)
	box(x0 + 2.75, top - 0.34, 0.052, 0.3, 0.12, 0.2, 0x4a4d50)
	box(x0 + 2.78, top - 0.36, 0.08, 0.24, 0.02, 0.15, 0xe8e6d8)
	for x: float in [0.06, 14.55]:                       # the pipes
		box(x, y.x - 0.2, 0.05, 0.08, top - 0.1 - y.x + 0.2, 0.08, 0x7d8488)
	# the plaster gone at the foot, and the low step of brick before the south part
	for q: Array in [[0.2, 0.9, 0.3], [1.1, 1.3, 0.2], [2.4, 0.8, 0.34], [3.2, 1.6, 0.18], [9.8, 2.2, 0.16], [12.0, 1.1, 0.24], [13.1, 1.4, 0.14]]:
		var hx: Vector2 = _span(po(1153.4 - q[0]), po(1153.4 - q[0] - q[1]))
		box(q[0], hx.x - 0.2, 0.004, q[1], hx.y - hx.x + 0.2 + q[2], 0.012, "zocalo_o")
	box(0.1, y.x - 0.3, 0.02, 4.7, _span(po(1153.3), po(1148.6)).y - y.x + 0.38, 0.42, "zocalo_o")
	# on the roof: three clear strips and the flue
	for x: float in [3.3, 7.4, 11.7]:
		box(x, top + 0.0, -8.6, 0.8, 0.06, 4.7, 0xd5dbd8)
	drum(Vector3(12.6, top, -1.1), 0.09, 0.09, 0.75, 0xb4b8b8, 8)
	drum(Vector3(12.6, top + 0.8, -1.1), 0.2, 0.03, 0.14, 0x3f4244, 8)

# ---------------- the wrought iron cross on its stone ----------------
const LAJAS_O := [0xa67a6c, 0x94705f, 0xb18c79, 0x8c7265, 0xb79d86, 0x80645b]
const LOSAS_O := [0x9b9081, 0xa99e8d, 0x8a8071]
## One side of the stone: flat stones of any shape with the pale joint between them, on the four corners given as they
## are seen (bottom left, bottom right, top right, top left). `holes`: niches, in metres along and up.
func _lajas_o(c: Array, nx: int, ny: int, seed_n: int, cols: Array, holes: Array = []) -> void:
	var n := ((c[1] - c[0]) as Vector3).cross(c[3] - c[0]).normalized()
	var wide := (c[0] as Vector3).distance_to(c[1])
	var tall := (c[0] as Vector3).distance_to(c[3])
	var at := func(p: Vector2, out: float) -> Vector3:
		return (c[0] as Vector3).lerp(c[1], p.x / wide).lerp((c[3] as Vector3).lerp(c[2], p.x / wide), p.y / tall) + n * out
	var xs := [0.0, wide]
	var ys := [0.0, tall]
	for h: Rect2 in holes:
		xs.append_array([h.position.x, h.end.x])
		ys.append_array([h.position.y, h.end.y])
	xs.sort()
	ys.sort()
	for i in range(1, xs.size()):
		for j in range(1, ys.size()):
			var m := Vector2(xs[i - 1] + xs[i], ys[j - 1] + ys[j]) / 2.0
			if ys[j] - ys[j - 1] > 0.001 and not holes.any(func(h: Rect2) -> bool: return h.has_point(m)):
				quad(at.call(Vector2(xs[i - 1], ys[j - 1]), 0.0), at.call(Vector2(xs[i], ys[j - 1]), 0.0), at.call(Vector2(xs[i], ys[j]), 0.0), at.call(Vector2(xs[i - 1], ys[j]), 0.0), 0xc8b79d, n)
	for h: Rect2 in holes:
		var q := [h.position, Vector2(h.end.x, h.position.y), h.end, Vector2(h.position.x, h.end.y)]
		quad(at.call(q[0], -0.16), at.call(q[1], -0.16), at.call(q[2], -0.16), at.call(q[3], -0.16), 0x2e2723, n)
		for i in 4:
			var a: Vector2 = q[i]
			var b: Vector2 = q[(i + 1) % 4]
			var into: Vector3 = at.call(h.get_center(), 0.0) - at.call((a + b) / 2.0, 0.0)
			quad(at.call(a, 0.0), at.call(b, 0.0), at.call(b, -0.16), at.call(a, -0.16), 0x6d5f52, into.normalized())
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var seeds: Array = []
	for j in ny:
		for i in nx:
			seeds.append(Vector2((i + 0.5 + (0.25 if j % 2 else -0.25) + rng.randf_range(-0.3, 0.3)) * wide / nx, (j + 0.5 + rng.randf_range(-0.3, 0.3)) * tall / ny))
	var near := 2.6 * maxf(wide / nx, tall / ny)
	for s: Vector2 in seeds:
		var poly := PackedVector2Array([Vector2(0.004, 0.0), Vector2(wide - 0.004, 0.0), Vector2(wide - 0.004, tall), Vector2(0.004, tall)])
		for o: Vector2 in seeds:
			if o == s or o.distance_to(s) > near:
				continue
			var to := (o - s).normalized()
			var lim := s.distance_to(o) / 2.0 - 0.011
			var cut := PackedVector2Array()
			for i in poly.size():
				var a := poly[i]
				var b := poly[(i + 1) % poly.size()]
				var da := (a - s).dot(to) - lim
				var db := (b - s).dot(to) - lim
				if da <= 0.0:
					cut.append(a)
				if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
					cut.append(a.lerp(b, da / (da - db)))
			poly = cut
			if poly.size() < 3:
				break
		var parts := [poly] if poly.size() > 2 else []
		for h: Rect2 in holes:
			var g := h.grow(0.012)
			var left: Array = []
			for p: PackedVector2Array in parts:
				left.append_array(Geometry2D.clip_polygons(p, PackedVector2Array([g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)])))
			parts = left
		var key: int = cols[rng.randi() % cols.size()]
		for p: PackedVector2Array in parts:
			var ids := Geometry2D.triangulate_polygon(p)
			for i in range(0, ids.size(), 3):
				tri(at.call(p[ids[i]], 0.012), at.call(p[ids[i + 1]], 0.012), at.call(p[ids[i + 2]], 0.012), key, n)

## a bent rod through those points of the cross's own plane
func _rizo_o(pts: Array, at: Vector3, k := 0.018, turn := Vector3.RIGHT) -> void:
	for i in range(1, pts.size()):
		var a: Vector2 = pts[i - 1]
		var b: Vector2 = pts[i]
		bar(at + turn * a.x + Vector3.UP * a.y, at + turn * b.x + Vector3.UP * b.y, k, k, 0x3b302b)
## a scroll: from `from`, round and in, `way` 1 or -1
static func _voluta_o(mid: Vector2, r: float, a0: float, turns: float, way: float) -> Array:
	var out: Array = []
	var n := ceili(turns * 9.0)
	for i in n + 1:
		var u := float(i) / n
		out.append(mid + Vector2.from_angle(a0 + way * TAU * turns * u) * r * lerpf(1.0, 0.3, u))
	return out

func _cruz_o() -> void:
	var mid := Vector2(-706.2, 1166.9)
	var out := Vector2(0.956, 0.292)
	var along := Vector2(out.y, -out.x)
	face(mid - along * 0.875 + out * 0.6, mid + along * 0.875 + out * 0.6)
	var g := INF
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		g = minf(g, _h(mid + along * 0.875 * q.x + out * 0.6 * q.y))
	var t := g + 1.15
	var b := [Vector3(0, g - 0.1, 0), Vector3(1.75, g - 0.1, 0), Vector3(1.75, g - 0.1, -1.2), Vector3(0, g - 0.1, -1.2)]
	var u := [Vector3(0.18, t, -0.15), Vector3(1.57, t, -0.15), Vector3(1.57, t, -1.05), Vector3(0.18, t, -1.05)]
	_lajas_o([b[0], b[1], u[1], u[0]], 6, 5, 11, LAJAS_O, [Rect2(0.32, 0.3, 0.17, 0.34), Rect2(0.72, 0.32, 0.17, 0.34)])
	_lajas_o([b[1], b[2], u[2], u[1]], 4, 5, 12, LAJAS_O)
	_lajas_o([b[2], b[3], u[3], u[2]], 6, 5, 13, LAJAS_O)
	_lajas_o([b[3], b[0], u[0], u[3]], 4, 5, 14, LAJAS_O)
	_lajas_o([u[0], u[1], u[2], u[3]], 5, 3, 15, LOSAS_O)
	solid(_xf * Vector3(0.875, g + 0.5, -0.6), Vector3(1.6, 1.3, 1.05), _xf.basis.get_euler().y)
	# the iron: an upright and its arms, scrolls in the four corners, a ring with its cross below, four feet
	var at := Vector3(0.875, t, -0.6)
	var iron := 0x3b302b
	box(at.x - 0.024, t, at.z - 0.024, 0.048, 1.98, 0.048, iron)
	box(at.x - 0.42, t + 1.48, at.z - 0.021, 0.84, 0.042, 0.042, iron)
	ball(at + Vector3(0, 2.0, 0), 0.036, iron, 1.3, 7, 5)
	for s: float in [-1.0, 1.0]:
		ball(at + Vector3(0.43 * s, 1.501, 0), 0.036, iron, 1.0, 7, 5)
		for v: float in [-1.0, 1.0]:
			var c := Vector2(0.115 * s, 1.501 + 0.115 * v)
			_rizo_o(_voluta_o(c, 0.085, (0.0 if s > 0.0 else PI) - 0.7 * s * v, 1.3, -s * v), at)
			_rizo_o([Vector2(0.2 * s, 1.501 + 0.02 * v), Vector2(0.2 * s, 1.501 + 0.08 * v)], at)
			_rizo_o([Vector2(0.02 * s, 1.501 + 0.2 * v), Vector2(0.08 * s, 1.501 + 0.2 * v)], at)
		_rizo_o([Vector2(0.03 * s, 1.27), Vector2(0.11 * s, 1.21), Vector2(0.16 * s, 1.08), Vector2(0.11 * s, 0.95), Vector2(0.03 * s, 0.89)], at)
		_rizo_o([Vector2(-0.17 * s, 1.25), Vector2(-0.05 * s, 1.14), Vector2(0.05 * s, 1.02), Vector2(0.17 * s, 0.91)], at, 0.015)
	for turn: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		_rizo_o([Vector2(0.02, 0.32), Vector2(0.06, 0.24), Vector2(0.075, 0.13), Vector2(0.13, 0.04), Vector2(0.2, 0.015), Vector2(0.235, 0.05), Vector2(0.21, 0.085)], at, 0.018, turn)
	solid(_xf * (at + Vector3(0, 1.0, 0)), Vector3(0.12, 2.0, 0.12), _xf.basis.get_euler().y)
	home()
	# the slab beside it
	face(Vector2(-706.05, 1170.3), Vector2(-705.75, 1168.35))
	box(0.0, _h(Vector2(-706.3, 1169.3)) - 0.2, -0.75, 1.9, 0.32, 0.7, 0xb5aa97)
	home()

const PIE_S_O := [[1066.7, 1073.8], [1090.6, 1095.2], [1111.4, 1120.4], [1137.7, 1148.7]]
func _suelo_sur_o() -> void:
	_anden_o(-1, 1063.0, 1128.9, "tierra_n4")
	_anden_o(-1, 1134.6, 1184.8, "tierra_n4")
	for r: Array in PIE_S_O:
		_anden_o(-1, r[0], r[1], "cemento_viejo", 0.034)
	var lane_w := [Vector2(borde(1128.9, -1), 1128.9), po(1128.95), Vector2(-731.0, 1129.3), Vector2(-742.0, 1127.6), Vector2(-742.0, 1132.9), Vector2(-731.0, 1134.4), po(1134.6), Vector2(borde(1134.6, -1), 1134.6)]
	_lay(lane_w, "tierra_n4", 0.02)
	_no_furniture(ccw(lane_w))
	_lay([Vector2(borde(1167.0, -1), 1167.0), Vector2(-705.2, 1166.3), Vector2(-706.3, 1169.9), Vector2(-705.1, 1174.0), Vector2(borde(1175.2, -1), 1175.2)], "cemento_viejo", 0.034)
	for r: Array in [[Vector2(-702.3, 1063.6), Vector2(-704.2, 1089.8), Vector2(-721.4, 1089.0), Vector2(-721.9, 1063.0)], [Vector2(-704.9, 1117.2), Vector2(-705.0, 1128.6), Vector2(-730.6, 1128.8), Vector2(-729.6, 1116.2)]]:
		_lay(r, "tierra_n4", 0.02)
		_no_furniture(ccw(r))

func _obra_sur_o() -> void:
	_muro_o(-1, 1063.0, 1066.8, 2.6, "ladrillo_o")
	_porton_o(-1, 1066.8, 1069.4, 2.4, 0x8fb9d0, 0x7299b0)
	_machon_o(-1, 1069.4, 0.8, 2.65, "ladrillo_o")
	_porton_o(-1, 1070.2, 1073.7, 2.5, 0x474d50, 0x33383a)
	_muro_o(-1, 1073.7, 1090.15, 2.6, "ladrillo_o")
	# the narrow shed with the dark red gate
	var a := po(1095.3)
	var b := po(1090.15)
	var top := _cobertizo_o([a, b, Vector2(-729.2, 1089.4), Vector2(-729.3, 1095.2)], 4.1, "cemento_o", "fibro", 0x8f8778)
	var ln := face(a, b)
	_chapa(0.75, _h(b) + 0.03, ln - 1.5, 3.45, 0x6d2f2b, 0x54231f, 0.012)
	box(ln / 2.0 + 0.4, _h(b) + 0.1, 0.03, 0.95, 1.95, 0.066, 0x7d3a34)
	ways_in.append(po(1092.7) + Vector2(1.5, 0.0))
	home()
	_muro_o(-1, 1095.3, 1107.2, 2.35, "ladrillo_o")
	_porton_o(-1, 1111.6, 1115.2, 2.35, 0x9aa4a8, 0x7b858a)
	_muro_o(-1, 1107.2, 1111.6, 2.35, "ladrillo_o")
	_machon_o(-1, 1115.2, 1.0, 2.5, "ladrillo_o")
	_porton_o(-1, 1116.2, 1120.6, 2.3, 0x9aa4a8, 0x7b858a)
	# the cement house, blind to the road, its tiled part and its pool behind
	a = po(1128.9)
	b = po(1120.6)
	top = _cobertizo_o([a, b, Vector2(-708.62, 1120.6), Vector2(-708.8, 1128.8)], 4.1, "cemento_o", "cemento_viejo", 0x9a9486)
	ln = face(a, b)
	box(-0.02, top - 0.85, 0.004, ln + 0.04, 0.07, 0.03, 0x8a8375)
	box(ln * 0.38, top - 3.4, 0.004, 0.035, 2.5, 0.012, 0x6d675b)
	home()
	_nave_o([Vector2(-708.9, 1128.7), Vector2(-714.3, 1128.5), Vector2(-714.2, 1119.0), Vector2(-708.8, 1119.0)], 2.7, 1.0, "crema_o", "tiles")
	var g := _h(Vector2(-727.0, 1122.0)) + 0.03
	box(-729.6, g - 0.35, 1117.3, 5.4, 0.42, 10.4, 0xe4e6e2)
	box(-729.0, g + 0.075, 1117.9, 4.2, 0.02, 9.2, 0x4aa0c4)
	_pared(Vector2(-705.1, 1128.95), Vector2(-731.0, 1129.1), 2.0, "crema_o")
	_pared(Vector2(-731.0, 1129.1), Vector2(-729.7, 1116.2), 2.0, "crema_o")
	# the sheds at the back
	_cobertizo_o([Vector2(-721.5, 1089.2), Vector2(-721.9, 1071.2), Vector2(-728.7, 1071.0), Vector2(-729.0, 1089.2)], 3.0, "ladrillo_o", "fibro")
	_cobertizo_o([Vector2(-722.2, 1069.0), Vector2(-722.0, 1058.6), Vector2(-727.8, 1058.4), Vector2(-728.4, 1069.0)], 2.6, "ladrillo_o", "fibro")
	_cobertizo_o([Vector2(-722.7, 1115.4), Vector2(-722.4, 1095.6), Vector2(-729.3, 1095.6), Vector2(-729.35, 1115.4)], 3.0, "ladrillo_o", "fibro")
	_pared(Vector2(-721.8, 1071.6), Vector2(-703.0, 1071.9), 1.9, "ladrillo_o")
	# the last nave, cream, its gate towards the south; the hedge of the garden after it
	a = po(1153.4)
	b = po(1137.35)
	top = _cobertizo_o([a, b, Vector2(-719.83, 1137.08), Vector2(-720.12, 1153.06)], 4.1, "crema_o", "fibro", 0x4c423c)
	ln = face(a, b)
	_nave_crema_o(ln, _span(a, b), top)
	ways_in.append(po(1146.1) + Vector2(1.5, 0.0))
	home()
	# wire mesh between grey posts: a thick hedge by the nave, then a green cloth and single cypresses
	var l := tramo(-1, 1153.7, 1184.8)
	_malla_o(l[0], l[-1], 0.0, 1.9, "malla_gris_o", 0x9aa09c)
	_seto_o(po(1160.6), po(1153.8), 2.3, 0.3, 0.9)
	var c0 := po(1166.1)
	var c1 := po(1160.9)
	for k in 5:                                        # the cloth, hung a little slack
		var p := c0.lerp(c1, k / 5.0)
		var q := c0.lerp(c1, (k + 1) / 5.0)
		var run := face(p, q)
		var up: float = [1.72, 1.58, 1.66, 1.56, 1.7][k]
		box(0.0, _span(p, q).x + 0.12, 0.02 + 0.012 * (k % 2), run, up, 0.012, 0x2f6b4b)
	home()
	for q: Array in [[1161.6, 0.42, 2.7], [1166.9, 0.62, 2.75], [1168.2, 0.4, 2.2], [1170.1, 0.5, 2.5], [1172.6, 0.6, 2.9], [1174.6, 0.5, 2.5], [1176.4, 0.55, 2.7], [1178.3, 0.6, 2.6], [1180.4, 0.55, 2.9], [1182.6, 0.6, 2.6], [1184.0, 0.5, 2.7]]:
		var p := po(q[0]) + Vector2(-0.85, 0.0)
		var foot := MapData.at(p, -0.2)
		drum(foot, q[1] * 0.8, q[1], q[2] * 0.45, "seto_o", 7)
		drum(foot + Vector3(0, q[2] * 0.45, 0), q[1], q[1] * 0.62, q[2] * 0.4, "seto_o", 7)
		drum(foot + Vector3(0, q[2] * 0.85, 0), q[1] * 0.62, 0.05, q[2] * 0.25, "seto_o", 7)
	_cruz_o()
	trees_put.append([-705.9, 1151.2, 1, 0.75, 0.6])                    # the little almond tree by the gate
	# its trunk is limed: a coat just over the trunk, which flares at the foot and narrows up (aspecto.gd, trunk_mesh)
	var cal := MapData.at(Vector2(borde(1139.6, -1) - 1.75, 1139.6), -0.2)
	var cal_h: float = W.trunk_h(0) + 0.4
	drum(cal, 0.362, 0.253, cal_h * 0.14, 0xe6e3d9, 10)
	drum(cal + Vector3(0, cal_h * 0.14, 0), 0.253, 0.238, cal_h * 0.27, 0xe6e3d9, 10)
	for q: Array in [[-709.6, 1103.2, 1.45], [-713.4, 1062.0 + 5.4, 0.9], [-726.0, 1139.0, 1.0]]:
		trees_put.append([q[0], q[1], 0, q[2], q[1]])
	_matas_o(-1, 1064.0, 1128.0, 0.5, 1.0, 6731)
	for q: Array in [[1149.2, 1166.6], [1175.6, 1184.0]]:                 # (none on the concrete)
		_matas_o(-1, q[0], q[1], 0.6, 0.6, 6732)
		_matas_o(-1, q[0], q[1], 2.0, 0.5, 6733)
		_matas_o(-1, q[0], q[1], 3.6, 0.5, 6735)
	_matas([[Vector2(-707.0, 1165.6), Vector2(-707.4, 1170.6), 0.35], [Vector2(-706.6, 1170.6), Vector2(-705.8, 1175.0), 0.4], [po(1184.0) + Vector2(0.5, 0), po(1154.0) + Vector2(0.5, 0), 0.45]], 6736)
	_matas([[po(1089.6) + Vector2(0.3, 0), po(1074.2) + Vector2(0.3, 0), 0.7], [po(1107.0) + Vector2(0.3, 0), po(1096.0) + Vector2(0.3, 0), 0.8], [po(1128.5) + Vector2(0.4, 0), po(1121.0) + Vector2(0.4, 0), 0.4]], 6734)

# ---------------- the east side ----------------
func _suelo_levante_o() -> void:
	_arcen_o(1, 962.0, 1082.6)
	_arcen_o(1, 1082.6, 1104.0, "tierra_n4", 0.03, false)
	_arcen_o(1, 1104.0, 1184.8)
	for r: Array in [[1011.4, 1014.8], [1027.2, 1030.6], [1066.4, 1070.5]]:
		_anden_o(1, r[0], r[1], "tierra_n4", 0.034)
	var slab := [Vector2(-682.3, 985.0), Vector2(-677.5, 985.6), Vector2(-679.3, 994.7), Vector2(-680.7, 994.4), Vector2(-682.5, 993.9)]
	_lay(slab, "cemento_viejo", 0.024)
	# the mouth of the lane, worn wide
	var mouth := [Vector2(borde(1082.6, 1), 1082.6), le(1081.6) + Vector2(-0.3, 1.0), Vector2(-681.6, 1095.6), Vector2(-678.9, 1097.4)]
	_lay(mouth + [Vector2(-680.9, 1098.6), Vector2(-683.3, 1096.5), Vector2(-690.0, 1087.6)], "tierra_n4", 0.02)
	_bank([Vector2(-688.4, 1089.7), Vector2(-683.3, 1096.5), Vector2(-680.9, 1098.6)], Vector2(-0.7, 0.7), "tierra_n4")
	_bank([Vector2(-680.9, 1098.6), Vector2(-678.9, 1097.4)], Vector2(0.5, 0.86), "tierra_n4")
	_bank([Vector2(borde(1089.7, 1) + 2.1, 1089.7), Vector2(borde(1104.0, 1) + 2.1, 1104.0)], Vector2(1.0, 0.0), "tierra_n4")

func _obra_levante_o() -> void:
	# the open plot: low walls of rough stone, the old gate between its posts
	_muro_o(1, 963.6, 973.3, 0.8, "piedra_o", 0x857a69)
	_muro_o(1, 976.9, 984.9, 0.8, "piedra_o", 0x857a69)
	_muro_o(1, 984.9, 993.9, 0.45, "piedra_o", 0xb4ada0)
	_porton_o(1, 973.3, 976.9, 1.25, 0x7c8488, 0x5d6569)
	for z: float in [973.3, 976.9]:
		home()
		var p := le(z)
		drum(Vector3(p.x, _h(p) - 0.3, p.y), 0.05, 0.05, 2.9, 0x6d757a, 7)
	bar(MapData.at(le(973.3), 2.55), MapData.at(le(976.9), 2.55), 0.06, 0.06, 0x6d757a)
	_pared(Vector2(-634.2, 966.6), le(963.55), 0.8, "piedra_o", 0x857a69)
	_pared(Vector2(-636.4, 984.0), Vector2(-634.2, 966.6), 0.8, "piedra_o", 0x857a69)
	# the cement nave: its front rises to the south; a barred window and the red door
	var ring := [Vector2(-680.56, 994.5), Vector2(-682.71, 1001.98), Vector2(-655.81, 1009.65), Vector2(-653.67, 1002.17)]
	var top := _cobertizo_o(ring, 2.95, "cemento_o", "fibro", 0x6f685c)
	var ln := face(ring[0], ring[1])
	quad(Vector3(0, top - 0.05, 0.004), Vector3(ln, top - 0.05, 0.004), Vector3(ln, top + 0.95, 0.004), Vector3(0, top + 0.1, 0.004), "cemento_o", Vector3.BACK)
	quad(Vector3(0, top - 0.05, -0.236), Vector3(ln, top - 0.05, -0.236), Vector3(ln, top + 0.95, -0.236), Vector3(0, top + 0.1, -0.236), "cemento_o", Vector3.FORWARD)
	quad(Vector3(0, top + 0.1, -0.24), Vector3(ln, top + 0.95, -0.24), Vector3(ln, top + 0.95, 0.008), Vector3(0, top + 0.1, 0.008), 0x6f685c, Vector3.UP)
	for k: float in [0.0, ln]:
		quad(Vector3(k, top - 0.05, -0.236), Vector3(k, top - 0.05, 0.004), Vector3(k, top + (0.1 if k == 0.0 else 0.95), 0.004), Vector3(k, top + (0.1 if k == 0.0 else 0.95), -0.236), "cemento_o", Vector3(-1 if k == 0.0 else 1, 0, 0))
	var y := _span(ring[0], ring[1]).y
	_win(1.1, y + 1.0, 1.5, 1.0, 0.0, 0.0, true)
	_puerta(4.7, y + 0.04, 1.55, 2.3, 0x7b332d, 0x5e2824)
	home()
	_pared(ring[1] + Vector2(0.35, 0.1), le(1005.9), 2.3, "bloque_o")
	# the sheds and the wall of grey blocks before them, all on one line
	_cobertizo_o([Vector2(-680.35, 1005.69), Vector2(-681.77, 1011.1), Vector2(-667.74, 1014.76), Vector2(-666.33, 1009.35)], 2.75, "bloque_o", "fibro", 0x7d7468)
	_porton_o(1, 1011.1, 1014.97, 2.3, 0x3f78b0, 0x2f5c8a)
	_cobertizo_o([Vector2(-681.6, 1014.97), Vector2(-682.45, 1026.55), Vector2(-676.85, 1025.0), Vector2(-677.1, 1015.3)], 2.7, "bloque_o", "fibro", 0x7d7468)
	_cobertizo_o([Vector2(-676.81, 1021.52), Vector2(-676.84, 1028.1), Vector2(-662.4, 1032.25), Vector2(-660.58, 1026.44)], 3.3, "bloque_o", "fibro", 0x7d7468)
	face(Vector2(-681.6, 1014.97), Vector2(-682.45, 1026.55))
	y = _h(Vector2(-682.3, 1022.8))
	box(7.35, y + 1.0, 0.004, 0.95, 1.15, 0.04, 0x5d4332)
	for k in 2:
		box(7.43 + k * 0.42, y + 1.08, 0.03, 0.36, 0.99, 0.03, 0x2d3a46)
	home()
	drum(Vector3(-676.0, _h(Vector2(-676.0, 1024.6)) + 3.2, 1024.6), 0.16, 0.16, 1.2, 0x9a8f80, 8)
	_machon_o(1, 1026.55, 0.75, 2.6, "bloque_o")
	_porton_o(1, 1027.3, 1030.4, 2.3, 0x5b4034, 0x43302a)
	_muro_o(1, 1030.4, 1046.0, 2.5, "bloque_o", 0x8f887b)
	_cobertizo_o([Vector2(-684.17, 1046.0), Vector2(-684.5, 1051.5), Vector2(-671.0, 1055.2), Vector2(-669.02, 1050.07)], 3.15, "bloque_o", "fibro", 0x7d7468)
	top = _cobertizo_o([Vector2(-684.5, 1051.5), Vector2(-685.27, 1064.39), Vector2(-680.24, 1064.69), Vector2(-679.52, 1052.9)], 3.5, "ladrillo_o", "fibro", 0x7d7468)
	# (the wall goes on before them, in the same blocks, and the brick shows over it)
	_cinta(Vector2(-684.5, 1051.5), Vector2(-685.27, 1064.39), -0.5, 2.5, 0.02, "bloque_o")
	_canto(Vector2(-684.5, 1051.5), Vector2(-685.27, 1064.39), 2.5, 0.0, 0.02, 0x8f887b)
	_muro_o(1, 1064.39, 1066.5, 2.5, "bloque_o", 0x8f887b)
	_porton_o(1, 1066.5, 1070.3, 2.4, 0x8b949a, 0x6b7479)
	_cobertizo_o([le(1071.0), le(1080.6), Vector2(-683.6, 1080.9), Vector2(-682.9, 1071.2)], 2.45, "bloque_o", "fibro", 0x8f887b)
	_muro_o(1, 1070.3, 1071.0, 2.45, "bloque_o", 0x8f887b)
	_muro_o(1, 1080.6, 1081.6, 2.45, "bloque_o", 0x8f887b)
	# round the corner, along the lane: old brick, and on to the nave
	_pared(le(1081.6), Vector2(-681.2, 1095.6), 2.3, "ladrillo_o")
	_pared(Vector2(-681.2, 1095.6), Vector2(-678.75, 1096.35), 2.3, "ladrillo_o")
	# the wall to the fields behind
	var far := [Vector2(-672.9, 1082.4), Vector2(-676.9, 1077.2), Vector2(-671.8, 1059.2), Vector2(-668.4, 1050.3), Vector2(-665.9, 1042.4), Vector2(-662.3, 1032.4)]
	for i in range(1, far.size()):
		_pared(far[i], far[i - 1], 2.2, "bloque_o", 0x8f887b)
	# the white nave
	var nave := [Vector2(-678.58, 1096.52), Vector2(-672.88, 1082.71), Vector2(-641.47, 1095.6), Vector2(-647.17, 1109.43)]
	var eave := _nave_o(nave, 5.1, 1.15, "gris", "blanco_o")
	for i in 4:
		var s := _lado(nave[i], nave[(i + 1) % 4], Vector2(-660.0, 1096.1))
		var run := face(s[0], s[1])
		var g := _span(s[0], s[1])
		for k in range(1, int(run / 5.0)):
			box(k * run / int(run / 5.0), g.x - 0.3, 0.004, 0.05, eave - g.x + 0.25, 0.012, 0x8f9391)
		if i == 2:
			_chapa(run / 2.0 - 2.4, g.y + 0.03, 4.8, 4.2, 0x8d9aa3, 0x6d787f, 0.02)
	home()
	for q: Array in [[-672.4, 1036.6, 0.95], [-668.4, 1041.0, 0.8], [-679.6, 1080.6, 1.0], [-681.0, 1087.6, 1.0]]:
		trees_put.append([q[0], q[1], 0, q[2], q[1]])
	_matas_o(1, 962.0, 1081.0, 0.8, 0.55, 6741)
	_matas_o(1, 962.0, 1081.0, 2.0, 0.6, 6742)
	_matas_o(1, 1106.0, 1185.0, 1.0, 0.5, 6743)
	_matas_o(1, 1106.0, 1185.0, 2.4, 0.7, 6744)
	_matas([[le(1031.0) + Vector2(-0.3, 0), le(1045.6) + Vector2(-0.3, 0), 0.6], [le(1015.4) + Vector2(-0.3, 0), le(1026.4) + Vector2(-0.3, 0), 0.6], [le(1047.0) + Vector2(-0.35, 0), le(1064.0) + Vector2(-0.35, 0), 0.7]], 6745)
