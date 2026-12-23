extends "res://scripts/esquinas_pendientes.gd"
## Closed corners at Arroyuelo Bajo 19 and Clavel 82 (November 2024).
## Footprints follow the ground floors, including the returns against neighbours.
const AR := [Vector2(-272.12,111.6),Vector2(-271.06,120.23),
	Vector2(-264.5,119.7),Vector2(-265.14,111.04)]
# Keep the raised sidewalk and the flight down to the avenue outside the wall.
const AR_BASE := [Vector2(-271.77,111.59),Vector2(-270.71,120.02),
	Vector2(-264.50,119.54),AR[3]]
const CL := [Vector2(652.47,-56.36),Vector2(655.81,-72.64),
	Vector2(649.91,-74.45),Vector2(646.96,-64.7),Vector2(650.05,-63.72)]
const CL_BASE := [CL[0],CL[1],CL[2],Vector2(645.91,-61.54),
	Vector2(644.0,-62.08),Vector2(643.07,-59.15)]
const CEMENT := 0xb9ae9d
const SOFFIT := 0xddcdb6

static func corner_plans() -> Array:
	var result := []
	for row in [
		["arroyuelo_bajo_19",Vector2(-268.3,115.5),10.2,AR_BASE],
		["clavel_82",Vector2(651.0,-66.0),6.95,CL_BASE]]:
		result.append({"id":row[0],"o":row[1],"u":Vector2.RIGHT,"base":MapData.height(row[1]),
			"len":18.0,"h":row[2],"outline":PackedVector2Array(row[3])})
	return result

func build_corner(builder) -> void:
	h = builder
	if h.id=="arroyuelo_bajo_19":
		_arroyuelo()
	else:
		_clavel()
	h._xf = Transform3D.IDENTITY

# A visible underside, including the overhang over the old raised pavement.
func _ceiling(ring: Array,y: float) -> void:
	h._xf = Transform3D.IDENTITY
	var v := []
	for pt in ring:
		v.append(Vector3(pt.x-h.o.x,y,pt.y-h.o.y))
	var idx := Geometry2D.triangulate_polygon(PackedVector2Array(ring))
	for i in range(0,idx.size(),3):
		h.tri(v[idx[i]],v[idx[i+1]],v[idx[i+2]],SOFFIT,Vector3.DOWN)

func _arroyuelo() -> void:
	_turn(AR,1)
	var deck := 3.73
	_ceiling(AR,deck)
	# Unfinished ground floor. The infill is continuous behind both sets of lintels.
	var w := _edge(AR_BASE,0,true)
	h.box(0,h.FOOT,-0.26,w,deck-h.FOOT,0.26,"brick_red")
	h.box(0,1.18,-0.03,w,0.22,0.052,CEMENT)
	h.box(0,h.FOOT,-0.04,w,0.27-h.FOOT,0.054,"stone")
	for x in [0.73,3.54,6.12]:
		h.box(x,1.42,-0.02,1.53,1.77,0.032,"brick_orange")
		h.box(x-0.12,3.19,-0.04,1.77,0.14,0.075,CEMENT)
	h._finca_wire(w,3.41,0.0)
	w = _edge(AR_BASE,1,true)
	h.box(0,h.FOOT,-0.26,w,deck-h.FOOT,0.26,"brick_red")
	h.box(0,1.18,-0.03,w,0.22,0.052,CEMENT)
	h.box(0,h.FOOT,-0.04,w,0.27-h.FOOT,0.054,"stone")
	for x in [1.01,4.23]:
		h.box(x,1.42,-0.02,1.48,1.77,0.032,"brick_orange")
		h.box(x-0.12,3.19,-0.04,1.72,0.14,0.075,CEMENT)
	h._finca_wire(w,3.41,0.027)
	h.box(0.17,2.52,0,0.64,0.33,0.048,0x414863)
	h.box(0.19,2.54,0.048,0.60,0.29,0.015,WHITE)
	for j in 2:
		h.box(0.25+0.079*j,2.60+0.105*j,0.063,0.48-0.158*j,0.034,0.01,0x3b4056)
	h.box(w-0.39,h.FOOT,0,0.098,3.56-h.FOOT,0.096,0x67605b)
	h.box(w-0.52,2.88,0.008,0.36,0.41,0.14,0x665d54)
	for side in [2,3]:
		w = _edge(AR_BASE,side)
		h.box(0,h.FOOT,-0.2,w,deck-h.FOOT,0.2,"brick_brown")
	# The open bays have blockwork reveals, floor beams and a dark back wall.
	for i in AR.size():
		w = _edge(AR,i)
		if i>=2:
			h.box(0,deck,-0.23,w,10.2-deck,0.23,"brick_orange")
			continue
		var n := 3 if i==0 else 2
		for j in 2:
			var y := deck+3.23*j
			var holes := []
			for k in n:
				var x := w*(k+0.5)/n-0.80
				holes.append(Rect2(x,y+0.25,1.6,2.38))
				h.box(x-0.03,y+0.22,-0.91,1.66,2.46,0.04,0x382a26)
				for side in [x-0.095,x+1.6]:
					h.box(side,y+0.24,-0.89,0.095,2.41,0.63,"brick_brown")
				h.box(x,y+0.18,-0.9,1.60,0.07,0.86,0x665348)
				for b in 3:
					h.box(x,y+2.55,-0.85+b*0.24,1.6,0.11,0.067,0x846354)
				h.box(x-0.14,y+2.63,-0.05,1.88,0.105,0.075,CEMENT)
			h.wall(0,w,y+0.25,y+3.25,0,0.28,holes,"brick_red")
			h.box(-0.02,y,-0.22,w+0.04,0.25,0.26,CEMENT)
	_roof(AR,10.2,Vector2.ZERO,false)

func _clavel() -> void:
	_turn(CL,1)
	var deck := 3.35
	# The flat rear roof meets the two party walls behind the tiled upper floor.
	var cap := PackedVector3Array()
	for pt in CL_BASE:
		cap.append(Vector3(pt.x-h.o.x,deck,pt.y-h.o.y))
	h._tile_plane(cap,false,"slab")
	for i in range(2,CL_BASE.size()):
		var side := _edge(CL_BASE,i)
		h.box(0,h.FOOT,-0.21,side,deck-h.FOOT,0.21,lime)
		if i>=3:
			h.box(0,deck,-0.14,side,0.23,0.14,lime)
			h.box(0,deck+0.23,-0.16,side,0.05,0.19,0xa55737)
	var length := _edge(CL_BASE,0,true)
	var w := 9.22
	h.wall(0,w,h.FOOT,deck,0,0.23,[Rect2(0.65,h.FOOT,2.87,2.57-h.FOOT),
		Rect2(w-2.21,h.FOOT,1.26,2.5-h.FOOT)],lime)
	h._finca_door(0.65,2.87,2.57,0x917567,true)
	h._finca_door(w-2.21,1.26,2.5,0x654030,false,true)
	for x in [0.51,3.52,w-2.35,w-0.95]:
		h.box(x,h.FOOT,-0.03,0.14,2.69-h.FOOT,0.095,"brick_brown")
	h.box(0.51,2.57,-0.03,3.15,0.14,0.095,"brick_brown")
	h.box(w-2.35,2.5,-0.03,1.54,0.19,0.095,"brick_brown")
	h._finca_meter(4.4)
	h.box(w,h.FOOT,-0.28,length-w,deck-h.FOOT,0.28,"brick_red")
	h.box(w-0.075,h.FOOT,-0.04,0.15,deck-h.FOOT,0.09,"brick_brown")
	w = _edge(CL_BASE,1,true)
	h.box(0,h.FOOT,-0.28,w,deck-h.FOOT,0.28,"brick_red")
	for x in [0.9,3.74]:
		h.box(x,0.98,-0.03,1.13,1.47,0.049,"brick_orange")
		h.box(x-0.1,2.45,-0.03,1.33,0.12,0.086,CEMENT)
	h._finca_meter(0.42)
	h.box(0.18,h.FOOT,0.02,0.083,3.41-h.FOOT,0.085,IRON)
	# Long return on La Niña, paired blank panels around the corner,
	# projecting sills and deep white shutters under a timber eave.
	for i in CL.size():
		w = _edge(CL,i)
		if i>=2:
			h.box(0,deck,-0.24,w,6.95-deck,0.24,lime)
			continue
		h._finca_wire(w,3.18,0.0)
		h.box(0,deck,-0.32,w,0.23,0.35,"brick_brown")
		var holes := []
		var n := 9 if i==0 else 4
		for j in n:
			var mid := w*(j+0.5)/n
			var panel := (j>=n-2 or j==3 or j==5) if i==0 else j in [0,2]
			if panel:
				_panels(mid,w/n-0.27)
				continue
			var rail := i==1 and j==3
			var x := mid-0.55
			holes.append(Rect2(x,3.78,1.10,2.25))
			h.window(x,3.78,1.1,2.25,0,1.0 if j>1 or i==1 else 0.79,0x724b38,0xf5ebd8)
			h.box(x-0.13,3.66,-0.1,1.36,0.12,0.59 if rail else 0.34,CEMENT)
			if rail:
				h.rail(mid,3.78,1.29,0.435,0.84)
		h.wall(0,w,3.58,6.95,0,0.28,holes,"brick_brown")
		var count := ceili(w/0.49)
		for j in count:
			h.box(w*(j+0.5)/count-0.048,6.79,-0.01,0.096,0.16,0.56,0x75442d)
	_roof(CL,6.95,Vector2(0.78,-1.7),false)

func _panels(mid: float,w: float) -> void:
	for i in 3:
		var y := 3.81+i*0.78
		h.box(mid-w/2,y,-0.015,w,0.67,0.044,"r"+str(0xdbcab5))
		h.box(mid-w/2,y,-0.02,w,0.041,0.087,0xd7b596)
