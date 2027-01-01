extends RefCounted
## Seven days with the real town clock, route builders, schedules and waypoints.
## Motion is integrated in one-second steps, without rendering/traffic collisions.
## Each street walker can have a virtual follower. Interiors change off camera.
var g
var r
var h
var ids: Array
var visits := {}
var totals := {}
var missed := {}
var faults := 0
var jumps := 0
var gates := 0
var moving := 0
var follow := false

func run(t, game) -> bool:
	g = game
	r = g.rondas
	h = g.paseos.horarios
	ids = r.ROUNDS.keys() + ["marciano", "koke", "xandro", "ecoletas"]
	g.chavisca = false
	g.phase = "free"
	await _street(t)
	# The street exercise runs live. Finish conversations already in progress
	# before the schedule-only simulation stops advancing the street clock.
	for second in range(ceili(g.paseos.CORRO_GAP * 4.0 + 1.0)):
		if g.paseos._talks.is_empty():
			break
		g.paseos._corro_tick(1.0)
	t._check(g.paseos._talks.is_empty(), "Street conversations end before the weekly simulation")
	g._protest_over = true
	g.marcas._list.clear()
	g.side = null
	g.stats.merge({"koke":0, "koke_ok":true, "xandro_intro":true, "xandro_won":true,
		"eco_called":true, "eco_done":true, "chiki_tags":true}, true)
	g.unlocked.kokas = 1
	g.paseos.on = true
	g.dev_blind = true
	g.fiesta.restore(true)
	g.eventos.set_paused(false)
	g.eventos.get_event("mercao").recao.quiet = true
	t._check(ids.size() == 17 and ids.all(func(id): return is_instance_valid(g.named.get(id))), "17 neighbours on the town map")
	if OS.get_cmdline_user_args().has("--mediodia"):
		await t._hush_phone("mediodia")
		await preload("res://scripts/prueba_tiburcia.gd").new().run(t)
		g.traffic.clear()
		g.traffic._spawn_t = 9999
		var rounds = preload("res://scripts/prueba_brofost.gd").new()
		for b in [g.traffic.brofost,g.traffic.primo,g.traffic.gaseosas]:
			g.set_time(6.5)
			b.addresses()
			b.reset()
			await rounds._after_work(t,b)
		g.archivo.post.reset()
		g.recadera.chechu.reset()
		preload("res://scripts/prueba_archivo.gd").new().after_hours(t,g)
		_cuartos(t)
		_juani(t)
		await _arturito(t)
		return true
	if OS.get_cmdline_user_args().has("--loli-vida"):
		_loli(t)
		return true
	if OS.get_cmdline_user_args().has("--cuartos-fotos"):
		await _cuartos_photos(t)
		return true
	if OS.get_cmdline_user_args().has("--petanca-vida"):
		await _arturito(t)
		return true
	if OS.get_cmdline_user_args().has("--juani-gestos"):
		return await preload("res://scripts/prueba_presagios.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--juani-vida"):
		_juani(t)
		if OS.get_cmdline_user_args().has("--juani-arco"):
			await _juani_gate(t)
		return true
	_cuartos(t)
	if OS.get_cmdline_user_args().has("--cuartos-vida"):
		return true
	_edges(t)
	if OS.get_cmdline_user_args().has("--regresos"):
		ids = ["alcalde","ecoletas"]
		follow = true
		for scale in [30, 10, 6, 3, 1]:
			g.day_seconds = 86400.0 / scale
			print("REGRESO escala=", scale)
			h.reset()
			_week(t)
		return true
	for mode in [false, true]:
		follow = mode
		_week(t)
	_priority(t)
	return true

# A short walk at normal speed, including physics and arrival in game.gd.
func _loli(t) -> void:
	var p = g.paseos
	var n = g.named.loli
	var plan = p.loli
	var market = g.eventos.get_event("mercao")
	g.chavisca = false
	g.coop = false
	g.player.p = Vector2(7000,7000)
	p.recall(n)
	p.untether(n)
	var post: Vector2 = n.p
	var bike = g.recadera.loli
	t._check(bike!=null and not bike.taken and g.recadera.owners.has(bike) and bike.spot().distance_to(post)<4,"Loli | Mobileta propia en la cooperativa")
	for key in ["patos","cafe","mercao"]:
		var bay: Vector2 = bike.bay(key,g)
		var outbound: Array = bike.road_path(g,bike.depot,bay)
		var back: Array = bike.road_path(g,bay,bike.depot)
		print("LOLI ",key," ",bay," desde ",bike.depot," ida ",h._duration(bike.depot,outbound,1.0)," vuelta ",h._duration(bay,back,1.0))
		t._check(not outbound.is_empty() and not back.is_empty(),"Loli | calles abiertas de ida y vuelta "+key)
	g.weekday = 1
	g.set_time(10.0)
	g.eventos.sync_hours()
	p._shops()
	t._check(market.calls("loli") and not p.out(n),"Loli | el trabajo tiene prioridad sobre el mercado")
	g.set_time(14.5)
	t._check(not market.calls("loli"),"Loli | no cruza el pueblo entre turnos")
	g.set_time(20.0)
	g.eventos.sync_hours()
	g.phase = "play"
	for step in ["paca","loli","load","deliver"]:
		g.si = g._idx(step)
		p._shops()
		t._check(not p.out(n) and p._wanted(n) and plan.chat_key(g,n)=="loli_turno","Loli | disponible en "+step)
	g.si = g._idx("maruja")
	g.stats.erase("loli_albaran")
	g.stats.erase("olivas")
	g.stats.erase("ol_turno")
	g._chat(n,{})
	t._check(g.dlg!=null and g.dlg.lines==[Loc.t("loli_indicio")] and plan.chat_key(g,n)=="loli_turno","Loli | indicio de una frase y una vez")
	g.dlg = null
	g.talk_npc = null
	g.phase = "free"
	g.stats.erase("loli_albaran")
	g.stats.olivas = "done"
	t._check(plan.chat_key(g,n)=="loli_turno","Loli | no adelantar una trama ya resuelta")
	market.recao.quiet = false
	g.stats.recao_elegido = g.day_n
	g.stats.recao_quien = "loli"
	g.stats.erase("recao_hecho")
	p._shops()
	t._check(not market.calls("loli") and not p.out(n),"Loli | se queda si te manda al mercao")
	market.recao.quiet = true
	p._shops()
	g.eventos.keepers_sync(true)
	t._check(market.calls("loli") and plan.arrived and bike.spot().distance_to(bike.bay("mercao",g))<1 and n.p.distance_to(market.stall("aceitunas").p)<10.0,"Loli | puesto de aceitunas después de trabajar")
	g.weekday = 4
	g.set_time(21.3)
	g.eventos.sync_hours()
	g.eventos.keepers_sync(true)
	p._shops()
	var table: Vector2 = g.tiendas_ropa.shifts._table("aldonza","terraza")
	t._check(p.out(n) and n.p.distance_to(table)<2 and plan.chat_key(g,n)=="loli_cafe","Loli | café del viernes en la mesa de Aldonza")
	g.marcas._list = [n]
	p._shops()
	t._check(not p.out(n) and n.p.distance_to(post)<0.1 and n.still,"Loli | vuelve a la cooperativa por una misión")
	g.marcas._list.clear()
	g.weekday = 4
	g.set_time(22.4)
	g.player.p = post
	p._shops()
	t._check(not plan.arrived and bike.rider==null and bike.spot().distance_to(bike.depot)<1 and not h.walking(n),"Loli | no arranca si ya no llega al café")
	for target in ["mercao","cafe"]:
		p.recall(n)
		g.weekday = 1 if target == "mercao" else 4
		g.set_time(19.5)
		g.eventos.sync_hours()
		g.player.p = post
		p._shops()
		var drove := false
		var stopped := false
		var until := 23.0 if target=="mercao" else 22.5
		while g.clock<until and not plan.arrived:
			g.player.p = n.p+Vector2(3,0)
			plan.tick(p,n,post,false)
			if bike.rider==n:
				drove = true
				bike.follow(1.0,true)
			elif drove:
				stopped = true
			_step(n)
			g.clock += 24.0/g.day_seconds
			g.time += 1
		print("LOLI ",target," hora ",g.clock," llega ",plan.arrived," pos ",n.p," moto ",bike.spot()," pendiente ",h.trips.get(n.id,{}))
		t._check(drove and stopped and plan.arrived and plan.activity==target and n.wspeed<2.0 and g.clock<until,"Loli | moto y acceso a pie "+target)
		g.set_time(until)
		p._shops()
		var rode_back := false
		for sec in 600:
			g.player.p = n.p+Vector2(3,0)
			plan.tick(p,n,post,false)
			if bike.rider == n:
				rode_back = true
			_step(n)
			g.clock = fposmod(g.clock+24.0/g.day_seconds,24.0)
			g.time += 1
			if plan.arrived: break
		t._check(rode_back and bike.rider==null and bike.spot().distance_to(bike.depot)<1 and plan.arrived,"Loli | recoge la moto y vuelve "+target)
		p.recall(n)
	g.weekday = 6
	g.set_time(9.0)
	g.eventos.sync_hours()
	g.player.p = post
	p._shops()
	var walked := 0.0
	var ridden := 0.0
	while g.clock<19 and not plan.arrived:
		g.player.p = n.p+Vector2(3,0)
		plan.tick(p,n,post,false)
		var prev: Vector2 = n.p
		_step(n)
		if bike.rider==n:
			ridden += prev.distance_to(n.p)
			bike.follow(1.0,false)
		else:
			walked += prev.distance_to(n.p)
		g.clock += 24.0/g.day_seconds
		g.time += 1
	print("LOLI parque ",ridden,"m en moto ",walked,"m a pie hora ",g.clock," a ",n.p.distance_to(g.world.parque_patos.LAKE),"m del centro del estanque")
	t._check(plan.arrived and plan.chat_key(g,n)=="loli_patos" and ridden>500 and walked>120 and g.clock<13 and bike.rider==null and n.p.distance_to(g.world.parque_patos.LAKE)<16,"Loli | andando por la entrada del parque hasta el estanque")
	var bank: Vector2 = n.p
	for second in 70:
		plan.tick(p,n,post,false)
		_step(n)
		g.clock += 24.0/g.day_seconds
		g.time += 1
	t._check(n.p.distance_to(bank)>15 and n.p.distance_to(g.vecinos_patos.CIRCUIT[8])<1.0,"Loli | paseo por la orilla")
	var stolen: Vector2 = bike.spot()
	g.recadera._take_private(bike)
	t._check(bike.taken and not g.recadera.owners.has(bike),"Loli | puede perder la moto aparcada")
	g.set_time(19.0)
	p._shops()
	t._check(n.walker and g.world.parque_patos.GATE in n.wpts,"Loli | vuelve por la puerta del parque")
	g.player.p = Vector2(7000,7000)
	g.weekday = 0
	g.set_time(8.0)
	p._shops()
	t._check(not p.out(n) and n.p.distance_to(post)<0.1,"Loli | lunes de vuelta en la báscula")
	t._check(bike.spot()==stolen and bike.rider==null and bike.taken,"Loli | sin duplicar la Mobileta robada")
	g.set_time(14.5)
	p._shops()
	t._check(p.out(n) and plan.chat_key(g,n)=="loli_calle","Loli | paseo de barrio entre turnos")
	g.chavisca = true
	p._shops()
	t._check(not p.out(n) and plan.chat_key(g,n)=="loli_turno","Loli | respeta el modo Golismeo")
	g.chavisca = false
	g.weekday = 6
	g.set_time(9.0)
	g.player.p = post
	p._shops()
	while g.clock<19 and not plan.arrived:
		g.player.p = n.p+Vector2(3,0)
		plan.tick(p,n,post,false)
		_step(n)
		g.clock += 24.0/g.day_seconds
		g.time += 1
	print("LOLI sin moto hora ",g.clock," a ",n.p)
	t._check(plan.arrived and plan.activity=="patos" and g.clock>15 and n.wspeed<2.0 and bike.taken and bike.rider==null and bike.spot()==stolen,"Loli | sin moto va andando al estanque")

func _street(t) -> void:
	var n = g.named.maruja
	var plaza = g.world.plaza
	var start: Vector2 = plaza.spot(plaza._edge_u(23.0) - 5.7, 23.0)
	var goal: Vector2 = plaza.spot(plaza._edge_u(27.0) - 5.7, 27.0)
	r._t = 30.0
	g.player.p = start + Vector2(6.0, 0)
	g.player.sync()
	g.paseos._put(n, start)
	n.still = false
	h.trips[n.id] = {"key":"street", "mode":"walk", "to":goal, "start":h.seconds(), "priority":true}
	g.paseos.follow_route(n, goal, [goal])
	await t._frames(180)
	t._check(not n.walker and n.still and n.p.distance_to(goal) < 0.8, "Street arrival in real physics, no unplanned wandering (remaining %.2f m)" % n.p.distance_to(goal))
	h.clear(n.id)

func _edges(t) -> void:
	var n = g.named.maruja
	var origin: Vector2 = r.base.maruja[0]
	var to: Vector2 = g.world.camponuevo.door
	g.clock = 10
	g.time += 10.0
	g.player.p = origin
	g.paseos._put(n, origin)
	var before: Vector2 = n.p
	var result: int = h.trip(n, "test", to, 10.0 + 60.0 * 24.0 / g.day_seconds)
	t._check(result == h.WAIT and h.trips.get(n.id,{}).get("mode") == "skip" and n.p == before, "Too far for a 60-second stop while watched")
	h.clear(n.id)
	g.player.p = Vector2(7000, 7000)
	var wait: int = h.trip(n, "test", to, 12.0)
	g.clock += 0.4
	var arrived: int = h.trip(n, "test", to, 12.0)
	var stays: int = h.trip(n, "another", origin, 12.0)
	t._check(wait == h.WAIT and arrived == h.PLACE and stays == h.WAIT, "Unseen trip takes time and minimum stay begins on arrival")
	t._check(h.trip(n, "mission", origin, 11.0, true) != h.WAIT, "Mission cancels the minimum stay")
	h.clear(n.id)
	g.clock = 23.75
	var across: float = 1.25 * g.day_seconds / 24.0
	t._check(is_equal_approx(h.left(1.0), across) and is_equal_approx(h.left(25.0), across), "Midnight does not reset a late outing")

func _week(t) -> void:
	seed(29318)
	totals.clear()
	visits.clear()
	missed.clear()
	faults = 0
	jumps = 0
	gates = 0
	moving = 0
	r.home_all()
	g.clock = 0.0
	g.day_n = 0
	g.weekday = 0
	g.fiesta.on = g.fiesta.open()
	g.marciano.sync_venue(g.fiesta, true)
	g.koke.sync_routine(true)
	g.xandro.sync_routine(true)
	g.eco.sync_routine(true)
	g.time += 10.0
	for id in ids:
		totals[id] = {"ok":0, "lost":0, "walk":0, "work":0, "absent":0, "late":0, "delay":0}
	var per_day := int(g.day_seconds)
	for second in range(7 * per_day):
		g.time += 1.0
		g.day_n = second / per_day
		g.weekday = g.day_n % 7
		g.clock = (second % per_day) * 24.0 / per_day
		g.fiesta.on = g.fiesta.open()
		if second % per_day == 0:
			print("DIA ", g.day_n, " cerca=",follow, " ms=",Time.get_ticks_msec())
		if second % (per_day / 48) == 0:
			if not g.koke.stop_open() or not g.koke.available() or not g.xandro.available():
				gates += 1
		for id in ids:
			var n = g.named[id]
			if not n.away and _step(n):
				totals[id].walk += 1
			if second % 3 != 0 and r.ROUNDS.has(id):
				continue
			var before: Vector2 = n.p
			var outdoor: bool = not n.away and not _inside(n)
			g.player.p = before + Vector2(4, 1) if follow and outdoor else Vector2(7000, 7000)
			var want: String
			var at: String
			match id:
				"koke":
					want = g.koke._destination()
					g.koke.sync_routine()
					at = g.koke.venue
				"xandro":
					want = g.xandro._plan()
					g.xandro.sync_routine()
					at = g.xandro.venue
				"ecoletas":
					want = g.eco._plan()
					g.eco.sync_routine()
					at = g.eco.venue
				"marciano":
					want = "cuevas" if g.fiesta.open(true) else "rize"
					g.marciano.sync_venue(g.fiesta, false)
					at = "rize" if g.marciano.dance.is_empty() else "cuevas"
				_:
					var kind: String = r.ROUNDS[id]
					want = r.intent(id, kind, "")[0]
					r._visit(n, id, kind, "")
					at = r._at.get(id, {}).get("kind", "home")
			if follow and outdoor and not n.away and not _inside(n) and before.distance_to(n.p) > 2.6:
				jumps += 1
			if OS.is_debug_build() and follow and id in ["alcalde","ecoletas"] and h.walking(n) and not visits.get(id,{}).get("returning", false) and h.trips[id].key in ["home","plaza"]:
				if visits.has(id):
					visits[id].returning = true
				var path_s: float = h._duration(n.p, n.wpts.slice(n.wi), n.wspeed)
				print("VUELTA ",id," dia=",g.day_n," h=",g.clock," trayecto=",path_s," reserva=",h._returns.get(id,{}).get("duration",-1))
			if h.walking(n):
				at = "walking"
				moving += 1
			if at == "home" and n.p.distance_to(r.base[id][0]) > 5.0:
				at = "return"
			if at == "ferial" and id == "koke" and n.p.distance_to(g.koke.post) > 5.0:
				at = "return"
			if at == "taller" and n.p.distance_to(g.xandro.post) > 5.0:
				at = "return"
			if at == "plaza" and id == "ecoletas" and n.p.distance_to(g.eco.home()[0]) > 5.0:
				at = "return"
			_record(id, want, at, second)
	for id in ids:
		_end(id)
		var d: Dictionary = totals[id]
		if d.work:
			print("PUESTO ", "cerca " if follow else "lejos ", id, " tarde=", d.late, " demora_s=", d.delay)
		print("SEMANA ", "cerca " if follow else "lejos ", id, " visitas=", d.ok, " omitidas=", d.lost,
			" andando_s=", d.walk, " turnos=", d.work, " sin_llegar=", d.absent, " omisiones=", missed.get(id, {}))
	var label := "followed" if follow else "unseen"
	t._check(totals.values().all(func(d): return d.ok > 0) and (not follow or moving > 0), label + ": every neighbour finishes visits")
	t._check(gates == 0, label + ": taxi and races available at all 336 half-hour checks")
	t._check(jumps == 0, label + ": no street jumps (" + str(jumps) + ")")
	t._check(faults == 0, label + ": every work shift attended (" + str(faults) + " missed)")
	t._check(totals.values().all(func(d): return d.late == 0), label + ": at the post by the first schedule check")

func _inside(n) -> bool:
	return not g.koke.dance.is_empty() if n.id == "koke" else g.fiesta.is_mine(n.p)

func _record(id: String, want: String, at: String, second: int) -> void:
	if visits.get(id, {}).get("target") != want:
		_end(id)
		visits[id] = {"target":want, "since":second, "best":0, "stay":0, "first":-1}
	var v: Dictionary = visits[id]
	v.stay = v.stay + (3 if r.ROUNDS.has(id) else 1) if want == at else 0
	v.best = maxi(v.best, v.stay)
	if v.first == -1 and v.stay >= h.VISIT:
		v.first = second - v.since + (3 if r.ROUNDS.has(id) else 1) - v.stay

func _end(id: String) -> void:
	if not visits.has(id):
		return
	var v: Dictionary = visits[id]
	var work: bool = (v.target == "home" and not id in r.BARRIO and id != "kevin") or [id,v.target] in [
		["koke","ferial"],["xandro","taller"],["ecoletas","plaza"]]
	var d: Dictionary = totals[id]
	if work:
		d.work += 1
		d.delay = maxi(d.delay, v.first)
		if v.first > r.EVERY:
			d.late += 1
			print("RETRASO ", id, " day ", int(v.since/g.day_seconds), " h ", fposmod(v.since,g.day_seconds)*24.0/g.day_seconds, " demora ",v.first)
	if v.best >= h.VISIT:
		d.ok += 1
		return
	d.lost += 1
	if id == "alcaldesa":
		print("VICKY ", v.target, " day ", int(v.since/g.day_seconds), " h ", fposmod(v.since,g.day_seconds)*24.0/g.day_seconds, " best ",v.best, " at ",g.named[id].p)
	if work:
		d.absent += 1
		faults += 1
		print("TURNO ", id, " day ", int(v.since/g.day_seconds), " h ", fposmod(v.since,g.day_seconds)*24.0/g.day_seconds, " best ",v.best, " at ",g.named[id].p)
	if not missed.has(id):
		missed[id] = {}
	missed[id][v.target] = missed[id].get(v.target, 0) + 1

func _step(n) -> bool:
	var start: Vector2 = n.p
	if n.still:
		if n.p.distance_to(n.home) > 0.6:
			n.p = n.p.move_toward(n.home, 1.6)
	elif n.walker:
		var budget: float = n.wspeed
		while budget > 0.001:
			if n.wi >= n.wpts.size():
				if h.walking(n):
					n.home = n.p
					n.still = true
					g.paseos.settle(n)
				elif not n.beat.is_empty():
					g._walker_plan(n)
				break
			var point: Vector2 = n.wpts[n.wi]
			var length: float = n.p.distance_to(point)
			n.p = n.p.move_toward(point, budget)
			budget -= length
			if n.p.distance_to(point) < 0.7:
				n.wi += 1
	return n.p != start

func _priority(t) -> void:
	g.player.p = Vector2(7000,7000)
	g.clock = 18.5
	g.weekday = 3
	var missing: Array = []
	for id in r.ROUNDS:
		var n = g.named[id]
		g.paseos._put(n, g.world.camponuevo.door)
		r._at[id] = {"kind":"square", "p":n.p, "until":INF}
		g.marcas._list = [n]
		# An offer follows these neighbours. A step that names one of them
		# still has priority over the regular schedule.
		var mobile_offer: bool = id in ["alcaldesa","angelus","venancio"]
		if mobile_offer:
			t._check(not r.wanted(n), "%s stays mobile while offering a mission" % id)
			g.side = {"who":id}
		r._visit(n, id, r.ROUNDS[id], "")
		if mobile_offer:
			g.side = null
		if n.p.distance_to(r.base[id][0]) >= 2.5 or h.trips.has(id):
			missing.append(id)
	t._check(missing.is_empty(), "Mission call brings all neighbours back to their posts (missing %s)" % [missing])
	g.marcas._list.clear()
	g.clock = 2.0
	g.stats.est_seen = 1
	g.stats.est_on = true
	g.side = {"id":"estacion","stage":"tres","who":""}
	g.eco.sync_routine()
	t._check(g.eco.n in g.plataforma.givers(false), "Alberto gets El Ecoletas even overnight after a full week")

# Run separately from the other neighbours so the market and its stalls
# belong to this day. Leave no bets unlocked for the rest of the test.
func _cuartos(t) -> void:
	var a = g.apuestas
	var n = a.n
	var before := [g.day_n,g.weekday,g.clock,g.player.p,g.unlocked.get("apuestas"),g.chavisca,g.time]
	g.unlocked.apuestas = 1
	for near in [false,true]:
		g.chavisca = near
		g.clock = 0.0
		g.day_n = 0
		g.weekday = 0
		g.player.p = Vector2(7000,7000)
		a.sync_routine(true)
		var visited := {}
		var walking := 0
		var lunch_absent := 0
		var blocked := 0
		var jumps_seen := 0
		var per_day := int(g.day_seconds)
		for second in 7 * per_day:
			g.time += 1
			g.day_n = second / per_day
			g.weekday = g.day_n
			g.clock = (second % per_day) * 24.0 / per_day
			if not n.away and _step(n):
				walking += 1
			var outside: bool = a.venue not in a.ROOMS and not n.away
			g.player.p = n.p + Vector2(4,1) if near and outside else Vector2(7000,7000)
			var start: Vector2 = n.p
			a.sync_routine()
			if g.clock>=12.0 and g.clock<16.0 and n.away:
				lunch_absent += 1
			if near and outside and not n.away and a.venue not in a.ROOMS and start.distance_to(n.p)>2.6:
				jumps_seen += 1
			if second % 60 == 0 and not near and a.givers(true).has(n) != (g.clock>=10 and g.clock<23):
				blocked += 1
			if n.away or n.walker or a.venue=="casa" or a.venue!=a._plan() or n.p.distance_to(n.home)>1.0:
				continue
			if a.venue not in a.WEEK[g.weekday]:
				continue
			var slot := str(g.weekday)+"/"+str(a.venue)
			visited[slot] = visited.get(slot,0)+1
		var misses := []
		for day in 7:
			for task in a.WEEK[day]:
				var key := str(day)+"/"+str(task)
				if task!="casa" and visited.get(key,0)<h.VISIT:
					misses.append(key)
		t._check(lunch_absent==0,"Julianito | missed lunch seconds="+str(lunch_absent)+", near="+str(near))
		print("CUARTOS near=",near," walking_s=",walking," seconds=",visited," missing=",misses)
		t._check(misses.is_empty() and visited.size()==13, "Julianito completes all 13 weekly activities, near="+str(near))
		t._check(blocked==0 and jumps_seen==0, "Julianito has no street jumps or missed bets, near="+str(near))
	g.chavisca = false
	g.weekday = 1
	g.clock = 11.0
	var old_stats: Dictionary = g.stats.duplicate(true)
	g.stats.recao_quien = n.id
	g.stats.recao = "give"
	a.sync_routine(true)
	t._check(not n.away and a.venue=="barrio" and g.marcas.source(n)==n.p and a.zone.p!=n.p, "An errand points to the recipient, not the betting zone")
	g.stats = old_stats
	g.weekday = 0
	g.clock = 11.0
	g.player.p = Vector2(7000,7000)
	a._arrive("campo",a.spot(),true)
	a._called = true
	a.sync_routine()
	g.clock += 0.3
	a.sync_routine()
	t._check(not a._called and a.venue=="loteria" and a.n==n and g.marcas.source(n)==a.zone.p, "Leaving the ground sends the same neighbour back to today's activity")
	g.day_n = before[0]
	g.weekday = before[1]
	g.clock = before[2]
	g.player.p = before[3]
	g.chavisca = before[5]
	g.time = before[6]
	if before[4]==null:
		g.unlocked.erase("apuestas")
	else:
		g.unlocked.apuestas = before[4]
	h.clear(n.id)
	a.place_npc()

func _cuartos_photos(t) -> void:
	t.shots = true
	g.unlocked.apuestas = 1
	var a = g.apuestas
	var centre = g.world.centro_dia.dentro
	var bar = g.world.reencuentro.dentro
	var kiosk = g.rufiano.kiosk()
	a._quiet_until = g.time + 60.0
	var normal: Vector2 = kiosk.seller_spot.direction_to(kiosk.buyer_spot)
	var lateral := Vector2(-normal.y,normal.x)
	for entry in [[0,11.0,null,"loteria"],[4,11.0,bar,"reencuentro"],[4,18.0,centre,"cartas"]]:
		g.weekday = entry[0]
		g.set_time(entry[1])
		g.rufiano._sync(true)
		var room = entry[2]
		if room != null:
			g._use_door(true,room)
		else:
			g.player.p = kiosk.buyer_spot+normal*3.0
			g.player.sync()
		a.sync_routine(true)
		await t._frames(42)
		t._check(absf(angle_difference(a.n.h,a.idle_heading)) < 0.2, "Facing the activity at "+entry[3])
		t._check(a.venue==entry[3] and a.n.visible and a._cards.visible==(room==centre), "Julianito at "+entry[3])
		var eye: Vector2 = kiosk.buyer_spot+normal*2.25+lateral*4.3
		var point: Vector2 = a.n.p-normal*0.6
		if room==centre:
			eye = centre.ORIGIN+Vector2(1.02,2.38)
			point = centre.ORIGIN+Vector2(3.13,5.10)
		elif room==bar:
			eye = bar.origin+Vector2(-4.4,1.14)
			point = bar.origin+Vector2(-6.37,5.02)
		await preload("res://scripts/prueba_centro_dia.gd").new()._photo(t,g,"cuartos_"+entry[3],eye,point,2.43,1.08,54.0)
		if room!=null:
			g._use_door(false,room)

func _juani(t) -> void:
	var j = g.juani
	var n = j.n
	var mass = g.eventos.get_event("misa")
	mass.gente.on = true
	mass.off = false
	var previous_time: float = g.time
	g.stats.est_done = true
	g.stats.erase("ju_done")
	g.stats.ju_on = true
	g.weekday = 4
	g.clock = 21.0
	j.restore()
	j.sync_routine()
	t._check(j.givers(true).has(n) and not j._rushing and not mass.gente.attendees().has(n), "Friday at night the pending hunt keeps Juani at the cemetery")
	g.stats.erase("ju_on")
	for near in [false,true]:
		g.chavisca = near
		g.stats.ju_done = not near
		g.day_n = 0
		g.weekday = 0
		g.clock = 0.0
		g.player.p = Vector2(7000,7000)
		j.restore()
		var visits := {}
		var lunch_absent := 0
		var rush := 0
		var sprint_outside := 0
		var pop := 0
		var per_day := int(g.day_seconds)
		var prev := ""
		for second in 7 * per_day:
			g.time += 1
			g.day_n = second / per_day
			g.weekday = g.day_n
			g.clock = (second % per_day) * 24.0 / per_day
			if not n.away:
				_step(n)
			var watching: bool = near and not n.away and j.venue not in j.ROOMS
			g.player.p = n.p + Vector2(4,1) if watching else Vector2(7000,7000)
			var start: Vector2 = n.p
			j.sync_routine()
			if g.clock>=12.0 and g.clock<16.0 and n.away:
				lunch_absent += 1
			if watching and not n.away and j.venue not in j.ROOMS and start.distance_to(n.p)>2.6:
				pop += 1
			if n.wspeed > 2.6:
				if g.weekday == 4 and g.clock >= 21.0 and j.cm.to_frame(n.p).x >= -1.0 and n.walker:
					rush += 1
				else:
					sprint_outside += 1
			if j.venue == "cementerio" and n.still:
				j._rounds(1.0)
			if prev != j.venue:
				print("JUANI day=",g.weekday," hour=",snappedf(g.clock,0.01)," at=",j.venue, " p=",n.p)
				prev = j.venue
			if n.away or n.walker or j.venue=="casa" or j.venue!=j._plan():
				continue
			if j.venue not in j.WEEK[g.weekday]:
				continue
			var key := str(g.weekday)+"/"+str(j.venue)
			visits[key] = visits.get(key,0)+1
		var missing := []
		for day in 7:
			for place in j.WEEK[day]:
				if place != "casa" and visits.get(str(day)+"/"+place,0) < h.VISIT:
					missing.append(str(day)+"/"+place)
		t._check(lunch_absent==0,"Juani | missed lunch seconds="+str(lunch_absent)+", near="+str(near))
		print("JUANI near=",near," visits=",visits," missing=",missing," running_s=",rush," pop=",pop)
		t._check(missing.is_empty() and visits.size()==12, "Juani completes her weekly visits, near="+str(near))
		t._check(pop==0 and sprint_outside==0 and (not near or rush>0) and n.wspeed==j._pace, "Friday rush only inside the cemetery and no jumps, near="+str(near))
		t._check(mass.gente.attendees().has(n.id), "Mass has the same Juani, near="+str(near))
		g.weekday = 2
		g.clock = 18.0
		t._check(r.intent("paca","old","")[0]=="square" and j._plan()=="paca","Wednesday meeting in the square")
	g.weekday = 6
	g.clock = 11.0
	g.day_n = 6
	j.sync_routine(true)
	g.clock = 12.0
	mass.gente._named_sync(g.clock,true)
	var entered: bool = mass.gente.held.get(n.id,{}).get("stage")=="inside"
	var seat: Vector2 = n.p
	j.sync_routine()
	t._check(entered and n.p == seat, "Sunday mass seats Juani and keeps control")
	g.clock = 13.3
	mass.gente._named_sync(g.clock,true)
	mass.gente._named_sync(g.clock,true)
	t._check(not mass.gente.held.has(n.id) and n.p.distance_to(seat)>1.0,"Juani leaves mass with the congregation")
	g.chavisca = false
	g.stats.erase("ju_done")
	g.time = previous_time
	j.restore()
	t._check(not n.away and j.venue=="cementerio" and j.givers(true).has(n) and n.p.distance_to(g.luto._node(3,4))<2.0, "Loading an earlier story restores her by the graves")

func _juani_gate(t) -> void:
	var j = g.juani
	var n = j.n
	var cm = j.cm
	g.stats.ju_done = true
	g.weekday = 4
	g.day_n = 4
	g.set_time(20.6)
	var from: Vector2 = g.luto._node(0,4)
	var outward: Vector2 = cm.gate_out.direction_to(cm.gate_in)
	var side := Vector2(-outward.y,outward.x)
	g.player.p = from+side*2.7
	g.player.sync()
	j.restore()
	j._arrive("cementerio",from,true)
	j._wait = 99
	j._bark_t = 99
	g.hud.play_ui.visible = false
	g.player.visible = false
	t.shots = OS.get_cmdline_user_args().has("--window")
	var eye: Vector2 = from+outward*4.5+side*3.1
	await t._view_at(MapData.at(eye,1.8), MapData.at(from,1.2),"juani_antes",49.0)
	g.set_time(21.0)
	j.sync_routine()
	t._check(j._rushing and n.wspeed==j.HURRY and n.wpts.has(cm.gate_out) and n.wpts.has(cm.gate_in),"Friday route goes through the arch")
	await t._frames(61)
	var target: Vector2 = cm.gate_out + outward*4.4
	eye = cm.gate_in+outward*0.9+side*0.65
	await t._view_at(MapData.at(eye,1.55),MapData.at(target,1.20),"juani_prisa",57.0)
	var running: bool = n.run_k>0.1
	var crossed := false
	for i in 330:
		await t._frames(5)
		if i % 30 == 0:
			print("JUANI gate ",cm.to_frame(n.p)," speed=",n.wspeed," leg=",n.wi," of ",n.wpts.size()," venue=",j.venue)
		running = running or n.run_k>0.1
		if n.p.distance_to(cm.gate_in)<1.9:
			crossed = true
		if not j._rushing and j.venue == "parada":
			break
	t._check(crossed and running and not j._rushing and n.wspeed==j._pace, "Real physics through arch, then walking again (position %s, gate %s)" % [n.p,cm.gate_in])
	t._check(j.venue == "parada" and n.p.distance_to(cm.bus_stop) < 2.6, "Juani reaches the shelter on foot (remaining %.2f m)" % n.p.distance_to(cm.bus_stop))

func _arturito(t) -> void:
	var q = g.petanca
	var n = q.n
	var per_day := int(g.day_seconds)
	for near in [false,true]:
		g.chavisca = near
		g.day_n = 0
		g.weekday = 0
		g.clock = 0
		g.player.p = Vector2(7000,7000)
		q.restore()
		var stops := {}
		var lunch_absent := 0
		var absent := 0
		var pops := 0
		for second in 7 * per_day:
			g.time += 1
			g.day_n = second / per_day
			g.weekday = g.day_n
			g.clock = (second % per_day) * 24.0 / per_day
			if not n.away:
				_step(n)
			var watching: bool = near and not n.away
			g.player.p = n.p + Vector2(4,1) if watching else Vector2(7000,7000)
			var start: Vector2 = n.p
			var prev: String = q.venue
			q.sync_hours()
			if g.clock>=12.0 and g.clock<16.0 and n.away:
				lunch_absent += 1
			if watching and not n.away and start.distance_to(n.p)>2.6 and prev not in ["facundo","desayuno"] and q.venue not in ["facundo","desayuno"]:
				pops += 1
			if q.shift() and (not q.at_court() or n.p.distance_to(q.Lane.ORIGIN)>2.6):
				if absent<3: print("late ",g.weekday," ",g.clock," ",n.p," ",q.venue," ",n.state," ",n.walker)
				absent += 1
			if q.venue not in ["pista","casa"] and not n.walker and not n.away:
				var k: String = str(g.weekday)+q.venue
				stops[k] = stops.get(k,0)+1
		t._check(lunch_absent==0,"Arturito | missed lunch seconds="+str(lunch_absent)+", near="+str(near))
		print("Arturito, follower=",near," ",stops," missed seconds=",absent," pops=",pops)
		t._check(absent==0 and pops==0,"All twelve shifts covered without visible jumps, follower="+str(near))
		for k in ["0terraza","1ropa","2desayuno","3perchos","4terraza","5paseo","5facundo"]:
			t._check(stops.get(k,0)>=30,"Arturito visit "+k)
	g.clock = 19.95
	q.restore()
	q.panel.open("practice")
	g.clock = 20.25
	q.sync_hours()
	t._check(q.at_court(),"A game runs past closing without losing Arturito")
	q.panel.close()
	g.player.p = q.zone.p
	q.sync_hours()
	t._check(n.walker and not n.away,"Arturito leaves on foot after the last game")
	g.time += 2
	g.player.p = Vector2(7000,7000)
	q.sync_hours()
	t._check(q.can_call(),"Golismeo can phone Arturito out of hours")
	g.chavisca = false
	t._check(not q.can_call(),"Story mode respects closing")

	if OS.get_cmdline_user_args().has("--petanca-verja"):
		g.weekday = 1
		g.day_n = 1
		g.set_time(9.4)
		g.player.p = q.Lane.spot(0,-4.0)
		g.player.sync()
		q.restore()
		g.set_time(9.47)
		q.sync_hours()
		t._check(n.walker and not n.away, "Walk to the morning shift when the player is at the court")
		var gate: Vector2 = q.entrance()[2]
		var crossed := false
		var jumped := false
		for i in 310:
			var start: Vector2 = n.p
			await t._frames(6)
			if start.distance_to(n.p)>1.5: jumped = true
			if n.p.distance_to(gate)<1.9: crossed = true
			if q.at_court() and n.p.distance_to(q.Lane.ORIGIN)<0.7: break
		print("Arturito gate ",crossed," pop ",jumped," at ",n.p," hour ",g.clock," leg ",n.wi," of ",n.wpts.size())
		t._check(crossed and not jumped and q.at_court() and g.clock<10.0, "Real physics through gate before opening")
