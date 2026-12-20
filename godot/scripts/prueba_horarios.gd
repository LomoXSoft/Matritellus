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
	t._check(ids.size() == 16 and ids.all(func(id): return is_instance_valid(g.named.get(id))), "16 neighbours on the town map")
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
	var passed := true
	for id in r.ROUNDS:
		var n = g.named[id]
		g.paseos._put(n, g.world.camponuevo.door)
		r._at[id] = {"kind":"square", "p":n.p, "until":INF}
		g.marcas._list = [n]
		r._visit(n, id, r.ROUNDS[id], "")
		passed = passed and n.p.distance_to(r.base[id][0]) < 2.5 and not h.trips.has(id)
	t._check(passed, "Mission call brings all twelve back to their posts")
	g.marcas._list.clear()
	g.clock = 2.0
	g.stats.est_seen = 1
	g.stats.est_on = true
	g.side = {"id":"estacion","stage":"tres","who":""}
	g.eco.sync_routine()
	t._check(g.eco.n in g.plataforma.givers(false), "Alberto gets El Ecoletas even overnight after a full week")
