extends "res://scripts/obra.gd"
## Side yard off Curtidores. +z goes north along the nave, +x is the
## driver's left. The lorry ramp, apron and return share one solid profile.
const START := Vector2(335.65, -1833.32)
const AXIS := Vector2(-0.1029, -0.9946917)
const LEFT := Vector2(AXIS.y, -AXIS.x)
const BAY := 2.25
const OUTER := 6.95
const WALL := -5.10 # cur_1's flank runs from -5.05 to -5.09
const UP := 9.0
const FORK := 29.0
const RUN := 5.5
const RISE := 0.91
const DOWN := 9.0
const FLOWER := 5.3
const ID := "muelle_curtidores"

var bloom: Dictionary
var reveal: Node3D
var props
var lip := START + AXIS * (FORK + RUN)

static func point_at(x: float, z: float) -> Vector2:
	return START + LEFT*x + AXIS*z

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "MuelleCurtidores"
	props.add_child(self)
	level = MapData.height(START) + 1.07
	face(START, START + LEFT*10.0, level)
	var low := MapData.height(point_at(-BAY,0)) - level - MapData.DRAWN_EARTH - .01
	var end := MapData.height(point_at(BAY,FORK+DOWN)) - level - MapData.DRAWN_EARTH - .01
	# Ease the break of slope at either end of the apron.
	_slab(-BAY, OUTER, 0, UP-3, low, -.19)
	_slab(-BAY, OUTER, UP-3, UP, -.19, 0)
	_slab(WALL, OUTER, UP, FORK, 0, 0)
	_slab(BAY, OUTER, FORK, FORK+3, 0, -.16)
	_slab(BAY, OUTER, FORK+3, FORK+DOWN, -.16, end)
	_slab(-BAY, BAY, FORK, FORK+RUN, 0, 0, false)
	_plate()
	_dress(low,end)
	home()
	_front()
	_ruts()
	_commit()
	_saffron()

# Only the metal loading plate above the last bay is a motorcycle jump.
func _slab(a: float,b: float,z0: float,z1: float,y0: float,y1: float,walk := true) -> void:
	var points := [
		Vector3(a,y0,z0), Vector3(b,y0,z0), Vector3(b,y1,z1), Vector3(a,y1,z1)]
	var poly := PackedVector2Array()
	var hull := []
	var bottom := -1.6
	for i in 4:
		var p: Vector3 = points[i]
		var q: Vector3 = points[(i+1)%4]
		var u := Vector3(p.x,bottom,p.z)
		var v := Vector3(q.x,bottom,q.z)
		var d := q-p
		quad(p,q,v,u,"granite",Vector3(d.z,0,-d.x).normalized())
		# Overlap adjoining solids by a centimetre. At z=-1865 a ray on
		# an exact butt joint can otherwise go straight between two hulls.
		var seam := Vector3.ZERO
		if p.z==z0 and z0>0:
			seam.z = -.01
		if p.z==z1 and z1<FORK:
			seam.z = .01
		if p.x==BAY and a==BAY and p.z<=FORK+RUN:
			seam.x = -.01
		hull.append(_xf*(p+seam))
		hull.append(_xf*(u+seam))
		poly.append(point_at(p.x,p.z))
	_hull(hull)
	var pitch := (y1-y0)/(z1-z0)
	quad(points[0],points[1],points[2],points[3],"granite",Vector3(0,1,-pitch).normalized())
	if walk:
		_floor(poly, a,b,z0,z1,y0,y1)

func _floor(poly: PackedVector2Array,a: float,b: float,z0: float,z1: float,y0: float,y1: float) -> void:
	var centre := point_at((a+b)*.5,(z0+z1)*.5)
	var deck := {"o":centre,"poly":poly,"r2":centre.distance_squared_to(poly[0])+0.1,
		"top":level+(y0+y1)*.5,"grad":AXIS*((y1-y0)/(z1-z0))}
	if z0==0 or z1==FORK+DOWN:
		deck["pisa"] = _toe
	MapData.decks.append(deck)

# The toe vanishes into slightly sloping earth. A wheel ray hits whichever
# surface is higher, so the pedestrian and the motorcycle must do so too.
static func _toe(deck: Dictionary,p: Vector2) -> float:
	return maxf(MapData.height(p),deck.top+(p-deck.o).dot(deck.grad))

func _plate() -> void:
	var mid := point_at(0,FORK+RUN*.5)
	var yaw := atan2(AXIS.x,AXIS.y)
	var wedge: StaticBody3D = props._wedge(BAY*2,RUN,RISE)
	wedge.transform = Transform3D(Basis(Vector3.UP,yaw),Vector3(mid.x,level,mid.y))
	add_child(wedge)
	props.ramps.append({"p":mid,"h":yaw,"body":wedge,"width":BAY*2,"length":RUN,"height":RISE,"muelle":true})
	_floor(PackedVector2Array([point_at(-BAY,FORK),point_at(BAY,FORK),point_at(BAY,FORK+RUN),point_at(-BAY,FORK+RUN)]),
		-BAY,BAY,FORK,FORK+RUN,0,RISE)
	var prev := _xf
	_xf = _xf.translated_local(Vector3(0,0,FORK)).rotated_local(Vector3.RIGHT,-atan2(RISE,RUN))
	var span := Vector2(RUN,RISE).length()
	box(-BAY,-.14,0,BAY*2,.14,span,0x4c6066)
	for s: float in [-1,1]:
		var edge := s*(BAY-.08)
		box(edge-.08,-.2,0,.16,.22,span,0x2d4951)
		for j in 7:
			box(edge-.071,.021,j*.78+.12,.142,.006,.42,0xd7b35c)
		box(s*.78-.32,.003,.05,.64,.005,span-.1,0x798486)
	for j in 19:
		box(-BAY+.17,.009,.18+j*.28,BAY*2-.34,.012,.026,0x93a09c)
	_xf = prev
	for s: float in [-1,1]:
		for i in 3:
			var z := 2.3+i*1.5
			box(s*(BAY-.18)-.08,0,FORK+z,.16,z*RISE/RUN-.1,.18,0x47565a)
		bar(Vector3(s*(BAY-.18),.02,FORK+3.45),Vector3(s*(BAY-.18),.7,FORK+5.23),.08,.08,0x615649)
	box(-BAY,0,FORK+RUN-.15,BAY*2,RISE-.11,.14,0x2f434a)

# The two galvanized tracks continue into the leveller's bay. The other
# side stays in plain concrete right down to the yard.
func _dress(low: float,end: float) -> void:
	for x: float in [-.79,.79]:
		for row in [[0.9,low*.85-.19*.15,UP-3,-.19],[UP-3,-.19,UP,0]]:
			bar(Vector3(x,row[1]+.006,row[0]),Vector3(x,row[3]+.006,row[2]),.57,.013,0x829092)
		for j in 17:
			var z := 1.15+j*.45
			var y := lerpf(low,-.19,z/(UP-3)) if z<UP-3 else -.19*(UP-z)/3
			box(x-.265,y+.012,z,.53,.013,.046,0x55626a)
	for z in [UP,14,19,24,FORK]:
		box(-BAY,.003,z-.018,OUTER+BAY,.004,.036,0x837f73)
	for x in [-BAY,OUTER-.13]:
		bar(Vector3(x+.06,low+.01,0),Vector3(x+.06,-.18,UP-3),.12,.012,0xc3a571)
		bar(Vector3(x+.06,-.18,UP-3),Vector3(x+.06,.01,UP),.12,.012,0xc3a571)
		box(x,.006,UP,.12,.008,FORK-UP,0xd3b174)
	for x in [BAY+.08,OUTER-.08]:
		bar(Vector3(x,.01,FORK),Vector3(x,-.15,FORK+3),.12,.012,0xd3b174)
		bar(Vector3(x,-.15,FORK+3),Vector3(x,end+.01,FORK+DOWN),.12,.012,0xd3b174)
	for j in 5:
		box(BAY-.06,.008,FORK-1.6-j*1.95,.11,.008,1.08,0xd0b47e)
	# Rubber fenders where a van would reverse up to the loading edge.
	for z in [10.2,13.4,17.1,20.3,24.5,27.7]:
		box(OUTER,-.67,z,.11,.61,.32,0x373636)
		box(OUTER+.11,-.19,z+.02,.009,.08,.28,0xc79849)
	# A row of pale vertical ribs breaks up the existing blank flank.
	for j in 7:
		var z := 3.08+j*5.63
		box(WALL-.23,-1.47,z,.4,8.35,.17,0xb3b6b6)
	for z in [12.4,23.7]:
		box(WALL-.07,0,z,.23,3.55,3.75,0x475359)
		box(WALL+.16,.04,z+.12,.035,3.33,3.51,0x8c999a)
		for j in 13:
			box(WALL+.197,.18+.252*j,z+.12,.018,.025,3.51,0x627276)
		box(WALL+.12,3.53,z-.16,.52,.11,4.07,0x536063)
		for i in [0,1]:
			var edge: float = z+.08+i*3.59
			box(WALL+.16,0,edge,.1,.97,.11,0xc5994a)
			for k in 3:
				box(WALL+.26,.12+.29*k,edge,.01,.13,.11,0x3e403d)
	for pair in [[10.5,4],[17.7,6],[19.1,2],[27.6,4]]:
		_pallets(-3.64,pair[0],pair[1])

func _pallets(x: float,z: float,n: int) -> void:
	for i in n:
		var y := i*.15
		for j in 3:
			box(x-.54+j*.48,y,z-.5,.13,.12,1,0x8d6645)
		for j in 5:
			box(x-.58,y+.12,z-.5+j*.21,1.16,.03,.16,0xb89062 if (i+j)%3 else 0xcda577)
	solid(_xf*Vector3(x,n*.075,z),Vector3(1.16,n*.15,1),_xf.basis.get_euler().y)

func _front() -> void:
	# Leave most of the plot wild. A sliding gate pulled back inside the
	# fence makes the single wide opening legible from a moving vehicle.
	_mats["net"] = preload("res://scripts/ortega.gd")._alambre()
	var a := Vector2(305.3,-1827.45)
	var b := Vector2(340.74,-1833.12)
	var u := (b-a).normalized()
	var corner := b-u*2.35
	var gap := corner-u*11.3
	_fence(a,gap)
	_fence(corner,b)
	var shift := Vector2(u.y,-u.x)*.21
	_fence(gap+shift-u*11.32,gap+shift+u*.16,true)
	for q in [gap,corner]:
		var p := MapData.at(q)
		box(p.x-.082,p.y-.25,p.z-.082,.164,2.07,.164,0x485c5d)
		for j in 3:
			box(p.x-.087,p.y+.51+j*.3,p.z-.087,.174,.11,.174,0xd9b363)
	# Mark the existing map boundary, leaving 32 m of runoff past the lip.
	_fence(Vector2(318.5,MapData.zmin),Vector2(350.5,MapData.zmin))

# Two irregular tyre marks lead around the end of the apron to the gate.
# They follow the drawn dirt, well below the physical floor.
func _ruts() -> void:
	_mats["dust"] = W._tmat(0x94683f,"tierra",3.3)
	var centre := PackedVector2Array([Vector2(0,43.0),Vector2(.1,46.6)])
	for i in 17:
		var angle := PI*i/16.0
		centre.append(Vector2(6.6-6.6*cos(angle),49.2+7.7*sin(angle)))
	centre.append_array(PackedVector2Array([Vector2(13.3,44),Vector2(13.1,39),Vector2(12.7,34),
		Vector2(12.3,29),Vector2(12.3,24),Vector2(12.0,19),Vector2(11.9,14),Vector2(11.55,9),
		Vector2(10.7,5.1),Vector2(9.2,2.4),Vector2(7.7,.7),Vector2(6.1,-.9),Vector2(5.2,-2.35)]))
	for s: float in [-1,1]:
		var last_a: Vector3
		var last_b: Vector3
		for i in centre.size():
			var d := (centre[mini(i+1,centre.size()-1)]-centre[maxi(i-1,0)]).normalized().orthogonal()
			var w := .03 if i==0 or i==centre.size()-1 else .185+.042*sin(i*3.1+s)
			var a := centre[i]+d*(s*.84-w)
			var b := centre[i]+d*(s*.84+w)
			var p := MapData.at(point_at(a.x,a.y),-MapData.DRAWN_EARTH+.018)
			var q := MapData.at(point_at(b.x,b.y),-MapData.DRAWN_EARTH+.018)
			if i>0:
				quad(last_a,last_b,q,p,"dust",Vector3.UP)
			last_a = p
			last_b = q

# Two outdoor batches using the same mesh, material and distance as normal
# vegetation. The cemetery's large indoor exclusion reaches across this lot.
static func verge(garden,meshes: Array,mat: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3112
	var bushes := []
	var grass := []
	for q in [Vector2(308,-1832),Vector2(312,-1831),Vector2(312,-1851),Vector2(314,-1854),
			Vector2(314,-1861),Vector2(318,-1896),Vector2(339,-1897),Vector2(346,-1898)]:
		for j in 4:
			var c: Vector2 = q + Vector2.from_angle(j*2.4)*rng.randf_range(.4,1.3)
			var sc := rng.randf_range(1.05,2.7)
			bushes.append(Transform3D(Basis(Vector3.UP,j).scaled(Vector3.ONE*sc),MapData.at(c,-.27)))
	# Keep the turning circle, the informal return lane and the road clear.
	for i in 265:
		var p := Vector2(rng.randf_range(306,324),rng.randf_range(-1870,-1831))
		if i<82:
			p = Vector2(rng.randf_range(318,349),rng.randf_range(-1899,-1893))
		elif i<142:
			p = Vector2(rng.randf_range(306,326),rng.randf_range(-1833,-1830))
		var off := (p-START).dot(LEFT)
		if p.x<305.6+(-1830-p.y)*.15 or p.y> -1828.3-(p.x-305)*.16 or (off<15 and p.y< -1834 and p.y> -1890):
			continue
		var sc := rng.randf_range(.27,.68)
		grass.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3.ONE*sc),MapData.at(p,-.20)))
	preload("res://scripts/cubiertas_curtidores.gd").plot_verge(rng,grass,bushes)
	for kind in [0,2]:
		var plants: Array = grass if kind==0 else bushes
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[kind]
		mm.instance_count = plants.size()
		for i in plants.size():
			mm.set_instance_transform(i,plants[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		garden.add_child(mi)
		garden.plant_range(mi)

func _fence(a: Vector2,b: Vector2,gate := false) -> void:
	var p := MapData.at(a,-MapData.DRAWN_EARTH)
	var q := MapData.at(b,-MapData.DRAWN_EARTH)
	var n := maxi(1,roundi(p.distance_to(q)/3))
	var tall := 1.56 if gate else 1.39
	var iron := 0x526263 if gate else 0x92928a
	var w := p.distance_to(q)/.44
	var rise := Vector3.UP*tall
	quad(p,q,q+rise,p+rise,"net",(q-p).cross(Vector3.UP).normalized(),
		[Vector2(0,0),Vector2(w,0),Vector2(w,tall/.44),Vector2(0,tall/.44)])
	for j in n+1:
		var foot := p.lerp(q,float(j)/n)
		bar(foot-Vector3.UP*.1,foot+rise+Vector3.UP*.05,.065,.065,iron)
		if gate and j<n:
			bar(foot+Vector3.UP*.08,p.lerp(q,float(j+1)/n)+rise,.045,.045,iron)
	for y in [.08,tall]:
		bar(p+Vector3.UP*y,q+Vector3.UP*y,.04,.04,iron)
	# The sliding leaf rests behind the stationary mesh.
	if not gate:
		solid((p+q+rise)*.5,Vector3(p.distance_to(q),tall+.35,.15),atan2(a.y-b.y,b.x-a.x))

func _saffron() -> void:
	reveal = Node3D.new()
	reveal.hide()
	add_child(reveal)
	var flower := preload("res://scripts/pickups.gd").saffron_mesh()
	var p := lip + AXIS*FLOWER
	flower.position = Vector3(p.x,level+RISE+.31,p.y)
	flower.scale *= 1.18
	reveal.add_child(flower)
	if props.game.pickups!=null:
		props.game.pickups.dress(flower)
	bloom = {"node":flower,"p":p,"id":ID,"hidden":true,"air_only":true}
	props.game.flowers.append(bloom)

func _physics_process(_dt: float) -> void:
	var g = props.game
	if g.player==null or bloom.get("gone",false):
		return
	var car = g.in_car
	var bike = g.recadera
	var motor: bool = car==null and bike!=null and bike.on_motorbike()
	if car==null and not motor:
		reveal.hide()
		return
	var at: Vector3 = g.player.global_position if motor else car.global_position
	var rel := Vector2(at.x,at.z)-lip
	var along := rel.dot(AXIS)
	var across := rel.dot(LEFT)
	if along < UP-RUN-FORK-3.0 or along>FLOWER+2.0 or across < WALL or across>OUTER:
		reveal.hide()
		return
	if along<-.5 and along>UP-RUN-FORK-3.0 and at.y>level-.42:
		reveal.show()
	if not reveal.visible or Vector2(along-FLOWER,across).length_squared()>1.4:
		return
	var flying: bool = (bike.jump.flying and bike.jump.ramp.has("muelle")) if motor else car.airborne()
	if flying and absf(at.y+.82-(bloom.node.position.y+.93))<.95:
		g._take_flower(g.flowers.find(bloom))
