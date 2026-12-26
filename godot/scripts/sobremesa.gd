extends "res://scripts/baraja_noria.gd"
## A second press on a seat opens its table. Walking away still gets up.
var G
var before := ""
var old_mouse: int
var was_hud: bool
var page := 0
var chapter := 0
var previous := ""
var mission_round := false
var progress := false
var settled := false
var save_failed := false
var camera_before: Transform3D
var fov_before: float
var player_before: bool
var last_row := -1

func setup(game) -> void:
	G = game
	G.hud.root.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func seated() -> bool:
	return G.world.centro_dia!=null and G.inside_of==G.world.centro_dia.dentro and G.indoors and not G.sitting.is_empty()

func table() -> int:
	var d = G.inside_of
	return d.table_index(G.player.p)

func prompt() -> String:
	return Loc.t(["mesa_cartas","mesa_domino","mesa_bingo"][table()])

func stage() -> int:
	return clampi(int(G.stats.get("noria_hermanos",0)),0,5)

func done() -> bool:
	return stage()==5

func active() -> bool:
	return stage() in [1,2,3,4]

func multiplayer() -> bool:
	return G.coop

func objective() -> String:
	return Loc.t("noria_paso_"+str(stage())) if stage()<5 else Loc.t("log_done")

func story_here() -> bool:
	return not G.coop and stage()<5 and kind==[0,0,1,2,0][stage()]

func offer() -> void:
	if not seated() or visible or G.phase not in ["free","play"]:
		return
	before = G.phase
	G.hud.tally_pin("pause",false)
	G.phase = "sobremesa"
	G.dragging = false
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	camera_before = G.cam.global_transform
	fov_before = G.cam.fov
	player_before = G.player.visible
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	G.entradas.visible = false
	kind = table()
	move_to_front()
	show()
	_menu()

func close(up := false) -> void:
	if not visible:
		return
	hide()
	G.world.centro_dia.dentro.seat_asun(false)
	G.phase = before
	G.hud.play_ui.visible = was_hud
	_restore_view()
	G.entradas.visible = true
	G._input_lock = 0.16
	Input.mouse_mode = old_mouse
	model = null
	hits.clear()
	if up:
		G.stand_up()

func _restore_view() -> void:
	G.cam.global_transform = camera_before
	G.cam.fov = fov_before
	G.player.visible = player_before

func _brothers_view(menu := false) -> void:
	# Facing west across the player's seat, Facundo sits on the left.
	var room = G.inside_of
	var p: Vector2 = room.CARDS
	G.player.visible = false
	G.cam.fov = 52.0
	G.cam.global_position = room.global_transform*Vector3(p.x+2.64,1.88,p.y)
	G.cam.look_at(room.global_transform*Vector3(p.x,1.25 if menu else 0.9,p.y+(1.24 if menu else 0.0)))

func _selector(focus: String) -> void:
	kind = 0
	model = null
	notice = ""
	G.inside_of.seat_asun(true)
	_brothers_view(true)
	_show_page("select",focus)

func _return_to_table() -> void:
	if kind>=3 or (kind==0 and not mission_round):
		_selector("game"+str(kind))
	else:
		_menu()

func _menu() -> void:
	kind = table()
	G.inside_of.seat_asun(false)
	_restore_view()
	if kind==0:
		_brothers_view(true)
	model = null
	notice = ""
	_show_page("menu","story" if story_here() else "play")

func _show_page(mode: String,choice: String) -> void:
	screen = mode
	cursor = choice
	hits.clear()
	queue_redraw()

func _save() -> void:
	if not G.coop:
		save_failed = not G._save(G.save_si)

func _story(index: int) -> void:
	G.comunidad.meet("facundo")
	G.comunidad.meet("raimundo")
	chapter = index
	_brothers_view()
	if index==5:
		last_row = (last_row+1)%Loc.t("noria_otra").size()
	page = 0
	notice = ""
	_show_page("talk","more")

func lines() -> Array:
	if chapter==5:
		return [Loc.t("noria_otra")[last_row]]
	return Loc.t("noria_pagina_%d"%chapter)

func _more() -> void:
	page += 1
	if page<lines().size():
		queue_redraw()
	elif chapter>=4:
		_menu()
	elif chapter==3:
		_show_page("judge","zero")
	else:
		if stage()==0:
			G.stats["noria_hermanos"] = 1
			_save()
		_start(true)

func _start(story: bool) -> void:
	G.comunidad.meet_table(KEYS[kind])
	mission_round = story
	G.inside_of.seat_asun(kind>=3)
	pending = -1
	progress = false
	settled = false
	notice = ""
	match kind:
		0: model = Tute.new()
		1: model = Domino.new()
		2: model = Bingo.new()
		3,4: model = Brisca.new(kind==4)
		5: model = Cinquillo.new()
		6: model = Pocha.new()
	_refresh()

func _refresh() -> void:
	if model.closed:
		if kind in [0,3,4] and model.taker>=0:
			_show_page("round","score")
		else:
			_finish()
		return
	match kind:
		3,4:
			_show_page("round","take" if model.taker>=0 else "card"+str(model.hands[0][0]))
		5:
			var valid: Array = model.legal()
			_show_page("round","pass" if valid.is_empty() else "card"+str(valid[0]))
		6:
			match model.stage:
				"length": _show_page("round","short")
				"bid": _show_page("round","bid"+str(model.choices().front()))
				"play": _show_page("round","card"+str(model.legal(model.hands[0])[0]))
				"review": _show_page("round","take")
				"tally": _show_page("round","continue")
		0:
			if model.trick.size()==4:
				_show_page("round","take")
			else:
				_show_page("round","card"+str(model.legal(model.hands[0])[0]))
		1:
			var moves: Array = model.legal()
			_show_page("round","tile"+str(moves[0]) if not moves.is_empty() else "draw")
		2:
			var n: int = model.last[0]
			var hit: bool = model.tickets[0].any(func(r):return n in r) and n not in model.marked
			_show_page("round","num"+str(n) if hit else "next")

func _finish() -> void:
	if settled or model==null or not model.closed:
		return
	settled = true
	progress = mission_round and stage()==kind+1 and not G.coop
	if progress:
		G.stats["noria_hermanos"] = kind+2
	if not G.coop:
		var records: Dictionary = G.stats.get("noria_partidas",{})
		var key: String = KEYS[kind]
		var rec: Array = records.get(key,[0,0])
		rec[0] = int(rec[0])+1
		if model.winner==0:
			rec[1] = int(rec[1])+1
			G.add_pc(1)
		records[key] = rec
		G.stats["noria_partidas"] = records
		for id in G.comunidad.table_neighbours(key):
			G.folk.amistad.encounter(id,true)
		_save()
	_show_page("result","up" if progress else "again")

func _resolve() -> void:
	if stage()!=4 or G.coop:
		return
	G.stats["noria_hermanos"] = 5
	G.add_pc(3,true)
	G.diario.publish("hermanos_noria")
	G.chismes.mission_over("hermanos_noria")
	G._mission_done()
	_save()
	_story(4)

func back() -> void:
	match screen:
		"menu": close()
		"select": _menu()
		"asun": _selector("asun")
		"round":
			if kind==6 and model.stage=="length":
				_return_to_table()
			elif model.closed:
				_finish()
			else:
				_show_page("quit","stay")
		"choose","quit": _refresh()
		"help":
			if previous=="round":
				_refresh()
			elif previous=="select":
				_selector("rules"+str(kind))
			else:
				_menu()
		"result": _return_to_table()
		"talk":
			if page>0:
				page -= 1
				queue_redraw()
			else:
				_menu()
		_: _menu()

func _pocha_action(cmd: String) -> void:
	if cmd in ["short","full"]:
		model.start(cmd=="full")
	elif cmd.begins_with("bid"):
		model.bid(int(cmd.substr(3)))
	elif cmd.begins_with("card"):
		model.play(int(cmd.substr(4)))
	elif cmd=="take":
		model.collect()
		if model.stage=="tally" and G.sintrom!=null:
			G.sintrom.support("pocha")
	elif cmd=="continue":
		model.advance()
	_refresh()

func action(cmd: String) -> void:
	if cmd=="back":
		back()
		return
	if cmd=="help":
		previous = screen
		_show_page("help","back")
		return
	match screen:
		"menu":
			if cmd=="story" and story_here():
				_story(maxi(0,stage()-1))
			elif cmd=="banter" and done() and kind==0:
				_story(5)
			elif cmd=="play":
				if kind==0:
					_selector("game0")
				else:
					_start(false)
			elif cmd=="up":
				close(true)
		"select":
			if cmd=="asun":
				G.comunidad.meet("asuncion")
				remark = 0
				cup_question = G.petanca.available() and G.petanca.stage()==2
				_brothers_view()
				_show_page("asun","chat5" if cup_question else "chat1")
			elif cmd.begins_with("game") or cmd.begins_with("rules"):
				var selected := int(cmd.right(1))
				if selected not in CARD_GAMES:
					return
				kind = selected
				if cmd.begins_with("rules"):
					previous = screen
					_show_page("help","back")
				else:
					_start(false)
		"asun":
			if cmd=="coartada":
				if G.coartadas!=null and G.coartadas.asun_entry():
					close(true)
					G.coartadas.asuncion()
			elif cmd=="chat5" and cup_question:
				remark = 5
				cup_question = false
				G.petanca.advance(3)
				_show_page("asun","back")
			elif cmd in ["chat1","chat2","chat3","chat4"]:
				remark = int(cmd.right(1))
				if remark==3:
					fond = int(G.stats.get("asuncion_fond",0))
					G.stats.asuncion_fond = fond+1
				var next: String = ["","chat4","chat1","chat2","chat3"][remark]
				_show_page("asun","chat5" if next=="chat3" and cup_question else next)
		"talk":
			if cmd=="more":
				_more()
		"judge":
			if cmd=="last":
				_resolve()
			else:
				notice = tl("jgv_raimundo_ni_un_tanto_en")
				queue_redraw()
		"quit":
			if cmd=="stay":
				_refresh()
			elif cmd=="leave":
				_return_to_table()
		"choose":
			if cmd in ["left","right"] and model.play(pending,0 if cmd=="left" else 1):
				_refresh()
		"result":
			if cmd=="again":
				_start(false)
			elif cmd=="up":
				close(true)
			else:
				_return_to_table()
		"round":
			notice = ""
			if cmd=="score":
				_finish()
			elif kind==6:
				_pocha_action(cmd)
			elif kind==5:
				if cmd=="pass" or cmd.begins_with("card"):
					model.play(-1 if cmd=="pass" else int(cmd.substr(4)))
					_refresh()
			elif kind in [0,3,4]:
				if cmd=="swap" and kind!=0 and model.taker==0:
					model.exchange()
				elif cmd=="take":
					model.collect()
				elif cmd.begins_with("card"):
					model.play(int(cmd.substr(4)))
				_refresh()
			elif kind==1:
				if cmd=="draw":
					model.play(-1)
				elif cmd.begins_with("tile"):
					pending = int(cmd.substr(4))
					var sides: Array = model.ends(pending)
					if sides.size()==2:
						_show_page("choose","left")
						return
					if not sides.is_empty():
						model.play(pending,sides[0])
				_refresh()
			else:
				if cmd=="next":
					model.advance()
				elif cmd.begins_with("num"):
					if not model.mark(int(cmd.substr(3))):
						notice = tl("jg_esa_bola_todavia_no_ha")
				_refresh()

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT:
				back()
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				action(cmd)
				return
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		back()
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		if hits.has(cursor):
			action(cursor)
	else:
		for key in ["left","right","up","down"]:
			if e.is_action_pressed("m_"+key,true):
				_move(key)
				return

func _move(key: String) -> void:
	if not hits.has(cursor):
		return
	var dir: Vector2 = {"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN}[key]
	var best := INF
	var choice := cursor
	for cmd in hits:
		var delta: Vector2 = hits[cmd].get_center()-hits[cursor].get_center()
		var front := delta.dot(dir)
		var across := absf(delta.cross(dir))
		if front>1 and front+across*2.7<best:
			best = front+across*2.7
			choice = cmd
	cursor = choice
	queue_redraw()

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	hits.clear()
	draw_set_transform_matrix(board())
	var wall := board().affine_inverse()*Rect2(Vector2.ZERO,size)
	match screen:
		"menu":
			var rec: Array = G.stats.get("noria_partidas",{}).get(KEYS[kind],[0,0])
			lobby(wall,story_here(),stage(),objective() if not G.coop else "",rec)
		"select": card_menu(wall,G.stats.get("noria_partidas",{}))
		"asun":
			chat(wall)
			if G.coartadas!=null and G.coartadas.asun_entry():
				_btn("coartada",Loc.t("co_asun_menu"),Rect2(800,369,366,55),21)
		"talk": dialogue(wall,chapter,page,lines())
		"judge": judge(wall)
		"result":
			if kind>=3:
				card_result(wall,G.pc_on() and not G.coop)
			else:
				results(wall,objective() if progress else "",G.pc_on() and not G.coop)
		"help": guide(wall)
		"quit","choose","round":
			felt(wall)
			match kind:
				0: cards()
				1: dominoes()
				2: bingo()
				3,4: brisca()
				5: cinquillo()
				6: pocha()
			if screen!="round":
				hits.clear()
				popup(wall)
	if save_failed:
		_label(tl("jg_no_se_pudo_guardar_en"),Rect2(350,675,580,40),22,RED)
