extends RefCounted
## A phone with room to spare is offered better graphics (subir_calidad.gd): python tools/run_tests.py subircalidad
## The frames are made up (tick is given what each took); nothing is saved in a self-test (settings.gd save).
const S := preload("res://scripts/subir_calidad.gd")

var t
var g

func _new(ram := 11.0):
	var s = S.new()
	s.setup(g)
	s.off = false
	s.need_phone = false
	s.ram = ram
	s.hot = func() -> bool: return false
	return s

func _factory(level := 0) -> void:
	for k in Settings.GRAPHICS:
		Settings.data[k] = Settings.presets()[level][k]
	Settings.data["fps"] = 1
	Settings.data["subir"] = {}
	Settings.data["aviso_lento"] = false
	Settings.safe_boot = false
	Settings.apply()
	g._dyn_k = 1.0

## that many seconds of frames of `ms`
func _play(s, secs: float, ms: float) -> void:
	var n := int(secs * 1000.0 / ms)
	for i in n:
		s.tick(ms / 1000.0)

func _drive(on: bool) -> void:
	if on:
		g.in_car = car
		car.set_speed(Vector2(0, 12))
	else:
		g.in_car = null

var car

## driven for as long as it takes to be measured
func _measured(s, now_ms: float, free_ms: float) -> bool:
	_drive(true)
	_play(s, 21.0, now_ms)
	for i in int((S.STEADY + 1.0) * 1000.0 / now_ms):      # (not a frame more: the next ones are the trial's)
		if s._trial or s.off:
			break
		s.tick(now_ms / 1000.0)
	var lifted: bool = s._trial and Engine.max_fps == 0
	if s._trial:
		_play(s, S.TRIAL + 0.5, free_ms)
	return lifted

func _pick(text: String) -> bool:
	if g._ask == null:
		return false
	for i in g._ask["options"].size():
		if g._ask["options"][i][0] == text:
			g._ask_pick(i)
			return true
	return false

func run(tt, gg) -> void:
	t = tt
	g = gg
	var was: Dictionary = Settings.data.duplicate(true)
	var phone_was: bool = Settings.phone_flag
	var safe_was: bool = Settings.safe_boot
	Settings.phone_flag = true
	g.menu.close()
	if g.subir != null:
		g.subir.off = true
	var car_was = g.in_car
	car = g.in_car if g.in_car != null else (g.paca_car if g.paca_car != null else g.cars[0])
	g.phase = "play"
	g.set_physics_process(false)
	g.set_process(false)

	t._check(S.new() != null and S.ON, "it is on (for phones: a computer is never asked)")
	# what each phone can do
	t._check(S.what_fits(25.0, 0).is_empty(), "the Realme, as measured, is offered nothing")
	var f: Dictionary = S.what_fits(12.5, 0)
	t._check(f == {"smooth": [0, 60], "image": [2, 30]}, "one twice as quick: 60, or Media at 30 (%s)" % f)
	f = S.what_fits(3.0, 0)
	t._check(f == {"smooth": [2, 60]}, "one that can do it all: one answer for both (%s)" % f)
	t._check(not S.what_fits(12.5 * S.COST[1], 1).has("smooth"), "one left in Baja is not offered less than it has")
	t._check(S.what_fits(16.7, 0, 6.0) == {"smooth": [2, 60]}, "held at 60 by its screen, its work is what counts")
	t._check(not S.what_fits(16.7, 0).has("smooth"), "...and with the work not heard it is not offered 60")
	t._check(S.what_fits(25.0, 0, 6.0).is_empty(), "little work but long frames (a slow graphics card): nothing")

	# weak: nothing asked, and it is not measured for ever
	_factory()
	for i in S.TRIES + 1:
		var w = _new()
		_measured(w, 40.0, 40.0)
		_drive(false)
		_play(w, 30.0, 40.0)
		t._check(w.asked == 0 and g._ask == null, "a phone that does not keep its 30 is asked nothing (start %d)" % (i + 1))
	t._check(int(S.note().get("n", 0)) == S.TRIES, "and it is measured in %d starts at most" % S.TRIES)

	# little memory
	_factory()
	var s = _new(5.6)
	t._check(not _measured(s, 33.3, 5.0) and s.off, "6 GB or less: not even measured")

	# room to spare, and «Dejarlo así»
	_factory()
	s = _new()
	t._check(_measured(s, 33.3, 12.5), "a steady minute of driving, and the limit comes off for the trial")
	t._check(Engine.max_fps == 30 and not s._trial, "and is back at 30 after it")
	t._check(absf(s.frame_ms - 12.5) < 0.2, "a frame took it %.1f ms" % s.frame_ms)
	_play(s, 5.0, 33.3)
	t._check(g._ask == null, "nothing is asked at the wheel")
	_drive(false)
	g.phase = "free"
	s.tick(0.033)
	t._check(g._ask != null and g._ask["options"].size() == 3, "on foot it asks, with three answers")
	if t.shots:
		await t._frames(6)
		await RenderingServer.frame_post_draw
		g.get_viewport().get_texture().get_image().save_jpg("res://shots/subir_calidad.jpg", 0.9)
	t._check(_pick(Loc.t("subir_no")) and g.phase == "free", "«Dejarlo así» goes on with the game as it was")
	t._check(Settings.preset() == 0 and int(Settings.data["fps"]) == 1, "and changes nothing")
	var again := 0
	for i in 3:
		g.phase = "play"
		s = _new()
		_measured(s, 33.3, 5.0)
		_drive(false)
		_play(s, 60.0, 33.3)
		again += s.asked
	t._check(again == 0 and int(S.note()["st"]) == S.NEVER, "«Dejarlo así» is never asked again, three starts later")
	var disk = JSON.parse_string(JSON.stringify(Settings.data))
	Settings.data["subir"] = disk["subir"]
	s = _new()
	s.tick(0.033)
	t._check(s.off, "nor once read back from the file")

	# yes to the picture; it holds; watched and left alone
	_factory()
	s = _new()
	_measured(s, 33.3, 12.5)
	_drive(false)
	s.tick(0.033)
	t._check(_pick(Loc.t("subir_imagen") % S._called(2)) and Settings.preset() == 2 and Engine.max_fps == 30, "«Mejor imagen»: Media at 30")
	_play(s, S.WATCH + 60.0, 33.3)
	t._check(int(S.note()["st"]) == S.NEVER and Settings.preset() == 2, "it holds: after a quarter of an hour it is left alone")

	# yes to everything, and it does not hold: down a step at a time to where it began
	_factory()
	s = _new()
	_measured(s, 33.3, 3.0)
	_drive(false)
	s.tick(0.033)
	t._check(g._ask != null and g._ask["options"].size() == 2, "both at once: two answers")
	t._check(_pick(Loc.t("subir_todo") % S._called(2)) and Settings.preset() == 2 and Engine.max_fps == 60, "the two things: Media at 60")
	var steps := []
	for i in 4:
		_play(s, 10.5 + S.WINDOW * 2.0 + 1.0, 45.0)
		steps.append([Settings.preset(), Engine.max_fps])
	t._check(steps == [[1, 60], [0, 60], [0, 30], [0, 30]], "a phone that does not hold it goes down step by step (%s)" % str(steps))
	t._check(int(S.note()["st"]) == S.NEVER, "and is asked no more")

	# one bad stretch alone is not enough
	_factory()
	s = _new()
	S._write(S.RAISED, {"level": 0, "fps": 60, "ok": 0.0})
	s._put_at(0, 60)
	_play(s, 20.5, 16.6)
	_play(s, S.WINDOW + 0.1, 45.0)
	_play(s, S.WINDOW + 0.1, 16.6)
	_play(s, S.WINDOW + 0.1, 45.0)
	_play(s, S.WINDOW + 0.1, 16.6)
	t._check(Engine.max_fps == 60, "a bad stretch between good ones changes nothing")

	# set by hand
	Settings.data["shadows"] = 2
	s.tick(0.0166)
	t._check(s.off and int(S.note()["st"]) == S.NEVER and int(Settings.data["shadows"]) == 2, "changed by hand after: hands off")
	_factory()
	Settings.data["fps"] = 2
	s = _new()
	_measured(s, 16.6, 5.0)
	t._check(s.off and s.asked == 0 and int(S.note()["st"]) == S.NEVER, "set by hand before: never offered")

	# the work of real frames is heard in the trial
	_factory()
	s = _new()
	_drive(true)
	_play(s, 21.0, 33.3)
	while not s._trial and not s.off:
		s.tick(0.0333)
	await t._frames(12)
	if DisplayServer.get_name() != "headless":                 # (nothing is drawn there)
		t._check(s._trial and s._works >= 8 and s._work > 0.0 and s._work / s._works < 500.0, "the work of real frames is heard (%d, %.1f ms)" % [s._works, s._work / maxi(s._works, 1)])

	# the limit is not left off when something comes up in the middle
	_factory()
	s = _new()
	_drive(true)
	_play(s, 21.0, 33.3)
	_play(s, S.STEADY + 0.5, 33.3)
	g.phase = "talking"
	var mid: bool = s._trial
	s.tick(0.033)
	t._check(mid and not t.get_tree().process_frame.is_connected(s._begins), "nor does it go on listening")
	t._check(mid and not s._trial and Engine.max_fps == 30, "a talk in the middle of the trial puts the limit back")

	g.phase = "play"
	g.in_car = car_was
	car.set_speed(Vector2.ZERO)
	Settings.phone_flag = phone_was
	Settings.safe_boot = safe_was
	for k in was:
		Settings.data[k] = was[k]
	Settings.data.erase("subir") if not was.has("subir") else null
	Settings.apply()
	g.set_physics_process(true)
	g.set_process(true)
	await t._frames(3)
