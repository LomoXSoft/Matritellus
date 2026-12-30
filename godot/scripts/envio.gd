extends RefCounted
## Caches that come inside the package (the user, 5 Dec 2026: "la instalación tanto en PC como en android es rapidísima
## pero la carga muy lenta. No se podrían "instalar" más cosas y quitarlas de la carga?"). The ground cut to the relief
## (world.gd), the dry plants (matojos.gd) and, on Android, the houses' meshes (lotes.gd) are made by the package makers
## (tools/caches_envio.py) and travel in res://envio/. A game whose own cache in user:// is missing or does not fit
## copies the shipped one there ONCE (a phone's first start built all three, a good part of its minutes), and reads it
## as ever: nothing changes in how they are read, nor in what is drawn.
##
## - the shipped ground and plants carry the same fingerprint as the game's own (the map's, their version): they fit or not;
## - the houses' carry ship_key() (lotes.gd), made of res://envio/sello.txt, written by the same run of the tool that
##   made them from the same scripts, plus the renderer, packed or not, the engine and the game's version;
## - only a complete copy published in user:// uses its mark. A failed transfer can be retried;
## - never in the editor (its res://envio/ may be old), nor in the self-test, unless `--envio-prueba`, which uses its own
##   names in user:// ("envio_prueba_*"), so the real caches are not touched, and acts as a first start of a package.

const DIR := "res://envio/"
const DONE := "user://envio.txt"
const CHUNK := 4 * 1048576

static var trying: bool = OS.get_cmdline_user_args().has("--envio-prueba")
static var _sello := "?"

## where the game keeps its own copy of a cache (`name` as "ground.cache")
static func user_path(name: String) -> String:
	return "user://" + ("envio_prueba_" if trying else "") + MapData.cache_tag() + name      # (a town to travel to keeps its own: "camunas_ground.cache")

## the package's mark ("" if there is none: then nothing shipped is used)
static func sello() -> String:
	if _sello == "?":
		_sello = ""
		var args := OS.get_cmdline_user_args()
		# PC also bakes the room bounds, independently of the house package.
		var baking := args.has("--cache-envio") or (args.has("--preparar") and args.has("--hornear-interiores"))
		if (not OS.has_feature("editor") or trying or baking) and FileAccess.file_exists(DIR + "sello.txt"):
			var f := FileAccess.open(DIR + "sello.txt", FileAccess.READ)
			if f != null:
				_sello = f.get_as_text().strip_edges()
	return _sello

## Called only after the local reader rejected the cache. In older installations the
## receipt is an append-only history. After A -> B -> A, B replaced A on disk even
## though both receipts are present. Only the last one for this file still counts.
static func fetch(name: String) -> bool:
	if sello() == "" or OS.get_cmdline_user_args().has("--sin-envio") or MapData.town != "":      # (what is shipped is Madridejos's)
		return false
	return fetch_to(name, user_path(name))

## The caller chooses the town and destination on the main thread. Only one
## install at a time may update the receipt, including during house loading.
static func fetch_to(name: String, dst: String) -> bool:
	if sello() == "" or OS.get_cmdline_user_args().has("--sin-envio"):
		return false
	var src := DIR + name
	if not FileAccess.file_exists(src):
		return false
	var prefix := name + " "
	var mark := prefix + sello()
	var previous := ""
	var keep := PackedStringArray()
	if FileAccess.file_exists(_done_path()):
		for entry: String in FileAccess.get_file_as_string(_done_path()).split("\n", false):
			var line := entry.strip_edges()
			if line.begins_with(prefix):
				previous = line
			elif not line.is_empty():
				keep.append(line)
	if previous == mark and _same_size(src, dst):
		return false
	var t0 := Time.get_ticks_msec()
	var ok := _install(src, dst)
	if ok:
		var f := FileAccess.open(_done_path(), FileAccess.WRITE)
		if f != null:
			keep.append(mark)
			f.store_string("\n".join(keep) + "\n")
	if OS.get_cmdline_user_args().has("--timing"):
		print("envio: %s copied from the package in %d ms (%s)" % [name, Time.get_ticks_msec() - t0, "ok" if ok else "FAILED"])
	return ok

## A receipt cannot stand in for a missing or truncated copy. Cache format and
## fingerprint validation stay with the reader, including after a fresh copy.
static func _same_size(src: String, dst: String) -> bool:
	if not FileAccess.file_exists(dst):
		return false
	var local := FileAccess.open(dst, FileAccess.READ)
	if local == null or local.get_length() == 0:
		return false
	var packed := FileAccess.open(src, FileAccess.READ)
	return packed != null and packed.get_length() == local.get_length()

static func _done_path() -> String:
	return "user://envio_prueba.txt" if trying else DONE

static func _install(src: String, dst: String) -> bool:
	var path := ProjectSettings.globalize_path(dst)
	var old := path + ".prev"
	var tmp := path + ".tmp"
	if FileAccess.file_exists(old):
		if not FileAccess.file_exists(path):
			if DirAccess.rename_absolute(old, path) != OK:
				return false
		elif DirAccess.remove_absolute(old) != OK:
			return false
	if not _copy(src, tmp):
		if FileAccess.file_exists(tmp):
			DirAccess.remove_absolute(tmp)
		return false
	var replace := FileAccess.file_exists(path)
	if replace and DirAccess.rename_absolute(path, old) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if DirAccess.rename_absolute(tmp, path) != OK:
		if replace:
			DirAccess.rename_absolute(old, path)
		DirAccess.remove_absolute(tmp)
		return false
	if replace:
		DirAccess.remove_absolute(old)
	return true

static func _copy(src: String, dst: String) -> bool:
	var a := FileAccess.open(src, FileAccess.READ)
	if a == null or a.get_length() == 0:
		return false
	var b := FileAccess.open(dst, FileAccess.WRITE)
	if b == null:
		return false
	var size := a.get_length()
	var left := size
	while left > 0:
		var n := mini(CHUNK, left)
		var block := a.get_buffer(n)
		if block.size() != n:
			return false
		b.store_buffer(block)
		if b.get_error() != OK:
			return false
		left -= n
	b.flush()
	var whole := b.get_error() == OK and b.get_length() == size
	b.close()
	return whole
