extends RefCounted

## Callejón del Parto, 19. Coordinates along the street and depth into the plot.
## The two wings and their walls are already in the lot. Only the landing at
## the far end, the railing and the closed garage interrupt the old passage.
const START := 3.11  # beyond the pavement ribbon, at the turn of the left wing
const MOUTH := -0.21
const SILL := -1.60
const BACK := 19.6
const GARAGE := 8.6
const IRON := 0x87919f
const BASE := 0x736d67
const LANDING := 0.62
const COURT := 0.78
var h

static func _left(d: float) -> float:
	return 15.12 + maxf(0.0,d-3.11)*0.176

static func _right(d: float) -> float:
	return 19.31 + d*0.185

static func _rail(d: float) -> float:
	return _right(d)-1.78

static func _strip(a: float,b: float,l0: float,r0: float,l1: float,r1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(l0,-a),Vector2(r0,-a),Vector2(r1,-b),Vector2(l1,-b)])

static func _house_frame(house: Dictionary) -> Transform2D:
	var u := Vector2(house.u[0],house.u[1]).normalized()
	return Transform2D(u,Vector2(-u.y,u.x),Vector2(house.o[0],house.o[1]))

# Lower only the few terrain triangles under the garage drive. Keep their
# original planes outside the cut, including on the adjacent pavement.
static func lower_drive(verts: PackedVector3Array,norms: PackedVector3Array,idx: PackedInt32Array,faces: PackedVector3Array) -> void:
	if MapData.town != "":
		return
	for house in MapData.houses:
		if house.id != "parto_b301":
			continue
		var frame := _house_frame(house)
		var cut := frame*PackedVector2Array([Vector2(15.05,-START),Vector2(_rail(START),-START),Vector2(_rail(GARAGE),-GARAGE),Vector2(_left(GARAGE)-0.07,-GARAGE)])
		var lo := cut[0]
		var hi := lo
		for p in cut:
			lo = lo.min(p)
			hi = hi.max(p)
		var origin := Vector2(MapData.rx0,MapData.rz0)
		var start := Vector2i((lo-origin)/MapData.rg)
		var stop := Vector2i((hi-origin)/MapData.rg)
		for j in range(start.y,stop.y+1):
			for i in range(start.x,stop.x+1):
				for half in 2:
					var f := 6*(j*(MapData.rnx-1)+i)+3*half
					_cut_triangle(f,cut,verts,norms,idx,faces)
		# The drive is a single plane, with the same slope as the walking deck.
		for k in Geometry2D.triangulate_polygon(cut):
			var p := cut[k]
			var y := float(house.base)+lerpf(MOUTH,SILL,(-(frame.affine_inverse()*p).y-START)/(GARAGE-START))
			faces.append(Vector3(p.x,y,p.y))
		return

static func _cut_triangle(f: int,cut: PackedVector2Array,verts: PackedVector3Array,norms: PackedVector3Array,idx: PackedInt32Array,faces: PackedVector3Array) -> void:
	var tri := PackedVector2Array()
	for k in 3:
		var v := faces[f+k]
		tri.append(Vector2(v.x,v.z))
	if Geometry2D.intersect_polygons(tri,cut).is_empty():
		return
	var plane := Plane(faces[f],faces[f+1],faces[f+2])
	var first := true
	for ring in Geometry2D.clip_polygons(tri,cut):
		var ids := Geometry2D.triangulate_polygon(ring)
		var base := verts.size()
		for p in ring:
			var y := (plane.d-plane.normal.x*p.x-plane.normal.z*p.y)/plane.normal.y
			verts.append(Vector3(p.x,y,p.y))
			norms.append(plane.normal if plane.normal.y>0 else -plane.normal)
		for k in range(0,ids.size(),3):
			for n in 3:
				var v := base+ids[k+n]
				if first:
					idx[f+n] = v
					faces[f+n] = verts[v]
				else:
					idx.append(v)
					faces.append(verts[v])
			first = false

static func boundaries(house: Dictionary) -> Array:
	var frame := _house_frame(house)
	return [
		frame*_strip(0.16,GARAGE+0.1,_rail(0.16)-0.055,_rail(0.16)+0.055,_rail(GARAGE+0.1)-0.055,_rail(GARAGE+0.1)+0.055),
		frame*_strip(GARAGE,GARAGE+0.22,_left(GARAGE)-0.1,_rail(GARAGE)+0.04,_left(GARAGE)-0.1,_rail(GARAGE)+0.04),
		frame*_strip(BACK,BACK+0.5,_left(BACK)-0.15,_right(BACK)+0.15,_left(BACK)-0.15,_right(BACK)+0.15)
	]

# Use the very same corners for the visible paving and the player's feet.
func _floor(ring: PackedVector2Array,y0: float,y1: float,key) -> void:
	var p := PackedVector2Array()
	var v := PackedVector3Array()
	for i in 4:
		p.append(h.spot(ring[i].x,ring[i].y))
		v.append(Vector3(ring[i].x,y0 if i<2 else y1,ring[i].y))
	var o := (p[0]+p[1]+p[2]+p[3])*0.25
	var normal := (p[1]-p[0]).normalized().orthogonal()
	var grad := normal*((y1-y0)/normal.dot(p[3]-p[0]))
	MapData.decks.append({"o":o,"poly":p,"r2":144.0,"top":h.base+(y0+y1)*0.5,"grad":grad,"fit_shoes":absf(y1-y0)>0.1})
	h.quad(v[0],v[1],v[2],v[3],key,Vector3.UP)
	if key is String and key=="solado":
		if not is_equal_approx(-v[0].z,GARAGE):
			h.box(v[0].x,y0-0.18,v[0].z-0.05,v[1].x-v[0].x,0.18,0.05,0xb6aca1)
		h.quad(v[0],v[3],v[3]-Vector3.UP*2.35,v[0]-Vector3.UP*2.35,BASE,Vector3.LEFT)

func _passage() -> void:
	# Two steps on the right, a slight rise to the deck over the garage.
	for s in [[0.0,0.31,-0.05,-0.05],[0.31,GARAGE,0.11,LANDING],[GARAGE,10.5,LANDING,LANDING],[10.5,BACK,COURT,COURT]]:
		var a: float = s[0]
		var b: float = s[1]
		var full := a>=GARAGE
		_floor(_strip(a,b,_left(a) if full else _rail(a),_right(a),_left(b) if full else _rail(b),_right(b)),s[2],s[3],"solado")
	for s in [[0.0,START,-0.19,MOUTH],[START,GARAGE,MOUTH,SILL]]:
		var a: float = s[0]
		var b: float = s[1]
		_floor(_strip(a,b,_left(a)-0.07,_rail(a),_left(b)-0.07,_rail(b)),s[2],s[3],0x807d79)
	# Drain just before the descent.
	var drain := _rail(START)-_left(START)
	h.box(15.12,MOUTH+0.001,-START,drain,0.012,0.18,0x444441)
	for i in 28:
		h.box(15.14+i*drain/28.0,MOUTH+0.013,-START,0.022,0.008,0.18,IRON)
	var x := _left(GARAGE)-0.07
	var w := _rail(GARAGE)-x
	h.box(x,SILL-0.06,-GARAGE-0.13,w,LANDING-SILL,0.13,0x272731)
	for i in 23:
		h.box(x,SILL+0.05+i*0.09,-GARAGE,w,0.016,0.012,0x42424a)
	h.box(x,LANDING-0.12,-GARAGE-0.1,w,0.12,0.18,0xbdb6a8)
	_fence(Vector2(_rail(0.16),-0.16),Vector2(_rail(GARAGE),-GARAGE),0.08,LANDING)
	_fence(Vector2(x,-GARAGE),Vector2(x+w,-GARAGE),LANDING,LANDING)
	h.box(_rail(0.16)-0.035,-0.08,-0.2,0.07,2.77,0.07,IRON)
	h.box(_rail(0.16)-0.035,2.69,-0.2,1.86,0.075,0.07,IRON)

func _frame(a: Vector2,b: Vector2) -> void:
	var u := (b-a).normalized()
	h._xf = Transform3D(Basis(Vector3.UP,atan2(-u.y,u.x)),Vector3(a.x,0,a.y))

func _fence(a: Vector2,b: Vector2,y: float,end: float) -> void:
	_frame(a,b)
	var length := a.distance_to(b)
	var n := ceili(length/0.145)
	for i in n+1:
		var t := float(i)/n
		var r := 0.024 if i%7==0 else 0.012
		h.box(length*t-r,lerpf(y,end,t)-0.04,-r,r*2,1.05,r*2,IRON)
	for level in [0.09,1.0]:
		var p := Vector3(0,y+level,0)
		var q := Vector3(length,end+level,0)
		h.quad(p+Vector3.BACK*0.04,q+Vector3.BACK*0.04,q+Vector3.FORWARD*0.04,p+Vector3.FORWARD*0.04,IRON,Vector3.UP)
		for side in [-1,1]:
			var dz: Vector3 = Vector3.BACK*0.04*side
			h.quad(p+dz,q+dz,q+dz-Vector3.UP*0.055,p+dz-Vector3.UP*0.055,IRON,Vector3.BACK*side)
	h._xf = Transform3D.IDENTITY

func _bars(x: float,y: float,w: float) -> void:
	var n := ceili(w/0.125)
	for i in n+1:
		h.box(x+i*w/n-0.014,y,0.082,0.028,1.34,0.032,IRON)
	for dy in [0.0,1.15,1.31]:
		h.box(x-0.03,y+dy,0.075,w+0.06,0.038,0.05,IRON)

func _air(x: float,y: float) -> void:
	for dx in [-0.29,0.29]:
		h.box(x+dx,y-0.04,-0.05,0.045,0.055,0.48,IRON)
	h.box(x-0.37,y,0.05,0.74,0.54,0.34,0xe5e2dc)
	h.box(x-0.33,y+0.055,0.39,0.48,0.43,0.015,0x535661)
	for i in 9:
		h.box(x-0.33+i*0.055,y+0.055,0.405,0.017,0.43,0.012,0xa8acb1)
	h.box(x+0.21,y+0.42,0.39,0.1,0.034,0.016,0x486076)

# Shallow reveals along the two existing brick returns.
func _wing(a: Vector2,b: Vector2,offset: float) -> void:
	_frame(a,b)
	var length := a.distance_to(b)
	h.box(0,-1.7,-0.09,length,2.37+offset,0.11,BASE)
	for y in [2.91,2.97]:
		h.box(0,y,-0.045,length,0.034,0.095,0x302a2b)
	h.box(length*0.71,2.94,-0.035,0.035,6.85,0.08,0x302a2b)
	var count := roundi(length/3.3)
	for j in count:
		var centre := length*(j+0.5)/count
		var w := 0.64 if j%3==0 else 1.34
		var x := centre-w*0.5
		for i in 5:
			var y := 0.96+offset if i==0 else 1.01+3.04*i
			h.box(x-0.06,y-0.03,-0.08,w+0.12,1.36,0.063,0x69402f)
			h.window(x,y,w,1.3,0.24,[0.84,0.34,0.12,0.61][(i+j)%4],0xbdb9b2,0xe5dfcf)
			if i==0:
				_bars(x,y,w)
			elif w>1.0 and (i+2*j)%5==0:
				h.box(x+0.14,y+0.025,0.08,0.67,0.16,0.17,0xab5532)
				for k in 5:
					h.box(x+0.16+k*0.12,y+0.185,0.1,0.125,0.10+0.07*(k%2),0.12,0x486536 if k%2 else 0x647438)
		if j%3==1:
			_air(centre-1.09,2.54)
			_air(centre+1.01,6.06)
	h._xf = Transform3D.IDENTITY

func _portals() -> void:
	var x := _left(BACK)-0.25
	var w := _right(BACK)-x+0.25
	h.box(x,-0.3,-BACK-2.0,w,13.43,2.0,"brick_red")
	h.box(x,13.13,-BACK-2.05,w,0.12,2.18,0xcac1b2)
	h.box(x,0.65,-BACK,1.03,12.48,0.07,0xe0d5c6)
	for i in 2:
		var p := x+1.36+i*1.94
		h.box(p-0.07,COURT,-BACK,1.55,2.33,0.06,0x463c38)
		h.box(p,COURT,-BACK+0.06,1.41,2.26,0.03,0x273440)
		for j in 3:
			h.box(p+j*0.68,COURT,-BACK+0.09,0.05,2.26,0.04,IRON)
		h.box(p,COURT+1.83,-BACK+0.09,1.41,0.045,0.04,IRON)
		h.box(p+0.59,COURT+0.87,-BACK+0.12,0.035,0.32,0.05,0xc5ac78)
		h.box(p-0.26,COURT+1.22,-BACK,0.13,0.29,0.095,IRON)
	for i in 3:
		var y := 3.48+i*3.06
		h.box(x+1.02,y-0.14,-BACK, w-1.02,0.14,0.91,0xcca28c)
		h.window(x+1.28,y,1.54,2.24,-BACK+0.26,0.26)
		h.window(x+3.42,y,1.35,2.24,-BACK+0.26,0.62)
		_fence(Vector2(x+1.05,-BACK+0.83),Vector2(x+w,-BACK+0.83),y,y)
		_fence(Vector2(x+1.05,-BACK),Vector2(x+1.05,-BACK+0.83),y,y)
		if i==1:
			_frame(Vector2(x,-BACK),Vector2(x+w,-BACK))
			_air(0.52,y+0.42)
			_air(0.52,y+1.08)
			h._xf = Transform3D.IDENTITY

func build(builder) -> void:
	h = builder
	_passage()
	_wing(Vector2(_left(3.11),-3.11),Vector2(_left(BACK),-BACK),0.38)
	_wing(Vector2(_right(BACK),-BACK),Vector2(_right(0),0),0.36)
	_frame(Vector2(15.12,0),Vector2(15.12,-3.11))
	h.box(0,-0.65,-0.11,3.12,1.70,0.13,BASE)
	_air(1.87,2.03)
	_air(2.69,2.03)
	h._xf = Transform3D.IDENTITY
	for y in [2.91,2.97]:
		h.box(0,y,0.01,15.13,0.035,0.046,0x302a2b)
		h.box(19.31,y,0.01,h.length-19.31,0.035,0.046,0x302a2b)
		h.box(15.11,y,-3.12,0.047,0.035,3.17,0x302a2b)
	for i in 3:
		var y := 5.2+i*0.14
		h._bar(Vector2(15.02,y),Vector2(17.2,y-0.18),0.05,0.026,0x28272a)
		h._bar(Vector2(17.2,y-0.18),Vector2(19.4,y),0.05,0.026,0x28272a)
	_portals()

	# Tucked under the balconies, to the left of the first door.
	var game = h.W.get_parent() if h.W != null else null
	if game != null and game.get("flowers") != null:
		var flower := preload("res://scripts/pickups.gd").saffron_mesh()
		flower.position = Vector3(18.58,COURT+0.12,-19.0)
		h.add_child(flower)
		game.flowers.append({"node":flower,"p":h.spot(18.58,-19.0),"id":"portal_parto","hidden":true})
