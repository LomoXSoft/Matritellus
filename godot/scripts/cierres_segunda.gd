extends RefCounted
## Private yards. Each outline runs along the street first, then joins
## the neighbouring buildings at the back. Keep the existing sheds.
const ILUSION := [Vector2(-43.41,-629.75),Vector2(-24.39,-622.54),
	Vector2(-21.26,-635.95),Vector2(-41.27,-640.20)]
const SOCORRO := [Vector2(-88.24,-576.23),preload("res://scripts/medianeras.gd").SOCORRO_JOIN,
	Vector2(-74.72,-582.51),Vector2(-68.69,-580.53),Vector2(-65.05,-588.48),
	Vector2(-76.54,-592.44),Vector2(-79.78,-583.07),
	Vector2(-86.53,-585.39)]
const SOLEDAD := [Vector2(557.08,146.19),Vector2(562.71,129.80),Vector2(561.15,127.90),
	Vector2(559.55,132.11),Vector2(550.80,128.60),Vector2(545.78,142.40)]
const CIPRESES := [Vector2(-308.01,-439.2),Vector2(-322.36,-445.9),Vector2(-324.58,-441.75),
	Vector2(-331.39,-429.06),Vector2(-326.26,-426.58),Vector2(-318.1,-419.24),
	Vector2(-313.77,-427.8)]
const BUEN_SUCESO := [Vector2(241.1,-230.65),Vector2(260.17,-239.28),Vector2(262.26,-249.93),
	Vector2(259.45,-250.91),Vector2(251.97,-253.53),Vector2(249.92,-254.24),
	Vector2(249.42,-245.69),Vector2(242.05,-247.55)]
# Rear of the two adjoining houses. This is a private dead end, just before Pastora.
const ALTO := [Vector2(-3.41,-435.12),Vector2(.01,-441.18),Vector2(-2.66,-442.88),
	Vector2(-3.1,-442.45),Vector2(-7.98,-444.64),Vector2(-10.47,-439.67)]
const Cine := preload("res://scripts/cine_amarguillo.gd")
const SITES := {"ilusion":ILUSION,"socorro":SOCORRO,"soledad":SOLEDAD,
	"cipreses_5a":CIPRESES,"buen_suceso":BUEN_SUCESO,"amarguillo":Cine.SITE,"alto_patio":ALTO}

static func plans() -> Array:
	var result := []
	for site in SITES:
		var poly := PackedVector2Array(SITES[site])
		result.append({"id":"borde_solar","site":site,"o":poly[0],"u":Vector2.RIGHT,
			"base":MapData.height(poly[0]),"len":poly[0].distance_to(poly[1]),"h":3.0,
			"cleared":poly,"rings":[poly]})
	return result

static func build(s) -> void:
	var h = s.h
	# On Ilusión an old pavement triangle extends in from the bar.
	h._ugena_floor(h.def.cleared,"grava",0.053 if h.def.site=="ilusion" else 0.033)
	match h.def.site:
		"ilusion": _ilusion(s)
		"socorro": _socorro(s)
		"soledad": _soledad(s)
		"cipreses_5a": _cipreses(s)
		"buen_suceso": _buen_suceso(s)
		"amarguillo": Cine.build(s)
		"alto_patio": _alto(s)

static func _alto(s) -> void:
	var h = s.h
	var w: float = s._frame(ALTO[0],ALTO[1])
	h._court_walk(w)
	h._arroyo_wall(0,w,2.48,"brick_red",true)
	var x := w-1.61
	var y: float = s._y(x+.58,.038)
	# Faded timber door with a sand-coloured steel frame.
	h.box(x,y-.12,.002,1.16,2.34,.046,0x966d50)
	for i in 8:
		h.box(x+.039+.136*i,y,.047,.128,2.16,.025,0xd4bf9e if i%3 else 0xc3aa86)
	for dx in [.035,.551,1.079]:
		h.box(x+dx,y-.04,.071,.047,2.23,.019,0x997857)
	for dy in [.17,.96,2.08]:
		h.box(x+.036,y+dy,.072,1.09,.062,.032,0x996c49)
	h.box(x+.62,y+1.04,.082,.08,.105,.038,0x433830)
	# Enamel sale board, without a phone number or address.
	h.box(3.21,1.88,.006,.94,.46,.035,0x363b3e)
	h.box(3.24,1.92,.041,.88,.17,.009,0xeee7d9)
	for i in 2:
		h.box(3.31,2.15+i*.073,.041,.74,.032,.009,0xeee7d9)

# Folded sheet below an open grille. The frame and smaller wicket are
# visual details of a locked gate, with no hinge or breakable prop.
static func _gate(h,x: float,w: float,top: float,bars: float,col: int,blue: bool) -> void:
	var dark: int = h._dark(col,0.32)
	var sill: float = h._ground(x+w*0.5,0,0.0).y
	var rail := top-bars
	h.box(x,h.FOOT,-0.17,w,rail-h.FOOT,0.076,col)
	var n := ceili(w/0.145)
	for i in range(1,n):
		var dx := x+i*w/n
		h.box(dx-0.012,h.FOOT,-0.094,0.024,rail-h.FOOT,0.022,dark)
		h.box(dx-0.014,rail,-0.14,0.028,bars,0.034,dark)
	for dx in [x-0.082,x+w-0.086]:
		h.box(dx,h.FOOT,-0.225,0.168,top+0.062-h.FOOT,0.248,col)
	for y in [rail-0.047,top-0.11]:
		h.box(x,y,-0.19,w,0.111,0.15,dark)
	h.box(x+0.045,top-0.085,-0.04,w-0.09,0.076,0.022,col)
	if blue:
		for dx in [x+0.53,x+1.50]:
			h.box(dx,sill+0.08,-0.072,0.027,1.96,0.021,dark)
		h.box(x+0.53,sill+2.04,-0.072,0.997,0.032,0.021,dark)
	else:
		h.box(x+w/2-0.025,h.FOOT,-0.074,0.05,top-h.FOOT,0.036,dark)
		for y in [sill+0.29,sill+1.76]:
			for dx in [x+0.074,x+w-0.254]:
				h.box(dx,y,-0.076,0.18,0.05,0.034,dark)
	var handle := x+(1.41 if blue else w/2-0.11)
	h.box(handle,sill+0.98,-0.072,0.05,0.19,0.048,0x35312d)
	h.box(handle-0.106,sill+1.103,-0.024,0.14,0.026,0.034,0xb6b8ae)

static func _ilusion(s) -> void:
	var h = s.h
	var w: float = s._frame(ILUSION[0],ILUSION[1])
	var gate := w-9.08
	var end := w-4.39
	var y: float = s._y(gate,2.7)
	h._arroyo_wall(0,gate,2.69,"render",true)
	h.box(end,h.FOOT,-0.32,w-end,y+0.51-h.FOOT,0.32,"render")
	h.box(end-0.03,y+0.51,-0.36,w-end+0.06,0.082,0.464,0xaa6649)
	h._cab(w-1.6,s._y(w-1.6,0.51),0.36,0.40)
	_gate(h,gate,end-gate,y+0.88,1.01,0x375983,true)
	# Checkerboard pavement, interrupted only at the vehicle entrance.
	h._checker_material()
	for span in [[0,gate-0.08],[gate-0.08,end+0.09],[end+0.09,w]]:
		var n := ceili((span[1]-span[0])/1.2)
		for i in n:
			var a := lerpf(span[0],span[1],float(i)/n)
			var b := lerpf(span[0],span[1],float(i+1)/n)
			var da := MapData.road_edge_dist(ILUSION[0].lerp(ILUSION[1],a/w))
			var db := MapData.road_edge_dist(ILUSION[0].lerp(ILUSION[1],b/w))
			h.quad(h._ground(a,-0.17,0.055),h._ground(b,-0.17,0.055),
				h._ground(b,db,0.055),h._ground(a,da,0.055),
				0xa39a8b if span[0]==gate-0.08 else "suenos_check",Vector3.UP)

static func _socorro(s) -> void:
	var h = s.h
	# Return along the empty lot to meet the end wall of the high shed.
	var d: float = s._frame(SOCORRO[-1],SOCORRO[0])
	h._arroyo_wall(0,d,2.49,"render",true)
	var w: float = s._frame(SOCORRO[0],SOCORRO[1])
	var gate := w-3.52
	h._court_walk(w)
	h._arroyo_wall(0,gate,2.55,"render",true)
	var y: float = s._y(gate,0.0)
	h.box(gate-0.38,h.FOOT,-0.38,0.37,y+2.99-h.FOOT,0.43,"r"+str(0xf1d34d))
	h.box(gate-0.39,h.FOOT,0.05,0.38,y+0.59-h.FOOT,0.021,0xb46636)
	h.box(gate-0.42,y+2.99,-0.42,0.46,0.066,0.516,0xc0ad85)
	h.box(w-0.32,h.FOOT,-0.41,0.33,y+3.26-h.FOOT,0.43,"r"+str(0xc49365))
	_gate(h,gate,w-gate-0.32,y+2.94,0.43,0x494941,false)
	# Peaked ironwork above the two windows of the ochre house.
	var front: float = s._frame(SOCORRO[1],Vector2(-68.37,-570.15))
	for frac in [0.225,0.78]:
		var centre: float = front*frac
		for i in range(-5,6):
			var x := centre+i*0.163
			h.box(x-0.019,0.85,0.072,0.038,1.98-absf(i)*0.089,0.043,0x2d2521)
		for bottom in [0.91,2.24]:
			h.box(centre-0.88,bottom,0.058,1.76,0.042,0.072,0x352c24)

static func _soledad(s) -> void:
	var h = s.h
	var w: float = s._frame(SOLEDAD[0],SOLEDAD[1])
	var ochre := "r"+str(0xc7a779)
	var y: float = s._y(w,2.84)
	h._court_walk(w)
	h.box(0,h.FOOT,-0.32,w,y-h.FOOT,0.32,ochre)
	h.box(0,h.FOOT,0,w,s._y(w,0.31)-h.FOOT,0.022,"r"+str(0xa08263))
	h._cc_eave(w,y,0xa36945)
	h._finca_wire(w,2.42,-0.009)
	h._cab(5.6,s._y(5.6,1.92),0.28,0.32)
	# A bricked reveal on the short diagonal. The return is the original
	# tagged wall along Vázquez de Mella. Leave its face and graffiti intact.
	var d: float = s._frame(SOLEDAD[1],SOLEDAD[2])
	var threshold: float = s._y(d/2,0.18)
	var door := Rect2(d/2-0.47,threshold,0.94,1.97)
	h.wall(0,d,h.FOOT,y,0,0.34,[door],ochre)
	for dx in [door.position.x-0.27,door.end.x]:
		h.box(dx,h.FOOT,0,0.27,door.end.y-h.FOOT,0.054,"brick_tostado")
	h.box(door.position.x-0.29,door.end.y,-0.02,1.52,0.18,0.12,"brick_tostado")
	h.box(door.position.x,threshold,-0.22,0.94,1.97,0.076,"w"+str(0x5b3524))
	for i in range(1,8):
		h.box(door.position.x+0.1175*i,threshold,-0.144,0.014,1.97,0.016,0x3e241e)
	h.box(d/2+0.29,threshold+0.93,-0.14,0.064,0.14,0.058,0x997946)
	h.box(door.position.x,h.FOOT,-0.26,0.94,threshold-h.FOOT,0.34,"stone")
	h._cc_eave(d,y,0x956143)
	h._ugena_floor(PackedVector2Array([SOLEDAD[1],SOLEDAD[2],Vector2(561.35,127.54),
		Vector2(563.06,128.31),Vector2(563.75,129.98),Vector2(562.88,132.21)]),"solado",0.052)
	# Follow the party line behind the trees up to the existing roof.
	var back: float = s._frame(SOLEDAD[-2],SOLEDAD[-1])
	h._arroyo_wall(0,back,2.13,ochre,true)
	for plant in [[Vector2(556.24,135.91),1.16,0x548338],[Vector2(553.36,139.19),0.91,0x64933c]]:
		h._round_tree_bed(plant[0])
		h._corral_tree(plant[0],plant[1],plant[2])

# Cipreses 5-A. A lean-to against no. 3, then the open-topped grey
# gate. The small brick garage to its right belongs to a separate plot.
static func _cipreses(s) -> void:
	var h = s.h
	var w: float = s._frame(CIPRESES[0],CIPRESES[1])
	var stucco := "r"+str(0xb7aa94)
	var split := 9.99
	var gate := 6.29
	var y: float = s._y(gate,3.04)
	h._court_walk(w)
	h.box(0,h.FOOT,-0.28,gate,y-h.FOOT,0.28,stucco)
	h.box(gate-0.8,y,-0.28,0.8,0.15,0.28,stucco)
	h._arroyo_wear(0,gate,0.27,0.012,0x948469,19)
	h._tile_plane(PackedVector3Array([Vector3(0,y,0.14),Vector3(5.62,y,0.14),
		Vector3(5.95,y+0.44,-7.95),Vector3(0.32,y+0.44,-7.95)]),false,"uralita")
	for i in 23:
		h.box(i*0.244,y-0.035,-0.22,0.124,0.095,0.373,0x766f64)
	for x in [0.42,5.75]:
		h.box(x,h.FOOT,-7.87,0.13,y+0.44-h.FOOT,0.13,0x564f47)
	h.box(0.33,y+0.28,-7.87,5.6,0.16,0.13,0x564f47)
	var top: float = s._y(8.0,2.79)
	h._finca_door(gate,split-gate,top,0x747673,true,false,true)
	for i in 18:
		h.box(gate+0.07+i*0.207,top,-0.18,0.029,0.154,0.029,0x484744)
	_mailbox(h,gate-0.32,s._y(gate,1.31))
	h._cab(1.48,s._y(1.48,0.21),0.34,0.24)
	var cap: float = s._y(split,3.06)
	h.box(split,h.FOOT,-0.38,0.24,cap-h.FOOT,0.41,stucco)
	var door := split+0.57
	var lintel: float = s._y(door,2.43)
	h.wall(split+0.24,w,h.FOOT,cap,0,0.29,[Rect2(door,h.FOOT,2.47,lintel-h.FOOT)],"brick_salmon")
	h._finca_door(door,2.47,lintel,0xcac0a6,true)
	for span in [[split+0.24,door],[door+2.47,w]]:
		h.box(span[0],h.FOOT,0,span[1]-span[0],s._y(door,0.54)-h.FOOT,0.039,"stone")
	h._finca_meter(w-1.60)
	h._tile_plane(PackedVector3Array([Vector3(split,cap,0.12),Vector3(w,cap,0.12),
		Vector3(w,cap+0.24,-4.7),Vector3(split,cap+0.24,-4.7)]),false,"uralita")
	h.box(split,h.FOOT,-4.7,w-split,cap+0.24-h.FOOT,0.23,"brick_salmon")
	h.box(split,h.FOOT,-4.7,0.24,cap-h.FOOT,4.35,"brick_salmon")
	h.tri(Vector3(split,cap,0),Vector3(split,cap,-4.7),Vector3(split,cap+0.24,-4.7),
		"brick_salmon",Vector3.LEFT)
	h.box(w-1.42,cap-0.66,0,0.18,0.29,0.125,0x64615a)
	h.box(w-1.36,cap-0.37,0.029,0.045,0.79,0.053,0x4c4943)
	h._bar(Vector2(w-1.34,cap-0.5),Vector2(w,cap-0.28),0.065,0.027,0x383430)
	# Partition along the old boundary, then the returns to the rear houses.
	var boundary: Vector2 = CIPRESES[0].lerp(CIPRESES[1],split/w)
	var garage_back := boundary.lerp(CIPRESES[4],4.59/boundary.distance_to(CIPRESES[4]))
	for pair in [[garage_back,CIPRESES[4]],
			[CIPRESES[2],CIPRESES[3]],[CIPRESES[4],CIPRESES[5]],[CIPRESES[5],CIPRESES[6]]]:
		var d: float = s._frame(pair[0],pair[1])
		s._panels(0,d,2.18,stucco,0x877668,4.5,false)
	h._corral_tree(Vector2(-327.31,-431.73),1.03,0x42723a)

static func _mailbox(h,x: float,y: float) -> void:
	h.box(x-0.151,y,0,0.302,0.351,0.135,0x292524)
	h.box(x-0.09,y+0.192,0.135,0.18,0.036,0.009,0xb5b0a7)
	h.box(x-0.1,y+0.103,0.135,0.031,0.032,0.017,0xbaa078)
	for side in [-1,1]:
		h._bar(Vector2(x,y+0.421),Vector2(x+0.207*side,y+0.345),0.084,0.042,0x211e1d)
	y += 1.24
	h.box(x-0.119,y,0,0.238,0.158,0.025,0xe7e6d9)
	h.box(x-0.11,y+0.008,0.025,0.22,0.142,0.008,0x3e524e)
	# Enamel 5-A plate in the same static mesh.
	for line in [[-8,3,-8,8],[-8,8,-3,8],[-8,3,-3,3],[-3,3,-3,-2],[-3,-2,-8,-2],
			[-1,3,1,3],[3,-2,5,8],[5,8,7,-2],[4,2,6,2]]:
		var p := Vector2(x,y+0.044)
		h._bar(p+Vector2(line[0],line[1])*0.012,p+Vector2(line[2],line[3])*0.012,0.039,0.011,0xffffff)

# Buen Suceso. The little door in the blocks is separate from the
# sheet-metal wicket in the next plot. Both face the same pavement.
static func _buen_suceso(s) -> void:
	var h = s.h
	var w: float = s._frame(BUEN_SUCESO[0],BUEN_SUCESO[1])
	h._court_walk(w)
	var split := 8.38
	var top: float = s._y(2.2,2.47)
	var lintel: float = s._y(2.2,2.06)
	h._val_blocks(true)
	for span in [[0,1.81,h.FOOT],[1.81,2.73,lintel],[2.73,split,h.FOOT]]:
		var a: float = span[0]
		var b: float = span[1]
		var f: float = span[2]
		h.box(a,f,-0.26,b-a,top-f,0.25,0xaaa79c)
		h.quad(Vector3(a,f,0),Vector3(b,f,0),Vector3(b,top,0),Vector3(a,top,0),
			"grey_blocks",Vector3.BACK,[Vector2(a,top-f),Vector2(b,top-f),Vector2(b,0),Vector2(a,0)].map(func(p):return p/1.76))
	h.box(0,top,-0.30,split,0.055,0.35,0x9b6248)
	h.box(1.81,h.FOOT,-0.15,0.92,lintel-h.FOOT,0.063,0x918b82)
	h.box(1.69,lintel-0.029,-0.25,1.18,0.042,0.27,0x864939)
	h.box(2.57,lintel-1.06,-0.09,0.124,0.033,0.056,0x494945)
	var d: float = s._frame(BUEN_SUCESO[0].lerp(BUEN_SUCESO[1],split/w),BUEN_SUCESO[1])
	var cap: float = s._y(2.1,3.07)
	var gate: float = s._y(2.1,2.81)
	h.wall(0,d,h.FOOT,cap,0,0.32,[Rect2(0.88,h.FOOT,2.86,gate-h.FOOT)],"render")
	h._finca_door(0.88,2.86,gate,0xbcbeb3,true,false,true)
	h._cc_eave(d,cap,0xac6747)
	# Small faded notice screwed to the left leaf.
	h.box(1.47,gate-0.54,-0.109,0.42,0.28,0.035,0xeee9d9)
	h.box(1.49,gate-0.36,-0.074,0.38,0.08,0.009,0x47474a)
	for i in 2:
		h.box(1.52,gate-0.49+i*0.05,-0.074,0.29,0.016,0.009,0x928e84)
	h._arroyo_wear(0,0.88,0.41,0.018,0xa79a88,34)
	h._arroyo_wear(3.74,d-3.74,0.55,0.018,"r"+str(0xb8a897),38)
	h._tile_plane(PackedVector3Array([Vector3(0,cap,-0.31),Vector3(3.98,cap,-0.31),
		Vector3(4.62,cap+0.31,-5.24),Vector3(1.98,cap+0.31,-5.24)]),false,"uralita")
	var divider: float = s._frame(Vector2(248.74,-234.10),BUEN_SUCESO[6])
	s._panels(0,divider,2.04,"render",0xb5a089,4.0,false)
	s._shed(Vector2(249.61,-248.96),Vector2(261.38,-245.44),4.57,2.55,"render")
	h._corral_tree(Vector2(253.68,-242.64),0.86,0x61843f)
