extends Node
## Wenceslao El Multiusos (the user, 9 Dec 2026; first called Venancio, renamed the same day not to clash with the
## undertaker, and back to the blue denim dungarees: «me gustaba así»): «hombre mediana edad, pelo rizado y marrón. Gorra y mono de trabajo
## marrón apagado. Bigote, ojos cansados, cejas gruesas, gafas redondas. Sujeta una escoba. Se llama Venancio El
## Multiusos y aparece en la puerta de negocios en horario de cierre barriendo, quejándose de lo poco que le pagan».
##   - He is the cemetery's caretaker of Juani's hunt too (juani.gd CONSERJE is LOOK here).
##   - In the town: at the door of a small shop that is shut for its hours (entradas.gd shops(): `open` false, not shut
##     for the story), sweeping. When it opens, or when another shuts and nobody is looking, he moves on to one that
##     is shut; with none shut anywhere, he sweeps before the cemetery's gate. He moves only where you do not see it.
##   - Within earshot he grumbles about his pay now and then (Loc "multiusos_queja"); talk to him and he tells you
##     more (Loc "multiusos", game.gd _chat).
##   - While the hunt's caretaker is out in the cemetery at night he is not in the town as well.
## And more of him (my proposals, the user, 9 Dec 2026: «Me gustan todas tus propuestas menos la de vigilar una puerta»):
##   - errands: once a day, talked to, he asks for a coffee (a takeaway one, sold by the clerks; while he waits for
##     it one turns in the slot of every shop that sells it, mostrador.gd) or for tobacco (a pitillo, or a pack, the same). It waits for you over the days. Given,
##     +1 P.C. out of the same daily account as the jobs for the neighbours (trabajos.gd PC_DIA, none in Golismeo), or,
##     with none left, a piece of gossip;
##   - leave a car stopped on the pavement he is sweeping and he comes at you with the broom over his head (a few
##     seconds, never far from his door; a whack if he reaches you). (Not for driving the Fiambre past him any more: the
##     user, 9 Dec 2026, «no tiene sentido»);
##   - on strike: one Thursday every three weeks he sits all day on a stone bench of the Plaza del Ayuntamiento with a
##     «¡Sueldo digno!» sign, and that week the streets are dirtier (litter before the shops' doors near you);
##   - at the openings paid with P.C. (inauguracion.gd), he is there painting the front by the door, «de extra»;
##   - after the Juani's mission, he has seen things in the cemetery at night (never what it was).
## And his secrets (the user, 9 Dec 2026: «como casi nadie le presta atención e ignoran bastante su presencia se entera
## de cosas y murmulla o dice entre dientes secretos del pueblo»): half of what he mutters within earshot is a secret of
## somebody in the town (SECRETS, Loc "multiusos_secreto_<id>"; the first five are the user's, the rest mine). Those
## about people you know come first, each once until you have heard them all; talk to him right after and he denies it.

const Parts = preload("res://scripts/parts.gd")
const Chara = preload("res://scripts/chara.gd")
const LOOK := {"top": 5, "shirt": 0x6b5d4a, "skin": 0xd9a37c, "hair": 0x5a3a22, "hair_style": 23, "face": 1, "brows": 4,
	"brow_color": 0x3a2616, "eyes": 6, "eye_color": 0x2a1c14, "glasses": 1, "hat": "cap", "hat_color": 0x6b5d4a,
	"shoe_type": 6, "shoes": 0x3a2c20, "build": 1.12, "scale": 1.0}
const EVERY := 2.0                      # seconds between looks at where he should be
const UNSEEN := 35.0                    # he moves only this far from you, and out of your sight
const OUT := 1.3                        # how far before the door he sweeps
const EAR := 8.0                        # within this he grumbles...
const GRUMBLE := [14.0, 26.0]           # ...every so often
const HAND := Vector3(0.3, 0.86, 0.3)   # the broom's hand, swept from side to side
const SWEEP := 0.13
# the errands
const CAFE := "cafe"                    # the item (inventario.gd)
# the chase
const PARK_NEAR := 4.5                  # a car stopped this near him...
const PARK_T := 3.0                     # ...for this long
const CHASE_SPEED := 3.6
const CHASE_MAX := 10.0                 # seconds
const CHASE_LEASH := 30.0               # never farther than this from his door
const CHASE_LOSE := 25.0                # you got away
const CHASE_COOL := 25.0                # seconds before he comes at you again
const HIT := 1.5
# the strike
const STRIKE_DAY := 3                   # Thursday (0 Monday)
const STRIKE_EVERY := 3                 # one week in three...
const STRIKE_WEEK := 1                  # ...this one of them
const BENCH := [Vector2(26.6, 31.0), -PI / 2.0]      # a stone bench of the Plaza del Ayuntamiento (plaza.gd _bench), in its frame
const LITTER_R := 70.0                  # litter before the shops this near you, the strike's week
const LITTER_N := 6
# Stable save ID -> neighbour he is muttering about. Several scraps can
# concern the same person. Keep the nine original IDs in old saves.
# Marciano stays out of these (9 Dec, «quiero que sea un superviviente de la ruta del bacalao»).
const SECRETS := {
	"maruja":"maruja", "alcalde":"alcalde", "edut":"edut", "vasile":"vasile", "tomasa":"tomasa",
	"rufiano":"rufiano", "koke":"koke", "ezequiel":"ezequiel", "estanquera":"estanquera",
	"hermana":"paca", "seguro":"felipe", "silbato":"julito", "paga":"sinai_padre", "cursillo":"arturito",
	"album":"juani", "flores":"paca", "padres":"maruja", "pendientes":"paca",
	"estraperlo":"", "pesetas":"", "cartas":"", "prismaticos":"eusebio",
	"dentaduras":"ezequiel", "gafas":"ezequiel", "marcadas":"", "bici":"vasile", "patio":"arturito",
	"ateo":"anselmo", "trajes":"venancio", "embargo":"edmundo", "basura":"ecoletas",
	"firmas":"alberto", "geranios":"josefa", "suegra":"alcalde", "tarifa":"koke", "confesion":"tomasa",
	"coronas":"paca", "furgoneta":"paca", "papeles":"maruja", "tractor":"eusebio", "extras":""
}
const SECRET_P := 0.5                   # how often what he mutters is a secret

var G
var n = null                            # his figure (npc.gd)
var at = null                           # the shop whose door he is at, or "cementerio", or "huelga", or null
var chase := {}                         # {t, why, bark, hit} while he comes at you
var stand_in = null                     # his figure painting at an opening (inauguracion.gd)
var _t := 0.0
var _say_t := 6.0
var _clock := 0.0
var _broom_hand := HAND
var _park_t := 0.0
var _cool := 0.0
var _seat: Node3D = null                # him sitting on the bench, on strike
var _sign: Node3D = null
var _litter := {}                       # shop door (Vector2): its litter (Node3D)
var _litter_t := 0.0

func setup(game) -> void:
	G = game

## a broom for a figure's right hand (it goes on chara.gd's _hr, a ball scaled 0.12: undone here)
static func broom() -> Node3D:
	var w := Node3D.new()
	w.name = "escoba"
	w.scale = Vector3.ONE / 0.12
	var b := Node3D.new()
	b.rotation.x = -0.42                 # (its foot forward, on the ground before him)
	w.add_child(b)
	b.add_child(Parts.part("cyl", 0x9a7a52, Vector3(0, -0.25, 0), Vector3(0.035, 1.1, 0.035)))        # the stick
	b.add_child(Parts.part("box", 0x2f6b3a, Vector3(0, -0.8, 0), Vector3(0.34, 0.07, 0.07)))         # its green head...
	b.add_child(Parts.part("box", 0xd9c27a, Vector3(0, -0.88, 0), Vector3(0.32, 0.12, 0.05)))         # ...and its bristles
	return w

## a paint roller for the same hand, up against the wall before him
static func roller() -> Node3D:
	var w := Node3D.new()
	w.name = "rodillo"
	w.scale = Vector3.ONE / 0.12
	var b := Node3D.new()
	b.rotation.x = 0.5                    # (leaning forward, to the wall)
	w.add_child(b)
	b.add_child(Parts.part("cyl", 0xd8c24a, Vector3(0, 0.12, 0), Vector3(0.03, 0.3, 0.03)))         # the handle
	b.add_child(Parts.part("cyl", 0xb8bcc2, Vector3(0, 0.33, 0), Vector3(0.012, 0.14, 0.012)))      # the wire
	var r := Parts.part("cyl", 0xf4efe2, Vector3(0, 0.42, 0), Vector3(0.06, 0.24, 0.06))           # the roller, white with paint
	r.rotation.z = PI / 2.0
	b.add_child(r)
	return w

func _make() -> void:
	n = G._make_npc("multiusos", LOOK.duplicate(), "adult_m", _cem_spot())
	n.still = true
	n.walker = false
	n._hr.add_child(broom())
	n.hand_at = HAND

func _cem_spot() -> Vector2:
	var cm = G.world.get("cementerio") if G.get("world") != null and G.world != null else null
	if cm != null and cm.get("gate_in") is Vector2 and cm.gate_in != Vector2.ZERO:
		return cm.gate_in + (cm.gate_in - cm.gate_out).normalized() * 2.5
	return G.player.p + Vector2(300.0, 0.0) if G.player != null else Vector2.ZERO

## the small shops shut for their hours now
func shut_shops() -> Array:
	var E = G.get("entradas")
	if E == null:
		return []
	return E.shops().filter(func(s): return s != null and s.get("door_out") is Vector2 and E._says_shut(s) and not E._shut_for_story(s))

## where he sweeps before a shop: before its door, out to the street, facing the door
func door_spot(s) -> Array:
	var door: Vector2 = s.door_out
	var out := _out_of(s)
	var p: Vector2 = door + out * OUT + Vector2(-out.y, out.x) * 0.9
	return [p, atan2(-out.x, -out.y)]

func _out_of(s) -> Vector2:
	var door: Vector2 = s.door_out
	var spawn = s.get("out_spawn")
	var out := Vector2(sin(float(s.get("out_h"))), cos(float(s.get("out_h")))) if s.get("out_h") != null else Vector2(0, 1)
	if spawn is Vector2 and (spawn as Vector2).distance_to(door) > 0.2:
		out = ((spawn as Vector2) - door).normalized()
	return out

func _talking(who) -> bool:
	return G.dlg != null and G.dlg.get("from") == who

func can_pause_sweeping() -> bool:
	return chase.is_empty() and not striking() and (n.hand_at == null or n.hand_at == _broom_hand)

func _process(dt: float) -> void:
	if G == null or G.player == null or G.get("world") == null or G.world == null:
		return
	_clock += dt
	if n == null:
		_make()
		_t = 0.0
	if not is_instance_valid(n):
		return
	_cool = maxf(0.0, _cool - dt)
	if not chase.is_empty():
		_chase_tick(dt)
	else:
		if n.state == "idle" and not striking():         # (his broom from side to side)
			_broom_hand = HAND + Vector3(sin(_clock * 2.6) * SWEEP, 0.0, absf(cos(_clock * 2.6)) * 0.05)
			n.hand_at = _broom_hand
		_chase_check(dt)
		_t -= dt
		if _t <= 0.0:
			_t = EVERY
			_place()
	_stand_in_tick()
	_litter_t -= dt
	if _litter_t <= 0.0:
		_litter_t = 3.0
		_litter_tick()
	_say_t -= dt
	if _say_t <= 0.0 and chase.is_empty() and n.visible and n.state == "idle" and not n.is_barking() and G.dlg == null and n.p.distance_to(G.player.p) < EAR:
		_say_t = randf_range(GRUMBLE[0], GRUMBLE[1])
		var secret := secret_bark() if randf() < SECRET_P else ""
		if secret != "":
			n.bark(secret, clampf(secret.length() / 16.0, 5.5, 10.0))
		else:
			n.bark(Loc.t("multiusos_huelga_queja" if striking() else "multiusos_queja").pick_random(), 4.0)

## No clue is required to advance. Unlock each observation only after its
## setup, including in saves from before the line existed.
func available_secrets() -> Array:
	var pool: Array = []
	var story: bool = not G.chavisca and not G.coop
	for id in SECRETS:
		match id:
			"firmas":
				if not story or not G.stats.get("puente", false):
					continue
			"album":
				if not story or not G.stats.get("ju_done", false):
					continue
			"padres":
				if not story or not G.stats.get("careta_done", false):
					continue
			"coronas":
				if not story or G.stats.get("trapos", "") != "done":
					continue
			"pendientes", "estraperlo", "pesetas", "cartas":
				if not story or G.stats.get("mazo", "") != "done":
					continue
			"marcadas":
				if int(G.stats.get("noria_hermanos", 0)) < 5:
					continue
			"patio":
				if int(G.stats.get("petanca", 0)) < 6:
					continue
			# Cavernas opens the van story. Chapters 16 and 18 have their own flags.
			"furgoneta":
				if not story or G.stats.get("sintrom", "")!="done":
					continue
			"tractor":
				if not story or G.stats.get("olivas","")!="done": continue
			"papeles":
				if not story or G.stats.get("archivo_maruja", "") != "done":
					continue
			"extras":
				if not story or G.stats.get("coartadas", "") != "done":
					continue
		pool.append(id)
	return pool

func secret_bark() -> String:
	var s := _st()
	# Retired lines must not count as heard replacements in existing saves.
	var heard: Array = s.get("oidos", []).filter(func(key): return SECRETS.has(key))
	var pool := available_secrets()
	var known := []
	var fresh := []
	for id in pool:
		if id in heard:
			continue
		fresh.append(id)
		if SECRETS[id]=="" or (G.folk!=null and G.folk.knows(SECRETS[id])):
			known.append(id)
	# Repeats never pre-empt newly unlocked lines or repeat the last one.
	if pool.size()>1:
		pool.erase(s.get("ultimo",""))
	var options: Array = known if not known.is_empty() else (fresh if not fresh.is_empty() else pool)
	if options.is_empty():
		return ""
	var id: String = options.pick_random()
	if id not in heard:
		heard.append(id)
	s["oidos"] = heard
	s["ultimo"] = id
	s["niega"] = float(G.day_n) * 24.0 + float(G.clock)
	return String(Loc.t("multiusos_secreto_" + id))

## sitting on the bench, on strike
func striking() -> bool:
	return at is String and String(at) == "huelga"

func _unseen(p: Vector2) -> bool:
	return G.player.p.distance_to(p) > UNSEEN and not G.sees(p)

func _hunted() -> bool:
	return G.get("juani") != null and G.juani != null and String((G.juani.hunt as Dictionary).get("kind", "")) == "conserje"

func _place(now := false) -> void:
	if _talking(n) or not chase.is_empty() or G.paseos.corrillo_with(n):
		return
	if strike_today() and not _hunted():
		if striking():
			return
		var b := bench()
		if b.is_empty() or (not now and not (_unseen(n.p) and _unseen(b[0]))):
			return
		at = "huelga"
		n.p = b[0]
		n.home = n.p
		n.h = b[1]
		n.sync()
		_sit(b)
		return
	if striking():
		if not now and not _unseen(n.p):
			return
		_stand()
		at = null
	var shut := shut_shops()
	if at != null and (at is String or at in shut):
		if not (at is String and (not shut.is_empty() or _hunted())):
			return                                   # (still shut: on he sweeps; at the cemetery, nothing shut anywhere yet)
	if not now and not _unseen(n.p) and not (_hunted() and at is String):
		return                                       # (he goes from where you do not see him...)
	var pick = null
	var spot: Array = []
	shut.shuffle()
	for s in shut:
		var sp: Array = door_spot(s)
		if now or _hunted() or _unseen(sp[0]):       # (...to where you do not see him arrive)
			pick = s
			spot = sp
			break
	if pick == null:
		if at is String or shut.size() > 0:
			return
		var c := _cem_spot()
		if not now and not _unseen(c):
			return
		pick = "cementerio"
		spot = [c, 0.0]
	at = pick
	n.p = spot[0]
	n.home = n.p
	n.h = spot[1]
	n.sync()

## (the self-test: put him where he should be now, seen or not)
func settle() -> void:
	if n == null:
		_make()
	if not chase.is_empty():
		_chase_end()
	if striking():
		_stand()
	at = null
	_place(true)

# ---------------- what he says, talked to (game.gd _chat): [] for his usual talks ----------------
func _st() -> Dictionary:
	var s = G.stats.get("multiusos")
	if not (s is Dictionary):
		s = {}
		G.stats["multiusos"] = s
	return s

func has_it(want: String) -> bool:
	if want == CAFE:
		return int((G.stats.get("inv", {}) as Dictionary).get(CAFE, 0)) > 0
	var inv: Dictionary = G.stats.get("inv", {})
	return (G.fumar != null and (G.fumar.charges() > 0 or int(inv.get("cajetilla", 0)) > 0)) or int(inv.get("tabaco", 0)) > 0

func _take(want: String) -> void:
	if want == CAFE:
		G.inventario.remove_item(CAFE, 1)
	elif G.fumar != null and (G.fumar.charges() > 0 or G.fumar.open_pack()):
		G.inventario.remove_item("pitillo", 1)
	else:
		G.inventario.remove_item("tabaco", 1)

## +1 P.C., out of the day's account of the jobs for the neighbours (trabajos.gd): 0 when none is left
func _pc() -> int:
	if G.chavisca or G.get("trabajos") == null or G.trabajos == null:
		return 0
	var d: Dictionary = G.trabajos._pc_today()
	if "multiusos" in (d["ids"] as Array) or int(d["n"]) >= int(G.trabajos.PC_DIA):
		return 0
	(d["ids"] as Array).append("multiusos")
	d["n"] = int(d["n"]) + 1
	G.stats["pc_vecinos"] = d
	G.add_pc(1, true)
	return 1

func wants() -> String:
	return String(_st().get("want", ""))

func talk() -> Array:
	var s := _st()
	var day := int(G.day_n)
	var want := wants()
	if want != "" and has_it(want):                  # what he asked for: given, and paid for as he can
		_take(want)
		s["want"] = ""
		s["given"] = day
		var lines: Array = (Loc.t("multiusos_gracias_" + want) as Array).duplicate()
		if _pc() > 0:
			lines.append(String(Loc.t("multiusos_paga_pc")))
		else:
			lines.append(String((Loc.t("multiusos_chisme") as Array).pick_random()))
		return lines
	var said_at: float = float(s.get("niega", -100.0))
	s.erase("niega")
	if float(day) * 24.0 + float(G.clock) - said_at < 1.0:      # (right after a secret: what secret?)
		return (Loc.t("multiusos_niega") as Array).pick_random()
	if striking():
		return (Loc.t("multiusos_huelga") as Array).pick_random()
	var seen: bool = G.get("juani") != null and G.juani != null and G.juani.done() and not G.chavisca
	if seen and not bool(s.get("fantasma", false)):  # (after the Juani's mission: what he has seen at night)
		s["fantasma"] = true
		return (Loc.t("multiusos_fantasma") as Array)[0]
	if want == "" and int(s.get("given", -1)) != day and int(s.get("asked", -1)) != day:
		want = CAFE if posmod(day, 2) == 0 else "tabaco"
		s["want"] = want
		s["asked"] = day
		return Loc.t("multiusos_pide_" + want)
	if want != "" and randf() < 0.5:
		return [String((Loc.t("multiusos_espera_" + want) as Array).pick_random())]
	if seen and randf() < 0.25:
		return (Loc.t("multiusos_fantasma") as Array).pick_random()
	return []

# ---------------- the chase ----------------
func _chase_check(dt: float) -> void:
	var c = G.in_car
	if c == null or not is_instance_valid(c) or _cool > 0.0 or n.state != "idle" or not n.visible or striking() or _talking(n):
		_park_t = 0.0
		return
	var d: float = (c.p as Vector2).distance_to(n.p)
	if d < PARK_NEAR and (c.vel as Vector2).length() < 0.5 and at != null:
		_park_t += dt
		if _park_t > PARK_T:
			chase_start("acera")
		return
	_park_t = 0.0

func chase_start(why: String) -> void:
	G.paseos.interrupt(n)
	chase = {"t": 0.0, "why": why, "bark": 0.0, "hit": false}
	n.state = "busy"
	_park_t = 0.0

func _chase_tick(dt: float) -> void:
	if not is_instance_valid(n) or n.state != "busy" or _talking(n):     # (sent flying, or you talk to him)
		_chase_end()
		return
	chase["t"] = float(chase["t"]) + dt
	var tgt: Vector2 = G.in_car.p if G.in_car != null and is_instance_valid(G.in_car) else G.player.p
	var to: Vector2 = tgt - n.p
	if float(chase["t"]) > CHASE_MAX or to.length() > CHASE_LOSE or n.p.distance_to(n.home) > CHASE_LEASH:
		_chase_end()
		return
	chase["bark"] = float(chase["bark"]) - dt
	if float(chase["bark"]) <= 0.0:
		chase["bark"] = 3.0
		n.bark(String((Loc.t("multiusos_persigue_" + String(chase["why"])) as Array).pick_random()), 2.6)
	var reach: float = HIT + (1.4 if G.in_car != null else 0.0)
	if to.length() > reach:
		G._step(n, to.normalized(), CHASE_SPEED, false, dt)
		n.anim(true, dt, CHASE_SPEED)
	else:
		n.anim(false, dt, 0.0)
		if not bool(chase["hit"]):               # a whack with the broom, and off back to his door
			chase["hit"] = true
			chase["t"] = maxf(float(chase["t"]), CHASE_MAX - 1.2)
			n.bark(String((Loc.t("multiusos_golpe") as Array).pick_random()), 2.0)
			Sfx.noise(0.08, -6.0)
	n.h = lerp_angle(n.h, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
	n.hand_at = Vector3(0.3, 1.6 + sin(_clock * 13.0) * 0.25, 0.2)     # (the broom over his head, shaken)

func _chase_end() -> void:
	chase = {}
	_cool = CHASE_COOL
	_park_t = 0.0
	if is_instance_valid(n):
		if n.state == "busy":
			n.state = "idle"                     # (still: game.gd walks him back to his door)
		_broom_hand = HAND
		n.hand_at = _broom_hand

# ---------------- the strike ----------------
func is_strike(day: int) -> bool:
	var wd: int = posmod(int(G.weekday) - (int(G.day_n) - day), 7)
	var week: int = int(floor(float(day - wd) / 7.0))
	return wd == STRIKE_DAY and posmod(week, STRIKE_EVERY) == STRIKE_WEEK

func strike_today() -> bool:
	return is_strike(int(G.day_n))

## the strike's week: from the strike to six days after it
func dirty_week() -> bool:
	for k in range(7):
		if is_strike(int(G.day_n) - k):
			return true
	return false

## where he sits: [spot on the map, which way he looks, the seat's height]
func bench() -> Array:
	var pz = G.world.get("plaza") if G.get("world") != null and G.world != null else null
	if pz == null:
		return []
	var face_b := Basis(Vector3.UP, float(BENCH[1]))
	var local: Vector3 = Vector3((BENCH[0] as Vector2).x, 0.0, (BENCH[0] as Vector2).y) + face_b * Vector3(-0.45, 0.0, 0.05)
	var w: Vector3 = pz.transform * local
	var top: Vector3 = pz.transform * (local + Vector3(0.0, 0.5, 0.0))
	var f: Vector3 = pz.transform.basis * (face_b * Vector3(0, 0, 1))
	var side: Vector3 = pz.transform * (local + face_b * Vector3(0.95, 0.0, 0.0))
	return [Vector2(w.x, w.z), atan2(f.x, f.z), top.y, Vector2(side.x, side.z)]

func _sit(b: Array) -> void:
	_stand()
	var up: float = float(b[2]) - 0.38 - n.global_position.y if n.is_inside_tree() else 0.12
	var who = Chara.new()
	var figure: Node3D = who.sit(LOOK, false)
	who.free()
	_seat = Node3D.new()
	_seat.name = "huelga"
	_seat.add_child(figure)
	n.add_child(_seat)
	_seat.position = Vector3(0.0, up, 0.0)
	n.vis.visible = false
	# the sign, leaning on the bench beside him
	_sign = Node3D.new()
	_sign.name = "cartel"
	var board := Parts.part("box", 0xc9a46a, Vector3(0, 0.45, 0), Vector3(0.78, 0.5, 0.02))
	_sign.add_child(board)
	_sign.add_child(Parts.part("box", 0x8a6a48, Vector3(0, 0.25, -0.03), Vector3(0.04, 0.9, 0.03)))
	var l := Label3D.new()
	l.text = String(Loc.t("multiusos_cartel"))
	l.font_size = 30
	l.pixel_size = 0.0045
	l.modulate = Color(0.12, 0.1, 0.1)
	l.outline_size = 0
	l.width = 150
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = Vector3(0, 0.45, 0.015)
	_sign.add_child(l)
	_sign.rotation.x = -0.18
	G.world.add_child(_sign)
	var sp: Vector2 = b[3]
	_sign.position = Vector3(sp.x, float(b[2]) - 0.15, sp.y)      # (on the seat, leaning on the back)
	_sign.rotation.y = float(b[1])

func _stand() -> void:
	if _seat != null and is_instance_valid(_seat):
		_seat.queue_free()
	_seat = null
	if _sign != null and is_instance_valid(_sign):
		_sign.queue_free()
	_sign = null
	if is_instance_valid(n) and n.vis != null:
		n.vis.visible = true

## the strike's week: litter before the shops' doors near you (a few pieces each; none once the week is over)
func _litter_tick() -> void:
	var want := {}
	if dirty_week() and not G.indoors and G.get("entradas") != null and G.entradas != null:
		for s in G.entradas.shops():
			if s == null or not (s.get("door_out") is Vector2) or (s.door_out as Vector2).distance_to(G.player.p) > LITTER_R:
				continue
			want[s.door_out] = s
	for k in _litter.keys():
		if not want.has(k):
			if is_instance_valid(_litter[k]):
				_litter[k].queue_free()
			_litter.erase(k)
	for k in want.keys():
		if not _litter.has(k):
			_litter[k] = _make_litter(want[k])

func _make_litter(s) -> Node3D:
	var root := Node3D.new()
	root.name = "basura"
	var door: Vector2 = s.door_out
	var out := _out_of(s)
	var along := Vector2(-out.y, out.x)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(door.x * 10.0), int(door.y * 10.0)])
	for i in range(LITTER_N):
		var p: Vector2 = door + out * rng.randf_range(0.5, 2.6) + along * rng.randf_range(-3.0, 3.0)
		var y: float = MapData.foot(p)
		var piece: MeshInstance3D
		match i % 4:
			0:      # a ball of paper
				piece = Parts.part("ball", 0xf2efe6, Vector3(p.x, y + 0.04, p.y), Vector3.ONE * 0.08)
			1:      # a can
				piece = Parts.part("cyl", [0xc8302a, 0x2f6fb5, 0xc9ccd1][rng.randi() % 3], Vector3(p.x, y + 0.035, p.y), Vector3(0.065, 0.12, 0.065))
				piece.rotation = Vector3(PI / 2.0, rng.randf() * TAU, 0.0)
			2:      # a flattened paper or a leaflet
				piece = Parts.part("box", [0xe8e2cf, 0xf3d36b, 0xdfe7ef][rng.randi() % 3], Vector3(p.x, y + 0.008, p.y), Vector3(0.21, 0.008, 0.15))
				piece.rotation.y = rng.randf() * TAU
			_:      # a plastic bag
				piece = Parts.part("ball", 0xdfe9f2, Vector3(p.x, y + 0.06, p.y), Vector3(0.2, 0.11, 0.16))
				piece.rotation.y = rng.randf() * TAU
		root.add_child(piece)
	G.world.add_child(root)
	return root

func litter_count() -> int:
	return _litter.size()

# ---------------- at an opening, painting (inauguracion.gd) ----------------
## `f`: the opening's frame (inauguracion.gd frame()); not when he is himself within sight of it
func opening(f: Dictionary) -> void:
	opening_over()
	if n != null and is_instance_valid(n) and n.p.distance_to(f["rib"]) < 45.0:
		return
	var out: Vector2 = f["out"]
	var side: Vector2 = f["side"]
	var p: Vector2 = (f["door"] as Vector2) + out * 0.7 + side * (float(f["wide"]) / 2.0 + 1.2)
	stand_in = G._make_npc("", LOOK.duplicate(), "adult_m", p)
	stand_in.name_key = "n_multiusos"
	stand_in.lines_key = "multiusos_obra"
	stand_in.still = true
	stand_in.walker = false
	stand_in.home = p
	stand_in.state = "busy"
	stand_in.h = atan2(-out.x, -out.y)
	stand_in._hr.add_child(roller())
	stand_in.hand_at = Vector3(0.3, 1.3, 0.42)
	var bucket := Parts.part("cyl", 0xe9e4d6, Vector3(-0.35, 0.13, 0.25), Vector3(0.26, 0.26, 0.26))
	bucket.name = "cubo"
	stand_in.add_child(bucket)
	stand_in.sync()

func opening_over() -> void:
	if stand_in != null and is_instance_valid(stand_in):
		G.npcs.erase(stand_in)
		stand_in.queue_free()
	stand_in = null

func _stand_in_tick() -> void:
	if stand_in == null or not is_instance_valid(stand_in):
		return
	if not _talking(stand_in):
		stand_in.hand_at = Vector3(0.3, 1.3 + sin(_clock * 2.4) * 0.3, 0.42)      # (the roller up and down the wall)
	if not stand_in.is_barking() and G.dlg == null and stand_in.p.distance_to(G.player.p) < EAR and randf() < 0.004:
		stand_in.bark(String((Loc.t("multiusos_obra_queja") as Array).pick_random()), 3.0)
