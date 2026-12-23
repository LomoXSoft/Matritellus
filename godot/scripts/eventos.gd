extends RefCounted
## Events (the user, 6 Dec 2026; guion/eventos.md): special situations that change for a while how the game looks and
## behaves. While one lasts, every unique neighbour who does not have to be somewhere else (at work, in a mission)
## takes part in it. The game has weekdays and no dates, so an event comes round by the day of the week and the hour,
## or the story sets it off.
##
## This is only the list and its clock. An event is a script of its own (the first: mercao.gd, El Mercao', the
## Tuesday market; the second: misa.gd, the Sunday mass) with:
##   ID, name_key()      its key and its name's (loc.gd)
##   setup(game)         made with the game
##   begin()             a game begins or is loaded: as this hour has it, at once
##   tick(dt)
##   on()                is it there now, in any of its phases?
##   open()              is it in full swing (what it sells, sold; its people, there)?
##   phase()             its phase's name, "" when it is not on
##   bounds()            [its middle on the map, how far it reaches]
## Those with a street or a corner of their own (Foski, Eduț, El Pochi, Feliciano, Dolores, Vasile) are this script's to
## take there and bring back: GUESTS. Those who keep a shop go too while it is shut (keepers_sync), and whoever has
## a name says a word of the event while standing in it (line_of).
## The game's main missions go on through an event (it interrupts nothing), and it is the same in the Modo Golismeo.

const MercaoS = preload("res://scripts/mercao.gd")
const MisaS = preload("res://scripts/misa.gd")          # La misa del domingo (guion/eventos.md 6)

var G
var all: Array = []                 # the events, in the order they were made
var by_id := {}

func setup(game) -> void:
	G = game
	for script in [MercaoS, MisaS]:
		var e = script.new()
		e.setup(G)
		all.append(e)
		by_id[String(e.ID)] = e

## The events own six RefCounted helpers that also point back to their event.
## Drop only the backlinks when this scene's registry is destroyed. Pausing an
## event, loading a save and detaching a live scene must keep the links intact.
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	for e in all:
		if e is MercaoS:
			e.bragas.M = null
			e.recao.M = null
		elif e is MisaS:
			for helper in [e.gente, e.escena, e.coches, e.ropa]:
				helper.M = null

## The Events off, or on again, at once: nothing of theirs there and nobody called. The self-test's: its other checks'
## Tuesdays stay as they were written (Tía Paca round the church at ten, not at the market); El Mercao's own checks
## turn them on.
var paused := false

func set_paused(p: bool) -> void:
	paused = p
	for e in all:
		e.set("off", p)
		e.begin()
	if p:
		guests_home()
		keepers_home()

func get_event(id: String):
	return by_id.get(id)

func begin() -> void:
	keepers_home()
	_lines_said.clear()
	_word_day.clear()
	guests_home()                       # (a game begins or is loaded: they are made once, with the town, so whoever was at an event goes back to their street)
	for e in all:
		e.begin()

# Refresh the stalls and church without advancing side jobs or dialogue.
func sync_hours() -> void:
	for e in all:
		e.sync_hours()

func tick(dt: float) -> void:
	for e in all:
		e.tick(dt)
	_guests_tick(dt)

## whom you mean to talk to (game.gd _find_interaction, which takes the nearest): an event may put one of its own
## before a passer-by of its own (the market: its seller before a shopper beside you at the stall)
func prefer(n):
	for e in all:
		if e.has_method("prefer"):
			n = e.prefer(n)
	return n

## spoken to: is it somebody of an event? (game.gd talk_to)
func talk(n) -> bool:
	for e in all:
		if e.has_method("talk") and e.talk(n):
			return true
	return false

## does an event in full swing call this neighbour with a name now? (rondas.gd, which says who is free)
func calls(id: String) -> bool:
	for e in all:
		if e.open() and e.has_method("calls") and e.calls(id):
			return true
	return false

## the spots of the events in full swing for those it calls
func unique_spots() -> Array:
	var out: Array = []
	for e in all:
		if e.open() and e.has_method("unique_spots"):
			out += e.unique_spots()
	return out

## Those whose own script answers before game.gd's common talk (Koke, Xandro, El Cuartos, El de las faenas...) and
## those who never leave their post: their word about an event in full swing once that day, and then what they
## always say (game.gd _event_word says it and talks to them again). Which of them, and whether only standing at it:
## the event's own word_key(n) ("" for none). The user, 7 Dec 2026: «pon frases sobre el Mercao a los NPCs únicos
## que les falten».
var _word_day := {}                 # id -> the day they last said it

func word_of(n) -> Array:
	if paused or n == null or not is_instance_valid(n):
		return []
	var id := String(n.id)
	if id == "" or int(_word_day.get(id, -1)) == int(G.day_n):
		return []
	for e in all:
		if not e.open() or not e.has_method("word_key"):
			continue
		var key: String = e.word_key(n)
		if key == "" or Loc.raw(key) == null:
			continue
		_word_day[id] = int(G.day_n)
		var pool: Array = Loc.t(key)
		return pool[0] if not pool.is_empty() and pool[0] is Array else pool
	return []

# ================= the events' errands =================
## An event may have an errand of its own (El Mercao': Josefa's knickers, bragas.gd). game.gd, marcas.gd (the
## register's script "eventos") and inventario.gd ask here, and each event answers for its own: who has it for you
## (givers), something sold on the spot (the event's sale_on / sale_buy / sale_prompt / sale_spot), the errands' slot by its id
## (side_show, side_drop), whom it is handed to (side_talk) and what it has put in your pockets (carried).
func givers(free_hands: bool) -> Array:
	var out: Array = []
	if paused:
		return out
	for e in all:
		if e.has_method("givers"):
			out += e.givers(free_hands)
	return out

func _seller():
	if paused:
		return null
	for e in all:
		if e.has_method("sale_on") and e.sale_on():
			return e
	return null

func can_buy() -> bool:
	return _seller() != null

func buy() -> void:
	var e = _seller()
	if e != null:
		e.sale_buy()

func buy_prompt() -> String:
	var e = _seller()
	return e.sale_prompt() if e != null else ""

func buy_spot() -> Vector3:
	var e = _seller()
	return e.sale_spot() if e != null else Vector3.ZERO

func side_show(id: String) -> bool:
	for e in all:
		if e.has_method("side_show") and e.side_show(id):
			return true
	return false

func side_drop(id: String) -> bool:
	for e in all:
		if e.has_method("side_drop") and e.side_drop(id):
			return true
	return false

## you bring them what an event's errand sent you for: handed over before anything of their own talk (game.gd talk_to,
## beside the orders' hand-over; the market's weekly errand: recao.gd)
func hand_over(n) -> bool:
	if paused:
		return false
	for e in all:
		if e.has_method("hand_over") and e.hand_over(n):
			return true
	return false

func side_talk(n) -> bool:
	if paused:
		return false
	for e in all:
		if e.has_method("side_talk") and e.side_talk(n):
			return true
	return false

func carried() -> Array:
	var out: Array = []
	for e in all:
		if e.has_method("carried"):
			out += e.carried()
	return out

# ================= in the Agenda and on the radio =================
## the Agenda's Eventos page: a card for each event, on or not ({name, state, lines}: game.gd _comunidad_page)
func agenda() -> Array:
	var out: Array = []
	for e in all:
		if e.has_method("agenda"):
			out.append(e.agenda())
	return out

## A line under a new song's card on the car radio, once a day: what is on today, or comes tomorrow (game.gd
## _song_changed). The radio is only music, so it is a written note, not a voice.
var _radio_day := -1

func radio_note() -> String:
	if paused or int(G.day_n) == _radio_day:
		return ""
	for e in all:
		if e.has_method("radio"):
			var s: String = e.radio()
			if s != "":
				_radio_day = int(G.day_n)
				return s
	return ""

## the events' marks on the maps: [{p, kind}], with the shops' (minimap.gd _shop_icon)
func marks() -> Array:
	var out: Array = []
	for e in all:
		if e.has_method("marks"):
			out += e.marks()
	return out

## is something named `id` (a race's route...) to keep off an event that is there now?
func blocks(id: String) -> bool:
	for e in all:
		if e.has_method("routes_off") and (e.routes_off() as Array).has(id):
			return true
	return false

## a generic talk's dialogues: now and then one about an event that is on or coming, instead of the usual ones
func gossip(usual: Array, n) -> Array:
	for e in all:
		if e.has_method("gossip"):
			var lines: Array = e.gossip(n)
			if not lines.is_empty():
				return [lines.pick_random()]
	return usual

## the events that are there now
func on_now() -> Array:
	return all.filter(func(e): return e.on())

## the events in full swing now
func open_now() -> Array:
	return all.filter(func(e): return e.open())

## is this spot inside an event that is there now? (traffic, races and the like keep out of it)
func covers(p: Vector2) -> bool:
	for e in all:
		if e.on():
			var b: Array = e.bounds()
			if p.distance_to(b[0]) < float(b[1]) + 8.0:
				return true
	return false

# ================= the neighbours with a place of their own =================
## Those with a name who keep to a street or a corner of their own, by a script of their own (or none: Dolores) and
## not by rondas.gd's rounds, go to an event that calls them as the others do (the user, 6 Dec 2026: "todos los NPCs
## únicos que no tengan que estar en otra posición (trabajando, misiones), estarán participando en el Evento"; and of
## these: "Dolores que vaya también, pero que no hable de su conversación de la calle, solo frases del Mercado,
## también Feliciano. Vasile que venda don sifón me parece buena idea").
## Their script is the game's property of the same name. What it may have, and what is made of it:
##   waiting(), event_busy()                   their hour to be somewhere of their own (Feliciano at Henry's door on
##                                             Thursdays, Vasile asleep): not called. A habit that is neither work
##                                             nor a mission gives way instead: El Pochi's hours by the Calasanz
##                                             (pochi.gd by_school; the user, 7 Dec 2026: "al ser un evento y no dar
##                                             él misión ni trabajar sus horarios cambian, como todos los NPCs")
##   start() and go() or street()              where they are put back, and their beat (El Pochi's go() does it all)
##   roams()                                   Feliciano's corners: put at the first, and his script walks him on
##   none of them (Dolores)                    back where she was taken from, with the beat she had
## They are taken there and brought back only where nobody sees them go or arrive and far from you (as rondas.gd
## _move). At the event they stand about before the stalls, a spot each (the event's unique_spots(): a walker's side
## of the street is where the stalls stand), or at a spot of their own if the event has one for them (guest_spot:
## Vasile's pitch). The event may also have guest_came / guest_went (its props for them) and guest_talk (what they
## say there instead of their own talk).
const GUESTS := ["foski", "edut", "pochi", "feliciano", "dolores", "vasile"]
const GUEST_BUSY := ["waiting", "event_busy"]
const GUEST_EVERY := 3.0
const GUEST_STAY := [150.0, 300.0]          # seconds before a stall, then before another
const GUEST_FAR := 120.0                    # nearer you than this nobody is taken anywhere (rondas.gd WALK_NEAR)

var _guests := {}                   # id -> {p: their spot at the event, until, e: the event, beat, from: as they were taken}
var _gt := 0.0

func _guests_tick(dt: float) -> void:
	_gt -= dt
	if _gt > 0.0:
		return
	_gt = GUEST_EVERY
	if G.phase == "play" or G.phase == "free":
		guests_sync()
		keepers_sync()

## who is there and who is not, as this hour has it (`force`: at once, seen or not -- the self-test)
func guests_sync(force := false) -> void:
	for id: String in GUESTS:
		var n = G.named.get(id)
		var own = G.get(id)                      # (their script, if they have one)
		if n == null or not is_instance_valid(n):
			_guests.erase(id)
			continue
		if G.talk_npc == n or (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
			continue                             # (talking to you: not moved)
		if _guests.has(id) and n.walker:
			_guest_gone(id, n)                   # (their own script has taken them off)
		var e = _calling(id, n, own)
		if e == null:
			if _guests.has(id):
				_guest_back(id, n, own, force)
			continue
		if _guests.has(id) and G.time < float(_guests[id]["until"]):
			continue
		var to = e.guest_spot(id) if e.has_method("guest_spot") else null
		var own_spot: bool = to is Vector2
		if not own_spot:
			var spots: Array = e.unique_spots()
			if spots.is_empty():
				continue
			to = spots.pick_random()
		if force or _unseen(n.p, to):
			var came: bool = not _guests.has(id)
			var was: Dictionary = _guests.get(id, {"beat": n.beat, "from": n.p})
			G.paseos.settle(n)
			_guest_put(n, to)
			n.still = own_spot
			_guests[id] = {"p": to, "until": INF if own_spot else G.time + randf_range(GUEST_STAY[0], GUEST_STAY[1]), "e": e, "beat": was["beat"], "from": was["from"]}
			if came and e.has_method("guest_came"):
				e.guest_came(id, n)

## everybody back in their place at once, seen or not (a game begins or is loaded; the Events put off)
func guests_home() -> void:
	for id: String in _guests.keys():
		var n = G.named.get(id)
		if n != null and is_instance_valid(n):
			_guest_back(id, n, G.get(id), true)
	_guests.clear()

## at an event now?
func guest_at(id: String) -> bool:
	return _guests.has(id)

## spoken to at an event: what they say there, if the event has something of its own for them (game.gd talk_to,
## before their own talk)
func guest_talk(n, chat_only := false) -> bool:
	if n == null or not _guests.has(String(n.id)):
		return false
	if G.rondas != null and G.rondas.wanted(n):
		return false                             # (a mission or an errand of yours wants them: that comes first)
	var e = _guests[String(n.id)]["e"]
	return e != null and e.has_method("guest_talk") and e.guest_talk(String(n.id), n, chat_only)

## the event that calls them now, if they are free to go: no mission wants them (rondas.gd wanted), the ham riot
## has not got them, and it is not their hour to be somewhere of their own
func _calling(id: String, n, own):
	if G.rondas == null or G.rondas.wanted(n):
		return null
	if G.get("motin") != null and G.motin != null and G.motin.has(n):
		return null
	if own != null:
		for m: String in GUEST_BUSY:
			if own.has_method(m) and bool(own.call(m)):
				return null
	for e in all:
		if e.has_method("unique_spots") and e.has_method("calls") and e.open() and e.calls(id):
			return e
	return null

func _unseen(from: Vector2, to: Vector2) -> bool:
	return from.distance_to(G.player.p) > GUEST_FAR and not G.sees(from) and not G.sees(to)

func _guest_put(n, to: Vector2) -> void:
	n.on_feet()                              # (knocked over where they were: up again where they go, npc.gd)
	n.p = to
	n.global_position = MapData.at(to, MapData.foot(to) - MapData.height(to))
	n.state = "idle"
	n.reset_physics_interpolation()
	n.home = to
	n.still = false
	n.sync()

## no longer the event's: its props for them away, the record dropped (they are where their own script has them)
func _guest_gone(id: String, n) -> void:
	var e = (_guests[id] as Dictionary).get("e")
	_guests.erase(id)
	if e != null and e.has_method("guest_went"):
		e.guest_went(id, n)

## back in their own place, as they were; false while somebody would see it
func _guest_back(id: String, n, own, force: bool) -> bool:
	var rec: Dictionary = _guests[id]
	var to: Vector2 = rec["from"]
	if own != null and own.has_method("start"):
		to = own.start()
	elif own != null and own.has_method("roams"):
		to = (own.roams() as Array)[0]
	if not force and not _unseen(n.p, to):
		return false
	_guest_put(n, to)
	if own != null and own.has_method("go"):
		own.go(false)                            # (El Pochi's own way on to his streets)
	elif own != null and own.has_method("street"):
		n.beat = own.street()
		n.walker = not (n.beat as Dictionary).is_empty()
	elif own == null or not own.has_method("roams"):
		n.beat = rec["beat"]                     # (Dolores: the street she was taken from)
		n.walker = not (n.beat as Dictionary).is_empty()
	_guest_gone(id, n)
	return true

# ================= those who keep a shop, out of its hours =================
## Whoever is out for a walk with their shop shut (paseos.gd take: the shops', the bars', the post office's, the
## bank's people and the like) is called as anybody is (the user, 6 Dec 2026: "todos los NPCs únicos que no tengan
## que estar en otra posición (trabajando, misiones), estarán participando en el Evento"; 7 Dec: go ahead): off their
## walk to a spot before the stalls, and back to it once the event no longer calls them, both only where nobody sees
## it and far from you. Their shop opening, or a mission of yours wanting them, is paseos.gd's business as ever
## (back, fetch): it finds them there as anywhere.
var _keepers := {}                  # id -> {p: their spot at the event, until}

func keepers_sync(force := false) -> void:
	if G.get("paseos") == null or G.paseos == null:
		return
	var out: Array = G.paseos.out_ids()
	for id in _keepers.keys():
		if not out.has(id):
			var gone = G.named.get(id)
			if gone != null and is_instance_valid(gone) and G.paseos.out(gone):
				gone.home = G.paseos._out[id]["home"]      # (walking back for a mission of yours: paseos.gd fetch)
			_keepers.erase(id)                   # (behind their counter again, or on their way to it)
	for id in out:
		var n = G.named.get(id)
		if String(id) == "" or n == null or not is_instance_valid(n) or GUESTS.has(id):
			continue
		if G.talk_npc == n or (G.dlg != null and G.dlg.get("from") == n):
			continue                             # (talking to you: not moved)
		var e = _keeper_calling(String(id), n)
		if e == null:
			if _keepers.has(id) and (force or _unseen(n.p, G.paseos.walk_spot(n))):
				G.paseos.walk_again(n)
				_keepers.erase(id)
			continue
		if _keepers.has(id) and G.time < float(_keepers[id]["until"]):
			continue
		var spots: Array = e.unique_spots()          # (the free ones: nobody within a step of them)
		if spots.is_empty():
			continue
		var to: Vector2 = spots.pick_random()
		if force or _unseen(n.p, to):
			G.paseos.stand_at(n, to)
			_keepers[id] = {"p": to, "until": G.time + randf_range(GUEST_STAY[0], GUEST_STAY[1])}

## everybody back to their walk at once, seen or not (a game begins; the Events paused; the self-test)
func keepers_home() -> void:
	for id in _keepers.keys():
		var n = G.named.get(id)
		if n != null and is_instance_valid(n) and G.get("paseos") != null and G.paseos != null:
			G.paseos.walk_again(n)
	_keepers.clear()

func keeper_at(id: String) -> bool:
	return _keepers.has(id)

func _keeper_calling(id: String, n):
	if n.away or n.state == "fly" or n.state == "down" or n.state == "busy":
		return null
	if G.rondas == null or G.rondas.wanted(n) or G.paseos._wanted(n):
		return null
	if G.get("motin") != null and G.motin != null and G.motin.has(n):
		return null
	# Loli takes her own moped to the fairground and walks to the olives.
	if id == "loli" and (G.paseos.loli.activity in ["patos","mercao","cafe"] or G.paseos.horarios.walking(n)):
		return null
	# Fashion outings own their market trip and must be back before opening.
	if id.begins_with("moda_") and G.tiendas_ropa.shifts.activity.get(id) != "misa":
		return null
	for e in all:
		if e.has_method("unique_spots") and e.has_method("calls") and e.open() and e.calls(id):
			return e
	return null

# ================= a word about it =================
## Spoken to while standing at an event in full swing, whoever has a name and a line of their own about it (Loc
## "<their id>_<the event's ID>": one dialogue) says it, the first time and every other time after, so that their own
## talk goes on (game.gd _chat: the rounds' people, the shopkeepers out of their hours, whoever's spot is there, and
## Foski and El Pochi among the guests). Not NO_LINE: theirs is guest_talk() (Dolores, Feliciano, Vasile) or word_of() (Eduț).
const NO_LINE := ["dolores", "feliciano", "vasile", "edut"]
var _lines_said := {}               # id -> how many talks at an event

func line_of(n) -> Array:
	var id := String(n.id)
	if id == "" or NO_LINE.has(id):
		return []
	for e in all:
		if not e.open():
			continue
		var b: Array = e.bounds()
		if (n.p as Vector2).distance_to(b[0]) > float(b[1]) + 8.0:
			continue
		var key := "%s_%s" % [id, String(e.ID)]
		if Loc.raw(key) == null:
			continue
		var k: int = int(_lines_said.get(id, 0))
		_lines_said[id] = k + 1
		return Loc.t(key) if k % 2 == 0 else []
	return []
