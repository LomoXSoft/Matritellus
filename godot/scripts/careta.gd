extends RefCounted
## «Una careta pa'l Eusebio»: the story's mission after Juani, and the first one in another town (guion/
## careta_eusebio.md). The user, 14 Dec 2026: «Quizás una siguiente misión sencilla y que sirva para ver camuñas es que
## te llame Eusebio para que lleves a Maruja a ver el evento. Y que además haya un pecado con máscara vendiendo máscaras
## de pecados que puedes usar como accesorio». His answers: of the story, after Juani («Si»); the stall open all day at
## 15, 15 and 30 € («Todo el dia. Me valen esos precios.»); a hidden saffron behind Camuñas's church.
##
##   - a morning after Juani (7 to 10), Eusebio rings from his kiosk: Maruja wants to see the Pecados of Camuñas;
##   - you fetch her at her place in the square (before 12:30: later there is no getting there in time) and she comes
##     with you: after you on foot, beside you in your car, with you on the coach (you pay both tickets: viaje.gd);
##   - in Camuñas, at the clock's square while the Pecados y Danzantes are out (camunas_fiesta.gd, 9:30 to 13:30): a
##     short scene of them, in her words. Too late for them, she says so, and it is for another morning;
##   - she sends you to the stall of masks (this script builds it, and the Pecado who keeps it: a role of the festival,
##     nobody with a name). The first mask you buy there is the one for Eusebio, and it is yours too;
##   - back in Madridejos, at the kiosk, Eusebio puts it on for the rest of the day.
##
## This script lives in both towns (game.gd for Madridejos, pueblo.gd for the towns to travel to) and all it knows of
## where the mission stands is in G.stats, which travel with the game (viaje.gd ALLOW_STATS: the keys that begin with
## "careta_"): "careta_called", "careta_on" (she is with you), "careta_tarde" (the day she said it was too late), "careta_visto",
## "careta_cual" (the mask bought: 1 to 3), "careta_done", "careta_done_h", "careta_dia" (the day it ended: Eusebio's mask).
## Never in the Modo Golismeo (there, the stall's keeper only talks).

const Trajes = preload("res://scripts/camunas_fiesta_trajes.gd")
const Creator = preload("res://scripts/creator.gd")
const Parts = preload("res://scripts/parts.gd")

const TOWN := "camunas"
const TITLE := "careta_title"
const KEYS := ["careta_called", "careta_on", "careta_tarde", "careta_visto", "careta_cual", "careta_done", "careta_done_h", "careta_dia"]
const CALL_FROM := 7.0              # his call: in the morning,
const CALL_TO := 10.0               # with time to get there
const GO_FROM := 6.0                # she sets off with you between these hours
const GO_TO := 12.5
const PC := 5                       # the story's
const TRUST := 10
const OPT := Creator.CARETA
const MAKES := ["", "cuernos", "chata", "cerdo"]       # ...its values, as camunas_fiesta_trajes.gd calls them
const PRICES := {1: 15, 2: 15, 3: 30}
const SELLER := "pecado_caretas"
## Maruja as game.gd makes her in Madridejos (the self-test holds the two together)
const MARUJA := {"earrings": 2, "pendant": 4, "top": 1, "shirt": 0xef8fa9, "hair": 0xb5651d, "hat": "bun"}
const SQUARE_NEAR := 13.0           # how near the square's walk the Pecados are seen from

var G
var seller = null                   # Camuñas: the Pecado of the stall
var stall: Node3D = null
var stall_at := Vector2.INF
var quiet_test := false
var _t := 0.0
var _hint_t := 0.0
var _rung := false
var _car = null                     # the car she sits in
var _took := false                  # this script has moved her about in this town (she is sent home when it lets her go)
var _shop := false                  # the stall's screen is open
var _had: Array = []                # ...and the masks you had before it
var _said := ""                     # what she last said by herself (not twice running)

func setup(game) -> void:
	G = game
	var args := OS.get_cmdline_user_args()
	quiet_test = args.has("--selftest") and not args.has("--careta")
	if there():
		_build_stall()

## a game begun or loaded
func restore() -> void:
	_rung = false
	_t = 0.0
	_hint_t = 0.0
	_shop = false
	_said = ""
	if not there():
		if not with_her():                       # (the game loaded had her elsewhere: home, as a game begun finds her)
			_send_home()
		_eusebio_mask()
	_car = null

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func there() -> bool:
	return MapData.town == TOWN

## Only the Pecado tending this town's stall sells masks. Ownership travels with the player.
func sells_masks(n) -> bool:
	return there() and is_instance_valid(seller) and n == seller and story()

## a story's game, whichever town it is in (a visit runs as the Modo Golismeo whatever the save is: viaje.gd)
func story() -> bool:
	var v = G.get("viaje")
	if v != null and v.visiting():
		return v.story_visit()
	return not bool(G.chavisca)

func unlocked() -> bool:
	if G == null or not story() or not bool(G.stats.get("ju_done", false)):
		return false
	var v = G.get("viaje")
	return v != null and (there() or v.has_town(TOWN))

func done() -> bool:
	return bool(G.stats.get("careta_done", false))

func active() -> bool:
	return G.side != null and String(G.side.get("id", "")) == "careta"

## "" (not yet), "wait" (his call to come), "pick" (to Maruja), "ir" (she is with you, the Pecados still to see),
## "careta" (seen: the mask to buy), "volver" (bought: back to the kiosk), "done"
func stage() -> String:
	if not unlocked():
		return ""
	if done():
		return "done"
	if not bool(G.stats.get("careta_called", false)):
		return "wait"
	if not bool(G.stats.get("careta_on", false)):
		return "pick"
	if int(G.stats.get("careta_cual", 0)) > 0:
		return "volver"
	if bool(G.stats.get("careta_visto", false)):
		return "careta"
	return "ir"

## she goes where you go
func with_her() -> bool:
	return stage() in ["ir", "careta", "volver"]

## (viaje.gd blocked) the errand that travels
func travels() -> bool:
	return with_her()

## (viaje.gd) the fare is for two; (bus_escena.gd) who gets on and off with you: her look, or {}
func companion() -> Dictionary:
	return MARUJA if with_her() else {}

## (bus_escena.gd) she gets on and off the coach with you: herself, for the scene to move (made here first, in a
## town that is not hers); null if nobody comes with you
func scene_mate():
	if not with_her():
		return null
	if her() == null and there():
		_make_her()
	var m = her()
	if m == null:
		return null
	if _car != null and is_instance_valid(_car):
		_car.seat({}, 1)
	_car = null
	m.away = false
	m.visible = true
	return m

## (viaje_mapa.gd) what she says on the way
func gossip() -> Array:
	return Loc.t("careta_cotilleo") if with_her() else []

func her():
	var m = G.named.get("maruja")
	return m if m != null and is_instance_valid(m) else null

func eusebio():
	var e = G.named.get("eusebio")
	return e if e != null and is_instance_valid(e) else null

func pecados():
	var pc = G.get("pecados")
	return pc if pc != null and is_instance_valid(pc) and pc.pz != null else null

func dancing() -> bool:
	var pc = pecados()
	return pc != null and bool(pc.present(float(G.clock)))

# ---------------- every tick ----------------
func tick(dt: float) -> void:
	if G == null or G.player == null:
		return
	if _shop and G.phase != "armario":
		_shop_shut()
	if with_her():
		_took = true
		_follow(dt)
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if quiet_test or not unlocked():
		return
	if not there():
		_tick_home()
	else:
		_tick_there()

func _calm() -> bool:
	return (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null and not G.cine_lock

func _tick_home() -> void:
	var st := stage()
	if st == "done":
		_eusebio_mask()
		return
	if st == "wait":
		var h := float(G.clock)
		var after: bool = not G.stats.has("ju_done_h") or now_h() > float(G.stats["ju_done_h"]) + 1.0
		if _calm() and G.side == null and not _rung and after and h >= CALL_FROM and h < CALL_TO and eusebio() != null:
			_rung = true
			G.llamadas.ring({"npc": "eusebio", "lines": "careta_call", "plain": true, "free_hands": true,
				"valid": func(): return stage() == "wait", "after": _called})
		return
	if st == "pick":                             # (at her place: rondas.gd holds whoever has something for you where they live)
		return
	if G.side == null and _calm():               # (she is with you: the errand takes its place again after a load, a trip)
		G.side = {"id": "careta", "stage": st, "who": "maruja"}
		G._show_step()
		show()
	if active():
		G.side["stage"] = st
		_hint_t -= 0.5
		if _hint_t <= 0.0:
			_hint_t = 3.0
			show()

func _tick_there() -> void:
	var st := stage()
	if not with_her():
		return
	if her() == null:
		_make_her()
	_hint_t -= 0.5
	if _hint_t <= 0.0:
		_hint_t = 3.0
		show()
	if st != "ir" or not _calm() or G.in_car != null:
		return
	var m = her()
	var pc = pecados()
	if m == null or m.away or pc == null or (m.p as Vector2).distance_to(G.player.p) > 9.0:
		return
	var a: Vector2 = pc.pz._m(-40.0, 0.0)
	var b: Vector2 = pc.pz._m(2.0, 0.0)
	if (Geometry2D.get_closest_point_to_segment(G.player.p, a, b) as Vector2).distance_to(G.player.p) > SQUARE_NEAR:
		return
	var h := float(G.clock)
	if dancing():
		_watch()
	elif h < float(pc.FROM):
		_say_once("careta_pronto")
	elif int(G.stats.get("careta_tarde", -1)) != int(G.day_n):
		G.stats["careta_tarde"] = int(G.day_n)
		G.say(m.shown_name(), Loc.t("careta_tarde"), m.voice, func():
			G._save(int(G.save_si))
			show())

func _say_once(key: String) -> void:
	var m = her()
	if m == null or _said == key:
		return
	_said = key
	m.bark(String(Loc.t(key).pick_random()), 4.0)

func _called() -> void:
	G.stats["careta_called"] = true
	G.folk.meet("eusebio")
	G.hud.toast(Loc.t("log_careta_pick"), 6.0)
	Sfx.jingle([392, 523, 659], 0.08)
	G._show_step()

# ---------------- Maruja ----------------
## Camuñas knows nobody of Madridejos: she is made here, beside you
func _make_her() -> void:
	var at: Vector2 = _beside()
	var m = G._make_npc("maruja", MARUJA, "adult_f", at)
	m.still = true
	m.walker = false
	m.h = G.player.h
	m.home = at
	m.sync()
	if G.in_car != null:
		_seat(G.in_car)

func _beside() -> Vector2:
	var pp: Vector2 = G.player.p
	var right := Vector2(cos(G.player.h), -sin(G.player.h))
	for d: Vector2 in [right * 0.9, -right * 0.9, -Vector2(sin(G.player.h), cos(G.player.h)) * 1.1]:
		if MapData.room_at(pp + d) > 0.35:
			return pp + d
	return pp

func _seat(c) -> void:
	var m = her()
	if m == null or c == null or not is_instance_valid(c):
		return
	m.away = true
	m.visible = false
	c.seat(m.look_data, 1)
	_car = c

func _out_of_car() -> void:
	var m = her()
	var c = _car
	_car = null
	if c != null and is_instance_valid(c):
		c.seat({}, 1)
	if m == null:
		return
	m.away = false
	m.visible = true
	var at: Vector2 = _beside()
	if c != null and is_instance_valid(c):
		var side := Vector2(cos(c.h), -sin(c.h)) * 1.7
		at = (c.p as Vector2) - side if MapData.room_at((c.p as Vector2) - side) > 0.3 else _beside()
	m.p = at
	m.home = at
	m.sync()

## (viaje.gd) the trip has left you where it leaves you: she is there too
func landed() -> void:
	_car = null
	_said = ""
	if not there() and stage() == "ir" and G.stats.has("careta_tarde"):      # (back without having seen them: another morning)
		G.stats.erase("careta_on")
		G.stats.erase("careta_tarde")
		if active():
			G.side = null
		_send_home()
		G.set_target(null, false)
		G.hud.toast(Loc.t("t_careta_manana"), 6.0)
		G._show_step()
		G._save(int(G.save_si))
		return
	if not with_her():
		return
	if there() and her() == null:
		_make_her()
		return
	var m = her()
	if m == null:
		return
	if G.in_car != null:
		_seat(G.in_car)
		return
	m.away = false
	m.visible = true
	m.p = _beside()
	m.home = m.p
	m.h = G.player.h
	m.sync()

## after you on foot, beside you in the car (game.gd _passenger_tick, for an errand of this script's)
func _follow(dt: float) -> void:
	var m = her()
	if m == null or G.dlg != null or G.cine_lock or G.escenas.on or m.state == "fly" or m.state == "down":      # (in a scene she is where it puts her: the coach's, the Pecados')
		return
	var car = G.in_car
	if m.away:
		if car == null:
			if _car != null:                     # (out of the car she was in; on board a coach she stays out of sight: bus_escena.gd)
				_out_of_car()
		elif car != _car:                        # (another car: she changes with you)
			if _car != null and is_instance_valid(_car):
				_car.seat({}, 1)
			_seat(car)
		return
	if bool(G.get("indoors")):                   # (in a set off the map, the station's hall: she waits at the door)
		return
	if not m.visible:                            # (a scene left her out of sight: bus_escena.gd)
		m.visible = true
	if car != null and (car.vel.length() > 2.0 or (m.p as Vector2).distance_to(car.p) < 3.6):
		_seat(car)
		return
	var to: Vector2 = ((car.p if car != null else G.player.p) as Vector2) - (m.p as Vector2)
	var d := to.length()
	if d > 40.0 and car == null:                 # (left far behind: she turns up again)
		m.p = _beside()
		m.sync()
	elif d > 2.4:
		var sp := clampf(1.6 + (d - 2.4) * 1.4, 1.6, 7.5)
		m.walk(to / d, sp)
		m.h = lerp_angle(m.h, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
		m.anim(true, dt, sp)
		m.sync()
	else:
		m.h = lerp_angle(m.h, atan2(to.x, to.y), 1.0 - exp(-6.0 * dt))
		m.anim(false, dt, 0.0)
		m.sync()
	m.home = m.p

## the errand does not have her any more: out of the car and home, where rondas.gd keeps her
func _send_home() -> void:
	var m = her()
	if _car != null and is_instance_valid(_car):
		_car.seat({}, 1)
	_car = null
	if m == null or not _took:
		return
	_took = false
	m.away = false
	m.visible = true
	var rd = G.get("rondas")
	if rd != null:
		rd.bring_home(m)

# ---------------- what the slate and the arrow say ----------------
## (viaje.gd obj) a visit's slate, while it has something to say
func obj() -> String:
	if not unlocked() or not with_her():
		return ""
	match stage():
		"ir":
			if not there():
				return "obj_careta_ir"
			if dancing() or float(G.clock) < _opens():
				return "obj_careta_ver"
			return "obj_careta_manana"
		"careta":
			return "obj_careta_careta" if there() else "obj_careta_ir"
		"volver":
			return "obj_careta_volver_c" if there() else "obj_careta_volver"
	return ""

func _opens() -> float:
	var pc = pecados()
	return float(pc.FROM) if pc != null else 9.5

func _way_out() -> Variant:
	var v = G.get("viaje")
	if v == null:
		return null
	return v.way_out(G.in_car != null)

func show() -> void:
	var key := obj()
	if key == "":
		return
	if not there() and not active():
		return
	G.hud.set_objective(G._tag(), Loc.t(key))
	var to = null
	match key:
		"obj_careta_ir", "obj_careta_volver_c", "obj_careta_manana":
			to = _way_out()
		"obj_careta_ver":
			var pc = pecados()
			to = pc.pz._m(-14.0, 7.0) if pc != null else null
		"obj_careta_careta":
			to = seller.p if seller != null and is_instance_valid(seller) else null
		"obj_careta_volver":
			var e = eusebio()
			to = e.p if e != null else null
	G.set_target(to, false)

## for the marks (marcas.gd): Maruja while she waits for you, Eusebio while the mask is for him; the stall's keeper
func givers(_free_hands: bool) -> Array:
	if not unlocked():
		return []
	match stage():
		"pick":
			var m = her()
			return [m] if m != null and not m.away else []
		"careta":
			return [seller] if there() and seller != null and is_instance_valid(seller) else []
		"volver":
			var e = eusebio()
			return [e] if not there() and e != null else []
	return []

## (game.gd _story_visit) what the story says when you are free
func visit() -> Array:
	if stage() == "pick":
		var m = her()
		return [Loc.t("obj_careta_pick"), m.p if m != null else null]
	return []

## the errand dropped: she goes back to her square, and it is asked of her again
func abort() -> void:
	if active():
		G.side = null
	if not there():
		G.stats.erase("careta_on")
		G.stats.erase("careta_tarde")
		G.set_target(null, false)
		_send_home()

# ---------------- talking ----------------
func talk(n) -> bool:
	if n == null or G == null:
		return false
	var id := String(n.id)
	if id == SELLER:
		if not there() or n != seller:
			return false
		_talk_seller(n)
		return true
	if not unlocked():
		return false
	var st := stage()
	if id == "maruja":
		if st == "pick":
			_talk_pick(n)
			return true
		if with_her():
			var key: String = "careta_m_" + st + ("_c" if there() else "")
			G.say(n.shown_name(), [String(Loc.t(key).pick_random())], n.voice)
			return true
	if id == "eusebio" and not there():
		if st == "volver":
			_talk_end(n)
			return true
		if st in ["pick", "ir", "careta"]:
			G.say(n.shown_name(), [String(Loc.t("careta_eus_espera").pick_random())], n.voice)
			return true
	return false

func _talk_pick(m) -> void:
	if G.side != null and not active():
		G.hud.toast(Loc.t("log_not_now"), 3.5)
		return
	var h := float(G.clock)
	if h < GO_FROM or h >= GO_TO:
		G.say(m.shown_name(), Loc.t("careta_m_hora"), m.voice)
		return
	G.say(m.shown_name(), Loc.t("careta_m_pick"), m.voice, func():
		G._offer(m, Loc.t(TITLE), _begin, false, "step", func(): G._show_step()))

func _begin() -> void:
	var m = her()
	G.stats["careta_on"] = true
	G.stats.erase("careta_tarde")
	G.say(m.shown_name(), Loc.t("careta_m_go"), m.voice, func():
		G.side = {"id": "careta", "stage": "ir", "who": "maruja"}
		G.hud.show_card(Loc.t(TITLE), "")
		Sfx.jingle([392, 523, 659, 784])
		G._save(int(G.save_si))
		G._show_step()
		show())

## the Pecados y Danzantes, in her words
func _watch() -> void:
	var m = her()
	var pc = pecados()
	if m == null or pc == null:
		return
	var pz = pc.pz
	var side := 1.0 if (G.player.p - (pz._m(0.0, 0.0) as Vector2)).dot(pz.across) >= 0.0 else -1.0
	var a := clampf((G.player.p - (pz._m(0.0, 0.0) as Vector2)).dot(pz.along), -30.0, -8.0)
	if stall_at != Vector2.INF:                  # (not in the stall, nor with it between you and them)
		var sa: float = (stall_at - (pz._m(0.0, 0.0) as Vector2)).dot(pz.along)
		var sc: float = (stall_at - (pz._m(0.0, 0.0) as Vector2)).dot(pz.across)
		if sc * side > 0.0 and absf(a - 0.5 - sa) < 3.5:
			a = sa - 3.0 if sa - 3.0 >= -30.0 else sa + 4.0
	var you: Vector2 = pz._m(a, side * 6.6)
	var she: Vector2 = pz._m(a - 1.0, side * 6.6)
	var face := atan2(-pz.across.x * side, -pz.across.y * side)
	G.player.p = you
	G.player.h = face
	G.player.sync()
	m.p = she
	m.home = she
	m.h = face
	m.sync()
	var mid: Vector2 = pz._m(a - 0.5, side * 6.6)
	var run: Vector2 = pz._m(-30.0, 0.0)
	var rows: Vector2 = pz._m(-14.0, 0.0)
	var shots: Array = [
		[MapData.at(pz._m(5.0, side * 1.5), 5.2), MapData.at(pz._m(2.0, side * 1.5), 4.6), MapData.at(rows, 1.2), MapData.at(run, 1.2), 7.0],
		[MapData.at(pz._m(a + 3.0, side * 5.2), 1.5), MapData.at(pz._m(a + 1.5, side * 5.2), 1.5), MapData.at(run, 1.3), MapData.at(pz._m(-22.0, 0.0), 1.3), 7.0],
		[MapData.at(pz._m(a - 0.5, side * 3.4), 1.6), MapData.at(pz._m(a - 0.5, side * 3.8), 1.55), MapData.at(mid, 1.35), MapData.at(mid, 1.32), 7.0],
	]
	G.escenas.talk(m.shown_name(), Loc.t("careta_baile"), m.voice, shots, _seen)
	G.escenas.fade(0.0, 0.6)

func _seen() -> void:
	G.escenas.end()
	G.stats["careta_visto"] = true
	G.stats.erase("careta_tarde")
	_said = ""
	Sfx.jingle([523, 659, 784], 0.08)
	G.hud.toast(Loc.t("log_careta_careta"), 6.0)
	G._save(int(G.save_si))
	_hint_t = 0.0
	show()

func _talk_end(e) -> void:
	var m = her()
	if m == null or m.away or (m.p as Vector2).distance_to(e.p) > 14.0:
		G.say(e.shown_name(), [Loc.t("careta_eus_sola")], e.voice)
		return
	G.say(e.shown_name(), Loc.t("careta_fin"), e.voice, func():
		G.stats["careta_dia"] = int(G.day_n)
		G.stats["careta_done"] = true
		G.stats["careta_done_h"] = now_h()
		_eusebio_mask()
		G.say(e.shown_name(), Loc.t("careta_fin_puesta"), e.voice, _reward))

func _reward() -> void:
	G.stats.erase("careta_on")
	if active():
		G.side = null
	G.set_target(null, false)
	G.folk.add("eusebio", TRUST)
	G.folk.add("maruja", TRUST)
	G.add_pc(PC)
	G._refresh_counts()
	G.diario.publish("careta")
	G.chismes.mission_over("careta")
	G._mission_done()
	G._save(int(G.save_si))
	G._show_step()

## Eusebio with the mask on, the day he was given it
func _eusebio_mask() -> void:
	var e = eusebio()
	if e == null:
		return
	var on: bool = done() and int(G.stats.get("careta_dia", -9)) == int(G.day_n)
	var make: String = MAKES[clampi(int(G.stats.get("careta_cual", 1)), 1, 3)] if on else ""
	if String((e.look as Dictionary).get("careta", "")) == make:
		return
	var o: Dictionary = (e.look as Dictionary).duplicate()      # (as yours: his look with it, so nothing of his face shows under it)
	if make == "":
		o.erase("careta")
	else:
		o["careta"] = make
	e.set_look(o)

# ---------------- the stall ----------------
func masks_owned() -> Array:
	var own: Dictionary = G.armario_owned()
	var out: Array = []
	for v in own.get(str(OPT), []):
		if int(v) > 0:
			out.append(int(v))
	return out

func _talk_seller(n) -> void:
	if not story():                              # (the Modo Golismeo: only his talk)
		G.say(n.shown_name(), [String(Loc.t("careta_pecado").pick_random())], n.voice)
		return
	_had = masks_owned()
	if stage() == "careta" and _had.size() >= PRICES.size():      # (you have them all: one of yours will do for him)
		_bought(int(_had[0]))
		return
	_shop = true
	var out: Vector2 = Vector2(sin(n.h), cos(n.h))
	var view: Array = _shop_view((n.p as Vector2) + out * 2.0, out)
	G.open_shop_ropa((n.p as Vector2) + out * 2.0, float(view[0]), view[1], 0, n,
		{"opt": OPT, "col": -1, "title": "careta_shop_title", "poor": "careta_shop_poor", "bought": "careta_shop_bought", "bye": "careta_shop_bye",
		"have": "arm_have", "have_btn": "arm_have_btn", "prices": PRICES, "wear": true})
	if int(G.look_sel[OPT]) == 0:                # (none on: the first of them tried on, as the grid's cursor has it)
		G.look_sel[OPT] = 1
		G._refresh_armario()

## Which way you look in the stall's screen, and the side its camera leans to: [face, side]. The picture of you is
## taken from 3.6 m that way and a step aside (game.gd, the fitting room's camera), and a stall in a square has no
## room of its own: looking at the stall it was taken from inside the house behind it, looking out from among the
## Danzantes. So: whichever way has nobody and nothing between you and where it is taken from.
func _shop_view(spot: Vector2, out: Vector2) -> Array:
	var blocks: Array = []                       # [where, how wide] of whoever and whatever stands near
	var folk: Array = G.npcs.duplicate()
	var pc = pecados()
	if pc != null:
		folk.append_array(pc.figs)
		if pc.publico != null:
			folk.append_array(pc.publico.figs)
		for t in pc.pz.things:
			if (t[1] as Vector2).distance_to(spot) < 7.0 and String(t[0]) != "puesto":
				blocks.append([t[1], 0.7])
	for f in folk:
		if f == null or not is_instance_valid(f) or not (f is Node3D) or not (f as Node3D).is_visible_in_tree() or f == seller:
			continue
		var at := Vector2((f as Node3D).global_position.x, (f as Node3D).global_position.z)
		if at.distance_to(spot) < 7.0:
			blocks.append([at, 0.9])
	var across := Vector2(out.y, -out.x)
	var space: PhysicsDirectSpaceState3D = G.get_tree().root.get_world_3d().direct_space_state
	var best: Array = [atan2(out.x, out.y), across]
	var least := INF
	for f: Vector2 in [out, across, -across, -out]:
		for lean: float in [1.0, -1.0]:
			var side: Vector2 = Vector2(f.y, -f.x) * lean
			var eye: Vector2 = spot + f * 3.6 + side * 1.1
			var cost := 0.0
			for b in blocks:
				var near: Vector2 = Geometry2D.get_closest_point_to_segment(b[0], spot + (eye - spot) * 0.25, eye)
				if near.distance_to(b[0]) < float(b[1]):
					cost += 1.0
			var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(spot, 1.3), MapData.at(eye, 1.3), 1 | 16))
			if not hit.is_empty() or MapData.room_at(eye) < 0.5:      # (a wall, a lamp, the stall itself between you and it)
				cost += 50.0
			if f == -out:                        # (over the stall and its Pecado: only if every other way is worse)
				cost += 1.5
			if cost < least:
				least = cost
				best = [atan2(f.x, f.y), side]
	return best

## the stall's screen shut: what was bought there
func _shop_shut() -> void:
	_shop = false
	if stage() != "careta":
		return
	for v in masks_owned():
		if not (v in _had):
			_bought(int(v))
			return

func _bought(cual: int) -> void:
	G.stats["careta_cual"] = clampi(cual, 1, 3)
	G._save(int(G.save_si))
	_hint_t = 0.0
	var m = her()
	if m != null and not m.away:
		G.say(m.shown_name(), Loc.t("careta_m_comprada"), m.voice, show)
	else:
		show()

## The stall, at the clock's end of the square, on the brick by the houses: a trestle table with its cloth, the three
## masks on it and more hung from a rail, and the Pecado who keeps it behind (camunas_fiesta_trajes.gd dresses him).
func _build_stall() -> void:
	var pz = G.world.cam_plaza if G.world != null else null      # (before the festival is set up: its crowd keeps clear of the stall as of a bench)
	if pz == null or pz.floor_ring.size() < 3:
		return
	# where the square leaves it room, off the walk and the setts the dancers use: the nearest such spot to the clock's end
	var face := Vector2.ZERO
	var best := INF
	var found := 0
	var t0 := Time.get_ticks_usec()
	var inner: float = float(pz.WALK) + float(pz.SETTS) + 0.6
	for ai in range(-76, 17):
		var a := float(ai) * 0.5
		for ci in range(0, 17):
			for side: float in [1.0, -1.0]:
				var c: float = side * (inner + float(ci) * 0.5)
				var at: Vector2 = pz._m(a, c)
				var back: Vector2 = at + pz.across * side * 0.95          # (where its seller stands)
				if not (pz._free(at, 0.7) and pz._free(at + pz.along * 0.95, 0.35) and pz._free(at - pz.along * 0.95, 0.35) and MapData.room_at(back) > 0.6 and MapData.road_edge_dist(back) > 0.9):
					continue
				found += 1
				var score: float = absf(a + 2.0) + absf(absf(c) - (inner + 2.0)) * 2.0
				if not pz._free(at - pz.across * side * 1.5, 0.3):      # (a lamp or a tree's box where its customer stands: only if there is nowhere else)
					score += 100.0
				if score < best:
					best = score
					stall_at = at
					face = -pz.across * side
	print("careta: the stall of masks at %s (%d places for it in the square, its front %s, looked for in %.1f ms)" % [str(stall_at), found, "clear" if best < 100.0 else "not clear", (Time.get_ticks_usec() - t0) / 1000.0])
	if stall_at == Vector2.INF:
		return
	for e: float in [-0.9, 0.0, 0.9]:             # (it is long: its middle and both its ends, and its seller's place)
		pz.things.append(["puesto", stall_at + pz.along * e])
	pz.things.append(["puesto", stall_at - face * 0.95])
	stall = Node3D.new()
	stall.name = "PuestoCaretas"
	G.world.add_child(stall)
	stall.position = MapData.at(stall_at, 0.0)
	stall.rotation.y = atan2(face.x, face.y)
	for sx: float in [-0.8, 0.8]:                 # (the trestles)
		for sz: float in [-0.25, 0.25]:
			stall.add_child(Parts.part("box", 0x6b4a2e, Vector3(sx, 0.4, sz), Vector3(0.06, 0.8, 0.06)))
	stall.add_child(Parts.part("box", 0x8a6a48, Vector3(0.0, 0.82, 0.0), Vector3(1.9, 0.05, 0.75)))
	stall.add_child(Parts.part("box", 0xa8202a, Vector3(0.0, 0.66, 0.39), Vector3(1.94, 0.4, 0.02)))      # (its red cloth, down the front)
	stall.add_child(Parts.part("box", 0xa8202a, Vector3(0.0, 0.85, 0.0), Vector3(1.94, 0.012, 0.79)))
	for sx: float in [-0.92, 0.92]:               # (the rail the masks hang from)
		stall.add_child(Parts.part("box", 0x2b2b2e, Vector3(sx, 1.5, -0.3), Vector3(0.04, 1.4, 0.04)))
	stall.add_child(Parts.part("box", 0x2b2b2e, Vector3(0.0, 2.2, -0.3), Vector3(1.9, 0.04, 0.04)))      # (high: the Pecado is seen under the masks hung from it)
	var k := 0
	for sx: float in [-0.6, 0.0, 0.6]:            # (one of each on the table, looking up at you; the same again on the rail)
		var make: String = MAKES[1 + k]
		var lying := Trajes.careta_at(stall, make, Vector3(sx, 0.93, 0.05))
		lying.rotation.x = -0.9
		lying.scale = Vector3.ONE * 0.8
		var hung := Trajes.careta_at(stall, MAKES[1 + (k + 1) % 3], Vector3(sx, 1.95, -0.3))
		hung.scale = Vector3.ONE * 0.8
		k += 1
	var body := StaticBody3D.new()               # (nobody walks through it)
	body.collision_layer = 1 | 16                # (as the square's benches, and as furniture to the neighbours)
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.95, 1.7, 1.7)           # (the table and its seller's place behind it: nobody walks round into him)
	shape.shape = box
	shape.position = Vector3(0.0, 0.85, -0.45)
	body.add_child(shape)
	stall.add_child(body)
	var behind: Vector2 = stall_at - face * 0.95
	seller = G._make_npc("", Trajes.look("pecado", 3), "adult_m", behind)      # (nobody with a name: not among the town's named people)
	seller.id = SELLER
	seller.name_key = "n_" + SELLER
	seller.lines_key = SELLER
	seller.still = true
	seller.walker = false
	seller.h = atan2(face.x, face.y)
	seller.home = behind
	seller.sync()
	var worn: Dictionary = Trajes.dress(seller, "pecado", 3)
	if worn.get("mano_d") != null:               # (no staff behind a stall: his hands as anybody's)
		(worn["mano_d"] as Node).queue_free()
		worn["mano_d"] = null
		worn["vara"] = null
		worn["sitio_d"] = null
	seller.set_meta("fiesta", worn)
