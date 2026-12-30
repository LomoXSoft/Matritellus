extends RefCounted

func _lines(g) -> void:
	for i in 28:
		if g.dlg==null:
			return
		g.dlg.cool = 0
		g.dialog_advance()

func _talk(g,n,index := 0,read := true) -> bool:
	g.talk_to(n)
	if g._ask==null or g._ask.options.size()<=index:
		_lines(g)
		return false
	g._choose(index)
	if read:
		_lines(g)
	return true

func run(t,g,p,shots: bool,shoot: Callable) -> void:
	var v = g.verano
	var old := {"stats":g.stats.duplicate(true),"pc":g.pc,"weekday":g.weekday,"day":g.day_n,"hour":g.clock,
		"rain":g.rain,"raining":g.raining,"blind":g.dev_blind}
	g.stats.erase("pc_on")
	g.stats.erase("pc_owed")
	g.dev_blind = true
	g.raining = false
	g.rain = 0
	g.weekday = 5
	g.set_time(13.35)
	v._schedule()
	g.get_node("Heredia")._schedule()
	g.get_node("Julito")._schedule()
	g.player.p = p.spot(31.5,16.9)
	g.player.sync()
	g.hud.toast("")
	await t._frames(14)
	var j = g.named.julito
	var ma = g.named.mariajo
	var pa = g.named.sinai_padre
	var reg = g.registro()
	var street_ok := true
	var chooser = preload("res://scripts/corrillos.gd").new()
	for pair in ["ruz_madre|ruz_padre","ruz_hija|ruz_hijo","mariajo|sinai_padre","miriam|sinai_hijo","abraham|victoria_heredia"]:
		var ids = pair.split("|")
		for id in ids:
			street_ok = street_ok and g.whisper_pool(g.named[id])==Loc.t(id+"_aparte")
		var scene := {"a":g.named[ids[0]],"b":g.named[ids[1]]}
		chooser.choose(scene,pair,g)
		street_ok = street_ok and scene.topic in chooser.PAIRS[pair].slice(1) and scene.scripted==Loc.t("cruce_"+scene.topic) and scene.scripted.size()==4
	t._check(street_ok,"Stories two families keep their voices in asides and street conversations")
	t._check(g._hit_line("car",g.named.ruz_padre) in Loc.t("ruz_fino_hit") and g._hit_line("bat",ma) in Loc.t("heredia_hit") and Loc.street_voice("ruz_hija","hit")=="hit","Stories polite and rude reactions with Carlota left out")
	t._check(v.visiting and v.family.size()==4 and v.family.all(func(n): return p.contains(n.p) and g.named[n.id]==n),"Stories four mill owners on the lawn")
	t._check(reg.estado(reg.una(v.TOWEL))=="abierta" and reg.estado(reg.una(v.BOMB))=="abierta","Stories two independent entries")
	if shots:
		await shoot.call(t,g,p,"familias",[30.61,2.48,16.58],[35.72,1.06,16.68],45)
		await shoot.call(t,g,p,"fran",[32.35,1.53,17.15],[34.9,1.13,17.53],46)
		await shoot.call(t,g,p,"carlota",[34.42,1.08,18.74],[36.48,0.87,18.95],47)
	_talk(g,g.named.ruz_hijo)
	_talk(g,g.named.victoria_heredia)
	t._check(v.step("verano_fran")==2 and v.step(v.TOWEL)==0,"Stories Fran and Victoria aside without assignment")
	_talk(g,ma)
	t._check(v.step(v.TOWEL)==1 and reg.estado(reg.una(v.TOWEL))=="ahora","Stories Heredia album")
	_talk(g,g.named.ruz_madre)
	t._check(v.step(v.TOWEL)==2 and not v.photo,"Stories oil catalogue")
	g.player.p = p.spot(32.75,18.64)
	g.player.sync()
	g.raining = true
	g.interact()
	t._check(v.step("verano_horas")==0 and g.dlg==null,"Stories need sun")
	g.raining = false
	for h in [16.4,13.2,13.3,17.65]:
		g.set_time(h)
		g.interact()
		_lines(g)
		if h==16.4:
			_talk(g,ma,0,false)
			var reminder := String(g.dlg.lines[0]) if g.dlg!=null else ""
			t._check(reminder==v._towel_hint() and reminder!=v.objective(v.TOWEL) and reminder.contains(Loc.t("vs_window0")) and not reminder.contains(Loc.t("vs_window1")) and reminder.contains(Loc.t("vs_window2")),"Stories Mariajo asks only for the two missing observations in her own words")
			_lines(g)
			var save = g._load_slot(g.slot)
			t._check(save!=null and int(save.stats.get("verano_horas",0))==2,"Stories saved observation")
			g.stats = save.stats.duplicate(true)
			g.day_n += 1
		if h==13.3:
			t._check(v.step("verano_horas")==3 and v.step(v.TOWEL)==2,"Stories different days and skipped duplicate")
	t._check(v.step("verano_horas")==7 and v.step(v.TOWEL)==3,"Stories all three windows in any order")
	g.day_n = old.day
	g.player.p = p.spot(35.49,20.07)
	g.player.sync()
	_talk(g,g.named.ruz_hija,0,false)
	if shots and g.dlg!=null:
		g.hud.toast("")
		g.dlg.cool = 0
		g.dialog_advance()
		await t._frames(12)
		await t._shot("verano_fotos")
	_lines(g)
	t._check(v.step(v.TOWEL)==4 and g.comunidad.met("ruz_hija"),"Stories Carlota compares both prints")
	_talk(g,ma)
	if g._ask!=null:
		g._choose(0)
	_lines(g)
	t._check(not v.towel_done() and g.pc==old.pc,"Stories false lead can be retried")
	_talk(g,ma)
	if g._ask!=null:
		g._choose(1)
	_lines(g)
	_talk(g,ma)
	t._check(v.towel_done() and g.pc==old.pc and int(g.stats.get("pc_owed",0))==3 and reg.estado(reg.una(v.TOWEL))=="hecha","Stories families share shade only once")
	g.stats.pc_on = true
	await t._frames(8)
	_talk(g,j)
	_talk(g,g.named.ruz_padre)
	t._check(v.step(v.BOMB)==2 and v.step("verano_testigo")==2 and not v._needs_witness(2),"Stories repeated witness blocked")
	_talk(g,ma,1)
	_talk(g,pa)
	t._check(v.step(v.BOMB)==4,"Stories Sinaí and both witnesses")
	var b = p.bath
	b._place(v.MARK)
	g.interact()
	t._check(not v.pending and b.basin<0,"Stories swimwear required")
	b._change(0)
	g.interact()
	if v.pending:
		b.travel(Vector2.RIGHT,5,0.05)
	t._check(not v.pending and v.photo==null,"Stories moving cancels jump")
	for strength in [0.1,0.48]:
		b._place(v.MARK)
		g.interact()
		if not v.pending:
			t._check(false,"Stories measuring zone unavailable")
			break
		v.power = strength
		g.interact()
		b.travel(Vector2.ZERO,0,0.9)
		if strength<0.2:
			t._check(v.step(v.BOMB)==4 and b.basin==0,"Stories splash below napkin")
		if strength>0.4 and shots:
			await t._frames(7)
			g.phase = "selfshot"
			g.hud.play_ui.hide()
			g.cam.position = p.transform*Vector3(-6.84,2.57,-12.1)
			g.cam.look_at(p.transform*Vector3(-10.52,1.33,-16.56))
			await t._shot("verano_salpicon")
			g.phase = "free"
			g.hud.play_ui.show()
		b._dry()
	b._restore()
	_talk(g,j)
	_talk(g,j)
	var saved = g._load_slot(g.slot)
	t._check(v.bomb_done() and g.pc==old.pc+3 and int(g.stats.get("pc_owed",0))==3 and g.stats.get("verano_salpicon",0)>=2.7,"Stories measured splash and Julito payoff once")
	t._check(saved!=null and [v.TOWEL,v.BOMB].all(func(id):return saved.stats.get("chismes",[]).any(func(item):return item.id==id)),"Both pool stories queue gossip on disk")
	t._check(saved!=null and int(saved.stats.get(v.BOMB,0))==6 and int(saved.stats.get(v.TOWEL,0))==5 and g.diario.issues().filter(func(row):return row.id in [v.BOMB,v.TOWEL]).size()==2,"Stories two saved conclusions and newspaper editions")
	await t._frames(12)
	g.stats.erase(v.TEETH)
	v.hunting = false
	b._change(2)
	b._place(Vector2(-4,3))
	b.basin = 0
	for i in 3:
		for attempt in 100:
			v.dive(b)
			if v.hunting:
				break
		if not v.hunting:
			break
		b._place(v.treasure)
		b._depth = 0
		b._under = b.BREATH
		v.underwater(b)
		t._check(v.step(v.TEETH)==i,"Stories find requires diving "+str(i))
		b.travel(Vector2.ZERO,0,0.6)
	t._check(v.step(v.TEETH)==3 and not v.hunting and not b._ladder(b._at()).is_empty(),"Stories dentures at bottom step")
	b._restore()
	g.player.p = p.spot(-15.9,-12.1)
	g.player.sync()
	g.set_time(22.0)
	await t._frames(18)
	t._check(p.shown and p.open and p.fiesta!=null and p.fiesta.visible and p.kiosk.serving() and p.bath.water[0].get_shader_parameter("nocturna"),"Stories Saturday night lights and service")
	if shots:
		await shoot.call(t,g,p,"nocturna",[-17.85,5.25,28.36],[0.2,1.6,-6.7],60)
		await shoot.call(t,g,p,"farolillos",[-19.96,2.22,-11.6],[-25.98,1.68,-11.9],64)
	g.set_time(23.51)
	await t._frames(12)
	t._check(not g.indoors and not p.open and not p.shown,"Stories extended session closes at 23:30")
	var ven = g.named.venancio
	g.player.p = ven.p+Vector2(1.3,0)
	g.talk_to(ven)
	_lines(g)
	t._check(v.step(v.TEETH)==4 and g.pc==old.pc+3 and int(g.stats.get("pc_owed",0))==3,"Stories return the dentures without a third quest")
	g.stats = old.stats
	g.pc = old.pc
	g.day_n = old.day
	g.weekday = old.weekday
	g.set_time(old.hour)
	g.rain = old.rain
	g.raining = old.raining
	g._refresh_counts()
	v._schedule()
	g.dev_blind = old.blind
	g._use_door(true,p)
	await t._frames(7)
	t._check(not p.fiesta.visible and not p.bath.water[0].get_shader_parameter("nocturna"),"Stories daylight resets lights")
