extends RefCounted

func _read(g):
	for j in 35:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func run(t) -> void:
	var g = t.g
	var h = g.hipoteca
	var v = g.tenis.viuda
	var picture = preload("res://scripts/lienzos.gd").picture("boda")
	t._check(picture!=null and not preload("res://scripts/catalogo_muebles.gd").PAINTINGS.has("boda"),"Hipoteca | exclusive print")
	g.save_prefix = "user://selftest_hipoteca_"
	g.dev_blind = true
	g.paseos.on = true
	g.weekday = 3
	g.set_time(17.0)
	g.tenis.tick(3)
	g.tenis.tick(0.1)
	g.player.p = v.n.p+Vector2(0,-1.7)
	g.player.sync()
	g.folk.meet("viuda")
	g.folk.meet("divorciado")
	g.folk.played("solteron")
	t._check(not h.available(),"Hipoteca | requires both matches")
	g.folk.played("maite")
	t._check(v.n in h.givers(true) and h.givers(false).is_empty(),"Hipoteca | either opponent and partner")
	if not v.offer(g):
		t._check(false,"Hipoteca | no menu")
		return
	if t.shots:
		picture.get_image().save_png("res://shots/hipoteca_boda.png")
		await t._shot("hipoteca_oferta")
	g._ask_pick(0)
	_read(g)
	t._check(h.active() and g.side.stage=="salida","Hipoteca | accepted from the menu")
	if not h.active(): return
	g.paca_car.place(h.START+Vector2(0,-30),0)
	g._enter_car(g.paca_car)
	h.tick(0.1,g.in_car.p)
	t._check(not h.driver.is_empty(),"Hipoteca | car with a route")
	if h.driver.is_empty(): return
	h._tail(4,h.START+Vector2(0,-140))
	t._check(h.driver.is_empty() and g.side.stage=="salida","Hipoteca | lost suspect")
	g._exit_car()
	g.paca_car.place(h.START+Vector2(0,-30),0)
	h._depart()
	if h.driver.is_empty():
		t._check(false,"Hipoteca | retry")
		return
	if OS.get_cmdline_user_args().has("--ruta-hipoteca"):
		# Keep the observer 25 m behind. Only traffic drives the suspect.
		var old_speed := Engine.time_scale
		Engine.time_scale = 3
		var timer := 0.0
		while not h.driver.is_empty() and timer<100.0:
			var car = h.driver.car
			var dir := Vector2(sin(car.h),cos(car.h))
			g.player.p = car.p-25.0*dir
			g.player.sync()
			await t._frames(3)
			timer += 0.1
		Engine.time_scale = old_speed
		print("HIP drive ",timer," s ",g.side.stage," ",g.player.p)
	else:
		h.driver.car.place(h.END,0)
		h._tail(0.2,h.END+Vector2(0,-25))
	t._check(g.side.stage=="casa" and h.driver.is_empty(),"Hipoteca | destination")
	if g.side.stage!="casa": return
	g._side_drop()
	t._check(not h.active() and g._load_slot(g.slot).stats.hip_etapa=="casa","Hipoteca | checkpoint")
	h.start("free")
	for step in h.FILM:
		if g.side.stage!=step:
			t._check(false,"Hipoteca | wrong checkpoint "+str(g.side))
			return
		var place: Vector2 = h.place()
		var offset := Vector2(8,0) if step=="seguro" else Vector2(-8,0)
		g.player.p = place+offset
		g.player.sync()
		h.tick(0.01,g.player.p)
		var n = g.named.divorciado if step=="casa" else v.n
		var pt: Vector3 = n.global_position+Vector3.UP*1.35
		# Let the same first-person controller position both shots. Projecting
		# immediately after look_at can still read the previous interpolated view.
		var aim := atan2(-offset.x,-offset.y)
		g.cam_yaw = aim + 0.72
		g._fp_pitch = -0.035
		await t._frames(6)
		var facing: Vector3 = -g.cam.global_basis.z
		var angle := facing.angle_to(g.cam.global_position.direction_to(pt))
		t._check(angle > 0.45 and angle < 1.25 and not g.camara.centred(pt,25.0),
			"Hipoteca | %s subject really off-centre (%.3f rad)" % [step, angle])
		h.tick(1.0,g.player.p)
		t._check(g.camara.on and h.focus_time==0 and not g.stats.get("camara",false),
			"Hipoteca | %s no permanent camera, aim needed (on=%s focus=%.3f owned=%s locked=%s centred=%s pos=%s target=%s)" % [
				step, g.camara.on, h.focus_time, g.stats.get("camara",false), g.cine_lock,
				g.camara.centred(pt,25.0), g.cam.global_position, pt])
		g.cam_yaw = aim
		g._fp_pitch = -0.035
		await t._frames(6)
		if t.shots and step=="casa": await t._shot("hipoteca_visor")
		t._check(g.camara.centred(pt,25.0),"Hipoteca | first-person framing "+step)
		h.tick(2.2,g.player.p)
		t._check(g.dlg!=null and not g.camara.on,"Hipoteca | recording "+step)
		if g.dlg==null:
			print("HIP blocked ",g.cam.global_position," ",pt," ",g.cam.unproject_position(pt))
			return
		if t.shots: await t._shot("hipoteca_"+step)
		_read(g)
	for i in 3:
		if i>0:
			g.stats.erase("hip_fin")
			g.stats.hip_etapa = "terraza"
			h.start("free")
		for id in ["viuda","divorciado"]:
			g.folk.data[id].t = 35
			g.folk.data[id].floor = 25
		var money: int = g.money
		var pc: int = g.pc+int(g.stats.get("pc_owed",0))
		g.player.p = h.place()+Vector2(0,3.8)
		g.player.sync()
		h.tick(0.1,g.player.p)
		if t.shots and i==0: await t._shot("hipoteca_terraza")
		_read(g)
		if t.shots and i==0: await t._shot("hipoteca_veredicto")
		t._check(g._ask!=null and g._ask.options.size()==3,"Hipoteca | verdict")
		g._ask_pick(i)
		_read(g)
		h._finish(h.OUTCOMES[i])
		t._check(g.stats.get("hip_fin")==h.OUTCOMES[i] and not h.active() and not h.available() and not g.stats.has("hip_etapa"),"Hipoteca | resolved "+str(i))
		t._check(g.folk.trust("viuda")==[50,30,45][i] and g.folk.trust("divorciado")==[30,50,45][i],"Hipoteca | trust "+str(i))
		t._check(g.money==money+50 and g.pc+int(g.stats.get("pc_owed",0))==pc+5 and g.muebles.state.items.filter(func(p): return p.sku=="boda").size()==1,"Hipoteca | paid once + wedding portrait")
		t._check(g._load_slot(g.slot).stats.get("hip_fin")==h.OUTCOMES[i] and Loc.t("murmullo_hipoteca") in g.chismes.whispers(),"Hipoteca | saved ending")
	g.player.p = Vector2.ZERO
	g.player.sync()
	await t._frames(10)
	g.tenis.tick(3)
	g.tenis.tick(0.1)
	t._check(v.sports and not v.n.away and not g.camara.on and not g.cine_lock,"Hipoteca | routine restored")
