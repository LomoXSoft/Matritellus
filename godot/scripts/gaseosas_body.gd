extends "res://scripts/furgoneta_body.gd"
const RED := 0xd32d3e
const TEAL := 0x008f91
const GOLD := 0xffc333
const WHITE := 0xfffcf2
const BLUE := 0x1e4886

# The same returnable crate in Claudia's arms and on the pallets.
static func crate(parent: Node3D, at: Vector3, color: int, carried := false) -> void:
	parent.add_child(Parts.part("box",color,at,Vector3(0.69,0.28,0.44)))
	for y in [-0.12,0.13]:
		parent.add_child(Parts.part("box",color,at+Vector3(0,y,0),Vector3(0.71,0.045,0.46)))
	for side in [-1,1]:
		parent.add_child(Parts.part("box",0x352532,at+Vector3(0,0.066,side*0.222),Vector3(0.23,0.049,0.013)))
		var stripe := Parts.part("box",WHITE,at+Vector3(0,-0.047,side*0.224),Vector3(0.39,0.039,0.014))
		stripe.rotation.z = 0.1
		parent.add_child(stripe)
		for i in 4:
			var p := at+Vector3((i-1.5)*0.156,0.19,side*0.101)
			var shape := "cyl" if carried else "box"
			var r := 0.041 if carried else 0.086
			parent.add_child(Parts.part(shape,0x174342,p,Vector3(r,0.11,r)))
			parent.add_child(Parts.part(shape,GOLD if color==RED else WHITE,p+Vector3.UP*0.059,Vector3(r*1.12,0.033,r*1.12)))

func _door_sign(side: int) -> void:
	var sign := Label3D.new()
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.8
	font.variation_transform = Transform2D(Vector2.RIGHT,Vector2(-0.2,1.0),Vector2.ZERO)
	sign.font = font
	sign.text = "Distribuciones\nArturo e Hijos, S.L."
	sign.font_size = 64
	sign.line_spacing = -8
	sign.pixel_size = 1.36/font.get_string_size(sign.text.get_slice("\n",1),HORIZONTAL_ALIGNMENT_LEFT,-1,sign.font_size).x
	sign.modulate = Parts.col(0x00686d)
	sign.outline_size = 0
	sign.rotation.y = side*PI/2
	sign.position = Vector3(side*1.014,1.235,2.14)
	sign.double_sided = false
	sign.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sign)

func build(c) -> float:
	_begin(c)
	_box(TRIM,Vector3(0,0.58,0),Vector3(1.48,0.37,6.03))
	_box(TRIM,Vector3(0,0.56,-3.11),Vector3(2.07,0.21,0.13))
	# Short, high cab with a broad flat screen and a sun visor.
	_box(WHITE,Vector3(0,1.19,2.1),Vector3(2.01,0.69,1.88),panels)
	_box(WHITE,Vector3(0,1.74,1.21),Vector3(2.01,1.64,0.1),panels)
	_box(WHITE,Vector3(0,2.55,2.05),Vector3(2.04,0.15,1.8),panels)
	_box(TEAL,Vector3(0,2.52,2.99),Vector3(2.06,0.125,0.27))
	# Seat backs and steering column are visible through the open windows.
	for x in [-0.49,0.49]:
		_box(0x263e50,Vector3(x,1.746,1.624),Vector3(0.65,0.54,0.168)).rotation.x=-0.1
		_box(TRIM,Vector3(x,2.058,1.576),Vector3(0.427,0.193,0.157))
	_box(TRIM,Vector3(0.49,1.61,2.637),Vector3(0.081,0.259,0.079)).rotation.x=-0.42
	var steering := TorusMesh.new()
	steering.inner_radius = 0.178
	steering.outer_radius = 0.213
	steering.rings = 16
	steering.ring_segments = 6
	var wheel := MeshInstance3D.new()
	wheel.mesh = steering
	wheel.material_override = Parts.mat(TRIM)
	wheel.position = Vector3(0.49,1.73,2.589)
	wheel.rotation.x = -0.65
	shell.add_child(wheel)
	_box(TRIM,Vector3(0,1.52,2.86),Vector3(1.95,0.13,0.33))
	c._p("box",0xcfe8f2,Vector3(0,2.025,2.94),Vector3(1.93,0.98,0.026)).rotation.x=-0.16
	_box(TRIM,Vector3(0,0.665,3.015),Vector3(2.07,0.39,0.29))
	_box(TRIM,Vector3(0,0.962,3.06),Vector3(1.17,0.44,0.11))
	for y in [0.83,0.96,1.09]:
		_box(METAL,Vector3(0,y,3.12),Vector3(1.05,0.037,0.02))
	_box(WHITE,Vector3(0,0.623,3.166),Vector3(0.54,0.123,0.02))
	for side in [-1,1]:
		_box(TRIM,Vector3(side*0.97,2.021,2.94),Vector3(0.084,1.012,0.084)).rotation.x=-0.16
		_box(WHITE,Vector3(side*0.94,1.985,1.42),Vector3(0.124,1.01,0.35),panels)
		_box(TRIM,Vector3(side*0.51,1.619,3.035),Vector3(0.72,0.036,0.041)).rotation.z=0.075
		_box(TRIM,Vector3(side*1.1,1.84,2.82),Vector3(0.33,0.06,0.07))
		_box(TRIM,Vector3(side*1.235,2.0,2.82),Vector3(0.13,0.37,0.205))
		_box(METAL,Vector3(side*1.235,2.0,2.715),Vector3(0.114,0.32,0.02))
		_box(TRIM,Vector3(side*1.01,1.43,1.49),Vector3(0.025,0.055,0.21))
		_box(GOLD,Vector3(side*1.01,0.981,2.1),Vector3(0.024,0.068,1.85))
		_door_sign(side)
		_box(WHITE,Vector3(side*0.801,0.724,3.168),Vector3(0.32,0.172,0.027))
		_box(RED,Vector3(side*0.765,0.591,-3.19),Vector3(0.405,0.112,0.031))
		for z in [-3.19,3.163]:
			_box(0xff841b,Vector3(side*0.963,0.687,z),Vector3(0.108,0.134,0.04))
			_box(0xffec6a,Vector3(side*0.963,0.687,z),Vector3(0.127,0.148,0.065),flash)
		for y in [0.41,0.68]:
			_box(METAL,Vector3(side*0.996,y,0),Vector3(0.062,0.083,2.48))
		for z in [-2.05,2.05]:
			_box(TRIM,Vector3(side*0.934,0.888,z),Vector3(0.273,0.089,0.99))
			_box(TRIM,Vector3(side*0.921,0.553,z-0.534),Vector3(0.272,0.67,0.068))
	_cargo()
	_finish(c)
	return 3.06

func _cargo() -> void:
	_box(TEAL,Vector3(0,1.0,-0.997),Vector3(2.14,0.15,4.23))
	_box(GOLD,Vector3(0,0.93,-0.997),Vector3(2.148,0.055,4.24))
	_box(TEAL,Vector3(0,3.02,-0.997),Vector3(2.15,0.089,4.24))
	_box(TEAL,Vector3(0,2.03,-3.07),Vector3(2.13,1.93,0.091))
	_box(METAL,Vector3(0,2.03,1.073),Vector3(2.11,1.93,0.061))
	for side in [-1,1]:
		for z in [-3.04,-2.02,-1.0,0.02,1.04]:
			_box(METAL,Vector3(side*1.026,2.024,z),Vector3(0.068,1.92,0.062))
		for y in [1.315,1.974,2.572]:
			if side==1:
				_box(METAL,Vector3(1.034,y,-1),Vector3(0.044,0.047,4.07))
			else:
				_box(METAL,Vector3(-1.034,y,0.53),Vector3(0.044,0.047,1.02))
		for i in 4:
			var z := 0.53-i*1.02
			_box(0x167394,Vector3(side*0.51,1.152,z),Vector3(0.992,0.144,0.974))
			for dz in [-0.22,0.22]:
				_box(TRIM,Vector3(side*1.008,1.151,z+dz),Vector3(0.02,0.074,0.28))
			var stack := Node3D.new()
			shell.add_child(stack)
			stack.position = Vector3(side*0.753,1.369,z)
			stack.rotation.y = side*PI/2
			crate(stack,Vector3.ZERO,RED if i!=2 else BLUE)
			if i!=0: crate(stack,Vector3.UP*0.418,BLUE if i==3 else RED)
			_box(METAL,Vector3(side*0.539,2.133,z),Vector3(0.968,0.067,1.02))
			if i==1: continue
			_box(0x85cbde,Vector3(side*0.58,2.345,z),Vector3(0.76,0.327,0.845))
			for j in 5:
				var p := Vector3(side*0.897,2.413,z+0.16*(j-2))
				_box(0xbeebf5,p,Vector3(0.144,0.468,0.142))
				_box(BLUE,p+Vector3.UP*0.251,Vector3(0.084,0.048,0.084))
			_box(TEAL,Vector3(side*0.971,2.389,z),Vector3(0.018,0.108,0.81))
	# Curtain slides back along the kerbside track as she unloads.
	hatch = Node3D.new()
	add_child(hatch)
	hatch.position = Vector3(-1.077,2.019,-3.055)
	_box(RED,Vector3(0,0,1.048),Vector3(0.047,1.859,2.096),hatch)
	for i in 12:
		_box(0xb51d33,Vector3(-0.027,0,i*0.18+0.047),Vector3(0.034,1.858,0.056),hatch)
	_box(METAL,Vector3(0,0,2.1),Vector3(0.081,1.869,0.052),hatch)
	_box(TRIM,Vector3(-0.046,0,2.029),Vector3(0.05,0.254,0.089),hatch)

func open_cargo(amount: float) -> void:
	hatch.scale.z = 1.0-0.83*amount
