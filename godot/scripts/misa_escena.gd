extends RefCounted
## The mass inside (guion/eventos.md 6, the third delivery): go in on a Sunday between eleven and ten past twelve
## («Entrar a misa» at the west door) and the hour is yours to sit through. Behind the black the clock goes to one
## (Sistemas, 14 Dec 2026: the jump at the start of the scenes inside, while the town is not seen, so that rounds,
## walks and traffic are where one o'clock has them when you come out) and stops there (game.gd clock_hold) while:
##   - everybody at it sits: the crowd of the brick (misa_gente.gd: the looks of those who walked in), those with a
##     name who were at it (Paca at the front, «alante se oye mejor»; Maruja in the last pew, «Yo me pongo en el último
##     banco»), you half way down the centre aisle, or at the back if you came after twelve (the old woman beside you:
##     «A estas horas...»), and a neighbour of the game's beside you;
##   - Don Anselmo, at the ambo, gives the sermon of the Sunday (one of four, in turn), owns up to the errand he had
##     you run this week or did not («En las peticiones de hoy...», «Y hay uno aquí que me debe un recao...»), and
##     sends the basket round;
##   - the basket: five euros, or what you have (the user, 14 Dec 2026: «+2 P.C y -5€ (lo que echas al cestillo, si
##     tienes menos, lo que tengas)»), and the neighbour beside you has something to say about it;
##   - and out, at one, with everybody coming out of the doorway after you (misa_gente.gd, as on any Sunday).
## The seated ones are pictures (chara.gd sit), merged into one mesh for the lot (parts.gd merge_under): those with a
## name are hidden and held where they sit ("kebab": game.gd leaves them alone) until the end. Anything that takes
## you out of it (a load, the Events put off, you not in the church) undoes it all at once (abort).

const Chara = preload("res://scripts/chara.gd")
const Parts = preload("res://scripts/parts.gd")
const ORGAN := "res://assets/audio/organo.wav"
const ORGAN_DB := -15.0
const BASKET := 5                                # euros (or what you have)
const PC := 2
const SEAT_GAP := 1.1                            # between two sat on a pew (0.55 had them in each other)
const SIT_DOWN := 0.38                           # a sat figure's root under the seat (game.gd sit_down)
const PEW_SHOT_UP := 1.8
const NEIGHBOUR_VOICE := "old_f"

var M                                            # misa.gd
var G
var on := false
var stage := ""                                  # "", "dentro" (behind the black), "sermon", "cestillo", "sale"
var late := false                                # came in after twelve: the back pew
var measure := false                             # (the self-test: how wide the widest sat one is)
var widest := 0.0
var widths: Array = []
var sat_at: Array = []                           # where each one sat (the self-test)
var seated := 0                                  # figures sat (the self-test)
var paid := -1                                   # what went in the basket last time (the self-test)
var said: Array = []                             # the Loc keys said, in order (the self-test)
var neighbour_name := ""
var _holder: Node3D = null
var _named: Array = []                           # [npc, its state before]
var _pinned = null                               # Don Anselmo, held up on the chancel
var _organ: AudioStreamPlayer = null
var _seat := {}                                  # yours: {p, h, y}
var _next: Vector2                               # the place beside you
var _pew := -1
var _offered := false                            # the door said «Entrar a misa» when you were last outside
var _was_in := true                              # (in the church at the last tick: true after a load, so a game loaded inside starts nothing)
var _vieja: Array = []                           # [Pretil's old woman, away, visible] while it runs
var build_ms := 0.0                              # how long sitting everybody down took (Optimización's: --timing)
var _idle := 0.0                                 # nothing said and nothing to come (a talk cut short): out of it

func setup(misa) -> void:
	M = misa
	G = misa.G

func _d():
	return G.world.get("iglesia_dentro") if G != null and G.get("world") != null else null

## may the mass's scene start now? (nothing that a jump of an hour would spoil: a mission against the clock, a game
## with others, a passenger; the Tricornios after you)
func can() -> bool:
	if G == null or M.phase() == "" or bool(G.get("coop")) or G.get("in_car") != null:
		return false
	if not G.autosave_calm() or G.side != null or G.in_mission():
		return false                          # (Sistemas's: a talk, a menu, a call, a bar on the screen; a job or an errand; a mission under way)
	if G.get("police") != null and G.police != null and (float(G.police.heat) > 0.0 or bool(G.police.chasing)):
		return false                          # (no way out of the Tricornios: the church is visited as ever)
	var pr = _priest()
	if pr != null and G.rondas != null and G.rondas.wanted(pr):
		return false                          # (a mission wants Don Anselmo: no mass to say)
	return int(G.stats.get("misa_dia", -1)) != int(G.day_n)

## every frame (misa.gd tick): in you came, at the hour of it; or out of it some other way than its end
func tick(dt: float) -> void:
	var d = _d()
	if on:
		if d == null or not (bool(G.indoors) and G.inside_of == d) and stage != "sale":
			abort()
			return
		_idle = _idle + dt if stage in ["sermon", "cestillo"] and G.dlg == null else 0.0
		if _idle > 1.5:
			abort()
		return
	var inside: bool = d != null and bool(G.indoors) and G.inside_of == d
	if not inside:
		_offered = d != null and String(d.get("enter_key")) == "misa_entrar"
	elif not _was_in and _offered and M.enter_time() and G.escenas != null and not G.escenas.on and not G.cine_lock and G.dlg == null and can():
		start()                                   # (in through the door that offered it, and only then)
	_was_in = inside

func start() -> void:
	var d = _d()
	on = true
	stage = "dentro"
	said = []
	late = float(G.clock) >= M.MASS[0]
	d.hold_in = true
	G.escenas.hold()
	G.escenas.fade(1.0, 0.45, _behind_black)

## Behind the black: one o'clock, held; everybody in and sat; you too
func _behind_black() -> void:
	if not on:
		return
	var d = _d()
	if d == null or not (bool(G.indoors) and G.inside_of == d):
		abort()
		return
	var crowd_looks: Array = M.gente.hand_in()
	G.set_time(M.MASS[1])
	G.clock_hold = true
	if G.get("police") != null and G.police != null:
		G.police.reset()                      # (only the cars left over: nobody was after you)
	if G.hud != null and G.hud.get("obj_tag") != null:
		G.hud.obj_tag.text = G._tag()
	var t0 := Time.get_ticks_usec()
	_seat_all(d, crowd_looks)
	build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	if OS.get_cmdline_user_args().has("--timing") or OS.get_cmdline_args().has("--timing"):
		print("misa: everybody sat in %.1f ms (%d figures)" % [build_ms, seated])
	_organ_play()
	G.escenas.fade(0.0, 0.9)
	if late:
		_say_key(neighbour_name, "misa_tarde", NEIGHBOUR_VOICE, [_pew_shot(d)], _sermon)
	else:
		_open_shot(d)

func _open_shot(d) -> void:
	G.escenas.play([_shot(d, "fondo", 3.2)], _sermon)

func _sermon() -> void:
	if not on:
		return
	stage = "sermon"
	_organ_stop()
	var d = _d()
	var n = _priest()
	var pool: Array = Loc.t("anselmo_sermon")
	var k: int = int(G.stats.get("misa_sermon", 0))
	G.stats["misa_sermon"] = k + 1
	var lines: Array = pool[k % pool.size()] if not pool.is_empty() and pool[0] is Array else pool
	said.append("anselmo_sermon_%d" % (k % maxi(1, pool.size())))
	G.escenas.talk(_name(n), lines, _voice(n), [_shot(d, "fondo", 4.0), _shot(d, "ambon", 4.0), _shot(d, "altar", 4.0)], _recao)

## the errand he had you run this week: done, or not
func _recao() -> void:
	if not on:
		return
	var key := recao_key()
	if key == "":
		_fin()
		return
	var d = _d()
	var n = _priest()
	_say_key(_name(n), key, _voice(n), [_shot(d, "ambon", 4.0), _pew_shot(d)], _fin)

func recao_key() -> String:
	var st: Dictionary = G.stats
	if String(st.get("recao_ultimo", "")) != M.gente.PRIEST:
		return ""
	var asked: int = int(st.get("recao_dia", -999))
	if int(G.day_n) - asked > 6:
		return ""
	if int(st.get("recao_hecho", -999)) >= asked:
		return "anselmo_sermon_recao_ok"
	return "anselmo_sermon_recao_mal"

func _fin() -> void:
	if not on:
		return
	var d = _d()
	var n = _priest()
	_say_key(_name(n), "anselmo_sermon_fin", _voice(n), [_shot(d, "altar", 4.0), _shot(d, "fondo", 4.0)], _cestillo)

## the basket: five euros, or what you have; the Puntos Cívicos once a Sunday
func _cestillo() -> void:
	if not on:
		return
	stage = "cestillo"
	var d = _d()
	paid = mini(BASKET, maxi(0, int(G.money)))
	G.money -= paid
	G._refresh_counts()
	if paid > 0:
		Sfx.jingle([1568, 1319, 1760], 0.07)
	if int(G.stats.get("cestillo", -1)) != int(G.day_n):
		G.stats["cestillo"] = int(G.day_n)
		G.add_pc(PC, true)                   # (owed until the P.C. are open to you, as an errand's)
	var key := "misa_cestillo_5" if paid >= BASKET else ("misa_cestillo_poco" if paid > 0 else "misa_cestillo_nada")
	_say_key(neighbour_name, key, NEIGHBOUR_VOICE, [_pew_shot(d)], _salir)

func _salir() -> void:
	if not on:
		return
	stage = "sale"
	G.stats["misa_dia"] = int(G.day_n)
	G.escenas.fade(1.0, 0.6, _out)

## out of the doorway, the clock going again, everybody else coming out after you
func _out() -> void:
	var d = _d()
	_undo()
	if d != null and bool(G.indoors) and G.inside_of == d:
		G._use_door(false, d)

## everything back at once (the end, or a load, the Events put off, you taken out of the church)
func abort() -> void:
	_offered = false
	_was_in = true
	if not on:
		return
	if G.escenas != null and G.escenas._talk != null and G.dlg != null and is_same(G.dlg, G.escenas._talk):
		G.dlg = null                          # (its words off the screen: what they were to lead to is undone too)
		if G.hud != null:
			G.hud.dlg_slot.visible = false
	if G.escenas != null:
		G.escenas.reset()                     # (its fades stopped: none to go on to black after this)
	_undo()
	if G.hud != null:
		G.hud.fade.modulate.a = 0.0

func _undo() -> void:
	on = false
	stage = ""
	var d = _d()
	_organ_stop()
	if G.escenas != null and (G.escenas.on or G.cine_lock):
		G.escenas.end()
	if not (G.sitting as Dictionary).is_empty():
		G.stand_up()
	if _holder != null and is_instance_valid(_holder):
		_holder.queue_free()
	_holder = null
	for e in _named:
		var n = e[0]
		if is_instance_valid(n):
			n.state = "idle" if String(e[1]) == "kebab" else String(e[1])
			if n.vis != null:
				n.vis.visible = true
	_named.clear()
	if _pinned != null and is_instance_valid(_pinned):
		_pinned.state = "idle"
		_pinned.scene_idle = false
	_pinned = null
	if not _vieja.is_empty() and is_instance_valid(_vieja[0]):
		_vieja[0].away = bool(_vieja[1])
		_vieja[0].visible = bool(_vieja[2])
	_vieja = []
	G.clock_hold = false
	if d != null:
		d.hold_in = false
	M.gente.hand_out()

# ---------------- who sits where ----------------
func _seat_all(d, crowd_looks: Array) -> void:
	_holder = Node3D.new()
	_holder.name = "misa_sentados"
	d.add_child(_holder)
	_holder.global_transform = Transform3D.IDENTITY
	seated = 0
	sat_at.clear()
	widest = 0.0
	widths.clear()
	var v = d.get("vieja")
	if v != null and is_instance_valid(v):           # (Pretil's old woman: not at the mass, she goes round it when there is none)
		_vieja = [v, v.away, v.visible]
		v.away = true
		v.visible = false
	var pews: Array = d.pews
	var last_row: int = 0
	for p in pews:
		last_row = maxi(last_row, int(p["row"]))
	# yours: half way down the centre aisle (Pretil's player_pew), or the last pew of that block if late
	_pew = int(d.player_pew)
	if late:
		for i in range(pews.size()):
			if String(pews[i]["block"]) == String(pews[_pew]["block"]) and int(pews[i]["row"]) == last_row:
				_pew = i
	var taken := {}
	var mine: Vector2 = place(d, _pew, 0)
	_next = place(d, _pew, 1)
	taken[_key(_pew, 0)] = true
	taken[_key(_pew, 1)] = true
	for i in range(pews.size()):                # (the pew ahead free by the aisle: the basket's camera sees you over it)
		if String(pews[i]["block"]) == String(pews[_pew]["block"]) and int(pews[i]["row"]) < int(pews[_pew]["row"]) and int(pews[i]["row"]) >= int(pews[_pew]["row"]) - 3:
			for k in range(3):
				taken[_key(i, k)] = true
	_seat = {"p": mine, "h": float(pews[_pew]["h"]), "y": float(pews[_pew]["y"])}
	G.player.p = mine
	G.player.h = _seat["h"]
	G.player.sync()
	G.sit_down(_seat)
	# beside you: a neighbour of the game's
	var nlook: Dictionary = G._neighbour_look(NEIGHBOUR_VOICE)
	nlook.erase("carro")
	M.gente.RopaS.sunday(nlook, NEIGHBOUR_VOICE)      # (in Sunday clothes, as the rest: misa_ropa.gd)
	neighbour_name = _neighbour_name()
	_sit(nlook, _next, float(pews[_pew]["h"]), float(pews[_pew]["y"]))
	# those with a name: Paca at the front, Maruja at the back, the rest between
	for id in M.gente.held.keys():
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			continue
		var want_row: int = 0 if id == "paca" else (last_row if id == "maruja" else randi_range(1, maxi(1, last_row - 1)))
		var at := _free_place(d, taken, want_row, -1)
		if at.is_empty():
			continue
		var pw: Dictionary = pews[int(at["i"])]
		_named.append([n, String(n.state)])
		n.on_feet()
		n.p = at["p"]
		n.home = at["p"]
		n.h = float(pw["h"])
		n.still = true
		n.sync()
		n.state = "kebab"
		if n.vis != null:
			n.vis.visible = false
		_sit(n.look if n.look is Dictionary and not (n.look as Dictionary).is_empty() else n.look_data, at["p"], float(pw["h"]), float(pw["y"]))      # (as they came: the old women in their Sunday clothes)
	# the crowd: from the front back, the centre nave first
	for look in crowd_looks:
		var at := _free_place(d, taken, -1, randi_range(0, maxi(0, last_row - 2)))
		if at.is_empty():
			break
		var pw: Dictionary = pews[int(at["i"])]
		_sit(look, at["p"], float(pw["h"]), float(pw["y"]))
	Parts.merge_under(_holder)
	# Don Anselmo at the ambo, up on the chancel
	var pr = _priest()
	if pr != null:
		pr.on_feet()
		pr.p = d.ambo_spot
		pr.home = d.ambo_spot
		pr.h = float(d.ambo_h)
		pr.still = true
		pr.sync()
		pr.state = "kebab"
		pr.scene_idle = true
		_pinned = pr
		M.gente._hold(M.gente.PRIEST, d.ambo_spot)      # (his rounds leave him there: rondas.gd)
		G.escenas.pin_y(pr, float(d.level) + float(d.get_script().get_script_constant_map().get("PLAT", 0.48)))

## how many sit on this pew, SEAT_GAP apart, and where the k-th does (from the end by the aisle, as Pretil's places)
func places(d, i: int) -> int:
	var n: int = int(d.pews[i]["n"])
	if n < 2:
		return n
	var run: float = (d.pew_place(i, 0) as Vector2).distance_to(d.pew_place(i, n - 1))
	return floori(run / SEAT_GAP + 0.001) + 1

func place(d, i: int, k: int) -> Vector2:
	var a: Vector2 = d.pew_place(i, 0)
	var n: int = int(d.pews[i]["n"])
	if n < 2:
		return a
	var b: Vector2 = d.pew_place(i, n - 1)
	var run: float = a.distance_to(b)
	return a + (b - a).normalized() * minf(run, SEAT_GAP * float(k))

func _key(i: int, k: int) -> String:
	return "%d:%d" % [i, k]

## a free place: in the row wanted (or the nearest to it), else from `from_row` back; {i, p} or {}
func _free_place(d, taken: Dictionary, want_row: int, from_row: int) -> Dictionary:
	var pews: Array = d.pews
	var order: Array = range(pews.size())
	order.shuffle()
	if want_row >= 0:
		order.sort_custom(func(a, b): return absi(int(pews[a]["row"]) - want_row) < absi(int(pews[b]["row"]) - want_row))
	else:
		order.sort_custom(func(a, b): return _rank(pews[a], from_row) < _rank(pews[b], from_row))
	for i in order:
		var n: int = places(d, i)
		var ks: Array = range(n)
		ks.shuffle()
		for k in ks:
			if not taken.has(_key(i, k)):
				taken[_key(i, k)] = true
				return {"i": i, "p": place(d, i, k)}
	return {}

static func _rank(p: Dictionary, from_row: int) -> int:
	var r: int = int(p["row"])
	var side: int = 0 if String(p["block"]).begins_with("centro") else 6
	return (r - from_row if r >= from_row else 100 + from_row - r) + side

## a sat figure of this look, at this place, facing as the pew does
func _sit(look: Dictionary, at: Vector2, h: float, seat_y: float) -> void:
	var o: Dictionary = look.duplicate(true)
	o.erase("carro")
	var who = Chara.new()
	var fig: Node3D = who.sit(o, false)
	who.free()
	var hold := Node3D.new()
	hold.add_child(fig)
	_holder.add_child(hold)
	hold.global_position = Vector3(at.x, seat_y - SIT_DOWN, at.y)
	hold.rotation.y = h
	seated += 1
	sat_at.append(at)
	if measure:
		var bb := AABB()
		var first := true
		for mi in hold.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			bb = a if first else bb.merge(a)
			first = false
		widest = maxf(widest, bb.size.x)
		widths.append(bb.size.x)

func _neighbour_name() -> String:
	var key := "nombres_" + NEIGHBOUR_VOICE
	var pool = Loc.t(key)
	if pool is Array and not (pool as Array).is_empty():
		return String(pool[G._deal_name(key) % (pool as Array).size()])
	return ""

# ---------------- talk and shots ----------------
func _priest():
	var n = G.named.get(M.gente.PRIEST)
	return n if n != null and is_instance_valid(n) else null

func _name(n) -> String:
	return n.shown_name() if n != null else ""

func _voice(n) -> String:
	return String(n.voice) if n != null else "old_m"

func _say_key(who: String, key: String, voice: String, shots: Array, then: Callable) -> void:
	said.append(key)
	var pool: Array = Loc.t(key)
	var lines: Array = pool[0] if not pool.is_empty() and pool[0] is Array else pool
	G.escenas.talk(who, lines, voice, shots, then)

## one of Pretil's cameras ([from, looking at, fov]) as a shot of escenas.gd, drifting a little
func _shot(d, name: String, secs: float) -> Array:
	var s: Array = d.shots.get(name, [])
	if s.size() < 2:
		return _pew_shot(d)
	var from: Vector3 = s[0]
	var to: Vector3 = s[1]
	var drift: Vector3 = (to - from).normalized() * 0.35
	return [from, from + drift, to, to, secs]

## you and the one beside you, from the aisle before your pew
func _pew_shot(d) -> Array:
	var mine: Vector2 = _seat.get("p", d.in_spawn)
	var mid: Vector2 = (mine + _next) * 0.5
	var out_x: float = signf(_next.x - mine.x) if absf(_next.x - mine.x) > 0.01 else 1.0      # (the places go out from the aisle)
	var y: float = float(d.level)
	var cam := Vector3(mid.x - out_x * 0.2, y + PEW_SHOT_UP, mid.y + 3.4)       # (square on: the gap between the two seen)
	var look := Vector3(mid.x, y + 0.8, mid.y)
	return [cam, cam + Vector3(0.0, 0.0, -0.2), look, look, 4.0]

func _organ_play() -> void:
	if not ResourceLoader.exists(ORGAN):
		return
	_organ = AudioStreamPlayer.new()
	_organ.stream = load(ORGAN)
	_organ.volume_db = ORGAN_DB
	_organ.bus = "Master"
	G.add_child(_organ)
	_organ.play()

func _organ_stop() -> void:
	if _organ != null and is_instance_valid(_organ):
		_organ.queue_free()
	_organ = null
