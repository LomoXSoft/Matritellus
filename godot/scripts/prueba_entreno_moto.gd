extends RefCounted

func _aim(g, p: Vector2, d: Vector2, speed: float) -> void:
	var r = g.recadera
	g.player.p = p
	g.player.h = atan2(d.x,d.y)
	g.cam_yaw = g.player.h
	g.player.sync()
	g.player.reset_physics_interpolation()
	r.speed = speed
	r.ignition = 0.0
	r.steer = 0.0
	r.lean = 0.0
	r.slope = 0.0

func _photo(t,g,key: String, eye: Vector3, aim: Vector3) -> void:
	if not t.shots:
		return
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.make_current()
	cam.global_position = eye
	cam.look_at(aim)
	cam.fov = 52
	cam.reset_physics_interpolation()
	g.lights.tick(0.55,g.player.p)
	await t._shot("entreno_"+key)
	g.cam.make_current()
	cam.queue_free()
	g.set_physics_process(true)

func _jump(t,g,row: Dictionary,n: int,key: String) -> void:
	var r = g.recadera
	var f := Vector2(sin(row.h),cos(row.h))
	var at: Vector2 = row.p
	if n == 0:
		_aim(g,g.entreno_moto.START,Vector2(19.1,13.95),0.0)
	else:
		_aim(g,at - f*5.7,f,15.2)
	var airborne := false
	var seen := false
	Input.action_press("forward")
	for k in 700:                              # (the jump itself in slow motion)
		await g.get_tree().physics_frame
		if not r.riding:
			break
		if n == 0 and g.player.p.x >= 72.2 and not r.jump.active():
			Input.action_press("left")
		if r.jump.flying:
			airborne = true
			if not seen and n == 0 and g.player.p.x > 91.0:
				seen = true
				await _photo(t,g,"salto",MapData.at(Vector2(88,-226),5.4),MapData.at(Vector2(92,-218),2.6))
		if airborne and not r.jump.active():
			break
	Input.action_release("forward")
	Input.action_release("left")
	print("moto ",key," ",at," end ",g.player.p," speed ",r.speed)
	t._check(airborne and r.riding != null and not r.jump.active() and r.speed>6.0,"land "+key)

# Drive the long street alternative using the player inputs. Waypoints
# here are only a test driver's choices, never part of the game route.
func _streets(t,g) -> void:
	var e = g.entreno_moto
	var r = g.recadera
	# Isolate the road geometry from the random parking seed for this route check.
	g._park_t = 9999.0
	for c in g.cars:
		if is_instance_valid(c) and c.is_freeze_enabled() and not c.running:
			c.collision_layer = 0
	var path := PackedVector2Array([e.START, Vector2(54.1,-235.6), Vector2(73,-222.0),
		Vector2(78,-217.9), Vector2(87.5,-216.7), Vector2(89.3,-220.6),
		Vector2(86.7,-241.5), Vector2(134.1,-232.1), Vector2(149.3,-227.1),
		Vector2(178.2,-217.5), Vector2(165,-151.5), Vector2(136.7,-158),
		Vector2(126,-162.1), Vector2(115,-164.6), Vector2(96.2,-167.4),
		Vector2(90,-216.3), Vector2(86.7,-241.5), Vector2(86,-259),
		Vector2(84.2,-278), Vector2(78.3,-303.1), Vector2(72.5,-296),e.POINTS.back()])
	e.start(g)
	var i := 1
	var stalled := 0
	var jumped := false
	var hz: int = Engine.physics_ticks_per_second
	for tick in hz*150:
		await g.get_tree().physics_frame
		if not e.active or not r.riding:
			break
		var p: Vector2 = g.player.p
		var f := Vector2(sin(g.player.h),cos(g.player.h))
		jumped = jumped or r.jump.active()
		if tick>hz and r.speed<0.2:
			stalled += 1
			if stalled>hz:
				var hit := KinematicCollision3D.new()
				if g.player.test_move(g.player.global_transform.translated(Vector3.UP * 0.24), Vector3(f.x,0,f.y),hit,0.001,true):
					print("blocked ",hit.get_collider().get_path()," ",hit.get_position()," ",hit.get_collider().get_meta_list())
				break
		else:
			stalled = 0
		while i<path.size()-1 and (p.distance_to(path[i])<3.4 or (p-path[i]).dot(path[i]-path[i-1])>0):
			i += 1
		var target := Geometry2D.get_closest_point_to_segment(p,path[i-1],path[i]).move_toward(path[i],4.6)
		var aim := target-p
		var turn := clampf(-f.angle_to(aim)*2.5,-1.0,1.0)
		Input.action_press("left",maxf(0,turn))
		Input.action_press("right",maxf(0,-turn))
		var limit := 4.2 if p.distance_to(path[i])<7.0 or absf(turn)>0.5 else 7.0
		Input.action_press("forward",clampf((limit-r.speed)*1.5,0.0,1.0))
		Input.action_press("back",clampf((r.speed-limit)*0.55,0.0,1.0))
	for key in ["forward","back","left","right"]:
		Input.action_release(key)
	print("street path end ",i," ",g.player.p," point ",e.index," time ",e.elapsed," jump ",jumped)
	t._check(not jumped and e.index==e.POINTS.size() and not e.active,"continuous street lap, zero ramps and no teleport between checkpoints")
	e.close(g)

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.set_time(13.25)
	g.hud.play_ui.show()
	g.set_rain(false,1e9)
	g.dev_blind = true
	g.chavisca = false
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.player.show()
	await t._frames(6)
	var r = g.recadera
	var e = g.entreno_moto
	var n = g.named.jonathan
	var yard = g.world.atajo_clavel
	var gate: Dictionary = yard.gate_avenida
	var old: Array = g.props.ramps.duplicate()
	t._check(not g.entreno_moto.active and g.hud.minimap.race_lights.is_empty(), "no markers before accepting")
	if OS.get_cmdline_user_args().has("--copamoto"):
		await preload("res://scripts/prueba_copa_moto.gd").new().run(t,g)
		return
	if OS.get_cmdline_user_args().has("--duelo"):
		await preload("res://scripts/prueba_mototruca.gd").new().run(t,g)
		return
	if OS.get_cmdline_user_args().has("--calles"):
		await _streets(t,g)
		return
	var before: Vector2 = g.player.p
	var cash: int = g.money - g.jump_money
	var riders: int = r.mounts.size()
	g.talk_to(n)
	t._check(g._ask != null and g._ask.options.size() == 5, "Jonathan offers free practice, duel, cup, chat and exit")
	if not g._ask:
		return
	g._ask_pick(4)
	t._check(g.phase=="free" and not e.active and g.props.ramps==old, "declining keeps the street unchanged")
	g.talk_to(n)
	g._ask_pick(0)
	await t._frames(6)
	t._check(e.active and r.riding == e._loan and e.index == 0 and g.money - g.jump_money == cash, "free loan Rula")
	if not e.active:
		return
	t._check(g.props.ramps.size() == old.size()+3 and e.ramps.rows.size()==3, "three temporary ramps")
	t._check(e.lights.current.visible and e.lights.upcoming.visible and e.lights.current.mesh.height == 34 and e.lights.upcoming.mesh.height == 24, "both Xandro lights")
	t._check(g.hud.minimap.race_lights.size()==2 and g.hud.bigmap.race_lights.back()[0]==e.POINTS[0],"map shows the two destinations")
	t._check(g._guide_target()==null and MapData.route_pts.is_empty() and not g.arrow.visible,"no route or arrow")
	if t.shots:
		await t._shot("entreno_inicio")
	g.hud.play_ui.hide()
	if t.shots:
		g.set_time(22.15)
		await t._frames(24)
		await _photo(t,g,"luces",MapData.at(Vector2(104,-222),18),MapData.at(Vector2(152,-201),9))
		g.set_time(13.25)
		await t._frames(18)
	await _photo(t,g,"pales",MapData.at(Vector2(74,-217.4),4.8),MapData.at(Vector2(81,-220),1.2))
	_aim(g,e.POINTS[1],Vector2.UP,2)
	await t._frames(2)
	t._check(e.index==0, "blue cannot be taken first")
	await _jump(t,g,e.ramps.rows[0],0,"pallets")
	t._check(not gate.broken and g.player.p.x > 95.0,"clears the intact Clavel gate")
	if not r.riding:
		e.close(g)
		return
	var f: Vector2 = gate.n
	_aim(g,gate.mid-f*3.1,f,5.0)
	await t._frames(22)
	t._check(not gate.broken and r.speed<0.1, "slow bike stops at gate")
	_aim(g,gate.mid-f*3.1,f,10.5)
	Input.action_press("forward")
	await t._frames(13)
	Input.action_release("forward")
	t._check(gate.broken and g.player.p.x>92.4 and r.speed>7.0,"fast bike breaks gate without losing speed")
	var end: Dictionary = yard.gate_clavel
	_aim(g,end.mid+end.n*3.0,-end.n,10.0)
	await t._frames(16)
	t._check(end.broken and "clavel" in g.stats.get("atajos",[]),"exit and discovery through second gate")
	await _jump(t,g,e.ramps.rows[1],1,"skip")
	for i in e.POINTS.size():
		if not e.active:
			break
		_aim(g,e.POINTS[i],Vector2.UP,3.0)
		await t._frames(2)
		t._check(e.index == i+1, "checkpoint %d from any direction" % i)
		if i == e.POINTS.size()-2:
			t._check(e.lights.current.visible and not e.lights.upcoming.visible and e.lights.current.material_override.get_shader_parameter("base_color").g>0.9, "green finish only")
			await _photo(t,g,"meta",MapData.at(Vector2(76,-298),5),MapData.at(e.POINTS.back(),6))
	t._check(not e.active and not r.riding and g.player.p.distance_to(before)<0.4 and g.props.ramps==old and not e.lights.current,"finish returns rider and removes only practice props")
	for variant in [1,2]:
		e.start(g)
		await t._frames(3)
		for i in [1,2]:
			var row: Dictionary = e.ramps.rows[i]
			var key := "v%d_%d" % [variant,i]
			var fw := Vector2(sin(row.h),cos(row.h))
			var aim: Vector2 = row.p + fw*0.8
			await _photo(t,g,key, MapData.at(aim-Vector2(fw.y,-fw.x)*5.35+fw*(7.6 if i==1 else -6.8),4.6),MapData.at(aim,1.0))
			await _jump(t,g,row,i,key)
			if not r.riding:
				e.close(g)
				return
		r.speed = 0.0
		r.interact()
		await t._frames(2)
		t._check(not e.active and g.props.ramps==old and r.mounts.size()==riders and not e.lights.upcoming, "dismount cleans up variant %d" % variant)
	e.start(g)
	e.elapsed = e.LIMIT
	r.speed = 3.0
	await t._frames(3)
	t._check(not e.active and not r.riding and g.hud.minimap.race_lights.is_empty() and g.hud.bigmap.race_lights.is_empty(), "time limit clears both maps and loan")
	e.start(g)
	var row: Dictionary = e.ramps.rows.front()
	var fwd := Vector2(sin(row.h),cos(row.h))
	_aim(g,row.p-fwd*5.7,fwd,15.2)
	Input.action_press("forward")
	for k in 80:
		await g.get_tree().physics_frame
		if r.jump.flying:
			break
	Input.action_release("forward")
	t._check(r.jump.flying, "interruption test reaches takeoff")
	e.close(g)
	t._check(not r.riding and not r.jump.active() and g.props.ramps==old and not row.body in g.player.get_collision_exceptions(), "interrupted jump clears the exception before freeing the ramp")
	t._check(g.player.p.distance_to(before)<0.4 and g.money - g.jump_money == cash, "back at conversation without a charge")
