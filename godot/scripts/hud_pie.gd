extends RefCounted
## On-foot HUD. The parent HUD still owns the data, visibility and transitions.
const Menu = preload("res://scripts/menu.gd")
const CREAM := Color("fffcef")
const DEEP := Color("283f78")
const SHADE := Color("33201642")

class Surface extends PanelContainer:
	static func paper(w: int, h: int, bottom: int) -> StyleBoxEmpty:
		var pad := StyleBoxEmpty.new()
		pad.content_margin_left = w
		pad.content_margin_right = w
		pad.content_margin_top = h
		pad.content_margin_bottom = bottom
		return pad

	static func paint_font() -> Font:
		return Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else Menu.paint_font()

	static func box(c: Control, rect: Rect2, fill: Color, radius: int, rim := Color.TRANSPARENT, border := 0) -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.set_corner_radius_all(radius)
		sb.border_color = rim
		sb.set_border_width_all(border)
		c.draw_style_box(sb, rect)

	static func centered(c: Control, font: Font, value: String, p: Vector2, px: int, color: Color) -> void:
		var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var baseline := (font.get_ascent(px) - font.get_descent(px)) * 0.5
		c.draw_string(font, (p + Vector2(-width * 0.5, baseline)).round(), value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

	static func strip(c: Control, size: Vector2, divide := false) -> void:
		box(c, Rect2(Vector2(1, 5), size), SHADE, 7)
		box(c, Rect2(Vector2(0, 3), size), Color("dac8a6"), 7)
		box(c, Rect2(Vector2.ZERO, size), CREAM, 7)
		if divide:
			c.draw_line(Vector2(158, 11), Vector2(158, size.y - 11), Color("dccbae"), 1.5, true)

	static func watch(c: Control, seconds: int, clock: String, urgent: bool) -> void:
		var p := Vector2(34, 40)
		var red := Color("b5422a")
		var ink := red if urgent else Color("354f92")
		c.draw_arc(p, 16, 0, TAU, 56, ink, 2.65, true)
		box(c, Rect2(29, 17, 10, 4), ink, 1)
		c.draw_line(p - Vector2(0, 21), p - Vector2(0, 16), ink, 3, true)
		c.draw_line(p + Vector2(11, -12), p + Vector2(15, -16), ink, 4, true)
		for j in 4:
			var ray := Vector2.from_angle(PI * j / 2)
			c.draw_line(p + ray * 10.6, p + ray * 13, ink, 1.6, true)
		var ray := Vector2.UP.rotated((seconds % 60) * TAU / 60)
		c.draw_line(p - ray * 3, p + ray * 11, red, 2.8, true)
		c.draw_circle(p, 2.4, ink, true, -1, true)
		var width := ThemeDB.fallback_font.get_string_size(clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x
		var px := mini(42, int(4200.0 / width))
		centered(c, ThemeDB.fallback_font, clock, Vector2(102, 37), px, red if urgent else Color("29241e"))

class Calendar extends Surface:
	var _tag := ""
	var _day := ""
	var _time := ""
	var _task := false
	var _day_width := 0.0
	var _time_width := 0.0

	func _init() -> void:
		add_theme_stylebox_override("panel", paper(16, 51, 7))

	func update_leaf(tag: String, task: bool) -> void:
		if _tag == tag and _task == task:
			return
		_tag = tag
		_task = task
		var parts := tag.split(" · ", true, 1)
		_day = parts[0].left(1) + parts[0].substr(1).to_lower() if parts[0] != "" else ""
		_time = parts[1] if parts.size() > 1 else ""
		_day_width = paint_font().get_string_size(_day, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		_time_width = ThemeDB.fallback_font.get_string_size(_time, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		custom_minimum_size = Vector2(maxf(354 if task else 202, _day_width + _time_width + 92), 56)
		queue_redraw()

	func _draw() -> void:
		box(self, Rect2(Vector2(1, 5), size), SHADE, 8)
		box(self, Rect2(Vector2(0, 3), size), Color("dac8a6"), 7)
		box(self, Rect2(Vector2.ZERO, size), Menu.ANIL, 7)
		if _task:
			# The hand-painted edge of the menu's blue skirting, upside down.
			box(self, Rect2(0, 48, size.x, size.y - 48), CREAM, 7)
			var edge := PackedVector2Array()
			for i in 41:
				var x := size.x * i / 40.0
				edge.append(Vector2(x, 47.0 - sin(i * 0.9) * 0.55 - sin(i * 0.31 + 2.0) * 0.68))
			edge.append(Vector2(size.x, 58))
			edge.append(Vector2(0, 58))
			draw_colored_polygon(edge, CREAM)
			draw_polyline(edge.slice(0, 41), CREAM, 1.0, true)
		for x in [22, size.x - 22]:
			draw_circle(Vector2(x, 8), 5, Color("304a89"), true, -1, true)
			box(self, Rect2(x - 3, -9, 6, 19), Color("9b6141"), 3)
		var cy := 25.0 if _task else 28.0
		centered(self, paint_font(), _day, Vector2(24.0 + _day_width / 2.0, cy), 26, Color.WHITE)
		if _time != "":
			centered(self, ThemeDB.fallback_font, _time, Vector2(size.x - 18 - _time_width / 2, cy + 1), 21, Color.WHITE)
			var clock := _time.split(":")
			if clock.size() == 2:
				var p := Vector2(size.x - 36 - _time_width, cy + 1)
				var minutes := float(clock[1])
				draw_arc(p, 9, 0, TAU, 32, Color.WHITE, 2.1, true)
				draw_line(p, p + Vector2.UP.rotated((float(clock[0]) + minutes / 60) * TAU / 12) * 5, Color.WHITE, 2, true)
				draw_line(p, p + Vector2.UP.rotated(minutes * TAU / 60) * 7, Color.WHITE, 2, true)

class Tile extends Surface:
	func _init() -> void:
		add_theme_stylebox_override("panel", paper(38, 4, 8))
		custom_minimum_size = Vector2(166, 49)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		box(self, Rect2(Vector2(0, 4), size), SHADE, 5)
		box(self, r, CREAM, 5, Menu.ANIL, 3)
		box(self, r.grow(-6), Color.TRANSPARENT, 2, Color(Menu.ANIL, 0.77), 1)
		for x in [21, size.x - 21]:
			var p := Vector2(x, size.y / 2)
			draw_colored_polygon(PackedVector2Array([p + Vector2.UP * 4, p + Vector2.RIGHT * 4, p + Vector2.DOWN * 4, p + Vector2.LEFT * 4]), Menu.ANIL)

class Hint extends Surface:
	var _paper := paper(14, 6, 6)
	var _tail := 0
	var _key := ""
	var _caption := ""
	var _marker := false
	var _source := ""
	var _keyboard := false

	func _init() -> void:
		add_theme_stylebox_override("panel", _paper)
		custom_minimum_size = Vector2(0, 42)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		hide()

	func present(line: RichTextLabel, anchored: bool, below: bool, touch: bool) -> void:
		var tail := (-1 if below else 1) if anchored else 0
		var marker := touch and anchored
		var keyboard := not touch and not Controls.pad and get_theme_stylebox("panel") == _paper
		if _source == line.text and _keyboard == keyboard and _tail == tail and _marker == marker:
			return
		_source = line.text
		_keyboard = keyboard
		var key := ""
		var caption := ""
		# Keep the real rich text for controller glyphs, rebinding and compound hints.
		if keyboard and line.text.begins_with("[img") and line.text.count("[img") == 1:
			var path := Controls.icon("interact")
			var glyph := Controls.glyph("interact")
			if path != "" and line.text.contains(path) and glyph.length() == 1:
				key = glyph
				caption = line.get_parsed_text().strip_edges()
		_tail = tail
		_marker = marker
		_key = key
		_caption = caption
		line.self_modulate.a = 0.0 if marker or key != "" else 1.0
		custom_minimum_size.x = 144.0 if key != "" else 50.0
		queue_redraw()

	func _draw() -> void:
		if get_theme_stylebox("panel") != _paper:
			return  # the phone paints the incoming call prompt
		var mid := size * 0.5
		if _marker:
			var at := Vector2(mid.x, size.y - 7 if _tail > 0 else 7)
			var pts := PackedVector2Array([at + Vector2(-11, -4 * _tail), at + Vector2(0, 7 * _tail), at + Vector2(11, -4 * _tail)])
			draw_polyline(pts, Color("251e19a0"), 11, true)
			draw_polyline(pts, CREAM, 8, true)
			draw_polyline(pts, Menu.ANIL, 4, true)
			return
		# The arrow belongs to the same outline, including when pointing up.
		var points := PackedVector2Array()
		var radius := minf(20, mid.x - 11)
		for side in [-1, 1]:
			for i in 17:
				var angle: float = i * PI / 16.0 - side * PI * 0.5
				points.append(mid + Vector2(side * (mid.x - radius - 1), 0) + Vector2.from_angle(angle) * Vector2(radius, mid.y - 1))
			if side == _tail:
				var root := Vector2(mid.x, mid.y + side * (mid.y - 1))
				points.append_array(PackedVector2Array([root + Vector2(side * 9, 0), root + Vector2(0, side * 10), root - Vector2(side * 9, 0)]))
		draw_set_transform(Vector2(1, 3))
		draw_colored_polygon(points, SHADE)
		draw_set_transform(Vector2.ZERO)
		draw_colored_polygon(points, CREAM)
		points.append(points[0])
		draw_polyline(points, Menu.INK, 2.4, true)
		if _key != "":
			box(self, Rect2(12, mid.y - 13, 26, 26), Menu.ANIL, 6)
			centered(self, ThemeDB.fallback_font, _key, Vector2(25, mid.y), 17, CREAM)
			centered(self, ThemeDB.fallback_font, _caption, mid + Vector2(15, -1), 19, Menu.INK)
