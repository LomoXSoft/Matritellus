extends "res://scripts/obra.gd"
## The kit of the shortcuts through yards after the San Francisco's (atajo_sanfrancisco.gd, which keeps its own copy):
## atajo_pinta.gd and atajo_plata.gd. A lane 4.6 m wide whose middle is made of straights and arcs (the same start,
## heading and pieces that made its "cut" in tools/atajos/<id>.json, so what is built and what the bake took away
## cannot drift apart), cut where it crosses the block's two street fronts; along it the backs of patios or a builder's
## fence; at each end a gate of the shortcuts (atajo.gd) set in whatever the place has there (each place's _ends()).
## The user, 12 Dec 2026: «menos rectos. Más curvos para que fluyan mejor con el tráfico, no quiero giros bruscos de
## 90° en los atajos».

const Atajo = preload("res://scripts/atajo.gd")
const STEP := 0.5
const SIDE_T := 0.22
const HALF := 2.3

var shortcut: Node3D
var gate_in: Dictionary = {}
var gate_out: Dictionary = {}
var walls := 0
var patios := 0
var path: Array[Vector2] = []                # the lane's middle from the way in's front to the way out's
var halves: Array[float] = []
var runs: Array[float] = []
var sides: Array = []                        # [left, right] as you go in, each from the front in to the front out
var rmin := 1.0e9                            # the lane's tightest radius (for the tests)
var house_run := 0.0                         # how far in a building's passage goes (0: none)
var house_g := 0.0
var pass_h := 3.0
var fin_a := Vector2.ZERO                    # the street front of the way in (a line), and of the way out
var fin_b := Vector2.ZERO
var fout_a := Vector2.ZERO
var fout_b := Vector2.ZERO

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":
			m = Tex.mat("red_brick_03", Color(1.05, 0.8, 0.66))
		"cal":
			m = Tex.mat("white_plaster_02", Color(1.08, 1.08, 1.04))
		"zocalo":
			m = Tex.mat("painted_plaster_wall", Color(0.62, 0.62, 0.6))
		"ocre":
			m = Tex.mat("painted_plaster_wall", Color(1.15, 0.86, 0.56))
		"rosa":
			m = Tex.mat("painted_plaster_wall", Color(1.12, 0.8, 0.76))
		"viejo":
			m = Tex.mat("medieval_red_brick", Color(0.95, 0.9, 0.88))
		"bloque":           # cement block, and every wall's back
			m = Tex.mat("granular_concrete", Color(0.82, 0.82, 0.79))
		"bloque_claro":     # the pale block of the walls in the pictures
			m = Tex.mat("granular_concrete", Color(1.12, 1.1, 1.02))
		"remate":
			m = Tex.mat("granular_concrete", Color(0.97, 0.96, 0.92))
		"albardilla":
			m = Tex.mat("granular_concrete", Color(0.78, 0.5, 0.34))
		"tapial":
			m = Tex.mat("painted_plaster_wall", Color(0.86, 0.66, 0.46))
		"techo":
			m = Tex.mat("old_planks_02", Color(0.55, 0.45, 0.36))
		"malla":            # the builder's fence's green screening, the street's side and the lane's
			m = Tex.mat("granular_concrete", Color(0.3, 0.62, 0.42))
		"malla_dentro":
			m = Tex.mat("granular_concrete", Color(0.24, 0.5, 0.34))
		"suelo_a":
			m = Tex.mat("granite_tile_04", Color(1.0, 0.95, 0.9))
		"suelo_b":
			m = Tex.mat("square_cobblestone", Color(0.95, 0.92, 0.88))
		"suelo_c":
			m = Tex.mat("granular_concrete", Color(0.78, 0.77, 0.74))
		"suelo_d":
			m = Tex.mat("granite_tile_03", Color(1.05, 0.9, 0.8))
		_:
			return super(key)
	_mats[key] = m
	return m

# ---- what each place gives
func _lane_def() -> Array:                   # [start, heading (atan2(z, x)), [[length, curvature (+: towards +heading)], ...]]
	return []

func _half_at(_run: float, _total: float) -> float:
	return HALF

func _left_kinds() -> Array:                 # [length, face, height, feature] from the passage's end
	return [[99.0, "bloque", 2.2, ""]]

func _right_kinds() -> Array:
	return [[99.0, "bloque", 2.2, ""]]

func _floors() -> Array:                     # the lane's floors in turn ("" none: the ground's own)
	return [""]

func _ends() -> void:
	pass

func _garden() -> void:
	pass

# ================= the lane =================
func _pieces() -> Array[Vector2]:
	var d: Array = _lane_def()
	var p: Vector2 = d[0]
	var h: float = d[1]
	var out: Array[Vector2] = [p]
	for sg: Array in d[2]:
		var ln: float = sg[0]
		var k: float = sg[1]
		var n := maxi(1, int(ln / STEP))
		for i in range(n):
			h += k * ln / n
			p += Vector2(cos(h), sin(h)) * (ln / n)
			out.append(p)
	return out

## which side of a front line a point stands (+: the block's)
func _side_of(p: Vector2, a: Vector2, b: Vector2, inside: Vector2) -> float:
	var d := (b - a).normalized()
	var nrm := Vector2(-d.y, d.x)
	var s := signf((inside - a).dot(nrm))
	return (p - a).dot(nrm) * s

func _onto_line(p: Vector2, tg: Vector2, a: Vector2, b: Vector2) -> Vector2:
	var d := (b - a).normalized()
	var nrm := Vector2(-d.y, d.x)
	var u := (p - a).dot(nrm)
	var v := (p + tg - a).dot(nrm)
	if absf(u - v) < 0.0001:
		return p
	return p + tg * (u / (u - v))

func _lane() -> void:
	var all := _pieces()
	# its tightest radius, over the whole line (the parts in the streets too: that is how you drive it)
	for i in range(2, all.size() - 2, 2):
		var a := all[i - 2]
		var b := all[i]
		var c := all[i + 2]
		var x := absf((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))
		if x > 0.000001:
			rmin = minf(rmin, a.distance_to(b) * b.distance_to(c) * c.distance_to(a) / (2.0 * x))
	var mid_all := all[all.size() / 2]
	var mids: Array[Vector2] = []
	var started := false
	for i in range(1, all.size()):
		var a := all[i - 1]
		var b := all[i]
		var sa := _side_of(a, fin_a, fin_b, mid_all)
		var sb := _side_of(b, fin_a, fin_b, mid_all)
		var oa := _side_of(a, fout_a, fout_b, mid_all)
		var ob := _side_of(b, fout_a, fout_b, mid_all)
		if not started:
			if sa <= 0.0 and sb > 0.0:
				mids.append(a.lerp(b, -sa / (sb - sa)))
				started = true
			continue
		if oa > 0.0 and ob <= 0.0:
			mids.append(a.lerp(b, oa / (oa - ob)))
			break
		mids.append(a)
	var total := 0.0
	for i in range(1, mids.size()):
		total += mids[i].distance_to(mids[i - 1])
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	path.clear()
	halves.clear()
	runs.clear()
	var run := 0.0
	for i in range(mids.size()):
		if i > 0:
			run += mids[i].distance_to(mids[i - 1])
		var tg := (mids[mini(i + 1, mids.size() - 1)] - mids[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h := _half_at(run, total)
		path.append(mids[i])
		halves.append(h)
		runs.append(run)
		var pl := mids[i] + lft * h
		var pr := mids[i] - lft * h
		if i == 0:
			left.append(_onto_line(pl, tg, fin_a, fin_b))
			right.append(_onto_line(pr, tg, fin_a, fin_b))
			continue
		if i == mids.size() - 1:
			left.append(_onto_line(pl, tg, fout_a, fout_b))
			right.append(_onto_line(pr, tg, fout_a, fout_b))
			continue
		for pair: Array in [[pl, left], [pr, right]]:
			var q: Vector2 = pair[0]
			if _side_of(q, fin_a, fin_b, mid_all) > 0.1 and _side_of(q, fout_a, fout_b, mid_all) > 0.1:
				(pair[1] as Array).append(q)
	sides = [left, right]

## where along a front line (from its a) the lane's two sides cross it: [from, to]
func span_on(a: Vector2, b: Vector2, at_end: bool) -> Vector2:
	var d := (b - a).normalized()
	var l: Array = sides[0]
	var r: Array = sides[1]
	var pl: Vector2 = l[l.size() - 1] if at_end else l[0]
	var pr: Vector2 = r[r.size() - 1] if at_end else r[0]
	var u := (pl - a).dot(d)
	var v := (pr - a).dot(d)
	return Vector2(minf(u, v), maxf(u, v))

## the lane's heading against a street's where it crosses a front (degrees: 0 along the street)
func crossing_angle(at_end: bool, street: Vector2) -> float:
	var n := path.size()
	var tg := (path[n - 1] - path[n - 3]).normalized() if at_end else (path[2] - path[0]).normalized()
	return rad_to_deg(acos(clampf(absf(tg.dot(street.normalized())), 0.0, 1.0)))

# ================= the sides =================
func _patios() -> void:
	_side(sides[0], true, _left_kinds())
	_side(sides[1], false, _right_kinds())
	_floor()

## One side: in the passage (if any), its walls up to the ceiling; past it, the patios' backs or the fence. Walked so
## that obra's +z is away from the lane: the left side backwards, the right one as it goes in.
func _side(pts_in: Array, is_left: bool, kinds: Array) -> void:
	var pts: Array[Vector2] = []
	for p: Vector2 in pts_in:
		pts.append(p)
	if is_left:
		pts.reverse()
	var lens: Array[float] = [0.0]
	for i in range(1, pts.size()):
		lens.append(lens[i - 1] + pts[i].distance_to(pts[i - 1]))
	var full: float = lens[lens.size() - 1]
	var from_front := func(s: float) -> float: return full - s if is_left else s
	var hd := house_run
	var kind_at := func(s: float) -> int:
		var m: float = from_front.call(s) - hd
		var acc := 0.0
		for k in range(kinds.size()):
			acc += float(kinds[k][0])
			if m < acc:
				return k
		return kinds.size() - 1
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		var seg := a.distance_to(b)
		if seg < 0.01:
			continue
		var s_mid: float = from_front.call((lens[i - 1] + lens[i]) / 2.0)
		var in_house: bool = s_mid < hd
		var key := "cal"
		var hgt := pass_h
		if not in_house:
			var kind: Array = kinds[kind_at.call((lens[i - 1] + lens[i]) / 2.0)]
			key = kind[1]
			hgt = kind[2]
		face(a, b)
		var ga := MapData.height(a)
		var gb := MapData.height(b)
		var e := 0.004 * (1 if i % 2 == 0 else -1)
		var o := 0.012                                   # (each stretch's lane face runs 12 mm into the next: no hairline seams)
		if key == "valla":
			_fence(seg, ga, gb, hgt, e, o)
		else:
			var ta := house_g + pass_h if in_house else ga + hgt
			var tb := house_g + pass_h if in_house else gb + hgt
			quad(Vector3(-o, ga - 0.3, e), Vector3(seg + o, gb - 0.3, e), Vector3(seg + o, tb, e), Vector3(-o, ta, e), key, Vector3(0, 0, -1))
			if not in_house:
				quad(Vector3(seg, gb - 0.3, SIDE_T), Vector3(0, ga - 0.3, SIDE_T), Vector3(0, ga + hgt, SIDE_T), Vector3(seg, gb + hgt, SIDE_T), "bloque", Vector3(0, 0, 1))
				var top := "albardilla" if key == "viejo" or key == "tapial" else "remate"
				quad(Vector3(0, ga + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(seg, gb + hgt + 0.05, SIDE_T + 0.03), Vector3(0, ga + hgt + 0.05, SIDE_T + 0.03), top, Vector3.UP)
				quad(Vector3(0, ga + hgt, e - 0.03), Vector3(seg, gb + hgt, e - 0.03), Vector3(seg, gb + hgt + 0.05, e - 0.03), Vector3(0, ga + hgt + 0.05, e - 0.03), top, Vector3(0, 0, -1))
			if key == "cal":
				quad(Vector3(-o, ga - 0.1, e - 0.006), Vector3(seg + o, gb - 0.1, e - 0.006), Vector3(seg + o, gb + 0.55, e - 0.006), Vector3(-o, ga + 0.55, e - 0.006), "zocalo", Vector3(0, 0, -1))
		walls += 1
		home()
	# each patio's door or window, in the middle of its stretch
	var start := hd
	for k in range(kinds.size()):
		var stop: float = minf(start + float(kinds[k][0]), full)
		var what := String(kinds[k][3])
		if stop - start > 2.5 and what != "":
			var wide := 2.2 if what == "contraventanas" else (3.0 if what == "macetas" else 1.4)
			var mid: float = (start + stop) / 2.0
			var sc: float = full - mid if is_left else mid
			var a2 := _along(pts, lens, sc - wide / 2.0)
			var b2 := _along(pts, lens, sc + wide / 2.0)
			face(a2, b2)
			_feature(what, a2.distance_to(b2), MapData.height(a2.lerp(b2, 0.5)), float(kinds[k][2]), -0.004)
			home()
			patios += 1
		start = stop
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		var seg := a.distance_to(b)
		if seg < 0.01:
			continue
		var d := (b - a) / seg
		var away := Vector2(-d.y, d.x)
		var q := (a + b) / 2.0 + away * (SIDE_T / 2.0)
		solid(Vector3(q.x, MapData.height(q) + 1.2, q.y), Vector3(seg + 0.06, 3.0, SIDE_T), atan2(-d.y, d.x))

## A stretch of builder's fence: the green screening on the panels, both faces, the top rail and a post at each end
## standing in its block of concrete.
func _fence(seg: float, ga: float, gb: float, hgt: float, e: float, o: float) -> void:
	quad(Vector3(-o, ga + 0.08, e + 0.05), Vector3(seg + o, gb + 0.08, e + 0.05), Vector3(seg + o, gb + hgt, e + 0.05), Vector3(-o, ga + hgt, e + 0.05), "malla", Vector3(0, 0, -1))
	quad(Vector3(seg + o, gb + 0.08, e + 0.08), Vector3(-o, ga + 0.08, e + 0.08), Vector3(-o, ga + hgt, e + 0.08), Vector3(seg + o, gb + hgt, e + 0.08), "malla_dentro", Vector3(0, 0, 1))
	bar(Vector3(0, ga + hgt + 0.02, e + 0.065), Vector3(seg, gb + hgt + 0.02, e + 0.065), 0.04, 0.04, 0x9aa0a4)
	box(-0.02, ga - 0.05, e + 0.045, 0.04, hgt + 0.1, 0.04, 0x9aa0a4)
	box(-0.3, ga - 0.02, e - 0.03, 0.6, 0.14, 0.19, 0xb4b0a6)

func _along(pts: Array[Vector2], lens: Array[float], s_: float) -> Vector2:
	for i in range(1, pts.size()):
		if lens[i] >= s_:
			return pts[i - 1].lerp(pts[i], clampf((s_ - lens[i - 1]) / maxf(lens[i] - lens[i - 1], 0.001), 0.0, 1.0))
	return pts[pts.size() - 1]

## A door, a window, pots: on the lane's face (as the Clavel's and the San Francisco's)
func _feature(what: String, seg: float, y0: float, hgt: float, e: float) -> void:
	var x := seg / 2.0
	var z := e - 0.05
	match what:
		"puerta_verde", "puerta_azul":
			var c := 0x3f7a4a if what == "puerta_verde" else 0x2f5f8f
			box(x - 0.45, y0, z, 0.9, minf(2.0, hgt - 0.1), 0.046, c)
			box(x - 0.51, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.45, y0, z - 0.01, 0.06, minf(2.06, hgt - 0.04), 0.056, 0x4a4a4a)
			box(x + 0.3, y0 + 0.98, z - 0.03, 0.05, 0.12, 0.027, 0xc9b26a)
			box(x - 0.55, y0 - 0.02, z - 0.25, 1.1, 0.1, 0.29, 0x9a9590)
		"ventana_reja", "persiana", "contraventanas":
			var y := y0 + 1.0
			var ww := 1.0
			box(x - ww / 2.0, y, z + 0.02, ww, 0.9, 0.027, 0x1c2630)
			box(x - ww / 2.0 - 0.06, y - 0.06, z - 0.05, ww + 0.12, 0.06, 0.097, 0xd8d2c6)
			if what == "persiana":
				box(x - ww / 2.0, y + 0.42, z, ww, 0.48, 0.017, 0xe8e2d0)
				for r in range(6):
					box(x - ww / 2.0, y + 0.45 + r * 0.075, z - 0.004, ww, 0.012, 0.004, 0xc9c2ae)
				box(x - ww / 2.0 - 0.03, y + 0.9, z - 0.04, ww + 0.06, 0.18, 0.087, 0xe8e2d0)
			elif what == "contraventanas":
				box(x - ww / 2.0 - 0.5, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				box(x + ww / 2.0 + 0.02, y, z + 0.01, 0.48, 0.9, 0.027, 0x356b3a)
				for r in range(8):
					box(x - ww / 2.0 - 0.5, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
					box(x + ww / 2.0 + 0.02, y + 0.06 + r * 0.1, z + 0.005, 0.48, 0.02, 0.005, 0x27522b)
			else:
				for r in range(6):
					box(x - ww / 2.0 + 0.08 + r * 0.168, y, z - 0.03, 0.02, 0.9, 0.02, 0x222222)
				box(x - ww / 2.0, y + 0.42, z - 0.035, ww, 0.025, 0.025, 0x222222)
		"macetas":
			for r in range(5):
				var px := x - 1.4 + r * 0.7
				box(px - 0.1, y0 + 1.3, z - 0.18, 0.2, 0.18, 0.177, [0xb5562e, 0x2f6fae, 0xd9c23a, 0xb5562e, 0x3f8f4a][r])
				box(px - 0.12, y0 + 1.48, z - 0.2, 0.24, 0.12, 0.197, 0x4c8a2e)
				box(px - 0.01, y0 + 1.36, z - 0.003, 0.02, 0.1, 0.05, 0x333333)

## The floor under the lane: the passage's first, then each patio's in turn.
func _floor() -> void:
	home()
	var fl := _floors()
	var ends: Array = []
	for i in range(path.size()):
		var tg := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h: float = halves[i] + 0.2
		ends.append([path[i] + lft * h, path[i] - lft * h])
	var per := (runs[runs.size() - 1] - house_run) / float(maxi(1, fl.size() - 1))
	for i in range(1, ends.size()):
		var r_mid: float = (runs[i] + runs[i - 1]) / 2.0
		var key: String = fl[0] if r_mid < house_run else fl[mini(1 + int((r_mid - house_run) / per), fl.size() - 1)]
		if key == "":
			continue
		var a: Vector2 = ends[i - 1][0]
		var b: Vector2 = ends[i][0]
		var c: Vector2 = ends[i][1]
		var d: Vector2 = ends[i - 1][1]
		quad(Vector3(a.x, MapData.height(a) + 0.035, a.y), Vector3(b.x, MapData.height(b) + 0.035, b.y), Vector3(c.x, MapData.height(c) + 0.035, c.y), Vector3(d.x, MapData.height(d) + 0.035, d.y), key, Vector3.UP)

## A stretch of wall with the street on its +z: from x0 to x1 along the face set before (face(a, b)), its street face
## at z0 and its back at z1 (z1 < z0), its coping 5 cm over it.
func wall_run(x0: float, x1: float, g0: float, g1: float, hgt: float, z0: float, z1: float, front, back, top) -> void:
	var n := int(ceil((x1 - x0) / 1.5))
	for k in range(n):
		var a := lerpf(x0, x1, float(k) / n)
		var b := lerpf(x0, x1, float(k + 1) / n)
		var ga := lerpf(g0, g1, float(k) / n)
		var gb := lerpf(g0, g1, float(k + 1) / n)
		quad(Vector3(a, ga - 0.3, z0), Vector3(b, gb - 0.3, z0), Vector3(b, gb + hgt, z0), Vector3(a, ga + hgt, z0), front, Vector3(0, 0, 1))
		quad(Vector3(b, gb - 0.3, z1), Vector3(a, ga - 0.3, z1), Vector3(a, ga + hgt, z1), Vector3(b, gb + hgt, z1), back, Vector3(0, 0, -1))
		quad(Vector3(a, ga + hgt + 0.05, z0 + 0.03), Vector3(a, ga + hgt + 0.05, z1 - 0.03), Vector3(b, gb + hgt + 0.05, z1 - 0.03), Vector3(b, gb + hgt + 0.05, z0 + 0.03), top, Vector3.UP)
		quad(Vector3(a, ga + hgt, z0 + 0.03), Vector3(b, gb + hgt, z0 + 0.03), Vector3(b, gb + hgt + 0.05, z0 + 0.03), Vector3(a, ga + hgt + 0.05, z0 + 0.03), top, Vector3(0, 0, 1))
		quad(Vector3(b, gb + hgt, z1 - 0.03), Vector3(a, ga + hgt, z1 - 0.03), Vector3(a, ga + hgt + 0.05, z1 - 0.03), Vector3(b, gb + hgt + 0.05, z1 - 0.03), top, Vector3(0, 0, -1))
		walls += 1

# ================= the things =================
func _at(s: float) -> Array:
	var run := 0.0
	for i in range(1, path.size()):
		var seg := path[i].distance_to(path[i - 1])
		if run + seg >= s:
			var tg := (path[i] - path[i - 1]).normalized()
			return [path[i - 1].lerp(path[i], (s - run) / maxf(seg, 0.001)), Vector2(tg.y, -tg.x), tg]
		run += seg
	var tl := (path[path.size() - 1] - path[path.size() - 2]).normalized()
	return [path[path.size() - 1], Vector2(tl.y, -tl.x), tl]

## the gates' mouths kept free of benches, bins and parked cars
func keep_mouths_free() -> void:
	if W.get("sin_muebles") == null:
		return
	var n_ := path.size()
	var ins := path[0] - (path[1] - path[0]).normalized() * 3.0
	var outs := path[n_ - 1] + (path[n_ - 1] - path[n_ - 3]).normalized() * 3.0
	for q: Vector2 in [ins, outs]:
		W.sin_muebles.append(Rect2(q - Vector2(3.5, 3.5), Vector2(7.0, 7.0)))
