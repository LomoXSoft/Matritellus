extends RefCounted
## Deterministic images painted in world.gd. Only the pixel bytes cross
## launches. Noise, material creation and mipmaps stay in the current process.
const RGB := ["asphalt", "pavement", "earth", "tierra", "grass", "furrow", "rows", "tiles",
	"brick", "brickpave", "damero_r", "damero_m", "pintura", "plaster", "leaf"]
const OVERLAY := "fachada_rgba"
const ROOT := "user://sitios"
const MAX_HEADER := 512
var dir := ROOT
var _key := ""
var _timing := OS.get_cmdline_user_args().has("--timing")
var reads := 0
var writes := 0

static func enabled() -> bool:
	if OS.get_name() not in ["Windows", "Linux"] or MapData.town != "":
		return false
	var args := OS.get_cmdline_user_args()
	return not args.has("--sin-texturas-pc") and not args.has("--cache-envio") and not args.has("--envio-prueba")

func _init(noise: PackedByteArray, directory := ROOT) -> void:
	dir = directory
	var script_path := "res://scripts/world.gd"
	var digest := FileAccess.get_md5(script_path) + FileAccess.get_md5(script_path + "c")
	if digest.is_empty() or noise.size() != 256 * 256:
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir)) != OK:
		return
	_key = "1|%s|%s|%s" % [Engine.get_version_info()["hex"], digest, hash(noise)]

func _read(path: String, key: String, size: int) -> PackedByteArray:
	var empty := PackedByteArray()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 9 or f.get_length() > size + MAX_HEADER + 8:
		return empty
	var head_size := f.get_32()
	if head_size == 0 or head_size > MAX_HEADER or head_size + 8 >= f.get_length():
		return empty
	var head = bytes_to_var(f.get_buffer(head_size))
	if not head is Dictionary or head.get("key") != key:
		return empty
	var zs := f.get_32()
	if zs <= 0 or zs > size or zs + head_size + 8 != f.get_length():
		return empty
	var z := f.get_buffer(zs)
	if z.size() != zs or hash(z) != head.get("hash"):
		return empty
	var raw := z.decompress(size, FileAccess.COMPRESSION_ZSTD)
	return raw if raw.size() == size and hash(raw) == head.get("pixels") else empty

func pixels(kind: String, paint: Callable) -> PackedByteArray:
	if _key.is_empty() or (kind != OVERLAY and kind not in RGB):
		return paint.call()
	var start := Time.get_ticks_usec() if _timing else 0
	var size := 512 * 512 * 4 if kind == OVERLAY else 256 * 256 * 3
	var path := "%s/%s.pix" % [dir, kind]
	var key := _key + "|" + kind
	var raw := _read(path, key, size)
	if not raw.is_empty():
		reads += 1
		if _timing:
			print("textura-pc: ", kind, " read ", Time.get_ticks_usec()-start, " us")
		return raw
	raw = paint.call()
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	if raw.size() == size and z.size() > 0 and z.size() <= size:
		var cache = load("res://scripts/sitios_cache.gd")
		if cache._publish(path, {"key":key, "hash":hash(z), "pixels":hash(raw)}, z):
			writes += 1
	if _timing:
		print("textura-pc: ", kind, " painted ", Time.get_ticks_usec()-start, " us, ", z.size(), " bytes")
	return raw
