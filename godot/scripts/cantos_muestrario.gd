extends RefCounted
## Low-poly stock shared by the two windows and the sales floor. Build it
## into the room's static batches, without a separate node for each shoe.
const COLOURS := [0x633f31,0xc28344,0x263346,0x91323b,0xf5ebce,0x313136,0x406367,0x9a5c35]
const CREAM := 0xffefd4
const LEATHER := 0x392824

static func shoe(b, p: Vector3, n: int, yaw: float, scale_by := 1.0) -> void:
	var save: Transform3D = b._xf
	b._xf = save * Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_by),p)
	var colour: int = COLOURS[n%8]
	var kind := n%5
	var sole := CREAM if kind==1 else LEATHER
	# Heel, rounded toe, vamp and a dark opening.
	b.box(-0.15,0,-0.063,0.268,0.025,0.126,sole)
	b.drum(Vector3(0.113,0,0),0.063,0.063,0.025,sole,8)
	b.box(-0.144,0.025,-0.06,0.257,0.053,0.12,colour)
	b.drum(Vector3(0.113,0.025,0),0.061,0.048,0.053,colour,8)
	var h := [0.29,0.065,0.025,0.15,0.046]
	b.box(-0.14,0.078,-0.058,0.127,h[kind],0.116,colour)
	b.box(-0.122,0.079+h[kind],-0.042,0.094,0.004,0.084,0x261d1e)
	if kind==1 or kind==4:
		for j in 3:
			b.box(-0.009+j*0.026,0.078,-0.049,0.012,0.009,0.098,CREAM)
	elif kind==3:
		b.box(-0.145,0.146,-0.061,0.138,0.024,0.122,0xd29955)
	b._xf = save

static func stock(b) -> void:
	# Two walnut bays, each with a lit pelmet and four shoe shelves.
	for bay in 2:
		var z := 0.46+bay*2.99
		b._wall(Vector3(3.47,0.18,z+1.4),Vector3(0.65,0.36,2.8),LEATHER)
		b.box(3.69,0.36,z,0.08,2.3,2.8,0xbb8857)
		for edge in [z,z+2.74]:
			b.box(3.14,0.36,edge,0.55,2.3,0.06,LEATHER)
		b.box(3.13,2.58,z,0.58,0.095,2.8,LEATHER)
		b.box(3.19,2.56,z+0.07,0.09,0.02,2.66,CREAM)
		for j in 4:
			var y := 0.36+j*0.54
			b.box(3.14,y,z,0.56,0.05,2.8,0xe6bf8c)
			for i in 5:
				shoe(b,Vector3(3.4,y+0.05,z+0.34+i*0.526),bay*13+i+j*3,-1.84,1.22)
	# Shoe boxes with contrasting lids and size labels, behind the till.
	b._wall(Vector3(-3.48,1.32,6.94),Vector3(0.61,2.64,2.8),LEATHER)
	for row in 5:
		var y := 0.12+row*0.493
		b.box(-3.2,y,5.55,0.58,0.045,2.75,0xcb9962)
		for i in 6:
			for j in 2:
				var z := 5.61+0.44*i
				var bottom := y+0.047+j*0.21
				b.box(-3.17,bottom,z,0.49,0.157,0.391,COLOURS[(i+2*row+j)%8])
				b.box(-3.17,bottom+0.157,z-0.007,0.51,0.042,0.405,0xd4b997)
				b.box(-2.675,bottom+0.04,z+0.06,0.009,0.078,0.158,CREAM)
	# A padded fitting bench beside the mirror, clear of the fitting camera.
	b._wall(Vector3(-1.36,0.18,7.89),Vector3(1.94,0.36,0.66),LEATHER)
	b.box(-2.37,0.36,7.53,2.02,0.135,0.72,0x9e4044)
	b.seat(-1.36,0.495,7.89,0.8,Vector3(0,0,-1))
	b.box(-2.34,0.69,8.5,1.95,2.03,0.09,0xd19c56)
	b.box(-2.27,0.76,8.48,1.81,1.89,0.025,0xb6ccd4)
	for i in 3:
		b.box(-3.6,0.16,0.35+i*0.25,0.58,0.48+i*0.35,0.24,0xb77b50)
		shoe(b,Vector3(-3.31,0.64+i*0.35,0.47+i*0.25),3+i,0.28,1.23)
