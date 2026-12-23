extends RefCounted
## The Vecino de Honor van shares the Z15 body, physics and cab. The finish
## belongs to this instance only, never to the imported meshes or the paint shop.
const ID := "z15_oro"
const PAINT := 0xefae25
const TOP := 110.0
const BOOST := 155.0

static func spec(base: Dictionary) -> Dictionary:
	var van := base.duplicate()
	van.merge({"name":Loc.t("oro_title"), "max":TOP / 3.6, "acc":8.4,
		"turbo":{"max":BOOST / TOP, "acc":1.8}, "colors":[PAINT]},true)
	return van

static var _gold: ShaderMaterial
static var _plate: StandardMaterial3D

static func gold() -> ShaderMaterial:
	if not _gold:
		_gold = ShaderMaterial.new()
		_gold.shader = Shader.new()
		# A broad horizon reflection even in the garage's skyless preview.
		# Actual lighting, shadows and specular highlights come from the scene.
		_gold.shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 local_pos;
void vertex() { local_pos = VERTEX; }
void fragment() {
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW,NORMAL),0.0)).xyz;
	float h = r.y + 0.12*r.x + 0.09*r.z + 0.07*sin(3.0*local_pos.y+local_pos.z);
	float sky = smoothstep(-0.15,0.12,h);
	float band = 1.0-smoothstep(0.0,0.15,abs(h-0.18));
	vec3 coat = mix(vec3(0.65,0.245,0.023),vec3(1.0,0.64,0.085),sky);
	coat = mix(coat,vec3(1.0,0.89,0.46),band*0.83);
	ALBEDO = OUTPUT_IS_SRGB ? pow(coat,vec3(0.4545)) : coat;
	METALLIC = 0.48;
	ROUGHNESS = 0.24;
}
"""
	return _gold

# The star from the Vecino de Honor medal, in relief on the driver-facing side.
static var _star: ArrayMesh

static func honor_star() -> MeshInstance3D:
	if not _star:
		var face := SurfaceTool.new()
		face.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 10:
			face.add_vertex(Vector3(0,0,-0.0032))
			for j in range(i,i+2):
				var angle := TAU*j/10.0
				var radius := 1.0 if j%2==0 else 0.42
				face.add_vertex(Vector3(sin(angle)*0.007*radius,cos(angle)*0.009*radius,-0.0023))
		face.generate_normals()
		_star = face.commit()
	var star := MeshInstance3D.new()
	star.name = "HonorStar"
	star.mesh = _star
	star.material_override = gold()
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return star

static func _number_plate() -> StandardMaterial3D:
	if _plate:
		return _plate
	var img := Image.create(192,44,false,Image.FORMAT_RGBA8)
	img.fill(Color("13151a"))
	img.fill_rect(Rect2i(2,2,188,40),Color("fff9df"))
	img.fill_rect(Rect2i(2,2,16,40),Color("183577"))
	img.fill_rect(Rect2i(7,9,6,6),Color("ffd441"))
	var glyphs := {"O":[14,17,17,17,17,17,14], "R":[30,17,17,30,20,18,17],
		"-":[0,0,0,14,0,0,0], "0":[14,17,19,21,25,17,14], "1":[4,12,4,4,4,4,14]}
	var text := "ORO-001"
	for i in text.length():
		for y in 7:
			for x in 5:
				if glyphs[text[i]][y] & (16 >> x):
					img.fill_rect(Rect2i(22+i*24+4*x,8+y*4,4,4),Color("12141a"))
	img.generate_mipmaps()
	_plate = StandardMaterial3D.new()
	_plate.albedo_texture = ImageTexture.create_from_image(img)
	_plate.roughness = 0.44
	return _plate

static func dress(model: Node3D) -> void:
	var upholstery := StandardMaterial3D.new()
	upholstery.albedo_color = Color("201e23")
	upholstery.roughness = 0.82
	var hub := CylinderMesh.new()
	hub.top_radius = 0.058
	hub.bottom_radius = 0.058
	hub.height = 0.022
	hub.radial_segments = 12
	hub.material = upholstery
	for part in model.get_children():
		if not part is MeshInstance3D:
			continue
		var wheel := String(part.name).begins_with("wheel_")
		for i in part.mesh.get_surface_count():
			var mat: Material = part.mesh.surface_get_material(i)
			if not mat:
				continue
			var key := mat.resource_name
			if (wheel and key=="Color_M00") or key in ["M_0136_Charcoal","Charcoal","Metal_Aluminum_Anodized"]:
				part.set_surface_override_material(i,gold())
			elif key in ["Material_14","Material_1","Color_007_8","Color_007_9"]:
				part.set_surface_override_material(i,upholstery)
		if wheel:
			var cap := MeshInstance3D.new()
			cap.mesh = hub
			var centre: Vector3 = part.position + Vector3(signf(part.position.x)*0.077,0,0)
			cap.transform = part.transform.affine_inverse() * Transform3D(Basis(Vector3.FORWARD,PI*0.5),centre)
			cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.add_child(cap)
	# Front centre and the right rear door of sk/z15.
	for rear in [false,true]:
		var plate := MeshInstance3D.new()
		plate.name = "ORO-001-rear" if rear else "ORO-001-front"
		var face := QuadMesh.new()
		face.size = Vector2(0.37,0.089) if rear else Vector2(0.39,0.091)
		plate.mesh = face
		plate.material_override = _number_plate()
		plate.position = Vector3(0.343,0.79,-2.097) if rear else Vector3(0,0.497,2.156)
		plate.rotation.y = PI if rear else 0.0
		plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.add_child(plate)
