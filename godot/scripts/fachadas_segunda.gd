extends RefCounted
## Plazuela del Toledano, Consuegra / Ugena and the east side of Triunfo.
## All positions are in the town's XZ plane. Face frames look towards +Z.
const JOIN := preload("res://scripts/medianeras.gd").CONSUEGRA_JOIN
const TURN := Vector2(-392.30,-594.19)
const BARN := Vector2(-415.12,-611.92)
const BACK := [Vector2(-426.41,-601.46),Vector2(-431.40,-586.82)]
# The real building line would sit in the asphalt. Follow the in-game kerb,
# taking the depth adjustment out of the street end of each party wall.
const NAVE := [Vector2(301.55,-681.96),Vector2(291.34,-661.62),
	Vector2(326.34,-656.04),Vector2(335.76,-676.42)]
const YARD := Vector2(286.28,-651.11)
const BRICK := "brick_red"
const ZINC := 0xa2a7a5
const IRON := 0x383330

static func _strip(a: Vector2,b: Vector2) -> PackedVector2Array:
	var inset := a.direction_to(b).orthogonal()*0.32
	return PackedVector2Array([a,b,b+inset,a+inset])

static func plans() -> Array:
	return [{"id":"borde_solar","site":"ugena","o":JOIN,"u":Vector2.RIGHT,
		"base":MapData.height(JOIN),"len":1.0,"h":4.05,
		"cleared":PackedVector2Array([JOIN,TURN,BARN,BACK[0],BACK[1]]),
		"rings":[_strip(JOIN,TURN),_strip(TURN,BARN),_strip(BACK[0],BACK[1])],
		"lamps":[[TURN+Vector2(-0.49,-0.65),Vector2(0.91,0.41)]]},
		{"id":"borde_solar","site":"naves","o":NAVE[0],"u":Vector2.RIGHT,
		"base":MapData.height(NAVE[0]),"len":1.0,"h":5.86,
		"cleared":PackedVector2Array([NAVE[0],YARD,Vector2(296.68,-649.43),
			Vector2(298.84,-660.42),NAVE[2],NAVE[3]]),
		"rings":[PackedVector2Array(NAVE),_strip(NAVE[1],YARD)]}]

static func toledano(h) -> void:
	var w: float = h.length
	var door := Rect2(0.42,h.FOOT,1.93,3.04-h.FOOT)
	var garage := Rect2(6.65,h.FOOT,w-7.12,3.04-h.FOOT)
	h.wall(0,w,h.FOOT,3.26,0,0.31,[door,garage],"brick_buff")
	# The original paint interaction is centred on the stone panel.
	h.box(2.57,h.FOOT,0,3.86,3.22-h.FOOT,0.012,"stone")
	for row in 3:
		for col in range(-1,2):
			if row!=1 and col!=0:
				continue
			var x := 4.46+col*0.215
			var y := 2.43+row*0.21
			h.box(x-0.017,y-0.017,0.012,0.215,0.21,0.006,0xd4c0a3)
			h.box(x,y,0.018,0.18,0.175,0.018,0x71433b if row==1 and col==0 else 0x385265)
			h.box(x+0.02,y+0.125,0.036,0.123,0.017,0.005,0xaab3b5)
	h.box(0.42,h.FOOT,-0.28,1.93,3.04-h.FOOT,0.04,0x241e1b)
	for i in 16:
		h.box(0.46+i*0.122,h.FOOT,-0.098,0.034,3.03-h.FOOT,0.045,IRON)
	for y in [0.24,0.81,2.18,2.32,2.95]:
		h.box(0.42,y,-0.085,1.93,0.047,0.054,IRON)
	for x in [0.46,1.33,1.40,2.27]:
		h.box(x,h.FOOT,-0.059,0.046,3.04-h.FOOT,0.041,IRON)
	h.box(1.48,1.03,-0.052,0.056,0.28,0.093,0x9a7848)
	var span := garage.size.x
	h.box(6.65,h.FOOT,-0.21,span,3.04-h.FOOT,0.09,"w"+str(0x89532d))
	for i in 6:
		h.box(6.65,0.18+i*0.492,-0.12,span,0.026,0.018,0x553321)
	for i in 4:
		var x := 6.78+i*(span-0.12)/4
		h.box(x,2.28,-0.119,0.55,0.28,0.028,0x553724)
		h.box(x+0.038,2.315,-0.091,0.474,0.21,0.012,0x3b4141)
		h.box(x+0.055,2.469,-0.079,0.432,0.036,0.006,0x7d8886)
	h._cab(w-0.36,1.06,0.25,0.41)
	h._finca_wire(w,3.196,0.006)
	# Recessed, bricked-up bays either side of the projecting central bay.
	h.box(0,3.26,-0.38,w,0.22,0.84,0xafa08b)
	h.box(0,3.48,-12.1,w,2.94,12.0,"brick_orange")
	for x in [0.0,6.43]:
		var bw: float = 2.57 if x==0.0 else w-x
		h.box(x,3.48,-0.1,bw,0.93,0.21,"brick_orange")
		for edge in [x,x+bw-0.31]:
			h.box(edge,4.41,-0.1,0.31,2.01,0.21,"brick_orange")
		h.box(x,4.4,-0.11,bw,0.065,0.27,0xc0ad91)
	h.box(2.57,3.48,-0.1,3.86,2.94,0.51,"brick_orange")
	h.box(0,6.42,-12.14,w,0.22,12.69,0xb6aea1)
	h.box(0,6.64,-0.03,w,0.51,0.29,BRICK)
	for x in [0.0,w-0.15]:
		h.box(x,6.64,-12.11,0.15,0.5,12.07,BRICK)
	h.box(0,7.15,-0.05,w,0.055,0.34,0xbb9577)
	h.box(0.15,6.64,-12.12,w-0.3,0.087,12.05,ZINC)
	for i in 9:
		h.box(0.6+i*1.1,6.727,-12.12,0.046,0.026,12.05,0x898c8b)

static func _disc(h,x: float,y: float,z: float,radius: float,col: int) -> void:
	var c := Vector3(x,y,z)
	for i in 20:
		var a := Vector2.from_angle(i*TAU/20)*radius
		var b := Vector2.from_angle((i+1)*TAU/20)*radius
		h.tri(c,c+Vector3(a.x,a.y,0),c+Vector3(b.x,b.y,0),col,Vector3.BACK)

static func _gate(h,x: float,w: float,top: float,col: int,wicket := false) -> void:
	h.sheet_door(x,h.FOOT,w,top-h.FOOT,0,col,0.144)
	h.box(x-0.045,top-0.09,-0.175,w+0.09,0.093,0.17,h._dark(col))
	if not wicket:
		return
	var dx := x+0.34
	var y: float = h._ground(dx,0,0.12).y
	var trim: int = h._dark(col,0.5)
	for left in [dx,dx+0.96]:
		h.box(left,y,-0.157,0.048,2.02,0.04,trim)
	for bottom in [y,y+2.02]:
		h.box(dx,bottom,-0.157,1.008,0.042,0.04,trim)
	h.box(dx+0.84,y+0.95,-0.15,0.067,0.22,0.055,trim)
	h.box(dx+0.75,y+1.08,-0.095,0.15,0.027,0.041,0xe3dbbe)

static func ugena(s) -> void:
	var h = s.h
	# The inside of the bend is a single wedge. Two perpendicular
	# pavement strips would leave a hole where the road edges meet.
	h._ugena_floor(PackedVector2Array([JOIN,TURN,Vector2(-391.69,-595),
		Vector2(-386.73,-591.16),Vector2(-395.46,-589.53)]),"solado",0.047)
	h._ugena_floor(h.def.cleared,"grava",0.031)
	var w: float = s._frame(JOIN,TURN)
	var g := Rect2(0.5,h.FOOT,w-1.0,3.54-h.FOOT)
	h.wall(0,w,h.FOOT,3.98,0,0.35,[g],BRICK)
	_gate(h,0.5,g.size.x,3.54,0x305b3e)
	h.box(0.44,3.54,0,w-0.88,0.166,0.043,0xbaaa8d)
	for i in 34:
		h.box(i*w/34,3.77,0,w/34-0.01,0.21,0.023,0xb46743)
	h.box(-0.09,3.98,-0.45,w+0.18,0.087,0.56,0x89462e)
	h._cab(0.085,1.35,0.28,0.43)
	# Fixed traffic mirror on the masonry, separate from the breakable lamp.
	h.box(w-0.27,2.16,0,0.052,0.82,0.16,IRON)
	_disc(h,w-0.24,2.94,0.164,0.355,0xb24627)
	_disc(h,w-0.24,2.94,0.17,0.306,0x829495)
	h._bar(Vector2(w-0.42,3.02),Vector2(w-0.22,3.15),0.18,0.042,0xd4eced)
	var d: float = s._frame(TURN,BARN)
	s._panels(0,d,2.62,BRICK,0x986346,4.7,false)
	h._court_walk(d)
	s._panels(0,s._frame(BACK[0],BACK[1]),2.52,BRICK,0xa06743,4.4,false)

# A shallow folded roof over each bay. Interpolate down the skew plot rather
# than extending a rectangle past the neighbour's wall.
static func _roof(h,a: Vector2,b: Vector2,c: Vector2,d: Vector2,y: float,wide: bool) -> void:
	var left := Vector3(a.x,y,a.y)
	var right := Vector3(b.x,y,b.y)
	var far_left := Vector3(d.x,y,d.y)
	var far_right := Vector3(c.x,y,c.y)
	var peak := (left+right)*0.5+Vector3.UP*0.43
	var end := (far_left+far_right)*0.5+Vector3.UP*0.43
	h.tri(far_left,far_right,end,ZINC,Vector3(d.y-c.y,0,c.x-d.x))
	for side in 2:
		var eave := left if side==0 else right
		var far := far_left if side==0 else far_right
		var normal := (peak-eave).cross(far-eave).normalized()
		if normal.y<0:
			normal = -normal
		h.quad(eave,peak,end,far,0xb7bbb9,normal)
		var bays := 8 if wide else 5
		for i in range(1,bays):
			var t := float(i)/bays
			var x := eave.lerp(peak,t)+Vector3.UP*0.019
			var z := far.lerp(end,t)+Vector3.UP*0.019
			var strip := (peak-eave).normalized()*0.039
			h.quad(x,z,z+strip,x+strip,0x939c9f,normal)
		var bands := [[0.38,0.84,0.79,0.84]] if wide else []
		if wide:
			bands.append([0.11,0.16,0.19,0.51])
		else:
			for u in [0.07,0.21,0.35]:
				bands.append([u,u+0.026,0.13,0.95])
		for uv in bands:
			var start := eave.lerp(far,uv[0])+Vector3.UP*0.041
			var finish := eave.lerp(far,uv[1])+Vector3.UP*0.041
			var high := peak.lerp(end,uv[0])+Vector3.UP*0.041
			var high_end := peak.lerp(end,uv[1])+Vector3.UP*0.041
			h.quad(start.lerp(high,uv[2]),start.lerp(high,uv[3]),
				finish.lerp(high_end,uv[3]),finish.lerp(high_end,uv[2]),0xdeebeb,normal)

static func naves(s) -> void:
	var h = s.h
	var a: Vector2 = NAVE[0]
	var b: Vector2 = NAVE[1]
	var c: Vector2 = NAVE[2]
	var d: Vector2 = NAVE[3]
	var mid := a.lerp(b,0.60)
	var rear := d.lerp(c,0.60)
	var sand := "r"+str(0xdac597)
	var grey := "r"+str(0xb7b2a7)
	var w: float = s._frame(a,mid)
	h._court_walk(w)
	h.wall(0,w,h.FOOT,4.59,0,0.32,[Rect2(w-5.50,h.FOOT,4.58,4.04-h.FOOT)],sand)
	_gate(h,w-5.50,4.58,4.04,0x305440,true)
	h.box(0,4.59,-0.36,w,0.09,0.43,0xa18b69)
	h._finca_meter(1.11)
	h._finca_wire(w,4.37,0.006)
	# Compressor, drain pipe and short projecting wall light.
	h.box(2.51,2.77,0,0.062,1.56,0.066,0x948b76)
	h.box(2.32,2.69,0,0.97,0.68,0.38,0xe2dfd3)
	_disc(h,2.68,3.03,0.389,0.279,0x999b97)
	_disc(h,2.68,3.03,0.397,0.238,0x404645)
	for i in 7:
		h.box(2.47,2.86+i*0.058,0.402,0.42,0.014,0.01,0xabaea8)
	h.box(6.13,3.55,0,0.14,0.38,0.085,IRON)
	h.box(6.16,3.81,0.08,0.08,0.074,0.8,IRON)
	h.box(6.03,3.77,0.78,0.34,0.13,0.56,0x60615a)
	h.box(6.055,3.73,0.8,0.29,0.04,0.51,0xffefcd)
	w = s._frame(mid,b)
	h._court_walk(w)
	h.wall(0,w,h.FOOT,5.81,0,0.34,[Rect2(0.82,h.FOOT,w-1.94,5.01-h.FOOT)],grey)
	_gate(h,0.82,w-1.94,5.01,0x8597a2,true)
	h.box(0.82,3.29,-0.157,w-1.94,0.095,0.053,0x526576)
	h.box(0,5.81,-0.4,w,0.081,0.48,0x86827b)
	h._bar(Vector2(0,4.28),Vector2(0.61,5.45),0.05,0.038,IRON)
	h._bar(Vector2(0.61,5.45),Vector2(4,5.17),0.05,0.038,IRON)
	h._bar(Vector2(4,5.17),Vector2(w,5.49),0.05,0.038,IRON)
	h._finca_meter(w-0.8)
	for axis in [[d,a,4.06],[mid,rear,5.19],[b,c,5.19],[c,rear,5.19],[rear,d,4.06]]:
		w = s._frame(axis[0],axis[1])
		var inset := 0.17 if axis[0]==mid else 0.0
		h.box(inset,h.FOOT,-0.22,w-inset,axis[2]-h.FOOT,0.22,BRICK)
		h.box(inset,axis[2],-0.24,w-inset,0.059,0.29,ZINC)
		if w>25:
			for i in range(1,7):
				h.box(w*i/7-0.13,h.FOOT,0,0.26,axis[2]-h.FOOT,0.09,"brick_orange")
	h._yard_frame(Vector2.ZERO,Vector2.RIGHT)
	_roof(h,a,mid,rear,d,4.11,true)
	_roof(h,mid,b,c,rear,5.24,false)
	# Low enclosed yard between the blue door and the existing street corner.
	w = s._frame(b,YARD)
	h._court_walk(w)
	h.wall(0,w,h.FOOT,2.49,0,0.32,[Rect2(1.16,h.FOOT,1.12,2.13-h.FOOT)],BRICK)
	h.wood_door(1.16,h.FOOT,1.12,2.13-h.FOOT,0,0x754631)
	h.box(-0.02,2.49,-0.37,w+0.04,0.088,0.45,0x995436)
