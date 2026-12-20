extends RefCounted
## Coordinates in the pool's frame. All six flywheels and their cranks
## sleep between sets. The loose weights exist only during an exercise.
const Parts := preload("res://scripts/parts.gd")
const RUBBER := 0x222e40
const STEEL := 0xc3cfdb
const RED := 0xd33943
const BRASS := 0xffc15d
const BENCH := Vector2(8.595,11.54)
const AXLE := Vector3(0,0.455,0.018)

static func _piece(parent,shape: String,col: int,at: Vector3,dims: Vector3) -> MeshInstance3D:
	var m := Parts.part(shape,col,at,dims)
	m.layers = 1<<10
	parent.add_child(m)
	return m

static func _disc(parent,x: float,r: float,w: float,colour: int) -> void:
	_piece(parent,"cyl",colour,Vector3(x,0,0),Vector3(r,w,r)).rotation.z = PI/2

static func make_bike(pool,x: float,z: float) -> Dictionary:
	var root := Node3D.new()
	pool.add_child(root)
	root.position = Vector3(x,0,z)
	var bike := {"at":Vector2(x,z),"root":root,"arms":[],"pedals":[]}
	_piece(root,"box",RUBBER,AXLE,Vector3(0.47,0.055,0.055))
	var hub := Node3D.new()
	root.add_child(hub)
	hub.position = Vector3(0,0.39,-0.31)
	bike.hub = hub
	_disc(hub,0,0.083,0.106,RED)
	for i in 3:
		_piece(hub,"box",STEEL,Vector3.ZERO,Vector3(0.024,0.506,0.026)).rotation.x = PI*i/3
	for s in [-1,1]:
		bike.arms.append(_piece(root,"box",STEEL,AXLE,Vector3(0.043,0.182,0.043)))
		bike.pedals.append(_piece(root,"box",RUBBER,AXLE,Vector3(0.187,0.043,0.19)))
	crank(bike,0)
	return bike

static func crank(bike: Dictionary,angle: float) -> void:
	bike.hub.rotation.x = -angle*2
	for i in 2:
		var s := 1.0 if i==0 else -1.0
		var axis := AXLE+Vector3(s*0.208,0,0)
		var offset := Vector3(0,cos(angle),-sin(angle))*0.182*s
		bike.arms[i].rotation.x = -angle
		bike.arms[i].position = axis+offset*0.5
		bike.pedals[i].position = axis+offset+Vector3(s*0.078,0,0)

static func weight(parent,large: bool) -> Node3D:
	var bar := Node3D.new()
	parent.add_child(bar)
	var span := 1.012 if large else 0.332
	var r := 0.235 if large else 0.128
	_disc(bar,0,0.031,span*2,STEEL)
	for s in [-1,1]:
		var x: float = span*s
		_disc(bar,x*0.815,r,0.104 if large else 0.082,RUBBER)
		_disc(bar,x*0.89,r*0.82,0.062,RED)
		_disc(bar,x*0.96,0.058,0.032,BRASS)
		if large:
			_disc(bar,s*0.578,0.038,0.236,0x596573)
	return bar

# The player faces local -Z. Solve contact from the machine, not from
# the width of the shirt. Hands stay on the grips when the build changes.
static func pedal(c,bike: Dictionary,angle: float) -> void:
	crank(bike,angle)
	var bob := sin(2*angle)*0.012
	c.inner.rotation = Vector3(0.108,0,0.031*sin(angle))
	c.inner.position = Vector3(0,0.824+bob,-0.03)
	var head := Vector3.UP*1.38
	var tilt := Basis(Vector3.RIGHT,-0.15)
	c.neck.transform = Transform3D(tilt,head-tilt*head)
	for i in 2:
		var s := -1.0 if i==0 else 1.0
		var foot = c._fl if i==0 else c._fr
		var hand = c._hl if i==0 else c._hr
		var grip: Vector3 = bike.root.to_global(Vector3(-s*0.29,1.388,-0.342))
		hand.position = c.inner.to_local(grip)
		foot.position = c.inner.to_local(bike.pedals[i].global_position+Vector3.UP*0.147)
		foot.rotation = Vector3(-0.104+s*0.1*sin(angle),0,0)

static func curl(c,weights: Array,side: int,lift: float) -> void:
	var turn := (1.0 if side==0 else -1.0)*lift
	c.inner.rotation = Vector3(-0.044*lift,0.049*turn,0.026*turn)
	c.inner.position = Vector3(0,-0.028*lift,0)
	var span := maxf(0.615,c._hx+0.12)
	for i in 2:
		var s := -1.0 if i==0 else 1.0
		var a := lift if i==side else 0.0
		var hand = c._hl if i==0 else c._hr
		hand.position = Vector3(s*(span-0.045*a),0.48+0.704*a,0.185+0.305*a+0.194*sin(a*PI))
		weights[i].global_transform = Transform3D(c.global_basis*Basis(Vector3.UP,s*1.38*(1-a)),hand.global_position)

static func press(c,bar: Node3D,lift: float) -> void:
	var wide: bool = c.physique=="ternesco"
	c.inner.rotation = Vector3(-PI/2,0,0)
	c.inner.position = Vector3(0,1.025 if wide else 0.978,0.958)
	var lo := 1.834 if wide else 1.572
	bar.position = Vector3(BENCH.x,lerpf(lo,2.24,lift),BENCH.y+0.226-0.12*lift)
	for s in [-1,1]:
		var hand = c._hl if s<0 else c._hr
		var foot = c._fl if s<0 else c._fr
		hand.position = c.inner.to_local(bar.to_global(Vector3(0.58*s,0,0)))
		foot.position = Vector3(0.396*s,0.046,0.147-c.inner.position.y)
		foot.rotation.x = PI/2
