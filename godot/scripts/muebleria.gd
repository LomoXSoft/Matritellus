extends "res://scripts/obra.gd"
## Furniture showrooms on opposite sides of the old N-IV. Local +Z points into the forecourt.
const Room = preload("res://scripts/muebleria_sala.gd")
const Quijada = preload("res://scripts/alonso_quijada.gd")
const PARCELS := {"gal_eu67":"cash_mover","atn_alm":"alameda_decoracion"}
const BLUE := 0x21478e
const MILK := 0xf3efe0
const STEEL := 0x323340
const CLAY := 0xab654b
const CASH_DOOR := 10.36
const LANDING := 1.33
var id: String
var dentro: Room
var door: Vector2
var lit := Node3D.new()
var closed := Node3D.new()
var lettering: Array[Label3D] = []
var cash := false
var sign_font: Font

func build(world, hd: Dictionary) -> void:
	W = world
	id = PARCELS[hd.id]
	cash = id == "cash_mover"
	name = id
	W.add_child(self)
	var a := Vector2(hd.o[0],hd.o[1])
	var along := Vector2(hd.u[0],hd.u[1]).normalized()
	if cash:
		# The street front in the house file is the back, on Benito Pérez Galdós.
		# Take the opposite edge from the same footprint, facing the N-IV.
		var r: Array = hd.pieces[0].ring
		a = Vector2(r[4],r[5])
		along = a.direction_to(Vector2(r[2],r[3]))
	var normal := Vector2(-along.y,along.x)
	var dx := CASH_DOOR if cash else 14.85
	level = MapData.foot(a+along*dx+normal*0.52) if cash else float(hd.base)
	transform = Transform3D(Basis(Vector3.UP,atan2(-along.y,along.x)),Vector3(a.x,level,a.y))
	door = spot(dx,0.42)
	_emitter("light",0x9b947c,0xffedb5)
	_emitter("glass",0x24303c,0xffd69a)
	_emitter("enamel",BLUE,0x366ae6)
	lit.name = "Abierto"
	closed.name = "Cerrado"
	add_child(lit)
	add_child(closed)
	if cash:
		_cash()
	else:
		_alameda()
	_commit()
	# The two door states sit in front of the solid shell. The arrow remains reachable.
	if cash:
		_xf.origin.y = LANDING
	_portal(dx,true)
	_commit_merged(lit)
	_portal(dx,false)
	_commit_merged(closed)
	home()
	dentro = Room.new()
	dentro.build(W, cash, Vector2(2150,-820 if cash else -380),door,normal)
	_power(false)
	_process(0.0)

func _emitter(key: String, base: int, glow: int) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(base)
	m.emission_enabled = true
	m.emission = Parts.col(glow)
	_mats[key] = m

func open_at(day: int,hour: float) -> bool:
	return golismeo() or (day < 6 and ((hour >= (10.0 if cash else 9.5) and hour < 14) or (hour >= 17 and hour < 20.5)))

func _power(on: bool) -> void:
	dentro.open = on
	lit.visible = on
	closed.visible = not on
	for label in lettering:
		label.shaded = not on
	_mats["light"].emission_energy_multiplier = 1.8 if on else 0.0
	_mats["glass"].emission_energy_multiplier = 0.143 if on else 0.0
	_mats["enamel"].emission_energy_multiplier = 0.32 if on else 0.0

func _process(_dt: float) -> void:
	var g = W.get_parent()
	if g == null or g.get("clock") == null:
		return
	var on := open_at(int(g.weekday),float(g.clock))
	if on != dentro.open:
		_power(on)

func _portal(x: float, on: bool) -> void:
	var frame := MILK if cash else 0x47332e
	box(x-0.938,-0.13,0.135,1.876,2.61,0.072,frame)
	box(x-0.853,-0.08,0.21,1.706,2.45,0.026,0x233141)
	if on:
		# Warm threshold, sample shelves visible beyond the two retracted leaves.
		box(x-0.82,0.01,0.24,1.64,2.33,0.014,"glass")
		for i in 4:
			box(x-0.8,0.32+0.45*i,0.26,0.72,0.05,0.046,0x7d5036)
			for j in 3:
				box(x-0.75+j*0.21,0.37+0.45*i,0.26,0.17,0.195,0.036,[0xe9a969,0xb7c9bd,0x957057][(j+i)%3])
		box(x-0.82,2.3,0.265,1.64,0.05,0.084,"light")
		for sign_side in [-1,1]:
			var edge := x+float(sign_side)*0.75
			box(edge-0.055,0,0.264,0.11,2.3,0.102,frame)
	else:
		for i in 2:
			box(x-0.82+0.83*i,0,0.24,0.79,2.33,0.04,0x344452)
			box(x-0.12+0.24*i,0.84,0.29,0.032,0.5,0.08,0xcac1ab)
		box(x-0.025,0,0.268,0.05,2.37,0.027,frame)
		box(x+0.26,1.34,0.284,0.41,0.31,0.01,MILK)
		box(x+0.28,1.54,0.295,0.37,0.06,0.01,CLAY)

func _cash() -> void:
	# Blue ceramic panels, white reveals, blue service door on the low south return.
	box(0,-0.26,0.002,25.58,6.53,0.098,"enamel")
	for i in range(1,32):
		box(0.8*i,-0.12,0.102,0.015,6.38,0.012,0x4461a0)
	for i in range(1,10):
		box(0,0.63*i,0.102,25.58,0.014,0.012,0x4461a0)
	box(-0.02,6.23,-0.15,25.65,0.1,0.36,0x293f69)
	box(0,-0.14,0.106,25.58,0.41,0.025,0x223d78)
	box(0.46,-0.14,0.12,2.13,2.51,0.119,MILK)
	for x in [0.55,1.56]:
		box(x,0.03,0.246,0.92,2.2,0.036,0x243450)
		box(x+0.07,0.71,0.287,0.78,0.077,0.016,BLUE)
	for x in [4.1,7.36,13.42,17.92,21.03,24.02]:
		box(x-0.88,1.48,0.113,1.76,1.99,0.084,MILK)
		box(x-0.787,1.57,0.199,1.574,1.81,0.019,"glass")
		box(x-0.88,1.424,0.117,1.76,0.069,0.178,MILK)
		box(x-0.812,2.94,0.227,1.624,0.042,0.027,0x9b9b99)
		for j in 7:
			box(x-0.65+0.215*j,1.57,0.23,0.014,1.8,0.022,0x737781)
	_stair()
	# White annex at the north end, up against the back of the existing shed.
	box(25.58,-0.24,-7.31,7.86,8.31,7.39,"white")
	box(25.56,8.03,-7.36,7.98,0.12,7.57,MILK)
	solid(Vector3(29.51,3.8,-3.61),Vector3(7.86,8.31,7.39))
	box(25.62,4.35,0.077,7.8,0.15,0.84,0xcbc8bb)
	for x in [27.2,31.25]:
		box(x-0.74,5.25,0.081,1.48,1.65,0.048,0xc8c3b4)
		box(x-0.62,5.32,0.135,1.24,1.48,0.024,0x354050)
		box(x,5.32,0.162,0.052,1.48,0.03,MILK)
	box(26.24,0.03,0.09,5.48,3.78,0.06,0xc6c3b6)
	for i in 22:
		box(26.24,0.13+i*0.162,0.16,5.44,0.025,0.02,0xa6a6a2)
	box(-7.53,-0.26,-2.05,7.53,4.87,2.04,"white")
	solid(Vector3(-3.76,2.16,-1.03),Vector3(7.52,4.87,2.04))
	_dealer_wall()
	for x in [-7.34,-0.33]:
		box(x,-0.13,0,0.2,4.71,0.154,BLUE)
	# Parking area. Follow the actual 2 m rise towards the road.
	for j in range(-5,10):
		var x := 4.0*j
		for k in range(10):
			var t := k*0.1
			var a := _paving(x,t)
			var b := _paving(x+4,t)
			var c := _paving(x+4,t+0.1)
			var d := _paving(x,t+0.1)
			quad(a,b,c,d,0xbcb8af if (k+j)%5 else 0xb9b5ac,Vector3.UP)
	# Two runs of masonry and blue railings flank the driveway.
	for span in [Vector2(-20,17),Vector2(29,40)]:
		var count := ceili((span.y-span.x)/5.5)
		for i in count:
			var a := lerpf(span.x,span.y,float(i)/count)
			var b := lerpf(span.x,span.y,float(i+1)/count)
			_fence(a,b,i==0)
	_board(14.4,1.02,4.68,0.86,"ACCESO A TIENDA",0xffd876,0.0047)
	# In the bay preceding the access sign, behind the rails, facing the N-IV.
	var monument := Quijada.new()
	add_child(monument)
	var foot := _fence_point(9.17)-Vector3.BACK*2.15
	foot.y = ground(foot.x,foot.z)+0.066
	monument.build(foot,atan(0.23))
	solid(foot+Vector3.UP*1.22,Vector3(1.76,2.62,1.76),monument.rotation.y)
	_board(34.56,2.62,10.94,1.25,"MUEBLES CASH MOVER",MILK,0.0092)
	for i in 3:
		_board(30.87+3.68*i,1.01,3.36,0.94,["SOFÁS","COCINAS","RELAX"][i],MILK,0.0065)
	# Longitudinal parking marks and short stops, leaving the door and driveway clear.
	for x in [3.15,5.73,8.31,12.41,15.11,17.81,20.51,23.21]:
		bar(Vector3(x,ground(x,2)+0.089,2),Vector3(x,ground(x,7)+0.089,7),0.075,0.009,MILK)
	# Double-headed yard lamp next to the gate.
	var pole := _fence_point(16.65)-Vector3.BACK*0.49
	drum(pole,0.104,0.065,5.72,STEEL)
	solid(pole+Vector3.UP*2.6,Vector3(0.19,5.2,0.19))
	for side in [-1,1]:
		var high := pole+Vector3(side*1.04,5.91,0)
		bar(pole+Vector3.UP*5.31,high,0.06,0.06,STEEL)
		cbox(high,Vector3(0.69,0.13,0.244),STEEL)
		cbox(high-Vector3.UP*0.077,Vector3(0.53,0.038,0.22),"light")

func _dealer_wall() -> void:
	# The common edge of atn_3006 and clavel_eu1, from the glass showroom
	# back to the workshop. Leave the existing shells and street glazing intact.
	var width := face(Vector2(-20.47,25.65),Vector2(-14.50,1.52))
	var top := 7.62-level
	box(0,-0.46,-0.06,width,top+0.46,0.16,"white")
	box(0,top,-0.21,width,0.095,0.36,0xd3d4d7)
	for step in 2:
		box(13.45+1.35*step,top+0.095+step*0.68,-0.14,8.4-step*2.7,0.68,0.24,"white")
	# Flat painted stripe and lettering. Neither switches with the showroom lights.
	box(0.38,top-3.98,0.101,18.75,2.47,0.021,BLUE)
	var paint := SystemFont.new()
	paint.font_names = PackedStringArray(["Arial Black","DejaVu Sans","sans-serif"])
	paint.font_weight = 900
	paint.font_italic = true
	sign_font = paint
	for line in [["CASH MOVER",7.26,13.17],["Muebles",16.57,4.36]]:
		var span := paint.get_string_size(line[0],HORIZONTAL_ALIGNMENT_LEFT,-1,128).x
		var word := _text(line[0],Vector3(line[1],top-2.745,0.15),128,0xffcd38,line[2]/maxf(span,1.0))
		word.font = paint
		word.outline_size = 3
		word.outline_modulate = word.modulate
		word.shaded = true
		word.double_sided = false
		word.scale.y = 1.30
	for x in [0.18,19.18]:
		box(x,-0.38,0.11,0.12,top-1.11,0.13,BLUE)
	home()

func _stair() -> void:
	# The central door is above grade. Steps and landing share the same height as the walking surface.
	const END := 4.88
	const TOP := 2.41
	var low := ground(CASH_DOOR,END)+0.066
	box(CASH_DOOR-1.24,-0.13,0.14,2.48,LANDING+0.13,TOP-0.14,0xe0d4c2)
	var landing := PackedVector2Array([Vector2(CASH_DOOR-1.2,0),Vector2(CASH_DOOR+1.2,0),Vector2(CASH_DOOR+1.2,TOP),Vector2(CASH_DOOR-1.2,TOP)])
	MapData.decks.append(_poly_deck(landing,level+LANDING))
	for j in 7:
		var z := TOP+(END-TOP)*j/7
		var y := lerpf(LANDING,low,(j+0.5)/7)
		box(CASH_DOOR-1.21,0.015,z,2.42,y-0.035,(END-TOP)/7,0xb5b0ab)
		box(CASH_DOOR-1.22,y-0.02,z,2.44,0.025,(END-TOP)/7+0.017,MILK)
	var flight := _poly_deck(PackedVector2Array([landing[3],landing[2],Vector2(CASH_DOOR+1.2,END),Vector2(CASH_DOOR-1.2,END)]),level+(LANDING+low)*0.5)
	flight["grad"] = normal_axis()*(low-LANDING)/(END-TOP)
	MapData.decks.append(flight)
	for side in [-1,1]:
		var x: float = CASH_DOOR+side*1.19
		solid(Vector3(x,1,2.55),Vector3(0.139,2.3,4.71))
		for i in 7:
			var z := lerpf(0.21,END,i/6.0)
			var y := lerpf(LANDING,low,maxf(0,(z-TOP)/(END-TOP)))
			box(x-0.035,y,z,0.07,0.89,0.07,MILK)
		for h in [0.08,0.45,0.91]:
			bar(Vector3(x,LANDING+h,0.15),Vector3(x,LANDING+h,TOP),0.08,0.074,MILK)
			bar(Vector3(x,LANDING+h,TOP),Vector3(x,low+h,END),0.08,0.074,MILK)

func _paving(x: float,t: float) -> Vector3:
	var z := t*(40.1-0.23*x)
	return Vector3(x,ground(x,z)+0.066,z)

func _fence_point(x: float) -> Vector3:
	var z := 35.05-0.23*x
	return Vector3(x,ground(x,z)+0.04,z)

func _fence(x0: float,x1: float,first: bool) -> void:
	var a := _fence_point(x0)
	var b := _fence_point(x1)
	var mid := (a+b)/2
	var axis := b-a
	var yaw := atan2(-axis.z,axis.x)
	var w := axis.length()
	solid(mid+Vector3.UP*0.9,Vector3(w,1.97,0.31),yaw)
	_xf = Transform3D(Basis(Vector3.UP,yaw),mid)
	box(-w/2,-0.14,-0.104,w,0.72,0.208,"brick")
	box(-w/2,0.57,-0.145,w,0.07,0.29,0xb68468)
	for h in [0.74,1.69]:
		box(-w/2,h,-0.035,w,0.05,0.07,BLUE)
	var bars := ceili(w/0.145)
	for i in bars:
		box(-w/2+w*i/bars,0.64,-0.017,0.026,1.18,0.034,BLUE)
	for x in ([-w/2,w/2] if first else [w/2]):
		box(x-0.168,-0.16,-0.168,0.336,2.11,0.336,"brick")
		box(x-0.196,1.95,-0.196,0.392,0.066,0.392,MILK)
		drum(Vector3(x,2.018,0),0.156,0.012,0.152,0xb49071,8)
	home()

func _board(x: float,h: float,w: float,th: float,words: String,colour: int,k: float) -> void:
	_xf = Transform3D(Basis(Vector3.UP,atan(0.23)),_fence_point(x))
	if h>2:
		for s in [-1,1]:
			box(s*4.86,0,0,0.114,h,0.114,BLUE)
	box(-w/2,h-th/2,0.088,w,th,0.098,"enamel")
	box(-w/2,h+th/2,0.088,w,0.028,0.139,"light")
	lettering.append(_text(words,Vector3(0,h,0.21),80,colour,k))
	home()

func _alameda() -> void:
	# The warehouse shell and its asphalt apron still belong to atn_alm.
	box(0,-1.18,0.08,27.03,1.39,0.056,0xae7350)
	box(0,2.85,0.082,27.03,0.65,0.054,"brick")
	box(10.27,-0.05,0.077,6.49,7.1,0.069,"brick")
	box(-0.035,7.01,0,27.1,0.086,0.26,0x8c644b)
	for x in [4.94,22.09]:
		for y in [4.52,5.42]:
			box(x-2,y,0.002,4,0.04,0.151,0x443938)
		for dx in [-2,1.96]:
			box(x+dx,4.52,0.002,0.04,0.94,0.151,0x443938)
		for i in 25:
			box(x-1.947+0.16*i,4.55,0.157,0.031,0.89,0.03,0x75635c)
		for i in 5:
			box(x-2,4.61+0.171*i,0.158,4,0.022,0.033,0x927c69)
	for x in [2.4,4.46,6.52,8.58,18.45,20.51,22.57,24.63]:
		box(x-0.49,0.13,0.078,0.98,2.23,0.078,0xbd9671)
		box(x-0.419,0.17,0.16,0.838,2.12,0.027,0x56493d)
		box(x-0.37,0.21,0.19,0.74,2.01,0.011,"glass")
		for i in 5:
			box(x-0.34+0.15*i,0.22,0.206,0.047,1.97,0.009,0xc1b8a4)
		box(x-0.5,0.117,0.15,1,0.064,0.154,0xb18a6b)
	var signboard := _text("ALAMEDA",Vector3(13.515,6.11,0.196),96,0x49332b,0.0116)
	sign_font = _serif()
	signboard.font = sign_font
	_text("D E C O R A C I Ó N",Vector3(13.515,5.39,0.19),60,0x503329,0.0058)
	# Fixed left glazing, working door in the right bay, two floodlights above.
	box(11.25,0,0.157,1.9,2.48,0.09,0x47332e)
	for j in 2:
		box(11.32+0.903*j,0.05,0.25,0.84,2.33,0.046,"glass")
		box(11.32+0.903*j,1.99,0.3,0.84,0.06,0.055,0x49332b)
		box(11.47+0.903*j,0.94,0.3,0.034,0.47,0.073,0xc6ad83)
	for x in [10.33,16.7]:
		box(x-0.13,3.93,0.15,0.26,0.155,0.39,STEEL)
		box(x-0.114,4.086,0.31,0.228,0.061,0.19,"light")
	# Bowed canopy, transverse ribs and brick pedestals.
	for x in [10.7,16.33]:
		box(x-0.19,0,3.09,0.38,0.37,0.38,"brick")
		drum(Vector3(x,0.36,3.28),0.072,0.072,3.3,0x796246)
		solid(Vector3(x,1.66,3.28),Vector3(0.29,3.4,0.29))
		box(x-0.05,3.46,0.15,0.1,0.14,3.22,STEEL)
		bar(Vector3(x,2.8,3.28),Vector3(x,3.54,2.4),0.047,0.047,STEEL)
	for j in 20:
		var a := _bow(j)
		var b := _bow(j+1)
		var depth := Vector3.BACK*3.23
		quad(a,b,b+depth,a+depth,0xa68a6e,Vector3.UP)
		quad(a,b,b+depth,a+depth,0xb5997b,Vector3.DOWN)
		for z in [0,1.6,3.23]:
			bar(a+Vector3.BACK*z,b+Vector3.BACK*z,0.058,0.093,0x564336)
		if j%4==0:
			bar(a,a+depth,0.04,0.047,0x564336)
	box(10.63,3.42,3.33,5.77,0.087,0.11,0x554539)
	for x in [12.1,14.88]:
		box(x-0.55,3.44,0.56,1.1,0.071,0.16,"light")
	# A shallow paved terrace on the slope, with a matching ramp back to the apron.
	box(0,-1.09,0.14,27.03,1.115,3.92,0xb48164)
	box(0,-0.049,0.14,27.03,0.104,3.93,0xcead90)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(0,0),Vector2(27.03,0),Vector2(27.03,4.07),Vector2(0,4.07)]),level+0.055))
	var end_h := ground(14,6.35)+0.05
	var ramp := PackedVector2Array([Vector2(9.4,4.07),Vector2(17.65,4.07),Vector2(17.65,6.35),Vector2(9.4,6.35)])
	quad(Vector3(9.4,0.055,4.07),Vector3(17.65,0.055,4.07),Vector3(17.65,end_h,6.35),Vector3(9.4,end_h,6.35),0xc5ac94,Vector3.UP)
	for x in [9.4,17.65]:
		quad(Vector3(x,0.055,4.07),Vector3(x,end_h,6.35),Vector3(x,-1.23,6.35),Vector3(x,-1.23,4.07),CLAY,Vector3.RIGHT if x>14 else Vector3.LEFT)
	var deck := _poly_deck(ramp,level+(0.055+end_h)*0.5)
	deck["grad"] = normal_axis()*(end_h-0.055)/2.28
	MapData.decks.append(deck)
	for x in [4.6,22.43]:
		box(x-4.58,-1.08,3.26,9.16,1.35,0.82,"brick")
		box(x-4.61,0.27,3.22,9.22,0.061,0.89,0xc48e6c)
		box(x-4.46,0.334,3.36,8.92,0.01,0.61,0x604633)
		solid(Vector3(x,0.08,3.67),Vector3(9.14,1.38,0.82))
		for j in 5:
			var px: float = x-3.78+j*1.89
			ball(Vector3(px,0.48,3.66),0.238,0x596331,0.83,8,4)
			for k in 4:
				ball(Vector3(px+cos(k*1.57)*0.144,0.595,3.66+sin(k*1.57)*0.144),0.055,0xb44835,0.97,6,3)

func normal_axis() -> Vector2:
	return Vector2(transform.basis.z.x,transform.basis.z.z)

func _bow(i: int) -> Vector3:
	var f := i*0.1-1
	return Vector3(13.515+f*2.905,3.57+0.72*(1-f*f),0.16)

func _serif() -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Georgia","Noto Serif","serif"])
	return f
