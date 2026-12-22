extends RefCounted
const Lane = preload("res://scripts/pista_petanca.gd")
const Match = preload("res://scripts/boliche.gd")
const Press = preload("res://scripts/foto_prensa.gd")

func _shots(t,g,q) -> void:
	g.phase = "selfshot"
	g.player.hide()
	g.hud.play_ui.hide()
	q.n.show()
	q.home()
	q.n.h = atan2(-Lane.AXIS.x,-Lane.AXIS.y)+0.23
	q.n.sync()
	q.n.hand_at = Vector3(0.39,0.93,0.34)
	q.n.anim(false,0.1,0.0)
	var boule := Lane.ball(1,false)
	g.add_child(boule)
	boule.position = q.n.to_global(Vector3(0.39,1.04,0.34))
	g.cam.fov = 49
	g.cam.global_position = Lane.at(7.5,6.6,-6)
	g.cam.look_at(Lane.at(0,0.43,4))
	await t._frames(8)
	await t._shot("petanca_pista")
	await Press.shoot(g,Lane.at(1.23,1.43,-2.95),Lane.at(-0.49,1.06,0),43,"petanca_prensa")
	boule.queue_free()
	var v = g.named.vasile
	var was := [v.p,v.h,v.visible,v.hand_at]
	v.p = Lane.spot(-0.59,7)
	q.n.p = Lane.spot(0.59,7)
	v.show()
	for person in [q.n,v]:
		var sign_x := 1.0 if person==q.n else -1.0
		person.h = atan2(-Lane.AXIS.x,-Lane.AXIS.y)-sign_x*0.86
		person.sync()
		person.hand_at = Vector3(0.24,1.08,0.58)
		person.inner.rotation.z = sign_x*0.085
		person.anim(false,0.1,0.0)
	# A dance-floor backdrop in the photograph, outside the playable world.
	var set_root := Node3D.new()
	g.add_child(set_root)
	set_root.position = Lane.at(0,0,7)
	set_root.rotation.y = atan2(-Lane.AXIS.x,-Lane.AXIS.y)
	var parts = preload("res://scripts/parts.gd")
	set_root.add_child(parts.part("box",0x33244b,Vector3(0,1.5,-1.3),Vector3(12,5,0.14)))
	for i in range(-10,11):
		var pos := Vector3(i*0.32,2.61-0.19*cos(i*0.67),-1)
		set_root.add_child(parts.part("ball",[0xffef89,0xff658c,0x52ead2][(i+12)%3],pos,Vector3.ONE*0.087))
		set_root.add_child(parts.part("box",0x443146,pos+Vector3.UP*0.49,Vector3(0.015,0.88,0.016)))
	var poster := Label3D.new()
	poster.text = "VERBENA  ·  CONSUEGRA"
	poster.pixel_size = 0.0037
	poster.font_size = 42
	poster.modulate = Color("ffe198")
	poster.position = Vector3(0,2.26,-1.12)
	set_root.add_child(poster)
	await Press.shoot(g,Lane.at(0,1.4,3.62),Lane.at(0,1.25,7),37,"petanca_verbena")
	set_root.queue_free()
	v.p = was[0]
	v.h = was[1]
	v.visible = was[2]
	v.hand_at = was[3]
	v.sync()
	q.home()
	g.player.show()
	g.hud.play_ui.show()
	g.phase = "free"

func run(t,g,shots: bool) -> void:
	var q = g.petanca
	g.save_prefix = "user://selftest_boliche_"
	g.slot = 0
	g.weekday = 1
	g.chavisca = false
	g.stats.erase("petanca")
	g.stats.erase("petanca_juegos")
	g.muebles.restore()
	# Both changes of shift should wait until the court is out of shot.
	var eye: Transform3D = g.cam.global_transform
	var aim := MapData.at(Lane.ORIGIN,1.2)
	g.cam.global_position = aim + Vector3(0,3,-4)
	g.cam.look_at(aim)
	g.cam.reset_physics_interpolation()
	g.set_time(17)
	q.restore()
	q.n.away = true
	q.n.visible = false
	q._process(0.0)
	t._check(q.n.away and not q.n.visible, "Arturito does not appear on a watched court")
	g.cam.look_at(g.cam.global_position+Vector3(0,1,-1))
	g.cam.reset_physics_interpolation()
	q._process(0.0)
	t._check(not q.n.away, "Arturito reaches the court out of view")
	g.cam.look_at(aim)
	g.cam.reset_physics_interpolation()
	g.set_time(2)
	q._process(0.0)
	t._check(not q.n.away, "Arturito does not disappear in view at closing")
	g.cam.global_transform = eye
	g.set_time(17)
	q._process(0.0)
	g.player.p = Lane.spot(0,-2.3)
	g.player.sync()
	await t._frames(18)
	t._check(not q.n.away and q.n.visible and g.world.centro_dia.markers.size()==2,"Open court and Arturito")
	if shots and OS.get_cmdline_user_args().has("--prensa"):
		await _shots(t,g,q)
	var ui = q.panel
	g._input_lock = 0
	g._find_n = -1
	g._find_interaction()
	t._check(g.near_npc==q.n,"Arturito reachable beside the throwing circle")
	g.interact()
	await t._frames(5)
	t._check(g._ask!=null,"Invite from court")
	if g._ask==null:
		return
	g._ask_pick(1)
	await t._frames(5)
	t._check(ui.state=="menu","Menu")
	await t._shot("petanca_menu")
	ui.action("rules")
	await t._shot("petanca_reglas")
	ui.action("back")
	ui.action("pairs")
	await t._frames(3)
	t._check(ui.game.pairs and ui.game.left==[6,6],"Two teams")
	ui.game.balls[0].p = Vector3(-0.18,Match.JACK,9.3)
	q.draw_balls(ui.game)
	await t._shot("petanca_parejas")
	var watchers: Array = [q.n]+ui.visitors
	var finger := InputEventScreenTouch.new()
	finger.pressed = true
	finger.position = g.cam.unproject_position(Lane.at(-1.3,0,4.2))
	ui.input(finger)
	t._check(ui.target.distance_to(Vector2(-1.3,4.2))<0.09,"Touch selects a spot on the court")
	var swipe := InputEventScreenDrag.new()
	swipe.position = g.cam.unproject_position(Lane.at(1.05,0,9.3))
	ui.input(swipe)
	ui.tick(0.5)
	finger.pressed = false
	ui.input(finger)
	t._check(ui.target.distance_to(Vector2(1.05,9.3))<0.09 and ui.drag==ui.NO_DRAG,"Drag across the court and release")
	var saved_aim: Vector2 = ui.target
	finger.pressed = true
	finger.position = ui.get_global_transform()*(ui.board()*ui.hits.fire.get_center())
	ui.input(finger)
	finger.pressed = false
	ui.input(finger)
	t._check(ui.state=="precision" and is_equal_approx(ui.power,saved_aim.length()),"Touch starts precision directly at the selected distance")
	ui.action("reaim")
	t._check(ui.state=="aim" and ui.target==saved_aim and ui.game.left==[6,6],"Re-aim without spending a boule")
	ui.action("help")
	ui.action("back")
	t._check(ui.state=="aim" and ui.target==saved_aim,"Reading the rules preserves aim")
	ui._aim(Vector2(0.13,9.05))
	ui.action("fire")
	ui.tick(0.35)
	t._check(watchers.all(func(person):
		var inward: Vector2 = Lane.RIGHT * -signf((person.p-Lane.ORIGIN).dot(Lane.RIGHT))
		return Vector2(sin(person.h),cos(person.h)).dot(inward)>0.88 and is_zero_approx(person.neck.rotation.y)
	),"Spectators face inward without following the reticle")
	await t._shot("petanca_punteria")
	ui.precision = 0.12
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	ui.input(button)
	t._check(ui.state=="swing" and ui.precision==0,"A gamepad throw inside the green zone is accurate")
	var followed := false
	for i in 200:
		if ui.state=="review":
			break
		ui.tick(0.05)
		if ui.state=="flight" and watchers.all(func(person): return absf(person.neck.rotation.y)>0.05):
			followed = true
	t._check(followed,"All spectators track the moving boule after release")
	t._check(ui.state=="review" and ui.game.balls.size()==2,"First shot settles")
	await t._shot("petanca_medida")
	ui.action("next")
	t._check(ui.state=="cpu" and ui.shooter==q.n,"Arturito takes the next turn")
	ui.close()
	t._check(g.phase=="free" and not ui.visible and is_zero_approx(q.n.neck.rotation.y),"Back to town")
	ui.open("practice")
	var change := InputEventAction.new()
	change.action = "inventory"
	change.pressed = true
	ui.input(change)
	t._check(ui.style==2,"Bound technique action switches to high lob")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = g.cam.unproject_position(Lane.at(-0.9,0,9.0))
	mouse.pressed = true
	ui.input(mouse)
	mouse.pressed = false
	ui.input(mouse)
	t._check(ui.target.distance_to(Vector2(-0.9,9.0))<0.09,"Mouse aiming in practice")
	await t._shot("petanca_entrenamiento")
	ui.action("fire")
	ui.action("fire")
	for i in 200:
		if ui.state=="review": break
		ui.tick(0.05)
	ui.action("next")
	t._check(ui.state=="aim" and ui.game.left[0]==2 and ui.shooter==g.player,"Practice keeps the thrower for the next boule")
	ui.close()
	_rules(t)
	var record: Dictionary = g.registro().una("petanca")
	t._check(g.registro().estado(record)=="abierta" and q.stage()==0,"Available in agenda")
	g.stats["pc_on"] = true
	var pc: int = g.pc
	g.coop = true
	q.finish("quick",true)
	t._check(not g.stats.has("petanca_juegos") and q.stage()==0,"Practice does not give rewards")
	g.coop = false
	g.talk_to(q.n)
	g._ask_pick(0)
	_lines(g)
	t._check(q.stage()==1 and ui.mode=="case" and ui.visible,"Open case from Arturito")
	ui.action("back")
	ui.action("leave")
	t._check(q.stage()==1 and g.phase=="free","Abandon and retry")
	g.talk_to(q.n)
	g._ask_pick(0)
	_end_game(ui)
	ui.action("next")
	_lines(g)
	t._check(q.stage()==2 and g.registro().estado(record)=="ahora","Lighter and visit to Asunción")
	if q.stage()!=2:
		return
	var d = g.world.centro_dia.dentro
	g.player.p = g.entradas.spot(d,false)
	g.player.sync()
	g._door_cool = 0
	await t._frames(7)
	g.entradas.tick(1.0)
	g.entradas.enter()
	await t._frames(32)
	g.player.p = d.empty[0]+Vector2(0.73,0)
	g.player.sync()
	g.sit_down(g._rest_near())
	g._input_lock = 0
	g.interact()
	var cards = g.sobremesa
	cards.action("play")
	cards.action("asun")
	await t._frames(3)
	t._check(cards.cursor=="chat5" and cards.hits.has("chat5"),"Ask about the cup")
	cards.action("chat5")
	await t._frames(3)
	t._check(q.stage()==3 and cards.remark==5 and g._load_slot(0).stats.petanca==3,"Photo saved")
	await t._shot("petanca_asuncion")
	if shots:
		var frame: Image = g.get_viewport().get_texture().get_image()
		var centre: Vector2 = cards.get_global_transform()*(cards.board()*Vector2(640,170))
		t._check(cards.verbena!=null and frame.get_pixelv(Vector2i(centre)).v<0.98,"Verbena photo rendered on the card, not a blank sheet")
	cards.close(true)
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(6)
	g.entradas.tick(1.0)
	g.entradas.leave()
	await t._frames(12)
	g.player.p = Lane.spot(0,-2)
	g.player.sync()
	var v = g.named.vasile
	v.p = Lane.spot(1,-1)
	v.away = false
	v.visible = true
	v.sync()
	g.talk_to(v)
	t._check(g.dlg!=null and str(g.dlg.lines).to_lower().contains("ciervo"),"Vasile remembers no more than a deer")
	_lines(g)
	t._check(q.stage()==4,"Vasile refuses the sale")
	g.talk_to(q.n)
	g._ask_pick(0)
	_lines(g)
	t._check(ui.mode=="semi" and ui.visible and ui.visitors.size()==1,"Municipal semi-final")
	_end_game(ui)
	ui.action("next")
	t._check(q.stage()==5 and ui.mode=="final" and g._load_slot(0).stats.petanca==5,"Final saved")
	t.get_tree().process_frame.disconnect(t._read_news)
	_end_game(ui)
	await t._shot("petanca_final")
	ui.action("next")
	_lines(g)
	t._check(q.done() and g.pc==pc+3 and g.muebles.owned(q.CUP)==1,"Won cup, gold boules and exactly three civic points")
	q.finish("final",true)
	var saved = g._load_slot(0)
	t._check(g.pc==pc+3 and saved.stats.petanca==6 and saved.stats.hemeroteca.filter(func(row):return row.id=="petanca").size()==1,"Single archived issue on reload")
	await t._frames(28)
	t._check(g.diario.front!=null,"Front page follows final lines")
	await t._shot("petanca_portada")
	g.diario.close()
	t.get_tree().process_frame.connect(t._read_news)
	var prize = preload("res://scripts/mueble.gd").new()
	prize.build(q.CUP,false)
	t._check(prize.height_m>0.8,"Displayable trophy")
	prize.free()
	g.day_n = 2
	g.set_time(18)
	v.p = Lane.spot(-2.61,6)
	g.rondas._at.vasile = {"kind":"centro_dia","p":v.p,"until":INF}
	g.rondas._centre_walk(v)
	q._visit(0.1,true)
	t._check(is_instance_valid(q.watch) and not v.vis.visible,"Bench epilogue for Vasile")
	if shots:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		g.cam.fov = 34.0
		g.cam.global_position = Lane.at(-0.88,1.58,4.35)
		g.cam.look_at(Lane.at(-3.65,1.12,6))
		await t._frames(5)
		await t._shot("petanca_banco")
		g.phase = "free"
		g.player.show()
		g.hud.play_ui.show()
	g.rondas._at.erase("vasile")
	q._visit(0.1,true)
	t._check(v.vis.visible and q.watch==null,"Single visitor resumes his walk")
	t._palabros_checks()
	g.chavisca = true
	g.set_time(2.0)
	g.player.p = q.zone.p
	g.player.sync()
	q.restore()
	await t._frames(8)
	t._check(g._activity_here()==q and q.zone.ready_today,"Green circle for petanca out of hours")
	g._input_lock = 0
	g.interact()
	await t._frames(5)
	t._check(g.hud.phone_talking() and g.dlg!=null,"Ring Arturito from the court")
	await t._skip_dialog(false)
	await t._frames(21)
	t._check(q.called and q.at_court() and g._ask!=null,"Same organiser offers a game after the call")
	if g._ask!=null:
		g._ask_pick(0)
		t._check(ui.state=="menu","Golismeo offers free play after the call")
		ui.close()

func _lines(g) -> void:
	for i in 20:
		if g.dlg==null:
			return
		g.dlg.cool = 0
		g.dialog_advance()

func _end_game(ui) -> void:
	# Leave one boule in a close game; take the last point with a real throw.
	ui.game.score = [4,4]
	ui.game.left = [1,0]
	ui.game.balls[0].p = Vector3(0,Match.JACK,8)
	ui._aim(Vector2(0,7.7))
	ui.action("fire")
	ui.precision = 0
	ui.action("fire")
	for i in 200:
		if ui.state=="review":
			return
		ui.tick(0.05)

func _rules(t) -> void:
	var m := Match.new()
	m.balls[0].p = Vector3(0,Match.JACK,8)
	m.balls.append(m._piece(Vector3(0.4,Match.R,8),Vector3.ZERO,0))
	m.balls.append(m._piece(Vector3(0.2,Match.R,8),Vector3.ZERO,0))
	m.balls.append(m._piece(Vector3(-0.65,Match.R,8),Vector3.ZERO,1))
	m._settle()
	t._check(m.team==1,"Side without the point goes next")
	m.left = [0,0]
	m._settle()
	t._check(m.score==[2,0],"Only boules closer than the closest opponent score")
	m.deal()
	m.balls[0].live = false
	m.left = [0,2]
	m._settle()
	t._check(m.score==[2,2],"Dead jack with two unopposed boules")
	m.deal()
	m.balls[0].p = Vector3(0.45,Match.JACK,8)
	m.balls.append(m._piece(Vector3(0,Match.R,8),Vector3.ZERO,0))
	m.launch(3,0,8)
	while not m.step(Match.STEP):
		pass
	t._check(m.strike and m.car,"Direct hit and carreau")
	var good := true
	for k in 6:
		m = Match.new(5 if k%2==0 else 13,k%3==0)
		for j in 450:
			if m.complete:
				break
			if m.ended:
				m.deal()
			var plan := m.bot(0.56)
			m.launch(plan[0],plan[1],plan[2])
			while not m.step(Match.STEP):
				pass
		good = good and m.complete and m.score.max()>=m.target and m.left.min()>=0
	t._check(good,"Singles and doubles to five and thirteen")
