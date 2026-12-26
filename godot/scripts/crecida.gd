extends Node3D
## When it rains the Amarguillo rises in its bed and the old stream runs again down the three Arroyuelos (the user,
## 24 December 2026: «hacer que, cuando llueva, suba el cauce en el río y se inunde ligeramente esas calles»).
##
## Two kinds of water, one shader. The river's is a flat sheet from bank to bank, row by row over variante_cauce.gd's
## bed: what falls inside the banks is hidden by them, so it needs no edge of its own, and it goes on under the
## bridges, whose ground is not dug. The streets' is a film laid on the relief's own triangles, a few centimetres
## deep, that sinks into the ground at its edges. Each corner of both knows how far it rises (UV2.x) and the shader
## lifts them all by `subida`, 0 to 1, so nothing is built again while the water moves. What is not clear of the
## ground is not drawn (it would flicker with it): the hollows fill first and the water spreads from them.
##
## It reads the game's rain (G.raining) and changes nothing of it. A dry game costs nothing: the meshes are worked out
## on another thread when the first clouds come, minutes before the first drop, and put up a few a frame.
## Nobody's floor changes: people, cars and dogs stand on the street
## and on the river's bed as always, with the water round them; it holds the cars back, they splash, and it is heard.
## hondo(p) says how much of it there is at a spot.

const Parts := preload("res://scripts/parts.gd")
const Cauce := preload("res://scripts/variante_cauce.gd")
const Puente := preload("res://scripts/puente.gd")

const SUBE := 55.0                  # seconds of rain until it is all the way up...
const BAJA := 150.0                 # ...and, once it stops, until it has all gone
const RIO := 1.5                    # how far the river rises over its bed (it is some three metres deep)...
const ACEQUIA := 0.35               # (the ditch by the bypass, a little water of its own)
const ORILLA := 0.95                # ...and never nearer than this to the top of the lower bank (the bridges' slabs)
const BAJO_RIO := 0.18              # (the river's sheet, under its solid bed: the picture lies 12 cm under that)
const HUNDE := 0.06                 # the water waits this far under the ground
const VIEJO := [-44.0, 9.0]           # the old bridge's bed, along its own axis (puente.gd): the map's line runs up to six metres off it
# the streets, down the stream, by the map's own nodes. The first runs from end to end; the second falls into it
const CALLES := [
	[Vector2(1.5, -429.7), Vector2(-19.8, -389.6), Vector2(-58.4, -326.2), Vector2(-97.1, -260.3), Vector2(-124.9, -218.6),
		Vector2(-137.4, -205.3), Vector2(-148.7, -190.7), Vector2(-157.3, -173.7), Vector2(-174.7, -143.0), Vector2(-195.4, -93.9),
		Vector2(-196.8, -90.6), Vector2(-202.4, -78.6), Vector2(-215.6, -53.1), Vector2(-242.9, -2.2), Vector2(-249.3, 6.0),
		Vector2(-255.2, 13.5), Vector2(-260.2, 22.8), Vector2(-271.1, 52.2), Vector2(-277.3, 71.8), Vector2(-278.6, 81.6),
		Vector2(-279.2, 91.3), Vector2(-279.2, 94.8), Vector2(-278.8, 98.3), Vector2(-276.5, 117.3), Vector2(-275.7, 120.9),
		Vector2(-273.9, 125.2), Vector2(-271.2, 130.0), Vector2(-265.9, 146.9), Vector2(-261.8, 162.1), Vector2(-262.1, 181.6),
		Vector2(-270.2, 216.6), Vector2(-276.5, 229.6), Vector2(-277.8, 232.2), Vector2(-283.2, 238.4), Vector2(-289.5, 242.0),
		Vector2(-328.6, 246.3)],
	[Vector2(-201.8, -375.1), Vector2(-166.5, -309.9), Puente.AT + Puente.ALONG * VIEJO[0], Puente.AT + Puente.ALONG * VIEJO[1], Vector2(-136.3, -238.3), Vector2(-124.9, -218.6)]]
const ANCHO := 7.5                  # the streets' width on the map
const PASO := 3.0                   # a row of the film every so many metres
const PERFIL := [[0.0, 1.0], [0.5, 0.94], [0.8, 0.72], [1.0, 0.4]]      # across: how far out (of the half width), how much of the depth
const REMATE := 0.6                 # ...and past the kerb, where it goes into the ground
const LLANO := 0.12                 # how deep on the level, and running down a slope
const CUESTA := 0.045
const HOYO := 0.17                  # ...and where the street makes a hollow
const CELDA := 8.0

## Water by its depth (the user, 25 December 2026: «el corte con el asfalto es demasiado duro» and «un poco más color
## agua me gustaría más, sin perder completamente el marrón»): where it is thin the street shows through it and at its
## edge there is nothing of it left; where it is deep it is a brownish green, with the sky on it the flatter you look.
## UV2 = how far this corner rises, and how far over it the ground is.
const AGUA := "
shader_type spatial;
render_mode depth_draw_never;
uniform float subida = 0.0;
uniform vec3 fondo : source_color = vec3(0.37, 0.315, 0.215);
uniform vec3 claro : source_color = vec3(0.58, 0.525, 0.41);
uniform vec3 cielo : source_color = vec3(0.60, 0.63, 0.63);
uniform float corre = 1.0;
varying float sobre;
float azar(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + ivec2(4096)) * uvec2(1597334677u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334677u;
	return float((h >> 12u) & 4095u) / 4095.0;
}
float nube(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1.0, 0.0)), f.x), mix(azar(i + vec2(0.0, 1.0)), azar(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	VERTEX.y += UV2.x * subida;
	sobre = UV2.x * subida - UV2.y;
}
void fragment() {
	float s = sobre + (nube(UV * 1.1 + 31.0) - 0.5) * 0.022;      // (no ruled edge anywhere)
	if (s < 0.002) {
		discard;
	}
	float t = mod(TIME, 900.0) * corre;
	float a = nube(vec2(UV.x * 1.5, UV.y * 0.34 - t));
	float b = nube(vec2(UV.x * 3.7 + 9.0, UV.y * 0.95 - t * 1.9));
	float veta = smoothstep(0.50, 0.88, a * 0.6 + b * 0.4);
	float ras = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 agua = mix(fondo, claro, clamp(a * 0.45 + veta * 0.5, 0.0, 1.0));
	ALBEDO = mix(agua, cielo, clamp(ras * (0.35 + 0.65 * smoothstep(0.3, 0.75, b)), 0.0, 0.62));
	ALPHA = smoothstep(0.0, 0.05, s) * 0.62 + smoothstep(0.02, 0.12, s) * 0.24 + smoothstep(0.15, 0.8, s) * 0.1
		+ veta * 0.14 * smoothstep(0.01, 0.05, s);
	ALPHA = clamp(ALPHA + ras * 0.2 * smoothstep(0.0, 0.05, s), 0.0, 0.96);
	ROUGHNESS = 0.35;
	SPECULAR = 0.35;
}
"

var G
var subida := 0.0                   # how far up the water is, 0..1
var fuerza := -1.0                  # (the self-test, the pictures: the level to stand at, whatever the weather)
var _foto := -1.0                   # (--crecida=: the level the pictures are taken at)
var listo := false                  # the meshes are there
var piezas := 0
var _task := -1
var _made: Dictionary = {}
var _cola: Array = []               # the meshes still to be put up: [arrays, material]
const DE_UNA := 3                   # ...how many a frame
var _mats: Array[ShaderMaterial] = []
var _calles: Array = []             # [spot, half the width there, how deep at its middle, along], every PASO metres
var _rio: Array = []                # [one bank, the other, level when it is all the way up, bed, whether its run ends there]
var _grid: Dictionary = {}

func _init(game) -> void:
	G = game
	name = "Crecida"
	if "crecida" in G:
		G.crecida = self

func _ready() -> void:
	visible = false
	for a in OS.get_cmdline_user_args():      # (pictures: tools/run_tests.py vistas=... crecida=1)
		if a.begins_with("--crecida="):
			_foto = a.trim_prefix("--crecida=").to_float()
			pon.call_deferred(_foto)

# ---------------- the cars in it, the splashes and the sound (the user, 25 December 2026, of what it did not do:
# «No frena a los coches ni salpica», «No suena») ----------------
const SALPICAN := 3                 # how many cars at once are seen splashing
var _wet: Dictionary = {}           # car -> how deep it goes in
var _look := 0
var _sprays: Array = []
var _run: AudioStreamPlayer         # the water going by
var _wash: AudioStreamPlayer        # a car's wheels through it
var _near_t := 0.0
var _near := 1e9                    # how far you are from the water
var _splash := 0.0                  # how loud the splashing is, 0..1

## what is left of a car's top speed in that much water: a hand's depth takes a third of it, the river nearly all
static func deja(depth: float) -> float:
	return clampf(1.0 - depth * 2.9, 0.16, 1.0)

func _coches() -> Array:
	var out: Array = G.cars.duplicate()
	if G.traffic != null:
		for e in G.traffic.list:
			out.append(e["car"])
	if G.police != null:
		for e in G.police.cops:
			out.append(e["car"])
	if G.xandro != null:                   # (his racers are on no other list: only you would be held back)
		for r in G.xandro._rivals:
			out.append(r["car"])
		out.append(G.xandro._tractor)
		for c in G.xandro._coop_human_cars.values():
			if not c in out:
				out.append(c)
	return out

func _physics_process(_dt: float) -> void:
	if not visible or not listo or G.player == null:
		_wet.clear()
		return
	_look += 1
	if _look % 4 == 0:                     # (which cars are in it: a few times a second is enough)
		_wet.clear()
		for c in _coches():
			if c != null and is_instance_valid(c) and c.visible and not c.freeze and not c.arcade and absf(c.forward_speed()) > 0.5:      # (one standing still has nothing to hold back)
				var d := hondo(c.p)
				if d > 0.015:
					_wet[c] = d
	for c in _wet:
		if is_instance_valid(c) and not c.freeze and not c.airborne():
			var v := Vector3(c.linear_velocity.x, 0.0, c.linear_velocity.z)
			var share := deja(_wet[c])
			# just enough for the engine to pull it to that share of its top speed and no more
			c.apply_central_force(-v * c.mass * _tira(c) * (1.0 - share) / (share * float(c.spec["max"])))

## how hard its engine pulls from a standstill (m/s2)
static func _tira(c) -> float:
	var n := 0
	for w in c.wheels:
		if w.use_as_traction:
			n += 1
	return float(c.spec["acc"]) * maxi(1, n)

var _gota: QuadMesh = null           # a drop of the splashes, with its material
func _hacer_gota() -> void:
	if _gota != null:
		return
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.billboard_keep_scale = true
	var soft := GradientTexture2D.new()          # (a soft round drop: square ones looked like bits of paper)
	soft.width = 32
	soft.height = 32
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(0.5, 0.0)
	soft.gradient = Gradient.new()
	soft.gradient.set_color(0, Color(1, 1, 1, 1))
	soft.gradient.set_color(1, Color(1, 1, 1, 0))
	m.albedo_texture = soft
	_gota = QuadMesh.new()
	_gota.size = Vector2(0.3, 0.3)
	_gota.material = m

func _chorro() -> CPUParticles3D:
	_hacer_gota()
	var swell := Curve.new()                     # small as it leaves the wheel, open as it falls
	swell.add_point(Vector2(0.0, 0.5))
	swell.add_point(Vector2(1.0, 1.0))
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.55, Color(1, 1, 1, 0.85))
	var e := CPUParticles3D.new()
	e.mesh = _gota
	e.amount = 90
	e.lifetime = 0.5
	e.local_coords = false
	e.spread = 11.0
	e.scale_amount_curve = swell
	e.color_ramp = fade
	e.gravity = Vector3(0, -12.0, 0)
	e.scale_amount_min = 0.25
	e.scale_amount_max = 1.7
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	e.color = Color(0.83, 0.82, 0.75, 0.95)
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.emitting = false
	return e

## A bit of each water and a splash in front of the camera, for the few frames behind the loading board in which all
## that the rain brings is drawn for the first time (game.gd _ensaya_lluvia, which takes them away again).
func ensaya(cam: Camera3D) -> Array:
	_materiales()
	var out: Array = []
	for m in _mats:
		var l := _lista()
		var c := []
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			c.append([Vector3(q.x, 0.0, q.y), q, Vector2.ZERO])
		_tri(l, c[0], c[1], c[2])
		_tri(l, c[0], c[2], c[3])
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays(l))
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		G.add_child(mi)
		mi.global_transform = Transform3D(cam.global_basis * Basis(Vector3.RIGHT, PI / 2.0), cam.global_position - cam.global_basis.z * 12.0)      # (its face to the camera)
		out.append(mi)
	var e := _chorro()
	e.preprocess = 0.25                          # (already under way in the first frame)
	e.direction = Vector3.UP
	e.initial_velocity_min = 2.0
	e.initial_velocity_max = 3.0
	G.add_child(e)
	Parts.thin(e)
	e.global_position = cam.global_position - cam.global_basis.z * 12.0
	e.emitting = true
	out.append(e)
	return out

func _salpica() -> void:
	if _sprays.is_empty():
		for k in SALPICAN * 2:                 # (one a side)
			var e := _chorro()
			add_child(e)
			Parts.thin(e)
			Parts.still(e)
			_sprays.append(e)
	var cam := get_viewport().get_camera_3d()
	var eye := cam.global_position if cam != null else Vector3.ZERO
	var close := []
	for c in _wet:
		if is_instance_valid(c) and absf(c.forward_speed()) > 2.5 and not c.airborne() and c.global_position.distance_to(eye) < 60.0:
			close.append([c.global_position.distance_to(eye), c])
	close.sort_custom(func(a, b): return a[0] < b[0])
	_splash = 0.0
	for k in SALPICAN:
		var on := k < close.size()
		if on:
			var c = close[k][1]
			var v: float = absf(c.forward_speed())
			var how := clampf(v / 14.0, 0.2, 1.0) * clampf(0.45 + _wet[c] * 4.0, 0.0, 1.0)
			_splash = maxf(_splash, how * clampf(1.0 - (close[k][0] - 6.0) / 40.0, 0.0, 1.0))
			var ahead: float = signf(c.forward_speed())
			var level: float = MapData.foot(c.p) + float(_wet[c])
			for side in 2:
				var e: CPUParticles3D = _sprays[k * 2 + side]
				var out: Vector3 = c.global_basis.x * (1.0 if side == 0 else -1.0)
				var at: Vector3 = c.global_position + c.global_basis.z * ahead * float(c.spec["len"]) * 0.3 + out * float(c.spec["wid"]) * 0.5
				e.global_position = Vector3(at.x, level, at.z)
				# out and up from the wheel, carried along by the car a little less than it runs: it trails back from it
				var go: Vector3 = out * (1.0 + 1.7 * how) + Vector3.UP * (1.6 + 1.9 * how) + c.global_basis.z * ahead * v * 0.4
				e.direction = go.normalized()
				e.emission_box_extents = Vector3(0.08, 0.02, 0.2)
				e.initial_velocity_min = go.length() * 0.75
				e.initial_velocity_max = go.length() * 1.1
		_sprays[k * 2].emitting = on
		_sprays[k * 2 + 1].emitting = on

func _suena(dt: float) -> void:
	if _run == null:
		_run = _altavoz("arroyo")                # (a real river and real splashes: tools/crecida_son.py)
		_wash = _altavoz("rodada")
	_near_t -= dt
	if _near_t <= 0.0:
		_near_t = 0.4
		_near = _lejos_del_agua(G.player.p if G.in_car == null else G.in_car.p)
	var out: bool = not G.indoors and not G.paused and not G.map_open
	var k := smoothstep(0.25, 1.0, subida)
	_fundir(_run, lerpf(-8.0, -34.0, clampf(_near / 45.0, 0.0, 1.0)) - 14.0 * (1.0 - k) if out and _near < 45.0 and k > 0.0 else -60.0, dt)
	_fundir(_wash, lerpf(-22.0, -4.0, _splash) if out and _splash > 0.03 else -60.0, dt)
	_wash.pitch_scale = 0.85 + 0.35 * _splash

func _altavoz(what: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	var st: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % what)
	st.loop = true
	p.bus = "SFX"
	p.stream = st
	p.volume_db = -60.0
	add_child(p)
	return p

static func _fundir(p: AudioStreamPlayer, db: float, dt: float) -> void:
	p.volume_db = move_toward(p.volume_db, db, 60.0 * dt)
	if p.volume_db > -58.0 and not p.playing:
		p.play()
	elif p.volume_db <= -59.0 and p.playing:
		p.stop()

func _lejos_del_agua(p: Vector2) -> float:
	var best := 1e9
	for i in range(0, _calles.size(), 3):
		best = minf(best, p.distance_squared_to(_calles[i][0]))
	for i in range(0, _rio.size(), 3):
		best = minf(best, p.distance_squared_to((_rio[i][0] + _rio[i][1]) * 0.5))
	return maxf(0.0, sqrt(best) - 4.0)

func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1

func _process(dt: float) -> void:
	if _foto > 0.0:                        # (the pictures' own step puts the weather fair: the rain that brings this water)
		var over := OS.get_cmdline_user_args().has("--escampa")      # (it has just stopped, and the street is still full)
		G.set_rain(not over, 1e9)
		G.rain = 0.0 if over else 1.0
		if G.tormenta != null:
			G.tormenta.cloud = 0.4 if over else 1.0
	if listo and G.player != null and (visible or _run != null and _run.playing):
		_salpica()
		_suena(dt)
	var want := (1.0 if G.raining else 0.0) if fuerza < 0.0 else fuerza
	if not listo:
		_prepara(want > 0.0)
	if subida == want and (want == 0.0 or listo):
		return
	if not listo:
		if want == 0.0:
			subida = 0.0
		return
	if fuerza >= 0.0:
		subida = fuerza
	else:
		if want > 0.0 and subida == 0.0:
			subida = clampf((_lleva() - 20.0) / SUBE, 0.0, 1.0)
		subida = move_toward(subida, want, dt / (SUBE if want > subida else BAJA))
	_nivel()

## how many seconds today's shower has been going (a game loaded in the middle of one finds the water already up): 0 if
## it is not the day's own (game.gd _rain_today: [day, from, to] in hours, two minutes each)
func _lleva() -> float:
	var plan = G.stats.get("lluvia")
	if not (plan is Array) or plan.size() != 3 or int(plan[0]) != int(G.day_n) or G.clock < float(plan[1]) or G.clock >= float(plan[2]):
		return 0.0
	return (G.clock - float(plan[1])) * 120.0

## all of it at once, at that level (the self-test); less than 0 gives it back to the weather
func pon(level: float) -> void:
	fuerza = level
	if not listo:
		if _cola.is_empty():
			if _task < 0:
				_hacer()
			_recoge()
		_coloca(_cola.size())
	if level >= 0.0:
		subida = level
		_nivel()

func _nivel() -> void:
	visible = subida > 0.0
	if not visible:
		for e: CPUParticles3D in _sprays:
			e.emitting = false
	for m in _mats:
		m.set_shader_parameter("subida", smoothstep(0.0, 1.0, subida))

## how many metres of water there are at a spot, over whatever somebody stands on there: 0 on dry ground.
## `suelo`: over the ground itself, whatever bridge there is above it (the steel footbridge asks from its own deck)
func hondo(p: Vector2, suelo := false) -> float:
	if subida <= 0.0 or not listo:
		return 0.0
	var k := smoothstep(0.0, 1.0, subida)
	var best := 0.0
	for e in _grid.get(Vector2i((p / CELDA).floor()), []):
		if e[0] == 0:
			var a: Array = _calles[e[1]]
			var b: Array = _calles[e[1] + 1]
			var ab: Vector2 = b[0] - a[0]
			var f := (p - (a[0] as Vector2)).dot(ab) / ab.length_squared()
			if f < 0.0 or f > 1.0:
				continue
			var off: float = p.distance_to((a[0] as Vector2).lerp(b[0], f)) / lerpf(a[1], b[1], f)
			if off < 1.0:
				best = maxf(best, (HUNDE + lerpf(a[2], b[2], f) * _perfil(off)) * k - HUNDE - (0.0 if suelo else maxf(0.0, MapData.foot(p) - MapData.height(p))))
		else:
			var a: Array = _rio[e[1]]
			var b: Array = _rio[e[1] + 1]
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array([a[0], a[1], b[1], b[0]])):
				var u: Vector2 = ((a[0] + a[1]) as Vector2).direction_to(b[0] + b[1])
				var m: Vector2 = (a[0] + a[1]) * 0.5
				var f := clampf((p - m).dot(u) / maxf(0.1, m.distance_to((b[0] + b[1]) * 0.5)), 0.0, 1.0)
				best = maxf(best, lerpf(lerpf(a[3], a[2], k), lerpf(b[3], b[2], k), f) - MapData.foot(p))
	return best

static func _perfil(off: float) -> float:
	for i in range(1, PERFIL.size()):
		if off <= PERFIL[i][0]:
			return remap(off, PERFIL[i - 1][0], PERFIL[i][0], PERFIL[i - 1][1], PERFIL[i][1])
	return 0.0

# ---------------- the meshes (on another thread: nothing here touches the scene) ----------------
func _hacer() -> void:
	var out := {"rio": [], "calles": [], "filas": [], "puntos": []}
	_hacer_rio(out)
	_hacer_calles(out)
	var grid := {}
	for i in out.puntos.size() - 1:
		if not out.puntos[i][3]:
			_apunta(grid, [0, i], [out.puntos[i][0], out.puntos[i + 1][0]], ANCHO * 0.5)
	for i in out.filas.size() - 1:
		if not out.filas[i][4]:
			_apunta(grid, [1, i], [out.filas[i][0], out.filas[i][1], out.filas[i + 1][0], out.filas[i + 1][1]], 0.0)
	out["grid"] = grid
	_made = out

## The water made ready little by little: worked out on another thread as soon as the sky clouds over (or it rains with
## no warning: asked for by hand, the co-op room), then a few of its meshes put up each frame: not all at once at the
## first drop (Optimización, 25 Dec 2026).
func _prepara(ya: bool) -> void:
	if _cola.is_empty():
		if _task < 0:
			if ya or G.tormenta != null and G.tormenta.cloud > 0.0:
				_task = WorkerThreadPool.add_task(_hacer)
			return
		if not WorkerThreadPool.is_task_completed(_task):
			return
		_recoge()
		return                          # (its first meshes the next frame)
	_coloca(DE_UNA)

func _materiales() -> void:
	if not _mats.is_empty():
		return
	var sh := Shader.new()              # (one for both: made once)
	sh.code = AGUA
	for kind: String in ["rio", "calles"]:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("subida", 0.0)
		m.render_priority = -50                # (before all else that is see-through: the ink outline, the drops, the glass)
		m.set_shader_parameter("corre", 0.55 if kind == "rio" else 0.9)
		_mats.append(m)

## what the other thread worked out (waited for, if it is not done)
func _recoge() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_rio = _made.filas
	_calles = _made.puntos
	_grid = _made.grid
	_materiales()
	for k in 2:
		for a: Array in _made[["rio", "calles"][k]]:
			if not (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
				_cola.append([a, _mats[k]])
	_made = {}

func _coloca(cuantas: int) -> void:
	for n in mini(cuantas, _cola.size()):
		var a: Array = _cola.pop_back()
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a[0])
		var box := mesh.get_aabb()
		box.size.y += RIO + 0.2
		mesh.custom_aabb = box
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = a[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		piezas += 1
	listo = _cola.is_empty()

static func _apunta(grid: Dictionary, what: Array, pts: Array, more: float) -> void:
	var box := Rect2(pts[0], Vector2.ZERO)
	for q: Vector2 in pts:
		box = box.expand(q)
	box = box.grow(more)
	for i in range(floori(box.position.x / CELDA), floori(box.end.x / CELDA) + 1):
		for j in range(floori(box.position.y / CELDA), floori(box.end.y / CELDA) + 1):
			grid.get_or_add(Vector2i(i, j), []).append(what)

static func _lista() -> Array:
	return [PackedVector3Array(), PackedVector2Array(), PackedVector2Array()]

static func _arrays(l: Array) -> Array:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var up := PackedVector3Array()
	up.resize(l[0].size())
	up.fill(Vector3.UP)
	a[Mesh.ARRAY_VERTEX] = l[0]
	a[Mesh.ARRAY_NORMAL] = up
	a[Mesh.ARRAY_TEX_UV] = l[1]
	a[Mesh.ARRAY_TEX_UV2] = l[2]
	return a

## a triangle, seen from above whichever way its corners come: each [spot, uv, uv2]
static func _tri(l: Array, a: Array, b: Array, c: Array) -> void:
	var n: Vector3 = (b[0] - a[0]).cross(c[0] - a[0])
	for q: Array in ([a, b, c] if n.y < 0.0 else [a, c, b]):
		l[0].append(q[0])
		l[1].append(q[1])
		l[2].append(q[2])

func _hacer_rio(out: Dictionary) -> void:
	var rows := []                    # [north bank, south bank, bed, how far it may rise]
	for table in Cauce.tablas():
		for r: Array in Cauce.rows(table):
			var q: PackedVector3Array = r[0]
			var bed := minf(q[3].y, q[4].y)
			rows.append([Vector2(q[0].x, q[0].z), Vector2(q[7].x, q[7].z), bed,
				minf(bed + RIO, minf(q[0].y, MapData.height(Vector2(q[7].x, q[7].z))) - ORILLA), q])      # (the ground itself: the row's own south end goes down into the ditch at its mouth)
	# water does not run uphill, nor stand higher than its lowest bank further up: from the top down, each level is
	# no higher than the one before; then the steps that leaves are softened, always downwards
	for i in range(1, rows.size()):
		rows[i][3] = clampf(rows[i][3], minf(rows[i][2] + 0.25, rows[i - 1][3]), rows[i - 1][3])
	for turn in 2:
		var keep := rows.map(func(r): return r[3])
		for i in range(1, rows.size() - 1):
			rows[i][3] = minf(keep[i], (keep[i - 1] + keep[i] + keep[i + 1]) / 3.0)
	_laminas(out, rows)
	# the ditch by the bypass: a stream of its own, and as far up as the river reaches, the river's level
	var mouth := Cauce.at(Cauce.ACEQUIA_T.back(), (Cauce.ACEQUIA_N[1] + Cauce.ACEQUIA_N[2]) * 0.5)
	var near: Array = rows[0]
	for r: Array in rows:
		if (r[1] as Vector2).distance_squared_to(mouth) < (near[1] as Vector2).distance_squared_to(mouth):
			near = r
	var ditch := []
	for q: PackedVector3Array in Cauce.rows_acequia():
		var bed := minf(q[1].y, q[2].y)
		ditch.append([Vector2(q[0].x, q[0].z), Vector2(q[3].x, q[3].z), bed, maxf(near[3], minf(bed + ACEQUIA, minf(MapData.height(Vector2(q[0].x, q[0].z)), MapData.height(Vector2(q[3].x, q[3].z))) - 0.25)), q])      # (at its head it is hardly dug)
	for i in range(1, ditch.size()):
		ditch[i][3] = minf(ditch[i][3], ditch[i - 1][3])
	_laminas(out, ditch)

## the flat sheet over those rows, down the stream: each [one bank, the other, bed, level, its points from bank to bank]
func _laminas(out: Dictionary, rows: Array) -> void:
	var l := _lista()
	var run := 0.0
	for i in rows.size():
		var r: Array = rows[i]
		out.filas.append([r[0], r[1], r[3], r[2], i == rows.size() - 1])
		if i == rows.size() - 1:
			break
		var s: Array = rows[i + 1]
		var next := run + ((r[0] + r[1]) as Vector2).distance_to(s[0] + s[1]) * 0.5
		var pa: PackedVector3Array = r[4]
		var pb: PackedVector3Array = s[4]
		for j in pa.size() - 1:
			if minf(minf(pa[j].y, pa[j + 1].y) - r[3], minf(pb[j].y, pb[j + 1].y) - s[3]) > 0.3:
				continue                    # (the top of the bank: the water never comes near it)
			var c := []
			for e in [[r, pa, j, run], [r, pa, j + 1, run], [s, pb, j + 1, next], [s, pb, j, next]]:
				var p: Vector3 = e[1][e[2]]
				var low: float = e[0][2] - BAJO_RIO
				c.append([Vector3(p.x, low, p.z), Vector2(p.distance_to(e[1][0]), e[3]), Vector2(e[0][3] - low, p.y - low)])
			_tri(l, c[0], c[1], c[2])
			_tri(l, c[0], c[2], c[3])
		run = next
		if i % 50 == 49 or i == rows.size() - 2:
			out.rio.append(_arrays(l))
			l = _lista()

## how far from the middle of the street the film goes at a node (as the asphalt is drawn)
static func _medio(p: Vector2) -> float:
	var best := 0
	for i in MapData.nodes.size():
		if MapData.nodes[i].distance_squared_to(p) < MapData.nodes[best].distance_squared_to(p):
			best = i
	return minf(ANCHO * 0.5, maxf(1.8, float(MapData.clr[best]) - 0.5))

func _hacer_calles(out: Dictionary) -> void:
	var main: PackedVector2Array = CALLES[0]
	for w in CALLES.size():
		var line: PackedVector2Array = CALLES[w]
		var pts := []                  # [spot, half width, along]
		var run := 0.0
		for i in line.size() - 1:
			var ln := line[i].distance_to(line[i + 1])
			var parts := maxi(1, roundi(ln / PASO))
			var ha := Puente.HW - 0.02 if w == 1 and i in [2, 3] else _medio(line[i])
			var hb := Puente.HW - 0.02 if w == 1 and i in [1, 2] else _medio(line[i + 1])
			for k in parts + (1 if i == line.size() - 2 else 0):
				var f := float(k) / parts
				var p := line[i].lerp(line[i + 1], f)
				pts.append([p, lerpf(ha, hb, f), run + f * ln])
			run += ln
		# how deep: by the slope ten metres up and down of it, by whether it lies in a hollow; nothing at the ends
		var deep := []
		for i in pts.size():
			var a: Array = pts[maxi(0, i - 3)]
			var b: Array = pts[mini(pts.size() - 1, i + 3)]
			var slope: float = absf(MapData.height(a[0]) - MapData.height(b[0])) / maxf(1.0, b[2] - a[2])
			var y := MapData.height(pts[i][0])
			var far := [y, y]
			for k in range(1, 9):
				far[0] = maxf(far[0], MapData.height(pts[maxi(0, i - k)][0]))
				far[1] = maxf(far[1], MapData.height(pts[mini(pts.size() - 1, i + k)][0]))
			var d := lerpf(LLANO, CUESTA, clampf(slope / 0.07, 0.0, 1.0))
			d = lerpf(d, HOYO, clampf((minf(far[0], far[1]) - y) / 0.25, 0.0, 1.0))
			d *= clampf(float(pts[i][2]) / 45.0, 0.0, 1.0)
			if w == 0:
				d *= clampf((run - float(pts[i][2])) / 25.0, 0.0, 1.0)
			else:                                    # (it goes in under the other's water)
				var near := INF
				for k in main.size() - 1:
					near = minf(near, Geometry2D.get_closest_point_to_segment(pts[i][0], main[k], main[k + 1]).distance_to(pts[i][0]))
				d *= clampf((near - 2.0) / 5.0, 0.0, 1.0)
			deep.append(d)
		for turn in 2:
			var keep := deep.duplicate()
			for i in range(1, deep.size() - 1):
				deep[i] = (keep[i - 1] + keep[i] + keep[i + 1]) / 3.0
		var rows := []
		for i in pts.size():
			var u: Vector2 = (pts[maxi(0, i - 1)][0] as Vector2).direction_to(pts[mini(pts.size() - 1, i + 1)][0])
			var n := Vector2(-u.y, u.x)
			var hw: float = pts[i][1]
			var row := []
			for side in [-1, 1]:
				var half := []
				for q: Array in PERFIL:
					half.append([(pts[i][0] as Vector2) + n * side * hw * q[0], side * hw * q[0], HUNDE + float(deep[i]) * q[1]])
				half.append([(pts[i][0] as Vector2) + n * side * (hw + REMATE), side * (hw + REMATE), 0.0])
				if side < 0:
					half.reverse()
					half.pop_back()
				row.append_array(half)
			rows.append(row)
			out.puntos.append([pts[i][0], hw, deep[i], i == pts.size() - 1])
		var l := _lista()
		for i in rows.size() - 1:
			if deep[i] > 0.0 or deep[i + 1] > 0.0:
				for j in rows[i].size() - 1:
					var c := []
					for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
						var v: Array = rows[e[0]][e[1]]
						c.append([v[0], Vector2(v[1], pts[e[0]][2]), Vector2(v[2], HUNDE)])
					_sobre(l, c[0], c[1], c[2])
					_sobre(l, c[0], c[2], c[3])
			if i % 40 == 39 or i == rows.size() - 2:
				out.calles.append(_arrays(l))
				l = _lista()

## a triangle of the film, each corner [spot on the map, uv, uv2], cut on the relief's own triangles so that it lies
## on the ground without coming through it anywhere
func _sobre(l: Array, a: Array, b: Array, c: Array) -> void:
	var tri := PackedVector2Array([a[0], b[0], c[0]])
	var whole := (tri[1] - tri[0]).cross(tri[2] - tri[0])
	if absf(whole) < 0.001:
		return
	if whole < 0.0:
		tri = PackedVector2Array([a[0], c[0], b[0]])
	var g: float = MapData.rg
	var o := Vector2(MapData.rx0, MapData.rz0)
	var lo: Vector2 = ((a[0] as Vector2).min(b[0]).min(c[0]) - o) / g
	var hi: Vector2 = ((a[0] as Vector2).max(b[0]).max(c[0]) - o) / g
	for i in range(floori(lo.x), floori(hi.x) + 1):
		for j in range(floori(lo.y), floori(hi.y) + 1):
			var q := o + Vector2(i, j) * g
			for facet in [PackedVector2Array([q, q + Vector2(g, 0), q + Vector2(g, g)]), PackedVector2Array([q, q + Vector2(g, g), q + Vector2(0, g)])]:
				for piece in Geometry2D.intersect_polygons(tri, facet):
					var v := []
					for p in piece:
						var wb := (p - (a[0] as Vector2)).cross(c[0] - a[0]) / whole
						var wc := ((b[0] - a[0]) as Vector2).cross(p - a[0]) / whole
						var wa := 1.0 - wb - wc
						v.append([MapData.at(p, -HUNDE), a[1] * wa + b[1] * wb + c[1] * wc, a[2] * wa + b[2] * wb + c[2] * wc])
					for k in range(1, v.size() - 1):          # (cut from triangles by triangles: always convex)
						_tri(l, v[0], v[k], v[k + 1])
