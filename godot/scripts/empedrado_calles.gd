extends RefCounted
## Streets with a central granite lane. The paving is purely visual:
## no new bodies, heights, traffic rules or changes to the navigation graph.
const Stone = preload("res://scripts/real_peatonal.gd")

static func pedestrian(c) -> void:
	for k in [1,2,3]:
		var arm: Dictionary = c.arms[k]
		var n: int = arm.main
		var prev: Dictionary = c.corners[k-1]
		var next: Dictionary = c.corners[k]
		var right_edge := PackedVector2Array([next.ta])
		var left_edge := PackedVector2Array([prev.tb])
		right_edge.append_array(next.la.slice(1,n+1))
		left_edge.append_array(prev.lb.slice(1,n+1))
		if k == 2:
			# The separate paving at Teniente Infante takes over at NORTH
			# and follows the ramp from there to the kiosk.
			for line in [right_edge,left_edge]:
				var last: Vector2 = line[-1]
				var d: Vector2 = line[-2].direction_to(last)
				if d.y > .9:
					line[-1] += d*((c.Entrada.NORTH-last.y)/d.y)
		else:
			# Square off the octagonal asphalt caps at both ends of Salvador.
			var along: Vector2 = arm.pts[n-1].direction_to(arm.pts[n])
			var end: Vector2 = arm.pts[n]-along*1.95
			right_edge[-1] = end-along.orthogonal()*c.MINE
			left_edge[-1] = end+along.orthogonal()*c.MINE
			c._put(c._rect(end-along*.98,along,2.0,c.MINE*2),"adoquin",.011)
			for sign in [-1,1]:
				var mid: Vector2 = end-along*.6+along.orthogonal()*(c.MINE+.49)*sign
				c._put(c._rect(mid,along,1.2,1.0),"ladrillo",.013)
			_sill(c,end,along,c.MINE+.98)
		Stone._course(c,left_edge,-1.0)
		if k == 1:
			_salvador(c,right_edge)
		else:
			Stone._course(c,right_edge,1.0)
	# Keep the existing iron at both ends of Real and at the crossing.
	for pair in [[780,781],[781,782],[783,784],[455,456],[452,210],[210,1085]]:
		var p: Vector2 = MapData.nodes[pair[0]]
		var q: Vector2 = MapData.nodes[pair[1]]
		var dir := p.direction_to(q)
		Stone._drain(c,p.lerp(q,.47)+dir.orthogonal()*1.03,dir)
		if p.distance_to(q)>22.0:
			Stone._inspection(c,p.lerp(q,.71)-dir.orthogonal()*.22,dir)

static func _sill(c,end: Vector2,along: Vector2,half: float) -> void:
	var across := along.orthogonal()
	var count := maxi(2,roundi(half*2/.54))
	var pitch := half*2/count
	for i in count:
		var centre := end+across*((i+.5)*pitch-half)
		c._put(c._rect(centre,across,pitch-.009,.19),Stone.GRANITE[i%Stone.GRANITE.size()],Stone.STONE_Y)

# Return from the Salvador into Cervantes on each side of the junction.
# Start and finish on the actual two offset lines, not the road axis.
static func _turn(a: Vector2,b: Vector2,d: Vector2,e: Vector2) -> PackedVector2Array:
	var meet: Vector2 = Geometry2D.line_intersects_line(a,b-a,d,e-d)
	var p := meet+meet.direction_to(a)*1.24
	var q := meet+meet.direction_to(e)*1.24
	var arc := PackedVector2Array()
	for j in 9:
		var t := j/8.0
		arc.append(p.lerp(meet,t).lerp(meet.lerp(q,t),t))
	return arc

static func _edges(c,r: Dictionary) -> Array:
	var spine := PackedVector2Array()
	var half := []
	for id in r.p:
		spine.append(MapData.nodes[id])
		half.append(clampf(MapData.clr[id]-1.5,1.5,2.1))
	return [c._side(spine,half,1.0),c._side(spine,half,-1.0)]

static func _salvador(c,line: PackedVector2Array) -> void:
	for r in MapData.roads:
		if int(r.get("paved",0))!=3 or r.p[-1]!=210:
			continue
		var corner: Vector2 = MapData.nodes[210]
		var k := 1
		while k < line.size()-1 and line[k].distance_to(corner)>2.0:
			k += 1
		if k==line.size()-1:
			break
		var sides := _edges(c,r)
		var east: PackedVector2Array = sides[0]
		var west: PackedVector2Array = sides[1]
		var a := _turn(line[k-1],line[k],west[-1],west[-2])
		var b := _turn(line[k+1],line[k],east[-1],east[-2])
		var fill := a.duplicate()
		fill.append(west[-2])
		fill.append(east[-2])
		var back := b.duplicate()
		back.reverse()
		fill.append_array(back)
		fill.append(corner)
		c._put(fill,"adoquin",.014)
		var left := line.slice(0,k)
		left.append_array(a)
		var right := line.slice(k+1)
		right.reverse()
		right.append_array(b)
		left.append(west[-2])
		right.append(east[-2])
		Stone._course(c,left,1.0)
		Stone._course(c,right,-1.0)
		return
	Stone._course(c,line,1.0)

# Batch each motor street separately so looking down Real never requires
# drawing the paving at the convent, half a kilometre away.
static func roads(c) -> void:
	for r in MapData.roads:
		if int(r.get("paved",0))!=3 or r.p[0] not in [2289,3215]:
			continue
		var sides := _edges(c,r)
		var a: PackedVector2Array = sides[0]
		var b: PackedVector2Array = sides[1]
		var p: Vector2 = MapData.nodes[r.p[0]]
		var u: Vector2 = p.direction_to(MapData.nodes[r.p[1]])
		if r.p[-1]==210:
			a.resize(a.size()-1)
			b.resize(b.size()-1)
			# A gap between the church railings and the turn onto the
			# chequered pavement. Follow the outside of the existing fence.
			c._put(PackedVector2Array([Vector2(4.48,68.33),Vector2(14.03,69.86),
				Vector2(12.66,78.93),Vector2(20.64,79.48),Vector2(26.72,78.43),
				Vector2(26.74,78.98),Vector2(13.45,81.54),Vector2(10.28,82.01),
				Vector2(8.80,82.29),Vector2(7.81,80.10),Vector2(8.42,79.65)]),"ladrillo",.036)
			c._put(PackedVector2Array([Vector2(-28.9,15.43),Vector2(-26.1,15.93),
				Vector2(-26.5,18.55),Vector2(-29.58,18.49)]),"ladrillo",.018)
		elif r.p[0]==2289:
			# Straight returns at the two side streets of Las Monjas.
			# The paint is at +.02, above the brick.
			c._put(PackedVector2Array([Vector2(-495.65,-27.09),Vector2(-493.74,-26.44),
				Vector2(-492.43,-34.17),Vector2(-494.0,-34.53)]),"ladrillo",.013)
			c._put(PackedVector2Array([Vector2(-521.69,37.27),Vector2(-519.48,37.12),
				Vector2(-516.0,31.28),Vector2(-519.58,32.62)]),"ladrillo",.013)
			var q: Vector2 = MapData.nodes[r.p[-1]]
			var v: Vector2 = MapData.nodes[r.p[-2]].direction_to(q)
			_sill(c,q-v*.10,v,q.distance_to(a[-1])+.18)
		_sill(c,p+u*.10,u,p.distance_to(a[0])+.18)
		Stone._course(c,a,1.0)
		Stone._course(c,b,-1.0)
		c._commit()
