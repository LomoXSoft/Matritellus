extends RefCounted
## Only the last completed lead is saved. The car, actors and borrowed viewfinder
## belong to this outing, never to the save or to Juani’s camera unlock.
const Parts = preload("res://scripts/parts.gd")
const START := Vector2(100.5,-1085.2)
const END := Vector2(-5.4,-689.1)
const CAST := ["viuda","divorciado","solteron"]
const FILM := ["casa","abogado","seguro"]
const OUTCOMES := ["ella","el","turnos"]
var G
var previous := "free"
var driver := {}
var warning := 0.0
var elapsed := 0.0
var retry := 0.0
var focus_time := 0.0
var raised := false
var set_up := false
var props: Node3D
var saved := {}
var scene := false
var player_visible := true

func _init(game):
	G = game

func active() -> bool:
	return G.side!=null and G.side.get("id")=="hipoteca"

func _played(id: String) -> bool:
	return G.folk.data.get(id,{}).get("played",false)

func available() -> bool:
	if G.coop or G.chavisca or G.stats.has("hip_fin") or MapData.town!="": return false
	return G.stats.has("hip_etapa") or (G.folk.knows("divorciado") and G.folk.knows("viuda") \
		and (_played("solteron") or _played("divorciado")) and (_played("viuda") or _played("maite")))

func givers(free_hands: bool) -> Array:
	if not free_hands or not available(): return []
	var v = G.tenis.viuda
	if v.plan(G)!="padel" or v.activity!="padel" or not v.sports or not v.n.still or v.n.away: return []
	for id in CAST:
		if G.eventos.keeper_at(id): return []
	return [v.n]

func objective() -> String:
	if G.stats.has("hip_fin"): return Loc.t("log_done")
	if not active(): return Loc.t("hip_gate")
	return Loc.t("hip_obj_"+G.side.stage)

func place() -> Vector2:
	match G.side.stage:
		"casa": return Vector2(-0.13,-697.55)
		"abogado": return G.world.real_largo.spot(32.0,1.3)
		"seguro": return G.world.sopiss.door
		"terraza": return G.world.plaza.spot(-6.1,50.7)
		"seguir": return driver.car.p if is_instance_valid(driver.get("car")) else START
	return START

func show() -> void:
	G.hud.set_objective(G._tag(),objective())
	G.set_target(place(),G.side.stage=="salida")
	if G.side.stage=="seguir": G.target_follow = driver.get("car")

func start(before: String) -> void:
	previous = before
	G.phase = before
	if G.side!=null or not available(): return
	G.side = {"id":"hipoteca","stage":"salida","who":"viuda"}
	if G.stats.has("hip_etapa"):
		_begin()
	else:
		_lines("intro",_begin)

func _begin() -> void:
	if not active(): return
	var t = G.tenis
	var p = G.paseos
	t.viuda._stop(t)
	for id in CAST:
		var n = G.named[id]
		p.interrupt(n)
		p.release(n)
		p.horarios.clear(id)
		t.activity.erase(id)
		saved[id] = [n.home,n.still,n.h]
		p.settle(n)
		n.state = "busy"
		n.away = true
		n.visible = false
	t.clear()
	for id in CAST: G.named[id].state = "busy"
	G.hud.show_card(Loc.t("hip_title"),Loc.t("hip_loan") if not G.stats.get("camara",false) else "")
	_step(G.stats.get("hip_etapa","salida"))

func _step(step: String) -> void:
	if not active(): return
	_clear_set()
	G.phase = previous
	G.side.stage = step
	G.stats.hip_etapa = step
	show()
	G._save(G.save_si)

func tick(dt: float, pp: Vector2) -> void:
	if G.dlg!=null or G.phone_call!=null or G.indoors or G.cine_lock: return
	var step: String = G.side.stage
	if step=="seguir":
		_tail(dt,pp)
		return
	var distance := pp.distance_to(place())
	if step=="salida":
		retry = maxf(0,retry-dt)
		if retry<=0 and G.in_car!=null and distance<48.0: _depart()
		return
	if distance>70:
		if set_up: _clear_set()
		return
	if not set_up: _stage(step)
	if step=="terraza":
		if distance<5.0 and G.in_car==null and not G.police.chasing:
			G.camara.set_on(false)
			_closeup()
			_lines("careo",_verdict)
		return
	_record(dt,distance)

func _depart() -> void:
	var nodes: Array = G.traffic.route_nodes(START,END,true)
	if nodes.size()<2:
		_retry()
		return
	# A parked vehicle can overlap the junction on some saves. Find an
	# empty stretch in the same lane, keeping the rest of the route.
	for i in nodes.size()-1:
		var a: Vector2 = MapData.nodes[nodes[i]]
		var b: Vector2 = MapData.nodes[nodes[i+1]]
		var u := a.direction_to(b)
		for metres in range(0,int(a.distance_to(b))-4,6):
			var at := a+Vector2(-u.y,u.x)+u*metres
			if at.distance_to(START)>40 or not G.traffic.room_for_car(at,3.5): continue
			driver = G.traffic.add("panda",0xd73636,nodes[i],nodes[i+1])
			driver.car.place(at,atan2(u.x,u.y))
			driver.route = nodes.slice(i+2)
			break
		if not driver.is_empty() or START.distance_to(b)>40: break
	if driver.is_empty():
		retry = 1.0
		G.hud.toast(Loc.t("hip_space"),1.0)
		return
	driver.car.seat(G.named.divorciado.look_data,0,true)
	driver.pace = 0.88
	G.side.stage = "seguir"
	elapsed = 0
	warning = 0
	show()

func _tail(dt: float,pp: Vector2) -> void:
	if not is_instance_valid(driver.car) or driver not in G.traffic.list or driver.car.flipped():
		_retry()
		return
	elapsed += dt
	var gap := pp.distance_to(driver.car.p)
	if elapsed>180 or (gap>95 or (gap<8 and elapsed>4)):
		if warning==0: G.hud.toast(Loc.t("hip_close" if gap<8 else "hip_far"))
		warning += dt
		if warning>3.5 or elapsed>180: _retry()
		return
	warning = 0
	if driver.car.p.distance_to(END)<13:
		_release_car()
		_step("casa")

func _retry() -> void:
	_release_car()
	G.side.stage = "salida"
	retry = 5
	show()
	G.hud.toast(Loc.t("hip_retry"),4.5)

func _release_car() -> void:
	if driver.is_empty(): return
	G.target_follow = null
	# A stolen or towed car no longer belongs to traffic.
	if driver in G.traffic.list:
		G.traffic.release(driver)
		if is_instance_valid(driver.car) and driver.car!=G.in_car: driver.car.queue_free()
	driver = {}

func _actor(id: String, at: Vector2, facing: Vector2):
	var n = G.named[id]
	n.home = at
	n.h = atan2(facing.x,facing.y)
	n.still = true
	n.away = false
	n.visible = true
	n.scene_idle = true
	n.state = "busy"
	G.paseos._put(n,at)
	return n

func _piece(col: int,pos: Vector3,size: Vector3,kind := "box") -> void:
	props.add_child(Parts.part(kind,col,pos,size))

func _stage(step: String) -> void:
	set_up = true
	var a := place()
	props = Node3D.new()
	G.add_child(props)
	props.global_position = MapData.at(a,MapData.foot(a)-MapData.height(a))
	match step:
		"casa":
			var man = _actor("divorciado",a,Vector2(-1,0.5))
			_actor("solteron",a+Vector2(0,1.55),Vector2(-1,-0.5))
			# Two kitchen chairs out by the door, a portable telly and two beers.
			for z in [0.0,1.55]:
				_piece(0x754533,Vector3(0.35,0.58,z),Vector3(0.14,0.92,0.79))
				_piece(0xb47342,Vector3(0,0.35,z),Vector3(0.79,0.14,0.79))
				for x in [-0.29,0.29]:
					for dz in [-0.29,0.29]:
						_piece(0x754533,Vector3(x,0.16,z+dz),Vector3(0.08,0.32,0.08))
			for n in [man,G.named.solteron]:
				var model = preload("res://scripts/chara.gd").new()
				var seated: Node3D = model.sit(n.look_data,false)
				model.free()
				props.add_child(seated)
				seated.global_position = n.global_position+Vector3.UP*0.06
				seated.rotation.y = n.h
				n.vis.visible = false
				if n==man:
					seated.rotation.x = -0.12
					props.set_meta("nap",seated)
			man.bark("Zzz…",5.0)
			_piece(0xad7142,Vector3(-1.06,0.24,0.78),Vector3(0.76,0.48,1.28))
			_piece(0x312c29,Vector3(-1.16,0.83,0.78),Vector3(0.47,0.7,0.94))
			_piece(0x82b9b8,Vector3(-0.91,0.83,0.78),Vector3(0.04,0.54,0.77))
			# Vents and sockets on the back of the CRT.
			for j in 6:
				_piece(0x171820,Vector3(-1.402,0.99-0.045*j,0.78),Vector3(0.02,0.022,0.61))
			_piece(0x171820,Vector3(-1.4,0.59,0.62),Vector3(0.04,0.075,0.4))
			for z in [0.25,1.31]:
				_piece(0x94451c,Vector3(-0.79,0.62,z),Vector3(0.08,0.28,0.08),"cyl")
				_piece(0xffcd54,Vector3(-0.79,0.62,z),Vector3(0.082,0.13,0.082),"cyl")
				_piece(0x713b19,Vector3(-0.79,0.82,z),Vector3(0.04,0.14,0.04),"cyl")
		"abogado","seguro":
			var d := -1 if step=="abogado" else 1
			_actor("viuda",a,Vector2(d,1))
			var look := {"hair":0x40302b,"hair_style":4,"shirt":0x303b54,"shirt2":0xf3edd8,"top":3,"bottom":1,"glasses":1} if step=="abogado" else {"hair":0x714939,"hair_style":9,"shirt":0x8e3155,"top":1,"bottom":1}
			var clerk = G._make_npc("",look,"adult_m",a+Vector2(0,1.5))
			clerk.still = true
			clerk.h = atan2(d,-1.0)
			clerk.state = "busy"
			clerk.scene_idle = true
			clerk.sync()
			clerk._hr.position = Vector3(0.39,0.78,0.43)
			props.set_meta("clerk",clerk)
			_piece(0x80362c,Vector3(d*0.22,0.87,0.74),Vector3(0.5,0.07,0.56))
			_piece(0xfff6dd,Vector3(d*0.22,0.917,0.74),Vector3(0.43,0.025,0.49))
			for j in 4: _piece(0x785949,Vector3(d*0.22,0.935,0.6+0.07*j),Vector3(0.29,0.01,0.016))
		"terraza":
			_actor("viuda",a+Vector2(-1.35,0.42),Vector2(1,0.45))
			_actor("divorciado",a+Vector2(1.35,0.42),Vector2(-1,0.45))
			_actor("solteron",a+Vector2(0,-0.75),Vector2(0,1))
			_piece(0x434744,Vector3(0,0.38,0.63),Vector3(0.09,0.76,0.09),"cyl")
			_piece(0xf6e6c2,Vector3(0,0.78,0.63),Vector3(0.75,0.08,0.75),"cyl")
			_piece(0x763825,Vector3(0,0.84,0.63),Vector3(0.53,0.04,0.42))

func _record(dt: float,dist: float) -> void:
	var c = G.camara
	if dist>24 or not c.can():
		if raised:
			c.set_on(false)
			raised = false
			focus_time = 0
		return
	if not raised:
		raised = true
		c.set_on(true)
		c.say_sub(Loc.t("hip_frame"),3.0)
		if G.side.stage=="casa": G.named.divorciado.bark("Zzz…",4.0)
	if not c.on: return
	c.aim = true
	var subject = G.named.divorciado if G.side.stage=="casa" else G.named.viuda
	var pt: Vector3 = subject.global_position+Vector3.UP*1.35
	var framed: bool = dist>3 and c.centred(pt,25.0)
	if framed:
		framed = G.juani._clear_view(pt)
	focus_time = clampf(focus_time+dt*(c.steady() if framed else -0.65),0,2.0)
	c.meter = focus_time/2
	if dist<=3: c.say_sub(Loc.t("hip_back"),0.5)
	if focus_time<2: return
	c.set_on(false)
	var step: String = G.side.stage
	_closeup()
	_lines(step,_step.bind(["abogado","seguro","terraza"][FILM.find(step)]))

func _closeup() -> void:
	scene = true
	player_visible = G.player.visible
	G.player.visible = false
	var center: Vector3 = props.global_position+Vector3.UP*1.12
	var offset := Vector3(-4.6,0.7,-1.35)
	match G.side.stage:
		"terraza":
			offset = Vector3(0,1.52,5.4)
			center.y -= 0.53
		"seguro": offset = Vector3(4.5,0.7,1.2)
		"casa":
			offset = Vector3(-4.4,1.05,-2.25)
			props.get_meta("nap").rotation.x = 0
			G.named.divorciado.bark("",0.01)
	if G.side.stage!="terraza": center.z += 0.72
	var eye := center+offset
	G.escenas.play([[eye,eye,center,center,0.2]])

func _lines(key: String, done: Callable, i := 0) -> void:
	if not active(): return
	G.phase = "talking"
	var lines: Array = Loc.t("hip_"+key)
	if i>=lines.size():
		done.call()
		return
	var row: Array = lines[i]
	var next := _lines.bind(key,done,i+1)
	if row[0]=="yo":
		G.say(Loc.t("expo_think"),"(("+row[1]+"))","",next)
	elif row[0]=="oficina":
		G.say(Loc.t("hip_"+key+"_name"),row[1],"adult_m",next,props.get_meta("clerk"))
	else:
		var n = G.named[row[0]]
		G.say(n.shown_name(),row[1],n.voice,next,n)

func _verdict() -> void:
	var n = G.named.solteron
	var opts: Array = []
	for key in OUTCOMES: opts.append([Loc.t("hip_pick_"+key),_choose.bind(key)])
	G.ask(n,n.shown_name(),Loc.t("hip_question"),opts)

func _choose(key: String) -> void:
	_lines(key,_finish.bind(key))

func _finish(key: String) -> void:
	if not active() or G.stats.has("hip_fin"): return
	G.stats["hip_fin"] = key
	G.stats.erase("hip_etapa")
	G.folk.add("viuda",10 if key=="turnos" else (15 if key=="ella" else -5))
	G.folk.add("divorciado",10 if key=="turnos" else (15 if key=="el" else -5))
	G.money += 50
	G.add_pc(5,true)
	G.muebles.gift("boda")
	abort()
	G.chismes.mission_over("hipoteca")
	G._mission_done()
	G._refresh_counts()
	G._save(G.save_si)
	G._show_step()
	G.hud.show_card(Loc.t("hip_title"),Loc.t("hip_reward"))

func _clear_set() -> void:
	if scene:
		G.escenas.end()
		G.player.visible = player_visible
		scene = false
	if raised: G.camara.set_on(false)
	raised = false
	focus_time = 0
	if not set_up: return
	set_up = false
	if is_instance_valid(props):
		if props.has_meta("clerk"):
			var clerk = props.get_meta("clerk")
			G.npcs.erase(clerk)
			if is_instance_valid(clerk): clerk.queue_free()
		props.queue_free()
	for id in CAST:
		var n = G.named[id]
		n.away = true
		n.visible = false
		n.scene_idle = false
		n.vis.visible = true
		n.on_feet()

func abort() -> void:
	_clear_set()
	_release_car()
	for id in saved:
		var n = G.named[id]
		n.home = saved[id][0]
		n.still = saved[id][1]
		n.h = saved[id][2]
		n.state = "idle"
	saved.clear()
	retry = 0
	G.side = null
	if G.target_follow==null: G.set_target(null,false)
	if G.phase=="talking": G.phase = previous
