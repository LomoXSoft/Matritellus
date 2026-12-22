extends "res://scripts/trasgo_servicio.gd"
## Two rows under the awnings and three on the triangular side. Follow
## the gaps between rows. The strip beside the door stays free.
const CROSS := 7.24
const LANES := [1.28,1.28,3.55,3.55,5.84,1.33,1.33,1.33,1.33]
var players := []
var pads: Array[Vector2] = []
var aside: Array[Vector2] = []
const FACING := [Vector2.RIGHT,Vector2.DOWN,Vector2(0.34,-1)]

func begin() -> void:
	super()
	if inside:
		# Different cabinets on different visits. No picking a machine
		# behind the player's back while they are playing it.
		var shift := int(G.day_n)+int(G.clock>=17)
		var arcade_z := 3.04+1.54*posmod(shift,3)
		var slot_x := 6.31-1.35*posmod(shift,4)
		pads = [Vector2(6.01,arcade_z),Vector2(slot_x,10.99),Vector2(2.16,8.36)]
		aside = [Vector2(5.1,arcade_z+(1.15 if arcade_z<5 else -1.15)),Vector2(minf(slot_x,4.75),9.46),Vector2(0.94,8.59)]

func _junction(i: int) -> Vector2:
	var q := super(i)
	if inside:
		q.y = maxf(q.y,2.1)
	return q

func seats() -> Array:
	if not room.open:
		return []
	if inside:
		return [2,3] if _rush() or _wet() or G.weekday>=5 else [2]
	if _wet():
		return []
	var pairs := [0,5,3,6,2,8,4,7]
	var count := (5 if G.weekday>=5 else 4) if _rush() else (1 if G.clock>=23 or G.clock<1 else 2)
	if Settings.lean():
		count = mini(count,3)
	var result := []
	for i in count:
		var pair: int = pairs[posmod(i+int(G.day_n)+int(G.clock>=16),pairs.size())]
		result.append(pair*2)
		result.append(pair*2+1)
	return result

func _door_path(i: int) -> Array:
	if inside:
		return super(i)
	var lane: float = LANES[i/2]
	var path := [Vector2(place.DOOR,aisle)]
	if i/2<5:
		path.append(Vector2(CROSS,aisle))
		path.append(Vector2(CROSS,lane))
	path.append(Vector2(_chair(i).x,lane))
	return path

func _show(i: int) -> void:
	super(i)
	if not inside:
		var v: Dictionary = occupied[i]
		var p: Vector2 = place.centres[i/2]
		var y: float = MapData.height(p)-place.level+place.LIFT+0.819
		v.meal.position.y = y
		v.coffee.position.y = y

func _go(i: int) -> void:
	if inside:
		super(i)
		return
	face_at = place.tables[i]
	var lane: float = LANES[i/2]
	var at := _at()
	route.clear()
	if absf(lane-at.y)>0.08:
		route.append(Vector2(CROSS,at.y))
		route.append(Vector2(CROSS,lane))
	route.append(Vector2(face_at.x,lane))
	pause = 0

func _round(dt: float) -> void:
	var at := _at()
	if not inside and route.is_empty() and pause<=dt and not carrying and (occupied.is_empty() or turn%2==1) and absf(at.y-aisle)>0.08:
		route = [Vector2(CROSS,at.y),Vector2(CROSS,aisle),Vector2(station,aisle)]
		face_at = Vector2(station,0.42)
		drinks.visible = false
		turn += 1
	super(dt)
	if not inside:
		waiter.position.y = place.ground(waiter.position.x,waiter.position.z)+place.LIFT

func finish() -> void:
	if not active:
		return
	super()
	for n in players:
		if G.near_npc==n:
			G.near_npc = null
		n.away = true
		n.visible = false
		n.tick_bark(30)

func tick(dt: float) -> void:
	super(dt)
	if not inside or not active or G.paused or G.menu.visible or G.phase not in ["free","play","talking"] or G.in_cutscene():
		return
	# Keep the counter, tokens and machine prompts accessible. Regulars
	# step aside when someone comes up to their cabinet.
	var count := 3 if _rush() or G.weekday>=5 else (2 if G.clock>=17 else 1)
	if Settings.lean():
		count = mini(count,2)
	for i in maxi(count,players.size()):
		var pos: Vector2 = room.origin+pads[i]
		if i==players.size():
			var voice: String = ["adult_f","old_m","adult_m"][i]
			var look: Dictionary = G._neighbour_look(voice)
			for key in ["carro","panuelo","toquilla","mandil","smoke"]:
				look.erase(key)
			look.merge({"voice_i":G.NEIGHBOUR_VOICES.find(voice),"hat":"","shirt":[0xcf694a,0x327b68,0x5965ad][i]},true)
			var guest = G.spawn_neighbour(pos,true,look)
			guest.set_meta("trasgo_guest",true)
			guest.scene_idle = false
			guest.lines_key = "pr_arcade"
			guest.away = true
			_layer(guest)
			players.append(guest)
		var n = players[i]
		if i>=count and not _talking(n):
			if G.near_npc==n:
				G.near_npc = null
			n.away = true
			n.visible = false
			continue
		var waiting: bool = G.player.p.distance_squared_to(pos)<2.03
		var goal: Vector2 = room.origin+aside[i] if waiting else pos
		if n.away:
			n.p = goal
			n.home = pos
			n.away = false
			n.visible = true
			n.sync()
			n.reset_physics_interpolation()
		if n.state in ["fly","down"] or _talking(n):
			continue
		n.state = "busy"
		var moving: bool = n.p.distance_squared_to(goal)>0.001
		n.p = n.p.move_toward(goal,dt*1.93)
		var dir: Vector2 = n.p.direction_to(pos) if waiting or moving else FACING[i]
		n.h = atan2(dir.x,dir.y)
		n.anim(moving,dt,1.93)
		if not moving and not waiting:
			var beat := sin(elapsed*6.6+i)
			n.box_hands(Vector3(-0.25,0.86,0.48),Vector3(0.22,0.92+0.078*beat,0.52))
			n.neck.rotation.x = -0.07+0.05*beat
		n.sync()
