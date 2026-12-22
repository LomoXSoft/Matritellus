extends "res://scripts/parcela.gd"
## The machines share the existing minigames and their records. These
## cabinets are local to the bar, separate from the tournament's scene.
const Cabinet = preload("res://scripts/maquinas_bar.gd")
const Bus = preload("res://scripts/ultimo_bus.gd")
const Hall = preload("res://scripts/recress_sala.gd")
const Wheel = preload("res://scripts/prorroga_ruleta.gd")
const PLAY := ["TOKKEN 9","Hit The VIP","LADRILLAZO","CANASTÓN","SUPER RACING HD"]
const WHEEL_AT := Vector2(3.12,7.05)
const GOLD := 0xd6a253
const WOOD := 0x502630
const FELT := 0x0d634f
const DARK := 0x161b29
var host
var G
var cabinets := []
var pads: Array[Vector2] = []
var wheel
var tv
var art

func build(room) -> void:
	host = room
	W = room.W
	G = room.G
	room.add_child(self)
	name = "ElPelotazo"
	for i in Cabinet.NAMES.size():
		var machine = Bus.new() if i==3 else Cabinet.new()
		machine.with_tobacco = i==3
		machine.build(room,i,Vector2(6.31-i*1.35,12.28),PI)
		cabinets.append(machine)
	_arcade()
	_roulette()
	_commit()
	for m in find_children("*","VisualInstance3D",true,false):
		m.layers = room.INDOORS
	wheel = Wheel.new()
	wheel.setup(self)
	tv = preload("res://scripts/prorroga_tv.gd").new()
	tv.setup(room)

func _arcade() -> void:
	# Use an independent builder to avoid changing the Galaxy hall's models,
	# screen list, prizes or unlock state when entering this room.
	art = Hall.new()
	add_child(art)
	art._fights = load(Hall.FIGHTS_PATH)
	var rng := RandomNumberGenerator.new()
	rng.seed = 715
	for i in 3:
		var z := 3.04+i*1.54
		var model: String = ["final","neon_negra","estrellas"][i]
		var n := Node3D.new()
		n.transform = Transform3D(Basis(Vector3.UP,-PI/2),Vector3(7.05,0,z))
		art.add_child(n)
		art._cabinet_scenes[model] = load(Hall.MODELS+model+".glb")
		art._machine(n,model,rng,i==1,i==2)
		host.solid(n.position+Vector3.UP*0.94,Vector3(0.94,1.9,1.26 if i==0 else 0.83))
		pads.append(Vector2(5.96,z))
	art._cabinet_scenes.clear()
	var basket := _extra("canasta",Vector3(6.19,0,1.17),-PI/2,Vector3(0.96,2.52,2.52))
	art._box(basket,0x60271c,Vector3(0,2.75,-1.05),Vector3(1.69,0.44,0.093))
	art._lit_words(basket,"CANASTÓN",Vector3(0,2.76,-0.98),0.226,1.53,0xffedb5,0x5a1e08,0xff8a3d,false)
	pads.append(Vector2(4.32,1.17))
	var drive := Transform3D(Basis(Vector3.UP,-PI/2),Vector3(7.19,0,8.35))
	art.driving_cabinet(art,drive)
	host.solid(Vector3(7.17,0.92,8.35),Vector3(0.76,1.84,1.13))
	host.solid(Vector3(5.84,0.51,8.35),Vector3(0.75,1.05,0.64))
	pads.append(Vector2(5.04,8.35))
	# Same decorative machines as in Galaxy Recress.
	_extra("gancho",Vector3(-2.31,0,0.97),0,Vector3(1.22,1.91,1.37))
	var pistols := _extra("pistolas",Vector3(-6.48,0,0.94),0,Vector3(1.58,2.12,1.31))
	for side in [-1,1]:
		var m = art._screen(pistols,Vector3(side*0.36,1.29,0.03),Vector2(0.62,0.4),0.0,11.0+side)
		m.set_shader_parameter("on",1.0)
		pistols.get_child(-1).rotation.x = 0
	_extra("hockey",Vector3(2.81,0,3.54),0,Vector3(1.49,0.99,0.84))

func _extra(id: String,p: Vector3,turn: float,size_m: Vector3) -> Node3D:
	var scene: PackedScene = load(Hall.MODELS+id+".glb")
	var n := scene.instantiate() as Node3D
	art.add_child(n)
	n.position = p
	n.rotation.y = turn
	host.solid(p+Vector3.UP*size_m.y*0.5,size_m,turn)
	return n

func _roulette() -> void:
	_xf.origin = Vector3(WHEEL_AT.x,0,WHEEL_AT.y)
	host.solid(_xf.origin+Vector3.UP*0.52,Vector3(2.94,1.04,1.59))
	cbox(Vector3(0,0.52,0),Vector3(2.47,0.98,1.28),WOOD)
	cbox(Vector3(0,0.14,0),Vector3(2.56,0.125,1.35),GOLD)
	cbox(Vector3(0,0.91,0),Vector3(2.91,0.18,1.55),WOOD)
	cbox(Vector3(0,1.012,0),Vector3(2.84,0.047,1.49),FELT)
	for s in [-1,1]:
		cbox(Vector3(0,1.037,s*0.769),Vector3(3.04,0.123,0.102),WOOD)
		cbox(Vector3(s*1.47,1.042,0),Vector3(0.105,0.132,1.44),WOOD)
	var p := Vector3(0.696,1.032,0)
	drum(p,0.632,0.682,0.121,WOOD,48)
	drum(p+Vector3.UP*0.118,0.665,0.641,0.04,GOLD,48)
	drum(p+Vector3.UP*0.153,0.615,0.615,0.023,DARK,48)
	# Zero spans all three rows. The remaining squares follow the felt,
	# not the alternating red/black pocket order on the wheel.
	cbox(Vector3(-1.302,1.048,0),Vector3(0.126,0.026,0.688),0x169b69)
	for i in 37:
		var a := i*TAU/37
		var u := Vector3(cos(a),0,sin(a))
		var ink := FELT if i==0 else (0xdd3434 if i%2 else 0x262332)
		bar(p+u*0.392+Vector3.UP*0.19,p+u*0.596+Vector3.UP*0.19,0.078,0.03,ink)
		var number: int = Wheel.WHEEL[i]
		if number>0:
			cbox(Vector3(-1.168+((number-1)/3)*0.112,1.048,((number-1)%3-1)*0.236),Vector3(0.103,0.026,0.214),ink)
	drum(p+Vector3.UP*0.18,0.367,0.059,0.13,WOOD,34)
	drum(p+Vector3.UP*0.286,0.04,0.04,0.144,GOLD,10)
	for s in [-1,1]:
		bar(p+Vector3(-0.174,0.387,s*0.174),p+Vector3(0.174,0.387,-s*0.174),0.031,0.032,GOLD)
	ball(p+Vector3(0.12,0.24,0.478),0.038,0xfffedd)
	for i in 4:
		drum(Vector3(-1.12+i*0.194,1.035,-0.537),0.074,0.074,0.061+i%3*0.044,[0xffd752,0x4077c2,0xdf342c,0xeeeece][i],12)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(WHEEL_AT.x,0,WHEEL_AT.y-0.647))
	cbox(Vector3(0,0.526,0.029),Vector3(1.98,0.408,0.069),GOLD)
	cbox(Vector3(0,0.526,0.076),Vector3(1.913,0.357,0.038),FELT)
	_sign("RULETA   ·   1 €",Vector3(0,0.532,0.119),56,0xffdb94,0.00354)
	home()

func _available() -> bool:
	return host.open and G.inside_of==host and G.indoors and G.sitting.is_empty() and G.in_car==null

func at_wheel() -> bool:
	var q: Vector2 = (G.player.p-host.origin-WHEEL_AT).abs()
	return _available() and q.x<2.15 and q.y<1.53

func _pad() -> int:
	var p: Vector2 = G.player.p-host.origin
	var nearest := -1
	var dist := 1.06
	for i in pads.size():
		var d := p.distance_squared_to(pads[i])
		if d<dist:
			dist = d
			nearest = i
	return nearest

func prompt() -> String:
	if not _available() or G.phase not in ["free","play"] or G.dlg!=null:
		return ""
	if tv.near():
		return Loc.t("pr_tv_watch")
	for m in cabinets:
		if m.near()>=0:
			return m.prompt()
	var i := _pad()
	if i==3:
		return Loc.t("p_canaston")
	if i>=0:
		return Loc.t("maq_play")%PLAY[i]
	return Loc.t("maq_play")%Loc.t("pr_wheel") if at_wheel() else ""

func interact() -> bool:
	if not _available() or G.phase not in ["free","play"] or G.dlg!=null or G._ask!=null:
		return false
	if tv.near():
		tv.begin()
		return true
	for m in cabinets:
		if m.interact():
			return true
	match _pad():
		0: G.recress.free_play(G.player.p)
		1:
			G._mg = {"p":G.player.p,"indoors":true,"phase":G.phase,"heading":G.player.h,
				"yaw":G.cam_yaw,"eye":G.cam_pos,"look":G.cam_look}
			G._start_boxing(G._minigame_over)
		2: G.ladrillazo.start(true)
		3: G.canaston.start(true)
		4: G.rally.start(true)
		_:
			if not at_wheel():
				return false
			wheel.begin()
	return true

func reset() -> void:
	for m in cabinets:
		m.reset()
	wheel.reset()
	tv.stop()

func _exit_tree() -> void:
	if is_instance_valid(tv):
		tv.queue_free()
	if is_instance_valid(wheel):
		wheel.queue_free()
