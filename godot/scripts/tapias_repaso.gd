extends RefCounted
## Front edges in map coordinates, left to right as seen from the road.
## Survey ID, polyline, wall height, finish, gate offset, width and colour.
## The two frontages of Santo 67 meet the small existing corner building.
const FRONTS := {
	# Frontages confirmed in the second pass over the open routes.
	332: [[Vector2(76.07,-37.39),Vector2(72.52,-38.99)],3.28,0xdac6a9,0.27,3.31,0x99938c],
	291: [[Vector2(-206.2,-159.51),Vector2(-208.36,-161.05)],3.51,0xefcfac,0.14,2.36,0x764835],
	50: [[Vector2(156.61,-24.20),Vector2(151.91,-25.44)],3.98,0xe7d8bd,0.22,4.36,0xd9cbb4],
	112: [[Vector2(-357.90,88.78),Vector2(-361.54,76.24)],2.68,"brick_red",0.24,2.81,0x554847],
	141: [[Vector2(-289.78,-355.01),Vector2(-282.54,-349.86)],3.76,0xe6d8b8,4.58,2.66,0xbb884b],
	375: [[Vector2(759.32,400.58),Vector2(754.92,409.57)],3.46,0xf6f0e2,5.04,3.14,0x514e49],
	452: [[Vector2(457.17,345.66),Vector2(458.25,341.04)],4.64,0xeee7d6,1.93,1.13,0x755033],
	8: [[Vector2(-166.37,376.49),Vector2(-184.55,370.56)],2.48,"brick_red",1.14,3.54,0x354c3b],
	14: [[Vector2(61.2,356.18),Vector2(59.09,371.93)],3.16,0xb6a695,4.76,3.24,0x585852],
	27: [[Vector2(319.61,304.02),Vector2(323.56,305.23)],3.09,0xc68f58,0.27,2.52,0x69736e],
	35: [[Vector2(158.36,231.86),Vector2(167.06,234.08)],2.86,0xf6f2e7,5.04,3.34,0x804320],
	42: [[Vector2(224.23,131.27),Vector2(226.39,131.88)],3.65,0xbdb6a4,0,0,0],
	87: [[Vector2(363.75,-287.16),Vector2(368.96,-289.51)],3.23,0xf7f1e4,2.49,2.97,0x893f24],
	92: [[Vector2(180.43,-493.01),Vector2(174.64,-485.09)],2.94,0xb89479,5.83,3.36,0x555f3d],
	99: [[Vector2(435.05,-920.17),Vector2(440.06,-927.7)],2.8,"brick_red",4.94,3.72,0x757675],
	100: [[Vector2(419.37,-896.48),Vector2(430.47,-913.22)],2.72,"brick_red",15.57,4.17,0x818583],
	107: [[Vector2(-279.16,-783.92),Vector2(-283.07,-763.88)],2.55,"brick_brown",1.41,4.02,0x494442],
	113: [[Vector2(-362.36,73.26),Vector2(-366.81,60.07)],2.85,"brick_brown",0,0,0],
	150: [[Vector2(-228.06,-547.09),Vector2(-221.08,-562.19)],3.22,0xa7a69d,3.43,3.62,0x315e50],
	197: [[Vector2(-675.97,-544.64),Vector2(-658.58,-542.53)],2.55,"brick_red",5.21,5.6,0x85948c],
	225: [[Vector2(-601.34,-207.43),Vector2(-612.36,-204.16),Vector2(-613.43,-202.79),Vector2(-615.45,-201.64)],2.92,0xb3a99b,6.45,4.54,0x595b56],
	270: [[Vector2(-178.3,-503.2),Vector2(-178.45,-500.02)],2.95,0xe6d9bb,0,0,0],
	271: [[Vector2(-175.89,-494.32),Vector2(-167.9,-491.81)],3.08,0xe6d9bb,4.57,3.35,0x383c3a],
	272: [[Vector2(-58.87,-568.83),Vector2(-56.03,-568.44)],2.88,"brick_red",0.17,2.51,0x616268],
	298: [[Vector2(-144.24,-455.86),Vector2(-140.13,-467.17),Vector2(-140.56,-468.68),Vector2(-145.34,-474.44)],2.24,"brick_red",0,0,0],
	352: [[Vector2(136.68,-405.6),Vector2(156.16,-411.03)],3.27,0xf6f2e8,0.32,2.94,0x385b43],
	450: [[Vector2(393.85,462.69),Vector2(404.28,465.25)],1.97,0xf3ebdb,0,0,0],
	457: [[Vector2(467.48,182.94),Vector2(473.27,172.85)],2.9,0xc79c62,6.88,3.41,0x553624],
	485: [[Vector2(653.83,505.72),Vector2(655.68,501.91)],2.68,0xf6efde,1.31,2.65,0x396646]
}

var h

func build(builder) -> void:
	h = builder
	var n: int = h.def.number
	var row: Array = FRONTS[n]
	var w: float = h.length
	var y: float = h._ground(w*0.5,0,row[1]).y
	var key = row[2] if row[2] is String else "r"+str(row[2])
	var x: float = row[3]
	var d: float = row[4]
	if n in [332,291,50,112,141,375,452]:
		_access(n,w,x,d,y,key,row[5])
		return
	# Carry the footway over the old gaps where the road mesh abuts the lot.
	if n in [92,197,298,450,457]:
		h._cc_walk(w,0.64 if n!=450 else 0.53,0.043)
	if n==450:
		_rail(w,y,key)
		return
	if n==42:
		_window(w,y,key)
		return
	var slab := 0.29 if n in [27,35,87,92,225,271,457] else 0.13
	var top: float = maxf(y-slab,h._ground(x+d*0.5,0,2.32).y) if d>0 else y-slab
	y = maxf(y,top+0.07)
	if d>0:
		h._court_opening(x,d,top,y,key,0.31)
		if n==35:
			h._patio_timber(x,d,top,row[5],false)
		else:
			h._finca_door(x,d,top,row[5],n in [99,100,107,197,225,272],n==457)
		_gate(n,x,d,top,y)
	else:
		h.box(-0.035,h.FOOT,-0.31,w+0.07,y-h.FOOT,0.31,key)
	_cap(w,y,n)
	_finish(n,w,x,d,y)
	# The two chamfers share their first wall's level. Return to the
	# neighbouring building instead of cutting across the pavement.
	var line: Array = row[0]
	for j in range(1,line.size()-1):
		h._yard_frame(line[j],line[j+1]-line[j])
		var side: float = line[j].distance_to(line[j+1])
		h.box(-0.02,h.FOOT,-0.31,side+0.05,y-h.FOOT,0.31,key)
		_cap(side,y,n)
	h._xf = Transform3D.IDENTITY

func _cap(w: float,y: float,n: int) -> void:
	if n in [35,87,92,225,457,485]:
		h._cc_eave(w,y,0xa55d38 if n!=92 else 0x86563d)
	else:
		h.box(-0.04,y,-0.35,w+0.08,0.077,0.42,0x93492d if n in [113,298,352] else 0x968878)

func _gate(n: int,x: float,d: float,top: float,y: float) -> void:
	var trim = "brick_red" if n in [8,99,100,197,352] else 0xcbbfa6
	if n in [35,87,485]:
		trim = 0xfff9ea
	for a in [x-0.13,x+d]:
		h.box(a,h.FOOT,-0.025,0.13,y-h.FOOT+0.06,0.1,trim)
	if n in [99,100,107,197]:
		h.box(x-0.16,top,-0.19,d+0.32,0.095,0.22,0x4b4440)
	else:
		h.box(x-0.13,top,-0.02,d+0.26,y-top+0.045,0.097,trim)
	if n in [27,35,457,485]:
		h.box(x-0.23,y+0.06,-0.41,d+0.46,0.10,0.78,0x8c512e)
	if n in [35,87,92,271,485]:
		for j in [0.18,0.82]:
			for b in [0.12,0.88]:
				h.box(x+d*j-0.104,top*b,-0.081,0.208,0.055,0.055,0x3e332a)
	if n in [99,100,197,225,272]:
		var sill: float = h._ground(x+d-0.68,0,0.08).y
		h.box(x+d-1.10,sill,-0.104,0.91,0.031,0.038,0x494542)

func _finish(n: int,w: float,x: float,d: float,y: float) -> void:
	var plinth := {35:"stone",87:"stone",107:0x938271,270:0x796c59,271:0x796c59,
		352:0x85372d,457:0x916e50,485:0xe1d7bc}
	for part in [Vector2(0,x),Vector2(x+d,w-x-d)]:
		var l: float = part.x
		var size: float = part.y
		if size<0.08:
			continue
		if plinth.has(n):
			var high: float = h._ground(l+size/2,0,0.78 if n in [35,87] else 0.53).y
			h.box(l,h.FOOT,0,size,high-h.FOOT,0.026,plinth[n])
		if n in [8,14,92,113,225,298,485]:
			h._arroyo_wear(l,size,0.55 if n==92 else 0.26,0.028,0x967965 if n==92 else 0x9e8d77,n)
		if n==150:
			_blocks(l,size,y)
		if n in [8,100,107,113,197] and size>6.0:
			var count := ceili(size/4.7)
			for k in range(1,count):
				h.box(l+size*k/count,h.FOOT,0,0.2,y-h.FOOT+0.03,0.07,"brick_brown")
	if n in [8,14,27,87,99,100,197,271,352]:
		h._finca_meter(x-0.96 if x>1.1 else x+d+0.24)
	if n in [14,27,87,225,271,352,457]:
		h._finca_wire(w,y-0.14,0.01)
	if n in [99,100,107,197]:
		var pole := x-0.19
		h.box(pole,h.FOOT,0.088,0.052,y+0.72-h.FOOT,0.05,0x494440)
		h.box(pole-0.035,y+0.57,0.08,0.12,0.15,0.13,0x70695e)

func _blocks(x: float,w: float,y: float) -> void:
	for j in 17:
		var a := y-j*0.22
		h.box(x,a,0,w,0.012,0.012,0x787970)
		for k in ceili(w/0.55):
			var pos := k*0.55+(0.275 if j%2 else 0.0)
			if pos<w-0.014:
				h.box(x+pos,a-0.22,0,0.012,0.22,0.012,0x787970)

func _window(w: float,y: float,key) -> void:
	var x := w*0.5
	h.box(-0.04,h.FOOT,-0.31,w+0.08,y-h.FOOT,0.31,key)
	h.box(0,h.FOOT,0,w,0.53-h.FOOT,0.03,0x9e8c73)
	h.box(x-0.56,0.94,0,1.12,1.34,0.055,0x593a29)
	for a in [x-0.49,x+0.025]:
		h.box(a,1,0.05,0.47,1.21,0.02,0x293547)
	h.box(x-0.67,0.87,0,1.34,0.09,0.20,0xd1c7b1)
	for j in 8:
		h.box(x-0.55+j*0.155,0.96,0.133,0.028,1.38,0.027,0x343233)
	for a in [1.01,1.42,2.2]:
		h.box(x-0.61,a,0.125,1.22,0.035,0.054,0x343233)
	h._finca_wire(w,y-0.36,0)
	_cap(w,y,42)

func _rail(w: float,y: float,key) -> void:
	var z := y-1.31
	h.box(-0.04,h.FOOT,-0.31,w+0.08,z-h.FOOT,0.31,key)
	h.box(0,z,-0.36,w,0.085,0.42,0x9a6549)
	var bays := ceili(w/2.5)
	var step := w/bays
	for i in bays:
		var x := i*step
		for j in 12:
			h.box(x+(j+0.5)*step/12,z,-0.17,0.029,1.31,0.034,0x323336)
		for a in [0.16,1.17]:
			h.box(x,z+a,-0.18,step,0.048,0.06,0x343334)
	for i in bays+1:
		h.box(i*step-0.036,z,-0.19,0.072,1.41,0.085,0x222326)

# The narrow plots have roofs behind the doors. Keep the two open-air
# yards (Jesús y María and Silos) uncovered behind their masonry.
func _access(n: int,w: float,x: float,d: float,y: float,key,colour: int) -> void:
	var sill: float = h._ground(x+d*0.5,0,0.04).y
	var lintel: float = {332:y-0.18,291:y-0.17,50:y-0.2,112:y-0.24,
		141:sill+2.61,375:sill+2.97,452:sill+2.16}[n]
	h._court_opening(x,d,lintel,y,key,0.31)
	if n==452:
		h._patio_timber(x,d,lintel,colour,false)
	elif n==375:
		_sectional(x,d,sill,lintel,colour)
	elif n==291:
		# Open bars over the rusty folding leaves, with the dark garage beyond.
		h._finca_door(x,d,lintel-0.41,colour,false,false,true)
		h.box(x,lintel-0.43,-0.30,d,0.44,0.028,0x271f1a)
		for j in 17:
			h.box(x+0.03+j*(d-0.08)/16,lintel-0.43,-0.132,0.022,0.43,0.033,0x86543b)
	else:
		h._finca_door(x,d,lintel,colour,n in [332,50,141],false,true)
	match n:
		332:
			_lean_to(w,y,5.26,key)
			h._plate(x+0.84,sill+2.24,-0.085,"vado")
			h.box(x-0.06,lintel,-0.11,d+0.12,0.096,0.14,0x463831)
			h._finca_wire(w,y-0.028,0.015)
		291:
			h._court_cover(y,4.24,key)
			h._court_base(x,d,sill+0.52,0x4e6282)
			h._finca_wire(w,y-0.023,0.016)
			h.box(w-0.087,h.FOOT,0.03,0.044,y-h.FOOT,0.046,0x604133)
		50:
			h._court_cover(y,5.68,key)
			h._finca_wire(w,y-0.067,0.009)
			h._finca_wire(w,y-0.118,0.009)
			h.box(w-0.102,y-1.11,0,0.088,1.02,0.057,0x443630)
		112:
			h.box(-0.02,y,-0.32,w+0.04,0.086,0.34,0x995539)
			for k in 3:
				h._ugena_ivy(Vector3(3.2+k*0.28,y+0.03+0.19*sin(k*2),-0.093),
					Vector3(0.52,0.48,0.51),0x6d783d if k!=1 else 0x879253)
		141:
			_lean_to(w,y,4.56,key)
			h._court_base(x,d,sill+0.62,0xc98a6a)
			h._finca_wire(w,y-0.19,0.004)
			h.box(0.92,sill+0.12,0.026,0.75,0.36,0.02,0x453731)
			for k in 9:
				h.box(0.96+k*0.08,sill+0.12,0.047,0.025,0.36,0.017,0x8e7361)
			for k in 4:
				for j in 8:
					h.box(x+0.17+j*0.33,sill+0.26+0.69*k,-0.114,0.03,0.03,0.02,0x79502e)
		375:
			_lean_to(w,y,3.14,key)
			h._court_base(x,d,sill+0.94,"stone")
			h.box(w-1.19,sill+1.12,0,0.57,0.38,0.04,0xd6cfc2)
			h.box(w-0.91,sill+1.24,0.04,0.19,0.12,0.02,0x383633)
		452:
			h._cc_eave(w,y,0x975831)
			h._court_base(x,d,sill+0.49,0xb4654c)
			h._arroyo_wear(0,x,0.4,0.029,0x925941,6)
			h._arroyo_wear(x+d,w-x-d,0.38,0.029,0x9b6249,3)
			for k in 3:
				h._finca_wire(w,sill+2.57+0.043*k,0.028)

func _lean_to(w: float,y: float,depth: float,key) -> void:
	var roof := PackedVector3Array([Vector3(-0.04,y+0.09,0.18),Vector3(w+0.04,y+0.09,0.18),
		Vector3(w+0.04,y+0.72,-depth),Vector3(-0.04,y+0.72,-depth)])
	h._tile_plane(roof)
	for j in range(1,4):
		h._reveal(roof[(j+1)%4],roof[j],h.FOOT,key)
	h._cc_eave(w,y,0xad5b38)

func _sectional(x: float,d: float,sill: float,lintel: float,colour: int) -> void:
	h.box(x,h.FOOT,-0.23,d,lintel-h.FOOT,0.09,0x302d2b)
	for j in 7:
		var step := (lintel-sill)/7
		h.box(x+0.042,sill-0.056+j*step,-0.15,d-0.084,step-0.012,0.046,colour)
	h.box(x+d*0.53,sill+0.91,-0.107,0.18,0.033,0.04,0x232121)
