extends RefCounted
## An opt-in probe for Godot's Mobile renderer. Never enable the game viewport
## during assembly. A tiny viewport shares World3D, but sees no scene layers.
var view: SubViewport
var pulses := 0
var max_objects := 0
var max_draws := 0
var _next_ms := 0
var _last_frame := -1
var _camera: Camera3D
var aborted := false
var _single := OS.get_cmdline_user_args().has("--pulso-unico")
# Let Mobile prepare material pipelines in small groups as the town grows.
# Keep the original rapid and single-pulse options for comparison.
var _interval_ms := 6500 if OS.get_cmdline_user_args().has("--pulso-programado") else 550

func start(game: Node3D) -> void:
	view = SubViewport.new()
	view.name = "CargaGrafica"
	view.size = Vector2i(16, 16)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.msaa_3d = Viewport.MSAA_DISABLED
	view.positional_shadow_atlas_size = 0
	view.gui_disable_input = true
	view.audio_listener_enable_3d = false
	view.world_3d = game.get_world_3d()
	_camera = Camera3D.new()
	_camera.cull_mask = 0
	_camera.near = 0.05
	_camera.far = 0.15
	_camera.environment = Environment.new()
	_camera.environment.background_mode = Environment.BG_COLOR
	_camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	_camera.environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	view.add_child(_camera)
	game.add_child(view)
	_camera.current = true

func request() -> void:
	if aborted or view == null or (_single and pulses > 0) or Time.get_ticks_msec() < _next_ms:
		return
	if _camera.cull_mask != 0 or view.get_camera_3d() != _camera:
		aborted = true
		return
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_next_ms = Time.get_ticks_msec() + _interval_ms
	_last_frame = Engine.get_process_frames()
	pulses += 1

func check_frame() -> void:
	if view == null or _last_frame < 0 or Engine.get_process_frames() == _last_frame:
		return
	_last_frame = -1
	for kind in [Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_TYPE_SHADOW]:
		max_objects = maxi(max_objects, view.get_render_info(kind, Viewport.RENDER_INFO_OBJECTS_IN_FRAME))
		max_draws = maxi(max_draws, view.get_render_info(kind, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	if max_objects > 0 or max_draws > 0:
		aborted = true

func finish() -> void:
	check_frame()
	if view != null:
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		view.free()
		view = null
		_camera = null
	print("graphics: probe %d requests, max %d objects, %d draws, aborted %s" % [
		pulses, max_objects, max_draws, str(aborted)])
