extends "res://scripts/ortega.gd"
## The west side of the Avenida de la Constitución on its way out to the north, and the field across it (fourth tour with
## Street View, first place; the user, 28 Dec 2026: «Sigue con lo siguiente para la 0.7.1»). The map had grey sheds with
## no description and open ground. From Street View (November 2024), Catastro's outlines and today's aerial picture:
##   patio    the yard of the two sheet-steel silos: the long tiled store, the weighing house, the elevator, the
##            weighbridge, the fence of rusty sheet and the brown sliding gate
##   casa     the house faced with sawn stone and roofed in dark tile, its garden wall and its two gates
##   campo    the long brick wall and what is seen over it, its grey gate, the wire of the empty plot past the big store
##   cercado  the low concrete wall with its net round the dry field, on the east side
## The trees, the oleanders and the lamps of the verge are avenida_norte.gd's; cons_125, cons_127 and cons_133d are
## casas_calles.gd's; the cooperative is coop.gd's. None of them is moved.

const PARTES_SI := ["patio", "casa", "campo", "cercado"]
const A_SI := Vector2(100.5, -1083.9)            # the avenue's middle at the silos...
const B_SI := Vector2(180.0, -1300.0)            # ...and on to the north
const CARA := 8.95                               # the rusty fence, out from the middle
const MURO_S := 10.9                             # the brick wall at its south end...
const MURO_N := 11.55                            # ...and by its gate
const PUERTA_P := [-25.2, -14.3]                 # the yard's gate: metres along the avenue
const HUECO_P := [-19.8, -14.3]                  # ...and what its leaf leaves open
const PUERTA_N := [126.2, 134.0]                 # the grey gate of the brick wall
const FIN_OX := 11.3                             # where the rusty fence turns in
const NORTE_S := 147.6                           # where the brick wall meets the big store
const CASA_S := [-61.45, -42.3]                  # the stone wall of the garden
const CASA_W := 10.8
const SILOS_AT := [Vector2(61.0, -1098.8), Vector2(73.3, -1095.6)]
const SILO_R := 4.75
const NAVE_L := [Vector2(41.97, -1063.39), Vector2(53.56, -1060.2), Vector2(60.16, -1083.16), Vector2(49.68, -1086.34)]
const BASCULA := [Vector2(57.93, -1075.62), Vector2(60.16, -1083.16), Vector2(66.62, -1081.2), Vector2(64.34, -1073.7)]
const ALA_S := [Vector2(57.35, -1053.79), Vector2(51.44, -1055.02), Vector2(53.9, -1062.9), Vector2(59.78, -1061.72)]
const ALA_F := [Vector2(53.32, -1054.63), Vector2(51.78, -1047.21), Vector2(47.89, -1048.02), Vector2(49.44, -1055.44)]
const COLA_E := [Vector2(53.87, -1085.07), Vector2(54.78, -1089.74), Vector2(63.58, -1087.08), Vector2(62.2, -1082.53)]
const COLA_O := [Vector2(53.87, -1085.07), Vector2(49.68, -1086.34), Vector2(51.45, -1092.91), Vector2(55.26, -1092.18)]
# the stone house's own frame: `a` to the avenue, `b` to the north, from its south-west corner
const CASA_O := Vector2(51.6, -1037.28)
const CASA_E := Vector2(0.979, 0.204)
const CASA_N := Vector2(0.204, -0.979)
const LINDE := [Vector2(64.6, -1171.8), Vector2(71.05, -1216.4)]     # the back of the yard, from the football ground to the big store
const CAMPO_E := [30.5, -63.0]                   # the field's fence, north to south
const CAMPO_W := -9.75

## the map's own walls and roofs of the two outlines, drawn here in another way (they stay solid)
const CARAS_SI := [
	[53.32, -1054.63, 51.78, -1047.21], [51.78, -1047.21, 47.89, -1048.02], [47.89, -1048.02, 49.44, -1055.44], [49.44, -1055.44, 53.32, -1054.63],
	[69.81, -1041.37, 68.23, -1033.82], [68.23, -1033.82, 64.92, -1034.51], [57.67, -1046.59, 59.1, -1053.43], [59.1, -1053.43, 63.7, -1052.47],
	[63.7, -1052.47, 63.17, -1049.94], [63.17, -1049.94, 72.84, -1047.92], [72.84, -1047.92, 71.39, -1041.04], [52.99, -1043.87, 53.73, -1047.41],
	[64.92, -1034.51, 55.03, -1036.57], [55.03, -1036.57, 51.6, -1037.28], [51.6, -1037.28, 52.99, -1043.87],
	[52.97, -1060.03, 41.94, -1063.39], [41.94, -1063.39, 43.1, -1066.77], [66.62, -1081.2, 64.34, -1073.7], [64.34, -1073.7, 57.93, -1075.62],
	[54.78, -1089.74, 63.58, -1087.08], [63.58, -1087.08, 62.2, -1082.53], [57.35, -1053.79, 51.44, -1055.02], [59.78, -1061.72, 57.35, -1053.79],
	[49.68, -1086.34, 51.45, -1092.91], [51.45, -1092.91, 55.26, -1092.18], [43.1, -1066.77, 49.68, -1086.34],
]
const TECHOS_SI := [Vector2(52.97, -1060.03), Vector2(57.93, -1075.62), Vector2(53.87, -1085.07), Vector2(57.35, -1053.79), Vector2(43.1, -1066.77)]
const AGUAS_SI := [Vector2(50.6, -1051.32), Vector2(67.37, -1037.94), Vector2(54.0, -1040.22)]

static func _zona_si(p: Vector2) -> bool:
	return p.x > 41.0 and p.x < 74.0 and p.y > -1094.0 and p.y < -1033.0 and MapData.town == ""
static func quita_si(ends: Vector4) -> bool:
	if not _zona_si(Vector2(ends.x, ends.y)):
		return false
	for q: Array in CARAS_SI:
		if absf(q[0] - ends.x) < 0.02 and absf(q[1] - ends.y) < 0.02 and absf(q[2] - ends.z) < 0.02 and absf(q[3] - ends.w) < 0.02:
			return true
	return false
static func quita_techo_si(r: Array) -> bool:
	var p := Vector2(r[2], r[3])
	return _zona_si(p) and TECHOS_SI.any(func(q: Vector2) -> bool: return q.distance_to(p) < 0.03)
static func quita_aguas_si(r: Array) -> bool:
	var p := Vector2(r[0], r[1])
	return _zona_si(p) and AGUAS_SI.any(func(q: Vector2) -> bool: return q.distance_to(p) < 0.03)

## `s` metres north along the avenue from the silos, `w` metres out from its middle (+ west, - east)
static func si(s: float, w := 0.0) -> Vector2:
	var u := (B_SI - A_SI).normalized()
	return A_SI + u * s + Vector2(u.y, -u.x) * w
## the brick wall's own line
static func muro(s: float) -> Vector2:
	return si(s, lerpf(MURO_S, MURO_N, clampf((s - 19.5) / (PUERTA_N[0] - 19.5), 0.0, 1.0)) if s < PUERTA_N[1] else lerpf(MURO_N, 12.05, (s - PUERTA_N[1]) / (NORTE_S - PUERTA_N[1])))
## where cars and people cross the verge: avenida_norte.gd plants no oleander there
static func paso_si(p: Vector2) -> bool:
	var u := (B_SI - A_SI).normalized()
	var s := (p - A_SI).dot(u)
	if absf((p - A_SI).dot(Vector2(u.y, -u.x)) - 7.0) > 3.0 or MapData.town != "":
		return false
	for q: Array in [[CASA_S[0] - 1.0, CASA_S[1] + 0.5], [PUERTA_P[0] - 1.2, PUERTA_P[1] + 1.2], [PUERTA_N[0] - 2.4, PUERTA_N[1] + 2.4]]:
		if s > q[0] and s < q[1]:
			return true
	return false

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_SI:
		var place = load("res://scripts/silos.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Silos_" + which
	what = "the yard of the silos, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc9b797, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0xb39470, "tierra", 2.6)            # (the verge's own earth, avenida_norte.gd)
	_mats["arena"] = W._tmat(0xd0a878, "tierra", 1.6)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["cemento_osc"] = W._tmat(0xb4ac9e, "asphalt", 3.4)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.72, 0.68))
	_mats["hormigon_bajo"] = Tex.mat("painted_plaster_wall", Color(0.57, 0.55, 0.51))
	_mats["silleria"] = _glow(Tex.mat("painted_plaster_wall", Color(1.12, 0.93, 0.66)), 0.05)
	_mats["oxido"] = Tex.mat("painted_plaster_wall", Color(0.62, 0.36, 0.21))
	_mats["bloque"] = _glow(_blocks(Color(1.06, 1.02, 0.95)), 0.08)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["red"] = _alambre()
	var teja: String = Tex.pick("tiles")
	_mats["teja_nave"] = Tex.mat(teja, Color(1.05, 0.92, 0.8))
	_mats["teja_negra"] = Tex.mat(teja, Color(0.34, 0.33, 0.34))
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	lane = [[si(-90.0), si(240.0), 4.5]]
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

# ---------------- pieces ----------------
func _losa(ring: Array, key: String, lift: float, id := "") -> void:
	_lay(ring.duplicate(), key, lift)
	_no_furniture(ccw(ring.duplicate()))
	if id != "":
		W.street_plots.append({"id": "silos_" + id, "cleared": ccw(ring.duplicate())})      # (matojos.gd: no dry plants on it)

func _cilindro(p: Vector2, r: float, tall: float) -> void:
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = r
	c.height = tall + 1.0
	cs.shape = c
	cs.position = MapData.at(p, tall / 2.0 - 0.5)
	_solids().add_child(cs)

## a big silo of ribbed sheet on its concrete ring: `eave` up to the edge of its roof
func _silo(p: Vector2, r: float, eave: float) -> void:
	home()
	var g := _h(p)
	for k in 4:
		g = maxf(g, _h(p + Vector2.from_angle(k * PI / 2.0) * r))
	var foot := Vector3(p.x, g - 0.9, p.y)
	drum(foot, r + 0.45, r + 0.45, 1.05, "hormigon", 28)
	var y0 := g + 0.15
	var n := 56                                   # (a rib and a hollow, turn about: the sheets' waves)
	var tones := [0x8d99a1, 0x76838c, 0x99a5ac, 0x7e8b94, 0x87949c, 0x717e87]
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var r0 := r + (0.05 if i % 2 == 0 else 0.0)
		var r1 := r + (0.0 if i % 2 == 0 else 0.05)
		var u := Vector3(cos(a0) * r0, 0, sin(a0) * r0)
		var v := Vector3(cos(a1) * r1, 0, sin(a1) * r1)
		var o := Vector3(p.x, y0, p.y)
		quad(o + u, o + v, o + v + Vector3.UP * (eave - 0.15), o + u + Vector3.UP * (eave - 0.15), tones[i % 6], (u + v).normalized())
	for k in range(1, 9):                         # the rings where one course of sheets laps over the next
		var y := y0 + (eave - 0.15) * k / 9.0
		for i in 28:
			var u := Vector3(cos(TAU * i / 28.0), 0, sin(TAU * i / 28.0)) * (r + 0.065)
			var v := Vector3(cos(TAU * (i + 1) / 28.0), 0, sin(TAU * (i + 1) / 28.0)) * (r + 0.065)
			var o := Vector3(p.x, y, p.y)
			quad(o + u, o + v, o + v + Vector3.UP * 0.05, o + u + Vector3.UP * 0.05, 0x66727b, (u + v).normalized())
	var top := Vector3(p.x, g + eave, p.y)
	drum(top - Vector3.UP * 0.1, r + 0.16, r + 0.16, 0.12, 0x9aa4aa, 28)
	drum(top + Vector3.UP * 0.02, r + 0.12, 0.4, r * 0.42, 0xa7b0b5, 28)
	for i in 14:                                  # the roof's seams
		var d := Vector3(cos(TAU * i / 14.0), 0, sin(TAU * i / 14.0))
		bar(top + d * (r + 0.05) + Vector3.UP * 0.07, top + d * 0.42 + Vector3.UP * (r * 0.42 + 0.03), 0.05, 0.05, 0x87929a)
	drum(top + Vector3.UP * (r * 0.42 + 0.02), 0.42, 0.42, 0.35, 0x8d979d, 10)
	# its ladder, to the yard
	var out := Vector3(0.62, 0, 0.785) * (r + 0.22)
	var side := Vector3(-0.785, 0, 0.62) * 0.22
	for s: float in [-1.0, 1.0]:
		bar(Vector3(p.x, y0 + 0.4, p.y) + out + side * s, top + out + side * s, 0.04, 0.04, 0x7b868d)
	for k in 26:
		var y := y0 + 0.6 + (eave - 1.0) * k / 25.0
		bar(Vector3(p.x, y, p.y) + out - side, Vector3(p.x, y, p.y) + out + side, 0.028, 0.028, 0x7b868d)
	_cilindro(p, r + 0.45, eave)

## rusty sheet on its posts; a the south end, seen from the avenue
func _oxidada(a: Vector2, b: Vector2, tall: float, brick := true) -> void:
	_pared(a, b, tall, "oxido", 0x6d4128, 0.09)
	if brick:
		_cinta(a, b, -0.45, 0.26, 0.014, "ladrillo_tapia")
	var ln := face(a, b)
	var n := maxi(1, roundi(ln / 1.15))
	for i in n + 1:
		var x := clampf(ln * i / n, 0.04, ln - 0.04)
		var g := _h(a.lerp(b, x / ln))
		box(x - 0.03, g + (0.27 if brick else -0.3), 0.0, 0.06, tall - (0.27 if brick else -0.3), 0.045, 0x74452a)
	home()

## a gate of upright bars, one leaf on its rail
func _barrotes(a: Vector2, b: Vector2, tall: float, hex: int, step := 0.17, shut := true) -> void:
	var ln := face(a, b)
	var y := _span(a, b).y
	for h: float in [0.1, 0.42, tall - 0.14]:
		box(0.0, y + h, -0.03, ln, 0.07, 0.06, hex)
	for x: float in [0.0, ln / 2.0 - 0.04, ln - 0.08]:
		box(x, y + 0.06, -0.04, 0.08, tall - 0.04, 0.08, hex)
	var n := roundi(ln / step)
	for i in range(1, n):
		box(ln * i / n - 0.0125, y + 0.1, -0.0125, 0.025, tall - 0.08, 0.025, hex)
	solid(_xf * Vector3(ln / 2.0, y + tall / 2.0, 0.0), Vector3(ln, tall + 0.6, 0.1), _xf.basis.get_euler().y)
	home()
	if shut:
		runs.append([a, b])

## the grey net of the open plots
func _malla_gris(a: Vector2, b: Vector2, lo: float, hi: float, every := 3.0) -> void:
	home()
	var u := (b - a).normalized()
	var o3 := Vector3(-u.y, 0, u.x)
	var n := maxi(1, roundi(a.distance_to(b) / every))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var g := _h(p)
		bar(Vector3(p.x, g + lo - 0.2, p.y), Vector3(p.x, g + hi + 0.06, p.y), 0.055, 0.055, 0x9b9f9d)
		if i % 6 == 2:
			for s: float in [-1.0, 1.0]:
				var f := p + u * s * 1.15
				if (f - a).dot(u) > 0.0 and (f - b).dot(u) < 0.0:
					bar(Vector3(p.x, g + hi - 0.2, p.y), Vector3(f.x, _h(f) + lo - 0.05, f.y), 0.04, 0.04, 0x9b9f9d)
		if i == n:
			break
		var q := a.lerp(b, float(i + 1) / n)
		var h := _h(q)
		var w := p.distance_to(q) / 0.4
		var tall := (hi - lo) / 0.4
		quad(Vector3(p.x, g + lo, p.y), Vector3(q.x, h + lo, q.y), Vector3(q.x, h + hi, q.y), Vector3(p.x, g + hi, p.y), "red", o3, [Vector2(0, tall), Vector2(w, tall), Vector2(w, 0), Vector2(0, 0)])
		bar(Vector3(p.x, g + hi, p.y), Vector3(q.x, h + hi, q.y), 0.02, 0.02, 0x8d918f)

## a shipping container, no name on it
func _contenedor(p: Vector2, turn: float, hex: int) -> void:
	var y := MapData.height(p) + 0.05
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	box(-3.03, 0.1, -1.2, 6.06, 2.44, 2.4, hex)
	for z: float in [-1.22, 1.12]:
		for h: float in [0.0, 2.5]:
			box(-3.05, h, z, 6.1, 0.12, 0.1, hex - 0x0a0a0a)
	for x: float in [-3.05, 2.93]:
		for z: float in [-1.22, 1.1]:
			box(x, 0.12, z, 0.12, 2.38, 0.12, hex - 0x0a0a0a)
	for k in 13:
		for z: float in [-1.235, 1.2]:
			box(-2.75 + k * 0.44, 0.14, z, 0.16, 2.34, 0.035, hex - 0x060606)
	for z: float in [-0.75, -0.2, 0.2, 0.75]:
		box(3.03, 0.16, z - 0.02, 0.05, 2.3, 0.04, 0x9a9f9f)
	home()
	solid(Vector3(p.x, y + 1.3, p.y), Vector3(6.1, 2.65, 2.44), turn)
	feet.append(p)

## a long white tank lying on its two cradles
func _cisterna(p: Vector2, turn: float) -> void:
	var y := MapData.height(p)
	var lie := Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	_xf = lie
	for x: float in [-2.6, 2.3]:
		box(x, -0.2, -0.95, 0.3, 0.95, 1.9, "hormigon")
	_xf = lie * Transform3D(Basis(Vector3.BACK, -PI / 2.0), Vector3(-4.3, 1.62, 0.0))
	drum(Vector3.ZERO, 1.14, 1.14, 8.6, 0xe4e4de, 18)
	drum(Vector3.UP * 8.6, 1.14, 0.45, 0.35, 0xd9d9d2, 18)
	drum(Vector3.DOWN * 0.35, 0.45, 1.14, 0.35, 0xd9d9d2, 18)
	home()
	solid(Vector3(p.x, y + 1.4, p.y), Vector3(9.2, 2.8, 2.3), turn)
	feet.append(p)

## the first free spot near there for a big tree of the verge: clear of lamps and of other trees
func _arbol(s: float, w: float, size: float) -> void:
	for ds: float in [0.0, 1.5, -1.5, 3.0, -3.0, 4.5]:
		var p := si(s + ds, w)
		var free := true
		for l: Dictionary in W.lamp_bodies:
			free = free and Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) > 3.4
		for t: Dictionary in W.tree_info:
			free = free and (t["p"] as Vector2).distance_to(p) > 4.6
		if free:
			trees_put.append([p.x, p.y, 0, size, fposmod(p.x * 2.1 + p.y, TAU)])
			return
	print("SILOS no room for the tree at %.1f" % s)

# ---------------- the yard of the silos ----------------
func _suelo_patio() -> void:
	_losa([si(FIN_OX - 0.05, CARA + 0.03), si(CASA_S[1] + 0.2, CARA + 0.03), Vector2(72.9, -1048.0), Vector2(63.0, -1050.0), Vector2(58.0, -1054.2), Vector2(59.7, -1061.4), Vector2(55.0, -1063.6), Vector2(58.4, -1075.2),
		Vector2(64.2, -1073.9), Vector2(66.5, -1081.0), Vector2(62.5, -1082.8), Vector2(63.4, -1087.0), Vector2(55.0, -1090.0), Vector2(54.2, -1105.7), Vector2(78.6, -1101.1)], "cemento_viejo", 0.02, "patio")
	_losa([si(PUERTA_P[0] - 0.4, 4.62), si(PUERTA_P[1] + 0.4, 4.62), si(PUERTA_P[1] + 0.4, CARA + 0.2), si(PUERTA_P[0] - 0.4, CARA + 0.2)], "cemento_osc", 0.034, "entrada")
	# the weighbridge, let into the concrete
	_lay([Vector2(71.3, -1076.6), Vector2(85.4, -1071.9), Vector2(84.5, -1069.2), Vector2(70.4, -1073.9)], "cemento_osc", 0.032)

func _obra_patio() -> void:
	var r: Array = [Vector2(71.3, -1076.6), Vector2(85.4, -1071.9), Vector2(84.5, -1069.2), Vector2(70.4, -1073.9)]
	for i in 4:
		var n := maxi(1, roundi(r[i].distance_to(r[(i + 1) % 4]) / 3.0))
		for k in n:
			bar(MapData.at((r[i] as Vector2).lerp(r[(i + 1) % 4], float(k) / n), 0.03), MapData.at((r[i] as Vector2).lerp(r[(i + 1) % 4], float(k + 1) / n), 0.03), 0.14, 0.035, 0x5b4a40)
	_nave_larga()
	_caseta_bascula()
	for q: Array in [[SILOS_AT[0], 10.9], [SILOS_AT[1], 10.9]]:
		_silo(q[0], SILO_R, q[1])
	_elevador()
	# the small hopper on its legs
	var t := Vector2(56.7, -1096.0)
	var g := _h(t)
	home()
	for k in 4:
		var d := Vector2.from_angle(PI / 4.0 + k * PI / 2.0) * 1.15
		bar(Vector3(t.x + d.x, g - 0.2, t.y + d.y), Vector3(t.x + d.x, g + 3.4, t.y + d.y), 0.12, 0.12, 0x7c868c)
	drum(Vector3(t.x, g + 1.5, t.y), 0.18, 1.45, 1.8, 0x808c94, 14)
	drum(Vector3(t.x, g + 3.3, t.y), 1.45, 1.45, 3.9, 0x8f9ba3, 14)
	drum(Vector3(t.x, g + 7.2, t.y), 1.5, 0.2, 0.8, 0xa3adb3, 14)
	_cilindro(t, 1.5, 7.0)
	# the fence: rusty sheet, the gate's leaf drawn back behind it, the brick pier, rusty sheet again
	_oxidada(si(CASA_S[1] + 0.03, CARA), si(PUERTA_P[0], CARA), 1.2)
	var leaf := 5.45
	_barrotes(si(HUECO_P[0] - leaf * 2.0, CARA + 0.42), si(HUECO_P[0], CARA + 0.42), 2.05, 0x4b372d, 0.17, false)
	_pared(si(PUERTA_P[1], CARA), si(PUERTA_P[1] + 0.75, CARA), 1.0, "ladrillo_tapia", 0xa8a094, 0.3)
	for s: float in [PUERTA_P[1] + 0.07, HUECO_P[0] - 0.1]:
		var p := si(s, CARA + (0.42 if s < -19.0 else 0.4))
		home()
		bar(MapData.at(p + (B_SI - A_SI).normalized() * (0.0 if s > -19.0 else 0.2), -0.3), MapData.at(p + (B_SI - A_SI).normalized() * (0.0 if s > -19.0 else 0.2), 2.3), 0.12, 0.12, 0x4b372d)
	_oxidada(si(PUERTA_P[1] + 0.76, CARA), si(FIN_OX, CARA), 1.4)
	var c := si(FIN_OX, CARA)
	var e := Vector2(78.7, -1101.25)
	_oxidada(c, e, 1.4, false)                     # (the north side, seen from beyond)
	_hiladas(e, Vector2(53.9, -1106.3), -0.5, 1.9)
	_macizo(e, Vector2(53.9, -1106.3), 1.9, 0.2)
	runs.append([e, Vector2(53.9, -1106.3)])
	# the bays of rusty sheet for the grain, against that side
	for q: Array in [[Vector2(80.6, -1088.2), Vector2(83.6, -1100.0)], [Vector2(86.1, -1087.0), Vector2(89.3, -1098.6)]]:
		_oxidada(q[1], q[0], 1.7, false)
	_monton_s(Vector2(86.7, -1095.6), 2.0, 1.0, "arena")
	# three tanks just past the fence
	for k in 3:
		var p := Vector2(87.6, -1101.6) + Vector2(2.35, 0.5) * k
		_tanque([p.x, p.y, 1.05, 2.0], false)
		home()
		_cilindro(p, 1.05, 2.2)
		feet.append(p)
	_palets(Vector2(69.5, -1063.5), 0.3, 6)
	_palets(Vector2(71.2, -1063.1), 0.45, 3)
	_arbol(6.0, 6.9, 1.45)
	_arbol(16.2, 7.2, 1.35)
	_matas([[si(PUERTA_P[1] + 1.0, CARA - 0.28), si(FIN_OX, CARA - 0.28), 1.3], [si(CASA_S[1] + 0.4, CARA - 0.28), si(PUERTA_P[0] - 0.3, CARA - 0.28), 1.2]], 5001)

## the long store: whitewash with a green skirting, old tile
func _nave_larga() -> void:
	var hi := -INF
	for p: Vector2 in NAVE_L:
		hi = maxf(hi, _h(p))
	_barn(NAVE_L, hi + 4.3, 2.1, "blanco", "teja_nave")
	for q: Array in [[ALA_S, 3.9], [ALA_F, 3.1], [COLA_E, 3.7], [COLA_O, 3.5]]:
		_bloque(q[0], q[1], "blanco", "fibro")
	# its face to the yard
	var a := Vector2(55.0, -1065.2)
	var b := Vector2(57.75, -1074.75)
	a = Geometry2D.get_closest_point_to_segment(a, NAVE_L[1], NAVE_L[2])
	b = Geometry2D.get_closest_point_to_segment(b, NAVE_L[1], NAVE_L[2])
	_cinta(a, b, -0.4, 0.95, 0.02, 0x5c9468)
	var ln := face(a, b)
	var y := _span(a, b).y
	box(2.6, y - 0.4, 0.02, 4.2, 4.0, 0.05, 0x6f7f86)
	for k in 9:
		box(2.75 + k * 0.45, y - 0.3, 0.07, 0.05, 3.8, 0.02, 0x5f6e75)
	box(2.4, y + 3.6, 0.0, 4.6, 0.12, 0.22, 0x5b666b)
	for x: float in [0.6, 7.6]:
		if x + 1.2 < ln:
			_win(x, y + 2.3, 1.1, 0.8, 0.0, 0.02)
	home()
	# the south wing's, with its little green door
	_cinta(ALA_S[0], ALA_S[3], -0.4, 0.95, 0.02, 0x5c9468)
	face(ALA_S[0], ALA_S[3])
	y = _span(ALA_S[0], ALA_S[3]).y
	_puerta(1.4, y, 1.0, 2.1, 0x3f7a4f, 0xd9d6cc, 0.021)
	_win(4.0, y + 1.3, 1.5, 1.0, 0.4, 0.021)
	home()

## the weighing house: a white block with a dark band round its flat roof
func _caseta_bascula() -> void:
	var top := _bloque(BASCULA, 4.9, "blanco", "fibro")
	var mid := Vector2.ZERO
	for p: Vector2 in BASCULA:
		mid += p / 4.0
	for i in 4:
		var l := _lado(BASCULA[i], BASCULA[(i + 1) % 4], mid)
		var ln := face(l[0], l[1])
		box(-0.45, top - 0.1, 0.0, ln + 0.9, 0.5, 0.45, 0x4d4742)
		home()
		_cinta(l[0], l[1], -0.4, 0.9, 0.02, 0x5c9468)
	home()
	var e := _lado(BASCULA[2], BASCULA[3], mid)
	face(e[0], e[1])
	var y := _span(e[0], e[1]).y
	_puerta(5.2, y, 1.6, 2.4, 0x3f7a4f, 0xd9d6cc, 0.021)
	_win(1.2, y + 1.15, 2.4, 1.1, 0.0, 0.021)
	box(2.9, top - 1.0, 0.0, 1.3, 0.16, 0.7, 0x35322f)
	home()

## the bucket elevator between the silos, its pipes and its stays
func _elevador() -> void:
	home()
	var p := Vector2(66.95, -1095.9)
	var g := _h(p)
	var cream := 0xd8cdb0
	var top := g + 20.6
	box(p.x - 0.75, g - 0.4, p.y - 0.55, 1.5, 1.7, 1.1, cream)
	for x: float in [-0.52, 0.12]:
		box(p.x + x, g + 1.3, p.y - 0.17, 0.4, top - g - 1.3, 0.34, cream)
	for k in 9:
		box(p.x - 0.56, g + 3.0 + k * 2.0, p.y - 0.21, 1.12, 0.09, 0.42, 0xb8ab8c)
	box(p.x - 0.8, top, p.y - 0.4, 1.6, 1.15, 0.8, cream)
	box(p.x - 0.95, top - 0.12, p.y - 0.75, 1.9, 0.1, 1.5, 0x8f8a7c)
	for q: Array in [[-0.95, -0.75], [0.9, -0.75], [-0.95, 0.7], [0.9, 0.7]]:
		box(p.x + q[0], top, p.y + q[1], 0.05, 1.05, 0.05, 0x8f8a7c)
	for z: float in [-0.75, 0.7]:
		box(p.x - 0.95, top + 1.0, p.y + z, 1.9, 0.05, 0.05, 0x8f8a7c)
	var head := Vector3(p.x, top - 0.2, p.y)
	for s: Vector2 in SILOS_AT:
		bar(head, Vector3(s.x, _h(s) + 13.4, s.y), 0.26, 0.26, cream)
	bar(head - Vector3.UP * 0.6, Vector3(56.6, _h(NAVE_L[2]) + 6.7, -1079.0), 0.24, 0.24, cream)
	bar(head - Vector3.UP * 1.0, Vector3(63.0, _h(BASCULA[2]) + 5.6, -1079.5), 0.22, 0.22, cream)
	for d: Vector2 in [Vector2(9.0, 7.5), Vector2(-3.6, 9.6)]:
		bar(head, MapData.at(p + d, 0.05), 0.025, 0.025, 0x55565a)
	# the screw that feeds it, lying on its trestle
	bar(Vector3(p.x + 0.4, g + 1.2, p.y + 0.5), MapData.at(Vector2(70.4, -1088.2), 0.55), 0.34, 0.34, cream)
	bar(MapData.at(Vector2(70.4, -1088.2), 0.0), MapData.at(Vector2(70.4, -1088.2), 0.6), 0.12, 0.12, 0x6d6a60)
	solid(Vector3(p.x, g + 5.0, p.y), Vector3(1.5, 11.0, 1.1))
	feet.append(p)

# ---------------- the house of sawn stone ----------------
static func casa(a: float, b: float) -> Vector2:
	return CASA_O + CASA_E * a + CASA_N * b

func _suelo_casa() -> void:
	_losa([si(CASA_S[0] - 0.1, 4.62), si(CASA_S[1] + 0.1, 4.62), si(CASA_S[1] + 0.1, CASA_W + 0.05), si(CASA_S[0] - 0.1, CASA_W + 0.05)], "cemento_viejo", 0.034, "acera_casa")
	_losa([si(CASA_S[0], CASA_W + 0.05), si(CASA_S[1], CASA_W + 0.05), casa(18.4, 14.4), casa(18.4, 7.9), casa(16.8, 7.9), casa(16.8, 0.2), casa(12.0, 0.2), Vector2(63.9, -1033.2), Vector2(68.2, -1031.4)], "cemento_osc", 0.02, "jardin_casa")

func _bx(a0: float, a1: float, b0: float, b1: float, y0: float, y1: float, key) -> void:
	box(a0, y0, -b1, a1 - a0, y1 - y0, b1 - b0, key)

func _obra_casa() -> void:
	var fl := -INF
	var lo := INF
	for q: Vector2 in [casa(0, 0), casa(18.6, 7.7), casa(18.6, 14.75), casa(4.05, 17.3), casa(0, 10.35), casa(17.0, 0)]:
		fl = maxf(fl, _h(q))
		lo = minf(lo, _h(q))
	fl += 0.06
	lo -= 0.5
	var here := Transform3D(Basis(Vector3(CASA_E.x, 0, CASA_E.y), Vector3.UP, Vector3(-CASA_N.x, 0, -CASA_N.y)), Vector3(CASA_O.x, 0, CASA_O.y))
	_xf = here
	pieces += 1
	var low := fl + 3.15
	var high := fl + 6.2
	_bx(0.0, 14.4, 0.0, 7.6, lo, low, "silleria")
	_bx(8.75, 18.6, 7.6, 14.75, lo, low, "silleria")
	_bx(0.0, 8.75, 7.6, 10.35, lo, low, "silleria")
	_bx(4.05, 8.75, 10.35, 17.3, lo, low, "silleria")
	_bx(2.0, 13.6, 0.0, 7.6, low, high, "silleria")
	# the porch: its floor, its pillars, its beam
	_bx(14.4, 17.0, 0.0, 7.6, lo, fl + 0.02, "hormigon")
	for b: float in [0.0, 3.55]:
		_bx(16.5, 17.0, b, b + 0.5, fl + 0.02, low - 0.3, "silleria")
	_bx(16.48, 17.02, -0.02, 7.6, low - 0.3, low - 0.02, 0x6a4c38)
	var keep: int = ridge_hex
	ridge_hex = 0x3b393a
	# the eaves of dark wood, and the roofs over them
	for q: Array in [[8.75, 18.6, 7.6, 14.75, low, 1.55, 0.0], [0.0, 8.75, 7.6, 17.3, low, 1.6, 2.2], [2.0, 13.6, 0.0, 7.6, high, 1.5, 0.0]]:
		_bx(q[0] - 0.52, q[1] + 0.52, q[2] - 0.52, q[3] + 0.52, q[4] - 0.13, q[4] - 0.012, 0x6a4c38)
		_hip(q[0], q[1], -q[3], -q[2], q[4], q[5], 0.6, q[6], "teja_negra")
	var y1 := low + 1.25
	roof([Vector3(17.6, low - 0.02, 0.6), Vector3(17.6, low - 0.02, -7.0), Vector3(13.6, y1, -7.0), Vector3(13.6, y1, 0.6)], "teja_negra")
	quad(Vector3(17.6, low - 0.06, 0.6), Vector3(17.6, low - 0.06, -7.0), Vector3(13.6, low - 0.06, -7.0), Vector3(13.6, low - 0.06, 0.6), 0x6a4c38, Vector3.DOWN)
	box(17.55, low - 0.16, -7.0, 0.06, 0.13, 7.6, 0x6a4c38)
	tri(Vector3(13.6, low - 0.06, 0.58), Vector3(17.6, low - 0.06, 0.58), Vector3(13.6, y1 - 0.02, 0.58), "silleria", Vector3(0, 0, 1))
	_bx(9.6, 10.5, 9.4, 10.1, low + 0.6, low + 2.4, "silleria")
	_bx(9.5, 10.6, 9.3, 10.2, low + 2.4, low + 2.52, 0x6a4c38)
	ridge_hex = keep
	# windows: the upper one, the bay's, the two of the porch, those on the north side
	face(casa(13.6, 0.0), casa(13.6, 7.6))
	_hueco(3.0, fl + 4.35, 1.5, 1.15)
	face(casa(18.6, 7.6), casa(18.6, 14.75))
	_hueco(2.4, fl + 1.05, 2.2, 1.25)
	_juntas(0.0, 7.15, fl + 0.05, low - 0.2, 0.0, Rect2(2.2, fl + 0.85, 2.6, 1.7))
	face(casa(14.4, 0.0), casa(14.4, 7.6))
	_hueco(0.9, fl + 0.12, 1.8, 2.15)
	_hueco(4.5, fl + 0.12, 1.8, 2.15)
	face(casa(18.6, 14.75), casa(8.75, 14.75))
	_hueco(1.6, fl + 1.05, 1.3, 1.2)
	_hueco(5.6, fl + 1.05, 1.3, 1.2)
	_muro_casa()

func _hueco(x: float, y: float, w: float, h: float) -> void:
	box(x - 0.1, y - 0.1, 0.0, w + 0.2, h + 0.2, 0.04, 0xcdb084)
	box(x, y, 0.012, w, h, 0.04, 0x4a3a30)
	box(x + 0.07, y + 0.07, 0.03, w / 2.0 - 0.1, h - 0.14, 0.034, 0x2b353f)
	box(x + w / 2.0 + 0.03, y + 0.07, 0.03, w / 2.0 - 0.1, h - 0.14, 0.034, 0x2b353f)

## the joints between the sawn slabs, in the frame of a wall; none inside `out`
func _juntas(x0: float, x1: float, y0: float, y1: float, z: float, out := Rect2()) -> void:
	var rows := maxi(1, roundi((y1 - y0) / 0.48))
	for k in range(1, rows):
		var y := y0 + (y1 - y0) * k / rows
		for s: Array in ([[x0, out.position.x], [out.end.x, x1]] if y > out.position.y and y < out.end.y else [[x0, x1]]):
			if float(s[1]) - float(s[0]) > 0.05:
				quad(Vector3(s[0], y - 0.008, z + 0.011), Vector3(s[1], y - 0.008, z + 0.011), Vector3(s[1], y + 0.008, z + 0.011), Vector3(s[0], y + 0.008, z + 0.011), 0xb39263, Vector3(0, 0, 1))
	for k in rows:
		var a := y0 + (y1 - y0) * k / rows
		var b := y0 + (y1 - y0) * (k + 1) / rows
		var x := x0 + (0.5 if k % 2 == 0 else 0.95)
		while x < x1 - 0.2:
			if not (x > out.position.x and x < out.end.x and b > out.position.y and a < out.end.y):
				quad(Vector3(x - 0.008, a, z + 0.011), Vector3(x + 0.008, a, z + 0.011), Vector3(x + 0.008, b, z + 0.011), Vector3(x - 0.008, b, z + 0.011), 0xb39263, Vector3(0, 0, 1))
			x += 0.95

## the garden wall to the avenue: pier, the cars' gate, wall, the little gate under its lintel, wall
func _muro_casa() -> void:
	var s0: float = CASA_S[0]
	var s1: float = CASA_S[1]
	_piedra(s0, s0 + 0.4, 2.35)
	_portalon(si(s0 + 0.4, CASA_W), si(-56.5, CASA_W), 1.95, 0x765247, 0x5f4138)
	_piedra(-56.5, -50.9, 1.8)
	_portalon(si(-50.9, CASA_W), si(-48.9, CASA_W), 2.0, 0x765247, 0x5f4138)
	_piedra(-48.9, s1, 1.8)
	face(si(s0 + 0.4, CASA_W), si(-56.5, CASA_W))
	var y := _span(si(s0 + 0.4, CASA_W), si(-56.5, CASA_W)).y
	box(0.2, y + 0.85, 0.045, 1.9, 0.28, 0.022, 0xd8bd8c)
	box(2.35, y + 1.45, 0.045, 1.9, 0.22, 0.022, 0xd8bd8c)
	# the lintel over the little gate, on its two piers
	var ln := face(si(-51.35, CASA_W), si(-48.45, CASA_W))
	y = _span(si(-51.35, CASA_W), si(-48.45, CASA_W)).y
	for x: float in [0.0, ln - 0.45]:
		box(x, y + 1.5, -0.3, 0.45, 0.85, 0.36, "silleria")
	box(-0.12, y + 2.35, -0.36, ln + 0.24, 0.2, 0.48, "silleria")
	home()
	# back to the house's corner, and on the other side to the white house's wall
	_pared(si(s1, CASA_W + 0.01), casa(18.62, 14.7), 1.8, "silleria", 0xd8bd8c, 0.24)

func _piedra(s0: float, s1: float, tall: float) -> void:
	var a := si(s0, CASA_W)
	var b := si(s1, CASA_W)
	_pared(a, b, tall, "silleria", 0xd8bd8c, 0.26)
	if s1 - s0 < 1.0:
		return
	for k in 3:
		_cinta(a, b, 0.45 * (k + 1) - 0.008, 0.45 * (k + 1) + 0.008, 0.011, 0xb39263)
	var ln := face(a, b)
	for k in 4:
		var x := 0.55 if k % 2 == 0 else 1.0
		while x < ln - 0.2:
			var g := _h(a.lerp(b, x / ln))
			var y0 := g + 0.45 * k
			var y1 := g + minf(0.45 * (k + 1), tall)
			quad(Vector3(x - 0.008, y0, 0.011), Vector3(x + 0.008, y0, 0.011), Vector3(x + 0.008, y1, 0.011), Vector3(x - 0.008, y1, 0.011), 0xb39263, Vector3(0, 0, 1))
			x += 0.95
	home()

# ---------------- the brick wall and the yard behind it ----------------
func _suelo_campo() -> void:
	# the verge goes on to the wall's foot
	_lay([si(FIN_OX + 0.1, 8.45), si(NORTE_S, 8.45), muro(NORTE_S), muro(PUERTA_N[1]), muro(PUERTA_N[0]), muro(60.0), muro(FIN_OX + 0.1)], "arcen", 0.032)
	_losa([si(PUERTA_N[0] - 1.0, 4.62), si(PUERTA_N[1] + 1.0, 4.62), si(PUERTA_N[1] + 0.1, 8.0), muro(PUERTA_N[1] + 0.05), muro(PUERTA_N[0] - 0.05), si(PUERTA_N[0] - 0.1, 8.0)], "cemento_osc", 0.046, "entrada_n")
	_plancha([muro(52.0) + Vector2(-0.3, -0.1), muro(PUERTA_N[0]) + Vector2(-0.2, -0.1), muro(PUERTA_N[1]) + Vector2(-0.2, -0.1), muro(NORTE_S - 0.4) + Vector2(-0.4, 0.0), Vector2(118.1, -1230.4), Vector2(116.6, -1221.8), Vector2(101.4, -1224.4), Vector2(99.1, -1211.4), Vector2(71.6, -1216.2),
		Vector2(65.4, -1171.5), Vector2(61.5, -1146.0), Vector2(84.0, -1141.0)], "tierra_n4", 0.02, "campo")
	# the concrete inside the gate
	_lay([muro(PUERTA_N[0] - 3.0) + Vector2(-0.3, -0.1), muro(PUERTA_N[1]) + Vector2(-0.3, -0.1), muro(NORTE_S - 1.0) + Vector2(-0.5, 0.0), Vector2(118.6, -1230.0), Vector2(112.0, -1221.0), Vector2(106.0, -1204.0)], "cemento_viejo", 0.034)

func _obra_campo() -> void:
	# the wall, in three straight runs so that it follows its bend
	for q: Array in [[FIN_OX, 60.0], [60.0, PUERTA_N[0]], [PUERTA_N[1], NORTE_S]]:
		_tapia_ladrillo(muro(q[0]), muro(q[1]))
	_pared(muro(FIN_OX) + Vector2(0.03, 0.03), si(FIN_OX + 0.02, CARA + 0.02), 1.55, "ladrillo_tapia", 0xa5634a, 0.14)
	_barrotes(muro(PUERTA_N[0]), muro(PUERTA_N[1]), 2.3, 0x9aa0a4, 0.14)
	home()
	for s: float in PUERTA_N:
		bar(MapData.at(muro(s), -0.3), MapData.at(muro(s), 2.75), 0.16, 0.16, 0x9aa0a4)
	# the back: blocks, from the football ground's wall to the big store
	_hiladas(LINDE[1], LINDE[0], -0.5, 2.1)
	_macizo(LINDE[1], LINDE[0], 2.1, 0.2)
	runs.append([LINDE[1], LINDE[0]])
	# the old kerb left in the verge, with its gaps
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5010
	var s := FIN_OX + 6.0
	while s < 143.0:
		var ln := rng.randf_range(0.9, 1.05)
		if rng.randf() < 0.86 and not (s > PUERTA_N[0] - 2.5 and s < PUERTA_N[1] + 1.5):
			bar(MapData.at(si(s, 8.3), 0.05), MapData.at(si(s + ln - 0.03, 8.3 + rng.randf_range(-0.04, 0.04)), 0.05), 0.16, 0.15, 0xc3bbab)
		s += ln
	# what is seen over the wall
	_tunel(Vector2(74.4, -1166.0), Vector2(71.3, -1142.6), 3.3)
	_contenedor(Vector2(81.6, -1160.0), 1.75, 0x3a4a42)
	_contenedor(Vector2(87.0, -1162.0), 1.9, 0x34505f)
	_contenedor(Vector2(92.4, -1159.0), 1.55, 0x3d3f42)
	_monton_s(Vector2(92.5, -1149.5), 3.2, 1.7, "arena")
	_monton_s(Vector2(96.6, -1151.0), 2.2, 1.1, "arena")
	_cisterna(Vector2(85.0, -1203.5), 0.17)
	_cisterna(Vector2(86.0, -1207.2), 0.17)
	for k in 4:
		var p := Vector2(120.6, -1216.4) + Vector2(-0.35, 2.15) * k
		_tanque([p.x, p.y, 0.95, 2.1], false)
		home()
		_cilindro(p, 0.95, 2.4)
		feet.append(p)
	var lie := (B_SI - A_SI).angle()               # three long white tubes on their sleepers, by the wall
	for k in 3:
		var p := Vector2(121.7, -1189.6) + Vector2.from_angle(lie + PI / 2.0) * (k - 1) * 1.12
		_xf = Transform3D(Basis(Vector3.UP, -lie), MapData.at(p, 0.0)) * Transform3D(Basis(Vector3.BACK, -PI / 2.0), Vector3(-5.2, 0.72, 0.0))
		drum(Vector3.ZERO, 0.52, 0.52, 10.4, 0xe2e2db, 14)
	_xf = Transform3D(Basis(Vector3.UP, -lie), MapData.at(Vector2(121.7, -1189.6), 0.0))
	for x: float in [-3.4, 3.2]:
		box(x, -0.15, -1.75, 0.22, 0.34, 3.5, 0x7d6448)
	home()
	solid(MapData.at(Vector2(121.7, -1189.6), 0.6), Vector3(10.4, 1.3, 3.4), -lie)
	_remolque(Vector2(101.0, -1172.0), 0.5)
	_palets(Vector2(108.5, -1180.0), 0.2, 8)
	_palets(Vector2(109.9, -1180.4), 0.35, 5)
	_malla_gris(si(NORTE_S + 29.9, 12.15), si(203.0, 12.15), 0.05, 1.5)      # the empty plot past the big store
	_macizo(si(NORTE_S + 29.9, 12.15), si(203.0, 12.15), 1.5, 0.1)
	for q: Array in [[74.0, -1131.0, 0, 0.9, 0.7], [69.5, -1121.0, 0, 1.0, 2.2], [88.0, -1118.0, 1, 0.8, 1.1]]:
		trees_put.append(q)
	_prado([muro(16.0) + Vector2(-1.2, 0), muro(50.0) + Vector2(-1.2, 0), Vector2(80.0, -1138.0), Vector2(62.5, -1141.0), Vector2(58.0, -1110.0), Vector2(80.0, -1104.5)], 330, 5021, 0.25, 0.75, 0.6)
	_prado([si(179.0, 13.0), si(202.0, 13.0), si(202.0, 30.0), si(180.0, 28.0)], 170, 5022, 0.2, 0.65, 0.35)
	_prado([si(20.0, 8.9), si(122.0, 8.9), muro(122.0) + Vector2(0.6, 0.2), muro(20.0) + Vector2(0.6, 0.2)], 170, 5023, 0.12, 0.42, 0.6)

## the brick wall with the concrete pads and the bare posts on it
func _tapia_ladrillo(a: Vector2, b: Vector2) -> void:
	_pared(a, b, 1.7, "ladrillo_tapia", 0xa5634a, 0.14)
	var ln := face(a, b)
	var x := 2.0
	var k := 0
	while x < ln - 1.0:
		var g := _h(a.lerp(b, x / ln))
		box(x - 0.24, g + 1.5, -0.17, 0.48, 0.29, 0.2, 0xb9b1a2)
		if k % 3 != 1:
			box(x - 0.025, g + 1.79, -0.095, 0.05, 1.05, 0.05, 0x8c908e)
		x += 6.1
		k += 1
	home()

## the black plastic tunnel along the back
func _tunel(a: Vector2, b: Vector2, r: float) -> void:
	home()
	var u := (b - a).normalized()
	var o := Vector2(-u.y, u.x)
	var n := 8
	var steps := 6
	for j in steps:
		var p := a.lerp(b, float(j) / steps)
		var q := a.lerp(b, float(j + 1) / steps)
		for i in n:
			var a0 := PI * i / n
			var a1 := PI * (i + 1) / n
			var m := o * cos((a0 + a1) / 2.0)
			var l: Array = []
			for e: Array in [[p, a0], [q, a0], [q, a1], [p, a1]]:
				var c: Vector2 = (e[0] as Vector2) + o * cos(e[1]) * r
				l.append(Vector3(c.x, _h(e[0]) - 0.15 + sin(e[1]) * r * 0.86, c.y))
			quad(l[0], l[1], l[2], l[3], 0x2b2d30 if (i + j) % 2 == 0 else 0x323539, Vector3(m.x, sin((a0 + a1) / 2.0), m.y))
	for e: Array in [[a, -1.0], [b, 1.0]]:
		var c: Vector2 = e[0]
		for i in n:
			var a0 := PI * i / n
			var a1 := PI * (i + 1) / n
			var p0 := c + o * cos(a0) * r
			var p1 := c + o * cos(a1) * r
			tri(Vector3(c.x, _h(c) - 0.15, c.y), Vector3(p0.x, _h(c) - 0.15 + sin(a0) * r * 0.86, p0.y), Vector3(p1.x, _h(c) - 0.15 + sin(a1) * r * 0.86, p1.y), 0x24262a, Vector3(u.x, 0, u.y) * float(e[1]))
	_macizo(a + o * r * 0.9, b + o * r * 0.9, r * 0.8, r * 1.8)

# ---------------- the field across the avenue ----------------
func _suelo_cercado() -> void:
	_lay([si(CAMPO_E[0], CAMPO_W + 0.36), si(CAMPO_E[1], CAMPO_W + 0.36), si(CAMPO_E[1], CAMPO_W - 0.1), si(CAMPO_E[0], CAMPO_W - 0.1)], "cemento_osc", 0.02)

func _obra_cercado() -> void:
	# (seen from the avenue, its north end is on the left)
	var a := si(CAMPO_E[0], CAMPO_W)
	var b := si(CAMPO_E[1], CAMPO_W)
	_pared(a, b, 0.7, "hormigon", 0x9c978d, 0.2)
	_cinta(a, b, -0.4, 0.14, 0.012, "hormigon_bajo")
	var o := (b - a).normalized().orthogonal() * 0.1
	if o.dot(si(0.0) - a) > 0.0:
		o = -o
	_malla_gris(a + o, b + o, 0.78, 2.3, 3.1)
	_macizo(a, b, 2.4, 0.2)
	_matas([[si(CAMPO_E[0] - 0.4, CAMPO_W + 0.28), si(CAMPO_E[1] + 0.4, CAMPO_W + 0.28), 2.4]], 5031)
	for q: Array in [[si(-52.0, -13.5), 1, 0.85], [si(-18.0, -14.0), 1, 0.95], [si(-12.0, -15.5), 1, 0.7]]:
		trees_put.append([q[0].x, q[0].y, q[1], q[2], fposmod(q[0].x, TAU)])
	_prado([si(28.0, -10.8), si(-61.0, -10.8), si(-61.0, -20.0), si(28.0, -20.0)], 260, 5032, 0.18, 0.5, 0.25)
