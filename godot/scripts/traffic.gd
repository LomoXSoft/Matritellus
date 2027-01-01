extends Node
## Neighbours out driving. A dozen cars cruise the streets around the player: they keep to the right and follow the
## road from junction to junction. They appear a little way off and are removed when left far behind.
##
## Now and then one of them is a patrol car of Los Pitufos on its beat: it drives like anybody else, but if it sees
## you with a turbo lit it comes after you there and then (game.gd asks, police.gd takes the car over).
##
## How they cope with what is in the way:
##   people                 in the road: they stop, wait, and lean on the horn (people on the pavement are left alone)
##   a car going their way  they follow it at its speed
##   something standing     (a parked car, a trailer, a car that has given up) they pull out round it on whichever
##                          side has room, slowly, after letting anything coming the other way go by
##   no room either side    they wait a few seconds, then turn round and go back the way they came
##   wedged                 if they are trying to move and are not moving, they back off a little with the wheels
##                          turned and try again; a target behind them is reached with a three-point turn

const CarS = preload("res://scripts/car.gd")
const NpcS = preload("res://scripts/npc.gd")
## Far off, a neighbour's car goes along its lane on its own, without the physics (the user, 17 Nov 2026: "Si, coches
## lejanos sin física completa"; a car driving cost the engine about half a millisecond a tick wherever it was): this far
## from you, or this far when it is out of the picture; and back to a real car nearer than RAILS_BACK, or than
## RAILS_FROM - 20 in the picture. Never the tow truck on a job, one with somewhere to be, or yours on autopilot.
const RAILS_FROM := 110.0
const RAILS_HIDDEN := 70.0
const RAILS_BACK := 60.0
var rails := true               # (the self-test's --perfil turns it off to compare)
var probe_no_tick := false      # (--perfil --motor: the traffic's tick not run at all, the cars left where they are)
var probe_rail_still := false   # (--perfil --motor: the cars along their lane worked out but not moved)
var probe_us := {}              # (--perfil --motor: microseconds spent in each part of the tick, summed)
## The optimisation pass of 3 Dec 2026 (the user: «el juego ahora corre fatal en mi PC»; --perfil --motor in the Plaza: the
## traffic's tick 0.9 ms, 60 times a second, for ten cars all going along their lanes far off): what there is to run
## into is only gathered once a car is actually driven this tick, the neighbours in it only within OBS_REACH of you,
## and a car along its lane out of the picture is moved about fifteen times a second (in bigger steps), not every
## tick. `lean` false is the tick as it was, for the self-test to compare.
var lean := true
const OBS_REACH := RAILS_FROM + 40.0
const RAIL_UNSEEN_STEP := 0.066
var probe_on := false          # (set by --perfil --motor: only then is the tick timed in parts)
var _pk := ""
var _pt := 0
func _probe_to(k: String) -> void:
	if not probe_on:
		return
	var now := Time.get_ticks_usec()
	if _pk != "":
		probe_us[_pk] = float(probe_us.get(_pk, 0.0)) + (now - _pt)
	_pk = k
	_pt = now
const MAX_CARS := 10            # (14 until 17 Nov 2026: each car driving costs about half a millisecond a frame; the user, measured: "Baja y vuelve a medir")
const CRUISE := 9.0
const STUCK_FOR := 30.0        # seconds getting nowhere before the driver gives up and rings for the tow truck
const PERSON := 1
const VEHICLE := 0
const FIXED := 2

var game
var list: Array = []          # {car, a, b, wait, honk, lat, stuck, rev, rs, tries}
var _spawn_t := 2.0
var _pool: Array = []         # cars left far behind, put away to be used again (building one from nothing takes several
                              # milliseconds -- a hitch every time a neighbour drove into view)
const POOL := 10
var _warm: Array = []         # one of each kind never pooled (patrol cars, the tow truck), built while loading and kept hidden (prewarm)
var max_cars := MAX_CARS        # (the graphics option "traffic": fewer when it is light)
var _obs: Array:              # full snapshot for the self-test, parked obstacles first
	get:
		return _still + _moving
var _moving: Array = []       # [position, radius, velocity, kind, owner], rebuilt every driving tick
var _still: Array = []        # sleeping cars and trailers, rebuilt every 30 ticks
var _still_t := 0
const CELL := 38.0
var lights = null               # the crossroads' traffic lights, once built (semaforos.gd): where a car must stop
var _cells := {}              # by map cell (Vector2i -> Array), so each car only looks at its surroundings
var _still_cells := {}        # same lifetime as _still, even if an entry wakes up between two snapshots
var split_index := not OS.get_cmdline_user_args().has("--trafico-indice-entero")

const Brofost = preload("res://scripts/brofost.gd")
const Primo = preload("res://scripts/primo.gd")
const Gaseosas = preload("res://scripts/gaseosas.gd")
var brofost: Brofost
var primo: Primo
var gaseosas: Gaseosas
const Refuse = preload("res://scripts/basuras.gd")
var basuras: Refuse
# Keep the two topic queues between night shifts, even if the truck despawns.
var refuse_topics := [[],[]]

func setup(game_) -> void:
	game = game_
	brofost = Brofost.new(game)
	primo = Primo.new(game)
	gaseosas = Gaseosas.new(game)

## While the game loads: a car of each of the commoner makes, built and put away, so that the first ones to drive into
## view do not have to be built there and then (that was a hitch each time).
func prewarm() -> void:
	# All traffic already supports an empty pool. On small devices avoid
	# constructing 15 hidden cars and their drivers alongside the town.
	if Settings.compact_memory:
		return
	for kind in ["panda", "panda", "cuatrolatas", "cuatrolatas", "z15", "z15", "z15", "tractor", "yondir", "tunero", "edison", "julietta"]:
		var c = CarS.new()
		game.add_child(c)
		c.setup(kind, 0, Vector2(0, -5000), 0.0)
		c.seat(game.driver_look(), 0, true)       # (their driver as one mesh: car.gd flatten)
		_put_away(c)
	# One each of those never put back in the pool (Los Pitufos on their beat, three spawns in ten; the Tricornios; the
	# tow truck): built once here, kept out of sight, so that the first of each out on the road is not built from
	# nothing in the middle of the game -- a hitch of about 22 ms (measured 17 Nov 2026, "--tirones": traffic 22.5).
	for kind in ["pitufo", "tricornio", "grua"]:
		var c = CarS.new()
		game.add_child(c)
		c.setup(kind, 0, Vector2(0, -5000), 0.0)
		c.seat(game.officer_look(kind) if (kind == "pitufo" or kind == "tricornio") else game.driver_look(), 0, true)
		c.visible = false
		c.set_speed(Vector2.ZERO)
		c.place(Vector2(-6000.0 - (_pool.size() + _warm.size()) * 12.0, -6100.0), 0.0)
		c.doze(true)
		_warm.append(c)

## Whether this car goes along its lane on its own this tick (and if so, it is moved): far off, or out of the picture a
## little nearer. Coming back near, it is a real car again with the speed it had -- once it is clear of every other car.
func _rails(e: Dictionary, c, cp: Vector2, far: float, dt: float) -> bool:
	var on: bool = e.has("rail")
	if not rails or e.get("auto", false) or e.has("job") or not (e.get("route", []) as Array).is_empty():
		if on:
			_off_rails(e, c)
		return false
	var seen: bool = game.cam != null and game.cam.is_position_in_frustum(Vector3(cp.x, c.global_position.y + 1.0, cp.y))
	if not seen and not game.other_cams.is_empty():      # (split screen: in any player's picture)
		seen = game.in_other_view(Vector3(cp.x, c.global_position.y + 1.0, cp.y))
	e["rail_seen"] = seen
	var want: bool
	if on:
		want = not (far < RAILS_BACK or (seen and far < RAILS_FROM - 20.0))
		if not want and not room_for_car(cp, c.spec["len"], c):
			want = true                               # (it would land on top of another: one more tick along the lane)
	else:
		want = far > RAILS_FROM or (far > RAILS_HIDDEN and not seen)
	if not want:
		if on:
			_off_rails(e, c)
		return false
	if not on:
		e["rail"] = maxf(4.0, c.forward_speed())
		c.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		c.freeze = true
		c.set_physics_process(false)
	_rail_move(e, c, cp, dt)
	return true

func _off_rails(e: Dictionary, c) -> void:
	var v: float = float(e.get("rail", 0.0))
	e.erase("rail")
	c.freeze = false
	c.set_physics_process(true)
	var f := Vector3(sin(c.h), 0.0, cos(c.h))
	c.linear_velocity = f * v
	c.angular_velocity = Vector3.ZERO

func room_for_car(cp: Vector2, length_m: float, c = null) -> bool:
	var room := length_m * 0.5 + 2.2
	for o in game.cars:
		if is_instance_valid(o) and o != c and o.visible and (o.p as Vector2).distance_squared_to(cp) < room * room:
			return false
	for o in list:
		var oc = o["car"]
		if oc != c and is_instance_valid(oc) and (oc.p as Vector2).distance_squared_to(cp) < room * room:
			return false
	return true

## how many are going along their lane just now (the self-test)
func on_rails() -> int:
	return list.filter(func(e): return e.has("rail")).size()

## along its lane at its own pace, slowing for one going the same way just ahead; at the junction the usual choice of
## the way on is made (tick), and it carries on from there
func _rail_move(e: Dictionary, c, cp: Vector2, dt: float) -> void:
	var from: Vector2 = MapData.nodes[e["a"]]
	var to: Vector2 = MapData.nodes[e["b"]]
	var d := to - from
	var length := d.length()
	if length < 0.01:
		return
	var u := d / length
	var rightv := Vector2(-u.y, u.x)
	var s = MapData.seg_between(e["a"], e["b"])
	var hw: float = MapData.fitted_hw(s) if s != null else 3.0
	var lane := clampf(hw * 0.3, 0.6, 1.25)
	var along := (cp - from).dot(u)
	var want: float = CRUISE * float(e.get("pace", 1.0)) * (0.7 if c.spec.get("tractor", false) else 1.0)
	for o in list:
		if o == e or o["a"] != e["a"] or o["b"] != e["b"] or not is_instance_valid(o["car"]):
			continue
		var oa: float = ((o["car"].p as Vector2) - from).dot(u)
		if oa > along and oa - along < 9.0:
			want = 0.0
	var v: float = move_toward(float(e["rail"]), want, 4.0 * dt)
	e["rail"] = v
	along = minf(length, along + v * dt)
	var pos := from + u * along + rightv * lane
	var up := MapData.normal(pos)
	var fwd := Vector3(u.x, 0.0, u.y)
	fwd = (fwd - up * fwd.dot(up)).normalized()
	if probe_rail_still:
		return
	c.global_transform = Transform3D(Basis(up.cross(fwd), up, fwd), MapData.at(pos, 0.12))

## A car out of use: invisible, out of the physics, and out of the town altogether (left where it was, it was an
## invisible wall in the street)
func _put_away(c) -> void:
	if c.freeze and c.freeze_mode == RigidBody3D.FREEZE_MODE_KINEMATIC and not c.dozing:
		c.freeze = false                          # (it was going along its lane: _rails)
		c.set_physics_process(true)
	c.visible = false
	c.set_speed(Vector2.ZERO)
	c.place(Vector2(-6000.0 - _pool.size() * 12.0, -6000.0), 0.0)
	c.doze(true)
	_pool.append(c)

func clear() -> void:
	if basuras != null:
		basuras.reset()
		basuras = null
	if brofost != null and not brofost.taken:
		brofost.reset()
	if primo != null and not primo.taken:
		primo.reset()
	if gaseosas != null and not gaseosas.taken:
		gaseosas.reset()
	if game.recadera.neighbour != null:
		game.recadera.neighbour.reset()
		for slot in game.recadera.youth:
			slot.reset()
		for delivery in game.recadera.couriers:
			delivery.reset()
	_still_t = 0
	for e in list:
		if not e.get("auto", false):             # (the player's own car on autopilot is not ours to scrap)
			e["car"].queue_free()
	list.clear()
	for c in _pool:
		if is_instance_valid(c):
			c.queue_free()
	_pool.clear()

## the string of junctions from one place to another. legal: down no one-way street the wrong way, as the autopilot goes
## (unless there is no other way there); without it, as the cars on a job do, the shortest.
func route_nodes(from: Vector2, to: Vector2, legal := false) -> Array:
	var out: Array = [MapData.nearest_node(from)]
	if legal:
		var ids: Array = MapData.node_path(out[0], MapData.nearest_node(to), func(a: int, b: int) -> bool:
			return MapData.one_way_says(a, b) >= 0 and MapData.drivable(MapData.seg_between(a, b)))
		if not ids.is_empty():
			return ids
	for q in MapData.path(from, to):
		var n: int = MapData.nearest_node(q)
		if n == out[-1]:
			continue
		var s = MapData.seg_between(out[-1], n)
		if s != null and MapData.drivable(s):
			out.append(n)
	return out

## The autopilot: takes a car that is already out there (the player's) and drives it like any neighbour's, to `goal`
## if there is one and wherever the road goes if not. Returns its entry, or {} if the car is not on a street.
func adopt(c, goal = null) -> Dictionary:
	var r: Dictionary = MapData.nearest_road(c.p)
	if r.is_empty() or (r["p"] as Vector2).distance_to(c.p) > 9.0 or not MapData.drivable(r["seg"]):
		return {}
	var s = r["seg"]
	var a: int = s.na
	var b: int = s.nb
	var facing := Vector2(sin(c.h), cos(c.h))
	var flip: bool = (s.b - s.a).dot(facing) < 0.0          # by default, the way the car is pointing
	if goal != null:                                        # ...unless there is somewhere to be: then the shorter way round
		var best := INF
		for end in [[s.nb, false], [s.na, true]]:
			var at: Vector2 = MapData.nodes[end[0]]
			var far: float = c.p.distance_to(at)
			var last := at
			for n in route_nodes(at, goal, true):
				far += MapData.nodes[n].distance_to(last)
				last = MapData.nodes[n]
			if MapData.one_way_says(s.na if end[0] == s.nb else s.nb, end[0]) < 0:
				far += 500.0                                # (the wrong way down a one-way street: only if there is no other)
			if (at - c.p).dot(facing) < 0.0:
				far += 25.0                                 # (turning round costs something)
			if far < best:
				best = far
				flip = end[1]
	if flip:
		a = s.nb
		b = s.na
	var e := {"car": c, "a": a, "b": b, "wait": 0.0, "honk": 0.0, "lat": 1.0, "stuck": 0.0, "rev": 0.0, "rs": 1.0, "tries": 0, "auto": true, "pace": 1.3}
	if goal != null:
		e["route"] = route_nodes(MapData.nodes[b], goal, true).slice(1)
	list.append(e)
	return e

func release(e: Dictionary) -> void:
	list.erase(e)

## Ambient traffic can try again on the next spawn. Scripted drivers choose
## their own sites and expect a car back even when repositioning it immediately.
func add(kind: String, hex: int, a: int, b: int, check_room := false) -> Dictionary:
	var u: Vector2 = (MapData.nodes[b] - MapData.nodes[a]).normalized()
	var start: Vector2 = MapData.nodes[a] + Vector2(-u.y, u.x)
	if check_room and not room_for_car(start, CarS.SPECS[kind]["len"]):
		return {}
	var c = null
	for old in _pool:                            # one of that make that was put away, if there is one (any colour: hex 0)
		if is_instance_valid(old) and old.kind == kind and hex == 0:
			c = old
			break
	_pool = _pool.filter(func(o): return is_instance_valid(o) and o != c)
	if c != null:
		c.doze(false)
		c.visible = true
		c.repair()
		c.flip_told = false
		c.last_impact = 0.0
		c.place(start, atan2(u.x, u.y))
		c.reset_physics_interpolation()
	else:
		c = CarS.new()
		game.add_child(c)
		c.setup(kind, hex, start, atan2(u.x, u.y))
		c.seat(game.officer_look(kind) if (kind == "pitufo" or kind == "tricornio") else game.driver_look(), 0, true)
	var e := {"car": c, "a": a, "b": b, "wait": 0.0, "honk": 0.0, "lat": 1.0, "stuck": 0.0, "rev": 0.0, "rs": 1.0, "tries": 0}
	list.append(e)
	return e

## A car with somewhere to be (the tow truck on its way to a breakdown, a patrol car, the delivery lorry) held up by
## a parked car it cannot get round, in a narrow street or on a corner: if nobody is looking, the parked car goes.
## They are put about the town at random, and now and then one is left where nothing bigger fits past -- the truck
## and the lorry sat behind one for minutes (found by the Pretil session, 15 November 2026).
func _clear_parked(car) -> void:
	if car == null or not is_instance_valid(car) or not game.cars.has(car) or car == game.in_car or car == game.paca_car or car.running or car.has_meta("keep"):      # ("keep": there on purpose, aceite_saltos.gd's tractors)
		return
	if game.sees(car.p):
		return
	game.cars.erase(car)
	car.queue_free()
	_still_t = 0                                 # (gone: not to be braked for any more)

## Streets closed to the town's traffic for a while: the delivery lorry's way across town, while Don Luis's errand
## is on (the user's idea, 15 November 2026: it got stuck behind neighbours and parked cars in the narrow streets).
## Keys are the two ends of a stretch, either way round (closed_key). No new car comes out on them, and those on them
## are taken away when nobody is looking.
var closed := {}
# Los cortes móviles se retiran sin tocar los de carreras, Mototruca o Sabotaje.
var parade := {}
# ...and the stretch the footbridge by the square lies across when it rains (pasarela.gd): that one stops cars for real
var swung := {}
static func closed_key(a: int, b: int) -> int:
	return mini(a, b) * 100000 + maxi(a, b)

func is_closed(a: int, b: int) -> bool:
	if closed.is_empty() and parade.is_empty() and swung.is_empty(): return false
	var key := closed_key(a, b)
	return closed.has(key) or parade.has(key) or swung.has(key)

## Cars driven by somebody else that the town's must see all the same (xandro.gd's rivals and its tractor, which are not
## in game.cars): set and cleared by whoever drives them.
var extra: Array = []

## The town's one-way streets, as the map's source has them (OpenStreetMap's "oneway", kept by the bake: the user,
## 16 November 2026, instead of putting the traffic right street by street), roundabouts and the motorway's two
## carriageways among them. Where the source says nothing, a street too narrow for two cars to pass is one way as before
## (the user, 15 November 2026: they met nose to nose in it and stuck), its way fixed from its lower-numbered end.
## Only the neighbours keep to it: you, the police after you and the cars on a job go where they must. And at a corner
## with no way on that is allowed, a car turns round as it always did.
const ONE_WAY_HW := 2.4                      # half-widths under this: a street under 4.8 m
func one_way_ok(a: int, b: int) -> bool:
	var says: int = MapData.one_way_says(a, b)
	if says != 0:
		return says > 0
	var s = MapData.seg_between(a, b)
	if s == null or MapData.fitted_hw(s) >= ONE_WAY_HW:
		return true
	return a < b

## Keep the road clear for the opening conversation and Paca’s first garage departure.
const QUIET_STREET := "Calle de Alemania"
func quiet(s) -> bool:
	if MapData.town != "":                       # (Camuñas: its streets paved in setts and brick are for whoever walks -- the user in
		return s != null and int(s.road.get("paved", 0)) == 3      #  Coconia, 7 Dec 2026: "toda la zona del reloj y la iglesia es peatonal")
	return s != null and String(s.road["n"]) == QUIET_STREET and (game.si <= 0 or game.porton.pending() or game.porton.van!=null)

func _spawn(pp: Vector2) -> void:
	var centre := pp
	if not game.others.is_empty():          # (split screen, 5 Dec 2026: round any of the players on this screen...)
		var k: int = randi() % (game.others.size() + 1)
		if k > 0:
			centre = game.others[k - 1]
	var spot = MapData.random_node_near(centre, 120.0, 210.0)
	if spot == null:
		return
	if not game.others.is_empty() and ((spot as Vector2).distance_squared_to(pp) < 120.0 * 120.0 or game.others_d2(spot as Vector2) < 120.0 * 120.0):
		return                              # (...but never out of nowhere in front of another of them)
	var a := MapData.nearest_node(spot)
	var opts := MapData.neighbours(a).filter(func(o): return one_way_ok(a, o))
	if opts.is_empty():
		return
	var b: int = opts.pick_random()
	var s = MapData.seg_between(a, b)
	if s == null or not MapData.drivable(s) or quiet(s) or is_closed(a, b):
		return
	var roll := randf()
	var kind := "panda"
	if roll >= 0.24 and roll < 0.38:
		kind = "cuatrolatas"
	elif roll >= 0.38 and roll < 0.64:
		kind = "z15"
	elif roll >= 0.64 and roll < 0.76:
		kind = "tractor"
	elif roll >= 0.76 and roll < 0.83:
		kind = "yondir"
	elif roll >= 0.83 and roll < 0.88:
		kind = "tunero"
	elif roll >= 0.88 and roll < 0.96:
		kind = "edison"
	elif roll >= 0.96:
		kind = "julietta"
	if not game.police.chasing and not has_patrol() and randf() < 0.3:
		kind = "pitufo"                     # one of Los Pitufos doing the rounds: harmless, unless it sees a turbo
	add(kind, 0, a, b, true)

## is one of Los Pitufos out on its beat?
func has_patrol() -> bool:
	for e in list:
		if e["car"].kind == "pitufo":
			return true
	return false

# ---------------- what is out there ----------------
func _add_vehicle(out: Array, c, owner = null, vel = null, at_light := false) -> void:
	var h: float = c.h
	var f := Vector2(sin(h), cos(h))
	var rr: float = c.spec["wid"] * 0.55
	var pos: Vector3 = c.global_position
	var at := Vector2(pos.x, pos.z)
	var offset: Vector2 = f * c.off
	var speed: Vector2 = f if at_light else (c.vel if vel == null else vel)
	var who = c if owner == null else owner
	out.append([at - offset, rr, speed, VEHICLE, who])
	out.append([at + offset, rr, speed, VEHICLE, who])

## (The user's 2K at 30-odd fps, 16 Nov 2026: working out every parked car's two circles, every tick, was most of what
## the traffic cost. Those asleep -- `freeze`, nowhere near you -- and the trailers do not move: they are worked out
## twice a second. One woken in between is counted as moving as well, which does no harm.)
func _gather(pp: Vector2) -> void:
	if _still_t <= 0:                          # (counted down every tick in tick(), gathered or not)
		_still_t = 30
		_still.clear()
		_still_cells.clear()
		for o: CarS in game.cars:
			if o.is_freeze_enabled() and not o.running:
				_add_vehicle(_still, o)
		var island = game.world.get("barrio_farola")
		if island != null:
			_still.append([island.CENTRE, island.RADIUS, Vector2.ZERO, FIXED, null])
		for r in game.props.ramps:               # the trailers parked along the streets
			var f := Vector2(sin(r["h"]), cos(r["h"]))
			for k in [-2.6, 0.0, 2.6, 4.9]:
				_still.append([(r["p"] as Vector2) + f * k, 1.6, Vector2.ZERO, FIXED, null])
	_moving.clear()
	for errand in [game.recadera.neighbour] + game.recadera.couriers + game.recadera.youth:
		if errand != null and errand.rider != null:
			var cyclist = errand.rider
			_moving.append([cyclist.p, 0.87, Vector2(sin(cyclist.h), cos(cyclist.h)) * errand.speed, VEHICLE, cyclist])
	for o: CarS in game.cars:
		if not (o.is_freeze_enabled() and not o.running):
			_add_vehicle(_moving, o)
	for e in list:                           # (one waiting at a red light counts as on its way: those behind queue, not overtake)
		_add_vehicle(_moving, e["car"], null, null, e.get("at_light", false))
	for e in game.police.cops:
		_add_vehicle(_moving, e["car"])
	for o in extra:
		if is_instance_valid(o):
			_add_vehicle(_moving, o)
	for job in game.tow.jobs:                # broken down, or on the hook (then it belongs to the truck pulling it)
		if not is_instance_valid(job["car"]):
			continue                             # (taken away by something else: tow.gd lets the job go on its next tick)
		var truck = job["truck"]["car"] if job["truck"] != null else null
		var pulling: bool = job["state"] == "tow" and truck != null and is_instance_valid(truck)
		_add_vehicle(_moving, job["car"], truck if pulling else null, truck.vel if pulling else null)
	if game.in_car == null:
		_moving.append([game.player.p, 0.7, Vector2.ZERO, PERSON, game.player])      # (you: the one person a car on a job still brakes for)
	var multi: bool = not game.others.is_empty()
	if multi:                                # (split screen: players 2..4 on foot are braked for as you are)
		for sl in game.coop_local.slots:
			var ch = sl.get("chara")
			if ch != null and is_instance_valid(ch) and sl.get("car") == null and sl.get("passenger") == null:
				_moving.append([ch.p, 0.7, Vector2.ZERO, PERSON, ch])
	var reach2: float = OBS_REACH * OBS_REACH if lean else INF
	for n: NpcS in game.npcs:
		if n.is_visible() and not n.away:
			# Same XZ as chara.p, reading the global transform only once.
			var at := n.global_position
			var p := Vector2(at.x, at.z)
			var d2: float = p.distance_squared_to(pp)
			if multi:                            # (or near another player: still one pass)
				d2 = minf(d2, game.others_d2(p))
			if d2 < reach2:
				_moving.append([p, 0.6, Vector2.ZERO, PERSON, null, n])      # (the neighbour last: game.can_run_over)

func _index() -> void:
	if not split_index:
		_still_cells.clear()
		_index_rows(_obs, _cells)
		return
	if _still_cells.is_empty() and not _still.is_empty():
		_index_rows(_still, _still_cells)
	_index_rows(_moving, _cells)

func _index_rows(rows: Array, cells: Dictionary) -> void:
	cells.clear()
	for o in rows:
		var p: Vector2 = o[0]
		var key := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
		var bucket = cells.get(key)
		if bucket == null:
			cells[key] = [o]
		else:
			bucket.append(o)

## everything within a cell or so of this spot
func _around(p: Vector2) -> Array:
	var out: Array = []
	var cx := floori(p.x / CELL)
	var cy := floori(p.y / CELL)
	for ax in range(cx - 1, cx + 2):
		for ay in range(cy - 1, cy + 2):
			# Preserve the old order within each cell, including ties at the bonnet.
			var key := Vector2i(ax, ay)
			var parked = _still_cells.get(key)
			if parked != null:
				out.append_array(parked)
			var moving = _cells.get(key)
			if moving != null:
				out.append_array(moving)
	return out

## is this thing standing still (so it has to be driven round rather than waited for)?
## A vehicle on a job, in a hurry: the tow truck on its way to a breakdown (not on the way back with the car on the hook),
## or anything marked "duty" (the ambulance, one day). It does not brake for neighbours in its way (the user's idea,
## 13 November 2026). Los Pitufos and the Tricornios are the same only while they are after you (police.gd); on their
## beat they drive like everybody else.
func on_duty(e: Dictionary) -> bool:
	return (e.has("job") and not e.get("towing", false)) or e.get("duty", false)

var back_past_people := true     # (off: only for the self-test, to see it held as before)
const FED_UP := 6.0              # seconds a car waits for somebody stood in its way before it loses patience
const PASS_BUFFER := 0.55       # extra space for the corners of a turning car beside a protected pedestrian
const PAST_PEOPLE := 3.2         # your own car on autopilot, beside somebody (game._run_into: up to 4.5 they are only pushed aside)
const BARGE := 7.0               # and then it goes at them at this, m/s (game._duty_hits sends them flying past 4.5)

## somebody stood in the road a car that has lost its patience simply goes at (game.can_run_over: not while you are
## talking, in a scene, a menu...; nor a neighbour busy with something): the rest it drives round, or turns back
func _runs_over(o: Array) -> bool:
	if o[3] != PERSON:
		return false
	return game.can_run_over(o[4] if o[4] != null else (o[5] if o.size() > 5 else null))

func _standing(o: Array) -> bool:
	return o[3] == FIXED or (o[3] == VEHICLE and (o[2] as Vector2).length() < 0.8)

func _turn_round(e: Dictionary) -> void:
	e["route"] = []                          # (whoever sent it this way will have to think again)
	var a: int = e["a"]
	e["a"] = e["b"]
	e["b"] = a
	e["wait"] = 0.0
	e["tries"] = 0
	e["stuck"] = 0.0

func tick(dt: float, pp: Vector2, frozen: bool) -> void:
	if probe_no_tick:
		return
	_spawn_t -= dt
	if list.size() < max_cars and _spawn_t <= 0.0:
		_spawn_t = 0.7
		_spawn(pp)
	var errand = game.recadera.neighbour if not game.coop and not frozen else null
	var cycling: bool = errand != null and errand.ready_to_ride(dt)
	var deliveries := []
	if not frozen:
		if not game.coop and MapData.town == "" and max_cars > 0 and (game.clock >= 21.0 or game.clock < 6.0):
			if basuras == null:
				basuras = Refuse.new(game)
			basuras.tick(dt, pp)
		elif basuras != null:
			basuras.reset()
			basuras = null
	if not game.coop and not frozen:
		if MapData.town == "" and max_cars > 0:
			brofost.tick(dt, pp)
			primo.tick(dt, pp)
			gaseosas.tick(dt, pp)
		for slot in game.recadera.youth:
			if slot.ready_to_ride(dt):
				deliveries.append(slot)
		for delivery in game.recadera.couriers:
			if delivery.ready_to_ride(dt):
				if delivery.distant(pp):
					delivery.tick(dt, pp)
				else:
					deliveries.append(delivery)
	var delivering := not deliveries.is_empty()
	if list.is_empty() and not cycling and not delivering:
		return
	probe_us["ticks"] = float(probe_us.get("ticks", 0.0)) + 1.0
	var gathered := false
	_still_t -= 1                                  # (the cars standing still are looked at again every 30 ticks, as before
	if not lean or cycling or delivering:
		_probe_to("gather")
		_gather(pp)
		_probe_to("index")
		_index()
		gathered = true
		if cycling:
			errand.tick(dt, pp)
		for delivery in deliveries:
			delivery.tick(dt, pp)
	var tick_dt := dt
	for e: Dictionary in list.duplicate():
		dt = tick_dt
		if lean and e.has("rail") and not e.get("rail_seen", true):      # (along its lane out of the picture: in bigger steps)
			e["rail_acc"] = float(e.get("rail_acc", 0.0)) + dt
			if e["rail_acc"] < RAIL_UNSEEN_STEP:
				continue
			dt = e["rail_acc"]
		e["rail_acc"] = 0.0
		_probe_to("rail cars" if e.has("rail") else "cars driven")
		var c: CarS = e["car"]
		var cp: Vector2 = c.p
		var far := cp.distance_to(pp)
		if not game.others.is_empty():               # (split screen: from the nearest player)
			far = minf(far, sqrt(game.others_d2(cp)))
		var working: bool = e.has("job")              # a tow truck on a call: tow.gd decides when it goes
		var auto: bool = e.get("auto", false)          # the player's car on autopilot: never scrapped, never towed
		if not auto and (far > 330.0 or (not working and ((e["wait"] > 16.0 and far > 40.0) or (c.flipped() and far > 60.0) or (e["tries"] >= 4 and far > 55.0) or (is_closed(e["a"], e["b"]) and not game.sees(cp))))):
			list.erase(e)
			if _pool.size() < POOL and not c.flipped() and c.kind != "pitufo" and c.kind != "grua" and c.kind != "tricornio" and not e.has("job"):
				_put_away(c)
			else:
				c.queue_free()
			continue
		if frozen:
			c.drive(0.0, 0.0, true, true, dt)
			continue
		# has it got anywhere lately? Half a minute on the same spot and the driver rings for the tow truck
		if not e.has("mark") or cp.distance_to(e["mark"]) > 4.0:
			e["mark"] = cp
			e["idle"] = 0.0
		else:
			e["idle"] = float(e["idle"]) + dt
		if e["idle"] > STUCK_FOR and not working and not auto and c.kind != "pitufo" and c.kind != "grua" and not e.has("rail"):
			list.erase(e)
			game.tow.breakdown(c)
			continue
		if c.flipped() or e.get("halt", false):
			c.drive(0.0, 0.0, true, true, dt)
			continue
		var from: Vector2 = MapData.nodes[e["a"]]
		var to: Vector2 = MapData.nodes[e["b"]]
		var d := to - from
		var length := d.length()
		var u := d / maxf(length, 0.01)
		var rightv := Vector2(-u.y, u.x)
		var along := (cp - from).dot(u)
		if along > length - 5.0:                      # reached the junction: pick the way on, preferring straight ahead
			var opts := MapData.neighbours(e["b"])
			var best := -1
			var best_score := -9.0
			var route: Array = e.get("route", [])          # somewhere to be (a tow truck): take the next turning on the list
			while not route.is_empty() and best < 0:
				var nxt: int = route.pop_front()
				var sr = MapData.seg_between(e["b"], nxt) if nxt != e["b"] else null
				if sr != null and swung.has(closed_key(e["b"], nxt)) and not e.get("round", false):      # (the footbridge has come across since: another way there)
					e["round"] = true
					route = route_nodes(MapData.nodes[e["b"]], MapData.nodes[route.back() if not route.is_empty() else nxt], e.get("auto", false))
					e["route"] = route
					continue
				if sr != null and MapData.drivable(sr):
					best = nxt
			for o in (opts if best < 0 else []):
				if o == e["a"] and opts.size() > 1:
					continue
				var s2 = MapData.seg_between(e["b"], o)
				if s2 == null or not MapData.drivable(s2) or quiet(s2) or not one_way_ok(e["b"], o) or is_closed(e["b"], o):      # (nor into a street closed to them)
					continue
				var score: float = (MapData.nodes[o] - to).normalized().dot(u) + randf() * 1.2
				if score > best_score:
					best_score = score
					best = o
			if best < 0:
				best = e["a"]
			e["prev"] = e["a"]
			e["a"] = e["b"]
			e["b"] = best
			continue
		if _rails(e, c, cp, far, dt):
			continue
		if not gathered:                              # (the first car driven this tick: now what there is to run into)
			_probe_to("gather")
			_gather(pp)
			_probe_to("index")
			_index()
			gathered = true
			_probe_to("cars driven")
		var around := _around(cp)
		var s = MapData.seg_between(e["a"], e["b"])
		var hw: float = MapData.fitted_hw(s)
		var half: float = c.spec["wid"] / 2.0
		var nose: float = c.spec["len"] / 2.0
		var lane: float = e.get("kerb", clampf(hw * 0.3, 0.6, 1.25))   # keep right, pull over at a delivery
		var heading: float = c.h
		var f := Vector2(sin(heading), cos(heading))
		var side := Vector2(-f.y, f.x)
		var speed: float = c.forward_speed()
		var duty := on_duty(e)
		# somebody stood in the roadway who has not shifted in FED_UP seconds: the car goes, and over them it goes (the
		# user, 10 Dec 2026: «si tanto el vecino como el jugador no se mueve en 6 segundos, yo lo haría atropellar, más
		# gracioso»), or if it may not (you talking, a neighbour busy...) it drives round them as round a parked car
		# (the full self-test, 10 Dec 2026: a car stood 53 s behind somebody idling in the Calle Mariano Haro)
		var fed_up: bool = float(e.get("fed_up", 0.0)) > FED_UP

		# --- the road ahead, in the street's own terms: what is standing in my lane, and is anything coming? ---
		var standing: Array = []                       # [along the street from me, across the street, radius]
		var lo := 1e9
		var hi := -1e9
		var oncoming := false
		var passing_person := false
		for o: Array in around:
			if o[4] == c:
				continue
			var rel: Vector2 = (o[0] as Vector2) - from
			var sa := rel.dot(u) - along
			if sa < -4.0 or sa > 34.0:
				continue
			var q := rel.dot(rightv)
			if absf(q) > hw + 3.0:
				continue
			if o[3] == VEHICLE and (o[2] as Vector2).dot(u) < -1.0 and sa > 2.0 and q < lane + half:
				oncoming = true
			if sa > 20.0:
				continue
			var radius: float = o[1]
			if o[3] == PERSON:
				if not fed_up or absf(q) > hw - 0.5 or _runs_over(o):
					continue
				radius += PASS_BUFFER
			elif not _standing(o):
				continue
			standing.append([sa, q, radius])
			if q + radius > lane - half - 0.35 and q - radius < lane + half + 0.35:
				lo = minf(lo, q - radius)
				hi = maxf(hi, q + radius)
				passing_person = passing_person or o[3] == PERSON
		var target := lane
		var jam := false
		var hold := false
		if hi > lo:                                    # something is standing in my lane: which side can I get by on?
			var bound := hw - half + 0.4
			var options: Array = []
			for cand in [lo - half - 0.45, hi + half + 0.45]:
				if absf(cand) > bound:
					continue
				var walled := false                    # (nor into a terrace on the street: MapData.sin_paso)
				for cut in MapData.paso_cuts(from, to, signf(cand), absf(cand) + half + 0.3):
					if cut[1] > along - nose - 1.0 and cut[0] < along + 26.0:
						walled = true
				if walled:
					continue
				var clear := true
				for st: Array in standing:
					if st[1] + st[2] > cand - half - 0.15 and st[1] - st[2] < cand + half + 0.15:
						clear = false
				if clear:
					options.append(cand)
			if options.is_empty():
				jam = true
			else:
				target = options[0]
				if options.size() > 1 and absf(options[1] - lane) < absf(options[0] - lane) - 0.3:
					target = options[1]
				hold = oncoming and target < half * 0.6          # pulling out onto the other side: wait for it to pass
				if hold:
					target = lane
		e["lat"] = move_toward(float(e.get("lat", lane)), target, 3.2 * dt)
		var dodging: bool = absf(float(e["lat"]) - lane) > 0.3
		var look_ahead := 4.0 if passing_person else (6.5 if dodging else 9.0)
		var aim: Vector2 = from + u * minf(length, along + look_ahead) + rightv * float(e["lat"])
		var diff := angle_difference(heading, atan2(aim.x - cp.x, aim.y - cp.y))
		var steer := clampf(diff * 2.2, -1.0, 1.0)

		# --- backing off: out of a wedge, or the first half of a three-point turn ---
		if float(e.get("rev", 0.0)) > 0.0:
			e["rev"] -= dt
			var behind := false
			for o: Array in around:
				if o[4] == c:
					continue
				var rb: Vector2 = (o[0] as Vector2) - cp
				var back := -rb.dot(f)
				# (yours, held between somebody behind and something stopped in front: it backs up at a walk and they are only
				# nudged aside, game._run_into. It sat there till it gave up; 27 Dec 2026)
				if auto and back_past_people and o[3] == PERSON and o[4] == null and float(e.get("idle", 0.0)) > 4.0 and _runs_over(o):
					continue
				if back > 0.3 and back < nose + 2.0 + o[1] and absf(rb.dot(side)) < half + o[1] * 0.9:
					behind = true
			if behind:
				e["rev"] = 0.0
			else:
				c.drive(-0.65 if speed > -3.2 else 0.0, e["rs"], false, true, dt)
				c.last_impact = 0.0
				continue
		if absf(diff) > 1.9 and absf(speed) < 3.0:     # where I want to go is behind me
			e["rev"] = 1.5
			e["rs"] = -signf(diff)
			continue

		# --- right in front of the bonnet ---
		var near_d := 1e9
		var near: Array = []
		var reach := nose + 7.0 + maxf(0.0, speed) * 0.7
		var brushing := false                          # (your own car on autopilot, about to pass within a hand of somebody)
		for o: Array in around:
			if o[4] == c:
				continue
			var rel2: Vector2 = (o[0] as Vector2) - cp
			var ahead := rel2.dot(f)
			# Yours knocks down whoever it brushes at any speed (game._run_into: c.r + 0.5 round each end), those by the
			# kerb and on two wheels too, and it is you the police come for (26 Dec 2026: four neighbours one after another).
			if auto and (o[3] == PERSON or (o[3] == VEHICLE and o[4] != null and not (o[4] is CarS))) and ahead > -c.off - c.r - 0.8 and ahead < reach + o[1] and absf(rel2.dot(side)) < c.r + (2.6 if absf(diff) > 0.2 else 0.8):      # (wider round a corner: it swings towards them)
				brushing = true
			if ahead < 0.4 or ahead > reach + o[1]:
				continue
			# somebody walking along the pavement is not in the way, however close to the kerb the car runs
			# (otherwise a lorry crawls down the whole street behind a neighbour out for a stroll)
			if o[3] == PERSON and absf(((o[0] as Vector2) - from).dot(rightv)) > hw - 0.5:
				continue
			if o[3] == PERSON and duty and o[4] == null:
				# After a hit the same neighbour is still in the spatial index.
				# Don't mistake them for another person blocking the lane.
				var npc = o[5] if o.size() > 5 else null
				if _runs_over(o) or (is_instance_valid(npc) and npc.state in ["fly", "down"]):
					continue
			if absf(rel2.dot(side)) < half + o[1] * (1.0 if o[3] == PERSON else 0.9) + (0.1 if o[3] == PERSON else 0.0):
				var gap: float = ahead - nose - o[1]
				if gap < near_d:
					near_d = gap
					near = o
		var want := CRUISE * float(e.get("pace", 1.0)) * (0.55 if absf(diff) > 0.35 else 1.0) * (0.7 if c.spec.get("tractor", false) else 1.0)
		if dodging:
			want = minf(want, 4.5)
		if passing_person:
			want = minf(want, PAST_PEOPLE)
		if brushing:
			want = minf(want, PAST_PEOPLE)
		var stop := false
		var honk := false
		e["at_light"] = false
		if lights != null and not duty and (not auto or e.has("delivery")):          # a red light ahead (semaforos.gd): brake for the line, and wait at it
			var lg: float = lights.gap(e, cp, nose, speed)
			if lg >= 0.0:
				want = minf(want, sqrt(2.0 * 3.0 * maxf(0.0, lg - 0.5)) + 0.3)      # (braking at 3 m/s² to stop at it)
				if lg < 1.2:                                       # (at the line: waiting there is not being stuck, nor a jam to steer round)
					e["at_light"] = true
					lights.held(e, dt)
					e["stuck"] = 0.0
					e["mark"] = cp
					e["idle"] = 0.0
					c.drive(0.0, steer, true, true, dt)
					continue
		var fed_at: Vector2 = e.get("fed_at", cp)       # (where the one it lost patience with stands)
		if fed_up and ((cp - fed_at).dot(f) > nose + 3.0 or cp.distance_to(fed_at) > 25.0):      # (got by them, or gone another way: the next one is waited for again.
			# Not counted from where it began to brake: the full self-test, 14 Dec 2026, a car level with them, steering round, forgot it and pulled back into them)
			e["fed_up"] = 0.0
			e["barge"] = false
		if not near.is_empty():
			var shy: bool = near[3] == PERSON and fed_up      # (the one who will not shift)
			if shy and auto and _runs_over(near):
				want = minf(want, PAST_PEOPLE)                 # (yours on autopilot shoves them aside at a walk: nobody is knocked down)
			elif shy and _runs_over(near):
				e["barge"] = true                              # (game._duty_hits does the rest)
				want = BARGE
			elif near[3] == PERSON and not shy:
				stop = true
				honk = true
			elif _standing(near) or shy:
				# At the end of the wait the nose can be too close to steer
				# the entire body around a pedestrian. Make room before turning.
				var turn_room := 2.8 if shy else 0.9
				if near_d < turn_room and not jam and not hold:
					e["rev"] = 2.3
					e["rs"] = -signf(diff) if absf(diff) > 0.08 else (1.0 if e["lat"] > lane else -1.0)
					e["tries"] = int(e.get("tries", 0)) + 1
					e["try_at"] = cp
					if e["tries"] >= 4 and far <= 55.0:    # four times up against it with someone watching: no room, back the way it came
						_turn_round(e)
					continue
				stop = (jam or hold) and near_d < 4.5
				honk = shy or (stop and near[4] != null and near[4] == game.in_car)
				want = minf(want, (0.7 + near_d * 0.3) if shy else (2.0 + near_d * 0.55))      # creep, and steer round it
			else:
				var their: float = (near[2] as Vector2).dot(f)
				if their < -0.5:
					stop = near_d < 8.0                            # nose to nose: let it sort itself out
				else:
					want = minf(want, maxf(0.0, their) + near_d * 0.4)
					stop = near_d < 2.2
		if stop:
			e["dbg"] = [near[3], near_d, near[0]]        # (what it is waiting for: the self-test reports it if the wait goes wrong)
			e["wait"] += dt
			if near[3] == PERSON:
				if float(e.get("fed_up", 0.0)) == 0.0:
					e["fed_at"] = near[0]
				e["fed_up"] = float(e.get("fed_up", 0.0)) + dt
			if near[3] == VEHICLE and e["wait"] > 3.0 and (on_duty(e) or not (e.get("route", []) as Array).is_empty()):
				_clear_parked(near[4])
			e["honk"] -= dt
			e["stuck"] = 0.0
			c.drive(0.0, steer, true, true, dt)
			if honk and e["wait"] > 2.5 and e["honk"] <= 0.0 and far < 60.0:      # ¡pero arranca!
				e["honk"] = randf_range(2.5, 5.0)
				if not Sfx.horn(c.kind, -16.0 - far * 0.15):      # (its own horn, quieter the further off it is)
					Sfx.beep(415.0, 0.32, 0, -15.0)
					Sfx.beep(330.0, 0.32, 0, -15.0)
			if jam and e["wait"] > (25.0 if e.get("patient", false) else 5.0):      # no way through: back the way I came (somebody with a round to do waits a good while first)
				_turn_round(e)
			c.last_impact = 0.0
			continue
		e["wait"] = maxf(0.0, e["wait"] - dt * 2.0)
		var thr := clampf((want - speed) * 0.45, -1.0, 1.0)
		c.drive(thr if thr > -0.3 else 0.0, steer, thr < -0.6, true, dt)
		c.last_impact = 0.0
		# trying to go and not going: wedged against something (a wall, a kerb, a bench)
		if thr > 0.2 and absf(speed) < 0.45:
			e["stuck"] = float(e.get("stuck", 0.0)) + dt
			if e["stuck"] > 1.4:
				e["stuck"] = 0.0
				e["rev"] = 1.4
				e["rs"] = -signf(diff) if absf(diff) > 0.08 else (1.0 if randf() < 0.5 else -1.0)
				e["tries"] = int(e.get("tries", 0)) + 1
				e["try_at"] = cp
				if e["tries"] >= 4 and far <= 55.0:    # still stuck with someone watching: give up on this street
					_turn_round(e)
		else:
			e["stuck"] = maxf(0.0, float(e.get("stuck", 0.0)) - dt)
			if speed > 4.0 and cp.distance_to(e.get("try_at", cp)) > 15.0:      # (going, and away from where it got stuck: not a run-up between two tries.
				e["tries"] = 0                                                  #  The full self-test, 14 Dec 2026: back and forth for 20 s behind somebody, never turning round)
	_probe_to("")
