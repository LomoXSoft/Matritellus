extends Control
## Paint the game's shared touch controls. Input, hitboxes and placement live in touch.gd.
const Menu = preload("res://scripts/menu.gd")
const BLUE = Menu.ANIL
const RED = Menu.ALMAGRE
const CREAM := Color("fffcef")
const DEEP := Color("283f78")
const SHADE := Color("33201642")
var pen := Menu.paint_font()
var plain := ThemeDB.fallback_font
var _captions := {}

func box(r: Rect2, fill: Color, radius: int, edge: Color = Color.TRANSPARENT, thick: int = 0) -> void:
	var s = StyleBoxFlat.new()
	s.bg_color = fill
	s.set_corner_radius_all(radius)
	s.set_border_width_all(thick)
	s.border_color = edge
	draw_style_box(s, r)

func stroke(pts: Array, col: Color, w: float) -> void:
	draw_polyline(PackedVector2Array(pts), col, w, true)

func underline(at: Vector2, w: float) -> void:
	draw_colored_polygon(Transform2D(-0.02, at) * Menu.brush_stroke(w, 0, 0.44), RED)

func disc(p: Vector2, r: float, fill: Color, edge: Color) -> void:
	draw_circle(p + Vector2(0, 2), r + 1.5, SHADE, true, -1, true)
	draw_circle(p, r, fill, true, -1, true)
	draw_arc(p, r, 0, TAU, 80, edge, 2.4, true)

func shortcut(kind: String, p: Vector2, r: float, caption: String, held: bool) -> void:
	disc(p, r, CREAM if held else Color(CREAM, 0.95), DEEP)
	draw_set_transform(p, 0.0, Vector2.ONE * r / 27.0)
	match kind:
		"pause":
			for x in [-8, 3]:
				box(Rect2(x, -10, 5, 20), DEEP, 2)
		"map":
			var pts = [Vector2(-13, -8), Vector2(-5, -12), Vector2(5, -8), Vector2(13, -12), Vector2(13, 8), Vector2(5, 12), Vector2(-5, 8), Vector2(-13, 12)]
			stroke(pts+[pts[0]], DEEP, 2.4)
			for i in [1, 2]:
				draw_line(pts[i], pts[7 - i], DEEP, 2.1, true)
		"cam_mode":
			box(Rect2(-14, -8, 28, 19), Color.TRANSPARENT, 4, DEEP, 2)
			box(Rect2(-7, -12, 14, 6), DEEP, 2)
			draw_arc(Vector2(0, 1), 5, 0, TAU, 28, DEEP, 2.3, true)
			draw_circle(Vector2(9, -4), 1.4, DEEP, true, -1, true)
		"inventory":
			draw_arc(Vector2(0, -10), 4, PI, TAU, 20, DEEP, 2.2, true)
			box(Rect2(-11, -10, 22, 23), Color.TRANSPARENT, 7, DEEP, 2)
			box(Rect2(-7, 1, 14, 9), Color.TRANSPARENT, 3, DEEP, 2)
			draw_line(Vector2(-6, -4), Vector2(6, -4), DEEP, 2, true)
		"radio":
			box(Rect2(-13, -7, 26, 18), Color.TRANSPARENT, 3, DEEP, 2)
			draw_line(Vector2(-10, -7), Vector2(7, -14), DEEP, 2, true)
			draw_arc(Vector2(-5, 2), 4, 0, TAU, 20, DEEP, 2, true)
			for y in [-1, 4]:
				draw_line(Vector2(2, y), Vector2(9, y), DEEP, 2, true)
		"night_on", "night_off":
			draw_circle(Vector2.ZERO, 12, DEEP, true, -1, true)
			draw_circle(Vector2(5,-5), 10, CREAM, true, -1, true)
			if kind == "night_on":
				draw_circle(Vector2(9,8), 4, Color("23904b"), true, -1, true)
		"visor_in", "visor_out":
			var lens := Vector2(-3,-3)
			draw_arc(lens, 10.5, 0, TAU, 36, DEEP, 2.4, true)
			draw_line(Vector2(4,4), Vector2(13,13), DEEP, 3.5, true)
			draw_line(lens-Vector2(6,0), lens+Vector2(6,0), DEEP, 2.2, true)
			if kind == "visor_in":
				draw_line(lens-Vector2(0,6), lens+Vector2(0,6), DEEP, 2.2, true)
		"close":
			for s in [-1, 1]:
				draw_line(Vector2(-9, -9 * s), Vector2(9, 9 * s), DEEP, 3, true)
		_:
			draw_set_transform(Vector2.ZERO)
			button_text(caption, p, r, false, DEEP)
	draw_set_transform(Vector2.ZERO)

# Fit the complete action. Use the same template for prompts, menus and special modes.
func fit_caption(value: String, r: float, big: bool) -> Dictionary:
	var font: Font = pen if big else plain
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var max_px = mini(28 if big else 20, int(r * 0.42))
	var words = value.replace(" €", "\u00a0€").replace(" P.C.", "\u00a0P.C.").replace(" a ", " a\u00a0").split(" ", false)
	var lines: Array[String] = []
	for px in range(max_px, 10, -1):
		lines.clear()
		var line = ""
		var widest = 0.0
		for word in words:
			var trial = word if line.is_empty() else line + " " + word
			if not line.is_empty() and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > r * 1.72:
				lines.append(line)
				line = word
			else:
				line = trial
		lines.append(line)
		for row in lines:
			widest = maxf(widest, font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
		var dy = ceilf(px * 1.21)
		var height = dy * lines.size() + (9 if big else 0)
		if widest <= r * 1.72 and Vector2(widest * 0.5, height * 0.5).length() < r * 0.94:
			return {"lines": lines, "font": font, "px": px, "dy": dy, "width": widest}
	# A long single word or a script without spaces.
	var para = TextParagraph.new()
	para.width = r * 1.5
	para.alignment = HORIZONTAL_ALIGNMENT_CENTER
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	for px in range(max_px, 9, -1):
		para.clear()
		para.add_string(value, font, px)
		if para.get_size().y <= r * 1.12:
			break
	return {"para": para, "width": para.width}

func button_text(value: String, p: Vector2, r: float, big: bool, col: Color) -> void:
	# Moving the stick repaints the whole overlay. Shape each caption just once.
	var key := "%s|%s|%s|%s" % [Loc.code(), r, big, value]
	if not _captions.has(key):
		if _captions.size() >= 96:
			_captions.clear()
		_captions[key] = fit_caption(value, r, big)
	var style: Dictionary = _captions[key]
	var middle = p - Vector2(0, 5 if big else 0)
	var height: float
	if style.has("para"):
		var para: TextParagraph = style.para
		height = para.get_size().y
		var scale_down := minf(1.0, r * 1.12 / maxf(height, 1.0))
		draw_set_transform(middle, 0, Vector2.ONE * scale_down)
		para.draw(self, -Vector2(para.width, height) / 2, col)
		draw_set_transform(Vector2.ZERO)
		height *= scale_down
	else:
		var font: Font = style.font
		height = style.dy * style.lines.size()
		var y = middle.y - height / 2 + (style.dy + font.get_ascent(style.px) - font.get_descent(style.px)) * 0.5
		for row in style.lines:
			draw_string(font, Vector2(roundf(p.x - r), roundf(y)), row, HORIZONTAL_ALIGNMENT_CENTER, 2 * r, style.px, col)
			y += style.dy
	if big:
		underline(Vector2(p.x, middle.y + height * 0.5 + 3), minf(style.width + 5, r * 1.56))

func button(action: String, caption: String, p: Vector2, r: float, big: bool, small: bool, held := false, locked := false) -> void:
	if small:
		shortcut("close" if action in ["map","cam_mode"] and caption == Loc.t("tch_close") else action, p, r, caption, held)
	elif big and action == "unavailable":
		disc(p, r, Color("eee9dc"), Color("918878"))
		button_text(caption, p, r, true, Color("746e63"))
	elif big:
		var face := Color("f7e1a6") if held else Color(CREAM, 0.95)
		disc(p, r, Color("d8edc1") if locked else face, DEEP)
		button_text(caption, p + Vector2(0, 8 if locked else 0), r, true, BLUE)
	elif locked:
		disc(p, r, Color("d8edc1"), DEEP)
		button_text(caption, p, r, false, DEEP)
	else:
		disc(p, r, Color(DEEP, 0.95 if held else 0.77), Color(CREAM, 0.88))
		button_text(caption, p, r, false, CREAM)
