extends "res://scripts/parcela.gd"
## Hand-placed signs at Santa Ana, plus a sparse pass on the main streets
## and the wrong ends of one-way streets. All posts belong to Props.
const BLUE := 0x1558b6
const RED := 0xc5352e
const WHITE := 0xfffcf4
const METAL := 0x81878b
var posts: Array[RigidBody3D] = []
var fixed := 0
var layout: Array = []
var lamps := 0
var _models := {}

func build(world) -> void:
	W = world
	name = "SenalesUrbanas"
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	# Positions surveyed from the medians, not from the untrimmed road widths.
	for row in [
		["walk",848.8,238.7,-1,-0.3],["walk",858.48,224.23,1,0.3],
		["walk",881.67,275.4,0.17,-1],["walk",895.62,279.9,-0.17,1],
		["walk",908.85,269.8,-1,-0.43],["walk",922.4,257.35,1,0.47],
		["walk",893.56,199.63,0,-1],["walk",906.69,202.5,0,1],
		["yield",870.54,224.12,1,0.1],["yield",873.0,250.7,-1,-0.55],
		["yield",895.62,272.3,-0.2,1],["yield",910.18,249.35,1,0.8],
		["yield",882.05,234.32,0.42,-1],["park",842.5,237.36,-1,-0.3],
		["ban",858.8,234.0,1,0.35],["local",871.2,239.65,-0.93,-0.35],
		["road",877.82,268.51,0.97,-0.25],["keep",855.37,232.7,-0.95,-0.24]]:
		_place(Vector2(row[1],row[2]), Vector2(row[3],row[4]),row[0])
	fixed = posts.size()
	for row in [[878.9,231.25,4],[865.05,236.92,2],[839.4,227.77,2],
			[881.75,271.5,1],[897.42,274.0,1],[914.1,253.55,1],
			[907.86,214.65,1],[886.85,212.68,1],[864.41,247.92,1]]:
		_lamp(Vector2(row[0],row[1]),row[2])
	for plot in W.street_plots:
		if plot.id in ["turleque","reyes_nueva","vista_alegre","don_pedro"] or (plot.has("lamps") and (plot.id=="borde_solar" or plot.has("acceso"))):
			for row in plot.lamps:
				_lamp(row[0],1,row[1])
		if plot.id in ["turleque","ruisenor","arroyuelo_oliva","vista_alegre","lepanto_paz","tapia_cristo","don_pedro","acceso_glorieta"]:
			for row in plot.signs:
				_place(row[0],row[1],row[2])
				if plot.id=="arroyuelo_oliva":
					posts.back().position.y = MapData.foot(row[0])
				elif plot.has("acceso"):          # on a splitter's kerbed top, or in the dirt beside the road
					posts.back().position.y = MapData.foot(row[0]) if MapData.on_deck(row[0]) else MapData.at(row[0],-0.05).y
					posts.back().set_meta("pie",posts.back().position)
			fixed = posts.size()

func _post(p: Vector2, height: float, radius: float, y: float) -> RigidBody3D:
	var mast := RigidBody3D.new()
	mast.freeze = true
	mast.mass = 20 if height<5 else 75
	mast.position = MapData.at(p,y)
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = height
	shape.radius = radius
	cs.shape = shape
	cs.position.y = height*0.5
	mast.add_child(cs)
	add_child(mast)
	return mast

func _place(p: Vector2, front: Vector2, kind: String) -> void:
	var tall := kind in ["local","road"]
	var mast := _post(p,3.54 if tall else 2.52,0.059,0.005 if fixed==0 else MapData.sunk(p))
	mast.rotation.y = atan2(front.x,front.y)
	mast.set_meta("panel",kind)
	posts.append(mast)
	if _models.has(kind):
		for child in _models[kind].get_children():
			if child is MeshInstance3D or child is Label3D:
				mast.add_child(child.duplicate())
		return
	if kind in ["hump","limit","thirty"]:
		drum(Vector3(0,-0.09,0),0.041,0.038,2.52,METAL,8)
		if kind=="hump":
			_xf.origin = Vector3(0,2.64,0.071)
			var triangle := PackedVector2Array([Vector2(-0.49,-0.28),Vector2(0,0.53),Vector2(0.49,-0.28)])
			slab(triangle,0.014,0.047,RED)
			slab(Transform2D.IDENTITY.scaled(Vector2.ONE*0.733)*triangle,0.032,0,WHITE)
			slab(PackedVector2Array([Vector2(-0.23,-0.127),Vector2(-0.12,-0.087),Vector2(-0.066,-0.014),
				Vector2(0,0.009),Vector2(0.066,-0.014),Vector2(0.12,-0.087),Vector2(0.23,-0.127)]),0.045,0,IRON)
		elif kind=="limit":
			cbox(Vector3(0,1.88,0.059),Vector3(1.0,1.11,0.034),0xebc94a)
		_xf.origin = Vector3(0,1.88,0.09)
		slab(oval(0,0,0.391,0.391,24),0.018,0.037,RED)
		slab(oval(0,0,0.316,0.316,24),0.035,0,WHITE)
		_words(mast,"30",0,0,0.47,0.32)
		home()
	elif kind=="road":
		for x in [-1.23,1.23]:
			drum(Vector3(x,0,0),0.047,0.04,2.88,METAL,8)
		var shield := PackedVector2Array([Vector2(-2.01,2.49),Vector2(-1.37,3.24),Vector2(2.01,3.24),Vector2(2.01,1.74),Vector2(-1.37,1.74)])
		slab(shield,0.084,0.091,IRON)
		for j in shield.size():
			shield[j] = shield[j].lerp(Vector2(0,2.49),0.051)
		slab(shield,0.103,0,WHITE)
		_words(mast,"CONSUEGRA",0.26,2.824,2.34)
		_words(mast,"ALCÁZAR DE SAN JUAN",0.26,2.593,3.12)
		_words(mast,"TOLEDO",0.26,2.365,1.43)
		_words(mast,"CÓRDOBA",0.26,1.931,1.73)
		for row in [["CM-400", -0.16,3.07,0xf5a435],["CM-42",0.72,3.07,BLUE],["E-5",-0.14,2.14,0x218257],["A-4",0.66,2.14,BLUE]]:
			cbox(Vector3(row[1],row[2],0.125),Vector3(0.752,0.16,0.02),row[3])
			_words(mast,row[0],row[1],row[2],0.694,0.13,WHITE if row[3]!=0xf5a435 else IRON)
	elif kind=="local":
		drum(Vector3.ZERO,0.084,0.073,3.98,METAL,10)
		for i in 4:
			var y := 3.523-i*0.399
			cbox(Vector3(0,y,0.092),Vector3(2.15,0.37,0.09),METAL)
			cbox(Vector3(0,y,0.149),Vector3(2.063,0.307,0.036),[WHITE,0xe39c4c,0x545e69,WHITE][i])
			var ink := WHITE if i==2 else IRON
			var s := -1 if i<3 else 1
			_words(mast,["Manchamiga","turismo","pol. industrial","todas direcciones"][i],-s*0.168,y,1.59,0.196,ink)
			cbox(Vector3(s*0.809,y,0.186),Vector3(0.29,0.038,0.016),ink)
			for k in [-1,1]:
				bar(Vector3(s*0.958,y,0.186),Vector3(s*0.842,y+k*0.106,0.186),0.036,0.018,ink)
		cbox(Vector3(0,3.94,0.094),Vector3(0.4,0.4,0.04),BLUE)
		_words(mast,"↺",0,3.94,0.36,0.32,WHITE)
	else:
		drum(Vector3.ZERO,0.044,0.036,2.33,METAL,8)
		_xf.origin = Vector3(0,2.174,0.051)
		if kind=="stop":
			var octagon := Transform2D(PI/8,Vector2.ZERO)*oval(0,0,0.437,0.437,8)
			slab(octagon,0.021,0.043,WHITE)
			_plate_back(octagon)
			slab(Transform2D.IDENTITY.scaled(Vector2.ONE*0.91)*octagon,0.034,0,RED)
			_words(mast,"STOP",0,0,0.62,0.21,WHITE)
		elif kind=="yield":
			var shape := PackedVector2Array([Vector2(-0.49,0.283),Vector2(0,-0.551),Vector2(0.49,0.283)])
			slab(shape,0.016,0.04,RED)
			slab(Transform2D.IDENTITY.scaled(Vector2.ONE*0.73)*shape,0.03,0,WHITE)
		elif kind in ["ban","keep","no"]:
			slab(oval(0,0,0.394,0.394,24),0.021,0.043,RED if kind=="ban" else WHITE)
			slab(oval(0,0,0.325 if kind=="ban" else 0.365,0.325 if kind=="ban" else 0.365,24),0.034,0,RED if kind=="no" else BLUE)
			if kind=="ban":
				bar(Vector3(-0.231,0.235,0.046),Vector3(0.231,-0.235,0.046),0.061,0.015,RED)
			elif kind=="keep":
				bar(Vector3(-0.178,0.188,0.046),Vector3(0.155,-0.177,0.046),0.066,0.016,WHITE)
				cbox(Vector3(0.14,-0.084,0.047),Vector3(0.06,0.228,0.016),WHITE)
				cbox(Vector3(0.048,-0.166,0.047),Vector3(0.24,0.061,0.016),WHITE)
			else:
				_plate_back(oval(0,0,0.394,0.394,24))
				cbox(Vector3(0,0,0.048),Vector3(0.52,0.119,0.014),WHITE)
		else:
			cbox(Vector3.ZERO,Vector3(0.8,0.8,0.042),METAL)
			cbox(Vector3(0,0,0.027),Vector3(0.776,0.776,0.02),BLUE)
			if kind=="walk":
				slab(PackedVector2Array([Vector2(-0.347,-0.28),Vector2(0,0.338),Vector2(0.347,-0.28)]),0.048,0,WHITE)
				slab(oval(0.018,0.115,0.042,0.042,10),0.059,0,IRON)
				cbox(Vector3(0,0.006,0.064),Vector3(0.058,0.14,0.013),IRON)
				for s in [-1,1]:
					bar(Vector3(0,-0.055,0.062),Vector3(s*0.114,-0.19,0.062),0.04,0.012,IRON)
					bar(Vector3(0,0.049,0.062),Vector3(s*0.105,-0.057,0.062),0.026,0.012,IRON)
				for j in 5:
					cbox(Vector3((j-2)*0.103,-0.236,0.062),Vector3(0.069,0.031,0.012),IRON)
			else:
				_words(mast,"P",0,0,0.45,0.57,WHITE)
		home()
	_commit_merged(mast)
	_models[kind] = mast

# The reverse is seen from the other road at the junction.
func _plate_back(shape: PackedVector2Array) -> void:
	var c := Vector3(0,0,-0.022)
	for i in shape.size():
		var a := shape[i-1]
		var b := shape[i]
		tri(c,Vector3(a.x,a.y,c.z),Vector3(b.x,b.y,c.z),METAL,Vector3.FORWARD)
	for dy in [-0.18,0.18]:
		cbox(Vector3(0,dy,-0.031),Vector3(0.51,0.043,0.018),0x6d7278)

func _words(mast: Node3D, words: String, x: float,y: float, w: float,h:=0.211, ink:=IRON) -> void:
	var font := _letra()
	var pixel := minf(w/font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,88).x,h/74.0)
	var label := _sign(words,Vector3(x,y,0.202 if _xf.origin.y==0 else 0.058),88,ink,pixel,false,font)
	label.visibility_range_end = 72.0
	label.reparent(mast,false)

func _lamp(p: Vector2, arms: int, facing := Vector2.ZERO) -> void:
	var mast := _post(p,7.83,0.103,0.05 if facing==Vector2.ZERO else -0.035)
	drum(Vector3.ZERO,0.175,0.105,0.419,METAL,10)
	drum(Vector3.UP*0.415,0.094,0.049,7.03,METAL,10)
	var glasses := []
	for i in arms:
		var angle := TAU*i/arms+0.25 if arms!=1 else (Vector2(892,252)-p).angle()
		if facing!=Vector2.ZERO:
			angle = facing.angle()
		var dir := Vector3(cos(angle),0,sin(angle))
		var last := Vector3.UP*7.01
		for j in range(1,7):
			var t := j*PI/12
			var next := dir*(1.85*(1-cos(t)))+Vector3.UP*(7.01+sin(t)*1.8)
			bar(last,next,0.058,0.058,METAL)
			last = next
		_xf = Transform3D(Basis(Vector3.UP,-angle),last)
		cbox(Vector3.ZERO,Vector3(0.84,0.145,0.317),0x6a6d6c)
		var pane := Parts.part("box",0xfff2ca,Vector3.ZERO,Vector3(0.688,0.05,0.269))
		pane.position = last + Vector3.DOWN*0.084
		pane.rotation.y = -angle
		mast.add_child(pane)
		glasses.append(pane)
		home()
	_commit_merged(mast)
	var bulb: Vector3 = mast.global_position+Vector3.UP*8.74 if arms>1 else glasses[0].global_position
	W.lamp_bodies.append({"at":bulb,"body":mast,"glass":glasses,"rad":0.255})
	lamps += 1

# Resolve after the old street furniture has been placed, so no seeded
# object moves and a pedestrian sign never crowds a photographed one.
func register(g) -> void:
	var props = g.props
	var occupied: Array[Vector2] = []
	for b in posts:
		occupied.append(Vector2(b.position.x,b.position.z))
	for z in layout:
		if z.sources.size()!=1 or z.count<6:
			continue
		var src: Vector2i = z.sources[0]
		var seg = MapData.seg_between(src.x,src.y)
		if seg==null or not MapData.drivable(seg) or seg.road["n"]=="":
			continue
		var direction := MapData.one_way_says(src.x,src.y)
		var ow := direction!=0
		if direction>0:
			continue
		if not ow and seg.hw<4.5:
			continue
		var front: Vector2 = -z.along if ow else z.along
		var p: Vector2 = z.centre + front.orthogonal()*(seg.hw+0.57) + front*1.72
		if absf(p.x)>1100 or absf(p.y)>1150 or p.distance_to(Vector2(892,252))<85:
			continue
		if props.bare(p) or props._near_tree(p,1.95) or props._against_wall(p) or MapData.road_edge_dist(p)<0.32:
			continue
		var free := true
		for other in occupied:
			if p.distance_squared_to(other)<(625.0 if ow else 2601.0):
				free = false
				break
		if not free:
			continue
		var cell: Vector2i = props._key(p)
		for x in range(-2,3):
			for y in range(-2,3):
				for item in props._grid.get(cell+Vector2i(x,y),[]):
					var radius := 10.0 if item.get_meta("kind") in ["sign","paso","ceda","stop","noparking","psign"] else 1.8
					if props._reach(item,p)<radius:
						free = false
		if free:
			_place(p,front,"no" if ow else "walk")
			posts[-1].set_meta("source",src)
			occupied.append(p)
	layout = []
	for b in posts:
		var p := Vector2(b.position.x,b.position.z)
		props.adopt(b,p,"sign",0.26,3.0)
		if OS.get_cmdline_user_args().has("--senales"):
			print("POSTE ",b.get_meta("panel")," ",p," ",b.rotation.y)
