extends SceneTree
## Godot --headless --path godot --script ../tools/prueba_paredes_recuperadas.gd -- --selftest
## Rebuild without streaming, then reopen the same temporary file with streaming on.

const CELL := "s:3:4"
var checks := 0
var failures := 0

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _run() -> void:
	var lots = load("res://scripts/lotes.gd")
	var f := FileAccess.create_temp(FileAccess.READ_WRITE, "matri_paredes")
	if f == null or lots == null or not OS.get_cmdline_user_args().has("--selftest"):
		quit(2)
		return
	var world := Node3D.new()
	var writer = lots.new(world)
	_check(not writer._near_houses and not lots.envio_out and writer._index_walls, "índice sin política de sectores")
	f.store_var({"key": "prueba"})
	writer._out = f
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(452, 0, 600), Vector3(454, 0, 600), Vector3(452, 2, 600)])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	writer._place(CELL, mi, "col", 0.0, 1)
	writer._keep(CELL, mi, "col", 0.0, 1)
	_check(writer._wall_index.size() == 1, "pared incluida en la reconstrucción")
	var at := f.get_position()
	writer._write_index()
	f.flush()
	for mode in ["normal", "sectores", "sin_indice", "indice_danado"]:
		if mode in ["sin_indice", "indice_danado"]:
			f.seek(at)
			var data = f.get_var()
			if mode == "sin_indice":
				data.erase("walls")
				data.erase("walls_hash")
			else:
				data["walls"] = writer._wall_index
				data["walls_hash"] = hash(var_to_bytes(writer._wall_index)) ^ 1
			f.seek(at)
			f.store_var(data)
			f.store_64(at)
			_check(f.resize(f.get_position()) == OK, "ajuste del fichero temporal")
			f.flush()
		var target := Node3D.new()
		var reader = lots.new(target)
		reader._sectors = mode != "normal"
		reader._near_houses = reader._sectors
		f.seek(0)
		var read: bool = reader._read_index(f, ["prueba"])
		_check(read and reader.dry, "caché principal válida " + mode)
		if read:
			_check((reader.districts != null) == (mode == "sectores"), "ruta " + mode)
			reader._flush_cached(CELL)
			if reader.districts != null:
				_check(reader.districts.blocks.has(CELL), "pared registrada")
				reader.districts.update([Vector3(453, 1, 600)], true)
			var wall := target.get_child(0) as MeshInstance3D
			_check(wall != null and wall.mesh != null and wall.mesh.get("_surfaces") == mesh.get("_surfaces"), "geometría " + mode)
		reader.finish_stream()
		_check(reader.districts == null or reader.districts._source == null, "cierre " + mode)
		target.free()
	writer._out = null
	f.close()
	world.free()
	print("WALL INDEX ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)
