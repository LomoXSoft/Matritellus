extends RefCounted


func at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	g.olivas.tick()

func skip(g, count := 55) -> void:
	for i in count:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_olivas_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	var q = g.olivas
	var ui = q.panel
	t._check(not q.available(),"Locked before the archive")
	g._dev_side("olivas")
	g.eventos.set_paused(true)
	g.fondo_casa.ocio_quiet = true
	g.diario.clear()
	g.weekday = 1
	g.set_time(10.5)
	q.tick()
	t._check(q.available() and not q.owns(),"Story opens via Eusebio")
	g.stats.agenda_llamada = true
	t._check(Loc.t("ol_toca") not in q._offer_lines() and Loc.t("ol_no_coger")[0] in q._offer_lines(),"Experienced callers get the joke without the explanation")
	g.stats.erase("agenda_llamada")
	g.stats.ol_hato = true
	g.stats.olivas = "hato_primero"
	t._check(q.stage()=="start" and q._offer_lines()==Loc.t("ol_no_coger"),"Buying the kit before meeting Eusebio skips the shop but keeps the joke")
	var solo := {"phone_only":true,"call_tag":"ag_olivas"}
	t._check(g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",solo),"The phone-only harvest row can carry the pin")
	g.stats.agenda_llamada = true
	t._check(not g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",solo),"No extra pin after a previous agenda call")
	g.stats.erase("agenda_llamada")
	g.stats.erase("ol_hato")
	g.stats.erase("olivas")
	g.coop = true
	t._check(not q.available(),"Single player only")
	g.coop = false
	at(g,q.zone.p)
	t._check(g._activity_here()==q,"Olive marker by kiosk")
	await t._frames(8)
	g.hud.toast("")
	g.hud.toast_slot.hide()
	t._check(g.mapa_vistas.games().any(func(row):return row.id=="aceituna" and row.p.distance_to(q.zone.p)<0.2),"Kiosk in minigames map")
	await t._shot("ol_zona")
	g.interact()
	t._check(g.phone_call!=null and g.phone_call.npc=="eusebio" and g.phone_call.lines=="ol_ring","Zone calls Eusebio")
	skip(g,Loc.t("ol_ring").size())
	t._check(g.dlg!=null and Loc.t("ol_toca") in g.dlg.lines and g.dlg.lines[-1]==Loc.t("ol_no_coger")[-1],"First trip teaches the call with Paca's note")
	skip(g,Loc.t("ol_intro").size()+1)
	t._check(g.phone_call!=null and g.dlg!=null and g.dlg.lines[g.dlg.i]==Loc.t("ol_no_coger")[0],"Paca's note is still on the same call")
	if g.dlg!=null:
		g.dlg.cool = 0
		g.dialog_advance()
		g.hud.toast("")
		await t._frames(6)
		await t._shot("ol_no_coger")
	g.NovedadesS.new(g,g.AGENDA).read("com_folk",{"who":"eusebio"})
	skip(g)
	t._check(q.stage()=="shop","Need outfit first (%s)"%q.stage())
	if q.stage()!="shop": return
	g.money = 145
	g._refresh_counts()
	at(g,g.world.real_paso.door_tienda)
	g.interact()
	t._check(ui.visible and ui.page=="shop","El Hato opens")
	if not ui.visible: return
	await t._shot("ol_hato")
	ui.act(0)
	t._check(q.owns() and g.money==100,"One purchase")
	t._check(Loc.t("m_comunidad") in g.hud.toast_label.get_parsed_text(),"The kiosk has not taught the agenda shortcut")
	await t._frames(12)
	await t._shot("ol_aviso")
	g.talk_to(g.named.eusebio)
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.page=="book" and q._offer_lines().is_empty(),"Book in person without repeating the joke")
	ui.close()
	var booth = g.world.avenida_terradas.booth.constitucion
	at(g,booth.at+booth.facing*1.21)
	g.player.h = atan2(-booth.facing.x,-booth.facing.y)
	g.cam_yaw = g.player.h
	g.player.sync()
	await t._frames(6)
	booth.use(g)
	g._choose(0)
	t._check(g.phone_call!=null and g.phone_call.lines=="ol_booth" and not g.player.phone and g.money==100,"Vizum joke only from the payphone, no charge")
	skip(g,2)
	if g.dlg!=null:
		g.dlg.cool = 0
		g.dialog_advance()
		g.hud.toast("")
		await t._frames(6)
		await t._shot("ol_vizum")
	skip(g)
	t._check(ui.visible and ui.page=="book" and not g.stats.get("agenda_llamada",false),"The booth also books without teaching the agenda")
	ui.close()
	g.open_agenda()
	var book = g.menu.libreta
	var row: int = book.rows.find_custom(func(r):return r.get("who","")=="eusebio" and r.has("call_back"))
	t._check(row>=0,"Eusebio has an active phone in the agenda")
	if row<0: return
	t._check(book.rows[row].get("call_tag")=="ag_olivas" and book.rows[row].get("call_label")=="ag_dial_olivas",
		"The harvest is an outgoing call, not a missed call from Eusebio")
	t._check(book.news.has_row("com_folk",book.rows[row]),"Calling about the harvest gets its own pin")
	book._select(row)
	t._check(not g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",book.rows[row]),"Reading the harvest entry clears the pin before calling")
	book.call_focus = true
	book.choosing = true
	book._action()
	t._check(g.stats.get("agenda_llamada",false) and g.phone_call!=null and g.phone_call.lines=="ol_ring","The agenda teaches the shortcut and skips the payphone lines")
	skip(g)
	t._check(ui.visible and ui.page=="book" and not g.paused,"Book over the phone")
	if not ui.visible: return
	var day: int = g.day_n
	var gain: int = g.pc
	await t._shot("ol_reserva")
	ui.act(5)
	if ui.room==null: return
	for i in ui.room.TEAM.size():
		var worker_id: String = ui.room.TEAM[i]
		var original: Dictionary = g.player.look if i==0 else g.named[worker_id].look_data
		var dressed: Dictionary = ui.room.cast[i].look_data
		for accessory in ["glasses","glasses_color","hat","hat_color","earrings"]:
			t._check(dressed.get(accessory)==original.get(accessory),"%s keeps own %s in the grove"%[worker_id,accessory])
	mechanics(t,ui.m.s)
	performance(t,ui.m.s)
	t._check(ui.page=="drive" and g.day_n==day+1 and g.clock==7.5,"Next morning")
	t._check(ui.room.env!=g.env and ui.room.sky_mat!=g.sky_mat and ui.room.sun!=g.sun,"Outdoor viewport does not mutate the town at a checkpoint")
	t._check(ui.room.env.tonemap_mode==g.env.tonemap_mode and ui.room.env.adjustment_saturation==g.env.adjustment_saturation and ui.room.sun.shadow_enabled==g.sun.shadow_enabled and ui.room.luz_fx.level==g.luz_fx.level,"Town graphics settings in the grove")
	t._check(same_light(ui.room,g),"Town light on departure")
	ui.z = -9
	await t._frames(5)
	await t._shot("ol_camino")
	t._check(ui.room.murmur.visible and ui.room.speaker==ui.room.van,"Directions follow Maruja in the van")
	for i in 4:
		ui.side = (ui.order.find(ui.route[i])-1)*2.5
		ui.z = -23.2
		ui.tick(0.01)
	ui.tick(0.02)
	t._check(ui.page=="unload","Follow Maruja to the grove")
	if ui.page!="unload": return
	t._check(ui.tip in Loc.t("ol_gear_gripes"),"Grumbling while unloading the tools")
	# AudioStreamPlayer3D starts on a physics tick, even when screenshots are off.
	await ui.get_tree().physics_frame
	await ui.get_tree().physics_frame
	await t._shot("ol_descarga")
	for i in 6: ui.act(0)
	t._check(ui.page=="role" and g.stats.ol_turno.route,"Tools and checkpoint")
	t._check(not ui.room.murmur.visible,"No speech carried into tool selection")
	await t._shot("ol_clase")
	var fill := 0.0
	var bed_height := 0.0
	for segment in 3:
		if ui.page!="role": return
		ui.act(segment)
		ui.act(4)
		var m = ui.m
		ui.tick(0.01)
		t._check(same_light(ui.room,g),"Town light at start of harvest stretch "+str(segment+1))
		if segment==0:
			field_controls(t,ui)
			t._check(ui.room.bunches[0][2].size()*ui.room.TRIO.size()==15 and m.remaining==100,"Fifteen small olives per branch, same yield")
		t._check(ui.room.fruit_bin.visible==(segment>0) and is_equal_approx(ui.room.load_to,fill),"Trailer keeps previous deliveries during stretch "+str(segment+1))
		if segment==0: await t._shot("ol_ramas")
		var aim: Vector2 = ui._on_paper(ui.room.project(0))
		t._check(ui._aim(aim) and m.aim==0,"Aim at a projected bunch")
		t._check(m.role.values().has(3) and m.role.values().has(0) and m.role.values().has(2) and m.role.values().has(1),"Four unique roles")
		ui.act(3)
		t._check(ui.page=="harvest","May not leave early")
		ui.act(0)
		if segment==0:
			for j in 14: ui.tick(0.05)
		await t._frames(12)
		await t._shot("ol_faena"+str(segment))
		ui._release()
		var exchange: Array = ui.arguments_left.back()
		ui.tip_time = 0
		ui.next_talk = 0
		ui.tick(0.01)
		t._check(ui.tip==exchange.front() and exchange in Loc.t("ol_rows")[segment],"Harvest argument for stretch "+str(segment+1))
		t._check(ui.room.murmur.visible and ui.room.murmur.text==ui.tip.get_slice("/",1) and ui.room.speaker.name==ui.tip.get_slice("/",0),"Bark above the correct worker, without name prefix")
		if segment==0: await t._shot("ol_bronca")
		ui.tick(ui.next_talk+0.01)
		t._check(ui.tip==exchange[1],"Reply stays with its opening line")
		t._check(ui.room.speaker.name==ui.tip.get_slice("/",0) and ui.room.murmur.text==ui.tip.get_slice("/",1),"Same label follows the reply")
		if segment==0:
			await t._shot("ol_replica")
			var remaining_time: float = ui.tip_time
			ui.pause_game()
			ui.tick(5.0)
			t._check(ui.tip_time==remaining_time,"Pause preserves the current murmur")
			ui.pause_game()
			ui.say("player/"+Loc.t("ol_wants")[0],1.0)
			ui.tick(0)
			t._check(ui.room.speaker==ui.room.cast[0],"Supply request anchored to the player")
			ui.next_talk = 6.0
			ui.tick(1.05)
			t._check(not ui.room.murmur.visible,"Expired murmur clears without a page change")
		for i in 20:
			m.hit(i,5,0)
		m.clock = 10
		if segment==0:
			ui.act(3)
			t._check(ui.page=="pull","Switch with two nets")
			if ui.page!="pull": return
			t._check(ui.tip in Loc.t("ol_tugs") and ui.replies.is_empty(),"Moving the nets has its own dialogue")
			var landscape := [ui.room.row[0].position,ui.room.row[1].position,ui.room.tractor.position,ui.room.van.position,ui.room.camera.transform]
			var old_z: float = ui.room.cast[0].position.z
			ui.act(0)
			for i in 39: ui.tick(0.05)
			t._check(landscape==[ui.room.row[0].position,ui.room.row[1].position,ui.room.tractor.position,ui.room.van.position,ui.room.camera.transform],"Landscape and camera stay put during pull")
			t._check(ui.room.cast[0].position.z<old_z-2 and ui.room.nets[0].position.z< -2,"Workers carry their actual nets")
			await t._shot("ol_lenzones")
			for i in 130:
				if ui.page!="pull": break
				ui.tick(0.05)
			t._check(ui.page=="harvest" and m.remaining==100,"Next tree")
			t._check(is_equal_approx(ui.room.nets[0].position.z,ui.room.row[1].position.z),"Nets reach the next tree")
			for i in 19: m.hit(i,5,0)
		m.clock = 0
		ui.tick(0.05)
		t._check(ui.page=="dump","Unload before break")
		if ui.page!="dump": return
		t._check(ui.tip in Loc.t("ol_tip_gripes")[segment] and ui.replies.is_empty(),"Trailer dialogue for delivery "+str(segment+1))
		t._check(is_equal_approx(ui.room.load_from,fill) and ui.room.load_to>fill,"Cargo increases on delivery "+str(segment+1))
		fill = ui.room.load_to
		ui.tick(1.33)
		if segment==0:
			await t._shot("ol_vertido")
			if t.shots:
				ui.say(Loc.t("ol_tip_gripes")[0][1])
				await t._shot("ol_vertido_maruja")
		ui.tick(maxf(0,2.60-ui.elapsed))
		t._check(ui.room.fruit_bin.visible and ui.room.load_top.position.y>bed_height,"Basket tipped into trailer "+str(segment+1))
		bed_height = ui.room.load_top.position.y
		await t._shot("ol_carga"+str(segment+1))
		if ui.page=="dump": ui.act(0)
		if segment==0:
			ui.tick(0)
			await t._shot("ol_almuerzo")
			t._check(ui.room.speaker==ui.room.cast[2] and ui.room.murmur.visible,"Paca speaks at breakfast")
			if t.shots:
				# Keep the newspaper photograph free of dialogue.
				ui.room.murmur.layers = 0
				await RenderingServer.frame_post_draw
				var img: Image = ui.world.get_texture().get_image()
				ui.room.murmur.layers = 1
				img.resize(552,311,Image.INTERPOLATE_LANCZOS)
				img.get_region(Rect2i(0,16,552,278)).save_png("res://shots/ol_prensa.png")
		if segment==1:
			await t._shot("ol_comida")
			for i in 6:
				ui.flash = 0
				ui.marker = 0.5
				ui.act(0)
			t._check(m.s.bonus==12,"Lunch restores energy")
		if segment<2:
			for i in 15:
				if ui.page=="role": break
				ui.act(0)
			t._check(ui.page=="role" and g.stats.ol_turno.part==segment+1,"Meal checkpoint")
	if ui.page=="return": ui.act(0)
	t._check(ui.page=="mill","Arrival at co-op")
	ui.tick(0)
	t._check(ui.room.co.visible and not ui.room.land.visible,"Cooperative yard replaces the orchard at the scales")
	t._check(ui.room.lit_hour==19.75 and g.clock==15.0,"Evening at the scales preserves the last checkpoint clock")
	g.apply_daylight(g,19.75)
	t._check(same_light(ui.room,g),"Same sky and sunset as the town at 19:45")
	g.apply_daylight(g,g.clock)
	await t._shot("ol_cooperativa")
	t._check(ui.room.speaker==ui.room.loli and ui.room.murmur.visible,"Loli speaks at the scales")
	for i in 16:
		if ui.page!="mill": break
		if ui.elapsed<0: await t._frames(37)
		ui.act(0)
	t._check(ui.page=="bill","Last awkward silence before the receipt")
	if ui.page!="bill": return
	await t._shot("ol_albaran")
	if t.get_tree().process_frame.is_connected(t._read_news):
		t.get_tree().process_frame.disconnect(t._read_news)
	var field_bus: StringName = ui.room.sound.speaker
	ui.act(0)
	await t._frames(2)
	t._check(AudioServer.get_bus_index(field_bus)<0,"The speaker bus is removed on exit")
	t._check(q.done() and g.pc==gain+5 and g.money>100 and not g.stats.has("ol_turno"),"Reward once, shift closed")
	t._check(g.clock>=20 and g.clock<=20.5 and g.player.p.distance_to(g.casa.out_spawn)<1,"Home in the evening")
	t._check("tractor" in g.multiusos.available_secrets() and g.inventario.key_items().any(func(o): return o.id=="albaran_eufrasia"),"Evidence and secret")
	await t._frames(25)
	t._check(g.diario.front!=null,"Front page after weighing (%s · %s · %s)"%[g.phase,g.phone_call,g.dlg])
	if g.diario.front!=null:
		t._check(g.diario.front.find_children("*","TextureRect",true,false).any(func(x): return x.texture!=null and x.texture.resource_path=="res://assets/diario/olivas.png"),"Family photograph")
		await t._shot("ol_portada")
		g.diario.close()
	var save = g._load_slot(0)
	t._check(save!=null and save.stats.olivas=="done" and save.stats.ol_hato,"Disk persistence")
	g.diario.clear()
	var editions: Array = []
	g.diario.agenda(editions,Callable(),Callable())
	editions.front()["do"].call()
	t._check(g.diario.reading and editions.front().issue.id=="olivas","Archive edition")
	g.diario.close()
	if g.phone_call!=null:
		g._answer_call()
		skip(g)
	q.dial()
	skip(g)
	t._check(ui.visible,"Can book again (%s · %s · %s)"%[g.phase,g.side,g.phone_call])
	if not ui.visible: return
	ui.act(2)
	ui.act(5)
	t._check(g.day_n==day+2 and ui.level==2,"Repeat on hard next day")
	ui.m.s.route = true
	q.checkpoint(ui.m.s)
	ui._choose_role()
	ui.act(3)
	ui.act(4)
	ui.tick(0.1)
	await t._shot("ol_barro")
	ui.pause_game()
	ui.act(1)
	q.dial()
	skip(g)
	ui.act(5)
	t._check(ui.page=="role" and g.day_n==day+2 and ui.level==2,"Resume without another night")
	var money: int = g.money
	for seg in 3:
		ui.act(3)
		ui.act(4)
		for i in 20: ui.m.hit(i,5,0)
		ui.m.clock = 0
		ui.tick(0.01)
		ui.act(0)
		if seg==1:
			for j in 6:
				ui.flash = 0
				ui.act(0)
		for j in 9:
			if ui.page not in ["lunch","break","mill","return"]: break
			ui.elapsed = 1.0
			ui.act(0)
	t._check(ui.page=="bill" and ui.m.pay()==56,"Hard bonus on second day")
	if ui.page!="bill": return
	ui.act(0)
	t._check(g.pc==gain+5 and g.money==money+56 and g.stats.ol_historial.get("2_3")==150 and g.diario.issues().filter(func(x):return x.id=="olivas").size()==1,"Paid repeat without duplicating rewards")
	t._check(not g.stats.has("ol_turno") and g.stats.ol_historial.days==2,"Second day closed")
	await t._frames(4)

func same_light(scene,g) -> bool:
	return (scene.sun.global_basis.is_equal_approx(g.sun.global_basis)
		and scene.sun.light_color.is_equal_approx(g.sun.light_color)
		and is_equal_approx(scene.sun.light_energy,g.sun.light_energy)
		and scene.sky_mat.sky_top_color.is_equal_approx(g.sky_mat.sky_top_color)
		and scene.env.ambient_light_color.is_equal_approx(g.env.ambient_light_color)
		and is_equal_approx(scene.env.ambient_light_energy,g.env.ambient_light_energy)
		and is_equal_approx(scene.env.fog_density,g.env.fog_density)
		and scene.luz_fx.bounce.visible==g.luz_fx.bounce.visible)

func mechanics(t,state: Dictionary) -> void:
	var model = preload("res://scripts/cuadrilla_olivas.gd")
	for role in 4:
		var sim = model.new()
		sim.setup(state.duplicate(true))
		sim.start(role)
		sim.aim = -1
		sim.press()
		sim.work(0.1)
		sim.release()
		t._check(sim.remaining==100 and sim.aim==-1,"No automatic hit on a miss · "+str(role))
		if role==3:
			sim.aim = 1
			sim.press()
			sim.release()
			t._check(sim.remaining==100 and sim.dents[1]==0,"Short stick cannot hit the canopy")
		sim.aim = 0
		sim.press()
		if role==3: sim.release()
		var dt: float = model.BEAT[role]*0.05
		for i in 11: sim.work(dt)
		t._check(sim.green(),"Timing cue · "+str(role))
		match role:
			0:
				sim.turn(0.8,0)
				t._check(sim.latch==0 and sim.angle==0 and sim.heat>0,"Hook locks on and heats up")
			1:
				sim.aim = 1
				sim.work(dt)
				t._check(sim.fruit[1]==0,"Comb chains on crossing between loaded branches")
			2: t._check(sim.remaining==100,"Long pole only strikes on release")
			3:
				t._check(sim.dents[0]==1 and sim.fruit[0]==5,"One tap does not clear a low branch")
				sim.press()
		sim.release()
		t._check(sim.critical>0 and sim.remaining<=90,"Critical on a timed stroke · "+str(role))
		t._check(sim.net+sim.lost+sim.remaining==100,"All fruit accounted for · "+str(role))
		sim.new_tree()
		sim.aim = 0
		sim.press()
		sim.cancel()
		t._check(not sim.held and sim.latch<0 and sim.rhythm<0 and sim.power==0,"No stored stroke on pause · "+str(role))

func field_controls(t,ui) -> void:
	var m = ui.m
	var stage = ui.room
	var found := 0
	for k in 20:
		var pos: Vector3 = stage.bunches[k][0].position
		m.turn(angle_difference(m.angle,m.reach(k)),m.height-pos.y)
		stage.sight(m)
		if m.aim==k and ui._on_paper(stage.project(k)).distance_to(ui.SIGHT)<2: found += 1
	t._check(found==20,"All twenty sprays accessible from the shoulder (%d)"%found)
	m.turn(-m.angle,m.height-1.94)
	stage.sight(m)
	var touch := InputEventScreenTouch.new()
	touch.index = 3
	touch.position = ui.get_global_transform()*(ui.board()*Vector2(360,480))
	touch.pressed = true
	ui.input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 3
	drag.relative = Vector2(124,-90)*ui.board().x.x
	ui.input(drag)
	touch.pressed = false
	ui.input(touch)
	t._check(m.angle>0.22 and m.height>2.25 and ui.look_id==-1,"Touch pans horizontally and vertically")
	m.turn(-m.angle,m.height-1.94)
	stage.sight(m)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	ui.input(click)
	t._check(m.held and m.latch==0,"Click holds the shaker")
	click.pressed = false
	ui.input(click)
	t._check(not m.held and m.latch<0,"Mouse release unhooks")
	m.start(0)
	stage.orchard(0,m,false)
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 1
	ui.input(trigger)
	t._check(m.held and m.latch==0,"Right trigger holds the shaker")
	ui.pause_game()
	t._check(not m.held and stage.sound.radio.stream_paused and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Pause lets go of hook, mouse and audio")
	ui.pause_game()
	t._check(not stage.sound.radio.stream_paused and stage.sound.radio.stream!=null and stage.sound.radio.get_parent()==stage.tractor,"Speaker resumes in tractor")
	m.start(0)
	stage.orchard(0,m,false)

func performance(t,state: Dictionary) -> void:
	var model = preload("res://scripts/cuadrilla_olivas.gd")
	for difficulty in 3:
		for role in 4:
			var m = model.new()
			m.setup(state.duplicate(true))
			m.s.level = difficulty
			m.s.seed = 9341
			m.rng.seed = 9341
			var seconds := 0.0
			for i in 3:
				m.s.part = i
				m.start(role)
				var dt := 0.05
				for frame in 8000:
					seconds+=dt
					if m.remaining<=5 and (m.remaining==0 or m.clock==0 or m.trees<7 and m.clock<22 or m.s.role==3 and m.fruit[m.aim]==0):
						m.complete_tree()
						if m.trees>=8 or m.clock==0: break
						m.held = true
						for j in 220:
							if m.pulling>=1 and m.partner>=1: break
							m.pull(dt,false)
							seconds+=dt
						m.new_tree()
					# Walk a circuit and aim at each loaded branch. Never set the bearing directly.
					var k: int = m.next_target(roundi(m.angle*20/TAU)-1,1,role==3)
					if m.aim>=0 and m.fruit[m.aim]>0: k = m.aim
					if m.latch>=0: k = m.latch
					var delta := angle_difference(m.angle,m.reach(k))
					m.turn(clampf(delta,-dt*1.9,dt*1.9),0)
					m.aim = k if absf(delta)<0.12 and m.fruit[k]>0 else -1
					if role==0 and m.held and (m.green() or m.hot): m.release()
					elif role==2 and m.held and m.green(): m.release()
					elif role==1 and m.aim<0: m.release()
					elif m.aim>=0 and not m.held and m.cooldown[0]<=0:
						if role!=3 or m.last_cut<0 or m.timing>=0.48: m.press()
					if role==3 and m.reserves[m.need()]<26 and m.cooldown[0]<=0:
						m.supply(m.need())
						m.cooldown[0] = 0.85
					m.work(dt)
					m.drops.clear()
				m.unload()
			t._check(m.kg()<=1200 and m.kg()>=300 and m.s.trees<=24,"Day %d / %d · %d kg · %d trees in %.0fs"%[difficulty,role,m.kg(),m.s.trees,seconds])
