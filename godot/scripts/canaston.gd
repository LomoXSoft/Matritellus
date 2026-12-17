extends CanvasLayer
## CANASTÓN: the basketball machine of the Galaxy Recress (the user, 14 Dec 2026: «Añade un juego de canasta, que la
## pelota se mueva a izquierda y derecha sola y tu tengas que pulsar para pararla y mantener para el indicador de fuerza
## (que sube y baja hasta que lo sueltas). Se buscará la puntuación máxima en 60 segundos»; Sistemas's additions to it,
## approved the same day: «Si, con mejoras. CANASTÓN me gusta»):
##   - the ball at your end slides left and right on its own: press and it stops there (the aim); keep it held and the
##     power bar goes up and down; let go and it flies;
##   - a green band on the bar: let go in it with the ball in line with the hoop and it goes in clean (3 points); a
##     little off, in the power or the aim, it hits the rim and drops in (2) or out; further off, short, long or wide;
##   - three in a row and the ball is «¡EN LLAMAS!»: every basket counts double until you miss;
##   - the more you score the quicker the ball slides and the narrower the green; the last MOVING_T seconds the hoop
##     goes from side to side (aim where it will be: the ball takes FLIGHT seconds to get there);
##   - the last GOLD_T seconds a siren, and every basket counts double (with the fire, four times);
##   - GAME_T seconds; a ball in the air when the buzzer goes still counts;
##   - PRICE euro a game, nothing won but the score: the best is G.stats["canaston_mejor"], shown on the machine in the
##     hall too (recress_sala.gd canaston_best).
## The machine is the hall's basketball one by the way in on the right (recress_sala.gd _hall_models "canasta", the spot
## beside it recress_sala.canaston_spot; recress.gd at_canaston). Like LADRILLAZO, while it is on the phase is
## "canaston": the town waits (game.gd does not tick it), its 3D is not drawn, and this layer reads its own keys
## (_input). What you see is drawn here: the machine from where you stand, in perspective, every point of it in metres
## as the model's (hoop 1.76 m up, 2.2 m off) and projected (_proj).
## Controls: the action button held and let go (E, Space or Enter; A or B on a pad; «Tirar» on a phone); P, Esc or
## Start pauses. Tests: tools/run_tests.py canaston [--window] (canaston_pruebas.gd).

const PRICE := 1
const GAME_T := 60.0
const MOVING_T := 20.0           # the last this many seconds the hoop moves...
const GOLD_T := 10.0             # ...and the last this many every basket counts double
const COUNT_T := 2.4             # «3, 2, 1» before the clock starts
const FIRE_AT := 3               # baskets in a row to set the ball on fire
const SLIDE_X := 0.30            # how far either side the ball at your end slides (m)
const SLIDE_PERIOD := 1.7        # seconds there and back, at first...
const SLIDE_PER := 0.035         # ...quicker by this for every basket...
const SLIDE_FAST := 2.2          # ...up to this many times as quick
const POWER_PERIOD := 1.3        # the power bar up and down
const IDEAL := 0.72              # the power that takes it to the hoop
const GREEN := 0.075             # half the green band, at first...
const GREEN_PER := 0.0008        # ...narrower by this for every basket...
const GREEN_MIN := 0.05          # ...down to this
const RIM_P := 0.15              # past the green by less than this: the rim
const AIM_CLEAN := 0.065         # the ball's middle this near the hoop's (m): clean, with the power in the green
const AIM_RIM := 0.20            # this near: the rim
const FLIGHT := 0.72             # seconds from your hand to the hoop
const NEXT_AFTER := 0.32         # the next ball is in your hand this long after you let go
const HOOP_SWING := 0.20         # the moving hoop: how far either side (m)...
const HOOP_PERIOD := 3.2         # ...and how long there and back
const PTS_CLEAN := 3
const PTS_RIM := 2
## the machine, in metres, as the model in the hall (assets/recreativas/canasta.glb): x across, y up, z away from you
const LANE_W := 0.45             # half the inside of the cage
const LONG := 2.45               # the cage's length, to its back wall
const BALL_R := 0.085
const HOOP_R := 0.16
const HOOP := Vector3(0.0, 1.76, 2.2)
const BOARD_Z := 2.40
const BOARD := Rect2(-0.36, 1.70, 0.72, 0.48)          # (x, y, width, height on the board's plane)
const START := Vector3(0.0, 0.92, 0.18)                # the ball in your hand
const CAM := Vector3(0.0, 1.25, -1.2)                  # your eyes
const SHOOT_ACTS := ["interact", "m_accept", "handbrake"]

var G
var screen: Control
var active := false
var mode := ""                   # "title", "count", "play", "over"
var paused := false
var frozen := false              # (the tests: the picture holds still)
var choice := 0
var score := 0
var best := 0
var new_best := false
var played := 0                  # games begun at the machine this time
var last_score := -1
var clock := 0.0                 # seconds since the whistle
var time_left := GAME_T
var count_t := 0.0
var buzzed := false
var over_wait := 0.0
var over_t := 0.0
var shot_state := "aim"          # "aim" (the ball slides), "power" (held: the bar goes), "wait" (the next ball), "done"
var aim_x := 0.0
var aim_phase := 0.0
var power := 0.0
var power_phase := 0.0
var next_t := 0.0
var hold_action := ""
var streak := 0
var best_streak := 0
var baskets := 0
var shots := 0
var cleans := 0
var balls: Array = []            # in the air or rolling back: {segs, i, u, pos, kind, gold, scored, hx, trail, spin}
var floaters: Array = []         # «+3» going up from the hoop
var hoop_x := 0.0
var gold_on := false
var moving_on := false
var net_t := 0.0
var rim_t := 0.0
var banner := ""
var banner_t := 0.0
var banner_col := Color.WHITE
var banner_dur := 1.0
var rng := RandomNumberGenerator.new()
var _phase_was := ""
var _mouse_was := Input.MOUSE_MODE_CAPTURED
var _3d_was := false
var _t := 0.0
var _last_beep := 99
var _f := 720.0                  # (the projection: set each picture from the screen's size)
var _cx := 640.0
var _cy := 396.0
var _bokeh: Array = []

func setup(game) -> void:
	G = game
	layer = 70                   # (over the town's HUD, under the touch buttons: 90)
	visible = false
	set_process_input(false)
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.draw.connect(_draw_screen)
	add_child(screen)
	rng.randomize()
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in range(14):                          # (the hall's lights, out of focus behind the machine)
		_bokeh.append([Vector2(r.randf(), r.randf_range(0.05, 0.95)), r.randf_range(0.03, 0.09), [CYAN, MAGENTA, YELLOW, VIOLET][i % 4]])

# ================= in and out =================
## at the machine (game.gd, the action button): it lights up, with its title
func start(force := false) -> void:
	if active or (not force and not G.recress.at_canaston(G.player.p)):
		return
	active = true
	visible = true
	paused = false
	frozen = false
	played = 0
	last_score = -1
	_phase_was = G.phase
	_mouse_was = Input.mouse_mode
	_3d_was = G.get_viewport().disable_3d
	G.phase = "canaston"
	G.hud.set_prompt("")
	G.get_viewport().disable_3d = true          # (nothing of the town is drawn behind the machine)
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	best = int(G.stats.get("canaston_mejor", 0))
	Ambience.music("")
	set_process_input(true)
	_title()
	Sfx.jingle([523, 784, 1047], 0.07)

## away from the machine: back in the hall beside it, as you were
func close() -> void:
	if not active:
		return
	active = false
	visible = false
	paused = false
	frozen = false
	mode = ""
	set_process_input(false)
	hold_action = ""
	G.phase = _phase_was
	G.get_viewport().disable_3d = _3d_was
	Input.mouse_mode = _mouse_was
	G._input_lock = 0.18
	Touch._context_tick()
	G._update_audio(0.0)
	if last_score >= 0:
		G.hud.toast(Loc.t("cn_t_score") % [last_score, best], 3.5)

func _title() -> void:
	mode = "title"
	choice = 0
	banner = ""
	banner_t = 0.0
	shot_state = "aim"
	hold_action = ""
	hoop_x = 0.0
	Touch._context_tick()

## a euro in the slot, and a game; false (and a word on the screen) with no euro to put in
func pay_and_start() -> bool:
	if G.money < PRICE:
		_say(Loc.t("cn_broke"), RED, 2.2)
		Sfx.beep(196.0, 0.14, 1, -16.0)
		return false
	G.money -= PRICE
	G._refresh_counts()
	G.stats["canaston_partidas"] = int(G.stats.get("canaston_partidas", 0)) + 1
	Sfx.jingle([988, 1319], 0.06)
	_new_game()
	return true

func _new_game() -> void:
	score = 0
	streak = 0
	best_streak = 0
	baskets = 0
	shots = 0
	cleans = 0
	new_best = false
	played += 1
	balls.clear()
	floaters.clear()
	clock = 0.0
	time_left = GAME_T
	count_t = COUNT_T
	buzzed = false
	over_wait = 0.0
	shot_state = "aim"
	aim_phase = 0.0
	aim_x = 0.0
	power = 0.0
	hold_action = ""
	gold_on = false
	moving_on = false
	hoop_x = 0.0
	banner = ""
	banner_t = 0.0
	paused = false
	_last_beep = 99
	mode = "count"
	Touch._context_tick()

func _pause(on: bool) -> void:
	paused = on
	choice = 0
	if on and shot_state == "power":             # (held when it paused: the ball back to sliding, not thrown)
		shot_state = "aim"
	hold_action = ""
	Sfx.beep(520.0, 0.05, 1, -16.0)
	Touch._context_tick()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and active and not paused and (mode == "play" or mode == "count"):
		_pause(true)

func _game_over() -> void:
	mode = "over"
	over_t = 0.0
	choice = 0
	hold_action = ""
	last_score = score
	G.stats["canaston_canastas"] = int(G.stats.get("canaston_canastas", 0)) + baskets
	if score > best:
		best = score
		new_best = score > 0
		G.stats["canaston_mejor"] = best
		G.diario.publish("maquina")
		var hall = G.recress.sala if G.get("recress") != null else null
		if hall != null and hall.has_method("canaston_best"):
			hall.canaston_best(best)
	if new_best:
		Sfx.jingle([659, 784, 988, 1319, 1568], 0.1)
	else:
		Sfx.jingle([784, 659, 523], 0.12)
	Touch._context_tick()

# ================= the rules =================
## 0 -> 1 -> 0 -> -1 -> 0 as ph goes from 0 to 1 (the ball across and back)
static func tri(ph: float) -> float:
	ph = fposmod(ph, 1.0)
	if ph < 0.25:
		return ph * 4.0
	if ph < 0.75:
		return 2.0 - ph * 4.0
	return ph * 4.0 - 4.0

## 0 -> 1 -> 0 as ph goes from 0 to 1 (the power bar)
static func bar(ph: float) -> float:
	return 1.0 - absf(1.0 - 2.0 * fposmod(ph, 1.0))

func slide_speed() -> float:
	return 1.0 + minf(SLIDE_FAST - 1.0, SLIDE_PER * baskets)

func green() -> float:
	return maxf(GREEN_MIN, GREEN - GREEN_PER * baskets)

## where the hoop is so many seconds after the whistle (still till the last MOVING_T)
static func hoop_at(c: float) -> float:
	var m := c - (GAME_T - MOVING_T)
	return 0.0 if m <= 0.0 else HOOP_SWING * sin(TAU * m / HOOP_PERIOD)

## what a ball let go from x with this power does, the hoop at hx when it gets there: "clean", "rim_in", "rim_out",
## "short", "long" or "wide"
func judge(x: float, p: float, hx: float) -> String:
	var dx := absf(x - hx)
	var dp := absf(p - IDEAL)
	var g := green()
	if dx <= AIM_CLEAN and dp <= g:
		return "clean"
	if dx <= AIM_RIM and dp <= g + RIM_P:
		var q := maxf(dx / AIM_RIM, maxf(0.0, dp - g) / RIM_P)
		return "rim_in" if rng.randf() < 0.8 - 0.55 * q else "rim_out"
	if dp > g + RIM_P:
		return "short" if p < IDEAL else "long"
	return "wide"

## pressed: the ball stops where it is, and the bar starts
func press(act: String) -> void:
	if mode != "play" or shot_state != "aim" or paused:
		return
	shot_state = "power"
	power_phase = 0.0
	power = 0.0
	hold_action = act
	Sfx.beep(330.0, 0.04, 1, -20.0)

## let go: it flies
func release(act: String) -> void:
	if shot_state != "power" or act != hold_action:
		return
	shoot(power)

func shoot(p: float) -> Dictionary:
	shots += 1
	shot_state = "wait"
	next_t = NEXT_AFTER
	hold_action = ""
	var x := aim_x
	var hx := hoop_at(clock + FLIGHT)
	var kind := judge(x, p, hx)
	var b := {"segs": _path(kind, x, p, hx), "i": 0, "u": 0.0, "start": Vector3(x, START.y, START.z), "pos": Vector3(x, START.y, START.z),
		"kind": kind, "power": p, "gold": time_left <= GOLD_T and mode == "play", "scored": false, "hx": hx, "shift": 0.0,
		"trail": [], "spin": rng.randf() * TAU, "done": false}
	balls.append(b)
	Sfx.beep(180.0, 0.09, 4, -24.0)
	return b

## the floor of the cage under z: it rises to the back, so the balls roll back to you
static func floor_y(z: float) -> float:
	return 0.74 + 0.1 * clampf(z / LONG, 0.0, 1.0)

## the way a ball goes, in pieces: each from where the last ended, `to` in `t` seconds, `arc` m higher at its middle;
## "score": the moment it counts; "follow": it moves with the hoop meanwhile; "snd": what it hits at the end
func _path(kind: String, x: float, p: float, hx: float) -> Array:
	var r := BALL_R
	var segs: Array = []
	var top := HOOP.y + 0.42                     # (how high it goes on its way: under the cage's roof of netting)
	match kind:
		"clean":
			segs.append({"to": Vector3(hx, HOOP.y + 0.04, HOOP.z), "t": FLIGHT, "arc": top - (START.y + HOOP.y) / 2.0, "score": true, "snd": "swish"})
			segs.append({"to": Vector3(hx, HOOP.y - 0.5, HOOP.z), "t": 0.2, "arc": 0.0, "follow": true})
		"rim_in", "rim_out":
			var side := signf(x - hx) if absf(x - hx) > AIM_CLEAN * 0.5 else 0.0
			var dz := clampf((p - IDEAL) * 0.9, -HOOP_R, HOOP_R) if side == 0.0 else 0.0
			var at := Vector3(hx + side * (HOOP_R - 0.02), HOOP.y + r * 0.7, HOOP.z + dz * 0.8)
			segs.append({"to": at, "t": FLIGHT, "arc": top - (START.y + at.y) / 2.0, "snd": "rim", "follow": true})
			if kind == "rim_in":
				segs.append({"to": Vector3(lerpf(at.x, hx, 0.55), HOOP.y + r * 0.6, lerpf(at.z, HOOP.z, 0.5)), "t": 0.3, "arc": 0.16, "snd": "rim", "follow": true})
				segs.append({"to": Vector3(hx, HOOP.y + 0.02, HOOP.z), "t": 0.22, "arc": 0.07, "score": true, "snd": "swish", "follow": true})
				segs.append({"to": Vector3(hx, HOOP.y - 0.5, HOOP.z), "t": 0.2, "arc": 0.0, "follow": true})
			else:
				segs[0]["score"] = true
				var out_x := clampf(at.x + (side if side != 0.0 else (1.0 if rng.randf() < 0.5 else -1.0)) * 0.3, -LANE_W + r, LANE_W - r)
				var out_z := HOOP.z - 0.55 if dz <= 0.0 else HOOP.z - 0.2
				segs.append({"to": Vector3(out_x, floor_y(out_z) + r, out_z), "t": 0.5, "arc": 0.4, "snd": "floor"})
		"short":
			var zl := clampf(HOOP.z - (IDEAL - p) * 4.0, 0.75, HOOP.z - 0.35)
			var to := Vector3(x, floor_y(zl) + r, zl)
			segs.append({"to": to, "t": FLIGHT * lerpf(0.6, 0.95, clampf(p / IDEAL, 0.0, 1.0)), "arc": lerpf(0.3, top - (START.y + to.y) / 2.0, clampf(p / IDEAL, 0.0, 1.0)), "score": true, "snd": "floor"})
		"long":
			var hit := Vector3(clampf(x, -LANE_W + r, LANE_W - r), minf(HOOP.y + 0.3 + (p - IDEAL) * 1.2, 2.4), BOARD_Z - r)
			segs.append({"to": hit, "t": FLIGHT, "arc": top + 0.15 - (START.y + hit.y) / 2.0, "score": true, "snd": "board"})
			segs.append({"to": Vector3(hit.x, floor_y(1.7) + r, 1.7), "t": 0.45, "arc": 0.12, "snd": "floor"})
		_:                                       # "wide": past the hoop's side, and down
			var by := Vector3(x, HOOP.y - 0.02, HOOP.z)
			segs.append({"to": by, "t": FLIGHT, "arc": top - (START.y + by.y) / 2.0, "score": true})
			segs.append({"to": Vector3(x, floor_y(2.3) + r, 2.3), "t": 0.32, "arc": 0.0, "snd": "floor"})
	var last: Vector3 = segs[-1]["to"]
	var z1 := minf(last.z, 1.9)                  # and back down the ramp to you, a bounce and a roll
	if last.y > floor_y(z1) + r + 0.05:
		segs.append({"to": Vector3(last.x, floor_y(z1) + r, z1), "t": 0.28, "arc": 0.0, "snd": "floor"})
	segs.append({"to": Vector3(last.x * 0.6, floor_y(z1 - 0.7) + r, z1 - 0.7), "t": 0.42, "arc": 0.16, "snd": "floor"})
	segs.append({"to": Vector3(last.x * 0.3, floor_y(0.15) + r, 0.15), "t": 0.75, "arc": 0.0, "fade": true})
	return segs

## the balls go their ways; what each does counts when it gets there
func _balls(dt: float) -> void:
	for b in balls:
		var segs: Array = b["segs"]
		b["u"] = float(b["u"]) + dt / float(segs[int(b["i"])]["t"])
		while float(b["u"]) >= 1.0 and not b["done"]:
			var sg: Dictionary = segs[int(b["i"])]
			if sg.get("score", false) and not b["scored"]:
				_resolve(b)
			_hit_sound(String(sg.get("snd", "")), b)
			if int(b["i"]) + 1 >= segs.size():
				b["done"] = true
				break
			if sg.get("follow", false) and not (segs[int(b["i"]) + 1] as Dictionary).get("follow", false):
				b["shift"] = hoop_x - float(b["hx"])     # (out of the hoop: where it moved it, kept from here on)
			b["u"] = float(b["u"]) - 1.0
			b["i"] = int(b["i"]) + 1
		b["pos"] = ball_pos(b)
		b["spin"] = float(b["spin"]) + dt * (9.0 if int(b["i"]) == 0 else 5.0)
		if _fire_for(b):
			var tr: Array = b["trail"]
			tr.push_front(b["pos"])
			if tr.size() > 7:
				tr.pop_back()
	balls = balls.filter(func(b): return not b["done"])

## where a ball is now, on its piece of the way
func ball_pos(b: Dictionary) -> Vector3:
	var segs: Array = b["segs"]
	var i: int = mini(int(b["i"]), segs.size() - 1)
	var sg: Dictionary = segs[i]
	var from: Vector3 = segs[i - 1]["to"] if i > 0 else b["start"]
	var u := clampf(float(b["u"]), 0.0, 1.0)
	var p: Vector3 = from.lerp(sg["to"], u)
	p.y += float(sg["arc"]) * 4.0 * u * (1.0 - u)
	if sg.get("follow", false):                  # (with the hoop as it moves: from nothing at your hand to all of it there)
		p.x += (hoop_x - float(b["hx"])) * (u if i == 0 else 1.0)
	else:
		p.x += float(b["shift"])
	p.x = clampf(p.x, -LANE_W + BALL_R, LANE_W - BALL_R)
	return p

func _fire_for(b: Dictionary) -> bool:
	return streak >= FIRE_AT and not b["scored"] and int(b["i"]) == 0

func _resolve(b: Dictionary) -> void:
	b["scored"] = true
	var kind: String = b["kind"]
	if kind == "clean" or kind == "rim_in":
		var mult := 1
		if streak >= FIRE_AT:
			mult *= 2
		if b["gold"]:
			mult *= 2
		var got := (PTS_CLEAN if kind == "clean" else PTS_RIM) * mult
		score += got
		baskets += 1
		if kind == "clean":
			cleans += 1
		streak += 1
		best_streak = maxi(best_streak, streak)
		net_t = 0.5
		floaters.append({"txt": "+%d" % got, "t": 0.0, "x": hoop_x, "col": (ORANGE if mult > 1 else CREAM)})
		if streak == FIRE_AT:
			_say(Loc.t("cn_fire"), ORANGE, 1.3)
			Sfx.jingle([523, 659, 784, 1047], 0.06)
		elif kind == "clean":
			_say(Loc.t("cn_clean"), GREEN_C, 0.8)
			Sfx.jingle([784, 1047], 0.05)
		else:
			_say(Loc.t("cn_in"), CREAM, 0.8)
			Sfx.jingle([659, 880], 0.05)
	else:
		if streak >= FIRE_AT:
			_say(Loc.t("cn_fire_out"), RED, 0.9)
		else:
			_say(Loc.t("cn_" + kind), RED if kind != "rim_out" else YELLOW, 0.8)
		streak = 0

func _hit_sound(snd: String, b: Dictionary) -> void:
	match snd:
		"rim":
			rim_t = 0.35
			Sfx.beep(1480.0, 0.07, 1, -15.0)
			Sfx.beep(2210.0, 0.05, 2, -20.0)
		"swish":
			Sfx.beep(900.0, 0.14, 4, -22.0)
		"board":
			Sfx.beep(150.0, 0.09, 2, -12.0)
		"floor":
			Sfx.beep(105.0, 0.06, 2, -18.0 - float(b["i"]) * 1.5)

func _say(t: String, col: Color, dur: float) -> void:
	banner = t
	banner_col = col
	banner_t = dur
	banner_dur = dur

# ================= time =================
func tick(dt: float) -> void:
	if not active:
		return
	_t += dt
	if not frozen and not paused:
		_run(dt)
	screen.queue_redraw()

func _run(dt: float) -> void:
	banner_t = maxf(0.0, banner_t - dt)
	net_t = maxf(0.0, net_t - dt)
	rim_t = maxf(0.0, rim_t - dt)
	for f in floaters:
		f["t"] = float(f["t"]) + dt
	floaters = floaters.filter(func(f): return float(f["t"]) < 1.1)
	match mode:
		"count":
			count_t -= dt
			var n := int(ceil(count_t / (COUNT_T / 3.0)))
			if n != _last_beep and n > 0:
				_last_beep = n
				Sfx.beep(660.0, 0.1, 0, -16.0)
			if count_t <= 0.0:
				mode = "play"
				_say(Loc.t("cn_go"), YELLOW, 0.9)
				Sfx.beep(1320.0, 0.3, 0, -14.0)
				Touch._context_tick()
			_balls(dt)
		"play":
			clock += dt
			time_left = maxf(0.0, GAME_T - clock)
			if not moving_on and time_left <= MOVING_T:
				moving_on = true
				_say(Loc.t("cn_moving"), CYAN, 1.4)
				Sfx.jingle([440, 554, 659], 0.07)
			if not gold_on and time_left <= GOLD_T:
				gold_on = true
				_say(Loc.t("cn_gold"), YELLOW, 1.6)
				Sfx.beep(620.0, 0.55, 3, -13.0, 520.0)
				Sfx.beep(1140.0, 0.55, 3, -17.0, -520.0)
			hoop_x = hoop_at(clock)
			if time_left <= 0.0 and not buzzed:
				buzzed = true
				shot_state = "done"
				hold_action = ""
				_say(Loc.t("cn_time"), RED, 1.4)
				Sfx.beep(196.0, 0.9, 0, -9.0)
				Touch._context_tick()
			match shot_state:
				"aim":
					aim_phase += dt * slide_speed() / SLIDE_PERIOD
					aim_x = SLIDE_X * tri(aim_phase)
				"power":
					power_phase += dt / POWER_PERIOD
					power = bar(power_phase)
				"wait":
					next_t -= dt
					if next_t <= 0.0:
						shot_state = "aim"
			_balls(dt)
			if buzzed and balls.all(func(b): return b["scored"]):
				over_wait += dt
				if over_wait > 0.8:
					_game_over()
		_:
			over_t += dt
			_balls(dt)

# ================= the keys =================
func _input(e: InputEvent) -> void:
	if not active or frozen or e is InputEventMouseMotion or e is InputEventScreenDrag:
		return
	if mode == "title":
		if not e.is_pressed() or e.is_echo():
			return
		if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			pay_and_start()
		elif e.is_action_pressed("pause") or e.is_action_pressed("m_back") or e.is_action_pressed("handbrake"):
			Sfx.beep(520.0, 0.05, 1, -16.0)
			close()
		return
	if paused or mode == "over":
		_menu_input(e)
		return
	if e.is_echo():
		return
	if e.is_pressed() and e.is_action_pressed("pause"):
		_pause(true)
		return
	if e is InputEventMouseButton:
		return
	for act in SHOOT_ACTS:
		if e.is_action(act):
			if e.is_pressed():
				press(act)
			else:
				release(act)
			return

## the pause and the end: two rows (Seguir/Otra, Dejar la máquina)
func _menu_input(e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo():
		return
	if mode == "over" and over_t < 0.9:          # (a button still hammered at the end does not pay for another)
		return
	if e.is_action_pressed("m_up") or e.is_action_pressed("m_down"):
		choice = 1 if e.is_action_pressed("m_down") else 0
		Sfx.beep(660.0, 0.03, 1, -18.0)
	elif e.is_action_pressed("pause"):
		if paused:
			_pause(false)
		else:
			_pick(1)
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
		pay_and_start()

## (touch.gd) the buttons on the right for each moment
func touch_buttons() -> Array:
	if not active:
		return []
	if mode == "title":
		return [[Loc.t("cn_b_start") % PRICE, "interact", "big"], [Loc.t("cn_leave"), "m_back", ""]]
	if paused:
		return [[Loc.t("cn_resume"), "pause", "big"], [Loc.t("cn_leave"), "handbrake", ""]]
	if mode == "over":
		return [[Loc.t("cn_again") % PRICE, "interact", "big"], [Loc.t("cn_leave"), "handbrake", ""]]
	return [[Loc.t("cn_b_shoot"), "interact", "big"], ["II", "pause", "top"]]

# ================= the picture =================
const INK := Color(0.07, 0.04, 0.09)
const CREAM := Color(0.99, 0.94, 0.84)
const YELLOW := Color(1.0, 0.82, 0.18)
const ORANGE := Color(1.0, 0.52, 0.1)
const RED := Color(1.0, 0.22, 0.16)
const GREEN_C := Color(0.3, 0.98, 0.42)
const CYAN := Color(0.24, 0.94, 1.0)
const MAGENTA := Color(1.0, 0.26, 0.92)
const VIOLET := Color(0.62, 0.32, 1.0)

## a point of the machine on the screen: x, y and how many pixels a metre is there
func _proj(p: Vector3) -> Vector3:
	var s := _f / maxf(0.05, p.z - CAM.z)
	return Vector3(_cx + p.x * s, _cy - (p.y - CAM.y) * s, s)

func _p2(p: Vector3) -> Vector2:
	var q := _proj(p)
	return Vector2(q.x, q.y)

func _draw_screen() -> void:
	var vs := screen.size
	var k := minf(vs.x / 1280.0, vs.y / 720.0)
	_f = vs.y * 1.0
	_cx = vs.x * 0.5
	_cy = vs.y * 0.55
	_draw_hall(vs)
	_draw_cage()
	_draw_board(k)
	_draw_hoop(false)
	var near: Array = []
	for b in balls:                              # (shadows on the ramp first)
		var bp: Vector3 = b["pos"]
		var sh := _proj(Vector3(bp.x, floor_y(bp.z), bp.z))
		var hgt := clampf((bp.y - floor_y(bp.z)) / 1.6, 0.0, 1.0)
		_ellipse(Vector2(sh.x, sh.y), BALL_R * sh.z * (1.0 - hgt * 0.4), BALL_R * sh.z * 0.32 * (1.0 - hgt * 0.4), Color(0, 0, 0, 0.35 * (1.0 - hgt)))
	var order := balls.duplicate()
	order.sort_custom(func(a, b2): return (a["pos"] as Vector3).z > (b2["pos"] as Vector3).z)
	for b in order:
		var bp: Vector3 = b["pos"]
		if bp.z > HOOP.z - HOOP_R - 0.05 and bp.y < HOOP.y + 0.03:
			_draw_ball(b)                       # (in the hoop or under it: behind its front half and the net's)
		else:
			near.append(b)
	_draw_hoop(true)
	for b in near:
		_draw_ball(b)
	if mode in ["title", "count", "play"] and shot_state in ["aim", "power", "wait"]:
		var hand := Vector3(aim_x if mode == "play" else 0.0, START.y, START.z)
		var lift := 0.0
		if shot_state == "wait":
			lift = -clampf(next_t / NEXT_AFTER, 0.0, 1.0) * 0.25          # (the next one comes up from the return)
		hand.y += lift
		var sh := _proj(Vector3(hand.x, floor_y(hand.z), hand.z))
		_ellipse(Vector2(sh.x, sh.y), BALL_R * sh.z, BALL_R * sh.z * 0.3, Color(0, 0, 0, 0.3))
		_ball_at(_proj(hand), aim_phase * 2.0, streak >= FIRE_AT and mode == "play", 1.0, [])
	_draw_front(k)
	_draw_floaters(k)
	_draw_meter(vs, k)
	_draw_side(vs, k)
	if gold_on and mode == "play":
		var a := 0.18 + 0.12 * sin(_t * 9.0)
		var w := 16.0 * k
		screen.draw_rect(Rect2(0, 0, vs.x, w), Color(YELLOW, a))
		screen.draw_rect(Rect2(0, vs.y - w, vs.x, w), Color(YELLOW, a))
		screen.draw_rect(Rect2(0, 0, w, vs.y), Color(YELLOW, a))
		screen.draw_rect(Rect2(vs.x - w, 0, w, vs.y), Color(YELLOW, a))
	if mode == "count":
		var n := int(ceil(count_t / (COUNT_T / 3.0)))
		var frac := fposmod(count_t, COUNT_T / 3.0) / (COUNT_T / 3.0)
		_txt(str(maxi(1, n)), Vector2(_cx, vs.y * 0.5), int(120.0 * k * (0.8 + frac * 0.4)), YELLOW, 1, INK, int(12 * k))
	if mode == "title":
		var rows: Array = [Loc.t("cn_title"), Loc.t("cn_tagline"), Loc.t("cn_price") % PRICE, "%s  %d" % [Loc.t("cn_best"), best], _press_text()]
		_board_text(vs, k, rows, [], banner if banner_t > 0.0 else "")
	elif mode == "over":
		var rows: Array = [Loc.t("cn_over"), "%s  %d" % [Loc.t("cn_score"), score],
			Loc.t("cn_new_best") if new_best else "%s  %d" % [Loc.t("cn_best"), best],
			Loc.t("cn_summary") % [baskets, shots, cleans, best_streak]]
		_board_text(vs, k, rows, [Loc.t("cn_again") % PRICE, Loc.t("cn_leave")], "")
	elif paused:
		_board_text(vs, k, [Loc.t("cn_paused")], [Loc.t("cn_resume"), Loc.t("cn_leave")], "")
	elif banner_t > 0.0 and banner != "":
		var pop := 1.0 + 0.3 * clampf((banner_t - (banner_dur - 0.15)) / 0.15, 0.0, 1.0)      # (it comes in big)
		_fit_txt(banner, Vector2(_cx, vs.y * 0.6), int(46.0 * k * pop), vs.x * 0.5, banner_col)
	if mode == "play" and shots < 3 and shot_state != "done":
		_fit_txt(_hint_text(), Vector2(_cx, vs.y - 26.0 * k), int(20.0 * k), vs.x * 0.7, CREAM)

func _press_text() -> String:
	if Touch.on:
		return Loc.t("cn_touch_start") % PRICE
	return Loc.t("cn_press") % [PRICE, Controls.pad_label("a") if Controls.pad else Controls.key_name("interact")]

func _hint_text() -> String:
	if Touch.on:
		return Loc.t("cn_hint_touch")
	return Loc.t("cn_hint") % (Controls.pad_label("a") if Controls.pad else Controls.key_name("interact"))

## the hall behind: dark, with its lights out of focus
func _draw_hall(vs: Vector2) -> void:
	screen.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(vs.x, 0), vs, Vector2(0, vs.y)]),
		PackedColorArray([Color(0.1, 0.04, 0.17), Color(0.1, 0.04, 0.17), Color(0.03, 0.01, 0.05), Color(0.03, 0.01, 0.05)]))
	for bk in _bokeh:
		var at: Vector2 = bk[0]
		var x := at.x * vs.x
		if absf(x - _cx) < vs.y * 0.42:          # (not behind the machine)
			x = _cx + signf(x - _cx + 0.01) * (vs.y * 0.42 + absf(x - _cx) * 0.5)
		var c: Color = bk[2]
		var r := float(bk[1]) * vs.y
		for j in range(3):
			screen.draw_circle(Vector2(x, at.y * vs.y), r * (1.0 - j * 0.28), Color(c, 0.05 + j * 0.035))

## the cage: its back, its sides with the netting, the ramp
func _draw_cage() -> void:
	var w := LANE_W
	var back := [_p2(Vector3(-w, floor_y(LONG), LONG)), _p2(Vector3(w, floor_y(LONG), LONG)), _p2(Vector3(w, 2.9, LONG)), _p2(Vector3(-w, 2.9, LONG))]
	screen.draw_colored_polygon(PackedVector2Array(back), Color(0.04, 0.02, 0.07))
	for sx in [-1.0, 1.0]:                       # the sides
		var x: float = sx * w
		var side := PackedVector2Array([_p2(Vector3(x, floor_y(0.0), 0.0)), _p2(Vector3(x, floor_y(LONG), LONG)), _p2(Vector3(x, 2.5, LONG)), _p2(Vector3(x, 2.5, 0.0))])
		screen.draw_colored_polygon(side, Color(0.06, 0.03, 0.1, 0.92))
		for slope in [0.8, -0.8]:                # (the netting: diamonds along it)
			for i in range(-6, 14):
				var c := 0.55 + i * 0.22
				var pts: Array = []
				for z in [0.0, LONG]:
					var y: float = c + slope * float(z)
					pts.append(Vector2(float(z), y))
				var a: Vector2 = pts[0]
				var b: Vector2 = pts[1]
				var lo := floor_y(0.0) + 0.12
				var hi := 2.5
				var z0 := a.x
				var z1 := b.x
				if a.y < lo:
					z0 = (lo - c) / slope
				elif a.y > hi:
					z0 = (hi - c) / slope
				if b.y < lo:
					z1 = (lo - c) / slope
				elif b.y > hi:
					z1 = (hi - c) / slope
				z0 = clampf(z0, 0.0, LONG)
				z1 = clampf(z1, 0.0, LONG)
				if absf(z1 - z0) < 0.02:
					continue
				screen.draw_line(_p2(Vector3(x, c + slope * z0, z0)), _p2(Vector3(x, c + slope * z1, z1)), Color(0.7, 0.75, 0.95, 0.16), 1.2)
		for e in [[floor_y(0.0) + 0.1, CYAN], [2.48, MAGENTA]]:          # (a strip of light along the foot and the top)
			var y0: float = e[0]
			var c2: Color = e[1]
			screen.draw_line(_p2(Vector3(x, y0, 0.0)), _p2(Vector3(x, y0 + (floor_y(LONG) - floor_y(0.0) if y0 < 2.0 else 0.0), LONG)), Color(c2, 0.85), 3.0)
			screen.draw_line(_p2(Vector3(x, y0, 0.0)), _p2(Vector3(x, y0 + (floor_y(LONG) - floor_y(0.0) if y0 < 2.0 else 0.0), LONG)), Color(c2, 0.18), 10.0)
	var ramp := PackedVector2Array([_p2(Vector3(-w, floor_y(0.0), 0.0)), _p2(Vector3(w, floor_y(0.0), 0.0)), _p2(Vector3(w, floor_y(LONG), LONG)), _p2(Vector3(-w, floor_y(LONG), LONG))])
	screen.draw_polygon(ramp, PackedColorArray([Color(0.58, 0.36, 0.18), Color(0.58, 0.36, 0.18), Color(0.3, 0.17, 0.09), Color(0.3, 0.17, 0.09)]))
	var z := 0.3
	while z < LONG:                              # (its boards across)
		screen.draw_line(_p2(Vector3(-w, floor_y(z), z)), _p2(Vector3(w, floor_y(z), z)), Color(0.2, 0.1, 0.05, 0.55), 1.5)
		z += 0.3
	for lx in [-0.3, 0.0, 0.3]:                  # (and the lines painted down it)
		screen.draw_line(_p2(Vector3(lx, floor_y(0.0), 0.0)), _p2(Vector3(lx, floor_y(LONG), LONG)), Color(1.0, 0.92, 0.7, 0.3 if lx == 0.0 else 0.16), 2.0)

## the backboard (it moves with the hoop), the lit board over it and the name over that
func _draw_board(k: float) -> void:
	var tl := _p2(Vector3(hoop_x + BOARD.position.x, BOARD.end.y, BOARD_Z))
	var br := _p2(Vector3(hoop_x + BOARD.end.x, BOARD.position.y, BOARD_Z))
	var r := Rect2(tl, br - tl)
	screen.draw_rect(r.grow(5.0 * k), Color(0.85, 0.2, 0.1))
	screen.draw_rect(r, Color(0.95, 0.96, 0.98))
	var stl := _p2(Vector3(hoop_x - 0.12, 1.98, BOARD_Z))
	var sbr := _p2(Vector3(hoop_x + 0.12, 1.79, BOARD_Z))
	screen.draw_rect(Rect2(stl, sbr - stl), Color(1.0, 0.45, 0.1), false, 4.0 * k)
	# the lit board: the time on the left, the score on the right, the best under them
	var ltl := _p2(Vector3(-0.47, 2.62, LONG))
	var lbr := _p2(Vector3(0.47, 2.22, LONG))
	var lr := Rect2(ltl, lbr - ltl)
	screen.draw_rect(lr.grow(4.0 * k), Color(0.25, 0.25, 0.3))
	screen.draw_rect(lr, Color(0.02, 0.02, 0.03))
	var lab := int(maxf(8.0, lr.size.y * 0.16))
	var tsec := int(ceil(time_left)) if mode != "title" else int(GAME_T)
	var tcol := RED if tsec > int(GOLD_T) or fmod(_t, 0.5) < 0.3 or mode != "play" else YELLOW
	_txt(Loc.t("cn_time_l"), Vector2(lr.position.x + lr.size.x * 0.22, lr.position.y + lab * 1.1), lab, Color(0.85, 0.85, 0.9), 1, INK, 0)
	_txt(Loc.t("cn_score_l"), Vector2(lr.position.x + lr.size.x * 0.72, lr.position.y + lab * 1.1), lab, Color(0.85, 0.85, 0.9), 1, INK, 0)
	var dh := lr.size.y * 0.44
	var dw := dh * 0.55
	_digits("%02d" % mini(99, tsec), Vector2(lr.position.x + lr.size.x * 0.22, lr.position.y + lr.size.y * 0.54), dw, dh, tcol)
	_digits("%03d" % mini(999, score), Vector2(lr.position.x + lr.size.x * 0.72, lr.position.y + lr.size.y * 0.54), dw, dh, YELLOW)
	_txt("%s %d" % [Loc.t("cn_best"), best], Vector2(lr.get_center().x, lr.end.y - lab * 0.25), int(lab * 0.85), Color(1.0, 0.6, 0.3), 1, INK, 0)
	# CANASTÓN in orange light over it
	var nc := _p2(Vector3(0.0, 2.8, LONG))
	var nw := _proj(Vector3(0.0, 2.8, LONG)).z * 0.95
	var flick := 1.0 if fmod(_t * 0.7, 6.0) > 0.12 else 0.4
	for j in range(3):
		_fit_txt_plain(Loc.t("cn_title"), nc, int(nw * 0.2), nw, Color(ORANGE, (0.12 + j * 0.1) * flick), int((14 - j * 5) * k))
	_fit_txt_plain(Loc.t("cn_title"), nc, int(nw * 0.2), nw, Color(1.0, 0.85, 0.55, flick), 0)

## the hoop: its back half (and the net's) first, its front half after the balls in it
func _draw_hoop(front: bool) -> void:
	var shake := sin(_t * 70.0) * 0.012 * rim_t
	var c := Vector3(hoop_x, HOOP.y + shake, HOOP.z)
	var n := 20
	var drop := 0.36 + 0.06 * net_t
	var low_r := 0.1 + 0.035 * sin(net_t * 28.0) * net_t
	if not front:                                # (the bracket to the board)
		var b0 := _p2(Vector3(hoop_x - 0.06, HOOP.y - 0.02, HOOP.z + HOOP_R - 0.01))
		var b1 := _p2(Vector3(hoop_x + 0.06, HOOP.y - 0.02, BOARD_Z))
		screen.draw_rect(Rect2(b0, b1 - b0).abs(), Color(0.55, 0.2, 0.08))
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var z_mid := sin((a0 + a1) * 0.5)
		if (z_mid < 0.0) != front:
			continue
		var p0 := c + Vector3(cos(a0) * HOOP_R, 0.0, sin(a0) * HOOP_R)
		var p1 := c + Vector3(cos(a1) * HOOP_R, 0.0, sin(a1) * HOOP_R)
		var q0 := c + Vector3(cos(a0 + 0.3) * low_r, -drop, sin(a0 + 0.3) * low_r)
		var q1 := c + Vector3(cos(a1 + 0.3) * low_r, -drop, sin(a1 + 0.3) * low_r)
		var net := Color(0.97, 0.97, 1.0, 0.75)
		screen.draw_line(_p2(p0), _p2(q0), net, 1.5)
		screen.draw_line(_p2(p0), _p2(q1), Color(net, 0.45), 1.2)
		screen.draw_line(_p2(q0), _p2(q1), Color(net, 0.5), 1.2)
		var w := _proj(p0).z * 0.028
		screen.draw_line(_p2(p0), _p2(p1), Color(1.0, 0.42, 0.08), maxf(2.0, w))

func _draw_ball(b: Dictionary) -> void:
	var bp: Vector3 = b["pos"]
	var fade := 1.0
	var segs: Array = b["segs"]
	var sg: Dictionary = segs[mini(int(b["i"]), segs.size() - 1)]
	if sg.get("fade", false):
		fade = clampf((1.0 - float(b["u"])) * 3.0, 0.0, 1.0)
	var tr: Array = []
	if _fire_for(b):
		for q in b["trail"]:
			tr.append(_proj(q))
	_ball_at(_proj(bp), float(b["spin"]), _fire_for(b), fade, tr)

## a ball on the screen: (x, y, pixels a metre) of its middle
func _ball_at(pr: Vector3, spin: float, fire: bool, alpha: float, trail: Array) -> void:
	var c := Vector2(pr.x, pr.y)
	var r := BALL_R * pr.z
	if fire:
		for i in range(trail.size()):
			var t3: Vector3 = trail[i]
			var f := 1.0 - float(i) / trail.size()
			screen.draw_circle(Vector2(t3.x, t3.y), BALL_R * t3.z * (0.5 + 0.6 * f), Color(1.0, 0.45 + 0.4 * f, 0.08, 0.35 * f * alpha))
		var fl := 0.85 + 0.15 * sin(_t * 31.0)
		screen.draw_circle(c, r * 1.9 * fl, Color(1.0, 0.4, 0.05, 0.16 * alpha))
		screen.draw_circle(c, r * 1.45 * fl, Color(1.0, 0.72, 0.15, 0.26 * alpha))
	screen.draw_circle(c, r, Color(0.62, 0.25, 0.06, alpha))
	screen.draw_circle(c + Vector2(-0.12, -0.12) * r, r * 0.84, Color(0.9, 0.45, 0.12, alpha))
	screen.draw_circle(c + Vector2(-0.36, -0.4) * r, r * 0.26, Color(1.0, 0.86, 0.66, 0.45 * alpha))
	var seam := Color(0.16, 0.06, 0.02, 0.9 * alpha)
	var wl := maxf(1.0, r * 0.09)
	screen.draw_set_transform(c, spin, Vector2.ONE)
	screen.draw_line(Vector2(-r * 0.97, 0), Vector2(r * 0.97, 0), seam, wl)
	screen.draw_line(Vector2(0, -r * 0.97), Vector2(0, r * 0.97), seam, wl)
	screen.draw_arc(Vector2(r * 1.25, 0), r * 0.85, PI * 0.68, PI * 1.32, 10, seam, wl)
	screen.draw_arc(Vector2(-r * 1.25, 0), r * 0.85, -PI * 0.32, PI * 0.32, 10, seam, wl)
	screen.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	screen.draw_arc(c, r, 0.0, TAU, 24, Color(0.25, 0.09, 0.02, alpha), wl)

## the front of the cage, where you stand: its two posts and the lip under the ball
func _draw_front(k: float) -> void:
	for sx in [-1.0, 1.0]:
		var x: float = sx * (LANE_W + 0.03)
		var top := _p2(Vector3(x, 2.5, 0.02))
		var bot := _p2(Vector3(x, 0.0, 0.02))
		var wpx := 0.07 * _proj(Vector3(x, 1.0, 0.02)).z
		screen.draw_rect(Rect2(Vector2(top.x - wpx * 0.5, top.y), Vector2(wpx, bot.y - top.y)), Color(0.08, 0.05, 0.12))
		screen.draw_line(Vector2(top.x - sx * wpx * 0.5, top.y), Vector2(bot.x - sx * wpx * 0.5, bot.y), Color(MAGENTA, 0.9), 3.0 * k)
	var l0 := _p2(Vector3(-LANE_W - 0.03, floor_y(0.0), 0.0))
	var l1 := _p2(Vector3(LANE_W + 0.03, 0.0, 0.0))
	screen.draw_rect(Rect2(l0, l1 - l0), Color(0.09, 0.06, 0.14))
	screen.draw_line(l0, Vector2(l1.x, l0.y), Color(CYAN, 0.9), 3.0 * k)

func _draw_floaters(k: float) -> void:
	for f in floaters:
		var t := float(f["t"])
		var at := _p2(Vector3(float(f["x"]), HOOP.y + 0.12 + t * 0.35, HOOP.z))
		_txt(String(f["txt"]), at, int(34.0 * k), Color(f["col"], clampf(1.4 - t * 1.3, 0.0, 1.0)), 1, INK, int(5 * k))

## the power bar on the right: its green, its rim bands either side, where it is
func _draw_meter(vs: Vector2, k: float) -> void:
	if mode == "title" or mode == "over":
		return
	var x0 := _cx + vs.y * 0.5
	var y0 := vs.y * 0.26
	var y1 := vs.y * 0.84
	var w := vs.y * 0.05
	var at := func(p: float) -> float: return lerpf(y1, y0, p)
	screen.draw_rect(Rect2(x0 - 6.0 * k, y0 - 6.0 * k, w + 12.0 * k, y1 - y0 + 12.0 * k), Color(0.2, 0.17, 0.26))
	screen.draw_rect(Rect2(x0, y0, w, y1 - y0), Color(0.07, 0.05, 0.11))
	var g := green()
	var rim_a: float = at.call(minf(1.0, IDEAL + g + RIM_P))      # (the rim's: yellow, either side of the green)
	var rim_b: float = at.call(maxf(0.0, IDEAL - g - RIM_P))
	screen.draw_rect(Rect2(x0, rim_a, w, rim_b - rim_a), Color(0.95, 0.72, 0.1, 0.55))
	var ga: float = at.call(IDEAL + g)
	var gb: float = at.call(IDEAL - g)
	screen.draw_rect(Rect2(x0 - 4.0 * k, ga, w + 8.0 * k, gb - ga), GREEN_C)
	screen.draw_rect(Rect2(x0 - 4.0 * k, ga, w + 8.0 * k, gb - ga), Color(1, 1, 1, 0.5), false, 1.5 * k)
	if shot_state == "power":                    # (held: a bar rising inside it, blue to red)
		var py: float = at.call(power)
		var iw := w * 0.42
		var ix := x0 + (w - iw) / 2.0
		var hot := Color(0.2, 0.45, 1.0).lerp(Color(1.0, 0.25, 0.1), power)
		screen.draw_polygon(PackedVector2Array([Vector2(ix, y1), Vector2(ix + iw, y1), Vector2(ix + iw, py), Vector2(ix, py)]),
			PackedColorArray([Color(0.2, 0.45, 1.0, 0.95), Color(0.2, 0.45, 1.0, 0.95), Color(hot, 0.95), Color(hot, 0.95)]))
		screen.draw_line(Vector2(x0 - 10.0 * k, py), Vector2(x0 + w + 10.0 * k, py), CREAM, 4.0 * k)
		screen.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 10.0 * k, py), Vector2(x0 - 26.0 * k, py - 10.0 * k), Vector2(x0 - 26.0 * k, py + 10.0 * k)]), CREAM)
	_txt(Loc.t("cn_power"), Vector2(x0 + w * 0.5, y0 - 16.0 * k), int(18.0 * k), CREAM, 1, INK, int(4 * k))

## on the left: the run of baskets, and what counts double now
func _draw_side(vs: Vector2, k: float) -> void:
	if mode != "play" and mode != "count":
		return
	var x := _cx - vs.y * 0.62
	var y := vs.y * 0.34
	_txt(Loc.t("cn_streak"), Vector2(x, y), int(20.0 * k), CREAM, 1, INK, int(4 * k))
	_txt(str(streak), Vector2(x, y + 52.0 * k), int(52.0 * k), ORANGE if streak >= FIRE_AT else CREAM, 1, INK, int(7 * k))
	var tags: Array = []
	if streak >= FIRE_AT:
		tags.append([Loc.t("cn_tag_fire"), ORANGE])
	if gold_on:
		tags.append([Loc.t("cn_tag_gold"), YELLOW])
	if moving_on and not gold_on:
		tags.append([Loc.t("cn_tag_moving"), CYAN])
	for i in range(tags.size()):
		var tg: Array = tags[i]
		var ty := y + (110.0 + i * 44.0) * k
		var col: Color = tg[1]
		var pulse := 0.75 + 0.25 * sin(_t * 8.0 + i)
		screen.draw_rect(Rect2(x - 92.0 * k, ty - 26.0 * k, 184.0 * k, 36.0 * k), Color(col, 0.2 * pulse))
		screen.draw_rect(Rect2(x - 92.0 * k, ty - 26.0 * k, 184.0 * k, 36.0 * k), Color(col, pulse), false, 2.0 * k)
		_fit_txt(String(tg[0]), Vector2(x, ty), int(20.0 * k), 176.0 * k, col)

## a dark board in the middle with lines of text, and rows to pick under them
func _board_text(vs: Vector2, k: float, texts: Array, rows: Array, note: String) -> void:
	var bw := minf(vs.x * 0.62, 640.0 * k)
	var h := (texts.size() * 46.0 + rows.size() * 44.0 + (40.0 if note != "" else 0.0) + 44.0) * k
	var r := Rect2(Vector2(_cx - bw / 2.0, vs.y * 0.52 - h / 2.0), Vector2(bw, h))
	screen.draw_rect(r.grow(4.0 * k), Color(ORANGE, 0.85))
	screen.draw_rect(r, Color(0.06, 0.03, 0.09, 0.94))
	var y := r.position.y + 50.0 * k
	for i in range(texts.size()):
		var sz := int((36.0 if i == 0 else 22.0) * k)
		_fit_txt(String(texts[i]), Vector2(r.get_center().x, y), sz, r.size.x - 24.0 * k, ORANGE if i == 0 else CREAM)
		y += 46.0 * k
	if note != "":
		_fit_txt(note, Vector2(r.get_center().x, y), int(22.0 * k), r.size.x - 24.0 * k, RED)
		y += 40.0 * k
	for i in range(rows.size()):
		var sel := i == choice
		var t := ("▶ " if sel else "") + String(rows[i])
		_fit_txt(t, Vector2(r.get_center().x, y + 4.0 * k), int(24.0 * k), r.size.x - 24.0 * k, CREAM if sel else Color(CREAM, 0.55))
		y += 44.0 * k

## numbers in seven lit segments, centred on `at`
const SEGS := ["abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc", "abcdefg", "abcdfg"]
func _digits(s: String, at: Vector2, w: float, h: float, col: Color) -> void:
	var gap := w * 0.32
	var total := s.length() * w + (s.length() - 1) * gap
	var x := at.x - total / 2.0
	for ch in s:
		var d: int = ch.to_int() if ch.is_valid_int() else -1
		_seg_digit(Vector2(x, at.y - h / 2.0), w, h, SEGS[d] if d >= 0 else "", col)
		x += w + gap

func _seg_digit(o: Vector2, w: float, h: float, on: String, col: Color) -> void:
	var t := maxf(1.5, w * 0.18)
	var half := h / 2.0
	var segs := {"a": Rect2(o.x + t, o.y, w - 2 * t, t), "g": Rect2(o.x + t, o.y + half - t / 2, w - 2 * t, t), "d": Rect2(o.x + t, o.y + h - t, w - 2 * t, t),
		"f": Rect2(o.x, o.y + t, t, half - t * 1.5), "b": Rect2(o.x + w - t, o.y + t, t, half - t * 1.5),
		"e": Rect2(o.x, o.y + half + t / 2, t, half - t * 1.5), "c": Rect2(o.x + w - t, o.y + half + t / 2, t, half - t * 1.5)}
	for key in segs:
		var lit: bool = on.contains(String(key))
		screen.draw_rect(segs[key], col if lit else Color(col, 0.08))

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	if rx <= 0.5 or ry <= 0.2 or col.a <= 0.01:
		return
	var pts := PackedVector2Array()
	for i in range(16):
		var a := TAU * i / 16.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	screen.draw_colored_polygon(pts, col)

func _fit_txt(t: String, at: Vector2, sz: int, width: float, col: Color) -> void:
	var w := ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	if w > width and w > 0.0:
		sz = maxi(8, int(sz * width / w))
	_txt(t, at, sz, col, 1, INK, maxi(2, sz / 5))

func _fit_txt_plain(t: String, at: Vector2, sz: int, width: float, col: Color, outline: int) -> void:
	var w := ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	if w > width and w > 0.0:
		sz = maxi(8, int(sz * width / w))
	_txt(t, at + Vector2(0, sz * 0.35), sz, col, 1, Color(col, col.a), outline)

func _txt(t: String, at: Vector2, sz: int, col: Color, align := 0, edge := INK, outline := 4) -> void:
	var font: Font = ThemeDB.fallback_font
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var x := at.x - (w * 0.5 if align == 1 else (w if align == 2 else 0.0))
	if outline > 0:
		screen.draw_string_outline(font, Vector2(x, at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, outline, edge)
	screen.draw_string(font, Vector2(x, at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
