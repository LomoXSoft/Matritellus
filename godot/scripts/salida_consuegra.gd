extends "res://scripts/rotonda_terradas.gd"
## Western end of Juan Carlos I. Coordinates follow the two PNOA sheets,
## registered to the existing lane centres. Inherit the village's R-402 discs.
const HUB := Vector2(-1013.5,378.4)
const RADIUS := 9.55
const OUTER := 20.62
const AQUA := 0x369988
const STEEL := 0xa2a9a7
const INK := 0x1c2429
const PAINT := 0xf3f0de
const VERGE := 0xb7ac94
const LEGS := [Vector2(-997.6,347.3),Vector2(-1053.1,368.9),Vector2(-979.7,400.7)]
const FORK := Vector2(-899.4,255.3)
const ROAD := [Vector2(-858.5,242.6),Vector2(-881,248.4),Vector2(-890.2,251.5),FORK,
	Vector2(-911.5,262),Vector2(-922.2,269.4),Vector2(-938.9,282.7),Vector2(-952.5,294.1),
	Vector2(-967,307.7),Vector2(-979.8,321.8),LEGS[0]]
var points := PackedVector2Array()
var distance := PackedFloat32Array()
var splitters := []
var yields: Array[Vector2] = []
var first_tree: int
var grove := []
var olives := []

func build(world) -> void:
	W = world
	name = "SalidaConsuegra"
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	_frame(HUB,Vector2.RIGHT,MapData.height(HUB))
	# Same world-space texture, tint and scale as the map's road ribbons.
	_mats["asphalt"] = W._tmat(0x77727a,"asphalt",3.0)
	_mats["lens"] = W.rotonda_terradas.lamp
	_mats["gravel"] = W._tmat(0xc3b69e,"asphalt",0.85)
	_mats["edge"] = W._tmat(VERGE,"tierra",1.94)
	_mats["grass"] = W._tmat(0x8e955a,"tierra",1.84)
	var avenue = W.avenida_terradas
	_curve(avenue.spot(303,avenue._mid(303)))
	_pave()
	_circle()
	for i in LEGS.size():
		_approach(i)
	_town_entry()
	_planting()
	_commit()
	for m in get_children():
		if m is MeshInstance3D and m.material_override==_mats["asphalt"]:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Smooth the survey nodes, keeping the two junctions on their exact spots.
func _curve(start: Vector2) -> void:
	var line := [start]+ROAD
	for i in line.size()-1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i+1]
		var p: Vector2 = line[i-1] if i>0 else 2*a-b
		var q: Vector2 = line[i+2] if i+2<line.size() else 2*b-a
		var steps := ceili(a.distance_to(b)/2.25)
		for j in steps:
			points.append(a.cubic_interpolate(b,p,q,float(j)/steps))
	points.append(LEGS[0])
	distance.append(0)
	for i in range(1,points.size()):
		distance.append(distance[i-1]+points[i].distance_to(points[i-1]))

func _row(p: Vector2,q: Vector2,n: Vector2,m: Vector2,l: float,r: float,y: float,key) -> void:
	_lay_map(PackedVector2Array([p+n*l,q+m*l,q+m*r,p+n*r]),y,key)

func _paint(a: Vector2,b: Vector2,w: float,y := 0.091,key = PAINT) -> void:
	var n := a.direction_to(b).orthogonal()*w*0.5
	quad(_on(a+n,y),_on(b+n,y),_on(b-n,y),_on(a-n,y),key,Vector3.UP)

func _pave() -> void:
	var normal := PackedVector2Array()
	for i in points.size():
		var tangent := points[maxi(i-1,0)].direction_to(points[mini(i+1,points.size()-1)])
		normal.append(Vector2(-tangent.y,tangent.x))
		if i%6==0:
			W.sin_muebles.append(Rect2(points[i]-Vector2(9,9),Vector2(18,18)))
	# Blend into the narrow track and the straight remnant of the old road.
	var verge_rng := RandomNumberGenerator.new()
	verge_rng.seed = 419
	var branch := Vector2(-916.4,255.6)
	var tip := branch+Vector2(-41.1,9.0)
	var n0 := Vector2(-0.02,-1)
	var n1 := Vector2(-0.214,-0.977)
	_row(FORK,branch,n0,n1,-4.88,4.88,0.029,"edge")
	_row(branch,tip,n1,n1,-4.88,4.88,0.029,"edge")
	_row(FORK,branch,n0,n1,-3.76,3.76,0.042,"asphalt")
	_row(branch,tip,n1,n1,-3.76,3.76,0.042,"asphalt")
	for i in points.size()-1:
		var a := points[i]
		var b := points[i+1]
		var n := normal[i]
		var m := normal[i+1]
		var d := distance[i]
		var branch_side := a.x< -853 and a.x> -864 or a.x< -886 and a.x> -924
		_row(a,b,n,m,-6.27,4.52 if branch_side else 6.27,0.035,"edge")
		_row(a,b,n,m,-4.54,4.54,0.055,"asphalt")
		if d<distance[-1]-0.8:
			_row(a,b,n,m,-0.068,0.068,0.082,PAINT)
		for s: int in [-1,1]:
			if s==1 and branch_side:
				continue
			_row(a,b,n,m,s*3.79,s*3.93,0.083,PAINT)
			if d>17:
				# Dry grasses follow the uneven outer lip of each shoulder.
				var sa := 7.57+0.73*sin(i*0.62+s)
				var sb := 7.57+0.73*sin((i+1)*0.62+s)
				_lay_map(PackedVector2Array([a+n*s*6.22,b+m*s*6.22,b+m*s*sb,a+n*s*sa]),0.016,"grass")
				for j in 3:
					var v := a.lerp(b,verge_rng.randf())+n*s*verge_rng.randf_range(6.43,sa)
					var root := _on(v,0.011)
					for k in 4:
						var wind := Vector3(verge_rng.randf_range(-0.15,0.15),verge_rng.randf_range(0.13,0.37),verge_rng.randf_range(-0.15,0.15))
						var across := Vector3(cos(k*1.9),0,sin(k*1.9))*0.059
						var ink: int = [0x788047,0xae9e59,0x94863f][verge_rng.randi_range(0,2)]
						tri(root-across,root+across,root+wind,ink,across.cross(wind).normalized())
			if i%8==4 and d>21 and d<distance[-1]-8:
				var pos: Vector2 = a+n*(5.07*s)
				if MapData.road_edge_dist(pos)>0.42:
					_bollard(pos,a.direction_to(b)*-s)
	# A broken edge marks the turn into the old route.
	for i in range(1,12):
		var a := Vector2(-890.2,251.5).lerp(Vector2(-913.5,263.3),i/12.0)
		_paint(a+Vector2(-1.7,-3.61),a+Vector2(-2.51,-3.21),0.139)

func _bollard(p: Vector2,towards: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP,atan2(towards.x,towards.y)),_on(p,0.024))
	cbox(Vector3(0,0.437,0),Vector3(0.137,0.89,0.088),0xece9db)
	cbox(Vector3(0,0.69,0),Vector3(0.142,0.261,0.098),0x2d3034)
	cbox(Vector3(0,0.69,0.054),Vector3(0.064,0.159,0.017),0xffb837)
	for s: int in [-1,1]:
		cbox(Vector3(0,0.69+s*0.049,-0.053),Vector3(0.065,0.043,0.012),WHITE)
	home()

func _ring(r: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for j in 96:
		result.append(HUB+Vector2.from_angle(j*TAU/96)*r)
	return result

func _circle() -> void:
	W.sin_muebles.append(Rect2(HUB-Vector2(43,32),Vector2(86,64)))
	_lay_map(_ring(22.04),0.043,"edge")
	_lay_map(_ring(OUTER),0.068,"asphalt")
	for i in 96:
		var a := Vector2.from_angle(i*TAU/96)
		var b := Vector2.from_angle((i+1)*TAU/96)
		var p := HUB+a*RADIUS
		var q := HUB+b*RADIUS
		_kerb(p,q,p-a*0.34,q-b*0.34,i/2)
		quad(_on(p-a*0.34,0.216),_on(q-b*0.34,0.216),_on(HUB+b*8.15,0.216),_on(HUB+a*8.15,0.216),AQUA,Vector3.UP)
		for j in 4:
			var r := 8.15-j*2.0
			quad(_bank(a,r),_bank(b,r),_bank(b,r-2),_bank(a,r-2),"gravel",Vector3.UP)
		_paint(HUB+a*(RADIUS+0.38),HUB+b*(RADIUS+0.38),0.137)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4133
	for i in 48:
		var angle := rng.randf()*TAU
		var r := rng.randf_range(1.0,7.86)
		var root := _bank(Vector2.from_angle(angle),r)-Vector3.UP*0.03
		var h := rng.randf_range(0.13,0.47)
		for j in 13:
			var v := Vector3(cos(j*2.4),0,sin(j*2.4))
			var base := root+v*rng.randf()*h*0.36
			var across := v.cross(Vector3.UP)*h*0.13
			var top := base+(v*rng.randf()*0.72+Vector3.UP*rng.randf_range(0.46,1.1))*h
			tri(base-across,base+across,top,[0x777d39,0x939649,0xa69652][j%3],v)
	# Exact tangents shared with the six approach curves.
	for i in LEGS.size():
		var start := HUB.direction_to(LEGS[i]).angle()+0.557
		var arc := fposmod(HUB.direction_to(LEGS[(i+2)%3]).angle()-0.557-start,TAU)
		var count := ceili(arc*17)
		var line := PackedVector2Array()
		for j in count+1:
			var u := Vector2.from_angle(start+arc*j/count)
			line.append(HUB+u*21.84)
			if j:
				_paint(HUB+HUB.direction_to(line[j-1])*20.16,HUB+u*20.16,0.149)
		_rail(line)
	_lighting()

func _kerb(p: Vector2,q: Vector2,a: Vector2,b: Vector2,k: int) -> void:
	var ink := AQUA if k%2 else WHITE
	var v := _on(p.lerp(a,0.25),0.216)
	var w := _on(q.lerp(b,0.25),0.216)
	quad(v,w,_on(b,0.216),_on(a,0.216),ink,Vector3.UP)
	var out := (p-a).normalized()
	quad(v,w,_on(q,0.056),_on(p,0.056),ink,Vector3(out.x,0.35,out.y).normalized())

func _bank(u: Vector2,r: float) -> Vector3:
	return _on(HUB+u*r,0.216+0.47*(1.0-r*r/(8.15*8.15)))

func _rail(line: PackedVector2Array) -> void:
	var d := 0.0
	var post := 0
	for j in line.size()-1:
		var a := _on(line[j],0.0)
		var b := _on(line[j+1],0.0)
		bar(a+Vector3.UP*0.61,b+Vector3.UP*0.61,0.08,0.275,0x838888)
		for h: float in [0.51,0.71]:
			bar(a+Vector3.UP*h,b+Vector3.UP*h,0.156,0.085,0xc0c4c1)
		var span := a.distance_to(b)
		var heading := atan2(b.x-a.x,b.z-a.z)
		solid((a+b)*0.5+Vector3.UP*0.402,Vector3(0.165,0.82,span+0.02),heading)
		while d<span:
			var at := a.lerp(b,d/span)
			cbox(at+Vector3.UP*0.315,Vector3(0.108,0.704,0.108),0x777e80)
			if post%3==0:
				cbox(at+Vector3.UP*0.8,Vector3(0.114,0.112,0.114),0xe7861c)
			d += 3.35
			post += 1
		d -= span

func _lighting() -> void:
	var base := _on(HUB,0.64)
	drum(base,0.54,0.49,0.21,0xc9c3b4,12)
	drum(base,0.153,0.066,12.25,STEEL,12)
	solid(base+Vector3.UP*6,Vector3(0.32,12.0,0.32))
	for i in 4:
		var arm := Basis(Vector3.UP,0.33+i*PI/2)
		bar(base+Vector3.UP*12.06,base+arm*Vector3(0,12.41,1.59),0.074,0.07,STEEL)
		_head(arm,base+arm*Vector3(0,12.41,1.66))
	W.lamp_spots.append(transform*(base+Vector3.UP*12.21))
	for i in range(points.size()-1,points.size()-42,-16):
		var dir := points[i].direction_to(points[i-1])
		var across := Vector2(-dir.y,dir.x)
		var pole := _on(points[i]+across*6.02,0.0)
		drum(pole,0.105,0.064,8.35,STEEL,9)
		solid(pole+Vector3.UP*4,Vector3(0.19,8,0.19))
		var arm := Basis(Vector3.UP,atan2(-across.x,-across.y))
		var prev := pole+Vector3.UP*8.35
		for j in range(1,8):
			var angle := j*PI/14
			var end := pole+arm*Vector3(0,8.35+1.94*sin(angle),1.94*(1-cos(angle)))
			bar(prev,end,0.087,0.087,STEEL)
			prev = end
		_head(arm,prev)
		W.lamp_spots.append(transform*(prev-Vector3.UP*0.15))

func _head(arm: Basis,at: Vector3) -> void:
	_xf = Transform3D(arm,at)
	cbox(Vector3.ZERO,Vector3(0.37,0.133,0.773),0x696e73)
	cbox(Vector3.DOWN*0.066,Vector3(0.331,0.052,0.695),"lens")
	heads.append(transform*(_xf*(Vector3.DOWN*0.15)))
	home()

func _approach(i: int) -> void:
	var leg: Vector2 = LEGS[i]
	var u := HUB.direction_to(leg)
	var n := Vector2(-u.y,u.x)
	var width := 4.54 if i==0 else 5.02
	var flare := 8.13 if i==0 else 10.36
	# The paired slip roads are not symmetric about their common node.
	var offset: float = [-0.54,-1.73,1.51][i]
	var next: Vector2 = [points[-2],Vector2(-1073.5,360.8),Vector2(-914.5,432.8)][i]
	var outward := leg.direction_to(next)
	var end := leg if i==0 else leg+outward*8.0
	var cross_end := Vector2(-outward.y,outward.x)
	var y := 0.063 if i==0 else 0.052
	var road := PackedVector2Array()
	for side: int in [-1,1]:
		# The white line and road edge follow the same curve. Start
		# tangent to the road and finish tangent to the circle.
		var margin := 0.68 if i==0 else 0.53
		var stripe := PackedVector2Array()
		for j in 17:
			var t := j/16.0
			for draw_line: bool in [true,false]:
				var w := width-(margin if draw_line else 0.0)
				var radial := Vector2.from_angle(u.angle()+side*0.557)
				var tangent := Vector2(-radial.y,radial.x)*-side
				var radius := 20.16 if draw_line else OUTER
				var start := leg+cross_end*w*side
				var rim := HUB+radial*radius
				# Carry the asymmetric fork out to the road edge, leaving space
				# for the give-way triangle on the narrower inbound approach.
				var widening := n*(0.78*offset+side*(0.66 if i==0 else 1.63))
				var point := start.bezier_interpolate(start-outward*7.7,rim+tangent*5.2,rim,t)+widening*13.8*t*t*(1-t)*(1-t)
				if draw_line:
					stripe.append(point)
				elif side<0:
					road.append(point)
				else:
					road.insert(0,point)
		var rail := PackedVector2Array()
		for j in stripe.size():
			var tangent := stripe[maxi(0,j-1)].direction_to(stripe[mini(j+1,16)])
			rail.append(stripe[j]+tangent.orthogonal()*side*1.68)
		rail[16] = HUB+HUB.direction_to(stripe[16])*21.84
		# Gravel hard shoulder follows each curve and covers the generic pavement below.
		for j in 16:
			var a := rail[j]+stripe[j].direction_to(rail[j])*0.74
			var b := rail[j+1]+stripe[j+1].direction_to(rail[j+1])*0.74
			_lay_map(PackedVector2Array([stripe[j],stripe[j+1],b,a]),0.031,"edge")
		if i!=0:
			rail.insert(0,end+cross_end*(width+1.15)*side)
			_row(leg,end,cross_end,cross_end,side*(width-0.1),side*(width+1.9),0.033,"edge")
		else:
			for j in range(points.size()-2,points.size()-15,-1):
				var normal := points[j].direction_to(points[j+1]).orthogonal()
				rail.insert(0,points[j]+normal*5.54*side)
		_rail(rail)
		for j in 16:
			_paint(stripe[j],stripe[j+1],0.157,0.094)
		if i!=0:
			_paint(stripe[0],end+cross_end*(width-margin)*side,0.157)
	if i!=0:
		_row(leg,end,cross_end,cross_end,-width,width,y,"asphalt")
	_lay_map(road,y,"asphalt")
	var tip := leg-u*3.03
	var foot := HUB+u*20.65+n*offset
	var half := 1.81 if i==0 else 3.26
	var left := foot-n*half
	var right := foot+n*half
	var tri_pts := PackedVector2Array([left,right,tip])
	splitters.append(tri_pts)
	_splitter(i,foot,tip,n,half)
	# Hatching narrows to the two-way road. Keep each yield line on
	# the inbound half, alongside its own splitter.
	_paint(tip,end,0.158)
	for j in 5:
		var pos := foot-n*(half+0.43+j*0.828)
		_paint(pos-n*0.26,pos+n*0.26,0.324,0.106)
	var triangle := foot+u*5.31-n*(half+1.24)
	var tri_paint := [triangle-u*1.12,triangle+u*0.95+n*0.67,triangle+u*0.95-n*0.67]
	for j in 3:
		_paint(tri_paint[j],tri_paint[(j+1)%3],0.146,0.112)
	_disc(u*8.46,atan2(u.x,u.y))
	_yield_sign(foot+u*2.7-n*(flare+0.79),u)
	_round_sign(foot+u*2.35-n*(flare+2.32),-u,"no")

func _splitter(i: int,foot: Vector2,tip: Vector2,n: Vector2,half: float) -> void:
	var axis := foot.direction_to(tip)
	var start := foot.lerp(tip,0.065)
	var nose := foot.lerp(tip,0.39 if i==0 else 0.79)
	var breadth := half-0.64
	var pad := PackedVector2Array([start-n*(breadth-0.26),start+n*(breadth-0.26),
		start+n*breadth+axis*0.32,nose+n*0.17,nose+axis*0.18,nose-n*0.17,start-n*breadth+axis*0.32])
	var mid := start.lerp(nose,0.21)
	var core := PackedVector2Array()
	for v in pad:
		core.append(v.lerp(mid,0.24))
	_lay_map(core,0.216,AQUA)
	for j in pad.size():
		var a := pad[j]
		var b := pad[(j+1)%pad.size()]
		var count := ceili(a.distance_to(b)/1.07)
		for k in count:
			var p := a.lerp(b,k/float(count))
			var q := a.lerp(b,(k+1)/float(count))
			_kerb(p,q,p.lerp(mid,0.24),q.lerp(mid,0.24),k+j)
	var outline: PackedVector2Array = splitters[i]
	for j in 3:
		_paint(outline[j],outline[(j+1)%3],0.136,0.101)
	# Slanted white hatching over the same asphalt as the ring.
	for j in (4 if i==0 else 2):
		var t := (0.46+j*0.135) if i==0 else (0.813+j*0.092)
		var d := 0.049 if i==0 else 0.031
		var p := outline[0]+n*0.26
		var q := outline[1]-n*0.26
		_lay_map(PackedVector2Array([p.lerp(tip,t),q.lerp(tip,t+d),q.lerp(tip,t+d*2),p.lerp(tip,t+d)]),0.103,PAINT)
	_direction(i,start+axis*0.65,(-axis+n*0.47).normalized())
	_round_sign(nose-axis*0.78,axis,"right")

func _post(p: Vector2,view: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3.UP,atan2(view.x,view.y)),_on(p,0.02))

func _round_sign(p: Vector2,view: Vector2,kind: String) -> void:
	_post(p,view)
	var y := 1.94 if kind=="right" else 2.19
	solid(_xf.origin+Vector3.UP*y*0.5,Vector3(0.115,y,0.115))
	drum(Vector3.ZERO,0.052,0.044,y+0.12,STEEL,8)
	slab(oval(0,y,0.441,0.441,36),0.083,0.044,WHITE)
	slab(oval(0,y,0.417,0.417,36),0.09,0,0x1957b8 if kind=="right" else 0xc52c24)
	match kind:
		"right":
			var arrow := PackedVector2Array()
			for v: Vector2 in [Vector2(-0.31,-0.06),Vector2(0.05,-0.06),Vector2(0.05,-0.18),Vector2(0.326,0),Vector2(0.05,0.18),Vector2(0.05,0.06),Vector2(-0.31,0.06)]:
				arrow.append(Vector2(0,y)+v.rotated(-PI/4))
			slab(arrow,0.102,0,WHITE)
		"no":
			cbox(Vector3(0,y,0.097),Vector3(0.691,0.145,0.012),WHITE)
		"40":
			slab(oval(0,y,0.321,0.321,36),0.099,0,WHITE)
			_caption("40",0,y,0.479,0.43,INK)
	_xf = _xf.rotated_local(Vector3.UP,PI)
	slab(oval(0,y,0.44,0.44,36),-0.037,0,STEEL)
	home()

func _caption(words: String,x: float,y: float,w: float,h: float,ink: int) -> void:
	var font := _letra()
	var pixels := font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,88).x
	var label := _sign(words,Vector3(x,y,0.152),88,ink,minf(h/88,w/pixels),false,font)
	label.visibility_range_end = 72.0

func _arrow_board(y: float,h: float) -> void:
	for j in 3:
		var inset := j*0.047
		var x := -1.96+inset
		var top := y+h-inset
		var bottom := y+inset
		var outline := PackedVector2Array([Vector2(x,bottom),Vector2(1.52-inset,bottom),Vector2(1.96-inset*1.41,y+h*0.5),Vector2(1.52-inset,top),Vector2(x,top)])
		if j==0:
			slab(outline,0.092,0.052,STEEL)
			_xf = _xf.rotated_local(Vector3.UP,PI)
			for k in outline.size():
				outline[k].x *= -1
			slab(outline,-0.038,0,0x818585)
			_xf = _xf.rotated_local(Vector3.UP,PI)
			for f: float in [0.19,0.81]:
				cbox(Vector3(-0.18,y+f*h,0.031),Vector3(3.38,0.037,0.034),STEEL)
		else:
			slab(outline,0.093+j*0.009,0,INK if j==1 else 0xfaf8ef)

func _badge(words: String,x: float,y: float,w: float,colour: int) -> void:
	cbox(Vector3(x,y,0.126),Vector3(w+0.04,0.305,0.009),WHITE)
	cbox(Vector3(x,y,0.137),Vector3(w,0.267,0.009),colour)
	_caption(words,x,y,w-0.055,0.245,WHITE)

func _direction(i: int,p: Vector2,view: Vector2) -> void:
	_post(p,view)
	var height := 1.93 if i==0 else 3.11
	for side: int in [-1,1]:
		var at := Vector3(side*(0.62 if i==0 else 0.92),height*0.5,0)
		cbox(at,Vector3(0.092,height,0.08),STEEL)
		solid(_xf*at,Vector3(0.096,height,0.096))
	_arrow_board(1.38,0.65)
	if i==0:
		slab(oval(-1.658,1.706,0.105,0.105,20),0.119,0,STEEL)
		slab(oval(-1.658,1.706,0.079,0.079,20),0.124,0,WHITE)
		slab(oval(-1.658,1.706,0.041,0.041,16),0.131,0,INK)
		_caption("MADRIDEJOS",-0.368,1.706,2.151,0.343,INK)
	else:
		_caption("CONSUEGRA" if i==1 else "CAMUÑAS",-0.58,1.706,2.38,0.343,INK)
	_caption(["0,5","4,3","9"][i],1.22,1.706,0.548,0.337,INK)
	if i>0:
		_arrow_board(2.07,1.179)
		_badge("CM-4133",-0.21,2.999,1.114,0x147456)
		cbox(Vector3(-0.207,2.5,0.118),Vector3(3.284,0.662,0.01),0x144e9d)
		if i==1:
			_badge("CM-42",-1.307,2.505,0.932,0x144e9d)
		else:
			_badge("E-5",-1.472,2.505,0.587,0x147456)
			_badge("A-4",-0.835,2.505,0.562,0x144e9d)
		var x := -0.236 if i==1 else 0.029
		_caption("Toledo" if i==1 else "Madrid",x,2.654,0.955,0.294,WHITE)
		_caption("Tomelloso" if i==1 else "Córdoba",x+(0.236 if i==1 else 0.129),2.353,1.48,0.294,WHITE)
		_caption("2,2" if i==1 else "3",1.14,2.654,0.486,0.299,WHITE)
	home()

func _town_entry() -> void:
	var dir := points[-1].direction_to(points[-2])
	var right := Vector2(-dir.y,dir.x)
	var p := points[-1]+right*6.86
	_post(p,-dir)
	cbox(Vector3(0,2.39,0),Vector3(0.422,4.78,0.205),0xad492c)
	solid(_xf*Vector3(0,2.39,0),Vector3(0.42,4.78,0.23),_xf.basis.get_euler().y)
	cbox(Vector3(0.637,3.349,0.046),Vector3(1.55,2.05,0.127),0x823827)
	_caption("MADRIDEJOS",0.637,2.571,1.34,0.178,WHITE)
	# Miniature courtyard, cypress, saffron and the inset doorway of the poster.
	cbox(Vector3(0.637,3.563,0.115),Vector3(1.49,1.507,0.009),0xe2a276)
	cbox(Vector3(0.637,4.135,0.12),Vector3(1.49,0.36,0.006),0x5479ad)
	cbox(Vector3(0.637,3.732,0.123),Vector3(1.49,0.59,0.005),0xd57245)
	for s: int in [-1,1]:
		var x := 0.637+s*0.743
		var b := x-s*0.449
		slab(PackedVector2Array([Vector2(x,2.835),Vector2(b,3.441),Vector2(b,3.955),Vector2(x,4.312)]),0.129,0,0xb85a35)
		for j in 3:
			cbox(Vector3(x-s*(0.092+j*0.145),3.939-j*0.097,0.134),Vector3(0.078,0.149,0.007),0x682f29)
	for j in 3:
		cbox(Vector3(0.41+j*0.21,3.57,0.131),Vector3(0.119,0.29,0.005),0x642e24)
	slab(oval(0.714,3.631,0.086,0.479,12),0.143,0,0x3c5635)
	slab(oval(0.242,3.001,0.311,0.085,12),0.144,0,0xf6c868)
	slab(oval(0.242,3.052,0.233,0.081,12),0.148,0,0xae2827)
	cbox(Vector3(1.075,3.026,0.142),Vector3(0.356,0.396,0.012),WHITE)
	slab(oval(1.075,2.93,0.086,0.147,12),0.152,0,0xad492c)
	home()
	var travel := points[-13].direction_to(points[-15])
	_round_sign(points[-14]-travel.orthogonal()*5.96,-travel,"40")
	for j in [-18,-29,-40]:
		var tangent := points[j].direction_to(points[j-1])
		var across := Vector2(-tangent.y,tangent.x)
		_post(points[j]-across*6.31,tangent)
		for s: int in [-1,1]:
			var at := Vector3(s*0.65,0.77,0)
			cbox(at,Vector3(0.076,1.54,0.076),STEEL)
			solid(_xf*at,Vector3(0.09,1.54,0.09))
		cbox(Vector3(0,1.53,0),Vector3(2.26,0.556,0.107),INK)
		for s: int in [-1,1]:
			for k in 4:
				var x := k*0.544-0.815
				for dy: int in [-1,1]:
					bar(Vector3(x+0.122*s,1.53,0.063),Vector3(x-0.125*s,1.53+dy*0.224,0.063),0.018,0.137,WHITE)
			_xf = _xf.rotated_local(Vector3.UP,PI)
		home()

func _yield_sign(at: Vector2,u: Vector2) -> void:
	yields.append(at)
	var pos := _on(at,0.02)
	solid(pos+Vector3.UP,Vector3(0.118,2.0,0.118))
	_xf = Transform3D(Basis(Vector3.UP,atan2(u.x,u.y)),pos)
	drum(Vector3.ZERO,0.047,0.04,2.31,0x90999a,8)
	var outline := PackedVector2Array([Vector2(-0.619,2.55),Vector2(0.619,2.55),Vector2(0,1.479)])
	slab(outline,0.084,0.042,0xca3026)
	var centre := Vector2(0,2.193)
	for i in 3:
		outline[i] = outline[i].lerp(centre,0.306)
	slab(outline,0.09,0,WHITE)
	_xf = _xf.rotated_local(Vector3.UP,PI)
	slab(PackedVector2Array([Vector2(-0.62,2.55),Vector2(0.62,2.55),Vector2(0,1.478)]),-0.041,0,0x949997)
	home()

func _planting() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40054
	# Two noticeably different rows in the PNOA image. First the row
	# north of the old alignment, then the wedge below it at the fork.
	for i in 22:
		var p := Vector2(-869,233).lerp(Vector2(-1008,263),i/21.0)
		p.y += rng.randf_range(-1.14,1.14)
		if MapData.road_edge_dist(p)>1.65:
			grove.append([p.x,p.y,0,rng.randf_range(1.37,1.79),rng.randf()*TAU])
	var patch := PackedVector2Array([Vector2(-929,268),Vector2(-977,279),Vector2(-995,301),Vector2(-975,297)])
	_lay_map(patch,0.008,"grass")
	for i in 11:
		for j in 4:
			var p := Vector2(-927-6.46*i+rng.randf_range(-1.2,1.2),268+i*1.52+j*5.27+rng.randf_range(-0.8,0.8))
			if p.y<303 and Geometry2D.is_point_in_polygon(p,patch) and MapData.road_edge_dist(p)>2.17:
				grove.append([p.x,p.y,3 if i%4==0 else 0,rng.randf_range(0.96,1.32),rng.randf()*TAU])
	grove.append([-874.2,254.62,0,1.61,1.91])
	# Existing olive trees south of the first bend are left as they are.
	var field := PackedVector2Array([Vector2(-1057,280),Vector2(-999,273),Vector2(-1003,311),Vector2(-991,321),Vector2(-1017,353),Vector2(-1055,344)])
	for i in 11:
		for j in 13:
			var p := Vector2(-1058+i*6.75+j*0.81,274+j*6.14-i*0.93)
			if Geometry2D.is_point_in_polygon(p,field) and MapData.road_edge_dist(p)>4.8:
				olives.append([p.x,p.y,1,rng.randf_range(0.56,0.89),rng.randf()*TAU,true])
	first_tree = W.tree_info.size()
	W.add_trees(grove+olives)
