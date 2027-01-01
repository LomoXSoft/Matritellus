extends RefCounted
## --selftest --lote=rampas-pueblo. No traffic or mid-air correction.
## Try the actual driveable bodies, including the two temporary harvest jumps.

func _car(t,g,row: Dictionary, speed: float, van: bool) -> void:
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var f := Vector2(sin(row.h),cos(row.h))
	var p: Vector2 = row.p
	# Spawn on the dirt before the dock, never inside the elevated slab.
	var dock := row.has("muelle")
	var runup: float = p.distance_to(Dock.START)+3.0 if dock else 21.0
	car.setup("z15" if van else "panda",0xd98b30,p-f*runup,row.h)
	await t._frames(3)
	var dt := 1.0/Engine.physics_ticks_per_second
	var v := speed/3.6
	car.set_speed(f*v)
	var peak := -1.0
	var flying := false
	var land := 0.0
	var along := -runup
	var gap := 0.0
	var up := 1.0
	for k in range(ceili(6.0/dt)):
		await g.get_tree().physics_frame
		var offset: Vector2 = car.p-p
		along = offset.dot(f)
		var throttle := .6 if along<0 else .22
		if along < -5.0:
			throttle = clampf((v-car.forward_speed())*2,0.0,1.0)
		car.drive(throttle,0.0,false,not dock,dt)
		if along < 2.0:
			continue
		peak = maxf(peak,car.global_position.y-MapData.height(car.p))
		if along>3 and car.airborne():
			flying = true
		if flying and along>6 and land==0.0 and not car.airborne():
			land = along
		gap = maxf(gap,absf(offset.cross(f)))
		up = minf(up,car.global_basis.y.y)
		if (along>maxf(land+5.0,20 if dock else 31) and land>0.0) or along>60.0:
			break
	t._check(peak>1.0 and land>6 and along>=land+5.0 and up>.72 and gap<1.6,
		"Ramp %s %d km/h peak %.2f land %.2f end %.2f drift %.2f up %.2f"%[p,speed,peak,land,along,gap,up])
	g.cars.erase(car)
	car.queue_free()
	await t._frames(2)

func _bike(t,g,row: Dictionary,speed := 17.0) -> void:
	var rider = g.recadera
	var f := Vector2(sin(row.h),cos(row.h))
	var p: Vector2 = row.p
	var dt := 1.0/Engine.physics_ticks_per_second
	var bikes := preload("res://scripts/prueba_saltomoto.gd").new()
	bikes._mount(t,g,10,(Dock.START-f*3.0 if row.has("muelle") else p-f*13.0),row.h,speed)
	var flew := false
	var landed := false
	for k in range(ceili(4.0/dt)):
		await g.get_tree().physics_frame
		if not rider.riding:
			break
		rider.tick(dt,1.0,0.0,false)
		if rider.jump.flying:
			flew = true
		elif flew and not rider.jump.active():
			landed = rider.riding!=null and not g.player.is_knocked() and (g.player.p-p).dot(f)>6.0
			break
	t._check(landed,"Rula RR %s at %.1f m/s"%[p,speed])
	if row.has("muelle"):
		var bloom: Dictionary = g.props.get_node("MuelleCurtidores").bloom
		t._check(bloom.get("gone",false) and Dock.ID in g.stats.get("saffron_hidden",[]) and not bloom.node.visible,
			"Curtidores, airborne pickup recorded")
	rider.dismount(false)
	rider.bikes[10].global_transform = rider.parking[10]
	await t._frames(3)

const Dock := preload("res://scripts/muelle_curtidores.gd")

func _dock(t,g) -> void:
	var dock = g.props.get_node_or_null("MuelleCurtidores")
	t._check(dock!=null and g.props.ramps.any(func(r): return r.has("muelle")),"Curtidores dock and plate")
	if dock==null:
		return
	var index: int = g.flowers.find(dock.bloom)
	t._check(index>=0 and not g._flower_there(index),"No picking from the ground")
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var error := 0.0
	for x in [-1.6,0.0,1.6,2.7,4.55,6.1]:
		var samples := PackedFloat32Array()
		for i in 168:
			var z := i*.25
			# Sample both sides of the vertical face, where both heights are valid.
			if x<Dock.BAY and is_equal_approx(z,Dock.FORK+Dock.RUN):
				samples.append(z-.01)
				samples.append(z+.01)
			else:
				samples.append(z)
		for z in samples:
			var q := Dock.point_at(x,z)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(q,3),MapData.at(q,-.3),1))
			if hit.is_empty():
				error = INF
				break
			var delta := absf(hit.position.y-MapData.foot(q))
			if delta>.04 and delta>error:
				print("Curtidores x=",x," z=",z," foot=",MapData.foot(q)," wheel=",hit.position.y)
			error = maxf(error,delta)
	t._check(error<.04,"Curtidores, wheel ray vs feet on both routes, worst %.3f m"%error)
	# Drive back up the bypass, across the dock and out of the sliding gate.
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup("panda",0xb26032,Dock.point_at(4.55,42),atan2(-Dock.AXIS.x,-Dock.AXIS.y))
	await t._frames(5)
	car.set_speed(-Dock.AXIS*7.0)
	var dt := 1.0/Engine.physics_ticks_per_second
	var clear := true
	for k in ceili(9.0/dt):
		await g.get_tree().physics_frame
		car.drive(clampf(7.0-car.forward_speed(),0.0,1.0),0.0,false,false,dt)
		clear = clear and not car.airborne()
		if (car.p-Dock.START).dot(Dock.AXIS)<-2.0:
			break
	t._check(clear and (car.p-Dock.START).dot(Dock.AXIS)<-2.0,"Return to Curtidores without a jump")
	g.cars.erase(car)
	car.queue_free()
	await t._frames(2)

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	# A previous suite can leave an incoming call ringing. With game ticks
	# stopped it would block every subsequent attempt to mount the bike.
	if g.phone_call != null:
		g._hang_up()
	g.set_physics_process(false)
	var old_limit: int = g.traffic.max_cars
	var blind: bool = g.dev_blind
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.dev_blind = true
	g.set_rain(false,1e9)
	await _dock(t,g)
	await preload("res://scripts/prueba_cubiertas.gd").new().run(t,g)
	await preload("res://scripts/prueba_descenso.gd").new().run(t,g)
	await preload("res://scripts/prueba_bascula.gd").new().run(t,g)
	await preload("res://scripts/prueba_descenso_hondo.gd").new().run(t,g)
	await preload("res://scripts/prueba_vendimia.gd").new().run(t,g)
	await preload("res://scripts/prueba_placas.gd").new().run(t,g)
	await preload("res://scripts/prueba_vuelo_aspas.gd").new().run(t,g)
	await preload("res://scripts/prueba_olvido.gd").new(g).free_drive(t,g)
	var a = g.aceite_saltos
	var initial: Array = g.props.ramps.duplicate()
	var sites: Array = g.props.jump_models.SITES
	for site in sites:
		t._check(initial.any(func(r): return r.p.distance_to(site[1])<.01),"Ramp present %s"%site[1])
	a.build()
	await t._frames(3)
	var crates: Array = a._bins.duplicate()
	t._check(a.tractors.size()==2 and crates.size()>=4 and crates.all(func(b): return b.get_meta("kind")=="cosecha"),"Harvest equipment")
	for row in g.props.ramps:
		if row.has("hondo"):
			await _bike(t,g,row,13.0)
		if row.has("bascula") or row.has("hondo") or row.has("vendimia") or row.has("placas"):
			await _bike(t,g,row)
			continue
		if row.has("arroyuelo") or row.has("cubiertas") or row.has("descenso") or row.has("aspas") or row.has("olvido"):
			continue # tested on the full routes
		var oil: bool = a._ramp_rows.has(row)
		for speed: float in ([60.0,80.0,100.0] if oil else [55.0,75.0]):
			await _car(t,g,row,speed,oil or speed==55.0)
		await _bike(t,g,row)
	if not crates.is_empty():
		g.props._knock(crates[0],Vector3.FORWARD*9.0)
	a.clear()
	await t._frames(2)
	t._check(initial==g.props.ramps and crates.all(func(b): return not is_instance_valid(b)),"Harvest cleanup")
	g.traffic.max_cars = old_limit
	g.dev_blind = blind
	g.set_physics_process(true)
