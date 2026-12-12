extends "res://scripts/atajo_patio.gd"
## The third shortcut (the user, 12 Dec 2026, picked from the street ends that run straight into a block, drawing it
## curved: «Haría B y C pero menos rectos. Más curvos para que fluyan mejor con el tráfico, no quiero giros bruscos de
## 90° en los atajos»): from the Calle de la Pinta straight on across the Calle de San Rafael into a garage, through
## the yards behind on one open curve of 26 m, out through a gate in the yard wall onto the Calle de los Remedios, 50°
## off the street, heading down it to the west.
##
## In: the brick garage of Street View, its green sheet door now the shortcuts' rusted gate, between the low front of
## rafael_70a and what the cut left of rafael_70b (tools/atajos/pinta.json "cut", which the bake takes off every piece).
## Out: in the slot the cut opened in the pale block wall rem_t45 (Texturas's), two brick piers and a brick lintel, as
## the old green gate of the picture's.

const RAF_A := Vector2(693.48, -22.68)         # the garage's front, west corner (rafael_70a's front ends here)
const RAF_DIR := Vector2(0.97562, 0.21936)     # the Calle de San Rafael's south front, west to east
const GARAGE_W := 6.929                      # to rafael_70b's new west corner, (700.24, -21.16) (Texturas's rebake)
const GARAGE_D := 6.0
const GARAGE_H := 3.6
const REM_A := Vector2(683.65, 10.38)        # rem_t45's street face as it was, west end and east end
const REM_B := Vector2(702.6, 17.23)
const REM_T := 0.5                           # its thickness (the gate on its middle line)
const REM_H := 3.0
const SLOT := Vector2(0.0, 6.99)             # the cut's slot in it, along REM_A->REM_B: to (690.22, 12.76), where rem_t45 now begins
const HALF_HOUSE := 2.65                     # the garage's gate 5.3 m (as the San Francisco's)

var out_t := Vector2.ZERO                    # the way out's gate along rem_t45: from, to

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_pinta.gd").new()
	e.build(world)
	return e

func _lane_def() -> Array:
	return [Vector2(697.9, -26.5), 1.697910, [[23.0, 0.0], [40.840704, 0.03846154]]]

func _half_at(run: float, _total: float) -> float:
	return HALF + (HALF_HOUSE - HALF) * (1.0 - smoothstep(house_run, house_run + 5.0, run))

func _left_kinds() -> Array:
	return [[7.0, "rosa", 2.1, "contraventanas"], [9.0, "cal", 2.25, "macetas"], [8.0, "bloque", 2.2, "persiana"], [99.0, "bloque_claro", 2.4, ""]]

func _right_kinds() -> Array:
	return [[8.0, "cal", 2.2, "puerta_verde"], [9.0, "ocre", 2.1, "persiana"], [8.0, "viejo", 2.3, "ventana_reja"], [99.0, "bloque_claro", 2.4, ""]]

func _floors() -> Array:
	return ["suelo_c", "suelo_b", "suelo_a", "suelo_d", "suelo_c"]

func build(world) -> void:
	W = world
	name = "AtajoPinta"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	fin_a = RAF_A
	fin_b = RAF_A + RAF_DIR * GARAGE_W
	fout_a = REM_A
	fout_b = REM_B
	house_run = GARAGE_D
	pass_h = 3.0
	_lane()
	_garage()
	_patios()
	_way_out()
	_commit()
	shortcut = Atajo.make(W, "pinta")
	var into := Vector2(-RAF_DIR.y, RAF_DIR.x)                    # (south, into the block)
	var l: Array = sides[0]
	var r: Array = sides[1]
	gate_in = shortcut.gate((l[0] as Vector2) + into * 0.3, (r[0] as Vector2) + into * 0.3, into)
	var d := (REM_B - REM_A).normalized()
	var inw := Vector2(d.y, -d.x)                                  # (north, into the yards)
	var mid_t := REM_T / 2.0
	gate_out = shortcut.gate(REM_A + d * out_t.x + inw * mid_t, REM_A + d * out_t.y + inw * mid_t, -inw)
	_garden()
	keep_mouths_free()

# ================= the garage =================
## Brick, one floor, a row of tiles over the street; the gate's opening as wide as the lane's passage; inside, whitewash
## and a ceiling of boards; its back open to the yard the same way.
func _garage() -> void:
	var into := Vector2(-RAF_DIR.y, RAF_DIR.x)
	var ga := RAF_A
	var gb := RAF_A + RAF_DIR * GARAGE_W
	var lane_dir := (path[4] - path[0]).normalized()
	var gc := gb + lane_dir * (GARAGE_D / lane_dir.dot(into))      # (its east side runs along the cut, as the lane)
	var gd := ga + into * GARAGE_D
	var g := minf(MapData.height(ga), MapData.height(gb))
	house_g = g
	var sp := span_on(ga, gb, false)
	var o0 := GARAGE_W - sp.y                    # (the front is walked east to west, so its +z is the street)
	var o1 := GARAGE_W - sp.x
	# --- the front
	var L := face(gb, ga, g)
	masonry(0.0, L, -0.4, GARAGE_H, [Rect2(o0 - 0.01, -0.5, o1 - o0 + 0.02, pass_h + 0.506)], [], "ladrillo", "ladrillo")     # (its head 6 mm over the boards)
	box(o0 - 0.05, pass_h - 0.224, -0.05, o1 - o0 + 0.1, 0.22, 0.084, 0x4a4440)     # (6 mm behind the cornice's front)
	cornice(-0.02, L + 0.02, GARAGE_H - 0.45, false, "ladrillo", 0.8)
	roof([Vector3(-0.02, GARAGE_H - 0.4, 0.0), Vector3(L + 0.02, GARAGE_H - 0.4, 0.0), Vector3(L + 0.02, GARAGE_H - 0.62, 0.5), Vector3(-0.02, GARAGE_H - 0.62, 0.5)])
	home()
	# --- the back, to the yard: whitewash with the same opening
	var Lb := face(gd, gc, g)
	var bd := (gc - gd).normalized()
	var lb: Vector2 = _cross(sides[0], gd, gc)
	var rb: Vector2 = _cross(sides[1], gd, gc)
	var b0 := minf((lb - gd).dot(bd), (rb - gd).dot(bd))
	var b1 := maxf((lb - gd).dot(bd), (rb - gd).dot(bd))
	masonry(0.0, Lb, -0.4, GARAGE_H - 0.4, [Rect2(b0 - 0.01, -0.5, b1 - b0 + 0.02, pass_h + 0.506)], [], "cal", "cal")
	box(b0 - 0.05, pass_h - 0.204, -0.05, b1 - b0 + 0.1, 0.2, 0.08, 0x4a4440)
	home()
	# --- its sides against the neighbours, 2.5 cm in
	for pair: Array in [[gc, gb], [ga, gd]]:          # (each walked so its +z faces the neighbour, as the San Francisco's)
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		var ls := face(a, b, g)
		quad(Vector3(0, -0.4, -0.025), Vector3(ls, -0.4, -0.025), Vector3(ls, GARAGE_H - 0.4, -0.025), Vector3(0, GARAGE_H - 0.4, -0.025), "bloque", Vector3(0, 0, 1))
		home()
	# --- the roof, flat under the eaves' row, and the ceiling of boards over the passage
	var rf := g + GARAGE_H - 0.4
	quad(Vector3(ga.x, rf, ga.y), Vector3(gd.x, rf, gd.y), Vector3(gc.x, rf, gc.y), Vector3(gb.x, rf, gb.y), "suelo_c", Vector3.UP)
	var la: Array = sides[0]
	var ra: Array = sides[1]
	var n_in := 0
	while n_in < mini(la.size(), ra.size()) and runs[mini(n_in, runs.size() - 1)] <= house_run + 0.01:
		n_in += 1
	n_in = maxi(2, n_in)
	for k in range(n_in - 1):
		quad(Vector3(la[k].x, g + pass_h, la[k].y), Vector3(ra[k].x, g + pass_h, ra[k].y), Vector3(ra[k + 1].x, g + pass_h, ra[k + 1].y), Vector3(la[k + 1].x, g + pass_h, la[k + 1].y), "techo", Vector3.DOWN)
	for k in range(0, n_in, 2):
		bar(Vector3(la[k].x, g + pass_h - 0.1, la[k].y), Vector3(ra[k].x, g + pass_h - 0.1, ra[k].y), 0.14, 0.18, 0x3a2a1e)
	# the solids: the roof's mass over the passage, its front's two pillars
	var mid := (ga + gb + gc + gd) / 4.0
	solid(Vector3(mid.x, g + (pass_h + GARAGE_H) / 2.0, mid.y), Vector3(GARAGE_W, GARAGE_H - pass_h, GARAGE_D), atan2(-RAF_DIR.y, RAF_DIR.x))
	for seg: Array in [[0.0, sp.x], [sp.y, GARAGE_W]]:
		var w: float = float(seg[1]) - float(seg[0])
		if w < 0.05:
			continue
		var q := ga + RAF_DIR * (float(seg[0]) + w / 2.0) + into * 0.2
		solid(Vector3(q.x, g + pass_h / 2.0, q.y), Vector3(w, pass_h + 0.8, 0.4), atan2(-RAF_DIR.y, RAF_DIR.x))
	yard.append(ga)
	yard.append(gb)

func _cross(pts: Array, a: Vector2, b: Vector2) -> Vector2:
	for i in range(1, pts.size()):
		var hit = Geometry2D.segment_intersects_segment(pts[i - 1], pts[i], a - (b - a) * 0.5, b + (b - a) * 0.5)
		if hit != null:
			return hit
	return pts[0]

# ================= the way out, in rem_t45 =================
## Two brick piers either side of the gate with a brick lintel over it, and the pale block from them to where the cut
## left rem_t45's ends.
func _way_out() -> void:
	var sp := span_on(REM_A, REM_B, true)
	out_t = Vector2(sp.x - 0.05, sp.y + 0.05)
	var L := face(REM_A, REM_B)
	var d := (REM_B - REM_A).normalized()
	var g0 := MapData.height(REM_A + d * SLOT.x)
	var gp := MapData.height(REM_A + d * out_t.x)
	var gq := MapData.height(REM_A + d * out_t.y)
	var g1 := MapData.height(REM_A + d * SLOT.y)
	var z0 := -0.005                         # (its street face; +z is the street here)
	var z1 := -REM_T + 0.005
	if out_t.x - 0.45 - SLOT.x > 0.05:
		wall_run(SLOT.x, out_t.x - 0.45, g0, gp, REM_H, z0, z1, "bloque_claro", "bloque", "remate")
	if SLOT.y - (out_t.y + 0.45) > 0.05:
		wall_run(out_t.y + 0.45, SLOT.y, gq, g1, REM_H, z0, z1, "bloque_claro", "bloque", "remate")
	var gl := minf(gp, gq)
	box(out_t.x - 0.45, gl - 0.3, z1 - 0.07, 0.45, REM_H + 0.45, REM_T + 0.14, "ladrillo")
	box(out_t.y, gl - 0.3, z1 - 0.07, 0.45, REM_H + 0.45, REM_T + 0.14, "ladrillo")
	box(out_t.x - 0.004, gl + Atajo.GATE_H + 0.45, z1 - 0.05, out_t.y - out_t.x + 0.008, 0.36, REM_T + 0.1, "ladrillo")
	box(out_t.x - 0.5, gl + REM_H + 0.15, z1 - 0.1, out_t.y - out_t.x + 1.0, 0.06, REM_T + 0.2, "remate")
	home()
	var turn := atan2(-d.y, d.x)
	var inw := Vector2(d.y, -d.x)
	for c: Array in [[SLOT.x, out_t.x], [out_t.y, SLOT.y]]:
		var w: float = float(c[1]) - float(c[0])
		if w < 0.05:
			continue
		var q := REM_A + d * ((float(c[0]) + float(c[1])) / 2.0) + inw * (REM_T / 2.0)
		solid(Vector3(q.x, MapData.height(q) + 1.4, q.y), Vector3(w, 3.6, REM_T + 0.14), turn)
	var top := REM_A + d * ((out_t.x + out_t.y) / 2.0) + inw * (REM_T / 2.0)
	solid(Vector3(top.x, gl + Atajo.GATE_H + 0.45 + 0.6, top.y), Vector3(out_t.y - out_t.x, 1.2, REM_T + 0.14), turn)
	yard.append(REM_A + d * out_t.x + inw * 0.2)
	yard.append(REM_A + d * out_t.y + inw * 0.2)

# ================= the things =================
## Washing across the lane, a table with its chairs, the paddling pool, buckets and pots by the walls; nothing in the
## garage.
func _garden() -> void:
	var s = shortcut
	var h0 := house_run
	var total: float = runs[runs.size() - 1]
	for at: float in [h0 + 4.5, h0 + 13.0, h0 + 24.0]:
		if at > total - 3.0:
			continue
		var q: Array = _at(at)
		var c: Vector2 = q[0]
		var sd: Vector2 = q[1]
		s.tendedero(c + sd * (HALF - 0.05), c - sd * (HALF - 0.05), 2.0)
	var t: Array = _at(h0 + 18.5)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc, atan2(mt.x, mt.y))
	s.silla(mc + ms * 0.95, atan2(-ms.x, -ms.y))
	s.silla(mc - ms * 0.95, atan2(ms.x, ms.y))
	s.silla(mc + mt * 0.95, atan2(-mt.x, -mt.y), true)
	var bq: Array = _at(h0 + 1.8)
	s.cubo((bq[0] as Vector2) + (bq[1] as Vector2) * 0.4, true)
	var pq: Array = _at(h0 + 9.0)
	s.piscina((pq[0] as Vector2) - (pq[1] as Vector2) * 1.2)
	for k in range(7):
		var w: Array = _at(h0 + 3.2 + k * 4.3)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 0:
			s.cubo(by, k == 3)
		else:
			s.maceta(by)
