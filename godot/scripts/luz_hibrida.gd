extends RefCounted
## A faint pool on the street stays behind while the real lights change places.
## Reuse lights.gd's list of standing lanterns. No walk of the whole town or physics queries.

const LOAD_RADIUS := 96.0  # two cells, guaranteed in the 5 x 5 selection
const STEP := 8.0
const RADIUS := 4.2
const SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 tint : source_color;
uniform float power = 0.0;
varying float weight;
void vertex() {
	float d = distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz);
	weight = mix(0.18, 1.0, smoothstep(6.0, 20.0, d)) * (1.0 - smoothstep(44.0, 64.0, d));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float f = max(0.0, 1.0 - dot(p, p));
	ALBEDO = tint * power;
	ALPHA = weight * f * f;
}
"""

var dirty := true
var rebuilds := 0
var _at := Vector2(INF, INF)
var _batch := MultiMeshInstance3D.new()
var _mm := MultiMesh.new()
var _mat := ShaderMaterial.new()
var _fitted := {}
var _decks := -1

func _init(parent: Node3D) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * (2.0 * RADIUS)
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.mesh = plane
	var sh := Shader.new()
	sh.code = SHADER
	_mat.shader = sh
	_batch.name = "LuzSuelo"
	# Slots are reused by unrelated lamps as the player travels.
	_batch.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_batch.visible = false
	_batch.multimesh = _mm
	_batch.material_override = _mat
	_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_batch.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(_batch)

func set_light(on: float, tint: Color, hot: bool) -> void:
	_batch.visible = on > 0.01
	if not _batch.visible:
		dirty = true
		return
	_mat.set_shader_parameter("tint", tint)
	_mat.set_shader_parameter("power", on * (0.18 if hot else 0.13))

## Follow the relief in both axes, with the centre on the walkable surface.
## Do not extrapolate a raised kerb at the edge as a slope across the whole street.
func _fit(p: Vector3) -> Transform3D:
	var c := Vector2(p.x, p.z)
	var dx := Vector2(RADIUS, 0)
	var dz := Vector2(0, RADIUS)
	var sx: float = (MapData.height(c + dx) - MapData.height(c - dx)) / (2.0 * RADIUS)
	var sz: float = (MapData.height(c + dz) - MapData.height(c - dz)) / (2.0 * RADIUS)
	var tilt := Basis(Vector3(1, sx, 0), Vector3.UP, Vector3(0, sz, 1))
	return Transform3D(tilt, Vector3(c.x, MapData.foot(c) + 0.075, c.y))

func sync(around: Vector2, candidates: Array[Vector2], spots: Array) -> void:
	if _decks != MapData.decks.size():
		_decks = MapData.decks.size()
		_fitted.clear()
		dirty = true
	if not dirty and around.distance_squared_to(_at) < STEP * STEP:
		return
	_at = around
	dirty = false
	rebuilds += 1
	# Keep capacity between updates. Only the filled prefix is submitted.
	if _mm.instance_count < candidates.size():
		_mm.instance_count = ceili(candidates.size() / 64.0) * 64
	var n := 0
	for candidate in candidates:
		if candidate.x > LOAD_RADIUS * LOAD_RADIUS:
			continue
		var i := int(candidate.y)
		if not _fitted.has(i):
			_fitted[i] = _fit(spots[i])
		_mm.set_instance_transform(n, _fitted[i])
		n += 1
	_mm.visible_instance_count = n

func count() -> int:
	return maxi(0, _mm.visible_instance_count) if _batch.visible else 0
