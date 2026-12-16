extends RefCounted
## --selftest --prueba-suelo-cache --hornear-suelo. All passes see the same town without a frame in between.
const Cache = preload("res://scripts/suelo_cache.gd")

func _scan(cache) -> int:
	MapData.floor_cache = cache
	MapData._built_n = -1
	MapData._faces_memo.clear()
	var t0 := Time.get_ticks_usec()
	MapData.built_refresh()
	return Time.get_ticks_usec() - t0

func run(t) -> void:
	var saved := MapData.floor_cache
	t._check(saved != null and saved.baking and saved.records.size() > 200, "captured a town of surfaces")
	if saved == null:
		return
	var f := "user://prueba_suelo_%d.cache" % Time.get_ticks_usec()
	var key := MapData.floor_key()
	var ok := saved.write_file(f, key)
	t._check(ok, "test cache written")
	if not ok:
		return
	var got := Cache.new()
	t._check(not got.read_file(f, ["other"]), "different terrain rejected")
	t._check(got.read_file(f, key) and got.records == saved.records, "exact round trip")
	var normal := _scan(null)
	var reference := MapData._built.duplicate()
	var cached := _scan(got)
	t._check(MapData._built == reference and got.hits > 200 and got.avoided > 1000000, "all cells match the uncached scan")
	var hits := got.hits
	var skip := got.avoided
	var second := _scan(got)
	t._check(MapData._built == reference and got.hits == hits * 2, "repeat hits the same surfaces")
	var last := _scan(null)
	t._check(MapData._built == reference, "second reference scan matches")
	print("floor ABBA us: %d %d %d %d, %d squares, %d hits, %d skipped, %d bytes" % [
		normal, cached, second, last, reference.size(), hits, skip, FileAccess.get_file_as_bytes(f).size()])
	for k in got.records.keys().slice(0, 100):
		got.records.erase(k)
	var misses := got.misses
	_scan(got)
	t._check(MapData._built == reference and got.misses > misses, "missing surfaces fall back individually")
	var v := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.BACK])
	var i := PackedInt32Array([0, 1, 2])
	var token := Cache.signature(v, i)
	i[1] = 2
	t._check(Cache.signature(v, i) != token, "index changes invalidate the entry")
	i[1] = 1
	v[0] = Vector3.UP
	t._check(Cache.signature(v, i) != token, "vertex changes invalidate the entry")
	var bytes := FileAccess.get_file_as_bytes(f)
	var writer := FileAccess.open(f, FileAccess.WRITE)
	writer.store_buffer(bytes.slice(0, bytes.size() - 13))
	writer.close()
	t._check(not got.read_file(f, key) and got.records.is_empty(), "truncation cannot reuse a previous record")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
