extends "res://scripts/furgoneta_body.gd"
const MARK = preload("res://assets/brofost/rotulo.svg")
const ICE = preload("res://assets/brofost/helados.svg")
const WHITE := 0xf6f6f1

func _lockers(side: int) -> void:
	var wall := Node3D.new()
	add_child(wall)
	wall.position = Vector3(side*1.005,1.66,-0.98)
	wall.rotation.y = side*PI/2
	for i in 4:
		var door := Node3D.new()
		wall.add_child(door)
		door.position.x = -1.57 + i*0.785
		if side == -1 and i == 1:
			hatch = door
			_box(0x9abbc7,Vector3(0.39,0,-0.035),Vector3(0.77,1.64,0.05),wall)
			for level in [-0.56,-0.12,0.32]:
				_box(0xdeedf3,Vector3(0.39,level,0),Vector3(0.71,0.37,0.06),wall)
				_box(0x417aba,Vector3(0.39,level+0.08,0.04),Vector3(0.68,0.04,0.02),wall)
		_box(WHITE,Vector3(0.39,0,0.04),Vector3(0.766,1.68,0.055),door)
		decal(door,ICE,Vector3(0.39,0,0.071),Vector2(0.76,1.665),0,4,i,false)
		if i<2:
			decal(door,MARK,Vector3(0.39,0.443,0.076),Vector2(0.744,0.498),0,2,i)
		_box(TRIM,Vector3(0.619,-0.018,0.087),Vector3(0.232,0.134,0.04),door)
		_box(METAL,Vector3(0.61,0.005,0.119),Vector3(0.161,0.04,0.04),door)
		for y in [-0.65,0.65]:
			_box(METAL,Vector3(0.025,y,0.078),Vector3(0.042,0.136,0.033),door)

func build(c) -> float:
	_begin(c)
	# Body and cab sit on the same suspension, with separate wheel arches.
	_box(TRIM,Vector3(0,0.57,-0.03),Vector3(1.48,0.33,5.08))
	_box(0x444853,Vector3(0,1.675,-0.98),Vector3(2.01,1.76,3.21))
	_box(WHITE,Vector3(0,2.585,-0.98),Vector3(2.12,0.132,3.32))
	_box(WHITE,Vector3(0,1.68,-2.62),Vector3(2.115,1.8,0.091))
	_box(WHITE,Vector3(0,1.66,0.654),Vector3(2.1,1.76,0.07))
	decal(self,MARK,Vector3(0,1.84,-2.673),Vector2(1.58,0.528),PI)
	_box(0x197bcc,Vector3(0,1.04,-2.682),Vector3(2.11,0.082,0.021))
	_box(TRIM,Vector3(0,0.54,-2.65),Vector3(2.13,0.199,0.16))
	_box(WHITE,Vector3(0,0.56,-2.74),Vector3(0.58,0.13,0.02))
	# High driving position, raked screen, short bonnet and reefer unit.
	_box(WHITE,Vector3(0,1.013,1.621),Vector3(1.988,0.51,1.82),panels)
	_box(WHITE,Vector3(0,1.47,0.796),Vector3(1.98,1.44,0.137),panels)
	_box(WHITE,Vector3(0,2.193,1.308),Vector3(1.99,0.108,1.17),panels)
	_box(WHITE,Vector3(0,2.387,1.03),Vector3(1.14,0.29,0.682))
	_box(TRIM,Vector3(0,2.39,1.381),Vector3(1.02,0.193,0.06))
	for y in [2.351,2.432]:
		_box(METAL,Vector3(0,y,1.414),Vector3(0.98,0.014,0.015))
	_box(WHITE,Vector3(0,1.255,2.36),Vector3(1.982,0.11,0.614),panels).rotation.x = 0.19
	var badge := Node3D.new()
	add_child(badge)
	badge.position = Vector3(0,1.321,2.36)
	badge.rotation.x = -PI/2 + 0.19
	decal(badge,MARK,Vector3.ZERO,Vector2(0.65,0.218),0)
	_box(TRIM,Vector3(0,0.698,2.537),Vector3(1.982,0.534,0.32))
	_box(WHITE,Vector3(0,1.023,2.525),Vector3(1.976,0.335,0.23),panels)
	_box(TRIM,Vector3(0,0.913,2.682),Vector3(1.038,0.478,0.097))
	for y in [0.746,0.834,0.922,1.01]:
		_box(0x161b23,Vector3(0,y,2.736),Vector3(0.90,0.047,0.028))
	_box(WHITE,Vector3(0,0.563,2.708),Vector3(0.51,0.136,0.02))
	_box(TRIM,Vector3(0,1.24,2.012),Vector3(1.91,0.18,0.42))
	c._p("box",0xcfe8f2,Vector3(0,1.73,2.035),Vector3(1.882,0.94,0.026)).rotation.x = -0.417
	for side in [-1,1]:
		_lockers(side)
		for z in [-2.594,0.638]:
			_box(WHITE,Vector3(side*1.04,1.68,z),Vector3(0.085,1.82,0.076))
		_box(METAL,Vector3(side*0.99,0.408,-0.21),Vector3(0.068,0.08,1.872))
		_box(TRIM,Vector3(side*0.9,0.614,1.007),Vector3(0.224,0.272,0.528))
		var wiper := _box(TRIM,Vector3(side*0.464,1.347,2.23),Vector3(0.64,0.032,0.04))
		wiper.rotation.z = -0.07
		_box(TRIM,Vector3(side*0.946,1.717,1.851),Vector3(0.081,0.924,0.07))
		c._p("box",0xcfe8f2,Vector3(side*0.95,1.7,1.342),Vector3(0.027,0.886,1.031))
		_box(WHITE,Vector3(side*0.955,1.719,2.028),Vector3(0.084,1.013,0.076),panels).rotation.x = -0.417
		_box(WHITE,Vector3(side*0.948,1.715,0.887),Vector3(0.097,0.92,0.166),panels)
		_box(TRIM,Vector3(side*0.47,1.328,1.011),Vector3(0.585,0.663,0.21))
		_box(TRIM,Vector3(side*0.47,1.672,1.019),Vector3(0.34,0.268,0.149))
		_box(TRIM,Vector3(side*0.997,1.12,0.918),Vector3(0.044,0.068,0.127))
		_box(TRIM,Vector3(side*1.065,1.438,1.922),Vector3(0.248,0.046,0.083))
		_box(TRIM,Vector3(side*1.184,1.539,1.929),Vector3(0.166,0.314,0.114))
		_box(METAL,Vector3(side*1.184,1.539,1.866),Vector3(0.135,0.252,0.016))
		decal(self,MARK,Vector3(side*1.001,1.06,1.379),Vector2(0.55,0.184),side*PI/2)
		for z in [-1.728,1.728]:
			for i in 7:
				var a := (i-3)*PI/7
				var arch := _box(TRIM,Vector3(0.959*side,0.38+0.494*cos(a),z+0.494*sin(a)),Vector3(0.14,0.09,0.249))
				arch.rotation.x = a
		_box(TRIM,Vector3(side*0.746,1.025,2.651),Vector3(0.46,0.216,0.053))
		c._p("box",0xfff3a8,Vector3(side*0.709,1.032,2.69),Vector3(0.32,0.14,0.045))
		c._p("box",0xd23b2e,Vector3(side*0.747,0.691,-2.717),Vector3(0.28,0.13,0.053))
		for pos in [Vector3(side*0.926,1.035,2.69),Vector3(side*0.952,0.694,-2.713)]:
			_box(0xc06919,pos,Vector3(0.104,0.135,0.05))
			_box(0xffdf55,pos,Vector3(0.125,0.155,0.077),flash)
	_finish(c)
	return 2.65
