extends "res://scripts/rosa_sur.gd"
## The forecourt of the Avenida de los Reyes Católicos before the Errejota (second tour with Street View, fourth place;
## the user, 26 Dec 2026: «Sigue»). The garage and the oil mill stood by hand already; between them and the corner of the
## Calle de los Pajaritos the game had bare earth, dry plants and a blind wall. From Street View (November 2024), Catastro
## and the IGN's aerial photo kept in tools/ign/errejota_hi.jpg:
##   the ground   one worn asphalt from the road to the fronts, with no kerb nor pavement
##   the shop     the front of the store of the corner (paj_rc19) on this road: a white wall that climbs to a gable, the
##                spare parts shop with its glass and its board, a wide gate of white sheet, meters, cables
##   the cars     nose to the fronts, and more on the bare earth across the road
## No real name nor brand is put up. The Errejota's front and showroom are not touched; its pale floor gets the same asphalt
## over it, without the painted bays, which the real one has not got.

const EJE_C := [Vector2(275.4, -517.7), Vector2(250.5, -479.4)]          # the road's middle, south-westwards; 7.5 m wide
const TA := Vector2(239.77, -490.07)         # the shop's front: its corner with the Pajaritos...
const TB := Vector2(248.44, -506.10)         # ...and where the Errejota's begins
const BOCA_E := Vector2(254.68, -515.54)     # the Errejota's doorway (map.json, "garages"), its floor out from it: 24.6 x 11 m
const FUERA := Vector2(0.8341, 0.5516)
const LADO := Vector2(0.5516, -0.8341)
const PAJARITOS := Vector2(0.8876, 0.4606)   # along the other front of the shop, towards the crossing
const BAJO := 0.02                           # the asphalt over the Errejota's floor
const ALTO_C := 0.09                         # (as cantarranas.gd: clear over the town's pavement, and people are still stood on it)
const S_INI := 3.0                           # the forecourt's ends along the road
const S_FIN := 36.5
const S_ENF := 33.0                          # (the earth across the road ends before its lamp and the crossing)
const CARA := 0.1                            # how far the shop's wall comes out of the map's
## the top of the wall, along it: [metres from TA, height]
const PERFIL := [[0.0, 4.45], [6.5, 5.65], [11.1, 5.8], [13.85, 7.0], [18.22, 5.2]]
const BLANCO := 0xf1efe6
const MARCO_C := 0xe9ebe8
const VIDRIO := 0x2c3f4c
## the bays: [along the shop's front, out of it] nose to it; [along the road, out of its middle] on the earth across it
const NARIZ := [[1.9, 1.6], [5.0, 1.6], [8.1, 1.6], [10.9, 1.5], [16.9, 1.6]]
const TALLER := [[-9.7, 1.1], [-6.9, 1.1], [9.4, 1.2]]                   # [to the right of the Errejota's doorway, out of its front]
const ENFRENTE := [[6.5, -8.2], [9.6, -8.4], [17.4, -8.1], [20.6, -8.3], [27.0, -8.2]]

var ground_y := 0.0

## `s` metres along the road, `d` out of its middle (+ the fronts' side)
static func rc(s: float, d := 0.0) -> Vector2:
	var u: Vector2 = (EJE_C[1] - EJE_C[0]).normalized()
	return EJE_C[0] + u * s + Vector2(-u.y, u.x) * d

func build(world) -> void:
	W = world
	parte = "recambios"
	name = "Recambios"
	what = "the forecourt of the Reyes Católicos"
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["asfalto_viejo"] = W._tmat(0xa39e96, "asphalt", 3.8)
	_mats["arcen"] = W._tmat(0xb09a7c, "tierra", 2.7)
	_mats["cal"] = _glow(Tex.mat("painted_plaster_wall", Color(1.24, 1.19, 1.08)), 0.1)
	_mats["chapa_blanca"] = _glow(_sheets(Color(1.55, 1.56, 1.55)), 0.12)
	lane.append([EJE_C[0], EJE_C[1], 3.75])
	ground_y = MapData.height(TA.lerp(TB, 0.5))
	_suelo()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_tienda()
	_detalles()
	home()
	_commit()

# ---------------- the ground ----------------
## from the road's edge up onto it, over the town's pavement and its kerb (none of its pale edge is left in sight)
func _borde(s0: float, s1: float, side: float, key: String) -> void:
	home()
	var n := maxi(1, roundi((s1 - s0) / 3.0))
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		for r: Array in [[3.66, 0.012, 3.74, ALTO_C - 0.012], [3.74, ALTO_C - 0.012, 4.9, ALTO_C - 0.012]]:
			var p := MapData.at(rc(a, float(r[0]) * side), r[1])
			var q := MapData.at(rc(b, float(r[0]) * side), r[1])
			var q2 := MapData.at(rc(b, float(r[2]) * side), r[3])
			var p2 := MapData.at(rc(a, float(r[2]) * side), r[3])
			tri(p, q, q2, key, Vector3.UP)
			tri(p, q2, p2, key, Vector3.UP)

## a point before the Errejota: `x` to the right of its doorway, `z` out of its front
static func pt(x: float, z: float) -> Vector2:
	return BOCA_E + LADO * x + FUERA * z

func _suelo() -> void:
	# before the shop: up to its wall, to the Errejota's floor and to the pavement of the corner
	_borde(S_INI, S_FIN, 1.0, "asfalto_viejo")
	var esquina := [rc(S_FIN, 4.1), rc(S_FIN + 2.0, 4.9), rc(S_FIN + 4.9, 5.3), TA + PAJARITOS * 6.3, TA]
	var solar := [rc(S_INI, 4.1)] + esquina + [TB, pt(-12.0, 0.3), pt(-12.0, 10.7), rc(S_INI, 5.4)]
	_lay(solar, "asfalto_viejo", ALTO_C)
	_no_furniture(ccw(solar.duplicate()))
	_falda(rc(S_FIN, 3.7), rc(S_FIN, 4.1), rc(0.6, 0) - rc(0, 0), ALTO_C, 0.0, "asfalto_viejo")
	for i in range(1, esquina.size()):
		var a: Vector2 = esquina[i - 1]
		var b: Vector2 = esquina[i]
		var o := (b - a).normalized().orthogonal() * 0.45
		if Geometry2D.is_point_in_polygon((a + b) / 2.0 + o * 0.2, PackedVector2Array(solar)):
			o = -o
		_falda(a, b, o, ALTO_C, 0.0, "asfalto_viejo")
	# over the Errejota's floor, and down onto it all along
	var losa := [pt(-12.35, 0.3), pt(-12.35, 11.02), pt(12.35, 11.02), pt(12.35, 0.3)]      # (all of the pale floor and the painted lines, garage.gd)
	_lay(losa, "asfalto_viejo", BAJO)
	_no_furniture(ccw(losa.duplicate()))
	_falda(pt(-12.0, 0.3), pt(-12.0, 10.7), LADO * 0.6, ALTO_C, BAJO - 0.01, "asfalto_viejo")
	_falda(rc(S_INI, 5.4), pt(-12.0, 10.7), -FUERA * 0.6, ALTO_C, BAJO - 0.01, "asfalto_viejo")
	_falda(rc(S_INI, 3.7), rc(S_INI, 5.4), rc(0, 0) - rc(1, 0), ALTO_C, 0.0, "asfalto_viejo")
	# across the road: the earth the cars have worn, ragged at its back
	_borde(S_INI, S_ENF, -1.0, "arcen")
	var back: Array = []
	for i in 10:
		back.append(rc(S_ENF - (S_ENF - S_INI) * i / 9.0, (-6.3 if i in [0, 9] else -9.6) - 0.9 * fposmod(sin(i * 12.9898) * 43758.5453, 1.0)))
	_lay([rc(S_INI, -4.1), rc(S_ENF, -4.1)] + back, "arcen", ALTO_C)
	_no_furniture(ccw([rc(S_INI, -3.8), rc(S_ENF, -3.8)] + back))
	for i in range(1, back.size()):
		_falda(back[i - 1], back[i], (rc(0, -1) - rc(0, 0)) * 0.7, ALTO_C, -0.05, "arcen")
	_falda(rc(S_INI, -3.85), back[-1], rc(0, 0) - rc(1, 0), ALTO_C, -0.05, "arcen")
	_falda(rc(S_ENF, -3.85), back[0], rc(1, 0) - rc(0, 0), ALTO_C, -0.05, "arcen")

# ---------------- the shop ----------------
static func alto(x: float) -> float:
	for i in range(1, PERFIL.size()):
		if x <= float(PERFIL[i][0]):
			return lerpf(PERFIL[i - 1][1], PERFIL[i][1], (x - float(PERFIL[i - 1][0])) / (float(PERFIL[i][0]) - float(PERFIL[i - 1][0])))
	return PERFIL[-1][1]

func _tienda() -> void:
	var ln := face(TA, TB)
	var y := ground_y
	# the wall itself, cut to its outline, with its back and its top (it stands up over the roof behind)
	for i in range(1, PERFIL.size()):
		var x0: float = PERFIL[i - 1][0]
		var x1 := minf(float(PERFIL[i][0]), ln)
		var h0: float = PERFIL[i - 1][1]
		var h1: float = PERFIL[i][1]
		for z: float in [CARA, -0.12]:
			quad(Vector3(x0, y - 0.4, z), Vector3(x1, y - 0.4, z), Vector3(x1, y + h1, z), Vector3(x0, y + h0, z), "cal", Vector3(0, 0, signf(z)),
				[Vector2(x0, 0.4) / 2.6, Vector2(x1, 0.4) / 2.6, Vector2(x1, -h1) / 2.6, Vector2(x0, -h0) / 2.6])
		var up := Vector3(h0 - h1, x1 - x0, 0).normalized()
		quad(Vector3(x0, y + h0 + 0.05, CARA + 0.06), Vector3(x1, y + h1 + 0.05, CARA + 0.06), Vector3(x1, y + h1 + 0.05, -0.18), Vector3(x0, y + h0 + 0.05, -0.18), 0xb5b1a6, up)
		quad(Vector3(x0, y + h0 - 0.05, CARA + 0.06), Vector3(x1, y + h1 - 0.05, CARA + 0.06), Vector3(x1, y + h1 + 0.05, CARA + 0.06), Vector3(x0, y + h0 + 0.05, CARA + 0.06), 0xa5a196, Vector3(0, 0, 1))
	quad(Vector3(0, y - 0.4, -0.12), Vector3(0, y - 0.4, CARA), Vector3(0, y + 4.45, CARA), Vector3(0, y + 4.45, -0.12), "cal", Vector3(-1, 0, 0))
	quad(Vector3(ln, y - 0.4, CARA), Vector3(ln, y - 0.4, -0.12), Vector3(ln, y + 5.2, -0.12), Vector3(ln, y + 5.2, CARA), "cal", Vector3(1, 0, 0))
	# what the damp has done at its foot
	_piel(0.0, ln, y - 0.2, y + 0.28, CARA + 0.012, 0xd9d3c3)
	# the shop: two windows behind their grille and the glass between them
	_hueco(0.74, 2.2, y + 0.5, y + 2.68, true)
	_hueco(7.97, 9.48, y + 0.75, y + 2.7, true)
	_vidriera(2.5, 7.36, y + 0.05, y + 2.76)
	# the board: what they sell, nobody's name
	box(1.77, y + 3.0, CARA, 6.05, 0.87, 0.14, 0xf6f5f0)
	for e: Array in [[1.77, 3.0, 6.05, 0.05], [1.77, 3.82, 6.05, 0.05], [1.77, 3.0, 0.05, 0.87], [7.77, 3.0, 0.05, 0.87]]:
		box(e[0], y + float(e[1]), CARA + 0.002, e[2], e[3], 0.16, 0x8d2f2a)
	_text("Recambios Agrícolas", Vector3(4.35, y + 3.55, CARA + 0.165), 112, 0xb3322b)
	_text("Accesorios · Lubricantes · Filtros", Vector3(4.35, y + 3.17, CARA + 0.165), 50, 0x3a3d42)
	box(7.0, y + 3.2, CARA + 0.14, 0.5, 0.5, 0.012, 0x3f7a48)       # (the badge: a cog)
	for k in 8:
		var t := TAU * k / 8.0
		tbox(Transform3D(Basis(Vector3(0, 0, 1), t).scaled_local(Vector3(0.08, 0.38, 0.01)), Vector3(7.25, y + 3.45, CARA + 0.158)), 0xf0eee6)
	drum_z(Vector3(7.25, y + 3.45, CARA + 0.155), 0.14, 0.02, 0xf0eee6)
	drum_z(Vector3(7.25, y + 3.45, CARA + 0.17), 0.06, 0.012, 0x3f7a48)
	# the grille of the vent low on the wall
	_piel(10.37, 11.37, y + 0.96, y + 1.83, CARA + 0.012, 0xc9c6bb)
	for k in 6:
		box(10.42 + k * 0.18, y + 0.92, CARA, 0.025, 0.95, 0.05, 0x55585a)
	for k in 3:
		box(10.35, y + 1.05 + k * 0.33, CARA, 1.04, 0.025, 0.045, 0x55585a)
	# the gate: two leaves of white sheet, the row of slats at their top
	box(12.36, y - 0.1, CARA, 3.5, 3.76, 0.02, 0xc7c5bc)
	_piel(12.46, 14.09, y + 0.02, y + 3.2, CARA + 0.05, "chapa_blanca", 1.4)
	_piel(14.13, 15.76, y + 0.02, y + 3.2, CARA + 0.05, "chapa_blanca", 1.4)
	_piel(12.46, 15.76, y + 3.2, y + 3.6, CARA + 0.035, 0x3e4245)
	for k in 19:
		box(12.48 + k * 0.18, y + 3.2, CARA, 0.07, 0.4, 0.05, 0xdfe1de)
	box(12.36, y + 3.58, CARA, 3.5, 0.09, 0.09, 0xd2d0c6)
	box(14.2, y + 1.35, CARA + 0.05, 0.05, 0.3, 0.03, 0x4b4e50)
	for x0: float in [12.46, 14.13]:
		box(x0, y + 1.75, CARA + 0.045, 1.63, 0.04, 0.012, 0xc9ccc9)

## a window sunk in its white frame, the grille before it
func _hueco(x0: float, x1: float, y0: float, y1: float, bars: bool) -> void:
	box(x0 - 0.06, y0 - 0.06, CARA, x1 - x0 + 0.12, y1 - y0 + 0.12, 0.03, MARCO_C)
	_piel(x0, x1, y0, y1, CARA + 0.035, VIDRIO)
	_piel(x0 + 0.05, x1 - 0.05, y0 + (y1 - y0) * 0.62, y1 - 0.05, CARA + 0.04, 0xb9beb9)       # (the blind half down)
	if bars:
		for k in 9:
			box(x0 + (x1 - x0) * k / 8.0 - 0.009, y0, CARA + 0.05, 0.018, y1 - y0, 0.018, 0x9a9e9f)
		for k in 7:
			box(x0, y0 + (y1 - y0) * k / 6.0 - 0.009, CARA + 0.05, x1 - x0, 0.018, 0.022, 0x9a9e9f)

func _vidriera(x0: float, x1: float, y0: float, y1: float) -> void:
	box(x0 - 0.12, y0 - 0.1, CARA, x1 - x0 + 0.24, y1 - y0 + 0.22, 0.03, 0xa8abab)
	_piel(x0, x1, y0, y1, CARA + 0.035, VIDRIO)
	for q: Array in [[0.12, 0.9, 1.5, 0x4b3f35], [1.15, 0.8, 1.15, 0x55606a], [3.75, 0.85, 1.7, 0x5a4a3a]]:                 # (the shelves inside)
		_piel(x0 + float(q[0]), x0 + float(q[0]) + float(q[1]), y0 + 0.05, y0 + float(q[2]), CARA + 0.04, q[3])
		for k in 3:
			_piel(x0 + float(q[0]) + 0.05, x0 + float(q[0]) + float(q[1]) - 0.05, y0 + 0.2 + k * 0.38, y0 + 0.32 + k * 0.38, CARA + 0.045, [0xb3322b, 0xd0a53a, 0x3f68ae][k])
	for x: float in [x0, x0 + 1.05, x0 + 2.15, x0 + 3.45, x1 - 0.08]:
		box(x, y0, CARA + 0.03, 0.08, y1 - y0, 0.05, MARCO_C)
	for q: Array in [[x0, y1 - 0.08, x1 - x0], [x0, y0 + 2.08, x1 - x0], [x0, y0, x1 - x0], [x0 + 2.15, y0 + 0.95, 1.38], [x0, y0 + 0.95, 1.1]]:
		box(q[0], q[1], CARA + 0.03, q[2], 0.08, 0.052, MARCO_C)
	box(x0 + 3.3, y0 + 0.95, CARA + 0.08, 0.04, 0.35, 0.04, 0x55585a)
	quad(Vector3(x1 - 1.1, y0 + 0.1, CARA + 0.05), Vector3(x1 - 0.8, y0 + 0.1, CARA + 0.05), Vector3(x1 - 0.35, y0 + 2.0, CARA + 0.05), Vector3(x1 - 0.65, y0 + 2.0, CARA + 0.05), 0x4c6472, Vector3(0, 0, 1))
	box(x0 - 0.1, y0 - 0.12, CARA, x1 - x0 + 0.2, 0.14, 0.32, 0xb7b3a8)          # the step

## a disc on the wall
func drum_z(mid: Vector3, r: float, deep: float, key) -> void:
	var n := 12
	for i in n:
		var a := Vector3(cos(TAU * i / n), sin(TAU * i / n), 0) * r
		var b := Vector3(cos(TAU * (i + 1) / n), sin(TAU * (i + 1) / n), 0) * r
		tri(mid + Vector3(0, 0, deep), mid + a + Vector3(0, 0, deep), mid + b + Vector3(0, 0, deep), key, Vector3(0, 0, 1))

func _detalles() -> void:
	face(TA, TB)
	var y := ground_y
	var iron := 0x6d7072
	# the cable along the wall, its boxes, the two pipes, the lamp of the alarm
	var prev := Vector3(0.05, y + 4.0, CARA + 0.03)
	for q: Array in [[4.0, 4.28], [8.6, 4.5], [9.5, 4.42], [12.0, 4.38], [15.0, 4.4], [18.1, 4.44]]:
		var next := Vector3(q[0], y + float(q[1]), CARA + 0.03)
		bar(prev, next, 0.035, 0.035, 0x3a3a3c)
		prev = next
	bar(Vector3(11.36, y + 4.4, CARA + 0.03), Vector3(11.36, y + 5.6, CARA + 0.03), 0.03, 0.03, 0x3a3a3c)
	bar(Vector3(9.62, y + 1.75, CARA + 0.04), Vector3(9.62, y + 4.4, CARA + 0.04), 0.045, 0.045, 0xd8d6cd)
	box(9.5, y + 1.2, CARA, 0.42, 0.5, 0.14, 0xc9ccca)
	box(9.55, y + 3.6, CARA, 0.17, 0.32, 0.1, iron)
	box(8.45, y + 3.5, CARA, 0.24, 0.26, 0.16, 0xe4e2da)
	box(8.51, y + 3.42, CARA + 0.05, 0.12, 0.1, 0.1, 0xb3322b)
	bar(Vector3(16.75, y + 0.2, CARA + 0.04), Vector3(16.75, y + 4.35, CARA + 0.04), 0.05, 0.05, 0xc9c6bb)
	box(16.55, y + 3.05, CARA, 0.3, 0.42, 0.13, 0xb9bcbb)
	box(16.95, y + 1.3, CARA, 0.62, 0.66, 0.17, 0xd4d2c8)
	_piel(17.06, 17.46, y + 1.5, y + 1.84, CARA + 0.175, 0xa9a68c)
	box(9.7, y + 2.75, CARA, 0.3, 0.42, 0.02, 0xe8e2c4)
	bar(Vector3(17.95, y + 0.1, CARA + 0.06), Vector3(17.95, y + 5.2, CARA + 0.06), 0.09, 0.09, 0xd9d7cd)      # the drainpipe
	# the weeds of the foot of the gate, and of the earth across the road
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1919
	var u := (TB - TA).normalized()
	var out := Vector2(-u.y, u.x)
	if out.dot(rc(20.0) - TA) < 0.0:
		out = -out
	for i in 16:
		_tuft(TA + u * rng.randf_range(11.6, 17.8) + out * rng.randf_range(0.2, 0.42), rng.randf_range(0.1, 0.26), rng)
	for i in 60:
		_tuft(rc(rng.randf_range(S_INI, S_ENF), -9.7 - rng.randf() * 1.4), rng.randf_range(0.18, 0.55), rng)

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return true

func makes() -> Array:
	return ["panda", "z15", "cuatrolatas", "julietta", "panda", "z15"]

func bays() -> int:
	return NARIZ.size() + TALLER.size() + ENFRENTE.size()

func wanted(hour: float) -> int:
	return 9 if hour >= 8.0 and hour < 21.0 else 2

func bay(i: int, kind: String) -> Array:
	var half: float = float(CarS.SPECS[kind]["len"]) / 2.0
	if i < NARIZ.size():
		var u := (TB - TA).normalized()
		var out := Vector2(-u.y, u.x)
		if out.dot(rc(20.0) - TA) < 0.0:
			out = -out
		return [TA + u * float(NARIZ[i][0]) + out * (float(NARIZ[i][1]) + half), atan2(-out.x, -out.y)]
	if i < NARIZ.size() + TALLER.size():
		var h: Array = TALLER[i - NARIZ.size()]
		return [pt(h[0], float(h[1]) + half), atan2(-FUERA.x, -FUERA.y)]
	var q: Array = ENFRENTE[i - NARIZ.size() - TALLER.size()]
	var away := (rc(0, -1) - rc(0, 0)).rotated(0.22)
	return [rc(q[0], q[1] + half * 0.35), atan2(away.x, away.y)]
