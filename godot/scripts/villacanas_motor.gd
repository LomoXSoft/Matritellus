extends "res://scripts/obra.gd"
## Villacañas 14. The workshop is nearly perpendicular to the neighbouring
## warehouses. The shutter, repair bay and showroom are separate game objects.
const STEEL := 0x44484e
const BLUE := 0x293f78
const WHITE := 0xe9e5d9

func build(garage, def: Dictionary) -> void:
	W = garage
	park_customers.call_deferred()
	garage.add_child(self)
	var left := float(def.left)
	var edge := float(def.right)
	_xf = garage._f.transform
	_shed(-left,edge,garage.tall)
	_xf = Transform3D.IDENTITY
	_bodega()
	_xf = Transform3D.IDENTITY
	_commit()
	# Only the pavement meshes count towards tyre support.
	var first := get_child_count()
	_drive(PackedVector2Array([Vector2(420.69,-640.14),Vector2(445.47,-663.49),
		Vector2(447.7,-661.22),Vector2(445.9,-640.88),Vector2(445.58,-636.3),Vector2(422.3,-638.2)]))
	_drive(PackedVector2Array([Vector2(371.37,-596.05),Vector2(420.69,-640.14),
		Vector2(422.46,-638.29),Vector2(403.7,-621.36),Vector2(406.67,-618.24),
		Vector2(400.3,-612.1),Vector2(394.5,-607.56),Vector2(391.7,-610.72),Vector2(373.25,-594.02)]))
	_commit()
	for i in range(first,get_child_count()):
		var mi := get_child(i) as MeshInstance3D
		if mi != null:
			MapData.slabs_add(mi.mesh,mi.transform)

# The outside spaces are for customer cars. Don't create a spare Panda
# that could be mistaken for the player's own car by the race organiser.
func park_customers() -> void:
	var game = W.get_parent()
	if not is_instance_valid(game) or game.get("player")==null:
		return
	for spec in [[4.0,"z15",0xf4f3ea],[15.2,"cuatrolatas",0x46647a]]:
		var p: Vector2 = W.mouth + W.out*spec[0] + W.right*6.25
		if game.player.p.distance_to(p)<3.0 or game.cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(p)<4.8):
			continue
		var car = preload("res://scripts/car.gd").new()
		game.add_child(car)
		car.setup(spec[1],spec[2],p,atan2(-W.right.x,-W.right.y))
		car.park()
		game.cars.append(car)

func _shed(a: float,b: float,h: float) -> void:
	var depth := 35.2
	var mid := (a+b)*0.5
	var peak := h+2.4
	box(a,-3.1,-depth,0.17,h+3.1,depth,STEEL)
	box(b-0.17,-2.8,-depth,0.17,h+2.8,depth,0xb6b2a7)
	box(a,-2.8,-depth,b-a,h+2.8,0.19,STEEL)
	tri(Vector3(a,h,-depth),Vector3(b,h,-depth),Vector3(mid,peak,-depth),STEEL,Vector3.FORWARD)
	for x in [a,b]:
		var rake := Basis(Vector3.BACK,atan((peak-h)/(mid-x)))
		var run := Vector2(mid-x,peak-h).length()
		var base := _xf
		_xf *= Transform3D(rake,Vector3((x+mid)*0.5,(h+peak)*0.5,-depth*0.5))
		box(-run*0.5-0.11,-0.13,-depth/2-0.07,run+0.22,0.16,depth+0.12,0xc0c0b9)
		# Rows of photovoltaic modules, leaving a strip at the ridge.
		for row in 4:
			for j in 17:
				var px := -4.25 + 2.16*row
				var pz := -16.65 + 1.94*j
				box(px,0.04,pz,2.1,0.06,1.86,0x344c61)
				box(px,0.102,pz+0.89,2.1,0.012,0.026,0x7991a0)
		_xf = base
		box(x-0.1,h-0.15,-depth,0.2,0.23,depth+0.07,0x7d848a)
		for j in 12:
			box(x-0.06,0.07,-1.7-j*2.9,0.12,h-0.22,0.08,0x78797a)
	box(mid-0.17,peak,-depth,0.34,0.09,depth,0x999e9f)
	for x in [a+0.19,b-0.19]:
		box(x-0.06,0.03,0.071,0.12,h-0.16,0.12,0x52565b)
	for x in [a+2.4,b-2.1]:
		box(x-0.28,h-0.73,0.095,0.56,0.26,0.24,IRON)
		box(x-0.21,h-0.69,0.34,0.42,0.16,0.01,0xffefcf)
	# The far side of the repair queue is the bodega's long party wall.
	box(b+4.25,-2.9,-35.1,0.24,8.35,49.9,0xd3cfc5)
	box(b+4.11,5.45,-35.1,0.48,0.15,49.9,0x948f88)
	for j in 8:
		box(b+4.13,3.8,12.5-j*6.4,0.11,0.85,1.24,0x504d47)
	# Close the service passage, without extending the front over the bay.
	box(b-0.1,-0.36,-0.41,4.51,3.98,0.24,STEEL)
	for j in 17:
		box(b+j*0.255,0,-0.17,0.049,3.6,0.04,0x62666b)
	solid(_xf*Vector3(b+2.1,1.64,-0.25),Vector3(4.5,4.0,0.3),_xf.basis.get_euler().y)
	for i in 6:
		_stripe(3.84,2.6+i*2.8,0.09,4.9)
	# Extend the plinth and the brickwork round the corner of the bodega.
	box(b+4.44,-0.5,14.35,0.26,7.94,8.8,"white")
	box(b+4.38,-0.55,14.35,0.09,1.88,8.8,BLUE)
	box(b+4.2,7.43,14.28,0.55,0.13,8.94,0xaca394)

func _stripe(x: float,z: float,d: float,w := 0.083) -> void:
	var old := _xf
	_xf = Transform3D.IDENTITY
	var pts := PackedVector2Array()
	for pair in [Vector2(x,z),Vector2(x+w,z),Vector2(x+w,z+d),Vector2(x,z+d)]:
		var v := old*Vector3(pair.x,0,pair.y)
		pts.append(Vector2(v.x,v.z))
	_drive(pts,0xece7da,0.018)
	_xf = old

# Clip to the actual MDT triangles, including their NW-SE diagonal. This
# keeps the long driveway flush where it climbs from the bay to the kerb.
func _drive(points: PackedVector2Array,key = "granite",lift := 0.009) -> void:
	var rect := Rect2(points[0],Vector2.ZERO)
	for v in points:
		rect = rect.expand(v)
	var step: float = MapData.rg
	var origin := Vector2(MapData.rx0,MapData.rz0)
	var lo := Vector2i(((rect.position-origin)/step).floor())
	var hi := Vector2i(((rect.end-origin)/step).floor())
	for i in range(lo.x,hi.x+1):
		for j in range(lo.y,hi.y+1):
			var a := origin+Vector2(i,j)*step
			for c in [a+Vector2.RIGHT*step,a+Vector2.DOWN*step]:
				for p in Geometry2D.intersect_polygons(points,PackedVector2Array([a,c,a+Vector2.ONE*step])):
					var ix := Geometry2D.triangulate_polygon(p)
					for idx in range(0,ix.size(),3):
						tri(MapData.at(p[ix[idx]],lift),MapData.at(p[ix[idx+1]],lift),MapData.at(p[ix[idx+2]],lift),key,Vector3.UP)

func _face(a: Vector2,b: Vector2) -> float:
	var u := a.direction_to(b)
	_xf = Transform3D(Basis(Vector3.UP,atan2(-u.y,u.x)),Vector3(a.x,16.51,a.y))
	return a.distance_to(b)

func _barred(x: float,y: float,w: float,h: float) -> void:
	box(x-0.09,y-0.08,0.078,w+0.18,h+0.16,0.037,0xb8a789)
	box(x,y,0.119,w,h,0.036,0x364455)
	box(x,y+h*0.65,0.16,w,h*0.24,0.014,0x54677a)
	var n := ceili(w/0.165)
	for k in n+1:
		box(x+w*k/n-0.018,y,0.189,0.036,h,0.04,IRON)
	for t in [0.08,0.53,0.94]:
		box(x-0.04,y+h*t,0.185,w+0.08,0.045,0.054,IRON)
	box(x-0.13,y-0.14,0.07,w+0.26,0.105,0.25,0xd4cab0)

func _lime(w: float) -> void:
	box(0,-0.93,-0.12,w,7.73,0.19,"white")
	box(0,-0.93,0.072,w,1.64,0.056,BLUE)
	box(-0.06,6.69,-0.08,w+0.12,0.14,0.49,0xaca394)
	for x in [0.21,w-0.35]:
		box(x,-0.18,0.144,0.109,6.92,0.108,0x9a958e)

func _bodega() -> void:
	var l := _face(Vector2(422.34,-638.41),Vector2(403.61,-621.52))
	_lime(l)
	# Brick surround with a recessed timber gate and a glazed transom.
	box(1.35,0,0.08,5.23,5.89,0.22,"brick")
	box(1.92,-0.26,0.304,4.09,5.59,0.041,0xc9ae88)
	box(2.12,-0.25,0.35,3.69,5.34,0.025,0x472f26)
	for k in 16:
		box(2.14+k*0.23,-0.25,0.38,0.204,4.85,0.043,0x815338 if k%3 else 0x73432d)
	for x in [2.16,4.02]:
		for y in [0.3,1.8,3.9]:
			box(x,y,0.429,1.73,0.075,0.035,IRON)
	for x in [7.6,12.0,16.4,20.8]:
		_barred(x,1.51,2.22,1.74)
	for x in [3.3,9.3,15.3,21.3]:
		_barred(x,5.39,1.36,0.65)
	l = _face(Vector2(391.87,-610.94),Vector2(373.21,-594.13))
	_lime(l)
	for i in 5:
		_barred(1.37+i*4.77,2.1,2.72,1.28)
		_barred(2.06+i*4.77,5.22,1.32,0.61)
	# Recessed loading gate between the two wings.
	l = _face(Vector2(406.37,-618.48),Vector2(394.65,-607.87))
	var mid := l*0.5
	for x in [0.0,mid+3.1]:
		box(x,-0.35,-0.22,mid-3.1,4.3,0.32,"white")
		box(x,-0.38,0.1,mid-3.1,1.06,0.04,BLUE)
		box(x,3.95,-0.27,mid-3.1,0.15,0.49,0xb4a89b)
	box(mid-3.1,-0.4,-0.15,6.2,3.96,0.15,0x3e4e63)
	for i in 36:
		box(mid-3.1+i*0.173,0,0,0.039,3.55,0.057,0x646e7b)
	box(mid-0.045,0,0,0.09,3.57,0.11,IRON)
	var gate := _xf*Vector3(mid,1.8,-0.04)
	solid(gate,Vector3(l,4.4,0.34),_xf.basis.get_euler().y)
	var label := Label3D.new()
	label.text = "BODEGAS"
	label.font_size = 82
	label.pixel_size = 0.009
	label.outline_size = 0
	label.modulate = Parts.col(BLUE)
	label.transform = _xf*Transform3D(Basis(),Vector3(2.45,2.42,0.16))
	label.visibility_range_end = 80
	add_child(label)
	_xf = Transform3D.IDENTITY
	# The older wings have shallow metal roofs. Follow their actual
	# footprints, including the recess at the loading gate.
	for roof in MapData.roofs_flat:
		if roof[2] not in [376.51,409.41,495.6,420.4] or roof[3] not in [-590.62,-608.46,-620.91,-556.44]:
			continue
		var poly := PackedVector2Array()
		for k in range(2,roof.size(),2):
			poly.append(Vector2(roof[k],roof[k+1]))
		flat(poly,roof[0]+0.042,0xb6b5aa)
	for j in 4:
		var p := Vector2(419.8+j*3.33,-604.0-j*2.85)
		var base := Vector3(p.x,14.4,p.y)
		drum(base,2.04,2.04,12.37,0xcccac4,20)
		for y in [4.0,6.35,8.35,10.35,12.3]:
			drum(base+Vector3.UP*y,2.08,2.08,0.09,0x939698,20)
		drum(base+Vector3.UP*12.37,2.04,0.41,0.54,WHITE,20)
		drum(base+Vector3.UP*12.91,0.41,0.41,0.19,0x737c86)
