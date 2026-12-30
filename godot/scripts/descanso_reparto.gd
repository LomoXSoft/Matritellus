extends RefCounted
## Civilian appearance. One reusable pedestrian per courier, independent of
## the lifetime of a stolen vehicle. Only the active appearance can talk.
const CLOTHES := {
	"salva":{"carro":false,"top":3,"shirt":0x336486,"shirt2":0xffe6bc},
	"chechu":{"top":4,"shirt":0x337070},
	"primo":{"top":3,"shirt":0xb95836,"shirt2":0xffe6bc,"shoes":0x373344},
	"brofost":{"hat":"","hair_style":0,"top":1,"shirt":0x96bf89,"shoes":0x56352a},
	"gaseosas":{"hat":"","top":4,"shirt":0x8e48a0,"shirt2":0x3c315c,"shirt3":0xffedac},
	"emir_kaya":{"hat":""},
	# Their helmets are attached to the riding models, not part of the tracksuits.
	"reparto_toti":{"hair_style":42},
	"reparto_miguelangel":{}
}
const VOICES := {"salva":"adult_m","chechu":"adult_f","primo":"adult_m","brofost":"nicasio","gaseosas":"adult_f",
	"reparto_toti":"carapaella","reparto_miguelangel":"cagalindes"}
# One outing per day, interrupted by the actual shift of the restaurant.
const OUTINGS := {
	"emir_kaya":["phone","shops"],
	"reparto_toti":["arcade","square"],
	"reparto_miguelangel":["run","arcade"]
}
const EVENING := {"primo":"phone","brofost":"terrace"}
const WEEKEND := {"primo":"shops","brofost":"square"}
var G
var kind: String
var casual: Dictionary
var terrace: Vector2
var dress: Callable
# One destination a day, even on the two days without a round.
const POST := {"salva":["kiosk","square"],"chechu":["coffee","paseo"]}
var n
var activity := ""
var _checking := 0.0
var _turn := false
var _phone_time := 0.0
var _said := false

func _init(game,model: String,uniform: Dictionary,lunch: Vector2) -> void:
	G = game
	kind = model
	casual = uniform.merged(CLOTHES[kind],true)
	terrace = lunch

static func name_key(model: String) -> String:
	return "n_"+model if Loc.TX.has("n_"+model) else model+"_driver"

func _outing_end() -> float:
	if kind!="gaseosas": return 23.0
	match G.weekday:
		5: return 20.0
		6: return 17.0
		_: return 24.0

func plan() -> String:
	var hour: float = G.clock
	if kind=="gaseosas":
		var day := posmod(int(G.weekday),7)
		var start := 14.0 if day==5 else (10.0 if day==6 else 21.0)
		if hour<start or hour>=_outing_end(): return ""
		if day==6 and hour>=13.0: return "paseo"
		return "run" if day%2==0 else "square"
	if POST.has(kind):
		var day := posmod(int(G.weekday),7)
		var start := 10.0 if day==5 else (12.0 if day==6 else 20.0)
		var end := 17.0 if day==5 else (20.0 if day==6 else 23.0)
		if hour < start or hour >= end: return ""
		return POST[kind][day % 2]
	if OUTINGS.has(kind):
		var start := 11.0 if kind == "emir_kaya" else 9.0
		if hour < start or hour >= 20.0: return ""
		# Tuesday is the shared day off at both pizzerias.
		if G.weekday == 1 and "arcade" in OUTINGS[kind]: return "arcade"
		return OUTINGS[kind][G.day_n % 2]
	if hour>=23: return ""
	if G.weekday==6:
		if hour>=10 and hour<17: return WEEKEND[kind]
		if hour>=17: return EVENING[kind]
	elif G.weekday==5 and hour>=14:
		return WEEKEND[kind] if hour<18 else EVENING[kind]
	elif hour>=21:
		return EVENING[kind]
	return ""

func _track(east: bool) -> Vector2:
	var walk = G.world.paseo
	var s := 105.0 if east else 40.0
	return walk.spot(s,walk.vc(s)+0.75)

func _spot(place: String) -> Vector2:
	match place:
		"paseo": return _track(true)
		"kiosk": return G._pavement(G.places.kiosk.p)
		"coffee": return G._pavement(G.places.get("henry",G.places.kiosk).p)
		"run": return _track(false)
		"phone": return G.world.plaza.spot(-8,12)
		"terrace": return terrace
		"shops": return G._pavement(Vector2(408,145))
		"arcade":
			var hall = G.recress.sala
			return G._pavement(hall.door_out + hall.u * (-3.0 if kind=="reparto_toti" else 3.0))
		_: return G.world.plaza.spot(8,10) if kind=="brofost" else G.world.plaza.spot(-12,7)

func reset() -> void:
	_checking = 0.0
	activity = ""
	if not is_instance_valid(n) or n.away: return
	G.paseos.interrupt(n)
	G.paseos.horarios.clear(kind)
	G.paseos.settle(n)
	n.phone = false
	n.tick_bark(30.0)
	n.away = true
	n.hide()

func leave() -> bool:
	if not is_instance_valid(n) or n.away: return true
	if G.talk_npc==n or G.paseos.corrillo_with(n): return false
	if G.watching_spawn(n.p):
		if not n.walker:
			G.paseos.horarios.clear(kind)
			n.phone = false
			G.paseos.stroll(n,n.p,110.0)
		return false
	reset()
	return true

func _arrive(place: String,at: Vector2) -> void:
	if not is_instance_valid(n):
		# Use the common walker, but keep the job out of the mission/guest pool.
		n = G._make_npc("",casual,VOICES.get(kind,"adult_m"),at)
		n.id = kind
		n.name_key = name_key(kind)
		n.display_name = n.shown_name()
		if dress.is_valid(): dress.call(n)
		n.set_meta("courier_rest",self)
		n.set_down = true
	n.away = false
	n.far_skip = false
	n.state = "idle"
	n.home = at
	G.paseos.settle(n)
	G.paseos._put(n,at)
	n.still = true
	n.show()
	activity = place
	_said = false
	_turn = true
	_phone_time = 0.0
	if place in ["kiosk","coffee","paseo"]:
		G.paseos.stroll(n,at,42.0 if place=="paseo" else 13.0)
	elif place in ["shops","square"]:
		G.paseos.stroll(n,at,95.0)
	elif place=="arcade":
		G.paseos.stroll(n,at,18.0)

func tick(dt: float) -> void:
	_checking -= dt
	if _checking>0: return
	_checking = 0.4
	var place := plan()
	if place=="":
		leave()
		return
	if is_instance_valid(n) and not n.away and (G.talk_npc==n or G.paseos.corrillo_with(n) or n.state in ["down","fly"]):
		return
	var trips = G.paseos.horarios
	if activity!=place:
		var at := _spot(place)
		if not is_instance_valid(n) or n.away:
			if G.watching_spawn(at): return
		else:
			n.phone = false
			n.wspeed = 1.65
			var result: int = trips.trip(n,place,at,_outing_end())
			if result==trips.WAIT: return
			if result==trips.HERE: at = n.p
		_arrive(place,at)
	if place=="run":
		# Don't simulate laps at the far end of town, where a priority
		# trip could otherwise skip to the opposite end on every check.
		if n.p.distance_squared_to(G.player.p)>G.rondas.WALK_NEAR**2 and not G.sees(n.p): return
		var goal := _track(_turn)
		n.wspeed = 3.6
		var reached: int = trips.trip(n,"run_"+str(_turn),goal,_outing_end(),true,Vector2.INF,[goal])
		if reached!=trips.WAIT:
			if reached==trips.PLACE: G.paseos._put(n,goal)
			_turn = not _turn
	elif place=="phone" and G.time>=_phone_time:
		n.phone = not n.phone
		_phone_time = G.time + (12.0 if n.phone else 8.0)
	var near: float = n.p.distance_squared_to(G.player.p)
	if near>16.0*16.0: _said = false
	if not _said and near<6.0*6.0 and not n.is_barking() and G.dlg==null:
		n.bark(_lines()[0],3.4)
		_said = true

func _lines() -> Array:
	if kind=="gaseosas":
		var key := "gaseosas_libre_tarde" if G.weekday<5 else "gaseosas_libre"
		return Loc.t(key)[int(activity=="square")]
	var topics: Array = Loc.t(kind+"_libre")
	if POST.has(kind):
		return topics[POST[kind].find(activity)]
	if OUTINGS.has(kind):
		return topics[OUTINGS[kind].find(activity)]
	return topics[1 if activity==WEEKEND[kind] else 0]

func chat() -> void:
	n.phone = false
	_phone_time = G.time+5.0
	n.tick_bark(30.0)
	G.talk_npc = n
	G.say(n.shown_name(),_lines(),n.voice,null,n)
