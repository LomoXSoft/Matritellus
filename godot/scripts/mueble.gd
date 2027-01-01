extends "res://scripts/tapizado.gd"
## The same piece on the shop floor, on the receipt and in the player's room.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const CREAM := 0xfff0d7
var sku: String
var portrait := ""
const Yarn = preload("res://scripts/lana.gd")
var yarn := Yarn.DEFAULT
var draped_on := ""
var height_m := 0.0
## Seat tops or pillow centres in model space. The front is -Z in the editor.
var places := PackedVector3Array()
var bed := false

func build(id: String,collide := true,print_data := "",wool := Yarn.DEFAULT,chair := "") -> void:
	sku = id
	var it: Array = Cat.model(id)
	var w: float = it[4]*0.5-0.045
	var d: float = it[5]*0.5-0.045
	var c: int = it[6]
	var trim: int = it[7]
	match it[2]:
		"pouf" when id=="serijo":
			_braid(0.218,0.43,c,trim)
			places.append(Vector3(0,0.435,0))
			height_m = 0.435
		"blanket":
			yarn = wool
			draped_on = chair
			if chair=="":
				var threads := Yarn.colours(wool)
				for j in 3:
					_pad(Vector3(0,0.013+j*0.024,0),Vector3(0.434,0.026,0.36),threads[j])
			add_child(preload("res://scripts/manta_lana.gd").cloth(wool,chair))
		"crochet":
			yarn = wool
			_doily(Yarn.colours(wool))
		"coaster":
			_braid(0.117,0.014,c,trim)
		"basket":
			height_m = 0.32
			drum(Vector3.ZERO,0.135,0.21,0.24,c,24)
			drum(Vector3.UP*0.24,0.19,0.18,0.003,0x744827,24)
			for i in 7:
				var r := 0.15+0.011*i
				drum(Vector3.UP*(0.01+i*0.034),r,r+0.004,0.021,trim if i%3==0 else 0xe7b566,24)
			for x in [-0.19,0.19]:
				for i in 8:
					bar(Vector3(x,0.22+0.116*sin(i*PI/8),0.08*cos(i*PI/8)),Vector3(x,0.22+0.116*sin((i+1)*PI/8),0.08*cos((i+1)*PI/8)),0.027,0.026,trim)
		"rug" when id=="esterilla":
			for i in 27:
				var z := (i-13)*0.033
				box(-0.67,0.004,z,1.34,0.015,0.032,trim if i in [1,3,23,25] else (0xe8c384 if i%2 else c))
				for side in [-1,1]:
					cbox(Vector3(side*0.69,0.011,z),Vector3(0.054,0.009,0.021),0xdfb472)
			for x in range(-4,5):
				cbox(Vector3(x*0.136,0.02,0),Vector3(0.063,0.005,0.21),trim)
				cbox(Vector3(x*0.136,0.021,0),Vector3(0.109,0.005,0.092),trim)
		"painting":
			height_m = Cat.HUNG[id][1]
			box(-w/2,0,-0.031,w,height_m,0.031,c)
			for x in [-w/2,w/2-0.045]:
				box(x,0,-0.067,0.045,height_m,0.046,c)
				box(x+0.016,0,-0.07,0.012,height_m,0.005,trim)
			for y in [0.0,height_m-0.046]:
				box(-w/2,y,-0.067,w,0.046,0.046,c)
				box(-w/2,y+0.017,-0.07,w,0.012,0.005,trim)
			var art = preload("res://scripts/lienzos.gd")
			if id in Cat.FRAMED:
				portrait = print_data
				art.canvas(self,"ch_vacio",preload("res://scripts/retrato_chiki.gd").print_of(portrait))
			else:
				art.canvas(self,id)
		"festive": _festive(id,c,trim)
		"mirror":                            # (its back at z = 0, against the wall)
			height_m = Cat.HUNG[id][1]
			box(-w/2,0,-0.022,w,height_m,0.022,c)
			for x in [-w/2,w/2-0.055]:
				box(x,0,-0.045,0.055,height_m,0.03,c)
			for y in [0.0,height_m-0.055]:
				box(-w/2,y,-0.045,w,0.055,0.03,c)
			box(-w/2+0.055,0.055,-0.027,w-0.11,height_m-0.11,0.005,trim)
			for x in [-0.16,-0.06]:
				bar(Vector3(x-0.09,0.24,-0.028),Vector3(x+0.09,0.54,-0.028),0.03,0.004,0xdaeeee)
		"clock":
			height_m = Cat.HUNG[id][1]
			box(-0.15,0.06,-0.05,0.3,height_m-0.14,0.05,c)
			box(-0.18,height_m-0.08,-0.06,0.36,0.045,0.06,c)
			box(-0.09,height_m-0.035,-0.05,0.18,0.035,0.05,c)
			box(-0.11,0.02,-0.04,0.22,0.04,0.04,c)
			box(-0.115,0.1,-0.054,0.23,0.21,0.004,0x3b2417)
			_xf = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,0.47,-0.05))
			drum(Vector3.ZERO,0.128,0.128,0.008,0xc9a23a,20)
			drum(Vector3.UP*0.008,0.112,0.112,0.003,trim,20)
			home()
			for k in 12:
				var tick := Vector3(sin(k*TAU/12),cos(k*TAU/12),0)*0.094
				cbox(Vector3(0,0.47,-0.062)+tick,Vector3(0.012,0.012,0.002),0x2a2a30)
			bar(Vector3(0,0.47,-0.063),Vector3(0.045,0.51,-0.063),0.013,0.003,0x2a2a30)
			bar(Vector3(0,0.47,-0.064),Vector3(-0.03,0.548,-0.064),0.009,0.003,0x2a2a30)
			bar(Vector3(0,0.31,-0.057),Vector3(0.018,0.17,-0.057),0.008,0.003,0xc9a23a)
			ball(Vector3(0.02,0.155,-0.058),0.028,0xc9a23a,1.0)
		"frame":                             # (what is left of the money: half a note, with the bite in it)
			height_m = Cat.HUNG[id][1]
			box(-0.2,0,-0.014,0.4,height_m,0.014,0xf4ecd8)
			for x in [-0.2,0.165]:
				box(x,0,-0.032,0.035,height_m,0.032,c)
			for y in [0.0,height_m-0.035]:
				box(-0.2,y,-0.032,0.4,0.035,0.032,c)
			for i in 9:                          # (its right edge is what the pig left)
				var reach: float = [0.25,0.225,0.18,0.2,0.155,0.13,0.18,0.22,0.24][i]
				box(-0.135,0.071+i*0.022,-0.017,reach,0.022,0.003,trim)
			box(-0.12,0.085,-0.0195,0.04,0.17,0.0025,0xcbb8dd)
			for i in 3:                          # (the arch printed on it)
				box(-0.06+i*0.03,0.1,-0.0195,0.012,0.085,0.0025,0x6d5290)
			box(-0.066,0.185,-0.0195,0.084,0.018,0.0025,0x6d5290)
		"wing":
			_legs(w-0.12,d-0.12,0.2,0x44332a)
			cbox(Vector3(0,0.265,0),Vector3(w-0.1,0.15,d-0.1),trim)
			_pad(Vector3(0,0.418,-0.06),Vector3(w-0.28,0.18,d-0.17),c)
			_pad(Vector3(0,0.83,0.34),Vector3(w-0.17,0.93,0.19),c,0.07)
			for s in [-1,1]:
				_pad(Vector3(s*(w/2-0.09),0.51,-0.02),Vector3(0.16,0.37,d-0.13),trim)
				_pad(Vector3(s*(w/2-0.085),0.96,0.22),Vector3(0.11,0.56,0.33),trim,0.07)
			cbox(Vector3(0,1.16,0.255),Vector3(0.44,0.24,0.012),CREAM)          # (the crochet where the head goes)
			for i in 7:
				cbox(Vector3((i-3)*0.066,1.03,0.25),Vector3(0.03,0.035,0.012),CREAM)
			places.append(Vector3(0,0.508,-0.24))
			height_m = 1.29
		"tablelamp":
			drum(Vector3.ZERO,0.115,0.105,0.03,trim,18)
			drum(Vector3.UP*0.03,0.05,0.07,0.07,trim,16)
			drum(Vector3.UP*0.1,0.07,0.028,0.09,trim,16)
			drum(Vector3.UP*0.19,0.016,0.016,0.14,trim)
			ball(Vector3.UP*0.38,0.05,CREAM)
			drum(Vector3.UP*0.31,0.19,0.115,0.21,c,24)
			drum(Vector3.UP*0.306,0.193,0.191,0.014,trim,24)
			height_m = 0.52
		"telly":                             # (a set of the eighties: the wooden box, the bulging glass and its two knobs)
			height_m = 0.53
			for x in [-0.27,0.27]:
				cbox(Vector3(x,0.015,0),Vector3(0.06,0.03,0.3),trim)
			box(-0.36,0.03,-0.2,0.72,0.5,0.3,c)
			box(-0.27,0.08,0.1,0.54,0.38,0.12,trim)
			box(-0.34,0.05,-0.208,0.68,0.46,0.012,trim)
			_pad(Vector3(0.075,0.285,-0.2),Vector3(0.48,0.38,0.05),0x53615e)
			for y in [0.42,0.33]:
				_xf = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(-0.255,y,-0.206))
				drum(Vector3.ZERO,0.034,0.03,0.03,0xc9b27a,14)
				home()
			for i in 5:
				box(-0.3,0.09+i*0.03,-0.212,0.09,0.012,0.006,0x8a7f70)
			for s in [-1,1]:
				bar(Vector3(0,0.53,0.02),Vector3(s*0.2,0.83,0.04),0.009,0.009,0xbfc4c6)
			drum(Vector3(0,0.53,0.02),0.05,0.035,0.03,trim)
		"pot","rug","bear","ball","doll","cactus":
			_market_piece(id,w,d,c,trim)
		"trophy":
			drum(Vector3.ZERO,0.206,0.19,0.42,trim,12)
			drum(Vector3.UP*0.42,0.212,0.207,0.049,c)
			if id=="copa_padel":
				# The flat plaque must sit proud of the widest facet of the plinth.
				box(-0.136,0.097,-0.207,0.272,0.086,0.074,0x33172c)
				box(-0.13,0.103,-0.211,0.26,0.074,0.006,0xffdb80)
				drum(Vector3.UP*0.024,0.209,0.208,0.016,c,12)
				drum(Vector3.UP*0.61,0.049,0.049,0.034,trim)
				drum(Vector3.UP*0.855,0.141,0.15,0.015,0x7894b8)
				# Crossed paddles in the two partners' colours.
				var previous := _xf
				_xf = Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,0.265,-0.2))
				for side in [-1,1]:
					var head := Vector3(side*0.054,0,-0.066)
					bar(Vector3(-side*0.035,0,0.047),head,0.012,0.014,c)
					drum(head-Vector3.UP*0.03,0.043,0.043,0.042,c)
					drum(head+Vector3.UP*0.012,0.036,0.036,0.004,0xeb146b if side==1 else 0x883ce3)
					for hole in [Vector3.ZERO,Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
						drum(head+hole*0.017+Vector3.UP*0.016,0.004,0.004,0.001,trim,6)
				drum(Vector3(0,0,-0.099),0.015,0.015,0.02,0xdafb44)
				_xf = previous
			else:
				box(-0.1,0.19,-0.191,0.2,0.096,0.382,c)
			drum(Vector3.UP*0.47,0.097,0.035,0.08,c)
			drum(Vector3.UP*0.55,0.035,0.039,0.16,c)
			drum(Vector3.UP*0.71,0.05,0.146,0.159,c)
			drum(Vector3.UP*0.87,0.15,0.15,0.018,c)
			drum(Vector3.UP*0.888,0.132,0.132,0.003,trim)
			for side in [-1,1]:
				bar(Vector3(side*0.065,0.74,0),Vector3(side*0.2,0.81,0),0.015,0.015,c)
				bar(Vector3(side*0.2,0.81,0),Vector3(side*0.192,0.879,0),0.015,0.015,c)
				bar(Vector3(side*0.192,0.879,0),Vector3(side*0.131,0.859,0),0.015,0.015,c)
			height_m = 0.9
		"sofa" when id=="pales":
			_pallet(w,d,c,trim)
		"sofa" when id=="damasco":
			_chaise(w,d,c,trim)
		"armchair" when id=="mecedora":
			_rocker(c,trim)
		"chair" when id in ["tijera","husillos"]:
			_dining_chair(c,trim)
		"records":
			_records(w,d,c,trim)
		"shelves":
			_cubes(w,d,c,trim)
		"vanity":
			_vanity(w,d,c,trim)
		"coatstand","globes":
			_stand(c,trim)
		"sofa","armchair":
			var count: int = 1 if it[2]=="armchair" else (2 if w<2.1 else 3)
			var span: float = (w-0.314)/count
			_legs(w,d,0.19,0x44332a)
			_pad(Vector3(0,0.224,0),Vector3(w,0.209,d),c)
			for s in [-1,1]:
				_pad(Vector3(s*(w/2-0.082),0.464,0),Vector3(0.164,0.494,d),c)
			for j in count:
				var x := span*(j-(count-1)*0.5)
				var reach := maxf(0,w*0.5-0.55)
				places.append(Vector3(clampf(x,-reach,reach),0.508,-0.266))
				_pad(Vector3(x,0.413,-0.076),Vector3(span-0.008,0.19,d-0.155),c)
				_pad(Vector3(x,0.751,0.311),Vector3(span-0.008,0.739,0.22),c,0.14)
				if j==0 or j==count-1:
					_pad(Vector3(x,0.685,0.051),Vector3(0.38,0.377,0.176),trim if j==0 else CREAM,0.22)
			height_m = 1.13
		"bench" when id=="banco_angelus":
			# Slatted municipal bench, cast iron feet and a little enamel number 13.
			for x in [-0.54,0.54]:
				places.append(Vector3(x*0.65,0.509,-0.06))
				cbox(Vector3(x,0.034,0),Vector3(0.096,0.068,d),trim)
				for s in [-1,1]:
					bar(Vector3(x,0.06,0.155*s),Vector3(x,0.438,0.072*s),0.065,0.06,trim)
				cbox(Vector3(x,0.434,0),Vector3(0.072,0.07,d),trim)
				cbox(Vector3(x,0.69,0.182),Vector3(0.054,0.53,0.048),trim)
			for j in 4:
				cbox(Vector3(0,0.486,-0.16+j*0.097),Vector3(w,0.046,0.088),c)
			for j in 3:
				cbox(Vector3(0,0.615+j*0.142,0.136),Vector3(w,0.122,0.049),c)
				for x in [-0.54,0.54]:
					cbox(Vector3(x,0.615+j*0.142,0.109),Vector3(0.018,0.018,0.009),0xe8c283)
			cbox(Vector3(0,0.899,0.106),Vector3(0.152,0.104,0.012),trim)
			for x in [0.034,-0.044]:
				cbox(Vector3(x,0.899,0.097),Vector3(0.013,0.076,0.007),0xaff547)
			for y in [-0.032,0,0.032]:
				cbox(Vector3(-0.028,0.899+y,0.097),Vector3(0.044,0.012,0.007),0xaff547)
			height_m = 0.96
		"chair","bench":
			if it[2]=="chair":
				places.append(Vector3(0,0.509,-0.156))
			else:
				for x in [-0.35,0.35]:
					places.append(Vector3(x,0.509,-0.06))
			_legs(w,d,0.427,trim)
			_pad(Vector3(0,0.452,0),Vector3(w,0.114,d),c)
			height_m = 0.51
			if it[2]=="chair":
				for s in [-1,1]:
					cbox(Vector3(0.178*s,0.648,0.17),Vector3(0.037,0.457,0.05),trim)
				_pad(Vector3(0,0.834,0.17),Vector3(w,0.302,0.102),c,0.07)
				height_m = 0.995
		"table","console":
			height_m = 0.814 if it[2]=="console" else 0.447
			_legs(w,d,height_m-0.058,trim)
			cbox(Vector3(0,height_m-0.032,0),Vector3(w,0.064,d),c)
			if it[2]=="console":
				cbox(Vector3(0,0.66,0),Vector3(w-0.066,0.177,d-0.04),c)
				for s in [-1,1]:
					cbox(Vector3(s*0.42,0.66,-d/2),Vector3(0.196,0.035,0.035),trim)
		"chest":
			height_m = 0.88 if id!="arcón" else 0.535
			_legs(w,d,0.19,trim)
			box(-w/2,0.115,-d/2+0.038,w,height_m-0.115,d-0.038,trim)
			var rows := 3 if id in ["cajones","comoda_eufrasia"] else 1
			var cols := 1 if rows>1 else (3 if w>1.5 else 2)
			for i in cols:
				for j in rows:
					var wid := w/cols
					var h := (height_m-0.15)/rows
					box(-w/2+wid*i+0.012,0.126+j*h,-d/2+0.011,wid-0.024,h-0.015,0.032,c)
					var handle := Vector3(-w/2+wid*(i+0.5),0.128+(j+0.59)*h,-d/2)
					if id=="aparador_eufrasia" and i==0:  # viewer faces +Z, right is -X
						var silver := 0xcdd8e1
						cbox(handle,Vector3(0.184,0.021,0.028),silver)
						ball(handle+Vector3(0.092,0,0),0.039,silver,1.15)
					else:
						cbox(handle+Vector3(0,0,0.0155),Vector3(0.14,0.028,0.031),0xe6bf78)
		"bed":
			bed = true
			_bed_frame(w,d,c,trim)
			_pad(Vector3(0,0.525,-0.054),Vector3(w,0.184,d-0.108),CREAM)
			_pad(Vector3(0,0.605,-0.328),Vector3(w,0.178,d-0.66),c)
			box(-w/2,0.689,-d/2+0.24,w,0.014,0.214,0xe0b065)
			for j in (1 if w<1 else 2):
				var pillow := Vector3(0 if w<1 else (j-0.5)*w*0.48,0.737,d/2-0.36)
				places.append(pillow)
				_pad(pillow,Vector3(minf(0.71,w*0.46),0.19,0.439),CREAM,0.25)
		"round","pouf","lamp":
			drum(Vector3.ZERO,0.205,0.179,0.069,trim)
			if it[2]=="lamp":
				drum(Vector3.UP*0.055,0.027,0.021,1.42,trim)
				drum(Vector3.UP*1.294,0.217,0.158,0.33,c,24)
				ball(Vector3.UP*1.307,0.093,CREAM)
				height_m = 1.63
			elif it[2]=="round":
				drum(Vector3.UP*0.062,0.142,0.088,0.48,trim)
				drum(Vector3.UP*0.53,w*0.5,w*0.5,0.064,c,24)
				height_m = 0.594
			else:
				places.append(Vector3(0,0.444,0))
				drum(Vector3.UP*0.065,0.218,0.224,0.308,c,20)
				drum(Vector3.UP*0.373,0.224,0.224,0.012,trim,20)
				drum(Vector3.UP*0.385,0.225,0.206,0.059,c,20)
				height_m = 0.444
	_commit()
	if id=="copa_padel":
		var plate := Label3D.new()
		plate.text = "SUBCAMPEÓN"
		plate.font_size = 48
		plate.pixel_size = 0.00066
		plate.outline_size = 0
		plate.modulate = Color("321939")
		plate.position = Vector3(0,0.14,-0.213)
		plate.rotation.y = PI
		add_child(plate)
	for m in get_children():
		m.layers = 1 << 10
	if collide:
		_make_body(w,d)

func _market_piece(id: String,w: float,d: float,c: int,trim: int) -> void:
	match id:
		"m_alfombra":
			for i in 4:
				var inset := i * 0.045
				box(-w/2+inset,i*0.002,-d/2+inset,w-2*inset,0.008,d-2*inset,[c,trim,0x354355,c][i])
			for x in [-0.51,0.0,0.51]:
				for i in 7:
					var z := (i-3)*0.065
					cbox(Vector3(x,0.016,z),Vector3(0.52-absf(z)*2,0.004,0.065),trim)
				cbox(Vector3(x,0.02,0),Vector3(0.13,0.004,0.13),0x354355)
			for side in [-1,1]:
				for i in 20:
					cbox(Vector3(side*w*0.5,0.004,(i-9.5)*0.067),Vector3(0.042,0.006,0.027),trim)
		"m_cactus":
			drum(Vector3.ZERO,0.10,0.147,0.196,trim)
			drum(Vector3.UP*0.196,0.163,0.163,0.05,0xfba254)
			drum(Vector3.UP*0.246,0.141,0.141,0.004,0x664234)
			ball(Vector3.UP*0.397,0.09,c,2.1)
			for sx in [-1,1]:
				bar(Vector3(sx*0.04,0.36,0),Vector3(sx*0.136,0.39,0),0.061,0.06,c)
				ball(Vector3(sx*0.136,0.438,0),0.048,0x79ad4e,1.77)
				ball(Vector3(sx*0.136,0.529,0),0.028,0xef536e)
			ball(Vector3.UP*0.59,0.045,0xffcd38)
			height_m = 0.63
		"m_muneca":
			drum(Vector3.UP*0.05,0.155,0.092,0.197,c)
			drum(Vector3.UP*0.073,0.151,0.146,0.016,CREAM)
			ball(Vector3.UP*0.372,0.139,trim)
			ball(Vector3(0,0.42,0.017),0.152,0x683f31,0.8)
			for side in [-1,1]:
				ball(Vector3(side*0.137,0.394,0),0.063,0x683f31)
				ball(Vector3(side*0.112,0.462,-0.024),0.034,c)
				ball(Vector3(side*0.046,0.36,-0.128),0.014,0x352320)
				ball(Vector3(side*0.071,0.331,-0.11),0.019,0xf18678,0.65)
				ball(Vector3(side*0.069,0.04,-0.126),0.05,0x553229,0.8)
				ball(Vector3(side*0.128,0.159,0),0.047,trim,1.45)
			height_m = 0.55
		"m_oso":
			ball(Vector3(0,0.17,0),0.139,c,1.14)
			ball(Vector3(0,0.18,-0.062),0.096,trim)
			ball(Vector3(0,0.386,0),0.159,c,0.94)
			for sign_x in [-1,1]:
				var sx := float(sign_x)
				ball(Vector3(sx*0.118,0.495,0),0.062,c)
				ball(Vector3(sx*0.118,0.495,-0.026),0.042,trim)
				ball(Vector3(sx*0.057,0.408,-0.145),0.016,0x261d1e)
				ball(Vector3(sx*0.142,0.196,-0.033),0.064,c,1.42)
				ball(Vector3(sx*0.101,0.075,-0.103),0.078,c)
				ball(Vector3(sx*0.101,0.075,-0.145),0.048,trim)
				ball(Vector3(sx*0.034,0.28,-0.128),0.038,0xa72a35,0.65)
			ball(Vector3(0,0.35,-0.115),0.079,trim,0.79)
			ball(Vector3(0,0.372,-0.19),0.023,0x34212a,0.7)
			height_m = 0.55
		"m_pelota":
			for i in 16:
				var a := PI*i/16
				var b := PI*(i+1)/16
				drum(Vector3.UP*0.21*(1-cos(a)),0.21*sin(a),0.21*sin(b),0.21*(cos(a)-cos(b)),[c,CREAM,trim,0x3875a0,trim,CREAM,c][clampi(floori((i-1)/2.0),0,6)],18)
			height_m = 0.42
		_:
			var vase := id=="m_claveles"
			var herb := id=="m_albahaca"
			drum(Vector3.ZERO,0.105,0.144,0.184,trim)
			drum(Vector3.UP*0.184,0.144,0.065 if vase else 0.154,0.066,trim)
			var rim := 0.07 if vase else 0.16
			drum(Vector3.UP*0.25,rim,rim,0.03,trim)
			drum(Vector3.UP*0.28,rim-0.014,rim-0.014,0.004,0x593321)
			drum(Vector3.UP*0.15,0.14,0.142,0.012,CREAM)
			for j in 7:
				var a := j*2.4
				var radial := Vector3(cos(a),0,sin(a))
				var end := Vector3.UP*(0.62-0.022*j+(0.119 if vase else 0.0)) + radial*sqrt(j/6.0)*0.144
				var start := Vector3.UP*0.259
				bar(start,end,0.012,0.012,0x45723d)
				for k in 3:
					var leaf := start.lerp(end,0.30+k*0.23) + radial*(0.032 if k!=1 else -0.035)
					ball(leaf,0.073 if herb else 0.054,[0x41733d,0x72a63c,0x54934a][(j+k)%3],0.46,7,4)
				if herb:
					ball(end,0.062,0x82b744,0.49,7,4)
				else:
					for k in 5:
						var t := a+k*TAU/5.0
						ball(end+Vector3(cos(t),0,sin(t))*0.036,0.033,c if k%2 else (0xffaca7 if vase else 0xff5237),0.89,6,4)
					ball(end+Vector3.UP*0.02,0.023,0xffcf57,0.8,6,4)
			height_m = 0.79 if vase else 0.67

func _pallet(w: float,d: float,c: int,wood: int) -> void:
	for i in 2:
		var y := 0.02+i*0.154
		for x in [-0.62,0.0,0.62]:
			cbox(Vector3(x,y+0.07,0),Vector3(0.126,0.14,d),wood)
		for j in 6:
			cbox(Vector3(0,y+0.14,(j-2.5)*0.16),Vector3(w,0.03,0.132),wood)
	for x in [-0.62,0.62]:
		cbox(Vector3(x,0.65,0.409),Vector3(0.094,0.71,0.093),wood)
	for i in 4:
		cbox(Vector3(0,0.44+i*0.165,0.349),Vector3(w,0.132,0.035),wood)
	_pad(Vector3(0,0.431,-0.064),Vector3(w,0.194,d-0.134),c)
	for x in [-0.35,0.35]:
		_pad(Vector3(x,0.79,0.192),Vector3(0.688,0.62,0.207),c,0.13)
		places.append(Vector3(x,0.528,-0.245))
	_pad(Vector3(-0.49,0.698,-0.037),Vector3(0.34,0.34,0.16),0xe59840,0.2)
	height_m = 1.12

func _dining_chair(c: int,wood: int) -> void:
	if sku=="tijera":
		for x in [-0.195,0.195]:
			bar(Vector3(x,0.012,-0.197),Vector3(x,0.47,0.17),0.033,0.039,wood)
			bar(Vector3(x*0.82,0.012,0.194),Vector3(x*0.82,0.47,-0.184),0.035,0.038,wood)
			bar(Vector3(x,0.448,0.152),Vector3(x,0.89,0.202),0.031,0.031,wood)
			ball(Vector3(x,0.25,0),0.026,CREAM)
		_pad(Vector3(0,0.46,0),Vector3(0.444,0.054,0.412),c)
		_pad(Vector3(0,0.77,0.181),Vector3(0.419,0.193,0.047),c,0.1)
		for x in [-0.149,0.149]:
			ball(Vector3(x,0.77,0.156),0.013,wood)
		height_m = 0.90
	else:
		_legs(0.418,0.42,0.44,wood)
		drum(Vector3(0,0.419,0),0.22,0.222,0.054,wood,20)
		drum(Vector3(0,0.473,0),0.208,0.193,0.043,c,20)
		var prev := Vector3.ZERO
		for i in range(-3,4):
			var top := Vector3(i*0.066,1.056-0.01*i*i,0.197-0.009*i*i)
			bar(Vector3(i*0.056,0.455,0.153-0.008*i*i),top,0.019,0.022,wood)
			if i>-3:
				bar(prev,top,0.052,0.056,wood)
			prev = top
		height_m = 1.09
	places.append(Vector3(0,0.487 if sku=="tijera" else 0.516,-0.144))

func _rocker(c: int,wood: int) -> void:
	for x in [-0.37,0.37]:
		var last := Vector3.ZERO
		for i in range(-5,6):
			var end := Vector3(x,0.032+0.005*i*i,i*0.09)
			if i>-5:
				bar(last,end,0.068,0.057,wood)
			last = end
		for z in [-0.238,0.238]:
			bar(Vector3(x,0.057,z),Vector3(x,0.737,z*1.1),0.055,0.054,wood)
		cbox(Vector3(x,0.744,-0.043),Vector3(0.102,0.068,0.696),wood)
		bar(Vector3(x,0.381,0.215),Vector3(x,1.317,0.399),0.056,0.067,wood)
	cbox(Vector3(0,0.393,-0.064),Vector3(0.774,0.074,0.684),wood)
	_pad(Vector3(0,0.487,-0.083),Vector3(0.69,0.124,0.66),c)
	_pad(Vector3(0,0.916,0.22),Vector3(0.689,0.853,0.172),c,0.195)
	for x in [-0.15,0.15]:
		for y in [0.86,1.11]:
			ball(Vector3(x,y,0.132+0.198*(y-0.916)),0.023,wood)
	cbox(Vector3(0,1.325,0.381),Vector3(0.813,0.082,0.078),wood)
	places.append(Vector3(0,0.549,-0.221))
	height_m = 1.37

func _chaise(w: float,d: float,c: int,gold: int) -> void:
	_legs(w-0.11,d-0.09,0.23,gold)
	_pad(Vector3(0,0.258,0),Vector3(w,0.109,d),c)
	cbox(Vector3(0,0.308,0),Vector3(w-0.026,0.032,d-0.023),gold)
	_pad(Vector3(0,0.419,0),Vector3(w,0.203,d),c)
	# The high end sweeps down to the open end. Piping follows the curve.
	var prev := Vector3.ZERO
	for i in 15:
		var x := (i-7)*0.125
		var h := 0.673+0.51*smoothstep(-0.74,0.76,x)
		_pad(Vector3(x,(h+0.45)*0.5,0.341),Vector3(0.132,h-0.45,0.212),c)
		var tip := Vector3(x,h,0.34)
		if i>0:
			bar(prev,tip,0.045,0.028,gold)
		prev = tip
	_pad(Vector3(0.838,0.666,0),Vector3(0.241,0.648,d),c)
	_pad(Vector3(0.603,0.749,0.05),Vector3(0.396,0.432,0.207),0xe9b35f,0.23)
	for x in [-0.449,0.243]:
		places.append(Vector3(x,0.521,-0.227))
	height_m = 1.21

func _records(w: float,d: float,c: int,trim: int) -> void:
	_legs(w,d,0.185,trim)
	for y in [0.174,0.577]:
		cbox(Vector3(0,y,0),Vector3(w,0.044,d),c)
	for x in [-0.454,0.036,0.454]:
		cbox(Vector3(x,0.375,0),Vector3(0.042,0.38,d),c)
	for i in 14:
		box(-0.426+i*0.03,0.197,-0.188,0.027,0.319+i%3*0.013,0.331,[CREAM,0xbd5438,trim,0xe6b048][i%4])
	cbox(Vector3(0.244,0.376,-0.037),Vector3(0.359,0.322,0.351),trim)
	cbox(Vector3(0.244,0.43,-0.219),Vector3(0.137,0.021,0.018),0xd6ac60)
	cbox(Vector3(0,0.634,0),Vector3(0.733,0.071,0.427),trim)
	drum(Vector3(-0.083,0.67,0),0.194,0.194,0.017,0x1e1e28,28)
	drum(Vector3(-0.083,0.689,0),0.062,0.062,0.005,0xdf7942,20)
	drum(Vector3(0.252,0.67,0.132),0.038,0.038,0.056,CREAM)
	bar(Vector3(0.252,0.723,0.132),Vector3(0.192,0.713,-0.137),0.021,0.02,CREAM)
	height_m = 0.73

func _cubes(w: float,d: float,c: int,trim: int) -> void:
	for i in 4:
		cbox(Vector3(0,0.042+i*0.448,0),Vector3(w,0.051,d),c)
		cbox(Vector3((i-1.5)*0.469,0.718,0),Vector3(0.046,1.38,d),c)
	for cell in [Vector2(-1,0),Vector2(1,0),Vector2(0,1),Vector2(-1,2)]:
		var at := Vector3(cell.x*0.469,0.244+cell.y*0.448,0)
		cbox(at,Vector3(0.396,0.341,0.416),trim if cell.x else 0xb75938)
		cbox(at+Vector3(0,0.079,-0.211),Vector3(0.11,0.034,0.015),0x293740)
	for i in 6:
		box(0.283+i*0.059,0.517,-0.16,0.055,0.237+0.032*(i%4),0.305,[0x534133,CREAM,0xe19a39][i%3])
	height_m = 1.415

func _stand(c: int,trim: int) -> void:
	drum(Vector3.ZERO,0.216,0.194,0.051,trim,20)
	if sku=="perchero":
		drum(Vector3.UP*0.05,0.043,0.032,1.686,c)
		ball(Vector3.UP*1.743,0.046,trim)
		for i in 6:
			var dir := Vector3(cos(i*PI/3),0,sin(i*PI/3))
			var base := Vector3.UP*(1.217+0.251*(i%2))
			var tip := base+dir*0.184+Vector3.UP*0.174
			bar(base,tip,0.039,0.037,c)
			ball(tip,0.043,trim)
		height_m = 1.79
	else:
		drum(Vector3.UP*0.047,0.119,0.102,0.209,0x33403b)
		for i in 3:
			var at := Vector3(0.117*cos(i*TAU/3),0,0.117*sin(i*TAU/3))
			var h := 0.967+0.274*i
			drum(at+Vector3.UP*0.05,0.017,0.017,h,trim)
			drum(at+Vector3.UP*h,0.042,0.062,0.103,trim)
			ball(at+Vector3.UP*(h+0.2),0.112,c,1.14,16,10)
		height_m = 1.85

func _vanity(w: float,d: float,c: int,gold: int) -> void:
	_legs(w,d,0.672,gold)
	cbox(Vector3(0,0.716,0),Vector3(w,0.167,d),c)
	for x in [-0.463,0.0,0.463]:
		cbox(Vector3(x,0.716,-0.225),Vector3(0.449,0.136,0.024),0xc9afa1)
		ball(Vector3(x,0.716,-0.25),0.027,gold)
	for x in [-0.282,0.282]:
		drum(Vector3(x,0.795,0.152),0.023,0.023,0.53,gold)
	# The mirror faces the aisle (-Z). The gold rim is visible from both sides.
	slab(oval(0,1.347,0.463,0.533,36),0.189,0.069,gold)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	slab(oval(0,1.347,0.463,0.533,36),-0.119,0,gold)
	slab(oval(0,1.347,0.418,0.485,36),-0.107,0,0xb7d4da)
	for x in [-0.18,-0.058]:
		bar(Vector3(x-0.118,1.29,-0.095),Vector3(x+0.118,1.627,-0.095),0.039,0.01,0xdaeeee)
	home()
	for x in [-0.58,-0.465]:
		drum(Vector3(x,0.799,-0.085),0.05,0.049,0.114,0xab6570 if x<-0.5 else gold)
		drum(Vector3(x,0.912,-0.085),0.024,0.024,0.041,gold)
	height_m = 1.88

func _bed_frame(w: float,d: float,c: int,trim: int) -> void:
	height_m = 1.25
	if sku=="forja":
		box(-w/2,0.336,-d/2,w,0.129,d,trim)
		for s in [-1,1]:
			for t in [-1,1]:
				var cap := 1.26 if t==1 else 0.687
				var post := Vector3(s*(w/2-0.058),0,t*(d/2-0.054))
				drum(post,0.031,0.031,cap,trim)
				ball(post+Vector3.UP*cap,0.052,0xc1974f)
		var prev := Vector3.ZERO
		for i in range(-6,7):
			var p := Vector3(i*(w/2-0.058)/6,1.398-0.0061*i*i,d/2-0.054)
			bar(Vector3(p.x,0.41,p.z),p,0.024,0.024,trim)
			if i>-6:
				bar(prev,p,0.046,0.042,trim)
			prev = p
		height_m = 1.43
	elif sku=="serena":
		box(-w/2+0.035,0.048,-d/2+0.035,w-0.07,0.093,d-0.07,trim)
		_pad(Vector3(0,0.292,0),Vector3(w,0.341,d),c)
		for i in range(-5,6):
			var h := 1.68-i*i*0.022
			var x := i*w/11
			_pad(Vector3(x,h*0.5,d/2-0.072),Vector3(w/11-0.005,h,0.14),c)
			bar(Vector3(x-0.073,h,d/2-0.081),Vector3(x+0.073,h,d/2-0.081),0.025,0.025,trim)
		height_m = 1.7
	else:
		box(-w/2,0.045,-d/2,w,0.42,d,trim)
		box(-w/2,0.446,d/2-0.108,w,0.795,0.108,trim)

func _make_body(w: float,d: float) -> void:
	body = StaticBody3D.new()
	body.collision_mask = 0
	add_child(body)
	if height_m>0:
		var shape := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = Vector3(w,height_m,d)
		shape.shape = bounds
		shape.position.y = height_m*0.5
		body.add_child(shape)

func _legs(w: float,d: float,h: float,c: int) -> void:
	for i in [-1,1]:
		for j in [-1,1]:
			var p := Vector3((w/2-0.047)*i,0,(d/2-0.047)*j)
			bar(p,p+Vector3(-i*0.026,h,-j*0.026),0.053,0.053,c)

## Temporary raised quilt, in the same fabric as this model. It rises only
## over the occupied half and folds back just below the sleeper's chin.
func cover(pillow: Vector3) -> Node3D:
	var quilt := Node3D.new()
	add_child(quilt)
	var half := 0.87 if sku=="heredada" else Cat.cells(sku).x*0.25-0.018
	var foot := -1.02 if sku=="heredada" else -Cat.cells(sku).y*0.25+0.022
	var top := pillow.z-0.56
	var fabric: int = 0xe7d9c6 if sku=="heredada" else Cat.ITEMS[sku][6]
	var rows := [foot,foot+0.10,foot+0.24,foot+0.454]
	for j in 8:
		rows.append(lerpf(foot+0.454,top-0.14,(j+1)/8.0))
	rows.append_array([top-0.115,top-0.022,top])
	var previous := PackedVector3Array()
	for j in rows.size():
		var z: float = rows[j]
		var loft := smoothstep(foot,pillow.z-1.39,z)
		var colour: int = 0xe0b065 if j==3 else (CREAM if j>=12 else fabric)
		var row := PackedVector3Array()
		for i in 25:
			var x := lerpf(-half,half,i/24.0)
			var fall := 1.0-smoothstep(0.12,0.82,absf(x-pillow.x))
			var fold := 0.045 if j in [12,13] else 0.0
			var height := 0.716+fold+loft*fall*(0.44+0.19*smoothstep(pillow.z-1.4,top,z))
			row.append(Vector3(x,height,z))
		if j>0:
			for i in 24:
				var a := previous[i]
				var b := previous[i+1]
				quad(a,b,row[i+1],row[i],colour,(row[i]-a).cross(b-a).normalized())
			for i in [0,24]:
				var a := previous[i]
				var b := row[i]
				quad(a,b,Vector3(b.x,0.55,b.z),Vector3(a.x,0.55,a.z),colour,Vector3.LEFT if i==0 else Vector3.RIGHT)
		if j==0 or j==rows.size()-1:
			for i in 24:
				var a := row[i]
				var b := row[i+1]
				quad(a,b,Vector3(b.x,0.605,z),Vector3(a.x,0.605,z),colour,Vector3.FORWARD if j==0 else Vector3.BACK)
		previous = row
	_commit_merged(quilt)
	for part in quilt.get_children():
		part.layers = 1 << 10
	return quilt

func _festive(id: String,c: int,trim: int) -> void:
	var gold := 0xffc54a
	match id:
		"na_abeto":
			drum(Vector3.ZERO,0.16,0.21,0.32,0x924936)
			for j in 4:
				var r := 0.46-j*0.075
				var y := 0.26+0.29*j
				drum(Vector3.UP*y,r,0.008,0.58,c if j%2==0 else 0x246649,14)
				for k in 9:
					var v := Vector3(r*0.86,y+0.076,0).rotated(Vector3.UP,k*TAU/9+j)
					ball(v,0.044,gold if (j+k)%2 else trim)
			for j in 5:
				var end := Vector3.UP.rotated(Vector3.BACK,j*TAU/5)*0.14
				bar(Vector3.UP*1.74,Vector3.UP*1.74+end,0.046,0.046,gold)
			height_m = 1.88
		"na_flor":
			drum(Vector3.ZERO,0.097,0.131,0.22,0xb65d39)
			drum(Vector3.UP*0.18,0.14,0.14,0.04,gold)
			for j in 3:
				for k in 7:
					var v := Vector3(0.135-j*0.025,0.26+0.068*j,0).rotated(Vector3.UP,k*TAU/7+j)
					ball(v,0.085,c if j==0 else trim,0.44,7,4)
			ball(Vector3.UP*0.409,0.043,gold)
			height_m = 0.46
		"na_velas":
			drum(Vector3.ZERO,0.18,0.22,0.053,gold)
			for k in 13:
				var v := Vector3(0.164,0.075,0).rotated(Vector3.UP,k*TAU/13)
				ball(v,0.06,c,0.8)
				if k%2: ball(v+Vector3.UP*0.04,0.028,trim)
			for j in 3:
				var v := Vector3(0.075,0.049,0).rotated(Vector3.UP,j*TAU/3)
				drum(v,0.046,0.046,0.12+0.06*j,trim)
				ball(v+Vector3.UP*(0.15+0.06*j),0.018,gold,2.1)
			height_m = 0.36
		"na_portal":
			box(-0.45,0,-0.21,0.9,0.055,0.42,c)
			for side in [-1,1]:
				box(0.37*side-0.025,0,0.10,0.05,0.48,0.06,c)
				bar(Vector3(side*0.45,0.43,0),Vector3(0,0.62,0),0.045,0.42,c)
				drum(Vector3(side*0.197,0.05,0),0.1,0.045,0.23,0x4275ab if side>0 else 0x547353)
				ball(Vector3(side*0.197,0.33,0),0.085,0xffcf99)
			ball(Vector3(0,0.605,-0.19),0.065,trim)
			ball(Vector3(0,0.125,-0.098),0.11,CREAM,0.65)
			ball(Vector3(-0.072,0.181,-0.098),0.049,0xffcf99)
			height_m = 0.67

# Bound plait around the waist and concentric coils over the seat.
func _braid(r: float,h: float,c: int,trim: int) -> void:
	drum(Vector3.ZERO,r*0.98,r*0.98,h-0.005,c,32)
	if h>0.1:
		for j in 10:
			drum(Vector3.UP*(j*0.042+0.009),r,r,0.029,trim if j in [1,8] else 0xe0ae61,28)
		for i in 24:
			for j in 4:
				var a := i*TAU/24
				var b := a+(0.105 if j%2==0 else -0.105)
				bar(Vector3(cos(a)*r,j*0.1+0.01,sin(a)*r),Vector3(cos(b)*r,j*0.1+0.11,sin(b)*r),0.012,0.014,0x975d30)
	for j in 7:
		var rad := r*(7-j)/7.0
		drum(Vector3.UP*(h-0.006+j*0.001),rad,rad,0.006,[trim,0xf2cc87,c,0xdab36c,trim,0xf1c77f,c][j],28)

# The centre is solid. Leave the little arches between the petals open.
func _doily(y: Array) -> void:
	drum(Vector3.ZERO,0.076,0.076,0.009,y[0],24)
	for i in 12:
		var r := Vector3(cos(i*TAU/12),0,sin(i*TAU/12))
		var t := Vector3(-r.z,0,r.x)
		var prev := r*0.06+Vector3.UP*0.009
		for j in 9:
			var a := j*TAU/8
			var p := r*(0.107-0.052*cos(a))+t*(0.03*sin(a))+Vector3.UP*0.009
			if j>0: bar(prev,p,0.018,0.009,y[1])
			prev = p
		for j in 2:
			var angle := (i*2+j)*TAU/24
			var u := Vector3(cos(angle),0,sin(angle))
			drum(u*0.178,0.033,0.033,0.009,y[2],10)
			drum(u*0.18+Vector3.UP*0.009,0.014,0.014,0.003,y[1],6)
		drum(r*0.054+Vector3.UP*0.009,0.013,0.013,0.005,y[2],7)
	drum(Vector3.UP*0.01,0.031,0.031,0.004,y[1],12)
