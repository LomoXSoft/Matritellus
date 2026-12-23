extends RefCounted
## Exit from Vista Alegre onto the old Madrid–Cádiz road. November 2024
## panorama and PNOA. Distances measured from the junction in metres.
const O := Vector2(809.7,691.8)
const WEST := Vector2(-17.2,-1.1)
const NORTH := Vector2(8.2,-45.8)
const LINE := 6.32
const PAINT := 0xe7e2d7
const CONCRETE := 0xded7c6
const STEEL := 0x92999b
const FIRST := 300
const MOUTH := 296
const Tex := preload("res://scripts/texturas.gd")

# s towards the houses, d positive on the grove side.
static func street(s: float,d: float) -> Vector2:
	var u := WEST.normalized()
	if s<=WEST.length():
		return O+u*s-u.orthogonal()*d
	var dir := Vector2(-22.1,-2.7).normalized()
	return O+WEST+dir*(s-WEST.length())-dir.orthogonal()*d

# s along the main road, d positive towards the trees.
static func road(s: float,d: float) -> Vector2:
	var u := NORTH.normalized()
	return O+u*s+u.orthogonal()*d

static func replaces(p: Vector2) -> bool:
	var rel := p-O
	var u := NORTH.normalized()
	var along := rel.dot(u)
	return along>-2.0 and along<65.0 and absf(rel.dot(u.orthogonal()))<8.0

static func plan() -> Dictionary:
	var grove := []
	# Deciduous trees against the side street, then two irregular ranks
	# of pines behind the rail. Leave the field open at the back.
	for row in [[8.9,13.7,0,1.13],[9.1,19.5,0,1.28],[9.8,25.9,0,1.07],[10.5,31.8,0,1.18],
			[13,11,0,1.14],[13.2,16.3,0,1.22],[12.6,22,0,1.35],[13.5,27.8,0,1.28],
			[13,33.8,0,1.22],[13.6,39.6,0,1.16],[17.7,13.8,0,1.27],[18.6,19.5,0,1.38],
			[19.3,25.9,0,1.31],[18.4,32.1,0,1.36],[20,38.1,0,1.28],[21.5,44,0,1.26],
			[24,11.9,3,0.93],[30.4,12.7,3,1.05],[37.8,12,3,1.09],[45,12.1,3,0.96],
			[51.7,12.9,3,1.05],[58.9,12.3,3,0.96],[63.2,18.3,3,1.02],[55.2,19.7,3,1.13],
			[47.7,18.4,3,1.12],[40,20,3,1.08],[32.5,19.2,3,0.93],[25.4,18,3,1.06],
			[26.7,31,0,1.31],[28.2,39,0,1.1],[33.5,27,0,1.29],[39,32,0,1.14],
			[44.5,26,0,1.36],[52,27.6,0,1.19],[61,26.8,0,1.28]]:
		var p := road(row[0],row[1])
		grove.append([p.x,p.y,row[2],row[3],float(row[0])*1.9])
	var side := NORTH.normalized().orthogonal()
	var lamps := [[street(7.85,-4.86),-WEST.normalized().orthogonal()],
		[road(28,-6.8),side],[road(54,6.84),-side]]
	var signs := [[street(10.3,4.99),-WEST.normalized(),"no"],
		[street(9.78,-4.95),WEST.normalized(),"stop"]]
	return {"id":"vista_alegre","o":O,"u":Vector2.RIGHT,"base":MapData.height(O),
		"len":68.0,"h":8.0,"grove":grove,"fit_trees":fit_trees,"lamps":lamps,"signs":signs,
		"cleared":PackedVector2Array([street(6,-6),street(36,-6),street(39,7),
			road(21,46),road(66,30),road(66,-9),road(0,-9)])}

static func fit_trees(world,first: int,grove: Array) -> void:
	for i in grove.size():
		var row: Array = grove[i]
		var tree: Dictionary = world.tree_info[first+i]
		var leaves: Transform3D = tree.xf_l
		var sway := sin(row[4])
		var pine: bool = row[2]==3
		leaves.basis = leaves.basis.scaled_local(Vector3(0.94,1.44+0.18*sway,0.95))
		leaves.origin.y += (0.25 if pine else 0.63)+0.29*sway
		tree.xf_l = leaves
		tree.lm.set_instance_transform(tree.leaf_i,leaves)

static func draw(h) -> void:
	var tiles := ShaderMaterial.new()
	tiles.shader = Shader.new()
	tiles.shader.code = preload("res://scripts/puente.gd").TILES
	h._mats["va_tiles"] = tiles
	h._tools["va_tiles"] = h.Acc.new()
	h._mats["va_dirt"] = h.W._tmat(0xa69270,"tierra",3.1)
	h._tools["va_dirt"] = h.Acc.new()
	h._mats["va_gravel"] = Tex.mat("granular_concrete",Color(0.89,0.78,0.63),false)
	h._tools["va_gravel"] = h.Acc.new()
	# Narrow gravel verge and a broken edge under the trees.
	h._ugena_floor(PackedVector2Array([road(4,5.55),road(63,5.55),road(65,7.48),
		road(60,8.35),road(43,8.05),road(25,8.86),road(12,8.28),road(5,9.63)]),"va_gravel",-0.037)
	h._ugena_floor(PackedVector2Array([road(1,-5.54),road(64,-5.54),road(63,-8.7),
		road(42,-8.36),road(26,-9.41),road(2,-8.42)]),"va_gravel",-0.037)
	h._ugena_floor(PackedVector2Array([road(8,8),road(59,7.75),road(64,15),
		road(57,23),road(45,28),road(34,24),road(24,34),road(20,43),
		street(38,5.37),street(17,5.36),street(10,5.35)]),"va_dirt",-0.031)
	h._mats["va_grass"] = h.W._tmat(0x92934c,"grass",3.9)
	h._tools["va_grass"] = h.Acc.new()
	h._mats["va_needles"] = h.W._tmat(0x866846,"tierra",3.6)
	h._tools["va_needles"] = h.Acc.new()
	h._ugena_floor(PackedVector2Array([road(12,9.3),road(26,9.8),road(34,9.24),
		road(52,10.6),road(63,9.45),road(66,20),road(56,28),road(47,25),road(37,34),
		road(27,31),road(22,42),street(36,6.1),street(29,6.8),street(19,5.64),
		street(12,6.3)]),"va_grass",-0.014)
	for row in h.def.grove:
		var bed := PackedVector2Array()
		for j in 10:
			var r := 1.28+0.29*sin(2.33*j+row[0])
			bed.append(Vector2(row[0],row[1])+Vector2.from_angle(j*TAU/10)*r)
		h._ugena_floor(bed,"va_needles",-0.006)
	for side in [-1,1]:
		_walk(h,side)
	_markings(h)
	_rail(h,9.3,57.3,8.32,16,true)
	_rail(h,2.1,25.1,-7.41,10,false)
	_rail(h,31.0,58.6,-7.41,12,false)
	h._xf = Transform3D.IDENTITY

static func _walk(h,side: int) -> void:
	# The asphalt narrows beyond the bend. The paving follows that
	# taper, not a straight overlay through the adjoining buildings.
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var curb := PackedVector2Array()
	var start := 6.34 if side<0 else 5.26
	for s: float in [start,8.25,12.0,17.2,20.0,24.0,28.0,32.0,35.0]:
		var edge := 3.75-maxf(0.0,s-WEST.length())*1.25/22.26
		var d := edge+0.045
		if s==start:
			d += 0.98
		inner.append(street(s,side*d))
		curb.append(street(s,side*(d+0.16)))
		outer.append(street(s,side*5.36))
	outer.reverse()
	h._ugena_floor(curb+outer,"va_tiles",-0.016)
	curb.reverse()
	h._ugena_floor(inner+curb,CONCRETE,-0.009)

# Stencilled letters and turn arrows in the road plane. Viewed by
# outbound traffic, right is south and the top of a letter faces east.
static func _paint(h,shape: Array) -> void:
	var poly := PackedVector2Array()
	for p in shape:
		poly.append(street(p.y,-p.x))
	h._ugena_floor(poly,PAINT,0.021)

static func _stripe(h,x: float,s: float,w: float,depth: float) -> void:
	_paint(h,[Vector2(x,s),Vector2(x+w,s),Vector2(x+w,s+depth),Vector2(x,s+depth)])

static func _markings(h) -> void:
	_stripe(h,-3.55,LINE,7.1,0.38)
	# S, T, O, P. Use non-overlapping strokes so the relief can split them.
	for i in 4:
		var x := -2.05+i*1.08
		var y := 8.31
		_stripe(h,x,y,0.88,0.21)
		if i==1:
			_stripe(h,x+0.34,y+0.21,0.20,1.70)
			continue
		_stripe(h,x,y+0.21,0.19,0.64)
		if i!=2:
			_stripe(h,x,y+0.85,0.88,0.21)
		if i!=0:
			_stripe(h,x+0.69,y+0.21,0.19,0.64)
		if i!=3:
			_stripe(h,x,y+1.70,0.88,0.21)
			_stripe(h,x+0.69,y+1.06,0.19,0.64)
		if i==2:
			for dx in [0.0,0.69]:
				_stripe(h,x+dx,y+0.85,0.19,0.21)
		if i>1:
			_stripe(h,x,y+1.06,0.19,0.85 if i==3 else 0.64)
	_stripe(h,-0.11,12.36,0.22,2.56)
	_stripe(h,-1.23,12.12,2.46,0.24)
	for side in [-1,1]:
		_paint(h,[Vector2(1.23*side,11.56),Vector2(2.07*side,12.24),Vector2(1.23*side,12.92)])

# White concrete bollards linked by a single tube on the grove side,
# galvanised crash barrier on the field side. Both follow the road grade.
static func _rail(h,start: float,end: float,d: float,n: int,stone: bool) -> void:
	var a := road(start,d)
	var u := NORTH.normalized()
	h._yard_frame(a,u)
	var frame: Transform3D = h._xf
	var body := StaticBody3D.new()
	body.transform = frame
	h.add_child(body)
	var pitch := (end-start)/n
	for i in n+1:
		var x := pitch*i
		var y: float = MapData.height(a+u*x)-h.base
		h._xf = frame
		if stone:
			var bottom := [Vector3(x-0.21,y-0.2,-0.17),Vector3(x+0.21,y-0.2,-0.17),
				Vector3(x+0.21,y-0.2,0.17),Vector3(x-0.21,y-0.2,0.17)]
			var top := [Vector3(x-0.33,y+0.63,-0.24),Vector3(x+0.33,y+0.63,-0.24),
				Vector3(x+0.33,y+0.63,0.24),Vector3(x-0.33,y+0.63,0.24)]
			for j in 4:
				h.quad(bottom[j-1],bottom[j],top[j],top[j-1],CONCRETE,
					[Vector3.LEFT,Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK][j])
			h.box(x-0.34,y+0.628,-0.25,0.68,0.053,0.5,0xf0ede2)
		else:
			h.box(x-0.057,y-0.23,-0.09,0.114,0.97,0.13,0x737c81)
			if i%4==0:
				h.box(x-0.066,y+0.73,0.02,0.132,0.16,0.044,0x374047)
				h.box(x-0.051,y+0.77,0.064,0.102,0.086,0.012,0xf2bc4c)
		if i==n:
			continue
		var rise := MapData.height(a+u*(x+pitch))-MapData.height(a+u*x)
		var slope := Transform3D(Basis(Vector3(1,rise/pitch,0),Vector3.UP,Vector3.BACK),Vector3(x,y,0))
		h._xf = frame*slope
		if stone:
			h.box(0,0.679,-0.055,pitch,0.101,0.11,0xd7d8ce)
		else:
			h.box(0,0.406,0.035,pitch,0.317,0.052,STEEL)
			for y0 in [0.42,0.634]:
				h.box(0,y0,0.08,pitch,0.072,0.072,0xb7bdbe)
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(Vector2(pitch,rise).length(),0.89,0.46 if stone else 0.26)
		cs.shape = shape
		cs.position = Vector3(x+pitch*0.5,y+rise*0.5+0.33,0)
		cs.rotation.z = atan2(rise,pitch)
		body.add_child(cs)
