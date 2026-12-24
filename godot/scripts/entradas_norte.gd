extends "res://scripts/obra.gd"

# Outer approaches. The two yards use the same boundary for navigation,
# collisions and rendering. The three verges are walkable terrain overlays.
const Turleque := preload("res://scripts/turleque.gd")
const Sierras := preload("res://scripts/fincas_sierras.gd")
const Variante := preload("res://scripts/variante_sur.gd")
const Amarguillo := preload("res://scripts/amarguillo.gd")
const AccesoSur := preload("res://scripts/acceso_sur.gd")
const BLUE := 0x2858ae
const GREEN := 0x255444
const STEEL := 0x616d77
const TANKS := [
	Vector2(-79.7,-1029),Vector2(-74.3,-1029),Vector2(-43.1,-924.4),
	Vector2(-36.45,-853),Vector2(-107.45,-864)]
# The last two edges follow the inner corner of the existing L-shaped shed.
const SHEDS := [
	Vector2(-184.65,-804.7),Vector2(-165,-803.6),Vector2(-142.12,-798.15),
	Vector2(-152.25,-764.72),Vector2(-154.63,-764.71),Vector2(-149.21,-785.67),
	Vector2(-149.21,-793.56),Vector2(-156.51,-795.81),Vector2(-160.54,-782.78),
	Vector2(-183.77,-785.95)]
const TR := Vector2(-632.4,-856.9)
const AV := Vector2(74.3,-1013.2)
const EN := Vector2(250.9,-1536.4)

static func _verge(id: String,a: Vector2,b: Vector2,offset: float,rows: Array) -> Dictionary:
	var u := a.direction_to(b)
	var v := Vector2(u.y,-u.x)
	var grove := []
	for row in rows:
		var p := a+u*float(row[0])+v*float(row[1])
		grove.append([p.x,p.y,row[2],row[3],float(row[0])*0.57])
	return {"id":id,"approach":true,"o":a,"u":u,"len":a.distance_to(b),
		"grove":grove,"fit_trees":Turleque.fit_trees,
		"cleared":PackedVector2Array([a-v*offset,b-v*offset,b+v*offset,a+v*offset])}

static func plans() -> Array:
	var result := []
	for site in [["bahamontes",TANKS],["cobertizos",SHEDS]]:
		result.append({"id":site[0],"approach":true,"boundary":PackedVector2Array(site[1])})
	result.back()["grove"] = [[-155,-812.6,0,1.14,0.2],[-142.6,-818.4,1,1.29,0.9],[-137,-827,0,1.09,0.5]]
	var pines := []
	# Leave the junction at the end of the old run and the farm entrances clear.
	for side in [-1,1]:
		var stations: Array = [13,29,44,59,76,92,108,124,141,158,174,189,206,222,239,254,270,287,302] if side==1 else [18,36,52,68,85,101,117,134,150,166,182,199,216,232,248,264,281,297]
		for s in stations:
			pines.append([s,side*(6.55+0.36*sin(s*0.67)),3,1.05+0.17*cos(s*0.31)])
	result.append(_verge("pinar",TR,TR.move_toward(Vector2(-709.8,-1169.5),310),8.1,pines))
	result.append(_verge("damero",AV,Vector2(42,-929),7.4,[
		[7,5.55,3,1.12],[19,5.5,3,1.19],[31,5.48,3,1.06],[47,5.6,3,1.16],
		[64,5.55,1,0.82],[78,5.55,0,0.95],[16,-5.7,0,0.73],[49,-5.7,0,0.84]]))
	result.append(_verge("isleta",EN,Vector2(238.4,-1461.1),9.35,[
		[9,6.45,3,1.2],[27,6.5,3,1.13],[54,6.8,0,0.86],[69,6.45,3,1.14]]))
	result.back()["fit_trees"] = _parking_trees
	result.append_array(Sierras.plans())
	result.append_array(Variante.plans())
	result.append_array(Amarguillo.plans())
	result.append_array(AccesoSur.plans())
	return result

static func _parking_trees(world,first: int,grove: Array) -> void:
	Turleque.fit_trees(world,first,grove)
	# El Trasgo's bounding box includes the outdoor car park and both pavements.
	for i in grove.size():
		var tree: Dictionary = world.tree_info[first+i]
		if tree.p.is_equal_approx(Vector2(grove[i][0],grove[i][1])):
			tree["outdoor_verge"] = true

func build(world,site: Dictionary) -> Node3D:
	if site.has("sierras") or site.has("variante"):
		var plot: Node3D = (Sierras if site.has("sierras") else (Amarguillo if site.has("rio") else (AccesoSur if site.has("acceso") else Variante))).new().build(world,site)
		queue_free()
		return plot
	W = world
	set_meta("landscaped_outdoors",true)
	name = "Entrada_"+site.id
	if site.has("boundary"):
		var poly: PackedVector2Array = site.boundary
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i+1)%poly.size()]
			var dy := absf(MapData.height(b)-MapData.height(a))
			solid(MapData.at((a+b)*0.5,1.4),Vector3(a.distance_to(b)+0.05,4.0+dy,0.24),-(b-a).angle())
		_pave(poly,"granite",0.008)
		if site.id=="bahamontes":
			_bodega()
		else:
			_tembleque()
	else:
		_approach(site)
	_commit()
	return self

func _pave(poly: PackedVector2Array,key,lift: float) -> void:
	home()
	var vertices := PackedVector3Array()
	for p in poly:
		vertices.append(Vector3(p.x,0,p.y))
	var laid: PackedVector3Array = W._drape(vertices,Geometry2D.triangulate_polygon(poly),lift)[0]
	for i in range(0,laid.size(),3):
		tri(laid[i],laid[i+1],laid[i+2],key,Vector3.UP)

# Outward face along local +Z, building depth along -Z.
func _front(a: Vector2,b: Vector2) -> float:
	return face(b,a,MapData.height((a+b)*0.5))

func _bodega() -> void:
	var p := PackedVector2Array(TANKS)
	var gate := p[1].move_toward(p[2],67.6)
	var end := gate.move_toward(p[2],8.8)
	var booth := p[2].move_toward(p[3],35)
	var rear := booth.move_toward(p[3],9)
	var far_end := p[4].move_toward(p[0],39.5)
	var north := p[4].move_toward(p[0],125.6)
	_mats["zócalo"] = Tex.mat("granular_concrete",Color(0.66,0.52,0.4))
	_wall(p[0],p[1])
	_wall(p[1],gate)
	_wall(north,p[0])
	_front(p[1],gate)
	for x in [9,39.6,61]:
		box(x,1.09,0.131,0.64,0.98,0.036,0xe4e0d5)
		box(x+0.04,1.13,0.16,0.56,0.9,0.022,GREEN)
	_front(north,p[0])
	box(29,-0.22,0.14,1.4,2.52,0.05,0x405e54)
	box(28,0.15,0.14,0.62,0.9,0.04,0xa56951)
	_gate(gate,end)
	_fence(end,p[2],0.5)
	_fence(p[2],booth,0.5)
	_gate(booth,rear)
	_wall(rear,p[3],false)
	_wall(p[3],p[4],false)
	_fence(p[4],far_end,1.62)
	# Long tiled nave on Camino Viejo, above the rubble plinth.
	var w := _front(far_end,north)
	box(0,-1,-15.4,w,8.5,15.53,"white")
	box(0,-1.03,-0.18,w,2.8,0.36,"zócalo")
	for z in [0.24,-15.64]:
		roof([Vector3(-0.2,7.5,z),Vector3(w+0.2,7.5,z),Vector3(w+0.2,8.98,-7.7),Vector3(-0.2,8.98,-7.7)])
	for x in [0,w]:
		tri(Vector3(x,7.5,0),Vector3(x,7.5,-15.4),Vector3(x,8.98,-7.7),"white",Vector3.LEFT if x==0 else Vector3.RIGHT)
	ridge(Vector3(-0.2,8.98,-7.7),Vector3(w+0.2,8.98,-7.7))
	for i in 12:
		var x := 2.1+i*7.12
		box(x,5.78,0.14,3.8,1.03,0.052,GREEN)
		for j in 4:
			box(x+0.07+j*0.93,5.87,0.2,0.85,0.85,0.024,0x375058)
		box(x+4.49,-0.6,0.22,0.11,8.2,0.11,0x9b9891)
	box(w-25,2.84,0.16,15,2.3,0.05,GREEN)
	_lettering("BODEGAS   LA COSECHA",Vector3(w-17.5,4,0.24),0.92)
	home()
	# Two batteries of broad storage vats and the narrower fermentation line.
	for t in [[-76.7,-1018,4.34,10.2],[-78,-1006.6,4.98,10.1],[-79.45,-994.6,5.38,10.1],
			[-69.6,-1000.9,3.02,11.1],[-68.5,-990.4,5.05,10.3]]:
		_vat(t[0],t[1],t[2],t[3],true)
	_ladder(Vector2(-68.5,-990.4),5.05,10.3,0.64)
	_bridge(Vector2(-76.7,-1018),Vector2(-79.45,-994.6),35.6)
	_bridge(Vector2(-79.45,-994.6),Vector2(-68.5,-990.4),35.6)
	for i in 3:
		for j in 2:
			_vat(-70.6+i*4.22-j*0.8,-978.9+j*4.45,1.93,14.4,j==0)
	for j in 5:
		for i in 2:
			_vat(-73.4+i*6.86-j*0.83,-953.9+j*4.86+i*0.63,2.12,12.85,i==1)
	_ladder(Vector2(-62.16,-978.9),1.93,14.4,0.23)
	_ladder(Vector2(-69.86,-933.83),2.12,12.85,0.0)
	_bridge(Vector2(-69.9,-954),Vector2(-73.2,-933.8),38.83)
	for j in 3:
		_vat(-94.1-j*1.72,-896.8+j*11.52,5.23,10.6,true)
	for j in 5:
		_vat(-84.4-j*0.84,-895.4+j*4.76,2.18,10.8,false)
	_ladder(Vector2(-95.82,-885.28),5.23,10.6,PI)
	_bridge(Vector2(-94.1,-896.8),Vector2(-97.54,-873.76),37.04)
	_loading()
	home()

func _lettering(caption: String,p: Vector3,k: float) -> void:
	var label := _text(caption,p,84,0xfffcf1,k/84.0)
	label.visibility_range_end = 115.0

func _wall(a: Vector2,b: Vector2,blue := true) -> void:
	# Step the plinth with the terrain, keeping each coping level.
	var n := ceili(a.distance_to(b)/16.0)
	for i in n:
		var w := _front(a.lerp(b,float(i)/n),a.lerp(b,float(i+1)/n))
		box(-0.09,-0.58,-0.12,w+0.18,3.67,0.24,"white")
		box(-0.105,-0.6,-0.14,w+0.21,1.41,0.28,BLUE if blue else "zócalo")
		box(-0.15,3.09,-0.16,w+0.3,0.1,0.32,0xdbd6c9 if blue else 0xad5d3d)

func _gate(a: Vector2,b: Vector2) -> void:
	var w := _front(a,b)
	for x in [0,w-0.64]:
		box(x,-0.42,-0.32,0.64,4,0.64,"white")
		box(x-0.01,-0.42,-0.33,0.66,1.23,0.66,BLUE)
		box(x-0.065,3.58,-0.385,0.77,0.12,0.77,0xae603c)
		box(x+0.08,1.68,0.33,0.48,0.39,0.04,0x365276)
	box(0.62,-0.16,-0.065,w-1.24,0.75,0.13,GREEN)
	box(0.62,2.82,-0.065,w-1.24,0.12,0.13,GREEN)
	for j in 41:
		box(0.65+j*(w-1.35)/40,0.49,-0.03,0.049,2.78,0.06,GREEN)
	bar(Vector3(0.64,0.56,0),Vector3(w-0.64,2.84,0),0.07,0.07,GREEN)

func _fence(a: Vector2,b: Vector2,h: float) -> void:
	var n := ceili(a.distance_to(b)/3.35)
	for i in n:
		var w := _front(a.lerp(b,float(i)/n),a.lerp(b,float(i+1)/n))
		box(0,-0.4,-0.14,w,h+0.4,0.28,"zócalo")
		box(0,h,-0.17,w,0.13,0.34,"white")
		box(0,h,-0.045,0.085,2.02,0.09,GREEN)
		for y in [0.19,1.01,1.84]:
			box(0,h+y,-0.023,w,0.036,0.046,GREEN)
		for j in 12:
			box(w*j/12,h+0.16,-0.01,0.016,1.68,0.02,0x4c6a5a)

func _vat(x: float,z: float,r: float,h: float,guard: bool) -> void:
	var p := MapData.at(Vector2(x,z))
	var top := p+Vector3.UP*h
	var n := 20 if r>3 else 14
	var metal := [0x89949e,0xb6b8b9,0x687785,0x9b9792,0x60686a]
	# Rolled steel sheets. Narrow changes of tint around the cylinder
	# keep a reflection readable without a second viewport or lights.
	for i in n:
		var angle := TAU*i/n
		var u := Vector3(cos(angle),0,sin(angle))
		var v := Vector3(cos(angle+TAU/n),0,sin(angle+TAU/n))
		var tint: int = metal[[2,1,1,0,3,2,4,0,1,0][i%10]]
		quad(p+u*r,p+v*r,top+v*r,top+u*r,tint,(u+v).normalized())
		for y in [0.26,h*0.32,h*0.63,h*0.9,h]:
			var a := p+Vector3.UP*float(y)+u*(r+0.013)
			var b := p+Vector3.UP*float(y)+v*(r+0.013)
			quad(a,b,b-Vector3.UP*0.052,a-Vector3.UP*0.052,STEEL,(u+v).normalized())
	drum(top,r+0.03,0.31,0.48,0x84919b,n)
	drum(top+Vector3.UP*0.48,0.31,0.31,0.31,STEEL,8)
	drum(top+Vector3.UP*0.79,0.38,0.38,0.08,0xe6e6df,8)
	if not guard:
		return
	var count := 14 if r>3 else 8
	for j in count:
		var angle := j*TAU/count
		var a := top+Vector3(cos(angle),0,sin(angle))*(r-0.18)
		var b := top+Vector3(cos(angle+TAU/count),0,sin(angle+TAU/count))*(r-0.18)
		bar(a,a+Vector3.UP*1.14,0.055,0.055,STEEL)
		for y in [0.62,1.12]:
			bar(a+Vector3.UP*y,b+Vector3.UP*y,0.048,0.05,STEEL)

func _ladder(at: Vector2,r: float,h: float,angle: float) -> void:
	var out := Vector2.from_angle(angle)
	var along := out.orthogonal()
	var foot := at+out*(r+0.21)
	face(foot,foot+along,MapData.height(at))
	for side in [-0.31,0.31]:
		box(side-0.032,0,-0.032,0.064,h+1.12,0.064,0x444e57)
		for j in 5:
			box(side-0.034,j*h/5+0.44,-0.33,0.068,0.075,0.33,STEEL)
	for j in floori(h/0.33):
		box(-0.31,0.22+j*0.33,-0.03,0.62,0.042,0.06,STEEL)
	home()

func _bridge(a: Vector2,b: Vector2,y: float) -> void:
	var w := face(a,b,y)
	box(0,0,-0.5,w,0.16,1,STEEL)
	for side in [-0.48,0.48]:
		for i in ceili(w/2.0):
			box(i*2,0.15,side,0.065,1.09,0.065,STEEL)
		for up in [0.68,1.2]:
			box(0,up,side,w,0.05,0.05,STEEL)
	home()

func _loading() -> void:
	# Two bays, hopper, pipes and stairs behind the green mesh.
	var w := face(Vector2(-60.3,-862),Vector2(-50.7,-924),25.25)
	box(0,-0.75,-14,w,5.9,14,"white")
	box(0,-0.75,-14.1,w,1.54,14.2,BLUE)
	for i in 9:
		var x := 2.4+i*6.86
		box(x,0,-0.06,5.4,4.52,0.2,0x43595f)
		for j in 4:
			box(x+0.05+j*1.32,3.54,0.16,1.24,0.64,0.035,0x81949e)
		box(x-0.7,-0.3,0,0.33,8.7,0.34,STEEL)
		box(x-0.7,7.89,-14.1,0.33,0.47,20,STEEL)
	for side in [-14.14,5.46]:
		box(-0.2,8.34,side,w+0.4,1.63,0.33,0x8b989f)
		for i in 7:
			box(i*w/6,-0.6,side,0.27,9.52,0.27,STEEL)
	box(-0.18,8.71,-14.12,w+0.36,0.24,19.8,0x687882)
	box(-0.19,8.95,-14.16,w+0.38,0.23,19.96,0xc7c8c0)
	box(-0.2,8.34,-14.14,0.24,1.6,19.8,0xa9b3b8)
	box(w-0.05,8.34,-14.14,0.24,1.6,19.8,0xa9b3b8)
	box(3.2,8.41,5.8,19.6,1.51,0.04,0x283e51)
	_lettering("LA COSECHA",Vector3(13,9.17,5.89),1.2)
	_lettering("RECEPCIÓN DE UVA",Vector3(49,9.17,5.83),1.16)
	for x in [9,40]:
		box(x,0,-0.2,8.8,0.42,5.5,0x797976)
		box(x,0.42,0.24,8.8,0.46,4.97,0x344741)
		for j in 22:
			box(x+j*0.4,0.88,0.24,0.12,0.07,4.97,0x738a81)
	for z in [1.01,1.56,2.1]:
		box(0,6.36,z,w,0.2,0.18,0xc2cbcd)
		box(25,0,z,0.22,6.44,0.18,0xaaaeb4)
	# Weighbridge office inside the southern entrance.
	face(Vector2(-42,-876),Vector2(-43.8,-893),25.42)
	box(0,-0.8,-10,16.9,4.78,10,"white")
	box(-0.04,-0.81,-10.04,16.98,1.56,10.08,BLUE)
	box(-0.18,3.98,-10.2,17.26,0.28,10.42,STEEL)
	for x in [1,5,11]:
		box(x,1.18,0.01,3.4,1.77,0.08,0x354752)
		box(x+1.67,1.18,0.1,0.09,1.77,0.05,0xcacdcc)
	box(9,0,0.02,1.26,2.85,0.08,GREEN)
	face(Vector2(-68,-961),Vector2(-66,-971),25.04)
	box(0,-0.58,-6.9,10,9.85,6.9,"white")
	box(-0.25,9.27,-7.2,10.5,0.24,9.5,0x636f73)
	box(0.3,5.5,0.1,9.4,2.7,0.12,0x293f47)
	box(0,5.23,0,10,0.27,2.1,STEEL)
	for i in 11:
		box(i*0.99,5.4,1.93,0.07,1.23,0.07,GREEN)
	for y in [6.08,6.57]:
		box(0,y,1.93,10,0.07,0.07,GREEN)
	for j in 24:
		box(10+j*0.31,5.28-j*0.22,0.5,0.34,0.17,1.52,STEEL)
		if j%3==0:
			box(10+j*0.31,5.39-j*0.22,2.0,0.06,1.1,0.06,GREEN)
	bar(Vector3(10,6.5,2),Vector3(17.44,1.22,2),0.07,0.07,GREEN)
	for z in [0.59,1.92]:
		bar(Vector3(10,5.24,z),Vector3(17.44,-0.04,z),0.13,0.28,GREEN)
	home()

func _tembleque() -> void:
	var p := PackedVector2Array(SHEDS)
	_mats["grey"] = Tex.mat("granular_concrete",Color(0.8,0.78,0.72))
	var w := _front(p[0],p[1])
	box(0,-0.5,-8.6,w,4.02,8.6,"grey")
	box(-0.19,3.52,-8.77,w+0.38,0.16,9,0xa8a496)
	for i in 64:
		box(i*0.31,3.67,-8.77,0.085,0.05,9,0xcac5b9)
	for i in [1,3,9]:
		var span := _front(p[i],p[(i+1)%p.size()])
		box(0,-0.65,-0.13,span,3.85,0.26,"grey")
		box(-0.04,3.2,-0.19,span+0.08,0.13,0.38,0x89887c)
		for j in 12:
			box(0,0.24+j*0.24,0.131,span,0.015,0.012,0x88867d)
	var length := _front(p[2],p[3])
	var front_len := length-5.8
	box(0,-0.5,-0.12,front_len,3.8,0.24,"grey")
	box(0,-0.51,-0.16,front_len,0.74,0.32,0x887b6f)
	box(0,3.29,-0.26,front_len,0.16,0.46,0x777368)
	for j in 12:
		box(0,0.24+j*0.25,0.126,front_len,0.014,0.012,0x918c84)
	# Shallow lean-to, tucked against the old nave, wholly inside the walls.
	var high := 5.64
	for j in 10:
		var x0 := front_len*j/10
		var x1 := front_len*(j+1)/10
		var depth := 2.36+3.34*x0/front_len
		var up := Vector3(0,depth+0.18,high-3.46).normalized()
		quad(Vector3(x0,3.46,0.18),Vector3(x1,3.46,0.18),
			Vector3(x1,high,-2.36-3.34*x1/front_len),Vector3(x0,high,-depth),"grey",up)
	tri(Vector3(0,3.3,0.17),Vector3(0,high,-2.36),Vector3(0,3.3,-2.36),"grey",Vector3.LEFT)
	tri(Vector3(front_len,3.3,0.17),Vector3(front_len,high,-5.7),Vector3(front_len,3.3,-5.7),"grey",Vector3.RIGHT)
	box(front_len-0.18,-0.4,-5.7,0.21,3.77,5.7,"grey")
	for j in 90:
		var x := j*front_len/90
		bar(Vector3(x,3.46,0.18),Vector3(x,high,-2.36-3.34*x/front_len),0.07,0.08,0xa49d90)
	_front(p[2],p[2].move_toward(p[3],5.8))
	for x in [0.42,5.52]:
		box(x,-0.41,-0.27,0.36,4,0.58,"brick")
	box(0.77,-0.38,0.15,4.76,3.74,0.14,0x687883)
	for j in 33:
		box(0.79+j*0.145,-0.22,0.29,0.033,3.55,0.03,0x929da2)
	for x in [0.75,3.13,5.49]:
		box(x,-0.13,0.31,0.065,3.53,0.06,0x445462)
	box(2.91,1.07,0.38,0.45,0.1,0.055,STEEL)
	# Short eaves and utility line, entirely on the lot side.
	_front(p[2],p[3])
	var prev := Vector3.ZERO
	for x in [0.47,front_len+0.38,length-0.08]:
		var top := Vector3(x,6.1,-0.04)
		box(x-0.08,-0.35,-0.11,0.16,6.75,0.16,0x675349)
		box(x-0.08,6.08,-0.46,0.16,0.1,0.84,0x555353)
		if prev!=Vector3.ZERO:
			var last := prev
			for i in range(1,7):
				var t := i/6.0
				var next := prev.lerp(top,t)-Vector3.UP*1.6*t*(1.0-t)
				bar(last,next,0.026,0.026,0x29272b)
				last = next
		prev = top
	home()
	var u := p[2].direction_to(p[3])
	_strip(p[2],u,u.orthogonal(),0,length,0,2.1,"granite",0.014)
	for j in 5:
		_shrub(Vector2(-154+j*1.81,-811.1+j*0.58),0.67+0.16*sin(j))

func _approach(site: Dictionary) -> void:
	var a: Vector2 = site.o
	var u: Vector2 = site.u
	var v := Vector2(u.y,-u.x)
	var length: float = site.len
	_mats["earth"] = W._tmat(0xb48e68,"tierra",2.63)
	_mats["checks"] = W._tmat(0xfaf6ee,"damero_r",1.85)
	_mats["sand"] = W._tmat(0xc9ad87,"tierra",2.41)
	if site.id=="pinar":
		for side in [-1,1]:
			var out := v*float(side)
			_strip(a,u,out,0,length,4.5,8.15,"earth",-0.024)
			_strip(a,u,out,0,length,4.51,5.34,"sand",-0.02)
		return
	if site.id=="damero":
		_strip(a,u,v,0,length,4.72,7.61,"checks",0.052)
		for x in [12,25,39,55,59,86]:
			_shrub(a+u*float(x)+v*5.44,0.63)
	else:
		_strip(a,u,v,1.4,length,4.7,9.3,"checks",0.058)
		for x in [3,20,49,63]:
			var st := 12 if x==3 else 9
			for i in st:
				_shrub(a+u*(x+i*0.75)+v*8.6,0.4)
	for row in site.grove:
		var p := Vector2(row[0],row[1])
		_strip(p,u,v,-0.6,0.6,-0.6,0.6,"earth",0.066)

func _strip(a: Vector2,u: Vector2,v: Vector2,start: float,end: float,l: float,r: float,key,lift: float) -> void:
	var b := a+u*start
	var c := a+u*end
	_pave(PackedVector2Array([b+v*l,c+v*l,c+v*r,b+v*r]),key,lift)

func _shrub(p: Vector2,r: float) -> void:
	var q := MapData.at(p)
	drum(q,0.06,0.04,0.49,0x795b43,5)
	ball(q+Vector3.UP*0.52,r,0x4c7238,1.05,7,4)
	ball(q+Vector3(r*0.21,0.76,0),r*0.76,0x678639,1,6,4)
