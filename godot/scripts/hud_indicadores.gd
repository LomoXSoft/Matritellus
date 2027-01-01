extends Control
## The timer and the two gauges can appear separately or side by side.
## Keep their redraws independent so a moving bar doesn't redraw the clock.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const INK := Color("29241e")
const BLUE := Color("354f92")
const RED := Color("b5422a")
const PAPER := F.CREAM
const GOLD := Color("d79d21")
const ORANGE := Color("dc7627")
const HIGH := 76

class Strip extends HBoxContainer:
	func _init() -> void:
		add_theme_constant_override("separation", 0)

	func _draw() -> void:
		if size.x > 0:
			S.strip(self, size, get_child(0).visible and size.x > 158)

enum Kind { CLOCK, OIL, SAFFRON, EYES, CHICKEN, COFFIN }
var mode := Kind.CLOCK
var amount := 0.0
var goal := 0
var caption := ""
var mark := BLUE
var clock := ""
var urgent := false
var _seconds := -1

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func countdown(seconds: int, warn: bool, kind := Kind.CLOCK, value := 0, total := 0) -> void:
	show()
	if _seconds == seconds and urgent == warn and mode == kind and amount == value and goal == total:
		return
	_seconds = seconds
	clock = "%d:%02d" % [seconds / 60, seconds % 60]
	urgent = warn
	mode = kind
	amount = value
	goal = total
	var extra := 181 if kind == Kind.OIL else (160 if kind == Kind.SAFFRON else 0)
	custom_minimum_size = Vector2(158 + extra, HIGH)
	queue_redraw()

func gauge(kind: Kind, text: String, level: float, color: Color) -> void:
	show()
	var value := clampf(level, 0.0, 1.0)
	if mode == kind and amount == value and caption == text and mark == color:
		return
	if caption != text or mode != kind:
		caption = text
		var width := S.paint_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
		custom_minimum_size = Vector2(maxi(258, 104 + ceili(width)), HIGH)
	mode = kind
	amount = value
	mark = color
	queue_redraw()

func _draw() -> void:
	match mode:
		Kind.CLOCK, Kind.OIL, Kind.SAFFRON:
			S.watch(self, _seconds, clock, urgent)
			if mode == Kind.OIL:
				for i in 6:
					_bottle(Vector2(183 + i * 26, 39), i < amount)
			elif mode == Kind.SAFFRON:
				_flower(Vector2(191, 40))
				S.centered(self, ThemeDB.fallback_font, "%d/%d" % [int(amount), goal], Vector2(263, 37), 29, INK)
		Kind.EYES:
			_eyes(Vector2(39, 40))
			_bar()
		Kind.COFFIN:
			var lid := PackedVector2Array([Vector2(29,15),Vector2(47,15),Vector2(55,29),
				Vector2(48,64),Vector2(28,64),Vector2(21,29),Vector2(29,15)])
			draw_colored_polygon(lid,Color("55263e"))
			draw_polyline(lid,INK,2.4,true)
			box(Rect2(36,24,4,27),Color("ffdb88"),1)
			box(Rect2(29,32,18,4),Color("ffdb88"),1)
			_bar()
		Kind.CHICKEN:
			_food(Vector2(38, 40))
			_bar()

func box(rect: Rect2, fill: Color, r := 4, rim := Color.TRANSPARENT, b := 0) -> void:
	S.box(self, rect, fill, r, rim, b)

func path(pts: Array, col: Color, width: float) -> void:
	draw_polyline(PackedVector2Array(pts), col, width, true)

func _bottle(p: Vector2, on: bool) -> void:
	draw_set_transform(p)
	var edge = Color("4a5927")
	if not on:
		var outer = Color("c4b397")
		var top = [Vector2(-9, 0), Vector2(-9, -7), Vector2(-4, -12), Vector2(-4, -20), Vector2(4, -20), Vector2(4, -12), Vector2(9, -7), Vector2(9, -3)]
		var bottom = [Vector2(-9, 6), Vector2(-9, 17), Vector2(-6, 21), Vector2(6, 21), Vector2(9, 17), Vector2(9, 3)]
		draw_colored_polygon(PackedVector2Array(top+[Vector2(5, -5), Vector2(-2, 0), Vector2(-5, -3)]), Color("f7efdf"))
		draw_colored_polygon(PackedVector2Array(bottom+[Vector2(5, 1), Vector2(-2, 6), Vector2(-5, 3)]), Color("f7efdf"))
		path(top, outer, 1.8)
		path(bottom, outer, 1.8)
		box(Rect2(-5, -24, 10, 5), outer, 1)
		path([Vector2(-9, 0), Vector2(-5, -3), Vector2(-2, 0), Vector2(5, -5), Vector2(9, -3)], RED, 1.7)
		path([Vector2(-9, 6), Vector2(-5, 3), Vector2(-2, 6), Vector2(5, 1), Vector2(9, 3)], RED, 1.7)
		draw_set_transform(Vector2.ZERO)
		return
	box(Rect2(-4, -21, 8, 14), edge, 2)
	box(Rect2(-5, -24, 10, 6), edge, 1)
	box(Rect2(-4, -23, 8, 2), Color("8b9b48"), 1)
	box(Rect2(-9, -12, 18, 33), Color("d9b636"), 5, edge, 2)
	box(Rect2(-7, -3, 14, 16), Color("fff4d4"), 1)
	draw_line(Vector2(-3, 10), Vector2(3, 0), Color("77662a"), 1.1, true)
	draw_circle(Vector2(-1, 5), 2.6, Color("748533"), true, -1, true)
	draw_circle(Vector2(2, 7), 2.3, Color("485424"), true, -1, true)
	draw_line(Vector2(-5, -8), Vector2(-5, -5), Color("ffffd2"), 1.7, true)
	draw_set_transform(Vector2.ZERO)

func _bar() -> void:
	var a = 77
	var length = size.x - a - 18
	S.centered(self, S.paint_font(), caption, Vector2(a + length / 2, 23), 23, BLUE if mode == Kind.EYES and amount < 0.72 else mark)
	var y = 47
	box(Rect2(a, y, length, 12), Color("e5dac4"), 6)
	var fill = length * clampf(amount, 0, 1)
	if fill > 1:
		box(Rect2(a, y, fill, 12), mark, mini(6, int(fill * 0.5)))
	for part in ([0.4, 0.72] if mode == Kind.EYES else [1.0 / 3, 2.0 / 3]):
		draw_line(Vector2(a + length * part, y), Vector2(a + length * part, y + 12), PAPER, 2, true)

func _eyes(p: Vector2) -> void:
	var alert = clampf(amount, 0, 1)
	for side in [-1, 1]:
		var c = p + Vector2(side * 11, 2)
		draw_circle(c, 10.6, INK, true, -1, true)
		draw_circle(c, 8.5, Color.WHITE, true, -1, true)
		draw_circle(c + Vector2(-3 + alert * 3, -0.5), 4.6, INK, true, -1, true)
		draw_circle(c + Vector2(-4 + alert * 3, -2), 1.45, Color.WHITE, true, -1, true)
		var dy = lerpf(-2.3, 5.6, alert)
		path([c + Vector2(-side * 9, -14 + dy), c + Vector2(side * 9, -14 - dy)], RED if alert >= 0.72 else INK, 3.8)

func _food(p: Vector2) -> void:
	var edge = Color("693722")
	draw_set_transform(p + Vector2(0, 6), -0.64)
	for side in [-1, 1]:
		draw_line(Vector2(8, 0), Vector2(20, 0), edge, 9, true)
		draw_circle(Vector2(21, side * 3), 5, edge, true, -1, true)
	for side in [-1, 1]:
		draw_line(Vector2(8, 0), Vector2(20, 0), PAPER, 5, true)
		draw_circle(Vector2(21, side * 3), 3, PAPER, true, -1, true)
	box(Rect2(-14, -10, 28, 20), Color("c36428"), 8, edge, 2)
	draw_circle(Vector2(-10, 0), 14, edge, true, -1, true)
	draw_circle(Vector2(-10, 0), 11.8, Color("ce702e"), true, -1, true)
	draw_arc(Vector2(-10, 0), 8.2, 3.3, 4.9, 14, Color("ffd174"), 2.8, true)
	draw_set_transform(Vector2.ZERO)
	var count = 3 if amount > 2.0 / 3 else (1 if amount > 1.0 / 3 else 0)
	for j in count:
		var pt = p + Vector2(-8 + (j - (count - 1) / 2.0) * 9, -13)
		path([pt, pt + Vector2(-2, -4), pt + Vector2(1, -9), pt + Vector2(0, -13)], mark, 2.0)

func _flower(p: Vector2) -> void:
	for angle in [-0.94, 0.94, -0.5, 0.5, 0.0]:
		draw_set_transform(p + Vector2(0, 10), angle, Vector2.ONE * 1.25)
		draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(-5, -6), Vector2(-6, -16), Vector2(0, -25), Vector2(6, -16), Vector2(5, -6)]), Color("9163a7") if abs(angle) > 0.6 else Color("ad86c1"))
		draw_line(Vector2(0, 0), Vector2(0, -17), Color("7e558f"), 1.4, true)
	draw_set_transform(p, 0, Vector2.ONE * 1.25)
	for x in [-5, 0, 5]:
		draw_line(Vector2(0, 7), Vector2(x, -7), RED, 2.1, true)
		draw_circle(Vector2(x, -7), 1.9, Color("e4a436"))
	path([Vector2(-15, 8), Vector2(0, 13), Vector2(13, 7)], Color("627c42"), 3)
	draw_set_transform(Vector2.ZERO)
