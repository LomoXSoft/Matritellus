extends Node3D
## Reusable golden companion. Instantiate this script for the original round
## design, or override _build_model() to share movement and interactions.
const Parts = preload("res://scripts/parts.gd")
const HONEY := 0xc37d40
const BLOND := 0xdd9c5e
const EAR := 0xad622e
const GREY := 0xffe6c6
var body := Node3D.new()
var head := Node3D.new()
var tail := Node3D.new()
var legs := []
var trail: Array[Vector2] = []
var last := Vector2.INF
var pose := 0.0
var step := 0.0
var rest := 0.0
var d := {"state":"idle","pitch":0.83,"heart":null,"heart_t":0.0,"head_h":1.05,"long":1.35,"p":Vector2.ZERO}
var p: Vector2:
	get: return d.p
	set(value): d.p = value

func _piece(parent, color: int, pos: Vector3, radius: Vector3, tilt := 0.0, kind := "ball") -> void:
	var mesh := Parts.part(kind,color,pos,radius)
	mesh.rotation.z = tilt
	parent.add_child(mesh)

func _ready() -> void:
	name = "PerroDorado"
	d.root = self
	add_child(body)
	_build_model()
	pose_at(0,0,false)

func _build_model() -> void:
	_piece(body,HONEY,Vector3(0,0,-0.05),Vector3(0.473,0.414,0.66))
	_piece(body,BLOND,Vector3(0,0.02,0.28),Vector3(0.411,0.393,0.39))
	_piece(body,0xf3c493,Vector3(0,-0.03,0.5),Vector3(0.29,0.32,0.17))
	for i in 2:
		var s := 1-2*i
		_piece(body,BLOND,Vector3(0.263*s,0.02,-0.32),Vector3(0.188,0.295,0.264))
		for k in 4:
			_piece(body,0xce8944,Vector3(0.328*s,-0.047,k*0.14-0.18),Vector3(0.129,0.209,0.125),0.28*s)
		for j in 2:
			var leg := Node3D.new()
			leg.position = Vector3(s*0.207,0,0.345 if j==0 else -0.37)
			_piece(leg,HONEY,Vector3(0,-0.13,0),Vector3(0.117,0.22,0.114))
			_piece(leg,BLOND,Vector3(0,-0.301,0.049),Vector3(0.128,0.092,0.165))
			Parts.merge_under(leg)
			legs.append(leg)
			add_child(leg)
	# The white collar and little metal tag from the reference.
	_piece(body,0xfffdf3,Vector3(0,0.192,0.402),Vector3(0.36,0.19,0.302),0,"ring_thin")
	var tag := Parts.part("cyl",0xc4d2d4,Vector3(0,0.116,0.69),Vector3(0.059,0.024,0.059))
	tag.rotation.x = PI/2
	body.add_child(tag)
	_piece(body,0x596275,Vector3(0,0.12,0.704),Vector3(0.021,0.021,0.009))
	Parts.merge_under(body)
	body.add_child(head)
	head.position = Vector3(0,0.397,0.453)
	_piece(head,BLOND,Vector3.ZERO,Vector3(0.34,0.314,0.321))
	for s in [-1,1]:
		_piece(head,EAR,Vector3(0.321*s,-0.014,-0.016),Vector3(0.119,0.265,0.173),s*0.28)
		_piece(head,0xc17b3d,Vector3(0.333*s,-0.069,0.031),Vector3(0.104,0.211,0.157),s*0.25)
		_piece(head,0xf2d5b7,Vector3(0.128*s,0.046,0.24),Vector3(0.134,0.13,0.067))
		_piece(head,0x462719,Vector3(0.13*s,0.055,0.294),Vector3(0.056,0.064,0.035))
		_piece(head,0x231e21,Vector3(0.124*s,0.049,0.307),Vector3(0.04,0.046,0.027))
		_piece(head,0xfffdf6,Vector3(0.122*s-0.009,0.075,0.331),Vector3.ONE*0.014)
		_piece(head,GREY,Vector3(0.135*s,0.146,0.245),Vector3(0.063,0.02,0.023),s*0.07)
	_piece(head,0x482729,Vector3(0,-0.138,0.302),Vector3(0.134,0.09,0.098))
	_piece(head,0xfd9090,Vector3(0,-0.196,0.376),Vector3(0.071,0.064,0.042))
	for s in [-1,1]:
		_piece(head,GREY,Vector3(s*0.065,-0.07,0.333),Vector3(0.112,0.096,0.108))
	_piece(head,0x57372a,Vector3(0,0.002,0.429),Vector3(0.085,0.054,0.05))
	Parts.merge_under(head)
	body.add_child(tail)
	tail.position = Vector3(0,0.08,-0.554)
	for j in 4:
		_piece(tail,BLOND if j==3 else HONEY,Vector3(0,j*0.064,-j*0.084),Vector3(0.085,0.116-j*0.009,0.113))
	Parts.merge_under(tail)

func pose_at(dt: float, pace: float, cooking: bool) -> void:
	step += dt*(7.0+pace*3)
	rest = 0.0 if pace>0.05 or d.heart_t>0 else rest+dt
	var lie := 1.0 if not cooking and rest>5 else (0.53 if rest>0.65 else 0.0)
	pose = move_toward(pose,lie,dt*(3.5 if lie>pose else 5.0))
	var walk := minf(1,pace)
	body.position.y = 0.495-0.088*pose+0.026*walk*absf(sin(step))
	body.rotation.x = -sin(PI*pose)*0.23
	body.rotation.z = walk*0.083*sin(step)
	head.rotation.z = sin(step*0.19)*0.075
	head.rotation.x = -0.06-0.18*sin(PI*pose)+0.13*pose+0.04*cos(step*0.53)
	tail.rotation.y = sin(step*1.52)*(0.43 if d.heart_t>0 else 0.27)
	for i in 4:
		var leg = legs[i]
		var rear: bool = i%2==1
		var folded := minf(1.0,pose*2.0) if rear else maxf(0.0,pose*2.0-1.0)
		leg.rotation.x = sin(step)*walk*(0.6 if i in [0,3] else -0.6)-folded*(1.15 if not rear else -0.98)
		leg.position.y = 0.391-0.16*folded

func reset_at(pos: Vector2, facing: Vector2) -> void:
	p = pos
	last = facing
	trail.clear()
	rotation.y = atan2(facing.x-p.x,facing.y-p.y)
	position = MapData.at(p)
	reset_physics_interpolation()

func follow(dt: float, master: Vector2, goal: Vector2, watch: Vector2, travelling: bool, cooking: bool, gap := 1.17) -> void:
	if last.distance_to(master)>7 or p.distance_to(master)>20:
		reset_at(goal,master)
	if travelling and last.distance_to(master)>0.42:
		trail.append(last)
		last = master
	if not travelling:
		trail.clear()
		last = master
	if d.heart_t>0:
		d.heart_t = maxf(0,d.heart_t-dt)
		d.heart.position.y += dt*0.25
		d.heart.modulate.a = minf(1,d.heart_t*2.0)
		d.heart.visible = d.heart_t>0
	while not trail.is_empty() and p.distance_to(trail.front()) < 0.22:
		trail.pop_front()
	var target: Vector2 = trail.front() if travelling and not trail.is_empty() else goal
	var old := p
	if d.heart_t<=0 and (not travelling or master.distance_to(p)>gap):
		p = p.move_toward(target,dt*(2.9 if p.distance_to(master)>2.6 else 1.69))
	var dist := p.distance_to(old)
	var dir: Vector2 = p-old if dist>0.002 else watch-p
	if dir.length_squared()>0.000001:
		rotation.y = lerp_angle(rotation.y,atan2(dir.x,dir.y),1.0-exp(-6*dt))
	position = Vector3(p.x,MapData.foot(p),p.y)
	pose_at(dt,dist/maxf(dt,0.001),cooking)
