extends RefCounted
## The river's rise and the water of the Arroyuelos (crecida.gd): python tools/run_tests.py lote=crecida
const C := preload("res://scripts/crecida.gd")
const Car := preload("res://scripts/car.gd")
const High := preload("res://scripts/aceras_altas.gd")

# (where the joint report's pictures look)
const SITIOS := [["pasarela", Vector2(-212.4, -59.3)], ["puente_viejo", Vector2(-146.5, -255.0)], ["puente_rio", Vector2(284.0, 1046.5)],
	["alto", Vector2(-78.0, -293.0)], ["medio", Vector2(-195.4, -93.9)], ["bajo", Vector2(-266.0, 146.6)]]

func run(t, g) -> void:
	var q = g.world.crecida
	t._check(q != null, "the water is there to rise")
	if q == null:
		return
	g.menu.close()
	var was: bool = g.raining
	g.raining = false
	q.fuerza = -1.0
	await t._frames(4)
	var street: Vector2 = C.CALLES[0][10]
	t._check(not q.visible and q.piezas == 0 and q.hondo(street) == 0.0, "nothing built and nothing seen while it is dry")
	# by itself, with the rain: made on another thread, up and down again
	g.set_rain(true, 9999.0)
	var n := 0
	while not q.listo and n < 1200:
		await t._frames(1)
		n += 1
	t._check(q.listo and q.piezas > 10, "it is made when it starts to rain (%d frames, %d pieces)" % [n, q.piezas])
	var last: float = q.subida
	var ok := true
	for i in 80:
		q._process(1.0)
		ok = ok and q.subida >= last
		last = q.subida
	t._check(ok and q.subida == 1.0 and q.visible, "it rises with the rain")
	_descenso(t,q)
	var t0 := Time.get_ticks_usec()
	for i in 1000:
		q.hondo(street)
	print("CRECIDA hondo %.1f us" % [(Time.get_ticks_usec() - t0) / 1000.0])
	await _coches(t, g, q)
	_medidas(t, q)
	for e in SITIOS:
		var a: float = q.hondo(e[1], true)
		q.pon(0.85)
		print("CRECIDA %s: %.2f m, y ya escampado %.2f m" % [e[0], a, q.hondo(e[1], true)])
		q.pon(1.0)
	q.fuerza = -1.0
	g.set_rain(false)
	var secs := 0
	while q.subida > 0.0 and secs < 400:
		q._process(1.0)
		secs += 1
	# a game loaded in the middle of the day's shower: the water is up already
	var plan = g.stats.get("lluvia")
	var at: float = g.clock
	g.stats["lluvia"] = [g.day_n, 10.0, 14.0]
	g.clock = 12.0
	var long: float = q._lleva()
	g.clock = 15.0
	t._check(absf(long - 240.0) < 0.1 and q._lleva() == 0.0, "it knows how long the day's shower has been going (%.0f s)" % long)
	g.clock = at
	if plan == null:
		g.stats.erase("lluvia")
	else:
		g.stats["lluvia"] = plan
	t._check(secs > 100 and secs < 200 and not q.visible and q.hondo(street) == 0.0, "it goes away slowly when it stops (%d s)" % secs)
	g.set_rain(was)
	t0 = Time.get_ticks_msec()
	q._hacer()
	print("CRECIDA made in %d ms" % (Time.get_ticks_msec() - t0))
	q._made = {}

func _descenso(t,q) -> void:
	const River := preload("res://scripts/perfil_descenso.gd")
	var dry := true
	for line in River.TRACKS:
		for i in line.size()-1:
			for j in 12:
				var p: Vector2 = line[i].lerp(line[i+1],j/12.0)
				dry = dry and q.hondo(p)==0.0
	t._check(dry,"Amarguillo, the three upper tracks stay dry")
	var depth: float = q.hondo(River.LIP+River.AXIS*7.7)
	t._check(depth>1.0 and depth<1.5,"Amarguillo, water below the jump at full rise %.2f m"%depth)

## a car at full pace down the level stretch by the square, dry and in the water: held back, splashing, heard
func _coches(t, g, q) -> void:
	var a := Vector2(-176.0, -139.9)
	var u := (Vector2(-195.4, -93.9) - a).normalized()
	var got := []
	var splash := false
	var heard := [0.0, 0.0]
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	var aside: Array = t._clear_walkers(a + u * 25.0, 60.0)      # (nobody to run into: it would spoil the measure)
	for wet: bool in [false, true]:
		q.pon(1.0 if wet else 0.0)
		var c = Car.new()
		g.add_child(c)
		c.setup("panda", 0x6fb7e6, a, atan2(u.x, u.y))
		g.cars.append(c)
		await t._frames(20)
		g.player.p = a - u * 9.0
		var top: float = c.spec["max"]
		var cam: Camera3D = null
		if wet and DisplayServer.get_name() != "headless":      # (with a window: the picture of the splash)
			cam = Camera3D.new()
			g.add_child(cam)
			var from := a + u * 17.0 + u.orthogonal() * 3.1
			cam.look_at_from_position(MapData.at(from, 0.75), MapData.at(a + u * 22.0, 0.5))
			cam.fov = 65.0
			cam.current = true
			g.set_time(12.0)
			g.tormenta.cloud = 1.0
		c.set_speed(u * top * 0.95)
		var hooks := 0                 # (car.gd _unhook_tick takes a car that hardly moves for one hooked: the water is not that)
		for i in 100:
			c.drive(1.0, 0.0, false, true, 1.0 / Engine.physics_ticks_per_second)
			await t.get_tree().physics_frame
			hooks += int(c._hook_t > 0.0)
			if wet:
				splash = splash or q._sprays.any(func(e): return e.emitting)
				heard = [maxf(heard[0], q._splash), maxf(heard[1], q._run.volume_db + 60.0 if q._run != null else 0.0)]
			if cam != null and (c.p as Vector2).distance_to(a) > 7.0:
				t.shots = true
				await t._shot("crecida_coche")
				cam.queue_free()
				cam = null
		got.append(c.forward_speed() / top)
		t._check(hooks == 0, "never taken for a car hooked into another (%s)" % ["wet" if wet else "dry"])
		g.cars.erase(c)
		c.queue_free()
		await t._frames(3)
	g.traffic._spawn_t = 0.0
	t._restore_walkers(aside)
	var t1 := Time.get_ticks_usec()
	for i in 400:
		q._physics_process(1.0 / 60.0)
	var t2 := Time.get_ticks_usec()
	for i in 20:
		q._lejos_del_agua(g.player.p)
	var t3 := Time.get_ticks_usec()
	for i in 100:
		q._salpica()
	print("CRECIDA cost: cars %.0f us a tick, distance %.0f us every 0.4 s, splashes %.0f us a frame, %d triangles" % [(t2 - t1) / 400.0, (t3 - t2) / 20.0, (Time.get_ticks_usec() - t3) / 100.0, q.get_children().filter(func(m): return m is MeshInstance3D).reduce(func(n, m): return n + m.mesh.surface_get_array_len(0) / 3, 0)])
	print("CRECIDA car: %.0f %% of its top speed on the dry street, %.0f %% in %.0f cm of water; splash %.2f, water %.0f dB up" % [got[0] * 100.0, got[1] * 100.0, q.hondo(a) * 100.0, heard[0], heard[1]])
	await _trafico(t, g, q)
	_carreras(t, g, q)
	t._check(got[0] > 0.8 and got[1] < got[0] - 0.12 and got[1] > 0.4, "the water holds a car back (%.2f, %.2f)" % got)
	t._check(splash and heard[0] > 0.1 and heard[1] > 20.0, "and it splashes and is heard")
	t._check(absf(C.deja(0.05) - 0.855) < 0.01 and C.deja(1.2) < 0.2 and C.deja(0.0) == 1.0, "a little in the shallow, nearly all of it in the river")
	for sound in [q._run, q._wash]:
		t._check(sound.stream is AudioStreamOggVorbis and sound.stream.loop and sound.stream.get_length() > 5.0 and sound.bus == "SFX", "a recording that goes round (%.0f s)" % sound.stream.get_length())
	g.indoors = true
	await t._frames(90)
	t._check(not q._run.playing and not q._wash.playing, "not heard indoors")
	g.indoors = false

## one of the town's cars down the flooded street, dry and wet: it gets through, never stands still, does not jerk
func _trafico(t, g, q) -> void:
	var ends := [Vector2(-125.0, -219.0), Vector2(-196.0, -92.0)]
	var run: Array = g.traffic.route_nodes(ends[0], ends[1])
	if run.size() < 3 or MapData.nodes[int(run[-1])].distance_to(ends[1]) > 25.0:
		run = g.traffic.route_nodes(ends[1], ends[0])
	var goal: Vector2 = MapData.nodes[int(run[-1])]
	var out := []
	g.player.p = Vector2(-160.0, -152.0)
	for wet: bool in [false, true]:
		q.pon(1.0 if wet else 0.0)
		g.traffic.clear()
		await t._frames(5)
		var e: Dictionary = g.traffic.add("panda", 0, int(run[0]), int(run[1]), true)
		if e.is_empty():
			t._check(false, "a car sets off down the flooded street")
			return
		e["route"] = run.slice(2)
		var c = e["car"]
		var hz := float(Engine.physics_ticks_per_second)
		var secs := 0.0
		var still := 0
		var jerk := 0.0
		var last := 0.0
		var was := 0.0
		var left := 1e9
		var deep := 0.0
		var hooks := 0
		while secs < 60.0 and left > 9.0:
			await t.get_tree().physics_frame
			if not is_instance_valid(c):
				break
			secs += 1.0 / hz
			left = c.p.distance_to(goal)
			var v: float = c.forward_speed()
			deep = maxf(deep, q._wet.get(c, 0.0))
			hooks += int(c._hook_t > 0.0)
			var pull := (v - last) * hz
			if secs > 3.0:
				still += int(v < 0.5)
				jerk += absf(pull - was) / hz
			was = pull
			last = v
		out.append([secs, still / hz, jerk / maxf(0.1, secs - 3.0), left, deep, hooks])
	print("CRECIDA traffic over %d nodes: dry %.1f s (still %.1f s, jerk %.3f), wet %.1f s (still %.1f s, jerk %.3f), left %.0f and %.0f m" % [run.size(), out[0][0], out[0][1], out[0][2], out[1][0], out[1][1], out[1][2], out[0][3], out[1][3]])
	t._check(out[0][4] == 0.0 and out[1][4] > 0.05 and out[1][5] == 0, "it was in the water, %.0f cm at the deepest, and never taken for hooked" % (out[1][4] * 100.0))
	t._check(out[0][3] < 9.5 and out[1][3] < 9.5 and out[1][0] < out[0][0] * 1.8 + 4.0, "the town's cars get through the water")
	t._check(out[1][1] <= out[0][1] + 1.0 and out[1][2] < out[0][2] * 1.8 + 0.05, "without standing in it nor jerking")
	g.traffic.clear()

## Koke's clock and Xandro's races on a wet day: what the water takes from you, and that it takes it from the rivals too
func _carreras(t, g, q) -> void:
	q.pon(1.0)
	var top: float = Car.SPECS["kokas"]["max"]
	var lost := 0.0
	var long := 0.0
	for r in q._calles:
		var s: float = C.deja(maxf(0.0, q.hondo(r[0])))
		lost += C.PASO / (top * s) - C.PASO / top
		long += C.PASO
	print("CRECIDA koke: the whole %.0f m of flooded street at full speed cost him %.1f s more" % [long, lost])
	t._check(lost < 25.0, "a wet day leaves Koke's clock (30 s more a fare) within reach")
	for i in g.xandro.ROUTES.size():
		var pts: PackedVector2Array = g.xandro.get_route(i)["pts"]
		var in_it := 0.0
		var most := 0.0
		var bridge := 1e9
		for k in range(1, pts.size()):
			var steps := maxi(1, int(pts[k].distance_to(pts[k - 1]) / 2.0))
			for j in steps:
				var p := pts[k - 1].lerp(pts[k], float(j) / steps)
				var d: float = q.hondo(p, true)
				in_it += pts[k].distance_to(pts[k - 1]) / steps * float(d > 0.015)
				most = maxf(most, d)
				bridge = minf(bridge, p.distance_to(g.pasarela.p))
		print("CRECIDA xandro %d %s: %.0f m of water, %.0f cm at the deepest, the steel footbridge %.0f m off" % [i, g.xandro.ROUTES[i].get("id", "?"), in_it, most * 100.0, bridge])
	var c = Car.new()
	g.xandro._rivals.append({"car": c})
	t._check(q._coches().has(c), "Xandro's rivals are held back as you are")
	g.xandro._rivals.pop_back()
	c.free()

func _medidas(t, q) -> void:
	# the river
	var low := INF
	var tight := Vector2.ZERO
	var up := 0
	var shallow := 0
	var sum := 0.0
	var where := ""
	for i in q._rio.size():
		var r: Array = q._rio[i]
		var spare: float = minf(MapData.height(r[0]), MapData.height(r[1])) - r[2]
		if spare < low:
			low = spare
			tight = r[0]
		sum += r[2] - r[3]
		if r[2] - r[3] < 0.6:
			shallow += 1
			if shallow < 12:
				where += " (%.0f, %.0f) %.2f" % [r[0].x, r[0].y, r[2] - r[3]]
		if i > 0 and not q._rio[i - 1][4] and r[2] > q._rio[i - 1][2] + 0.011:
			up += 1
	print("CRECIDA river: %d rows, %.2f m deep on average, %.2f m to the nearest bank's top at %s, %d rows under 0.6 m%s" % [q._rio.size(), sum / q._rio.size(), low, tight, shallow, where])
	t._check(low > 0.2 and up == 0 and shallow < 40 and sum / q._rio.size() > 0.9, "the river fills its bed, never spills and never runs uphill (%d)" % up)
	# under every bridge: the road over the gap between two stretches
	var bad := ""
	var n := 0
	for i in q._rio.size() - 1:
		var a: Vector2 = (q._rio[i][0] + q._rio[i][1]) * 0.5
		var b: Vector2 = (q._rio[i + 1][0] + q._rio[i + 1][1]) * 0.5
		if not q._rio[i][4] and a.distance_to(b) > 6.5:
			n += 1
			var over := minf(MapData.height(a.lerp(b, 0.3)), MapData.height(a.lerp(b, 0.7)))
			if over - 0.62 < q._rio[i][2] + 0.1:
				bad += " (%.0f, %.0f) road %.2f water %.2f" % [a.x, a.y, over, q._rio[i][2]]
	t._check(n >= 5 and bad == "", "it goes under the %d bridges%s" % [n, bad])
	# the streets
	bad = ""
	n = 0
	var least := INF
	var most := 0.0
	for i in q._calles.size():
		var e: Array = q._calles[i]
		if e[3] or e[2] < 0.03:
			continue
		var d: float = q.hondo(e[0])
		n += 1
		least = minf(least, d)
		most = maxf(most, d)
	for line: Array in C.CALLES:
		for p: Vector2 in line:
			var bridge: Vector2 = p - C.Puente.AT
			if not Array(MapData.nodes).any(func(m): return m.distance_to(p) < 0.2) and absf(bridge.cross(C.Puente.ALONG)) > 0.05:
				bad += " (%.0f, %.0f)" % [p.x, p.y]
	# on the steel footbridge: dry for who is up there, wet for the bridge itself
	var deck := {"o": q._calles[60][0], "ax": Vector2.RIGHT, "half": 3.0, "wide": 3.0, "top": MapData.height(q._calles[60][0]) + 0.8, "ramp": 0.5}
	var under: float = q.hondo(deck["o"], true)
	MapData.decks.append(deck)
	t._check(under > 0.03 and q.hondo(deck["o"]) == 0.0 and absf(q.hondo(deck["o"], true) - under) < 0.001, "up on a footbridge it is dry, and the water under it is still counted")
	MapData.decks.erase(deck)
	print("CRECIDA streets: %d rows, %.0f to %.0f cm" % [n, least * 100.0, most * 100.0])
	t._check(bad == "" and n > 250 and most > 0.12 and most < 0.2, "the film follows the Arroyuelos, a hand deep at most%s" % bad)
	# every corner of the film: over the ground by the middle of the street, under the floor of any high pavement
	bad = ""
	n = 0
	var on_top := 0
	var over := 0
	var worst := -INF
	var spot := Vector2.ZERO
	for mi in q.get_children():
		if not (mi is MeshInstance3D) or mi.material_override != q._mats[1]:
			continue
		var a: Array = mi.mesh.surface_get_arrays(0)
		for i in (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			var v: Vector3 = a[Mesh.ARRAY_VERTEX][i]
			var p := Vector2(v.x, v.z)
			var y: float = v.y + a[Mesh.ARRAY_TEX_UV2][i].x
			n += 1
			var drawn: float = a[Mesh.ARRAY_TEX_UV2][i].x - C.HUNDE      # (the shader leaves out what is not a centimetre clear)
			if absf(v.y + C.HUNDE - MapData.height(p)) > 0.004:
				bad += " (%.0f, %.0f) off the ground" % [p.x, p.y]
			var floor_y: float = High.top_at(p)
			if not is_nan(floor_y):
				on_top += 1
				if drawn > 0.012 and y > floor_y + 0.04:      # (it may lick the first step at a stretch's low end)
					over += 1
					if y - floor_y > worst:
						worst = y - floor_y
						spot = p
	if over > 0:
		bad += " %d over a pavement, the worst by %.2f m at (%.1f, %.1f)" % [over, worst, spot.x, spot.y]
	t._check(n > 5000 and on_top > 100 and bad == "", "the film lies on the ground and the high pavements stay dry, %d corners, %d of them under one%s" % [n, on_top, bad.left(300)])
