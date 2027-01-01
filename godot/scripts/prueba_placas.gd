extends RefCounted
const Plates := preload("res://scripts/atajo_placas.gd")
const Wine := preload("res://scripts/prueba_vendimia.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("AtajoPlacas")
	t._check(site!=null and site.gates.size()==1 and g.props.ramps.filter(func(row): return row.has("placas")).size()==1,"Placas gate and ramp")
	if site==null or site.gates.size()!=1:
		return
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	for i in range(-130,131):
		for j in range(-19,20):
			var q := Plates.LIP+Vector2(.1*i,.15*j)
			error = maxf(error,probe._gap(space,q))
	t._check(error<.01,"Placas bank, foot/wheel mismatch %.5f m"%error)
	await drive(t,g,true,"panda")
	await drive(t,g,false,"panda")
	await drive(t,g,true,"z15")
	g.player.show()
	await Wine.new()._parked(t,g,site.gates[0])

# Follow the winery's existing test line to its rear gate, then steer
# across the road, through the shed and onto the N-IVa. Test inputs only.
func route(fast: bool) -> Array:
	var speed := 14.5 if fast else 4.2
	var goals := Wine.new().route(fast).slice(0,35)
	goals.append_array([Vector3(538.2,-494.35,7),Vector3(544,-494.7,7),
		Vector3(551,-495.5,8),Vector3(556,-496.1,10),Vector3(562,-497.45,speed),
		Vector3(568,-497.8,speed),Vector3(575,-497.8,speed),Vector3(582,-497.8,speed),
		Vector3(588,-497.8,10),Vector3(593,-496.9,8.7),Vector3(598,-495.2,8.7),
		Vector3(604,-491.75,8.6),Vector3(610,-487.85,8.5),Vector3(615,-485.85,8.8),
		Vector3(621,-485.84,9),Vector3(635,-487.85,11),Vector3(651,-489.7,12),
		Vector3(660,-489.45,9),Vector3(668,-487.6,7),Vector3(674,-485.5,6),
		Vector3(679.5,-481.7,6),Vector3(682.2,-476,7),Vector3(687.5,-463.3,9)])
	return goals

func drive(t,g,fast: bool,kind: String) -> void:
	var goals := route(fast)
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var start: Vector3 = goals[0]
	car.setup(kind,0xd98b30,Vector2(start.x,start.y),.65)
	g._enter_car(car)
	var dt := 1.0/Engine.physics_ticks_per_second
	await t._frames(8)
	var i := 1
	var gate: Dictionary = g.props.get_node("AtajoPlacas").gates[0]
	var opened := false
	var crossed := false
	var landed := 0.0
	var min_up := 1.0
	var fly := false
	var entry := false
	for k in ceili(78/dt):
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
		if p.distance_to(gate.p)<1.5 and gate.slide==1.0:
			opened = true
		var rel := p-Plates.LIP
		if rel.length()<18 and rel.x>1.3:
			fly = fly or car.airborne()
			if absf(rel.x-5.0)<.6 and car.airborne()==fast:
				crossed = true
			if fly and not car.airborne() and landed==0.0:
				landed = rel.x
		if p.distance_to(Vector2(604,-491.75))<1.6:
			entry = true
		min_up = minf(min_up,car.global_basis.y.y)
		if (dest.length()<4 and i==goals.size()-1) or (k>240 and absf(v)<.15) or dest.length()>30:
			break
	t._check(opened and gate.slide==0,"Placas loading gate opens and closes")
	t._check(crossed and (landed>5 if fast else not fly) and entry and min_up>.72 and car.p.distance_to(Vector2(687.5,-463.3))<4.2,
		"Placas %s fast %s, landing %.2f m, up %.2f, end %s"%[kind,fast,landed,min_up,car.p])
	g._drop_car()
	g.cars.erase(car)
	car.queue_free()
	await t._frames(3)
