extends RefCounted
## «La Estación No Se Cierra»: the story's mission after El Ecoletas, the way to the abandoned bus station's works
## (estacion.gd, arreglos.gd, inauguracion.gd). The user, 9 Dec 2026: «Me gusta lo de Alberto y los tres. Y el extra de
## Koke. Si el jugador está debajo de los 30 P.C podemos hacer que cada uno de los tres que tiene que convencer le den
## 1 P.C.»
##
##   - two game hours after El Ecoletas's masks, Alberto rings: the bridge was won, now they are after the station. He
##     waits at its boarded door (Alberto himself, taken there while nobody sees; the walks bring him back afterwards);
##   - face to face, his offer (a new platform, «La Estación No Se Cierra»): no signatures this time, three to win over,
##     each with a reason of their own: Felipe El Perchos (people from out of town came to play), El Ecoletas (fewer
##     cars; he signs the permits) and the mayor (says nothing in many words: if the neighbours restore it, he opens
##     it). Each gives you a Punto Cívico if you have fewer than the works cost;
##   - the three won over, Alberto rings: now the P.C. From then on, and only then, the station's sign is on offer
##     (inauguracion.gd on_offer, arreglos.gd here); the opening is the end of it, and Alberto rings to thank you
##     (+5 P.C., +10 of his trust);
##   - three game hours on, Koke rings to grumble: the buses take his taxi's fares.
## A station restored before this mission was in the game (no "est_tres") ends it quietly. Never in the Modo Golismeo.
##
## Kept in G.stats: "est_seen" (game hours), "est_called", "est_met", "est_on", "est_felipe", "est_eco", "est_alcalde",
## "est_tres", "est_tres_rung", "est_listo" (the P.C. reached, said once), "est_open_h", "est_done", "est_done_h",
## "est_koke".

const CALL_AFTER_H := 2.0           # from El Ecoletas's masks to Alberto's call
const THANKS_AFTER_H := 0.25        # from paying to his thanks (the opening is played meanwhile)
const KOKE_AFTER_H := 3.0           # from the thanks to Koke's grumble
const PC := 5                       # the story's
const TRUST := 10
const THREE := ["felipe", "ecoletas", "alcalde"]
const KEY := {"felipe": "est_felipe", "ecoletas": "est_eco", "alcalde": "est_alcalde"}
const LINES := {"felipe": "est_felipe", "ecoletas": "est_eco", "alcalde": "alcalde_est"}
const TITLE := "est_title"
const KEYS := ["est_seen", "est_called", "est_met", "est_on", "est_felipe", "est_eco", "est_alcalde", "est_tres", "est_tres_rung",
	"est_listo", "est_open_h", "est_done", "est_done_h", "est_koke", "est_taquilla"]

var G
var _t := 0.0
var _rung := ""                     # the call asked for since the game began or was loaded (not asked twice)
var _hint_t := 0.0
var quiet_test := false             # (the self-test's other modes: none of its calls in the middle of theirs)

func setup(game) -> void:
	G = game
	var args := OS.get_cmdline_user_args()
	quiet_test = args.has("--selftest") and not args.has("--plataforma")

## a game begun or loaded: the calls may be asked for again
func restore() -> void:
	_rung = ""
	_t = 0.0

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func cost() -> int:
	return int(G.arreglos.PLACES["estacion"]["cost"]) if G.get("arreglos") != null and G.arreglos != null else 30

func restored() -> bool:
	return G.stats.has("estacion")

func unlocked() -> bool:
	return G != null and not G.chavisca and G.get("eco") != null and G.eco != null and G.eco.done() \
		and G.get("arreglos") != null and G.arreglos != null and G.arreglos.place("estacion") != null

func done() -> bool:
	return bool(G.stats.get("est_done", false))

func active() -> bool:
	return G.side != null and String(G.side.get("id", "")) == "estacion"

func won(id: String) -> bool:
	return bool(G.stats.get(KEY[id], false))

func won_n() -> int:
	var k := 0
	for id in THREE:
		if won(id):
			k += 1
	return k

## where it stands: "" (not yet), "wait" (his call to come), "meet" (his offer at the door), "tres", "pc" (the P.C. to
## gather and pay), "open" (paid: his thanks to come), "done"
func stage() -> String:
	if done():
		return "done"
	if not G.stats.has("est_seen"):
		return ""
	if restored():
		return "open"
	if bool(G.stats.get("est_tres", false)):
		return "pc"
	if bool(G.stats.get("est_on", false)):
		return "tres"
	if bool(G.stats.get("est_called", false)) or bool(G.stats.get("est_met", false)):
		return "meet"
	return "wait"

## the station's sign: paid for only once the three are won over
func may_fix() -> bool:
	return stage() == "pc"

func alberto():
	var a = G.named.get("alberto")
	return a if a != null and is_instance_valid(a) else null

## [where Alberto waits, facing]: before the boarded door, to one side of where the works sign will stand
func meet_spot() -> Array:
	var f: Dictionary = G.inaug.frame("estacion")
	var out: Vector2 = f["out"]
	return [(f["door"] as Vector2) + out * 2.6 - (f["side"] as Vector2) * 1.8, atan2(out.x, out.y)]

func _put_alberto(force: bool) -> void:
	var a = alberto()
	if a == null or a.away or (G.dlg != null and G.dlg.get("from") == a) or G.talk_npc == a:
		return
	var at: Array = meet_spot()
	if (a.p as Vector2).distance_to(at[0]) < 2.0:
		return
	if not force and (G.sees(a.p) or G.sees(at[0])):
		return
	a.p = at[0]
	a.h = at[1]
	a.sync()

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 1.0
	if quiet_test or not unlocked():
		return
	var calm: bool = (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null and not G.cine_lock
	if done():
		if not bool(G.stats.get("est_koke", false)) and G.stats.has("est_done_h") and _rung != "koke" and calm and G.folk.knows("koke") \
				and now_h() >= float(G.stats["est_done_h"]) + KOKE_AFTER_H:
			_rung = "koke"
			G.llamadas.ring({"npc": "koke", "lines": "est_koke", "plain": true, "after": _koke_done})
		return
	if restored() and not bool(G.stats.get("est_tres", false)):      # (restored before this mission was in the game)
		G.stats["est_done"] = true
		return
	if not G.stats.has("est_seen"):
		G.stats["est_seen"] = now_h()
		return
	match stage():
		"wait":
			if calm and G.side == null and _rung != "call" and now_h() >= float(G.stats["est_seen"]) + CALL_AFTER_H:
				_rung = "call"
				G.llamadas.ring({"npc": "alberto", "lines": "est_call", "plain": true, "free_hands": true,
					"valid": func(): return stage() == "wait", "after": _called})
		"meet":
			_put_alberto(false)
		"tres":
			if G.side == null and calm and not G.in_mission():      # (taken, the slot free again: on it goes)
				G.side = {"id": "estacion", "stage": "tres", "who": ""}
				G._show_step()
				show()
			if active():
				_hint_t -= 1.0
				if _hint_t <= 0.0:
					_hint_t = 3.0
					show()                       # (the arrow on the nearest of the three still to win over)
		"pc":
			if not bool(G.stats.get("est_tres_rung", false)) and _rung != "tres" and calm:
				_rung = "tres"
				G.llamadas.ring({"npc": "alberto", "lines": "est_tres_call", "plain": true,
					"valid": func(): return stage() == "pc", "after": _tres_heard})
			if G.pc >= cost() and not bool(G.stats.get("est_listo", false)) and calm and G.phone_call == null:
				G.stats["est_listo"] = true
				G.hud.toast(Loc.t("t_est_listo") % cost(), 6.0)
				Sfx.jingle([523, 659, 784], 0.08)
				G._show_step()
		"open":
			if G.stats.has("est_open_h") and _rung != "thanks" and calm and now_h() >= float(G.stats["est_open_h"]) + THANKS_AFTER_H:
				_rung = "thanks"
				var thanks: Array = Loc.t("est_gracias").duplicate()
				if int(G.stats.get("bus_viajes", 0)) == 0:
					thanks.append(Loc.t("est_billete") % G.autobuses.FARE)
				G.llamadas.ring({"npc": "alberto", "lines": "est_gracias", "say": thanks, "plain": true,
					"valid": func(): return stage() == "open", "after": _reward})

func _called() -> void:
	G.stats["est_called"] = true
	G.folk.meet("alberto")
	_put_alberto(false)
	G.hud.toast(Loc.t("log_est_meet"), 6.0)
	Sfx.jingle([392, 523, 659], 0.08)
	G._show_step()

func _tres_heard() -> void:
	G.stats["est_tres_rung"] = true
	G._show_step()

func _koke_done() -> void:
	G.stats["est_koke"] = true

## for the marks (marcas.gd): Alberto at the door while his offer waits; the three still to win over while it is on
func givers(_free_hands: bool) -> Array:
	if not unlocked():
		return []
	match stage():
		"meet":
			var a = alberto()
			return [a] if a != null and not a.away else []
		"tres":
			if not active():
				return []
			var out: Array = []
			for id in THREE:
				var n = G.named.get(id)
				if not won(id) and n != null and is_instance_valid(n) and not n.away and (n.visible or id == "ecoletas"):
					out.append(n)
			return out
	return []

## the objective and the arrow while the three are being won over
func show() -> void:
	if not active():
		return
	G.hud.set_objective(G._tag(), Loc.t("obj_est_tres") % won_n())
	var best = null
	var bd := 1e9
	for n in givers(true):
		var d: float = (n.p as Vector2).distance_to(G.player.p)
		if d < bd:
			bd = d
			best = n
	G.set_target(best.p if best != null else null, false)
	if best != null:
		G.target_follow = best

## (game.gd _story_visit) what the story says when you are free: go to Alberto; gather the P.C.; pay at the sign
func visit() -> Array:
	match stage():
		"meet":
			var a = alberto()
			return [Loc.t("obj_est_meet"), a.p if a != null else meet_spot()[0]]
		"pc":
			if G.pc >= cost():
				return [Loc.t("obj_est_pagar"), G.inaug.spot("estacion")]
			return [Loc.t("obj_est_pc") % cost(), null]
	return []

## the errand dropped: what is won stays, and it goes on afterwards (tick)
func abort() -> void:
	if active():
		G.side = null

## talking to somebody: true if it was ours
func talk(n) -> bool:
	if n == null or not unlocked():
		return false
	var id := String(n.id)
	match stage():
		"meet":
			if id == "alberto":
				_talk_meet(n)
				return true
		"tres":
			if id == "alberto":
				G.say(n.shown_name(), [Loc.t("est_busy") % won_n()], n.voice)
				return true
			if id in THREE and not won(id):
				_win(n)
				return true
	return false

func _talk_meet(a) -> void:
	if G.side != null and not active():
		G.hud.toast(Loc.t("log_not_now"), 3.5)
		return
	var lines: Array = Loc.t("est_ask") if bool(G.stats.get("est_met", false)) else Loc.t("est_intro")
	G.stats["est_met"] = true
	G.say(a.shown_name(), lines, a.voice, func():
		G._offer(a, Loc.t(TITLE), _begin, false, "step", func(): G._show_step()))      # (turned down: his "reject_alberto")

func _begin() -> void:
	G.stats["est_on"] = true
	if G.paseos.on:
		G.eco.sync_routine()
	var a = alberto()
	G.say(a.shown_name(), Loc.t("est_go"), a.voice, func():
		G.side = {"id": "estacion", "stage": "tres", "who": ""}
		G.hud.show_card(Loc.t(TITLE), "")
		Sfx.jingle([392, 523, 659, 784])
		G._show_step()
		show())

func _win(n) -> void:
	var id := String(n.id)
	G.folk.meet(id)
	G.say(n.shown_name(), Loc.t(LINES[id]), n.voice, func():
		G.stats[KEY[id]] = true
		var gift: bool = G.pc < cost()           # (a Punto Cívico from each, to whoever is short of the works' cost)
		if gift:
			G.add_pc(1)
		G.hud.toast(Loc.t("t_est_won_pc" if gift else "t_est_won") % [n.shown_name(), won_n()], 4.5)
		Sfx.jingle([523, 659, 784], 0.08)
		if won_n() >= THREE.size():
			G.stats["est_tres"] = true
			if active():
				G.side = null
			G.set_target(null, false)
		G._show_step()
		show())

## (arreglos.gd fix) the station paid for: his thanks come after the opening
func opened() -> void:
	if done() or not bool(G.stats.get("est_tres", false)):
		return
	G.stats["est_open_h"] = now_h()

func _reward() -> void:
	if done():
		return
	G.stats["est_done"] = true
	G.stats["est_done_h"] = now_h()
	G.folk.add("alberto", TRUST)
	G.add_pc(PC)
	G._refresh_counts()
	G.diario.publish("estacion")
	G._mission_done()
	G._show_step()
