extends RefCounted
## One service per dining area. Guests use the normal neighbourhood and seat
## systems. The staff are local figures, so the player can always pass them.
const Chara := preload("res://scripts/chara.gd")
const Parts := preload("res://scripts/parts.gd")
const SHIRTS := [0x447e99,0xc65839,0xd59732,0x44634b,0x9b6077,0x655074,0x2d8279,0x746651]
const VOICES := ["adult_f","adult_m","old_m","old_f","adult_m","adult_f","adult_f","old_m","adult_m","adult_f"]
var aisle := 3.405
var station := 13.13
var lane_x := 1.19
const TRAY_HEIGHT := 0.96
var G
var place
var room
var inside: bool
var active := false
var waiter
var bartender
var tray: Node3D
var drinks: Node3D
var patrons := []
var occupied := {}
var elapsed := 0.0
var check := 0.0
var filling := false
var route: Array = []
var pause := 0.0
var turn := 0
var face_at := Vector2.ZERO
var carrying := false
var dropping := 0.0
var hungry := -1
var destination: Vector3
var bar_target := -3.72
var bar_wait := 0.0

func setup(game,area,restaurant) -> void:
	G = game
	place = area
	room = restaurant
	inside = place==room

func update(on: bool,dt: float) -> void:
	if not on:
		finish()
		return
	if not active:
		begin()
	tick(dt)

func _wet() -> bool:
	return G.raining or G.rain>0.25

func _rush() -> bool:
	return (G.clock>=13 and G.clock<16) or (G.clock>=20 and G.clock<22.75)

func seats() -> Array:
	if not room.open:
		return []
	var h: float = G.clock
	var weekend: bool = G.weekday>=5
	var wet := _wet()
	var amount := 2
	if _rush():
		amount = (6 if inside else 8)+(2 if weekend else 0)
	elif h>=8 and h<11 or h>=17 and h<19.5:
		amount = 4 if not weekend else 6
	elif h<8 or h>=23:
		amount = 1
	if wet:
		amount = mini(8,amount+2) if inside else mini(4,maxi(0,amount-2))
	if Settings.lean():
		amount = mini(4 if inside else 6,amount)
	# Book whole pairs from the far tables first. Keep the table closest
	# to the entrance for the player, and stay under the canopy in rain.
	var order: Array = [3,1,4,2] if inside else place.terrace_pairs(wet)
	if not inside:
		amount = place.terrace_count(amount,weekend,_rush(),wet)
	var result := []
	var start := posmod(int(G.day_n)+int(h>=16),order.size())
	for i in order.size():
		var pair: int = order[(i+start)%order.size()]
		result.append(pair*2)
		result.append(pair*2+1)
	return result.slice(0,amount)

func _layer(root: Node3D) -> void:
	if inside:
		for m in root.find_children("*","MeshInstance3D",true,false):
			m.layers = room.INDOORS

func _staff(bar: bool):
	var n = Chara.new()
	n.name = "Barra" if bar else ("Sala" if inside else "Terraza")
	n.merge_ok = true
	var look := {"shirt":0xfff9ef,"top":11,"hair":0x42281d,"skin":0xe9b58c,
		"hair_style":1,"eyes":0,"shoes":0x24212a,"mandil":room.uniform,"kerchief":room.uniform,"scale":1.04}
	if bar:
		look.merge({"hair_style":3,"hair":0x49322a,"glasses":1,"pendant":7,"mandil":-1,"top":15,"eyes":2,"scale":1.09},true)
	elif inside:
		look.merge({"hair_style":21,"lashes":1,"eyes":1,"earrings":2,"hair":0x683728},true)
	else:
		look.merge({"hair_style":6,"skin":0xd49a6a,"hat":"cap","hat_color":room.uniform},true)
	look.merge(room.staff_looks.get(n.name,{}),true)
	n.setup(look)
	n.collision_layer = 0
	n.collision_mask = 0
	place.add_child(n)
	if not bar:
		tray = Node3D.new()
		n.inner.add_child(tray)
		tray.position = Vector3(0,TRAY_HEIGHT,0.698)
		tray.add_child(Parts.part("cyl",0x273440,Vector3.ZERO,Vector3(0.331,0.038,0.331)))
		tray.add_child(Parts.part("cyl",0xd3c5a6,Vector3(0,0.023,0),Vector3(0.306,0.012,0.306)))
		drinks = cups()
		tray.add_child(drinks)
		drinks.position.y = 0.033
	_layer(n)
	return n

static func cups(single := false) -> Node3D:
	var root := Node3D.new()
	for s in ([0] if single else [-1,1]):
		var p := Vector3(s*0.126,0,0)
		root.add_child(Parts.part("cyl",0xffeddb,p+Vector3.UP*0.078,Vector3(0.091,0.155,0.091)))
		root.add_child(Parts.part("cyl",0x57321e,p+Vector3.UP*0.158,Vector3(0.077,0.008,0.077)))
		root.add_child(Parts.part("ball",0xffeddb,p+Vector3(0.091*(1 if single else s),0.082,0),Vector3(0.049,0.041,0.022)))
	Parts.merge_under(root,[],true)
	return root

func begin() -> void:
	if waiter==null:
		waiter = _staff(false)
		if inside:
			bartender = _staff(true)
	waiter.visible = true
	waiter.position = Vector3(lane_x,0,7.84) if inside else Vector3(station,0,aisle)
	waiter.h = PI if inside else PI/2
	waiter.sync()
	waiter.reset_physics_interpolation()
	if inside:
		bartender.visible = true
		bartender.position = Vector3(-1.27,0.056,11.31)
		bartender.h = PI
		bartender.sync()
		bar_target = -1.27
		bar_wait = 2.5
	route.clear()
	active = true
	filling = true
	check = 0
	turn = 0
	pause = 0.7
	face_at = Vector2(lane_x,5.1) if inside else Vector2(station+2.6,aisle)
	drinks.visible = true

func finish() -> void:
	if not active:
		return
	if carrying:
		_land()
	waiter.visible = false
	if inside:
		bartender.visible = false
	for i in occupied.keys():
		_hide(i)
	active = false

func _new_guest(at: Vector2) -> Dictionary:
	var i := patrons.size()
	var voice: String = VOICES[i]
	var look: Dictionary = G._neighbour_look(voice)
	for key in ["carro","panuelo","toquilla","mandil","smoke"]:
		look.erase(key)
	look.merge({"voice_i":G.NEIGHBOUR_VOICES.find(voice),"hat":"","shirt":SHIRTS[i%SHIRTS.size()],
		"scale":0.92+0.026*(i%4),"build":0.95 if i%2 else 1.04},true)
	var n = G.spawn_neighbour(at,true,look)
	n.set_meta("trasgo_guest",true)
	n.scene_idle = false
	_layer(n)
	var meal: Node3D = room.plate(i%room.dishes.size(),place)
	meal.scale = Vector3.ONE*0.81
	var coffee := cups(true)
	place.add_child(coffee)
	coffee.scale = Vector3.ONE*1.04
	_layer(coffee)
	var v := {"npc":n,"meal":meal,"coffee":coffee,"chair":-1,"path":[],"leaving":false,"offset":i*2.37}
	patrons.append(v)
	return v

func _hide(i: int) -> void:
	var v: Dictionary = occupied[i]
	var n = v.npc
	if G.near_npc==n:
		G.near_npc = null
	n.away = true
	n.visible = false
	n.tick_bark(30.0)
	v.meal.visible = false
	v.coffee.visible = false
	v.chair = -1
	v.path = []
	occupied.erase(i)

func _chair(i: int) -> Vector2:
	return place._to_frame(place.chairs[i])

func _junction(i: int) -> Vector2:
	var q := _chair(i)
	return Vector2(q.x,q.y-1.42 if inside else aisle)

func _door_path(i: int) -> Array:
	var q := _junction(i)
	if inside:
		return [Vector2(0,0.91),Vector2(0,q.y),q]
	return [Vector2(place.DOOR,1.15),Vector2(place.DOOR,aisle),q]

func _show(i: int) -> void:
	var at: Vector2 = place.chairs[i]
	var v: Dictionary = {}
	for guest in patrons:
		if guest.chair<0:
			v = guest
			break
	if v.is_empty():
		v = _new_guest(at)
	var n = v.npc
	v.chair = i
	v.leaving = false
	v.path = [] if filling else _door_path(i)
	if not filling:
		var q: Vector2 = v.path.pop_front()
		at = place.spot(q.x,q.y)
		v.path.append(_chair(i))
	v.coffee.visible = false
	v.meal.visible = filling
	var dish_pos: Vector2 = place.tables[i]
	v.meal.position = Vector3(dish_pos.x,0.876,dish_pos.y)
	v.coffee.position = v.meal.position
	n.away = false
	n.visible = true
	n.state = "busy"
	n.home = place.chairs[i]
	n.p = at
	n.h = _facing(i)
	n.lines_key = room.guest_key if inside else room.outdoor_key
	n.y = 0.0
	n.anim(false,0,0)
	n.sync()
	n.reset_physics_interpolation()
	occupied[i] = v
	if filling:
		_guest(i,0.0)

func _facing(i: int) -> float:
	var dir: Vector2 = place.chairs[i^1]-place.chairs[i]
	return atan2(dir.x,dir.y)

func _sync() -> void:
	var wanted := seats()
	for i in occupied:
		var v: Dictionary = occupied[i]
		if i not in wanted and not v.leaving and v.path.is_empty() and not _talking(v.npc):
			v.path = _door_path(i)
			v.path.reverse()
			v.leaving = true
			v.meal.visible = false
			v.coffee.visible = false
			return
	var seated: int = place.table_for(G.player.p) if not G.sitting.is_empty() else -1
	for i in wanted:
		if occupied.has(i) or i==seated or (i^1)==seated or place.chairs[i].distance_to(G.player.p)<1.32:
			continue
		if not filling and G.player.p.distance_to(place.spot(0,0.91) if inside else place.spot(place.DOOR,1.15))<1.6:
			continue
		if occupied.size()>=VOICES.size():
			break
		_show(i)
		return
	filling = false

func _talking(n) -> bool:
	return G.dlg!=null and G.dlg.get("from")==n or G._ask!=null and G._ask.get("from")==n

func _guest(i: int,dt: float) -> void:
	var v: Dictionary = occupied[i]
	var n = v.npc
	if n.state in ["fly","down"]:
		v.meal.visible = false
		v.coffee.visible = false
		return
	n.state = "busy"
	var chatting := _talking(n)
	if not v.path.is_empty() and not v.leaving and not G.sitting.is_empty() and place.table_for(G.player.p)==i:
		_hide(i)
		return
	if not v.path.is_empty():
		var q: Vector2 = v.path[0]
		var goal: Vector2 = place.spot(q.x,q.y)
		var dir: Vector2 = n.p.direction_to(goal)
		var walking: bool = not chatting and (n.p.distance_squared_to(G.player.p)>0.88 or (n.p-G.player.p).dot(dir)>0)
		n.y = 0
		if walking:
			n.h = lerp_angle(n.h,atan2(dir.x,dir.y),minf(1,dt*11))
			n.p = n.p.move_toward(goal,1.62*dt)
		n.anim(walking,dt,1.62)
		n.sync()
		if n.p.distance_squared_to(goal)<0.001:
			v.path.pop_front()
			if v.path.is_empty() and v.leaving:
				_hide(i)
		return
	if n.p.distance_squared_to(place.chairs[i])>0.0001:
		n.p = place.chairs[i]
	n.h = _facing(i)
	n.y = (0.54 if inside else 0.495)-0.263*n.size
	n.anim(false,dt,0)
	var beat := elapsed+float(v.offset)
	var taste := 0.0 if chatting else pow(maxf(0,sin(beat*1.53)),5)
	n.box_hands(Vector3(-0.31,0.682,0.4),Vector3(0.23,0.716+0.277*taste,0.488-0.108*taste))
	for foot in [n._fl,n._fr]:
		foot.position = Vector3(signf(foot.position.x)*0.167,0.156,0.409)
		foot.rotation.x = -0.29
	if not chatting:
		n.neck.rotation.y = 0.16*sin(beat*0.87)
		n.neck.rotation.x = 0.038+0.085*taste
	n.sync()
	v.meal.visible = _rush() or i%4==0
	v.coffee.visible = not v.meal.visible

func tick(dt: float) -> void:
	if not active or G.paused or G.menu.visible or G.phase not in ["free","play","talking"] or G.in_cutscene():
		return
	elapsed += dt
	check -= dt
	if check<=0 and G.dlg==null and G._ask==null:
		_sync()
		check = 0 if filling else 1.85
	if not inside and G.player.p.distance_squared_to(room.door_out)>1024:
		return
	for i in occupied.keys():
		_guest(i,dt)
	if inside:
		_bar(dt)
	_round(dt)

func _bar(dt: float) -> void:
	var q := Vector2(bartender.position.x,11.31)
	bar_wait -= dt
	if room.BAR.has_point(G.player.p-room.origin):
		bar_target = clampf(G.player.p.x-room.origin.x,-5.7,-1.13)
		bar_wait = 2.75
	elif bar_wait<=0:
		bar_target = -5.34 if bar_target>-3.51 else -1.73
		bar_wait = 4.93
	var dx := bar_target-q.x
	bartender.position.x = move_toward(q.x,bar_target,dt*1.64)
	bartender.h = lerp_angle(bartender.h,PI-clampf(dx,-1,1)*1.13,dt*6.8)
	bartender.anim(absf(dx)>0.08,dt,1.64)
	if absf(dx)<0.12:
		bartender.box_hands(Vector3(-0.28,0.92,0.45),Vector3(0.279,0.96,0.49))
	bartender.sync()

func _at() -> Vector2:
	return Vector2(waiter.position.x,waiter.position.z)

func _go(i: int) -> void:
	# Return through the central aisle before changing rows.
	var from := _at()
	var q := _junction(i)
	var target: Vector2 = place.tables[i]
	face_at = target
	route.clear()
	if inside and absf(from.y-q.y)>0.03:
		# Keep the tray in the central lane while crossing the arch.
		if absf(lane_x-from.x)>0.03:
			route.append(Vector2(lane_x,from.y))
		route.append(Vector2(lane_x,q.y))
	route.append(Vector2(target.x,q.y))
	pause = 0

func deliver(i: int,point: Vector3) -> void:
	if i<0 or not active:
		return
	destination = point
	hungry = i
	carrying = true
	dropping = 0
	drinks.visible = false
	_go(i)
	_hold(0)

func cancel() -> void:
	carrying = false
	dropping = 0
	hungry = -1
	if drinks!=null:
		drinks.visible = true

func _hold(blend: float) -> void:
	var plate: Vector3 = place.to_local(tray.to_global(Vector3(0,0.032,0)))
	room.dish.position = plate.lerp(destination,blend)+Vector3.UP*(sin(PI*blend)*0.11)

func _land() -> void:
	if is_instance_valid(room.dish):
		room.dish.position = destination
		room.dish_left = 6.5
	cancel()
	drinks.visible = false
	pause = 0.47
	turn = 1

func _round(dt: float) -> void:
	if carrying and G.sitting.is_empty():
		_land()
	var at := _at()
	pause -= dt
	if route.is_empty() and pause<=0 and not carrying:
		var filled := occupied.keys()
		if filled.is_empty() or turn%2==1:
			face_at = Vector2(0,10.26) if inside else Vector2(place.DOOR,0.42)
			var stop := Vector2(lane_x,8.48) if inside else Vector2(station,aisle)
			if inside:
				route.append(Vector2(stop.x,at.y))
			route.append(stop)
			drinks.visible = false
		else:
			_go(filled[(turn>>1)%filled.size()])
			drinks.visible = true
		turn += 1
	var moving := not route.is_empty()
	var goal: Vector2 = route[0] if moving else face_at
	var dir := at.direction_to(goal)
	var speed := 2.79 if carrying else 1.54
	var delta: Vector2 = place._to_frame(G.player.p)-at
	if moving and delta.length_squared()<1.29 and delta.dot(dir)>0 and G.sitting.is_empty():
		moving = false
		dir = delta.normalized()
	if moving:
		at = at.move_toward(goal,dt*speed)
		waiter.position = Vector3(at.x,0,at.y)
		if at.distance_squared_to(goal)<0.001:
			route.pop_front()
			if route.is_empty():
				pause = 2.76
	if dir!=Vector2.ZERO:
		waiter.h = lerp_angle(waiter.h,atan2(dir.x,dir.y),minf(1,dt*10))
	waiter.anim(moving,dt,speed)
	waiter.box_hands(Vector3(-0.24,TRAY_HEIGHT-0.101,0.596),Vector3(0.24,TRAY_HEIGHT-0.101,0.596))
	waiter.sync()
	if carrying:
		if route.is_empty():
			dropping += dt
		_hold(clampf((dropping-0.26)/0.42,0,1))
		if dropping>=0.68:
			_land()
