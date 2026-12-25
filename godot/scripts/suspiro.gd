extends "res://scripts/resto_n4.gd"
## The east side of the Calle del Suspiro, from the brick corner of the Calle de la Paz to the row of the Travesía
## (Street View, November 2024, and the aerial photo). Where the map has bare ground, from north to south:
##   - an open plot behind a wall of grey blocks, its brick pier and its pale green gate;
##   - a white house: the wall, the tall gatehouse with its grey gate, the yard, the long nave with its dark roof;
##   - a narrower plot behind a white wall with a dark green gate;
##   - the restaurant «Villa La Mancha» (the user's name for it, 24 Dec 2026): its garden behind a low wall with a
##     wavy coping, wrought iron gates and railings, and the front of the building, which is the map's own block.
## The garden can be walked into by the big gate; the rest is shut. All of it stands on the line of the two corner
## houses, so the street keeps its width.
## Frame: `s` metres along the fronts from the north, `d` metres in from them.

const NW := Vector2(394.55, 325.75)          # the two ends of the line: the corner of the Paz...
const SW := Vector2(361.5, 382.5)            # ...and the first house of the Travesía
const IN := 0.12                             # (the walls stand this much in, so that piers and copings keep off the kerb)
const REST := [Vector2(385.2, 368.7), Vector2(376.7, 384.8), Vector2(399.9, 396.6), Vector2(400.4, 377.3)]      # the restaurant's block: west front, then round
const REST_TOP := -5.5
const PORCHE := [Vector2(379.0, 374.0), Vector2(376.6, 378.5)]      # the front of the map's porch, and its top
const PORCHE_TOP := -6.4
const BLANCO := 0xf3f0e8
const HIERRO := 0x2b2d30
const REMATE := 0x3b3c40
const GATE_IN := [50.0, 54.0]                # the restaurant's big gate (open)

static func pt(s: float, d := 0.0) -> Vector2:
	var u := (SW - NW).normalized()
	return NW + u * s + Vector2(u.y, -u.x) * (d + IN)

func build(world) -> void:
	W = world
	parte = "suspiro"
	name = "Suspiro"
	what = "the east side of the Calle del Suspiro"
	set_meta("weeds_by_ring", true)              # (matojos.gd: the open plots keep their dry plants; PAVED_RINGS has the yard and the garden)
	W.add_child(self)
	_mats["bloque"] = _glow(_blocks(Color(0.98, 0.94, 0.88)), 0.06)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.24, 1.22, 1.17)), 0.07)
	_mats["piedra"] = Tex.mat("stone_wall@2.4", Color(0.96, 0.84, 0.68), false)
	_mats["ladrillo"] = Tex.mat("medieval_red_brick", Color(1.0, 0.7, 0.56))
	_mats["cemento"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.71, 0.66))
	_mats["oscuro"] = _sheets(Color(0.24, 0.25, 0.28))
	_mats["losa"] = W._tmat(0xc6beb0, "pavement", 2.0)
	_mats["patio"] = W._tmat(0xcfc6b4, "asphalt", 3.4)
	_mats["arriate"] = W._tmat(0x7a6148, "tierra", 1.9)
	_mats["palma"] = _glow(Tex.mat("granular_concrete", Color(0.3, 0.48, 0.18)), 0.05)
	MapData.keep_walk_clear(PackedVector2Array([pt(0.0, -0.05), pt(65.6, -0.05), pt(65.6, 2.5), pt(0.0, 2.5)]))      # (who strolls by goes along the wall, not through it)
	_lay(patio(), "patio", 0.03)
	_lay(jardin(), "losa", 0.05)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_solar()
	_casa_blanca()
	_segundo_solar()
	_villa_tapia()
	_villa_jardin()
	_villa_frente()
	home()
	_commit()
	var first: int = W.tree_info.size()
	W.add_trees(trees_put)
	for i in range(first, W.tree_info.size()):
		W.tree_info[i]["outdoor_verge"] = true

static func patio() -> Array:
	return [pt(19.45, 0.15), pt(30.15, 0.15), pt(30.15, 26.8), pt(19.45, 26.8)]

static func jardin() -> Array:
	return [pt(41.25, 0.25), pt(64.9, 0.25), Vector2(367.9, 385.5), Vector2(374.4, 388.7), REST[1], REST[0]]

## the frame of the fronts between two spots of the line: x along it, z out to the street; [length, lowest, highest ground]
func _tramo(s0: float, s1: float) -> Vector3:
	var a := pt(s0)
	var b := pt(s1)
	var y := _span(a, b)
	return Vector3(face(a, b), y.x, y.y)

## a plain wall there: from under the ground to `tall` over its highest ground, a plinth and a coping; solid
func _pano(s0: float, s1: float, tall: float, key, foot = null, foot_h := 0.45, cap := 0xd9d4c8, thick := 0.24) -> float:
	var r := _tramo(s0, s1)
	var top := r.z + tall
	box(0.0, r.y - 0.4, -thick, r.x, top - r.y + 0.4, thick, key)
	if cap >= 0:
		box(-0.02, top, -thick - 0.04, r.x + 0.04, 0.06, thick + 0.08, cap)
	if foot != null:
		box(0.0, r.y - 0.4, 0.0, r.x, r.z + foot_h - r.y + 0.4, 0.03, foot)
	solid(_xf * Vector3(r.x / 2.0, (r.y + top) / 2.0, -thick / 2.0), Vector3(r.x + 0.06, top - r.y + 1.0, thick + 0.02), _xf.basis.get_euler().y)
	runs.append([pt(s0), pt(s1)])
	return top

## a shut gate of sheet between two piers, solid
func _porton(s0: float, s1: float, tall: float, hex: int) -> void:
	var r := _tramo(s0, s1)
	box(0.0, r.y - 0.3, -0.14, r.x, r.z - r.y + 0.34, 0.12, 0xa49d90)
	_xf = _xf * Transform3D(Basis(), Vector3(0, 0, -0.1))
	_gate(0.03, r.z + 0.05, r.x - 0.06, tall - 0.05, hex)
	solid(_xf * Vector3(r.x / 2.0, r.z + tall / 2.0, 0.0), Vector3(r.x, tall + 0.8, 0.14), _xf.basis.get_euler().y)
	runs.append([pt(s0), pt(s1)])

## a wall into the block, in steps up the slope
func _escalera(a: Vector2, b: Vector2, tall: float, key, n: int) -> void:
	for i in n:
		_muro(a.lerp(b, float(i) / n), a.lerp(b, float(i + 1) / n), tall, key)

# ---------------- the open plot ----------------
func _solar() -> void:
	_tapia(pt(0.05, 0.1), pt(16.2, 0.1), 2.3, false, "bloque", 5.4)
	_pano(16.2, 16.75, 2.95, "ladrillo", null, 0.0, 0x9f7a62, 0.45)
	_porton(16.75, 19.3, 2.35, 0x8ea887)
	# «SE VENDE», painted by hand on the blocks
	var r := _tramo(9.0, 14.0)
	_sign("SE VENDE", Vector3(4.4, (r.y + r.z) / 2.0 + 1.35, 0.03), 64, 0x4a4a52, 0.0068)
	home()

# ---------------- the white house ----------------
func _casa_blanca() -> void:
	_pano(19.3, 24.5, 2.75, "blanco", 0xcfc0a2)
	# the gatehouse: taller, its gate set back under the lintel
	var r := _tramo(24.5, 30.3)
	var top := r.z + 4.2
	var x0 := 0.92
	var x1 := 4.95
	var deep := 0.62
	for q: Array in [[0.0, x0], [x1, r.x - x1]]:
		box(q[0], r.y - 0.4, -deep, q[1], top - r.y + 0.4, deep + 0.02, "blanco")
		box(q[0], r.y - 0.4, 0.02, q[1], r.z + 0.5 - r.y + 0.4, 0.03, 0xcfc0a2)
	box(x0, r.z + 2.85, -deep, x1 - x0, top - r.z - 2.85, deep + 0.02, "blanco")
	box(-0.03, top, -deep - 0.03, r.x + 0.06, 0.07, deep + 0.08, 0xd9d4c8)
	box(x0, r.y - 0.3, -deep, x1 - x0, r.z - r.y + 0.34, deep - 0.02, 0xb4aea2)
	var gy := r.z + 0.06
	box(x0, gy, -0.42, x1 - x0, 2.5, 0.06, 0x3c3d41)
	for k in 5:                                        # its long boards, and the wicket on the right
		box(x0, gy + 0.5 * k + 0.47, -0.36, x1 - x0, 0.02, 0.008, 0x2f3034)
	box(x1 - 0.98, gy, -0.36, 0.03, 2.5, 0.015, 0x26272a)
	box(x1 - 0.9, gy + 0.55, -0.36, 0.05, 1.2, 0.05, 0x222326)
	solid(_xf * Vector3(r.x / 2.0, (r.y + top) / 2.0, -0.3), Vector3(r.x, top - r.y + 1.0, 0.64), _xf.basis.get_euler().y)
	runs.append([pt(24.5), pt(30.3)])
	home()
	# its walls to the two plots and to the back
	_escalera(pt(19.3, 27.12), pt(19.3, 0.26), 2.0, "cemento", 3)
	_escalera(pt(30.3, 0.26), pt(30.3, 27.0), 2.3, "blanco", 3)
	_muro(pt(30.3, 27.0), pt(19.56, 27.0), 2.4, "blanco")
	# the nave across the yard, and the dark shed by its north wall
	var p := [pt(19.75, 21.5), pt(19.75, 13.3), pt(28.2, 13.3), pt(28.2, 21.5)]
	var hi := -INF
	for q: Vector2 in p:
		hi = maxf(hi, _h(q))
	_barn(p, hi + 2.9, 1.25, "blanco", "oscuro")
	var ln := face(p[1], p[2])
	var y := _span(p[1], p[2]).y
	for q: Array in [[1.0, 1.6, 1.0, 1.2], [5.6, 1.6, 1.0, 1.2]]:
		_win(q[0], y + q[2], q[1], q[3], 0.4)
	box(3.5, y, 0.0, 1.05, 2.15, 0.05, 0x5a4636)
	solid(_xf * Vector3(ln / 2.0, y + 1.4, -4.1), Vector3(ln, 4.6, 8.2), _xf.basis.get_euler().y)
	home()
	var sh := [pt(19.75, 5.6), pt(23.0, 5.6), pt(23.0, 10.8), pt(19.75, 10.8)]
	var sy := -INF
	for q: Vector2 in sh:
		sy = maxf(sy, _h(q))
	for q: Vector2 in [sh[1], sh[2]]:
		var o := q + (pt(21.0, 8.0) - q).normalized() * 0.15
		box(o.x - 0.07, _h(o) - 0.2, o.y - 0.07, 0.14, sy + 2.5 - _h(o) + 0.2, 0.14, BLANCO)
		solid(Vector3(o.x, sy + 1.2, o.y), Vector3(0.16, 2.8, 0.16))
	face(sh[0], sh[1])
	box(0.0, sy + 2.5, -5.2, 3.25, 0.1, 5.2, "oscuro")
	home()

# ---------------- the narrower plot ----------------
func _segundo_solar() -> void:
	_pano(30.3, 36.2, 2.7, "blanco", 0xcfc0a2)
	_pano(36.2, 37.7, 2.1, "blanco", 0xa9a59a, 0.25)
	_porton(37.7, 40.3, 1.95, 0x2f5b38)
	_pano(40.3, 41.0, 2.1, "blanco", 0xa9a59a, 0.25)
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 376
	for i in 34:
		_tuft(pt(rng.randf_range(30.9, 40.6), rng.randf_range(0.7, 12.0)), rng.randf_range(0.2, 0.55), rng)

# ---------------- the restaurant's garden ----------------
func _villa_tapia() -> void:
	# the tall pier with its black cap, and the board on its post
	var top := _pano(41.0, 41.42, 2.6, "blanco", null, 0.0, REMATE, 0.42)
	home()
	var o := pt(41.21, 0.21)
	var foot := Vector3(o.x, top, o.y)
	drum(foot, 0.045, 0.045, 1.95, 0x55585c, 8)
	var from := pt(41.21, 0.1)
	var to := pt(41.21, 2.05)
	for back in [false, true]:                          # (across the street's line: read from both ways)
		var ln := face(to if back else from, from if back else to, top + 0.62)
		if not back:
			box(0.0, 0.0, -0.05, ln, 1.3, 0.1, 0x4a4b4c)
		_sign("RESTAURANTE", Vector3(ln / 2.0, 1.04, 0.056), 64, 0xe2c987, 0.0034)
		_sign("VILLA", Vector3(ln / 2.0, 0.68, 0.056), 64, 0xe2c987, 0.0046)
		_sign("LA MANCHA", Vector3(ln / 2.0, 0.27, 0.056), 64, 0xe2c987, 0.0046)
	home()
	# the low wall with its wavy coping, on a foot of stone
	var r := _tramo(41.42, 43.3)
	var line := PackedVector2Array()
	for i in 11:
		var x := r.x * i / 10.0
		line.append(Vector2(x, r.z + 1.42 + 0.26 * cos(PI * i / 10.0) + 0.07 * sin(TAU * i / 10.0)))
	for i in range(1, 11):
		box(line[i - 1].x, r.y - 0.4, -0.26, line[i].x - line[i - 1].x, minf(line[i - 1].y, line[i].y) - r.y + 0.4, 0.24, "blanco")
		bar(Vector3(line[i - 1].x, line[i - 1].y, -0.14), Vector3(line[i].x, line[i].y, -0.14), 0.36, 0.1, REMATE)
	box(0.0, r.y - 0.4, -0.02, r.x, r.z - r.y + 0.88, 0.05, "piedra")
	box(0.72, r.z + 0.62, -0.02, 0.6, 0.62, 0.02, 0xe6e3da)          # (the meter's little door)
	solid(_xf * Vector3(r.x / 2.0, r.z + 0.6, -0.14), Vector3(r.x, 2.4, 0.26), _xf.basis.get_euler().y)
	runs.append([pt(41.42), pt(43.3)])
	_cancela(43.3, 47.0, false)
	_pilar(47.0, 47.42, 1.55)
	_reja_baja(47.42, 49.45)
	_pilar(49.45, GATE_IN[0], 1.75)
	_cancela(GATE_IN[0], GATE_IN[1], true)
	_pilar(GATE_IN[1], 54.55, 1.75)
	_reja_baja(54.55, 59.4)
	_pilar(59.4, 59.8, 1.55)
	_reja_baja(59.8, 64.75)
	_pilar(64.75, 65.64, 1.75)
	# the wall to the plot next door, and the one that shuts the side passage by the row of the Travesía
	_muro(pt(41.21, 0.44), REST[0], 2.2, "blanco")
	_muro(REST[1], Vector2(374.5, 389.0), 2.2, "blanco")
	home()

func _pilar(s0: float, s1: float, tall: float) -> void:
	_pano(s0, s1, tall, "blanco", "piedra", 0.5, REMATE, 0.42)

## the low wall and the railing on it
func _reja_baja(s0: float, s1: float) -> void:
	var low := _pano(s0, s1, 0.62, "blanco", "piedra", 0.42, 0xd8c8a6)
	var r := _tramo(s0, s1)
	var n := roundi(r.x / 0.13)
	for i in range(1, n):
		var x := r.x * i / n
		box(x - 0.008, low + 0.05, -0.128, 0.016, 0.78 + 0.05 * (i % 2), 0.016, HIERRO)
	for y: float in [0.12, 0.72]:
		box(0.0, low + y, -0.135, r.x, 0.03, 0.03, HIERRO)
	solid(_xf * Vector3(r.x / 2.0, low + 0.5, -0.12), Vector3(r.x + 0.06, 1.1, 0.1), _xf.basis.get_euler().y)

## a wrought iron gate of two leaves, its top dipping to the middle; open, the leaves stand folded into the garden
func _cancela(s0: float, s1: float, open: bool) -> void:
	var r := _tramo(s0, s1)
	var base := r.z + 0.09
	var here := _xf
	var half := r.x / 2.0
	for side in 2:
		var hinge := 0.03 if side == 0 else r.x - 0.03
		var way := 1.0 if side == 0 else -1.0
		# (a leaf's own frame: x from its hinge to where the two meet)
		var turn := (deg_to_rad(82.0) if side == 0 else PI - deg_to_rad(82.0)) if open else (0.0 if side == 0 else PI)
		_xf = here * Transform3D(Basis(Vector3.UP, turn), Vector3(hinge, base, -0.2))
		var w := half - 0.05
		var prev := Vector3(0, 1.62, 0)
		var n := roundi(w / 0.13)
		for i in range(1, n + 1):
			var x := w * i / n
			var y := 1.62 - 0.42 * sin(PI / 2.0 * i / n)
			box(x - 0.008, 0.04, -0.008, 0.016, y + (0.1 if i < n else 0.0), 0.016, HIERRO)
			bar(prev, Vector3(x, y, 0), 0.028, 0.028, HIERRO)
			prev = Vector3(x, y, 0)
		for y: float in [0.04, 0.72]:
			box(0.0, y, -0.015, w, 0.035, 0.03, HIERRO)
		box(-0.02, 0.0, -0.022, 0.044, 1.68, 0.044, HIERRO)
		ball(Vector3(0, 1.72, 0), 0.05, HIERRO, 1.0, 8, 5)
		solid(_xf * Vector3(w / 2.0, 0.85, 0.0), Vector3(w, 1.9, 0.08), _xf.basis.get_euler().y)
	_xf = here
	if not open:
		solid(_xf * Vector3(half, base + 0.85, -0.2), Vector3(r.x, 1.9, 0.08), _xf.basis.get_euler().y)
		runs.append([pt(s0), pt(s1)])

func _villa_jardin() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1974
	# the beds along the wall with their hedges, and the one at the foot of the front
	for q: Array in [[41.6, 43.2, 0.5, 1.7, 1.0], [47.6, 49.3, 0.5, 1.6, 0.95], [54.8, 64.4, 0.5, 1.7, 0.9]]:
		_arriate([pt(q[0], q[2]), pt(q[1], q[2]), pt(q[1], q[3]), pt(q[0], q[3])])
		var n := roundi((q[1] - q[0]) / 0.72)
		for i in n:
			var p := pt(lerpf(q[0], q[1], (i + 0.5) / n), (q[2] + q[3]) / 2.0 + rng.randf_range(-0.08, 0.08))
			ball(MapData.at(p, 0.05 + 0.5 * float(q[4])), rng.randf_range(0.5, 0.62) * float(q[4]) + 0.06, [0x4f7034, 0x6c8a3e, 0x456030][rng.randi() % 3], 1.0, 8, 6)
	_arriate([pt(43.0, 7.6), pt(48.6, 7.6), pt(48.6, 11.6), pt(43.0, 11.6)])
	_arriate([pt(55.6, 8.0), pt(60.4, 8.0), pt(60.4, 12.4), pt(55.6, 12.4)])
	_palmera(pt(47.4, 9.2))
	_palmera(pt(57.4, 10.2))
	trees_put.append([pt(44.2, 9.8).x, pt(44.2, 9.8).y, 2, 0.4, 0.6])
	trees_put.append([pt(59.4, 9.4).x, pt(59.4, 9.4).y, 2, 0.36, 1.9])
	for q: Array in [[45.4, 8.6], [46.0, 10.6], [43.8, 8.4], [56.3, 9.0], [58.6, 11.6], [59.8, 11.2]]:
		ball(MapData.at(pt(q[0], q[1]), 0.36), rng.randf_range(0.34, 0.5), [0x5c7a3c, 0x7d8f3e, 0x49652f][rng.randi() % 3], 0.9, 8, 5)
	for q: Array in [[47.9, 3.0], [56.4, 3.2]]:
		_farolito(pt(q[0], q[1]))

func _arriate(bed: Array) -> void:
	_lay(bed, "arriate", 0.09)
	home()
	for i in bed.size():
		bar(MapData.at(bed[i], 0.07), MapData.at(bed[(i + 1) % bed.size()], 0.07), 0.12, 0.14, 0xb9a98c)

func _palmera(p: Vector2) -> void:
	home()
	var o := MapData.at(p, -0.1)
	drum(o, 0.21, 0.16, 2.1, 0x7a6248, 8)
	var top := o + Vector3.UP * 2.1
	ball(top, 0.24, 0x6a5a3a, 1.0, 8, 5)
	for k in 12:
		var t := k * TAU / 12.0 + 0.2 * (k % 2)
		var out := Vector3(cos(t), 0, sin(t))
		var bend := top + out * 0.85 + Vector3.UP * (0.5 + 0.3 * (k % 2))
		bar(top, bend, 0.2, 0.04, "palma")
		bar(bend, top + out * 1.65 + Vector3.UP * (0.05 + 0.3 * (k % 2)), 0.26, 0.035, "palma")
	solid(o + Vector3.UP * 1.1, Vector3(0.4, 2.4, 0.4))
	feet.append(p)

## a black post with two lanterns hanging from its scrolls
func _farolito(p: Vector2) -> void:
	home()
	var o := MapData.at(p, 0.05)
	drum(o, 0.12, 0.06, 0.3, HIERRO, 8)
	drum(o, 0.04, 0.032, 2.35, HIERRO, 8)
	var u := (SW - NW).normalized()
	for s: float in [-1.0, 1.0]:
		var out := Vector3(u.x, 0, u.y) * s
		var prev := o + Vector3.UP * 2.0
		for k in range(1, 6):
			var t := PI * k / 5.0
			var q := o + Vector3.UP * (2.0 + 0.32 * sin(t)) + out * 0.24 * (1.0 - cos(t))
			bar(prev, q, 0.03, 0.03, HIERRO)
			prev = q
		var l := o + out * 0.48
		drum(l + Vector3.UP * 1.62, 0.07, 0.12, 0.27, "foco", 6)
		drum(l + Vector3.UP * 1.89, 0.15, 0.03, 0.12, HIERRO, 6)
	solid(o + Vector3.UP * 1.2, Vector3(0.12, 2.4, 0.12))
	W.lamp_spots.append(o + Vector3.UP * 1.75)
	feet.append(p)

# ---------------- the restaurant's front ----------------
## a wall of the map's block, dressed: white over a foot of stone, up to its parapet
func _vestir(a: Vector2, b: Vector2, top: float, x0: float, x1: float, foot := true) -> Vector2:
	var y := _span(a, b)
	face(a, b)
	box(x0, y.x - 0.3, 0.02, x1 - x0, top - y.x + 0.3, 0.08, "blanco")
	box(x0 - 0.02, top, -0.12, x1 - x0 + 0.04, 0.14, 0.27, REMATE)
	if foot:
		box(x0, y.x - 0.3, 0.1, x1 - x0, y.y - y.x + 0.78, 0.04, "piedra")
	return y

func _villa_frente() -> void:
	var top := REST_TOP + 0.34
	var a: Vector2 = REST[0]
	var b: Vector2 = REST[1]
	var ln := a.distance_to(b)
	var u := (b - a) / ln
	var p0 := (PORCHE[0] - a).dot(u) + 0.02
	var p1 := (PORCHE[1] - a).dot(u) - 0.02
	_vestir(REST[3], a, top, 0.0, REST[3].distance_to(a), false)
	_vestir(b, REST[2], top, 0.0, b.distance_to(REST[2]), false)
	var y := _vestir(a, b, top, -0.1, p0)
	# to the left, two white blind arches between pilasters; to the right, a barred window and the door of the kitchens
	for x: float in [2.0, 5.3]:
		arched(x, y.y + 0.75, y.y + 2.15, 0.62, 0.115, 0xe4e0d6)
		ring(x, y.y + 2.15, 0.62, 0.74, 0.135, 0.03, 0xcbbf9f)
	for x: float in [0.35, 3.62, p0 - 0.4]:
		box(x - 0.16, y.y + 0.4, 0.1, 0.32, top - y.y - 0.55, 0.05, 0xe9e4d8)
	_vestir(a, b, top, p1, ln + 0.1)
	_win(p1 + 1.4, y.y + 1.0, 1.5, 1.25, 0.3, 0.11, true)
	box(ln - 1.75, y.y + 0.02, 0.1, 1.0, 2.1, 0.05, 0x5b4634)
	home()
	# the porch: two piers of stone and its slab before the map's own, the shutter down, the name along its parapet
	var w := PORCHE[0].distance_to(PORCHE[1])
	var pt_top := PORCHE_TOP
	for q: Array in [[a + u * (p0 - 0.02), PORCHE[0]], [PORCHE[1], a + u * (p1 + 0.02)]]:
		_vestir(q[0], q[1], pt_top + 0.45, 0.0, (q[0] as Vector2).distance_to(q[1]))
	var yy := _vestir(PORCHE[0], PORCHE[1], pt_top - 0.02, 0.0, w)
	var gy := yy.y + 0.06
	box(0.75, gy, 0.142, w - 1.5, 2.5, 0.03, 0x55504a)                       # (the shutter's frame)
	box(0.85, gy, 0.172, w - 2.6, 2.4, 0.03, 0xe8e6e0)
	for k in 23:
		box(0.85, gy + 0.1 * k + 0.09, 0.2, w - 2.6, 0.012, 0.008, 0xc9c6bd)
	box(w - 1.65, gy, 0.172, 0.85, 2.3, 0.035, 0x4b3a2c)                      # (and the door beside it)
	box(w - 1.53, gy + 1.05, 0.206, 0.6, 0.95, 0.01, "vidrio")
	for x: float in [0.12, w - 0.6]:
		box(x, yy.x - 0.3, 1.5, 0.48, pt_top - yy.x + 0.3, 0.48, "piedra")
		solid(_xf * Vector3(x + 0.24, yy.x + 1.6, 1.74), Vector3(0.48, 4.0, 0.48), _xf.basis.get_euler().y)
	box(-0.05, pt_top - 0.28, 0.1, w + 0.1, 0.3, 1.95, "blanco")
	box(-0.1, pt_top + 0.02, 1.9, w + 0.2, 0.8, 0.2, "blanco")
	box(-0.14, pt_top + 0.82, 1.86, w + 0.28, 0.1, 0.28, REMATE)
	for x: float in [-0.1, w - 0.1]:
		box(x, pt_top + 0.02, 0.1, 0.2, 0.62, 1.8, "blanco")
	box(0.35, pt_top + 0.14, 2.1, w - 0.7, 0.56, 0.03, 0x2d2b2a)
	_sign("VILLA LA MANCHA", Vector3(w / 2.0, pt_top + 0.42, 2.136), 64, 0xdcb96a, 0.0062)
	W.lamp_spots.append(_xf * Vector3(w / 2.0, pt_top - 0.45, 1.0))
	cbox(Vector3(w / 2.0, pt_top - 0.34, 1.0), Vector3(0.3, 0.1, 0.3), "foco")
	home()
