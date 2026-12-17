extends "res://scripts/obra.gd"
## The blue figure by the gate of Cash Mover. Only the villager's posed visual
## survives, as at the fountain of the Paseo. No AI, animation or interaction.
const Chara = preload("res://scripts/chara.gd")
const INK := 0x142d62
const COBALT := 0x244d9b
const GLAZE := 0x527dc0
const TRIM := 0x96bee3
const CROWN := 2.45

func build(at: Vector3, yaw: float) -> void:
	name = "AlonsoQuijada"
	position = at
	rotation.y = yaw
	_tower()
	_commit()
	_figure()

func _tower() -> void:
	# Triplanar veins run round the corners of the polished stone.
	var stone := StandardMaterial3D.new()
	stone.roughness = 0.32
	stone.uv1_triplanar = true
	stone.uv1_scale = Vector3(0.52,0.82,0.52)
	var noise := FastNoiseLite.new()
	noise.frequency = 0.026
	var veins := NoiseTexture2D.new()
	veins.width = 128
	veins.height = 128
	veins.noise = noise
	veins.seamless = true
	veins.color_ramp = Gradient.new()
	veins.color_ramp.offsets = PackedFloat32Array([0.0,0.43,0.48,0.51,0.8,1.0])
	veins.color_ramp.colors = PackedColorArray([Color("faf5ed"),Color("e7e2da"),Color("c4c0bf"),Color("e7e5df"),Color("fffaf0"),Color("deddd8")])
	stone.albedo_texture = veins
	_mats["marble"] = stone
	for tier in [[-0.18,0.17,0.9],[0.17,0.31,0.82],[0.31,1.93,0.735],
			[1.93,2.03,0.79],[2.03,2.15,0.87],[2.15,2.25,0.94]]:
		var r: float = tier[2]
		box(-r,tier[0],-r,2*r,tier[1]-tier[0],2*r,"marble")
	for i in 4:
		_xf.basis = Basis(Vector3.UP,i*PI/2)
		# A recessed-looking arched slit, and three merlons per side.
		arched(0,0.86,1.42,0.113,0.75,0x645d59)
		arched(0,0.9,1.42,0.082,0.762,0x302f38)
		box(-0.15,0.835,0.73,0.30,0.053,0.072,"marble")
		for x in [-0.92,-0.165]:
			box(x,2.25,0.59,0.33,0.25,0.33,"marble")
	home()
	drum(Vector3(0,2.25,0),0.60,0.54,CROWN-2.25,"marble",16)
	drum(Vector3(0,CROWN-0.04,0),0.56,0.56,0.045,INK,16)

func _figure() -> void:
	var who := Chara.new()
	who.setup({"shirt":COBALT,"skin":GLAZE,"hair":INK,"hair_style":10,"face":8,
			"brows":1,"eyes":4,"eye_color":INK,"top":0,"build":0.84,"shoe_type":4})
	# Striped nightshirt with piping down the front, loose cuffs and slippers.
	for i in 12:
		who._strip(GLAZE,i*TAU/12.0+PI/12,0.27,0.94,0.044,0.001)
	who._band(TRIM,0.28,0.042)
	who._strip(TRIM,0,0.3,0.94,0.032,0.006)
	for y in [0.39,0.54,0.69,0.84]:
		who._dot(INK,0,y,0.025,0.67,0.02)
	for side in [-1,1]:
		var collar := who._acc("box",TRIM,Vector3(side*0.1,0.946,0.253),Vector3(0.19,0.082,0.052))
		collar.rotation.z = side*0.55
	for foot in [who._fl,who._fr]:
		var side := signf(foot.position.x)
		foot.position.x = side*0.285
		foot.rotation.y = side*0.42
		foot.add_child(Parts.part("cyl",COBALT,Vector3(0,0.104,-0.019),Vector3(0.112,0.21,0.112)))
		foot.add_child(Parts.part("ball",INK,Vector3(0,-0.031,0.053),Vector3(0.16,0.1,0.235)))
		foot.add_child(Parts.part("ball",COBALT,Vector3(0,0.031,0.116),Vector3(0.156,0.104,0.171)))
	var pivot := Vector3(0,1.38,0)
	var tilt := Basis(Vector3.UP,-0.2)*Basis(Vector3.BACK,0.075)
	who.neck.transform = Transform3D(tilt,pivot-tilt*pivot)
	# Curled moustache, pointed chin and a soft, folded nightcap.
	who.neck.add_child(Parts.part("ball",GLAZE,Vector3(0,1.336,0.506),Vector3(0.056,0.076,0.082)))
	for side in [-1,1]:
		_link(who.neck,Vector3(0,1.232,0.477),Vector3(side*0.218,1.19,0.425),0.037,INK)
		_link(who.neck,Vector3(side*0.211,1.19,0.426),Vector3(side*0.278,1.256,0.4),0.023,INK)
	var beard := Parts.part("cone",INK,Vector3(0,0.984,0.355),Vector3(0.114,0.25,0.091))
	beard.rotation.x = PI-0.4
	who.neck.add_child(beard)
	who.neck.add_child(Parts.part("dome",COBALT,Vector3(0,1.654,0),Vector3(0.441,0.441,0.441)))
	who.neck.add_child(Parts.part("cyl",TRIM,Vector3(0,1.675,0),Vector3(0.456,0.092,0.456)))
	var fold := Parts.part("cone",COBALT,Vector3(-0.35,1.951,0),Vector3(0.22,0.59,0.214))
	fold.rotation.z = 1.91
	who.neck.add_child(fold)
	who.neck.add_child(Parts.part("ball",TRIM,Vector3(-0.632,1.819,0),Vector3.ONE*0.105))
	who._hl.position = Vector3(-0.88,1.29,0.16)
	who._hr.position = Vector3(0.734,1.43,0.173)
	for hand in [who._hl,who._hr]:
		var tip: Vector3 = hand.position
		var start := Vector3(signf(tip.x)*0.209,0.801,0)
		_link(who.inner,start,start.lerp(tip,0.86),0.125,COBALT)
		_link(who.inner,start.lerp(tip,0.8),start.lerp(tip,0.89),0.139,TRIM)
	# The silhouette of the raised sword is part of the casting.
	var hilt := Node3D.new()
	hilt.position = who._hr.position
	hilt.rotation.z = -0.51
	who.inner.add_child(hilt)
	hilt.add_child(Parts.part("cyl",INK,Vector3.ZERO,Vector3(0.043,0.35,0.043)))
	hilt.add_child(Parts.part("box",INK,Vector3(0,0.184,0),Vector3(0.446,0.071,0.093)))
	hilt.add_child(Parts.part("box",GLAZE,Vector3(0,0.722,0),Vector3(0.11,1.02,0.05)))
	hilt.add_child(Parts.part("cone",GLAZE,Vector3(0,1.32,0),Vector3(0.056,0.18,0.026)))
	hilt.add_child(Parts.part("box",TRIM,Vector3(-0.039,0.722,0),Vector3(0.026,1.02,0.056)))
	var figure := who.vis
	who.remove_child(figure)
	who.free()
	figure.name = "Figura"
	figure.position.y = CROWN
	figure.scale = Vector3.ONE*1.12
	# Tint skin details that the character creator normally colours independently.
	for mi: MeshInstance3D in figure.find_children("*","MeshInstance3D",true,false):
		var mat := mi.material_override as StandardMaterial3D
		if mat!=null and mat.albedo_color.r>mat.albedo_color.b:
			mi.material_override = Parts.mat(GLAZE)
	Parts.merge_under(figure,[],true)
	add_child(figure)

func _link(parent: Node3D,a: Vector3,b: Vector3,r: float,tone: int) -> void:
	var piece := Parts.part("cyl",tone,(a+b)*0.5,Vector3(r,a.distance_to(b),r))
	piece.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	parent.add_child(piece)
