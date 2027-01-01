extends RefCounted
## Run from the village ramp suite. The two lips have to be reached from
## below, since spawning a car on the terrain here puts it inside the store.
const Yard := preload("res://scripts/cubiertas_curtidores.gd")

func run(t,g) -> void:
	var yard = g.props.get_node_or_null("CubiertasCurtidores")
	t._check(yard!=null and g.props.ramps.filter(func(r): return r.has("cubiertas")).size()==2,"Curtidores roof route")
	if yard==null:
		return
	var index: int = g.flowers.find(yard.bloom)
	t._check(index>=0 and not g._flower_there(index),"Curtidores roof saffron is air only")
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var error := 0.0
	for z in [-3.4,-3.15,-1.9,-1.4,-.8,0,1.65,2.4,3.55]:
		for i in range(50,1150):
			if i!=int(10*Yard.JUMP): # At the lip both levels are valid.
				error = maxf(error,_gap(space,Yard.at(i*.1,z)))
	for u in [47.5,50.5,53.5]:
		for i in range(65,300):
			error = maxf(error,_gap(space,Yard.at(u,i*.1)))
	t._check(error<.04,"Curtidores warehouse, roof and side entrance wheel/foot mismatch %.4f m"%error)
	await _drive(t,g,"panda",45)
	t._check(yard.bloom.get("gone",false) and Yard.ID in g.stats.get("saffron_hidden",[]),"Curtidores roof saffron collected")
	await _drive(t,g,"z15",30,true)
	await _drive(t,g,"moto",45)
	g.player.show()

func _gap(space: PhysicsDirectSpaceState3D,p: Vector2) -> float:
	var foot := Vector3(p.x,MapData.foot(p),p.y)
	var dy := Vector3.UP*.3
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+dy,foot-dy,1))
	return INF if hit.is_empty() else absf(hit.position.y-foot.y)

# Steering and throttle are test inputs only. Never change the pose or speed
# after the run has started. On the second roof, slow down for the bend.
func _drive(t,g,kind: String,kmh: float,bypass := false) -> void:
	var r = g.recadera
	var car
	var bike := kind=="moto"
	var yaw := atan2(Yard.E.x,Yard.E.y)
	var start := -1.7 if bypass else Yard.CENTRE
	var p := Yard.at(3,start)
	var dt := 1.0/Engine.physics_ticks_per_second
	var speed := kmh/3.6
	g.player.visible = bike
	if bike:
		preload("res://scripts/prueba_saltomoto.gd").new()._mount(t,g,10,p,yaw,speed)
	else:
		car = load("res://scripts/car.gd").new()
		g.add_child(car)
		car.setup(kind,0xbc4d30,p,yaw)
		g._enter_car(car)
		await t._frames(7)
		car.set_speed(Yard.E*speed)
	var air := false
	var exit_air := false
	var land := 0.0
	var exit_land := 0.0
	var q := Vector2.ZERO
	var goals: Array[Vector2] = []
	for j in 17:
		var a := j*1.364/16
		goals.append(Vector2(Yard.TURN+16*sin(a),16-16*cos(a)))
	for j in 22:
		goals.append(Yard.LIP+Yard.OUT*(j*2-5))
	for k in ceili(28.0/dt):
		await g.get_tree().physics_frame
		if bike and not r.riding:
			break
		var point: Vector2 = g.player.p if bike else car.p
		q = Yard.local(point)
		var heading: float = g.player.h if bike else car.h
		var vel: float = r.speed if bike else car.forward_speed()
		var flying: bool = r.jump.flying if bike else car.airborne()
		if q.x>76 and q.x<102:
			if flying:
				air = true
			elif air and land==0:
				land = q.x
		if q.x>126 and q.y>19:
			if flying:
				exit_air = true
			elif exit_air and exit_land==0:
				exit_land = q.y
		var target := speed
		var turn := 0.0
		if q.x<102:
			var line := lerpf(start,-3,clampf((q.x-34)/20,0,1)) if bypass else start
			turn = wrapf(yaw-heading+(q.y-line)*.12,-PI,PI)*2.1
		else:
			target = 7.8 if q.y<7 else 12.8
			while goals.size()>1 and (q.distance_to(goals[0])<5.4 or q.distance_to(goals[0])>q.distance_to(goals[1])):
				goals.pop_front()
			var dest := Yard.at(goals[0].x,goals[0].y)-point
			turn = wrapf(atan2(dest.x,dest.y)-heading,-PI,PI)*(1.05 if bike else 1.8)
		var throttle := clampf((target-vel)*1.8,-1,1)
		turn = clampf(turn,-1,1)
		if bike:
			r.tick(dt,throttle,turn,false)
		else:
			car.drive(throttle,turn,false,false,dt)
		if q.y>56 or (k>470 and absf(vel)<.22) or q.x>153 or q.y< -13:
			break
	var crossed := not air if bypass else (air and land>Yard.LAND and land<102)
	t._check(crossed and exit_land>Yard.LIP.y and exit_land<47 and q.y>55 and absf(q.x-140)<3.7,
		"Curtidores %s link=%s landings %.2f / %.2f, exit %s"%[kind,bypass,land,exit_land,q])
	if bike:
		r.dismount(false)
		r.bikes[10].global_transform = r.parking[10]
	else:
		g._drop_car()
		g.cars.erase(car)
		car.queue_free()
	await t._frames(3)
