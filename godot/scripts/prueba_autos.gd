extends RefCounted
const Press = preload("res://scripts/foto_prensa.gd")

func at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	g.sintrom.tick(0.01)

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_autos_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.fondo_casa.ocio_quiet = true
	g.eventos.set_paused(true)
	if OS.get_cmdline_user_args().has("--prensa"):
		await _photos(t,g)
		return
	var language := Loc.lang
	for lang in Loc.LANGS:
		Loc.lang = lang
		var ok := true
		for key in ["start","wait","hanger","ink","tax","again","end"]:
			var a = Loc.t("au_"+key)
			ok = ok and a is Array and a.size()==5 and a[1]!=a[2] and a[3]!=a[4]
		t._check(ok and Loc.t("au_hints").size()==8 and Loc.t("au_stops").size()==8,"Choices and stops · "+lang)
	Loc.lang = language
	await _story(t,g)

func _photos(t,g) -> void:
	g._dev_side("olivas")
	g.diario.clear()
	g.set_time(11.0)
	var k = g.koke
	at(g,k.post)
	g.player.hide()
	g.clock_hold = true
	k.sync_routine(true)
	await t._frames(30)
	var dir := Vector2(sin(k.spot_h),cos(k.spot_h))
	var stand = preload("res://scripts/feria_mazo.gd").guest(g,"kokas",Vector3.ZERO,0,k.n.look_data)
	k.n.away = true
	k.n.hide()
	for i in 3:
		var right := Vector2(dir.y,-dir.x)
		var pos: Vector2 = k.spot+right*(1.55+i*0.26)+dir*(1.7-i*0.62)
		var eye: Vector2 = k.spot+right*(4.15+i*0.87)+dir*5.88
		var focus: Vector2 = k.spot+right*0.49+dir*0.49
		stand.global_position = MapData.at(pos,0)
		stand.rotation.y = atan2(eye.x-pos.x,eye.y-pos.y)
		stand._hr.position = Vector3(0.61,1.28,0.28)
		await Press.shoot(g,MapData.at(eye,1.66),MapData.at(focus,1.0),24,"autos_prensa"+str(i))
	stand.queue_free()
	g.stats.cavernas = true
	g.fiesta.begin()
	g.stats.sin_dia = g.day_n
	g.sintrom._wait()
	g.clock_hold = false
	var club = g.world.cuevas.dentro
	at(g,g.fiesta.fix_spot())
	g.player.show()
	g._use_door(true,club)
	await t._frames(25)
	at(g,club.INSIDE+g.sintrom.SPOTS.ropero)
	g.sintrom.scene.shot("ropero")
	await t._shot("autos_ropero")

func skip(g) -> void:
	for i in 35:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func choose(t,g,k: int) -> void:
	t._check(g._ask!=null and g._ask.options.size()==2,"Exactly two lines for the silent protagonist")
	if g._ask!=null: g._ask_pick(k)
	skip(g)

func _story(t,g) -> void:
	var q = g.autos
	var k = g.koke
	var ui = g.sintrom.panel
	t._check(not q.available(),"Locked before the olive harvest")
	g._dev_side("autos")
	g.diario.clear()
	g.set_time(11.0)
	g.coop = true
	t._check(not q.available(),"No story in co-op")
	g.coop = false
	g.chavisca = true
	t._check(not q.available(),"No story in free roam")
	g.chavisca = false
	k.sync_routine(true)
	await t._frames(10)
	# Exercise both UI callbacks independently of the one-off story effects.
	for key in ["wait","hanger","ink","tax","again","end"]:
		var calls := []
		var lines: Array = Loc.t("au_"+key)
		var before: String = g.phase
		for option in 2:
			q._choice("koke",key,func(): calls.append(key))
			g._ask_pick(option)
			t._check(g.dlg!=null and g.dlg.lines[0]==lines[3+option] and g.phase==before,"Reply "+key+" "+str(option))
			skip(g)
		t._check(calls==[key,key],"Same continuation · "+key)
	var gain: int = g.pc
	t._check(g.world.toros.restored and g.world.cuevas.restored and q.active(),"Previous venues open")
	for i in 2:
		at(g,k.n.p+Vector2(1,0))
		t._check(q.here()=="koke","Meet Koke at the rank")
		g.interact()
		if g._ask==null: return
		if i==0: await t._shot("autos_koke")
		t._check(g._ask.options.size()==2,"Both opening questions")
		g._ask_pick(i)
		t._check(g.dlg!=null and g.dlg.lines[0]==Loc.t("au_start")[i+3],"Different reply "+str(i))
		skip(g)
		t._check(q.stage()=="bego","Both answers lead to Bego")
		if i==0: g.stats.erase("autos")
	at(g,g.fiesta.fix_spot())
	t._check(q.here()=="wait","Can wait before 18")
	g.interact()
	choose(t,g,0)
	var club = g.world.cuevas.dentro
	await t._frames(10)
	t._check(g.fiesta.open() and club.open,"Access on a weekday")
	g._use_door(true,club)
	await t._frames(24)
	at(g,club.INSIDE+g.sintrom.SPOTS.ropero)
	t._check(q.here()=="ropero","Story at the actual cloakroom")
	g.interact()
	if g._ask==null: return
	await t._shot("autos_bego")
	choose(t,g,1)
	t._check(ui.visible and ui.page=="resguardos","Match the photo to the ticket")
	if not ui.visible: return
	await t._shot("autos_fotos")
	ui.action(1)
	t._check(ui.step==0,"Wrong coat can be retried")
	ui.close()
	at(g,club.INSIDE+g.sintrom.SPOTS.ropero)
	g.interact()
	choose(t,g,0)
	t._check(ui.flash_end==0,"No leftover error on reopening")
	for id in [2,0,3,1]: ui.action(id)
	skip(g)
	t._check(q.stage()=="reme" and not ui.visible and g.stats.get("sin_bego",0)==0 and g.fiesta.open(),"No side quest consumed or dance hall locked")
	g._use_door(false,club)
	await t._frames(10)
	# The time jump can trigger an unrelated call. Finish it as a player would.
	if g.phone_call!=null:
		g._answer_call()
		skip(g)
	at(g,g.mazo.place("reme"))
	g.mazo.tick(0.01)
	t._check(q.here()=="reme","Box office")
	g.interact()
	if g._ask==null: return
	await t._shot("autos_reme")
	choose(t,g,1)
	t._check(ui.page=="carreras" and ui.visible,"Reme’s four fares")
	await t._shot("autos_entrada")
	ui.action(0)
	t._check(q.stage()=="cuenta" and g.inventario.key_items().any(func(o): return o.id=="entrada_autos"),"Kept the evidence")
	g.stats.koke_dia = g.day_n
	at(g,k.n.p+Vector2(1,0))
	g.interact()
	choose(t,g,0)
	t._check(g.in_car==k.car and q.driving and not k.available() and not k.car.riders[1].is_empty(),"Story taxi with Koke, even after a paid run")
	if not q.driving: return
	if t.get_tree().process_frame.is_connected(t._read_news):
		t.get_tree().process_frame.disconnect(t._read_news)
	await t._frames(12)
	await t._shot("autos_ruta")
	t._check(k.said()=="" or g.arrow_far.text=="","No mileage over the dialogue")
	for i in 4:
		if i==1:
			k.car.set_speed(Vector2.ZERO)
			g._exit_car()
			q.drive(0.4)
			t._check(not q.driving and g.side==null and not k.car.unbreakable and not k.n.away and q.stage()=="viaje2","Leave without losing the previous fare")
			at(g,k.n.p+Vector2(1,0))
			g.interact()
			choose(t,g,1)
		if not q.driving: return
		for j in (1 if i==0 else 2):
			var dest: Vector2 = g.side.to
			k.car.place(dest,0.0)
			k.car.set_speed(Vector2.ZERO)
			t._check(g.side.id=="autos" and not g.side.has("t") and g.target==dest,"No timer, correct stop "+str(dest))
			g._side_tick(0.4,dest)
		t._check(is_instance_valid(q.cabin) and g.dlg!=null and g.sintrom.fixed,"Trip "+str(i+1))
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dialog_advance()
		t._check(not g.hud.play_ui.visible,"Clean shot in the back seat")
		await t._shot("autos_pasaje"+str(i))
		skip(g)
		if i<3: t._check(g._load_slot(0).stats.autos==q.RIDES[i+1],"Checkpoint "+str(i+1))
	if g._ask==null: return
	await t.get_tree().create_timer(0.5).timeout
	await t._shot("autos_vuelta")
	choose(t,g,1)
	t._check(q.done() and not q.driving and g.side==null and g.in_car==null and g.pc==gain+5 and not g.sintrom.fixed,"Complete after the last question")
	t._check(g.stats.koke_dia==g.day_n and g._load_slot(0).stats.autos=="done","Normal job independent, ending saved")
	q._finish()
	t._check(g.pc==gain+5 and g.diario.issues().filter(func(x):return x.id=="autos").size()==1,"Single reward and newspaper")
	t._check(g.chismes.whispers().count(Loc.t("murmullo_autos"))==1,"Neighbours hear of the trip exactly once")
	t._check(g.hud.play_ui.visible and k.car.p.distance_to(k.spot)<0.5,"HUD restored and taxi back at the rank")
	await t.get_tree().create_timer(0.85).timeout
	await t._frames(28)
	t._check(g.diario.front!=null,"Front page displayed")
	if g.diario.front!=null:
		await t._shot("autos_portada")
		g.diario.close()
	var entries := []
	g.diario.agenda(entries,Callable(),Callable())
	entries.front()["do"].call()
	t._check(g.diario.reading and entries.front().issue.id=="autos","Newspaper archive")
	g.diario.close()
