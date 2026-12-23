extends RefCounted

func run(t) -> void:
	var g = t.g
	var P = g.paseos
	var rides = g.recadera
	var bike = rides.ana
	var shop = g.world.amv
	var room = shop.dentro
	var shifts = g.tiendas_ropa.shifts
	var n = g.tiendas_ropa.clerks.amv
	var market = g.eventos.get_event("mercao")
	g.eventos.set_paused(false)
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	P.on = true
	g.player.hide()
	g.hud.play_ui.hide()
	g.set_rain(false,1e9)
	g.weekday = 0
	g.set_time(11.0)
	shop.refresh()
	t._check(rides.owners.has(bike) and bike.transform == bike.bay and not bike.taken,"Ana's private bike parked")
	if t.shots:
		g.phase = "selfshot"
		var pos: Vector2 = shop.door
		var front := Vector2(sin(room.out_h),cos(room.out_h))
		var axis := Vector2(front.y,-front.x)
		g.player.p = pos+front*6
		g.player.sync()
		await t._frames(30)
		await t._view_at(MapData.at(pos+front*7-axis*1.6,2.25),MapData.at(pos-axis*0.55,1.48),"ana_anb",34)
		await t._view_at(bike.position-bike.basis.x*2.7-bike.basis.z*1.6+Vector3.UP*1.56,bike.position+Vector3.UP*0.62,"ana_retales",32)
		g.phase = "free"
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = P.horarios
	for row in shifts.WEEK.amv:
		var kind: String = row[3]
		g.day_n = row[0]
		g.weekday = row[0]
		g.set_time(row[1])
		shop.refresh()
		g.player.p = room.out_spawn
		if kind == "mercao":
			market.sync(true)
			g.stats.recao_elegido = g.day_n
			g.stats.recao_quien = n.id
			shifts.tick("amv",n,room)
			t._check(not P.out(n) and not bike.on_trip,"stay back on the day of Ana's recao")
			g.stats.erase("recao_elegido")
			g.stats.erase("recao_quien")
		var elapsed := 0
		var saw_bike := false
		while g.clock < row[2]:
			g.player.p = n.p + Vector2(3.0,0.0) if P.out(n) else room.out_spawn
			shifts.tick("amv",n,room)
			if bike.rider == n:
				saw_bike = true
			if shifts.arrived.has(n.id):
				break
			sim._step(n)
			elapsed += 1
			g.clock += 24.0/g.day_seconds
			g.time += 1.0
		var ok: bool = shifts.arrived.get(n.id) == kind
		t._check(ok and P.out(n) and bike.rider == null and saw_bike == (kind in shifts.CYCLING), "Ana %s after %d s, %d s left, got %s" % [kind,elapsed,roundi(sim.h.left(row[2])),shifts.arrived.get(n.id,"none")])
		if kind == "mercao":
			t._check(market._in_aisle(n.p) and n.p.distance_to(market.stall("merceria").p)<8.0 and market.calls(n.id), "merceria after rotation")
		g.set_time(row[2]+0.01)
		shop.refresh()
		g.player.p = Vector2(7000,7000)
		shifts.tick("amv",n,room)
		t._check(not P.out(n) and not bike.on_trip and bike.transform==bike.bay and room.open != n.away, "back after " + kind)
	g.weekday = 2
	g.set_time(15.0)
	shop.refresh()
	shifts.tick("amv",n,room)
	t._check(not P.out(n) and n.away, "Wednesday off")
	g.weekday = 3
	g.set_time(8.0)
	shop.refresh()
	g.player.p = room.out_spawn
	shifts.tick("amv",n,room)
	t._check(bike.rider == n and n.wspeed == bike.SPEED, "take bike for the bridge")
	g.player.sync()
	g.player.hide()
	var start: Vector2 = n.p
	var roll: float = bike.roll
	await t._frames(90)
	t._check(bike.rider == n and n.p.distance_to(start)>1.0 and bike.roll!=roll and bike.global_position.distance_to(n.global_position)<0.4,"live pedalling through town")
	if t.shots and bike.rider == n:
		g.phase = "selfshot"
		var here: Vector3 = bike.position
		var forward: Vector3 = bike.basis.z
		var side: Vector3 = bike.basis.x
		n.tick_bark(30.0)
		await t._view_at(here+side*3.1+forward*2.9+Vector3.UP*1.86,here+Vector3.UP*1.26,"ana_bici",43)
		await t._view_at(here+forward*4.5+side*1.5+Vector3.UP*1.85,here+Vector3.UP*1.24,"ana_frente",39)
		g.phase = "free"
	g.set_time(10.0)
	shop.refresh()
	g._use_door(true,room)
	t._check(bike.rider == null and bike.transform == bike.bay and not P.out(n) and not n.away, "entry returns both Ana and the bike")
	g._use_door(false,room)
	rides._take_private(bike)
	rides.mount(bike)
	t._check(rides.riding == bike and not rides.owners.has(bike) and bike.taken, "ride away on Ana's actual bike")
	rides.dismount(false)
	bike.position.x += 8.0
	var left: Transform3D = bike.transform
	g.weekday = 6
	g.set_time(16.0)
	shop.refresh()
	g.player.p = room.out_spawn
	shifts.tick("amv",n,room)
	t._check(P.out(n) and shifts.arrived.get(n.id) == "barrio" and n.walker and bike.transform == left, "short local walk after theft")
	rides.reset()
	t._check(not bike.taken and rides.owners.has(bike) and rides.mounts.count(bike)==1 and bike.transform==bike.bay, "one parked bike after reset")
