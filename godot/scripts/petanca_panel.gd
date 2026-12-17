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
var hold := ""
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

func tr2(es: String,en: String) -> String:
	return es if Loc.lang=="es" else en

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
	hold = ""
	hits.clear()
	queue_redraw()

func _clear_players() -> void:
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
		return tr2("Tú","You")
	return "Facundo" if mode=="semi" or i==3 else ("Arturito" if i==1 else "Asunción")

func _team(i: int) -> String:
	if mode=="pairs":
		return tr2("Tú y Asunción","You & Asunción") if i==0 else "Arturito y Facundo"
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
	var waiting := 0
	for person in [G.player,q.n]+visitors:
		if person==shooter:
			_stand(person,0,0,0)
		else:
			_stand(person,2.53 if waiting%2==0 else -2.57,0.42+waiting*0.68,(-1 if waiting%2==0 else 1)*0.49)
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
	else:
		var plan := game.bot(0.78 if mode=="final" else (0.32 if mode=="semi" else 0.49))
		style = plan[0]
		angle = plan[1]
		power = plan[2]
		_show("cpu")
	_camera(Vector3(1.34,3.15,-3.25),Vector3(0,0.15,4.6),42)

func _camera(eye: Vector3,target: Vector3,fov: float) -> void:
	G.cam.fov = fov
	G.cam.global_position = Lane.at(eye.x,eye.y,eye.z)
	G.cam.look_at(Lane.at(target.x,target.y,target.z))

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
		line = tr2("Boliche fuera","Dead jack")
	elif game.car:
		line = "¡Carreau!"
	elif not game.balls.back().live:
		line = tr2("Fuera de pista","Out of bounds")
	elif game.strike:
		line = tr2("¡Bola desplazada!","Knocked it away!")
	elif game.hit:
		line = tr2("¡Toque!","Contact!")
	if mode!="practice" and shooter==G.player and (game.hit or randf()<0.22):
		if line=="":
			line = "Arturito  ·  "+Loc.t("arturito_tiros").pick_random()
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
	clock += dt
	match state:
		"aim":
			var axis := Input.get_axis("m_left","m_right")
			if is_zero_approx(axis):
				axis = Input.get_axis("left","right")
			if hold in ["left","right"]:
				axis = -1 if hold=="left" else 1
			angle = clampf(angle+axis*dt*0.19,-0.6,0.6)
		"power":
			power = 0.6+pingpong(clock*6.8,13.4)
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
	if cmd=="back":
		if state=="menu" or (state=="review" and game.complete):
			close()
		elif state in ["rules","quit"]:
			_show(resume)
		elif state in ["power","precision"]:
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
				power = 0.6
				_show("power")
			elif cmd in ["left","right"]:
				angle = clampf(angle+(0.005 if cmd=="right" else -0.005),-0.6,0.6)
				hold = cmd
		"power":
			if cmd=="release":
				_show("precision")
				precision = -1
		"precision":
			if cmd=="fire":
				angle += precision*[0.033,0.042,0.055,0.064][style]
				_launch()
		"review":
			if cmd=="next":
				_next()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION:
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
				action("back")
			return
		if e is InputEventScreenTouch and e.canceled:
			hold = ""
			if state=="power":
				_show("aim")
			return
		if not e.pressed:
			hold = ""
			if state=="power":
				action("release")
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				action(cmd)
				return
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		action("back")
	elif e.is_action_released("m_accept") or e.is_action_released("interact"):
		if state=="power":
			action("release")
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		match state:
			"aim","precision": action("fire")
			"review": action("next")
			"menu": action(MODES[cursor])
			"quit": action("back" if cursor==0 else "leave")
			"rules": action("back")
	elif state=="aim":
		if e.is_action_pressed("m_up"):
			action("style")
		elif e.is_action_pressed("m_down"):
			action("help")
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
			_label(tr2("CENTRO DE DÍA   /   MADRIDEJOS","DAY CENTRE   /   MADRIDEJOS"),Rect2(93,68,389,34),18,RED,true)
			_pen(tr2("Petanca","Pétanque"),Rect2(90,99,406,70),57,BLUE,false,true)
			_rule(92,181,430)
			var labels := [tr2("Rápida  ·  5 puntos","Quick  ·  5 points"),tr2("Completa  ·  13 puntos","Full  ·  13 points"),tr2("Por parejas  ·  5 puntos","Doubles  ·  5 points"),tr2("Entrenamiento libre","Practice"),tr2("Campeonato municipal","Town cup"),tr2("Cómo jugar","How to play"),tr2("Volver","Back")]
			for i in MODES.size():
				_button(MODES[i],labels[i],Rect2(90,200+i*65,438,53),cursor==i)
		"rules":
			draw_rect(wall,Color("08272175"))
			_sheet(Rect2(152,55,976,592))
			_pen(tr2("Arrimar o tirar","Point or shoot"),Rect2(210,81,860,67),48,BLUE)
			_rule(200,158,880)
			var es := ["Tres bolas por persona. Tira el equipo que va perdiendo el punto. Cuando se acaban las bolas, cada una más cerca del boliche que la mejor del rival suma un punto.","Elige rodada para que ruede mucho, media altura para arrimar o plomada para dejarla casi clavada. Con el tiro puedes sacar una bola contraria. Si ocupas su sitio, ¡carreau!","Apunta con las flechas. Mantén pulsado para cargar, suelta a la distancia deseada y pulsa otra vez en el centro para afinar. La línea indica el vuelo hasta el primer contacto.","Si sale el boliche se anula la mano, salvo que solo un equipo conserve bolas. Entonces suma las que le queden."]
			var en := ["Three boules each. The side not holding the point plays. Each boule closer to the jack than the best opposing one scores one point.","Roll for distance, lob to get close, or throw high to land softly. Shoot to knock an opponent away. If you take their spot, that’s a carreau!","Aim with arrows. Hold to charge, release for distance, press again in the middle for accuracy. The line shows flight to the first bounce.","A dead jack voids the end unless only one team has boules left. That team scores one point for each remaining boule."]
			for i in 4:
				var p := Vector2(247,195+i*96)
				draw_circle(p+Vector2(-28,0),17,GREEN)
				_label(str(i+1),Rect2(p+Vector2(-46,-17),Vector2(36,34)),18,PAPER)
				draw_multiline_string(ThemeDB.fallback_font,p,tr2(es[i],en[i]),HORIZONTAL_ALIGNMENT_LEFT,822,19,3,INK)
			_button("back",tr2("Volver","Back"),Rect2(480,557,320,58),true)
		"quit":
			draw_rect(wall,Color("10292785"))
			_sheet(Rect2(289,237,702,238))
			_pen(tr2("¿Dejamos la partida?","Leave this game?"),Rect2(320,262,640,74),44,BLUE)
			_button("back",tr2("Seguir","Stay"),Rect2(338,365,280,62),cursor==0)
			_button("leave",tr2("Salir","Leave"),Rect2(662,365,280,62),cursor==1)
		_:
			_play()

func _play() -> void:
	var round_name: String = {"case":Loc.t("petanca_titulo"),"practice":tr2("Entrenamiento","Practice"),"semi":tr2("Semifinal","Semi-final"),"final":"Final","pairs":tr2("Parejas","Doubles")}.get(mode,tr2("Petanca","Pétanque"))
	_box(Rect2(32,23,1216,79),DEEP,21,Color("d9b677"),2)
	_pen(round_name,Rect2(60,31,264,61),34,PAPER,false,true)
	if mode!="practice":
		_label(_team(0),Rect2(314,32,220,36),21,PAPER)
		_label(_team(1),Rect2(745,32,220,36),21,CHALK)
		for side in 2:
			for i in game.left[side]:
				draw_circle(Vector2(424+side*431+(i-(game.left[side]-1)*0.5)*20,79),7,GOLD if side==0 and q.done() else (PAPER if side==0 else Color("92b3dc")))
		_pen("%d    /    %d"%game.score,Rect2(537,26,206,49),33,GOLD)
		_label(tr2("A %d  ·  Mano %d","To %d  ·  End %d")%[game.target,game.number],Rect2(520,67,240,27),16,CHALK)
	else:
		_label(tr2("Tres bolas por tanda   ·   Sin rival","Three boules per end   ·   Solo"),Rect2(335,31,604,60),22,PAPER)
	_button("back",tr2("Salir","Exit"),Rect2(1082,35,142,52))
	if state=="review":
		_review()
		return
	if state in ["flight","swing","cpu"]:
		var title := tr2("Tiras tú","Your throw") if shooter==G.player else tr2("Tira ","Throw · ")+_name(game.actor())
		_box(Rect2(456,598,368,66),GREEN,18)
		_pen(title,Rect2(467,601,346,56),31,PAPER)
		return
	_path()
	var p: Vector3 = game.balls[0].p
	var jack := Vector2(p.x,p.z).length()
	_box(Rect2(42,126,259,92),DEEP,15)
	_label(tr2("BOLICHE   %.2f m","JACK   %.2f m")%jack,Rect2(52,134,239,35),19,GOLD)
	var side := game.holds()
	var label := tr2("Abres la mano","You open") if side<0 else tr2("Punto tuyo","Your point") if side==0 else tr2("Punto rival","Rival’s point")
	_label(label,Rect2(52,168,239,36),20,PAPER)
	var styles := [tr2("Rodada","Roll"),tr2("Media altura","Lob"),tr2("Plomada","High lob"),tr2("Tiro","Shoot")]
	_box(Rect2(33,534,1214,155),DEEP,22)
	if state=="aim":
		_button("left","◀",Rect2(56,558,92,76))
		_button("right","▶",Rect2(163,558,92,76))
		_button("style",styles[style],Rect2(283,558,265,76))
		_button("help",tr2("Reglas","Rules"),Rect2(573,558,162,76))
		_label(tr2("Apuntar             ↑ Técnica             ↓ Reglas","Aim                  ↑ Style              ↓ Rules") if not Touch.on else tr2("Dirección                 Técnica","Direction                 Style"),Rect2(56,640,678,40),17,CHALK)
	else:
		var steady := state=="precision"
		_label(tr2("Clava el centro","Hit the centre") if steady else tr2("Fuerza    %.2f m","Power    %.2f m")%power,Rect2(64,551,632,34),21,PAPER)
		_box(Rect2(77,599,638,24),GREEN,10)
		var x := 396.0 if steady else 77+638*jack/14
		_box(Rect2(x-18,599,36,24),OLIVE if not steady else Color("6dc780"),5)
		draw_line(Vector2(x,592),Vector2(x,629),GOLD,3)
		var now := 396+precision*319 if steady else 77+638*power/14
		draw_circle(Vector2(now,611),13,PAPER)
		_label(styles[style],Rect2(98,636,585,37),18,CHALK)
	var fire := tr2("Mantén para cargar","Hold to charge") if state=="aim" else (tr2("Suelta","Release") if state=="power" else tr2("¡Lanza!","Throw!"))
	_button("fire",fire,Rect2(778,559,431,75),true)
	_label(Loc.t("key_hold_touch") if Touch.on else (Controls.pad_label("a") if Controls.pad else Controls.glyph("interact")+"  /  "+Controls.glyph("ok")),Rect2(780,637,429,41),18,PAPER)

func _screen(p: Vector3) -> Vector2:
	return board().affine_inverse()*get_global_transform().affine_inverse()*G.cam.unproject_position(Lane.at(p.x,p.y,p.z))

func _path() -> void:
	var jack: Vector3 = game.balls[0].p
	var centre := _screen(jack)
	draw_arc(centre,15,0,TAU,32,PAPER,2,true)
	draw_line(centre-Vector2(0,21),centre-Vector2(0,38),GOLD,3,true)
	var dist := power if state!="aim" else Vector2(jack.x,jack.z).length()
	var v := Match.velocity(style,angle,dist)
	for i in range(1,26):
		var t: float = Match.TIMES[style]*i/25
		var point := Match.START+v*t-Vector3.UP*4.905*t*t
		var pixel := _screen(point)
		draw_circle(pixel,3.6 if i<25 else 8.5,DEEP)
		draw_circle(pixel,2.4 if i<25 else 6.5,GOLD if i==25 else PAPER)
	var guide := _screen(Vector3(sin(angle)*dist,0.06,cos(angle)*dist))
	draw_line(guide-Vector2(0,9),guide+Vector2(0,9),DEEP,4)
	draw_line(guide-Vector2(9,0),guide+Vector2(9,0),DEEP,4)

func _review() -> void:
	var winner := game.first if game.ended else game.holds()
	var title := tr2("Sin punto","No point")
	if winner>=0:
		title = _team(winner)+("   +%d"%game.points if game.ended else tr2("   ·   Punto","   ·   Point"))
	if game.complete:
		title = tr2("¡Victoria!","Victory!") if stage_won else tr2("Gana el rival","Defeat")
		if mode=="semi" and stage_won:
			title = tr2("¡A la final!","To the final!")
		elif mode=="final" and stage_won:
			title = tr2("¡Campeón municipal!","Town champion!")
	if mode=="practice":
		title = tr2("Entrenamiento","Practice")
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
		text = tr2("Puedes volver a intentarlo con Arturito.","Try again with Arturito.")
	elif game.complete and stage_won and mode=="final" and not cup:
		text = tr2("Bolas de oro   ·   Copa municipal   ·   3 P.C.","Golden boules   ·   Town cup   ·   3 civic points")
	elif game.ended and text=="":
		text = tr2("Fin de la mano","End of the round")
	if text!="":
		_box(Rect2(37,577,833,85),PAPER,14)
		_pen(text,Rect2(58,584,791,69),28,INK)
	var action_name := tr2("Seguir","Next")
	if game.complete:
		action_name = tr2("A la final","To the final") if stage_won and mode=="semi" else tr2("Terminar","Finish")
	_button("next",action_name,Rect2(913,582,320,70),true)
