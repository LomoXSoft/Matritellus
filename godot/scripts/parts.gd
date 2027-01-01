extends RefCounted
## Shared primitive meshes and flat-colour materials for the low-poly look.

static var _mats := {}
static var _meshes := {}
## Only the immutable palette entries built here have a known finish.
## Key by instance ID so duplicates edited by shops, etc. never inherit it.
static var _palette_ids := {}
enum Finish { PLAIN, CLOTH, HAIR }
static var _palettes := [_mats, {}, {}]
static var _first_id := [0, 0, 0]
static var _reuse_finish := not OS.get_cmdline_user_args().has("--sin-paleta-compartida")

static func finish_id(m: StandardMaterial3D) -> int:
	var id := m.get_instance_id()
	return _palette_ids.get(id, id) if _reuse_finish else id

static func col(hex: int) -> Color:
	return Color(((hex >> 16) & 255) / 255.0, ((hex >> 8) & 255) / 255.0, (hex & 255) / 255.0)

static func mat(hex: int) -> StandardMaterial3D:
	if _mats.has(hex):
		return _mats[hex]
	return palette(hex, Finish.PLAIN)

## Each cache holds exactly one finish. Only albedo differs within it.
## Avoid duplicating a complete resource (or inspecting every property)
## for each new shirt, lock of hair or skin colour.
static func palette(hex: int, finish: Finish) -> StandardMaterial3D:
	var cache: Dictionary = _palettes[finish]
	if not cache.has(hex):
		var m := StandardMaterial3D.new()
		m.albedo_color = col(hex)
		m.roughness = 1.0
		m.rim_enabled = true            # a soft light edge, for the rounded toy-like look
		m.rim = 0.35
		m.rim_tint = 0.6
		if finish != Finish.PLAIN:
			m.vertex_color_use_as_albedo = true
		if finish == Finish.HAIR:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		cache[hex] = m
		if cache.size() == 1:
			_first_id[finish] = m.get_instance_id()
		_palette_ids[m.get_instance_id()] = _first_id[finish]
	return cache[hex]

static func mesh(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var m: Mesh
	match kind:
		"body":
			var c := CylinderMesh.new(); c.top_radius = 0.3; c.bottom_radius = 0.44; c.height = 0.75; c.radial_segments = 12; c.rings = 1; m = c
		"head":
			var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 18; s.rings = 10; m = s
		"ball":
			var s2 := SphereMesh.new(); s2.radius = 1.0; s2.height = 2.0; s2.radial_segments = 12; s2.rings = 6; m = s2
		"pollard":
			# A clipped crown with rounded corners. Keep the sphere's topology
			# and its UVs, project the vertices onto x^4 + y^4 + z^4 = 1.
			var data := mesh("ball").surface_get_arrays(0)
			var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
			for i in points.size():
				var p := points[i]
				var square := p*p
				points[i] = p/pow(square.length_squared(),0.25)
				normals[i] = (p*square).normalized()
			data[Mesh.ARRAY_VERTEX] = points
			data[Mesh.ARRAY_NORMAL] = normals
			var clipped := ArrayMesh.new()
			clipped.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			m = clipped
		"dome":
			var hs := SphereMesh.new(); hs.radius = 1.0; hs.height = 1.0; hs.is_hemisphere = true; hs.radial_segments = 20; hs.rings = 8; m = hs
		"cone":
			var c2 := CylinderMesh.new(); c2.top_radius = 0.0; c2.bottom_radius = 1.0; c2.height = 1.0; c2.radial_segments = 10; c2.rings = 1; m = c2
		"ring":         # a hoop lying flat (earrings, thick glasses, neckerchiefs)
			var t := TorusMesh.new(); t.inner_radius = 0.68; t.outer_radius = 1.0; t.rings = 18; t.ring_segments = 6; m = t
		"ring_thin":    # the same in wire (thin glasses, chains, steering wheels)
			var t2 := TorusMesh.new(); t2.inner_radius = 0.87; t2.outer_radius = 1.0; t2.rings = 18; t2.ring_segments = 5; m = t2
		"cyl":
			var c3 := CylinderMesh.new(); c3.top_radius = 1.0; c3.bottom_radius = 1.0; c3.height = 1.0; c3.radial_segments = 14; c3.rings = 1; m = c3
		"olive":        # an olive's crown, lumpy and open in the middle, in the "ball"'s frame (campo.gd; load, not preload: it preloads this)
			m = load("res://scripts/campo.gd").olive_crown()
		"olive_fruit":  # its olives, drawn with the crown's own transform (campo.gd; world.gd's trees with fruit)
			m = load("res://scripts/campo.gd").olive_fruit()
		"frondosa", "pino":     # (aspecto.gd: the crowns and trunks of the 0.6.3 look)
			m = load("res://scripts/aspecto.gd").crown_mesh(kind)
		"tronco":
			m = load("res://scripts/aspecto.gd").trunk_mesh()
		_:
			m = BoxMesh.new()
	_meshes[kind] = m
	return m

## one coloured primitive: kind, colour, position, scale
static func part(kind: String, hex: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(kind)
	mi.material_override = mat(hex)
	mi.position = pos
	mi.scale = scl
	return mi

## a texture from the project: the imported resource if there is one, otherwise read straight from the file
static func texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	var img := Image.load_from_file(path)
	return ImageTexture.create_from_image(img) if img != null else null

## Small things are not drawn from far away, and the smallest cast no shadow. The town is built of thousands of
## little boxes -- window bars, door knobs, flower pots, the buttons on a shirt -- and each is a draw call of its own,
## twice over with the sun's shadow: from across a square nobody can see them, but the graphics card was being sent
## every one. `scale`: how much bigger the node's parents make it (the walk keeps count on the way down).
## Returns how many pieces it set a limit on.
## (`draw` and `fx` are the graphics options: how much further or nearer than that, 0 for no limit; how many of the
## particles of rain and smoke are drawn, 0 for none. retune() puts what is already built to whatever they are now.)
static var draw := 1.0
static var fx := 1.0
## (and `detail`, the automatic LOD option: the small pieces -- the ones drawn no further than 110 m -- are drawn
## this much as far, the bigger ones as before)
const LOD_NEAR := 0.7
static var detail := 1.0

## The middling pieces, 4 to 40 m and under 12 m tall -- a house's own walls and roof, a car, a shed, a sign -- drawn to
## 500 m (times the draw distance option), where before they were drawn as far as the camera sees (the user, 9 Dec 2026:
## «aplicar los dos remedios a todas las versiones», Optimización's guion/estudio_recursos.md: looking down a long street,
## half the draws gone). Not what is bigger (the ground, the roads, the merged blocks: measured from their middle, they
## would go while you stand on them) nor taller (towers, the windmill, the silo, the bull: seen from afar on purpose).
const MID_BIG := 40.0
const MID_TALL := 12.0
const MID_FAR := 500.0
## ...nor any piece of what is seen from afar on purpose: a landmark's lower pieces (the windmill's sails, the church's
## nave, the bullring's walls) went at 500 m while its tower stayed (Optimización's check, 9 Dec 2026, after 0.4.4)
const LANDMARKS := ["iglesia.gd", "petril.gd", "molino.gd", "silo.gd", "toros.gd", "torreagua.gd", "toro.gd", "cementerio.gd",
	"rotonda_norte.gd", "entrada.gd", "planta_solar.gd", "afueras.gd", "sierras.gd", "autovia.gd", "lejanias.gd"]
static var mid_on: bool = not OS.get_cmdline_user_args().has("--sin-medias")      # (--sin-medias: as before, to compare)

static func _range(n: GeometryInstance3D, far: float) -> void:
	n.set_meta("far0", far)
	var k: float = detail if far <= 110.0 else 1.0
	n.visibility_range_end = far * draw * k if draw > 0.0 else 0.0
	n.visibility_range_end_margin = 4.0
	if far >= MID_FAR:                           # (the middling pieces fade out over their last 40 m)
		n.visibility_range_end_margin = 40.0
		n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

## A smoke that is not puffing draws nothing. Godot 4.7 puts every puff on show each time `amount` is set, and their memory
## is not filled in until the first one is let go: on an Adreno phone, huge shapes in impossible colours (the Realme, 24 Dec
## 2026), and on any computer some thirty invisible balls a car. To be called whenever `amount` has been set.
static func still(p: CPUParticles3D) -> void:
	if not p.emitting:
		RenderingServer.multimesh_set_visible_instances(p.get_base(), 0)

## Lets it puff. Hidden by still() less than one life ago it is still drawing, and then Godot does not put its puffs on
## show again by itself: a shower starting right after the drops were cleared fell unseen (28 Dec 2026).
static func puff(p: CPUParticles3D, on: bool) -> void:
	if on == p.emitting:
		return
	p.emitting = on
	if on:
		RenderingServer.multimesh_set_visible_instances(p.get_base(), -1)

static func _puffs(p: CPUParticles3D) -> void:
	if not p.has_meta("amount0"):
		p.set_meta("amount0", p.amount)
		p.set_meta("mesh0", p.mesh)
	var share := maxf(fx, float(p.get_meta("least", 0.0)))      # (the rain always has a few drops, or it would rain unseen)
	var want := maxi(1, roundi(int(p.get_meta("amount0")) * share))
	if p.amount != want:
		p.amount = want
	p.mesh = p.get_meta("mesh0") if share > 0.0 else null
	still(p)

## Forward+ in Godot 4.7 can keep a light paired to a mesh after the mesh
## changes layers. Unpair while the old mask is still in effect. Both changes
## happen before drawing, and a prop hidden for a scene must stay hidden.
static func set_render_layer(part: VisualInstance3D, mask: int) -> void:
	if part.layers == mask:
		return
	var shown := part.is_visible_in_tree()
	if shown:
		part.hide()
	part.layers = mask
	if shown:
		part.show()

## the graphics options have changed: everything already built is put to them
static func retune(root: Node) -> void:
	if root is GeometryInstance3D and root.has_meta("far0"):
		_range(root, float(root.get_meta("far0")))
	elif root is CPUParticles3D:
		_puffs(root)
	for c in root.get_children():
		retune(c)

static func thin(root: Node, scale := Vector3.ONE, mid := true) -> int:
	var done := 0
	var here := scale
	if mid and root.get_script() != null and (root.get_script() as Script).resource_path.get_file() in LANDMARKS:
		mid = false
	if root is Node3D:
		here = scale * (root as Node3D).scale.abs()
	if root is VehicleWheel3D:
		return done
	if root is CPUParticles3D:
		_puffs(root)
	if root is Label3D:
		if not root.has_meta("far0"):
			_range(root, 90.0)
		done += 1
	elif root is MeshInstance3D and (root as MeshInstance3D).mesh != null and ((root as MeshInstance3D).visibility_range_end == 0.0 or root.has_meta("far0")):
		var mi := root as MeshInstance3D
		var size: Vector3 = mi.mesh.get_aabb().size * here
		var longest := maxf(size.x, maxf(size.y, size.z))
		var far := 0.0
		if longest < 0.3:
			far = 32.0
		elif longest < 0.7:
			far = 60.0
		elif longest < 1.6:
			far = 110.0
		elif longest < 4.0:
			far = 220.0
		elif longest < MID_BIG and size.y < MID_TALL and mid_on and mid:
			far = MID_FAR
		if far > 0.0:
			_range(mi, far)
			done += 1
		if longest < 0.7:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in root.get_children():
		done += thin(c, here, mid)
	return done

## Holographic mission / checkpoint beacon: rotating helical ribs, ascending scanlines, ground ring and smooth sky fade.
const HOLO_BEACON_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform vec4 base_color : source_color = vec4(0.32, 0.95, 0.16, 0.44);
uniform float height = 68.0;
uniform float rot_speed = 1.1;

varying float v_h;
varying vec2 v_rad;

void vertex() {
	v_h = clamp((VERTEX.y + height * 0.5) / max(height, 0.001), 0.0, 1.0);
	v_rad = VERTEX.xz;
}

void fragment() {
	float sky_fade = pow(clamp(1.0 - v_h, 0.0, 1.0), 1.35) * smoothstep(1.0, 0.72, v_h);
	float base_ring = exp(-v_h * 16.0) * 0.95;
	float beams = 0.45 + 0.55 * sin(atan(v_rad.x,v_rad.y) * 6.0 - TIME * rot_speed * 2.5 + v_h * 7.5);
	float scan = 0.80 + 0.20 * sin(v_h * height * 2.2 - TIME * 4.5);
	float pulse = pow(0.5 + 0.5 * sin(v_h * 14.0 - TIME * 2.2), 5.0) * 0.55;
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = mix(0.45, 1.22, pow(1.0 - ndotv, 1.6));
	ALBEDO = base_color.rgb * (1.08 + base_ring * 0.65 + pulse * 0.6);
	ALPHA = clamp(base_color.a * (sky_fade * fresnel * beams * scan + base_ring * 0.8 + pulse * sky_fade * 0.6), 0.0, 0.94) * smoothstep(1.0, 0.82, v_h);
}
"""
static var _holo_shader: Shader

static func holo_beacon(col: Color, rad: float, tall: float, rot_speed := 1.1) -> MeshInstance3D:
	if _holo_shader == null:
		_holo_shader = Shader.new()
		_holo_shader.code = HOLO_BEACON_SHADER
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = tall
	cm.radial_segments = 32
	cm.rings = 8
	cm.cap_top = false
	cm.cap_bottom = false
	var mat := ShaderMaterial.new()
	mat.shader = _holo_shader
	mat.set_shader_parameter("base_color", col)
	mat.set_shader_parameter("height", tall)
	mat.set_shader_parameter("rot_speed", rot_speed)
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position.y = tall * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## The pieces under `holder` that never move against it, as a mesh or a few (one for each way of being drawn: casting
## a shadow or not, as far off as thin() left it), a surface for each material, instead of a node each. The optimisation pass of 3 Dec 2026 (the user: «Vamos
## con el trafico», then «Sigue con los vecinos»): what a car or a neighbour cost was mostly how many pieces moved with
## it each tick (and the engine smoothed each one between ticks): --perfil --motor coches, by turns. The same triangles
## and materials, so it looks the same (--conductor, --vecinos-malla: pixel by pixel). Not merged: what moves or shows
## and hides on its own (`stop`, and everything under it), what is hidden now, what is not a plain mesh (smoke, a
## see-through or half-transparent piece). The merged pieces go; one that held something kept leaves a plain node
## in its place to hold it. Returns how many pieces were merged (0: fewer than two, nothing done).
static var probe_us := {}       # (--vecinos-malla: where the time goes)
## `pack`: the merged meshes packed (ARRAY_FLAG_COMPRESS_ATTRIBUTES: each corner's place in 16 bits across the mesh's
## box, its normal and UV smaller), as the houses' have been since 28 Nov (lotes.gd). For the neighbours (chara.gd;
## M4 of guion/plan_zonas.md, the user: «Both tracks», 13 Dec 2026): a body's box is some 2 m, steps of 0.03 mm. They
## were 81 MB of meshes in 2600, each neighbour his own. `--vecinos-sin-empaquetar`: as they were, to compare.
static var pack_ok: bool = not OS.get_cmdline_user_args().has("--vecinos-sin-empaquetar")
static var _reuse_npc := not OS.get_cmdline_user_args().has("--vecinos-sin-atajos")
static func merge_under(holder: Node3D, stop: Array = [], pack := false, keep_material: Material = null) -> int:
	var t0 := Time.get_ticks_usec()
	var groups := {}
	var order: Array = []
	var merged: Array = []
	var todo: Array = [[holder, Transform3D.IDENTITY]]
	while not todo.is_empty():
		var it: Array = todo.pop_back()
		for c in (it[0] as Node).get_children():
			if not (c is Node3D) or stop.has(c) or not (c as Node3D).visible:
				continue
			var cx: Transform3D = (it[1] as Transform3D) * (c as Node3D).transform
			if c is MeshInstance3D and _flat_ok(c):
				merged.append([c, cx])
			elif c is VisualInstance3D:
				continue
			todo.append([c, cx])
	if merged.size() < 2 and not (merge_colours and merged.size() == 1 and (merged[0][0] as MeshInstance3D).mesh.get_surface_count() > 1):
		return 0                                 # (one piece alone is worth it only for its colours: a shoe of three, merge_colours)
	var t1 := Time.get_ticks_usec()
	for m in merged:
		_flat_add(groups, order, m[0], m[1], pack and _reuse_npc, keep_material)
	var t2 := Time.get_ticks_usec()
	var meshes := {}                            # how it is drawn -> ArrayMesh
	for key in order:
		var gr: Array = groups[key]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = gr[0]
		arr[Mesh.ARRAY_NORMAL] = gr[1]
		if gr[5]:
			arr[Mesh.ARRAY_TEX_UV] = gr[2]
		if gr[6]:
			arr[Mesh.ARRAY_COLOR] = gr[3]
		arr[Mesh.ARRAY_INDEX] = gr[4]
		var how: Array = key.slice(1)
		if not meshes.has(how):
			meshes[how] = ArrayMesh.new()
		var am: ArrayMesh = meshes[how]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if pack and pack_ok else 0)
		am.surface_set_material(am.get_surface_count() - 1, key[0])
	for how in meshes:
		var mi := MeshInstance3D.new()
		mi.name = "merged"
		mi.mesh = meshes[how]
		mi.cast_shadow = how[0]
		mi.visibility_range_end = how[1]
		mi.visibility_range_end_margin = how[2]
		mi.visibility_range_fade_mode = how[3]
		if how[4] > 0.0:
			mi.set_meta("far0", how[4])
		holder.add_child(mi)
	for k in range(merged.size() - 1, -1, -1):  # (the ones further down first)
		var c: MeshInstance3D = merged[k][0]
		var up: Node = c.get_parent()
		up.remove_child(c)
		if c.get_child_count() > 0:              # (something kept under it: a plain node in its place holds it)
			var keep := Node3D.new()
			keep.transform = c.transform
			for k2 in c.get_children():
				c.remove_child(k2)
				keep.add_child(k2)
			up.add_child(keep)
			keep.name = c.name
		c.free()
	var t3 := Time.get_ticks_usec()
	probe_us["walk"] = int(probe_us.get("walk", 0)) + t1 - t0
	probe_us["add"] = int(probe_us.get("add", 0)) + t2 - t1
	probe_us["build"] = int(probe_us.get("build", 0)) + t3 - t2
	return merged.size()

static func _flat_ok(mi: MeshInstance3D) -> bool:
	if mi.mesh == null or mi.material_overlay != null or mi.transparency > 0.0 or mi.skin != null:
		return false
	if mi.mesh is ArrayMesh:
		for s in range(mi.mesh.get_surface_count()):
			if (mi.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				return false
	elif not (mi.mesh is PrimitiveMesh):
		return false
	for s in range(mi.mesh.get_surface_count()):
		var m := _flat_mat(mi, s)
		if m is BaseMaterial3D and ((m as BaseMaterial3D).normal_enabled or (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or (m as BaseMaterial3D).uv1_triplanar):
			return false
		if m != null and not (m is BaseMaterial3D):
			return false
	return true

## The plain colours of a figure together (the user, 7 Dec 2026: «Si, juntalas», to joining the pieces of each figure;
## Optimización). merge_under made a surface for each material, and a neighbour's plain colours -- skin, shirt, trousers,
## the clothes' second and third colours, shoes -- are a material each: a seller at the Tuesday market was 13 pieces and
## 26 surfaces, 26 draw calls, and the market's 96 figures cost 60 against 83 fps at its bend. Now a plain colour
## (Parts.mat or Chara._vc: no picture, nothing see-through, no glow of its own) goes into the corners, and all of one
## finish share one white material that takes its colour from them, as obra.gd's places do since 5 Dec. The colour is
## worked out as the engine did (the material's, to linear, times the corners' own if it used them) and kept in the
## corners as sRGB, so 8 bits a channel lose nothing that shows. Hair, prints, tartan and the like keep their own.
## --partes-sueltas: a surface for each colour, as before, to compare.
static var merge_colours := not OS.get_cmdline_user_args().has("--partes-sueltas")
static var _paint_of := {}              # material's id -> its finish's material, or null if it is not a plain colour
static var _paint_fin := {}             # finish -> its material: white, the colour from the corners
static var _baked := {}                 # [mesh, surface, colour] -> the corners' colours (shared pieces, shared colours)

static func _paint_mat(m) -> Material:
	if not (m is StandardMaterial3D):
		return null
	var id := finish_id(m)
	if _paint_of.has(id):
		return _paint_of[id]
	var sm := m as StandardMaterial3D
	var out: Material = null
	if sm.albedo_color.a >= 0.999 and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and sm.next_pass == null:
		var bits := PackedStringArray()
		var plain := true
		for p in sm.get_property_list():
			if not (int(p["usage"]) & PROPERTY_USAGE_STORAGE):
				continue
			var nm: String = p["name"]
			if nm == "albedo_color" or nm == "vertex_color_use_as_albedo" or nm == "vertex_color_is_srgb" or nm.begins_with("resource_") or nm == "script":
				continue
			var v = sm.get(nm)
			if v is Object:
				plain = false                    # (a picture of some kind)
				break
			bits.append("%s=%s" % [nm, v])
		if plain:
			var fin := ";".join(bits)
			if not _paint_fin.has(fin):
				var fm := sm.duplicate() as StandardMaterial3D
				fm.albedo_color = Color.WHITE
				fm.vertex_color_use_as_albedo = true
				fm.vertex_color_is_srgb = true
				_paint_fin[fin] = fm
			out = _paint_fin[fin]
	_paint_of[id] = out
	return out

static func _baked_colours(ck: Array, col, n: int, tint: Color) -> PackedColorArray:
	var key := [ck[0], ck[1], tint]
	if _baked.has(key):
		return _baked[key]
	if _baked.size() >= 1500:
		_baked.clear()
	var tb := Time.get_ticks_usec()
	probe_us["bake_miss"] = int(probe_us.get("bake_miss", 0)) + 1
	var out := _bake_do(col, n, tint)
	probe_us["bake"] = int(probe_us.get("bake", 0)) + Time.get_ticks_usec() - tb
	_baked[key] = out
	return out

static func _bake_do(col, n: int, tint: Color) -> PackedColorArray:
	var out := PackedColorArray()
	out.resize(n)
	var flat := tint.linear_to_srgb()
	if col == null or (col as PackedColorArray).size() != n:
		out.fill(flat)
	else:
		var white := PackedColorArray()          # (the corners all white, as most pieces' are: filled natively)
		white.resize(n)
		white.fill(Color.WHITE)
		if col == white:
			out.fill(flat)
		else:
			var cs: PackedColorArray = col
			for i in range(n):
				var c: Color = cs[i]
				out[i] = Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a).linear_to_srgb()
	return out

static func _flat_mat(mi: MeshInstance3D, s: int) -> Material:
	if mi.material_override != null:
		return mi.material_override
	if mi.get_surface_override_material(s) != null:
		return mi.get_surface_override_material(s)
	return mi.mesh.surface_get_material(s)

static var _flat_arrays := {}
## The triangles of a neighbour's piece are the same in another colour or
## position. Only the starting vertex and the winding affect their indices.
## At most 1 MiB of indices. Keep no extra reference to the original meshes.
const _INDEX_LIMIT := 262144
static var _shifted_indices := {}
static var _index_count := 0
## The Android template can rebase a whole surface without interpreting one
## instruction per index. Keep the portable path for stock Godot and tests.
static var _native_indices := ClassDB.class_has_method(&"SurfaceTool", &"matritellus_rebase")

static func _flat_add(groups: Dictionary, order: Array, mi: MeshInstance3D, xf: Transform3D, reuse: bool, keep_material: Material) -> void:
	var how := [mi.cast_shadow, mi.visibility_range_end, mi.visibility_range_end_margin, mi.visibility_range_fade_mode, float(mi.get_meta("far0", 0.0))]
	var nxf := Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO)      # (normals: not stretched with the piece; their length does not matter)
	var flip := xf.basis.determinant() < 0.0
	for s in range(mi.mesh.get_surface_count()):
		var mat := _flat_mat(mi, s)
		var tint := Color.WHITE                  # (a plain colour put into the corners: its finish's one material instead)
		var vc_in := false
		var baked := false
		if merge_colours and mat != keep_material:
			var fm = _paint_mat(mat)
			if fm != null:
				var sm := mat as StandardMaterial3D
				tint = sm.albedo_color.srgb_to_linear()
				vc_in = sm.vertex_color_use_as_albedo
				if vc_in and sm.vertex_color_is_srgb:
					vc_in = false                    # (none of the figures' are; kept apart below if one ever is)
					fm = null
				if fm != null:
					mat = fm
					baked = true
		var key := [mat] + how                   # (drawn the same way: a shadow or none, as far off)
		if not groups.has(key):
			groups[key] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array(), false, false]
			order.append(key)
		var gr: Array = groups[key]
		# (read back from the graphics card once for each mesh: the town's 254 neighbours read 1586 meshes, 162 of
		# them different -- shared spheres, boxes, brows, clothes. Kept to a few hundred: never more than that)
		var ck := [mi.mesh, s]
		if not _flat_arrays.has(ck):
			if _flat_arrays.size() >= 600:
				_flat_arrays.clear()
			if _flat_arrays.is_empty():
				_shifted_indices.clear()
				_index_count = 0
			_flat_arrays[ck] = mi.mesh.surface_get_arrays(s)
		var a: Array = _flat_arrays[ck]
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: int = vs.size()
		var ns = a[Mesh.ARRAY_NORMAL]
		var uv = a[Mesh.ARRAY_TEX_UV]
		var col = a[Mesh.ARRAY_COLOR]
		var idx = a[Mesh.ARRAY_INDEX]
		# (taken out of the group while they grow, so that they grow where they are and are not copied each time)
		var pv: PackedVector3Array = gr[0]
		var pn: PackedVector3Array = gr[1]
		var pu: PackedVector2Array = gr[2]
		var pc: PackedColorArray = gr[3]
		var pi: PackedInt32Array = gr[4]
		gr[0] = null
		gr[1] = null
		gr[2] = null
		gr[3] = null
		gr[4] = null
		var base: int = pv.size()
		pv.append_array(xf * vs)
		if ns != null and (ns as PackedVector3Array).size() == n:
			pn.append_array(nxf * (ns as PackedVector3Array))
		else:
			var up := PackedVector3Array()
			up.resize(n)
			up.fill(Vector3.UP)
			pn.append_array(up)
		if uv != null and (uv as PackedVector2Array).size() == n:
			pu.append_array(uv)
			gr[5] = true
		else:
			pu.resize(base + n)
		if reuse and baked and col == null:
			# A solid tint without vertex colours is a native fill. Keeping every
			# shirt's or iris's colour array would cost more than the index cache.
			pc.append_array(_bake_do(null, n, tint))
			gr[6] = true
		elif baked:
			pc.append_array(_baked_colours(ck, col if vc_in else null, n, tint))
			gr[6] = true
		elif col != null and (col as PackedColorArray).size() == n:
			pc.append_array(col)
			gr[6] = true
		else:
			var white := PackedColorArray()
			white.resize(n)
			white.fill(Color.WHITE)
			pc.append_array(white)
		var ix: PackedInt32Array
		if idx == null or (idx as PackedInt32Array).is_empty():
			ix = PackedInt32Array(range(n))
		else:
			ix = idx
		var at: int = pi.size()
		var m: int = ix.size() - ix.size() % 3
		var offset_key = null
		var shifted = null
		if reuse and m >= 128 and (flip or base > 0):
			offset_key = [mi.mesh.get_instance_id(), s, base, flip]
			shifted = _shifted_indices.get(offset_key)
		if shifted != null:
			pi.append_array(shifted)
		elif _native_indices and (flip or base > 0) and m >= 24:
			pi.append_array(ClassDB.class_call_static(&"SurfaceTool", &"matritellus_rebase", ix, base, flip))
		elif flip:
			pi.resize(at + m)
			for i in range(0, m, 3):
				pi[at + i] = base + ix[i]
				pi[at + i + 1] = base + ix[i + 2]
				pi[at + i + 2] = base + ix[i + 1]
		elif base > 0:
			if m < ix.size():
				ix = ix.slice(0, m)
			for v in ix:                         # (straight down the source, each one appended moved on: the quickest way GDScript has)
				pi.append(v + base)
		else:
			pi.append_array(ix)
			if m < ix.size():
				pi.resize(at + m)
		if offset_key != null and shifted == null and _index_count + m <= _INDEX_LIMIT and _shifted_indices.size() < 512:
			_shifted_indices[offset_key] = pi.slice(at)
			_index_count += m
		gr[0] = pv
		gr[1] = pn
		gr[2] = pu
		gr[3] = pc
		gr[4] = pi
