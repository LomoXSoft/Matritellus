extends "res://scripts/atajo_patio.gd"
## The fourth shortcut (the user, 12 Dec 2026, drawing it as an S over the plot: «Haría B y C pero menos rectos. Más
## curvos para que fluyan mejor con el tráfico, no quiero giros bruscos de 90° en los atajos»): across the building
## site between the Calle de San Cristóbal and the Calle de la Plata. You swing off San Cristóbal heading east, go in
## 44° off the street, cross the plot on its diagonal and come out 50° off the Plata, heading on east along it.
##
## As Street View has it: the plot cleared for building, shut along both streets by the green-screened panels of a
## builder's fence. Here the fence runs in from each street, 1 m from San Cristóbal and 1.5 m from the Plata (the
## corners of sce_27 and pla_18 stand on the lane's edge at the fronts), the shortcuts' rusted gate in each, and the lane between two more runs of it; on
## either side of it, the site's sand, block and a cement mixer. On the Plata the gate stands behind the slot the cut
## opened in the plot's wall pla_sol (tools/atajos/plata.json, taken off every piece by the bake).

const S_A := Vector2(623.89, 83.54)          # San Cristóbal's front: sce_27's corner to sce_31's
const S_B := Vector2(641.97, 86.61)
const N_A := Vector2(646.51, 61.83)          # the Plata's: pla_sol's street face, east end to west end
const N_B := Vector2(628.76, 58.03)
const INSET_S := 1.0                         # the fence and its gates, this far in from San Cristóbal (sce_27's corner 0.86 m off the gate)
const INSET_N := 1.5                         # and from the Plata (pla_18's corner 0.5 m off it; behind pla_sol's back)
const PLA18_SIDE := [Vector2(646.32, 61.74), Vector2(644.28, 73.4)]     # pla_18's side to the plot
const FENCE_H := 2.0

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_plata.gd").new()
	e.build(world)
	return e

func _lane_def() -> Array:
	return [Vector2(614.328, 87.1227), 0.149854, [[21.813695, -0.05555556], [10.211406, 0.0], [10.365285, 0.03872527]]]

func _left_kinds() -> Array:
	return [[99.0, "valla", FENCE_H, ""]]

func _right_kinds() -> Array:
	return [[99.0, "valla", FENCE_H, ""]]

func _floors() -> Array:
	return [""]

## a front line moved `by` into the plot
func _in(a: Vector2, b: Vector2, by: float) -> Array:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	if (Vector2(635.0, 72.0) - a).dot(n) < 0.0:
		n = -n
	return [a + n * by, b + n * by]

func build(world) -> void:
	W = world
	name = "AtajoPlata"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	var s_in: Array = _in(S_A, S_B, INSET_S)
	var n_in: Array = _in(N_A, N_B, INSET_N)
	fin_a = s_in[0]
	fin_b = s_in[1]
	fout_a = n_in[0]
	fout_b = n_in[1]
	_lane()
	_patios()
	_fronts()
	_site()
	_commit()
	shortcut = Atajo.make(W, "plata")
	var l: Array = sides[0]
	var r: Array = sides[1]
	var into_s := (Vector2(635.0, 72.0) - (fin_a + fin_b) / 2.0)
	var dn := (fin_b - fin_a).normalized()
	into_s = Vector2(-dn.y, dn.x) * signf(into_s.dot(Vector2(-dn.y, dn.x)))
	gate_in = shortcut.gate(l[0], r[0], into_s)
	var dm := (fout_b - fout_a).normalized()
	var out_n := Vector2(-dm.y, dm.x)
	if (Vector2(635.0, 72.0) - fout_a).dot(out_n) > 0.0:
		out_n = -out_n
	gate_out = shortcut.gate(l[l.size() - 1], r[r.size() - 1], out_n)
	_garden()
	keep_mouths_free()

# ================= the fences along the streets =================
## San Cristóbal's: from sce_27's side to sce_31's, but for the gate. The Plata's: a wing either side of the gate,
## out behind pla_sol, so nothing gets round the gate through the wall's slot.
func _fronts() -> void:
	var sp := span_on(fin_a, fin_b, false)
	var L := fin_a.distance_to(fin_b)
	_fence_line(fin_a, fin_b, 0.0, sp.x - 0.02)
	_fence_line(fin_a, fin_b, sp.y + 0.02, L)
	var sq := span_on(fout_a, fout_b, true)
	var dn := (fout_b - fout_a).normalized()
	var east_end := sq.x - 2.2
	var hit = Geometry2D.segment_intersects_segment(fout_a - dn * 5.0, fout_b, PLA18_SIDE[0], PLA18_SIDE[1])
	if hit != null:
		east_end = maxf(east_end, ((hit as Vector2) - fout_a).dot(dn) + 0.04)       # (up to pla_18's side, the 2 m of pla_sol the bake dropped)
	_fence_line(fout_a, fout_b, east_end, sq.x - 0.02)
	_fence_line(fout_a, fout_b, sq.y + 0.02, sq.y + 2.2)
	# and from pla_sol's end, behind its wall, out to that wing: the strip between them is shut
	var sol_end := Vector2(640.2, 60.83)
	var on_line := fout_a + dn * (sol_end - fout_a).dot(dn)
	if sol_end.distance_to(on_line) > 0.3:
		_fence_line(sol_end, on_line, 0.0, sol_end.distance_to(on_line) - 0.1)
	# the site's board on the street fence, west of the gate: yellow, its signs drawn in squares (no maker's name)
	var d := (fin_b - fin_a).normalized()
	var street := -Vector2(-d.y, d.x) * signf((Vector2(635.0, 72.0) - fin_a).dot(Vector2(-d.y, d.x)))
	var at := fin_a + d * maxf(0.4, sp.x - 1.6)
	var sb := at + d * 0.9
	if street.dot(Vector2(-d.y, d.x)) > 0.0:
		face(at, sb)
	else:
		face(sb, at)
	var g := MapData.height(at)
	box(0.0, g + 0.9, 0.05, 0.9, 0.62, 0.02, 0xe8c21c)
	for k in range(4):
		box(0.08 + k * 0.2, g + 1.2, 0.07, 0.14, 0.14, 0.008, [0x2a5aa8, 0xc8281e, 0x2a5aa8, 0x1f7a3a][k])
	box(0.08, g + 0.98, 0.07, 0.74, 0.1, 0.008, 0xc8281e)
	home()

## a fence along a front line (a to b), from x0 to x1 along it, in panels of 3.5 m
func _fence_line(a: Vector2, b: Vector2, x0: float, x1: float) -> void:
	if x1 - x0 < 0.1:
		return
	var d := (b - a).normalized()
	var n := int(ceil((x1 - x0) / 3.5))
	for k in range(n):
		var p := a + d * lerpf(x0, x1, float(k) / n)
		var q := a + d * lerpf(x0, x1, float(k + 1) / n)
		var seg := p.distance_to(q)
		face(p, q)
		_fence(seg, MapData.height(p), MapData.height(q), FENCE_H, -0.065, 0.0)
		home()
		var m := (p + q) / 2.0
		solid(Vector3(m.x, MapData.height(m) + 1.2, m.y), Vector3(seg, 2.8, 0.2), atan2(-d.y, d.x))
		walls += 1
	yard.append(a + d * x0)
	yard.append(a + d * x1)

# ================= the site =================
## Off the lane, behind its fences: a heap of sand, a pallet of block and one of brick, the cement mixer.
func _site() -> void:
	var stuff := [
		["arena", Vector2(630.5, 66.5)],
		["hormigonera", Vector2(630.2, 73.2)],
		["bloques", Vector2(630.6, 61.4)],
		["ladrillos", Vector2(639.2, 77.2)],
		["bloques", Vector2(641.0, 74.6)],
	]
	for it: Array in stuff:
		var p: Vector2 = it[1]
		if _lane_gap(p) < 1.4:
			continue
		var g := MapData.height(p)
		match String(it[0]):
			"arena":
				ball(Vector3(p.x, g - 0.2, p.y), 1.5, 0xc9a66b, 0.55)
			"hormigonera":
				drum(Vector3(p.x, g + 0.55, p.y), 0.42, 0.3, 0.7, 0xe07a1c)
				box(p.x - 0.5, g, p.y - 0.35, 1.0, 0.55, 0.06, 0x4a4a4a)
				box(p.x - 0.5, g, p.y + 0.29, 1.0, 0.55, 0.06, 0x4a4a4a)
			"bloques", "ladrillos":
				box(p.x - 0.6, g, p.y - 0.5, 1.2, 0.14, 1.0, 0x8a6a44)
				box(p.x - 0.55, g + 0.14, p.y - 0.45, 1.1, 0.8, 0.9, "bloque" if String(it[0]) == "bloques" else "ladrillo")
		yard.append(p)

## how far a point stands from the lane's side (negative: in it)
func _lane_gap(p: Vector2) -> float:
	var best := 1.0e9
	for i in range(1, path.size()):
		var c := Geometry2D.get_closest_point_to_segment(p, path[i - 1], path[i])
		best = minf(best, c.distance_to(p))
	return best - HALF

# ================= the things =================
## Builders' buckets by the fences, for the shortcut's flying mess.
func _garden() -> void:
	var s = shortcut
	var total: float = runs[runs.size() - 1]
	for k in range(5):
		var at := 3.0 + k * (total - 6.0) / 4.0
		var w: Array = _at(at)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		s.cubo(by, k == 2)
