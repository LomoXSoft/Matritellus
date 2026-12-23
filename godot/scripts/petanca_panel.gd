extends "res://scripts/muebles_papel.gd"
const Match = preload("res://scripts/boliche.gd")
const Lane = preload("res://scripts/pista_petanca.gd")
const Chara = preload("res://scripts/chara.gd")
const GREEN := Color("12574e")
const DEEP := Color("112f30")
const CHALK := Color("d3f0e2")
const MODES := ["quick","full","pairs","practice","cup","rules","exit"]
var q
var G
var before := {}
var hits := {}
var mode := ""
var state := ""
var resume := ""
var cursor := 0
var game: Match
var style := 1
var angle := 0.0
var power := 0.0
var clock := 0.0
var precision := 0.0
var target := Vector2.ZERO
const NO_DRAG := -2
const MOUSE_DRAG := -1
var drag := NO_DRAG
var motion := 0.0
var focus := Vector2.ZERO
const PERFECT := 0.15
const WATCH_LIMIT := PI * 0.22
const WATCH_SPEED := 1.65
var elapsed := 0.0
var shooter
var visitors := []
var chosen_style := 1
var stage_won := false
var line := ""
var held_ball: MeshInstance3D
var cup := false

func setup(service) -> void:
	q = service
	G = q.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)
	hide()

func tl(key: String) -> String:
	return Loc.t(key)

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func open(which: String) -> void:
	if visible:
		return
	before = {"phase":G.phase,"mouse":Input.mouse_mode,"hud":G.hud.play_ui.visible,"player":G.player.visible,
		"p":G.player.p,"h":G.player.h,"view":G.cam.global_transform,"fov":G.cam.fov}
	G.phase = "petanca"
	G.talk_npc = null
	G.dragging = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	G.hud.set_prompt("")
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	q.clear()
	G.player.hide()
	move_to_front()
	show()
	cup = false
	if which=="menu":
		mode = which
		_show("menu")
		_camera(Vector3(4,3.8,-5.7),Vector3(-3.2,0.65,2.1),42)
	else:
		start(which)

func _show(next: String) -> void:
	state = next
	clock = 0.0
	cursor = 0
	drag = NO_DRAG
	hits.clear()
	queue_redraw()

func _clear_players() -> void:
	for person in [G.player,q.n]:
		person.neck.rotation.y = 0.0
	if is_instance_valid(shooter):
		shooter.hand_at = null
	if is_instance_valid(held_ball):
		held_ball.queue_free()
	for v in visitors:
		v.queue_free()
	visitors.clear()
	q.clear()
	shooter = null

func close() -> void:
	if not visible:
		return
	_clear_players()
	hide()
	G.phase = before.phase
	G.player.visible = before.player
	G.player.p = before.p
	G.player.h = before.h
	G.player.sync()
	G.cam.global_transform = before.view
	G.cam.fov = before.fov
	G.hud.play_ui.visible = before.hud
	G._input_lock = 0.16
	Input.mouse_mode = before.mouse
	Touch.refresh_activity()
	q.n.show()
	q.home()
	game = null
	if mode=="case" and q.stage()==2:
		q._say("mechero")
	elif mode=="final" and stage_won and not cup:
		q._say("resuelve")

func _extra(look: Dictionary):
	var body := Chara.new()
	G.add_child(body)
	body.setup(look)
	body.collision_layer = 0
	body.collision_mask = 0
	visitors.append(body)
	return body

func start(which: String) -> void:
	_clear_players()
	stage_won = false
	mode = which
	focus = Vector2.ZERO
	motion = 0.0
	game = Match.new(13 if mode=="full" else 5,mode=="pairs")
	if mode in ["pairs","semi"]:
		_extra({"shirt":0x394780,"hair":0xccccbd,"skin":0xe9b58c,"hat":"beret","glasses":2,"face":1,"top":6,"scale":0.94})
	if mode=="pairs":
		_extra({"shirt":0x783c64,"hair":0x807778,"hair_style":1,"skin":0xf0b584,"glasses":1,"brows":6,"top":7,"lashes":1,"earrings":5,"scale":0.95})
	G.player.show()
	q.n.visible = mode!="practice"
	chosen_style = 1
	_turn()

func _seat(i: int):
	if i==0:
		return G.player
	if mode=="semi":
		return visitors[0]
	if i==1:
		return q.n
	return visitors[0] if i==3 else visitors[1]

func _name(i: int) -> String:
	if i==0:
		return tl("jg_tu")
	return tl("jg_facundo") if mode=="semi" or i==3 else (tl("jg_arturito") if i==1 else tl("jg_asuncion"))

func _team(i: int) -> String:
	if mode=="pairs":
		return tl("jg_tu_y_asuncion") if i==0 else tl("jg_arturito_y_facundo")
	return _name(i)

func _stand(actor,x: float,z: float,yaw: float) -> void:
	actor.p = Lane.spot(x,z)
	actor.h = atan2(Lane.AXIS.x,Lane.AXIS.y)-yaw
	actor.hand_at = null
	actor.sync()
	actor.anim(false,0.016,0.0)

func _turn() -> void:
	if mode=="practice":
		game.team = 0
		if game.ended or game.left[0]==0:
			game.deal()
			game.team = 0
	shooter = _seat(game.actor())
	_stand(shooter,0,0,0)
	var waiting := 0
	for person in [G.player,q.n]+visitors:
		person.neck.rotation.y = 0.0
		if person==shooter: continue
		var place: Vector2 = [Vector2(3.75,0.6),Vector2(-2.61,3.75),Vector2(2.62,3.85)][waiting]
		# The sides face inwards, slightly towards the throwing circle.
		_stand(person,place.x,place.y,-signf(place.x)*1.96)
		waiting += 1
	angle = 0
	power = 0
	precision = 0
	elapsed = 0
	line = ""
	q.markers(game.score)
	q.draw_balls(game)
	held_ball = Lane.ball(game.team,q.done())
	G.add_child(held_ball)
	_wind(0)
	if game.actor()==0:
		style = chosen_style
		_show("aim")
		_aim(Vector2(0.82,6.6))
		_view(0.0)
	else:
		var plan := game.bot(0.78 if mode=="final" else (0.32 if mode=="semi" else 0.49))
		style = plan[0]
		angle = plan[1]
		power = plan[2]
		_show("cpu")
		_camera(Vector3(2.95,5.8,-6.65),Vector3(0,0.37,2.7),43)

func _aim(p: Vector2) -> void:
	target = p.clamp(Vector2(-1.88,0.65),Vector2(1.88,13.35))
	power = target.length()
	angle = atan2(target.x,target.y)

func _place(pos: Vector2) -> void:
	var ray: Vector3 = G.cam.project_ray_normal(pos)
	var origin: Vector3 = G.cam.project_ray_origin(pos)
	if ray.y>=-0.01: return
	var at := Lane.at(0,0,0)
	var hit := origin + ray*((at.y-origin.y)/ray.y)
	# The lane follows the terrain, so intersect the actual surface.
	for i in 4:
		var ground := MapData.height(Vector2(hit.x,hit.z))+0.091
		hit = origin + ray*((ground-origin.y)/ray.y)
	var d := Vector2(hit.x-at.x,hit.z-at.z)
	_aim(Vector2(d.dot(Lane.RIGHT),d.dot(Lane.AXIS)))

func _view(dt: float) -> void:
	var bearing := atan2(Lane.AXIS.x,Lane.AXIS.y)
	shooter.h = lerp_angle(shooter.h,bearing-angle,1.0-exp(-8*dt))
	shooter.sync()
	shooter.look_at_spot(Lane.spot(target.x,target.y),dt)
	_wind(0.24+0.19*sin(motion*3.1))
	if drag!=NO_DRAG: return
	focus = focus.lerp(target,1-exp(-2.2*dt))
	var swing := sin(motion*0.85)*0.46
	_camera(Vector3(2.95+swing-focus.x*0.4,5.48+focus.y*0.05,-6.65),Vector3(focus.x*0.26,0.37,2.1+focus.y*0.09),43)

func _watch_throw(dt: float) -> void:
	# Leave the stance fixed. Only the thrown boule can draw a glance,
	# never the reticle, the wind-up or a different boule after a hit.
	var tracking: bool = state=="flight" and game.balls.back().live
	var ball: Vector3 = game.balls.back().p
	for person in [G.player,q.n]+visitors:
		if person==shooter: continue
		var yaw := 0.0
		if tracking:
			var to_ball: Vector2 = Lane.spot(ball.x,ball.z)-person.p
			yaw = clampf(angle_difference(person.h,atan2(to_ball.x,to_ball.y)),-WATCH_LIMIT,WATCH_LIMIT)
		var neck: Node3D = person.neck
		neck.rotation.y = move_toward(neck.rotation.y,yaw,WATCH_SPEED*dt)
		person.anim(false,dt,0)

func _camera(eye: Vector3,look: Vector3,fov: float) -> void:
	G.cam.fov = fov
	G.cam.global_position = Lane.at(eye.x,eye.y,eye.z)
	G.cam.look_at(Lane.at(look.x,look.y,look.z))

func _wind(progress: float) -> void:
	var hand := Vector3(0.39,0.65,-0.36).lerp(Vector3(0.39,0.84,0.54),progress)
	shooter.hand_at = hand
	shooter.anim(false,0.016,0.0)
	held_ball.position = shooter.to_global(hand+Vector3(0,0.064,0.08))

func _launch() -> void:
	_show("swing")

func _throw() -> void:
	held_ball.queue_free()
	shooter.hand_at = null
	shooter.anim(false,0.016,0.0)
	game.launch(style,angle,power)
	q.draw_balls(game)
	_show("flight")

func _measure() -> void:
	q.markers(game.score)
	line = ""
	if not game.balls[0].live:
		line = tl("jg_boliche_fuera")
	elif game.car:
		line = tl("jg_carreau")
	elif not game.balls.back().live:
		line = tl("jg_fuera_de_pista")
	elif game.strike:
		line = tl("jg_bola_desplazada")
	elif game.hit:
		line = tl("jg_toque")
	if mode!="practice" and shooter==G.player and (game.hit or randf()<0.22):
		if line=="":
			line = tl("jg_arturito")+"  ·  "+Loc.t("arturito_tiros").pick_random()
	var p: Vector3 = game.balls[0].p
	p.x = clampf(p.x,-1.7,1.7)
	p.z = clampf(p.z,0,12.7)
	_camera(p+Vector3(0,3.6,-0.94),p,46)
	_show("review")
	if game.complete and mode!="practice":
		stage_won = game.first==0
		q.finish(mode if not cup else "cup_"+mode,stage_won)

func _next() -> void:
	if game.complete and mode!="practice":
		if mode=="semi" and stage_won:
			start("final")
		else:
			close()
		return
	if game.ended:
		game.deal()
	_turn()

func tick(dt: float) -> void:
	if state in ["aim","precision","cpu","swing","flight"]:
		motion += dt
		_watch_throw(dt)
	if state in ["aim","precision"]:
		if state=="aim" and drag==NO_DRAG:
			var move := Input.get_vector("left","right","back","forward")
			if is_zero_approx(move.x): move.x = Input.get_axis("m_left","m_right")
			if is_zero_approx(move.y) and Controls.pad: move.y = Input.get_axis("m_down","m_up")
			move = move.limit_length()
			_aim(target+move*Vector2(1.8,3.8)*dt)
		_view(dt)
		queue_redraw()
		if state=="aim": return
	clock += dt
	match state:
		"precision":
			precision = sin(clock*4.3-PI/2)
		"cpu":
			if clock>1.0:
				_launch()
		"swing":
			_wind(minf(1,clock/0.32))
			if clock>=0.32:
				_throw()
		"flight":
			elapsed += dt*1.35
			while elapsed>=Match.STEP:
				elapsed -= Match.STEP
				if game.step(Match.STEP):
					_measure()
					break
			q.draw_balls(game)
			if state=="flight":
				var p: Vector3 = game.balls.back().p
				_camera(p+Vector3(0.57,1.23,-2.18),p+Vector3(0,0,0.74),40)
		"review":
			if clock>2.1 and not game.ended and mode!="practice":
				_next()
		_: return
	queue_redraw()

func action(cmd: String) -> void:
	if cmd in ["back","reaim"]:
		if state=="menu" or (state=="review" and game.complete):
			close()
		elif state in ["rules","quit"]:
			_show(resume)
		elif state=="precision":
			_show("aim")
		else:
			resume = state
			_show("quit")
		return
	match state:
		"menu":
			if cmd=="rules":
				resume = "menu"
				_show("rules")
			elif cmd=="exit":
				close()
			elif cmd=="cup":
				cup = true
				start("semi")
			elif cmd in MODES:
				start(cmd)
		"quit":
			if cmd=="leave":
				close()
			else:
				_show(resume)
		"aim":
			if cmd=="style":
				style = (style+1)%4
				chosen_style = style
			elif cmd=="help":
				resume = "aim"
				_show("rules")
			elif cmd=="fire":
				precision = -1
				_show("precision")
		"precision":
			if cmd=="fire":
				if absf(precision)<=PERFECT:
					precision = 0
				angle += precision*[0.033,0.042,0.055,0.064][style]
				_launch()
		"review":
			if cmd=="next":
				_next()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
				action("back")
			return
		var finger: int = e.index if e is InputEventScreenTouch else MOUSE_DRAG
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			if drag==finger: drag = NO_DRAG
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				action(cmd)
				return
		if state=="aim" and drag==NO_DRAG:
			drag = finger
			_place(e.position)
		return
	if state=="aim" and drag!=NO_DRAG and ((e is InputEventScreenDrag and e.index==drag) or (e is InputEventMouseMotion and drag==MOUSE_DRAG)):
		_place(e.position)
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		action("back")
	elif state=="aim" and e.is_action_pressed("inventory"):
		action("style")
	elif state=="aim" and e.is_action_pressed("map"):
		action("help")
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		match state:
			"aim","precision": action("fire")
			"review": action("next")
			"menu": action(MODES[cursor])
			"quit": action("back" if cursor==0 else "leave")
			"rules": action("back")
	elif state in ["menu","quit"]:
		var change := int(e.is_action_pressed("m_down") or e.is_action_pressed("m_right"))-int(e.is_action_pressed("m_up") or e.is_action_pressed("m_left"))
		cursor = posmod(cursor+change,MODES.size() if state=="menu" else 2)
		queue_redraw()

func _button(cmd: String,words: String,r: Rect2,on := false) -> void:
	hits[cmd] = r
	_box(Rect2(r.position+Vector2(0,4),r.size),Color("10272488"),13)
	_box(r,GOLD if on else GREEN,13,PAPER if on else CHALK,2 if on else 1)
	_pen(words,r.grow(-8),25,DEEP if on else PAPER)

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	hits.clear()
	draw_set_transform_matrix(board())
	var wall := board().affine_inverse()*Rect2(Vector2.ZERO,size)
	match state:
		"menu":
			draw_rect(wall,Color("08272145"))
			_sheet(Rect2(54,39,513,640))
			_ribbon(Vector2(496,39))
			_label(tl("jg_centro_de_dia_madridejos"),Rect2(93,68,389,34),18,RED,true)
			_pen(tl("jg_petanca"),Rect2(90,99,406,70),57,BLUE,false,true)
			_rule(92,181,430)
			var labels := [tl("jg_rapida_5_puntos"),tl("jg_completa_13_puntos"),tl("jg_por_parejas_5_puntos"),tl("jg_entrenamiento_libre"),tl("jg_campeonato_municipal"),tl("jg_como_jugar"),tl("jg_volver")]
			for i in MODES.size():
				_button(MODES[i],labels[i],Rect2(90,200+i*65,438,53),cursor==i)
		"rules": _rules()
		"quit":
			draw_rect(wall,Color("10292785"))
			_sheet(Rect2(289,237,702,238))
			_pen(tl("jg_dejamos_la_partida"),Rect2(320,262,640,74),44,BLUE)
			_button("back",tl("jg_seguir_stay"),Rect2(338,365,280,62),cursor==0)
			_button("leave",tl("jg_salir"),Rect2(662,365,280,62),cursor==1)
		_:
			_play()

func _rules() -> void:
	draw_rect(board().affine_inverse()*Rect2(Vector2.ZERO,size),Color("09282599"))
	_sheet(Rect2(164,90,952,540))
	_pen(tl("jg_como_jugar"),Rect2(190,112,900,60),46,BLUE)
	var hints := [
		tl("jg_arrima_tu_bola_al_boliche"),
		tl("jg_mueve_la_mira_con_el"),
		tl("jg_cambia_la_tecnica_para_rodar"),
		tl("jg_al_terminar_la_mano_suma")]
	for i in hints.size():
		draw_circle(Vector2(221,215+i*86),19,GREEN)
		_label(str(i+1),Rect2(201,195+i*86,40,40),20,PAPER)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(258,213+i*86),hints[i],HORIZONTAL_ALIGNMENT_LEFT,810,21,3,INK)
	_button("back",tl("jg_volver"),Rect2(490,545,300,58),true)

func _play() -> void:
	if state in ["aim","precision"]:
		_aim_hud()
		return
	var round_name: String = {"case":Loc.t("petanca_titulo"),"practice":tl("jg_entrenamiento"),"semi":tl("jg_semifinal"),"final":tl("jg_final_final"),"pairs":tl("jg_parejas")}.get(mode,tl("jg_petanca"))
	_box(Rect2(32,23,1216,79),DEEP,21,Color("d9b677"),2)
	_pen(round_name,Rect2(60,31,264,61),34,PAPER,false,true)
	if mode!="practice":
		_label(_team(0),Rect2(314,32,220,36),21,PAPER)
		_label(_team(1),Rect2(745,32,220,36),21,CHALK)
		for side in 2:
			for i in game.left[side]:
				draw_circle(Vector2(424+side*431+(i-(game.left[side]-1)*0.5)*20,79),7,GOLD if side==0 and q.done() else (PAPER if side==0 else Color("92b3dc")))
		_pen("%d    /    %d"%game.score,Rect2(537,26,206,49),33,GOLD)
		_label(tl("jg_a_mano")%[game.target,game.number],Rect2(520,67,240,27),16,CHALK)
	else:
		_label(tl("jg_tres_bolas_por_tanda_sin"),Rect2(335,31,604,60),22,PAPER)
	_button("back",tl("jg_salir_exit"),Rect2(1082,35,142,52))
	if state=="review":
		_review()
		return
	if state in ["flight","swing","cpu"]:
		var title := tl("jg_tiras_tu") if shooter==G.player else tl("jg_tira")%_name(game.actor())
		_box(Rect2(456,598,368,66),GREEN,18)
		_pen(title,Rect2(467,601,346,56),31,PAPER)
		return

func _screen(p: Vector3) -> Vector2:
	return board().affine_inverse()*get_global_transform().affine_inverse()*G.cam.unproject_position(Lane.at(p.x,p.y,p.z))

func _guide() -> void:
	var p: Vector3 = game.balls[0].p
	var jack := _screen(p)
	var v := Match.velocity(style,angle,power)
	var duration: float = Match.TIMES[style]
	var bounce := Match.START+v*duration-Vector3.UP*4.905*duration*duration
	var end := Vector3(target.x,Match.R,target.y)
	var ring := _screen(end)
	var head := _screen(Vector3(0,1.42,0))
	for i in range(1,21):
		var t := duration*i/20.0
		var dot := _screen(Match.START+v*t-Vector3.UP*4.905*t*t)
		if dot.distance_to(head)<68: continue
		draw_circle(dot,3.8,DEEP)
		draw_circle(dot,2.7,PAPER)
	var steps := 0 if style==3 else ceili(ring.distance_to(_screen(bounce))/13)
	for i in steps:
		var dot := _screen(bounce.lerp(end,float(i)/steps))
		draw_circle(dot,4.6,DEEP)
		draw_circle(dot,3.1,GOLD)
	for i in 2:
		var colour := DEEP if i==0 else GOLD
		var width := 6.0 if i==0 else 3.0
		draw_arc(ring,15,0,TAU,48,colour,width,true)
		for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			draw_line(ring+dir*9,ring+dir*21,colour,width,true)
	var tag := Rect2(jack+Vector2(74,-83),Vector2(112,32))
	draw_line(jack+Vector2(13,-9),tag.position+Vector2(4,22),RED,2,true)
	_box(tag,RED,9)
	_label(tl("jg_boliche"),tag,18,PAPER)
	draw_arc(jack,9,0,TAU,32,PAPER,2,true)
	draw_circle(jack,5,RED)

func _aim_hud() -> void:
	_guide()
	_box(Rect2(26,26,282,93),DEEP,16,CHALK,1)
	if mode=="practice":
		_label(tl("jg_entrenamiento"),Rect2(43,74,241,34),20,CHALK,true)
	for side in (1 if mode=="practice" else 2):
		_label(_team(side),Rect2(43,34+side*39,193,26),18,PAPER,true)
		var count: int = game.left[side]
		for i in count:
			draw_circle(Vector2(50+i*15,64+side*39),4.6,GOLD if side==0 else CHALK)
		_label(str(game.score[side]),Rect2(240,36+side*39,50,32),24,GOLD)
	_button("back",tl("jg_salir_exit"),Rect2(1114,26,138,55))
	_box(Rect2(350,26,580,59),PAPER,14)
	var goal := tl("jg_deja_tu_bola_mas_cerca")
	if mode=="practice": goal = tl("jg_intenta_dejar_tu_bola_junto")
	_pen(goal,Rect2(362,27,556,54),27,BLUE)
	var jack: Vector3 = game.balls[0].p
	_box(Rect2(26,132,282,43),PAPER,10)
	_label(tl("jg_boliche_m_mira_m")%[Vector2(jack.x,jack.z).length(),power],Rect2(31,132,272,43),17,INK)
	var key := "" if Touch.on else Controls.glyph("interact")+"   "
	_box(Rect2(26,594,1228,101),DEEP,18,CHALK,1)
	if state=="aim":
		var names := [tl("jg_rodada"),tl("jg_media_altura"),tl("jg_plomada"),tl("jg_tiro")]
		var details := [tl("jg_rueda_mucho"),tl("jg_bota_y_rueda"),tl("jg_apenas_rueda"),tl("jg_golpea_otra_bola")]
		_button("style",("" if Touch.on else Controls.glyph("inventory")+"  ")+names[style],Rect2(46,605,259,52))
		_label(details[style],Rect2(47,659,259,29),17,CHALK)
		var instruction := tl("jg_arrastra_la_mira_o_usa")
		if Touch.on: instruction = tl("jg_arrastra_la_mira_para_elegir")
		elif Controls.pad: instruction = tl("jg_mueve_el_stick_para_elegir")
		if style==3: instruction = tl("jg_apunta_a_la_bola_que")
		_label(instruction,Rect2(324,607,481,40),21,PAPER)
		_label(tl("jg_blanco_vuelo"),Rect2(324,646,241,34),18,PAPER)
		_label(tl("jg_mira_impacto") if style==3 else tl("jg_amarillo_rodadura"),Rect2(565,646,240,34),18,GOLD)
		_button("help",("" if Touch.on else Controls.glyph("map")+"  ")+tl("jg_reglas"),Rect2(832,611,146,67))
		_button("fire",key+tl("jg_afinar"),Rect2(998,611,234,67),true)
	else:
		_button("reaim",tl("jg_recolocar"),Rect2(46,611,207,67))
		_label(tl("jg_lanza_cuando_la_bola_pase"),Rect2(280,602,682,42),22,PAPER)
		_box(Rect2(300,651,642,22),GREEN,10)
		_box(Rect2(621-321*PERFECT,651,642*PERFECT,22),Color("74d882"),6)
		draw_circle(Vector2(621+precision*321,662),14,PAPER)
		_button("fire",key+tl("jg_lanza"),Rect2(998,611,234,67),true)

func _review() -> void:
	var winner := game.first if game.ended else game.holds()
	var title := tl("jg_sin_punto")
	if winner>=0:
		title = _team(winner)+("   +%d"%game.points if game.ended else tl("jg_punto"))
	if game.complete:
		title = tl("jg_victoria") if stage_won else tl("jg_gana_el_rival")
		if mode=="semi" and stage_won:
			title = tl("jg_a_la_final")
		elif mode=="final" and stage_won:
			title = tl("jg_campeon_municipal")
	if mode=="practice":
		title = tl("jg_entrenamiento")
	_box(Rect2(36,130,302,210),DEEP,16)
	_pen(title,Rect2(53,141,268,60),32,GOLD)
	for i in 2:
		if i==1 and mode=="practice":
			break
		var b := game.closest(i)
		var dist := "—" if b.is_empty() or not game.balls[0].live else "%.1f cm"%(game.distance_to_jack(b)*100)
		_label(_team(i),Rect2(55,207+i*52,146,42),18,PAPER,true)
		_label(dist,Rect2(202,207+i*52,122,42),19,GOLD if i==winner else CHALK)
		if not b.is_empty() and game.balls[0].live and game.distance_to_jack(b)<1.17:
			var p := _screen(b.p)
			draw_dashed_line(p,_screen(game.balls[0].p),DEEP,2,6)
			draw_arc(p,21,0,TAU,40,DEEP,4,true)
			draw_arc(p,21,0,TAU,40,GOLD if i==winner else PAPER,2,true)
	var text := line
	if game.complete and not stage_won and mode in ["semi","final"]:
		text = tl("jg_puedes_volver_a_intentarlo_con")
	elif game.complete and stage_won and mode=="final" and not cup:
		text = tl("jg_bolas_de_oro_copa_municipal")
	elif game.ended and text=="":
		text = tl("jg_fin_de_la_mano")
	if text!="":
		_box(Rect2(37,577,833,85),PAPER,14)
		_pen(text,Rect2(58,584,791,69),28,INK)
	var action_name := tl("jg_seguir_next")
	if game.complete:
		action_name = tl("jg_a_la_final_to_the_final") if stage_won and mode=="semi" else tl("jg_terminar")
	_button("next",action_name,Rect2(913,582,320,70),true)
