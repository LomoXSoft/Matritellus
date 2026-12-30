extends RefCounted

const Feria = preload("res://scripts/feria_mazo.gd")
const Press = preload("res://scripts/foto_prensa.gd")

func _photo(g,q) -> void:
	var f = q.fair
	var b = f.booth
	var old_position: Vector3 = f.machine.position
	var j = Feria.guest(b,"Josefa",Vector3(1.28,0,0.98),0.29,g.named.josefa.look_data)
	f.post.hide()
	f.people.r.global_position = b.to_global(Vector3(3.34,0,1.08))
	f.people.r.rotation.y = 0.62
	f.people.m.global_position = b.to_global(Vector3(0.35,0,1.18))
	f.people.m.rotation.y = 1.65
	f.people.m.show()
	f.machine.position = Vector3(2.12,0,1.68)
	var pad = Feria.part(b,"box",0xab3633,Vector3(0.54,0.79,1.68),Vector3(0.83,0.47,0.15))
	g.player.hide()
	for lens in [35,39]:
		await Press.shoot(g,b.to_global(Vector3(1.78,2.52,5.45)),b.to_global(Vector3(1.73,1.05,1.2)),lens,"mazo_prensa_"+str(lens))
	j.free()
	pad.free()
	f.machine.position = old_position
	g.player.show()
	q.layout = ""

func _at(g,q,st: String) -> void:
	g.player.p = q.place(st)
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	q.tick(0.04)

const Rules = preload("res://scripts/al_quite.gd")

func _rules(t) -> void:
	var sim := Rules.new("racha")
	var distinct := {}
	var timing_ok := true
	var trajectory_ok := true
	for i in 36:
		distinct[sim.kind] = true
		for m in 6:
			var width := sim.tolerance(m)
			sim.time = sim.arrival-Rules.IDEAL-width+0.001
			timing_ok = timing_ok and sim.in_zone(m) and absf(sim.distance_at(sim.time)/sim.speed-Rules.IDEAL-width)<0.002
			sim.time = sim.arrival-Rules.IDEAL+width+0.001
			timing_ok = timing_ok and not sim.in_zone(m)
		var prev := Rules.RUN
		for sample in 240:
			var gap := sim.distance_at((sample+1)*sim.arrival/240.0)
			trajectory_ok = trajectory_ok and is_finite(gap) and gap>=-0.0001 and absf(prev-gap)<0.25
			prev = gap
		sim.ready_pass()
	t._check(distinct.size()==6 and trajectory_ok,"All six bulls cross the line continuously, even at top speed")
	t._check(timing_ok,"Marker and judge agree for every bull and move")
	sim = Rules.new("libre")
	var totals := []
	for i in [0,0,1,5]:
		sim.begin()
		sim.tick(sim.arrival-Rules.IDEAL)
		sim.choose(i)
		sim.tick(5.0)
		totals.append(sim.points)
		sim.ready_pass()
	t._check(totals[1]<totals[0] and totals[2]>totals[1] and totals[3]>totals[2],"Repeat penalty, variety and risk bonuses")
	var easy := Rules.new("final")
	var tricky := Rules.new("final")
	for r in [easy,tricky]:
		r.begin()
		r.tick(r.arrival-0.54)
		r.choose(2 if r==easy else 5)
		r.tick(5)
	t._check(easy.successful and not tricky.successful,"A normal jump can clear the same charge that catches a flip")
	var feet := Rules.new("libre",0)
	feet.seed_offset = 1
	feet.barefoot = true
	feet.begin()
	feet.tick(4.0)
	t._check(feet.mishap!=2 and not feet.successful,"Bare feet never throw a shoe")
	for hz in [20,30,60,144]:
		sim = Rules.new("final")
		sim.begin()
		while sim.time<sim.arrival-Rules.IDEAL:
			sim.tick(1.0/hz)
		sim.press_up()
		sim.release_up()
		sim.tick(0.13)
		sim.press_up()
		sim.tick(5.0)
		t._check(sim.move==5 and sim.successful and sim.phase=="result","First tap decides the flip at %d FPS"%hz)

func _qte_checks(t) -> void:
	for move in 6:
		var sim := Rules.new("final")
		sim.begin()
		sim.tick(sim.arrival-0.42)
		sim.choose(move)
		sim.tick(1.0)
		if move<2:
			t._check(not sim.balancing and sim.touchdown==0,"No balance prompt on sidestep "+str(move))
			continue
		t._check(sim.balancing and sim.points==0 and sim.score==0,"Score awaits landing "+str(move))
		var remaining: float = Rules.SECONDS[move]-sim.clock
		sim.tick(remaining-0.015)
		t._check(sim.balancing and sim.time<sim.touchdown,"QTE remains open for its full duration "+str(move))
		sim.tick(0.02)
		t._check(not sim.balancing and sim.landing>=0 and sim.score==0,"Landing resolves at ground contact "+str(move))
	for grade in 5:
		var sim := Rules.new("final")
		sim.begin()
		sim.tick(sim.arrival-0.42)
		sim.choose(Rules.Move.JUMP)
		sim.tick(1.1)
		sim.velocity = 0
		sim.lean = [0.0,0.2,-0.39,0.62,-0.9][grade]
		sim.tick(5.0)
		var total := roundi(sim.raw_points*[1.30,1.0,0.80,0.60,0.30][grade])
		sim.tick(1.0)
		t._check(sim.landing==grade and sim.points==total and sim.score==total and sim.master==(grade==0),"Landing grade "+str(grade)+" applies exactly once")
	for hz in [20,30,60,144]:
		var sim := Rules.new("libre")
		sim.begin()
		sim.tick(sim.arrival-0.42)
		sim.choose(Rules.Move.FLIP)
		sim.tick(1.0)
		sim.steer = -int(signf(sim.lean))
		for j in roundi(0.265*hz):
			sim.tick(1.0/hz)
		var offset := absf(sim.lean)
		sim.steer = 0
		sim.tick(0.05)
		t._check(absf(sim.lean)<offset,"Bubble coasts after release at %d FPS"%hz)
		sim.tick(4)
		t._check(sim.master,"Perfect flip can stick at %d FPS"%hz)
	for early in [true,false]:
		var sim := Rules.new("racha")
		for attempt in 2:
			sim.begin()
			sim.tick(sim.arrival-(0.70 if early else 0.14))
			sim.choose(0)
			sim.tick(0.62 if early else 0.08)
			t._check(sim.rescuing==(attempt==0),"Only one close call per run, early=%s pass=%d"%[early,attempt])
			sim.dive()
			sim.tick(4)
			t._check(sim.finished()==(attempt==1) and sim.score==10 and sim.landing<0,"Only a successful dive keeps the run alive")
			sim.ready_pass()
	var tap := Rules.new("final")
	tap.begin()
	tap.tick(tap.arrival-0.21)
	tap.press_up()
	tap.release_up()
	tap.tick(0.25)
	t._check(tap.rescuing,"A late up tap gets the same chance as the touch jump")
	var missed := Rules.new("racha")
	missed.begin()
	missed.tick(missed.arrival-0.70)
	missed.choose(0)
	missed.tick(4)
	missed.dive()
	t._check(missed.chance_used and not missed.saved and missed.finished() and missed.points==0,"A late dive cannot cancel the fall")
	var cart := Rules.new("practica")
	cart.begin()
	cart.tick(cart.arrival-0.76)
	cart.choose(0)
	cart.tick(5)
	t._check(not cart.chance_used and not cart.successful,"No rescue against the practice cart")

func run(t,g) -> void:
	_rules(t)
	_qte_checks(t)
	g.chavisca = false
	g.save_prefix = "user://selftest_mazo_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	var q = g.mazo
	t._check(not q.available() and q.visit().is_empty(),"No chapter before the ledger")
	g.fondo_casa.ocio_quiet = true
	g._dev_side("mazo")
	g.eventos.set_paused(true)
	g.set_time(13.0)
	await t._frames(12)
	t._check(q.stage()=="josefa" and g.named.josefa in g.marcas.givers(),"Josefa has the next clue")
	g.stats.erase("toros_arreglada")
	g.world.toros.set_restored(false)
	g.chavisca = true
	t._check(not q.available() and not q.near(),"No story in Golismeo")
	g.chavisca = false
	g.coop = true
	t._check(not q.available(),"No story in co-op")
	g.coop = false
	var ui = q.panel
	var entry: Dictionary = g.registro().una("mazo")
	t._check(g.registro().estado(entry)=="abierta","Available after the ledger")
	g.talk_to(g.named.josefa)
	await _skip(t,g)
	if not ui.visible:
		t._check(false,"Expected receipt board")
		return
	ui.action(0)
	t._check(ui.step==0 and ui.note!="","Date mismatch has no penalty")
	ui.action(-1)
	t._check(q.stage()=="josefa" and g.phase!="mazo","Cancel without consuming receipts")
	g.talk_to(g.named.josefa)
	await _skip(t,g)
	await t._frames(3)
	_tap(ui,1)
	ui.action(2)
	await t._shot("mazo_recibos")
	t._check(ui.step==2,"Touch and keyboard receipt selection")
	ui.action(0)
	ui.action(0)
	if g._ask==null:
		t._check(false,"Josefa's question")
		return
	g._ask_pick(1)
	await _skip(t,g)
	t._check(q.stage()=="paca" and g._load_slot(0).stats.mazo=="paca","Silence earns the sketch and saves the clue")
	t._check(g.inventario.key_items().any(func(item):return item.id=="dibujo_mazo"),"Sketch in key items")
	g.talk_to(g.named.paca)
	await _skip(t,g)
	if g._ask==null:
		t._check(false,"Paca offers two short choices")
		return
	g._ask_pick(1)
	await _skip(t,g)
	t._check(q.stage()=="reme" and g.registro().estado(entry)=="ahora","Paca sends player to Reme")
	if g.in_car!=null:
		g._exit_car()
	_at(g,q,"reme")
	await t._frames(6)
	if t.shots:
		g.hud.toast_slot.hide()
	await t._shot("mazo_reme")
	for answer in [1,0]:
		g._input_lock = 0
		g.interact()
		await _skip(t,g)
		if g._ask==null:
			t._check(false,"Reme offers to open the plaza on foot")
			return
		g._ask_pick(answer)
		await _skip(t,g)
		if answer==1:
			t._check(q.stage()=="reme","Can return later")
	t._check(q.stage()=="obra" and not g.stats.mazo_previa,"Ruined ring needs civic action")
	q.tick(2)
	await _skip(t,g)
	_at(g,q,"obra")
	g.pc = 14
	g.arreglos.fix()
	t._check(g.pc==14 and not g.world.toros.restored,"Not enough points leaves the work pending")
	g.pc = 18
	g.interact()
	await t._frames(6)
	t._check(g.pc==3 and g.world.toros.restored and q.stage()=="entradas","One restoration paid through the existing prompt")
	if q.stage()!="entradas":
		return
	if t.shots:
		g.hud.toast_slot.hide()
	_at(g,q,"entradas")
	g.interact()
	await _skip(t,g)
	t._check(ui.visible and ui.mode=="entradas","Ticket desk")
	ui.action(2)
	t._check(ui.step==0,"Shade requested")
	ui.action(3)
	ui.action(1)
	await t._shot("mazo_entradas")
	ui.action(2)
	ui.action(0)
	await _skip(t,g,true)
	if g._ask==null:
		t._check(false,"Optional conversation at the booth")
		return
	g._ask_pick(0)
	await _skip(t,g)
	t._check(q.stage()=="ensayo" and g.stats.mazo_sol,"Reme gave up her seat")
	t._check(g._load_slot(0).stats.mazo=="ensayo","Save before practice")
	_at(g,q,"ensayo")
	g.interact()
	await _skip(t,g)
	t._check(ui.visible and ui.game.training,"Practice with the cart")
	if not ui.visible:
		return
	await t._shot("mazo_carro")
	ui.action(0)
	ui.tick(ui.game.arrival-0.44)
	_pad(ui,JOY_BUTTON_DPAD_LEFT)
	ui.tick(2.5)
	t._check(ui.game.phase=="result" and ui.game.score>0,"Timed sidestep on gamepad")
	ui.action(0)
	await _skip(t,g)
	_at(g,q,"padre")
	g.interact()
	if t.shots and g.dlg!=null:
		g.dialog_advance()
		g.dlg.shown = 100.0
		g.hud.dlg_text.visible_characters = -1
	await t._shot("mazo_corrales")
	await _skip(t,g)
	t._check(q.stage()=="final","Modesto at the pens")
	_at(g,q,"final")
	g.interact()
	await _skip(t,g)
	if not ui.visible:
		t._check(false,"Contest failed to open")
		return
	ui.action(-1)
	t._check(q.stage()=="final","Exit contest and retry")
	_at(g,q,"final")
	g.interact()
	await _skip(t,g)
	for i in 3:
		if i==0:
			await t._shot("mazo_ruedo")
		ui.action(0)
		ui.tick(4.0)
		if i==1:
			await t._shot("mazo_grada")
		t._check(ui.game.phase=="result" and ui.game.score==0,"Missed pass "+str(i+1))
		ui.action(0)
	await _skip(t,g)
	t._check(q.stage()=="maquina" and g._load_slot(0).stats.mazo=="maquina","No score gate, competition saved")
	g._continue(0)
	await t._frames(15)
	if g.in_car!=null:
		g._exit_car()
	t._check(q.stage()=="maquina" and g.world.toros.restored,"Load keeps the completed contest")
	_at(g,q,"maquina")
	if t.shots and OS.get_cmdline_user_args().has("--prensa"):
		await t._frames(8)
		await _photo(g,q)
		_at(g,q,"maquina")
	g.interact()
	if not ui.visible:
		t._check(false,"Inspect the machine")
		return
	ui.action(1)
	await t._shot("mazo_costura")
	t._check(ui.step==0,"The drawer isn't the identifying mark")
	ui.action(2)
	await t._shot("mazo_marca")
	ui.action(0)
	await _skip(t,g)
	if g._ask==null:
		t._check(false,"Reme recognises the drawing")
		return
	g._ask_pick(1)
	await _skip(t,g)
	t._check(q.stage()=="salida" and q.objective()!="obj_mazo_salida" and q.objective()!="","The pause at the door")
	_at(g,q,"salida")
	g.interact()
	await _skip(t,g)
	t._check(q.stage()=="entrega","Paca's cover story")
	var pc: int = g.pc
	t.get_tree().process_frame.disconnect(t._read_news)
	g.player.p = g.named.josefa.p+Vector2(1.45,0)
	g.player.sync()
	await t._frames(8)
	g.talk_to(g.named.josefa)
	if t.shots and g.dlg!=null:
		g.dlg.shown = 100.0
		g.hud.dlg_text.visible_characters = -1
	await t._shot("mazo_devolucion")
	await _skip(t,g)
	await t._frames(14)
	t._check(q.done() and g.pc==pc+5 and g.registro().estado(entry)=="hecha","Return and award")
	t._check(g.comunidad.met("reme") and g.comunidad.met("modesto") and g.comunidad.met("nico"),"The three bullring neighbours are in the Agenda")
	q._finish()
	t._check(g.pc==pc+5 and _issues(g).size()==1,"No duplicate award or news")
	t._check(g.diario.front!=null and not g.diario.reading,"A full newspaper at the end")
	if g.diario.front!=null:
		await t._shot("mazo_portada")
		g.diario.close()
		t._check(Loc.t("mazo_volver") in g.hud.toast_label.get_parsed_text() or g.comunidad._notes.any(func(n):return Loc.t("mazo_volver") in n[0]),"The first edition tells you where to play again")
	t.get_tree().process_frame.connect(t._read_news)
	g._continue(0)
	await t._frames(15)
	t._check(q.done() and _issues(g).size()==1 and g.pc==pc+5,"Mission and paper after load")
	g._open_pause()
	g._goto("log")
	var journal = g.menu.libreta
	var chapter: int = journal.rows.find_custom(func(row):return row.id=="mazo")
	t._check(chapter>=0 and journal.rows[chapter].note==Loc.t("mazo_clue"),"Agenda keeps Reme’s account")
	if chapter>=0:
		journal._select(chapter)
		await t._shot("mazo_agenda")
	g._goto("com_diario")
	var book = g.menu.libreta
	var index: int = book.rows.find_custom(func(row): return row.get("issue",{}).get("id")=="mazo")
	t._check(index>=0,"Archived in Agenda")
	if index>=0:
		book._select(index)
		book._action()
		await t._shot("mazo_hemeroteca")
		t._check(g.diario.reading and g.diario.front!=null,"Reread the edition")
		g.hud.toast("")
		var pending: int = g.comunidad._notes.size()
		g.diario.close()
		t._check(g.comunidad._notes.size()==pending and g.hud._toast_t<=0,"Reading the archive does not repeat the hint")
	g._close_pause()
	if g.in_car!=null:
		g._exit_car()
	_at(g,q,"done")
	g.interact()
	if g._ask!=null:
		g._ask_pick(0)
	t._check(ui.visible and ui.mode=="libre","Replay after the mission")
	if ui.visible:
		t._check(ui.game.limit==5,"Open contest has five passes")
		t._check(not g.hud.tally_slot.is_visible_in_tree(),"Pause currency strip stays out of the arena")
		for i in 5:
			ui.action(0)
			ui.tick(ui.game.arrival-0.42)
			if i==0:
				_key(ui,KEY_UP,true)
				_key(ui,KEY_UP,false)
			elif i==1:
				_pad(ui,JOY_BUTTON_DPAD_RIGHT)
			elif i==2:
				_pad(ui,JOY_BUTTON_DPAD_DOWN)
			elif i==3:
				_pad(ui,JOY_BUTTON_DPAD_UP)
			else:
				_key(ui,KEY_UP,true)
				_key(ui,KEY_UP,false)
				ui.tick(0.13)
				_key(ui,KEY_UP,true)
				_key(ui,KEY_UP,false)
			ui.tick(ui.game.arrival-ui.game.time+0.29)
			var chosen: int = [2,1,3,4,5][i]
			t._check(ui.game.move==chosen and ui.game.perfect and ui.game.streak==i+1,"Perfect move "+str(chosen))
			await _instant(t,["salto","quiebro","espaldas","angel","mortal"][i])
			if chosen>=2:
				# Capturing a frame also advances the game. Start the correction from the actual clock.
				while ui.game.phase=="charge" and not ui.game.balancing:
					ui.tick(0.02)
				ui.tick(0.13)
				t._check(ui.game.balancing,"Balance starts for "+str(chosen))
				var left: bool = ui.game.lean>0
				if i==0:
					_key(ui,KEY_LEFT if left else KEY_RIGHT,true)
					ui.tick(0.19)
					_key(ui,KEY_LEFT if left else KEY_RIGHT,false)
				if i==2:
					_pad(ui,JOY_BUTTON_DPAD_LEFT if left else JOY_BUTTON_DPAD_RIGHT)
					ui.tick(0.22)
					_pad(ui,JOY_BUTTON_DPAD_LEFT if left else JOY_BUTTON_DPAD_RIGHT,false)
				if i==4:
					await _instant(t,"nivel")
					_key(ui,KEY_LEFT if left else KEY_RIGHT,true)
					ui.tick(0.265)
					t._check(ui.game.balancing and ui.game.correction()==0,"Release cue accounts for residual motion")
					_key(ui,KEY_LEFT if left else KEY_RIGHT,false)
					ui.tick(maxf(0,0.8-ui.game.clock)+0.29)
					t._check(ui.race.dust.visible and ui.race.dust.get_child(0).scale.x<0.24 and ui.race.cloths[0].visible,"Masterful pass gets a small dust puff and handkerchiefs")
					await _instant(t,"magistral")
			if i==3:
				ui.tick(maxf(0,1.0-ui.game.clock)+0.19)
				await _instant(t,"traspie")
			ui.tick(4.0)
			if i in [0,2,4]:
				t._check(ui.game.master,"Centred on landing "+str(chosen))
			if i==3:
				await t._shot("mazo_tambaleo")
			if i==4:
				await t._shot("mazo_jurado")
			ui.action(0)
	t._check(int(g.stats.get("mazo_cinco",0))>0 and _issues(g).size()==1 and g.pc==pc+5,"Record without duplicate award")
	_at(g,q,"done")
	g.interact()
	if g._ask!=null:
		g._ask_pick(1)
	t._check(ui.visible and ui.game.training,"Repeat practice with the cart")
	if ui.visible:
		ui.action(0)
		ui.action(1)
		ui.tick(4.0)
		t._check(ui.game.points==0 and ui.game.timing_error>0,"An early dodge misses")
		ui.action(1)
		t._check(ui.game.phase=="ready" and ui.game.score==0,"Restart practice without returning to town")
		ui.action(0)
		await t._frames(3)
		ui.tick(ui.game.arrival-ui.game.time-0.46)
		if t.shots:
			await t._frames(1)
		await _instant(t,"franja")
		if t.shots:
			_tap(ui,5)
		else:
			ui.action(5)
		ui.tick(1.02)
		if t.shots:
			await _instant(t,"nivel_carro")
			var cmd: int = ui.HOLD_LEFT if ui.game.lean>0 else ui.HOLD_RIGHT
			_tap(ui,cmd)
			ui.tick(0.26)
			var release := InputEventScreenTouch.new()
			release.pressed = false
			release.position = Vector2.ZERO
			ui.input(release)
			t._check(ui.game.steer==0 and absf(ui.game.lean)<0.40,"Touch correction releases outside button")
		ui.tick(4)
		t._check(ui.game.move==5 and ui.game.successful,"Direct flip on touch")
		ui.action(1)
		ui.action(0)
		ui.tick(ui.game.arrival-0.42)
		ui.action(2)
		ui.tick(1.0)
		_key(ui,KEY_LEFT if ui.game.lean<0 else KEY_RIGHT,true)
		ui.tick(4.0)
		t._check(ui.game.landing==4 and ui.game.points>0,"Wrong way lands on the sand but earns points")
		await t._shot("mazo_costalazo")
		ui.action(0)
	_at(g,q,"done")
	g.interact()
	if g._ask!=null:
		g._ask_pick(2)
	t._check(ui.visible and ui.mode=="racha","Survival from Nico")
	if ui.visible:
		for i in 7:
			ui.action(0)
			if i==0:
				ui.tick(ui.game.arrival-0.70)
				ui.action(0)
				ui.tick(0.64)
				await _instant(t,"salvacion")
				_pad(ui,JOY_BUTTON_A)
				ui.tick(0.61)
				await _instant(t,"al_suelo")
				t._check(ui.game.saved and ui.game.points==10,"Gamepad dive saves survival")
			elif i<6:
				ui.tick(ui.game.arrival-0.44)
				ui.action(i)
			ui.tick(6)
			t._check(ui.game.finished()==(i==6),"Survival pass "+str(i+1))
			ui.action(0)
		t._check(not ui.visible and g.stats.get("mazo_racha",0)==6 and g._load_slot(0).stats.mazo_racha==6,"Independent survival record saved")
	t._check(q.done() and g.pc==pc+5,"Practice keeps story complete")
	g.stats.mazo = "reme"
	q._accept()
	t._check(q.stage()=="entradas" and g.stats.mazo_previa and g.pc==pc+5,"Already restored, skip charge and ceremony")
	var copy = preload("res://scripts/diario_textos.gd")
	if Loc.lang=="es":
		t._check(copy.headline({"id":"mazo","previa":true}).begins_with("Primer concurso"),"Alternate headline when already restored")

func _issues(g) -> Array:
	return g.diario.issues().filter(func(entry):return entry.id=="mazo")

func _skip(t,g,portraits := false) -> void:
	for i in 30:
		if g.dlg==null:
			return
		if portraits and t.shots and g.dlg.lines[0].begins_with("¡Si estoy"):
			g.dlg.shown = 100.0
			g.hud.dlg_text.visible_characters = -1
			await t._shot("mazo_chato")
		await t._skip_dialog(false)

func _tap(ui,i: int) -> void:
	if not ui.hits.has(i):
		return
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = ui.get_global_transform()*(ui.board()*ui.hits[i].get_center())
	ui.input(touch)

func _pad(ui,button: JoyButton,down := true) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	ui.input(event)

func _instant(t,tag: String) -> void:
	if t.shots:
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_png("res://shots/mazo_"+tag+".png")

func _key(ui,code: Key,down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	ui.input(event)
