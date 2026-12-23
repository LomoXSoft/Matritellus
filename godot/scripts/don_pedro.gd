extends "res://scripts/obra.gd"
## Calle de Don Pedro de Castilla. The two farm roads keep their original
## routing and surface tags. Only their mouths carry over the urban asphalt.
const O := Vector2(-766.8,-31.3)
const FORK := Vector2(-733.6,-13.5)
const INK := 0xe9e5d9
const EDGE := 0xb9afa1
const BAYS := [[10.8,4.24,"panda",0xf4f4f0],[17.75,4.24,"z15",0xc9ced3],[24.58,4.24,"panda",0x26262b]]
const LANE_Y := -0.008
const BAY_Y := -0.021
var H
var next_bay := 0
var cooldown := 0.0

# Longitudinal and transverse distances along the three different axes.
static func street(x: float,z: float) -> Vector2:
	var u := O.direction_to(FORK)
	return O+u*x-u.orthogonal()*z

static func angeles(x: float,z: float) -> Vector2:
	var u := O.direction_to(Vector2(-738.8,-68.5))
	return O+u*x-u.orthogonal()*z

static func south(x: float,z: float) -> Vector2:
	var u := FORK.direction_to(Vector2(-770,164.8))
	return FORK+u*x+u.orthogonal()*z

static func plan() -> Dictionary:
	var north := (angeles(1,0)-O).normalized()
	var branch := (south(1,0)-FORK).normalized()
	var lamps := [[street(15.6,-3.39),street(0,1)-O],[street(45.65,-3.42),street(0,1)-O],
		[angeles(7.59,4.11),north.orthogonal()]]
	var signs := [[angeles(6.6,-4.47),north,"yield"],[angeles(10.12,3.62),-north,"thirty"],
		[south(6.52,5.76),branch,"stop"]]
	return {"id":"don_pedro","o":O,"u":Vector2.RIGHT,"base":MapData.height(O),
		"len":77.0,"h":3.0,"lamps":lamps,"signs":signs,
		"cleared":PackedVector2Array([street(-26,-3),street(-9,-5),angeles(14,-6),angeles(16,4.2),
			street(8,-5.7),street(67,-5.3),street(67,4.2),street(48,5.6),south(12,4),
			south(34,3),south(34,-3),south(13,-4),street(27,7),street(-5,6),street(-26,3)])}

func draw(host) -> void:
	H = host
	W = H.W
	name = "DonPedro"
	H.add_child(self)
	for spec in [["dp_road",0x77727a,"asphalt",3.0],["dp_bay",0x918a87,"asphalt",3.0],
			["dp_tiles",0xefe9dc,"damero_r",1.77],["dp_verge",0xb49978,"tierra",2.32],
			["dp_cut",0xbc8b7b,"pavement",1.33]]:
		H._mats[spec[0]] = H.W._tmat(spec[1],spec[2],spec[3])
		H._tools[spec[0]] = H.Acc.new()
	_main()
	_junction()
	_corner()
	H._xf = Transform3D.IDENTITY
	_commit()

func _lay(points: Array,key,lift: float) -> void:
	H._ugena_floor(PackedVector2Array(points),key,lift)

func _road_panel(origin: Vector2,u: Vector2,v: Vector2,w: float,d: float,key,lift: float) -> void:
	_lay([origin,origin+u*w,origin+u*w+v*d,origin+v*d],key,lift)

func _stripe(a: Vector2,b: Vector2,width: float,key := INK,lift := 0.024) -> void:
	var u := a.direction_to(b)
	var v := u.orthogonal()
	_road_panel(a-v*width*0.5,u,v,a.distance_to(b),width,key,lift)

func _main() -> void:
	var u := O.direction_to(FORK)
	var v := -u.orthogonal()
	# Flare out from the 4 m ribbon. Leave the existing junction at the
	# far end and its markings untouched.
	_lay([street(-22,-1.98),street(-8,-2.36),street(0,-3.17),street(60,-3.17),
		street(69,-2),street(69,2),street(60,3.07),street(0,3.07),street(-9,2.38),
		street(-22,1.98)],"dp_road",0.007)
	for i in [3,11,19,27,35,43,51,59]:
		_stripe(street(i,0),street(i+2.35,0),0.094)
	# Existing garage thresholds, not the rectangular bounds of the lot.
	_lay([street(6.73,-5.81),street(13.41,-5.06),street(47.65,-5.22),street(66.94,-5.29),
		street(66.94,-2.46),street(60,-3.17),street(7.46,-3.17)],"dp_tiles",0.052)
	_stripe(street(7.46,-3.2),street(60,-3.2),0.16,EDGE,0.055)
	_stripe(street(60,-3.2),street(66.94,-2.47),0.16,EDGE,0.055)
	# Three cars in line on the field side, without a kerb across either exit.
	_lay([street(-19,1.98),street(-9,2.22),street(0,3.01),street(30,3.01),street(28.3,5.56),
		street(5.5,5.56),street(-2,3.68),street(-11,2.8),street(-19,2.25)],"dp_bay",BAY_Y)
	var edge := [street(-10,2.94),street(-2,3.68),street(5.5,5.56),street(28.3,5.56),
		street(31.3,5.94),street(34.15,7.08),south(10,-2.91),south(15,-2.31)]
	var outer := [street(-10,3.35),street(-2,4.16),street(5.5,6.32),street(28.3,6.3),
		street(31.3,6.68),street(34,7.79),south(10,-3.62),south(15,-2.95)]
	for i in edge.size()-1:
		_lay([edge[i],edge[i+1],outer[i+1],outer[i]],"dp_verge",-0.014)
		_stripe(edge[i],edge[i+1],0.17,EDGE,0.028)
	for x in [9.4,26.8,51.25]:
		_road_panel(street(x,-3.09),u,v,0.6,0.29,0x514f50,0.013)
		for j in 6:
			_road_panel(street(x+0.07+j*0.083,-3.08),u,v,0.028,0.27,0x868384,0.017)

func _junction() -> void:
	var u := FORK.direction_to(Vector2(-770,164.8))
	var v := u.orthogonal()
	_lay([street(28.3,5.56),street(29.8,2.87),street(48.9,2.87),street(46.1,3.86),
		south(6,4.92),south(8,3.46),south(12,2.52),south(18,2.1),south(32,1.97),
		south(32,-1.97),south(15,-2.31),south(10,-2.91),street(34.15,7.08),
		street(31.3,5.94)],"dp_road",LANE_Y)
	var flank := [street(64,2.91),street(49,3.09),street(46.1,3.86),south(6,4.92),
		south(8,3.46),south(12,2.52),south(18,2.1)]
	for i in flank.size()-1:
		_stripe(flank[i],flank[i+1],0.165,EDGE,0.029)
	_lay([street(48.9,2.87),street(64,2.38),flank[0],flank[1],flank[2]],"dp_road",0.012)
	# Approaching the STOP, right points east. The bar is parallel to Don Pedro.
	_stripe(street(37.99,3.38),street(45.78,3.38),0.34)
	_word(south(7.46,1.88),v*0.78,-u)
	_stripe(south(4,0),south(15,0),0.13)
	_stripe(south(4,-0.76),south(15,0),0.13)
	for s in [4.1,6.3,8.5,10.7,12.9]:
		var d: float = -0.76*(15-s)/11.0
		_lay([south(s,0),south(s,d),south(s+0.72,d+0.05),south(s+0.72,0)],INK,0.025)
	# A broken yield line and hollow triangle on the turn into the lane.
	for i in 5:
		_stripe(street(30+i*1.17,3.46),street(30.65+i*1.17,3.46),0.42)
	var tip := street(30.35,4.26)
	var left := street(33.62,3.96)
	var right := street(33.25,5.21)
	_stripe(tip,left,0.107)
	_stripe(tip,right,0.107)
	_stripe(left,right,0.2)

# Road stencil viewed from the southern lane.
func _word(c: Vector2,right: Vector2,up: Vector2) -> void:
	for i in 4:
		var p := c+right*(-1.78+i*0.92)
		for y in [0,0.89,1.78]:
			if y==0 and i in [1,3] or y==0.89 and i in [1,2]:
				continue
			_road_panel(p+up*y,right,up,0.75,0.16,INK,0.026)
		if i==1:
			_road_panel(p+right*0.29,right,up,0.17,1.78,INK,0.026)
			continue
		if i!=0:
			_road_panel(p+right*0.59+up*1.05,right,up,0.16,0.73,INK,0.026)
		if i!=3:
			_road_panel(p+right*0.59+up*0.16,right,up,0.16,0.73,INK,0.026)
		_road_panel(p+up*1.05,right,up,0.16,0.73,INK,0.026)
		if i>1:
			_road_panel(p,right,up,0.16,0.89,INK,0.026)
		if i==2:
			for dx in [0,0.59]:
				_road_panel(p+right*dx+up*0.89,right,up,0.16,0.16,INK,0.026)

func _corner() -> void:
	# Round the corner and preserve the short chamfer on no. 26.
	_lay([street(6.73,-5.81),street(7.46,-3.17),street(5.42,-3.24),
		angeles(5.79,3.16),angeles(8.11,3.11),angeles(8.11,4.36)],"dp_cut",0.056)
	_lay([angeles(8.11,3.11),angeles(8.11,4.36),angeles(18.14,4.27),
		angeles(20.8,4.29),angeles(20.8,3.32)],"dp_tiles",0.053)
	var lip := [street(7.46,-3.17),street(5.42,-3.24),angeles(5.79,3.16),angeles(8.11,3.11),angeles(20.8,3.32)]
	for i in lip.size()-1:
		_stripe(lip[i],lip[i+1],0.13,EDGE,0.059)
	_lay([street(-21,-1.9),street(5.51,-3.54),angeles(6,3.38),angeles(7,-3.2),
		angeles(5,-3.87),street(-6.34,-2.3)],"dp_road",0.009)
	for i in 5:
		_stripe(angeles(3.92,-3.3+i*0.73),angeles(3.92,-2.85+i*0.73),0.28)
	# Short planted pockets in the actual setbacks between the side walls.
	for x in [18.88,19.86,25.49]:
		var p := angeles(x,4.98)
		var y: float = MapData.height(p)-H.base
		ball(Vector3(p.x-O.x,y+0.78,p.y-O.y),0.72,0x365534,1.19,7,5)
		ball(Vector3(p.x-O.x,y+1.23,p.y-O.y),0.59,0x53743c,1.1,7,4)

# Ordinary parked cars, spawned gradually only on a visit. Never replace
# a vehicle that has been driven away, or spawn over the player.
func _process(dt: float) -> void:
	cooldown -= dt
	if cooldown>0:
		return
	cooldown = 0.32
	var g = H.W.get_parent()
	if g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	if g.player.p.distance_squared_to(O)<19600:
		park_next(g)

func park_next(g) -> void:
	if next_bay>=BAYS.size():
		return
	var bay: Array = BAYS[next_bay]
	next_bay += 1
	if next_bay==BAYS.size():
		set_process(false)
	var p := street(bay[0],bay[1])
	if g.player.p.distance_to(p)<3.0 or g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(p)<4.8):
		return
	var dir := O.direction_to(FORK)
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup(bay[2],bay[3],p,atan2(dir.x,dir.y))
	car.park()
	g.cars.append(car)
