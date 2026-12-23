extends RefCounted

func _view(t,g,key: String,eye: Vector3,focus: Vector3) -> void:
	if not t.shots:
		return
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 43
	cam.make_current()
	cam.global_position = eye
	cam.look_at(focus)
	cam.reset_physics_interpolation()
	g.hud.play_ui.hide()
	await t._shot("duelo_"+key)
	g.hud.play_ui.show()
	g.cam.make_current()
	cam.queue_free()
	g.set_physics_process(true)

func _race(t,g) -> void:
	var e = g.entreno_moto
	var r = g.recadera
	var d = e.rival
	var side := Vector2(cos(g.player.h),-sin(g.player.h))
	var forward := Vector2(sin(g.player.h),cos(g.player.h))
	var mid: Vector2 = (d.p+g.player.p)*0.5
	await _view(t,g,"parrilla",MapData.at(mid+forward*5.4-side*1.35,1.9),MapData.at(mid,1.12))
	Input.action_press("forward")
	var riders := false
	var flight := false
	var went := false
	var min_gap := 99.0
	for k in 64*Engine.physics_ticks_per_second:
		await g.get_tree().physics_frame
		if not e.active:
			break
		if e.elapsed<3.8:
			min_gap = minf(min_gap,d.p.distance_to(g.player.p))
		if e.elapsed>2.65 and not riders:
			t._check(not d.pilot._handheld or not d.pilot._handheld.visible, "both hands free while riding")
			riders = true
			mid = (d.p+g.player.p)*0.5
			await _view(t,g,"pareja",MapData.at(mid+forward*5.3+side*2.7,2.4),MapData.at(mid,1.05))
		if g.player.p.x>=72.2 and not went:
			Input.action_press("left")
		if r.jump.active() and not went:
			went = true
			Input.action_release("left")
		if d.jump.flying and d.p.x>91.2 and not flight:
			flight = true
			await _view(t,g,"porton",MapData.at(Vector2(88.5,-226.8),5.4),MapData.at(Vector2(93.7,-217.8),2.8))
		if went and not r.jump.active():
			Input.action_release("forward")
			Input.action_press("back")
		if d.retired:
			break
	for key in ["forward","back","left"]:
		Input.action_release(key)
	print("live duel ",e.elapsed," result ",e.result," gap ",min_gap," cp ",d.index," bend ",d.bend," position ",d.p)
	t._check(went and flight and min_gap>0.95,"both riders take off after a standing start")
	t._check(e.result=="moto_lost" and not e.active and not d.pilot.away,"live game loop reaches the finish with Jonathan")
	if t.shots:
		await t._shot("duelo_resultado")
	await t._frames(8)
	e.close(g)

func run(t,g) -> void:
	var e = g.entreno_moto
	var n = g.named.jonathan
	var at: Vector2 = n.p
	var hand: bool = n._handheld != null and n._handheld.visible
	var cash: int = g.money - g.jump_money
	var closures = g.traffic.closed
	var ramps: Array = g.props.ramps.duplicate()
	# A parked car on the route and awake, as those near you are.
	var stray = g._park_near(Vector2(86.9,-239.5),0.0,"panda",0xffffff)
	if stray != null:
		stray.doze(false)
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options[1][0]==Loc.t("moto_duel"),"challenge at the meeting")
	g._ask_pick(1)
	if not e.rival:
		t._check(false,"race accepted")
		return
	Input.action_press("forward")
	await t._frames(18)
	t._check(e.countdown>0 and g.player.p.distance_to(e.START)<0.05 and e.rival.speed==0 and e.elapsed==0,"countdown holds both throttles")
	Input.action_release("forward")
	t._check(not n._handheld or not n._handheld.visible,"phone stowed on grid")
	if t.shots:
		await t._shot("duelo_salida")
	t._check(stray != null and not stray.visible and stray.collision_layer == 0,"an awake parked car is cleared from the route")
	if OS.get_cmdline_user_args().has("--enpista"):
		await _race(t,g)
		t._check(not n._handheld or n._handheld.visible==hand,"handheld restored after live duel")
		return
	g.set_physics_process(false)
	var hz := Engine.physics_ticks_per_second
	for line in [0,1,2]:
		Engine.physics_ticks_per_second = 30 if line==2 else hz
		if line>0:
			e.start(g,true,line)
		var d = e.rival
		d.mistake = line==1
		t._check(d.pilot==n and n.away and d.riding!=g.recadera.riding and d.riding.number==6,"Jonathan rides blue 06")
		var last := 0
		var waiting := false
		for k in 5400:
			if not e.active or d.retired:
				break
			if k%6==0 or d.p.distance_to(Vector2(102,-222))<27:
				await g.get_tree().physics_frame
			e.tick(g,1.0/Engine.physics_ticks_per_second,false)
			if not e.active:
				break
			if last!=d.index:
				last = d.index
				print("duel ",line," cp ",last," time ",snappedf(e.elapsed,0.1))
			if d.speed<0.2 and e.elapsed>1.0 and not waiting:
				waiting = true
				var hit := KinematicCollision3D.new()
				var f := Vector3(sin(n.h),0,cos(n.h))
				if n.test_move(n.global_transform.translated(Vector3.UP*0.24),f,hit,0.001,true):
					print("obstacle ",hit.get_collider().get_path()," ",hit.get_position())
					var c = hit.get_collider()
					if "kind" in c:
						print("obstacle is ",c.kind," at ",c.p," running ",c.running," parked ",c.is_freeze_enabled()," shown ",c.visible," metas ",c.get_meta_list())
				print("slow ",d.p," aim ",d.path[d.bend]," angle ",n.h)
			if d.speed>2:
				waiting = false
		print("line ",line," time ",e.elapsed," last ",d.index," bend ",d.bend," position ",d.p," jumped ",d.jumped," retired ",d.retired," end ",e.result)
		t._check(not e.active and d.index==5 and e.result=="moto_lost","rival rides every checkpoint on line %d" % line)
		if line==0:
			t._check(not g.world.atajo_clavel.gate_avenida.broken and g.world.atajo_clavel.gate_clavel.broken,"rival clears entrance and bursts the exit")
		if line==1:
			t._check(g.world.atajo_clavel.gate_avenida.broken,"rival opens the gate from ground level")
		t._check(d.jumped==(line==0) and d.slipped==d.mistake,"chosen jump and mistake %d" % line)
		e.close(g)
		t._check(not n.away and n.p.distance_to(at)<0.1 and g.props.ramps==ramps and is_same(closures,g.traffic.closed),"restore Jonathan, ramps and traffic")
		await g.get_tree().physics_frame
	Engine.physics_ticks_per_second = hz
	e.start(g,true)
	e.countdown = 0.0
	for point in e.POINTS:
		g.player.p = point
		e.tick(g,1.0/60,false)
	t._check(e.result=="moto_record" and g.stats.get("mototruca_wins",0)==1 and g.money-g.jump_money==cash,"victory and free record")
	e.start(g,true)
	g.recadera.interact()
	e.tick(g,1.0/60,false)
	t._check(not e.active and not e.rival and not n.away and g.hud.minimap.race_cars.is_empty(),"cancel during countdown")
	g.set_physics_process(true)
