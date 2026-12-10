extends RefCounted
## The checks of LADRILLAZO (ladrillazo.gd), the falling-bricks machine of the Recress: tools/run_tests.py ladrillazo
## (add --window for the pictures: godot/shots/ladrillazo_*.png). Every key and button goes in through
## viewport.push_input, as a player's would.

var suite
var g
var L
var pictures := false

func check(ok: bool, message: String) -> void:
	suite._check(ok, message)

func frame() -> void:
	await g.get_tree().process_frame

func push(e: InputEvent, down: bool) -> void:
	var ev := e.duplicate() as InputEvent
	ev.set("pressed", down)
	g.get_viewport().push_input(ev)

## pressed for a frame, then let go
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

func stick_x(v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = v
	e.device = 0
	g.get_viewport().push_input(e)

func run(s) -> void:
	suite = s
	g = s.g
	L = g.ladrillazo
	pictures = s.shots
	g.save_prefix = ProjectSettings.globalize_path("res://../logs/ladrillazo_prueba_")      # (no save of the test on the real slots)
	g.menu.close()
	g.start_game(g._idx("alberto"))
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	var hall = g.recress.sala
	var cab: Array = hall.cabinets[hall.LADRILLAZO]
	var spot: Vector2 = cab[0]
	g.set_time(18)
	g._use_door(true, hall)
	g.stats["recress"] = {"stage": "hecho", "posters": []}
	g.recress.load_state()
	g.player.p = spot
	g.player.h = cab[1]
	g.player.sync()
	await s._frames(12)
	# ---- the cabinet in the hall
	check(hall.LADRILLAZO == 6 and g.recress.at_ladrillazo(spot) and not g.recress.at_machine(spot) and not g.recress.at_hit_vip(spot),
		"LADRILLAZO is the machine at k = 6, and the Tokken 9 free play is not offered there")
	check(g.recress.at_machine(hall.cabinets[5][0]) and g.recress.at_hit_vip(hall.cabinets[hall.HIT_VIP][0]) and not g.recress.at_ladrillazo(hall.cabinets[5][0]),
		"the other machines keep their own games (Tokken 9 at k = 5, Hit The VIP at k = 7)")
	check(g.hud.prompt.text == g.hud.as_shown(g.hud.prompt, Loc.t("p_ladrillazo")), "the prompt at the cabinet says «Jugar a LADRILLAZO» (it says: %s)" % g.hud.prompt.text)
	var signs := 0
	for l in hall.find_children("*", "Label3D", true, false):
		if (l as Label3D).text == "LADRILLAZO" and Vector2((l as Label3D).global_position.x, (l as Label3D).global_position.z).distance_to(spot) < 2.0:
			signs += 1
	check(signs >= 1, "the cabinet's marquee reads LADRILLAZO (%d labels)" % signs)
	var in_the_way := 0
	for n in g.npcs:
		if n != g.player and is_instance_valid(n) and n.visible and (n.p as Vector2).distance_to(spot) < 0.6:
			in_the_way += 1
	check(in_the_way == 0, "nobody of the hall stands where you play LADRILLAZO (%d)" % in_the_way)
	if pictures:
		g.player.visible = false
		await suite._view_at(MapData.at(spot + Vector2(0.75, 1.9), 2.0), MapData.at(spot + Vector2(-0.95, 0.0), 1.55), "ladrillazo_mueble", 45)
		await suite._view_at(MapData.at(spot + Vector2(0.55, 0.0), 1.75), MapData.at(spot + Vector2(-0.95, 0.0), 1.6), "ladrillazo_mueble_frente", 50)
		g.player.visible = true
		g.player.p = spot
		g.player.h = cab[1]
		g.player.sync()
		await s._frames(6)
	var money0: int = g.money
	var clock0: float = g.clock
	var day0: int = g.weekday
	var si0: int = g.si
	var phase0: String = g.phase
	var h0: float = g.player.h
	var best0: int = int(g.stats.get("ladrillazo_mejor", 0))
	var games0: int = int(g.stats.get("ladrillazo_partidas", 0))
	# ---- in, with the pad's A
	await tap(pad(JOY_BUTTON_A))
	check(g.phase == "ladrillazo" and L.active and L.mode == "title" and g.get_viewport().disable_3d, "the pad's A at the cabinet turns LADRILLAZO on, on its title (phase %s, mode %s)" % [g.phase, L.mode])
	if not L.active:
		return
	check(L.touch_buttons().size() == 2 and Touch._wanted() == L.touch_buttons(), "the touch layer shows the machine's own buttons on the title (%s)" % str(Touch._wanted()))
	if pictures:
		await suite._shot("ladrillazo_titulo")
	await tap(key(KEY_ENTER))
	check(L.mode == "play" and L.score == 0 and L.level == 1 and L.lines == 0, "Enter begins a game")
	var tb: Array = L.touch_buttons()
	check(tb.size() == 4 and tb[0][1] == "interact" and tb[1][1] == "handbrake" and tb[2][1] == "punch" and tb[3][1] == "pause" and Touch._wanted() == tb, "playing, the touch layer shows Girar, Soltar, ↺ and II")
	var py0: int = L.py
	await s._frames(36)
	check(L.py > py0, "the piece comes down on its own (row %d to %d)" % [py0, L.py])
	check(absf(g.clock - clock0) < 1e-6 and g.weekday == day0, "the town's clock waits while the machine is played")
	# ---- sideways: keyboard A and →, the pad's cross and stick
	L.grid.fill(0)
	L.test_piece(2, 0, 4, 5)
	await tap(key(Controls.keys["left"]))
	check(L.px == 3, "keyboard %s moves the piece left (px %d)" % [Controls.key_name("left"), L.px])
	await tap(key(KEY_RIGHT))
	check(L.px == 4, "keyboard → moves it right (px %d)" % L.px)
	await tap(pad(JOY_BUTTON_DPAD_LEFT))
	check(L.px == 3, "the pad's cross moves it (px %d)" % L.px)
	stick_x(1.0)
	await frame()
	await frame()
	await frame()
	stick_x(0.0)
	await frame()
	await frame()
	check(L.px == 4, "the pad's stick moves it, a step a push (px %d)" % L.px)
	# ---- turning: the pad's A and X, keyboard X and Q
	var r0: int = L.rot
	await tap(pad(JOY_BUTTON_A))
	check(L.rot == posmod(r0 + 1, 4), "the pad's A turns the piece clockwise")
	await tap(key(KEY_Q))
	check(L.rot == r0, "keyboard Q turns it back")
	await tap(key(KEY_X))
	check(L.rot == posmod(r0 + 1, 4), "keyboard X turns it clockwise")
	await tap(pad(JOY_BUTTON_X))
	check(L.rot == r0, "the pad's X turns it back")
	# ---- soft drop: S held
	L.test_piece(2, 0, 4, 1)
	var y1: int = L.py
	var sc1: int = L.score
	push(key(Controls.keys["back"]), true)
	await s._frames(6)
	push(key(Controls.keys["back"]), false)
	await frame()
	check(L.py - y1 >= 3 and L.score - sc1 == L.py - y1, "held down it comes down fast, a point a row (%d rows, %d points)" % [L.py - y1, L.score - sc1])
	# ---- the pause: Start, then P
	await tap(pad(JOY_BUTTON_START))
	var yp: int = L.py
	await s._frames(30)
	check(L.paused and L.py == yp and L.touch_buttons()[0][1] == "pause", "Start pauses it: nothing comes down meanwhile")
	await tap(key(Controls.keys["pause"]))
	check(not L.paused and L.mode == "play", "%s takes the pause off" % Controls.key_name("pause"))
	# ---- turning by the walls
	L.grid.fill(0)
	L.test_piece(0, 1, -2, 6)
	check(L.fits(L.kind, L.rot, L.px, L.py), "(an upright long piece against the left wall)")
	await tap(key(KEY_X))
	check(L.rot == 2 and L.px == 0, "turned against the left wall it is pushed into the site (rot %d px %d)" % [L.rot, L.px])
	L.test_piece(2, 3, 9, 6)
	await tap(pad(JOY_BUTTON_A))
	check(L.rot == 0 and L.px == 8, "turned against the right wall it steps in a column (rot %d px %d)" % [L.rot, L.px])
	L.test_piece(1, 0, 4, 6)
	check(not L.rotate(1) and L.rot == 0, "the square does not turn")
	# ---- a row laid: Space drops, 100 points at level 1 and 2 a row fallen
	L.grid.fill(0)
	L.lines = 0
	L.level = 1
	for x in range(11):
		if x < 3 or x > 6:
			L.test_cell(x, 17, 6)
	L.test_piece(0, 0, 3, 3)
	var fall: int = L.ghost_y() - L.py
	var sc2: int = L.score
	await tap(key(Controls.keys["handbrake"]))
	check(L.mode == "clear" and L.lines == 1 and L.score == sc2 + 2 * fall + 100, "Space drops the long piece and lays the row: %d points (expected %d)" % [L.score - sc2, 2 * fall + 100])
	await s._frames(20)
	var bottom := 0
	for x in range(11):
		bottom += L.cell(x, 17)
	check(L.mode == "play" and bottom == 0, "the full row goes, and the next piece comes")
	# ---- four rows at once with the pad's B: «¡LADRILLAZO!», 800, and the next level
	L.grid.fill(0)
	L.lines = 7
	L.level = 1
	for y in range(14, 18):
		for x in range(1, 11):
			L.test_cell(x, y, 1 + (x + y) % 7)
	L.test_piece(0, 1, -2, 2)
	fall = L.ghost_y() - L.py
	var sc3: int = L.score
	await tap(pad(JOY_BUTTON_B))
	check(L.lines == 11 and L.score == sc3 + 2 * fall + 800 and L.banner.begins_with("¡LADRILLAZO!"), "four rows at once: ¡LADRILLAZO! and 800 points (%d, banner %s)" % [L.score - sc3, L.banner.replace("\n", " / ")])
	check(L.level == 2 and L.fall_time(2) < L.fall_time(1), "eight rows make the next level, and it falls faster (%.3f s a row against %.3f)" % [L.fall_time(2), L.fall_time(1)])
	var quicker := true
	for lv in range(1, 15):
		quicker = quicker and L.fall_time(lv + 1) <= L.fall_time(lv)
	check(quicker and L.fall_time(10) < L.fall_time(5) and L.fall_time(15) >= 0.05, "every level is as fast or faster than the one before")
	await s._frames(20)
	var left := 0
	for y in range(18):
		for x in range(11):
			left += int(L.cell(x, y) != 0)
	check(left == 0, "the four rows go (%d squares left)" % left)
	# ---- the site full: the end
	L.grid.fill(0)
	for y in range(18):
		for x in range(10):
			L.test_cell(x, y, 5)
	L.test_piece(1, 0, 4, -2)
	var score_end: int = L.score
	await tap(key(Controls.keys["handbrake"]))
	check(L.mode == "over" and L.last_score == score_end, "laid above the top, the game is over (mode %s)" % L.mode)
	check(int(g.stats.get("ladrillazo_mejor", 0)) == maxi(best0, score_end) and int(g.stats.get("ladrillazo_partidas", 0)) == games0 + 1, "the best score is kept in the stats (%d)" % int(g.stats.get("ladrillazo_mejor", 0)))
	check(L.touch_buttons().size() == 2 and L.touch_buttons()[0][0] == Loc.t("lz_again"), "at the end the touch layer offers Otra and Dejar la máquina")
	await s._frames(30)
	await tap(key(KEY_ENTER))
	check(L.mode == "play" and L.score == 0, "Enter at the end: another game")
	# ---- keys held through Input itself (as a real keyboard and pad do): nobody moves in town meanwhile
	var hp: Vector2 = g.player.p
	var held_keys: Array = [key(Controls.keys["left"]), pad(JOY_BUTTON_X).duplicate()]
	for ev in held_keys:
		ev.set("pressed", true)
		Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await s._frames(8)
	for ev in held_keys:
		ev.set("pressed", false)
		Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await frame()
	check(g.player.p.distance_to(hp) < 0.001 and g.phase == "ladrillazo" and not g.menu.visible, "held keys and pad buttons play the machine and move nobody in town")
	# ---- away by the pause's second row
	await tap(key(KEY_ESCAPE))
	check(L.paused, "Escape pauses")
	await tap(pad(JOY_BUTTON_DPAD_DOWN))
	check(L.choice == 1, "down picks «Dejar la máquina»")
	check(absf(g.clock - clock0) < 1e-6 and g.weekday == day0, "after a whole game and more, not a second has gone by in town")
	await tap(key(KEY_ENTER))
	await frame()
	check(not L.active and g.phase == phase0 and not g.get_viewport().disable_3d and not g.menu.visible and not g.paused, "Dejar la máquina: back in the hall, and the town's pause menu does not open (phase %s)" % g.phase)
	check(g.player.p.distance_to(spot) < 0.01 and is_equal_approx(g.player.h, h0) and g.indoors and g.inside_of == hall, "you are where you sat down, facing the machine")
	check(g.money == money0, "the machine is free, as the hall's others: the money is as it was (%d against %d)" % [g.money, money0])
	check(absf(g.clock - clock0) < 0.01 and g.weekday == day0 and g.si == si0, "back in town the clock goes on from where it was (%.4f h later), and the story is where it was" % (g.clock - clock0))
	# ---- in again with the keyboard, and out from the title with Escape
	await s._frames(12)
	await tap(key(Controls.keys["interact"]))
	check(L.active and L.mode == "title", "%s at the cabinet turns it on again" % Controls.key_name("interact"))
	await tap(key(KEY_ESCAPE))
	await frame()
	check(not L.active and g.phase == phase0 and g.money == money0 and not g.menu.visible and not g.paused, "Escape on the title leaves the machine (and opens no pause menu)")
	# ---- once more: a game to its end, and away from the end with Escape
	await s._frames(12)
	await tap(pad(JOY_BUTTON_A))
	await tap(pad(JOY_BUTTON_A))
	check(L.active and L.mode == "play", "the pad's A twice: at the machine, and playing")
	L.grid.fill(0)
	for y in range(18):
		for x in range(10):
			L.test_cell(x, y, 3)
	L.test_piece(1, 0, 4, -2)
	await tap(pad(JOY_BUTTON_B))
	check(L.mode == "over", "the site full again: over")
	await tap(key(KEY_ESCAPE))
	check(L.active, "(not straight away: a drop hammered at the end does not walk you off)")
	await s._frames(30)
	await tap(key(KEY_ESCAPE))
	await frame()
	check(not L.active and g.phase == phase0 and not g.menu.visible and not g.paused and g.player.p.distance_to(spot) < 0.01 and g.money == money0,
		"Escape at the end leaves the machine, back in the hall, no pause menu")
	# ---- the picture: a game in the middle
	if pictures:
		await s._frames(12)
		await tap(pad(JOY_BUTTON_A))
		await tap(pad(JOY_BUTTON_A))
		var r := RandomNumberGenerator.new()
		r.seed = 9
		L.grid.fill(0)
		for y in range(11, 18):
			var hole := r.randi_range(0, 10)
			for x in range(11):
				if x != hole and (y > 12 or r.randf() < 0.6):
					L.test_cell(x, y, r.randi_range(1, 7))
		L.test_piece(2, 1, 5, 5)
		L.queue = [0, 3, 5]
		L.score = 12450
		L.lines = 27
		L.level = 4
		L.banner = "¡LADRILLAZO!"
		L.banner_t = 1.2
		L.frozen = true
		await suite._shot("ladrillazo_partida")
		L.banner = ""
		await suite._shot("ladrillazo_partida_limpia")
		L.frozen = false
		L.close()
		await s._frames(6)
