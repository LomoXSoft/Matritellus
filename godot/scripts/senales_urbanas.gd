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

	_alto()

# At the fork the two small discs share a short post. Both faces and the
# back plates fall with it. The taller directory faces Constitución.
func _alto() -> void:
	const Fork := preload("res://scripts/isleta_alto.gd")
	_place(Fork.STOP,Vector2(-.9,.42),"stop",true)
	var pair := _post(Fork.PAIR,1.08,.054,.04)
	pair.rotation.y = atan2(-.33,.94)
	pair.set_meta("panel","alto_pair")
	posts.append(pair)
	drum(Vector3.ZERO,.05,.043,.86,METAL,8)
	cbox(Vector3(0,.82,0),Vector3(.88,.054,.048),METAL)
	for side in [-1,1]:
		_xf.origin = Vector3(side*.37,.82,.057)
		var disc := oval(0,0,.346,.346,24)
		_plate_back(disc)
		slab(disc,.021,.043,WHITE)
		slab(oval(0,0,.313,.313,24),.036,0,RED if side<0 else BLUE)
		if side < 0:
			cbox(Vector3(0,0,.05),Vector3(.446,.103,.015),WHITE)
		else:
			bar(Vector3(-.15,.15,.049),Vector3(.139,-.143,.049),.055,.019,WHITE)
			cbox(Vector3(.129,-.063,.049),Vector3(.053,.21,.019),WHITE)
			cbox(Vector3(.049,-.142,.049),Vector3(.211,.053,.019),WHITE)
		home()
	_commit_merged(pair)
	var guide := _post(Fork.GUIDE,3.38,.07,.04)
	guide.rotation.y = atan2(.025,-1)
	guide.set_meta("panel","alto_guide")
	posts.append(guide)
	drum(Vector3.ZERO,.084,.073,3.54,METAL,10)
	var names := ["vivero de empresas","centro de salud","casa de la cultura","oficina de turismo","ayuntamiento","policía local"]
	for i in names.size():
		var y := 3.42-i*.34
		cbox(Vector3(0,y,.098),Vector3(1.86,.324,.09),METAL)
		cbox(Vector3(0,y,.155),Vector3(1.79,.265,.032),0xe0a137 if i==3 else WHITE)
		_words(guide,names[i],.14 if i<4 else -.14,y,1.4,.155)
		var origin := Vector3(-.724 if i<4 else .717,y,.184)
		var d := Vector3.UP if i<4 else Vector3(.707,.707,0)
		var tip := origin+d*.103
		bar(origin-d*.109,tip,.031,.013,IRON)
		for s in [-1,1]:
			bar(tip,tip-d*.092+Vector3(d.y,-d.x,0)*s*.086,.028,.013,IRON)
		if i==1:
			cbox(Vector3(-.484,y,.185),Vector3(.112,.044,.014),RED)
			cbox(Vector3(-.484,y,.185),Vector3(.044,.112,.014),RED)
	_commit_merged(guide)
	_place(Fork.WALK,-Fork.AVENUE,"alto_crossing")
	posts.back().position = MapData.at(Fork.WALK,.037)
	_place(Fork.PARKING,(-Fork.AVENUE+Fork.AVENUE.orthogonal()*.33).normalized(),"alto_parking")
	posts.back().position = MapData.at(Fork.PARKING,.037)
	for row in preload("res://scripts/cruce_real.gd").SIGNS:
		_place(row[0],row[1],row[2])
		posts.back().position = MapData.at(row[0],.037)
	# Project the two discs over the narrow walk from the corner house.
	_place(Vector2(59.65,-396.98),Vector2(.105,.995),"real_crossing",false,.81)
	_place(Vector2(59.57,-400.16),Vector2(-.995,.105),"no",false,.55)
	# La Parra and Las Delicias give way to Real. Brackets leave the footways clear.
	_place(Vector2(27.69,-356.26),Vector2(-.87,-.496),"yield",false,.64)
	_place(Vector2(40.89,-353.66),Vector2(.89,.456),"yield",false,.64)
	_place(Vector2(38.67,-356.97),Vector2(-.437,.899),"alto_parking",false,.68)
	# Zaragoza exits onto Real. Keep both plates against the old house,
	# and the parking signs off the narrow paths used by the delivery rounds.
	_place(Vector2(-5.3,-282.8),Vector2(.401,-.916),"no_right",false,.8)
	_place(Vector2(-7.93,-282.91),Vector2(.75,.662),"no",false,.68,1)
	_place(Vector2(-7.08,-271.82),Vector2(.448,-.894),"alto_parking")
	_place(Vector2(2.76,-274.98),Vector2(-.865,-.502),"alto_parking",false,.54,-1)
	# Real / Madrid. Brackets keep the narrow turns clear of poles.
	_place(Vector2(-33.34,-215.75),Vector2(-.411,.912),"no_left",false,.51,-1)
	_place(Vector2(-26.46,-211.31),Vector2(.392,-.92),"alto_parking",false,.59,-1)
	_place(Vector2(-36.78,-207.44),Vector2(.385,-.923),"alto_parking",false,.516)
	_place(Vector2(-25.05,-207.12),Vector2(.806,.591),"yield",false,.57)
	_place(Vector2(-30.9,-202.43),Vector2(.378,-.926),"alto_parking",false,.59,-1)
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

func _place(p: Vector2, front: Vector2, kind: String, low := false, arm := 0.0, bracket_side := 0) -> void:
	var model := kind+"_wall"+str(bracket_side) if arm>0 else (kind+"_low" if low else kind)
	var tall := kind in ["local","road","alto_crossing","real_crossing"]
	var mast: Node3D
	if arm>0:
		mast = Node3D.new()
		mast.name = "Bracket_"+kind
		add_child(mast)
		mast.position = MapData.at(p,.38)
	else:
		var pole := _post(p,1.22 if low else (3.54 if tall else 2.52),0.059,.04 if low else (0.005 if fixed==0 else MapData.sunk(p)))
		posts.append(pole)
		mast = pole
	mast.rotation.y = atan2(front.x,front.y)
	mast.set_meta("panel",kind)
	if _models.has(model):
		for child in _models[model].get_children():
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
		if arm>0:
			if kind=="no" and bracket_side==0:
				cbox(Vector3(0,2.18,-arm*.5),Vector3(.06,.06,arm),IRON)
			else:
				cbox(Vector3(-arm*.5 if bracket_side<0 else arm*.5,2.29,-.03),Vector3(arm,.078,.073),IRON)
		else:
			drum(Vector3.ZERO,0.044,0.036,.96 if low else 2.33,METAL,8)
		_xf.origin = Vector3(0,.82 if low else 2.174,0.051)
		if kind=="alto_parking":
			var circle := oval(0,0,.353,.353,24)
			_plate_back(circle)
			slab(circle,.022,.042,RED)
			slab(oval(0,0,.291,.291,24),.036,0,BLUE)
			bar(Vector3(-.223,.223,.049),Vector3(.223,-.223,.049),.066,.018,RED)
			cbox(Vector3(0,-.55,0),Vector3(.72,.31,.043),WHITE)
			for y in [-.49,-.56,-.63]:
				cbox(Vector3(0,y,.025),Vector3(.48 if y!=-.56 else .59,.023,.014),IRON)
		elif kind in ["no_right","no_left"]:
			var turn := -1.0 if kind=="no_left" else 1.0
			var circle := oval(0,0,.355,.355,24)
			_plate_back(circle)
			slab(circle,.022,.042,RED)
			slab(oval(0,0,.287,.287,24),.036,0,WHITE)
			cbox(Vector3(-.109*turn,-.036,.051),Vector3(.054,.298,.012),IRON)
			cbox(Vector3(.021*turn,.094,.051),Vector3(.265,.055,.012),IRON)
			for s in [-1,1]:
				bar(Vector3(.071*turn,.094+s*.096,.053),Vector3(.184*turn,.094,.053),.046,.012,IRON)
			bar(Vector3(-.233,.233,.067),Vector3(.233,-.233,.067),.058,.012,RED)
		elif kind=="stop":
			var octagon := Transform2D(PI/8,Vector2.ZERO)*oval(0,0,0.437,0.437,8)
			slab(octagon,0.021,0.043,WHITE)
			_plate_back(octagon)
			slab(Transform2D.IDENTITY.scaled(Vector2.ONE*0.91)*octagon,0.034,0,RED)
			_words(mast,"STOP",0,0,0.62,0.21,WHITE)
		elif kind=="yield":
			var shape := PackedVector2Array([Vector2(-0.49,0.283),Vector2(0,-0.551),Vector2(0.49,0.283)])
			if arm>0:
				_plate_back(shape)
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
			if kind in ["walk","alto_crossing","real_crossing"]:
				slab(PackedVector2Array([Vector2(-0.347,-0.28),Vector2(0,0.338),Vector2(0.347,-0.28)]),0.048,0,WHITE)
				slab(oval(0.018,0.115,0.042,0.042,10),0.059,0,IRON)
				cbox(Vector3(0,0.006,0.064),Vector3(0.058,0.14,0.013),IRON)
				for s in [-1,1]:
					bar(Vector3(0,-0.055,0.062),Vector3(s*0.114,-0.19,0.062),0.04,0.012,IRON)
					bar(Vector3(0,0.049,0.062),Vector3(s*0.105,-0.057,0.062),0.026,0.012,IRON)
				for j in 5:
					cbox(Vector3((j-2)*0.103,-0.236,0.062),Vector3(0.069,0.031,0.012),IRON)
				if kind=="real_crossing":
					home()
					drum(Vector3(0,2.32,0),.036,.036,.79,METAL,8)
					_xf.origin = Vector3(0,2.98,.051)
					var plate := PackedVector2Array([Vector2(-.49,-.28),Vector2(0,.53),Vector2(.49,-.28)])
					_plate_back(plate)
					slab(plate,.021,.039,RED)
					slab(Transform2D.IDENTITY.scaled(Vector2.ONE*.733)*plate,.035,0,WHITE)
					slab(PackedVector2Array([Vector2(-.23,-.127),Vector2(-.09,-.054),Vector2(0,.009),Vector2(.09,-.054),Vector2(.23,-.127)]),.045,0,IRON)
				elif kind=="alto_crossing":
					home()
					drum(Vector3(0,2.32,0),.036,.036,.79,METAL,8)
					_xf.origin = Vector3(0,3.015,.051)
					var plate := oval(0,0,.384,.384,28)
					_plate_back(plate)
					slab(plate,.021,.039,RED)
					slab(oval(0,0,.305,.305,28),.035,0,WHITE)
					for side in [-1,1]:
						var tint := RED if side<0 else IRON
						var x: float = side*.133
						cbox(Vector3(x,-.025,.049),Vector3(.201,.087,.015),tint)
						cbox(Vector3(x,.043,.049),Vector3(.153,.066,.015),tint)
						cbox(Vector3(x,.043,.061),Vector3(.121,.042,.012),WHITE)
						for dx in [-.065,.065]:
							cbox(Vector3(x+dx,-.083,.049),Vector3(.04,.04,.012),IRON)
			else:
				_words(mast,"P",0,0,0.45,0.57,WHITE)
		home()
	_commit_merged(mast)
	_models[model] = mast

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
