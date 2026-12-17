extends RefCounted

const Tute = preload("res://scripts/tute.gd")
const Domino = preload("res://scripts/domino.gd")
const Bingo = preload("res://scripts/bingo.gd")

func _engines(t) -> void:
	var a = Tute.new()
	a.trump = 2
	a.trick = [5]
	t._check(a.legal([1,7,29])==[7] and a.legal([1,29])==[1],"follow and beat before trumping")
	a.trick = [5,26]
	t._check(a.legal([17,28,21])==[28] and a.legal([17,21]).size()==2,"overtrump and discard")
	a.hands = [[6,7,16,17],[],[],[]]
	a.trump = 0
	a.score = [0,0]
	a.trick = [9,0,1,2]
	a.lead = 0
	a._score_trick()
	a._score_trick()
	a._score_trick()
	t._check(a.called==[0,1] and a.score==[93,0],"forty first, then twenty, never twice")
	a.hands[0] = [7,17,27,37]
	a._score_trick()
	t._check(a.tute==7 and a.winner==0 and a.closed,"four kings")
	var b = Domino.new()
	b.chain = [15,53]
	b.turn = 0
	b.closed = false
	b.hands = [[13,46],[55],[44]]
	b.pool = []
	t._check(b.ends(13)==[0,1] and not b.play(46,1),"two ends, illegal tile rejected")
	b.play(13,0)
	b.play(-1) # the last pass is the human player's
	t._check(b.chain==[31,15,53] and b.closed and b.winner==2,"turn tile and count blocked hand")
	var tok := true
	var dok := true
	var bok := true
	for run in 80:
		var u = Tute.new()
		var total := 130
		for i in 10:
			if u.closed:
				break
			var h: Array = u.hands[0]
			tok = tok and not u.play(-1) and u.play(u.legal(h).pick_random()) and u.trick.size()==4
			for song in u.songs:
				total += song[2]
			u.collect()
		tok = tok and u.closed and (u.tute!=-1 or (u.score[0]+u.score[1]==total and u.hands[0].is_empty()))
		var d = Domino.new()
		for i in 40:
			if d.closed:
				break
			var valid: Array = d.legal()
			if valid.is_empty():
				d.play(-1)
			else:
				var tile: int = valid.pick_random()
				d.play(tile,d.ends(tile).pick_random())
		dok = dok and d.closed and d.chain.size()+d.hands[0].size()+d.hands[1].size()+d.hands[2].size()+d.pool.size()==28
		for i in range(1,d.chain.size()):
			dok = dok and d.chain[i-1]%10==d.chain[i]/10
		var m = Bingo.new()
		for card in m.tickets:
			var columns := [0,0,0,0,0,0,0,0,0]
			for row in card:
				var prev := -1
				bok = bok and row.size()==5
				for n in row:
					var col := mini(8,n/10)
					bok = bok and col>prev and n>columns[col] and n<=90
					columns[col] = n
					prev = col
			bok = bok and not columns.has(0)
		bok = bok and not m.mark(100)
		for i in 91:
			m.mark(m.last[0])
			if m.closed:
				break
			m.advance()
		bok = bok and m.closed and m.line>=0 and m.count_on(m.winner)==15 and m.drawn.size()==90-m.bag.size()
	t._check(tok,"80 deals of tute with bonus and final ten")
	t._check(dok,"80 complete domino chains and conservation of all tiles")
	t._check(bok,"80 draws, ordered 90-ball tickets, lines and full houses")

func _press(ui,cmd: String,touch := false) -> void:
	var p: Vector2 = ui.get_global_transform()*(ui.board()*ui.hits[cmd].get_center())
	if touch:
		var e := InputEventScreenTouch.new()
		e.pressed = true
		e.position = p
		ui.input(e)
	else:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = p
		ui.input(e)

func _autoplay(ui) -> void:
	for i in 120:
		if ui.screen=="result":
			return
		ui.action(ui.cursor)

func _sit(g,d,k: int) -> void:
	g.player.p = d.empty[[0,1,3][k]]+Vector2(0.73,0)
	g.player.sync()
	g.sit_down(g._rest_near())
	g._input_lock = 0
	g.interact()

# Pose the two regulars for the paper between hands, then restore their seats.
func _press_photo(g,d) -> void:
	var p: Vector2 = d.CARDS
	var left: Transform3D = d.guests[0].transform
	var right: Transform3D = d.guests[2].transform
	for guest in d.guests:
		if guest.get_meta("vecino") not in [0,2]:
			guest.hide()
	d.guests[0].rotation.y = PI-1.08
	d.guests[2].rotation.y = 1.08
	await preload("res://scripts/foto_prensa.gd").shoot(g,d.to_global(Vector3(p.x+2.6,1.64,p.y)),d.to_global(Vector3(p.x,1.13,p.y)),42,"noria_prensa")
	d.guests[0].transform = left
	d.guests[2].transform = right
	for guest in d.guests:
		guest.show()

func run(t,g,shots: bool) -> void:
	_engines(t)
	g.save_prefix = "user://selftest_hermanos_noria_"
	g.slot = 0
	g.chavisca = false
	g.weekday = 1
	g.stats.erase("noria_hermanos")
	g.stats.erase("noria_partidas")
	g.stats["pc_on"] = true
	g.set_time(17)
	var d = g.world.centro_dia.dentro
	var ui = g.sobremesa
	g.player.p = g.entradas.spot(d,false)
	g.player.sync()
	g._door_cool = 0
	await t._frames(7)
	g.entradas.tick(1.0)
	g.entradas.enter()
	await t._frames(32)
	t._check(g.inside_of==d and ui.stage()==0,"start in the day centre")
	var entry: Dictionary = g.registro().una("hermanos_noria")
	t._check(g.registro().estado(entry)=="abierta","available in Agenda")
	for k in 3:
		_sit(g,d,k)
		await t._frames(6)
		t._check(ui.visible and ui.kind==k and ui.screen=="menu" and ui.hits.has("story"),"correct table "+str(k))
		if not ui.hits.has("story"):
			return
		if k==0:
			await t._shot("noria_menu")
			_press(ui,"help")
			await t._frames(4)
			t._check(ui.screen=="help","mouse rules")
			await t._shot("noria_reglas")
			ui.back()
			await t._frames(4)
			_press(ui,"play",true)
			t._check(ui.screen=="round" and not ui.mission_round,"touch free play")
			ui.back()
			ui.action("stay")
			t._check(ui.screen=="round","cancel resignation")
			ui.back()
			ui.action("leave")
			t._check(ui.stage()==0 and ui.screen=="menu","abandon does not advance case")
			await t._frames(3)
		_press(ui,"story",true)
		await t._frames(3)
		t._check(ui.screen=="talk" and ui.chapter==k,"brothers at stage "+str(k))
		if k==0 and shots and OS.get_cmdline_user_args().has("--prensa"):
			await _press_photo(g,d)
		await t._shot(["noria_charla","noria_cooperativa","noria_tierras"][k])
		if k==0:
			var e := InputEventJoypadButton.new()
			e.button_index = JOY_BUTTON_A
			e.pressed = true
			ui.input(e)
			t._check(ui.page==1,"controller advances one exchange")
			ui.action("more")
			await t._shot("noria_feria")
			var key := InputEventKey.new()
			key.physical_keycode = KEY_E
			key.pressed = true
			ui.input(key)
			t._check(ui.page==3,"keyboard advances one exchange")
		for i in 8:
			if ui.screen!="talk":
				break
			ui.action("more")
		await t._frames(4)
		t._check(ui.screen=="round" and ui.mission_round,"play for evidence "+str(k))
		if k==1:
			for i in 4:
				if ui.screen!="round" or ui.model.closed:
					break
				ui.action(ui.cursor)
				if ui.screen=="choose":
					ui.action("left")
			await t._frames(4)
		await t._shot(["noria_tute","noria_domino","noria_bingo"][k])
		if k==0:
			ui.action(ui.cursor)
			await t._shot("noria_baza")
		_autoplay(ui)
		t._check(ui.stage()==k+2 and ui.screen=="result","round advances once even on loss "+str(k))
		var save = g._load_slot(0)
		t._check(save!=null and int(save.stats.get("noria_hermanos",0))==k+2,"checkpoint "+str(k))
		t._check(g.registro().linea(entry)[1]==ui.objective(),"Agenda updates "+str(k))
		var pc: int = g.pc
		ui._finish()
		t._check(pc==g.pc and ui.stage()==k+2,"no duplicate reward")
		if k==2:
			await t._shot("noria_resultado")
		ui.action("up")
		t._check(g.sitting.is_empty() and not ui.visible and g.phase=="free","stand and close")
	_sit(g,d,0)
	ui.action("story")
	ui.action("more")
	ui.action("more")
	t._check(ui.screen=="judge","consult scorebook")
	ui.action("zero")
	t._check(ui.stage()==4 and ui.notice!="","wrong answer retries")
	await t._shot("noria_libreta")
	var score: int = g.pc
	var day: int = g.day_n
	t._check(_editions(g).is_empty(),"No news for incomplete games or a wrong verdict")
	t.get_tree().process_frame.disconnect(t._read_news)
	ui.action("last")
	ui._resolve()
	t._check(ui.done() and g.pc==score+3 and g.registro().estado(entry)=="hecha","three civic points only once")
	var saved = g._load_slot(0)
	t._check(int(saved.stats.noria_hermanos)==5,"resolution saved")
	t._check(saved.stats.get("hemeroteca",[]).any(func(item): return item.id=="hermanos_noria" and int(item.day)==day),"Verdict and dated issue saved together")
	await t._frames(6)
	t._check(g.diario.front==null and _editions(g).size()==1,"The newspaper waits for the last conversation")
	await t._shot("noria_final")
	for i in 3:
		ui.action("more")
	t._check(not ui.story_here() and ui.screen=="menu","free games after ending")
	await t._frames(12)
	t._check(g.diario.front!=null and not g.diario.front.small and not g.diario.reading,"A full edition opens after the last exchange")
	if g.diario.front!=null:
		_check_photo(t,g.diario.front)
		await t._shot("noria_portada")
		g.diario.front.dismissed.emit()
	t.get_tree().process_frame.connect(t._read_news)
	t._check(ui.visible and ui.screen=="menu" and g.phase=="sobremesa","Dismissing the news returns to the table")
	ui.action("banter")
	t._check(ui.screen=="talk" and ui.chapter==5 and ui.lines().size()==1,"brothers still bicker after the case")
	ui.action("more")
	ui.action("play")
	_autoplay(ui)
	t._check(ui.done() and int(g.stats.noria_partidas.tute[0])==2,"replay separate from story")
	ui.close(true)
	g._use_door(false,d)
	t._check(_editions(g).size()==1,"No duplicate issue from banter or free play")
	g._continue(0)
	await t._frames(14)
	if shots:
		# Let any arrival notice expire before pausing on the newspaper index.
		for i in 12:
			if not g.hud.toast_slot.visible:
				break
			await t._frames(15)
	g._open_pause()
	g._goto("com_diario")
	var archive = g.menu.libreta
	var pages: Array = archive.rows.filter(func(row): return row.get("issue",{}).get("id")=="hermanos_noria")
	t._check(pages.size()==1 and int(pages[0].issue.day)==day and g.diario.front==null,"Reload restores the dated issue in the archive")
	if pages.size()==1:
		archive._select(archive.rows.find(pages[0]))
		t._check(archive.scene!=null and not pages[0].headline.is_empty(),"Archive lists the brothers with their photo")
		await t._shot("noria_agenda")
		var before: int = g.pc
		archive._action()
		t._check(g.diario.reading and g.diario.front!=null and not g.diario.front.small,"Archive opens the full edition")
		if g.diario.front!=null:
			_check_photo(t,g.diario.front)
			await t._shot("noria_hemeroteca")
			g.diario.close()
		t._check(g.pc==before and _editions(g).size()==1,"Reopening the paper grants no reward or repeat edition")
	g._close_pause()

func _editions(g) -> Array:
	return g.diario.issues().filter(func(entry): return entry.id=="hermanos_noria")

func _check_photo(t,paper) -> void:
	t._check(paper.find_children("*","TextureRect",true,false).any(func(pic): return pic.texture!=null and pic.texture.resource_path=="res://assets/diario/del_alamo.png"),"Del Álamo brothers at the tute table")
