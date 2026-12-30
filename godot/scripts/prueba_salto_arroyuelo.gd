extends RefCounted

func run(t,g) -> void:
	var sf = g.world.atajo_arroyuelo
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	g.player.p = sf.path[0]
	g.player.sync()
	await t._frames(20)
	print("SALTO ",sf.gate_in.mid," ",sf.lip," ",sf.runs[-1]," ",sf.top," ",sf.low," ",sf.bloom.node.global_position)
	if t.shots:
		var views := [[-98,-139,1.8,-99,-146,1.55],[-100,-147,1.65,-106,-162,1.6],[-109,-168,2.1,-115,-174,1.8],[-128,-191,2.1,-125,-204,2.8],[-135,-218,2,-124,-209,1.5],[-118,-175,77,-118,-182,0],[-132,-203,12,-123,-215,1.3],[-116,-209,1.65,-123,-205,1.36],[-134,-205,1.65,-127,-204,1.45]]
		for j in views.size():
			var v: Array = views[j]
			var a := Vector2(v[0],v[1])
			var b := Vector2(v[3],v[4])
			g.player.p = a
			g.player.sync()
			await t._view_at(Vector3(a.x,MapData.height(a)+v[2],a.y),Vector3(b.x,MapData.height(b)+v[5],b.y),"vista_saa%02d"%(j if j<7 else j+7),65.0)
	var car = g.paca_car
	g.set_physics_process(false)
	var dt := 1.0/Engine.physics_ticks_per_second
	g.in_car = car
	g.dev_blind = true
	var saved: Transform3D = car.global_transform
	var saffron: int = g.saffron
	var count: int = sf.shortcut.found_runs
	g.stats.erase("atajos")
	var space: PhysicsDirectSpaceState3D = g.player.get_world_3d().direct_space_state
	for offset in [-1,0,1]:
		var leg: Vector2 = sf.Wall.KC.direction_to(sf.Wall.T4 if offset<0 else sf.Wall.P8)
		var p: Vector2 = sf.Wall.KC+leg*absf(offset)
		var normal: Vector2 = leg.orthogonal()*signf(offset) if offset!=0 else sf.axis
		var up := Vector3.UP*1.1
		var q := PhysicsRayQueryParameters3D.create(MapData.at(p+normal*2.0)+up,MapData.at(p-normal*1.0)+up,1)
		t._check(not space.intersect_ray(q).is_empty(),"Salto | solid wall from outside "+str(offset))
	var exit: Vector2 = sf.CROSS.direction_to(sf.ALTO)
	g.traffic.clear()
	g.traffic.max_cars = 0
	var fi: int = g.flowers.find(sf.bloom)
	t._check(fi>=0 and not sf.bloom.node.is_visible_in_tree() and not g._flower_there(fi),"Salto | no pickup underneath")
	for speed: float in [11.5,17.0,13.0]:
		if speed==13.0:
			car.global_transform = saved
			car.set_speed(Vector2.ZERO)
			car = g._park_near(Vector2(-90,-135),3.0,"panda",0xd61219)
			g.in_car = car
			saved = car.global_transform
		sf.shortcut.mend()
		sf._reset()
		var start: Vector2 = sf.path[0]
		var axis: Vector2 = start.direction_to(sf.path[2])
		car.place(start-axis*3.5,atan2(axis.x,axis.y))
		car.drive(0.5,0.0,false,true,dt)
		car.set_speed(axis*10.0)
		var j := 0
		var trace := []
		var reached := false
		var clear := false
		var early := false
		var damage := 0
		var worst := 0.0
		var launches := 0
		var seen := false
		var flung: int = sf.shortcut.flung
		var shot := 0
		var hp: float = car.hp
		var clip: bool = t.shots and speed==17.0 and OS.get_cmdline_user_args().has("--clip-arroyuelo")
		var chase := Camera3D.new()
		g.add_child(chase)
		chase.fov = 61
		for i in range(Engine.physics_ticks_per_second*13):
			await g.get_tree().physics_frame
			var pos: Vector2 = car.p
			var dist: float = (pos-sf.lip).dot(sf.axis)
			if t.shots and speed==17.0 and shot<7 and dist>[-34,-20,-6,5.6,11.3,15.7,30.0][shot]:
				var cameras := [[-105.4,-160,3.8,-109,-167,1.2],[-121,-176,5.6,-126,-184,1.44],[-128.2,-190.7,3.7,-125,-204,4.4],[-135,-214,5.0,-124.7,-209,4.8],[-136,-218,4.9,-124,-214,4.6],[-116,-226,4.5,-123,-218.5,2],[-126.5,-221,4.6,-116,-232,1.55]]
				var v: Array = cameras[shot]
				var scale := Engine.time_scale
				Engine.time_scale = .0001
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = 52.0
				cam.position = Vector3(v[0],v[2],v[1])
				cam.look_at(Vector3(v[3],v[5],v[4]))
				cam.make_current()
				for frame in 7:
					await RenderingServer.frame_post_draw
				g.get_viewport().get_texture().get_image().save_png("res://shots/vista_saa%02d.png"%(shot+7))
				cam.queue_free()
				g.cam.make_current()
				Engine.time_scale = scale
				shot += 1
			if clip and i%2==0:
				var yaw: float = car.h
				var heading := Vector3(sin(yaw),0,cos(yaw))
				var focus: Vector3 = car.global_position+Vector3.UP*1.1
				var eye := focus-heading*5.35+Vector3.UP*1.60
				if dist>1.3 and dist<17.0:
					eye = Vector3(-135,5.4,-215)
				chase.position = eye
				chase.look_at(focus+heading*(1.9 if dist<=1.3 else .25))
				chase.make_current()
				chase.reset_physics_interpolation()
				await RenderingServer.frame_post_draw
				g.get_viewport().get_texture().get_image().save_jpg("res://shots/tapia_final_%03d.jpg"%(i/2),.95)
			var hit: Array = g.props.sweep(car)
			damage += hit[0]+hit[1]
			if i%10==0 or hit[0]+hit[1]>0:
				trace.append([i,pos,car.forward_speed(),j,damage])
			seen = seen or sf.bloom.node.is_visible_in_tree()
			if sf.in_flight:
				launches += 1
				if speed<12 and not reached and sf.shortcut.found_runs!=count:
					early = true
			if not reached and dist>8.0 and not car.airborne() and MapData.road_edge_dist(pos)<0.0:
				print("SALTO land ",pos," ",dist," frames ",i," yaw ",rad_to_deg(angle_difference(car.h,atan2(exit.x,exit.y))))
				reached = true
			if reached:
				worst = maxf(worst,absf((pos-sf.CROSS).cross(exit)))
				if (pos-sf.CROSS).dot(exit)>30.0:
					clear = true
					break
				var to_lane: Vector2 = sf.CROSS+exit*((pos-sf.CROSS).dot(exit)+11.0)-pos
				car.drive(1.0,clampf(angle_difference(car.h,atan2(to_lane.x,to_lane.y))*1.9,-1.0,1.0),false,true,dt)
				continue
			while j+1<sf.path.size() and pos.distance_to(sf.path[j])<4.8:
				j += 1
			var aim: Vector2 = (sf.path[j] if j+1<sf.path.size() else sf.lip+sf.axis*12.0)-pos
			var diff := angle_difference(car.h,atan2(aim.x,aim.y))
			car.drive(clampf(((speed if dist>-25 else 11.5)-car.forward_speed())*.6,0.0,1.0),0.0 if dist>-.5 else clampf(diff*2.9,-1.0,1.0),false,MapData.road_edge_dist(pos)<1.6,dt)
		chase.queue_free()
		g.cam.make_current()
		Engine.time_scale = 1.0
		await t._frames(3)
		print("ALTO exit ",car.kind," speed ",speed," drift ",worst," damage ",damage)
		if damage!=0 or not clear:
			print("SALTO trace ",trace)
		t._check(damage==0 and worst<5.0,"Salto | keeps lane and street furniture")
		t._check(clear,"Salto | 30m with steering only after touchdown")
		t._check(seen==(speed!=13.0) and not sf.bloom.node.is_visible_in_tree(),"Salto | saffron visible only during uncollected run")
		t._check(launches>8 and not early,"Salto | no discovery before landing")
		t._check(sf.shortcut.flung>flung and car.hp>=hp-.01,"Salto | loose goods and no damage")
		t._check(g.saffron==saffron+int(speed>12),"Salto | aerial flower "+str(speed))
		t._check(sf.shortcut.found_runs==count+1,"Salto | discovery only once")
		t._check(reached and sf.gate_in.broken and "arroyuelo" in g.stats.get("atajos",[]),"Salto | complete "+str(speed))
	t._check(sf.ID in g.stats.get("saffron_hidden",[]) and sf.bloom.gone and not sf.bloom.node.visible,"Salto | saved and hidden")
	g.in_car = null
	car.global_transform = saved
	car.set_speed(Vector2.ZERO)
	sf._reset()
	g.player.show()
	var r = g.recadera
	var row: Dictionary = g.props.ramps.filter(func(a):return a.has("arroyuelo"))[0]
	var bikes = preload("res://scripts/prueba_saltomoto.gd").new()
	bikes._mount(t,g,10,sf.lip-sf.axis*16,row.h,9.0)
	var slow_jump := false
	for i in range(Engine.physics_ticks_per_second*5):
		await g.get_tree().physics_frame
		if not r.riding:
			break
		if not r.jump.flying:
			r.speed = minf(r.speed,9.0)
		r.tick(dt,1.0,0.0,false)
		if sf.in_flight:
			slow_jump = not sf.fast
			break
	t._check(slow_jump,"Salto | slow motorcycle does not qualify for saffron")
	sf._reset()
	bikes._mount(t,g,10,sf.lip-sf.axis*16,row.h,16.0)
	var flew := false
	for i in 330:
		await g.get_tree().physics_frame
		if not r.riding:
			break
		var to_lane: Vector2 = sf.CROSS+exit*((g.player.p-sf.CROSS).dot(exit)+12.0)-g.player.p
		var steering := clampf(angle_difference(g.player.h,atan2(to_lane.x,to_lane.y))*1.8,-1.0,1.0)
		r.tick(dt,1.0,steering if flew and not r.jump.flying else 0.0,false)
		if r.jump.flying and not flew:
			print("SALTO moto ",g.player.global_position," ",r.speed)
		if r.jump.flying:
			flew = true
		elif flew and (g.player.p-sf.CROSS).dot(exit)>30.0:
			break
	print("ALTO motorbike ",g.player.p)
	t._check((g.player.p-sf.CROSS).dot(exit)>29.0,"Salto | motorcycle exit")
	t._check(flew and r.riding!=null and (g.player.p-sf.lip).dot(sf.axis)>6.4,"Salto | moto")
	t._check(g.saffron==saffron+1,"Salto | no second flower")
	r.dismount(false)
	sf.shortcut.mend()
	await t._frames(2)
	t._check(not sf.gate_in.broken and not sf.gate_in.shape.disabled and sf.shortcut.things.all(func(o): return not o.gone),"Salto | gate and stock restored")
	g.set_physics_process(true)
