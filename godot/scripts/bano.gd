extends RefCounted
## A pool supplies its own local geometry. The clothes, towel and swimmer
## belong to one visit only. The saved wardrobe never becomes a bathing suit.
const Parts := preload("res://scripts/parts.gd")
const SUITS := [[0x147eac,0x16355f],[0xe84e46,0x223657],[0x09897f,0x194366]]
const SURFACE := 0.102
const BREATH := 7.0
const DIVE_DEPTH := 1.16
var games := preload("res://scripts/juegos_piscina.gd").new()
var cabins: Array[Vector2] = []
var showers: Array[Vector2] = []
var ladders: Array[Dictionary] = []
var water: Array[ShaderMaterial] = []
var lawns: Array[Rect2] = []
var G
var pool
var street := {}
var _worn := {}
var suit := -1
var basin := -1
var resting := false
var towel: Node3D
var showered := false
var _under := 0.0
var _depth := 0.0
var _time := 0.0
var _stroke := 0.0
var _pace := 0.0
var _crossing := 0.0
var _from: Vector2
var _to: Vector2
var _leaving := false
var _jump := false
var _drops: Node3D
var _spray := 0.0
var _last_shower := -1
var _splash: Node3D
var _burst := 0.0
var splash_height := 0.86
var indoor: bool
var gym

func _init(covered := false) -> void:
	indoor = covered

func begin(game,site) -> void:
	G = game
	pool = site
	G.pool_visit = self
	games.attach(self)
	if indoor:
		gym = preload("res://scripts/gimnasio.gd").new(game,site)

func finish() -> void:
	if G==null:
		return
	if not indoor:
		G.verano.finish()
	if gym!=null:
		gym.finish()
		gym = null
	games.finish()
	_restore()
	for fx in [_drops,_splash]:
		if is_instance_valid(fx):
			fx.queue_free()
	_drops = null
	_splash = null
	_spray = 0
	_burst = 0
	if G.pool_visit==self:
		G.pool_visit = null
	G = null
	pool = null

func _at() -> Vector2:
	return pool._to_frame(G.player.p)

func _place(q: Vector2) -> void:
	G.player.p = pool.spot(q.x,q.y)

func _ladder(q: Vector2) -> Dictionary:
	for item in ladders:
		if (basin<0 or item.basin==basin) and q.distance_squared_to(item.point)<1.9*1.9:
			return item
	return {}

func _edge(q: Vector2) -> int:
	for i in pool.basins.size():
		if pool.basins[i].grow(1.48).has_point(q):
			return i
	return -1

func _sprinkler(q: Vector2) -> int:
	for i in showers.size():
		if q.distance_squared_to(showers[i])<0.92:
			return i
	return -1

func _grass(q: Vector2) -> bool:
	for area in lawns:
		if not area.has_point(q):
			continue
		if Rect2(33.3,14.4,4.7,5.25).has_point(q) or pool.visitors.reserved(q):
			return false
		# Keep paths, trunks and the family's running track clear.
		if Rect2(23.5,10.3,9.3,9.1).has_point(q) or (q.y< -17 and absf(q.y-q.x+52.95)<3.0):
			return false
		for pole: Vector2 in pool.parasols:
			if absf(q.x-pole.x)<1.45 and absf(q.y-pole.y)<0.93:
				return false
		for tree in [Vector2(29,0),Vector2(35,0),Vector2(42,24)]:
			if q.distance_squared_to(tree)<3.61:
				return false
		return true
	return false

func _action() -> String:
	if G==null or G.inside_of!=pool or _crossing>0 or not G.sitting.is_empty():
		return ""
	if resting:
		return "up"
	var q := _at()
	if basin>=0:
		if _under>0:
			return "surface"
		if not _ladder(q).is_empty():
			return "exit"
		return "dive" if basin==0 else "float"
	if gym!=null:
		var exercise: String = gym.nearby(q)
		if exercise!="":
			return exercise
	if not indoor:
		var story: String = G.verano.spot(q)
		if story!="":
			return story
		var game := games.at(q)
		if game!="":
			return game
		if pool.kiosk.near(q):
			return "order" if pool.kiosk.serving() else "shut"
	elif _sprinkler(q)>=0:
		return "shower" if suit>=0 else "need"
	for c in cabins:
		if q.distance_squared_to(c)<3.61:
			return "change" if suit<0 else "dress"
	if _sprinkler(q)>=0:
		return "shower" if suit>=0 else "need"
	var ladder := _ladder(q)
	if not ladder.is_empty():
		if suit<0:
			return "need"
		return "ramp" if ladder.get("ramp",false) else "enter"
	if G.near_npc!=null:
		return ""
	var edge := _edge(q)
	if edge>=0:
		if suit<0:
			return "need"
		return "edge" if edge==0 else "small"
	if suit<0 or not G._rest_near().is_empty():
		return ""
	if towel!=null:
		return "towel" if q.distance_to(Vector2(towel.position.x,towel.position.z))<1.6 else ""
	return "spread" if _grass(q) else ""

func prompt() -> String:
	if gym!=null and gym.active():
		return "" if Touch.on else Loc.t("gym_do_"+gym.mode)
	if games.mode!="":
		return games.prompt()
	var key := _action()
	if key in ["bike","curl","press"]:
		return Loc.t("gym_p_"+key)
	if key=="ramp":
		return Loc.t("cubierta_rampa")
	if indoor and key=="small":
		return Loc.t("cubierta_ensenanza")
	if key in ["volley","games"]:
		return Loc.t("vg_p_"+key)
	if key=="surface":
		return Loc.t("bath_surface") % ceili(_under)
	return Loc.t("bath_"+key) if key!="" else ""

func interact() -> bool:
	if gym!=null and gym.active():
		gym.action()
		return true
	if games.mode!="":
		games.action()
		return true
	var key := _action()
	var q := _at()
	match key:
		"bike","curl","press":
			gym.offer(key)
		"measure":
			G.verano.observe()
		"attempt","launch":
			G.verano.attempt(self)
		"games","volley":
			games.offer(key)
		"order":
			pool.kiosk.order()
		"shut":
			G.hud.toast(Loc.t("snack_closed"),2.8)
		"change":
			_menu("suits",["blue","coral","green"])
		"dress":
			_restore()
			G._blink()
			G.hud.toast(Loc.t("bath_ready"),2.5)
		"need":
			G.hud.toast(Loc.t("cubierta_cambio" if indoor else "bath_lockers"),3.5)
		"shower":
			_shower(_sprinkler(q))
		"enter","ramp":
			_climb(_ladder(q),false)
		"exit":
			_climb(_ladder(q),true)
		"edge":
			if indoor:
				G.hud.toast(Loc.t("cubierta_borde"),3.0)
			else:
				_menu("deck",["bomb","drop"] if towel==null else ["bomb"])
		"small","float":
			G.hud.toast(Loc.t("cubierta_pie" if indoor else "bath_steps"),3.0)
		"dive":
			_under = BREATH
			if not indoor:
				G.verano.dive(self)
			Sfx.noise(0.25,-24.0)
		"surface":
			_under = 0
		"spread":
			_spread(q)
		"towel":
			_menu("beach",["lie","pack"])
		"up":
			_reset_pose()
		_:
			return basin>=0 or _crossing>0
	return true

func input(e: InputEvent) -> bool:
	if gym!=null and gym.active():
		if e.is_action_pressed("handbrake"):
			gym.stop(true)
			return true
		return e.is_action_pressed("punch")
	if not indoor and G.verano.pending and (e.is_action_pressed("handbrake") or e.is_action_pressed("punch")):
		G.verano.cancel()
		return true
	if games.mode!="":
		if e.is_action_pressed("handbrake"):
			games.jump()
			return true
		return e.is_action_pressed("punch")
	if e.is_action_pressed("punch") and (basin>=0 or resting):
		return true
	if not e.is_action_pressed("handbrake"):
		return false
	if basin>=0 or resting or _crossing>0:
		return true
	if indoor and _edge(_at())>=0:
		var ladder := _ladder(_at())
		if suit>=0 and not ladder.is_empty():
			_climb(ladder,false)
		return true
	if _edge(_at())==0 and suit>=0:
		if _ladder(_at()).is_empty():
			_bomb()
		else:
			_climb(_ladder(_at()),false)
		return true
	return false

func _menu(title: String,keys: Array) -> void:
	var phase: String = G.phase
	var opts := []
	for key in keys+["cancel"]:
		opts.append([Loc.t("bath_opt_"+key),_choose.bind(phase,key)])
	G.ask(null,Loc.t("bath_title"),Loc.t("bath_"+title),opts)

func _choose(phase: String,key: String) -> void:
	if G==null:
		return
	G.phase = phase
	if G.inside_of!=pool:
		return
	match key:
		"blue","coral","green":
			_change(["blue","coral","green"].find(key))
		"lie":
			if towel!=null:
				resting = true
				_place(Vector2(towel.position.x+0.65,towel.position.z))
				G.player.h = pool.in_h
				G.player.sync()
				pose(0)
		"pack":
			_pack()
		"bomb":
			_bomb()
		"drop":
			G.hud.toast(Loc.t("bath_grass"),3.0)
			_warn("towel")

func _change(index: int) -> void:
	if suit>=0:
		return
	suit = index
	_wear()
	G._blink()
	G.hud.toast(Loc.t("cubierta_pista" if indoor else "bath_hint"),4.5)

# The fourth meal can rebuild the player, including a meal from the bag.
func refit() -> void:
	if suit>=0 and not is_same(_worn,G.player.look):
		_wear()

func _wear() -> void:
	street = G.player.look.duplicate(true)
	var outfit := street.duplicate(true)
	var colors: Array = SUITS[suit]
	# Short-sleeve swim top and trunks. Keep face, build and hair.
	for key in ["panuelo","kerchief","pendant","toquilla","mandil","careta","carro","emblem","estampado","shirt2","shirt3","socks"]:
		outfit.erase(key)
	outfit.merge({"top":0,"shirt":colors[0],"bottom":0,"hat":"","glasses":0,"shoe_type":G.player.BAREFOOT,"shoes":colors[1]},true)
	var c = G.player
	c.set_look(outfit)
	var first: int = c.inner.get_child_count()
	c._band(colors[1],0.351,0.225,0.014)
	c._band(0xfff7e4,0.48,0.036,0.014)
	c._band(0xfff7e4,0.757,0.056,0.012)
	for side in [-1,1]:
		c._strip(0xfff7e4,side*PI/2,0.258,0.45,0.03,0.019,0.01)
	if c.physique!="":
		c.Silhouette.fit_since(c,first)
	c.FigureLight.dress(c.inner)
	c.anim(false,0,0)
	_worn = c.look

func _reset_pose() -> void:
	resting = false
	var c = G.player
	c.y = 0
	c.inner.transform = Transform3D.IDENTITY
	c.neck.transform = Transform3D.IDENTITY
	c.vis.rotation = Vector3.ZERO
	c.set_blink(0)
	c.anim(false,0,0)
	c.sync()

func _pack() -> void:
	if towel!=null:
		towel.queue_free()
		towel = null

func _restore() -> void:
	_pack()
	_last_shower = -1
	showered = false
	if basin>=0:
		_dry()
	if suit>=0:
		if is_instance_valid(G.player):
			G.player.set_look(street)
			_reset_pose()
		street = {}
		_worn = {}
		suit = -1

func _spread(q: Vector2) -> void:
	towel = Node3D.new()
	pool.add_child(towel)
	towel.position = Vector3(q.x,0.016,q.y)
	var color: int = SUITS[suit][0]
	towel.add_child(Parts.part("box",color,Vector3.ZERO,Vector3(2.42,0.021,1.14)))
	for side in [-1,1]:
		for x in [0.886,1.023]:
			towel.add_child(Parts.part("box",0xfffae7,Vector3(side*x,0.013,0),Vector3(0.054,0.007,1.14)))
	towel.add_child(Parts.part("box",SUITS[suit][1],Vector3(-0.88,0.08,0),Vector3(0.36,0.135,0.84)))
	G.hud.toast(Loc.t("bath_laid"),2.5)

func _warn(key: String) -> void:
	var guard = G.get_node_or_null("Julito")
	if guard!=null:
		guard.bather(key)

func _shower(i: int) -> void:
	if i<0:
		return
	if _drops==null:
		_drops = Node3D.new()
		pool.add_child(_drops)
		for k in 40:
			var drop := Parts.part("ball",0x91e5f5,Vector3.ZERO,Vector3(0.013,0.075,0.013))
			drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_drops.add_child(drop)
	_drops.position = Vector3(showers[i].x,0.08,showers[i].y)
	_drops.visible = true
	_spray = 2.4
	if not showered:
		G.hud.toast(Loc.t("bath_fresh"),2.7)
	showered = true
	Sfx.noise(0.68,-29.0)

func _climb(ladder: Dictionary,leaving: bool) -> void:
	var normal: Vector2 = ladder.normal if ladder.has("normal") else Vector2(ladder.side,0)
	var edge: Vector2 = ladder.point
	if not leaving:
		basin = ladder.basin
	_begin_crossing(edge+normal*(1.34 if leaving else -1.02),leaving,false)

func _bomb() -> void:
	var q := _at()
	if _edge(q)!=0 or basin>=0 or suit<0:
		return
	var safe: Rect2 = pool.basins[0].grow(-1.95)
	basin = 0
	_begin_crossing(q.clamp(safe.position,safe.end),false,true)
	if not G.verano.released:
		_warn("bomb")

func _begin_crossing(target: Vector2,leaving: bool,jump: bool) -> void:
	_from = _at()
	_to = target
	_crossing = 1.0
	_leaving = leaving
	_jump = jump
	_under = 0
	_depth = 0
	_pace = 0
	var v: Vector2 = pool.spot(target.x,target.y)-G.player.p
	G.player.h = atan2(v.x,v.y)
	G.player._hop = 0
	G.player.velocity = Vector3.ZERO
	G.player.sync()

func _dry() -> void:
	water[basin].set_shader_parameter("swimmer",Vector2(-20,-20))
	basin = -1
	_crossing = 0
	_under = 0
	_depth = 0
	_pace = 0
	if is_instance_valid(G.player):
		_reset_pose()

func _splash_at(q: Vector2) -> void:
	if _splash==null:
		_splash = Node3D.new()
		pool.add_child(_splash)
		for k in 19:
			var bead := Parts.part("ball",0xc9f9ff,Vector3.ZERO,Vector3(0.043,0.082,0.043))
			bead.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_splash.add_child(bead)
	_splash.position = Vector3(q.x,SURFACE,q.y)
	_splash.visible = true
	splash_height = 0.86
	_burst = 0.82
	Sfx.noise(0.37,-14.0)

func travel(mv: Vector2,speed: float,dt: float) -> bool:
	if gym!=null and gym.active():
		gym.tick(dt)
		return true
	if games.mode!="":
		games.travel(mv,dt)
		return true
	if not indoor and G.verano.pending:
		if mv.length_squared()<=0.01:
			G.player.h = pool.in_h
			return true
		G.verano.cancel()
	if resting:
		if mv.length_squared()>0.01:
			_reset_pose()
		return resting
	if basin<0:
		return false
	if _crossing>0:
		_crossing = maxf(0,_crossing-dt/(0.85 if _jump else 0.78))
		_place(_from.lerp(_to,smoothstep(0,1,1.0-_crossing)))
		if _crossing<=0:
			if _leaving:
				_dry()
			else:
				if _jump:
					_splash_at(_to)
					G.verano.splash()
				else:
					Sfx.noise(0.16,-25.0)
				var hint := "bath_swim" if basin==0 else "bath_steps"
				if indoor:
					hint = "cubierta_calles" if basin==0 else "cubierta_pie"
				G.hud.toast(Loc.t(hint),3.8)
		return true
	swim_move(mv,clampf(speed*0.49,1.5,3.8),dt)
	if not indoor:
		G.verano.underwater(self)
	return true

func swim_move(mv: Vector2,speed: float,dt: float) -> void:
	var start: Vector2 = G.player.p
	var rect: Rect2 = pool.basins[basin]
	var q: Vector2 = pool._to_frame(G.player.p+mv*dt*speed)
	if indoor and basin==0:
		q = pool.lane_step(_at(),q)
	var margin := 0.72 if basin==0 else 0.66
	_place(q.clamp(rect.position+Vector2.ONE*margin,rect.end-Vector2.ONE*margin))
	if mv.length_squared()>0.01:
		G.fisico.distance(start.distance_to(G.player.p),G.fisico.SWIM)
	_pace = move_toward(_pace,clampf(mv.length(),0,1),dt*3.2)
	_stroke += dt*(1.9+_pace*4.8)
	_under = maxf(0,_under-dt)
	_depth = move_toward(_depth,1.0 if _under>0 else 0.0,dt*2.15)

func _effects(dt: float) -> void:
	if _spray>0:
		_spray = maxf(0,_spray-dt)
		_drops.visible = _spray>0
		for k in _drops.get_child_count():
			var d := fposmod(_time*1.76+k*0.38197,1)
			var sign_z := 1.0 if k%2 else -1.0
			_drops.get_child(k).position = Vector3(sin(k*2.7)*0.37*d,2.29-2.25*d*d,sign_z*(0.55-d*0.44)+cos(3.2*k)*d*0.37)
	if _burst>0:
		_burst = maxf(0,_burst-dt)
		_splash.visible = _burst>0
		var t := 0.82-_burst
		for k in _splash.get_child_count():
			var off := Vector2.from_angle(k*2.4)*(0.36+t*(1.12+0.54*sin(k)))
			_splash.get_child(k).position = Vector3(off.x,t*(5.2+sin(k*1.7)*1.12-7.9*t)*splash_height/0.86,off.y)

func pose(dt: float) -> void:
	_time += dt
	_effects(dt)
	refit()
	if gym!=null and gym.active():
		gym.pose()
		return
	if games.mode!="":
		games.pose(dt)
		if games.mode=="volley":
			return
	if suit<0:
		return
	var c = G.player
	var q := _at()
	if basin<0:
		var i := _sprinkler(q)
		if i>=0 and i!=_last_shower:
			_shower(i)
		_last_shower = i
		if resting:
			c.inner.rotation = Vector3(-PI/2,0,0)
			c.inner.position = Vector3(0,0.54+0.011*sin(_time*2.2),0)
			c.neck.rotation.y = -0.13
			c.set_blink(1)
			c._fl.position.z = -0.15
			c._fr.position.z = -0.18
		return
	var surface := 1.0
	var lift := 0.0
	if _crossing>0:
		if _jump:
			surface = smoothstep(0.7,1.0,1.0-_crossing)
			lift = 1.06*sin(_crossing*PI)
		else:
			surface = smoothstep(0.14,0.93,_crossing if _leaving else 1.0-_crossing)
			lift = 0.19*sin(_crossing*PI)
	swimmer_pose(c,surface,lift,_pace,_stroke,_depth)
	var dir := Vector2(sin(c.h),cos(c.h))
	var forward: Vector2 = pool._to_frame(c.p+dir)-q
	water[basin].set_shader_parameter("swimmer",q-pool.basins[basin].position if surface>0.4 else Vector2(-20,-20))
	water[basin].set_shader_parameter("direction",forward)
	water[basin].set_shader_parameter("submerged",smoothstep(0.52,0.91,_depth))

func swimmer_pose(c,surface: float,lift: float,pace: float,stroke: float,depth: float) -> void:
	var tilt := surface*(0.16+0.94*pace+0.24*depth)
	var head := Vector3(0,1.38,0)
	var bob := 0.042*sin(stroke*1.25)
	c.vis.rotation = Vector3.ZERO
	c.inner.rotation = Vector3(tilt,0,0.06*pace*sin(stroke))
	var reach: Vector3 = c.inner.basis*head
	# Rotate about the head so the waterline stays near the shoulders.
	var height := SURFACE+0.43+bob-depth*DIVE_DEPTH
	c.inner.position = Vector3(0,lerpf(0.09,(height/c.size)-reach.y,surface)+lift,-reach.z)
	var neck := Basis(Vector3.RIGHT,-tilt*(0.94-0.8*depth))
	c.neck.transform = Transform3D(neck,head-neck*head)
	var local: Basis = c.inner.basis.inverse()
	for s in [-1,1]:
		var hand = c._hl if s<0 else c._hr
		var wave := stroke+PI if s<0 else stroke
		var reach_x: float = 0.56 if c.physique=="" else c._hx+0.08
		var tip := Vector3(s*(reach_x+0.15*sin(stroke)*pace),0.145+0.079*pace*sin(wave),0.12+0.57*pace*cos(wave))
		tip.y -= DIVE_DEPTH*depth
		var in_water: Vector3 = local*(tip-c.inner.position)
		hand.position = Vector3(s*0.4,0.65,0.14).lerp(in_water,surface)
		var foot = c._fl if s<0 else c._fr
		foot.position.z = sin(wave)*0.19*pace

func camera(dt: float,pp: Vector2) -> bool:
	if gym!=null and gym.active():
		gym.camera()
		return true
	if games.mode!="":
		games.camera()
		return true
	if basin<0:
		return false
	var f := Vector2(sin(G.cam_yaw),cos(G.cam_yaw))
	var behind := pp-f*lerpf(4.85,2.68,_depth)
	var height := 2.94+_depth*2.9
	if indoor:
		# Keep the eye between the wall and the swimmer and below the ducts.
		var bounds: Rect2 = pool.basins[basin].grow(1.86)
		var eye_local: Vector2 = pool._to_frame(behind).clamp(bounds.position,bounds.end)
		behind = pool.spot(eye_local.x,eye_local.y)
		height = minf(height,3.54)
	var eye := Vector3(behind.x,pool.level+height,behind.y)
	var aim := Vector3(pp.x+0.5*f.x,pool.level+0.48,pp.y+0.5*f.y)
	var w := 1.0-exp(-8.0*dt)
	G.cam_pos = G.cam_pos.lerp(eye,w)
	G.cam_look = G.cam_look.lerp(aim,w)
	G.cam.position = G.cam_pos
	G.cam.look_at(G.cam_look)
	return true
