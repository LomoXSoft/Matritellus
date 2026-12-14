extends "res://scripts/atajo_patio.gd"
## The sixth shortcut (the user, 13 Dec 2026, drawing it over the map as one gentle curve: «lo dejamos encarado para
## que el coche fluya casi directamente por camino hondo al salir»): straight on from the end of the Calle del Sol,
## across the Calle de Juan XXIII, through a gate between two houses, along the yards behind them and out onto the
## Camino Hondo on one open curve of 30 m that ends in the middle of that street, heading up it.
##
## In: where the cut (tools/atajos/sol.json, taken off every piece by the bake) parted the pink house jx_51 from the
## white one jx_53, a whitewashed wall on their front line: two piers on a grey foot, the shortcuts' rusted gate
## between them, a beam and a strip of wall over it.
## Out: the brick store of the Street View picture (cho_14's nave), which the user had kept (13 Dec 2026: «Convierte la
## nave de ladrillo en la salida, adapta la fachada y ponle el portón nuevo con el ángulo que has diseñado»). The cut
## takes Catastro's nave whole and this builds it again, 2.6 m wider to the south so that the lane runs inside it: in
## by an opening in its back wall, across it between whitewashed walls under a ceiling of boards, out by the gate,
## which stands square across the lane just inside the old front, 37° off the street (on the front line a lane that
## slanted would need a gate 8 m wide). So the front folds in: a stretch of brick on the street, the gate between two
## piers under a steel beam, and the brick again from the gate out to cho_16's corner; before the gate an apron of
## concrete, open to the street and the sky: the car is already turning up the Camino Hondo when it bursts the gate.

const JX_S := Vector2(499.25, -261.3)        # Juan XXIII's west front where jx_51 ended and jx_53 began
const JX_U := Vector2(0.1636, -0.9865)       # along that front, to the north
const GAP := Vector2(-0.95, 5.16)            # the cut's gap in it, along JX_U from JX_S: jx_51's new corner, jx_53's
const OUT_I := Vector2(457.0906, -266.4461)  # the way out's gate, square across the lane: its inner end (north-east)
const OUT_O := Vector2(455.5076, -261.7033)  # and its outer one, 0.4 m in from the old front
const NAVE_SE := Vector2(466.5, -259.5)     # the nave: its back wall's south end (Catastro's stood at z -262.33)
const NAVE_NE := Vector2(466.4, -272.45)    # and its north one
const NAVE_SW := Vector2(456.54, -259.5)    # its south corner on the Camino Hondo's front line
const NAVE_N2 := Vector2(465.62, -272.41)   # along cho_16's side
const C16 := Vector2(448.39, -271.32)       # its north corner on the street: cho_16's
const WALL_T := 0.4
const NAVE_T := 0.46                         # the nave's gate wall, thick
const GATE_OUT := 0.12                         # how far before the gate's line the nave's gate wall's outer face stands
const IN_H := 3.0
const PIER := 0.5
const END_HALF := 2.5                        # the lane at its two gates: 5 m

var in_foot := 0.0                           # where each gate stands: halfway between the ground at its two ends
var out_foot := 0.0
var nave_at: Array[float] = [0.0, 0.0]       # how far along each side of the lane the nave's back wall stands
var nave_cross: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]      # and where
var nave_kinds: Array = [[], []]             # the lane's walls in the nave, each side's: whitewashed, up past the ceiling
var ceil_y := 0.0                            # the nave's ceiling, its roof and the top of its walls (in the world)
var roof_y := 0.0
var top_y := 0.0

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_sol.gd").new()
	e.build(world)
	return e

func _lane_def() -> Array:
	return [Vector2(512.5974656742397, -263.701352400925), 3.1164209453635037, [[46.31396169169691, 0.0], [29.479213514560776, 0.03333333333333333], [8.0, 0.0]]]

func _half_at(run: float, total: float) -> float:
	return HALF + (END_HALF - HALF) * maxf(1.0 - smoothstep(0.0, 4.0, run), smoothstep(total - 4.0, total, run))

func _left_kinds() -> Array:                 # (the south side: jx_51's side, its yard and jx_49's, the open plot's walls, the nave)
	return [[9.5, "rosa", 2.9, ""], [7.5, "cal", 2.3, "puerta_verde"], [9.0, "tapial", 2.2, ""], [maxf(0.5, nave_at[0] - 26.0), "viejo", 2.4, "macetas"]] + (nave_kinds[0] as Array)

func _right_kinds() -> Array:                # (the north side: jx_53's side, its yard, cho_14's shed, the yards, the nave)
	return [[9.5, "cal", 2.9, ""], [3.5, "bloque", 2.2, ""], [7.0, "ladrillo", 2.9, "puerta_azul"], [9.0, "cal", 2.3, "persiana"], [maxf(0.5, nave_at[1] - 29.0), "tapial", 2.2, ""]] + (nave_kinds[1] as Array)

func _floors() -> Array:
	return ["suelo_c", "suelo_b", "suelo_c"]

func build(world) -> void:
	W = world
	name = "AtajoSol"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	fin_a = JX_S + JX_U * GAP.x
	fin_b = JX_S + JX_U * GAP.y
	fout_a = OUT_I
	fout_b = OUT_O
	_lane()
	_nave_prepare()
	_patios()
	_way_in()
	_nave()
	_commit()
	shortcut = Atajo.make(W, "sol")
	var l: Array = sides[0]
	var r: Array = sides[1]
	var west := Vector2(JX_U.y, -JX_U.x)                          # (into the block)
	gate_in = shortcut.gate((l[0] as Vector2) + west * (WALL_T / 2.0), (r[0] as Vector2) + west * (WALL_T / 2.0), west)
	_stand(gate_in, in_foot)
	var n_ := path.size()
	var out_n := (path[n_ - 1] - path[n_ - 3]).normalized()
	gate_out = shortcut.gate(l[l.size() - 1], r[r.size() - 1], out_n)
	_stand(gate_out, out_foot)
	_garden()
	keep_mouths_free()

## a gate set at `foot` (atajo.gd stands it on the lower of its two ends: here the ground falls 0.2 m across each)
func _stand(gt: Dictionary, foot: float) -> void:
	var root := gt["root"] as Node3D
	var lift := foot - root.position.y
	root.position.y += lift
	(gt["shape"] as CollisionShape3D).position.y += lift

# ================= the floor =================
## As atajo_patio's, but cut on Juan XXIII's front line: the lane meets it 11° off square, and its first pieces would
## lie out on the pavement on one side and leave bare ground on the other.
func _floor() -> void:
	home()
	var fl := _floors()
	var total: float = runs[runs.size() - 1]
	var per := total / float(maxi(1, fl.size()))
	var west := Vector2(JX_U.y, -JX_U.x)
	var block := PackedVector2Array([fin_a - JX_U * 40.0, fin_a + JX_U * 40.0, fin_a + JX_U * 40.0 + west * 150.0, fin_a - JX_U * 40.0 + west * 150.0])
	var mids: Array[Vector2] = [path[0] + (path[0] - path[1]).normalized() * 1.2]
	var hs: Array[float] = [halves[0]]
	var rs: Array[float] = [-1.2]
	for i in range(path.size()):
		mids.append(path[i])
		hs.append(halves[i])
		rs.append(runs[i])
	var ends: Array = []
	for i in range(mids.size()):
		var tg := (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h: float = hs[i] + 0.2
		ends.append([mids[i] + lft * h, mids[i] - lft * h])
	for i in range(1, ends.size()):
		var r_mid: float = (rs[i] + rs[i - 1]) / 2.0
		var key: String = fl[clampi(int(r_mid / per), 0, fl.size() - 1)]
		var a: Vector2 = ends[i - 1][0]
		var b: Vector2 = ends[i][0]
		var c: Vector2 = ends[i][1]
		var d: Vector2 = ends[i - 1][1]
		if rs[i - 1] < 1.6:
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array([a, b, c, d]), block):
				for k in range(1, piece.size() - 1):
					tri(_on_ground(piece[0], 0.035), _on_ground(piece[k], 0.035), _on_ground(piece[k + 1], 0.035), key, Vector3.UP)
			continue
		quad(_on_ground(a, 0.035), _on_ground(b, 0.035), _on_ground(c, 0.035), _on_ground(d, 0.035), key, Vector3.UP)

func _on_ground(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, MapData.height(p) + lift, p.y)

## a floor over the ground in pieces of `cell` metres, so that it follows it
func _apron(poly: PackedVector2Array, key: String, lift: float, cell := 1.5) -> void:
	var lo := poly[0]
	var hi := poly[0]
	for q: Vector2 in poly:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	var x := lo.x
	while x < hi.x:
		var z := lo.y
		while z < hi.y:
			var sq := PackedVector2Array([Vector2(x, z), Vector2(x + cell, z), Vector2(x + cell, z + cell), Vector2(x, z + cell)])
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(poly, sq):
				for k in range(1, piece.size() - 1):
					tri(_on_ground(piece[0], lift), _on_ground(piece[k], lift), _on_ground(piece[k + 1], lift), key, Vector3.UP)
			z += cell
		x += cell

# ================= the way in, on Juan XXIII =================
## A whitewashed wall across the gap between the two houses, on their front line: a pier either side on a grey foot,
## a beam over the gate and a strip of wall on it, a flat coping. The gate hangs in the middle of its thickness.
func _way_in() -> void:
	var sp := span_on(fin_a, fin_b, false)
	var L := face(fin_a, fin_b)                  # (walked south to north: +z is the street)
	var x0 := sp.x - 0.02
	var x1 := sp.y + 0.02
	var g0 := MapData.height(fin_a)
	var gp := MapData.height(fin_a + JX_U * x0)
	var gq := MapData.height(fin_a + JX_U * x1)
	var g1 := MapData.height(fin_b)
	in_foot = (gp + gq) / 2.0
	var head := maxf(gp, gq) + IN_H
	var zb := -WALL_T
	var deep := WALL_T + 0.05
	var lo0 := minf(g0, gp) - 0.3
	var lo1 := minf(gq, g1) - 0.3
	box(-0.04, lo0, zb, x0 + 0.04, head - lo0, deep, "cal")
	box(x1, lo1, zb, L - x1 + 0.04, head - lo1, deep, "cal")
	box(-0.04, lo0, 0.05, x0 + 0.04, maxf(g0, gp) + 0.8 - lo0, 0.014, "zocalo")
	box(x1, lo1, 0.05, L - x1 + 0.04, maxf(gq, g1) + 0.8 - lo1, 0.014, "zocalo")
	var beam_y := in_foot + Atajo.GATE_H + 0.16
	box(x0 - 0.12, beam_y, zb - 0.02, x1 - x0 + 0.24, 0.2, deep + 0.05, 0x4a4440)
	box(x0 + 0.003, beam_y + 0.2, zb + 0.004, x1 - x0 - 0.006, head - beam_y - 0.2, deep - 0.008, "cal")
	box(-0.08, head, zb - 0.05, L + 0.16, 0.07, deep + 0.1, "remate")
	quad(Vector3(x0, gp + 0.062, zb), Vector3(x1, gq + 0.062, zb), Vector3(x1, gq + 0.062, 0.05), Vector3(x0, gp + 0.062, 0.05), "remate", Vector3.UP)
	home()
	var turn := atan2(-JX_U.y, JX_U.x)
	var west := Vector2(JX_U.y, -JX_U.x)
	for c: Array in [[-0.04, x0], [x1, L + 0.04]]:
		var w: float = float(c[1]) - float(c[0])
		var q := fin_a + JX_U * ((float(c[0]) + float(c[1])) / 2.0) + west * (WALL_T / 2.0 - 0.025)
		solid(Vector3(q.x, MapData.height(q) + 1.4, q.y), Vector3(w, 3.6, deep), turn)
		yard.append(q)
	var over := fin_a + JX_U * ((x0 + x1) / 2.0) + west * (WALL_T / 2.0 - 0.025)
	solid(Vector3(over.x, (beam_y + head) / 2.0, over.y), Vector3(x1 - x0, head - beam_y, deep), turn)

# ================= the nave, the way out on the Camino Hondo =================
## Where each side of the lane goes through the nave's back wall (a point is put there, so a stretch of wall ends on
## it); how high the ceiling, the roof and the walls' top lie, from where the gate stands; and the lane's walls inside:
## whitewashed, every two metres as tall as it takes to pass the ceiling by a hand (the ground climbs under them).
func _nave_prepare() -> void:
	out_foot = (MapData.height(OUT_I) + MapData.height(OUT_O)) / 2.0
	ceil_y = out_foot + Atajo.GATE_H + 0.6
	roof_y = ceil_y + 0.45
	top_y = roof_y + 0.15
	for k in range(2):
		var pts: Array = sides[k]
		var acc := 0.0
		var at := -1
		for i in range(1, pts.size()):
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			var hit = Geometry2D.segment_intersects_segment(a, b, NAVE_SE, NAVE_NE)
			if hit != null:
				nave_cross[k] = hit
				nave_at[k] = acc + a.distance_to(hit)
				pts.insert(i, hit as Vector2)
				at = i
				break
			acc += a.distance_to(b)
		var kinds: Array = []
		if at < 0:
			push_error("atajo_sol: the lane does not cross the nave's back wall")
			nave_at[k] = 33.0
			nave_cross[k] = NAVE_SE.lerp(NAVE_NE, 0.2 + 0.4 * k)
		else:
			var run := 0.0
			var low := MapData.height(pts[at])
			for i in range(at + 1, pts.size()):
				run += (pts[i] as Vector2).distance_to(pts[i - 1])
				low = minf(low, MapData.height(pts[i]))
				if run >= 2.0:
					kinds.append([run, "cal", ceil_y + 0.1 - low, ""])
					run = 0.0
					low = MapData.height(pts[i])
		kinds.append([99.0, "cal", ceil_y + 0.1 - MapData.height(pts[pts.size() - 1]) + 0.15, ""])
		nave_kinds[k] = kinds

## the nave's corners on the outside of its walls, in turn (each wall's +z is outside): cho_16's corner, the inner
## pier's, the outer pier's on the old front line, the south corner on the street, the back's south and north ends
func _nave_ring() -> Array[Vector2]:
	var gdir := (OUT_O - OUT_I).normalized()
	var out := Vector2(-gdir.y, gdir.x)
	var fdir := (NAVE_SW - C16).normalized()
	var o1 := OUT_O + out * GATE_OUT
	var pe: Vector2 = o1 + gdir * PIER
	var hit = Geometry2D.line_intersects_line(o1, gdir, NAVE_SW, fdir)
	if hit != null:
		pe = hit
	var ring: Array[Vector2] = [C16, OUT_I - gdir * PIER + out * GATE_OUT, pe, NAVE_SW, NAVE_SE, NAVE_NE]
	return ring

## the ring's corners moved `by` to the inside (a mitre at each corner, square at the two ends)
func _nave_inset(ring: Array[Vector2], by: float) -> Array[Vector2]:
	var res: Array[Vector2] = []
	var n := ring.size()
	for i in range(n):
		var d0 := (ring[i] - ring[i - 1]).normalized() if i > 0 else (ring[1] - ring[0]).normalized()
		var d1 := (ring[i + 1] - ring[i]).normalized() if i < n - 1 else d0
		var n0 := Vector2(d0.y, -d0.x)                      # (inside: the other way from obra's +z)
		var n1 := Vector2(d1.y, -d1.x)
		var m := (n0 + n1).normalized()
		res.append(ring[i] + m * (by / maxf(0.3, m.dot(n0))))
	return res

## a brick wall of the nave from a to b (its +z is outside), from under the ground to the walls' top: `door` an
## opening to drive through, `wins` its barred windows (how far along each one's middle is), and its solid
func _nave_wall(a: Vector2, b: Vector2, door := Rect2(), wins: Array = []) -> void:
	var ln := face(a, b)
	var d := (b - a) / ln
	var base := minf(MapData.height(a), MapData.height(b)) - 0.6
	var holes: Array = []
	if door.size.x > 0.0:
		holes.append(door)
	var frames: Array = []
	for at: float in wins:
		var g := MapData.height(a + d * at)
		var r := Rect2(at - 0.55, g + 1.3, 1.1, 0.9)
		holes.append(r)
		frames.append(r)
	masonry(0.0, ln, base, top_y, holes, [], "ladrillo", "ladrillo")
	for r: Rect2 in frames:
		window(r, 0xe8e4da, 0x1f2a33, 1)
		box(r.position.x - 0.08, r.position.y - 0.07, 0.0, r.size.x + 0.16, 0.07, 0.05, "remate")
		grille(r, 0.12)
	home()
	var inn := Vector2(d.y, -d.x)
	var runs_: Array = [[0.0, ln, base, top_y]]
	if door.size.x > 0.0:
		runs_ = [[0.0, door.position.x, base, top_y], [door.end.x, ln, base, top_y], [door.position.x, door.end.x, door.end.y, top_y]]
	for c: Array in runs_:
		var w: float = float(c[1]) - float(c[0])
		if w < 0.05:
			continue
		var n := int(ceil(w / 3.0))
		for k in range(n):
			var q := a + d * (float(c[0]) + w * (k + 0.5) / n) + inn * 0.15
			var y0 := maxf(float(c[2]), MapData.height(q) - 0.6)
			solid(Vector3(q.x, (y0 + float(c[3])) / 2.0, q.y), Vector3(w / n + 0.02, float(c[3]) - y0, 0.3), atan2(-d.y, d.x))
			yard.append(q)
	walls += 1

## The nave: its walls round (the wall to cho_16's corner, the gate's wall square across the lane, the front, the south
## side with its windows, the back with the lane's opening), the band and the coping along their top, the apron of
## concrete before the gate, the ceiling of boards with its beams over the lane, the roof of tiles behind the walls.
func _nave() -> void:
	var ring := _nave_ring()
	var gdir := (OUT_O - OUT_I).normalized()
	var out := Vector2(-gdir.y, gdir.x)
	# --- the walls
	_nave_wall(ring[0], ring[1], Rect2(), [ring[0].distance_to(ring[1]) - 2.6])
	_nave_wall(ring[2], ring[3])
	_nave_wall(ring[3], ring[4], Rect2(), [2.2, 5.0, 7.8])
	var bd := (ring[5] - ring[4]).normalized()
	var xa := (nave_cross[0] - ring[4]).dot(bd)
	var xb := (nave_cross[1] - ring[4]).dot(bd)
	var bg := minf(MapData.height(ring[4]), MapData.height(ring[5])) - 0.6
	_nave_wall(ring[4], ring[5], Rect2(minf(xa, xb) - 0.03, bg - 1.0, absf(xb - xa) + 0.06, ceil_y - 0.14 - bg + 1.0))
	face(ring[4], ring[5])                      # (the lintel's face inside, up to the ceiling)
	quad(Vector3(maxf(xa, xb) + 0.03, ceil_y - 0.14, -DEEP), Vector3(minf(xa, xb) - 0.03, ceil_y - 0.14, -DEEP), Vector3(minf(xa, xb) - 0.03, ceil_y + 0.02, -DEEP), Vector3(maxf(xa, xb) + 0.03, ceil_y + 0.02, -DEEP), "ladrillo", Vector3(0, 0, -1))
	home()
	# (along cho_16 its own side stands; a plain face a finger in, should any of it not reach so high)
	for seg: Array in [[NAVE_NE, NAVE_N2], [NAVE_N2, C16]]:
		var na: Vector2 = seg[0]
		var nb: Vector2 = seg[1]
		var nl := face(na, nb)
		quad(Vector3(0.0, minf(MapData.height(na), MapData.height(nb)) - 0.6, -0.02), Vector3(nl, minf(MapData.height(na), MapData.height(nb)) - 0.6, -0.02), Vector3(nl, top_y, -0.02), Vector3(0.0, top_y, -0.02), "ladrillo", Vector3(0, 0, 1))
		home()
	# --- the gate's wall: a brick pier at each side, a steel beam over the gate, brick over it; the gate hangs a hand in
	var L := face(OUT_I, OUT_O)                 # (+z: out, to the apron and the street)
	var gi := MapData.height(OUT_I)
	var go := MapData.height(OUT_O)
	var zb := GATE_OUT - NAVE_T
	var p_out: float = (ring[2] - OUT_O).dot(gdir)
	box(-PIER, gi - 0.6, zb, PIER - 0.02, top_y - gi + 0.6, NAVE_T, "ladrillo")
	box(L + 0.02, go - 0.6, zb, p_out - 0.02, top_y - go + 0.6, NAVE_T, "ladrillo")
	var beam_y := out_foot + Atajo.GATE_H + 0.16
	box(-0.1, beam_y, zb - 0.015, L + 0.2, 0.16, NAVE_T + 0.03, 0x4a4440)
	box(-0.017, beam_y + 0.16, zb + 0.004, L + 0.034, top_y - beam_y - 0.16, NAVE_T - 0.008, "ladrillo")
	quad(Vector3(0.0, gi + 0.062, zb), Vector3(L, go + 0.062, zb), Vector3(L, go + 0.062, GATE_OUT), Vector3(0.0, gi + 0.062, GATE_OUT), "remate", Vector3.UP)
	home()
	var turn := atan2(-gdir.y, gdir.x)
	var mid_z := out * (GATE_OUT - NAVE_T / 2.0)
	for c: Array in [[-PIER, -0.02], [L + 0.02, L + p_out]]:
		var q := OUT_I + gdir * ((float(c[0]) + float(c[1])) / 2.0) + mid_z
		solid(Vector3(q.x, MapData.height(q) + 1.8, q.y), Vector3(float(c[1]) - float(c[0]), 4.4, NAVE_T), turn)
		yard.append(q)
	var over := (OUT_I + OUT_O) / 2.0 + mid_z
	solid(Vector3(over.x, (beam_y + top_y) / 2.0, over.y), Vector3(L, top_y - beam_y, NAVE_T), turn)
	# --- the band under the walls' top, the coping on it and the walls' inner face over the roof, mitred at each corner
	var band := _nave_inset(ring, -0.045)
	var cop_o := _nave_inset(ring, -0.06)
	var cop_i := _nave_inset(ring, 0.32)
	for i in range(ring.size() - 1):
		var y0 := top_y - 0.52
		var y1 := top_y - 0.38
		for lay: Array in [[band[i], band[i + 1], y0, y1, "remate"], [cop_o[i], cop_o[i + 1], top_y, top_y + 0.07, "remate"]]:
			var u: Vector2 = lay[0]
			var v: Vector2 = lay[1]
			var dn := (v - u).normalized()
			var nn := Vector3(-dn.y, 0.0, dn.x)
			quad(Vector3(u.x, lay[2], u.y), Vector3(v.x, lay[2], v.y), Vector3(v.x, lay[3], v.y), Vector3(u.x, lay[3], u.y), lay[4], nn)
		quad(Vector3(band[i].x, y1, band[i].y), Vector3(band[i + 1].x, y1, band[i + 1].y), Vector3(ring[i + 1].x, y1, ring[i + 1].y), Vector3(ring[i].x, y1, ring[i].y), "remate", Vector3.UP)
		quad(Vector3(band[i].x, y0, band[i].y), Vector3(band[i + 1].x, y0, band[i + 1].y), Vector3(ring[i + 1].x, y0, ring[i + 1].y), Vector3(ring[i].x, y0, ring[i].y), "remate", Vector3.DOWN)
		quad(Vector3(cop_o[i].x, top_y + 0.07, cop_o[i].y), Vector3(cop_o[i + 1].x, top_y + 0.07, cop_o[i + 1].y), Vector3(cop_i[i + 1].x, top_y + 0.07, cop_i[i + 1].y), Vector3(cop_i[i].x, top_y + 0.07, cop_i[i].y), "remate", Vector3.UP)
		quad(Vector3(cop_o[i].x, top_y, cop_o[i].y), Vector3(cop_o[i + 1].x, top_y, cop_o[i + 1].y), Vector3(ring[i + 1].x, top_y, ring[i + 1].y), Vector3(ring[i].x, top_y, ring[i].y), "remate", Vector3.DOWN)
		var di := (cop_i[i + 1] - cop_i[i]).normalized()
		quad(Vector3(cop_i[i].x, roof_y - 0.1, cop_i[i].y), Vector3(cop_i[i + 1].x, roof_y - 0.1, cop_i[i + 1].y), Vector3(cop_i[i + 1].x, top_y + 0.07, cop_i[i + 1].y), Vector3(cop_i[i].x, top_y + 0.07, cop_i[i].y), "ladrillo", Vector3(di.y, 0.0, -di.x))
	# --- the apron before the gate, up to the old front line
	_apron(PackedVector2Array([ring[2], OUT_O + out * GATE_OUT, OUT_I + out * GATE_OUT, ring[1], C16]), "suelo_c", 0.035)
	# --- the ceiling of boards, the beams across the lane under it, the roof of tiles
	var plan := PackedVector2Array([ring[4], ring[3], ring[2], ring[1], C16, NAVE_N2, NAVE_NE])
	var idx := Geometry2D.triangulate_polygon(plan)
	if idx.size() < 3:
		push_error("atajo_sol: the nave's plan cannot be cut into triangles")
	for k in range(0, idx.size(), 3):
		var a := plan[idx[k]]
		var b := plan[idx[k + 1]]
		var c := plan[idx[k + 2]]
		tri(Vector3(a.x, ceil_y, a.y), Vector3(b.x, ceil_y, b.y), Vector3(c.x, ceil_y, c.y), "techo", Vector3.DOWN)
		roof([Vector3(a.x, roof_y, a.y), Vector3(b.x, roof_y, b.y), Vector3(c.x, roof_y, c.y)])
	var beams := 0
	for i in range(path.size() - 3, 0, -1):
		if path[i].x > NAVE_SE.x - 0.8:
			break
		if beams % 3 == 1:
			var tg := (path[i + 1] - path[i - 1]).normalized()
			var lft := Vector2(tg.y, -tg.x)
			var p0 := path[i] + lft * halves[i]
			var p1 := path[i] - lft * halves[i]
			bar(Vector3(p0.x, ceil_y - 0.1, p0.y), Vector3(p1.x, ceil_y - 0.1, p1.y), 0.14, 0.18, 0x3a2a1e)
		beams += 1

# ================= the things =================
## Two lines of washing, the table and its chairs, the paddling pool, buckets and pots by the walls.
func _garden() -> void:                      # (all of it in the yards: nothing flies under the nave's ceiling)
	var s = shortcut
	var yards: float = minf(nave_at[0], nave_at[1]) - 2.5
	for at: float in [8.0, 21.0]:
		var q: Array = _at(at)
		var c: Vector2 = q[0]
		var sd: Vector2 = q[1]
		s.tendedero(c + sd * (HALF - 0.05), c - sd * (HALF - 0.05), 2.0)
	var t: Array = _at(14.5)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc, atan2(mt.x, mt.y))
	s.silla(mc + ms * 0.95, atan2(-ms.x, -ms.y))
	s.silla(mc - ms * 0.95, atan2(ms.x, ms.y))
	s.silla(mc + mt * 0.95, atan2(-mt.x, -mt.y), true)
	var pq: Array = _at(minf(27.0, yards - 1.5))
	s.piscina((pq[0] as Vector2) + (pq[1] as Vector2) * 1.1)
	for k in range(8):
		var at2 := 4.0 + k * (yards - 4.0) / 7.0
		var w: Array = _at(at2)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 0:
			s.cubo(by, k == 3)
		else:
			s.maceta(by)
