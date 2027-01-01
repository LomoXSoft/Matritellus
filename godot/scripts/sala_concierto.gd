extends "res://scripts/muebles_papel.gd"
## Shared ownership of the world, camera, ink and HUD during a live performance.
const LEAVE := Rect2(1096,636,156,61)
var G
var theater
var prior: String
var previous_cam: Camera3D
var ink_parent: Node
var previous_ui := false
var previous_mouse: int
var audio := AudioStreamPlayer.new()
var murmur := AudioStreamPlayer.new()
var elapsed := 0.0

func setup(game) -> void:
	G = game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(audio)
	audio.bus = "Music"
	add_child(murmur)
	murmur.stream = preload("res://assets/navidad/sala.ogg")
	murmur.bus = "SFX"
	murmur.volume_db = -25
	hide()
	resized.connect(queue_redraw)

func _take_stage() -> void:
	prior = G.phase
	previous_cam = G.get_viewport().get_camera_3d()
	ink_parent = G.outline.get_parent()
	previous_ui = G.hud.play_ui.visible
	previous_mouse = Input.mouse_mode
	G.phase = "concierto"
	G._hold_world(true)
	G.dragging = false
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	G.hud.tally_pin("pause",false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	move_to_front()
	show()
	Touch.refresh_activity()

func close() -> void:
	if theater==null: return
	audio.stop()
	audio.stream = null
	murmur.stop()
	G.outline.reparent(ink_parent,false)
	theater.hide()
	theater.queue_free()
	theater = null
	if is_instance_valid(previous_cam): previous_cam.make_current()
	G.phase = prior
	G.hud.play_ui.visible = previous_ui
	G._hold_world(false)
	G._input_lock = 0.3
	Input.mouse_mode = previous_mouse
	hide()
	Touch.refresh_activity()

func _exit_pressed(e: InputEvent,button: Rect2) -> bool:
	if e.is_action_pressed("pause") or e.is_action_pressed("m_back"):
		return true
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION: return false
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return false
		if e is InputEventScreenTouch and e.canceled: return false
		var p := _frame().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		return button.has_point(p)
	return false

func _playhead() -> float:
	# La mezcla de audio avanza por bloques. Interpolar evita escalones en el travelling.
	return audio.get_playback_position()+AudioServer.get_time_since_last_mix()

func _frame() -> Transform2D:
	var k := minf(size.x/1280,size.y/720)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)
