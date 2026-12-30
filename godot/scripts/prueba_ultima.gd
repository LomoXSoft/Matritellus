extends RefCounted

func _read(g):
	for i in 30:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func _at(g,d: int,h: float) -> void:
	g.weekday = d
	g.set_time(h)
	g.fiesta.sync(true)
	g.tenis.tick(3)
	g.tenis.tick(0.1)

func _near(g,pos: Vector2) -> void:
	g.player.p = pos
	g.player.sync()

func run(t) -> void:
	var g = t.g
	var u = g.ultima
	var a = g.named.solteron
	var p = g.paseos
	var bar = g.world.real_bar
	var far := Vector2(-820,-330)
	g.save_prefix = "user://selftest_ultima_"
	g.dev_blind = true
	g.chavisca = false
	g.clock_hold = true
	p.on = true
	_near(g,far)
	g.fiesta.restore(false)
	_at(g,4,21.5)
	g.folk.meet(a.id)
	g.folk.add(a.id,29)
	t._check(not u.available() and not g.inventario.key_items().any(func(k): return k.id=="don_juan"),"Una | locked until 30, gift until 100")
	g.folk.add(a.id,1)
	t._check(a in u.givers(true) and u.givers(false).is_empty() and a in g.marcas.givers(),"Una | bar marker")
	_near(g,a.p+Vector2(1.7,0))
	g.talk_to(a)
	if g._ask==null:
		t._check(false,"Una | no offer")
		return
	if t.shots:
		g.hud.toast("")
		await t._frames(20)
		await t._shot("ultima_oferta")
	g._ask_pick(0)
	_read(g)
	t._check(u.active() and g._ask!=null and g._ask.options.size()==3,"Una | three choices")
	if g._ask==null: return
	var qty: int = g.stats.get("inv",{}).get("gaseosa",0)
	g._ask_pick(0)
	_read(g)
	t._check(u.lady!=null and not u.lady.is_minor() and g.stats.inv.gaseosa==qty+1,"Una | adult customer and drink")
	_near(g,u.lady.p+Vector2(1.3,0))
	u.tick(0.1,g.player.p)
	_read(g)
	_near(g,a.p+Vector2(1.7,0))
	u.tick(0.1,g.player.p)
	t._check(g._ask!=null and g.side.stage=="noticia","Una | return for report")
	g._ask_pick(0)
	_read(g)
	t._check(g.side.stage=="calle" and u.lady==null and g.tenis.soltero.glass==null,"Una | tell truth and leave")
	_near(g,a.p+Vector2(0,-5))
	u.tick(0.1,g.player.p)
	t._check(a.home.distance_to(a.p)>3,"Una | follows on foot")
	var foot: Vector2 = a.p
	await t._frames(24)
	t._check(a.p.distance_to(foot)>0.1 and a.p.distance_to(g.player.p)<5,"Una | simulated walk closes the gap")
	var other = g.named.divorciado
	var old := [other.p,other.home,other.away,other.still,other.state,other.visible]
	other.away = false
	other.visible = true
	other.tick_bark(30.0)
	other.still = true
	other.state = "idle"
	other.home = a.p+Vector2(0,-1.7)
	p._put(other,other.home)
	g.target_npc = null
	p.horarios.clear(other.id)
	t._check(u._meet(),"Una | real encounter nearby")
	if g._ask==null: u._pause(other)
	g._ask_pick(1)
	p._corro_tick(0.2)
	t._check(p.corrillo_with(a) and other.is_barking(),"Una | overhear a conversation")
	p._corro_tick(22)
	u.tick(0.1,g.player.p)
	u._pause(other)
	g._ask_pick(2)
	_read(g)
	g._ask_pick(0)
	_read(g)
	t._check(g.side.stage=="calle" and not p.corrillo_with(a),"Una | join and use the doctor's excuse")
	u._pause(other)
	g._ask_pick(0)
	t._check(g.side.stage=="calle" and u.partner==null,"Una | drag him away")
	p._put(other,old[0])
	other.home = old[1]
	other.away = old[2]
	other.still = old[3]
	other.state = old[4]
	other.visible = old[5]
	u.tick(0.1,a.p+Vector2(0,-24))
	t._check(u.lag and g.target==a.p,"Una | player gets too far ahead")
	u.tick(0.1,a.p+Vector2(0,-3))
	var road: Vector2 = bar.spot(26,2)
	p._put(a,road)
	_near(g,road+Vector2(2.5,0))
	u.tick(0.1,g.player.p)
	u.tick(2.4,g.player.p)
	t._check(g.side.stage=="pis" and a.state=="busy" and is_instance_valid(u.stream),"Una | full bladder")
	if t.shots:
		g.phase = "selfshot"
		g.hud.play_ui.hide()
		var look: Vector3 = a.global_position+Vector3.UP*1.56
		await t._view_at(look+Vector3(2.5,1.05,-5.7),look,"ultima_calle",39)
		g.phase = "free"
		g.hud.play_ui.show()
	u.tick(4.0,g.player.p)
	t._check(g.side.stage=="calle" and a.state=="idle" and u.stream==null,"Una | carries on, prop removed")
	u.abort()
	t._check(not u.active() and g.stats.una_vuelta,"Una | interruption saves walk")
	_near(g,far)
	g.day_n+=1
	g.marcas.sync_hours()
	_at(g,5,17.0)
	g.fiesta.restore(true)
	_at(g,5,23.5)
	if a not in u.givers(true): print("Club status ",[a.state,a.still,a.away,p.out(a),p._wanted(a),g.tenis.activity,g.tenis._reserved(a),g.tenis.soltero.outing(g),a.p])
	t._check(a in u.givers(true),"Una | club marker")
	g._use_door(true,g.fiesta.dentro)
	_near(g,a.p+Vector2(1.38,0))
	u.before = "free"
	u.start()
	_read(g)
	t._check(not g.indoors and a.p.distance_to(bar.door_bar)<5 and g.player.p.distance_to(a.p)<5 and g.stats.inv.gaseosa==qty+1,"Una | taxi, no duplicated drink")
	var door: Vector2 = g.world.sopiss.portal
	t._check(door.distance_to(a.p)>100 and g.target==door,"Una | real front door")
	p._put(a,door)
	_near(g,door+Vector2(1.5,0))
	u.tick(0.1,g.player.p)
	u.tick(7,g.player.p)
	u.tick(0.1,g.player.p)
	_read(g)
	if g._ask==null:
		t._check(false,"Una | no keys")
		return
	t._check(is_instance_valid(u.keys),"Una | visible clue")
	if t.shots:
		g.hud.toast("")
		g.hud.card_box.hide()
		await t._frames(35)
		g.hud.toast("")
		await t._shot("ultima_llaves")
	g._ask_pick(0)
	u.tick(0.1,bar.door_bar)
	_read(g)
	t._check(g.side.stage=="regreso" and g.target==a.p,"Una | fruitless trip back to bar")
	u._pockets()
	g._ask_pick(1)
	_read(g)
	var money: int = g.money
	var trust: int = g.folk.trust(a.id)
	var pc: int = g.pc+int(g.stats.get("pc_owed",0))
	g._ask_pick(0)
	_read(g)
	u._finish()
	t._check(not u.active() and not u.available() and u.keys==null and g.money==money+25 and g.folk.trust(a.id)==trust+20 and g.pc+int(g.stats.get("pc_owed",0))==pc+15,"Una | rewarded once")
	t._check(g._load_slot(g.slot).stats.get("ultima_fin",false) and Loc.t("murmullo_ultima") in g.chismes.whispers(),"Una | saved, neighbours remember")
	g.folk.add(a.id,100)
	g.tenis.tick(3)
	t._check(a.away and not p.out(a),"Una | no second night out after reaching home")
	var bag = g.inventario
	bag.show_bag()
	bag.tab = 1
	bag._refresh()
	for i in bag._list_cache.size():
		if bag._list_cache[i].id=="don_juan": bag._select(i)
	g.hud.toast("")
	bag.queue_redraw()
	if t.shots: await t._shot("ultima_colonia")
	var applied_at: float = g.clock
	t._check(bag.use_selected() and u.scented(),"Una | Don Juan Nº 5 from key items")
	if bag.open: bag.close()
	# The escort has gone home. Bring a passer-by into smelling range.
	var nose = g._make_npc("",g._neighbour_look("adult_m"),"adult_m",g.player.p+Vector2(1.7,0))
	nose.still = true
	nose.visible = true
	nose.away = false
	g.target_npc = null
	var reacted: bool = u.remark()
	t._check(reacted and not u.remark(),"Una | reaction to cologne with a cooldown")
	g.npcs.erase(nose)
	nose.queue_free()
	var id := "maximiliano"
	var was: int = g.folk.trust(id)
	g.folk.greet(id,g.day_n)
	g.folk.greet(id,g.day_n)
	t._check(g.folk.trust(id)==was+4,"Una | one boosted greeting")
	g.day_n += 1
	g.set_time(applied_at-1.0/60)
	g.folk.greet(id,g.day_n)
	t._check(u.scented() and g.folk.trust(id)==was+8,"Una | next day greeting still boosted at 23 h 59 min")
	g.set_time(applied_at)
	t._check(not u.scented() and not u.remark(),"Una | bonus and reactions expire at exactly 24 game hours")
	_near(g,far)
	_at(g,6,17.0)
	t._check(a.away and not p.out(a),"Una | tennis routine restored")
