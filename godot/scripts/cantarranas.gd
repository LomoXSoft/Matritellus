extends "res://scripts/rosa_sur.gd"
## The Carretera de Villacañas at the Paraje Carril de Cantarranas, by the roundabout with the jar (second place of the
## second tour with Street View; the user, 25 Dec 2026: «siguiente»). The game had its standard pavement and bare field.
## From Street View (November 2024) and the IGN's aerial photo:
##   norte   the long band of concrete where the cars stand nose to the pavement: round tree pits, trees, poles with their
##           cable, bins; behind the pavement the pale block wall with its green door, the wire fence and its brambles
##   sur     the worn ground before the two naves, the pine, the lamp and the STOP of the corner
##   nave    the workshop on the corner (atr_8005, Texturas's until 25 Dec 2026), by hand on the map's own walls: slate
##           below and pale sheet above, the shop's glass and its red awning round the corner, the duct, the open gate
## The nave of panels is Texturas's (casas_calles.gd, vlc_rc20). No name nor brand is put up.

const PARTES_CA := ["norte", "sur", "nave"]
const VIA_CA := [Vector2(478.8, -699.0), Vector2(488.5, -707.6), Vector2(515.4, -731.6), Vector2(549.2, -760.4)]     # the road's middle, 7.5 m wide
const CARRIL := [Vector2(515.4, -731.6), Vector2(529.4, -700.3), Vector2(548.3, -682.5)]
const ALTO := 0.09                           # the concrete, clear over the town's pavement (0.03) and its kerb (0.05); over 0.10 nobody is stood on it (selftest.gd SUELO_ALTO)
const ACERA := 0.2                           # the pavement behind it
const S0 := 10.0                             # the band's ends along the road...
const S1 := 80.0
const FONDO := 9.6                           # ...and its depth, from the road's middle
const VALLA := 12.0
const PICO := Vector2(514.01, -721.06)       # the corner of the nave of panels
const NB := Vector2(523.46, -722.94)         # the workshop's front to the road
const NC := Vector2(539.7, -737.74)
const ND := Vector2(542.41, -737.45)
const NE := Vector2(551.03, -717.26)
const NA := Vector2(530.1, -707.55)
const PIE := 12.98                           # the workshop's floor (map.json), its slate and its eave over it
const PIZARRA := 4.0
const ALERO := 7.0
const ESTE := Vector2(0.9197, -0.3927)       # out of its front to the Carretera Antigua
const AZUL_PIZ := 0x444954
const MARCO := 0xeceee9
const CRISTAL := 0x2c3f4c
const PALOS := [Vector2(525.2, -729.4), Vector2(40.0, 8.0), Vector2(77.0, 8.3)]        # (the last two: along the road and out of it)
const ARBOLES_CA := {"norte": [[16.0, 7.0, 0, 1.15], [27.0, 6.9, 0, 1.3], [47.4, 7.1, 0, 0.62], [69.4, 7.2, 0, 0.72]], "sur": [[40.6, -5.1, 0, 1.2]], "nave": []}
const HOYOS := [35.3, 60.6]                  # the pits with no tree
const LUCES := {"norte": [[81.6, 10.6]], "sur": [Vector2(522.35, -726.8), Vector2(531.3, -704.8)], "nave": []}
## the bays: [along the road, out of it, which way they point: 0 nose to the pavement, 1 along the road]
const HUECOS := {"norte": [[11.0, 9.5, 0], [13.3, 9.5, 0], [21.6, 9.5, 0], [24.3, 9.5, 0], [30.2, 9.5, 0], [32.8, 9.5, 0], [37.8, 9.5, 0], [50.2, 9.5, 0], [58.1, 9.5, 0], [63.2, 9.5, 0], [65.9, 9.5, 0], [72.0, 9.5, 0]],
	"sur": [[20.8, -5.65, 1], [26.4, -5.65, 1], [32.0, -5.65, 1], [62.2, -10.9, 0], [65.2, -10.9, 0]],
	"nave": [[Vector2(546.6, -729.0), ESTE], [Vector2(545.5, -731.7), ESTE], [Vector2(544.4, -734.4), ESTE], [Vector2(550.99, -718.87), ESTE]]}
const LLENOS := {"norte": [8, 4], "sur": [4, 1], "nave": [3, 0]}        # [by day, at night]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_CA:
		var place = load("res://scripts/cantarranas.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `s` metres along the road from (478.8, -699), `d` out of its middle (+ north-west)
static func cv(s: float, d := 0.0) -> Vector2:
	var left := s
	for i in range(1, VIA_CA.size()):
		var a: Vector2 = VIA_CA[i - 1]
		var b: Vector2 = VIA_CA[i]
		var ln := a.distance_to(b)
		if left <= ln or i == VIA_CA.size() - 1:
			var u := (b - a) / ln
			return a + u * left + Vector2(u.y, -u.x) * d
		left -= ln
	return Vector2.ZERO

static func rumbo(s: float) -> Vector2:
	return (cv(s + 0.1) - cv(s - 0.1)).normalized()

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Cantarranas_" + which
	what = "the Paraje Carril de Cantarranas, " + which
	set_meta("weeds_by_ring", true)          # (matojos.gd: the field behind the fence keeps its dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["cemento_viejo"] = W._tmat(0xc6c0b3, "asphalt", 3.4)
	_mats["cemento_acera"] = W._tmat(0xb7b5a8, "asphalt", 2.6)
	_mats["asfalto_viejo"] = W._tmat(0xa39e96, "asphalt", 3.8)
	_mats["pintura"] = W._tmat(0xeeece4, "asphalt", 3.0)
	_mats["bloque_beis"] = _glow(_blocks(Color(1.36, 1.26, 1.06)), 0.1)
	_mats["bloque_pardo"] = _glow(_blocks(Color(0.86, 0.66, 0.52)), 0.06)
	_mats["beis"] = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.74)), 0.05)
	_mats["cemento_claro"] = W._tmat(0xbdbab2, "asphalt", 4.2)
	_mats["chapa_nave"] = _glow(_sheets(Color(1.5, 1.54, 1.58)), 0.12)
	_mats["chapa_techo_n"] = _sheets(Color(0.9, 0.95, 1.0))
	_mats["chapa_teja"] = _sheets(Color(1.12, 0.66, 0.48))
	var net := StandardMaterial3D.new()
	net.albedo_color = Color(0.62, 0.64, 0.62, 0.28)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["malla"] = net
	for l: Array in [VIA_CA, CARRIL]:
		for i in range(1, l.size()):
			lane.append([l[i - 1], l[i], 3.75 if l == VIA_CA else 2.8])
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for l in LUCES[parte]:
		_lamp(l if l is Vector2 else cv(l[0], l[1]))
		home()
		_commit()
	for t: Array in ARBOLES_CA[parte]:
		var p := cv(t[0], t[1])
		trees_put.append([p.x, p.y, t[2], t[3], float(t[0])])
	var first: int = W.tree_info.size()
	W.add_trees(trees_put)
	for i in range(first, W.tree_info.size()):
		W.tree_info[i]["outdoor_verge"] = true

# ---------------- the ground ----------------
## up from the road's edge onto the concrete, s0 to s1 on that side
func _bordillo(s0: float, s1: float, side: float, key: String) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 3.0))
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		for r: Array in [[3.8, 0.015, 4.03, ALTO - 0.012], [4.03, ALTO - 0.012, 4.9, ALTO - 0.012]]:
			var p := MapData.at(cv(a, float(r[0]) * side), r[1])
			var q := MapData.at(cv(b, float(r[0]) * side), r[1])
			var q2 := MapData.at(cv(b, float(r[2]) * side), r[3])
			var p2 := MapData.at(cv(a, float(r[2]) * side), r[3])
			tri(p, q, q2, key, Vector3.UP)
			tri(p, q2, p2, key, Vector3.UP)

static func _linea(s0: float, s1: float, d: float) -> Array:
	var out: Array = [cv(s0, d)]
	for bend: float in [12.963, 49.013]:
		if bend > s0 + 0.2 and bend < s1 - 0.2:
			out.append(cv(bend, d))
	out.append(cv(s1, d))
	return out

func _suelo_norte() -> void:
	_bordillo(S0, S1, 1.0, "cemento_viejo")
	var back := _linea(S0, S1, FONDO)
	back.reverse()
	_lay(_linea(S0, S1, 4.1) + back, "cemento_viejo", ALTO)
	for q: Array in [[S0, 15.4], [20.6, 41.0], [47.2, 52.0], [57.4, S1]]:         # (between the crossings, which keep their signs)
		var far := _linea(q[0], q[1], FONDO)
		far.reverse()
		_no_furniture(ccw(_linea(q[0], q[1], 3.8) + far))
	_falda(cv(S0, 3.85), cv(S0, FONDO), -rumbo(S0) * 0.7, ALTO, -0.12, "cemento_viejo")
	_falda(cv(S1, 3.85), cv(S1, FONDO), rumbo(S1) * 0.7, ALTO, -0.12, "cemento_viejo")
	var rear := _linea(S0, 85.0, VALLA - 0.12)
	rear.reverse()
	_anden(PackedVector2Array(_linea(S0, 85.0, FONDO) + rear), ACERA, "cemento_acera")

func _suelo_sur() -> void:
	var w := Vector2(498.03, -706.64)
	_bordillo(19.7, 41.4, -1.0, "cemento_viejo")
	_lay([cv(19.7, -4.1), cv(41.4, -4.1), PICO, w], "cemento_viejo", ALTO)
	_no_furniture(ccw([cv(20.6, -3.8), cv(40.6, -3.8), PICO, w]))
	_falda(cv(19.7, -3.85), w, -rumbo(20.0) * 0.45, ALTO, 0.02, "cemento_viejo")
	_falda(cv(41.4, -3.85), PICO, rumbo(41.0) * 0.4, ALTO, 0.03, "cemento_viejo")
	# before the workshop: the old asphalt, its gutter of concrete, its few white lines
	_bordillo(52.0, S1, -1.0, "asfalto_viejo")
	var e := [Vector2(547.2, -750.6), Vector2(550.9, -743.6)]
	_lay([cv(52.0, -4.1), cv(S1, -4.1), e[0], e[1], ND, NC, NB], "asfalto_viejo", ALTO)
	_no_furniture(ccw([cv(57.4, -3.8), cv(S1, -3.8), e[0], e[1], ND, NC, NB]))
	_falda(cv(52.0, -3.85), NB, -rumbo(52.0) * 0.45, ALTO, 0.02, "asfalto_viejo")
	_falda(cv(S1, -3.85), e[0], Vector2(0.5, -1.6), ALTO, -0.06, "asfalto_viejo")
	_falda(e[0], e[1], Vector2(1.7, -0.9), ALTO, -0.06, "asfalto_viejo")
	_falda(e[1], ND, Vector2(0.19, 0.4), ALTO, 0.045, "asfalto_viejo")
	_lay([cv(52.6, -4.2), cv(S1 - 0.4, -4.2), cv(S1 - 0.4, -4.95), cv(52.6, -4.95)], "cemento_viejo", ALTO + 0.012)
	for s: float in [60.7, 63.7, 66.7]:
		_lay([cv(s - 0.06, -6.6), cv(s + 0.06, -6.6), cv(s + 0.06, -11.2), cv(s - 0.06, -11.2)], "pintura", ALTO + 0.012)

# ---------------- the pits ----------------
## a round kerb of concrete with its earth and the dry leaves round it
func _hoyo(p: Vector2, r := 0.72) -> void:
	home()
	var y := MapData.at(p, ALTO).y
	var n := 14
	for i in n:
		var a := Vector2.from_angle(TAU * i / n)
		var b := Vector2.from_angle(TAU * (i + 1) / n)
		var top := y + 0.09
		var at := func(v: Vector2, k: float, h: float) -> Vector3: return Vector3(p.x + v.x * k, h, p.y + v.y * k)
		var out := Vector3((a + b).x, 0, (a + b).y).normalized()
		quad(at.call(a, r, y - 0.1), at.call(b, r, y - 0.1), at.call(b, r, top), at.call(a, r, top), 0xb4aea2, out)
		quad(at.call(a, r, top), at.call(b, r, top), at.call(b, r - 0.13, top), at.call(a, r - 0.13, top), 0xc4beb1, Vector3.UP)
		quad(at.call(a, r - 0.13, y + 0.012), at.call(b, r - 0.13, y + 0.012), at.call(b, r - 0.13, top), at.call(a, r - 0.13, top), 0xa39d91, -out)
		tri(at.call(a, r - 0.13, y + 0.02), at.call(b, r - 0.13, y + 0.02), Vector3(p.x, y + 0.05, p.y), "arcen", Vector3.UP)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(p.x * 7.0))
	for i in 26:                                   # (leaves on the concrete)
		var t := rng.randf() * TAU
		var o := p + Vector2.from_angle(t) * rng.randf_range(0.85, 2.1)
		var q := MapData.at(o, ALTO + 0.02)
		var u := Vector3(cos(t * 3.0), 0, sin(t * 3.0)) * 0.07
		var v := Vector3(-u.z, 0, u.x) * 0.7
		tri(q - u - v, q + u - v, q + v, [0xa9824a, 0x8f6b3c, 0xb99a58][i % 3], Vector3.UP)
	for i in 3:
		_tuft(p + Vector2(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4)), 0.25, rng)

# ---------------- the north side ----------------
## a wire fence on galvanised posts
func _valla(a: Vector2, b: Vector2, tall := 1.95) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 3.2))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var h0 := _h(p) + 0.05
		var h1 := _h(q) + 0.05
		quad(Vector3(0, h0, 0), Vector3(run, h1, 0), Vector3(run, h1 + tall, 0), Vector3(0, h0 + tall, 0), "malla", Vector3(0, 0, 1))
		for v: float in [tall * 0.5, tall]:
			bar(Vector3(0, h0 + v, 0), Vector3(run, h1 + v, 0), 0.018, 0.018, 0x8d9294)
		for x: float in ([0.0, run] if i == n - 1 else [0.0]):
			var foot := lerpf(h0, h1, x / run)
			box(x - 0.03, foot - 0.4, -0.03, 0.06, tall + 0.5, 0.06, 0x9ba0a2)
		solid(_xf * Vector3(run / 2.0, (h0 + h1) / 2.0 + 0.9, 0.0), Vector3(run, tall + 0.4, 0.1), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## a pole of concrete with its square holes, as the electricity company's
func _poste_h(p: Vector2, tall := 8.4) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, atan2(rumbo(40.0).x, rumbo(40.0).y)), Vector3(p.x, y, p.y))
	for x: float in [-0.15, 0.07]:
		box(x, -0.3, -0.11, 0.08, tall + 0.3, 0.22, 0xc4bfb2)
	box(-0.07, -0.3, -0.05, 0.14, tall + 0.3, 0.1, 0xb1ac9f)
	for k in 12:
		box(-0.07, 0.6 + k * 0.62, -0.1, 0.14, 0.2, 0.2, 0xc4bfb2)
	box(-0.5, tall - 0.4, -0.05, 1.0, 0.09, 0.1, 0x6d7072)
	for x: float in [-0.42, 0.42]:
		drum(Vector3(x, tall - 0.31, 0), 0.045, 0.03, 0.14, 0xd8d8d0, 6)
	poles.append([_xf * Vector3(-0.42, tall - 0.18, 0), _xf * Vector3(0.42, tall - 0.18, 0)])
	home()
	solid(Vector3(p.x, y + tall / 2.0, p.y), Vector3(0.32, tall + 0.4, 0.32), 0.0)
	feet.append(p)

func _zarzas(s0: float, s1: float, seed_n: int, step: float, big: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var s := s0
	while s < s1:
		var r := big * rng.randf_range(0.65, 1.15)
		ball(MapData.at(cv(s, VALLA + 0.75 + r * rng.randf_range(0.5, 0.9)), r * 0.62), r, "arbusto", 0.9, 8, 5)
		s += step * rng.randf_range(0.6, 1.5)

func _obra_norte() -> void:
	# the pale wall of blocks, its green door, the way it closes the plot behind; the low house inside
	var a := cv(S0 - 0.2, VALLA)
	var m := cv(12.963, VALLA)
	var b := cv(38.4, VALLA)
	_tapia(a, m, 3.45, false, "bloque_beis", 7.0)
	_tapia(m, b, 3.45, false, "bloque_beis", 6.4)
	var ln := face(m, b)
	var x := 23.8 - 12.963
	var y := _h(cv(23.8, VALLA)) + ACERA
	box(x - 0.09, y - 0.05, 0.0, 1.18, 2.24, THICK / 2.0 + 0.03, 0x2f5c44)
	box(x, y, 0.0, 1.0, 2.1, THICK / 2.0 + 0.05, 0x3f7a58)
	for k in 7:
		box(x + 0.07, y + 0.16 + k * 0.27, 0.0, 0.86, 0.04, THICK / 2.0 + 0.062, 0x356a4c)
	box(x + 0.82, y + 0.98, 0.0, 0.07, 0.16, THICK / 2.0 + 0.09, 0xc9c4b4)
	box(ln - 3.1, y + 0.35, 0.0, 0.6, 0.5, THICK / 2.0 + 0.03, 0xd9c24a)          # (the meter's little door)
	home()
	var back := Vector2(488.7, -743.3)
	_tapia(b, back, 2.3, false, "bloque_beis")
	_tapia(back, Vector2(478.9, -743.7), 2.3, false, "bloque_beis")
	_tapia(Vector2(469.4, -717.4), a, 2.6, false, "bloque_beis")
	_bloque([Vector2(479.6, -741.4), Vector2(487.0, -735.0), Vector2(483.4, -729.8), Vector2(476.4, -735.4)], 3.9, "beis", "chapa_teja")
	# the fence and what grows through it
	_valla(b, cv(49.013, VALLA))
	_valla(cv(49.013, VALLA), cv(85.0, VALLA))
	_valla(cv(85.0, VALLA), Vector2(537.2, -767.0))
	_tapia(Vector2(537.2, -767.0), Vector2(524.6, -800.0), 1.75, false, "bloque_pardo")
	_zarzas(38.9, 50.0, 31, 1.0, 1.35)
	_zarzas(50.0, 63.0, 32, 1.6, 1.05)
	_zarzas(63.0, 84.0, 33, 2.9, 0.8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 522
	for i in 150:
		_tuft(cv(rng.randf_range(39.0, 85.0), VALLA + 0.25 + rng.randf() * rng.randf() * 6.0), rng.randf_range(0.25, 0.85), rng)
	for t: Array in ARBOLES_CA["norte"]:
		_hoyo(cv(t[0], t[1]))
	for s: float in HOYOS:
		_hoyo(cv(s, 7.1))
	# the poles and their cable, from the corner across the road
	_pole(PALOS[0])
	_poste_h(cv(PALOS[1].x, PALOS[1].y))
	_pole(cv(PALOS[2].x, PALOS[2].y))
	_wires()
	for q: Array in [[74.6, 0], [76.0, 1]]:
		_bin(cv(q[0], 6.3), cv(q[0], 0.0), q[1])

# ---------------- the south side ----------------
func _obra_sur() -> void:
	_hoyo(cv(40.6, -5.1), 0.62)
	var to := (Vector2(529.4, -700.3) - Vector2(515.4, -731.6)).normalized()
	W.extra_props.append(["stop", Vector2(522.0, -727.7), atan2(to.x, to.y), 0])
	var rng := RandomNumberGenerator.new()
	rng.seed = 814
	var u := (NC - NB).normalized()
	for i in 26:                                   # the weeds along the foot of the workshop
		_tuft(NB + u * rng.randf_range(0.4, 9.0) + Vector2(u.y, -u.x) * rng.randf_range(0.12, 0.3), rng.randf_range(0.12, 0.3), rng)

# ---------------- the workshop on the corner ----------------
func _suelo_nave() -> void:
	var yard := [NE, ND, Vector2(550.9, -743.6), ND + ESTE * 15.0, NE + ESTE * 17.2]
	_lay(yard, "cemento_claro", 0.05)
	_no_furniture(ccw(yard))
	# down under the edge of the town's pavement, so that no strip of earth is left between them
	_falda(yard[4], yard[3], ESTE * 2.6, 0.05, -0.07, "cemento_claro")
	_falda(yard[3], yard[2], Vector2(0.9, -1.5), 0.05, -0.07, "cemento_claro")
	tri(MapData.at(yard[3], 0.05), MapData.at(yard[3] + ESTE * 2.6, -0.07), MapData.at(yard[3] + Vector2(0.9, -1.5), -0.07), "cemento_claro", Vector3.UP)
	var u := (ND - NE).normalized()
	for t: float in [11.0, 13.9, 16.8, 19.7]:
		var p := NE + u * t + ESTE * 1.0
		_lay([p - u * 0.06, p + u * 0.06, p + u * 0.06 + ESTE * 4.8, p - u * 0.06 + ESTE * 4.8], "pintura", 0.062)

## a front of the workshop from a to b (its left end first, as seen from outside): slate below, sheet above
func _lienzo(a: Vector2, b: Vector2) -> float:
	var ln := face(a, b)
	var g := _span(a, b)
	_piel(0.0, ln, minf(g.x, PIE) - 0.4, PIE + PIZARRA, 0.03, AZUL_PIZ)
	_piel(0.0, ln, PIE + PIZARRA, PIE + ALERO, 0.03, "chapa_nave", 1.3)
	box(-0.03, PIE + PIZARRA - 0.05, 0.0, ln + 0.06, 0.1, 0.06, 0x363a44)
	box(-0.06, PIE + ALERO - 0.1, -0.06, ln + 0.12, 0.16, 0.16, 0xd4d8da)
	return ln

## glass from floor to lintel in white frames, x0 to x1
func _escaparate(x0: float, x1: float, panes: int) -> void:
	var y := PIE + 0.35
	var h := 2.75
	box(x0, y - 0.75, 0.0, x1 - x0, 0.75, 0.09, MARCO)
	box(x0, y + h, 0.0, x1 - x0, 0.16, 0.09, MARCO)
	_piel(x0, x1, y, y + h, 0.045, CRISTAL)
	var w := (x1 - x0) / panes
	for i in panes + 1:
		box(clampf(x0 + w * i - 0.05, x0, x1 - 0.1), y, 0.0, 0.1, h, 0.1, MARCO)
	box(x0, y + 2.05, 0.0, x1 - x0, 0.06, 0.09, MARCO)
	for i in panes:                                # (what is in the shop, and the light on the glass)
		var cx := x0 + w * i
		_piel(cx + w * 0.16, cx + w * 0.82, y + 0.02, y + 0.75 + 0.16 * (i % 3), 0.05, [0x43535c, 0x55606a, 0x3b4b55][i % 3])
		quad(Vector3(cx + w * 0.55, y + 0.05, 0.055), Vector3(cx + w * 0.7, y + 0.05, 0.055), Vector3(cx + w * 0.92, y + 2.0, 0.055), Vector3(cx + w * 0.77, y + 2.0, 0.055), 0x4c6472, Vector3(0, 0, 1))

func _toldo(x0: float, x1: float) -> void:
	var y := PIE + 3.62
	quad(Vector3(x0, y, 0.05), Vector3(x1, y, 0.05), Vector3(x1, y - 0.34, 0.95), Vector3(x0, y - 0.34, 0.95), 0xb8302a, Vector3(0, 0.94, 0.35))
	quad(Vector3(x0, y - 0.03, 0.05), Vector3(x1, y - 0.03, 0.05), Vector3(x1, y - 0.37, 0.95), Vector3(x0, y - 0.37, 0.95), 0x8c2622, Vector3(0, -0.94, -0.35))
	box(x0, y - 0.55, 0.93, x1 - x0, 0.21, 0.03, 0xc4382f)

func _ventana_alta(x: float, w: float) -> void:
	var y := PIE + 4.75
	box(x, y, 0.0, w, 0.82, 0.08, 0xb9bdbc)
	_piel(x + 0.07, x + w - 0.07, y + 0.07, y + 0.75, 0.085, 0x3c4a52)
	box(x + w / 2.0 - 0.025, y + 0.05, 0.0, 0.05, 0.72, 0.1, 0xb9bdbc)

func _obra_nave() -> void:
	# the roof, behind the sheets that stand up round it
	var ring := [NA, NB, NC, ND, NE]
	for i in range(1, 4):
		var t: Array = []
		for q: Vector2 in [ring[0], ring[i], ring[i + 1]]:
			t.append(Vector3(q.x, PIE + ALERO - 0.18, q.y))
		roof(t, "chapa_techo_n")
	# the west side, on the Carril: nothing but its boxes, its cable and its vent
	var ln := _lienzo(NB, NA)
	box(0.0, PIE + PIZARRA - 0.42, 0.0, ln, 0.05, 0.07, 0x1f2228)
	box(5.2, PIE + 0.75, 0.0, 0.62, 0.75, 0.16, 0x6d7278)
	box(5.42, PIE + 2.35, 0.0, 0.26, 0.4, 0.13, 0x8a8f94)
	box(5.53, PIE + 1.5, 0.0, 0.04, 0.85, 0.06, 0x2a2d33)
	box(3.7, PIE + 2.3, 0.0, 0.34, 0.34, 0.3, 0x55595f)
	# the front to the road
	ln = _lienzo(NC, NB)
	_escaparate(0.12, 7.9, 4)
	_toldo(-0.35, 6.2)
	for q: Array in [[0.6, 1.7], [4.0, 1.8], [11.6, 1.5], [18.0, 1.1]]:
		_ventana_alta(q[0], q[1])
	box(8.95, PIE + 2.55, 0.0, 0.85, 0.6, 0.34, 0xd9dcd8)          # the air conditioner
	_piel(9.02, 9.5, PIE + 2.62, PIE + 3.08, 0.345, 0x4a4f54)
	box(11.15, PIE + 1.75, 0.0, 1.35, 2.95, 0.85, 0xaab0b3)          # the duct, its elbow into the wall and its seams
	box(11.0, PIE + 4.55, 0.0, 1.65, 0.5, 1.0, 0x9ba1a5)
	for k in 5:
		box(11.13, PIE + 2.2 + k * 0.48, 0.0, 1.39, 0.03, 0.865, 0x868c90)
	box(11.3, PIE + 1.6, 0.05, 1.05, 0.16, 0.7, 0x4b5054)
	box(17.55, PIE - 0.5, 0.0, 0.96, 2.62, 0.05, 0x2c3038)          # the little door
	box(17.62, PIE - 0.5, 0.0, 0.82, 2.55, 0.065, 0x555a66)
	box(15.6, PIE + 1.75, 0.0, 0.5, 0.36, 0.045, 0xe6e2c8)
	box(15.66, PIE + 2.3, 0.0, 0.34, 0.34, 0.045, 0x3f68ae)
	# the short side on the corner, all glass
	ln = _lienzo(ND, NC)
	_escaparate(0.1, ln - 0.1, 1)
	# the front to the Carretera Antigua: the open gate, the shop
	ln = _lienzo(NE, ND)
	_piel(5.7, 9.7, PIE - 0.2, PIE + 3.75, 0.045, 0x14171b)
	for x: float in [5.55, 9.7]:
		box(x, PIE - 0.4, 0.0, 0.15, 4.2, 0.1, 0x33373f)
	box(5.55, PIE + 3.35, 0.0, 4.3, 0.42, 0.13, 0x9aa1a6)
	for q: Array in [[6.0, 1.5, 0x2a3036], [7.8, 1.2, 0x343a40]]:   # (what can be made out inside)
		_piel(q[0], q[0] + q[1], PIE - 0.2, PIE + 1.35, 0.05, q[2])
	_piel(6.2, 9.2, PIE + 2.5, PIE + 2.6, 0.05, 0xb9c4c2)
	box(10.75, PIE - 0.4, 0.0, 0.95, 2.6, 0.06, 0xd9dcda)
	box(12.1, PIE + 0.95, 0.0, 0.75, 1.0, 0.045, 0xe8e8e0)
	box(13.1, PIE + 1.35, 0.0, 0.5, 0.6, 0.045, 0xdfe3e6)
	_escaparate(14.3, ln - 0.12, 4)
	_toldo(14.2, ln + 0.35)
	for x: float in [16.4, 20.0]:
		_ventana_alta(x, 1.5)
	# the strip over the neighbour's roof
	face(NA, NE)
	_piel(0.0, NA.distance_to(NE), PIE + 5.4, PIE + ALERO, 0.03, "chapa_nave", 1.3)
	home()

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return true

func makes() -> Array:
	return ["z15", "panda", "cuatrolatas", "panda", "z15", "cuatrolatas", "julietta"]

func bays() -> int:
	return HUECOS[parte].size()

func wanted(hour: float) -> int:
	return LLENOS[parte][0 if hour >= 8.0 and hour < 21.0 else 1]

func bay(i: int, kind: String) -> Array:
	var q: Array = HUECOS[parte][i]
	if q[0] is Vector2:
		return [(q[0] as Vector2) + (q[1] as Vector2) * (0.3 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-q[1].x, -q[1].y)]
	var along := rumbo(q[0])
	var out := along if int(q[2]) == 1 else Vector2(along.y, -along.x) * -signf(q[1])
	return [cv(q[0], q[1]) + out * (0.3 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-out.x, -out.y)]
