extends Control
## The will. The artwork comes from tools/testamento.mjs, all the reading is live type.
const SIZE := Vector2(1440, 810)
const INK := Color("2d4160")
const RED := Color("a63622")
const BLACK := Color("372719")
const WHITE := Color("fff3dc")
const MenuScript = preload("res://scripts/menu.gd")

var stage: Control
var envelope: Control
var flap: TextureRect
var seal: TextureRect
var sheet: Control
var portrait: Control
var house: Control
var keys: TextureRect
var circle: Control
var subject: Label
var body: RichTextLabel
var note: Label
var farewell: Label
var number: Label
var pips: Array[ColorRect] = []
var forward: Label
var back: Label
var serif := SystemFont.new()
var turn: Tween
var page := -1

func _mount(parent: Control, item: Control, at: Vector2, dimensions: Vector2) -> void:
	item.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(item)
	item.position = at
	item.size = dimensions
	item.pivot_offset = dimensions * 0.5

func _group(at: Vector2, dimensions: Vector2) -> Control:
	var group := Control.new()
	_mount(stage, group, at, dimensions)
	return group

func _picture(parent: Control, asset: String, x: int, y: int) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = load("res://assets/testamento/" + asset + ".png")
	_mount(parent, pic, Vector2(x, y), pic.texture.get_size())
	return pic

func _label(parent: Control, value: String, rect: Rect2, px: int, color: Color, handwritten := false) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", MenuScript.paint_font() if handwritten else serif)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mount(parent, l, rect.position, rect.size)
	_fit(l, value, px, rect.size)
	return l

func _fit(l: Label, value: String, px: int, bounds: Vector2) -> void:
	l.text = value
	l.add_theme_font_size_override("font_size", px)
	while px > 14 and (l.get_minimum_size().x > bounds.x or l.get_minimum_size().y > bounds.y):
		px -= 1
		l.add_theme_font_size_override("font_size", px)
	l.size = bounds

func _line(parent: Control, points: PackedVector2Array, color: Color, width: float) -> void:
	var line := Line2D.new()
	line.points = points
	line.width = width
	line.default_color = color
	line.antialiased = true
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(line)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	serif.font_names = PackedStringArray(["Georgia", "Liberation Serif", "Noto Serif", "DejaVu Serif", "serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	var desk := _picture(self, "mesa", 0, 0)
	desk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	desk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	desk.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	stage = Control.new()
	_mount(self, stage, Vector2.ZERO, SIZE)
	resized.connect(_layout)
	_layout()
	envelope = _group(Vector2(431, 239), Vector2(578, 343))
	envelope.rotation_degrees = -4
	_picture(envelope, "sobre", -30, -26)
	_label(envelope, Loc.t("story_mail").to_upper(), Rect2(25, 285, 230, 40), 16, BLACK)
	flap = _picture(envelope, "solapa", -30, -26)
	flap.pivot_offset = Vector2(30, 26)
	seal = _picture(envelope, "lacre", 207, 123)
	portrait = _group(Vector2(150, 210), Vector2(334, 464))
	_picture(portrait, "retrato", -28, -25)
	_label(portrait, Loc.t("story_photo"), Rect2(16, 352, 302, 58), 32, INK, true)
	_label(portrait, Loc.t("story_age"), Rect2(16, 411, 302, 28), 18, BLACK)
	house = _group(Vector2(42, 350), Vector2(430, 340))
	_picture(house, "casa", -27, -26)
	_label(house, Loc.t("story_house"), Rect2(10, 280, 410, 52), 29, INK, true)
	circle = Control.new()
	_mount(house, circle, Vector2(16, 16), Vector2(398, 265))
	var ring := PackedVector2Array()
	for i in range(50):
		var a := PI + i * TAU / 45
		ring.append(Vector2(222 + 78 * cos(a), 86 + 19 * sin(a) - 6 * cos(a) + 0.08 * i))
	_line(circle, ring, RED, 4)
	_line(circle, [Vector2(375,35), Vector2(350,37), Vector2(327,46), Vector2(310,59), Vector2(298,74), Vector2(298,49)], RED, 4)
	_line(circle, [Vector2(298,74), Vector2(323,62)], RED, 4)
	keys = _picture(stage, "llaves", 57, 473)
	_build_sheet()
	for item in [sheet, portrait, house, keys]:
		item.modulate.a = 0.0
	back = _label(stage, "←  " + Loc.t("story_prev"), Rect2(28, 724, 205, 68), 29, WHITE, true)
	back.add_theme_color_override("font_shadow_color", Color.BLACK)
	back.add_theme_constant_override("shadow_offset_y", 2)
	forward = _label(stage, "", Rect2(0, 0, 300, 58), 30, WHITE, true)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("354f80")
	style.set_border_width_all(1)
	style.border_color = Color("a3aab3")
	style.set_corner_radius_all(4)
	style.shadow_size = 5
	style.shadow_offset = Vector2(2, 4)
	forward.add_theme_stylebox_override("normal", style)

func _layout() -> void:
	stage.scale = Vector2.ONE * minf(size.x / SIZE.x, size.y / SIZE.y)
	stage.position = (size - SIZE) * 0.5

func _build_sheet() -> void:
	sheet = _group(Vector2(260, 148), Vector2(826, 658))
	sheet.pivot_offset = Vector2(0, 658)
	_picture(sheet, "folio", -35, -28)
	_label(sheet, Loc.t("story_deed"), Rect2(28, 124, 770, 78), 51, INK, true)
	subject = _label(sheet, "", Rect2(44, 205, 738, 42), 19, RED)
	var spaced := FontVariation.new()
	spaced.base_font = serif
	spaced.variation_embolden = 0.6
	spaced.spacing_glyph = 3
	subject.add_theme_font_override("font", spaced)
	body = RichTextLabel.new()
	body.bbcode_enabled = true
	body.scroll_active = false
	body.add_theme_font_override("normal_font", serif)
	var bold := FontVariation.new()
	bold.base_font = serif
	bold.variation_embolden = 1.1
	body.add_theme_font_override("bold_font", bold)
	body.add_theme_color_override("default_color", BLACK)
	body.add_theme_constant_override("line_separation", 4)
	_mount(sheet, body, Vector2(73, 262), Vector2(684, 192))
	note = _label(sheet, Loc.t("story_note"), Rect2(70, 463, 265, 85), 30, Color("244f91"), true)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.rotation_degrees = -3
	_line(note, [Vector2(0,86), Vector2(note.get_minimum_size().x,84)], Color("244f91"), 2)
	farewell = _label(sheet, "", Rect2(65, 376, 696, 90), 48, INK, true)
	number = _label(sheet, "", Rect2(50, 576, 128, 38), 15, BLACK)
	number.add_theme_font_override("font", spaced)
	for i in range(4):
		var pip := ColorRect.new()
		_mount(sheet, pip, Vector2(184 + i * 18, 591), Vector2(8, 8))
		pip.rotation_degrees = 45
		pips.append(pip)
	_label(sheet, Loc.t("story_notary").to_upper(), Rect2(560, 579, 195, 32), 16, BLACK)

func _write() -> void:
	_fit(subject, "◆  " + String(Loc.t("story_sections")[page]).to_upper() + "  ◆", 19, Vector2(738,42))
	_fit(number, Loc.t("story_folio").to_upper() + " %02d" % (page + 1), 15, Vector2(128,38))
	for i in range(pips.size()):
		pips[i].color = RED if i == page else Color("ad9676")
	var parts := String(Loc.t("prologue")[page]).split("\n\n", true, 1)
	var words := parts[0]
	if Loc.lang == "es":
		var accent: String = ["la Eufrasia", "una casa vieja", Loc.own("tejao a ratos"), "es tuya"][page]
		words = words.replace(accent, "[b]" + accent + "[/b]")
	body.text = words
	var limit := 112 if parts.size() > 1 else 192
	for px in range(35, 18, -1):
		body.add_theme_font_size_override("normal_font_size", px)
		body.add_theme_font_size_override("bold_font_size", px)
		if body.get_content_height() <= limit:
			break
	note.visible = page == 2
	_fit(farewell, parts[1] if parts.size() > 1 else "", 48, Vector2(696,90))

func _move(item: Control, at: Vector2, degrees: float, zoom: float, shown: bool) -> void:
	turn.tween_property(item, "position", at, 0.44)
	turn.tween_property(item, "rotation_degrees", degrees, 0.44)
	turn.tween_property(item, "scale", Vector2.ONE * zoom, 0.44)
	turn.tween_property(item, "modulate:a", float(shown), 0.26)

func turn_to(index: int) -> void:
	var opening := page < 0
	page = index
	back.visible = page > 0
	var action := "story_open" if page < 0 else ("story_close" if page == 3 else "tch_go_on")
	forward.text = Loc.t(action) + "  →"
	forward.size = Vector2(forward.get_minimum_size().x + 52, 58)
	forward.position = Vector2(720 - forward.size.x * 0.5, 680) if page < 0 else Vector2(1390 - forward.size.x, 730)
	if page < 0:
		return
	if turn != null:
		turn.kill()
	turn = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	seal.hide()
	turn.tween_property(flap, "scale:y", -1.0, 0.42)
	_move(envelope, Vector2(-84,322), -13, 1, true)
	_move(portrait, [Vector2(90,150),Vector2(90,21),Vector2(90,21),Vector2(90,-3)][page],
		-7 if page == 0 else -11, [1.0,0.76,0.76,0.72][page], true)
	_move(house, [Vector2(34,350),Vector2(34,305),Vector2(39,290),Vector2(34,191)][page],
		[5,5,-4,4][page], [1.0,1.0,1.04,0.82][page], page > 0)
	circle.visible = page == 2
	if page == 3:
		keys.position.y = 410
	_move(keys, Vector2(57,473), -4, 1, page == 3)
	if opening:
		sheet.rotation_degrees = -8
	else:
		sheet.position += Vector2(8, -8)
	_move(sheet, Vector2(460,52), 1.3, 1, true)
	_write()
	for item in [body, subject, farewell, note]:
		item.modulate.a = 0.0
		turn.tween_property(item, "modulate:a", 1.0, 0.25).set_delay(0.1)

func navigation(e: InputEvent) -> int:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION \
			or e is InputEventScreenTouch and e.index == 0 and e.pressed and not e.canceled:
		var at: Vector2 = stage.get_global_transform_with_canvas().affine_inverse() * e.position
		return -1 if page > 0 and at.x < 330 and at.y > 705 else 1
	if e.is_action_pressed("m_back") or e.is_action_pressed("m_left"):
		return -1
	if e.is_action_pressed("m_accept") or e.is_action_pressed("interact") or e.is_action_pressed("m_right"):
		return 1
	return 0
