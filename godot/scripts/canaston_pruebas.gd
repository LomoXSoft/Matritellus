extends RefCounted
## The checks of CANASTÓN (canaston.gd), the basketball machine of the Recress: tools/run_tests.py canaston (add
## --window for the pictures: godot/shots/canaston_*.png). The buttons go in through viewport.push_input, as a
## player's would: the action as the phone's «Tirar» sends it (an InputEventAction), the pad's A, keyboard Enter.

var suite
var g
var C
var pictures := false

func check(ok: bool, message: String) -> void:
	suite._check(ok, message)

func frame() -> void:
	await g.get_tree().process_frame

func push(e: InputEvent, down: bool) -> void:
	var ev := e.duplicate() as InputEvent
	ev.set("pressed", down)
	g.get_viewport().push_input(ev)

func tap(e: InputEvent) -> void:
	push(e, true)
	await frame()
	push(e, false)
	await frame()

func key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	return e

func pad(b: int) -> InputEvent:
	return Controls._pad(b)

func act(name: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = name
	e.strength = 1.0
	return e

## until it is so, at most `n` frames
func until(f: Callable, n := 600) -> bool:
	for i in range(n):
		if f.call():
			return true
		await frame()
	return f.call()

## a throw as a player makes it: wait for the ball sliding to be `off` m beside where the hoop will be, press the
## action, hold it while the bar climbs to `want` (or, `falling`, comes back down to it), let go; the ball thrown
var aim_missed := false
func throw_at(off: float, want: float, falling := false) -> Dictionary:
	aim_missed = false
	await until(func(): return C.shot_state == "aim", 240)
	var hold: float = (want if not falling else 2.0 - want) * C.POWER_PERIOD / 2.0
	var ok: bool = await until(func(): return absf(C.aim_x - (C.hoop_at(C.clock + hold + C.FLIGHT) + off)) < 0.018, 900)
	aim_missed = not ok
	var e := act("interact")
	push(e, true)
	await frame()
	if falling:
		await until(func(): return C.power_phase > 0.5 and C.power <= want + 0.012, 240)
	else:
		await until(func(): return C.power >= want - 0.012, 240)
	push(e, false)
	await frame()
	return C.balls[-1] if not C.balls.is_empty() else {}

func landed(b: Dictionary) -> bool:
	return await until(func(): return b.get("scored", false), 300)

func run(s) -> void:
	suite = s
	g = s.g
	C = g.canaston
	pictures = s.shots
	g.save_prefix = ProjectSettings.globalize_path("res://../logs/canaston_prueba_")      # (no save of the test on the real slots)
	g.menu.close()
	g.start_game(g._idx("alberto"))
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	var hall = g.recress.sala
	var spot: Vector2 = hall.canaston_spot
	g.set_time(18)
	g._use_door(true, hall)
	g.stats["recress"] = {"stage": "hecho", "posters": []}
	g.recress.load_state()
	g.player.p = spot
	g.player.h = PI / 2.0
	g.player.sync()
	await s._frames(12)
	# ---- the machine in the hall
	check(g.recress.at_canaston(spot) and not g.recress.at_machine(spot) and not g.recress.at_ladrillazo(spot) and not g.recress.at_hit_vip(spot) and not g.recress.at_rally(spot),
		"CANASTÓN is played beside the basketball machine by the way in, and no other machine is offered there")
	var nextdoor: Vector2 = hall.cabinets[1][0]
	check(g.recress.at_machine(nextdoor) and not g.recress.at_canaston(nextdoor), "the Tokken 9 machine next to it keeps its game (%.2f m from where you play CANASTÓN)" % nextdoor.distance_to(spot))
	check(g.hud.prompt.text == g.hud.as_shown(g.hud.prompt, Loc.t("p_canaston")), "the prompt there says «%s» (it says: %s)" % [Loc.t("p_canaston"), g.hud.prompt.text])
	var signs := 0
	var record_label: Label3D = null
	for l in hall.find_children("*", "Label3D", true, false):
		var at := Vector2((l as Label3D).global_position.x, (l as Label3D).global_position.z)
		if at.distance_to(spot) < 3.0:
			if (l as Label3D).text == "CANASTÓN":
				signs += 1
			elif (l as Label3D).text.begins_with(Loc.t("cn_best")):
				record_label = l
	check(signs >= 1 and record_label != null, "the machine has its lit CANASTÓN sign (%d) and its best score under it (%s)" % [signs, record_label.text if record_label != null else "none"])
	var in_the_way := 0
	for n in g.npcs:
		if n != g.player and is_instance_valid(n) and n.visible and (n.p as Vector2).distance_to(spot) < 0.6:
			in_the_way += 1
	check(in_the_way == 0, "nobody of the hall stands where you play CANASTÓN (%d)" % in_the_way)
	if pictures:
		g.player.visible = false
		var mid: Vector2 = hall.INSIDE + Vector2(hall.CN_AT.x, hall.CN_AT.z)
		await suite._view_at(MapData.at(mid + Vector2(-3.4, 3.2), 2.4), MapData.at(mid, 1.6), "canaston_maquina", 55)
		await suite._view_at(MapData.at(spot + Vector2(-1.3, 0.9), 1.7), MapData.at(mid + Vector2(0.0, 0.2), 1.6), "canaston_maquina_donde", 55)
		g.player.visible = true
		g.player.p = spot
		g.player.sync()
		await s._frames(6)
	var clock0: float = g.clock
	var games0: int = int(g.stats.get("canaston_partidas", 0))
	g.stats["canaston_mejor"] = 0
	g.money = 3
	# ---- on, with the pad's A
	await tap(pad(JOY_BUTTON_A))
	check(g.phase == "canaston" and C.active and C.mode == "title" and g.get_viewport().disable_3d, "the pad's A beside it turns CANASTÓN on, on its title (phase %s, mode %s)" % [g.phase, C.mode])
	if not C.active:
		return
	check(C.touch_buttons().size() == 2 and C.touch_buttons()[0][1] == "interact" and Touch._wanted() == C.touch_buttons(), "the touch layer shows the machine's own buttons on the title (%s)" % str(Touch._wanted()))
	if pictures:
		await suite._shot("canaston_titulo")
	# ---- a euro, and a game
	await tap(key(KEY_ENTER))
	check(C.mode == "count" and g.money == 2 and int(g.stats.get("canaston_partidas", 0)) == games0 + 1, "Enter puts a euro in (3 -> %d €) and the count begins (%s)" % [g.money, C.mode])
	await until(func(): return C.mode == "play", 400)
	check(C.mode == "play" and absf(C.time_left - C.GAME_T) < 0.5, "after «3, 2, 1» the clock starts at 60 s (%.1f)" % C.time_left)
	var tb: Array = C.touch_buttons()
	check(tb.size() == 2 and tb[0][1] == "interact" and tb[1][1] == "pause" and Touch._wanted() == tb, "playing, the touch layer shows «Tirar» and the pause (%s)" % str(tb))
	var xs: Array = []
	for i in range(50):
		xs.append(C.aim_x)
		await frame()
	check(xs.max() - xs.min() > 0.08, "the ball in your hand slides from side to side on its own (%.2f to %.2f m)" % [xs.min(), xs.max()])
	check(absf(g.clock - clock0) < 1e-6, "the town's clock waits while the machine is played")
	# ---- in line, the bar in the green: clean, 3
	var b := await throw_at(0.0, C.IDEAL)
	check(not aim_missed and b.get("kind", "") == "clean", "pressed with the ball in line and let go with the bar in the green: «%s»" % b.get("kind", "-"))
	await landed(b)
	check(C.score == 3 and C.baskets == 1 and C.streak == 1, "it goes in clean: 3 points (score %d, run %d)" % [C.score, C.streak])
	# ---- held on: the bar goes up and down until you let go; at the bottom again it falls short and the run is lost
	await until(func(): return C.shot_state == "aim", 240)
	var e := act("interact")
	push(e, true)
	await frame()
	var top := 0.0
	var came_down := false
	for i in range(int(C.POWER_PERIOD * 0.9 * 60.0) + 200):
		top = maxf(top, C.power)
		if top > 0.95 and C.power < 0.25:
			came_down = true
			break
		await frame()
	push(e, false)
	await frame()
	var bs: Dictionary = C.balls[-1] if not C.balls.is_empty() else {}
	check(top > 0.95 and came_down, "held, the bar climbs to the top (%.2f) and comes back down" % top)
	await landed(bs)
	check(bs.get("kind", "") == "short" and C.streak == 0 and C.score == 3, "let go low it falls short (%s): no points, the run back to 0" % bs.get("kind", "-"))
	# ---- three in a row: on fire, and the fourth counts double
	for i in range(3):
		b = await throw_at(0.0, C.IDEAL)
		await landed(b)
	check(C.streak == 3 and C.score == 12 and C.banner == Loc.t("cn_fire"), "three in a row: «%s» (run %d, score %d)" % [C.banner, C.streak, C.score])
	b = await throw_at(0.0, C.IDEAL)
	await landed(b)
	check(b.get("kind", "") == "clean" and C.score == 18, "on fire, a clean one is worth 6 (score %d)" % C.score)
	# ---- the rim, wide, long
	b = await throw_at(0.13, C.IDEAL)
	await landed(b)
	var rim_kind: String = b.get("kind", "")
	check(rim_kind == "rim_in" or rim_kind == "rim_out", "13 cm off the hoop's middle it hits the rim (%s)" % rim_kind)
	b = await throw_at(0.28, C.IDEAL)
	await landed(b)
	check(b.get("kind", "") == "wide", "28 cm off it goes past the hoop's side (%s)" % b.get("kind", "-"))
	b = await throw_at(0.0, 0.99)
	await landed(b)
	check(b.get("kind", "") == "long", "let go at the top it hits the board over the hoop (%s)" % b.get("kind", "-"))
	check(C.streak == 0 or rim_kind == "rim_in", "a miss ends the run (run %d)" % C.streak)
	# ---- the rules by themselves (the same rng every time)
	C.rng.seed = 5
	var ins := 0
	for i in range(400):
		if C.judge(0.13, C.IDEAL, 0.0) == "rim_in":
			ins += 1
	var edge := 0
	for i in range(400):
		if C.judge(0.195, C.IDEAL, 0.0) == "rim_in":
			edge += 1
	check(C.judge(0.0, C.IDEAL, 0.0) == "clean" and C.judge(0.0, C.IDEAL - C.green() - 0.05, 0.0).begins_with("rim") and C.judge(0.0, 0.2, 0.0) == "short" and C.judge(0.0, 1.0, 0.0) == "long" and C.judge(0.3, C.IDEAL, 0.0) == "wide",
		"the judge: in line and green clean; a bit low the rim; low short; at the top long; far off wide")
	check(ins > edge and ins > 120 and edge < 220 and edge > 40, "off the rim nearer the middle drops in more often (%d of 400) than at its edge (%d of 400)" % [ins, edge])
	var g0: float = C.green()
	var bk0: int = C.baskets
	C.baskets = 30
	check(C.green() < g0 and C.green() >= C.GREEN_MIN and C.slide_speed() > 1.5, "the more baskets, the narrower the green (%.3f to %.3f) and the quicker the ball (×%.2f)" % [g0, C.green(), C.slide_speed()])
	C.baskets = bk0
	# ---- the last 20 s the hoop moves, and you aim where it will be
	C.clock = C.GAME_T - C.MOVING_T + 0.05
	await until(func(): return C.moving_on, 60)          # (the machine is ticked with the game's physics, not every frame drawn)
	var hxs: Array = []
	for i in range(40):
		hxs.append(C.hoop_x)
		await frame()
	check(C.moving_on and hxs.max() - hxs.min() > 0.02 and C.banner == Loc.t("cn_moving"), "the last 20 s the hoop goes from side to side (%.3f m in 40 frames; «%s»)" % [hxs.max() - hxs.min(), C.banner])
	var s0: int = C.score
	b = await throw_at(0.0, C.IDEAL)
	await landed(b)
	check(b.get("kind", "") == "clean" and absf(float(b["hx"])) > 0.0 and C.score == s0 + 3, "aimed where the moving hoop will be, it goes in (hoop at %.2f m; score %d -> %d)" % [float(b.get("hx", 0.0)), s0, C.score])
	# ---- the last 10 s: everything double, and with the fire four times
	await until(func(): return C.balls.all(func(x): return x["scored"]) and C.banner_t <= 0.0, 300)      # (nothing still to be said)
	C.gold_on = false                            # (the aim at the moving hoop may have taken till past 50 s)
	C.clock = C.GAME_T - C.GOLD_T + 0.05
	await until(func(): return C.gold_on, 60)
	check(C.gold_on and C.banner == Loc.t("cn_gold"), "the last 10 s the siren: «%s» (mode %s, %.2f s left, paused %s, frozen %s)" % [C.banner, C.mode, C.time_left, C.paused, C.frozen])
	C.streak = 0
	s0 = C.score
	b = await throw_at(0.0, C.IDEAL)
	await landed(b)
	check(b.get("kind", "") == "clean" and C.score == s0 + 6, "a clean one in the last 10 s is worth 6 (%d -> %d)" % [s0, C.score])
	C.streak = 3
	s0 = C.score
	b = await throw_at(0.0, C.IDEAL)
	await landed(b)
	check(b.get("kind", "") == "clean" and C.score == s0 + 12, "...and on fire too, 12 (%d -> %d)" % [s0, C.score])
	if pictures:
		C.frozen = true
		await suite._shot("canaston_final_dorado")
		C.frozen = false
	# ---- a ball in the air when the buzzer goes still counts; then the end
	await until(func(): return C.shot_state == "aim", 240)
	C.streak = 0
	s0 = C.score
	b = await throw_at(0.0, C.IDEAL)
	C.clock = C.GAME_T - 0.05
	await until(func(): return C.buzzed, 60)
	check(C.buzzed and not b.get("scored", true) and C.banner == Loc.t("cn_time"), "the buzzer goes with a ball still in the air")
	await landed(b)
	check(C.score == s0 + 6, "it still counts (%d -> %d)" % [s0, C.score])
	await until(func(): return C.mode == "over", 200)
	var final: int = C.score
	check(C.mode == "over" and int(g.stats.get("canaston_mejor", 0)) == final and C.new_best, "then the end: the best is kept (%d)" % int(g.stats.get("canaston_mejor", 0)))
	check(record_label != null and record_label.text.contains(str(final)), "and the machine in the hall shows it (%s)" % (record_label.text if record_label != null else "-"))
	tb = C.touch_buttons()
	check(tb.size() == 2 and tb[0][1] == "interact" and tb[1][1] == "handbrake", "at the end the touch layer offers another and leaving (%s)" % str(tb))
	if pictures:
		await s._frames(40)
		await suite._shot("canaston_fin")
	# ---- with no euro, no game
	g.money = 0
	await s._frames(60)
	await tap(pad(JOY_BUTTON_A))
	check(C.mode == "over" and g.money == 0 and C.banner == Loc.t("cn_broke"), "with no euro on you, «Otra» does not start a game: «%s»" % C.banner)
	# ---- another, the pause, and away
	g.money = 1
	await tap(pad(JOY_BUTTON_A))
	check(C.mode == "count" and g.money == 0, "with a euro, «Otra» pays for another (%d €)" % g.money)
	await until(func(): return C.mode == "play", 400)
	await tap(key(KEY_ESCAPE))
	check(C.paused and C.touch_buttons()[0][1] == "pause", "Escape pauses it")
	var t0: float = C.time_left
	await s._frames(30)
	check(absf(C.time_left - t0) < 1e-6, "paused, its clock waits")
	await tap(pad(JOY_BUTTON_A))
	check(not C.paused and C.mode == "play", "the pad's A goes on")
	if pictures:
		C.streak = 4
		C.score = 57
		C.clock = 33.0
		C.time_left = 27.0
		await until(func(): return C.shot_state == "aim", 240)
		var e2 := act("interact")
		push(e2, true)
		await until(func(): return C.power > 0.66, 240)
		C.frozen = true
		await suite._shot("canaston_fuerza")
		C.frozen = false
		push(e2, false)
		await s._frames(12)
		C.frozen = true
		await suite._shot("canaston_vuelo")
		C.frozen = false
	await tap(key(KEY_ESCAPE))
	await tap(pad(JOY_BUTTON_B))
	await s._frames(4)
	check(not C.active and g.phase != "canaston" and not g.get_viewport().disable_3d and g.player.p.distance_to(spot) < 0.01,
		"paused, the pad's B («Dejar la máquina») puts you back in the hall beside the machine (phase %s)" % g.phase)
