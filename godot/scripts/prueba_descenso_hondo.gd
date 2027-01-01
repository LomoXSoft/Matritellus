extends RefCounted
const Route := preload("res://scripts/descenso_hondo.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("DescensoHondo")
	t._check(site!=null and site.gates.size()==2 and g.props.ramps.filter(func(row): return row.has("hondo")).size()==1,"Camino Hondo yard, gates and launch")
	if site==null or site.gates.size()!=2:
		return
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	for i in range(1,site.high.size()):
		var a: Vector2 = site.high[i-1]
		var b: Vector2 = site.high[i]
		var n := a.direction_to(b).orthogonal()
		for j in 6:
			for k in range(-19,20):
				var q := a.lerp(b,(j+.46)/6)+n*(k*.15)
				error = maxf(error,probe._gap(space,q))
	# Include the exact seams and the back slope when rolling over slowly.
	for i in range(-76,141):
		for j in range(-22,23):
			var q := Route.LIP+Route.F*(.1*i)+Route.F.orthogonal()*(.1*j)
			error = maxf(error,probe._gap(space,q))
	t._check(error<.035,"Camino Hondo, bank and lip, foot/wheel mismatch %.5f m"%error)
	# The lean-to used to have an invisible corner in the grey doorway.
	var clear := true
	for x in [409.0,410.1,411.25]:
		clear = clear and not t._parcel_wall(space,Vector2(x,-336.8),Vector2(x,-330.05))
	t._check(clear,"Clear to turn behind the grey gate")
	var id: int = g.flowers.find(site.bloom)
	t._check(id>=0 and not g._flower_there(id),"No picking the Camino Hondo saffron on foot")
	await _drive(t,g,site,false)
	t._check(not site.bloom.get("gone",false),"Saffron still in the air after the low crossing")
	await _drive(t,g,site,true)
	t._check(site.bloom.get("gone",false) and Route.ID in g.stats.get("saffron_hidden",[]),"Camino Hondo airborne pickup recorded")
	g.player.show()
	await _parked(t,g,site.gates[1])

func _parked(t,g,gate: Dictionary) -> void:
	var saved: Vector2 = g.player.p
	g.player.p = gate.p+Vector2(.6,2.4)
	g.player.sync()
	await t._frames(30)
	var van = preload("res://scripts/car.gd").new()
	g.add_child(van)
	van.setup("z15",0xe7d2ac,gate.p,.14)
	await t._frames(8)
	g.player.p = saved
	g.player.sync()
	await t._frames(50)
	t._check(gate.angle>1.5,"Camino Hondo gate waits for a parked van")
	g.cars.erase(van)
	van.queue_free()
	await t._frames(50)
	t._check(gate.angle==0.0,"Grey leaves shut when clear")

# Only the test driver uses these points. Both runs start at rest on the road.
func route(site,upper: bool) -> Array:
	var goals := [Vector3(345,-390.65,0),Vector3(350,-386.1,5),Vector3(355,-384,6),Vector3(359.8,-383.4,6),Vector3(364.65,-383.3,6),Vector3(371,-383.4,6.6)]
	if upper:
		for i in site.high.size()-1:
			var p: Vector2 = site.high[i]
			var v := 7.4 if i<9 else (9.0 if i<20 else (8.2 if i<27 else 13.1))
			goals.append(Vector3(p.x,p.y,v))
		for d in [0,5,10,14]:
			var p: Vector2 = Route.LIP+Route.F*d
			goals.append(Vector3(p.x,p.y,13.15 if d<14 else 8.0))
		for p in Route.LAND.slice(2):
			goals.append(Vector3(p.x,p.y,5.5))
	else:
		for p in Route.LOW.slice(1):
			goals.append(Vector3(p.x,p.y,8.5 if p.x<405 else 6))
	for p in Route.OUT.slice(1):
		goals.append(Vector3(p.x,p.y,6.6))
	goals.append_array([Vector3(416,-312,6.3),Vector3(422,-303,8),Vector3(429,-293,9)])
	return goals

func _drive(t,g,site,upper: bool) -> void:
	var goals := route(site,upper)
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var start: Vector3 = goals[0]
	car.setup("panda",0xd98b30,Vector2(start.x,start.y),.85)
	g._enter_car(car)
	var dt := 1.0/Engine.physics_ticks_per_second
	await t._frames(8)
	var i := 1
	var opened := [false,false]
	var crossed := false
	var landed := 0.0
	var min_up := 1.0
	for k in ceili(42/dt):
		await g.get_tree().physics_frame
		var p: Vector2 = car.p
		var v: float = car.forward_speed()
		var look := clampf(v*.51,3.15 if p.y> -365 else 4.25,5.7)
		while i<goals.size()-1:
			var current := Vector2(goals[i].x,goals[i].y).distance_to(p)
			if current>=look and current<=Vector2(goals[i+1].x,goals[i+1].y).distance_to(p):
				break
			i += 1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-car.h,-PI,PI)*1.95,-1,1)
		g._drive_car(car,dt,clampf((goals[i].z-v)*1.8,-1,1),turn,false)
		for j in 2:
			if p.distance_to(site.gates[j].p)<1.5 and site.gates[j].angle>1.5:
				opened[j] = true
		var rel := p-Route.LIP
		if rel.length()<18:
			if p.distance_to(Route.LIP+Route.F*8)<1.5 and car.airborne()==upper:
				crossed = true
			if upper and crossed and not car.airborne() and landed==0.0:
				landed = rel.dot(Route.F)
		min_up = minf(min_up,car.global_basis.y.y)
		if (dest.length()<4 and i==goals.size()-1) or (k>240 and absf(v)<.15) or dest.length()>30:
			break
	t._check(opened[0] and opened[1] and site.gates[0].angle==0 and site.gates[1].angle==0,"Camino Hondo gates open and close after passing")
	t._check(crossed and (not upper or landed>8) and min_up>.72 and car.p.distance_to(Vector2(429,-293))<4.2,
		"Camino Hondo upper %s, landing %.2f m, up %.2f, end %s"%[upper,landed,min_up,car.p])
	g._drop_car()
	g.cars.erase(car)
	car.queue_free()
	await t._frames(3)
