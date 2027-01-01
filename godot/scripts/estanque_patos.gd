extends "res://scripts/obra.gd"
## Historic pond. +Z is the bill. Each family follows its own continuous
## circuit, with the ducklings following at intervals along the same curve.
const WATER := 0.115
const FLOCK := [
	# plumage, size, route, time offset
	[1,1.05,0,0.0],[2,0.58,0,-1.8],[2,0.56,0,-3.19],[2,0.51,0,-4.58],
	[0,1.08,1,1.5],[1,1.0,1,-1.1],[0,1.13,2,1.8],[3,1.03,2,-1.4]]
var birds: Array[Node3D] = []
var clock := 0.0
var center: Vector2
var _check := 0.0
var _rim := PackedVector2Array()
var feeding := false
var _elapsed := 0.0
var _launch := Vector3.ZERO
var _meal := Vector2.ZERO
var _starts: Array[Vector2] = []
var _spots: Array[Vector2] = []
var _grain: Array[Node3D] = []
var _eaten := 0
const ARRIVE := 8.0
const LEAVE := 11.5
const END := 20.0

func build(world, point: Vector2) -> void:
	W = world
	name = "Estanque"
	center = point
	position = MapData.at(point)
	level = position.y
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	var water := ShaderMaterial.new()
	water.shader = Shader.new()
	water.shader.code = """
shader_type spatial;
varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment(){
	float t = TIME*0.68;
	float d = length(vec2(p.x/(5.1+0.049*p.y),p.y/13.45));
	float f = sin(p.y*8.0+sin(p.x*3.0+t)+t)+sin(p.y*10.0-p.x*1.7-t)+cos(p.x*5.1+p.y*1.4+t);
	float rim = smoothstep(0.61,1.0,d+f*0.011);
	vec3 base = mix(vec3(0.027,0.28,0.32),vec3(0.17,0.58,0.51),rim);
	ALBEDO = base+vec3(0.03,0.06,0.07)*f*0.43+vec3(0.48,0.51,0.48)*smoothstep(2.42,2.77,f);
	ROUGHNESS = 0.36;
	SPECULAR = 0.29;
}
"""
	_mats["water"] = water
	var outline := PackedVector2Array()
	for i in 64:
		var a := _shore(i)
		var b := _shore(i+1)
		outline.append(a)
		var d := a.direction_to(b)
		var mid := Vector3((a.x+b.x)*0.5,0.09,(a.y+b.y)*0.5)
		var turn := -d.angle()
		var length := a.distance_to(b)
		solid(mid+Vector3.UP*0.12,Vector3(length+0.07,0.88,0.49),turn)
		_xf = Transform3D(Basis(Vector3.UP,turn),mid)
		cbox(Vector3.ZERO,Vector3(length+0.11,0.54,0.4),0x897260)
		var n := ceili(length/0.85)
		for j in n:
			var x := length*((j+0.5)/n-0.5)
			cbox(Vector3(x,0.295,0),Vector3(length/n-0.012,0.14,0.54),[0xe0c299,0xc3ac91,0xceb694,0xd3c6b3][(j+i*3)%4])
	home()
	flat(outline,WATER,"water")
	_rim = outline
	for i in [3,4,5,15,20,28,29,39,42,49,53,60]:
		var a := _shore(i)*0.91
		var p := Vector3(a.x,WATER,a.y)
		ball(p,0.45,0x918c71,0.64,8,4)
		for j in 9:
			var v := Vector3.RIGHT.rotated(Vector3.UP,j*2.39)
			var q := p+v*0.26
			var h := 0.46+0.49*absf(sin(i+j*3.8))
			bar(q,q+Vector3.UP*h+v*0.2,0.055,0.038,0x769741 if j%2 else 0x9ca847)
			if j%4==0:
				drum(q+Vector3.UP*(h-0.02)+v*0.2,0.051,0.043,0.23,0x774827,6)
	_commit()
	var models := {}
	for v in FLOCK:
		var bird: Node3D
		if not models.has(v[0]):
			bird = duck(v[0])
			models[v[0]] = bird
		else:
			bird = models[v[0]].duplicate()
		add_child(bird)
		bird.scale = Vector3.ONE*v[1]
		birds.append(bird)
	_swim()

func _shore(i: int) -> Vector2:
	var a := TAU*i/64
	return Vector2((5.1+0.66*sin(a))*cos(a),13.45*sin(a))

func duck(k: int, wake := true) -> Node3D:
	var duck := Node3D.new()
	var feather: int = [0xe8dfce,0xfffcf0,0xffd34d,0xc58b57][k]
	var wing: int = [0x9f9e96,0xeee4d3,0xf5ae36,0x915e3c][k]
	var head: int = [0x147359,0xfffdf5,0xffdc5c,0xbd8452][k]
	var bill := 0xffb521 if k==0 else 0xff8c22
	ball(Vector3(0,0.148,-0.05),0.318,feather,0.75)
	ball(Vector3(0,0.173,0.145),0.265,0x85472b if k==0 else feather,0.86)
	bar(Vector3(0,0.16,-0.21),Vector3(0,0.32,-0.48),0.22,0.114,wing)
	drum(Vector3(0,0.29,0.175),0.145,0.131,0.155,head,12)
	if k==0:
		drum(Vector3(0,0.342,0.175),0.153,0.143,0.052,0xfffdf0)
	ball(Vector3(0,0.519,0.201),0.217,head)
	ball(Vector3(0,0.459,0.431),0.134,bill,0.36)
	for s in [-1,1]:
		ball(Vector3(s*0.142,0.55,0.348),0.046,0x242027)
		ball(Vector3(s*0.151,0.567,0.383),0.015,0xffffff)
		ball(Vector3(s*0.226,0.185,-0.087),0.177,wing,0.71)
		ball(Vector3(s*0.217,0.201,-0.22),0.142,0x395386 if k==0 else wing,0.59)
		if not wake: continue
		# Thin, broken wake, travelling with the bird.
		for j in 2:
			var a := Vector3(s*(0.24+j*0.21),0.029,-j*0.42)
			bar(a,a+Vector3(s*0.174,0,-0.337),0.031,0.008,0xb5e7db)
	_commit_merged(duck)
	return duck

static func route(index: int, t: float) -> Vector2:
	match index:
		0: return Vector2(3.27*cos(t*0.153),9.83*sin(t*0.153))
		1: return Vector2(1.45*sin(t*0.315),4.18+2.08*cos(t*0.315))
		_: return Vector2(1.46*sin(-t*0.293),-4.33+1.97*cos(t*0.293))

# Use the actual curb rather than a circular trigger around the long pond.
func shore(at: Vector2) -> Vector2:
	var p := at-center
	if absf(p.x)>7.8 or absf(p.y)>15.8:
		return Vector2.INF
	var best := Vector2.INF
	var dist := 1.94*1.94
	for i in _rim.size():
		var q := Geometry2D.get_closest_point_to_segment(p,_rim[i-1],_rim[i])
		var d := q.distance_squared_to(p)
		if d<dist:
			best = q
			dist = d
	return best

func scatter(at: Vector2) -> bool:
	if feeding:
		return false
	var edge := shore(at)
	if not edge.is_finite():
		return false
	_meal = edge*0.57
	_launch = MapData.at(at,1.08)-position
	_elapsed = 0.0
	_eaten = 0
	_check = 0.0
	feeding = true
	_starts.clear()
	_spots.clear()
	# Assign a place facing the food, preserving the birds' angular order.
	var order := []
	for i in birds.size():
		var pos := birds[i].position
		_starts.append(Vector2(pos.x,pos.z))
		_spots.append(Vector2.ZERO)
		order.append(i)
		if _grain.size()<=i:
			var handful := Node3D.new()
			for j in 3:
				var crumb := Parts.part("ball",0xffc954 if j else 0xffe4a0,Vector3(j*0.084-0.084,0,sin(j*2.7)*0.109),Vector3(0.055,0.04,0.049))
				handful.add_child(crumb)
			add_child(handful)
			_grain.append(handful)
		_grain[i].position = _launch
		_grain[i].visible = true
	order.sort_custom(func(a,b): return (_starts[a]-_meal).angle()<(_starts[b]-_meal).angle())
	var first := 0.0
	var cost := INF
	for k in 24:
		var turn := k*TAU/24
		var distance := 0.0
		for j in order.size():
			distance += _starts[order[j]].distance_to(_meal+Vector2.from_angle(turn+j*TAU/order.size())*1.47)
		if distance<cost:
			cost = distance
			first = turn
	for j in order.size():
		_spots[order[j]] = _meal+Vector2.from_angle(first+j*TAU/order.size())*1.47
	return true

func _feed_step(dt: float) -> void:
	_elapsed += dt
	for i in birds.size():
		var bird := birds[i]
		var goal := _spots[i]
		var dir := goal.direction_to(_meal)
		var food := goal+dir*0.43*bird.scale.x
		var fall := clampf((_elapsed-i*0.034)/0.67,0,1)
		_grain[i].position = _launch.lerp(Vector3(food.x,WATER+0.026,food.y),fall)+Vector3.UP*(4.4*fall*(1.0-fall))
		var arrival := minf(ARRIVE,1.55+_starts[i].distance_to(goal)*0.39)
		var approach := clampf((_elapsed-0.47)/(arrival-0.47),0,1)
		var p := _starts[i].lerp(goal,approach)
		var heading := _starts[i].direction_to(goal) if approach<0.92 else dir
		var peck := 0.0
		if _elapsed>=arrival and _elapsed<LEAVE:
			peck = pow(maxf(0,sin((_elapsed-arrival)*5.5)),2)
			if _grain[i].visible and _elapsed>arrival+1.4:
				_grain[i].visible = false
				_eaten += 1
		if _elapsed>LEAVE:
			var v: Array = FLOCK[i]
			var t: float = clock+v[3]
			var back := smoothstep(LEAVE,END,_elapsed)
			var next := route(v[2],t+0.04)
			p = goal.lerp(route(v[2],t),back)
			heading = goal.lerp(next,smoothstep(LEAVE,END,_elapsed+0.04))-p
		bird.position = Vector3(p.x,WATER+0.009*sin(_elapsed*4+i),p.y)
		bird.rotation.y = lerp_angle(bird.rotation.y,atan2(heading.x,heading.y),1-exp(-8*dt))
		bird.rotation.x = peck*0.78
	if _elapsed>=END:
		feeding = false
		_swim()

func _swim() -> void:
	for i in birds.size():
		var v: Array = FLOCK[i]
		var t: float = clock+v[3]
		var p := route(v[2],t)
		var d := route(v[2],t+0.04)-p
		birds[i].position = Vector3(p.x,WATER+0.009*sin(t*3.47),p.y)
		birds[i].rotation.y = atan2(d.x,d.y)

func _process(dt: float) -> void:
	_check -= dt
	if _check>0:
		return
	var g = W.get_parent()
	if not g or g.get("player")==null or g.player.p.distance_squared_to(center)>90*90:
		if feeding:
			_feed_step(END)
		_check = 0.6
		return
	if g.get("paused") or g.menu.visible:
		return
	clock += dt
	if feeding:
		_feed_step(dt)
	else:
		_swim()
