extends "res://scripts/trasgo_mesas.gd"
## Dining room, order bubble and meals served at either side of the door.
const ORIGIN := Vector2(2370,-1460)
var origin := ORIGIN
const HALF := 7.72
const D := 12.45
const TALL := 3.94
const INDOORS := 1<<10
const OAK := 0x7b4731
const FRAME := 0x503428
const BRASS := 0xc7964c
const WALL := 0xefe1c9
var dishes := ["tostada","migas","pisto","carrillada"]
var prices := [2,6,7,11]
const BAR := Rect2(-6.48,7.88,6.11,1.93)
var bar_key := "tr_bar"
var menu_key := "tr_menu"
var guest_key := "tr_lunch"
var outdoor_key := "tr_sun"
var uniform := 0x812d39
var staff_looks := {}
var dining_name := "ComedorTrasgo"
var machine_type := 1
var cabinet_script: Script = preload("res://scripts/maquinas_bar.gd")
var cabinet_spot := Vector2(-7.59,5.02)
var cabinet_angle := PI/2
var maquinas_bar
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var open := false
var enter_key := "tr_enter"
var closed_key := "tr_closed"
var site: Dictionary
var radius2: float
var terrace
var G
var dish: Node3D
var dish_left := 0.0
var pending

func build(world,at: Vector2,facing: Vector2,outside) -> void:
	W = world
	G = W.get_parent()
	terrace = outside
	service.setup(G,self,self)
	name = dining_name
	in_door = origin+Vector2(0,0.45)
	in_spawn = origin+Vector2(0,2.41)
	door_out = at
	out_spawn = at+facing*1.904
	out_h = atan2(facing.x,facing.y)
	var floor_area := PackedVector2Array([Vector2(-8,-1),Vector2(8,-1),Vector2(8,13),Vector2(-8,13)])
	level = MapData.height(origin)
	for p in floor_area:
		level = maxf(level,MapData.height(origin+p))
	level += 0.21
	position = Vector3(origin.x,level,origin.y)
	W.add_child(self)
	site = _poly_deck(floor_area,level)
	radius2 = site.r2
	visible = false
	set_process(false)

## Run just the area the player can see. Keep a margin at the
## activation boundary so walking past does not repeatedly rebuild a crowd.
func update_service(dt: float) -> void:
	if G.get("player")==null:
		return
	var outside: bool = open and not G.indoors and G.player.p.distance_squared_to(door_out)<(3600.0 if terrace.service.active else 2500.0)
	var dining: bool = open and visible and G.indoors and G.inside_of==self
	terrace.service.update(outside,dt)
	service.update(dining,dt)

func prepare_visit(on: bool) -> void:
	if visible==on:
		return
	if on:
		if terrace!=null:
			terrace.service.finish()
	else:
		service.finish()
		if maquinas_bar!=null:
			maquinas_bar.reset()
	_clear()
	pending = null
	if body==null:
		_hall()
		_counter()
		for q in [[4.13,2.73],[-4.22,2.73],[4.13,6.42],[-4.22,6.42],[4.13,10.05]]:
			_dining_table(q[0],q[1],true)
		_commit()
		maquinas_bar = cabinet_script.new()
		maquinas_bar.build(self,machine_type,cabinet_spot,cabinet_angle)
		for child in get_children():
			if child is VisualInstance3D:
				child.layers = INDOORS
		MapData.decks.append(site)
	body.collision_layer = 1 if on else 0
	site.r2 = radius2 if on else 0
	visible = on

func _service() -> int:
	if not open or G.in_car!=null or G.comida.faint!=null:
		return -1
	if G.inside_of==self:
		if G.sitting.is_empty():
			return -2 if BAR.has_point(G.player.p-origin) else -1
		return table_for(G.player.p)
	if terrace!=null and not G.indoors and not G.sitting.is_empty():
		return terrace.table_for(G.player.p)
	return -1

func prompt() -> String:
	if G.phase not in ["free","play"] or G.dlg!=null:
		return ""
	var index := _service()
	if index==-1:
		return ""
	return Loc.t("tr_order" if index==-2 else "tr_seated")

func order() -> bool:
	if prompt()=="":
		return false
	var index := _service()
	var ticket := [index,G.inside_of,G.phase]
	var opts := []
	var waiting: bool = service.carrying or (terrace!=null and terrace.service.carrying)
	for i in dishes.size():
		var label: String = Loc.t("tr_"+dishes[i])+"  ·  "+str(prices[i])+" €"
		opts.append([label,_choose.bind(i,ticket) if not waiting and G.money>=prices[i] else Callable()])
	opts.append([Loc.t("tr_back"),_choose.bind(-1,ticket)])
	if index>=0:
		opts.append([Loc.t("tr_up"),_choose.bind(-2,ticket)])
	var line: String = Loc.t("tr_poor" if G.money<prices[0] else menu_key)%G.money
	if waiting:
		line = Loc.t("tr_wait")
	G.ask(null,Loc.t(bar_key if index==-2 else ("tr_room" if G.indoors else "tr_out")),line,opts)
	pending = ticket
	return true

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
	var result: String = G.comida.eat()
	if result=="faint":
		G.stand_up()
		_clear()
		return
	_serve(i,ticket[0])

func _serve(i: int,index: int) -> void:
	_clear()
	var place = self if G.inside_of==self else terrace
	var point: Vector2 = Vector2(clampf(G.player.p.x-origin.x,-6,-0.87),10.02) if index==-2 else place.tables[index]
	dish = plate(i,place)
	dish.position = Vector3(point.x,1.097 if index==-2 else 0.873,point.y)
	dish_left = 6.5
	set_process(true)
	place.service.deliver(index,dish.position)

func plate(i: int,place) -> Node3D:
	var food := Node3D.new()
	place.add_child(food)
	drum(Vector3.ZERO,0.189,0.226,0.03,LINEN,16)
	drum(Vector3.UP*0.032,0.198,0.204,0.009,0x468187,16)
	drum(Vector3.UP*0.042,0.181,0.181,0.009,LINEN,16)
	_food(i)
	_commit_merged(food)
	if place==self:
		for m in food.get_children():
			if m is VisualInstance3D:
				m.layers = INDOORS
	return food

func _food(i: int) -> void:
	match i:
		0:
			for z in [-0.06,0.06]:
				box(-0.141,0.058,z-0.049,0.282,0.046,0.098,0xb36a2f)
				box(-0.119,0.106,z-0.037,0.238,0.014,0.074,0xe29d3b)
		1,2:
			drum(Vector3.UP*0.052,0.151,0.16,0.051,0xcf8732 if i==1 else 0xbb3e21,13)
			for k in 8:
				ball(Vector3(cos(k*0.79)*0.111,0.109,sin(k*0.79)*0.111),0.035,[LEAF,0xe1b93f,0x943921][k%3],0.7,7,4)
			if i==2:
				drum(Vector3.UP*0.146,0.104,0.097,0.015,LINEN,12)
				ball(Vector3.UP*0.17,0.047,0xffac20,0.61,8,4)
		3:
			for s in [-1,1]:
				ball(Vector3(-0.045,0.08,s*0.076),0.092,0x853f26,0.63,9,5)
			for k in 4:
				box(0.048+k*0.024,0.055,-0.097+k*0.014,0.021,0.049,0.17,0xe4b048)

func _clear() -> void:
	service.cancel()
	if terrace!=null:
		terrace.service.cancel()
	if is_instance_valid(dish):
		dish.queue_free()
	dish = null
	set_process(false)

func _process(dt: float) -> void:
	if G.paused or G.menu.visible or service.carrying or (terrace!=null and terrace.service.carrying):
		return
	dish_left -= dt
	if dish_left<=0:
		_clear()

func _block(mid: Vector3,size: Vector3,key) -> void:
	cbox(mid,size,key)
	solid(mid,size)

func _hall() -> void:
	box(-HALF,-0.14,0,HALF*2,0.14,D,"granite")
	box(-HALF,TALL,0,HALF*2,0.157,D,LINEN)
	for z in [-0.081,D+0.081]:
		_block(Vector3(0,TALL/2,z),Vector3(HALF*2,TALL,0.162),WALL)
	for s in [-1,1]:
		var x: float = HALF*s
		_block(Vector3(x+s*0.081,TALL/2,D/2),Vector3(0.162,TALL,D),WALL)
		box(x-0.032,0,-0.017,0.064,1.013,D+0.034,OAK)
		box(x-0.069,1.029,-0.041,0.138,0.095,D+0.082,HONEY)
		for j in 4:
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(x,0,1.651+3.031*j))
			if s==1:
				box(-1.107,1.247,0.014,2.214,1.965,0.088,FRAME)
				box(-1.02,1.33,0.11,2.04,1.791,0.03,0xb3d6e0)
				box(-1.01,1.339,0.161,2.02,0.581,0.041,0xd7b56f)
				if j==1:
					_mill(0.391,1.821,0.221,0.689)
				for k in 3:
					var px := -0.81+0.621*k+0.057*j
					if j==1 and k==2:
						continue
					box(px-0.037,1.535,0.228,0.074,0.397,0.051,FRAME)
					slab(oval(px,1.959+0.067*((j+k)%3),0.324,0.343,10),0.284,0.02,[0x728442,0x788f56,0x4e764b][(j+k)%3])
				box(-1.124,1.21,0.08,2.248,0.091,0.354,OAK)
				box(-0.041,1.324,0.366,0.082,1.803,0.064,SILVER_FRAME)
				for side in [-1,1]:
					for k in 4:
						box(side*(0.801+k*0.111)-0.07,1.17,0.386+k%2*0.076,0.136,2.08,0.075,WINE if k%2 else 0x732f34)
				box(-1.268,3.257,0.322,2.536,0.074,0.16,BRASS)
			elif j<3 and j!=1:
				_picture()
			home()
	box(-1.238,0,0.014,2.476,2.552,0.071,IRONWORK)
	for x in [-1.128,0.057]:
		box(x,0.12,0.092,1.071,2.27,0.036,0x7599a3)
		box(x,1.012,0.144,1.071,0.072,0.044,SILVER_FRAME)
	_sign("SALIDA",Vector3(0,2.91,0.093),50,LEAF,0.0061)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(4.13,0,D))
	_picture()
	home()
	for z in [2.73,6.42,10.05]:
		box(-HALF-0.032,TALL-0.222,z-0.145,HALF*2+0.064,0.229,0.29,FRAME)
		for x in [-4.18,4.13]:
			drum(Vector3(x,3.089,z),0.02,0.02,0.648,IRONWORK,8)
			drum(Vector3(x,2.871,z),0.369,0.108,0.286,BRASS,12)
			drum(Vector3(x,2.808,z),0.335,0.335,0.062,"foco",12)
			var bulb := OmniLight3D.new()
			bulb.position = Vector3(x,2.711,z)
			bulb.light_cull_mask = INDOORS
			bulb.light_color = Parts.col(0xffdfae)
			bulb.light_energy = 0.91
			bulb.omni_range = 6.81
			bulb.omni_attenuation = 0.58
			bulb.shadow_enabled = false
			add_child(bulb)

const SILVER_FRAME := 0xe7ded1

func _mill(x: float,y: float,z: float,k: float) -> void:
	box(x-0.191*k,y,z,0.382*k,0.622*k,0.025,LINEN)
	tri(Vector3(x-0.24*k,y+0.63*k,z+0.03),Vector3(x+0.24*k,y+0.63*k,z+0.03),Vector3(x,y+0.912*k,z+0.03),SLATE,Vector3.BACK)
	for i in 4:
		var dir := Vector3(cos(0.672+i*PI/2),sin(0.672+i*PI/2),0)
		var p := Vector3(x,y+0.583*k,z+0.062)
		bar(p,p+dir*0.45*k,0.047*k,0.044*k,FRAME)

func _picture() -> void:
	box(-1.241,1.33,0.021,2.482,1.724,0.059,FRAME)
	box(-1.15,1.422,0.094,2.3,1.54,0.029,0xe69865)
	box(-1.145,1.427,0.134,2.29,0.592,0.021,0xaf6939)
	slab(oval(-0.665,2.483,0.283,0.283),0.168,0.025,0xffd685)
	_mill(0.384,1.754,0.183,1.134)
	_mill(-0.397,1.885,0.213,0.649)

func _counter() -> void:
	_block(Vector3(-3.52,0.506,10.127),Vector3(6.142,1.012,0.864),OAK)
	box(-6.713,1.017,9.578,6.386,0.077,1.084,FRAME)
	for i in 23:
		box(-6.485+i*0.263,0.086,9.653,0.069,0.843,0.073,HONEY)
	for i in 4:
		drum(Vector3(-5.146+0.26*i,1.105,10.062),0.086,0.104,0.159,LINEN,10)
	box(-6.518,1.104,10,1.089,0.605,0.527,SLATE)
	box(-6.391,1.317,9.962,0.842,0.236,0.076,IRONWORK)
	for x in [-6.19,-5.779]:
		drum(Vector3(x,1.154,9.986),0.042,0.059,0.192,BRASS,8)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(-3.521,0,D))
	box(-2.022,1.286,0.064,4.044,2.21,0.078,HONEY)
	box(-1.929,1.38,0.157,3.858,2.031,0.035,0x203b34)
	_sign(terrace.NAME,Vector3(0,3.054,0.212),70,LINEN,0.0069,false,terrace.CURSIVE)
	for i in dishes.size():
		_sign(Loc.t("tr_"+dishes[i])+"    "+str(prices[i])+" €",Vector3(0,2.562-i*0.311,0.212),51,LINEN,0.00431,false,_letra())
	for s in [-1,1]:
		for j in 3:
			var y := 0.871+j*0.766
			box(s*2.854-0.711,y,0.06,1.422,0.076,0.381,OAK)
			for k in 5:
				var p := Vector3(s*2.854-0.531+k*0.265,y+0.086,0.272)
				var col: int = [LEAF,WINE,0x2a5539,0x914726][(j+k)%4]
				drum(p,0.093,0.08,0.347,col,8)
				drum(p+Vector3.UP*0.342,0.06,0.034,0.163,col,8)
				drum(p+Vector3.UP*0.082,0.099,0.095,0.158,LINEN,8)
	home()
