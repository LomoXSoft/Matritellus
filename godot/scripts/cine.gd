extends Node
## The 0.3.0 trailer (the user, 1 Dec 2026: "la cámara en modo grúa caminando por la remodelada calle real con NPCs
## andando, hablando, haciendo recados [...] Que se haga notar y se luzca la nueva iluminación [...] acabar el trailer
## con Versión 0.3.0 ya disponible gratis (PC y Android)").
##
## One crane shot down the pedestrian Calle Real with the town running as it always does (Modo Golismeo, the self-test's
## saves), from the golden hour through the red sunset to the blue hour with the lamps lit, rising over the roofs at the
## end; then the end card. tools/cine.py runs it with --grabar and puts the song under the frames:
##   selftest --cine            the shot, as it is recorded
##   selftest --cine --grabar   every frame to logs/cine/frames/ (run with --fixed-fps 60: the shot's own time)
##   selftest --cine --fotos    the same run, a picture every 5 s in logs/cine/ (to look at before recording)
## (Godot's Movie Maker records from the loading screen on and at the project's 1280x720: not used.)

const LENGTH := 76.0              # seconds in all
const RISE := 52.0                # the crane starts going up over the roofs
const CARD := 64.0                # the end card starts fading in
## the clock against the shot's seconds: the golden hour, the red sunset, the lamps full on (lights.gd: from 21.5)
## while the crane still walks the street, and the night over the roofs
## (the golden hour at the top of the street, the red sunset in its middle, and the dusk with Pretil's lamps lit as the
## crane passes them on the east pavement, farola_calle.gd, at about 43, 82, 96 and 116 m; the blue hour over the roofs)
const HOURS := [[0.0, 19.7], [34.0, 20.95], [46.0, 21.35], [60.0, 21.6], [76.0, 21.9]]
const WEST := Vector2(-0.99, -0.13)      # (where the sun goes down, flat: lights it the last of it as the crane rises)
const WALK_H := 3.5               # the crane's height while it walks the street
const FROM := 8.0                 # where along the street it starts, and where it starts rising (metres)
const TO := 128.0
const PEOPLE := 18                # neighbours out for a walk up and down the street
const CORROS := [42.0, 96.0]      # two of them stopped for a word, here along it

var g
var t := 0.0
var fotos := false
var grabar := false
var _frame := 0
var _frames_dir := ""
var _next_foto := 0.0
var _path := PackedVector2Array()
var _cum := PackedFloat32Array()
var _len := 0.0
var _card: CanvasLayer
var _veil: ColorRect
var _logo: TextureRect
var _l1: Label
var _l2: Label
var _l3: Label
var _done := false
var _corros: Array = []           # [d, a, b, started]

func _ready() -> void:
	fotos = OS.get_cmdline_user_args().has("--fotos")
	grabar = OS.get_cmdline_user_args().has("--grabar")
	if grabar:
		_frames_dir = ProjectSettings.globalize_path("res://../logs/cine/frames")
		DirAccess.make_dir_recursive_absolute(_frames_dir)
		for f in DirAccess.get_files_at(_frames_dir):
			DirAccess.remove_absolute(_frames_dir + "/" + f)
	_build_path()
	_build_card()
	if g.player is CollisionObject3D:
		g.player.collision_layer = 0          # (out of the neighbours' way)
	_populate()
	if OS.get_cmdline_user_args().has("--sonda"):
		_sonda()
	print("CINE path %d points, %.1f m" % [_path.size(), _len])

## neighbours on the street: walkers kept to it (the "beat" of game._walker_plan), and two pairs who stop for a word
## (paseos.start_corrillo) as the crane comes up to them
func _populate() -> void:
	var beat := {}
	for r in MapData.roads:
		if String(r.get("n", "")) == "Calle Real" and int(r["k"]) == 2:
			for i in r["p"]:
				beat[int(i)] = true
	var pool: Array = []
	for n in g.npcs:
		if is_instance_valid(n) and n.id == "" and not n.away and not n.still and n.aparte == null and (n.state == "idle" or n.state == "walk"):
			pool.append(n)
	var mid := _at(_len * 0.5)
	pool.sort_custom(func(a, b): return a.p.distance_squared_to(mid) < b.p.distance_squared_to(mid))
	var k := 0
	for n in pool.slice(0, PEOPLE + CORROS.size() * 2):
		var side := 1.0 if k % 2 == 0 else -1.0
		var d: float
		if k < PEOPLE:
			d = FROM + 6.0 + (k + randf() * 0.7) * ((_len - FROM - 6.0) / PEOPLE)
		else:
			var c: int = (k - PEOPLE) / 2
			d = CORROS[c] + (0.0 if k % 2 == 0 else 1.15)
			side = 1.0 if c == 0 else -1.0
		var q := _at(d)
		var fw := (_at(d + 1.0) - q).normalized()
		var sd := Vector2(-fw.y, fw.x)
		n.p = q + sd * side * (randf_range(1.4, 2.6) if k < PEOPLE else 2.7)
		n.home = n.p
		n.walker = k < PEOPLE
		n.beat = beat if k < PEOPLE else {}
		n.wa = -1
		n.wb = -1
		n.wpts = []
		n.wi = 0
		n.wstuck = 0.0
		n.wside = side
		n.state = "idle"
		n.reset_physics_interpolation()
		if k >= PEOPLE and k % 2 == 1:
			_corros.append([d, pool[k - 1], n, false])
		k += 1
	print("CINE %d neighbours on the street, %d corrillos" % [k, _corros.size()])

## the pedestrian Calle Real (the bake's k 2, "paved" 1), from its north end down to the crossroads with Colón and La Palma
func _build_path() -> void:
	for r in MapData.roads:
		if String(r.get("n", "")) == "Calle Real" and int(r["k"]) == 2:
			var p: PackedInt32Array = r["p"]
			for i in range(p.size() - 1, -1, -1):
				_path.append(MapData.nodes[p[i]])
	_cum.append(0.0)
	for i in range(1, _path.size()):
		_cum.append(_cum[i - 1] + _path[i].distance_to(_path[i - 1]))
	_len = _cum[_cum.size() - 1]

## a point d metres along the street, smoothed (each corner rounded over 8 m)
func _at(d: float) -> Vector2:
	var acc := Vector2.ZERO
	var n := 0
	for k in range(-4, 5):
		acc += _raw(d + k * 2.0)
		n += 1
	return acc / n

func _raw(d: float) -> Vector2:
	if _path.size() < 2:
		return Vector2.ZERO
	if d <= 0.0:
		return _path[0] + (_path[1] - _path[0]).normalized() * d
	var i := 1
	while i < _cum.size() - 1 and _cum[i] < d:
		i += 1
	if d > _cum[_cum.size() - 1]:
		var a: Vector2 = _path[_path.size() - 2]
		var b: Vector2 = _path[_path.size() - 1]
		return b + (b - a).normalized() * (d - _cum[_cum.size() - 1])
	var f := (d - _cum[i - 1]) / maxf(0.001, _cum[i] - _cum[i - 1])
	return _path[i - 1].lerp(_path[i], f)

func _build_card() -> void:
	_card = CanvasLayer.new()
	_card.layer = 120
	add_child(_card)
	_veil = ColorRect.new()
	_veil.color = Color(0.03, 0.04, 0.09, 0.0)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(_veil)
	var font := load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	_card.add_child(box)
	_logo = TextureRect.new()
	_logo.texture = load("res://assets/titulo/matritellus.png")      # (the title screen's name; the user: "En vez del escudo que salga el texto del título del juego")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.custom_minimum_size = Vector2(0, 210)
	_logo.modulate.a = 0.0
	box.add_child(_logo)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 26)
	box.add_child(gap)
	_l1 = _label(font, "Versión 0.3.0", 96, Color(1.0, 0.86, 0.55))
	_l2 = _label(font, "ya disponible, gratis", 58, Color(0.97, 0.95, 0.9))
	_l3 = _label(font, "PC y Android", 50, Color(0.75, 0.85, 1.0))
	for l in [_l1, _l2, _l3]:
		box.add_child(l)

func _label(font: Font, text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 4)
	l.modulate.a = 0.0
	return l

static func _hour(at: float) -> float:
	for i in range(HOURS.size() - 1):
		if at <= HOURS[i + 1][0]:
			return lerpf(HOURS[i][1], HOURS[i + 1][1], (at - HOURS[i][0]) / (HOURS[i + 1][0] - HOURS[i][0]))
	return HOURS[HOURS.size() - 1][1]

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

func _process(delta: float) -> void:
	if _done or _path.size() < 2:
		return
	t += delta
	for f in g.flowers:                       # (no saffron, no arrows into the shops, no mission arrows)
		if is_instance_valid(f.get("node")):
			f["node"].visible = false
	if g.entradas != null:
		for m in g.entradas._marks.values():
			if is_instance_valid(m):
				m.visible = false
	if g.marcas != null:
		for m in g.marcas._arrows.values():
			if is_instance_valid(m):
				m.visible = false
	g.set_time(_hour(t))
	g.set_hud_hidden(true)
	g.player.vis.visible = false
	# along the street: slow off the mark, a steady walk, slowing as the crane goes up
	var v := (TO - FROM) / (RISE - 3.0)       # (metres a second in the steady part)
	var d: float
	if t < 6.0:
		d = FROM + v * t * t / 12.0           # (from still to v in 6 s)
	else:
		d = FROM + v * 3.0 + v * (t - 6.0)
	if t > RISE:                              # (and to a stop as it rises)
		var k := minf(t - RISE, 12.0)
		d = FROM + v * 3.0 + v * (RISE - 6.0) + v * (k - k * k / 24.0)
	for c in _corros:
		if not c[3] and d > float(c[0]) - 30.0 and is_instance_valid(c[1]) and is_instance_valid(c[2]):
			c[3] = true
			g.paseos.start_corrillo(c[1], c[2])
	var here := _at(d)
	var ahead := _at(d + 14.0)
	var fwd := (ahead - here).normalized()
	var side := Vector2(-fwd.y, fwd.x)
	# a slow drift from one row of houses to the other, as a crane operator would, the look leaning the other way
	var sway := sin(t * TAU / 26.0) * 0.55
	var pos2 := here + side * sway
	var h := WALK_H + 0.35 * sin(t * TAU / 17.0)
	if t < 9.0:                               # the opening: down from over the eaves to the street
		h = lerpf(7.5, h, _ease(t / 9.0))
	var rise := _ease((t - RISE) / (LENGTH - RISE - 4.0)) if t > RISE else 0.0
	h += rise * 24.0
	var ground := MapData.height(pos2)
	var pos := Vector3(pos2.x, ground + h, pos2.y)
	var look2 := ahead - side * sway * 0.6
	if rise > 0.0:                            # going up, it turns to the sunset over the roofs
		var turn := fwd.lerp(WEST.normalized(), _ease(rise * 1.15)).normalized()
		look2 = look2.lerp(pos2 + turn * 90.0, rise)
	var look_h := lerpf(1.7, h * 0.62, rise)
	if t < 9.0:
		look_h = lerpf(0.4, look_h, _ease(t / 9.0))
	var look := Vector3(look2.x, MapData.height(look2) + look_h, look2.y)
	g.cam_fixed = [pos, look]
	g.cam_pos = pos
	g.cam_look = look
	g.cam.position = pos
	g.cam.look_at(look)
	g.cam.fov = 58.0
	g.cam.reset_physics_interpolation()
	# the player stands behind the crane, unseen, so the town around it stays awake
	g.player.p = _at(maxf(0.0, d - 4.0))
	g.player.sync()
	# the end card
	var c := clampf((t - CARD) / 3.0, 0.0, 1.0)
	_veil.color.a = 0.5 * _ease(c)
	_logo.modulate.a = _ease(c)
	_l1.modulate.a = _ease((t - CARD - 1.2) / 1.5)
	_l2.modulate.a = _ease((t - CARD - 2.2) / 1.5)
	_l3.modulate.a = _ease((t - CARD - 3.0) / 1.5)
	if grabar:
		_grab.call_deferred(_frame)
		_frame += 1
	if fotos and t >= _next_foto:
		_next_foto += 5.0
		_foto.call_deferred()
	if t >= LENGTH:
		_done = true
		_end.call_deferred()

## where the street's lanterns are along the walk, and where the sun is late in the day (to plan the shot)
func _sonda() -> void:
	var row: Array = []
	var d := 0.0
	while d < _len + 10.0:
		var q := _at(d)
		var k := 0
		for sp in g.lights.spots:
			if Vector2(sp.x, sp.z).distance_to(q) < 12.0:
				k += 1
		row.append("%d:%d" % [int(d), k])
		d += 8.0
	print("CINE lanterns within 12 m along the walk (metres:count) ", " ".join(row))
	var fw := (_at(_len) - _at(0.0)).normalized()
	print("CINE the walk heads ", fw)
	for h in [19.6, 20.0, 20.4, 20.8, 21.0]:
		g.set_time(h)
		var to_sun: Vector3 = g.sun.global_basis.z
		print("CINE sun at %.1f: towards %s (flat %s), night %.2f" % [h, to_sun, Vector2(to_sun.x, to_sun.z).normalized(), g.sky_fx.night])

func _foto() -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://../logs/cine")
	DirAccess.make_dir_recursive_absolute(dir)
	var near := 0
	for n in g.npcs:
		if is_instance_valid(n) and n.visible and n.p.distance_to(g.player.p) < 35.0:
			near += 1
	var img := get_viewport().get_texture().get_image()
	img.save_jpg("%s/cine_%02d.jpg" % [dir, int(round(t))], 0.9)
	print("CINE foto t=%.1f clock %.2f, %d people within 35 m" % [t, g.clock, near])
	var L = g.lights
	var lamps := 0
	for sp in L.spots:
		if Vector2(sp.x, sp.z).distance_to(g.player.p) < 30.0:
			lamps += 1
	var lit := 0
	var best := INF
	for l in L._pool:
		if l.visible:
			lit += 1
			best = minf(best, Vector2(l.global_position.x, l.global_position.z).distance_to(g.player.p))
	print("CINE   night %.2f, %d lanterns within 30 m of %s, %d pool lights on (nearest %.1f m, energy %.2f), %d shop lights" % [L.night, lamps, str(g.player.p), lit, best, L._pool[0].light_energy, L._shop.size()])

func _grab(k: int) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg("%s/f_%05d.jpg" % [_frames_dir, k], 0.95)
	if k % 600 == 0:
		print("CINE frame %d (%dx%d)" % [k, img.get_width(), img.get_height()])

func _end() -> void:
	if grabar:
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		print("CINE %d frames" % _frame)
	await get_tree().create_timer(0.1).timeout
	print("CINE OK (0 failed)")
	get_tree().quit(0)
