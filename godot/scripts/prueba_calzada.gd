extends RefCounted
## The floors laid by hand over the streets' own asphalt (the user, 25 Dec 2026, of the old bridge: «el asfalto es
## distinto y creo que puede ser un problema extendido en otras zonas»): what they are laid in, how much and where.
## python tools/run_tests.py calzada     (the list goes to the log)

const Aspecto = preload("res://scripts/aspecto.gd")
const SKIP := ["brick", "ladrillo", "roof", "teja", "plaster", "wood", "madera", "leaf", "metal"]
const SQ := 14.0
var found := {}

func _name_of(mat: Material, W) -> String:
	if mat is ShaderMaterial:
		var sh: Shader = (mat as ShaderMaterial).shader
		return "shader " + ((sh.resource_path.get_file() if sh.resource_path != "" else sh.code.substr(0, 60).replace("\n", " ")) if sh != null else "?")
	if not (mat is BaseMaterial3D):
		return ""
	var m: BaseMaterial3D = mat
	if m.albedo_texture == null or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return ""                      # (paint, glass, water)
	var t := m.albedo_texture.resource_path.get_file()
	for k in W._tex_cache:
		if W._tex_cache[k] == m.albedo_texture:
			t = "*" + k
	for k in Aspecto._texs:
		if Aspecto._texs[k] == m.albedo_texture:
			t = "**" + k
	for s in SKIP:
		if t.contains(s):
			return ""
	return "%s %s" % [m.albedo_color.to_html(false), t]

func _look(root: Node, W, who: String) -> void:
	for c in root.get_children():
		if c is Node3D and not (c as Node3D).visible:
			continue
		var name := who
		if c.get_script() != null and c.get_script().resource_path != "":
			name = c.get_script().resource_path.get_file()
		if c is MeshInstance3D and c.mesh != null and c.mesh is ArrayMesh:
			for s in range(c.mesh.get_surface_count()):
				var mat: Material = c.material_override if c.material_override != null else c.get_active_material(s)
				var what := _name_of(mat, W)
				if what != "" and not what.ends_with("**asfalto"):
					_surface(c, s, what, name)
		_look(c, W, name)

func _surface(mi: MeshInstance3D, s: int, what: String, who: String) -> void:
	var a: Array = mi.mesh.surface_get_arrays(s)
	if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
		return
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix = a[Mesh.ARRAY_INDEX]
	var n: int = ix.size() if ix != null and ix.size() > 0 else v.size()
	var xf := mi.global_transform
	for i in range(0, n - 2, 3):
		var p := v[ix[i]] if ix != null and ix.size() > 0 else v[i]
		var q := v[ix[i + 1]] if ix != null and ix.size() > 0 else v[i + 1]
		var r := v[ix[i + 2]] if ix != null and ix.size() > 0 else v[i + 2]
		var cr := (q - p).cross(r - p)
		if absf(cr.y) < 0.4 or absf(cr.y) < cr.length() * 0.85:      # (small or steep)
			continue
		p = xf * p
		q = xf * q
		r = xf * r
		var area := absf(cr.y) * 0.5
		var k := clampi(ceili(sqrt(area)), 1, 30)
		for u in range(k):
			for w in range(k - u):
				var at := p + (q - p) * ((u + 0.33) / k) + (r - p) * ((w + 0.33) / k)
				var p2 := Vector2(at.x, at.z)
				if MapData.road_edge_dist(p2) > -0.7 or int(MapData.road_hit.road["k"]) != 0:
					continue
				var up := at.y - MapData.height(p2)
				if up < 0.0005 or up > 0.12:
					continue
				var key := [what, who]
				if not found.has(key):
					found[key] = {}
				var cell := Vector2i((p2 / SQ).floor())
				var o: Array = found[key].get(cell, [0.0, Vector2.ZERO, 0, 0.0])
				o[0] += area * 2.0 / (k * (k + 1))
				o[1] += p2
				o[2] += 1
				o[3] += up
				found[key][cell] = o

## calzada perfiles: every level floor by the streets, written out for logs/suelos064/perfiles.py, which looks across each
## street for a pavement that is not where its kerb is («la línea de la acera no corresponde con la verdadera acera»)
var _tris := PackedFloat32Array()
var _kinds := {}
func _out(root: Node, W, who: String) -> void:
	for c in root.get_children():
		if c is Node3D and not (c as Node3D).visible:
			continue
		var name := who
		if c.get_script() != null and c.get_script().resource_path != "":
			name = c.get_script().resource_path.get_file()
		if c is MeshInstance3D and c.mesh is ArrayMesh:
			for s in range(c.mesh.get_surface_count()):
				var mat: Material = c.material_override if c.material_override != null else c.get_active_material(s)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					continue
				var what := _name_of(mat, W)
				if what == "" and (name == "world.gd" or c.mesh.surface_get_array_len(s) > 60000):      # (the houses' small pieces)
					continue
				var a: Array = c.mesh.surface_get_arrays(s)
				if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
					continue
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var ix = a[Mesh.ARRAY_INDEX]
				var cols = a[Mesh.ARRAY_COLOR]
				var idx: bool = ix != null and ix.size() > 0
				var xf: Transform3D = c.global_transform
				for i in range(0, (ix.size() if idx else v.size()) - 2, 3):
					var i0: int = ix[i] if idx else i
					var p := v[i0]
					var q := v[ix[i + 1] if idx else i + 1]
					var r := v[ix[i + 2] if idx else i + 2]
					var cr := (q - p).cross(r - p)
					if absf(cr.y) < 0.01 or absf(cr.y) < cr.length() * 0.85:
						continue
					p = xf * p
					var up := p.y - MapData.height(Vector2(p.x, p.z))
					if up < -0.4 or up > 0.9:
						continue
					q = xf * q
					r = xf * r
					var key := name + "|" + (what if what != "" else "plain " + ((cols[i0] as Color).to_html(false) if cols != null and cols.size() > i0 else ""))
					if not _kinds.has(key):
						_kinds[key] = _kinds.size()
					_tris.append_array([_kinds[key], p.x, p.y, p.z, q.x, q.y, q.z, r.x, r.y, r.z])
		_out(c, W, name)

## the asphalt carried to the real kerbs (data/asfalto_bordillos.json) leaves a pavement to walk on: from each kerb to
## the first wall or fence (what there is, in logs/suelos064/anchos.json)
func _strips(t, g) -> void:
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var strips: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/asfalto_bordillos.json"))
	var all := []
	var bad := ""
	var n := 0
	for s: Array in strips:
		var row := []
		for p: Array in s:
			var a := Vector2(p[0], p[1])
			var k := Vector2(p[2], p[3])
			var u := a.direction_to(k)
			k -= u * 0.1
			var room := 3.0
			for up: float in [0.3, 0.6, 1.0]:
				var rq := PhysicsRayQueryParameters3D.create(MapData.at(k - u * 0.3, up), MapData.at(k + u * 3.0, up), 1)
				rq.hit_back_faces = true
				var hit := space.intersect_ray(rq)
				if not hit.is_empty() and hit["normal"].y < 0.5:
					room = minf(room, Vector2(hit["position"].x, hit["position"].z).distance_to(k - u * 0.3) - 0.3)
			row.append(snappedf(room, 0.01))
			n += 1
		all.append(row)
		var sorted := row.duplicate()
		sorted.sort()
		if sorted[sorted.size() / 4] < 0.55:        # (a pier or a step may narrow it at a point)
			bad += " (%.0f, %.0f) %.2f" % [s[s.size() / 2][2], s[s.size() / 2][3], sorted[sorted.size() / 2]]
	if OS.get_cmdline_user_args().has("--franjas"):
		FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../logs/suelos064/anchos.json"), FileAccess.WRITE).store_string(JSON.stringify(all))
	t._check(bad == "", "the asphalt carried to the kerbs leaves a pavement at %d places%s" % [n, bad.left(500)])

## the raised pavement carried out to the corners (data/aceras_esquinas.json): in the town, and whoever stands on it stands
## on its slabs, not 6 cm down at the map's
func _corners(t, g) -> void:
	var there: Array = g.world.get_children().filter(func(c): return String(c.name).begins_with("Esquinas"))
	var flat := PackedVector3Array()
	for sq: Dictionary in preload("res://scripts/aceras_esquinas.gd").pieces():
		flat.append_array(sq["piso"])
	var low := 0
	var n := 0
	var where := ""
	for i in range(0, flat.size(), 3):
		var c := (flat[i] + flat[i + 1] + flat[i + 2]) / 3.0
		var p := Vector2(c.x, c.z)
		n += 1
		if MapData.sunk(p) > 0.005:
			low += 1
			where += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(there.size() > 2 and n > 0 and low == 0, "the pavement reaches its corners: %d pieces of floor, %d where feet sink%s" % [n, low, where.left(300)])

func _profiles(t, g) -> void:
	_out(g, g.world, "game.gd")
	var rows := PackedFloat32Array()
	for s in MapData.segs:
		if int(s.road["k"]) != 0:
			continue
		var len: float = s.a.distance_to(s.b)
		var u: Vector2 = (s.b - s.a) / maxf(len, 0.01)
		var n := Vector2(-u.y, u.x)
		for k in range(maxi(1, int(len / 5.0))):
			var at: Vector2 = s.a + u * (len * (k + 0.5) / maxi(1, int(len / 5.0)))
			for side in [-1.0, 1.0]:
				rows.append_array([at.x, at.y, n.x * side, n.y * side, s.hw, MapData.height(at)])
	var dir := ProjectSettings.globalize_path("res://").path_join("../logs/suelos064/")
	FileAccess.open(dir + "tris.bin", FileAccess.WRITE).store_buffer(_tris.to_byte_array())
	FileAccess.open(dir + "cortes.bin", FileAccess.WRITE).store_buffer(rows.to_byte_array())
	FileAccess.open(dir + "clases.json", FileAccess.WRITE).store_string(JSON.stringify(_kinds.keys()))
	t._check(_tris.size() > 0 and rows.size() > 0, "floors written: %d triangles, %d places to look across" % [_tris.size() / 10, rows.size() / 6])

## what a car would hit in the road at a spot, metre by metre: python tools/run_tests.py calzada topes
func _bumps(t, g) -> void:
	var sp: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for e: Array in [[Vector2(538.0, 500.0), Vector2(0, 1)], [Vector2(530.0, 510.0), Vector2(1, 0)], [Vector2(454.0, 32.0), Vector2(0, 1)], [Vector2(799.0, -220.0), Vector2(1, 0)]]:
		var line := ""
		for k: float in [-1.0, -0.5, -0.2, -0.1, -0.05, -0.02, -0.01, -0.004, 0.0, 0.004, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1.0]:
			var q: Vector2 = e[0] + e[1] * k
			var hh := MapData.height(q)
			var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, hh + 6.0, q.y), Vector3(q.x, hh - 3.0, q.y), 1 | 8 | 32 | 64))
			line += " %+.3f:%s" % [k, "NONE" if r.is_empty() else "%.3f (shape %d)" % [r["position"].y - hh, r["shape"]]]
		print("JUNTA ", e[0], line)
	if OS.get_cmdline_user_args().has("--juntas"):
		return
	for at: Vector2 in [Vector2(538.0, 503.0), Vector2(454.0, 30.0), Vector2(790.0, -216.0)]:
		g.player.p = at
		await t._frames(30)
		var names := {}
		for y in range(-14, 15):
			var row := ""
			for x in range(-12, 13):
				var q := at + Vector2(x, y)
				var h := MapData.height(q)
				var box := BoxShape3D.new()
				box.size = Vector3(0.9, 1.0, 0.9)
				var pq := PhysicsShapeQueryParameters3D.new()
				pq.shape = box
				pq.transform = Transform3D(Basis.IDENTITY, Vector3(q.x, h + 0.85, q.y))
				pq.collision_mask = 1 | 2 | 8 | 32 | 64
				var hits := sp.intersect_shape(pq, 6)
				var c := "." if MapData.road_edge_dist(q) < 0.0 else " "
				for hit in hits:
					var o = hit["collider"]
					var nm := "%s/%s layer %d" % [o.get_parent().name, o.name, o.collision_layer]
					if not names.has(nm):
						names[nm] = [String.chr(65 + names.size()), Vector2(o.global_position.x, o.global_position.z), 0]
					names[nm][2] += 1
					c = names[nm][0]
				var ray := PhysicsRayQueryParameters3D.create(Vector3(q.x, h + 6.0, q.y), Vector3(q.x, h - 3.0, q.y), 1 | 8 | 32 | 64)
				var down := sp.intersect_ray(ray)
				var up: float = down["position"].y - h if not down.is_empty() else -9.0
				if c == "." and absf(up) > 0.12:
					c = "+" if up > 0.0 else "-"
				row += c
			print("TOPE %4d %s" % [int(at.y) + y, row])
		print("TOPES ", at, " ", names)

func run(t, g) -> void:
	if OS.get_cmdline_user_args().has("--topes"):
		await _bumps(t, g)
		return
	var W = g.world
	if OS.get_cmdline_user_args().has("--perfiles"):
		_profiles(t, g)
		return
	_strips(t, g)
	_corners(t, g)
	if OS.get_cmdline_user_args().has("--franjas"):
		return
	_look(W, W, "world.gd")
	for c in g.get_children():
		if c != W and c is Node3D and c.visible:
			_look(c, W, c.get_script().resource_path.get_file() if c.get_script() != null else String(c.name))
			if c is MeshInstance3D and c.mesh is ArrayMesh:
				for s in range(c.mesh.get_surface_count()):
					var what := _name_of(c.material_override if c.material_override != null else c.get_active_material(s), W)
					if what != "" and not what.ends_with("**asfalto"):
						_surface(c, s, what, "game.gd")
	var keys := found.keys()
	var sum := func(k): return found[k].values().reduce(func(a, o): return a + o[0], 0.0)
	keys.sort_custom(func(a, b): return sum.call(a) > sum.call(b))
	for k in keys:
		var cells: Array = found[k].values()
		cells.sort_custom(func(a, b): return a[0] > b[0])
		if sum.call(k) < 3.0:
			continue
		print("CALZADA %7.0f m2  %-46s %-24s %3d places: %s" % [sum.call(k), k[0], k[1], cells.size(), "  ".join(cells.slice(0, 7).map(func(o): return "(%.0f,%.0f) %.0f m2 +%.0f cm" % [o[1].x / o[2], o[1].y / o[2], o[0], 100.0 * o[3] / o[2]]))])
	t._check(not found.is_empty(), "the floors over the streets were read (%d kinds)" % found.size())
