extends "res://scripts/reparto_pizza.gd"
## Jesusa García. Same traffic, legal turns and return route as the pizza riders.
const LOGO = preload("res://assets/correos/corto.png")
const BLUE := 0x174585
const SUN := 0xffcd14
const SALVA := {"shirt":BLUE,"top":4,"hair":null,"brows":2,"skin":0xf3bd93,"build":0.84,"glasses":1,"carro":true,"carro_color":SUN,"carro_dibujo":"liso"}
const CHECHU := {"shirt":BLUE,"top":4,"skin":0xeab38b,"hair":0x301c1b,"hair_style":0,"lashes":1,"brows":1,"shoes":0x132342}
var notices := 0
var slips: Node3D

static func livery(b) -> void:
	b.title = "Correa"
	b.paint = SUN
	b.trim = BLUE
	b.stripe = BLUE
	b.badge.albedo_texture = LOGO

func _init() -> void:
	super(true)
	livery(moto)

func setup(game) -> void:
	var person := Npc.new()
	person.id = "chechu"
	person.name_key = "n_chechu"
	person.display_name = person.shown_name()
	person.voice = "adult_f"
	_setup_round(game,person,moto,CHECHU,["casa","cajal_9","cafe","rosa_5","arcos_12"],"chechu")

	if game:
		rest = Break.new(game,"chechu",CHECHU,Vector2.ZERO)
		rest.dress = features

func _hours() -> bool:
	return G.world.correos.delivery_shift(G.weekday,G.clock)

func _pickup() -> Dictionary:
	var door: Vector2 = G.world.correos.door
	var road := MapData.nearest_road(door)
	if road.is_empty(): return {}
	return {"name":"Correa","road":road.p,"door":door,"segment":road.seg}

func _addresses() -> void:
	super._addresses()
	homes.casa = G.casa.door_out
	homes.cafe = G.places.get("henry",G.places.kiosk).p

# The Agenda, the street and the office use the same uniform, without building a bike for a portrait.
static var _badge: StandardMaterial3D

static func _mark(parent: Node3D,at: Vector3,angles: Vector3,width: float) -> void:
	if _badge==null:
		_badge = StandardMaterial3D.new()
		_badge.albedo_texture = LOGO
		_badge.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_badge.roughness = 0.87
	DeliveryBike.stamp(parent,at,angles,width,_badge)

static func cart(actor) -> void:
	var bag = actor._carro
	for s in [-1,1]:
		_mark(bag,Vector3(0,0.3,-0.02+s*0.125),Vector3(0,0 if s==1 else PI,0),0.29)
		_mark(bag,Vector3(0.159*s,0.31,-0.02),Vector3(0,PI/2*s,0),0.21)

static func uniform(actor,id: String) -> void:
	var front := 0.309 if id=="salva" else 0.36
	actor.inner.add_child(P.part("box",SUN,Vector3(0,0.786,front-0.045),Vector3(0.45,0.126,0.09)))
	_mark(actor.inner,Vector3(0,0.786,front+0.004),Vector3.ZERO,0.32)
	if id=="salva":
		cart(actor)
	else:
		features(actor)

static func features(actor) -> void:
	actor.neck.add_child(P.part("ball",0x502e20,Vector3(0.038,1.485,0.568),Vector3(0.063,0.057,0.054)))
	actor.neck.add_child(P.part("ball",0x301c1b,Vector3(0,1.12,-0.452),Vector3(0.146,0.32,0.136)))

static func postal_portrait(actor,id: String) -> void:
	uniform(actor,id)
	if id=="salva":
		actor.anim(false,0.0,0.0)
		return
	var shell := helmet_on(actor,SUN,BLUE)
	for s in [-1,1]:
		_mark(shell,Vector3(s*0.59,-0.05,0),Vector3(0,s*PI/2,0),0.39)
	_mark(shell,Vector3(0,0.162,0.554),Vector3.ZERO,0.34)

func _dress() -> void:
	postal_portrait(driver,"chechu")
	moto.frame.add_child(parcel)
	parcel.add_child(P.part("box",0xbc8b59,Vector3.ZERO,Vector3(0.39,0.21,0.31)))
	parcel.add_child(P.part("box",0xffedcc,Vector3.ZERO,Vector3(0.084,0.215,0.32)))
	moto._logo(parcel,Vector3(0,0.11,0),Vector3(-PI/2,0,0),0.23)

func _curb(node: int,door: Vector2) -> Vector2:
	# Leave the slips right outside the player's door, even if the junction is farther on.
	if home=="casa":
		var street := MapData.nearest_road(door)
		if not street.is_empty() and node in [street.seg.na,street.seg.nb]:
			return street.p.move_toward(door,1.25)
	return super._curb(node,door)

func leave_notices() -> void:
	if not is_instance_valid(slips):
		slips = Node3D.new()
		add_child(slips)
	slips.global_position = MapData.at(G.casa.door_out,0.07)
	slips.rotation.y = G.casa.out_h
	if notices>=3: return
	var sheet := Node3D.new()
	slips.add_child(sheet)
	sheet.position = Vector3((notices-1)*0.22,notices*0.008,0)
	sheet.rotation.y = 0.18-notices*0.23
	sheet.add_child(P.part("box",0xfff3c9,Vector3.ZERO,Vector3(0.25,0.008,0.35)))
	moto._logo(sheet,Vector3(0,0.007,-0.103),Vector3(-PI/2,0,0),0.22)
	for i in 3:
		sheet.add_child(P.part("box",BLUE,Vector3(0,0.005,i*0.04),Vector3(0.17,0.002,0.009)))
	notices += 1

func clear_notices() -> void:
	notices = 0
	if is_instance_valid(slips):
		slips.queue_free()
		slips = null

func _say_nearby(key: String,pp: Vector2) -> void:
	if key==delivery_key:
		match home:
			"cafe":
				key = "chechu_cafe"
				stop_time = 24
			"casa","rosa_5":
				key = "chechu_aviso"
				stop_time = 7
				if home=="casa":
					leave_notices()
	super._say_nearby(key,pp)

func _handoff() -> void:
	if home=="cafe": return
	if home in ["casa","rosa_5"]:
		parcel.scale = Vector3(0.52,0.04,0.43)
		parcel.position = Vector3(0.54,1.13,-0.41)
		parcel.show()
		_witness_handoff()
	else:
		parcel.scale = Vector3.ONE
		super._handoff()

func reset() -> void:
	super.reset()
	clear_notices()
