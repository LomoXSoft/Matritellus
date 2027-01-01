extends RefCounted
## Run by rampas-pueblo, without changing the state of the weather. Wet
## tests live in prueba_crecida so it can also verify the first rain.
const C := preload("res://scripts/variante_cauce.gd")
const P := C.Descenso
const Jump := preload("res://scripts/descenso_amarguillo.gd")

func run(t,g) -> void:
	var site = g.props.get_node_or_null("DescensoAmarguillo")
	t._check(site!=null and g.props.ramps.filter(func(r): return r.has("descenso")).size()==1,"Amarguillo crossing")
	if site==null:
		return
	var index: int = g.flowers.find(site.bloom)
	t._check(index>=0 and not g._flower_there(index),"No picking the river saffron on foot")
	var rows := C.rows(C.Trazo.ALTO)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var probe := preload("res://scripts/prueba_cubiertas.gd").new()
	var error := 0.0
	for i in rows.size()-1:
		var a: PackedVector3Array = rows[i][0]
		var b: PackedVector3Array = rows[i+1][0]
		if a[0].x < -791 or a[0].x > -525:
			continue
		for j in 7:
			for f in [.17,.42,.71,.95]:
				for e in [.04,.38,.72,.95]:
					var pos := a[j].lerp(a[j+1],e).lerp(b[j].lerp(b[j+1],e),f)
					error = maxf(error,probe._gap(space,Vector2(pos.x,pos.z)))
	t._check(error<.03,"Amarguillo riverbed and all three inclines, foot/wheel mismatch %.4f m"%error)
	error = 0.0
	for i in range(-78,0):
		for j in range(-56,57):
			var p := P.LIP+P.AXIS*i*.1+P.AXIS.orthogonal()*j*.1
			error = maxf(error,probe._gap(space,p))
	t._check(error<.04,"Amarguillo launch, foot/wheel mismatch %.4f m"%error)
	await _drive(t,g,true)
	t._check(site.bloom.get("gone",false) and Jump.ID in g.stats.get("saffron_hidden",[]),"Amarguillo airborne pickup recorded")
	await _drive(t,g,false)
	g.player.show()

# Survey points are used only for the test driver's steering. No control
# points or scripted impulses are passed to the live vehicle.
func _route(high: bool) -> Array:
	var rows = C.rows(C.Trazo.ALTO)
	var seq = [Vector3(-787,247,8),Vector3(-788,257,6.6),Vector3(-788.7,264.5,6),Vector3(-788,268.5,6),Vector3(-786,272,6.7),Vector3(-782.5,274.5,10)]
	for i in range(23,91):
		var r = rows[i][0]
		var p = (r[3]+r[4])*.5
		var v = 12.0
		if high:
			if i in range(26,34):
				p = (r[1]+r[2])*.5
				if i>=32: p = p.lerp(r[0],.45)
			if i==34:
				for j in P.TRACKS[0].size():
					var a = P.TRACKS[0][j]
					seq.append(Vector3(a.x,a.y,12 if j<4 else (8.15 if j<9 else 17)))
				for d in [-5,1,7,14,22]:
					var a = P.LIP+P.AXIS*d
					seq.append(Vector3(a.x,a.y,17 if d<14 else 8))
				for a in P.TRACKS[1].slice(2):
					seq.append(Vector3(a.x,a.y,7.8 if a.x<-668 else 11))
			if i>=34 and i<70: continue
			if i>=70 and i<=75:
				p = (r[5]+r[6])*.5
		if i>=80 and i<=90: p = (r[1]+r[2])*.5
		seq.append(Vector3(p.x,p.z,v))
	for a in P.TRACKS[2]:
		seq.append(Vector3(a.x,a.y,12 if a.x<-516 else (8 if a.x<-511 else 5.0)))
	var f=Vector2(.831,.556)
	for j in range(1,11):
		var theta=j*PI/20
		var q=Vector2(-507.6,455.45)+5.2*(sin(theta)*f-(1.0-cos(theta))*f.orthogonal())
		seq.append(Vector3(q.x,q.y,5.0))
	seq.append(Vector3(-509.3,469,8))
	seq.append(Vector3(-516,479,10.0))
	seq.append(Vector3(-523,489,12.0))
	return seq

func _drive(t,g,high: bool) -> void:
	var goals := _route(high)
	var car = load("res://scripts/car.gd").new()
	g.add_child(car)
	var start: Vector3 = goals[0]
	car.setup("panda",0xd98b30,Vector2(start.x,start.y),-.08)
	g._enter_car(car)
	var dt := 1.0/Engine.physics_ticks_per_second
	await t._frames(8)
	var i := 1
	var land := 0.0
	var flew := false
	var up := 1.0
	var depth := 0.0
	for k in ceili(58/dt):
		await g.get_tree().physics_frame
		var p: Vector2 = car.p
		var v: float = car.forward_speed()
		var look := clampf(v*.52,3.35 if i>=goals.size()-16 else 4.7,7.0)
		while i<goals.size()-1 and (Vector2(goals[i].x,goals[i].y).distance_to(p)<look or Vector2(goals[i].x,goals[i].y).distance_to(p)>Vector2(goals[i+1].x,goals[i+1].y).distance_to(p)):
			i += 1
		var dest := Vector2(goals[i].x,goals[i].y)-p
		var turn := clampf(wrapf(atan2(dest.x,dest.y)-car.h,-PI,PI)*1.95,-1,1)
		g._drive_car(car,dt,clampf((goals[i].z-v)*1.8,-1,1),turn,false)
		var rel := p-P.LIP
		if rel.length()<25.0:
			depth = minf(depth,car.global_position.y-MapData.height(p))
			if car.airborne() and rel.dot(P.AXIS)>0.0:
				flew = true
			elif flew and land==0.0:
				land = rel.dot(P.AXIS)
		up = minf(up,car.global_basis.y.y)
		if (dest.length()<4 and i==goals.size()-1) or (k>300 and absf(v)<.15) or dest.length()>30:
			break
	var ok := (flew and land>10) if high else (not flew and depth < -2.0)
	t._check(ok and up>.72 and car.p.distance_to(Vector2(-523,489))<4.2,
		"Amarguillo from pines to bridge, upper %s, landing %.2f m, up %.2f, end %s"%[high,land,up,car.p])
	g._drop_car()
	g.cars.erase(car)
	car.queue_free()
	await t._frames(3)
