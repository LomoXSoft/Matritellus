extends RefCounted

func reply(t,g,which: int,key: String) -> void:
	var a: Array = Loc.t("gp_"+key)
	t._check(g._ask!=null and g._ask.options.size()==2 and g._ask.options[which][0]==a[which+1],"Choice "+key)
	if g._ask==null: return
	g._ask_pick(which)
	t._check(g.dlg!=null and g.dlg.lines[0]==a[3+which],"Answer "+key)
	await t._skip_dialog(false)

func intro(t,g,shots:=false,keys:=0,how:=1) -> void:
	if shots: await t._shot("porton_paca")
	await reply(t,g,keys,"keys")
	t._check(g.escenas.on and g.cine_lock,"Paca points at the gate")
	if shots:
		g.dlg.cool = 0
		g.dialog_advance()
		g.dlg.cool = 0
		g.dialog_advance()
		g.dlg.cool = 0
		g.dialog_advance()
		await t._shot("porton_puerta")
	await t._skip_dialog(false)
	if shots: await t._shot("porton_como")
	await reply(t,g,how,"how")
	await t._skip_dialog(false)
	t._check(g.porton.pending() and g.target==g.garaje_casa.gate and g.target_npc==null and not g.cine_lock,"Garage objective before Loli")

func facing_coop(g) -> bool:
	var c = g.paca_car
	var forward := Vector2(sin(c.h),cos(c.h))
	return forward.dot(g.places.coop.p-c.p)>0.0 and cos(g.cam_yaw-c.h)>0.99

func drive(t,g,shots:=false) -> void:
	var ui = g.garaje_casa.panel
	var helper = preload("res://scripts/prueba_garaje_casa.gd").new()
	helper._gate(g)
	await t._frames(4)
	g.interact()
	t._check(ui.visible and ui.id=="z15","First visit opens Paca’s Z15")
	if not ui.visible: return
	if shots: await t._shot("porton_garaje")
	ui.action("right")
	t._check(ui.id!="z15","Free to look around")
	ui.action("back")
	t._check(g.porton.pending() and g.porton.parked,"Leaving does not advance")
	await t._frames(4)
	helper._gate(g)
	g.interact()
	if not ui.visible: return
	var filming := OS.get_cmdline_user_args().has("--porton-video") and not shots
	if filming:
		await t.get_tree().create_timer(0.35).timeout
		print("PORTON IN ",Engine.get_frames_drawn())
		await t.get_tree().create_timer(2.5).timeout
	ui.action("ok")
	t._check(not ui.visible and g.porton.van!=null and g.in_car==g.paca_car,"Opening shot")
	if g.porton.van==null: return
	var speed: float = g.escenas.speed
	g.escenas.speed = 0.0 if shots else (1.0 if filming else 8.0)
	if shots:
		for i in [0.8,1.9,2.52,3.09]:
			g.escenas._t = i
			await t._shot("porton_sale"+str(int(round(i*100))))
		g.escenas.speed = 1.0
	for i in 200:
		if not g.escenas.on: break
		await t._frames(1)
	g.escenas.speed = speed
	if filming:
		await t.get_tree().create_timer(3.0).timeout
		print("PORTON OUT ",Engine.get_frames_drawn())
	t._check(g.porton.van==null and not g.cine_lock and not g.porton.parked and g.paca_car.visible and g.in_car==g.paca_car,"Van and control restored")
	t._check(g.garaje_casa.house.fronts[0].shutter.rotation.x==0 and g.target_npc==g.named.loli and g.target==g.named.loli.p and g.hud.obj_text.text==Loc.t("obj_coop"),"Shutter closed, normal drive to the co-op")
	t._check(facing_coop(g),"Van and camera face the cooperative after the cut")
	MapData.update_route(g.paca_car.p)
	var route := MapData.route_pts
	var forward := Vector2(sin(g.paca_car.h),cos(g.paca_car.h))
	var right := Vector2(-forward.y,forward.x)
	var road := MapData.nearest_road(g.paca_car.p)
	t._check(right.dot(g.paca_car.p-road.p)>0.0,"Outbound lane free at the opening")
	if filming:
		print("PORTON positions: van ",g.paca_car.p," Paca ",g.named.paca.p," garage ",g.garaje_casa.gate)
	var first_leg := Vector2.ZERO
	for point in route:
		first_leg = point-g.paca_car.p
		if first_leg.length()>4.0: break
	t._check(forward.dot(first_leg)>0.0,"First stretch of the GPS route is ahead %s / %s"%[forward,first_leg])
	if shots:
		await t.get_tree().create_timer(0.52).timeout
		await t._shot("porton_calle")

func run(t,g) -> void:
	g.menu.close()
	g.chavisca = false
	g.save_prefix = "user://selftest_porton_"
	g.slot = 0
	g.weekday = 0
	g.set_time(9.0)
	g.start_game(0)
	g.player.p = g._home_pavement
	g.player.sync()
	var p = g.named.paca
	p.p = g.player.p+g._start.u*2.3
	p.home = p.p
	p.sync()
	await t._frames(30)
	if t.shots: await t.get_tree().create_timer(4.0).timeout   # Let the opening street plate clear.
	t._check(g.porton.parked and not g.paca_car.visible and not g.paca_car.collision_layer,"No van out on the street")
	g.folk.meet("paca")
	g.talk_to(p)
	await t._skip_dialog()
	await intro(t,g,t.shots)
	var slot = g._load_slot(0)
	t._check(slot.stats.get("gar_paca","")=="porton" and g.steps[slot.si].id=="loli","Garage saved")
	g._continue(0)
	await t._frames(20)
	t._check(g.porton.parked and g.porton.pending() and g.in_car==null and g.target==g.garaje_casa.gate,"Resumes on foot")
	await drive(t,g,t.shots)
	if g.in_car==null: return
	t._check(g._load_slot(0).stats.get("gar_paca","")=="hecho","Saved after exit")
	g._exit_car()
	var a = g.garaje_casa
	var helper = preload("res://scripts/prueba_garaje_casa.gd").new()
	helper._gate(g)
	await t._frames(5)
	a.panel.open()
	a.panel.action("ok")
	t._check(g.in_car==g.paca_car and not g.escenas.on and g.porton.van==null,"No repeat on recall")
	t._check(facing_coop(g),"Recall on the way to Loli still faces the cooperative")
	g._exit_car()
	g.stats.erase("gar_paca")
	g.start_game(0)
	g.talk_to(p)
	await t._skip_dialog()
	await intro(t,g,false,1,0)
	g.talk_to(p)
	t._check(g.dlg!=null and g.dlg.lines[0]==Loc.t("gp_reminder"),"Paca points you back to the P")
	await t._skip_dialog(false)
	g.talk_to(g.named.loli)
	t._check(g.dlg!=null and g.dlg.lines[0]==Loc.t("gp_loli") and not g.world.coop.gate_open,"No oil before the van")
	await t._skip_dialog(false)
	g.stats.erase("gar_paca")
	g.start_game(0)
	helper._gate(g)
	a.panel.open()
	a.panel.action("ok")
	t._check(g.porton.van!=null and g._load_slot(0).stats.get("gar_paca","")=="hecho","Garage before mission also saves the first trip")
	g._continue(0)
	await t._frames(5)
	t._check(g.porton.van==null and not g.cine_lock and g.in_car==null and g.paca_car.visible and g.garaje_casa.house.fronts[0].shutter.rotation.x==0.0,"Reload mid-shot clears the camera and gate")
	if g.in_car!=null: g._exit_car()
	g.talk_to(p)
	await t._skip_dialog()
	t._check(not g.porton.pending() and g.target_npc==g.named.loli and g._ask==null,"No second tutorial for an early driver")
	g.stats.erase("gar_paca")
	g.start_game(g._idx("loli"))
	t._check(not g.porton.pending() and g.in_car==g.paca_car and g.target_npc==g.named.loli,"Old save unaffected")
	t._check(facing_coop(g),"Resume on the way to Loli faces the cooperative")
