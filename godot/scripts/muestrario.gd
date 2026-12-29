extends Node3D
## Every kind of material there is in the town, shown for a moment as a tiny tile before the camera, with the sun
## and its shadow on it: the first time shadows are put on, a phone has to make every shader again, and it made them
## while you drove, a second or two at a time (Optimización, 27 Dec 2026). To be used under a board, with the game held.
## Nothing of the game is touched: the tiles hang from the camera and go when it is done.

const MOST := 24                                 # materials in one picture; how many go in depends on how long the last ones took
const LAYER := 1 << 18                           # drawn alone, without the town (siesta.gd)
const WALKS := 40
const ROW := 24
const SIDE := 0.05                               # metres, eight in front of the camera

var left := 0                                    # tiles not shown, for want of time
var kinds := 0                                   # how many there were (the self-test)
var took := 0                                    # milliseconds
var worst := 0
var parts := ""                                  # what took how long, in milliseconds (the test)

## what makes two materials of the engine's own need the same shader: everything in them but colours, numbers and pictures
static func key_of(m: Material) -> String:
	if m is ShaderMaterial:
		return "" if m.shader == null else "s%d" % m.shader.get_rid().get_id()
	if not (m is BaseMaterial3D):
		return ""
	var b := m as BaseMaterial3D
	var k := "b"
	for p in ["transparency", "blend_mode", "cull_mode", "depth_draw_mode", "no_depth_test", "shading_mode", "diffuse_mode",
			"specular_mode", "disable_ambient_light", "disable_receive_shadows", "disable_fog", "vertex_color_use_as_albedo",
			"vertex_color_is_srgb", "albedo_texture_force_srgb", "metallic_texture_channel", "roughness_texture_channel",
			"emission_enabled", "emission_operator", "emission_on_uv2", "normal_enabled", "rim_enabled", "clearcoat_enabled",
			"anisotropy_enabled", "ao_enabled", "ao_light_affect", "ao_on_uv2", "heightmap_enabled", "subsurf_scatter_enabled",
			"backlight_enabled", "refraction_enabled", "detail_enabled", "detail_blend_mode", "detail_uv_layer", "uv1_triplanar",
			"uv1_world_triplanar", "uv2_triplanar", "uv2_world_triplanar", "texture_filter", "texture_repeat", "billboard_mode",
			"billboard_keep_scale", "grow", "fixed_size", "use_point_size", "use_particle_trails", "proximity_fade_enabled",
			"distance_fade_mode", "alpha_antialiasing_mode", "orm_texture"]:
		var v = b.get(p)
		k += "|" + (str(v) if not (v is Object) else "x")
	return k

## one material of each kind: [material, whether it is drawn many at a time, how many things wear it]; the most seen first,
## and a person or a car, that come to you wherever you are, counts for WALKS
static func gather(root: Node) -> Array:
	var seen := {}
	var out := []
	var known := {}
	var add := func(m: Material, many: bool, w: int) -> void:
		while m != null:
			var id := m.get_instance_id()
			if not known.has(id):
				known[id] = key_of(m)
			var k: String = known[id]
			if k != "":
				k += "*" if many else ""
				if seen.has(k):
					seen[k][2] += w
				else:
					seen[k] = [m, many, w]
					out.append(seen[k])
			m = m.next_pass
	var todo: Array = [root]
	var worth: Array = [1]
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		var w: int = worth.pop_back()
		if n is CharacterBody3D or n is VehicleBody3D:
			w = WALKS
		for c in n.get_children():
			todo.append(c)
			worth.append(w)
		if not (n is GeometryInstance3D):
			continue
		var many := n is MultiMeshInstance3D
		var mesh: Mesh = null
		if many:
			mesh = n.multimesh.mesh if n.multimesh != null else null
			if mesh != null:
				w += n.multimesh.instance_count / 4
		elif n is MeshInstance3D:
			mesh = n.mesh
		if not many and mesh != null:      # a street or a row of houses in one piece is seen as much as many small things
			var s := mesh.get_aabb().size
			w += int(minf(s.x, 200.0) * minf(maxf(s.z, s.y), 200.0) / 100.0)
		if n.material_override != null:
			add.call(n.material_override, many, w)
		elif mesh != null:
			for i in mesh.get_surface_count():
				var o: Material = n.get_surface_override_material(i) if n is MeshInstance3D and i < n.get_surface_override_material_count() else null
				add.call(o if o != null else mesh.surface_get_material(i), many, w)
		if n.material_overlay != null:
			add.call(n.material_overlay, many, w)
	out.sort_custom(func(a, b): return a[2] > b[2])
	return out

## `limit`: milliseconds it may take, 0 for as long as it needs. What the town wears most goes first. By the light there is:
## under the lanterns and the headlights every material needs others, still made the first night
func run(cam: Camera3D, root: Node, progress := Callable(), limit := 0) -> void:
	var t0 := Time.get_ticks_msec()
	var all := gather(root)
	kinds = all.size()
	parts = "%d clases, buscarlas %d" % [kinds, Time.get_ticks_msec() - t0]
	var slow := []
	process_mode = Node.PROCESS_MODE_ALWAYS
	cam.add_child(self)
	position = Vector3(0, 0, -8)
	var tile := _tile()
	var n := all.size()
	var i := 0
	var few := 1
	while i < n and (limit <= 0 or Time.get_ticks_msec() - t0 < limit):
		var shown := []
		for j in range(i, mini(i + few, n)):
			var a: Array = all[j]
			var g := _show(tile, a[0], a[1])
			g.position = Vector3((j % ROW - ROW / 2) * SIDE * 1.4, 0.0, 0.0)
			g.extra_cull_margin = 0.0
			g.ignore_occlusion_culling = true
			g.layers = LAYER
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(g)
			shown.append(g)
		var f := Time.get_ticks_msec()
		await get_tree().process_frame
		await get_tree().process_frame
		for g in shown:                          # (its shadow apart: two short waits and not a long one)
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var f2 := Time.get_ticks_msec()
		await get_tree().process_frame
		await get_tree().process_frame
		var ms := maxi(f2 - f, Time.get_ticks_msec() - f2)
		worst = maxi(worst, ms)
		var total := Time.get_ticks_msec() - f
		if few <= 2:
			var m: Material = all[i][0]
			slow.append([total, "%s%s x%d" % [m.shader.resource_path.get_file() if m is ShaderMaterial else m.get_class(), "*" if all[i][1] else "", all[i][2]], i])
		for g in shown:
			g.queue_free()
		i += few
		few = clampi(few * 2 if ms < 60 else (few / 2 if ms > 200 else few), 1, MOST)      # (the board has to keep moving)
		if progress.is_valid():
			var part := float(i) / n
			if limit > 0:
				part = maxf(part, float(Time.get_ticks_msec() - t0) / limit)
			progress.call(minf(1.0, part))
	left = maxi(0, n - i)
	took = Time.get_ticks_msec() - t0
	slow.sort_custom(func(a, b): return a[0] > b[0])
	parts += ", quedan %d de %d, la espera peor %d; las más lentas %s" % [left, n, worst, slow.slice(0, 14)]
	queue_free()

func _show(tile: Mesh, m: Material, many: bool) -> GeometryInstance3D:
	if many:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = tile
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		var a := MultiMeshInstance3D.new()
		a.multimesh = mm
		a.material_override = m
		return a
	var b := MeshInstance3D.new()
	b.mesh = tile
	b.material_override = m
	return b

func _tile() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
		st.set_normal(Vector3(0, 0, 1))
		st.set_tangent(Plane(1, 0, 0, 1))
		st.set_color(Color.WHITE)
		st.set_uv(p)
		st.set_uv2(p)
		st.add_vertex(Vector3((p.x - 0.5) * SIDE, (p.y - 0.5) * SIDE, 0))
	return st.commit()
