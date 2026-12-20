extends RefCounted
## Distances are measured along the centre line. Positive offsets are on
## the rider's right. Only the square wraps around the starting line.
const HALF := 13.25
const RADIUS := 5.2
const OVAL := 4*HALF+TAU*RADIUS
const AVENUE := [Vector2(-164.0,262.7),Vector2(-176,257.3),Vector2(-240.5,230.6),
	Vector2(-264.1,219.7),Vector2(-275.3,212.8),Vector2(-324.3,194),Vector2(-356.1,180.8)]
var site: String
var key := "maxi_best_ms"
var lap := 130.0
var laps := 1
var length: float
var gates := PackedFloat32Array()
var line := Curve2D.new()
var plaza
var origin: Vector2
var axis: Vector2

func _init(world, location: String) -> void:
	site = location
	if site!="cristo":
		key = "maxi_"+site+"_best_ms"
	match site:
		"plaza":
			plaza = world.plaza
			lap = OVAL
			laps = 2
			gates = PackedFloat32Array([10,21,32,43,54,65,76])
		"reina":
			# Follow the north branch of the fork, including its bend.
			line.bake_interval = 0.4
			for i in AVENUE.size():
				var a: Vector2 = AVENUE[maxi(0,i-1)]
				var b: Vector2 = AVENUE[mini(AVENUE.size()-1,i+1)]
				var tangent := a.direction_to(b)
				var point: Vector2 = AVENUE[i]
				line.add_point(point,-tangent*point.distance_to(a)/3,tangent*point.distance_to(b)/3)
			lap = line.get_baked_length()
			gates = PackedFloat32Array([14,30,46,57,68,85,101,118,129,140,159,174,187,198])
		_:
			var walk = world.paseo
			origin = walk.spot(14,walk.vc(14))
			axis = origin.direction_to(walk.spot(144,walk.vc(144)))
			gates = PackedFloat32Array([13,27,41,55,68,82,96,109,121])
	length = lap*laps

func _oval(s: float,z: float) -> Vector2:
	# Two identical half-laps, each a straight followed by a semicircle.
	var d := fposmod(s+HALF,OVAL)
	var sign_x := 1.0 if d<OVAL/2 else -1.0
	d = fposmod(d,OVAL/2)
	var xy := Vector2(d-HALF,z-RADIUS)
	if d>2*HALF:
		var angle := (d-2*HALF)/RADIUS
		xy = Vector2(HALF,0)+Vector2(sin(angle),-cos(angle))*(RADIUS-z)
	return plaza.spot(0.6+sign_x*xy.x,9.7+sign_x*xy.y)

func point(s: float,z: float) -> Vector2:
	if site=="plaza":
		return _oval(s,z)
	var f := axis
	var centre := origin+s*f
	if site=="reina":
		var d := clampf(s,0,lap)
		f = line.sample_baked(maxf(d-0.8,0)).direction_to(line.sample_baked(minf(lap,d+0.8)))
		centre = line.sample_baked(d)+f*(s-d)
	return centre+Vector2(-f.y,f.x)*z

func heading(s: float) -> float:
	var f := point(s+0.14,0)-point(s-0.14,0)
	return atan2(f.x,f.y)

## Read progress and signed offset from a free world position. Resolve
## the seam relative to the previous reading, even when turning back.
func locate(p: Vector2,previous: float) -> Vector2:
	if site=="plaza":
		var u: Vector2 = plaza.spot(1,0)-plaza.spot(0,0)
		var rel: Vector2 = p-plaza.spot(0.6,9.7)
		var x := rel.dot(u)
		var y := rel.dot(Vector2(-u.y,u.x))
		var s := x if y<0 else OVAL*0.5-x
		if x>HALF:
			s = HALF+RADIUS*atan2(x-HALF,-y)
		elif x< -HALF:
			s = OVAL*0.5+HALF+RADIUS*atan2(-x-HALF,y)
		s += roundf((previous-s)/OVAL)*OVAL
		return Vector2(s,RADIUS-Vector2(maxf(0,absf(x)-HALF),y).length())
	if site=="reina":
		var d := line.get_closest_offset(p)
		var angle := heading(d)
		var delta := p-point(d,0)
		return Vector2(d+delta.dot(Vector2(sin(angle),cos(angle))),delta.dot(Vector2(-cos(angle),sin(angle))))
	return Vector2((p-origin).dot(axis),(p-origin).dot(Vector2(-axis.y,axis.x)))

func nearby(p: Vector2,margin: float) -> bool:
	match site:
		"reina":
			return line.get_closest_point(p).distance_squared_to(p)<margin*margin
		"plaza":
			var centre := Geometry2D.get_closest_point_to_segment(p,plaza.spot(0.6-HALF,9.7),plaza.spot(0.6+HALF,9.7))
			return absf(centre.distance_to(p)-RADIUS)<margin
		_:
			return Geometry2D.get_closest_point_to_segment(p,point(-5,0),point(length+5,0)).distance_to(p)<margin
