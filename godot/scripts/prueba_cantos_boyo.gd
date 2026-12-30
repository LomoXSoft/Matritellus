extends RefCounted

# Follow them on foot, then repeat with the player on the other side of town.
func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	var original := [g.day_n,g.weekday,g.clock,g.time,p.on,g.dev_blind,g.chavisca,g.player.p]
	g.menu.close()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.set_rain(false,1e9)
	var far := Vector2(7000,7000)
	for id in ["moda_cantos","boyo"]:
		var shoes: bool = id=="moda_cantos"
		var n = g.named[id]
		var room = g.world.cantos.dentro if shoes else m.boyo.inside
		var area: String = g.comunidad.neighbour_area(id,true,{})
		t._check(g.comunidad.in_guide(id) and g.comunidad.female(id)==shoes and area==(Loc.t(id) if shoes else "Cá Boyo"),"Agenda | "+id+" · "+area)
		for near in [true,false]:
			for day in 7:
				g.weekday = day
				g.day_n = day
				var visits := 0
				for start in ([10.0,16.0] if day==6 else [14.0,21.0]):
					g.set_time(start)
					var plan: Array = m._plan(id) if shoes else m.boyo._visit()
					var kind: String = plan[0]
					if kind=="barrio": continue
					visits += 1
					if shoes:
						g.world.cantos.refresh()
					else:
						g.world.boyo.set_open(g.world.boyo.open_at(day,start))
					g.time += 4.0
					var end: float = plan[1]
					var elapsed := 0
					var reached_at := -1
					var goal: Vector2 = m._walk_to(kind,id,g._pavement(room.out_spawn)) if shoes else m.boyo._destination(kind)
					while g.clock<end:
						g.player.p = (n.p if p.out(n) else room.out_spawn)+Vector2(3,0) if near else far
						if shoes:
							g.tiendas_ropa._shift(n,room)
						else:
							m.boyo.outside(room.open,false)
						var arrived: bool = (m._arrived.has(id) and m.outing.get(id)==kind) if shoes else (m.boyo.arrived and m.boyo.activity==kind)
						if reached_at<0 and arrived and n.p.distance_to(goal)<3.0:
							reached_at = elapsed
							if end!=17.0: break
						sim._step(n)
						elapsed += 1
						g.time += 1.0
						g.clock += 24.0/g.day_seconds
					var spare := roundi((end-start)*g.day_seconds/24.0)-reached_at
					var label := "%s %d %s near=%s in %ds, %ds left"%[id,day,kind,near,reached_at,spare]
					t._check(reached_at>=0 and p.out(n) and not room.open and spare>=sim.h.VISIT,label)
					if end==17.0:
						t._check(n.p.distance_to(p.walk_spot(n))<3.0,"Back before opening | "+label)
					g.player.p = far
					if shoes:
						m.off_shift(n,room,true,true)
					else:
						m.boyo.outside(true,true)
				t._check(visits==(2 if day==6 and not shoes else 1),"Outings | %s %d"%[id,day])
		g.weekday = 0
		g.set_time(14.5)
		if shoes:
			g.world.cantos.refresh()
			g.tiendas_ropa._shift(n,room)
		else:
			m.boyo.outside(false,false)
		t._check(p.out(n) and not n.away,"On the street | "+id)
		g.set_time(17.5)
		g.world.cantos.refresh()
		g.world.boyo.set_open(true)
		p.entering(room)
		t._check(not p.out(n) and not n.away and n==g.named[id],"Counter after time jump | "+id)
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.chavisca = original[6]
	g.player.p = original[7]
