extends RefCounted

func _open(b) -> bool:
	if b.kind=="gaseosas": return b.body.hatch.scale.z<0.2
	return b.body.hatch.position.z < -1.0 if b.kind=="primo" else b.body.hatch.rotation.y < -1.0

func _closed(b) -> bool:
	if b.kind=="gaseosas": return is_equal_approx(b.body.hatch.scale.z,1.0)
	return b.body.hatch.position.z == 0.0 if b.kind=="primo" else b.body.hatch.rotation.y == 0.0

func run(t, primo := false, gaseosas := false) -> void:
	var g = t.g
	var b = g.traffic.gaseosas if gaseosas else (g.traffic.primo if primo else g.traffic.brofost)
	var second = g.traffic.brofost if primo or gaseosas else g.traffic.primo
	var day := 1 if primo else 0
	g.traffic.clear()
	g.traffic._spawn_t = 9999
	g.clock_hold = true
	g.day_n = day
	g.weekday = 0
	g.set_time(6.53)
	g.dev_blind = true
	b.addresses()
	var language: String = Loc.lang
	var name_key: String = "n_"+b.kind
	for lang in ["es","en","pt","br","it","ja"]:
		Loc.lang = lang
		var lines: Array = Loc.t(b.kind+"_charla")
		t._check(Loc.t(name_key)!=name_key and lines.size()==6 and lines.all(func(topic): return topic.size()==3),lang+" driver and stories")
	Loc.lang = language
	for route in b.DAYS:
		var prev := {}
		for id in route:
			var dest: Dictionary = b.stops[id]
			var ok: bool = b._allowed(dest.a,dest.b)
			var n := 0
			# Traffic changes segment 5 m before a junction. Never plan a drop
			# inside that turn, or drive past an address on a one-way street.
			ok = ok and (MapData.nodes[dest.b]-dest.p).dot(dest.u)>5.5
			if not prev.is_empty() and prev.a==dest.a and prev.b==dest.b:
				ok = ok and (dest.p-prev.p).dot(dest.u)>6.0
			elif not prev.is_empty() and prev.b!=dest.a:
				n = b.Courier.street_path(prev.b,dest.a,b._allowed).size()
				ok = ok and n>0
			print("STOP ",id," ",dest.p," to ",dest.door," ",dest.a," ",dest.b," ",n)
			t._check(ok,"reachable stop "+id)
			prev = dest
	var first: Dictionary = b.stops[b.days[day][0]]
	g.player.p = first.p+Vector2(40,0)
	g.player.sync()
	b.tick(0.016,g.player.p)
	t._check(is_instance_valid(b.van),"joins traffic on schedule")
	if not is_instance_valid(b.van): return
	var c = b.van
	var approach: Vector2 = c.p
	second.tick(0.016,g.player.p)
	t._check(is_instance_valid(second.van) and second.van!=c and second.goal.id!=b.goal.id and c.p.distance_to(second.van.p)>5.4,"both vans have independent routes")
	t._check(g.traffic.list.has(b.entry) and not g.cars.has(c),"one van in traffic")
	for i in range(Engine.physics_ticks_per_second*42):
		await g.get_tree().physics_frame
		if not is_instance_valid(c):
			t._check(false,"van survives the approach")
			return
		if i%60==0: print("VAN ",c.p," ",c.vel.length()," ",b.phase)
		if b.phase=="unload": break
	t._check(b.phase=="unload" and g.cars.has(c) and b.driver.visible and (b.fridge==null if primo or gaseosas else b.fridge.playing),"arrives, gets out and uses the right equipment")
	if b.phase!="unload": return
	g.player.p = b._beside(1.0)+first.u*5
	g.player.sync()
	if t.shots: await _photos(t,b)
	for i in range(Engine.physics_ticks_per_second*7):
		await g.get_tree().physics_frame
		if b.phase=="locker" and b.timer>=1.2: break
	t._check(b.box.visible and _open(b),"locker opens and box comes out")
	if t.shots and not gaseosas: await _photos(t,b,true)
	for i in range(Engine.physics_ticks_per_second*6):
		await g.get_tree().physics_frame
		if b.phase=="hand": break
	t._check(b.phase=="hand" and b.driver.is_barking() and _closed(b),"goes to door, announces delivery")
	if gaseosas:
		t._check(absf(b.driver._hl.position.z-b.box.position.z)<0.1 and absf(b.driver._hr.position.z-b.box.position.z)<0.1,"holds the crate with both hands")
	if t.shots and gaseosas:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		var aim: Vector3 = b.driver.global_position+Vector3.UP*0.94
		await t._view_at(aim+c.basis*Vector3(1.45,0.53,2.52),aim,"gaseosas_entrega",49)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	Touch._show(false)
	g.player.p = b.driver.p + first.u*1.65 + Vector2(first.u.y,-first.u.x)*0.45
	g.player.sync()
	for i in range(Engine.physics_ticks_per_second*4):
		await g.get_tree().physics_frame
		if b.told>0: break
	await t._frames(6)
	t._check(b.told==1 and b.driver.is_barking() and g.dlg==null,"spoken aside without interrupting play")
	t._check(g.near_npc==b.driver and g.near_car==null,"talk by the customer door")
	if g.near_npc==b.driver:
		await t._shot(b.kind+"_saludo")
		g.interact()
		await t._frames(6)
		if gaseosas: await _buy_drinks(t,b)
		t._check(g.dlg!=null and g.dlg.from==b.driver and not b.driver.is_barking() and b.driver.shown_name()==Loc.t(name_key),"driver introduces himself in the usual dialogue")
		if g.dlg!=null:
			g.dlg.shown = 1000.0
			g.hud.dlg_text.visible_characters = -1
			await t._shot(b.kind+"_charla")
			for i in 8:
				if g.dlg==null: break
				g.dlg.cool = 0.0
				g.dialog_advance()
			t._check(g.dlg==null and not b.taken,"chat ends without taking the van")
			t._check(g.comunidad.met(b.kind) and b.kind in g.cartas.recipients() and g.folk.trust(b.kind)==3
				and g.gacha.look_of(b.kind)==b.look and g.gacha.count(b.kind)==0,b.kind+" unlocks the Agenda, trust and post without giving away a figure")
	g.player.p = b._beside(1.28)
	g.player.sync()
	await t._frames(8)
	t._check(g.near_car==c and b.parked(c),"steal prompt during handoff")
	var steals := int(g.stats.get("com_steals",0))
	g.police.reset()
	var heat_before: float = g.police.heat
	g.interact()
	await t._frames(5)
	t._check(g.in_car==c and b.taken and int(g.stats.get("com_steals",0))==steals+1 and (b.fridge==null or not b.fridge.playing),"theft, no duplicate")
	if g.in_car!=c: return
	t._check(absf(g.police.heat-heat_before-20.0)<1.0 and not g.police.chasing,"taking it while the driver is at a door calls the police as a parked motorbike does (%.0f)" % g.police.heat)
	t._check(g.hud.gauge.model==b.kind and g.hud.gauge.title==c.spec.name,"personalised instruments")
	await t._shot(b.kind+"_conduciendo")
	g._exit_car()
	await t._frames(8)
	g.interact()
	t._check(int(g.stats.get("com_steals",0))==steals+1,"only one theft")

	if g.in_car!=null: g._exit_car()
	t._check(not second.taken and is_instance_valid(second.van),"the other route stays active after theft")
	g.traffic.clear()
	b.reset()
	# Exercise the clock boundaries without advancing other missions.
	g.clock = 5.95
	b.tick(0.1,g.player.p)
	t._check(not is_instance_valid(b.van),"no van before six")
	g.day_n = 1-day
	g.clock = 8.0
	t._check(b.days[g.day_n][b._slot()]==("delicias_21t" if gaseosas else ("constitucion_71" if primo else "constitucion_75")),"different customers on alternate days")
	g.clock = 14.15
	var bar: Dictionary = b.stops.bar
	b._spawn(bar.p,bar.u)
	b.goal = bar
	b.slot = b._slot()
	b._arrive()
	for i in 100: b.tick(0.05,bar.p)
	t._check(b.phase=="lunch" and not b.box.visible,"lunch beside terrace")
	for i in 400: b.tick(0.05,b.driver.p)
	t._check(b.finished and b.told==(1 if primo or gaseosas else 3) and not b.driver.is_barking(),"one aside from Santi or a whole story from Nicasio")
	t._check(b.next_story==2 and g.dlg==null,"new topic at lunch with no forced chat")
	# A fresh encounter: crossing the pavement and moving on must not queue
	# the rest of the monologue or open the conversation UI.
	g.cars.erase(b.van)
	b._arrive()
	for i in 90:
		b.tick(0.05,bar.door)
		if b.told>0: break
	t._check(b.told==1 and not b.finished,"starts just one remark when passing by")
	for i in 140: b.tick(0.05,bar.door+Vector2(12,0))
	t._check(b.told==1 and b.finished and not b.driver.is_barking() and g.dlg==null,"walk away without hearing the rest")
	g.clock = 16.0
	for i in 90: b.tick(0.05,bar.p)
	t._check(b.phase=="driving" and b.goal.id==("rom_18b" if gaseosas else ("stana_16" if primo else "romero_35b")) and not b.driver.visible,"back on the afternoon route")
	g.clock = 21.0
	b.tick(0.05,bar.p+Vector2(100,0))
	t._check(not is_instance_valid(b.van) and not g.traffic.list.any(func(e): return e.has("delivery")),"off shift out of view")

	if t.shots and gaseosas:
		# Santa Ana has room on the pavement to see the sliding curtain.
		g.clock = 17.0
		var wide: Dictionary = b.stops.stana_62
		g.player.p = wide.door
		g.player.sync()
		b._spawn(wide.p,wide.u)
		b.goal = wide
		b.slot = b._slot()
		b._arrive()
		for step in 60:
			b._handoff(0.05,wide.door)
			if b.phase=="locker" and b.timer>=1.2: break
		await _photos(t,b,true)
		b.reset()
		g.phase = "selfshot"
		await t._frames(20)
		g.phase = "free"
	# An occupied entry must send the van further up the street.
	g.day_n = day+2
	g.clock = 6.53
	var other = b.Car.new()
	g.add_child(other)
	other.setup("brofost",0xffffff,approach,0.0)
	other.park()
	g.cars.append(other)
	b.tick(0.1,first.p+Vector2(40,0))
	t._check(is_instance_valid(b.van) and b.van.p.distance_to(approach)>4.9,"occupied approach uses another segment")
	g.cars.erase(other)
	other.queue_free()
	b.reset()
	# No theft this time. The driver packs up, waits in the cab and
	# rejoins traffic in the same vehicle for the following address.
	b._spawn(first.p,first.u)
	b.goal = first
	b.slot = 0
	b._arrive()
	t._check(b.fridge==null if primo or gaseosas else b.fridge.bus=="SFX" and b.fridge.playing,"only refrigerated deliveries have a cooler")
	for i in 400: b.tick(0.05,first.p+Vector2(12,0))
	t._check(b.phase=="wait" and not b.driver.visible and (b.fridge==null or not b.fridge.playing) and not b.box.visible,"returns to the cab")
	g.clock = 7.8
	b.tick(0.05,first.p)
	t._check(b.phase=="driving" and b.goal.id==b.days[day][1] and g.traffic.list.size()==1 and (b._on_street() or b.entry.route.back()==b.goal.b),"leaves for the next order without duplicating the van")
	b.reset()
	await _after_work(t,b)

func _after_work(t,b) -> void:
	var g = t.g
	for wd in 7:
		g.weekday = wd
		for hr in [5.99,6.0,13.74,13.99,14.0,16.0,20.99,21.0]:
			g.clock = hr
			var work: bool = wd!=6 and hr>=6.0 and hr<(14.0 if wd==5 else 21.0)
			t._check(b.working()==work,"shift %d at %.2f"%[wd,hr])
	var claudia: bool = b.kind=="gaseosas"
	if claudia:
		for wd in 7:
			g.weekday = wd
			var start := 14 if wd==5 else (10 if wd==6 else 21)
			var end := 20 if wd==5 else (17 if wd==6 else 24)
			for hr in 24:
				g.clock = hr
				var expected := "run" if wd%2==0 else "square"
				if wd==6 and hr>=13: expected = "paseo"
				if hr<start or hr>=end: expected = ""
				t._check(b.rest.plan()==expected and (expected=="" or not b.working()),"Claudia day %d hour %d"%[wd,hr])
	g.weekday = 5
	g.clock = 13.45
	t._check(b._slot()==4,"Saturday last customer")
	var last: Dictionary = b.stops[b.days[g.day_n%2][4]]
	b._spawn(last.p,last.u)
	b.goal = last
	b.slot = b._slot()
	b._arrive()
	for i in 400: b.tick(0.05,last.p+Vector2(12,0))
	g.clock = 13.76
	b.tick(0.05,last.p)
	t._check(b.goal.id=="out" and b.phase=="driving","Saturday skips lunch and afternoon")
	g.clock = 14.0
	b.tick(0.5,last.p+Vector2(100,0))
	var rest = b.rest
	var saturday: String = "square" if claudia else rest.WEEKEND[b.kind]
	t._check(not is_instance_valid(b.van) and rest.activity==saturday and not rest.n.away and rest.n.walker,"Saturday stroll after the shift")
	if claudia:
		t._check(rest._lines()==Loc.t("gaseosas_libre")[1] and rest.n.look_data.hat=="" and rest.n.look_data.shoes==b.look.shoes,"Claudia in the square, same shoes, no cap")
		g.clock = 20.0
		b.tick(0.5,g.player.p)
	g.weekday = 6
	g.clock = 11.0
	b.tick(0.5,g.player.p)
	t._check(not is_instance_valid(b.van) and not rest.n.away,"Sunday morning free")
	g.set_time(15.0)
	b.tick(0.5,g.player.p)
	var lunch: String = "paseo" if claudia else rest.WEEKEND[b.kind]
	t._check(rest.activity==lunch and not rest.n.away and rest.n.walker,"Sunday lunch in town")
	g.set_time(18.0)
	b.tick(0.5,g.player.p)
	if claudia:
		t._check(rest.n.away,"Sunday has no second outing")
		g.weekday = 0
		g.clock = 21.5
		b.tick(0.5,g.player.p)
		t._check(rest._lines()==Loc.t("gaseosas_libre_tarde")[0],"Claudia has a different story after work")
	var evening: String = "run" if claudia else rest.EVENING[b.kind]
	t._check(rest.activity==evening and not rest.n.away and rest.n.look_data!=b.look,"evening in civilian clothes")
	g.player.p = rest.n.p+Vector2(1.7,0)
	g.player.sync()
	if b.kind=="gaseosas":
		var start: Vector2 = rest.n.p
		b.tick(0.5,g.player.p)
		for frame in Engine.physics_ticks_per_second:
			await g.get_tree().physics_frame
		t._check(rest.n.walker and rest.n.p.distance_to(start)>1.5,"Claudia runs along the Paseo del Cristo")
		g.player.p = rest.n.p+Vector2(1.7,0)
		g.player.sync()
	if t.shots:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		var aim: Vector3 = rest.n.global_position+Vector3.UP*0.91
		rest.n.h = -0.55
		rest.n.sync()
		rest.n.anim(false,0.1,0.0)
		await t._view_at(aim+Vector3(1.95,0.62,3.8),aim,b.kind+"_libre",42)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	g.talk_to(rest.n)
	t._check(g.dlg!=null and g.dlg.from==rest.n and g._ask==null and g.mostrador.win.is_empty(),"off duty conversation without a shop")
	for i in 6:
		if g.dlg==null: break
		g.dlg.cool = 0.0
		g.dlg.shown = 1000.0
		g.dialog_advance()
	await t._frames(3) # the conversation camera releases its speaker on the next frame
	t._check(rest.n.id==b.kind and rest.n.shown_name()==g.gacha.short_name(b.kind)
		and g.comunidad.met(rest.n.id) and g.folk.data[b.kind].hi==g.day_n,b.kind+" keeps the same entry and can greet off duty")
	if claudia:
		g.clock = 23.0 + 59.0/60.0
		b.tick(0.5,g.player.p)
		t._check(rest.activity=="run" and not rest.n.away,"Claudia still out at 23:59")
		g.weekday = 1
		g.clock = 0.0
	else:
		g.clock = 23.0
	b.tick(0.5,g.player.p)
	t._check(rest.n.away and not rest.n.visible,"home by night")
	g.weekday = 0
	g.clock = 6.0
	g.day_n += 1
	var first: Dictionary = b.stops[b.days[g.day_n%2][0]]
	b.tick(0.5,first.p+Vector2(40,0))
	t._check(is_instance_valid(b.van) and rest.n.away,"Monday back on shift without a duplicate")
	b.reset()

func _buy_drinks(t,b) -> void:
	var g = t.g
	t._check(g._ask!=null,"offers drinks at the doorstep")
	if g._ask==null: return
	await t._shot("gaseosas_pregunta")
	g._ask_pick(0)
	var shop = g.mostrador
	t._check(g.phase=="compra" and shop.win.get("n")==b.driver,"mobile counter")
	if shop.win.is_empty(): return
	b.tick(20.0,g.player.p)
	t._check(b.phase=="hand","waits for payment")
	g.money = 0
	shop.input("accept")
	t._check(shop.win.bought==0,"cannot buy on credit")
	g.money = 50
	for id in b.DRINKS:
		var old: int = g.stats.get("inv",{}).get(id,0)
		var cash: int = g.money
		shop.input("accept")
		t._check(g.money==cash-shop.goods_catalog[id].price and g.stats.inv.get(id,0)==old+1,"sells "+id)
		if id=="roster":
			await t._frames(18)
			await t._shot("gaseosas_venta")
		shop.input("right")
	shop.input("back")
	t._check(shop.drink() and shop.drink("roster") and is_equal_approx(shop.speed(),1.4),"stronger drink takes priority")
	var bought_at: float = g.clock
	g.clock = bought_at+6.0
	t._check(shop.roster_left()==0.0 and is_equal_approx(shop.speed(),1.25),"coffee still active after six hours")
	g.clock = bought_at
	b.chat()
	if g._ask!=null: g._ask_pick(1)

func _photos(t,b,locker := false) -> void:
	var g = t.g
	var c = b.van
	g.phase = "selfshot"
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.make_current()
	g.hud.play_ui.hide()
	g.player.hide()
	if b.kind=="gaseosas":
		var target: Vector3 = c.global_position + Vector3.UP*1.35
		cam.fov = 48
		var view := Vector3(-4.84,1.41,4.93) if locker else Vector3(5.4,1.25,4.35)
		cam.global_position = target+c.basis*view
		cam.look_at(target)
		await t._shot("gaseosas_descarga" if locker else "gaseosas_camion")
		if locker:
			cam.fov = 57
			target = b.driver.global_position + Vector3.UP*0.91
			cam.global_position = target+c.basis*Vector3(-0.75,0.56,2.32)
			cam.look_at(target)
			await t._shot("gaseosas_claudia")
	for j in ([] if b.kind=="gaseosas" else ([3,4] if locker else [0,1,2,5])):
		var aim: Vector3 = c.global_position + Vector3.UP*1.25
		cam.fov = [55.0,55.0,56.0,60.0,64.0,51.0][j]
		cam.global_position = aim+c.basis*[Vector3(3.88,1.05,4.2),Vector3(3.9,1.45,-4.05),Vector3(4.1,1.28,3.18),Vector3(-3.9,1.32,-3.96),Vector3(-3.12,1.0,3.62),Vector3(-3.49,0.82,-5.7)][j]
		cam.look_at(aim)
		await t._shot(b.kind+"_%d"%j)
	g.player.show()
	g.hud.play_ui.show()
	g.cam.make_current()
	cam.queue_free()
	g.phase = "free"
