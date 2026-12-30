extends Node3D
## A parallel survey line leaves the well and the olive tree intact.
## Two equal wooden gauges measure the offset from each boundary stone.
const P := preload("res://scripts/palmos.gd")
const Parts := preload("res://scripts/parts.gd")
const GAUGE := 10.0 * P.PALM
const X := P.BACK_X - GAUGE
const HEIGHT := 0.67
const WOOD := 0xa26435
const TWINE := 0xf44321
const CREAM := 0xfff3bd
const IRON := 0x44332a
const Z := {"fondo":P.BACK,"oliva":P.TREE,"camino":P.STONE}
var posts := {}
var gauge: Node3D
var fixed_line: MeshInstance3D
var loose := []
var spool: Node3D
var flag: Node3D
var origin: Vector3
var carrying := false

static func point(stage: String) -> Vector2:
	return P.point(X,Z[stage])

static func eye(stage: String) -> Vector3:
	return MapData.at(point(stage),HEIGHT)

func _part(parent: Node3D, kind: String, colour: int, pos: Vector3, size: Vector3) -> MeshInstance3D:
	var mesh := Parts.part(kind,colour,pos,size)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	return mesh

func _mount(at: Vector3) -> Node3D:
	var holder := Node3D.new()
	add_child(holder)
	holder.position = at
	holder.rotation.y = -P.ALONG.angle()
	return holder

func _gauge(x: float,z: float) -> Node3D:
	var holder := _mount(MapData.at(P.point(x,z),HEIGHT))
	# The white band is ten handspans from the centre of either stone.
	# Dark inlaid divisions and alternating blocks remain legible at night.
	_part(holder,"box",WOOD,Vector3(-1.41,-0.096,0),Vector3(2.94,0.12,0.275))
	for i in 14:
		var at := -(i+0.5)*P.PALM
		_part(holder,"box",0xf4c057 if i%2 else 0xd89540,Vector3(at,-0.032,0),Vector3(P.PALM-0.007,0.013,0.25))
		_part(holder,"box",IRON,Vector3(at,-0.022,0.083),Vector3(0.012,0.009,0.055))
	for i in 15:
		var band := i==10
		_part(holder,"box",CREAM if band else IRON,Vector3(-i*P.PALM,-0.018,0),Vector3(0.056 if band else 0.016,0.013,0.267))
	for end in [-1,1]:
		_part(holder,"box",CREAM,Vector3(-GAUGE,-0.088,0.14*end),Vector3(0.056,0.14,0.012))
		_part(holder,"ball",IRON,Vector3(-2.844,-0.025,0.078*end),Vector3.ONE*0.018)
	Parts.merge_under(holder)
	return holder

func build() -> void:
	name = "Cordel"
	_gauge(P.BACK_X,P.BACK)
	gauge = _gauge(0,P.STONE)
	for stage in Z:
		var post := _mount(eye(stage))
		posts[stage] = post
		_part(post,"box",WOOD,Vector3(0,-0.45,0),Vector3(0.102,0.81,0.102))
		_part(post,"box",CREAM,Vector3(0,-0.235,0),Vector3(0.11,0.124,0.11))
		_part(post,"box",TWINE,Vector3(0,-0.22,0),Vector3(0.113,0.054,0.113))
		for side in [-1,1]:
			_part(post,"box",IRON,Vector3(0.044*side,0.009,0),Vector3(0.029,0.139,0.041))
		Parts.merge_under(post)
	flag = _mount(eye("fondo"))
	_part(flag,"cyl",WOOD,Vector3(0,0.53,0),Vector3(0.018,1.08,0.018))
	_part(flag,"box",TWINE,Vector3(-0.2,0.95,0),Vector3(0.4,0.25,0.021))
	_part(flag,"box",CREAM,Vector3(-0.2,0.95,0),Vector3(0.405,0.055,0.024))
	spool = _mount(Vector3.ZERO)
	_part(spool,"cyl",TWINE,Vector3.ZERO,Vector3(0.113,0.24,0.113))
	for side in [-1,1]:
		_part(spool,"cyl",0xe4b776,Vector3.UP*0.128*side,Vector3(0.135,0.029,0.135))
	Parts.merge_under(spool)
	fixed_line = _part(self,"cyl",TWINE,Vector3.ZERO,Vector3.ONE)
	_span(fixed_line,eye("fondo"),eye("oliva"))
	for i in 8:
		loose.append(_part(self,"cyl",TWINE,Vector3.ZERO,Vector3.ONE))

func _span(segment: MeshInstance3D,a: Vector3,b: Vector3) -> void:
	var d := b-a
	segment.visible = d.length_squared()>0.00001
	if not segment.visible: return
	segment.transform = Transform3D(Basis(Quaternion(Vector3.UP,d.normalized())).scaled_local(
		Vector3(0.021,d.length()+0.004,0.021)),(a+b)*0.5)

func step(stage: String, pick_up := false) -> void:
	var reading := stage=="leer"
	flag.visible = not reading
	if flag.visible: flag.position = eye(stage)
	gauge.visible = reading
	posts.camino.visible = not reading
	fixed_line.visible = pick_up or stage in ["camino","leer"]
	spool.visible = stage in ["oliva","camino"]
	carrying = spool.visible and not pick_up
	if pick_up: spool.position = eye("oliva")+Vector3.UP*0.19
	for line in loose: line.visible = false
	origin = eye("oliva" if fixed_line.visible else "fondo")
	if reading:
		_span(loose[0],origin,eye("camino")-Vector3(P.INTO.x,0,P.INTO.y)*0.25)

func carry(player) -> void:
	if not carrying: return
	var grip: Vector3 = player._hr.global_position
	var end := grip + Vector3(sin(player.h),0,cos(player.h))*0.16
	spool.position = end
	var sag := minf(0.22,origin.distance_to(end)*0.06)
	var prev := origin
	for i in loose.size():
		var t := float(i+1)/loose.size()
		var q := origin.lerp(end,t) - Vector3.UP*(4.0*t*(1.0-t)*sag)
		_span(loose[i],prev,q)
		prev = q

func reading() -> int:
	# Extend the line through the two guides to the road-side gauge.
	var a := point("fondo")
	var dir := point("oliva")-a
	var mark := P.point(-GAUGE,P.STONE)
	var end := a+dir*((mark-a).dot(P.INTO)/dir.dot(P.INTO))
	return roundi(absf((end-mark).dot(P.ALONG))/P.PALM)
