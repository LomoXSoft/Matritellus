extends RefCounted
## Oliva and Palma meet the old stream bed. Distances run from the middle
## of the crossing towards the bridge (+) or towards Toledo (-).
const High := preload("res://scripts/aceras_altas.gd")
const O := Vector2(-174.7,-143.0)
const SOUTH := Vector2(-20.7,49.1)
const NORTH := Vector2(17.4,-30.7)
# Metres along, side of the street (+ east), crown size, lean along the kerb.
# Leave gaps for the garage at p15d (19.44 m) and the one at 43 (29.37 m).
const ROWS := [
	[10.75,1,1.04,-0.23],[14.43,1,0.87,0.39],[17.22,1,0.77,-0.12],
	[23.51,1,0.95,0.13],[26.54,1,0.84,0.21],[32.6,1,1.09,-0.15],
	[38.35,1,1.04,0.25],[44.33,1,0.92,-0.08],
	[11.74,-1,1.02,0.15],[15.07,-1,0.86,0.22],[19.85,-1,1.03,-0.11],
	[25.57,-1,1.02,0.11],[33.21,-1,0.98,-0.18],[38.52,-1,0.89,0.12],
	[44.52,-1,0.80,-0.09],
	[-7.85,1,1.13,0.05],[-15.28,1,0.95,0.1],[-19.42,1,1.05,0.21],[-24.95,1,0.98,0.04]
]

static func along(s: float) -> Vector2:
	return SOUTH.normalized() if s>=0 else -NORTH.normalized()

static func at(s: float,east: float) -> Vector2:
	var u := along(s)
	return O+u*s+u.orthogonal()*east

static func plan() -> Dictionary:
	var grove := []
	for row in ROWS:
		var s: float = row[0]
		var p := at(s,row[1]*4.42)
		var u := along(s)
		grove.append([p.x,p.y,4,row[2],atan2(u.x,u.y)])
	return {"id":"arroyuelo_oliva","o":O,"u":Vector2.RIGHT,"base":MapData.height(O),
		"len":54.0,"h":4.0,"grove":grove,"fit_trees":fit_trees,
		"signs":[[at(8.43,-4.17),-SOUTH.normalized(),"walk"],[at(7.84,4.16),SOUTH.normalized(),"walk"]]}

static func fit_trees(world,first: int,grove: Array) -> void:
	for i in grove.size():
		var tree: Dictionary = world.tree_info[first+i]
		var row: Array = ROWS[i]
		var u := along(row[0])
		# A slight lean above the pit. Retain the fitted transforms so the
		# original pose comes back after a collision or a cell rebuild.
		var bend: Vector2 = u*row[3]-u.orthogonal()*(0.14*row[1])
		var offset := Vector3(bend.x,0,bend.y)
		var stem: Transform3D = tree.xf_t
		var leaves: Transform3D = tree.xf_l
		var girth: float = 0.63+0.065*sin(row[0]*2.4)
		var rise: float = 0.13*sin(row[0]*1.3)
		stem.basis.x *= girth
		stem.basis.z *= girth
		stem.origin += offset*0.43+Vector3.UP*(rise*0.5)
		stem.basis.y += offset*1.14+Vector3.UP*rise
		leaves.origin += offset+Vector3.UP*rise
		tree.xf_t = stem
		tree.xf_l = leaves
		tree.tm.set_instance_transform(tree.ti,stem)
		tree.lm.set_instance_transform(tree.leaf_i,leaves)

static func draw(h) -> void:
	# Keep the pavement continuous from the last step around to Palma.
	h._acera_tool()
	h._ugena_floor(PackedVector2Array([at(-4.23,4.08),at(-4.32,18.1),
		at(-13.0,18.1),at(-13.0,4.08)]),"acera",-0.043)
	for i in ROWS.size():
		var row: Array = ROWS[i]
		var s: float = row[0]
		var u := along(s)
		var p := at(s,row[1]*4.42)
		# Follow the longitudinal grade at both ends of each square.
		var rings := []
		for edge in [0.435,0.36]:
			var corners := []
			for v in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
				var q: Vector2 = p+(u*v.x+u.orthogonal()*v.y)*edge
				var y := High.top_at(q)
				if is_nan(y):
					y = MapData.height(q)-0.043
				corners.append(Vector3(q.x-O.x,y-h.base+0.021,q.y-O.y))
			rings.append(corners)
		var outer: Array = rings[0]
		var inner: Array = rings[1]
		for k in 4:
			h.quad(outer[k-1],outer[k],inner[k],inner[k-1],0xb39c82,Vector3.UP)
		h.quad(inner[0],inner[1],inner[2],inner[3],0x725440,Vector3.UP)
	_palma_house(h)

# One lot between the end of the raised pavement and the side of Palma 18.
# The two fronts meet at a right angle. Heights are absolute so the sills
# stay level even though the road rises more than a metre around the corner.
const HOUSE := [
	Vector2(-161.61,-150.36), Vector2(-165.9585,-143.2937), Vector2(-157.08,-137.83),
	Vector2(-151.8,-147.32), Vector2(-154.45,-148.96), Vector2(-155.48,-147.31),
	Vector2(-157.74,-147.94)
]
const IRON := 0x332924
const WHITE := 0xf6f1e4
const DECK := 0.79
const EAVE := 3.82

static func _palma_house(h) -> void:
	const Tex := preload("res://scripts/texturas.gd")
	h._mats["palma_stone"] = Tex.mat("stone_wall@2.4",Color(0.94,0.83,0.71),false)
	h._tools["palma_stone"] = h.Acc.new()
	var floor_y: float = DECK-h.base
	var top: float = EAVE-h.base
	for i in HOUSE.size():
		var a: Vector2 = HOUSE[i]
		var b: Vector2 = HOUSE[(i+1)%HOUSE.size()]
		var w := a.distance_to(b)
		h._yard_frame(a,b-a)
		if i>=2:
			# Shared walls. Stop just inside our own plot.
			h.box(0,-1.25,-0.19,w,top+1.25,0.18,"r"+str(0xe4cfad))
			continue
		var west := i==0
		_lower(h,w,west,floor_y)
		_upper(h,w,west,floor_y,top)
	h._xf = Transform3D.IDENTITY
	_roof(h,top)

static func _lower(h,w: float,west: bool,y: float) -> void:
	var white := "r"+str(WHITE)
	var low: float = -3.73-h.base
	var sill: float = -1.80-h.base
	var foot: float = -3.12-h.base
	var holes := []
	var centers := [1.32,5.84] if west else [2.26,7.99]
	for x: float in centers:
		holes.append(Rect2(x-0.77,sill,1.54,1.92))
		h.window(x-0.77,sill,1.54,1.92,0,0.93,0x56372a,0x633f31)
		h.grille(x-0.81,sill-0.03,1.62,1.98,0,0.085)
	if west:
		holes.append(Rect2(2.84,foot,1.48,3.04))
		h.wood_door(2.93,foot,1.30,2.56,-0.25,0x633323)
		h.box(2.82,low,-0.29,1.52,foot-low,0.41,0xb7a990)
		h.box(4.47,foot+1.29,0,0.12,0.24,0.027,0x746e64)
		h.box(4.5,foot+1.36,0.026,0.06,0.033,0.01,0xe9dbb9)
	h.wall(0,w,low,y-0.24,0,0.29,holes,white)
	var skirts := [Vector2(0,2.84),Vector2(4.32,w)] if west else [Vector2(0,w)]
	for span: Vector2 in skirts:
		h.box(span.x,low,0,span.y-span.x,sill-low-0.045,0.048,"palma_stone")
		h.box(span.x,sill-0.064,0,span.y-span.x,0.031,0.063,0x998474)
	var corner := w-0.27 if west else -0.057
	h.box(corner,low,-0.01,0.33,y-low-0.24,0.069,"palma_stone")
	if west:
		# Low cellar vent, set into the rubble and just above the paving.
		h.box(5.85,sill-0.90,0.048,0.54,0.56,0.018,IRON)
		h.grille(5.85,sill-0.90,0.54,0.56,0.065,0.018)
		h.box(w-0.48,low,0.066,0.068,y-low-0.3,0.068,0x655343)
	else:
		# Return the stone around the exposed jamb at the neighbour's recess.
		h.box(w-0.31,low,-0.09,0.34,y-low-0.25,0.455,"palma_stone")
		h.box(0.4,y-1.0,0.005,0.48,0.38,0.034,0x466245)
		h.box(0.427,y-0.977,0.039,0.426,0.33,0.014,WHITE)
		var plate := Node3D.new()
		plate.transform = h._xf
		h.add_child(plate)
		h._words(plate,"CALLE DE LA\nPALMA",Vector3(0.64,y-0.81,0.059),32,0x36563c,0.003,0.36)
	# Cable bundle below the overhang.
	for dy in [0.39,0.448]:
		h.box(0,y-dy,0.046,w,0.034,0.036,0x554237)

static func _upper(h,w: float,west: bool,y: float,top: float) -> void:
	# Two halves of a single balcony. The brickwork steps back behind
	# the two French windows. The Palma side owns the outer corner.
	var run := 2.26 if west else 4.24
	var split := w-run if west else run
	var start := 0.0 if west else split
	var end := split if west else w
	var x0 := split if west else -0.90
	var x1 := w-0.56 if west else split
	var lintel := w-0.75 if west else split
	h.box(start,y-0.25,-0.31,end-start,0.25,0.73,"brick_red")
	h.box(x0,y-0.25,-0.56,x1-x0,0.24,1.46,WHITE)
	h.box(x0,y-0.23,0.896,(w+0.9 if west else x1)-x0,0.22,0.034,"brick_red")
	if not west:
		h.box(split-0.02,y-0.23,0.415,0.043,0.22,0.487,"brick_red")
	h.box(x0,y-0.014,-0.56,x1-x0,0.026,1.47,0xbb7757)
	var openings := []
	for i in 2:
		var x := start+(end-start)*(0.25+0.5*i)-0.73
		openings.append(Rect2(x,y+0.78,1.46,1.66))
		h.window(x,y+0.78,1.46,1.66,0.42,0.78 if west and i==0 else 0.985)
		h.box(x-0.07,y+2.44,0.416,1.60,0.104,0.031,0xa65a45)
	h.wall(start,end,y,top,0.42,0.31,openings,"brick_red")
	var inset := -0.44
	var door := split+0.22 if west else 0.92
	var wide := 1.37 if west else 2.47
	h.wall(split if west else -inset,w+inset if west else split,y,top,inset,0.29,
		[Rect2(door,y+0.035,wide,2.42)],"r"+str(0xffedcd))
	h.window(door,y+0.035,wide,2.42,inset,0.42 if west else 0.92,WHITE,0xe8cda3)
	h.box(split-0.23 if west else split,y,-0.71,0.23,top-y,1.15,"brick_red")
	h.box(x0,top-0.19,-0.75,lintel-x0,0.19,1.66,"brick_red")
	h.box(x0,top-0.225,-0.74,lintel-x0,0.035,1.63,0xe5ccab)
	var left := split if west else -0.82
	var right := w+0.82 if west else split
	_irons(h,left,right,y)
	h.box(split-0.018,y,0.39,0.036,1.045,0.44,IRON)
	# Eaves and shallow gutter.
	var edge := 0.0 if west else -1.03
	h.box(edge,top-0.072,-0.25,w-edge-(0.25 if west else 0.0),0.091,1.28,0x955841)
	h.box(edge,top-0.041,1.026,w-edge,0.087,0.069,0x713f2f)

static func _irons(h,left: float,right: float,y: float) -> void:
	var n := roundi((right-left)/0.82)
	var step := (right-left)/n
	for dy in [0.075,0.21,0.88,1.02]:
		h.box(left,y+dy,0.802,right-left,0.034,0.042,IRON)
	for i in n+1:
		var x := left+step*i
		h.box(x-0.022,y,0.80,0.044,1.07,0.044,IRON)
		if i==0 or i==n:
			h.box(x-0.04,y+1.075,0.78,0.08,0.089,0.08,0xc99445)
		if i<n:
			h.box(x+0.08,y+0.19,0.804,step-0.16,0.73,0.037,IRON)
			h.box(x+0.112,y+0.223,0.793,step-0.224,0.664,0.059,0xe6bc92)

static func _roof(h,y: float) -> void:
	# Two hips towards the streets, then carry the back slope around
	# the notch in the party wall. A common edge avoids cracks at the turn.
	var u: Vector2 = HOUSE[1].direction_to(HOUSE[2])
	var v := -u.orthogonal()
	var points := PackedVector3Array()
	for i in HOUSE.size():
		var p: Vector2 = HOUSE[i]-O
		if i<2:
			p -= u*1.075
		if i==1 or i==2:
			p += v*1.075
		points.append(Vector3(p.x,y+0.048,p.y))
	for x in [3.66,6.34]:
		var p: Vector2 = HOUSE[1]-O+u*x-v*3.66
		points.append(Vector3(p.x,y+1.49,p.y))
	for face in [[0,1,7],[1,2,8,7],[2,3,8],[3,4,8],[4,5,8],[5,6,7,8],[6,0,7]]:
		var plane := PackedVector3Array()
		for i in face:
			plane.append(points[i])
		h._tile_plane(plane)
