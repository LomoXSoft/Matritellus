extends RefCounted

const Wheel = preload("res://scripts/prorroga_ruleta.gd")
var util = preload("res://scripts/prueba_trasgo.gd").new()

func run(t,g,shots: bool) -> void:
	var d = g.world.cerveceria_terradas.dentro
	var clear := true
	for place in g.entradas.shops():
		if place!=d and place.get("in_door") is Vector2:
			clear = clear and place.in_door.distance_to(d.in_door)>60
	t._check(clear and d.body==null and g.entradas.set_id_of(d)=="set_prorroga" and g.entradas.set_at(d.in_spawn)==d,"separate lazy bar")
	g.phase = "free"
	g.player.visible = true
	g.cam.fov = 68
	g.set_time(20.3)
	g.money = 50
	g.comida.reset()
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,false))
	await t._frames(6)
	g.entradas.tick(1)
	t._check(g.entradas.enter_here()==d and d.open,"green arrow in the entrance aisle")
	g.entradas.enter()
	await t._frames(24)
	t._check(g.indoors and g.inside_of==d and d.visible,"enter La Prorroga")
	if g.inside_of!=d or d.maquinas_bar==null:
		return
	var games = d.maquinas_bar
	t._check(d.service.active and not d.terrace.service.active and d.service.waiter.visible and d.service.bartender.visible,"indoor team takes over")
	t._check(d.service.occupied.size()==2 and util._seats_taken(g,d) and not d.service.occupied.has(0),"one pair seated inside and one free table")
	t._check(d.service.players.size()==(2 if Settings.lean() else 3) and d.service.players.all(func(n): return n.visible and not n.away),"gaming room regulars")
	if shots:
		await _photo(t,g,d,"tele",Vector3(-4.78,2.99,5.79),Vector3(-7.59,2.24,6.21),49)
	t._check(d.chairs.size()==4 and absf(MapData.foot(d.in_spawn)-d.level)<0.02 and g.entradas.room(d).half>7,"seats, floor and camera")
	var check = preload("res://scripts/prueba_centro_dia.gd").new()
	t._check(check._walk(g,[d.in_spawn,d.spot(0,8.48),d.spot(-3.3,8.48),d.spot(-3.3,9.02)]),"clear route to bar")
	t._check(check._walk(g,[d.in_spawn,d.spot(0,10.64),d.spot(6.31,10.64)]),"clear route to all slots")
	t._check(check._walk(g,[d.in_spawn,d.spot(0,5.46),d.spot(4.97,5.46),d.spot(4.97,8.25)]),"clear route to arcade")
	if shots:
		await _photo(t,g,d,"sala",Vector3(0,2.39,2.1),Vector3(-0.2,1.32,7.92),68)
		await _photo(t,g,d,"barra",Vector3(-3.41,1.82,6.99),Vector3(-3.42,1.75,10.93),66)
		await _photo(t,g,d,"salon",Vector3(-0.05,2.37,3.98),Vector3(4.23,1.34,8.74),69)
		await _photo(t,g,d,"arcade",Vector3(1.82,1.95,4.14),Vector3(6.74,1.48,4.58),59)
		await _photo(t,g,d,"maquinas",Vector3(3.69,1.63,8.14),Vector3(3.71,1.47,11.98),65)
		await _photo(t,g,d,"mesas",Vector3(1.59,2.63,2.17),Vector3(-4.57,1.48,5.85),60)
	util._at(g,d.spot(-3.2,8.97))
	var drinks: int = g.fisico._record().wine
	g.money = 1
	g.interact()
	t._check(g._ask!=null and not g._ask.options[0][1].is_valid() and g._ask.sel==4,"no tab on credit")
	if g._ask!=null:
		g._choose(4)
	g.money = 50
	for i in 3:
		g.interact()
		if g._ask!=null:
			if shots and i==0:
				await t._shot("prorroga_carta")
			g._choose(i)
		t._check(g.fisico._record().wine==drinks+i+1 and is_instance_valid(d.dish),"served "+str(d.dishes[i]))
	t._check(g.money==41 and g.fisico._record().excess>0,"three drinks charged with excess tracked")
	util._at(g,d.chairs[0]+Vector2(0,0.71))
	g.interact()
	t._check(not g.sitting.is_empty(),"sit for tapas")
	g.interact()
	if g._ask!=null:
		g._choose(3)
	t._check(g.money==38 and g.comida.today()==1 and is_instance_valid(d.dish),"food served at the table")
	t._check(d.service.carrying,"indoor tray is on its way")
	for i in 100:
		d.service.tick(0.08)
	t._check(not d.service.carrying and d.dish.position.distance_to(d.service.destination)<0.02,"indoor tray arrives")
	g.stand_up()
	for m in games.cabinets:
		var p := Vector2(m.position.x,m.position.z-1.6)
		util._at(g,d.origin+p)
		g.interact()
		t._check(g._ask!=null and g._ask.get("cabinet")==m and m.near()==0,"independent "+str(m.NAMES[m.model]))
		if g._ask!=null:
			var money: int = g.money
			g._choose(0)
			t._check(g.money==money-1,"one euro per spin")
			for i in m.values.size():
				m.values[i] = i%5
			g._choose(1)
			g._choose(1)
	var last = games.cabinets[3]
	util._at(g,d.spot(last.position.x-last.OFFSET,last.position.z-1.54))
	var saved = g.stats.get("tomasa")
	g.stats.tomasa = "done"
	var packs: int = g.stats.get("inv",{}).get("cajetilla",0)
	var cash: int = g.money
	g.interact()
	if g._ask!=null:
		g._choose(0)
	t._check(g.money==cash-g.mostrador.GOODS.cajetilla.price and g.stats.inv.get("cajetilla",0)==packs+1,"one packet from the shared vending machine")
	if saved==null:
		g.stats.erase("tomasa")
	else:
		g.stats.tomasa = saved
	await _wheel(t,g,d,shots)
	for i in games.pads.size():
		var p: Vector2 = d.origin+games.pads[i]
		util._at(g,p)
		t._check(not games.prompt().is_empty() and games._pad()==i,"play spot "+games.PLAY[i])
		if i==roundi((d.service.pads[0].y-3.04)/1.54):
			for step in 18:
				d.service.tick(0.08)
			t._check(d.service.players[0].p.distance_to(g.player.p)>1.24,"neighbour steps aside at the arcade cabinet")
		g.interact()
		t._check(g.phase==["tokken","boxing","ladrillazo","canaston","rally"][i],"launch "+games.PLAY[i])
		match i:
			0: g.tokken._cancel()
			1: g.boxing._leave()
			2: g.ladrillazo.close()
			3: g.canaston.close()
			4: g.rally.close()
		t._check(g.inside_of==d and g.phase=="free" and g.player.p.distance_to(p)<0.03,"back in bar "+games.PLAY[i])
	await _football(t,g,d,shots)
	g.set_time(4)
	await t._frames(5)
	t._check(d.service.occupied.is_empty() and d.service.players.all(func(n): return n.away and not n.visible),"customers leave at closing")
	t._check(not d.open and games.prompt().is_empty() and not d.service.bartender.visible,"closed bar")
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,true))
	g.entradas.leave()
	t._check(not g.indoors and not d.visible and d.body.collision_layer==0 and g.player.p.distance_to(d.out_spawn)<0.04,"back on terrace even after closing")
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,false))
	t._check(g.entradas.enter_here()==null and g.entradas.shut_here()==d,"closed bar denies entry")
	g.set_time(10.0)
	var count: int = d.body.get_child_count()
	g.entradas.tick(1)
	g.entradas.enter()
	t._check(g.indoors and g.inside_of==d and d.body.get_child_count()==count and d.maquinas_bar==games and not games.wheel.visible,"reopen without duplicate cabinets or stale overlay")
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,true))
	g.entradas.leave()

func _football(t,g,d,shots: bool) -> void:
	var tv = d.maquinas_bar.tv
	var a = g.apuestas
	var f = a.futbol
	var cuartos: Dictionary = a.data().duplicate(true)
	var at: Vector2 = d.spot(-6.48,5.9)
	util._at(g,at)
	g.hud.play_ui.visible = true
	g.money = 50
	g._refresh_counts()
	g.hud.toast_slot.visible = false
	g.hud._toast_t = 0
	await t._frames(32)
	g.interact()
	t._check(g._ask!=null and g._ask.get("cabinet")==tv and g._ask.options.size()==3,"TV presents home and away odds")
	if g._ask==null or g._ask.options.size()!=3:
		return
	if shots:
		await t._shot("prorroga_cuotas")
	g._choose(2)
	t._check(g.phase=="free" and g.money==50 and not a.playing,"cancel TV without paying")
	g.interact()
	g._choose(0)
	var again: Callable = g._ask.options[0][1]
	a.force = true
	g._choose(0)
	again.call()
	a.force = null
	var stats: Dictionary = tv._data()
	t._check(g.money==40 and a.playing and stats.get("n")==1,"one charge even on duplicate input")
	await t._frames(42)
	t._check(f.film and f.campo.visible and tv.visible and not f._board.visible and f.players.size()==22,"broadcast with real footballers")
	if shots and f.film:
		await t._shot("prorroga_directo")
		await t._frames(60)
		await t._shot("prorroga_jugada")
	if f.film:
		g.interact()
		await t._frames(29)
		t._check(f.minute==90 and f.score[0]>f.score[1],"TV skip to agreed score")
		g.interact()
		await t._frames(42)
	t._check(g.money==55 and stats.get("won")==1 and not stats.has("bet") and not a.playing,"settle once at x1.5")
	t._check(g.inside_of==d and g.player.p.distance_to(at)<0.02 and not f.on and not tv.visible and not f.campo.visible and not g.in_cutscene(),"camera and player back in the pub")
	t._check(a.data()==cuartos and stats.get("next",0)>a.now_h()+23,"separate fixture and 24-hour cooldown")
	g.interact()
	t._check(g._ask!=null and g._ask.options.size()==1,"no second ticket for today's TV game")
	if g._ask!=null:
		g._choose(0)
	# Interrupted broadcasts are settled once through the same load path.
	stats.next = a.now_h()-1
	g.interact()
	if g._ask!=null and g._ask.options.size()==3:
		g._choose(1)
		a.force = false
		g._choose(0)
		a.force = null
		await t._frames(42)
		var due: int = a.payout(stats.bet)
		a.restore()
		a.restore()
		t._check(not tv.visible and not f.on and not stats.has("bet") and not g.in_cutscene() and g.money==45+due,"interrupted away win paid once on restore")
		t._check(a.data()==cuartos and not f.campo.visible and g.hud.tally.visible,"TV restore preserves stadium and HUD")
	else:
		t._check(false,"new TV game after the wait")
	g.hud.play_ui.visible = false

func _wheel(t,g,d,shots: bool) -> void:
	var wheel = d.maquinas_bar.wheel
	for bet in 5:
		var total := 0
		for i in 37:
			total += Wheel.payout(bet,i)
		t._check(total==36 and Wheel.payout(bet,0)==(36 if bet==4 else 0),"single-zero roulette payout "+str(bet))
	util._at(g,d.spot(3.12,5.87))
	var cash: int = g.money
	g.interact()
	t._check(g._ask!=null and g._ask.get("cabinet")==wheel,"roulette at table")
	if g._ask==null:
		return
	if shots:
		await t._shot("prorroga_apuestas")
	g._choose(0)
	t._check(wheel.spinning and g.money==cash-1,"stake charged")
	if shots:
		await t._shot("prorroga_ruleta")
	var payout := Wheel.payout(0,wheel.pocket)
	if wheel.spinning:
		g._choose(0)
	t._check(not wheel.spinning and g.money==cash-1+payout,"skipped spin settles once")
	g._choose(0)
	g._choose(4)
	var reveal: Callable = g._ask.options[0][1]
	wheel.pocket = 0
	wheel._process(3.3)
	t._check(g.money==cash-2+payout+36,"automatic payout on zero")
	reveal.call()
	t._check(g.money==cash-2+payout+36 and not wheel.spinning,"stale button cannot double a prize")
	g._choose(1)
	g.money = 0
	g.interact()
	t._check(g._ask!=null and g._ask.options.size()==1,"empty wallet can only leave")
	g._choose(0)
	g.money = cash

func _photo(t,g,d,id: String,eye: Vector3,aim: Vector3,fov: float) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.cam.global_position = d.transform*eye
	g.cam.look_at(d.transform*aim)
	g.cam.fov = fov
	await t._shot("prorroga_"+id)
	g.phase = "free"
	g.player.visible = true
