extends "res://scripts/reencuentro_parking.gd"
## Viñas. The existing two volumes and the wall on the lot line remain
## behind this frontage. Local +X goes west, +Z towards the street.
const EAST := Vector2(-43.08,421.70)
const WEST := Vector2(-68.45,413.40)
const DOOR := 13.42
const EDGE := 2.85
const FOOT := 8.44
const GREEN := 0x254638
const PINE := 0x376051
const RAIL := 0x303c40
const STEEL := 0xa6b1ae
const CREAM := 0xf6efda
const MAROON := 0x462d34
const TERRA := 0xa25239
const SCRIPT := preload("res://assets/fuentes/KaushanScript-Regular.ttf")
const PORCH_AISLE := 0.76
var screens: Array[Node3D] = []
var dentro
var closed := Node3D.new()
var lit := false
var initialized := false
var normal: Vector2
var ramp_base: float
var stair_base: float
var labels: Array[Label3D] = []

func build(world) -> void:
	W = world
	name = "Reencuentro"
	W.add_child(self)
	var axis := EAST.direction_to(WEST)
	normal = Vector2(-axis.y,axis.x)
	_frame(EAST,axis,MapData.height(EAST.lerp(WEST,0.5))+1.19)
	for key in ["bulb","window","garland"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Parts.col(0x46606b if key=="window" else 0xfff4db)
		m.emission_enabled = true
		m.emission = Parts.col(0xffcb8b if key=="window" else 0xffe6bc)
		_mats[key] = m
	_paving()
	_hall()
	_access()
	_porch()
	_commit()
	_garden(0.35,10.96)
	_garden(14.86,26.42)
	_make_gates()
	add_child(closed)
	for i in 15:
		box(DOOR-1.11,0.014+0.155*i,0.397,2.22,0.148,0.039,0x535b58)
	_commit_merged(closed)
	dentro = preload("res://scripts/reencuentro_sala.gd").new()
	dentro.build(W,spot(DOOR,0.55),normal,self)
	service.setup(W.get_parent(),self,dentro)
	service.aisle = PORCH_AISLE
	service.station = DOOR+1.68
	_process(0)

func _process(dt: float) -> void:
	var g = W.get_parent()
	if g==null or g.get("clock")==null:
		return
	var on: bool = golismeo() or (g.weekday!=0 and g.clock>=8.0 and g.clock<23.5)
	var night: bool = on and (g.clock>=19 or g.clock<9)
	_parking_tick(g,on,dt)
	dentro.open = on
	dentro.update_service(dt)
	# Cut away the foliage on the occupied side only, including after closing.
	var p := Vector2.INF
	if g.player!=null and not g.indoors and g.player.p.distance_squared_to(dentro.door_out)<256:
		p = _to_frame(g.player.p)
	var under := p.y>=0 and p.y<2.34
	screens[0].visible = not (under and p.x>0 and p.x<11.36)
	screens[1].visible = not (under and p.x>14.72 and p.x<26.69)
	if initialized and closed.visible!=on and lit==night:
		return
	initialized = true
	closed.visible = not on
	lit = night
	_mats.bulb.emission_energy_multiplier = 1.65 if on else 0.0
	_mats.garland.emission_energy_multiplier = 2.85 if lit else 0.0
	_mats.window.emission_energy_multiplier = 0.39 if lit else (0.03 if on else 0.0)
	for l in labels:
		l.modulate = Parts.col(0xfff8e6 if on else 0xa19692)

func _hall() -> void:
	# Two different roof lines, the sheet-metal gable and tiled veranda.
	box(-0.02,-1.92,-0.08,26.73,6.41,0.214,"white")
	box(0,3.98,-0.52,10.45,0.83,2.75,GREEN)
	tri(Vector3(0,4.81,2.23),Vector3(10.45,4.81,2.23),Vector3(5.225,6.46,2.23),GREEN,Vector3.BACK)
	for i in 47:
		var x := 0.106+i*0.222
		box(x,4.03,2.215,0.044,2.41-absf(x-5.225)*0.314,0.06,PINE)
	for x in [-0.24,10.69]:
		bar(Vector3(x,4.793,-6.91),Vector3(5.225,6.525,-6.91),18.6,0.17,PINE)
		bar(Vector3(x,4.798,2.503),Vector3(5.225,6.53,2.503),0.192,0.211,STEEL)
		box(clampf(x,0,10.32),4.09,-16.06,0.13,0.68,18.243,GREEN)
	box(10.243,3.72,-0.23,16.667,0.49,3.172,"white")
	roof([Vector3(10.17,4.25,3.18),Vector3(27.08,4.25,3.18),Vector3(27.08,6.16,-4.88),Vector3(10.17,6.16,-4.88)])
	box(10.22,4.122,3.02,16.83,0.107,0.147,0x754133)
	for i in 89:
		var x := 10.245+i*0.19
		bar(Vector3(x,4.259,3.217),Vector3(x,4.54,2.035),0.11,0.097,TERRA if i%3 else 0xbe6946)
	for x in [0.23,5.16,10.31,15.08,20.72,26.317]:
		box(x-0.085,-0.03,2.022,0.17,4.05 if x<10.4 else 3.78,0.17,RAIL)
		box(x-0.136,0.03,1.975,0.272,0.47,0.264,"granite")
		solid(Vector3(x,1.75,2.107),Vector3(0.272,3.54,0.264))
	# Glass panels on either side of the double doors.
	for x in [0.53,3.59,6.65,15.68,18.33,20.98,23.63]:
		box(x,0.567,0.132,2.44,1.86,0.082,RAIL)
		for j in 3:
			box(x+0.056+0.79*j,0.632,0.202,0.743,1.71,0.045,"window")
			box(x+0.065+0.79*j,0.654,0.24,0.725,0.67,0.024,CREAM)
		box(x-0.06,0.51,0.119,2.56,0.073,0.212,"granite")
	box(DOOR-1.23,0,0.114,2.46,2.465,0.143,RAIL)
	for s in [-1,1]:
		var cx: float = DOOR+0.566*s
		box(cx-0.527,0.104,0.246,1.054,2.235,0.045,"window")
		box(cx-0.506,0.164,0.282,1.012,0.118,0.025,STEEL)
		box(DOOR+0.133*s-0.023,0.828,0.292,0.046,0.642,0.072,STEEL)
		_planter(10.64 if s<0 else 15.57,1.82)
	box(DOOR-1.62,2.61,0.13,3.24,0.961,0.14,MAROON)
	labels.append(_sign("R E S T A U R A N T E",Vector3(DOOR,3.345,0.291),50,CREAM,0.0031))
	labels.append(_sign("EL REENCUENTRO",Vector3(DOOR,3.053,0.297),64,CREAM,0.0044))
	for x in [DOOR-0.62,DOOR+0.19]:
		box(x,2.763,0.272,0.43,0.021,0.02,CREAM)
	ball(Vector3(DOOR,2.77,0.28),0.077,CREAM,1,8,4)
	box(0.89,3.571,2.264,8.67,1.194,0.129,MAROON)
	labels.append(_sign("El Reencuentro",Vector3(5.225,4.169,2.424),112,CREAM,0.009,false,SCRIPT))
	for x in [2.78,7.27,13.42,17.74,23.11]:
		drum(Vector3(x,3.938 if x<10 else 3.68,1.39),0.151,0.164,0.059,"bulb",10)

func _planter(x: float,z: float) -> void:
	drum(Vector3(x,0.014,z),0.196,0.261,0.49,RAIL,9)
	drum(Vector3(x,0.465,z),0.277,0.273,0.065,IRON,9)
	for i in 9:
		var dir := Vector3(cos(i*2.4),0,sin(i*2.4))
		var p := Vector3(x,0.49,z)
		var leaf := p+dir*(0.16+0.053*(i%3))+Vector3.UP*(0.43+0.135*(i%4))
		bar(p,leaf,0.056,0.034,PINE)
		ball(leaf,0.108,[0x658449,0x558353,0x749746][i%3],1.86,7,4)
	solid(Vector3(x,0.4,z),Vector3(0.54,0.8,0.54))

func _rect(left: float,right: float,start: float,end: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left,start),Vector2(right,start),Vector2(right,end),Vector2(left,end)])

func _access() -> void:
	box(0.221,-1.847,0.047,26.243,1.847,EDGE-0.047,"acera")
	MapData.decks.append(_poly_deck(_rect(0.221,26.464,0.047,EDGE+0.004),level))
	const LEFT := 11.06
	const MID := 12.43
	const RIGHT := 14.76
	const LAST := EDGE+7*0.369
	ramp_base = ground(11.745,FOOT)+0.053
	stair_base = ground(13.595,LAST)+0.049
	for i in 7:
		var z := EDGE+i*0.369
		var y := (i+1)*stair_base/8.0
		box(MID+0.015,-1.85+0.015*i,z,RIGHT-MID-0.03,1.85-0.015*i+y,0.369,"granite")
		box(MID+0.006,y-0.036,z+0.343,RIGHT-MID-0.012,0.047,0.047,CREAM)
	quad(Vector3(RIGHT,0,EDGE),Vector3(RIGHT,stair_base,LAST),Vector3(RIGHT,-1.78,LAST),Vector3(RIGHT,-1.78,EDGE),"white",Vector3.RIGHT)
	var stairs := _poly_deck(_rect(MID,RIGHT,EDGE,LAST),level+stair_base*0.5)
	stairs.grad = normal*stair_base/(LAST-EDGE)
	MapData.decks.append(stairs)
	var slope := _poly_deck(_rect(LEFT,MID,EDGE,FOOT),level+ramp_base*0.5)
	slope.grad = normal*ramp_base/(FOOT-EDGE)
	MapData.decks.append(slope)
	quad(Vector3(LEFT,0,EDGE),Vector3(MID,0,EDGE),Vector3(MID,ramp_base,FOOT),Vector3(LEFT,ramp_base,FOOT),"granite",Vector3.UP)
	for x in [LEFT,MID,RIGHT]:
		var end := LAST if x==RIGHT else FOOT
		var bottom := stair_base if x==RIGHT else ramp_base
		var n := 3 if x==RIGHT else 5
		if x!=RIGHT:
			quad(Vector3(x,0,EDGE),Vector3(x,bottom,end),Vector3(x,-1.82,end),Vector3(x,-1.82,EDGE),"white",Vector3.RIGHT if x!=LEFT else Vector3.LEFT)
		else:
			bar(Vector3(x,0.01,EDGE),Vector3(x,bottom+0.01,end),0.125,0.12,"granite")
		for j in n+1:
			var u := float(j)/n
			drum(Vector3(x,lerpf(0,bottom,u)-0.02,lerpf(EDGE,end,u)),0.034,0.034,1.031,RAIL,7)
		for j in 4:
			var y := 0.271+0.247*j
			var w := 0.063 if j==3 else 0.026
			bar(Vector3(x,y,EDGE),Vector3(x,y+bottom,end),w,w,STEEL if j==3 else RAIL)
		solid(Vector3(x,0.1,(end+EDGE)*0.5),Vector3(0.065,2.91,end-EDGE))

func terrace_pairs(_wet: bool) -> Array:
	return [1,3,2]

func terrace_count(amount: int,weekend: bool,rush: bool,wet: bool) -> int:
	# The whole porch is covered. On wet days prefer the dining room.
	var limit := 4 if Settings.lean() or wet else 6
	if rush:
		return mini(limit,6 if weekend else 4)
	return mini(limit,maxi(1,amount-2))

func _porch() -> void:
	# Two bays on either side of the ramp. Sit towards the opposite
	# chair, leaving a continuous lane along the windows for service.
	solid(Vector3(13.34,1.6,0.117),Vector3(26.6,3.8,0.23))
	for x in [7.73,17.92,2.69,23.53]:
		_dining_table(x,1.77,false)
		box(x-0.123,0.856,1.334,0.246,0.009,0.872,GREEN)
		drum(Vector3(x,0.866,1.533),0.052,0.043,0.11,CREAM,8)
		for j in 3:
			ball(Vector3(x+(j-1)*0.041,1.006,1.534),0.047,PINE,1.25,7,4)
	for x in [0.35,26.42]:
		solid(Vector3(x,0.53,1.274),Vector3(0.09,1.2,2.21))
		for y in [0.42,0.77,1.048]:
			box(x-0.027,y,0.19,0.054,0.047,2.18,RAIL)
		for z in [0.31,1.33,2.28]:
			box(x-0.032,0,z,0.064,1.09,0.064,RAIL)

func _garden(a: float,b: float) -> void:
	var width := b-a
	var mid := (a+b)*0.5
	box(a,-1.94,2.342,width,2.018,0.72,"wood")
	box(a-0.03,0.079,2.31,width+0.06,0.093,0.78,"granite")
	solid(Vector3(mid,-0.73,2.70),Vector3(width,2.22,0.76))
	_commit()
	var screen := Node3D.new()
	add_child(screen)
	screens.append(screen)
	# Canopies above the parking bays.
	bar(Vector3(mid,1.47,2.47),Vector3(mid,1.243,5.24),width,0.107,GREEN)
	box(a-0.032,1.136,5.201,width+0.064,0.141,0.112,PINE)
	for j in 34:
		var x := a+width*(j+0.5)/34
		bar(Vector3(x,1.526,2.51),Vector3(x,1.311,5.29),0.056,0.056,PINE)
	for j in 5:
		var x := a+0.13+(width-0.26)*j/4.0
		box(x-0.049,-1.776,3.152,0.098,3.18,0.105,RAIL)
		bar(Vector3(x,0.53,3.19),Vector3(x,1.219,4.618),0.068,0.082,RAIL)
		solid(Vector3(x,0.04,3.192),Vector3(0.134,3.04,0.14))
	for i in 7:
		var x := a+0.46+(width-0.92)*i/6
		var y := 2.05+0.12*((i*5+int(a))%4)
		if a>1 and i>0:
			y += 0.26
		if i==0 and a>1:
			x += 0.62
		if i==6 and a<1:
			x -= 0.24
		var p := Vector3(x,0.17,2.65)
		drum(p,0.112,0.081,1.985,0x705038,8)
		for j in 4:
			var d := Vector3(cos(j*2.3+i),0,sin(j*2.3+i))
			var c := Vector3(x,y,2.536)+d*0.362+Vector3.UP*(j-1.5)*0.324
			bar(p+Vector3.UP*1.262,c,0.082,0.082,0x6a4830)
			ball(c,0.656,[0x315539,0x496a3c,0x577942,0x648849][j],1.138,8,5)
		if (i==6 and a<1) or (i==0 and a>1):
			for j in 32:
				var p1 := p+Vector3(0.132*cos(j*0.806),j*0.064,0.132*sin(j*0.806))
				var p2 := p+Vector3(0.132*cos((j+1)*0.806),(j+1)*0.064,0.132*sin((j+1)*0.806))
				bar(p1,p2,0.028,0.028,"garland")
	_commit_merged(screen)
