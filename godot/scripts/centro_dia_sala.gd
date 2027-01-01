extends "res://scripts/obra.gd"
## Playable interpretation of the hall and its adjoining cafeteria.
const Chara = preload("res://scripts/chara.gd")
const HALF := 6.35
const D := 12.2
const TALL := 3.92
const INDOORS := 1 << 10
const OAK := 0xa2653e
const DARK := 0x68422e
const MILK := 0xfff3d9
const TEAL := 0x18655c
const RED := 0xa43e34
const BRASS := 0xe7ae4c
const IRIS := 0x485776
const ORIGIN := Vector2(2150,-1280)
const CARDS := Vector2(2.94,5.05)
const DOMINO := Vector2(-2.87,5.82)
const CAFE := Vector2(3.43,9.58)
const CHAIRS := 0.99
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var open := false
var empty: Array[Vector2] = []
var guests: Array[Node3D] = []
var heads: Array[Node3D] = []
var clock_hands: Array[Node3D] = []
var elapsed := 0.0
const TALK := [[0,2,"reparto_cartas"],[1,0,"tute_senas"],[5,1,"cafe_tute"],[2,5,"cafe_cuenta"]]
var chat = preload("res://scripts/corrillos.gd").Seated.new()

func build(world, at: Vector2, normal: Vector2) -> void:
	W = world
	name = "SalaCentroDia"
	door_out = at
	out_spawn = at+normal*1.74
	out_h = atan2(normal.x,normal.y)
	in_door = ORIGIN+Vector2(0,0.45)
	in_spawn = ORIGIN+Vector2(0,2.77)
	level = MapData.height(ORIGIN)
	for x in [-7,0,7]:
		for z in [-1,6,13]:
			level = maxf(level,MapData.height(ORIGIN+Vector2(x,z)))
	level += 0.18
	position = Vector3(ORIGIN.x,level,ORIGIN.y)
	W.add_child(self)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-7,-1),Vector2(7,-1),Vector2(7,13),Vector2(-7,13)]),level))
	var bulb := StandardMaterial3D.new()
	bulb.albedo_color = Parts.col(0xfff5dc)
	_mats["lamp"] = _glow(bulb,1.1)
	_shell()
	_coffee()
	_clock()
	var chair := preload("res://scripts/mueble.gd").new()
	add_child(chair)
	chair.build("petroleo")
	chair.position = READING
	_table(CARDS,[0,1,2],0x207153)
	_table(DOMINO,[3,4],0x307570)
	_table(CAFE,[5],0x9b443a)
	_cards()
	_tiles()
	_cup(CAFE+Vector2(-0.3,0.16),0.79)
	_cup(CAFE+Vector2(0.35,-0.23),0.79)
	_commit()
	for node in get_children():
		if node is VisualInstance3D:
			node.layers = INDOORS
	visible = false

func _block(p: Vector3,d: Vector3,col) -> void:
	cbox(p,d,col)
	solid(p,d)

func _shell() -> void:
	box(-HALF,-0.15,0,HALF*2,0.15,D,0xcebba0)
	box(-HALF,TALL,0,HALF*2,0.15,D,0xefe9de)
	for i in range(-7,8):
		box(0.84*i,0.001,0,0.013,0.003,D,0xa69178)
	for j in 15:
		box(-HALF,0.002,j*0.84,HALF*2,0.003,0.014,0xa69178)
	for z in [-0.08,D+0.08]:
		_block(Vector3(0,2,z),Vector3(HALF*2,4,0.16),0xf0dfc0)
	for s in [-1,1]:
		var x: float = s*HALF
		_block(Vector3(x+0.08*s,2,D*0.5),Vector3(0.16,4,D),0xf6e9d3)
		box(x-0.032,0,0,0.064,0.95,D,0xcd9367)
		box(x-0.051,0.93,0,0.102,0.081,D,DARK)
		for j in 4:
			var z := 1.96+2.81*j
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(x,0,z))
			box(-1.01,1.04,0.025,2.02,2.04,0.074,0x5f655f)
			box(-0.954,1.12,0.105,1.908,1.91,0.019,0xafd6de)
			box(-0.954,1.12,0.126,1.908,0.59,0.017,0x88aa7b)
			for k in 3:
				ball(Vector3(-0.69+k*0.63,1.6+0.13*((k+j)%3),0.137),0.335,0x6e985e,1.05,9,5)
			for frame_x in [-1.0,0.0,1.0]:
				box(frame_x-0.042,1.09,0.49,0.084,1.96,0.043,0xf5ebd7)
			box(-1.03,1.97,0.487,2.06,0.05,0.043,0xf5ebd7)
			box(-1.1,1.025,0.015,2.2,0.087,0.53,TRIM)
			for k in 3+j%2:
				box(-1,2.98-0.1*k,0.51,2,0.08,0.035,0xf5e4bd)
			home()
	box(-1.09,0,0.015,2.18,2.58,0.06,TEAL)
	for i in 2:
		box(-1.01+i*1.05,0.11,0.085,0.97,2.38,0.04,0xb7d1d1)
		box(-1.01+i*1.05,1.07,0.132,0.97,0.087,0.03,TEAL)
	_text("SALIDA",Vector3(0,2.86,0.087),56,TEAL,0.005)
	box(-1.22,0.012,0.12,2.44,0.014,1.15,TEAL)
	for z in [2.4,6.1,9.9]:
		for x in [-3.1,3.1]:
			box(x-0.96,TALL-0.1,z-0.22,1.92,0.1,0.44,0x928e82)
			box(x-0.91,TALL-0.115,z-0.18,1.82,0.026,0.36,"lamp")
		var l := OmniLight3D.new()
		l.position = Vector3(0,TALL-0.39,z)
		l.light_cull_mask = INDOORS
		l.light_color = Parts.col(0xffefcf)
		l.light_energy = 0.73
		l.omni_range = 8.6
		l.omni_attenuation = 0.67
		l.shadow_enabled = false
		add_child(l)

const TRIM := 0xece6d5

func _clock() -> void:
	const MID := Vector3(0,2.56,D-0.15)
	_xf = Transform3D(Basis(Vector3.UP,PI),MID)
	slab(oval(0,0,0.56,0.56,32),0,0.072,TEAL)
	slab(oval(0,0,0.49,0.49,32),0.076,0.014,MILK)
	home()
	for i in 12:
		var b := Basis(Vector3.FORWARD,i*TAU/12)
		tbox(Transform3D(b.scaled_local(Vector3(0.036,0.089,0.015)),MID+b*Vector3(0,0.412,-0.102)),DARK)
	for i in 2:
		var hand := Node3D.new()
		hand.position = MID-Vector3.BACK*(0.133+0.03*i)
		add_child(hand)
		hand.add_child(Parts.part("box",RED if i else DARK,Vector3(0,0.122+i*0.076,0),Vector3(0.045,0.285+i*0.145,0.02)))
		hand.get_child(0).layers = INDOORS
		clock_hands.append(hand)

func table_index(pp: Vector2) -> int:
	var tables := [CARDS,DOMINO,CAFE]
	var closest := 0
	for i in [1,2]:
		if (pp-ORIGIN).distance_to(tables[i])<(pp-ORIGIN).distance_to(tables[closest]):
			closest = i
	return closest

func table_view(pp: Vector2) -> Array:
	var center: Vector2 = [CARDS,DOMINO,CAFE][table_index(pp)]
	var eye := center+Vector2(-1.83 if center.x<0 else 1.83,-2.62)
	return [transform*Vector3(eye.x,3.28,eye.y), transform*Vector3(center.x,1.04,center.y)]

func _coffee() -> void:
	# Two shelves with cups and a steel espresso machine behind the counter.
	_block(Vector3(-3.1,0.51,9.47),Vector3(4.62,1.02,0.82),OAK)
	box(-5.52,1.02,8.94,4.84,0.11,1.06,0x594737)
	for i in 10:
		box(-5.32+i*0.45,0.08,9.015,0.39,0.88,0.061,DARK)
	_cup(Vector2(-1.57,9.29),1.13)
	_cup(Vector2(-2.02,9.46),1.13)
	_block(Vector3(-3.11,0.5,11.72),Vector3(5.5,1.0,0.84),0x906245)
	box(-5.9,1.0,11.26,5.6,0.078,0.94,TRIM)
	box(-4.84,1.08,11.34,1.46,0.79,0.72,0x959694)
	box(-4.78,1.19,11.31,1.34,0.46,0.05,0x343d3d)
	for i in 3:
		drum(Vector3(-4.54+0.42*i,1.54,11.22),0.066,0.076,0.16,0xd4cbb9)
		box(-4.68+i*0.43,1.735,11.3,0.16,0.06,0.064,RED)
	for j in 2:
		var y := 1.59+j*0.57
		box(-3.16,y,11.83,2.55,0.063,0.35,OAK)
		for i in 7:
			drum(Vector3(-2.96+i*0.348,y+0.063,11.94),0.082,0.097,0.17,[MILK,TEAL,RED][(i+j)%3],10)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,D))
	box(0.42,2.68,0.018,5.49,0.68,0.085,TEAL)
	_text("CAFETERÍA",Vector3(3.16,3.02,0.119),96,MILK,0.0051)
	box(-5.1,1.21,0.016,3.68,1.79,0.08,DARK)
	box(-5.04,1.27,0.098,3.56,1.67,0.014,0xbf8656)
	_text("ACTIVIDADES",Vector3(-3.27,2.67,0.146),65,MILK,0.0045)
	for i in 3:
		var x := -4.43+i*1.15
		box(x-0.49,1.49,0.117,0.98,0.89,0.023,[MILK,0xe6bf68,0xc0e1ce][i])
		_text(["CARTAS","BINGO","DOMINÓ"][i],Vector3(x,1.98,0.15),48,TEAL,0.0037)
		for j in 3:
			box(x-0.32,1.79-j*0.089,0.145,0.63-0.08*j,0.016,0.015,DARK)
	home()

func _cup(p: Vector2,h: float) -> void:
	drum(Vector3(p.x,h,p.y),0.14,0.149,0.021,MILK)
	drum(Vector3(p.x,h+0.021,p.y),0.06,0.086,0.116,MILK)
	drum(Vector3(p.x,h+0.138,p.y),0.071,0.071,0.007,0x502f18)
	box(p.x+0.07,h+0.061,p.y-0.019,0.062,0.056,0.038,MILK)

func _table(p: Vector2,people: Array,cloth: int) -> void:
	solid(Vector3(p.x,0.37,p.y),Vector3(1.33,0.74,1.33))
	# One collider for the four legs and the framed felt top.
	for a in [-0.54,0.54]:
		for b in [-0.54,0.54]:
			box(p.x+a-0.042,0,p.y+b-0.042,0.084,0.735,0.084,OAK)
	box(p.x-0.69,0.692,p.y-0.69,1.38,0.085,1.38,OAK)
	box(p.x-0.643,0.778,p.y-0.643,1.286,0.012,1.286,cloth)
	for i in 4:
		var dir := Vector2.from_angle(PI*0.5*(i+1))
		var q := p+dir*CHAIRS
		var yaw := atan2(-dir.x,-dir.y)
		_xf = Transform3D(Basis(Vector3.UP,yaw),Vector3(q.x,0,q.y))
		box(-0.337,0.407,-0.415,0.674,0.073,0.677,OAK)
		for s in [-1,1]:
			box(s*0.286-0.027,0,-0.411,0.054,0.96,0.051,DARK)
			box(s*0.286-0.027,0,0.19,0.054,0.41,0.051,DARK)
		box(-0.334,0.752,-0.439,0.668,0.19,0.06,OAK)
		solid(_xf*Vector3(0,0.39,-0.08),Vector3(0.66,0.78,0.66),yaw)
		if i<people.size():
			_guest(people[i])
		else:
			seat(0,0.48,0,0.25)
			empty.append(spot(q.x,q.y))
		home()

func _guest(i: int) -> void:
	var holder := Node3D.new()
	holder.transform = _xf.translated_local(Vector3(0,0.21,0))
	holder.set_meta("vecino",i)
	guests.append(holder)
	add_child(holder)

# The same neighbours sit at the table and appear in the Agenda.
const TABLE_LOOKS := {
	"facundo":{"shirt":IRIS,"scale":0.94,"hair":0xccccbd,"skin":0xe9b58c,"hat":"beret","hair_style":0,
		"head_shape":2,"ears":2,"glasses":2,"face":12,"top":6,"brows":6,"eye_color":0x2f6bb5,"shoes":0x42382e},
	"raimundo":{"shirt":0x477450,"scale":0.94,"hair":0x99978f,"skin":0xe9b58c,"hat":"","hair_style":3,
		"glasses":1,"face":5,"top":1,"brows":1,"eye_color":0x382a20,"shoes":0x42382e},
	"asuncion":{"shirt":0x783c64,"scale":0.95,"hair":0x807778,"hair_style":1,"skin":0xf0b584,
		"glasses":1,"face":0,"brows":6,"top":7,"lashes":1,"earrings":5,"shoes":0x38263a},
	"lola_tute":{"shirt":RED,"scale":0.94,"hair":0xddd4c2,"hair_style":1,"skin":0xf0b584,
		"glasses":0,"face":2,"top":7,"lashes":1,"shoes":0x42382a}
}
const TABLE_SEATS := {0:"facundo",1:"lola_tute",2:"raimundo",5:"asuncion"}

func _populate(g) -> void:
	for holder in guests:
		var i: int = holder.get_meta("vecino")
		var look: Dictionary = g._neighbour_look("old_f" if i in [1,3,5] else "old_m")
		look.erase("carro")
		look["smoke"] = false
		look["scale"] = 0.94
		look["hair"] = [0xccccbd,0xddd4c2,0x98958d,0xf4f4f1,0x90908e,0x656060][i]
		look["shirt"] = [IRIS,RED,0x477450,0x965773,0x947049,TEAL][i]
		look["hat"] = "beret" if i==0 else ""
		look["glasses"] = [2,0,1,4,0,2][i]
		if TABLE_SEATS.has(i):
			look = TABLE_LOOKS[TABLE_SEATS[i]].duplicate()
		if i==5:
			holder.name = "Asuncion"
		var who = Chara.new()
		var figure: Node3D = who.sit(look,false)
		who.free()
		if i in [0,2]:
			holder.name = "Facundo" if i==0 else "Raimundo"
		holder.add_child(figure)
		for mesh in figure.find_children("*","MeshInstance3D",true,false):
			mesh.layers = INDOORS
		var head := figure.find_child("head",true,false)
		if head is Node3D:
			heads.append(head)

var asun_at_cards := false

func seat_asun(at_cards: bool) -> void:
	if asun_at_cards==at_cards:
		return
	# Both seats stay occupied. Lola comes back for the tute game and the investigation.
	var here := guests[1].transform
	guests[1].transform = guests[5].transform
	guests[5].transform = here
	asun_at_cards = at_cards

var donated: Array[Node3D] = []
var doily
const READING := Vector3(1.02,0.012,11.55)
var blanket
var knits := [-1,-1,-1]
const GIFTS := ["uc_abrigo","uc_bufanda","uc_gorro"]
const GARMENTS := [15,14,0]

func _show_wool(g) -> void:
	var code := int(g.stats.get("uc_tapete",-1))
	if doily!=null and doily.yarn!=code:
		doily.free()
		doily = null
	if code>=0 and doily==null:
		doily = preload("res://scripts/mueble.gd").new()
		add_child(doily)
		doily.build("tapete",false,"",code)
		doily.position = Vector3(CAFE.x,0.792,CAFE.y)
	var cover := int(g.stats.get("uc_manta",-1))
	if blanket!=null and blanket.yarn!=cover:
		blanket.free()
		blanket = null
	if cover>=0 and blanket==null:
		blanket = preload("res://scripts/mueble.gd").new()
		add_child(blanket)
		blanket.build("manta",false,"",cover,"petroleo")
		blanket.position = READING
	var cold: bool = g.universidad.cold()
	for i in GIFTS.size():
		var present := int(g.stats.get(GIFTS[i],-1)) if cold else -1
		if knits[i]!=present:
			knits[i] = present
			_change_clothes(i,present)

func _change_clothes(i: int,present: int) -> void:
	var look: Dictionary = TABLE_LOOKS[TABLE_SEATS[i]].duplicate()
	if present>=0: look = preload("res://scripts/lana.gd").outfit(look,present,GARMENTS[i])
	var who := Chara.new()
	var model := who.sit(look,false)
	who.free()
	guests[i].get_child(0).free()
	guests[i].add_child(model)
	heads[i] = model.find_child("head",true,false)
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.layers = INDOORS


func _show_serijos(g) -> void:
	var total := mini(3,int(g.stats.get("uc_donados",{}).get("serijo",0)))
	while donated.size()<total:
		var seat = preload("res://scripts/mueble.gd").new()
		add_child(seat)
		seat.build("serijo",false)
		seat.position = Vector3(2.4+donated.size()*0.68,0.012,0.54)
		donated.append(seat)
	for i in donated.size():
		donated[i].visible = i<total

func _process(dt: float) -> void:
	var g = W.get_parent()
	visible = g!=null and g.get("inside_of")==self
	if not visible:
		if chat.turn>0: chat.stop()
		return
	_show_serijos(g)
	if guests[0].get_child_count()==0:
		_populate(g)
	_show_wool(g)
	chat.tick(dt,g,guests,TALK)
	clock_hands[0].rotation.z = float(g.clock)*TAU/12
	clock_hands[1].rotation.z = float(g.clock)*TAU
	elapsed += dt
	for i in heads.size():
		heads[i].rotation.y = sin(elapsed*0.76+i*2.7)*0.17
		heads[i].rotation.x = 0.045+sin(elapsed*1.3+i)*0.035

func _cards() -> void:
	for i in 4:
		var d := Vector2.from_angle(PI*0.5*i)
		var p := CARDS+d*0.25
		_xf = Transform3D(Basis(Vector3.UP,-d.angle()+0.26*i),Vector3(p.x,0.792,p.y))
		box(-0.077,0,-0.116,0.154,0.009,0.232,MILK)
		var colour: int = [BRASS,TEAL,RED,IRIS][i]
		if i==0:
			drum(Vector3(0,0.011,0),0.042,0.042,0.004,colour)
		elif i==1:
			box(-0.02,0.011,-0.068,0.04,0.004,0.14,colour)
		else:
			for z in [-0.05,0.05]:
				drum(Vector3(0,0.011,z),0.029,0.029,0.004,colour,9)
		home()
	box(CARDS.x-0.52,0.791,CARDS.y+0.24,0.158,0.065,0.236,MILK)
	box(CARDS.x-0.51,0.858,CARDS.y+0.25,0.138,0.004,0.216,RED)
	_cup(CARDS+Vector2(0.45,0.45),0.79)

func _tiles() -> void:
	for j in 4:
		var x := DOMINO.x-0.41+j*0.217
		box(x,0.791,DOMINO.y-0.061,0.206,0.039,0.122,MILK)
		box(x+0.099,0.831,DOMINO.y-0.06,0.008,0.003,0.12,DARK)
		for side in 2:
			for k in (j+side)%3+1:
				drum(Vector3(x+0.028+0.104*side+0.019*k,0.831,DOMINO.y-0.032+0.03*k),0.012,0.012,0.005,0x26252b,8)
