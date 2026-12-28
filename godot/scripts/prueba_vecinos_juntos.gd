extends RefCounted
## People piled up in the square and whom you talk to (a tester, 26 Dec 2026), the touch buttons in the epilogue, and the
## Edison held between something stopped in front and somebody behind it.
##   run_tests.py lote=vecinos-juntos

const CarS = preload("res://scripts/car.gd")

func _stand(g, n, p: Vector2) -> void:
	g.paseos.untether(n)
	g.paseos.settle(n)
	n.away = false
	n.visible = true
	n.state = "idle"
	n.still = true
	n.home = p
	g.paseos._put(n, p)

func run(t, g) -> void:
	g.phase = "free"
	g.dlg = null
	g._ask = null
	g.talk_npc = null
	g.target_npc = null
	g.set_time(19.5)
	g.set_rain(false, 1e9)
	var plaza = g.world.plaza
	var at: Vector2 = plaza.spot(4.5, 12.5)
	g.player.p = at + Vector2(6.0, 0.0)
	g.player.sync()
	await t._frames(5)
	var ch = g.named.get("chiki")
	var folk: Array = ["alberto", "josefa", "maruja", "ramirez"].map(func(id): return g.named.get(id)).filter(func(n): return n != null)
	# --- one spot, five who want it ---
	var been: Array = [ch] + folk
	var was: Array = been.map(func(n): return [n, n.home, n.still, n.away, n.p, n.visible])
	var spots: Array = [at]
	_stand(g, ch, at)
	for n in folk:
		var q: Vector2 = g.paseos.free_spot(n, at)
		_stand(g, n, q)
		spots.append(q)
	var least := INF
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			least = minf(least, spots[i].distance_to(spots[j]))
	t._check(spots.size() >= 4 and least >= 1.0, "%d neighbours sent to one spot stand %.2f m apart at the least" % [spots.size(), least])
	t._check(spots.slice(1).all(func(q): return g.paseos._off_road(q) or not g.paseos._off_road(at)), "and none of them is put in the road for it")
	# --- Gachitas beside Chiki, with somebody already in front of him ---
	var front: Vector2 = ch.p + Vector2(sin(ch.h), cos(ch.h)) * 1.78
	_stand(g, folk[0], front)
	var gc = g.gachitas
	var by: Vector2 = gc._beside(ch)
	t._check(by.distance_to(folk[0].p) >= 1.0 and absf(by.distance_to(ch.p) - 1.78) < 0.05, "Gachitas stands by Chiki, not on top of whoever is before him (%.2f m)" % by.distance_to(folk[0].p))
	# --- whom you talk to: the one you face ---
	for n in folk:
		_stand(g, n, at + Vector2(60.0, 0.0) + Vector2(3.0 * folk.find(n), 0.0))
	var me: Vector2 = at + Vector2(1.3, 0.0)
	_stand(g, folk[0], me + Vector2(1.5, 0.0))
	var got: Array = []
	for who in [ch, folk[0], ch]:
		g.player.p = me
		g.player.h = atan2(who.p.x - me.x, who.p.y - me.y)
		g.player.sync()
		g._find_n = 11                          # (the next look is a whole one)
		g._find_interaction()
		got.append(g.near_npc == who)
	t._check(got == [true, true, true], "between two of them you talk to the one you are turned to %s" % [got])
	g.player.h = atan2(-1.0, 0.0) + PI * 0.5
	_stand(g, folk[0], at + Vector2(60.0, 0.0))
	g._find_n = 11
	g._find_interaction()
	t._check(g.near_npc == ch, "alone, whichever way you look")
	# --- a passer-by goes round two who are having a word ---
	var w = g.npcs.filter(func(n): return n.id == "" and n.walker and not n.away)[0]
	var w_was: Array = [w.p, w.still, w.state]
	ch.state = "busy"
	w.still = false
	w.state = "idle"
	w.p = ch.p
	var ch_at: Vector2 = ch.p
	for i in 4:
		g._part(ch, w)
	t._check(ch.p == ch_at and w.p.distance_to(ch.p) > 0.5, "somebody on the very spot of one who is talking is moved off it (%.2f m), and not the other" % w.p.distance_to(ch.p))
	ch.state = "idle"
	w.p = w_was[0]
	w.still = w_was[1]
	w.state = w_was[2]
	w.sync()
	for r in was:
		r[0].home = r[1]
		r[0].still = r[2]
		r[0].away = r[3]
		r[0].visible = r[5]
		g.paseos._put(r[0], r[4])
	# --- the epilogue's buttons ---
	var e = g.epilogo
	var e_was: bool = e.on
	var on_foot: bool = not Touch._wanted().is_empty()
	e.on = true
	var told: bool = Touch._wanted().is_empty()
	e.on = e_was
	t._check(on_foot and told, "no walking buttons over the epilogue's last picture (on foot there are: %s)" % on_foot)
	await _rider(t, g)
	# --- the Edison between a stopped car and somebody behind it ---
	var out: Array = []
	for fix in [false, true]:
		out.append(await _held(t, g, fix))
	t._check(not out[0][0] and out[1][0], "held between a stopped car and somebody behind, the Edison gets out by itself: before %s, now %s" % [out[0], out[1]])
	t._check(out[1][1] == 0, "and nobody is knocked down for it (%d)" % out[1][1])

## a moped of the errands behind somebody stood in its lane
func _rider(t, g) -> void:
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	var run = t._clear_street(true)
	var u: Vector2 = (run.b - run.a).normalized()
	g.player.p = run.a.lerp(run.b, 0.5) + Vector2(-u.y, u.x) * (run.hw + 1.0)
	g.player.sync()
	var by_road: Array = t._clear_walkers(g.player.p, 60.0)
	await t._frames(3)
	var e = g.recadera.neighbour
	e.reset()
	var a: int = run.na
	var b: int = run.nb
	if not e._open(a, b):
		a = run.nb
		b = run.na
	var f: Vector2 = (MapData.nodes[b] - MapData.nodes[a]).normalized()
	var p: Vector2 = MapData.nodes[a].lerp(MapData.nodes[b], 0.35) + e._lane(a, b)
	e.route = [a, b]
	e._extend(false)
	e._begin(a, b, p, f)
	var w = g.npcs.filter(func(n): return n.id == "" and n.walker and not n.away)[0]
	var was: Array = [w.p, w.home, w.walker, w.state, w.visible]
	w.walker = false
	w.state = "idle"
	w.visible = true
	w.home = p + f * 7.0
	g.paseos._put(w, p + f * 7.0)
	var waited := 0.0
	var past := false
	var top := 0.0
	while waited < 20.0 and not past and e.rider != null:
		g.traffic._gather(p)                     # (gathered by itself only while a car is being driven)
		g.traffic._index()
		w.state = "idle"                         # (stood there for good: left to itself it walks off within a few seconds)
		await g.get_tree().physics_frame
		waited += 1.0 / 60.0
		if e.rider != null:
			top = maxf(top, e.stuck)
			past = (e.rider.p - w.p).dot(f) > 1.5
	t._check(past and top > 2.0 and w.state == "idle", "a rider held up by somebody in the road gets by (past %s after %.1f s, stopped %.1f s; the neighbour %s)" % [past, waited, top, w.state])
	e.reset()
	w.walker = was[2]
	w.state = was[3]
	w.visible = was[4]
	w.home = was[1]
	g.paseos._put(w, was[0])
	t._restore_walkers(by_road)
	g.traffic._spawn_t = 2.0

func _held(t, g, fix: bool) -> Array:
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	g.traffic.back_past_people = fix
	g.police.reset()
	var run = t._clear_street(true)
	var u: Vector2 = (run.b - run.a).normalized()
	var side := Vector2(-u.y, u.x)
	var from: Vector2 = run.a.lerp(run.b, 0.5) + side
	var by_road: Array = t._clear_walkers(from, 60.0)
	var car = CarS.new()
	g.add_child(car)
	car.setup("edison", 0, from, atan2(u.x, u.y))
	var block: Array = []
	for lat in [-2.4, 0.0, 2.4]:                 # (a wall of them ahead: there is no going on)
		var b = CarS.new()
		g.add_child(b)
		b.setup("edison", 1, from + u * 6.2 + side * lat, atan2(u.x, u.y))
		g.cars.append(b)
		block.append(b)
	await t._frames(8)
	g._enter_car(car)
	await t._frames(4)
	g.target = run.a - u * 40.0
	var who = g.named.get("josefa")
	var was: Array = [who.home, who.still, who.away, who.p, who.visible]
	_stand(g, who, car.p - u * (car.off + car.r + 1.1))
	g._toggle_autopilot()
	var bumped: int = g.bumped
	var start: Vector2 = car.p
	var took := 0.0
	var free := false
	while took < 32.0 and g.autopilot != null and not free:
		await g.get_tree().physics_frame
		took += 1.0 / 60.0
		free = car.p.distance_to(start) > 7.0
	var hit: int = g.bumped - bumped
	if g.autopilot != null:
		g._autopilot_off("")
	g.target = null
	car.set_speed(Vector2.ZERO)
	await t._frames(2)
	g._exit_car()
	await t._frames(2)
	car.queue_free()
	for b in block:
		g.cars.erase(b)
		b.queue_free()
	who.home = was[0]
	who.still = was[1]
	who.away = was[2]
	who.visible = was[4]
	g.paseos._put(who, was[3])
	t._restore_walkers(by_road)
	g.traffic.back_past_people = true
	g.traffic._spawn_t = 2.0
	await t._frames(4)
	return [free, hit, snappedf(took, 0.1)]
