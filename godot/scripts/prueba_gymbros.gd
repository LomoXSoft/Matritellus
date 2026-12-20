extends RefCounted

func _picture(t,g,p,key: String,eye: Vector3,focus: Vector3,fov: float) -> void:
	var photo := preload("res://scripts/prueba_climatizada.gd").new()
	await photo._photo(t,g,p,key,[eye.x,eye.y,eye.z],[focus.x,focus.y,focus.z],fov)

func _advance(crew,seconds: float) -> void:
	for i in roundi(seconds*20):
		crew.step(0.05)

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.fondo_casa.ocio_quiet = true
	g.weekday = 1
	g.day_n = 3
	g.set_time(13)
	var p = g.world.climatizada.dentro
	var crew = p.crew
	t._check(crew!=null and crew.members.size()==3,"Three unique regulars")
	if crew==null:
		return
	g.stats[p.PASS_KEY] = {"start":3,"days":30}
	g._use_door(true,p)
	await t._frames(32)
	crew.schedule()
	var group: Array = crew.members
	var known := true
	for m in group:
		var n = m.n
		known = known and n==g.named[n.id] and g.comunidad.in_guide(n.id) and not g.gacha.look_of(n.id).is_empty()
		known = known and n.shown_name()!=n.name_key and Loc.t(n.lines_key) is Array
	t._check(known and group[2].n.voice=="old_m" and group[2].n.physique=="mazao","Names, physiques, dialogue and guide match")
	var occupied: bool = group.all(func(m): return m.inside and m.working and m.n.visible and m.n.state=="busy")
	t._check(occupied,"Bike, dumbbells and bench in use on arrival")
	if not occupied:
		for m in group:
			print(m.n.id," ",m.inside," ",m.working," ",m.n.state," ",m.n.visible," ",m.n.p)
		return
	p.bath._place(Vector2(3.21,11.51))
	g.player.sync()
	await t._frames(18)
	t._check(group.all(func(m): return m.n.inner.is_visible_in_tree() and absf(m.n.global_position.y-p.level)<0.015),"All regulars on the gym floor")
	p.bath._place(Vector2(3.4,0))
	g.player.sync()
	var gym = p.bath.gym
	var walk := preload("res://scripts/prueba_piscina_verano.gd").new()
	var clear := true
	for i in crew.SIDE.size():
		var points: Array = [crew.SIDE[i]]+crew.PATH[i]+[crew.SIDE[(i+1)%6]]
		clear = clear and walk._walk(g,p,points)
		var queue := [crew.SIDE[i],crew.WAIT[i]]
		if i==crew.PRESS:
			queue.insert(1,Vector2(7.68,11.54))
		clear = clear and walk._walk(g,p,queue)
	t._check(clear,"Walking lanes clear of static equipment")
	var progress = g.stats.get("fisico",{}).duplicate(true)
	var seen := [{},{},{}]
	var separate := true
	for batch in 6:
		for i in 3:
			var m = group[i]
			if m.working:
				seen[i][m.stop] = true
		if shots and batch==0:
			await _picture(t,g,p,"panda",Vector3(3.96,4.38,14.95),Vector3(6,1.1,10.05),76)
			await _picture(t,g,p,"izan",Vector3(3.69,2.42,7.77),Vector3(1.81,1.49,9.64),61)
			await _picture(t,g,p,"ruben",Vector3(6.03,2.4,11.02),Vector3(8.745,1,9.02),45)
			await _picture(t,g,p,"banco_julio",Vector3(5.76,3.54,10.3),Vector3(8.59,1.29,11.54),49)
		if shots and batch==2:
			await _picture(t,g,p,"jogan_bici",Vector3(6.23,2.43,11.11),Vector3(4.36,1.48,13.04),59)
		if shots and batch==5:
			await _picture(t,g,p,"jogan",Vector3(6.23,2.1,10.86),Vector3(8.745,1.04,9.02),46)
		crew.elapsed = crew.ROUND-0.01
		crew.step(0.04)
		t._check(group.all(func(m): return not m.route.is_empty() and m.weights.is_empty()),"Round %d releases loose weights before walking" % (batch+1))
		for j in 108:
			crew.step(0.05)
			for i in 3:
				separate = separate and group[i].at.distance_to(group[(i+1)%3].at)>0.84
	t._check(separate and seen.all(func(s): return s.size()==6),"All three rotate through all six stops without overlapping")
	t._check(progress==g.stats.get("fisico",{}),"Neighbours never train the player")
	p.bath._place(Vector2(7.84,9.26))
	g.player.sync()
	crew._next_line = 0
	crew._chat = 0
	for i in 3:
		crew._next_line = 0
		crew.step(0.04)
		t._check(group[i].n.is_barking(),"Exchange line %d" % (i+1))
		group[i].n.tick_bark(30)
	var conversations := true
	for i in 3:
		var n = group[i].n
		p.bath._place([Vector2(2.84,9.5),Vector2(7.97,9.05),Vector2(8.07,10.59)][i])
		g.player.sync()
		for j in 10:
			g._find_interaction()
		g.interact()
		if g._ask!=null and g._ask.options.size()==3:
			g._choose(1)
		conversations = conversations and g.dlg!=null and g.dlg.get("from")==n
		await t._skip_dialog(false)
		conversations = conversations and g.comunidad.met(n.id)
	t._check(conversations,"All three can be met through the equipment menu")
	var exercise := preload("res://scripts/prueba_gimnasio.gd").new()
	var yielded := true
	for q in [Vector2(2.84,9.5),Vector2(8.5,8.15),Vector2(8.07,10.59)]:
		if not exercise._start(g,q):
			yielded = false
			break
		_advance(crew,0.5)
		if shots:
			await t._frames(18)
			await exercise._shot(t,g,"relevo_"+gym.mode)
		for m in group:
			yielded = yielded and m.at.distance_to(p.bath._at())>0.85
		gym.stop(true)
		p.bath._place(Vector2(3.4,0))
		_advance(crew,0.2)
	t._check(yielded,"Occupied machines can be used without sharing a pose")
	exercise._start(g,Vector2(8.07,10.59))
	_advance(crew,crew.ROUND*3)
	t._check(gym.mode=="press" and group.all(func(m): return m.weights.size()!=1 and m.at.distance_to(gym.Rig.BENCH)>0.85),"Bench stays reserved during rotations")
	t._check(group.all(func(m): return m.route.is_empty()),"Walkers can pass a reserved bench")
	gym.stop(true)
	g._use_door(false,p)
	t._check(group.all(func(m): return m.inside and not m.working and m.weights.is_empty()),"Leaving unloads props and retains the same regulars")
	g._use_door(true,p)
	await t._frames(12)
	t._check(group.all(func(m): return m.working and m.n==g.named[m.n.id] and g.npcs.count(m.n)==1),"No clones on re-entry")
	g.dev_blind = true
	g.weekday = 6
	g.set_time(14.03)
	await t._frames(14)
	crew.schedule()
	t._check(not g.indoors and group.all(func(m): return not m.inside and not m.n.has_meta("gym_regular") and m.n.state!="busy" and m.n.p.distance_to(m.street)<5),"Sunday closing returns everyone to town")
	g.set_time(10.03)
	crew.schedule()
	t._check(group.all(func(m): return m.inside and not m.working),"Opening reserves their time without running an empty room")
