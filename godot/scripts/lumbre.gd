extends Node3D
## Portable iron pan, tripod and wood embers. No added lights.
const Parts = preload("res://scripts/parts.gd")
# stew, garnish, second garnish
const DISHES := [
	[0xc34421,0x709a36,0xf6a744], [0xe8a644,0x9e391e,0xffdb89],
	[0xd1924e,0x812d18,0xf1c279], [0xedd991,0xf5f2d5,0x995435],
	[0xed5d32,0xfbefe0,0x617835], [0xbd5432,0xf1bc6e,0x6a8738],
	[0xffedb5,0xd86019,0xa23016]]
var food: Node3D
var flames := Node3D.new()
var wisps := []
var recipe := -1

static func part(parent,kind: String,hex: int,at: Vector3,size: Vector3):
	var mesh := Parts.part(kind,hex,at,size)
	parent.add_child(mesh)
	return mesh

static func spoon(parent) -> Node3D:
	var ladle := Node3D.new()
	parent.add_child(ladle)
	part(ladle,"cyl",0xc77b33,Vector3(0,0.27,0),Vector3(0.023,0.77,0.023))
	part(ladle,"box",0xdf9d58,Vector3(0,0.642,0),Vector3(0.111,0.155,0.032))
	part(ladle,"ball",0xdf9d58,Vector3(0,0.573,0),Vector3(0.056,0.062,0.018))
	Parts.merge_under(ladle)
	return ladle

# An improvised counter. Only built on the first market day.
static func market_crates(price: int) -> Node3D:
	var root := Node3D.new()
	root.name = "CajasGachitas"
	for i in 3:
		var box := Node3D.new()
		root.add_child(box)
		box.position = [Vector3(-1.23,0,0.22),Vector3(-1.23,0.39,0.22),Vector3(-1.30,0,1.02)][i]
		box.rotation.y = [0.03,-0.05,0.18][i]
		part(box,"box",0x915c35,Vector3(0,0.03,0),Vector3(1,0.06,0.64))
		for s in [-1,1]:
			for j in 3:
				var wood := 0xd69551 if (i+j)%2 else 0xc07b40
				part(box,"box",wood,Vector3(0,0.112+j*0.114,s*0.306),Vector3(1,0.094,0.032))
				part(box,"box",wood,Vector3(0.484*s,0.112+j*0.114,0),Vector3(0.034,0.094,0.60))
			for z in [-1,1]:
				part(box,"box",0x9b5934,Vector3(0.429*s,0.195,0.261*z),Vector3(0.068,0.39,0.065))
		if i==1:
			part(box,"box",0xebdbad,Vector3(0,0.395,0),Vector3(1.05,0.04,0.67))
			for j in 5:
				part(box,"cyl",0xfff8de,Vector3(0.24,0.438+j*0.038,0.044),Vector3(0.162,0.026,0.162))
				part(box,"ring_thin",0x456791,Vector3(0.24,0.453+j*0.038,0.044),Vector3(0.15,0.13,0.15))
			for j in 3:
				part(box,"ball",0xe7a34d,Vector3(-0.2,0.49+j*0.095,-0.135+j*0.12),Vector3(0.20,0.084,0.10)).rotation.z = 0.18*j
		elif i==2:
			part(box,"box",0x677637,Vector3(0,0.27,0),Vector3(0.89,0.1,0.52))
			for j in 12:
				var p := Vector3((j%4-1.5)*0.20,0.382+0.03*sin(j*4),floori(j/4.0)*0.165-0.15)
				part(box,"ball",0xc93c23 if j%3 else 0xe85a26,p,Vector3(0.102,0.092,0.1))
				part(box,"ball",0x49722e,p+Vector3.UP*0.089,Vector3(0.043,0.012,0.034))
	var board := Node3D.new()
	root.add_child(board)
	board.position = Vector3(-1.37,1.31,-0.12)
	board.rotation.z = 0.066
	part(board,"box",0x996537,Vector3(0,-0.58,-0.06),Vector3(0.065,1.36,0.052))
	part(board,"box",0x845326,Vector3.ZERO,Vector3(1.42,0.66,0.059))
	part(board,"box",0xf1d29a,Vector3(0,0,0.03),Vector3(1.39,0.62,0.012))
	for s in [-1,1]:
		part(board,"box",0xf9e5bc,Vector3(0.63*s,0.25,0.04),Vector3(0.235,0.064,0.009)).rotation.z = -s*0.67
	Parts.merge_under(root)
	for i in 2:
		var label := Label3D.new()
		label.text = "GACHITAS" if i==0 else "RACIÓN  %d €" % price
		label.font_size = 64
		label.pixel_size = 0.0039 if i==0 else 0.00335
		label.outline_size = 2
		label.modulate = Parts.col(0x352d4d if i==0 else 0x9d2519)
		label.outline_modulate = label.modulate
		label.rotation.z = 0.066
		label.position = Vector3(-1.37,1.31+(0.137 if i==0 else -0.126),-0.072)
		label.visibility_range_end = 38.0
		root.add_child(label)
	return root

func _ready() -> void:
	name = "Lumbre"
	var iron := 0x27232a
	for i in 3:
		var angle := TAU*i/3
		var point := Vector3(sin(angle),0,cos(angle))
		var leg = part(self,"cyl",iron,point*0.34+Vector3.UP*0.18,Vector3(0.024,0.43,0.024))
		leg.basis = Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,-0.43)*leg.basis
		var log_piece = part(self,"cyl",0x6c351d,Vector3.UP*(0.058+0.042*i),Vector3(0.057,0.71,0.057))
		log_piece.rotation = Vector3(PI/2,angle,0)
	part(self,"cyl",0xa22d17,Vector3.UP*0.096,Vector3(0.21,0.072,0.21))
	part(self,"ball",iron,Vector3.UP*0.46,Vector3(0.49,0.117,0.49))
	part(self,"cyl",iron,Vector3.UP*0.543,Vector3(0.505,0.084,0.505))
	part(self,"ring_thin",0x393336,Vector3.UP*0.584,Vector3(0.528,0.22,0.528))
	for s in [-1,1]:
		var grip = part(self,"ring",iron,Vector3(s*0.514,0.618,0),Vector3(0.099,0.094,0.145))
		grip.rotation.z = 0.9*s
	Parts.merge_under(self)
	add_child(flames)
	for i in 8:
		var a := i*TAU/8
		var spot := Vector3(cos(a),0,sin(a))*0.22
		part(flames,"cone",0xf45117,spot+Vector3.UP*0.247,Vector3(0.091,0.29,0.091))
		part(flames,"cone",0xffc442,spot*1.17+Vector3.UP*0.204,Vector3(0.067,0.184,0.067))
	Parts.merge_under(flames)
	var vapour := StandardMaterial3D.new()
	vapour.albedo_color = Color(1,0.97,0.88,0.22)
	vapour.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in 4:
		var w = part(self,"ball",0xffffff,Vector3.ZERO,Vector3.ONE)
		w.material_override = vapour
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisps.append(w)

func serve(index: int) -> void:
	if recipe == index:
		return
	recipe = index
	if food != null:
		food.queue_free()
	food = Node3D.new()
	add_child(food)
	var palette: Array = DISHES[index]
	part(food,"cyl",palette[0],Vector3.UP*0.59,Vector3(0.488,0.031,0.488))
	for i in 32:
		var angle := i*2.39996
		var at := Vector3(sin(angle),0,cos(angle))*sqrt(float(i)/32)*0.43 + Vector3.UP*0.609
		var bit = part(food,"box" if index in [0,4] else "ball",palette[1+i%2],at,Vector3(0.057,0.022,0.048))
		bit.rotation.y = angle
	Parts.merge_under(food)

func simmer(t: float, hot: bool) -> void:
	flames.visible = hot
	flames.scale.y = 0.94+0.13*sin(t*16.8)+0.05*cos(t*24)
	for i in wisps.size():
		var w = wisps[i]
		var phase := fposmod(t*0.65+i*0.25,1.0)
		w.visible = hot
		w.position = Vector3(cos(i*2.3)*0.22+phase*0.12,0.64+phase*0.45,sin(i*2.3)*0.19)
		w.scale = Vector3(0.056,0.097,0.05)*maxf(0.001,sin(phase*PI))
