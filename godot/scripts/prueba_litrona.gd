extends RefCounted

func _pick(g,key: String) -> bool:
	if g._ask==null: return false
	for i in g._ask.options.size():
		if g._ask.options[i][0]==Loc.t(key):
			g._ask_pick(i)
			return true
	return false

func _photo(t,name: String) -> void:
	if not t.shots: return
	await t._frames(4)
	await t._shot("litrona_"+name)

func run(t,g) -> void:
	var f = g.fiesta
	var a = f.pensador
	var n = a.n
	var d = a.drinks
	g.save_prefix = ProjectSettings.globalize_path("res://../logs/litrona_prueba_")
	g.si = g.steps.size()-1
	g._hang_up()
	g.llamadas.reset()
	g.player.show()
	g.hud.play_ui.show()
	g.clock_hold = true
	g.escenas.speed = 2.0
	g.stats.erase("angelus_litronas")
	g.stats.erase("angelus_dia")
	g.stats.erase("angelus_respuestas")
	g.stats.erase("nadie_fin")
	g.stats.erase("nadie_paso")
	var initial := Loc.code()
	for lang in ["es","en"]:
		Loc.lang = lang
		for place in d.SITES:
			var pool: Array = Loc.t("lit_talk_"+place)
			t._check(pool.size()==3 and pool.all(func(row): return row.size()==5),"Three five-shot talks "+lang+" "+place)
	Loc.lang = initial
	t._check(not d.can_offer("plaza") and not d.can_offer("kueva"),"No bottle on the bench or in the club")
	for i in [3,5,6,10]:
		var place: String = a.PLAN[3 if i==10 else i][0]
		# A second visit to the Paseo on the next week of its seven-stop rotation.
		g.clock_hold = true
		g.day_n = 8 if i==10 else i
		g.weekday = g.day_n%7
		g.player.p = Vector2(7000,7000)
		var start: float = {3:21.25,5:18.25,6:18.6,10:19.25}[i]
		g.set_time(start)
		f.sync(true)
		if not g.paseos.out(n): g.paseos.take(n,f._town_spot(),false)
		a._schedule(f)
		a._schedule(f)
		t._check(a._arrived and a.activity==place,"At "+place)
		if not a._arrived: return
		var forward: Vector2 = (a.facing-a.destination).normalized()
		g.player.p = n.p+forward*1.72
		g.player.h = atan2(-forward.x,-forward.y)
		g.player.sync()
		g.cam_yaw = g.player.h
		n.show()
		await t._frames(25)
		if g.phone_call!=null: g._hang_up()
		g.hud.toast("")
		if i==3:
			g.phone_call = {"on":false}
			t._check(not d.can_offer(place),"An incoming call has priority")
			g.phone_call = null
			n.tick_bark(30.0)
			a._invited = false
			a.tick(0.1,f)
			t._check(n.is_barking() and n._label.text in Loc.t("lit_call") and g._ask==null,"The invitation is a murmur, never a forced menu")
			n.tick_bark(30.0)
			a.tick(0.1,f)
			t._check(not n.is_barking(),"No immediate repeat")
		t._check(d.can_offer(place) and a._bottle.visible,"Seated with the bottle")
		if i==5: g.stats.nadie_paso = "plaza"
		if i==6: g.stats.angelus_dia = g.day_n
		var was_day: int = g.day_n
		var day: int = g.weekday
		var book: Dictionary = a.questions.book().duplicate(true)
		var asked: int = g.stats.get("angelus_dia",-1)
		var old_money: int = g.money
		var player_at: Vector2 = g.player.p
		g.talk_to(n)
		t._check(d.offering() and g._ask.options.any(func(o): return o[0]==Loc.t("venta_hablar")),"Invitation in ordinary conversation")
		if not d.offering(): return
		if i==5:
			t._check(g._ask.options.size()==5,"Debate, errand, beer, chat, goodbye")
			await t._frames(32)
			await _photo(t,"oferta")
		t._check(_pick(g,"moto_later") and g.phase=="free" and not d.active and not g.hud.answers_edge and is_equal_approx(g.clock,start),"Decline without time passing")
		g.talk_to(n)
		if i==6: g.clock_hold = false
		t._check(_pick(g,"lit_accept") and d.active,"Accept")
		for _k in 120:
			if g.dlg!=null: break
			await t._frames(1)
		t._check(g.dlg!=null and g.escenas.on and not g.player.visible,"Sitting together")
		if g.dlg==null: return
		t._check(d._guest._fl.position.z>0.4 and d._guest._fr.position.z>0.4,"Both feet forward even before a walk cycle")
		t._check(g.dlg.lines==Loc.t("lit_talk_"+place)[int(i==10)],"Topic in order at "+place)
		for j in 5:
			if g.dlg==null: return
			g.dlg.cool = 0.0
			g.dlg.shown = 10000.0
			g.hud.dlg_text.visible_characters = -1
			for k in (9 if j==2 else 18): d.animate(0.06)
			await t._frames(10)
			t._check(g.escenas._i==j and is_equal_approx(g.clock,start) and a._bottle.visible,"Shot "+str(j)+" "+place)
			if i==5 or (j in [0,2,4] and i!=10): await _photo(t,place+str(j))
			if j==2:
				t._check(a._bottle.global_position.distance_to(d._guest._hl.global_position)<0.24,"Bottle passed to the player")
				d.animate(2.0)
				t._check(d._sip==0.0 and d._pass==1.0,"Put the bottle down even when the player waits")
			g.dlg.cool = 0.0
			g.dialog_advance()
		var black := false
		for _k in 300:
			if g.hud.fade.modulate.a>0.97: black = true
			if not g.cine_lock and not d.active: break
			await t._frames(1)
		t._check(black and not g.cine_lock and not g.escenas.on and g.escenas.extras.is_empty(),"Black then clear")
		var midnight := int(start+3>=24.0)
		t._check(g.clock_hold==(i!=6),"Restore previous clock state")
		t._check(absf(g.clock-fposmod(start+3,24))<(0.004 if i==6 else 0.0001) and g.day_n==was_day+midnight and g.weekday==(day+midnight)%7,"Exactly three hours incl. rollover "+g.clock_text())
		t._check(n.state!="busy" and a.activity=="" and not a._bottle.visible and g.player.visible and g.phase=="free" and g.hud.play_ui.visible and g.player.p.distance_to(player_at)<0.3,"Back at the same spot, control and routine restored")
		t._check(g.money==old_money and book==a.questions.book() and asked==int(g.stats.get("angelus_dia",-1)),"No cost, no debate or errand consumed")
		if i==3: await _photo(t,"despues")
		g.stats.erase("nadie_paso")
