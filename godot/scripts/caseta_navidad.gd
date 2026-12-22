extends "res://scripts/obra.gd"

const PINE := 0x215643
const RED := 0xa82b35
const GOLD := 0xe9b35d
const LINEN := 0xfff1d8
const WOOD := 0x975834
const Furniture = preload("res://scripts/mueble.gd")
const Neighbor = preload("res://scripts/npc.gd")
var display := Node3D.new()
var shutter := Node3D.new()
var clerk
var customers := []
var table_shape: CollisionShape3D

func build(index: int,lights) -> void:
	add_child(display)
	add_child(shutter)
	var caravan := index==6
	var cloth: int = [RED,PINE,0x94465a,0x365466,0x3e6b52,0x9a5743,0x79d4ce,RED][index]
	if caravan:
		_trailer(lights)
	else:
		_tent(cloth,lights)
		if index in [4,5]: _backdrop(index)
	var label := _text(Loc.t("na_stalls")[index],Vector3(0,2.714,1.47) if not caravan else Vector3(0.35,2.649,1.195),78,0x78324c if caravan else 0xfff3cf)
	label.font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else preload("res://scripts/menu.gd").paint_font()
	label.pixel_size = minf(0.0044,2.71/label.font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,78).x)
	label.visibility_range_end = 48
	_commit()
	body = StaticBody3D.new()
	add_child(body)
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = Vector3(4.15,2.55,2.48)
	cs.position.y = 1.275
	body.add_child(cs)
	if caravan:
		_hatch()
	else:
		_curtain(cloth)
	_commit_merged(shutter)
	if caravan:
		_counter()
	else:
		_table(cloth,index)
	_shelves(index)
	_stock(index)
	_commit_merged(display)
	clerk = _person(index,Vector3(0,0.22,0.03),true)
	if index in [0,1,2,4,5,7]:
		var side := -1.0 if index in [1,7] else 1.0
		_visitor((index+3)%8,Vector3(side*1.41,0,2.12),PI+side*0.52)
	if caravan:
		_visitor(4,Vector3(-2.16,0,1.96),-1.74)
		_visitor(0,Vector3(-3.89,0,1.72),1.43)
		_visitor(1,Vector3(1.77,0,2.32),PI+0.74)

func _tent(cloth: int,lights) -> void:
	var ridge := Vector3(0,3.54,0)
	for side in [-1,1]:
		var a := Vector3(side*2.19,2.58,1.35)
		var b := Vector3(side*2.19,2.58,-1.35)
		tri(a,b,ridge,0xf5dfbd,Vector3(side,2,0).normalized())
		var e := a if side==1 else b
		tri(e,Vector3(-e.x,e.y,e.z),ridge,LINEN,Vector3(0,1,side).normalized())
		for z in [-1,1]:
			cbox(Vector3(side*2.02,1.34,z*1.14),Vector3(0.082,2.68,0.082),WOOD)
		cbox(Vector3(side*2.05,1.28,-0.87),Vector3(0.035,2.53,0.55),0xf0dec3)
		cbox(Vector3(side*2.15,2.47,0),Vector3(0.065,0.24,2.69),LINEN)
		cbox(Vector3(0,2.47,side*1.31),Vector3(4.36,0.24,0.08),LINEN)
		cbox(Vector3(0,2.36,side*1.31),Vector3(4.36,0.045,0.1),cloth)
	cbox(Vector3(0,1.28,-1.16),Vector3(4.12,2.53,0.045),0xeed9b7)
	# Faldón ondulado, pino y bolas.
	for j in 35:
		var x := (j-17)*0.124
		var y := 2.45-0.18*sin(absf(x)*PI/2.1)
		ball(Vector3(x,y,1.38),0.108,PINE if j%2 else 0x317456,0.94,7,5)
		if j%4==1: ball(Vector3(x,y-0.056,1.461),0.069,GOLD if j%8==1 else RED)
	cbox(Vector3(0,2.702,1.39),Vector3(2.94,0.494,0.09),GOLD)
	cbox(Vector3(0,2.702,1.413),Vector3(2.89,0.449,0.092),cloth)
	var wires = lights._group(self,Vector3.ZERO)
	for j in 28:
		var x := (j-14)*0.15
		var a := Vector3(x,2.36-0.18*sin(absf(x)*PI/2.1),1.465)
		lights._line(a,a-Vector3.UP*0.062,0.011,lights.WIRE,false)
		lights._line(a-Vector3.UP*0.063,a-Vector3.UP*0.121,0.033,lights.WARM)
	lights._finish(wires,64)

func _backdrop(index: int) -> void:
	# La trasera de las dos carpas da al parque. Una corona con lazo y bolas.
	var center := Vector3(0,1.34,-1.25)
	for k in 27:
		var v := Vector3.UP.rotated(Vector3.BACK,k*TAU/27)
		var p := center+v*0.67
		ball(p,0.18,0x337352 if k%2 else PINE,1,7,5)
		if k%3==1: ball(p+Vector3.FORWARD*0.15,0.083,GOLD if k%2 else RED,1,7,4)
	var knot := center+Vector3(0,0.59,-0.23)
	var ribbon := RED if index==4 else GOLD
	for s in [-1,1]:
		ball(knot+Vector3(0.185*s,0,0),0.165,ribbon,0.84,8,5)
		bar(knot,knot+Vector3(0.225*s,-0.401,0),0.12,0.055,ribbon)
	ball(knot+Vector3.FORWARD*0.063,0.124,ribbon)
	for s in [-1,1]:
		bar(Vector3(s*0.118,2.05,-1.256),Vector3(s*0.55,2.45,-1.256),0.036,0.035,WOOD)

func _curtain(cloth: int) -> void:
	for j in 20:
		cbox(Vector3((j-9.5)*0.204,1.25,1.147),Vector3(0.206,2.43,0.08 if j%2 else 0.045),0xf2e5d0 if j%2 else 0xd7c8b3)
	for j in [0.2,0.3]:
		cbox(Vector3(0,j,1.21),Vector3(4.09,0.052,0.033),cloth)

func _table(cloth: int,index: int) -> void:
	cbox(Vector3(0,0.11,0),Vector3(2.6,0.22,1.1),WOOD)
	cbox(Vector3(0,0.48,0.91),Vector3(3.96,0.89,0.72),cloth)
	cbox(Vector3(0,0.92,0.91),Vector3(4,0.065,0.75),LINEN)
	for h in [0.19,0.73]: cbox(Vector3(0,h,1.28),Vector3(3.96,0.032,0.02),GOLD)
	if index in [2,3,5]:
		# Manteles de rayas, con un dobladillo claro.
		for k in 27:
			cbox(Vector3((k-13)*0.145,0.48,1.283),Vector3(0.045,0.83,0.015),0xdabda0)
		return
	for i in 12:
		var a := Vector3((i-5.5)*0.3,0.49,1.296)
		if i%2==1:
			ball(a,0.034,GOLD,1,7,4)
		else:
			for ray in 3:
				var v := Vector3.UP.rotated(Vector3.BACK,ray*PI/3)*0.116
				bar(a-v,a+v,0.024,0.026,LINEN)
				for s in [-1,1]: ball(a+v*s*0.82,0.022,LINEN,1,6,3)

func _shelves(index: int) -> void:
	for j in 2:
		cbox(Vector3(0,0.77+j*0.65,-0.87),Vector3(3.96,0.07,0.51),WOOD)
		for k in 6:
			var p := Vector3((k-2.5)*0.625,0.81+j*0.65,-0.87)
			if index in [0,1,6,7]:
				for side in [-1,1]:
					var jar: Vector3 = p+Vector3.RIGHT*side*0.134
					var h := 0.28+0.05*((k+j)%3)
					drum(jar,0.111,0.111,h,[0x664026,0x966934,0x655437][(index+k+j)%3])
					drum(jar+Vector3.UP*0.075,0.116,0.116,0.126,LINEN)
					drum(jar+Vector3.UP*h,0.115,0.115,0.056,RED if k%2==0 else PINE)
			else:
				_gift(p,0.31+0.048*((k+index)%3),[RED,PINE,0xcd925f][(index+k+j)%3])

func _visitor(i: int,at: Vector3,turn: float) -> void:
	var n = _person(i,at,false)
	n.rotation.y = turn
	customers.append(n)

func _person(i: int,at: Vector3,sells: bool):
	var n = Neighbor.new()
	var outfit := {"skin":[0xf5ba8e,0xd78e67,0xeca17d][i%3],"top":[1,3,4,0][i%4],
		"shirt":[0x1e5864,0x823143,0x497e56,0xcc7446,0xc79955,0x577886,0x6d4526,0x93492b][i],
		"shirt2":LINEN,"pants":0x403846,"hair_style":[5,1,16,2,7,10,0,11][i],
		"hair":[0x452a21,0x805038,0x33231f,0xaeaca6][i%4],"hat":["invierno","beret","","duende","","lana","chef",""][i] if sells else ["lana","invierno","beret","lana"][i%4],
		"hat_color":0x455975 if sells else [0xb78456,0x8e4249,0x396453,0x465b73][i%4],"glasses":1 if i in [3,7] else 0}
	n.merge_ok = true
	n.setup(outfit)
	n.look_data = outfit
	n.display_name = Loc.t("na_stalls")[i]
	n.voice = "old_m" if i%2 else "old_f"
	n.collision_layer = 0
	n.collision_mask = 0
	display.add_child(n)
	n.position = at
	return n

func _gift(at: Vector3,r: float,c: int) -> void:
	cbox(at+Vector3.UP*r*0.5,Vector3.ONE*r,c)
	for w in [Vector3(r+0.012,r+0.012,0.055),Vector3(0.055,r+0.012,r+0.012)]:
		cbox(at+Vector3.UP*r*0.5,w,GOLD)
	for side in [-1,1]: ball(at+Vector3(side*0.05,r+0.025,0),0.054,LINEN,0.58,7,4)

func _sample(id: String,x: float,s := 1.0) -> void:
	var m = Furniture.new()
	display.add_child(m)
	m.build(id,false)
	m.rotation.y = PI
	m.position = Vector3(x,0.958,0.96)
	m.scale = Vector3.ONE*s
	for child in m.get_children(): child.layers = 1

func _stock(index: int) -> void:
	match index:
		0,1,6:
			for k in 4:
				var x := (k-1.5)*0.935
				if index==6:
					if k==0: continue
					x -= 0.08
				if index==6 and k==3:
					drum(Vector3(x,0.96,0.9),0.219,0.219,0.65,0xacb5b6)
					drum(Vector3(x,1.61,0.9),0.24,0.16,0.06,0x37302c)
					cbox(Vector3(x,1.095,1.14),Vector3(0.069,0.135,0.17),0x383128)
					continue
				cbox(Vector3(x,0.99,0.92),Vector3(0.85,0.08,0.64),WOOD)
				for j in 6:
					var v := Vector3(x+(j%3-1)*0.257,1.03,0.772+floorf(j/3.0)*0.31)
					if index==1:
						drum(v,0.106,0.106,0.29,0x89833a if k%2 else 0x974323)
						drum(v+Vector3.UP*0.1,0.109,0.109,0.108,LINEN)
						drum(v+Vector3.UP*0.29,0.115,0.115,0.042,GOLD)
					elif index==0:
						drum(v,0.109,0.1,0.106,0xd98b41)
						ball(v+Vector3.UP*0.11,0.093,LINEN if k%2 else 0x793d24,0.28)
					else:
						drum(v,0.073,0.107,0.206,LINEN)
						if k==2: drum(v+Vector3.UP*0.201,0.097,0.097,0.01,0x572717)
						else:
							for b in [-1,0,1]: bar(v+Vector3.UP*0.1,v+Vector3(b*0.083,0.41,0),0.056,0.056,GOLD)
		2:
			for j in 5: _sample(["m_oso","m_muneca","m_pelota"][j%3],(j-2)*0.73)
		3:
			for side in [-1,1]:
				for j in 3:
					var v := Vector3(side*(0.62+j*0.5),0.96,0.93)
					drum(v,0.2,0.008,0.44,RED if side>0 else PINE)
					drum(v,0.215,0.215,0.082,LINEN)
					ball(v+Vector3.UP*0.44,0.07,LINEN)
		4,5:
			for side in [-1,1]:
				_sample("na_abeto" if index==4 else "na_portal",side*1.31,0.61 if index==4 else 0.95)
				_sample("na_flor" if index==4 else "na_velas",side*0.49)
		7:
			drum(Vector3(-1.27,0.96,0.91),0.31,0.34,0.36,0x929395)
			drum(Vector3(-1.27,1.32,0.91),0.35,0.35,0.023,0xd68d2c)
			for k in 7: drum(Vector3(-0.58,0.96+k*0.033,0.91),0.11,0.19,0.047,LINEN)
			_sample("m_oso",1.3)
			_gift(Vector3(0.73,0.96,0.91),0.39,PINE)

const MINT := 0x55c6c3
const ENAMEL := 0xfff6e5
const ROSE := 0xec98aa
const COCOA := 0x623643
const CHROME := 0xc3ced1

func _trailer(lights) -> void:
	# La caja curvada deja el hueco del mostrador abierto. La puerta queda a la izquierda.
	var hull := PackedVector2Array([Vector2(-2.01,0.46),Vector2(-2.19,0.61),Vector2(-2.22,1.52),
		Vector2(-2.09,2.38),Vector2(-1.91,2.71),Vector2(-1.62,2.88),Vector2(1.59,2.88),
		Vector2(1.9,2.74),Vector2(2.12,2.39),Vector2(2.23,1.43),Vector2(2.18,0.65),Vector2(2.02,0.46)])
	slab(hull,-1.06,0.06,ENAMEL)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	slab(hull,1.12,0,ENAMEL)
	cbox(Vector3(0,0.697,1.13),Vector3(4.32,0.47,0.036),MINT)
	_xf = Transform3D.IDENTITY
	for j in hull.size():
		var a := Vector3(hull[j].x,hull[j].y,0)
		var b := Vector3(hull[j-1].x,hull[j-1].y,0)
		var v := Vector3.BACK*1.12
		var normal := (b-a).cross(Vector3.BACK).normalized()
		quad(a-v,b-v,b+v,a+v,ENAMEL,normal)
		quad(a-v,b-v,b+v,a+v,0xe9dcc9,-normal)
		for k in [-1,1]: bar(a+v*k,b+v*k,0.056,0.052,CHROME)
	cbox(Vector3(0,0.69,0),Vector3(4.403,0.54,2.23),MINT)
	for j in 5: cbox(Vector3(0,0.506+j*0.095,0),Vector3(4.426,0.017,2.266),0x92deda)
	cbox(Vector3(0,0.952,0),Vector3(4.46,0.048,2.284),ENAMEL)
	slab(PackedVector2Array([Vector2(-2.21,0.96),Vector2(-0.96,0.96),Vector2(-0.96,2.35),
		Vector2(1.82,2.35),Vector2(1.82,0.96),Vector2(2.21,0.96),Vector2(2.23,1.43),
		Vector2(2.12,2.39),Vector2(1.9,2.74),Vector2(1.59,2.88),Vector2(-1.62,2.88),
		Vector2(-1.91,2.71),Vector2(-2.09,2.38),Vector2(-2.22,1.52)]),1.121,0.085,ENAMEL)
	for side in [-1,1]:
		_xf = Transform3D(Basis(Vector3.UP,PI if side<0 else 0.0),Vector3.ZERO)
		cbox(Vector3(0,0.745,1.11),Vector3(0.94,0.085,0.29),CHROME)
		for rim in [[0.38,1.205,0x2e2933],[0.249,1.224,CHROME],[0.197,1.242,0x676978],[0.12,1.255,CHROME]]:
			slab(oval(0,0.37,rim[0],rim[0],20),rim[1],0.125 if rim[0]>0.3 else 0.026,rim[2])
		for j in 6:
			var a := j*PI/3
			slab(oval(0.158*cos(a),0.37+0.158*sin(a),0.024,0.024,6),1.25,0,0x2e2933)
		for k in [-1,1]:
			bar(Vector3(k*1.75,0.48,0.86),Vector3(k*1.93,0,0.86),0.06,0.06,0x5e5660)
	_xf = Transform3D.IDENTITY
	cbox(Vector3(-1.5,1.416,1.146),Vector3(0.833,1.95,0.052),0x497878)
	cbox(Vector3(-1.5,1.416,1.179),Vector3(0.768,1.871,0.035),MINT)
	cbox(Vector3(-1.5,1.665,1.206),Vector3(0.759,1.307,0.03),ENAMEL)
	cbox(Vector3(-1.5,1.84,1.23),Vector3(0.55,0.67,0.038),0x47535b)
	cbox(Vector3(-1.5,1.84,1.251),Vector3(0.48,0.604,0.02),0xa2c8ce)
	for k in [-1,1]:
		cbox(Vector3(-1.5+0.16*k,1.84,1.268),Vector3(0.156,0.60,0.016),ROSE)
		cbox(Vector3(-1.5+0.16*k,1.77,1.28),Vector3(0.176,0.064,0.016),ENAMEL)
		cbox(Vector3(-1.5+0.21*k,0.118,1.285),Vector3(0.065,0.236,0.251),MINT)
	cbox(Vector3(-1.5,0.245,1.286),Vector3(0.509,0.07,0.296),MINT)
	cbox(Vector3(-1.26,1.24,1.25),Vector3(0.166,0.043,0.045),CHROME)
	cbox(Vector3(0.4,2.65,1.149),Vector3(2.95,0.435,0.05),ROSE)
	# Guirnalda corta de conífera, con el rótulo entre las dos estrellas.
	var batch = lights._group(self,Vector3.ZERO)
	for x in [-1.46,1.99]:
		lights._star(Vector3(x,2.59,1.21),0.18,lights.WARM,0.026)
	for j in 37:
		var x := (j-18)*0.103
		var y := 2.92-0.155*pow(absf(x)/1.86,5)
		ball(Vector3(x,y,1.155),0.107,PINE if j%2==0 else 0x23705b,0.87,6,4)
		if j%4==0: ball(Vector3(x,y-0.04,1.25),0.06,RED if j%8==0 else GOLD)
		else: lights._line(Vector3(x,y,1.25),Vector3(x,y-0.033,1.25),0.027,lights.WARM)
	lights._finish(batch,64)

func _hatch() -> void:
	cbox(Vector3(0.43,1.655,1.145),Vector3(2.84,1.424,0.069),COCOA)
	cbox(Vector3(0.43,1.655,1.185),Vector3(2.754,1.33,0.036),ROSE)
	# Una taza pintada en la tapa abatible.
	slab(oval(0.78,1.59,0.19,0.16),1.212,0,ENAMEL)
	slab(oval(0.78,1.59,0.126,0.1),1.216,0,ROSE)
	slab(oval(0.43,1.606,0.316,0.235),1.22,0,ENAMEL)
	cbox(Vector3(0.43,1.68,1.224),Vector3(0.632,0.19,0.023),ENAMEL)
	slab(oval(0.43,1.773,0.31,0.059),1.241,0,COCOA)
	slab(oval(0.43,1.366,0.44,0.04),1.241,0,ENAMEL)
	for j in 3:
		var a := Vector3(0.29+0.14*j,1.89,1.223)
		bar(a,a+Vector3(-0.055,0.148,0),0.03,0.026,ENAMEL)
	for x in [-0.74,1.61]: cbox(Vector3(x,1.095,1.217),Vector3(0.143,0.075,0.042),CHROME)

func _counter() -> void:
	cbox(Vector3(0.43,0.927,1.032),Vector3(2.92,0.069,0.61),ENAMEL)
	for j in 13:
		var x := -0.934+0.227*j
		var tint := ROSE if j%2==0 else ENAMEL
		bar(Vector3(x,2.365,1.13),Vector3(x,2.273,1.829),0.227,0.048,tint)
		slab(oval(x,2.259,0.114,0.091,10),1.841,0.039,tint)
	for x in [-0.942,1.799]:
		bar(Vector3(x,1.844,1.142),Vector3(x,2.268,1.813),0.034,0.034,CHROME)
	# Velador de pie y dos chocolates junto al lateral.
	var at := Vector3(-3.02,0,1.83)
	drum(at,0.36,0.28,0.072,0x69616a)
	drum(at+Vector3.UP*0.072,0.048,0.048,0.934,CHROME)
	drum(at+Vector3.UP*0.999,0.449,0.449,0.062,CHROME,20)
	for side in [-1,1]:
		var p := at+Vector3(side*0.109,1.061,side*0.173)
		drum(p,0.068,0.098,0.18,ENAMEL)
		drum(p+Vector3.UP*0.18,0.093,0.093,0.01,COCOA)
		drum(p+Vector3.UP*0.07,0.085,0.09,0.045,RED)
	table_shape = CollisionShape3D.new()
	table_shape.shape = CylinderShape3D.new()
	table_shape.shape.radius = 0.435
	table_shape.shape.height = 1.06
	table_shape.position = at+Vector3.UP*0.53
	body.add_child(table_shape)
