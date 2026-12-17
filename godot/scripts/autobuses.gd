extends Node
## The buses of the restored bus station (the user, 9 Dec 2026, through Pretil: «podremos ... viajar en los autobuses
## cuando arreglemos la estación»; and to me: «Irá a distintas zonas y afueras (y otros pueblos en futuras
## actualizaciones). De momento cuando te pregunte la recepcionista a donde ir que solo salga el cementerio y el viejo
## Garcilaso de la Vega que ya tiene parada»).
##
## The station is restored with 30 P.C. at its boarded main door (arreglos.gd "estacion"). Restored, the ticket seller
## (taquilla.gd) asks where to: the cemetery (its stop by the gate, Pretil's copy of the old school's shelter:
## world.cementerio.bus_stop / bus_h) or the old Garcilaso (world.colegio.shelter). A ticket costs FARE; the trip is a
## fade to black and you get off at the stop, on foot (your car stays where it was).
## Abandoned, the gumball machine by its door is broken (the user: «Con gacha rota hasta que se repare»).
## Bought at the window, a little scene before the black, as a loading screen (the user, 9 Dec 2026: «una pequeña
## animación del autobús llegando, abriendo la puerta y el jugador subiéndose con fundido a negro al final»): out on the
## platform of the empty bay (Pretil's estacion.gd: bay WRECK_BAY, empty once restored), a coach of the station's model
## drives in nose first, stops, its door slides open, you walk to it and get on, it leaves, black; and at the stop it
## pulls up and you get off (bus_escena.gd, 12 Dec 2026). The action key skips a scene already seen once.

const Parts = preload("res://scripts/parts.gd")
const FARE := 2                       # euros a ticket (mine: a town bus; the user gave no price)
const SAME_STOP := 0.8                # how far before the shelter you get off

var G
var _t := 0.0
var _rota := false                    # the station's gumball machine as it is now
var going := ""                       # a trip under way ("" none): its fade is running

func setup(game) -> void:
	G = game

## the stations where you can go, in the order the ticket seller says them
const STOPS := ["cementerio", "garcilaso"]

func station():
	return G.world.get("estacion") if G != null and G.get("world") != null and G.world != null else null

func restored() -> bool:
	var s = station()
	return s != null and bool(s.get("restored"))

## where the coach in from another town leaves you (viaje.gd): on the platform, where you wait for one (bus_escena.gd),
## your back to its bay; [] with no station
func arrival() -> Array:
	var es = station()
	if es == null or not es.has_method("map_at"):
		return []
	var bay: Dictionary = _bay_of(es)
	var d: Vector2 = bay["d"]
	var n: Vector2 = bay["n"]
	var door_f: Vector2 = (bay["mid"] as Vector2) + d * DOOR_Z - n * (float(bay["wide"]) / 2.0)
	var wait_f: Vector2 = door_f - n * 1.7 - d * 0.6
	var p: Vector2 = es.map_at(wait_f.x, wait_f.y)
	var out: Vector2 = (p - (es.map_at(door_f.x, door_f.y) as Vector2)).normalized()
	return [p, atan2(out.x, out.y)]

## where you get off at a stop, on the map, and which way you face then
func stop_at(id: String) -> Array:
	if G.get("viaje") != null and G.viaje.is_town(id):      # (another town: the coach leaves from here, and viaje.gd says where it sets you down there)
		return G.viaje.bus_spot() if G.viaje.can_go(id) else []
	match id:
		"cementerio":
			var cm = G.world.get("cementerio")
			if cm != null and cm.get("bus_stop") != null and (cm.bus_stop as Vector2) != Vector2.ZERO:
				return [cm.bus_stop, float(cm.get("bus_h")) if cm.get("bus_h") != null else 0.0]
			var gt = G.zonas.gate_of("cementerio", "zone") if G.get("zonas") != null else null      # (until the stop is built: by the zone's gate, past it)
			if gt != null:
				var out: Vector2 = gt["out"]
				var p: Vector2 = (gt["p"] as Vector2) - out * 12.0
				return [p, atan2(-out.x, -out.y)]
		"garcilaso":
			var co = G.world.get("colegio")
			if co != null and co.get("shelter") != null:
				var sh: Vector2 = co.shelter
				var road: Dictionary = MapData.nearest_road(sh)
				var to_road: Vector2 = ((road["p"] as Vector2) - sh)
				to_road = to_road.normalized() if to_road.length() > 0.01 else Vector2(0, 1)
				var p2: Vector2 = sh + to_road * SAME_STOP
				return [p2, atan2(-to_road.x, -to_road.y)]
	return []

# ---------------- the ticket window ----------------
## The ticket seller asks where to (taquilla.gd hands her talk here while the station is restored); true if it did.
## Since the other towns (the user, 12 Dec 2026: «que te pregunte si viajas dentro del pueblo o a fuera. Dentro del
## pueblo salen las paradas y fuera del pueblo de momento solo Camuñas»): first that question, then the stops or the
## towns; with no other town in the game, the stops straight away, as before.
func ticket(who) -> bool:
	if not restored():
		return false
	var before: String = G.phase
	if _far_opts(who, before).is_empty():
		_ask_stops(who, before)
		return true
	var opts: Array = [[Loc.t("bus_dentro"), _ask_stops.bind(who, before)], [Loc.t("bus_afuera"), _ask_far.bind(who, before)],
		[Loc.t("bus_nada"), _no.bind(who, before)]]
	G.ask(who, who.shown_name(), String(Loc.t(_own("bus_donde", who)).pick_random()), opts)
	return true

## each clerk asks in her own words (Loc "<key>_<id>", taquilla.gd), or the plain key
func _own(key: String, who) -> String:
	return key + "_" + String(who.id) if Loc.raw(key + "_" + String(who.id)) != null else key

## round the town: the stops
func _ask_stops(who, before: String) -> void:
	var opts: Array = []
	for id in STOPS:
		if not stop_at(id).is_empty():
			opts.append([Loc.t("bus_a_" + id) % FARE, _buy.bind(who, id, before)])
	opts.append([Loc.t("bus_nada"), _no.bind(who, before)])
	G.ask(who, who.shown_name(), String(Loc.t(_own("bus_q", who)).pick_random()), opts)

## the other towns the coach goes to (viaje.gd)
func _far_opts(who, before: String) -> Array:
	var opts: Array = []
	for town in (G.viaje.TOWNS if G.get("viaje") != null else []):
		if G.viaje.can_go(town) and not stop_at(town).is_empty():
			opts.append([Loc.t("bus_a_" + town) % G.viaje.fare(), _buy.bind(who, town, before)])
	return opts

## out of the town: for now only Camuñas
func _ask_far(who, before: String) -> void:
	var opts: Array = _far_opts(who, before)
	opts.append([Loc.t("bus_nada"), _no.bind(who, before)])
	G.ask(who, who.shown_name(), String(Loc.t(_own("bus_fuera", who)).pick_random()), opts)

## the phase as it was before her question (G.ask leaves it at "talking")
func _back(before: String) -> void:
	G.phase = before if before != "talking" and before != "" else "play"

## just looking: her old words, the user's (Loc "taquillera_line"; the user, 9 Dec 2026, «Si» to keeping them there); since
## the two clerks of 9 Dec, the night one's, and the day one says hers (Loc "<id>_nada")
func _no(who, before := "play") -> void:
	_back(before)
	var k: String = String(who.id) + "_nada"
	G.say(who.shown_name(), Loc.t(k) if Loc.raw(k) != null else Loc.t("taquillera_line"), who.voice)

func _buy(who, id: String, before := "play") -> void:
	_back(before)
	var far: bool = G.get("viaje") != null and G.viaje.is_town(id)
	var fare: int = G.viaje.fare() if far else FARE      # (two tickets with somebody of an errand's beside you: careta.gd)
	if int(G.money) < fare:
		var sk: String = "bus_sin_" + String(who.id) if Loc.raw("bus_sin_" + String(who.id)) != null else "bus_sin"
		G.say(who.shown_name(), [Loc.t(sk) % fare], who.voice)
		return
	var why: String = G.zonas._blocked() if G.get("zonas") != null else ""
	if far:                                       # (to another town: and not in the middle of a mission, viaje.gd)
		why = G.viaje.blocked()
	if why != "":
		G.hud.toast_warning(Loc.t(why), 3.0)
		return
	if not far:
		G.money -= fare
		G._refresh_counts()
		G.stats["bus_viajes"] = int(G.stats.get("bus_viajes", 0)) + 1
	G.say(who.shown_name(), [String(Loc.t("bus_vale").pick_random())], who.voice, func():
		if far:
			G.viaje.buy_ticket(fare, true)
		board(id))

## off you go: black, and you are at the stop
func travel(id: String) -> void:
	var at: Array = stop_at(id)
	if at.is_empty() or going != "":
		return
	going = id
	G.cine_lock = true
	Sfx.noise(0.8, -16.0)
	G.escenas.fade(1.0, 0.7, func(): _arrive(id, at))

func _arrive(id: String, at: Array) -> void:
	var by_coach := _by_coach
	_by_coach = false
	if G.get("viaje") != null and G.viaje.is_town(id):      # (another town: the screen black, viaje.gd takes it from here)
		going = ""
		G.viaje.leave(id, "bus")
		return
	if G.indoors:                                 # (bought at the window, inside the station)
		G.indoors = false
		G.inside_of = null
	G._door_cool = 1.0
	if G.get("zonas") != null:                      # (as a zone's gate does: past none of them yet where you get off)
		G.zonas._here = null
		for o in G.zonas.gates:
			o["was"] = 0.0
	var p: Vector2 = at[0]
	var h: float = at[1]
	G.player.p = p
	G.player.h = h
	G.player.sync()
	G.cam_yaw = h
	G.cam_pos = Vector3(p.x - sin(h) * 1.6, MapData.height(p) + 2.2, p.y - cos(h) * 1.6)
	G.cam_look = MapData.at(p, 1.6)
	G.pull = 0.3
	var landed := func():
		G.cine_lock = false
		going = ""
		Sfx.jingle([392, 523], 0.12)
		G.hud.toast(Loc.t("t_bus_llegas_" + id), 5.0)
	if by_coach and BusEscena.of(G).alight("parada", at, landed):      # (the coach you got on sets you down: bus_escena.gd)
		return
	landed.call()
	G.escenas.fade(0.0, 0.9)

# ---------------- the coach coming in, and you on it ----------------
# The scene is bus_escena.gd's since 12 Dec 2026 (the user: «una escena cinemática de pocos segundos tanto de subida
# como de bajada del autobús, tanto para parada como estación ... Que se pueda saltar si ya se ha visto»): the coach
# comes along the lane, into the bay, you get on, it backs out and is gone; and where you get off, it sets you down.
# What is kept here is the bay and what the self-test reads of the scene.
const BusEscena = preload("res://scripts/bus_escena.gd")
const DRIVE := BusEscena.T_IN         # seconds it takes to come in
const DOOR_Z := BusEscena.DOOR_Z      # the door's middle, from the coach's middle forwards (its front at 4.09)
var boarding := ""                    # the trip whose coach is coming ("" none)
var board_t := 0.0                    # (the scene's own clock, door and coach: the self-test)
var door_open := 0.0
var _coach: Node3D
var _by_coach := false                # you came on the coach (board): it sets you down at the stop, as a scene too

## on board: to the platform in a black, the coach in, the door, you up its step, it goes, black; then the trip
func board(id: String) -> void:
	var es = station()
	var sc = BusEscena.of(G)
	if es == null or stop_at(id).is_empty() or going != "" or boarding != "" or not sc.can("estacion", []):
		travel(id)
		return
	boarding = id
	G.cine_lock = true
	G.escenas.fade(1.0, 0.45, func():
		if G.indoors:                             # (bought at the window, inside the station)
			G.indoors = false
			G.inside_of = null
		G._door_cool = 1.0
		if not sc.board("estacion", [], _board_done):
			_board_done())

func _bay_of(es) -> Dictionary:
	var d := Vector2(3.2, 5.0).normalized()       # (as estacion.gd _coaches lays its own: nose in along the bay's slanted kerb)
	var n := Vector2(d.y, -d.x)
	var wide: float = 45.0 * es.BUS_S
	var length: float = 157.46 * es.BUS_S
	var gap := 0.35
	var u0: float = 0.9 + es.BAY * int(es.WRECK_BAY)
	var t: float = (4.1 - n.x * (gap + wide)) / d.x
	var lf: Vector2 = Vector2(u0, -0.6) + d * t + n * gap
	var rr: Vector2 = lf + n * wide - d * length
	var mid: Vector2 = (lf + rr) / 2.0
	var front_g: float = es.ground(mid.x + d.x * 39.5 * es.BUS_S, mid.y + d.y * 39.5 * es.BUS_S)
	var back_g: float = es.ground(mid.x - d.x * 48.0 * es.BUS_S, mid.y - d.y * 48.0 * es.BUS_S)
	return {"mid": mid, "d": d, "n": n, "wide": wide, "g": (front_g * 48.0 + back_g * 39.5) / 87.5 + 0.03,
		"pitch": -atan2(front_g - back_g, 87.5 * es.BUS_S)}

func _board_done() -> void:
	var id := boarding
	boarding = ""
	_coach = null
	G.player.visible = true
	going = id
	_by_coach = true
	_arrive(id, stop_at(id))

# ---------------- the gumball machine by its door ----------------
func _process(dt: float) -> void:
	if G == null:
		return
	if boarding != "":                            # (the scene's clock, door and coach, for whoever looks: the self-test)
		var sc = BusEscena.of(G)
		_coach = sc.coach if sc.on else null
		board_t = sc.t if sc.on else 0.0
		door_open = maxf(door_open, sc.door) if sc.on else 0.0
	if (boarding != "" or going != "") and not G.cine_lock and not BusEscena.of(G).on:
		boarding = ""                             # (the trip's scene taken away under it: a game loaded or left)
		going = ""
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	var want: bool = station() != null and not restored()
	if want != _rota:
		_rota = want
		_mark()

func _mark() -> void:
	var GachaSitios = load("res://scripts/gacha_sitios.gd")
	var e = GachaSitios.placed.get("estacion")
	if e == null:
		_rota = not _rota                         # (not put up yet: try again next time)
		return
	var m = e["m"]
	if m == null or not is_instance_valid(m):
		return
	m.set_meta("rota", _rota)
	var body = m.get_child(0) if m.get_child_count() > 0 else null
	if body is Node3D:
		(body as Node3D).rotation = Vector3(0.0, 0.0, 0.12 if _rota else 0.0)      # (leaning, out of true)

## the station's machine is broken (gacha.gd asks)
static func broken(m) -> bool:
	return m != null and m.has_meta("rota") and bool(m.get_meta("rota"))
