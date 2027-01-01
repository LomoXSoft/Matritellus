extends RefCounted

func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var st = g.taquilla
	var station = g.world.estacion
	var room = station.dentro
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	var original := [g.day_n,g.weekday,g.clock,g.time,p.on,g.dev_blind,g.player.p,g.chavisca,station.restored]
	var saved: Dictionary = g.stats.duplicate(true)
	var c = g.comunidad
	g.menu.close()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.set_rain(false,1e9)
	var far := Vector2(7000,7000)
	g.player.p = far
	g.stats.erase("taquinoche")
	g.stats.taquillera = 0
	c.data().met.erase("taquillera")
	c.data().met.erase("taquinoche")
	c.loaded()
	t._check(c.met("taquillera") and not c.met("taquinoche") and c.kin("taquillera").is_empty() and not g.gacha.count("taquillera"),"Day zero at the ticket window only unlocks Dorotea")
	g.stats.taquinoche = 2
	c.loaded()
	for n in [st.n,st.n2]:
		var area: String = c.neighbour_area(n.id,true,{})
		t._check(c.met(n.id) and c.female(n.id) and c.in_guide(n.id) and c.kin(n.id).size()==1
			and area=="Estación de autobuses · "+("07:00–21:00" if n==st.n else "21:00–07:00")
			and g.gacha.FIGURES.find(n.id)==(120 if n==st.n else 121),"Agenda and album | "+n.id+" · "+area)
	station.set_restored(false)
	st.tick(1.0)
	t._check(st.n.away and st.n2.away and not p.out(st.n) and not p.out(st.n2),"Both away until station reopens")
	station.set_restored(true)
	for n in [st.n,st.n2]:
		for near in [true,false]:
			for day in 7:
				g.weekday = day
				g.day_n = day
				g.player.p = far
				var morning: bool = day in [0,2,4] if n==st.n else day in [0,2,5,6]
				var start: float = (5.0 if morning else 21.0) if n==st.n else (7.0 if morning else 15.0)
				var kind: String = ("parque_estacion" if morning else "cristo") if n==st.n else ("bar" if morning else "ferial")
				var back: bool = (n==st.n)==morning
				var shift: float = 7.0 if n==st.n else 21.0
				g.set_time(12.0 if n==st.n else 3.0)
				p.entering(room)
				t._check(not n.away and not p.out(n) and n.p==room.clerk_spot,"Window | %s %d"%[n.id,day])
				g.set_time(start)
				g.time += 4.0
				var plan: Array = m._plan(n.id)
				var end: float = plan[1]
				var home: Vector2 = g._pavement(room.out_spawn)
				var target: Vector2 = m._walk_to(kind,n.id,home)
				if near and day<2:
					print("Walk ",kind," ",home," to ",target," metres ",roundi(sim.h._duration(home,p.route(home,target),1.0))," / ",roundi(sim.h._duration(target,p.route(target,home),1.0)))
				var reached := -1
				var budget := roundi((end-start)*g.day_seconds/24.0)
				for elapsed in budget:
					g.player.p = (n.p if p.out(n) else room.out_spawn)+Vector2(3,0) if near else far
					m.off_shift(n,room,st.shift_of(n),false)
					if reached<0 and m._arrived.has(n.id) and m.outing.get(n.id)==kind and n.p.distance_to(target)<3.0:
						reached = elapsed
						if not back: break
					sim._step(n)
					g.time += 1.0
					g.clock += 24.0/g.day_seconds
				var desc := "%s day %d %s near=%s in %ds, %ds left"%[n.id,day,kind,near,reached,budget-reached]
				t._check(plan[0]==kind and reached>=0 and budget-reached>=sim.h.VISIT and p.out(n) and not n.away,desc)
				if back:
					t._check(n.p.distance_to(home)<3.0,"Return | "+desc)
				g.set_time(shift+0.5)
				p.entering(room)
				t._check(not p.out(n) and n.p==room.clerk_spot and not n.away and st.relief==null,"Shift resumes | "+desc)
	for hour in [7.05,21.05]:
		g.set_time(hour)
		p.entering(room)
		var seller = st.n if hour<8 else st.n2
		var other = st.n2 if seller==st.n else st.n
		g.indoors = true
		g.inside_of = room
		p._last_t.clear()
		st.tick(1.0)
		t._check(st.relief==other and seller.p==room.clerk_spot and seller.p!=other.p and p.corrillo_with(seller)
			and p._talks.back().topic==("vec_relevo_manana" if seller==st.n else "vec_billete_vuelta"),"Handover | "+seller.id)
		g.talk_to(seller)
		t._check(g._ask!=null and g._ask.from==seller and not p.corrillo_with(seller),"Ticket sales | "+seller.id)
		g._ask = null
		g.talk_npc = null
		g.phase = "free"
		g.talk_to(other)
		t._check(g._ask==null and g.dlg!=null,"Off duty conversation | "+other.id)
		g.dlg = null
		g.talk_npc = null
		g.phase = "free"
		g.indoors = false
		g.inside_of = null
		st.tick(1.0)
	g.stats = saved
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.player.p = original[6]
	g.chavisca = original[7]
	station.set_restored(original[8])
	st.tick(1.0)
