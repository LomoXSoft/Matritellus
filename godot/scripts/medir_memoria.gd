extends RefCounted
## --medir-memoria (Optimización, 13 Dec 2026; Z0 of guion/plan_zonas.md, the user: «Sí, medirlo todo»): what the town
## holds once it is loaded, printed as "mem:" lines (game.gd _boot_done runs it a few seconds after the load, then quits).
## - The textures the meshes, sprites and decals use, by folder, packed (VRAM) or not: their size worked out from each
##   one's width, height, format and mipmaps (the .import says). What the card holds besides (the screens, the UI) is
##   the difference to "textures" in the first line.
## - The meshes, by who built them: the script of the nearest node above that has one (the place, the set, the
##   neighbour, the car), else the world's child they hang from. Their bytes are worked out from each surface's corners,
##   indices and layout (RenderingServer.mesh_surface_get_format_*_stride), not read back from the card: an estimate,
##   without the far versions (LODs). "buffers" in the first line is the card's own figure, to compare.
## - The sets off the map (entradas.shops(): the insides of the shops) apart, with the textures only they use.
## - The concave collision faces under each (what the physics keeps in memory for them).

const _SKIP := ["game.gd", "world.gd"]
const _FMT := {0: "L8", 1: "LA8", 2: "R8", 3: "RG8", 4: "RGB8", 5: "RGBA8", 6: "RGBA4444", 7: "RGB565", 11: "RGBAF",
	15: "RGBAH", 17: "DXT1", 18: "DXT3", 19: "DXT5", 20: "RGTC_R", 21: "RGTC_RG", 22: "BPTC", 25: "ETC", 30: "ETC2_RGB8",
	31: "ETC2_RGBA8", 32: "ETC2_RGB8A1", 33: "ETC2_RA_AS_RG", 34: "DXT5_RA_AS_RG", 35: "ASTC_4x4", 37: "ASTC_8x8"}

static func _mb(b: float) -> float:
	return b / 1048576.0

static func run(g) -> void:
	var t0 := Time.get_ticks_msec()
	print("mem: card: video %.0f MB, textures %.0f MB, buffers %.0f MB; static memory %.0f MB" % [
		_mb(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)), _mb(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		_mb(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)), _mb(Performance.get_monitor(Performance.MEMORY_STATIC))])
	var tex := {}                                 # rid id -> its texture
	var sets := {}                                # instance id -> the set's label
	if g.get("entradas") != null:
		var k := 0
		for s in g.entradas.shops():
			if s is Node and is_instance_valid(s):
				var sc = s.get_script()
				sets[s.get_instance_id()] = "%s %s" % [sc.resource_path.get_file() if sc != null else "?", String(s.name).left(24)]
				k += 1
	var groups := {}                              # label -> [nodes, meshes, mesh bytes, multimesh bytes, faces, {tex rid: true}]
	var set_stats := {}                           # set label -> [nodes, meshes, mesh bytes, faces, {tex rid: true}]
	var seen_mesh := {}                           # mesh rid -> true (a shared mesh counted once, for the first who uses it)
	var tex_out := {}                             # tex rid -> used by something not in a set
	var tex_in := {}                              # tex rid -> used inside a set
	var tex_users := {}                           # tex rid -> {label: true}
	var mat_cache := {}
	var tex_at := {}                              # tex rid -> the first mesh in the town (not in a set) that shows it
	var world: Node = g.get("world")
	var stack: Array = [[g, "game", ""]]
	var n_nodes := 0
	while not stack.is_empty():
		var it: Array = stack.pop_back()
		var n: Node = it[0]
		var label: String = it[1]
		var in_set: String = it[2]
		var sc = n.get_script()
		if sc != null and sc.resource_path != "" and not sc.resource_path.get_file() in _SKIP:
			label = sc.resource_path.get_file()
		elif world != null and n.get_parent() == world:
			label = "world/" + _clean(n.name)
		elif n.get_parent() == g:
			label = "game/" + _clean(n.name)
		if sets.has(n.get_instance_id()):
			in_set = sets[n.get_instance_id()]
		n_nodes += 1
		var gr: Array = groups.get(label, [0, 0, 0, 0, 0, {}])
		gr[0] += 1
		var st: Array = set_stats.get(in_set, [0, 0, 0, 0, {}]) if in_set != "" else []
		if in_set != "":
			st[0] += 1
		var mesh: Mesh = null
		var mats: Array = []
		if n is MeshInstance3D:
			mesh = n.mesh
			mats.append(n.material_override)
			mats.append(n.material_overlay)
			if mesh != null:
				for i in mesh.get_surface_count():
					mats.append(n.get_surface_override_material(i))
					mats.append(mesh.surface_get_material(i))
		elif n is MultiMeshInstance3D and n.multimesh != null:
			var mm: MultiMesh = n.multimesh
			mesh = mm.mesh
			gr[3] += mm.instance_count * ((12 if mm.transform_format == MultiMesh.TRANSFORM_3D else 8) + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)) * 4
			mats.append(n.material_override)
			if mesh != null:
				for i in mesh.get_surface_count():
					mats.append(mesh.surface_get_material(i))
		elif n is Sprite3D and n.texture != null:
			_use_tex(n.texture, label, in_set, gr, st, tex_in, tex_out, tex, tex_users)
		elif n is Decal:
			for t in [n.texture_albedo, n.texture_normal, n.texture_orm, n.texture_emission]:
				if t != null:
					_use_tex(t, label, in_set, gr, st, tex_in, tex_out, tex, tex_users)
		elif n is CollisionShape3D and n.shape is ConcavePolygonShape3D:
			var f: int = (n.shape as ConcavePolygonShape3D).get_faces().size() / 3
			gr[4] += f
			if in_set != "":
				st[3] += f
		if mesh != null:
			var rid := mesh.get_rid()
			if not seen_mesh.has(rid.get_id()):
				seen_mesh[rid.get_id()] = true
				var b := _mesh_bytes(mesh)
				gr[1] += 1
				gr[2] += b
				if in_set != "":
					st[1] += 1
					st[2] += b
			for m in mats:
				for t in _mat_textures(m, mat_cache):
					_use_tex(t, label, in_set, gr, st, tex_in, tex_out, tex, tex_users)
					var trid := (t as Texture).get_rid().get_id()
					if not tex_at.has(trid) and n is MeshInstance3D and in_set == "" and (n as Node3D).is_inside_tree():
						tex_at[trid] = n
		groups[label] = gr
		if in_set != "":
			set_stats[in_set] = st
		for c in n.get_children():
			stack.append([c, label, in_set])
	var tex_b := _print_textures(tex, tex_at)
	var mesh_all := 0
	var mm_all := 0
	for k in groups:
		mesh_all += groups[k][2]
		mm_all += groups[k][3]
	print("mem: nodes %d; meshes worked out %.0f MB in %d meshes (no LODs), multimesh buffers %.0f MB" % [n_nodes, _mb(mesh_all), seen_mesh.size(), _mb(mm_all)])
	var rows: Array = []
	for k in groups:
		var gr: Array = groups[k]
		var own := 0
		for r in gr[5]:
			if tex_users[r].size() == 1:
				own += int(tex_b[r])
		rows.append([k, gr[0], gr[1], gr[2], gr[3], gr[4], own])
	rows.sort_custom(func(a, b): return a[3] + a[4] + a[6] > b[3] + b[4] + b[6])
	print("mem: by who (nodes, meshes, mesh MB, multimesh MB, textures only theirs MB, concave faces):")
	for r in rows.slice(0, 70):
		print("mem:   %-34s %6d %6d %7.1f %6.1f %6.1f %8d" % [String(r[0]).left(34), r[1], r[2], _mb(r[3]), _mb(r[4]), _mb(r[6]), r[5]])
	var s_nodes := 0
	var s_mesh := 0
	var s_faces := 0
	var s_tex := 0
	var s_rows: Array = []
	for k in set_stats:
		var st: Array = set_stats[k]
		var own := 0
		for r in st[4]:
			if not tex_out.has(r):
				own += int(tex_b[r])
		s_nodes += st[0]
		s_mesh += st[2]
		s_faces += st[3]
		s_rows.append([k, st[0], st[1], st[2], st[3], own])
	var only_sets := 0
	for r in tex_in:
		if not tex_out.has(r):
			only_sets += int(tex_b[r])
	s_rows.sort_custom(func(a, b): return a[3] + a[5] > b[3] + b[5])
	print("mem: sets off the map: %d, %d nodes, meshes %.1f MB, textures only in sets %.1f MB, %d concave faces" % [s_rows.size(), s_nodes, _mb(s_mesh), _mb(only_sets), s_faces])
	for r in s_rows:
		print("mem:   set %-40s %6d nodes %5d meshes %6.1f MB  tex only here %5.1f MB  faces %d" % [String(r[0]).left(40), r[1], r[2], _mb(r[3]), _mb(r[5]), r[4]])
	print("mem: done in %d ms" % (Time.get_ticks_msec() - t0))

static func _clean(s: String) -> String:
	var out := ""
	for ch in s:
		if not ch in "@0123456789":
			out += ch
	return out if out != "" else s

static func _use_tex(t: Texture, label: String, in_set: String, gr: Array, st: Array, tex_in: Dictionary, tex_out: Dictionary, tex: Dictionary, tex_users: Dictionary) -> void:
	var r := t.get_rid().get_id()
	gr[5][r] = true
	tex[r] = t
	if not tex_users.has(r):
		tex_users[r] = {}
	tex_users[r][label] = true
	if in_set != "":
		st[4][r] = true
		tex_in[r] = true
	else:
		tex_out[r] = true

static func _mat_textures(m, cache: Dictionary) -> Array:
	if m == null or not (m is Material):
		return []
	var id: int = m.get_instance_id()
	if cache.has(id):
		return cache[id]
	var out: Array = []
	cache[id] = out
	if m is BaseMaterial3D:
		for p in BaseMaterial3D.TEXTURE_MAX:
			var t = m.get_texture(p)
			if t != null:
				out.append(t)
	elif m is ShaderMaterial and m.shader != null:
		for u in m.shader.get_shader_uniform_list():
			var v = m.get_shader_parameter(u["name"])
			if v is Texture:
				out.append(v)
	if m.next_pass != null:
		out.append_array(_mat_textures(m.next_pass, cache))
	return out

static func _mesh_bytes(m: Mesh) -> int:
	var b := 0
	if m is ArrayMesh:
		for i in m.get_surface_count():
			var vc: int = m.surface_get_array_len(i)
			var ic: int = m.surface_get_array_index_len(i)
			var f: int = m.surface_get_format(i)
			b += vc * (RenderingServer.mesh_surface_get_format_vertex_stride(f, vc) + RenderingServer.mesh_surface_get_format_normal_tangent_stride(f, vc)
				+ RenderingServer.mesh_surface_get_format_attribute_stride(f, vc) + RenderingServer.mesh_surface_get_format_skin_stride(f, vc))
			b += ic * (2 if vc <= 65535 else 4)
	elif m is PrimitiveMesh:
		var a: Array = (m as PrimitiveMesh).get_mesh_arrays()
		if a.size() > Mesh.ARRAY_INDEX:
			if a[Mesh.ARRAY_VERTEX] != null:
				b += (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() * 40
			if a[Mesh.ARRAY_INDEX] != null:
				b += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() * 2
	return b

## bytes per pixel on the card (RGB8 is kept as RGBA8 there)
static func _bpp(f: int) -> float:
	match f:
		Image.FORMAT_L8, Image.FORMAT_R8: return 1.0
		Image.FORMAT_LA8, Image.FORMAT_RG8, Image.FORMAT_RGBA4444, Image.FORMAT_RGB565: return 2.0
		Image.FORMAT_RGB8, Image.FORMAT_RGBA8: return 4.0
		Image.FORMAT_RGBAH: return 8.0
		Image.FORMAT_RGBAF: return 16.0
		Image.FORMAT_DXT1, Image.FORMAT_RGTC_R, Image.FORMAT_ETC, Image.FORMAT_ETC2_R11, Image.FORMAT_ETC2_R11S, Image.FORMAT_ETC2_RGB8, Image.FORMAT_ETC2_RGB8A1: return 0.5
		Image.FORMAT_ASTC_8x8, Image.FORMAT_ASTC_8x8_HDR: return 0.25
	if f >= Image.FORMAT_DXT1 and f <= Image.FORMAT_ASTC_8x8_HDR:
		return 1.0
	return 4.0

## where a mesh stands and which way its first face looks, in the world: "x,y,z nx,ny,nz size" ("" if unknown)
static func _where(mi: MeshInstance3D) -> String:
	if mi == null or not is_instance_valid(mi) or mi.mesh == null:
		return ""
	var bb: AABB = mi.global_transform * mi.get_aabb()
	var c: Vector3 = bb.get_center()
	var nrm := Vector3.ZERO
	if mi.mesh.get_surface_count() > 0:
		var arr: Array = mi.mesh.surface_get_arrays(0)
		if arr.size() > Mesh.ARRAY_NORMAL and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array and (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() > 0:
			nrm = (mi.global_transform.basis * (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array)[0]).normalized()
	return "%.2f,%.2f,%.2f\t%.3f,%.3f,%.3f\t%.2f" % [c.x, c.y, c.z, nrm.x, nrm.y, nrm.z, bb.size.length()]

static func _print_textures(tex: Dictionary, tex_at := {}) -> Dictionary:
	var out := {}                                 # rid id -> bytes
	var packed := [0, 0]
	var plain := [0, 0]
	var nofile := [0, 0]
	var folders := {}                             # folder -> [packed bytes, plain bytes, files]
	var big: Array = []
	var mip_cache := {}
	var lines := PackedStringArray(["path\twidth\theight\tformat\tmipmaps\tbytes\tpacked\tcentre\tnormal\tsize"])
	for r in tex:
		var t: Texture = tex[r]
		var f: int = int(t.get_format()) if t is Texture2D else Image.FORMAT_RGBA8
		var w: int = t.get_width() if t is Texture2D else 0
		var h: int = t.get_height() if t is Texture2D else 0
		var path: String = t.resource_path
		var mips := 1.0
		if path != "" and not path.contains("::"):
			if not mip_cache.has(path):
				var imp := FileAccess.get_file_as_string(path + ".import")
				mip_cache[path] = 1.333 if imp.contains("mipmaps/generate=true") else 1.0
			mips = mip_cache[path]
		var b := int(w * h * _bpp(f) * mips)
		out[r] = b
		var is_packed := f >= Image.FORMAT_DXT1 and f <= Image.FORMAT_ASTC_8x8_HDR
		if path == "" or path.contains("::"):
			nofile[0] += b
			nofile[1] += 1
		if is_packed:
			packed[0] += b
			packed[1] += 1
		else:
			plain[0] += b
			plain[1] += 1
		var folder := "(no file: made in code or inside a model)"
		if path.begins_with("res://assets/") and not path.contains("::"):
			folder = "assets/" + path.trim_prefix("res://assets/").get_slice("/", 0)
		elif path != "" and not path.contains("::"):
			folder = path.get_base_dir().trim_prefix("res://")
		elif path.contains("::"):
			folder = "(inside " + path.get_slice("::", 0).trim_prefix("res://").get_base_dir() + ")"
		var fo: Array = folders.get(folder, [0, 0, 0])
		fo[0 if is_packed else 1] += b
		fo[2] += 1
		folders[folder] = fo
		if not is_packed and b > 1048576 / 2:
			big.append([b, path if path != "" else "(no file)", w, h, _FMT.get(f, str(f))])
		lines.append("%s\t%d\t%d\t%s\t%d\t%d\t%d\t%s" % [path, w, h, _FMT.get(f, str(f)), 1 if mips > 1.0 else 0, b, 1 if is_packed else 0, _where(tex_at.get(r))])
	var fl_out := FileAccess.open("user://medir_texturas.txt", FileAccess.WRITE)      # (every texture on a mesh, one a line)
	if fl_out != null:
		fl_out.store_string("\n".join(lines))
		fl_out.close()
	print("mem: textures on meshes %d, %.0f MB: packed %.0f MB in %d, not packed %.0f MB in %d; without a file of their own %.0f MB in %d" % [
		tex.size(), _mb(packed[0] + plain[0]), _mb(packed[0]), packed[1], _mb(plain[0]), plain[1], _mb(nofile[0]), nofile[1]])
	var fl: Array = []
	for k in folders:
		fl.append([k, folders[k][0], folders[k][1], folders[k][2]])
	fl.sort_custom(func(a, b): return a[1] + a[2] > b[1] + b[2])
	print("mem: textures by folder (packed MB, not packed MB, files):")
	for r in fl.slice(0, 30):
		print("mem:   %-40s %6.1f %6.1f %5d" % [String(r[0]).left(40), _mb(r[1]), _mb(r[2]), r[3]])
	big.sort_custom(func(a, b): return a[0] > b[0])
	print("mem: the biggest not packed:")
	for r in big.slice(0, 30):
		print("mem:   %6.1f MB %5dx%-5d %-8s %s" % [_mb(r[0]), r[2], r[3], r[4], r[1]])
	return out
