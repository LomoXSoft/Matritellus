extends RefCounted

## PC only. The runner has already exercised the accelerator in _route().
## Here a fixed distance per rendered frame reproduces the same sector crossings
## even when two builds differ in GPU time, steering or traffic.
const STREET := [
	Vector2(-142.3, -23.1), Vector2(-148.4, 0.7), Vector2(-140.1, 2.1),
	Vector2(-108.6, -0.3), Vector2(-93.4, -1.7), Vector2(-85.9, -1.9),
	Vector2(-81, -1.7), Vector2(-36.1, 9.5), Vector2(-18.4, 13.5),
	Vector2(-10.2, 15.2), Vector2(-2.6, 17), Vector2(0.9, 18.1),
	Vector2(10.8, 22.2), Vector2(69.7, 47.5), Vector2(74, 49.3),
	Vector2(79.9, 51.2), Vector2(113.4, 60.6), Vector2(113.1, 68.9),
	Vector2(113, 74.1), Vector2(112.7, 106.1), Vector2(118.6, 106.1),
	Vector2(131, 108.3), Vector2(143.6, 111.5), Vector2(187.3, 123.9)
]
const STEPS := 672
const CUTS := [Vector2(575, -591), Vector2(-750, 350), Vector2(-142.3, -23.1)]
var _path := Curve2D.new()
var _eye := Camera3D.new()
var _missing := 0
var _inspected := 0
var _reference_hits: Array = []
var _sites_seen := 0
var _sites_failed := 0
var _free := OS.get_cmdline_user_args().has("--fps-libres")
var _timed := _free or OS.get_cmdline_user_args().has("--ruta-tiempo")
var _probes
var _physics_start := 0
var _hitches := []

func _physics_begin() -> void:
	if _physics_start == 0:
		_physics_start = Time.get_ticks_usec()

func run(runner, g) -> void:
	var vp: Viewport = runner.get_viewport()
	var main := vp.get_camera_3d()
	var c = g.in_car
	if OS.has_feature("mobile") or DisplayServer.get_name() == "headless" or c == null or main == null:
		runner._check(false, "sector test needs desktop rendering and a seated driver")
		_eye.free()
		return
	for p: Vector2 in STREET:
		_path.add_point(p)
	var saved := {
		"car": c.global_transform, "freeze": c.freeze, "velocity": c.linear_velocity,
		"spin": c.angular_velocity, "clock": g.clock, "hold": g.clock_hold,
		"mark": g._auto_mark, "yaw": g.cam_yaw, "pos": g.cam_pos, "look": g.cam_look,
		"idle_t": g._car_idle_t, "idle": g._car_idle_on, "shot": g._idle_shot,
		"look_idle": g._look_idle, "camera": main.global_transform, "player": g.player.p
	}
	g.clock_hold = true
	c.freeze = true
	_eye.fov = main.fov
	_eye.keep_aspect = main.keep_aspect
	_eye.near = main.near
	_eye.far = main.far
	_eye.environment = main.environment
	_eye.cull_mask = main.cull_mask
	_eye.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	runner.add_child(_eye)
	_eye.global_transform = main.global_transform
	_eye.make_current()
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	await runner.get_tree().physics_frame
	var baseline := _collisions(c)
	var original_cap := Engine.max_fps
	var original_sync := DisplayServer.window_get_vsync_mode()
	if _free:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	runner._check(baseline[0] == STREET.size() and baseline[1] > 0,
		"sector road and wall hits %s" % [baseline.slice(0, 2)])
	var old_sub = g.prof_sub
	if OS.get_cmdline_user_args().has("--perfil-picos"):
		_probes = preload("res://scripts/sondas.gd").new()
		runner.add_child(_probes)
		runner.get_tree().physics_frame.connect(_physics_begin)
		g.prof_sub = {}
	for hour: float in [11.0, 23.0]:
		g.set_time(hour)
		var tag := "day" if hour == 11.0 else "night"
		var warm_start := Time.get_ticks_usec()
		var warm_frames := 0
		while (Time.get_ticks_usec() - warm_start < 500000 if _timed else warm_frames < 30):
			await runner.get_tree().process_frame
			_pose(c, g, 0, 1)
			warm_frames += 1
		await _leg(runner, g, c, tag + "_out", 1)
		if _probes != null and OS.get_cmdline_user_args().has("--pico-breve"):
			break
		await _leg(runner, g, c, tag + "_back", -1)
		await _leg(runner, g, c, tag + "_cuts", 0)
		await runner.get_tree().physics_frame
		runner._check(_collisions(c, tag) == baseline, "same static collisions after " + tag)
		runner._check(g.in_car == c and vp.get_camera_3d() == _eye, "driver and camera retained " + tag)
	if _probes != null:
		runner.get_tree().physics_frame.disconnect(_physics_begin)
		_probes.queue_free()
		g.prof_sub = old_sub
		for hitch in _hitches:
			print("pico: ", JSON.stringify(hitch))
	if _free:
		Engine.max_fps = original_cap
		DisplayServer.window_set_vsync_mode(original_sync)
	if OS.get_cmdline_user_args().has("--comprobar-suelo"):
		# Outside the timed leg, check again once structural invalidation is allowed.
		var deadline := MapData._built_at + MapData.BUILT_AGAIN + 0.1
		while MapData.built_runs == 1 and Time.get_ticks_msec() / 1000.0 < deadline:
			await runner.get_tree().process_frame
		MapData.drawn_depth(c.p)
		var roots: int = g.world.get_child_count() + g.zonas.get_child_count()
		print("floor stability: runs ", MapData.built_runs, " roots ", roots, " cells ", MapData._built.size(), " at ", Time.get_ticks_msec())
		runner._check(MapData.built_runs == 1 and MapData._built_n == roots and not MapData._built.is_empty(),
			"stable street floor after first drive")
	var districts = g.world.lotes.districts
	if OS.get_cmdline_user_args().has("--sectores") or OS.get_cmdline_user_args().has("--sectores-visuales"):
		runner._check(districts != null and districts.resident < districts.blocks.size(),
			"sector streaming enabled and partial")
	if districts != null:
		runner._check(_inspected > 0 and _missing == 0 and districts.misses == 0,
			"sector meshes missing %d of %d" % [_missing, _inspected])
	if g.world.sitios_visuales != null:
		runner._check(_sites_failed == 0 and _sites_seen > 0,
			"landmark geometry %d inspected, %d missing or invalid" % [_sites_seen, _sites_failed])
	if districts != null and districts._visual and is_instance_valid(c._mirror_vp):
		var hidden: bool = c._fp_hide_head
		var other_count: int = g.other_cams.size()
		c.set_driver_head_visible(false)
		g._house_views()
		var mirrors := 0
		for mirror in [c._mirror_vp, c._side_mirror_vp]:
			if not is_instance_valid(mirror) or mirror.render_target_update_mode != SubViewport.UPDATE_ALWAYS:
				continue
			mirrors += 1
			var reflected: Camera3D = mirror.get_camera_3d()
			runner._check(reflected != null and districts._planes.has(reflected.get_frustum()),
				"active mirror covered by house streaming")
		runner._check(mirrors > 0 and g.other_cams.size() == other_count, "mirrors do not add players")
		c.set_driver_head_visible(not hidden)
		g._house_views()
	if OS.get_cmdline_user_args().has("--fotos-sectores"):
		await _photos(runner, g, c)
	c.global_transform = saved.car
	c.freeze = saved.freeze
	c.linear_velocity = saved.velocity
	c.angular_velocity = saved.spin
	c.reset_physics_interpolation()
	g.player.p = saved.player
	g.set_time(saved.clock)
	g.clock_hold = saved.hold
	g._auto_mark = saved.mark
	g.cam_yaw = saved.yaw
	g.cam_pos = saved.pos
	g.cam_look = saved.look
	g._car_idle_t = saved.idle_t
	g._car_idle_on = saved.idle
	g._idle_shot = saved.shot
	g._look_idle = saved.look_idle
	if saved.idle:
		g.hud.set_car_idle(true, c.spec.has("turbo"), g._has_autopilot(c))
	main.global_transform = saved.camera
	main.reset_physics_interpolation()
	main.make_current()
	_eye.queue_free()
	g._house_views()
	runner._check(vp.get_camera_3d() == main and c.global_transform.is_equal_approx(saved.car)
		and c.freeze == saved.freeze and is_equal_approx(g.clock, saved.clock), "sector route restored")

## Readbacks are always after timed legs and confined to the test profile.
func _photos(runner, g, c) -> void:
	var mode := "hibrida" if OS.get_cmdline_user_args().has("--luz-hibrida") else "normal"
	for i: int in [262, 440]:
		for frame in 64:
			await runner.get_tree().process_frame
			_pose(c, g, i, 1)
		await RenderingServer.frame_post_draw
		var img: Image = runner.get_viewport().get_texture().get_image()
		var path := "user://sector_%s_%d.jpg" % [mode, i]
		runner._check(img.save_jpg(path, 0.94) == OK, "saved " + path)

func _pose(c, g, i: float, direction: int) -> void:
	g._reset_car_idle()
	if direction == 0:
		var point: Vector2 = CUTS[int(i) >> 5]
		var at: Vector3 = MapData.at(point, 5.0)
		_eye.look_at_from_position(at, at + Vector3(1 if int(i) % 32 < 16 else -1, -0.25, 0))
		return
	var length := _path.get_baked_length()
	var d := length * (i if direction > 0 else STEPS - i) / STEPS
	var pos := _path.sample_baked(d)
	var ahead := (_path.sample_baked(minf(length, d + 4.0)) - _path.sample_baked(maxf(0, d - 4.0))).normalized() * direction
	var heading := atan2(ahead.x, ahead.y)
	c.place(pos, heading)
	g.cam_yaw = heading
	_eye.look_at_from_position(MapData.at(pos - ahead * 5.0, 3.2), MapData.at(pos + ahead * 3.0, 1.1))

func _leg(runner, g, c, label: String, direction: int) -> void:
	var rid: RID = runner.get_viewport().get_viewport_rid()
	var districts = g.world.lotes.districts
	var n := STEPS + 1 if direction != 0 else CUTS.size() * 32
	var samples := PackedFloat64Array()
	var gpu := 0.0
	var calls := 0
	var peak := 0
	var peak_context := {}
	var over := 0
	var cuts := []
	var announced := direction == 0 and OS.get_cmdline_user_args().has("--cortes-previstos")
	var waits_before: int = districts.waits if districts != null else 0
	var prefetched_before: int = districts.snapshot().prefetched if districts != null else 0
	var stream_peak := 0
	var wait_ms := []
	await RenderingServer.frame_post_draw
	var start := Time.get_ticks_usec()
	var last := start
	var i := 0
	var next_audit := 0
	var stage := 0
	var stage_start := start
	var cpu := 0.0
	var ticks := Engine.get_physics_frames()
	var previous_ticks := ticks
	var sync := DisplayServer.window_get_vsync_mode()
	var cap := Engine.max_fps
	var last_tick: int = g.tick_us
	var floors := MapData.built_runs
	while true:
		if _probes != null:
			_physics_start = 0
			_probes.reset()
			g.prof_sub.clear()
		await runner.get_tree().process_frame
		var before_pose := Time.get_ticks_usec()
		if _probes != null:
			if before_pose - last >= 40000 or floors != MapData.built_runs:
				var single: bool = _probes.ticks == 1
				var pieces := {}
				for key in g.prof_sub:
					if not key.begins_with("#") and g.prof_sub[key] >= 1000:
						pieces[key] = g.prof_sub[key]
				_hitches.append({"leg":label, "frame":i, "elapsed_us":before_pose-start,
					"tick_id": Engine.get_physics_frames(), "floor_runs":MapData.built_runs, "new_floor":floors != MapData.built_runs,
					"floor_ms":MapData.built_ms, "floor_cells":MapData._built.size(),
					"gap_us":before_pose-last, "until_physics_us":_physics_start-last if _physics_start else -1,
					"callbacks_us":_probes.phys_us, "game_us":g.tick_us-last_tick, "ticks":_probes.ticks,
					"after_callbacks_us":before_pose-_probes._p0-_probes.phys_us if single else -1,
					"parts_ms":g.prof.duplicate() if g.prof is Dictionary else {}, "sub_us":pieces})
			last_tick = g.tick_us
			floors = MapData.built_runs
		# Normalise distance by elapsed time, not by the number of frames drawn.
		# A slow frame may skip metres, but must never skip a camera cut.
		var step := float(i)
		var changed := i % 16 == 0
		if _timed:
			if direction != 0:
				step = minf(STEPS, (last - start) * 0.000060)
			else:
				changed = i == 0 or (last - stage_start) * 60 >= 16000000
				if changed and i > 0:
					stage += 1
					stage_start = last
				step = stage * 16.0
		_pose(c, g, step, direction)
		if announced and changed and districts != null:
			if districts._visual:
				var shot := (int(step) >> 4) + 1
				if shot < CUTS.size() * 2:
					var next := MapData.at(CUTS[shot >> 1], 5.0)
					districts.anticipate(next, next + Vector3(1 if shot % 2 == 0 else -1, -0.25, 0))
				else:
					districts.anticipate()
			elif int(step) % 32 == 0:
				var following := (int(step) >> 5) + 1
				districts.anticipate(MapData.at(CUTS[following], 5.0) if following < CUTS.size() else Vector3.INF)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		var ms := (now - last) * 0.001
		last = now
		samples.append(ms)
		var ticks_now := Engine.get_physics_frames()
		if i == 0 or ms > samples[peak]:
			peak = i
			# The waiting interval includes physics and pacing. Neither interval
			# isolates GPU time. Record camera coordinates even for instant cuts.
			var eye := _eye.global_position
			var after_pose_ms := (now - before_pose) * 0.001
			peak_context = {"x": eye.x, "z": eye.z, "step": step,
				"physics_ticks": ticks_now - previous_ticks, "before_pose_ms": ms - after_pose_ms,
				"pose_to_draw_ms": after_pose_ms, "wall_us": districts.last_us if districts != null else 0,
				"fine_blocks": g.world.lotes.fine_on}
		previous_ticks = ticks_now
		if ms > 1000.0 / 60.0:
			over += 1
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		calls += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		if districts != null:
			stream_peak = maxi(stream_peak, districts.last_us)
			if direction != 0 and step >= next_audit:
				_audit(districts)
				next_audit += 16
		if direction == 0 and changed:
			cuts.append(ms)
			if districts != null:
				wait_ms.append(districts.last_us / 1000.0)
				_audit(districts)
		i += 1
		if not _timed:
			if i >= n:
				break
		elif direction != 0:
			if step >= STEPS:
				break
		elif stage == CUTS.size() * 2 - 1 and (last - stage_start) * 60 >= 16000000:
			break
	n = samples.size()
	if _timed:
		runner._check(cap == (0 if _free else 60) and Engine.max_fps == cap and sync == DisplayServer.VSYNC_DISABLED
			and DisplayServer.window_get_vsync_mode() == sync and (direction != 0 or cuts.size() == 6),
			"sector timing and vsync " + label)
	samples.sort()
	var row := {"leg": label, "frames": n, "ms": (last - start) * 0.001,
		"window": str(runner.get_window().size), "viewport": str(runner.get_viewport().get_visible_rect().size),
		"timed": _timed, "vsync": sync, "render_cpu_ms": cpu / n,
		"ticks": Engine.get_physics_frames() - ticks, "physics_hz": Engine.physics_ticks_per_second,
		"p50_ms": samples[(n - 1) >> 1], "p95_ms": samples[ceili(0.95 * n) - 1],
		"p99_ms": samples[ceili(0.99 * n) - 1], "max_ms": samples[-1],
		"peak_index": peak, "peak_context": peak_context, "over_60hz": over, "gpu_ms": gpu / n, "draw_calls": float(calls) / n,
		"cut_ms": cuts, "sectors": districts != null, "far": _eye.far,
		"scale": runner.get_viewport().scaling_3d_scale, "cap": Engine.max_fps}
	# Snapshot after the last timed frame. Visible nodes can still be outside
	# the camera frustum. Keep this count distinct from renderer submissions.
	var shown := 0
	for actor in g.npcs:
		if is_instance_valid(actor) and actor.visible:
			shown += 1
	row["end_scene"] = {"traffic": g.traffic.list.size() if g.traffic != null else 0,
		"npcs_visible": shown, "cars": g.cars.size(),
		"primitives": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)}
	if districts != null and districts.has_method("snapshot"):
		row["snapshot"] = districts.snapshot()
		row["immediate"] = districts.waits - waits_before
		row["predicted"] = row.snapshot.prefetched - prefetched_before
		row["stream_max_ms"] = stream_peak / 1000.0
		row["cut_stream_ms"] = wait_ms
		row["announced"] = announced
		var grass = g.world.matojos.get_node_or_null("HierbaCerca") if g.world.matojos != null else null
		if grass != null:
			row["grass_hits"] = grass._prepared_hits
			if grass.has_method("snapshot"):
				row["near_grass"] = grass.snapshot()
		if g.world.matojos != null and g.world.matojos.has_method("snapshot"):
			row["plants"] = g.world.matojos.snapshot()
		if g.props != null and g.props.has_method("sector_snapshot"):
			row["street"] = g.props.sector_snapshot()
	if g.world.sitios_visuales != null:
		row["landmarks"] = g.world.sitios_visuales.snapshot()
		var audit: Dictionary = g.world.sitios_visuales.audit(_eye, [], g.sun)
		_sites_seen += audit.inspected
		_sites_failed += audit.missing + audit.invalid
	var hybrid := OS.get_cmdline_user_args().has("--luz-hibrida")
	if g.lights != null and g.lights.has_method("hybrid_stats"):
		var lights: Dictionary = g.lights.hybrid_stats()
		row["lights"] = lights
		if hybrid:
			var valid: bool = lights.enabled and lights.active and lights.lit <= lights.cap
			if label.begins_with("night"):
				valid = valid and lights.night > 0.55 and lights.patches > 0 and lights.rebuilds > 0
			else:
				valid = valid and lights.night < 0.1 and lights.patches == 0 and lights.lit == 0
			runner._check(valid, "hybrid lighting " + label)
	elif hybrid:
		runner._check(false, "hybrid lighting unavailable " + label)
	print("sectores: ", JSON.stringify(row))

func _audit(districts) -> void:
	var view: Vector3 = districts.camera_view(_eye)
	var planes := _eye.get_frustum() if districts._visual else []
	for block in districts.blocks.values():
		if districts.distance(block.rect, view) > 0.0:
			continue
		if block.bounded and _outside(block.bounds, planes):
			continue
		for mi: MeshInstance3D in block.nodes:
			_inspected += 1
			if mi.mesh == null or mi.material_override == null:
				_missing += 1

func _outside(box: AABB, planes: Array) -> bool:
	for plane: Plane in planes:
		var all_out := true
		for i in 8:
			if plane.distance_to(box.get_endpoint(i)) <= 0.0:
				all_out = false
				break
		if all_out:
			return true
	return false

## Headless integration check. Hold simulation time still while removing
## geometry over the street. Query real physics even in the unloaded area.
func isolation(runner, g) -> void:
	var d = g.world.lotes.districts
	runner._check(d != null and d._visual and d.blocks.size() > 50, "visual sectors active")
	if d == null:
		_eye.free()
		return
	await runner.get_tree().physics_frame
	var budget: int = d.reuse_bytes
	d.reuse_bytes = 0
	var quality: int = int(Settings.data["shadows"])
	if d.stream_walls:
		Settings.data["shadows"] = 0
	var names: Dictionary = g.named.duplicate()
	var houses: Array = g.world.casas.duplicate()
	var cars: Array = g.cars.duplicate()
	var here := Vector3(-140, 450, -24)
	d.update([here], true)
	var hits := _collisions(g.world)
	runner._check(hits[0] == STREET.size() and hits[1] > 0, "street has floor and walls")
	var local := []
	var fronts := []
	for b in d.blocks.values():
		if b.loaded and d.distance(b.rect, here) < -100:
			local.append_array(b.nodes)
			if b.caster:
				fronts.append_array(b.nodes)
	d.update([Vector3(850, 150, -850)], true)
	runner._check(not local.is_empty() and local.all(func(mi): return mi.mesh == null), "central geometry removed")
	runner._check(_collisions(g.world, "away") == hits, "same collisions while unloaded")
	runner._check(names == g.named and houses == g.world.casas and cars == g.cars, "actors and houses persist")
	if d.stream_walls:
		runner._check(not fronts.is_empty() and fronts.all(func(mi): return mi.mesh == null), "distant plaster unloaded without shadows")
		# A stationary camera must notice a change in the shadow setting.
		Settings.data["shadows"] = 1
		d.update([Vector3(850, 150, -850)])
		runner._check(d.blocks.values().all(func(b): return not b.caster or b.loaded), "off-screen casters available on enabling shadows")
		Settings.data["shadows"] = 0
		d.update([Vector3(850, 150, -850)])
		runner._check(fronts.all(func(mi): return mi.mesh == null), "distant plaster released again when shadows disabled")
		Settings.data["shadows"] = quality
	d.update([here], true)
	runner._check(local.all(func(mi): return mi.mesh != null) and d.misses == 0, "central geometry restored")
	runner._check(_collisions(g.world, "return") == hits, "same collisions on return")
	print("ISOLATION rays=", hits.size()-2, " local=", local.size(), " names=", names.size(), " houses=", houses.size(), " cars=", cars.size(), " misses=", d.misses)
	d.reuse_bytes = budget
	g._house_views()
	_eye.free()

## Layer 1 includes some world objects that can change. Preserve the same
## comparison and record the precise collider on either side of a mismatch.
func _collisions(c: Node3D, tag := "") -> Array:
	var space := c.get_world_3d().direct_space_state
	var result := [0, 0]
	var index := 0
	for p: Vector2 in STREET:
		var at: Vector3 = MapData.at(p, 1.5)
		for ray: Vector3 in [Vector3.DOWN * 4.0, Vector3.LEFT * 16.0, Vector3.FORWARD * 16.0]:
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + ray, 1))
			if not hit.is_empty():
				result[0 if ray.y < 0 else 1] += 1
			result.append(null if hit.is_empty() else (hit.position as Vector3).snapped(Vector3.ONE * 0.01))
			var data := {"point": result[-1]}
			if not hit.is_empty():
				var body: Node = hit.collider as Node
				data["id"] = hit.collider_id
				data["shape"] = hit.shape
				data["raw"] = hit.position
				if is_instance_valid(body):
					data["type"] = body.get_class()
					data["node"] = str(body.get_path())
					data["script"] = str(body.get_script().resource_path) if body.get_script() != null else ""
			if tag == "":
				_reference_hits.append(data)
			elif _reference_hits[index].point != data.point:
				print("sector_ray: ", JSON.stringify({"time": tag, "index": index, "origin": at,
					"ray": ray, "before": _reference_hits[index], "after": data}))
			index += 1
	return result
