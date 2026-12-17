extends Control
## One notice at a time. HUD owns the deadline, so scene changes and repeated
## progress updates never leave a second tween or a stale warning behind.
const Menu = preload("res://scripts/menu.gd")
const IVORY := Color("fffcef")
const BLUE := Color("354f92")
const RED := Color("b5422a")
const INK := Color("312820")
const TEXT_X := 70
const MAX_TEXT := 369
const ENTER := 0.19
const EXIT := 0.21

var low := false
var kind: StringName
var _heading := ""
var _font: Font
var _ink: Color
var _elapsed := 0.0
var _detail := RichTextLabel.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.scroll_active = false
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_theme_font_size_override("normal_font_size", 19)
	_detail.add_theme_color_override("default_color", INK)
	add_child(_detail)
	hide()

## Only split a short, complete first sentence. Keep inline buttons, formatting,
## long paragraphs and unbroken words in the original rich label.
func _lead(text: String) -> String:
	if text.contains("[") or text.contains("\n"):
		return ""
	for i in text.length():
		if text[i] in ["。", "！", "？"] or (text[i] in [".", "!", "?"] and text.substr(i + 1, 1) == " "):
			text = text.left(i + 1)
			break
	return text if _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x <= MAX_TEXT else ""

func present(source: RichTextLabel, icon: StringName, bottom: bool, replacing: bool) -> void:
	_elapsed = ENTER if replacing and low == bottom else 0.0
	kind = icon
	low = bottom
	_ink = RED if kind in [&"warning", &"reserve"] else BLUE
	_font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else Menu.paint_font()
	var text := source.text.strip_edges()
	_heading = _lead(text)
	var rest := text.substr(_heading.length()).strip_edges()
	# The original string remains available to the game and accessibility checks.
	source.visible = _heading.is_empty()
	_detail.visible = not source.visible and not rest.is_empty()
	var width := _font.get_string_size(_heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	var height := 64.0
	if not rest.is_empty():
		var body := source if source.visible else _detail
		if body == _detail:
			body.text = rest.replace("«Estoy atascado»", "«Estoy\u00a0atascado»")
		body.size = Vector2(MAX_TEXT, 1)
		var columns := minf(MAX_TEXT, ceilf(body.get_content_width()) + 1)
		body.size.x = columns
		body.size.y = body.get_content_height()
		width = maxf(columns, width)
		height = maxf(height, body.size.y + (52 if _detail.visible else 24))
		body.position = Vector2(TEXT_X, 39 if _detail.visible else roundf((height - body.size.y) * 0.5))
	size = Vector2(ceilf(width) + TEXT_X + 21, height)
	show()
	queue_redraw()

func advance(dt: float, left: float, screen: Vector2, top: float) -> void:
	_elapsed += dt
	var progress := minf(1.0, minf(_elapsed / ENTER, left / EXIT))
	var shift := 9.0 * (1.0 - progress) ** 2
	modulate.a = 1.0 - (1.0 - progress) ** 2
	position = Vector2((screen.x - size.x) * 0.5, screen.y - size.y - 16 + shift if low else top - shift).round()

func _draw() -> void:
	var w := size.x
	var h := size.y
	var paper := PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h - 14), Vector2(w - 14, h), Vector2(0, h)])
	draw_set_transform(Vector2(1, 5))
	draw_colored_polygon(paper, Color("3c231f45"))
	draw_set_transform(Vector2(0, 3))
	draw_colored_polygon(paper, Color("cfb995"))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(paper, IVORY)
	draw_colored_polygon(PackedVector2Array([Vector2(w - 14, h), Vector2(w - 14, h - 14), Vector2(w, h - 14)]), Color("e7d6b7"))
	draw_line(Vector2(57, 10), Vector2(57, h - 10), Color("dac8a6"), 1.4, true)
	_icon(Vector2(29, roundf(h / 2)))
	draw_set_transform(Vector2.ZERO)
	if not _heading.is_empty():
		draw_string(_font, Vector2(TEXT_X, 31 if _detail.visible else 39), _heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, _ink)

func _stroke(points: PackedVector2Array, color: Color, width: float) -> void:
	draw_polyline(points, color, width, true)

func _icon(center: Vector2) -> void:
	draw_set_transform(center)
	match kind:
		&"reserve", &"fuel":
			draw_rect(Rect2(-12, -14, 19, 29), _ink)
			draw_rect(Rect2(-9, -11, 13, 9), IVORY)
			draw_rect(Rect2(-15, 14, 25, 3), _ink)
			_stroke([Vector2(5, 2), Vector2(10, 2), Vector2(10, 10), Vector2(13, 12), Vector2(16, 10), Vector2(16, -6), Vector2(10, -12)], _ink, 2.7)
			draw_circle(Vector2(15, -5), 2.6, _ink, true, -1, true)
		&"saffron":
			for angle in [-0.94, 0.94, -0.5, 0.5, 0.0]:
				draw_set_transform(center + Vector2(0, 9), angle)
				var petal := PackedVector2Array([Vector2(0, 2), Vector2(-5, -6), Vector2(-6, -16), Vector2(0, -25), Vector2(6, -16), Vector2(5, -6)])
				draw_colored_polygon(petal, Color("9163a7") if absf(angle) > 0.6 else Color("ad86c1"))
				draw_line(Vector2(0, 0), Vector2(0, -17), Color("7e558f"), 1.4, true)
			draw_set_transform(center)
			for x in [-5, 0, 5]:
				draw_line(Vector2(0, 7), Vector2(x, -7), RED, 2.1, true)
				draw_circle(Vector2(x, -7), 1.9, Color("e4a436"))
			_stroke([Vector2(-15, 8), Vector2(0, 13), Vector2(13, 7)], Color("627c42"), 3)
		&"signature":
			draw_set_transform(center, -0.82)
			draw_rect(Rect2(-9, -4, 23, 9), BLUE)
			draw_colored_polygon(PackedVector2Array([Vector2(-9, -4), Vector2(-17, 0), Vector2(-9, 5)]), BLUE)
			draw_rect(Rect2(15, -4, 4, 9), RED)
			draw_set_transform(center)
			draw_line(Vector2(-15, 15), Vector2(14, 15), BLUE, 2, true)
		&"done":
			draw_arc(Vector2.ZERO, 16, 0, TAU, 48, BLUE, 2.5, true)
			_stroke([Vector2(-8, 0), Vector2(-2, 6), Vector2(10, -7)], BLUE, 3.8)
		&"warning":
			_stroke([Vector2(0, -17), Vector2(18, 14), Vector2(-18, 14), Vector2(0, -17)], RED, 2.6)
			draw_line(Vector2(0, -6), Vector2(0, 4), RED, 3.4, true)
			draw_circle(Vector2(0, 9), 1.9, RED, true, -1, true)
		_:
			draw_arc(Vector2.ZERO, 16, 0, TAU, 48, BLUE, 2.5, true)
			draw_circle(Vector2(0, -7), 2.2, BLUE, true, -1, true)
			_stroke([Vector2(-3, -1), Vector2(0, -1), Vector2(0, 8)], BLUE, 3.0)
			draw_line(Vector2(-4, 8), Vector2(4, 8), BLUE, 3.0)

