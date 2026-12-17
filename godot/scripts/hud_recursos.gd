extends Control
## Fixed resource strip. The final amounts belong to the game and pause menu.
## Each column animates independently, even when two rewards arrive in one frame.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const BAR := Vector2(432, 56)
const SLOT := [126, 96, 98, 112]
const ICON_SPACE := [0, 40, 34, 34]
const INK := Color("2a241d")
const RED := Color("ad3322")
const GREEN := Color("20623a")
const BLUE := Color("334f89")
const FONT := 24
const END := 1.85
const CHANGE_SPACE := 54.0

enum { MONEY, SAFFRON, POINTS, WALLS }
var totals: Array[int] = []
var _walls := 0
var _widths: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _start: Array[int] = [0, 0, 0, 0]
var _changes: Array[int] = [0, 0, 0, 0]
var _age: Array[float] = [END, END, END, END]
var _sizes: Array[int] = [FONT, FONT, FONT, FONT]

func _init() -> void:
	custom_minimum_size = BAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

func clear() -> void:
	totals.clear()
	_changes.fill(0)
	_age.fill(END)
	set_process(false)
	queue_redraw()

static func number(n: int) -> String:
	var raw := str(absi(n))
	var result := ""
	while raw.length() > 3:
		result = "." + raw.right(3) + result
		raw = raw.left(-3)
	return ("−" if n < 0 else "") + raw + result

func _label(i: int, n: int) -> String:
	match i:
		MONEY: return number(n) + " €"
		WALLS: return number(n) + "/" + number(_walls)
	return number(n)

func value_text(i: int) -> String:
	if totals.is_empty() or (i != MONEY and totals[i] < 0):
		return ""
	return _label(i, totals[i])

func change_text(i: int) -> String:
	var by := _changes[i]
	if by == 0:
		return ""
	return ("+" if by > 0 else "−") + number(absi(by)) + (" €" if i == MONEY else "")

func _shown(i: int) -> int:
	if _age[i] >= 0.47:
		return totals[i]
	var remaining := pow(1.0 - clampf((_age[i] - 0.09) / 0.38, 0, 1), 3)
	return totals[i] - roundi((totals[i] - _start[i]) * remaining)

func _measure(text: String, font: Font, px: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

## Negative values other than money mean that the resource isn't available yet.
func update_counts(next: Array[int], walls: int) -> bool:
	if next == totals and walls == _walls:
		return false
	var moved := false
	var count := 1
	for i in range(1, 4):
		if next[i] >= 0:
			count += 1
	for i in 4:
		if i != MONEY and next[i] < 0:
			_widths[i] = 0.0
			_changes[i] = 0
			_age[i] = END
			continue
		_widths[i] = SLOT[i] if count == 4 else BAR.x / count
		if totals.is_empty():
			_start[i] = next[i]
			continue
		var previous := totals[i] if i == MONEY else maxi(0, totals[i])
		var by := next[i] - previous
		if by == 0:
			continue
		_start[i] = _shown(i) if i == MONEY or totals[i] >= 0 else 0
		# Group quick pickups, but a purchase after a reward is a new transaction.
		if _age[i] < 0.48 and signi(by) == signi(_changes[i]):
			by += _changes[i]
		_changes[i] = by
		_age[i] = 0.0
		moved = true
	totals = next
	_walls = walls
	for i in 4:
		if _widths[i] <= 0:
			continue
		var px := FONT
		var f := ThemeDB.fallback_font
		var before := _label(i, _start[i] if _age[i] < 0.47 else totals[i])
		var after := value_text(i)
		while px > 14 and maxf(_measure(before, f, px), _measure(after, f, px)) + ICON_SPACE[i] > _widths[i] - 14:
			px -= 1
		_sizes[i] = px
	if moved:
		set_process(true)
	queue_redraw()
	return moved

func _process(dt: float) -> void:
	var running := false
	for i in 4:
		if _changes[i] == 0:
			continue
		_age[i] += dt
		if _age[i] >= END:
			_changes[i] = 0
		else:
			running = true
	set_process(running)
	queue_redraw()

func total_color(i: int) -> Color:
	var t := _age[i]
	var tint := smoothstep(0.09, 0.21, t) * (1.0 - smoothstep(0.74, 1.10, t))
	return INK.lerp(GREEN if _changes[i] > 0 else RED, tint)

func _draw() -> void:
	if totals.is_empty():
		return
	S.strip(self, BAR)
	var x := 0.0
	var f := ThemeDB.fallback_font
	for i in 4:
		if _widths[i] <= 0:
			continue
		if x > 0:
			draw_line(Vector2(x, 12), Vector2(x, BAR.y - 12), Color("dac9ad"), 1.4, true)
		var centre := roundf(x + _widths[i] * 0.5)
		var main := _label(i, _shown(i))
		var px := _sizes[i]
		var w := _measure(main, f, px)
		var anchor := Transform2D(0.0, Vector2(centre, 27))
		if i == SAFFRON:
			_flower(anchor, Vector2(-w * 0.5 - 1, 2))
		elif i == WALLS:
			_spray(anchor, Vector2(-w * 0.5 + 1, 0))
		var origin := Vector2(-17, 0) if i == POINTS else Vector2(ICON_SPACE[i] * 0.5, 0)
		var pulse := sin(PI * clampf((_age[i] - 0.1) / 0.40, 0, 1))
		var zoom := 1.0 + 0.08 * pulse
		var fit := minf(zoom, (_widths[i] - ICON_SPACE[i] - 6) / maxf(1, w))
		draw_set_transform(anchor * origin, 0, Vector2(fit, zoom))
		S.centered(self, f, main, Vector2.ZERO, px, total_color(i))
		if i == POINTS:
			draw_set_transform_matrix(anchor)
			S.centered(self, f, "PC", Vector2(w * 0.5 + 2, 1), 19, BLUE)
		draw_set_transform(Vector2.ZERO)
		if _changes[i] != 0:
			_draw_change(i, centre)
		x += _widths[i]

func _draw_change(i: int, centre: float) -> void:
	var enter := smoothstep(0.15, 0.31, _age[i])
	var alpha := enter * (1.0 - smoothstep(1.54, END, _age[i]))
	if alpha < 0.001:
		return
	var change := change_text(i)
	var pen := S.paint_font()
	var pt := 27
	while pt > 15 and _measure(change, pen, pt) > _widths[i] - 14:
		pt -= 1
	var y := BAR.y + 27 + 6 * (1 - enter) - 5 * smoothstep(1.54, END, _age[i])
	var pos := Vector2(centre - _measure(change, pen, pt) * 0.5, y + (pen.get_ascent(pt) - pen.get_descent(pt)) * 0.5).round()
	draw_string_outline(pen, pos + Vector2(0, 2), change, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, 7, Color("2a201b", 0.45 * alpha))
	draw_string_outline(pen, pos, change, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, 6, Color(F.CREAM, alpha))
	draw_string(pen, pos, change, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, Color(GREEN if _changes[i] > 0 else RED, alpha))

func _flower(anchor: Transform2D, p: Vector2) -> void:
	for angle in [-0.94, 0.94, -0.5, 0.5, 0.0]:
		draw_set_transform_matrix(anchor * Transform2D(angle, p + Vector2(0, 7)))
		draw_colored_polygon(PackedVector2Array([Vector2(0, 1), Vector2(-4, -5), Vector2(-5, -13), Vector2(0, -21), Vector2(5, -13), Vector2(4, -5)]), Color("8757a0") if abs(angle) > 0.6 else Color("ad86c1"))
		draw_line(Vector2(0, 0), Vector2(0, -15), Color("774889"), 1.3, true)
	draw_set_transform_matrix(anchor.translated_local(p))
	for x in [-4, 0, 4]:
		draw_line(Vector2(0, 6), Vector2(x, -6), Color("b5422a"), 1.9, true)
		draw_circle(Vector2(x, -6), 1.6, Color("e59923"), true, -1, true)
	draw_polyline(PackedVector2Array([Vector2(-12, 7), Vector2(0, 11), Vector2(12, 6)]), Color("61733c"), 2.5, true)

func _spray(anchor: Transform2D, p: Vector2) -> void:
	draw_set_transform_matrix(anchor.translated_local(p))
	S.box(self, Rect2(-3, -14, 7, 5), INK, 1)
	S.box(self, Rect2(-6, -10, 12, 6), Color("c5cbcd"), 2, INK, 1)
	S.box(self, Rect2(-8, -7, 16, 21), Color("c44a30"), 2, Color("693722"), 1)
	draw_rect(Rect2(-7, 1, 14, 5), F.CREAM)
	for dot in [Vector2(-8, -12), Vector2(-13, -15), Vector2(-13, -10)]:
		draw_circle(dot, 1.4, RED, true, -1, true)
