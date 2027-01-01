extends RefCounted
## Jobs: paid work you can do over and over (the user, 21 November 2026). The house you inherit costs 210.000 € all
## told (fondo_casa.gd), and nothing else in the game paid more than a few hundred, so: "Quiero meter los tres. De
## momento pon que se puedan activar en un NPC genérico que dé trabajos en la plaza del ayuntamiento, luego ya los
## repartiremos para que los den distintos NPCs. Es más, podemos poner que hablar con Henry cuando no sea jueves te dé
## misiones de reparto a distintos NPCs."
##
##   El de las faenas, a generic man on the Plaza del Ayuntamiento, gives three:
##     reparto   a load picked up somewhere in town and taken by car to a house across it, against the clock: paid
##               200-600 € by how fast and how whole it gets there
##     jornal    a day in the fields outside town: saffron flowers to pick by hand before the time is up, 25 € each
##               (up to 30: 750 €, and a bonus if you pick them all)
##   Henry, any day but Thursday (Thursday is the ham's), sends you with an order to somebody you know: it gets cold,
##   so the quicker the better (30-150 €, and they like you a little better for it).
##
## (He also had a taxi shift; since 23 Nov 2026 the taxi is Koke el Kokas's, once a day against the clock: koke.gd,
## kind "kokas" here, whose tick, show and abort are his.)
##
## They take the errand slot (G.side = {id: "trabajo", kind, stage...}): one thing at a time, and a main mission that
## starts drops them (abort). The money earned is kept in G.stats["trabajos"] = {kind: total}.

const GIVER_LOOK := {
	"top": 3, "shirt": 0x6b8e5a, "skin": 0xe0b48c, "hair": 0x5a4636, "hair_style": 0, "brows": 15, "face": 23,
	"eyes": 0, "blush": 1, "nose": 3,
	"hat": "cap", "hat_color": 0x2c3e50, "scale": 1.0, "build": 1.12,
}
const FIELD_N := 30
const FIELD_PAY := 12            # (25 until 8 Dec 2026: the economy's review, «Vale a todo»)
## a day's jobs (the economy's review, the user, 8 Dec 2026, «Vale a todo»): the first DIA_LLENO of a game day are paid in
## full, the next ones half, and after DIA_TOPE there is no more work that day (the giver, Henry and Javi say so)
const DIA_LLENO := 4
const DIA_TOPE := 7
const FIELD_ALL := 50
const FIELD_TIME := 150.0
const STOP_SPEED := 3.0

var G
var giver                       # El de las faenas (npc.gd)
var _dwell := 0.0
var _out_t := 0.0
var _beat_t := 0.0

# ---------------- the neighbours without a mission of their own ----------------
## The user, 2 Dec 2026: "un modo de ganar P.C. con personajes sin misión es que estén dentro de los objetivos de los
## trabajos (jamón, pollo, taxi, ...) y además de pagarte te puedan dar +X P.C. por un trabajo que les hagas al día como
## máximo". So: Henry's and Javi's orders go to them now and then, one of them may hail Koke's taxi (koke.gd), and a
## load may be for one of them instead of a house. A job done for one gives +1 P.C., +2 done perfectly (the chicken still
## hot, the order or the load in the first half of its time, the fare with more than half the time to spare); once a
## day each, PC_DIA a day in all, none in Golismeo. They like you better for it too (VECINO_TRUST, not 2), and thank you
## in their own words (Loc "vecino_gracias_<id>"; in the taxi "vecino_taxi_<id>": where to, and a word on the way).
## (The +5 goes with the day's P.C. only: after it, an order for them is +2 as for anybody.)
const VECINOS := ["vasile", "edut", "foski", "pochi", "rufiano", "dolores", "genaro", "anselmo", "ramirez", "feliciano",
	"solteron", "divorciado"]
const PC_DIA := 3
const VECINO_TRUST := 5

var _vuelta := {}               # id: {p, home, t}: a neighbour a job keeps still (t < 0) or has let go (t: seconds since)
var _vuelta_t := 0.0

## today's account: {dia, ids (those who gave already), n (P.C. given)}
func _pc_today() -> Dictionary:
	var d = G.stats.get("pc_vecinos")
	if not (d is Dictionary) or int(d.get("dia", -1)) != int(G.day_n):
		d = {"dia": int(G.day_n), "ids": [], "n": 0}
	return d

## how many P.C. a job for `id` could still give today (0: none)
func pc_left(id: String) -> int:
	if G.chavisca or not (id in VECINOS):
		return 0
	var d := _pc_today()
	if id in d["ids"]:
		return 0
	return clampi(PC_DIA - int(d["n"]), 0, 2)

## what the objective promises: the plain +1 (the second, for doing it perfectly, is a surprise)
func pc_for(id: String) -> int:
	return mini(1, pc_left(id))

## the job for them is done: 1 P.C., 2 if `perfect`, no more than today's left; what was given
func pc_vecino(id: String, perfect: bool) -> int:
	var k: int = mini(2 if perfect else 1, pc_left(id))
	if k <= 0:
		return 0
	var d := _pc_today()
	(d["ids"] as Array).append(id)
	d["n"] = int(d["n"]) + k
	G.stats["pc_vecinos"] = d
	G.add_pc(k, true)                            # (before Alberto's explanation, kept on account)
	return k

## " · +1 P.C." for the objective, or nothing
func pc_tag(id: String) -> String:
	var k := pc_for(id)
	return Loc.t("obj_pc_tag") % k if k > 0 else ""

func vecino(n) -> bool:
	return n != null and is_instance_valid(n) and String(n.id) in VECINOS

## their thanks for a job, in their own words (or `plain`, the job's own, when they have none)
func vecino_line(n, key: String, plain: String):       # (a String, or an Array of bubbles for say(): flat() for a bark)
	var k: String = key + "_" + String(n.id)
	var fem: bool = String(n.voice).ends_with("_f")
	if Loc.TX.has(k):
		return Loc.speaker(Loc.t(k).pick_random(), fem)
	return Loc.speaker(Loc.t(plain).pick_random(), fem)

## one line out of a String or an Array of bubbles (a bark, a single label)
static func flat(v) -> String:
	return " ".join(PackedStringArray(v)) if v is Array else String(v)

## keep them where they are, for a job: a fare waiting, a load waited for (npc state "busy": paseos.gd, rondas.gd and the
## cars leave them be)
func hold(n) -> void:
	var id := String(n.id)
	if not _vuelta.has(id):
		G.paseos.untether(n)                     # (out on a stroll: their home is a stop on it; untethered, their post)
		_vuelta[id] = {"p": n.p, "home": n.home, "still": n.still, "t": -1.0}
	_vuelta[id]["t"] = -1.0
	n.state = "busy"
	n.still = true

## done with them: they stand a moment where they are, and are back where they were once nobody sees them (or, seen
## all along, they get on with their day from there after a minute and a half)
func let_go(n) -> void:
	if n == null or not is_instance_valid(n):
		return
	var id := String(n.id)
	if not _vuelta.has(id):
		if n.state == "busy":
			n.state = "idle"
		return
	if n.state == "fly" or n.state == "down":    # (sent flying while they waited: their own spot back, and up they get)
		_give_back(id, n)
		return
	_vuelta[id]["t"] = 0.0
	n.state = "busy"

## their home and stillness as they were (not where they stand), and out of the list
func _give_back(id: String, n) -> void:
	var v: Dictionary = _vuelta[id]
	n.home = v["home"]
	n.still = bool(v["still"])
	_vuelta.erase(id)

## free for a job: not pinned by their own script (Rufiano in his kiosk's hours, Vasile asleep or on his way to bed);
## `seen`: drawn too (near you: the taxi's fares), as far-off people are not drawn (a load across town)
func free_for_job(n, seen := true) -> bool:
	if n == null or not is_instance_valid(n) or n.away or (seen and not n.visible) or not (n.state in ["idle", "walk"]):
		return false
	match String(n.id):
		"solteron":
			return G.tenis==null or G.tenis.soltero.dance.is_empty()
		"rufiano":
			return G.rufiano == null or not G.rufiano.is_open()
		"vasile":
			return G.vasile == null or not (G.vasile.asleep or float(G.vasile._going) > 0.0)
	return true

func _vuelta_tick(dt: float) -> void:
	if _vuelta.is_empty():
		return
	_vuelta_t -= dt
	var look := _vuelta_t <= 0.0
	if look:
		_vuelta_t = 0.5
	for id in _vuelta.keys():
		var v: Dictionary = _vuelta[id]
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			_vuelta.erase(id)
			continue
		if float(v["t"]) < 0.0:
			continue
		v["t"] = float(v["t"]) + dt
		if n.state != "busy" and not n.away:     # (somebody else has them now: a fall, the riot)
			_give_back(id, n)
			continue
		if not look or float(v["t"]) < 4.0 or n.away:
			continue
		if not G.sees(n.p) and not G.sees(v["p"]):
			n.p = v["p"]
		elif float(v["t"]) < 90.0:
			continue
		n.state = "idle"
		_give_back(id, n)
		n.wpts = []
		n.wa = -1
		n.wb = -1
		n.sync()

## one of them for a load, now and then: known, out in town, `rmin`-`rmax` from `from`, by a street a car can take
func _reparto_vecino(from: Vector2, rmin: float, rmax: float):
	if G.chavisca or randf() > 0.5:
		return null
	var cands: Array = []
	for id in G.folk.ids():
		if pc_for(String(id)) <= 0 or not G.named.has(id):
			continue
		var n = G.named[id]
		if not free_for_job(n, false):
			continue
		var p: Vector2 = n.p
		if p.x < MapData.xmin or p.x > MapData.xmax or p.y < MapData.zmin or p.y > MapData.zmax:
			continue
		var d := p.distance_to(from)
		if d < rmin or d > rmax:
			continue
		var r: Dictionary = MapData.nearest_road(p)
		if r.get("seg") == null or not MapData.drivable(r["seg"]) or (r["p"] as Vector2).distance_to(p) > 6.0:
			continue
		cands.append(n)
	return cands.pick_random() if not cands.is_empty() else null

## the load's neighbour, if it had one: let go
func _free_vecino() -> void:
	if active() and G.side.has("vecino"):
		let_go(G.named.get(String(G.side["vecino"])))

func setup(game) -> void:
	G = game
	giver = G._make_npc("faenas", GIVER_LOOK.duplicate(), "adult_m", _giver_spot())
	giver.still = true
	var pl = G.world.get("plaza")
	if pl != null:
		var to: Vector2 = pl.spot(0.0, 60.0) - giver.p          # (facing out over the square)
		giver.h = atan2(to.x, to.y)
	giver.sync()
	place_giver()

## The jobs are there once Tía Paca has told you how to earn money (the user, 23 Nov 2026: "Terminada la conversación se
## desbloquean trabajos y puntos de venta de azafrán"; fondo_casa.gd _curro_talk): until then El de las faenas is not on
## the square, and Henry has no orders for you.
func unlocked() -> bool:
	return G != null and bool(G.stats.get("curro", false))

func place_giver() -> void:
	if giver != null and is_instance_valid(giver):
		giver.away = not unlocked()
		giver.visible = unlocked()

func _giver_spot() -> Vector2:
	var pl = G.world.get("plaza")
	if pl != null:
		return pl.spot(6.0, 24.0)
	return MapData.poi("Plaza del Ayuntamiento") + Vector2(4.0, 4.0)

func active() -> bool:
	return G != null and G.side != null and G.side.get("id", "") == "trabajo"

func kind() -> String:
	return String(G.side.get("kind", "")) if active() else ""

func earned(k := "") -> int:
	var d: Dictionary = G.stats.get("trabajos", {})
	if k != "":
		return int(d.get(k, 0))
	var t := 0
	for v in d.values():
		t += int(v)
	return t

func _henry_day() -> bool:
	return int(G.weekday) != 3

func _free() -> bool:
	return G.side == null and not G.in_mission() and G.comida.faint == null

## the jobs paid today (G.stats "curros_dia": [day_n, how many])
func hechos_hoy() -> int:
	var d = G.stats.get("curros_dia", [])
	return int(d[1]) if d is Array and d.size() == 2 and int(d[0]) == int(G.day_n) else 0

## whether there is still work today
func hay_faena() -> bool:
	return hechos_hoy() < DIA_TOPE

# ---------------- who has something for you ----------------
func givers(free_hands: bool) -> Array:
	var out: Array = []
	if free_hands and giver != null and is_instance_valid(giver) and giver.visible:
		out.append(giver)
	if free_hands and henry_can() and G.named.has("henry"):
		out.append(G.named["henry"])
	if active():
		if kind() in ["pedido", "pollo"] and G.side["stage"] == "pedido" and _who() != null:
			out.append(_who())
	return out

# ---------------- talking ----------------
func talk(n) -> bool:
	if n == null:
		return false
	if n.id == "faenas":
		_giver_talk(n)
		return true
	return false

## the order handed over by talking to whoever it is for (game.gd talk_to asks this first of all)
func hand_over(n) -> bool:
	if n != null and active() and kind() in ["pedido", "pollo"] and G.side["stage"] == "pedido" and n == _who():
		_pedido_done(n)
		return true
	return false

## Henry's counter (game.gd _food_offer) has "Un pedido pa llevar" among its answers when he has one for you
func henry_can() -> bool:
	return unlocked() and _henry_day() and _free() and hay_faena() and G.negocio("restaurantes") and G.paseos.on_duty("henry")      # (and only with his kitchen open: "Fuera de horario no hay trabajos")      # (his counter opens once Josefa has sent you to the restaurants, his orders once Tía Paca has told you of them)

func _giver_talk(n) -> void:
	if active():
		G.say(n.shown_name(), Loc.t("faenas_busy_mine"), n.voice)
		return
	if not _free():
		G.say(n.shown_name(), Loc.t("faenas_busy"), n.voice)
		return
	if not hay_faena():
		G.say(n.shown_name(), Loc.t("faenas_no_hay"), n.voice)
		return
	var prev: String = G.phase
	G.say(n.shown_name(), Loc.t("faenas_hello").pick_random(), n.voice, func():
		G.ask(n, n.shown_name(), Loc.t("faenas_q"), [
			[Loc.t("faenas_opt_reparto"), func(): G.phase = prev; _start_reparto(n)],
			[Loc.t("faenas_opt_jornal"), func(): G.phase = prev; _start_jornal(n)],
			[Loc.t("faenas_opt_no"), func(): G.phase = prev],
		]))

func _begin(k: String, extra: Dictionary) -> void:
	G.side = {"id": "trabajo", "kind": k, "stage": "", "t": 0.0}
	G.side.merge(extra, true)
	_dwell = 0.0
	_out_t = 0.0
	G.hud.show_card(Loc.t("faena_title_" + k), "")
	Sfx.jingle([392, 523, 659, 784])
	show()

# ---------------- reparto: a load across town, by car ----------------
func _start_reparto(n) -> void:
	var from := _pickup_spot()
	var to := _house_spot(from, 250.0, 800.0)
	var extra := {"stage": "carga", "from": from}
	var vec = _reparto_vecino(from, 250.0, 800.0)
	if vec != null:                              # (for one of the neighbours: they wait where they are)
		to = vec.p
		hold(vec)
		extra["vecino"] = String(vec.id)
	extra["to"] = to
	extra["dist"] = from.distance_to(to)
	G.say(n.shown_name(), _with_street(Loc.t("faenas_reparto"), from), n.voice)
	_begin("reparto", extra)

func _pickup_spot() -> Vector2:
	var pp: Vector2 = G.player.p
	var keys: Array = ["coop", "kiosk", "kebab", "henry", "vip", "tanatorio"].filter(func(k): return G.places.has(k))
	keys.shuffle()
	for k in keys:
		var p: Vector2 = G.places[k]["p"]
		if p.distance_to(pp) > 120.0:
			return p
	return G.places[keys[0]]["p"] if not keys.is_empty() else pp + Vector2(150.0, 0.0)

## a pavement before a house front between `rmin` and `rmax` from `from`
func _house_spot(from: Vector2, rmin: float, rmax: float) -> Vector2:
	var cands: Array = []
	for hd in MapData.houses:
		var o := Vector2(hd["o"][0], hd["o"][1])
		var d := o.distance_to(from)
		if d > rmin and d < rmax and float(hd.get("len", 0.0)) > 5.0:
			cands.append(hd)
	if cands.is_empty():
		return _drivable_spot(from, rmin, rmax)
	for k in range(12):                          # (a house on a street a car can get to: not the pedestrian ones, the Travesía del Clavel's raised walk...)
		var hd: Dictionary = cands.pick_random()
		var o := Vector2(hd["o"][0], hd["o"][1])
		var u := Vector2(hd["u"][0], hd["u"][1]).normalized()
		var mid: Vector2 = o + u * float(hd["len"]) * 0.5
		var sg = MapData.nearest_road(mid).get("seg")
		if sg != null and MapData.drivable(sg):
			return G._pavement(mid)
	return _drivable_spot(from, rmin, rmax)

## a pavement by a street a car can drive along, between `rmin` and `rmax` from `from`
func _drivable_spot(from: Vector2, rmin: float, rmax: float) -> Vector2:
	for k in range(12):
		var node = MapData.random_node_near(from, rmin, rmax)
		if node == null:
			continue
		var sg = MapData.nearest_road(node).get("seg")
		if sg != null and MapData.drivable(sg):
			return G._pavement(node)
	return G._pavement(from + Vector2(rmin, 0.0))

# ---------------- jornal: a day in the fields ----------------
func _start_jornal(n) -> void:
	var f := _field()
	G.say(n.shown_name(), Loc.t("faenas_jornal"), n.voice)
	_begin("jornal", {"stage": "ir", "to": f[0], "poly": f[1], "got": 0})

## [its middle, its outline]: the vineyards and furrowed land outside town (MapData.areas k 2 and 4), the nearest
## big one
func _field() -> Array:
	var pp: Vector2 = G.player.p
	var best: Array = []
	var bd := 1e12
	for a in MapData.areas:
		if not (int(a["k"]) in [2, 4]):
			continue
		var pts: Array = a["p"]
		var poly := PackedVector2Array()
		for i in range(0, pts.size() - 1, 2):
			poly.append(Vector2(pts[i], pts[i + 1]))
		if poly.size() < 3:
			continue
		var c := Vector2.ZERO
		for q in poly:
			c += q
		c /= poly.size()
		if not Geometry2D.is_point_in_polygon(c, poly):
			continue
		var r := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			r = r.expand(q)
		if r.size.x < 40.0 or r.size.y < 40.0:
			continue
		var d := c.distance_to(pp)
		if d < bd:
			bd = d
			best = [c, poly]
	if best.is_empty():
		return [pp + Vector2(0.0, 400.0), PackedVector2Array()]
	return best

func _sow() -> void:
	var c: Vector2 = G.side["to"]
	var poly: PackedVector2Array = G.side["poly"]
	var made := 0
	var tries := 0
	while made < FIELD_N and tries < 600:
		tries += 1
		var q := c + Vector2(randf_range(-26.0, 26.0), randf_range(-26.0, 26.0))
		if not poly.is_empty() and not Geometry2D.is_point_in_polygon(q, poly):
			continue
		G.pickups.spawn("azafran", q, {"tag": "jornal_%d" % made, "label": "", "on_take": _picked})
		made += 1
	G.side["tot"] = made

func _picked() -> void:
	if active() and kind() == "jornal":
		G.side["got"] = int(G.side.get("got", 0)) + 1
		_timer(true)
		if int(G.side["got"]) >= int(G.side.get("tot", FIELD_N)):
			_jornal_end()

func _jornal_end() -> void:
	var got: int = int(G.side.get("got", 0))
	var all: bool = got >= int(G.side.get("tot", FIELD_N))
	for i in range(int(G.side.get("tot", FIELD_N))):
		G.pickups.remove_tag("jornal_%d" % i)
	var pay: int = got * FIELD_PAY + (FIELD_ALL if all else 0)
	if got <= 0:
		_fail("faena_fail_jornal")
		return
	_paid(pay, Loc.t("faena_done_jornal") % [got, int(G.side.get("tot", FIELD_N))])

# ---------------- Henry's orders ----------------
func henry_offer(n) -> void:
	order_offer(n, "pedido", "henry_pedido")

# Keep both delivery answers first, including the introductory KAE order.
func _ask_order(n, question: String, options: Array) -> void:
	if n.id=="javi" and G.javi.serving():
		options.append(G.meal_choice(n,G.phase))
	G.ask(n,n.shown_name(),question,options)

## An order to take to somebody you know: Henry's ("pedido", any day but Thursday) or Javi's roast chicken ("pollo",
## Tuesdays and Sundays: javi.gd). `lines` is the Loc prefix of what the one who gives it says.
func order_offer(n, k: String, lines_key: String) -> void:
	var who = _order_for(n) if hay_faena() else null
	if who == null:
		if k=="pollo" and G.javi.serving():
			G._food_offer(n)
			return
		G.say(n.shown_name(), Loc.t(lines_key + "_none"), n.voice)
		return
	var prev: String = G.phase
	var lines: Array = (Loc.t(lines_key) as Array).map(func(l): return String(l).replace("{quien}", who.shown_name()))
	G.say(n.shown_name(), lines, n.voice, func():
		_ask_order(n, Loc.t(lines_key + "_q") % who.shown_name(), [
			[Loc.t(lines_key + "_yes"), func():
				G.phase = prev
				var from: Vector2 = _door_of(n) if G.indoors else n.p      # (from a set apart: from its door in town)
				var dist: float = (who.p as Vector2).distance_to(from)
				var t0 := dist / 5.0 + 60.0
				_begin(k, {"stage": "recoger", "who": who.id, "dist": dist, "t": t0, "t0": t0})
				_spawn_order(n, k)],
			[Loc.t(lines_key + "_no"), func():
				G.phase = prev
				G.say(n.shown_name(), Loc.t(lines_key + "_later"), n.voice)],
		]))

## The order on the counter, to be picked up (the user, 21 Nov 2026: "no se activará el temporizador hasta que recojas
## el objeto 3D de la misión, que aparecerá cerca del NPC en cuestión pero no encima del jugador"): a roast ham at
## Henry's, a roast chicken at Javi's. Taken, the clock starts.
func _spawn_order(giver, k: String, label := "") -> void:
	if G.pickups == null:
		return
	var at: Vector2 = giver.p
	var inside: bool = G.indoors
	if inside and G.inside_of != null and G.inside_of.get("counter_front") != null:
		at = (G.inside_of.counter_front as Vector2).lerp(giver.p, 0.5)
	else:
		var to_you: Vector2 = (G.player.p - giver.p).normalized() if G.player.p.distance_to(giver.p) > 0.3 else Vector2(0, 1)
		at = giver.p + to_you.rotated(0.9) * 1.3
	G.pickups.spawn("pollo" if k == "pollo" else "jamon", at, {"tag": "orden", "indoors": inside, "label": Loc.t(label if label != "" else ("inv_n_pollo" if k == "pollo" else "inv_n_jamon")),
		"on_take": _order_taken})

func _order_taken() -> void:
	if not active() or not (kind() in ["pedido", "pollo"]):
		return
	G.side["stage"] = "pedido"
	if kind() == "pollo":                        # (Javi's: not a clock but the chicken's heat, going down)
		G.side["t0"] = pollo_secs(float(G.side.get("dist", 0.0)))
	G.side["t"] = float(G.side.get("t0", 60.0))
	G.hud.toast(Loc.t("t_order_go"), 3.5)
	show()

## Javi's chicken: from hot to stone cold in this many seconds, a third of them hot, a third lukewarm, a third cold
## (hot is as long as getting there straight takes, at a fair lick, and a little more)
const POLLO_HOT_SPEED := 9.0    # metres a second as the crow flies, while it is hot
const POLLO_HOT_EXTRA := 20.0   # seconds more, while it is hot
func pollo_secs(dist: float) -> float:
	return 3.0 * (dist / POLLO_HOT_SPEED + POLLO_HOT_EXTRA)

## how hot it is now: 1 just off the spit, 0 cold
func pollo_heat() -> float:
	if not active() or kind() != "pollo" or G.side["stage"] != "pedido":
		return 0.0
	return clampf(float(G.side["t"]) / maxf(1.0, float(G.side["t0"])), 0.0, 1.0)

## "caliente" (all the money), "templao" (half) or "frio" (a third)
func pollo_band() -> String:
	var h := pollo_heat()
	return "caliente" if h > 2.0 / 3.0 else ("templao" if h > 1.0 / 3.0 else "frio")

## where the one giving the order is, in town: their own spot, or the door of the set they are inside
func _door_of(n) -> Vector2:
	if G.get("inside_of") != null and G.inside_of.get("door_out") != null:
		return G.inside_of.door_out
	return n.p

## somebody you know, out in town, a fair way off
func _order_for(henry):
	var cands: Array = []
	var ids: Array = G.folk.ids().duplicate()
	if ids.size() < 3:                           # (early on you know hardly anybody: anyone in town, then)
		ids = G.named.keys()
	for id in ids:
		if id in ["henry", "goat", "faenas", "edmundo", "chino", "javi", "ezequiel", "frank", "angelus"] or not G.named.has(id):       # (...nor the two of the party hall: inside it, and only at night)
			continue
		var n = G.named[id]
		if not is_instance_valid(n) or n.away:      # (not "visible": far off, or with you inside a set, nobody is drawn)
			continue
		var p: Vector2 = n.p
		if p.x < MapData.xmin or p.x > MapData.xmax or p.y < MapData.zmin or p.y > MapData.zmax:
			continue                                 # (in a set apart: inside a shop)
		if p.distance_to(_door_of(henry) if G.indoors else henry.p) > 60.0:
			cands.append(n)
	var vec: Array = cands.filter(func(o): return pc_for(String(o.id)) > 0)
	if not vec.is_empty() and randf() < 0.5:     # (one of the neighbours without a mission, half the time: P.C.)
		return vec.pick_random()
	return cands.pick_random() if not cands.is_empty() else null

func _pedido_done(n) -> void:
	if String(G.side.get("who", "")) == MEDIO:
		_medio_done(n)
		return
	var frac: float = clampf(float(G.side.get("t", 0.0)) / maxf(1.0, float(G.side.get("t0", 1.0))), 0.0, 1.0)
	var pay: int = clampi(int(round((40.0 + float(G.side.get("dist", 0.0)) * 0.12) * (0.6 + 0.4 * frac) / 5.0)) * 5, 30, 150)
	var k: String = kind()
	var thanks := "pedido_gracias"
	var perfect: bool = frac >= 0.5
	if k == "pollo":                             # hot: all of it; lukewarm: half; cold: a third
		var band := pollo_band()
		var full: int = clampi(int(round((40.0 + float(G.side.get("dist", 0.0)) * 0.12) / 5.0)) * 5, 30, 150)
		pay = full if band == "caliente" else maxi(10, int(round(full / (2.0 if band == "templao" else 3.0) / 5.0)) * 5)
		thanks = "pollo_gracias" if band == "caliente" else "pollo_" + band
		perfect = band == "caliente"
	var vec := vecino(n)
	var pc: int = pc_vecino(String(n.id), perfect) if vec else 0
	G.folk.add(n.id, VECINO_TRUST if pc > 0 else 2)          # (+5 with the day's P.C.: not an afternoon of orders to 100)
	var line = vecino_line(n, "vecino_gracias", thanks) if vec and thanks != "pollo_templao" and thanks != "pollo_frio" \
		else Loc.speaker(Loc.t(thanks).pick_random(), n.voice.ends_with("_f"))
	G.say(n.shown_name(), line, n.voice)
	_paid(pay, Loc.t("faena_done_" + k) % n.shown_name(), pc)

# ---------------- every tick ----------------
func tick(dt: float, pp: Vector2) -> void:
	_vuelta_tick(dt)
	_medio_tick(dt)
	if not active():
		_timer(false)
		return
	var c = G.in_car
	var stopped: bool = c != null and c.vel.length() < STOP_SPEED
	match kind():
		"reparto":
			if G.side["stage"] == "carga":
				if _stay(c != null and stopped and pp.distance_to(G.side["from"]) < 8.0, dt):
					var t0: float = float(G.side["dist"]) / 8.0 + 40.0
					G.side["stage"] = "entrega"
					G.side["t"] = t0
					G.side["t0"] = t0
					G.side["hp0"] = float(c.hp)
					G.hud.toast(Loc.t("t_reparto_loaded"), 4.0)
					Sfx.beep(523.0, 0.08, 2, -14.0)
					show()
				elif c == null and pp.distance_to(G.side["from"]) < 8.0:
					_onfoot()
			else:
				G.side["t"] = float(G.side["t"]) - dt
				_timer(true)
				if _stay(c != null and stopped and pp.distance_to(G.side["to"]) < 8.0, dt):
					var frac: float = clampf(float(G.side["t"]) / float(G.side["t0"]), 0.0, 1.0)
					var whole: float = clampf(float(c.hp) / maxf(1.0, float(G.side.get("hp0", c.hp))), 0.0, 1.0)
					var pay: int = clampi(int(round((100.0 + float(G.side["dist"]) * 0.15) * (0.55 + 0.45 * frac) * (0.5 + 0.5 * whole) / 10.0)) * 10, 60, 300)      # (100–600 until 8 Dec 2026)
					var pc := 0
					var who = G.named.get(String(G.side.get("vecino", "")))
					if vecino(who):                  # (one of the neighbours: their thanks over their head, and P.C.)
						pc = pc_vecino(String(who.id), frac >= 0.5)
						G.folk.add(who.id, VECINO_TRUST if pc > 0 else 2)
						who.bark(flat(vecino_line(who, "vecino_gracias", "pedido_gracias")), 4.0)
						let_go(who)
					_paid(pay, Loc.t("faena_done_reparto") if who == null else Loc.t("faena_done_vecino") % who.shown_name(), pc)
				elif c == null and pp.distance_to(G.side["to"]) < 8.0:
					_onfoot()
				elif float(G.side["t"]) <= 0.0:
					_fail("faena_fail_reparto")
		"kokas":                         # Koke el Kokas's taxi (koke.gd)
			G.koke.run_tick(dt, pp)
		"cartas","paquetes":
			G.archivo.post.tick(dt)
		"xandro":                        # Xandro's street races (xandro.gd)
			G.xandro.run_tick(dt, pp)
		"jornal":
			if G.side["stage"] == "ir":
				if pp.distance_to(G.side["to"]) < 28.0:
					G.side["stage"] = "coger"
					G.side["t"] = FIELD_TIME
					G.side["t0"] = FIELD_TIME
					_sow()
					_timer(true)
					G.hud.toast(Loc.t("t_jornal_go") % [int(G.side["tot"]), int(FIELD_TIME)], 5.0)
					show()
			else:
				G.side["t"] = float(G.side["t"]) - dt
				_timer(true)
				if float(G.side["t"]) <= 0.0:
					_jornal_end()
		"pedido", "pollo":
			if G.side["stage"] in ["recoger", "pagando"]:     # (the clock starts once you have picked it up; "pagando": the half chicken's customer thinking it over)
				return
			G.side["t"] = float(G.side["t"]) - dt
			if kind() == "pollo":
				G.side["t"] = maxf(0.0, float(G.side["t"]))      # (cold stays cold: still taken, for a third)
			_timer(true)
			var who = _who()
			if who != null and c == null and _stay(pp.distance_to(who.p) < 2.6, dt):
				_pedido_done(who)
			elif float(G.side["t"]) <= 0.0 and kind() != "pollo":
				_fail("faena_fail_" + kind())
			else:
				_beat_t -= dt
				if _beat_t <= 0.0 and who != null:
					_beat_t = 0.5
					G.set_target(who.p, false)          # (they walk about: the arrow follows them)

func _stay(inside: bool, dt: float) -> bool:
	_dwell = _dwell + dt if inside else 0.0
	if _dwell >= 1.2:
		_dwell = 0.0
		return true
	return false

var _onfoot_t := -10.0
func _onfoot() -> void:
	if Time.get_ticks_msec() / 1000.0 - _onfoot_t > 6.0:
		_onfoot_t = Time.get_ticks_msec() / 1000.0
		G.hud.toast_warning(Loc.t("t_faena_car"), 3.0)

# ---------------- the end of a job ----------------
func _earn(k: String, pay: int) -> void:
	var d: Dictionary = G.stats.get("trabajos", {})
	d[k] = int(d.get(k, 0)) + pay
	G.stats["trabajos"] = d
	G.money += pay
	G._refresh_counts()

func _paid(pay: int, what: String, pc := 0) -> void:
	var n_hoy := hechos_hoy()
	var mitad := n_hoy >= DIA_LLENO
	if mitad:                                    # (past the day's first jobs: half)
		pay = maxi(5, int(round(pay * 0.5 / 5.0)) * 5)
	G.stats["curros_dia"] = [int(G.day_n), n_hoy + 1]
	_earn(kind(), pay)
	if kind() == "pollo":
		G.chismes.mission_over("javi")
	G.diario.publish("javi" if kind() == "pollo" else "trabajos")
	G.side = null
	_timer(false)
	G.set_target(null, false)
	G.hud.toast(Loc.t("t_faena_paid") % [what, _eur(pay)] + (Loc.t("t_faena_pc") % pc if pc > 0 else "") + (Loc.t("t_faena_mitad") if mitad else ""), 5.0)
	Sfx.jingle([523, 659, 784, 1047], 0.12)
	G._show_step()

func _fail(key: String) -> void:
	_free_vecino()
	_medio_free()
	if G.pickups != null:
		G.pickups.remove_tag("orden")
	G.side = null
	_timer(false)
	G.set_target(null, false)
	G.hud.toast(Loc.t(key), 5.0)
	Sfx.beep(196.0, 0.5, 3, -10.0, -80.0)
	G._show_step()

## a main mission begins: the job is dropped
func abort() -> void:
	if not active():
		return
	if kind() in ["cartas","paquetes"]:
		G.archivo.post.clear()
	if kind() == "kokas":
		G.koke.run_over()
		return
	if kind() == "xandro":
		G.xandro.abort()
		return
	if kind() == "jornal":
		for i in range(int(G.side.get("tot", FIELD_N))):
			G.pickups.remove_tag("jornal_%d" % i)
	_free_vecino()
	_medio_free()
	G.pickups.remove_tag("orden")
	G.side = null
	_timer(false)
	G.hud.toast(Loc.t("t_faena_dropped"), 4.0)

## what the job wants of you right now: objective and GPS
func show() -> void:
	if not active():
		return
	var st: String = G.side["stage"]
	match kind():
		"reparto":
			if st == "carga":
				G.hud.set_objective(G._tag(), Loc.t("obj_reparto_carga"))
				G.set_target(G.side["from"], true)
			else:
				var who = G.named.get(String(G.side.get("vecino", "")))
				if who != null:                      # (for one of the neighbours)
					G.hud.set_objective(G._tag(), _with_street([Loc.t("obj_reparto_vecino") % who.shown_name()], G.side["to"])[0] + pc_tag(String(who.id)))
				else:
					G.hud.set_objective(G._tag(), _with_street([Loc.t("obj_reparto_entrega")], G.side["to"])[0])
				G.set_target(G.side["to"], true)
		"kokas":
			G.koke.run_show()
		"cartas","paquetes":
			G.archivo.post.show()
		"xandro":
			G.xandro.run_show()
		"jornal":
			if st == "ir":
				G.hud.set_objective(G._tag(), Loc.t("obj_jornal_ir"))
				G.set_target(G.side["to"], true)
			else:
				G.hud.set_objective(G._tag(), Loc.t("obj_jornal_coger") % int(G.side.get("tot", FIELD_N)))
				G.set_target(null, false)
		"pedido", "pollo":
			var who = _who()
			if st == "recoger":
				G.hud.set_objective(G._tag(), Loc.t("obj_recoger_" + kind()))
				var it = _order_item()
				G.set_target(it["p"] if it != null else null, false)
				return
			if String(G.side.get("who", "")) == MEDIO:
				G.hud.set_objective(G._tag(), Loc.t("obj_medio"))
			else:
				G.hud.set_objective(G._tag(), Loc.t("obj_" + kind()) % G.entradas.name_where(who) + (pc_tag(String(who.id)) if who != null else ""))      # (and in which shop: entradas.gd; P.C. for one of the neighbours)
			G.set_target(who.p if who != null else null, false)

# ---------------- Javi's first order: half a chicken to the door of the Sala Cavernas KAE ----------------
## The user, 6 Dec 2026: Javi's first order introduces him (who he is, what he does) and sends you with «medio pollo» to
## the door of the Sala KAE: he thinks they rang the wrong number, but work is work (in the town's slang half a chicken
## is something else; the joke is that the one who rang is so drunk he really did order half a roast chicken). The
## customer is surprised, it was not what he expected, two bubbles of dots, «¿Sabes qué? Que tengo bastante hambre, así
## que me vale», and he pays all the same. Once done (stats.javi_medio), Javi's orders are the usual ones.
const MEDIO := "kae"            # (G.side.who for it: the drunk is not one of G.named but `client`)
const MEDIO_SPOT := Vector2(29.1, 2.6)      # (cuevas.P: by the hall's doors, out of them; fiesta.gd's smokers stand there at night)
var client = null               # the drunk at the door (npc.gd), while the order is on and until you are far off
var _medio_h := 0.0
var _medio_t := 0.0

func medio_due() -> bool:
	return not G.stats.has("javi_medio") and G.get("world") != null and G.world.get("cuevas") != null

## who an order is for: somebody you know (G.named), or the drunk at the KAE's door
func _who():
	if not active():
		return null
	var id := String(G.side.get("who", ""))
	if id == MEDIO:
		return client if client != null and is_instance_valid(client) else null
	return G.named.get(id)

func medio_offer(n) -> void:
	var sala = G.world.cuevas
	var at: Vector2 = sala.P(MEDIO_SPOT.x, MEDIO_SPOT.y)
	var out: Vector2 = sala.P(MEDIO_SPOT.x, MEDIO_SPOT.y + 1.0) - at
	var prev: String = G.phase
	G.say(n.shown_name(), Loc.t("javi_medio"), n.voice, func():
		_ask_order(n, Loc.t("javi_medio_q"), [
			[Loc.t("javi_pollo_yes"), func():
				G.phase = prev
				var from: Vector2 = _door_of(n) if G.indoors else n.p      # (from a set apart: from its door in town)
				var dist: float = at.distance_to(from)
				var t0 := dist / 5.0 + 60.0
				_medio_client(at, atan2(out.x, out.y))
				_begin("pollo", {"stage": "recoger", "who": MEDIO, "dist": dist, "t": t0, "t0": t0})
				_spawn_order(n, "pollo", "inv_n_medio")],
			[Loc.t("javi_pollo_no"), func():
				G.phase = prev
				G.say(n.shown_name(), Loc.t("javi_medio_later"), n.voice)],
		]))

func _medio_client(at: Vector2, h: float) -> void:
	_medio_free()
	var look: Dictionary = G._neighbour_look("adult_m")
	look.erase("carro")                          # (nobody brings the shopping trolley to the hall's door)
	look.erase("mandil")
	look["toquilla"] = -1
	var n = G._make_npc("", look, "adult_m", at)
	n.name_key = "n_kae_borracho"
	n.display_name = MEDIO                       # (not a number: not one of the neighbours' made-up names, game.gd generic_name)
	n.lines_key = "kae_borracho"
	n.line_i = randi() % 8
	n.still = true
	n.home = at
	n.h = h
	n.sync()
	client = n
	_medio_h = h
	_medio_t = 0.0

func _medio_free() -> void:
	if client != null and is_instance_valid(client):
		G.npcs.erase(client)
		client.queue_free()
	client = null

## he sways on his feet; once the order is over he stays to eat it, until you are far off
func _medio_tick(dt: float) -> void:
	if client == null:
		return
	if not is_instance_valid(client):
		client = null
		return
	var mine: bool = active() and String(G.side.get("who", "")) == MEDIO
	if not mine and G.player.p.distance_to(client.p) > 70.0:
		_medio_free()
		return
	if client.state != "idle" or G.talk_npc == client or (G.dlg != null and G.dlg.get("from") == client):
		return
	_medio_t += dt
	client.h = _medio_h + sin(_medio_t * 0.9) * 0.35
	client.inner.rotation.z = sin(_medio_t * 1.3) * 0.08
	client.sync()

func _medio_done(n) -> void:
	var pay: int = clampi(int(round((40.0 + float(G.side.get("dist", 0.0)) * 0.12) / 5.0)) * 5, 30, 150)      # (all of it, hot or cold: he pays all the same)
	G.side["stage"] = "pagando"
	_timer(false)
	G.set_target(null, false)
	G.stats["javi_medio"] = int(G.day_n)
	G.say(n.shown_name(), Loc.speaker(Loc.t("kae_medio"), false), n.voice, func():
		if active() and String(G.side.get("who", "")) == MEDIO:
			_paid(pay, Loc.t("faena_done_medio")))

func _order_item():
	for it in G.pickups.items:
		if String(it.get("tag", "")) == "orden":
			return it
	return null

func _timer(on: bool) -> void:
	if not on:
		if active() and (kind() in ["kokas","paquetes"] or kind() in ["reparto", "jornal", "pedido", "pollo"] and G.side["stage"] in ["entrega", "coger", "pedido"]):
			return
		G.hud.meter_slot.hide()
		if G.hud.timer_slot.visible and not _timer_owner_other():
			G.hud.timer_slot.visible = false
		return
	if kind() == "pollo":                        # the chicken's heat, not a clock
		if G.hud.timer_slot.visible and not _timer_owner_other():
			G.hud.timer_slot.visible = false
		G.hud.set_chicken(pollo_band(), pollo_heat())
		return
	var t: float = maxf(0.0, float(G.side["t"]))
	if kind() == "jornal":
		G.hud.timer_slot.countdown(int(t), t < 20.0, G.hud.Indicator.Kind.SAFFRON, int(G.side["got"]), int(G.side.get("tot", FIELD_N)))
	else:
		G.hud.timer_slot.countdown(int(t), t < 20.0)

## A delivery, the riot and the tailing mission manage their own clocks.
func _timer_owner_other() -> bool:
	return (G.in_mission() and G.steps[G.si].get("type", "") == "deliver") \
		or G.motin.busy() or (G.sabotaje != null and G.sabotaje.active())

## lines with {calle} put in: the street nearest `p`
func _with_street(lines: Array, p: Vector2) -> Array:
	var r: Dictionary = MapData.nearest_road(p)
	var street: String = String(r["seg"].road.get("n", ""))
	if street == "":
		street = Loc.t("chiki_somewhere")
	return lines.map(func(l): return String(l).replace("{calle}", street))

static func _eur(v: int) -> String:
	var s := str(absi(v))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if v < 0 else "") + s + out + " €"
