extends RefCounted

const Tute = preload("res://scripts/tute.gd")
const Domino = preload("res://scripts/domino.gd")
const Bingo = preload("res://scripts/bingo.gd")

const Brisca = preload("res://scripts/brisca.gd")
const Cinquillo = preload("res://scripts/cinquillo.gd")
const Pocha = preload("res://scripts/pocha.gd")

func _card_engines(t) -> void:
	var b := Brisca.new()
	b.stock = [9,20]
	b.trump = 0
	b.taker = 0
	b.hands = [[4,0],[21,22]]
	b.trick = [31,32]
	t._check(b.offer()==4 and b.exchange() and b.stock[0]==4 and b.hands[0].has(9) and not b.exchange(),"Swap seven for high trump once")
	b.exchanged = false
	t._check(b.offer()==0 and b.exchange() and b.stock[0]==0,"Swap two for low trump")
	b.collect()
	t._check(b.hands[0].has(20) and b.hands[1].has(0) and b.stock.is_empty(),"Winner draws first and other player takes exposed trump last")
	var c := Cinquillo.new()
	c.turn = 0
	c.played = 0
	c.hands[0] = [2,12,4,5,8,7]
	c.rows = [[],[],[],[]]
	t._check(c.legal()==[2] and not c.play(-1) and not c.play(12),"Only five of coins opens")
	c.played = 3
	c.rows[0] = [4,5,6]
	t._check(c.legal().has(5) and c.legal().has(12) and not c.legal().has(7),"Jack after seven, new five, no gaps")
	var p := Pocha.new()
	p.start(false)
	p.dealer = 0
	p.lead = 1
	p.bids = [-1,0,1,0]
	t._check(p.choices()==[1] and not p.bid(0) and not p.bid(2),"Dealer cannot balance bids or bid over the hand")
	t._check(p.bid(1) and not p.bid(1) and p.bids==[1,0,1,0],"A bid can only be made once")
	t._check(Pocha.points(0,0)==10 and Pocha.points(3,3)==25 and Pocha.points(2,0)==-10 and Pocha.points(0,2)==-10,"Contracts, zero and misses in both directions")
	p.trump = 2
	p.trick = [5,23]
	t._check(p.legal([1,29])==[1] and p.legal([14,21,29])==[29] and p.legal([14,21]).size()==2,"Follow suit before trumping, overtrump when possible")
	p.score = [15,25,25,5]
	p.stage = "tally"
	p.hand_no = p.schedule.size()-1
	p.advance()
	t._check(p.closed and p.winner==-1,"Shared top score is a draw")
	var valid := [true,true,true,true]
	for test in 100:
		for variant in 2:
			b = Brisca.new(variant==1)
			for i in 40/b.seats:
				if b.closed:
					break
				valid[variant] = valid[variant] and b.play(b.hands[0].pick_random()) and b.trick.size()==b.seats
				if b.taker==0 and b.offer()!=-1:
					b.exchange()
				b.collect()
			valid[variant] = valid[variant] and b.closed and b.score[0]+b.score[1]==120 and b.round_n==40/b.seats and b.stock.is_empty() and b.hands.all(func(h):return h.is_empty())
		c = Cinquillo.new()
		for i in 100:
			if c.closed:
				break
			var legal := c.legal()
			c.play(-1 if legal.is_empty() else legal.pick_random())
		valid[2] = valid[2] and c.closed and c.hands[c.winner].is_empty()
		for row in c.rows:
			if not row.is_empty():
				valid[2] = valid[2] and row.has(4) and row.max()-row.min()+1==row.size()
		valid[3] = _pocha_game(test%2==1) and valid[3]
	for i in 4:
		t._check(valid[i],"100 complete deals · "+["Brisca","Pairs","Cinquillo","Pocha"][i])

func _pocha_game(full: bool) -> bool:
	var p := Pocha.new()
	p.start(full)
	var first := p.dealer
	var totals := [0,0,0,0]
	for k in p.schedule.size():
		if p.stage!="bid" or p.dealer!=(first+k)%4 or p.count!=p.schedule[k]:
			return false
		var dealt := []
		for hand in p.hands:
			for card in hand:
				if card in dealt:
					return false
				dealt.append(card)
		if dealt.size()!=p.count*4 or ((p.face in dealt)!=(p.count==10)) or (p.count==10 and p.face not in p.hands[p.dealer]):
			return false
		if not p.bid(p.choices().pick_random()) or p.bids.min()<0 or p.bids.max()>p.count or p.bids.reduce(func(a,b):return a+b)==p.count:
			return false
		for i in p.count:
			if p.stage!="play" or not p.play(p.legal(p.hands[0]).pick_random()) or p.stage!="review" or p.trick.size()!=4:
				return false
			var who := p.taker
			p.collect()
			if p.lead!=who:
				return false
		if p.stage!="tally" or p.won.reduce(func(a,b):return a+b)!=p.count:
			return false
		for i in 4:
			totals[i] += Pocha.points(p.bids[i],p.won[i])
		if totals!=p.score:
			return false
		p.advance()
	return p.closed and p.winner==(totals.find(totals.max()) if totals.count(totals.max())==1 else -1)

func _engines(t) -> void:
	_card_engines(t)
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

func _free_cards(t,g,ui,d) -> void:
	t._check(ui.screen=="select" and d.asun_at_cards and d.guests[5].name=="Asuncion","Asunción joins the card table")
	await t._shot("noria_baraja")
	if not ui.hits.has("asun"):
		t._check(false,"Talk to Asunción offered")
		return
	_press(ui,"asun",true)
	await t._frames(3)
	t._check(g.comunidad.met("asuncion") and ui.screen=="asun" and ui.remark==0 and not ui.hits.has("chat3"),"Meet Asunción at the card table")
	await t._shot("noria_asuncion")
	for i in [1,4,3,2]:
		t._check(ui.cursor=="chat"+str(i) and ui.hits.has(ui.cursor),"Available question "+str(i))
		ui.action(ui.cursor)
		await t._frames(3)
		t._check(ui.remark==i,"Asunción reply "+str(i))
		if i==1:
			await t._shot("noria_felipe")
	var first_fond: int = ui.fond
	ui.action("chat1")
	await t._frames(3)
	ui.action("chat3")
	await t._frames(3)
	t._check(Loc.t("asuncion_charla").size()==6 and ui.remark==3 and ui.fond==first_fond+1,"Asked twice whether she loves him, Asunción has two answers")
	await t._shot("noria_cenutrio")
	ui.back()
	for k in [3,4,5,6]:
		var tag: String = ui.KEYS[k]
		var start_pc: int = g.pc
		ui.action("rules"+str(k))
		await t._frames(2)
		t._check(ui.screen=="help" and ui.kind==k,"Rules for "+tag)
		await t._shot("noria_reglas_"+tag)
		ui.back()
		await t._frames(3)
		_press(ui,"game"+str(k),k%2==0)
		await t._frames(2)
		t._check(ui.screen=="round" and ui.kind==k and not ui.mission_round,"Start "+tag)
		ui.action("help")
		ui.back()
		if k in [3,4]:
			ui.action(ui.cursor)
		if k==5:
			for i in 3:
				ui.action(ui.cursor)
		if k==6:
			await t._frames(3)
			await t._shot("noria_duracion")
			_press(ui,"short",true)
			await t._frames(3)
			t._check(ui.model.stage=="bid" and ui.model.count==1,"Touch opens quick pocha")
			_press(ui,ui.cursor)
			t._check(ui.model.stage=="play","Mouse confirms legal bid")
			ui.action(ui.cursor)
			ui.action("take")
			t._check(ui.model.stage=="tally" and ui.model.change.size()==4,"Tally visible before next deal")
			ui.action("continue")
			for i in 2:
				ui.action(ui.cursor)
				for j in ui.model.count:
					ui.action(ui.cursor)
					ui.action("take")
				ui.action("continue")
			await t._shot("noria_pedir")
			ui.action(ui.cursor)
			ui.action(ui.cursor)
			t._check(ui.model.stage=="review" and ui.model.count==4,"Four-card trick on the table")
			ui.action("help")
			ui.back()
			t._check(ui.cursor=="take","Help preserves trick")
		await t._shot("noria_"+tag)
		if k==6:
			for j in 8:
				if ui.model.stage=="tally":
					break
				ui.action(ui.cursor)
			await t._shot("noria_tanteo")
		for i in 130:
			if ui.screen=="result":
				break
			ui.action(ui.cursor)
		if ui.screen!="result":
			t._check(false,"Complete "+tag)
			return
		var won := int(ui.model.winner==0)
		ui._finish()
		t._check(ui.stage()==0 and g.pc==start_pc+won and g.stats.noria_partidas[tag]==[1,won] and _editions(g).is_empty(),"Independent round and reward for "+tag)
		var saved = g._load_slot(0)
		var record: Array = saved.stats.noria_partidas.get(tag,[])
		t._check(record.size()==2 and record[0]==1 and record[1]==won and saved.pc==g.pc,"Stored "+tag+" "+str(record))
		if k==6:
			await t._shot("noria_recuento")
		ui.action("menu")
		t._check(ui.screen=="select","Back to card selection")
	var money: int = g.pc
	g.coop = true
	ui.action("game3")
	_autoplay(ui)
	g.coop = false
	t._check(ui.screen=="result" and g.pc==money and g.stats.noria_partidas.brisca[0]==1,"Co-op practice has no reward or record")
	ui.action("menu")
	await t._frames(4)

func run(t,g,shots: bool) -> void:
	_engines(t)
	g.save_prefix = "user://selftest_hermanos_noria_"
	g.slot = 0
	g.chavisca = false
	g.weekday = 1
	g.stats.erase("noria_hermanos")
	g.stats["noria_partidas"] = {"escoba":[7,3]}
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
			await t._frames(4)
			await _free_cards(t,g,ui,d)
			_press(ui,"game0",true)
			t._check(ui.screen=="round" and not ui.mission_round,"touch free play")
			ui.back()
			ui.action("stay")
			t._check(ui.screen=="round","cancel resignation")
			ui.back()
			ui.action("leave")
			ui.back()
			t._check(not d.asun_at_cards,"Lola returns for the investigation")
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
	t._check(g.comunidad.met("facundo") and g.comunidad.met("raimundo") and g.comunidad.met("lola_tute"),"Tute partners in the Agenda")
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
	ui.action("game0")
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
	t._check(ui.KEYS.all(func(id):return g.stats.noria_partidas.has(id)),"Seven current game records after reload")
	t._check(g.stats.noria_partidas.escoba[0]==7 and g.stats.noria_partidas.escoba[1]==3 and g.stats.noria_partidas.pocha[0]==1,"Legacy results preserved separately")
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
