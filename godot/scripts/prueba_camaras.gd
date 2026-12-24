extends RefCounted
## Two cameras seen wrong on a phone with 0.6.2 (23 Dec 2026): the opening's flight, nearly white in the phone's fog, and
## the one behind you when a motorbike throws you off in a narrow street, seen inside a house.
const Salto = preload("res://scripts/prueba_saltomoto.gd")
const PLACES := [Vector2(-91.4,141.1), Vector2(282.6,109.1), Vector2(207.6,187.6), Vector2(-298.0,-243.7), Vector2(54,-239),
	Vector2(-160,60), Vector2(20,150), Vector2(-40,-90), Vector2(120,40), Vector2(-220,120)]
const Parts = preload("res://scripts/parts.gd")
var salto := Salto.new()

## a house or a wall between your head and the camera, looked at both ways (a ray from inside a house does not see its walls)
func _behind_wall(g) -> bool:
	var head: Vector3 = g.player.global_position + Vector3.UP * 1.6
	return not g._shot_open(g.get_world_3d().direct_space_state, head, g.cam.global_position)

func _photo(t, key: String) -> void:
	if not t.shots:
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/camaras_%s.jpg" % key, 0.85)

func _flight(t, g, kind: String) -> void:
	Settings.lean_force = 1 if kind == "lean" else 0
	g.apply_graphics()
	var reach := INF
	if g.env.fog_mode == Environment.FOG_MODE_DEPTH:
		reach = g.env.fog_depth_begin
	if kind == "lean" and t.shots:                # (as it was in 0.6.2, to compare: the fog's start out of the way while the shots are made)
		g.player.p = g._home_pavement
		g.env.fog_depth_begin = 1e9
		g._start_flyover()
		g.env.fog_depth_begin = reach
		for i in g._fly_shots.size():
			g.dlg["i"] = i
			await t._frames(3)
			await _photo(t, "antes_h_%d_a" % i)
			g._fly_t = 9.0
			await t._frames(3)
			await _photo(t, "antes_h_%d_b" % i)
		g.dlg = null
	for story in [true, false]:
		g.chavisca = not story
		g.player.p = g._home_pavement
		g.player.sync()
		if story:
			g._start_flyover()
		else:
			g._start_chavisca_flyover()
		var far := 0.0
		for sh in g._fly_shots:
			for i in 2:
				far = maxf(far, (sh[i] as Vector3).distance_to(sh[2]))
		print("CAMARAS vuelo ", kind, " ", "historia" if story else "golismeo", " lejos ", snappedf(far, 0.1), " niebla desde ", reach)
		t._check(far <= reach + 0.1, "every shot of the flight within the fog's start (%s)" % kind)
		if kind == "pc" and story:
			t._check(far > 200.0, "on a computer the flight starts as far out as before")
		for i in g._fly_shots.size():
			g.dlg["i"] = i
			await t._frames(3)
			await _photo(t, "vuelo_%s_%s_%d_a" % [kind, "h" if story else "g", i])
			g._fly_t = 9.0
			await t._frames(3)
			await _photo(t, "vuelo_%s_%s_%d_b" % [kind, "h" if story else "g", i])
		g.dlg = null
		g.hud.dlg_slot.visible = false
		g.hud.cine(false)
	g.chavisca = false
	g.phase = "free"
	Settings.lean_force = -1
	g.apply_graphics()

func _crash(t, g, n: int, way: String) -> Array:
	var r = g.recadera
	var road: Dictionary = MapData.nearest_road(PLACES[n])
	var p: Vector2 = road["p"]
	var u: Vector2 = road["u"]
	var h := atan2(u.y, -u.x) if way == "recto" else atan2(u.x, u.y)
	salto._mount(t, g, mini(12, r.bikes.size() - 1), p, h, 0.0)
	for k in 90:                                 # (the camera where it goes by itself, before anything happens)
		await g.get_tree().physics_frame
	var was: int = r.thrown
	var hidden := [0, 0, 0, 0, 0]                    # frames behind a wall: before, after being thrown; frames after; longest run
	var run := 0
	r.speed = 10.0
	r.ignition = 0.0
	Input.action_press("forward")
	if way == "giro":
		Input.action_press("right")
	var after := 0
	for k in 420:
		await g.get_tree().physics_frame
		await g.get_tree().process_frame
		var wall := _behind_wall(g)
		run = run + 1 if wall else 0
		hidden[3] = maxi(hidden[3], run)
		if r.thrown == was:
			hidden[4] += 1
			hidden[0] += int(wall)
			if r.riding == null:
				break
		else:
			Input.action_release("forward")
			Input.action_release("right")
			after += 1
			hidden[1] += int(wall)
			hidden[2] = after
			if after == 12:
				await _photo(t, "choque_%s_%d" % [way, n])
			if after > 100:
				break
	Input.action_release("forward")
	Input.action_release("right")
	print("CAMARAS choque ", way, " ", n, " en ", p, " calle ", snappedf(float(road.get("w", 0.0)), 0.1), " despedido ", r.thrown > was, " tapada antes ", hidden[0], "/", hidden[4], " despues ", hidden[1], "/", hidden[2], " seguidas ", hidden[3])
	r.dismount(false)
	g.player.knock_clear()
	return [r.thrown > was, hidden[1], hidden[3]]

## the ramps a fast car looks for (car.gd _ramp_launch): the short list is always the long one's, and what it saves
func _ramps(t) -> void:
	if not MapData.has_method("ramps"):
		return
	var same := func() -> bool:
		var all: Array = MapData.decks.filter(func(d): return d.has("ramp"))
		var few: Array = MapData.call("ramps")
		if all.size() != few.size():
			return false
		for i in all.size():
			if not is_same(all[i], few[i]):
				return false
		return true
	t._check(same.call() and MapData.call("ramps").size() > 5, "the list of ramps is the decks' own")
	var extra := {"o": Vector2(5000, 5000), "ax": Vector2(0, 1), "half": 2.0, "wide": 1.0, "top": 1.0, "ramp": 2.0, "low": 0.0}
	MapData.decks.append(extra)
	t._check(same.call(), "a ramp put in is in the list at once")
	MapData.decks.erase(extra)
	t._check(same.call(), "and one taken out is gone")
	var kept: Array = MapData.decks
	MapData.decks = [extra] + kept
	t._check(same.call(), "a new list of decks is seen too")
	MapData.decks = kept
	t._check(same.call(), "and the old one back")
	var dir := Vector2(0.6, 0.8)
	var n := 0
	var t0 := Time.get_ticks_usec()
	for k in 400:
		for d in MapData.decks:
			if not d.has("ramp"):
				continue
			if dir.dot(d["ax"]) < 0.35:
				continue
			n += 1
	var t1 := Time.get_ticks_usec()
	for k in 400:
		for d in MapData.call("ramps"):
			if dir.dot(d["ax"]) < 0.35:
				continue
			n -= 1
	var t2 := Time.get_ticks_usec()
	t._check(n == 0, "the same ramps looked at")
	print("CAMARAS rampas ", MapData.call("ramps").size(), " de ", MapData.decks.size(), ": ", snappedf((t1 - t0) / 400.0, 0.1), " -> ", snappedf((t2 - t1) / 400.0, 0.1), " us por coche rápido y paso")

## a smoke that is not puffing draws nothing (parts.gd still): on a phone its unfilled memory was drawn, huge and in
## impossible colours, over the street at Baja and Media (the Realme, 24 Dec 2026)
func _shown(e: CPUParticles3D) -> bool:
	return RenderingServer.multimesh_get_visible_instances(e.get_base()) != 0

func _smokes(t, g) -> void:
	if DisplayServer.get_name() == "headless":
		print("  ..    the smokes are only looked at in a window")
		return
	var fx: float = Parts.fx
	Parts.fx = 0.0
	Parts.retune(g)
	Parts.fx = 1.0                                 # (from Muy baja to a quality with smoke, as in the options)
	Parts.retune(g)
	var all: Array = g.find_children("*", "CPUParticles3D", true, false)
	var idle := all.filter(func(e): return not e.emitting)
	var wrong := idle.filter(_shown)
	t._check(idle.size() > 5 and wrong.is_empty(), "no smoke at rest is drawn (%d of %d are; %s)" % [wrong.size(), idle.size(), wrong[0].get_path() if not wrong.is_empty() else "-"])
	var e: CPUParticles3D = idle[0]
	e.amount += 1
	t._check(_shown(e), "(and one whose amount is set by hand is told: Godot shows it)")
	Parts.still(e)
	t._check(not _shown(e), "...until it is put away")
	e.emitting = true
	await t._frames(20)
	t._check(_shown(e), "one that puffs is seen")
	e.emitting = false
	await t.get_tree().create_timer(e.lifetime + 1.0).timeout
	t._check(not _shown(e), "and is gone once its last puff is")
	Parts.fx = fx
	Parts.retune(g)

func run(t, g) -> void:
	g.menu.close()
	g.phase = "free"
	g.set_time(12.25)
	g.set_rain(false, 1e9)
	g.dev_blind = true
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.player.show()
	await t._frames(8)
	_ramps(t)
	await _smokes(t, g)
	# (the measure itself: the camera put on the far side of the house you inherit must count as behind a wall)
	g.player.p = g._home_pavement
	g.player.sync()
	await t._frames(4)
	var into: Vector2 = (g.HOME_DOOR - g._home_pavement).normalized()
	g.set_physics_process(false)
	g.set_process(false)
	g.cam.global_position = g.player.global_position + Vector3(into.x * 6.0, 1.6, into.y * 6.0)
	t._check(_behind_wall(g), "a camera inside a house is told")
	g.set_physics_process(true)
	g.set_process(true)
	var thrown := 0
	var worst := 0
	for way in ["recto", "giro"]:
		for n in PLACES.size():
			var got: Array = await _crash(t, g, n, way)
			thrown += int(got[0])
			worst = maxi(worst, got[2])
	t._check(thrown >= 8, "thrown off in enough streets to tell (%d)" % thrown)
	t._check(worst <= 12, "the camera is not left behind a wall (at most %d frames on end)" % worst)
	await _flight(t, g, "lean")
	await _flight(t, g, "pc")
