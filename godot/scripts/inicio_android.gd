extends Node2D
## Keep Android's GL thread available for redraws, including surface changes
## on resume. Game and its scripts must never be a preload of this scene.
const MAIN := "res://main.tscn"
const LOGO := preload("res://assets/intro/lomo_games.png")
var _resources: Script
var _timing := OS.get_cmdline_user_args().has("--timing")
var _frames := 0

func _ready() -> void:
	set_process(false)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _timing:
		print("boot: android shell ", Time.get_ticks_msec())
	# Leave Main::start and present the logo before asking for any Game assets.
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	await get_tree().process_frame
	if _timing:
		print("boot: android first frame ", Time.get_ticks_msec())
	_resources = load("res://scripts/recursos_inicio.gd")
	if ResourceLoader.load_threaded_request(MAIN, "PackedScene") == OK:
		set_process(true)
	else:
		_start.call_deferred(null)

func _draw() -> void:
	var area := get_viewport_rect()
	var center := area.get_center()
	# Match boot_splash/fullsize=false even on high-density phones.
	draw_rect(area, Color.BLACK)
	var size := LOGO.get_size() / get_viewport().get_screen_transform().get_scale()
	draw_texture_rect(LOGO, Rect2(center - size * 0.5, size), false)
	var step := Time.get_ticks_msec() / 190.0
	for i in range(3):
		var alpha := 0.6 + 0.4 * cos((step - i) * TAU / 3.0)
		draw_circle(center + Vector2((i - 1) * 22, 76), 5, Color(1, 1, 1, alpha))

func _process(_delta: float) -> void:
	_frames += 1
	queue_redraw()
	var status := ResourceLoader.load_threaded_get_status(MAIN)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	set_process(false)
	var scene: PackedScene
	if status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		scene = ResourceLoader.load_threaded_get(MAIN) as PackedScene
	if _timing:
		print("boot: android scene loaded ", Time.get_ticks_msec(), " frames ", _frames)
	_start.call_deferred(scene)

func _start(scene: PackedScene) -> void:
	if scene == null:
		push_warning("Retrying main scene after Android background load failure")
		scene = load(MAIN) as PackedScene
	if scene == null or get_tree().change_scene_to_packed(scene) != OK:
		push_error("Could not load main scene")
		get_tree().quit(2)
