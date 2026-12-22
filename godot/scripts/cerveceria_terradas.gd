extends "res://scripts/trasgo_mesas.gd"
## Street side of terradas_2b. Keep the existing houses, their collision
## and the garage on Las Terradas. +X goes west, +Z faces the avenue.
const O := Vector2(-554.19,193.16)
const U := Vector2(-0.9701,-0.2425)
const BAR := "Cervecería La Prórroga"
const SALON := "EL PELOTAZO"
const LETTER := preload("res://assets/fuentes/KaushanScript-Regular.ttf")
const INK := 0x231e21
const TRIM := 0x4c3027
const CANVAS := 0xf6e8cd
const LIFT := 0.036
const DOOR := 8.03
var lamps := StandardMaterial3D.new()
var boards: Array[Label3D] = []
var centres: Array[Vector2] = []
var shutter := Node3D.new()
var dentro
var lit := false
var opened := false

func build(world) -> void:
	W = world
	name = "CerveceriaTerradas"
	W.add_child(self)
	_frame(O,U.normalized(),MapData.height(O))
	_mats["bar"] = W._tmat(0xe39872,"asphalt",2.4)
	_mats["base"] = W._tmat(0x573c35,"pavement",1.56)
	_mats["verde"] = W._tmat(0x8e9c88,"pavement",2.6)
	_mats["paseo"] = W._tmat(0xdac6aa,"pavement",2.0)
	_mats["farol"] = lamps
	lamps.albedo_color = Parts.col(0xffe6ac)
	lamps.emission = Parts.col(0xffbd64)
	lamps.emission_enabled = true
	_front()
	_annex()
	_terrace()
	_commit()
	add_child(shutter)
	cbox(Vector3(DOOR,1.26,0.323),Vector3(1.48,2.52,0.047),0x726760)
	for i in 20:
		cbox(Vector3(DOOR,0.065+i*0.125,0.35),Vector3(1.46,0.017,0.013),0x453e3c)
	_commit_merged(shutter)
	dentro = preload("res://scripts/prorroga_sala.gd").new()
	dentro.build(W,spot(DOOR,0.44),Vector2(-U.y,U.x).normalized(),self)
	service = preload("res://scripts/prorroga_servicio.gd").new()
	service.setup(W.get_parent(),self,dentro)
	service.station = DOOR
	service.aisle = 1.28
	set_clock(W.get_parent().clock)

func _process(dt: float) -> void:
	if dentro!=null:
		dentro.update_service(dt)

func set_clock(hour: float) -> void:
	opened = hour>=9.0 or hour<1.0
	dentro.open = opened
	shutter.visible = not opened
	lit = opened and (hour>=19.0 or hour<8.0)
	lamps.emission_energy_multiplier = 2.2 if lit else 0.0
	for l in boards:
		l.shaded = not lit

func _board(words: String,x: float,y: float,z: float,width: float,height: float,ink: int,script := false) -> void:
	var font: Font = LETTER if script else _negrita()
	var size := font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,96)
	var l := _sign(words,Vector3(x,y,z),96,ink,minf(width/size.x,height/96.0),false,font)
	boards.append(l)

func _front() -> void:
	# A narrow return hides the edge of the old side wall. The opening
	# between the two piers goes back to a glazed door and a fly curtain.
	box(-0.15,-0.39,-3.03,9.78,4.76,3.04,"bar")
	for bay in [[-0.18,7.44],[8.8,0.86]]:
		var x: float = bay[0]
		var w: float = bay[1]
		box(x,-0.38,0,w,4.7,0.25,"bar")
		box(x-0.014,-0.41,0.015,w+0.028,1.34,0.267,"base")
	box(7.245,2.55,-0.02,1.57,1.76,0.26,"bar")
	box(-0.21,4.32,-0.095,9.95,0.105,0.43,0xa76449)
	solid(Vector3(4.72,1.86,-1.34),Vector3(9.78,4.75,3.1))
	# Flat parapet on the street, tiled slope and vent hoods behind.
	roof([Vector3(-0.14,4.06,0.07),Vector3(9.92,4.06,0.07),Vector3(9.92,4.91,-4.47),Vector3(-0.14,4.91,-4.47)])
	roof([Vector3(-0.14,4.91,-4.47),Vector3(9.92,4.91,-4.47),Vector3(9.92,3.53,-9.6),Vector3(-0.14,3.53,-9.6)])
	for x in [0.0,9.75]:
		tri(Vector3(x,3.3,0),Vector3(x,4.91,-4.47),Vector3(x,3.3,-9.6),"bar",Vector3.LEFT if x==0 else Vector3.RIGHT)
	box(9.49,0.01,-4.76,0.22,4.21,4.85,"bar")
	for x in [1.15,8.85]:
		cbox(Vector3(x,4.66,-3.5),Vector3(0.94,1.57,0.82),0xc7aa88)
		for j in 5:
			cbox(Vector3(x,5.43+j*0.106,-3.5),Vector3(1.146,0.075,0.98),0x433d39)
		cbox(Vector3(x,5.94,-3.5),Vector3(1.25,0.084,1.064),INK)
	# Fascia, spotlights and the projecting blade at the corner.
	cbox(Vector3(4.41,4.53,0.365),Vector3(7.47,0.56,0.19),0x22242c)
	_board("SALÓN DE JUEGO",2.62,4.53,0.49,3.28,0.31,0xfff8ea)
	_board(SALON,6.18,4.53,0.49,3.35,0.42,0xff4942)
	for x in [0.83,7.99]:
		cbox(Vector3(x,4.53,0.467),Vector3(0.104,0.31,0.034),0xcf312c)
	cbox(Vector3(4.5,3.53,0.386),Vector3(7.91,0.85,0.18),0x221f25)
	_board(BAR,4.5,3.56,0.501,7.54,0.62,0xfff2d2,true)
	for x in [0.68,8.32]:
		slab(oval(x,3.54,0.062,0.062,10),0.495,0.01,0xda3731)
	for y in [2.91,3.99]:
		box(-0.62,y,-0.61,0.525,0.056,0.07,INK)
	cbox(Vector3(-0.54,3.44,-0.579),Vector3(0.52,1.64,0.128),0x681b21)
	_board("BAR",-0.54,3.45,-0.487,0.46,0.2,0xffffff)
	for y in [2.98,3.91]:
		slab(oval(-0.54,y,0.155,0.155,16),-0.486,0.035,0xf3cb66)
	_stadium(3.21,1.94,2.97,1.49)
	for x in [0.47,6.11,9.33]:
		_sconce(x,2.51)
	# Closed glass, with an inner aluminium mullion and a gathered curtain.
	cbox(Vector3(DOOR,1.23,0.047),Vector3(1.58,2.57,0.052),0x201c1f)
	for s in [-1,1]:
		cbox(Vector3(DOOR+0.338*s,1.37,0.094),Vector3(0.603,2.05,0.034),0x493731)
		for i in 5:
			bar(Vector3(DOOR+s*(0.6-0.073*i),2.51,0.212),Vector3(DOOR+s*(0.67-0.028*i),0.09,0.212),0.061,0.056,0x806151)
		cbox(Vector3(DOOR+0.1*s,1.14,0.165),Vector3(0.048,0.38,0.046),0xd6c197)
	box(7.13,2.645,0.218,1.8,0.114,0.75,CANVAS)
	cbox(Vector3(DOOR,2.603,0.954),Vector3(1.79,0.19,0.07),INK)
	_board("CERVECERÍA",DOOR,2.609,1.018,1.55,0.134,CANVAS)
	box(7.19,-0.23,0.037,1.69,0.245,0.76,"granite")
	for x in [7.09,8.97]:
		bar(Vector3(x,0.9,0.34),Vector3(x,0.66,1.47),0.05,0.051,INK)
		box(x-0.02,-0.23,1.41,0.04,0.91,0.04,INK)
	# Las Terradas. The end wall and its long advertising window.
	face(Vector2(0,-14.32),Vector2.ZERO)
	box(0,-0.42,0.06,14.48,4.65,0.2,"bar")
	box(-0.01,-0.46,0.075,14.5,1.44,0.219,"base")
	box(-0.04,4.23,0.031,14.54,0.109,0.298,0x9d5a40)
	_stadium(8.68,2.04,3.8,1.6)
	for x in [1.35,3.05]:
		cbox(Vector3(x,1.89,0.304),Vector3(1.06,1.66,0.1),TRIM)
		for j in range(-3,6):
			for s in [-1,1]:
				var lo := maxf(0,-j*0.286)
				var hi := minf(1,1.57-j*0.286)
				bar(Vector3(x+s*(lo-0.5),1.1+j*0.286+lo,0.377),Vector3(x+s*(hi-0.5),1.1+j*0.286+hi,0.377),0.022,0.022,0xd7b684)
	for x in [0.41,4.27,11.02,13.69]:
		_sconce(x,2.52)
	home()

func _sconce(x: float,y: float) -> void:
	box(x-0.046,y-0.29,0.218,0.092,0.379,0.22,INK)
	drum(Vector3(x,y-0.17,0.46),0.096,0.136,0.272,"farol",6)
	drum(Vector3(x,y+0.11,0.46),0.172,0.024,0.161,INK,6)
	drum(Vector3(x,y-0.234,0.46),0.02,0.112,0.075,INK,6)
	for s in [-1,1]:
		bar(Vector3(x+s*0.056,y-0.171,0.548),Vector3(x+s*0.086,y+0.12,0.576),0.024,0.024,INK)

func _stadium(x: float,y: float,w: float,h: float) -> void:
	cbox(Vector3(x,y,0.343),Vector3(w,h,0.132),TRIM)
	cbox(Vector3(x,y,0.414),Vector3(w-0.16,h-0.16,0.027),0x262935)
	for i in 6:
		var sw := (w-0.18)/6.0
		box(x-w*0.5+0.09+i*sw,y-h*0.5+0.09,0.432,sw,h*0.41,0.015,0x49722e if i%2 else 0x678639)
	for s in [-1,1]:
		bar(Vector3(x+s*w*0.446,y-h*0.33,0.46),Vector3(x+s*w*0.31,y-0.07,0.46),0.019,0.014,CANVAS)
		for i in 9:
			box(x+s*(0.14+i*0.122),y+0.175,0.429,0.044,0.035,0.019,0xcccabb)
	cbox(Vector3(x,y,0.479),Vector3(0.06,h-0.04,0.066),TRIM)
	cbox(Vector3(x,y-h*0.5,0.382),Vector3(w+0.15,0.074,0.31),"granite")

func _annex() -> void:
	# Enclosed terrace and lowered canvas blinds to the right of the entrance.
	box(9.58,-0.46,-5.43,7.53,3.55,3.75,0xebd2b1)
	solid(Vector3(13.365,1.27,-3.56),Vector3(7.53,3.56,3.75))
	box(9.64,-0.47,-1.74,7.48,0.96,0.18,0xe5ccab)
	for j in 3:
		var x := 10.91+j*2.445
		cbox(Vector3(x,1.46,-1.625),Vector3(2.23,1.74,0.154),0x6a6158)
		for s in [-1,1]:
			for k in 4:
				box(x+0.97*s-s*k*0.105-0.058,0.6,-1.54,0.104,1.72,0.037+0.024*(k%2),0xdbcab7 if k%2 else 0xcbbca8)
		cbox(Vector3(x-1.157,1.35,-1.51),Vector3(0.13,3.47,0.113),CANVAS)
	roof([Vector3(9.4,2.95,-1.25),Vector3(17.37,2.95,-1.25),Vector3(17.37,4.24,-6.02),Vector3(9.4,4.24,-6.02)])
	cbox(Vector3(13.39,2.86,-1.25),Vector3(7.93,0.19,0.21),CANVAS)
	cbox(Vector3(13.39,2.647,-1.26),Vector3(7.9,0.251,0.17),INK)
	_board(BAR,13.39,2.653,-1.145,5.51,0.206,CANVAS,true)
	# Masonry barbecue outside the left window.
	for x in [0.26,0.88,1.5]:
		box(x-0.059,-0.14,0.48,0.118,1.15,0.69,"hormigon")
	for y in [0.43,0.95]:
		box(0.13,y,0.44,1.51,0.093,0.8,"bordillo")
	cbox(Vector3(0.89,1.28,0.586),Vector3(1.34,0.49,0.265),INK)
	for x in [0.28,1.51]:
		box(x-0.068,1.029,0.51,0.136,0.522,0.63,"bordillo")
	box(0.134,1.56,0.393,1.5,0.08,0.86,"hormigon")
	quad(Vector3(0.16,1.63,1.218),Vector3(1.6,1.63,1.218),Vector3(1.089,2.14,0.8),Vector3(0.69,2.14,0.8),"bordillo",Vector3(0,0.65,0.76))
	box(0.706,1.91,0.457,0.361,0.61,0.35,0x443937)
	solid(Vector3(0.88,0.88,0.84),Vector3(1.51,1.86,0.78))

func _pt(x: float,z: float) -> Vector3:
	return Vector3(x,ground(x,z)+LIFT,z)

func _terrace() -> void:
	var lot := PackedVector2Array([spot(-0.49,0),spot(-0.49,8.85),spot(1.6,9.12),
		spot(17.45,1.43),spot(17.45,-1.88),spot(9.61,-1.88),spot(9.61,0)])
	_no_furniture(lot)
	_lay_map(lot,LIFT,"verde")
	_lay_map(PackedVector2Array([spot(7.12,0.19),spot(8.99,0.17),spot(7.01,6.52),spot(4.99,7.44)]),LIFT+0.017,"paseo")
	# Low reed screen stops at the passage from the avenue.
	_screen(Vector2(7.34,5.92),Vector2(17.22,1.22))
	_screen(Vector2(17.22,1.22),Vector2(17.22,-1.69))
	for p in [Vector2(2.14,2.43),Vector2(5.48,2.43),Vector2(1.35,4.72),
			Vector2(4.41,4.72),Vector2(2.86,6.94),Vector2(10.98,0.18),
			Vector2(14.55,0.18),Vector2(9.78,2.63),Vector2(12.81,2.12)]:
		_table(p.x,p.y)
	for p in [Vector2(3.76,2.39),Vector2(2.87,4.72),Vector2(12.69,0.2),Vector2(11.26,2.42)]:
		_parasol(p.x,p.y)
	_elm(0.59,7.59)
	_elm(15.97,1.32)
	for x in [0.45,1.49]:
		cbox(_pt(x,8.64)+Vector3.UP*0.21,Vector3(0.23,0.49,0.23),"granite")

func _table(x: float,z: float) -> void:
	var b := _pt(x,z)
	centres.append(spot(x,z))
	drum(b,0.29,0.25,0.046,INK,10)
	drum(b,0.057,0.057,0.769,INK,8)
	cbox(b+Vector3.UP*0.78,Vector3(0.86,0.073,0.82),0x272728)
	solid(b+Vector3.UP*0.4,Vector3(0.85,0.84,0.81))
	for s in [-1,1]:
		var c := _pt(x+0.84*s,z)
		chairs.append(spot(c.x,z))
		tables.append(Vector2(x+0.215*s,z))
		for j in [-1,1]:
			for k in [-1,1]:
				bar(c+Vector3(j*0.24,-0.047,k*0.21),c+Vector3(j*0.173,0.445,k*0.173),0.033,0.033,0xb5b7b2)
			bar(c+Vector3(0.19*s,0.45,j*0.19),c+Vector3(0.286*s,0.91,j*0.211),0.035,0.035,INK)
			bar(c+Vector3(0.22*s,0.65,j*0.211),c+Vector3(-0.156*s,0.64,j*0.211),0.037,0.046,INK)
		cbox(c+Vector3.UP*0.45,Vector3(0.47,0.058,0.477),INK)
		cbox(c+Vector3(s*0.25,0.797,0),Vector3(0.064,0.29,0.456),0x303134)
		solid(c+Vector3.UP*0.31,Vector3(0.44,0.61,0.43))
		seat(c.x,c.y+0.48,c.z,0.218,Vector3(-s,0,0))

func _parasol(x: float,z: float) -> void:
	var b := _pt(x,z)
	drum(b,0.251,0.22,0.076,INK,9)
	drum(b,0.032,0.029,2.87,0x887663,8)
	for i in 9:
		var d := Vector3(sin(i*TAU/9),0,cos(i*TAU/9))
		var e := 0.079 if i%2 else 0.0
		drum(b+d*0.149+Vector3.UP*(1.16+e),0.093,0.032,0.69-e,0xe0d0b1,6)
		drum(b+d*0.095+Vector3.UP*1.83,0.071,0.103,0.711,CANVAS,6)
	drum(b+Vector3.UP*1.812,0.173,0.174,0.084,0x987755,9)
	drum(b+Vector3.UP*2.54,0.21,0.052,0.29,CANVAS,9)
	solid(b+Vector3.UP*1.12,Vector3(0.204,2.26,0.204))

func _screen(a: Vector2,b: Vector2) -> void:
	var d := b-a
	var n := ceili(d.length()/0.094)
	for i in n:
		var q := a+d*((i+0.5)/n)
		var base := _pt(q.x,q.y)
		bar(base-Vector3.UP*0.041,base+Vector3.UP*(1.04+0.075*sin(i*2.1)),0.09,0.069,[0x90765b,0xb99d73,0x9b805f][i%3])
	var spans := ceili(d.length()/1.85)
	for i in spans:
		var p := a+d*float(i)/spans
		var q := a+d*float(i+1)/spans
		var u := _pt(p.x,p.y)
		var v := _pt(q.x,q.y)
		for y in [0.21,0.86]:
			bar(u+Vector3.UP*y,v+Vector3.UP*y,0.122,0.057,0x62584d)
		bar(u,u+Vector3.UP*1.12,0.107,0.108,0x524c44)
		solid((u+v)/2+Vector3.UP*0.51,Vector3(u.distance_to(v),1.08,0.122),-d.angle())

func _elm(x: float,z: float) -> void:
	var b := _pt(x,z)
	drum(b-Vector3.UP*0.07,0.68,0.663,0.22,0x93583d,16)
	drum(b+Vector3.UP*0.146,0.586,0.58,0.022,0x67513a,16)
	drum(b,0.375,0.234,3.65,0x64503f,10)
	solid(b+Vector3.UP*1.77,Vector3(0.72,3.59,0.72))
	for i in 9:
		var a := i*2.4+x
		var top := b+Vector3(1.83*sin(a),5.72+(i%3)*1.18,1.83*cos(a))
		bar(b+Vector3.UP*(2.14+0.14*i),top,0.16,0.205,0x594131)
		ball(top,1.74,[0x546c39,0x678441,0x809343][i%3],1.22,9,5)
