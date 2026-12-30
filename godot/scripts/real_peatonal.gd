extends RefCounted
## Northern arm of Calle Real. Use the actual edges of the pedestrian lane
## and the tangent points of the two arcs at El Salvador. All work is flush,
## in the existing paving batches, with no new bodies or props.
const GRANITE := [0xb9b5ab,0xcac1b2,0xbfbbae,0xb4afa5,0xc4bfb3]
const RIM := 0x484742
const LID := 0x62615b
const SLOT := 0x23252a
const STONE_Y := .017

static func finish(c) -> void:
	var arm: Dictionary = c.arms[0]
	var spine: PackedVector2Array = arm.pts
	var last: int = arm.main
	if last < 2:
		return
	var end := spine[last]
	if end.distance_to(Vector2(-70.1,-59.6)) > .1:
		return
	var down := end.direction_to(spine[last-1])
	var first: Vector2 = end + down*7.0
	var east := _edge(c,c.corners[0].la,c.corners[0].ta,first,1.0)
	var west := _edge(c,c.corners[3].lb,c.corners[3].tb,first,-1.0)
	# Flare the setts between the chamfer and the tower. Colón meets
	# Real obliquely, so the two returns have different radii.
	var left := west[-1]
	var right := east[-1]
	for i in range(1,9):
		var t := i/8.0
		west.append(left.bezier_interpolate(left-down*3.1,Vector2(-71.84,-56.08),Vector2(-72.33,-57.25),t))
		east.append(right.bezier_interpolate(right-down*1.73,Vector2(-69.05,-54.23),Vector2(-68.08,-54.69),t))
	var mouth := PackedVector2Array()
	for i in range(west.size()-9,west.size()):
		mouth.append(west[i])
	mouth.append(Vector2(-71.73,-56.88))
	for i in range(east.size()-1,east.size()-10,-1):
		mouth.append(east[i])
	c._put(mouth,"adoquin",.012)
	_course(c,west,-1.0)
	_course(c,east,1.0)
	_threshold(c)
	# Small pieces of ironwork are interpretations. Keep them out of
	# door recesses and leave the existing Salvador fittings alone.
	_drain(c,end+down*8.46+down.orthogonal()*1.04,down)
	_drain(c,end+down*21.62-down.orthogonal()*1.03,down)
	var bend := spine[last-1]
	var way := bend.direction_to(spine[last-2])
	_drain(c,bend+way*11.74+way.orthogonal()*1.05,way)
	_inspection(c,end+down*15.3-down.orthogonal()*.24,down)
	_inspection(c,bend+way*19.5+way.orthogonal()*.18,way)
	_hatch(c,end+down*11.72+down.orthogonal()*2.13,down)
	_hatch(c,bend+way*7.16+way.orthogonal()*2.04,way)

static func _edge(c,raw: PackedVector2Array,tangent: Vector2,first: Vector2,side: float) -> PackedVector2Array:
	var line := PackedVector2Array([tangent])
	var last: int = c.arms[0].main
	for i in range(1,last):
		line.append(raw[i])
	var dir := raw[last-1].direction_to(raw[last])
	line.append(first-dir.orthogonal()*side*c.MINE)
	return line

# Cut each pair of edges at the same fractions. Even at a mitre there
# is no overlapping tile or open wedge. The narrow gaps are mortar joints.
static func _course(c,line: PackedVector2Array,side: float) -> void:
	var inner: PackedVector2Array = c._side(line,c.ROW,-side)
	for i in line.size()-1:
		var count := maxi(1,roundi(line[i].distance_to(line[i+1])/.53))
		for j in count:
			var a := j/float(count)
			var b := (j+.981)/count
			c._put(PackedVector2Array([line[i].lerp(line[i+1],a),line[i].lerp(line[i+1],b),
				inner[i].lerp(inner[i+1],b),inner[i].lerp(inner[i+1],a)]),
				GRANITE[(i+j*3)%GRANITE.size()],STONE_Y)

static func _threshold(c) -> void:
	# Return the brick to straight joints on the two side streets.
	var edge := PackedVector2Array([Vector2(-75.9,-60.92),Vector2(-72.33,-57.45),
		Vector2(-71.70,-56.96),Vector2(-64.93,-52.92)])
	c._put(PackedVector2Array([edge[0],edge[1],Vector2(-72.87,-56.39),
		Vector2(-74.37,-57.22),Vector2(-76.74,-59.60)]),"ladrillo",.038)
	c._put(PackedVector2Array([edge[3],Vector2(-66.86,-54.07),Vector2(-67.20,-53.01),
		Vector2(-65.76,-52.57),Vector2(-65.32,-52.31)]),"ladrillo",.038)
	var back: PackedVector2Array = c._side(edge,.225,1.0)
	# The two road strips overlap by the octagonal cap of the junction.
	# Follow its outermost vertex while keeping the rear joint continuous.
	edge.insert(3,edge[2].lerp(edge[3],.16))
	back.insert(3,back[2].lerp(back[3],.16))
	edge[2] = Vector2(-71.62,-57.15)
	for i in edge.size()-1:
		var count := maxi(1,roundi(edge[i].distance_to(edge[i+1])/.57))
		for k in count:
			var a := k/float(count)
			var b := (k+.985)/count
			c._put(PackedVector2Array([edge[i].lerp(edge[i+1],a),edge[i].lerp(edge[i+1],b),
				back[i].lerp(back[i+1],b),back[i].lerp(back[i+1],a)]),GRANITE[k%GRANITE.size()],.045)

static func _drain(c,p: Vector2,u: Vector2) -> void:
	c._put(c._rect(p,u,.64,.31),RIM,.009)
	for i in 7:
		c._put(c._rect(p+u*((i-3)*.08),u,.046,.233),SLOT,.019)

static func _inspection(c,p: Vector2,u: Vector2) -> void:
	c._put(c._round(p,.352,20),RIM,.009)
	c._put(c._round(p,.311,20),LID,.015)
	for i in [-1,1]:
		c._put(c._rect(p+u*i*.215,u,.039,.096),SLOT,.021)
	for i in 3:
		c._put(c._rect(p+u*((i-1)*.067),u,.028,.29),RIM,.021)

static func _hatch(c,p: Vector2,u: Vector2) -> void:
	c._put(c._rect(p,u,.65,.41),RIM,.018)
	c._put(c._rect(p,u,.59,.35),LID,.024)
	c._put(c._rect(p+u*.192,u,.046,.11),SLOT,.030)
