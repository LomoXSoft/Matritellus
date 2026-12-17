extends RefCounted
const Parts := preload("res://scripts/parts.gd")
const GREEN := 0x184f3d
const GOLD := 0xf0b741
const RED := 0xbd3541
const WHITE := 0xfff6d8
var book: Node3D
var napkin: Node3D
var table: Node3D
var ribbon: Node3D
var shared: Node3D
var flag: Node3D
var glint: Node3D

func _group(pool,q: Vector2) -> Node3D:
	var node := Node3D.new()
	pool.add_child(node)
	node.position = Vector3(q.x,0,q.y)
	return node

func _part(p,shape: String,col: int,x: float,y: float,z: float,a: float,b: float,c: float) -> MeshInstance3D:
	var mesh := Parts.part(shape,col,Vector3(x,y,z),Vector3(a,b,c))
	p.add_child(mesh)
	return mesh

func _oil(group,x: float,z: float) -> void:
	_part(group,"cyl",GREEN,x,0.28,z,0.113,0.45,0.113)
	_part(group,"ball",GREEN,x,0.49,z,0.113,0.081,0.113)
	_part(group,"cyl",GREEN,x,0.59,z,0.047,0.18,0.047)
	_part(group,"cyl",GOLD,x,0.68,z,0.053,0.075,0.053)
	_part(group,"cyl",WHITE,x,0.28,z,0.117,0.23,0.117)
	_part(group,"cyl",GOLD,x,0.18,z,0.119,0.034,0.119)

func build(pool,shade: Vector2,mark: Vector2) -> void:
	table = _group(pool,Vector2(35.48,16.76))
	_part(table,"box",GREEN,0,0.025,0,2.4,0.042,1.21)
	for s in [-1,1]:
		_part(table,"box",GOLD,1.0*s,0.055,0,0.055,0.02,1.21)
		_part(table,"box",WHITE,1.1*s,0.055,0,0.076,0.02,1.21)
	_oil(table,-0.52,0.12)
	_part(table,"box",0xb57839,0.54,0.26,0,0.65,0.42,0.52)
	_part(table,"box",0xd8a766,0.54,0.49,0,0.71,0.064,0.56)
	_part(table,"box",GOLD,0.19,0.43,0,0.049,0.116,0.105)
	for z in [-0.23,0.21]:
		_part(table,"box",0xe4b67a,0.54,0.27,z,0.67,0.4,0.042)
	_part(table,"ring",0x976022,0.54,0.52,0,0.21,0.21,0.21).rotation.x = PI/2
	Parts.merge_under(table,[],true)
	shared = _group(pool,shade+Vector2(-1.22,-0.35))
	_part(shared,"cyl",WHITE,0,0.052,0,0.58,0.073,0.58)
	_oil(shared,0.31,0.0)
	for i in 3:
		_part(shared,"ball",0xd24928,-0.14,0.19,0.21*i-0.18,0.121,0.12,0.118)
		_part(shared,"ball",0xd49a4b,0.1,0.156,0.18*i-0.19,0.134,0.075,0.095)
	Parts.merge_under(shared,[],true)
	ribbon = _group(pool,shade)
	_part(ribbon,"cyl",RED,0,1.35,0,0.116,0.23,0.116)
	for s in [-1,1]:
		_part(ribbon,"ball",RED,-0.09,1.38,0.16*s,0.085,0.115,0.17)
		_part(ribbon,"box",RED,-0.15,1.16,0.1*s,0.035,0.38,0.106).rotation.x = -s*0.49
	_part(ribbon,"ring",GOLD,0,0.045,0,0.85,0.09,0.85)
	Parts.merge_under(ribbon,[],true)
	flag = _group(pool,mark)
	_part(flag,"ring",GOLD,0,0.1,0,0.58,0.1,0.58)
	for s in [-1,1]:
		_part(flag,"cyl",WHITE,0,0.67,0.88*s,0.034,1.22,0.034)
		_part(flag,"box",RED,0,1.08,s*1.11,0.015,0.28,0.47)
		_part(flag,"box",WHITE,0,1.08,s*1.11,0.016,0.07,0.47)
	_part(flag,"box",GREEN,0,1.44,-0.87,0.12,2.7,0.07)
	for i in 10:
		_part(flag,"box",WHITE,0,0.3+0.25*i,-0.87,0.122,0.045,0.08)
	Parts.merge_under(flag,[],true)
	napkin = _part(flag,"box",WHITE,0,2.78,-0.87,0.041,0.38,0.36)
	book = _group(pool,Vector2.ZERO)
	for s in [-1,1]:
		_part(book,"box",0x753649,0.146*s,0,0,0.308,0.33,0.078).rotation.y = s*0.25
		_part(book,"box",WHITE,0.138*s,0,-0.04,0.275,0.30,0.048).rotation.y = s*0.25
	_part(book,"box",GOLD,0.15,-0.068,0.05,0.2,0.035,0.015).rotation.y = 0.25
	_part(book,"box",WHITE,-0.18,0.086,0.049,0.108,0.066,0.017).rotation.y = -0.25
	Parts.merge_under(book,[],true)
	var title := Label3D.new()
	title.text = "LA PODA"
	title.font_size = 34
	title.outline_size = 0
	title.pixel_size = 0.00134
	title.modulate = Parts.col(WHITE)
	title.position = Vector3(0.15,0.038,0.05)
	title.rotation = Vector3(0,0.25,PI)
	book.add_child(title)
	glint = _group(pool,Vector2.ZERO)
	for i in 4:
		var ray := _part(glint,"ball",GOLD if i%2 else WHITE,0,0,0,0.46 if i%2==0 else 0.26,0.029,0.055)
		ray.rotation.y = i*PI/4
		ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glint.hide()
