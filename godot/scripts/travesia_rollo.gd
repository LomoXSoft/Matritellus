extends RefCounted
## Travesía del Rollo, nos. 2–6. The open ground is in front of no. 4.
## The apparent alley in the building outlines is the footprint of two
## adjoining lock-ups, seen end-on from the bend (Street View, Nov 2024).
const A := Vector2(-552.20,108.90)
const B := Vector2(-551.80,114.45)
const C := Vector2(-551.29,115.56)
const HOUSE := Vector2(-562.60,107.98)
const IRON := 0x412e27
const CABLE := 0x3e3330
const STONE := 0xd7b891
const EDGE := 0x8e684d

static func plan() -> Dictionary:
	var apron := PackedVector2Array([HOUSE,A,B,C,Vector2(-551.81,115.49),
		Vector2(-555.12,113.38),Vector2(-562.80,109.23)])
	return {"id":"rollo_apron","o":HOUSE,"u":Vector2.RIGHT,"base":MapData.height(HOUSE),
		"len":HOUSE.distance_to(A),"h":7.8,"cleared":apron}

var h

func build(builder) -> void:
	h = builder
	h._ugena_floor(h.def.cleared,"rollo_concrete",0.061)
	# Carry the line and mailbox over the adjoining pink facade.
	var pink := Vector2(-567.8,106.84)
	h._yard_frame(pink,HOUSE-pink)
	var run := pink.distance_to(HOUSE)
	var cable: float = h._ground(run,0,3.14).y
	h._finca_wire(run,cable,0.008)
	h.box(2.61,cable-1.67,0.003,0.26,0.39,0.11,0x356043)
	h.box(2.59,cable-1.31,0.005,0.3,0.063,0.14,0x274938)
	h.box(2.64,cable-1.39,0.114,0.19,0.036,0.015,0x192921)
	h._yard_frame(HOUSE,A-HOUSE)
	# Use the same height datum as the hand-built frontage on the sloping street.
	for house in MapData.houses:
		if house.id=="rol_tr4":
			_house(h.length,house.base-h.base)
			break
	_forecourt(h.length)
	# The high brick return continues behind the house, parallel to its
	# facade, and ends over the first sheet of the garage roof.
	var lip: float = h._ground(h.length,0,3.10).y
	h.box(9.92,lip,-5.30,7.36,4.23,5.08,"brick_orange")
	h.box(9.92,lip+4.23,-5.30,7.36,0.68,5.08,"brick")
	h._school_roof(9.85,7.51,-0.13,-5.36,lip+4.94,0.48)
	h._yard_frame(A,B-A)
	_garages(A.distance_to(B))
	_turn()
	h._xf = Transform3D.IDENTITY

func _forecourt(w: float) -> void:
	# A narrow strip of slabs along the doorstep, then worn concrete.
	for k in 14:
		var l := k*w/14
		var r := (k+1)*w/14
		h.quad(h._ground(l,0,0.072),h._ground(r,0,0.072),
			h._ground(r,0.79,0.072),h._ground(l,0.79,0.072),0xc1b39f if k%4 else 0xbcad99,Vector3.UP)
		h.quad(h._ground(l,0.79,0.073),h._ground(r,0.79,0.073),
			h._ground(r,0.823,0.069),h._ground(l,0.823,0.069),0x897563,Vector3.UP)
	# Drain beside the dropped kerb.
	for k in 12:
		var l := 8.19+k*0.042
		h.quad(h._ground(l,1.05,0.069),h._ground(l+0.042,1.05,0.069),
			h._ground(l+0.042,1.34,0.069),h._ground(l,1.34,0.069),0x635952 if k%2 else 0x342f2b,Vector3.UP)

# Keep the surveyed shell, openings and roof of rol_tr4. The entrance
# grille is at the street, with the wooden door at the back of the recess.
func _house(w: float,base: float) -> void:
	var left := 0.225*w-1.42
	var right := 0.809*w-0.98
	var y := base+2.56
	h._finca_door(left,2.84,y,0x71412c,false,false,true)
	h.box(left+2.51,y-1.39,-0.109,0.28,0.37,0.115,IRON)
	h.box(left+2.54,y-1.15,0.009,0.22,0.034,0.018,0xbcaa8c)
	h.box(left+2.56,y-1.31,0.008,0.18,0.063,0.017,0x876951)
	var step: float = h._ground(right+1,0,0.12).y
	var lintel := base+2.31
	h.box(right,step,-0.87,1.96,lintel-step,0.055,0x251d1a)
	for x in [right,right+1.90]:
		h.box(x,step,-0.85,0.06,lintel-step,0.65,"brick_buff")
	h.box(right,h.FOOT,-0.86,1.96,step-h.FOOT,0.92,0xb5997a)
	h.box(right,lintel-0.047,-0.86,1.96,0.046,0.6,0x876e5d)
	h.box(right+0.18,step,-0.81,1.52,lintel-step-0.14,0.07,0x58372a)
	for k in 3:
		h.box(right+0.26+0.47*k,step+0.85,-0.73,0.39,1.05,0.02,0x271f1e)
	for j in 15:
		var x := right+0.026+j*1.9/14
		h.box(x,step,-0.071,0.025,lintel-step,0.031,IRON)
		h.box(x-0.011,step+1.43,-0.08,0.047,0.059,0.046,0x8c633f)
	for t in [step,step+0.43,step+1.29,lintel-0.47,lintel-0.04]:
		h.box(right,t,-0.068,1.96,0.037,0.038,IRON)
	h.box(right-0.75,base+1.51,0,0.46,0.34,0.053,0xe3d6c1)
	h.box(right-0.69,base+1.69,0.056,0.13,0.08,0.018,0x63544a)
	h.box(right-0.45,base+2.40,0,0.18,0.26,0.083,0xc3b194)
	# Small painted house number above the ironwork.
	var near := right+0.91
	h._bar(Vector2(near,lintel+0.19),Vector2(near+0.103,lintel+0.33),0.015,0.025,IRON)
	h.box(near,lintel+0.18,0,0.16,0.023,0.021,IRON)
	h.box(near+0.096,lintel+0.10,0,0.021,0.23,0.021,IRON)
	for p in [0.19,0.49,0.797]:
		_balcony(p*w,base+3.06)
	for j in 14:
		h.box(0.13+j*0.78,base+6.21,0,0.103,0.15,0.33,0x72442d)
	h.box(-0.02,base+6.37,0,w+0.04,0.11,0.37,0x75442b)
	h.box(0.02,h.FOOT,0,0.076,base+6.4-h.FOOT,0.085,0x9f775a)
	h._finca_wire(right-0.51,base+2.86,0.01)
	h.box(right-0.53,base+2.53,0,0.029,0.27,0.037,CABLE)

# Bowed railings with a narrow waist and an iron scroll at either end.
func _balcony(x: float,y: float) -> void:
	h.box(x-0.89,y-0.15,-0.02,1.78,0.16,0.48,STONE)
	h.box(x-0.81,y-0.23,0,1.62,0.086,0.38,EDGE)
	h.box(x-0.70,y+2.54,0,1.40,0.05,0.086,STONE)
	h.box(x-0.45,y+2.49,0,0.90,0.052,0.09,0xb8906e)
	for k in 2:
		var l := x-0.55+k*0.64
		h.box(l,y+0.11,-0.188,0.462,0.69,0.012,0xc3b7a0)
		for j in 4:
			h.box(l+0.043+j*0.113,y+0.12,-0.174,0.032,0.69,0.022,0xded7c7)
	for k in 13:
		var a := x+(k-6)*0.132
		var b := a+0.066*(k-6)/6
		h._bar(Vector2(a,y),Vector2(b,y+0.26),0.433,0.028,IRON)
		h._bar(Vector2(b,y+0.26),Vector2(a,y+0.65),0.433,0.028,IRON)
		h.box(a-0.013,y+0.64,0.416,0.026,0.44,0.028,IRON)
		h.box(a-0.022,y+0.76,0.406,0.044,0.048,0.052,EDGE)
	for by in [0.035,0.84,1.045]:
		h.box(x-0.82,y+by,0.408,1.64,0.036,0.05,IRON)
		for edge in [x-0.82,x+0.785]:
			h.box(edge,y+by,0,0.035,0.037,0.428,IRON)
	for side in [-1,1]:
		var start := Vector2(x+side*0.79,y+0.57)
		for k in range(1,12):
			var angle := k*0.63
			var end := Vector2(x+side*(0.65+0.14*cos(angle)),y+0.37+0.20*sin(angle))
			h._bar(start,end,0.449,0.022,IRON)
			start = end
		h.box(x+side*0.79,y,0.19,0.026,1.08,0.027,IRON)

func _garages(w: float) -> void:
	var y: float = h._ground(0,0,3.04).y
	var key := "r"+str(0xa89b8b)
	# One pair of leaves across the two old openings. The lane owns the
	# collision, walls and doors so nothing remains across a broken gate.
	for x in [-0.03,w-0.45]:
		h.box(x,h.FOOT,-0.27,0.48,y-h.FOOT,0.27,key)
	h.box(0.45,y-0.53,-0.27,w-0.9,0.53,0.27,key)
	h.box(0.38,y-0.59,-0.095,w-0.76,0.065,0.12,0x51483e)
	h.box(w-0.40,y-2.14,0,0.36,0.28,0.054,0xe4ddca)
	h.box(w-0.37,y-2.0,0.05,0.30,0.064,0.027,0x716452)
	h.box(0.12,y-0.59,0,0.17,0.26,0.068,0x504139)
	h.box(-0.04,y-0.10,0,w+0.08,0.11,0.23,0x766c61)
	for j in ceili(w/0.18):
		h.box(j*0.18,y-0.018,0.012,0.08,0.05,0.22,0xa39a8b)
	# Narrow kerb and a worn strip along the metal doors.
	var n := ceili(w/0.61)
	for j in n:
		var a := j*w/n
		var b := (j+1)*w/n
		h.quad(h._ground(a,0.01,0.089),h._ground(b,0.01,0.089),
			h._ground(b,0.47,0.089),h._ground(a,0.47,0.089),0xab9d87 if j%3 else 0xb5a896,Vector3.UP)
		h.quad(h._ground(a,0.47,0.088),h._ground(b,0.47,0.088),
			h._ground(b,0.54,0.07),h._ground(a,0.54,0.07),0x72685a,Vector3.UP)

# Return to Calle del Rollo along the existing building edges at no. 2.
const RETURN := [Vector2(-551.75,114.45),C,Vector2(-548.24,117.30),
	Vector2(-545.87,119.92),Vector2(-544.67,119.66)]

static func sides() -> Dictionary:
	var spans := {}
	for j in RETURN.size()-1:
		var a: Vector2 = RETURN[j]
		var b: Vector2 = RETURN[j+1]
		spans[Vector4(b.x,b.y,a.x,a.y)] = 4.08
	return spans

func _turn() -> void:
	var y: float = -0.99-h.base
	for j in RETURN.size()-1:
		var a: Vector2 = RETURN[j]
		var b: Vector2 = RETURN[j+1]
		var w := a.distance_to(b)
		h._yard_frame(a,b-a)
		var holes := []
		if j==2:
			var sill: float = h._ground(1,0,1.15).y
			holes.append(Rect2(0.66,sill,1.16,1.27))
			h.window(0.66,sill,1.16,1.27,0,0.96,0x726053,0xb6ab99)
			h.grille(0.62,sill-0.026,1.24,1.35,0)
		h.wall(-0.02,w+0.02,h.FOOT,y,0,0.26,holes,"r"+str(0xada08e))
		h._arroyo_wear(0,w,0.48,0.011,0x968671,j)
		h.box(-0.04,y-0.12,-0.09,w+0.08,0.14,0.22,0x7d6856)
		h._finca_wire(w,y-0.32,0.014)
		if j==1:
			h._finca_meter(1.5)
		h.quad(h._ground(0,0,0.07),h._ground(w,0,0.07),
			h._ground(w,0.39,0.07),h._ground(0,0.39,0.07),0xb9ac94,Vector3.UP)
		h.quad(h._ground(0,0.39,0.07),h._ground(w,0.39,0.07),
			h._ground(w,0.46,0.06),h._ground(0,0.46,0.06),0xdab04f,Vector3.UP)
