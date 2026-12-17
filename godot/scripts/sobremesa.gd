extends "res://scripts/tapete.gd"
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
	return Loc.t(["mesa_tute","mesa_domino","mesa_bingo"][table()])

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

func _menu() -> void:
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
	chapter = index
	_brothers_view()
	if index==5:
		last_row = (last_row+1)%Story.AGAIN.size()
	page = 0
	notice = ""
	_show_page("talk","more")

func lines() -> Array:
	if chapter==5:
		return [(Story.AGAIN if Loc.lang=="es" else Story.AGAIN_EN)[last_row]]
	return (Story.PAGES if Loc.lang=="es" else Story.EN)[chapter]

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
	mission_round = story
	progress = false
	settled = false
	notice = ""
	match kind:
		0: model = Tute.new()
		1: model = Domino.new()
		2: model = Bingo.new()
	_refresh()

func _refresh() -> void:
	if model.closed:
		if kind==0 and model.trick.size()==4:
			_show_page("round","score")
		else:
			_finish()
		return
	match kind:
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
		var key: String = ["tute","domino","bingo"][kind]
		var rec: Array = records.get(key,[0,0])
		rec[0] = int(rec[0])+1
		if model.winner==0:
			rec[1] = int(rec[1])+1
			G.add_pc(1)
		records[key] = rec
		G.stats["noria_partidas"] = records
		_save()
	_show_page("result","up" if progress else "again")

func _resolve() -> void:
	if stage()!=4 or G.coop:
		return
	G.stats["noria_hermanos"] = 5
	G.add_pc(3,true)
	G.diario.publish("hermanos_noria")
	G._mission_done()
	_save()
	_story(4)

func back() -> void:
	match screen:
		"menu": close()
		"round":
			if model.closed:
				_finish()
			else:
				_show_page("quit","stay")
		"choose","quit": _refresh()
		"help":
			if previous=="round":
				_refresh()
			else:
				_menu()
		"result": _menu()
		"talk":
			if page>0:
				page -= 1
				queue_redraw()
			else:
				_menu()
		_: _menu()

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
				_start(false)
			elif cmd=="up":
				close(true)
		"talk":
			if cmd=="more":
				_more()
		"judge":
			if cmd=="last":
				_resolve()
			else:
				notice = tr2("Raimundo  ·  «Ni un tanto en las cartas. ¿Qué baza era?»","Raimundo  ·  “No points on the cards. Which trick was it?”")
				queue_redraw()
		"quit":
			if cmd=="stay":
				_refresh()
			elif cmd=="leave":
				_menu()
		"choose":
			if cmd in ["left","right"] and model.play(pending,0 if cmd=="left" else 1):
				_refresh()
		"result":
			if cmd=="again":
				_start(false)
			elif cmd=="up":
				close(true)
			else:
				_menu()
		"round":
			notice = ""
			if cmd=="score":
				_finish()
			elif kind==0:
				if cmd=="take":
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
						notice = tr2("Esa bola todavía no ha salido.","That ball hasn’t been called yet.")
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
			var rec: Array = G.stats.get("noria_partidas",{}).get(["tute","domino","bingo"][kind],[0,0])
			lobby(wall,story_here(),stage(),objective() if not G.coop else "",rec)
		"talk": dialogue(wall,chapter,page,lines())
		"judge": judge(wall)
		"result": results(wall,objective() if progress else "",G.pc_on() and not G.coop)
		"help": guide(wall)
		"quit","choose","round":
			felt(wall)
			match kind:
				0: cards()
				1: dominoes()
				2: bingo()
			if screen!="round":
				hits.clear()
				popup(wall)
	if save_failed:
		_label(tr2("No se pudo guardar en disco.","Could not save to disk."),Rect2(350,675,580,40),22,RED)
