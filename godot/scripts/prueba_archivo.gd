extends RefCounted
const Press = preload("res://scripts/foto_prensa.gd")

func at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	g.archivo.tick(0.01)

func skip(g) -> void:
	for i in 55:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func street(t,g) -> void:
	var post = g.archivo.post
	var s = post.salva
	var c = g.recadera.chechu
	var was := [g.player.p,g.player.h,s.p,s.h,g.side,g.target_npc]
	var spot: Vector2 = g.places.kiosk.p
	g.player.p = spot
	g.player.h = 0
	g.player.sync()
	g.target_npc = null
	g.side = {"id":"test","stage":"test","who":"paca"}
	s.p = spot+Vector2(0,2.7)
	s.sync()
	s.bark("¡Carta!")
	g._find_n = 5
	g._find_interaction()
	if g.near_npc == s:
		g.interact()
	post.walk(0.25)
	t._check(g.near_npc==s and g.dlg!=null and g.dlg.from==s and not s.is_barking() and s.p==spot+Vector2(0,2.7),"Salva stops and talks with an errand active")
	skip(g)
	s.p = was[2]
	s.h = was[3]
	s.sync()
	g.side = was[4]
	c.rider = c.driver
	c.bike = c.vehicle
	c.rider.p = spot+Vector2(0,2.7)
	c.rider.show()
	c.bike.show()
	c.speed = 4.0
	c._place(0,0,0)
	c.home = "casa"
	c.leave_notices()
	for leg in ["out","return","door"]:
		c.returning = leg=="return"
		c.stop_time = 7.0 if leg=="door" else 0.0
		g._find_n = 5
		g._find_interaction()
		if g.near_npc==c.driver:
			g.interact()
		t._check(g.near_npc==c.driver and g.dlg!=null and g.dlg.from==c.driver and c.speed==0 and c.notices==(0 if leg=="door" else 1),"Chechu talks and clears slips only at the door: "+leg)
		skip(g)
	for id in ["salva","chechu"]:
		t._check(g.comunidad.met(id) and g.folk.trust(id)==3 and id in g.cartas.recipients()
			and g.gacha.count(id)==0,id+" street dialogue unlocks one greeting and post, independently of the machine")
	c.spill = 1.0
	g._find_n = 5
	g._find_interaction()
	t._check(g.near_npc!=c.driver,"No talk prompt while Chechu is down")
	c.spill = 0.0
	c.reset()
	g.player.p = was[0]
	g.player.h = was[1]
	g.player.sync()
	g.target_npc = was[5]

func after_hours(t,g) -> void:
	var post = g.archivo.post
	var c = g.recadera.chechu
	var was := [g.weekday,g.clock,g.dev_blind,g.chavisca]
	g.dev_blind = true
	for free in [false,true]:
		g.chavisca = free
		for wd in 7:
			g.weekday = wd
			g.clock = 10.5 if wd==5 else (17.5 if wd==6 else 20.5)
			post.walk(1.0)
			var riding: bool = c.ready_to_ride(1.0)
			var off: bool = not riding and not post.salva.visible and not c.driver.visible
			for r in [post.leisure,c.rest]:
				var n = r.n
				off = off and n!=null and n.visible and not n.away and n.id==r.kind and n._carro==null \
					and r.activity==r.POST[r.kind][wd%2] and n.shown_name()==g.gacha.short_name(n.id)
				if wd==0 and n!=null and not free:
					g.talk_to(n)
					t._check(g.dlg!=null and g.dlg.from==n and g.dlg.lines==r._lines(),r.kind+" off-duty conversation")
					skip(g)
					g._talk_camera()
			t._check(off,"Postal outings on day %d, Golismeo %s"%[wd,free])
			if wd>=5:
				g.clock = 15.0
				post.walk(1.0)
				c.ready_to_ride(1.0)
				t._check(not post.leisure.n.away and not c.rest.n.away,"Postal workers stay in town over lunch")
			g.clock = 23.5
			post.walk(1.0)
			c.ready_to_ride(1.0)
			t._check(post.leisure.n.away and c.rest.n.away,"Both postal workers home by night")
		g.weekday = 0
		g.clock = 8.0
		post.walk(1.0)
		t._check(post.salva.visible and c._hours() and post.leisure.n.away and c.rest.n.away,"Only the uniforms return to work on Monday")
	g.weekday = was[0]
	g.clock = was[1]
	g.dev_blind = was[2]
	g.chavisca = was[3]

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_archivo_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	var q = g.archivo
	var ui = q.panel
	var post = q.post
	var co = g.world.correos.tienda
	var room = g.world.juventud.dentro
	t._check(not q.available(),"No access before the dance")
	g.fondo_casa.ocio_quiet = true
	g._dev_side("archivo")
	g.eventos.set_paused(true)
	g.set_time(10)
	g.stats.sin_dia = g.day_n-1
	t._check(not q.morning(),"Wait two days")
	g.stats.sin_dia = g.day_n-2
	g.weekday = 6
	t._check(not q.morning(),"No Sunday phone")
	g.weekday = 1
	g.diario.clear()
	q.tick(0.01)
	await t._frames(25)
	t._check(g.phone_call!=null and g.phone_call.npc=="diurno","Diurno calls (%s, %s)"%[q.stage(),g.phase])
	if g.phone_call!=null:
		g._answer_call()
		skip(g)
	t._check(q.stage()=="office","Call accepted")
	if q.stage()!="office": return
	var c = g.recadera.chechu
	c.reset()
	c._addresses()
	var stops := []
	for i in c.addresses.size():
		if c._order():
			stops.append(c.home)
	t._check("casa" in stops and "cafe" in stops,"Chechu can reach home and coffee shop (%s)"%str(stops))
	t._check(post.salva!=null and post.salva._carro!=null,"Salva has a postal cart")
	street(t,g)
	after_hours(t,g)
	if t.shots:
		var s = post.salva
		var point: Vector2 = g.places.kiosk.p
		s.p = point
		s.h = 0
		s.sync()
		post.rest = 6
		await Press.shoot(g,s.global_position+Vector3(1.53,1.32,2.88),s.global_position+Vector3(0,0.89,0),44,"ar_salva")
		c.home = "casa"
		c.rider = c.driver
		c.bike = c.vehicle
		c.rider.p = point+Vector2(7,0)
		c.rider.h = 0
		c.stop_time = 6
		c._place(0,0,0)
		c.rider.show()
		c.bike.show()
		var base: Vector3 = c.rider.global_position
		await Press.shoot(g,base+Vector3(2.38,1.44,3.55),base+Vector3(0,1.18,0),39,"ar_chechu")
	c.reset()
	c.leave_notices()
	c.leave_notices()
	t._check(c.notices==2 and c.slips.get_child_count()==2,"Chechu leaves multiple notices")
	c.clear_notices()
	g.hud.toast("")
	g.folk.meet("paca")
	g._use_door(true,co)
	at(g,q.window(1).front)
	g.interact()
	await t._skip_dialog(false)
	t._check(g.dlg!=null and g.dlg.lines==Loc.t("ar_personal_diurno"),"Diurno explains personal letters at the first window")
	if t.shots and g.dlg!=null:
		g.dlg.cool = 0
		g.dialog_advance()
		await t._shot("ar_carta_personal")
	await t._skip_dialog(false)
	t._check(g.dlg!=null and g.dlg.lines==Loc.t("ar_letters"),"The returned letter and Salva's window still come last")
	skip(g)
	t._check(q.stage()=="cartas" and not g.cartas.writing and g.cartas.letters().is_empty(),"No letter required or sent")
	if q.stage()!="cartas": return
	await t._frames(8)
	g.interact()
	t._check(g._ask!=null and g._ask.options[1][0]==Loc.t("correa_enviar") and g._ask.options[1][1].is_valid(),"The same counter offers ordinary post again")
	if g._ask!=null: g._ask_pick(2)
	skip(g)
	at(g,q.window(2).front)
	await t._frames(8)
	g.hud.toast("")
	await t._shot("ar_correa")
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.page=="letter" and g.player._carro!=null,"Walking round starts")
	if not ui.visible: return
	await t._frames(6)
	await t._shot("ar_sobre")
	for i in 3:
		if i==0: ui.action(3)
		ui.action(ui.correct)
		at(g,post.next+Vector2(0,1.7))
		if i==0:
			await t._frames(12)
			g.hud.toast("")
			g.hud.card_box.hide()
			await t._shot("ar_carro")
		g.interact()
		skip(g)
	t._check(q.stage()=="paquetes" and g.player._carro==null and g.trabajos.earned("cartas")==75,"Help splits one fee and returns the trolley (%s)"%q.stage())
	if q.stage()!="paquetes": return
	g._use_door(true,co)
	at(g,q.window(3).front)
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	t._check(post.loan!=null and post.loan==g.recadera.riding,"On Correa bike")
	if post.loan==null: return
	await t._frames(14)
	# Thrown off on the round (23 Dec 2026): the round waits, and you are back on the same bike.
	var bike = post.loan
	var ahead := Vector2(sin(g.player.h),cos(g.player.h))
	var block: StaticBody3D = preload("res://scripts/prueba_motogolpes.gd").new()._box(g,g.player.p+ahead*3.2,Vector3(3,4,0.4))
	block.rotation.y = g.player.h
	await t._frames(2)
	var falls: int = g.recadera.thrown
	g.recadera.ignition = 0.0
	g.recadera.speed = 9.0
	Input.action_press("forward")
	for k in 90:
		await g.get_tree().physics_frame
		if g.player.is_knocked(): break
	Input.action_release("forward")
	t._check(g.recadera.thrown==falls+1 and g.recadera.riding==null,"Thrown off the Correa bike")
	block.queue_free()
	for k in 300:
		await g.get_tree().physics_frame
		if g.recadera.riding!=null: break
	t._check(q.stage()=="paquetes" and g.side!=null and post.loan==bike and g.recadera.riding==bike,"The round goes on, back on the bike")
	if post.loan==null: return
	g.hud.card_box.hide()
	g.diario.clear()
	await t._shot("ar_moto")
	for i in 3:
		at(g,post.next)
		g.recadera.speed = 0
		if i==0: post.deliver(true)
		else:
			if i==2: t._check(not post.can_skip(),"The mics have to get there")
			post.tick(1.25)
	t._check(q.stage()=="radio" and post.loan==null and g.trabajos.earned("paquetes")>0,"All parcels resolved")
	if q.stage()!="radio": return
	g.diario.clear()
	g.set_time(17)
	g._use_door(true,room)
	at(g,room.ORIGIN+q.MIC)
	await t._frames(10)
	g.interact()
	await t._frames(12)
	await t._shot("ar_plato")
	if t.shots:
		await Press.shoot(g,q.scene.to_global(Vector3(0,1.81,5.02)),q.scene.to_global(Vector3(0,1.49,9.35)),41,"archivo_prensa")
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.deck.size()==9,"Nine questions only")
	if not ui.visible: return
	# One real microphone, two programmes. The quiz must leave the set clean.
	t._check("maruja" in ui.deck.slice(0,3),"The guest is one of the first three portraits on the debut")
	if t.shots: await t._shot("ar_sintonia")
	var live = ui.showtime
	ui.tick(1.81)
	var ix: int = ui.deck.find("maruja")
	if ix<0: return
	ui.deck[ix] = ui.deck[0]
	ui.deck[0] = "maruja"
	ui.question()
	await t._frames(3)
	t._check(live.shot=="portrait" and live.monitor.visible and live.picture.texture==ui.photo,"Studio portrait on the working monitor")
	await t._shot("ar_radio")
	if DisplayServer.get_name()=="headless":
		ui.action(4)
	else:
		var ballot := InputEventScreenTouch.new()
		ballot.pressed = true
		ballot.position = ui.get_global_transform()*ui.board()*Vector2(671,634)
		ui.input(ballot)
	var paca: int = ui.choices.find(ui.words[3])
	t._check(live.votes.size()==3 and live.votes[paca]==83 and live.votes[ui.correct]==12 and live.votes.reduce(func(a,b):return a+b)==100,"Audience votes for Paca regardless of answer order")
	ui.tick(1.0)
	await t._shot("ar_voto")
	ui.tick(1.7)
	t._check(live.speaker=="maruja" and live.speech==Loc.t("ar_patio_majority")[1],"Maruja protests")
	await t._shot("ar_protesta")
	ui.tick(2.0)
	t._check(live.speaker=="wences" and live.speech==Loc.t("ar_patio_majority")[2] and ui.answer<0,"Wences has the last word. No answer on the player's behalf")
	await t._shot("ar_mayoria")
	ui.action(4)
	t._check(ui.used==[1] and ui.score==0,"No second vote")
	for i in 9:
		if i==3:
			ui.action(ui.choices.size())
			t._check(ui.used.size()==2 and live.speaker=="maruja" and ui.choices[ui.correct] in live.speech,"Aunt's hint names the correct answer")
			await t._shot("ar_ayuda")
			ui.tick(4.5)
			t._check(live.speaker=="maruja" and ui.choices[ui.correct] in live.speech,"Aunt's hint remains until the player answers")
		if i==6:
			t._check(not live.monitor.visible and ui.choices.size()==2 and live.votes.is_empty(),"True or false uses two answers and no stale chart")
			await t._shot("ar_embuste")
		ui.action((ui.correct+1)%ui.choices.size())
		if i==2: await t._shot("ar_fallo")
		ui.action(0)
	t._check(ui.page=="result" and ui.score==0,"Can finish with no points")
	ui.action(0)
	skip(g)
	await t._frames(2)
	t._check(ui.showtime==null and not is_instance_valid(live),"Temporary monitor, light and player released")
	t._check(q.stage()=="maruja","Twin dispute regardless of result")
	g._use_door(false,room)
	at(g,g.named.maruja.p)
	await t._frames(5)
	t._check(q.here()=="maruja","Meet Maruja in town (%s, %s)"%[q.here(),g.named.maruja.visible])
	g.interact()
	skip(g)
	await t._frames(8)
	await t._shot("ar_archivo")
	if g._ask!=null: g._ask_pick(0)
	skip(g)
	t._check(ui.visible and ui.page=="rub","Rubbing in archive")
	if not ui.visible: return
	ui.shade(Vector2(265,220))
	ui.shade(Vector2(975,220))
	await t._frames(4)
	await t._shot("ar_lapiz")
	ui.shade(Vector2(265,427))
	ui.shade(Vector2(975,427))
	t._check(ui.ready_note,"The pressure marks reveal the note")
	if not ui.ready_note: return
	await t._frames(5)
	await t._shot("ar_calco")
	if t.get_tree().process_frame.is_connected(t._read_news):
		t.get_tree().process_frame.disconnect(t._read_news)
	var gain: int = g.pc
	ui.action(0)
	skip(g)
	q.finish()
	t._check(q.done() and g.pc==gain+5 and g.diario.issues().filter(func(x):return x.id=="archivo").size()==1,"A single edition and 5 PC")
	t._check("papeles" in g.multiusos.available_secrets(),"Chapter 16 rumour")
	t._check(g.inventario.key_items().any(func(o): return o.id=="calco_maruja"),"Note stays in the bag")
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.archivo_maruja=="done","Disk checkpoint")
	await t._frames(24)
	t._check(g.diario.front!=null and g.diario.front.find_children("*","TextureRect",true,false).any(func(pic): return pic.texture!=null and pic.texture.resource_path=="res://assets/diario/archivo.png"),"Radio Patio photo in the newspaper")
	if g.diario.front!=null:
		await t._shot("ar_portada")
		g.diario.close()
	g.diario.clear()
	var editions: Array = []
	g.diario.agenda(editions,Callable(),Callable())
	editions.front()["do"].call()
	t._check(g.diario.reading and g.diario.front!=null and editions.front().issue.id=="archivo","Archive reopens Radio Patio")
	g.diario.close()

	g.set_time(18)
	g._use_door(true,room)
	at(g,room.ORIGIN+q.MIC)
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.page=="quiz","After the archive the show is replayable")
	if not ui.visible: return
	var coins: int = g.money
	ui.action(0)
	t._check(not ui.showtime.opening and ui.answer<0,"Skipping the theme does not submit an answer")
	for i in 9:
		if i==7:
			ui.action(3)
			t._check(ui.showtime.votes.size()==2 and ui.showtime.votes[0]+ui.showtime.votes[1]==100,"Two-option polls add up to 100")
		ui.action(ui.correct if i<6 else 1-ui.correct)
		if i==1: await t._shot("ar_acierto")
		ui.action(0)
	t._check(ui.page=="result" and ui.score==6,"Six right reaches the prize threshold")
	await t._shot("ar_premio")
	ui.action(0)
	t._check(g.money==coins+50 and g.pc==gain+5 and q.done(),"Prize and no duplicate PC")
	q.result(9)
	t._check(g.money==coins+50 and not g.rosco.prize(24) and g.money==coins+50,"One daily prize shared with the rosco")
	at(g,room.ORIGIN+q.MIC)
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	t._check(ui.visible and ui.showtime!=null,"The set supports another visit")
	ui.cancel()
	t._check(ui.showtime==null and q.previous.is_empty() and g.cam_fixed==null and g.player.visible and g.money==coins+50,"Cancel during the tune restores the room")
	g._use_door(false,room)
	g._use_door(true,co)
	at(g,q.window(1).front)
	t._check(q.here()=="","Normal window 1 available after the story")
	at(g,q.window(2).front)
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	ui.cancel()
	t._check(g.side==null and g.player._carro==null,"Abort on foot cleans up")
	g._use_door(true,co)
	at(g,q.window(3).front)
	g.interact()
	skip(g)
	if g._ask!=null: g._ask_pick(0)
	if post.loan!=null:
		post.tick(61)
	t._check(g.side==null and g.recadera.riding==null and post.loan==null,"Timeout returns the bike")
