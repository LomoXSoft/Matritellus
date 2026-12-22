extends RefCounted
## Josefa's knickers: the errand of El Mercao' (the user, 7 Dec 2026: «el primer martes por la mañana podría llamarte
## la Josefa para pedirte una bragas, te hace un bizum de 1€ y tienes que ir al mercao al puesto de bragas, que salga
## el objeto 3D girando que se llame "bragas de vieja" por 1€ en frente del puesto y que se pueda comprar. Al volver
## recibes P.C por el favor y te dice la Josefa que todos los martes hay mercao en el recinto ferial y nunca sabes que
## puedes encontrarte»).
##
##   - The call: a Tuesday morning (CALL_FROM to CALL_UNTIL, the market selling) after her Vizum (fondo_casa.gd; at
##     least CALL_AFTER_VIZUM hours after it, so Koke's call comes first), with your hands free. Not in Modo Golismeo
##     (nothing rings there). Hung up: her Vizum of PRICE €, and the errand is on.
##   - At the market: «Bragas de vieja», a spinning thing before the knickers' stall (pickups.gd "bragas"), PRICE €.
##   - Back to her: PC for the favour, trust, and her word about the market.
##   - The market packs up with them unbought: the errand is off, and she rings again the next Tuesday, with no
##     second euro.
##   - Until it is done she does not go to the market herself (mercao.gd calls): she cannot leave the house, she says.
##
## Its state: G.stats "bragas" ("" / "buy" / "give" / "done"), "bragas_pagado" (her euro sent), "bragas_dia" (the day
## she last rang and you answered), "bragas_done" (the day it was done: the register's "hecha"). The errands' slot
## (G.side, id "bragas") is taken when it is free: dropped by the story, it comes back by itself (as El Ecoletas's).
## game.gd reaches it through eventos.gd and mercao.gd (givers, can_buy/buy, side_show/side_drop/side_talk, carried).

const PRICE := 1
const PC := 3
const TRUST := 10
const CALL_FROM := 8.0
const CALL_UNTIL := 12.0
const CALL_AFTER_VIZUM := 2.0
const BUY_REACH := 2.25
const TAG := "bragas_josefa"
const STALL := "bragas"

var G
var M                       # the market (mercao.gd)
var _rung_day := -1         # the day she was last put through (the call may wait for your hands to be free)
var _aim := Vector2.ZERO    # where the arrow was last sent

func setup(game, market) -> void:
	G = game
	M = market

func stage() -> String:
	return String(G.stats.get("bragas", "")) if G != null else ""

func _set_stage(s: String) -> void:
	G.stats["bragas"] = s

func done() -> bool:
	return stage() == "done"

func active() -> bool:
	return G != null and G.side != null and String(G.side.get("id", "")) == "bragas"

func paid() -> bool:
	return bool(G.stats.get("bragas_pagado", false))

## she stays away from the market until she has them (from her Vizum on: before it she knows nothing of you)
func keeps_home() -> bool:
	return G.stats.has("vizum") and not done() and not bool(G.chavisca)

func josefa():
	var n = G.named.get("josefa")
	return n if n != null and is_instance_valid(n) else null

func seller():
	for e in M.people:
		if String(e["id"]) == STALL and is_instance_valid(e["n"]):
			return e["n"]
	return null

## before the stall's table, where its customers stand
func spot() -> Vector2:
	var s: Dictionary = M.stall(STALL)
	return M.Puestos.spot_of(s, 0.0, 1.7) if not s.is_empty() else Vector2.ZERO

func _take_slot() -> void:
	G.side = {"id": "bragas", "who": "josefa", "stage": stage(), "t": 0.0}

## a game begins or is loaded: the slot and the thing for sale as the stats have them
func restore() -> void:
	_rung_day = -1
	var st := stage()
	if G.pickups != null:
		if st == "buy" and M.open():
			_spawn()
		else:
			G.pickups.remove_tag(TAG)
	if (st == "buy" or st == "give") and G.side == null:
		_take_slot()

func _calm() -> bool:
	return (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null and not G.cine_lock

## with the market's own tick (mercao.gd, every half second; not while the Events are put off)
func tick() -> void:
	if M.off or bool(G.chavisca) or G.pickups == null:
		return
	var st := stage()
	if st == "done":
		return
	if st == "buy" and not M.open():             # (they pack up, and you have not bought them)
		_late()
		return
	if st == "buy" or st == "give":
		if G.side == null and _calm() and G.comida.faint == null:      # (the slot free again: on it goes)
			_take_slot()
			G._show_step()
			show()
		elif active() and st == "give":
			var n = josefa()
			if n != null and (n.p as Vector2).distance_to(_aim) > 2.0:  # (she has moved: the arrow after her)
				show()
		return
	if _calm() and _due():
		_rung_day = int(G.day_n)
		G.llamadas.ring({"npc": "josefa", "lines": "josefa_bragas_call_otra" if paid() else "josefa_bragas_call",
			"plain": true, "free_hands": true, "valid": _wanted, "after": _called})

## is it the hour for her to ring?
func _due() -> bool:
	if not G.stats.has("vizum") or int(G.weekday) != int(M.DAY) or not M.open():
		return false
	var h := float(G.clock)
	if h < CALL_FROM or h >= CALL_UNTIL:
		return false
	if int(G.stats.get("bragas_dia", -1)) == int(G.day_n) or _rung_day == int(G.day_n) or G.llamadas.pending("josefa"):
		return false
	return G.llamadas.now() >= float(G.stats.get("vizum_h", 0.0)) + CALL_AFTER_VIZUM

## (the call waited for your hands: is it still wanted when they are free?)
func _wanted() -> bool:
	return stage() == "" and not M.off and M.open()

## hung up: her euro (the first time only), and the errand on if they are still selling
func _called() -> void:
	if stage() != "":
		return
	G.stats["bragas_dia"] = int(G.day_n)
	if not paid():
		G.stats["bragas_pagado"] = true
		G.money += PRICE
		G._refresh_counts()
		G.hud.toast(Loc.t("t_bragas_vizum") % PRICE, 6.0)
	if not M.open():
		return
	_set_stage("buy")
	if G.side == null:
		_take_slot()
	G.hud.show_card(Loc.t("bragas_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	_spawn()
	G._show_step()
	show()

func _spawn() -> void:
	var at := spot()
	if G.pickups == null or at == Vector2.ZERO:
		return
	G.pickups.spawn("bragas", at, {"tag": TAG, "auto": false, "caption": Loc.t("bragas_tag_buy"), "label": Loc.t("inv_n_bragas")})

# ---------------- bought at the stall ----------------
func can_buy() -> bool:
	if stage() != "buy" or M.off or not M.open() or G.indoors or G.in_car != null:
		return false
	var at := spot()
	return at != Vector2.ZERO and (G.player.p as Vector2).distance_to(at) < BUY_REACH

func buy_spot() -> Vector3:
	var at := spot()
	return Vector3(at.x, MapData.foot(at) + 1.85, at.y)

func buy_prompt() -> String:
	return Loc.t("p_buy_tobacco") % PRICE        # («Comprar (N €)»: the one label for everything sold)

func buy() -> void:
	if not can_buy():
		return
	if G.money < PRICE:
		G.hud.toast_warning(Loc.t("bragas_no_money") % PRICE, 3.5)
		Sfx.beep(196.0, 0.18, 1, -14.0)
		return
	G.money -= PRICE
	G._refresh_counts()
	G.pickups.take_tag(TAG)
	_set_stage("give")
	if active():
		G.side["stage"] = "give"
	var s = seller()
	if s != null:
		s.bark((Loc.t("bragas_vendidas") as Array).pick_random(), 3.6)
	show()

## the market has packed up with them unbought: off, until she rings again next Tuesday
func _late() -> void:
	_set_stage("")
	G.pickups.remove_tag(TAG)
	if active():
		G.side = null
		G._show_step()
	G.hud.toast_warning(Loc.t("t_bragas_tarde"), 6.0)

# ---------------- the errand's slot ----------------
func show() -> void:
	if not active():
		return
	var st := stage()
	if st == "buy":
		G.hud.set_objective(G._tag(), Loc.t("obj_bragas_buy") % PRICE)
		G.set_target(spot(), false)
	elif st == "give":
		G.hud.set_objective(G._tag(), Loc.t("obj_bragas_give"))
		var n = josefa()
		if n != null:
			_aim = n.p
			G.set_target(n.p, false)

## the story starts up again: the slot is given up, nothing is lost (tick takes it back when it is free)
func abort() -> void:
	if active():
		G.side = null

## who has it for you now: Josefa, once you carry them (marcas.gd, through eventos.gd)
func givers(_free_hands: bool) -> Array:
	var n = josefa()
	return [n] if stage() == "give" and n != null and not n.away and n.visible else []

## in your pockets (inventario.gd, through eventos.gd)
func carried() -> Array:
	if stage() != "give":
		return []
	return [{"id": "bragas", "icon": "bragas", "name": Loc.t("inv_n_bragas"), "desc": Loc.t("inv_d_bragas"), "qty": 1, "key": true}]

# ---------------- handed over ----------------
func talk(n) -> bool:
	if n == null or String(n.id) != "josefa" or stage() != "give":
		return false
	_finish(n)
	return true

func _finish(n) -> void:
	_set_stage("done")
	G.stats["bragas_done"] = int(G.day_n)
	if active():
		G.side = null
	G.chismes.mission_over("bragas")
	G.diario.publish("bragas")
	G.folk.add("josefa", TRUST)
	G.add_pc(PC, true)
	G._mission_done()
	G._show_step()
	G.say(n.shown_name(), Loc.t("josefa_bragas_done"), n.voice)
