extends Control
## The dashboard, bottom right. Every kind of vehicle has its own instrument:
##   classic   Seta Panda, Z15, the tow truck: a cream dial with a blue rim
##   tractor   Súper Hebro, Yondir: a big slow dial in the colour of the make; it tops out where the others start
##   sport     Omega Julietta, El Tunero: black face, white figures, a long scale and a red line... and under it the
##             nitro, a tube of fire: it burns down while you use it, burns OUT if you empty it, and fills again as
##             you drive fast
##   digital   Edison Model Y: no needle at all: figures on dark glass, a ring of segments, a battery
##   patrol    Los Pitufos' and Los Tricornios' cars: the classic dial with a blue ring and the lights on top
##   fiambre   Volsvaguen Fiambre: chrome, black enamel and the white and violet wreath
## game.gd updates the dashboard every physics tick and calls refresh().

const START := deg_to_rad(140.0)      # needle angle at 0 (screen angles: 0 = right, clockwise)
const SWEEP := deg_to_rad(260.0)
const INK := Color("4a3424")

const AZUL := Color("233c71")
const PAPEL := Color("fffbed")
const ROJO := Color("b5422a")
# Face, edge, lettering and corner radius of each nameplate.
const PLATES := {
	"mobileta": ["195483", "b3c3ca", "fffbed", 9],
	"paseito": ["243759", "56e2cc", "fffbed", 9],
	"chispas": ["203147", "56e2cc", "fffbed", 9],
	"apreta": ["282833", "ed3e29", "fffbed", 0],
	"rula": ["16409d", "ffcc35", "fffbed", 0],
	"avispino": ["a42a20", "ffcf80", "fffbed", 4],
	"panda": ["533623", "d4ad6d", "fff3d4", 4],
	"primo": ["25384a","1bd6ff","fffdf7",4],
	"gaseosas": ["126568","ffd455","fffdf7",4],
	"basura": ["075542","f3f5ef","fffdf7",4],
	"brofost": ["17376d","71d6ff","fffdf7",4],
	"z15": ["463023", "cda76b", "fff6e0", 1],
	"cuatrolatas": ["263e56", "cfdbc9", "fff9df", 10],
	"tractor": ["165483", "dfebf1", "fff7de", 2],
	"yondir": ["195426", "f2c230", "fff6dc", 2],
	"grua": ["322f2d", "e1ad38", "fff6e0", 1],
	"tunero": ["17171a", "ea4141", "fffcf6", 0],
	"julietta": ["591523", "e9bb89", "fff3dd", 8],
	"kokas": ["f4c54b", "222026", "211f24", 1],
	"edison": ["0c1218", "3bb7c4", "9fe8ff", 6],
	"pitufo": ["1b3773", "bfddff", "fffdf7", 3],
	"tricornio": ["134638", "cbb578", "fffde8", 3],
	"fiambre": ["191922", "d4d4de", "fffbee", 0]
}

var model := ""
var value := 0.0          # km/h
var top := 140.0
var style := "classic"
var title := ""
var hp := 1.0             # bodywork, 0..1
var nitro := -1.0         # 0..1, or -1 if the car has none
var fuel := -1.0          # the tank, 0..1, or -1 where none is spent (gasolina.gd)
var boost := false        # the nitro is burning right now
var burnt := false        # it burnt out: no use until it has filled a good way again
var key := ""             # the key for this car's trick (nitro, autopilot): shown beside the dial while it can be used
var key_show := false
var radio_up := false
var key_hot := false      # ...and bouncing when it is at its best (a full bottle)
var auto := 0             # the Edison's autopilot: 0 off, 1 driving to the objective, 2 just driving
var make_col := Color("3f8fd0")
var _fire: ColorRect
var _fire_mat: ShaderMaterial
var _word: Label
var _t := 0.0
const W := 196.0          # the dashboard is drawn on a sheet this wide and BIG times that on screen
const BIG := 1.08

## The order is also the painter's order. Each layer retains its CanvasItem commands
## until a value it actually displays changes. There are no additional textures.
enum Part { KEY, FACE, BOOST, TICKS, HEALTH, WINDOW, NUMBER, UNITS, NEEDLE, GLASS,
		LIGHTS, BATTERY, AUTO, SCAN, FUEL }
var _cache := (OS.has_feature("android") or OS.get_cmdline_user_args().has("--esfera-cache")) \
	and not OS.get_cmdline_user_args().has("--esfera-clasica")
var _layers: Array[Node2D] = []
var _last := {}
var _pending := false
var _pen: CanvasItem
var _part := -1
var _paint_time := 0.0


const FIRE := "
shader_type canvas_item;
uniform float fill = 1.0;      // how much nitro there is
uniform float burn = 0.0;      // 1 while it is being used
uniform float burnt = 0.0;     // 1 when it has burnt out and is filling again
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int k = 0; k < 4; k++) { v += a * noise(p); p *= 2.03; a *= 0.5; } return v; }
void fragment() {
	float tube_top = 0.74;                           // below this line is the tube, above it the flames
	float x = (UV.x - 0.05) / 0.90;
	float inside = step(0.0, x) * step(x, 1.0);
	float lit = step(x, fill) * inside;
	float tube = step(tube_top, UV.y) * step(UV.y, 0.95) * inside;
	float rim = step(tube_top - 0.035, UV.y) * step(UV.y, 0.985) * step(-0.02, x) * step(x, 1.02);
	float n = fbm(vec2(UV.x * 11.0, UV.y * 5.0 + TIME * (1.4 + burn * 3.2)));
	vec3 fuel = mix(vec3(0.93, 0.26, 0.04), vec3(1.0, 0.86, 0.30), clamp(n * 1.3 + burn * 0.3, 0.0, 1.0));
	vec3 ember = vec3(0.17, 0.15, 0.14) + vec3(1.0, 0.25, 0.0) * smoothstep(0.62, 0.8, n) * (0.6 + 0.4 * sin(TIME * 5.0 + x * 20.0));
	fuel = mix(fuel, ember, burnt);
	vec3 col = mix(vec3(0.09, 0.08, 0.08), fuel, lit);
	col *= 0.82 + 0.3 * smoothstep(0.95, tube_top, UV.y);          // a little roundness to the glass
	float a = max(rim * 0.9, tube);
	col = mix(vec3(0.29, 0.20, 0.14), col, tube);                   // the metal the tube sits in
	// the flames standing on the lit part of the tube: taller the fuller it is, roaring while it burns
	float h = (tube_top - UV.y) / tube_top;                         // 0 at the tube .. 1 at the top
	float tall = mix(0.5, 1.0, burn) * (0.45 + 0.55 * fill) * (1.0 - burnt);
	float f = fbm(vec2(UV.x * 9.0 + sin(TIME * 2.0 + UV.y * 9.0) * 0.25, UV.y * 6.5 + TIME * (2.4 + burn * 3.4)));
	float edge = smoothstep(0.0, 0.07, fill - x) + step(0.999, fill);
	float flame = inside * edge * step(UV.y, tube_top) * smoothstep(0.02, 0.28, f * 1.5 - h / max(tall, 0.04) * 0.8);
	vec3 fc = mix(vec3(0.86, 0.12, 0.02), vec3(1.0, 0.93, 0.5), clamp(f * 1.9 - h * 1.5 / max(tall, 0.2), 0.0, 1.0));
	col = mix(col, fc, flame * (1.0 - a));
	a = max(a, flame * 0.92);
	// burnt out: a thread of smoke instead
	float smoke = burnt * inside * step(UV.y, tube_top) * smoothstep(0.52, 0.75, fbm(vec2(UV.x * 5.0, UV.y * 4.0 + TIME * 0.7))) * (1.0 - h) * 0.45;
	col = mix(col, vec3(0.6), smoke * (1.0 - a));
	a = max(a, smoke);
	COLOR = vec4(col, a);
}
"

func _init() -> void:
	custom_minimum_size = Vector2(W, 218.0) * BIG
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _cache:
		for i in Part.size():
			var layer := Node2D.new()
			layer.draw.connect(_paint.bind(layer, i))
			_layers.append(layer)
			add_child(layer)
	_fire = ColorRect.new()
	_fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# In the brake column, directly below Turbo. Leave the wheel and plate clear.
	_fire.position = Vector2(-162, 150)
	_fire.size = Vector2(166, 80)
	var sh := Shader.new()
	sh.code = FIRE
	_fire_mat = ShaderMaterial.new()
	_fire_mat.shader = sh
	_fire.material = _fire_mat
	_fire.visible = false
	add_child(_fire)
	_word = Label.new()                          # the lettering on the tube (over the fire)
	_word.add_theme_font_size_override("font_size", 13)
	_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_word.position = Vector2(-174, 206)
	_word.size = Vector2(190, 20)
	_word.visible = false
	add_child(_word)

## fits the dashboard to the car you have just got into
func setup(spec: Dictionary, kind: String) -> void:
	model = kind
	title = String(spec.get("name", ""))
	var fastest: float = float(spec["max"]) * 3.6
	if spec.has("turbo"):
		fastest *= float(spec["turbo"]["max"])
	style = "classic"
	if spec.get("tractor", false) or kind == "yondir" or kind == "tractor":
		style = "tractor"
		make_col = Color("2f8f3a") if kind == "yondir" else Color("3f8fd0")
	elif kind == "fiambre":
		style = "fiambre"
	elif spec.get("sound", "") == "electric":
		style = "digital"
	elif spec.has("turbo"):
		style = "sport"
	elif kind == "pitufo" or kind == "tricornio":
		style = "patrol"
		make_col = Color("2f6bff") if kind == "pitufo" else Color("2f8f55")
	var step := 10.0 if style == "tractor" else 20.0
	top = 100.0 if style == "fiambre" else ceilf((fastest + (6.0 if style == "tractor" else 18.0)) / step) * step
	if kind in ["mobileta", "avispino"]:
		top = 60.0
	elif kind == "rula":
		style = "enduro"
	elif kind in ["chispas","paseito"]:
		style = "scooter"
		top = 20.0 if kind=="paseito" else 25.0
	elif kind == "apreta":
		style = "road_sport"
		top = 100.0
	nitro = 1.0 if spec.has("turbo") else -1.0
	_fire.visible = nitro >= 0.0
	_word.visible = nitro >= 0.0
	_last.clear()
	refresh()

func refresh() -> void:
	if _cache:
		_pending = true
	else:
		queue_redraw()

func _changed(part: int, state: Variant) -> void:
	if not _last.has(part) or _last[part] != state:
		_last[part] = state
		_layers[part].queue_redraw()

func _flush() -> void:
	_pending = false
	_paint_time = _t
	if _last.is_empty():                      # setup also changes the face, scale, name and colours
		for layer in _layers:
			layer.queue_redraw()
	_changed(Part.KEY, [key, key_hot, nitro >= 0.0, _t] if key_show and key != "" and not Touch.on else [])
	_changed(Part.NUMBER, roundi(value))
	_changed(Part.FUEL, [fuel, fuel >= 0.0 and fuel < 0.15 and int(_t * 3.0) % 2 == 1])
	if style == "digital":
		_changed(Part.TICKS, _lit())
		_changed(Part.BATTERY, hp)
		_changed(Part.AUTO, [auto, Loc.code()])
		_layers[Part.SCAN].queue_redraw()
	else:
		_changed(Part.HEALTH, hp)
		_changed(Part.NEEDLE, clampf(value / top, 0.0, 1.04))
		if style == "sport":
			_changed(Part.BOOST, [_t, value] if boost else [])
		if style == "patrol":
			_changed(Part.LIGHTS, int(_t * 4.0) % 2)

func _process(dt: float) -> void:
	if _pending and is_visible_in_tree():
		_flush()                             # same clock as the last physics tick, before advancing it
	_t += dt
	if _fire.visible:
		_fire_mat.set_shader_parameter("fill", clampf(nitro, 0.0, 1.0))
		_fire_mat.set_shader_parameter("burn", 1.0 if boost else 0.0)
		_fire_mat.set_shader_parameter("burnt", 1.0 if burnt else 0.0)
		_word.text = "QUEMAO" if burnt else ("¡NITRO!" if boost else "NITRO")
		var wc := Color(1.0, 0.6, 0.35) if burnt else (Color(1, 1, 0.8) if boost else Color(1, 1, 1, 0.9))
		if burnt and int(_t * 3.0) % 2 == 0:
			wc.a = 0.45
		_word.add_theme_color_override("font_color", wc)
		_word.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.04))
		_word.add_theme_constant_override("outline_size", 5)

func _text(at: Vector2, s: String, px: int, col: Color, centred := true) -> void:
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	_pen.draw_string(font, at - Vector2(w / 2.0 if centred else 0.0, 0.0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)

## the glass over a dial: a soft light across the top left, a darker foot
func _glass(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for k in range(13):
		var a := deg_to_rad(200.0 + k * 9.0)
		pts.append(c + Vector2(cos(a), sin(a)) * (r - 5.0))
	for k in range(12, -1, -1):
		var a2 := deg_to_rad(200.0 + k * 9.0)
		pts.append(c + Vector2(cos(a2), sin(a2)) * (r - 5.0) * 0.72 + Vector2(0, r * 0.1))
	_pen.draw_colored_polygon(pts, Color(1, 1, 1, 0.16))

func _needle(c: Vector2, r: float, col: Color, hub: Color) -> void:
	if _draws(Part.NEEDLE):
		var na := START + SWEEP * clampf(value / top, 0.0, 1.04)
		var nd := Vector2(cos(na), sin(na))
		var side := Vector2(-nd.y, nd.x)
		_pen.draw_colored_polygon(PackedVector2Array([c + nd * (r - 12.0) + Vector2(1.5, 2.5), c + side * 4.5 - nd * 14.0 + Vector2(1.5, 2.5), c - side * 4.5 - nd * 14.0 + Vector2(1.5, 2.5)]), Color(0, 0, 0, 0.28))
		_pen.draw_colored_polygon(PackedVector2Array([c + nd * (r - 12.0), c + side * 4.0 - nd * 14.0, c - side * 4.0 - nd * 14.0]), col)
	if _draws(Part.GLASS):
		_pen.draw_circle(c, 8.0, hub)
		_pen.draw_circle(c - Vector2(2, 2), 2.6, Color(1, 1, 1, 0.5))

func _ticks(c: Vector2, r: float, col: Color, every: float, numbers: float, px: int, label_radius := 0.0) -> void:
	if label_radius <= 0.0:
		label_radius = r - 27.0
	var minor := every / 2.0
	var i := 0.0
	while i <= top + 0.01:
		var a := START + SWEEP * (i / top)
		var d := Vector2(cos(a), sin(a))
		var major := is_zero_approx(fmod(i, every))
		_pen.draw_line(c + d * (r - (14.0 if major else 8.0)), c + d * (r - 3.0), col, 2.6 if major else 1.3, true)
		if major and is_zero_approx(fmod(i, numbers)):
			_text(c + d * label_radius + Vector2(0, 5), str(int(i)), px, col)
		i += minor

## the bodywork, as an arc in the gap at the foot of the dial
func _chapa(c: Vector2, r: float, back: Color) -> void:
	var a0 := deg_to_rad(128.0)
	var a1 := deg_to_rad(52.0)
	_pen.draw_arc(c, r, a1, a0, 14, back, 7.0, true)
	var col := Color("5aa84f") if hp > 0.5 else (Color("e8a23a") if hp > 0.25 else Color("e23b3b"))
	if hp > 0.01:
		_pen.draw_arc(c, r, a0 - (a0 - a1) * clampf(hp, 0.0, 1.0), a0, 14, col, 5.0, true)

func _box(rect: Rect2, color: Color, radius: int, edge := Color.TRANSPARENT, border := 0) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.set_border_width_all(border)
	box.border_color = edge
	_pen.draw_style_box(box, rect)

func _plate() -> void:
	var colors: Array = PLATES.get(model, PLATES.z15)
	var back := Color(colors[0])
	var edge := Color(colors[1])
	var ink := Color(colors[2])
	var font := ThemeDB.fallback_font
	var px := 15
	var trim := 19 if model in ["primo", "brofost", "gaseosas", "fiambre", "tunero", "grua", "kokas", "rula", "apreta"] else 14
	var cap := 228 if style == "patrol" else 205
	while px > 10 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > cap - trim * 2:
		px -= 1
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var w := clampf(tw + trim * 2, 98, cap)
	var plate := Rect2((W - w) / 2.0, 189, w, 25)
	if model in ["fiambre", "tunero", "rula", "apreta"]:
		var a := plate.position.x
		var b := plate.end.x
		var outline := PackedVector2Array([Vector2(a + 6, 189), Vector2(b, 189), Vector2(b - 6, 214), Vector2(a, 214)])
		if model == "fiambre":
			outline = PackedVector2Array([Vector2(a + 5, 189), Vector2(b - 5, 189), Vector2(b, 194), Vector2(b, 209),
				Vector2(b - 5, 214), Vector2(a + 5, 214), Vector2(a, 209), Vector2(a, 194)])
		_pen.draw_colored_polygon(outline, back)
		outline.append(outline[0])
		_pen.draw_polyline(outline, edge, 1.8, true)
	else:
		_box(Rect2(plate.position + Vector2(1, 2), plate.size), Color("2e231d55"), colors[3])
		_box(plate, back, colors[3], edge, 2)
	for side in [-1, 1]:
		var at := Vector2(W / 2 + side * (w / 2 - 8), 201.5)
		match model:
			"primo":
				_pen.draw_polyline(PackedVector2Array([at+Vector2(5,-2),at+Vector2(1,1),at+Vector2(-4,-2)]),edge,2.1,true)
				_pen.draw_polyline(PackedVector2Array([at+Vector2(-4,2),at+Vector2(-4,-3),at+Vector2(1,-3)]),edge,1.8,true)
			"gaseosas":
				_pen.draw_circle(at + Vector2(-2,2),3.0,edge,false,1.5,true)
				_pen.draw_circle(at + Vector2(2,-3),1.8,edge)
			"brofost":
				for i in 3:
					var v := Vector2.UP.rotated(i*PI/3.0)*5.0
					_pen.draw_line(at-v,at+v,edge,1.8,true)
			"kokas":
				for k in 3:
					for h in 2:
						if (k + h) % 2 == 0:
							_pen.draw_rect(Rect2(at + Vector2(h * 4 - 4, k * 4 - 6), Vector2(4, 4)), ink)
			"grua", "tunero", "rula", "apreta":
				for off in [-2, 3]:
					_pen.draw_line(at + Vector2(off - 2 - side * 2, 6), at + Vector2(off + 2 - side * 2, -6), edge, 2.4, true)
			"fiambre", "julietta":
				_pen.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -4), at + Vector2(2.6, 0), at + Vector2(0, 4), at + Vector2(-2.6, 0)]), Color("c9a0dc") if model == "fiambre" else edge)
			"edison":
				_box(Rect2(at - Vector2(1, 5), Vector2(2, 10)), edge, 1)
			_:
				_pen.draw_circle(at, 2.15, edge, true, -1, true)
				_pen.draw_line(at + Vector2(-1, 0.5), at + Vector2(1, -0.5), back, 0.9, true)
	var baseline := 201 + (font.get_ascent(px) - font.get_descent(px)) * 0.5
	_pen.draw_string(font, Vector2(W / 2 - tw / 2, baseline).round(), title, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)

func _draw() -> void:
	if not _cache:
		_paint_time = _t
		_paint(self, -1)

func _draws(part: int) -> bool:
	return _part == -1 or _part == part

func _paint(target: CanvasItem, part: int) -> void:
	_pen = target
	_part = part
	_pen.draw_set_transform(Vector2.ZERO, 0.0, Vector2(BIG, BIG))
	var c := Vector2(W / 2.0, 104.0)
	var r := 74.0
	if _draws(Part.KEY) and key_show and key != "" and not Touch.on:
		_keycap(Vector2(-153, 201) if nitro >= 0.0 else Vector2(4, 166))
	if _draws(Part.FACE) and model != "":
		_plate()
	match style:
		"scooter":
			_draw_scooter(c)
		"road_sport":
			_draw_road_sport(c, r)
		"enduro":
			_draw_enduro(c, r)
		"fiambre":
			_draw_fiambre(c, r)
		"digital":
			_draw_digital(c, r)
		"sport":
			_draw_sport(c, r)
		"tractor":
			_draw_tractor(c, r)
		_:
			_draw_classic(c, r, style == "patrol")
	if _draws(Part.FUEL) and fuel >= 0.0:
		_fuel(Vector2(197 if style == "digital" else 191, c.y))

## the tank: a little upright bar beside the dial, a pump drawn under it, red and blinking when it is nearly dry
func _fuel(at: Vector2) -> void:
	var funeral := style == "fiambre"
	var paper := Color("191820") if funeral else PAPEL
	var border := Color("d4d4de") if funeral else AZUL
	_box(Rect2(at - Vector2(10, 44), Vector2(20, 88)), paper, 8, border, 2)
	var low := fuel < 0.15
	var col := Color("4b8643") if fuel > 0.4 else (ROJO if low else Color("ce8724"))
	var empty := Color("544c58") if funeral else Color("d9d6c6")
	var blink := low and int(_paint_time * 3.0) % 2 == 1
	for j in 8:
		_box(Rect2(at + Vector2(-5, 12 - 7 * j), Vector2(10, 5)), col if not blink and fuel > j / 8.0 else empty, 1)
	var pump := at + Vector2(-5, 24)
	var ink := ROJO if low else (PAPEL if funeral else AZUL)
	_box(Rect2(pump, Vector2(8, 12)), ink, 1)
	_pen.draw_rect(Rect2(pump + Vector2(1.5, 2), Vector2(5, 4)), paper)
	_pen.draw_polyline(PackedVector2Array([pump + Vector2(7, 7), pump + Vector2(10, 10), pump + Vector2(11, 9), pump + Vector2(11, 4), pump + Vector2(9, 2)]), ink, 1.4, true)

func _keycap(at: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var tw := font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var w := maxf(34.0, tw + 20.0)
	# On narrow screens the radio uses the space just left of the nitro tube.
	if radio_up and nitro >= 0.0:
		at = Vector2((_fire.position.x + _fire.size.x * 0.5) / BIG + w / 2.0, 115)
	var bob := absf(sin(_paint_time * 5.0)) * (5.0 if key_hot else 1.5)
	var box := Rect2(at.x - w, at.y - 15.0 - bob, w, 28.0)
	var cap := StyleBoxFlat.new()
	cap.bg_color = Color("f6efe0") if key_hot else Color("d9d2c2")
	cap.set_corner_radius_all(7)
	cap.border_color = Color("4a3424")
	cap.set_border_width_all(2)
	cap.border_width_bottom = 6                    # the side of the key: it stands up off the board
	cap.shadow_color = Color(0, 0, 0, 0.3)
	cap.shadow_size = 3
	cap.shadow_offset = Vector2(1, 3 + bob * 0.6)
	_pen.draw_style_box(cap, box)
	_text(Vector2(box.position.x + w / 2.0, box.position.y + 18.0), key, 14, Color("4a3424"))
	if key_hot:                                    # a glint running across it
		var gx := box.position.x + fposmod(_paint_time * 60.0, w + 30.0) - 15.0
		if gx > box.position.x + 3.0 and gx < box.end.x - 6.0:
			_pen.draw_line(Vector2(gx, box.position.y + 4.0), Vector2(gx - 5.0, box.position.y + 20.0), Color(1, 1, 1, 0.7), 3.0, true)

func _draw_fiambre(c: Vector2, r: float) -> void:
	var black := Color("191820")
	var silver := Color("dad9e0")
	var ivory := Color("fff9e9")
	var mauve := Color("c49dd9")
	if _draws(Part.FACE):
		_pen.draw_circle(c + Vector2(1, 4), r + 7, Color("28212455"), true, -1, true)
		_pen.draw_circle(c, r + 7, black, true, -1, true)
		_pen.draw_circle(c, r + 5, silver, true, -1, true)
		_pen.draw_circle(c, r + 2, Color("73717e"), true, -1, true)
		_pen.draw_circle(c, r, black, true, -1, true)
		_pen.draw_arc(c, r - 2, 0, TAU, 104, Color("a489b7"), 1.25, true)
		for k in 21:
			var ray := Vector2.from_angle(START + SWEEP * k / 20.0)
			var major := k % 4 == 0
			_pen.draw_line(c + ray * 69, c + ray * (59 if major else (62 if k % 2 == 0 else 65)), ivory if major else Color("bfb4cf"), 2.6 if major else 1.4, true)
			if major:
				_text(c + ray * 47 + Vector2(0, 4), str(k * 5), 12, ivory)
		# A small spray of white and violet flowers, drawn from the wreath on the car.
		var crest := c + Vector2(0, -29)
		for side in [-1, 1]:
			_pen.draw_line(crest + Vector2(0, 5), crest + Vector2(side * 13, -2), Color("95ab91"), 1.35, true)
			for j in 3:
				var p := crest + Vector2(side * (4 + j * 4), 3 - j * 3)
				_pen.draw_circle(p, 2.6 if j == 1 else 1.9, mauve if j == 1 else ivory, true, -1, true)
		_pen.draw_line(crest + Vector2(0, -12), crest + Vector2(0, 3), silver, 2.2, true)
		_pen.draw_line(crest + Vector2(-5, -7), crest + Vector2(5, -7), silver, 2.2, true)
		_box(Rect2(c + Vector2(-21, 17), Vector2(42, 25)), Color("0c0b10"), 4, Color("928798"), 1)
		_text(c + Vector2(0, 54), "km/h", 10, silver)
	if _draws(Part.HEALTH):
		_chapa(c, r - 9, Color("52475a"))
	if _draws(Part.NUMBER):
		_text(c + Vector2(0, 36), str(roundi(value)), 19, ivory)
	if _draws(Part.NEEDLE):
		var tip := Vector2.from_angle(START + SWEEP * clampf(value / top, 0, 1.04))
		var normal := tip.orthogonal()
		_pen.draw_colored_polygon(PackedVector2Array([c + tip * 65, c + normal * 3 - tip * 12, c - normal * 3 - tip * 12]), mauve)
		_pen.draw_line(c + tip * 36, c + tip * 65, mauve, 1.3, true)
	if _draws(Part.GLASS):
		_pen.draw_circle(c, 6.6, silver, true, -1, true)
		_pen.draw_circle(c, 4.2, black, true, -1, true)

func _draw_scooter(c: Vector2) -> void:
	var mint := Color("56e2cc")
	var at := c + Vector2(0, 32)
	if _draws(Part.FACE):
		_box(Rect2(at + Vector2(-68,-41),Vector2(138,89)), Color("15192977"), 23)
		_box(Rect2(at + Vector2(-69,-44),Vector2(138,89)), Color("172538"), 23, PAPEL, 3)
		_box(Rect2(at + Vector2(-61,-36),Vector2(122,73)), Color("0d1927"), 17, Color("385769"), 1)
		var bolt := PackedVector2Array()
		for p in [Vector2(3,-11), Vector2(-7,1), Vector2(-1,1), Vector2(-4,11), Vector2(7,-3), Vector2(1,-3)]:
			bolt.append(at + Vector2(33,-14) + p)
		_pen.draw_colored_polygon(bolt, mint)
		_text(at + Vector2(33,13), "km/h", 13, PAPEL)
	if _draws(Part.NUMBER):
		_text(at + Vector2(-18,13), "%02d" % roundi(value), 43, mint)
		for j in 10:
			var lit := j < roundi(10.0 * value / top)
			_box(Rect2(at + Vector2(-49+j*10,22),Vector2(8,5)), mint if lit else Color("2c4354"), 2)

func _draw_road_sport(c: Vector2, r: float) -> void:
	var red := Color("df3225")
	var graphite := Color("272736")
	var lcd := Color("ffcb73")
	if _draws(Part.FACE):
		_pen.draw_circle(c + Vector2(1,4), r+7, Color("28212455"), true, -1, true)
		_pen.draw_circle(c, r+7, graphite, true, -1, true)
		_pen.draw_circle(c, r+3, PAPEL, true, -1, true)
		_pen.draw_arc(c, r, START + SWEEP*0.72, START + SWEEP, 24, red, 6, true)
		_ticks(c, r, graphite, 10.0, 20.0, 12, 51.0)
		_text(c + Vector2(0,-20), "RS", 15, red)
		_box(Rect2(c + Vector2(-26,27), Vector2(52,25)), graphite, 4)
		_box(Rect2(c + Vector2(-24,29), Vector2(29,21)), lcd, 2)
		_text(c + Vector2(0,65), "km/h", 11, graphite)
	if _draws(Part.NUMBER):
		var gear := Sfx.apreta_gear(value)
		_text(c + Vector2(-10,46), "%02d" % roundi(value), 17, graphite)
		_text(c + Vector2(15,46), "N" if gear == 0 else str(gear), 17, Color("83ffad") if gear == 0 else PAPEL)
	_needle(c, r, red, graphite)

func _draw_enduro(c: Vector2, r: float) -> void:
	var yellow := Color("ffcc35")
	var blue := Color("16409d")
	if _draws(Part.FACE):
		_pen.draw_circle(c + Vector2(1, 4), r + 7, Color("28212455"), true, -1, true)
		_pen.draw_circle(c, r + 7, blue, true, -1, true)
		_pen.draw_circle(c, r + 3, Color("18233a"), true, -1, true)
		_pen.draw_arc(c, r, START, START + SWEEP * 0.75, 58, yellow, 3, true)
		_pen.draw_arc(c, r, START + SWEEP * 0.75, START + SWEEP, 22, Color("fc5536"), 5, true)
		_ticks(c, r, PAPEL, 10.0, 10.0, 13)
		_text(c + Vector2(0, -18), "RR", 13, yellow)
		_box(Rect2(c + Vector2(-21, 20), Vector2(42, 23)), yellow, 2)
		_text(c + Vector2(0, 55), "km/h", 10, PAPEL)
	if _draws(Part.NUMBER):
		_text(c + Vector2(0, 37), "%02d" % roundi(value), 18, AZUL)
	_needle(c, r, yellow, blue)

func _draw_classic(c: Vector2, r: float, patrol: bool) -> void:
	if _draws(Part.FACE):
		var rim := make_col if patrol else AZUL
		if model == "primo":
			rim = Color("25384a")
			_pen.draw_arc(c,r+9,START,START+SWEEP,64,Color("1bd6ff"),4,true)
		elif model == "gaseosas":
			rim = Color("126568")
			_pen.draw_arc(c,r+9,START,START+SWEEP,64,Color("ffd455"),4,true)
		elif model == "brofost":
			rim = Color("17376d")
			_pen.draw_arc(c,r+9,START,START+SWEEP,64,Color("71d6ff"),4,true)
		elif model == "mobileta":
			rim = Color("778d9e")
		elif model == "avispino":
			rim = Color("aa3125")
		_pen.draw_circle(c + Vector2(1, 4), r + 7, Color("28212455"), true, -1, true)
		_pen.draw_circle(c, r + 7, rim, true, -1, true)
		_pen.draw_circle(c, r + 4, PAPEL, true, -1, true)
		_pen.draw_arc(c, r + 1, 0, TAU, 92, rim, 1.3, true)
		_pen.draw_arc(c, r - 7, START + SWEEP * (0.75 if model == "avispino" else 0.8), START + SWEEP, 22, ROJO, 5, true)
		if model == "avispino":
			_ticks(c, r, AZUL, 10.0, 10.0, 13)
			for j in 3:
				var p := c + Vector2(j * 7 - 9, -25)
				_pen.draw_line(p, p + Vector2(5, -8), ROJO if j != 1 else Color("da962e"), 3, true)
		elif model == "mobileta":
			_ticks(c, r, AZUL, 10.0, 10.0, 13)
			for y in [-31, -27]:
				_pen.draw_line(c + Vector2(-13, y), c + Vector2(13, y), Color("195483"), 2, true)
		else:
			_ticks(c, r, AZUL, 20.0, 40.0, 13)
		_text(c + Vector2(0, 55), "km/h", 10, AZUL)
		_box(Rect2(c + Vector2(-21, 20), Vector2(42, 23)), Color("222c42"), 3, Color("b49762"), 1)
	if _draws(Part.HEALTH) and model not in ["mobileta", "avispino"]:
		_chapa(c, r - 10, Color("e3dbc6"))
	if _draws(Part.NUMBER):
		_text(c + Vector2(0, 37), "%03d" % roundi(value), 17, PAPEL)
	_needle(c, r, ROJO, AZUL)
	if _draws(Part.GLASS):
		_pen.draw_circle(c, 6.2, AZUL, true, -1, true)
		_pen.draw_circle(c, 2.4, PAPEL, true, -1, true)
	if patrol and _draws(Part.LIGHTS):
		for i in 2:
			var p := c + Vector2(-22 + 44 * i, -75)
			_box(Rect2(p - Vector2(11, 5), Vector2(22, 10)), Color("1c2a43"), 4)
			var flash := int(_paint_time * 4.0) % 2 == i
			_box(Rect2(p - Vector2(9, 3), Vector2(18, 6)), Color("71dcff") if flash else Color("2855ed"), 2)

func _draw_tractor(c: Vector2, r: float) -> void:
	if _draws(Part.FACE):
		_pen.draw_circle(c + Vector2(2, 5), r + 7.0, Color(0, 0, 0, 0.28))
		_pen.draw_circle(c, r + 7.0, make_col.darkened(0.2))                 # a fat ring in the colour of the make
		_pen.draw_circle(c, r + 2.0, Color("f2c230") if make_col.g > make_col.b else Color("dfe6ee"))
		_pen.draw_circle(c, r, Color("f7efd8"))
		# three bands: the field, the road, and "not in this"
		_pen.draw_arc(c, r - 8.0, START, START + SWEEP * 0.45, 20, Color("5aa84f"), 7.0, true)
		_pen.draw_arc(c, r - 8.0, START + SWEEP * 0.45, START + SWEEP * 0.8, 20, Color("e8a23a"), 7.0, true)
		_pen.draw_arc(c, r - 8.0, START + SWEEP * 0.8, START + SWEEP, 12, Color("e23b3b"), 7.0, true)
		_ticks(c, r - 13.0, INK, 10.0, 20.0, 14)
	if _draws(Part.HEALTH):
		_chapa(c, r - 9.0, Color(0.29, 0.2, 0.14, 0.25))
	if _draws(Part.NUMBER):
		_text(Vector2(c.x, c.y + 42.0), "%d" % int(round(value)), 24, INK)
	if _draws(Part.UNITS):
		_text(Vector2(c.x, c.y + 54.0), "km/h", 10, Color(0.29, 0.2, 0.14, 0.7))
	_needle(c, r - 6.0, Color("26221e"), make_col.darkened(0.3))
	if _draws(Part.GLASS):
		_glass(c, r)

func _draw_sport(c: Vector2, r: float) -> void:
	if _draws(Part.FACE):
		_pen.draw_circle(c + Vector2(2, 5), r + 6.0, Color(0, 0, 0, 0.35))
		_pen.draw_circle(c, r + 6.0, Color("3a3d42"))
		_pen.draw_arc(c, r + 4.5, deg_to_rad(190.0), deg_to_rad(330.0), 24, Color(1, 1, 1, 0.4), 2.0, true)
		_pen.draw_circle(c, r + 1.5, Color("0e0e10"))
		_pen.draw_circle(c, r, Color(0.09, 0.09, 0.1, 0.94))
		for k in range(5):                            # machined rings on the face
			_pen.draw_arc(c, r * (0.25 + k * 0.14), 0.0, TAU, 40, Color(1, 1, 1, 0.035), 1.0, true)
		_pen.draw_arc(c, r - 7.0, START + SWEEP * 0.72, START + SWEEP, 20, Color("e23b3b"), 7.0, true)
	if _draws(Part.BOOST) and boost:                                     # the whole scale glows while the nitro burns
		_pen.draw_arc(c, r - 7.0, START, START + SWEEP * clampf(value / top, 0.0, 1.0), 40, Color(1.0, 0.62, 0.1, 0.5 + 0.3 * sin(_paint_time * 22.0)), 4.0, true)
	if _draws(Part.TICKS):
		_ticks(c, r, Color("f2efe6"), 20.0, 40.0, 13)
	if _draws(Part.HEALTH):
		_chapa(c, r - 9.0, Color(1, 1, 1, 0.12))
	if _draws(Part.NUMBER):
		_text(Vector2(c.x, c.y + 42.0), "%d" % int(round(value)), 26, Color("f2efe6"))
	if _draws(Part.UNITS):
		_text(Vector2(c.x, c.y - 22.0), "km/h", 11, Color(1, 1, 1, 0.55))
	_needle(c, r, Color("ff3b2f"), Color("c9ced4"))
	if _draws(Part.GLASS):
		_glass(c, r)

const SEGMENTS := 28

func _lit() -> int:
	return roundi(SEGMENTS * clampf(value / top, 0.0, 1.0))

func _draw_digital(c: Vector2, r: float) -> void:
	var box := Rect2(c.x - 86.0, c.y - 70.0, 172.0, 150.0)
	if _draws(Part.FACE):
		var glass := StyleBoxFlat.new()
		glass.bg_color = Color(0.04, 0.07, 0.1, 0.86)
		glass.set_corner_radius_all(22)
		glass.border_color = Color(0.23, 0.72, 0.77, 0.9)
		glass.set_border_width_all(2)
		glass.shadow_color = Color(0, 0, 0, 0.35)
		glass.shadow_size = 6
		glass.shadow_offset = Vector2(2, 5)
		_pen.draw_style_box(glass, box)
	if _draws(Part.TICKS):
		# a ring of segments that light up with the speed
		var segs := SEGMENTS
		var lit := _lit()
		for k in range(segs):
			var a := START + SWEEP * ((k + 0.5) / segs)
			var d := Vector2(cos(a), sin(a))
			var on := k < lit
			var col := Color(0.25, 0.9, 1.0) if on else Color(0.2, 0.3, 0.36, 0.7)
			if on and k >= segs * 0.82:
				col = Color(1.0, 0.45, 0.35)
			_pen.draw_line(c + d * (r - 20.0), c + d * (r - 8.0), col, 4.0, true)
			if on:
				_pen.draw_line(c + d * (r - 21.0), c + d * (r - 7.0), Color(col.r, col.g, col.b, 0.25), 8.0, true)
	if _draws(Part.NUMBER):
		_text(Vector2(c.x, c.y + 12.0), "%d" % int(round(value)), 46, Color(0.85, 0.98, 1.0))
	if _draws(Part.UNITS):
		_text(Vector2(c.x, c.y + 30.0), "km/h", 12, Color(0.45, 0.8, 0.88))
	if _draws(Part.BATTERY):
		# the battery (it is the bodywork, really: an Edison takes a knock like a phone takes a fall)
		var bat := Rect2(c.x - 34.0, c.y + 42.0, 68.0, 16.0)
		_pen.draw_rect(bat, Color(0.45, 0.8, 0.88), false, 1.5)
		_pen.draw_rect(Rect2(bat.end.x, bat.position.y + 4.0, 3.0, 8.0), Color(0.45, 0.8, 0.88))
		var cells := 5
		for k in range(cells):
			if hp > float(k) / cells + 0.01:
				var cc := Color(0.3, 0.95, 0.6) if hp > 0.5 else (Color("e8a23a") if hp > 0.25 else Color("e23b3b"))
				_pen.draw_rect(Rect2(bat.position.x + 3.0 + k * 12.6, bat.position.y + 3.0, 10.6, 10.0), cc)
	if _draws(Part.AUTO):
		var col := Color("76efac") if auto > 0 else Color("85c2d2")
		var word: String = Loc.t("dial_stroll" if auto == 2 else ("dial_route" if auto == 1 else "dial_manual"))
		var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
		var tw := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var at := c + Vector2((8 if auto > 0 else 0) - tw / 2, -25)
		if auto > 0:
			var wheel := Vector2(at.x - 12, c.y - 29)
			_pen.draw_arc(wheel, 6, 0, TAU, 20, col, 1.6, true)
			for a in [0, PI * 0.5, PI]:
				_pen.draw_line(wheel, wheel + Vector2.from_angle(a) * 6, col, 1.4, true)
		_pen.draw_string(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)

	if _draws(Part.SCAN):
		var scan := fposmod(_paint_time * 0.35, 1.0)                 # a line of light going down the glass
		_pen.draw_rect(Rect2(box.position.x + 4.0, box.position.y + 8.0 + scan * (box.size.y - 16.0), box.size.x - 8.0, 2.0), Color(0.6, 0.95, 1.0, 0.07))
