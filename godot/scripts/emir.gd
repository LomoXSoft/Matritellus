extends "res://scripts/reparto.gd"
## Emir Kaya collects each order at Tele Dürum.
const HOMES := ["stana_32", "castilla_22", "arcos_12", "tinf_c18", "stana_3", "colon_25"]
const TEAL := 0x104741
const GOLD := 0xffb521
const INK := 0x202c32
const LOOK := {"top":4, "shirt":0x008878, "skin":0xe9a46c, "hair":0x2d201d, "hair_style":3, "brows":1, "shoe_type":0, "shoes":0xfaf1d9}
var emir := Npc.new()
var scooter := Scooter.new(Scooter.Finish.REPARTO)

func setup(game) -> void:
	emir.id = "emir_kaya"
	emir.display_name = "Emir Kaya"
	_setup_round(game, emir, scooter, LOOK, HOMES, "emir")

func _pickup() -> Dictionary:
	return G.sabotaje.stop(0)

func _hours() -> bool:
	var shopfront = G.world.teledurum
	if not shopfront or not shopfront.open_at(G.clock):
		return false
	# Golismeo keeps the shutters up all day, including the lunch round.
	return G.clock >= shopfront.OPENS or G.clock < shopfront.SHUTS or (G.clock >= 13.0 and G.clock < 16.0)

func _dress() -> void:
	dress_courier(emir)
	emir.inner.add_child(parcel)
	parcel.add_child(P.part("box",0xe8b776,Vector3(0,-0.214,0),Vector3(0.175,0.267,0.219)))
	parcel.add_child(P.part("box",TEAL,Vector3(0,-0.22,0),Vector3(0.18,0.075,0.224)))
	for z in [-0.066,0.066]:
		parcel.add_child(P.part("box",0xa55d33,Vector3(0,-0.045,z),Vector3(0.014,0.10,0.018)))
	P.merge_under(parcel)

static func dress_courier(person) -> void:
	var helmet := Node3D.new()
	person.neck.add_child(helmet)
	helmet.position.y = 1.55
	helmet.add_child(P.part("ball", INK, Vector3.ZERO, Vector3(0.55,0.084,0.574)))
	helmet.add_child(P.part("dome", GOLD, Vector3.ZERO, Vector3(0.562,0.407,0.593)))
	helmet.add_child(P.part("ball", TEAL, Vector3(0,0.01,0.495), Vector3(0.43,0.035,0.195)))
	for j in range(-2,3):
		var a := j * 0.31
		var vent := P.part("ball", INK, Vector3(0.54*sin(a),0.389*cos(a),0), Vector3(0.045,0.03,0.213))
		vent.rotation.z = -a
		helmet.add_child(vent)
	for side in [-1,1]:
		var strap := P.part("box", INK, Vector3(0.475*side,-0.17,0.128), Vector3(0.04,0.295,0.053))
		strap.rotation.x = -0.36
		helmet.add_child(strap)
		helmet.add_child(P.part("ball", TEAL, Vector3(0.544*side,0.04,0), Vector3(0.02,0.032,0.19)))
	P.merge_under(helmet)
	var pack := Node3D.new()
	person.inner.add_child(pack)
	pack.position = Vector3(0,0.697,-0.621)
	pack.add_child(P.part("box", GOLD, Vector3.ZERO, Vector3(0.79,0.74,0.50)))
	for y in [-0.36,0.272,0.376]:
		pack.add_child(P.part("box", TEAL, Vector3(0,y,0),Vector3(0.822,0.039,0.527)))
	pack.add_child(P.part("box",0xfff5dc,Vector3(0,-0.264,0),Vector3(0.797,0.042,0.509)))
	for side in [-1,1]:
		for z in [-0.244,0.244]:
			pack.add_child(P.part("box",TEAL,Vector3(side*0.387,0,z),Vector3(0.038,0.74,0.038)))
		var belt := P.part("box", INK, Vector3(side*0.261,0.113,0.423),Vector3(0.078,0.39,0.43))
		belt.rotation.x = 0.48
		pack.add_child(belt)
	# A little wrap in a paper sleeve, readable from the back and both sides.
	for side in [-1,0,1]:
		var logo := Node3D.new()
		pack.add_child(logo)
		logo.position = Vector3(0.397*side,0.012,-0.254 if side == 0 else 0.0)
		logo.rotation.y = -side*PI/2
		logo.rotation.z = 0.24
		logo.add_child(P.part("ball",TEAL,Vector3.ZERO,Vector3(0.201,0.201,0.012)))
		logo.add_child(P.part("box",0xfff6d8,Vector3(0,-0.037,-0.016),Vector3(0.147,0.194,0.018)))
		for j in 3:
			logo.add_child(P.part("ball",[0x80bb39,0xc35324,0x92be28][j],Vector3((j-1)*0.057,0.082,-0.017),Vector3(0.049,0.052,0.014)))
		logo.add_child(P.part("box",0xd74726,Vector3(0,0.021,-0.026),Vector3(0.15,0.04,0.009)))
	P.merge_under(pack)
	P.thin(pack)
	P.thin(helmet)

func _handoff() -> void:
	var side := 1.0 if (homes[home] - rider.p).dot(Vector2(cos(rider.h),-sin(rider.h))) > 0 else -1.0
	var hand = emir._hl if emir._hl.position.x * side > 0.0 else emir._hr
	var reach := smoothstep(0.0,0.6,minf(stop_time,3.5-stop_time))
	hand.position = hand.position.lerp(Vector3(0.69*side,1.04,0.12),reach)
	parcel.position = hand.position
	parcel.visible = stop_time > 0.55 and stop_time < 3.25
	# Meet him by witnessing a handoff up close, never from across town.
	if parcel.visible and not G.indoors and rider.p.distance_to(G.player.p) <= 6.0 \
			and int(G.folk.data.get(emir.id,{}).get("hi",-1))!=G.day_n and G.sees(rider.p):
		G.folk.amistad.encounter(emir.id)
