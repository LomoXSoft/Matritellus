extends "res://scripts/traseras_bodega.gd"
## The old Madrid–Cádiz road between the farmers' petrol station and the Calle del Buen Suceso, its west side (point 14 of
## the third round, guion/tercera_vuelta_urbana.html; the user, 24 Dec 2026: «Visto bueno y siguiente»). The map had bare
## field behind the trees. From Street View (November 2024), the IGN's aerial photo and Catastro's plots:
##   tapiales  the brick walls of the plot of the round tank, up along the dirt way to the back street, and what stands in it
##   solar     the open field, the dirt lane between the solar panels and the rubble plot, that plot's concrete slabs
##   turbera   the long brick wall and the peat yard behind it, with its rows of heaps
## The east side is fields, there as here, and the trees are the map's. Four races run along this road: nothing solid
## stands within eleven metres of its middle (prueba_industrial.gd). No rebake.

const PARTES_I := ["tapiales", "solar", "turbera"]
const EJE_I := [Vector2(621.5, -619.1), Vector2(649.6, -555.0), Vector2(678.1, -490.1), Vector2(730.1, -370.9)]    # the road, 11 m wide
const TANQUE_I := [628.0, -520.0, 4.75, 8.1]
const COBERTIZO := [Vector2(624.2, -536.6), Vector2(627.35, -537.95), Vector2(631.7, -527.7), Vector2(628.55, -526.4)]
const TURBA := [Vector2(566.2, -456.0), Vector2(604.2, -461.4), Vector2(614.0, -463.0), Vector2(618.5, -461.4), Vector2(628.5, -463.5), Vector2(658.2, -469.9), Vector2(686.0, -402.95), Vector2(649.8, -397.75), Vector2(626.4, -394.6), Vector2(579.6, -388.4), Vector2(566.0, -404.0), Vector2(560.0, -428.0)]
const MONTON := [Vector2(652.5, -428.0), Vector2(667.0, -431.0), Vector2(673.0, -424.0), Vector2(681.6, -404.6), Vector2(647.5, -400.4), Vector2(646.5, -409.0)]
const MONTON_B := [Vector2(574.5, -451.0), Vector2(610.5, -455.2), Vector2(612.0, -446.5), Vector2(577.0, -437.0)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_I:
		var place = load("res://scripts/industrial_antigua.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	_mats["turba"] = W._tmat(0x3d3330, "tierra", 2.9)
	_mats["turba_roja"] = W._tmat(0x5c4038, "tierra", 2.9)
	_mats["suelo_turba"] = W._tmat(0x5f5049, "tierra", 3.7)
	_mats["placa"] = Tex.mat("painted_plaster_wall", Color(0.7, 0.72, 0.74))
	for i in range(1, EJE_I.size()):
		lane.append([EJE_I[i - 1], EJE_I[i], 5.5])
	super.build_part(world, which)
	name = "IndustrialAntigua_" + which
	what = "the old Madrid road, its walls and yards, " + which

## `o` metres west of the road's middle, level with z
static func oeste(z: float, o: float) -> Vector2:
	var p := Vector2.ZERO
	for i in range(1, EJE_I.size()):
		var a: Vector2 = EJE_I[i - 1]
		var b: Vector2 = EJE_I[i]
		if z <= b.y or i == EJE_I.size() - 1:
			var u := (b - a).normalized()
			var n := Vector2(-u.y, u.x)
			p = a + u * ((z - a.y - n.y * o) / u.y) + n * o
			break
	return p

# ---------------- pieces ----------------
## a wall of concrete slabs between posts
func _placas(a: Vector2, b: Vector2, tall: float) -> void:
	_pared(a, b, tall, "placa", 0x8b9194, 0.12)
	var d := (b - a).normalized()
	var out := Vector2(-d.y, d.x)
	var n := maxi(1, roundi(a.distance_to(b) / 3.05))
	home()
	for i in n + 1:
		var p := a.lerp(b, clampf(float(i) / n, 0.004, 0.996)) - out * 0.06
		var y := _h(p)
		bar(Vector3(p.x, y - 0.4, p.y), Vector3(p.x, y + tall + 0.1, p.y), 0.2, 0.2, 0xa3a8aa)
	for y: float in [tall / 3.0, tall * 2.0 / 3.0]:
		_cinta(a, b, y - 0.02, y + 0.02, 0.012, 0x6f7578)
		_cinta(a, b, y - 0.02, y + 0.02, -0.132, 0x6f7578, true)

## a long low heap from a to b, w wide: four slopes and a narrow top
func _caballon(a: Vector2, b: Vector2, wide: float, tall: float, key) -> void:
	pieces += 1
	home()
	var d := (b - a).normalized()
	var s := Vector2(-d.y, d.x) * wide / 2.0
	var base: Array = []
	var top: Array = []
	for q: Array in [[a - s, a - s * 0.3 + d * wide * 0.35], [b - s, b - s * 0.3 - d * wide * 0.35], [b + s, b + s * 0.3 - d * wide * 0.35], [a + s, a + s * 0.3 + d * wide * 0.35]]:
		base.append(MapData.at(q[0], -0.12))
		top.append(MapData.at(q[1], tall))
	_ladera(base, top, key)
	var mid := a.lerp(b, 0.5)
	var c := MapData.at(mid, tall * 0.36)
	face(a, b)
	var turn := _xf.basis.get_euler().y
	home()
	solid(c, Vector3(a.distance_to(b) - 0.5, tall * 0.9, wide * 0.72), turn)

func _ladera(base: Array, top: Array, key) -> void:
	var n := base.size()
	var mid := Vector3.ZERO
	for v: Vector3 in base:
		mid += v / n
	for i in n:
		var j := (i + 1) % n
		var nn: Vector3 = (base[j] - base[i]).cross(top[i] - base[i]).normalized()
		if nn.dot((base[i] + base[j]) / 2.0 - mid) < 0.0:
			nn = -nn
		quad(base[i], base[j], top[j], top[i], key, nn)
	for i in range(1, n - 1, 2):
		var k := mini(i + 2, n - 1)
		quad(top[0], top[i], top[i + 1], top[k], key, Vector3.UP)

## a big heap on that outline, its flat top drawn in
func _monton(ring: Array, tall: float, key) -> void:
	pieces += 1
	home()
	var mid := Vector2.ZERO
	for p: Vector2 in ring:
		mid += p / ring.size()
	var base: Array = []
	var top: Array = []
	for p: Vector2 in ring:
		base.append(MapData.at(p, -0.15))
		var q := p.lerp(mid, 0.34)
		top.append(Vector3(q.x, _h(mid) + tall, q.y))
	_ladera(base, top, key)
	for i in ring.size():
		var a: Vector2 = (ring[i] as Vector2).lerp(mid, 0.12)
		var b: Vector2 = (ring[(i + 1) % ring.size()] as Vector2).lerp(mid, 0.12)
		face(a, b)
		var turn := _xf.basis.get_euler().y
		home()
		var c := a.lerp(b, 0.5)
		solid(MapData.at(c, tall * 0.4), Vector3(a.distance_to(b), tall * 0.9, 0.5), turn)

## a parked trailer: its body, the chassis and the wheels
func _remolque(a: Vector2, b: Vector2, hex: int) -> void:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b).x
	box(0.0, y + 1.15, -1.25, ln, 2.55, 2.5, hex)
	box(-0.03, y + 3.7, -1.28, ln + 0.06, 0.06, 2.56, 0xd8dcdd)
	box(0.3, y + 0.85, -0.7, ln - 0.6, 0.3, 1.4, 0x3a3d40)
	for x: float in [ln - 1.2, ln - 2.4, ln - 3.6]:
		for z: float in [-1.15, 0.85]:
			box(x - 0.45, y + 0.02, z, 0.9, 0.9, 0.3, 0x26282a)
	for z: float in [-0.9, 0.75]:
		box(1.6, y - 0.05, z, 0.14, 0.95, 0.14, 0x55595c)
	solid(_xf * Vector3(ln / 2.0, y + 1.9, 0), Vector3(ln, 3.8, 2.5), _xf.basis.get_euler().y)
	home()

## the strip of trodden earth between the pavement and the plots
func _franja(z0: float, z1: float) -> void:
	var out: Array = []
	var back: Array = []
	var n := ceili((z1 - z0) / 20.0)
	for i in n + 1:
		var z := lerpf(z0, z1, float(i) / n)
		out.append(oeste(z, 7.75))
		back.push_front(oeste(z, [10.6, 11.4, 10.9, 11.8][i % 4]))
	_lay(out + back, "tierra_n4", 0.02)

# ---------------- the plot of the round tank ----------------
func _suelo_tapiales() -> void:
	_franja(-572.0, -516.0)
	# the dirt way from the back street, now as far as the road (round the end of the petrol station's lane and pavement)
	var way := [Vector2(581.0, -558.6), Vector2(586.5, -551.1), Vector2(612.9, -573.3), Vector2(622.0, -580.2), oeste(-574.5, 7.75), Vector2(627.01, -587.07), Vector2(621.95, -584.86), Vector2(620.75, -587.61), Vector2(618.75, -586.74)]
	_lay(way, "tierra_n4", 0.02)
	_no_furniture(ccw(way))
	var yard := [Vector2(609.0, -509.2), Vector2(636.6, -516.1), Vector2(613.2, -571.2), Vector2(568.0, -536.4), Vector2(577.6, -520.3), Vector2(562.2, -508.6), Vector2(612.9, -499.6)]
	_lay(yard, "cemento_viejo", 0.02)
	_no_furniture(ccw(yard))

func _obra_tapiales() -> void:
	_pared(Vector2(637.2, -517.1), Vector2(613.1, -573.35), 2.7, "ladrillo_tapia", 0x7d5b49)
	_pared(Vector2(608.65, -509.95), Vector2(637.15, -516.95), 2.7, "ladrillo_tapia", 0x7d5b49)
	_pared(Vector2(612.85, -497.35), Vector2(608.55, -509.9), 2.5, "ladrillo_tapia", 0x7d5b49)
	_pared(Vector2(612.95, -573.3), Vector2(567.05, -537.85), 2.35, "revoco")
	# the wall that parts it inside
	_pared(Vector2(621.0, -541.0), Vector2(610.6, -565.6), 2.1, "revoco")
	_pared(Vector2(598.5, -527.2), Vector2(620.9, -540.9), 2.1, "revoco")
	_pared(Vector2(561.0, -503.0), Vector2(598.4, -527.1), 2.1, "revoco")
	_tanque(TANQUE_I, true)
	_escala(TANQUE_I, 0.45)
	var hi := -INF
	for p: Vector2 in COBERTIZO:
		hi = maxf(hi, _h(p))
	_caja(COBERTIZO, hi + 3.1, "revoco", "fibro", 0x8b9396)
	_remolque(Vector2(605.4, -521.2), Vector2(615.8, -523.4), 0x76828b)
	_remolque(Vector2(605.8, -517.0), Vector2(616.2, -519.2), 0x5f6c80)
	# odds and ends against the wall
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1401
	for i in 14:
		var p := Vector2(613.2, -567.5).lerp(Vector2(622.4, -546.0), i / 13.0) + Vector2(rng.randf_range(-0.7, 0.5), 0.0)
		var y := _h(p)
		var s := rng.randf_range(0.5, 1.2)
		box(p.x - s / 2.0, y - 0.1, p.y - 0.5, s, rng.randf_range(0.4, 1.5), 1.0, [0xb9bcbc, 0x8d6e52, 0x6e7478, 0xcfcabd][i % 4])
	# bushes on the verge, and what grows at the foot of the walls
	for q: Array in [[641.2, -531.0, 0.6], [648.6, -517.0, 0.5]]:
		trees_put.append([q[0], q[1], 0, q[2], float(q[0])])
	var o := Vector2(0.92, -0.39)
	_matas([[Vector2(637.2, -517.1) + o * 0.15, Vector2(613.1, -573.35) + o * 0.15, 0.7], [Vector2(609.2, -509.6), Vector2(636.8, -516.4), 0.7], [oeste(-568.0, 12.4), oeste(-520.0, 12.4), 0.5],
		[oeste(-566.0, 14.6), oeste(-520.0, 14.8), 0.7], [Vector2(612.0, -573.2), Vector2(568.4, -539.6), 0.9]], 1402)

# ---------------- the open field and the plot of slabs ----------------
func _suelo_solar() -> void:
	_franja(-516.0, -472.0)
	var way := [Vector2(575.0, -481.0), Vector2(576.0, -474.6), Vector2(596.0, -477.4), Vector2(612.3, -480.1), Vector2(626.3, -482.2), Vector2(652.4, -486.2), oeste(-483.5, 11.0), oeste(-490.5, 11.0), Vector2(640.0, -491.4), Vector2(616.6, -488.4)]
	_lay(way, "tierra_n4", 0.02)
	_no_furniture(ccw(way))
	var yard := [Vector2(626.8, -481.4), Vector2(651.9, -485.2), Vector2(658.1, -470.7), Vector2(628.7, -464.4)]
	_lay(yard, "arcen", 0.02)
	_no_furniture(ccw(yard))
	yard = [Vector2(596.3, -476.9), Vector2(612.2, -479.5), Vector2(613.6, -463.7), Vector2(604.4, -462.2), Vector2(596.8, -461.2)]
	_lay(yard, "arcen", 0.02)
	_no_furniture(ccw(yard))

func _obra_solar() -> void:
	_placas(Vector2(652.35, -485.45), Vector2(626.4, -481.55), 2.55)
	_placas(Vector2(658.45, -470.5), Vector2(652.4, -485.4), 2.55)
	_pared(Vector2(612.2, -479.75), Vector2(596.05, -477.05), 2.3, "ladrillo_tapia", 0x9c8672)
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1403
	for i in 26:                                  # the rubble
		var left := i >= 18
		var p := Vector2(rng.randf_range(598.5, 610.0), rng.randf_range(-475.5, -464.5)) if left else Vector2(rng.randf_range(631.0, 650.0), rng.randf_range(-480.6, -470.8))
		var r := rng.randf_range(0.7, 1.9)
		ball(Vector3(p.x, _h(p) - 0.12, p.y), r, ["gris", "cemento_viejo", "arcen", "revoco"][i % 4], rng.randf_range(0.32, 0.6), 7, 4)
		if r > 1.2:
			solid(Vector3(p.x, _h(p) + 0.2, p.y), Vector3(r * 1.2, 0.8, r * 1.2))
	for q: Array in [[629.5, -494.5, 0.95], [659.4, -500.6, 0.62], [648.0, -503.5, 0.45]]:
		trees_put.append([q[0], q[1], 0, q[2], float(q[0])])
	_matas([[Vector2(651.5, -485.9), Vector2(627.0, -482.2), 0.6], [Vector2(658.7, -471.0), Vector2(652.8, -485.0), 0.6], [Vector2(618.0, -503.0), Vector2(655.0, -508.0), 0.5], [Vector2(618.0, -497.5), Vector2(656.0, -503.0), 0.5],
		[Vector2(620.0, -491.0), Vector2(655.0, -495.5), 0.45], [Vector2(612.0, -507.0), Vector2(650.0, -513.5), 0.6]], 1404)

# ---------------- the peat yard ----------------
func _suelo_turbera() -> void:
	_franja(-472.0, -404.0)
	_lay(TURBA, "suelo_turba", 0.02)
	_no_furniture(ccw(TURBA))

func _obra_turbera() -> void:
	_pared(Vector2(686.45, -402.5), Vector2(658.5, -470.3), 2.75, "ladrillo_tapia", 0x7d5b49)
	_pared(Vector2(649.85, -397.4), Vector2(686.4, -402.45), 2.6, "ladrillo_tapia", 0x7d5b49)
	var part := [Vector2(658.4, -470.35), Vector2(628.5, -463.95), Vector2(618.5, -461.85), Vector2(614.0, -463.4), Vector2(604.3, -461.85), Vector2(572.8, -457.4)]
	for i in range(1, part.size()):
		_pared(part[i - 1], part[i], 2.2, "ladrillo_tapia", 0x7d5b49)
	# the rows, as the aerial photo has them
	var d := Vector2(0.985, -0.17)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1405
	for block: Array in [[624.0, -457.5, 7, 3], [607.0, -426.0, 6, 3], [570.0, -426.0, 6, 2]]:      # [x, z of the first row, rows, heaps in it]
		for r in int(block[2]):
			for c in int(block[3]):
				var a := Vector2(float(block[0]) + r * 0.6, float(block[1]) + r * 4.4) + d * (c * 13.0)
				var b := a + d * rng.randf_range(10.6, 11.8)
				var inside := true
				for p: Vector2 in [a, b, a + Vector2(0, 2.0), b + Vector2(0, 2.0), a - Vector2(0, 2.0), b - Vector2(0, 2.0)]:
					inside = inside and Geometry2D.is_point_in_polygon(p, PackedVector2Array(TURBA)) and not Geometry2D.is_point_in_polygon(p, PackedVector2Array(MONTON)) and not Geometry2D.is_point_in_polygon(p, PackedVector2Array(MONTON_B))
				if inside:
					_caballon(a, b, 3.1, rng.randf_range(1.15, 1.6), "turba" if (r + c) % 3 == 0 else "turba_roja")
	_monton(MONTON, 4.0, "turba")
	_monton(MONTON_B, 2.9, "turba")
	var o := Vector2(0.92, -0.39)
	_matas([[Vector2(686.45, -402.5) + o * 0.15, Vector2(658.5, -470.3) + o * 0.15, 0.6], [oeste(-468.0, 12.6), oeste(-408.0, 12.6), 0.5], [oeste(-466.0, 15.2), oeste(-410.0, 15.2), 0.6]], 1406)
