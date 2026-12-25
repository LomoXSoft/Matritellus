extends "res://scripts/parcela.gd"
## Juan Carlos I, looking west from Las Terradas. X follows the road,
## positive Z is the Camino de Consuegra side. Leave both road graphs alone.
const ORIGIN := Vector2(-554,175.05)
const ALONG := Vector2(-0.9774,0.211)
const WHITE := 0xfff6df
const RED := 0xbf3b30
const BLUE := 0x205dbe
const PARK := [[11,-1,"z15",0xf4f4f0],[20,-1,"panda",0x293348],[28,-1,"cuatrolatas",0x91a7af],
	[49,-1,"panda",0xedece3],[24,1,"panda",0xeeeef1],[60,1,"z15",0x54283a]]
var lamps := []
var signs := []
var trees := []
var booth
var exit_road
var parked := []
var benches: Array[Vector2] = []
var next_car := 0
var cooldown := 0.0

func build(world) -> void:
	W = world
	name = "AvenidaTerradas"
	W.add_child(self)
	_frame(ORIGIN,ALONG.normalized(),MapData.height(ORIGIN))
	_mats["grey"] = W._tmat(0xcfc3af,"pavement",1.94)
	_mats["rose"] = W._tmat(0xc99284,"pavement",1.68)
	_mats["grit"] = W._tmat(0xc9b89d,"asphalt",1.2)
	_mats["road"] = W._tmat(0x77727a,"asphalt",3.0)      # (as the streets it runs into: it was paler, and it showed at both ends)
	# The two one-way centre lines converge before the side track.
	var stations := [-4.1,0.0,12.0,174.0,205.0,221.0,229.0,238.0,248.0,285.0,303.0]
	for i in stations.size()-1:
		var a: float = stations[i]
		var b: float = stations[i+1]
		if a<229:
			_strip(a,b,-_width(a),_width(a),-_width(b),_width(b),0.041,"road")
		for side: int in [-1,1]:
			var edge_a := _mid(a)+side*_width(a)
			var edge_b := _mid(b)+side*_width(b)
			var span := 2.82
			if a<12:
				span = 2.39 if side<0 else 3.86
			# Leave the mouth of the track open at the merge.
			if side<0 and a<0:
				continue
			if side>0 and a>=229 and a<238:
				continue
			_lay(a,b,edge_a,edge_a+side*span,edge_b,edge_b+side*span,0.068,"rose" if a<12 else "grey")
			# (no paler lane for the parked cars: level with the road and in the pavement's colour, it looked like a pavement
			# that did not meet its kerb: the user, 25 Dec 2026)
			_kerb(a,b,edge_a,edge_b,side)
	# Connect both pavements to the existing bar terrace and the planted island.
	_lay(0,12,-9.6,-10.48,-9.6,-9.79,0.067,"rose")
	_lay(8.9,22.0,9.95,15.0,9.95,12.76,0.059,"grey")
	_corner()
	_crossing()
	_divider()
	_commit()
	# The roundabout and the rest of the town keep their own street furniture.
	for x in range(0,304,12):
		var p := spot(x+4,_mid(x+4))
		W.sin_muebles.append(Rect2(p-Vector2(7.5,11.0),Vector2(15,22)))
	_plant()
	for i in 10:
		_lamp(4.28+22.9*i,i==0)
	_signpost(-0.88,-8.43,"no",1)
	_signpost(-0.86,8.07,"walk",1)
	_signpost(3.43,-8.14,"walk",-1)
	_signpost(213.0,6.83,"merge",1)
	for seat_at in benches:
		var dir := spot(0,0)-spot(0,1)
		W.extra_props.append(["bench",seat_at,atan2(dir.x,dir.y),0])
	booth = preload("res://scripts/red_cabinas.gd").new()
	booth.build(W,spot(7.8,10.45),spot(7.8,9.45)-spot(7.8,10.45))
	exit_road = preload("res://scripts/salida_consuegra.gd").new()
	exit_road.build(W)

func _mid(x: float) -> float:
	if x<=174:
		return 0
	if x<=205:
		return lerpf(0,-0.52,(x-174)/31.0)
	if x<=234:
		return lerpf(-0.52,-1.31,(x-205)/29.0)
	return lerpf(-1.31,-1.76,(x-234)/78.0)

func _width(x: float) -> float:
	if x<174:
		return 7.24
	if x<205:
		return lerpf(7.24,6.73,(x-174)/31.0)
	return lerpf(6.73,4.52,clampf((x-205)/29.0,0,1))

func _v(x: float,z: float,y: float) -> Vector3:
	return Vector3(x,ground(x,z)+y,z)

func _lay(a: float,b: float,l: float,r: float,s: float,t: float,y: float,key) -> void:
	_lay_map(PackedVector2Array([spot(a,l),spot(b,s),spot(b,t),spot(a,r)]),y,key)

func _strip(a: float,b: float,l: float,r: float,s: float,t: float,y: float,key) -> void:
	_lay(a,b,l+_mid(a),r+_mid(a),s+_mid(b),t+_mid(b),y,key)

func _kerb(a: float,b: float,z0: float,z1: float,side: int) -> void:
	var steps := ceili((b-a)/(0.78 if a<12 else 3.8))
	for i in steps:
		var x := lerpf(a,b,float(i)/steps)
		var xx := lerpf(a,b,float(i+1)/steps)
		var z := lerpf(z0,z1,float(i)/steps)
		var zz := lerpf(z0,z1,float(i+1)/steps)
		var color := 0xe9a33e if side==1 and a<21 else 0xb9afa1
		if x<3.4 and side==-1:
			color = RED if i%2 else WHITE
		var h := 0.081 if a<12 and absf(x)<2.1 else 0.134
		_edge(x,xx,z,zz,side,h,color)

func _edge(a: float,b: float,z: float,zz: float,side: int,h: float,key) -> void:
	var p := _v(a,z,h)
	var q := _v(b,zz,h)
	var n := Vector3(0,0,side)
	quad(p,q,q+n*0.19,p+n*0.19,key,Vector3.UP)
	quad(p,q,q-Vector3.UP*0.19,p-Vector3.UP*0.19,key,-n)
	quad(p+n*0.19,q+n*0.19,q+n*0.19-Vector3.UP*0.13,p+n*0.19-Vector3.UP*0.13,key,n)

func _corner() -> void:
	# The axis of Las Terradas passes (-6.26,-9.05) here in this frame.
	# Keep the radius on the pavement, beyond the 3.75 m half carriageway.
	var c := Vector2(0,-9.05)
	var path := PackedVector2Array([spot(0,-9.05),spot(-1.81,-9.05),spot(-0.32,-12.14),spot(0,-12.14)])
	_lay_map(path,0.069,"rose")
	# The procedural crossing on the side street runs into the corner.
	# Resurface the junction and carry the zebra across the avenue.
	var mouth := PackedVector2Array([spot(-12.4,-5.22),spot(-9.13,-11.88),spot(-2.41,-8.59),spot(-1.42,-7.2),spot(-1.42,5.51),spot(-10.51,5.51)])
	_lay_map(mouth,0.049,"road")
	_lay(0,1.43,-10.46,-11.47,-9.17,-10.11,0.061,"rose")
	for i in 8:
		var a := c+Vector2.from_angle(PI/2+i*PI/16)*1.81
		var b := c+Vector2.from_angle(PI/2+(i+1)*PI/16)*1.81
		var p := _v(a.x,a.y,0.136)
		var q := _v(b.x,b.y,0.136)
		var v := _v(c.x,c.y,0.069)
		var ink := RED if i%2 else WHITE
		tri(v,_v(a.x,a.y,0.069),_v(b.x,b.y,0.069),"rose",Vector3.UP)
		quad(p,q,q.lerp(v,0.12),p.lerp(v,0.12),ink,Vector3.UP)
		quad(p,q,q-Vector3.UP*0.21,p-Vector3.UP*0.21,ink,(p-v).normalized())

func _crossing() -> void:
	for i in range(-7,7):
		_lay(-0.21,2.51,i+0.22,i+0.76,i+0.22,i+0.76,0.063,WHITE)
	_lay(2.84,3.19,-6.84,-0.5,-6.84,-0.5,0.064,WHITE)
	_lay(-1.14,-0.83,0.56,6.79,0.56,6.79,0.064,WHITE)

func _divider() -> void:
	for i in 207:
		var a := 4.1+i
		var b := a+1
		var ink := WHITE if i%2 else RED
		for side: int in [-1,1]:
			_edge(a,b,_mid(a)+0.46*side,_mid(b)+0.46*side,-side,0.196,ink)
		_strip(a,b,-0.278,0.278,-0.278,0.278,0.153,"grit")
	for x: float in [4.1,211.1]:
		var p := _v(x,_mid(x),0.036)
		drum(p,0.46,0.427,0.158,RED,12)
	# The original road paint resumes after the two lanes have merged.
	for x: float in [215.0,220.0,225.0]:
		_strip(x,x+2.36,-0.069,0.069,-0.069,0.069,0.063,WHITE)

func _plant() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 54021
	var on_bridge := []
	for side: int in [-1,1]:
		var x := 14.1 if side==1 else 26.35
		var previous := 0.0
		while x<302:
			if not (side==1 and x>225 and x<243):
				var z := _mid(x)+side*(_width(x)+1.08)
				var p := spot(x,z)
				if side==1 and trees.size() in [1,4,9,15,20,27]:
					var between := (x+previous)*0.5
					benches.append(spot(between,_mid(between)+_width(between)+1.93))
				previous = x
				trees.append([p.x,p.y,0,rng.randf_range(1.08,1.62),rng.randf()*TAU])
				if x>291.0:                                # (the bridge of the Amarguillo: amarguillo.gd)
					on_bridge.append(trees.back())
					x += rng.randf_range(8.15,10.57)
					continue
				var at := _v(x,z,0.078)
				cbox(at,Vector3(1.13,0.018,1.13),0x926e50)
				for s: int in [-1,1]:
					cbox(at+Vector3(s*0.59,0.012,0),Vector3(0.06,0.041,1.24),0x958d83)
					cbox(at+Vector3(0,0.012,s*0.59),Vector3(1.12,0.041,0.06),0x958d83)
			x += rng.randf_range(8.15,10.57)
	# Pine at the crossing. Kind 3 is the game's tall, umbrella-shaped pine.
	var pine := spot(3.4,9.26)
	trees.append([pine.x,pine.y,3,1.07,0.29])
	# Vary the profile of the same low-cost street tree. Keep each
	# instance's rest transform for the usual falling and repair cycle.
	for tree in on_bridge:
		trees.erase(tree)
	var first: int = W.tree_info.size()
	W.add_trees(trees)
	for i in range(first,W.tree_info.size()-1):
		var tree: Dictionary = W.tree_info[i]
		var crown: Transform3D = tree.xf_l
		var stretch := rng.randf_range(0.94,1.21)
		crown.basis = crown.basis.scaled_local(Vector3(rng.randf_range(0.89,1.16),stretch,1.02))
		crown.origin.y += 0.28+(stretch-1)*2.1*tree.s
		tree.xf_l = crown
		tree.lm.set_instance_transform(tree.leaf_i,crown)
	_commit()

func _post(x: float,z: float,height: float,d: float) -> RigidBody3D:
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = _v(x,z,0.075)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = height
	shape.radius = d
	shaft.shape = shape
	shaft.position.y = height*0.5
	mast.add_child(shaft)
	return mast

func _lamp(x: float,first: bool) -> void:
	var mast := _post(x,_mid(x),7.48,0.084)
	drum(Vector3.ZERO,0.193,0.139,0.274,IRON,10)
	drum(Vector3.UP*0.266,0.093,0.049,6.98,IRON,10)
	var panes := []
	for side: int in [-1,1]:
		var basis := Basis(Vector3.RIGHT,-0.144*side)
		_xf = Transform3D(basis,Vector3(0,7.23,0))
		cbox(Vector3(0,0,0.777*side),Vector3(0.14,0.113,1.587),IRON)
		var pane := Parts.part("box",0xfff2ca,Vector3.ZERO,Vector3(0.116,0.041,1.28))
		pane.position = _xf*Vector3(0,-0.06,0.901*side)
		pane.rotation.x = -0.144*side
		mast.add_child(pane)
		panes.append(pane)
	home()
	if first:
		cbox(Vector3(-0.093,4.42,0.133),Vector3(0.29,0.45,0.231),0xbeb9ac)
		bar(Vector3(-0.08,4.26,0.15),Vector3(-0.21,4.08,0.164),0.085,0.103,0x928e7e)
		_xf = Transform3D(Basis(Vector3.UP,-PI/2),Vector3(-0.134,1.72,0))
		_disc(BLUE)
		bar(Vector3(-0.172,0.196,0.063),Vector3(0.17,-0.185,0.063),0.065,0.017,WHITE)
		cbox(Vector3(0.155,-0.069,0.063),Vector3(0.058,0.26,0.02),WHITE)
		cbox(Vector3(0.055,-0.174,0.063),Vector3(0.24,0.053,0.02),WHITE)
		home()
	_commit_merged(mast)
	W.lamp_bodies.append({"at":mast.global_position+Vector3.UP*7.26,"body":mast,"glass":panes,"rad":0.28})
	lamps.append(mast)

func _disc(tint: int) -> void:
	slab(oval(0,0,0.413,0.413,28),0.025,0.048,WHITE)
	slab(oval(0,0,0.378,0.378,28),0.035,0,tint)
	_xf = _xf*Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	slab(oval(0,0,0.413,0.413,28),0.024,0,0x777b79)
	_xf = _xf*Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)

func _signpost(x: float,z: float,kind: String,side: int) -> void:
	var mast := _post(x,z,2.38,0.052)
	drum(Vector3.ZERO,0.041,0.036,2.26,0x777c81,8)
	_xf = Transform3D(Basis(Vector3.UP,-side*PI/2),Vector3(-0.08*side,2.12,0))
	if kind=="no":
		_disc(RED)
		cbox(Vector3(0,0,0.048),Vector3(0.53,0.114,0.015),WHITE)
	elif kind=="walk":
		cbox(Vector3.ZERO,Vector3(0.77,0.77,0.04),0x777c81)
		cbox(Vector3(0,0,0.024),Vector3(0.74,0.74,0.011),BLUE)
		slab(PackedVector2Array([Vector2(-0.337,-0.28),Vector2(0,0.331),Vector2(0.337,-0.28)]),0.036,0,WHITE)
		slab(oval(0,0.115,0.046,0.046,10),0.045,0,IRON)
		for s: int in [-1,1]:
			bar(Vector3(0,-0.063,0.046),Vector3(s*0.115,-0.197,0.046),0.044,0.01,IRON)
			bar(Vector3(0,0.02,0.046),Vector3(s*0.113,-0.066,0.046),0.032,0.01,IRON)
		cbox(Vector3(0,0,0.05),Vector3(0.055,0.171,0.011),IRON)
		for i in 5:
			cbox(Vector3((i-2)*0.103,-0.24,0.043),Vector3(0.071,0.035,0.012),IRON)
	else:
		var tri_pts := PackedVector2Array([Vector2(-0.48,-0.364),Vector2(0,0.461),Vector2(0.48,-0.364)])
		slab(tri_pts,0.024,0.041,RED)
		slab(Transform2D.IDENTITY.scaled(Vector2.ONE*0.76)*tri_pts,0.034,0,WHITE)
		for s: int in [-1,1]:
			var u: float = s*0.092
			cbox(Vector3(u,-0.071,0.048),Vector3(0.04,0.228,0.012),IRON)
			for k: int in [-1,1]:
				bar(Vector3(u,0.048*s-0.071,0.052),Vector3(u+k*0.065,-0.034*s-0.071,0.052),0.034,0.01,IRON)
	home()
	_commit_merged(mast)
	signs.append(mast)

func register(g) -> void:
	booth.register(g)
	for sign in signs:
		g.props.adopt(sign,Vector2(sign.global_position.x,sign.global_position.z),"sign",0.24,3.0)

func _process(dt: float) -> void:
	var g = W.get_parent()
	if next_car>=PARK.size():
		set_process(false)
		return
	cooldown -= dt
	if cooldown>0 or g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	cooldown = 0.28
	if g.player.p.distance_squared_to(ORIGIN)<19600:
		park_next(g)

func park_next(g) -> void:
	var bay: Array = PARK[next_car]
	next_car += 1
	var x: float = bay[0]
	var side: float = bay[1]
	var at := spot(x,side*6.14)
	if g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(at)<4.8):
		return
	var dir := spot(x+side,side*6.14)-at
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup(bay[2],bay[3],at,atan2(dir.x,dir.y))
	car.park()
	g.cars.append(car)
	parked.append(car)
