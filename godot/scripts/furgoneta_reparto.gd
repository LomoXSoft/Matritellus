extends RefCounted
## One van. The traffic owns the moving vehicle, game.cars the unattended one.
const Car = preload("res://scripts/car.gd")
const VanBody = preload("res://scripts/furgoneta_body.gd")
const Npc = preload("res://scripts/npc.gd")
const Courier = preload("res://scripts/reparto.gd")
const Parts = preload("res://scripts/parts.gd")
# Departure times, by index in DAYS. On Saturday the lunch trip becomes the exit.
const HOURS := [6.0,7.75,9.5,11.25,13.0,13.75,16.0,17.333333,18.666666,20.0,20.75]
const OUT := 10
const Rest = preload("res://scripts/descanso_reparto.gd")
var rest: Rest
var kind: String
var look: Dictionary
var days: Array
var lunch_at: Vector2
var loading_z: float
var G
var van: Car
var body: VanBody
var driver: Npc
var box: Node3D
var fridge: AudioStreamPlayer3D
var stops := {}
var entry := {}
var day := -1
var slot := -1
var phase := ""
var goal := {}
var timer := 0.0
var retry := 0.0
var last_time := -1.0
var next_line := 0
var next_story := 0
var story: Array = []
var told := 0
var finished := false
var pause := 0.0
var taken := false
var blink := 0.0

func _init(game, model: String, uniform: Dictionary, rounds: Array, lunch: Vector2, cargo_z: float) -> void:
	G = game
	kind = model
	look = uniform
	days = rounds
	lunch_at = lunch
	loading_z = cargo_z
	rest = Rest.new(game,model,uniform,lunch)

func _allowed(a: int,b: int) -> bool:
	var s = MapData.seg_between(a,b)
	return s != null and MapData.drivable(s) and not G.traffic.quiet(s) and not G.traffic.is_closed(a,b) and G.traffic.one_way_ok(a,b)

func _address(id: String, front: Vector2) -> void:
	var r := MapData.nearest_road(front)
	if r.is_empty(): return
	var seg = r.seg
	var u: Vector2 = r.u
	var a: int = seg.na
	var b: int = seg.nb
	if (front-r.p).dot(Vector2(-u.y,u.x)) < 0 and G.traffic.one_way_ok(b,a):
		u = -u
		a = seg.nb
		b = seg.na
	var offset := clampf(MapData.fitted_hw(seg)-1.04,0.83,2.4)
	var right := Vector2(-u.y,u.x)
	# Keep space on the pavement for the open locker and the driver.
	offset = minf(offset,maxf(0.82,front.distance_to(r.p)-2.85))
	var kerb: Vector2 = r.p + right*offset - u*1.35
	var door := front.move_toward(r.p,0.67)
	stops[id] = {"id":id,"p":kerb,"u":u,"a":a,"b":b,"door":door,"offset":offset}

func addresses() -> void:
	if not stops.is_empty(): return
	for h in MapData.houses:
		if h.id in days[0] or h.id in days[1]:
			var front := Vector2(h.o[0],h.o[1])+Vector2(h.u[0],h.u[1])*float(h.len)*0.5
			_address(h.id,front)
	_address("bar",lunch_at)
	_address("out",Vector2(802,-58))

func _make_driver() -> void:
	driver = Npc.new()
	driver.id = kind
	driver.name_key = Rest.name_key(kind)
	driver.display_name = driver.shown_name()
	G.add_child(driver)
	driver.setup(look.duplicate())
	if kind=="brofost": driver.voice = "nicasio"
	driver.set_down = true
	driver.collision_layer = 0
	driver.collision_mask = G.ON_FOOT_MASK
	driver.hide()
	box = Node3D.new()
	driver.vis.add_child(box)
	box.position = Vector3(0,0.66,0.49)
	_load_box()
	box.hide()

func _load_box() -> void:
	pass

func _cooler() -> AudioStreamPlayer3D:
	return null

func _spawn(at: Vector2, u: Vector2) -> void:
	van = Car.new()
	G.add_child(van)
	van.setup(kind,Car.SPECS[kind].colors[0],at,atan2(u.x,u.y))
	van.set_meta("keep",true)
	body = van.inner.get_node(kind.capitalize())
	fridge = _cooler()
	_make_driver()
	day = G.day_n
	taken = false
	van.park()

func _release() -> void:
	if not entry.is_empty():
		G.traffic.release(entry)
		entry = {}

func reset() -> void:
	rest.reset()
	_release()
	if is_instance_valid(driver): driver.queue_free()
	if is_instance_valid(van) and van != G.in_car:
		G.cars.erase(van)
		van.queue_free()
	van = null
	driver = null
	phase = ""
	day = -1
	last_time = -1.0
	slot = -1
	retry = 0.0
	taken = false

func _route() -> bool:
	if entry.is_empty(): return false
	entry.route = []
	if not _allowed(goal.a,goal.b): return false
	var path := Courier.street_path(entry.b,goal.a,_allowed)
	if entry.b != goal.a and path.is_empty(): return false
	entry.route = path.slice(1)
	entry.route.append(goal.b)
	return true

func _leave(index: int) -> void:
	_release()
	slot = index
	goal = stops[days[day%2][slot]]
	driver.hide()
	box.hide()
	body.flash.hide()
	body.open_cargo(0.0)
	if fridge: fridge.stop()
	van.doze(false)
	van.seat(look,0,true)
	G.cars.erase(van)
	entry = G.traffic.adopt(van)
	if entry.is_empty():
		van.park()
		G.cars.append(van)
		phase = "stranded"
		timer = 0.0
		return
	entry.delivery = true
	entry.patient = true
	entry.pace = 0.88
	entry.lat = 1.0
	if not _on_street(): _route()
	phase = "driving"
	timer = 0.0

func _on_street() -> bool:
	return entry.a == goal.a and entry.b == goal.b

func _arrive() -> void:
	_release()
	van.park()
	G.cars.append(van)
	van.seat({})
	blink = 0.0
	body.flash.show()
	if fridge: fridge.play()
	story = []
	told = 0
	finished = false
	pause = 0.0
	driver.tick_bark(30.0)
	driver.p = _beside(1.34)
	driver.h = van.h+PI
	driver.sync()
	driver.show()
	phase = "lunch_walk" if goal.id=="bar" else "unload"
	timer = 0.0

func _beside(z: float) -> Vector2:
	var f := Vector2(sin(van.h),cos(van.h))
	return van.p+f*z+Vector2(-f.y,f.x)*1.69

func _walk(at: Vector2, dt: float, speed := 1.62) -> bool:
	var diff := at-driver.p
	var reached := diff.length() < 0.16
	if not reached:
		driver.h = atan2(diff.x,diff.y)
		driver.p = driver.p.move_toward(at,speed*dt)
	driver.sync()
	driver.anim(not reached,dt,speed)
	return reached

func _drive(dt: float, pp: Vector2) -> void:
	timer += dt
	var dist := van.p.distance_to(goal.p)
	if goal.id == "out" and dist < 12:
		phase = "leaving"
		entry.route = []
		return
	if _on_street() and dist < 19:
		var remaining: float = (goal.p-van.p).dot(goal.u)
		entry.kerb = goal.offset
		entry.pace = clampf(remaining*0.085,0.14,0.88)
		if remaining < 0.8 and dist < 3.5:
			entry.halt = true
			if van.vel.length() < 0.42:
				_arrive()
			return
	elif entry.has("kerb"):
		entry.erase("kerb")
		entry.pace = 0.88
	if not _on_street() and (entry.get("route",[]).is_empty() or G.traffic.is_closed(entry.b,entry.route[0])) and retry<=0:
		_route()
		retry = 3.0
	# A road closure, wreck or time jump can make a stop unreachable.
	if (timer > 110 or entry.get("idle",0.0)>24 or van.flipped()) and _unseen(pp):
		reset()
		retry = 2.0

func _unseen(pp: Vector2) -> bool:
	return van.p.distance_to(pp) > 28 and not G.sees(van.p) and (not driver.visible or not G.sees(driver.p))

# The unloading animation and the cab remain available for the delivery and theft.
# Only the driver on foot at a doorstep or on his lunch break stops for a chat.
func _available() -> bool:
	return (phase=="lunch" or (phase=="hand" and not box.visible)) and not taken

func _in_reach(pp: Vector2, radius: float) -> bool:
	if driver.p.distance_squared_to(pp)>radius*radius or G.in_car!=null or G.recadera.riding:
		return false
	if G.indoors or G.phase not in ["free","play"] or G.phone_call!=null or G.cine_lock or G.dlg!=null:
		return false
	var ray := PhysicsRayQueryParameters3D.create(MapData.at(driver.p,1.15),MapData.at(pp,1.15),1)
	return G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func can_chat(pp: Vector2) -> bool:
	return _available() and _in_reach(pp,2.4) and pp.distance_to(driver.p)<pp.distance_to(_beside(1.28))

func _new_story() -> void:
	var topics: Array = Loc.t(kind+"_charla")
	story = topics[next_story%topics.size()]
	next_story += 1
	told = 0

func _face_player(pp: Vector2) -> void:
	driver.h = atan2(pp.x-driver.p.x,pp.y-driver.p.y)
	driver.sync()

func chat() -> void:
	if not can_chat(G.player.p): return
	driver.tick_bark(30.0)
	_face_player(G.player.p)
	G.player.h = driver.h+PI
	G.talk_npc = driver
	if story.is_empty() or (told>=story.size() and finished): _new_story()
	# Continue what the player overheard, including a remark still being spoken.
	var lines := story.slice(maxi(0,told-1))
	finished = true
	told = story.size()
	G.say(driver.shown_name(),lines,driver.voice,null,driver)

# One encounter per stop. Santi volunteers a single aside. Nicasio supplies
# his own answers, but never opens a dialogue or follows someone down the road.
func _small_talk(dt: float,pp: Vector2) -> bool:
	if finished or not _available(): return false
	pause -= dt
	if pause>0.0 or driver.is_barking():
		if told>0 and driver.wave_left>0: driver.wave_pose()
		return told>0
	if told>0 and (kind!="brofost" or told>=story.size()):
		finished = true
		return false
	if not _in_reach(pp,7.0 if kind=="brofost" else 4.5):
		if told>0: finished = true
		pause = 0.25
		return false
	if story.is_empty():
		_new_story()
		driver.wave_left = 1.45
	_face_player(pp)
	var text: String = story[told]
	var duration := clampf(1.0+text.length()*0.055,3.0,4.8)
	driver.bark(text,duration)
	told += 1
	pause = duration+0.38
	return true

func _handoff(dt: float,pp: Vector2) -> void:
	timer += dt
	blink += dt
	body.flash.visible = driver.visible and phase != "lunch" and fmod(blink,0.85)<0.43
	if driver.visible:
		driver.tick_bark(dt)
	match phase:
		"unload":
			if _walk(_beside(loading_z),dt):
				driver.h = van.h+PI/2
				driver.sync()
				phase = "locker"
				timer = 0.0
		"locker":
			body.open_cargo(smoothstep(0.0,0.48,timer)-smoothstep(1.58,2.15,timer))
			if timer>=1.12: box.show()
			if timer>=2.2:
				phase = "door"
				if pp.distance_to(driver.p)<24:
					var lines: Array = Loc.t(kind+"_reparto")
					driver.bark(lines[next_line%lines.size()],3.5)
					next_line += 1
		"door","lunch_walk":
			if _walk(goal.door,dt):
				phase = "lunch" if goal.id=="bar" else "hand"
				timer = 0.0
				if phase=="lunch" and fridge: fridge.stop()
		"hand":
			driver.anim(false,dt,0)
			if timer>=1.7: box.hide()
			if box.visible:
				G.folk.amistad.witness_delivery(kind,driver.p)
			var chatting := _small_talk(dt,pp)
			if timer>=5.0 and not chatting: phase = "return"
		"lunch":
			driver.anim(false,dt,0)
			if G.clock>=16.0:
				driver.tick_bark(30.0)
				phase = "return"
			else:
				_small_talk(dt,pp)
		"return":
			if _walk(_beside(1.31),dt):
				driver.hide()
				if fridge: fridge.stop()
				body.flash.hide()
				van.doze(false)
				van.seat(look,0,true)
				# Once seated, ordinary traffic theft applies.
				entry = G.traffic.adopt(van)
				if not entry.is_empty():
					entry.halt = true
					G.cars.erase(van)
				phase = "wait"
				timer = 0.0
		"wait":
			var next := _slot()
			if next > slot: _leave(next)

func parked(c) -> bool:
	return is_instance_valid(van) and c == van and not taken and driver.visible

func entered(c) -> void:
	if c != van or taken: return
	taken = true
	_release()
	if fridge: fridge.stop()
	body.flash.hide()
	body.open_cargo(0.0)
	timer = 0.0
	phase = "stolen"
	if driver.visible:
		G.comunidad.add("com_steals")
		# (nobody is pulled out of it: as with a parked motorbike, recadera.gd -- the user, 26 Dec 2026: "20 como las aparcadas".
		# With the driver at the wheel it is game._steal, three quarters of the bar)
		G.police.add_heat(20.0)
		driver.bark(Loc.t(kind+"_robo"),4.0)

func _stolen(dt: float,pp: Vector2) -> void:
	timer += dt
	if driver.visible:
		driver.tick_bark(dt)
		if timer<2.8 and driver.p.distance_to(van.p)>2.6:
			_walk(van.p,dt,3.8)
		else:
			driver.anim(false,dt,0)
		if timer>4.0 and not G.sees(driver.p) and driver.p.distance_to(pp)>14: driver.hide()
	if day != G.day_n and G.in_car != van and _unseen(pp): reset()

func working() -> bool:
	return G.weekday!=6 and G.clock>=HOURS[0] and G.clock<(14.0 if G.weekday==5 else 21.0)

func _slot() -> int:
	if not working() or (G.weekday==5 and G.clock>=HOURS[5]): return OUT
	var result := 0
	while result<OUT and G.clock>=HOURS[result+1]:
		result += 1
	return result

# Join the road upstream, beyond the player's view, even if they are
# waiting right at today's first customer. Follow only legal approaches.
func _join(target: Dictionary, pp: Vector2, index: int) -> void:
	var road := MapData.nearest_road(Vector2(-4.9,-665)) if G.clock < HOURS[0]+0.25 else MapData.nearest_road(target.p)
	var a: int = road.seg.na if G.clock < HOURS[0]+0.25 else target.a
	var b: int = road.seg.nb if G.clock < HOURS[0]+0.25 else target.b
	var end: Vector2 = road.p
	var seen := {b:true}
	for step in 10:
		var start: Vector2 = MapData.nodes[a]
		var u: Vector2 = (MapData.nodes[b]-start).normalized()
		var run := end.distance_to(start)
		var at := end-u*minf(24.0,run-4.0)+Vector2(-u.y,u.x)*0.95
		if (run>11 and pp.distance_to(at)>26 and not G.sees(at) and _allowed(a,b)
				and G.traffic.room_for_car(at,Car.SPECS[kind].len)):
			_spawn(at,u)
			_leave(index)
			return
		seen[a] = true
		var previous := -1
		var best := -1.0
		for n: int in MapData.neighbours(a):
			if seen.has(n) or not _allowed(n,a): continue
			var score: float = (start-MapData.nodes[n]).normalized().dot(u)
			if score > best:
				best = score
				previous = n
		if previous == -1: return
		end = start
		b = a
		a = previous

# When the shift ends in view, take the box back to the cab and drive
# out instead of making either the courier or the vehicle disappear.
func _finish_shift(dt: float,pp: Vector2) -> void:
	if _unseen(pp):
		reset()
	elif driver.visible:
		if phase!="return":
			body.open_cargo(0.0)
			driver.tick_bark(30.0)
			phase = "return"
		_handoff(dt,pp)
	elif slot!=OUT:
		_leave(OUT)
	elif phase=="driving":
		_drive(dt,pp)

func tick(dt: float,pp: Vector2) -> void:
	if is_instance_valid(driver) and G.talk_npc==driver: return
	if not is_instance_valid(van) and phase!="": reset()
	if taken: _stolen(dt,pp)
	if not working():
		if is_instance_valid(van) and not taken:
			_finish_shift(dt,pp)
			if is_instance_valid(van): return
		if not taken or not driver.visible: rest.tick(dt)
		return
	if not rest.leave() or taken: return
	retry -= dt
	if not is_instance_valid(van):
		if retry>0 or _slot()==OUT: return
		retry = 1.0
		addresses()
		var index := _slot()
		var target: Dictionary = stops.get(days[G.day_n%2][index],{})
		if target.is_empty() or pp.distance_to(target.p)>420: return
		if not _allowed(target.a,target.b): return
		_join(target,pp,index)
		if not is_instance_valid(van): return
	if day!=G.day_n or (last_time>=0 and absf(G.clock-last_time)>0.6):
		if _unseen(pp):
			reset()
			return
	last_time = G.clock
	if phase=="stranded":
		if _unseen(pp): reset()
	elif phase=="driving":
		_drive(dt,pp)
	elif phase=="leaving":
		if _unseen(pp): reset()
	else:
		_handoff(dt,pp)
