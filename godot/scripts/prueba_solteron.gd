extends RefCounted

func _at(g,day: int,hour: float):
	g.weekday = day
	g.set_time(hour)
	g.fiesta.sync(true)
	g.tenis.tick(3)
	g.tenis.tick(0.1)

func _picture(t,n,tag: String) -> void:
	var g = t.g
	var center: Vector3 = n.global_position+Vector3.UP*1.12
	var axis := Vector3(sin(n.h),0,cos(n.h))
	g.player.p = n.p+(Vector2(3.2,0) if tag=="solteron_sala" else Vector2(axis.x,axis.z)*6)
	g.player.sync()
	g.phase = "selfshot"
	g.hud.play_ui.hide()
	if tag=="solteron_sala":
		await t._view_at(center+Vector3(0,0.34,2.4),center,tag,56)
	else:
		await t._view_at(center+axis*4.75+Vector3.UP*0.47,center,tag,32)
	g.phase = "free"
	g.hud.play_ui.show()

func run(t) -> void:
	var g = t.g
	var T = g.tenis
	var a = T.men[0]
	var S = T.soltero
	var p = g.paseos
	var F = g.fiesta
	g.save_prefix = "user://selftest_solteron_"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.player.p = Vector2(-820,-330)
	g.player.sync()
	F.restore(false)
	_at(g,3,22.0)
	t._check(T.plan(0)[0]=="barrio","Solterón | no weekday nightlife")
	_at(g,4,19.5)
	t._check(a.away and T.playing_hour(),"Solterón | Friday tennis first")
	_at(g,4,21.5)
	t._check(p.out(a) and T.chat_key(a)=="solteron_bondiguilla" and is_instance_valid(S.glass) and a.p.distance_to(g.world.real_bar.door_bar)<4 and T.plan(1)[0]=="barrio","Solterón | La Bondiguilla after play, without his friend")
	if t.shots: await _picture(t,a,"solteron_bar")
	g.player.p = Vector2(-820,-330)
	g.day_n += 1
	_at(g,5,11.0)
	t._check(p.strolling(a) and T.chat_key(a)=="solteron_manana" and S.glass==null,"Solterón | next morning stroll, no glass")
	_at(g,5,23.5)
	t._check(T.chat_key(a)=="solteron_bondiguilla","Solterón | fallback before restoration")
	_at(g,5,19.0)
	F.restore(true)
	_at(g,5,22.0)
	t._check(S.dance.is_empty() and T.plan(0)[0]=="barrio","Solterón | one night out, no early club visit")
	g.side = {"id":"trabajo","who":"solteron"}
	_at(g,5,23.15)
	t._check(S.dance.is_empty(),"Solterón | honours delivery reservation")
	g.side = null
	_at(g,5,23.3)
	t._check(not S.dance.is_empty() and T.chat_key(a)=="solteron_cavernas" and not g.trabajos.free_for_job(a,false),"Solterón | inside and unavailable for deliveries")
	if not S.dance.is_empty():
		var on_floor: Vector2 = a.p
		var marciano_spot: Vector2 = F._unique_all().front()
		t._check(on_floor.distance_to(marciano_spot)<p.CORRO_R and on_floor.distance_to(marciano_spot+Vector2(1.75,0))<p.CORRO_R,"Solterón | within conversation range of both friends")
		g.day_n += 1
		_at(g,6,1.0)
		t._check(a.p==on_floor and F.people.all(func(e): return e.n.p.distance_to(a.p)>1.29),"Solterón | same spot after midnight, clear of dancers")
		g._use_door(true,F.dentro)
		g.player.p = a.p+Vector2(0,4)
		g.player.sync()
		F._dance(0.13)
		t._check(a.hand_at!=null,"Solterón | follows the hall beat")
		if t.shots: await _picture(t,a,"solteron_sala")
		p.interrupt(a)
		if is_instance_valid(g.marciano.n): p.interrupt(g.marciano.n)
		a.tick_bark(INF)
		S.next_bark = 0.0
		F._dance(0.1)
		S.outside(g,a,S.CLUB)
		if not a.is_barking():
			print("Solterón murmur state ",[a.still,a.visible,a.state,a.phone,a.guard,g.target_npc==a,p._wanted(a),p._street_free(a,true),g._ask!=null,g.dlg!=null,p._talks.size(),a.p.distance_to(g.player.p)])
		t._check(a.is_barking(),"Solterón | room for a murmur while dancing")
		a.tick_bark(INF)
		if not g.marciano.dance.is_empty():
			p.start_corrillo(g.marciano.n,a)
			var c: Dictionary = p._talks.back()
			t._check(c.a==a and c.get("topic")=="soltero_dj" and a.hand_at==null,"Solterón | Marciano stops dancing to chat")
			p.interrupt(a)
		g._use_door(false)
		g.player.p = Vector2(-820,-330)
		g.player.sync()
		_at(g,6,2.51)
		t._check(S.dance.is_empty() and a.hand_at==null and a.p.distance_to(F.dentro.out_spawn)<6,"Solterón | returns to street at closing time")
	var language: String = Loc.lang
	var translated := true
	for lang in Loc.LANGS:
		Loc.lang = lang
		for k in Loc.TX:
			if String(k).begins_with("cruce_soltero_"):
				translated = translated and Loc.t(k) is Array and Loc.t(k).size()==4
		for key in ["solteron_bondiguilla","solteron_cavernas","solteron_manana","tenis_charla","solteron_paseo","solteron_calle","solteron_tercero"]:
			translated = translated and Loc.t(key).size()==Loc.TX[key].es.size()
	Loc.lang = language
	t._check(translated,"Solterón | four turns and complete dialogue pools across all languages")
	var scripts := true
	for key in p.stories.PAIRS:
		if not key.contains("solteron"): continue
		var ids = key.split("|")
		for i in 2:
			var c := {"a":g.named[ids[i]],"b":g.named[ids[1-i]]}
			var live: String = p._pair(c.a,c.b)
			p.stories.choose(c,live,g)
			scripts = scripts and live==key and c.a.id==p.stories.PAIRS[key][0] and c.scripted is Array and c.scripted.size()==4
	t._check(scripts,"Solterón | partner voices in either encounter order")
	var passer = preload("res://scripts/npc.gd").new()
	var refreshed := true
	for age in ["kid","young","adult","old"]:
		passer.age_group = age
		var pair: String = "#"+age+"|solteron"
		var c := {"a":passer,"b":a}
		p.stories.choose(c,pair,g)
		refreshed = refreshed and c.a==a and c.topic=="soltero_"+age
		p.stories.choose(c,pair,g)
		refreshed = refreshed and c.topic!="soltero_"+age
	passer.free()
	t._check(refreshed,"Solterón | four age groups, no immediate repeat")
	_at(g,6,17.0)
	g._use_door(true,T.campo)
	await t._frames(24)
	T.tick(0.1)
	t._check(T.on and S.dance.is_empty() and not p.out(a),"Solterón | Sunday’s regular match")
	if not T.on: return
	g.player.p = a.p+Vector2(4,4)
	g.player.sync()
	S.freshen(a,2.4,true)
	S.freshen(a,1.62,true)
	t._check(is_instance_valid(S.perfume) and S.perfume.get_parent()==a._hl and T.rackets.front().get_parent()==a._hr,"Solterón | cologne in the free hand")
	if t.shots:
		g.phase = "selfshot"
		g.hud.play_ui.hide()
		var look: Vector3 = a.global_position+Vector3.UP*1.14
		var forward := Vector3(sin(a.h),0,cos(a.h))
		var eye := look+forward*4+Vector3.UP*0.33
		await t._view_at(eye,look,"solteron_colonia",34)
		g.phase = "free"
		g.hud.play_ui.show()
	S.freshen(a,0.0,true)
	t._check(S.perfume==null,"Solterón | bottle away before serve")
	g._use_door(false)
