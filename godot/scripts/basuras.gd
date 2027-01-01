extends RefCounted
## One municipal night round. The traffic system drives the truck between stops.
const Car = preload("res://scripts/car.gd")
const Body = preload("res://scripts/camion_basura.gd")
const Npc = preload("res://scripts/npc.gd")
const Courier = preload("res://scripts/reparto.gd")
const UNIFORM := {"hat":"cap","hat_color":0x185d50,"hair":0x583620,"skin":0xffbe88,"shirt":0xf99729,"top":4,"brows":1,"face":5,"shoes":0x202838}
# Stable looks by job, including the voice used if the truck is taken.
const CREW := [
	{"hat":"lana","hat_color":0x203b59,"hair":0xd9d9de,"hair_style":17,"skin":0xe9b58c,
		"face":12,"brows":1,"nose":2,"scale":0.93,"build":1.2,"shoe_type":1,"voice_i":2,"age_years":63},
	{"hat":"","hair":0xb5451b,"hair_style":56,"skin":0xc98e5f,"face":0,"brows":0,
		"glasses":18,"eye_color":0x3f7d4a,"lashes":1,"earrings":6,"gender":1,
		"scale":1.07,"build":0.86,"shoe_type":1,"voice_i":6,"age_years":24}
]
const NAMES := ["Eulogio","Lara"]
const CRUISE := 0.76
const RIGHT_TIME := 0.68
const LIFT_TIME := 4.95
const BANTER_GAP := 0.14
var G
var truck: Car
var body: Body
var crew: Array[Npc] = []
var topic := -1
var turn := 0
var reply_due := 0.0
var heard := false
var tipped := false
var entry := {}
var stops: Array[Dictionary] = []
var goal := {}
var done := 0
var phase := ""
var elapsed := 0.0
var retry := 0.0
var best_distance := INF
var turns_left := 0
var amber := 0.0
var bin: RigidBody3D
var home: Transform3D
var found: Transform3D
var start: Transform3D
var walk_time := 0.0
var roll_time := 0.0
var taken := false
var lid: MeshInstance3D
var closed: Transform3D

func _init(game) -> void:
	G = game
	for b in G.props.containers:
		if not is_instance_valid(b): continue
		var p: Vector2 = b.get_meta("p")
		var r := MapData.nearest_road(p)
		if r.is_empty(): continue
		var a: int = r.seg.na
		var z: int = r.seg.nb
		var u: Vector2 = r.u
		# The hydraulic fork is on the right. Never collect across the opposite lane.
		if (p-r.p).dot(Vector2(-u.y,u.x)) < 0:
			u = -u
			a = r.seg.nb
			z = r.seg.na
		var gap := p.distance_to(r.p)
		if gap < 2.45 or gap > 8.0 or not _allowed(a,z): continue
		var offset := clampf(gap-2.95,0.65,2.1)
		var along: Vector2 = r.p-u*Body.HOOK.z
		if (along-MapData.nodes[a]).dot(u)<3.8 or (MapData.nodes[z]-along).dot(u)<6.0: continue
		var at := along+Vector2(-u.y,u.x)*offset
		stops.append({"bin":b,"p":at,"u":u,"a":a,"b":z,"offset":offset})

func _allowed(a: int,b: int) -> bool:
	var s = MapData.seg_between(a,b)
	return s != null and MapData.drivable(s) and not G.traffic.quiet(s) and not G.traffic.is_closed(a,b) and G.traffic.one_way_ok(a,b)

func _spawn(at: Vector2, u: Vector2) -> bool:
	truck = Car.new()
	G.add_child(truck)
	truck.setup("basura",Car.SPECS.basura.colors[0],at,atan2(u.x,u.y))
	body = truck.inner.get_node("Basura")
	entry = G.traffic.adopt(truck)
	if entry.is_empty():
		reset()
		return false
	entry.delivery = true
	entry.patient = true
	entry.pace = CRUISE
	truck.seat(UNIFORM.duplicate(),0,true)
	truck.set_lights(true,true)
	for i in CREW.size():
		var worker := Npc.new()
		truck.inner.add_child(worker)
		worker.collision_layer = 0
		worker.collision_mask = 0
		worker.set_down = false # The step and the walk animation already set the height.
		worker.display_name = NAMES[i]
		worker.id = NAMES[i].to_lower()
		worker.lines_key = "gestad_"+worker.id
		worker.look_data = UNIFORM.merged(CREW[i],true)
		worker.voice = G.NEIGHBOUR_VOICES[worker.look_data.voice_i]
		worker.set_age()
		worker.setup(worker.look_data)
		for y in [0.47,0.62]:
			worker._band(0xe4fd94,y,0.064,0.023)
		crew.append(worker)
	_board()
	_drive_to_goal()
	return true

func _board() -> void:
	for i in crew.size():
		var w := crew[i]
		w.position = Vector3(-1.0 if i==0 else 1.0,0.44,-3.78)
		w.rotation = Vector3.ZERO
		w.anim(false,0.016,0.0)
		w.box_hands(Vector3(-0.15,0.99,0.31),Vector3(0.13,0.83,0.31))

func _return_bin() -> void:
	if is_instance_valid(lid):
		lid.transform = closed
	lid = null
	if is_instance_valid(bin):
		G.props.return_bin(bin,home)
	bin = null

func stolen() -> void:
	taken = true
	# The normal carjacking code handles the driver. Leave the crew on foot.
	for w in crew:
		var at := w.global_position
		var neighbour = G.spawn_neighbour(Vector2(at.x,at.z),false,w.look.duplicate())
		neighbour.display_name = w.display_name
		neighbour.lines_key = w.lines_key
		neighbour.line_i = w.line_i
		neighbour.robbed()
		neighbour.bark(Loc.t("gestad_robo")[crew.find(w)],3.3)
	reset()

func reset() -> void:
	_return_bin()
	if G.near_npc in crew: G.near_npc = null
	if G.talk_npc in crew: G.talk_npc = null
	if not entry.is_empty():
		G.traffic.release(entry)
		entry = {}
	for w in crew:
		if is_instance_valid(w): w.queue_free()
	crew.clear()
	if is_instance_valid(body): body.stow()
	if is_instance_valid(truck):
		truck.doze(false)
		if not taken and truck != G.in_car:
			truck.queue_free()
	truck = null
	body = null
	phase = ""
	goal = {}

func _join(pp: Vector2) -> void:
	# Walk backwards from the first collection point to an unseen approach.
	stops.sort_custom(func(x,y): return pp.distance_squared_to(x.p)<pp.distance_squared_to(y.p))
	for stop in stops:
		if pp.distance_to(stop.p)>425: break
		if not _allowed(stop.a,stop.b): continue
		var a: int = stop.a
		var b: int = stop.b
		var end: Vector2 = stop.p
		var seen := {b:true}
		for step in 7:
			var begin: Vector2 = MapData.nodes[a]
			var u: Vector2 = (MapData.nodes[b]-begin).normalized()
			var run := (end-begin).dot(u)
			var at := begin+u*maxf(5.0,run-36.0)+Vector2(-u.y,u.x)
			if run>14 and pp.distance_to(at)>26 and not G.sees(at) and G.traffic.room_for_car(at,Car.SPECS.basura.len):
				goal = stop
				_spawn(at,u)
				return
			seen[a] = true
			var prev := -1
			var best := -1.0
			for n: int in MapData.neighbours(a):
				if seen.has(n) or not _allowed(n,a): continue
				var score: float = (begin-MapData.nodes[n]).normalized().dot(u)
				if score>best:
					best = score
					prev = n
			if prev<0: break
			end = begin
			b = a
			a = prev

func _route() -> bool:
	entry.route = []
	if not _allowed(goal.a,goal.b): return false
	if entry.a==goal.a and entry.b==goal.b and (goal.p-truck.p).dot(goal.u)>-1.0: return true
	var path := Courier.street_path(entry.b,goal.a,_allowed)
	if entry.b!=goal.a and path.is_empty(): return false
	entry.route = path.slice(1)
	entry.route.append(goal.b)
	return true

func _drive_to_goal() -> void:
	truck.doze(false)
	entry.halt = false
	entry.idle = 0.0
	entry.erase("kerb")
	entry.pace = CRUISE
	phase = "drive"
	elapsed = 0.0
	_route()
	turns_left = entry.route.size()
	best_distance = truck.p.distance_to(goal.p)
	retry = 3.0

func _next() -> void:
	stops.erase(goal)
	if stops.is_empty():
		phase = "out"
		truck.doze(false)
		entry.halt = false
		entry.erase("kerb")
		entry.pace = CRUISE
		return
	var from := truck.p
	stops.sort_custom(func(x,y): return from.distance_squared_to(x.p)<from.distance_squared_to(y.p))
	goal = stops[0]
	if truck.p.distance_to(goal.p)<2.65 and truck.vel.length()<0.45 and entry.a==goal.a and entry.b==goal.b:
		_arrive()
	else:
		_drive_to_goal()

func _drive(pp: Vector2) -> void:
	var dist := truck.p.distance_to(goal.p)
	# A legal detour can take several minutes. Only time out a driver who has
	# stopped making progress, including loops that never get to the stop.
	if entry.route.size()<turns_left or dist<best_distance-6.0:
		elapsed = 0.0
		turns_left = mini(turns_left,entry.route.size())
		best_distance = minf(best_distance,dist)
	var remaining: float = (goal.p-truck.p).dot(goal.u)
	if entry.a==goal.a and entry.b==goal.b and dist<18 and remaining> -2.0:
		entry.kerb = goal.offset
		entry.pace = clampf(remaining*0.085,0.12,CRUISE)
		if remaining<0.44 and dist<2.6:
			entry.halt = true
			if truck.vel.length()<0.35:
				_arrive()
				return
	elif retry<=0 and (entry.route.is_empty() or G.traffic.is_closed(entry.b,entry.route[0])):
		entry.halt = false
		entry.erase("kerb")
		entry.pace = CRUISE
		_route()
		retry = 3.0
	if elapsed>95 or (entry.get("idle",0.0)>32 and not entry.get("at_light",false)) or truck.flipped():
		if truck.p.distance_to(pp)>32 and not G.sees(truck.p):
			stops.erase(goal)
			reset()
			retry = 2.0
		elif elapsed>95:
			_next()

func tick(dt: float,pp: Vector2) -> void:
	if taken: return
	retry -= dt
	if not is_instance_valid(truck):
		if not entry.is_empty(): reset()
		if retry<=0 and not stops.is_empty():
			retry = 2.0
			_join(pp)
		return
	amber = fmod(amber+dt,1.05)
	body.flash.visible = amber<0.14 or (amber>0.25 and amber<0.39)
	if G.talk_npc in crew and G.dlg!=null: return
	if body.pump.stream_paused: body.pump.stream_paused = false
	elapsed += dt
	match phase:
		"drive": _drive(pp)
		"out":
			if truck.p.distance_to(pp)>32 and not G.sees(truck.p): reset()
		_:
			_banter(dt,pp)
			_collect(dt)

func _quiet() -> bool:
	return G.phase in ["play","free"] and not G.indoors \
		and not G.cine_lock and G.phone_call==null and G.dlg==null and G._ask==null

func _available() -> bool:
	return phase in ["right","load","lift","return"] and _quiet()

func _clear_view(w: Npc,pp: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(w.global_position+Vector3.UP*1.35,MapData.at(pp,1.35),1|2)
	return G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func nearby(pp: Vector2) -> Npc:
	if not _available() or G.in_car!=null or G.recadera.riding: return null
	var best := INF
	var chosen: Npc
	for w in crew:
		if w.p.distance_squared_to(pp)>2.4*2.4: continue
		var score: float = G._talk_rank(w.p)
		if score<best and _clear_view(w,pp):
			best = score
			chosen = w
	return chosen

func chat(w: Npc) -> void:
	if not _available(): return
	heard = true
	reply_due = 0.0
	for other in crew: other.tick_bark(30.0)
	if body.pump.playing: body.pump.stream_paused = true
	var to_player: Vector2 = G.player.p-w.p
	w.h = atan2(to_player.x,to_player.y)
	w.rotation.y = w.h-truck.h
	G.player.h = w.h+PI
	G.talk_npc = w
	var stories: Array = Loc.t(w.lines_key)
	var lines: Array = stories[w.line_i%stories.size()]
	w.line_i += 1
	G.say(w.shown_name(),lines,w.voice,null,w)

# Even rows start with Eulogio, odd rows with Lara. Shuffle each half
# separately so the opener alternates even across the end of a cycle.
func _topics(count: int) -> Array:
	var queue: Array = G.traffic.refuse_topics[int(tipped)]
	if queue.is_empty():
		var even := range(0,count,2)
		var odd := range(1,count,2)
		even.shuffle()
		odd.shuffle()
		for i in even.size():
			queue.append(even[i])
			if i<odd.size(): queue.append(odd[i])
	return queue

# Fit the exchange into the existing animation, including the walk back.
func _time_left() -> float:
	var left := walk_time-elapsed
	if phase=="board": return left
	left += roll_time
	if phase=="return": return left
	left += LIFT_TIME
	if phase=="lift": return left
	left += roll_time
	if phase=="load": return left
	left += RIGHT_TIME
	return left+walk_time if phase=="down" else left

# Give every turn time to spot the speaker, then split the rest by text
# length. A short question should leave more time to read a long answer.
func _reading_time(lines: Array) -> float:
	var left := lines.size()-turn
	var available := _time_left()-0.2-(BANTER_GAP+0.04)*left
	if available<1.7*left: return 0.0
	var letters := 0
	for i in range(turn,lines.size()):
		letters += lines[i].length()
	var length: int = lines[turn].length()
	var share := 1.7+(available-1.7*left)*length/maxi(letters,1)
	return minf(share,clampf(1.0+length*0.06,2.1,4.2))

func _banter(dt: float,pp: Vector2) -> void:
	for w in crew: w.tick_bark(dt)
	if heard or (phase=="down" and elapsed<1.8): return
	if truck.p.distance_squared_to(pp)>144.0 or not _quiet():
		if turn>0: heard = true
		return
	if turn==0 and phase in ["lift","return","board"]: return
	reply_due -= dt
	if reply_due>0.0: return
	var stories: Array = Loc.raw("gestad_caido" if tipped else "gestad_calle")
	if topic<0: topic = _topics(stories.size()).front()
	var w := crew[(topic+turn)%2]
	if not _clear_view(w,pp):
		reply_due = 0.15
		return
	var lines: Array = stories[topic]
	var duration := _reading_time(lines)
	if duration<=0.0:
		heard = true
		return
	# Consume only when heard. Interrupting a conversation won't replay its setup.
	if turn==0: G.traffic.refuse_topics[int(tipped)].pop_front()
	var line: String = lines[turn]
	w.bark(w.display_name+"\n"+line,duration)
	turn += 1
	heard = turn==lines.size()
	reply_due = duration+BANTER_GAP

func _arrive() -> void:
	entry.halt = true
	truck.linear_velocity = Vector3.ZERO
	truck.angular_velocity = Vector3.ZERO
	truck.doze(true)
	phase = "down"
	topic = -1
	turn = 0
	heard = false
	reply_due = 0.0
	elapsed = 0.0
	body.work.show()
	bin = goal.bin
	if not is_instance_valid(bin):
		_next()
		return
	var hidden := not bin.visible
	tipped = not hidden and bin.basis.y.y<0.75
	home = G.props.collect_bin(bin)
	# The sector renderer may have rebuilt the individual pieces of this bin.
	for part in bin.get_children():
		if part is MeshInstance3D and part.position.is_equal_approx(Vector3(0,1.22,-0.04)):
			lid = part
			closed = part.transform
			break
	# A bin which was already tidied away or flung across the street returns
	# to the bay. A nearby overturned one is righted where it fell.
	var local := body.to_local(bin.global_position)
	if hidden or local.x> -1.6 or bin.transform.origin.distance_to(home.origin)>3.0:
		bin.transform = home
	found = bin.transform
	start = Transform3D(home.basis,Vector3(found.origin.x,home.origin.y,found.origin.z))
	walk_time = maxf(3.4,1.0+Vector3(-1.83,0.04,-4.19).distance_to(body.to_local(start.origin)-Vector3.BACK)/1.9)
	roll_time = maxf(1.0,start.origin.distance_to(body.bin_pose().origin)/1.25)

func _step(next: String) -> void:
	phase = next
	elapsed = 0.0

func _collect(dt: float) -> void:
	if not is_instance_valid(bin) or truck.flipped() or truck.p.distance_to(goal.p)>3.5:
		_return_bin()
		body.stow()
		_board()
		_drive_to_goal()
		return
	var k := 0.0
	match phase:
		"down","board":
			k = smoothstep(0.0,walk_time,elapsed)
			_walk(1.0-k if phase=="board" else k,dt)
			if k>=1:
				if phase=="down": _step("right")
				else:
					for w in crew: w.tick_bark(30.0)
					_board()
					body.stow()
					_return_bin()
					done += 1
					_next()
		"right":
			k = smoothstep(0.0,RIGHT_TIME,elapsed)
			bin.transform = found.interpolate_with(start,k)
			_handle(dt,false)
			if k>=1: _step("load")
		"load","return":
			k = smoothstep(0.0,roll_time,elapsed)
			var dock := body.bin_pose()
			bin.global_transform = (start.interpolate_with(dock,k) if phase=="load" else dock.interpolate_with(home,k))
			_handle(dt,true)
			if k>=1:
				if phase=="load":
					body.pump.play()
					_step("lift")
				else:
					start = home
					_step("board")
		"lift":
			k = minf(elapsed/2.1,(LIFT_TIME-elapsed)/2.1)
			body.lift(clampf(k,0.0,1.0))
			if is_instance_valid(lid):
				var hinge := Vector3(0,1.15,-0.54)
				var swing := Basis(Vector3.RIGHT,-1.23*smoothstep(0.65,0.98,k))
				lid.transform = Transform3D(swing,hinge-swing*hinge)*closed
			body.pump.pitch_scale = 1.24 if elapsed<2.6 else 0.85
			bin.global_transform = body.bin_pose()
			_handle(dt,false)
			if elapsed>=LIFT_TIME:
				body.pump.stop()
				_step("return")

# Both come round the tail, then the loader rolls the bin while the second
# worker stays at the hydraulic controls, clear of the cradle.
func _walk(t: float, dt: float) -> void:
	for i in 2:
		var step := Vector3(-1.0 if i==0 else 1.0,0.44,-3.78)
		var behind := Vector3(step.x,0.04,-4.19)
		var corner := Vector3(-1.83,0.04,-4.19)
		var end := body.to_local(start.origin)+Vector3(0,0,-1.03) if i==0 else Vector3(-1.71,0.04,-1.86)
		var mid := 0.29 if i==0 else 0.63
		var p := step.lerp(behind,minf(1,t/0.15))
		if t>0.15: p = behind.lerp(corner,(t-0.15)/(mid-0.15))
		if t>mid: p = corner.lerp(end,(t-mid)/(1-mid))
		var w := crew[i]
		var d := p-w.position
		w.position = p
		if d.length_squared()>0.000001: w.rotation.y = atan2(d.x,d.z)
		w.anim(true,dt,1.82)

func _handle(dt: float,rolling: bool) -> void:
	var loader := crew[0]
	var pos := body.to_local(bin.global_position)
	if phase=="lift":
		pos = Body.HOOK+Body.BIN
	loader.position = pos+Vector3(0,0,-1.03)
	loader.rotation.y = 0.0
	loader.anim(rolling,dt,1.15)
	if phase!="lift":
		loader.box_hands(Vector3(-0.25,0.82,0.43),Vector3(0.25,0.82,0.43))
	crew[1].rotation.y = 1.12
	crew[1].anim(false,dt,0.0)
	crew[1].box_hands(Vector3(-0.25,0.88,0.39),Vector3(0.28,0.63,0.15))
