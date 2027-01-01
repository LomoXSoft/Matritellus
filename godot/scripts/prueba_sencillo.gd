extends RefCounted

func _next(g) -> void:
	if g.dlg==null: return
	g.dlg.cool = 0
	g.dlg.shown = 10000.0
	g.dialog_advance()

func _through(g) -> void:
	for i in 12:
		if g.dlg==null: break
		_next(g)

func _photo(t,g,name: String) -> void:
	if not t.shots: return
	if g.dlg!=null:
		g.dlg.shown = 10000.0
		g.hud.dlg_text.visible_characters = -1
	await t._frames(8)
	await t._shot("sencillo_"+name)

func _stop(t,g,c,point: Vector2,heading: float) -> void:
	g.player.p = point
	c.place(point,heading)
	g.cam_yaw = heading
	for i in 90:
		await t._frames(1)
		if g.dlg!=null: break

func run(t,g) -> void:
	var m = g.sencillo
	var n = g.named.venancio
	var f = g.fiambre
	var garage = g.garaje_casa
	g.phase = "free"
	g.clock_hold = true
	g.chavisca = false
	g.paseos.on = true
	g.dev_blind = true
	g.dev_trust = false
	g.set_time(10.5)
	g.set_rain(false,1e9)
	g.stats.erase("sencillo_fin")
	f.settle()
	var c = f.cars.get("tanatorio")
	var origin: Vector2 = f.spots().tanatorio.at
	var door: Vector2 = f.tan_door()[1]
	g.rondas.bring_home(n)
	g.folk.meet(n.id)
	g.folk.data[n.id].t = 39
	t._check(not m.available() and not garage.owns("fiambre"),"Below 40, no offer and locked hearse")
	g.folk.data[n.id].t = 40
	g.clock = 14.0
	t._check(m.givers(true).is_empty(),"No afternoon offer")
	g.clock = 10.5
	print("SENCILLO ven ",n.p," post ",door," away ",n.away," visible ",n.visible," time ",g.clock)
	t._check(is_instance_valid(c) and n in m.givers(true),"Venancio at work, 40 friendship")
	var entry: Dictionary = g.registro().una("sencillo")
	t._check(g.registro().estado(entry)=="abierta" and g.registro().linea(entry)[1]==Loc.t("ams_available"),"Mission in the journal")
	if not c: return
	g.hud.play_ui.show()
	var cash: int = g.money
	var thefts: int = f.taken
	var trust: int = g.folk.trust(n.id)
	for k in 3:
		if g.in_car!=null: g._exit_car()
		g.rondas.bring_home(n)
		g.paseos._put(n,door)
		n.away = false
		n.show()
		c.place(origin,f.spots().tanatorio.h)
		f.cars.tanatorio = c
		g.player.p = door+f.tan_out()*2.2
		g.player.sync()
		g.talk_to(n)
		t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("ams_title"),"Normal offer "+str(k))
		if g._ask==null: return
		g._ask_pick(0)
		_through(g)
		t._check(m.active() and m.car==c and n.away and not n.visible,"The actual parked car and only one undertaker")
		if not m.active(): return
		g._enter_car(c)
		g._side_tick(0.1,c.p)
		g.clock = 15.0
		g.rondas.sync()
		t._check(n.away and not n.visible and f.taken==thefts and c.riders[1].is_empty(),"No theft or early passenger at shift change")
		g.clock = 10.5
		if k==2:
			g.hud.toast_slot.hide()
			g.hud._toast_t = 0.0
			g.hud.card_box.clear()
			var start := MapData.nearest_road(origin.lerp(m._destination,0.055))
			var heading: Vector2 = start.u
			if heading.dot(m._destination-start.p)<0: heading = -heading
			c.place(start.p,atan2(heading.x,heading.y))
			g.cam_yaw = c.h
			g.cam_pitch = 0.18
			await t._frames(20)
		else:
			m.crash(c,8.0)
		for j in 14: g._side_tick(0.1,c.p)
		t._check(m._revealed and m._knock_count==3 and (k==2 or m.comfort<100) and g.hud.meter_slot.visible,"Knocks and comfort after an impact or smooth start")
		m._hit = 0.0
		m._speed = Vector2(0,14)
		var prev: float = m.comfort
		m._drive(0.2,m._best)
		t._check(m.comfort<prev,"Heavy braking")
		c.set_speed(Vector2(8,10))
		m._speed = Vector2(0,13)
		prev = m.comfort
		m._drive(0.2,m._best)
		t._check(m.comfort<prev,"Fast corner")
		m._rough = 0.0
		prev = m.comfort
		m._drive(0.2,m._best)
		t._check(m.comfort==prev,"No comfort farming on the same road")
		m._drive(0.2,m._best-2)
		t._check(m.comfort>prev,"Smooth progress")
		c.set_speed(Vector2.ZERO)
		m._speed = Vector2.ZERO
		if k==2:
			await t._frames(18)
			t._check(m.speaking() and g.arrow_far.text=="","Murmur takes precedence over distance readout")
			await _photo(t,g,"viaje")
		var road := MapData.nearest_road(origin.lerp(m._destination,0.58))
		var at: Vector2 = road.p
		var forward: Vector2 = road.u
		if forward.dot(m._destination-at)<0: forward = -forward
		print("SENCILLO stop ",at," remaining ",at.distance_to(m._destination)," / ",m._midpoint)
		await _stop(t,g,c,at,atan2(forward.x,forward.y))
		t._check(g.dlg!=null and m._scene and g.side.stage=="control","Guard stops the car")
		if g.dlg==null: return
		_through(g)
		t._check(g._ask!=null and g._ask.options.size()==3,"Three answers")
		if g._ask==null: return
		if k==2:
			f._crossing()
			t._check(not m._officer.is_barking(),"No ambient chatter from the officer")
			await _photo(t,g,"control")
			if t.shots:
				var face: Vector2 = g.cam.unproject_position(m._officer.global_position+Vector3.UP*1.52)
				t._check(not g.hud.answers_spot(face),"Answer box leaves the guard visible")
		prev = m.comfort
		g._ask_pick(k)
		_through(g)
		t._check(not g.hud.answers_left,"Other conversations keep their normal layout")
		t._check(m.answer==["a","b","c"][k] and is_equal_approx(m.comfort,prev+[10,-10,5][k]) and not g.cine_lock,"Distinct consequence and release "+str(k))
		if k==0:
			c._flipped = 1.0
			g._side_tick(0.1,c.p)
			c._flipped = 0.0
			t._check(not m.active() and n.visible and n.state=="fly" and not g.hud.meter_slot.visible,"Rollover ejects Venancio")
		elif k==1:
			g._side_drop()
			t._check(not m.active() and n.visible and not n.away and not c.has_meta("keep"),"Cancellation cleanup")
		if k<2: t._check(g.money==cash and not garage.owns("fiambre"),"No early reward")
	if not m.active(): return
	await _stop(t,g,c,m._destination,0.6)
	t._check(m._scene and g.dlg!=null and g.side.stage=="cementerio","Stopped outside the cemetery")
	if g.dlg==null: return
	_next(g)
	await _photo(t,g,"sepultura")
	_through(g)
	t._check(g.side.stage=="vuelta" and not c.riders[1].is_empty() and not c.riders[1].has("hat") and n.look_data.hat=="tophat" and not g.cine_lock,"Front seat without his top hat through the roof")
	g._exit_car()
	g._side_tick(0.1,c.p)
	g._enter_car(c)
	g._side_tick(0.1,c.p)
	t._check(not c.riders[1].is_empty(),"Passenger still aboard after re-entry")
	await _stop(t,g,c,m._destination,f.spots().tanatorio.h+PI)
	if g.dlg!=null: await _photo(t,g,"copiloto")
	_through(g)
	t._check(m.done() and not m.active() and g.stats.sencillo_fin.control=="c","Finished with C")
	if not m.done(): return
	m._finish()
	t._check(g.money==cash+150+g.stats.sencillo_fin.confort and g.folk.trust(n.id)==trust+15,"One payment and friendship gain")
	t._check(garage.owns("fiambre") and garage.selected()==garage.DEFAULT and c.riders[1].is_empty(),"Garage reward and no auto-selection")
	t._check(n.visible and not n.away and g.npcs.count(n)==1 and m.givers(true).is_empty(),"One Venancio, offer retired")
	t._check(Loc.t("murmullo_sencillo") in g.chismes.whispers(),"Word spreads")
	for id in ["paca","angelus","venancio"]:
		t._check(g.chismes.said("sencillo",g.named[id])[0][0]==Loc.t("ams_news_"+id),"Personal reaction "+id)
	t._check(g.registro().estado(entry)=="hecha","Journal marked complete")
	var save = g._load_slot(0)
	t._check(save!=null and save.stats.sencillo_fin.control=="c" and "fiambre" in save.stats.garaje.owned and save.money==g.money and save.folk.venancio.t==g.folk.trust(n.id),"Saved choice, vehicle, money and friendship")
	await _photo(t,g,"premio")
	g._horn_cool = 0.0
	g.honk()
	t._check(f._march_until==0,"Stock hearse keeps its horn")
	g._exit_car()
	g.player.p = garage.gate
	g.player.sync()
	await t._frames(15)
	var panel = garage.panel
	panel.open()
	panel.choose("fiambre")
	var gilt := 0
	for part in panel.model.get_children():
		if not part is MeshInstance3D or not part.mesh: continue
		for i in part.mesh.get_surface_count():
			var mat: Material = part.get_surface_override_material(i)
			if mat is StandardMaterial3D and mat.albedo_color.is_equal_approx(Color("edbd67")): gilt += 1
	t._check(gilt>0,"Exclusive gold detailing")
	await _photo(t,g,"garaje")
	var msg: String = garage.take("fiambre",true)
	panel.close()
	t._check(msg=="" and g.in_car!=null and garage.live==g.in_car and g.in_car.paint==0x482039,"Drive the awarded car out of the garage")
	g._horn_cool = 0.0
	g.honk()
	t._check(f._march_until>0,"Funeral march triggered")
	await t._frames(12)
