extends CanvasLayer
## The trip's map (the user, 14 Dec 2026: «Se podría hacer alguna animación [...] del autobus viajando para que la gente
## no se quede mirando un pantalla negra durante los viajes?», and of the mock-up, guion/maquetas: «Móntalo así»).
##
## A trip between two towns is a black with the game's only thread busy -- the town that was, taken down; the other's
## map read -- and then the whole load of the other town. Nothing that has to move every frame can be shown through
## that: a film or a scene in 3D would stutter. So it is a picture that says how far the LOAD has got: the country
## between the two towns painted on the menu's whitewashed wall (menu.gd: its eaves, its añil skirting, its brush),
## and on its road the coach -- or your car, if you drove through the gate --, as far along as the load is. Behind it
## the road is a stroke of almagre; ahead of it, dashes. Where the load stops, the coach stops.
##
## It is on the root, over everything, and outlives the two scenes: viaje.gd cambia() puts it up (abre) before the
## town goes and waits for it to be drawn (pintado); the game that is then built hands it its loading board's bar
## (sigue, game.gd _ready) and it reads it every frame; when that board is freed it fades away over the
## arrival. If no board ever comes -- the scene did not change -- it goes by itself (WAIT_FRAMES).
##
## Only its windmill's sails and a little bounce of the coach go by the clock: they say the game is alive in the long
## steps, when there are frames (game.gd _boot_breath) and no progress.

signal pintado                         # up, opaque, and a frame of it drawn: the town may go

const MenuS = preload("res://scripts/menu.gd")
const INK := MenuS.INK
const LIME := MenuS.LIME
const ANIL := MenuS.ANIL
const ALMAGRE := MenuS.ALMAGRE
const MUTED := MenuS.MUTED
const TEJA := [Color("c8623a"), Color("d27445"), Color("b9552f"), Color("cf6a3c")]
const LAYER := 95                      # (over the phone's buttons, touch.gd: 90)
const DW := 1400.0                     # the picture is laid out on a sheet of this size, fitted whole to the screen
const DH := 636.0
const FADE_IN := 0.3
const FADE_OUT := 0.45
const BLACK := 0.05                    # of the road: the town that was, taken down, and the other's map read
const TAIL := 0.04                     # ...and its end: the graphics card's pipelines, once all is built
const WAIT_FRAMES := 120
## How long each step of the load takes, in seconds, on the user's phone (the Realme, 14 Dec 2026): what of the road
## each one is. A load is two hundred steps and the bar counts them one by one, but in Madridejos the houses are 8 s of
## its 53 and the people 10 s: by the count alone the coach would stand a long while at each end.
const SECS := {
	"": {"ground": 1.5, "buildings": 1.5, "houses": 8.0, "actors": 10.0, "props": 1.0},
	"camunas": {"ground": 1.8, "buildings": 0.7, "houses": 1.1, "trees": 1.3, "dry plants": 0.7, "actors": 1.1, "props": 0.6},
}
const SECS_STEP := 0.2
const ROAD := [Vector2(1040, 442), Vector2(975, 456), Vector2(890, 400), Vector2(790, 428), Vector2(700, 352), Vector2(590, 296),
	Vector2(480, 330), Vector2(388, 288)]          # from Camuñas, to the east, to Madridejos
const MILL := Vector2(770, 204)
const MILL_K := 1.25
const BULL := [Vector2(2, 22), Vector2(8, 12), Vector2(28, 7), Vector2(58, 9), Vector2(74, 3), Vector2(88, 5), Vector2(94, -3), Vector2(100, -9),
	Vector2(103, -5), Vector2(99, 1), Vector2(106, 6), Vector2(112, 16), Vector2(110, 23), Vector2(101, 24), Vector2(95, 21), Vector2(90, 32),
	Vector2(88, 46), Vector2(89, 70), Vector2(83, 70), Vector2(81, 48), Vector2(72, 42), Vector2(46, 43), Vector2(32, 46), Vector2(31, 70),
	Vector2(25, 70), Vector2(24, 48), Vector2(16, 42), Vector2(11, 70), Vector2(5, 70), Vector2(6, 44), Vector2(1, 36)]

static var up                          # the one on the screen, if there is one
static var diario: Array = []          # every map put up in this run, the self-test's: {to, how, pintado, board, far, gone}

var to := ""                           # the town gone to ("" Madridejos)
var how := "bus"                       # "bus", "car", "foot"
var paint := Color("b0452a")           # the car's
var fijo := -1.0                       # (a picture of it: how far along, whatever the load says)
var _todo: Control
var _fondo: Control
var _camino: Control
var _aspas: Control
var _coche: Control
var _caption: Label
var dice: Array = []                   # a companion's own lines (careta.gd) take priority
var _line := 0
var _since := 0
var _line_ms := 4200
var _pts := PackedVector2Array()
var _len := PackedFloat32Array()
var _k := 1.0
var _o := Vector2.ZERO
var _shown := 0.0
var _drawn := -1.0
var _target := 0.0
var _bar
var _has_bar := false
var _secs := PackedFloat32Array()
var _acc := PackedFloat32Array()
var _done := -1
var _step_at := 0
var _tail_at := 0
var _last := 0
var _in := 0.0
var _told := 0
var _out := -1.0
var _waiting := -1
var _shots := []
var _nota := {}

# ---------------- what viaje.gd and game.gd ask of it ----------------

## put up for a trip to `town`; null if the trip has none (back to the title from a town: `how` "menu")
static func abre(tree: SceneTree, town: String, trip: Dictionary):
	cierra()
	var h := String(trip.get("how", ""))
	if not (h in ["bus", "car", "foot"]) or OS.get_cmdline_user_args().has("--sin-mapa-viaje"):
		return null
	var m = load("res://scripts/viaje_mapa.gd").new()
	m.to = town
	m.how = h
	var car: Dictionary = trip.get("car", {})
	if h == "car" and car.has("paint"):
		var rgb := int(car["paint"])
		m.paint = Color(((rgb >> 16) & 255) / 255.0, ((rgb >> 8) & 255) / 255.0, (rgb & 255) / 255.0)
	m.name = "ViajeMapa"
	m.dice = (trip.get("dice", []) as Array).duplicate()
	m._nota = {"to": town, "how": h, "pintado": false, "board": false, "far": 0.0, "gone": false, "dice": m.dice.size()}
	diario.append(m._nota)
	up = m
	tree.root.add_child(m)
	return m

static func hay() -> bool:
	return up != null and is_instance_valid(up) and up._out < 0.0

## the black between the two towns: so much of the road done (viaje.gd, after each of its steps)
static func paso(f: float) -> void:
	if hay():
		up._target = maxf(up._target, f)

## the other town's scene is asked for: its loading board is to come, or the map goes by itself
static func espera() -> void:
	if hay():
		up._waiting = 0

## the game being built gives its loading board's bar and the names of the load's
## steps in their order; true if a trip's map is up and takes them (game.gd then hides its noughts and crosses)
static func sigue(bar, names: Array) -> bool:
	if not hay() or bar == null or not is_instance_valid(bar):
		return false
	up._follow(bar, names)
	return true

static func cierra() -> void:
	if up != null and is_instance_valid(up):
		up.queue_free()
	up = null

# ---------------- the picture ----------------

## Even a short trip gets a line about how you travel and one about where you're headed.
func _road_lines() -> Array:
	var ride: Array = Loc.t("viaje_frases_" + how)
	var town: Array = Loc.t("viaje_frases_" + ("madridejos" if to == "" else to))
	var road: Array = Loc.t("viaje_frases_camino")
	ride.shuffle()
	town.shuffle()
	road.shuffle()
	var lines := []
	for i in maxi(ride.size(), maxi(town.size(), road.size())):
		for group in [ride, town, road]:
			if i < group.size():
				lines.append(group[i])
	return lines

func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS          # (the load pauses everything else for its frames: game.gd _boot_breath)
	_last = Time.get_ticks_msec()
	var a := PackedVector2Array(ROAD)
	if to != "":                                     # (Camuñas is the east end)
		a.reverse()
	_pts = _spline(a, 40)
	_len.resize(_pts.size())
	_len[0] = 0.0
	for i in range(1, _pts.size()):
		_len[i] = _len[i - 1] + _pts[i - 1].distance_to(_pts[i])
	_todo = Control.new()
	_todo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_todo.mouse_filter = Control.MOUSE_FILTER_STOP
	_todo.modulate.a = 0.0
	add_child(_todo)
	_fondo = _layer_of(_draw_fondo)
	_camino = _layer_of(_draw_camino)
	_aspas = Control.new()
	_aspas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aspas.draw.connect(_draw_aspas)
	_todo.add_child(_aspas)
	_coche = Control.new()
	_coche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coche.draw.connect(_draw_coche)
	_todo.add_child(_coche)
	_caption = Label.new()
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.add_theme_font_override("font", MenuS.paint_font())
	_caption.add_theme_color_override("font_color", MUTED)
	if dice.is_empty():
		dice = _road_lines()
		_line_ms = 6500
	_caption.text = String(dice[0])
	_since = Time.get_ticks_msec()
	_todo.add_child(_caption)
	if OS.get_cmdline_user_args().has("--foto-viaje-mapa"):
		_shots = [0.0, 0.5, 0.955]
	_todo.resized.connect(_lay)
	_lay()

func _layer_of(painter: Callable) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(painter)
	_todo.add_child(c)
	return c

func _lay() -> void:
	var s: Vector2 = _todo.size
	if s.x < 8.0 or s.y < 8.0:
		s = Vector2(get_viewport().get_visible_rect().size)
	_k = minf(s.x / DW, s.y / DH)
	_o = (s - Vector2(DW, DH) * _k) * 0.5
	_aspas.position = _o + (MILL + Vector2(0, -38) * MILL_K) * _k
	_aspas.scale = Vector2(_k, _k) * MILL_K
	_caption.add_theme_font_size_override("font_size", int(round(25.0 * _k)))
	_caption.position = _o + Vector2(200, 526) * _k
	_caption.size = Vector2(1000, 44) * _k
	for c in [_fondo, _camino, _aspas, _coche]:
		c.queue_redraw()
	_drawn = -1.0
	_place(0.0)

static func _spline(p: PackedVector2Array, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(p.size() - 1):
		var a: Vector2 = p[maxi(i - 1, 0)]
		var b: Vector2 = p[i]
		var c: Vector2 = p[i + 1]
		var d: Vector2 = p[mini(i + 2, p.size() - 1)]
		for j in range(n):
			var t := float(j) / n
			out.append(0.5 * ((2.0 * b) + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	out.append(p[p.size() - 1])
	return out

## where on the road, and which way it goes there, with so much of it done
func _at(f: float) -> Array:
	var d: float = clampf(f, 0.0, 1.0) * _len[_len.size() - 1]
	for i in range(1, _pts.size()):
		if _len[i] >= d:
			var u: float = (d - _len[i - 1]) / maxf(0.0001, _len[i] - _len[i - 1])
			return [_pts[i - 1].lerp(_pts[i], u), (_pts[i] - _pts[i - 1]).normalized(), i]
	return [_pts[_pts.size() - 1], Vector2.LEFT, _pts.size() - 1]

func _poly(c: Control, pts: Array, fill: Color, edge := true) -> void:
	var a := PackedVector2Array(pts)
	c.draw_colored_polygon(a, fill)
	if edge:
		a.append(a[0])
		c.draw_polyline(a, INK, 1.0, true)

func _box(c: Control, r: Rect2, fill: Color, edge := true) -> void:
	c.draw_rect(r, fill)
	if edge:
		c.draw_rect(r, INK, false, 1.0)

func _words(c: Control, text: String, at: Vector2, px: float, col: Color) -> float:      # (centred on `at`, its top there; its width back)
	var font := MenuS.paint_font()
	var size := int(round(px * _k))
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p: Vector2 = _o + at * _k
	c.draw_string(font, Vector2(p.x - w * 0.5, p.y + font.get_ascent(size)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	return w

func _house(c: Control, x: float, w: float, h: float, wall: Color, skirt := false) -> void:
	_box(c, Rect2(x, -h, w, h), wall)
	_poly(c, [Vector2(x - 3, -h), Vector2(x + w + 3, -h), Vector2(x + w - 2, -h - 8), Vector2(x + 2, -h - 8)], TEJA[0])
	if skirt:
		c.draw_rect(Rect2(x, -5, w, 5), ANIL)
	c.draw_rect(Rect2(x + w * 0.38, -9, w * 0.24, 9), Color("5a4a3a"))
	if w > 20.0:
		c.draw_rect(Rect2(x + 4, -h + 5, 5, 6), Color("5b6f95"))

func _mill(c: Control, sails: bool) -> void:
	_poly(c, [Vector2(-13, 0), Vector2(13, 0), Vector2(10, -34), Vector2(-10, -34)], Color("fbf9f2"))
	_poly(c, [Vector2(-12, -34), Vector2(12, -34), Vector2(0, -50)], Color("3a302a"))
	c.draw_rect(Rect2(-3, -10, 6, 10), Color("5a4a3a"))
	if sails:
		for k in 4:
			var d := Vector2.from_angle(0.35 + k * PI * 0.5)
			c.draw_line(Vector2(0, -38), Vector2(0, -38) + d * 34.0, INK, 2.0)

func _draw_fondo() -> void:
	var c := _fondo
	var s: Vector2 = c.size
	c.draw_rect(Rect2(Vector2.ZERO, s), LIME)
	var sheet := Transform2D(0.0, Vector2(_k, _k), 0.0, _o)
	c.draw_set_transform_matrix(sheet)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# the wall's wear: cracks, and bricks where the lime has come away
	for cr in [[96.0, 70.0, 1.0], [1300.0, 96.0, -1.0], [1010.0, 512.0, 1.0], [1250.0, 300.0, 1.0]]:
		var line := PackedVector2Array([Vector2(cr[0], cr[1])])
		for k in 7:
			var last: Vector2 = line[line.size() - 1]
			line.append(last + Vector2(rng.randf_range(2.0, 9.0) * cr[2] * (1.0 if k % 3 else -1.0), rng.randf_range(8.0, 15.0)))
		c.draw_polyline(line, Color(INK, 0.6), 1.0, true)
		c.draw_line(line[3], line[3] + Vector2(14.0 * cr[2], 9.0), Color(INK, 0.45), 1.0, true)
	for br in [[170.0, 470.0, 3], [1228.0, 150.0, 3], [60.0, 250.0, 2], [1330.0, 505.0, 2]]:
		for r in int(br[2]):
			for q in (3 if (r + int(br[2])) % 2 else 4):
				if rng.randf() < 0.85:
					c.draw_rect(Rect2(br[0] + q * 21.0 + (10.0 if r % 2 else 0.0), br[1] + r * 11.0, 19, 9), [Color("b5523a"), Color("c26245"), Color("a9482f")][rng.randi() % 3])
	# the sierras, far, and Consuegra's mills on them
	c.draw_polyline(_spline(PackedVector2Array([Vector2(120, 176), Vector2(210, 150), Vector2(268, 162), Vector2(330, 138), Vector2(420, 168),
		Vector2(520, 150), Vector2(640, 172), Vector2(760, 148), Vector2(860, 166), Vector2(980, 142), Vector2(1100, 164), Vector2(1260, 150)]), 12),
		Color(MUTED, 0.45), 2.2, true)
	for m in [Vector2(148, 170), Vector2(170, 163), Vector2(193, 156)]:
		c.draw_set_transform_matrix(sheet * Transform2D(0.0, Vector2(0.3, 0.3), 0.0, m))
		_mill(c, true)
	c.draw_set_transform_matrix(sheet)
	# vines in their rows, olives
	var vine := Color("608446")
	for v in [[842.0, 248.0, 6, 11], [150.0, 400.0, 4, 9]]:
		for r in int(v[2]):
			for q in int(v[3]):
				var at := Vector2(v[0] + q * 19.0 + r * 7.5, v[1] + r * 15.0)
				c.draw_polyline(PackedVector2Array([at + Vector2(-4, -4), at, at + Vector2(4, -4)]), vine, 1.7, true)
	rng.seed = 3
	for k in 34:
		var ol := Vector2(rng.randf_range(480.0, 690.0), rng.randf_range(408.0, 520.0))
		if ol.y > 470.0 and ol.x > 610.0:
			continue
		c.draw_line(ol, ol + Vector2(0, 7), INK, 1.2)
		c.draw_circle(ol + Vector2(0, -3), 6.5, Color("93a070"))
		c.draw_arc(ol + Vector2(0, -3), 6.5, 0.0, TAU, 16, Color("4a5438"), 1.0, true)
	# a hill and its mill (its sails turn: _aspas)
	c.draw_arc(Vector2(770, 309.5), 113.5, deg_to_rad(225.0), deg_to_rad(315.0), 24, Color(MUTED, 0.7), 1.6, true)
	c.draw_set_transform_matrix(sheet * Transform2D(0.0, Vector2(MILL_K, MILL_K), 0.0, MILL))
	_mill(c, false)
	# the bull on its hill by the motorway
	c.draw_set_transform_matrix(sheet * Transform2D(0.0, Vector2(0.8, 0.8), 0.0, Vector2(392, 404)))
	var bull := PackedVector2Array()
	for p in BULL:
		bull.append(p + Vector2(0, -70))
	c.draw_colored_polygon(bull, Color("17120f"))
	c.draw_line(Vector2(2, -48), Vector2(-5, -22), Color("17120f"), 1.8, true)
	c.draw_line(Vector2(-8, 1), Vector2(96, 1), Color(INK, 0.45), 1.0)
	# Madridejos: its parish church's brick tower and slate spire
	c.draw_set_transform_matrix(sheet * Transform2D(0.0, Vector2(1.5, 1.5), 0.0, Vector2(296, 292)))
	for h in [[-58.0, 24.0, 20.0], [-32.0, 20.0, 27.0], [14.0, 26.0, 22.0], [42.0, 22.0, 17.0], [-84.0, 20.0, 15.0]]:
		_house(c, h[0], h[1], h[2], Color("efe6d2"))
	_box(c, Rect2(-10, -66, 20, 66), Color("c98a5a"))
	_box(c, Rect2(-12, -70, 24, 6), Color("d79a68"))
	for wy in [-58.0, -44.0]:
		c.draw_rect(Rect2(-4, wy, 8, 9), Color("3a2a22"))
	_poly(c, [Vector2(-10, -70), Vector2(10, -70), Vector2(0, -98)], Color("4a4f5c"))
	c.draw_line(Vector2(0, -98), Vector2(0, -106), INK, 1.0)
	c.draw_line(Vector2(-3, -103), Vector2(3, -103), INK, 1.0)
	# Camuñas: the Reloj, and its houses' añil skirting
	c.draw_set_transform_matrix(sheet * Transform2D(0.0, Vector2(1.55, 1.55), 0.0, Vector2(1124, 446)))
	for h in [[-52.0, 22.0, 18.0], [-28.0, 20.0, 22.0], [14.0, 24.0, 19.0], [40.0, 20.0, 15.0]]:
		_house(c, h[0], h[1], h[2], Color("f3efe4"), true)
	_box(c, Rect2(-9, -54, 18, 54), Color("f6f2e8"))
	c.draw_circle(Vector2(0, -42), 6.0, Color("fffdf6"))
	c.draw_arc(Vector2(0, -42), 6.0, 0.0, TAU, 20, INK, 1.0, true)
	c.draw_line(Vector2(0, -42), Vector2(0, -46), INK, 1.0)
	c.draw_line(Vector2(0, -42), Vector2(3, -41), INK, 1.0)
	_box(c, Rect2(-6, -66, 12, 12), Color("f6f2e8"))
	c.draw_rect(Rect2(-3, -63, 6, 8), Color("3a2a22"))
	_poly(c, [Vector2(-8, -66), Vector2(8, -66), Vector2(0, -76)], TEJA[2])
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	# the añil skirting along the foot of the wall, and the eaves' tiles along its top
	var foot: float = 58.0 * _k
	c.draw_rect(Rect2(0, s.y - foot, s.x, foot), ANIL)
	c.draw_rect(Rect2(0, s.y - foot, s.x, 4.0 * _k), Color("35519a"))
	var n := 0
	var x := 30.0 * _k
	while x < s.x:
		c.draw_rect(Rect2(x + fposmod(n * 37.0, 40.0) * _k, s.y - (30.0 + (n % 3) * 6.0) * _k, 16.0 * _k, 3.0 * _k), Color(0.82, 0.86, 0.96, 0.75))
		x += 118.0 * _k
		n += 1
	n = 0
	x = -6.0 * _k
	while x < s.x + 20.0 * _k:
		var at := Vector2(x + 15.0 * _k, (3.0 + (n % 2) * 2.0) * _k)
		c.draw_circle(at, 16.0 * _k, TEJA[(n * 5 + n / 3) % 4])
		c.draw_arc(at, 16.0 * _k, 0.0, PI, 16, Color("8f3f22"), maxf(1.0, _k), true)
		x += 26.0 * _k
		n += 1
	c.draw_rect(Rect2(0, 0, s.x, 3.0 * _k), Color("8f3f22"))
	# what is written on it
	_words(c, "La Mancha", Vector2(1120, 176), 62.0, Color(MUTED, 0.3))
	_words(c, "Madridejos", Vector2(250, 300), 38.0, INK)
	_words(c, "Camuñas", Vector2(1124, 454), 38.0, INK)
	var w: float = _words(c, String(Loc.t("viaje_mapa_a_" + ("madridejos" if to == "" else to))), Vector2(700, 44), 50.0, INK) / _k
	c.draw_set_transform_matrix(sheet)
	_poly(c, [Vector2(700 - w * 0.5 - 6, 104), Vector2(700 + w * 0.5 + 10, 99), Vector2(700 + w * 0.5 + 4, 106), Vector2(700 - w * 0.5 + 2, 110)], ALMAGRE, false)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_aspas() -> void:
	for k in 4:
		_aspas.draw_set_transform(Vector2.ZERO, k * PI * 0.5, Vector2.ONE)
		_aspas.draw_line(Vector2.ZERO, Vector2(34, 0), INK, 1.6, true)
		_aspas.draw_colored_polygon(PackedVector2Array([Vector2(9, 0), Vector2(34, 0), Vector2(34, 7), Vector2(9, 7)]), Color(MUTED, 0.45))
		_aspas.draw_polyline(PackedVector2Array([Vector2(9, 0), Vector2(34, 0), Vector2(34, 7), Vector2(9, 7), Vector2(9, 0)]), INK, 1.0, true)
	_aspas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## the road: what is left of it in dashes, what is done in a stroke of almagre
func _draw_camino() -> void:
	var c := _camino
	c.draw_set_transform(_o, 0.0, Vector2(_k, _k))
	var here: Array = _at(_shown)
	var i0 := int(here[2])
	var run := PackedVector2Array()
	for i in range(i0, _pts.size()):
		var on: bool = fmod(_len[i], 26.0) < 15.0          # (the dashes keep their place as the coach comes: by the road's length, not from where it is)
		if on:
			run.append(_pts[i])
		if (not on or i == _pts.size() - 1) and run.size() > 0:
			if run.size() > 1:
				c.draw_polyline(run, INK, 3.4, true)
			run = PackedVector2Array()
	if i0 > 1:
		var done: PackedVector2Array = _pts.slice(0, i0)
		done.append(here[0])
		c.draw_polyline(done, ALMAGRE, 6.5, true)
		c.draw_circle(done[0], 3.25, ALMAGRE)
		c.draw_circle(here[0], 3.25, ALMAGRE)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _round(c: Control, r: Rect2, fill: Color, radius: float, border := 0.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(int(radius))
	sb.corner_detail = 6
	sb.anti_aliasing_size = 0.6
	if border > 0.0:
		sb.border_color = INK
		sb.set_border_width_all(int(ceil(border)))
	c.draw_style_box(sb, r)

## what goes along the road, drawn looking to the right with its wheels on y = 0 (the node is turned to look left)
func _draw_coche() -> void:
	var c := _coche
	if how == "foot":                                # (on foot through the gate: where you are, no more)
		c.draw_circle(Vector2(0, -9), 9.0, INK)
		c.draw_circle(Vector2(0, -9), 7.0, ALMAGRE)
		c.draw_circle(Vector2(0, -9), 2.6, LIME)
		return
	var tyre := Color("1c1714")
	if how == "car":
		_round(c, Rect2(-27, -22, 54, 14), paint, 4.0, 1.0)
		_poly(c, [Vector2(-15, -21), Vector2(-9, -33), Vector2(8, -33), Vector2(17, -21)], paint)
		_poly(c, [Vector2(-11, -22), Vector2(-7, -30), Vector2(-1, -30), Vector2(-1, -22)], Color("33485f"), false)
		_poly(c, [Vector2(1, -22), Vector2(1, -30), Vector2(7, -30), Vector2(13, -22)], Color("4a6582"), false)
		for wx in [-16.0, 16.0]:
			c.draw_circle(Vector2(wx, -6), 6.0, tyre)
			c.draw_circle(Vector2(wx, -6), 2.5, Color("a8a39a"))
		return
	_round(c, Rect2(-35, -33, 70, 28), Color("fbf9f2"), 6.0, 1.2)
	c.draw_rect(Rect2(-34, -17, 68, 6), ANIL)
	c.draw_rect(Rect2(-34, -11, 68, 2), ALMAGRE)
	for k in 5:
		_round(c, Rect2(-29.0 + k * 10.0, -29, 8, 9), Color("33485f"), 1.0)
	_poly(c, [Vector2(21, -29), Vector2(32, -29), Vector2(34, -19), Vector2(21, -19)], Color("4a6582"), false)      # (its windscreen)
	for wx in [-21.0, 19.0]:
		c.draw_circle(Vector2(wx, -6), 6.0, tyre)
		c.draw_circle(Vector2(wx, -6), 2.5, Color("a8a39a"))

func _place(t: float) -> void:
	var here: Array = _at(_shown)
	var way: Vector2 = here[1]
	var size: float = _k * (1.15 if how == "bus" else 1.0)
	_coche.position = _o + (here[0] as Vector2) * _k + Vector2(0.0, (sin(t * 9.0) * 0.6 + 2.0) * _k)
	_coche.scale = Vector2(-size if way.x < 0.0 else size, size)
	var climb: float = clampf(atan2(way.y, absf(way.x)), -0.26, 0.26)
	_coche.rotation = 0.0 if how == "foot" else (-climb if way.x < 0.0 else climb)
	_aspas.rotation = t * 0.5
	if absf(_shown - _drawn) > 0.0015:
		_drawn = _shown
		_camino.queue_redraw()

# ---------------- how far along ----------------

func _follow(bar, names: Array) -> void:
	_bar = bar
	_has_bar = true
	_nota["board"] = true
	var of: Dictionary = SECS.get(MapData.town, {})
	_secs.resize(names.size())
	_acc.resize(names.size() + 1)
	var all := 0.0
	for i in names.size():
		_secs[i] = float(of.get(String(names[i]), SECS_STEP))
		all += _secs[i]
	_acc[0] = 0.0
	for i in names.size():
		_acc[i + 1] = _acc[i] + _secs[i] / maxf(0.001, all)
	_done = -1

## of the load itself, 0..1: the steps done, each as long as it takes; and into the one being done, a little at a time
## and never all of it, so that the long ones are not a halt
func _built(now: int) -> float:
	var v: float = clampf(float(_bar.value) / 100.0, 0.0, 1.0)
	var n := _secs.size()
	if n == 0:
		return v
	var at: int = clampi(int(round(v * n)), 0, n)
	if at != _done:
		_done = at
		_step_at = now
	if at >= n:
		return 1.0
	var into: float = 1.0 - exp(-((now - _step_at) / 1000.0) / maxf(0.5, _secs[at] * 0.5))
	return _acc[at] + (_acc[at + 1] - _acc[at]) * 0.85 * into

func _process(_dt: float) -> void:
	var now := Time.get_ticks_msec()
	var dt: float = clampf((now - _last) / 1000.0, 0.0, 0.25)
	_last = now
	if now - _since >= _line_ms:
		_line = (_line + 1) % dice.size()
		_caption.text = String(dice[_line])
		_since = now
	if _out >= 0.0:                                  # going: over the arrival
		_out += dt / FADE_OUT
		_todo.modulate.a = clampf(1.0 - _out, 0.0, 1.0)
		if _out >= 1.0:
			_nota["gone"] = true
			if up == self:
				up = null
			queue_free()
			return
	elif _in < 1.0:
		_in = minf(1.0, _in + dt / FADE_IN)
		_todo.modulate.a = _in
	elif _told < 2:                                  # (opaque, and a frame of it on the screen)
		_told += 1
		if _told == 2:
			_nota["pintado"] = true
			pintado.emit()
	if _has_bar:
		if is_instance_valid(_bar):
			var built: float = _built(now)
			var tail := 0.0
			if built >= 1.0:
				if _tail_at == 0:
					_tail_at = now
				tail = 0.8 * (1.0 - exp(-((now - _tail_at) / 1000.0) / 1.5))
			_target = maxf(_target, BLACK + (1.0 - BLACK - TAIL) * built + TAIL * tail)
		else:                                        # the board is gone: the town is up
			_has_bar = false
			_nota["far"] = _shown
			_target = 1.0
			if _out < 0.0:
				_out = 0.0
	elif _waiting >= 0 and _out < 0.0:
		_waiting += 1
		if _waiting > WAIT_FRAMES:                   # (no board came: nothing is being loaded)
			_out = 0.0
	if fijo >= 0.0:
		_shown = fijo
	elif _target > _shown:
		_shown = minf(_target, _shown + dt * maxf(0.2, (_target - _shown) * 3.0))
	_place(now / 1000.0)
	if not _shots.is_empty() and _told >= 2 and _shown >= float(_shots[0]):
		var k := 3 - _shots.size()
		_shots.pop_front()
		_shoot(k)

func _shoot(k: int) -> void:
	await RenderingServer.frame_post_draw
	var name_of := "madridejos" if to == "" else to
	get_viewport().get_texture().get_image().save_png("res://shots/viaje_mapa_%s_%d.png" % [name_of, k])
