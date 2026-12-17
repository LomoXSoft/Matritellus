extends RefCounted
## Render a press photograph directly from the game world, without HUD or dialogue.
static func shoot(g,eye: Vector3,target: Vector3,fov: float,file: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(552,278)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	g.add_child(view)
	var lens := Camera3D.new()
	view.add_child(lens)
	lens.cull_mask = g.cam.cull_mask
	lens.environment = g.cam.environment
	var print_dots := ColorRect.new()
	print_dots.size = view.size
	var ink := ShaderMaterial.new()
	ink.shader = Shader.new()
	ink.shader.code = """shader_type canvas_item;
		void fragment() {
			vec2 p = mat2(vec2(0.94,0.342),vec2(-0.342,0.94)) * FRAGCOORD.xy;
			vec2 cell = fract(p / 4.0) - 0.5;
			COLOR = vec4(0.18,0.12,0.08,0.16*(1.0-smoothstep(0.12,0.42,length(cell))));
		}"""
	print_dots.material = ink
	view.add_child(print_dots)
	lens.fov = fov
	lens.global_position = eye
	lens.look_at(target)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png("res://shots/%s.png"%file)
	view.queue_free()
