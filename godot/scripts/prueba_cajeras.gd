extends RefCounted

const IDS := ["cajera_noche","cajera_mercamona","cajera_masahorro"]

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
	for id in IDS:
		var n = g.named[id]
		var shop: Dictionary = m.shop(id.trim_prefix("cajera_"))
		var room = shop.set
		var area: String = g.comunidad.neighbour_area(id,true,{})
		t._check(g.comunidad.in_guide(id) and g.comunidad.female(id) and area.to_lower()==shop.id,"Agenda | "+id+" · "+area)
		for near in [true,false]:
			var special := 0
			for day in 7:
				g.weekday = day
				g.day_n = day
				g.set_time(12.0)
				g.player.p = far
				m.settle()
				t._check(m.at_work(shop)==(day!=6),"Working at noon | %s %d"%[id,day])
				var start := 21.5
				if day==6:
					start = {"cajera_mercamona":8.0,"cajera_masahorro":9.5,"cajera_noche":10.5}[id]
					g.set_time(start-0.1)
					t._check(m._plan(id)[0]=="barrio","Sunday before leaving | "+id)
				g.set_time(start)
				g.time += 4.0
				var plan: Array = m._plan(id)
				var kind: String = plan[0]
				var end: float = plan[1]
				var target: Vector2 = m._walk_to(kind,id,g._pavement(room.out_spawn))
				if kind!="barrio": special += 1
				var elapsed := 0
				var arrived := false
				while g.clock<end:
					g.player.p = (n.p if p.out(n) else room.out_spawn)+Vector2(3,0) if near else far
					m.off_shift(n,room,m.open(shop),false)
					if m._arrived.has(id) and m.outing.get(id)==kind and n.p.distance_to(target)<(0.65 if day==6 else 3.0):
						arrived = true
						break
					sim._step(n)
					elapsed += 1
					g.time += 1.0
					g.clock += 24.0/g.day_seconds
				var spare := roundi((end-g.clock)*g.day_seconds/24.0)
				var label := "%s %d %s near=%s in %ds, %ds left"%[id,day,kind,near,elapsed,spare]
				t._check(arrived and p.out(n) and not m.at_work(shop) and spare>=sim.h.VISIT,label)
			t._check(special==3,"Two nights and Sunday | "+id)
		g.weekday = 0
		g.set_time(9.0)
		p.entering(room)
		t._check(m.at_work(shop) and not p.out(n) and n.p.distance_to(m.posts[id])<0.2,"Back at the till | "+id)
	g.weekday = 6
	g.set_time(11.0)
	g.player.p = far
	m.settle()
	p.horarios.reset()
	m._clerks_tick()
	var hub: Vector2 = g.world.plaza.spot(0.6,9.3)
	g.player.p = hub+Vector2(5,0)
	g.player.sync()
	for id in IDS:
		var n = g.named[id]
		n.visible = true
		n.tick_bark(30.0)
		n.sync()
		t._check(n.p.distance_to(hub)<1.5 and p.out(n),"Sunday in the square | "+id)
	p._corro_find()
	p._corro_tick(0.35)
	t._check(p._talks.any(func(c): return c.a.id in IDS and c.b.id in IDS),"Natural conversation in the square")
	if t.shots:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		var axis: Vector2 = hub.direction_to(g.world.plaza.spot(0.6,10.4))
		var centre: Vector3 = g.named.cajera_mercamona.global_position-Vector3(axis.x,0,axis.y)*1.1+Vector3.UP*1.52
		for i in 4:
			if i>0:
				for id in IDS:
					g.named[id].tick_bark(p.CORRO_GAP)
				p._corro_tick(p.CORRO_GAP)
			await t._view_at(centre+Vector3(-axis.x*7,1.35,-axis.y*7),centre,"cajeras_domingo_"+str(i),42.0)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	g.chavisca = true
	for id in IDS:
		var shop: Dictionary = m.shop(id.trim_prefix("cajera_"))
		p.entering(shop.set)
		t._check(m.at_work(shop) and not p.out(g.named[id]),"Golismeo | "+id)
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.player.p = original[6]
	g.chavisca = original[7]
	g.player.sync()
	m.settle()
