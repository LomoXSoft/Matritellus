extends "res://scripts/trasgo_sala.gd"
## La Partida. The glazed street door faces the central aisle. Keep the
## restaurant's service lanes clear between the five pairs of seats.
const SHOP_W := HALF
const SHOP_D := D
const SHOP_H := TALL
const CREAM := 0xffedcd
const RED := 0xab3025
const TEAL := 0x1e4846
const CHALK := 0x203333
const COPPER := 0xcf7942
const LETTERS := preload("res://assets/fuentes/KaushanScript-Regular.ttf")

var hands: Array[Node3D] = []
var minute := -1

func _init() -> void:
	origin = Vector2(2370,-1140)
	dining_name = "SalaLaPartida"
	dishes = ["tostada","tortilla","migas","gachas"]
	prices = [2,3,6,7]
	menu_key = "tp_menu"
	bar_key = "tp_bar"
	guest_key = "tp_lunch"
	enter_key = "tp_enter"
	closed_key = "tp_closed"
	uniform = RED
	machine_type = 3
	cabinet_script = preload("res://scripts/ultimo_bus.gd")
	cabinet_spot = Vector2(1.905,D-0.223)
	cabinet_angle = PI

# Only the indoor part of the shared restaurant service is in use here.
func update_service(dt: float) -> void:
	if visible:
		if minute!=int(G.clock*60):
			minute = int(G.clock*60)
			for i in hands.size():
				hands[i].rotation.z = -TAU*minute/(720.0 if i==0 else 60.0)
		service.update(open and G.indoors and G.inside_of==self,dt)

func _hall() -> void:
	box(-HALF,-0.15,0,HALF*2,0.15,D,"granite")
	box(-HALF,TALL,0,HALF*2,0.12,D,0xefe1c9)
	for z in [-0.081,D+0.081]:
		_block(Vector3(0,TALL/2,z),Vector3(HALF*2,TALL,0.162),WALL)
	for s in [-1,1]:
		var x: float = HALF*s
		_block(Vector3(x+s*0.081,TALL/2,D/2),Vector3(0.162,TALL,D),WALL)
		_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(x,0,D/2))
		_wainscot(-D/2,D)
		for j in 3:
			var u := (j-1)*3.66
			if s==1:
				if j==1:
					_picture()
				else:
					_window(u)
			elif j==0:
				_road_sign(u)
			elif j==1:
				_clock(u)
			else:
				_frame_menu(u)
		home()
	# A strip of small patterned tiles runs up the entrance aisle.
	for i in 23:
		var z := 0.28+i*0.538
		for s in [-1,1]:
			var x: float = s*0.269
			for k in [-1,1]:
				for j in [-1,1]:
					var pt := Vector3(x+k*0.1345,0.011,z+j*0.1345)
					var across := Vector3(0.1345*k,0,0)
					var along := Vector3(0,0,0.1345*j)
					var hue := TEAL if k==j else 0xb8623b
					quad(pt+across,pt+along,pt-across,pt-along,hue,Vector3.UP)
					for side in [-1,1]:
						for flip in [-1,1]:
							tri(pt+across*side,pt+along*flip,pt+across*side+along*flip,0xebd4ad,Vector3.UP)
		for side in [-1,1]:
			cbox(Vector3(side*0.585,0.003,z),Vector3(0.094,0.016,0.538),TEAL)
	_entrance_wall()
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(4.13,0,D))
	_wainscot(-3.59,7.36)
	_xf.origin.x += 0.478
	_bus_print()
	home()
	for z in [0.42,4.52,8.28,12.21]:
		box(-HALF,TALL-0.207,z-0.074,HALF*2,0.211,0.148,FRAME)
		box(-HALF+0.016,TALL-0.218,z-0.102,HALF*2-0.032,0.054,0.204,OAK)
	for z in [2.73,6.42,10.05]:
		for x in [-4.18,4.13]:
			if x<0 and z>9:
				for n in 3:
					_pendant(-5.41+1.93*n,9.98,0.232)
			else:
				_pendant(x,z,0.394)
			var bulb := OmniLight3D.new()
			bulb.position = Vector3(x,2.77,z)
			bulb.light_cull_mask = INDOORS
			bulb.light_color = Parts.col(0xffdfae)
			bulb.light_energy = 0.96
			bulb.omni_range = 6.85
			bulb.omni_attenuation = 0.58
			bulb.shadow_enabled = false
			add_child(bulb)

func _wainscot(x: float,w: float) -> void:
	box(x+0.019,0,0.018,w-0.038,1.076,0.067,FRAME)
	var count := ceili(w/0.254)
	for i in count:
		box(x+0.009+i*w/count,0.063,0.087,w/count-0.021,0.967,0.018,0x905738 if i%3 else OAK)
	box(x,1.048,0.031,w,0.094,0.158,HONEY)
	box(x+0.031,0.013,0.066,w-0.062,0.098,0.068,IRON)

func _pendant(x: float,z: float,r: float) -> void:
	drum(Vector3(x,3.01,z),0.018,0.018,0.93,IRON,8)
	drum(Vector3(x,3.12,z),0.08,0.048,0.137,COPPER,10)
	drum(Vector3(x,2.866,z),r,0.102,0.259,RED,14)
	drum(Vector3(x,2.831,z),r+0.018,r,0.037,0x6a2a27,14)
	drum(Vector3(x,2.819,z),r-0.035,r-0.035,0.016,"foco",14)
	ball(Vector3(x,2.804,z),0.092,"foco",1.12,9,5)

func _entrance_wall() -> void:
	for s in [-1,1]:
		_wainscot(-HALF if s<0 else 1.24,HALF-1.24)
		_window(4.35*s)
	box(-1.24,0,0.018,2.48,2.62,0.09,FRAME)
	for x in [-1.128,0.057]:
		box(x,0.12,0.122,1.071,2.37,0.046,0x6c979d)
		box(x,0.16,0.17,1.071,0.71,0.046,0xc99565)
		box(x,1.021,0.174,1.071,0.075,0.042,IRON)
		box(x+(0.895 if x<0 else 0.135),0.943,0.215,0.042,0.443,0.079,BRASS)
	box(-0.67,2.785,0.064,1.34,0.41,0.07,TEAL)
	_sign("SALIDA",Vector3(0,2.995,0.147),52,LINEN,0.00452)

func _window(x: float) -> void:
	# A shallow view of the parasols and the cypresses beyond the glass.
	box(x-1.412,1.15,0.016,2.824,1.97,0.085,FRAME)
	box(x-1.34,1.217,0.103,2.68,1.83,0.022,0x9fcddd)
	box(x-1.34,1.217,0.129,2.68,0.435,0.017,0xe5b786)
	for j in 5:
		var u := x-1.087+j*0.546
		slab(oval(u,1.77,0.226,0.432+j%2*0.181,9),0.161,0.011,0x568158 if j%2 else 0x375c4e)
	box(x-0.27,1.225,0.177,0.041,1.32,0.03,IRON)
	tri(Vector3(x-1.32,2.238,0.218),Vector3(x+1.023,2.238,0.218),Vector3(x-0.25,2.616,0.218),CREAM,Vector3.BACK)
	for s in [-1,1]:
		box(x+s*0.441-0.036,1.20,0.235,0.072,1.88,0.061,IRON)
	box(x-1.357,2.739,0.235,2.714,0.041,0.061,IRON)
	box(x-1.466,1.121,0.047,2.932,0.087,0.36,OAK)
	box(x-1.49,3.113,0.03,2.98,0.096,0.36,OAK)
	for i in 13:
		box(x-1.436+i*0.221,2.95,0.403,0.217,0.198,0.046,CREAM if i%2 else RED)

func _bus_print() -> void:
	# An enamel travel poster with the two decks and the old road number.
	box(-1.862,1.314,0.03,3.724,2.142,0.096,FRAME)
	box(-1.803,1.372,0.129,3.606,2.026,0.014,CREAM)
	box(-1.729,1.437,0.146,3.458,1.895,0.017,TEAL)
	_sign("LA PARTIDA",Vector3(0,3.057,0.179),78,CREAM,0.00546,false,_negrita())
	box(-1.34,1.79,0.17,2.68,0.96,0.041,RED)
	box(-1.317,2.216,0.221,2.634,0.049,0.012,0xf1ba60)
	for i in 7:
		for j in 2:
			if j==0 and i==0:
				box(-1.292,1.802,0.233,0.311,0.386,0.014,IRON)
			else:
				box(-1.292+i*0.376,1.935+j*0.452,0.233,0.317,0.264,0.013,IRON)
	for x in [-0.78,0.767]:
		slab(oval(x,1.808,0.189,0.189,16),0.251,0.017,IRON)
		slab(oval(x,1.808,0.083,0.083,12),0.278,0.011,CREAM)
	_sign("N - IV",Vector3(0,1.628,0.265),48,CREAM,0.0041)

func _road_sign(x: float) -> void:
	box(x-1.11,1.737,0.067,2.22,1.147,0.048,CREAM)
	box(x-1.054,1.79,0.12,2.108,1.041,0.016,RED)
	_sign("N-IV",Vector3(x,2.339,0.152),108,CREAM,0.0061)

func _clock(x: float) -> void:
	for k in 2:
		var r := 0.436-k*0.052
		slab(oval(x,2.561,r,r,24),0.175+k*0.063,0.062,RED if k==0 else CREAM)
	for i in 12:
		var a := PI*i/6
		var ray := Vector3(sin(a),cos(a),0)
		var c := Vector3(x,2.561,0.249)
		bar(c+ray*0.301,c+ray*0.359,0.016,0.022,IRON)
	_commit()
	for i in 2:
		var hand := Node3D.new()
		add_child(hand)
		hand.transform = _xf*Transform3D(Basis(),Vector3(x,2.561,0.273+0.026*i))
		var frame := _xf
		home()
		box(-0.016,-0.032,0,0.032,0.229+0.102*i,0.021,IRON)
		_commit_merged(hand)
		for mesh in hand.get_children():
			mesh.layers = INDOORS
		_xf = frame
		hands.append(hand)

func _frame_menu(x: float) -> void:
	box(x-1.18,1.58,0.046,2.36,1.216,0.106,OAK)
	box(x-1.123,1.632,0.16,2.246,1.112,0.022,CHALK)
	_sign("Hoy",Vector3(x,2.503,0.192),62,0xe8c06a,0.005,false,LETTERS)
	_sign("Migas y gachas",Vector3(x,2.048,0.192),60,LINEN,0.0046,false,LETTERS)

func _counter() -> void:
	_block(Vector3(-3.52,0.506,10.127),Vector3(6.142,1.012,0.864),FRAME)
	box(-6.713,1.017,9.578,6.386,0.077,1.084,0xd4bea0)
	box(-6.695,0.951,9.59,6.35,0.062,0.94,IRON)
	for i in 18:
		for j in 4:
			box(-6.564+i*0.339,0.174+j*0.191,9.66,0.33,0.181,0.041,TEAL if (j+i)%3 else 0x285657)
	bar(Vector3(-6.36,0.209,9.5),Vector3(-0.68,0.209,9.5),0.05,0.055,BRASS)
	for j in 5:
		box(-6.34+j*1.407,0.18,9.481,0.055,0.055,0.195,BRASS)
	# Espresso machine, cups and twin taps, leaving the front of the bar free.
	box(-6.673,1.096,10.016,0.964,0.616,0.529,RED)
	box(-6.587,1.18,9.993,0.794,0.322,0.031,IRON)
	for i in 3:
		var x := -6.475+i*0.277
		drum(Vector3(x,1.713,10.255),0.07,0.094,0.124,LINEN,10)
		drum(Vector3(x,1.416,9.961),0.044,0.051,0.11,BRASS,8)
		drum(Vector3(x,1.19,9.901),0.057,0.073,0.111,LINEN,10)
	for x in [-0.898,-0.579]:
		drum(Vector3(x,1.096,10.324),0.114,0.098,0.539,BRASS,10)
		box(x-0.037,1.503,10.091,0.074,0.074,0.281,IRON)
		drum(Vector3(x,1.558,10.142),0.024,0.046,0.176,RED,8)
	# The display sits on the rear edge so a served plate never clips it.
	var pane := StandardMaterial3D.new()
	pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color = Color(0.47,0.82,0.87,0.18)
	_mats["case"] = pane
	box(-5.141,1.099,10.257,3.54,0.085,0.398,SLATE)
	box(-5.141,1.554,10.257,3.54,0.031,0.398,IRON)
	box(-5.131,1.188,10.266,3.52,0.369,0.012,"case")
	for i in 4:
		box(-5.125+i*1.157,1.168,10.252,0.033,0.384,0.409,SILVER_FRAME)
		if i==3:
			continue
		for j in 2:
			var x := -4.85+i*1.167+j*0.58
			box(x-0.261,1.186,10.286,0.513,0.061,0.341,LINEN)
			for k in 6:
				ball(Vector3(x-0.154+0.152*(k%3),1.266,10.374+floorf(k/3.0)*0.144),0.069,[0x9b4427,0xe3932b,0x849939,0x983020,0xcf6727,0xe1b855][2*i+j],0.84,8,4)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(-3.521,0,D))
	box(-3.81,0,0.025,7.62,3.614,0.057,0x9b523a)
	for j in 14:
		for i in 12:
			box(-3.79+i*0.613+0.209*(j%2),0.048+0.248*j,0.084,0.599,0.236,0.024,[0xad6349,0xc17b53,0xb96e50][(i+j*2)%3])
	box(-1.921,1.281,0.128,3.842,2.299,0.065,FRAME)
	box(-1.849,1.357,0.201,3.698,2.142,0.035,CHALK)
	_sign("La Partida",Vector3(0,3.119,0.247),80,0xffcf77,0.0065,false,LETTERS)
	for i in dishes.size():
		var y := 2.635-i*0.327
		_sign(Loc.t("tr_"+dishes[i]),Vector3(-0.36,y,0.25),51,LINEN,0.00419,false,_letra())
		_sign(str(prices[i])+" €",Vector3(1.412,y,0.25),51,0xffcf77,0.00448)
	for s in [-1,1]:
		for j in 3:
			var y := 1.16+j*0.776
			box(s*2.761-0.756,y,0.121,1.512,0.081,0.337,OAK)
			for k in 6:
				var p := Vector3(s*2.761-0.589+k*0.236,y+0.083,0.262)
				var col: int = [LEAF,WINE,0x254532,0x914726][(j+k)%4]
				drum(p,0.083,0.08,0.338,col,8)
				drum(p+Vector3.UP*0.334,0.057,0.031,0.137+0.041*(k%2),col,8)
				drum(p+Vector3.UP*0.075,0.086,0.085,0.143,LINEN if k%2 else 0xe7be62,8)
	home()

func _dining_table(x: float,z: float,_inside: bool) -> void:
	# Leave room between the seat and the back rail for the wider builds.
	solid(Vector3(x,0.42,z),Vector3(1.34,0.84,1.08))
	drum(Vector3(x,0.016,z),0.326,0.271,0.077,IRON,14)
	drum(Vector3(x,0.089,z),0.082,0.062,0.723,IRON,10)
	box(x-0.678,0.774,z-0.552,1.356,0.066,1.104,FRAME)
	box(x-0.669,0.841,z-0.541,1.338,0.022,1.082,0xe3bd8a)
	for s in [-1,1]:
		var cx: float = x+s*1.117
		for a in [-1,1]:
			for b in [-1,1]:
				bar(Vector3(cx+0.306*b,0,z+0.259*a),Vector3(cx+0.243*b,0.484,z+0.218*a),0.041,0.046,IRON)
			bar(Vector3(cx+s*0.268,0.463,z+0.226*a),Vector3(cx+s*0.654,1.052,z+0.278*a),0.046,0.048,IRON)
		box(cx-0.305,0.436,z-0.287,0.61,0.072,0.574,IRON)
		box(cx-0.284,0.511,z-0.273,0.568,0.054,0.546,RED)
		for k in 2:
			cbox(Vector3(cx+s*(0.552+k*0.081),0.899+0.123*k,z),Vector3(0.06,0.098,0.563),OAK)
		solid(Vector3(cx,0.293,z),Vector3(0.473,0.59,0.476))
		seat(cx,0.564,z,0.23,Vector3(-s,0,0))
		chairs.append(spot(cx,z))
		tables.append(Vector2(x+s*0.354,z+0.086))
		drum(Vector3(x+s*0.389,0.864,z-0.332),0.056,0.064,0.157,0x93b4b1,10)
		drum(Vector3(x+s*0.389,1.022,z-0.332),0.048,0.048,0.004,TEAL,10)
	# Serrated napkin dispenser and a bottle of local olive oil.
	box(x-0.142,0.865,z-0.416,0.284,0.194,0.139,TEAL)
	box(x-0.117,1.063,z-0.384,0.234,0.078,0.043,LINEN)
	drum(Vector3(x,0.865,z-0.057),0.059,0.064,0.163,0x6a7622,8)
	drum(Vector3(x,1.032,z-0.057),0.033,0.023,0.085,0x495731,8)
	drum(Vector3(x,1.12,z-0.057),0.03,0.03,0.037,BRASS,8)

func _food(i: int) -> void:
	match i:
		0:
			super._food(0)
		1:
			# A cut wedge of potato omelette with a small slice of bread.
			var wedge := PackedVector2Array([Vector2(-0.14,0.102),Vector2(-0.106,-0.091),Vector2(-0.014,-0.151),Vector2(0.134,-0.056)])
			for j in 2:
				var y := 0.051+j*0.094
				var h := 0.094 if j==0 else 0.018
				var colour := 0xffcb65 if j==0 else 0xcb7027
				var v := []
				for q in wedge:
					v.append(Vector3(q.x,y,q.y))
				for k in 4:
					var a: Vector3 = v[k]
					var b: Vector3 = v[(k+1)%4]
					quad(a,b,b+Vector3.UP*h,a+Vector3.UP*h,colour,Vector3.UP.cross(b-a).normalized())
				var lift := Vector3.UP*h
				quad(v[0]+lift,v[1]+lift,v[2]+lift,v[3]+lift,colour,Vector3.UP)
			for k in 6:
				var p := wedge[1].lerp(wedge[2],0.11+0.146*k)
				ball(Vector3(p.x,0.077+0.037*(k%2),p.y),0.013,0xffe6a3,0.73,6,4)
			for k in 4:
				ball(Vector3(-0.102+k*0.042,0.163,-0.052+0.035*sin(k*2.7)),0.017,0x96411c,0.14,7,3)
			ball(Vector3(0.071,0.077,0.094),0.061,0xd89a51,0.64,10,5)
			drum(Vector3(-0.027,0.152,-0.04),0.005,0.005,0.113,FRAME,6)
		2:
			super._food(1)
			for j in 4:
				drum(Vector3(-0.062+0.043*j,0.126,0.041*sin(j*3.47)),0.028,0.031,0.022,0xa63b23,8)
		3:
			drum(Vector3.UP*0.054,0.154,0.167,0.049,0xdd9c4d,15)
			for j in 5:
				box(-0.116+j*0.044,0.105,0.057*cos(j*4),0.036,0.036,0.068,0x9b4726)
