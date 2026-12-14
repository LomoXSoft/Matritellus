extends Node
## Getting on a bus and getting off it, as a little film (the user, 12 Dec 2026: «Esto es para todo el juego, necesitamos
## una escena cinemática de pocos segundos tanto de subida como de bajada del autobús, tanto para parada como estación
## donde aparece un autobús en el horizonte, se para delante del jugador, el jugador se sube y el autobús arranca y
## vuelve al horizonte. Que se pueda saltar si ya se ha visto»).
##
## One coach (the station's model, with the door autobuses.gd gave it) and four scenes: getting on and getting off, at a
## stop and at the station. Every one is the same film: the coach comes from far along the street, pulls up with its
## door before you, the door slides open, you get on (or off), it shuts, and the coach drives away down the street.
##   - At a stop the street is the one the stop stands by, and the coach keeps to the side whose kerb its door is on:
##     the way it comes from and the way it goes are read from the map's streets, the straightest way on at each corner.
##   - At the station it comes along the lane behind the bays, swings nose first into the empty one (autobuses.gd
##     _bay_of), and to go it backs out the way it came in and drives on along the lane.
## Whoever asks (autobuses.gd for the town's trips, viaje.gd for the other towns') says where and what happens after.
## The shots are escenas.gd's (the black bars, hands off). While the coach is on the street the town's cars see it
## (traffic.extra) and wait behind it.
##
## Skipping: only a scene of a kind already seen to its end can be skipped, with the action key (a word on the screen
## says so). What has been seen is kept apart from the saved games (user://bus_visto.json): a visit to another town
## takes nothing of its own back to the save, and it is the player who has seen it, not the game's character.

const Parts = preload("res://scripts/parts.gd")
const MenuS = preload("res://scripts/menu.gd")
const BUS := "res://assets/estacion/bus.glb"       # (estacion.gd's coaches: 8.2 m long, 2.34 wide)
const BUS_S := 0.052
const WIDE := 45.0 * BUS_S
const AXLE_F := 39.5 * BUS_S          # its axles, from its middle
const AXLE_B := 48.0 * BUS_S
const DOOR_Z := 3.34                  # the door's middle, from the coach's middle forwards
const DOOR_W := 0.9
const DOOR_H := 1.9
const T_IN := 3.0                     # seconds: coming in,
const T_OPEN := 0.4                   # the door,
const T_WALK := 1.3                   # you up its step or down it,
const T_SHUT := 0.3
const T_BACK := 1.4                   # backing out of the bay (the station),
const T_OUT := 2.4                    # and away
const FAR_IN := 42.0                  # metres of street it comes along,
const FAR_OUT := 38.0                 # and goes
const TURN := 1.35                    # the sharpest corner it takes on its way (radians)
const SEEN := "user://bus_visto.json"
const LANE_OFF := 1.2                 # the station: how far from the lane's middle it keeps, off the tails of the coaches in their bays

class Coach extends Node3D:           # (what traffic.gd reads of a car it must not run into)
	var h := 0.0
	var spec := {"wid": 2.34}
	var off := 2.4
	var vel := Vector2.ZERO

static var quick := 1.0               # (the self-tests: the scenes this many times faster)
static var store := SEEN              # (the self-tests: a file of their own,
static var keep := false              #  read and written even in a test)
static var _seen := {}
static var _read := false

var G
var on := false                       # a scene is playing
var kind := ""                        # "sube_parada", "baja_parada", "sube_estacion", "baja_estacion"
var t := 0.0
var door := 0.0                       # 0 shut .. 1 open
var coach: Coach = null
var can_skip := false
var skipped := false                  # the last scene was cut short (the self-test)
var played := 0                       # how many scenes this one has started (the self-test)
var _leaf: Node3D
var _r := {}                          # the route: in, stop, from, back, out, out_from, out_to, f, k, door, stand, h, station
var _cin := PackedFloat32Array()
var _cout := PackedFloat32Array()
var _done = null
var _getting_on := true
var _walked := false
var _ending := false
var _away := false                    # the scene over, the coach still driving off (after getting off)
var _away_s := 0.0
var _away_v := 0.0
var _hint: RichTextLabel = null
var _noise := false
var _hid: Array = []                  # the cars in its way, out of the film until it has gone: [car, where it was]

## the game's one (made the first time it is asked for)
static func of(game):
	var n = game.get_node_or_null("BusEscena")
	if n == null:
		n = (load("res://scripts/bus_escena.gd") as Script).new()
		n.name = "BusEscena"
		n.G = game
		game.add_child(n)
	return n

# ---------------- what has been seen ----------------
static func seen(k: String) -> bool:
	if not _read:
		_read = true
		if (keep or not Settings.testing) and FileAccess.file_exists(store):
			var d = JSON.parse_string(FileAccess.get_file_as_string(store))
			if d is Dictionary:
				_seen = d
	return bool(_seen.get(k, false))

static func mark(k: String) -> void:
	if seen(k):
		return
	_seen[k] = true
	if Settings.testing and not keep:
		return
	var f := FileAccess.open(store, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_seen))

# ---------------- the route ----------------
## the nearest street for cars to `p`, no farther than `reach` (null: none)
func _road_near(p: Vector2, reach: float):
	var best = null
	var bd := reach * reach
	for s in MapData.segs:
		if int(s.road["k"]) == 2 or String(s.road["h"]).begins_with("motorway"):      # (not a footpath, nor the Autovía)
			continue
		var d: float = (MapData.seg_point(s, p) as Vector2).distance_squared_to(p)
		if d < bd:
			bd = d
			best = s
	return best

## along the streets from `from` on `seg`, the way `dirn`, `far` metres: the straightest way on at each corner, and no
## farther than where the only ways on turn back. `_hws`: half the asphalt of the stretch that leads to each point.
var _hws := PackedFloat32Array()
func _walk(seg, from: Vector2, dirn: Vector2, far: float) -> PackedVector2Array:
	var pts := PackedVector2Array([from])
	var hw_now: float = MapData.fitted_hw(seg)
	_hws = PackedFloat32Array([hw_now])
	var cur: int = seg.nb if (seg.b - seg.a).dot(dirn) > 0.0 else seg.na
	var prev: int = seg.na if cur == seg.nb else seg.nb
	var left := far
	var been := {prev: true}
	var last := from
	var way := dirn
	while left > 0.0 and not been.has(cur):
		been[cur] = true
		var q: Vector2 = MapData.nodes[cur]
		var step := last.distance_to(q)
		if step >= left:
			pts.append(last + (q - last) / maxf(step, 0.001) * left)
			_hws.append(hw_now)
			return pts
		if step > 0.05:
			pts.append(q)
			_hws.append(hw_now)
			way = (q - last) / step
		left -= step
		last = q
		var best := -1
		var best_dot := cos(TURN)
		var adj: Array = MapData._adj[cur]
		for i in range(0, adj.size(), 2):
			var nb := int(adj[i])
			if nb == prev or been.has(nb):
				continue
			var s2 = MapData.seg_between(cur, nb)
			if s2 == null or int(s2.road["k"]) == 2 or String(s2.road["h"]).begins_with("motorway"):
				continue
			var dd: float = ((MapData.nodes[nb] as Vector2) - q).normalized().dot(way)
			if dd > best_dot:
				best_dot = dd
				best = nb
		if best < 0:
			break
		hw_now = MapData.fitted_hw(MapData.seg_between(cur, best))
		prev = cur
		cur = best
	if pts.size() < 2:
		pts.append(from + dirn * minf(far, 10.0))
		_hws.append(hw_now)
	return pts

## a line of points moved `lat` to its right (the kerb's side of who drives along it), and no more than each
## stretch's own asphalt lets a coach (`hws`: half of it, by the point)
func _shift(pts: PackedVector2Array, lat: float, hws: PackedFloat32Array) -> PackedVector2Array:
	if absf(lat) < 0.01 or pts.size() < 2:
		return pts
	var out := PackedVector2Array()
	for i in range(pts.size()):
		var d0: Vector2 = (pts[i] - pts[i - 1]).normalized() if i > 0 else (pts[1] - pts[0]).normalized()
		var d1: Vector2 = (pts[i + 1] - pts[i]).normalized() if i < pts.size() - 1 else d0
		var n0 := Vector2(-d0.y, d0.x)
		var m: Vector2 = n0 + Vector2(-d1.y, d1.x)
		m = m.normalized() if m.length() > 0.01 else n0
		var room: float = minf(hws[i], hws[mini(i + 1, hws.size() - 1)]) - 0.35 - WIDE / 2.0
		out.append(pts[i] + m * clampf(room, 0.0, lat) / maxf(m.dot(n0), 0.5))
	return out

func _cum(pts: PackedVector2Array) -> PackedFloat32Array:
	var c := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		c.append(c[i - 1] + pts[i - 1].distance_to(pts[i]))
	return c

## the point `s` metres along a line (straight on past either end)
func _at(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var n := pts.size()
	if s <= 0.0:
		return pts[0] + (pts[0] - pts[1]).normalized() * -s
	if s >= cum[n - 1]:
		return pts[n - 1] + (pts[n - 1] - pts[n - 2]).normalized() * (s - cum[n - 1])
	var i := 1
	while i < n - 1 and cum[i] < s:
		i += 1
	return pts[i - 1].lerp(pts[i], (s - cum[i - 1]) / maxf(cum[i] - cum[i - 1], 0.001))

## the coach's way past a stop. Where the map has no street by it: in a zone out of town (the cemetery's), along the
## zone's one road, built by hand (zonas.gd); anywhere else, in a straight line before you, the way you face (`h`).
func route_stop(stand: Vector2, h: float) -> Dictionary:
	var seg = _road_near(stand, 14.0)
	var rp: Vector2 = MapData.seg_point(seg, stand) if seg != null else stand
	var side: Vector2 = stand - rp
	if seg == null or side.length() < 0.4 or (seg.b - seg.a).length() < 0.5:
		var z = G.zonas.zone_at(stand) if G != null and G.get("zonas") != null and G.zonas != null else null
		if z != null and z.has("road_from") and z.has("road_to") and z.has("road_hw"):
			var rz: Vector2 = Geometry2D.get_closest_point_to_segment(stand, z["road_from"], z["road_to"])
			var sz: Vector2 = stand - rz
			if sz.length() > 0.4 and sz.length() < 30.0:
				var fz: Vector2 = ((z["road_to"] as Vector2) - (z["road_from"] as Vector2)).normalized()
				if Vector2(-fz.y, fz.x).dot(sz) < 0.0:      # (its door on its right: the stop on that side)
					fz = -fz
				var kz := Vector2(-fz.y, fz.x)
				var p0: Vector2 = rz + kz * clampf(float(z["road_hw"]) - 0.35 - WIDE / 2.0, 0.0, maxf(sz.length() - WIDE / 2.0 - 0.5, 0.0))      # (by the edge of its asphalt)
				var lz := PackedVector2Array([p0 - fz * (FAR_IN + DOOR_Z), p0 + fz * FAR_OUT])
				return {"in": lz, "out": lz, "stop": FAR_IN, "from": 0.0, "back": -1.0, "out_from": FAR_IN, "out_to": FAR_IN + DOOR_Z + FAR_OUT - AXLE_F,
					"f": fz, "k": kz, "door": p0 + kz * (WIDE / 2.0), "stand": stand, "h": h, "station": false, "zone": true}
		var o := Vector2(sin(h), cos(h))
		var f0 := Vector2(-o.y, o.x)             # (its door on its right: towards you)
		var mid0: Vector2 = stand + o * (1.3 + WIDE / 2.0) - f0 * DOOR_Z
		var line0 := PackedVector2Array([mid0 - f0 * FAR_IN, mid0 + f0 * FAR_OUT])
		return {"in": line0, "out": line0, "stop": FAR_IN, "from": 0.0, "back": -1.0, "out_from": FAR_IN, "out_to": FAR_IN + FAR_OUT - AXLE_F,
			"f": f0, "k": -o, "door": stand + o * 1.3, "stand": stand, "h": h, "station": false, "free": true}
	var f: Vector2 = (seg.b - seg.a).normalized()
	if Vector2(-f.y, f.x).dot(side) < 0.0:       # (its door is on its right: the stop on that side)
		f = -f
	var k := Vector2(-f.y, f.x)
	var hw: float = MapData.fitted_hw(seg)
	var lat: float = clampf(hw - 0.35 - WIDE / 2.0, 0.0, maxf(side.length() - WIDE / 2.0 - 0.5, 0.0))      # (by the kerb, and not over where you wait)
	var back: PackedVector2Array = _walk(seg, rp, -f, FAR_IN + 8.0)
	var hws: PackedFloat32Array = _hws.duplicate()      # (of the stretch that leads to each point: turned round, of the one that leaves it)
	back.reverse()
	hws.reverse()
	var fwd: PackedVector2Array = _walk(seg, rp, f, FAR_OUT + 8.0)
	var at_i := back.size() - 1
	for i in range(1, fwd.size()):
		back.append(fwd[i])
		hws.append(_hws[i])
	var line: PackedVector2Array = _shift(back, lat, hws)
	var cum := _cum(line)
	var stop: float = cum[at_i] - DOOR_Z          # (its middle, with its door before you)
	var mid: Vector2 = _at(line, cum, stop)
	return {"in": line, "out": line, "stop": stop, "from": maxf(stop - FAR_IN, minf(stop, AXLE_B)), "back": -1.0,
		"out_from": stop, "out_to": maxf(minf(stop + FAR_OUT, cum[cum.size() - 1] - AXLE_F), stop + 6.0),
		"f": f, "k": k, "door": mid + f * DOOR_Z + k * (WIDE / 2.0), "stand": stand, "h": h, "station": false}

## the coach's way into the station's empty bay and out of it: {} with no station, or not restored
func route_station() -> Dictionary:
	var A = G.get("autobuses")
	var es = A.station() if A != null else null
	if es == null or not bool(es.get("restored")) or not es.has_method("map_at"):
		return {}
	var bay: Dictionary = A._bay_of(es)
	var d: Vector2 = bay["d"]
	var n: Vector2 = bay["n"]
	var mf: Vector2 = bay["mid"]
	var mid: Vector2 = es.map_at(mf.x, mf.y)
	var f: Vector2 = ((es.map_at(mf.x + d.x, mf.y + d.y) as Vector2) - mid).normalized()
	var k := Vector2(-f.y, f.x)
	var door_f: Vector2 = mf + d * DOOR_Z - n * (float(bay["wide"]) / 2.0)
	var wait_f: Vector2 = door_f - n * 1.7 - d * 0.6
	var stand: Vector2 = es.map_at(wait_f.x, wait_f.y)
	var door: Vector2 = es.map_at(door_f.x, door_f.y)
	var out_of: Vector2 = (stand - door).normalized()
	var line := PackedVector2Array()
	var out := PackedVector2Array()
	var back := -1.0
	var seg = _road_near(mid - f * 5.5, 14.0)     # (the lane behind the bays)
	if seg != null:
		var u: Vector2 = (seg.b - seg.a).normalized()
		if u.dot(f) < 0.0:                       # (the bays are slanted to who comes this way)
			u = -u
		# (the coaches in their bays are 8.2 m long and the lane's middle runs 4.9 m behind the bays': their tails reach
		#  to 0.8 m from it. Ours keeps to the far side of the lane.)
		var off: Vector2 = -(f - u * f.dot(u)).normalized() * LANE_OFF
		var x = Geometry2D.line_intersects_line(mid, f, (seg.a as Vector2) + off, u)      # where the bay's line meets its line along the lane
		var turn: Vector2 = x if x is Vector2 and (x as Vector2).distance_to(mid) < 16.0 else (MapData.seg_point(seg, mid - f * 6.0) as Vector2) + off
		var on_lane: Vector2 = MapData.seg_point(seg, turn - off)
		line = _walk(seg, on_lane, -u, FAR_IN)
		for i in range(line.size()):
			line[i] += off
		line.reverse()
		line.append(mid + f * 3.0)
		var cum := _cum(line)
		var stop: float = cum[cum.size() - 1] - 3.0
		back = stop - (turn.distance_to(mid) + 6.5)      # (backed out until all of it is on the lane)
		out = PackedVector2Array([_at(line, cum, back - 3.0)])
		var on: PackedVector2Array = _walk(seg, on_lane, u, FAR_OUT + 8.0)
		for i in range(on.size()):
			on[i] += off
		out.append_array(on)
		var co := _cum(out)
		return {"in": line, "out": out, "stop": stop, "from": maxf(stop - FAR_IN, minf(stop, AXLE_B)), "back": back, "out_from": 3.0,
			"out_to": maxf(minf(3.0 + FAR_OUT, co[co.size() - 1] - AXLE_F), 9.0), "f": f, "k": k, "door": door, "stand": stand,
			"h": atan2(out_of.x, out_of.y), "station": true, "turn": turn, "u": u}
	line = PackedVector2Array([mid - f * 14.0, mid + f * 3.0])      # (no lane found: straight along the bay, and back)
	return {"in": line, "out": line, "stop": 14.0, "from": 0.0, "back": -1.0, "out_from": 14.0, "out_to": 0.0, "f": f, "k": k, "door": door,
		"stand": stand, "h": atan2(out_of.x, out_of.y), "station": true}

func _route(where: String, stop: Array) -> Dictionary:
	if load(BUS) == null:
		return {}
	if where == "estacion":
		return route_station()
	if stop.size() < 2:
		return {}
	var r: Dictionary = route_stop(stop[0], float(stop[1]))
	_trim(r)
	return r

## Whether the coach, its middle `s` metres along a way, would be in a wall, a lamp post, a bin (its box, lifted off the
## ground: the kerbs and the slope of the street are not walls)
func _touches(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> bool:
	var fr: Vector2 = _at(pts, cum, s + AXLE_F)
	var bk: Vector2 = _at(pts, cum, s - AXLE_B)
	var dir: Vector2 = (fr - bk).normalized()
	var mid: Vector2 = bk + (fr - bk) * (AXLE_B / (AXLE_F + AXLE_B))
	var box := BoxShape3D.new()
	box.size = Vector3(WIDE - 0.1, 2.0, 8.1)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.collision_mask = 1 | 16
	q.transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)), Vector3(mid.x, (MapData.height(fr) + MapData.height(bk)) / 2.0 + 1.5, mid.y))
	return not G.player.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

## A way past a stop cut to what a coach fits through: round a tight corner far up the street its middle would go
## through the corner house. It comes from this side of the nearest such place, and is gone before the next.
func _trim(r: Dictionary) -> void:
	if r.is_empty() or G == null or G.player == null or not G.player.is_inside_tree():
		return
	var cin := _cum(r["in"])
	var s: float = float(r["stop"]) - 6.0
	while s >= float(r["from"]):
		if _touches(r["in"], cin, s):
			r["from"] = s + 1.5
			break
		s -= 1.0
	var cout := _cum(r["out"])
	s = float(r["out_from"]) + 6.0
	while s <= float(r["out_to"]):
		if _touches(r["out"], cout, s):
			r["out_to"] = s - 1.5
			break
		s += 1.0

## whether the scene can be played there (not with two players: its camera is one's; the trip is then as it was
## before the scenes, to black and there)
func can(where: String, stop: Array) -> bool:
	return G != null and G.get("escenas") != null and G.escenas != null and G.hud != null and not on and not bool(G.get("coop")) and not _route(where, stop).is_empty()

# ---------------- the scenes ----------------
## You get on: `where` "estacion" or "parada" (then `stop`: [where you wait, the way you face]); `done` when it has gone
## and the screen is black. false: no scene there (nothing done).
func board(where: String, stop: Array, done) -> bool:
	return _start(where, stop, done, true)

## You get off: the screen black as it starts; `done` when it is over and your hands are yours again
func alight(where: String, stop: Array, done) -> bool:
	return _start(where, stop, done, false)

## Who gets on and off with you: somebody an errand has at your side (careta.gd scene_mate: Maruja to Camuñas). The
## scene moves her: after you up the step, after you down it.
var _mate = null
var _mate_pts: Array = []
var _mate_hold := 0.0
var _mate_at := Vector2.ZERO

func _mate_in(pl, to_door: Vector2) -> void:
	_mate = null
	_mate_pts = []
	var cr = G.get("careta")
	if cr != null:
		_mate = cr.scene_mate()
	if _mate == null:
		return
	var fwd: Vector2 = to_door.normalized() if to_door.length() > 0.01 else Vector2(sin(pl.h), cos(pl.h))
	var side := Vector2(fwd.y, -fwd.x)
	_mate_at = pl.p - fwd * 1.0
	for d: Vector2 in [side * 0.9 - fwd * 0.25, -side * 0.9 - fwd * 0.25]:
		if MapData.room_at(pl.p + d) > 0.35:
			_mate_at = pl.p + d
			break
	_mate.p = _mate_at
	_mate.home = _mate_at
	_mate.h = pl.h
	_mate.sync()
	_mate_seen(_getting_on)                      # (getting off: on board until you are down)

## seen or not: `away` with it, for the game shows again whoever is near and not away, every frame
func _mate_seen(yes: bool) -> void:
	_mate.away = not yes
	_mate.visible = yes

func _mate_walk(step: Vector2, inside: Vector2, k: Vector2) -> void:
	if _mate == null or not is_instance_valid(_mate):
		return
	if _getting_on:
		_mate_pts = [step, inside]
		_mate_hold = 0.35
	else:
		_mate.p = inside
		_mate.h = atan2(k.x, k.y)
		_mate.sync()
		_mate_pts = [step, _mate_at]
		_mate_hold = 0.45

func _mate_step(dt: float) -> void:
	if _mate == null or not is_instance_valid(_mate) or _mate_pts.is_empty():
		return
	if _mate_hold > 0.0:
		_mate_hold -= dt
		if _mate_hold > 0.0:
			return
		_mate_seen(true)
	var to: Vector2 = _mate_pts[0]
	var d: Vector2 = to - (_mate.p as Vector2)
	var sp: float = float(G.escenas.lead_speed) * 1.3
	if d.length() <= sp * dt:
		_mate.p = to
		_mate_pts.pop_front()
		_mate.anim(not _mate_pts.is_empty(), dt, sp)
		if _mate_pts.is_empty():
			if _getting_on:
				_mate_seen(false)                # (on board)
			else:
				_mate.h = float(_r["h"])
	else:
		_mate.p += d / d.length() * sp * dt
		_mate.h = lerp_angle(_mate.h, atan2(d.x, d.y), 1.0 - exp(-10.0 * dt))
		_mate.anim(true, dt, sp)
	_mate.home = _mate.p
	_mate.sync()

## the scene over or taken away: she is where it leaves her (on board with you, or beside you on the pavement)
func _mate_out(aborted := false) -> void:
	var m = _mate
	_mate = null
	_mate_pts = []
	if m == null or not is_instance_valid(m):
		return
	if _getting_on and not aborted:
		m.away = true
		m.visible = false
		return
	m.away = false
	m.visible = true
	if not aborted:
		m.p = _mate_at
		m.home = _mate_at
		m.h = float(_r["h"])
	m.anim(false, 0.0, 1.0)
	m.sync()

func _start(where: String, stop: Array, done, getting_on: bool) -> bool:
	if not can(where, stop):
		return false
	if _away:
		_free_coach()
	_r = _route(where, stop)
	_cin = _cum(_r["in"])
	_cout = _cum(_r["out"])
	kind = ("sube_" if getting_on else "baja_") + where
	_getting_on = getting_on
	_done = done
	on = true
	played += 1
	skipped = false
	t = 0.0
	door = 0.0
	_walked = false
	_ending = false
	_noise = false
	can_skip = seen(kind)
	_build_coach()
	_pose(_r["in"], _cin, float(_r["from"]))
	_make_way(_r["in"], _cin, minf(float(_r["from"]), float(_r["back"]) if float(_r["back"]) >= 0.0 else 1e9) - 5.0, float(_r["stop"]) + 5.0)
	_make_way(_r["out"], _cout, float(_r["out_from"]) - 5.0, float(_r["out_to"]) + 5.0)
	var pl = G.player
	if G.in_car != null:
		G.in_car.set_speed(Vector2.ZERO)
		G._exit_car()
	pl.p = _r["stand"]
	var to_door: Vector2 = (_r["door"] as Vector2) - pl.p
	pl.h = atan2(to_door.x, to_door.y)
	pl.sync()
	pl.visible = getting_on                      # (getting off: on board until its door opens)
	_mate_in(pl, to_door)
	G.cam_yaw = pl.h
	G._door_cool = 1.0
	G.escenas.speed = quick
	G.escenas.play(_shots())
	G.cine_fov = 42.0                            # (a longer lens than the game's)
	Sfx.noise(1.2, -18.0)
	if G.hud.fade.modulate.a > 0.05:
		G.escenas.fade(0.0, 0.45)
	_show_hint(can_skip)
	return true

func _w(p: Vector2, up: float) -> Vector3:
	return MapData.at(p, up)

## the film: it comes, its door and you, it goes
func _shots() -> Array:
	var f: Vector2 = _r["f"]
	var k: Vector2 = _r["k"]
	var dr: Vector2 = _r["door"]
	var st: Vector2 = _r["stand"]
	var mid: Vector2 = _at(_r["in"], _cin, float(_r["stop"]))
	# (what each shot looks at is never far round a bend: escenas.gd moves a camera that has a wall between it and what
	#  it shows, and from the far end of a street that is a wall by the far end)
	var far_in: Vector2 = _at(_r["in"], _cin, maxf(float(_r["from"]), float(_r["stop"]) - 22.0))
	var far_out: Vector2 = _at(_r["out"], _cout, minf(float(_r["out_to"]), float(_r["out_from"]) + (26.0 if bool(_r["station"]) else 18.0)))
	var mine := T_OPEN + T_WALK + T_SHUT
	var go := T_OUT + (T_BACK if float(_r["back"]) >= 0.0 else 0.0)
	# (every camera by the kerb's line, a step from the coach's side: a stop may have a house front right behind it)
	var s1: Array = [_w(dr + f * 7.0 + k * 0.6, 0.9), _w(dr + f * 6.4 + k * 0.7, 1.0), _w(far_in, 1.6), _w(mid, 1.4), T_IN]      # low, ahead of where it stops: it comes at you
	var lane: bool = bool(_r["station"]) and float(_r["back"]) >= 0.0
	if lane:                                     # (the station: from the lane past its bay, it comes along it and swings in)
		var u1: Vector2 = _r["u"]
		var away := Vector2(u1.y, -u1.x)         # (the side of the lane away from the bays)
		s1 = [_w((_r["turn"] as Vector2) + u1 * 11.0 + away * 1.5, 1.2), _w((_r["turn"] as Vector2) + u1 * 10.0 + away * 1.7, 1.3),
			_w(_at(_r["in"], _cin, float(_r["stop"]) - 20.0), 1.5), _w(mid, 1.4), T_IN]
	var s2: Array
	if _getting_on and bool(_r["station"]):      # (over your shoulder, to its door: the platform's columns stand along its kerb)
		s2 = [_w(st + k * 1.6 - f * 1.2, 1.65), _w(st + k * 0.8 - f * 1.0, 1.6), _w(dr + f * 0.4, 1.2), _w(dr + f * 0.3, 1.15), mine]
	elif _getting_on:                            # (from behind you, along the kerb: you and its door)
		s2 = [_w(st - f * 3.4 + k * 0.5, 1.65), _w(st - f * 3.0 + k * 0.4, 1.6), _w(dr + f * 0.3, 1.25), _w(dr, 1.2), mine]
	else:                                        # (from ahead of its nose: you, coming down its step)
		s2 = [_w(dr + f * 3.4 + k * 1.0, 1.5), _w(dr + f * 3.0 + k * 0.9, 1.45), _w(dr, 1.2), _w(dr.lerp(st, 0.6), 1.2), mine]
	var s3: Array
	var out: PackedVector2Array = _r["out"]
	if lane:                                     # (from the lane behind it: it backs out before you and is gone down the lane)
		var u: Vector2 = (out[1] - out[0]).normalized()
		var off_lane := Vector2(u.y, -u.x)       # (the side of the lane away from the bays)
		s3 = [_w(_at(out, _cout, -6.5) + off_lane * 1.6, 1.7), _w(_at(out, _cout, -6.0) + off_lane * 1.8, 1.8), _w(mid, 1.4), _w(far_out, 1.5), go + 0.6]
	else:                                        # (from the kerb behind it: away down the street)
		s3 = [_w(dr + k * 1.6 - f * 4.5, 1.5), _w(dr + k * 1.9 - f * 5.0, 1.6), _w(mid, 1.4), _w(far_out, 1.5), go + 0.6]
	return [s1, s2, s3]

func _build_coach() -> void:
	_free_coach()
	coach = Coach.new()
	coach.name = "AutobusEscena"
	var model: Node3D = (load(BUS) as PackedScene).instantiate()
	model.scale = Vector3.ONE * BUS_S
	coach.add_child(model)
	var x := -WIDE / 2.0                          # its right side, the kerb's (the door side)
	var hole := MeshInstance3D.new()              # the doorway, dark inside...
	var bm := BoxMesh.new()
	bm.size = Vector3(0.03, DOOR_H, DOOR_W)
	hole.mesh = bm
	hole.material_override = Parts.mat(0x16181b)
	hole.position = Vector3(x - 0.005, 0.38 + DOOR_H / 2.0, DOOR_Z)
	coach.add_child(hole)
	_leaf = Node3D.new()                          # ...and its leaf: glass in a dark frame, out and back along the side
	_leaf.add_child(Parts.part("box", 0x2c3034, Vector3.ZERO, Vector3(0.05, DOOR_H, DOOR_W)))
	_leaf.add_child(Parts.part("box", 0x7d97a6, Vector3(-0.012, 0.12, 0.0), Vector3(0.04, DOOR_H - 0.5, DOOR_W - 0.14)))
	coach.add_child(_leaf)
	_door_at(0.0)
	(G.world if G.get("world") != null and G.world != null else G).add_child(coach)
	if G.get("traffic") != null and G.traffic != null:
		G.traffic.extra.append(coach)

func _free_coach() -> void:
	_away = false
	var it = coach
	if G.get("traffic") != null and G.traffic != null:
		G.traffic.extra = G.traffic.extra.filter(func(o): return is_instance_valid(o) and o != it)
	if it != null and is_instance_valid(it):
		it.queue_free()
	coach = null
	_leaf = null
	for e in _hid:                               # (what was in its way is back in the street)
		var c = e[0]
		if is_instance_valid(c) and Vector2(c.global_position.x, c.global_position.z).distance_to(e[1]) < 400.0:
			c.visible = true
	_hid = []

# ---------------- the cars in its way ----------------
# The coach is a film's: it keeps to its line and its clock, and would go through a car parked by the kerb it stops at,
# or one driving ahead of it. Those are taken out of the picture (as a film's street is cleared) and put back when it
# has gone: the ones along its way as the scene starts, behind its first cut, and any that drives into it after.
func _cars() -> Array:
	var out: Array = []
	for c in G.cars:
		out.append(c)
	if G.get("traffic") != null and G.traffic != null:
		for e in G.traffic.list:
			out.append(e["car"])
	if G.get("police") != null and G.police != null:
		for e in G.police.cops:
			out.append(e["car"])
	return out

## nine spots of a car: its corners, the middles of its sides and its own
func _spots(c) -> PackedVector2Array:
	var p := Vector2(c.global_position.x, c.global_position.z)
	var fz: Vector3 = c.global_transform.basis.z
	var f := Vector2(fz.x, fz.z).normalized()
	var k := Vector2(-f.y, f.x)
	var hl: float = float(c.spec.get("len", 4.2)) / 2.0
	var hwd: float = float(c.spec.get("wid", 1.8)) / 2.0
	var out := PackedVector2Array()
	for a in [-1.0, 0.0, 1.0]:
		for b in [-1.0, 0.0, 1.0]:
			out.append(p + f * hl * a + k * hwd * b)
	return out

func _hide(c) -> void:
	_hid.append([c, Vector2(c.global_position.x, c.global_position.z)])
	c.visible = false

## the cars on a stretch of its way (from `s0` to `s1` metres along it), out
func _make_way(pts: PackedVector2Array, cum: PackedFloat32Array, s0: float, s1: float) -> void:
	var line := PackedVector2Array()
	var s := s0
	while s < s1:
		line.append(_at(pts, cum, s))
		s += 2.0
	line.append(_at(pts, cum, s1))
	var mid: Vector2 = _at(pts, cum, (s0 + s1) / 2.0)
	var reach: float = (s1 - s0) / 2.0 + 8.0
	for c in _cars():
		if not is_instance_valid(c) or not c.visible or c == G.in_car or Vector2(c.global_position.x, c.global_position.z).distance_to(mid) > reach:
			continue
		var hit := false
		for q in _spots(c):
			for i in range(1, line.size()):
				if Geometry2D.get_closest_point_to_segment(q, line[i - 1], line[i]).distance_to(q) < WIDE / 2.0 + 0.3:
					hit = true
					break
			if hit:
				break
		if hit:
			_hide(c)

## and whatever comes to be under it, or right before it or behind it, as it moves
func _keep_way() -> void:
	if coach == null or not is_instance_valid(coach):
		return
	var inv: Transform3D = coach.global_transform.affine_inverse()
	var at := Vector2(coach.global_position.x, coach.global_position.z)
	for c in _cars():
		if not is_instance_valid(c) or not c.visible or Vector2(c.global_position.x, c.global_position.z).distance_squared_to(at) > 144.0:
			continue
		for q in _spots(c):
			var l: Vector3 = inv * Vector3(q.x, coach.global_position.y, q.y)
			if absf(l.x) < WIDE / 2.0 + 0.3 and absf(l.z) < 6.6:
				_hide(c)
				break

func _door_at(open: float) -> void:
	door = clampf(open, 0.0, 1.0)
	if _leaf == null or not is_instance_valid(_leaf):
		return
	var x := -WIDE / 2.0
	var out := clampf(door / 0.35, 0.0, 1.0)
	var back := clampf((door - 0.35) / 0.65, 0.0, 1.0)
	_leaf.position = Vector3(x - 0.03 - 0.12 * out, 0.38 + DOOR_H / 2.0, DOOR_Z - (DOOR_W - 0.05) * back)

## the coach with its middle `s` metres along a line: each axle on the line, and on the ground under it
func _pose(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> void:
	if coach == null or not is_instance_valid(coach):
		return
	var fr: Vector2 = _at(pts, cum, s + AXLE_F)
	var bk: Vector2 = _at(pts, cum, s - AXLE_B)
	var dir: Vector2 = (fr - bk).normalized()
	var mid: Vector2 = bk + (fr - bk) * (AXLE_B / (AXLE_F + AXLE_B))
	var gf: float = MapData.height(fr)
	var gb: float = MapData.height(bk)
	var was := Vector2(coach.global_position.x, coach.global_position.z)
	coach.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)) * Basis(Vector3.RIGHT, -atan2(gf - gb, AXLE_F + AXLE_B)),
		Vector3(mid.x, (gf * AXLE_B + gb * AXLE_F) / (AXLE_F + AXLE_B) + 0.03, mid.y))
	coach.h = atan2(dir.x, dir.y)
	coach.vel = (mid - was) * 30.0 if was.distance_to(mid) < 3.0 else Vector2.ZERO

## the action key, a pad's button, the accept of the menus or a phone's «Saltar» (touch.gd), in the middle of a scene
func _input(e: InputEvent) -> void:
	if on and G != null and not G.paused and not G.menu.visible and (e.is_action_pressed("interact") or e.is_action_pressed("m_accept")):
		key()

func _process(dt: float) -> void:
	if G == null or G.paused or G.menu.visible:      # (the pause holds the scene's camera and everybody in it: the coach too)
		return
	if _away:                                    # (the scene over: the coach on its way out of sight)
		_away_v = minf(_away_v + 6.0 * dt, 22.0)
		_away_s += _away_v * dt
		if coach == null or not is_instance_valid(coach):      # (the town it was in gone from under it)
			_free_coach()
			return
		_pose(_r["out"], _cout, _away_s)
		_keep_way()
		if _away_s >= _cout[_cout.size() - 1] - AXLE_F or Vector2(coach.global_position.x, coach.global_position.z).distance_to(G.player.p) > 75.0:
			_free_coach()
		return
	if not on:
		return
	if not G.escenas.on:                         # (a game loaded or left in the middle of it: escenas.gd reset)
		_abort()
		return
	t += dt * quick
	_mate_step(dt * quick)
	if t < T_IN or t > T_IN + T_OPEN + T_WALK + T_SHUT:      # (on the move)
		_keep_way()
	var back: bool = float(_r["back"]) >= 0.0
	var t1 := T_IN
	var t2 := t1 + T_OPEN
	var t3 := t2 + T_WALK
	var t4 := t3 + T_SHUT
	var t5 := t4 + (T_BACK if back else 0.0)
	var t6 := t5 + T_OUT
	if t < t1:                                   # it comes, braking to its stop
		var k1 := 1.0 - pow(1.0 - t / T_IN, 2.0)
		_pose(_r["in"], _cin, lerpf(float(_r["from"]), float(_r["stop"]), k1))
	elif t < t4:
		_pose(_r["in"], _cin, float(_r["stop"]))
		if t < t2:
			if door == 0.0:
				Sfx.noise(0.35, -14.0)           # (the air of its door)
			_door_at((t - t1) / T_OPEN)
		elif t < t3:
			_door_at(1.0)
			if not _walked:
				_walked = true
				_walk_you()
		else:
			if _getting_on:
				G.player.visible = false         # (on board)
			_door_at(1.0 - (t - t3) / T_SHUT)
	elif t < t5:                                 # the station: backing out of its bay
		_door_at(0.0)
		var k2 := (t - t4) / T_BACK
		_pose(_r["in"], _cin, lerpf(float(_r["stop"]), float(_r["back"]), k2 * k2 * (3.0 - 2.0 * k2)))
	elif t < t6:                                 # and away
		_door_at(0.0)
		if _getting_on:
			G.player.visible = false
		if not _noise:
			_noise = true
			Sfx.noise(1.0, -18.0)
		var k3 := (t - t5) / T_OUT
		_pose(_r["out"], _cout, lerpf(float(_r["out_from"]), float(_r["out_to"]), k3 * k3))
		if _getting_on and not _ending and t > t6 - 0.5:
			_ending = true
			G.escenas.fade(1.0, 0.5, _finish)
	elif not _ending:
		_ending = true
		_finish()

## you to its door and in, or out of it to where you wait
func _walk_you() -> void:
	var dr: Vector2 = _r["door"]
	var k: Vector2 = _r["k"]
	var step: Vector2 = dr + k * 0.35
	var inside: Vector2 = dr - k * 0.5
	var pl = G.player
	var pts: Array
	if _getting_on:
		pts = [[step, null], [inside, null]]
	else:
		pl.p = inside
		pl.h = atan2(k.x, k.y)
		pl.sync()
		pl.visible = true
		pts = [[step, null], [_r["stand"], null]]
	var far: float = pl.p.distance_to(pts[0][0]) + (pts[0][0] as Vector2).distance_to(pts[1][0])
	_mate_walk(step, inside, k)
	G.escenas.walk_you(pts)
	G.escenas.lead_speed = maxf(G.escenas.LEAD_SPEED, far / (T_WALK - 0.15)) * quick

## cut short by a key (only what may be, and not by the press that began it)
func key() -> void:
	if can_skip and t > 0.4:
		skip()

## cut short: only what has been seen before (false: not this one)
func skip() -> bool:
	if not on or not can_skip or _ending:
		return false
	_ending = true
	skipped = true
	if G.hud.fade.modulate.a > 0.95:
		_finish()
	else:
		G.escenas.fade(1.0, 0.2, _finish)
	return true

## the end, as the whole scene leaves things: on board under a black screen, or on the pavement with the coach gone
func _finish() -> void:
	if not on:
		return
	on = false
	_show_hint(false)
	var pl = G.player
	G.escenas.end()
	G.escenas.speed = 1.0
	G.cine_fov = 0.0
	pl.visible = true
	_mate_out()
	if not skipped:
		mark(kind)
	if _getting_on:
		_free_coach()
	else:
		pl.p = _r["stand"]
		pl.h = float(_r["h"])
		pl.sync()
		pl.anim(false, 0.0, 1.0)
		G.cam_yaw = pl.h
		if skipped or coach == null:
			_free_coach()
			if G.hud.fade.modulate.a > 0.05:
				G.escenas.fade(0.0, 0.35)
		else:                                    # (it goes on down the street by itself)
			_away = true
			_away_s = float(_r["out_to"])
			_away_v = 2.0 * (float(_r["out_to"]) - float(_r["out_from"])) / T_OUT
	var cb = _done
	_done = null
	if cb != null:
		(cb as Callable).call()

## the game took the scene away under it (loaded, left): nothing of it stays, and nothing of what was to follow happens
func _abort() -> void:
	on = false
	_done = null
	_mate_out(true)
	_show_hint(false)
	_free_coach()
	G.cine_fov = 0.0
	G.escenas.speed = 1.0
	if G.player != null:
		G.player.visible = true

func _show_hint(show: bool) -> void:
	if show and (_hint == null or not is_instance_valid(_hint)) and G.hud != null:
		_hint = RichTextLabel.new()
		_hint.bbcode_enabled = true
		_hint.fit_content = true
		_hint.scroll_active = false
		_hint.autowrap_mode = TextServer.AUTOWRAP_OFF
		_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hint.add_theme_font_override("normal_font", MenuS.paint_font())
		_hint.add_theme_font_size_override("normal_font_size", 22)
		_hint.add_theme_color_override("default_color", Color("f4efe2"))
		_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_hint.offset_right = -36.0
		_hint.offset_bottom = -110.0
		_hint.text = Loc.t("bus_saltar")
		_hint.visible = not Touch.on             # (on a phone: the button itself says it)
		G.hud.play_ui.add_child(_hint)
	elif not show and _hint != null and is_instance_valid(_hint):
		_hint.queue_free()
		_hint = null
