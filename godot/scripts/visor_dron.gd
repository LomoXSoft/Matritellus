extends "res://scripts/botones_tactiles.gd"
## Radio interference goes behind the flight instruments and the shared touch buttons.
const Surface = preload("res://scripts/hud_pie.gd").Surface
const INK := Color("2d271f")
const FAINT := Color("ddceb1")
const DIM := Color("17294cdf")
const SIGNAL := "
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform float seconds;
float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment() {
	vec2 pixel = floor(FRAGCOORD.xy);
	float frame = floor(seconds*24.0);
	float grain = hash(pixel + mod(frame, 997.0)*vec2(37.,53.)) - .5;
	float row = hash(vec2(pixel.y,frame))-.5;
	float t = fract(seconds / 3.91) * 3.91 - 2.45;
	float centre = mix(.36, .61, mod(floor(seconds/3.91), 2.0));
	float pulse = 1.0-smoothstep(.04,.185,abs(t));
	float band = (1.-smoothstep(.004,.033,abs(SCREEN_UV.y-centre-t*.55))) * pulse;
	vec2 uv = SCREEN_UV;
	uv.x += round((row*3.+1.2)*band)*SCREEN_PIXEL_SIZE.x;
	vec4 scene = texture(screen,uv);
	float noise = grain * (.052 + .245*band) + row * (.006+.067*band);
	COLOR = vec4(scene.rgb + noise,1.0);
}
"

@onready var drone = get_parent()
var _signal := ShaderMaterial.new()
var _icons := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Refresh the screen copy even if a graphics filter already sampled the viewport.
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	copy.show_behind_parent = true
	add_child(copy)
	var feed := ColorRect.new()
	feed.show_behind_parent = true
	feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feed.set_anchors_preset(Control.PRESET_FULL_RECT)
	_signal.shader = Shader.new()
	_signal.shader.code = SIGNAL
	feed.material = _signal
	add_child(feed)

func _label(value: String, p: Vector2, px: int, ink := INK, script := false) -> void:
	var font: Font = Surface.paint_font() if script else plain
	Surface.centered(self, font, value, p, px, ink)

func _card(r: Rect2) -> void:
	box(Rect2(r.position + Vector2(1, 5), r.size), SHADE, 9)
	box(Rect2(r.position + Vector2(0, 3), r.size), Color("d4c29f"), 9)
	box(r, CREAM, 9)

func _drone(p: Vector2) -> void:
	for x in [-14, 14]:
		for y in [-10, 10]:
			var q := p + Vector2(x, y)
			draw_line(p, q, CREAM, 3.8, true)
			draw_arc(q, 6, 0, TAU, 32, CREAM, 2, true)
			draw_circle(q, 1.9, CREAM, true, -1, true)
	box(Rect2(p - Vector2(7, 8), Vector2(14, 16)), CREAM, 4)
	draw_circle(p + Vector2(0, 3), 3.7, DEEP, true, -1, true)
	draw_circle(p + Vector2(1, 2), 1.2, CREAM, true, -1, true)

func _reticle() -> void:
	var mid := size / 2
	for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var p: Vector2 = mid - (mid - Vector2(20, 20)) * q
		var pts := PackedVector2Array([p + Vector2(q.x * 24, 0), p, p + Vector2(0, q.y * 24)])
		draw_polyline(pts, Color("1d305d99"), 4, true)
		draw_polyline(pts, CREAM, 2, true)
	for i in 4:
		var d := Vector2.RIGHT.rotated(i * PI * 0.5)
		draw_line(mid + d * 7, mid + d * 15, DEEP, 4, true)
		draw_line(mid + d * 7, mid + d * 15, CREAM, 2, true)
	draw_circle(mid, 4.3, CREAM, true, -1, true)
	draw_circle(mid, 2.7, RED, true, -1, true)

func _draw() -> void:
	_signal.set_shader_parameter("seconds", drone.t)
	_reticle()
	var pos: Vector3 = drone.pos
	var height := roundi(pos.y - MapData.height(Vector2(pos.x, pos.z)))
	var speed := "×" + String.num(drone.speed_k, 2)
	var width := maxf(342, 316 + plain.get_string_size(speed, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x)
	_card(Rect2(36, 36, width, 58))
	box(Rect2(36, 36, 136, 58), BLUE, 9)
	draw_rect(Rect2(162, 36, 10, 58), BLUE)
	_drone(Vector2(68, 65))
	_label(Loc.t("inv_n_dron"), Vector2(128, 64), 19 if Loc.lang == "ja" else 28, CREAM, true)
	var parts: PackedStringArray = Loc.t("dron_altura").split("%d")
	_label(parts[0].strip_edges(), Vector2(206, 65), 16, DEEP)
	_label(str(height) + parts[1], Vector2(266, 64), 21)
	draw_line(Vector2(301, 47), Vector2(301, 83), FAINT, 1.5)
	for x in [316, 323]:
		stroke([Vector2(x - 3, 60), Vector2(x + 2, 65), Vector2(x - 3, 70)], BLUE, 2)
	_label(speed, Vector2((332 + width + 36) / 2, 64), 21)
	if Settings.data.get("dev", false):
		_inspect(pos)
	if not Touch.on and drone.t < drone.HINT_SECS:
		_hints(clampf(drone.HINT_SECS - drone.t, 0, 1))

func _inspect(pos: Vector3) -> void:
	var aim: Vector3 = drone.aim_p
	var rows := [[Loc.t("inv_n_dron"), "%.1f / %.1f" % [pos.x, pos.z], drone._here_street],
		[Loc.t("dron_mirilla"), "%.1f / %.1f / %.1f" % [aim.x, aim.z, aim.y] if drone.aim_hit else "—", drone._aim_street]]
	var h := 102
	for row in rows:
		if row[2] != "":
			h += 20
	box(Rect2(36, 110, 342, h), DIM, 7)
	_label(Loc.t("dron_inspeccion"), Vector2(110, 131), 21, CREAM, true)
	if not Touch.on:
		_label("F12   ·   " + Loc.t("dron_informar"), Vector2(291, 131), 15, CREAM)
	draw_line(Vector2(50, 149), Vector2(364, 149), FAINT, 1)
	var y := 166
	for row in rows:
		_label(row[0], Vector2(86, y), 16, CREAM)
		_label(row[1], Vector2(242, y), 16, CREAM)
		if row[2] != "":
			y += 20
			draw_string(plain, Vector2(50, y + 5), row[2], HORIZONTAL_ALIGNMENT_RIGHT, 314, 14, FAINT)
		y += 25

func _hints(alpha: float) -> void:
	var total := 4.0
	var cells := []
	for button in drone.touch_buttons():
		var action: String = button[1]
		var path := Controls.icon(action)
		if not _icons.has(path):
			_icons[path] = load(path) if path != "" else null
		var icon: Texture2D = _icons[path]
		var key := Controls.glyph(action) if not icon else ""
		var w := icon.get_width() * 28.0 / icon.get_height() if icon else plain.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var tw := plain.get_string_size(button[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		cells.append([icon, key, w, button[0], tw])
		total += w + tw + 45
	var scale_factor := minf(1.0, (size.x - 72) / total)
	draw_set_transform(Vector2(size.x / 2, size.y - 53), 0.0, Vector2.ONE * scale_factor)
	var x := -total / 2
	Surface.box(self, Rect2(x, -23, total, 52), Color(Color("d4c29f"), alpha), 9)
	Surface.box(self, Rect2(x, -26, total, 52), Color(CREAM, alpha), 9)
	for i in cells.size():
		var cell: Array = cells[i]
		var w: float = cell[2]
		if i:
			draw_line(Vector2(x, -14), Vector2(x, 14), Color(FAINT, alpha), 1.4)
		if cell[0]:
			draw_texture_rect(cell[0], Rect2(x + 18, -14, w, 28), false, Color(Color.WHITE, alpha))
		else:
			_label(cell[1], Vector2(x + 18 + w / 2, 0), 17, Color(DEEP, alpha))
		_label(cell[3], Vector2(x + 27 + w + cell[4] * 0.5, 0), 18, Color(INK, alpha))
		x += w + cell[4] + 45
	draw_set_transform(Vector2.ZERO)
