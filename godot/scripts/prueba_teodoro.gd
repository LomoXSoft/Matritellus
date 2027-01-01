extends RefCounted

const ID := "dependiente_vet"

func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	var original := [g.day_n,g.weekday,g.clock,g.time,p.on,g.dev_blind,g.player.p,g.chavisca]
	g.menu.close()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.set_rain(false,1e9)
	var far := Vector2(7000,7000)
	var n = g.named[ID]
	var shop: Dictionary = m.shop("vet2")
	var room = shop.set
	var c = g.comunidad
	var before: Dictionary = g.stats.com.duplicate(true)
	g.stats.com.met.erase("croqueta")
	c.meet(ID,true)
	t._check(c.in_guide(ID) and c.name_of(ID)=="Teodoro «El Perrero»" and c.kin(ID).is_empty()
		and c.neighbour_area(ID,true,{})=="Centro Veterinario Valdeacero" and g.gacha.FIGURES.find(ID)==119,"Teodoro | Valdeacero and figure 120")
	c.meet("croqueta",true)
	t._check(c.kin(ID)==["Le guarda galletas a Croqueta"] and c.kin("croqueta").has("Le pide galletas a "+c.name_of(ID)),"Croqueta | "+str(c.kin(ID))+" · "+str(c.kin("croqueta")))
	g.stats.com = before
	for near in [true,false]:
		for day in 7:
			g.weekday = day
			g.day_n = day
			g.player.p = far
			g.set_time(11.0)
			m.settle()
			t._check(m.at_work(shop)==(day!=6),"Morning | %d"%day)
			var lunch := day in [0,2,4]
			var start: float = [14.0,20.5,14.0,20.5,14.0,16.0,10.0][day]
			g.set_time(start)
			g.time += 4.0
			var plan: Array = m._plan(ID)
			var kind: String = plan[0]
			var end: float = plan[1]
			var home: Vector2 = g._pavement(room.out_spawn)
			var target: Vector2 = m._walk_to(kind,ID,home)
			var elapsed := 0
			var reached := -1
			var budget := roundi((end-start)*g.day_seconds/24.0)
			while elapsed<budget:
				g.player.p = (n.p if p.out(n) else room.out_spawn)+Vector2(3,0) if near else far
				m.off_shift(n,room,m.open(shop),false)
				if reached<0 and m._arrived.has(ID) and m.outing.get(ID)==kind and n.p.distance_to(target)<3.0:
					reached = elapsed
					if not lunch: break
				sim._step(n)
				elapsed += 1
				g.time += 1.0
				g.clock += 24.0/g.day_seconds
			var desc := "day %d %s near=%s in %ds, %ds left"%[day,kind,near,reached,budget-reached]
			t._check(kind==("comida" if lunch else ("square" if day==6 else "cerro")) and reached>=0 and budget-reached>=sim.h.VISIT and p.out(n) and not m.at_work(shop),desc)
			if lunch:
				t._check(n.p.distance_to(home)<3.0,"Return | "+desc)
			g.set_time(17.0 if day<5 else 11.0)
			if day==6: g.weekday = 0
			p.entering(room)
			t._check(m.at_work(shop) and not p.out(n) and n.p.distance_to(m.posts[ID])<0.2,"Back at the counter | "+desc)
	g.weekday = 6
	g.set_time(12.0)
	g.chavisca = true
	g.player.p = far
	m.settle()
	m._clerks_tick()
	t._check(m.at_work(shop) and not p.out(n),"Vet | open in Golismeo")
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.player.p = original[6]
	g.chavisca = original[7]
	m.settle()
