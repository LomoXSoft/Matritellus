extends RefCounted
## Installed desktop cache for the cemetery's deterministic scrub layout.
## Only instance transforms and tree recipes are kept. Every session still
## registers the trees in the world and builds the normal physics bodies.
const Envio = preload("res://scripts/envio.gd")
const MAX_BYTES := 4 * 1024 * 1024
const HEADER := 32 + 32 + 4
const VERSION := 1

static func path(zone: Dictionary) -> String:
	var args := OS.get_cmdline_user_args()
	if MapData.town != "" or zone["id"] != "cementerio" or args.has("--sin-cache-zonas"):
		return ""
	if not args.has("--cache-zonas"):
		if OS.get_name() not in ["Windows", "Linux"] or args.has("--cache-envio") or args.has("--selftest"):
			return ""
		if OS.has_feature("editor") and not args.has("--preparar"):
			return ""
	return Envio.user_path("zona_cementerio_matas.cache")

static func _digest(bytes: PackedByteArray, raw_size := 0) -> PackedByteArray:
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	if raw_size > 0:
		digest.update(PackedInt32Array([raw_size]).to_byte_array())
	digest.update(bytes)
	return digest.finish()

static func fingerprint(inputs: Array) -> PackedByteArray:
	var scripts := []
	for name: String in ["zonas", "autovia", "map_data"]:
		var script := "res://scripts/" + name + ".gd"
		scripts.append(FileAccess.get_md5(script) + FileAccess.get_md5(script + "c"))
	return _digest(var_to_bytes([VERSION, Engine.get_version_info()["string"], scripts,
		MapData.zmin, MapData.rx0, MapData.rz0, MapData.rg, MapData.rnx, MapData.rnz, MapData.rh, inputs]))

static func read(file: String, key: PackedByteArray) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var f := FileAccess.open(file, FileAccess.READ)
	if f == null or f.get_length() <= HEADER or f.get_length() > HEADER + MAX_BYTES or f.get_buffer(32) != key:
		return {}
	var checksum := f.get_buffer(32)
	var size := f.get_32()
	var packed := f.get_buffer(f.get_length() - HEADER)
	f.close()
	if size <= 0 or size > MAX_BYTES or checksum != _digest(packed, size):
		return {}
	var raw := packed.decompress(size, FileAccess.COMPRESSION_ZSTD)
	if raw.size() != size:
		return {}
	var layout = bytes_to_var(raw)
	if not (layout is Dictionary and layout.get("bufs") is Dictionary and layout.get("spots") is Dictionary and layout.get("trees") is Array):
		return {}
	if layout.bufs.is_empty() or layout.bufs.size() != layout.spots.size() or layout.trees.is_empty():
		return {}
	for cell in layout.bufs:
		if not (cell is Vector3i and cell.z >= 0 and cell.z <= 2 and layout.bufs[cell] is PackedFloat32Array and layout.spots.get(cell) is PackedVector2Array):
			return {}
		if layout.bufs[cell].size() != layout.spots[cell].size() * 16 or layout.spots[cell].is_empty():
			return {}
	for tree in layout.trees:
		if not (tree is Array and tree.size() == 5 and tree[2] is int and tree[2] in [0, 1, 3]):
			return {}
		for i in [0, 1, 3, 4]:
			if not tree[i] is float or not is_finite(tree[i]):
				return {}
	return layout

static func write(file: String, key: PackedByteArray, layout: Dictionary) -> bool:
	var raw := var_to_bytes(layout)
	if raw.size() > MAX_BYTES:
		return false
	var packed := raw.compress(FileAccess.COMPRESSION_ZSTD)
	if packed.is_empty() or packed.size() > MAX_BYTES:
		return false
	var target := ProjectSettings.globalize_path(file)
	var tmp := target + ".%d.tmp" % OS.get_process_id()
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(key)
	f.store_buffer(_digest(packed, raw.size()))
	f.store_32(raw.size())
	f.store_buffer(packed)
	f.flush()
	var ok := f.get_error() == OK and f.get_position() == HEADER + packed.size()
	f.close()
	if ok and DirAccess.rename_absolute(tmp, target) == OK:
		return true
	DirAccess.remove_absolute(tmp)
	return false
