extends RefCounted
## A phone with room to spare is offered better graphics, once (the user, 24 Dec 2026: «sé que hay gente con buenos
## móviles que se le ha quedado el ajuste gráfico en Bajo y 30 fps por defecto»; Optimización).
##
## Every phone starts in Muy baja at 30 frames, and nobody told the player that theirs could do better. So, while you
## drive about as it came from the factory:
##   1. a minute of driving that keeps its 30 without a stumble;
##   2. eight seconds with the limit off (nothing changes to look at): how long a frame really takes this phone, and when the
##      screen itself holds it at 60 (the Realme's does), how much of each frame it spends working;
##   3. from that, what each quality would cost it (COST) with room left over (ROOM);
##   4. on foot, with nothing else on the screen, one question: more frames, a better picture, or as it is.
## «Dejarlo así» is never asked again (the user, the same day), nor is anyone who has set the graphics by hand. Whoever
## says yes is watched for a quarter of an hour of play: if the phone does not hold it, down a step, and it says so.
##
## On since 24 Dec 2026, once seen on the Realme (the user's word). Only on phones; --subir-calidad wakes it in a self-test.

const ON := true
## A frame's cost at Muy baja, Baja and a phone's Media, Muy baja being 1: driving on the RMX5051 with no limit, 24 Dec 2026,
## 0.6.3 with its new look: 25.0, 29.1 and 32.2 ms of work (it was 1, 2.2 and 3.2 on 9 Dec), and a little over.
const COST := [1.0, 1.2, 1.35]
const ROOM := 0.8                     # the share of a frame's time it may take: the rest is for the heat and the worst streets
const AT_60 := 17.5                   # ms: a frame no longer than this is being held by the screen, not by the phone
const MIN_RAM := 6.5                  # GB, as phone_tier has it: under this, memory rules, not speed
const STEADY := 60.0                  # seconds of driving that must keep the frames it has now
const TRIAL := 8.0                    # seconds with the limit off
const WATCH := 900.0                  # seconds of play a raised phone is watched
const WINDOW := 20.0                  # ...looked at this many at a time
const TRIES := 3                      # starts it is measured in, at most, when there was no room

const NEVER := 1                      # Settings.data["subir"]["st"]: done with, whatever the answer was
const RAISED := 2                     # it said yes, and is being watched

var G
var off := false                      # nothing more to do in this start
var need_phone := true                # (the test: false)
var ram := -1.0
var hot := func() -> bool: return _android_hot()
var fits := {}                        # what it can do, once measured: {"smooth": [level, fps], "image": [level, fps]}
var frame_ms := 0.0                   # what a frame took in the trial
var work_ms := 0.0                    # ...and how much of it was work
var _from := 0                        # when this frame's work began
var _work := 0.0                      # the work in the stretch being measured: milliseconds, frames
var _works := 0
var asked := 0                        # (the test)
var _wait := 20.0                     # the first seconds of a start: the shaders being made
var _sum := 0.0                       # the stretch being measured: seconds, frames, late frames
var _n := 0
var _late := 0
var _trial := false
var _last := 0
var _bad := 0
var _phase := "play"

static func on() -> bool:
	return ON or OS.get_cmdline_user_args().has("--subir-calidad")

func setup(game) -> void:
	G = game
	off = not on() or Settings.lite or (Settings.testing and not OS.get_cmdline_user_args().has("--subir-calidad"))
	ram = Settings.phone_ram_gb()

static func note() -> Dictionary:
	var d = Settings.data.get("subir")
	return d if d is Dictionary else {}

static func _write(st: int, more := {}) -> void:
	var d := note().duplicate()
	d["st"] = st
	d.merge(more, true)
	Settings.data["subir"] = d
	Settings.save()

## once a drawn frame (game.gd _process). The clock is read here: the engine's own delta is smoothed, and cut short when
## the ticks pile up, just when a frame has been slow
func frame() -> void:
	if off:
		return
	var now := Time.get_ticks_usec()
	var dt := (now - _last) / 1e6
	_last = now
	if dt < 1.0:                                      # (longer: put away, or the first)
		tick(dt)

## dt, what the last frame took
func tick(dt: float) -> void:
	if off:
		return
	if need_phone and not (OS.has_feature("mobile") or Settings.phone_flag):
		off = true
		return
	var st := int(note().get("st", 0))
	if st == NEVER:
		off = true
		return
	if not _playing():
		_end_trial()
		_restart()
		return
	if _wait > 0.0:
		_wait -= dt
		return
	if st == RAISED:
		_watch(dt)
	elif not fits.is_empty():
		_offer()
	else:
		_measure(dt)

## on your own in the town, nothing on the screen but the town
func _playing() -> bool:
	return G.phase in ["play", "free"] and not G.paused and not G.menu.visible and G.dlg == null and G._ask == null and G.phone_call == null \
		and not G.cine_lock and not G.indoors and not G.coop and (G.coop_local == null or not G.coop_local.active)

## the work of a frame, waits left out: from its first step to the end of its drawing. Only listened to in the trial
func _listen(on: bool) -> void:
	var tree: SceneTree = G.get_tree()
	if on == tree.process_frame.is_connected(_begins):
		return
	for sig in [[tree.physics_frame, _begins], [tree.process_frame, _begins], [RenderingServer.frame_post_draw, _ends]]:
		if on:
			sig[0].connect(sig[1])
		else:
			sig[0].disconnect(sig[1])
	_from = 0

func _begins() -> void:
	if _from == 0:
		_from = Time.get_ticks_usec()

func _ends() -> void:
	if _from > 0:
		_work += (Time.get_ticks_usec() - _from) / 1000.0
		_works += 1
	_from = 0

func _restart() -> void:
	_work = 0.0
	_works = 0
	_sum = 0.0
	_n = 0
	_late = 0

## as it came: Muy baja, or the Baja that phones were given until 9 Dec 2026, at 30
static func factory() -> bool:
	return Settings.preset() in [0, 1] and int(Settings.data["fps"]) == 1

func _measure(dt: float) -> void:
	if not factory():                                 # (set by hand: hands off, for good)
		_end_trial()
		_write(NEVER)
		off = true
		return
	if (ram > 0.0 and ram < MIN_RAM) or Settings.safe_boot or bool(Settings.data.get("aviso_lento", false)) \
			or int(note().get("n", 0)) >= TRIES:
		off = true
		return
	if G.in_car == null or G.side != null or G.in_car.vel.length() < 4.0:      # (standing still asks nothing of it)
		_end_trial()
		return
	_sum += dt
	_n += 1
	if not _trial:
		_late += int(dt > 0.040)
		if _sum < STEADY:
			return
		var steady: bool = float(_late) / _n < 0.03 and _n / _sum > 28.5 and G._dyn_k > 0.99
		_restart()
		if not steady or hot.call():
			_no_room()
			return
		_trial = true
		_listen(true)
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		return
	G._dyn_next = Time.get_ticks_msec() + 1000        # (the resolution that adapts is not to chase a limit that is not there)
	if _sum < TRIAL:
		return
	frame_ms = _sum * 1000.0 / _n
	work_ms = _work / _works if _works > 0 else 0.0
	_end_trial()
	_restart()
	fits = what_fits(frame_ms, Settings.preset(), work_ms)
	if fits.is_empty():
		_no_room()

func _no_room() -> void:
	_write(0, {"n": int(note().get("n", 0)) + 1})
	off = true

func _end_trial() -> void:
	if not _trial:
		return
	_trial = false
	_listen(false)
	_restart()
	Engine.max_fps = Settings.FPS_CAPS[int(Settings.data["fps"])]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(Settings.data["vsync"]) else DisplayServer.VSYNC_DISABLED)

## A phone whose frame takes `ms` at quality `level`: the best it can do at 60, and the best picture at 30 (at 60 if that
## same picture holds it). Only what is better than it has: {} when there is nothing. A frame held by the screen says
## nothing of what is left over: then it is its `work` that counts (not heard: the frame, which offers less).
static func what_fits(ms: float, level: int, work := 0.0) -> Dictionary:
	var out := {}
	if ms <= AT_60 and work > 0.0:
		ms = minf(ms, work)
	var can := func(l: int, fps: int) -> bool: return ms * COST[l] / COST[level] <= 1000.0 / fps * ROOM
	for l in range(level, COST.size()):
		if can.call(l, 60):
			out["smooth"] = [l, 60]
		if l > level and can.call(l, 30):
			out["image"] = [l, 30]
	if out.has("smooth") and out.has("image") and out["smooth"][0] == out["image"][0]:
		out.erase("image")                            # (both things at once: one answer for the two)
	return out

func _offer() -> void:
	if G.in_car != null or G.side != null:
		return
	asked += 1
	_phase = G.phase
	var from := Settings.preset()
	var options := []
	if fits.has("smooth"):
		var l: int = fits["smooth"][0]
		options.append([Loc.t("subir_fluido") if l == from else Loc.t("subir_todo") % _called(l), _yes.bind(l, 60)])
	if fits.has("image"):
		options.append([Loc.t("subir_imagen") % _called(fits["image"][0]), _yes.bind(fits["image"][0], 30)])
	options.append([Loc.t("subir_no"), _no])
	G.ask(null, "", Loc.t("subir"), options)

static func _called(level: int) -> String:
	return String((Loc.t("s_presets") as Array)[level])

func _no() -> void:
	G.phase = _phase
	_write(NEVER)
	off = true

func _yes(level: int, fps: int) -> void:
	G.phase = _phase
	_put_at(level, fps)
	_write(RAISED, {"level": level, "fps": fps, "ok": 0.0})
	_wait = 10.0
	_bad = 0
	_restart()
	G.hud.toast(Loc.t("subir_hecho"), 7.0)

func _put_at(level: int, fps: int) -> void:
	var set_of: Dictionary = Settings.presets()[level]
	for key in Settings.GRAPHICS:
		Settings.data[key] = set_of[key]
	Settings.data["fps"] = Settings.FPS_CAPS.find(fps)
	Settings.apply()

## it said yes: does the phone hold it? Two bad stretches running and it goes down a step
func _watch(dt: float) -> void:
	G._slow["t0"] = -1                                # (the slow phone's own question waits: this goes first)
	var d := note()
	var level := int(d.get("level", 0))
	var fps := int(d.get("fps", 30))
	if Settings.preset() != level or Settings.FPS_CAPS[int(Settings.data["fps"])] != fps:      # (changed by hand since)
		_write(NEVER)
		off = true
		return
	_sum += dt
	_n += 1
	if _sum < WINDOW:
		return
	var holds: bool = _n / _sum >= fps * 0.85
	var secs := _sum
	_restart()
	if holds:
		_bad = 0
		var ok := float(d.get("ok", 0.0)) + secs
		_write(NEVER if ok >= WATCH else RAISED, {"ok": ok})
		return
	_bad += 1
	if _bad < 2:
		return
	_bad = 0
	_wait = 10.0
	if level > 0:                                     # (the picture first: the frames are what is felt)
		level -= 1
	else:
		fps = 30
	_put_at(level, fps)
	_write(NEVER if level == 0 and fps == 30 else RAISED, {"level": level, "fps": fps, "ok": 0.0})
	G.hud.toast(Loc.t("subir_vuelta") % [_called(level), fps], 9.0)

## Android's own word on the heat: moderate or worse (PowerManager.getCurrentThermalStatus, Android 10 on). Not known: no
static func _android_hot() -> bool:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return false
	var rt = Engine.get_singleton("AndroidRuntime")
	var ctx = rt.getApplicationContext() if rt != null else null
	var pm = ctx.getSystemService("power") if ctx != null else null
	if pm == null or not pm.has_java_method("getCurrentThermalStatus"):
		return false
	return int(pm.getCurrentThermalStatus()) >= 2
