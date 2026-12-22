extends RefCounted

func _open(b) -> bool:
	return b.body.hatch.position.z < -1.0 if b.kind=="primo" else b.body.hatch.rotation.y < -1.0

func _closed(b) -> bool:
	return b.body.hatch.position.z == 0.0 if b.kind=="primo" else b.body.hatch.rotation.y == 0.0

func run(t, primo := false) -> void:
	var g = t.g
	var b = g.traffic.primo if primo else g.traffic.brofost
	var second = g.traffic.brofost if primo else g.traffic.primo
	var day := 1 if primo else 0
	g.traffic.clear()
	g.traffic._spawn_t = 9999
	g.clock_hold = true
	g.day_n = day
	g.set_time(9.53)
	g.dev_blind = true
	b.addresses()
	var language: String = Loc.lang
	for lang in ["es","en","pt","br","it","ja"]:
		Loc.lang = lang
		var lines: Array = Loc.t(b.kind+"_charla")
		t._check(Loc.t(b.kind+"_driver")!=b.kind+"_driver" and lines.size()==6 and lines.all(func(topic): return topic.size()==3),lang+" driver and stories")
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
	t._check(b.phase=="unload" and g.cars.has(c) and b.driver.visible and (b.fridge==null if primo else b.fridge.playing),"arrives, gets out and uses the right equipment")
	if b.phase!="unload": return
	g.player.p = b._beside(1.0)+first.u*5
	g.player.sync()
	if t.shots: await _photos(t,b)
	for i in range(Engine.physics_ticks_per_second*7):
		await g.get_tree().physics_frame
		if b.phase=="locker" and b.timer>=1.2: break
	t._check(b.box.visible and _open(b),"locker opens and box comes out")
	if t.shots: await _photos(t,b,true)
	for i in range(Engine.physics_ticks_per_second*6):
		await g.get_tree().physics_frame
		if b.phase=="hand": break
	t._check(b.phase=="hand" and b.driver.is_barking() and _closed(b),"goes to door, announces delivery")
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
		t._check(g.dlg!=null and g.dlg.from==b.driver and not b.driver.is_barking() and b.driver.shown_name()==Loc.t(b.kind+"_driver"),"driver introduces himself in the usual dialogue")
		if g.dlg!=null:
			g.dlg.shown = 1000.0
			g.hud.dlg_text.visible_characters = -1
			await t._shot(b.kind+"_charla")
			for i in 8:
				if g.dlg==null: break
				g.dlg.cool = 0.0
				g.dialog_advance()
			t._check(g.dlg==null and not b.taken,"chat ends without taking the van")
	g.player.p = b._beside(1.28)
	g.player.sync()
	await t._frames(8)
	t._check(g.near_car==c and b.parked(c),"steal prompt during handoff")
	var steals := int(g.stats.get("com_steals",0))
	g.interact()
	await t._frames(5)
	t._check(g.in_car==c and b.taken and int(g.stats.get("com_steals",0))==steals+1 and (b.fridge==null or not b.fridge.playing),"theft, no duplicate")
	if g.in_car!=c: return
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
	g.clock = 8.95
	b.tick(0.1,g.player.p)
	t._check(not is_instance_valid(b.van),"no van before nine")
	g.day_n = 1-day
	g.clock = 10.5
	t._check(b.days[g.day_n][b._slot()]==("constitucion_71" if primo else "constitucion_75"),"different customers on alternate days")
	g.clock = 14.15
	var bar: Dictionary = b.stops.bar
	b._spawn(bar.p,bar.u)
	b.goal = bar
	b.slot = b._slot()
	b._arrive()
	for i in 100: b.tick(0.05,bar.p)
	t._check(b.phase=="lunch" and not b.box.visible,"lunch beside terrace")
	for i in 400: b.tick(0.05,b.driver.p)
	t._check(b.finished and b.told==(1 if primo else 3) and not b.driver.is_barking(),"one aside from Santi or a whole story from Nicasio")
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
	t._check(b.phase=="driving" and b.goal.id==("stana_16" if primo else "romero_35b") and not b.driver.visible,"back on the afternoon route")
	g.clock = 21.0
	b.tick(0.05,bar.p+Vector2(100,0))
	t._check(not is_instance_valid(b.van) and not g.traffic.list.any(func(e): return e.has("delivery")),"off shift out of view")

	# An occupied entry must send the van further up the street.
	g.day_n = day+2
	g.clock = 9.53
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
	t._check(b.fridge==null if primo else b.fridge.bus=="SFX" and b.fridge.playing,"only refrigerated deliveries have a cooler")
	for i in 400: b.tick(0.05,first.p+Vector2(12,0))
	t._check(b.phase=="wait" and not b.driver.visible and (b.fridge==null or not b.fridge.playing) and not b.box.visible,"returns to the cab")
	g.clock = 10.3
	b.tick(0.05,first.p)
	t._check(b.phase=="driving" and b.goal.id==b.days[day][1] and g.traffic.list.size()==1 and (b._on_street() or b.entry.route.back()==b.goal.b),"leaves for the next order without duplicating the van")
	b.reset()

func _photos(t,b,locker := false) -> void:
	var g = t.g
	var c = b.van
	g.phase = "selfshot"
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.make_current()
	g.hud.play_ui.hide()
	g.player.hide()
	for j in ([3,4] if locker else [0,1,2,5]):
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
