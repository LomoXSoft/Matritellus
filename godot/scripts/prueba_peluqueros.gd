extends RefCounted

# A week beside each stylist and a week away, with the same clock as the town.
func run(t,g) -> void:
	var shops = g.tiendas_ropa
	var shifts = shops.shifts
	var P = g.paseos
	# Do not leave the next shop test six days later with a story call due.
	var original := [g.day_n,g.weekday,g.clock,g.time,P.on,g.dev_blind]
	var far := Vector2(7000,7000)
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = P.horarios
	g.menu.close()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	P.on = true
	g.player.hide()
	g.hud.play_ui.hide()
	g.set_rain(false,1e9)
	for id in ["dario","tinf_barberia","pelu"]:
		var shop = g.world.get(id)
		var room = shop.dentro
		var n = shops.clerks[id]
		t._check(g.comunidad.in_guide(n.id) and g.comunidad.neighbour_area(n.id,true,{})==Loc.t(n.id) and g.comunidad.female(n.id)==(id=="pelu"),"Agenda | "+id)
		t._check(Loc.t("amistad_voz_"+n.id).size()==4 and Loc.t(n.lines_key) is Array,"Confidences and street talk | "+id)
		for near in [true,false]:
			for day in 7:
				g.weekday = day
				g.day_n = day
				var visits: Array = shifts.WEEK[id].filter(func(r): return r[0]==day)
				t._check(visits.size()<=1,"One outing at most | %s %d"%[id,day])
				if visits.is_empty(): continue
				var row: Array = visits[0]
				g.set_time(row[1])
				shop.refresh()
				g.time += 4.0
				var elapsed := 0
				while g.clock < row[2]:
					g.player.p = (n.p if P.out(n) else room.out_spawn) + Vector2(3,0) if near else far
					shifts.tick(id,n,room)
					if elapsed==0 and near and P.out(n):
						var to: Vector2 = shifts._destination(id,row[3])
						print("Walk estimate ",id," ",row[3]," ",sim.h._duration(n.p,P.route(n.p,to),n.wspeed))
					if shifts.arrived.has(n.id): break
					sim._step(n)
					elapsed += 1
					g.time += 1.0
					g.clock += 24.0/g.day_seconds
				var spare := roundi((row[2]-g.clock)*g.day_seconds/24.0)
				var ok: bool = not room.open and P.out(n) and shifts.arrived.get(n.id)==row[3] and spare>=sim.h.VISIT
				if row[3]!="barberos":
					t._check(P.strolling(n),"Walk in the area | "+id)
				t._check(ok,"%s %d %s near=%s in %ds, %ds left"%[id,day,row[3],near,elapsed,spare])
				g.player.p = far
				g.set_time(row[2]+0.01)
				shop.refresh()
				shifts.tick(id,n,room)
				t._check(P.out(n) and not n.away and P.strolling(n) and shifts.arrived.get(n.id)=="barrio","Local walk after outing | "+id)
		g.chavisca = true
		g.set_time(11.5)
		shop.refresh()
		shifts.tick(id,n,room)
		t._check(room.open and not n.away and not P.out(n),"Golismeo | "+id)
		g.chavisca = false
	g.weekday = 6
	g.set_time(12.0)
	g.player.p = far
	P.horarios.reset()
	for id in ["dario","tinf_barberia","pelu"]:
		var shop = g.world.get(id)
		shop.refresh()
		shifts.tick(id,shops.clerks[id],shop.dentro)
	var a = shops.clerks.dario
	var b = shops.clerks.tinf_barberia
	var gap: float = a.p.distance_to(b.p)
	t._check(P.out(a) and P.out(b) and gap>1.0 and gap<2.0,"Two places at Sunday coffee")
	if t.shots and gap<2.0:
		a.sync()
		b.sync()
		var centre: Vector2 = a.p.lerp(b.p,0.5)
		var axis: Vector2 = a.p.direction_to(b.p)
		var side := Vector2(-axis.y,axis.x)
		g.player.p = centre + side*8.0
		g.player.sync()
		g.phase = "selfshot"
		await t._frames(32)
		var focus: Vector3 = a.global_position.lerp(b.global_position,0.5)+Vector3.UP*0.85
		for i in [-1,1]:
			var offset: Vector2 = -side*4.6+axis*(i*2.35)
			await t._view_at(focus+Vector3(offset.x,1.35,offset.y),focus,"peluqueros_cafe"+str(i),42)
		g.phase = "free"
	g.weekday = 0
	g.set_time(11.5)
	for id in ["dario","tinf_barberia","pelu"]:
		var shop = g.world.get(id)
		var n = shops.clerks[id]
		shop.refresh()
		P.entering(shop.dentro)
		t._check(not P.out(n) and not n.away and n.p.distance_to(shop.dentro.clerk_spot)<0.2 and not shifts.activity.has(n.id),"Return under door fade | "+id)
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	P.on = original[4]
	g.dev_blind = original[5]
