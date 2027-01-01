extends RefCounted
## Run by rampas-pueblo. Two complete drives through the same gate.
const Route := preload("res://scripts/ruta_bascula.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("RutaBascula")
	t._check(site!=null and g.props.ramps.filter(func(r): return r.has("bascula")).size()==1,"Silos loading yard")
	if site==null:
		return
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	for i in range(-76,141):
		if i==0:
			continue
		for j in range(-22,23):
			var p := Route.LIP+Route.F*(.1*i)+Route.F.orthogonal()*(.1*j)
			error = maxf(error,probe._gap(space,p))
	t._check(error<.05,"Silos fence crossing, foot/wheel mismatch %.4f m"%error)
	var through := true
	for x in [80.8,82,83.2]:
		for z in range(-1165,-1141):
			var p := Vector2(x,z)
			var floor_y := MapData.foot(p)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(x,Route.TOP+1,z),Vector3(x,Route.TOP-.25,z),1)
			through = through and absf(floor_y-MapData.height(p))<.08 and not space.intersect_ray(ray).is_empty()
			ray.from = Vector3(x,floor_y+.3,z)
			ray.to = Vector3(x,floor_y+2.10,z)
			through = through and space.intersect_ray(ray).is_empty()
	t._check(through,"Silos shed, two floors and clear headroom")
	await _drive(t,g,true)
	await _drive(t,g,false)
	g.player.show()

# Steering and throttle are ordinary inputs, only in the test.
func route(high: bool) -> Array:
	var goals := [Vector3(144,-1213.25,0),Vector3(134.5,-1210,8),Vector3(126,-1207,11),Vector3(120,-1204,12)]
	if high:
		goals.append_array([Vector3(110,-1198,11),Vector3(103.5,-1190.4,11),Vector3(95,-1182,10),Vector3(89.03,-1176,9)])
		for j in range(1,7):
			var a := PI/4*(1-j/6.0)
			goals.append(Vector3(106-24*cos(a),-1159-24*sin(a),8.6))
	else:
		goals.append_array([Vector3(107,-1199,13),Vector3(96,-1196,11),Vector3(88,-1191,9),Vector3(83,-1184,8),Vector3(82,-1178,9),Vector3(82,-1166,11)])
	goals.append_array([Vector3(82,-1154,12),Vector3(82,-1142,14),Vector3(82,-1132,13),
		Vector3(84.9,-1120,12),Vector3(85,-1113,12),Vector3(83.8,-1107,14),Vector3(82.36,-1101,14),
		Vector3(79.4,-1089,13),Vector3(76,-1083,7),Vector3(73,-1079,5),Vector3(73,-1076,4),
		Vector3(76,-1073.6,4),Vector3(82,-1071.6,7),Vector3(87,-1070.1,8),Vector3(95,-1067.5,9)])
	return goals

func _drive(t,g,high: bool) -> void:
	var goals := route(high)
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var start: Vector3 = goals[0]
	car.setup("panda",0xd98b30,Vector2(start.x,start.y),-1.24)
	g._enter_car(car)
	var dt := 1.0/Engine.physics_ticks_per_second
	await t._frames(8)
	var i := 1
	var shed := false
	var drop := false
	var opened := false
	var flew := false
	var land := 0.0
	var scale := false
	var site = g.props.get_node("RutaBascula")
	var up := 1.0
	for k in ceili(40/dt):
		await g.get_tree().physics_frame
		var p: Vector2 = car.p
		var v: float = car.forward_speed()
		var look := clampf(v*.5,2.4 if p.y> -1089 else 4.2,6.6)
		while i<goals.size()-1 and (Vector2(goals[i].x,goals[i].y).distance_to(p)<look or Vector2(goals[i].x,goals[i].y).distance_to(p)>Vector2(goals[i+1].x,goals[i+1].y).distance_to(p)):
			i += 1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-car.h,-PI,PI)*1.95,-1,1)
		g._drive_car(car,dt,clampf((goals[i].z-v)*1.8,-1,1),turn,false)
		if absf(p.x-82)<2 and absf(p.y+1150)<1:
			# The Panda's body origin rides ~9 cm below the tyre contact plane.
			var expected := Route.TOP if high else MapData.height(p)
			shed = shed or (not car.airborne() and absf(car.global_position.y-expected)<.23)
		if p.distance_to(site.centre)<1.9 and site.slide>7.5:
			opened = true
		if p.y>Route.END and p.y<Route.END+12.0 and car.airborne():
			drop = true
		var rel := p-Route.LIP
		if rel.length()<18 and rel.dot(Route.F)>0:
			if car.airborne():
				flew = true
			elif flew and land==0.0:
				land = rel.dot(Route.F)
		if p.distance_to(Vector2(78,-1072.85))<1.46:
			scale = scale or site.reading==roundi(car.mass)
		up = minf(up,car.global_basis.y.y)
		if (dest.length()<4 and i==goals.size()-1) or (k>300 and absf(v)<.15) or dest.length()>30:
			break
	t._check(opened and site.slide==0.0 and drop==high,"Silos sliding gate and roof edge, open %s, closed %s, drop %s"%[opened,site.slide==0.0,drop])
	t._check(shed and flew and land>6 and scale and up>.72 and car.p.distance_to(Vector2(95,-1067.5))<4.2,
		"Silos, upper %s, shed %s, fence %.2f m, weighed %s, up %.2f, end %s"%[high,shed,land,scale,up,car.p])
	g._drop_car()
	g.cars.erase(car)
	car.queue_free()
	await t._frames(3)
