extends CanvasLayer
## LADRILLAZO: the falling-bricks machine of the Galaxy Recress (the user, 9 Dec 2026: a falling-block game on one of
## the machines, with nothing of anybody else's). The genre's rules (seven shapes of four squares, move, turn, drop, full
## rows go), with a name, look and sound of its own: an 11 x 18 building site, the pieces laid in brick, roof tile, adobe, azulejo, whitewash,
## stone and clay block, a builder's yard behind (a tower crane, flats left as skeletons: the housing bubble), and a
## little tune of its own in D major, a pasodoble's oom-pah under it. Four rows at once is a «¡LADRILLAZO!».
##
## The cabinet is the last one on the hall's left wall (recress_sala.gd LADRILLAZO, recress.gd at_ladrillazo). Free to
## play, like every machine in the hall. While it is on, the phase is "ladrillazo": the town waits (game.gd does not
## tick it, so neither the clock nor anybody moves), its 3D is not drawn, and this layer reads its own keys (_input).
## The best score is G.stats["ladrillazo_mejor"], saved with the rest of the stats.
##
## Controls. Keyboard: A D / ← → move, W / ↑ / X / E turn, Q / Z turn the other way, S / ↓ down faster, Space drops,
## P / Esc pause. Pad: stick or cross moves and goes down, A or up turns, X turns back, B drops, Start pauses. Touch:
## the stick on the left moves and goes down; Girar, ↺ and Soltar on the right (touch_buttons).
## Tests: tools/run_tests.py ladrillazo [--window] (ladrillazo_pruebas.gd).

const COLS := 11
const ROWS := 18                 # rows you see
const HIDDEN := 2                # rows above them where a piece is born
const LOCK := 0.5                # seconds a piece may rest on something before it is laid
const LOCK_RESETS := 15          # (moving or turning it meanwhile gives it the half second again, this many times)
const DAS := 0.17                # held sideways: the first step, then...
const ARR := 0.05                # ...one every this
const SOFT := 0.035              # held down: a row every this
const CLEAR_T := 0.42            # the full rows flash this long before they go
const PER_LEVEL := 8             # rows to the next level
const MAX_LEVEL := 15
const PTS := [0, 100, 250, 450, 800]           # 1, 2, 3, 4 rows at once (x the level); soft drop 1 a row, the drop 2
const BPM := 132.0
## the seven shapes in their box (n x n): each is laid in its own material (kind + 1, MATS)
const SHAPES := [
	{"n": 4, "c": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]},
	{"n": 2, "c": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]},
	{"n": 3, "c": [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]},
	{"n": 3, "c": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)]},
	{"n": 3, "c": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)]},
	{"n": 3, "c": [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]},
	{"n": 3, "c": [Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]},
]
const MATS := ["", "ladrillo", "teja", "adobe", "azulejo", "cal", "piedra", "bloque"]
## where a turned piece may go if it does not fit where it is (ours: across, then up a row, then two across)
const KICKS := [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-2, 0), Vector2i(2, 0)]
## the tune: an eighth a step, 0 = keep the note sounding, -1 = rest (MIDI numbers)
const LEAD := [
	74, 0, 78, 0, 81, 78, 76, 74,   73, 0, 76, 0, 79, 0, 76, 73,
	74, 78, 81, 86, 85, 0, 83, 81,  79, 0, 83, 0, 81, 79, 78, 76,
	78, 0, 81, 0, 86, 0, 81, 78,    76, 0, 73, 0, 79, 78, 76, 73,
	79, 81, 83, 79, 76, 0, 73, 76,  74, 0, 69, 0, 74, -1, -1, -1]
const ROOTS := [50, 45, 50, 43, 50, 45, 43, 50]

var G
var screen: Control
var active := false
var mode := ""                   # "title", "play", "clear" (full rows flashing), "over"
var paused := false
var frozen := false              # (the tests: the picture holds still)
var choice := 0
var grid := PackedInt32Array()   # (ROWS + HIDDEN) x COLS, 0 empty, else the material
var kind := 0
var rot := 0
var px := 0
var py := 0
var queue: Array = []
var bag: Array = []
var score := 0
var lines := 0
var level := 1
var best := 0
var new_best := false
var played := 0                  # games begun at the machine this time
var last_score := -1
var fall_t := 0.0
var lock_t := 0.0
var lock_resets := 0
var lowest := 0
var das_dir := 0
var das_t := 0.0
var held := {"l": false, "r": false, "d": false}
var clearing: Array = []
var clear_t := 0.0
var over_t := 0.0
var banner := ""
var banner_t := 0.0
var shake := 0.0
var dust: Array = []
var rng := RandomNumberGenerator.new()
var tiles: Array = []            # ImageTexture of each material (MATS)
var _cells := {}
var _phase_was := ""
var _mouse_was := Input.MOUSE_MODE_CAPTURED
var _3d_was := false
var _t := 0.0
var _beat_t := 0.0
var _step := 0
var _lead: AudioStreamPlayer
var _bass: AudioStreamPlayer
var _notes := {}

func setup(game) -> void:
	G = game
	layer = 70                   # (over the town's HUD and the other machines, under the touch buttons: 90)
	visible = false
	set_process_input(false)
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.draw.connect(_draw_screen)
	add_child(screen)
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		if i == 0:
			_lead = p
		else:
			_bass = p
	rng.randomize()
	grid.resize(COLS * (ROWS + HIDDEN))

# ================= in and out =================
## at the cabinet (game.gd, the action button): the machine comes on, with its title screen
func start(force := false) -> void:
	if active or (not force and not G.recress.at_ladrillazo(G.player.p)):
		return
	if tiles.is_empty():
		tiles = _make_tiles()
	active = true
	visible = true
	paused = false
	frozen = false
	played = 0
	last_score = -1
	_phase_was = G.phase
	_mouse_was = Input.mouse_mode
	_3d_was = G.get_viewport().disable_3d
	G.phase = "ladrillazo"
	G.hud.set_prompt("")
	G.get_viewport().disable_3d = true          # (nothing of the town is drawn behind the machine's screen)
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	best = int(G.stats.get("ladrillazo_mejor", 0))
	Ambience.music("")                          # (the machine plays its own tune)
	set_process_input(true)
	_title()
	Sfx.jingle([784, 988, 1175], 0.07)

## away from the machine: back in the hall in front of it, as you were
func close() -> void:
	if not active:
		return
	active = false
	visible = false
	paused = false
	frozen = false
	mode = ""
	set_process_input(false)
	_release()
	_lead.stop()
	_bass.stop()
	G.phase = _phase_was
	G.get_viewport().disable_3d = _3d_was
	Input.mouse_mode = _mouse_was
	G._input_lock = 0.18
	Touch._context_tick()
	G._update_audio(0.0)
	if last_score >= 0:
		G.hud.toast(Loc.t("lz_t_score") % [last_score, best], 3.5)

func _title() -> void:
	mode = "title"
	choice = 0
	_release()
	grid.fill(0)
	for x in range(COLS):                       # (a site half built behind the title, as the cabinet's own screen shows)
		var h := 2 + rng.randi_range(0, 4)
		for r in range(h):
			if rng.randf() < 0.88:
				grid[(ROWS + HIDDEN - 1 - r) * COLS + x] = rng.randi_range(1, 7)
	Touch._context_tick()

func _new_game() -> void:
	grid.fill(0)
	score = 0
	lines = 0
	level = 1
	new_best = false
	played += 1
	queue.clear()
	bag.clear()
	dust.clear()
	banner = ""
	clearing.clear()
	_release()
	_step = 0
	_beat_t = 0.0
	mode = "play"
	paused = false
	_fill_queue()
	_spawn()
	Sfx.jingle([587, 740, 880], 0.06)
	Touch._context_tick()

func _release() -> void:
	held = {"l": false, "r": false, "d": false}
	das_dir = 0

func _pause(on: bool) -> void:
	paused = on
	choice = 0
	_release()
	if on:
		_lead.stop()
		_bass.stop()
	Sfx.beep(520.0, 0.05, 1, -16.0)
	Touch._context_tick()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and active and not paused and (mode == "play" or mode == "clear"):
		_pause(true)

# ================= the rules =================
func cells(k: int, r: int) -> Array:
	var key := k * 4 + posmod(r, 4)
	if _cells.has(key):
		return _cells[key]
	var n: int = SHAPES[k]["n"]
	var out: Array = []
	for c in SHAPES[k]["c"]:
		var v: Vector2i = c
		for i in range(posmod(r, 4)):
			v = Vector2i(n - 1 - v.y, v.x)       # (a quarter turn clockwise in its box)
		out.append(v)
	_cells[key] = out
	return out

func at(x: int, y: int) -> int:
	if x < 0 or x >= COLS or y >= ROWS + HIDDEN:
		return -1
	if y < 0:
		return 0
	return grid[y * COLS + x]

func fits(k: int, r: int, x: int, y: int) -> bool:
	for v in cells(k, r):
		if at(x + v.x, y + v.y) != 0:
			return false
	return true

func ghost_y() -> int:
	var y := py
	while fits(kind, rot, px, y + 1):
		y += 1
	return y

## seconds a row at this level (0.8 at the first, faster at each)
func fall_time(lv: int) -> float:
	return maxf(0.05, 0.8 * pow(0.8, lv - 1))

func _fill_queue() -> void:
	while queue.size() < 3:
		if bag.is_empty():
			bag = [0, 1, 2, 3, 4, 5, 6]
			for i in range(bag.size() - 1, 0, -1):     # (all seven, in a different order each time)
				var j := rng.randi_range(0, i)
				var t = bag[i]
				bag[i] = bag[j]
				bag[j] = t
		queue.append(bag.pop_back())

func _spawn() -> bool:
	kind = int(queue.pop_front())
	_fill_queue()
	rot = 0
	px = (COLS - int(SHAPES[kind]["n"])) / 2
	py = HIDDEN - 1
	lowest = py
	fall_t = 0.0
	lock_t = 0.0
	lock_resets = 0
	if not fits(kind, rot, px, py):
		_game_over()
		return false
	return true

func _grounded() -> bool:
	return not fits(kind, rot, px, py + 1)

func _moved() -> void:
	if _grounded() and lock_resets < LOCK_RESETS:
		lock_t = 0.0
		lock_resets += 1

func shift(dx: int) -> bool:
	if mode != "play" or paused or not fits(kind, rot, px + dx, py):
		return false
	px += dx
	_moved()
	Sfx.beep(660.0, 0.03, 0, -24.0)
	return true

## a quarter turn (dir 1 clockwise, -1 the other way), moved aside or up a little if it does not fit there (KICKS)
func rotate(dir: int) -> bool:
	if mode != "play" or paused or kind == 1:   # (the square turns into itself)
		return false
	var r := posmod(rot + dir, 4)
	for kv in KICKS:
		var k: Vector2i = kv
		if fits(kind, r, px + k.x, py + k.y):
			rot = r
			px += k.x
			py += k.y
			_moved()
			Sfx.beep(880.0 if dir > 0 else 740.0, 0.045, 1, -18.0, 260.0)
			return true
	Sfx.beep(180.0, 0.04, 0, -24.0)
	return false

func _down(soft: bool) -> bool:
	if not fits(kind, rot, px, py + 1):
		return false
	py += 1
	if py > lowest:
		lowest = py
		lock_resets = 0
	lock_t = 0.0
	if soft:
		score += 1
	return true

func hard_drop() -> void:
	if mode != "play" or paused:
		return
	var n := 0
	while _down(false):
		n += 1
	score += 2 * n
	shake = 0.12
	Sfx.beep(220.0, 0.1, 0, -14.0, -150.0)
	Sfx.noise(0.08, -16.0)
	_lock()

func _lock() -> void:
	var out := true
	for v in cells(kind, rot):
		var y: int = py + v.y
		grid[y * COLS + px + v.x] = kind + 1
		if y >= HIDDEN:
			out = false
	Sfx.beep(140.0, 0.08, 1, -12.0, -40.0)
	if out:                                     # (laid all above the top: the site is full)
		_game_over()
		return
	var full: Array = []
	for y in range(ROWS + HIDDEN):
		var whole := true
		for x in range(COLS):
			if grid[y * COLS + x] == 0:
				whole = false
				break
		if whole:
			full.append(y)
	if full.is_empty():
		_spawn()
		return
	var n := full.size()
	score += int(PTS[mini(n, 4)]) * level
	lines += n
	clearing = full
	clear_t = CLEAR_T
	mode = "clear"
	for y in full:                              # (dust off the rows that go)
		for i in range(10):
			dust.append({"p": Vector2(rng.randf() * COLS, float(y - HIDDEN) + rng.randf()), "v": Vector2(rng.randf_range(-2.5, 2.5), rng.randf_range(-4.0, -1.0)), "life": rng.randf_range(0.5, 0.9)})
	if n >= 4:
		banner = "¡LADRILLAZO!"
		banner_t = 1.6
		shake = 0.35
		Sfx.jingle([392, 523, 659, 784, 1047, 1319], 0.07)
		Sfx.noise(0.35, -9.0)
	else:
		banner = Loc.t("lz_clear%d" % n)
		banner_t = 1.0
		Sfx.jingle([523, 659, 784, 988].slice(0, n + 1), 0.06)
	var lv := mini(MAX_LEVEL, 1 + lines / PER_LEVEL)
	if lv > level:
		level = lv
		banner = banner + "\n" + Loc.t("lz_level_up") % level
		banner_t = 1.8
		get_tree().create_timer(0.45).timeout.connect(Sfx.jingle.bind([587, 740, 880, 1175], 0.08))

func _finish_clear() -> void:
	clearing.sort()
	for y in clearing:                          # (top to bottom: each one shifts everything above it down a row)
		for yy in range(y, 0, -1):
			for x in range(COLS):
				grid[yy * COLS + x] = grid[(yy - 1) * COLS + x]
		for x in range(COLS):
			grid[x] = 0
	clearing.clear()
	mode = "play"
	_spawn()

func _game_over() -> void:
	mode = "over"
	over_t = 0.0
	choice = 0
	_release()
	_lead.stop()
	_bass.stop()
	last_score = score
	G.stats["ladrillazo_partidas"] = int(G.stats.get("ladrillazo_partidas", 0)) + 1
	if score > best:
		best = score
		new_best = score > 0
		G.stats["ladrillazo_mejor"] = best
		G.diario.publish("maquina")
	Sfx.jingle([392, 349, 311, 262, 196], 0.16)
	Sfx.noise(0.4, -12.0)
	Touch._context_tick()

# ================= time =================
func tick(dt: float) -> void:
	if not active:
		return
	_t += dt
	if not frozen and not paused:
		_run(dt)
	screen.queue_redraw()

func _run(dt: float) -> void:
	shake = maxf(0.0, shake - dt)
	banner_t = maxf(0.0, banner_t - dt)
	for d in dust:
		var v: Vector2 = d["v"]
		d["p"] = (d["p"] as Vector2) + v * dt
		v.y += 9.0 * dt
		d["v"] = v
		d["life"] = float(d["life"]) - dt
	dust = dust.filter(func(d): return d["life"] > 0.0)
	match mode:
		"over":
			over_t += dt
		"clear":
			_music(dt)
			clear_t -= dt
			if clear_t <= 0.0:
				_finish_clear()
		"play":
			_music(dt)
			if das_dir != 0:
				das_t -= dt
				while das_t <= 0.0:
					das_t += ARR
					if not shift(das_dir):
						break
			if mode != "play":
				return
			var every := fall_time(level)
			if held["d"]:
				every = minf(every, SOFT)
			fall_t += dt
			while fall_t >= every and mode == "play":
				fall_t -= every
				if not _down(held["d"]):
					fall_t = 0.0
					break
			if _grounded():
				lock_t += dt
				if lock_t >= LOCK:
					_lock()
			else:
				lock_t = 0.0

## the tune, an eighth at a time (a little quicker at each level)
func _music(dt: float) -> void:
	_beat_t -= dt
	if _beat_t > 0.0:
		return
	_beat_t += 30.0 / (BPM + 6.0 * (level - 1))
	var s := _step % LEAD.size()
	_step += 1
	var n: int = LEAD[s]
	if n > 0:
		_lead.stream = _note(n, false)
		_lead.volume_db = -15.0
		_lead.play()
	elif n < 0:
		_lead.stop()
	if s % 2 == 0:
		var bar := s / 8
		var root: int = ROOTS[bar]
		if bar == 6 and s % 8 >= 4:
			root = 45
		_bass.stream = _note(root + (7 if s % 4 == 2 else 0), true)
		_bass.volume_db = -11.0
		_bass.play()

func _note(midi: int, bass: bool) -> AudioStreamWAV:
	var key := midi * 2 + (1 if bass else 0)
	if _notes.has(key):
		return _notes[key]
	var rate := 22050
	var dur := 0.26 if bass else 0.2
	var n := int(rate * dur)
	var f := 440.0 * pow(2.0, (midi - 69) / 12.0)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	for i in range(n):
		var t := float(i) / rate
		ph = fmod(ph + f / rate, 1.0)
		var v := (4.0 * absf(ph - 0.5) - 1.0) if bass else (1.0 if ph < 0.25 else -1.0)      # (a triangle under, a thin square on top)
		var env := exp(-t * (5.0 if bass else 7.5)) * minf(1.0, t * 400.0) * minf(1.0, (dur - t) * 60.0)
		data.encode_s16(i * 2, int(clampf(v * env, -1.0, 1.0) * (14000.0 if bass else 8000.0)))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	_notes[key] = w
	return w

# ================= keys, buttons and fingers =================
func _input(e: InputEvent) -> void:
	if not active or frozen or e is InputEventMouseMotion or e is InputEventScreenDrag:
		return
	if mode == "title":
		if not e.is_pressed() or e.is_echo():
			return
		if e.is_action_pressed("m_accept") or e.is_action_pressed("interact") or (e.is_action_pressed("punch") and not e is InputEventMouseButton):
			_new_game()
		elif e.is_action_pressed("pause") or e.is_action_pressed("m_back") or e.is_action_pressed("handbrake"):
			Sfx.beep(520.0, 0.05, 1, -16.0)
			close()
		return
	if paused or mode == "over":
		_menu_input(e)
		return
	# playing (or the rows flashing)
	var dx := 0
	if (e is InputEventKey and e.is_action("left")) or e.is_action("m_left"):
		dx = -1
	elif (e is InputEventKey and e.is_action("right")) or e.is_action("m_right"):
		dx = 1
	if dx != 0:
		if e.is_echo():
			return
		var k := "l" if dx < 0 else "r"
		if e.is_pressed():
			if not held[k]:
				held[k] = true
				das_dir = dx
				das_t = DAS
				shift(dx)
		else:
			held[k] = false
			if das_dir == dx:
				das_dir = 1 if held["r"] else (-1 if held["l"] else 0)
				das_t = DAS
		return
	if (e is InputEventKey and e.is_action("back")) or e.is_action("m_down"):
		if e.is_echo():
			return
		if e.is_pressed():
			if not held["d"]:
				held["d"] = true
				if mode == "play" and _down(true):
					fall_t = 0.0
		else:
			held["d"] = false
		return
	if not e.is_pressed() or e.is_echo():
		return
	if e.is_action_pressed("pause"):
		_pause(true)
	elif e is InputEventKey and (e.physical_keycode == KEY_Q or e.physical_keycode == KEY_Z or e.keycode == KEY_Q or e.keycode == KEY_Z):
		rotate(-1)
	elif e is InputEventKey and (e.physical_keycode == KEY_X or e.keycode == KEY_X):
		rotate(1)
	elif e.is_action_pressed("handbrake"):
		hard_drop()
	elif e.is_action_pressed("punch") and not e is InputEventMouseButton:
		rotate(-1)
	elif e.is_action_pressed("interact") or e.is_action_pressed("m_up") or (e is InputEventKey and e.is_action_pressed("forward")):
		rotate(1)

## the pause and the end: two rows (Seguir/Otra, Dejar la máquina)
func _menu_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if mode == "over" and over_t < 0.8:          # (a drop hammered at the end does not walk you away)
		return
	if e.is_action_pressed("m_up") or e.is_action_pressed("m_down"):
		choice = 1 if e.is_action_pressed("m_down") else 0      # (not a toggle: a held stick repeats its step)
		Sfx.beep(660.0, 0.03, 1, -18.0)
	elif e.is_action_pressed("pause"):
		if paused:
			_pause(false)
		else:
			_pick(1)                            # (at the end, Escape, P, Start or a phone's Back: away from the machine)
	elif e.is_action_pressed("m_accept"):
		_pick(choice)
	elif e.is_action_pressed("interact"):
		_pick(0)
	elif e.is_action_pressed("handbrake") or e.is_action_pressed("m_back"):
		_pick(1)

func _pick(i: int) -> void:
	if i == 1:
		Sfx.beep(520.0, 0.05, 1, -16.0)
		close()
	elif paused:
		_pause(false)
	else:
		_new_game()

## (touch.gd) the buttons on the right for each moment; the stick on the left moves and goes down
func touch_buttons() -> Array:
	if not active:
		return []
	if mode == "title":
		return [[Loc.t("lz_b_start"), "interact", "big"], [Loc.t("lz_leave"), "m_back", ""]]
	if paused:
		return [[Loc.t("lz_resume"), "pause", "big"], [Loc.t("lz_leave"), "handbrake", ""]]
	if mode == "over":
		return [[Loc.t("lz_again"), "interact", "big"], [Loc.t("lz_leave"), "handbrake", ""]]
	return [[Loc.t("lz_b_turn"), "interact", "big"], [Loc.t("lz_b_drop"), "handbrake", ""], ["↺", "punch", ""], ["II", "pause", "top"]]

# ================= the tests =================
## an empty site and this piece where it is said (y counted from the top row you see)
func test_piece(k: int, r: int, x: int, row: int) -> void:
	kind = k
	rot = r
	px = x
	py = row + HIDDEN
	lowest = py
	lock_t = 0.0
	fall_t = 0.0

func test_cell(x: int, row: int, m := 7) -> void:
	grid[(row + HIDDEN) * COLS + x] = m

func cell(x: int, row: int) -> int:
	return grid[(row + HIDDEN) * COLS + x]

# ================= the picture =================
const INK := Color(0.12, 0.06, 0.04)
const CREAM := Color(0.98, 0.92, 0.78)
const YELLOW := Color(0.96, 0.74, 0.12)
const BRICK := Color(0.74, 0.29, 0.17)

func _draw_screen() -> void:
	var vs := screen.size
	var k := minf(vs.x / 1280.0, vs.y / 720.0)
	_draw_yard(vs, k)
	var cs := floorf(minf(vs.y * 0.86 / ROWS, vs.x * 0.46 / COLS))
	var bw := cs * COLS
	var bh := cs * ROWS
	var off := Vector2.ZERO
	if shake > 0.0:
		off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake * 22.0 * k
	var b0 := Vector2(floorf((vs.x - bw) / 2.0), floorf((vs.y - bh) / 2.0 + vs.y * 0.02)) + off
	_draw_scaffold(b0, bw, bh, cs)
	screen.draw_rect(Rect2(b0, Vector2(bw, bh)), Color(0.10, 0.08, 0.10))
	for x in range(1, COLS):                    # (a plumb line every column, faint)
		screen.draw_line(b0 + Vector2(x * cs, 0), b0 + Vector2(x * cs, bh), Color(0.17, 0.14, 0.16), 1.0)
	for y in range(ROWS):
		for x in range(COLS):
			var m: int = grid[(y + HIDDEN) * COLS + x]
			if m > 0:
				_tile(m, b0 + Vector2(x * cs, y * cs), cs, Color.WHITE)
	if mode == "clear":
		var on := fmod(clear_t * 14.0, 2.0) < 1.0
		for yv in clearing:
			var y: int = int(yv) - HIDDEN
			if y >= 0:
				screen.draw_rect(Rect2(b0 + Vector2(0, y * cs), Vector2(bw, cs)), Color(1.0, 0.97, 0.88, 0.75 if on else 0.3))
	if mode == "play":
		var gy := ghost_y()
		for v in cells(kind, rot):
			var gp := Vector2i(px + v.x, gy + v.y - HIDDEN)
			if gp.y >= 0:
				var r := Rect2(b0 + Vector2(gp.x * cs, gp.y * cs), Vector2(cs, cs)).grow(-2.0)
				screen.draw_rect(r, Color(CREAM, 0.08))
				screen.draw_rect(r, Color(CREAM, 0.45), false, 2.0)
		for v in cells(kind, rot):
			var y: int = py + v.y - HIDDEN
			if y >= 0:
				_tile(kind + 1, b0 + Vector2((px + v.x) * cs, y * cs), cs, Color.WHITE)
	for d in dust:
		var a := clampf(float(d["life"]) / 0.6, 0.0, 1.0)
		screen.draw_circle(b0 + d["p"] * cs, cs * 0.16 * (1.6 - a), Color(0.86, 0.78, 0.62, a * 0.8))
	_draw_panels(vs, k, b0, bw, bh, cs)
	if mode == "title":
		_over_board(b0, bw, bh, k, [Loc.t("lz_ready"), _press_text()], [], false)
	elif mode == "over":
		var lines_txt: Array = [Loc.t("lz_over"), Loc.t("lz_score") + "  " + str(score)]
		lines_txt.append(Loc.t("lz_new_best") if new_best else Loc.t("lz_best") + "  " + str(best))
		_over_board(b0, bw, bh, k, lines_txt, [Loc.t("lz_again"), Loc.t("lz_leave")], true)
	elif paused:
		_over_board(b0, bw, bh, k, [Loc.t("lz_paused")], [Loc.t("lz_resume"), Loc.t("lz_leave")], true)
	elif banner_t > 0.0 and banner != "":
		var pop := 1.0 + 0.25 * clampf((banner_t - 1.0) * 4.0, 0.0, 1.0)
		var sz := int(38.0 * k * pop)
		var rows := banner.split("\n")
		for i in range(rows.size()):
			_txt(rows[i], b0 + Vector2(bw / 2.0, bh * 0.42 + i * sz * 1.15), sz if i == 0 else int(sz * 0.6), YELLOW if i == 0 else CREAM, 1, INK, int(9 * k))

func _press_text() -> String:
	if Touch.on:
		return Loc.t("lz_touch_start")
	return Loc.t("lz_press") % (Controls.pad_label("a") if Controls.pad else Controls.key_name("interact"))

## a dark board over the site with lines of text, and rows to pick under them
func _over_board(b0: Vector2, bw: float, bh: float, k: float, texts: Array, rows: Array, dim: bool) -> void:
	var h := (texts.size() * 46.0 + rows.size() * 44.0 + 40.0) * k
	var r := Rect2(b0 + Vector2(10.0 * k, bh * 0.5 - h / 2.0), Vector2(bw - 20.0 * k, h))
	if dim:
		screen.draw_rect(Rect2(b0, Vector2(bw, bh)), Color(0.0, 0.0, 0.0, 0.45))
	screen.draw_rect(r, Color(0.08, 0.06, 0.07, 0.92))
	_hazard(Rect2(r.position, Vector2(r.size.x, 9.0 * k)), k)
	_hazard(Rect2(r.position + Vector2(0, r.size.y - 9.0 * k), Vector2(r.size.x, 9.0 * k)), k)
	var y := r.position.y + 50.0 * k
	for i in range(texts.size()):
		var sz := int((30.0 if i == 0 else 22.0) * k)
		_fit_txt(String(texts[i]), Vector2(r.get_center().x, y), sz, r.size.x - 16.0 * k, YELLOW if i == 0 else CREAM)
		y += 46.0 * k
	for i in range(rows.size()):
		var sel := i == choice
		var t := ("▶ " if sel else "") + String(rows[i])
		_fit_txt(t, Vector2(r.get_center().x, y + 4.0 * k), int(24.0 * k), r.size.x - 16.0 * k, CREAM if sel else Color(CREAM, 0.55))
		y += 44.0 * k

func _fit_txt(t: String, at: Vector2, sz: int, width: float, col: Color) -> void:
	var w := ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	if w > width and w > 0.0:
		sz = maxi(8, int(sz * width / w))
	_txt(t, at, sz, col, 1, INK, maxi(2, sz / 5))

func _txt(t: String, at: Vector2, sz: int, col: Color, align := 0, edge := INK, outline := 4) -> void:
	var font: Font = ThemeDB.fallback_font
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var x := at.x - (w * 0.5 if align == 1 else (w if align == 2 else 0.0))
	if outline > 0:
		screen.draw_string_outline(font, Vector2(x, at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, outline, edge)
	screen.draw_string(font, Vector2(x, at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)

func _tile(m: int, at: Vector2, cs: float, mod: Color) -> void:
	if m <= 0 or m >= tiles.size():
		return
	screen.draw_texture_rect(tiles[m], Rect2(at, Vector2(cs, cs)), false, mod)

## yellow and black stripes, as on the site's barriers
func _hazard(r: Rect2, k: float) -> void:
	screen.draw_rect(r, YELLOW)
	var step := 16.0 * k
	var x := r.position.x + 4.0 * k
	while x + r.size.y < r.end.x:
		screen.draw_line(Vector2(x, r.end.y), Vector2(x + r.size.y, r.position.y), INK, step * 0.32)
		x += step

## the scaffolding round the site: galvanised poles and boards, clamps at the joints
func _draw_scaffold(b0: Vector2, bw: float, bh: float, cs: float) -> void:
	var pole := Color(0.62, 0.64, 0.66)
	var dark := Color(0.32, 0.33, 0.35)
	var t := maxf(4.0, cs * 0.22)
	for sx in [-1.0, 1.0]:
		var x: float = b0.x - t * 1.4 if sx < 0 else b0.x + bw + t * 0.4
		screen.draw_rect(Rect2(Vector2(x, b0.y - cs * 0.9), Vector2(t, bh + cs * 1.4)), pole)
		screen.draw_rect(Rect2(Vector2(x + t * 0.65, b0.y - cs * 0.9), Vector2(t * 0.35, bh + cs * 1.4)), dark)
		for j in range(0, ROWS + 1, 6):
			screen.draw_rect(Rect2(Vector2(x - t * 0.35, b0.y + j * cs - t * 0.5), Vector2(t * 1.7, t)), dark)
	screen.draw_rect(Rect2(b0 + Vector2(-t * 1.8, -cs * 0.55), Vector2(bw + t * 3.6, t)), pole)
	screen.draw_rect(Rect2(b0 + Vector2(-t * 2.2, bh), Vector2(bw + t * 4.4, t * 1.6)), Color(0.55, 0.38, 0.22))      # (the board you stand on)
	screen.draw_rect(Rect2(b0 + Vector2(-t * 2.2, bh + t * 1.6), Vector2(bw + t * 4.4, t * 0.35)), Color(0.30, 0.20, 0.12))

## the builder's yard: a La Mancha sky going down, flats left as skeletons, a tower crane, pallets of brick, sand, a
## cement mixer
func _draw_yard(vs: Vector2, k: float) -> void:
	var horizon := vs.y * 0.72
	screen.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(vs.x, 0), Vector2(vs.x, horizon), Vector2(0, horizon)]),
		PackedColorArray([Color(0.17, 0.30, 0.55), Color(0.17, 0.30, 0.55), Color(0.98, 0.70, 0.42), Color(0.98, 0.70, 0.42)]))
	screen.draw_circle(Vector2(vs.x * 0.17, horizon - 18.0 * k), 46.0 * k, Color(1.0, 0.86, 0.56))
	# the flats nobody finished: concrete frames, the holes for windows, a «SE VENDE» on one
	var blocks := [[0.0, 0.13, 6], [0.11, 0.08, 4], [0.80, 0.11, 7], [0.90, 0.10, 5]]
	for bl in blocks:
		var x0: float = vs.x * float(bl[0])
		var w: float = vs.x * float(bl[1])
		var floors: int = bl[2]
		var fh := 34.0 * k
		var top := horizon - floors * fh
		screen.draw_rect(Rect2(Vector2(x0, top), Vector2(w, horizon - top)), Color(0.56, 0.54, 0.56))
		for f in range(floors):
			var n := int(w / (26.0 * k))
			for i in range(n):
				var wx := x0 + 6.0 * k + i * (w - 6.0 * k) / n
				screen.draw_rect(Rect2(Vector2(wx, top + f * fh + 7.0 * k), Vector2((w - 6.0 * k) / n - 6.0 * k, fh - 12.0 * k)), Color(0.22, 0.20, 0.24))
		for j in range(4):                      # (rods still sticking out of the top)
			var rx := x0 + w * (0.15 + j * 0.23)
			screen.draw_line(Vector2(rx, top), Vector2(rx, top - 12.0 * k), Color(0.45, 0.30, 0.22), 2.0 * k)
	var board := Rect2(Vector2(vs.x * 0.135, horizon - 1.9 * 34.0 * k), Vector2(vs.x * 0.07, 26.0 * k))
	screen.draw_rect(board, Color(0.96, 0.95, 0.9))
	_txt("SE VENDE", board.get_center() + Vector2(0, 7.0 * k), int(15.0 * k), Color(0.8, 0.1, 0.1), 1, INK, 0)
	# the ground
	screen.draw_polygon(PackedVector2Array([Vector2(0, horizon), Vector2(vs.x, horizon), Vector2(vs.x, vs.y), Vector2(0, vs.y)]),
		PackedColorArray([Color(0.66, 0.48, 0.30), Color(0.66, 0.48, 0.30), Color(0.47, 0.32, 0.20), Color(0.47, 0.32, 0.20)]))
	# the tower crane: its mast on the right, the jib across the top, a pallet of brick hanging from it
	var mast_x := vs.x * 0.955
	var jib_y := vs.y * 0.1
	_lattice(Vector2(mast_x, horizon + 10.0 * k), Vector2(mast_x, jib_y), 22.0 * k, YELLOW, k)
	_lattice(Vector2(vs.x * 0.52, jib_y), Vector2(vs.x + 20.0 * k, jib_y), 18.0 * k, YELLOW, k)
	screen.draw_rect(Rect2(Vector2(mast_x - 16.0 * k, jib_y + 9.0 * k), Vector2(32.0 * k, 26.0 * k)), Color(0.85, 0.62, 0.1))
	screen.draw_line(Vector2(mast_x, jib_y - 50.0 * k), Vector2(vs.x * 0.55, jib_y - 9.0 * k), YELLOW, 2.0 * k)
	screen.draw_rect(Rect2(Vector2(mast_x - 8.0 * k, jib_y - 50.0 * k), Vector2(16.0 * k, 41.0 * k)), YELLOW)
	# on the ground: pallets of brick and tile on the left, a heap of sand and the cement mixer on the right
	var gy := vs.y * 0.97
	var p := 22.0 * k
	for s in range(2):
		var x0 := vs.x * 0.03 + s * p * 4.6
		screen.draw_rect(Rect2(Vector2(x0 - 3.0 * k, gy - 8.0 * k), Vector2(p * 4.0 + 6.0 * k, 8.0 * k)), Color(0.55, 0.38, 0.22))
		for i in range(4):
			for j in range(3 - s):
				_tile(1 if s == 0 else 2, Vector2(x0 + i * p, gy - 8.0 * k - (j + 1) * p), p, Color.WHITE)
	var sand := Vector2(vs.x * 0.80, gy)
	screen.draw_colored_polygon(PackedVector2Array([sand + Vector2(-90.0 * k, 0), sand + Vector2(-30.0 * k, -62.0 * k), sand + Vector2(10.0 * k, -70.0 * k), sand + Vector2(80.0 * k, 0)]), Color(0.88, 0.74, 0.47))
	screen.draw_line(sand + Vector2(-12.0 * k, -64.0 * k), sand + Vector2(18.0 * k, -110.0 * k), Color(0.45, 0.32, 0.2), 4.0 * k)      # (a shovel in it)
	var mx := Vector2(vs.x * 0.92, gy - 46.0 * k)
	var drum := PackedVector2Array()
	for i in range(18):
		var a := TAU * i / 18.0
		drum.append(mx + Vector2(cos(a) * 38.0 * k, sin(a) * 28.0 * k).rotated(-0.45))
	screen.draw_colored_polygon(drum, Color(0.93, 0.42, 0.12))
	screen.draw_line(mx + Vector2(-30.0 * k, -6.0 * k).rotated(-0.45), mx + Vector2(30.0 * k, -6.0 * k).rotated(-0.45), Color(0.7, 0.28, 0.08), 3.0 * k)
	screen.draw_circle(mx + Vector2(34.0 * k, -18.0 * k).rotated(-0.45), 11.0 * k, Color(0.2, 0.16, 0.14))
	for sx in [-1.0, 1.0]:
		screen.draw_line(mx + Vector2(sx * 22.0 * k, 16.0 * k), mx + Vector2(sx * 30.0 * k, 46.0 * k), Color(0.25, 0.25, 0.27), 4.0 * k)
	screen.draw_circle(mx + Vector2(30.0 * k, 46.0 * k), 7.0 * k, INK)

func _lattice(a: Vector2, b: Vector2, w: float, col: Color, k: float) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * w * 0.5
	var th := maxf(1.5, 2.5 * k)
	screen.draw_line(a + n, b + n, col, th)
	screen.draw_line(a - n, b - n, col, th)
	var span := a.distance_to(b)
	var steps := maxi(1, int(span / w))
	for i in range(steps):
		var p0 := a + d * (i * span / steps)
		var p1 := a + d * ((i + 1) * span / steps)
		screen.draw_line(p0 + (n if i % 2 == 0 else -n), p1 + (-n if i % 2 == 0 else n), col, th * 0.7)

## the two boards either side: the name, a line and how to play on the left; what comes next and the numbers on the right
func _draw_panels(vs: Vector2, k: float, b0: Vector2, bw: float, bh: float, cs: float) -> void:
	var gap := 22.0 * k + cs * 0.4
	var pw := minf(b0.x - gap - 14.0 * k, 330.0 * k)
	# (the left board only as tall as what is on it: below it the yard shows, its pallets and the flats for sale)
	var font: Font = ThemeDB.fallback_font
	var name_sz := int(56.0 * k)
	var nw := font.get_string_size("LADRILLAZO", HORIZONTAL_ALIGNMENT_LEFT, -1, name_sz).x
	if nw > pw - 24.0 * k:
		name_sz = int(name_sz * (pw - 24.0 * k) / nw)
	var bc := floorf((pw - 24.0 * k) / 8.0)
	var tag_sz := int(18.0 * k)
	var tag_h := font.get_multiline_string_size(Loc.t("lz_tagline"), HORIZONTAL_ALIGNMENT_CENTER, pw - 28.0 * k, tag_sz).y
	var hint: String
	if Touch.on:
		hint = Loc.t("lz_hint_touch")
	elif Controls.pad:
		hint = Controls.pad_text(Loc.t("lz_hint_pad"))
	else:
		hint = Loc.t("lz_hint_keys") % [Controls.key_name("left"), Controls.key_name("right"), Controls.key_name("forward"), Controls.key_name("back"), Controls.key_name("handbrake"), Controls.key_name("pause")]
	var hs := int(15.0 * k)
	var hint_h := font.get_multiline_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, pw - 28.0 * k, hs).y
	var by := b0.y + 48.0 * k + name_sz
	var tag_y := by + bc + 18.0 * k
	var hint_y := tag_y + tag_h + 22.0 * k
	var left := Rect2(Vector2(b0.x - gap - pw, b0.y), Vector2(pw, minf(bh, hint_y + hint_h + 12.0 * k - b0.y)))
	var right := Rect2(Vector2(b0.x + bw + gap, b0.y), Vector2(pw, bh * 0.78))
	for r in [left, right]:
		screen.draw_rect(r, Color(0.07, 0.05, 0.06, 0.86))
		_hazard(Rect2(r.position, Vector2(r.size.x, 10.0 * k)), k)
	# the name, sized to the board, on a course of bricks
	_txt("LADRILLAZO", Vector2(left.get_center().x, left.position.y + 30.0 * k + name_sz), name_sz, BRICK, 1, CREAM, maxi(4, int(8 * k)))
	for i in range(8):
		_tile([1, 2, 3, 4, 5, 6, 7, 1][i], Vector2(left.get_center().x - bc * 4.0 + i * bc, by), bc, Color.WHITE)
	screen.draw_multiline_string(font, Vector2(left.position.x + 14.0 * k, tag_y + font.get_ascent(tag_sz)), Loc.t("lz_tagline"), HORIZONTAL_ALIGNMENT_CENTER, pw - 28.0 * k, tag_sz, -1, CREAM)
	screen.draw_line(Vector2(left.position.x + 20.0 * k, hint_y - 11.0 * k), Vector2(left.end.x - 20.0 * k, hint_y - 11.0 * k), Color(CREAM, 0.2), 1.0)
	screen.draw_multiline_string(font, Vector2(left.position.x + 14.0 * k, hint_y + font.get_ascent(hs)), hint, HORIZONTAL_ALIGNMENT_LEFT, pw - 28.0 * k, hs, -1, Color(CREAM, 0.85))
	var y: float
	# what comes next
	var x0 := right.position.x + 18.0 * k
	y = right.position.y + 46.0 * k
	_txt(Loc.t("lz_next"), Vector2(x0, y), int(20.0 * k), YELLOW, 0, INK, 0)
	var box := Rect2(Vector2(x0, y + 12.0 * k), Vector2(pw - 36.0 * k, cs * 2.8))
	screen.draw_rect(box, Color(0.10, 0.08, 0.10))
	screen.draw_rect(box, Color(0.62, 0.64, 0.66), false, 2.0)
	if (mode == "play" or mode == "clear" or mode == "over") and not queue.is_empty():
		var nk: int = queue[0]
		var nc := cs * 0.8
		var mn := Vector2i(9, 9)
		var mx := Vector2i(-9, -9)
		for v in cells(nk, 0):
			mn = Vector2i(mini(mn.x, v.x), mini(mn.y, v.y))
			mx = Vector2i(maxi(mx.x, v.x), maxi(mx.y, v.y))
		var size := Vector2(mx.x - mn.x + 1, mx.y - mn.y + 1) * nc
		var o := box.get_center() - size / 2.0
		for v in cells(nk, 0):
			_tile(nk + 1, o + Vector2(v.x - mn.x, v.y - mn.y) * nc, nc, Color.WHITE)
	y = box.end.y + 44.0 * k
	for row in [["lz_score", score], ["lz_level", level], ["lz_lines", lines], ["lz_best", maxi(best, score)]]:
		_txt(Loc.t(row[0]), Vector2(x0, y), int(18.0 * k), Color(CREAM, 0.7), 0, INK, 0)
		_txt(str(row[1]), Vector2(right.end.x - 18.0 * k, y + 30.0 * k), int(30.0 * k), CREAM, 2, INK, int(5 * k))
		y += 64.0 * k

# ================= the materials, as pixel tiles =================
func _make_tiles() -> Array:
	var out: Array = [null]
	for m in range(1, MATS.size()):
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		var r := RandomNumberGenerator.new()
		r.seed = 77 + m
		for y in range(16):
			for x in range(16):
				img.set_pixel(x, y, _texel(m, x, y, r))
		out.append(ImageTexture.create_from_image(img))
	return out

func _texel(m: int, x: int, y: int, r: RandomNumberGenerator) -> Color:
	var mortar := Color(0.80, 0.77, 0.70)
	var c: Color
	match m:
		1:   # ladrillo: red brick in running bond
			c = Color(0.66, 0.25, 0.15).lightened(r.randf_range(-0.05, 0.06))
			if y == 0 or y == 8 or (y < 8 and x == 0) or (y > 8 and x == 8):
				c = mortar
			elif y == 1 or y == 9:
				c = c.lightened(0.12)
		2:   # teja: two curved roof tiles, overlapping
			var arc := 0.72 + 0.4 * sin(PI * float(x % 8 + 0.5) / 8.0)
			c = Color(0.84, 0.43, 0.19) * arc
			c.a = 1.0
			if y == 0 or y == 8:
				c = Color(0.42, 0.18, 0.08)
			elif y == 1 or y == 9:
				c = c.lightened(0.15)
		3:   # adobe: mud and straw
			c = Color(0.78, 0.62, 0.40).lightened(r.randf_range(-0.07, 0.06))
			if r.randf() < 0.09:
				c = Color(0.93, 0.83, 0.50)
			if y == 0 or x == 0:
				c = Color(0.60, 0.46, 0.30)
		4:   # azulejo: white glaze, a blue flower, blue corners
			c = Color(0.94, 0.95, 0.97)
			var dx := absf(x - 7.5)
			var dy := absf(y - 7.5)
			if dx + dy <= 4.0:
				c = Color(0.13, 0.32, 0.68)
			if dx < 1.0 and dy < 1.0:
				c = Color(0.96, 0.76, 0.22)
			if minf(Vector2(x, y).length(), minf(Vector2(15 - x, y).length(), minf(Vector2(x, 15 - y).length(), Vector2(15 - x, 15 - y).length()))) < 3.2:
				c = Color(0.13, 0.32, 0.68)
			if x == 0 or y == 0:
				c = Color(0.74, 0.76, 0.80)
		5:   # cal: whitewash with an indigo skirting at the foot, as the houses of the town
			c = Color(0.96, 0.94, 0.87).lightened(r.randf_range(-0.03, 0.02))
			if y >= 12:
				c = Color(0.22, 0.33, 0.64).lightened(r.randf_range(-0.03, 0.04))
			elif y == 11:
				c = Color(0.55, 0.55, 0.58)
			if x == 0 or y == 0:
				c = c.darkened(0.12)
		6:   # piedra: rough stone laid with mortar
			var stone := 0
			if y < 6:
				stone = 0 if x < 9 else 1
			elif y < 11:
				stone = 2 if x < 4 else (3 if x < 12 else 4)
			else:
				stone = 5 if x < 7 else 6
			c = Color(0.60, 0.58, 0.53).lightened([0.0, 0.08, -0.06, 0.04, -0.02, 0.1, -0.08][stone] + r.randf_range(-0.04, 0.04))
			if y == 0 or y == 6 or y == 11 or x == 0 or (y < 6 and x == 9) or (y > 6 and y < 11 and (x == 4 or x == 12)) or (y > 11 and x == 7):
				c = mortar.darkened(0.1)
		7:   # bloque: a clay block, its hollows showing
			c = Color(0.74, 0.45, 0.31).lightened(r.randf_range(-0.03, 0.03))
			if (y >= 3 and y <= 5) or (y >= 10 and y <= 12):
				if (x >= 2 and x <= 4) or (x >= 6 and x <= 9) or (x >= 11 and x <= 13):
					c = Color(0.33, 0.19, 0.13)
			if y == 0 or x == 0:
				c = mortar
	if x == 15 or y == 15:
		c = c.darkened(0.25)
	return c
