extends "res://scripts/muebles_papel.gd"
## The paper puzzles and the ring share focus, touch targets and back navigation.
const Rules = preload("res://scripts/al_quite.gd")
const Arena = preload("res://scripts/ruedo_mazo.gd")
const DATES := ["13 / II","28 / IV","07 / IX"]
var q
var G
var before := ""
var old_mouse: int
var old_hud: bool
var old_player: bool
var saved_camera: Transform3D
var saved_fov: float
var mode := ""
var cursor := 0
var step := 0
var hits := {}
var chosen := []
var note := ""
var race: Arena
var game: Rules
var new_best := false
const HOLD_LEFT := 10
const HOLD_RIGHT := 11
const DIVE := 12
var presses := {}

func setup(service) -> void:
	q = service
	G = q.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func tl(key: String) -> String:
	return Loc.t(key)

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func open(kind: String) -> void:
	mode = kind
	q._release()
	G.talk_npc = null
	before = G.phase
	G.phase = "mazo"
	Touch.refresh_activity()
	G.dragging = false
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	old_hud = G.hud.play_ui.visible
	G.hud.set_prompt("")
	# The pause menu can still own the currency strip on the frame it closes.
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	old_player = G.player.visible
	G.player.hide()
	saved_camera = G.cam.global_transform
	saved_fov = G.cam.fov
	cursor = 0
	step = 0
	note = ""
	chosen.clear()
	hits.clear()
	move_to_front()
	show()
	if q.fair!=null:
		q.fair.post.hide()
	if kind in ["ensayo","final","libre","practica","racha"]:
		_ring()
	elif kind=="maquina":
		var m = q.fair.machine
		G.cam.fov = 38
		G.cam.global_position = m.to_global(Vector3(-0.15,2.45,3.35))
		G.cam.look_at(m.to_global(Vector3(0.25,0.98,0)))
	queue_redraw()

func close() -> void:
	if not visible:
		return
	presses.clear()
	if is_instance_valid(race):
		race.queue_free()
		race = null
		game = null
		q.layout = ""
	if mode=="maquina":
		q.fair.lid.rotation.z = 0
	G.cam.global_transform = saved_camera
	G.cam.fov = saved_fov
	G.player.visible = old_player
	G.hud.play_ui.visible = old_hud
	G.phase = before
	Touch.refresh_activity()
	G._input_lock = 0.16
	Input.mouse_mode = old_mouse
	hits.clear()
	hide()

func _complete() -> void:
	close()
	q.solved(mode)

func _balance_event(e: InputEvent) -> void:
	# Track each contact independently, including releases outside the original button.
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION:
			return
		var key: int = e.index if e is InputEventScreenTouch else -1
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
				close()
			return
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			presses.erase(key)
		else:
			var pt := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
			for cmd in hits:
				if not hits[cmd].has_point(pt):
					continue
				if cmd==-1:
					close()
					return
				if cmd in [HOLD_LEFT,HOLD_RIGHT]:
					presses[key] = -1 if cmd==HOLD_LEFT else 1
				break
	elif e is InputEventScreenDrag or e is InputEventMouseMotion:
		var key: int = e.index if e is InputEventScreenDrag else -1
		if not presses.has(key):
			return
		var pt := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		presses[key] = 0
		for cmd in [HOLD_LEFT,HOLD_RIGHT]:
			if hits.has(cmd) and hits[cmd].has_point(pt):
				presses[key] = -1 if cmd==HOLD_LEFT else 1
	else:
		for key in ["m_left","m_right"]:
			if e.is_action_pressed(key):
				presses[key] = -1 if key=="m_left" else 1
			elif e.is_action_released(key):
				presses.erase(key)
	game.steer = 0
	for d in presses.values():
		game.steer += int(d)
	game.steer = clampi(game.steer,-1,1)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game!=null:
		presses.clear()
		game.steer = 0
		game.release_up()

func input(e: InputEvent) -> void:
	if game!=null and (game.balancing or game.rescuing):
		if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
			close()
			return
		if game.balancing:
			_balance_event(e)
			return
		if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			game.dive()
			hits.clear()
			queue_redraw()
			return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT:
				close()
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				action(cmd)
				return
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
	elif race!=null and game.phase=="charge":
		if e.is_action_released("m_up"):
			game.release_up()
		elif e.is_action_pressed("m_up"):
			game.press_up()
		elif e.is_action_pressed("m_down"):
			game.choose(Rules.Move.BACK)
		elif e.is_action_pressed("m_left"):
			game.choose(Rules.Move.LEFT)
		elif e.is_action_pressed("m_right"):
			game.choose(Rules.Move.RIGHT)
	elif e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		action(cursor)
	else:
		for key in ["left","right","up","down"]:
			if e.is_action_pressed("m_"+key):
				var side := -1 if key in ["left","up"] else 1
				if race!=null and game.phase=="result" and mode=="practica":
					cursor = 1-cursor
					queue_redraw()
				elif race==null:
					cursor = posmod(cursor+side,_count())
					queue_redraw()
				return

func _count() -> int:
	if mode=="entradas":
		return 4
	return 3

func action(i: int) -> void:
	if not visible:
		return
	if i==-1:
		close()
		return
	if race!=null:
		_play(i)
		return
	if step==3:
		if mode=="entradas":
			q.G.stats.mazo_sol = 3 in chosen
		_complete()
		return
	cursor = i
	note = ""
	match mode:
		"recibos":
			if i!=[1,2,0][step]:
				note = tl("jg_la_fecha_no_cuadra_prueba")
			else:
				chosen.append(i)
				step += 1
				cursor = 0 if step==3 else (i+1)%3
		"entradas":
			if chosen.has(i):
				note = tl("jg_ese_sitio_ya_esta_cogio")
			elif step==0 and i not in [0,3]:
				note = tl("jg_los_canadilla_tienen_entrada_de")
			elif step==1 and i!=1:
				note = tl("jg_nico_quiere_ver_a_su")
			elif step==2 and i!=2:
				note = tl("jg_los_zamorano_no_se_hablan")
			else:
				chosen.append(i)
				step += 1
				cursor = (i+1)%4
		"maquina":
			if i==0:
				note = tl("jg_la_chapa_solo_dice_fabricada")
			elif i==1:
				note = tl("jg_una_moneda_y_tres_canillas")
			else:
				q.fair.lid.rotation.z = -0.55
				step = 3
				cursor = 0
	queue_redraw()

func _ring() -> void:
	var turn := int(G.stats.get("mazo_tandas",0))
	game = Rules.new(mode,turn)
	race = Arena.new()
	q.fair.add_child(race)
	q.fair.cart.hide()
	q.fair.people.n.hide()
	q.fair.people.m.hide()
	race.setup(G,game)
	new_best = false

func _play(i: int) -> void:
	match game.phase:
		"ready":
			game.begin()
		"charge":
			if i==DIVE:
				game.dive()
			else:
				game.choose(i)
		"result":
			if mode=="practica" and i==1:
				game.ready_pass()
			elif game.finished():
				_complete()
				return
			else:
				game.ready_pass()
			race.reset()
			cursor = 0
	hits.clear()
	queue_redraw()

func tick(dt: float) -> void:
	if race==null:
		return
	if game.phase=="result" and not game.successful:
		race.runner.dazed(true)
	if game.phase!="charge":
		return
	var was_balancing := game.balancing
	var was_rescuing := game.rescuing
	game.tick(dt)
	if was_balancing!=game.balancing or was_rescuing!=game.rescuing:
		presses.clear()
		hits.clear()
	race.pose()
	if game.phase=="result":
		if game.finished() and not game.training:
			new_best = game.best_value()>int(G.stats.get(game.record_key,0))
			if new_best:
				G.stats[game.record_key] = game.best_value()
			if mode=="libre":
				G.stats.mazo_tandas = int(G.stats.get("mazo_tandas",0))+1
			if new_best or mode=="libre":
				G._save(G.save_si)
		cursor = 0
		hits.clear()
	queue_redraw()

func _button(i: int,words: String,r: Rect2,selected: bool) -> void:
	hits[i] = r
	_box(r,BLUE if selected else PAPER,8,BLUE if selected else RULE,2)
	_pen(words,r.grow(-6),25,PAPER if selected else INK)

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	draw_set_transform_matrix(board())
	var wall := board().affine_inverse()*Rect2(Vector2.ZERO,size)
	hits.clear()
	if race!=null:
		_scoreboard()
	elif mode=="maquina":
		_inspect()
	else:
		draw_rect(wall,WALL)
		_sheet(Rect2(36,23,1208,570))
		_ribbon(Vector2(69,23))
		if mode=="recibos":
			_receipts()
		else:
			_seats()
		if note!="":
			_pen(note,Rect2(80,528,1120,54),25,RED)
		_footer(wall,[["← →",Loc.t("bag_select")],
			[Controls.pad_label("a") if Controls.pad else Controls.glyph("interact"),Loc.t("tch_ok")],
			[Controls.pad_label("b") if Controls.pad else "Esc",Loc.t("tch_back")]],Loc.t("key_touch_pick"))
	if step==3 and race==null:
		_button(0,tl("jg_seguir_continue"),Rect2(490,596,300,58),true)
	_button(-1,tl("jg_salir"),Rect2(1115,23,124,56),false)

func _receipts() -> void:
	_pen(tl("jg_las_cuentas_de_la_josefa"),Rect2(135,38,1000,63),42,INK,true)
	_label(tl("jg_busca_el_recibo_de_la") if step<3 else tl("jg_pago_6_000_pesetas_de"),Rect2(100,111,1080,47),25,BLUE)
	_box(Rect2(78,182,551,336),SAND,5)
	_pen(tl("jg_entierro_del_marido"),Rect2(98,182,511,62),31,INK)
	_label(tl("jg_prestao_30_000_ptas"),Rect2(104,238,505,42),23,MUTED)
	for i in 3:
		var r := Rect2(111,285+i*51,485,47)
		if i==step:
			_box(r,PAPER)
		_label(DATES[i],Rect2(r.position,Vector2(145,47)),21,BLUE)
		_pen("12.000   ✓" if i<step else "············",Rect2(r.position+Vector2(170,0),Vector2(300,47)),26,OLIVE if i<step else MUTED)
	_pen(tl("jg_pendiente_18_000_ptas"),Rect2(96,440,515,65),29,RED,true)
	for i in 3:
		var r := Rect2(674,181+i*87,515,76)
		var picked := i in chosen
		if not picked and step<3:
			hits[i] = r
		_box(r,Color("dce8d9") if picked else PAPER,6,BLUE if cursor==i and not picked else RULE,3)
		_label(DATES[(i+2)%3],Rect2(r.position,Vector2(130,76)),20,INK)
		_pen("12.000 ptas.",Rect2(r.position+Vector2(122,0),Vector2(200,76)),27,INK)
		_pen(tl("jg_eufrasia"),Rect2(r.position+Vector2(323,0),Vector2(168,76)),26,OLIVE if picked else BLUE,true)
	_pen(tl("jg_pagado")+"   "+str(step*12)+(".000" if step else "")+" ptas.",Rect2(662,447,535,64),31,OLIVE)

func _seats() -> void:
	_pen(tl("jg_dos_entradas_pa_la_misma"),Rect2(112,38,1000,66),40,INK,true)
	_label(tl("jg_canadilla_pide_sombra_modesto_primera"),Rect2(70,114,1140,48),23,MUTED)
	_pen((tl("jg_busca_sitio_para_los")%Loc.t("jg_apellidos")[step]) if step<3 else tl("jg_cada_uno_en_su_sitio"),Rect2(140,173,1000,56),31,BLUE)
	for i in 4:
		var r := Rect2(73+287*i,259,267,246)
		var occupied := chosen.find(i)
		var lit := cursor==i and step<3
		_box(r,SAND if i%3==0 else Color("fde8bd"),9,BLUE if lit else RULE,3)
		_label(["07 · B","01 · A","19 · C","08 · B"][i],Rect2(r.position,Vector2(267,63)),22,INK)
		_pen([tl("jg_sombra"),tl("jg_primera_fila"),tl("jg_sol"),tl("jg_reme_sombra")][i],Rect2(r.position+Vector2(8,56),Vector2(250,61)),31,INK)
		_rule(r.position.x+22,389,222)
		_label(Loc.t("jg_apellidos")[occupied] if occupied>=0 else tl("jg_libre"),Rect2(r.position+Vector2(0,153),Vector2(267,59)),23,OLIVE if occupied>=0 else MUTED)
		if step<3:
			hits[i] = r

func _inspect() -> void:
	_sheet(Rect2(791,104,436,471))
	_pen(Loc.t("mazo_draw"),Rect2(805,117,408,68),31,INK,true)
	_pen("M · R  ─────┤",Rect2(826,199,366,82),41,WOOD)
	_label(Loc.t("mazo_hint"),Rect2(808,284,402,41),17,INK)
	if step<3:
		for i in 3:
			_button(i,[tl("jg_la_chapa"),tl("jg_el_cajon"),tl("jg_bajo_la_tapa")][i],Rect2(832,339+i*72,355,61),i==cursor)
	else:
		_pen(tl("jg_la_misma_marca"),Rect2(817,360,382,95),35,OLIVE,true)
	if note!="":
		_sheet(Rect2(190,598,900,60))
		_label(note,Rect2(207,601,866,54),22,INK)

func _qte_timer(left: float) -> void:
	_box(Rect2(385,661,510,10),SAND,5)
	_box(Rect2(385,661,510*clampf(left,0,1),10),RED if left<0.25 else BLUE,5)

func _level() -> void:
	# A wooden spirit level above the athlete. The bands use the judge's actual thresholds.
	var head: Vector2 = G.cam.unproject_position(race.runner.global_position+Vector3.UP*2.0)
	var pos := board().affine_inverse()*get_global_transform().affine_inverse()*head
	var centre := Vector2(clampf(pos.x,167,1113),clampf(pos.y-51,52,426))
	_box(Rect2(centre-Vector2(144,26),Vector2(288,60)),Color("562715"),12)
	_box(Rect2(centre-Vector2(144,30),Vector2(288,58)),Color("c28246"),11,WOOD,3)
	_box(Rect2(centre-Vector2(121,21),Vector2(242,42)),INK,20)
	var shades := [Color("c65744"),Color("e99143"),GOLD,Color("88b779"),OLIVE]
	for i in 5:
		var w := 118.0 if i==0 else 109.0*float(Rules.LIMITS[4-i])
		_box(Rect2(centre-Vector2(w,17),Vector2(w*2,34)),shades[i],17 if i==0 else 0)
	for side in [-1,1]:
		var screw := centre+Vector2(side*132,0)
		draw_circle(screw,6,Color("f7c373"),true,-1,true)
		draw_line(screw-Vector2(3,3),screw+Vector2(3,3),WOOD,2)
		var pin := centre+Vector2(side*109*Rules.LIMITS[0],0)
		draw_line(pin-Vector2(0,19),pin+Vector2(0,19),INK,2)
	var bubble := centre+Vector2(109*game.lean,0)
	draw_circle(bubble,13,INK,true,-1,true)
	draw_circle(bubble,10,Color("d8f6e8"),true,-1,true)
	draw_circle(bubble+Vector2(-3,-4),4,Color.WHITE,true,-1,true)
	_sheet(Rect2(100,560,1080,129))
	var side := game.correction()
	for d in [-1,1]:
		var rect := Rect2(122 if d<0 else 928,577,230,92)
		var cmd := HOLD_LEFT if d<0 else HOLD_RIGHT
		hits[cmd] = rect
		var active: bool = game.steer==d
		_box(rect,BLUE if active else (OLIVE if side==d else SAND),11)
		var ink := PAPER if active or side==d else INK
		_chevron(rect.get_center()+Vector2(d*78,0),Vector2(d,0),ink,15)
		_pen(tl("jg_izquierda") if d<0 else tl("jg_derecha"),rect.grow(-32),25,ink)
	_pen(tl("jg_equilibrio"),Rect2(362,563,556,48),34,BLUE)
	var hint := tl("jg_manten_la_flecha_hacia_el")
	if side==0:
		hint = tl("jg_suelta") if game.steer!=0 else tl("jg_asi_aguanta")
	_label(hint,Rect2(357,613,566,39),24,OLIVE if side==0 else INK)
	_qte_timer(1-game.clock/Rules.SECONDS[game.move])

func _escape() -> void:
	_sheet(Rect2(248,529,784,164))
	_pen(tl("jg_ultima_oportunidad"),Rect2(264,532,752,49),32,RED)
	var key := Controls.pad_label("a") if Controls.pad else tl("jg_espacio")
	var text := tl("jg_al_suelo")
	_button(DIVE,text if Touch.on else key+"    ·    "+text,Rect2(369,586,542,61),true)
	_qte_timer(1-game.clock/Rules.RESCUE_SECONDS)

func _feedback() -> void:
	var msg := tl("jg_al_suelo_down")
	var success := game.successful or not game.judged
	if game.saved:
		msg = tl("jg_por_los_pelos")
	elif game.master:
		msg = tl("jg_ole_tus_cojones")
	elif game.landing>=0:
		msg = game.landing_name()+"   "+game.factor_text()
		success = game.landing<=Rules.Landing.CLEAN
	elif success:
		msg = game.name_of(game.move)
		if game.perfect and game.touchdown==0:
			msg = tl("jg_ole")+"   "+msg
	var box := Rect2(339,599,602,87) if game.master else Rect2(431,609,418,78)
	_sheet(box)
	_pen(msg,box.grow(-10),41 if game.master else 34,BLUE if success else RED,game.master or game.perfect and game.touchdown==0)

func _scoreboard() -> void:
	if game.balancing:
		_level()
		return
	if game.rescuing:
		_escape()
		return
	var heading := tl("jg_al_quite")
	if game.training:
		heading = tl("jg_ensayo")
	elif mode=="racha":
		heading = tl("jg_el_ultimo_en_pie")+"   ·   "+str(game.pass_n)
	else:
		heading += "    "+str(game.pass_n)+" / "+str(game.limit)
	_sheet(Rect2(24,18,356,88))
	_ribbon(Vector2(41,18))
	_label(heading.to_upper(),Rect2(79,24,280,29),17,BLUE,true)
	_pen(game.bull_name(),Rect2(78,49,287,50),32,INK,false,true)
	if not game.training:
		_box(Rect2(687,22,401,66),BLUE)
		var best := int(G.stats.get(game.record_key,0))
		var tally := tl("jg_puntos_record")%[game.score,best]
		if mode=="racha":
			tally = tl("jg_seguidas_record")%[game.pass_n-1+int(game.successful),best]
		_label(tally,Rect2(698,26,379,57),21,PAPER)
	match game.phase:
		"ready":
			_sheet(Rect2(84,468,1112,78))
			_label("NICO",Rect2(107,478,68,54),18,RED)
			_label(game.tip(),Rect2(185,478,671,54),21,INK,true)
			_button(0,tl("jg_empezar"),Rect2(890,478,285,56),true)
			_techniques(false)
		"charge":
			if game.move<0 and not game.judged:
				_meter()
				_techniques(true)
			else:
				_feedback()
		"result":
			_result()

func _techniques(live: bool) -> void:
	for i in Rules.BASE.size():
		var box := Rect2(31+i*204,558,196,108)
		var lit := live and game.in_zone(i)
		if live:
			hits[i] = box
		_box(box,OLIVE if lit else PAPER,8,GOLD if lit else RULE,3 if lit else 1)
		var key: String = Rules.KEYS[i]
		if i==Rules.Move.ANGEL:
			key = tl("jg_mantener")
		if Touch.on:
			key = tl("jg_tocar") if live else "•".repeat(1+maxi(0,i-1))
		_label(key,Rect2(box.position+Vector2(7,3),Vector2(182,29)),18,GOLD if lit else BLUE)
		_pen(game.name_of(i),Rect2(box.position+Vector2(7,31),Vector2(182,40)),26,PAPER if lit else INK)
		_label(str(Rules.BASE[i])+tl("jg_ptos"),Rect2(box.position+Vector2(9,72),Vector2(178,29)),18,PAPER if lit else RED)
	_box(Rect2(145,671,990,40),PAPER)
	var hint := tl("jg_pulsa_al_entrar_en_verde")
	if game.training:
		hint = tl("jg_se_cuenta_la_primera_pulsacion")
	_label(hint,Rect2(156,672,968,36),18,INK)

func _meter() -> void:
	_sheet(Rect2(83,478,1114,66))
	var x := 113.0
	var w := 1054.0
	_box(Rect2(x,503,w,17),SAND)
	var centre := x+w*(1.0-Rules.IDEAL*game.speed/Rules.RUN)
	for i in [0,2,5]:
		var radius := game.tolerance(i)*game.speed/Rules.RUN*w
		var colour: Color = {0:Color("8fab77"),2:OLIVE,5:GOLD}[i]
		_box(Rect2(centre-radius,500,2*radius,23),colour,4)
	draw_line(Vector2(centre,493),Vector2(centre,530),INK,2)
	var mark := Vector2(x+w*clampf(1-game.gap/Rules.RUN,0,1),511)
	draw_circle(mark,16,PAPER,true,-1,true)
	draw_circle(mark,13,RED,true,-1,true)

func _result() -> void:
	_sheet(Rect2(65,506,1150,187))
	_ribbon(Vector2(87,506))
	var title := game.name_of(game.move)+"   +"+str(game.points) if game.successful else tl("jg_cogida_0_puntos")
	if game.saved:
		title = tl("jg_por_los_pelos_10")
	elif game.master:
		title = tl("jg_magistral")+title
	elif game.perfect and game.landing<0:
		title = tl("jg_perfecto")+title
	_pen(title,Rect2(139,514,635,55),35,OLIVE if game.successful else RED,false,true)
	var stamp := tl("jg_nuevo_record") if new_best else tl("jg_racha")%game.streak
	if game.training:
		stamp = tl("jg_ensayo")
	elif game.finished() and not new_best:
		stamp = tl("jg_total_total")%game.score
	_pen(stamp,Rect2(809,515,352,48),29,BLUE,new_best)
	_rule(110,571,1058)
	var detail: String
	if game.saved:
		detail = tl("jg_salvacion_gastada_la_siguiente_cogida")
	elif game.landing>=0:
		detail = tl("jg_valor_ajuste_estilo")%[game.courage,game.precision,game.flair]
		detail += "    /    "+game.landing_name()+"  "+game.factor_text()
	elif game.successful:
		detail = tl("jg_valor_ajuste_estilo_risk_timing_style")%[game.courage,game.precision,game.flair]
		if game.variety<0:
			detail += tl("jg_repetida")
	elif game.move<0:
		detail = tl("jg_te_has_quedao_de_estatua")
	else:
		detail = game.name_of(game.move)+"   ·   "+(tl("jg_demasiado_pronto") if game.timing_error>0 else tl("jg_demasiado_tarde"))
	_label(detail,Rect2(109,580,702,41),21,INK,true)
	_pen(_comment(),Rect2(108,626,716,47),24,WOOD,false,true)
	if mode=="practica":
		_button(1,tl("jg_repetir_retry"),Rect2(851,581,325,42),cursor==1)
		_button(0,tl("jg_terminar"),Rect2(851,631,325,42),cursor==0)
	else:
		var words := tl("jg_seguir_continue") if game.finished() else tl("jg_otra_pasada")
		_button(0,words,Rect2(853,594,317,67),true)

func _comment() -> String:
	if game.saved:
		return tl("jgv_nico_padre_que_respira_modesto")
	if game.master:
		return tl("jgv_modesto_eso_antes_lo_haciamos")
	match game.landing:
		Rules.Landing.FALL:
			return tl("jgv_reme_te_traigo_una_almohadilla")
		Rules.Landing.WOBBLE:
			return tl("jgv_modesto_asi_salia_yo_del")
		Rules.Landing.CLOSE:
			return tl("jgv_nico_los_dos_pasitos_esos")
		Rules.Landing.STUCK:
			return tl("jgv_nico_ni_se_te_han")
	if not game.successful:
		return [
			tl("jgv_reme_esta_bien_digo_el"),
			tl("jgv_modesto_el_santiaguillo_hizo_eso"),
			tl("jgv_nico_el_record_de_distancia"),
			tl("jgv_modesto_el_burladero_es_pa"),
			tl("jgv_reme_en_esa_fila_te")][game.mishap]
	if game.landing==Rules.Landing.CLEAN and game.move==Rules.Move.FLIP:
		return tl("jgv_modesto_nicolas_a_ver_si")
	if game.streak>=3:
		return tl("jgv_modesto_bueno_hay_cabras_y")
	if game.variety<0:
		return tl("jgv_nico_cambia_de_suerte_que")
	if game.move in [Rules.Move.JUMP,Rules.Move.ANGEL,Rules.Move.FLIP]:
		return tl("jgv_modesto_eso_lo_hace_cualquier")
	return tl("jgv_nico_ha_visto_padre_ni")
