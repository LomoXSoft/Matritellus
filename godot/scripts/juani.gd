extends RefCounted
## Juani La Apariciones and the apparition of the cemetery: the story's mission after «La Estación No Se Cierra» (the
## user, 9 Dec 2026). Alberto's thanks for the station end with a word of a strange woman at the cemetery who has been
## going round it for days talking to herself. She is there, among the graves, praying under her breath: middle-aged,
## her hair dark (not white), a dark crocheted shawl, a cross at her neck.
##
##   - Face to face she tells of the miracle she saw there one night: a figure with a beard, among the cypresses, that
##     shone like the monstrance at Corpus. Do you believe in spirits? (two answers, two replies). She knows you do the
##     town favours (and that you are skint of P.C., if you are): would you meet her here after dark, to catch the
##     apparition and have proof, so that they stop calling her mad? She gives you her video camera (a key item: through
##     your own eyes with «REC» and a camcorder's look, anywhere: camara.gd).
##   - Any time at night (21:00 to 7:00) talk to her and it begins; by day, «ahora no, que hay mucha luz todavía».
##   - The hunt: wind, an eerie drone, fog. A black shadow moves among the graves whispering (heard where it is), seen
##     only through the camera (night shot, green). Kept in the centre square the meter fills; out of it, it drains.
##     Full, the camera's light shows what it was: an old woman who complains of the light, a dog that runs off, the
##     caretaker cleaning who says you are getting on his nerves while he works. The Juani's word after each, a small
##     fright between them (a gust, a bell, an owl). After the three she gives up: maybe it was no apparition.
##   - Then (a scene of its own, shots, lights): a white see-through figure among the cypresses; you both scream and
##     run. The camera goes back to it, a light from the side: it is the Tío Gerardo, out of the mill white with flour
##     from head to beard, taking the short cut home. He should maybe have a shower: he frightens people. You two never
##     know: at the gate, the Juani gives you the reward (+5 P.C., +10 of her trust; the camera is yours) and still
##     swears the Corpus one was true.
##   - Leaving the cemetery, the day coming or the car: the hunt is put off (the Juani waits another night). A game
##     loaded starts it again from the talk. Never in the Modo Golismeo.
##
## Kept in G.stats: "ju_seen" (game hours), "ju_met", "ju_cree", "ju_on", "camara", "ju_done", "ju_done_h".

const PC := 5
const TRUST := 10
const POOR := 10                    # fewer P.C. than this: "andas pelao de P.C."
const TITLE := "ju_title"
const KEYS := ["ju_seen", "ju_met", "ju_cree", "ju_on", "camara", "ju_done", "ju_done_h"]
const KINDS := ["vieja", "perro", "conserje"]
const HOLD := 3.0                   # seconds in the centre square to fill the meter
const LEAK := 0.2                   # the meter lost a second out of it
const REACH := 38.0                 # how far the camera's light reaches
const SPEED := {"vieja": 0.55, "perro": 0.9, "conserje": 0.75}

## her look (the user, 9 Dec 2026: «tipo beata, ojos verdes, chal, cadena con un crucifijo de plata, pelo largo y rubio,
## gafas de gato azules y pestañas largas y uniceja»)
const LOOK := {"top": 25, "shirt": 0x3a2f45, "skin": 0xe6b48e, "hair": 0xe0c070, "hair_style": 15, "canas": 0, "brows": 2,
	"brow_color": 0x8a6a3a, "eyes": 1, "eye_color": 0x3f7d4a, "face": 0, "earrings": 5, "pendant": 3, "toquilla": 0x1b1b1f,
	"shoe_type": 13, "shoes": 0x1b1b1f, "build": 1.06, "scale": 0.97, "hat": "", "glasses": 8, "glasses_color": 0x2f6bb5, "lashes": 2}
## the caretaker is Wenceslao El Multiusos, broom and all (multiusos.gd)
const CONSERJE: Dictionary = preload("res://scripts/multiusos.gd").LOOK

var G
var cm                              # world.cementerio
var n                               # the Juani (npc.gd)
var quiet_test := false
var _t := 0.0
var _walk: Array = []               # her own path round the walks
var _wait := 0.0
var _bark_t := 4.0
var presagios = preload("res://scripts/presagios.gd").new()
const WEEK := [
	["iglesia","cementerio"], ["mercao","caridad"], ["cementerio","paca"],
	["iglesia","centro"], ["casa","cementerio"], ["compras","plaza"], ["misa","casa"]
]
const HURRY := 3.8
const ROOMS := ["compras","comida"]
var venue := "cementerio"
var _pace := 1.3
var _rushing := false
# the hunt
var hunt := {}                      # {} none; else {i, order, kind, fig, dog, path, pi, pause, meter, state, said_t}
var _mats: Array = []               # [mesh, its material_override] of the figure now a shadow
var _shadow_mat: StandardMaterial3D
var _ghost_mat: StandardMaterial3D
var _whisper: AudioStreamPlayer3D
var _drone: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _one: AudioStreamPlayer
var _snd := {}                      # the sounds made for it (made once)
var _fog_was := -1.0
var _found := 0
var _before := "play"               # the phase before her question (G.ask leaves it at "talking")
# the scene at the end
var _fin := {}                      # {ghost, lights, run_j, alpha}

func setup(game) -> void:
	G = game
	var args := OS.get_cmdline_user_args()
	quiet_test = args.has("--selftest") and not args.has("--juani")
	cm = G.world.get("cementerio") if G.get("world") != null and G.world != null else null
	if cm == null or G.get("luto") == null or G.luto == null or G.luto.lanes_u.is_empty():
		return
	n = G._make_npc("juani", LOOK.duplicate(), "adult_f", G.luto._node(3, 4) + Vector2(0.0, 1.2))
	presagios.setup(G,n)
	n.still = true
	_pace = n.wspeed
	n.sync()
	if done():
		n.lines_key = "juani_despues"

## a game begun or loaded: a hunt under way is dropped (it starts again from her talk)
func restore() -> void:
	presagios.reset()
	checkout.stop()
	_bark_t = 4.0
	_clear()
	_t = 0.0
	if n != null and is_instance_valid(n):
		n.lines_key = "juani_despues" if done() else "juani"
		_walk.clear()
		_wait = 0.0
		G.paseos.horarios.clear(n.id)
		_arrive("cementerio", G.luto._node(3,4) + Vector2(0,1.2), true)
		if G.paseos.on and not G.rondas.zones.is_empty():
			sync_routine(true)

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func night() -> bool:
	return G.camara.is_night(float(G.clock)) if G.get("camara") != null and G.camara != null else (float(G.clock) >= 21.0 or float(G.clock) < 7.0)

func unlocked() -> bool:
	return G != null and n != null and not G.chavisca and G.get("plataforma") != null and G.plataforma != null and G.plataforma.done()

func done() -> bool:
	return bool(G.stats.get("ju_done", false))

func hunting() -> bool:
	return not hunt.is_empty() or not _fin.is_empty()

func active() -> bool:
	return G.side != null and String(G.side.get("id", "")) == "juani"

## where it stands: "" (not yet), "meet" (her story and her favour), "noche" (the camera given: at night, with her), "done"
func stage() -> String:
	if done():
		return "done"
	if not unlocked():
		return ""
	if bool(G.stats.get("ju_on", false)):
		return "noche"
	return "meet"

# ------------------------------------------------------------------ her rounds

const CHECKOUT := [[0,1,"difuntos"],[0,1,"turno_juani"]]
var checkout = preload("res://scripts/corrillos.gd").Seated.new()

func _checkout(dt: float) -> void:
	if venue=="compras" and G.indoors and G.inside_of==G.world.mercamona.tienda and G.paseos.on and free_time():
		var clerk = G.mostrador.clerks.get("cajera_mercamona")
		if is_instance_valid(clerk) and not clerk.away and not n.away and clerk.visible and n.visible \
				and clerk.state=="idle" and n.state=="idle" and not clerk.is_barking() and not n.is_barking() \
				and n.p.distance_squared_to(clerk.p)<8*8 and G.talk_npc==null:
			checkout.tick(dt,G,[n,clerk],CHECKOUT)
			return
	if checkout.turn!=0 or checkout.wait!=2.0:
		checkout.stop()

func tick(dt: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	if not hunt.is_empty():
		_hunt_tick(dt)
	if not _fin.is_empty():
		_fin_tick(dt)
	presagios.tick(dt)
	_checkout(dt)
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if not hunting():
		if free_time() and G.paseos.on:
			sync_routine()
		if venue == "cementerio" and n.still and not n.away:
			_rounds(0.5)
	_mutter(0.5)
	if quiet_test or not unlocked():
		return
	if not G.stats.has("ju_seen"):
		G.stats["ju_seen"] = now_h()

## In Historia her full cemetery circuit remains available up to the reward,
## including the daytime wait for a second attempt with the camera.
func free_time() -> bool:
	return (G.chavisca or done()) and not active() and not hunting()

func _plan() -> String:
	var hour: float = G.clock
	if hour >= 9.0 and hour < 13.5:
		var morning: String = WEEK[G.weekday][0]
		if morning == "mercao":
			var market = G.eventos.get_event("mercao")
			if market == null or not market.open():
				morning = "casa"
		if morning == "compras" and (G.world.mercamona == null or G.world.mercamona.tienda == null or not G.world.mercamona.open_at(G.weekday,hour)):
			morning = "casa"
		if morning != "casa":
			return morning
	if hour >= 12.0 and hour < 17.0:
		# Break the long journeys at the bar instead of starting a walk
		# across town right before her next visit.
		if G.weekday in [0,2,3,4] and G.world.trasgo != null and G.world.trasgo.dentro != null:
			return "comida"
		return "vuelta"
	if hour >= 17.0 and hour < _evening_end():
		var afternoon: String = WEEK[G.weekday][1]
		if afternoon == "caridad" and G.world.caridad == null:
			return "plaza"
		if afternoon == "centro" and (G.world.centro_dia == null or not G.world.centro_dia.open_at(G.weekday,hour)):
			return "casa"
		if afternoon == "cementerio" and G.weekday != 4 and hour >= 19.5:
			return "casa"
		return afternoon
	return "casa"

# Two long vigils, never on the Friday she flees the cemetery.
func _evening_end() -> float:
	return 23.5 if G.weekday in [1,5] else 21.0

# Enter La Caridad through the gap beside the avenue. Keep the bench and
# Ángelus's place on the west side of the fountain clear.
func _park_path() -> Array:
	var park = G.world.caridad
	return [park.spot(-33.7,15.0),park.spot(-32.2,14.4),park.spot(-25.0,10.2),
		park.spot(-19.1,7.5),park.spot(-19.3,3.8)]

func _destination(place: String) -> Vector2:
	var square: Vector2 = G.rondas.zones.square.front()
	match place:
		"iglesia":
			return G.rondas.zones.church.front()
		"misa":
			var mass = G.eventos.get_event("misa")
			if mass != null and mass.gente != null and mass.here():
				var point: Vector2 = mass.gente.pick(false)
				return point if point.is_finite() else mass.gente.mouth()
			return G.rondas.zones.church.front()
		"mercao":
			var stalls: Array = G.eventos.get_event("mercao").unique_spots()
			return G.paseos.horarios.closest(stalls,square) if not stalls.is_empty() else square
		"cementerio":
			return G.luto._node(3,4)
		"parada":
			return cm.bus_stop
		"caridad":
			return _park_path().back()
		"paca":
			return square + Vector2(1.5,0)
		"comida":
			return G.world.trasgo.dentro.spot(-4.75,8.52)
		"plaza","vuelta":
			return square
		"compras":
			return G.world.mercamona.tienda.INSIDE + Vector2(2.0,6.0)
		"centro":
			return G.world.centro_dia.WALK[-1]
	return G._pavement(square + Vector2(58,74))

func _arrive(place: String, to: Vector2, relocate: bool) -> void:
	presagios.interrupt()
	_walk.clear()
	_wait = 0.0
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.still = true
	n.home = to
	n.wspeed = _pace
	_rushing = false
	venue = place
	n.away = place == "casa" and (relocate or not G.sees(n.p))
	n.visible = not n.away
	if place == "parada":
		n.h = cm.bus_h
	elif place == "caridad":
		var park = G.world.caridad
		var dir: Vector2 = park.spot(park.FOUNTAIN.x,park.FOUNTAIN.y)-to
		n.h = atan2(dir.x,dir.y)
	elif place == "comida":
		n.h = 0.0
	if relocate:
		n.tick_bark(INF)
		G.paseos._put(n,to)
	if place=="vuelta":
		G.paseos.stroll(n,to,65.0)

## Join the town's pavements to the cemetery walks at the open arch.
func _gate_path(entering: bool) -> Array:
	var L = G.luto
	var aisle := []
	var start: Vector2i = Vector2i(3,4) if entering else L._nearest(n.p)
	for cell in L._route(start, Vector2i(0,4)):
		aisle.append(L._node(cell.x, cell.y))
	aisle.append(cm.gate_out)
	aisle.append(cm.gate_in)
	if not entering:
		return aisle
	aisle.reverse()
	return G.paseos.route(n.p,cm.gate_in) + aisle.slice(1)

func sync_routine(reset := false) -> void:
	if not is_instance_valid(n) or not free_time():
		return
	var H = G.paseos.horarios
	var mass = G.eventos.get_event("misa")
	if mass != null and mass.gente != null and mass.gente.held.has(n.id):
		return # The procession owns her until she is back outside.
	if reset:
		H.clear(n.id)
	elif G.cine_lock or G.escenas.on or G.rondas._talking(n) or G.paseos.corrillo_with(n) or n.state not in ["idle","walk"]:
		return
	var next := _plan()
	# The cemetery is 2.5 km out of town. Walk to its shelter, then
	# complete the journey off camera just like a change of interior.
	if not reset and venue == "cementerio" and next != "cementerio" and cm.bus_stop != Vector2.ZERO:
		next = "parada"
	if not reset and venue == next and not H.walking(n):
		if H.trips.has(n.id):
			H.cancel(n)
		if next == "casa" and not n.away and not G.sees(n.p):
			n.visible = false
			n.away = true
		return
	if not reset and n.away and G.watching_spawn(n.p):
		return
	var to: Vector2 = H.destination(n,next,_destination)
	if reset:
		_arrive(next,to,true)
		return
	var via := []
	if _rushing and (not n.walker or cm.to_frame(n.p).x < -1.0 or next != "parada"):
		_rushing = false
		n.wspeed = _pace
	# Rebuild the approach if the player starts watching the destination
	# while the trip is in progress. Never route across the cemetery wall.
	var transfer := venue == "parada" or venue in ROOMS or next in ROOMS
	if not transfer and not H.walking(n) and (H._watched(n) or G.watching_spawn(to)):
		if venue == "cementerio" and cm.to_frame(n.p).x >= 0.0:
			via = _gate_path(false)
			if next == "parada":
				# Keep to the wall past the cypress, then skirt the planted island.
				via.append(cm.map_at(-2.8,cm.ISLE_V1 + 1.5))
				via.append(cm.map_at(-12.0,cm.ISLE_V1 + 4.0))
				via.append(cm.map_at(cm.PAVE_U + 0.4,cm.PAVE_V1 - 3.0))
				via.append(to)
			if G.weekday == 4 and G.clock >= 21.0:
				_rushing = true
				n.wspeed = HURRY
				if n.p.distance_to(G.player.p) < 12.0 and G.dlg == null:
					n.bark(Loc.t("ju_prisa"),3.5)
					_bark_t = 12.0
		elif next == "cementerio":
			via = _gate_path(true)
		elif next == "caridad":
			var park_path := _park_path()
			via = G.paseos.route(n.p,park_path.front()) + park_path.slice(1)
		elif venue == "caridad":
			via = _park_path()
			via.reverse()
		elif next == "centro":
			var path: Array = G.world.centro_dia.WALK
			via = G.paseos.route(n.p,path.front()) + path.slice(1)
		elif venue == "centro":
			via = G.world.centro_dia.walk_from(n.p,false)
	var end := 13.5 if G.clock < 13.5 else _evening_end()
	if next in ["vuelta","comida"]:
		end = 17.0
	elif next == "centro":
		end = 20.0
	elif next == "cementerio" and G.weekday != 4 and G.clock >= 17.0:
		end = 19.5
	var move: int = H.trip(n,next,to,end,next in ["casa","parada","vuelta","comida"],Vector2.INF,via,transfer)
	if move != H.WAIT:
		_arrive(next,to,move == H.PLACE)
	elif H.walking(n) and n.away:
		n.away = false
		n.visible = true

## round the walks of the cemetery, a while at a crossing praying, then on (never while you talk to her)
func _rounds(step: float) -> void:
	if presagios.action!="" or G.paseos._in_dialogue(n) or n.state not in ["idle","walk"] or G.paseos.corrillo_with(n):
		return
	if n.p.distance_to(n.home) > 0.6:
		return
	if not _walk.is_empty():
		_walk.pop_front()
		if not _walk.is_empty():
			n.home = _walk[0]
			return
		_wait = randf_range(6.0, 16.0)
		return
	_wait -= step
	if _wait > 0.0:
		return
	var L = G.luto
	var here: Vector2i = L._nearest(n.p)
	var to := Vector2i(clampi(here.x + randi_range(-2, 2), 0, L.lanes_u.size() - 1), clampi(here.y + randi_range(-2, 2), 1, L.lanes_v.size() - 2))
	_walk = []
	for c in L._route(here, to):
		_walk.append(L._node(c.x, c.y))
	if not _walk.is_empty():
		n.home = _walk[0]

## Ambient words use the same head label as the market and street conversations.
func _mutter(step: float) -> void:
	_bark_t -= step
	if _bark_t>0.0 or hunting() or not presagios.ready() or n.is_barking(): return
	presagios.mutter(venue,free_time(),night())
	_bark_t = randf_range(19.0,31.0) if free_time() else randf_range(7.0,12.0)

# ------------------------------------------------------------------ the story around it

## for the marks (marcas.gd): the Juani, while her favour waits, and at night once you have her camera
func givers(_free_hands: bool) -> Array:
	match stage():
		"meet":
			return [n]
		"noche":
			return [n] if night() and not hunting() else []
	return []

## (game.gd _story_visit) go and see her; by day, wait for the night
func visit() -> Array:
	match stage():
		"meet":
			return [Loc.t("obj_ju_meet"), n.p]
		"noche":
			if night():
				return [Loc.t("obj_ju_noche"), n.p]
			return [Loc.t("obj_ju_espera"), null]
	return []

## the objective while hunting
func show() -> void:
	if not active():
		return
	G.hud.set_objective(G._tag(), Loc.t("obj_ju_caza") % [_found, KINDS.size()])
	G.set_target(null, false)

## the errand dropped (game.gd _side_drop)
func abort() -> void:
	if hunt.is_empty():
		if active():
			G.side = null
		return
	_put_off("t_ju_otra")

## talking to somebody: true if it was ours
func talk(who) -> bool:
	if who == null or who != n:
		return false
	if hunting():
		return true
	match stage():
		"meet":
			_talk_meet()
			return true
		"noche":
			if G.side != null and not active():
				G.hud.toast(Loc.t("log_not_now"), 3.5)
				return true
			if not night():
				G.say(n.shown_name(), Loc.t("ju_luz"), n.voice)
				return true
			G.say(n.shown_name(), Loc.t("ju_vamos"), n.voice, _start)
			return true
	return false

func _talk_meet() -> void:
	G.folk.meet("juani")
	_before = G.phase
	if G.side != null and not active():
		G.hud.toast(Loc.t("log_not_now"), 3.5)
		return
	if bool(G.stats.get("ju_met", false)):
		G.say(n.shown_name(), Loc.t("ju_otra"), n.voice, _offer)
		return
	G.say(n.shown_name(), Loc.t("ju_intro"), n.voice, func():
		G.ask(n, n.shown_name(), Loc.t("ju_q"), [[Loc.t("ju_q_si"), _believes.bind(true)], [Loc.t("ju_q_no"), _believes.bind(false)]]))

func _believes(yes: bool) -> void:
	G.phase = _before if _before != "talking" and _before != "" else "play"
	G.stats["ju_met"] = true
	G.stats["ju_cree"] = yes
	var lines: Array = (Loc.t("ju_si") if yes else Loc.t("ju_no")).duplicate()
	lines.append_array(Loc.t("ju_favor"))
	if int(G.pc) < POOR:
		lines.append_array(Loc.t("ju_pelao"))
	lines.append_array(Loc.t("ju_cita"))
	if yes:
		G.folk.add("juani", 3)
	G.say(n.shown_name(), lines, n.voice, _offer)

func _offer() -> void:
	G._offer(n, Loc.t(TITLE), _begin, false, "step", func(): G._show_step())

func _begin() -> void:
	G.stats["ju_on"] = true
	G.stats["camara"] = true
	G.say(n.shown_name(), Loc.t("ju_camara"), n.voice, func():
		G.hud.show_card(Loc.t(TITLE), "")
		G.hud.toast(Loc.t("t_ju_camara"), 5.0)
		Sfx.jingle([392, 523, 659, 784])
		G._show_step())

# ------------------------------------------------------------------ the hunt

func _start() -> void:
	if not night() or not hunt.is_empty():
		return
	G.side = {"id": "juani", "stage": "caza", "who": "juani"}
	_found = 0
	var order: Array = KINDS.duplicate()
	order.shuffle()
	hunt = {"i": 0, "order": order, "state": "pause", "t": 2.0, "meter": 0.0, "said_t": 3.0, "lost_t": 0.0}
	_sounds_on()
	if G.camara != null:
		G.camara.breath_on = true
		G.camara.set_on(true, 1)
		G.camara.aim = true
		G.camara.meter = 0.0
		G.camara.say_sub(_juani(Loc.t("ju_sub_empieza").pick_random()), 4.0)
	G._show_step()
	show()

func _juani(text: String) -> String:
	return "%s: %s" % [n.shown_name(), text]

## the hunt put off (out of the cemetery, the day, the car, a game loaded): the Juani waits another night
func _put_off(why: String) -> void:
	_clear()
	if active():
		G.side = null
	if why != "" and G.hud != null:
		G.hud.toast_warning(Loc.t(why), 4.0)
	G._show_step()

func _clear() -> void:
	_drop_fig()
	hunt = {}
	_sounds_off()
	if not _fin.is_empty():
		for l in _fin.get("lights", []):
			if is_instance_valid(l):
				l.queue_free()
		_fin = {}
	if G != null and G.get("camara") != null and G.camara != null:
		G.camara.breath_on = false
	if G != null and G.get("camara") != null and G.camara != null and G.camara.on:
		G.camara.aim = false
		G.camara.meter = -1.0

func _in_cemetery() -> bool:
	if cm == null or G.player == null:
		return false
	return G.player.p.distance_to(cm.map_at(cm.L_N / 2.0, cm.L_W / 2.0)) < 125.0

func _hunt_tick(dt: float) -> void:
	if bool(G.get("paused")):
		return
	if not _in_cemetery() or G.in_car != null:
		_put_off("t_ju_fuera")
		return
	if not night():
		_put_off("t_ju_dia")
		return
	_fog(true)
	_follow_you()
	var C = G.camara
	if C != null and not C.on and G.foot_cam == 1 and C.can() and G.foot_fp():      # (back through your own eyes: the camera up again)
		C.set_on(true, 1)
	if _wind != null:
		_wind.volume_db = move_toward(_wind.volume_db, -11.0, 3.0 * dt)
		if not _wind.playing and randf() < dt * 0.25:
			_wind_on()
	var st: String = hunt["state"]
	hunt["t"] = float(hunt["t"]) - dt
	if st == "pause":
		if hunt.has("fig"):
			_move_fig(dt, true)
		if float(hunt["t"]) <= 0.0:
			_spawn()
		return
	if st == "reveal":
		_move_fig(dt, true)
		return
	# seeking: the shadow wanders, whispers; in the centre square the meter fills
	_move_fig(dt, false)
	var on: bool = C != null and C.on
	var a: float = (0.72 + 0.18 * sin(Time.get_ticks_msec() * 0.011) * sin(Time.get_ticks_msec() * 0.0047)) if on else 0.0
	_shadow_mat.albedo_color.a = a
	var pt: Vector3 = _fig_point()
	var seen: bool = on and C.centred(pt, REACH) and _clear_view(pt)
	var m: float = float(hunt["meter"])
	m = minf(1.0, m + dt / HOLD * C.steady()) if seen else maxf(0.0, m - dt * LEAK)
	hunt["meter"] = m
	if on:
		C.meter = m
		C.aim = true
		var near: float = clampf(1.0 - (G.player.p as Vector2).distance_to(hunt["p"]) / 25.0, 0.0, 1.0)
		C.stir(0.25 + 0.35 * near + 0.3 * m)              # (the breath quicker and the hand worse, near it and filling)
	hunt["said_t"] = float(hunt["said_t"]) - dt
	if float(hunt["said_t"]) <= 0.0:
		hunt["said_t"] = randf_range(6.0, 9.0)
		_point_out(pt, on)
	if m >= 1.0:
		_reveal()

## where the Juani says it is: left, right, behind you, there; or that the camera is off
func _point_out(pt: Vector3, on: bool) -> void:
	var C = G.camara
	if C == null:
		return
	if not on:
		G.hud.toast(_juani(String(Loc.t("ju_sub_enciende").pick_random())), 3.0)
		return
	var f: Vector3 = -G.cam.global_transform.basis.z
	var d: Vector3 = pt - G.cam.global_position
	var fw := Vector2(f.x, f.z).normalized()
	var dw := Vector2(d.x, d.z).normalized()
	var ang: float = fw.angle_to(dw)
	var key := "ju_sub_alli"
	if absf(ang) > 2.2:
		key = "ju_sub_detras"
	elif ang > 0.5:
		key = "ju_sub_der"
	elif ang < -0.5:
		key = "ju_sub_izq"
	C.say_sub(_juani(String(Loc.t(key).pick_random())), 3.2)

## nothing solid between the camera and it (the graves, a pantheon, a cypress's trunk)
func _clear_view(pt: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = G.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(G.cam.global_position, pt, 1)
	var hit := space.intersect_ray(q)
	return hit.is_empty() or (hit.position as Vector3).distance_to(pt) < 1.2

## the Juani a step behind you, to one side
func _follow_you() -> void:
	if (G.dlg != null and G.dlg.get("from") == n):
		return
	var back := Vector2(sin(G.player.h), cos(G.player.h))
	var want: Vector2 = G.player.p - back * 2.0 + Vector2(back.y, -back.x) * 1.1
	if n.p.distance_to(want) > 2.2:
		n.home = want
		n.wspeed = 1.5

func _fig_point() -> Vector3:
	var p: Vector2 = hunt["p"]
	return Vector3(p.x, MapData.foot(p) + (0.45 if hunt["kind"] == "perro" else 1.1), p.y)

## the next shadow: somewhere along the walks between 14 and 30 m from you, going to and fro between two crossings
func _spawn() -> void:
	var kind: String = hunt["order"][int(hunt["i"])]
	var L = G.luto
	var best := Vector2i(-1, -1)
	var tries := 0
	while tries < 40:
		tries += 1
		var c := Vector2i(randi() % L.lanes_u.size(), randi_range(1, L.lanes_v.size() - 2))
		var d: float = L._node(c.x, c.y).distance_to(G.player.p)
		if d > 14.0 and d < 30.0:
			best = c
			break
	if best.x < 0:
		best = L._nearest(G.player.p + Vector2(20.0, 0.0))
	var nb: Array = []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c2: Vector2i = best + d
		if c2.x >= 0 and c2.y >= 0 and c2.x < L.lanes_u.size() and c2.y < L.lanes_v.size() and L._edge_ok(best, c2):
			nb.append(c2)
	var other: Vector2i = nb.pick_random() if not nb.is_empty() else best
	var a: Vector2 = L._node(best.x, best.y)
	var b: Vector2 = L._node(other.x, other.y)
	var b2: Vector2 = a.lerp(b, 0.6)
	hunt["path"] = [a, b2]
	hunt["pi"] = 1
	hunt["p"] = a
	hunt["kind"] = kind
	hunt["meter"] = 0.0
	hunt["wait"] = 0.0
	hunt["state"] = "seek"
	hunt["said_t"] = 2.5
	_make_fig(kind, a, atan2((b2 - a).x, (b2 - a).y))
	_whisper_on(true)
	if _drone != null and not _drone.playing:
		_drone.play()
	if _drone != null:
		_drone.volume_db = -14.0
	show()

func _make_fig(kind: String, at: Vector2, h: float) -> void:
	_drop_fig()
	if _shadow_mat == null:
		_shadow_mat = StandardMaterial3D.new()
		_shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_shadow_mat.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		_shadow_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var node: Node3D
	if kind == "perro":
		var d: Dictionary = G.perros._spawn(["galgo", "mastin", "chucho"].pick_random(), at)
		G.perros.list.erase(d)                         # (ours: not one of the town's roaming dogs)
		hunt["dog"] = d
		node = d.get("root")
	else:
		var look: Dictionary
		var voice := "old_f"
		if kind == "vieja":
			look = G.luto._look(false)
			look["toquilla"] = -1
		else:
			look = CONSERJE.duplicate()
			voice = "adult_m"
		var f = G._make_npc("", look, voice, at)
		if kind == "conserje":
			f._hr.add_child(preload("res://scripts/multiusos.gd").broom())
			f.hand_at = Vector3(0.3, 0.86, 0.3)
		f.still = true
		f.walker = false
		f.h = h
		f.sync()
		if f.get("_label") != null and f._label != null:
			f._label.visible = false
		node = f
	hunt["fig"] = node
	hunt["h"] = h
	_mats = []
	if node == null:
		return
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		_mats.append([mi, mi.material_override, mi.cast_shadow])
		mi.material_override = _shadow_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_place_fig(false, 0.0)

func _unshadow() -> void:
	for e in _mats:
		if is_instance_valid(e[0]):
			e[0].material_override = e[1]
			e[0].cast_shadow = e[2]
	_mats = []

func _drop_fig() -> void:
	_whisper_on(false)
	var f = hunt.get("fig")
	var d = hunt.get("dog")
	if d is Dictionary and d.get("root") != null and is_instance_valid(d["root"]):
		d["root"].queue_free()
	elif f != null and is_instance_valid(f):
		G.npcs.erase(f)
		f.queue_free()
	hunt.erase("fig")
	hunt.erase("dog")
	_mats = []

## the figure where hunt["p"] says, facing hunt["h"], walking or not
func _place_fig(moving: bool, dt: float) -> void:
	var f = hunt.get("fig")
	if f == null or not is_instance_valid(f):
		return
	var p: Vector2 = hunt["p"]
	var h: float = hunt["h"]
	if hunt.get("dog") is Dictionary:
		f.global_position = Vector3(p.x, MapData.foot(p), p.y)
		f.rotation.y = h
		var ap: AnimationPlayer = hunt["dog"].get("ap")
		if ap != null:
			var want: String = ("Gallop" if hunt["state"] == "reveal" else "Walk") if moving else "Idle"
			if ap.has_animation(want) and ap.current_animation != want:
				ap.play(want, 0.2)
		return
	f.p = p
	f.home = p
	f.h = h
	f.sync()
	if f.has_method("anim"):
		f.anim(moving, dt, float(SPEED[hunt["kind"]]))

## to and fro between its two points, a pause at each; once found it goes its own way (away from you)
func _move_fig(dt: float, gone: bool) -> void:
	var kind: String = hunt["kind"]
	var p: Vector2 = hunt["p"]
	if gone:
		var away: Vector2 = hunt.get("away", Vector2.ZERO)
		if away == Vector2.ZERO:
			_place_fig(false, dt)
			return
		var spd: float = 6.5 if kind == "perro" else 0.8
		p += away * spd * dt
		hunt["p"] = p
		hunt["h"] = atan2(away.x, away.y)
		_place_fig(true, dt)
		if p.distance_to(G.player.p) > 26.0 and hunt.has("fig"):
			_drop_fig()
		return
	if float(hunt.get("wait", 0.0)) > 0.0:
		hunt["wait"] = float(hunt["wait"]) - dt
		_place_fig(false, dt)
		return
	var path: Array = hunt["path"]
	var to: Vector2 = path[int(hunt["pi"])]
	var d: Vector2 = to - p
	var stp: float = float(SPEED[kind]) * dt
	if d.length() <= stp:
		hunt["p"] = to
		hunt["pi"] = 1 - int(hunt["pi"])
		hunt["wait"] = randf_range(1.5, 4.0)
		_place_fig(false, dt)
		return
	hunt["p"] = p + d.normalized() * stp
	hunt["h"] = lerp_angle(float(hunt["h"]), atan2(d.x, d.y), 1.0 - exp(-6.0 * dt))
	_place_fig(true, dt)
	if _whisper != null:
		_whisper.global_position = _fig_point()

## the meter full: the light, and what it was
func _reveal() -> void:
	var kind: String = hunt["kind"]
	hunt["state"] = "reveal"
	_whisper_on(false)
	if _drone != null:
		_drone.stop()
	_unshadow()
	_shadow_mat.albedo_color.a = 0.0
	_found += 1
	var C = G.camara
	if C != null:
		C.flash()
		C.meter = -1.0
		C.sub_t = 0.0
		C.stir(1.0)
	G.stats["ju_vistas"] = _found
	show()
	var fig = hunt.get("fig")
	var to_you: Vector2 = G.player.p - (hunt["p"] as Vector2)
	hunt["h"] = atan2(to_you.x, to_you.y)
	_place_fig(false, 0.0)
	match kind:
		"perro":
			_play_one("res://assets/audio/dog_%d.wav" % (randi() % 4), -6.0)
			hunt["away"] = -to_you.normalized()
			_after(1.2, func(): G.say(n.shown_name(), Loc.t("ju_tras_perro"), n.voice, _next))
		"vieja":
			G.say(Loc.t("n_ju_vieja"), Loc.t("ju_vieja"), "old_f", func():
				hunt["away"] = -to_you.normalized()
				G.say(n.shown_name(), Loc.t("ju_tras_vieja"), n.voice, _next))
		"conserje":
			if fig != null and is_instance_valid(fig):
				fig.hand_at = Vector3(0.38, 1.1, 0.3)          # (his broom: the hand as if holding it)
			G.say(Loc.t("n_ju_conserje"), Loc.t("ju_conserje"), "adult_m", func():
				hunt["away"] = -to_you.normalized()
				G.say(n.shown_name(), Loc.t("ju_tras_conserje"), n.voice, _next))

## after a while (the scene tree's timer, a quick one in the self-test)
func _after(secs: float, f: Callable) -> void:
	G.get_tree().create_timer(secs / (8.0 if quiet_test or OS.get_cmdline_user_args().has("--selftest") else 1.0)).timeout.connect(f)

## on to the next shadow, after a little fright; or, the three seen, the end
func _next() -> void:
	if hunt.is_empty():
		return
	hunt["i"] = int(hunt["i"]) + 1
	if int(hunt["i"]) >= KINDS.size():
		_drop_fig()
		G.say(n.shown_name(), Loc.t("ju_rinde"), n.voice, _final)
		return
	hunt["state"] = "pause"
	hunt["t"] = 6.0
	hunt["away"] = hunt.get("away", Vector2.ZERO)
	var C = G.camara
	match randi() % 3:
		0:
			_play_snd("bell", -9.0)
		1:
			_play_snd("owl", -7.0)
		_:
			if _wind != null:
				_wind.volume_db = -6.0
	if C != null:
		C.stir(0.85)                                     # (the little fright)
	if C != null and C.on:
		C.say_sub(_juani(String(Loc.t("ju_sub_oido").pick_random())), 3.5)
	_after(4.0, func():
		if not hunt.is_empty():
			_drop_fig())

# ------------------------------------------------------------------ the sounds

func _sounds_on() -> void:
	if _drone == null:
		_drone = AudioStreamPlayer.new()
		_drone.bus = "SFX"
		G.add_child(_drone)
		_wind = AudioStreamPlayer.new()
		_wind.bus = "SFX"
		G.add_child(_wind)
		_one = AudioStreamPlayer.new()
		_one.bus = "SFX"
		G.add_child(_one)
		_whisper = AudioStreamPlayer3D.new()
		_whisper.bus = "SFX"
		_whisper.unit_size = 6.0
		_whisper.max_distance = 45.0
		G.add_child(_whisper)
	_drone.stream = _sound("drone")
	_drone.volume_db = -14.0
	_drone.play()
	_whisper.stream = _sound("whisper")
	_wind_on()

func _wind_on() -> void:
	var paths: Array = G.zonas.WIND if G.get("zonas") != null and G.zonas != null else []
	if paths.is_empty() or _wind == null:
		return
	var s = load(paths.pick_random())
	if s != null:
		_wind.stream = s
		_wind.volume_db = -11.0
		_wind.pitch_scale = randf_range(0.85, 1.05)
		_wind.play()

func _sounds_off() -> void:
	for p in [_drone, _wind, _one]:
		if p != null:
			p.stop()
	_whisper_on(false)
	_fog(false)

func _whisper_on(v: bool) -> void:
	if _whisper == null:
		return
	if v:
		_whisper.global_position = _fig_point() if hunt.has("p") else _whisper.global_position
		_whisper.volume_db = -4.0
		_whisper.pitch_scale = randf_range(0.9, 1.1)
		_whisper.play()
	else:
		_whisper.stop()

func _play_snd(id: String, db: float) -> void:
	if _one == null:
		return
	_one.stream = _sound(id)
	_one.volume_db = db
	_one.play()

func _play_one(path: String, db: float) -> void:
	if _one == null or not ResourceLoader.exists(path):
		return
	_one.stream = load(path)
	_one.volume_db = db
	_one.play()

## the fog thick while it lasts (and as it was afterwards)
func _fog(v: bool) -> void:
	if G.env == null:
		return
	if v:
		if _fog_was < 0.0:
			_fog_was = G.env.fog_density
		G.env.fog_density = maxf(G.env.fog_density, 0.03)
	elif _fog_was >= 0.0:
		G.env.fog_density = _fog_was
		_fog_was = -1.0

## the sounds, made here once (no recording of anyone's): a low drone, a whisper, a bell, an owl, a sting
func _sound(id: String) -> AudioStreamWAV:
	if _snd.has(id):
		return _snd[id]
	var rate := 16000
	var secs := 1.0
	var loop := false
	match id:
		"drone":
			secs = 10.0
			loop = true
		"whisper":
			secs = 4.0
			loop = true
		"bell":
			secs = 3.0
		"owl":
			secs = 1.6
		"sting":
			secs = 1.8
	var nn := int(rate * secs)
	var data := PackedByteArray()
	data.resize(nn * 2)
	var lp := 0.0
	var lp2 := 0.0
	var hp := 0.0
	var prev := 0.0
	var env_f: Array = [randf_range(2.5, 4.0), randf_range(5.0, 7.0), randf_range(1.0, 1.6)]
	for i in range(nn):
		var t := float(i) / rate
		var v := 0.0
		match id:
			"drone":
				var sw := 0.6 + 0.4 * sin(TAU * 0.2 * t)
				v = (sin(TAU * 55.0 * t) + 0.8 * sin(TAU * 55.7 * t) + 0.5 * sin(TAU * 82.4 * t) + 0.3 * sin(TAU * 110.3 * t)) * 0.28 * sw \
					+ 0.05 * sin(TAU * 880.0 * t) * (0.5 + 0.5 * sin(TAU * 0.1 * t))
			"whisper":
				var w := randf_range(-1.0, 1.0)
				lp += (w - lp) * 0.35
				hp = lp - lp2
				lp2 += (lp - lp2) * 0.08
				var e := absf(sin(PI * t * env_f[0])) * absf(sin(PI * t * env_f[2])) * (0.6 + 0.4 * sin(PI * t * env_f[1]))
				e *= clampf(t * 4.0, 0.0, 1.0) * clampf((secs - t) * 4.0, 0.0, 1.0)
				v = hp * 2.6 * e
			"bell":
				for k in [[1.0, 1.0], [2.76, 0.5], [5.4, 0.3], [8.93, 0.15]]:
					v += sin(TAU * 196.0 * float(k[0]) * t) * float(k[1]) * exp(-t * (1.2 + float(k[0]) * 0.4))
				v *= 0.45
			"owl":
				var hoot := 0.0
				for s0: float in [0.0, 0.55, 0.8]:
					var tt: float = t - float(s0)
					if tt > 0.0 and tt < 0.4:
						hoot += sin(TAU * (370.0 - 60.0 * tt) * tt + 0.3 * sin(TAU * 6.0 * tt)) * sin(PI * tt / 0.4)
				v = hoot * 0.5
			"sting":
				for f in [233.0, 247.0, 262.0, 277.0, 466.0]:
					v += (2.0 * fmod(f * t, 1.0) - 1.0) * 0.16
				v *= exp(-t * 1.6) * clampf(t * 30.0, 0.0, 1.0)
				v += randf_range(-1.0, 1.0) * 0.3 * exp(-t * 6.0)
		prev = v
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 14000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.data = data
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = nn
	_snd[id] = s
	return s

# ------------------------------------------------------------------ the end: the white figure, the Tío Gerardo

func _spot(u: float, v: float, y: float) -> Vector3:
	var p: Vector2 = cm.map_at(u, v)
	return Vector3(p.x, MapData.foot(p) + y, p.y)

func _final() -> void:
	hunt = {}
	if G.camara != null:
		G.camara.set_on(false)
	if _drone != null:
		_drone.stop()
	var E = G.escenas
	E.hold()
	E.fade(1.0, 0.8, _final_set)

func _final_set() -> void:
	var E = G.escenas
	# you and her on the walk of cypresses, looking east down it; the figure further on, among the trees
	var you: Vector2 = cm.map_at(40.0, 86.0)
	G.player.p = you
	G.player.h = atan2((cm.map_at(60.0, 86.0) - you).x, (cm.map_at(60.0, 86.0) - you).y)
	G.player.sync()
	n.p = cm.map_at(39.4, 87.5)
	n.home = n.p
	n.h = G.player.h
	n.sync()
	# the Tío Gerardo as he is (his long white beard), white with flour from head to foot
	var g0 = G.named.get("genaro")
	var look: Dictionary = (g0.look_data as Dictionary).duplicate() if g0 != null and is_instance_valid(g0) else {"face": 6, "top": 6, "brows": 1, "hat": "beret"}
	look["skin"] = 0xe8d3bd                  # (pale with flour, a touch of colour left: his long white beard shows on it)
	look["shirt"] = 0xf3f1ec
	look["shirt2"] = 0xeceae4
	look["hair"] = 0xffffff
	look["brow_color"] = 0xffffff
	look["hat_color"] = 0xefeee9
	look["shoes"] = 0xdedbd3
	look["socks"] = 0xe6e3dc
	look["harina"] = true                    # (the beret, the braces and the belt white too: chara.gd)
	look["face"] = 6
	var gp: Vector2 = cm.map_at(60.0, 86.0)
	var ghost = E.extra(look, "old_m", gp, atan2((you - gp).x, (you - gp).y))
	if _ghost_mat == null:
		_ghost_mat = StandardMaterial3D.new()
		_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ghost_mat.albedo_color = Color(0.9, 0.95, 1.0, 0.0)
	_mats = []
	for mi in ghost.find_children("*", "MeshInstance3D", true, false):
		_mats.append([mi, mi.material_override, mi.cast_shadow])
		mi.material_override = _ghost_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if ghost.get("_label") != null and ghost._label != null:
		ghost._label.visible = false
	# the lights: the moon behind it (cold), and a lamp from the side, off until the camera goes back to it
	var back := OmniLight3D.new()
	back.light_color = Color(0.6, 0.72, 1.0)
	back.light_energy = 2.2
	back.omni_range = 9.0
	G.add_child(back)
	back.global_position = _spot(63.0, 86.0, 2.2)
	var side := SpotLight3D.new()
	side.light_color = Color(1.0, 0.86, 0.62)
	side.light_energy = 0.0
	side.spot_range = 14.0
	side.spot_angle = 22.0
	G.add_child(side)
	side.global_position = _spot(56.5, 82.6, 2.6)
	side.look_at(_spot(60.0, 86.0, 1.3))
	_fin = {"ghost": ghost, "lights": [back, side], "alpha": 0.0, "fade_in": true, "run": false, "bob": 0.0}
	_fog(true)
	_sounds_on()
	_whisper_on(false)
	if _drone != null:
		_drone.volume_db = -10.0
	E.fade(0.0, 0.8)
	E.play([
		[_spot(36.6, 87.4, 1.7), _spot(38.3, 87.0, 1.65), _spot(60.0, 86.0, 1.4), _spot(60.0, 86.0, 1.5), 4.5],
		[_spot(52.0, 85.2, 1.5), _spot(55.6, 85.6, 1.55), _spot(60.0, 86.0, 1.5), _spot(60.0, 86.0, 1.6), 3.5],
	], _scream)

func _scream() -> void:
	var E = G.escenas
	_play_snd("sting", -4.0)
	n.hand_at = Vector3(0.42, 1.8, 0.12)
	E.shake(n, 1.6)
	E.talk(n.shown_name(), Loc.t("ju_grito"), n.voice, [
		[_spot(42.6, 88.3, 1.6), _spot(42.2, 88.1, 1.62), _spot(39.4, 87.5, 1.5), _spot(39.4, 87.5, 1.5), 2.0],
	], _run)

func _run() -> void:
	var E = G.escenas
	n.hand_at = null
	var path: Array = []
	for u in [30.0, 18.0, 9.0]:
		path.append([cm.map_at(u, 86.3), null])
	E.lead_speed = 4.6
	E.walk_you(path)
	if G.camara != null:
		G.camara.pant(16.0)                              # (panting all the way to the gate)
	_fin["run"] = true
	_fin["run_to"] = cm.map_at(9.5, 85.2)
	E.shake_amp = 0.06
	E.play([
		[_spot(62.6, 86.5, 1.9), _spot(62.1, 86.3, 1.9), _spot(32.0, 86.0, 1.2), _spot(18.0, 86.0, 1.2), 3.2],
	], _silence)

func _silence() -> void:
	var E = G.escenas
	E.shake_amp = 0.0
	E.lead_speed = 1.25
	_fin["run"] = false
	if _drone != null:
		_drone.stop()
	if _wind != null:
		_wind.volume_db = -20.0
	# you and her out of the picture (at the gate by now)
	G.player.p = cm.map_at(4.0, 86.3)
	G.player.sync()
	n.p = cm.map_at(4.0, 85.0)
	n.home = n.p
	n.sync()
	E.play([
		[_spot(30.0, 86.0, 1.6), _spot(31.0, 86.0, 1.6), _spot(60.0, 86.0, 1.4), _spot(60.0, 86.0, 1.4), 2.6],
		[_spot(55.8, 82.8, 1.55), _spot(57.4, 84.0, 1.6), _spot(60.0, 86.0, 1.5), _spot(60.0, 86.0, 1.55), 4.0],
	], _gerardo)
	_after(3.4, _light_up)

## the lamp from the side, and it is no ghost: the figure solid, white with flour
func _light_up() -> void:
	if _fin.is_empty():
		return
	_fin["fade_in"] = false
	_unshadow()
	var ghost = _fin.get("ghost")
	if ghost != null and is_instance_valid(ghost):
		ghost.global_position.y = MapData.foot(ghost.p)
	var side: SpotLight3D = _fin["lights"][1]
	var tw: Tween = G.create_tween()
	tw.tween_property(side, "light_energy", 7.0, 0.6)
	Sfx.beep(110.0, 0.4, 2, -12.0, -20.0)

func _gerardo() -> void:
	var E = G.escenas
	_light_up()
	E.talk(Loc.t("n_genaro"), Loc.t("ju_gerardo"), "old_m", [
		[_spot(57.6, 84.8, 1.6), _spot(57.8, 85.0, 1.6), _spot(60.0, 86.0, 1.55), _spot(60.0, 86.0, 1.55), 3.0],
		[_spot(58.4, 85.6, 1.5), _spot(58.5, 85.7, 1.5), _spot(60.0, 86.0, 1.62), _spot(60.0, 86.0, 1.62), 3.0],
		[_spot(57.0, 87.6, 1.1), _spot(57.2, 87.5, 1.15), _spot(60.0, 86.0, 1.6), _spot(60.0, 86.0, 1.62), 3.0],
	], _flour)

func _flour() -> void:
	var ghost = _fin.get("ghost")
	if ghost != null and is_instance_valid(ghost):
		var puff := CPUParticles3D.new()
		puff.one_shot = true
		puff.amount = 46
		puff.lifetime = 1.8
		puff.explosiveness = 0.9
		puff.direction = Vector3(0, 1, 0)
		puff.spread = 180.0
		puff.initial_velocity_min = 0.4
		puff.initial_velocity_max = 1.2
		puff.gravity = Vector3(0, -0.25, 0)
		puff.scale_amount_min = 0.12
		puff.scale_amount_max = 0.3
		var qm := QuadMesh.new()
		qm.size = Vector2(0.3, 0.3)
		var mm := StandardMaterial3D.new()
		mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mm.albedo_color = Color(1, 1, 1, 0.55)
		qm.material = mm
		puff.mesh = qm
		ghost.add_child(puff)
		puff.position = Vector3(0, 1.2, 0)
		puff.emitting = true
	G.escenas.play([[_spot(56.0, 86.0, 1.8), _spot(55.0, 86.0, 2.0), _spot(60.0, 86.0, 1.3), _spot(60.0, 86.0, 1.3), 2.2]], func():
		G.escenas.fade(1.0, 0.9, _gate))

## at the gate, outside: the Juani, out of breath, and the reward
func _gate() -> void:
	var E = G.escenas
	E.end()
	for l in _fin.get("lights", []):
		if is_instance_valid(l):
			l.queue_free()
	_fin = {}
	_sounds_off()
	var out: Vector2 = (cm.gate_in - cm.gate_out).normalized()
	var side := Vector2(out.y, -out.x)
	G.player.p = cm.gate_in + out * 3.0
	G.player.h = atan2(-out.x, -out.y)
	G.player.sync()
	n.p = cm.gate_in + out * 3.0 + side * 1.3
	n.home = n.p
	n.h = atan2(-side.x, -side.y)
	n.sync()
	G.cam_yaw = G.player.h
	E.fade(0.0, 0.8)
	G.say(n.shown_name(), Loc.t("ju_premio"), n.voice, _reward)

func _reward() -> void:
	if done():
		return
	G.stats["ju_done"] = true
	G.stats["ju_done_h"] = now_h()
	if active():
		G.side = null
	G.folk.add("juani", TRUST)
	G.add_pc(PC)
	G._refresh_counts()
	G.diario.publish("juani")
	n.lines_key = "juani_despues"
	if G.get("chismes") != null and G.chismes != null:
		G.chismes.mission_over("juani")
	G._mission_done()
	G._show_step()

## the scene's own frame by frame: the figure fading in and floating, the Juani running with you
func _fin_tick(dt: float) -> void:
	var ghost = _fin.get("ghost")
	_fog(true)
	if ghost != null and is_instance_valid(ghost) and bool(_fin.get("fade_in", false)):
		_fin["alpha"] = minf(0.5, float(_fin["alpha"]) + dt * 0.25)
		_fin["bob"] = float(_fin["bob"]) + dt
		_ghost_mat.albedo_color.a = float(_fin["alpha"]) * (0.85 + 0.15 * sin(float(_fin["bob"]) * 7.0))
		var gp: Vector2 = ghost.p
		ghost.global_position.y = MapData.foot(gp) + 0.12 + sin(float(_fin["bob"]) * 1.7) * 0.06
	if bool(_fin.get("run", false)):
		var to: Vector2 = _fin["run_to"]
		var d: Vector2 = to - n.p
		if d.length() > 0.3:
			n.p += d.normalized() * minf(d.length(), 4.4 * dt)
			n.home = n.p
			n.h = atan2(d.x, d.y)
			n.sync()
			n.anim(true, dt, 4.4)
