extends Control
## A page marker for the start of a mission, a race route or a round result.
const Foot = preload("res://scripts/hud_pie.gd")
const S = Foot.Surface
const M = Foot.Menu
const DURATION := 3.98
const MAX_TEXT := 416
var active := false
var _age := 0.0
var _ink := 0.0
var _line_width := 0.0
var _line_y := 76.0
var _top := 18.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clear()

func clear() -> void:
	active = false
	modulate.a = 0.0
	hide()

func present(title: Label, sub: RichTextLabel, available: float) -> void:
	var font := S.paint_font()
	var limit := clampf(available - 84, 180, MAX_TEXT)
	var px := 46
	while px > 26 and font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > limit:
		px -= 1
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", px)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	var natural := title.get_minimum_size().x
	_line_width = minf(natural, limit)
	if natural > limit:
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.size = Vector2(_line_width, 1)
	var extra := maxf(0.0, title.get_minimum_size().y - font.get_height(px))
	_line_y = 76.0 + extra
	var width := _line_width
	var height := 97.0 + extra
	if sub.visible:
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.size = Vector2(limit, 1)
		width = maxf(width, minf(limit, sub.get_content_width() + 1.0))
		height += maxf(31.0, sub.get_content_height())
	size = Vector2(ceilf(width) + 84, ceilf(height))
	var mid := size.x * 0.5 + 8.0
	title.position = Vector2(mid - _line_width * 0.5, 40 + (extra - title.size.y) * 0.5).round()
	if sub.visible:
		sub.size = Vector2(width, sub.get_content_height())
		sub.position = Vector2(mid - width * 0.5, _line_y + 10).round()
	active = true
	_age = 0.0
	_ink = 0.0
	modulate.a = 0.0
	show()
	queue_redraw()

func advance(dt: float, screen_width: float, top: float) -> void:
	# Leave room for new notices immediately. Slide back up when they disappear.
	_top = top if _age == 0.0 or _top <= top else move_toward(_top, top, 580.0 * dt)
	_age += dt
	if _age >= DURATION:
		clear()
		return
	var leave := smoothstep(3.43, DURATION, _age)
	var enter := 1.0 - pow(1.0 - minf(_age / 0.28, 1.0), 3.0)
	var ink := smoothstep(0.17, 0.54, _age)
	position = Vector2((screen_width - size.x) * 0.5, _top - 13 * (1 - enter + leave)).round()
	modulate.a = enter * (1 - leave)
	if ink != _ink:
		_ink = ink
		queue_redraw()

func _draw() -> void:
	S.strip(self, size)
	draw_colored_polygon(PackedVector2Array([Vector2(14, 0), Vector2(32, 0), Vector2(32, 37),
			Vector2(23, 30), Vector2(14, 37)]), M.ALMAGRE)
	if _ink > 0.001:
		var length := _line_width * _ink
		var mid := Vector2(size.x * 0.5 + 8 - (_line_width - length) * 0.5, _line_y)
		draw_colored_polygon(Transform2D(-0.006, mid) * M.brush_stroke(length, 0, 0.53), M.ALMAGRE)
