extends RefCounted
## Julianito El Cuartos and his bets on the football (the user, 28 Nov 2026; «cuartos», money, in La Mancha's talk):
##   - Koke's call after his taxi run says more: the driver before you, the one in the coma, has woken up, and Koke
##     thinks he crashed on purpose for the insurance, to blow it on drugs or on bets ("apuesta hasta en el fútbol
##     alevín"). That opens the bets (a minigame in the Agenda, with its notice) and opens the call point by the stand. He is
##     a giver on the map, never what the arrow points to by itself: that stays the story's (Xandro);
##   - an old man who blows his pension on bets (the user); he stands on the walk before the stand, watching the
##     football (futbol.gd), a neck brace from the crash. Face to
##     face: «no te habrá mandao Koke, ¿no?», he has no problem, he controls it, he is going to double the insurance
##     money; would you bet? Madridejos against a town of Castilla-La Mancha under 15,000 (data/pueblos.json, INE);
##   - the odds go by the people in each: the visitors win p/(p+M) of the time and are paid x(1 + M/p), Madridejos
##     M/(p+M) and x(1 + p/M) (the user's example: 10,000 against 5,000, a third, x3; and x1.5). The first match,
##     against Consuegra, is fifty-fifty at x1.50 either side. A bet: one side, up to 500 €, the stake taken at once;
##   - the result is drawn by those odds when you bet, and the match filmed to fit it (futbol.gd). Then his word: your
##     money, or «más suerte la próxima vez». He always loses, whoever wins, with an excuse; he never says which side he
##     backed until it is over (so his side tells you nothing);
##   - one match a day: the next one 24 game hours after a bet, against another town. Which one, by the user's
##     weights (28 Nov 2026, data/pueblos.json "favoritos"): 10 % Consuegra, 10 % Camuñas, 5 % each Tomelloso, Puerto
##     Lápice, Villafranca de los Caballeros, Urda, Puertollano and Almagro, and the other 50 % any town of the list
##     (never the same one twice running). Tomelloso and Puertollano are over 15,000: "aparte", only as favourites.
## In the Modo Golismeo too, as every minigame is there (the user, 23 Nov 2026), without Koke’s unlock call.
## Kept in G.stats["cuartos"]: rival, next (game hours), n (bets), won, net (euros), best, met, try (the call asked for
## again), bet (the one being played out: settled when a game saved in the middle of it is loaded).

const FutbolS = preload("res://scripts/futbol.gd")
const Parts = preload("res://scripts/parts.gd")

# (the user, 28 Nov 2026: «viejo, con entradas. Se gasta la pensión en apuestas. Gafas»; the maroon tracksuit, the
# moustache and the neck brace from the crash are mine, not approved)
const LOOK := {"top": 4, "shirt": 0x6e1f2e, "skin": 0xeab48a, "hair": 0xd9d9de, "hair_style": 40, "brows": 1, "eyes": 2,
	"face": 1, "build": 1.08, "scale": 0.96, "shoes": 0xf1f1ec, "glasses": 2}
const SPOT := Vector2(-34.2, 33.0)       # where he stands, in the ground's frame: on the walk before the stand, at its south end, the nearest to the gate you come in by (the user, 29 Nov 2026: «al principio de la grada en vez de tan al final, más cerca de la puerta del polideportivo»; it was v -18.5)
const MAX_BET := 500
const AMOUNTS := [10, 20, 50, 100, 200, 500]
const EVERY_H := 24.0
const DATA := "res://data/pueblos.json"
const SLIP_HAND := Vector3(0.36, 0.98, 0.3)

var G
var n                                    # himself (npc.gd)
var futbol                               # the football on the pitch (futbol.gd)
var towns: Array = []                    # [name, people, province]
var extra: Array = []                    # the same, for the user's favourites over 15,000 (only drawn as favourites)
var favs: Array = []                     # [name, per cent]: the user's own odds of each town coming (the rest: any of towns)
var home_pop := 10088
var first_rival := "Consuegra"
var broadcast                 # optional TV presentation, only during a Pelotazo match
var playing := false                     # a bet being played out (the match, his word after it)
var force = null                         # (the tests) true: Madridejos wins, false: they lose; null: the draw
var _t := 0.0
var _slip: MeshInstance3D
var _cards := Node3D.new()

func setup(game) -> void:
	G = game
	_load_towns()
	futbol = FutbolS.new()
	futbol.setup(G, self)
	var at: Vector2 = spot()
	n = G._make_npc("cuartos", LOOK.duplicate(), "old_m", at)
	n.wspeed = G.paseos.PACE.old
	var call_at: Vector2 = at - futbol.campo.EV * 1.65 - futbol.campo.EU * 0.55 if futbol.campo != null else at
	zone.setup(G, call_at, false, BALL)
	zone.icon.pixel_size *= 0.60
	zone.icon.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	n.still = true
	n.walker = false
	n.h = face_h()
	n.home = at
	n.sync()
	_props()
	place_npc()

func _load_towns() -> void:
	var raw = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
	if raw is Dictionary:
		home_pop = int(raw.get("madridejos", home_pop))
		first_rival = String(raw.get("primero", first_rival))
		for t in raw.get("pueblos", []):
			if t is Array and t.size() >= 2 and int(t[1]) > 0 and int(t[1]) < 15000 and String(t[0]) != "Madridejos":
				towns.append([String(t[0]), int(t[1]), String(t[2]) if t.size() > 2 else ""])
		for t in raw.get("aparte", []):
			if t is Array and t.size() >= 2 and int(t[1]) > 0:
				extra.append([String(t[0]), int(t[1]), String(t[2]) if t.size() > 2 else ""])
		for f in raw.get("favoritos", []):
			if f is Array and f.size() >= 2 and float(f[1]) > 0.0:
				favs.append([String(f[0]), float(f[1])])
	if towns.is_empty():
		towns = [["Consuegra", 9767, "Toledo"]]

## the neck brace from the crash, and a betting slip held up before him
func _props() -> void:
	n.inner.add_child(Parts.part("cyl", 0xf2ede0, Vector3(0.0, 1.0, 0.0), Vector3(0.44, 0.15, 0.44)))
	n.inner.add_child(Parts.part("cyl", 0xd9d2bf, Vector3(0.0, 1.0, 0.0), Vector3(0.46, 0.03, 0.46)))
	n.hand_at = SLIP_HAND
	_slip = Parts.part("box", 0xf7f3e8, SLIP_HAND + Vector3(0.0, 0.1, 0.04), Vector3(0.11, 0.17, 0.012))
	n.inner.add_child(_slip)
	n.inner.add_child(_cards)
	_cards.position = SLIP_HAND
	_cards.visible = false
	for i in [-1,0,1]:
		var card := Node3D.new()
		_cards.add_child(card)
		card.rotation.z = i * 0.48
		card.position.z = 0.045 + i * 0.011
		card.add_child(Parts.part("box",0xfff9df,Vector3(0,0.12,0),Vector3(0.145,0.225,0.008)))
		card.add_child(Parts.part("box",0xa42e26,Vector3(0,0.12,0.005),Vector3(0.118,0.198,0.005)))

func spot() -> Vector2:
	return futbol.campo.map_at(SPOT.x, SPOT.y) if futbol.campo != null else Vector2(-180.0, -1730.0)

func face_h() -> float:                    # (looking at the pitch: +u)
	if futbol.campo == null:
		return 0.0
	var e: Vector2 = futbol.campo.EU
	return atan2(e.x, e.y)

func data() -> Dictionary:
	if not (G.stats.get("cuartos") is Dictionary):
		G.stats["cuartos"] = {}
	return G.stats["cuartos"]

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func unlocked() -> bool:
	return G != null and int(G.unlocked.get("apuestas", 0)) > 0

# Monday first. Each half-day has a single destination. Off-map rooms
# use the same unseen transitions as the other interiors, never a street route.
const WEEK := [
	["loteria", "trasgo"], ["mercao", "cartas"], ["cafe", "campo"],
	["loteria", "centro"], ["reencuentro", "cartas"], ["terraza", "campo"], ["casa", "campo"]
]
const ROOMS := ["trasgo", "reencuentro", "cafe", "cartas", "campo"]
const BALL := '<g stroke="#192d4a" stroke-linejoin="round"><circle cx="107" cy="111" r="87" fill="#fffbed" stroke="#fffbed" stroke-width="16"/><circle cx="107" cy="111" r="87" fill="#fffbed" stroke-width="7"/><path fill="#192d4a" stroke-width="5" d="M107 74L142 99L129 139H85L72 99Z M107 74V42L84 29L130 29L107 42 M72 99L43 89L25 106L38 64L43 89 M142 99L171 89L176 64L189 106L171 89 M85 139L66 165L79 190L42 161L66 165 M129 139L148 165L172 161L135 190L148 165"/></g><g stroke="#192d4a" stroke-width="6" fill="#ffca45"><circle cx="166" cy="191" r="39"/><circle cx="201" cy="158" r="38"/><path d="M215 141C186 126 176 187 215 174M177 153H210M177 163H208" fill="none"/></g>'
var zone := preload("res://scripts/zona_actividad.gd").new()
var venue := ""
var _quiet_until := 0.0
var _heading := 0.0
var idle_heading := 0.0
var _called := false

func focused() -> bool:
	return n.still and venue in ["cartas","trasgo","reencuentro","loteria","campo","terraza"] and not G.paseos.corrillo_with(n)

func at_ground() -> bool:
	return venue == "campo" and not n.away

func available() -> bool:
	return unlocked() and not playing and futbol.on and futbol.inside() and open_now() and G.trabajos._free()

func use_stop() -> void:
	if not available() or not zone.contains(G.player.p) or G.phone_call != null:
		return
	if at_ground():
		G.talk_to(n)
		return
	G.phone_call = {"npc":"cuartos", "say":[Loc.t("cuartos_answer")], "plain":true, "after":_come_over}
	G._answer_call()

func _come_over() -> void:
	if not available():
		return
	G.escenas.hold()
	G.escenas.fade(1.0, 0.22, func():
		G.escenas.end()
		G.escenas.fade(0.0, 0.25)
		if available():
			_called = true
			G.paseos.horarios.clear(n.id)
			if G.player.p.distance_to(spot()) < 1.0:
				G.player.p = zone.p
				G.player.sync()
			_arrive("campo", spot(), true)
			G.talk_to(n))

func receiving() -> bool:
	return G.stats.get("recao_quien") == "cuartos" and G.stats.get("recao") == "give" and not G.chavisca

func _plan() -> String:
	if receiving() or (G.side != null and G.side.get("who") == n.id):
		return "barrio"
	var h: float = G.clock
	if h >= 9.0 and h < 16.0:
		var morning: String = WEEK[G.weekday][0]
		# Stay for lunch at the bar. Keep the lottery and market hours.
		if morning in ["cafe","reencuentro","terraza"]:
			return morning
		if h < 13.5:
			if morning == "loteria" and h >= 9.5 and G.rufiano.kiosk() != null and G.rufiano.is_open():
				return morning
			if morning == "mercao":
				var market = G.eventos.get_event("mercao")
				if market != null and market.recao.keeps_home(n.id):
					return "barrio"
				if market != null and market.open():
					return morning
		if h < 12.0:
			return "casa"
		return "trasgo" if G.weekday==0 else "cafe" # El Reencuentro closes on Mondays.
	if h >= 16.0 and h < 21.0:
		var afternoon: String = WEEK[G.weekday][1]
		if afternoon in ["cartas","centro"] and (h >= 20 or G.world.centro_dia == null or not G.world.centro_dia.open_at(G.weekday,h)):
			return "casa"
		return afternoon
	return "casa"

func _destination(place: String) -> Vector2:
	_heading = 0.0
	match place:
		"campo":
			return spot()
		"loteria":
			var kiosk = G.rufiano.kiosk()
			_heading = kiosk.seller_face + PI
			return kiosk.buyer_spot
		"mercao":
			var spots: Array = G.eventos.get_event("mercao").unique_spots()
			if not spots.is_empty():
				return G.paseos.horarios.closest(spots, G.koke.post)
		"trasgo","reencuentro","cafe":
			var bar = G.world.trasgo if place == "trasgo" else G.world.reencuentro
			if bar != null and bar.dentro != null:
				var room = bar.dentro
				if place == "cafe":
					return room.origin + Vector2(-4.9,8.35)
				# Stand slightly to one side so the player can still use the machine.
				_heading = -PI * 0.65
				return room.origin + room.cabinet_spot + Vector2(1.44,0.84)
		"cartas":
			var hall = G.world.centro_dia.dentro
			# The fourth chair belongs to the player. Bet beside the table.
			_heading = -PI * 0.75
			return hall.ORIGIN + hall.CARDS + Vector2(1.18,1.18)
		"centro":
			return G.world.centro_dia.WALK[-1]
		"terraza":
			var square: Vector2 = MapData.poi("Plaza del Ayuntamiento")
			var tables := []
			for table in G.props.terrazas:
				if table is Dictionary and table.has("p"):
					tables.append(table.p)
			if not tables.is_empty():
				var p: Vector2 = G.paseos.horarios.closest(tables, square)
				var d := p.direction_to(square)
				_heading = atan2(-d.x,-d.y)
				return p + 1.65 * d
	return G.rondas.zones.square.front()

func _arrive(place: String, to: Vector2, relocate: bool) -> void:
	G.paseos.interrupt(n)
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.tick_bark(INF)
	n.still = true
	n.state = "idle"
	n.home = to
	_cards.visible = place == "cartas"
	_slip.visible = not _cards.visible
	idle_heading = face_h() if place == "campo" else _heading
	n.h = idle_heading
	n.away = place == "casa" and not G.sees(n.p)
	n.visible = not n.away
	if relocate:
		n.aparte = null # Re-evaluated in apartes at the new location.
		G.paseos._put(n, to)
	if place == "campo":
		n.global_position.y = futbol.campo.level
	venue = place

func sync_routine(reset := false) -> void:
	if not is_instance_valid(n) or not unlocked() or playing or futbol.campo == null:
		return
	var H = G.paseos.horarios
	if reset:
		_called = false
		H.clear(n.id)
	elif G.cine_lock or G.escenas.on or G.rondas._talking(n) or G.paseos.corrillo_with(n) or n.state not in ["idle","walk"]:
		return
	if _called:
		if futbol.inside() and (G.player.p.distance_to(n.p) < 8.0 or G.sees(n.p)):
			return
		_called = false
	var next := _plan()
	if not reset and n.away and next not in ROOMS and next != "casa" and G.watching_spawn(n.p):
		return
	if not reset and venue == next and not H.walking(n):
		if H.trips.has(n.id):
			H.cancel(n)
		if next == "casa" and not n.away and not G.sees(n.p):
			n.away = true
			n.visible = false
		return
	var to: Vector2 = H.destination(n, next, _destination)
	var interior := venue in ROOMS or next in ROOMS
	var end := 20.0 if next in ["cartas","centro"] else 21.0
	if G.clock<16.0:
		end = 16.0 if next in ["terraza","trasgo","cafe","reencuentro"] else 13.5
	var via := []
	if next == "centro" and H._watched(n) and not H.trips.has(n.id):
		var path: Array = G.world.centro_dia.WALK
		via = G.paseos.route(n.p, path.front())
		via.append_array(path.slice(1,-1))
	elif venue == "centro":
		via = G.world.centro_dia.walk_from(n.p,false)
	var priority: bool = next in ["casa","barrio"] or (n.away and G.clock>=12.0 and G.clock<16.0)
	var move: int = H.PLACE if reset else H.trip(n, next, to, end, priority, Vector2.INF, via, interior)
	if move != H.WAIT:
		_arrive(next, to, move == H.PLACE)
	elif H.walking(n) and n.away and not G.watching_spawn(n.p):
		n.away = false
		n.visible = true

func _remark() -> String:
	if venue == "loteria" and G.weekday == 3:
		return Loc.t("cuartos_check")
	if venue == "campo" and G.weekday == 6:
		return Loc.t("cuartos_sunday")
	return Loc.t("cuartos_vida_" + venue) if venue in ["mercao","cartas","campo","loteria","trasgo","reencuentro","cafe","centro","terraza"] else Loc.t("cuartos_barrio")

func _mutter() -> void:
	if G.time < _quiet_until or n.away or n.walker or not n.visible or n.is_barking() or G.dlg != null or G._ask != null or G.cine_lock or playing:
		return
	if G.player.p.distance_to(n.p) < 11.0 and n.state == "idle":
		n.bark(_remark(), 3.5)
		_quiet_until = G.time + randf_range(32.0, 54.0)

func place_npc() -> void:
	if n == null or not is_instance_valid(n):
		return
	if not unlocked() or futbol.campo == null:
		venue = ""
		n.away = true
		n.visible = false
		return
	if G.paseos.on:
		sync_routine(true)
	else:
		_arrive("campo",spot(),true)

func rival() -> String:
	var d := data()
	if not d.has("rival"):
		d["rival"] = first_rival
	return String(d["rival"])

func pop_of(town: String) -> int:
	for t in towns + extra:
		if String(t[0]) == town:
			return int(t[1])
	return home_pop

func first_match() -> bool:
	return int(data().get("n", 0)) == 0

const HOUSE := 0.9              # what the bets pay, against fair odds

## p: Madridejos wins; x0: what a bet on Madridejos pays (stake and all), x1: on the visitors
static func odds_for(home: int, away: int, first: bool) -> Dictionary:
	if first:
		return {"p": 0.5, "x0": 1.5, "x1": 1.5}
	var h := float(maxi(1, home))
	var a := float(maxi(1, away))
	# a tenth under fair odds: the house wins in the long run (the economy's review, the user, 8 Dec 2026, «Vale a todo»)
	return {"p": h / (h + a), "x0": maxf(1.01, snappedf(HOUSE * (1.0 + a / h), 0.01)), "x1": maxf(1.01, snappedf(HOUSE * (1.0 + h / a), 0.01))}

func odds() -> Dictionary:
	return odds_for(home_pop, pop_of(rival()), first_match())

func team_name(t: int) -> String:
	return "Madridejos" if t == 0 else rival()

func xs(x: float) -> String:
	var s := "x%.2f" % x
	return s.replace(".", ",") if Loc.comma() else s

static func eur(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if v < 0 else "") + s + out + " €"

static func payout(bet: Dictionary) -> int:
	return int(round(float(bet["amount"]) * float(bet["x"]))) if bool(bet["win"]) else 0

## a match to bet on, now
func open_now() -> bool:
	if bool(G.get("coop")):
		return true
	return futbol.playing_hour() and now_h() >= float(data().get("next", -1.0))

func givers(free_hands: bool) -> Array:
	if G.chavisca or not unlocked() or not free_hands or playing or not open_now() or n == null or not is_instance_valid(n) or futbol.campo == null:
		return []
	return [n]

# ---------------- opened by Koke's call ----------------
## Koke's word on the run done, heard to the end: the bets are open
func on_koke_call() -> void:
	if G.chavisca:
		return
	if not unlocked():
		G._unlock("apuestas")
	rival()
	place_npc()

## a game loaded: nothing half-played (a bet left in the middle of its match is settled as it was drawn)
func restore() -> void:
	playing = false
	futbol.clear()
	if is_instance_valid(broadcast):
		broadcast.stop()
	var tv = G.stats.get("pelotazo_tv")
	if tv is Dictionary and tv.get("bet") is Dictionary:
		var ticket: Dictionary = tv.bet
		var amount := settle_match(tv,ticket)
		G._refresh_counts()
		G.hud.toast(Loc.t("pr_tv_final")%[ticket.goals[0],ticket.goals[1],ticket.rival,eur(amount)],6.0)
	var d := data()
	if d.get("bet") is Dictionary:
		var bet: Dictionary = d["bet"]
		var pay := _settle_stats(bet)
		G._refresh_counts()
		var goals: Array = bet.get("goals", [0, 0])
		G.hud.toast(Loc.t("t_cuartos_saldado") % [int(goals[0]), int(goals[1]), String(bet.get("rival", "")), ("+" + eur(pay)) if pay > 0 else eur(-int(bet["amount"]))], 6.0)
	place_npc()

func tick(dt: float) -> void:
	futbol.tick(dt)
	zone.update_marker(G, unlocked() and futbol.on and futbol.inside() and not playing and G.dlg == null and G._ask == null, available(), true)
	if zone.visible:
		zone.position.y = float(futbol.campo.level) + 0.09
		zone.icon.position.y += 0.22
	_t -= dt
	if _t > 0.0:
		return
	_t = 1.0
	if unlocked() and G.paseos.on:
		sync_routine()
		_mutter()
	# Koke's word missed (his call is made once): he rings again with just that, an hour after the run and every hour
	if not G.chavisca and not unlocked() and G.get("koke") != null and G.koke.passed() and G.stats.has("koke_done_h") \
			and now_h() - float(G.stats["koke_done_h"]) >= 1.0 and not G.llamadas.pending("koke") \
			and (G.phone_call == null or String(G.phone_call.get("npc", "")) != "koke") and now_h() >= float(data().get("try", -1.0)):
		data()["try"] = now_h() + 1.0
		G.llamadas.ring({"npc": "koke", "lines": "koke_cuartos", "plain": true, "free_hands": true, "after": on_koke_call})

# ---------------- face to face ----------------
func talk(who) -> bool:
	if who == null or n == null or who != n or not unlocked():
		return false
	if not at_ground():
		G.folk.meet(n.id)
		if G.folk.amistad.chat(n): return true
		G.say(n.shown_name(), [_remark()], n.voice, null, n)
	else:
		_talk_him()
	return true

func _talk_him() -> void:
	var name: String = n.shown_name()
	var d := data()
	if playing:
		return
	var lines: Array = []
	if not bool(d.get("met", false)):
		lines = (Loc.t("cuartos_intro") as Array).duplicate()
		d["met"] = true
		G.folk.meet("cuartos")
	if not bool(G.get("coop")):
		if not futbol.playing_hour():
			G.say(name, lines + [Loc.t("cuartos_noche").pick_random()], n.voice)
			return
		if now_h() < float(d.get("next", -1.0)):
			G.say(name, lines + [Loc.t("cuartos_manana") % [rival(), maxi(1, ceili(float(d["next"]) - now_h()))]], n.voice)
			return
	if G.side != null or G.in_mission() or not futbol.on:
		G.say(name, lines + [Loc.t("cuartos_liao").pick_random()], n.voice)
		return
	if lines.is_empty():
		lines = [Loc.t("cuartos_hola").pick_random()]
	G.say(name, lines, n.voice, _ask_team)

## back to walking about after a question (as Fonsi's no, game.gd _vip_spar)
func _back() -> void:
	var tbc: bool = G.si < 0 or G.si >= G.steps.size() or String(G.steps[G.si].get("type", "")) == "tbc"
	G.phase = "free" if tbc else "play"

func _ask_team() -> void:
	var o := odds()
	var r := rival()
	G.ask(n, n.shown_name(), Loc.t("cuartos_q") % r, [
		[Loc.t("cuartos_a0") % xs(float(o["x0"])), func(): _ask_amount(0)],
		[Loc.t("cuartos_a1") % [r, xs(float(o["x1"]))], func(): _ask_amount(1)],
		[Loc.t("cuartos_a_no"), func(): _no()]])

func _ask_amount(team: int) -> void:
	if G.money <= 0:
		_back()
		G.say(n.shown_name(), [Loc.t("cuartos_sin")], n.voice)
		return
	var opts: Array = []
	for a in AMOUNTS:
		if a <= MAX_BET:
			opts.append([eur(a), (func(): _bet(team, a)) if G.money >= a else Callable()])
	if G.money < MAX_BET and not (G.money in AMOUNTS):
		var all_in: int = G.money
		opts.append([Loc.t("cuartos_todo") % eur(all_in), func(): _bet(team, all_in)])
	opts.append([Loc.t("cuartos_a_no"), func(): _no()])
	G.ask(n, n.shown_name(), Loc.t("cuartos_cuanto") % [team_name(team), eur(G.money)], opts)

func _no() -> void:
	_back()
	G.say(n.shown_name(), [Loc.t("cuartos_cobarde").pick_random()], n.voice)

## who wins: Madridejos with the odds' chance (or as the tests say)
func draw(o: Dictionary) -> bool:
	return (randf() < float(o["p"])) if force == null else bool(force)

## the scores, the winner's always more (no draws: it is a bet on a winner)
static func score_for(home_wins: bool) -> Array:
	var w: int = [1, 1, 1, 2, 2, 2, 2, 3, 3, 4].pick_random()
	var l: int = mini(w - 1, [0, 0, 0, 1, 1, 2].pick_random())
	return [w, l] if home_wins else [l, w]

func _bet(team: int, amount: int) -> void:
	_back()
	amount = mini(amount, mini(MAX_BET, G.money))
	if amount <= 0 or playing or data().has("bet"):
		return
	var r := rival()
	var bet := book_match(data(),r,odds(),team,amount)
	var x: float = bet.x
	var goals: Array = bet.goals
	Sfx.beep(523.0, 0.06, 1, -16.0)
	G.say(n.shown_name(), [Loc.t("cuartos_hecho") % [eur(amount), team_name(team), xs(x)], Loc.t("cuartos_secreto").pick_random()], n.voice, func():
		G.escenas.hold()
		G.escenas.fade(1.0, 0.6, func(): futbol.play_film(r, goals, _result)))

## Same draw and accounting for two fixtures. Each keeps its own saved slip.
func book_match(d: Dictionary,r: String,o: Dictionary,team: int,amount: int) -> Dictionary:
	if playing or d.has("bet") or team not in [0,1] or amount<1 or amount>mini(MAX_BET,G.money):
		return {}
	var x: float = float(o["x0"]) if team == 0 else float(o["x1"])
	var home_wins: bool = draw(o)
	var goals := score_for(home_wins)
	G.money -= amount
	G._refresh_counts()
	d["bet"] = {"team": team, "amount": amount, "x": x, "win": (team == 0) == home_wins, "rival": r, "goals": goals}
	d["n"] = int(d.get("n", 0)) + 1
	if not bool(G.get("coop")):
		d["next"] = now_h() + EVERY_H
	playing = true
	return d.bet

## after the match, on black: his word, at the rail
func _result() -> void:
	var d := data()
	if not (d.get("bet") is Dictionary):
		playing = false
		G.escenas.end()
		G.escenas.fade(0.0, 0.5)
		return
	var bet: Dictionary = d["bet"]
	var goals: Array = bet["goals"]
	var home_won: bool = int(goals[0]) > int(goals[1])
	var loser: String = String(bet["rival"]) if home_won else "Madridejos"
	var lines: Array = []
	if bool(bet["win"]):
		lines.append(Loc.t("cuartos_ganas") % eur(payout(bet)))
		lines.append(Loc.t("cuartos_yo_gana") % loser)
	else:
		lines.append(Loc.t("cuartos_pierdes").pick_random())
		lines.append(Loc.t("cuartos_yo_pierde") % loser)
	lines.append(Loc.t("cuartos_excusa").pick_random())
	lines.append(Loc.t("cuartos_manana_hay").pick_random())
	var h: float = face_h() + PI * 0.5           # (turned to you, along the rail; you beside him, so that the camera on
	n.h = h                                      # the pitch's side sees you both, not the back of your head)
	n.sync()
	if futbol.inside():
		G.player.p = n.p + Vector2(sin(h), cos(h)) * 1.3
		G.player.h = h + PI
		G.player.sync()
	G.escenas.talk(n.shown_name(), lines, n.voice, [_talk_shot()], _settle)
	G.escenas.fade(0.0, 0.6)

func _talk_shot() -> Array:
	var c = futbol.campo
	var at: Vector3 = n.global_position
	var mid: Vector3 = at + Vector3(sin(n.h), 0.0, cos(n.h)) * 0.65       # (between him and you)
	var look := mid + Vector3(0.0, 1.3, 0.0)
	var e3 := Vector3(c.EU.x, 0.0, c.EU.y)
	var from0: Vector3 = mid + e3 * 3.4 + Vector3(0.0, 1.7, 0.0)
	var from1: Vector3 = mid + e3 * 2.8 + Vector3(0.0, 1.6, 0.0)
	return [from0, from1, look, look + Vector3(0.0, -0.03, 0.0), 6.0]

## his word heard: the money, the count, the next match's town
func _settle() -> void:
	var d := data()
	G.escenas.end()
	playing = false
	if not (d.get("bet") is Dictionary):
		return
	var bet: Dictionary = d["bet"]
	var pay := _settle_stats(bet)
	G._refresh_counts()
	if pay > 0:
		G.hud.toast(Loc.t("t_cuartos_ganas") % eur(pay), 4.0)
		Sfx.jingle([523, 659, 784, 1047], 0.09)
	else:
		G.hud.toast(Loc.t("t_cuartos_pierdes") % eur(int(bet["amount"])), 4.0)
		Sfx.beep(220.0, 0.4, 3, -12.0, -120.0)
	G.folk.played("cuartos")

## a bet over: paid if it won, counted, the next town drawn
func _settle_stats(bet: Dictionary) -> int:
	return settle_match(data(),bet)

func settle_match(d: Dictionary,bet: Dictionary) -> int:
	if not is_same(d.get("bet"),bet):
		return 0
	d.erase("bet")
	var pay := payout(bet)
	G.money += pay
	if pay > 0:
		d["won"] = int(d.get("won", 0)) + 1
		# This brief names El Cuartos as the one paying out at the ground.
		if is_same(d,G.stats.get("cuartos")):
			G.diario.publish("apuestas")
	d["net"] = int(d.get("net", 0)) + pay - int(bet["amount"])
	d["best"] = maxi(int(d.get("best", 0)), pay - int(bet["amount"]))
	d["rival"] = draw_rival(String(bet.get("rival", "")))
	return pay

## the next town: one of the user's favourites by its per cent, or else any of the list; never `prev` again
func draw_rival(prev: String) -> String:
	var t := _pick_town()
	var tries := 0
	while t == prev and tries < 12:
		t = _pick_town()
		tries += 1
	return t

func _pick_town() -> String:
	var r := randf() * 100.0
	for f in favs:
		r -= float(f[1])
		if r < 0.0 and pop_of(String(f[0])) != home_pop:
			return String(f[0])
		if r < 0.0:
			break
	return String(towns.pick_random()[0])

# ---------------- the Agenda ----------------
func record_data() -> Array:
	var d := data()
	var net: int = int(d.get("net", 0))
	return [int(d.get("n", 0)), int(d.get("won", 0)), ("+" if net > 0 else "") + eur(net), rival()]

func record_line() -> String:
	return Loc.t("log_cuartos") % record_data()

## its row in the Agenda: where he is, and the arrow to him if there is a match on
func from_agenda() -> void:
	if not unlocked():
		G.hud.toast(Loc.t("log_not_now"), 3.0)
		return
	if not futbol.playing_hour():
		G.hud.toast(Loc.t("t_cuartos_noche"), 4.0)
	elif now_h() < float(data().get("next", -1.0)):
		G.hud.toast(Loc.t("t_cuartos_luego") % [rival(), maxi(1, ceili(float(data()["next"]) - now_h()))], 5.0)
	else:
		G.hud.toast(Loc.t("t_cuartos_donde") % rival(), 5.0)
		if G.chavisca or receiving():
			G.select_mission("mg:apuestas")
		elif n in G.marcas.givers():
			G.track_pick = ""
			G.select_mission("giver:cuartos")
