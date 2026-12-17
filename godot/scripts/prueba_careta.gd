extends RefCounted
## The self-test of «Una careta pa'l Eusebio» (careta.gd), run from prueba_camunas.gd with `careta`:
##   python tools/run_tests.py camunas careta --timeout 1500        (`shots --window`: pictures, godot/shots/careta_*.png)
##   python tools/run_tests.py camunas careta alreves --timeout 1500    the other way round: out by bus from the
##       station's window (she waits at its door), home by car; the day's events left on; masks bought out of turn
## A story game after Juani, from Madridejos: Eusebio's call, Maruja fetched at her place, by car through the gate to
## Camuñas with her beside you; too late for the Pecados y Danzantes, then in time for them, the scene; the saffron
## hidden behind the church; a mask bought at the stall of the Pecado; back by bus (two tickets), she off the coach
## with you, and the mask given to Eusebio at his kiosk. The game's scene is built anew on each trip (as in
## prueba_viaje.gd, whose helpers it borrows): which leg this is comes in MapData.viaje.

const Viaje = preload("res://scripts/prueba_viaje.gd")
const BusEscena = preload("res://scripts/bus_escena.gd")
const MapaS = preload("res://scripts/viaje_mapa.gd")
const Creator = preload("res://scripts/creator.gd")

var T
var g
var pv                               # prueba_viaje.gd: its films, its settling, its drive through the gate

func run(t) -> void:
	T = t
	g = t.g
	pv = Viaje.new()
	pv.T = T
	pv.g = g
	var leg := int(MapData.viaje.get("test", 0))
	T.fails += int(MapData.viaje.get("fails", 0))
	print("careta: leg %d, in \"%s\" (from \"%s\")" % [leg, MapData.town, String(MapData.viaje.get("from", ""))])
	BusEscena.quick = 1.0 if T.shots else 3.0
	if g.careta == null:
		T._check(false, "the game has the errand's script (careta.gd) in \"%s\"" % MapData.town)
		return
	var other: bool = OS.get_cmdline_user_args().has("--alreves")
	match leg:
		0:
			if other:
				await _home_bus()
			else:
				await _home()
		1:
			if other:
				await _there_bus()
			else:
				await _there()
		_:
			if other:
				await _back_car()
			else:
				await _back()

## every talk on the screen heard out (and a mission offered, taken)
func _hear(take := false) -> void:
	for i in range(10):
		await T._frames(4)
		if g.dlg == null and not (g.menu.visible and g._choice.get("offer", false)):
			return
		await T._skip_dialog(take)

func _slate() -> String:
	return String(g.hud.obj_text.text)

func _toast() -> String:
	return String(g.hud.toast_label.get_parsed_text())

func _beside(n, at: Vector2) -> void:
	n.away = false
	n.visible = true
	n.p = at
	n.home = at
	n.sync()

# ---------------- Madridejos: the call, Maruja, the gate ----------------
func _home() -> void:
	var V = g.viaje
	MapData.viaje["notes"] = {"careta": true}
	MapData.viaje["prefix"] = Viaje.PREFIX
	g.save_prefix = Viaje.PREFIX
	for mode in [false, true]:
		g.chavisca = mode
		for i in range(3):
			if FileAccess.file_exists(g._slot_path(i)):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(g._slot_path(i)))
	g.chavisca = false
	g.slot = 0
	g.menu.close()
	g.start_game(g._idx("tbc"))
	await T._frames(20)
	g._dev_side("careta")
	g.stats["pc_on"] = true                      # (the P.C. are counted since the signatures, long before this)
	await T._frames(40)
	if g.eventos != null:
		g.eventos.set_paused(true)
	var C = g.careta
	var m = g.named.get("maruja")
	var e = g.named.get("eusebio")
	T._check(m != null and e != null and V != null and V.can_go("camunas"), "Maruja and Eusebio are in Madridejos, and Camuñas's map is with the game")
	if m == null or e == null:
		return
	var same := true
	for k in C.MARUJA:
		same = same and m.look_data.get(k) == C.MARUJA[k]
	for k in m.look_data:
		same = same and C.MARUJA.has(k)
	T._check(same, "Maruja is made in Camuñas with the look Madridejos gives her (%s)" % str(m.look_data))
	T._check(C.unlocked() and C.stage() == "pick" and m in g.marcas.givers() and g.player.p.distance_to(m.p) < 3.0 and C.visit().size() == 2,
		"the developer's jump: after Juani, Eusebio's call heard, Maruja has it for you (stage «%s», %.1f m from her)" % [C.stage(), g.player.p.distance_to(m.p)])
	var opt: int = int(C.OPT)
	T._check(String(Creator.OPTIONS[opt]["key"]) == "careta" and opt in Creator.WARDROBE_ONLY and opt in Creator.WARDROBE and int(Creator.NOTHING.get(opt, -1)) == 0
		and not (opt in Creator.TABS[0]) and not (opt in Creator.TABS[1]) and int(Creator.random()[opt]) == 0 and (Loc.t("c_names") as Array).size() == Creator.OPTIONS.size()
		and (Loc.t("c_values") as Array).size() == Creator.OPTIONS.size() and (Loc.t("c_values")[opt] as Array).size() == 4 and (C.masks_owned() as Array).is_empty(),
		"the mask is an option of the wardrobe alone, never the creator's (not on its pages, never at random), named in the texts, and none is yours to begin with")
	# Even if a clothes shop requests the mask section, no sale is possible in Madridejos.
	var before_money: int = g.money
	var before_mask: int = g.look_sel[opt]
	var before_shop = g.shop_ropa
	g.shop_ropa = {"opt":opt,"who":g.tiendas_ropa.clerks.get("disfraces"),"prices":C.PRICES}
	var blocked: bool = g.ropa_for_sale().is_empty()
	for idx in C.PRICES:
		g.look_sel[opt] = idx
		g._shop_buy()
	g.shop_ropa = before_shop
	g.look_sel[opt] = before_mask
	T._check(blocked and g.money == before_money and C.masks_owned().is_empty(), "Madridejos cannot list or sell any of the three Camunas masks")
	# his call: a morning after Juani, your hands free
	for i in range(3):                           # (whoever else is on the line first)
		if g.phone_call == null:
			break
		g._answer_call()
		await _hear()
		await T._frames(20)
	g.stats.erase("careta_called")
	g.set_time(11.0)
	C._rung = false
	C._t = 0.0
	await T._frames(50)
	var quiet: bool = C.stage() == "wait" and g.phone_call == null and not g.llamadas.pending("eusebio")
	g.set_time(8.0)
	C._t = 0.0
	for i in range(400):
		await T._frames(1)
		if g.phone_call != null:
			break
	var rang: bool = g.phone_call != null and String(g.phone_call.get("npc", "")) == "eusebio"
	if rang:
		g._answer_call()
		await T._frames(2)
		var first := String(g.dlg["lines"][0]) if g.dlg != null else ""
		await _hear()
		T._check(first == String(Loc.t("careta_call")[0]), "he says who he is and why he cannot go («%s»)" % first)
	await T._frames(10)
	T._check(quiet and rang and C.stage() == "pick" and g.phone_call == null and _toast().contains(Loc.t("log_careta_pick")),
		"Eusebio rings in the morning (not at eleven: %s; at eight: %s), says it and hangs up: Maruja waits for you (stage «%s», on the line %s)" % [str(quiet), str(rang), C.stage(), str(g.phone_call.get("npc") if g.phone_call != null else "nobody")])
	# a day she said it was too late, back home without having seen them: another morning
	g.stats["careta_on"] = true
	g.stats["careta_tarde"] = int(g.day_n)
	C.landed()
	await T._frames(5)
	T._check(C.stage() == "pick" and not g.stats.has("careta_tarde") and _toast().contains(Loc.t("t_careta_manana")),
		"back in Madridejos without having seen the Pecados, she goes home and it is asked of her again another morning («%s»)" % Loc.t("t_careta_manana"))
	# too late in the day she will not set off
	g.player.p = m.p + Vector2(1.4, 0.0)
	g.player.sync()
	g.set_time(13.0)
	await T._frames(10)
	g.talk_to(m)
	await T._frames(3)
	var late_line := String(g.dlg["lines"][0]) if g.dlg != null else ""
	await _hear()
	T._check(late_line == String(Loc.t("careta_m_hora")[0]) and C.stage() == "pick" and g.side == null, "at one o'clock she will not set off («%s»)" % late_line)
	# in the morning she does: the offer, taken
	g.set_time(9.0)
	g.money = 100
	await T._frames(10)
	g.talk_to(m)
	await _hear(true)
	await _hear()
	await T._frames(20)
	T._check(C.stage() == "ir" and C.active() and String(g.side.get("who", "")) == "maruja" and bool(g.stats.get("careta_on", false)) and _slate() == String(Loc.t("obj_careta_ir")),
		"she tells you, you take it and she is with you: the slate sends you to Camuñas («%s»)" % _slate())
	T._check(V.blocked() == "" and int(V.fare()) == 2 * int(V.FARE) and not (C.gossip() as Array).is_empty(),
		"this errand may leave the town (blocked: «%s»), and the bus is two tickets (%d €)" % [V.blocked(), int(V.fare())])
	g.side = {"id": "otra", "stage": "", "who": ""}
	var other: String = V.blocked()
	g.side = {"id": "careta", "stage": "ir", "who": "maruja"}
	T._check(other == "t_zona_no", "any other errand still may not («%s»)" % other)
	# the ticket window sells the two
	var label_ok := false
	for o in g.autobuses._far_opts(null, "play"):
		label_ok = label_ok or String(o[0]) == Loc.t("bus_a_camunas") % int(V.fare())
	T._check(label_ok, "the ticket seller's price for Camuñas is for the two of you (%d €)" % int(V.fare()))
	# she comes after you on foot, and gets into the car with you
	var from: Vector2 = g.player.p
	var way: Vector2 = (g._pavement(from + Vector2(9.0, 0.0)) as Vector2)
	g.player.p = way
	g.player.sync()
	for i in range(240):
		await T._frames(1)
		if m.p.distance_to(g.player.p) < 2.6:
			break
	var came: float = m.p.distance_to(g.player.p)
	var car = g.paca_car
	car.place(g.player.p + Vector2(0.0, 3.0), 0.0)
	car.set_speed(Vector2.ZERO)
	await T._frames(5)
	g._enter_car(car)
	await T._frames(30)
	var sat: bool = m.away and not (car.riders[1] as Dictionary).is_empty()
	g._exit_car()
	await T._frames(30)
	var out_again: bool = not m.away and m.visible and (car.riders[1] as Dictionary).is_empty() and m.p.distance_to(g.player.p) < 6.0
	T._check(came < 3.0 and sat and out_again, "she walks after you (%.1f m behind), sits beside you in the car (%s) and gets out when you do (%s)" % [came, str(sat), str(out_again)])
	if T.shots:
		g.cam_yaw = g.player.h + PI * 0.8
		await T._frames(20)
		await T._shot("careta_1_maruja")
	# by car through the gate, she in it
	g.set_time(13.9)                             # (they will be gone when you get there: the late morning first)
	g._save(g.save_si)
	pv._next(1)
	if await pv._drive_through(car, 80.0, 0.8):
		await pv._wait_gone()

# ---------------- Camuñas: the Pecados, the saffron, the stall ----------------
func _there() -> void:
	var V = g.viaje
	var C = g.careta
	await pv._settle()
	var m = C.her()
	var car = g.in_car
	T._check(MapData.town == "camunas" and V.visiting() and V.story_visit() and g.chavisca and C.unlocked() and C.stage() == "ir" and m != null
		and car != null and m.away and not (car.riders[1] as Dictionary).is_empty(),
		"through the gate you are in Camuñas on a story's visit, the errand with you (stage «%s») and Maruja beside you in the car" % C.stage())
	var mp: Dictionary = MapaS.diario.back() if not MapaS.diario.is_empty() else {}
	T._check(int(mp.get("dice", 0)) >= 3 and bool(mp.get("pintado", false)), "on the trip's map she had her say (%d things)" % int(mp.get("dice", 0)))
	if m == null:
		return
	T._check(C.seller != null and is_instance_valid(C.seller) and C.stall != null and C.stall_at != Vector2.INF and not g.named.has(C.SELLER)
		and C.seller.shown_name() == Loc.t("n_pecado_caretas") and C.seller.get_meta("fiesta", {}).get("careta") != null,
		"the stall of masks stands by the clock's square, a masked Pecado behind it, nobody with a name of his own («%s»)" % (C.seller.shown_name() if C.seller != null else "-"))
	var pc = g.pecados
	var pz = pc.pz
	T._check(pc.on and not pc.present(float(g.clock)) and _slate() == String(Loc.t("obj_careta_manana")), "at ten to two the Pecados are gone, and the slate says so («%s»)" % _slate())
	# too late: she says it, once
	car.set_speed(Vector2.ZERO)
	g._exit_car()
	await T._frames(10)
	var spot: Vector2 = pz._m(-14.0, 7.0)
	g.player.p = spot
	g.player.sync()
	_beside(m, spot + Vector2(1.0, 0.0))
	C._t = 0.0
	for i in range(200):
		await T._frames(1)
		if g.dlg != null:
			break
	var late := String(g.dlg["lines"][0]) if g.dlg != null else ""
	await _hear()
	T._check(late == String(Loc.t("careta_tarde")[0]) and int(g.stats.get("careta_tarde", -1)) == int(g.day_n) and C.stage() == "ir",
		"in the square, too late, she says «%s», and the day is kept" % late)
	await T._frames(80)
	T._check(g.dlg == null, "and she does not say it again while you stand there")
	# the saffron hidden behind the church
	var fl := {}
	for f in g.flowers:
		if String(f.get("id", "")) == "camunas_iglesia":
			fl = f
	var ch = g.world.get("cam_iglesia")
	var behind := false
	if not fl.is_empty() and ch != null:
		var loc3: Vector3 = ch.to_local(MapData.at(fl["p"], 0.0))
		behind = loc3.x < 0.0 and (fl["node"] as Node3D).is_visible_in_tree() and not bool(fl.get("gone", false))
		print("careta: the saffron at (%.1f, %.1f), in the church's own frame (%.1f, %.1f), %.0f m from the square's middle" % [fl["p"].x, fl["p"].y, loc3.x, loc3.z, (fl["p"] as Vector2).distance_to(pz._m(-20.0, 0.0))])
	T._check(g.flowers.size() == 1 and behind and g.hidden_saffron()[1] == 1, "one saffron is hidden in Camuñas, behind its church (west of its walls), there for a story's game to find")
	var had: int = int(g.saffron)
	if not fl.is_empty():
		g.player.p = fl["p"]
		g.player.sync()
		_beside(m, (fl["p"] as Vector2) + Vector2(1.2, 0.0))
		for i in range(120):
			await T._frames(1)
			if bool(fl.get("gone", false)):
				break
		if T.shots:
			await T._shot("careta_2_azafran")
	T._check(int(g.saffron) == had + 1 and "camunas_iglesia" in (g.stats.get("saffron_hidden", []) as Array), "walked over, it is yours (%d), and kept as found" % int(g.saffron))
	# another morning, in time: the scene
	g.weekday = (int(g.weekday) + 1) % 7
	g.day_n = int(g.day_n) + 1
	g.set_time(10.0)
	C._hint_t = 0.0
	C._t = 0.0
	await T._frames(45)
	var slate_on: String = _slate()              # (read away from the square: by it, the scene starts at once)
	g.player.p = spot
	g.player.sync()
	_beside(m, spot + Vector2(1.0, 0.0))
	C._t = 0.0
	for i in range(300):
		await T._frames(1)
		if g.escenas.on and g.dlg != null:
			break
	var scene: bool = g.escenas.on and g.dlg != null and String(g.dlg["lines"][0]) == String(Loc.t("careta_baile")[0])
	var seen_them := 0
	for i in range(8):
		var w: Vector2 = pc.where(i, float(g.clock))
		if w != Vector2.INF and w.distance_to(g.player.p) < 60.0:
			seen_them += 1
	if T.shots and scene:
		await T._frames(60)
		await T._shot("careta_3_pecados")
	await _hear()
	await T._frames(30)
	T._check(slate_on == String(Loc.t("obj_careta_ver")) and scene and seen_them >= 4 and not g.escenas.on and not g.cine_lock and bool(g.stats.get("careta_visto", false))
		and not g.stats.has("careta_tarde") and C.stage() == "careta" and _slate() == String(Loc.t("obj_careta_careta")),
		"the next morning at ten the Pecados y Danzantes are out (%d of them near; slate «%s») and the scene of them plays in her words (%s); then she wants the mask («%s», stage «%s», seen %s, scene on %s, locked %s)" % [seen_them, slate_on, str(scene), _slate(), C.stage(), str(g.stats.get("careta_visto", false)), str(g.escenas.on), str(g.cine_lock)])
	# the stall: three masks, each at its price; the dear one bought and worn
	var s = C.seller
	T._check(C.sells_masks(s) and not C.sells_masks(m), "only the Pecado at the Camunas stall can sell masks")
	g.money = 20
	g.player.p = (s.p as Vector2) + Vector2(sin(s.h), cos(s.h)) * 2.2
	g.player.sync()
	_beside(m, g.player.p + Vector2(cos(s.h), -sin(s.h)) * 1.2)
	await T._frames(10)
	if T.shots:                                  # (the stall and its Pecado, from before it)
		g.player.h = atan2(-sin(s.h), -cos(s.h))
		g.player.sync()
		g.cam_yaw = g.player.h
		await T._frames(30)
		await T._shot("careta_8_el_puesto")
	g.look_sel[12] = 1                           # (glasses and a beard on: under a mask neither is drawn)
	g.look_sel[8] = 1
	g._apply_look()
	g.talk_to(s)
	await T._frames(30)
	var open: bool = g.phase == "armario" and g.shop_ropa != null and g._so() == int(C.OPT)
	var sale: Array = g.ropa_for_sale() if open else []
	T._check(open and sale == [1, 2, 3] and g._shop_price(1) == 15 and g._shop_price(2) == 15 and g._shop_price(3) == 30 and int(g.look_sel[C.OPT]) == 1,
		"talking to the Pecado opens his stall: three masks at 15, 15 and 30 €, the first tried on (%s)" % str(sale))
	if not open:
		return
	g._shop_input("pick_2")
	await T._frames(4)
	g._shop_input("accept")
	await T._frames(4)
	var poor: bool = g.money == 20 and (C.masks_owned() as Array).is_empty()
	g.money = 50
	g._shop_input("accept")
	await T._frames(20)
	var lk: Dictionary = g.player.look
	var worn = g.player.neck.get_node_or_null("careta")
	var bought: bool = g.money == 20 and (C.masks_owned() as Array) == [3] and String(lk.get("careta", "")) == "cerdo" and worn != null
	if T.shots:
		await T._frames(40)
		await T._shot("careta_4_puesto")
	g._shop_input("back")
	await T._frames(20)
	await _hear()
	await T._frames(10)
	T._check(poor and bought and g.phase in ["play", "free"] and int(g.look_sel[C.OPT]) == 3 and int(g.stats.get("careta_cual", 0)) == 3 and C.stage() == "volver"
		and _slate() == String(Loc.t("obj_careta_volver_c")),
		"with 20 € the Pecado Mayor's is not sold (%s); with 50 it is (%s): yours, on you out of the stall, and the one for Eusebio («%s»)" % [str(poor), str(bought), _slate()])
	T._check(g.player.neck.get_node_or_null("careta") != null and int(Creator.look(g.look_sel)["glasses"]) != 0, "the mask is on your face; your glasses are still yours under it")
	if T.shots:
		g.cam_yaw = g.player.h + PI
		await T._frames(30)
		await T._shot("careta_5_puesta")
		var hat0: int = int(g.look_sel[0])       # (each of the three with a straw hat chosen: a mask takes the hat off)
		g.look_sel[0] = 2
		for v in [1, 2, 3]:
			g.look_sel[C.OPT] = v
			g._apply_look()
			await T._frames(20)
			await T._shot("careta_9_gorro_%d" % v)
		g.look_sel[0] = hat0
		g.look_sel[C.OPT] = 3
		g._apply_look()
	# the visit's save: the story's, with what this errand may bring back and nothing else
	g._save(g.save_si)
	await T._frames(5)
	var d: Dictionary = pv._file(false)
	var st: Dictionary = d.get("stats", {})
	var left: Dictionary = JSON.parse_string(JSON.stringify(V.wrote))
	var lst: Dictionary = left.get("stats", {})
	var odd: Array = []
	for k in pv._diff(lst, st):
		if not (String(k) in V.ALLOW_STATS) and not String(k).begins_with(V.ALLOW_PRE):
			odd.append(k)
	var top: Array = pv._diff(left, d).filter(func(k): return not (k in (V.ALLOW as Array) + ["town", "at", "car", "stats", "saffron", "look"]))
	T._check(String(d.get("town", "")) == "camunas" and odd.is_empty() and top.is_empty() and int(st.get("careta_cual", 0)) == 3 and bool(st.get("careta_visto", false))
		and 3.0 in ((st.get("armario", {}) as Dictionary).get(str(C.OPT), []) as Array) and "camunas_iglesia" in (st.get("saffron_hidden", []) as Array)
		and int(d.get("saffron", 0)) == had + 1 and int((d.get("look", []) as Array)[C.OPT]) == 3 and int(d.get("si", -1)) == int(left.get("si", -2)),
		"the save is still the story's, with the errand's step, the mask in the wardrobe and on you, and the saffron found (other changes: %s %s)" % [str(odd), str(top)])
	# back by bus: two tickets, and she gets on with you
	var stop: Dictionary = V.Paradas.stops[0]
	g.player.p = stop["p"]
	g.player.h = float(stop["h"])
	g.player.sync()
	_beside(m, (stop["p"] as Vector2) + Vector2(1.0, 0.0))
	await T._frames(100)
	g.money = 5
	var short: bool = not V.go() and not V.going and g._ask == null
	g.money = 40
	MapData.viaje["test"] = 2
	# an autosave due and held back by the coach's scene (the Realme, 14 Dec 2026: it fell between the trip's save and the
	# town going, said Camuñas again, and Madridejos sent you straight back there): it must not write over the trip's save
	g.autosave_test = true
	g._auto_due = true
	g.interact()
	await T._frames(4)
	if g._ask != null:
		g._ask_pick(0)
	var sc = BusEscena.of(g)
	var with_her := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 30000:
		await T._frames(1)
		if sc.on and sc._mate == m:
			with_her = true
		if sc.on and sc._ending:
			break
	T._check(short and with_her and V.going and g.money == 40 - 2 * int(V.FARE) and not m.visible,
		"at the shelter the bus back is two tickets (not with 5 €: %s; %d € left) and she gets on the coach after you (with her %s, going %s, she is seen %s)" % [str(short), g.money, str(with_her), str(V.going), str(m.visible)])
	pv._next(2)                                  # (what failed so far goes with the game to the next leg)
	if V.going:
		await pv._wait_gone()

# ---------------- Madridejos again: off the coach, the kiosk ----------------
func _back() -> void:
	var V = g.viaje
	var C = g.careta
	var sc = BusEscena.of(g)
	var m = g.named.get("maruja")
	var e = g.named.get("eusebio")
	var mate := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000 and not (sc.played > 0 and not sc.on):
		await T._frames(1)
		mate = mate or (sc.on and sc._mate != null and sc._mate == m)
	await pv._settle()
	if g.eventos != null:
		g.eventos.set_paused(true)
	T._check(m != null and e != null, "Madridejos has Maruja and Eusebio")
	if m == null or e == null:
		return
	await T._frames(30)
	var kept = g._load_slot(int(g.slot))
	T._check(String(V.wrote.get("town", "")) == String(V.HOME) and kept is Dictionary and String((kept as Dictionary).get("town", V.HOME)) == String(V.HOME) and not V.written,
		"the trip's save said Madridejos and no autosave due on the coach wrote Camuñas over it (the trip left «%s», the slot says «%s»); here the game saves again (%s)" % [String(V.wrote.get("town", "?")), String((kept as Dictionary).get("town", "none")) if kept is Dictionary else "no save", str(not V.written)])
	T._check(MapData.town == "" and not V.visiting() and not g.chavisca and V.arrived == "bus" and mate and C.stage() == "volver" and m.visible and not m.away
		and m.p.distance_to(g.player.p) < 4.0 and g.money == 40 - 2 * int(V.FARE),
		"the coach sets the two of you down at Madridejos's station: the story's game again, she beside you (%.1f m), the errand at its last step (%s)" % [m.p.distance_to(g.player.p), C.stage()])
	T._check(int(g.look_sel[C.OPT]) == 3 and g.player.neck.get_node_or_null("careta") != null and (C.masks_owned() as Array) == [3]
		and "camunas_iglesia" in (g.stats.get("saffron_hidden", []) as Array) and g.hidden_saffron()[1] > 1,
		"what Camuñas gave came home: the mask on you and in your wardrobe, the saffron found there (Madridejos counts its own hidden ones: %s)" % str(g.hidden_saffron()))
	await T._frames(60)
	T._check(C.active() and _slate() == String(Loc.t("obj_careta_volver")) and e in g.marcas.givers(), "the errand takes its place again: the slate sends you to the kiosk («%s»), Eusebio has it for you" % _slate())
	if T.shots:
		g.cam_yaw = g.player.h + PI * 0.8
		await T._frames(20)
		await T._shot("careta_6_estacion")
	# at the kiosk without her: not yet
	g.rondas.bring_home(e)
	await T._frames(5)
	g.player.p = (g._pavement(e.p) as Vector2) if e.p.distance_to(g._pavement(e.p)) > 0.6 else e.p + Vector2(1.4, 0.0)
	g.player.sync()
	_beside(m, g.player.p + Vector2(60.0, 0.0))
	g.talk_to(e)
	await T._frames(3)
	var alone := String(g.dlg["lines"][0]) if g.dlg != null else ""
	await _hear()
	T._check(alone == String(Loc.t("careta_eus_sola")) and not C.done(), "without Maruja there is no handing it over («%s»)" % alone)
	# with her: he takes it and puts it on
	_beside(m, g.player.p + Vector2(1.2, 0.6))
	var pc0: int = int(g.pc)
	g.talk_to(e)
	await T._frames(3)
	var end_line := String(g.dlg["lines"][0]) if g.dlg != null else ""
	await _hear()
	await _hear()
	await T._frames(30)
	var on_him = e.neck.get_node_or_null("careta")
	if T.shots:                                  # (his face, you a step aside)
		var front := Vector2(sin(e.h), cos(e.h))
		g.player.p = (e.p as Vector2) + front * 2.4 + Vector2(front.y, -front.x) * 1.3
		g.player.sync()
		_beside(m, (e.p as Vector2) + front * 2.4 - Vector2(front.y, -front.x) * 1.6)
		g.cam_yaw = atan2(-front.x, -front.y)
		await T._frames(30)
		await T._shot("careta_7_eusebio")
	T._check(end_line == String(Loc.t("careta_fin")[0]) and C.done() and C.stage() == "done" and g.side == null and int(g.pc) == pc0 + int(C.PC) and on_him != null
		and not g.stats.has("careta_on") and not (e in g.marcas.givers()) and not (m in g.marcas.givers()),
		"with her beside you he takes it («%s»), puts it on, and the mission is done: +%d P.C., nothing more asked (done %s, stage «%s», side %s, P.C. %d → %d, on him %s, careta_on %s, givers: he %s, she %s; talk on %s)" % [end_line, int(C.PC), str(C.done()), C.stage(), str(g.side), pc0, int(g.pc), str(on_him), str(g.stats.has("careta_on")), str(e in g.marcas.givers()), str(m in g.marcas.givers()), str(g.dlg != null)])
	g.day_n = int(g.day_n) + 1
	C._t = 0.0
	await T._frames(40)
	T._check(e.neck.get_node_or_null("careta") == null or (e.neck.get_node_or_null("careta") as Node).is_queued_for_deletion(), "the next day he has it off again")
	var d: Dictionary = pv._file(false)
	T._check(bool((d.get("stats", {}) as Dictionary).get("careta_done", false)) and not d.has("town"), "and the save says so, Madridejos's own again")
	var R = g.registro()
	var row: Dictionary = R.una("careta")
	T._check(not row.is_empty() and R.hecha(row) and String(row.get("script", "")) == "careta", "the missions' register has it, done")

# ---------------- the other way round (`alreves`): out by bus from the station's window, home by car ----------------
func _home_bus() -> void:
	var V = g.viaje
	MapData.viaje["notes"] = {"careta": true}
	MapData.viaje["prefix"] = Viaje.PREFIX
	g.save_prefix = Viaje.PREFIX
	for mode in [false, true]:
		g.chavisca = mode
		for i in range(3):
			if FileAccess.file_exists(g._slot_path(i)):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(g._slot_path(i)))
	g.chavisca = false
	g.slot = 0
	g.menu.close()
	g.start_game(g._idx("tbc"))
	await T._frames(20)
	g._dev_side("careta")
	g.stats["pc_on"] = true
	await T._frames(40)                          # (the day's events go on: a Tuesday, El Mercao' all day)
	var C = g.careta
	var m = g.named.get("maruja")
	T._check(m != null and C.stage() == "pick", "Maruja has it for you (stage «%s»)" % C.stage())
	if m == null:
		return
	for i in range(3):
		if g.phone_call == null:
			break
		g._answer_call()
		await _hear()
		await T._frames(20)
	g.set_time(9.0)
	g.money = 100
	g.player.p = m.p + Vector2(1.4, 0.0)
	g.player.sync()
	await T._frames(10)
	g.talk_to(m)
	await _hear(true)
	await _hear()
	await T._frames(20)
	g.player.p = (g._pavement(g.player.p + Vector2(9.0, 0.0)) as Vector2)
	g.player.sync()
	var far := 0.0
	for i in range(420):                         # (seven seconds of the town going about its day)
		await T._frames(1)
		if i > 240:
			far = maxf(far, m.p.distance_to(g.player.p))
	T._check(C.stage() == "ir" and far < 3.5 and not m.away and m.visible and g.rondas.wanted(m) and (g.eventos == null or not g.eventos.paused),
		"with the day's events on she is yours: beside you (%.1f m at most) and nobody else's" % far)
	# the station: she waits at its door, the window sells the two tickets
	var es = g.world.get("estacion")
	var d = es.dentro
	g.taquilla._t = 0.0
	g.taquilla.tick(0.1)
	g.player.p = d.door_out
	g.player.sync()
	_beside(m, (d.door_out as Vector2) + Vector2(1.2, 0.0))
	await T._frames(10)
	g._use_door(true, d)
	await T._frames(60)
	var waits: bool = bool(g.indoors) and m.p.distance_to(d.door_out) < 3.0 and not m.away
	g.player.p = d.client_spot
	g.player.h = d.client_h
	g.player.sync()
	g.taquilla._t = 0.0
	g.taquilla.tick(0.1)
	await T._frames(4)
	g.talk_to(g.taquilla.n)
	await T._frames(3)
	var first: Array = g._ask["options"] if g._ask != null else []
	for i in range(first.size()):
		if String(first[i][0]) == Loc.t("bus_afuera"):
			g._ask_pick(i)
			break
	await T._frames(4)
	var opts: Array = g._ask["options"] if g._ask != null else []
	var pick := -1
	for i in range(opts.size()):
		if String(opts[i][0]) == Loc.t("bus_a_camunas") % int(V.fare()):
			pick = i
	T._check(waits and pick >= 0 and int(V.fare()) == 2 * int(V.FARE),
		"in the station's hall she waits at the door (%s, %.1f m from it) and the window sells Camuñas for the two of you (%s)" % [str(waits), m.p.distance_to(d.door_out), str(opts.map(func(o): return o[0]))])
	if pick < 0:
		return
	MapData.viaje["test"] = 1
	g._ask_pick(pick)
	await T._frames(3)
	await T._skip_dialog(false)
	var sc = BusEscena.of(g)
	var with_her := false
	var seen_on := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 40000:
		await T._frames(1)
		if sc.on and sc._mate == m:
			with_her = true
			seen_on = seen_on or (m.visible and not m.away)
		if sc.on and sc._ending:
			break
	T._check(with_her and seen_on and g.money == 100 - 2 * int(V.FARE) and not m.visible and m.away and String(sc.kind) == "sube_estacion",
		"the tickets bought (%d € left), the coach comes into its bay and she gets on after you («%s»: with her %s, seen walking %s, still seen %s)" % [g.money, String(sc.kind), str(with_her), str(seen_on), str(m.visible)])
	pv._next(1)
	await pv._wait_gone()                        # (to black, and the trip: the next leg's test takes over)

func _stall(C, m) -> bool:
	var s = C.seller
	g.player.p = (s.p as Vector2) + Vector2(sin(s.h), cos(s.h)) * 2.2
	g.player.sync()
	_beside(m, g.player.p + Vector2(cos(s.h), -sin(s.h)) * 1.2)
	await T._frames(10)
	g.talk_to(s)
	await T._frames(30)
	return g.phase == "armario" and g.shop_ropa != null

func _stall_shut() -> void:
	g._shop_input("back")
	await T._frames(20)
	await _hear()
	await T._frames(10)

func _there_bus() -> void:
	var V = g.viaje
	var C = g.careta
	var sc = BusEscena.of(g)
	var mate := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 20000 and not (sc.played > 0 and not sc.on):
		await T._frames(1)
		mate = mate or (sc.on and sc._mate != null and sc._mate == C.her())
	await pv._settle()
	var m = C.her()
	T._check(MapData.town == "camunas" and V.story_visit() and V.arrived == "bus" and mate and m != null and m.visible and not m.away
		and m.p.distance_to(g.player.p) < 4.0 and C.stage() == "ir" and g.money == 100 - 2 * int(V.FARE),
		"the coach sets the two of you down at Camuñas's shelter: she beside you (%.1f m), the errand with you (stage «%s», %d €)" % [m.p.distance_to(g.player.p) if m != null else -1.0, C.stage(), g.money])
	if m == null or C.seller == null:
		return
	var pz = g.pecados.pz
	# a mask bought before she has seen them is yours, not Eusebio's: the errand does not skip its scene
	g.set_time(9.0)
	g.money = 60
	var open0: bool = await _stall(C, m)
	if open0:
		g._shop_input("accept")
		await T._frames(20)
		await _stall_shut()
	T._check(open0 and (C.masks_owned() as Array) == [1] and g.money == 45 and C.stage() == "ir" and int(g.stats.get("careta_cual", 0)) == 0,
		"a mask bought before the Pecados are seen is yours alone: the errand is where it was (stage «%s», yours %s, %d €)" % [C.stage(), str(C.masks_owned()), g.money])
	# before half past nine she says they are not out yet; at ten, the scene, clear of the stall
	var spot: Vector2 = C.stall_at + pz.along * 0.5 - (C.stall_at - pz._m((C.stall_at - (pz._m(0.0, 0.0) as Vector2)).dot(pz.along), 0.0)).normalized() * 1.6
	g.player.p = spot
	g.player.sync()
	_beside(m, spot + pz.along * 1.0)
	C._t = 0.0
	await T._frames(90)
	var early: bool = not g.escenas.on and C.stage() == "ir" and C._said == "careta_pronto"
	g.set_time(10.0)
	C._t = 0.0
	for i in range(300):
		await T._frames(1)
		if g.escenas.on and g.dlg != null:
			break
	var scene: bool = g.escenas.on and g.dlg != null
	var clear: float = minf(g.player.p.distance_to(C.stall_at), m.p.distance_to(C.stall_at))
	var joke := ""
	if scene:
		for l in g.dlg["lines"]:
			if String(l).contains("asalvajaos"):
				joke = String(l)
	await _hear()
	await T._frames(30)
	T._check(early and scene and clear > 1.8 and joke != "" and not joke.contains("{") and not joke.contains("|") and C.stage() == "careta",
		"too early she says so (%s); at ten, stood right by the stall, the scene puts you both clear of it (%.1f m) and its words come out whole («%s»)" % [str(early), clear, joke])
	# the stall looked at and nothing bought: still to buy; another bought: that one is Eusebio's
	var open1: bool = await _stall(C, m)
	if open1:
		await _stall_shut()
	var still: bool = open1 and C.stage() == "careta" and int(g.stats.get("careta_cual", 0)) == 0
	var open2: bool = await _stall(C, m)
	if open2:
		g._shop_input("pick_1")
		await T._frames(4)
		g._shop_input("accept")
		await T._frames(20)
		await _stall_shut()
	T._check(still and open2 and (C.masks_owned() as Array) == [1, 2] and g.money == 30 and C.stage() == "volver" and int(g.stats.get("careta_cual", 0)) == 2 and int(g.look_sel[C.OPT]) == 2,
		"looking and not buying leaves it to buy (%s); the second one bought is Eusebio's (stage «%s», his the %d, yours %s, %d €)" % [str(still), C.stage(), int(g.stats.get("careta_cual", 0)), str(C.masks_owned()), g.money])
	# home by car: any car of the town, she in it
	var car = null
	for c in g.cars:
		if c != null and is_instance_valid(c) and String(c.kind) in ["z15", "cuatrolatas"]:
			car = c
			break
	T._check(car != null, "Camuñas has a car to go home in (%d cars)" % g.cars.size())
	if car == null:
		return
	g._save(g.save_si)
	pv._next(2)
	if await pv._drive_through(car, 80.0, 0.8):
		await pv._wait_gone()

func _back_car() -> void:
	var V = g.viaje
	var C = g.careta
	await pv._settle()
	var m = g.named.get("maruja")
	var e = g.named.get("eusebio")
	var car = g.in_car
	T._check(m != null and e != null and MapData.town == "" and not V.visiting() and not g.chavisca and V.arrived == "car" and C.stage() == "volver"
		and car != null and m.away and not (car.riders[1] as Dictionary).is_empty(),
		"through Camuñas's gate you are on Madridejos's Autovía again, the story's game, she beside you in the car (stage «%s», arrived by %s)" % [C.stage(), V.arrived])
	if m == null or e == null or car == null:
		return
	car.set_speed(Vector2.ZERO)
	g._exit_car()
	await T._frames(30)
	T._check(not m.away and m.visible and m.p.distance_to(g.player.p) < 6.0 and (C.masks_owned() as Array) == [1, 2] and int(g.look_sel[C.OPT]) == 2,
		"out of the car she is beside you (%.1f m); both masks came home, the second on you" % m.p.distance_to(g.player.p))
	g.rondas.bring_home(e)
	await T._frames(5)
	g.player.p = (g._pavement(e.p) as Vector2) if e.p.distance_to(g._pavement(e.p)) > 0.6 else e.p + Vector2(1.4, 0.0)
	g.player.sync()
	_beside(m, g.player.p + Vector2(1.2, 0.6))
	var pc0: int = int(g.pc)
	await T._frames(120)                         # (the day's events on: neither is taken from the kiosk meanwhile)
	var both: bool = m.p.distance_to(g.player.p) < 4.0 and e.p.distance_to(g.player.p) < 4.0
	g.talk_to(e)
	await T._frames(3)
	await _hear()
	await _hear()
	await T._frames(30)
	T._check(both and C.done() and g.side == null and int(g.pc) == pc0 + int(C.PC) and e.neck.get_node_or_null("careta") != null and (C.masks_owned() as Array) == [1, 2] and not g.rondas.wanted(m),
		"at the kiosk with her (both by you: %s) he takes the second mask and puts it on: done, +%d P.C., your two masks still yours, and she is the town's again" % [str(both), int(C.PC)])
