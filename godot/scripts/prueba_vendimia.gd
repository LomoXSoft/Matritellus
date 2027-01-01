extends RefCounted
const Route := preload("res://scripts/salto_vendimia.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("SaltoVendimia")
	t._check(site!=null and site.gates.size()==2 and g.props.ramps.filter(func(row): return row.has("vendimia")).size()==1,"Vendimia gates and launch")
	if site==null or site.gates.size()!=2:
		return
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	for i in range(-150,231):
		for j in range(-19,20):
			var q := Route.LIP+Vector2(.1*i,.15*j)
			error = maxf(error,probe._gap(space,q))
	t._check(error<.01,"Unloading lane, grate and landing, foot/wheel mismatch %.5f m"%error)
	var id: int = g.flowers.find(site.bloom)
	t._check(id>=0 and not g._flower_there(id),"No picking the vendimia saffron on foot")
	await _drive(t,g,site,false)
	t._check(not site.bloom.get("gone",false),"Saffron still in the air after driving over the grate")
	await _drive(t,g,site,true)
	t._check(site.bloom.get("gone",false) and Route.ID in g.stats.get("saffron_hidden",[]),"Vendimia airborne pickup recorded")
	g.player.show()
	for gate in site.gates:
		await _parked(t,g,gate)

func _parked(t,g,gate: Dictionary) -> void:
	var saved: Vector2 = g.player.p
	g.player.p = gate.p
	g.player.sync()
	await t._frames(42)
	var van = preload("res://scripts/car.gd").new()
	g.add_child(van)
	van.setup("z15",0xe7d2ac,gate.p,gate.basis.get_euler().y)
	await t._frames(8)
	g.player.p = saved if saved.distance_to(gate.p)>28 else Vector2(446,-542)
	g.player.sync()
	await t._frames(48)
	t._check(gate.slide==1.0,"Loading door waits for a parked van at %s"%gate.p)
	g.cars.erase(van)
	van.queue_free()
	await t._frames(83)
	t._check(gate.slide==0.0,"Loading door shuts once clear at %s"%gate.p)
	g.player.p = saved
	g.player.sync()

# Steering targets only for the test driver. All movement is by throttle and steering.
func route(fast: bool) -> Array:
	var speed := 14.6 if fast else 4.1
	return [Vector3(351.3,-584.8,0),Vector3(356.15,-578.36,5.2),Vector3(361,-573,6),
		Vector3(366,-570,7),Vector3(374,-565.5,8),Vector3(382,-561,8),Vector3(386,-558,7.5),
		Vector3(390,-555,7.5),Vector3(394,-550.4,7.6),Vector3(398,-546,8),
		Vector3(402,-543.5,8.5),Vector3(409,-542.6,9),Vector3(418,-542.6,10),Vector3(426,-542.6,11),
		Vector3(433,-542.6,speed),Vector3(441,-542.6,speed),Vector3(449,-542.6,speed),
		Vector3(454,-542.6,speed),Vector3(460,-542.6,speed),Vector3(465,-542.6,speed),
		Vector3(474,-542.6,11),Vector3(484,-542.6,10),Vector3(493,-542.25,9),Vector3(500,-540.8,8.1),
		Vector3(505,-537.1,7.2),Vector3(508,-532,7),Vector3(508.6,-526,7.8),Vector3(508.6,-517,8),
		Vector3(509.7,-509,7),Vector3(511.6,-505,6.6),Vector3(514,-502,6.5),Vector3(518,-500.1,6.3),
		Vector3(523,-499.1,6.8),Vector3(528,-497,6),Vector3(533,-494.9,5.6),Vector3(538.2,-494.35,5.4),
		Vector3(541.5,-494.1,4.6),Vector3(544,-495.4,4.6),Vector3(545.45,-499,5),
		Vector3(546.6,-505,6),Vector3(549,-519,8)]

func _drive(t,g,site,fast: bool) -> void:
	var goals := route(fast)
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var start: Vector3 = goals[0]
	car.setup("panda",0xd98b30,Vector2(start.x,start.y),.65)
	g._enter_car(car)
	var dt := 1.0/Engine.physics_ticks_per_second
	await t._frames(8)
	var i := 1
	var opened := [false,false]
	var crossed := false
	var landed := 0.0
	var min_up := 1.0
	for k in ceili(55/dt):
		await g.get_tree().physics_frame
		var p: Vector2 = car.p
		var v: float = car.forward_speed()
		var look := clampf(v*.52,3.35,6.4)
		while i<goals.size()-1:
			var current := Vector2(goals[i].x,goals[i].y).distance_to(p)
			if current>=look and current<=Vector2(goals[i+1].x,goals[i+1].y).distance_to(p):
				break
			i += 1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-car.h,-PI,PI)*1.95,-1,1)
		g._drive_car(car,dt,clampf((goals[i].z-v)*1.8,-1,1),turn,false)
		for j in 2:
			if p.distance_to(site.gates[j].p)<1.5 and site.gates[j].slide==1.0:
				opened[j] = true
		var rel := p-Route.LIP
		if rel.length()<22:
			if absf(rel.x-6.7)<.65 and car.airborne()==fast:
				crossed = true
			if fast and crossed and not car.airborne() and landed==0.0:
				landed = rel.x
		min_up = minf(min_up,car.global_basis.y.y)
		if (dest.length()<4 and i==goals.size()-1) or (k>240 and absf(v)<.15) or dest.length()>30:
			break
	t._check(opened[0] and opened[1] and site.gates[0].slide==0 and site.gates[1].slide==0,"Vendimia gates open and close after passing")
	t._check(crossed and (not fast or landed>8) and min_up>.72 and car.p.distance_to(Vector2(549,-519))<4.2,
		"Vendimia Panda, fast %s, landing %.2f m, up %.2f, end %s"%[fast,landed,min_up,car.p])
	g._drop_car()
	g.cars.erase(car)
	car.queue_free()
	await t._frames(3)
