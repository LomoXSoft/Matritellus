extends RefCounted
## --rosco: chapter 20 from the tape to the Paca, without the walking.

const Cards = preload("res://scripts/fichas_rosco.gd")

func _deals(t) -> void:
	var stats := {}
	var last := {}
	var seen := {}
	var unique := true
	var stable := true
	var classic := true
	for game in 12:
		Cards.prepare(stats,game==0)
		var loaded: Dictionary = JSON.parse_string(JSON.stringify(stats))
		Cards.prepare(loaded,game==0)
		if game%3==0: seen.clear()
		for letter in Cards.LETTERS:
			var pile: Dictionary = stats.ro_fichas[letter]
			var key: String = pile.stack[0]
			stable = stable and loaded.ro_fichas[letter]==pile and loaded.ro_fichas[letter].order.find("1")>=0
			if game==0: classic = classic and key=="ro_q_"+letter
			unique = unique and not seen.has(key) and key!=last.get(letter,"")
			seen[key] = true
			last[letter] = key
		Cards.advance(stats)
	t._check(classic and unique and seen.size()==72,"Four packs of 72, no repeated cards within a pack or at its boundary")
	t._check(stable,"Saved question and options survive a reload, including after a refill")
	var legacy := {}
	Cards.prepare(legacy,false)
	t._check(Cards.LETTERS.all(func(l): return legacy.ro_fichas[l].stack.size()==2 and not ("ro_q_"+l) in legacy.ro_fichas[l].stack),"Old post-story saves start on fresh cards")
	t._check(Cards.starts("¡Vis con Dios!","v") and Cards.starts("ñaque","nn") and not Cards.starts("lañaor","nn") and not Cards.starts("¡Vaya cuajo!","y"),"Con la / Contiene la follows the actual word")

func skip(g) -> void:
	for i in 60:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

## the cards of what is being told now, to its last (what comes after it is left on the screen)
func told(tape) -> void:
	if tape.cards.is_empty(): return
	var key: String = tape.cards[0][3]
	for i in 40:
		if tape.cards.is_empty() or tape.cards[0][3]!=key: return
		tape._next()

## wound on to the cap, the marks counted
func wind(t,tape) -> int:
	var marks := 0
	tape.wind = 1
	for i in 4000:
		if not tape.cards.is_empty() or not tape.visible or tape.t>=tape.cap: break
		var was: float = tape.slow
		tape.tick(0.1)
		if tape.slow>was: marks += 1
	tape.wind = 0
	return marks

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_rosco_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.fondo_casa.ocio_quiet = true
	g.eventos.set_paused(true)
	var q = g.rosco
	var tape = q.screen
	var ui = q.panel
	_deals(t)
	var language := Loc.code()
	for lang in Loc.LANGS:
		Loc.lang = lang
		var ok: bool = Loc.t("ro_r_ask").size()==5 and Loc.t("ro_r_go").size()==4 and Loc.t("ro_menu").size()==4 and Loc.t("ro_keys").split(" · ").size()==3
		for entry in ["count","t","p","f","miss","pass","full","low","defend","near","cabeza","firma","serijo","golismero"]:
			var key: String = "ro_tv_"+entry
			ok = ok and Loc.t(key) is Array and Loc.t(key).size()==Loc.TX[key].es.size()
		var words := {}
		for letter in Cards.LETTERS:
			for key in Cards.keys(letter):
				var a = Loc.t(key)
				ok = ok and a is Array and a.size()==4 and a[1]!=a[2] and a[1]!=a[3] and a[2]!=a[3]
				if not ok: break
				ok = a[0]==Loc.TX[key].es[0] and not words.has(a[0]) and String(a[0]).to_upper().contains("Ñ" if letter=="nn" else letter.to_upper())
				words[a[0]] = true
		ok = ok and words.size()==72
		t._check(ok and Loc.t("ro_con").contains("%s") and Loc.t("ro_mal").contains("%s"),"Texts and the village words as they are · "+lang)
	Loc.lang = language
	t._check(not q.available() and q.tapes().is_empty(),"Locked before the 19")
	g._dev_side("rosco")
	await t._frames(12)
	t._check(q.available() and q.stage()=="cinta1" and q.active(),"Open with the 19 done, no call")
	t._check(not q.watch("cinta_entrada") and not tape.visible,"Not in the street")
	if not q.at_home(): g._use_door(true,g.casa)
	await t._frames(20)
	t._check(q.at_home() and q.visit()[1]==null,"At home: no arrow")
	# the tape, first time
	t._check(q.watch("cinta_entrada") and tape.visible and g.phase=="rosco" and tape.cards.size()==3,"The tape opens")
	await t._frames(6)
	await t._shot("rosco_cinta")
	told(tape)
	await t._frames(4)
	await t._shot("rosco_visor")
	wind(t,tape)
	t._check(tape.t==tape.U and tape.cards.size()==2,"Wound on to the thud")
	await t._shot("rosco_golpe")
	told(tape)
	t._check(tape.visible and tape.cards.size()==3,"Nothing more to see")
	told(tape)
	t._check(not tape.visible and q.stage()=="radio" and g.phase!="rosco" and not is_instance_valid(tape.set_node),"Put away: ask at Radio Patio")
	t._check(q.tapes()[0].desc==Loc.t("ro_cinta_desc1"),"The tape's description changes")
	# Radio Patio
	var ar = g.archivo
	g.set_time(17.0)
	g._use_door(false,g.casa)
	await t._frames(10)
	g._use_door(true,g.world.juventud.dentro)
	await t._frames(24)
	g.player.p = g.inside_of.ORIGIN+ar.MIC+Vector2(0,-1.2)
	g.player.sync()
	ar.tick(0.01)
	var usual: Transform3D = ar.scene.cast.justi.transform
	var marker = g.entradas.mark_of(g.inside_of,true)
	t._check(ar.here()=="radio","At the microphone")
	g.interact()
	skip(g)
	t._check(g._ask!=null and g._ask.options.size()==2,"The Justi asks what you want")
	if g._ask!=null: g._ask_pick(1)
	skip(g)
	t._check(g._ask!=null and g.stats.get("ro_oido",false),"Her deal, heard once")
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.page=="rosco" and g.phase=="rosco","The rosco")
	var live = ui.live
	t._check(not g.inside_of.table_props.visible and (marker==null or not marker.visible),"Tables and exit marker folded away on air")
	t._check(live.dots.size()==24 and live.chair.is_visible_in_tree() and live.actor.look_data==g.player.look,"A chair, the player's outfit and 24 bulbs")
	await t._frames(4)
	await t._shot("rosco_silla")
	ui.tick(1.38)
	await t._shot("rosco_cabecera")
	ui.tick(1.55)
	t._check(not live.opening and live.active==0 and ui.answer<0,"The opening leads to the A")
	await t._shot("rosco_rosco")
	var steps := 0
	var passed := false
	var passed_c := []
	while ui.page in ["rosco","x"] and steps<200:
		steps += 1
		if ui.at==0 and ui.answer>=0:
			t._check(live.faces[0].albedo_color==live.LENSES[2] and ui.left()==23,"A wrong answer turns red immediately")
			await t._shot("rosco_fallo")
		if ui.at==1 and ui.answer>=0:
			t._check(live.faces[1].albedo_color==live.LENSES[1],"A right answer turns green immediately")
			await t._frames(3)
			await t._shot("rosco_respuesta")
		if ui.at==19 and ui.answer>=0:
			ui.tick(0.61)
			t._check(live.on_air() and live.speaker=="maruja","Maruja tells the story after the T")
			ui.tick(4.64)
			t._check(live.speaker=="wences","Wences asks")
			ui.tick(2.1)
			t._check(live.speaker=="maruja" and live.speech==Loc.t("ro_tv_t")[2],"The punchline")
			await t._shot("rosco_matrimonio")
		if ui.at==20 and ui.answer<0:
			t._check(live.quiet>0 and live.shot=="pause","First U: a silent look across the desk")
			await t._shot("rosco_mirada")
			ui.action(0)
			t._check(ui.answer<0 and live.quiet<=0,"Skipping the pause does not answer the U")
		if ui.page=="x":
			t._check(live.speaker=="justi" and live.speech==Loc.t("ro_x")[0],"The X still belongs to Justi")
			await t._frames(3)
			await t._shot("rosco_x")
		if ui.page=="x" or ui.answer>=0: ui.action(0)
		elif not passed and ui.at==2:
			passed = true
			passed_c = ui.choices.duplicate()
			if DisplayServer.get_name()=="headless":
				ui.action(3)
			else:
				await t._frames(3)
				var pass_tap := InputEventScreenTouch.new()
				pass_tap.pressed = true
				pass_tap.position = ui.get_global_transform()*ui.board()*Vector2(1030,667)
				ui.input(pass_tap)
			t._check(ui.state[2]==3 and live.faces[2].albedo_color==live.LENSES[3] and ui.left()==22,"Passing leaves an amber C for the next lap")
		else:
			if ui.lap==2: t._check(ui.card=="ro_q_c" and ui.choices==passed_c,"Paso keeps the word and answer order")
			ui.action(ui.correct if ui.at%3 else (ui.correct+1)%3)
	t._check(ui.page=="result" and ui.x_said and ui.lap==2 and not 0 in ui.state and not 3 in ui.state,"Twenty-four letters, the X skipped, the passed one back")
	t._check(ui.score==16 and not ui.paid,"Sixteen right: no prize")
	await t._frames(3)
	await t._shot("rosco_resultado")
	ui.action(0)
	skip(g)
	await t._frames(2)
	t._check(not is_instance_valid(live) and ui.live==null and ar.scene.cast.justi.transform.is_equal_approx(usual),"The set and original presenter positions are restored")
	t._check(q.stage()=="programa" and q.tapes().size()==2 and ar.previous.is_empty(),"She lends the programme whatever the score")
	# again, all right: the day's prize
	var money: int = g.money
	g.stats.erase("ar_prize")
	g.interact()
	t._check(ui.visible and ui.page=="menu","The microphone's menu now")
	await t._frames(3)
	await t._shot("rosco_menu")
	ui.action(1)
	var next_draw: Dictionary = g.stats.ro_fichas.duplicate(true)
	t._check(next_draw==g._load_slot(0).stats.ro_fichas,"The next draw is in the story checkpoint")
	ui.tick(1.37)
	await t._shot("rosco_fichero")
	ui.action(0)
	t._check(not ui.live.opening and ui.answer<0 and ui.at==0,"Skipping the tune keeps all 24 letters")
	steps = 0
	var fresh := true
	while ui.page in ["rosco","x"] and steps<200:
		steps += 1
		if ui.page=="rosco":
			fresh = fresh and ui.card!="ro_q_"+ui.LETTERS[ui.at] and ui.live.exchange!="ro_tv_t"
			if ui.answer<0 and ui.at==13:
				t._check(ui.prompt==Loc.t("ro_contiene")%"Ñ","The new Ñ is contained in the word")
				await t._shot("rosco_enye")
		ui.action(0 if ui.page=="x" or ui.answer>=0 else ui.correct)
	t._check(fresh and ui.live.jokes.size()<=2,"New words throughout, no stray T joke, at most two asides")
	t._check(ui.score==24 and ui.paid and g.money==money+50,"Twenty-four right: 50 €, once a day")
	t._check(not ui.live.heard_u and not ui.live.confetti.is_empty(),"A full wheel gets confetti. No story pause on replays")
	ui.tick(0.72)
	await t._shot("rosco_pleno")
	ui.action(0)
	skip(g)
	g.interact()
	ui.action(1)
	ui.action(0)
	t._check(Cards.LETTERS.all(func(l): return g.stats.ro_fichas[l].stack==next_draw[l].stack.slice(1)),"All 24 third-game cards are new")
	for j in 24:
		if ui.page=="x": ui.action(0)
		if j==1: ui.action(3)
		else:
			ui.action(ui.correct if j<=17 else (ui.correct+1)%3)
			ui.action(0)
	ui.action(3)
	t._check(ui.lap==3 and ui.left()==1 and ui.help==Loc.t("ro_tv_again"),"Passing again announces a third lap")
	ui.action((ui.correct+1)%3)
	ui.action(0)
	t._check(ui.page=="result" and ui.score==17 and not ui.paid and g.money==money+50,"17 is a win even if the daily prize has gone")
	await t._shot("rosco_repetido")
	ui.action(0)
	g.interact()
	var marker_shown: bool = marker!=null and marker.visible
	ui.action(1)
	var fourth: Dictionary = g.stats.ro_fichas.duplicate(true)
	ui.cancel()
	t._check(fourth==g._load_slot(0).stats.ro_fichas,"Leaving the quiz keeps the current draw on disk")
	t._check(g.inside_of.table_props.visible and (marker==null or marker.visible==marker_shown),"Tables and marker restored after the broadcast")
	t._check(ui.live==null and g.player.visible and g.cam_fixed==null and g.money==money+50,"Leaving mid-tune restores the player")
	t._check(ar.previous.is_empty() and g.phase!="rosco","Camera back")
	g._use_door(false,g.world.juventud.dentro)
	await t._frames(10)
	g._use_door(true,g.casa)
	await t._frames(20)
	# the programme, the tape again, wound on: one sitting
	t._check(q.watch("cinta_entrada") and tape.mode=="show","Either tape goes on where the chapter is: the programme")
	await t._frames(6)
	await t._shot("rosco_plato")
	told(tape)
	tape.wind = 1
	for i in 60: tape.tick(0.1)
	tape.wind = 0
	tape.tick(0.1)
	await t._shot("rosco_letras")
	wind(t,tape)
	t._check(tape.cards.size()==8,"The U, whole")
	for i in 2: tape._next()
	await t._shot("rosco_ucraniano")
	for i in 4: tape._next()
	await t._shot("rosco_oreja")
	told(tape)
	t._check(tape.cards.size()==2,"20:56")
	told(tape)
	t._check(q.stage()=="cinta2" and tape.visible and tape.mode=="mirror" and tape.cards.size()==2,"Straight on: the tape again")
	told(tape)
	t._check(tape.aim,"The square")
	await t._frames(4)
	var mirror: Vector2 = g.cam.unproject_position(tape.set_node.mirror_at())
	var area: Vector2 = tape.get_viewport_rect().size
	t._check(Rect2(Vector2.ZERO,area).grow(-40).has_point(mirror),"The mirror is in her camera's picture")
	await t._shot("rosco_espejo")
	tape.square = Vector2(0.1,0.85)
	tape.tick(1.0)
	t._check(tape.meter==0.0,"Off the mirror: nothing")
	tape.square = mirror/area
	for i in 15: tape.tick(0.1)
	await t._shot("rosco_medidor")
	for i in 40:
		if not tape.aim: break
		tape.tick(0.1)
	t._check(not tape.aim and tape.cards.size()==1,"Held three seconds: the picture breaks")
	told(tape)
	t._check(tape.mode=="room" and tape.memory and tape.cards.size()==5,"The room, as a memory")
	await t._frames(6)
	await t._shot("rosco_salon")
	for i in 3: tape._next()
	await t._shot("rosco_salon_pie")
	tape._next()
	await t._shot("rosco_salon_pecho")
	told(tape)
	t._check(tape.mode=="door" and tape.cards.size()==1 and tape.set_node.still,"Back on the tape; she does not move")
	await t._shot("rosco_despues")
	told(tape)
	t._check(q.stage()=="avanza" and tape.t==tape.U and tape.cap==tape.KEY,"Wind on")
	var marks := 0
	tape.wind = 1
	for i in 400:
		tape.tick(0.1)
		if tape.slow>0.0: break
	tape.wind = 0
	marks = 1
	await t._shot("rosco_marca")
	for i in 12:
		marks += wind(t,tape)
		if not tape.cards.is_empty(): break
	t._check(marks==tape.MARKS.size() and tape.t==tape.KEY and tape.cards.size()==1,"Nine marks, and a key in the lock")
	told(tape)
	t._check(tape.cards.size()==1 and tape.cards[0][0]==Loc.t("n_paca"),"«Eufrasia. Que venimos a hablar.»")
	told(tape)
	t._check(tape.visible and tape.cards.size()==3,"Fifty-four minutes")
	told(tape)
	t._check(not tape.visible and q.stage()=="paca" and q.tapes()[0].desc==Loc.t("ro_cinta_desc2"),"Fifty-four minutes: to the Paca")
	t._check(g._load_slot(0).stats.rosco=="paca","Saved")
	# the Paca
	var pc: int = g.pc
	g._use_door(false,g.casa)
	await t._frames(10)
	t._check(q.givers(true)==[g.named.paca] and q.talk(g.named.paca),"The Paca")
	skip(g)
	t._check(q.done() and g.pc==pc+5 and g.diario.issues().filter(func(x): return x.id=="rosco").size()==1,"Done: 5 PC and the front page")
	q._finish()
	t._check(g.pc==pc+5 and g._load_slot(0).stats.rosco=="done","Single reward, saved")
