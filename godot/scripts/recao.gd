extends RefCounted
## El recao del martes: the weekly errand of El Mercao' (the user, 7 Dec 2026: «me gustaría añadir que todos los
## martes una vez completado lo de la Josefa, se llame un NPC único para que vayas al mercao a comprarle algo, te hace
## vizum por valor del precio y vas al mercao a hablar con un NPC vendedor relacionado para que te lo venda (sin objeto
## 3D girando, solo en inventario, se puede vender por la mitad de lo que se compró). Si se lo entregas antes del
## jueves ganas PC y confianza, si no, pierdes confianza (la mitad de lo que ganarías) y te llama enfadado.»).
##
##   - Who and what: every Tuesday after Josefa's knickers are done (bragas.gd), at midnight, one of the neighbours you
##     know by name and one of GOODS are picked. That neighbour stays away from the stalls that day until they have it
##     (mercao.gd calls): they cannot go, that is why they ring.
##   - In their own words (the user, 7 Dec 2026: «Que las frases entren en el modo de hablar de cada NPC único, así
##     podemos meterlos a todos»): Loc "<id>_recao" (the call), "<id>_recao_ok" (the thanks), "<id>_recao_mal" (the
##     scolding). Whoever of the Agenda has them may ring: callers().
##   - The call: that Tuesday from CALL_FROM to CALL_UNTIL with the market selling and your hands free. Hung up: their
##     Vizum of the thing's price, and the errand is on. Not answered, they try again every hour (llamadas.gd) until
##     CALL_UNTIL; after it there is none that week.
##   - At the market: talk to a seller of the thing's kind of stall (the second stalls of the same goods round the bend
##     count) and they ask «Comprar (N €)». Paid, it goes to your pockets with the things you can use or drop
##     (inventario.gd, stats "inv"): nothing spins before the stall. Lost before it is handed over, the stall sells you
##     another while the market is there, out of your own money.
##   - Handed over before Thursday (talking to them with it on you): PC, TRUST and their thanks.
##   - Thursday comes without it: it is off, TRUST / 2 lost, and they ring you in a temper (from ANGRY_FROM, when the
##     line is free). What you bought, if you did, stays in your pockets: any stall's seller gives half what it cost
##     for it (mercao.gd sale_of / sellable: «En cualquier vendedor del puesto se puede vender objetos no clave»).
##
## Its state, in G.stats: "recao" ("buy" / "give"; not there: nothing on), "recao_quien" and "recao_cosa" (who and what: picked on
## "recao_elegido", a day), "recao_dia" (the day the call was answered), "recao_hasta" (the day it is too late:
## the call's day + DAYS), "recao_hecho" (the day one was last handed over), "recao_n" (how many have been),
## "recao_bronca" + "recao_bronca_cosa" (who still has to ring you in a temper, and about what), "recao_ultimo"
## (who rang last week: not twice running), "recao_visto" (one has been heard: the register's "abierta").
## The errands' slot (G.side, id "recao") is only held while there is something to buy and the market sells, so the
## two days it may take silence nobody else's call. game.gd reaches it through eventos.gd and mercao.gd.
##
## PC, TRUST and GOODS have the user's yes (7 Dec 2026: «Me parece bien»); the hours are Eventos's own.

const PC := 3
const TRUST := 10
const CALL_FROM := 9.0
const CALL_UNTIL := 13.0
const DAYS := 2                 # (rung on Tuesday: Thursday at midnight it is too late)
const ANGRY_FROM := 8.0

## never the one who rings, whatever words he had: Vasile sells at the market himself that day. The rest who do not
## ring are those with no words for it: the goat and Rodolfo the dog, and El Pochi until the user writes his (his talks
## are the user's own: "pochi_recao", "_ok", "_mal" would put him in with nothing else to change).
const NOT_THEM := ["vasile"]
## the Sala Cavernas's people: they are about the town whenever their hall is shut, worn or restored (fiesta.gd; the
## user, 7 Dec 2026), so they can be found on a Tuesday wherever the map has the hall. Nobody rings whom you could not
## find before Thursday.
const NIGHT_PEOPLE := ["ezequiel", "frank", "angelus"]

## what they may ask for: the thing (its pocket name and words: Loc inv_n_/inv_d_/recao_cosa_ + id), the kind of
## stall that sells it and what it costs. Even prices: sold, it gives back half. They are stalls that only talked.
const GOODS := [
	{"id": "m_cinturon", "stall": "cinturones", "price": 6},
	{"id": "m_alfombra", "stall": "alfombras", "price": 20},
	{"id": "m_cremallera", "stall": "merceria", "price": 2},
	{"id": "m_hule", "stall": "telas", "price": 6},
	{"id": "m_calcetines", "stall": "calcetines", "price": 4},
	{"id": "m_manta", "stall": "mantas", "price": 14},
	{"id": "m_sarten", "stall": "menaje", "price": 10},
	{"id": "m_bacalao", "stall": "bacalao", "price": 8},
	{"id": "m_pimenton", "stall": "especias", "price": 2},
	{"id": "m_claveles", "stall": "flores", "price": 6},
	{"id": "m_acelgas", "stall": "verdura", "price": 2},
	{"id": "m_bolso", "stall": "bolsos", "price": 12},
]

var G
var M                       # the market (mercao.gd)
var quiet := false          # (the self-test's: nobody is picked and nobody rings while it checks the rest of the market)
var _rung_day := -1         # the day they were last put through (the call may wait for your hands to be free)

func setup(game, market) -> void:
	G = game
	M = market

# ---------------- what is on ----------------
func stage() -> String:
	return String(G.stats.get("recao", "")) if G != null else ""

func who() -> String:
	return String(G.stats.get("recao_quien", ""))

func npc():
	var n = G.named.get(who())
	return n if n != null and is_instance_valid(n) else null

static func goods_of(id: String) -> Dictionary:
	for g: Dictionary in GOODS:
		if String(g["id"]) == id:
			return g
	return {}

func goods() -> Dictionary:
	return goods_of(String(G.stats.get("recao_cosa", "")))

func item() -> String:
	return String(goods().get("id", ""))

func price() -> int:
	return int(goods().get("price", 0))

## «una alfombra»: the thing as it is said in a sentence
static func thing_of(id: String) -> String:
	return String(Loc.t("recao_cosa_" + id))

func thing() -> String:
	return thing_of(item())

func has_item() -> bool:
	return item() != "" and int((G.stats.get("inv", {}) as Dictionary).get(item(), 0)) > 0

func active() -> bool:
	return G != null and G.side != null and String(G.side.get("id", "")) == "recao"

## after Josefa's knickers, from the Tuesday after them
func unlocked() -> bool:
	return String(G.stats.get("bragas", "")) == "done" and int(G.stats.get("bragas_done", -1)) < int(G.day_n) and not bool(G.chavisca)

## there is something to buy at the stalls: not bought yet, or bought and gone from your pockets
func wants() -> bool:
	var st := stage()
	return (st == "buy" or (st == "give" and not has_item())) and not goods().is_empty()

## the one who rings that Tuesday stays away from the stalls until they have it (mercao.gd calls)
func keeps_home(id: String) -> bool:
	return id != "" and id == who() and int(G.stats.get("recao_elegido", -1)) == int(G.day_n) and int(G.stats.get("recao_hecho", -1)) != int(G.day_n) \
		and not quiet and not M.off

## a neighbour's name inside a sentence: «la Maruja», «el Fonsi» (their names are written «La Maruja»; the article
## only goes down in Spanish), and without what their tag adds in brackets («El Venancio (funeraria)»)
static func name_of(n) -> String:
	if n == null:
		return ""
	var s: String = n.shown_name()
	var cut := s.find(" (")
	if cut > 0:
		s = s.left(cut)
	return _first(s, false) if Loc.lang == "es" and (s.begins_with("La ") or s.begins_with("El ")) else s

## what a name or a stall brings into a Spanish sentence: «de el Fonsi» is «del Fonsi», «a el de las sartenes» is
## «al de las sartenes», «pa el Fonsi» is «pa'l Fonsi»
static func es(s: String) -> String:
	if Loc.lang != "es":
		return s
	return s.replace(" de el ", " del ").replace(" a el ", " al ").replace(" pa el ", " pa'l ")

static func _first(s: String, upper: bool) -> String:
	return s if s == "" else ((s.left(1).to_upper() if upper else s.left(1).to_lower()) + s.substr(1))

## the sellers of its kind of stall who are there now
func sellers() -> Array:
	var out: Array = []
	var kind := String(goods().get("stall", ""))
	if kind == "":
		return out
	for e in M.people:
		var s: Dictionary = M.stall(String(e["id"]))
		if not s.is_empty() and String(s["kind"]) == kind and is_instance_valid(e["n"]):
			out.append(e["n"])
	return out

## the first stall of its kind: where the arrow sends you, and whose name the errand says
func _stall() -> Dictionary:
	var kind := String(goods().get("stall", ""))
	for s: Dictionary in M.stalls:
		if String(s["kind"]) == kind:
			return s
	return {}

func stall_name() -> String:
	return String(Loc.t("n_mercao_" + String(goods().get("stall", ""))))

## the errand's words in a line: {cosa} {Cosa} (the thing), {euros}, {puesto} {Puesto} (the stall), {quien} (who it is for)
static func put(l: String, what: Dictionary, n) -> String:
	var thing_s := thing_of(String(what.get("id", "")))
	var stall_s := String(Loc.t("n_mercao_" + String(what.get("stall", ""))))
	return es(l.replace("{cosa}", thing_s).replace("{Cosa}", _first(thing_s, true)).replace("{euros}", str(int(what.get("price", 0)))) \
		.replace("{puesto}", _first(stall_s, false)).replace("{Puesto}", _first(stall_s, true)).replace("{quien}", name_of(n)))

## a Loc pool's lines with this week's errand in them
func _fill(lines: Array, fem := false, what := {}) -> Array:
	var n = npc()
	var out: Array = []
	for l in Loc.speaker(lines, fem):
		out.append(put(String(l), goods() if what.is_empty() else what, n))
	return out

## has this neighbour their own words for the errand?
static func has_lines(id: String) -> bool:
	return id != "" and Loc.raw(id + "_recao") != null

## a neighbour's lines for it: kind "" the call, "_ok" the thanks, "_mal" the scolding. Their own (Loc "<id>_recao" +
## kind); the batch for anybody (recao_call / recao_thanks / recao_bronca) only if they had none.
func _words(id: String, kind: String) -> Array:
	var key := id + "_recao" + kind
	if Loc.raw(key) == null:
		key = String({"": "recao_call", "_ok": "recao_thanks", "_mal": "recao_bronca"}[kind])
	var pool: Array = Loc.t(key)
	return pool[posmod(int(G.stats.get("recao_n", 0)) + int(G.day_n), pool.size())]

# ---------------- the week's turn ----------------
func restore() -> void:
	_rung_day = -1
	if stage() != "" and goods().is_empty():      # (a thing that is no longer in the list: nothing to ask for)
		_clear()

func _calm() -> bool:
	return (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null and not G.cine_lock

func _clear() -> void:
	G.stats.erase("recao")
	if active():
		G.side = null
		G._show_step()

## with the market's own tick (mercao.gd, every half second, every day of the week; not while the Events are put off)
func tick() -> void:
	if M.off or quiet or bool(G.chavisca):
		return
	var st := stage()
	if st != "" and int(G.day_n) >= int(G.stats.get("recao_hasta", 0)):
		_fail()
		return
	_angry()
	if st == "buy" or st == "give":
		var buying: bool = wants() and M.open()
		if active() and not buying:                   # (bought, or they have packed up: the slot is somebody else's)
			G.side = null
			G._show_step()
		elif buying and G.side == null and _calm() and G.comida.faint == null:
			_take_slot()
			G._show_step()
			show()
		return
	_pick()
	if _calm() and _due():
		_rung_day = int(G.day_n)
		var n = npc()
		G.llamadas.ring({"npc": who(), "say": _fill(_words(who(), ""), n.voice.ends_with("_f")),
			"lines": "recao_call", "plain": true, "free_hands": true, "valid": _wanted, "after": _called})

## who may ring: the Agenda's neighbours (comunidad.gd roster) you know by name who have their own words for it and
## can be found before Thursday
func callers() -> Array:
	var out: Array = []
	var known: Array = G.folk.ids()
	for id in G.comunidad.roster():
		var n = G.named.get(id)
		if known.has(id) and n != null and is_instance_valid(n) and has_lines(String(id)) and not (String(id) in NOT_THEM) and _about(String(id)):
			out.append(String(id))
	out.sort()
	return out

func _about(id: String) -> bool:
	if not (id in NIGHT_PEOPLE):
		return true
	var f = G.get("fiesta")
	return f != null and f.get("sala") != null

## Tuesday begins: who rings this week and what for
func _pick() -> void:
	if int(G.weekday) != int(M.DAY) or int(G.stats.get("recao_elegido", -1)) == int(G.day_n) or not unlocked():
		return
	var ids: Array = callers()
	if ids.size() > 1:
		ids.erase(String(G.stats.get("recao_ultimo", "")))
	if ids.is_empty():
		return
	G.stats["recao_elegido"] = int(G.day_n)
	G.stats["recao_quien"] = String(ids.pick_random())
	G.stats["recao_cosa"] = String((GOODS.pick_random() as Dictionary)["id"])

func _due() -> bool:
	if int(G.weekday) != int(M.DAY) or not M.open() or int(G.stats.get("recao_elegido", -1)) != int(G.day_n) or npc() == null or goods().is_empty():
		return false
	var h := float(G.clock)
	if h < CALL_FROM or h >= CALL_UNTIL:
		return false
	return int(G.stats.get("recao_dia", -1)) != int(G.day_n) and _rung_day != int(G.day_n) and not G.llamadas.pending(who())

## (the call waited for your hands: is it still wanted when they are free?)
func _wanted() -> bool:
	return stage() == "" and not M.off and M.open() and int(G.stats.get("recao_elegido", -1)) == int(G.day_n) and float(G.clock) < CALL_UNTIL

## hung up: their Vizum, and the errand is on
func _called() -> void:
	if stage() != "" or goods().is_empty():
		return
	var n = npc()
	G.stats["recao_dia"] = int(G.day_n)
	G.stats["recao_hasta"] = int(G.day_n) + DAYS
	G.stats["recao_ultimo"] = who()
	G.stats["recao_visto"] = true
	G.stats["recao"] = "buy"
	G.money += price()
	G._refresh_counts()
	G.hud.toast(es(String(Loc.t("t_recao_vizum")) % [name_of(n), price(), thing()]), 6.5)
	G.hud.show_card(Loc.t("recao_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	if G.side == null and M.open():
		_take_slot()
		G._show_step()
		show()

# ---------------- the errands' slot, while there is something to buy ----------------
func _take_slot() -> void:
	G.side = {"id": "recao", "who": who(), "stage": "buy", "t": 0.0}

func show() -> void:
	if not active():
		return
	var n = npc()
	G.hud.set_objective(G._tag(), es(String(Loc.t("obj_recao_buy")) % [thing(), stall_name(), price(), name_of(n)]))
	var s := _stall()
	if not s.is_empty():
		G.set_target(M.Puestos.spot_of(s, 0.0, 1.7), false)

## the story starts up again: the slot is given up, nothing is lost (tick takes it back when it is free)
func abort() -> void:
	if active():
		G.side = null

# ---------------- bought by talking to the seller ----------------
## is this the seller to talk to about it? (mercao.gd talk, before their own talk)
func sells(n) -> bool:
	return wants() and M.open() and n in sellers()

func offer(n, g: String) -> void:
	var prev: String = G.phase
	G.ask(n, n.shown_name(), _fill([String(Loc.t("recao_q_" + g))], String(n.voice).ends_with("_f"))[0], [
		[String(Loc.t("mercao_comprar")) % price(), func():
			G.phase = prev
			buy(n, g)],
		[Loc.t("mercao_no"), func():
			G.phase = prev
			G.say(n.shown_name(), [Loc.t("mercao_adios_" + g).pick_random()], n.voice)]])

## paid for and in your pockets: true if it was sold
func buy(n, g: String) -> bool:
	if not wants():
		return false
	if G.money < price():
		Sfx.beep(196.0, 0.18, 1, -14.0)
		G.say(n.shown_name(), [Loc.t("mercao_pobre_" + g).pick_random()], n.voice)
		return false
	G.money -= price()
	G._refresh_counts()
	G.inventario.add_item(item(), 1)
	G.stats["recao"] = "give"
	if active():
		G.side = null
		G._show_step()
	Sfx.jingle([523, 659, 784], 0.08)
	var to = npc()
	G.hud.toast(es(String(Loc.t("t_recao_buy")) % [_first(thing(), true), name_of(to)]), 5.0)
	n.bark(Loc.t("mercao_vendido_" + g).pick_random(), 3.2)
	return true

# ---------------- handed over ----------------
## who has a mark over their head for it: the sellers while there is something to buy, the neighbour once you carry it
func givers(_free_hands: bool) -> Array:
	var st := stage()
	if st == "" or quiet or M.off:
		return []
	if wants():
		return sellers().filter(func(s): return not s.away and s.visible) if M.open() else []
	var n = npc()
	return [n] if st == "give" and n != null and not n.away and n.visible else []

func talk(n) -> bool:
	if n == null or stage() != "give" or String(n.id) != who() or not has_item() or quiet or M.off:
		return false
	_finish(n)
	return true

func _finish(n) -> void:
	var said: Array = _fill(_words(who(), "_ok"), String(n.voice).ends_with("_f"))
	G.inventario.remove_item(item(), 1)
	G.stats.erase("recao")
	G.stats["recao_hecho"] = int(G.day_n)
	G.stats["recao_n"] = int(G.stats.get("recao_n", 0)) + 1
	if active():
		G.side = null
	G.hud.stamp(Loc.t("stamp_done"))
	Sfx.jingle([523, 659, 784, 1047], 0.12)
	G.folk.add(who(), TRUST)
	G.add_pc(PC, true)
	G._mission_done()
	G._show_step()
	G.say(n.shown_name(), said, n.voice)

# ---------------- Thursday, and they have not got it ----------------
func _fail() -> void:
	var id := who()
	var n = npc()
	G.stats["recao_bronca"] = id
	G.stats["recao_bronca_cosa"] = item()
	G.hud.toast(es(String(Loc.t("t_recao_fail")) % [name_of(n), thing()]), 6.5)
	_clear()
	G.folk.add(id, -(TRUST / 2))

## the one you let down rings, in a temper, once: by day, when nothing is in the way
func _angry() -> void:
	var id := String(G.stats.get("recao_bronca", ""))
	if id == "":
		return
	var n = G.named.get(id)
	var what := goods_of(String(G.stats.get("recao_bronca_cosa", "")))
	if n == null or not is_instance_valid(n) or what.is_empty():
		G.stats.erase("recao_bronca")
		return
	if float(G.clock) < ANGRY_FROM or not _calm() or G.llamadas.pending(id):
		return
	var said: Array = _fill(_words(id, "_mal"), String(n.voice).ends_with("_f"), what)
	G.stats.erase("recao_bronca")                    # (put through: answered or not, they say it the once)
	G.llamadas.ring({"npc": id, "say": said, "lines": "recao_bronca", "plain": true, "once": true})

