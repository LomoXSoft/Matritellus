extends "res://scripts/atajo_patio.gd"
## The seventh shortcut (the user, 13 Dec 2026, drawing a thick S over the picture from above: «Este sería interesante,
## bien hecho haría que pasases de una calle recta a otra»): from the Travesía del Cristo straight on across the Calle
## de Silos del Toledillo into a garage, down through the yards of the block on one S of 39 m (the ground falls 4 m to
## the east, 15 % at its steepest), out by a gate in the long brick yard wall of the Calle de la Prensa, on the middle
## line of the Calle de Bienvenida and heading along it: one straight street into the other, either way.
##
## In: the north 5.9 m of sto_10 (the low cream house that faces the travesía), which the cut takes (tools/atajos/
## bienvenida.json "cut", taken off every piece by the bake); a garage of its own look stands there, the shortcuts'
## rusted gate in its front, whitewash and a ceiling of boards inside, its back open to the yards.
## Out: in the gap left in pre_t3 (Texturas's brick wall, where its galvanised door was), two brick piers and a brick
## lintel, the gate on the wall's middle line.

const GAR_A := Vector2(414.958, 475.525)     # the garage's front, south corner: sto_10's front begins here now
const GAR_DIR := Vector2(0.35958, -0.93312)  # the Silos del Toledillo's east front, south to north
const GARAGE_W := 5.9                        # to sto_12's corner, (417.08, 470.02)
const GARAGE_D := 6.5
const GARAGE_H := 3.6
const REM_A := Vector2(448.56, 508.89)       # pre_t3's street face, south end and north end
const REM_B := Vector2(460.09, 480.91)
const REM_T := 0.8                           # its thickness (the gate on its middle line)
const REM_H := 2.6
const OUT_H := 3.05                          # the gate's piers
const PIER := 0.45
const HALF_HOUSE := 2.5                      # the gates: 5 m (the travesía is 6.1 m from front to front, the Bienvenida 5.0)

var out_t := Vector2.ZERO                    # the way out's gate along pre_t3: from, to
var out_foot := 0.0

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_bienvenida.gd").new()
	e.build(world)
	return e

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # sto_10's render
			m = Tex.mat("painted_plaster_wall", Color(1.13, 1.08, 0.97))
		"crema_pie":        # and its foot
			m = Tex.mat("painted_plaster_wall", Color(0.86, 0.78, 0.66))
		_:
			return super(key)
	_mats[key] = m
	return m

func _lane_def() -> Array:
	return [Vector2(406.5782997882948, 469.4765022177541), 0.33532438131501013, [[13.0, 0.0], [18.25084143024947, 0.025673765735988945], [23.15681715492993, -0.025673765735988945], [14.0, 0.0]]]

func _half_at(run: float, total: float) -> float:
	var ends := maxf(1.0 - smoothstep(house_run, house_run + 5.0, run), 1.0 - smoothstep(0.0, 5.0, total - run))
	return HALF + (HALF_HOUSE - HALF) * ends

func _left_kinds() -> Array:                 # (the north side, going down)
	return [[7.0, "cal", 2.3, "puerta_verde"], [8.0, "ladrillo", 2.6, "ventana_reja"], [9.0, "tapial", 2.2, ""], [8.0, "viejo", 2.4, "macetas"], [99.0, "ladrillo", 2.6, ""]]

func _right_kinds() -> Array:                # (the south side)
	return [[8.0, "bloque", 2.2, "persiana"], [9.0, "cal", 2.4, "contraventanas"], [9.0, "ocre", 2.2, "puerta_azul"], [99.0, "ladrillo", 2.6, ""]]

func _floors() -> Array:
	return ["suelo_c", "suelo_b", "suelo_a", "suelo_d", "suelo_c"]

func build(world) -> void:
	W = world
	name = "AtajoBienvenida"
	level = 0.0
	transform = Transform3D.IDENTITY
	W.add_child(self)
	fin_a = GAR_A
	fin_b = GAR_A + GAR_DIR * GARAGE_W
	fout_a = REM_A
	fout_b = REM_B
	house_run = GARAGE_D
	pass_h = 3.0
	_lane()
	_garage()
	_patios()
	_way_out()
	_commit()
	shortcut = Atajo.make(W, "bienvenida")
	var into := Vector2(-GAR_DIR.y, GAR_DIR.x)                    # (east, into the block)
	var l: Array = sides[0]
	var r: Array = sides[1]
	gate_in = shortcut.gate((l[0] as Vector2) + into * 0.3, (r[0] as Vector2) + into * 0.3, into)
	var d := (REM_B - REM_A).normalized()
	var inw := Vector2(d.y, -d.x)                                  # (west, into the yards)
	var mid_t := REM_T / 2.0
	gate_out = shortcut.gate(REM_A + d * out_t.x + inw * mid_t, REM_A + d * out_t.y + inw * mid_t, -inw)
	_stand(gate_out, out_foot)
	_garden()
	keep_mouths_free()

## a gate set at `foot` (atajo.gd stands it on the lower of its two ends, and the Prensa falls along this one)
func _stand(gt: Dictionary, foot: float) -> void:
	var root := gt["root"] as Node3D
	var lift := foot - root.position.y
	root.position.y += lift
	(gt["shape"] as CollisionShape3D).position.y += lift

# ================= the garage =================
## Cream render on a darker foot as the rest of sto_10, a moulding and a row of tiles over the street; the gate's
## opening as wide as the lane's passage; inside, whitewash and a ceiling of boards; its back open to the yard the same
## way; tiles over it all.
func _garage() -> void:
	var into := Vector2(-GAR_DIR.y, GAR_DIR.x)
	var ga := GAR_A
	var gb := GAR_A + GAR_DIR * GARAGE_W
	var gc := gb + into * GARAGE_D
	var gd := ga + into * GARAGE_D
	var g := minf(MapData.height(ga), MapData.height(gb))
	house_g = g
	var sp := span_on(ga, gb, false)
	var o0 := GARAGE_W - sp.y                    # (the front is walked north to south, so its +z is the street)
	var o1 := GARAGE_W - sp.x
	# --- the front
	var L := face(gb, ga, g)
	var head := Atajo.GATE_H + 0.16              # (the opening no taller than its gate: the wall goes on over it, as a garage's)
	masonry(0.0, L, -0.4, GARAGE_H - 0.4, [Rect2(o0 - 0.01, -0.5, o1 - o0 + 0.02, head + 0.5)], [], "crema", "crema")
	quad(Vector3(o0 - 0.01, head, -DEEP), Vector3(o1 + 0.01, head, -DEEP), Vector3(o1 + 0.01, pass_h, -DEEP), Vector3(o0 - 0.01, pass_h, -DEEP), "cal", Vector3(0, 0, -1))      # (and its back, from inside)
	for c: Array in [[0.0, o0 - 0.01], [o1 + 0.01, L]]:
		box(float(c[0]), -0.4, 0.0, float(c[1]) - float(c[0]), 0.8, 0.014, "crema_pie")
	box(o0 - 0.05, head + 0.004, -0.02, o1 - o0 + 0.1, 0.2, 0.054, 0x4a4440)      # (the steel beam over the opening)
	box(-0.02, GARAGE_H - 0.62, 0.0, L + 0.04, 0.1, 0.05, "crema_pie")
	box(-0.02, GARAGE_H - 0.52, 0.0, L + 0.04, 0.1, 0.09, "crema")
	roof([Vector3(-0.02, GARAGE_H - 0.4, -0.05), Vector3(L + 0.02, GARAGE_H - 0.4, -0.05), Vector3(L + 0.02, GARAGE_H - 0.58, 0.42), Vector3(-0.02, GARAGE_H - 0.58, 0.42)])
	home()
	# --- the back, to the yard: whitewash with the same opening
	var Lb := face(gd, gc, g)
	var bd := (gc - gd).normalized()
	var lb: Vector2 = _cross(sides[0], gd, gc)
	var rb: Vector2 = _cross(sides[1], gd, gc)
	var b0 := minf((lb - gd).dot(bd), (rb - gd).dot(bd))
	var b1 := maxf((lb - gd).dot(bd), (rb - gd).dot(bd))
	masonry(0.0, Lb, -0.6, GARAGE_H - 0.4, [Rect2(b0 - 0.03, -0.7, b1 - b0 + 0.06, pass_h + 0.706)], [], "cal", "cal")
	box(b0 - 0.05, pass_h - 0.204, -0.05, b1 - b0 + 0.1, 0.2, 0.08, 0x4a4440)
	home()
	# --- its sides against the neighbours, 2.5 cm in
	for pair: Array in [[gc, gb], [ga, gd]]:          # (each walked so its +z faces the neighbour)
		var a: Vector2 = pair[0]
		var b: Vector2 = pair[1]
		var ls := face(a, b, g)
		quad(Vector3(0, -0.6, -0.025), Vector3(ls, -0.6, -0.025), Vector3(ls, GARAGE_H - 0.4, -0.025), Vector3(0, GARAGE_H - 0.4, -0.025), "crema", Vector3(0, 0, 1))
		home()
	# --- the roof of tiles, flat under the eaves' row, and the ceiling of boards over the passage
	var rf := g + GARAGE_H - 0.4
	roof([Vector3(ga.x, rf, ga.y), Vector3(gd.x, rf, gd.y), Vector3(gc.x, rf, gc.y), Vector3(gb.x, rf, gb.y)])
	var la: Array = sides[0]
	var ra: Array = sides[1]
	var n_in := 0
	while n_in < mini(la.size(), ra.size()) and runs[mini(n_in, runs.size() - 1)] <= house_run + 0.01:
		n_in += 1
	n_in = maxi(2, n_in)
	for k in range(n_in - 1):
		quad(Vector3(la[k].x, g + pass_h, la[k].y), Vector3(ra[k].x, g + pass_h, ra[k].y), Vector3(ra[k + 1].x, g + pass_h, ra[k + 1].y), Vector3(la[k + 1].x, g + pass_h, la[k + 1].y), "techo", Vector3.DOWN)
	for k in range(1, n_in - 1, 3):
		bar(Vector3(la[k].x, g + pass_h - 0.1, la[k].y), Vector3(ra[k].x, g + pass_h - 0.1, ra[k].y), 0.14, 0.18, 0x3a2a1e)
	# the solids: the roof's mass over the passage, its front's two pillars
	var mid := (ga + gb + gc + gd) / 4.0
	solid(Vector3(mid.x, g + (pass_h + GARAGE_H) / 2.0, mid.y), Vector3(GARAGE_W, GARAGE_H - pass_h, GARAGE_D), atan2(-GAR_DIR.y, GAR_DIR.x))
	for seg: Array in [[0.0, sp.x], [sp.y, GARAGE_W]]:
		var w: float = float(seg[1]) - float(seg[0])
		if w < 0.05:
			continue
		var q := ga + GAR_DIR * (float(seg[0]) + w / 2.0) + into * 0.2
		solid(Vector3(q.x, g + pass_h / 2.0, q.y), Vector3(w, pass_h + 0.8, 0.4), atan2(-GAR_DIR.y, GAR_DIR.x))
	yard.append(ga)
	yard.append(gb)

func _cross(pts: Array, a: Vector2, b: Vector2) -> Vector2:
	for i in range(1, pts.size()):
		var hit = Geometry2D.segment_intersects_segment(pts[i - 1], pts[i], a - (b - a) * 0.5, b + (b - a) * 0.5)
		if hit != null:
			return hit
	return pts[0]

# ================= the way out, in pre_t3 =================
## Two brick piers either side of the gate with a brick lintel over it and a flat coping, in the gap Texturas left in
## the brick wall (from the piers' outer faces: the wall goes on at either side).
func _way_out() -> void:
	var sp := span_on(REM_A, REM_B, true)
	out_t = Vector2(sp.x - 0.05, sp.y + 0.05)
	var L := face(REM_A, REM_B)
	var d := (REM_B - REM_A).normalized()
	var gp := MapData.height(REM_A + d * out_t.x)
	var gq := MapData.height(REM_A + d * out_t.y)
	out_foot = (gp + gq) / 2.0
	var z0 := -0.005                         # (its street face; +z is the street here)
	var z1 := -REM_T + 0.005
	var gl := minf(gp, gq)
	box(out_t.x - PIER, gp - 0.4, z1 - 0.05, PIER, out_foot + OUT_H - gp + 0.4, REM_T + 0.1, "ladrillo")
	box(out_t.y, gq - 0.4, z1 - 0.05, PIER, out_foot + OUT_H - gq + 0.4, REM_T + 0.1, "ladrillo")
	box(out_t.x - 0.004, out_foot + Atajo.GATE_H + 0.42, z1 - 0.03, out_t.y - out_t.x + 0.008, OUT_H - Atajo.GATE_H - 0.42, REM_T + 0.06, "ladrillo")
	box(out_t.x - PIER - 0.05, out_foot + OUT_H, z1 - 0.1, out_t.y - out_t.x + 2.0 * PIER + 0.1, 0.06, REM_T + 0.2, "remate")
	quad(Vector3(out_t.x, gp + 0.062, z1), Vector3(out_t.y, gq + 0.062, z1), Vector3(out_t.y, gq + 0.062, z0), Vector3(out_t.x, gp + 0.062, z0), "remate", Vector3.UP)
	home()
	var turn := atan2(-d.y, d.x)
	var inw := Vector2(d.y, -d.x)
	for c: Array in [[out_t.x - PIER, out_t.x], [out_t.y, out_t.y + PIER]]:
		var q := REM_A + d * ((float(c[0]) + float(c[1])) / 2.0) + inw * (REM_T / 2.0)
		solid(Vector3(q.x, gl + 1.5, q.y), Vector3(PIER, 3.8, REM_T + 0.1), turn)
		yard.append(q)
	var top := REM_A + d * ((out_t.x + out_t.y) / 2.0) + inw * (REM_T / 2.0)
	solid(Vector3(top.x, out_foot + (Atajo.GATE_H + 0.42 + OUT_H) / 2.0, top.y), Vector3(out_t.y - out_t.x, OUT_H - Atajo.GATE_H - 0.42, REM_T + 0.06), turn)

# ================= the things =================
## Washing across the lane, a table with its chairs where the slope eases, the paddling pool on the level stretch by
## the way out, buckets and pots by the walls; nothing in the garage.
func _garden() -> void:
	var s = shortcut
	var h0 := house_run
	var total: float = runs[runs.size() - 1]
	for at: float in [h0 + 5.0, h0 + 14.0, h0 + 23.0]:
		var q: Array = _at(at)
		var c: Vector2 = q[0]
		var sd: Vector2 = q[1]
		s.tendedero(c + sd * (HALF - 0.05), c - sd * (HALF - 0.05), 2.0)
	var t: Array = _at(total - 12.5)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc, atan2(mt.x, mt.y))
	s.silla(mc + ms * 0.95, atan2(-ms.x, -ms.y))
	s.silla(mc - ms * 0.95, atan2(ms.x, ms.y))
	s.silla(mc + mt * 0.95, atan2(-mt.x, -mt.y), true)
	var bq: Array = _at(h0 + 1.8)
	s.cubo((bq[0] as Vector2) + (bq[1] as Vector2) * 0.4, true)
	var pq: Array = _at(total - 6.5)
	s.piscina((pq[0] as Vector2) - (pq[1] as Vector2) * 0.9)
	for k in range(7):
		var w: Array = _at(h0 + 3.2 + k * 4.3)
		var by: Vector2 = (w[0] as Vector2) + (w[1] as Vector2) * (HALF - 0.35) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 0:
			s.cubo(by, k == 3)
		else:
			s.maceta(by)
