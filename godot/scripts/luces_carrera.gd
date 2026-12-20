extends RefCounted
## Xandro and Jonathan share the same two distant landmarks. Each event
## owns its pair, so cancelling one never clears another race's lights.
const Parts = preload("res://scripts/parts.gd")
var current: MeshInstance3D
var upcoming: MeshInstance3D

func create(parent: Node) -> void:
	clear()
	current = Parts.holo_beacon(Color(0.98, 0.76, 0.18, 0.54), 5.2, 34.0, 1.4)
	upcoming = Parts.holo_beacon(Color(0.28, 0.76, 1.0, 0.28), 4.2, 24.0, 0.9)
	current.visible = false
	upcoming.visible = false
	parent.add_child(current)
	parent.add_child(upcoming)

func show_point(points: Array, index: int) -> void:
	if current == null or not is_instance_valid(current):
		return
	if index < points.size():
		var p: Vector2 = points[index]
		var is_finish := (index == points.size() - 1)
		var mat := current.material_override as ShaderMaterial
		var col := Color(0.28, 0.95, 0.36, 0.58) if is_finish else Color(0.98, 0.76, 0.18, 0.54)
		mat.set_shader_parameter("base_color", col)
		current.global_position = MapData.at(p, 17.0)
		current.visible = true
	else:
		current.visible = false
	if index + 1 < points.size():
		upcoming.global_position = MapData.at(points[index + 1], 12.0)
		upcoming.visible = true
	else:
		upcoming.visible = false

func clear() -> void:
	for b in [current, upcoming]:
		if b != null and is_instance_valid(b):
			b.hide()
			b.queue_free()
	current = null
	upcoming = null
