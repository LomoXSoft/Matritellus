extends "res://scripts/obra.gd"
## Every entrance belongs to a surveyed front in tools/casas/calles.json.
## room is the off-map set. The map pin, approach and exit all use the street threshold.
const Room = preload("res://scripts/moda_sala.gd")
const Dummy = preload("res://scripts/maniqui.gd")
const Tulio = preload("res://scripts/muebles_tulio.gd")
const PARCELS := {
	"santo_10": {"id":"koketa", "at":0.074, "room":Vector2(2150,1620), "paint":0x66223e, "trim":0xffb3c9, "dummy":1.65},
	"colon_7": {"id":"amv", "at":0.55, "room":Vector2(2150,425), "paint":0x185b60, "trim":0xffe6af, "dummy":1.049},
	"argentina_b028": {"id":"disfraces", "at":0.28, "room":Vector2(2150,905), "paint":0x532670, "trim":0xffc24b, "dummy":1.668},
	"stana_79": {"id":"romeral", "at":0.617, "room":Vector2(2150,1385), "paint":0x7d2728, "trim":0xffebbc, "dummy":-1.89},
}
var dentro
var door: Vector2
var id: String
var mannequin
var front
var shutter: Node3D
var display: Node3D
var signs: Array[Label3D] = []
var lamps: Array[OmniLight3D] = []
var _powered := false
var _awning_count := 0
var tulio: Tulio
var parcel := ""

func build_parcel(world, hd: Dictionary) -> void:
	parcel = hd.id
	var spec: Dictionary = PARCELS[parcel]
	var origin := Vector2(hd.o[0],hd.o[1])
	var axis := Vector2(hd.u[0],hd.u[1]).normalized()
	var length := float(hd.len)
	display = Node3D.new()
	display.name = "Abierto"
	add_child(display)
	shutter = Node3D.new()
	shutter.name = "Cerrado"
	add_child(shutter)
	display.visible = false
	_emitter("window",GLASS,0xffd69a)
	_emitter("strip",0x8c8275,0xffedc2)
	_emitter("sign",spec.paint,spec.trim)
	if parcel == "argentina_b028":
		# Keep Argentina's shop windows at their original positions.
		face(origin,origin+axis,MapData.foot(origin+Vector2(-axis.y,axis.x)*0.45))
		_awning(length*0.3-1.415,2.83,2.42,0xe6b04c,0x764427,11,0.243)
		_awning(length*0.85-1.24,2.48,2.42,0xe6b04c,0x764427,9,0.243)
		home()
		# The main baked elevation is Argentina. Use the return onto Cristo, 8.
		var ring: Array = hd.pieces[0].ring
		var corner := Vector2(404.07,177.15)
		var other := Vector2(407.46,169.16)
		var edge := false
		for i in range(0,ring.size(),2):
			if corner.distance_to(Vector2(ring[i],ring[i+1])) < 0.06 and other.distance_to(Vector2(ring[posmod(i-2,ring.size())],ring[posmod(i-1,ring.size())])) < 0.06:
				edge = true
		assert(edge, "Check the Cristo side of the corner before moving its entrance")
		if not edge:
			return
		origin = corner
		axis = corner.direction_to(other)
		length = corner.distance_to(other)
	build(world,spec.id,origin,axis,length*spec.at,spec.room)

func build(world, store: String, origin: Vector2, axis: Vector2, centre: float, inside: Vector2) -> void:
	W = world
	id = store
	W.add_child(self)
	var normal := Vector2(-axis.y,axis.x)
	var mid := origin + axis*centre
	var colour := 0x783440
	var accent := 0xe6c285
	if id == "aldonza":
		front = W.salv_cervantes
		parcel = "cervantes_2"
	else:
		colour = PARCELS[parcel].paint
		accent = PARCELS[parcel].trim
		face(mid,mid+axis,MapData.foot(mid+normal*0.52))
		_street(centre)
		# On the narrow sides of Santo and Colón the mannequin sits on the window ledge.
		var offset: float = PARCELS[parcel].dummy
		var p := mid+axis*offset+normal*0.67
		var foot := MapData.foot(p)
		var turn := -signf(offset)*0.23
		if id in ["koketa","amv"]:
			var sill := 0.524 if id == "koketa" else 0.326
			box(offset-0.351,sill-0.062,0.294,0.702,0.093,0.34,"granite")
			_commit_merged(display)
			_clothes(offset-0.34,1.98,0.68,[0xe69d9d if id == "koketa" else 0x7ca69a])
			_commit_merged(shutter)
			p = mid+axis*offset+normal*0.384
			foot = _xf.origin.y+sill+0.031
			turn = 0.19 if id == "koketa" else -0.12
		home()
		_commit()
		mannequin = Dummy.new()
		mannequin.store = id
		mannequin.compact = true
		mannequin.setup(W,p,atan2(normal.x,normal.y)+turn,foot)
		# The body can fall away from the shop. Its own set_out handles standing stock at closing.
		add_child(mannequin)
	door = mid+normal*0.36
	dentro = Room.new()
	dentro.build(W,id,inside,door,normal,colour,accent)
	refresh()

func _street(centre: float) -> void:
	# Local x=0 always passes through the working door. Only the lettering changes in translation.
	var nameplate: String = Loc.t("moda_"+id)
	match id:
		"romeral":
			_romero(nameplate, centre)
		"koketa":
			_santo(nameplate, centre)
		"amv":
			_colon(nameplate)
		"disfraces":
			_cristo(nameplate)

const BRONZE := 0x463637
const GLASS := 0x283744
const LINEN := 0xffedc6

# Give each shop its own materials. Parts.mat colours are shared across the town.
func _emitter(key: String, base: int, glow: int) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(base)
	m.emission_enabled = true
	m.emission = Parts.col(glow)
	m.emission_energy_multiplier = 0.0
	_mats[key] = m

func _sign(words: String, pos: Vector3, px: int, colour: int, scale_px: float) -> void:
	var label := _text(words,pos,px,colour,scale_px)
	label.shaded = true
	signs.append(label)
	# In Colón the lettering is sewn to the hem and moves with it.
	if id == "amv":
		label.reparent(display,false)

func _lamp(x: float, y: float, radius: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = _xf*Vector3(x,y,1.08)
	lamp.omni_range = radius
	lamp.light_color = Color(1.0,0.87,0.69)
	lamp.light_energy = 0.64
	lamp.shadow_enabled = false
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 20.0
	lamp.distance_fade_length = 8.0
	display.add_child(lamp)
	lamps.append(lamp)

func _door(x: float, w: float, frame: int) -> void:
	var l := x-w/2
	box(l,-0.16,0.055,w,2.54,0.133,frame)
	box(l+0.075,0.065,0.19,w-0.15,2.235,0.024,"window")
	box(l,2.008,0.212,w,0.053,0.048,frame)
	box(l,0.03,0.238,w,0.07,0.046,frame)
	box(l+0.1,1.951,0.221,w-0.2,0.034,0.037,"strip")
	_commit()
	# Door slid aside, showing the floor and a rail of stock at the back.
	var r := l+w-0.075
	box(l+0.076,0.104,0.22,w-0.15,0.241,0.02,0x967555)
	box(r-0.294,0.107,0.246,0.294,1.83,0.04,frame)
	box(r-0.24,0.18,0.289,0.23,1.73,0.02,0x435769)
	box(r-0.23,0.81,0.313,0.035,0.417,0.035,0xe2c189)
	var rack := w-0.56
	box(l+0.121,1.484,0.232,rack,0.025,0.032,LINEN)
	for i in 5:
		var cx := l+0.125+rack*i/5
		box(cx,1.35,0.23,0.016,0.139,0.021,BRONZE)
		box(cx,0.68+0.081*(i%2),0.253,rack/5-0.014,0.69-0.081*(i%2),0.023,[PARCELS[parcel].trim,0x71404f,0x638d96,LINEN,PARCELS[parcel].paint][i])
	_commit_merged(display)
	box(l+0.08,0.11,0.216,w-0.16,0.53,0.013,0x354858)
	box(l+0.13,0.81,0.243,0.041,0.47,0.047,0xe2c189)
	box(x-0.25,1.35,0.233,0.5,0.33,0.022,LINEN)
	_text("10 – 14",Vector3(x,1.59,0.273),34,BRONZE,0.0032).reparent(shutter,false)
	_text("17 – 21",Vector3(x,1.46,0.273),34,BRONZE,0.0032).reparent(shutter,false)
	_commit_merged(shutter)

# Rolling diamond grilles, clipped to their opening. Built separately so only the grille moves at closing.
func _gate(x: float, w: float, frame: int, diamond := true) -> void:
	_commit()
	var h := 2.37
	var step := 0.226
	var a := x-w/2
	var b := x+w/2
	if diamond:
		for i in range(-ceili(h/step),ceili(w/step)+1):
			var x0 := a+i*step
			var y0 := maxf(0.0,a-x0)
			var y1 := minf(h,b-x0)
			if y1-y0 < 0.01:
				continue
			for side in [-1,1]:
				bar(Vector3(x+side*(x0+y0-x),y0,0.349),Vector3(x+side*(x0+y1-x),y1,0.349),0.018,0.017,frame)
	else:
		box(a,-0.09,0.325,w,h,0.032,frame)
		for j in 17:
			box(a,0.07+j*0.134,0.36,w,0.019,0.015,0x3c3536)
	box(a,-0.09,0.345,w,0.172,0.052,frame)
	_commit_merged(shutter)

# Sloping canvas with a scalloped edge. The hem leaves the door and hours visible.
func _awning(x: float, w: float, y: float, c1: int, c2: int, bands: int, drop := 0.33) -> void:
	_commit()
	_awning_count += 1
	var dx := w/bands
	# Rolled canvas and folded brackets stay above the glass when the shop shuts.
	box(x,y-0.085,0.05,w,0.128,0.146,BRONZE)
	for i in bands:
		box(x+i*dx,y-0.129,0.20,dx,0.132,0.087,c1 if i%2==0 else c2)
	for edge in [x+0.028,x+w-0.063]:
		box(edge,y-0.29,0.073,0.035,0.228,0.052,BRONZE)
	_commit_merged(shutter)
	for i in bands:
		var col := c1 if i%2 == 0 else c2
		var l := x+i*dx
		var r := l+dx
		var hem := y-drop
		var n := Vector3(0,0.86,drop).normalized()
		var p := Vector3(l,y,0.1)
		var q := Vector3(r,y,0.1)
		var a := Vector3(l,hem,0.96)
		var b := Vector3(r,hem,0.96)
		quad(p,q,b,a,col,n)
		quad(p,q,b,a,col,-n)
		box(l,hem-0.161,0.945,dx,0.165,0.026,col)
		for j in 6:
			var u := PI*j/6.0
			var v := PI*(j+1)/6.0
			var m := Vector3(l+dx/2,hem-0.16,0.962)
			tri(m,m+Vector3(cos(u)*dx/2,-0.079*sin(u),0),m+Vector3(cos(v)*dx/2,-0.079*sin(v),0),col,Vector3.BACK)
	for edge in [x+0.025,x+w-0.025]:
		bar(Vector3(edge,y-0.68,0.075),Vector3(edge,y-drop,0.94),0.026,0.026,BRONZE)
	box(x,y-drop-0.009,0.935,w,0.024,0.055,0xe6d6b7)
	_commit_merged(display)

func _glass(x: float, w: float, sill: float, frame: int) -> void:
	box(x,sill,0.052,w,2.37-sill,0.066,frame)
	box(x+0.065,sill+0.06,0.123,w-0.13,2.24-sill,0.02,"window")
	box(x+0.092,2.22,0.163,w-0.184,0.033,0.036,"strip")
	if w > 2.0:
		_lamp(x+w/2.0,1.81,3.12)
	box(x+0.075,sill+0.075,0.148,w-0.15,0.44,0.015,0x3c5060)
	box(x-0.03,sill-0.054,0.046,w+0.06,0.081,0.293,"granite")
	for i in 2:
		var a := x+0.14+i*0.115
		bar(Vector3(a,2.18,0.187),Vector3(a+0.29,1.83,0.187),0.014,0.032 if i else 0.067,0x637b86)

func _romero(title: String, centre: float) -> void:
	# Santa Ana 79, looking north from the crossing. Two raised displays, then the grille and the portals.
	var left := -centre+0.105
	var width := 0.95-left
	_mats["sign"].albedo_color = Parts.col(0x241d24)
	_mats["sign"].emission = Parts.col(0x9e4b32)
	box(left,2.424,0.053,width,0.593,0.17,"sign")
	box(left,2.423,0.23,width,0.022,0.024,"strip")
	box(left,2.99,0.23,width,0.043,0.04,0xb15b3c)
	var words := title.to_upper().rsplit(" ",true,1)
	_sign(words[0],Vector3(left+3.46,2.72,0.26),80,0xffbc40,0.00692)
	_sign(words[1],Vector3(-1.61,2.72,0.26),80,0xef5444,0.00722)
	for end in [left+0.38,0.57]:
		box(end-0.19,2.53,0.235,0.38,0.36,0.036,LINEN)
		for k in 3:
			box(end-0.141+k*0.105,2.605,0.283,0.084,0.15+0.027*k,0.033,[0x9a3143,0xe4a038,0x468f74][k])
	var palette := [0xd98b94,0x93bdbe,LINEN,0xd18948,0xa0ae84,0x9c95af]
	for i in 2:
		var x := left+0.2+4.03*i
		var w := 3.74 if i==0 else 4.07
		_glass(x,w,0.578,BRONZE)
		var mid := x+w/2
		box(mid-0.65,0.098,0.05,1.3,0.313,0.037,0x3b302f)
		for j in 11:
			box(mid-0.6+j*0.119,0.096,0.091,0.024,0.317,0.029,0x786052)
		for j in 5:
			var cx := x+0.22+j*(w-0.32)/5
			for k in (2+(j+i)%3):
				box(cx,0.66+k*0.087,0.171,0.49,0.084,0.105,palette[(i+j*2+k)%6])
			box(cx+0.185,0.65,0.281,0.095,0.09*(2+(j+i)%3),0.015,0xe2d7bf)
		_awning(x-0.19,w+0.29,2.435,0xffe6ac,0xe6b695,18,0.28)
	_door(0,1.57,BRONZE)
	box(-1.25,1.18,0.066,0.277,0.44,0.079,0xd7c7b9)
	box(-1.158,1.48,0.151,0.106,0.085,0.021,BRONZE)
	_gate(0,1.61,0xb2a290)

func _clothes(x: float, y: float, w: float, colours: Array) -> void:
	box(x,y,0.168,w,0.027,0.033,0xcca87a)
	for i in colours.size():
		var a := x+w*(i+0.5)/colours.size()
		var col: int = colours[i]
		for s in [-1,1]:
			bar(Vector3(a,y,0.184),Vector3(a+s*0.216,y-0.18,0.184),0.018,0.021,LINEN)
			bar(Vector3(a+s*0.147,y-0.222,0.217),Vector3(a+s*0.271,y-0.393,0.217),0.062,0.125,col)
		var length := 0.72 if i%2 else 0.54
		box(a-0.182,y-0.18-length,0.194,0.364,length,0.067,col)
		box(a-0.073,y-0.218,0.27,0.146,0.036,0.015,LINEN)
		if i%2:
			box(a-0.19,y-0.572,0.27,0.38,0.041,0.016,0xe3aa64)
			for s in [-1,1]:
				var p := Vector3(a+0.18*s,y-0.54,0.24)
				tri(p,p+Vector3.DOWN*0.36,p+Vector3(0.1*s,-0.36,0),col,Vector3.BACK)

func _santo(title: String, centre: float) -> void:
	# Current division confirmed by Luis. Keep the two end doors and split the granite front at the central pier.
	var left := -centre
	var half := 6.67
	var seam := left+half
	_mats["sign"].emission = Parts.col(0xd83276)
	box(left+0.08,2.411,0.046,half-0.12,0.55,0.149,"sign")
	box(left+0.08,2.415,0.201,half-0.12,0.024,0.022,"strip")
	_sign(title,Vector3(left+half/2,2.69,0.222),78,0xffd5de,0.00638)
	for edge in [left+1.12,seam-1.12]:
		for i in 3:
			ball(Vector3(edge+0.14*(i-1),2.68,0.225),0.069 if i==1 else 0.034,0xe9b783)
	_door(0,1.34,BRONZE)
	_glass(left+2.10,4.24,0.524,BRONZE)
	_clothes(left+3.216,2.104,2.986,[0xaf4368,0xf3daaa,0x9d8baf,0xe3b3af])
	box(seam-0.071,-0.17,0.049,0.142,3.18,0.177,"granite")
	tulio = Tulio.new()
	add_child(tulio)
	tulio.build(W,_xf.translated_local(Vector3(seam,0,0)))
	_gate(0,1.35,0x574b49)

func _colon(title: String) -> void:
	_lamp(0,1.86,2.65)
	for left in [-1.48,0.617]:
		_glass(left,0.863,0.326,0x514132)
	_door(0,1.21,BRONZE)
	_clothes(-1.365,1.98,0.682,[0xbb8966])
	_awning(-1.625,3.25,2.79,0xdabe8d,0xffebc3,17,0.299)
	_mats["sign"].albedo_color = Parts.col(0xddc18d)
	_mats["sign"].emission = Parts.col(0xffe6af)
	box(-1.19,2.307,0.972,2.38,0.209,0.014,"sign")
	_sign(title.to_upper(),Vector3(0,2.414,1.002),70,0x49392b,0.00364)
	_commit_merged(display)
	# A second, unlit name on the housing keeps the store identifiable when rolled up.
	box(-1.49,2.385,0.066,2.98,0.278,0.102,0xcbbb9d)
	_text(title.to_upper(),Vector3(0,2.526,0.19),70,BRONZE,0.00365).reparent(shutter,false)
	_commit_merged(shutter)
	for x in [-3.315,-0.448,2.42]:
		for side in [-1,1]:
			var p := Vector3(x+0.67*side,3.996,0.98)
			drum(p,0.112,0.158,0.164,0x974f38)
			for j in 6:
				var pos := p+Vector3(sin(1.7*j)*0.132,0.195-0.075*j,0.127)
				ball(pos,0.098,0x3c683e)
				ball(pos+Vector3(0.035,0.038,0.066),0.056,0xcc537b if j%2 else 0xe28296)
	_gate(0,2.95,0x887f73)

func _cristo(title: String) -> void:
	# The side window and outdoor A/C are visible from Cristo 6. The shop continues round to Argentina.
	var amber := 0xe6b04c
	var cocoa := 0x764427
	_door(0,1.49,BRONZE)
	_glass(-2.174,1.28,0.77,BRONZE)
	_glass(1.11,3.59,0.77,BRONZE)
	_clothes(-2.10,2.036,1.13,[0xc78943])
	_clothes(1.22,2.025,3.35,[0xb83954,0xf6c84c,0x608bb9,0x9068aa])
	box(-1.902,2.542,0.08,3.90,0.508,0.142,0xaf552d)
	_mats["sign"].albedo_color = Parts.col(0xe4d6be)
	box(-1.863,2.577,0.224,3.821,0.438,0.033,"sign")
	_sign(title,Vector3(0.048,2.804,0.274),72,BRONZE,0.0069)
	_awning(-2.284,3.211,2.503,amber,cocoa,13,0.236)
	_awning(1.00,3.815,2.503,amber,cocoa,15,0.236)
	box(4.87,1.943,0.046,0.864,0.609,0.368,0xdcd6c8)
	ball(Vector3(5.154,2.244,0.382),0.214,0x555658)
	for j in 7:
		box(4.96,2.064+j*0.058,0.601,0.4,0.016,0.011,0xb9b5a8)
	_gate(0,1.524,0x743c30,false)

func open_at(day: int,hour: float) -> bool:
	return golismeo() or (day < 6 and ((hour >= 10 and hour < 14) or (hour >= 17 and hour < 21)))

func refresh() -> void:
	var game = W.get_parent()
	if game == null or game.get("clock") == null:
		return
	var day := posmod(int(game.weekday),7)
	var hour := float(game.clock)
	if tulio != null:
		tulio.refresh(day,hour)
	dentro.open = front.open_at(day,hour) if front != null else open_at(day,hour)
	if mannequin != null and (mannequin.out != dentro.open or (not dentro.open and mannequin.standing())):
		mannequin.set_out(dentro.open)
	if display != null and _powered != dentro.open:
		_powered = dentro.open
		display.visible = _powered
		shutter.visible = not _powered
		for label in signs:
			label.shaded = not _powered
		_mats["window"].emission_energy_multiplier = 0.14 if _powered else 0.0
		_mats["strip"].emission_energy_multiplier = 1.6 if _powered else 0.0
		_mats["sign"].emission_energy_multiplier = 0.38 if _powered else 0.0

func _process(_delta: float) -> void:
	refresh()
