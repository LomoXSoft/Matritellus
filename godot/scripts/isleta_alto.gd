extends RefCounted
## Arroyuelo Alto and Constitución, November 2024. The two road ribbons
## leave a triangle of random paving between them. Its real kerb is inset
## from the markings, with plain aggregate between the three posts.
const Parts = preload("res://scripts/parts.gd")
const HAND := ["alto_42","alto_44","alto_46","alto_48","alto_50","alto_51","alto_53","alto_55","alto_57","alto_61",
	"constitucion_91","constitucion_89b","constitucion_89","constitucion_87","constitucion_85","constitucion_83","constitucion_81"]
const GUIDE := Vector2(34.15,-504.9)
const PAIR := Vector2(32.87,-499.07)
const STOP := Vector2(35.85,-499.25)
# Kerbs run in street order. The first and last points meet the adjoining
# shopfronts. The sweep outside the red garage leaves the door on the walk.
const WEST := [Vector2(12.37,-460.91),Vector2(12.83,-461.12),Vector2(13.13,-461.54),
	Vector2(19.99,-478.59),Vector2(22.9,-486.2),Vector2(23.05,-486.95),
	Vector2(24.08,-496.2),Vector2(25.02,-503.6),Vector2(25.71,-515.87),
	Vector2(28.18,-527.42)]
const EAST := [Vector2(5.83,-432.04),Vector2(14.4,-451.04),Vector2(16.82,-456.39),
	Vector2(18.57,-460.23),Vector2(22.13,-468.53),Vector2(26.79,-485.94),
	Vector2(27.01,-486.47),Vector2(27.38,-486.84),Vector2(27.95,-487.04),
	Vector2(31.19,-487.12),Vector2(36.43,-487.24),Vector2(36.94,-487.18),
	Vector2(37.36,-486.96),Vector2(37.68,-486.59),Vector2(37.89,-486.06),
	Vector2(47.84,-440.55),Vector2(48.49,-436.84),Vector2(49.77,-427.51),
	Vector2(50.56,-424.26),Vector2(52.49,-414.64),Vector2(52.61,-411.94),Vector2(52.4,-410.34)]
const WALK := Vector2(37.37,-485.61)
const PARKING := Vector2(38.24,-481.13)
const AVENUE := Vector2(.2136,.97694)
# Stations along the kerb. The green gate and the row of garage doors
# beyond the last tree have to stay accessible.
const TREES := [[-484.47,.62],[-479.27,.83],[-474.68,.74],[-469.39,.87],
	[-464.37,.78],[-459.32,.81],[-454.75,.71],[-449.52,.83],[-444.57,.82],[-441.01,.71]]
static func trunk(z: float) -> Vector2:
	return Vector2(37.89+(z+486.06)*AVENUE.x/AVENUE.y-.69,z)

const ISLAND := [Vector2(33.81,-506.82),Vector2(33.94,-507.03),Vector2(34.13,-507.09),
	Vector2(34.32,-507.01),Vector2(34.44,-506.82),Vector2(36.51,-499.29),
	Vector2(36.52,-498.98),Vector2(36.39,-498.75),Vector2(36.08,-498.62),
	Vector2(32.48,-498.26),Vector2(32.15,-498.32),Vector2(31.95,-498.55),
	Vector2(31.91,-498.87)]
var world
var paint := PackedVector3Array()
var ink := PackedColorArray()

# Use the existing paving shader with a single orientation for the whole
# apron. The street atlas switches streets in the middle of this corner.
func _paving(checked: bool, code := 238) -> Material:
	return paving_at(world,checked,code,Vector2(0,-536))

static func paving_at(w,checked: bool,code: int,origin: Vector2) -> Material:
	var stone: StandardMaterial3D = w._tmat(0xdcd5c8,"pavement",2.0)
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mat: Material = w.AspectoS.paving(stone)
	if mat is ShaderMaterial:
		mat = mat.duplicate()
		var plan := Image.create_empty(78,200,false,Image.FORMAT_R8)
		plan.fill(Color((float(code) if checked else 22.0)/255.0,0,0))
		mat.set_shader_parameter("origin",origin)
		mat.set_shader_parameter("plan",ImageTexture.create_from_image(plan))
	return mat

func _sheet(label: String,polys: Array,mat: Material,lift: float) -> void:
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for outline in polys:
		var poly := PackedVector2Array(outline)
		var ids := Geometry2D.triangulate_polygon(poly)
		assert(not ids.is_empty(),label)
		for i in ids:
			idx.append(i+v.size())
		for pt in poly:
			v.append(Vector3(pt.x,0,pt.y))
	var laid: Array = world._drape(v,idx,lift)
	if mat is StandardMaterial3D:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	preload("res://scripts/aceras_esquinas.gd")._lay(world,label,laid[0],laid[1],mat,0.0)
	var node: MeshInstance3D = world.get_child(-1)
	MapData.slabs_add(node.mesh,node.transform)

func _quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,key: int) -> void:
	paint.append_array(PackedVector3Array([a,b,c,a,c,d]))
	var col := Parts.col(key)
	for i in 6:
		ink.append(col)

func _stripe(a: Vector2,b: Vector2,width: float) -> void:
	var n := a.direction_to(b).orthogonal()*width*.5
	_quad(MapData.at(a-n,.022),MapData.at(b-n,.022),MapData.at(b+n,.022),MapData.at(a+n,.022),0xebe6d7)

# Mitre each pair of edges, including the last joint round the tip.
func _kerb(line: Array,closed: bool,side: float,yellow_from := -1,yellow_to := -1,stripe := true) -> void:
	var inner := PackedVector2Array()
	var width := .205 if closed else .162
	var z := .066 if closed else .054
	var count := line.size()
	for i in count:
		var a: Vector2 = line[i]
		var first: Vector2 = line[i-1].direction_to(a)
		var next := a.direction_to(line[(i+1)%count])
		if not closed and i==0:
			first = next
		if not closed and i==count-1:
			next = first
		inner.append(a+(first+next).orthogonal()*side*width/(1.0+first.dot(next)))
	var dist := 0.0
	for i in range(count if closed else count-1):
		var j := (i+1)%count
		var a: Vector2 = line[i]
		var b: Vector2 = line[j]
		var length := a.distance_to(b)
		var steps := ceili(length/(.61 if closed else .93))
		for k in steps:
			var u := float(k)/steps
			var v := float(k+1)/steps
			var key := 0xb7afa2
			if i>=yellow_from and i<=yellow_to:
				key = 0xd8a33a
			if closed:
				key = 0xb83f34 if int(dist/.57)%2==0 else 0xede8d9
			elif stripe and a.x<28.0 and (a.y > -495 or a.y < -502) and int(dist/.91)%7 in [1,2,3]:
				key = 0xd59f48
			var p := MapData.at(a.lerp(b,u),z)
			var q := MapData.at(a.lerp(b,v),z)
			var r := MapData.at(inner[i].lerp(inner[j],v),z)
			var s := MapData.at(inner[i].lerp(inner[j],u),z)
			_quad(p,q,r,s,key)
			_quad(p,p-Vector3.UP*.135,q-Vector3.UP*.135,q,key)
			_quad(r,r-Vector3.UP*.025,s-Vector3.UP*.025,s,key)
			dist += length/steps

# The square tree pits use the same axes as the rows of chequered tiles.
# One batch with the kerb, with normal breakable trees in the town grid.
func _trees() -> void:
	var u := AVENUE
	var n := u.orthogonal()
	for i in TREES.size():
		var p := trunk(TREES[i][0])
		_square(p,u,n,.495,.046,0x985442)
		_square(p,u,n,.368,.052,0x653f2d)
		world._tree_add(p.x,p.y,4,TREES[i][1],atan2(u.x,u.y))
		var tree: Dictionary = world.tree_info.back()
		var stem: Transform3D = tree.xf_t
		var leaves: Transform3D = tree.xf_l
		var lean := Vector3(.085*cos(i*4.2),0,.19*sin(i*2.7+.3))
		stem.basis.x *= .62
		stem.basis.z *= .62
		stem.origin += lean*.45
		stem.basis.y += lean
		leaves.origin += lean
		tree.xf_t = stem
		tree.xf_l = leaves

func _square(p: Vector2,u: Vector2,n: Vector2,r: float,y: float,key: int) -> void:
	_quad(MapData.at(p-(u+n)*r,y),MapData.at(p+(u-n)*r,y),
		MapData.at(p+(u+n)*r,y),MapData.at(p+(n-u)*r,y),key)

func build(w) -> void:
	world = w
	# Recover the asphalt between the old and new kerbs. Keep the paint
	# at its normal level, including the two adjacent zebra crossings.
	_sheet("FirmeAlto",[
		[Vector2(34,-511.1),Vector2(37.94,-497.42),Vector2(30.77,-496.84)],
		[Vector2(23.96,-496.2),Vector2(24.55,-504),Vector2(25.51,-516),Vector2(27.3,-527.6),
		Vector2(30.6,-527.6),Vector2(27.2,-496.2)],
		[Vector2(26.75,-485.85),Vector2(29.46,-490.97),Vector2(39.57,-491.41),
		Vector2(51.44,-441),Vector2(54.22,-411.04),Vector2(51.96,-410.75),Vector2(50.51,-420.46),
		Vector2(47.32,-440.55),Vector2(37.44,-485.89),Vector2(29.1,-486.18)]],w._tmat(0x77727a,"asphalt",3.0),.008)
	_sheet("RefugioAlto",[ISLAND],w._tmat(0xc9bca5,"tierra",2.6),.04)
	_kerb(ISLAND,true,-1.0)
	# Paint outside the kerb, with two tapering hatches at the south end.
	var corner := Vector2(31.04,-496.63)
	_stripe(Vector2(34,-509.4),corner,.103)
	_stripe(corner,Vector2(37.59,-498.02),.103)
	_stripe(Vector2(34,-509.4),Vector2(37.59,-498.02),.103)
	_stripe(Vector2(31.38,-497.88),Vector2(32.22,-496.91),.27)
	_stripe(Vector2(32.54,-498.02),Vector2(33.17,-497.13),.24)
	var west := WEST.duplicate()
	west.append_array([Vector2(22.84,-527.52),Vector2(23.32,-515.88),Vector2(23.64,-502.13),
		Vector2(22.96,-495.92),Vector2(21.93,-486.69),Vector2(18.99,-478.89),Vector2(12.03,-461.1)])
	var east := EAST.slice(0,10)
	east.append_array([Vector2(31.1,-486.1),Vector2(27.87,-486.08),Vector2(23.19,-468.21),Vector2(6.65,-431.67)])
	var apron := EAST.slice(9)
	apron.append_array([Vector2(51.07,-410.34),Vector2(51.39,-411.92),Vector2(50.91,-414.09),Vector2(45.01,-441.18),Vector2(41.33,-458.06),
		Vector2(38.88,-464.78),Vector2(31.1,-486.1)])
	# Outside the car park on the opposite bank, join the last bay to
	# the pavement on Nueva. The parking surface itself sits at +.055.
	var nueva := [Vector2(46.43,-497.34),Vector2(54.99,-494.49),Vector2(54.89,-495.98),
		Vector2(54.29,-499.61),Vector2(52.62,-499.35),Vector2(52.74,-498.48)]
	_sheet("AcerasAlto",[west,east,nueva],_paving(false),.035)
	_sheet("DameroAlto",[apron],_paving(true),.037)
	_kerb(WEST,false,1.0)
	_kerb(EAST,false,-1.0)
	_trees()
	preload("res://scripts/cruce_real.gd").pave(self)
	preload("res://scripts/real_travesias.gd").pave(self)
	preload("res://scripts/real_madrid.gd").pave(self)
	preload("res://scripts/real_hasta_palo.gd").pave(self)
	preload("res://scripts/real_colon.gd").pave(self)
	var idx := PackedInt32Array()
	for i in paint.size():
		idx.append(i)
	w._flat(paint,idx,0xffffff,0.0,ink)
	var edge: MeshInstance3D = w.get_child(-1)
	edge.name = "BordillosAlto"
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	edge.visibility_range_end = 210.0
