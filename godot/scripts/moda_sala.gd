extends "res://scripts/obra.gd"
## Compact retail interiors. Coordinates in metres relative to the inside of the street door.
const HALF := 3.8
const D := 8.6
const TALL := 3.4
const WHITE := 0xfff8ea
const WOOD := 0xb47c56
const DARK := 0x292532
const BRASS := 0xd3a24e
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var clerk_spot: Vector2
var clerk_h := PI/2.0
var client_spot: Vector2
var probador_spot: Vector2
var probador_h := PI
var salon_id := ""
var chairs: Array[Node3D] = []
var open := false

func build(world, store: String, origin: Vector2, at: Vector2, normal: Vector2, paint: int, trim: int) -> void:
	W = world
	door_out = at
	out_spawn = at+normal*1.72
	out_h = atan2(normal.x,normal.y)
	in_door = origin+Vector2(0,0.45)
	in_spawn = origin+Vector2(0,1.65)
	clerk_spot = origin+Vector2(-2.87,3.54)
	client_spot = origin+Vector2(-1.36,3.54)
	probador_spot = origin+Vector2(1.8,7.23)
	level = MapData.height(origin)
	for x in range(-5,6):
		for z in range(-1,11):
			level = maxf(level,MapData.height(origin+Vector2(x,z)))
	level += 0.06
	var deck := PackedVector2Array()
	for p in [Vector2(-5,-1),Vector2(5,-1),Vector2(5,10),Vector2(-5,10)]:
		deck.append(origin+p)
	MapData.decks.append({"o":origin+Vector2(0,4),"poly":deck,"top":level,"r2":80.0})
	position = Vector3(origin.x,level,origin.y)
	W.add_child(self)
	if store=="gruta":
		salon_id = store
		preload("res://scripts/gruta_sala.gd").furnish(self)
	else:
		_standard(store,paint,trim)
	_commit()
	for node in get_children():
		if node is VisualInstance3D:
			node.layers = 1 << 10

func _standard(store: String,paint: int,trim: int) -> void:
	var formal := store == "aldonza"
	if preload("res://scripts/catalogo_moda.gd").SERVICES.has(store):
		salon_id = store
	var floor_col := 0xc49972 if formal or store in ["cantos","pelu"] else 0xc6b7b1
	var wall_col := 0xf6e2ca if formal else 0xf3d7de
	match store:
		"pelu": wall_col = 0xffebd8
		"dario":
			wall_col = 0xb9b5b1
			floor_col = 0x848286
		"tinf_barberia":
			wall_col = 0xf0debd
			floor_col = 0x343338
		"cantos": wall_col = 0xffe6c6
		"amv": wall_col = 0xc3dfd6
		"real_grados": wall_col = 0xdee7f6
		"romeral": wall_col = 0xf0e3c8
		"disfraces": wall_col = 0xe7d9f3
	var rail := BRASS if formal else DARK
	box(-HALF,-0.12,0,2*HALF,0.12,D,floor_col)
	box(-HALF,TALL,0,2*HALF,0.1,D,WHITE)
	if store not in ["tinf_barberia","dario","gruta"]:
		for i in range(-7,8):
			box(i*0.49,0,0,0.009,0.002,D,0x89796b)
	for s in [-1,1]:
		var x: float = s*HALF
		_wall(Vector3(x+s*0.07,TALL/2,D/2),Vector3(0.14,TALL,D),wall_col)
		box(x-0.034,0,0,0.068,0.15,D,paint)
		box(x-0.044,2.88,0,0.088,0.12,D,trim)
		for z in [1.4,4.0,6.6]:
			box(1.64*s-0.18,TALL-0.06,z,0.36,0.058,1.18,0xfffcdd)
	_wall(Vector3(0,TALL/2,-0.08),Vector3(2*HALF,TALL,0.16),paint)
	_wall(Vector3(0,TALL/2,D+0.08),Vector3(2*HALF,TALL,0.16),paint)
	box(-0.74,0,0,1.48,2.44,0.05,trim)
	box(-0.67,0,0.05,1.34,2.38,0.025,0xb6d4e4)
	box(-0.62,0.9,0.084,1.24,0.055,0.06,rail)
	box(-1.1,0.004,0,2.2,0.012,1.35,paint)
	# Illuminated sign on the back wall and a curtained fitting cubicle.
	var title: String = Loc.t("moda_"+store)
	box(-HALF,1.98,1.29,0.042,0.77,4.52,paint)
	box(-HALF+0.042,2.028,1.34,0.02,0.027,4.42,trim)
	box(-HALF+0.042,2.66,1.34,0.02,0.027,4.42,trim)
	var signboard := _text(title,Vector3(-HALF+0.08,2.36,3.55),78,trim,minf(0.0061,4.2/(title.length()*48.0)))
	signboard.rotation.y = PI/2
	if salon_id.is_empty():
		_wall(Vector3(0.71,1.25,7.59),Vector3(0.09,2.5,2.0),wall_col)
		bar(Vector3(0.69,2.5,6.58),Vector3(3.75,2.5,6.58),0.065,0.065,rail)
		for j in 8:
			drum(Vector3(2.69+0.138*j,0.06,6.58),0.098,0.087,2.41,trim if j%2 else paint,8)
		box(1.02,0.01,6.65,1.6,0.012,1.8,trim)
		box(1.0,0.2,8.5,1.6,2.2,0.09,rail)
		box(1.07,0.27,8.46,1.46,2.06,0.04,0xacbec8)
	# Counter, till, display, paper shopping bags.
	_wall(Vector3(-2.17,0.475,3.54),Vector3(0.74,0.95,2.28),paint)
	box(-2.62,0.95,2.31,0.9,0.085,2.46,WOOD if formal else trim)
	box(-1.79,0.13,2.53,0.018,0.045,2.02,trim)
	box(-2.46,1.035,3.9,0.38,0.12,0.48,DARK)
	box(-2.34,1.15,3.94,0.065,0.32,0.4,DARK)
	box(-2.275,1.19,3.99,0.01,0.23,0.3,0x70b6a1)
	for i in (2 if salon_id.is_empty() else 0):
		var z := 2.38+0.309*i
		box(-2.43,1.034,z,0.23,0.244,0.28,wall_col if i else trim)
		for j in 2:
			bar(Vector3(-2.32,1.265,z+0.07+j*0.16),Vector3(-2.32,1.362,z+0.15),0.022,0.022,rail)
	if store == "pelu":
		preload("res://scripts/pelu_sala.gd").furnish(self)
	elif store == "dario":
		preload("res://scripts/dario_sala.gd").furnish(self)
	elif store == "tinf_barberia":
		preload("res://scripts/primos_sala.gd").furnish(self)
	elif store == "cantos":
		preload("res://scripts/cantos_muestrario.gd").stock(self)
	else:
		_garments(store,paint,trim,formal,rail)

func _garments(store: String, paint: int, trim: int, formal: bool, rail: int) -> void:
	var palette := [paint,trim,0x456791,0xa53841,WHITE,0x508574,DARK]
	for bay in 2:
		var z0 := 0.44+bay*2.99
		_wall(Vector3(3.36,0.16,z0+1.32),Vector3(0.84,0.32,2.64),paint)
		box(2.93,2.33,z0,0.86,0.075,2.64,rail)
		bar(Vector3(3.34,2.065,z0),Vector3(3.34,2.065,z0+2.64),0.055,0.055,rail)
		for i in 10:
			var z := z0+0.153+0.253*i
			var col: int = palette[(i+bay*3)%7]
			var hem := 0.45 if formal and i%2 else 0.8
			for s in [-1,1]:
				bar(Vector3(3.34,2.06,z),Vector3(3.34+s*0.288,1.8,z),0.03,0.04,WOOD)
				bar(Vector3(3.34+s*0.17,1.81,z),Vector3(3.34+s*0.353,1.48,z),0.13,0.14,col)
			box(3.106,hem,z-0.068,0.468,1.82-hem,0.136,col)
			box(3.096,hem+0.054,z-0.07,0.488,0.046,0.14,rail)
	_wall(Vector3(-3.33,1.13,6.86),Vector3(0.86,2.26,2.9),WOOD if formal else DARK)
	for j in 4:
		for i in 4:
			var z := 5.51+i*0.68
			box(-2.91,0.24+j*0.5,z,0.44,0.052,0.66,trim)
			for k in 3:
				var col: int = palette[(i+j*2+k)%7]
				box(-2.91,0.30+j*0.5+k*0.115,z+0.051,0.425,0.106,0.544,col)
	if formal:
		_wall(Vector3(-1.4,0.24,7.78),Vector3(1.86,0.48,0.72),trim)
		box(-2.33,0.48,7.42,1.86,0.15,0.72,0xaa5365)
	elif store == "real_grados":
		# Moon and embroidered stars like the nightwear collection.
		ball(Vector3(-1.35,1.64,D+0.07),0.51,trim)
		ball(Vector3(-1.17,1.78,D+0.019),0.47,paint)
		for p in [Vector2(-1.95,2.4),Vector2(-0.49,1.97),Vector2(-0.83,0.88),Vector2(0.13,1.35),Vector2(-1.97,0.64)]:
			box(p.x-0.024,p.y-0.14,D-0.04,0.048,0.28,0.035,WHITE)
			box(p.x-0.1,p.y-0.024,D-0.04,0.2,0.048,0.035,WHITE)
	elif store == "amv" or store == "romeral":
		# Thread spools in the workshop, bolts of fabric in the textile shop.
		var spools := store == "amv"
		var rows := 3 if spools else 1
		var h := 0.41 if spools else 1.53
		_wall(Vector3(-0.99,0.22,8.29),Vector3(2.44,0.44,0.58),trim)
		for j in rows:
			var y := 0.44+j*0.64
			box(-2.21,y,8.0,2.44,0.05,0.58,WOOD)
			for i in 6:
				var p := Vector3(-1.99+i*0.399,y+0.055,8.27)
				drum(p,0.145,0.145,h,palette[(1+i+j*2)%7])
				drum(p+Vector3.UP*h,0.18 if spools else 0.084,0.084,0.048,WOOD)
				if spools:
					drum(p,0.18,0.16,0.04,WOOD)
	elif store == "disfraces":
		for j in 2:
			for i in 7:
				var x := -2.13+i*0.408
				var y := 2.46-j*0.85-0.33*sin(i*PI/6.0)
				bar(Vector3(x,y,D-0.05),Vector3(x+0.408,2.46-j*0.85-0.33*sin((i+1)*PI/6.0),D-0.05),0.023,0.023,WHITE)
				for k in 6:
					var w := 0.34-k*0.056
					box(x+0.204-w/2,y-0.11-k*0.064,D-0.073,w,0.066,0.027,[trim,0xd64465,0x68dccc,WHITE][(i+j)%4])
	else:
		for i in 3:
			bar(Vector3(-1.6+i*0.52,0.28,D-0.05),Vector3(-0.53+i*0.52,2.35,D-0.05),0.16,0.06,trim)

func _wall(mid: Vector3, size: Vector3, colour: int) -> void:
	cbox(mid,size,colour)
	solid(mid,size)

