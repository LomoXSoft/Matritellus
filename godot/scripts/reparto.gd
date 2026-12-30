extends "res://scripts/recados.gd"
## Shared rounds for food couriers. Each shop supplies its driver, vehicle and opening hours.
const P = preload("res://scripts/parts.gd")
const Npc = preload("res://scripts/npc.gd")
const Break = preload("res://scripts/descanso_reparto.gd")
var rest: Break
var next_chat := 0
var driver: Npc
var vehicle: Bike
var addresses: Array
var pickup_key: String
var delivery_key: String
var parcel := Node3D.new()
var homes := {}
var shop := {}
var home := ""
var next_home := 0
var sayings := {}
var last_line := {}
var returning := false
var stop_time := 0.0
var way_back: Array = []
var distant_time := 0.0
const FAR_SQ := 120.0*120.0

func _setup_round(game, person: Npc, transport: Bike, look: Dictionary, destinations: Array, prefix: String) -> void:
	G = game
	driver = person
	vehicle = transport
	addresses = destinations
	var lines := person.id if prefix=="pizza" else prefix
	pickup_key = lines + "_recogida"
	delivery_key = lines + "_reparto"
	add_child(driver)
	driver.setup(look.duplicate())
	driver.collision_layer = 0
	driver.set_down = true
	if G:
		driver.collision_mask = G.ON_FOOT_MASK
		if prefix in ["pizza","emir"]:
			driver.look_data = look
			driver.name_key = "n_"+driver.id
			driver.display_name = driver.shown_name()
			driver.set_meta("food_courier",self)
			rest = Break.new(G,driver.id,look,Vector2.ZERO)
	driver.hide()
	add_child(vehicle)
	vehicle.build(false)
	_dress()
	vehicle.stand.hide()
	vehicle.hide()
	add_child(exhaust)
	exhaust.max_distance = 24.0
	exhaust.unit_size = 5.0
	reset()

func _dress() -> void:
	pass

func reset() -> void:
	super.reset()
	if rest != null:
		rest.reset()
	distant_time = 0.0
	parcel.hide()
	driver.tick_bark(30.0)
	way_back.clear()
	stop_time = 0.0
	returning = false
	wait = randf_range(1.0, 5.0)

func ready_to_ride(dt: float) -> bool:
	# Finish the round before changing clothes, even if the shop has closed.
	if rest != null and rider == null and G.phase in ["free","play"]:
		if not _hours():
			rest.tick(dt)
			return false
		if not rest.leave():
			return false
	return super.ready_to_ride(dt)

func chat() -> void:
	if rider != driver or spill > 0.0 or not driver.visible:
		return
	driver.tick_bark(30.0)
	speed = 0.0
	# Re-seating a rider at a doorstep pulls their hand away from the order.
	if stop_time <= 0.0:
		_place(0.0,0.0,0.0)
	var chats: Array = Loc.t(driver.id+"_charla")
	G.talk_npc = driver
	G.say(driver.shown_name(),chats[next_chat],driver.voice,null,driver)
	next_chat = (next_chat+1)%chats.size()

# Keep only indices so changing language also updates an unfinished rotation.
func _line(key: String) -> String:
	var lines: Array = Loc.t(key)
	var remaining: Array = sayings.get(key, [])
	if remaining.is_empty():
		remaining = range(lines.size())
		remaining.shuffle()
		if remaining.size() > 1 and remaining.back() == last_line.get(key, -1):
			remaining.push_front(remaining.pop_back())
		sayings[key] = remaining
	last_line[key] = remaining.pop_back()
	return lines[last_line[key]]

func _say_nearby(key: String, pp: Vector2) -> void:
	if rider.p.distance_to(pp) <= 24.0:
		driver.bark(_line(key), 3.2)

func _pickup() -> Dictionary:
	return {}

func _addresses() -> void:
	shop = _pickup()
	for h in MapData.houses:
		if h.id in addresses:
			var mid := Vector2(h.o[0],h.o[1]) + Vector2(h.u[0],h.u[1]) * float(h.len)*0.5
			homes[h.id] = mid

# Unlike a pedestrian, a rider needs a legal return trip too, including temporary closures.
func _path(start: int, end: int) -> Array:
	return street_path(start,end,_open)

static func street_path(start: int, end: int, allowed: Callable) -> Array:
	if start < 0 or end < 0 or start == end:
		return []
	var queue := [start]
	var previous := {start:-1}
	var cursor := 0
	while cursor < queue.size():
		var a: int = queue[cursor]
		cursor += 1
		for b: int in MapData.neighbours(a):
			if previous.has(b) or not allowed.call(a,b):
				continue
			previous[b] = a
			if b == end:
				var path := [end]
				while path.back() != start:
					path.push_back(previous[path.back()])
				path.reverse()
				return path
			queue.append(b)
	return []

# For a shop partway along a street, leave via the nearer legal end in the
# direction of the customer. On return, stop outside the shop, not at a junction.
func _leg(end: int, back: bool) -> Array:
	if not shop.has("segment"):
		var start := MapData.nearest_node(shop.road)
		return _path(end,start) if back else _path(start,end)
	var s = shop.segment
	var a: int = s.na
	var b: int = s.nb
	if MapData.nodes[a].distance_squared_to(MapData.nodes[end]) < MapData.nodes[b].distance_squared_to(MapData.nodes[end]):
		a = s.nb
		b = s.na
	for i in 2:
		var first := b if back else a
		var second := a if back else b
		if _open(first,second):
			if b == end:
				return [first,second]
			var leg := _path(end,b) if back else _path(b,end)
			# If this leg would double back past the counter, take the other exit.
			if not leg.is_empty() and (leg[-2] if back else leg[1]) != a:
				if back:
					leg.append(a)
				else:
					leg.push_front(a)
				return leg
		var tmp := a
		a = b
		b = tmp
	return []

func _shop_stop(node: int) -> Vector2:
	if shop.has("segment"):
		return shop.road.move_toward(shop.door, 1.65)
	return _curb(node,shop.door)

func _order() -> bool:
	if shop.is_empty():
		_addresses()
	if shop.is_empty() or homes.is_empty():
		return false
	for i in addresses.size():
		home = addresses[next_home]
		next_home = (next_home+1) % addresses.size()
		if not homes.has(home):
			continue
		var end := MapData.nearest_node(homes[home])
		route = _leg(end,false)
		if route.is_empty():
			continue
		way_back = _leg(end,true)
		if not way_back.is_empty():
			returning = false
			edge = {"a":route[0], "b":route[1]}
			return true
	return false

func _curb(node: int, door: Vector2) -> Vector2:
	var road: Vector2 = MapData.nodes[node]
	return road.move_toward(door, 1.65)

func _spawn(pp: Vector2) -> bool:
	if not _order():
		return false
	var p := _shop_stop(edge.a)
	for o in G.traffic._around(p):
		if p.distance_to(o[0]) < o[1] + 1.0:
			return false
	rider = driver
	bike = vehicle
	rider.p = p
	var f: Vector2 = MapData.nodes[edge.b] - p
	rider.h = atan2(f.x,f.y)
	speed = 0.0
	stuck = 0.0
	_place(0.0,0.0,0.0)
	rider.show()
	bike.show()
	_say_nearby(pickup_key, pp)
	exhaust.stream = Sfx.moped_loop(bike.model)
	exhaust.play()
	set_process(true)
	return true

func _handoff() -> void:
	pass

func _witness_handoff() -> void:
	# Called only for a visible parcel, never for a pickup or a café stop.
	if rest != null and parcel.visible:
		G.folk.amistad.witness_delivery(driver.id,rider.p)

func _finish_stop() -> void:
	parcel.hide()

func distant(pp: Vector2) -> bool:
	return rider != null and rider.p.distance_squared_to(pp) > FAR_SQ

func tick(dt: float, pp: Vector2) -> void:
	if rider and spill > 0.0:
		driver.tick_bark(dt)
		_spill_tick(dt, pp)
		return
	if not rider:
		if not _spawn(pp):
			wait = 6.0
		return
	var far := distant(pp)
	# Out of sight, keep the round running without full-rate animation or gathering obstacles.
	distant_time += dt
	if far and distant_time < 0.095:
		return
	dt = distant_time
	distant_time = 0.0
	driver.tick_bark(dt)
	if stop_time > 0.0:
		_place(dt,0.0,0.0)
		if not returning:
			_handoff()
		stop_time = maxf(0.0,stop_time-dt)
		if stop_time > 0.0:
			return
		_finish_stop()
		if returning:
			if not _hours() or not _order():
				if G.sees(rider.p):
					stop_time = 5.0
				else:
					reset()
				return
		else:
			returning = true
			route = way_back
			way_back = []
			edge = {"a":route[0],"b":route[1]}
	var p := rider.p
	if stuck > 10.0 and not G.sees(p):
		reset()
		return
	var last := route.size() == 2
	var target: Vector2
	if last:
		target = _shop_stop(edge.b) if returning else _curb(edge.b,homes[home])
	else:
		target = MapData.nodes[edge.b] + _lane(edge.a,edge.b)
	var distance := p.distance_to(target)
	if distance < (0.65 if last else 1.85):
		if last:
			speed = 0.0
			stop_time = randf_range(8.0,14.0) if returning else 3.5
			_say_nearby(pickup_key if returning else delivery_key, pp)
		else:
			edge.prev = route.pop_front()
			edge.a = route[0]
			edge.b = route[1]
		return
	if far:
		if not _open(edge.a,edge.b):
			stuck += dt
			return
		# Follow the street graph outside the traffic simulation radius.
		var dir := p.direction_to(target)
		rider.h = atan2(dir.x,dir.y)
		speed = 5.7
		rider.p = p.move_toward(target,speed*dt)
		stuck = 0.0
		_place(dt,p.distance_to(rider.p),0.0)
	else:
		_drive(dt,target,last)
