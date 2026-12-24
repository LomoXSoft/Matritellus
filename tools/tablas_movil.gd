extends SceneTree
# Compile the original literals with Godot itself, including any escapes,
# number types and repeated keys. Only the data declaration enters this lab.
const TABLES := {
	"casas_calles": "HOUSES", "loc": "TX", "loc_br": "BR", "loc_it": "IT",
	"loc_ja": "JA", "loc_pt": "PT", "loc_cas": "CAS"
}

func _initialize() -> void:
	var start := Time.get_ticks_usec()
	var result := {}
	var testing := OS.get_cmdline_user_args().has("--verify")
	var benchmark := OS.get_cmdline_user_args().has("--read")
	for name in TABLES:
		var script = load("res://%s.gd" % name)
		if script == null or not script.can_instantiate():
			quit(1)
			return
		var table: Dictionary = script.get(TABLES[name]) if testing else script.get_script_constant_map()[TABLES[name]]
		if table.is_empty():
			quit(2)
			return
		var data := var_to_bytes(table)
		var filename := "res://envio/%s.tab" % name
		if not testing and not benchmark:
			var compressed := data.compress(FileAccess.COMPRESSION_ZSTD)
			var original: Dictionary = bytes_to_var(compressed.decompress(data.size(), FileAccess.COMPRESSION_ZSTD))
			if original != table or var_to_bytes(original) != data:
				quit(3)
				return
			var file := FileAccess.open(filename, FileAccess.WRITE)
			file.store_buffer(compressed)
			file.close()
		result[name] = [table.size(), data.size(), hash(data), FileAccess.get_sha256(filename)]
		print("tables: ", name, " ", result[name])
	if not testing and not benchmark:
		var file := FileAccess.open("res://manifest.json", FileAccess.WRITE)
		file.store_string(JSON.stringify(result))
		file.close()
	print("tables: all ", (Time.get_ticks_usec() - start) / 1000, " ms")
	quit(0)
