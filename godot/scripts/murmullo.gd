extends Label3D
## Shared by neighbours and their stand-ins in isolated minigame scenes.

func _init() -> void:
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	pixel_size = 0.011
	font_size = 34
	outline_size = 12
	modulate = Color.WHITE
	outline_modulate = Color(0.29, 0.2, 0.14)
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	width = 420

# Close-ups and overhead views share a readable type size. Keep the last
# line above the speaker even when the camera orbits to the edge of the shot.
func follow(camera: Camera3D, anchor: Vector3, bounds: Rect2, pixels := 25.0) -> void:
	var depth := -camera.to_local(anchor).z
	if depth <= camera.near:
		hide()
		return
	var frame := camera.get_viewport().get_visible_rect().size
	var scale_ui := minf(frame.x / 1280.0, frame.y / 720.0)
	if scale_ui <= 0: return
	var unit := 2.0 * depth * tan(deg_to_rad(camera.fov) * 0.5) / frame.y
	pixel_size = unit * scale_ui * pixels / font_size
	var point := camera.unproject_position(anchor)
	var half_width := (width * 0.5 + outline_size) * pixel_size / unit
	point.x = clampf(point.x, bounds.position.x + half_width, bounds.end.x - half_width)
	point.y = clampf(point.y, bounds.position.y, bounds.end.y)
	global_position = camera.project_position(point, depth)
	show()
