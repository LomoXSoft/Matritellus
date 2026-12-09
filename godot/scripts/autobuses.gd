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
## drives in nose first, stops, its door slides open, you walk to it and get on, black. The action key skips it.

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

## where you get off at a stop, on the map, and which way you face then
func stop_at(id: String) -> Array:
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
func ticket(who) -> bool:
	if not restored():
		return false
	var opts: Array = []
	var before: String = G.phase
	for id in STOPS:
		if not stop_at(id).is_empty():
			opts.append([Loc.t("bus_a_" + id) % FARE, _buy.bind(who, id, before)])
	opts.append([Loc.t("bus_nada"), _no.bind(who, before)])
	var q: String = "bus_q_" + String(who.id) if Loc.raw("bus_q_" + String(who.id)) != null else "bus_q"      # (each clerk asks in her own words: taquilla.gd)
	G.ask(who, who.shown_name(), String(Loc.t(q).pick_random()), opts)
	return true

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
	if int(G.money) < FARE:
		var sk: String = "bus_sin_" + String(who.id) if Loc.raw("bus_sin_" + String(who.id)) != null else "bus_sin"
		G.say(who.shown_name(), [Loc.t(sk) % FARE], who.voice)
		return
	var why: String = G.zonas._blocked() if G.get("zonas") != null else ""
	if why != "":
		G.hud.toast(Loc.t(why), 3.0)
		return
	G.money -= FARE
	G._refresh_counts()
	G.stats["bus_viajes"] = int(G.stats.get("bus_viajes", 0)) + 1
	G.say(who.shown_name(), [String(Loc.t("bus_vale").pick_random())], who.voice, func(): board(id))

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
	G.cine_lock = false
	going = ""
	Sfx.jingle([392, 523], 0.12)
	G.hud.toast(Loc.t("t_bus_llegas_" + id), 5.0)
	G.escenas.fade(0.0, 0.9)

# ---------------- the coach coming in, and you on it ----------------
const DRIVE := 4.2                    # seconds it takes to come in
const IN_FROM := 14.0                 # metres back along the bay it comes from
const DOOR_Z := 3.34                  # the door's middle, from the coach's middle forwards (its front at 4.09)
const DOOR_W := 0.9
const DOOR_H := 1.9
var boarding := ""                    # the trip whose coach is coming ("" none)
var board_t := 0.0
var door_open := 0.0                  # 0 shut .. 1 open (the self-test)
var _coach: Node3D                    # the coach and its door: in the station's frame (estacion.gd's own: x = u, z = v)
var _leaf: Node3D
var _bay := {}                        # mid, d, n (frame), g, pitch
var _walked := false
var _black := false

## on board: to the platform in a black, the coach in, the door, you up its step, black; then the trip
func board(id: String) -> void:
	var es = station()
	if es == null or stop_at(id).is_empty() or going != "" or boarding != "" or load(es.BUS) == null:
		travel(id)
		return
	boarding = id
	G.cine_lock = true
	G.escenas.fade(1.0, 0.45, _board_set)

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

## a spot of the station's frame on the map, and its height `up` over the ground there
func _w(es, f: Vector2, up: float) -> Vector3:
	var m: Vector2 = es.map_at(f.x, f.y)
	return MapData.at(m, up)

func _board_set() -> void:
	var es = station()
	if G.indoors:                                 # (bought at the window, inside the station)
		G.indoors = false
		G.inside_of = null
	G._door_cool = 1.0
	_bay = _bay_of(es)
	var d: Vector2 = _bay["d"]
	var n: Vector2 = _bay["n"]
	var mid: Vector2 = _bay["mid"]
	_coach = Node3D.new()
	_coach.name = "AutobusLlega"
	var model: Node3D = (load(es.BUS) as PackedScene).instantiate()
	model.scale = Vector3.ONE * float(es.BUS_S)
	_coach.add_child(model)
	var wide: float = _bay["wide"]
	var x: float = -wide / 2.0                    # its right side, the kerb's (the door side)
	var hole := MeshInstance3D.new()              # the doorway, dark inside...
	var bm := BoxMesh.new()
	bm.size = Vector3(0.03, DOOR_H, DOOR_W)
	hole.mesh = bm
	hole.material_override = Parts.mat(0x16181b)
	hole.position = Vector3(x - 0.005, 0.38 + DOOR_H / 2.0, DOOR_Z)
	_coach.add_child(hole)
	_leaf = Node3D.new()                          # ...and its leaf: glass in a dark frame, out and back along the side
	_leaf.add_child(Parts.part("box", 0x2c3034, Vector3.ZERO, Vector3(0.05, DOOR_H, DOOR_W)))
	_leaf.add_child(Parts.part("box", 0x7d97a6, Vector3(-0.012, 0.12, 0.0), Vector3(0.04, DOOR_H - 0.5, DOOR_W - 0.14)))
	_leaf.position = Vector3(x - 0.03, 0.38 + DOOR_H / 2.0, DOOR_Z)
	_coach.add_child(_leaf)
	es.add_child(_coach)
	door_open = 0.0
	board_t = 0.0
	_walked = false
	_black = false
	_place_coach(0.0)
	# you on the platform, by where its door will stop, facing the bay
	var door_f: Vector2 = mid + d * DOOR_Z - n * (wide / 2.0)
	var wait_f: Vector2 = door_f - n * 1.7 - d * 0.6
	var p: Vector2 = es.map_at(wait_f.x, wait_f.y)
	var to_door: Vector2 = es.map_at(door_f.x, door_f.y) - p
	G.player.p = p
	G.player.h = atan2(to_door.x, to_door.y)
	G.player.sync()
	G.cam_yaw = G.player.h
	# the shots, as in a film (the user, 9 Dec 2026: «En modo cinemático (barras negras) y con planos de cámara
	# cinematográficos»; the bars are escenas.gd's): low and wide as it comes, from behind as it pulls in, the door close,
	# over your shoulder to it, and wide again as you get on
	var at0: Vector2 = mid - d * IN_FROM
	var at1: Vector2 = mid - d * IN_FROM * pow(1.0 - 2.0 / DRIVE, 2.4)
	var wait2: Vector2 = door_f - n * 1.7 - d * 0.6
	var to_d: Vector2 = (door_f - wait2).normalized()
	var shots: Array = [
		[_w(es, mid + d * 9.0 - n * 2.2, 0.45), _w(es, mid + d * 8.4 - n * 2.6, 0.5), _w(es, at0, 1.6), _w(es, at1, 1.5), 2.0],
		[_w(es, mid - d * 19.0 - n * 1.2, 2.6), _w(es, mid - d * 15.5 - n * 1.0, 2.4), _w(es, at1, 1.4), _w(es, mid + d * 2.0, 1.4), DRIVE - 2.0 + 0.2],
		[_w(es, door_f - n * 0.75 + d * 2.8, 1.35), _w(es, door_f - n * 0.8 + d * 2.5, 1.3), _w(es, door_f - n * 0.2, 1.25), _w(es, door_f - n * 0.3, 1.2), 1.2],
		[_w(es, wait2 - to_d * 1.6 - d * 1.2, 1.65), _w(es, wait2 - to_d * 0.8 - d * 1.0, 1.6), _w(es, door_f + d * 0.4, 1.2), _w(es, door_f + d * 0.3, 1.15), 1.5],
		[_w(es, mid + d * 8.0 - n * 3.2, 0.9), _w(es, mid + d * 7.6 - n * 3.4, 0.95), _w(es, door_f, 1.2), _w(es, door_f - d * 0.6, 1.3), 3.0]]
	G.escenas.play(shots)
	G.cine_fov = 40.0                             # (a longer lens than the game's)
	Sfx.noise(1.2, -18.0)
	G.escenas.fade(0.0, 0.4)

## the coach `k` of the way in (0 back along the bay, 1 stopped), eased to its stop
func _place_coach(k: float) -> void:
	var es = station()
	if es == null or _coach == null or not is_instance_valid(_coach):
		return
	var d: Vector2 = _bay["d"]
	var e := 1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 2.4)
	var at: Vector2 = (_bay["mid"] as Vector2) - d * IN_FROM * (1.0 - e)
	_coach.transform = Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)) * Basis(Vector3.RIGHT, float(_bay["pitch"])), Vector3(at.x, float(_bay["g"]), at.y))

func _board_tick(dt: float) -> void:
	board_t += dt
	if Input.is_action_just_pressed("interact") and board_t > 0.6 and not _black:      # (seen it before: straight to the black)
		board_t = maxf(board_t, DRIVE + 3.9)
	_place_coach(board_t / DRIVE)
	if board_t >= DRIVE + 0.2 and door_open < 1.0:
		if door_open == 0.0:
			Sfx.noise(0.35, -14.0)                # (the air of its door)
		door_open = minf(door_open + dt / 0.8, 1.0)
		var x: float = -float(_bay["wide"]) / 2.0
		var out := clampf(door_open / 0.35, 0.0, 1.0)
		var back := clampf((door_open - 0.35) / 0.65, 0.0, 1.0)
		_leaf.position = Vector3(x - 0.03 - 0.12 * out, 0.38 + DOOR_H / 2.0, DOOR_Z - (DOOR_W - 0.05) * back)
	if board_t >= DRIVE + 1.0 and not _walked:
		_walked = true
		var es = station()
		var d: Vector2 = _bay["d"]
		var n: Vector2 = _bay["n"]
		var door_f: Vector2 = (_bay["mid"] as Vector2) + d * DOOR_Z - n * (float(_bay["wide"]) / 2.0)
		var step_f: Vector2 = door_f - n * 0.35
		var in_f: Vector2 = door_f + n * 0.5
		G.escenas.walk_you([[es.map_at(step_f.x, step_f.y), null], [es.map_at(in_f.x, in_f.y), null]])
	if board_t >= DRIVE + 3.9 and not _black:
		_black = true
		G.escenas.fade(1.0, 0.6, _board_done)

func _board_done() -> void:
	var id := boarding
	boarding = ""
	G.escenas.end()
	G.cine_fov = 0.0
	if _coach != null and is_instance_valid(_coach):
		_coach.queue_free()
	_coach = null
	_leaf = null
	G.player.visible = true
	going = id
	_arrive(id, stop_at(id))

# ---------------- the gumball machine by its door ----------------
func _process(dt: float) -> void:
	if G == null:
		return
	if boarding != "" and _coach != null and is_instance_valid(_coach):
		_board_tick(dt)
		if board_t > DRIVE + 1.0 and _walked and not G.escenas.walks_you():
			G.player.visible = false              # (on board)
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
