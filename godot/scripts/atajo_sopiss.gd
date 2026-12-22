extends "res://scripts/atajo_patio.gd"
## The fifth shortcut, and the first that is not shut by gates alone (the user, 13 Dec 2026: «si alguien baja la calle
## Santa Ana y se estampa contra seguros Sopiss se active un atajo que "rompa" la entrada y salga por detrás encauzado
## en calle Cervantes», then, over a map: «mi intención era salir por detrás del siguiente edificio»; «Suena bien.
## Procedamos»).
##
## Down the Calle de Santa Ana, across the avenue at the traffic lights, and straight into Seguros Sopiss's front: its
## window, the white panel and the glazed door go together (a hole of about 7 m), but only to a car faster than about
## 40 km/h (SHOP_SPEED); slower, the glass cracks, the alarm rings and the car stops. Through the office (the counter,
## the partition and the desk at the back fly as the garden things do; the papers float down), through the office's
## back wall and the walls behind the flats' stairs, into the block's yard behind tinf_c7b, gently to the left (47 m),
## and out by tinf_c7's garage, now the shortcuts' rusted gate, 31° off the Teniente Infante (the stretch the user and
## the real plaque call Cervantes); an S across the crossing takes you on along it, clear of the church's corner.
##
## What breaks and what is shown, from sopiss.gd (part_front, part_back, part_west, lane_things, fascia) and from
## here (the holes' raw edges, the rubble ramps, the tape): atajo.gd's breach(). The day after, all as it was, and
## the new glass's sticker «Llevamos 0 días sin siniestros». On foot, a red and white tape across the hole stops you
## (the user: «Me vale»). The people inside jump out of the way with a shout: Sistemas's (sopiss_gente.gd), told by
## sopiss.crash_coming. A rumour, subtle, is Sistemas's too.
##
## The lane is one line of straights and arcs (_lane_def, the same as tools/atajos/sopiss.json's, made by
## est/sopiss_lane.py); sopiss.gd and tinf_c7.gd ask this script where it crosses their walls (span_on_line) and what
## of their outlines it takes (band).

const NAME := "atajo_sopiss"
const START := Vector2(116.0, 65.8)          # on the Calle de Santa Ana, before the avenue, heading west
const R1 := 47.12                            # the long curve through the yard...
const TH1 := 30.8                            # ...down to 30.8° south of west at the gate
const H2 := 48.0                             # then across the crossing: left to 48°, right back to the Teniente Infante's 6°
const H3 := 6.0
const R2 := 17.0
const GATE_HALF := 2.0                       # the lane narrows to this at the gate (its gap 5.3 m along tinf_c7's front)
const SHOP_SPEED := 11.0                     # m/s (about 40 km/h): what breaks Sopiss's front from the street
const SHOP_HEAT := 5.0
const SALV_N := Vector2(71.88, 66.53)        # tinf_c7's front to the Salvador: its north end...
const CORNER := Vector2(70.35, 75.49)        # ...and the corner with the Teniente Infante
const PASS_H := 2.9                          # the garage's ceiling, over its floor
const YARD_H := 2.4                          # the yard's walls along the lane
const REV_IN := 0.3                          # tinf_c7's REV: how deep the garage's jambs are
const GATE_IN := 0.17                        # how far in from the front the gate hangs

var sop                                      # the world's Sopiss
var c7_ring := PackedVector2Array()          # the two old houses' outlines as the map has them
var c7b_ring := PackedVector2Array()
var front: Dictionary = {}                   # the breaches: Sopiss's front, its office's back wall, the walls behind the stairs
var back_wall: Dictionary = {}
var west_wall: Dictionary = {}
var alarm_t := 0.0                           # seconds of alarm left
var cracked := false
var warned_t := -10.0
var coming := 0                              # (the self-test: how many times the people inside were warned)
var bumps := 0
var _tape_body: StaticBody3D
var _part_tools := {}
var _clock2 := 0.0
var _drive_path: Array[Vector2] = []
var _drive_runs: Array[float] = []
var _leaving_id := 0
var _leaving_frame := -1
var c7                                       # the world's tinf_c7 (its level: the passage's ceiling)
var walls_opened := 0                        # (the self-test) stretches of the blocks' outer wall the lane goes through
var opened_at: Array = []                    # (the self-test) their ends

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_sopiss.gd").new()
	e.build(world)
	if not e.is_inside_tree():                   # (no Sopiss in this town)
		e.free()
		return null
	return e

# ================= the lane, for everyone =================
static func lane_def() -> Array:
	var t1 := deg_to_rad(TH1)
	var t2 := deg_to_rad(H2)
	var t3 := deg_to_rad(H3)
	return [START, PI, [[21.0, 0.0], [R1 * t1, -1.0 / R1], [R2 * (t2 - t1), -1.0 / R2], [R2 * (t2 - t3), 1.0 / R2], [10.0, 0.0]]]

## the lane's middle, every half metre (as atajo_patio's _pieces)
static func centre_line() -> Array[Vector2]:
	var d: Array = lane_def()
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

## how wide the lane is either side of its middle, `to_end` metres before it crosses tinf_c7's front (the gate)
static func half_before_end(to_end: float) -> float:
	return lerpf(HALF, GATE_HALF, clampf((7.0 - to_end) / 7.0, 0.0, 1.0))

## the lane as an outline on the map, `more` wider each side than it is (from its start to `to_x`, west): what
## sopiss.gd and tinf_c7.gd take out of their walls and solids
static func band(more := 0.0, to_x := 66.0) -> PackedVector2Array:
	var c := centre_line()
	var runs_: Array[float] = [0.0]
	for i in range(1, c.size()):
		runs_.append(runs_[i - 1] + c[i].distance_to(c[i - 1]))
	var end_run := 1.0e9                         # where the middle crosses tinf_c7's front
	var fd := (CORNER - SALV_N).normalized()
	var fnrm := Vector2(-fd.y, fd.x)
	for i in range(1, c.size()):
		var sa := (c[i - 1] - SALV_N).dot(fnrm)
		var sb := (c[i] - SALV_N).dot(fnrm)
		if signf(sa) != signf(sb):
			end_run = lerpf(runs_[i - 1], runs_[i], sa / (sa - sb))
			break
	var l := PackedVector2Array()
	var r := PackedVector2Array()
	for i in range(c.size()):
		if c[i].x < to_x:
			break
		var tg := (c[mini(i + 1, c.size() - 1)] - c[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h := half_before_end(maxf(end_run - runs_[i], 0.0)) + more
		l.append(c[i] + lft * h)
		r.append(c[i] - lft * h)
	r.reverse()
	return l + r

## where the lane's two sides end on tinf_c7's front, as atajo_patio's _lane puts them (along the lane's last
## direction from the middle's crossing): [north end, south end, that direction out], for the garage's opening
static func gate_ends() -> Array:
	var c := centre_line()
	var fd := (CORNER - SALV_N).normalized()
	var nrm := Vector2(-fd.y, fd.x)
	for i in range(2, c.size()):
		var sa := (c[i - 1] - SALV_N).dot(nrm)
		var sb := (c[i] - SALV_N).dot(nrm)
		if sa < 0.0 and sb >= 0.0:
			var m := c[i - 1].lerp(c[i], sa / (sa - sb))
			var tg := (m - c[i - 2]).normalized()
			var lft := Vector2(tg.y, -tg.x)
			var ends: Array[Vector2] = []
			for q: Vector2 in [m + lft * GATE_HALF, m - lft * GATE_HALF]:
				var u := (q - SALV_N).dot(nrm)
				var v := (q + tg - SALV_N).dot(nrm)
				ends.append(q if absf(u - v) < 0.0001 else q + tg * (u / (u - v)))
			if (ends[0] - SALV_N).dot(fd) > (ends[1] - SALV_N).dot(fd):
				ends.reverse()
			return [ends[0], ends[1], tg]
	return []

## where the lane, `more` wider each side, crosses the wall from a to b: [from, to] along it from a (x > y if it does not)
static func span_on_line(a: Vector2, b: Vector2, more := 0.0) -> Vector2:
	var poly := band(more)
	var d := (b - a).normalized()
	var lo := 1.0e9
	var hi := -1.0e9
	for piece: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), poly):
		for q: Vector2 in piece:
			var s := (q - a).dot(d)
			lo = minf(lo, s)
			hi = maxf(hi, s)
	return Vector2(lo, hi)

# ================= what this place gives the kit =================
func _lane_def() -> Array:
	return lane_def()

func _half_at(run: float, total: float) -> float:
	return half_before_end(total - run)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cascote":
			m = Tex.mat("granular_concrete", Color(0.86, 0.78, 0.68))
		"hormigon":
			m = Tex.mat("granular_concrete", Color(0.7, 0.69, 0.66))
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.76, 0.68))
		_:
			return super(key)
	_mats[key] = m
	return m

## what follows goes into a node of its own (shown or hidden as a whole), not into the place's meshes
func _part_begin() -> void:
	_part_tools = _tools
	_tools = {}

func _part_end(nm: String) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	_commit_merged(n)
	_tools = _part_tools
	_part_tools = {}
	return n

func build(world) -> void:
	W = world
	name = "AtajoSopiss"
	level = 0.0
	transform = Transform3D.IDENTITY
	sop = W.get("sopiss")
	if sop == null or sop.part_front == null:
		push_warning("atajo_sopiss.gd: no Sopiss to go through")
		return
	for hd in MapData.houses:
		var hid := String(hd["id"])
		if hid == "tinf_c7" or hid == "tinf_c7b":
			var raw: Array = hd["pieces"][0]["ring"]
			var pr := PackedVector2Array()
			for i in range(0, raw.size(), 2):
				pr.append(Vector2(float(raw[i]), float(raw[i + 1])))
			if hid == "tinf_c7":
				c7_ring = pr
			else:
				c7b_ring = pr
	W.add_child(self)
	fin_a = sop.ring_pts[2]                      # (Sopiss's SE and NE: its avenue front)
	fin_b = sop.ring_pts[1]
	c7 = W.get("tinf_c7")
	fout_a = SALV_N
	fout_b = CORNER
	pass_h = PASS_H
	_lane()
	# Retain the S after the garage for steering only. The physical
	# lane, openings, furniture and paths on foot end where they did.
	_drive_path.assign(path)
	_drive_runs.assign(runs)
	var outward := (path[-1]-path[-3]).normalized()
	for pt in centre_line():
		if (pt-path[-1]).dot(outward)>0.25:
			_drive_runs.append(_drive_runs[-1]+pt.distance_to(_drive_path[-1]))
			_drive_path.append(pt)
	_sides()
	_floors_and_ceilings()
	_commit()
	shortcut = Atajo.make(W, "sopiss")
	shortcut.floors.append([sop.room, float(sop.floor_h)])      # (what is thrown about in the office comes down on its floor)
	_breaches()
	var l: Array = sides[0]
	var r: Array = sides[1]
	var n_ := path.size()
	# the gate hangs a little into the garage's opening, between its jambs (tinf_c7.gd), square to the front
	var ga: Vector2 = _in_from_front(l, GATE_IN)
	var gb: Vector2 = _in_from_front(r, GATE_IN)
	gate_out = shortcut.gate(ga, gb, (path[n_ - 1] - path[n_ - 3]).normalized())
	if c7 != null and float(c7.gar_sill) != 0.0:            # (on the garage's sill, not down on the road's level)
		var lift := float(c7.gar_sill) - (gate_out["root"] as Node3D).position.y
		(gate_out["root"] as Node3D).position.y += lift
		(gate_out["shape"] as CollisionShape3D).position.y += lift
	_garden()
	keep_mouths_free()
	_open_block_walls()

## the point on a side of the lane `d` metres in from tinf_c7's front (the side ends on it)
func _in_from_front(s: Array, d: float) -> Vector2:
	var e: Vector2 = s[s.size() - 1]
	var inn := _inward()
	for i in range(s.size() - 2, -1, -1):
		var q: Vector2 = s[i]
		var dq := (q - e).dot(inn)
		if dq >= d:
			var q2: Vector2 = s[i + 1]
			var d2 := (q2 - e).dot(inn)
			return q2.lerp(q, (d - d2) / maxf(dq - d2, 0.0001))
	return e + inn * d

## into tinf_c7 from its front to the Salvador
static func _inward() -> Vector2:
	var fd := (CORNER - SALV_N).normalized()
	return Vector2(fd.y, -fd.x)

## a floor or ceiling piece of the lane, cut where it would come out of the garage's opening: only what is `d` or more
## in from tinf_c7's front (the sill and the beam's underside are tinf_c7's)
func _in_garage(poly: PackedVector2Array, d: float) -> Array:
	var fd := (CORNER - SALV_N).normalized()
	var inn := _inward()
	var o := SALV_N + inn * d
	var half := PackedVector2Array([o - fd * 60.0, o + fd * 60.0, o + fd * 60.0 + inn * 80.0, o - fd * 60.0 + inn * 80.0])
	return Geometry2D.intersect_polygons(poly, half)

## The world's wall round every block (world.gd, from the map's outlines: one concave shape) runs along Sopiss's front
## and tinf_c7's: the shortcut's yard is inside the block, and the bake's cut only took the yard's back pieces. So
## here, where the lane crosses one of its stretches, that stretch loses the lane's width (the places' own solids
## stand either side). Only the shape is changed, not the map's outlines.
func _open_block_walls() -> void:
	var wb = W.get("body")
	if wb == null:
		return
	var want := 0
	for ring in MapData.outlines:
		want += (ring as PackedVector2Array).size() * 6
	var band_ := band(0.0)                       # (the lane's own width: the corner's pier by the gate keeps its wall)
	var box_ := Rect2(Vector2(60.0, 55.0), Vector2(60.0, 30.0))
	for cs in (wb as Node).get_children():
		if not (cs is CollisionShape3D) or not ((cs as CollisionShape3D).shape is ConcavePolygonShape3D):
			continue
		var shp := (cs as CollisionShape3D).shape as ConcavePolygonShape3D
		var f := shp.get_faces()
		if f.size() < 6 or f.size() % 6 != 0 or f.size() > want * 2 or absf(f[2].y - f[1].y - 24.0) > 0.01 or not f[0].is_equal_approx(f[3]):
			continue                              # (the ground's, or another: the blocks' wall is quads 24 m tall, from 4 m down)
		var out := PackedVector3Array()
		for i in range(0, f.size(), 6):
			var a := Vector2(f[i].x, f[i].z)
			var b := Vector2(f[i + 1].x, f[i + 1].z)
			var keep := true
			if box_.has_point(a) or box_.has_point(b):
				var cut := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), band_)
				if cut.size() > 0:
					keep = false
					walls_opened += 1
					opened_at.append([a, b])
					var d := (b - a).normalized()
					var lo := 1.0e9
					var hi := -1.0e9
					for piece: PackedVector2Array in cut:
						for q: Vector2 in piece:
							lo = minf(lo, (q - a).dot(d))
							hi = maxf(hi, (q - a).dot(d))
					for r: Vector2 in [Vector2(0.0, lo), Vector2(hi, a.distance_to(b))]:
						if r.y - r.x > 0.05:
							var p := a + d * r.x
							var q2 := a + d * r.y
							var hp := MapData.height(p)
							var hq := MapData.height(q2)
							var p0 := Vector3(p.x, hp - 4.0, p.y)
							var p1 := Vector3(p.x, hp + 20.0, p.y)
							var q0 := Vector3(q2.x, hq - 4.0, q2.y)
							var q1 := Vector3(q2.x, hq + 20.0, q2.y)
							out.append_array(PackedVector3Array([p0, q0, q1, p0, q1, p1]))
			if keep:
				for k in range(6):
					out.append(f[i + k])
		if walls_opened > 0:
			shp.set_faces(out)
		return

# ================= the sides =================
## what a stretch of the lane's side stands in: the office (no wall: the room is open), behind the stairs (a passage's
## wall to the ceiling), tinf_c7 (the garage's), tinf_c7b (its own back, built by tinf_c7.gd on its cut outline) or
## the yard (a yard's wall)
func _where(p: Vector2) -> String:
	if Geometry2D.is_point_in_polygon(p, sop.room) or _front_dist(p) < 0.6:
		return "oficina"                             # (the office, and its front's thickness: nothing of the lane's there)
	if Geometry2D.is_point_in_polygon(p, PackedVector2Array(sop.ring_pts)):
		return "portal"
	if c7_ring.size() > 2 and Geometry2D.is_point_in_polygon(p, c7_ring):
		return "cochera"
	if c7b_ring.size() > 2 and Geometry2D.is_point_in_polygon(p, c7b_ring):
		return "c7b"
	return "patio"

func _sides() -> void:
	for k in range(2):
		var pts: Array[Vector2] = []
		for p: Vector2 in sides[k]:
			pts.append(p)
		if k == 0:
			pts.reverse()                        # (walked so that obra's +z is away from the lane)
		var run := 0.0
		for i in range(1, pts.size()):
			var a := pts[i - 1]
			var b := pts[i]
			var seg := a.distance_to(b)
			if seg < 0.01:
				continue
			run += seg
			var dd := (b - a).normalized()
			var where := _where((a + b) / 2.0 + Vector2(-dd.y, dd.x) * 0.15)      # (just out of the lane, where the wall stands)
			if where == "oficina" or where == "c7b":
				continue
			face(a, b)
			var ga := MapData.height(a)
			var gb := MapData.height(b)
			var e := 0.004 * (1 if i % 2 == 0 else -1)
			var o := 0.012
			if where == "portal" or where == "cochera":
				var top: float = sop.ceil_h if where == "portal" else _c7_top()
				var fa := _floor_y(a)
				var fb := _floor_y(b)
				quad(Vector3(-o, fa - 0.3, e), Vector3(seg + o, fb - 0.3, e), Vector3(seg + o, top, e), Vector3(-o, top, e), "cal", Vector3(0, 0, -1))
				quad(Vector3(-o, fa - 0.1, e - 0.006), Vector3(seg + o, fb - 0.1, e - 0.006), Vector3(seg + o, fb + 0.55, e - 0.006), Vector3(-o, fa + 0.55, e - 0.006), "zocalo", Vector3(0, 0, -1))
			else:
				var key: String = ["cal", "ocre", "bloque_claro", "viejo", "rosa"][int(run / 6.0) % 5]
				quad(Vector3(-o, ga - 0.3, e), Vector3(seg + o, gb - 0.3, e), Vector3(seg + o, gb + YARD_H, e), Vector3(-o, ga + YARD_H, e), key, Vector3(0, 0, -1))
				quad(Vector3(seg, gb - 0.3, SIDE_T), Vector3(0, ga - 0.3, SIDE_T), Vector3(0, ga + YARD_H, SIDE_T), Vector3(seg, gb + YARD_H, SIDE_T), "bloque", Vector3(0, 0, 1))
				var cap := "albardilla" if key == "viejo" else "remate"
				quad(Vector3(0, ga + YARD_H + 0.05, e - 0.03), Vector3(seg, gb + YARD_H + 0.05, e - 0.03), Vector3(seg, gb + YARD_H + 0.05, SIDE_T + 0.03), Vector3(0, ga + YARD_H + 0.05, SIDE_T + 0.03), cap, Vector3.UP)
				quad(Vector3(0, ga + YARD_H, e - 0.03), Vector3(seg, gb + YARD_H, e - 0.03), Vector3(seg, gb + YARD_H + 0.05, e - 0.03), Vector3(0, ga + YARD_H + 0.05, e - 0.03), cap, Vector3(0, 0, -1))
				if key == "cal":
					quad(Vector3(-o, ga - 0.1, e - 0.006), Vector3(seg + o, gb - 0.1, e - 0.006), Vector3(seg + o, gb + 0.55, e - 0.006), Vector3(-o, ga + 0.55, e - 0.006), "zocalo", Vector3(0, 0, -1))
			home()
			walls += 1
			var d := (b - a) / seg
			var q := (a + b) / 2.0 + Vector2(-d.y, d.x) * (SIDE_T / 2.0)
			solid(Vector3(q.x, MapData.height(q) + 1.5, q.y), Vector3(seg + 0.06, 3.6, SIDE_T), atan2(-d.y, d.x))
	# the yard's doors and windows on its walls, one on each side
	for f: Array in [[0, 0.52, "puerta_verde"], [1, 0.6, "ventana_reja"], [1, 0.72, "macetas"]]:
		var pts2: Array = sides[int(f[0])]
		var i := int(pts2.size() * float(f[1]))
		var a: Vector2 = pts2[i]
		var b: Vector2 = pts2[mini(i + 4, pts2.size() - 1)]
		if _where((a + b) / 2.0) != "patio":
			continue
		if int(f[0]) == 0:
			face(b, a)
		else:
			face(a, b)
		_feature(String(f[2]), a.distance_to(b), MapData.height((a + b) / 2.0), YARD_H, -0.004)
		home()
		patios += 1

## how far a point is in from Sopiss's avenue front (its outside face)
func _front_dist(p: Vector2) -> float:
	var d := (fin_b - fin_a).normalized()
	var n := Vector2(-d.y, d.x)
	if (sop.room[0] - fin_a).dot(n) < 0.0:
		n = -n
	var s := (p - fin_a).dot(d)
	if s < -1.0 or s > fin_a.distance_to(fin_b) + 1.0:
		return 99.0
	return absf((p - fin_a).dot(n))

## how far past the office's back wall a point is, of the way to the corner P3 (0 at the wall, 1 at the corner)
func _past_back(p: Vector2) -> float:
	var a: Vector2 = sop.back_a
	var b: Vector2 = sop.back_b
	if a.distance_to(b) < 0.5:
		return 0.0
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	var p3: Vector2 = sop.ring_pts[6]
	if (p3 - a).dot(n) < 0.0:
		n = -n
	return (p - a).dot(n) / maxf((p3 - a).dot(n), 0.1)

## the lane's floor there: the office's, sloping down behind the stairs to the yard, the ground's after
func _floor_y(p: Vector2) -> float:
	var where := _where(p)
	var fl: float = sop.floor_h
	if where == "oficina":
		return fl
	if where == "portal":
		var p3: Vector2 = sop.ring_pts[6]
		return lerpf(fl, MapData.height(p3 + (p3 - (sop.back_a + sop.back_b) / 2.0).normalized() * 0.5) + 0.02, clampf(_past_back(p), 0.0, 1.0))
	return MapData.height(p)

## the passage's ceiling under tinf_c7
func _c7_top() -> float:
	if c7 != null:
		return float(c7.level) + PASS_H
	return MapData.height(path[path.size() - 1]) + PASS_H

# ================= floors, ceilings, the solids under the wheels =================
func _floors_and_ceilings() -> void:
	var fl: float = sop.floor_h
	var ends: Array = []
	for i in range(path.size()):
		var tg := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var lft := Vector2(tg.y, -tg.x)
		var h: float = halves[i] + 0.2
		ends.append([path[i] + lft * h, path[i] - lft * h])
	for i in range(1, ends.size()):
		var mid := (path[i] + path[i - 1]) / 2.0
		var where := _where(mid)
		if where == "oficina":
			continue                                     # (the office's own floor)
		var a: Vector2 = ends[i - 1][0]
		var b: Vector2 = ends[i][0]
		var c: Vector2 = ends[i][1]
		var d: Vector2 = ends[i - 1][1]
		var key := "hormigon" if where != "patio" else ("suelo_a" if int(runs[i] / 9.0) % 2 == 0 else "suelo_c")
		var ya := _floor_y(path[i - 1]) + 0.035
		var yb := _floor_y(path[i]) + 0.035
		var top: float = sop.ceil_h if where == "portal" else _c7_top()
		var roofed := where == "portal" or where == "cochera"
		var inn := _inward()
		var near_out := minf(minf((a - SALV_N).dot(inn), (b - SALV_N).dot(inn)), minf((c - SALV_N).dot(inn), (d - SALV_N).dot(inn))) < REV_IN and runs[i] > runs[runs.size() - 1] - 4.0
		if near_out:
			# (its last pieces end in the garage's opening, square to the front, not out over the pavement)
			for piece: PackedVector2Array in _in_garage(PackedVector2Array([a, b, c, d]), REV_IN):
				var fst := _tool(key)
				var tst := _tool("techo")
				for k in range(1, piece.size() - 1):
					var tri: Array = [piece[0], piece[k], piece[k + 1]]
					var fv: Array = []
					var tv: Array = []
					for q: Vector2 in tri:
						fv.append(Vector3(q.x, _floor_y(q) + 0.035, q.y))
						tv.append(Vector3(q.x, top, q.y))
					_tri(fst, fv[0], fv[1], fv[2], Vector3.UP)
					if roofed:
						_tri(tst, tv[0], tv[2], tv[1], Vector3.DOWN)
			continue
		quad(Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3(c.x, yb, c.y), Vector3(d.x, ya, d.y), key, Vector3.UP)
		if roofed:
			quad(Vector3(d.x, top, d.y), Vector3(c.x, top, c.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y), "cal" if where == "portal" else "techo", Vector3.DOWN)
	# over the garage's opening, inside: the wall's face from the beam up to the passage's ceiling
	if c7 != null and float(c7.gar_top) > 0.0:
		var fd := (CORNER - SALV_N).normalized()
		var inn2 := _inward()
		var span: Vector2 = c7.gate_span
		var h0: Vector2 = SALV_N + fd * (span.x - 0.05) + inn2 * (REV_IN - 0.004)
		var h1: Vector2 = SALV_N + fd * (span.y + 0.05) + inn2 * (REV_IN - 0.004)
		var y0 := float(c7.gar_top) + 0.16
		var y1 := _c7_top() - 0.004
		quad(Vector3(h0.x, y0, h0.y), Vector3(h1.x, y0, h1.y), Vector3(h1.x, y1, h1.y), Vector3(h0.x, y1, h0.y), "cal", Vector3(inn2.x, 0.0, inn2.y))
	# under the wheels: the office's floor (inside, out of reach while the front stands), the slope behind the stairs
	var parts := Geometry2D.decompose_polygon_in_convex(sop.room)
	for part in parts:
		var v: Array = []
		for q: Vector2 in part:
			v.append(Vector3(q.x, fl - 0.4, q.y))
			v.append(Vector3(q.x, fl, q.y))
		_hull(v)
	var west: Array = []
	for i in range(path.size()):
		var f := _past_back(path[i])
		if f >= -0.05 and f <= 1.15 and _where(path[i]) != "oficina":
			west.append(i)
	if west.size() >= 2:
		var v2: Array = []
		for i: int in [west[0], west[west.size() - 1]]:
			var tg := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
			var lft := Vector2(tg.y, -tg.x)
			for sgn: float in [-1.0, 1.0]:
				var q: Vector2 = path[i] + lft * (halves[i] + 0.1) * sgn
				v2.append(Vector3(q.x, _floor_y(path[i]), q.y))
				v2.append(Vector3(q.x, _floor_y(path[i]) - 0.6, q.y))
		_hull(v2)

# ================= what breaks =================
func _breaches() -> void:
	var s = shortcut
	var into := (path[2] - path[0]).normalized()
	# the front to the avenue: the window, the panel and the door, from mouth_span.x to .y along it from SE
	var dn: Vector2 = (fin_b - fin_a).normalized()
	var fa: Vector2 = fin_a + dn * float(sop.mouth_span.x)
	var fb: Vector2 = fin_a + dn * float(sop.mouth_span.y)
	var out := -into
	# what is left: the rubble ramp up to the office's floor, a few shards, the tape
	_part_begin()
	var g0 := MapData.height((fa + fb) / 2.0 + out * 1.6)
	var fl: float = sop.floor_h
	var a_out := fa + out * 1.5
	var b_out := fb + out * 1.5
	quad(Vector3(a_out.x, g0 + 0.02, a_out.y), Vector3(b_out.x, g0 + 0.02, b_out.y), Vector3(fb.x, fl + 0.01, fb.y), Vector3(fa.x, fl + 0.01, fa.y), "cascote", Vector3.UP)
	var a_in := fa + into * 0.36
	var b_in := fb + into * 0.36
	quad(Vector3(fa.x, fl + 0.01, fa.y), Vector3(fb.x, fl + 0.01, fb.y), Vector3(b_in.x, fl + 0.01, b_in.y), Vector3(a_in.x, fl + 0.01, a_in.y), "cascote", Vector3.UP)
	var chance := RandomNumberGenerator.new()      # (a fixed seed: the same build every time)
	chance.seed = 5407
	for k in range(9):
		var p := fa.lerp(fb, chance.randf_range(0.05, 0.95)) + into * chance.randf_range(-0.2, 1.8)
		cbox(Vector3(p.x, fl + 0.02, p.y), Vector3(chance.randf_range(0.1, 0.3), 0.012, chance.randf_range(0.1, 0.25)), 0x9fc4cc)
	var bent := fa.lerp(fb, 0.62) + into * 0.4
	tbox(Transform3D(Basis(Vector3(dn.x, 0, dn.y), 0.5) * Basis.from_scale(Vector3(0.09, 2.2, 0.09)), Vector3(bent.x, fl + 0.9, bent.y)), 0x5a3b28)
	var tape := _tape(fa + out * 0.12, fb + out * 0.12, g0)
	var left_front := _part_end("sopiss_hueco")
	# the ramp under the wheels, up from the pavement to the office's floor
	var ramp := CollisionShape3D.new()
	var rs := ConvexPolygonShape3D.new()
	var rv := PackedVector3Array()
	for q: Vector2 in [a_out, b_out]:
		rv.append(Vector3(q.x, g0 - 0.05, q.y))
		rv.append(Vector3(q.x, g0 - 0.3, q.y))
	for q: Vector2 in [fa + into * 0.4, fb + into * 0.4]:
		rv.append(Vector3(q.x, fl, q.y))
		rv.append(Vector3(q.x, fl - 0.45, q.y))
	rs.points = rv
	ramp.shape = rs
	s._body.add_child(ramp)
	front = s.breach(fa, fb, into, {"kind": "escaparate", "mouth": true, "in_speed": SHOP_SPEED, "out_speed": Atajo.SMASH,
		"tall": 3.4, "deep": 0.4, "whole": [sop.part_front], "left": [left_front], "extra": [ramp, tape], "bits": "vidrio",
		"heat": SHOP_HEAT, "on_break": _front_broke, "on_mend": _front_mended, "bump": _front_bumped})
	# the office's back wall, and the walls behind the stairs
	if sop.back_span.y > sop.back_span.x:
		var ba: Vector2 = sop.back_a
		var bb: Vector2 = sop.back_b
		var bd := (bb - ba).normalized()
		var h0: Vector2 = ba + bd * float(sop.back_span.x)
		var h1: Vector2 = ba + bd * float(sop.back_span.y)
		_part_begin()
		_heap(h0.lerp(h1, 0.5) + into * 0.8, h0.distance_to(h1) * 0.8, fl, [0xebe7dc, 0xd8d2c4, 0xa8563a])
		var left_back := _part_end("sopiss_fondo_roto")
		back_wall = s.breach(h0, h1, into, {"kind": "muro", "in_speed": Atajo.SMASH, "out_speed": Atajo.SMASH, "tall": 3.0,
			"whole": sop.part_back, "left": [left_back], "bits": "yeso"})
	var wa: Vector2 = sop.west_a
	var wb: Vector2 = sop.west_b
	if wa.distance_to(wb) > 1.0:
		var wd := (wb - wa).normalized()
		var wn := Vector2(-wd.y, wd.x)
		if wn.dot(into) < 0.0:
			wn = -wn
		_part_begin()
		_heap(wa.lerp(wb, 0.5) + wn * 1.2, wa.distance_to(wb) * 0.7, MapData.height(wa.lerp(wb, 0.5) + wn * 1.2), [0xa8563a, 0x8a4a32, 0xc9b9a0, 0x9a948a])
		var tape_w := _tape(wa + wn * 0.15, wb + wn * 0.15, MapData.height(wa.lerp(wb, 0.5)))     # (nobody on foot gets in by the back either)
		var left_west := _part_end("sopiss_medianera_rota")
		west_wall = s.breach(wa, wb, wn, {"kind": "muro", "in_speed": Atajo.SMASH, "out_speed": Atajo.SMASH, "tall": 3.4,
			"whole": sop.part_west, "left": [left_west] + sop.left_west, "extra": [tape_w], "bits": "ladrillo"})

## a red and white tape across a hole from a to b (two of them, on the ground g), and what stops walkers there (layer
## 16, as the street's furniture: cars go through it): the shape, off until the hole is made
func _tape(a: Vector2, b: Vector2, g: float) -> CollisionShape3D:
	var d := (b - a).normalized()
	var tl := a.distance_to(b)
	for y: float in [0.85, 1.25]:
		var nseg := maxi(1, int(tl / 0.3))
		for k in range(nseg):
			var p0 := a + d * (k * tl / nseg)
			var p1 := a + d * ((k + 1) * tl / nseg)
			var m := (p0 + p1) / 2.0
			tbox(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis.from_scale(Vector3(tl / nseg, 0.07, 0.006)), Vector3(m.x, g + y + float(k % 3) * 0.004, m.y)), 0xd8281e if k % 2 == 0 else 0xf2f2ee)
	for q: Vector2 in [a, b]:                        # (tied to a stick at each end)
		tbox(Transform3D(Basis.from_scale(Vector3(0.04, 1.4, 0.04)), Vector3(q.x, g + 0.7, q.y)), 0x8a8a86)
	if _tape_body == null:
		_tape_body = StaticBody3D.new()
		_tape_body.collision_layer = 16
		_tape_body.collision_mask = 0
		add_child(_tape_body)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(tl + 0.2, 2.0, 0.3)
	cs.shape = bs
	var n := Vector2(-d.y, d.x)
	cs.transform = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3((a.x + b.x) / 2.0, g + 1.0, (a.y + b.y) / 2.0))
	_tape_body.add_child(cs)
	return cs

## a heap of rubble on the floor: a low slope of `keys` lumps round `at`, `w` across, on `y`
func _heap(at: Vector2, w: float, y: float, keys: Array) -> void:
	var chance := RandomNumberGenerator.new()      # (a fixed seed from where it lies: the same heap every time)
	chance.seed = 6200 + int(absf(at.x) * 131.0 + absf(at.y) * 17.0)
	for k in range(26):
		var p := at + Vector2(chance.randf_range(-w / 2.0, w / 2.0), chance.randf_range(-0.9, 0.9))
		var s3 := Vector3(chance.randf_range(0.12, 0.32), chance.randf_range(0.06, 0.16), chance.randf_range(0.1, 0.24))
		tbox(Transform3D(Basis(Vector3.UP, chance.randf() * TAU) * Basis.from_scale(s3), Vector3(p.x, y + s3.y / 2.0, p.y)), keys[k % keys.size()])

func _front_broke(c) -> void:
	sop.smashed = true
	cracked = false
	if sop.crack != null:
		sop.crack.visible = false
	sop.hang(true)
	alarm_t = 12.0
	var g = shortcut.game
	if g != null and g.get("stats") != null:
		g.stats["sopiss_siniestro"] = int(g.day_n)
		g.stats["sopiss_siniestros"] = int(g.stats.get("sopiss_siniestros", 0)) + 1
	# the papers: a cloud of them, coming down slowly
	var v3: Vector3 = c.linear_velocity
	var fwd := Vector3(v3.x, 0, v3.z).normalized()
	var mid: Vector2 = (front["mid"] as Vector2) + (path[2] - path[0]).normalized() * 3.5
	shortcut.burst(Vector3(mid.x, sop.floor_h + 1.4, mid.y), Vector3(fwd.z, 0, -fwd.x), 3.0, 1.2, fwd, 24, [0xf6f4ee, 0xf4f2ea, 0xe8eef6, 0xf8e8ec], Vector2(0.2, 0.3), 0.003, 2.6, 2.8)

func _front_mended() -> void:
	sop.smashed = false
	sop.hang(false)
	cracked = false
	if sop.crack != null:
		sop.crack.visible = false
	sop.update_sticker()

func _front_bumped(_c, _speed: float) -> void:
	bumps += 1
	alarm_t = maxf(alarm_t, 8.0)
	if not cracked and sop.crack != null:
		cracked = true
		sop.crack.visible = true
		Sfx.noise(0.15, -6.0)

# ================= the yard's things =================
func _garden() -> void:
	var s = shortcut
	for t in sop.lane_things:
		s.adopt(t[0], t[1], float(t[2]))
	# where the yard is along the lane
	var y0 := -1.0
	var y1 := -1.0
	for i in range(path.size()):
		if _where(path[i]) == "patio":
			if y0 < 0.0:
				y0 = runs[i]
			y1 = runs[i]
	if y0 < 0.0:
		return
	# two washing lines across it, wall to wall
	for f: float in [0.3, 0.72]:
		var w: Array = _at(lerpf(y0, y1, f))
		var p: Vector2 = w[0]
		var lf: Vector2 = w[1]
		s.tendedero(p + lf * (HALF - 0.05), p - lf * (HALF - 0.05), 2.0)
	# pots and buckets along its walls, a table and two chairs by the old house's yard
	var k := 0
	for f: float in [0.12, 0.2, 0.45, 0.58, 0.85, 0.93]:
		var w2: Array = _at(lerpf(y0, y1, f))
		var by: Vector2 = (w2[0] as Vector2) + (w2[1] as Vector2) * (HALF - 0.4) * (1.0 if k % 2 == 0 else -1.0)
		if k % 3 == 1:
			s.cubo(by, k == 4)
		else:
			s.maceta(by)
		k += 1
	var wt: Array = _at(lerpf(y0, y1, 0.8))
	var tp: Vector2 = (wt[0] as Vector2) + (wt[1] as Vector2) * 0.6
	s.mesa(tp, 0.3)
	s.silla(tp + (wt[2] as Vector2) * 0.75, 1.2)
	s.silla(tp - (wt[2] as Vector2) * 0.75, -1.9, true)

# ================= while it plays =================
# The player follows the same centre line the builders cut through the
# walls. No new solids in the office, no change to walking or traffic.
func guide(car, dt: float, steer := 0.0) -> void:
	if path.size() < 3 or car.freeze or car.flipped():
		return
	var p: Vector2 = car.p
	var frame := Engine.get_physics_frames()
	# Only carry a car already leaving the yard around the church.
	# Crossing the street, swapping cars or pulling the handbrake releases it.
	var leaving: bool = car.get_instance_id() == _leaving_id and frame == _leaving_frame + 1
	var line := _drive_path if leaving else path
	var distances := _drive_runs if leaving else runs
	if p.distance_squared_to(path[0]) > (distances[-1]+4.0)**2:
		return
	var v: Vector2 = car.vel
	var speed := v.length()
	if speed < 0.6:
		return
	var nearest := 0
	var best := INF
	for i in line.size():
		var d := line[i].distance_squared_to(p)
		if d < best:
			best = d
			nearest = i
	var tangent := (line[mini(nearest+1,line.size()-1)]-line[maxi(nearest-1,0)]).normalized()
	var along := v.dot(tangent)
	if absf(along) < speed*0.68:
		return
	var travel := signf(along)
	var delta := p-line[nearest]
	var run := distances[nearest]+delta.dot(tangent)
	var side := delta.dot(tangent.orthogonal())
	if absf(side) > halves[mini(nearest,halves.size()-1)] or run < -3.2 or run > distances[-1]+3.2:
		return
	if run < 0 and travel > 0 and not front.broken and speed <= SHOP_SPEED:
		return
	if absf(car.global_position.y-_floor_y(line[nearest])) > 1.3:
		return
	var strength := 1.0
	if travel > 0:
		if run > runs[-1]-5.0 and (leaving or run < runs[-1]):
			if run > runs[-1]+2.5:
				strength = smoothstep(2.0,10.0,_drive_runs[-1]-run) * (1.0-smoothstep(0.15,0.8,absf(steer)))
				if strength <= 0.0: return
			_leaving_id = car.get_instance_id()
			_leaving_frame = frame
		elif run >= runs[-1]:
			return
	else:
		strength = smoothstep(-2.8,-0.6,run)
		if strength <= 0.0: return
	var aim := tangent*travel - tangent.orthogonal()*clampf(side*0.38,-0.48,0.48)
	var correction := clampf(v.angle_to(aim)*(1-exp(-18.0*dt))*strength,-1.9/speed,1.9/speed)
	# Leave wheel and suspension impulses intact.
	var change := v.rotated(correction)-v
	car.apply_central_impulse(Vector3(change.x,0,change.y) * car.mass)
	var heading := Vector2(sin(car.h),cos(car.h))
	if heading.dot(v)<0: heading = -heading
	var yaw := -heading.angle_to(aim)
	var spin: float = car.angular_velocity.y
	var inv: float = car.get_inverse_inertia_tensor().y.y
	if inv > 0.0:
		var turn := (clampf(yaw*9.0,-2.8,2.8)-spin)*strength*(1-exp(-15.0*dt))
		car.apply_torque_impulse(Vector3.UP * (turn/inv))

func _physics_process(dt: float) -> void:
	_clock2 += dt
	if shortcut == null or front.is_empty():
		return
	var g = shortcut.game
	if g == null or not is_instance_valid(g) or g.get("cars") == null:
		return
	if alarm_t > 0.0:
		alarm_t -= dt
		if int(alarm_t * 4.0) != int((alarm_t + dt) * 4.0) and int(alarm_t * 4.0) % 2 == 0:
			Sfx.beep(1240.0, 0.11, 1, -18.0)
	if front["broken"]:
		return
	# a car coming hard at the front: the people inside hear it (Sistemas's sopiss_gente.gd jumps them out of the way)
	if _clock2 - warned_t < 3.0:
		return
	var mid: Vector2 = front["mid"]
	var into: Vector2 = front["n"]
	for c in g.cars:
		if c == null or not is_instance_valid(c) or not c.is_inside_tree():
			continue
		var cp: Vector2 = c.p
		var rel := mid - cp
		if rel.length_squared() > 324.0 or rel.dot(into) < 0.0:
			continue
		var v3: Vector3 = c.linear_velocity
		var v := Vector2(v3.x, v3.z)
		if v.length() < SHOP_SPEED * 0.8 or v.normalized().dot(rel.normalized()) < 0.8:
			continue
		warned_t = _clock2
		coming += 1
		sop.crash_coming.emit(cp)
		return
