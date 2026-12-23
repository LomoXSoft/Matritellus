extends CanvasLayer
## The video camera, Juani La Apariciones's key item (juani.gd; the user, 9 Dec 2026: «La Juani te dará el objeto clave
## cámara, que al activarlo simplemente te pondrá en primera persona con un REC y efecto cámara de vídeo»).
##
## On: through your own eyes (game.gd foot_fp: the car, a call, a faint or a door put it away by themselves), and over
## the screen a camcorder's viewfinder drawn by hand -- the corners, «● REC» blinking, the running time, the battery,
## a fine grain and scanlines. At night (or when asked) the night shot: the picture made grey, lifted and turned
## green by the scene's own colour adjustment (game.env: no extra pass over the screen). Off: as it was.
## The hunt (juani.gd) adds the centre square and the meter (`aim`, `meter`).
##
## The hand and the breath (the user, 9 Dec 2026: «un ligero temblor de mano a la cámara en primera persona, para darle
## más realismo, y quizás la respiración del jugador también, para darle tensión»; only with this camera, not the plain
## first person): the picture sways a little as a camera held in the hand does, a fine tremor on it, more walking,
## more running, more with the fright (`tension`, stirred by the hunt); it rises and falls with the breath. The breath
## is heard in the hunt (`breath_on`): slow when nothing goes on, quicker near a shadow, panting after the run (`pant`).
## Held (box_low: Ctrl, LB, a button of its own on a phone) the breath stops and the hand steadies: the meter fills
## quicker (`steady`); five seconds at most, then a gasp and the hand worse a moment. The sway can be turned off in
## the options (Settings "temblor"); the breath is heard all the same.

const NIGHT_FROM := 21.0
const NIGHT_TO := 7.0
const GREEN := Color(0.55, 1.0, 0.55)

var G
var on := false
var night_shot := false
const ZOOM_STEPS := [1.0, 1.5, 2.0, 3.0, 4.0]
var zoom_step := 0
var aim := false                      # the centre square (the hunt)
var meter := -1.0                     # 0..1 the meter under it (the hunt), -1 none
var t := 0.0                          # how long it has been recording
var sub := ""                         # a line at the foot of the picture (the Juani's, in the hunt), and for how long
var sub_t := 0.0
var flash_a := 0.0                    # the camera's light flashed: a white over the picture, fading
var beam: SpotLight3D                 # ...and its beam, a moment on what it was pointed at
var _beam_t := 0.0
const BOX := 0.15                     # the centre square: this far either side of the middle (a fraction of the height)
var _was_cam := 0
var _env_was := {}
var _view: Control
var _grain: TextureRect
# the hand and the breath
const HOLD_MAX := 5.0                 # seconds the breath can be held
var tension := 0.0                    # 0..1 how frightened: the hand shakes more, the breath quickens (the hunt stirs it)
var breath_on := false                # the breath heard (the hunt)
var holding := false                  # the breath held: the hand steady
var hold_left := HOLD_MAX
var _pant_t := 0.0                    # panting, for this long (after the run)
var _gasp_t := 0.0                    # a gasp just taken: the hand worse a moment
var _bphase := 0.0                    # 0..1 round the breath: in at 0, out at OUT
const OUT := 0.42
var _ht := 0.0
var _amp := 0.0
var _trem := Vector2.ZERO
var _breath: AudioStreamPlayer
var _snd_in: AudioStreamWAV
var _snd_out: AudioStreamWAV

func setup(game) -> void:
	G = game
	layer = 88
	visible = false
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	add_child(_view)
	_grain = TextureRect.new()
	_grain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grain.stretch_mode = TextureRect.STRETCH_TILE
	_grain.texture = _noise_tex()
	_grain.modulate = Color(1, 1, 1, 0.07)
	add_child(_grain)
	move_child(_grain, 0)
	_breath = AudioStreamPlayer.new()
	_breath.bus = "SFX"
	_snd_in = _breath_wav(true)
	_snd_out = _breath_wav(false)
	add_child(_breath)
	game.add_child(self)

## a breath, made here: noise through two soft filters, in (higher, rising, cut short) or out (lower, longer, dying)
static func _breath_wav(inhale: bool) -> AudioStreamWAV:
	var rate := 16000
	var secs := 0.62 if inhale else 0.85
	var count := int(rate * secs)
	var data := PackedByteArray()
	data.resize(count * 2)
	var lp := 0.0
	var lp2 := 0.0
	var k1 := 0.32 if inhale else 0.2
	for i in range(count):
		var x := float(i) / float(count)
		var env: float = (sin(PI * pow(x, 0.75)) * (1.0 - 0.35 * x)) if inhale else (pow(sin(PI * minf(1.0, x * 1.25)), 0.8) * (1.0 - x) * 1.25)
		var w := randf() * 2.0 - 1.0
		lp += (w - lp) * k1
		lp2 += (lp - lp2) * 0.5
		var v: float = (lp - lp2 * 0.55) * env * 1.6
		var s16 := int(clampf(v, -1.0, 1.0) * 32767.0)
		data[i * 2] = s16 & 0xff
		data[i * 2 + 1] = (s16 >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

## frightened at least this much (it settles again by itself)
func stir(x: float) -> void:
	tension = maxf(tension, clampf(x, 0.0, 1.0))

## panting for a while (after the run): heard with the camera down too
func pant(secs: float) -> void:
	_pant_t = maxf(_pant_t, secs)
	tension = 1.0

## how much quicker the meter fills: the breath held, the hand steady
func steady() -> float:
	return 1.6 if holding else 1.0

## the hand on the picture (game.gd, the first person's camera, while this one is up): a small turn to put on it
func hand(dt: float, walking: bool, speed: float) -> Basis:
	_ht += dt
	if not bool(Settings.data.get("temblor", true)):
		return Basis()
	var want: float = 0.0035 + (0.0045 * clampf(speed / 5.2, 0.6, 1.7) if walking else 0.0) + 0.006 * tension
	if _gasp_t > 0.0:
		want *= 1.8
	if holding:
		want *= 0.22
	_amp = lerpf(_amp, want, 1.0 - exp(-3.0 * dt))
	var yaw: float = (sin(_ht * 2.7) * 0.6 + sin(_ht * 4.45 + 1.3) * 0.4) * _amp
	var pitch: float = (sin(_ht * 3.3 + 0.7) * 0.55 + sin(_ht * 5.9 + 2.1) * 0.45) * _amp
	_trem = _trem.lerp(Vector2(randf() - 0.5, randf() - 0.5), 1.0 - exp(-18.0 * dt))      # (the fine tremor of a hand)
	yaw += _trem.x * _amp * 0.5
	pitch += _trem.y * _amp * 0.5
	if not holding:
		pitch += sin(_bphase * TAU) * (0.0022 + 0.0035 * tension)      # (up as the breath comes in, down as it goes)
	var roll: float = sin(_ht * 1.9 + 0.4) * _amp * 0.6
	return Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.FORWARD, roll)

## the breath: round and round, heard in the hunt or panting; held with box_low while the camera is up
func _breath_tick(dt: float) -> void:
	_pant_t = maxf(0.0, _pant_t - dt)
	_gasp_t = maxf(0.0, _gasp_t - dt)
	tension = maxf(0.0, tension - dt * (0.05 if _pant_t > 0.0 else 0.14))
	var free: bool = G.dlg == null and not bool(G.get("paused")) and not G.menu.visible
	var want_hold: bool = on and free and Input.is_action_pressed("box_low")
	if holding:
		hold_left -= dt
		if not want_hold or hold_left <= 0.0:
			holding = false
			_gasp_t = 1.6
			stir(tension + 0.25)
			_bphase = 0.0
			_puff(true, 1.35, -9.0)                # (the air taken back, loud)
			return
	else:
		hold_left = minf(HOLD_MAX, hold_left + dt * 0.7)
		if want_hold and hold_left > 1.0 and not Input.is_action_pressed("run"):
			holding = true
			if _breath.playing:
				_breath.stop()
			return
	if holding:
		return
	var pk: float = minf(1.0, _pant_t / 8.0)                   # (the panting dies down as it runs out)
	var period: float = lerpf(2.0, 0.8, pk) if _pant_t > 0.0 else lerpf(3.8, 1.7, tension)
	var was := _bphase
	_bphase = fmod(_bphase + dt / period, 1.0)
	var heard: bool = _pant_t > 0.0 or (on and breath_on)
	if not heard:
		return
	var quick: float = clampf(3.0 / period, 1.0, 2.2)          # (quick breaths: shorter, higher)
	var vol: float = lerpf(-18.0, -8.0, pk) if _pant_t > 0.0 else lerpf(-21.0, -13.0, tension)
	if _bphase < was:
		_puff(true, quick * randf_range(0.94, 1.04), vol)
	elif was < OUT and _bphase >= OUT:
		_puff(false, quick * randf_range(0.94, 1.04), vol - 1.5)

func _puff(inhale: bool, pitch: float, vol: float) -> void:
	_breath.stream = _snd_in if inhale else _snd_out
	_breath.pitch_scale = clampf(pitch, 0.7, 2.4)
	_breath.volume_db = vol
	_breath.play()

static func _noise_tex() -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var v := randf()
			img.set_pixel(x, y, Color(v, v, v, 1.0) if y % 3 != 0 else Color(0, 0, 0, 1.0))
	return ImageTexture.create_from_image(img)

## a line at the foot of the picture for `secs`
func say_sub(text: String, secs := 3.0) -> void:
	sub = text
	sub_t = secs

## its light, once: a flash over the picture and the beam on what is in the middle, a couple of seconds
func flash() -> void:
	flash_a = 1.0
	_beam_t = 2.6
	if beam == null and G.cam != null:
		beam = SpotLight3D.new()
		beam.light_energy = 7.0
		beam.spot_range = 45.0
		beam.spot_angle = 13.0
		beam.spot_attenuation = 0.6
		beam.light_color = Color(1.0, 0.97, 0.88)
		beam.shadow_enabled = false
		G.cam.add_child(beam)
	if beam != null:
		beam.visible = true
	Sfx.noise(0.12, -10.0)
	Sfx.beep(2400.0, 0.05, 2, -14.0, -900.0)

## is this point in the world in the centre square, in front of the camera, within `reach`?
func centred(pt: Vector3, reach: float) -> bool:
	if not on or G.cam == null or G.cam.is_position_behind(pt):
		return false
	if G.cam.global_position.distance_to(pt) > reach:
		return false
	var vs: Vector2 = G.get_viewport().get_visible_rect().size
	var sp: Vector2 = G.cam.unproject_position(pt)
	var d: Vector2 = (sp - vs / 2.0).abs() / maxf(vs.y, 1.0)
	return d.x < BOX and d.y < BOX * 1.2

static func is_night(clock: float) -> bool:
	return clock >= NIGHT_FROM or clock < NIGHT_TO

## can it be raised now: on foot, outside, nothing in the way
func can() -> bool:
	return G.in_car == null and not G.indoors and G.player != null and G.phone_call == null and G.dlg == null \
		and (G.phase == "play" or G.phase == "free")

func handle_input(e: InputEvent) -> bool:
	if not on or not can() or G.paused or G.map_open or G.cine_lock:
		return false
	if e.is_action_pressed("cam_mode"):
		return toggle()
	if e.is_action_pressed("radio"):
		_night(not night_shot)
		Sfx.beep(990.0 if night_shot else 660.0, 0.04, 1, -18.0)
		return true
	var step := 0
	if e.is_action_pressed("visor_in"):
		step = 1
	elif e.is_action_pressed("visor_out"):
		step = -1
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			step = 1
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			step = -1
	if step == 0:
		return false
	zoom_step = clampi(zoom_step + step, 0, ZOOM_STEPS.size() - 1)
	return true

func toggle() -> bool:
	if on:
		# During the hunt first-person mode automatically raises the camera.
		if breath_on:
			_was_cam = 0
		set_on(false)
		return true
	if not can():
		Sfx.beep(196.0, 0.1, 1, -14.0)
		return false
	set_on(true)
	return true

func set_on(v: bool, night := -1) -> void:
	if v == on:
		if v and night >= 0:
			_night(night == 1)
		return
	on = v
	visible = v
	zoom_step = 0
	t = 0.0
	if v:
		_was_cam = int(G.foot_cam)
		if G.foot_cam != 1:
			G.set_foot_cam(1)
		_night(is_night(float(G.clock)) if night < 0 else night == 1)
		Sfx.beep(1320.0, 0.05, 1, -16.0)
	else:
		_night(false)
		G.cam.fov = float(Settings.data["fov"])
		aim = false
		meter = -1.0
		sub = ""
		holding = false
		flash_a = 0.0
		_beam_t = 0.0
		if beam != null:
			beam.visible = false
		if G.foot_cam != _was_cam:
			G.set_foot_cam(_was_cam)
		Sfx.beep(660.0, 0.05, 1, -16.0)

func _night(v: bool) -> void:
	if v == night_shot or G.env == null:
		return
	night_shot = v
	var e: Environment = G.env
	if v:
		_env_was = {"b": e.adjustment_brightness, "s": e.adjustment_saturation, "c": e.adjustment_contrast, "cc": e.adjustment_color_correction}
		var g := Gradient.new()
		g.set_color(0, Color(0.0, 0.04, 0.0))
		g.set_color(1, Color(0.82, 1.0, 0.78))
		g.add_point(0.45, Color(0.18, 0.62, 0.2))
		var gt := GradientTexture1D.new()
		gt.gradient = g
		e.adjustment_brightness = float(_env_was["b"]) * 2.4
		e.adjustment_saturation = 0.0
		e.adjustment_contrast = 1.1
		e.adjustment_color_correction = gt
	else:
		e.adjustment_brightness = float(_env_was.get("b", e.adjustment_brightness))
		e.adjustment_saturation = float(_env_was.get("s", 1.18))
		e.adjustment_contrast = float(_env_was.get("c", 1.04))
		e.adjustment_color_correction = _env_was.get("cc")

func tick(dt: float) -> void:
	_breath_tick(dt)
	if not on:
		return
	if not G.foot_fp() or G.in_car != null or G.indoors:      # (in the car, through a door, a call: put away)
		set_on(false)
		return
	# Magnify the lens only. Leave the third-person follow distance alone.
	var base := float(Settings.data["fov"])
	var target := rad_to_deg(2.0 * atan(tan(deg_to_rad(base) * 0.5) / float(ZOOM_STEPS[zoom_step])))
	G.cam.fov = lerpf(G.cam.fov, target, 1.0 - exp(-15.0 * dt)) if absf(G.cam.fov - target) > 0.01 else target
	t += dt
	sub_t = maxf(0.0, sub_t - dt)
	flash_a = maxf(0.0, flash_a - dt * 1.6)
	if _beam_t > 0.0:
		_beam_t -= dt
		if _beam_t <= 0.0 and beam != null:
			beam.visible = false
	_grain.position = Vector2(randf_range(-64, 0), randf_range(-64, 0))
	_view.queue_redraw()

func _readout(font: Font, pos: Vector2, text: String, px: int) -> void:
	_view.draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 3, Color(0,0,0,0.42))
	_view.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color.WHITE)

func _draw_view() -> void:
	var s: Vector2 = _view.size
	var u: float = minf(s.y / 720.0, s.x / 900.0)
	var white := Color(1, 1, 1, 0.9)
	var m := 34.0 * u
	var l := 46.0 * u
	var w := 3.0 * u
	for c in [[Vector2(m, m), Vector2(1, 1)], [Vector2(s.x - m, m), Vector2(-1, 1)], [Vector2(m, s.y - m), Vector2(1, -1)], [Vector2(s.x - m, s.y - m), Vector2(-1, -1)]]:
		var p: Vector2 = c[0]
		var d: Vector2 = c[1]
		_view.draw_line(p, p + Vector2(d.x * l, 0), white, w)
		_view.draw_line(p, p + Vector2(0, d.y * l), white, w)
	var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
	var fs := int(26 * u)
	if fmod(t, 1.0) < 0.6:
		_view.draw_circle(Vector2(m + 30 * u, m + 30 * u), 9.0 * u, Color(0.95, 0.12, 0.1))
	_readout(font, Vector2(m + 48 * u, m + 40 * u), "REC", fs)
	var secs := int(t)
	var tc := "%02d:%02d:%02d" % [secs / 3600, (secs / 60) % 60, secs % 60]
	var time_x := m + 134*u if Touch.on else s.x - m - 170*u
	_readout(font, Vector2(time_x, m + 40 * u), tc, fs)
	var zoom := "×%s" % str(ZOOM_STEPS[zoom_step])
	if Loc.comma():
		zoom = zoom.replace(".",",")
	if Touch.on:
		_readout(font, Vector2(m+30*u,m+78*u), zoom, fs)
	else:
		var wheel: String = Loc.t("key_dpad")+" ↑↓" if Controls.pad else Loc.t("visor_wheel")
		var hint := "%s  %s     %s  %s     %s  %s" % [Controls.glyph("cam_mode"),Loc.t("tch_close"),Controls.glyph("radio"),Loc.t("visor_night"),wheel,zoom]
		var width := maxf(1, s.x - 460*u)
		var px := int(18*u)
		var tw := font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		if tw > width:
			px = maxi(10, floori(px * width / tw))
		_view.draw_rect(Rect2((s.x-minf(tw,width))/2-12*u,m+6*u,minf(tw,width)+24*u,42*u),Color(0,0,0,0.5))
		_view.draw_string(font,Vector2((s.x-width)/2,m+34*u),hint,HORIZONTAL_ALIGNMENT_CENTER,width,px,white)
	# the battery, bottom right
	var b0 := Vector2(s.x - m - 74 * u, s.y - m - 40 * u)
	_view.draw_rect(Rect2(b0, Vector2(52 * u, 22 * u)), white, false, 2.0 * u)
	_view.draw_rect(Rect2(b0 + Vector2(52 * u, 6 * u), Vector2(5 * u, 10 * u)), white)
	for i in range(3):
		_view.draw_rect(Rect2(b0 + Vector2((4 + i * 16) * u, 4 * u), Vector2(12 * u, 14 * u)), white)
	if night_shot:
		_readout(font, Vector2(m + 10 * u, s.y - m - 20 * u), "NIGHT", int(20 * u))
	# the breath: how long it can still be held, and (while hunting) which button holds it
	if aim or holding or hold_left < HOLD_MAX:
		var hb := Vector2(m + 10 * u, s.y - m - 62 * u)
		var hw := 120.0 * u
		_view.draw_rect(Rect2(hb, Vector2(hw, 7 * u)), Color(0, 0, 0, 0.45))
		var lung := Color(0.6, 0.85, 1.0, 0.95) if holding else Color(1, 1, 1, 0.7)
		_view.draw_rect(Rect2(hb, Vector2(hw * clampf(hold_left / HOLD_MAX, 0.0, 1.0), 7 * u)), lung)
		if aim and not Touch.on:
			_view.draw_string(font, hb - Vector2(0, 8 * u), Loc.t("cam_aguantar") % Controls.glyph("box_low"), HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * u), white)
	if aim:
		var c := s / 2.0
		var r := BOX * s.y
		_view.draw_rect(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), Color(1, 1, 1, 0.75), false, 2.0 * u)
		_view.draw_line(c - Vector2(10 * u, 0), c + Vector2(10 * u, 0), white, 1.5 * u)
		_view.draw_line(c - Vector2(0, 10 * u), c + Vector2(0, 10 * u), white, 1.5 * u)
	if meter >= 0.0:
		var c2 := Vector2(s.x / 2.0, s.y - m - 30 * u)
		var bw := 300.0 * u
		_view.draw_rect(Rect2(c2 - Vector2(bw / 2, 8 * u), Vector2(bw, 16 * u)), Color(0, 0, 0, 0.45))
		_view.draw_rect(Rect2(c2 - Vector2(bw / 2, 8 * u), Vector2(bw * clampf(meter, 0.0, 1.0), 16 * u)), Color(0.95, 0.9, 0.5, 0.95))
		_view.draw_rect(Rect2(c2 - Vector2(bw / 2, 8 * u), Vector2(bw, 16 * u)), white, false, 2.0 * u)
	if sub_t > 0.0 and sub != "":
		var sfs := int(24 * u)
		var tw: float = font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
		var sp := Vector2(s.x / 2.0 - tw / 2.0, s.y - m - 70 * u)
		_view.draw_rect(Rect2(sp - Vector2(12 * u, 26 * u), Vector2(tw + 24 * u, 36 * u)), Color(0, 0, 0, 0.55))
		_view.draw_string(font, sp, sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color(1.0, 0.95, 0.6))
	if flash_a > 0.0:
		_view.draw_rect(Rect2(Vector2.ZERO, s), Color(1, 1, 1, flash_a * 0.85))
