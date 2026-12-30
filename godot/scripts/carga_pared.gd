extends Control
## Painted loading screens. Lay out on the same sheet at every aspect ratio,
## extending the skirting and eaves right to the edges of a wide phone.
const Menu = preload("res://scripts/menu.gd")
const INK := Menu.INK
const BLUE := Menu.ANIL
const RED := Menu.ALMAGRE
const MUTED := Menu.MUTED
const PAPER := Color("fffaf0")
const SHEET := Vector2(1400, 720)
const TILES := [Color("c8623a"), Color("d27445"), Color("b9552f"), Color("cf6a3c")]
var sheet: Control
var heading: Label
var stroke: Control
var progress := 1.0
var top_crack := true
var _portrait: Texture2D                 # keep the texture alive after the draw callback

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet = panel(self, Rect2(Vector2.ZERO, SHEET))
	sheet.visibility_changed.connect(queue_redraw)
	heading = label(sheet, Rect2(95, 31, 1210, 80), "", 54)
	stroke = panel(sheet, Rect2(0, 112, 1400, 10))
	stroke.draw.connect(_underline)
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	var k := minf(size.x / SHEET.x, size.y / SHEET.y)
	sheet.scale = Vector2.ONE * k
	sheet.position = (size - SHEET * k) * 0.5
	queue_redraw()

func panel(parent: Control, rect: Rect2) -> Control:
	var c := Control.new()
	c.position = rect.position
	c.size = rect.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c

func label(parent: Control, rect: Rect2, text: String, px: int, colour := INK, left := false, wrap := false) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = rect.position
	l.size = rect.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", Menu.dense_font() if wrap else Menu.paint_font())
	l.add_theme_color_override("font_color", colour)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	fit(l, text, px)
	return l

## Keep the design rectangle even after a longer translation or a different save.
func fit(l: Label, text: String, px: int) -> void:
	if not l.has_meta("box"):
		l.set_meta("box", l.size)
	var box: Vector2 = l.get_meta("box")
	var font := l.get_theme_font("font")
	var width := -1.0 if l.autowrap_mode == TextServer.AUTOWRAP_OFF else box.x
	while px > 14:
		var extent := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, px)
		if extent.x <= box.x and extent.y <= box.y:
			break
		px -= 1
	l.add_theme_font_size_override("font_size", px)
	l.text = text
	l.size = box
	# Label also accounts for fallback glyph metrics and line separation.
	while px > 14 and l.get_minimum_size().y > box.y:
		px -= 1
		l.add_theme_font_size_override("font_size", px)
		l.size = box

func title(text: String) -> void:
	fit(heading, text, 54)
	stroke.queue_redraw()

func set_progress(value: float) -> void:
	progress = clampf(value / 100.0, 0.0, 1.0)
	stroke.queue_redraw()

func _underline() -> void:
	var w := heading.get_theme_font("font").get_string_size(heading.text, HORIZONTAL_ALIGNMENT_LEFT, -1, heading.get_theme_font_size("font_size")).x + 16
	var x := 700.0 - w * 0.5
	if progress < 1:
		stroke.draw_line(Vector2(x, 6), Vector2(x + w, 3), Color(RED, 0.16), 5, true)
	brush(stroke, x, 0, w * maxf(0.04, progress))

func brush(c: Control, x: float, y: float, width: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 4), Vector2(x + width, y),
		Vector2(x + width - 7, y + 6), Vector2(x + 9, y + 9)]), RED)

## Static passport photos from the game's character gallery. No 3D viewport during boot.
func photo(c: Control, who: String, w: float, caption := "") -> void:
	_portrait = load("res://assets/menu/vecinos/" + who + ".png")
	var h := (w - 18) * 236 / 192
	var frame := Rect2(0, 0, w, h + (37 if caption != "" else 28))
	c.draw_rect(Rect2(Vector2(2, 4), frame.size), Color(INK, 0.18))
	c.draw_rect(frame, Color("fffdf7"))
	c.draw_rect(frame, Color(INK, 0.18), false, 1)
	c.draw_texture_rect(_portrait, Rect2(9, 9, w - 18, h), false)
	c.draw_rect(Rect2(w * 0.23, -10, w * 0.54, 25), Color("dcc591aa"))
	if caption != "":
		var f := Menu.paint_font()
		var px := 21
		while px > 12 and f.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w - 6:
			px -= 1
		c.draw_string(f, Vector2(0, h + 30), caption, HORIZONTAL_ALIGNMENT_CENTER, w, px, INK)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Menu.LIME)
	var k := sheet.scale.x
	if k <= 0.0:
		return
	draw_set_transform(Vector2.ZERO, 0, sheet.scale)
	var w := size.x / k
	var h := size.y / k
	draw_rect(Rect2(0, h - 62, w, 62), BLUE)
	draw_rect(Rect2(0, h - 62, w, 5), Color("35519a"))
	for i in range(ceili(w / 27.0)):
		var p := Vector2(13.5 + 27 * i, 7 + (i % 3))
		draw_circle(p, 14, TILES[i % 4], true, -1, true)
		draw_arc(p, 14, 0, PI, 14, Color("903b21"), 1, true)
	draw_rect(Rect2(0, 0, w, 4), Color("903b21"))
	if not sheet.visible:
		return  # The menu paints its own worn plaster around the lettering.
	for side in [0, 1]:
		var origin := Vector2(44 if side == 0 else w - 108, 136 if side == 0 else h - 204)
		for p in [Vector2.ZERO, Vector2(26, 0), Vector2(13, 12), Vector2(39, 12), Vector2(0, 24), Vector2(26, 24)]:
			draw_rect(Rect2(origin + p, Vector2(23, 10)), TILES[2] if p.y != 12 else RED)
		if side == 1 and not top_crack:
			continue
		draw_set_transform(Vector2(70 if side == 0 else w - 88, h - 309 if side == 0 else 76) * k, 0, sheet.scale)
		draw_polyline(PackedVector2Array([Vector2.ZERO, Vector2(-8, 15), Vector2(3, 34), Vector2(-1, 50), Vector2(11, 73), Vector2(5, 92)]), MUTED, 1.2, true)
		draw_line(Vector2(-1, 50), Vector2(16, 60), MUTED, 1.2, true)
		draw_set_transform(Vector2.ZERO, 0, sheet.scale)

