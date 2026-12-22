extends "res://scripts/trasgo_sala.gd"
## La Prórroga. Warm oak and claret by the counter, blue-green
## light above the machines. A clear aisle links both sides to the door.
const SHOP_W := HALF
const SHOP_D := D
const SHOP_H := TALL
const VELVET := 0x772438
const NAVY := 0x172432
const GREEN := 0x10493f
const IVORY := 0xffefd0
const AMBER := 0xffbe56
const LETTER := preload("res://assets/fuentes/KaushanScript-Regular.ttf")

func _init() -> void:
	origin = Vector2(2370,-1035)
	dining_name = "LaProrroga"
	enter_key = "pr_enter"
	closed_key = "pr_closed"
	dishes = ["pr_beer","pr_wine","pr_spirit","tr_tortilla"]
	prices = [2,2,5,3]
	service = preload("res://scripts/prorroga_servicio.gd").new()
	service.lane_x = -1.14
	guest_key = "pr_grada"
	outdoor_key = "pr_patio"
	uniform = VELVET
	staff_looks = {"Barra":{"hair":0x49332b,"shirt":IVORY,"mandil":VELVET,"glasses":0}}

func prepare_visit(on: bool) -> void:
	if visible==on:
		return
	if body==null:
		_hall()
		_counter()
		for z in [3.24,6.12]:
			_dining_table(-4.18,z,true)
		_commit()
		for m in get_children():
			if m is VisualInstance3D:
				m.layers = INDOORS
		maquinas_bar = preload("res://scripts/pelotazo_juegos.gd").new()
		maquinas_bar.build(self)
		MapData.decks.append(site)
	if on:
		terrace.service.finish()
	else:
		service.finish()
		maquinas_bar.reset()
		pending = null
		_clear()
	site.r2 = radius2 if on else 0
	body.collision_layer = 1 if on else 0
	visible = on


func order() -> bool:
	if prompt()=="" or G._ask!=null:
		return false
	var index := _service()
	var ticket := [index,G.inside_of,G.phase]
	pending = ticket
	var opts := []
	var waiting: bool = service.carrying or terrace.service.carrying
	for i in dishes.size():
		var label: String = Loc.t(dishes[i])+"  ·  "+str(prices[i])+" €"
		opts.append([label,_choose.bind(i,ticket) if not waiting and G.money>=prices[i] else Callable()])
	opts.append([Loc.t("tr_back"),_choose.bind(-1,ticket)])
	if index>=0:
		opts.append([Loc.t("tr_up"),_choose.bind(-2,ticket)])
	G.ask(null,"La Prórroga",Loc.t("tr_wait") if waiting else Loc.t("pr_order")%G.money,opts)
	if index==-2:
		G._ask["cabinet"] = self
	return true

func view() -> Array:
	var x: float = G.player.p.x-origin.x
	var eye := Vector3(x+(1.59 if x< -3.49 else -1.59),2.21,7.77)
	return [to_global(eye),to_global(Vector3(x,1.53,11.31))]

func _choose(i: int,ticket: Array) -> void:
	if not is_same(ticket,pending):
		return
	pending = null
	G.phase = ticket[2]
	if i==-2:
		G.stand_up()
		return
	if i<0 or ticket[1]!=G.inside_of or ticket[0]!=_service() or G.money<prices[i]:
		return
	G.money -= prices[i]
	G._refresh_counts()
	if i==3:
		if G.comida.eat()=="faint":
			G.stand_up()
			_clear()
			return
	elif not G.coop:
		G.fisico.drink(Loc.t(dishes[i]))
	_clear()
	var place = self if G.inside_of==self else terrace
	var seat_id: int = ticket[0]
	var point: Vector2 = Vector2(clampf(G.player.p.x-origin.x,-5.7,-1.23),9.87) if seat_id==-2 else place.tables[seat_id]
	var y := 1.098 if seat_id==-2 else 0.878
	if place==terrace:
		y = MapData.height(terrace.centres[seat_id/2])-place.level+place.LIFT+0.819
	dish = plate(i,place)
	dish.position = Vector3(point.x,y,point.y)
	dish_left = 7.5
	set_process(true)
	place.service.deliver(seat_id,dish.position)

func plate(i: int,place) -> Node3D:
	if i==3:
		return super(1,place)
	var glass := Node3D.new()
	place.add_child(glass)
	_glass(i)
	_commit_merged(glass)
	if place==self:
		for child in glass.get_children():
			child.layers = INDOORS
	return glass

func _glass(i: int) -> void:
	drum(Vector3.ZERO,0.121,0.121,0.012,IVORY,16)
	if i==1:
		drum(Vector3.UP*0.015,0.018,0.015,0.115,0xafdae0,10)
		drum(Vector3.UP*0.117,0.033,0.089,0.094,0x851531,14)
		drum(Vector3.UP*0.21,0.09,0.08,0.039,0xc0e3e3,14)
	else:
		drum(Vector3.UP*0.013,0.06,0.081,0.22,0xe68c1f if i==0 else 0x722e1e,14)
		drum(Vector3.UP*0.233,0.084,0.082,0.038 if i==0 else 0.009,IVORY,14)
		if i==2:
			bar(Vector3(0,0.22,0),Vector3(-0.066,0.345,0.03),0.012,0.012,0xe56651)
			slab(oval(0.063,0.248,0.046,0.046,12),0.018,0.019,0xf6c84a)

func _neon(key: String,tint: int,power: float) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(tint)
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = power
	_mats[key] = m

func _hall() -> void:
	_neon("miel",AMBER,1.45)
	_neon("menta",0x41e7c9,1.5)
	_neon("coral",0xff554b,1.7)
	_mats["alfombra"] = W._tmat(0x273342,"asphalt",1.3)
	_mats["baldosa"] = W._tmat(0xd0b398,"pavement",2.32)
	box(-HALF,-0.165,0,HALF*2,0.165,D,"baldosa")
	box(0.262,0.002,0,HALF-0.263,0.012,D,"alfombra")
	box(0.218,0.005,0,0.059,0.016,D,BRASS)
	box(-HALF,TALL,0,HALF*2,0.15,D,0x382a2a)
	for z in [-0.082,D+0.082]:
		_block(Vector3(0,TALL/2,z),Vector3(HALF*2,TALL,0.164),NAVY)
	for s in [-1,1]:
		var color := WALL if s<0 else NAVY
		_block(Vector3(s*(HALF+0.082),TALL/2,D/2),Vector3(0.164,TALL,D),color)
		_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(s*HALF,0,D/2))
		box(-D/2,0,0.006,D,1.05,0.063,FRAME if s<0 else GREEN)
		box(-D/2,1.054,0.011,D,0.068,0.092,BRASS)
		for j in 17:
			box(-6.07+j*0.75,0.03,0.074,0.048,1.012,0.025,OAK if s<0 else SLATE)
		box(-D/2,3.55,0.023,D,0.054,0.085,"miel" if s<0 else "menta")
		if s<0:
			_match()
		else:
			_sign("A R C A D E",Vector3(0,3.07,0.092),72,0x87fbe6,0.0065)
			for i in 7:
				var x := 3.03+i*0.34
				bar(Vector3(x,2.77,0.07),Vector3(x+0.39,3.32,0.07),0.155,0.044,"coral" if i%2 else "menta")
		home()
	# Glazed street doors.
	box(-1.16,0,0.017,2.32,2.61,0.123,FRAME)
	for s in [-1,1]:
		cbox(Vector3(0.54*s,1.32,0.158),Vector3(1.014,2.36,0.068),0x466471)
		cbox(Vector3(0.54*s,0.58,0.196),Vector3(1.019,0.858,0.058),OAK)
		cbox(Vector3(0.14*s,1.239,0.221),Vector3(0.056,0.49,0.064),BRASS)
	cbox(Vector3(0,2.896,0.062),Vector3(1.51,0.409,0.1),GREEN)
	_sign("SALIDA",Vector3(0,2.89,0.136),52,LINEN,0.00473)
	for z in [1.73,4.52,8.57,12.12]:
		cbox(Vector3(0,3.814,z),Vector3(2*HALF,0.257,0.191),FRAME)
		for side in [-1,1]:
			cbox(Vector3(3.84*side,3.67,z),Vector3(7.42,0.068,0.105),"menta" if side==1 else "miel")
	for z in [2.91,6.45,10.44]:
		for x in [-4.18,3.93]:
			var light := OmniLight3D.new()
			light.position = Vector3(x,2.91,z)
			light.light_cull_mask = INDOORS
			light.light_color = Parts.col(0xffdb9c if x<0 else 0x96edff)
			light.light_energy = 1.21
			light.omni_range = 6.7
			light.omni_attenuation = 0.56
			light.shadow_enabled = false
			add_child(light)
			if x<0:
				drum(Vector3(x,3.1,z),0.018,0.018,0.86,IRONWORK,8)
				drum(Vector3(x,2.91,z),0.48,0.12,0.329,VELVET,16)
				drum(Vector3(x,2.882,z),0.452,0.459,0.041,"miel",16)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(3.79,0,D))
	cbox(Vector3(0,2.963,0.066),Vector3(7.48,1.09,0.111),GREEN)
	for y in [2.442,3.489]:
		cbox(Vector3(0,y,0.135),Vector3(7.49,0.047,0.046),"menta")
	_sign("EL PELOTAZO",Vector3(0,2.978,0.153),94,AMBER,0.0071)
	for s in [-1,1]:
		_sign("★",Vector3(s*3.017,2.971,0.16),72,IVORY,0.0068)
	home()

func _match() -> void:
	# Wall-mounted television between the two framed shirts.
	cbox(Vector3(0,2.296,0.104),Vector3(3.61,2.08,0.131),0x151720)
	cbox(Vector3(0,2.296,0.171),Vector3(3.48,1.954,0.044),NAVY)
	for i in 12:
		cbox(Vector3(-1.584+0.288*i,2.29,0.195),Vector3(0.288,1.88,0.008),0x21775d if i%2 else 0x226c54)
	for s in [-1,1]:
		cbox(Vector3(0,2.29+s*0.85,0.206),Vector3(3.23,0.018,0.009),IVORY)
		cbox(Vector3(1.61*s,2.29,0.206),Vector3(0.018,1.69,0.009),IVORY)
		cbox(Vector3(1.18*s,2.29,0.206),Vector3(0.017,0.81,0.009),IVORY)
		for k in [-1,1]:
			cbox(Vector3(1.395*s,2.29+0.41*k,0.206),Vector3(0.44,0.018,0.009),IVORY)
	cbox(Vector3(0,2.29,0.205),Vector3(0.017,1.68,0.009),IVORY)
	cbox(Vector3(-0.2,2.45,0.219),Vector3(2.13,0.58,0.018),NAVY)
	cbox(Vector3(1.04,2.45,0.219),Vector3(0.51,0.58,0.018),"coral")
	_sign("PELOTAZO",Vector3(-0.203,2.46,0.24),72,IVORY,0.00431)
	_sign("TV",Vector3(1.044,2.46,0.24),66,IVORY,0.00415)
	cbox(Vector3(0,1.889,0.219),Vector3(2.52,0.326,0.018),NAVY)
	_sign(Loc.t("pr_tv_day"),Vector3(0,1.89,0.24),52,0x7affdd,0.00368)
	cbox(Vector3(1.58,1.29,0.174),Vector3(0.081,0.021,0.025),"coral")
	for s in [-1,1]:
		var x: float = 3.32*s
		cbox(Vector3(x,2.29,0.081),Vector3(1.69,1.92,0.093),OAK)
		cbox(Vector3(x,2.29,0.144),Vector3(1.59,1.83,0.059),IVORY)
		cbox(Vector3(x,2.27,0.195),Vector3(0.817,1.25,0.054),VELVET if s<0 else GREEN)
		for k in [-1,1]:
			bar(Vector3(x+k*0.32,2.747,0.191),Vector3(x+k*0.671,2.481,0.191),0.32,0.084,VELVET if s<0 else GREEN)
		_sign("9" if s<0 else "10",Vector3(x,2.289,0.254),72,IVORY,0.008)

func _counter() -> void:
	_block(Vector3(-3.52,0.505,10.127),Vector3(6.142,1.01,0.864),GREEN)
	box(-6.713,1.011,9.578,6.386,0.083,1.084,FRAME)
	cbox(Vector3(-3.52,0.995,9.628),Vector3(6.34,0.045,0.07),"miel")
	for i in 29:
		box(-6.48+i*0.211,0.063,9.645,0.091,0.85,0.066,OAK)
	bar(Vector3(-6.38,0.18,9.43),Vector3(-0.57,0.18,9.43),0.056,0.056,BRASS)
	for i in 5:
		cbox(Vector3(-6.37+i*1.445,0.18,9.57),Vector3(0.049,0.047,0.282),BRASS)
	# Brass taps, rubber drip tray and frosted pint glasses.
	for x in [-1.47,-1.075,-0.68]:
		drum(Vector3(x,1.099,10.293),0.102,0.091,0.509,BRASS,10)
		bar(Vector3(x,1.525,10.206),Vector3(x,1.525,9.979),0.075,0.063,IRONWORK)
		drum(Vector3(x,1.541,10.031),0.031,0.054,0.17,VELVET,8)
	box(-1.688,1.099,10.014,1.281,0.028,0.105,IRON)
	for i in 6:
		drum(Vector3(-6.45+i*0.21,1.1,10.261),0.062,0.083,0.194,0xb5d2cd,10)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(-3.52,0,D))
	cbox(Vector3(0,2.203,0.076),Vector3(4.05,2.64,0.112),OAK)
	cbox(Vector3(0,2.203,0.15),Vector3(3.89,2.47,0.069),GREEN)
	_sign("La Prórroga",Vector3(0,3.064,0.213),78,IVORY,0.0079,false,LETTER)
	for i in dishes.size():
		var name_line: String = Loc.t(dishes[i])
		var w := _letra().get_string_size(name_line,HORIZONTAL_ALIGNMENT_LEFT,-1,50).x
		_sign(name_line,Vector3(-0.414,2.49-i*0.386,0.214),50,LINEN,minf(0.0053,2.59/w),false,_letra())
		_sign("%d €"%prices[i],Vector3(1.36,2.49-i*0.386,0.214),50,AMBER,0.005)
	for s in [-1,1]:
		for j in 4:
			var y := 0.678+j*0.701
			cbox(Vector3(s*2.965,y,0.215),Vector3(1.66,0.094,0.406),OAK)
			cbox(Vector3(s*2.965,y-0.032,0.432),Vector3(1.626,0.022,0.025),"miel")
			for i in 6:
				var b := Vector3(s*2.965+i*0.247-0.616,y+0.051,0.274)
				var tint: int = [0x377657,0x943638,0x496a32,0xb6742e][(i+j)%4]
				drum(b,0.083,0.074,0.343,tint,8)
				drum(b+Vector3.UP*0.335,0.054,0.029,0.147,tint,8)
				drum(b+Vector3.UP*0.1,0.087,0.084,0.135,IVORY,8)
	home()
