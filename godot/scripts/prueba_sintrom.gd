extends RefCounted
const Press = preload("res://scripts/foto_prensa.gd")

func at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	g.sintrom.tick(0.01)

func skip(g) -> void:
	for i in 55:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_sintrom_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	var q = g.sintrom
	var ui = q.panel
	var day = g.world.centro_dia.dentro
	var club = g.world.cuevas.dentro
	t._check(not q.available(),"No access before the sewing machine")
	g.fondo_casa.ocio_quiet = true
	g._dev_side("sintrom")
	g.eventos.set_paused(true)
	g.set_time(10.0)
	g.stats.mazo_dia = g.day_n
	t._check(not q._morning(),"No phone on the day of chapter 14")
	g.stats.mazo_dia = g.day_n-1
	g.coop = true
	t._check(not q.available(),"No commission in multiplayer")
	g.coop = false
	g.chavisca = true
	t._check(not q.available(),"No invitation in free exploration")
	g.chavisca = false
	g.diario.clear()
	q.tick(0.01)
	await t._frames(20)
	t._check(g.phone_call!=null and g.phone_call.npc=="paca","Paca calls the next morning (%s, %s)"%[q.stage(),g.phase])
	if g.phone_call!=null:
		g._answer_call()
		skip(g)
	t._check(q.stage()=="centro","Invitation accepted")
	if q.stage()!="centro":
		return
	g._use_door(true,day)
	at(g,day.in_spawn)
	await t._frames(22)
	t._check(q.here()=="centro","Commission by the entrance")
	g.interact()
	await t._frames(10)
	g.hud.toast_slot.hide()
	g.hud.dlg_text.visible_characters = -1
	await t._shot("sin_reunion")
	skip(g)
	t._check(ui.visible and ui.page=="apoyos","Meeting leads to the ballot")
	if not ui.visible: return
	await t._frames(4)
	await t._shot("sin_apoyos")
	ui.close()
	q.support("pocha")
	q.support("pocha")
	g.stats.noria_partidas = {"bingo":[1,0]}
	t._check(q.supports().size()==2,"Each activity counted once, no need to win")
	g.stats.perchos_partidas = 1
	g.stats.petanca = 6
	g.stats.noria_hermanos = 5
	t._check(q.supports().size()==5,"Earlier side stories and perchos count")
	g.interact()
	skip(g)
	g._use_door(false,day)
	t._check(q.stage()=="obra","Need the hall restored")
	var pc: int = g.pc
	g.fiesta.fix(true)
	at(g,g.fiesta.fix_spot())
	t._check(pc-g.pc==30 and q.here()=="trato","Actual renovation costs 30")
	g.interact()
	t._check(g._ask!=null,"Two short replies to Ezequiel")
	if g._ask==null: return
	await t._frames(14)
	await t._shot("sin_trato")
	g._ask_pick(1)
	skip(g)
	t._check(q.stage()=="fiesta" and q.here()=="wait","Booking and waiting")
	g.interact()
	if g._ask!=null: g._ask_pick(0)
	await t._frames(12)
	t._check(club.open and q.afternoon() and g.fiesta.open(),"Party opens at 18")
	g._use_door(true,club)
	await t._frames(28)
	t._check(q.scene!=null and q.scene.kind=="tarde","Afternoon decorations and guests")
	if q.scene==null: return
	for k in q.GAMES:
		at(g,club.INSIDE+q.SPOTS[k])
		t._check(q.here()==k,"Accessible station "+k)
		g.interact()
		skip(g)
		t._check(ui.visible and ui.station==k,"Open "+k)
		if not ui.visible: return
		ui.close()
		t._check(k not in q.shifts() and g.player.visible,"Back does not complete "+k)
		g.interact()
		skip(g)
		await t._frames(4)
		if k=="baile": await t._shot("sin_parejas")
		ui.start()
		await t._frames(8)
		await t._shot("sin_"+k)
		match k:
			"baile":
				ui.t = 0
				while ui.page=="play":
					ui.t = (ui.first+ui.step*ui._spacing())/2.5
					ui.action(ui.seq[ui.step])
				t._check(ui.score>=75 and g.stats.sin_premio,"Shirt won by dancing")
			"barra":
				var start: int = g.money
				for i in 70:
					if ui.page!="play": break
					if ui.glass.size()==ui.order.size(): ui.action(5)
					else: ui.action(ui.order[ui.glass.size()])
				t._check(g.money==start+ui.score and ui.score>0,"Bar pays once")
			"ropero":
				ui.action(0)
				for i in 7:
					if ui.page!="play": break
					var k2: int = ui.clients[ui.step]
					ui.action(ui.coats.find(k2) if k2>=0 else ui.coats.size())
				t._check(ui.score==40,"Cloakroom includes one customer without a coat")
		t._check(ui.page=="result" and k in q.shifts(),"Finished "+k)
		ui.close()
		await t._frames(4)
	t._check(q.stage()=="gusano" and q.scene.down,"The worm starts after three activities")
	if not q.scene.down: return
	await t._frames(8)
	await t._shot("sin_gusano")
	if t.shots:
		await Press.shoot(g,club.to_global(Vector3(0,1.86,2.0)),club.to_global(Vector3(0,0.99,7.14)),33.0,"sin_prensa")
	skip(g)
	t._check(q.stage()=="abrigo","Gerardo is alive")
	at(g,club.INSIDE+q.SPOTS.ropero)
	g.interact()
	await t._frames(8)
	g.hud.dlg_text.visible_characters = -1
	await t._shot("sin_bego")
	skip(g)
	t._check(ui.visible and ui.page=="abrigo","Search the mink coat")
	ui.action(2)
	ui.action(1)
	t._check(ui.page=="list","Number 42 and Maruja's note")
	await t._frames(3)
	await t._shot("sin_lista")
	ui.action(0)
	if t.get_tree().process_frame.is_connected(t._read_news):
		t.get_tree().process_frame.disconnect(t._read_news)
	var gain: int = g.pc
	skip(g)
	q._finish()
	t._check(q.done() and g.pc==gain+5 and g.diario.issues().filter(func(x):return x.id=="sintrom").size()==1,"A single edition and 5 PC")
	t._check("furgoneta" in g.multiusos.available_secrets() and "papeles" not in g.multiusos.available_secrets(),"Chapter 15 rumour")
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.sintrom=="done" and saved.stats.sin_turnos.size()==3,"Disk checkpoint")
	await t._frames(24)
	t._check(g.diario.front!=null and g.diario.front.find_children("*","TextureRect",true,false).any(func(pic): return pic.texture!=null and pic.texture.resource_path=="res://assets/diario/sintrom.png"),"Gerardo and Venancio in the newspaper")
	if g.diario.front!=null:
		await t._shot("sin_portada")
		g.diario.close()
	g.diario.clear()
	var editions: Array = []
	g.diario.agenda(editions,Callable(),Callable())
	editions.front()["do"].call()
	t._check(g.diario.reading and g.diario.front!=null and editions.front().issue.id=="sintrom","Archive reopens the party")
	g.diario.close()
	t._check(g.inventario.key_items().any(func(o): return o.id=="ficha_sintrom"),"Coat evidence goes in the bag")
	g.weekday = 1
	g.day_n += 1
	g.set_time(19)
	q.tick(0.01)
	t._check(not q.afternoon(),"No permanent daytime opening")
	g.weekday = 6
	q.tick(0.01)
	t._check(q.afternoon(),"Weekly Sunday party")
	g.set_time(23.5)
	q.tick(0.01)
	t._check(q.scene!=null and q.scene.kind=="noche","Normal nights remain available")
	at(g,club.INSIDE+q.SPOTS.baile)
	g.interact()
	t._check(ui.visible,"Post-story dancing")
	if ui.visible:
		var trophies: int = g.stats.get("sin_copas",0)
		ui.start()
		while ui.page=="play":
			ui.t = (ui.first+ui.step*ui._spacing())/2.5
			ui.action(ui.seq[ui.step])
		t._check(int(g.stats.get("sin_copas",0))==trophies+1,"Post-story dance contest")
	ui.close()
	at(g,club.INSIDE+q.SPOTS.ropero)
	g.interact()
	if g._ask!=null: g._ask_pick(0)
	skip(g)
	t._check(g.stats.get("sin_bego",0)==1,"Bego offers an errand after the case")
	g._use_door(false,club.azotea)
	at(g,club.azotea.out_spawn+Vector2(sin(club.azotea.out_h),cos(club.azotea.out_h))*1.6)
	t._check(q.here()=="foto","Reachable rooftop camera")
	if q.here()=="foto":
		g.interact()
		await t._frames(20)
		await t._shot("sin_foto")
		ui.action(0)
		ui.action(0)
		g._use_door(true,club.azotea)
		at(g,club.INSIDE+q.SPOTS.ropero)
		g.interact()
		skip(g)
		t._check(g.stats.sin_bego==3 and q.photo_done() and not q.fixed,"Photo returned")
		g._use_door(false,club)
	q.tick(0.01)
	t._check(q.scene==null,"Temporary guests removed on exit")
