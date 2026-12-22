extends "res://scripts/furgoneta_body.gd"
## High-roof panel van. The two halves of the vinyl line up at the sliding door.
const SIDE = preload("res://assets/primo/primo_pri.svg")
const REAR = preload("res://assets/primo/primo_arm.svg")
const BLUE := 0x35485d
const BLACK := 0x202530
const STRIP := 0x272e39

static func parcel(parent: Node3D, at: Vector3, size: Vector3) -> void:
	parent.add_child(Parts.part("box",0xcd9258,at,size))
	parent.add_child(Parts.part("box",0x29354a,at,Vector3(0.10,size.y+0.006,size.z+0.006)))
	var label := at+Vector3(size.x*0.245,size.y*0.5+0.006,0)
	parent.add_child(Parts.part("box",0xfffaea,label,Vector3(0.144,0.008,0.20)))
	for i in 5:
		parent.add_child(Parts.part("box",BLACK,label+Vector3(i*0.018-0.037,0.005,0.04),Vector3(0.009,0.004,0.073)))

func open_cargo(amount: float) -> void:
	hatch.position = Vector3(-0.115*smoothstep(0.0,0.25,amount),0,-1.51*amount)

func _load_bay() -> void:
	_box(BLACK,Vector3(-0.29,1.51,-0.06),Vector3(0.08,1.78,1.63))
	_box(STRIP,Vector3(-0.65,0.69,-0.06),Vector3(0.76,0.12,1.67))
	for row in 3:
		for col in 2:
			var at := Vector3(-0.62,0.966+0.441*row,-0.47+0.78*col)
			parcel(shell,at,Vector3(0.52,0.43,0.69))
			_box(0xfff8ee,at+Vector3(-0.264,0.048,0.12),Vector3(0.009,0.135,0.24))
			_box(0x463727,at+Vector3(-0.27,0.06,0.12),Vector3(0.008,0.038,0.16))
	hatch = Node3D.new()
	add_child(hatch)
	_box(BLACK,Vector3(-1.055,1.18,0.529),Vector3(0.046,0.071,0.237),hatch)
	_box(STRIP,Vector3(-1.054,0.865,-0.06),Vector3(0.04,0.154,1.672),hatch)
	decal(hatch,SIDE,Vector3(-1.051,1.765,-0.111),Vector2(1.56,0.975),-PI/2,2,1)
	decal(self,SIDE,Vector3(-1.045,1.765,-1.671),Vector2(1.56,0.975),-PI/2,2,0)

func build(c) -> float:
	_begin(c)
	_load_bay()
	# Floor, rear section and fixed side. Keep a real opening on the kerb side.
	_box(BLACK,Vector3(0,0.545,0),Vector3(1.63,0.32,5.21))
	_box(BLUE,Vector3(0,1.51,-1.75),Vector3(2.074,1.805,1.695),panels)
	_box(BLUE,Vector3(0.97,1.51,-0.065),Vector3(0.134,1.805,1.70),panels)
	decal(self,SIDE,Vector3(1.046,1.765,-0.891),Vector2(3.12,0.975),PI/2)
	_box(BLUE,Vector3(0,1.51,0.833),Vector3(2.076,1.805,0.102),panels)
	# Rolled shoulders and the rising cap over the windscreen.
	_box(BLUE,Vector3(0,2.397,-0.849),Vector3(2.078,0.139,3.535),panels)
	_box(BLUE,Vector3(0,2.47,-0.42),Vector3(1.845,0.228,4.29),panels)
	_box(BLUE,Vector3(0,2.275,1.312),Vector3(1.973,0.294,0.954),panels)
	_box(BLUE,Vector3(0,2.417,1.702),Vector3(1.842,0.181,0.338),panels).rotation.x = 0.61
	_box(STRIP,Vector3(0,2.187,1.818),Vector3(1.887,0.109,0.102)).rotation.x = -0.51
	_box(BLACK,Vector3(0.39,2.711,1.25),Vector3(0.018,0.335,0.018)).rotation.x = -0.54
	# Cab and bonnet
	_box(BLUE,Vector3(0,0.965,1.71),Vector3(2.012,0.727,1.704),panels)
	c._p("box",0xcfe8f2,Vector3(0,1.723,2.034),Vector3(1.88,0.971,0.028)).rotation.x = -0.525
	_box(BLUE,Vector3(0,1.257,2.413),Vector3(2.006,0.128,0.524),panels).rotation.x = 0.29
	_box(BLACK,Vector3(0,1.306,2.289),Vector3(1.78,0.074,0.085))
	_box(BLUE,Vector3(0,0.926,2.55),Vector3(1.994,0.508,0.213),panels)
	_box(STRIP,Vector3(0,0.599,2.56),Vector3(2.072,0.363,0.344))
	_box(BLACK,Vector3(0,0.91,2.655),Vector3(1.056,0.498,0.086))
	for h in [0.78,0.898,1.016]:
		_box(0x535865,Vector3(0,h,2.699),Vector3(1.011,0.038,0.022))
	_box(0xfff9e9,Vector3(0,0.578,2.738),Vector3(0.544,0.132,0.02))
	# Rear doors, hinges, lights and loading step
	_box(BLACK,Vector3(0,1.5,-2.61),Vector3(1.93,1.876,0.062))
	_box(STRIP,Vector3(0,0.56,-2.641),Vector3(2.091,0.246,0.229))
	_box(0xe82f38,Vector3(0,2.408,-2.654),Vector3(0.492,0.076,0.031))
	_box(BLACK,Vector3(0,0.869,-2.708),Vector3(0.806,0.286,0.05))
	_box(0xfffae9,Vector3(0,0.875,-2.741),Vector3(0.537,0.135,0.018))
	_box(BLACK,Vector3(-0.2,1.171,-2.713),Vector3(0.214,0.076,0.066))
	decal(self,REAR,Vector3(-0.457,1.813,-2.717),Vector2(0.869,0.354),PI)
	for side in [-1,1]:
		_box(BLUE,Vector3(side*0.461,1.522,-2.659),Vector3(0.904,1.778,0.09),panels)
		for y in [0.949,2.135]:
			_box(STRIP,Vector3(side*0.923,y,-2.695),Vector3(0.129,0.09,0.044))
		_box(STRIP,Vector3(side*0.981,1.196,-2.635),Vector3(0.152,0.845,0.104))
		c._p("box",0xd23b2e,Vector3(side*0.982,1.19,-2.693),Vector3(0.128,0.739,0.034))
		_box(0xe9f3ff,Vector3(side*0.984,1.22,-2.714),Vector3(0.126,0.114,0.025))
		_box(BLUE,Vector3(side*0.953,2.46,-0.49),Vector3(0.159,0.178,4.15),panels).rotation.z = -side*0.76
		_box(STRIP,Vector3(side*1.044,0.865,-1.743),Vector3(0.057,0.154,1.70))
		if side == 1: _box(STRIP,Vector3(1.044,0.865,-0.06),Vector3(0.057,0.154,1.68))
		_box(STRIP,Vector3(side*1.02,0.865,1.676),Vector3(0.045,0.154,1.735))
		_box(STRIP,Vector3(side*1.042,1.209,-1.684),Vector3(0.036,0.047,1.51))
		_box(STRIP,Vector3(side*1.051,1.585,0.784),Vector3(0.012,1.607,0.015))
		_box(STRIP,Vector3(side*1.02,1.182,1.03),Vector3(0.063,0.07,0.211))
		_box(STRIP,Vector3(side*0.987,1.726,0.966),Vector3(0.061,0.866,0.138))
		c._p("box",0xcfe8f2,Vector3(side*0.973,1.712,1.443),Vector3(0.028,0.84,0.888))
		_box(BLUE,Vector3(side*0.966,1.747,2.039),Vector3(0.104,1.043,0.101),panels).rotation.x = -0.525
		_box(STRIP,Vector3(side*1.065,1.458,1.88),Vector3(0.307,0.085,0.106))
		_box(BLACK,Vector3(side*1.166,1.632,1.865),Vector3(0.167,0.387,0.157))
		_box(METAL,Vector3(side*1.166,1.633,1.78),Vector3(0.138,0.332,0.029))
		_box(BLACK,Vector3(side*0.76,1.059,2.656),Vector3(0.464,0.203,0.066)).rotation.z = side*0.123
		c._p("box",0xfff3a8,Vector3(side*0.749,1.061,2.689),Vector3(0.367,0.135,0.034)).rotation.z = side*0.123
		for pos in [Vector3(side*0.982,1.033,-2.713),Vector3(side*0.972,1.096,2.697)]:
			_box(0xe48c37,pos,Vector3(0.087,0.107,0.031))
			_box(0xffd553,pos,Vector3(0.101,0.124,0.054),flash)
		for z in [-1.728,1.728]:
			for i in 7:
				var a := (i-3)*PI/7
				_box(STRIP,Vector3(side*1.018,0.38+0.478*cos(a),z+0.478*sin(a)),Vector3(0.139,0.083,0.229)).rotation.x = a
	_finish(c)
	# Keep the sliding panel on the same live paint material after mesh merging.
	var metal := _box(BLUE,Vector3(-1.015,1.52,-0.058),Vector3(0.062,1.735,1.675),hatch)
	metal.material_override = enamel
	return 2.59
