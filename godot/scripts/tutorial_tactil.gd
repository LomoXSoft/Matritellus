extends Control
## Animated examples inside the existing help scroll. Never take touches away
## from the scroll container or change the real stick and pedal state.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const INK := Color("302921")
const BODY := Color("544638")
const BLUE = F.Menu.ANIL
const RED = F.Menu.ALMAGRE
const CREAM = F.CREAM
var _page := 464
var _row := 130
var _centre := 55
const PERIOD := 2.1
var _plain: Font
var _time := 0.0
var _rows: Array
var _captions := {}
var _diagrams: Control

func configure(rows: Array) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, _page * 2)
	_plain = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
	_captions = {"talk": Loc.t("p_talk"), "drive": Loc.t("p_drive"), "gas": Loc.t("tch_accel"),
		"brake": Loc.t("tch_brake"), "reverse": Loc.t("tch_reverse")}
	_rows = rows
	_diagrams = Control.new()
	_diagrams.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_diagrams.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_diagrams)
	_diagrams.draw.connect(_draw_gestures)

## Keep all three examples together on shorter screens, including their moving fingers.
func compact_page() -> int:
	if _page != 378:
		_page = 378
		_row = 105
		_centre = 47
		custom_minimum_size.y = _page * 2
		queue_redraw()
		_diagrams.queue_redraw()
	return _page

func _process(dt: float) -> void:
	if not is_visible_in_tree() or position.y + size.y + get_parent().position.y <= 0.0:
		return
	var before := int(_time * 24)
	_time = fmod(_time + dt, PERIOD)
	if int(_time * 24) != before:
		_diagrams.queue_redraw()

func _fit(font: Font, value: String, px: int, width: float) -> int:
	var w := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	return px if w <= width else maxi(10, floori(px * width / w))

func _draw() -> void:
	var w := minf(size.x - 8, 570.0)
	var tx := (size.x - w) / 2 + 150
	var available := w - 150
	for j in 2:
		var y := j * _page
		var title: String = Loc.t("foot_ctrl_title" if j == 0 else "car_ctrl_title")
		var pen := S.paint_font()
		S.centered(self, pen, title, Vector2(size.x / 2, y + 24), 31, BLUE)
		var underline := pen.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 31).x + 20
		draw_colored_polygon(Transform2D(-0.02, Vector2(size.x / 2, y + 47)) * F.Menu.brush_stroke(underline, 0, 0.5), RED)
		for k in 3:
			var row: Array = _rows[j * 3 + k]
			var base := y + 64 + k * _row
			if k > 0:
				draw_line(Vector2(8, base - 6), Vector2(size.x - 8, base - 6), Color("dccfb8"), 1.4)
			var body := String(row[1]).format(_captions)
			var px := 18
			var h := _plain.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, available, px).y
			while h > minf(88, _row - 36) and px > 12:
				px -= 1
				h = _plain.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, available, px).y
			var top := base + _centre - (h + 32) * 0.5
			draw_string(_plain, Vector2(tx, top + 20), row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _fit(_plain, row[0], 20, available), INK)
			draw_multiline_string(_plain, Vector2(tx, top + 32 + _plain.get_ascent(px)), body, HORIZONTAL_ALIGNMENT_LEFT, available, px, -1, BODY)

func _draw_gestures() -> void:
	var x := (size.x - minf(size.x - 8, 570.0)) / 2 + 66
	for i in _rows.size():
		var y := (_page if i >= 3 else 0) + 64 + _centre + (i % 3) * _row
		_diagrams.draw_set_transform(Vector2(x, y))
		_gesture(i, _time / PERIOD)

func _finger(p: Vector2, t: float) -> void:
	_diagrams.draw_circle(p, 12 + sin(t * PI) * 3, Color(RED, 0.13), true, -1, true)
	_diagrams.draw_circle(p, 9, CREAM, true, -1, true)
	_diagrams.draw_arc(p, 9, 0, TAU, 40, RED, 1.7, true)
	_diagrams.draw_circle(p, 5.5, RED, true, -1, true)

func _arrow(a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	_diagrams.draw_line(a, b, RED, 2.4, true)
	_diagrams.draw_polyline(PackedVector2Array([b - d * 6 + d.orthogonal() * 4, b, b - d * 6 - d.orthogonal() * 4]), RED, 2.4, true)

func _gesture(i: int, t: float) -> void:
	var c := _diagrams
	S.box(c, Rect2(-64, -36, 128, 72), Color("fffdf5"), 10, F.DEEP, 2)
	c.draw_line(Vector2(57, -7), Vector2(57, 7), F.DEEP, 2.6, true)
	var turn := smoothstep(0.12, 0.65, t)
	if i in [0, 1, 3]:
		var left := i != 1
		S.box(c, Rect2(-59 if left else -3, -31, 55, 62), Color("dce5f6"), 6)
		for y in range(-27, 29, 6):
			c.draw_line(Vector2(-4, y), Vector2(-4, y + 2), Color("9baece"), 1.2)
		var start := Vector2(-36, 10 if i == 0 else 0) if left else Vector2(8, 10)
		var end := Vector2(-17, -22) if i == 0 else (Vector2(-14, 0) if left else Vector2(42, -18))
		if left:
			c.draw_arc(start, 17, 0, TAU, 40, BLUE, 1.7, true)
			c.draw_circle(start, 6, Color(BLUE, 0.36), true, -1, true)
		_arrow(start, end)
		_finger(start.lerp(end, turn * 0.84), t)
		if i == 3:
			c.draw_circle(Vector2(30, 10), 17, BLUE, true, -1, true)
			_finger(Vector2(30, 10), t)
	elif i == 2:
		S.box(c, Rect2(-45, -16, 83, 32), Color("ede0c5") if t > 0.5 else CREAM, 15, BLUE, 1)
		var pen := S.paint_font()
		S.centered(c, pen, _captions.talk, Vector2(-4, -1), _fit(pen, _captions.talk, 18, 68), BLUE)
		c.draw_line(Vector2(-23, 10), Vector2(14, 9), RED, 1.8, true)
		_finger(Vector2(37, 20).lerp(Vector2(30, 11), turn), t)
	elif i == 4:
		var pedal: String = _captions.reverse if turn > 0.66 else _captions.brake
		S.box(c, Rect2(-54, -16, 70, 32), F.DEEP, 16)
		S.centered(c, _plain, pedal, Vector2(-19, -1), _fit(_plain, pedal, 14, 64), CREAM)
		c.draw_circle(Vector2(36, -3), 15, Color("f6efdb"), true, -1, true)
		c.draw_arc(Vector2(36, -3), 15, 0, TAU, 40, BLUE, 1.4, true)
		_finger(Vector2(-6, 12), t)
	else:
		var start := Vector2(28, 15)
		var end := Vector2(28, -19)
		c.draw_circle(start, 15, Color("dce5f6"), true, -1, true)
		c.draw_arc(start, 15, 0, TAU, 40, BLUE, 1.4, true)
		_arrow(Vector2(5, 15), Vector2(5, -16))
		c.draw_arc(end + Vector2(0, -2), 5, PI, TAU, 18, INK, 2, true)
		S.box(c, Rect2(end + Vector2(-7, -2), Vector2(14, 11)), BLUE, 2)
		if t < 0.68:
			_finger(start.lerp(end, turn), t)
		else:
			c.draw_arc(end, 12, 0, TAU, 40, Color("4b8644"), 2, true)
		var pen := S.paint_font()
		S.centered(c, pen, _captions.gas, Vector2(-28, 1), _fit(pen, _captions.gas, 18, 56), BLUE)
