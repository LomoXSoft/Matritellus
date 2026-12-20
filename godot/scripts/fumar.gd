extends RefCounted
## One hour per pitillo. Keep the camera up until the final hour's shops,
## neighbours and lighting have all been drawn, including on slow frames.
const HOURS := 1.0
const SETTLE := 0.32
const UP := 1.4                 # seconds the camera takes to turn up to the sky
const PASS := 5.0               # seconds the chosen hours take, up there
const DOWN := 1.2               # and back down to you
const PACK := 20                # pitillos in a pack
const RISE := 16.0              # metres the camera rises over you, above the roofs, to see the sky over the town
const PER_DAY := 12

var _hours := HOURS
var _end_hour := 0.0
var _end_day := 0
var _settle_frame := -1
var _descent := -1.0

var G
var active := false
var _t := 0.0
var _left := 0.0                # hours still to go by
var _from_pos: Vector3
var _from_look: Vector3
var _sky_pos: Vector3
var _sky_look: Vector3
var _prev_phase := "play"
var _lit := false               # did we put the cigarette in your mouth (and so take it out after)?
var _done = null

func setup(game) -> void:
	G = game

func charges() -> int:
	return int(G.stats.get("pitillos", 0))

## have you ever had any (Tomasa's three)? Then they are on sale at the chinos
func known() -> bool:
	return G.stats.has("pitillos")

## Only the ordinary consumable can be opened, never Tomasa's errand item.
func open_pack() -> bool:
	if int(G.stats.get("inv", {}).get("cajetilla", 0)) < 1:
		return false
	give(PACK)
	G.inventario.remove_item("cajetilla", 1)
	return true

func give(n: int) -> void:
	G.stats["pitillos"] = charges() + n

## "" if you can light one now; otherwise the Loc key that says why not
func why_not() -> String:
	if charges() <= 0:
		return "fumar_none"
	if today() >= PER_DAY:
		return "fumar_day"
	if G.in_car != null:
		return "fumar_car"
	if not (G.phase == "play" or G.phase == "free") or G.dlg != null or G.cine_lock or G.clock_frozen():
		return "fumar_now"
	if G.in_mission() or G.side != null or G.police.chasing or G.police.heat > 0.0 or G.firmas != null:
		return "fumar_busy"
	return ""

## how many you have smoked today (the game's day, which turns at midnight)
func today() -> int:
	if int(G.stats.get("pitillo_dia", -1)) != int(G.day_n):
		return 0
	return int(G.stats.get("pitillo_n", 0))

func can_use() -> bool:
	var why := why_not()
	if why != "":
		G.hud.toast_warning(Loc.t(why), 2.6)
		Sfx.beep(196.0, 0.12, 1, -14.0)
		return false
	return true

func use(count := 1) -> bool:
	if not can_use() or count < 1 or count > available():
		return false
	G.stats["pitillos"] = charges() - count
	G.stats["pitillo_n"] = today() + count
	G.stats["pitillo_dia"] = int(G.day_n)
	start(null, count)
	return true

func available() -> int:
	return maxi(0, mini(charges(), PER_DAY - today()))

## Tomasa's story has its own free pitillo and completion callback.
func start(on_done = null, count := 1) -> void:
	active = true
	_done = on_done
	_t = 0.0
	_hours = count * HOURS
	_left = _hours
	_end_hour = fposmod(G.clock + _hours, 24.0)
	_end_day = G.day_n + int(G.clock + _hours >= 24.0)
	_settle_frame = -1
	_descent = -1.0
	if G.phase == "play" or G.phase == "free":
		_prev_phase = G.phase
	else:
		_prev_phase = "free" if G.si >= 0 and G.si < G.steps.size() and G.steps[G.si]["type"] == "tbc" else "play"
	G.phase = "smoke"
	G.hud.set_prompt("")
	_from_pos = G.cam.position
	_from_look = G.cam_look
	var fwd := _from_look - _from_pos
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
	# up over you and over the roofs, looking up into the sky ahead with the rooftops low in the frame (straight up from
	# where the camera was, a wall filled the picture in a narrow street)
	var foot: Vector3 = G.player.global_position
	_sky_pos = foot + Vector3.UP * RISE - fwd * 2.0
	_sky_look = _sky_pos + fwd * 10.0 + Vector3.UP * 7.0
	_lit = false
	if G.player.neck != null and G.player.neck.get_node_or_null("cigarette") == null:
		G.player._cigarette()
		_lit = true
	Sfx.beep(1800.0, 0.03, 2, -22.0)             # (the lighter)
	G.hud.show_day(UP + PASS + SETTLE + DOWN + 3.0)       # the calendar leaf out, so you see the clock go round

func tick(dt: float) -> void:
	if not active:
		return
	_t += dt
	var k := 1.0
	if _t < UP:
		k = smoothstep(0.0, 1.0, _t / UP)
	elif _settle_frame < 0:
		var remain := _hours * maxf(0.0, 1.0 - (_t - UP) / PASS)
		G._advance_clock((_left - remain) * G.day_seconds / 24.0)
		_left = remain
		if _left <= 0.0:
			# Avoid rounding 23:00 + 1 hour to 23:59:59.999.
			if G.day_n < _end_day:
				G._advance_clock((24.0 - G.clock + 0.000001) * G.day_seconds / 24.0)
			G.clock = _end_hour
			G._apply_sky()
			G.hud.obj_tag.text = G._tag()
			_settle_frame = Engine.get_process_frames()
	elif _descent < 0.0:
		# Storefronts run in _process. Give them a frame at the final hour
		# before their clerks and the street are updated in physics.
		if Engine.get_process_frames() > _settle_frame:
			# Synchronous only. Schedules and mission markers need the original
			# story/free context. Never yield or run a gameplay frame here.
			G.phase = _prev_phase
			G.refresh_after_rest()
			G.phase = "smoke"
			_settle_frame = Engine.get_process_frames()
			_descent = _t + SETTLE
	elif _t < _descent or Engine.get_process_frames() <= _settle_frame:
		G._update_npcs(dt, G.player.p)
	elif _t < _descent + DOWN:
		k = 1.0 - smoothstep(0.0, 1.0, (_t - _descent) / DOWN)
	else:
		_end()
		return
	G.cam.position = _from_pos.lerp(_sky_pos, k)
	G.cam.look_at(_from_look.lerp(_sky_look, k))
	G.player.anim(false, dt, 0.0)

func _end() -> void:
	active = false
	G.phase = _prev_phase
	G.cam.position = _from_pos
	G.cam.look_at(_from_look)
	G.cam_look = _from_look
	if _lit and G.player.neck != null:
		var c = G.player.neck.get_node_or_null("cigarette")
		if c != null:
			c.queue_free()
	_lit = false
	G.hud.toast(Loc.t("fumar_one") if _hours == 1.0 else Loc.t("fumar_after") % int(_hours), 3.0)
	var cb = _done
	_done = null
	if cb != null:
		cb.call()
