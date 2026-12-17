extends RefCounted
## Both service windows share the town's choice bubble and the same till.
const Chara := preload("res://scripts/chara.gd")
const Parts := preload("res://scripts/parts.gd")
const GOODS := ["polo","cone","sandwich","fries","lemon","water"]
const PRICES := [1,2,3,4,2,1]
const DRINK := 4
const WHITE := 0xfff8db
const RED := 0xd93e2e
const BLUE := 0x126b94
const YELLOW := 0xffc33e
var G
var pool
var clerk
var display: Node3D
var _menu = null
var _snack: Node3D
var _timer := 0.0
var _time := 0.0
var _item := -1

func begin(game,site) -> void:
	G = game
	pool = site
	if clerk==null:
		clerk = Chara.new()
		clerk.merge_ok = true
		clerk.setup({"shirt":0x138578,"skin":0xe5ac7e,"hair":0x4a2d21,"hair_style":1,"eyes":0,
			"hat":"cap","hat_color":WHITE,"top":0,"shoes":BLUE,"brows":0,"lashes":1})
		clerk.collision_layer = 0
		clerk.collision_mask = 0
		pool.add_child(clerk)
		clerk.position = Vector3(-27.09,0.43,-12.1)
		clerk.h = PI/2
		clerk.sync()
		display = Node3D.new()
		pool.add_child(display)
		for k in GOODS.size():
			var dish := model(k)
			display.add_child(dish)
			dish.position = Vector3(-26.48,1.14,-13.18+0.433*k)
			if k in [0,1]:
				_piece(pool,"cyl",BLUE,dish.position+Vector3.UP*0.039,Vector3(0.083,0.078,0.083))
	clerk.visible = serving()
	display.visible = clerk.visible

func finish() -> void:
	_clear()
	_menu = null
	G = null
	pool = null

func serving() -> bool:
	return G!=null and pool.shown and pool.taquilla.bathing(G)

func near(q: Vector2) -> bool:
	return (Rect2(-27.6,-13.9,2.84,3.54).has_point(q) or Rect2(-28.0,-8.05,2.08,3.7).has_point(q))

func order() -> void:
	if not serving() or not near(pool.bath._at()):
		return
	var before: String = G.phase
	var choices := []
	for i in GOODS.size():
		var label: String = Loc.t("snack_"+GOODS[i])+"  ·  "+str(PRICES[i])+" €"
		choices.append([label,_pay.bind(i,before) if G.money>=PRICES[i] else Callable()])
	choices.append([Loc.t("snack_back"),_pay.bind(-1,before)])
	var kid = G.named.get("nino_negro")
	var line := "snack_offer"
	if G.money<1:
		line = "snack_empty"
	elif kid!=null and not kid.away and pool.contains(kid.p):
		line = "snack_boy"
	elif G.raining:
		line = "snack_rain"
	pool.visitors.quiet_terrace()
	G.ask(null,Loc.t("snack_name"),Loc.t(line)%G.money,choices)
	_menu = G._ask

func _pay(index: int,phase: String) -> void:
	if G==null or _menu==null:
		return
	_menu = null
	G.phase = phase
	if index<0 or not serving() or G.inside_of!=pool or not near(pool.bath._at()) or G.money<PRICES[index]:
		return
	_clear()
	G.money -= PRICES[index]
	G._refresh_counts()
	if index<DRINK:
		G.comida.eat()
		pool.bath.refit()
	else:
		Sfx.noise(0.18,-25.0)
		G.hud.toast(Loc.t("snack_cold"),2.6)
	_item = index
	_snack = model(index)
	G.player.inner.add_child(_snack)
	_timer = 5.2

func _clear() -> void:
	if is_instance_valid(_snack):
		_snack.queue_free()
	_snack = null
	_timer = 0

func tick(dt: float) -> void:
	_time += dt
	clerk.visible = serving()
	display.visible = clerk.visible
	if clerk.visible:
		clerk.anim(false,dt,0)
		clerk.neck.rotation.y = clampf((pool.bath._at().y+12.1)*-0.18,-0.65,0.65)
		clerk._hr.position = Vector3(0.39,0.89+0.065*sin(_time*2.7),0.38)
		clerk._hl.position = Vector3(-0.41,0.8,0.38)
		var sel: int = _menu.sel if _menu!=null and is_same(_menu,G._ask) else -1
		for i in GOODS.size():
			var dish := display.get_child(i) as Node3D
			dish.position.y = 1.14+(0.13+0.018*sin(_time*5) if i==sel else 0.0)
	if _timer<=0 or G.paused:
		return
	var c = G.player
	if not is_instance_valid(_snack) or pool.bath.basin>=0 or pool.bath.resting or not G.sitting.is_empty() or G.comida.down() or c.phone:
		_clear()
		return
	_timer -= dt
	if _timer<=0:
		_clear()
		return
	var bite := pow(maxf(0,sin((5.2-_timer)*3.3)),3)
	var flat := _item in [2,3]
	var at := Vector3(0.1 if flat else 0.41,0.73,0.49).lerp(Vector3(0.13,0.97 if flat else 0.77,0.66),bite)
	_snack.position = at
	c._hr.position = at+Vector3(0.16 if flat else 0.057,-0.044 if flat else 0.08,-0.04)
	if flat:
		c._hl.position = at+Vector3(-0.18,-0.036,-0.02)

static func _piece(parent,shape: String,col: int,at: Vector3,size: Vector3) -> MeshInstance3D:
	var part := Parts.part(shape,col,at,size)
	parent.add_child(part)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part

static func model(i: int) -> Node3D:
	var d := Node3D.new()
	d.name = GOODS[i]
	match i:
		0:
			_piece(d,"box",0xdba166,Vector3(0,0.084,0),Vector3(0.024,0.168,0.042))
			_piece(d,"box",0xf05141,Vector3(0,0.24,0),Vector3(0.09,0.19,0.154))
			_piece(d,"ball",0xf05141,Vector3(0,0.336,0),Vector3(0.046,0.046,0.077))
			_piece(d,"box",0xff8b46,Vector3(0,0.17,0),Vector3(0.091,0.08,0.155))
		1:
			_piece(d,"cone",0xe09446,Vector3(0,0.126,0),Vector3(0.104,0.25,0.104)).rotation.x = PI
			_piece(d,"ball",0xff93ad,Vector3(0,0.264,0),Vector3.ONE*0.119)
			_piece(d,"ball",WHITE,Vector3(0,0.378,0),Vector3.ONE*0.095)
			_piece(d,"ball",RED,Vector3(0.016,0.466,0),Vector3.ONE*0.035)
		2:
			for k in 3:
				_piece(d,"ball",[0xc98038,0xf0b132,0xf2ab50][k],Vector3(0,0.048+0.055*k,0),Vector3(0.148,0.049,0.203))
			for z in [-0.085,0.025,0.13]:
				_piece(d,"box",WHITE,Vector3(0,0.202,z),Vector3(0.135,0.011,0.021)).rotation.y = -0.5
		3:
			_piece(d,"cyl",WHITE,Vector3(0,0.045,0),Vector3(0.175,0.09,0.175))
			_piece(d,"cyl",RED,Vector3(0,0.05,0),Vector3(0.177,0.028,0.177))
			for k in 12:
				var a := k*2.4
				var fry := _piece(d,"box",YELLOW,Vector3(0.116*cos(a),0.118,0.116*sin(a)),Vector3(0.04,0.14+0.065*sin(k),0.039))
				fry.rotation = Vector3(0.45*sin(a),0,-0.45*cos(a))
			for k in 4:
				_piece(d,"cyl",0xb44832,Vector3(0.06*cos(k*1.6),0.125,0.06*sin(k*1.6)),Vector3(0.04,0.097,0.04)).rotation.x = 0.58*k
		4:
			_piece(d,"cyl",YELLOW,Vector3(0,0.134,0),Vector3(0.105,0.265,0.105))
			_piece(d,"cyl",WHITE,Vector3(0,0.266,0),Vector3(0.116,0.026,0.116))
			_piece(d,"cyl",RED,Vector3(0.024,0.33,0),Vector3(0.012,0.162,0.012)).rotation.z = 0.28
		5:
			_piece(d,"cyl",0x6ac9e4,Vector3(0,0.143,0),Vector3(0.076,0.286,0.076))
			_piece(d,"ball",0x6ac9e4,Vector3(0,0.28,0),Vector3(0.076,0.068,0.076))
			_piece(d,"cyl",WHITE,Vector3(0,0.15,0),Vector3(0.078,0.103,0.078))
			_piece(d,"cyl",BLUE,Vector3(0,0.352,0),Vector3(0.044,0.05,0.044))
	Parts.merge_under(d,[],true)
	return d
