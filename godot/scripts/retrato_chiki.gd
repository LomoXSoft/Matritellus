extends SubViewport
## Keep the sitter and their outfit frozen while the player flips through styles.
## The two viewports live only while looking at the commission. A purchased
## piece stores the finished print with the furniture, like a small save photo.
const Photo = preload("res://scripts/portrait.gd")
const Art = preload("res://scripts/lienzos.gd")
const SIZE := Vector2i(600,480)
const FRAME := Vector2i(400,320)
var paint := ShaderMaterial.new()
var revision := 0
var finished := false

func setup(look: Dictionary, family: Array = []) -> void:
	size = SIZE
	disable_3d = true
	render_target_update_mode = UPDATE_DISABLED
	var sitter := Photo.viewport(look.duplicate(true),SIZE)
	sitter.transparent_bg = true
	sitter.render_target_update_mode = UPDATE_ONCE
	add_child(sitter)
	var lens := sitter.get_camera_3d()
	var scale_y := float(look.get("scale",1.0))
	lens.look_at_from_position(Vector3(0.82,1.38,4.2)*scale_y,Vector3(0.08,1.24,0)*scale_y)
	if not family.is_empty():
		_group(sitter,lens,family,scale_y)
	var canvas := TextureRect.new()
	canvas.texture = sitter.get_texture()
	paint.shader = preload("res://scripts/retrato_chiki.gdshader")
	paint.set_shader_parameter("fields",Art.picture("estudio_campos" if family.is_empty() else "estudio_familia"))
	paint.set_shader_parameter("variation",randf())
	canvas.material = paint
	add_child(canvas)
	var autograph := TextureRect.new()
	autograph.texture = Art.signature()
	autograph.position = Vector2(498,411)
	add_child(autograph)

# Close ranks for a single sitting. The player keeps their outfit and build,
# even if they later change in the wardrobe. No actors are moved in the town.
func _group(studio: SubViewport,lens: Camera3D,family: Array,tall: float) -> void:
	var player = studio.get_children().filter(func(child): return child is Photo.Chara)[0]
	player.position = Vector3(0,0.17+1.4*(1.0-tall),-0.18)
	for i in 2:
		var actor := Photo.Chara.new()
		studio.add_child(actor)
		actor.setup(family[i].duplicate(true))
		actor.collision_layer = 0
		actor.collision_mask = 0
		var side := 2*i-1
		actor.position = Vector3(side*0.99,-0.05,0.12)
		actor.rotation.y = -side*0.29
	var dog := preload("res://scripts/croqueta.gd").new()
	studio.add_child(dog)
	dog.position = Vector3(0,-0.14,0.53)
	dog.rotation.y = -0.22
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 2.85
	lens.look_at_from_position(Vector3(0,1.56,6),Vector3(0,1.13,0))

func select_style(style: int) -> void:
	revision += 1
	var ticket := revision
	finished = false
	paint.set_shader_parameter("style",style)
	render_target_update_mode = UPDATE_ONCE
	await RenderingServer.frame_post_draw
	if ticket==revision and not is_queued_for_deletion():
		finished = true
		if get_parent() is CanvasItem: get_parent().queue_redraw()

func snapshot() -> String:
	if not finished:
		return ""
	var image := get_texture().get_image()
	if image==null or image.get_size()!=SIZE:
		return ""
	# The weave is useful in the large preview but costly to save as noise.
	image.resize(FRAME.x,FRAME.y,Image.INTERPOLATE_LANCZOS)
	return Marshalls.raw_to_base64(image.save_jpg_to_buffer(0.84))

static func print_of(data: String) -> Texture2D:
	if data.is_empty() or data.length()>1024*1024:
		return null
	var image := Image.new()
	if image.load_jpg_from_buffer(Marshalls.base64_to_raw(data))!=OK or image.get_size()!=FRAME:
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

