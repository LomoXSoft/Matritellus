extends Control
## The HUD owns the standby timer and fade. This card only draws when its layout
## or bindings change. Each column groups related actions and can omit a row.
const Foot = preload("res://scripts/hud_pie.gd")
const S = Foot.Surface
const PAPER = Foot.CREAM
const INK := Color("2d271f")
const BLUE = Foot.Menu.ANIL
const BADGE := 128.0

var columns: Array = []
var title := ""
var on_foot := false
var _pad := false
var _plain: Font

func configure(foot: bool, turbo: bool, autopilot: bool) -> void:
	on_foot = foot
	_pad = Controls.pad
	_plain = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
	title = Loc.t("foot_ctrl_title" if foot else "car_ctrl_title")
	custom_minimum_size = Vector2(784 if _pad else 844, BADGE)
	if foot:
		columns = [
			[_entry("foot_ctrl_walk", ["left"] if _pad else ["forward", "left", "back", "right"]),
				_entry("foot_ctrl_run", ["run"]), _entry("foot_ctrl_jump", ["handbrake"])],
			[_entry("foot_ctrl_use", ["interact"]), _entry("foot_ctrl_punch", ["punch"]), _entry("foot_ctrl_bag", ["inventory"])],
			[_entry("car_ctrl_cam", ["cam_mode"]), _entry("foot_ctrl_map", ["map"]), _entry("foot_ctrl_pause", ["pause"])]
		]
	else:
		var vehicle := [_entry("car_ctrl_handbrake", ["handbrake"])]
		if turbo or autopilot:
			vehicle.append(_entry("car_ctrl_turbo" if turbo else "car_ctrl_auto", ["run"]))
		vehicle.append(_entry("car_ctrl_exit", ["interact"]))
		columns = [
			[_entry("car_ctrl_accel", ["accel" if _pad else "forward"]), _entry("car_ctrl_brake", ["brake" if _pad else "back"]),
				_entry("car_ctrl_steer", ["left"] if _pad else ["left", "right"])],
			vehicle,
			[_entry("car_ctrl_cam", ["cam_mode"]), _entry("car_ctrl_radio", ["radio"]), _entry("car_ctrl_horn", ["horn"])]
		]
	queue_redraw()

func _entry(key: String, actions: Array) -> Dictionary:
	var buttons := []
	var width := 0.0
	for action in actions:
		var path := Controls.icon(action)
		var texture: Texture2D = load(path) if path != "" else null
		var text := Controls.glyph(action)
		var h := 25.0 if actions.size() > 1 else 28.0
		var w := h * texture.get_width() / texture.get_height() if texture != null else maxf(24, _plain.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 12)
		buttons.append({"texture": texture, "text": text, "size": Vector2(w, h)})
		width += w + 3
	return {"label": Loc.t(key), "buttons": buttons, "width": width}

func _fitted(font: Font, value: String, px: int, width: float) -> int:
	var measured := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	return px if measured <= width else maxi(10, floori(px * width / measured))

func _row(entry: Dictionary, start: Vector2, width: float) -> void:
	# Leave room for long translated labels, even if a rebound key has no icon.
	var label: String = entry.label
	var reserve := minf(width * 0.60, _plain.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x)
	var scale_px := minf(1.0, (width - reserve - 8) / entry.width)
	var x := start.x
	for button in entry.buttons:
		var extent: Vector2 = button.size * scale_px
		var r := Rect2(Vector2(x, start.y - extent.y / 2), extent)
		if button.texture != null:
			draw_texture_rect(button.texture, r, false)
		else:
			S.box(self, r, Color("f6ead3"), 4, INK, 1)
			S.centered(self, _plain, button.text, r.get_center(), _fitted(_plain, button.text, 15, extent.x - 4), INK)
		x += extent.x + 3 * scale_px
	if _pad:
		x = maxf(x, start.x + 37)
	x += 8
	var px := _fitted(_plain, label, 19, start.x + width - x)
	var baseline := start.y + (_plain.get_ascent(px) - _plain.get_descent(px)) * 0.5
	draw_string(_plain, Vector2(x, baseline).round(), label, HORIZONTAL_ALIGNMENT_LEFT, -1, px, INK)

func _badge(p: Vector2) -> void:
	if not on_foot:
		draw_arc(p, 20, 0, TAU, 56, PAPER, 3.8, true)
		draw_arc(p, 6, 0, TAU, 32, PAPER, 2.7, true)
		for a in [PI * 0.5, PI * 1.08, -PI * 0.08]:
			var spoke := Vector2.from_angle(a)
			draw_line(p + spoke * 6, p + spoke * 20, PAPER, 4, true)
		return
	for i in 2:
		var side := 1 if i == 0 else -1
		var rot := Transform2D(-0.26 * side, p + Vector2(-10, 6) * side)
		var sole := PackedVector2Array([Vector2(-6, 2), Vector2(-8, -5), Vector2(-8, -11), Vector2(-5, -15),
			Vector2(0, -17), Vector2(5, -16), Vector2(8, -12), Vector2(8, -7), Vector2(5, 2)])
		rot.x *= side
		draw_colored_polygon(rot * sole, PAPER)
		sole.append(sole[0])
		draw_polyline(rot * sole, PAPER, 1.3, true)
		draw_circle(rot * Vector2(0, 10), 5.9, PAPER, true, -1, true)

func _draw() -> void:
	if columns.is_empty():
		return
	S.box(self, Rect2(Vector2(1, 6), size), Foot.SHADE, 10)
	S.box(self, Rect2(Vector2(0, 3), size), Color("dac8a6"), 10)
	S.box(self, Rect2(Vector2.ZERO, size), PAPER, 10)
	var band := StyleBoxFlat.new()
	band.bg_color = BLUE
	band.corner_radius_top_left = 10
	band.corner_radius_bottom_left = 10
	draw_style_box(band, Rect2(0, 0, BADGE, size.y))
	_badge(Vector2(64, 45))
	var pen := S.paint_font()
	S.centered(self, pen, title, Vector2(64, 94), _fitted(pen, title, 26, BADGE - 14), PAPER)
	var w := (size.x - BADGE) / columns.size()
	for i in columns.size():
		var x := BADGE + i * w
		if i > 0:
			draw_line(Vector2(x, 16), Vector2(x, size.y - 16), Color("dbcbaa"), 1.4)
		var rows: Array = columns[i]
		var y := (size.y - 37 * (rows.size() - 1)) * 0.5
		for row in rows:
			_row(row, Vector2(x + 21, y), w - 33)
			y += 37
