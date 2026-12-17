extends RefCounted
const ORIGIN := Vector2(65.0,554.2)
const AXIS := Vector2(-0.3066,0.9518)
const RIGHT := Vector2(-0.9518,-0.3066)
const GREEN := 0x14594d
const OAK := 0x845233
const PAPER := 0xfff3d9
const RED := 0xae4530
const Parts = preload("res://scripts/parts.gd")

static func spot(x: float,z: float) -> Vector2:
	return ORIGIN+AXIS*z+RIGHT*x

static func at(x: float,y: float,z: float) -> Vector3:
	var p := spot(x,z)
	return Vector3(p.x,MapData.height(p)+0.091+y,p.y)

static func build(c) -> Array:
	var corners := [spot(-2,-1.5),spot(2,-1.5),spot(2,13.5),spot(-2,13.5)]
	c._lay_map(PackedVector2Array(corners),0.086,0xc29865)
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i+1)%4]
		var count := 5 if i%2 else 2
		for j in count:
			var p := a.lerp(b,(j+0.5)/count)
			var length := a.distance_to(b)/count
			c.face(p,p+b-a,MapData.height(p)-c.level)
			c.box(-length/2,-0.09,-0.06,length,0.27,0.12,OAK)
			c.box(-length/2,0.18,-0.06,length-0.012,0.018,0.12,0xa06a44)
			for k in [-1,1]:
				c.drum(Vector3((length/2-0.095)*k,0.2,0),0.019,0.019,0.006,0x443832,6)
	c.home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1998
	for i in 370:
		var p := spot(rng.randf_range(-1.9,1.9),rng.randf_range(-1.4,13.4))
		var r := rng.randf_range(0.01,0.034)
		c.drum(c._on(p,0.092),r,0.84*r,0.003,[0xa97d54,0xd7b381,0xb58a5b][i%3],5)
	for j in 28:
		var a := Vector2.from_angle(j*TAU/28)*0.43
		var b := Vector2.from_angle((j+1)*TAU/28)*0.43
		c.bar(c._on(ORIGIN+a,0.11),c._on(ORIGIN+b,0.11),0.023,0.023,RED)
	# Two benches under the trees, with a place reserved for the afternoon guest.
	for z in [6,10]:
		var p := spot(-3.65,z)
		c.face(p,p+AXIS,MapData.height(p)-c.level+0.069)
		for j in 4:
			c.box(-1.16,0.42,-0.26+0.134*j,2.32,0.07,0.119,0xad6e3d)
		for j in 3:
			c.box(-1.16,0.56+j*0.14,-0.27,2.32,0.123,0.062,0xad6e3d)
		for x in [-0.88,0.88]:
			c.box(x,0,-0.31,0.062,0.98,0.062,GREEN)
			c.box(x,0,0.15,0.062,0.44,0.062,GREEN)
		if z==10:
			c.seat(0,0.49,0,1.0)
		c.solid(c._xf*Vector3(0,0.44,0),Vector3(2.32,0.87,0.56),atan2(RIGHT.x,RIGHT.y))
	# Scoreboard with two sliding brass markers.
	var pos := spot(-3,1.6)
	c.face(pos,pos+AXIS,MapData.height(pos)-c.level+0.07)
	for x in [-1.22,1.16]:
		c.box(x,0,-0.1,0.08,2.1,0.1,OAK)
	c.box(-1.48,0.93,0,2.96,1.24,0.12,PAPER)
	c.box(-1.45,0.96,0.12,2.9,1.18,0.025,GREEN)
	c.box(-1.54,2.17,-0.12,3.08,0.063,0.49,RED)
	c._sign("CLUB DE PETANCA",Vector3(0,1.95,0.152),66,PAPER,0.0033)
	c._sign("M A D R I D E J O S",Vector3(0,1.73,0.152),37,0xf7ca66,0.003)
	var slides := []
	for i in 14:
		c._sign(str(i),Vector3(-1.235+0.19*i,1.35,0.161),38,PAPER,0.003)
	for i in 2:
		var y := 1.53-0.36*i
		c.box(-1.31,y,-0.004,2.62,0.025,0.165,0x192f2d)
		var pin := Parts.part("ball",[0xffcf50,0xff6035][i],Vector3.ZERO,Vector3(0.079,0.079,0.042))
		c.add_child(pin)
		pin.transform = c._xf*Transform3D(pin.basis,Vector3(-1.235,y,0.19))
		slides.append(pin)
	c.solid(c._xf*Vector3(0,1,0),Vector3(2.96,2,0.22),atan2(RIGHT.x,RIGHT.y))
	# The leather bag and an old steel tape measure.
	c.box(-0.43,0,0.25,0.86,0.33,0.4,0x66402d)
	c.box(-0.43,0.31,0.24,0.86,0.06,0.42,0x986041)
	for x in [-0.33,0.26]:
		c.box(x,0.01,0.24,0.07,0.369,0.43,0x482f24)
		c.box(x,0.19,0.669,0.07,0.046,0.018,0xe3aa42)
	c.box(-0.14,0.37,0.42,0.28,0.089,0.052,OAK)
	c.box(0.2,0.381,0.39,0.139,0.122,0.1,0xe9b238)
	c.home()
	return slides

static func ball(side: int,gold: bool) -> MeshInstance3D:
	var r := 0.042 if side<0 else 0.065
	var ink := 0xff5426 if side<0 else ((0xedb52e if gold else 0xe9f0f3) if side==0 else 0x485671)
	var node := Parts.part("ball",ink,Vector3.ZERO,Vector3.ONE*r)
	var mat: StandardMaterial3D = node.material_override.duplicate()
	mat.metallic = 0.29 if side>=0 else 0.0
	mat.roughness = 0.26
	node.material_override = mat
	if side>=0:
		for i in [-1,1]:
			var ring := Parts.part("ring_thin",0x635132 if gold else 0x243347,Vector3.UP*0.24*i,Vector3(0.99,0.43,0.99))
			node.add_child(ring)
	return node
