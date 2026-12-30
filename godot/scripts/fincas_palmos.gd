extends "res://scripts/parcela.gd"
## Por dos palmos. Two farm entrances on the open strip between PISCINA and HUERTA.
## All the scenery is batched, including both parked tractors. Only individual
## obstacles are solid. Leave the headland and the space between the furrows open.
const P := preload("res://scripts/palmos.gd")
const OAK := 0x815338
const STEEL_GREY := 0x394147
const RUST := 0x995638
const LIME := 0xf2e5bf
const GREEN := 0x386245
const INK := 0x242829

func build(world) -> void:
	W = world
	name = "PorDosPalmos"
	_mats["barbecho"] = W._tmat(0xb28359,"tierra",2.4)
	_mats["huerto"] = W._tmat(0x876144,"tierra",2.2)
	_mats["surcos"] = W._tmat(0x67452e,"tierra",1.3)
	_mats["paso"] = W._tmat(0xc69c6c,"tierra",2.6)
	_mats["sillar"] = Tex.mat("granular_concrete",Color(0.83,0.75,0.62))
	_mats["verde"] = W._tmat(0x64743f,"leaf",0.9)
	_mats["oliva"] = W._tmat(0x526540,"leaf",1.4)
	_patch(-17.4,0.38,17.4,44.0,-0.146,"barbecho")
	_patch(-17.3,9.3,-1.7,43.8,-0.116,"huerto")
	_patch(-2.05,0.28,2.1,13.2,-0.09,"paso")
	for side in [-1,1]:
		_gate(side)
		_tractor(side)
		_gear(side)
	# Gumersindo's drip lines, Rufino's old olive trees.
	for row in 9:
		var x := -16.3+row*1.68
		_patch(x-0.42,10.6,x+0.42,42.5,-0.075,"surcos")
		for i in 17:
			_at(x+0.09*sin(i+row),11.2+i*1.89,i+row*0.47)
			ball(Vector3(0,0.04,0),0.47+0.085*cos(i*3+row),"verde",0.75,7,4)
			ball(Vector3(0.19,0.105,0.18),0.27,0x899244 if (i+row)%3 else 0x768734,0.94,6,3)
			if (i+row)%3==0:
				ball(Vector3(-0.15,0.14,0.32),0.124,0xd97536,0.87,6,4)
	_olive(0.0,P.TREE,1.18)
	for col in 2:
		for row in 5:
			_olive(5.1+col*8.15+sin(row*3.1+col),12.8+row*6.96+col*0.83,0.87+0.11*cos(row*7+col))
	_well()
	_at(0,P.STONE)
	_hito()
	home()
	_commit()

func _patch(x: float,z: float,x2: float,z2: float,y: float,key: String) -> void:
	home()
	_lay_map(PackedVector2Array([P.point(x,z),P.point(x2,z),P.point(x2,z2),P.point(x,z2)]),y,key)

func _at(x: float,z: float,angle := 0.0) -> void:
	var o := P.point(x,z)
	face(o,o+P.ALONG.rotated(angle),MapData.height(o)-0.115)

func _block(mid: Vector3,dims: Vector3) -> void:
	solid(_xf*mid,dims,_xf.basis.get_euler().y)

func _gate(side: int) -> void:
	var old := side==1
	# Two openings for machinery, one old timber fence and one new green rail.
	for span in [[2.55,5.1],[10.35,17.3]]:
		var w: float = span[1]-span[0]
		_at(side*(span[0]+span[1])*0.5,1.08)
		var count := ceili(w/2.5)
		for i in count+1:
			var x := w*(float(i)/count-0.5)
			if old:
				bar(Vector3(x,-0.24,0),Vector3(x+0.09*sin(i*2.7),1.27+0.08*cos(i),0),0.145,0.135,OAK)
			else:
				box(x-0.12,-0.34,-0.12,0.24,1.65,0.24,"sillar")
				box(x-0.15,1.3,-0.15,0.3,0.08,0.3,0xad6a48)
		for h in [0.42,0.93]:
			bar(Vector3(-w*0.51,h,-0.105),Vector3(w*0.51,h+(0.063 if old else 0.0),-0.105),0.082,0.14 if old else 0.085,0xb37a47 if old else GREEN)
		_block(Vector3(0,0.56,0),Vector3(w+0.18,1.58,0.25))
	_at(side*3.82,1.08)
	# Labels face the player coming from the track.
	box(-1.07,0.67,-0.2,2.14,0.57,0.085,OAK if old else GREEN)
	box(-1.025,0.712,-0.208,2.05,0.486,0.016,0xe3ba7a if old else LIME)
	for x in [-0.96,0.96]:
		for y in [0.78,1.13]:
			ball(Vector3(x,y,-0.22),0.025,STEEL_GREY,1.0,6,4)
	var label := _sign("R. YUSTE" if old else "G. PRIVADO",Vector3(0,0.96,-0.229),66,0x553320 if old else GREEN,0.0043,true)
	label.visibility_range_end = 48
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Keep the rear marker out of the baked plot. Its body and mesh share
# one local origin so the two handspans change the actual obstruction too.
func build_marker(world) -> void:
	name = "HitoFondo"
	W = world
	_mats["sillar"] = Tex.mat("granular_concrete",Color(0.83,0.75,0.62))
	_solids().reparent(self)
	_hito()
	_commit()
	rotation.y = -P.ALONG.angle()

func _hito() -> void:
	box(-0.2,-0.24,-0.17,0.4,0.86,0.34,"sillar")
	box(-0.2,0.61,-0.17,0.4,0.155,0.34,LIME)
	box(-0.023,0.52,-0.177,0.046,0.25,0.356,RUST)
	box(-0.184,0.765,-0.02,0.368,0.008,0.04,RUST)
	_block(Vector3(0,0.29,0),Vector3(0.4,0.96,0.36))
	for i in 6:
		ball(Vector3(0.32*cos(i),0.015,0.3*sin(i)),0.12+0.044*sin(i*4),0xab805e,0.68,6,3)

func _well() -> void:
	_at(0,P.WELL)
	drum(Vector3(0,-0.19,0),1.03,1.0,1.08,"sillar",16)
	drum(Vector3(0,0.89,0),0.91,0.91,0.012,0x252829,16)
	for i in 16:
		var a := (i+0.5)*TAU/16.0
		var stone := Transform3D(Basis(Vector3.UP,-a),Vector3(cos(a),0, sin(a))*0.948)
		stone.origin.y = 0.965
		tbox(stone.scaled_local(Vector3(0.32,0.178,0.375)),[0xca9067,0xba7e52,0xc88b5d][i%3])
	bar(Vector3(-1.36,3.27,0),Vector3(1.36,3.27,0),0.139,0.13,0x8c4026)
	for side in [-1,1]:
		box(side*0.92-0.072,0.98,-0.07,0.144,1.62,0.14,OAK)
		bar(Vector3(0,2.82,-0.97*side),Vector3(0,3.21,0),2.65,0.115,0xa54e32)
		for i in 14:
			var x := i*0.194-1.26
			bar(Vector3(x,2.88,-0.97*side),Vector3(x,3.27,0),0.096,0.084,0xc56439 if i%3 else 0xbb572f)
		bar(Vector3(side*0.92,2.72,-0.87),Vector3(side*0.92,2.72,0.87),0.14,0.14,OAK)
		for end in [-1,1]:
			bar(Vector3(0.92*side,2.29,0),Vector3(0.92*side,2.7,0.59*end),0.105,0.105,OAK)
		box(side*0.92-0.065,2.5,-0.065,0.13,0.64,0.13,OAK)
	bar(Vector3(-1.22,1.98,0),Vector3(1.33,1.98,0),0.14,0.14,0x633f27)
	bar(Vector3(1.28,1.98,0),Vector3(1.28,1.65,0),0.057,0.057,STEEL_GREY)
	bar(Vector3(1.28,1.65,0),Vector3(1.51,1.65,0),0.075,0.075,STEEL_GREY)
	for i in 6:
		box(-0.16+i*0.055,1.87,-0.11,0.043,0.22,0.22,0xc9a166)
	drum(Vector3(0,1.55,-0.085),0.018,0.018,0.36,0xd4a974,6)
	for s in [-1,1]:
		bar(Vector3(s*0.17,1.39,-0.085),Vector3(0,1.56,-0.085),0.018,0.018,STEEL_GREY)
	drum(Vector3(0,1.1,-0.085),0.14,0.18,0.28,0x768c91,10)
	drum(Vector3(0,1.36,-0.085),0.19,0.19,0.04,0xb8c1bc,10)
	drum(Vector3(0,1.4,-0.085),0.157,0.157,0.004,0x44555b,10)
	_block(Vector3(0,0.93,0),Vector3(2.07,2.36,2.07))
	# The shared electric pump, between two opposed outlet pipes.
	box(-0.44,0.07,-1.45,0.88,0.44,0.43,0x366876)
	for j in 6:
		box(-0.34+j*0.125,0.13,-1.48,0.034,0.4,0.47,0x5d8791)
	# Riveted serial plate. Read from the lane, like the two farm signs.
	box(-0.283,0.188,-1.514,0.566,0.219,0.036,0x243b3d)
	box(-0.273,0.198,-1.523,0.546,0.199,0.01,0xe6b566)
	for x in [-0.245,0.245]:
		ball(Vector3(x,0.294,-1.525),0.015,STEEL_GREY,1,6,4)
	var plate := _sign(P.SERIAL,Vector3(0,0.298,-1.528),72,0x31271f,0.002,true)
	plate.visibility_range_end = 12
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1,1]:
		bar(Vector3(0,0.24,-1.29),Vector3(side*1.38,0.24,-1.29),0.11,0.11,STEEL_GREY)
		box(side*1.38-0.055,-0.24,-1.345,0.11,0.54,0.11,STEEL_GREY)
		drum(Vector3(side*0.95,0.29,-1.29),0.033,0.033,0.14,STEEL_GREY,6)
		drum(Vector3(side*0.95,0.43,-1.29),0.15,0.15,0.046,RUST,8)
	_block(Vector3(0,0.2,-1.25),Vector3(2.76,0.62,0.43))

func _olive(x: float,z: float,k: float) -> void:
	_at(x,z,x+z)
	drum(Vector3(0,-0.32,0),0.43*k,0.285*k,1.61*k,0x654932,8)
	for j in 4:
		var a := TAU*j/4.0
		var v := Vector3(cos(a),0,sin(a))
		var p := (v*1.07+Vector3.UP*(2.15+0.26*sin(j*4)))*k
		bar(Vector3.UP*0.83*k,p,0.34*k,0.3*k,0x725336)
		ball(p,1.29*k,"oliva",0.77,9,5)
		ball(p+Vector3.UP*0.54*k,0.97*k,"verde",0.71,8,4)
	_block(Vector3(0,0.74,0),Vector3(0.72*k,1.96,0.72*k))

func _gear(side: int) -> void:
	_at(12.1*side,3.25)
	if side==1:
		# A pallet of wooden picking crates, a couple left empty.
		for i in 5:
			var x := (i%2)*0.82
			var y := floori(i*0.5)*0.39
			box(x,y,-0.3,0.76,0.065,0.6,OAK)
			for j in 3:
				box(x,y+0.08+j*0.104,-0.3,0.76,0.075,0.6,0xc38d54 if j%2==0 else 0xae7849)
			for dx in [0.03,0.65]:
				box(x+dx,y,-0.32,0.08,0.39,0.64,OAK)
			if i<3:
				continue
			box(x+0.11,y+0.365,-0.255,0.54,0.008,0.51,0x5c432b)
		_block(Vector3(0.8,0.49,0),Vector3(1.59,1.34,0.65))
	else:
		# A caged irrigation tank and its shut-off tap.
		box(-0.75,-0.17,-0.64,1.5,0.37,1.28,OAK)
		box(-0.69,0.2,-0.59,1.38,1.21,1.18,0xdce1c9)
		for j in 6:
			box(-0.73+j*0.283,0.16,-0.625,0.04,1.29,1.25,0x7d8c86)
		for j in 4:
			box(-0.743,0.31+j*0.34,-0.642,1.486,0.039,1.284,0x869591)
		drum(Vector3(0,1.41,0),0.21,0.21,0.065,INK,10)
		box(-0.07,0.21,-0.79,0.14,0.16,0.45,0x33656a)
		_block(Vector3(0,0.69,0),Vector3(1.5,1.75,1.3))

func _tractor(side: int) -> void:
	var modern := side<0
	var paint := 0x327953 if modern else 0xc5432f
	var wheel := 0xedb938 if modern else 0xe7d6a7
	var width := 0.79 if modern else 0.71
	_at(side*7.8,5.6,-side*0.24)
	box(-0.49,0.44,-1.47,0.98,0.45,3.14,STEEL_GREY)
	box(-0.57,0.84,-1.81,1.14,0.64,1.92,paint)
	box(-0.51,1.48,-1.72,1.02,0.07,1.83,paint)
	box(-0.43,0.93,-1.83,0.86,0.45,0.044,INK)
	for i in 8:
		box(-0.38+0.105*i,0.95,-1.841,0.029,0.41,0.036,0x93968b)
	box(-0.74,0.53,-2.0,1.48,0.19,0.32,STEEL_GREY)
	for s in [-1,1]:
		box(s*0.47-0.09,1.19,-1.88,0.18,0.17,0.14,LIME)
		box(s*0.57-0.017,1.29,-1.69,0.034,0.087,1.55,wheel)
		box(s*width-0.295,1.63 if modern else 1.49,0.22,0.59,0.105,1.6,paint)
		box(s*0.76-0.216,0.47,-0.23,0.43,0.079,0.46,STEEL_GREY)
		_wheel(s,width,1.07,0.81 if modern else 0.72,0.49,wheel)
		_wheel(s,width,-1.22,0.54 if modern else 0.41,0.335,wheel)
	drum(Vector3(0.35,1.52,-0.76),0.065,0.065,0.92,STEEL_GREY,9)
	drum(Vector3(0.35,1.75,-0.76),0.093,0.093,0.52,INK,9)
	if modern:
		box(-0.64,1.07,0.04,1.28,1.53,1.45,0x476879)
		for x in [-0.66,0.6]:
			for z in [-0.015,1.49]:
				box(x,1.1,z,0.06,1.57,0.069,INK)
			box(x,1.72,0.78,0.06,0.9,0.06,INK)
			bar(Vector3(x,2.52,0),Vector3(x*1.53,2.44,-0.16),0.044,0.044,STEEL_GREY)
			box(x*1.53-0.069,2.24,-0.2,0.138,0.29,0.069,INK)
		box(-0.74,2.58,-0.14,1.48,0.17,1.83,paint)
		box(-0.49,2.74,0.44,0.98,0.12,0.82,LIME)
		for x in [-0.54,0.54]:
			box(x-0.114,2.6,-0.158,0.228,0.088,0.065,LIME)
		drum(Vector3(0.52,2.73,1.29),0.098,0.08,0.175,0xff932d,9)
		bar(Vector3(-0.32,2.56,-0.022),Vector3(0.31,1.7,-0.022),0.028,0.035,INK)
	else:
		box(-0.36,1.08,0.5,0.72,0.16,0.64,0x503225)
		box(-0.36,1.23,1.0,0.72,0.39,0.12,0x543728)
		bar(Vector3(0,1.1,0),Vector3(0,1.59,0.35),0.06,0.06,STEEL_GREY)
		for i in 10:
			var a := i*TAU/10
			var b := (i+1)*TAU/10
			bar(Vector3(0.24*cos(a),1.59-0.13*sin(a),0.35+0.19*sin(a)),Vector3(0.24*cos(b),1.59-0.13*sin(b),0.35+0.19*sin(b)),0.036,0.036,INK)
		for x in [-0.5,0.5]:
			box(x-0.047,0.94,1.33,0.094,1.62,0.107,STEEL_GREY)
		box(-0.547,2.53,1.33,1.094,0.088,0.107,STEEL_GREY)
	_block(Vector3(0,1.11,0),Vector3(2*width+0.42,2.55,3.83))

func _wheel(side: int,axle: float,z: float,r: float,w: float,colour: int) -> void:
	var keep := _xf
	_xf *= Transform3D(Basis(Vector3.BACK,-side*PI/2.0),Vector3(side*axle,r,z))
	drum(Vector3(0,-w/2,0),r,r,w,INK,16)
	drum(Vector3(0,w/2,0),r*0.72,r*0.64,0.056,0x363539,16)
	drum(Vector3(0,w/2+0.05,0),r*0.53,r*0.47,0.055,colour,14)
	drum(Vector3(0,w/2+0.1,0),r*0.23,r*0.2,0.056,STEEL_GREY,10)
	for i in 16:
		var a := i*TAU/16
		var b := a+0.18*side
		bar(Vector3(r*cos(a),-w*0.45,r*sin(a)),Vector3(r*cos(b),w*0.45,r*sin(b)),0.095,0.115,0x363539)
	_xf = keep
