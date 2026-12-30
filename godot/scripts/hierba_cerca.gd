## Weeds round the camera (the user, 6 Dec 2026, of the fields south of the stream: «Veo que por estas zonas apenas hay
## malas hierbas por defecto», then «Más en todo el campo»: the colour from afar painted in the ground's shader, and
## their bulk close by in this layer, on the computer and the middling phones only -- Optimización's terms).
## One MultiMesh of small tufts within a radius of the camera, on all the open ground matojos.gd lets plants grow on
## (its _ground_ok: no street or its pavement, block of houses, lawn, park, vineyard, water or place built by hand;
## fields and orchards much thinner). The world is cut into blocks of 8 m; each block is worked out once (two tries a metre, kept by a hash
## of the spot and a patchy noise, so they never move nor change) and kept; the buffer is written again only when the
## camera crosses into another block, and the blocks still to work out are done a row of 1 m at a time within a budget a frame (those within 20 m, 12 on a phone, at once after a jump; none new faster than 30 km/h). Off on the Lite, at
## Muy baja, and on a phone below Media (the setting can change while playing). No shadows, nothing to bump into.
extends MultiMeshInstance3D

const BLOCK := 8.0
const RADIUS_PC := 44.0
const RADIUS_PHONE := 30.0
const MAX_PC := 9000           # tufts at most
const MAX_PHONE := 4500
const KEEP := 1500             # blocks kept worked out (the farthest forgotten past that)
const BUDGET_USEC := 2500      # worked out a frame, at most (cut a row of 1 m at a time, so no block is a hitch)
const BUDGET_PHONE := 1500
const FAST := 8.3              # m/s (30 km/h): faster than that (in a car) the blocks ahead first, at half the budget a frame
## (until 9 Dec 2026 none at all: the user, «Matojos: Se les ve hacer pop-up. A veces llego a una zona con el coche y
## llegan segundos después» -- they were only worked out once the car slowed down)
const JUMP_NEAR := 20.0       # after a jump, worked out at once within this (the rest a few a frame)
const JUMP_NEAR_PHONE := 12.0
const ROAD_Y := -0.18          # (world.gd's: the drawn ground lies this far under the physics one)

var _m                         # matojos.gd's node: where plants may grow
var _set                       # the Settings autoload
var _done := {}                # Vector2i (block) -> PackedFloat32Array: its tufts, 16 floats each, in world space
var _at := Vector2i(1 << 30, 1 << 30)
var _want: Array = []          # the blocks round the camera, nearest first
var _missing := 0
# Per-block start times, only for the current buffer. The opaque shader
# uses the spare colour alpha as age, never as surface transparency.
const FADE_SECONDS := 0.38
var _appeared := {}
var _elapsed := 0.0
var _since_upload := 1.0
var _since := 0
var _noise: FastNoiseLite
var _r := RandomNumberGenerator.new()
var _radius := RADIUS_PC
var _budget := BUDGET_USEC
var _jump_near := JUMP_NEAR
var _cur = null                # the block being worked out a row at a time, its next row and its tufts so far
var _cur_i := 0
var _cur_out: Array = []
var _last := Vector3.INF       # the camera a frame ago, and how fast it goes (smoothed)
var _speed := 0.0
var _vel := Vector2.ZERO       # (which way: smoothed, as the speed)
var _dry := -1.0               # what the ground's "hierba_suelo" was last set to
var _max := MAX_PC
var count := 0
var _late: Array = []          # matojos.gd late_places: the sets and places built once the weeds were worked out
var _late_near: Array = []     # ...those round the camera (the ones a tuft is tried against)
var _kids := -1                # how many children the world had when they were last looked for
var _late_t := 0.0             # (seconds since the sets were last measured, out among them)
var _jumped := false          # (the camera has just jumped: into a set, perhaps; they are looked for again)
var _forecast := OS.get_cmdline_user_args().has("--sectores") and not OS.get_cmdline_user_args().has("--sin-hierba-previa")
var _target := Vector2.INF
var _upcoming: Array[Vector2i] = []
var _prepared := {}
var _future_row := 0
var _future_out: Array = []
var _signature := 0.0
var _prepared_hits := 0
var _visual := false
var _other := {}               # extra split-screen cells -> camera centres, in XZ
var _other_cut := false

func snapshot() -> Dictionary:
	return {"enabled": _visual and not _off(), "views": 1 + _other.size(), "wanted": _want.size(),
		"missing": _missing, "tufts": count, "prefetched": _prepared.size(), "hits": _prepared_hits}

# All cameras draw from one buffer and share one generation budget. Replan
# only when a camera changes cell, arrives or leaves, as in single player.
func _update_views(primary: Vector2i) -> bool:
	var game = _m.world.get_parent()
	var cameras = game.get("other_cams") if game != null else null
	_other_cut = false
	if not (cameras is Array) or cameras.is_empty():
		if _other.is_empty():
			return false
		_other.clear()
		return true
	var current := {}
	for cam in cameras:
		if not is_instance_valid(cam) or not cam.is_inside_tree():
			continue
		var centre := Vector2(cam.global_position.x, cam.global_position.z)
		var key := Vector2i((centre / BLOCK).floor())
		if key != primary:
			current[key] = centre
	var changed := current.size() != _other.size() or not _other.has_all(current.keys())
	if changed:
		for cell: Vector2i in current:
			if not _other.has(cell) and not _other.keys().any(func(last): return (cell - last).length_squared() <= 9):
				_other_cut = true
				break
	_other = current
	return changed

## Anticipate only a known town shot. Keep the forecast separate so cancelled
## shots never change the current MultiMesh or its outstanding block count.
func _prepare_shot(stop: int, camera: Vector2) -> void:
	if _m.world.lotes == null or _m.world.lotes.districts == null:
		return
	var eye: Vector3 = _m.world.lotes.districts.destination
	var c := Vector2(eye.x, eye.z)
	if not c.is_finite() or c.length() > 900.0 or c.distance_to(camera) < _radius + _jump_near + BLOCK:
		_target = Vector2.INF
		_prepared.clear()
		return
	if c != _target or _signature != _late_sig():
		_target = c
		_signature = _late_sig()
		_prepared.clear()
		_upcoming.clear()
		_future_row = 0
		_future_out = []
		var centre := Vector2i((c / BLOCK).floor())
		var n := ceili(_jump_near / BLOCK)
		for x in range(-n, n + 1):
			for y in range(-n, n + 1):
				var b := centre + Vector2i(x, y)
				if not _done.has(b) and (Vector2(b) + Vector2.ONE * 0.5).distance_to(c / BLOCK) <= _jump_near / BLOCK:
					_upcoming.append(b)
	if _upcoming.is_empty():
		return
	var current := _late_near
	_late_near = _late
	while not _upcoming.is_empty() and Time.get_ticks_usec() < stop:
		var b: Vector2i = _upcoming.back()
		_row(b, _future_row, _future_out)
		_future_row += 1
		if _future_row == int(BLOCK):
			_prepared[b] = PackedFloat32Array(_future_out)
			_upcoming.pop_back()
			_future_row = 0
			_future_out = []
	_late_near = current

func _late_sig() -> float:
	var sig := 0.0
	for e in _late:
		var r: Rect2 = e[2]
		sig += r.position.x * 0.37 + r.position.y * 0.11 + r.size.x + r.size.y * 3.0
	return sig

static func start(m) -> Node:
	var h = load("res://scripts/hierba_cerca.gd").new()
	h.name = "HierbaCerca"
	h._m = m
	h.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	m.add_child(h)
	return h

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_set = get_node_or_null("/root/Settings")
	if (_m._blocks as Dictionary).is_empty():
		_m._index()                            # (from the cache matojos.gd does not need it, this does)
	var phone := OS.has_feature("mobile")
	var args := OS.get_cmdline_user_args()
	_visual = args.has("--sectores-visuales") and not args.has("--todo") and MapData.town == ""
	if _visual:
		_forecast = not args.has("--sin-hierba-previa") and not args.has("--sin-prediccion")
	_radius = RADIUS_PHONE if phone else RADIUS_PC
	_max = MAX_PHONE if phone else MAX_PC
	_budget = BUDGET_PHONE if phone else BUDGET_USEC
	_jump_near = JUMP_NEAR_PHONE if phone else JUMP_NEAR
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_noise.seed = 77
	_noise.frequency = 1.0 / 16.0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _mesh()
	multimesh = mm
	# The buffer still streams in 8 m squares, but each plant grows in
	# from its own root. No transparent pass or per-frame CPU rebuild.
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform float edge;
uniform float since_upload = 1.0;
void vertex() {
	float d = distance(MODEL_MATRIX[3].xz, CAMERA_POSITION_WORLD.xz);
	float k = 1.0 - smoothstep(edge * 0.57, edge, d);
	VERTEX *= k * smoothstep(0.0, 1.0, COLOR.a + since_upload);
}
void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = OUTPUT_IS_SRGB ? c : c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878);
	ROUGHNESS = 1.0;
}
"""
	mat.set_shader_parameter("edge", _radius - BLOCK * 1.5)
	material_override = mat

## none on the Lite, at Muy baja ("gente" 0), nor on a phone below Media (its "fx" under 2)
func _off() -> bool:
	if _set == null:
		return false
	var d: Dictionary = _set.data
	if bool(_set.lite) or int(d.get("gente", 1)) == 0:
		return true
	return OS.has_feature("mobile") and int(d.get("fx", 2)) < 2

func _process(dt: float) -> void:
	var dry := 0.0 if _set != null and (bool(_set.lite) or int(_set.data.get("gente", 1)) == 0) else 1.0
	if dry != _dry and Engine.has_meta(&"hierba_suelo"):      # (the dry grass in the ground's shader, world.gd's _earth_mat: off at Muy baja and on the Lite)
		_dry = dry
		RenderingServer.global_shader_parameter_set(&"hierba_suelo", dry)
	if _off():
		if visible:
			visible = false
			multimesh.instance_count = 0
			count = 0
			_at = Vector2i(1 << 30, 1 << 30)
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	visible = true
	_elapsed += dt
	if _since_upload < 1.0:
		_since_upload = minf(1.0, _since_upload + dt / FADE_SECONDS)
		(material_override as ShaderMaterial).set_shader_parameter("since_upload",_since_upload)
	var p := cam.global_position
	var k := Vector2i(floori(p.x / BLOCK), floori(p.z / BLOCK))
	var views_changed := _visual and _update_views(k)
	var jump := absi(k.x - _at.x) > 3 or absi(k.y - _at.y) > 3      # (a jump: the game loaded, a rescue, a cut of the camera)
	if jump or _last == Vector3.INF or dt <= 0.0:
		_speed = 0.0
		_vel = Vector2.ZERO
	else:
		_speed = lerpf(_speed, Vector2(p.x - _last.x, p.z - _last.z).length() / dt, 0.15)
		_vel = _vel.lerp(Vector2(p.x - _last.x, p.z - _last.z) / dt, 0.15)
	_last = p
	_late_t += dt
	if _late_t > 2.0 and k == _at and not views_changed and (Vector2(p.x, p.z).length() > 900.0 or (not _other.is_empty() and _other.values().any(func(q): return q.length() > 900.0))):
		_late_t = 0.0
		_kids = -1
		_jumped = false
		_plan(Vector2(p.x, p.z))
	if k != _at or views_changed:
		_at = k
		_jumped = jump or _other_cut
		_plan(Vector2(p.x, p.z))
		# Cosmetic blades can fade in over the next few frames. A sudden
		# camera cut must not force 20 procedural blocks on the same frame.
		if jump and not _visual and _missing > 0:
			var t0 := Time.get_ticks_usec()
			var n := _missing
			for b in _want:                  # (the near ones at once then, as everything else is put up at such a moment;
				if Vector2((b.x + 0.5) * BLOCK, (b.y + 0.5) * BLOCK).distance_to(Vector2(p.x, p.z)) > _jump_near:
					break                        #  the rest a few a frame, as when walking: ~2 ms a block on the PC)
				if not _done.has(b):
					if _prepared.has(b) and _signature == _late_sig():
						_done[b] = _prepared[b]
						_prepared_hits += 1
					else:
						_done[b] = _work(b)
					_missing -= 1
			n -= _missing
			_write(true)
			if OS.is_debug_build():          # (the measure, for the tests; not in the exported game)
				print("hierba cerca: %d blocks at once in %.1f ms, %d tufts so far (at most %d), %d blocks to go" % [n, (Time.get_ticks_usec() - t0) / 1000.0, count, _max, _missing])
	var budget := _budget if _speed < FAST else _budget / 2
	var stop := Time.get_ticks_usec() + budget
	if _forecast and _other.is_empty():
		_prepare_shot(stop - budget / 5, Vector2(p.x, p.z))
	if _missing > 0:                             # (in a car: those ahead first -- _plan --, at half the budget)
		while _missing > 0 and Time.get_ticks_usec() < stop:
			if _cur == null or _done.has(_cur) or not _want.has(_cur):
				_cur = null
				for b in _want:
					if not _done.has(b):
						_cur = b
						break
				if _cur == null:
					_missing = 0
					break
				_cur_i = 0
				_cur_out = []
			_row(_cur, _cur_i, _cur_out)
			_cur_i += 1
			if _cur_i >= int(BLOCK):
				_done[_cur] = PackedFloat32Array(_cur_out)
				_cur = null
				_missing -= 1
		_since += 1
		if _missing <= 0 or _since >= 6:             # (filled in from the near ones out, a few times a second)
			_since = 0
			_write()

## the blocks within reach, nearest first; those not worked out yet are counted
func _plan(c: Vector2) -> void:
	var kids: int = _m.changes                 # (counted as they come and go: matojos.gd)
	if kids != _kids or _jumped:              # (a set built since, or built on, and on every jump: no weeds on its floor, those worked out there before forgotten)
		_kids = kids
		var was := _late_sig()
		_late = _m.late_places(c)
		for other: Vector2 in _other.values():
			if other.length() > 900.0:
				_late = _m.late_places(other)
		if _late_sig() != was:
			_cur = null
			for b in _done.keys():
				var r := Rect2(Vector2(b.x, b.y) * BLOCK, Vector2(BLOCK, BLOCK))
				if _late.any(func(e): return (e[2] as Rect2).intersects(r)):
					_done.erase(b)
	var reach := Rect2(c - Vector2.ONE * (_radius + BLOCK * 2.0), Vector2.ONE * (_radius + BLOCK * 2.0) * 2.0)
	if _other.is_empty():
		_late_near = _late.filter(func(e): return (e[2] as Rect2).intersects(reach))
	else:
		var reaches := [reach]
		for other: Vector2 in _other.values():
			reaches.append(Rect2(other - reach.size * 0.5, reach.size))
		_late_near = _late.filter(func(e):
			for area: Rect2 in reaches:
				if area.intersects(e[2]):
					return true
			return false)
	var n := int(ceil(_radius / BLOCK))
	var list: Array = []
	var ahead := c                             # (in a car: nearest to where it will be in a moment first)
	if _other.is_empty() and _speed >= FAST and _vel.length() > 0.1:
		ahead = c + _vel.normalized() * minf(_speed * 1.2, _radius * 0.6)
	var ranks := {}
	var centres := _other.duplicate()
	centres[_at] = c
	for at: Vector2i in centres:
		var eye: Vector2 = centres[at]
		var goal := ahead if at == _at else eye
		for bx in range(at.x - n, at.x + n + 1):
			for bz in range(at.y - n, at.y + n + 1):
				var mid := Vector2((bx + 0.5) * BLOCK, (bz + 0.5) * BLOCK)
				if mid.distance_to(eye) < _radius + BLOCK * 0.71:
					var cell := Vector2i(bx, bz)
					if _other.is_empty():
						list.append([mid.distance_to(goal), cell])
					else:
						ranks[cell] = minf(ranks.get(cell, INF), mid.distance_to(goal))
	for cell in ranks:
		list.append([ranks[cell], cell])
	list.sort_custom(func(a, b): return a[0] < b[0])
	_want = list.map(func(e): return e[1])
	if _visual and not _prepared.is_empty() and _signature == _late_sig():
		for b in _prepared:
			if _want.has(b) and not _done.has(b):
				_done[b] = _prepared[b]
				_prepared_hits += 1
	_missing = _want.filter(func(b): return not _done.has(b)).size()
	_write(_visual and _jumped)
	if _done.size() > KEEP:                    # (forget the farthest)
		var keep := {}
		for b in _want:
			if _done.has(b):                       # (not those still to work out: fast in a car there are many)
				keep[b] = _done[b]
		_done = keep

## the buffer again, from the blocks within reach, nearest first, up to the most there may be
func _write(immediate := false) -> void:
	var buf := PackedFloat32Array()
	var showing := {}
	var fading := false
	for b in _want:
		var part: PackedFloat32Array = _done.get(b, PackedFloat32Array())
		if (buf.size() + part.size()) / 16 > _max:
			break
		if part.is_empty():
			continue
		var start: float = _elapsed - FADE_SECONDS if immediate else _appeared.get(b,_elapsed)
		showing[b] = start
		var offset := buf.size()
		buf.append_array(part)
		var age := (_elapsed - start) / FADE_SECONDS
		if age < 1.0:
			fading = true
			for i in range(offset+15,buf.size(),16):
				buf[i] = age
	_appeared = showing
	_since_upload = 0.0 if fading else 1.0
	(material_override as ShaderMaterial).set_shader_parameter("since_upload",_since_upload)
	count = buf.size() / 16
	multimesh.instance_count = count
	if count > 0:
		multimesh.buffer = buf

## one block: two tries each metre, at a spot and with a look of its own drawn from the spot (the same every time)
func _work(b: Vector2i) -> PackedFloat32Array:
	var out: Array = []                       # (an Array while it grows: handed on and appended to by _tuft)
	for i in range(int(BLOCK)):
		_row(b, i, out)
	return PackedFloat32Array(out)

const STRAW := [Color(1.0, 0.97, 0.9), Color(0.92, 0.86, 0.72), Color(0.84, 0.79, 0.7)]
const GREEN := [Color(0.82, 0.92, 0.62), Color(0.74, 0.86, 0.58), Color(0.9, 0.94, 0.7)]

## one row of a block (1 m by 8 m), so that the work can be cut between rows
func _row(b: Vector2i, i: int, out: Array) -> void:
	for j in range(int(BLOCK)):
		var gx := b.x * int(BLOCK) + i
		var gz := b.y * int(BLOCK) + j
		_r.seed = hash(Vector3i(gx, gz, 6131))
		for twice in range(2):
			_tuft(out, Vector2(gx + _r.randf(), gz + _r.randf()), STRAW, GREEN)

## one try at a tuft there (the dice already set by the spot)
func _tuft(out: Array, at: Vector2, straw: Array, green: Array) -> void:
	var roll := _r.randf()
	var dens := clampf(0.45 + _noise.get_noise_2d(at.x, at.y) * 0.9, 0.05, 0.9)      # (in patches, with barer stretches between)
	if roll >= dens:
		return
	var thick: float = _m._ground_ok(at)
	if thick < 1.0:
		thick *= 0.5                         # (the ploughed fields and the orchards' earth: barer than matojos.gd has them)
	if thick <= 0.0 or roll >= dens * thick:
		return
	for pl in _late_near:                   # (inside a set or a place built since: a shop's, the house's, the Cavernas)
		if (pl[2] as Rect2).has_point(at):
			var l: Vector3 = (pl[0] as Transform3D) * Vector3(at.x, 0.0, at.y)
			if (pl[1] as Rect2).has_point(Vector2(l.x, l.z)):
				return
	var s := _r.randf_range(0.4, 0.85)
	var turn := _r.randf() * TAU
	var bs := Basis(Vector3.UP, turn).scaled(Vector3(s * _r.randf_range(0.85, 1.25), s * _r.randf_range(0.8, 1.2), s * _r.randf_range(0.85, 1.25)))
	var c: Color = green[_r.randi() % green.size()] if _r.randf() < 0.35 else straw[_r.randi() % straw.size()]
	# Consume the first tuft's draws even on a slab. The second shares its seed.
	if _m.on_hard_surface(at):
		return
	var y: float = MapData.height(at) + ROAD_Y - 0.02
	out.append_array([bs.x.x, bs.y.x, bs.z.x, at.x, bs.x.y, bs.y.y, bs.z.y, y, bs.x.z, bs.y.z, bs.z.z, at.y, c.r, c.g, c.b, 1.0])

## a light tuft: nine blades of two triangles each (matojos.gd's has fifteen of three)
static func _mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var foot := Color(0.33, 0.27, 0.16)
	var tip := Color(0.66, 0.58, 0.36)
	for i in range(9):
		var ang := TAU * i / 9.0 + rng.randf_range(-0.35, 0.35)
		var hgt := rng.randf_range(0.45, 1.0)
		var lean := rng.randf_range(0.2, 0.7)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-d.z, 0.0, d.x) * rng.randf_range(0.06, 0.09)
		var b := d * 0.05
		var m := d * (0.05 + lean * hgt * 0.35) + Vector3(0.0, hgt * 0.5, 0.0)
		var t := d * (0.05 + lean * hgt) + Vector3(0.0, hgt, 0.0)
		var mc := foot.lerp(tip, 0.55)
		for v in [[b - side, foot], [b + side, foot], [m, mc]]:
			st.set_color(v[1])
			st.add_vertex(v[0])
		for v in [[b + side, foot], [t, tip], [m, mc]]:
			st.set_color(v[1])
			st.add_vertex(v[0])
	st.generate_normals()
	return st.commit()
