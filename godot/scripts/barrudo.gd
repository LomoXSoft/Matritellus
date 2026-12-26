extends Control
## Barrudo. All coordinates on the handset are relative to its upper left.
## The call and rescue scripts own the actual timers and the conversation.
const Portrait = preload("res://scripts/portrait.gd")
const Calls = preload("res://scripts/llamadas.gd")
const INK := Color("2a221c")
const GREEN := Color("39724e")
const BLUE := Color("3f5fae")
const RED := Color("b0452a")
const CREAM := Color("fffcef")
const KEYS := Rect2(16,391,272,84)
var art: Texture2D = load("res://assets/telefono/barrudo.png")
var pen: Font
var bold := FontVariation.new()
var hud
var game
var caller := ""
var status := ""
var emergency := false
var incoming := false
var dialling := false
var active := false
var elapsed := 0.0
var remaining := 0.0
var _face: SubViewport
var _slide := 0.0
var _shown_time := ""
var _clock := ""
var _normal_prompt: StyleBox
var _motor := AudioStreamPlayer.new()
var _pulse := 2.4
var _power := 0.0
var _shift := 0.0
var _swing := 0.0
var _offering := false

func setup(ui) -> void:
	hud = ui
	game = hud.get_parent()
	_normal_prompt = hud.prompt_slot.get_theme_stylebox("panel")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(305,637)
	rotation_degrees = 1
	_motor.stream = preload("res://assets/telefono/vibracion.wav")
	_motor.bus = "SFX"
	add_child(_motor)
	pen = preload("res://scripts/menu.gd").paint_font()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.72
	hide()
	set_process(false)

func display(who: String, state: String, look: Dictionary, sos: bool) -> void:
	if not active or caller != who or emergency != sos:
		_drop_face()
		if not sos and not look.is_empty():
			_face = Portrait.viewport(look,Vector2i(190,234))
			_face.render_target_update_mode = SubViewport.UPDATE_ONCE
			add_child(_face)

	if not active or state != status or caller != who:
		elapsed = 0.0
		_stop_motor()
	caller = who
	status = state
	emergency = sos
	incoming = state == Loc.t("ph_incoming")
	dialling = state == Loc.t("ph_calling")
	active = true
	_style_call()
	show()
	set_process(true)
	_update_display(0.0)
	queue_redraw()

func put_away() -> void:
	if not active:
		return
	active = false
	_stop_motor()
	hide_offer()
	_style_call()
	_dialog_space(0)

func _style_call() -> void:
	var talking := active and not incoming and not dialling
	hud.dlg_bubble.custom_minimum_size.x = 640 if talking else 780
	hud.dlg_text.custom_minimum_size.x = 590 if talking else 730
	hud.dlg_text.add_theme_font_size_override("normal_font_size",23 if talking else 25)
	var answer := StyleBoxFlat.new()
	answer.bg_color = BLUE
	answer.set_corner_radius_all(8)
	answer.shadow_color = Color("233b66")
	answer.shadow_offset = Vector2(0, 3)
	answer.shadow_size = 1
	answer.content_margin_left = 23
	answer.content_margin_right = 23
	answer.content_margin_top = 10
	answer.content_margin_bottom = 10
	var ring := active and incoming
	hud.prompt_slot.add_theme_stylebox_override("panel",answer if ring else _normal_prompt)
	hud.prompt.add_theme_color_override("default_color", CREAM if ring else hud.Foot.Menu.INK)
	hud.prompt.add_theme_font_size_override("normal_font_size", 22 if ring else 19)
	hud.prompt_slot.reset_size()

func _drop_face() -> void:
	if _face != null:
		_face.queue_free()
		_face = null

func _dialog_space(margin: int) -> void:
	if hud.dlg_slot.get_theme_constant("margin_right") != 16+margin:
		hud.dlg_slot.add_theme_constant_override("margin_right",16+margin)

func _layout() -> void:
	var screen: Vector2 = hud.root.size
	# Leave the pedals, speedometer and the on-foot touch controls reachable.
	var drive: bool = hud.speed_slot.visible or game.get("in_car") != null
	var compact := incoming and (Touch.on or drive)
	var ratio := minf(screen.x/1440.0,screen.y/810.0)
	var bottom := screen.y-50*ratio
	var right := screen.x-60*ratio
	if compact:
		if Touch.on and drive:
			right = 322*ratio
			bottom = screen.y-258*ratio
			ratio *= 0.67
		elif Touch.on:
			right = screen.x-35*ratio
			bottom = screen.y-304*ratio
			ratio *= 0.58
		else:
			bottom = screen.y-316
			ratio = minf(ratio,(bottom-38)/665.0)
	elif drive:
		bottom = screen.y-310
		ratio = minf(ratio,(bottom-42)/655.0)
	ratio = maxf(ratio,0.28)
	scale = Vector2.ONE*ratio
	position = Vector2(right-(305-_shift)*ratio,bottom-637*ratio+(1.0-_slide)*screen.y)
	if active and not incoming:
		_dialog_space(clampi(roundi(2*(screen.x-position.x)+795-screen.x),0,maxi(0,int(screen.x)-700)))

func point() -> Vector2:
	var at := get_global_transform()*Vector2(5,430)
	at.y = maxf(at.y,hud.dlg_bubble.global_position.y+15)
	return at

func key_at(p: Vector2) -> int:
	if not active or not is_visible_in_tree():
		return -1
	var local := get_global_transform().affine_inverse()*p
	if not KEYS.has_point(local):
		return -1
	return clampi(floori((local.x-KEYS.position.x)/91.0),0,2)

# One sample contains both bursts. Advancing the same envelope moves the
# handset and swings the olives without moving the surrounding controls.
func vibrate() -> void:
	if active and incoming and not game.get("paused") and is_visible_in_tree():
		_pulse = 0.0
		_motor.play()

func _stop_motor() -> void:
	_motor.stop()
	_pulse = 2.4
	_power = 0.0
	_shift = 0.0
	_swing = 0.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_stop_motor()

func _burst(t: float, length: float, level: float) -> void:
	if t < 0:
		return
	var amount := level * smoothstep(0.0, 0.036, t) * smoothstep(0.0, 0.064, length - t)
	_power += amount
	_shift += amount * (3.3 * sin(TAU * 12 * t) + 0.85 * sin(TAU * 18 * t))
	_swing += level * deg_to_rad(8.6) * sin(16 * t) * exp(-3.9 * t)

func _process(dt: float) -> void:
	if active and game.get("paused"):
		if _pulse < 2.4:
			_stop_motor()
			_layout()
			queue_redraw()
		return
	_update_display(dt)

func _update_display(dt: float) -> void:
	_slide = move_toward(_slide,1.0 if active else 0.0,dt*3.6)
	if not active and _slide <= 0.0:
		hide()
		set_process(false)
		_drop_face()
		return
	if active and incoming:
		_pulse += dt
		_power = 0.0
		_shift = 0.0
		_swing = 0.0
		if _pulse < 2.4 and Settings.data.get("temblor", true):
			_burst(_pulse, 0.29, 1.0)
			_burst(_pulse - 0.43, 0.245, 0.91)
		elif not Settings.data.get("temblor", true):
			_power = 1.0
	_layout()
	if _offering:
		hud.set_dlg_point(point())
	elapsed += dt
	var clock: String = game.clock_text() if game.has_method("clock_text") else ""
	var time := ""
	if incoming:
		var call = game.get("phone_call")
		# (a call with no "left" rings until it is answered: no countdown to show)
		remaining = float(call["left"]) if call is Dictionary and call.has("left") else -1.0
		time = "%d s" % ceili(remaining) if remaining >= 0.0 else ""
	elif dialling:
		time = ".".repeat(1+floori(elapsed*3)%3)
	else:
		time = "%02d:%02d" % [floori(elapsed/60),floori(elapsed)%60]
	if incoming or _clock != clock or _shown_time != time:
		_clock = clock
		_shown_time = time
		queue_redraw()

func _label(c: Control, value: String, box: Rect2, px: int, color: Color, font: Font) -> void:
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > box.size.x:
		px = maxi(11,floori(px*box.size.x/w))
	var base := box.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5
	c.draw_string(font,Vector2(box.position.x,base),value,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,px,color)

func _draw() -> void:
	draw_set_transform(Vector2(9,58),_swing)
	draw_texture_rect_region(art,Rect2(-106,-13,125,202),Rect2(734,32,250,404))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(art,Rect2(-26,-14,352,680),Rect2(0,0,704,1360))
	if incoming and active:
		draw_texture_rect_region(art,Rect2(9,390,115,85),Rect2(738,692,230,170))
		var pulse := Color(1,1,1,0.12+0.88*_power)
		for side in [-1,1]:
			draw_set_transform(Vector2(153,29),side*PI/2)
			draw_texture_rect_region(art,Rect2(-52,-209,105,54),Rect2(751,445,210,108),pulse)
		draw_set_transform(Vector2.ZERO)
		if remaining >= 0.0:
			draw_rect(Rect2(34,370,236*clampf(remaining/Calls.RING_FOR,0,1),6),GREEN)
	elif not _offering:
		# The red key is only available while ringing or answering a question.
		draw_texture_rect_region(art, Rect2(190,400,97,67), Rect2(432,828,194,134), Color(0.55,0.65,0.75,0.65))
	draw_circle(Vector2(49.5,46.5),4.4,Color("b4dc80", 0.6 + 0.4 * _power if incoming else 1.0),true,-1,true)
	_label(self,_clock,Rect2(114,70,94,27),17,CREAM,bold)
	_label(self,status,Rect2(30,102,245,30),16,Color("615043"),bold)
	var box := Rect2(94,137,118,144)
	draw_rect(box,Color("304b56") if emergency else Color("dce7eb"))
	if emergency:
		draw_rect(box.grow(-2),RED)
		draw_rect(Rect2(146,161,13,46),CREAM)
		draw_rect(Rect2(129,178,47,13),CREAM)
		_label(self,"112",Rect2(100,211,106,55),48,CREAM,bold)
	elif _face != null:
		draw_texture_rect(_face.get_texture(),box,false)
	else:
		_label(self,"?",box,72,BLUE,pen)
	_label(self,caller,Rect2(33,283,239,46),26 if emergency else 31,BLUE,pen)
	_label(self,_shown_time,Rect2(39,328,227,35),21,INK,bold)

# Use the dialogue HUD for both the question and its answers. The menu
# still owns the mission callbacks and keyboard/controller selection.
func show_offer(title: String, options: Array, sel: int) -> void:
	if _offering:
		hud.set_answer(sel)
		return
	_offering = true
	hud.set_dlg_point(point())
	hud.dlg_text.text = Loc.rich(title)
	hud.dlg_text.visible_characters = -1
	hud.dlg_ready = false
	hud.dlg_slot.show()
	hud.show_answers(options.map(func(o): return o.text), [true, true], sel,
		func(k: int):
			if _offering:
				options[k]["do"].call(),
		func(k: int):
			if _offering:
				game.menu.sel = k
				hud.set_answer(k))
	queue_redraw()

func hide_offer() -> void:
	if _offering:
		_offering = false
		hud.hide_answers()
		hud.dlg_slot.hide()
		queue_redraw()

func answer_at(p: Vector2, sel: int) -> int:
	var row: int = hud.answer_at(p)
	if row >= 0:
		return row
	match key_at(p):
		0: return 0
		1: return sel
		2: return 1
	return -1

