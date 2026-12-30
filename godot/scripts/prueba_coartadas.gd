extends RefCounted
## --coartadas: chapter 19 from the mayor's call to the tape, without the walking. NEVER RUN yet.

func skip(g) -> void:
	for i in 60:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func pick(t,g,k: int) -> void:
	t._check(g._ask!=null and g._ask.options.size()==2,"Exactly two answers")
	if g._ask!=null: g._ask_pick(k)
	skip(g)

## the chapter's call, answered as a player would; any other that gets in first is answered and heard out too
func call_in(t,g,lines: String,stage: String,what: String) -> void:
	var rang := false
	for i in 400:
		var c = g.phone_call
		if c!=null and not c.get("on",false) and g.dlg==null:
			rang = rang or c.get("lines","")==lines
			g._answer_call()
			skip(g)
		elif g.dlg!=null:
			skip(g)
		if g.coartadas.stage()==stage: break
		await t._frames(2)
	t._check(rang,what+" rings")
	t._check(g.coartadas.stage()==stage,what+" > "+stage)

## a stop that is settled by showing a paper: a wrong one first, and it can be tried again
func show(t,g,stop: String,wrong: String,right: String) -> void:
	var q = g.coartadas
	var ui = q.panel
	skip(g)
	t._check(ui.visible and ui.page=="show" and ui.stop==stop,stop+": «¿Qué le enseñas?»")
	if not ui.visible: return
	if stop=="eco":
		await t._frames(4)
		await t._shot("coartadas_papeles")
	var ids: Array = ui.papers.map(func(p): return p[0])
	t._check(wrong in ids and right in ids,stop+": both papers in the bag")
	ui.action(ids.find(wrong))
	t._check(g.dlg!=null and stop in q.open_stops(),stop+": the wrong paper costs nothing")
	skip(g)
	t._check(ui.visible,stop+": asked again")
	ui.action(ids.find(right))

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_coartadas_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.fondo_casa.ocio_quiet = true
	g.eventos.set_paused(true)
	var q = g.coartadas
	var language := Loc.lang
	for lang in Loc.LANGS:
		Loc.lang = lang
		var ok := true
		for key in ["co_ven","co_paca_viva","co_paca_susto"]:
			var a = Loc.t(key)
			ok = ok and a is Array and a.size()==5 and a[1]!=a[2]
		for stop in ["eco","asun","alb","eus","mar","jos"]:
			for kind in ["acta","casi","no"]:
				ok = ok and Loc.t("co_%s_%s" % [stop,kind]) is String and Loc.t("co_%s_%s" % [stop,kind])!="co_%s_%s" % [stop,kind]
		for who in ["eco","alcalde","asun","fel","ven","alb","eus","mar","jos","anselmo","koke"]:
			ok = ok and Loc.t("co_%s_quien" % who)!="co_%s_quien" % who
		t._check(ok and Loc.t("chisme_coartadas").size()==3 and Loc.t("co_paca_cinta").size()==7,"Texts · "+lang)
	Loc.lang = language
	t._check(not q.available() and q.objective()==Loc.t("log_done"),"Locked before the 18")
	g._dev_side("coartadas")
	await t._frames(12)
	t._check(q.available() and q.stage()=="llamada" and not q.active(),"Open with the 18 done; nothing to do before the call")
	await call_in(t,g,"co_call_alcalde","acta","The mayor")
	t._check(q.givers(true)==[g.named.alcalde] and q.visit().size()==3,"The mayor has the minutes")
	t._check(q.talk(g.named.alcalde),"Talk to the mayor")
	skip(g)
	t._check(q.stage()=="ronda1" and q.objective().split("\n").size()==4,"Four doors, one line each")
	t._check(g.inventario.key_items().any(func(o): return o.id=="acta_coartadas"),"The minutes in the bag")
	await t._shot("coartadas_objetivo")
	g.stats.agenda = true
	g.stats.agenda_vecinos_guia = true
	g.comunidad.meet("ecoletas",true)
	g.comunidad.meet("venancio",true)
	g.hud.toast("")
	g.hud.card_box.clear()
	q.tick(0.0)
	q.tick(q.SEARCH_HINT_DELAY-1.0)
	t._check(not g.stats.has("co_pista_agenda"),"No immediate reminder for the rounds")
	g.hud.toast("...",1.0)
	q.tick(1.0)
	t._check(not g.stats.has("co_pista_agenda"),"Do not cover another notice")
	g.hud.toast("")
	q.tick(1.0)
	t._check(g.stats.get("co_pista_agenda",false) and Loc.t("ag_follow") in g.hud.toast_label.get_parsed_text() and g.track_pick=="auto","Remind once without choosing a neighbour or paper")
	g.hud.toast("")
	q.tick(q.SEARCH_HINT_DELAY)
	t._check(g.hud._toast_t<=0.0,"One hint across the rounds")
	g.select_mission("npc:ecoletas",false,true)
	g.select_mission("auto",false,true)
	g.stats.erase("co_pista_agenda")
	q.tick(q.SEARCH_HINT_DELAY)
	t._check(g.stats.get("agenda_vecinos_senalado",false) and not g.stats.has("co_pista_agenda"),"A player who marked a neighbour needs no hint")
	var pc: int = g.pc
	# day one
	t._check(q.talk(g.named.ecoletas),"Ecoletas")
	await show(t,g,"eco","calco_maruja","entrada_autos")
	skip(g)
	t._check("eco" in q.seen() and q.objective().split("\n").size()==3,"His line goes off the objective")
	# the Asunción: from her table's menu at the day centre (sobremesa.gd)
	t._check(q.asun_entry(),"The Asunción at her table")
	g.set_time(17.0)
	var d = g.world.centro_dia.dentro
	var table = g.sobremesa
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
	await t._frames(6)
	if table.screen=="menu": table.action("play")
	await t._frames(3)
	if table.screen=="select": table.action("asun")
	await t._frames(6)
	t._check(g.inside_of==d and table.screen=="asun" and table.hits.has("coartada"),"Her stop is on her table's menu")
	await t._shot("coartadas_asuncion")
	if table.hits.has("coartada"): table.action("coartada")
	else: q.asuncion()
	t._check(not table.visible and g.sitting.is_empty(),"Up from the table to talk")
	await show(t,g,"asun","acta_coartadas","entrada_autos")
	skip(g)
	t._check("asun" in q.seen() and q.asun_entry() and not ("asun" in q.open_stops()),"Her stop done: the button is now «¿quién entró primero?»")
	g._use_door(false,d)
	await t._frames(10)
	g.set_time(12.0)
	await t._frames(6)
	if g.perchos.n!=null and q.givers(true).has(g.perchos.n):
		t._check(q.talk(g.perchos.n),"Felipe")
		skip(g)
	else:
		t._check(false,"Felipe at his line at noon")
		q._fall("fel")
	t._check(q.talk(g.named.venancio),"Venancio")
	skip(g)
	pick(t,g,1)
	skip(g)
	t._check(q.stage()=="noche" and q.seen().size()==4 and q.visit()[1]==null,"Day one done: nothing till the evening")
	t._check(g._load_slot(0).stats.coartadas=="noche","Saved")
	# who went in first: once each, and it moves nothing
	t._check(q.talk(g.named.koke) and g.dlg!=null and g.dlg.lines.size()==2,"«¿Quién entró primero?» to Koke")
	skip(g)
	t._check(not q.talk(g.named.koke) and q.stage()=="noche","Only once")
	g.set_time(19.2)
	await call_in(t,g,"co_call_paca","manana","The Paca's evening call")
	g.day_n += 1
	g.set_time(9.5)
	await call_in(t,g,"co_call_alberto","alberto","Alberto's call")
	g.player.p = g.casa.out_spawn
	g.player.sync()
	await t._frames(8)
	q._put_alberto()
	t._check((g.named.alberto.p as Vector2).distance_to(q.plaza_spot())<2.0 and not g.named.alberto.away,"Alberto is put in the square, unseen")
	g.player.p = q.plaza_spot()+Vector2(1.4,3.0)
	g.player.sync()
	await t._frames(50)
	await t._shot("coartadas_alberto")
	t._check(q.talk(g.named.alberto),"Alberto in the square")
	await show(t,g,"alb","entrada_autos","calco_maruja")
	var ui = q.panel
	t._check(ui.visible and ui.page=="rub","His sheet under the tracing")
	await t._frames(4)
	await t._shot("coartadas_calco")
	for x in ui.CELLS:
		for y in ui.ROWS: ui.shade(ui._cell(x,y))
	t._check(ui.ready_note,"Rubbed")
	await t._frames(4)
	await t._shot("coartadas_calco2")
	ui.action(0)
	skip(g)
	t._check(q.stage()=="ronda2" and g.inventario.key_items().any(func(o): return o.id=="reclamacion_coartadas"),"The claim in the bag; three doors left")
	t._check(q.talk(g.named.eusebio),"Eusebio")
	await show(t,g,"eus","reclamacion_coartadas","albaran_eufrasia")
	skip(g)
	t._check(q.talk(g.named.maruja),"Maruja")
	await show(t,g,"mar","calco_maruja","reclamacion_coartadas")
	skip(g)
	t._check(q.talk(g.named.josefa),"Josefa")
	await show(t,g,"jos","calco_maruja","libreta_eufrasia")
	skip(g)
	t._check(q.stage()=="paca" and q.givers(true)==[g.named.paca],"All nine: the Paca's door")
	# the house
	t._check(q.talk(g.named.paca),"The Paca at her door")
	skip(g)
	for i in 80:
		if g.indoors and g.dlg!=null: break
		await t._frames(3)
	t._check(g.indoors and g.inside_of==g.casa and is_instance_valid(q.figure) and g.cine_lock,"She comes into your house")
	await t._shot("coartadas_casa")
	for beat in 12:
		for i in 40:
			if g.dlg!=null or g._ask!=null or q.done(): break
			await t._frames(3)
		if q.done(): break
		if beat in [1,3,6]: await t._shot("coartadas_casa"+str(beat))
		if g._ask!=null: pick(t,g,beat%2)
		else: skip(g)
	for i in 80:
		if q.done() and not q.busy: break
		await t._frames(3)
	t._check(q.done() and not g.cine_lock and not is_instance_valid(q.figure) and g.pc==pc+5,"Done: 5 PC, the scene struck")
	t._check(g.rosco.available() and g.rosco.stage()=="cinta1" and g.rosco.objective()==Loc.t("ro_obj_cinta1"),"Chapter 20 open at once")
	t._check(g.inventario.key_items().any(func(o): return o.id=="cinta_entrada" and o.desc==Loc.t("co_cinta_desc")),"The tape in the bag")
	t._check(g._load_slot(0).stats.coartadas=="done" and g.diario.issues().filter(func(x): return x.id=="coartadas").size()==1,"Saved, one front page")
	q._finish()
	t._check(g.pc==pc+5,"Single reward")
