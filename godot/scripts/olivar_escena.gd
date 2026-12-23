extends Node3D
## A small, isolated plot. It uses the town's trees, cars, workers and materials but never moves their originals.
const F = preload("res://scripts/feria_mazo.gd")
const P = preload("res://scripts/parts.gd")
const Vehicles = preload("res://scripts/modelos.gd")
const Car = preload("res://scripts/car.gd")
const Coop = preload("res://scripts/coop.gd")
const ORANGE := 0xe75a27
const IRON := 0x32353a
const WHITE := 0xf6e6c6
const OAK := 0x75503a
const SILVER := 0xa2adb7
const BERRY := Vector3(0.052,0.071,0.052)
const OLIVE_COLORS := [0x312335,0x483046,0x362238,0x8c9f32,0xadba3d]
const TRIO := [Vector2(-0.058,0.026),Vector2(0.057,0.044),Vector2(0.006,-0.076)]
const TEAM := ["player","eusebio","paca","maruja"]
const COATS := [0x476253,0x26508d,0x942f42,0x704278]
var G
var sound = preload("res://scripts/sonido_olivar.gd").new()
var camera := Camera3D.new()
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var sky_fx := preload("res://scripts/sky.gd").new()
var luz_fx := preload("res://scripts/luz.gd").new()
var indoors := false
var lit_hour := -1.0
var cast := []
var murmur := preload("res://scripts/murmullo.gd").new()
var spoken := ""
var speaker: Node3D
var van
var tractor
var trailer
var small
var road
var land: Node3D
var landmarks := []
var farm
var work
var nets := []
var piles := []
var bunches := []
var equipment := []
var gloves := []
var muffs := []
const SPACING := 9.6
var row := []
var trunk
var branchwood
var grips := []
var focus := Vector3.ZERO
var shelter
var mill_belt := []
var gear := []
var basket
var tub: Node3D
var scrap
var fruit_bin
var load_base: MeshInstance3D
var load_top: Node3D
var load_from := 0.0
var load_to := 0.0
var meal
var stew
var food := []
var loli
var co
var table
var falls := []
var breaths := []
var rng := RandomNumberGenerator.new()
var tm := 0.0
var difficulty := 0

func group(parent,pos := Vector3.ZERO):
	return F.group(parent,pos)

func box(parent,c: int,at: Vector3,d: Vector3):
	return F.part(parent,"box",c,at,d)

func ball(parent,c: int,at: Vector3,d: Vector3):
	return F.part(parent,"ball",c,at,d)

func rod(parent,c: int,a: Vector3,b: Vector3,r: float):
	var bar := F.part(parent,"cyl",c,(a+b)*0.5,Vector3(r,a.distance_to(b),r))
	bar.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	return bar

func lens(eye: Vector3,focus: Vector3,angle := 43.0) -> void:
	camera.position = eye
	camera.fov = angle
	camera.look_at(focus)
	camera.force_update_transform()

func build(game,diff: int) -> void:
	G = game
	difficulty = diff
	rng.seed = 391
	add_child(murmur)
	murmur.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	# The faded olive crowns and the workers' breath also use alpha blending.
	murmur.render_priority = 10
	murmur.outline_render_priority = 9
	murmur.hide()
	add_child(camera)
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.current = true
	# The camera has its own World3D. Use the town's graphics settings and
	# lighting code, keeping its sky resources untouched between checkpoints.
	camera.far = G.cam.far
	if G.outline.visible: camera.add_child(G.outline.duplicate())
	env = G.env.duplicate()
	env.sky = G.env.sky.duplicate()
	sky_mat = G.sky_mat.duplicate()
	env.sky.sky_material = sky_mat
	camera.environment = env
	sun = G.sun.duplicate()
	add_child(sun)
	add_child(sky_fx)
	sky_fx.setup(self)
	add_child(luz_fx)
	luz_fx.setup(self)
	luz_fx.fog_base = G.luz_fx.fog_base
	luz_fx.silent = G.luz_fx.silent
	luz_fx.set_level(G.luz_fx.level)
	sky_fx.set_near(G.sky_fx.near_on)          # (a phone's: its clouds within what this camera draws)
	daylight(G.clock)
	_land()
	for i in 4:
		var look: Dictionary = (G.player.look if i==0 else G.named[TEAM[i]].look_data).duplicate()
		look.erase("carro")
		# Field clothes leave each worker's own accessories intact.
		look.merge({"top":6,"shirt":COATS[i],"shoes":0x43332a,"shoe_type":2},true)
		var a = F.guest(self,TEAM[i],Vector3.ZERO,0,look)
		cast.append(a)
		var jacket = group(a.inner)
		for y in [0.61,0.72,0.83]:
			ball(jacket,COATS[i],Vector3(0,y,0),Vector3(0.416-(y-0.61)*0.2,0.106,0.346))
		box(jacket,0xd8bc8a,Vector3(0,0.718,0.351),Vector3(0.021,0.34,0.023))
		for s in [-1,1]:
			ball(jacket,0x50392b,Vector3(0.176*s,0.182,0.068),Vector3(0.15,0.142,0.213))
		P.merge_under(jacket)
		var protection = group(a.neck)
		for s in [-1,1]:
			ball(protection,IRON,Vector3(0.472*s,1.39,0),Vector3(0.116,0.185,0.157))
			ball(protection,ORANGE,Vector3(0.508*s,1.39,0),Vector3(0.11,0.163,0.144))
		P.merge_under(protection)
		protection.hide()
		muffs.append(protection)
		for hand in [a._hl,a._hr]:
			gloves.append(ball(hand,0xa17a4b,Vector3.ZERO,Vector3.ONE*1.08))
		var puff = ball(a.neck,0xffffff,Vector3(0,1.19,0.63),Vector3.ONE*0.09)
		var mist := StandardMaterial3D.new()
		mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mist.albedo_color = Color(1,1,1,0.22)
		puff.material_override = mist
		breaths.append(puff)
	van = vehicle("z15",0xf4eace,0,3)
	tractor = vehicle("tractor",0xc63829,1,2)
	add_child(sound)
	sound.install(tractor)
	trailer = cart(tractor,true)
	small = cart(van,false)
	_road()
	_grove()
	_picnic()
	_mill()

func vehicle(kind: String,color: int,a: int,b: int):
	var root = group(self)
	var model = Vehicles.make_from(Vehicles.SK,kind,Car.SPECS[kind],color)
	root.add_child(model)
	for i in 2:
		var rider := Car.rider(cast[a if i==0 else b].look_data,i==0,float(model.get_meta("rider")))
		var place: Vector3 = model.get_meta("seat")
		if i==1:
			place.x = -place.x if place.x!=0 else -0.5
		P.merge_under(rider)
		rider.position = place
		model.add_child(rider)
		rider.name = "Seat"+str(i)
	return root

func cart(root,big: bool):
	var t = group(root,Vector3(0,0,-4.34 if big else -4.08))
	var color := 0x3e775e if big else SILVER
	var h := 0.85 if big else 0.54
	var w := 2.45 if big else 1.65
	var length := 3.92 if big else 2.21
	rod(t,IRON,Vector3(0,0.41,0),Vector3(0,0.41,2.77),0.07)
	box(t,IRON,Vector3(0,h,0),Vector3(w,0.16,length))
	for j in (6 if big else 3):
		for s in [-1,1]:
			box(t,color,Vector3(s*w*0.5,h+0.14+j*0.146,0),Vector3(0.076,0.139,length))
			box(t,color,Vector3(0,h+0.14+j*0.146,s*length/2),Vector3(w,0.139,0.06))
	for s in [-1,1]:
		for z in [-1,1]:
			box(t,0x62707a,Vector3(s*w/2,h+(0.47 if big else 0.3),z*length/2),Vector3(0.12,1.0 if big else 0.67,0.12))
		if big:
			box(t,0x28543e,Vector3(s*w/2,h+0.945,0),Vector3(0.104,0.057,length))
			box(t,0x28543e,Vector3(0,h+0.945,s*length/2),Vector3(w,0.057,0.088))
			for z in [-0.66,0.66]:
				box(t,0x305d49,Vector3(s*(w/2+0.036),h+0.48,z),Vector3(0.05,0.90,0.076))
		var r := h*0.57
		rod(t,IRON,Vector3(s*w/2,r,0),Vector3(s*(w/2+0.22),r,0),r)
		rod(t,SILVER,Vector3(s*w/2,r,0),Vector3(s*(w/2+0.24),r,0),r*0.6)
		box(t,0xc83526,Vector3(s*w*0.38,h+0.2,-length/2-0.05),Vector3(0.31,0.17,0.052))
	box(t,WHITE,Vector3(0,h+0.2,-length/2-0.05),Vector3(0.62,0.15,0.06))
	P.merge_under(t)
	if big:
		_cargo(t,h,w,length)
	else:
		for i in 4:
			var tool = tool_model(i)
			t.add_child(tool)
			tool.position = Vector3(i*0.3-0.5,0.79,-0.79)
			tool.rotation.x = 1.31
			gear.append(tool)
	return t

# A solid bed with a rippled surface. Draw the loose top layer in one batch.
func _cargo(t: Node3D,h: float,w: float,length: float) -> void:
	fruit_bin = group(t,Vector3.UP*(h+0.08))
	fruit_bin.hide()
	load_base = box(fruit_bin,0x434126,Vector3.ZERO,Vector3(w-0.09,1,length-0.08))
	load_top = group(fruit_bin)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(P.mat(0x443a29))
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.seed = 152
	const NX := 23
	const NZ := 38
	var beads := MultiMesh.new()
	beads.transform_format = MultiMesh.TRANSFORM_3D
	beads.use_colors = true
	var shape := SphereMesh.new()
	shape.radius = 1.0
	shape.height = 2.0
	shape.radial_segments = 7
	shape.rings = 3
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = true
	skin.roughness = 0.8
	shape.material = skin
	beads.mesh = shape
	beads.instance_count = NX*NZ
	for z in NZ:
		for x in NX:
			var u := x/float(NX-1)
			var v := z/float(NZ-1)
			var y := 0.688*pow(maxf(0,sin(u*PI)*sin(v*PI)),0.72)
			y += 0.038*sin(z*0.52+x*0.29)+seed_rng.randf_range(-0.02,0.02)
			var p := Vector3((u-0.5)*(w-0.17),y,(v-0.5)*(length-0.17))
			surface.add_vertex(p)
			var k := z*NX+x
			if x>0 and z>0:
				for idx in [k-NX-1,k-NX,k,k-NX-1,k,k-1]: surface.add_index(idx)
			p += Vector3(seed_rng.randf_range(-0.021,0.021),0.022,seed_rng.randf_range(-0.021,0.021))
			var axes := Basis(Vector3(0.7,0.2,0.4).normalized(),seed_rng.randf_range(0,TAU)).scaled_local(BERRY)
			beads.set_instance_transform(k,Transform3D(axes,p))
			beads.set_instance_color(k,P.col(OLIVE_COLORS[seed_rng.randi_range(0,4)]).srgb_to_linear())
	surface.generate_normals()
	var mound := MeshInstance3D.new()
	mound.mesh = surface.commit()
	load_top.add_child(mound)
	var cover := MultiMeshInstance3D.new()
	cover.multimesh = beads
	load_top.add_child(cover)

func _fill(progress: float) -> void:
	fruit_bin.visible = progress>0
	if not fruit_bin.visible: return
	var depth := 0.015+progress*0.805
	load_base.scale.y = depth
	load_base.position.y = depth/2
	load_top.position.y = depth
	load_top.scale.y = minf(1,progress*3.5)

# The save already records completed stretches and unloaded half-kilos.
func load_trailer(state: Dictionary,page: String) -> void:
	var delivered: int = state.fruit+state.floor
	var stretches: int = state.part+int(page in ["dump","break","lunch","cook","return"])
	var target := (0.75*stretches/3.0+0.25*delivered/2400.0) if delivered>0 else 0.0
	load_from = load_to
	load_to = target
	_fill(load_from if page=="dump" else load_to)

func _land() -> void:
	land = group(self)
	box(land,0x735644 if difficulty==2 else 0xa58461,Vector3(0,-0.19,-24),Vector3(230,0.35,235))
	for i in 23:
		var ang := i*TAU/23
		ball(land,0x766f59 if i%2 else 0x8c8068,Vector3(sin(ang)*85,-4,cos(ang)*85-14),Vector3(24,rng.randf_range(10,21),26))
	for x in range(-5,6):
		for z in range(-9,6):
			if abs(x)<2: continue
			var p := Vector3(x*8+rng.randf(),0,z*8+rng.randf())
			if z in [-5,-4,-3,-2] and abs(x)<=2: continue
			tree(land,p,rng.randf_range(0.82,1.24))
	for side in [-1,1]:
		for j in 9:
			if j==0 or side==1: continue
			tree(land,Vector3(side*10,0,-SPACING*j),rng.randf_range(0.82,1.24))
	for i in 270:
		var pos := Vector3(rng.randf_range(-18,18),0,rng.randf_range(-78,14))
		if absf(pos.x)<4.1: continue
		var color: int = [0x836638,0x92954a,0xd9bb74][i%3]
		ball(land,color,pos,Vector3(0.26,0.13,0.24))
		if difficulty==2 and i%3==0:
			ball(land,0x826954,pos,Vector3(1.36,0.034,0.65))
	P.merge_under(land)

func tree(parent,p: Vector3,k: float) -> void:
	rod(parent,0x5c4331,p,p+Vector3(0.14,k*1.95,0),0.26*k)
	F.part(parent,"olive",0x58683c if rng.randf()>0.45 else 0x70834a,p+Vector3.UP*2.35*k,Vector3(2.4,1.59,2.29)*k)

func _road() -> void:
	road = group(self)
	var fixed = group(road)
	box(fixed,0xdcb380,Vector3(0,0,-1),Vector3(6,0.05,52))
	for i in [-1,0,1]:
		var turn = group(fixed,Vector3(0,0.008,-24))
		turn.rotation.y = -0.8*i
		box(turn,0xdcb380,Vector3(0,0,-24),Vector3(5.5,0.05,49))
		for s in [-1,1]:
			box(turn,0xc19a6c,Vector3(1.12*s,0.036,-24),Vector3(0.42,0.014,48))
	for s in [-1,1]:
		box(fixed,0xc19a6c,Vector3(1.1*s,0.035,-1),Vector3(0.47,0.016,52))
	for i in 3:
		var l = group(road,Vector3((i-1)*8+3.1,0,-32 if i!=0 else -35))
		landmarks.append(l)
	P.merge_under(fixed)

func fork(order: Array) -> void:
	for i in 3:
		var obj = landmarks[i]
		for child in obj.get_children():
			obj.remove_child(child)
			child.queue_free()
		obj.position = [Vector3(-11,0,-30),Vector3(3.65,0,-35),Vector3(11,0,-30)][i]
		match order[i]:
			0:
				box(obj,0xf5dfb6,Vector3(0,1.27,0),Vector3(4,2.54,3))
				box(obj,0x8f3622,Vector3(0,2.66,0),Vector3(4.5,0.35,3.55))
				box(obj,OAK,Vector3(0,1,1.53),Vector3(1.12,2,0.08))
				box(obj,0xf4e4cb,Vector3(1.28,3.04,0),Vector3(0.44,1.02,0.48))
			1:
				rod(obj,0x704630,Vector3.ZERO,Vector3(0.29,3.73,0),0.46)
				for s in [-1,1]:
					rod(obj,0x704630,Vector3(0,1.8,0),Vector3(2*s,4.27,0),0.22)
					rod(obj,0x704630,Vector3(1.5*s,3.6,0),Vector3(1.33*s,5.05,0),0.13)
			2:
				rod(obj,0xb64f31,Vector3(-1.72,1.35,0),Vector3(1.72,1.35,0),1.08)
				for s in [-1,1]:
					rod(obj,IRON,Vector3(1.19*s,0,0),Vector3(1.19*s,1.7,0),0.12)
					rod(obj,SILVER,Vector3(s-0.09,1.35,0),Vector3(s+0.09,1.35,0),1.1)
		P.merge_under(obj)

func tool_model(r: int):
	var t := Node3D.new()
	var length: float = [2.66,2.12,3.18,1.52][r]
	rod(t,IRON if r!=3 else 0xd59649,Vector3(0,-0.36,0),Vector3(0,length,0),0.039)
	if r==0:
		box(t,ORANGE,Vector3(0,-0.15,0),Vector3(0.44,0.42,0.38))
		box(t,IRON,Vector3(0,-0.25,0),Vector3(0.48,0.14,0.43))
		rod(t,SILVER,Vector3(0,length,0),Vector3(0.28,length,0),0.071)
		rod(t,SILVER,Vector3(0.28,length,0),Vector3(0.32,length-0.25,0),0.06)
	if r==1:
		box(t,ORANGE,Vector3(0,length,0),Vector3(0.58,0.21,0.135))
		for i in 7:
			rod(t,IRON,Vector3((i-3)*0.08,length,0),Vector3((i-3)*0.112,length+0.52,0),0.022)
	P.merge_under(t)
	return t

func _branch(i: int) -> void:
	var ang := TAU*i/20.0
	var out := Vector3(sin(ang),0,cos(ang))
	var across := Vector3(out.z,0,-out.x)
	var y := (1.94 if i%2==0 else 3.03)+sin(ang*4)*0.13
	var point := out*2.43+Vector3.UP*y
	var elbow := out*1.35+Vector3.UP*(y-0.44)
	rod(branchwood,OAK,Vector3.UP*0.9,elbow,0.091)
	rod(branchwood,OAK,elbow,point-out*0.29+Vector3.UP*0.31,0.047)
	F.part(branchwood,"olive",[0x51672c,0x6a813d,0x778b47][i%3],point-out*0.94+Vector3.UP*0.38,Vector3(0.94,0.75,0.83))
	var twig = group(work,point)
	var leaves = group(twig)
	var stem := Vector3.UP*0.31-out*0.29
	var fork := Vector3.UP*0.18
	rod(leaves,0x7d6036,stem,fork,0.026)
	for side in [-1,1]:
		var tip: Vector3 = stem+across*0.53*side+out*0.35+Vector3.UP*0.056
		rod(leaves,0x67592c,stem,tip,0.014)
		for j in 7:
			var d: Vector3 = (out*(1 if j%2 else -1)+across*side*1.25+Vector3.UP*sin(j*13+i)).normalized()
			var leaf = ball(leaves,[0x9dab62,0x6f8c3d,0x96a67c,0x537734][(j+i)%4],stem.lerp(tip,j/6.0)+d*0.14,Vector3(0.061,0.205,0.028))
			leaf.quaternion = Quaternion(Vector3.UP,d)
	# One scoring unit is a sprig of three. Keep the last sprig near the crosshair.
	var olives := []
	for j in 5:
		var dot: Vector3 = across*[-0.012,-0.226,0.236,-0.124,0.119][j]+Vector3.UP*[-0.104,-0.025,-0.017,0.135,0.154][j]+out*(0.092 if j<3 else -0.024)
		var sprig = group(twig,dot)
		var joint := dot+Vector3.UP*0.115-out*0.054
		rod(leaves,0x70652e,fork,joint,0.009)
		for n in TRIO.size():
			var offset: Vector2 = TRIO[n].rotated(0.43*sin(i*3+j*5))
			var pos := across*offset.x+Vector3.UP*offset.y+out*(0.046*sin(i+3*j+n*2))
			rod(sprig,0x70652e,joint-dot,pos,0.006)
			var color: int = OLIVE_COLORS[(i+j*2+n*3)%5]
			var berry = ball(sprig,color,pos,BERRY*(1+0.07*cos(i+j+n)))
			berry.quaternion = Quaternion(out,0.34*sin(i+j*3+n))
			ball(berry,0xa7878b if color<0x500000 else 0xe7ee8b,out*0.79+Vector3.UP*0.5-across*0.19,Vector3(0.16,0.17,0.16))
		P.merge_under(sprig)
		olives.append(sprig)
	P.merge_under(leaves)
	bunches.append([twig,point,olives])

func _grove() -> void:
	farm = group(self)
	work = group(farm)
	trunk = group(work)
	branchwood = group(trunk)
	rod(trunk,0x563924,Vector3.ZERO,Vector3(0,1.3,0),0.38)
	for i in 5:
		var az := i*TAU/5.0
		F.part(branchwood,"olive",0x5d733a,Vector3(0.78*sin(az),2.65,0.78*cos(az)),Vector3(1.05,0.96,1.11))
	for i in 20: _branch(i)
	P.merge_under(branchwood)
	row.append(trunk)
	for j in range(1,8):
		var tree_copy = trunk.duplicate()
		work.add_child(tree_copy)
		tree_copy.position.z = -SPACING*j
		row.append(tree_copy)
	for s in [1,-1]:
		var sheet = group(work,Vector3(1.75*s,0.04,0))
		nets.append(sheet)
		var ends := []
		for edge in [-1,1]:
			var grip = group(sheet,Vector3(1.02*s,0,edge*3.59))
			for hand in [-1,1]:
				rod(grip,0xb6b35c,Vector3(hand*0.39,0.44,0),Vector3(hand*0.74,0,0),0.033)
				rod(grip,0x346549,Vector3(hand*0.39,0.44,0),Vector3(hand*0.21,0,-edge*0.4),0.065)
			P.merge_under(grip)
			grip.hide()
			ends.append(grip)
		grips.append(ends)
		var base = box(sheet,0x527c64,Vector3.ZERO,Vector3(3.55,0.028,7.44))
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.22,0.45,0.33,0.81)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		base.material_override = mat
		var seams = group(sheet)
		for j in 27: box(seams,0x47715a,Vector3((j-13)*0.132,0.02,0),Vector3(0.012,0.008,7.44))
		for j in 49: box(seams,0x62846b,Vector3(0,0.02,(j-24)*0.154),Vector3(3.55,0.008,0.013))
		for sign_ in [-1,1]:
			box(seams,0xb6b35c,Vector3(0,0.035,3.7*sign_),Vector3(3.56,0.035,0.055))
			box(seams,0x234d41,Vector3(sign_*1.76,0.037,0),Vector3(0.055,0.04,7.45))
		P.merge_under(seams)
		for i in 8:
			var pile = group(sheet,Vector3(rng.randf_range(-1.3,1.3),0.062,-2.8+0.78*i))
			for j in 28:
				var pos := Vector3(rng.randf_range(-0.21,0.21),rng.randf_range(0.02,0.098),rng.randf_range(-0.21,0.21))
				ball(pile,OLIVE_COLORS[j%5],pos,BERRY).rotation.z = j*1.41
			P.merge_under(pile)
			piles.append(pile)
	basket = group(farm,Vector3(-4,0,2.1))
	for i in 3:
		F.part(basket,"body",IRON,Vector3(0,0.26,i*0.83),Vector3(1.12,0.65,1.12),Vector3(PI,0,0))
		F.part(basket,"ring_thin",0x111921,Vector3(0,0.54,i*0.83),Vector3(0.5,0.16,0.5))
	P.merge_under(basket)
	tub = group(trailer)
	F.part(tub,"body",IRON,Vector3.ZERO,Vector3(1.12,0.78,1.12),Vector3(PI,0,0))
	F.part(tub,"ring_thin",0x111921,Vector3.UP*0.29,Vector3(0.5,0.16,0.5))
	for sign_ in [-1,1]:
		F.part(tub,"ring_thin",IRON,Vector3(0.42*sign_,0.09,0),Vector3(0.145,0.098,0.16),Vector3(0,0,PI/2))
	P.merge_under(tub)
	scrap = ball(work,0x403223,Vector3(3.91,0.12,1.65),Vector3(0.36,0.17,0.34))
	for i in 4:
		var tool = tool_model(i)
		work.add_child(tool)
		var pack = group(work)
		box(pack,[0x2b2c29,ORANGE,0x643828,0xb3824b][i],Vector3.ZERO,Vector3(0.52,0.56,0.27))
		if i==3:
			ball(pack,0xdaa16a,Vector3(0,0.22,-0.23),Vector3(0.21,0.24,0.18))
			rod(pack,0xd18d42,Vector3(0,0.28,-0.22),Vector3(0,0.54,-0.22),0.06)
		P.merge_under(pack)
		equipment.append([tool,pack])
	for i in 96:
		var f = ball(work,OLIVE_COLORS[i%5],Vector3.ZERO,BERRY)
		f.hide()
		falls.append([f,Vector3.ZERO,Vector3.ZERO,-1.0])

func _picnic() -> void:
	meal = group(farm,Vector3(0,0,1))
	table = box(meal,0xe3c691,Vector3(0,0.47,0),Vector3(4.6,0.18,1.7))
	for s in [-1,1]:
		box(meal,OAK,Vector3(1.8*s,0.21,0),Vector3(0.23,0.44,1.35))
	for i in 6:
		box(meal,0xb95a36,Vector3(-2+i*0.8,0.566,0),Vector3(0.08,0.008,1.67))
	rod(meal,WHITE,Vector3(0,0.57,0),Vector3(0,0.61,0),0.73)
	stew = group(meal,Vector3(0,0.63,0))
	rod(stew,IRON,Vector3.ZERO,Vector3.UP*0.1,0.65)
	rod(stew,0xdd8c36,Vector3.ZERO,Vector3.UP*0.12,0.59)
	for j in 12:
		ball(stew,0xf9cb67 if j%2 else 0x9b4726,Vector3(0.42*sin(j*0.55),0.16,0.42*cos(j*0.55)),Vector3(0.135,0.084,0.13))
	for s in [-1,1]:
		rod(meal,WHITE,Vector3(1.12*s,0.57,0),Vector3(1.12*s,0.63,0),0.39)
		for i in 4:
			var piece = box(meal,0xf3d079 if s==1 else 0x923a31,Vector3(s*1.12+(i-1.5)*0.119,0.68,0),Vector3(0.21,0.08,0.39))
			piece.rotation.y = 0.3
			piece.rotation.z = 0.32
			food.append(piece)
		ball(meal,0xe3ac78 if s==1 else 0x683221,Vector3(1.87*s,0.86,0),Vector3(0.26,0.31,0.24))
		rod(meal,0xc17b4a,Vector3(1.87*s,1.03,0),Vector3(1.93*s,1.29,0),0.091)
		F.part(meal,"ring_thin",OAK,Vector3(1.7*s,1.1,0),Vector3(0.145,0.11,0.166),Vector3(PI/2,0,0))
	shelter = group(meal)
	for s in [-1,1]:
		box(shelter,0x385145,Vector3(3.12*s,1.14,0),Vector3(0.2,2.4,2.8))
		box(shelter,0x303a36,Vector3(3.12*s,1.22,0),Vector3(0.28,1.5,2.05))
	box(shelter,0x20383a,Vector3(0,1.19,-1.85),Vector3(6.39,2.42,0.22))
	box(shelter,0x607880,Vector3(0,1.58,-1.69),Vector3(5.31,1.02,0.15))
	box(shelter,0x293d3d,Vector3(0,1.58,-1.56),Vector3(0.16,1.12,0.12))
	box(shelter,0x485052,Vector3(0,2.5,0),Vector3(6.42,0.25,4))
	for j in 35:
		ball(shelter,0x92acb2,Vector3(rng.randf_range(-2.51,2.51),rng.randf_range(1.17,2.04),-1.6),Vector3(0.022,0.048,0.022))
	P.merge_under(shelter)
	shelter.visible = difficulty==2
	rod(meal,0xdaa741,Vector3(0,0.65,0),Vector3(0,0.776,0),0.56)

func _mill() -> void:
	co = group(self)
	var yard = box(co,Coop.CONCRETE,Vector3(0,-0.1,2),Vector3(26,0.2,24))
	yard.material_override = Coop.yard_material(G.world)
	box(co,Coop.WHITE,Vector3(0,2.62,-3),Vector3(25,5.5,0.26))
	box(co,0x295940,Vector3(0,2.27,-2.8),Vector3(7,4.62,0.19))
	box(co,0x165542,Vector3(0,4.62,-2.52),Vector3(14,1.11,0.16))
	F.label(co,"COOPERATIVA    •    MADRIDEJOS",Vector3(0,4.57,-2.39),0.012)
	for i in 5:
		box(co,0x6a846f,Vector3(-2,0.24+i*0.18,0),Vector3(1.8+0.44*i,0.185,1.4+0.2*i))
	box(co,IRON,Vector3(0,1,0),Vector3(4.56,0.18,0.74))
	for i in 22:
		mill_belt.append(ball(co,0x565129,Vector3(-2.2+i*0.21,1.15,rng.randf_range(-0.22,0.22)),Vector3.ONE*0.11))
	for i in 8:
		box(co,0x467c5c,Vector3(0,0.44*i+0.18,-2.61),Vector3(6.93,0.07,0.11))
	for i in [-1,1]:
		box(co,0x636e6e,Vector3(i*3.47,2.23,-2.54),Vector3(0.17,4.4,0.14))
	var scale_station = group(co,Vector3(1.95,0,0))
	box(scale_station,0x27483f,Vector3(3.34,2,0.03),Vector3(0.12,1.23,0.17))
	box(scale_station,IRON,Vector3(3.34,2.58,0.03),Vector3(1.57,0.62,0.39))
	F.label(scale_station,"kg",Vector3(3.33,2.6,0.255),0.007)
	box(scale_station,0x377660,Vector3(2.84,0.7,0),Vector3(1.23,1.4,1.12))
	box(scale_station,0xd9d3bb,Vector3(2.84,1.61,0),Vector3(1.17,0.42,0.8))
	loli = F.guest(co,"loli",Vector3(2.06,0,2.01),-0.31,G.named.loli.look_data)

func speak(words: String,page: String) -> void:
	if words!=spoken:
		spoken = words
		if words=="":
			murmur.hide()
			return
		var id := words.get_slice("/",0)
		if page=="drive":
			speaker = tractor if id=="eusebio" else van
		elif id=="loli":
			speaker = loli
		else:
			assert(id in TEAM, "Unknown olive worker: "+id)
			speaker = cast[TEAM.find(id)]
		murmur.text = words.substr(id.length()+1)
		murmur.width = 530 if page in ["break","lunch","mill","drive"] else 435
	if words=="": return
	var frame := get_viewport().get_visible_rect().size
	var k := minf(frame.x/1280.0,frame.y/720.0)
	var left := 6*k
	var right := frame.x-6*k
	var bottom := frame.y-126*k
	var upper := 108*k
	var top: Vector3
	if page=="drive":
		top = speaker.position+Vector3.UP*(3.25 if speaker==tractor else 2.45)
	else:
		top = speaker.position+Vector3.UP*2.15*speaker.size
	if page in ["harvest","pull"]:
		var pt := camera.unproject_position(top)
		# Keep the reticle clear when a neighbour is working across the tree.
		if absf(pt.x-frame.x*0.5)<216*k and pt.y<frame.y*0.5+145*k:
			bottom = frame.y*0.5-48*k
		# At low aim, put the words beside the counters instead of on a face.
		if pt.y<255*k:
			left = 328*k
			right = frame.x-304*k
	elif page in ["unload","dump"]:
		upper = 205*k
	var bounds := Rect2(left,upper,right-left,bottom-upper)
	murmur.follow(camera,top,bounds,27.0 if page in ["break","lunch","mill"] else 24.0)

func show_page(page: String) -> void:
	speak("",page)
	sound.page(page)
	var drive := page in ["drive","return"]
	road.visible = drive
	farm.visible = not drive and page!="mill"
	meal.visible = page in ["break","cook","lunch"]
	work.visible = page in ["harvest","pull","extra","role","dump"]
	basket.visible = (work.visible and page!="dump") or page=="unload"
	tub.visible = page=="dump"
	co.visible = page=="mill"
	land.visible = not co.visible
	van.visible = page!="mill"
	tractor.visible = true
	for car in [van,tractor]:
		for i in 2: car.get_child(0).get_node("Seat"+str(i)).visible = drive
	for a in cast: a.visible = not drive
	for glove in gloves: glove.visible = page in ["role","harvest","pull","unload","dump"]
	for ear in muffs: ear.hide()
	for pile in piles: pile.hide()
	scrap.hide()
	for tree_root in row:
		for mesh in tree_root.get_child(0).get_children(): mesh.transparency = 0
	for pair in grips:
		for grip in pair: grip.hide()
	for b in bunches:
		b[0].visible = page=="harvest"
	for f in falls:
		f[0].hide()
		f[3] = -1.0
	for n in nets:
		n.position.z = 0
		n.rotation.x = 0
	van.position = Vector3(10.9 if page in ["harvest","pull","extra"] else 5.0,0,-6)
	van.rotation.y = 1.24
	tractor.position = Vector3(-10.6,0,-4)
	tractor.rotation.y = -1.32
	for i in 4:
		cast[i].position = Vector3((i-1.5)*1.46,0,0)
		cast[i].h = 0
		if meal.visible:
			cast[i].position.z = -0.07+absf(i-1.5)*0.235
			cast[i].h = (1.5-i)*0.27
		elif page=="mill":
			cast[i].position = Vector3(-3.23+i*1.22,0,2.48+absf(i-1.5)*0.46)
			cast[i].h = 1.06
		elif page=="unload":
			cast[i].position.z = -2.63
		elif page=="role":
			cast[i].position.z = 3.34
		else:
			cast[i].position.z = 0
		cast[i].sync()
	for t in equipment:
		t[0].hide()
		t[1].hide()
	if page=="mill":
		tractor.position = Vector3(-6,0,6.65)
		tractor.rotation.y = PI
		lens(Vector3(0.45,3.5,11.6),Vector3(0.15,1.65,1),37)
	elif meal.visible:
		stew.visible = page!="break"
		lens(Vector3(0,2.2,6.12),Vector3(0,1.02,0),34)
		if difficulty==2:
			van.position = Vector3(0,0,-1.72)
			van.rotation.y = -PI/2
	elif page=="unload":
		lens(Vector3(5.2,3.84,4.7),Vector3(0,1,-3.65),43)
	elif page=="role":
		lens(Vector3(0,1.86,9.3),Vector3(0,0.68,3.37),40)
	elif page=="dump":
		lens(Vector3(-4.6,5.25,1.95),Vector3(-5.5,1.81,-4.62),44)
	else:
		lens(Vector3(1.46,2.34,6.28),Vector3(0,1.94,2.43),49)

func project(i: int) -> Vector2:
	var n = bunches[i%20][0]
	return camera.unproject_position(n.position)

func drive(z: float,side: float,turn: float,lead: bool) -> void:
	van.position = Vector3(side,0.07,z)
	van.rotation.y = PI-turn
	tractor.position = Vector3(side*0.53-0.8,0.07,z+(-9 if lead else 8.3))
	tractor.rotation.y = PI-turn*0.54
	for car in [van,tractor]:
		for wheel in car.get_child(0).get_meta("wheels"):
			wheel.rotation.x = z*2.7
	lens(Vector3(3.2,9.3,z+16.3),Vector3(0,0.64,z-3.1),48)

func fall(dt: float,m) -> void:
	for drop in m.drops:
		var b = bunches[drop[0]][0]
		for j in drop[1]*TRIO.size():
			var f: Array = falls.pop_front()
			falls.append(f)
			f[0].show()
			f[0].position = b.position+Vector3(rng.randf_range(-0.2,0.2),rng.randf_range(-0.15,0.15),rng.randf_range(-0.12,0.12))
			f[1] = Vector3(drop[2]*1.3+rng.randf_range(-0.45,0.45),rng.randf_range(0.1,1.3),rng.randf_range(-0.52,0.52))
			f[3] = 0.0
	m.drops.clear()
	for f in falls:
		if f[3]<0: continue
		f[1].y -= 9.81*dt
		f[0].position += f[1]*dt
		f[3] += dt
		if f[0].position.y<0.12:
			f[0].position.y = 0.12
			f[1].y = absf(f[1].y)*0.27
			f[1].x *= 0.44
		if f[3]>1.44:
			f[3] = -1
			f[0].hide()

func radial(ang: float) -> Vector3:
	return Vector3(sin(ang),0,cos(ang))

# The camera, the working end of the implement and the ray all use one point in world space.
func sight(m) -> void:
	var out := radial(m.angle)
	var origin: Vector3 = row[m.trees].position
	focus = origin+out*2.43+Vector3.UP*m.height
	lens(origin+out*6.28+radial(m.angle+PI/2)*1.46+Vector3.UP*2.34,focus,49)
	var ray := camera.position.direction_to(focus)
	var best := 0.39 if m.s.role==1 else 0.32
	m.aim = -1
	for k in 20:
		if m.fruit[k]<=0 or absf(angle_difference(m.angle,m.reach(k)))>0.85: continue
		var v: Vector3 = bunches[k][0].position-camera.position
		var gap := v.cross(ray).length()
		if gap<best:
			best = gap
			m.aim = k

func _pull_view(m) -> void:
	var middle: Vector3 = row[m.trees-1].position+Vector3.FORWARD*(SPACING*0.5)
	lens(middle+Vector3(13.9,10.9,-1.7),middle+Vector3(0,0.14,0),50)
	# Cut away the crown only while the far pair passes behind it.
	for j in [m.trees-1,m.trees]:
		var dz: float = absf(absf(nets[1].position.z-row[j].position.z)-4.12)
		var fade := 0.785*(1.0-smoothstep(1.5,3.25,dz))
		for mesh in row[j].get_child(0).get_children(): mesh.transparency = fade

func orchard(dt: float,m,pulling: bool) -> void:
	sound.step(dt,m,pulling)
	var tree_idx: int = m.trees-1 if pulling else m.trees
	var origin: Vector3 = row[tree_idx].position
	var shaker: int = m.role.values().find(0)
	for k in (0 if pulling else 20):
		var b: Array = bunches[k]
		var motion: float = sin(tm*27.0+k)*m.swing[shaker]*0.26
		b[0].position = origin+b[1]+Vector3(0.115*m.wind,motion,0.054*m.wind*sin(tm+k))
		for j in 5: b[2][j].visible = j<m.fruit[k]
	if not pulling: sight(m)
	for i in 2:
		var drag: float = [m.pulling,m.partner][i] if pulling else 0
		nets[i].position.z = origin.z-drag*SPACING
		nets[i].position.y = 0.082 if pulling else 0.04
		nets[i].rotation.x = 0.012 if pulling else 0.004*m.wind
		for end in grips[i]: end.visible = pulling
	if pulling: _pull_view(m)
	for i in piles.size(): piles[i].visible = m.net>(i%8)*13+(i/8)*5
	scrap.position.z = origin.z+1.65
	scrap.visible = m.lost>0
	fall(dt,m)
	for i in 4:
		var n = cast[i]
		var id: int = m.role[TEAM[i]]
		var tool = equipment[id][0]
		var pack = equipment[id][1]
		muffs[i].visible = id in [0,1] and not pulling
		tool.visible = not pulling
		pack.visible = not pulling and id!=2
		if pulling:
			var lane: int = [0,1,1,0][i]
			var progress: float = m.pulling if lane==0 else m.partner
			var moving: bool = progress<1 and (m.held if lane==0 else true)
			n.position = Vector3(2.77 if lane==0 else -2.77,0,(-4.12 if i<2 else 4.12)+nets[lane].position.z)
			n.h = 0 if i<2 else PI
			n.sync()
			n.anim(moving,dt,1.35)
			n.inner.rotation.x = (-0.15 if i<2 else 0.16) if moving else 0.0
			n.box_hands(Vector3(-0.37,0.52,0.49),Vector3(0.37,0.52,0.49))
			continue
		var ang: float = m.angle
		if i!=0:
			ang = lerp_angle(n.h-PI,m.reach(m.target[i]),minf(dt*3.4,1))
			var gap: float = angle_difference(m.angle,ang)
			if absf(gap)<0.6: ang = m.angle+(0.6 if gap>=0 else -0.6)
		n.position = origin+radial(ang)*3.9
		if i==0: n.position -= radial(ang+PI/2)*0.36
		n.h = ang+PI
		n.sync()
		n.anim(m.turning>0 if i==0 else absf(angle_difference(ang,m.reach(m.target[i])))>0.1,dt,1.45)
		n.inner.rotation.x = m.stumble*0.97 if i==0 else 0.0
		n.neck.rotation.x = clampf((m.height-1.6)*-0.18,-0.35,0.09) if i==0 else 0.0
		var start: Vector3 = n.position+n.basis*Vector3(-0.46,0.84,0.23)
		var end: Vector3 = bunches[m.target[i]][0].position
		if i==0:
			end = bunches[m.latch][0].position if m.latch>=0 else focus
		var swing: float = m.swing[i]/0.36
		var across := radial(ang+PI/2)
		match id:
			0:
				end += across*(0.064*sin(tm*67)*swing-0.14)+Vector3.UP*0.19
			1:
				end += across*0.054*sin(tm*53)*swing-Vector3.UP*(0.13+0.12*cos(swing*PI))
			2,3:
				var lift: float = minf(1,m.power*2.5) if i==0 and id==2 else 0.0
				end += across*(0.68*lift+sin(swing*PI)*0.23)+Vector3.UP*(0.7*lift-0.48*sin(swing*PI))
		var dir := start.direction_to(end)
		tool.position = start
		tool.quaternion = Basis.looking_at(dir,Vector3.UP).get_rotation_quaternion()*Quaternion(Vector3.RIGHT,-PI/2)
		tool.scale = Vector3.ONE
		tool.scale.y = clampf(start.distance_to(end)/[2.66,2.52,3.18,1.52][id],0.54,1.33)
		pack.position = n.position+n.basis*Vector3(0,0.79,-0.39)
		pack.rotation.y = n.h
		n.box_hands(n.to_local(start+dir*0.46),n.to_local(start))

func _tip_basket(seconds: float) -> void:
	var lift := smoothstep(0,0.52,seconds)*(1.0-smoothstep(2.51,3.38,seconds))
	tub.position = Vector3(0,1.32+0.92*lift,-2.94+0.92*lift)
	tub.rotation.x = 2.12*smoothstep(0.25,0.95,seconds)*(1.0-smoothstep(2.45,3.18,seconds))
	for i in 4:
		var side := 1.0 if i%2==0 else -1.0
		var a = cast[i]
		a.position = trailer.to_global(Vector3(side*[0.78,0.78,1.67,1.35][i],0,-2.67 if i<2 else -3.86))
		a.h = tractor.rotation.y-side*0.64
		a.sync()
		if i<2:
			var grip: Vector3 = a.to_local(tub.to_global(Vector3(side*0.48,0.09,0)))
			a.box_hands(grip+Vector3.LEFT*0.13,grip+Vector3.RIGHT*0.13)
	# Reuse the falling fruit from the tree. Each follows a short arc past the tailboard.
	for i in 42:
		var olive = falls[i][0]
		var age := fposmod(seconds+i*0.037,0.52)
		olive.visible = seconds-age>=0.58 and seconds-age<2.32
		if not olive.visible: continue
		var y := 2.2+0.13*sin(i*8)+0.4*age-4.9*age*age
		olive.position = trailer.to_global(Vector3(sin(i*3.1)*(0.16+age),y,-1.81+age*(2.5+sin(i*25))))

func daylight(h: float) -> void:
	if absf(h-lit_hour)<0.001: return
	lit_hour = h
	G.apply_daylight(self,h)

func tick(dt: float,u) -> void:
	tm += dt
	var m = u.m
	var h: float = m.hour() if u.page in ["harvest","pull"] else u.hour
	daylight(h)
	if Engine.is_in_physics_frame():
		sky_fx.tick(dt,camera.position,Vector2(camera.position.x,camera.position.z))
	for i in 4:
		var v := fposmod(tm*0.8+i*0.34,1)
		breaths[i].visible = v<0.56 and (h<11 or h>16)
		breaths[i].position = Vector3(0,1.23+v*0.36,0.57+v*0.67)
		breaths[i].scale = Vector3.ONE*(0.038+v*0.185)
	if u.page in ["drive","return"]:
		drive(u.z,u.side,u.steer,m.s.mistakes>=2)
		return
	if u.page in ["harvest","pull"]:
		orchard(dt,m,u.page=="pull")
		return
	for i in 4:
		var a = cast[i]
		a.anim(false,dt,0)
		a.inner.rotation.x = 0
		a.neck.rotation.x = 0
		a.neck.rotation.y = sin(tm+i)*0.24
		if meal.visible:
			a.box_hands(Vector3(-0.32,0.73,0.48),Vector3(0.28,1.0+0.29*sin(2.4*tm+i),0.51))
	if u.page=="mill":
		for fruit in mill_belt:
			fruit.position.x = wrapf(fruit.position.x+dt*1.08,-2.22,2.36)
	if u.page=="mill" and u.line>=8:
		cast[1].h = lerp_angle(cast[1].h,0.15 if u.line>=10 else 1.32,dt*4.0)
		cast[1].sync()
		cast[3].h = -1.32
		cast[3].sync()
		cast[1].neck.rotation.y = -0.43 if u.line>=10 else 0.33
		if u.line>=10 and u.elapsed>0.64:
			for i in [2,3,1]:
				cast[i].anim(true,dt,1.7)
				cast[i].position.x -= dt*1.5
				cast[i].h = -PI/2
				cast[i].sync()
	if meal.visible and u.page!="break":
		for j in 12:
			var piece = stew.get_child(j+2)
			piece.scale = [Vector3(0.132,0.09,0.126),Vector3(0.083,0.07,0.12),Vector3(0.17,0.134,0.18),Vector3(0.086,0.045,0.09),Vector3(0.12,0.066,0.101)][m.s.meal]
			piece.visible = u.page!="cook" or j<=u.sent*2
	if u.page=="role":
		for i in 4:
			var tool = equipment[i][0]
			tool.show()
			tool.scale = Vector3.ONE*0.63
			tool.position = cast[i].position + Vector3(0.43,0.683,0.22)
			tool.rotation = Vector3(0.13,0,0.15*sin(tm*1.8)) if i==u.selected else Vector3(0.11,0,0.03)
	if u.page=="dump":
		_fill(lerpf(load_from,load_to,smoothstep(0.3,2.55,u.elapsed)))
		_tip_basket(u.elapsed)
	elif u.page=="unload":
		for i in 4: gear[i].visible = i>=u.line
		basket.visible = u.line>=4
		cast[mini(3,u.line)].box_hands(Vector3(-0.3,1.07,0.43),Vector3(0.36,0.94,0.41))
		basket.position = Vector3(-3.7,0,-2.16)
	else:
		basket.position = Vector3(-4,0,2.1)
		basket.rotation.x = 0
