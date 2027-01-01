extends "res://scripts/prolongacion.gd"
## Behind the depot of the Carretera de Villacañas (point 13 of the third round, guion/tercera_vuelta_urbana.html; the user,
## 24 Dec 2026: «Y siguiente»). From the back street the map had an empty field between a few sheds; there stands the
## depot's yard with its tanks. From Street View (November 2024), the IGN's aerial photo and Catastro's plots:
##   calle     the long rendered wall with its ribbed sheet on top, from the depot's big nave to the lane
##   patio     the 68 steel tanks and the unloading lane (salto_vendimia.gd)
##   callejon  the brown gate, the brick plot with its green gate, the dirt lane, the beige brick sheds south of it
##   este      across the street: the grey walls, the block nave and its solar panels, the white and blue nave, the plot
##   frente    on the Carretera de Villacañas: the brown gate that shuts the yard
## The depot's own front, Talleres Xandro and his meeting point (villacanas_motor.gd, xandro.gd), the fronts of
## casas_calles.gd and the farmers' petrol station (labradores.gd) stay as they were. No rebake: the two blocks of the map
## across the street are left unpainted and stand here with their own shape; their solids are the map's.

const PARTES_T := ["calle", "patio", "callejon", "este", "frente"]
const Lista := preload("res://scripts/traseras_trazo.gd")
const EJE := [Vector2(565.3, -626.6), Vector2(559.0, -578.5), Vector2(516.1, -329.9)]      # the back street
const PAREDES_FUERA := {
	Vector4(557.16, -478.34, 545.26, -476.33): true, Vector4(545.26, -476.33, 547.36, -489.74): true,
	Vector4(547.36, -489.74, 556.0, -487.56): true, Vector4(556.0, -487.56, 557.16, -478.34): true,
	Vector4(550.09, -454.62, 541.16, -453.41): true, Vector4(541.16, -453.41, 544.23, -469.51): true,
	Vector4(544.23, -469.51, 548.09, -470.06): true, Vector4(548.09, -470.06, 550.09, -454.62): true,
	Vector4(548.09, -470.06, 571.37, -473.39): true, Vector4(571.37, -473.39, 572.72, -464.16): true,
	Vector4(572.72, -464.16, 563.48, -462.81): true, Vector4(563.48, -462.81, 564.43, -456.58): true,
	Vector4(564.43, -456.58, 550.09, -454.62): true,
}
const TECHOS_FUERA := {Vector2(557.16, -478.34): true, Vector2(550.09, -454.62): true}
const BLOQUES := [Vector2(545.26, -476.33), Vector2(547.36, -489.74), Vector2(556.0, -487.56), Vector2(557.16, -478.34)]
const PLACAS := [Vector2(556.2, -487.5), Vector2(557.2, -479.65), Vector2(615.9, -489.5), Vector2(614.7, -497.2)]
const BLANCA_T := [Vector2(541.16, -453.41), Vector2(544.23, -469.51), Vector2(562.4, -472.11), Vector2(564.43, -456.58)]
const ANEJO := [Vector2(562.42, -472.11), Vector2(571.37, -473.39), Vector2(572.72, -464.16), Vector2(563.5, -462.83)]
const PARDA := [Vector2(556.9, -509.6), Vector2(558.3, -524.4), Vector2(567.8, -531.6), Vector2(577.2, -520.4)]
const SENDA := [Vector2(555.95, -527.0), Vector2(566.8, -537.4)]      # (from here on it is industrial_antigua.gd's: the aerial photo has the wall along the dirt way)
const FAROLAS_T := {"este": [Vector2(553.35, -517.0), Vector2(545.75, -475.0), Vector2(537.75, -427.0)]}
const POSTES_T := {"este": [Vector2(554.9, -512.0), Vector2(553.55, -499.7), Vector2(543.3, -449.0)]}
const SOLAR_A := Vector2(564.8 - 0.17257 * (578.5 - 498.55),-498.55)
const SOLAR_B := Vector2(547.72,-489.95)
const RENDER := 3.0                      # the long wall, and the sheet over it
const SHEET := 1.35
const MARRON := 0x5b3f33
const BACK_LOW := -492.45
const BACK_HIGH := -496.2
const FRONT_A := Vector2(360.4, -582.2)
const FRONT_B := Vector2(350.82, -574.88)
var loading_gate := {}
const ACERO := 0x616d77

static func quita(ends: Vector4) -> bool:
	return PAREDES_FUERA.has(ends) and MapData.town == ""
static func quita_techo(r: Array) -> bool:
	return MapData.town == "" and TECHOS_FUERA.has(Vector2(r[2], r[3]))

## the line of the fronts on the west side of the street, and on the east
static func w(z: float) -> Vector2:
	return Vector2(553.37 - 0.17257 * (z + 579.5), z)
static func e(z: float) -> Vector2:
	return Vector2(564.8 - 0.17257 * (z + 578.5), z)

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_T:
		var place = load("res://scripts/traseras_bodega.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "TraserasBodega_" + which
	what = "the back of the depot of Villacañas, " + which
	set_meta("weeds_by_ring", true)          # (matojos.gd: the open plots keep their dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["asfalto_viejo"] = W._tmat(0x8f8b87, "asphalt", 3.4)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	_mats["beis"] = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.74)), 0.05)
	_mats["gris"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.77, 0.75, 0.7))
	_mats["revoco_bajo"] = Tex.mat("painted_plaster_wall", Color(0.67, 0.645, 0.59))
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.86, 0.79, 0.66))
	_mats["hormigon_bajo"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.735, 0.61))
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["bloque_claro"] = _glow(_blocks(Color(1.32, 1.27, 1.17)), 0.1)
	_mats["fibro"] = _sheets(Color.WHITE)
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(0.9, 0.85, 0.88) if tints else Color.WHITE)
	_mats["ladrillo_beis"] = Tex.mat(orange, Color(1.06, 1.3, 1.5) if tints else Color(1.0, 0.95, 0.82))
	for i in range(1, EJE.size()):
		lane.append([EJE[i - 1], EJE[i], 3.75])
	_build_street_shell()
	# Moving parts must be built on a cache hit too. The fixed piers belong
	# to the street, and the corrugated doors roll behind them on the inside.
	if which == "frente":
		var dir := FRONT_A.direction_to(FRONT_B)
		_loading_door(FRONT_A + dir * 2.75, FRONT_A + dir * 8.65, 2.7, true)
	elif which == "callejon":
		_loading_door(w(BACK_LOW), w(BACK_HIGH), 2.95, false)
	elif which == "este":
		var dir := SOLAR_A.direction_to(SOLAR_B)
		_loading_door(SOLAR_A + dir*.45, SOLAR_A + dir*5.65, 2.6, true, 0x513b33)
	for p: Vector2 in FAROLAS_T.get(parte, []):
		_lamp(p)
		home()
		_commit()
	W.add_trees(trees_put)

# ---------------- pieces ----------------
## A strip of wall over the ground from a to b (a: its left end seen from where it is looked at), `y0` to `y1` over the
## ground, `z` out of its line: its top goes with the slope, as the real one's does
func _cinta(a: Vector2, b: Vector2, y0: float, y1: float, z: float, key, back := false, step := 3.0) -> void:
	home()
	var d := (b - a).normalized()
	var out := Vector2(-d.y, d.x)
	var n := maxi(1, ceili(a.distance_to(b) / step))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var hp := _h(p)
		var hq := _h(q)
		var po := p + out * z
		var qo := q + out * z
		quad(Vector3(po.x, hp + y0, po.y), Vector3(qo.x, hq + y0, qo.y), Vector3(qo.x, hq + y1, qo.y), Vector3(po.x, hp + y1, po.y), key, Vector3(out.x, 0, out.y) * (-1.0 if back else 1.0))

## the flat top of such a strip, from `z0` to `z1` out of its line
func _canto(a: Vector2, b: Vector2, y: float, z0: float, z1: float, key) -> void:
	home()
	var d := (b - a).normalized()
	var out := Vector2(-d.y, d.x)
	var n := maxi(1, ceili(a.distance_to(b) / 3.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var l: Array = []
		for k: Array in [[p, z0], [q, z0], [q, z1], [p, z1]]:
			var s: Vector2 = (k[0] as Vector2) + out * float(k[1])
			l.append(Vector3(s.x, _h(k[0]) + y, s.y))
		quad(l[0], l[1], l[2], l[3], key, Vector3.UP)

## A sloping wall with its coping, solid: seen from the side `a` is on the left of
func _pared(a: Vector2, b: Vector2, tall: float, key, cap := 0xb0a898, thick := 0.24, ends := true) -> void:
	pieces += 1
	_cinta(a, b, -0.5, tall, 0.0, key)
	_cinta(a, b, -0.5, tall, -thick, key, true)
	_cinta(a, b, tall, tall + 0.07, 0.035, cap)
	_cinta(a, b, tall, tall + 0.07, -thick - 0.035, cap, true)
	_canto(a, b, tall + 0.07, -thick - 0.035, 0.035, cap)
	_canto(a, b, tall, 0.0, 0.035, cap)
	var ln := face(a, b)
	if ends:
		for k: float in [0.0, ln]:
			var y := _h(a if k == 0.0 else b)
			var s := -1.0 if k == 0.0 else 1.0
			quad(Vector3(k, y - 0.5, -thick), Vector3(k, y - 0.5, 0), Vector3(k, y + tall, 0), Vector3(k, y + tall, -thick), key, Vector3(s, 0, 0))
			quad(Vector3(k, y + tall, -thick - 0.035), Vector3(k, y + tall, 0.035), Vector3(k, y + tall + 0.07, 0.035), Vector3(k, y + tall + 0.07, -thick - 0.035), cap, Vector3(s, 0, 0))
	_macizo(a, b, tall, thick)
	runs.append([a, b])

func _macizo(a: Vector2, b: Vector2, tall: float, thick := 0.24) -> void:
	var n := maxi(1, ceili(a.distance_to(b) / 8.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var y := _span(p, q)
		solid(_xf * Vector3(run / 2.0, (y.x + y.y + tall) / 2.0 - 0.25, -thick / 2.0), Vector3(run + 0.02, y.y - y.x + tall + 0.5, thick), _xf.basis.get_euler().y)
	home()

## ribbed bright sheet on top of a wall
func _ondulada(a: Vector2, b: Vector2, y0: float, y1: float, z: float) -> void:
	home()
	var d := (b - a).normalized()
	var out := Vector2(-d.y, d.x)
	var n := roundi(a.distance_to(b) / 0.48)
	var pitch := a.distance_to(b) / n
	var prof := [[0.0, 0.0], [0.6, 0.0], [0.7, 0.045], [0.9, 0.045], [1.0, 0.0]]
	for i in n:
		for k in 4:
			var p := a + d * pitch * (i + float(prof[k][0]))
			var q := a + d * pitch * (i + float(prof[k + 1][0]))
			var po := p + out * (z + float(prof[k][1]))
			var qo := q + out * (z + float(prof[k + 1][1]))
			var hp := _h(p)
			var hq := _h(q)
			var nn: Vector2 = [out, (out - d * 0.9).normalized(), out, (out + d * 0.9).normalized()][k]
			var hex: int = [0xc3cdd6, 0x8f9ca8, 0xdfe6eb, 0xa3afba][k]
			quad(Vector3(po.x, hp + y0, po.y), Vector3(qo.x, hq + y0, qo.y), Vector3(qo.x, hq + y1, qo.y), Vector3(po.x, hp + y1, po.y), hex, Vector3(nn.x, 0, nn.y))
	_cinta(a, b, y0, y1, z - 0.012, 0x96a2ad, true)
	_canto(a, b, y1, z - 0.02, z + 0.05, 0xaab5bf)
	# the posts it is screwed to, behind
	var m := maxi(1, roundi(a.distance_to(b) / 3.4))
	for i in m + 1:
		var p := a.lerp(b, clampf(float(i) / m, 0.004, 0.996)) + out * (z - 0.06)
		var y := _h(p)
		bar(Vector3(p.x, y + y0 - 0.3, p.y), Vector3(p.x, y + y1 - 0.04, p.y), 0.06, 0.06, 0x59636c)

## A tank of rolled steel: brighter and darker sheets round it, the welds, its lid with the hatch
func _tanque(t: Array, rail: bool, tone := 0) -> void:
	pieces += 1
	home()
	var r := float(t[2])
	var hh := float(t[3])
	var at := Vector2(t[0], t[1])
	var low := INF
	for k in 4:
		low = minf(low, _h(at + Vector2.from_angle(k * PI / 2.0) * r))
	var p := Vector3(at.x, low - 0.3, at.y)
	var top := Vector3(at.x, _h(at) + hh, at.y)
	hh = top.y - p.y
	var shell := CylinderShape3D.new()
	shell.radius = r
	shell.height = hh
	var cs := CollisionShape3D.new()
	cs.shape = shell
	cs.position = (p + top) * 0.5
	_solids().add_child(cs)
	var n := 24 if r > 3.0 else 16
	var metal := [0x929ea9, 0xc9ced1, 0x74818d, 0xaeb1b1, 0x68727a]
	if tone == 1:
		metal = [0xa9b283, 0xb8bf93, 0x959f72, 0xafb68a, 0x8b956a]
	var seams: Array = [hh * 0.2, hh * 0.4, hh * 0.6, hh * 0.8, hh]
	for i in n:
		var u := Vector3(cos(TAU * i / n), 0, sin(TAU * i / n))
		var v := Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n))
		var m := (u + v).normalized()
		quad(p + u * r, p + v * r, top + v * r, top + u * r, metal[[2, 1, 1, 0, 3, 2, 4, 0][i % 8]], m)
		for y: float in seams:
			var o := Vector3.UP * y
			quad(p + o + u * (r + 0.014), p + o + v * (r + 0.014), p + o - Vector3.UP * 0.055 + v * (r + 0.014), p + o - Vector3.UP * 0.055 + u * (r + 0.014), ACERO if tone == 0 else 0x7c8660, m)
	drum(top, r + 0.03, 0.3, r * 0.17, 0x9fabb5 if tone == 0 else 0xb3ba8e, n)
	drum(top + Vector3.UP * r * 0.17, 0.3, 0.3, 0.3, ACERO, 8)
	drum(top + Vector3.UP * (r * 0.17 + 0.3), 0.36, 0.36, 0.07, 0xe6e6df, 8)
	if not rail:
		return
	var c := 16
	for j in c:
		var a := top + Vector3(cos(j * TAU / c), 0, sin(j * TAU / c)) * (r - 0.12)
		var b := top + Vector3(cos((j + 1) * TAU / c), 0, sin((j + 1) * TAU / c)) * (r - 0.12)
		bar(a, a + Vector3.UP * 1.1, 0.055, 0.055, ACERO)
		for y: float in [0.58, 1.08]:
			bar(a + Vector3.UP * y, b + Vector3.UP * y, 0.045, 0.045, ACERO)

## a walkway from one tank's top to another's
func _pasarela(a: Vector2, b: Vector2, lift: float) -> void:
	home()
	var d := (b - a).normalized()
	var s := Vector2(-d.y, d.x)
	var pa := MapData.at(a, lift)
	var pb := MapData.at(b, lift)
	bar(pa, pb, 0.95, 0.1, ACERO)
	var n := maxi(1, roundi(a.distance_to(b) / 2.4))
	for side: float in [-0.46, 0.46]:
		var o := Vector3(s.x, 0, s.y) * side
		for i in n + 1:
			var q := pa.lerp(pb, float(i) / n) + o
			bar(q, q + Vector3.UP * 1.1, 0.05, 0.05, ACERO)
		for y: float in [0.58, 1.08]:
			bar(pa + o + Vector3.UP * y, pb + o + Vector3.UP * y, 0.045, 0.045, ACERO)

func _escala(t: Array, angle: float) -> void:
	var at := Vector2(t[0], t[1])
	var out := Vector2.from_angle(angle)
	var foot := at + out * (float(t[2]) + 0.24)
	var y := _h(foot)
	var tall := _h(at) + float(t[3]) + 1.05 - y
	face(foot, foot + out.orthogonal(), y)
	for side: float in [-0.29, 0.29]:
		box(side - 0.03, 0, -0.03, 0.06, tall, 0.06, 0x444e57)
	for j in floori(tall / 0.42):
		box(-0.29, 0.25 + j * 0.42, -0.02, 0.58, 0.04, 0.04, ACERO)
	home()

func _loading_door(a: Vector2, b: Vector2, tall: float, split: bool, paint := MARRON) -> void:
	var ln := face(a, b)
	var y := _span(a, b)
	var centre := _xf * Vector3(ln * .5, y.x + .045, -.52)
	var rail := _xf.basis
	var saved := body
	home()
	var check := PhysicsShapeQueryParameters3D.new()
	var volume := BoxShape3D.new()
	volume.size = Vector3(ln + .35, 3.8, 2.8)
	check.shape = volume
	check.transform = Transform3D(rail, centre + Vector3.UP * 1.4)
	check.collision_mask = 2
	loading_gate = {"p":Vector2(centre.x,centre.z), "basis":rail, "check":check, "slide":0.0, "leaves":[]}
	var width := ln * .5 if split else ln
	var h := tall + y.y - y.x - .055
	for side: int in ([-1,1] if split else [1]):
		var leaf := AnimatableBody3D.new()
		leaf.collision_mask = 0
		var origin := centre + rail.x * (width * .5 * side if split else 0.0)
		leaf.transform = Transform3D(rail, origin)
		add_child(leaf)
		body = leaf
		_gate(-width*.5, 0, width, h, paint, side == 1)
		solid(Vector3(0, h*.5, 0), Vector3(width+.025, h+.16, .11))
		_commit_merged(leaf)
		loading_gate.leaves.append([leaf, origin, rail.x * (width+.06) * side])
	body = saved
	runs.append([a,b])

## two leaves of ribbed sheet between posts, shut
func _portalon(a: Vector2, b: Vector2, tall: float, hex: int, frame: int, bar_top := 0.0, back := 0.0) -> void:
	pieces += 1
	var ln := face(a, b)
	var y := _span(a, b)
	_delante(-back)
	var h := y.y - y.x + tall
	for x: float in [0.0, ln - 0.1]:
		box(x, y.x - 0.35, -0.07, 0.1, h + 0.35 + bar_top, 0.14, frame)
	if bar_top > 0.0:
		box(0.1, y.x + h + bar_top - 0.1, -0.05, ln - 0.2, 0.1, 0.1, frame)
		box(ln / 2.0 - 0.04, y.x + h, -0.04, 0.08, bar_top - 0.1, 0.08, frame)
	_gate(0.1, y.x + 0.06, ln - 0.2, h - 0.06, hex)
	solid(_xf * Vector3(ln / 2.0, y.x + h / 2.0, 0), Vector3(ln, h + 0.6, 0.14), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## a pier on that spot, w wide along a-b
func _pilar(a: Vector2, b: Vector2, wide: float, tall: float, deep: float, key, cap := 0xb0a898) -> void:
	face(a, b)
	var y := _span(a, a + (b - a).normalized() * wide)
	box(0.0, y.x - 0.4, -deep + 0.05, wide, y.y - y.x + tall + 0.4, deep, key)
	box(-0.04, y.y + tall, -deep + 0.01, wide + 0.08, 0.07, deep + 0.08, cap)
	solid(_xf * Vector3(wide / 2.0, y.x + tall / 2.0, -deep / 2.0 + 0.05), Vector3(wide, tall + 0.8, deep), _xf.basis.get_euler().y)
	home()

# ---------------- the long wall ----------------
func _suelo_calle() -> void:
	home()

func _obra_calle() -> void:
	# the end of the depot's nave: two courses of concrete panels over the map's own sheet, with a parapet
	var top := 16.4
	for q: Array in [[Vector2(540.43, -593.47), Vector2(555.16, -591.66)], [Vector2(555.16, -591.66), Vector2(555.62, -593.29)], [Vector2(555.62, -593.29), Vector2(558.97, -622.27)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var ln := face(a, b)
		var y := _span(a, b)
		box(-0.04, y.x - 0.5, 0.006, ln + 0.08, y.y + 3.0 - y.x + 0.5, 0.05, "hormigon_bajo")
		box(-0.04, y.y + 3.0, 0.006, ln + 0.08, top - y.y - 3.0, 0.062, "hormigon")
		box(-0.05, y.y + 2.97, 0.05, ln + 0.1, 0.05, 0.04, 0x5d564a)
		box(-0.08, top, -0.22, ln + 0.16, 0.09, 0.34, 0xa79c88)
		for k in range(1, int(ln / 4.9)):
			box(k * 4.9, y.x - 0.4, 0.06, 0.05, top - y.x + 0.4, 0.014, 0xa79c88)
	var g := _h(Vector2(557.0, -605.0))
	face(Vector2(555.62, -593.29), Vector2(558.97, -622.27))
	for q: Rect2 in [Rect2(7.2, 0.5, 1.5, 1.7), Rect2(17.0, 0.9, 0.9, 1.2), Rect2(22.4, 0.3, 1.9, 0.9)]:      # (old patches)
		box(q.position.x, g + q.position.y, 0.05, q.size.x, q.size.y, 0.012, "gris")
	# the wall itself, in the two stretches the street makes
	var p0 := Vector2(555.03, -591.55)
	var p1 := w(-579.5)
	var p2 := w(-496.7)
	for q: Array in [[p2, p1], [p1, p0]]:
		_pared(q[0], q[1], RENDER, "revoco", 0x6f5a49)
		_cinta(q[0], q[1], -0.5, 1.12, 0.02, "revoco_bajo")
		_ondulada(q[0], q[1], RENDER + 0.06, RENDER + SHEET, -0.1)
		_macizo(q[0], q[1], RENDER + SHEET, 0.2)
	for q: Array in [[3.2, 3.0, 0.42], [21.0, 1.6, 0.3], [46.5, 2.4, 0.36], [69.0, 1.3, 0.24]]:                # brick where the render has come off
		var d := (p1 - p2).normalized()
		_cinta(p2 + d * float(q[0]), p2 + d * (float(q[0]) + float(q[1])), 0.02, q[2], 0.034, "ladrillo_tapia")
	var d2 := (p1 - p2).normalized()
	for k: float in [9.6, 19.2, 28.8, 38.4, 48.0, 57.6, 67.2, 76.8]:
		_cinta(p2 + d2 * k, p2 + d2 * (k + 0.09), 1.2, RENDER - 0.05, 0.01, "revoco_bajo")
	for k: float in [14.2, 14.2 + 33.0]:
		_cinta(p2 + d2 * k, p2 + d2 * (k + 0.4), 1.5, 2.2, 0.012, 0xa9a69c)
	var out := Vector2(0.985, 0.17)
	_matas([[p2 + out * 0.14, p1 + out * 0.14, 1.5], [p1 + out * 0.14, p0 + out * 0.14, 1.0]], 1301)

# ---------------- the yard ----------------
func _suelo_patio() -> void:
	for flat: Array in Lista.PATIO:
		var poly := pts(flat)
		_lay(Array(poly), "asfalto_viejo", 0.02)
		_no_furniture(ccw(Array(poly)))
	_lay([Vector2(522,-496.46),Vector2(531,-491.98),w(-491.98),w(-496.7)], "asfalto_viejo")

func _obra_patio() -> void:
	for t: Array in Lista.BATERIA + Lista.NUEVOS + Lista.FILA + Lista.PONIENTE + Lista.NORTE + Lista.SUR:
		_tanque(t, false)
	for t: Array in Lista.GRANDES + Lista.FRENTE:
		_tanque(t, true)
	_tanque(Lista.VERDE[0], false, 1)
	# walkways along the tops, and the ladders up
	var n: Array = Lista.NUEVOS
	for q: Array in [[n[1], n[10]], [n[2], n[11]]]:
		_pasarela(Vector2(q[0][0], q[0][1]), Vector2(q[1][0], q[1][1]), 13.55)
	n = Lista.BATERIA
	for q: Array in [[n[4], n[7]], [n[12], n[15]]]:
		_pasarela(Vector2(q[0][0], q[0][1]), Vector2(q[1][0], q[1][1]), 13.05)
	n = Lista.FRENTE
	for i in 3:
		var a := Vector2(n[i][0], n[i][1])
		var b := Vector2(n[i + 1][0], n[i + 1][1])
		var d := (b - a).normalized() * 5.6
		_pasarela(a + d, b - d, 10.75)
	_escala(Lista.NUEVOS[11], 0.9)
	_escala(Lista.NUEVOS[12], 0.25)
	_escala(Lista.BATERIA[15], 1.5)
	_escala(Lista.FRENTE[0], -2.4)
	_escala(Lista.GRANDES[2], -0.6)
	# the pipes that run on their trestles along the south
	home()
	var prev := Vector2.INF
	for x: float in [441.5, 450.0, 458.5, 467.0, 475.5, 484.0, 492.5, 501.0, 509.5, 518.0]:
		var p := Vector2(x, -503.6)
		if x > 503.0:
			p.y = -503.6 + (x - 501.0) * 0.12
		var y := _h(p)
		bar(Vector3(p.x, y - 0.3, p.y), Vector3(p.x, y + 4.35, p.y), 0.14, 0.14, 0x7c868e)
		solid(Vector3(p.x,y+2.1,p.y),Vector3(.16,4.55,.16))
		if prev != Vector2.INF:
			for k in 3:
				bar(MapData.at(prev + Vector2(0, 0.2 * (k - 1)), 4.42), MapData.at(p + Vector2(0, 0.2 * (k - 1)), 4.42), 0.12, 0.12, 0xd3d8da)
		prev = p
	# the walls that shut it on the south, between what the map has there
	_pared(Vector2(440.75, -494.45), Vector2(453.7, -494.35), 2.6, "revoco")
	_pared(Vector2(468.75, -494.2), Vector2(474.8, -494.5), 2.6, "revoco")
	_pared(Vector2(474.85, -494.55), Vector2(474.85, -500.35), 2.6, "revoco")
	_pared(Vector2(474.85, -500.4), Vector2(485.1, -499.9), 2.6, "revoco")
	# The dogleg fences off the neighbour's yard, including its green gate.
	_pared(Vector2(509.65,-496.15), Vector2(522,-496.46), 2.9, "revoco")
	_pared(Vector2(522,-496.46), Vector2(531,-491.98), 2.9, "revoco")
	_pared(Vector2(531,-491.98), w(-491.98), 2.9, "revoco")
	home()

# ---------------- the brick plot and the lane ----------------
func _suelo_callejon() -> void:
	# Concrete threshold across the narrow earth strip behind the pavement.
	var apron := Vector2(.985,.17)
	var left := w(BACK_LOW+.51)
	var right := w(BACK_HIGH-.51)
	_lay([left-apron*.16,right-apron*.16,right+apron*.43,left+apron*.43],"cemento_viejo",.012)
	# the lane goes west between the yards; its mouth reaches the pavement
	var lane_w := [w(-477.35), w(-467.85), Vector2(514.0, -468.15), Vector2(486.0, -468.15), Vector2(470.9, -468.4), Vector2(470.9, -476.4), Vector2(485.0, -476.6), Vector2(512.0, -476.75)]
	_lay(lane_w, "tierra_n4", 0.02)
	_no_furniture(ccw(lane_w))

func _obra_callejon() -> void:
	var a := w(-496.55)
	# the concrete portal with its brown gate, a little back
	_pilar(w(BACK_HIGH), a, 0.52, 3.5, 0.5, "gris")
	_pilar(w(BACK_LOW+.5), a, 0.51, 3.5, 0.5, "gris")
	var g0 := w(BACK_LOW)
	var g1 := w(BACK_HIGH)
	face(g0, g1)
	var y := _span(g0, g1)
	box(-0.02, y.y + 2.97, -0.45, g0.distance_to(g1) + 0.04, 0.5, 0.46, "gris")
	solid(_xf * Vector3(g0.distance_to(g1)*.5,y.y+3.22,-.22),Vector3(g0.distance_to(g1),.5,.46),_xf.basis.get_euler().y)
	# the brick wall, the pipe that goes up it, the green gate between its piers
	var b0 := w(-483.6)
	_pared(b0, w(BACK_LOW+.45), 2.75, "ladrillo_tapia", 0x9c8672)
	_cinta(b0, w(BACK_LOW+.45), -0.5, 0.18, 0.012, "gris")
	_cinta(w(-485.1), w(-485.18), 0.0, 2.7, 0.03, 0x55504a)
	_portalon(w(-478.95), w(-483.2), 2.75, 0x3f7d4a, 0x2f5f39, 0.42)
	_pilar(w(-483.2), b0, 0.42, 3.0, 0.4, "gris")
	_pilar(w(-477.62), b0, 1.27, 2.85, 0.42, "ladrillo_tapia", 0x9c8672)
	_pared(Vector2(509.8, -477.05), w(-477.35) + Vector2(-0.02, 0.0), 2.5, "ladrillo_tapia", 0x9c8672)
	# the plots behind, on the lane: a wall with an old gate
	_pared(Vector2(475.4, -476.8), Vector2(478.6, -476.8), 2.3, "revoco")
	_portalon(Vector2(478.65, -476.8), Vector2(482.6, -476.8), 2.3, 0x7f878c, 0x5f676c)
	_pared(Vector2(482.65, -476.8), Vector2(484.95, -476.8), 2.3, "revoco")
	_pared(Vector2(473.15, -494.3), Vector2(473.2, -478.95), 2.2, "revoco")
	_pared(Vector2(473.2, -478.9), Vector2(475.35, -476.85), 2.2, "revoco")
	# the tree of the brick plot
	trees_put.append([520.6, -485.4, 0, 0.8, 0.4])
	# south of the lane: the low beige wall with the brown door, the long shed of perforated brick, its blue gates
	var c := w(-467.75)
	_pared(w(-455.15), c, 2.75, "ladrillo_beis", 0x8a7a63)
	_pared(c + Vector2(-0.3, -0.02), Vector2(527.1, -467.4), 2.75, "ladrillo_beis", 0x8a7a63)
	_pared(Vector2(520.35, -467.95), Vector2(514.45, -468.15), 2.6, "ladrillo_beis", 0x8a7a63)
	_portalon(w(-452.55), w(-455.15), 2.45, MARRON, 0x43302a, 0.0, 0.03)
	face(w(-452.55), w(-455.15))
	y = _span(w(-452.55), w(-455.15))
	box(-0.02, y.y + 2.46, -0.24, w(-452.55).distance_to(w(-455.15)) + 0.04, 0.36, 0.24, "gris")
	var ring := [w(-440.95), w(-452.5), Vector2(521.6, -451.4), Vector2(519.8, -440.6)]
	var hi := -INF
	for p: Vector2 in ring:
		hi = maxf(hi, _h(p))
	_caja(ring, hi + 3.15, "ladrillo_beis", "fibro", 0x7a6a58)
	_cinta(ring[0], ring[1], -0.5, 0.34, 0.012, "gris")
	face(ring[0], ring[1])
	box(-0.03, hi + 2.85, 0.003, w(-440.95).distance_to(w(-452.5)) + 0.06, 0.1, 0.06, "ladrillo_beis")
	_portalon(w(-438.2), w(-440.85), 2.8, 0x8b9daa, 0x4a4f54, 0.0, 0.03)
	_pared(w(-434.4), w(-438.2), 3.0, "ladrillo_beis", 0x7a6a58)
	_portalon(w(-432.4), w(-434.4), 2.6, 0x8b9daa, 0x4a4f54, 0.0, 0.03)
	_pilar(w(-431.7), w(-434.4), 0.72, 3.1, 0.5, "ladrillo_tapia", 0x7a6a58)
	_pared(w(-427.3), w(-431.7), 2.3, "ladrillo_tapia", 0x9c8672)
	_pared(Vector2(506.3, -425.6), w(-427.3) + Vector2(-0.3, 0.0), 2.1, "revoco")
	var out := Vector2(0.985, 0.17)
	_matas([[w(-484.0) + out * 0.13, w(-492.8) + out * 0.13, 1.1], [w(-441.2) + out * 0.13, w(-452.3) + out * 0.13, 1.4], [w(-456.0) + out * 0.13, w(-467.4) + out * 0.13, 1.2],
		[Vector2(486.0, -475.9), Vector2(531.0, -476.6), 0.6], [Vector2(488.0, -468.9), Vector2(531.5, -468.6), 0.6], [Vector2(472.0, -472.3), Vector2(531.0, -472.4), 1.3]], 1302)

# ---------------- across the street ----------------
func _suelo_este() -> void:
	# From the gate to the first tyre marks. The far end of this apron
	# blends into the bank, well before the open bays of the panel shed.
	var apron := [SOLAR_A-Vector2(1.13,0),SOLAR_B,Vector2(556.4,-487.8),Vector2(564,-491.2),
		Vector2(567.2,-493.8),Vector2(565.6,-500.3),Vector2(561,-502.9),Vector2(552,-501)]
	_lay(apron,"cemento_viejo",.018)
	_no_furniture(ccw(apron))
	var floor_bays := [Vector2(587,-493.4),Vector2(589,-484.8),Vector2(615.95,-489.3),
		Vector2(614.65,-497.42),Vector2(605,-497.4),Vector2(593.2,-498.5)]
	_lay(floor_bays,"asfalto_viejo",.027)
	_no_furniture(ccw(floor_bays))
	# the two dirt ways, and the concrete at the plots' gates
	var way := [e(-476.0) + Vector2(1.2, 0.0), Vector2(556.9, -477.9), Vector2(575.0, -481.0), Vector2(576.0, -474.6), Vector2(544.6, -470.0)]
	_lay(way, "tierra_n4", 0.02)
	_no_furniture(ccw(way))
	way = [e(-539.4), Vector2(560.6, -543.9), Vector2(581.0, -558.6), Vector2(586.5, -551.0), Vector2(567.0, -538.2), e(-527.6)]
	_lay(way, "tierra_n4", 0.02)
	_no_furniture(ccw(way))
	way = [e(-444.2), Vector2(549.8, -445.6), Vector2(549.0, -436.4), e(-437.2)]
	_lay(way, "cemento_viejo", 0.02)
	_no_furniture(ccw(way))

func _obra_este() -> void:
	# the grey wall, along the street and round by the dirt way, up to the nave of the solar panels
	_pared(e(-527.0), SOLAR_A, 2.35, "revoco")
	_cinta(e(-527.0), e(-498.6), -0.5, 0.95, 0.02, "revoco_bajo")
	for i in range(1, SENDA.size()):
		_pared(SENDA[i], SENDA[i - 1], 2.35, "revoco")
	# its gate, in the splay down to the block nave
	var s0 := SOLAR_A
	var s1 := SOLAR_B
	var d := s0.direction_to(s1)
	_pilar(s0, s1, 0.45, 2.95, 0.45, "gris")
	_pilar(s0 + d * 5.65, s1, 0.45, 2.95, 0.45, "gris")
	# Finish inside the existing block corner. Stopping at the surveyed
	# gate line (s1) left daylight between this return and the workshop.
	var join: Vector2 = BLOQUES[1] + Vector2(.12,.07)
	_pared(s0 + d * 6.1, join, 2.65, "revoco")
	_cinta(s0 + d * 6.1, join, -.35, .92, .012, "revoco_bajo")
	# Convex mirror and the faded no-smoking sign on the south pier.
	var pier := s0+d*5.65
	var base := _span(pier,pier+d*.45).y
	face(pier,s1)
	var frame := _xf
	box(.16,base+3,-.24,.13,.25,.13,0x423930)
	_xf = frame*Transform3D(Basis(Vector3.UP,-.37)*Basis(Vector3.RIGHT,1.66),Vector3(.22,base+3.34,-.16))
	drum(Vector3.ZERO,.29,.29,.09,0x413839,18)
	drum(Vector3(0,.09,0),.262,.262,.015,0x53616b,18)
	drum(Vector3(-.065,.105,-.095),.08,.08,.008,0x82919a,12)
	_xf = frame
	box(.073,base+1.35,.052,.30,.41,.018,0xf5ebd6)
	box(.076,base+1.35,.071,.294,.10,.01,0x9f392b)
	_xf = frame*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(.22,base+1.60,.075))
	drum(Vector3.ZERO,.119,.119,.012,0xb03d2c,14)
	drum(Vector3(0,.012,0),.093,.093,.008,0xf4ebda,14)
	_xf = frame
	box(.14,base+1.572,.096,.155,.026,.008,0x303636)
	bar(Vector3(.15,base+1.675,.107),Vector3(.29,base+1.52,.107),.018,.019,0xb03d2c)
	home()
	# the block nave: vents under the eave, brick to the lane
	var hi := -INF
	for p: Vector2 in BLOQUES:
		hi = maxf(hi, _h(p))
	var top := hi + 3.45
	_caja(BLOQUES, top, "gris", "fibro", 0x6f6a62)
	var mid := Vector2(551.4, -483.0)
	var l := _lado(BLOQUES[0], BLOQUES[1], mid)
	var ln := face(l[0], l[1])
	_block_front(ln, _span(l[0], l[1]).x - 0.4, top - 0.02, 0.012)
	for k in 7:
		box(0.95 + k * 1.75, top - 0.62, 0.02, 0.62, 0.24, 0.02, 0x35332f)
	for k in 4:
		box(0.0 + k * (ln - 0.3) / 3.0, _span(l[0], l[1]).x - 0.4, 0.014, 0.3, top - _span(l[0], l[1]).x + 0.36, 0.05, 0x9f978a)
	l = _lado(BLOQUES[3], BLOQUES[0], mid)
	ln = face(l[0], l[1])
	box(0.0, _span(l[0], l[1]).x - 0.4, 0.006, ln, top - _span(l[0], l[1]).x + 0.38, 0.04, "ladrillo_tapia")
	# the long nave of the panels, open on the yard's side
	hi = -INF
	for p: Vector2 in PLACAS:
		hi = maxf(hi, _h(p))
	top = hi + 4.2
	# Keep the original roofline and gable. The last three bays are a
	# drive-through loading shed, not a convex hull enclosing the whole plot.
	var cut := 0.552
	_caja([PLACAS[0],PLACAS[1],PLACAS[1].lerp(PLACAS[2],cut),PLACAS[0].lerp(PLACAS[3],cut)], top, "revoco", "fibro", 0x8b9396)
	_bays(top, cut)
	home()
	for i in 4:
		for j in 2:
			var c: Array = []
			for q: Array in [[i * 0.25 + 0.006, j * 0.5 + 0.03], [(i + 1) * 0.25 - 0.006, j * 0.5 + 0.03], [(i + 1) * 0.25 - 0.006, (j + 1) * 0.5 - 0.03], [i * 0.25 + 0.006, (j + 1) * 0.5 - 0.03]]:
				var v: Vector2 = (PLACAS[0] as Vector2).lerp(PLACAS[3], q[0]).lerp((PLACAS[1] as Vector2).lerp(PLACAS[2], q[0]), q[1])
				c.append(Vector3(v.x, top + 0.13, v.y))
			quad(c[0], c[1], c[2], c[3], 0x31435c, Vector3.UP)
	l = _lado(PLACAS[0].lerp(PLACAS[3],cut), PLACAS[0], Vector2(586.0, -488.0))
	ln = face(l[0], l[1])
	for k in 5:                                   # clerestory of the enclosed part
		box(.7 + k * 6.4, top - 1.75, 0.005, 5.6, 1.35, 0.02, 0x3a3c3e)
	# the white and blue nave, its side of brick to the lane, the wall that goes on
	hi = -INF
	for p: Vector2 in BLANCA_T:
		hi = maxf(hi, _h(p))
	top = hi + 3.9
	_caja(BLANCA_T, top, "blanco", "fibro", 0x8b9396)
	mid = Vector2(553.0, -462.6)
	l = _lado(BLANCA_T[0], BLANCA_T[1], mid)
	ln = face(l[0], l[1])
	var y := _span(l[0], l[1])
	_cinta(l[0], l[1], -0.5, 1.05, 0.012, 0x33469c)
	face(l[0], l[1])
	_chapa(ln - 3.55, y.y + 0.02, 2.5, 2.9, 0x55708f, 0x3f566f, 0.02)
	l = _lado(BLANCA_T[1], BLANCA_T[2], mid)
	ln = face(l[0], l[1])
	box(0.0, _span(l[0], l[1]).x - 0.4, 0.006, ln - 0.05, top - _span(l[0], l[1]).x + 0.38, 0.04, "ladrillo_tapia")
	hi = -INF
	for p: Vector2 in ANEJO:
		hi = maxf(hi, _h(p))
	_caja(ANEJO, hi + 3.0, "ladrillo_tapia", "fibro", 0x9c8672)
	home()
	var ch := Vector2(552.6, -468.2)
	box(ch.x - 0.45, top - 0.2, ch.y - 0.45, 0.9, 1.25, 0.9, "ladrillo_tapia")
	box(ch.x - 0.55, top + 1.05, ch.y - 0.55, 1.1, 0.1, 1.1, 0x8b9396)
	_pared(Vector2(596.0, -477.0), Vector2(571.6, -473.45), 2.3, "ladrillo_tapia", 0x9c8672)
	# the wall of the plot, its two pointed piers, the open mouth
	var q0 := Vector2(541.3, -453.3)
	_pared(q0, e(-445.0), 2.45, "revoco")
	for q: Array in [[e(-445.0), e(-444.3)], [e(-437.1), e(-436.4)]]:
		_pilar(q[0], q[1], 0.6, 2.95, 0.6, "ladrillo_tapia", 0xa5694c)
		var p := (q[0] as Vector2).lerp(q[1], 0.45)
		drum(Vector3(p.x + 0.25, _h(p) + 3.0, p.y - 0.05), 0.33, 0.05, 0.42, 0xa5694c, 8)
	_pared(e(-436.45), e(-414.0), 2.3, "revoco")
	_pilar(e(-414.0), e(-413.0), 0.45, 2.5, 0.45, "gris")
	# the low brown shed inside
	hi = -INF
	for p: Vector2 in PARDA:
		hi = maxf(hi, _h(p))
	_caja(PARDA, hi + 2.75, "revoco", "fibro", 0x5b4a48)
	home()
	for i in range(1, PARDA.size() - 1):
		roof([Vector3(PARDA[0].x, hi + 2.85, PARDA[0].y), Vector3(PARDA[i].x, hi + 2.85, PARDA[i].y), Vector3(PARDA[i + 1].x, hi + 2.85, PARDA[i + 1].y)], 0x574643)
	# heaps of earth in the plot
	for q: Array in [[Vector2(556.0, -442.0), 4.2, 1.5], [Vector2(561.5, -437.0), 5.0, 1.9], [Vector2(553.6, -434.4), 3.0, 1.1]]:
		var p: Vector2 = q[0]
		ball(Vector3(p.x, _h(p) - 0.25, p.y), q[1], "arcen", float(q[2]) / float(q[1]), 14, 7)
		solid(Vector3(p.x, _h(p) + float(q[2]) * 0.3, p.y), Vector3(float(q[1]) * 1.25, float(q[2]) * 0.9, float(q[1]) * 1.25))
	var out := Vector2(-0.985, -0.17)
	_matas([[e(-526.6) + out * 0.13, e(-499.0) + out * 0.13, 1.4], [e(-436.0) + out * 0.13, e(-414.4) + out * 0.13, 0.9], [Vector2(558.0, -477.3), Vector2(575.0, -480.2), 0.4],
		[Vector2(546.0, -470.7), Vector2(575.0, -474.9), 0.45], [Vector2(552.0, -443.0), Vector2(566.0, -434.0), 0.5], [Vector2(561.4, -543.2), Vector2(580.6, -557.4), 0.7], [Vector2(568.2, -538.6), Vector2(585.0, -549.4), 0.8]], 1303)
	# Dry verge alongside the rubble yard. Keep the two wheel tracks clear.
	_matas([[Vector2(653.1,-485.4),Vector2(665.4,-483.9),.29],
		[Vector2(652.8,-486.2),Vector2(665,-484.8),.43],
		[Vector2(645.8,-495.5),Vector2(665.3,-491.2),.36],
		[Vector2(648.1,-496.3),Vector2(663.1,-492.8),.42]],1447)
	var shrub := Vector2(655.4,-484.6)
	for i in 7:
		var bush := shrub + Vector2.from_angle(i*2.35)*(.16*i)
		ball(MapData.at(bush,.29),.72-.04*i,0x778449 if i%2 else 0x606f40,1.13,7,4)
	# who strolls along here goes round the lamps and the two naves that stand out into the pavement (MapData.walk_line)
	for q: Array in [[BLOQUES[0], BLOQUES[1]], [BLANCA_T[0], BLANCA_T[1]], [s1, s0.lerp(s1, 0.5)], [q0, q0.lerp(e(-445.0), 0.5)]]:
		MapData.keep_walk_clear(PackedVector2Array([q[0], q[1], (q[1] as Vector2) + Vector2(0.5, 0), (q[0] as Vector2) + Vector2(0.5, 0)]))
	for p: Vector2 in FAROLAS_T["este"]:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	for p: Vector2 in POSTES_T["este"]:
		_pole(p)
	_wires()

func _bays(top: float, cut: float) -> void:
	var a: Vector2 = PLACAS[0].lerp(PLACAS[3],cut)
	var b: Vector2 = PLACAS[1].lerp(PLACAS[2],cut)
	var end: Vector2 = PLACAS[3]
	var outer: Vector2 = PLACAS[2]
	var span := face(a,end)
	var turn := _xf.basis.get_euler().y
	var tf := _xf
	var depth := a.distance_to(b)
	var steel := 0x4a5a61
	box(0,top-.17,0,span,.22,depth,"fibro")
	solid(tf*Vector3(span*.5,top-.065,depth*.5),Vector3(span,.23,depth),turn)
	# Full-height blockwork at the roadside gable retains the old silhouette.
	var lo := minf(_h(end),_h(outer))-.25
	box(span-.22,lo,0,.24,top-lo,depth,"ladrillo_tapia")
	var ridge := Vector3(span+.02,top+.68,depth*.5)
	for side in [0.0,depth]:
		var edge := Vector3(span+.02,top,side)
		if side==0:
			tri(edge,ridge,Vector3(span+.02,top,depth-side),"ladrillo_tapia",Vector3.RIGHT)
		bar(edge,ridge,.16,.13,0x846355)
		box(span-.13,lo,side-.08,.21,top-lo,.16,0xa69e8c)
	box(span-.08,lo,0,.16,.72,depth,"revoco_bajo")
	solid(tf*Vector3(span-.105,(top+lo)*.5,depth*.5),Vector3(.24,top-lo,depth),turn)
	for z: float in [.14,depth-.14]:
		box(0,top-.65,z-.16,span,.7,.32,0x939da1)
		box(0,top-.69,z-.18,span,.11,.36,steel)
		for x: float in [0.26, 19.65 if z<1 else 9.4, span-.42]:
			var foot := tf*Vector3(x,0,z)
			var y := _h(Vector2(foot.x,foot.z))-.08
			box(x-.15,y,z-.15,.3,top-y-.4,.3,steel)
			box(x-.24,y,z-.24,.48,.86,.48,0xb7af9f)
			for j in 4:
				box(x-.168,y+.87+j*.23,z-.168,.336,.23,.336,0xe5b747 if j%2 else 0x343737)
			solid(foot+Vector3.UP*((top+y)*.5),Vector3(.46,top-y,.46),turn)
			var brace := 1.0 if x<span*.5 else -1.0
			bar(Vector3(x,top-1.6,z),Vector3(x+brace*1.25,top-.63,z),.14,.16,steel)
	# Steel trusses, galvanised joists and two old strip lights under the panels.
	for j in 6:
		var x := .15+j*(span-.3)/5.0
		box(x-.08,top-1.02,0,.16,.13,depth,steel)
		for k in 10:
			bar(Vector3(x,top-(.95 if k%2 else .2),depth*k/10),Vector3(x,top-(.2 if k%2 else .95),depth*(k+1)/10),.063,.06,steel)
		if j in [2,4]:
			box(x-.13,top-1.11,2.77,.26,.12,2.3,0x232e31)
			box(x-.10,top-1.14,2.85,.2,.04,2.14,0xfff0cc)
	for i in 4:
		box(0,top-.31,1.15+i*1.84,span,.16,.095,steel)
	home()

## a front of breeze blocks on the frame being built, `ln` long, up to `top`
func _block_front(ln: float, lo: float, top: float, z: float) -> void:
	var u := ln / 1.6
	var v := (top - lo) / 1.6
	quad(Vector3(0, lo, z), Vector3(ln, lo, z), Vector3(ln, top, z), Vector3(0, top, z), "bloque_claro", Vector3(0, 0, 1), [Vector2(0, v), Vector2(u, v), Vector2(u, 0), Vector2(0, 0)])

# ---------------- the gate on the Carretera de Villacañas ----------------
func _suelo_frente() -> void:
	# The kerb is not parallel with the wall. Tuck both ends of the drive
	# under the old paving and meet the yard behind the sliding leaves.
	var d := FRONT_A.direction_to(FRONT_B)
	var n := -d.orthogonal()
	_lay([FRONT_A-d*.15-n*.1,FRONT_B+d*.10-n*.1,
		FRONT_B+d*.28+n*2.23,FRONT_A-d*.07+n*3.16],"cemento_viejo",.012)
	for x: float in [2.4,5.7,9.0]:
		var p := FRONT_A+d*x
		bar(MapData.at(p+n*.62,.018),MapData.at(p+n*(3.04-x*.075),.018),.02,.009,0x897f74)

func _obra_frente() -> void:
	var a := FRONT_A
	var b := FRONT_B
	var d := (b - a).normalized()
	var ln := a.distance_to(b)
	for q: Array in [[0.0, 2.3], [9.1, ln]]:
		var p := a + d * float(q[0])
		var r := a + d * float(q[1])
		_pared(p, r, 2.75, "blanco", 0xb98f76)
		_cinta(p, r, -0.5, 0.62, 0.012, 0x1f45a8)
	for q: float in [2.3, 8.65]:
		_pilar(a + d * q, b, 0.45, 3.0, 0.4, "blanco", 0xb98f76)
		_cinta(a + d * (q - 0.01), a + d * (q + 0.46), -0.5, 0.62, 0.062, 0x1f45a8)
	# the metre between the white wall that was there and the depot
	_pared(Vector2(373.93, -593.33), Vector2(373.26, -592.66), 2.5, "blanco", 0xb98f76)
	_cinta(Vector2(373.93, -593.33), Vector2(373.26, -592.66), -0.5, 0.62, 0.012, 0x1f45a8)
	# behind the shed of the corner, the three metres that were open between the two naves
	_pared(Vector2(350.2, -548.95), Vector2(347.15, -549.78), 2.4, "revoco")
