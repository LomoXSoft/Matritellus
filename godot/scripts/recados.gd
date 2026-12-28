extends Node3D
## Street rider shared by errands, young riders and deliveries.
## Work backwards along open streets from the player's nearest road so the rider
## can pass through the neighbourhood without ever appearing in the shot.
const Person = preload("res://scripts/chara.gd")
const Bike = preload("res://scripts/recadera_modelo.gd")
const Moped = preload("res://scripts/mobileta.gd")
const Scooter = preload("res://scripts/chispas.gd")
const Mobility = preload("res://scripts/paseito.gd")
var mobility: Array[Mobility] = []
var mobility_chance := 0.25
# Pairs of older neighbours. Keep their voice when continuing on foot.
const LOOKS := [
	{"top":3, "shirt":0x594a70, "skin":0xf0b989, "hair":0xcdc6ba, "hair_style":10, "brows":1, "face":1, "hat":"beret", "hat_color":0x373243, "build":1.09, "nose":1, "shoe_type":2, "shoes":0x3a332a},
	{"top":7, "shirt":0x287a76, "skin":0xffc299, "hair":0xdad7d0, "hair_style":1, "glasses":2, "earrings":5, "lashes":1, "shoe_type":2, "shoes":0x492c29},
	{"top":1,"shirt":0x6381ac,"skin":0xd69969,"hair":0xebe4d9,"hair_style":10,"brows":2,"face":2,"glasses":1,"build":1.16,"shoe_type":2,"shoes":0x493729},
	{"top":7,"shirt":0x963353,"skin":0xebbb8e,"hair":0xb4a7a4,"hair_style":1,"hat":"bun","lashes":1,"earrings":2,"pendant":4,"build":0.93,"shoe_type":2,"shoes":0x432133}
]
var G
var people: Array[Person] = []
# Couriers inherit ready_to_ride() but have their own permanent driver and vehicle.
static var gradual_pc: bool = (preload("res://scripts/precarga_pc.gd").enabled or (
	OS.get_name() in ["Windows", "Linux"] and OS.get_cmdline_user_args().has("--recados-graduales")
	and not OS.get_cmdline_user_args().has("--preparar"))) and not OS.get_cmdline_user_args().has("--sin-recados-graduales")
var _fleet: Array[Bike] = []
var _warm_in := 0.0
var fleet: Array[Bike]:
	get:
		# Inspection and full-fleet tests expect all models, even before the first ride.
		for i in _fleet.size():
			_bike_at(i)
		return _fleet
var rider: Person
var bike: Bike
var route: Array = []
var edge := {}
var wait := 0.0
var speed := 0.0
var age := 0.0
var stuck := 0.0
var last_motor := false
var next_moped := 1
var exhaust := AudioStreamPlayer3D.new()
var spill := 0.0                    # seconds since your car knocked them off (0: riding)
var spills := 0                     # how many times (for the tests)
var _slide := Vector2.ZERO          # what is left of the machine's skid along the ground
var _side := 1.0                    # which way it went over

func setup(game) -> void:
	G = game
	for look in LOOKS:
		var n := Person.new()
		add_child(n)
		if gradual_pc:
			n.setup_body()
			n.look = look.duplicate()
		else:
			n.setup(look.duplicate())
		n.set_meta("elder_voice","old_m" if people.size()%2==0 else "old_f")
		n.set_down = true
		n.collision_layer = 0
		n.collision_mask = G.ON_FOOT_MASK
		n.hide()
		people.append(n)
	_fleet.resize(3)
	if not gradual_pc:
		for i in _fleet.size():
			_bike_at(i)
	# Both chairs belong to the player's mount list and can be taken.
	for b: Mobility in [Mobility.new(0x254dac,true),Mobility.new(0xb72d43)]:
		build_ride(self, b, false)
		b.stand.hide()
		b.hide()
		mobility.append(b)
	last_motor = randf() < 0.5
	next_moped = randi_range(1, 2)
	_setup_audio()
	reset()

func _setup_audio() -> void:
	add_child(exhaust)
	exhaust.max_distance = 36.0
	exhaust.unit_size = 6.0
	exhaust.volume_db = -18.0
	set_process(false)

static func build_ride(parent: Node3D, b: Bike, crate: bool) -> void:
	# All parts use local transforms. Let merge_under discard the individual
	# pieces before they ever enter the scene or the rendering scenario.
	if not gradual_pc:
		parent.add_child(b)
	b.build(crate)
	if gradual_pc:
		parent.add_child(b)

func _bike_at(index: int) -> Bike:
	if _fleet[index] != null:
		return _fleet[index]
	# Create and finish each model together. The constructor alone allocates
	# unparented parts, so a partially built vehicle would leak on a town change.
	var b: Bike
	match index:
		0: b = Bike.new()
		1: b = Moped.new()
		2: b = Moped.new(Moped.AVISPINO)
	build_ride(self, b, false)
	b.stand.hide()
	b.hide()
	_fleet[index] = b
	return b

func _warm_next() -> void:
	# Predict the next turn without advancing the rotation or drawing any
	# random numbers. At most one model per second of active traffic.
	var index := 0 if last_motor else next_moped
	if _fleet[index] == null:
		_bike_at(index)
		return
	for n in people:
		if n.inner == null:
			n.set_look(n.look)
			return

func _process(_dt: float) -> void:
	# Traffic is not ticked indoors or while the game is paused.
	exhaust.stream_paused = G.paused or G.indoors or G.phase not in ["free", "play", "talking"]

func reset() -> void:
	if spill > 0.0 and rider:
		rider.knock_clear()
	spill = 0.0
	exhaust.stop()
	set_process(false)
	if rider:
		if bike.motor:
			bike.unseat(rider)
		rider.hide()
		bike.hide()
		rider = null
		bike = null
	route.clear()
	edge.clear()
	wait = randf_range(18.0, 45.0)

func _direction_ok(a: int, b: int) -> bool:
	return G.traffic.one_way_ok(a, b)

func _open(a: int, b: int) -> bool:
	var s = MapData.seg_between(a, b)
	return s != null and MapData.drivable(s) and not G.traffic.quiet(s) and not G.traffic.is_closed(a, b) \
		and _direction_ok(a, b) and MapData.fitted_hw(s) >= 1.65

func _extend(back: bool) -> bool:
	var a: int = route[0] if back else route[-1]
	var at: Vector2 = MapData.nodes[a]
	var heading := Vector2.ZERO
	if route.size() > 1:
		heading = (at - MapData.nodes[route[1] if back else route[-2]]).normalized()
	var best := -1
	var score := -INF
	for b: int in MapData.neighbours(a):
		if route.has(b) or not (_open(b, a) if back else _open(a, b)):
			continue
		var alignment := heading.dot((MapData.nodes[b] - at).normalized())
		if alignment < -0.5:
			continue
		var quality := alignment + randf() * 0.65
		if quality > score:
			score = quality
			best = b
	if best < 0:
		return false
	if back:
		route.push_front(best)
	else:
		route.append(best)
	return true

func _lane(a: int, b: int) -> Vector2:
	var f: Vector2 = (MapData.nodes[b] - MapData.nodes[a]).normalized()
	return Vector2(-f.y, f.x) * clampf(MapData.fitted_hw(MapData.seg_between(a, b))*0.32, 0.6, 1.25)

func _spawn(pp: Vector2) -> bool:
	var road := MapData.nearest_road(pp)
	if road.is_empty() or pp.distance_to(road.p) > 56.0:
		return false
	var s = road.seg
	var a: int = s.na
	var b: int = s.nb
	if not _open(a, b) or (randf() < 0.5 and _open(b, a)):
		a = s.nb
		b = s.na
	if not _open(a, b):
		return false
	route = [a, b]
	for k in 18:
		if pp.distance_to(MapData.nodes[route[0]]) > 48.0:
			break
		if not _extend(true):
			break
	if not _extend(false):
		return false
	a = route[0]
	b = route[1]
	var f: Vector2 = (MapData.nodes[b] - MapData.nodes[a]).normalized()
	var p: Vector2 = MapData.nodes[a] + _lane(a, b)
	if not _clear_start(pp,p,f):
		return false
	_begin(a,b,p,f)
	return true

func _clear_start(pp: Vector2,p: Vector2,f: Vector2) -> bool:
	if pp.distance_to(p) < 33.0 or pp.distance_to(p) > 155.0 or G.sees(p):
		return false
	for o in G.traffic._around(p):
		if p.distance_to(o[0]) < o[1] + 2.4:
			return false
	var ray := PhysicsRayQueryParameters3D.create(MapData.at(p - f, 0.7), MapData.at(p + f, 0.7), G.ON_FOOT_MASK)
	if not G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		return false
	return true

func _choose_ride() -> void:
	last_motor = not last_motor
	bike = _pick_mobility()
	if not bike:
		bike = _bike_at(next_moped if last_motor else 0)
		if last_motor:
			next_moped = 3 - next_moped
	rider = people[randi_range(0, LOOKS.size()-1)]

func _begin(a: int,b: int,p: Vector2,f: Vector2) -> void:
	_choose_ride()
	if bike.motor:
		exhaust.stream = Sfx.moped_loop(bike.model)
	rider.global_position = Vector3(p.x, MapData.foot(p), p.y)
	rider.h = atan2(f.x, f.y)
	speed = 2.35 if bike is Mobility else (5.2 if bike.motor else 3.2)
	age = 0.0
	stuck = 0.0
	edge = {"a":a, "b":b}
	_place(0.0, 0.0, 0.0)
	rider.show()
	bike.show()
	if bike.motor:
		exhaust.play()
		set_process(true)

func _place(dt: float, distance: float, turn: float) -> void:
	# A skipped wait, a time change or a direct spawn can bypass prediction.
	if rider.inner == null:
		rider.set_look(rider.look)
	rider.sync()
	rider.anim(false, dt, 0.0, false)
	bike.global_position = rider.global_position + Vector3.UP * rider.vis.position.y
	bike.basis = Basis(Vector3.UP, rider.h)
	if not bike is Mobility:
		bike.basis *= Basis(Vector3.BACK, -turn * 0.18)
	bike.pose(distance, 1.0 if speed > 0.2 else 0.0, turn * 0.36)
	bike.seat_rider(rider, speed, dt)
	if bike.motor:
		exhaust.global_position = bike.global_position
		if bike.electric:
			exhaust.pitch_scale = 0.55 + 0.125*speed
			exhaust.volume_db = -80.0 if speed < 0.1 else -35.0 + 1.15*speed
		else:
			exhaust.pitch_scale = 0.86 + 0.15*speed
			exhaust.volume_db = -18.0
		bike.running(dt, speed/bike.top_speed, G.clock < 7.5 or G.clock > 20.0)

func _pick_mobility() -> Mobility:
	if randf()>=mobility_chance:
		return null
	var free := mobility.filter(func(s): return not s.taken)
	return null if free.is_empty() else free.pick_random()

# Retire this traffic entry but leave the same machine where it was.
func take_scooter() -> void:
	var look := rider.look.duplicate()
	look["voice_i"] = G.NEIGHBOUR_VOICES.find(rider.get_meta("elder_voice"))
	_leave_owner(look, "paseito_protesta",false)

func _leave_owner(look: Dictionary,protest: String,fall: bool) -> void:
	var unit := bike
	var at := rider.p
	var side := Vector2(cos(rider.h),-sin(rider.h))
	for offset in [side,-side]:
		if not rider.test_move(rider.global_transform.translated(Vector3.UP*0.24),Vector3(offset.x,0,offset.y)*1.24):
			at += offset*1.24
			break
	reset()
	unit.show()
	var owner = G.spawn_neighbour(at,false,look)
	owner.h = atan2(unit.global_position.x-at.x,unit.global_position.z-at.y)
	if fall:
		owner.robbed()
	else:
		owner.sync()
	owner.bark(Loc.t(protest).pick_random(),3.6)

func _hours() -> bool:
	return (G.clock >= 7.0 and G.clock < 13.5) or (G.clock >= 17.0 and G.clock < 20.5)

func ready_to_ride(dt: float) -> bool:
	if rider:
		return true
	if not _hours() or G.phase not in ["free", "play"] or G.traffic.max_cars <= 0:
		return false
	wait -= dt
	if gradual_pc and not _fleet.is_empty() and wait > 0.0 and wait <= 12.0:
		_warm_in -= dt
		if _warm_in <= 0.0:
			_warm_in = 1.0
			_warm_next()
	return wait <= 0.0

## Run into by your car at some speed (a player's idea, 24 Dec 2026: «que si voy conduciendo un coche pueda chocarme con
## motoristas y salgan volando»; the user: «Aplicable a patinetes, bicis y sillas eléctricas»): the rider flies as anybody
## on foot does, the machine goes over and skids, and once they are up they walk back to it and ride on.
func knock_off(hit: Vector2, from: Vector2) -> void:
	spill = 0.001
	spills += 1
	speed = 0.0
	stuck = 0.0
	exhaust.stop()
	if bike.motor:
		bike.unseat(rider)
	bike.pose(0.0, 0.0, 0.0)
	rider.vis.position = Vector3.ZERO
	rider.vis.rotation = Vector3.ZERO
	var right := Vector2(cos(rider.h), -sin(rider.h))
	_side = -1.0 if right.dot(hit) > 0.0 else 1.0
	_slide = hit.limit_length(14.0) * 0.55
	rider.knock_launch(hit * 0.9 + from, 5.0 + hit.length() * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0))

func _spill_tick(dt: float, pp: Vector2) -> void:
	spill += dt
	stuck = 0.0
	if rider.p.distance_to(pp) > 118.0 and not G.sees(rider.p) and not G.sees(Vector2(bike.global_position.x, bike.global_position.z)):
		reset()
		wait = _interval()
		return
	# the machine: over on its side, and along the ground until it stops or meets something
	var at := Vector2(bike.global_position.x, bike.global_position.z)
	if _slide.length() > 0.2:
		var step := _slide * dt
		var eye := Vector3(at.x, MapData.foot(at) + 0.45, at.y)
		var ahead := Vector3(step.x, 0.0, step.y) + Vector3(_slide.x, 0.0, _slide.y).normalized() * 0.8
		if G.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye + ahead, G.ON_FOOT_MASK, [rider.get_rid()])).is_empty():
			at += step
			_slide = _slide.move_toward(Vector2.ZERO, 11.0 * dt)
		else:
			_slide = Vector2.ZERO
	var over := smoothstep(0.0, 0.34, spill)
	bike.basis = Basis(Vector3.UP, bike.rotation.y) * Basis(Vector3.BACK, _side * 1.42 * over)
	bike.global_position = Vector3(at.x, MapData.foot(at) + (0.36 if bike is Mobility else 0.2) * over, at.y)
	if rider.is_knocked():
		rider.knock_tick(dt)
		return
	# up again: back to it on foot, and on with the ride
	var way := at - rider.p
	if way.length() > 1.05 and spill < 16.0:
		var f := way.normalized()
		rider.h = rotate_toward(rider.h, atan2(f.x, f.y), dt * 7.0)
		rider.walk(f, 2.7)
		rider.sync()
		rider.anim(true, dt, 2.7)
		return
	spill = 0.0
	rider.p = at
	rider.h = bike.rotation.y
	rider.global_position.y = MapData.foot(at)
	rider.reset_physics_interpolation()
	_place(0.0, 0.0, 0.0)
	bike.reset_physics_interpolation()
	if bike.motor:
		exhaust.play()

func tick(dt: float, pp: Vector2) -> void:
	if rider and spill > 0.0:
		_spill_tick(dt, pp)
		return
	if not rider:
		if not _spawn(pp):
			wait = randf_range(4.0, 9.0)
		return
	var p := rider.p
	age += dt
	if (not _hours() or age > 65.0 or stuck > 7.0 or p.distance_to(pp) > 118.0) and not G.sees(p):
		reset()
		wait = _interval()
		return
	var a: int = edge.a
	var b: int = edge.b
	var target: Vector2 = MapData.nodes[b] + _lane(a, b)
	if p.distance_to(target) < 1.85 and (route.size() > 2 or _extend(false)):
		route.pop_front()
		edge.prev = a
		a = b
		b = route[1]
		edge.a = a
		edge.b = b
		target = MapData.nodes[b] + _lane(a, b)
	_drive(dt, target)

func _interval() -> float:
	return randf_range(55.0,115.0)

func _drive(dt: float, target: Vector2, stopping := false) -> void:
	var p := rider.p
	var a: int = edge.a
	var b: int = edge.b
	var goal := target - p
	var turn := clampf(angle_difference(rider.h, atan2(goal.x, goal.y)), -1.0, 1.0)
	var cruise := 2.5 if bike is Mobility else (6.6 if bike.motor else 3.6)
	var desired := cruise * (1.0 - 0.65*absf(turn))
	if stopping:
		desired = minf(desired, sqrt(7.0 * maxf(0.0, goal.length()-0.35)))
	if not _open(a, b) or goal.length() < (0.50 if stopping else 1.85):
		desired = 0.0
	var f := Vector2(sin(rider.h), cos(rider.h))
	var gap := INF
	var lights = G.traffic.lights
	if lights != null:
		var line: float = lights.gap(edge, p, 0.9, speed)
		if line >= 0.0:
			gap = line
			if gap < 1.0:
				lights.held(edge, dt)
	var ahead = null                             # (the neighbour it is held up by, and to which side of its way they are)
	var beside := 0.0
	for o in G.traffic._around(p):
		if o[4] == rider:
			continue
		var rel: Vector2 = o[0] - p
		if rel.dot(f) > 0.0 and absf(rel.cross(f)) < 0.52 + o[1]:
			var g2: float = rel.dot(f) - 0.95 - o[1]
			if g2 < gap:
				ahead = o[5] if o[3] == G.traffic.PERSON and o.size() > 5 else null
				beside = rel.cross(f)
			gap = minf(gap, g2)
	# Somebody stood about in the road held it up for ever, and whoever was behind it too (the Edison on autopilot, 27 Dec
	# 2026): after three seconds they step out of its way, to the side they are nearer to; to the other if there is a wall.
	if ahead != null and stuck > 3.0 and is_instance_valid(ahead) and not ahead.still and ahead.state in ["idle", "walk"] and ahead != G.target_npc:
		var way := (1.0 if beside >= 0.0 else -1.0) * (1.0 if fmod(stuck, 8.0) < 5.5 else -1.0)
		ahead.shove(Vector2(f.y, -f.x) * way * 1.2 * dt)
	desired = minf(desired, sqrt(7.0 * maxf(0.0, gap - 0.75)))
	speed = move_toward(speed, desired, dt * (5.5 if desired < speed else 2.1))
	rider.h = rotate_toward(rider.h, atan2(goal.x, goal.y), dt * 2.8)
	f = Vector2(sin(rider.h), cos(rider.h))
	if speed > 0.0 and rider.test_move(rider.global_transform.translated(Vector3.UP * 0.25), Vector3(f.x, 0, f.y)*(0.55 + speed*dt)):
		speed = 0.0
	rider.walk(f, speed)
	var distance := p.distance_to(rider.p)
	stuck = stuck + dt if distance < 0.1 * dt else 0.0
	_place(dt, distance, turn)
