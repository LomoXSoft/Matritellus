extends Node3D
## The water tower and the Osborne bull seen from afar on a phone's Baja and Media (Optimización, 11 Dec 2026). Those
## draw the town only to 300 m, with a fog from 160 m (game.gd apply_graphics, "techo"), and both were made to be seen
## from far off (Sistemas). The user, 11 Dec 2026, "Pintar siluetas": as the castle and the mills of the hills
## (sierras.gd), a plain stand-in of each, in its own colours with its own haze, never in the fog. Past SWAP metres from
## the camera the real one is hidden and the stand-in drawn where it stands; past NEAR the shader brings each corner of
## it in along its own line from the eye to NEAR (on the screen the same, only nearer), so the 300 m ceiling does not
## cut it and whatever stands nearer still hides it. The real ones come back as soon as the ceiling is off.

const SWAP := 175.0          # (the fog begins at 160: here the real one is nearly clear, and the stand-in lightly hazed)
const NEAR := 255.0          # (the ceiling is 300, and a phone's clouds are drawn from 259: sky.gd set_near)
const HAZE_K := 0.0006       # its haze, 1 - exp(-k * metres): a quarter at 500 m, nearly half at 1 km
const TORRE_AT := Vector2(-974.0, 2011.05)       # torreagua.gd WHERE
const TORRE_TURN := 6.0
const BLANCO := Color(1.0, 0.985, 0.95)
const TEJA := Color(0.6, 0.35, 0.26)
const HORMIGON := Color(0.8, 0.76, 0.66)

const SHADER := "
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 haze : source_color;
uniform vec3 sun_dir = vec3(0.4, 0.8, 0.3);
uniform float night = 0.0;
uniform float near = 255.0;
uniform float haze_k = 0.0006;
varying float v_far;
varying float v_shade;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 to = w - eye;
	float d = length(to);
	v_far = d;
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_shade = 0.62 + 0.38 * abs(dot(n, normalize(sun_dir)));
	if (d > near) {
		w = eye + to * (near / d);
	}
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}

void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)) * v_shade * (1.0 - 0.85 * night);
	ALBEDO = mix(c, haze, clamp(1.0 - exp(-haze_k * v_far), 0.0, 0.9));
}
"

var G
var on := false
var _mat: ShaderMaterial
var _parts := []             # [stand-in, the real node, its middle on the map]
var _t := 0.0

func _build() -> void:
	if _mat != null or G.world == null:
		return
	_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SHADER
	_mat.shader = sh
	_mat.set_shader_parameter("near", NEAR)
	_mat.set_shader_parameter("haze_k", HAZE_K)
	var torre_real = G.world.get("torre_agua") if G.world != null else null
	if torre_real != null:
		_parts.append([_stand_in(_torre()), torre_real, TORRE_AT])
	var toro_real := G.world.get_node_or_null("ToroOsborne") as Node3D if G.world != null else null
	var toro := _toro()
	if toro_real != null and toro != null:
		_parts.append([_stand_in(toro), toro_real, ToroS.WHERE])

const ToroS = preload("res://scripts/toro.gd")

func _stand_in(m: ArrayMesh) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	m.custom_aabb = AABB(Vector3(-1e5, -1e5, -1e5), Vector3(2e5, 2e5, 2e5))       # (never culled: the shader puts it)
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	add_child(mi)
	return mi

## game.gd apply_graphics: on with the phone's ceiling, off without it
func set_on(game, v: bool) -> void:
	G = game
	if v:
		_build()
	on = v
	_t = 0.0
	if not on:
		for p in _parts:
			(p[0] as Node3D).visible = false
			(p[1] as Node3D).visible = true

func _process(dt: float) -> void:
	if not on or _parts.is_empty():
		return
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.2
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var e := cam.global_position
	for p in _parts:
		var far: bool = Vector2(e.x, e.z).distance_to(p[2]) > SWAP
		(p[0] as Node3D).visible = far
		(p[1] as Node3D).visible = not far
	if G.sierras != null and G.sierras.get("_hito_mat") != null:
		var hm: ShaderMaterial = G.sierras._hito_mat
		_mat.set_shader_parameter("haze", hm.get_shader_parameter("haze"))
		_mat.set_shader_parameter("night", hm.get_shader_parameter("night"))
	if G.sun != null:
		_mat.set_shader_parameter("sun_dir", G.sun.global_transform.basis.z)

## the tower: eight sides, its shaft, the flare, the tank, the roof; the painted bands; the round tank beside it
func _torre() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := MapData.height(TORRE_AT)
	var o := Vector3(TORRE_AT.x, g, TORRE_AT.y)
	var turn := deg_to_rad(TORRE_TURN + 22.5)
	var k := 1.0 / cos(PI / 8.0)                 # (to a corner from the middle of a face)
	var rings := [[-1.0, 3.0, BLANCO], [3.7, 3.0, TEJA], [4.1, 3.0, BLANCO], [8.8, 3.0, TEJA], [9.2, 3.0, BLANCO],
		[13.7, 3.0, TEJA], [14.1, 3.0, BLANCO], [17.4, 3.0, BLANCO], [19.6, 3.95, TEJA], [20.0, 3.95, BLANCO],
		[23.8, 3.95, TEJA], [24.2, 3.95, TEJA], [25.5, 0.2, TEJA]]
	for r in range(rings.size() - 1):
		var a: Array = rings[r]
		var b: Array = rings[r + 1]
		for s in range(8):
			var t0 := turn + s * PI / 4.0
			var t1 := t0 + PI / 4.0
			var p := [Vector3(sin(t0), 0, -cos(t0)), Vector3(sin(t1), 0, -cos(t1))]
			var n: Vector3 = (p[0] + p[1]).normalized()
			var q := [o + p[0] * a[1] * k + Vector3.UP * a[0], o + p[1] * a[1] * k + Vector3.UP * a[0],
				o + p[1] * b[1] * k + Vector3.UP * b[0], o + p[0] * b[1] * k + Vector3.UP * b[0]]
			_quad(st, q, n, a[2])
	# the round tank (torreagua.gd TANK_AT, TANK_R, TANK_H), the tower turned as it is
	var bs := Basis(Vector3.UP, -deg_to_rad(TORRE_TURN))
	var c := o + bs * Vector3(2.0, 0.0, -20.65)
	c.y = MapData.height(Vector2(c.x, c.z))
	for s in range(12):
		var t0 := s * TAU / 12.0
		var t1 := t0 + TAU / 12.0
		var p0 := Vector3(sin(t0), 0, cos(t0))
		var p1 := Vector3(sin(t1), 0, cos(t1))
		_quad(st, [c + p0 * 10.0 + Vector3.DOWN, c + p1 * 10.0 + Vector3.DOWN, c + p1 * 10.0 + Vector3.UP * 3.9,
			c + p0 * 10.0 + Vector3.UP * 3.9], (p0 + p1).normalized(), HORMIGON)
		st.set_color(HORMIGON.darkened(0.1))
		st.set_normal(Vector3.UP)
		for v in [c + Vector3.UP * 3.9, c + p0 * 10.0 + Vector3.UP * 3.9, c + p1 * 10.0 + Vector3.UP * 3.9]:
			st.add_vertex(v)
	return st.commit()

## the bull: its black sheet from data/toro.json, where toro.gd stands it, and the clay bank under it
func _toro() -> ArrayMesh:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/toro.json"))
	if data == null:
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ground := MapData.height(ToroS.WHERE)
	var h := deg_to_rad(ToroS.HEAD + 180.0)
	var ax := Vector3(sin(h), 0.0, -cos(h))
	var side := ax.cross(Vector3.UP)
	var w: float = data["width"]
	var o := Vector3(ToroS.WHERE.x, ground + ToroS.BANK_HIGH + ToroS.LIFT, ToroS.WHERE.y) - ax * (w / 2.0)
	var poly := PackedVector2Array()
	for q in data["outline"]:
		poly.append(Vector2(float(q[0]), float(q[1])))
	var tri := Geometry2D.triangulate_polygon(poly)
	st.set_color(Color.from_rgba8(0x14, 0x14, 0x14).lerp(Color(0.3, 0.3, 0.3), 0.15))
	st.set_normal(side)
	for i in tri:
		st.add_vertex(o + ax * poly[i].x + Vector3.UP * poly[i].y)
	# the bank: a clay mound, its top grass (toro.gd BANK_*)
	var m := Vector3(ToroS.WHERE.x, ground, ToroS.WHERE.y)
	var low := [m - ax * ToroS.BANK_LONG - side * ToroS.BANK_WIDE, m + ax * ToroS.BANK_LONG - side * ToroS.BANK_WIDE,
		m + ax * ToroS.BANK_LONG + side * ToroS.BANK_WIDE, m - ax * ToroS.BANK_LONG + side * ToroS.BANK_WIDE]
	var up := Vector3.UP * ToroS.BANK_HIGH
	var top := [m - ax * (ToroS.BANK_LONG - 8.0) - side * (ToroS.BANK_WIDE - 8.0) + up, m + ax * (ToroS.BANK_LONG - 8.0) - side * (ToroS.BANK_WIDE - 8.0) + up,
		m + ax * (ToroS.BANK_LONG - 8.0) + side * (ToroS.BANK_WIDE - 8.0) + up, m - ax * (ToroS.BANK_LONG - 8.0) + side * (ToroS.BANK_WIDE - 8.0) + up]
	var clay := Color.from_rgba8(0xb0, 0x6a, 0x44)
	for i in range(4):
		var j := (i + 1) % 4
		var n: Vector3 = ((low[i] + low[j]) / 2.0 - m).normalized() + Vector3.UP * 0.6
		_quad(st, [low[i] + Vector3.DOWN, low[j] + Vector3.DOWN, top[j], top[i]], n.normalized(), clay)
	_quad(st, top, Vector3.UP, Color.from_rgba8(0xb6, 0xa3, 0x6c))
	return st.commit()

static func _quad(st: SurfaceTool, q: Array, n: Vector3, c: Color) -> void:
	st.set_color(c)
	st.set_normal(n)
	for i in [0, 1, 2, 0, 2, 3]:
		st.add_vertex(q[i])
