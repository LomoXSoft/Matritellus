extends RefCounted
## Only static, range-limited ornaments from validated sites. The scene tree,
## materials, cast shadows, collision shapes and floor scan stay authoritative.
const Parts = preload("res://scripts/parts.gd")
const STEP := 6.0
const PREFETCH := 42.0
const RETAIN := 100.0
const SHADOW_PAD := 24.0

class Piece:
	var mi: MeshInstance3D
	var center: Vector3
	var radius: float
	var bytes: PackedByteArray
	var size: int
	var checksum: int
	var loaded := true

var _pieces: Array[Piece] = []
var _sites := 0
var _raw := 0
var _packed := 0
var _off := 0
var _cold := 0
var _loads := 0
var _drops := 0
var _errors := 0
var _eyes := PackedVector3Array()
var _destination := Vector3.INF
var _draw := -1.0
var _detail := -1.0
var _shadow_axis := Vector3.ZERO
var _shadow_limit := INF
var _extent := 0.0
var _casters := 0
var _peak_us := 0
var _timing := OS.get_cmdline_user_args().has("--timing")

func capture(_step: String, place: Node3D, data: Dictionary, ids: Dictionary) -> void:
	var before := _pieces.size()
	var linked := {}
	for path in data["refs"].values():
		if not path.is_empty():
			linked[path[0]] = true
	for node in place.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.get_child_count() != 0 or mi.get_script() != null or linked.has(mi.get_index()):
			continue
		var mesh := mi.mesh as ArrayMesh
		if mesh == null or not mi.material_override is StandardMaterial3D:
			continue
		if not ids.has(mesh.get_instance_id()) or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		# Parts.thin runs after all sites are published. Avoid reserving
		# compressed storage for pieces which cannot get a finite range.
		var span := mesh.get_aabb().size * mi.global_transform.basis.get_scale().abs()
		if not mi.has_meta("far0") and mi.visibility_range_end == 0.0 and span[span.max_axis_index()] >= 4.0 and (
				not Parts.mid_on or span[span.max_axis_index()] >= Parts.MID_BIG or span.y >= Parts.MID_TALL):
			continue
		if mesh.get_surface_count() != 1 or mesh.get_blend_shape_count() != 0 or mesh.shadow_mesh != null or mesh.surface_get_material(0) != null or mi.get_surface_override_material(0) != null:
			continue
		var box := mi.global_transform * mi.get_aabb()
		var center := box.get_center()
		# MapData._built_mesh can rescan the world on any change of roots.
		# Reject both its midpoint shortcut and its per-triangle candidates.
		var rel := box.position.y - MapData.height(Vector2(center.x, center.z))
		if (rel > -0.4 and rel < 0.3) or MapData._may_touch_ground(box):
			continue
		var record: Dictionary = data["res"][ids[mesh.get_instance_id()]]
		if not record["o"].is_empty() or not (record["a"] is Array) or record["a"].size() != 1:
			continue
		var raw := var_to_bytes([record["s"], record["a"]])
		if raw.size() < 2048:
			continue
		var packed := raw.compress(FileAccess.COMPRESSION_ZSTD)
		if packed.is_empty() or packed.size() >= raw.size():
			continue
		var piece := Piece.new()
		piece.mi = mi
		piece.center = center
		piece.radius = box.size.length() * 0.5 + mi.extra_cull_margin
		_extent = maxf(_extent, center.length())
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_casters += 1
		piece.bytes = packed
		piece.size = raw.size()
		piece.checksum = hash(raw)
		mi.set_meta(&"sitio_aabb", mi.get_aabb())
		_pieces.append(piece)
		_raw += piece.size
		_packed += packed.size()
	if before < _pieces.size():
		_sites += 1
		_eyes.clear()

func _restore(piece: Piece) -> bool:
	var raw := piece.bytes.decompress(piece.size, FileAccess.COMPRESSION_ZSTD)
	if raw.size() != piece.size or hash(raw) != piece.checksum:
		return false
	var saved: Array = bytes_to_var(raw)
	var mesh := ArrayMesh.new()
	for key in saved[0]:
		mesh.set(key, saved[0][key])
	mesh.set("_surfaces", saved[1])
	if mesh.get_surface_count() != 1 or not mesh.get_aabb().is_equal_approx(piece.mi.get_meta(&"sitio_aabb")):
		return false
	piece.mi.mesh = mesh
	piece.loaded = true
	_off -= 1
	_cold -= piece.size
	_loads += 1
	return true

func _cameras(cam: Camera3D, others: Array) -> Array[Camera3D]:
	var out: Array[Camera3D] = [cam]
	for c in others:
		if c != cam and is_instance_valid(c) and c.is_inside_tree():
			out.append(c)
	return out

## All outdoor shadow rays in Madridejos come from the directional sun.
## Enclose the last shadow cascade for every view in one radius, including
## wide corners. Orthographic, unbounded and unknown states keep all casters.
func _shadow_radius(cameras: Array[Camera3D], sun: DirectionalLight3D) -> float:
	if MapData.town != "" or not is_instance_valid(sun) or not sun.is_inside_tree():
		return INF
	var depth := sun.directional_shadow_max_distance
	if depth <= 0.0 or not is_finite(depth) or not sun.shadow_enabled:
		return INF
	var limit := depth
	for c in cameras:
		if c.get_world_3d() != sun.get_world_3d() or c.projection != Camera3D.PROJECTION_PERSPECTIVE:
			return INF
		var size := c.get_viewport().get_visible_rect().size
		if size.x <= 0.0 or size.y <= 0.0:
			return INF
		var origin := c.get_camera_transform().origin
		for corner: Vector2 in [Vector2.ZERO, Vector2(size.x, 0), Vector2(0, size.y), size]:
			var radius := origin.distance_to(c.project_position(corner, depth))
			if not is_finite(radius):
				return INF
			limit = maxf(limit, radius)
	return limit + SHADOW_PAD

func _moved(eyes: PackedVector3Array, destination: Vector3, limit: float, axis: Vector3) -> bool:
	if _eyes.size() != eyes.size() or _destination != destination or Parts.draw != _draw or Parts.detail != _detail:
		return true
	if is_finite(limit) != is_finite(_shadow_limit):
		return true
	for i in eyes.size():
		if eyes[i].distance_squared_to(_eyes[i]) >= STEP * STEP:
			return true
		# Bound the increase in the cylinder and the change in perpendicular
		# distance for every ornament while the sun moves, even at sunset.
		if is_finite(limit) and absf(limit - _shadow_limit) + axis.distance_to(_shadow_axis) * (_extent + eyes[i].length()) >= STEP:
			return true
	return false

func _shadow(p: Piece, eyes: PackedVector3Array, limit: float, axis: Vector3, pad: float) -> bool:
	if p.mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return false
	if not is_finite(limit) or not axis.is_normalized():
		return true
	# Any caster that can affect a point in the sphere around the camera
	# intersects its infinite extrusion parallel to sunlight. No division by
	# elevation or assumed ground height, and no camera yaw dependency.
	var bound := limit + p.radius + pad
	for eye in eyes:
		if (p.center - eye).cross(axis).length_squared() <= bound * bound:
			return true
	return false

func follow(cam: Camera3D, others: Array, destination := Vector3.INF, sun: DirectionalLight3D = null) -> void:
	if _pieces.is_empty() or not is_instance_valid(cam) or not cam.is_inside_tree():
		return
	var start := Time.get_ticks_usec() if _timing else 0
	var cameras := _cameras(cam, others)
	var eyes := PackedVector3Array()
	for c in cameras:
		eyes.append(c.get_camera_transform().origin)
	var shadow_limit := _shadow_radius(cameras, sun)
	var axis := sun.global_basis.z.normalized() if is_finite(shadow_limit) else Vector3.ZERO
	if not _moved(eyes, destination, shadow_limit, axis):
		return
	_eyes = eyes
	_destination = destination
	_shadow_axis = axis
	_shadow_limit = shadow_limit
	_draw = Parts.draw
	_detail = Parts.detail
	var shadow_eyes := eyes.duplicate()
	if destination.is_finite():
		shadow_eyes.append(destination)
	for p in _pieces:
		var mi := p.mi
		if not is_instance_valid(mi):
			continue
		var d2 := p.center.distance_squared_to(destination) if destination.is_finite() else INF
		for eye in eyes:
			d2 = minf(d2, p.center.distance_squared_to(eye))
		var range_end := mi.visibility_range_end
		var pad := RETAIN if p.loaded else PREFETCH
		var limit := range_end + mi.visibility_range_end_margin + pad
		if range_end <= 0.0 or d2 <= limit * limit or _shadow(p, shadow_eyes, shadow_limit, axis, pad):
			if not p.loaded and not _restore(p):
				_errors += 1
				push_error("A site ornament failed to restore at %s" % p.center)
		elif p.loaded:
			mi.mesh = null
			p.loaded = false
			_off += 1
			_cold += p.size
			_drops += 1
	if _timing:
		_peak_us = maxi(_peak_us, Time.get_ticks_usec() - start)

func audit(cam: Camera3D, others: Array = [], sun: DirectionalLight3D = null) -> Dictionary:
	var cameras := _cameras(cam, others)
	var eyes := PackedVector3Array()
	for c in cameras:
		eyes.append(c.get_camera_transform().origin)
	var shadow_limit := _shadow_radius(cameras, sun)
	var axis := sun.global_basis.z.normalized() if is_finite(shadow_limit) else Vector3.ZERO
	var inspected := 0
	var missing := 0
	var invalid := 0
	for p in _pieces:
		var mi := p.mi
		if not is_instance_valid(mi) or not mi.is_inside_tree():
			invalid += 1
			continue
		var local: AABB = mi.get_meta(&"sitio_aabb")
		var actual := (mi.global_transform * local).get_center()
		if not p.center.is_equal_approx(actual) or p.loaded != (mi.mesh != null):
			invalid += 1
		var needed := _shadow(p, eyes, shadow_limit, axis, 0.0)
		for eye in eyes:
			if mi.visibility_range_end <= 0.0 or actual.distance_to(eye) <= mi.visibility_range_end + mi.visibility_range_end_margin:
				needed = true
				break
		if needed:
			inspected += 1
			if mi.mesh == null:
				missing += 1
	return {"inspected": inspected, "missing": missing, "invalid": invalid}

func snapshot() -> Dictionary:
	return {"sites": _sites, "meshes": _pieces.size(), "casters": _casters, "resident": _pieces.size()-_off,
		"total_bytes": _raw, "live_bytes": _raw-_cold, "packed_bytes": _packed,
		"loads": _loads, "drops": _drops, "misses": _errors, "peak_us": _peak_us}

func report() -> void:
	print("sitios-visuales: ", JSON.stringify(snapshot()))
