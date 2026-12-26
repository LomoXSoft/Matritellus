extends RefCounted
## A set uses the normal player and the pool visit's input, pose and camera.
const Rig := preload("res://scripts/gimnasio_modelo.gd")
const Meter := preload("res://scripts/marcador_gimnasio.gd")
const TARGET := {"bike":9,"curl":8,"press":4}
const ZONES := {"bike":Vector2(0.54,0.89),"curl":Vector2(0.63,0.91),"press":Vector2(0.68,0.92)}
var G
var pool
var mode := ""
var station := -1
var origin := {}
var weights := []
var panel
var repeats := 0
var goal := 0
var earned := 0
var ready := 0.0
var phase := 0.0
var turn := 0.0
var cadence := 0.0
var side := 0
var held := false
var used := false
var recovery := 0.0
var peak := 0.0
var flash := 0.0
var success := false
var done := 0.0
var _before := ""

func _init(game,site) -> void:
	G = game
	pool = site

func active() -> bool:
	return mode!=""

func nearby(q: Vector2) -> String:
	if active():
		return mode
	station = -1
	if q.y<7.54 or q.y>15.54 or q.x<0.25 or q.x>10.9:
		return ""
	if q.x>=7.79 and q.y>10.03 and q.y<13.02 and q.x<9.21:
		return "press"
	if q.x>=8.07 and q.y>7.93 and q.y<15.23:
		return "curl"
	var nearest := 1.53*1.53
	for i in pool.bikes.size():
		var d := q.distance_squared_to(pool.bikes[i].at)
		if d<nearest:
			nearest = d
			station = i
	return "bike" if station>=0 else ""

func _available() -> bool:
	return G!=null and G.inside_of==pool and pool.visible and pool.open and G.comida.faint==null and not G.player.is_knocked()

func offer(key: String) -> void:
	if not _available() or active():
		return
	var neighbour = G.near_npc
	if neighbour!=null and (not neighbour.has_meta("gym_regular") or neighbour.state!="busy" or neighbour.p.distance_to(G.player.p)>3.2):
		neighbour = null
	if not G.coop:
		G.fisico.new_day()
		if G.fisico.remaining(key!="bike")==0:
			if neighbour!=null:
				G.talk_to(neighbour)
				return
			G.hud.toast(Loc.t("body_trained" if key=="bike" else "body_lifted"),3.5)
			return
	var count := int(TARGET[key])
	if not G.coop:
		count = mini(count,ceili(float(G.fisico.remaining(key!="bike"))/(2 if key=="press" else 1)))
	var line: String = Loc.t("gym_how_"+key)%count
	line += " "+(Loc.t("gym_practice") if G.coop else Loc.t("gym_left")%[Loc.t("body_stamina" if key=="bike" else "body_strength"),G.fisico.remaining(key!="bike")])
	_before = G.phase
	var options := [[Loc.t("gym_begin"),_choose.bind(key,count)]]
	if neighbour!=null:
		options.append([Loc.t("gym_chat")%neighbour.shown_name(),_chat.bind(neighbour)])
	options.append([Loc.t("gym_cancel"),_choose.bind("",0)])
	G.ask(null,Loc.t("gym_"+key),line,options)

func _chat(n) -> void:
	if G!=null and G.inside_of==pool:
		G.phase = _before
		G.talk_to(n)

func _choose(key: String,count: int) -> void:
	if G==null or G.inside_of!=pool:
		return
	G.phase = _before
	if key=="" or not _available() or nearby(pool.bath._at())!=key:
		return
	var c = G.player
	origin = {"p":c.p,"h":c.h,"yaw":G.cam_yaw,"pos":G.cam_pos,"aim":G.cam_look}
	mode = key
	goal = count
	repeats = 0
	earned = 0
	side = 0
	turn = 0.0
	cadence = 0.78
	ready = 1.4
	phase = 0
	recovery = 0
	flash = 0
	done = 0
	held = false
	used = false
	c._hop = 0
	c._drop = 0
	c.velocity = Vector3.ZERO
	c.inner.transform = Transform3D.IDENTITY
	c.neck.transform = Transform3D.IDENTITY
	c.anim(false,0,0,false)
	if key=="bike":
		var at: Vector2 = pool.bikes[station].at
		pool.bath._place(at+Vector2(0,0.412))
		c.h = pool.rotation.y+PI
	elif key=="press":
		pool.bath._place(Rig.BENCH)
		c.h = pool.rotation.y
		weights.append(Rig.weight(pool,true))
	else:
		var z := 9.02 if pool.bath._at().y<11.54 else 14.06
		pool.bath._place(Vector2(8.745,z))
		c.h = pool.rotation.y-PI/2
		for i in 2:
			weights.append(Rig.weight(pool,false))
	if pool.crew!=null:
		pool.crew.give_way(pool.bath._at())
	c.sync()
	pose()
	c.reset_physics_interpolation()
	panel = Meter.new()
	panel.gym = self
	G.hud.play_ui.add_child(panel)
	G._blink()

func stop(back: bool) -> void:
	if not active():
		return
	if mode=="bike":
		Rig.crank(pool.bikes[station],0)
	mode = ""
	for item in weights:
		item.hide()
		item.queue_free()
	weights.clear()
	panel.gym = null
	panel.hide()
	panel.queue_free()
	panel = null
	held = false
	var c = G.player
	c._fl.rotation = Vector3.ZERO
	c._fr.rotation = Vector3.ZERO
	pool.bath._reset_pose()
	if back and G.inside_of==pool:
		c.p = origin.p
		c.h = origin.h
		G.cam_yaw = origin.yaw
		G.cam_pos = origin.pos
		G.cam_look = origin.aim
		c.sync()
		c.reset_physics_interpolation()
		G._blink()
	origin.clear()

func finish() -> void:
	stop(false)
	G = null
	pool = null

func _blocked() -> bool:
	return G.paused or G.indoors_busy() or G.menu.visible or G.map_open or G.in_cutscene() or G.inventario.open

func in_zone() -> bool:
	var zone: Vector2 = ZONES[mode]
	return phase>=zone.x and phase<=zone.y

func _score(hit: bool) -> void:
	success = hit
	flash = 0.42
	if not hit:
		cadence = maxf(0.75,cadence-0.09)
		return
	repeats += 1
	earned += G.fisico.train(2 if mode=="press" else 1,mode!="bike")
	cadence = minf(1.14,cadence+0.052)
	if repeats>=goal or (not G.coop and G.fisico.remaining(mode!="bike")==0):
		done = 1.05

func action() -> void:
	if not active() or ready>0 or done>0 or recovery>0 or _blocked() or not _available():
		return
	match mode:
		"bike":
			if not used:
				used = true
				_score(in_zone())
		"curl":
			held = true
		"press":
			_return_weight(in_zone())

func _return_weight(hit: bool) -> void:
	held = false
	peak = phase
	recovery = 0.54
	_score(hit)

func tick(dt: float) -> void:
	if not _available():
		stop(true)
		return
	if _blocked():
		return
	dt = minf(dt,0.1)
	panel.queue_redraw()
	flash = maxf(0,flash-dt)
	if ready>0:
		ready = maxf(0,ready-dt)
		return
	if done>0:
		done = maxf(0,done-dt)
		if done<=0:
			stop(true)
			return
	if recovery>0:
		recovery = maxf(0,recovery-dt)
		phase = peak*smoothstep(0,0.54,recovery)
		if recovery<=0:
			side = 1-side
		return
	if mode=="bike":
		turn += dt*cadence
		if turn>=1:
			turn -= 1
			if not used and done<=0:
				_score(false)
			used = false
		phase = turn
	elif done<=0:
		if mode=="curl" and not held:
			return
		if mode=="curl" and not Input.is_action_pressed("interact"):
			_return_weight(in_zone())
			return
		phase = minf(1,phase+dt*(0.78 if mode=="curl" else 0.57+0.035*repeats))
		if phase>=1:
			_return_weight(false)

func pose() -> void:
	var c = G.player
	c.h = pool.rotation.y+(PI if mode=="bike" else (-PI/2 if mode=="curl" else 0.0))
	c.sync()
	c.vis.rotation = Vector3.ZERO
	c.inner.scale = Vector3.ONE
	match mode:
		"bike":
			Rig.pedal(c,pool.bikes[station],TAU*turn)
		"curl":
			Rig.curl(c,weights,side,smoothstep(0,1,phase))
		"press":
			Rig.press(c,weights[0],1.0-smoothstep(0,1,phase))

func camera() -> void:
	var q: Vector2 = pool.bath._at()
	var aim := Vector3(q.x,1.1,q.y)
	var eye := aim+Vector3(-3.16,1.94,1.46 if q.y<11 else -1.46)
	if mode=="bike":
		aim = Vector3(q.x,1.62,q.y-0.3)
		eye = aim+Vector3(3.38 if q.x<5 else -3.38,1.06,-2.16 if q.y>11 else -1.84)
	elif mode=="press":
		aim = Vector3(q.x,1.24,q.y)
		eye = aim+Vector3(-2.85,2.55,-1.23)
	G.cam_pos = pool.transform*eye
	G.cam_look = pool.transform*aim
	G.cam.position = G.cam_pos
	G.cam.look_at(G.cam_look)
