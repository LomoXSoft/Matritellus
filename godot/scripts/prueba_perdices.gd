extends RefCounted

func _tap(g,h,p: Vector2,finger: bool) -> void:
	var e
	if finger:
		e = InputEventScreenTouch.new()
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = h.get_global_transform()*(h.board()*p)
	g._unhandled_input(e)

func _axis(g,axis: JoyAxis,value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	g._unhandled_input(e)

func _capture(t,id: String) -> void:
	if t.shots:
		await t._shot("perdices_"+id)

func _hang_up(g) -> void:
	for i in 12:
		if g.dlg==null:
			return
		g.dlg.cool = 0
		g.dialog_advance()

func _visits(t,g,park,n) -> void:
	g.weekday = 1
	for where in ["coffee","shop","centre"]:
		g.set_time({"coffee":9.5,"shop":11.0,"centre":12.0}[where])
		park.sync_visit(true)
		park.update_post()
		t._check(park.venue==where and not park.at_pond and park.zone.visible,"morning destination "+where)
		if where=="shop":
			t._check(n.away and not n.visible and n not in g.mapa_vistas.people(1),"shop beyond the playable area")
		else:
			t._check(not n.away and n.p.distance_to(park._spot(where))<1.0,"hunter reaches "+where)
			if where=="coffee":
				t._check(park._coffee!=null and park._coffee.visible and n.still,"coffee in hand at Rize")
			else:
				t._check(g.rondas.at_centre(n) and n.walker and not park._coffee.visible,"walks in the day centre garden")
			g.player.p = n.p+Vector2(-0.74,1.75)
			g.player.sync()
			if t.shots:
				var eye: Vector2 = n.p+(Vector2(-1.85,3.8) if where=="coffee" else Vector2(-1.85,5.7))
				await t._frames(22)
				g.phase = "selfshot"
				g.player.visible = false
				g.hud.play_ui.hide()
				var fov: float = g.cam.fov
				g.cam.fov = 49
				g.cam.position = MapData.at(eye,1.62)
				g.cam.look_at(MapData.at(n.p,1.05))
				await _capture(t,where)
				if where=="coffee":
					park._cycle = 2.8
					park._breakfast(0)
					await _capture(t,"sorbo")
				g.cam.fov = fov
				g.phase = "free"
				g.hud.play_ui.show()
				g.player.visible = true
			g.talk_to(n)
			t._check(g._ask!=null,"invitation at "+where)
			if g._ask:
				g._ask_pick(2)
		g.player.p = park.POST
		g.player.sync()
		park.update_post()
		g.interact()
		t._check(g.phone_call!=null and g.phone_call.npc==n.id and g.dlg!=null and g.dlg.lines[0] in Loc.t("caza_llama_"+where),"call from "+where)
		_hang_up(g)
		t._check(g.phase=="perdices" and g.phone_call==null and not g.player.phone and park.at_pond and not n.away and n.p==park.HIDE and not g.rondas.at_centre(n),"same hunter returns from "+where)
		if g.phase!="perdices":
			return
		park.hunt.close()
		g.dev_blind = false
		park.sync_visit(true)
		t._check(park.at_pond and n.p==park.HIDE,"no departure in front of player")
		g.dev_blind = true
		g.player.p = g.world.plaza.spot(-3,6)
		g.player.sync()
		park.sync_visit(true)
		t._check(park.venue==where and g.named.saturnino==n,"resumes "+where)
	g.weekday = 5
	g.set_time(10.75)
	park.sync_visit(true)
	t._check(park.venue=="shop" and n.away,"Saturday trip to hunting shop")
	g.weekday = 6
	g.set_time(12)
	park.sync_visit(true)
	t._check(park.venue=="town" and not g.rondas.at_centre(n),"closed centre on Sunday")
	g.weekday = 0
	g.set_time(9.25)
	park.sync_visit(true)
	t._check(park.venue=="town" and n.walker,"closed cafe on Monday")

func run(t,g) -> void:
	g.save_prefix = "user://selftest_perdices_"
	g.slot = 0
	var park = g.vecinos_patos
	var n = park.hunter
	g.phase = "free"
	g.chavisca = false
	g.dev_blind = true
	g.hud.play_ui.show()
	g.weekday = 0
	g.set_time(9.25)
	g.comunidad.data().met.erase(n.id)
	park.sync_visit(true)
	t._check(park.at_pond and n.p==park.HIDE and not n.walker,"first morning at pond")
	g.player.p = park.HIDE+Vector2(1.7,0)
	g.player.sync()
	await t._frames(8)
	t._check(not park.zone.visible and g.mapa_vistas.open_game("perdices")==null,"no post or map entry before meeting")
	g.talk_to(n)
	t._check(g.dlg!=null and not g.comunidad.met(n.id),"introduction before unlock")
	_hang_up(g)
	t._check(g.comunidad.met(n.id),"meeting saved in Comunidad")
	t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("caza_ir"),"first invitation immediately after meeting")
	if g._ask:
		g._ask_pick(2)
	g.player.p = g.world.plaza.spot(-3,6)
	g.player.sync()
	park.sync_visit(true)
	t._check(not park.at_pond and n.walker and not n.still and n.p.distance_to(g.player.p)<18 and n.y==0,"morning town route")
	var home: Vector2 = n.p
	await t._frames(100)
	t._check(n.p.distance_to(home)>0.1 and n.state=="idle","walks in town")
	t._check(g.mapa_vistas.open_game("perdices")==park.zone.p and g.mapa_vistas.where(n)!=park.zone.p,"map distinguishes hunt from walking hunter")
	g.player.p = park.POST+Vector2(0.65,0.97)
	g.player.h = -2.55
	g.player.sync()
	if t.shots:
		g.cam_fixed = [MapData.at(park.POST+Vector2(7.5,3.8),4.15),MapData.at(park.POST,1.52)]
		g.cam_pos = g.cam_fixed[0]
		g.cam_look = g.cam_fixed[1]
	await t._frames(15)
	t._check(park.zone.visible and g._activity_here()==park and g.hud.prompt.text==g.hud.as_shown(g.hud.prompt,Loc.t("caza_puesto")),"hunt prompt in empty hide")
	await _capture(t,"puesto")
	g.target_npc = n
	park.use_stop()
	t._check(g.phone_call==null and not park.at_pond,"hunter needed by a mission cannot be summoned")
	g.target_npc = null
	g.interact()
	t._check(g.dlg!=null and g.phone_call!=null and g.player.phone and g.dlg.lines[0] in Loc.t("caza_llama_town"),"phone call before hunt")
	var call = g.phone_call
	park.use_stop()
	t._check(g.phone_call==call and park.hunt==null,"cannot interrupt a call with another")
	if g.dlg:
		g.dlg.cool = 0
		g.dialog_advance()
	await _capture(t,"llamada")
	g.cam_fixed = null
	_hang_up(g)
	t._check(g.phase=="perdices" and park.hunt!=null and park.hunt.screen=="ready" and not park.zone.visible and park.at_pond and n.p==park.HIDE,"call ends and hunter joins the hunt")
	if g.phase!="perdices":
		return
	park.hunt.close()
	g.player.p = g.world.plaza.spot(-3,6)
	g.player.sync()
	park.sync_visit(true)
	await t._frames(16)
	t._check(g.phase=="free" and n.walker and n.p.distance_to(park.POST)>100,"return to town after the hunt")
	await _visits(t,g,park,n)
	g.player.p = Vector2(-177.86,-1486.5)
	g.player.sync()
	t._check(g._activity_here()==null and park.can_feed(),"duck feeding stays clear of circle")
	g.player.p = n.p+Vector2(1.4,0)
	g.player.sync()
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("caza_ir"),"hunt invitation in town")
	if not g._ask:
		return
	g.set_time(15.1)
	park.sync_visit(true)
	t._check(not park.at_pond,"conversation prevents relocation")
	g._ask_pick(2)
	park.sync_visit(true)
	t._check(park.at_pond and n.p==park.HIDE and n.state=="busy" and not n.walker,"same hunter returns in afternoon")
	g.player.p = park.HIDE+Vector2(1.52,0)
	g.player.sync()
	g.chavisca = true
	await t._frames(6)
	t._check(not park.zone.visible and g._activity_here()==null and g.mapa_vistas.open_game("perdices")==park.zone.p,"afternoon keeps map pin and lets Saturnino talk")
	g.talk_to(n)
	t._check(g._ask!=null,"hunt also available in Golismeo")
	g.chavisca = false
	if not g._ask:
		return
	g._ask_pick(0)
	var h = park.hunt
	if not h:
		t._check(false,"missing hunt")
		return
	t._check(g.phase=="perdices" and h.visible and h.screen=="ready","hunt launched from pond")
	await t._frames(18)
	g.set_physics_process(false)
	g.stats.pc_on = true
	var cash: int = g.money
	var civic: int = g.pc
	h.rng.seed = 152
	await _capture(t,"inicio")
	g._input_lock = 0
	_tap(g,h,h.START.get_center(),false)
	t._check(h.screen=="field" and h.shots==0,"start with mouse")
	for i in 41:
		h.tick(0.05)
	if h.birds.is_empty():
		t._check(false,"first flush")
		return
	_tap(g,h,h.birds[0].p,false)
	t._check(h.hits==1 and h.shots==1 and h.shells==1 and h.score==100,"left click hits first partridge")
	for i in 26:
		h.tick(0.05)
	_tap(g,h,h.birds[0].p,true)
	t._check(h.hits==2 and h.shells==0 and h.reload_time>0 and h.touch,"direct touch, second shell triggers reload")
	for i in 20:
		h.tick(0.05)
	_tap(g,h,Vector2(270,310),true)
	t._check(h.shots==2 and h.reload_time>0,"reload blocks firing")
	for i in 27:
		h.tick(0.05)
	t._check(h.shells==2 and h.birds.size()==2,"first pair and full reload")
	h.aim = Vector2(618,311)
	_axis(g,JOY_AXIS_LEFT_X,0.8)
	h.tick(0.05)
	_axis(g,JOY_AXIS_LEFT_X,0.0)
	t._check(h.aim.x>630 and h.pad,"left stick aims")
	await _capture(t,"pareja")
	h.aim = h.birds[0].p
	_axis(g,JOY_AXIS_TRIGGER_RIGHT,1.0)
	for i in 5:
		h.tick(0.05)
	_axis(g,JOY_AXIS_TRIGGER_RIGHT,0.85)
	_axis(g,JOY_AXIS_TRIGGER_RIGHT,0.0)
	t._check(h.shots==3 and h.hits==3,"one shot per trigger press")
	await _capture(t,"mando")
	if not h.birds.is_empty():
		h.aim = h.birds[0].p
		var e := InputEventJoypadButton.new()
		e.button_index = JOY_BUTTON_A
		e.pressed = true
		g._unhandled_input(e)
	t._check(h.hits==4 and h.shots==4,"controller face button")
	await _capture(t,"racha")
	var sunset := false
	var flights := []
	for i in 1600:
		h.tick(0.05)
		if h.screen=="results":
			break
		if h.wave>=6 and h.birds.size()==2 and flights.size()==h.wave-6:
			flights.append(h.birds[0].duration)
		if not sunset and h.wave==10 and h.birds.size()==2 and h.birds[0].age>1.1:
			sunset = true
			await _capture(t,"ocaso")
		if h.wave==10 and not sunset:
			continue
		if h.birds.size()>0 and h.birds[0].age>0.85 and h.shells>0 and h.kick<=0:
			_tap(g,h,h.birds[0].p,true)
	t._check(flights.size()==5 and flights[0]>flights[1] and flights[1]>flights[2] and flights[2]>flights[3] and flights[3]>flights[4] and flights[4]<2.3,"five increasingly fast pairs at sunset")
	t._check(h.screen=="results" and h.hits==20 and h.shots==20 and h.record and h.score==3250 and h.score==h.best(),"complete three stands and store high score")
	t._check(h.new_badge and g.stats.get("rey_del_coto",false) and g.money==cash+50 and g.pc==civic+5,"perfect hunt pays and earns the badge")
	await _capture(t,"resultado")
	var best: int = h.best()
	var slot = g._load_slot(g.slot)
	t._check(slot!=null and slot.stats.get("chismes",[]).any(func(item):return item.id=="perdices"),"A paid hunt queues town gossip before saving")
	t._check(slot!=null and int(slot.stats.get("perdices_best",0))==best and slot.stats.get("rey_del_coto",false) and int(slot.stats.get("perdices_dia",-1))==g.day_n and int(slot.money)==g.money and int(slot.pc)==g.pc,"record, trophy, balances and daily lock on disk")
	h.tick(0.6)
	_tap(g,h,h.START.get_center(),true)
	t._check(h.screen=="field" and h.score==0 and h.shells==2 and h.hits==0,"touch replay")
	_tap(g,h,h.LOAD_BUTTON.get_center(),true)
	t._check(h.reload_time==0 and h.shells==2 and h.shots==0,"full reload button is inert")
	for i in 45:
		h.tick(0.05)
	_tap(g,h,h.birds[0].p,true)
	for i in 6:
		h.tick(0.05)
	t._check(h.can_top_up() and h.birds.is_empty() and h.wait>0,"can reload between flushes")
	await _capture(t,"recarga")
	_tap(g,h,h.LOAD_BUTTON.get_center(),true)
	t._check(h.reload_time==h.TOP_UP and h.TOP_UP<h.RELOAD and h.shells==1 and h.shots==1,"one shell reload is quicker")
	h.tick(0.2)
	_tap(g,h,h.LOAD_BUTTON.get_center(),false)
	t._check(h.reload_time<h.TOP_UP and h.shots==1,"repeat click does not restart timer")
	for i in 6:
		h.tick(0.05)
	h.tick(0.04)
	t._check(h.shells==1 and h.reload_time>0,"still loading at 540 ms")
	h.tick(0.02)
	t._check(h.shells==2 and h.reload_time==0 and h.wait>0 and h.streak==1 and h.score==100,"ready before next flush, streak preserved")
	for i in 12:
		h.tick(0.05)
	for device in ["mouse","keyboard","pad"]:
		h.shells = 1
		if device=="mouse":
			_tap(g,h,h.LOAD_BUTTON.get_center(),false)
		elif device=="keyboard":
			var key := InputEventKey.new()
			key.physical_keycode = KEY_R
			key.pressed = true
			g._unhandled_input(key)
		else:
			var button := InputEventJoypadButton.new()
			button.button_index = JOY_BUTTON_X
			button.pressed = true
			g._unhandled_input(button)
		t._check(h.reload_time==h.TOP_UP,device+" manual reload")
		_tap(g,h,Vector2(490,320),false)
		t._check(h.shots==1 and h.shells==1,device+" cannot fire mid-reload")
		for i in 12:
			h.tick(0.05)
	h.start()
	h.hits = 20
	h.shots = 20
	h._finish()
	t._check(not h.new_badge and h.earned==Vector3i.ZERO and g.money==cash+50 and g.pc==civic+5,"free replay cannot repeat money, points or badge")
	g.day_n += 1
	h.start()
	for i in 1700:
		h.tick(0.05)
	t._check(h.screen=="results" and h.hits==0 and not h.record and best==h.best(),"escaped birds end the game without changing record")
	t._check(not h._paid_today() and g.money==cash+50 and g.pc==civic+5,"empty hunt leaves tomorrow's prize available")
	for test in [[4,0,0],[5,10,1],[9,10,1],[10,20,2],[12,20,2],[13,35,3],[14,35,3],[15,50,5],[20,50,5]]:
		var tier: Vector3i = h.prize(test[0])
		t._check(tier.y==test[1] and tier.z==test[2],"prize at %d birds"%test[0])
	g.stats.erase("pc_on")
	g.stats.erase("rey_del_coto")
	var owed: int = g.stats.get("pc_owed",0)
	h.start()
	h.hits = 10
	h.shots = 14
	h._finish()
	t._check(g.money==cash+70 and g.pc==civic+5 and g.stats.get("pc_owed",0)==owed+2,"next day pays and banks early civic points")
	h.start()
	h.hits = 20
	h.shots = 21
	h._finish()
	t._check(not g.stats.has("rey_del_coto"),"one missed shot disqualifies a full bag")
	h.start()
	h.hits = 20
	h.shots = 20
	h._finish()
	t._check(h.new_badge and g.money==cash+70 and g.stats.get("pc_owed",0)==owed+2,"badge still obtainable after daily payout")
	g.chavisca = true
	g.day_n += 1
	h.start()
	h.hits = 13
	h.shots = 16
	h._finish()
	t._check(g.money==cash+105 and g.stats.get("pc_owed",0)==owed+2 and g.pc==civic+5,"Golismeo pays cash without story points")
	g.chavisca = false
	h.tick(0.6)
	_tap(g,h,h.BACK.get_center(),true)
	t._check(g.phase=="free" and not h.visible and g.hud.play_ui.visible,"return to park")
	g.set_physics_process(true)
	g.set_time(21.1)
	park.sync_visit(true)
	t._check(not park.at_pond and n.walker and g.named.saturnino==n,"evening returns to town without a duplicate")
