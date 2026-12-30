extends "res://scripts/reparto.gd"
## Each rider has a dedicated bike, a set of addresses and the hours of the actual shop.
const DeliveryBike = preload("res://scripts/moto_reparto.gd")
# The Agenda can photograph either rider even when no delivery is active.
const UNIFORMS := {
	"reparto_toti":{"top":4, "shirt":DeliveryBike.TOTI_STRIPE, "skin":0xffc299, "hair":0x623821,
		"hair_style":3, "shoe_type":0, "shoes":0xfaf2df, "brows":7, "mark":6, "nose":6, "eye_color":0x754421},
	"reparto_miguelangel":{"top":4, "shirt":DeliveryBike.MIGUEL_PAINT, "skin":0xd89063, "hair":0x281e1c,
		"hair_style":17, "shoe_type":0, "shoes":0xd65a26, "brows":10, "glasses":2, "face":16, "nose":3, "bags":1}
}
const TOTI_HOMES := ["cajal_9", "zaragoza_8", "real_8", "tinf_c18", "arcos_12"]
const MIGUEL_HOMES := ["rosa_12", "amargura_13", "cajal_7", "salvador_5", "rosa_5"]
var toti: bool
var moto: DeliveryBike
var shopfront

func _init(for_toti: bool) -> void:
	toti = for_toti
	moto = DeliveryBike.new(toti)

func setup(game) -> void:
	if game:
		shopfront = game.world.toti if toti else game.world.miguelangel
	var person := Npc.new()
	person.id = "reparto_toti" if toti else "reparto_miguelangel"
	person.voice = Break.VOICES[person.id]
	_setup_round(game,person,moto,UNIFORMS[person.id],TOTI_HOMES if toti else MIGUEL_HOMES,"pizza")

func _hours() -> bool:
	if shopfront == null or not shopfront.open_at(G.weekday,G.clock):
		return false
	# Golismeo keeps the counter open 24 hours. Riders still get the morning off.
	return not shopfront.golismeo() or G.clock >= 13.0

# The car-width fallback turns some two-way streets into dead ends. A single
# motorbike fits there, but signed one-way streets and closures still apply.
func _direction_ok(a: int, b: int) -> bool:
	return MapData.one_way_says(a,b) >= 0

func _pickup() -> Dictionary:
	var door: Vector2 = shopfront.spot(4.5 if toti else 2.45,0.15)
	var road := MapData.nearest_road(door)
	if road.is_empty():
		return {}
	return {"name":moto.title, "road":road.p, "door":door, "segment":road.seg}

func _helmet() -> Node3D:
	return helmet_on(driver,moto.paint,moto.stripe)

static func helmet_on(person,paint: int,stripe: int) -> Node3D:
	# Open-face motorcycle helmet with padded ears, visor and contrasting stripe.
	var shell := Node3D.new()
	person.neck.add_child(shell)
	shell.position.y = 1.53
	shell.add_child(P.part("ball",0x26232a,Vector3.ZERO,Vector3(0.562,0.084,0.57)))
	shell.add_child(P.part("dome",paint,Vector3.ZERO,Vector3(0.57,0.46,0.59)))
	shell.add_child(P.part("ball",stripe,Vector3(0,0.036,0.48),Vector3(0.476,0.039,0.184)))
	shell.add_child(P.part("dome",stripe,Vector3.ZERO,Vector3(0.087,0.467,0.596)))
	shell.add_child(P.part("ball",paint,Vector3(0,-0.109,-0.338),Vector3(0.473,0.26,0.263)))
	for s in [-1,1]:
		shell.add_child(P.part("ball",paint,Vector3(0.47*s,-0.147,-0.057),Vector3(0.1,0.242,0.245)))
		shell.add_child(P.part("ball",stripe,Vector3(0.561*s,-0.124,-0.04),Vector3(0.017,0.079,0.079)))
		shell.add_child(P.part("ball",0x393843,Vector3(0.576*s,-0.124,-0.04),Vector3(0.009,0.035,0.035)))
	P.merge_under(shell)
	P.thin(shell)
	return shell

static func dress_portrait(person,id: String) -> void:
	if id=="reparto_toti":
		helmet_on(person,DeliveryBike.TOTI_PAINT,DeliveryBike.TOTI_STRIPE)
	else:
		helmet_on(person,DeliveryBike.MIGUEL_PAINT,DeliveryBike.MIGUEL_STRIPE)

func _dress() -> void:
	_helmet()
	moto.frame.add_child(parcel)
	parcel.add_child(P.part("box",0xbc8b59,Vector3.ZERO,Vector3(0.433,0.066,0.431)))
	parcel.add_child(P.part("box",0xffedcc,Vector3(0,0.029,0),Vector3(0.442,0.027,0.443)))
	parcel.add_child(P.part("box",moto.trim,Vector3(0,-0.007,0),Vector3(0.436,0.013,0.436)))
	P.merge_under(parcel)
	moto._logo(parcel,Vector3(0,0.045,0),Vector3(-PI/2,0,0),0.355)

func reset() -> void:
	super.reset()
	_finish_stop()

func _finish_stop() -> void:
	super._finish_stop()
	moto.lid.rotation.z = 0.0

func _handoff() -> void:
	var elapsed := 3.5-stop_time
	var side := 1.0 if (homes[home]-rider.p).dot(Vector2(cos(rider.h),-sin(rider.h))) > 0 else -1.0
	var hand = driver._hl if driver._hl.position.x*side > 0 else driver._hr
	var reach := smoothstep(0.0,0.55,elapsed) * smoothstep(0.0,0.43,stop_time)
	moto.lid.rotation.z = 1.45*smoothstep(0.0,0.51,elapsed)*(1.0-smoothstep(1.42,1.92,elapsed))
	# Lift the pizza level, clear the rim, then bring it round the rider to the pavement.
	var lift := smoothstep(0.50,0.91,elapsed)
	var across := smoothstep(0.91,1.42,elapsed)
	var offer := smoothstep(1.42,2.1,elapsed)
	parcel.position = Vector3(moto.CASE_X+0.93*offer,1.194+0.293*lift-0.31*offer,-side*0.682*across)
	parcel.visible = stop_time > 0.45
	var contact := parcel.to_global(Vector3(0.065,-0.087,0.12*side))
	hand.global_position = hand.global_position.lerp(contact,reach)
	_witness_handoff()
