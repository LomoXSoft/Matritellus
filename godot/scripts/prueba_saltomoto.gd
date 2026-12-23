extends RefCounted

func _mount(t, g, index: int, p: Vector2, h: float, speed: float) -> void:
	var r = g.recadera
	r.dismount(false)
	g.player.knock_clear()
	g.player.p = p
	g.player.h = h
	g.cam_yaw = h
	g.player.sync()
	g.player.reset_physics_interpolation()
	var b = r.bikes[index]
	b.global_transform = Transform3D(Basis(Vector3.UP, h), g.player.global_position)
	b.reset_physics_interpolation()
	b.show()
	g.target_npc = null
	t._check(r.interact() and r.riding == b, "mount " + b.title)
	r.speed = speed
	r.ignition = 0.0

func _photo(t, g, key: String, offset: Vector3) -> void:
	if not t.shots:
		return
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.make_current()
	if key.begins_with("cuba1"):
		offset = Vector3(-2.1,1.2,4.5)
	elif key.begins_with("cuba2"):
		offset.x = -4.4
	var target: Vector3 = g.player.global_position + Vector3.UP * 0.86
	if key == "tractor_vuelo":
		target.y -= 1.65
		offset = Vector3(-8.5,2.4,4.5)
	cam.global_position = target + Basis(Vector3.UP, g.player.h) * offset
	cam.look_at(target)
	cam.fov = 43
	cam.reset_physics_interpolation()
	if g.player.is_knocked():
		g.player.dazed(true)
	g.lights.tick(0.55, g.player.p)
	await t._shot("saltomoto_" + key)
	g.cam.make_current()
	cam.queue_free()
	g.set_physics_process(true)

func _run(t, g, row: Dictionary, index: int, mode: String, photo := "") -> float:
	var r = g.recadera
	var f := Vector2(sin(row.h),cos(row.h))
	var start: Vector2 = row.p - f * 8.0
	_mount(t, g, index, start, row.h, 5.0 if mode == "stop" else r.bikes[index].top_speed)
	var climbed := false
	var airborne := false
	var compressed := false
	var grounded := false
	var peak := 0.0
	var launch := Vector2.ZERO
	var distance := 0.0
	var tap := 0.0
	var captured := false
	var money: int = g.money
	var slow := 1.0
	var r_flown := 0.0
	var b = r.riding
	if not b:
		return 0.0
	Input.action_press("forward")
	for k in 300:
		await g.get_tree().physics_frame
		if not r.riding:
			break
		if r.jump.active():
			climbed = true
			if mode == "stop" and (g.player.p - row.p).dot(f) > -2.6:
				Input.action_release("forward")
				Input.action_press("back")
			if not r.jump.flying and not photo.is_empty() and not captured and (g.player.p - row.p).dot(f) > 0.0:
				captured = true
				await _photo(t,g,photo+"_subida",Vector3(6,1.9,1.7))
		slow = minf(slow, Engine.time_scale)
		if r.jump.flying:
			if not airborne:
				airborne = true
				launch = g.player.p
				if mode in ["brake", "tap"]:
					tap = 0.12
					Input.action_release("forward")
					Input.action_press("back")
				elif mode == "cancel":
					r.dismount(false)
					break
				elif mode == "neutral":
					Input.action_release("forward")
			if mode == "tap" and tap > 0.0:
				tap -= Engine.time_scale / Engine.physics_ticks_per_second
				if tap <= 0.0:
					Input.action_release("back")
					t._check(r.slope < 0.0, "a tap dips the front")
			if peak > 0 and not photo.is_empty() and r.jump.vertical < 0.35:
				await _photo(t,g,photo+"_vuelo",Vector3(7,0.82,3.8))
				photo = ""
			peak = maxf(peak,g.player.global_position.y - MapData.foot(g.player.p))
			distance = launch.distance_to(g.player.p)
		elif climbed and not r.jump.active():
			if r_flown == 0.0:
				r_flown = r.jump.air_from.distance_to(g.player.p)      # (one step on at most)
			if mode == "stop":
				break
			if not grounded and r.jump.compression() == 0.0:
				grounded = absf(g.player.global_position.y - MapData.foot(g.player.p)) < 0.01
			compressed = compressed or r.jump.compression() > 0.025
			if compressed and r.jump.compression() == 0.0:
				break
		if not climbed and k > 90:
			var hit := KinematicCollision3D.new()
			if g.player.test_move(g.player.global_transform.translated(Vector3.UP * 0.24), Vector3(f.x,0,f.y),hit,0.001,true):
				var col = hit.get_collider()
				print("blocked by ",col.get_path()," at ",col.global_position," ",col.get_meta_list()," hit ",hit.get_position())
			await _photo(t,g,"bloqueo",Vector3(0,3,-4))
			break
	Input.action_release("forward")
	Input.action_release("back")
	print("moto ", b.model, " ", mode, " ", row.p," peak ",snappedf(peak,0.01)," range ",snappedf(distance,0.01)," end ",g.player.p," speed ",r.speed)
	t._check(climbed and not r.jump.active() and not row.body in g.player.get_collision_exceptions(), "ramp released " + mode)
	if mode == "stop":
		t._check(not airborne and r.riding == b and not g.player.is_knocked(), "stop on deck and roll back")
	elif mode == "cancel":
		t._check(airborne and not r.riding and absf(b.global_position.y-MapData.foot(g.player.p)) < 0.04, "interrupted jump grounds rider and bike")
	elif mode == "wall":
		t._check(airborne and not r.riding and g.player.is_knocked() and distance < 6.0, "a solid wall stops the flight")
	elif mode == "brake":
		t._check(airborne and not r.riding and g.player.is_knocked(), "nose dive throws rider")
		await t._frames(24)
		t._check(g.player._stars != null and g.player._stars.visible, "visible dizzy stars")
		await _photo(t,g,"caida",Vector3(3.2,3.1,-3.1))
		await t._frames(120)
		t._check(not g.player.is_knocked() and r.nearby() == b, "stands by recoverable motorcycle")
	else:
		t._check(airborne and peak > 1.48 and compressed and r.riding == b and r.speed > 5.0, "flight, suspension and clean landing " + b.model)
		t._check(b._rest_y.is_empty() and grounded, "wheels and rider back on ground")
		for k in 40:
			await g.get_tree().physics_frame
		t._check(slow < 0.7 and Engine.time_scale > 0.99 and not g.air_cine, "slow motion in the air, gone on the ground (%.2f)" % slow)
		t._check(absi(g.money - money - g.jump_prize(r_flown)) <= 1 and absf(r_flown - distance) < 0.7, "jump paid (%d for %.1f m)" % [g.money - money, r_flown])
	r.dismount(false)
	b.global_transform = r.parking[index]
	return distance

func _clip(t, g, row: Dictionary, index: int, key: String, side: float, crash: bool) -> void:
	var r = g.recadera
	var f := Vector2(sin(row.h), cos(row.h))
	_mount(t, g, index, row.p - f * 9.0, row.h, r.bikes[index].top_speed)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.make_current()
	cam.fov = 43
	g.hud.play_ui.hide()
	g.hud.toast("")
	g.set_physics_process(false)
	var path := "res://shots/saltomoto_video/%s" % key
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	var basis := Basis(Vector3.UP, row.h)
	var b = r.riding
	var landed := 0
	var flew := false
	for k in 230:
		var at: Vector3 = g.player.global_position
		var focus := at + Vector3.UP * 0.9 + basis.z * 0.5
		var alt := maxf(0.0, at.y - MapData.foot(g.player.p))
		var close := smoothstep(0.0,45.0,landed)
		if g.player.is_knocked():
			focus = focus.lerp(b.global_position + Vector3.UP * 0.8, 0.45)
		var offset := Vector3(side, 1.65 - alt * 0.43, 2.8)
		if crash:
			offset = offset.lerp(Vector3(2.2, 2.5, 4.2), close)
		cam.global_position = focus + basis * offset
		cam.look_at(focus - Vector3.UP * alt * 0.14)
		cam.reset_physics_interpolation()
		if g.player.knock_state == "down":
			g.player.dazed(true)
		if k == 0:
			await t._frames(14)
		await RenderingServer.frame_post_draw
		g.get_viewport().get_texture().get_image().save_jpg(path + "/%04d.jpg" % k, 0.96)
		if r.jump.flying:
			flew = true
		elif flew:
			landed += 1
			if landed > (78 if crash else 25):
				break
		# Advance exactly one simulation step per captured frame.
		await g.get_tree().physics_frame
		if r.riding:
			r.tick(1.0 / 60.0, -1.0 if crash and r.jump.flying else 1.0, 0.0, false)
		elif g.player.is_knocked():
			g.player.knock_tick(1.0 / 60.0)
	t._check(flew and landed > 0 and crash == g.player.is_knocked(), "recorded " + key)
	r.dismount(false)
	g.player.knock_clear()
	b.global_transform = r.parking[index]
	g.cam.make_current()
	cam.queue_free()
	g.set_physics_process(true)

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.set_time(12.25)
	g.set_rain(false, 1e9)
	g.chavisca = false
	g.dev_blind = true
	g.hud.play_ui.hide()
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.player.show()
	await t._frames(8)
	var r = g.recadera
	var rows: Array = g.props.ramps
	var count := rows.size()
	t._check(rows.all(func(row): return g._ramp_lane(row.p + Vector2(sin(row.h),cos(row.h)) * 14)), "random parking leaves the landing free")
	if OS.get_cmdline_user_args().has("--salto-video") and t.shots:
		await _clip(t,g,rows[0],12,"avenida",7.5,false)
		await _clip(t,g,rows.back(),10,"zaragoza",5.5,false)
		await _clip(t,g,rows[0],11,"frenazo",6.5,true)
		return
	var p := Vector2(-105,-1610)
	g.props._trailer(p, PI)
	var trailer: Dictionary = rows.back()
	g.props._skip(p + Vector2(6,0), PI)
	var skip: Dictionary = rows.back()
	await t._frames(2)
	var slow := await _run(t,g,trailer,6,"drive")
	await _run(t,g,skip,8,"drive","obra")
	await _run(t,g,trailer,10,"neutral")
	var fast := await _run(t,g,trailer,12,"drive","remolque")
	t._check(fast > slow + 3.0, "more speed buys range")
	await _run(t,g,trailer,10,"tap")
	await _run(t,g,trailer,10,"stop")
	await _run(t,g,trailer,10,"cancel")
	await _run(t,g,trailer,12,"brake")
	for off in [Vector2(0,-7),Vector2(5,-1.5)]:
		_mount(t,g,10,p+off,0.0 if off.x == 0.0 else -PI/2,9.0)
		Input.action_press("forward")
		await t._frames(24)
		Input.action_release("forward")
		# (at this speed it throws you: over the trailer or back, never up its high end nor into it)
		t._check(not r.jump.active() and r.speed < 0.1 and g.player.is_knocked() and r.bikes[10].global_position.distance_to(MapData.at(p)) > 1.45, "high end and sides stay solid, and throw the rider")
		for k in 260:
			await g.get_tree().physics_frame
			if not g.player.is_knocked():
				break
		await t._frames(2)
		t._check(not g.player.test_move(g.player.global_transform.translated(Vector3.UP * 0.25), Vector3.UP * 0.05, null, 0.02, true), "on its feet in the clear after it")
		r.dismount(false)
		r.bikes[10].global_transform = r.parking[10]
	# A wall across the flight path must remain solid even with the ramp exempted.
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(6,5,0.12)
	shape.shape = box
	wall.add_child(shape)
	g.add_child(wall)
	wall.global_position = MapData.at(p + Vector2(0,-9),2.5)
	await t._frames(2)
	await _run(t,g,trailer,10,"wall")
	wall.queue_free()
	g.player.knock_clear()
	var oil := preload("res://scripts/aceite_saltos.gd").new()
	oil.setup(g)
	var spot := p + Vector2(-9,0)
	var body = g.props._trailer(spot,PI,oil.TIPPED)
	oil._bodies.append(body)
	oil._ramp_rows.append(rows.back())
	oil._hitch_tractor(body,spot,Vector2.UP,0)
	await t._frames(2)
	await _run(t,g,rows.back(),10,"drive","tractor")
	oil.clear()
	for row in [trailer, skip]:
		rows.erase(row)
		row.body.queue_free()
	t._check(rows.size() == count, "no test ramps left behind")
	await _run(t,g,rows[0],10,"drive","calle")
	var i := 0
	for row in rows:
		if row.has("skip"):
			i += 1
			await _run(t,g,row,10,"drive","cuba%d" % i)
	var hz := Engine.physics_ticks_per_second
	Engine.physics_ticks_per_second = 30
	await _run(t,g,rows[0],12,"drive")
	Engine.physics_ticks_per_second = hz
