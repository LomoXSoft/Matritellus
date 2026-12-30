extends RefCounted
## The rain of one day in ten (game.gd _rain_today, _weather_tick): python tools/run_tests.py lluvia

func run(t, g) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 25122026
	var wet := 0
	var odd := 0
	for i in range(20000):
		var h: Vector2 = g.rain_of(dice)
		if h == Vector2.ZERO:
			continue
		wet += 1
		if h.x < 7.0 or h.y > 24.0 or h.y - h.x < 2.99 or h.y - h.x > 6.01:
			odd += 1
	t._check(absf(wet / 20000.0 - 0.10) < 0.01, "it rains one day in ten (%d of 20000)" % wet)
	t._check(odd == 0, "always by day, three to six hours (%d odd)" % odd)

	var was := {"day": g.day_n, "clock": g.clock, "raining": g.raining, "rain": g.rain, "left": g._rain_left, "plan": g.stats.get("lluvia"), "coop": g.coop}
	g.coop = false
	g._rain_left = 0.0
	g._weather_tick(0.1)
	t._check(not g.raining and g.stats.get("lluvia") == was["plan"], "the other tests throw no dice")
	g.rain_rolls = true
	var early := 0
	for i in range(200):
		g.day_n = 0
		g.stats.erase("lluvia")
		g._rain_today()
		if float(g.stats["lluvia"][2]) > 0.0:
			early += 1
	t._check(early == 0, "the first day is dry")

	# a day with a shower from 10 to 14: through the game's own tick, hour by hour
	g.day_n = 5
	g.stats["lluvia"] = [5, 10.0, 14.0]
	var seen := []
	for hour: float in [8.0, 9.9, 10.1, 13.9, 14.1, 20.0]:
		g.clock = hour
		g._weather_tick(6.0)
		seen.append(g.raining and g.rain > 0.99)
	t._check(seen == [false, false, true, true, false, false], "it starts and stops at its hours %s" % [seen])
	# saved and loaded: numbers come back from the file as floats, and the weather is the same
	g.stats["lluvia"] = JSON.parse_string(JSON.stringify(g.stats["lluvia"]))
	g.clock = 12.0
	t._check(g._rain_today() and float(g.stats["lluvia"][1]) == 10.0, "a loaded game keeps the day's weather")
	# another day: the dice again, and only once
	g.day_n = 6
	g._rain_today()
	var plan: Array = g.stats["lluvia"].duplicate()
	for i in range(50):
		g._rain_today()
	t._check(int(plan[0]) == 6 and g.stats["lluvia"] == plan, "a new day throws them once")
	# asked for by hand: it lasts what it was asked for, and then the day's own weather is back
	g.stats["lluvia"] = [6, 0.0, 0.0]
	g.set_rain(true, 10.0)
	g._weather_tick(5.0)
	var asked: bool = g.raining
	g._weather_tick(6.0)
	t._check(asked and not g.raining, "set_rain rules for its time and no longer")

	_sound(t, g)
	await _bridge(t, g)
	_parade(t, g)
	await _sky(t, g)
	g.rain_rolls = false
	g.day_n = was["day"]
	g.clock = was["clock"]
	g.coop = was["coop"]
	g.raining = was["raining"]
	g.rain = was["rain"]
	g._rain_left = was["left"]
	g.tormenta.reset()
	g._apply_sky()
	if was["plan"] == null:
		g.stats.erase("lluvia")
	else:
		g.stats["lluvia"] = was["plan"]

## its sound: on the street, louder at the hardest, dull from indoors, and none when it is over (ambience.gd fall())
func _sound(t, g) -> void:
	var A = Ambience
	# A second forecast may arrive before the first sound. There must only
	# be one request to collect, including the two loops used by crecida.
	var sounds := ["trueno_0", "trueno_1", "arroyo", "rodada"]
	A.ask(sounds)
	A.ask(sounds)
	var ready := true
	for sound: String in sounds:
		var repeat := not sound.begins_with("trueno")
		var s: AudioStream = A._stream(sound, repeat)
		ready = ready and s != null and s.get_length() > 0.0 and A._stream(sound, repeat) == s
		if repeat:
			ready = ready and s is AudioStreamOggVorbis and s.loop
		ready = ready and ResourceLoader.load_threaded_get_status(s.resource_path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
	t._check(ready, "two forecasts: thunder and flood sounds collected once, loops ready")
	var play := func(amount: float, hard: float, roofed: bool, on := true) -> Array:
		for i in range(40):
			A.fall(0.1, amount, hard, roofed, on)
		return [A._rain.volume_db, A._rain_hard.volume_db, A._rain_roof.volume_db]
	t._check([A._rain, A._rain_hard, A._rain_roof].all(func(p): return p.stream is AudioStreamOggVorbis and p.stream.loop), "the rain's three sounds are there, and go round")
	var soft: Array = play.call(1.0, 0.0, false)
	var only_soft: bool = A._rain.playing and not A._rain_hard.playing and not A._rain_roof.playing
	var half: Array = play.call(1.0, 0.5, false)
	var both: bool = A._rain.playing and A._rain_hard.playing and absf(half[0] - half[1]) < 0.5
	var hard: Array = play.call(1.0, 1.0, false)
	t._check(only_soft and both and A._rain_hard.playing and not A._rain.playing and hard[1] > soft[0] + 3.0 and hard[1] < -12.0, "on the street a shower gives way to a downpour (%.1f, %.1f dB)" % [soft[0], hard[1]])
	var under: Array = play.call(1.0, 1.0, true)
	t._check(A._rain_roof.playing and not A._rain.playing and not A._rain_hard.playing and under[2] < hard[1], "and dull from under a roof (%.1f dB)" % under[2])
	play.call(1.0, 1.0, false, false)
	var mute: bool = not A._rain.playing and not A._rain_hard.playing and not A._rain_roof.playing
	play.call(1.0, 1.0, false)
	play.call(0.0, 0.0, false)
	t._check(mute and not A._rain.playing and not A._rain_hard.playing and not A._rain_roof.playing and A._wet == 0.0, "none in the menus nor when it has stopped")

## walks you from one spot to another by your own legs: [how far short, the lowest over the ground in the middle of the
## street, the biggest step up or down, the highest over the ground]
func _cross(t, g, from: Vector2, to: Vector2) -> Array:
	g.player.p = from
	g.player.sync()
	await t._frames(3)
	var low := 1e9
	var high := -1e9
	var step := 0.0
	var y: float = MapData.foot(g.player.p)
	for i in 900:
		var d: Vector2 = to - g.player.p
		if d.length() < 0.3:
			break
		g.player.walk(d.normalized(), 3.0)
		await t.get_tree().physics_frame
		var f: float = MapData.foot(g.player.p)
		var up: float = f - MapData.height(g.player.p)
		step = maxf(step, absf(f - y))
		y = f
		high = maxf(high, up)
		if g.player.p.distance_to(g.pasarela.p) < g.pasarela.half - 0.5:
			low = minf(low, up)
	return [g.player.p.distance_to(to), low, step, high]

## how many spots round the bridge stand at another height because of its deck: none while it is put away
func _unseen(B) -> int:
	var all: Array = MapData.decks
	var spots: Array = []
	for i in range(-56, 57):
		for j in range(-56, 57):
			spots.append(B.p + Vector2(i, j) * 0.25)
	var with_it: Array = spots.map(func(q): return MapData.foot(q))
	MapData.decks = all.filter(func(d): return not is_same(d, B._deck))
	var without: Array = spots.map(func(q): return MapData.foot(q))
	MapData.decks = all
	var n := 0
	for i in spots.size():
		if absf(with_it[i] - without[i]) > 0.0001:
			n += 1
	return n

## the red-and-white bridge by the square: a quarter turn across the street when the water comes (pasarela.gd)
class Water:
	var deep := 0.0
	func hondo(p: Vector2, street := false) -> float:      # (as crecida.gd: over the deck it is dry, unless the street itself is asked for)
		return deep if street or MapData.foot(p) < MapData.height(p) + 0.3 else 0.0

func _bridge(t, g) -> void:
	var B = g.pasarela
	var gone := []                              # (the cars standing there, elsewhere for the test)
	for c in g.cars:
		if (c.p as Vector2).distance_to(B.p) < 14.0:
			gone.append([c, c.p, c.h])
			c.place(B.p + B.u * 60.0, c.h)
	var turn := func(wet: bool, secs: float):
		g._rain_left = 1e9
		g.raining = wet
		for i in range(int(secs * 20.0)):
			g._rain_left = 1e9
			g._weather_tick(0.05)
	var water := Water.new()
	var had = g.crecida
	g.crecida = water
	turn.call(false, 8.0)
	t._check(B.down == 0.0 and absf(rad_to_deg(absf(wrapf(B._span.rotation.y, -PI, PI))) - 90.0) < 1.0, "dry: along the kerb, a quarter turn away (%.1f)" % rad_to_deg(B._span.rotation.y))
	water.deep = 0.1
	turn.call(true, 3.0)
	t._check(B.down > 0.3 and B.down < 0.7 and _unseen(B) == 0, "half way round nobody stands on it yet (%.2f)" % B.down)
	turn.call(true, 5.0)
	t._check(_unseen(B) > 50, "its deck is there once it is across")
	t._check(B.down == 1.0 and absf(B._span.rotation.y) < 0.001 and MapData.foot(B.p) > MapData.height(B.p) + 0.5, "rain: across the street, and walked over")
	var was_at: Vector2 = g.player.p
	var people: Array = t._clear_walkers(B.p, 30.0)
	var far_end: Vector2 = B.p - B.across * (B.half + 1.8)
	var near_end: Vector2 = B.p + B.across * (B.half + 0.5)
	for way in [[far_end, near_end, "from the far pavement to the square"], [near_end, far_end, "and back"]]:
		var got: Array = await _cross(t, g, way[0], way[1])
		t._check(got[0] < 0.5 and got[1] > B.DECK - 0.1 and got[2] < 0.3, "the bridge is walked %s: %.2f m short of the end, never lower than %.2f m over the street, no step of more than %.2f m" % [way[2], got[0], got[1], got[2]])
	t._check(g.traffic.is_closed(B.seg.na, B.seg.nb) and not B._shape.disabled, "closed to cars meanwhile")
	t._check((g.ON_FOOT_MASK & B._solid.collision_layer) == 0 and (g.cars[0].collision_mask & B._solid.collision_layer) != 0, "it stops cars and nobody on foot, whichever seat they play from")
	var around: Array = g.traffic.route_nodes(MapData.nodes[B.seg.na], MapData.nodes[B.seg.nb])
	t._check(around.size() > 2, "and the way from one side to the other goes round it (%d corners)" % around.size())
	var others: Dictionary = g.traffic.closed      # (a race puts its own list of streets, and gives the old one back)
	g.traffic.closed = {}
	t._check(g.traffic.is_closed(B.seg.na, B.seg.nb), "with a race on too")
	g.traffic.closed = others
	turn.call(false, 8.0)
	t._check(B.down == 1.0, "it has stopped raining and there is still water: it stays")
	water.deep = 0.0
	turn.call(false, 8.0)
	t._check(B.down == 0.0 and not g.traffic.is_closed(B.seg.na, B.seg.nb) and B._shape.disabled and MapData.foot(B.p) < MapData.height(B.p) + 0.3, "drained: back to the kerb and the street open")
	t._check(g.traffic.route_nodes(MapData.nodes[B.seg.na], MapData.nodes[B.seg.nb]).size() == 2, "and the straight way is the way again")
	t._check(_unseen(B) == 0, "put away it leaves no floor behind, neither across the street nor where it lies")
	var street: Array = await _cross(t, g, B.p + B.u * 5.0, B.p - B.u * 5.0)
	t._check(street[0] < 0.5 and street[3] < 0.3, "and one walks down the street through where it was, on the ground (%.2f m short, %.2f m up at most)" % [street[0], street[3]])
	t._restore_walkers(people)
	g.player.p = was_at
	g.player.sync()
	g.traffic.parade[B._key] = true
	turn.call(true, 8.0)
	t._check(B.down == 0.0, "not across a parade")
	g.traffic.parade.erase(B._key)
	turn.call(true, 8.0)
	g._dry_up()
	t._check(B.down == 0.0 and B._shape.disabled and g.rain == 0.0 and g.road_wet == 0.0 and not g._rain_fx.emitting and not g.traffic.is_closed(B.seg.na, B.seg.nb) and MapData.foot(B.p) < MapData.height(B.p) + 0.3,
		"back to the title in the rain: the next game starts dry, with the bridge put away")
	var one = g.cars[0]
	var was: Vector2 = one.p
	var turned: float = one.h
	var going: bool = one.running
	one.running = true
	one.place(B.p, atan2(B.u.x, B.u.y))
	turn.call(true, 5.0)
	var waits: bool = B.down == 0.0
	one.place(was if was.distance_to(B.p) > 20.0 else B.p + B.u * 60.0, turned)
	turn.call(true, 8.0)
	t._check(waits and B.down == 1.0, "it waits for a car that is under it")
	turn.call(false, 8.0)
	one.running = false
	one.place(B.p, atan2(B.u.x, B.u.y))
	turn.call(true, 9.0)
	t._check(B.down == 1.0 and B._in_the_way() == null and g.cars.has(one) and (one.p as Vector2).distance_to(B.p) < 80.0, "one left parked there is moved up the street, not lost (%.0f m)" % (one.p as Vector2).distance_to(B.p))
	one.place(was if was.distance_to(B.p) > 20.0 else B.p + B.u * 60.0, turned)
	one.running = going
	turn.call(false, 8.0)
	g.crecida = had
	for row in gone:
		row[0].place(row[1], row[2])

## a shower on the day of the parade falls the day after
class Kings:
	const KEY := "recuerdo_activo"
	class Floats:
		var active := false
		var day := true
		func scheduled(_today, _rec) -> bool:
			return day
	var parade = Floats.new()
	var today := 105

func _parade(t, g) -> void:
	var was := [g.recuerdos, g.day_n, g.stats.get("lluvia"), g.clock, g._rain_left, g.raining]
	var fake := Kings.new()
	g.recuerdos = fake
	g.day_n = 20
	g._rain_left = 0.0
	g.clock = 15.0
	g.stats["lluvia"] = [20, 11.0, 16.0]
	var dry: bool = not g._rain_today() and g.stats["lluvia"] == [20, 0.0, 0.0]
	fake.parade.day = false
	g.day_n = 21
	var after: bool = g._rain_today() and g.stats["lluvia"] == [21, 11.0, 16.0] and not g.stats.has("lluvia_mañana")
	t._check(dry and after, "a shower on the day of the parade falls the day after, at its same hours (%s, %s)" % [dry, after])
	fake.parade.day = true
	g.stats["lluvia"] = [21, 7.5, 11.0]
	g.clock = 9.0
	t._check(g._rain_today(), "one that is over long before the parade stays where it was")
	g.recuerdos = was[0]
	g.day_n = was[1]
	if was[2] != null:
		g.stats["lluvia"] = was[2]
	else:
		g.stats.erase("lluvia")
	g.stats.erase("lluvia_mañana")
	g.clock = was[3]
	g._rain_left = was[4]
	g.raining = was[5]

## the sky of that day (tormenta.gd): grey little by little before the first drop, flashes only at the hardest of it
func _sky(t, g) -> void:
	var S = g.tormenta
	var T = load("res://scripts/tormenta.gd")
	var steps := []
	for h: float in [8.4, 9.0, 9.5, 9.95, 12.0, 14.0, 14.5, 15.1]:
		steps.append(snappedf(T.cloud_at(h, 10.0, 14.0), 0.01))
	t._check(steps[0] == 0.0 and steps[1] > 0.0 and steps[1] < steps[2] and steps[2] < steps[3] and steps[3] == 1.0 and steps[5] == 1.0 and steps[6] < 1.0 and steps[7] == 0.0, "it clouds over before the rain and clears after it %s" % [steps])
	var had := [g.indoors, g.inside_of]
	var open_air := Node.new()
	open_air.set_script(load("res://scripts/prueba_al_aire.gd"))
	g.indoors = true
	g.inside_of = open_air
	var outside: bool = not g.under_roof()
	g.inside_of = null
	t._check(outside and g.under_roof(), "it rains in a set open to the sky, and not in the others")
	var mm = g.world.mercamona                  # (its car park runs in under the shop)
	var dry: Vector3 = mm.transform * Vector3(60.0, mm.yl + 1.6, -30.0)
	t._check(mm.covered(dry) and not mm.covered(mm.transform * Vector3(60.0, mm.yl + 1.6, -60.0)) and not mm.covered(dry + Vector3.UP * 9.0),
		"nor in the part of Mercamona's car park that is under the shop, and it does in the rest and on its roof")
	Ambience._shot("trueno_0", -60.0, 1.0)
	for k in 4:
		Ambience._shot("dog_%d" % k, -60.0, 1.0)
	t._check(String(Ambience._boom.stream.resource_path).contains("trueno_0") or Ambience._boom.stream == Ambience._stream("trueno_0", false), "and four dogs do not cut the thunder short")
	g.indoors = had[0]
	g.inside_of = had[1]
	g.indoors = true
	g.inside_of = open_air                      # (a cloudy day in there: the fog must not grow each time the sky is painted)
	S.cloud = 1.0
	var fog := []
	for i in range(12):
		g._apply_sky()
		fog.append(g.env.fog_density)
	t._check(absf(float(fog[11]) - float(fog[1])) < 0.0001, "nor does the fog thicken in there on a cloudy day (%.4f, %.4f)" % [fog[1], fog[11]])
	S.cloud = 0.0
	g.indoors = had[0]
	g.inside_of = had[1]
	open_air.free()
	t._check(T.cloud_at(12.0, 0.0, 0.0) == 0.0 and T.hard_at(12.0, 0.0, 0.0) == 0.0, "a dry day has none of it")
	t._check(T.hard_at(10.2, 10.0, 14.0) == 0.0 and T.hard_at(12.1, 10.0, 14.0) > 0.99 and T.hard_at(13.9, 10.0, 14.0) == 0.0, "it falls hardest in the middle")
	g.day_n = 7
	g._rain_left = 0.0
	g.stats["lluvia"] = [7, 10.0, 14.0]
	var seen := {}
	for h: float in [8.0, 9.4, 9.9, 12.1]:
		g.set_time(h)
		S.reset()
		g._weather_tick(6.0)
		g._apply_sky()
		if h == 9.9:                            # (the same hour of a dry day, to compare)
			S.cloud = 0.0
			g._apply_sky()
			seen["dry"] = {"sun": g.sun.light_energy, "sat": g.sky_mat.sky_top_color.s}
			S.cloud = 1.0
			g._apply_sky()
		seen[h] = {"sun": g.sun.light_energy, "sat": g.sky_mat.sky_top_color.s, "rain": g.raining}
	t._check(seen[9.9]["sun"] < seen["dry"]["sun"] * 0.6 and seen[9.9]["sat"] < seen["dry"]["sat"] * 0.6 and seen[9.4]["sat"] < seen[8.0]["sat"] and seen[9.9]["sat"] < seen[9.4]["sat"], "the sun weakens and the blue goes: %s" % [seen])
	t._check(not seen[9.9]["rain"] and seen[12.1]["rain"], "all of that with no drop fallen yet")
	# painting again and again does not add up (the fog, the shade)
	var one := [g.env.fog_density, g.env.ambient_light_energy, g.sun.light_energy]
	for i in range(20):
		g._apply_sky()
	t._check(absf(g.env.fog_density - one[0]) < 0.00001 and absf(g.env.ambient_light_energy - one[1]) < 0.001 and absf(g.sun.light_energy - one[2]) < 0.001, "painted twenty times it is the same sky")
	# two minutes at the hardest: a few flashes, well apart
	S.bolts = 0
	S._wait = 5.0
	for i in range(1200):
		g.clock = 12.1
		g.tormenta.tick(0.1, g.stats["lluvia"])
	t._check(S.bolts >= 2 and S.bolts <= 6, "now and then a flash, no more (%d in two minutes)" % S.bolts)
	var base: float = S._amb
	t._check(S._bolt != null and S._warm == 0, "the bolt was made and drawn once with the town")
	S.strike(true)
	var top := 0.0
	var beats := 0
	var before := 0.0
	var rising := false
	for i in range(100):
		var f: float = T.beat(i * 0.01)
		top = maxf(top, f)
		if f > before + 0.001 and not rising:
			beats += 1
			rising = true
		elif f < before - 0.001:
			rising = false
		before = f
	t._check(beats == 2 and top < 1.2, "each flash is two soft beats (%d, %.2f)" % [beats, top])
	S._process(0.3)
	t._check(g.env.ambient_light_energy > base and S._bolt != null and S._bolt.visible, "it lights the town and the bolt shows")
	S._process(1.0)
	t._check(is_equal_approx(g.env.ambient_light_energy, base) and g.env.background_energy_multiplier == 1.0 and not S._bolt.visible, "and leaves nothing behind")
	for i in range(2):
		t._check(ResourceLoader.exists("res://assets/audio/trueno_%d.wav" % i), "thunder %d is there" % i)
	if DisplayServer.get_name() != "headless":
		await _pictures(t, g)

func _pictures(t, g) -> void:
	t.shots = true
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	cam.fov = 65.0
	for v: Array in [["av", Vector2(66, 187), 1.7, Vector2(111, 265), 9.0], ["pl", Vector2(236, 96), 1.8, Vector2(180, 84), 6.0], ["al", Vector2(75, 150), 22.0, Vector2(95, 235), 14.0]]:
		cam.position = Vector3(v[1].x, MapData.height(v[1]) + v[2], v[1].y)
		cam.look_at(Vector3(v[3].x, MapData.height(v[3]) + v[4], v[3].y))
		for row: Array in [["1", 14.4], ["2", 15.2], ["3", 15.9], ["4", 16.3], ["5", 18.0], ["6", 20.6]]:
			# _shot resumes after drawing. Move the clouds on a physics frame.
			await g.get_tree().physics_frame
			g.stats["lluvia"] = [7, 16.0, 20.0]
			g.set_time(row[1])
			g.tormenta.reset()
			g._weather_tick(6.0)
			g._apply_sky()
			g.sky_fx._place_clouds(cam.position)
			g.clock_hold = true
			await t._shot("lluvia_%s_%s" % [v[0], row[0]])
			if row[0] == "5":
				g.tormenta.strike(true)
				g.tormenta.set_process(false)          # (held at the brightest of it)
				var bolt: Node3D = g.tormenta._bolt      # (straight ahead, over the end of the street)
				var ahead: Vector3 = -cam.global_basis.z
				var flat := Vector3(ahead.x, 0.0, ahead.z).normalized()
				bolt.global_position = Vector3(cam.global_position.x, bolt.global_position.y, cam.global_position.z) + flat.rotated(Vector3.UP, -0.1) * 800.0
				g.tormenta._flash = 0.27
				g.tormenta._process(0.0)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				t.get_viewport().get_texture().get_image().save_png("res://shots/lluvia_%s_rayo.png" % v[0])
				g.tormenta.set_process(true)
	g.clock_hold = false
	cam.queue_free()
