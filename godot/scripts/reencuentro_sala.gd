extends "res://scripts/trasgo_sala.gd"
## Viñas. Shared dining aisle, table service and door protocol. A light
## cafe at the front and two dressed tables beyond the plaster arch.
const SHOP_W := HALF
const SHOP_D := D
const SHOP_H := TALL
const PLASTER := 0xe9e1d8
const MILK := 0xfff9ec
const BIRCH := 0xd9bf9f
const BOTTLE := 0x22584c
const BLUSH := 0xc98e89
const COPPER := 0xb6653c
const INK := 0x26242c

func _init() -> void:
	origin = Vector2(2370,-1300)
	dishes = ["tostada","flan","gachas","solomillo"]
	prices = [2,3,7,12]
	menu_key = "re_menu"
	bar_key = "re_bar"
	guest_key = "re_lunch"
	outdoor_key = "re_porch"
	service.lane_x = 0.52
	uniform = BOTTLE
	staff_looks = {
		"Barra":{"face":1,"hair_style":1,"hair":0x5b483b,"eyes":0},
		"Sala":{"hair":0x803b26,"earrings":1},
		"Terraza":{"face":5,"hair":0x33231c,"hair_style":3}
	}
	dining_name = "ComedorReencuentro"
	closed_key = "re_closed"
	machine_type = 0

func _hall() -> void:
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Parts.col(0x91a3dd)
	glow.emission_enabled = true
	glow.emission = Parts.col(0x779bfd)
	glow.emission_energy_multiplier = 0.43
	_mats["halo"] = glow
	box(-HALF,-0.14,0,HALF*2,0.14,D,"granite")
	box(-HALF,TALL,0,HALF*2,0.157,D,0xd4d0ca)
	for z in [-0.081,D+0.081]:
		_block(Vector3(0,TALL/2,z),Vector3(HALF*2,TALL,0.162),PLASTER)
	for s in [-1,1]:
		var x: float = HALF*s
		_block(Vector3(x+s*0.081,TALL/2,D/2),Vector3(0.162,TALL,D),PLASTER)
		box(x-0.037,0,0.015,0.074,0.136,D-0.03,0x89776b)
		box(x-0.114,TALL-0.223,0.02,0.228,0.251,D-0.04,MILK)
		box(x-0.132,TALL-0.24,0.037,0.264,0.035,D-0.074,"foco")
		for i in 3:
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(x,0,1.77+i*3.59))
			if s==1:
				if i==1:
					_clock()
				else:
					_curtains()
			elif i==0:
				_herbs()
			elif i==2:
				_prints()
			home()
	box(-1.232,0,0.032,2.464,2.56,0.083,INK)
	for x in [-1.128,0.049]:
		box(x,0.117,0.121,1.071,2.307,0.035,0x77949c)
		box(x+0.046,0.924,0.158,0.979,0.074,0.061,SILVER_FRAME)
		box(x+0.178,0.181,0.165,0.719,0.52,0.041,0x9caeae)
	box(-0.49,2.696,0.017,0.98,0.318,0.089,BOTTLE)
	_sign("SALIDA",Vector3(0,2.849,0.125),56,MILK,0.0031)
	_xf = Transform3D(Basis.IDENTITY,Vector3(4.14,0,0))
	_curtains()
	home()
	_xf = Transform3D(Basis.IDENTITY,Vector3(-4.18,0,0))
	_prints()
	home()
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(4.15,0,D))
	_clock()
	for x in [-2.42,2.42]:
		_xf.origin.x = 4.15+x
		_herbs()
	home()
	# The arch frames the private dining area without closing the central aisle.
	for x in [1.961,6.755]:
		_block(Vector3(x,TALL/2,7.764),Vector3(0.313,TALL,0.338),MILK)
		box(x-0.218,0.032,7.542,0.436,0.251,0.444,BIRCH)
		box(x-0.248,3.015,7.513,0.496,0.187,0.502,PLASTER)
	box(1.71,3.248,7.58,5.298,0.723,0.368,MILK)
	box(1.754,3.21,7.55,5.212,0.063,0.448,BIRCH)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(4.36,0,7.568))
	_sign("Celebraciones",Vector3(0,3.543,0.033),78,BOTTLE,0.005,false,preload("res://assets/fuentes/KaushanScript-Regular.ttf"))
	home()
	for z in [2.73,6.42,10.05]:
		for x in [-4.22,4.13]:
			if x>0 or z<9:
				_lamp(x,z)
			var bulb := OmniLight3D.new()
			bulb.position = Vector3(x,2.86,z)
			bulb.light_cull_mask = INDOORS
			bulb.light_color = Parts.col(0xffeddb)
			bulb.light_energy = 0.68
			bulb.omni_range = 5.94
			bulb.omni_attenuation = 0.57
			bulb.shadow_enabled = false
			add_child(bulb)

func _lamp(x: float,z: float) -> void:
	drum(Vector3(x,3.847,z),1.137,1.221,0.113,MILK,32)
	drum(Vector3(x,3.809,z),1.053,1.055,0.037,"halo",32)
	drum(Vector3(x,3.793,z),0.886,0.922,0.014,0xd3cfea,32)
	for k in 3:
		var px := x+cos(k*TAU/3)*0.43
		var pz := z+sin(k*TAU/3)*0.43
		var h := 2.81+k*0.147
		drum(Vector3(px,h+0.157,pz),0.013,0.013,3.651-h,INK,7)
		drum(Vector3(px,h,pz),0.152,0.069,0.168,MILK,10)
		ball(Vector3(px,h-0.041,pz),0.128,"foco",0.76,10,5)

func _curtains() -> void:
	box(-1.438,0.952,0.017,2.876,1.797,0.096,INK)
	for i in 3:
		var x := -1.368+i*0.932
		box(x,1.01,0.12,0.869,1.673,0.038,0x668694)
		for j in 9:
			box(x+0.004+j*0.095,1.029,0.171+(j%2)*0.031,0.094,1.025+(j%3)*0.009,0.034,MILK if j%2==0 else 0xdad7d2)
		box(x-0.006,2.111,0.179,0.88,0.034,0.047,SILVER_FRAME)
	box(-1.496,0.889,0.029,2.992,0.068,0.252,BIRCH)

func _clock() -> void:
	slab(oval(0,2.08,0.753,0.753,36),0.089,0.074,INK)
	slab(oval(0,2.08,0.707,0.707,36),0.112,0.02,BIRCH)
	for i in 12:
		var d := Vector3(sin(i*PI/6),cos(i*PI/6),0)
		var p := Vector3(0,2.08,0.136)
		bar(p+d*0.55,p+d*0.676,0.033,0.043,INK)
	for v in [Vector3(-0.258,0.277,0),Vector3(0.203,0.495,0)]:
		bar(Vector3(0,2.08,0.184),Vector3(0,2.08,0.184)+v,0.037,0.041,INK)
	ball(Vector3(0,2.08,0.206),0.068,COPPER,1,9,5)
	for x in [-1.35,1.35]:
		_flower(x,2.08,0.43)

func _prints() -> void:
	for i in 3:
		_flower((i-1)*1.043,2.034+0.187*(i%2),0.477)

func _flower(x: float,y: float,r: float) -> void:
	box(x-r,y-r,0.019,2*r,2*r,0.069,BIRCH)
	box(x-r+0.041,y-r+0.041,0.093,2*r-0.082,2*r-0.082,0.024,MILK)
	for j in 10:
		var a := j*PI/5
		slab(oval(x+cos(a)*r*0.42,y+sin(a)*r*0.42,r*0.237,r*0.237,9),0.136+0.013*(j%2),0.011,WINE if j%2 else BLUSH)
	slab(oval(x,y,r*0.282,r*0.282),0.169,0.014,0xd3a652)

func _herbs() -> void:
	for x in [-0.422,0.422]:
		box(x-0.029,0.756,0.019,0.058,2.233,0.088,BIRCH)
	for i in 4:
		var y := 0.866+i*0.56
		box(-0.401,y,0.038,0.802,0.048,0.223,BIRCH)
		var x := -0.17+0.34*(i%2)
		drum(Vector3(x,y+0.051,0.186),0.101,0.139,0.199,MILK,9)
		for j in 5:
			ball(Vector3(x+0.115*cos(j*2.52),y+0.266+sin(j*3.86)*0.065,0.243+j*0.025),0.09,LEAF if j%2 else BOTTLE,1.51,7,4)

func _counter() -> void:
	_block(Vector3(-3.52,0.506,10.127),Vector3(6.142,1.012,0.864),MILK)
	box(-6.713,1.017,9.578,6.386,0.077,1.084,INK)
	box(-6.548,0.021,9.668,6.05,0.116,0.049,SLATE)
	box(-6.491,0.932,9.654,5.978,0.056,0.064,"foco")
	for i in 5:
		var x := -5.95+i*1.259
		drum(Vector3(x,2.96,9.82),0.243,0.112,0.285,MILK,12)
		drum(Vector3(x,2.914,9.82),0.215,0.215,0.041,"foco",12)
		drum(Vector3(x,3.251,9.82),0.017,0.017,0.69,INK,7)
	for x in [-5.91,-4.793,-1.205]:
		for a in [-1,1]:
			for b in [-1,1]:
				box(x+a*0.201-0.025,0,9.16+b*0.206-0.025,0.05,0.773,0.05,MILK)
			box(x+a*0.2-0.025,0.759,8.91,0.05,0.601,0.05,MILK)
		box(x-0.248,0.774,8.858,0.496,0.08,0.501,BOTTLE)
		for i in 3:
			box(x-0.172,0.972+i*0.149,8.911,0.344,0.054,0.049,MILK)
		solid(Vector3(x,0.52,9.12),Vector3(0.497,1.04,0.512))
	# Keep the middle of the worktop clear for meals.
	for i in 4:
		var x := -5.47+i*0.321
		var h := 0.597-0.055*i
		drum(Vector3(x,1.096,10.381),0.121,0.091,0.101,INK,10)
		drum(Vector3(x,1.201,10.381),0.088,0.058,h,COPPER,11)
		box(x-0.039,1.152+h,10.132,0.078,0.086,0.28,COPPER)
		box(x-0.024,1.07+h,10.11,0.048,0.13,0.056,INK)
	box(-1.264,1.103,10.308,0.731,0.357,0.312,SLATE)
	box(-1.206,1.182,10.283,0.609,0.208,0.038,INK)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(-3.521,0,D))
	box(-2.01,1.049,0.021,4.02,2.322,0.085,BOTTLE)
	_sign("El Reencuentro",Vector3(0,3.026,0.135),86,MILK,0.0053,false,preload("res://assets/fuentes/KaushanScript-Regular.ttf"))
	for i in dishes.size():
		_sign(Loc.t("tr_"+dishes[i])+"    "+str(prices[i])+" €",Vector3(0,2.57-i*0.314,0.145),51,MILK,0.00435,false,_letra())
	for s in [-1,1]:
		for j in 3:
			var y := 0.909+j*0.701
			box(s*2.877-0.693,y,0.051,1.386,0.069,0.336,BIRCH)
			for k in 5:
				var p := Vector3(s*2.877-0.528+k*0.258,y+0.071,0.236)
				drum(p,0.084,0.069,0.327,[LEAF,WINE,BOTTLE,COPPER][(j+k)%4],8)
				drum(p+Vector3.UP*0.324,0.051,0.038,0.136,INK,8)
				drum(p+Vector3.UP*0.063,0.091,0.084,0.143,MILK,8)
	home()

func _dining_table(x: float,z: float,_inside: bool) -> void:
	var party := z>9 or (z>5 and x>0)
	var wood := MILK if party else BIRCH
	solid(Vector3(x,0.42,z),Vector3(1.318,0.84,1.128))
	if not party:
		box(x-0.671,0.762,z-0.575,1.342,0.092,1.15,wood)
	else:
		box(x-0.688,0.575,z-0.59,1.376,0.276,1.18,BOTTLE)
		box(x-0.151,0.851,z-0.606,0.302,0.019,1.212,MILK)
	for s in [-1,1]:
		var cx: float = x+s*1.088
		for a in [-1,1]:
			box(x+s*0.581-0.037,0,z+a*0.491-0.037,0.074,0.777,0.074,wood)
			for b in [-1,1]:
				box(cx+0.205*b-0.029,0,z+0.209*a-0.029,0.058,0.493,0.058,wood)
			bar(Vector3(cx+s*0.228,0.442,z+0.211*a),Vector3(cx+s*0.655,1.13,z+0.211*a),0.055,0.057,wood)
		box(cx-0.254,0.445,z-0.254,0.508,0.078,0.508,wood)
		box(cx-0.232,0.525,z-0.224,0.464,0.039,0.448,BOTTLE)
		for k in 3:
			box(cx+s*(0.46+k*0.084)-0.025,0.806+0.131*k,z-0.189,0.05,0.058,0.378,wood)
		drum(Vector3(x+s*0.381,0.865,z+0.086),0.219,0.248,0.008,0xb02f3c if party else MILK,16)
		drum(Vector3(x+s*0.396,0.862,z-0.341),0.043,0.058,0.131,0x99b3ae,10)
		solid(Vector3(cx,0.295,z),Vector3(0.435,0.59,0.444))
		seat(cx,0.56,z,0.23,Vector3(-s,0,0))
		chairs.append(spot(cx,z))
		tables.append(Vector2(x+s*0.381,z+0.086))
	drum(Vector3(x,0.875,z-0.177),0.063,0.081,0.171,0x638d87,9)
	for i in 5:
		var p := Vector3(x+cos(i*2.38)*0.093,1.131+i*0.024,z-0.177+sin(i*2.38)*0.088)
		bar(Vector3(x,1.028,z-0.177),p,0.016,0.017,LEAF)
		ball(p,0.069,[MILK,BLUSH,WINE][i%3],1,8,4)

func _food(i: int) -> void:
	if i==0:
		super._food(i)
	elif i==1:
		drum(Vector3.UP*0.052,0.145,0.145,0.011,0x884022,14)
		drum(Vector3.UP*0.064,0.113,0.084,0.138,0xffd98b,12)
		drum(Vector3.UP*0.204,0.086,0.084,0.014,0xa65023,12)
	elif i==2:
		drum(Vector3.UP*0.054,0.154,0.167,0.049,0xdd9c4d,15)
		for j in 5:
			box(-0.116+j*0.044,0.105,0.057*cos(j*4),0.036,0.036,0.068,0x9b4726)
	else:
		super._food(i)
