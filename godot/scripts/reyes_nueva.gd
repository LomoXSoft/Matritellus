extends Node
## Nueva meets Reyes Católicos. Distances along the avenue are positive towards
## Pajaritos, offsets positive on the Camino Hondo side of the junction.
const O := Vector2(226.6,-433)
const AXIS := Vector2(23.9,-46.4)
const Pines := preload("res://scripts/turleque.gd")
const TREES := [[8,-5.7,3,0.84],[13.75,-5.57,0,1.04],[21.75,-5.6,0,1.12],[28,-5.7,3,0.81],
	[34,-5.48,0,1.14],[40,-5.65,3,0.95],[45,-5.52,0,0.92],
	[16,7.27,3,0.83],[26,7.12,0,0.62],[41,8.35,3,0.76],
	[-18,5.35,0,0.86],[-25,4.96,3,0.77],[-31,4.84,0,1.22]]
# Match the tyre contact plane at rest, just below the asphalt.
const SHOULDER_Y := -0.037
const BAYS := [[9,-9.25,"panda",0xf4f4f0],[34,-9.35,"z15",0xf4f4f0],
	[32,5.33,"panda",0x26262b],[38,5.36,"cuatrolatas",0x41678c],[44,5.29,"panda",0x353934]]
var H
var next_bay := 0
var cooldown := 0.0

static func at(s: float,d: float) -> Vector2:
	var v := AXIS.normalized()
	return O+v*s-v.orthogonal()*d

static func plan() -> Dictionary:
	var grove := []
	for row in TREES:
		var p := at(row[0],row[1])
		grove.append([p.x,p.y,row[2],row[3],row[0]*0.55])
	var lamps := []
	for row in [[8.7,5.15],[35,7.45],[57,6.35],[-14.6,4.7]]:
		lamps.append([at(row[0],row[1]),AXIS.normalized().orthogonal()])
	var corner := at(1.94,-19)
	var turn := at(5.96,-14.92)
	var end := at(16.55,-15.0)
	var walls := [[Vector2(192.49,-448.43),corner],[corner,turn],[turn,end],[end,at(23.85,-15.05)]]
	# The brick backs on the south side follow the existing row of houses.
	var rear := [Vector2(306.15,-382.35),Vector2(289,-387.94),Vector2(277.46,-391.61),
		Vector2(258.13,-396.94),Vector2(241.42,-401.76),at(-21.95,7.84)]
	for i in rear.size()-1:
		walls.append([rear[i],rear[i+1],[2.5,2.94,3.54,2.65,2.48][i],"brick"])
	var centre := Vector2(289,-441)
	return {"id":"reyes_nueva","o":centre,"u":Vector2.RIGHT,"base":MapData.height(centre),
		"len":165.0,"h":3.0,"grove":grove,"fit_trees":Pines.fit_trees,"lamps":lamps,"walls":walls,
		"cleared":PackedVector2Array([walls[0][0],at(45,-16),at(58,7),Vector2(293,-482),
			Vector2(350,-475),Vector2(436,-473),Vector2(431,-458),Vector2(317,-394),
			Vector2(292,-395),at(-32,26),at(-34,3),O])}

# One car at a time near the player. These are ordinary usable cars.
func _process(dt: float) -> void:
	cooldown -= dt
	if cooldown>0:
		return
	cooldown = 0.32
	var g = H.W.get_parent()
	if g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	if g.player.p.distance_squared_to(O)<19600:
		park_next(g)

func park_next(g) -> void:
	if next_bay>=BAYS.size():
		return
	var bay: Array = BAYS[next_bay]
	next_bay += 1
	if next_bay==BAYS.size():
		set_process(false)
	var p := at(bay[0],bay[1])
	if g.player.p.distance_to(p)<3.0 or g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(p)<4.8):
		return
	var dir := AXIS.normalized()*(1 if bay[1]>0 else -1)
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup(bay[2],bay[3],p,atan2(dir.x,dir.y))
	car.park()
	g.cars.append(car)
# Use the same heightfield triangles as the asphalt. No new traffic segments
# or physical barriers across the two well-worn shortcuts.
func ribbon(points: PackedVector2Array,radius: float,offset: float,key: String,lift: float) -> void:
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in points.size():
		var p := points[i]
		var normal := -points[maxi(0,i-1)].direction_to(points[mini(points.size()-1,i+1)]).orthogonal()
		for side in [-1,1]:
			var jitter := 0.16*sin(i*1.72+side)+0.085*cos(i*3.35)
			var q: Vector2 = p+normal*(offset+side*(radius+jitter*minf(1.0,radius)))
			verts.append(Vector3(q.x,0,q.y))
		if i>0:
			var j := i*2
			idx.append_array(PackedInt32Array([j-2,j-1,j,j,j-1,j+1]))
	var faces: PackedVector3Array = H.W._drape(verts,idx,lift)[0]
	var origin := Vector3(H.o.x,H.base,H.o.y)
	for i in range(0,faces.size(),3):
		H.tri(faces[i]-origin,faces[i+1]-origin,faces[i+2]-origin,key,Vector3.UP)

func track(nodes: Array,width: float,lift: float,main := false) -> void:
	var line := PackedVector2Array()
	for i in nodes.size()-1:
		var a: Vector2 = nodes[i]
		var b: Vector2 = nodes[i+1]
		var n := ceili(a.distance_to(b)/1.9)
		for j in n:
			line.append(a.cubic_interpolate(b,nodes[maxi(0,i-1)],nodes[mini(nodes.size()-1,i+2)],float(j)/n))
	line.append(nodes[-1])
	ribbon(line,width+ (1.55 if main else 0.29),0,"rc_soil",lift)
	ribbon(line,width,0,"rc_sand",lift+0.003)
	for side in [-1,1]:
		ribbon(line,0.29 if main else 0.2,side*0.82,"rc_rut",lift+0.006)

func ground() -> void:
	for row in [["rc_soil",0xb59c80,"tierra"],["rc_sand",0xc3a883,"tierra"],["rc_rut",0xcfb695,"tierra"],
			["rc_sward",0x739547,"grass"],["rc_scrub",0xaaa16b,"grass"],["rc_needles",0x907048,"tierra"]]:
		H._mats[row[0]] = H.W._tmat(row[1],row[2],3.7)
		H._tools[row[0]] = H.Acc.new()
	H._ugena_floor(PackedVector2Array([at(3.43,-3.73),at(47.8,-3.73),at(47.8,-18),
		at(23.4,-15.65),at(5.98,-15.3),at(1.92,-19),at(0.7,-19)]),"rc_soil",SHOULDER_Y)
	H._ugena_floor(PackedVector2Array([at(-34,2.1),at(0,3.72),at(61,3.72),at(60,7.9),
		at(43,7.64),at(36,8.68),at(25,6.65),at(15,7.61),at(-8,9.3),at(-34,6.24)]),"rc_soil",SHOULDER_Y)
	H._ugena_floor(PackedVector2Array([at(5,6.56),at(15,6.9),at(22,6.37),at(32,7.43),at(39,7.29),
		at(49,7.66),Vector2(261,-471),Vector2(263,-454),Vector2(258,-436),Vector2(251,-430),
		Vector2(243,-430),Vector2(240,-431),Vector2(238,-432),Vector2(236,-433.8)]),"rc_sward",-0.015)
	H._ugena_floor(PackedVector2Array([Vector2(251,-435),Vector2(261,-472),Vector2(281,-478),
		Vector2(311,-472),Vector2(337,-468),Vector2(341,-449),Vector2(302,-421),Vector2(273,-419)]),"rc_scrub",-0.036)
	H._ugena_floor(PackedVector2Array([at(-1,5.45),at(-22,7),Vector2(241,-401),Vector2(277,-391),Vector2(305,-383),
		Vector2(314,-393),Vector2(298,-408),Vector2(291,-418),Vector2(259,-431)]),"rc_scrub",-0.035)
	# Small tufts and broken edges keep the transition between the dry
	# stubble and the green verge irregular. The tracks cover the patches.
	var rng := RandomNumberGenerator.new()
	rng.seed = 3188
	for band in [[Vector2(240,-437),Vector2(256,-462),4.7,"rc_sward"],
			[Vector2(255,-435),Vector2(265,-460),4.6,"rc_sward"],
			[Vector2(236,-424),Vector2(302,-404),3.7,"rc_sward"],
			[Vector2(240,-422),Vector2(296,-401),6.4,"rc_soil"],
			[Vector2(260,-440),Vector2(339,-462),8.0,"rc_soil"],
			[Vector2(269,-433),Vector2(318,-456),9.2,"rc_sward"]]:
		var axis: Vector2 = band[1]-band[0]
		for i in int(axis.length()*0.46):
			var p: Vector2 = band[0]+axis*rng.randf()+axis.normalized().orthogonal()*rng.randf_range(-band[2],band[2])
			var edge := PackedVector2Array()
			var radius := rng.randf_range(0.35,1.48)
			for j in 9:
				edge.append(p+Vector2.from_angle(j*TAU/9)*radius*rng.randf_range(0.45,1.34))
			H._ugena_floor(edge,band[3],-0.007 if band[3]=="rc_sward" else -0.009)
	for row in H.def.grove:
		var bed := PackedVector2Array()
		for i in 12:
			bed.append(Vector2(row[0],row[1])+Vector2.from_angle(i*TAU/12)*(1.12+0.21*sin(i*3.4+row[0])))
		H._ugena_floor(bed,"rc_needles",-0.002)
	H._ugena_floor(PackedVector2Array([at(-3,3.55),at(10,3.72),Vector2(241,-436),Vector2(250,-435),
		Vector2(250,-428),Vector2(237,-428)]),"rc_sand",0.007)
	track([Vector2(234,-431),Vector2(245,-426),Vector2(273,-409),Vector2(314,-393)],1.08,-0.001)
	track([Vector2(260,-471),Vector2(271,-457),Vector2(288,-442),Vector2(304,-423),Vector2(309,-416)],1.07,0.002)
	track([Vector2(309,-416.45),Vector2(321,-425),Vector2(346,-437),Vector2(380,-449),Vector2(417,-460),Vector2(436,-468)],1.24,0.004)
	track([Vector2(251.6,-435.72),Vector2(258,-439.25),Vector2(272,-443),Vector2(286,-446),Vector2(306,-454),
		Vector2(334,-463),Vector2(363,-468),Vector2(400,-468),Vector2(433,-469)],1.48,0.006)
	track([Vector2(245,-431.55),Vector2(251,-435),Vector2(256,-441),Vector2(259,-451),Vector2(260.4,-462),
		Vector2(259,-469),Vector2(254,-473),Vector2(249,-478)],1.79,0.009)
	track([Vector2(232.93,-432.44),Vector2(258.8,-430.2),Vector2(295.2,-421.9),Vector2(319.6,-412.3)],2.52,0.013,true)

# The two gates are closed. Their piers meet the existing perimeter at
# either end, leaving the full public shoulder outside.
func courtyard() -> void:
	var poles := []
	for i in H.def.walls.size():
		if H.def.walls[i].size()>2:
			H._turleque_wall(H.def.walls[i])
			continue
		var a: Vector2 = H.def.walls[i][0]
		var b: Vector2 = H.def.walls[i][1]
		var w := a.distance_to(b)
		H._yard_frame(a,b-a)
		var y: float = H._ground(w*0.5,0,[2.91,3.04,2.88,3.18][i]).y
		var holes := []
		var plaster := "r"+str([0xede2cb,0xe5cfb6,0xc0ad95,0xf6efde][i])
		var foot := 0x254686 if i==3 else 0xa8947b
		if i==1 or i==3:
			var width := 3.78 if i==1 else 3.38
			var x := (w-width)*0.5
			var top := y-0.18 if i==1 else y-0.41
			holes.append(Rect2(x,H.FOOT,width,top-H.FOOT))
			H._finca_door(x,width,top,0xb7bdbe if i==1 else 0x215633,i==3)
			for j in [x-0.36,x+width]:
				H.box(j,H.FOOT,-0.36,0.36,y-H.FOOT,0.44,"brick_orange" if i==1 else plaster)
				H.box(j-0.05,y,-0.41,0.46,0.09,0.54,0xbd966c)
			for j in [0.0,x+width]:
				H.box(j,H.FOOT,0.01,x,H._ground(j,0,0.53).y-H.FOOT,0.024,foot)
			if i==3:
				H._finca_meter(0.71)
				for j in 2:
					var z := 0.045
					var lo := Vector2(x+0.12+j*width*0.5,top-2.37)
					var hi := lo+Vector2(width*0.5-0.23,2.21)
					H._bar(lo,hi,z,0.054,0x153b27)
					H._bar(hi,lo,z,0.054,0x153b27)
		else:
			H._arroyo_wear(0,w,0.52,0.018,foot,19+i)
		H.wall(-0.04,w+0.04,H.FOOT,y,0.0,0.26,holes,plaster)
		H.box(-0.05,y,-0.31,w+0.1,0.098,0.36,0xa28868)
		if i!=1:
			var x := w-0.56
			H.box(x,y-0.42,-0.23,0.11,2.44,0.11,0x514333)
			poles.append([a+a.direction_to(b)*x+a.direction_to(b).orthogonal()*0.175,y+1.93])
	for i in poles.size()-1:
		var span: Vector2 = poles[i+1][0]-poles[i][0]
		H._yard_frame(poles[i][0],span)
		var prev := Vector2(0,poles[i][1])
		for j in range(1,9):
			var t := j/8.0
			var next := Vector2(t*span.length(),lerpf(poles[i][1],poles[i+1][1],t)-1.9*t*(1-t))
			H._bar(prev,next,0,0.027,0x34302d)
			H._bar(next,prev,0,0.027,0x34302d)
			prev = next

func draw(h) -> void:
	H = h
	name = "MargenesReyes"
	H.add_child(self)
	ground()
	courtyard()
	for p in [Vector2(246,-432),Vector2(265,-429),Vector2(285,-425),Vector2(304,-419)]:
		H.W.sin_muebles.append(Rect2(p-Vector2(11,7),Vector2(22,14)))
	for s in [8,20,32,44]:
		H.W.sin_muebles.append(Rect2(at(s,0)-Vector2(10,10),Vector2(20,20)))
	var dir := at(0,0)-at(0,-1)
	H.W.extra_props.append(["sign",at(1.13,-17.8),atan2(dir.x,dir.y),3])
	H._xf = Transform3D.IDENTITY
