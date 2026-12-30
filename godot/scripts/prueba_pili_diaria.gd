extends RefCounted

func _read(g) -> void:
	var guard := 0
	while g.dlg!=null and guard<60:
		g.dlg.cool = 0.0
		g.dialog_advance()
		guard += 1

func _pc(g) -> int:
	return g.pc+int(g.stats.get("pc_owed",0))

func run(t,g,pictures: bool) -> void:
	var p = g.pili
	var daily = p.daily
	var saved := {"day":g.day_n,"hold":g.clock_hold,"clock":g.clock,"trust":g.folk.data.duplicate(true),"owed":g.stats.get("pc_owed"),"pc":g.pc}
	var quiet: bool = g.fondo_casa.ocio_quiet
	g.fondo_casa.ocio_quiet = true
	g.clock_hold = true
	g.phase = "free"
	g.set_time(12)
	g.hud.play_ui.visible = true
	var entry: Dictionary = g.registro().una("pili_diaria")
	t._check(not daily.ready() and daily.progress()==0 and g.registro().linea(entry)[1].contains("0/40"),"fish errand and first daily are separate")
	var family := true
	var bilingual := true
	var branches := 0
	for i in daily.TOTAL:
		var line: String = "pili_secreto_"+str(i)
		var more: String = "pili_mas_"+str(i)
		var branch := Loc.TX.has(more)
		for key in [line,more] if branch else [line]:
			var es := " ".join(Loc.TX[key].es).to_lower()
			var en := " ".join(Loc.TX[key].en).to_lower()
			family = family and not "mi hija" in es and not "mis hijas" in es and not "me daughter" in en and not "my daughter" in en
		if branch:
			branches += 1
		for lang in ["es","en"]:
			bilingual = bilingual and Loc.TX.has(line) and Loc.TX[line][lang].size()>=3
			if branch:
				bilingual = bilingual and Loc.TX[more][lang].size()>=3
	t._check(family and Loc.TX.pili_secreto_1.es[0].contains("Mi hijo el mayor ha dejao a la novia") and Loc.TX.pili_secreto_37.es[0].contains("Mi hijo el chico"),"Pili has two sons throughout, including the breakup and the family chat")
	t._check(bilingual and branches==18,"40 bilingual stories and 18 longer versions")
	g.day_n += 1
	p.n.p = p._route(3)
	p.n.away = false
	p.n.visible = true
	p.n.state = "idle"
	p.n.home = p.n.p
	p.n.sync()
	var along: Vector2 = MapData.nearest_road(p.n.p,true).u
	g.player.p = p.n.p+along*6.0
	g.player.sync()
	g.phone_call = {"npc":"paca"}
	p.tick(0.5,g.player.p)
	t._check(not p.chasing(),"Pili waits for the phone call to end")
	g.phone_call = null
	g.llamadas.forget("paca")
	g.hud.phone(false)
	g.side = {"id":"pili_test","who":"paca","stage":"test"}
	p.tick(0.5,g.player.p)
	t._check(not p.chasing() and g.side.id=="pili_test","other errands keep priority")
	g.side = null
	p.tick(0.5,g.player.p)
	t._check(p.chasing() and p.n.home.distance_to(g.player.p)<2 and p.givers(true).has(p.n) and p.n.is_barking(),"comes after you with a new story")
	for i in range(9, 40, 3):
		p.tick(0.5,p.n.p+along*i)
	t._check(p.chasing() and daily.ready() and p.n.home.distance_to(p.n.p)<10 and not p.n.is_barking(),"follows the player's trail even past the old 30 m limit")
	g.phone_call = {"npc":"paca"}
	p.tick(0.5,p.n.p+along*39)
	t._check(p.chasing() and p.n.home==p.n.p,"a phone call pauses the pursuit")
	g.phone_call = null
	p.tick(0.5,p.n.p+along*39)
	t._check(p.chasing() and p.n.home!=p.n.p,"resumes from beyond the initial sighting radius")
	g.player.p = p.n.p+along*1.6
	g.player.sync()
	p.tick(0.5,g.player.p)
	t._check(p.chasing() and g.side==null and not p.n.is_barking(),"she waits for interaction without taking a side slot")
	if pictures:
		await t._frames(28)
	var deck := range(40)
	deck.reverse()
	g.stats[daily.KEY]["bag"] = deck
	var before := _pc(g)
	g.talk_to(p.n)
	var trust: int = g.folk.trust("pili")
	t._check(not p.chasing() and g.dlg!=null and "fístulas" in g.dlg.lines[0] and daily.progress()==0,"first story begins, no reward until finished")
	if pictures and g.dlg!=null:
		g.dlg.cool = 0
		g.dialog_advance()
		await t._shot("pili_secreto")
	_read(g)
	t._check(g._ask!=null and g._ask.options.size()==4 and _pc(g)==before,"four answers after a confidence")
	if g._ask==null:
		g.clock_hold = saved.hold
		g.fondo_casa.ocio_quiet = quiet
		g.day_n = saved.day
		return
	if pictures:
		g._ask_move(1)
		await t._shot("pili_opciones")
	var stale: Callable = g._ask.options[1][1]
	g._choose(1)
	t._check(g.dlg!=null and g.dlg.lines.size()>=3 and _pc(g)==before,"asking for more yields a second monologue")
	_read(g)
	stale.call()
	t._check(g.phase=="free" and g.dlg==null and _pc(g)==before+3 and g.folk.trust("pili")==mini(100,trust+2) and daily.progress()==1,"only one daily reward, separate from greeting")
	if pictures:
		await t._shot("pili_diaria")
	var slot: Dictionary = JSON.parse_string(JSON.stringify(g._slot_data(g.si)))
	g.stats[daily.KEY] = slot.stats[daily.KEY]
	p.restore()
	p.tick(0.5,p.n.p+along*2)
	t._check(not daily.ready() and not p.chasing() and daily.progress()==1,"same day after save round trip")
	p.talk(p.n)
	_read(g)
	t._check(_pc(g)==before+3 and g._ask==null,"ordinary repeat chat pays nothing")
	var heard := [0]
	var replies := [1]
	var complete := true
	for day in range(1,40):
		g.day_n += 1
		p.talk(p.n)
		_read(g)
		if g._ask!=null:
			var option := (replies.size()+1)%4
			replies.append(option)
			g._choose(option)
			_read(g)
		var data: Dictionary = g.stats[daily.KEY]
		var current := int(data.last)
		complete = complete and not heard.has(current) and daily.progress()==day+1 and data.get("badge",false)==(day==39)
		heard.append(current)
	t._check(complete and replies.size()==18 and replies.has(0) and replies.has(2) and replies.has(3) and _pc(g)==before+120,"all answers and 40 different confidences with one payment per day")
	var page: Dictionary = g._agenda_page("log_side")
	t._check(page.cards.any(func(card): return card.id=="pili_diaria" and card.note.contains(Loc.t("pili_logro"))) and g.hud.card_title.text==Loc.t("pili_logro"),"hidden award persists in the mission book")
	if pictures:
		await t._shot("pili_logro")
		g.hud.toast("",0)
		g.menu.open("log_side")
		g.menu.libreta._select(page.cards.find_custom(func(card): return card.id=="pili_diaria"))
		await t._shot("pili_encargos")
		g.menu.close()
	g.day_n += 1
	p.talk(p.n)
	_read(g)
	if g._ask!=null:
		g._choose(2)
		_read(g)
	t._check(g.stats[daily.KEY].bag.size()==39 and int(g.stats[daily.KEY].last)!=39 and daily.progress()==40 and g.hud.card_title.text!=Loc.t("pili_logro"),"new shuffle without immediate repeat or second award")
	g.stats.erase(daily.KEY)
	t._check(daily.ready() and daily.progress()==0,"old saves after the fish need no migration")
	g.set_time(22.0)
	t._check(not daily.ready(),"no pursuit on her night walk")
	g.folk.restore(saved.trust)
	g.pc = saved.pc
	if saved.owed==null:
		g.stats.erase("pc_owed")
	else:
		g.stats.pc_owed = saved.owed
	g.day_n = saved.day
	g.set_time(saved.clock)
	g.clock_hold = saved.hold
	g.fondo_casa.ocio_quiet = quiet
	g._refresh_counts()
