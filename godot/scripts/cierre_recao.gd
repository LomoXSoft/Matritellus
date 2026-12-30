extends RefCounted
## The errand of the close: «Que necesito que me hagas un recao» (guion/fable/cierre.md §6; the user, 26 Dec 2026, «2. a»:
## the oil of the first day). Once the credits have passed, the Paca, two steps from your door, sends you for the oil
## of the Eusebio's bar again: the Loli at the green gate, six bottles on the roof rack, and the clock to the kiosk
## with every knock costing a bottle, as in «La crisis del aceite» (missions.gd "paca".."deliver"). It pays what it paid
## that day, once. It is not part of the story, which is whole when the credits end: it waits for as long as you like.
##
## Those steps are the first of the main chain and cannot be played again from outside it, so this is a small script
## of its own with the same clock (game.gd timer, bottles, _show_bottles, the newspaper of a failed run), owned by
## cierre.gd, which is what game.gd talks to. Where it stands is in stats.fin_recao:
##   "" (the Paca) -> "loli" -> "carga" (the pallet) -> "paca_fin" (back to her) -> "done"
## The run itself ("reparto") is never in the save: it is "carga" with `running` up, so a game loaded or a run failed
## is back at the pallet.

const TIME := 150.0                # seconds from the pallet to the kiosk, as the first day (missions.gd "deliver")
const PAY := 50
const EACH := 5                    # and this for every bottle that gets there

var G
var left := 0.0                    # of the run
var inside := 0.0                  # seconds stood in the circle of where you are going
var running := false               # the bottles are up and the clock is going
var failed := false                # the newspaper of a failed run is up: back to the pallet when it is shut

func _init(game) -> void:
	G = game

## a new game, a game loaded, the title
func reset() -> void:
	if failed or running:
		_unload()
	running = false
	failed = false
	inside = 0.0

# ---------------- where it stands ----------------
func available() -> bool:
	return G.cierre!=null and G.cierre.done() and not G.chavisca and not G.coop

func stage() -> String:
	if not available(): return ""
	var st := String(G.stats.get("fin_recao",""))
	if st=="carga" and running: return "reparto"
	return "paca" if st=="" else st

func done() -> bool:
	return String(G.stats.get("fin_recao",""))=="done"

func active() -> bool:
	return available() and not done()

## the co-op's gate stands open for you whatever the day and the hour (game.gd, with the first day's own)
func gate() -> bool:
	return stage() in ["carga","reparto"]

func objective() -> String:
	match stage():
		"paca","paca_fin": return Loc.t("obj_paca")
		"loli": return Loc.t("obj_coop")
		"carga": return Loc.t("obj_load")
		"reparto": return Loc.t("obj_kiosk")
	return ""

## [what to do, where, who it follows, with the column of light that is for what is done with the car]
func visit() -> Array:
	if not active() or MapData.town!="":
		return []
	var text := objective()
	match stage():
		"paca","paca_fin":
			var paca = G.named.get("paca")
			return [text,paca.p,paca,false] if _there(paca) else [text,null]
		"loli":
			var loli = G.named.get("loli")
			return [text,loli.p,loli,false] if _there(loli) else [text,null]
		"carga": return [text,G.places["coop_yard"]["p"],null,true]
		"reparto": return [text,G.places["kiosk"]["p"],null,true]
	return []

## who carries the green arrow; whoever does is kept at their post by the rounds (paseos.gd _wanted): the Loli waits
## at the gate though the co-op is shut
func givers(free_hands: bool) -> Array:
	if not active() or MapData.town!="" or not free_hands:
		return []
	match stage():
		"paca","paca_fin": return [G.named.get("paca")]
		"loli": return [G.named.get("loli")]
	return []

## (not `visible`: the game hides everybody who is far from you, game.gd npc_hide_d2, and the arrow must lead you there)
func _there(n) -> bool:
	return n!=null and is_instance_valid(n) and not n.away

# ---------------- talking ----------------
func talk(n) -> bool:
	if not active() or G.side!=null or G.phase not in ["play","free"] or failed:
		return false
	var st := stage()
	if n.id=="paca":
		match st:
			"paca":
				G.say("",Loc.t("fin_paca")[0],"adult_m",_tells.bind(n))
				return true
			"loli","carga","reparto":
				G.say(n.shown_name(),Loc.t("fin_paca_espera"),n.voice,null,n)
				return true
			"paca_fin":
				G.say(n.shown_name(),(Loc.t("fin_paca_fin") as Array).slice(0,2),n.voice,_glad.bind(n),n)
				return true
	elif n.id=="loli" and st=="loli":
		G.say(n.shown_name(),Loc.t("fin_loli"),n.voice,_signed,n)
		return true
	return false

func _to(st: String) -> void:
	G.stats["fin_recao"] = st
	inside = 0.0
	G._save(G.save_si)
	G._show_step()

## her phone put away, she says what she wants
func _tells(n) -> void:
	if not is_instance_valid(n): return
	G.say(n.shown_name(),(Loc.t("fin_paca") as Array).slice(1),n.voice,G.porton.last_errand.bind(_sent),n)

## her eyes go glad, and it is soon over (chara.gd glad_eyes)
func _glad(n) -> void:
	if is_instance_valid(n) and n.has_method("glad_eyes"): n.glad_eyes(true)
	G.say("",Loc.t("fin_paca_fin")[2],"adult_m",_over.bind(n))

func _over(n) -> void:
	if is_instance_valid(n) and n.has_method("glad_eyes"): n.glad_eyes(false)
	G.chismes.mission_over("cierre")               # (the town talks of the oil: chisme_cierre, murmullo_cierre)
	_to("done")

func _sent() -> void:
	_to("loli")
	G.hud.toast(Loc.t("t_takecar"))

## the delivery note signed with your name: the gate opens (game.gd coop_open)
func _signed() -> void:
	_to("carga")
	G.hud.toast(Loc.t("t_gate"),3.5)
	Sfx.noise(1.2,-14.0)
	Sfx.beep(70.0,1.2,3,-16.0,25.0)

# ---------------- the run ----------------
func tick(dt: float) -> void:
	if failed:
		if G.phase!="failed":                      # (the newspaper shut: game.gd _retry has put the van back at the pallet)
			failed = false
			if G.steps[G.si]["type"]=="tbc": G.phase = "free"
			_load()
		return
	if not active() or G.phase not in ["play","free"] or MapData.town!="" or G.side!=null:
		return
	var pp: Vector2 = G.in_car.p if G.in_car!=null else G.player.p
	match stage():
		"carga":
			if G.dlg==null and _stood(pp.distance_to(G.places["coop_yard"]["p"])<7.5,dt):
				_load()
		"reparto":
			if G.dlg!=null: return
			left -= dt
			var t := maxf(0.0,left)
			G.timer = t
			G.hud.timer_slot.countdown(int(t),t<20.0,G.HudS.Indicator.Kind.OIL,G.bottles)
			if t<10.0 and int(t)!=int(t+dt):
				Sfx.beep(880.0,0.07)
			if _stood(pp.distance_to(G.places["kiosk"]["p"])<8.0,dt):
				_deliver()
			elif left<=0.0:
				_fail("time")

## in the circle for as long as the game asks of any (game.gd dwell)
func _stood(there: bool,dt: float) -> bool:
	if not there:
		inside = 0.0
		return false
	inside += dt
	if inside<float(G.dwell):
		return false
	inside = 0.0
	return true

## six bottles on the roof rack and the clock running (game.gd begin_step "deliver")
func _load() -> void:
	running = true                               # (not in the save: a run is whole or it is not)
	left = TIME
	inside = 0.0
	G.timer = left
	G.bottles = 6
	G.hud.timer_slot.countdown(int(left),false,G.HudS.Indicator.Kind.OIL,G.bottles)
	G._show_bottles()
	G._show_step()
	Sfx.jingle([392,523,659,784])
	if G.in_car==null:
		G.hud.toast(Loc.t("t_onfoot"))

func _unload() -> void:
	if G.hud!=null and G.hud.timer_slot.visible and G.hud.timer_slot.mode==G.HudS.Indicator.Kind.OIL:
		G.hud.timer_slot.visible = false
	G.bottles = 0
	if G.hud!=null: G._show_bottles()

## a knock with the bottles up (game.gd _crash): one less, or two
func crashed(c,impact: float) -> void:
	if stage()!="reparto" or failed or c!=G.in_car or impact<=7.0 or G.phase not in ["play","free"]:
		return
	G.bottles -= mini(G.bottles,2 if impact>15.0 else 1)
	G._show_bottles()
	Sfx.beep(1400.0,0.2,1,-10.0,-900.0)
	if G.bottles>0:
		G.hud.toast(Loc.t("t_bottle").pick_random() % G.bottles)
	else:
		_fail("oil")

## the notice the game has had since the first day (diario.gd: its front page, and back to the pallet when it is shut)
func _fail(why: String) -> void:
	if failed: return
	failed = true
	running = false                              # (at the pallet again: game.gd _retry saves as it puts the van back)
	G.hud.timer_slot.visible = false
	G._fail(why)

## at the kiosk: what got there is paid, the once, and the Eusebio says his piece
func _deliver() -> void:
	var kept: int = G.bottles
	running = false
	_unload()
	G.set_target(null,false)
	G.money += PAY+kept*EACH
	G._refresh_counts()
	G.stats["fin_recao"] = "paca_fin"
	G._save(G.save_si)
	var e = G.named.get("eusebio")
	if e!=null and is_instance_valid(e) and not e.away:      # (his line from the bar, in or out of sight)
		G.say(e.shown_name(),Loc.t("fin_eusebio"),e.voice,G._show_step,e if e.visible else null)
	else:
		G._show_step()
