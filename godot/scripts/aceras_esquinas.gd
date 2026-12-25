extends RefCounted
## The pavements carried out to the street (the user, 25 Dec 2026: «la línea de la acera no corresponde con la verdadera
## acera»). The houses' slabs end where their front does, or short of the street, with their kerb, and the map's flat
## pavement went on 9 cm below, past the kerb, as far as the asphalt. Here the raised pavement goes on to the asphalt and
## round the corner, with its kerb there; casas.gd leaves out the kerb that would cross it (MapData.on_corner). Pieces in
## data/aceras_esquinas.json, made by tools/aceras_esquinas.py from the finished town's floors (`run_tests.py calzada
## perfiles`, which leaves these out): squares of 160 m, each base64 of floats, x, the ground's height, z: "piso" and "bordillo" three to a
## triangle, "canto" the edge that shows, two to a stretch, its outside on the right. `--sin_esquinas`: without them.
const Parts = preload("res://scripts/parts.gd")
const FLOOR := 0.028      # (the houses' slabs 0.03, their kerb 0.05: casas.gd's _acera)
const KERB := 0.048
const SEEN := 420.0       # (farther off nobody tells it from the map's flat one, which is under it)
const FOOT := -0.075      # (under the map's flat pavement, 6 cm down)

static func pieces() -> Array:
	var squares: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_esquinas.json"))
	for sq: Dictionary in squares:
		for k in ["piso", "bordillo", "canto"]:
			sq[k] = Marshalls.base64_to_raw(sq[k]).to_vector3_array() if sq.has(k) else PackedVector3Array()
	return squares

static func build(w) -> void:
	var started := Time.get_ticks_usec()
	if MapData.corners().is_empty():
		return
	var stone: StandardMaterial3D = w._tmat(0xdcd5c8, "pavement", 2.0)
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	var paving: Material = w.AspectoS.paving(stone)
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Parts.col(0xcec8bb)      # (the houses' kerb as their shader leaves it)
	grey.roughness = 1.0
	grey.cull_mode = BaseMaterial3D.CULL_DISABLED
	var all := pieces()
	var floors := 0
	var kerbs := 0
	for i in range(all.size()):
		_lay(w, "EsquinasAceras%d" % i, all[i]["piso"], _up(all[i]["piso"].size()), paving, FLOOR)
		var v: PackedVector3Array = all[i]["bordillo"]
		var n := _up(v.size())
		_edges(all[i]["canto"], v, n)
		_lay(w, "EsquinasBordillos%d" % i, v, n, grey, KERB)
		floors += all[i]["piso"].size() / 3
		kerbs += v.size() / 3
	if Settings.testing or OS.get_cmdline_user_args().has("--timing"):
		print("ACERAS ESQUINAS ", all.size(), " squares, ", floors, " triangles of floor, ", kerbs, " of kerb, ", Time.get_ticks_usec() - started, " us")

static func _up(count: int) -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(count)
	n.fill(Vector3.UP)
	return n

static func _edges(ends: PackedVector3Array, v: PackedVector3Array, n: PackedVector3Array) -> void:
	var down := Vector3(0.0, FOOT - KERB, 0.0)
	for i in range(0, ends.size(), 2):
		var a := ends[i]
		var b := ends[i + 1]
		var side := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
		var quad := [a, b, b + down, a, b + down, a + down]
		if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(side) > 0.0:
			quad = [a, b + down, b, a, a + down, b + down]
		for p: Vector3 in quad:
			v.append(p)
			n.append(side)

static func _lay(w, name: String, v: PackedVector3Array, n: PackedVector3Array, mat: Material, lift: float) -> void:
	if v.is_empty():
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.position.y = lift
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = SEEN
	w.add_child(node)
