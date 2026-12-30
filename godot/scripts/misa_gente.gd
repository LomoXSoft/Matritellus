extends RefCounted
## La misa del domingo's people outside the church (misa.gd; guion/eventos.md 6.2, the second delivery): from seven
## they come to the brick of El Salvador (salv_atrio.gd: the little square between the Calle del Salvador and the
## church, and the passage beside the tower), stand about it, round the three stone posts, and at the bells' second
## call set off down the passage to the west doorway, where they go in; at ten to twelve nobody is left outside (the
## user, 14 Dec 2026: «que a las 11:50 ya no quede nadie fuera»). At one they come out of it, stand about a while, and
## go off along the street; at two everybody is home.
##
##   - Anonymous neighbours, as many as the graphics' level has (CROWD_LEVEL; 14 at most on a phone): made only on
##     Sundays in its hours, nowhere nearer you than CROWD_AWAY nor where you see it, and freed after.
##   - The neighbours with a name who go (ATTEND, nobody else: not El Pochi, not Foski): the old women (Paca, Josefa,
##     Dolores, and Tomasa and Pili when their shops are shut), Maruja, Feliciano, Eduț and Vasile, who begs at the
##     doorway. Brought by those who always bring them to an event (rondas.gd, eventos.gd's guests and keepers);
##     taken in by this script, their records there held while they are inside, and handed back when they come out.
##     A mission of yours that wants one of them comes first, always.
##   - Don Anselmo waits at the doorway, goes in last and comes out first, and stays there until two.
## Inside, they stand at the pews (iglesia_dentro.gd); the scene of the mass is the next delivery's.

const ATTEND := ["alcaldesa", "paca", "josefa", "dolores", "tomasa", "pili", "maruja", "feliciano", "edut", "vasile"]
const PRIEST := "anselmo"
const GUEST_TALK := ["dolores", "feliciano", "vasile", "edut"]     # (eventos.gd NO_LINE: theirs is said here)

const CROWD_LEVEL := [10, 16, 22, 25, 25]       # Muy baja, Baja, Media, Alta, Ultra (Optimización's plan)
const CROWD_PHONE := 14
const CROWD_AWAY := 22.0                         # nobody turns up nearer you than this
const CROWD_MIX := ["old_f", "old_f", "old_f", "old_f", "adult_f", "adult_f", "old_m", "old_m", "adult_m", "kid"]
const RopaS = preload("res://scripts/misa_ropa.gd")       # in their Sunday clothes
const FROM := 7.0
const FIRST := 0.25                              # of the crowd there at seven; all of it at FULL
const FULL := 11.0
const GO_IN := [11.0 + 20.0 / 60.0, 11.0 + 36.0 / 60.0]     # they set off for the doorway between these
const PRIEST_IN := 11.0 + 42.0 / 60.0           # Don Anselmo goes in last
const ALL_UNSEEN := 11.0 + 50.0 / 60.0          # whoever is still outside goes in where you do not see it...
const ALL_IN := 11.0 + 52.0 / 60.0              # ...and now, seen or not
const OUT := [13.0, 13.0 + 12.0 / 60.0]         # out of the doorway, one after another
const OUT_EVERY := 1.1                           # seconds between two of the crowd coming out
const LINGER := [20.0, 70.0]                     # seconds stood about after, before going off
const STAY := [150.0, 300.0]                     # (as eventos.gd's GUEST_STAY: a spot, then another)
const REACH := 0.7
const LEG := 1.2                                 # the ways cut this fine (game.gd puts the stuck on their next point)
const NEXT := 0.75                               # on to the next point of the way this near the one before it
const STUCK_T := 0.4                             # hardly a step in this long: a step aside (game.gd waits 1.5 s)
const ASIDE := 1.1
const SETTLE := 2.0                              # out of mass and stuck this near their spot: there will do
const POSTS := 1.7                               # this near a gap's middle: carried through if held
const HELD := 0.4                                # held this long between the posts: carried
const YIELD := 0.4                               # ...and by you, stood in their way, this much longer first
const WALK := 1.6                                # (game.gd's pace for those walking to their spot)
const SACRISTY := Vector2(12.3, -34.0)           # its south-east corner and a step (the church's frame): east and north of it, round it
const APRON := 1.3                               # the way squared this far out of the posts
const BRICK := -24.0                             # (the church's frame: south of this, the brick past the posts)
const SPOT_STEP := 1.2
const SPOT_GAP := 1.15
const STONES_NEAR := 9.0                         # most of them wait round the posts at the passage's mouth
const STONES_P := 0.6
const PATH_CLEAR := 1.3                          # the way to the doorway kept free, for them and for you
const MASK := 1 | 8 | 16

var M                                            # misa.gd
var G
var on := true                                   # (the self-test's: off while it checks the rest)
var level_as := -1                               # (the self-test's: the level to go by)
var crowd: Array = []                            # {n, state: wait | in | out | linger | leave, spot, go, path, leave}
var held := {}                                   # id -> {stage: in | inside | out, path, spot, at}
var spots: Array = []                            # where to wait, on the brick (map), worked out once
var _spots_made := false
var _last_out := -999.0
var _out_left := 0                               # of the crowd still to come out
var _out_day := -1
var _priest := ""                                # "", "going" (to the doorway), "portal", "inside", "out"
var _priest_path: Array = []
var _priest_rec := {}
var _talks := {}                                 # id -> talks to them at the mass
var tally := {"door": 0, "clock": 0, "clock_seen": 0}     # (the self-test's: how the crowd went in)
var settled: Array = []                          # (the self-test's: [the spot, where they stopped, what was in the way])
var gone_in: Array = []                          # the looks of those who went in: they sit (misa_escena.gd), they come out
const DOOR_FAR := 100.0                          # the doorway farther than this from you: out at their spot at once
const DRAIN_UNTIL := 14.5                        # after two, those you still see go once you do not, or now

func setup(misa) -> void:
	M = misa
	G = misa.G

# ---------------- how many ----------------
func level() -> int:
	if level_as >= 0:
		return level_as
	if Settings.lite or int(Settings.data.get("gente", 1)) <= 0:
		return 0
	var k: int = Settings.preset()
	if k < 0:
		k = [1, 3, 4, 4][clampi(int(Settings.data.get("draw", 1)), 0, 3)]
	return clampi(k, 1, 4)

func size() -> int:
	var n: int = CROWD_LEVEL[clampi(level(), 0, 4)]
	return mini(n, CROWD_PHONE) if OS.has_feature("mobile") else n

## how many wait outside at this hour (before they go in)
func want(h: float) -> int:
	if h < FROM or h >= GO_IN[0]:
		return 0
	return ceili(float(size()) * lerpf(FIRST, 1.0, clampf((h - FROM) / (FULL - FROM), 0.0, 1.0)))

# ---------------- where ----------------
func _ch():
	return G.world.church

## a point of the map in the church's frame (iglesia.gd spot's inverse: x east along the south wall, z south)
func local(p: Vector2) -> Vector2:
	var c: Dictionary = MapData.church
	var o := Vector2(float(c["o"][0]), float(c["o"][1]))
	var u := Vector2(float(c["u"][0]), float(c["u"][1])).normalized()
	return Vector2((p - o).dot(u), (p - o).dot(Vector2(-u.y, u.x)))

## the west doorway, where they go in and come out (Pretil's door_out: the arrow is there)
func door() -> Vector2:
	var d = G.world.get("iglesia_dentro")
	if d != null and d.get("door_out") is Vector2 and (d.door_out as Vector2) != Vector2.ZERO:
		return d.door_out
	return _ch().spot(-1.6, -11.2)

## Don Anselmo's, by the doorway on the tower's side; Vasile's, on the other
func portal() -> Vector2:
	return _ch().spot(-1.4, -13.9)

func pitch() -> Vector2:
	return _ch().spot(-1.3, -8.5)

## the passage's mouth: between the tall post and the low one on the tower's side (`gap` 1), or the block's (0)
func mouth(gap := 1) -> Vector2:
	var st = G.world.get("salv_atrio")
	if st != null and (st.stones as Array).size() >= 3:
		return (st.stones[gap] as Vector2).lerp(st.stones[gap + 1], 0.5)
	return _ch().spot(-3.3 - 1.0 * (1 - gap), -23.3 - 0.3 * (1 - gap))

## square before that mouth, on the brick (`side` 1) or inside the passage (-1): the way goes through the posts
## straight, not on the turn nor on the slant from the door (the middle post)
func apron(gap := 1, side := 1.0) -> Vector2:
	var m := mouth(gap)
	var out: Vector2 = (m - door()).normalized()
	var st = G.world.get("salv_atrio")
	if st != null and (st.stones as Array).size() >= 3:
		var along: Vector2 = (st.stones[gap + 1] as Vector2) - (st.stones[gap] as Vector2)
		var across := Vector2(-along.y, along.x).normalized()
		out = across if across.dot(out) > 0.0 else -across
	return m + out * APRON * side

## round the tower's north-west corner, and round the sacristy's
func turn() -> Vector2:
	return _ch().spot(-3.6, -30.0)

func turn_e() -> Vector2:
	return _ch().spot(4.5, -35.0)

## the way from `p` to the doorway: round the sacristy and the tower if need be, through the posts, to the door
func path_in(p: Vector2, gap := -1) -> Array:
	var l := local(p)
	if gap < 0:
		gap = randi() % 2
	var out: Array = []
	if l.x > SACRISTY.x and l.y > SACRISTY.y:
		out.append(_ch().spot(maxf(l.x, SACRISTY.x + 0.7), SACRISTY.y - 0.4))      # (east of the sacristy, by the bays: south along it first)
	if l.y < -28.0 and l.x > 5.0:
		out.append(turn_e())
	if l.y < -28.0 and l.x > -3.0:
		out.append(turn())
	if l.y < -23.0:
		if p.distance_to(apron(gap)) > APRON:
			out.append(apron(gap))
		out.append(mouth(gap))
		out.append(apron(gap, -1.0))
	out.append(door())
	return out

## and from the doorway to `to`
func path_out(to: Vector2) -> Array:
	var back: Array = path_in(to)
	back.reverse()
	back.pop_front()
	back.append(to)
	return back

## the spots to wait at: on the brick, off the two bays, the planters, the sign and the posts (the saffron's and the
## seat's among them), clear of the street, the block and the walls, and off the way to the doorway
func make_spots() -> void:
	_spots_made = true
	spots.clear()
	var st = G.world.get("salv_atrio")
	var c: Dictionary = MapData.church
	if st == null or c.is_empty():
		return
	var ch = _ch()
	var wid: float = float(c["wid"])
	var tw: Array = c["tower"]
	var axis: PackedVector2Array = st._axis
	var block := PackedVector2Array()
	var lab = G.world.get("salv_labor")
	if lab != null and lab.outline.size() >= 3:
		block = PackedVector2Array(lab.outline)
	var avoid: Array = []
	for q in st.stones:
		avoid.append([q, 1.3])
	for q in st.pots:
		avoid.append([q, 1.1])
	if st.sign_at != Vector2.ZERO:
		avoid.append([st.sign_at, 0.9])
	var bay: Array = _bays(st, block)
	var way: Array = [[turn_e(), turn()], [turn(), mouth(0)], [turn(), mouth(1)], [mouth(0), door()], [mouth(1), door()]]
	var space: PhysicsDirectSpaceState3D = G.world.get_world_3d().direct_space_state
	var q3 := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	q3.shape = ball
	q3.collision_mask = MASK
	var lz := -wid - 30.0
	while lz <= -24.5:
		var lx := -14.0
		while lx <= 12.0:
			var p: Vector2 = ch.spot(lx, lz)
			if _in_wedge(lx, lz, wid, tw) and _clear(p, axis, block, avoid, bay, way):
				q3.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, MapData.foot(p) + 0.95, p.y))
				if space.intersect_shape(q3, 1).is_empty():
					spots.append(p)
			lx += SPOT_STEP
		lz += SPOT_STEP

## (salv_atrio.gd's wedge, 0.7 m in from its south edge: the sacristy, the tower, the west square's brick)
func _in_wedge(lx: float, lz: float, wid: float, tw: Array) -> bool:
	if lx > 12.6 - 0.7:
		return false
	if lx > 5.5 - 0.7:
		return lz <= -wid - 6.0 - 0.7
	if lx > float(tw[0]) - 0.7:
		return lz <= float(tw[2]) - 0.7
	return lz <= -23.85 - 0.7

func _clear(p: Vector2, axis: PackedVector2Array, block: PackedVector2Array, avoid: Array, bay: Array, way: Array) -> bool:
	if axis.size() >= 2:
		var best := INF
		var near := Vector2.ZERO
		for i in range(axis.size() - 1):
			var on_it: Vector2 = Geometry2D.get_closest_point_to_segment(p, axis[i], axis[i + 1])
			if on_it.distance_to(p) < best:
				best = on_it.distance_to(p)
				near = on_it
		if best < 6.0 or local(near).y > local(p).y:       # (the street's floor and its ramp; nothing north of its middle)
			return false
	if block.size() >= 3:
		if Geometry2D.is_point_in_polygon(p, block):
			return false
		for i in range(block.size()):
			if Geometry2D.get_closest_point_to_segment(p, block[i], block[(i + 1) % block.size()]).distance_to(p) < 0.8:
				return false
	for a in avoid:
		if p.distance_to(a[0]) < float(a[1]):
			return false
	if not bay.is_empty():
		var s: float = (p - (bay[0] as Vector2)).dot(bay[1]) - float(bay[3])
		var t: float = (p - (bay[0] as Vector2)).dot(bay[2])
		if s > -0.3 and s < 6.8 and t > 1.7 and t < 7.7:
			return false
	for w in way:
		if Geometry2D.get_closest_point_to_segment(p, w[0], w[1]).distance_to(p) < PATH_CLEAR:
			return false
	return true

## the two bays for the disabled, as salv_atrio.gd _aparcamiento lays them: [from, along, out, where the ramp ends]
func _bays(st, block: PackedVector2Array) -> Array:
	if block.size() < 3:
		return []
	var a: Vector2 = block[0]
	var b: Vector2 = block[0]
	for q: Vector2 in block:
		if q.distance_to(st.P4) < a.distance_to(st.P4):
			a = q
		if q.distance_to(st.P5) < b.distance_to(st.P5):
			b = q
	var f := (b - a).normalized()
	var e := Vector2(f.y, -f.x)
	if e.x < 0.0:
		e = -e
	var s0 := 0.0
	while s0 < a.distance_to(b) and float(st._lift(a + f * s0)) < float(st.BASE) - 0.0001:
		s0 += 0.05
	return [a, f, e, s0]

func _free(q: Vector2) -> bool:
	if (G.player.p as Vector2).distance_to(q) < 1.2:
		return false
	for e in crowd:
		var o = e["n"]
		if is_instance_valid(o) and ((o.p as Vector2).distance_to(q) < SPOT_GAP or (e.get("spot", Vector2.INF) as Vector2).distance_to(q) < SPOT_GAP):
			return false
	for id in attendees() + [PRIEST]:
		var n = G.named.get(id)
		if n != null and is_instance_valid(n) and ((n.p as Vector2).distance_to(q) < SPOT_GAP or (n.home as Vector2).distance_to(q) < SPOT_GAP):
			return false
	return true

## a free spot to wait at, round the posts more often than not; `unseen`: far from you and out of your sight
func pick(unseen: bool) -> Vector2:
	if not _spots_made:
		make_spots()
	var order: Array = spots.duplicate()
	order.shuffle()
	if randf() < STONES_P:
		var at := mouth()
		order = order.filter(func(x): return (x as Vector2).distance_to(at) < STONES_NEAR) + order.filter(func(x): return (x as Vector2).distance_to(at) >= STONES_NEAR)
	for q in order:
		if not _free(q):
			continue
		if unseen and ((q as Vector2).distance_to(G.player.p) < CROWD_AWAY or G.sees(q)):
			continue
		return q
	return Vector2.INF

## the unique NPCs' spots while they wait (eventos.gd unique_spots): none once they are going in, until they come out
func unique_spots() -> Array:
	var h := float(G.clock)
	if not on or M.phase() == "" or (h >= GO_IN[0] and h < OUT[0]):
		return []
	var out: Array = []
	for _k in range(6):
		var q := pick(false)
		if q != Vector2.INF and not out.has(q):
			out.append(q)
	return out

func guest_spot(id: String):
	if id == "vasile" and on and M.phase() != "" and not (float(G.clock) >= GO_IN[0] and float(G.clock) < OUT[0]):
		return pitch()
	return null

func attendees() -> Array:
	var people := ATTEND.duplicate()
	if G.juani != null and G.juani.free_time():
		people.append("juani")
	if G.tiendas_ropa != null:
		for id in G.tiendas_ropa.shifts.activity:
			if G.tiendas_ropa.shifts.activity[id] == "misa":
				people.append(id)
	return people

## does the mass call this neighbour? Only those who go (and Don Anselmo after it, kept by the doorway)
func calls(id: String) -> bool:
	if not on or M.phase() == "":
		return false
	if held.has(id):
		return true
	if id == PRIEST:
		return _priest == "out" or (M.escena != null and M.escena.on and _priest == "inside")
	if not (id in attendees()):
		return false
	if id == "josefa" and G.get("bragas") != null and G.bragas != null and G.bragas.keeps_home():
		return false                                  # (she cannot leave the house: bragas.gd)
	return true

# ---------------- every half second ----------------
func sync(force := false) -> void:
	if M.escena != null and M.escena.on:
		return                                    # (the scene inside has everybody: misa_escena.gd)
	if not on or M.phase() == "":
		if on and not force and not M.off and not crowd.is_empty() and int(G.weekday) == M.DAY and float(G.clock) < DRAIN_UNTIL:
			_drain()
			return
		clear(force)
		return
	if _out_day != int(G.day_n):
		_out_day = int(G.day_n)
		_out_left = size()
		gone_in.clear()
	var h := float(G.clock)
	_crowd_sync(h, force)
	_named_sync(h, force)
	_priest_sync(h, force)

## everybody away: the crowd freed, those inside put out and handed back (the mass over; the Events put off; a load)
func clear(force := true) -> void:
	for e in crowd:
		_drop(e["n"])
	crowd.clear()
	for id in held.keys():
		var n = G.named.get(id)
		if n != null and is_instance_valid(n):
			var rec: Dictionary = held[id]
			if String(rec["stage"]) == "inside":
				_put(n, door())
			n.still = false
			_let_go(String(id), n.p, false)
	held.clear()
	gone_in.clear()
	if _priest != "":
		_priest = ""
		if G.rondas != null:
			G.rondas._at.erase(PRIEST)
	_out_left = 0

## two o'clock with some still about: off, and gone where you do not see it (those you watch, once you look away)
func _drain() -> void:
	for e in crowd.duplicate():
		var n = e["n"]
		if not is_instance_valid(n):
			crowd.erase(e)
			continue
		if String(e["state"]) != "leave":
			e["state"] = "leave"
			e["path"] = away(n.p)
			_walk(n, e["path"])
		_along(n, e["path"])
		if not G.sees(n.p):
			_drop(n)
			crowd.erase(e)
	if crowd.is_empty():
		clear(false)

## a game begun or loaded: as this hour has it, at once
func reset() -> void:
	clear(true)
	_out_day = int(G.day_n)
	var h := float(G.clock)
	_out_left = size() if h < OUT[0] else 0
	if h >= OUT[1] and h < 14.0:                    # (loaded while they go off: some still about)
		for _k in range(ceili(float(size()) * (14.0 - h))):
			var q := pick(true)
			if q == Vector2.INF:
				break
			var n = _person(q)
			crowd.append({"n": n, "state": "linger", "spot": q, "leave": G.time + randf_range(LINGER[0], LINGER[1])})
	sync(true)

## The scene inside begins (misa_escena.gd): whoever is still on the brick is in, and those with a name who were at it
## are inside, Don Anselmo too; the looks to sit, as many as the mass has (those who walked in, and more like them)
func hand_in() -> Array:
	for e in crowd:
		var n = e["n"]
		if is_instance_valid(n) and String(e.get("state", "")) in ["wait", "in"] and gone_in.size() < size():
			gone_in.append((n.look_data as Dictionary).duplicate(true))
		_drop(n)
	crowd.clear()
	while gone_in.size() < size():
		gone_in.append(_look())
	var b: Array = M.bounds()
	for id: String in attendees():
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n) or (G.rondas != null and G.rondas.wanted(n)):
			held.erase(id)
			continue
		if G.eventos._keepers.has(id) and G.get("paseos") != null and G.paseos != null and not G.paseos.out(n):
			held.erase(id)                            # (her shop is open: behind its counter)
			continue
		var rec = held.get(id)
		if rec == null:
			if n.walker or (n.p as Vector2).distance_to(b[0]) > float(b[1]) + 8.0 or not calls(id):
				continue                              # (not at it)
			rec = {"keeper": G.eventos._keepers.has(id)}
			held[id] = rec
		rec["stage"] = "inside"
		rec["path"] = []
		rec.erase("at")
		_hold(id, n.p)
	var pr = G.named.get(PRIEST)
	if pr != null and is_instance_valid(pr) and not (G.rondas != null and G.rondas.wanted(pr)):
		_priest = "inside"
	_out_day = int(G.day_n)
	_out_left = size()
	return gone_in.duplicate()

## ...and over (or cut short): those with a name stand at the foot of the nave until they come out, as on any Sunday
func hand_out() -> void:
	for id in held.keys():
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			held.erase(id)
			continue
		var rec: Dictionary = held[id]
		if String(rec.get("stage", "")) == "inside":
			rec["stage"] = ""
			_inside(String(id), n, rec)

func _next_look() -> Dictionary:
	return gone_in.pop_front() if not gone_in.is_empty() else {}

# ---------------- the crowd ----------------
func _crowd_sync(h: float, force: bool) -> void:
	var i := crowd.size() - 1
	while i >= 0:
		if not is_instance_valid(crowd[i]["n"]):
			crowd.remove_at(i)
		i -= 1
	if h < GO_IN[0]:
		var w := want(h)
		var tries := 80 if force else 2
		while crowd.size() < w and tries > 0:
			tries -= 1
			var q := pick(not force)
			if q == Vector2.INF:
				break
			crowd.append({"n": _person(q), "state": "wait", "spot": q, "go": randf_range(GO_IN[0], GO_IN[1])})
	elif h >= OUT[0] and h < OUT[1] and _out_left > 0 and (force or G.time - _last_out >= OUT_EVERY):
		var dq := door()
		if (G.player.p as Vector2).distance_to(dq) > 1.2:
			var to := pick(false)
			if to != Vector2.INF and (G.player.p as Vector2).distance_to(dq) > DOOR_FAR:
				crowd.append({"n": _person(to, _next_look()), "state": "linger", "spot": to, "leave": G.time + randf_range(LINGER[0], LINGER[1])})
				_out_left -= 1
				_last_out = G.time
			elif to != Vector2.INF:
				var n = _person(dq, _next_look())
				n.h = _face_out()
				var path: Array = path_out(to)
				crowd.append({"n": n, "state": "out", "spot": to, "path": path})
				_walk(n, path)
				_out_left -= 1
				_last_out = G.time
	for e in crowd.duplicate():
		var n = e["n"]
		match String(e["state"]):
			"wait":
				if h >= float(e["go"]):
					e["state"] = "in"
					e["path"] = path_in(n.p)
					_walk(n, e["path"])
			"in":
				var at_door := _along(n, e["path"])
				if at_door or force or h >= ALL_IN or (h >= ALL_UNSEEN and not G.sees(n.p)):
					if at_door:
						tally["door"] += 1
					else:
						tally["clock"] += 1
						if G.sees(n.p):
							tally["clock_seen"] += 1
					if gone_in.size() < size():
						gone_in.append((n.look_data as Dictionary).duplicate(true))
					_drop(n)
					crowd.erase(e)
			"out":
				if _along(n, e["path"]):
					e["state"] = "linger"
					e["leave"] = G.time + randf_range(LINGER[0], LINGER[1])
					n.still = false
					n.home = e["spot"]
			"linger":
				if G.time >= float(e["leave"]):
					e["state"] = "leave"
					e["path"] = away(n.p)
					_walk(n, e["path"])
			"leave":
				var there := _along(n, e["path"])
				if (not G.sees(n.p) and ((n.p as Vector2).distance_to(G.player.p) > CROWD_AWAY or there)) or force:
					_drop(n)
					crowd.erase(e)
	if h >= GO_IN[0] and h < OUT[0]:              # (nobody waits once they are going in)
		for e in crowd.duplicate():
			if String(e["state"]) == "wait" and (force or h >= ALL_IN):
				_drop(e["n"])
				crowd.erase(e)

## the way off: to the street's middle line, and along it to one of its ends
func away(from: Vector2) -> Array:
	var ax: PackedVector2Array = G.world.salv_atrio._axis
	if ax.size() < 2:
		return [from]
	var k := 0
	for i in range(ax.size()):
		if ax[i].distance_to(from) < ax[k].distance_to(from):
			k = i
	var out: Array = []
	var step := 1 if randf() < 0.5 else -1
	var i := k
	while i >= 0 and i < ax.size():
		out.append(ax[i])
		i += step
	return out

func _person(at: Vector2, who: Dictionary = {}):
	var look: Dictionary = who.duplicate(true) if not who.is_empty() else _look()
	var n = G.spawn_neighbour(at, false, look)
	n.home = at
	n.set_meta("misa_gente", true)
	n.sync()
	return n

## a look for one of the crowd: an old woman most likely, in what they would wear to it
func _look() -> Dictionary:
	var voice: String = CROWD_MIX.pick_random()
	var look: Dictionary = G._neighbour_look(voice)
	for k in ["carro", "carro_color", "carro_dibujo"]:          # (nobody takes the shopping trolley to mass)
		look.erase(k)
	var kinds: Array = range(G.NEIGHBOUR_VOICES.size()).filter(func(k): return G.NEIGHBOUR_VOICES[k] == voice)
	look["voice_i"] = kinds.pick_random()
	RopaS.sunday(look, voice)
	return look

func _drop(n) -> void:
	if n == null or not is_instance_valid(n):
		return
	G.npcs.erase(n)
	n.queue_free()

## off along `path`: each point their spot to walk back to (game.gd: those with a place to keep go to it)
func _walk(n, path: Array) -> void:
	var fine: Array = _legs(n.p, path)
	path.clear()
	path.append_array(fine)
	n.still = true
	n.state = "idle"
	if not path.is_empty():
		n.home = path[0]

## the way cut into legs of LEG metres at most, from where they stand
func _legs(from: Vector2, path: Array) -> Array:
	var out: Array = []
	var a := from
	for q in path:
		var b: Vector2 = q
		var k: int = maxi(1, ceili(a.distance_to(b) / LEG))
		for i in range(1, k + 1):
			out.append(a.lerp(b, float(i) / float(k)))
		a = b
	return out

## every frame, for those on their way: on to the next point once near this one, and a step aside when stuck
func walk_tick(dt: float) -> void:
	if not on or (M.escena != null and M.escena.on):
		return
	for e in crowd:
		if is_instance_valid(e["n"]) and String(e.get("state", "")) in ["in", "out", "leave"]:
			_advance(e["n"], e["path"], e, dt)
	for id in held:
		var rec: Dictionary = held[id]
		var n = G.named.get(id)
		if n != null and is_instance_valid(n) and String(rec["stage"]) in ["in", "out"]:
			_advance(n, rec["path"], rec, dt)
	if _priest == "going":
		var pn = G.named.get(PRIEST)
		if pn != null and is_instance_valid(pn):
			_advance(pn, _priest_path, _priest_rec, dt)

func _advance(n, path: Array, rec: Dictionary, dt: float) -> void:
	if path.is_empty() or (G.dlg != null and G.dlg.get("from") == n):
		return
	while path.size() > 1 and (n.p as Vector2).distance_to(path[0]) < NEXT:
		path.pop_front()
	n.home = path[0]
	# between the posts (a metre from one to the next; two may meet in a gap): whoever a post or the one ahead has held
	# for HELD seconds is carried on at a walk until past them: what game.gd's step leaves short of it. You in their way they
	# wait for, YIELD seconds, then past you at the same walk (they shoulder you aside as anybody does, game.gd): before its
	# 1.5 s, or it would put them on their next point in a hop
	if dt > 0.0 and ((n.p as Vector2).distance_to(mouth(0)) < POSTS or (n.p as Vector2).distance_to(mouth(1)) < POSTS):
		if not (rec.get("zp") is Vector2):
			rec["zp"] = n.p
			rec["zw"] = n.p
			rec["zt"] = 0.0
			rec["carry"] = false
		else:
			var stepped: float = (n.p as Vector2).distance_to(rec["zp"])
			rec["zt"] = float(rec["zt"]) + dt
			if float(rec["zt"]) >= HELD:
				rec["carry"] = bool(rec["carry"]) or (n.p as Vector2).distance_to(rec["zw"]) < WALK * float(rec["zt"]) * 0.3
				rec["zw"] = n.p
				rec["zt"] = 0.0
			var by_you: bool = (G.player.p as Vector2).distance_to(n.p) <= 1.2
			rec["zy"] = float(rec.get("zy", 0.0)) + dt if by_you and bool(rec["carry"]) else 0.0
			if bool(rec["carry"]) and (n.p as Vector2).distance_to(path[0]) > WALK * dt and (not by_you or float(rec["zy"]) >= YIELD):
				if stepped < WALK * dt:
					n.p = (n.p as Vector2) + ((path[0] as Vector2) - (n.p as Vector2)).normalized() * (WALK * dt - stepped)
				n.wstuck = 0.0
			rec["zp"] = n.p
	elif rec.has("zp"):
		for k in ["zp", "zw", "zt", "carry", "zy"]:
			rec.erase(k)
	rec["st"] = float(rec.get("st", 0.0)) + dt
	if float(rec["st"]) < STUCK_T:
		return
	var last = rec.get("last")
	if last is Vector2 and (n.p as Vector2).distance_to(last) < 0.2 and (n.p as Vector2).distance_to(path[0]) > 0.6:
		var here: Vector2 = n.p
		var again: bool = rec.get("aside_at") is Vector2 and here.distance_to(rec["aside_at"]) < 0.6
		var tried: int = int(rec.get("aside_n", 0)) if again else 0
		if again and path.size() > 1 and rec.get("aside_pt") is Vector2 and (path[0] as Vector2) == (rec["aside_pt"] as Vector2):
			path.pop_front()                      # (the step aside that went nowhere: not kept on the way)
		var dir: Vector2 = ((path[0] as Vector2) - here).normalized()
		var k: int = int(rec.get("side", 0)) + 1
		rec["side"] = k
		var side := Vector2(-dir.y, dir.x) * (1.0 if k % 2 == 1 else -1.0)
		var at: Vector2 = here + side * ASIDE + dir * 0.3
		if not _open(at):
			at = here - side * ASIDE + dir * 0.3
		var shut: bool = not _open(at)
		# out on the brick, past the posts: with no open ground to either side, both tried, or their spot this near (somebody
		# on it, a wall by it), here will do. (A step aside into a wall: game.gd put them in it, the wall threw them back.)
		if String(rec.get("state", rec.get("stage", ""))) == "out" and local(here).y < BRICK \
				and (shut or tried >= 2 or (path.size() == 1 and here.distance_to(path[0]) < SETTLE)):
			settled.append([local(path[path.size() - 1]), local(here), _in_the_way(path[path.size() - 1], n)])
			rec["spot"] = here
			path.clear()
			path.append(here)
			n.home = here
			rec["st"] = 0.0
			rec["last"] = here
			return
		if not shut:
			path.push_front(at)
			n.home = at
			rec["aside_pt"] = at
		rec["aside_at"] = here
		rec["aside_n"] = tried + 1
	rec["st"] = 0.0
	rec["last"] = n.p

## open ground for a figure at `p`: no wall, post, planter nor furniture (as make_spots asks of the spots)
func _open(p: Vector2) -> bool:
	var q3 := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	q3.shape = ball
	q3.collision_mask = MASK
	q3.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, MapData.foot(p) + 0.95, p.y))
	return G.world.get_world_3d().direct_space_state.intersect_shape(q3, 1).is_empty()

## what is in the way within `r` of `p` (the self-test's word on what a walker hit): each body, whose it is and where
func _what(p: Vector2, r := 0.6) -> String:
	var q3 := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = r
	q3.shape = ball
	q3.collision_mask = MASK
	q3.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, MapData.foot(p) + 0.95, p.y))
	var out: Array = []
	for hit in G.world.get_world_3d().direct_space_state.intersect_shape(q3, 6):
		var c = hit.get("collider")
		if c == null or not (c is Node3D):
			continue
		var who: Node = c
		var names: Array = []
		for _k in range(3):
			if who == null:
				break
			var sc = who.get_script()
			names.append(String(who.name) + ("<" + String(sc.resource_path).get_file() + ">" if sc != null else ""))
			who = who.get_parent()
		out.append("/".join(names) + " at " + str(local(Vector2((c as Node3D).global_position.x, (c as Node3D).global_position.z))))
	return "nothing" if out.is_empty() else "; ".join(out)

## who stands nearest `q`, but for `n` (the self-test's word on why one stopped short)
func _in_the_way(q: Vector2, n) -> String:
	var best := "nobody"
	var d := 3.0
	for o in G.npcs + G.named.values() + [G.player]:
		if o != null and is_instance_valid(o) and o != n and o.visible and (o.p as Vector2).distance_to(q) < d:
			d = (o.p as Vector2).distance_to(q)
			best = "%s at %.2f m" % ["you" if o == G.player else (String(o.id) if String(o.id) != "" else ("one of the mass" if o.has_meta("misa_gente") else "a neighbour")), d]
	return best

## true once at its end
func _along(n, path: Array) -> bool:
	if path.is_empty():
		return true
	if (n.p as Vector2).distance_to(path[0]) < REACH:
		path.pop_front()
		if path.is_empty():
			return true
		n.home = path[0]
	return false

func _put(n, to: Vector2, h = null) -> void:
	n.on_feet()
	n.p = to
	n.global_position = MapData.at(to, MapData.foot(to) - MapData.height(to))
	n.state = "idle"
	n.reset_physics_interpolation()
	n.home = to
	if h != null:
		n.h = float(h)
	n.sync()

# ---------------- those with a name ----------------
func _named_sync(h: float, force: bool) -> void:
	var b: Array = M.bounds()
	for id: String in attendees():
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			held.erase(id)
			continue
		if G.talk_npc == n or (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
			continue
		if G.rondas != null and G.rondas.wanted(n):
			held.erase(id)                            # (a mission wants them: theirs, not the mass's)
			continue
		var rec = held.get(id)
		if rec != null and bool(rec.get("keeper", false)) and G.get("paseos") != null and G.paseos != null and not G.paseos.out(n):
			held.erase(id)                            # (her shop opens, or a mission fetches her: paseos.gd's)
			continue
		if h >= GO_IN[0] and h < OUT[0]:
			if rec == null:
				if id == "vasile" and h < PRIEST_IN:
					continue                          # (begging at the doorway until the last moment)
				if n.walker or (n.p as Vector2).distance_to(b[0]) > float(b[1]) + 8.0 or not calls(id):
					continue                          # (not at it: they stay where they are)
				rec = {"stage": "in", "path": path_in(n.p), "keeper": G.eventos._keepers.has(id)}
				held[id] = rec
				_hold(id, n.p)
				_walk(n, rec["path"])
			if String(rec["stage"]) == "in" and (_along(n, rec["path"]) or force or h >= ALL_IN or (h >= ALL_UNSEEN and not G.sees(n.p))):
				_inside(id, n, rec)
		elif rec != null:
			match String(rec["stage"]):
				"inside":
					if not rec.has("at"):
						rec["at"] = randf_range(OUT[0] + 0.02, OUT[1])
					if h >= float(rec["at"]) or force:
						var to = guest_spot(id)
						if not (to is Vector2):
							to = pick(false)
						if to == Vector2.INF:
							to = mouth()
						_put(n, door())
						rec["stage"] = "out"
						rec["spot"] = to
						rec["path"] = path_out(to)
						_walk(n, rec["path"])
						if force or (G.player.p as Vector2).distance_to(door()) > DOOR_FAR:
							_put(n, to)
							(rec["path"] as Array).clear()
				"out":
					if _along(n, rec["path"]):
						held.erase(id)
						n.still = id == "vasile"
						n.home = rec["spot"]
						_let_go(id, rec["spot"], id == "vasile")

## in: standing at the foot of the nave, by the door, until the mass's scene sits them (the next delivery: Paca at
## the front, «alante se oye mejor»; Maruja at the back, «Yo me pongo en el último banco»)
func _inside(id: String, n, rec: Dictionary) -> void:
	var d = G.world.get("iglesia_dentro")
	var at: Vector2 = door()
	var face = null
	if d != null and not (d.back_spots as Array).is_empty():
		var k: int = held.keys().filter(func(o): return String((held[o] as Dictionary).get("stage", "")) == "inside").size()
		var bs: Array = d.back_spots
		var ring: int = floori(float(k) / float(bs.size()))
		at = (bs[k % bs.size()] as Vector2) + Vector2(0.65 * ring, 0.0).rotated(float(k) * 2.4)
		face = float(d.altar_h) + PI if d.get("altar_h") != null else null
	elif d != null and not (d.pews as Array).is_empty():
		var rows: Array = d.pews.map(func(p): return int(p["row"]))
		var last: int = rows.max()
		var want_row: int = 0 if id == "paca" else (last if id == "maruja" else randi_range(1, maxi(1, last - 1)))
		var best := -1
		for i in range(d.pews.size()):
			if best < 0 or absi(int(d.pews[i]["row"]) - want_row) < absi(int(d.pews[best]["row"]) - want_row) or (int(d.pews[i]["row"]) == int(d.pews[best]["row"]) and randf() < 0.5):
				best = i
		for _k in range(8):
			var q: Vector2 = d.pew_place(best, randi_range(0, maxi(0, int(d.pews[best]["n"]) - 1)))
			if not held.keys().any(func(o): return o != id and G.named.has(o) and (G.named[o].p as Vector2).distance_to(q) < 0.5):
				at = q
				break
		face = float(d.pews[best]["h"])
	_put(n, at, face)
	n.still = true
	rec["stage"] = "inside"
	rec["spot"] = at
	_hold(id, at)

## their records with whoever brings them (rondas.gd, eventos.gd's guests and keepers) held where they are
func _hold(id: String, at: Vector2) -> void:
	var E = G.eventos
	for book in [E._guests, E._keepers]:
		if (book as Dictionary).has(id):
			book[id]["until"] = INF
			book[id]["p"] = at
	if G.rondas != null and G.rondas.ROUNDS.has(id):
		G.rondas._at[id] = {"kind": "evento", "p": at, "until": INF}

## ...and handed back: their spot theirs for a while, then as ever
func _let_go(id: String, at: Vector2, keep: bool) -> void:
	var until: float = INF if keep else G.time + randf_range(STAY[0], STAY[1])
	var E = G.eventos
	for book in [E._guests, E._keepers]:
		if (book as Dictionary).has(id):
			book[id]["until"] = until
			book[id]["p"] = at
	if G.rondas != null and G.rondas.ROUNDS.has(id):
		G.rondas._at[id] = {"kind": "evento", "p": at, "until": until}

## at the doorway from seven; in last; out first, until two (rondas.gd leaves him be: it is his "home" hours until
## one, and after it the mass calls him, kept there by his record)
func _priest_sync(h: float, force: bool) -> void:
	var n = G.named.get(PRIEST)
	if n == null or not is_instance_valid(n):
		return
	if G.talk_npc == n or (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
		return
	if G.rondas != null and G.rondas.wanted(n):
		if _priest != "":
			_priest = ""
			G.rondas._at.erase(PRIEST)
		return
	var at := portal()
	var face: float = _face_out()
	if h < PRIEST_IN:
		if _priest == "going" and _along(n, _priest_path):
			_priest = "portal"
		if _priest != "portal" and (force or (not G.sees(n.p) and not G.sees(at))):
			_put(n, at, face)
			_priest = "portal"
		elif _priest == "":
			_priest_path = path_in(n.p)
			_priest_path[_priest_path.size() - 1] = at          # (to the doorway's side, not into it)
			_walk(n, _priest_path)
			_priest = "going"
		n.still = true
		if _priest == "portal":
			n.home = at
	elif h < OUT[0]:
		if _priest != "inside":
			var d = G.world.get("iglesia_dentro")
			var to: Vector2 = d.sede_spot if d != null and d.get("sede_spot") is Vector2 else door()
			if force or (n.p as Vector2).distance_to(door()) < 3.0 or not G.sees(n.p) or h >= ALL_IN:
				_put(n, to, float(d.sede_h) if d != null and d.get("sede_h") != null else null)
				n.still = true
				_priest = "inside"
			elif _priest == "portal":
				_walk(n, [door()])
	else:
		if _priest != "out":
			_put(n, door(), face)                         # (out of the doorway, and a step to its side)
			n.home = at
			n.still = true
			_priest = "out"
			if G.rondas != null:
				G.rondas._at[PRIEST] = {"kind": "evento", "p": at, "until": INF}

## the way out of the doorway, west, away from the church
func _face_out() -> float:
	var away: Vector2 = door() - _ch().spot(0.0, -11.2)
	return atan2(away.x, away.y)

# ---------------- what they say ----------------
## Dolores, Feliciano, Vasile and Eduț at it (eventos.gd guest_talk): their word about the mass every other time,
## their own talk in between; Vasile's asking for the pack on you, and who he is, first; Eduț, once he has owned up,
## no act with you (his own talk)
func guest_talk(id: String, n, chat_only := false) -> bool:
	if not (id in GUEST_TALK) or not on:
		return false
	if id == "vasile" and (chat_only or G.get("vasile") == null or G.vasile == null or not G.stats.has("vasile_hola") or G.vasile.packs() > 0):
		return false
	if id == "edut" and G.stats.has("edut_verdad"):
		return false
	return _say(id, n, id + "_misa")

## Don Anselmo (eventos.gd talk): before it, at the doorway; after it, the same; every other time, his own talk
func talk(n) -> bool:
	if not on or n == null or String(n.id) != PRIEST or M.phase() == "":
		return false
	if G.rondas != null and G.rondas.wanted(n):
		return false
	var b: Array = M.bounds()
	if (n.p as Vector2).distance_to(b[0]) > float(b[1]) + 8.0:
		return false
	var ph: String = M.phase()
	if ph == "llegan" or ph == "lleno":
		return _say(PRIEST, n, "anselmo_misa_antes")
	if ph == "salen":
		return _say(PRIEST, n, "anselmo_misa_despues")
	return false

func _say(id: String, n, key: String) -> bool:
	if Loc.raw(key) == null:
		return false
	var k: int = int(_talks.get(key, 0))
	_talks[key] = k + 1
	if k % 2 == 1:
		return false
	var pool: Array = Loc.t(key)
	var lines: Array = pool[0] if not pool.is_empty() and pool[0] is Array else pool
	G.say(n.shown_name(), lines, n.voice)
	return true

# ---------------- for the self-test ----------------
## how many are outside the church now: the crowd, and those with a name at it who are not inside
func outside() -> int:
	var b: Array = M.bounds()
	var k: int = crowd.filter(func(e): return is_instance_valid(e["n"])).size()
	for id in attendees() + [PRIEST]:
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			continue
		if (id == PRIEST and _priest == "inside") or String((held.get(id, {}) as Dictionary).get("stage", "")) == "inside":
			continue
		if (n.p as Vector2).distance_to(b[0]) <= float(b[1]) + 8.0:
			k += 1
	return k
