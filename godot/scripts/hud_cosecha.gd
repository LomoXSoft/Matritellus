extends Control
## Harvest score in tenths of a kilo. Only the displayed number interpolates.
## The activity supplies the remaining time and owns the round.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const INK = Color("29241e")
const PAPER = F.CREAM
const HIGH = 76
const GAIN_SPACE = 68  # Leave room for the handwritten gain even between pickups.
const DURATION = 1.15
const ROLL = 0.38
const GROUP = 0.48

enum Crop { OLIVE, GRAPE }
var crop := Crop.OLIVE
var clock := ""
var _seconds := -2
var urgent := false
var total := 0
var _start := 0.0
var _elapsed := DURATION
var _gain := 0
var _grouped := false
var base := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)

func configure(kind: Crop, tenths := 0, seconds := -1) -> void:
	crop = kind
	total = maxi(tenths, 0)
	_start = total
	_elapsed = DURATION
	_gain = 0
	_grouped = false
	set_process(false)
	set_clock(seconds)
	queue_redraw()

func set_clock(seconds: int) -> void:
	seconds = maxi(-1, seconds)
	if _seconds == seconds:
		return
	_seconds = seconds
	clock = "%d:%02d" % [seconds / 60, seconds % 60] if seconds >= 0 else ""
	urgent = seconds >= 0 and seconds < 20
	base = 158 if seconds >= 0 else 0
	custom_minimum_size = Vector2(base + 220, HIGH + GAIN_SPACE)
	queue_redraw()

func shown() -> float:
	var t := minf(1.0, _elapsed / ROLL)
	return lerpf(_start, float(total), 1.0 - pow(1.0 - t, 3.0))

func collect(tenths: int) -> void:
	if tenths <= 0:
		return
	_start = shown()
	_grouped = _elapsed < GROUP
	_gain = (_gain if _grouped else 0) + tenths
	total += tenths
	_elapsed = 0.0
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	_elapsed = minf(_elapsed + delta, DURATION)
	queue_redraw()
	if _elapsed >= DURATION:
		set_process(false)

func kilos(n: int) -> String:
	return "%d,%d" % [n / 10, n % 10]

func _draw() -> void:
	S.strip(self, Vector2(size.x, HIGH), clock != "")
	if clock != "":
		S.watch(self, _seconds, clock, urgent)
	var t := _elapsed
	var bump := sin(minf(t / 0.32, 1.0) * PI)
	var accent := Color("506721") if crop == Crop.OLIVE else Color("754587")
	draw_set_transform(Vector2(base + 40, 39 - 5 * bump), -0.15 * bump, Vector2.ONE * (1 + 0.07 * bump))
	if crop == Crop.OLIVE:
		_olives()
	else:
		_grapes()
	var label := kilos(roundi(shown()))
	var f := ThemeDB.fallback_font
	var px := 40
	while px > 16 and f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 108:
		px -= 1
	draw_set_transform(Vector2(base + 124, 37), 0, Vector2.ONE * (1 + 0.05 * bump))
	S.centered(self, f, label, Vector2.ZERO, px, INK.lerp(accent, bump))
	draw_set_transform(Vector2.ZERO)
	S.centered(self, f, "kg", Vector2(base + 195, 42), 24, INK)
	if t < DURATION:
		var enter := 1.0 if _grouped else 1.0 - pow(1.0 - minf(1.0, t / 0.18), 3)
		var fade := smoothstep(0.78, DURATION, t)
		var alpha := enter * (1.0 - fade)
		var gain := "+" + kilos(_gain) + " kg"
		var w := S.paint_font().get_string_size(gain, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 32
		draw_set_transform(Vector2(base + 143, 107 + 11 * (1 - enter) - 10 * fade), -0.035, Vector2.ONE * (0.89 + 0.11 * enter + 0.04 * bump))
		S.box(self, Rect2(-w / 2, -19, w, 44), Color(0.2, 0.12, 0.08, 0.25 * alpha * alpha), 6)
		S.box(self, Rect2(-w / 2, -22, w, 44), Color(PAPER, alpha), 6)
		S.centered(self, S.paint_font(), gain, Vector2(0, -1), 27, Color(accent, alpha))
		draw_set_transform(Vector2.ZERO)

func _line(points: Array, color: String, width: float) -> void:
	draw_polyline(PackedVector2Array(points), Color(color), width, true)

func _leaf(p: Vector2, q: Vector2, col: String, width: float) -> void:
	var d := q - p
	var a := d.orthogonal().normalized() * width
	var points := PackedVector2Array([p, p + d * 0.34 + a, p + d * 0.66 + a * 0.78, q, p + d * 0.6 - a * 0.7, p + d * 0.25 - a * 0.8])
	draw_colored_polygon(points, Color(col))
	_line([p, p + d * 0.85], "a8b86a", 1.3)

func _olives() -> void:
	_line([Vector2(-13, -1), Vector2(-4, -10), Vector2(20, -22)], "755332", 3)
	_line([Vector2(12, 9), Vector2(5, -15)], "70552c", 2)
	_leaf(Vector2(1, -12), Vector2(-16, -28), "4c702c", 5)
	_leaf(Vector2(-4, -10), Vector2(-30, -10), "728438", 6)
	_leaf(Vector2(6, -14), Vector2(29, 0), "48622c", 6)
	for i in 2:
		var p := Vector2(-11, 7) if i == 0 else Vector2(10, 12)
		var d := Vector2(-0.4, 1) if i == 0 else Vector2(0.32, 1)
		var dark := Color("47501f" if i == 0 else "322639")
		var light := Color("99ab3a" if i == 0 else "66506b")
		draw_line(p - d * 4, p + d * 4, dark, 21, true)
		draw_circle(p - d * 4, 10.5, dark, true, -1, true)
		draw_circle(p + d * 4, 10.5, dark, true, -1, true)
		draw_line(p - d * 5, p + d * 3, light, 17, true)
		draw_circle(p - d * 5, 8.5, light, true, -1, true)
		draw_circle(p + d * 3, 8.5, light, true, -1, true)
		_line([p - d * 8 + Vector2(-4, 0), p - d * 3 + Vector2(-5, 0)], "e5dfac", 2.5)

func _grapes() -> void:
	_line([Vector2(-4, -6), Vector2(2, -20), Vector2(10, -27)], "735135", 3)
	var leaf := PackedVector2Array([Vector2(2, -16), Vector2(12, -22), Vector2(13, -18), Vector2(24, -20), Vector2(22, -12), Vector2(29, -9), Vector2(22, -4), Vector2(24, 1), Vector2(10, -2)])
	draw_colored_polygon(leaf, Color("587b32"))
	_line([Vector2(2, -16), Vector2(20, -8)], "b3bc6c", 1.6)
	_line([Vector2(1, -18), Vector2(-7, -23), Vector2(-15, -22), Vector2(-18, -18), Vector2(-15, -15), Vector2(-12, -17)], "567432", 2)
	for v in [[-2, 21, 0], [-9, 11, 1], [5, 11, 0], [-16, 1, 0], [-2, 1, 2], [12, 1, 1], [-10, -9, 1], [4, -9, 2]]:
		var p := Vector2(v[0], v[1])
		draw_circle(p, 8.5, Color("422854"), true, -1, true)
		draw_circle(p + Vector2(0, -1), 6.6, Color(["694086", "89509d", "a160ad"][v[2]]), true, -1, true)
		draw_circle(p + Vector2(-2, -3), 1.9, Color("dfb8d7"), true, -1, true)
