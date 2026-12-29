extends Label3D
## Shared by neighbours and their stand-ins in isolated minigame scenes.

## With the background soft (desenfoque.gd) the words must say how far off they are, or they go soft like the wall behind
## them: a copy of their shape is laid under them in the depth, and they go over it as ever, over everything. (They could
## not do it themselves: letters and outline lie in one plane, and tested one against the other they break up.)
static var soft := false
const SAME := ["text", "font_size", "outline_size", "pixel_size", "width", "autowrap_mode", "horizontal_alignment", "vertical_alignment", "line_spacing", "offset"]
var _under: Label3D

func _enter_tree() -> void:
	add_to_group("murmullos")
	at_depth()

func at_depth() -> void:
	if soft and _under == null:
		_under = Label3D.new()
		_under.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_under.alpha_cut = Label3D.ALPHA_CUT_DISCARD
		add_child(_under)
	elif not soft and _under != null:
		_under.queue_free()
		_under = null
	set_process(soft)
	if soft:
		_process(0.0)

func _process(_dt: float) -> void:
	if _under == null:
		set_process(false)
		return
	_under.visible = modulate.a > 0.5
	for k in SAME:
		var v = get(k)
		if _under.get(k) != v:
			_under.set(k, v)
	_under.modulate = outline_modulate
	_under.outline_modulate = outline_modulate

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
