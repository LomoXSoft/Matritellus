extends SceneTree
## Two instances can share one surface while their floor cells are different.
const MapScript = preload("res://scripts/map_data.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _run() -> void:
	var map := MapScript.new()
	map.floor_origin = true
	map.floor_cache = MapScript.FloorCache.new()
	var vertices := PackedVector3Array()
	for i in 16:
		var left := Vector3(i, 0, 0)
		vertices.append_array(PackedVector3Array([left, left + Vector3.BACK, left + Vector3.RIGHT,
				left + Vector3.DOWN * 0.6, left + Vector3.BACK, left]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var pair := []
	for x in [0.0, 40.0]:
		var mi := MeshInstance3D.new()
		pair.append(mi)
		mi.mesh = mesh
		mi.position.x = x
		root.add_child(mi)
		var points := mi.global_transform * vertices
		var cells := {}
		map._faces_cells(points, PackedInt32Array(), cells, 0, points.size())
		map.floor_cache.keep(MapScript.FloorCache.signature(points, PackedInt32Array()), cells)
		map.offer_floor(mi, vertices)
		check(map._origins.has(mi.get_instance_id()), "capture shared mesh at " + str(x))
		var memo := map._faces_one(mi)
		check(not cells.is_empty() and memo[1] == cells.keys(), "floor cells at " + str(x))
	check(map._origins.size() == 2, "independent captures")
	check(map._faces_memo.size() == 2, "both instances cached")
	mesh.emit_changed()
	check(map._origins.is_empty(), "all captured geometry invalidated")
	check(map._faces_memo.is_empty(), "all shared cells invalidated")
	for mi in pair:
		map.offer_floor(mi, vertices)
		map._faces_one(mi)
	map._finish_origins()
	check(map._origins.is_empty() and map._faces_memo.size() == 2, "memo retained after scan")
	mesh.emit_changed()
	check(map._faces_memo.is_empty(), "late change invalidates both instances")
	for mi in pair:
		mi.free()
	map.free()
	print("SHARED FLOOR ", checks, " checks, ", failures, " failed")
	quit(1 if failures else 0)
