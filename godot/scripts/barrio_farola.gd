extends "res://scripts/obra.gd"
## San Agustin meets La Paz. The little yellow disc in the PNOA orthophoto
## is south of the road graph's junction. Only the ironwork can come down.
const CENTRE := Vector2(524.58, 328.73)
const RADIUS := 0.90
const CAP := 0.125
const CAST := 0x343839
const EDGE := 0x64645b
const PAINT := 0xe7ad31
const ENAMEL := 0xf9f8ec
const LIT := 0xfff1c4
const ARM := 0.91
const LIGHT_Y := 5.34
var post: RigidBody3D

func build(world) -> void:
	W = world
	name = "BarrioFarola"
	position = MapData.at(CENTRE)
	world.add_child(self)
	# Bevelled, mountable kerb. Leave the street's driving surface intact.
	drum(Vector3.DOWN*0.09,RADIUS,RADIUS,0.18,PAINT,40)
	drum(Vector3.UP*0.085,RADIUS,0.86,0.04,0xf1bf50,40)
	drum(Vector3.UP*0.119,0.68,0.68,0.012,0x9a9282,40)
	for i in 12:
		_xf = Transform3D(Basis(Vector3.UP,i*TAU/12),Vector3.ZERO)
		bar(Vector3(0.682,CAP,0),Vector3(0.856,CAP,0),0.012,0.004,0xb08337)
	_xf = Transform3D.IDENTITY
	_commit_merged(self)
	post = RigidBody3D.new()
	post.name = "FarolaSanAgustin"
	post.mass = 120.0
	post.freeze = true
	post.position.y = CAP+0.006
	add_child(post)
	_shaft()
	var panes := []
	var shade := CylinderMesh.new()
	shade.radial_segments = 8
	shade.rings = 0
	shade.bottom_radius = 0.137
	shade.top_radius = 0.193
	shade.height = 0.49
	# The lanterns support the fallen head so the glass stays above the road.
	var housing := CapsuleShape3D.new()
	housing.radius = 0.217
	housing.height = 0.96
	for i in 3:
		_xf = Transform3D(Basis(Vector3.UP,i*TAU/3-0.18),Vector3.ZERO)
		_arm()
		var glass := MeshInstance3D.new()
		glass.mesh = shade
		glass.material_override = Parts.mat(LIT)
		glass.transform = _xf.translated_local(Vector3(ARM,LIGHT_Y,0))
		post.add_child(glass)
		panes.append(glass)
		var support := CollisionShape3D.new()
		support.shape = housing
		support.position = glass.position+Vector3.UP*0.025
		post.add_child(support)
	# The low sign faces the camera on San Agustin. The other is seen from behind.
	_sign(0.90,0.06)
	_sign(2.05,-2.62)
	_xf = Transform3D.IDENTITY
	_commit_merged(post)
	var shape := CollisionShape3D.new()
	var shaft := CylinderShape3D.new()
	shaft.radius = 0.14
	shaft.height = 6.28
	shape.position.y = shaft.height*0.5
	shape.shape = shaft
	post.add_child(shape)
	# One spot in the shared light pool switches all three panes together.
	world.lamp_bodies.append({"at":post.global_position+Vector3.UP*LIGHT_Y,"body":post,"glass":panes,"rad":0.36})
	world.sin_muebles.append(Rect2(CENTRE-Vector2.ONE*1.1,Vector2.ONE*2.2))

func _shaft() -> void:
	drum(Vector3.ZERO,0.239,0.224,0.085,CAST)
	for i in 4:
		var a := i*PI/2+PI/4
		drum(Vector3(0.187*cos(a),0.08,0.187*sin(a)),0.022,0.022,0.027,EDGE,6)
	drum(Vector3.UP*0.08,0.167,0.132,0.18,CAST)
	drum(Vector3.UP*0.24,0.127,0.098,1.12,CAST)
	drum(Vector3.UP*1.34,0.118,0.065,0.14,CAST)
	drum(Vector3.UP*1.47,0.072,0.046,4.35,CAST)
	for ring in [[0.24,0.148],[0.31,0.132],[1.24,0.121],[1.33,0.133],[1.48,0.091],
			[2.97,0.077],[3.02,0.074],[4.42,0.082],[4.54,0.085],[4.89,0.083],[5.49,0.076],[5.69,0.069]]:
		var y: float = ring[0]
		var r: float = ring[1]
		drum(Vector3.UP*y,r*0.86,r,0.028,EDGE)
		drum(Vector3.UP*(y+0.023),r,r*0.85,0.033,CAST)
	drum(Vector3.UP*5.79,0.044,0.028,0.29,CAST)
	ball(Vector3.UP*6.06,0.046,EDGE,1.45)
	drum(Vector3.UP*6.09,0.036,0.002,0.21,CAST)

func _arm() -> void:
	# Rolled iron, with a large scroll at the shaft and a smaller return at the cup.
	_curve(Vector2(0.04,4.51),Vector2(0.55,4.77),Vector2(0.89,4.20),Vector2(ARM,4.88),0.044)
	_curve(Vector2(0.05,4.91),Vector2(0.46,4.91),Vector2(0.38,4.53),Vector2(0.66,4.49),0.032)
	_scroll(Vector2(0.256,4.53),0.193,1.39)
	_scroll(Vector2(0.642,4.62),0.109,-1.69)
	for side in [-1,1]:
		_curve(Vector2(ARM,4.89),Vector2(ARM+side*0.06,4.96),Vector2(ARM+side*0.143,4.96),Vector2(ARM+side*0.13,5.116),0.025)
	drum(Vector3(ARM,4.84,0),0.075,0.039,0.105,CAST)
	drum(Vector3(ARM,4.936,0),0.036,0.067,0.118,EDGE)
	drum(Vector3(ARM,5.045,0),0.085,0.151,0.062,CAST,8)
	for j in 8:
		var radial := Vector3(cos(j*PI/4),0,sin(j*PI/4))
		bar(Vector3(ARM,5.096,0)+radial*0.138,Vector3(ARM,5.58,0)+radial*0.194,0.012,0.012,EDGE)
	drum(Vector3(ARM,5.573,0),0.204,0.225,0.05,CAST)
	drum(Vector3(ARM,5.615,0),0.232,0.224,0.03,EDGE)
	drum(Vector3(ARM,5.64,0),0.216,0.114,0.093,CAST)
	drum(Vector3(ARM,5.724,0),0.123,0.061,0.038,EDGE)
	ball(Vector3(ARM,5.793,0),0.062,CAST,1.12,8,5)

func _curve(a: Vector2,b: Vector2,c: Vector2,d: Vector2,w: float) -> void:
	var p := a
	for j in range(1,13):
		var q := a.bezier_interpolate(b,c,d,j/12.0)
		bar(Vector3(p.x,p.y,0),Vector3(q.x,q.y,0),w,w,CAST)
		p = q

func _scroll(centre: Vector2,r: float,start: float) -> void:
	var p := centre+Vector2.from_angle(start)*r
	for j in range(1,24):
		var t := j/23.0
		var q := centre+Vector2.from_angle(start+t*7.7)*r*(1.0-0.81*t*t)
		bar(Vector3(p.x,p.y,0),Vector3(q.x,q.y,0),0.026,0.026,CAST)
		p = q
	ball(Vector3(p.x,p.y,0),0.029,EDGE,1,7,4)

func _sign(y: float,angle: float) -> void:
	_xf = Transform3D(Basis(Vector3.UP,angle),Vector3.UP*y)
	box(-0.035,-0.165,0.04,0.07,0.33,0.106,CAST)
	slab(oval(0,0,0.268,0.268,36),0.163,0.024,ENAMEL)
	slab(oval(0,0,0.248,0.248,36),0.166,0,0x1956bb)
	for i in 3:
		var a := 0.08+i*TAU/3
		var arc := PackedVector2Array()
		for j in 10:
			arc.append(Vector2.from_angle(a+j*0.141)*0.168)
		for j in range(9,-1,-1):
			arc.append(Vector2.from_angle(a+j*0.141)*0.134)
		slab(arc,0.170,0,ENAMEL)
		var end := Vector2.from_angle(a+1.269)
		slab(PackedVector2Array([end*0.092,end*0.21,end*0.136-end.orthogonal()*0.087]),0.170,0,ENAMEL)
	_xf = _xf.rotated_local(Vector3.UP,PI)
	slab(oval(0,0,0.267,0.267,36),-0.138,0,0x888780)
