extends Node
## West side of Ruiseñor, from Batalla del Salado to Don Juan de Austria.
## s runs north along the centre line, d towards the houses. The school
## has its own frame and its own gate on the opposite side.
const TEX := preload("res://scripts/texturas.gd")
const NORTH := Vector2(36.5,-69.0)
# Keep the diagonal from Don Juan de Austria to the benches open
# (survey 498), also when the new trees and street furniture are solid.
const GARDEN := [Vector2(732.52,314.43),Vector2(734.43,314.22),
	Vector2(737.79,306.65),Vector2(738.62,303.28),Vector2(739.31,298.14),
	Vector2(738.12,295.88),Vector2(734.95,295.46),Vector2(734.26,301.12),
	Vector2(733.60,306.08)]
const MOUTH := [Vector2(732.3,315.36), Vector2(742.97,316.97),
	Vector2(744.42,317.23),Vector2(745.85,317.40),Vector2(746.72,317.25)]
const SOUTH := [Vector2(732.92,322.61),Vector2(740.72,323.59),
	Vector2(741.55,324.06),Vector2(741.84,324.83),Vector2(741.52,325.98)]
const OLD := [Vector2(740,294.6),Vector2(741,310.9),Vector2(740.6,321.8),Vector2(753.2,296.6)]
# Resting wheels sit slightly below the road plane. Match the shoulder
# at Reyes Católicos, above the generated pavement at -0.06.
const STONE := -0.037
const BAYS := [[1,"panda",0xd6d9cd],[4,"z15",0xf4f3ea],[6,"cuatrolatas",0x46647a]]
const IRON := 0x505c60
var H
var next_bay := 0
var cooldown := 0.0

static func at(s: float,d: float) -> Vector2:
	var u := NORTH.normalized()
	return Vector2(767.4,287.1)+u*(s-39)+u.orthogonal()*d

static func replaces(p: Vector2) -> bool:
	return MapData.town=="" and OLD.has(p)

static func plan() -> Dictionary:
	var grove := []
	# Leave an open strip between the trees and the railing, and keep the
	# two ends of the crossing and the mouth of Don Juan de Austria clear.
	for i in 5:
		var q := at(3.0+6.4*i,4.61)
		grove.append([q.x,q.y,0,1.08+0.12*sin(i*2.7),i*1.63])
	for row in [[740.59,315.62,1.13],[735.93,314.11,1.05],[743.03,309.45,0.93],
			[746.24,303.95,1.16],[748.87,298.45,1.07],[751.54,293.44,0.99],
			[737.55,291.46,0.97],[740.06,324.94,1.17],[737.62,329.62,1.12],
			[735.29,334.16,1.18],[732.86,338.40,0.94],[730.67,342.68,0.85]]:
		grove.append([row[0],row[1],0,row[2],row[1]*0.37])
	var origin := Vector2(745,312)
	return {"id":"ruisenor","o":origin,"u":Vector2.RIGHT,"base":MapData.height(origin),
		"len":55.0,"h":3.0,"grove":grove,"fit_trees":fit_trees,
		"signs":[[Vector2(741.47,325.53),Vector2(-1,-0.13),"yield"]],
		"cleared":PackedVector2Array([Vector2(735.8,287.5),at(34,3.7),at(-31,3.7),
			Vector2(725.5,340.8),Vector2(732.1,322.6),Vector2(731.8,315.4)])}

# Reuse the town's breakable trees. Keep the extra height on the instance,
# including its saved standing pose after a collision.
static func fit_trees(world,first: int,grove: Array) -> void:
	for i in grove.size():
		var tree: Dictionary = world.tree_info[first+i]
		var row: Array = grove[i]
		if not tree.p.is_equal_approx(Vector2(row[0],row[1])):
			continue
		var stem: Transform3D = tree.xf_t
		var leaves: Transform3D = tree.xf_l
		var lean := Vector3(sin(row[4])*0.26,2.36+0.47*cos(row[4]),cos(row[4])*0.24)
		stem.basis.y += lean
		stem.origin += lean*0.5
		stem.basis.x *= 0.83
		stem.basis.z *= 0.83
		leaves.origin += lean+Vector3.UP*0.45
		leaves.basis = leaves.basis.scaled_local(Vector3(1.11,1.38,1.15))
		tree.xf_t = stem
		tree.xf_l = leaves
		tree.tm.set_instance_transform(tree.ti,stem)
		tree.lm.set_instance_transform(tree.leaf_i,leaves)

static func bay_centre(index: int) -> Vector2:
	return at(3.55+3.2*index,7.53)

func park_next(g) -> void:
	if next_bay>=BAYS.size():
		return
	var spec: Array = BAYS[next_bay]
	next_bay += 1
	if next_bay==BAYS.size():
		set_process(false)
	var p := bay_centre(spec[0])
	if g.player.p.distance_to(p)<3.0 or g.cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(p)<4.8):
		return
	var dir := at(-2.1,5.2)-at(0.0,0.0)
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup(spec[1],spec[2],p,atan2(dir.x,dir.y))
	car.park()
	g.cars.append(car)

func _process(dt: float) -> void:
	cooldown -= dt
	if cooldown>0:
		return
	cooldown = 0.4
	var g = H.W.get_parent()
	if g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	if g.player.p.distance_squared_to(H.o)<14400:
		park_next(g)

func patch(points: Array,key,lift: float) -> void:
	H._ugena_floor(PackedVector2Array(points),key,lift)

func stripe(a: Vector2,b: Vector2,width: float,key,lift: float) -> void:
	var v := a.direction_to(b).orthogonal()*width*0.5
	patch([a+v,b+v,b-v,a-v],key,lift)

func paving() -> void:
	var stone := TEX.mat("stone_wall@2.9",Color(0.95,0.97,1.0),false)
	stone.normal_enabled = false
	H._mats["rui_stone"] = stone
	H._tools["rui_stone"] = H.Acc.new()
	H._mats["rui_soil"] = H.W._tmat(0x89664b,"earth",1.6)
	H._tools["rui_soil"] = H.Acc.new()
	# The road data stops at the last house. Only link the asphalt,
	# without adding a traffic node inside the school crossing.
	patch(MOUTH+[at(2.85,3.54),at(-7.3,3.55)]+reversed_points(SOUTH),"asfalto",0.005)
	patch(MOUTH+[at(3.15,3.76),at(33.07,3.76),Vector2(735.83,287.81),
		Vector2(734.22,301.06),Vector2(733.60,306.1)],"rui_stone",STONE)
	patch(SOUTH+[at(-7,3.76),at(-30.8,3.76),Vector2(727.50,342.15),
		Vector2(730.0,338.5),Vector2(731.2,329.5),Vector2(732.88,323.5)],"rui_stone",STONE)
	for kerb in [MOUTH,SOUTH]:
		for i in kerb.size()-1:
			var a: Vector2 = kerb[i]
			var b: Vector2 = kerb[i+1]
			var v := a.direction_to(b).orthogonal()*(1.07 if kerb==MOUTH else -1.07)
			stripe(a+v*0.5,b+v*0.5,1.08,"solado",0.019)
			stripe(a,b,0.16,0xcac1ae,0.027)
	stripe(at(3.16,3.81),at(33,3.81),0.16,0xcbc1aa,0.006)
	stripe(at(-7,3.81),at(-30.65,3.81),0.16,0xcbc1aa,0.006)
	for i in 9:
		var s := 3.0+i*3.2
		stripe(at(s,5.0),at(s-2.1,10.2),0.105,0xeee7d2,STONE+0.009)
	stripe(at(0.9,10.2),at(26.5,10.2),0.12,0xe6dfcd,STONE+0.009)
	for row in H.def.grove:
		var q := Vector2(row[0],row[1])
		var u := NORTH.normalized()*0.61
		var v := u.orthogonal()
		patch([q-u-v,q-u+v,q+u+v,q+u-v],0xc7b6a1,STONE+0.015)
		u *= 0.85
		v *= 0.85
		patch([q-u-v,q-u+v,q+u+v,q+u-v],"rui_soil",STONE+0.021)
	patch(GARDEN,"rui_soil",0.185)

func reversed_points(points: Array) -> Array:
	var copy := points.duplicate()
	copy.reverse()
	return copy

func railing() -> void:
	# The house itself closes the back. Follow the grade in short spans.
	for i in 6:
		var a: Vector2 = GARDEN[i]
		var b: Vector2 = GARDEN[i+1]
		var length := a.distance_to(b)
		var count := ceili(length/1.76)
		var width := length/count
		H._yard_frame(a,b-a)
		for j in count:
			var x := j*width
			var y: float = H._ground(x+width*0.5,0,0.38).y
			H.box(x-0.035,y-0.64,-0.13,width+0.07,0.64,0.26,0xd4b696)
			H.box(x-0.042,y,-0.151,width+0.084,0.064,0.302,0xf1dfc5)
			H.box(x-0.025,y+0.055,-0.034,0.05,0.88,0.068,IRON)
			for k in [0.14,0.88]:
				H.box(x-0.032,y+k,-0.024,width+0.064,0.038,0.048,IRON)
			var n := ceili(width/0.145)
			for k in range(1,n):
				H.box(x+k*width/n-0.012,y+0.15,-0.012,0.024,0.75,0.024,IRON)
	H._xf = Transform3D.IDENTITY

func palm(p: Vector2) -> void:
	var local: Vector2 = p-H.o
	var base := Vector3(local.x,MapData.height(p)-H.base,local.y)
	for i in 11:
		var a := Vector2.from_angle(i*TAU/11)
		var b := Vector2.from_angle((i+1)*TAU/11)
		var u := Vector3(a.x,0,a.y)
		var v := Vector3(b.x,0,b.y)
		H.quad(base+u*0.26,base+v*0.26,base+v*0.18+Vector3.UP*3.82,
			base+u*0.18+Vector3.UP*3.82,0x806044,u)
	for i in 36:
		var a := Vector2.from_angle(i*2.40)
		var radial := Vector3(a.x,0,a.y)
		var side := Vector3(-a.y,0,a.x)
		var centre := base+Vector3.UP*3.68
		var height := 1.36-0.061*i
		var tip := centre+radial*(1.45+0.49*sin(i*1.65))+Vector3.UP*(height-0.33)
		var mid := centre.lerp(tip,0.6)+Vector3.UP*0.63
		var hue: int = [0x538235,0x739637,0x3e703b,0x66863a][i%4] if i<30 else 0x937134
		for s in [-1,1]:
			var edge: Vector3 = mid+side*(s*0.31)-Vector3.UP*0.12
			var normal: Vector3 = (Vector3.UP+side*(0.46*s)).normalized()
			H.tri(centre,mid,edge,hue,normal)
			H.tri(mid,tip,edge,hue,normal)

func planting() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31856
	var garden := PackedVector2Array(GARDEN)
	for i in 126:
		var q := Vector2(rng.randf_range(733,740),rng.randf_range(295.8,314))
		if not Geometry2D.is_point_in_polygon(q,garden):
			continue
		var clear := INF
		for j in garden.size():
			var nearest := Geometry2D.get_closest_point_to_segment(q,garden[j-1],garden[j])
			clear = minf(clear,nearest.distance_to(q))
		if clear<0.44:
			continue
		var local: Vector2 = q-H.o
		var y: float = MapData.height(q)-H.base
		var h := rng.randf_range(0.38,1.01)
		var c := Vector3(local.x,y+0.14+h*0.68,local.y)
		var radius := minf(0.83,clear-0.12)
		H._ugena_ivy(c,Vector3(radius,h,radius*0.93),[0x345f38,0x477333,0x648436,0x36694a,0x658042][i%5])
		if i%6==0 and clear>0.62:
			H._ugena_ivy(c+Vector3(0.27,h*0.88,0.06),Vector3(0.16,0.12,0.17),0xd97545)
	palm(Vector2(736.77,300.54))

func draw(h) -> void:
	H = h
	name = "PlazoletaRuisenor"
	H.add_child(self)
	paving()
	railing()
	planting()
	H._xf = Transform3D.IDENTITY
	H.W.extra_props.append(["noparking",Vector2(740.04,316.19),-0.19,1])
	H.W.extra_props.append(["bench",Vector2(740.91,306.64),1.18,0])
	H.W.extra_props.append(["bench",Vector2(741.58,299.24),1.61,0])
	H.W.extra_props.append(["bin",Vector2(741.96,304.78),0.0,0])
	for s in [-22,-11,0,11,22,29]:
		H.W.sin_muebles.append(Rect2(at(s,8.0)-Vector2(7.5,6.8),Vector2(15,13.6)))
