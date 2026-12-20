extends RefCounted

func _walk_to(g,p,q: Vector2) -> void:
	p.bath._place(q)
	g.player.sync()
	for i in 12:
		g._find_interaction()

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.fondo_casa.ocio_quiet = true
	g.weekday = 1
	g.day_n = 3
	g.dev_blind = true
	g.set_time(10.5)
	var p = g.world.climatizada.dentro
	var club = p.swimmers
	var b = p.bath
	var photo := preload("res://scripts/prueba_climatizada.gd").new()
	g.stats[p.PASS_KEY] = {"start":3,"days":30}
	g._use_door(true,p)
	await t._frames(24)
	club.sync(true)
	var a = club.people[0]
	var f = club.people[1]
	var full: int = club.count_wanted()
	t._check(club.active.size()==full and full==(4 if Settings.lean() else 7),"Morning rush respects the crowd setting")
	t._check(a.n==g.named.toni_pato and f.n==g.named.felisa_tesorera and g.comunidad.in_guide(a.n.id) and g.comunidad.in_guide(f.n.id),"Both regulars in the guide")
	t._check(a.n.neck.has_node("LenteIzq") and a.n.neck.has_node("LenteDer") and a.n.look.build>1.2 and f.n.voice=="old_f" and f.gear.size()==2,"Goggles, stocky build and foam weights")
	t._check(a.n.look_data.top==5 and f.n.look_data.top==7,"Street appearances remain available to the album")
	_walk_to(g,p,Vector2(32.16,-1.0))
	await t._frames(14)
	var traffic := true
	var clear := true
	var feet := true
	var start: float = f.n._hr.global_position.y
	var min_y := start
	var max_y := start
	var old: int = a.laps
	for k in 800:
		club.step(0.05)
		for i in club.active:
			var m = club.active[i]
			var q: Vector2 = p._to_frame(m.n.p)
			if club.LANES[i]>=0:
				traffic = traffic and p.LAP.has_point(q) and int((q.y-p.LAP.position.y)/p.LANE)==club.LANES[i]
			else:
				traffic = traffic and p.SCHOOL.has_point(q)
			for ladder in b.ladders:
				clear = clear and ladder.point.distance_to(q)>1.9
			feet = feet and absf(m.n.global_position.y-p.level)<0.02
		min_y = minf(min_y,f.n._hr.global_position.y)
		max_y = maxf(max_y,f.n._hr.global_position.y)
	t._check(traffic and feet and a.laps>=old+2,"Forty seconds of lengths, turns and class within bounds")
	t._check(clear,"All ladders and the ramp remain free")
	t._check(max_y-min_y>0.85 and f.gear[0].global_position.distance_to(f.n._hl.global_position)<0.005,"Aquagym raises both weights with the hands")
	a.sign = 1
	a.distance = 8.3
	a.rest = 0
	a.stroke = 0.6
	a.pace = 1
	club._clock = 0.85
	club.step(0)
	for m in club.active.values():
		m.n.tick_bark(30)
		m.n.set_blink(0)
		m.n.reset_physics_interpolation()
	if shots:
		await photo._photo(t,g,p,"pato",[45.29,1.62,-2.62],[42.24,0.53,-1.0],36)
		await photo._photo(t,g,p,"largos",[32.1,3.8,-4.8],[45,0.12,0.5],64)
		await photo._photo(t,g,p,"felisa",[42.68,1.64,12.42],[41.6,0.83,15.38],38)
		await photo._photo(t,g,p,"aquagym",[41.04,3.54,10.26],[41.52,0.62,17.14],48)
	a.distance = 0.015
	a.sign = -1
	a.voice = 0
	club.step(0.05)
	t._check(a.n.is_barking() and a.rest>0,"Toñi catches his breath at the wall")
	_walk_to(g,p,Vector2(32.16,-1.0))
	g.interact()
	t._check(g.dlg!=null and g.dlg.get("from")==a.n,"Talk to Toñi from the turning end")
	await t._skip_dialog(false)
	_walk_to(g,p,Vector2(41.6,13.43))
	g.interact()
	t._check(g.dlg!=null and g.dlg.get("from")==f.n,"Talk to Felisa from the deck")
	await t._skip_dialog(false)
	t._check(g.comunidad.met(a.n.id) and g.comunidad.met(f.n.id),"Conversations unlock both profiles")
	b._change(0)
	b.basin = 0
	a.sign = 1
	a.distance = 5
	a.rest = 0
	b._place(Vector2(41.12,-1))
	var saved: Vector2 = g.player.p
	for i in 35:
		club.step(0.05)
	t._check(a.pace<0.1 and absf(a.offset)>0.5,"Swimmer yields at the centre of the lane")
	t._check(g.player.p==saved and b._action()=="dive","No push or lost dive control")
	b._depth = 1
	for i in 30:
		club.step(0.05)
	t._check(a.distance>8,"Clear passage over a diving player")
	b._depth = 0
	b.basin = 1
	b._place(Vector2(41.6,15.38))
	for i in 20:
		club.step(0.05)
	t._check(absf(f.offset)>0.95 and b._action()=="float","Felisa leaves room to wade")
	b._dry()
	b._place(Vector2(3.35,0))
	g.set_time(14.5)
	club.sync(true)
	t._check(club.active.size()==3,"Quiet lunch period")
	g.set_time(17.5)
	club.sync(true)
	t._check(club.active.size()==full and g.npcs.count(f.n)==1,"Evening arrivals reuse existing visitors")
	g.set_time(21.75)
	club.sync(true)
	t._check(club.active.size()==2,"Only the regulars stay for the last half-hour")
	g._use_door(false,p)
	t._check(club.active.is_empty() and f.gear.is_empty() and a.inside and f.inside,"No animated visitors or loose weights between visits")
	g._use_door(true,p)
	await t._frames(10)
	t._check(club.active.size()==2 and f.gear.size()==2 and g.npcs.count(a.n)==1,"Return to the same people")
	g.weekday = 6
	g.set_time(14.05)
	await t._frames(16)
	club.sync()
	t._check(not g.indoors and not a.inside and not f.inside and club.active.is_empty(),"Sunday closing returns both to town")
	t._check(a.n.look==a.n.look_data and f.n.look==f.n.look_data and a.n.inner.rotation.length()<0.1 and f.n.inner.position.length()<0.12,"Street clothes and standing poses restored")
	g.chavisca = true
	t._check(p.open and club.count_wanted()==0,"No swimmers after hours in exploration")
