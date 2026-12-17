extends RefCounted
## One session in the summer pool. All positions are in the pool frame.
const Parts := preload("res://scripts/parts.gd")
const Volley := preload("res://scripts/voley_verano.gd")
const Scoreboard := preload("res://scripts/marcador_verano.gd")
const COURT := Rect2(48.4,22.7,11.1,24.6)
const GAMES := ["fifty","hundred","rings","volley"]
const LIMIT := 45.0
const LANES := [1.25,-1.25,3.75]
const RECORDS := "verano_juegos"
const GOLD := 0xffc942
const WHITE := 0xfff9df
const TEAL := 0x10b6ad
var b
var G
var pool
var mode := ""
var panel
var scene: Node3D
var team := []
var origin := {}
var elapsed := 0.0
var ready := 0.0
var meters := [0.0,0.0,0.0]
var pulse := -1
var boost := 0.0
var flash := 0.0
var awards := 0
var marks := []
var cue: Node3D
var volley
var ball: Node3D
var shadow: Node3D
var _phase := ""
var _menu = null

func attach(bath) -> void:
	b = bath
	pool = b.pool
	G = b.G

func finish() -> void:
	if mode!="":
		_stop(false)
	_menu = null
	G = null
	b = null
	pool = null

func race() -> bool:
	return mode=="fifty" or mode=="hundred"

func at(q: Vector2) -> String:
	if COURT.has_point(q):
		return "volley"
	if absf(absf(q.y)-26.72)<1.72 and absf(q.x)<2.4:
		return "games"
	return ""

func _ask(title: String,line: String,keys: Array) -> void:
	var opts := []
	for key in keys:
		opts.append([Loc.t("vg_"+key),_choose.bind(key)])
	G.ask(null,Loc.t("vg_"+title),line,opts)
	_menu = G._ask

func _open() -> bool:
	return G!=null and pool.shown and G.inside_of==pool and pool.taquilla.bathing(G)

func offer(where: String) -> void:
	if not _open():
		G.hud.toast(Loc.t("vg_closed"),2.8)
		return
	if where=="games" and b.suit<0:
		G.hud.toast(Loc.t("bath_lockers"),3.0)
		return
	_phase = G.phase
	if where=="volley":
		_info("volley")
	else:
		_ask("games",Loc.t("vg_offer"),["fifty","hundred","rings","cancel"])

func _best(key: String) -> float:
	return float(G.stats.get(RECORDS,{}).get(key,0))

func _info(key: String) -> void:
	var line: String = Loc.t("vg_how_"+("race" if key in ["fifty","hundred"] else key))
	if _best(key)>0:
		line += " "+(Loc.t("vg_wins")%int(_best(key)) if key=="volley" else Loc.t("vg_time")%_best(key))
	_ask(key,line,["start_"+key,"cancel"])

func _choose(key: String) -> void:
	if G==null or _menu==null:
		return
	_menu = null
	G.phase = _phase
	if not _open():
		if mode!="":
			_stop(true)
		return
	if key=="quit":
		_stop(true)
	elif key=="resume":
		panel.show()
	elif key in GAMES:
		_info(key)
	elif key.begins_with("start_"):
		var which := key.trim_prefix("start_")
		if at(b._at())==("volley" if which=="volley" else "games") and (which=="volley" or b.suit>=0):
			_start(which)

func _piece(kind: String,color: int,where: Vector3,dims: Vector3) -> MeshInstance3D:
	var mesh := Parts.part(kind,color,where,dims)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(mesh)
	return mesh

func _start(key: String) -> void:
	if mode!="" or not _open():
		return
	origin = {"p":G.player.p,"h":G.player.h,"yaw":G.cam_yaw,"pos":G.cam_pos,"aim":G.cam_look}
	mode = key
	G.player._hop = 0
	G.player.velocity = Vector3.ZERO
	pool.kiosk._clear()
	scene = Node3D.new()
	scene.name = "JuegosVerano"
	pool.add_child(scene)
	panel = Scoreboard.new()
	panel.game = self
	G.hud.play_ui.add_child(panel)
	elapsed = 0
	ready = 2.5
	if mode=="volley":
		team = pool.visitors.borrow([0,5,6])
		volley = Volley.new()
		_court()
		_play_ball(0,Vector2.ZERO)
	else:
		b.basin = 0
		b._depth = 0
		b._under = 0
		b._pace = 0
		if race():
			team = pool.visitors.borrow([0,5])
			meters = [0.0,0.0,0.0]
			pulse = -1
			flash = 0
			boost = 0
			_lanes()
			_swim(0)
		else:
			b._place(Vector2(0,10))
			_scatter()
			_track()
	for n in team:
		n.reset_physics_interpolation()
	G.cam_yaw = pool.rotation.y+(0.0 if mode=="volley" else PI)
	G.player.h = G.cam_yaw
	G.player.sync()
	G.player.reset_physics_interpolation()
	G._blink()

func _stop(back: bool) -> void:
	mode = ""
	pool.visitors.give_back()
	team.clear()
	marks.clear()
	volley = null
	scene.hide()
	scene.queue_free()
	scene = null
	panel.game = null
	panel.hide()
	panel.queue_free()
	panel = null
	if b.basin>=0:
		b.water[0].set_shader_parameter("hunt",false)
		b._dry()
	else:
		b._reset_pose()
	if back and G.inside_of==pool:
		G.player.p = origin.p
		G.player.h = origin.h
		G.cam_yaw = origin.yaw
		G.cam_pos = origin.pos
		G.cam_look = origin.aim
		G.player.sync()
		G.player.reset_physics_interpolation()
		G._blink()
	origin.clear()

func _result(success: bool) -> void:
	var key := mode
	var line: String
	var best := _best(key)
	var record := false
	if race():
		var rank := 1+int(meters[1]>=distance())+int(meters[2]>=distance())
		line = Loc.t("vg_rank")%[rank,elapsed]
		record = best==0 or elapsed<best
	elif key=="rings":
		line = Loc.t("vg_found")%elapsed if success else Loc.t("vg_missed")%awards
		record = success and (best==0 or elapsed<best)
	else:
		line = Loc.t("vg_won" if success else "vg_lost")%volley.score
		record = success
	if record:
		if not G.stats.has(RECORDS):
			G.stats[RECORDS] = {}
		G.stats[RECORDS][key] = int(best)+1 if key=="volley" else elapsed
		if key!="volley":
			line += " "+Loc.t("vg_record")
	_stop(true)
	if _open():
		_ask(key,line,["start_"+key,"cancel"])

func prompt() -> String:
	if ready>0:
		return Loc.t("vg_ready")%ceili(ready)
	if race():
		return Loc.t("vg_row")
	if mode=="rings":
		return Loc.t("vg_air") if b._under>0 else Loc.t("bath_dive")
	return Loc.t("vg_serve" if volley.receiver==-1 else "vg_hit")

func jump() -> void:
	if not _open() or _menu!=null:
		return
	panel.hide()
	_ask(mode,Loc.t("vg_leave"),["resume","quit"])

func action() -> void:
	if ready>0 or not _open() or _menu!=null:
		return
	if race():
		var cycle := floori(elapsed)
		if cycle!=pulse:
			pulse = cycle
			if in_zone():
				boost = 1.0
				flash = 0.37
				Sfx.noise(0.13,-19.0)
	elif mode=="rings":
		b._under = 0.0 if b._under>0 else b.BREATH
		Sfx.noise(0.19,-24.0)
	elif volley.action():
		Sfx.noise(0.095,-14.0)

func travel(mv: Vector2,dt: float) -> void:
	if G.paused or G.indoors_busy() or G.menu.visible or G.map_open or G.in_cutscene() or (G.inventario!=null and G.inventario.open):
		return
	if not _open():
		_stop(true)
		return
	dt = minf(dt,0.1)
	panel.queue_redraw()
	if ready>0:
		ready = maxf(0,ready-dt)
		return
	elapsed += dt
	if race():
		_swim(dt)
	elif mode=="rings":
		_dive(mv,dt)
	else:
		var local: Vector3 = pool.transform.basis.inverse()*Vector3(mv.x,0,mv.y)
		_play_ball(dt,Vector2(-local.x,-local.z))

func camera() -> void:
	var eye: Vector3
	var aim: Vector3
	if mode=="volley":
		# Play from the fountain end so the tree beside the far baseline
		# stays behind the net, clear of the player's landing marker.
		eye = Vector3(53.85,10.8,19.95)
		aim = Vector3(53.85,1.0,33.75)
	elif race():
		var z: float = b._at().y
		var sense := 1.0 if meters[0]<50 else -1.0
		eye = Vector3(1.25,5.3,z+6.6*sense)
		aim = Vector3(1.25,0.1,z-1.6*sense)
	else:
		var q: Vector2 = b._at()
		eye = Vector3(q.x,10.6,q.y+4.8)
		aim = Vector3(q.x,0.1,q.y-0.1)
	G.cam_yaw = pool.rotation.y+(0.0 if mode=="volley" else PI)
	G.cam_pos = pool.transform*eye
	G.cam_look = pool.transform*aim
	G.cam.position = G.cam_pos
	G.cam.look_at(G.cam_look)

func distance() -> float:
	return 100.0 if mode=="hundred" else 50.0

func beat() -> float:
	return fposmod(elapsed,1.0)

func in_zone() -> bool:
	return beat()>=0.62 and beat()<=0.9

func _lanes() -> void:
	for x in [-2.5,0.0,2.5,5.0]:
		_piece("box",WHITE,Vector3(x,0.13,0),Vector3(0.035,0.03,50))
		for j in 50:
			var col: int = 0xff5442 if j<5 or j>=45 else (TEAL if j%2 else WHITE)
			_piece("ball",col,Vector3(x,0.13,j-24.5),Vector3(0.072,0.063,0.38))
	Parts.merge_under(scene,[],true)

func _swim(dt: float) -> void:
	flash = maxf(0,flash-dt)
	boost = maxf(0,boost-dt)
	var speeds := [2.28+2.25*boost,2.89+0.12*sin(elapsed*1.6),2.72+0.23*cos(elapsed*1.3)]
	for i in 3:
		var old: float = meters[i]
		meters[i] = minf(distance(),old+speeds[i]*dt)
		var turn: bool = meters[i]>=50 and distance()>50
		var z: float = 24.34-0.9736*(100-meters[i] if turn else meters[i])
		var q := Vector2(LANES[i],z)
		var heading: float = pool.rotation.y+(0.0 if turn else PI)
		if i==0:
			b._place(q)
			G.player.h = heading
			b._pace = 0.9 if ready<=0 else 0
			b._stroke += dt*speeds[0]*2.33
			if turn and old<50:
				b._splash_at(q)
		else:
			var n = team[i-1]
			n.p = pool.spot(q.x,q.y)
			n.h = heading
			n.anim(false,dt,0)
			var stroke: float = elapsed*(6.8+i*0.25)+i
			b.swimmer_pose(n,1.0,0.0,0.92 if ready<=0 and meters[i]<distance() else 0.0,stroke,0)
			n.sync()
	if meters[0]>=distance():
		_result(true)

func _scatter() -> void:
	awards = 0
	for i in 5:
		var q := Vector2((1 if i%2 else -1)*randf_range(1.7,4.7),7.0-i*4.85+randf_range(-0.95,0.95))
		marks.append(q)
		# The rings themselves are drawn on the bottom by the water shader.
		b.water[0].set_shader_parameter("hoop"+str(i),q-pool.basins[0].position)
	b.water[0].set_shader_parameter("hunt",true)
	cue = Node3D.new()
	scene.add_child(cue)
	for s in [-1,1]:
		var bar := Parts.part("box",GOLD,Vector3(0.2*s,0,0),Vector3(0.12,0.075,0.7))
		bar.rotation.y = -0.65*s
		cue.add_child(bar)

func _track() -> float:
	var here: Vector2 = b._at()
	var closest := 100.0
	for q: Vector2 in marks:
		var dif := q-here
		if dif.length()>=closest:
			continue
		closest = dif.length()
		var pt := here+dif.normalized()*1.45
		cue.position = Vector3(pt.x,0.24+0.05*sin(elapsed*5),pt.y)
		cue.rotation.y = atan2(dif.x,dif.y)
	cue.visible = closest>1.45
	return closest

func _dive(mv: Vector2,dt: float) -> void:
	b.swim_move(mv,3.8,dt)
	var q: Vector2 = b._at().clamp(Vector2(-8,-17),Vector2(8,13))
	b._place(q)
	if b._depth>0.85 and b._under>0:
		for i in marks.size():
			if q.distance_to(marks[i])>1.12:
				continue
			marks[i] = Vector2(-90,-90)
			b.water[0].set_shader_parameter("hoop"+str(i),marks[i])
			awards += 1
			b._splash_at(q)
			break
	if awards==5 or elapsed>=LIMIT:
		_result(awards==5)
	else:
		_track()

func _court() -> void:
	ball = Node3D.new()
	scene.add_child(ball)
	ball.add_child(Parts.part("ball",WHITE,Vector3.ZERO,Vector3.ONE*0.265))
	for i in 3:
		var band := Parts.part("ball",[GOLD,0x126fac,0xff6a43][i],Vector3.ZERO,Vector3(0.273,0.279,0.17))
		band.rotation.y = i*PI/3
		ball.add_child(band)
	shadow = _piece("cyl",0x986a40,Vector3.ZERO,Vector3(0.31,0.02,0.31))
	cue = _piece("ring",GOLD,Vector3.ZERO,Vector3(1.1,0.16,1.1))

func _play_ball(dt: float,move: Vector2) -> void:
	var v = volley
	var old: int = v.rally
	var was: float = v.pause
	v.step(dt,move)
	if v.rally>old or (was==0 and v.pause>0):
		Sfx.noise(0.1,-16.0)
	if v.won() and v.pause<=0:
		_result(v.score[0]>v.score[1])
		return
	var base := Vector3(Volley.CENTER.x,0.08,Volley.CENTER.y)
	ball.position = base+Vector3(-v.ball.x,v.ball.y,-v.ball.z)
	ball.rotate_x(dt*4 if v.receiver>=0 else 0)
	shadow.position = base+Vector3(-v.ball.x,0,-v.ball.z)
	cue.visible = v.receiver==0 and v.pause<=0
	cue.position = base+Vector3(-v.landing.x,0.035,-v.landing.y)
	cue.scale.x = 1.18+0.15*sin(elapsed*10)
	cue.scale.z = cue.scale.x
	for i in 4:
		var n = G.player if i==0 else team[i-1]
		var pt: Vector2 = Volley.CENTER-v.pos[i]
		n.p = pool.spot(pt.x,pt.y)
		n.h = pool.rotation.y+(0.0 if i<2 else PI)
		if i>0:
			n.anim(v.speed[i]>0,dt,v.speed[i])
		_volley_pose(n,i)
		n.sync()

func _volley_pose(n,i: int) -> void:
	var jump := sin(PI*float(volley.swing[i])/0.36)
	n.y = 0.075+0.51*jump
	var y := 0.82+jump*0.76
	n.box_hands(Vector3(-0.22,y,0.52),Vector3(0.22,y,0.52))

func pose(dt: float) -> void:
	if mode=="volley":
		G.player.anim(volley.speed[0]>0,dt,volley.speed[0])
		_volley_pose(G.player,0)
		G.player.sync()
	for n in team:
		if n.is_barking():
			n.tick_bark(30)

func score_line() -> String:
	if ready>0:
		return Loc.t("vg_"+mode)+"   ·   "+Loc.t("vg_ready")%ceili(ready)
	if race():
		return "%d / %d m    ·    %.1f s" % [floori(meters[0]),int(distance()),elapsed]
	if mode=="rings":
		if b._under<=0:
			return Loc.t("vg_full")%[awards,ceili(LIMIT-elapsed)]
		return Loc.t("vg_count")%[awards,ceili(LIMIT-elapsed),ceili(b._under)]
	return Loc.t("vg_score")%volley.score

func gauge() -> float:
	if mode=="rings":
		return b._under/b.BREATH if b._under>0 else 1.0
	return 1.0 if volley.flight==0 else 1.0-volley.remaining/volley.flight

func hint() -> String:
	var key: String
	if race():
		key = "fast" if flash>0 else "beat"
	elif mode=="rings":
		key = "find" if b._under>0 else ("arrow" if cue.visible else "below")
	elif volley.pause>0:
		key = "ours" if volley.last_point==0 else "theirs"
	elif volley.receiver==-1:
		key = "send"
	elif volley.receiver==0:
		key = "now" if volley.can_hit() else "circle"
	else:
		key = "mate" if volley.receiver==1 else "defend"
	var button: String = Loc.t("tch_jump") if Touch.on else Controls.glyph("handbrake")
	if button=="Space":
		button = Loc.t("vg_space")
	return Loc.t("vg_"+key)+"    ·    "+Loc.t("vg_out")%button
