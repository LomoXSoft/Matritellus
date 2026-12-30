extends RefCounted
## Tiburcia. Una frase por día, una persona por saludo.
const Parts = preload("res://scripts/parts.gd")
const LOOK := {"age_years":72,"scale":0.91,"build":1.2,"skin":0xf0b584,"hair":0xdad7d0,
	"hair_style":35,"glasses":18,"glasses_color":0x4c2639,"eyes":0,"eye_color":0x704132,
	"brows":6,"lashes":1,"earrings":5,"top":25,"shirt":0xf28077,"shirt2":0x34304e,
	"shoes":0x492f32,"bags":1}
const HALL := "hospitalillo"
const OUTINGS := ["plaza","cristo","patos"]
var G
var n
var hall
var place := ""
var path: Array[Vector2] = []
var index := 0
var step := 1
var next_check := 0.0
var cooldown := 0.0
# Per encounter, never written into the save or shared by two anonymous neighbours.
const MEMORY := 90.0
const ANSWER := 2.25
const REPLIES := {
	"gachitas":"gachitas","chiki":"chiki","maximiliano":"maximiliano","mariajo":"mariajo",
	"ruz_padre":"formal","ruz_madre":"formal","ruz_hijo":"formal","ruz_hija":"carlota",
	"facundo":"facundo","raimundo":"raimundo","paca":"paca","solteron":"solteron",
	"viuda":"viuda","juani":"juani","saturnino":"saturnino","gaseosas":"gaseosas"
}
var recent := {}
var last_day := -1
var reply_at := -1.0
var seat_label: Label3D
var seat_until := 0.0
var player_reply_pending := false
var facing := Vector2.INF
var last_person
var last_spot := Vector2.INF

func setup(game) -> void:
	G = game
	hall = G.world.salud.dentro
	n = G._make_npc("tiburcia",LOOK.duplicate(),"old_f",hall.in_spawn)
	n.still = true
	n.away = true
	n.visible = false
	dress(n)

static func dress(n) -> void:
	var bag := Node3D.new()
	bag.name = "Bolso"
	n._hr.add_child(bag)
	bag.scale = Vector3.ONE/n._hr.scale
	var hide := 0x84452b
	var trim := 0x4c2b21
	for i in 2:
		var strap := Parts.part("ring_thin",trim,Vector3(0.105,-0.135,0.06-i*0.12),Vector3(0.153,0.14,0.19))
		strap.rotation.x = PI/2
		bag.add_child(strap)
	bag.add_child(Parts.part("box",hide,Vector3(0.11,-0.34,0),Vector3(0.37,0.265,0.185)))
	bag.add_child(Parts.part("box",trim,Vector3(0.11,-0.26,0),Vector3(0.38,0.122,0.205)))
	bag.add_child(Parts.part("box",0xe5b958,Vector3(0.11,-0.32,0.11),Vector3(0.084,0.053,0.025)))
	Parts.merge_under(bag,[],true)

func plan() -> String:
	if G.clock>=8.0 and G.clock<13.0:
		return HALL
	if G.clock>=13.0 and G.clock<21.0:
		return OUTINGS[posmod(G.day_n,OUTINGS.size())]
	return ""

func _route(dest: String) -> Array[Vector2]:
	var route: Array[Vector2] = []
	match dest:
		HALL:
			route.assign([hall.spot(1.48,4.35),hall.spot(1.48,12.95)])
		"plaza":
			route.assign([G.world.plaza.spot(-8,10),G.world.plaza.spot(8,10)])
		"cristo":
			var walk = G.world.paseo
			for i in [35,42,49,56]:
				route.append(walk.spot(i,walk.vc(i)))
		"patos":
			route.assign([Vector2(-60.4,-1541.3),Vector2(-74,-1544)])
	return route

func _change(dest: String) -> bool:
	# Leave by the door if the player is still in the waiting room.
	if place==HALL and G.indoors and G.inside_of==hall and n.p.distance_to(hall.in_door)>0.8:
		if n.wave_left>0:
			return false
		n.home = hall.in_door
		return false
	if place!="" and place!=HALL and G.sees(n.p):
		if n.wave_left>0:
			return false
		n.home = path[index]
		if n.p.distance_to(n.home)<0.65:
			_advance()
		return false
	var route := _route(dest)
	if dest!="" and dest!=HALL and G.sees(route.front()):
		route.reverse()
		if G.sees(route.front()):
			return false
	G.paseos.settle(n)
	n.tick_bark(30.0)
	n.away = dest==""
	n.visible = false
	n.aparte = null
	n.still = true
	facing = Vector2.INF
	last_spot = Vector2.INF
	last_person = null
	_reset_greetings()
	cooldown = 0.0
	path = route
	place = dest
	if not n.away:
		G.paseos._put(n,path.front())
		step = 1
		index = 1
		n.home = path[index]
		n.h = atan2(n.home.x-n.p.x,n.home.y-n.p.y)
		n.sync()
		G._npc_lists_t = 0
	return true

func _advance() -> void:
	if index==0 or index==path.size()-1:
		step = -step
	index += step
	n.home = path[index]

func _reset_greetings() -> void:
	recent.clear()
	last_day = G.day_n
	player_reply_pending = false
	interrupt()

func tick(dt: float) -> void:
	next_check -= dt
	if next_check>0.0:
		return
	var elapsed := 0.2-next_check
	next_check = 0.2
	if last_day!=G.day_n:
		_reset_greetings()
	if seat_label!=null and seat_label.visible and (G.time>=seat_until or not hall.visible or G.dlg!=null):
		seat_label.hide()
	if n.state not in ["idle","walk"] or n.phone or G.paseos._in_dialogue(n) or G.paseos.corrillo_with(n) \
			or G.paseos._wanted(n) or G.eventos.keeper_at(n.id):
		reply_at = -1.0
		return
	var dest := plan()
	if dest!=place and not _change(dest):
		return
	if dest=="" or n.away or not n.visible:
		reply_at = -1.0
		return
	cooldown -= elapsed
	if reply_at>=0.0:
		if G.dlg!=null or G.cine_lock or G.phase not in ["play","free"] or G.phone_call!=null:
			reply_at = -1.0
		elif G.time>=reply_at:
			reply_at = -1.0
			_answer()
		else:
			return
	# Hear the start of the reply before taking the two steps to the next seat.
	if n.wave_left>0 or (place==HALL and cooldown>1.30 and n.home==last_spot):
		return
	facing = Vector2.INF
	n.home = path[index]
	if n.p.distance_to(n.home)<0.65:
		_advance()
	if cooldown>0 or n.is_barking() or G.phase not in ["play","free"] or G.cine_lock or G.dlg!=null or G.phone_call!=null \
			or G.player.p.distance_squared_to(n.p)>24*24 or not G.paseos._clear(n.p,G.player.p):
		return
	if last_spot.is_finite() and last_spot.distance_squared_to(n.p)<0.8:
		return
	# On the way down the corridor, greet each person as she comes level with them.
	if place==HALL:
		for patient in hall.patients:
			var at := Vector2(patient.global_position.x,patient.global_position.z)
			if absf(at.y-n.p.y)<1.02 and _greet(patient,at):
				return
	if n.p.distance_squared_to(G.player.p)<18 and _greet(G.player,G.player.p):
		return
	if place==HALL:
		return
	var nearest = null
	var distance := 19.0
	for other in G.npcs:
		if other==n or other.away or not other.visible or other.voice=="goat":
			continue
		var d: float = n.p.distance_squared_to(other.p)
		if d<distance and not _too_soon(other) and _available(other) and G.paseos._clear(n.p,other.p):
			distance = d
			nearest = other
	if nearest!=null:
		_greet(nearest,nearest.p)

func _too_soon(who) -> bool:
	var visit = recent.get(who.get_instance_id())
	return visit!=null and G.time<visit.next

func _available(who) -> bool:
	return who.state in ["idle","walk"] and not who.phone and not who.guard and not who.is_barking() \
		and who.wave_left<=0.0 and not G.paseos._in_dialogue(who) and not G.paseos.corrillo_with(who)

func _greet(who, at: Vector2) -> bool:
	if _too_soon(who) or n.p.distance_squared_to(at)<0.12:
		return false
	last_person = who
	last_spot = n.p
	facing = at
	n.home = n.p
	var greetings: Array = Loc.t("tiburcia_hola")
	var phrase := 0 if posmod(G.day_n,2)==0 else 1+posmod(floori(G.day_n*0.5),greetings.size()-1)
	var key: int = who.get_instance_id()
	for id in recent.keys():
		if G.time>=recent[id].until:
			recent.erase(id)
	var count := int(recent.get(key,{}).get("count",0))+1
	recent[key] = {"count":count,"next":G.time+(9.0 if count<3 else 18.0),"until":G.time+MEMORY}
	n.bark(greetings[phrase],ANSWER)
	n.wave_left = 1.45
	# Take turns with the other speaker, without starting a blocking dialogue.
	if who==G.player:
		player_reply_pending = count>=2
	reply_at = -1.0 if who==G.player else G.time+ANSWER
	cooldown = 2.64 if who==G.player else ANSWER+2.25
	return true

func interrupt() -> void:
	reply_at = -1.0
	if seat_label!=null:
		seat_label.hide()

func _answer() -> void:
	var who = last_person
	if not is_instance_valid(who) or who==G.player or n.p.distance_squared_to(G.player.p)>24*24:
		return
	var count: int = recent[who.get_instance_id()].count
	if place==HALL:
		var seat: int = hall.patients.find(who)
		if seat<0 or not hall.visible or G.inside_of!=hall:
			return
		# Seated patients are static figures, so share one ordinary murmur between them.
		if seat_label==null:
			seat_label = preload("res://scripts/murmullo.gd").new()
			seat_label.width = 530
			seat_label.pixel_size = 0.0068
			seat_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			hall.add_child(seat_label)
		seat_label.position = who.position+Vector3.UP*1.95
		seat_label.text = _line("sala"+str(seat),count,seat)
		seat_label.show()
		seat_until = G.time+2.05
		return
	if who.away or not who.visible or n.p.distance_squared_to(who.p)>42 or not _available(who) or not G.paseos._clear(n.p,who.p):
		return
	var voice: String = REPLIES.get(who.id,who.age_group)
	who.bark(_line(voice,count,who.get_instance_id()),2.15)
	if count==1 and who.hand_at==null:
		who.wave_left = 1.45

func _line(voice: String,count: int,seed_id: int) -> String:
	if count==1 or count>3:
		var options: Array = Loc.t("tiburcia_primera" if count==1 else "tiburcia_mas")
		return options[posmod(seed_id+G.day_n+count-1,options.size())]
	var key := "tiburcia_r_"+voice
	return Loc.t(key if Loc.TX.has(key) else "tiburcia_r_adult")[count-2]

func conversations(base: Array) -> Array:
	var visit: Dictionary = recent.get(G.player.get_instance_id(),{})
	if player_reply_pending and not visit.is_empty() and visit.until>G.time:
		player_reply_pending = false
		return [Loc.t("tiburcia_otra")[mini(visit.count-2,1)]]
	if place=="": return base
	var local: Array = Loc.t("tiburcia_en_"+place)
	return [local[0],base[0],local[1]]+base.slice(1)
