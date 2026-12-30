extends Node
## --selftest --android-carga. Keep the 3 MB general self-test out of the measured startup.
var g
var fails := 0

# Observe the same values the street actually receives, before this test
# node takes over from the loading board.
static func watch_progress(game, bar: ProgressBar) -> void:
	var audit := {"last": 0.0, "ordered": true, "actors": 0, "start": 100.0, "graphics": 0}
	game.set_meta("load_audit", audit)
	bar.value_changed.connect(func(value: float):
		audit.ordered = audit.ordered and value > audit.last and audit.last < 100.0
		if game._win_step == "actors":
			audit.actors += 1
			audit.start = minf(audit.start, value)
		if not game.get_viewport().disable_3d and value < 100.0:
			audit.graphics += 1
		audit.last = value)

func _ready() -> void:
	g = get_parent()
	_run.call_deferred()

func _frames(n: int) -> void:
	await get_tree().create_timer(n / 30.0).timeout

func _check(ok: bool, label: String) -> void:
	if not ok:
		fails += 1
	print(("  ok    " if ok else "  FAIL  ") + label)

func _run() -> void:
	await _frames(10)
	await _android_boot_checks()
	print("ANDROID-CARGA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
	get_tree().quit(int(fails > 0))

## Full mobile boot with the packaged caches, plus deterministic finger and failed-write cases.
## No player slot, ad, network, update check or human interaction required.
func _android_boot_checks() -> void:
	var lots = g.world.lotes
	var flags := OS.get_cmdline_user_args()
	if flags.has("--ram-3gb"):
		_check(Settings.compact_memory and ProjectSettings.get_setting("matritellus/compact_textures", false),
			"compact startup requested smaller textures")
		_check(g.siesta.skip_previews() and not g.siesta._here() and g.tormenta._warm == 0,
			"no speculative weather or shadow drawing")
		_check(g.traffic._warm.is_empty() and g.traffic._pool.is_empty(), "no hidden traffic built at launch")
		if flags.has("--sectores-visuales"):
			_check(lots.districts != null and lots.districts.misses == 0 and lots.districts.resident > 0
				and lots.districts._keep == 65.0, "compact districts ready for the first camera")
	var audit: Dictionary = g.get_meta("load_audit", {})
	_check(not audit.is_empty() and audit.ordered and audit.last == 100.0 and g._boot_bar == null,
		"street fills monotonically and reaches 100 at handover")
	_check(not audit.is_empty() and audit.start < 80.0 and audit.actors >= 10,
		"neighbours advance the street in batches before the final stretch")
	if DisplayServer.get_name() != "headless":
		_check(not audit.is_empty() and audit.graphics > 0, "first 3D frames advance the street before it fills")
	if Settings.skip_tour():
		_check(Settings.android_boot.stage == "title" and Settings.data["warm"] == "" and not g.CalentarS.needed(),
			"recovered launch reached title without claiming a completed shader tour")
	elif flags.has("--calentar"):
		_check(not audit.is_empty() and audit.graphics >= 20, "day and night passes advance the street")
	if flags.has("--compilar-carga"):
		var probe = g._load_probe
		_check(probe != null and probe.pulses > 0 and not probe.aborted and probe.max_objects == 0
			and probe.max_draws == 0 and probe.view == null and not get_viewport().disable_3d
			and get_viewport().get_camera_3d() == g.cam, "empty graphics probe released, main camera restored")
		if flags.has("--pulso-unico"):
			_check(probe != null and probe.pulses == 1, "only one graphics request before the town")
		if flags.has("--pulso-programado"):
			_check(probe != null and probe._interval_ms == 6500 and not probe._single,
				"scheduled mobile graphics requests, at least 6.5 seconds apart")
	if flags.has("--foto-envio"):
		var shop = g.world.palma_estanco.dentro
		_check(shop.photo_from_package and shop.photo_taken and shop.photo.material_override.albedo_texture.get_size() == Vector2(256, 316),
			"shop poster uses the packaged portrait")
	if flags.has("--pili-envio"):
		_check(g.pili.photo_from_package and g.pili._posters.size() == 2 and g.pili._posters.all(
			func(m): return m.albedo_texture != null and m.albedo_texture.get_size() == Vector2(124, 156)),
			"both store posters use the packaged portrait")
	if flags.has("--montaje-pausado"):
		_check(not g._continuous_load and not get_tree().paused and g._kept_modes.is_empty(), "game resumed after loading board")
	if flags.has("--vecinos-eventos"):
		_check(g._deferred_people > g.vip_crowd.size() and not g.vip_crowd.is_empty(), "sellers and ring spectators staged")
		_check(g.vip_crowd.all(func(n): return n.pending_look and n.away and not n.visible and n.inner == null), "crowd stays offstage")
	_check(lots != null and lots.cache_state == "read" and lots._fine_deferred > 0,
		"house cache read and fine details deferred")
	if OS.has_feature("mobile"):
		_check(Settings.lean() and Engine.max_fps == 30, "first mobile quality level, 30 fps cap")
	g.menu.close()
	g._after_intro()
	for i in range(1200):
		if g.phase == "press":
			break
		await get_tree().process_frame
	var tap := InputEventScreenTouch.new()
	tap.position = get_viewport().get_visible_rect().size * 0.5
	tap.pressed = true
	get_viewport().push_input(tap, true)
	_check(g.phase == "title_out", "first touch accepted when the prompt appears")
	tap.pressed = false
	get_viewport().push_input(tap, true)
	await _frames(42)
	_check(g.phase == "title" and g.menu.visible, "main menu after a single touch")
	for i in range(3000):
		if not MapData.built_holding:
			break
		await get_tree().process_frame
	_check(not MapData.built_holding and MapData.built_left == 0 and MapData._built.size() > 100000,
		"town floor complete without forced drain, %d squares, %d slices, longest %.2f ms" % [
			MapData._built.size(), MapData.built_slices, MapData.built_max_ms])
	if OS.get_cmdline_user_args().has("--suelo-origen"):
		var keys: Array = MapData._built.keys()
		var floor_sha := preload("res://scripts/suelo_cache.gd").digest(var_to_bytes(keys))
		print("floor order: %s" % floor_sha.hex_encode())
		if OS.get_cmdline_user_args().has("--suelo-origen-cotejar"):
			_check(MapData._origin_errors == 0 and MapData._origin_by_source.min() > 0,
				"floor signatures matched the renderer for buildings and packaged places")
		else:
			_check(MapData._origin_used.min() > 0 and MapData._origin_tris > 0,
				"floor restored from original building and packaged geometry")
	if OS.get_cmdline_user_args().has("--envio-prueba") and lots != null:
		if OS.get_cmdline_user_args().has("--matojos-cerca"):
			var weeds = g.world.matojos
			if flags.has("--interiores-cerca"):
				_check(weeds._room_rects.has("boyo_dentro") and weeds.restored_plants, "Boyo and restored vegetation cache")
				var pending := 0
				var interiors := {}
				for room in g.world.get_children():
					if not room.has_method("_draw_interior"):
						continue
					interiors[room.get_script().resource_path.get_file().get_basename()] = true
					if not room.get("_ops").is_empty():
						pending += 1
				_check(weeds._room_rects.size() == interiors.size() and weeds._room_rects.has_all(interiors.keys()),
					"packaged indoor bounds match the world")
				_check(pending > 0, "interiors awaiting approach %d" % pending)
			_check(weeds != null and weeds._streaming and weeds.count > 0 and weeds._resident.size() < weeds._far.size(),
				"vegetation buffers retained with only nearby blocks resident")
		if OS.get_cmdline_user_args().has("--sitios-cache"):
			var pilot = load("res://scripts/sitios_cache.gd")
			var restored := 0
			for step in pilot.PLACES:
				if String(pilot.state.get(step, "")).begins_with("read in "):
					restored += 1
			_check(restored == pilot.PLACES.size(), "place pilot restored %d of %d" % [restored, pilot.PLACES.size()])
		if not OS.get_cmdline_user_args().has("--suelo-sin-cache"):
			var cached := MapData.floor_cache
			_check(cached != null and cached.hits > 0 and cached.avoided > 0, "precomputed floor used on this renderer")
		if not OS.get_cmdline_user_args().has("--telas-desde-codigo"):
			_check(lots.curtains > 0, "cloth restored with the shared wind shader")
		if lots.fine_on_disk:
			_check(lots._fine_disk_bytes > 0 and lots._fine_file != null, "fine detail file is available")
			_check(lots._fine.values().all(func(e): return e["z"].is_empty()), "no duplicate block store in memory")
		# Simulate a cut to the other side of town and back. Snapshot residency
		# immediately, before the next game tick follows the real camera again.
		var count := 0
		var errors := 0
		for eye: Vector3 in [Vector3(320, 25, 52), Vector3(-824, 25, -436), Vector3(-86, 25, -66)]:
			var start := Time.get_ticks_usec()
			lots.stream(eye, true)
			for e in lots._fine.values():
				var mi: MeshInstance3D = e["mi"]
				var d := eye.distance_to(e["c"])
				if mi.visibility_range_end <= 0.0 or d < mi.visibility_range_end:
					count += 1
					if mi.mesh == null or mi.mesh.get_aabb().get_center().distance_to(e["c"]) > 0.05:
						errors += 1
			print("detail jump: %d ms, %d squares on card" % [(Time.get_ticks_usec() - start) / 1000, lots.fine_on])
		_check(count > 0 and errors == 0, "all visible house details restored across three camera cuts")
	await preload("res://scripts/prueba_foco.gd").new().run(self)
	g.menu.close()
	g.slot = 0
	g._end_cutscene()
	await _frames(20)
	preload("res://scripts/prueba_guardado_seguro.gd").new().run(self)
	if OS.get_cmdline_user_args().has("--ruta-corta"):
		await _route()
		if flags.has("--ruta-sectores"):
			await preload("res://scripts/prueba_sectores.gd").new().run(self, g)
		if OS.get_name() == "Android" and flags.has("--comprobar-suelo"):
			await _check_android_floor()
	if flags.has("--vecinos-eventos"):
		await _event_models()
	if flags.has("--interiores-cerca"):
		await _visit_room()
	if flags.has("--ram-3gb"):
		var traffic = g.traffic
		var a := MapData.nearest_node(g.player.p)
		var b: int = MapData.neighbours(a)[0]
		for kind in ["panda", "pitufo", "grua", "tricornio"]:
			var entry: Dictionary = traffic.add(kind, 0, a, b)
			_check(traffic.list.has(entry) and entry.car.kind == kind and entry.car.visible
				and not entry.car.dozing, "on-demand traffic " + kind)
			traffic.release(entry)
			entry.car.queue_free()

func _check_android_floor() -> void:
	# Outside the timed drive. The desktop sector test does not run on mobile.
	if not is_instance_valid(g.in_car) or not is_instance_valid(g.zonas) or MapData.built_holding:
		_check(false, "street floor ready for the first wheel query")
		return
	var deadline := MapData._built_at + MapData.BUILT_AGAIN + 0.1
	while MapData.built_runs == 1 and Time.get_ticks_msec() * 0.001 < deadline:
		await get_tree().process_frame
	MapData.drawn_depth(g.in_car.p)
	var roots: int = g.world.get_child_count() + g.zonas.get_child_count()
	var cells := MapData._built.keys()
	cells.sort()
	var digest := preload("res://scripts/suelo_cache.gd").digest(var_to_bytes(cells))
	print("floor coverage: ", digest.hex_encode(), " runs ", MapData.built_runs, " roots ", roots)
	_check(MapData.built_runs == 1 and MapData._built_n == roots and is_instance_valid(g.zonas._wind)
			and MapData.built_left == 0 and cells.size() > 100000, "stable street floor after first drive")

func _visit_room() -> void:
	var visited := 0
	for room in g.world.get_children():
		if not room.has_method("_draw_interior"):
			continue
		var script_name: String = room.get_script().resource_path.get_file().get_basename()
		if script_name not in ["merkocarry_dentro", "noche_dentro"]:
			continue
		# Simulate a hard cut with no approach frames, under the same condition
		# as the actual first frame after changing to an interior.
		var previous = g.inside_of
		g.inside_of = room
		var complete: bool = room._watch_interior()
		g.inside_of = previous
		_check(complete and room._ops.is_empty() and room._pending.is_empty(), "direct interior " + script_name)
		visited += 1
		await get_tree().process_frame
	_check(visited == 2, "both indoor checkpoints found")

func _event_models() -> void:
	# Run after all frame samples. A direct load into market day or a boxing
	# match must create everyone even when no approach frame was available.
	var market = g.eventos.get_event("mercao")
	var count: int = g.npcs.size()
	var start := Time.get_ticks_usec()
	market._staff(true)
	var end := Time.get_ticks_usec()
	var ready: bool = not market.people.is_empty()
	for e in market.people:
		var n = e["n"]
		ready = ready and _complete(n) and not n.away and n.visible
	_check(ready, "market ready on direct arrival")
	market._staff(false)
	_check(market.people.all(func(e): return e["n"].away and not e["n"].visible), "market closed again")
	await get_tree().process_frame
	var before := Time.get_ticks_usec()
	for fan in g.vip_crowd:
		fan.prepare_appearance()
	var fan_us := Time.get_ticks_usec() - before
	_check(g.vip_crowd.all(func(n): return _complete(n) and n.away and not n.visible), "spectators ready offstage")
	_check(g.npcs.size() == count, "actor list remained stable")
	print("actors: arrival %d sellers %.2f ms, %d fans %.2f ms" % [
		market.people.size(), (end - start) * 0.001, g.vip_crowd.size(), fan_us * 0.001])

func _complete(n) -> bool:
	if n.pending_look or n.inner == null or n.neck == null or n._fl == null or n._hr == null:
		return false
	var body = n.inner
	var children: int = n.get_child_count()
	n.prepare_appearance()
	# head_ball deliberately omits a sphere if the capsule already covers
	# the head (short villagers). Compare to a completely built twin.
	var twin = load("res://scripts/npc.gd").new()
	twin.merge_ok = n.merge_ok
	twin.setup(n.look_data)
	twin.visible = false
	add_child(twin)
	twin.head_ball()
	var matching: bool = is_equal_approx(twin.head_r, n.head_r) and twin.get_child_count() == children
	twin.free()
	return matching and n.inner == body and n.get_child_count() == children and n.look == n.look_data

# Small render smoke test in this disposable process only. Exercise a first
# step, a turn on foot, a drive and a night view. Count late pipeline builds
# separately from frame time (a slow frame can have many other causes).
func _route() -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.set_time(11.0)
	g.set_rain(false, 1e9)
	var street: Dictionary = g.places["tanatorio"]
	var start: Vector2 = street["p"] - street["u"] * 60.0
	g.player.p = start
	g.player.sync()
	g.player.reset_physics_interpolation()
	g.cam_yaw = atan2(street["u"].x, street["u"].y)
	var finger := preload("res://scripts/prueba_foco.gd").new()
	finger.vp = get_viewport()
	Touch._show(true)
	Touch._context_tick()
	var stick := Vector2(220, 280)
	var since := Time.get_ticks_usec()
	finger._tap(1, stick, true)
	finger._drag(1, stick + Vector2.UP * 85.0)
	var held := Input.is_action_pressed("forward")
	for i in 45:
		await get_tree().process_frame
		if g.player.p.distance_to(start) >= 0.1:
			break
	var moved: float = g.player.p.distance_to(start)
	print("route: first step %d ms, %.2f m" % [(Time.get_ticks_usec() - since) / 1000, moved])
	finger._tap(1, stick, false)
	_check(held and moved >= 0.1 and not Input.is_action_pressed("forward"), "touch moves the player, then releases")
	await _leg("walk", 45, TAU / 45.0)
	var c = g.paca_car
	if g.porton.parked:
		g.porton.unpark()
	c.place(start, atan2(street["u"].x, street["u"].y))
	g._enter_car(c)
	await _frames(8)
	Touch._context_tick()
	var gas := Touch._gas_idx()
	var pedal: Vector2 = Touch._buttons[gas]["centre"] if gas >= 0 else Vector2.ZERO
	var origin: Vector2 = c.p
	if gas >= 0:
		finger._tap(2, pedal, true)
	var accelerating := Input.is_action_pressed("forward")
	await _leg("drive", 60, 0.0)
	if gas >= 0:
		finger._tap(2, pedal, false)
	var distance: float = c.p.distance_to(origin)
	_check(gas >= 0 and accelerating and distance > 0.5 and not Input.is_action_pressed("forward"),
		"accelerator moves the car %.2f m and releases" % distance)
	var plaza: Vector2 = MapData.nearest_road(MapData.poi("Plaza del Ayuntamiento"))["p"]
	if OS.get_cmdline_user_args().has("--ruta-plaza"):
		# Change location and time separately. Repeat the same turn at night.
		c.place(plaza, 0.3)
		await _leg("plaza", 45, TAU / 45.0)
		var t0 := Time.get_ticks_usec()
		g.set_time(23.0)
		print("route: set night %.2f ms" % ((Time.get_ticks_usec() - t0) * 0.001))
		await _leg("night", 45, TAU / 45.0)
		await _leg("repeat", 45, TAU / 45.0)
	else:
		g.set_time(23.0)
		c.place(plaza, 0.3)
		await _leg("night", 45, TAU / 45.0)
	if OS.get_cmdline_user_args().has("--barrios"):
		var districts = g.world.lotes.districts
		_check(districts != null and districts.resident < districts.blocks.size() and districts.misses == 0,
			"partial house residency without failed reads")
		if districts != null:
			districts.report()
			var visible := 0
			var missing := 0
			for view in [[Vector3(-140, 265, -24)], [Vector3(575, 265, -591)], [Vector3(-750, 260, 350), Vector3(575, 265, -591)]]:
				var at := Time.get_ticks_usec()
				districts.update(view)
				print("walls: cut %.2f ms, %d loaded" % [(Time.get_ticks_usec() - at) * 0.001, districts.resident])
				for block in districts.blocks.values():
					for eye: Vector3 in view:
						if districts.distance(block.rect, eye) > 0.0:
							continue
						for mi: MeshInstance3D in block.nodes:
							visible += 1
							if mi.mesh == null or mi.material_override == null:
								missing += 1
			_check(visible > 0 and missing == 0, "walls present on cuts and two views, %d inspected" % visible)
			g._house_views()

func _leg(label: String, frames: int, turn: float) -> void:
	var samples := PackedInt64Array()
	var streaming_us := 0
	var stream_peak := 0
	var districts = g.world.lotes.districts
	var before: int = g.pipelines_made()
	var draw := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)
	var start := Time.get_ticks_usec()
	var last := start
	var idle := false
	for i in frames:
		# Touching the controls regularly keeps the idle camera from taking
		# over during the two rotations of the stationary car.
		if OS.get_cmdline_user_args().has("--ruta-plaza") and turn != 0.0:
			g._reset_car_idle()
		g.cam_yaw += turn
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		samples.append(now - last)
		idle = idle or g._car_idle_on
		last = now
		if districts != null:
			streaming_us += districts.last_us
			stream_peak = maxi(stream_peak, districts.last_us)
	if OS.get_cmdline_user_args().has("--ruta-plaza"):
		_check(not idle, "no standby camera during " + label)
	if districts != null:
		print("walls: %s %.2f ms, peak %.2f ms, %d resident" % [
			label, streaming_us * 0.001, stream_peak * 0.001, districts.resident])
	samples.sort()
	print("route: %s %d frames in %d ms, p50 %.2f p95 %.2f max %.2f ms, %d pipelines, %d draw" % [
		label, frames, (last - start) / 1000, samples[(frames - 1) / 2] / 1000.0,
		samples[ceili(0.95 * frames) - 1] / 1000.0, samples[-1] / 1000.0,
		g.pipelines_made() - before,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW) - draw])
