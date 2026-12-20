extends Node
## A clockwise circuit with clear walking lanes between the six stops.
## The neighbours are the same people outside. Only the occupied room ticks.
const Rig := preload("res://scripts/gimnasio_modelo.gd")
const IDS := ["izan_pre","ruben_macros","julio_jogan"]
const LOOKS := [
	{"skin":0xe5a075,"shirt":0xf77942,"top":51,"hair":0x3c271c,"hair_style":3,
		"hat":"beisbol_atras","hat_color":0x342c67,"earrings":1,"physique":"mazao","shoes":0xfaf2db},
	{"skin":0xffc7a2,"shirt":0x259c87,"top":55,"hair":0x653a22,"hair_style":11,
		"face":5,"glasses":2,"build":1.12,"brows":1,"shoes":0x243451},
	{"skin":0xc7865d,"shirt":0x69388b,"top":49,"hair":0xeee1c5,"hair_style":10,"hat":"cinta",
		"hat_color":0x149eaa,"face":4,"brows":1,"brow_color":0x65514c,"eyes":2,"nose":2,
		"physique":"mazao","pendant":2,"shoes":0x139fab}]
const BIKE := [0,1,-1,-1,-1,4]
const CURL := 2
const PRESS := 3
const REST := 4
const START := [0,CURL,PRESS]
# Stand beside each machine to mount, dismount or wait for the player.
const SIDE := [Vector2(2.88,9.91),Vector2(5.78,9.91),Vector2(7.79,8.24),
	Vector2(7.28,11.54),Vector2(8.76,14.18),Vector2(3.21,13.37)]
# Waiting places stay out of the sight lines of the three exercise cameras.
const WAIT := [Vector2(2.88,11.22),Vector2(5.78,11.22),Vector2(9.71,8.02),
	Vector2(7.79,13.14),Vector2(7.72,14.57),Vector2(3.2,14.47)]
const PATH := [
	[Vector2(2.88,8.05),Vector2(5.78,8.05)],
	[Vector2(5.78,8.05),Vector2(7.79,8.05)],
	[Vector2(7.82,9.96)],
	[Vector2(7.68,11.54),Vector2(7.83,13.94)],
	[Vector2(8.34,14.49),Vector2(3.21,14.49)],
	[Vector2(3.21,11.52),Vector2(2.88,11.52)]]
const ROUND := 17.0
const SPEED := 1.94
var G
var pool
var members := []
var elapsed := 0.0
var turns := 0
var _check := 0.0
var _chat := 0
var _next_line := 4.0
var _in_room := false

func setup(game) -> void:
	G = game
	name = "Gymbros"
	process_priority = 112
	pool = G.world.climatizada.dentro
	pool.crew = self
	for i in IDS.size():
		var n = G._add_npc(IDS[i],LOOKS[i].duplicate(),"old_m" if i==2 else "adult_m",pool.out_spawn,6.0+2.6*i)
		members.append({"n":n,"street":n.home,"stop":START[i],"route":[],"weights":[],
			"inside":false,"working":false,"time":0.0,"at":SIDE[START[i]]})

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.world==null or not G.phase in ["free","play","talking"]:
		return
	_check -= dt
	if _check<=0:
		_check = 0.5
		schedule()
	if not _in_room or not pool.visible or G.inside_of!=pool:
		return
	var gym = pool.bath.gym
	if gym==null:
		return
	if gym._blocked():
		for m in members:
			if m.working and m.n.state=="busy":
				_pose(m)
		return
	step(minf(dt,0.1))

func schedule() -> void:
	if G.rondas==null or G.indoors_busy() or G.in_cutscene() or G.menu.visible:
		return
	# Exploration can open the door at night, but the regulars keep town hours.
	var want: bool = G.clock>=10 and G.clock<pool.closing(G.weekday)
	for i in members.size():
		var m: Dictionary = members[i]
		var n = m.n
		if want and m.inside:
			continue
		if n.away or n.state in ["down","fly"] or G.paseos.corrillo_with(n):
			continue
		if want!=m.inside:
			if want:
				if n.state not in ["idle","walk"] or n.has_meta("pool_guest") or G.rondas.at_centre(n) or G.sees(n.p):
					continue
				m.stop = (START[i]+turns)%SIDE.size()
			elif G.sees(m.street):
				continue
			_release(m)
			G.paseos.untether(n)
			G.paseos.settle(n)
			m.inside = want
			m.route.clear()
			n.aparte = null
			n.still = want
			n.state = "busy" if want else "idle"
			n.lines_key = ("sala_" if want else "")+n.id
			n.set_meta("gym_regular",true if want else null)
			n.tick_bark(30)
			if n._label!=null:
				n._label.width = 420
				n._label.pixel_size = 0.011
				n._label.position.y = 2.5*n.size
			m.at = SIDE[m.stop]
			n.home = _world(m.at) if want else m.street
			n.p = n.home
			n.sync()
			n.reset_physics_interpolation()
			if G.near_npc==n:
				G.near_npc = null
			if want and _in_room:
				_arrive(m)
		if not want and not n.walker and n.state in ["idle","walk"] and G.paseos.on and not G.rondas.at_centre(n):
			G.paseos.stroll(n,m.street,450.0)

func visit(on: bool) -> void:
	_in_room = on
	_check = 0
	if on:
		schedule()
		_next_line = 4
	for m in members:
		if not m.inside:
			continue
		m.n.tick_bark(30)
		if on:
			m.n.p = _world(m.at)
			if not m.working and m.route.is_empty() and m.n.state=="busy":
				_arrive(m)
			m.n.reset_physics_interpolation()
		else:
			# Complete the walk off camera. A new visit starts at the chosen station.
			m.route.clear()
			if m.n.state=="busy":
				_stand(m)

func _world(q: Vector2) -> Vector2:
	return pool.spot(q.x,q.y)

func _release(m: Dictionary) -> void:
	if not m.working:
		return
	m.working = false
	if BIKE[m.stop]>=0:
		Rig.crank(pool.bikes[BIKE[m.stop]],0)
	for item in m.weights:
		item.hide()
		item.queue_free()
	m.weights.clear()
	var n = m.n
	n.inner.transform = Transform3D.IDENTITY
	n.neck.transform = Transform3D.IDENTITY
	n._fl.rotation = Vector3.ZERO
	n._fr.rotation = Vector3.ZERO
	n.anim(false,0,0,false)

func _seat(k: int) -> Vector2:
	if BIKE[k]>=0:
		return pool.bikes[BIKE[k]].at+Vector2(0,0.412)
	if k==PRESS:
		return Rig.BENCH
	if k==CURL:
		return Vector2(8.745,9.02)
	return SIDE[k]

func _arrive(m: Dictionary) -> void:
	var k: int = m.stop
	var q := _seat(k)
	if _world(q).distance_to(G.player.p)<1.07:
		if pool.bath.gym.active() and m.at!=WAIT[k]:
			if k==PRESS:
				m.route.append(Vector2(7.68,11.54))
			m.route.append(WAIT[k])
		return
	m.working = true
	m.time = 0
	m.at = q
	var n = m.n
	n.visible = true
	n.p = _world(q)
	n.anim(false,0,0,false)
	if k==PRESS or k==CURL:
		for i in (1 if k==PRESS else 2):
			m.weights.append(Rig.weight(pool,k==PRESS))
	_pose(m)
	n.force_update_transform()
	n.reset_physics_interpolation()

func _pose(m: Dictionary) -> void:
	var n = m.n
	var k: int = m.stop
	var t: float = m.time
	n.h = pool.rotation.y+(PI if BIKE[k]>=0 else (0.0 if k==PRESS else -PI/2))
	n.sync()
	if BIKE[k]>=0:
		Rig.pedal(n,pool.bikes[BIKE[k]],t*TAU*0.84)
	elif k==CURL:
		Rig.curl(n,m.weights,int(t/1.76)%2,0.5-0.5*cos(TAU*t/1.76))
	elif k==PRESS:
		var lift := 0.5+0.5*cos(TAU*t/2.42)
		Rig.press(n,m.weights[0],lift)
	else:
		var stretch := 0.5-0.5*cos(t*2.7)
		n.inner.rotation.z = 0.09*sin(t*1.35)
		for hand in [n._hl,n._hr]:
			hand.position = Vector3(signf(hand.position.x)*(0.66+0.12*stretch),0.66+stretch*1.1,0.12)

func _stand(m: Dictionary) -> void:
	_release(m)
	m.at = SIDE[m.stop]
	var gym = pool.bath.gym
	if gym!=null and gym.active() and _world(_seat(m.stop)).distance_to(G.player.p)<1.07:
		m.at = WAIT[m.stop]
		m.n.h = m.at.direction_to(_seat(m.stop)).angle_to(Vector2.DOWN)
	m.n.p = _world(m.at)
	m.n.sync()
	m.n.reset_physics_interpolation()

# The player always has priority, including when a set starts mid-rotation.
func give_way(q: Vector2) -> void:
	for m in members:
		if not m.inside or m.n.state!="busy":
			continue
		m.n.tick_bark(30)
		if m.at.distance_to(q)<1.07:
			if m.working:
				_stand(m)
			if m.at.distance_to(q)<1.07:
				# A walker paused on the player's spot steps back into the aisle.
				m.at = WAIT[m.stop]
				m.route.clear()
				m.n.p = _world(m.at)
				m.n.reset_physics_interpolation()

func _next(m: Dictionary) -> void:
	if m.working:
		_stand(m)
	# Finish a detour before joining the next lane. At most one lap can
	# be pending if someone stands in a doorway for several minutes.
	if m.route.is_empty() and m.at==WAIT[m.stop] and m.stop==CURL:
		m.route.append(SIDE[m.stop])
	if m.route.count(SIDE[m.stop])>1:
		m.route = m.route.slice(0,m.route.find(SIDE[m.stop])+1)
	if m.stop!=PRESS or m.at!=WAIT[PRESS]:
		m.route.append_array(PATH[m.stop])
	else:
		m.route.append(Vector2(7.83,13.94))
	m.stop = (m.stop+1)%SIDE.size()
	m.route.append(SIDE[m.stop])

func step(dt: float) -> void:
	elapsed += dt
	var change := elapsed>=ROUND
	if change:
		elapsed -= ROUND
		turns += 1
	for m in members:
		if not m.inside:
			continue
		var n = m.n
		if n.state in ["down","fly"]:
			_release(m)
			continue
		if n.state!="busy":
			n.state = "busy"
			n.still = true
			_stand(m)
		if change:
			_next(m)
		if m.working:
			m.time += dt
			_pose(m)
		elif not m.route.is_empty():
			var point: Vector2 = m.route.front()
			if m.stop==REST and point==SIDE[REST] and _world(point).distance_to(G.player.p)<1.07:
				point = WAIT[REST]
				m.route[0] = point
			var pos: Vector2 = m.at.move_toward(point,dt*SPEED)
			if _world(pos).distance_to(G.player.p)<0.85:
				n.anim(false,dt,0)
				continue
			n.h = n.p.direction_to(_world(point)).angle_to(Vector2.DOWN)
			m.at = pos
			n.anim(true,dt,SPEED)
			if pos==point:
				m.route.pop_front()
		else:
			_arrive(m)
			if not m.working:
				n.anim(false,dt,0)
		if n.p.distance_squared_to(_world(m.at))>0.000001:
			n.p = _world(m.at)
		n.sync()
	_banter(dt)

func _banter(dt: float) -> void:
	if pool.bath.gym.active() or pool.bath._at().y<7.4 or pool.bath._at().x>11:
		return
	_next_line -= dt
	if _next_line>0:
		return
	var lines: Array = Loc.t("gym_chistes")
	var actor: Dictionary = members[_chat%3]
	var n = actor.n
	_next_line = 10.0 if _chat%3==2 else 3.45
	if n.state=="busy" and n.has_meta("gym_regular") and not n.is_barking():
		n.bark(lines[_chat],3.2)
		n._label.width = 515
		n._label.pixel_size = 0.0065
		n._label.position.y = 2.98 if actor.working and BIKE[actor.stop]>=0 else 2.48
	_chat = (_chat+1)%lines.size()
