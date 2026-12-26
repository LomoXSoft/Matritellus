extends RefCounted
## --rosco: chapter 20 from the tape to the Paca, without the walking. NEVER RUN yet.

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
	var language := Loc.lang
	for lang in Loc.LANGS:
		Loc.lang = lang
		var ok: bool = Loc.t("ro_r_ask").size()==5 and Loc.t("ro_r_go").size()==4 and Loc.t("ro_menu").size()==4 and Loc.t("ro_keys").split(" · ").size()==3
		for letter in ui.LETTERS:
			var a = Loc.t("ro_q_"+letter)
			ok = ok and a is Array and a.size()==4 and a[1]!=a[2] and a[1]!=a[3] and a[2]!=a[3]
		Loc.lang = "es"
		var words: Array = ui.LETTERS.map(func(l): return Loc.t("ro_q_"+l)[0])
		Loc.lang = lang
		ok = ok and words==ui.LETTERS.map(func(l): return Loc.t("ro_q_"+l)[0])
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
	t._check(ar.here()=="radio","At the microphone")
	g.interact()
	skip(g)
	t._check(g._ask!=null and g._ask.options.size()==2,"The Justi asks what you want")
	if g._ask!=null: g._ask_pick(1)
	skip(g)
	t._check(g._ask!=null and g.stats.get("ro_oido",false),"Her deal, heard once")
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.page=="rosco" and g.phase=="rosco","The rosco")
	await t._frames(4)
	await t._shot("rosco_rosco")
	var steps := 0
	var passed := false
	while ui.page in ["rosco","x"] and steps<200:
		steps += 1
		if steps==8:
			await t._frames(3)
			await t._shot("rosco_respuesta")
		if ui.page=="x":
			await t._frames(3)
			await t._shot("rosco_x")
		if ui.page=="x" or ui.answer>=0: ui.action(0)
		elif not passed and ui.at==2:
			passed = true
			ui.action(ui.choices.size())                 # «paso» on the C: it comes back
		else: ui.action(ui.correct if ui.at%3 else (ui.correct+1)%3)
	t._check(ui.page=="result" and ui.x_said and ui.lap==2 and not 0 in ui.state and not 3 in ui.state,"Twenty-four letters, the X skipped, the passed one back")
	t._check(ui.score==16 and not ui.paid,"Sixteen right: no prize")
	await t._frames(3)
	await t._shot("rosco_resultado")
	ui.action(0)
	skip(g)
	t._check(q.stage()=="programa" and q.tapes().size()==2 and ar.previous.is_empty(),"She lends the programme whatever the score")
	# again, all right: the day's prize
	var money: int = g.money
	g.stats.erase("ar_prize")
	g.interact()
	t._check(ui.visible and ui.page=="menu","The microphone's menu now")
	await t._frames(3)
	await t._shot("rosco_menu")
	ui.action(1)
	steps = 0
	while ui.page in ["rosco","x"] and steps<200:
		steps += 1
		ui.action(0 if ui.page=="x" or ui.answer>=0 else ui.correct)
	t._check(ui.score==24 and ui.paid and g.money==money+50,"Twenty-four right: 50 €, once a day")
	ui.action(0)
	skip(g)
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
