extends RefCounted
## What every make really does on a long flat floor of its own, before and after the tenth more (car.gd pace, pedal), and
## on a wet road: python tools/run_tests.py velocidad   (the table goes to the log)

const Car = preload("res://scripts/car.gd")
const HIGH := 600.0
var kinds: Array = []
var floor_: StaticBody3D
var at := Vector2(0.0, 0.0)

func _line(g) -> Array:
	var out := []
	for i in range(kinds.size()):
		var c = Car.new()
		g.add_child(c)
		c.setup(kinds[i], 0xffffff, at + Vector2((i - kinds.size() / 2.0) * 60.0, -1500.0), 0.0)
		c.global_position.y = HIGH + 0.6
		out.append(c)
	return out

func _go(t, cars: Array, secs: float, thr: float, steer := 0.0, each := Callable()) -> void:
	var hz := Engine.physics_ticks_per_second
	for i in range(roundi(secs * hz)):
		for c in cars:
			c.drive(thr, steer, false, true, 1.0 / hz)
		await t.get_tree().physics_frame
		if each.is_valid():
			each.call(i / float(hz))

func _measure(t, g) -> Dictionary:
	var out := {}
	var cars := _line(g)
	await _go(t, cars, 0.7, 0.0)
	for c in cars:
		c.set_speed(Vector2(0.0, 1.0) * float(c.spec["max"]) * 0.88)
	await _go(t, cars, 5.0, 1.0)
	for c in cars:
		out[c.kind] = {"top": c.forward_speed(), "stop": 0.0, "from": c.p.y, "to50": 0.0}
	# from what they do flat out, the pedal to a stop
	await _go(t, cars, 3.6, -1.0, 0.0, func(_s):
		for c in cars:
			var o: Dictionary = out[c.kind]
			if float(o["stop"]) == 0.0 and c.forward_speed() < 0.8:
				o["stop"] = c.p.y - float(o["from"]))
	for c in cars:
		c.set_speed(Vector2.ZERO)
	await _go(t, cars, 0.3, 0.0)
	await _go(t, cars, 4.0, 1.0, 0.0, func(s):
		for c in cars:
			var o: Dictionary = out[c.kind]
			if float(o["to50"]) == 0.0 and c.forward_speed() * 3.6 >= minf(50.0, float(c.spec["max"]) * 3.6 * 0.6):
				o["to50"] = s)
	for c in cars:
		c.queue_free()
	await t._frames(2)
	return out

## the same bend at the same speed, dry and wet: [how far off the straight it ends, how much it turned, the most its nose and its way were apart]
func _bend(t, g, wet: float, speed: float, steer: float, puddle := false) -> Dictionary:
	var cars := _line(g)
	var out := {}
	await _go(t, cars, 0.7, 0.0)
	for c in cars:
		c.wet = wet
		c.set_speed(Vector2(0.0, 1.0) * speed)
		c._float_in = 0.4 if puddle else 99.0
		out[c.kind] = {"x": c.p.x, "slide": 0.0, "up": 1.0}
	await _go(t, cars, 1.6, 0.7, steer, func(_s):
		for c in cars:
			var o: Dictionary = out[c.kind]
			if c.vel.length() > 3.0:
				o["slide"] = maxf(o["slide"], absf(angle_difference(c.h, atan2(c.vel.x, c.vel.y))))
			o["up"] = minf(o["up"], c.global_basis.y.y))
	for c in cars:
		var o: Dictionary = out[c.kind]
		o["x"] = absf(c.p.x - float(o["x"]))
		o["turn"] = absf(c.h)
		c.queue_free()
	await t._frames(2)
	return out

## several shares of the loss between the two axles, to choose from: python tools/run_tests.py velocidad mezclas
func _mixes(t, g) -> void:
	var some := ["panda", "z15", "brofost", "tunero", "julietta"]
	kinds = some
	for m: Array in [[1.0, 0.8], [1.0, 0.9]]:
		Car.aqua = m
		for q: Array in [[21.0, 0.0, true], [21.0, 0.5, false], [21.0, 0.5, true], [21.0, 1.0, false], [21.0, 1.0, true], [16.0, 1.0, true]]:
			var r: Dictionary = await _bend(t, g, 1.0, q[0], q[1], q[2])
			print("MEZCLA %s %.0f km/h wheel %.1f %-6s %s" % [m, float(q[0]) * 3.6, q[1], "puddle" if q[2] else "", " | ".join(some.map(func(k): return "%s %.1f m %3.0f° slides %2.0f°" % [k, r[k]["x"], rad_to_deg(r[k]["turn"]), rad_to_deg(r[k]["slide"])]))])

## Two cars hooked into each other at speed (car.gd _unhook_tick), a whole field of pairs at once: beside, nose to tail and
## askew, one more or less over the other; and then the same with a wall as thin as a fence ahead of them all:
## python tools/run_tests.py velocidad enganche
func _hooked(t, g, on: bool, speed: float, wall: bool) -> Array:
	Car.unhook = on
	var pairs := []
	var ways := []
	for k: Array in [["panda", "panda"], ["z15", "brofost"], ["julietta", "z15"]]:
		for way in ["side", "tail", "askew"]:
			for lift: float in [0.0, 0.2, 0.45]:
				for deep: float in [0.05, 0.3]:
					ways.append([k, way, lift, deep])
	for i in range(ways.size()):
		var two := []
		for j in 2:
			var c = Car.new()
			g.add_child(c)
			c.setup(ways[i][0][j], 0xffffff, at + Vector2((i - ways.size() / 2.0) * 30.0 + 12.0 * j, -1000.0), 0.0)
			c.global_position.y = HIGH + 0.6
			two.append(c)
		pairs.append(two)
	var all := []
	for two in pairs:
		all.append_array(two)
	await _go(t, all, 0.7, 0.0)
	for i in range(ways.size()):
		var a = pairs[i][0]
		var b = pairs[i][1]
		var deep: float = ways[i][3]
		var side: float = (float(a.spec["wid"]) + float(b.spec["wid"])) / 2.0 - deep
		var tail: float = (float(a.spec["len"]) + float(b.spec["len"])) / 2.0 - deep
		match ways[i][1]:
			"side":
				b.global_position = a.global_position + Vector3(side, ways[i][2], 0.7)
			"tail":
				b.global_position = a.global_position + Vector3(0.3, ways[i][2], tail)
			"askew":
				b.global_position = a.global_position + Vector3(side * 0.7, ways[i][2], tail * 0.75)
				b.rotation.y = -0.3
		b.reset_physics_interpolation()
	var z0: float = all[0].p.y
	var w: StaticBody3D = null
	if wall:
		w = StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2300.0, 6.0, 0.25)
		cs.shape = box
		w.add_child(cs)
		g.add_child(w)
		w.global_position = Vector3(at.x, HIGH + 2.0, z0 + 8.0 + speed * 0.3)
	for c in all:
		c.set_speed(Vector2(0.0, speed))
	var held := []
	var last := []
	for c in all:
		held.append(0)
		last.append(c.p)
	await _go(t, all, 1.5, 1.0, 0.0, func(_s):
		for n in range(all.size()):
			if all[n].vel.length() > 6.0 and all[n].p.distance_to(last[n]) < all[n].vel.length() / 60.0 * 0.32:
				held[n] += 1
			last[n] = all[n].p)
	var out := []
	for i in range(ways.size()):
		out.append({"way": ways[i], "far": minf(pairs[i][0].p.y, pairs[i][1].p.y) - z0, "most": maxf(pairs[i][0].p.y, pairs[i][1].p.y) - z0,
			"held": maxi(held[i * 2], held[i * 2 + 1]), "wall": 8.0 + speed * 0.3})
	for c in all:
		c.queue_free()
	if w != null:
		w.queue_free()
	Car.unhook = true
	await t._frames(2)
	return out

func _hooks(t, g) -> void:
	for speed: float in [12.0, 22.0, 35.0]:
		var was: Array = await _hooked(t, g, false, speed, false)
		var now: Array = await _hooked(t, g, true, speed, false)
		var bad_was := was.filter(func(r): return r["held"] > 12)
		var bad_now := now.filter(func(r): return r["held"] > 12)
		for i in range(was.size()):
			if was[i]["held"] > 5 or now[i]["held"] > 5:
				print("ENGANCHE %.0f km/h %s: before %.1f m, held %d ticks | now %.1f m, held %d" % [speed * 3.6, str(was[i]["way"]), was[i]["far"], was[i]["held"], now[i]["far"], now[i]["held"]])
		t._check(bad_now.is_empty(), "at %.0f km/h none of %d hooked pairs stays held (%d, and %d without _unhook_tick)" % [speed * 3.6, now.size(), bad_now.size(), bad_was.size()])
	for speed: float in [22.0, 40.0, 60.0]:
		var by: Array = await _hooked(t, g, true, speed, true)
		var old: Array = await _hooked(t, g, false, speed, true)
		var gone := by.filter(func(r): return r["most"] > r["wall"])
		var gone_old := old.filter(func(r): return r["most"] > r["wall"])
		t._check(gone.size() <= gone_old.size(), "at %.0f km/h none of them goes through a thin wall (%d of %d, and %d without _unhook_tick) %s" % [speed * 3.6, gone.size(), by.size(), gone_old.size(), str(gone.slice(0, 3))])

func run(t, g) -> void:
	for k in Car.SPECS:
		if float(Car.SPECS[k].get("acc", 0.0)) > 0.0:
			kinds.append(k)
	floor_ = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2400.0, 2.0, 4000.0)
	cs.shape = box
	floor_.add_child(cs)
	g.add_child(floor_)
	floor_.global_position = Vector3(at.x, HIGH - 1.0, at.y)
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	var hz := Engine.physics_ticks_per_second
	await _hooks(t, g)
	if OS.get_cmdline_user_args().has("--enganche"):
		floor_.queue_free()
		return
	if OS.get_cmdline_user_args().has("--mezclas"):
		await _mixes(t, g)
		return
	var was := [Car.pace, Car.pedal]
	var all := {}
	for rate: int in [60, 30]:
		Engine.physics_ticks_per_second = rate
		Car.pace = 1.0
		Car.pedal = 1.0
		var a: Dictionary = await _measure(t, g)
		Car.pace = was[0]
		Car.pedal = was[1]
		var b: Dictionary = await _measure(t, g)
		all[rate] = [a, b]
		for k in kinds:
			print("VEL %d %-12s top %5.1f -> %5.1f km/h (%+.0f %%, sheet %.0f) | stops in %5.1f -> %5.1f m | off the mark %.2f -> %.2f s" % [rate, k, a[k]["top"] * 3.6, b[k]["top"] * 3.6,
				100.0 * (b[k]["top"] / maxf(0.1, a[k]["top"]) - 1.0), float(Car.SPECS[k]["max"]) * 3.6, a[k]["stop"], b[k]["stop"], a[k]["to50"], b[k]["to50"]])
	Engine.physics_ticks_per_second = 60
	for rate: int in [60, 30]:
		var bad := []
		for k in kinds:
			var up: float = all[rate][1][k]["top"] / maxf(0.1, all[rate][0][k]["top"])
			if up < 1.07 or up > 1.13:
				bad.append("%s %.2f" % [k, up])
		t._check(bad.is_empty(), "at %d ticks every make goes a tenth faster %s" % [rate, bad])
		var far := kinds.filter(func(k): return all[rate][1][k]["stop"] > all[rate][0][k]["stop"] * 1.08 + 0.5 or all[rate][1][k]["stop"] <= 0.0)
		t._check(far.is_empty(), "at %d ticks they stop in the same room %s" % [rate, far])
	for speed: float in [9.0, 21.0]:
		for steer: float in [0.0, 0.5, 1.0]:
			var dry: Dictionary = await _bend(t, g, 0.0, speed, steer)
			var wet: Dictionary = await _bend(t, g, 1.0, speed, steer)
			for k in ["panda", "brofost", "tunero", "julietta", "tractor"]:
				print("AQUA %.0f km/h wheel %.1f %-9s dry: %.1f m aside, turned %3.0f°, slides %2.0f° | wet: %.1f m, %3.0f°, %2.0f°" % [speed * 3.6, steer, k, dry[k]["x"], rad_to_deg(dry[k]["turn"]), rad_to_deg(dry[k]["slide"]),
					wet[k]["x"], rad_to_deg(wet[k]["turn"]), rad_to_deg(wet[k]["slide"])])
			var spun := kinds.filter(func(k): return wet[k]["slide"] > 0.6 or wet[k]["up"] < 0.8)
			t._check(spun.is_empty(), "wet, %.0f km/h, wheel %.1f: nobody spins or tips %s" % [speed * 3.6, steer, spun])
			if speed < 12.0:
				t._check(kinds.all(func(k): return absf(wet[k]["x"] - dry[k]["x"]) < 0.4), "wet, %.0f km/h, wheel %.1f: at town pace it is the same" % [speed * 3.6, steer])
			elif steer == 0.0:
				t._check(kinds.all(func(k): return wet[k]["x"] < 1.6), "wet, straight on: it pulls a little, never a lane")
			elif steer == 1.0:
				t._check(wet["panda"]["turn"] < dry["panda"]["turn"] * 0.93 and wet["panda"]["turn"] > dry["panda"]["turn"] * 0.4, "wet, hard round: it goes wide, and still turns (%.0f° instead of %.0f°)" % [rad_to_deg(wet["panda"]["turn"]), rad_to_deg(dry["panda"]["turn"])])
	# the road: wet soon, dry in a minute
	var keep := [g.rain, g.raining, g._rain_left, g.road_wet]
	g.road_wet = 0.0
	g.set_rain(true, 1000.0)
	for i in range(200):
		g._weather_tick(0.1)
	var soaked: float = g.road_wet
	g.set_rain(false, 1000.0)
	for i in range(200):
		g._weather_tick(0.1)
	var drying: float = g.road_wet
	for i in range(600):
		g._weather_tick(0.1)
	t._check(soaked > 0.99 and drying > 0.4 and drying < 0.95 and g.road_wet == 0.0, "the road is wet with the rain and takes a minute to dry (%.2f, %.2f)" % [soaked, drying])
	g.rain = keep[0]
	g.raining = keep[1]
	g._rain_left = keep[2]
	g.road_wet = keep[3]
	Engine.physics_ticks_per_second = hz
	g.traffic._spawn_t = 0.0
	floor_.queue_free()
