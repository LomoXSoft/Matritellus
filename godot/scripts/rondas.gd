extends RefCounted
## The rounds of the neighbours with a name of their own: when a unique NPC has no mission for you and is not working,
## they appear at leisure spots around town matching their personality (food places, bars, pubs, arcade/Recress, medical
## centre, churches, square, parks).
##
##   Missions first: whoever has one for you, or is wanted by the step under way, or goes with you, or is on duty, is
##   put back at their usual spot (and stays there). Nobody is moved where you can see them go or come.

const ROUNDS := {
	"paca": "old",
	"josefa": "old_social",
	"maruja": "adult",
	"alberto": "young_arcade",
	"chiki": "young_night",
	"kevin": "kid",
	"eusebio": "adult_bar",
	"ramirez": "officer_off",
	"anselmo": "priest",
	"genaro": "old_miller",
	"venancio": "undertaker",
	"alcalde": "mayor",
	"alcaldesa": "virginia",
}
## In the Modo Golismeo, also those whose only post is a mission's (the user, 29 Nov 2026: unique NPCs without a
## fixed job walk about there): El de las faenas
const GOLISMEO := {"faenas": "adult"}
## Walking, not standing (the user, 29 Nov 2026: "Todos los NPCs únicos ... que no estén en una posición concreta
## (Misión, evento, ...) están dando vueltas por ahí no?"; paseos.gd): at these places they walk the streets round
## them; at a bar, a pub, the kebabs, the arcade or the cemetery they stay put, being there for it. By day (paseos.gd
## WALK_FROM..WALK_TO) their "home" hours are a walk about their own street instead ("barrio"); the Teniente's is a
## round of the streets about the town hall. The kid keeps to the park, or home.
const STROLL := {"cristo": 60.0, "santa_ana": 40.0, "square": 70.0, "church": 70.0, "park": 60.0, "salud": 60.0}
const BARRIO_R := 110.0
const PATROL := {"ramirez": 220.0}
## who walks about their street in their "home" hours: those with no work to be at (the others' "home" is their post:
## the mayor's office, the church, the mill, the tanatorio...)
## the night (the user, 30 Nov 2026: "Que salgan también de noche y madrugada, que nadie «se vaya a dormir» salvo los
## niños"): from NIGHT_FROM to NIGHT_TO everybody's "home" hours are a walk about their street, the workers' too
const NIGHT_FROM := 22.0
const NIGHT_TO := 8.0
const BARRIO := ["alcaldesa", "paca", "josefa", "maruja", "alberto", "chiki", "ramirez", "faenas"]
const WALK_NEAR := 120.0                  # nearer you than this, someone off somewhere walks there instead of being put there unseen
const AFTER_PROTEST := ["alberto", "chiki"]      # (at the bridge until their demonstration is over)
const EVERY := 3.0              # seconds between looks
const STAY := [150.0, 300.0]    # seconds at one place before trying another
## what each personality does at each hour: [from, to, where]
const PLAN := {
	"old": [[8.0, 13.0, "church"], [13.0, 17.0, "home"], [17.0, 21.0, "out_old"], [21.0, 32.0, "home"]],
	"old_social": [[8.0, 12.0, "salud_or_church"], [12.0, 15.0, "comida"], [15.0, 17.5, "home"], [17.5, 21.0, "square_or_bar"], [21.0, 32.0, "home"]],
	"adult": [[10.0, 13.0, "square"], [13.0, 16.0, "bar"], [16.0, 19.0, "home"], [19.0, 23.5, "pub_or_bar"], [23.5, 34.0, "home"]],
	"adult_bar": [[9.0, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.5, "home"], [19.5, 24.5, "pub_or_bar"], [24.5, 33.0, "home"]],
	"young_arcade": [[10.0, 13.5, "square"], [13.5, 16.0, "comida"], [16.0, 21.0, "recreativos_or_bar"], [21.0, 25.5, "pub_or_rec"], [25.5, 34.0, "home"]],
	"young_night": [[11.0, 14.0, "square"], [14.0, 16.5, "comida"], [16.5, 20.0, "recreativos_or_bar"], [20.0, 26.0, "pub"], [26.0, 35.0, "home"]],
	"officer_off": [[8.0, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.0, "salud"], [19.0, 23.0, "bar"], [23.0, 32.0, "home"]],
	"priest": [[7.0, 13.0, "home"], [13.0, 15.5, "comida"], [15.5, 18.0, "salud"], [18.0, 20.5, "square"], [20.5, 31.0, "home"]],
	"old_miller": [[7.0, 14.0, "home"], [14.0, 16.5, "bar"], [16.5, 19.0, "salud_or_church"], [19.0, 21.5, "square"], [21.5, 31.0, "home"]],
	"undertaker": [[8.0, 14.0, "home"]],
	"mayor": [[8.5, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.0, "home"], [19.0, 22.5, "bar"], [22.5, 32.5, "home"]],
	"kid": [[0.0, 24.0, "park"]],
}

# Pair places within walking distance. The cemetery alone is a 3.4 km round trip.
const VEN_SALIDAS := [["salud", "square"], ["comida", "cristo"], ["church", "pub"], ["cementerio"]]
const VEN_PACE := 1.95

## how likely, in each two hours of the day from 9 to 20, that somebody with nothing to do for you is at the cemetery
## instead (the user, 25 Nov 2026: "También hay probabilidades de que aparezca un NPC único aquí si no está
## trabajando/de misión. Igual que si fuese un bar o un restaurante"): the old ones and the priest more
const CEMENTERIO := {"old": 0.2, "old_social": 0.2, "priest": 0.2, "old_miller": 0.15, "mayor": 0.08}
const CEMENTERIO_ANY := 0.06
const CEMENTERIO_HOURS := [9.0, 20.0]

var G
var zones := {}                 # "church", "square", "comida", "bar", "pub", "recreativos", "salud", "park" -> [points on the pavement]
var base := {}                  # id -> [where they usually are, still there?]
var _at := {}                   # id -> {kind of place, point, until}
var _t := 0.0

func setup(game) -> void:
	G = game
	base.clear()
	for id in ROUNDS:
		var n = G.named.get(id)
		if n != null:
			base[id] = [n.home, n.still]
	var w = G.world
	var kerb := func(p) -> Array: return [G._pavement(p)] if p is Vector2 and p != Vector2.ZERO else []
	var of := func(place) -> Vector2: return Vector2(place.global_position.x, place.global_position.z) if place != null else Vector2.ZERO
	zones["church"] = []
	for p in [MapData.poi("Divino Salvador"), of.call(w.caridad if w != null else null), of.call(w.santaana if w != null else null), of.call(w.sebastian if w != null else null)]:
		zones["church"] += kerb.call(p)
	zones["square"] = kerb.call(MapData.poi("Plaza del Ayuntamiento"))
	if w!=null and w.plaza!=null:
		zones["caballete"] = [w.plaza.spot(4.5,12.5),w.plaza.spot(-6.0,10.5),w.plaza.spot(9.5,9.5)]
	zones["comida"] = []
	for p in [G.places["henry"]["p"] if G.places.has("henry") else null, G.places["kebab"]["p"] if G.places.has("kebab") else null,
			of.call(w.teledurum if w != null else null), of.call(w.kebabdeluxe if w != null else null)]:
		zones["comida"] += kerb.call(p)
	zones["bar"] = []
	for p in [of.call(w.toti if w != null else null)]:
		zones["bar"] += kerb.call(p)
	if G.props != null and G.props.get("terrazas") != null:
		for tz in G.props.terrazas:
			if tz is Dictionary and tz.has("p"):
				zones["bar"] += kerb.call(tz["p"])
			elif tz is Vector2:
				zones["bar"] += kerb.call(tz)
	zones["bar"] += zones["comida"]
	zones["bar"] += zones["square"]               # (the square's bar, with its awnings)
	zones["pub"] = []
	for p in [of.call(w.toti if w != null else null), MapData.poi("Recinto Ferial")]:
		zones["pub"] += kerb.call(p)
	zones["pub"] += zones["bar"]
	zones["recreativos"] = []
	if G.recress != null and G.recress.sala != null:
		zones["recreativos"] += kerb.call(G.recress.sala.out_spawn)
	zones["salud"] = []
	if w != null and w.get("salud") != null and w.salud != null:
		if w.salud.get("door") != null:
			zones["salud"] += kerb.call(w.salud.door)
		elif w.salud.get("casualty") != null:
			zones["salud"] += kerb.call(w.salud.casualty)
		else:
			zones["salud"] += kerb.call(of.call(w.salud))
	if zones["salud"].is_empty():
		zones["salud"] = zones["square"].duplicate()
	zones["cementerio"] = G.luto.spots() if G.get("luto") != null else []      # (in the aisles by the graves: luto.gd)
	zones["park"] = []
	if w != null and w.plaza != null:
		zones["park"].append(G._pavement(w.plaza.spot(w.plaza.PLAY.x, w.plaza.PLAY.y) + Vector2(w.plaza.PLAY_R + 2.0, 0.0)))
	for p in [of.call(w.caridad if w != null else null), MapData.poi("Recinto Ferial"), of.call(w.sebastian if w != null else null)]:
		zones["park"] += kerb.call(p)

## does a mission or job want them where they usually are?
func wanted(n) -> bool:
	var id: String = n.id
	if id in ["rufino","gumersindo"] and G.palmos!=null and G.palmos.active(): return true
	if G.dlg != null and G.dlg.get("from") == n:
		return true
	if bool(G.chavisca):                          # (the Modo Golismeo: no missions, nobody held at a mission's spot)
		return n.away or n.state == "fly" or n.state == "down" or n.state == "busy"
	# Virginia and Ángelus can offer errands at their usual stops.
	if G.marcas != null and n in G.marcas._list and id not in ["alcaldesa","angelus","venancio"]:
		return true
	if G.phase == "play" and G.si >= 0 and G.si < G.steps.size():
		var s: Dictionary = G.steps[G.si]
		if String(s.get("npc", "")) == id or String(s.get("passenger", "")) == id or String(s.get("who", "")) == id:
			return true
		if String(s.get("type", "")) == "goto" and G.si + 1 < G.steps.size():      # (on your way to them: home before you get there)
			var nx: Dictionary = G.steps[G.si + 1]
			if String(nx.get("type", "")) != "call" and (String(nx.get("npc", "")) == id or String(nx.get("who", "")) == id):
				return true
	if G.side != null and String(G.side.get("who", "")) == id:
		return true
	if id in AFTER_PROTEST and not G._protest_over:
		return true
	if id == "chiki" and G.pintadas != null and not G.pintadas.unlocked():      # (on the bridge until she has shown you the walls: she went off when the works began and popped back on the bridge; the user, 5 Dec 2026)
		return true
	if id == "josefa" and not G.negocio("informatica"):
		return true
	if id == "alcalde":
		if G.recress != null and (G.recress.cine or G.recress.active() or G.recress.stage() == "dinero"):
			return true
		if G.ajedrez != null and (G.ajedrez.active or G.ajedrez._scene):
			return true
	if id == "alberto" and G.recress != null and (G.recress.cine or G.recress.active()):
		return true
	return n.away or n.state == "fly" or n.state == "down" or n.state == "busy"

## is this one at the cemetery in these two hours? (the same answer all through them, so they stay there a while)
func _meeting_juani(id: String) -> bool:
	return id == "paca" and G.weekday == 2 and G.clock >= 17.0 and G.clock < 21.0 and G.juani != null and G.juani.free_time()

func cementerio(id: String) -> bool:
	if _meeting_juani(id):
		return false
	var kind: String = ROUNDS.get(id, "")
	if kind in ["kid", "virginia", ""] or (zones.get("cementerio", []) as Array).is_empty():
		return false
	if kind == "undertaker":
		return where(kind, id) == "cementerio"
	if float(G.clock) < CEMENTERIO_HOURS[0] or float(G.clock) >= CEMENTERIO_HOURS[1]:
		return false
	var slot: int = int(G.day_n) * 12 + int(float(G.clock) / 2.0)
	return float(posmod(hash([id, slot, "cementerio"]), 1000)) / 1000.0 < float(CEMENTERIO.get(kind, CEMENTERIO_ANY))

func _recress_open() -> bool:
	return G.recress != null and G.recress.done() and G.recress.open_hours(G.clock) and not (zones.get("recreativos", []) as Array).is_empty()

# The market and Sunday congregation take over the morning walk via _event_calls.
const VICKY_WEEK := [
	[[8.5,13.0,"ayuntamiento"], [13.0,16.0,"cafe_vicky"]],
	[[14.0,21.0,"cristo"]],
	[[9.5,14.0,"maribel"], [16.5,19.0,"ayuntamiento"]],
	[[8.0,14.0,"salud"], [16.0,20.5,"santa_ana"]],
	[[8.5,14.0,"ayuntamiento"], [19.0,22.5,"con_fede"]],
	[[10.0,13.5,"kroketa"], [16.5,21.0,"cristo"]],
	[[14.0,18.0,"aperitivo"]],
]

func _slot(kind: String) -> Array:
	var h: float = G.clock
	if kind == "undertaker" and (h >= 14.0 or h < 8.0):
		var day := int(G.day_n) - int(h < 8.0)
		var count := VEN_SALIDAS.size() - int(zones.get("cementerio", []).is_empty())
		var outing: Array = VEN_SALIDAS[posmod(day, count)]
		if outing.size() == 1:
			return [14.0, 32.0, outing[0]]
		return [14.0, 21.0, outing[0]] if h >= 14.0 and h < 21.0 else [21.0, 32.0, outing[1]]
	if kind == "virginia":
		for visit in VICKY_WEEK[G.weekday]:
			if h < visit[0]:
				return [0.0,visit[0],"square"]
			if h < visit[1]:
				return visit
		if h >= 22.5 and posmod(G.day_n, 3) == 1 and _recress_open():
			return [22.5,24.0,"recreativos"]
		return [0.0,24.0,"square"]
	for row in PLAN[kind]:
		if (h >= row[0] and h < row[1]) or (h + 24 >= row[0] and h + 24 < row[1]):
			return row
	return [0.0, 24.0, "home"]

func where(kind: String, id := "") -> String:
	if _meeting_juani(id):
		return "square"
	if kind == "kid":
		return "park" if G.ninos != null and G.ninos.street_time() and G.clock >= 9.0 and G.clock < 21.5 else "home"
	var row := _slot(kind)
	var day := int(G.day_n) - int(G.clock < row[0])
	# A choice belongs to the whole window, including the part past midnight.
	var r := posmod(hash([id, day, row[0]]), 1000) / 1000.0
	match row[2]:
		"out_old":
			return "square" if r < 0.4 else ("church" if r < 0.75 else "salud")
		"salud_or_church":
			return "salud" if r < 0.45 else "church"
		"square_or_bar":
			return "square" if r < 0.5 else "bar"
		"pub_or_bar":
			return "pub" if r < 0.5 else "bar"
		"recreativos_or_bar":
			return "recreativos" if _recress_open() and r < 0.6 else "bar"
		"pub_or_rec":
			return "recreativos" if _recress_open() and r < 0.5 else "pub"
	return row[2]

func at_centre(n) -> bool:
	return _at.get(n.id, {}).get("kind") == "centro_dia"

# One draw per visit. Neighbours outside ROUNDS have their own controllers:
# borrow them only during leisure time and restore their walk afterwards.
var _visitor := ""
var _previous := ""
var _visit_day := -1
var _resume := {}

func _talking(n) -> bool:
	return (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n)

func leave_centre(n) -> void:
	if at_centre(n):
		_at.erase(n.id)

func _centre_free(n) -> bool:
	if is_instance_valid(n) and (n.id in ["saturnino","tiburcia"] or n.id in G.paseos.noria.people):
		return false # Regulars already have their own daily rounds.
	if is_instance_valid(n) and n.has_meta("pool_guest"):
		return false
	if not is_instance_valid(n) or n.voice not in ["old_f", "old_m"] or n.state not in ["idle", "walk"]:
		return false
	var id: String = n.id
	if wanted(n) or _talking(n) or n == G.target_npc or G.paseos.corrillo_with(n):
		return false
	if G.eventos != null and (G.eventos.calls(id) or G.eventos.guest_at(id) or G.eventos.keeper_at(id)):
		return false
	if G.motin != null and G.motin.has(n):
		return false
	if ROUNDS.has(id):
		return not _meeting_juani(id) and not cementerio(id) and not G.paseos.horarios.walking(n)
	if G.paseos.out(n):
		if id in G.cartas.CLERKS:
			var co = G.world.correos
			if id == G.cartas.on_duty(G.clock, co != null and co.open_at(G.weekday, G.clock)):
				return false
		if id == "felipe" and G.perchos.is_open():
			return false
		return id in G.paseos.out_ids() and not G.paseos._wanted(n)
	match id:
		"vasile":
			return not G.vasile.event_busy()
		"pili":
			return G.pili.met() and G.pili.done()
		"tomasa":
			return not G.tomasa._hold and (G.tomasa.done() or G.chavisca)
		"arturito", "cuartos":
			return false # Their own schedules already cover the day centre.
		"diurno", "nocturno", "felipe":
			return false  # only on their off-duty walk, handled above
	return true

func _centre_pick() -> String:
	var c = G.world.centro_dia
	var open: bool = G.paseos.on and c != null and G.clock >= 17.5 and G.clock < 20.0 and c.open_at(G.weekday, G.clock)
	var n = G.named.get(_visitor)
	if is_instance_valid(n) and (_talking(n) or G.paseos.corrillo_with(n)):
		return _visitor
	if open and _visit_day == G.day_n and _centre_free(n):
		return _visitor
	if not _visitor.is_empty():
		_previous = _visitor
		_visitor = ""
	if not _resume.is_empty() and not _return_guest():
		return ""
	if not open:
		return ""
	var pool: Array = []
	for id in G.named:
		if _centre_free(G.named[id]):
			pool.append(id)
	if pool.size() > 1:
		pool.erase(_previous)
	if not pool.is_empty():
		_visitor = pool.pick_random()
		_visit_day = G.day_n
	return _visitor

func _borrow_guest(n) -> void:
	if _talking(n):
		return
	if _resume.is_empty():
		G.paseos.untether(n)
		_resume = {"id": n.id, "p": n.p, "home": n.home, "still": n.still, "speed": n.wspeed,
			"beat": n.beat, "walker": n.walker, "out": G.paseos.out(n)}
	_centre_walk(n)
	# If an event takes Dolores directly from here it must inherit her street.
	if n.id in ["dolores", "vasile"]:
		n.beat = _resume.beat

func _return_guest(force := false) -> bool:
	var id: String = _resume.id
	var n = G.named.get(id)
	# Their owner may already have taken them to work or to an event.
	if is_instance_valid(n) and at_centre(n) and not n.away and _resume.out == G.paseos.out(n) \
			and not (G.eventos != null and (G.eventos.guest_at(id) or G.eventos.keeper_at(id))):
		if not force and (_talking(n) or n.state in ["down", "fly"]):
			return false
		if n.state in ["idle", "walk"]:
			if not _move(n, _resume.p, _resume.still, force):
				return false
			G.paseos.settle(n)
			n.home = _resume.home
			n.walker = _resume.walker
			n.beat = _resume.beat
			n.wspeed = _resume.speed
	_at.erase(id)
	_resume.clear()
	return true

func _centre_walk(n) -> void:
	var c = G.world.centro_dia
	var first: Vector2 = c.WALK[-2]
	var last: Vector2 = c.WALK[-1]
	if at_centre(n) and G.petanca!=null and G.petanca.watching(n):
		var approach: Vector2 = G.petanca.Lane.spot(-2.61,6)
		if n.p.distance_to(approach)<0.6:
			n.walker = false
			n.still = true
			n.state = "idle"
			n.h = atan2(G.petanca.Lane.RIGHT.x,G.petanca.Lane.RIGHT.y)
			return
		if not n.wpts.is_empty() and n.wpts.back()==approach:
			return
		if n.p.distance_to(first)<2.5:
			n.wpts = [G.petanca.Lane.spot(-5,2.7),G.petanca.Lane.spot(-2.61,3.8),approach]
			n.wi = 0
			n.walker = true
			return
	if at_centre(n) and n.walker and not n.wpts.is_empty() and n.wpts.back() in [first, last]:
		# Add the return leg before the normal walker runs out of points
		# and picks a random street. Drop the already walked approach.
		if n.wi == n.wpts.size() - 1:
			var goal: Vector2 = n.wpts.back()
			n.wpts = [goal, last if goal == first else first]
			n.wi = 0
		return
	G.paseos.untether(n)
	var via: Array = c.walk_from(n.p, true)
	if not via.is_empty():
		G.paseos.settle(n)
		n.wpts = via
		if via.size() == 1:
			n.wpts.append(first)
	elif n.p.distance_to(first) <= 25.0 or n.p.distance_to(G.player.p) < WALK_NEAR or G.sees(n.p):
		G.paseos.walk_to(n, c.WALK[0])
		n.wpts.append_array(c.WALK.slice(1))
	else:
		if not _move(n, first, false):
			return
		G.paseos.settle(n)
		n.wpts = [first, last]
	n.walker = true
	n.still = false
	n.wspeed = G.paseos.PACE.old
	n.wtries = 0
	_at[n.id] = {"kind": "centro_dia", "p": first, "until": INF}

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	if G.phase == "play" or G.phase == "free":
		sync()

func sync() -> void:
	_t = EVERY
	var guest := _centre_pick()
	if guest != "" and not ROUNDS.has(guest):
		_borrow_guest(G.named[guest])
	var who: Dictionary = ROUNDS.merged(GOLISMEO) if bool(G.chavisca) else ROUNDS
	for id in who:
		var n = G.named.get(id)
		if is_instance_valid(n):
			_visit(n, id, who[id], guest)

func intent(id: String, kind: String, guest: String) -> Array:
	var want := where(kind, id)
	var slot := _slot(kind)
	var end: float = slot[1]
	if G.clock < slot[0]:
		end -= 24.0
	if kind == "kid" and want == "park":
		end = 21.5
	if id=="chiki" and want=="square" and not G.chavisca and zones.has("caballete"):
		want = "caballete"
	if id == "alcalde" and G.weekday == 4 and want == "bar":
		want = "con_fede"
	elif id == "maruja" and G.weekday == 0 and want == "bar":
		want = "cafe_vicky"
	elif id=="maruja" and G.clock>=16.0 and G.clock<19.0 and G.stats.get("asuntos_fin",false):
		want = "banco_maruja"
		end = 19.0
	elif want != "home" and kind != "undertaker" and cementerio(id):
		want = "cementerio"
		end = minf(end, 2.0 * (floorf(G.clock / 2.0) + 1.0))
	if _event_calls(id, kind, want):
		want = "evento"
	elif want not in ["home", "cementerio"] and id == guest:
		return ["centro_dia", 20.0, slot]
	elif id=="chiki" and slot[0]==16.5 and want in ["bar","recreativos"] and G.gachitas!=null \
			and G.gachitas.tarde.destination(G.gachitas).is_finite():
		return ["con_gachitas",19.0,slot]
	var night: bool = G.clock >= NIGHT_FROM or G.clock < NIGHT_TO
	if want == "home" and kind != "kid" and (id in BARRIO or night) and G.paseos.on and G.paseos.hours():
		want = "barrio"
	return [want, end, slot]

# The next daytime post may be several outings away. Night walks end at
# eight even for a shift whose "home" row straddles midnight.
func _next_post(kind: String) -> float:
	var first := INF
	for row in PLAN[kind]:
		if row[2] != "home":
			continue
		for offset in [-24.0, 0.0]:
			var start := maxf(row[0] + offset, NIGHT_TO)
			if start >= minf(row[1] + offset, NIGHT_FROM):
				continue
			first = minf(first, start if start > G.clock else start + 24.0)
	return first

func _visit(n, id: String, kind: String, guest: String) -> void:
	if id=="venancio" and G.sencillo!=null and G.sencillo.active(): return
	if id == "alcaldesa" and (G.paseos.corrillo_with(n) or G.paseos._in_dialogue(n)):
		return
	if n.has_meta("pool_guest") or _talking(n) or n.state not in ["idle", "walk"]:
		return
	if not base.has(id):
		base[id] = [n.home, n.still]
	var home: Vector2 = base[id][0]
	var H = G.paseos.horarios
	if wanted(n):
		if _at.has(id) or H.trips.has(id):
			H.cancel(n)
			if _move(n, home, bool(base[id][1])):
				_at.erase(id)
				G.paseos.settle(n)
			else:
				_at[id] = {"kind":"return", "p":home, "until":0.0}
		return
	var plan := intent(id, kind, guest)
	var want: String = plan[0]
	var end: float = plan[1]
	var slot: Array = plan[2]
	if want == "centro_dia":
		H.cancel(n)
		_centre_walk(n)
		return
	var back := Vector2.INF
	var back_hour := -1.0
	if want != "home" and id not in BARRIO:
		back = home
		back_hour = 21.5 if kind == "kid" else _next_post(kind)
		if H.return_due(n, home, back_hour, VEN_PACE if kind == "undertaker" else n.wspeed):
			want = "home"
	var current: Dictionary = _at.get(id, {"kind":"home", "p":home, "until":INF})
	if want == current.kind and not _party_over(current) and G.time < current.until \
			and (want!="con_gachitas" or current.p==G.gachitas.tarde.spot):
		var displaced: bool = want == "home" and H.walking(n) and n.p.distance_to(home) > H.ARRIVAL
		if not displaced:
			if H.trips.has(id):
				H.cancel(n)
			return
	var to := home
	var previous: Dictionary = H.trips.get(id, {})
	if want=="banco_maruja":
		to = G.asuntos.stage.approach()
	elif want in ["cafe_vicky", "con_fede", "aperitivo"]:
		# Two clear spots alongside the square terrace, facing one another.
		to = G.world.plaza.spot(-6.3,54.1 if id == "alcaldesa" else 55.6)
	elif want == "maribel":
		to = G.world.pelu.dentro.out_spawn
	elif want == "kroketa":
		to = G.world.koketa.dentro.out_spawn
	elif want == "santa_ana":
		to = G.world.tetoqa.dentro.out_spawn
	elif want == "cristo":
		to = G.world.paseo.spot(42,G.world.paseo.vc(42))
	elif want == "ayuntamiento":
		to = home
	elif want=="con_gachitas":
		to = G.gachitas.tarde.spot
	elif want not in ["home", "barrio"]:
		if previous.get("key") == want and not _party_over({"p":previous.to}):
			to = previous.to
		else:
			var options := _spots(want)
			if options.is_empty():
				H.cancel(n)
				return
			var day := int(G.day_n) - int(kind == "undertaker" and G.clock < slot[0])
			to = options[posmod(hash([id, day, slot[0]]), options.size())]
			if G.paseos.on and n.p.distance_to(G.player.p) < WALK_NEAR:
				for point: Vector2 in options:
					if n.p.distance_squared_to(point) < n.p.distance_squared_to(to):
						to = point
			if STROLL.has(want) and G.paseos.on and not _meeting_juani(id):
				to = G._pavement(to + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)))
			if not (G.fiesta != null and G.fiesta.is_mine(to)):
				to = G.paseos.free_spot(n, to)
	var via: Array = G.world.centro_dia.walk_from(n.p, false) if at_centre(n) else []
	var inside: bool = G.fiesta != null and (G.fiesta.is_mine(to) or G.fiesta.is_mine(n.p))
	# A brisk walk between appointments. Stroll restores the normal pace on arrival.
	if id == "alcaldesa":
		n.wspeed = 1.65
	elif kind == "undertaker":
		n.wspeed = VEN_PACE
	# After Mass she heads straight for the terrace, even if the church exit ran late.
	var move: int = H.trip(n, want, to, end, want in ["home","aperitivo"], back, via, inside, back_hour)
	if move == H.WAIT:
		return
	G.paseos.untether(n)
	G.paseos.settle(n)
	if move == H.PLACE:
		G.paseos._put(n, to)
	n.home = to
	if id == "alcaldesa":
		n.carpeta(want == "ayuntamiento")
	if want in ["cafe_vicky","con_fede","aperitivo","ayuntamiento"]:
		var other: Vector2 = G.world.plaza.spot(-6.3,55.6 if id == "alcaldesa" else 54.1)
		if want == "ayuntamiento":
			other = MapData.poi("Plaza del Ayuntamiento")
		n.h = atan2(other.x - to.x, other.y - to.y)
		n.sync()
	n.still = bool(base[id][1]) if want == "home" else true
	if want == "home":
		_at.erase(id)
		return
	var until: float = INF if want in ["banco_maruja","barrio","caballete","con_gachitas","ayuntamiento","cafe_vicky","con_fede","aperitivo","maribel","kroketa"] else G.time + randf_range(STAY[0], STAY[1])
	if kind == "undertaker" and want != "evento":
		until = INF # Keep the same spot until the next shift, even across midnight.
	_at[id] = {"kind":want, "p":to, "until":until}
	if G.paseos.on and (want == "barrio" or STROLL.has(want)) and not _meeting_juani(id):
		G.paseos.stroll(n, to, float(PATROL.get(id, BARRIO_R) if want == "barrio" else STROLL[want]))

## The spots of a kind of place, now: the town's own and, among the pubs, the Sala Cavernas KAE while its night is on
## (fiesta.gd; the user, 25 Nov 2026: "y únicos, con la misma posibilidad que los demás locales según NPC"): one more
## place among them, no likelier than any other.
func _spots(kind: String) -> Array:
	if kind == "evento":
		return G.eventos.unique_spots() if G.get("eventos") != null and G.eventos != null else []
	var out: Array = zones.get(kind, [])
	if kind == "pub" and G.get("fiesta") != null and G.fiesta != null:
		var hall: Array = G.fiesta.unique_spots()
		if not hall.is_empty():
			out = out + [hall.pick_random()]
	return out

## An event in full swing calls whoever is free (eventos.gd; the user, 6 Dec 2026: "todos los NPCs únicos que no tengan
## que estar en otra posición (trabajando, misiones), estarán participando en el Evento"). Missions come first as ever
## (wanted()); and not the child at school or in bed, nor those whose "home" is their post in its hours (the mayor's
## office, the church, the mill, the tanatorio: those not in BARRIO, by day).
func _event_calls(id: String, kind: String, want: String) -> bool:
	if G.get("eventos") == null or G.eventos == null:
		return false
	if want == "home":
		var night: bool = float(G.clock) >= NIGHT_FROM or float(G.clock) < NIGHT_TO
		if kind == "kid" or not (id in BARRIO or night):
			return false
	return G.eventos.calls(id)

## at the party hall, and its night is over: off they go
func _party_over(now: Dictionary) -> bool:
	return G.get("fiesta") != null and G.fiesta != null and now.get("p") is Vector2 and G.fiesta.is_mine(now["p"]) and not G.fiesta.open()

## one of them at their usual spot at once, seen or not: a step about to have them talk to you there (the story's
## bedtime, Tía Paca at your door) when the rounds could not bring them back unseen
func bring_home(n) -> void:
	if n == null or not base.has(n.id):
		return
	G.paseos.horarios.clear(n.id)
	if n.id == "alcaldesa":
		n.carpeta(false)
	_move(n, base[n.id][0], bool(base[n.id][1]), true)
	G.paseos.settle(n)
	_at.erase(n.id)

## everybody back at their usual spot at once, seen or not (for the self-test, which moves people about itself)
func home_all() -> void:
	if not _resume.is_empty():
		_return_guest(true)
	_visitor = ""
	_previous = ""
	_visit_day = -1
	for id in base:
		var n = G.named.get(id)
		if n != null and is_instance_valid(n):
			bring_home(n)
	_at.clear()

## off to `to`: from far off only where nobody sees them go or arrive; near, they walk there. True once it is done.
func _move(n, to: Vector2, stand: bool, now := false) -> bool:
	var far: bool = n.p.distance_to(to) > 25.0
	if far and not now and n.p.distance_to(G.player.p) < WALK_NEAR and G.paseos.on 			and n.state != "busy" and n.state != "kebab" and n.state != "fly" and n.state != "down":
		if not (n.walker and not n.wpts.is_empty() and (n.wpts[n.wpts.size() - 1] as Vector2).distance_to(to) < 1.5):
			n.still = false                  # (walk even behind the player's back)
			# Leave the fenced garden through its gate before following town streets.
			var via: Array = G.world.centro_dia.walk_from(n.p, false) if at_centre(n) else []
			if at_centre(n) and G.petanca!=null and G.petanca.watching(n) and n.p.distance_to(G.petanca.Lane.spot(-3.65,6))<2.0:
				via = G.petanca.from_bench()
			G.paseos.walk_to(n, to, via)
		return false
	if far and not now and (G.watching_spawn(n.p) or G.watching_spawn(to)):
		return false
	if far:
		n.on_feet()                      # (knocked over where they were: up again where they go, npc.gd)
		n.p = to
		n.global_position = MapData.at(to, MapData.foot(to) - MapData.height(to))
		n.state = "idle"
		n.reset_physics_interpolation()
	n.home = to
	n.still = stand
	n.sync()
	return true
