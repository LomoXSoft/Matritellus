extends Control
## Barrudo. All coordinates on the handset are relative to its upper left.
## The call and rescue scripts own the actual timers and the conversation.
const Portrait = preload("res://scripts/portrait.gd")
const Calls = preload("res://scripts/llamadas.gd")
const BROWN := Color("573626")
const GREEN := Color("40603d")
const NAVY := Color("203b61")
const RED := Color("892d26")
const CREAM := Color("fff5d8")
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
var _normal_dialog: StyleBox
var _normal_prompt: StyleBox
var _pulse := 0.0

func setup(ui) -> void:
	hud = ui
	game = hud.get_parent()
	_normal_dialog = hud.dlg_bubble.get_theme_stylebox("panel")
	_normal_prompt = hud.prompt_slot.get_theme_stylebox("panel")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(305,637)
	rotation_degrees = 3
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
		_pulse = 0.0
	if not active or state != status or caller != who:
		elapsed = 0.0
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
	_style_call()
	_dialog_space(0)

func _panel(fill: Color, rim: Color, radius: int) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = fill
	panel.border_color = rim
	panel.set_corner_radius_all(radius)
	panel.set_border_width_all(2)
	panel.shadow_color = Color("30160852")
	panel.shadow_size = 4
	panel.shadow_offset = Vector2(0,4)
	return panel

func _style_call() -> void:
	var talking := active and not incoming and not dialling
	hud.dlg_bubble.custom_minimum_size.x = 640 if talking else 780
	hud.dlg_text.custom_minimum_size.x = 590 if talking else 730
	hud.dlg_text.add_theme_font_size_override("normal_font_size",23 if talking else 25)
	var paper := _panel(Color("fff8e6"),BROWN,16)
	paper.content_margin_left = 23
	paper.content_margin_right = 23
	paper.content_margin_top = 18
	paper.content_margin_bottom = 13
	hud.dlg_bubble.add_theme_stylebox_override("panel",paper if talking else _normal_dialog)
	var answer := _panel(Color("233d36"),Color("ffeeaf"),11)
	answer.content_margin_left = 23
	answer.content_margin_right = 23
	answer.content_margin_top = 10
	answer.content_margin_bottom = 10
	var ring := active and incoming
	hud.prompt_slot.add_theme_stylebox_override("panel",answer if ring else _normal_prompt)
	hud.prompt.add_theme_color_override("default_color",CREAM if ring else hud.INK)
	hud.prompt.add_theme_font_size_override("normal_font_size",22 if ring else 15)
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
	position = Vector2(right-305*ratio,bottom-637*ratio+(1.0-_slide)*screen.y)
	if active and not incoming:
		_dialog_space(clampi(roundi(2*(screen.x-position.x)+795-screen.x),0,maxi(0,int(screen.x)-700)))

func point() -> Vector2:
	var at := get_global_transform()*Vector2(22,430)
	at.y = maxf(at.y,hud.dlg_bubble.global_position.y+15)
	return at

func key_at(p: Vector2) -> int:
	if not active or not is_visible_in_tree():
		return -1
	var local := get_global_transform().affine_inverse()*p
	if not KEYS.has_point(local):
		return -1
	return clampi(floori((local.x-KEYS.position.x)/91.0),0,2)

func _process(dt: float) -> void:
	if active and game.get("paused"):
		return
	_update_display(dt)

func _update_display(dt: float) -> void:
	_slide = move_toward(_slide,1.0 if active else 0.0,dt*3.6)
	if not active and _slide <= 0.0:
		hide()
		set_process(false)
		_drop_face()
		return
	_layout()
	elapsed += dt
	var clock: String = game.clock_text() if game.has_method("clock_text") else ""
	var time := ""
	if incoming:
		var call = game.get("phone_call")
		remaining = float(call.get("left",Calls.RING_FOR)) if call is Dictionary else Calls.RING_FOR
		time = "%d s" % ceili(maxf(0,remaining))
		_pulse = fmod(elapsed,2.4)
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
	var swing := sin(_pulse*14.0)*maxf(0,1.0-_pulse)*0.20 if incoming else 0.0
	draw_set_transform(Vector2(9,58),swing)
	draw_texture_rect_region(art,Rect2(-106,-13,125,202),Rect2(734,32,250,404))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(art,Rect2(-26,-14,352,680),Rect2(0,0,704,1360))
	if incoming:
		draw_texture_rect_region(art,Rect2(9,390,115,85),Rect2(738,692,230,170))
		var pulse := Color(1,1,1,0.64+0.36*cos(_pulse*TAU/1.2))
		for side in [-1,1]:
			draw_set_transform(Vector2(153,89),side*PI/2)
			draw_texture_rect_region(art,Rect2(-52,-209,105,54),Rect2(751,445,210,108),pulse)
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(34,370,236*clampf(remaining/Calls.RING_FOR,0,1),6),GREEN)
	draw_circle(Vector2(49.5,46.5),4.4,Color("d4f67b") if incoming else Color("94ad8c"),true,-1,true)
	_label(self,_clock,Rect2(114,70,94,27),17,CREAM,bold)
	_label(self,status,Rect2(30,102,245,30),16,RED if emergency else BROWN,bold)
	var box := Rect2(94,137,118,144)
	draw_rect(box,Color("304b56"))
	if emergency:
		draw_rect(box.grow(-2),Color("a42e24"))
		draw_rect(Rect2(146,161,13,46),CREAM)
		draw_rect(Rect2(129,178,47,13),CREAM)
		_label(self,"112",Rect2(100,211,106,55),48,CREAM,bold)
	elif _face != null:
		draw_texture_rect(_face.get_texture(),box.grow(-2),false)
	else:
		_label(self,"?",box,72,CREAM,pen)
	_label(self,caller,Rect2(33,283,239,46),32,NAVY,pen)
	_label(self,_shown_time,Rect2(39,328,227,35),22,GREEN,bold)

func _answer_box(i: int) -> Rect2:
	var s: Vector2 = hud.root.size
	var width := minf(594,s.x*0.48)
	return Rect2(s.x*0.43-width*0.5+i*(width/2+6),s.y-127,width/2-6,54)

func answer_at(p: Vector2, sel: int) -> int:
	for i in 2:
		if _answer_box(i).grow(4).has_point(p):
			return i
	match key_at(p):
		0: return 0
		1: return sel
		2: return 1
	return -1

func draw_offer(c: Control, title: String, options: Array, sel: int) -> void:
	var first := _answer_box(0)
	var box := Rect2(first.position-Vector2(20,65),Vector2(first.size.x*2+52,138))
	c.draw_style_box(_panel(Color("fff8e6"),BROWN,15),box)
	var tip := Vector2(box.end.x+52,box.position.y+2)
	var corner := Vector2(box.end.x-3,box.position.y+29)
	c.draw_colored_polygon(PackedVector2Array([corner,tip,corner+Vector2(0,29)]),Color("fff8e6"))
	var tag := Rect2(box.position+Vector2(23,-28),Vector2(226,43))
	c.draw_rect(tag,RED)
	_label(c,caller,tag.grow(-5),24,CREAM,pen)
	_label(c,title,Rect2(first.position-Vector2(0,47),Vector2(box.size.x-40,41)),23,BROWN,bold)
	for i in 2:
		var r := _answer_box(i)
		c.draw_rect(r,NAVY if i == 0 else RED)
		c.draw_rect(r.grow(-4),Color("ffcc5e") if sel == i else Color("fff1bf88"),false,4 if sel == i else 1)
		_label(c,options[i].text,r.grow(-7),23,CREAM,bold)

