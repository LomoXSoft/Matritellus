extends RefCounted

func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var q = g.sintrom
	var c = g.comunidad
	var room = g.world.cuevas.dentro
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
	g.stats.erase("sintrom")
	g.stats.erase("sin_bego")
	g.stats.sin_turnos = ["barra"]
	for id in ["bego","manolo"]: c.data().met.erase(id)
	c.loaded()
	t._check(not c.met("bego") and not c.met("manolo"),"Working the bar does not introduce the couple")
	g.stats.sin_turnos.append("ropero")
	c.loaded()
	t._check(c.met("bego") and not c.met("manolo") and c.kin("bego").is_empty(),"Old cloakroom shift introduces Begoña")
	g.stats.sin_bego = 1
	c.loaded()
	t._check(not c.met("manolo"),"Photo offer alone does not introduce Manolo")
	g.stats.sin_bego = 2
	c.loaded()
	for n in q.couple:
		var first: bool = n.id=="bego"
		t._check(c.met(n.id) and c.female(n.id)==first and c.kin(n.id).size()==1 and c.in_guide(n.id)
			and c.neighbour_area(n.id,true,{})==Loc.t(n.id+"_agenda") and g.gacha.FIGURES.find(n.id)==(124 if first else 125)
			and g.gacha.count(n.id)==0,"Distinct guide and locked figure "+n.id)
		c.data().met.erase(n.id)
		c.loaded()
	g.stats.erase("sin_bego")
	var home: Vector2 = g._pavement(room.out_spawn)
	for watch in ["bego","manolo",""]:
		for day in 7:
			g.weekday = day
			g.day_n = day
			g.player.p = far
			g.set_time(9)
			g.time += 4.0
			var reached := {}
			var together := 0
			var budget := roundi(9.0*g.day_seconds/24.0)
			for elapsed in budget:
				g.player.p = (g.named[watch].p if elapsed>0 else home)+Vector2(3,0) if watch!="" else far
				q.couple_tick(1.0)
				for n in q.couple:
					var kind := "dos_fichas" if day>=5 else ("compra" if (n.id=="bego")==(day%2==0) else "bar")
					if not reached.has(n.id) and m._arrived.has(n.id) and m.outing.get(n.id)==kind and n.p.distance_to(m._walk_to(kind,n.id,home))<3:
						reached[n.id] = elapsed
					sim._step(n)
				if day>=5 and g.clock>=13 and g.clock<16 and m.outing.get("bego")=="dos_fichas" and reached.size()==2 and g.named.bego.p.distance_to(g.named.manolo.p)<2.5:
					together+=1
				g.time += 1.0
				g.clock += 24.0/g.day_seconds
			for n in q.couple:
				var desc := "%s day %d watch=%s in %ds, back %.1fm"%[n.id,day,watch,reached.get(n.id,-1),n.p.distance_to(home)]
				t._check(reached.has(n.id) and budget-reached.get(n.id,0)>=sim.h.VISIT and n.p.distance_to(home)<3.0,desc)
			if day>=5: t._check(together>=sim.h.VISIT,"Lunch together %ds"%together)
			g.player.p = far
			g.set_time(18.0)
			q.couple_tick(1.0)
			for n in q.couple:
				t._check(n.away and not p.out(n),"No duplicate at the club "+n.id)
	g.player.p = far
	g.set_time(9)
	q.couple_tick(1.0)
	for n in q.couple:
		g.talk_to(n)
		t._check(p.out(n) and not n.away and g.dlg!=null and g.dlg.from==n,"Street dialogue "+n.id)
		preload("res://scripts/prueba_sintrom.gd").new().skip(g)
	var chat := {"a":g.named.manolo,"b":g.named.bego}
	p.stories.choose(chat,"bego|manolo",g)
	t._check(chat.a==g.named.bego and chat.scripted==Loc.t("cruce_vec_fichas"),"Begoña opens their conversation")
	g.set_time(22)
	q.couple_tick(1.0)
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
