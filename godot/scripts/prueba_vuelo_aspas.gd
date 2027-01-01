extends RefCounted
const Route := preload("res://scripts/vuelo_aspas.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("VueloAspas")
	t._check(site!=null and site.gates.size()==1 and g.props.ramps.filter(func(row): return row.has("aspas")).size()==1,"Aspas roofs, gate and launch")
	if site==null or site.gates.size()!=1:
		return
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	var count := 0
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for path in [site.climb,site.descent]:
		for i in range(1,path.size()):
			var a: Vector2 = path[i-1]
			var b: Vector2 = path[i]
			var side := a.direction_to(b).orthogonal()
			for j in 8:
				for k in range(-14,15):
					var q := a.lerp(b,(j+.51)/8)+side*(k*.135)
					var gap := probe._gap(space,q)
					error = maxf(error,gap)
					count+=1
	t._check(error<.035,"Aspas wheel/foot mismatch %.5f m (%d samples)"%[error,count])
	var index: int = g.flowers.find(site.bloom)
	t._check(index>=0 and not g._flower_there(index),"No picking the Aspas saffron on foot")
	await _drive(t,g,site,"panda",10,false)
	t._check(not site.bloom.get("gone",false),"Saffron stays above the road")
	await _drive(t,g,site,"panda",14.5,true)
	t._check(site.bloom.get("gone",false) and Route.ID in g.stats.get("saffron_hidden",[]),"Aspas airborne pickup recorded")
	await _drive(t,g,site,"z15",14.5,true)
	await _drive(t,g,site,"moto",14.5,true)
	g.player.show()
	await preload("res://scripts/prueba_vendimia.gd").new()._parked(t,g,site.gates[0])

func route(site,upper: bool,speed: float) -> Array:
	var goals := [Vector3(-670,-654.6,0),Vector3(-677.1,-664.3,9),Vector3(-685,-678.3,9)]
	if upper:
		for i in site.climb.size()-1:
			var p: Vector2 = site.climb[i]
			goals.append(Vector3(p.x,p.y,8.5 if i<7 else speed))
		for d in [0,5,10,14]:
			var p: Vector2 = Route.LIP+Route.F*d
			goals.append(Vector3(p.x,p.y,speed))
		for i in range(2,site.descent.size()):
			var p: Vector2 = site.descent[i]
			goals.append(Vector3(p.x,p.y,8.7 if i<11 else (6.4 if i<21 else 4.65)))
		goals.append_array([Vector3(-618,-750.3,4.55),Vector3(-614.4,-748.97,5.25),Vector3(-607,-747.58,7.2)])
	else:
		goals.append_array([Vector3(-699,-702.9,10),Vector3(-705.7,-714.6,10),Vector3(-713.7,-734.7,9),Vector3(-720.2,-750.5,4.2),Vector3(-718.3,-755.2,4.1),Vector3(-711,-756.5,6),Vector3(-687.1,-760.1,10),Vector3(-666,-756.76,10),Vector3(-634,-751.7,10),Vector3(-607,-747.58,9)])
	goals.append_array([Vector3(-598.3,-746.16,5.8),Vector3(-594.5,-744,5.2),Vector3(-591.3,-736.5,5.6),Vector3(-587,-726,8.1),Vector3(-582.2,-714.3,9.0)])
	return goals

func _drive(t,g,site,kind: String,speed: float,upper: bool) -> void:
	var r = g.recadera
	var car
	var bike := kind=="moto"
	var goals := route(site,upper,speed)
	var start := Vector2(goals[0].x,goals[0].y)
	var yaw := atan2(-7.1,-9.7)
	g.player.visible = bike
	if bike:
		preload("res://scripts/prueba_saltomoto.gd").new()._mount(t,g,10,start,yaw,0)
	else:
		car = load("res://scripts/car.gd").new()
		g.add_child(car)
		car.setup(kind,0xb6d4e6,start,yaw)
		g._enter_car(car)
		await t._frames(7)
	var dt := 1.0/Engine.physics_ticks_per_second
	var i := 1
	var gate := false
	var crossed := false
	var landed := 0.0
	var min_up := 1.0
	var p := start
	var delays := 0
	for k in ceili(39/dt):
		await g.get_tree().physics_frame
		if bike and not r.riding:
			break
		p = g.player.p if bike else car.p
		var heading: float = g.player.h if bike else car.h
		var vel: float = r.speed if bike else car.forward_speed()
		var flying: bool = r.jump.flying if bike else car.airborne()
		var look := clampf(vel*.50,3.55,6.6)
		while i<goals.size()-1:
			var current := Vector2(goals[i].x,goals[i].y).distance_to(p)
			if current>=look and current<=Vector2(goals[i+1].x,goals[i+1].y).distance_to(p):
				break
			i+=1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var throttle := clampf((goals[i].z-vel)*1.8,-1,1)
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-heading,-PI,PI)*(1.12 if bike else 1.92),-1,1)
		if bike:
			r.tick(dt,throttle,turn,false)
		else:
			car.drive(throttle,turn,false,false,dt)
			min_up = minf(min_up,car.global_basis.y.y)
		var rel := p-Route.LIP
		if rel.length()<27:
			if p.distance_to(Route.LIP+Route.F*Route.AIR)<1.9 and flying:
				crossed = true
			if crossed and not flying and landed==0.0:
				landed = rel.dot(Route.F)
		if site.gates[0].slide>.99 and p.distance_to(site.gates[0].p)<2:
			gate=true
		delays = delays+1 if absf(vel)<.25 else 0
		if (dest.length()<4 and i==goals.size()-1) or delays>2/dt or dest.length()>45:
			break
	t._check(crossed==upper and (not upper or (landed>9 and gate and site.gates[0].slide==0)) and min_up>.76 and p.distance_to(Vector2(-582.2,-714.3))<4.2,
		"Aspas %s upper %s, landing %.2f m, up %.2f, gate %s, end %s"%[kind,upper,landed,min_up,gate,p])
	if bike:
		r.dismount(false)
		r.bikes[10].global_transform = r.parking[10]
	else:
		g._drop_car()
		g.cars.erase(car)
		car.queue_free()
	await t._frames(4)

