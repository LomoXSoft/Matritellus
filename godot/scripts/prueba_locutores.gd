extends RefCounted

func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var q = g.archivo
	var c = g.comunidad
	var room = g.world.juventud.dentro
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	var original := [g.day_n,g.weekday,g.clock,g.time,p.on,g.dev_blind,g.player.p,g.chavisca,g.clock_hold]
	var saved: Dictionary = g.stats.duplicate(true)
	var far := Vector2(7000,7000)
	g.menu.close()
	g.phase = "free"
	g.clock_hold = false
	g.chavisca = false
	g.dev_blind = true
	g.player.p = far
	p.on = true
	g.stats.sintrom = "done"
	g.stats.archivo_maruja = "radio"
	g.stats.erase("ar_best")
	for id in ["wences","justi"]: c.data().met.erase(id)
	c.loaded()
	t._check(not c.met("justi") and not c.met("wences"),"Delivering microphones does not introduce either host")
	g.stats.ar_best = 0
	c.loaded()
	t._check(q.hosts.size()==2 and c.met("justi") and c.met("wences") and c.kin("wences").size()==1,"A past quiz, even with no points, introduces the pair")
	for n in q.hosts:
		var first: bool = n.id=="wences"
		t._check(c.female(n.id)!=first and c.in_guide(n.id) and c.neighbour_area(n.id,true,{})==Loc.t("patio_agenda")
			and g.gacha.FIGURES.find(n.id)==(122 if first else 123) and g.gacha.count(n.id)==0,"Distinct guide and locked figure "+n.id)
		c.data().met.erase(n.id)
	g.stats.erase("ar_best")
	g.stats.erase("sintrom")
	var home: Vector2 = g._pavement(room.out_spawn)
	for near in [true,false]:
		for day in 7:
			g.weekday = day
			g.day_n = day
			g.player.p = far
			g.set_time(8.0)
			g.time += 4.0
			var reached := {}
			var budget := roundi(8.0*g.day_seconds/24.0)
			for elapsed in budget:
				g.player.p = home if near else far
				if near and elapsed>0: g.player.p = g.named.wences.p+Vector2(3,0)
				q.hosts_tick(1.0)
				for n in q.hosts:
					var kind := "cafe_patio" if day>=5 else ("cristo" if (n.id=="wences")== (day%2==0) else "bar")
					if not reached.has(n.id) and m._arrived.has(n.id) and m.outing.get(n.id)==kind and n.p.distance_to(m._walk_to(kind,n.id,home))<3:
						reached[n.id] = elapsed
					sim._step(n)
				g.time += 1.0
				g.clock += 24.0/g.day_seconds
			for n in q.hosts:
				var desc := "%s day %d near=%s in %ds, back %.1fm"%[n.id,day,near,reached.get(n.id,-1),n.p.distance_to(home)]
				t._check(reached.has(n.id) and budget-reached.get(n.id,0)>=sim.h.VISIT and n.p.distance_to(home)<3.0,desc)
			g.player.p = far
			g.set_time(16.0)
			q.hosts_tick(1.0)
			for n in q.hosts:
				t._check(n.away and not p.out(n),"No duplicate while on air "+n.id)
	g.set_time(17)
	g.stats.sintrom = "done"
	g.indoors = true
	g.inside_of = room
	g.player.p = room.ORIGIN+q.MIC
	q.interact()
	t._check(g.dlg!=null and q.scene!=null and q.scene.kind=="radio" and c.met("wences") and c.met("justi"),"Meet the pair at the microphone")
	preload("res://scripts/prueba_archivo.gd").new().skip(g)
	t._check(g._ask!=null,"Quiz still available")
	if g._ask!=null: g._ask_pick(1)
	q.clear()
	g.indoors = false
	g.inside_of = null
	g.player.p = far
	g.set_time(9)
	q.hosts_tick(1.0)
	for n in q.hosts:
		g.talk_to(n)
		t._check(p.out(n) and not n.away and g.dlg!=null and g.dlg.from==n,"Street dialogue "+n.id)
		preload("res://scripts/prueba_archivo.gd").new().skip(g)
	g.set_time(22)
	q.hosts_tick(1.0)
	g.stats = saved
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.player.p = original[6]
	g.chavisca = original[7]
	g.clock_hold = original[8]
