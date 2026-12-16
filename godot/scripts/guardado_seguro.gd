extends RefCounted
## A slot keeps the same JSON as before. Only .old can stand in for a missing slot
## (interrupted publication). A .bak alone belongs to a deleted slot, never load it.

static func _parse(text: String):
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	var d = json.data
	if not (d is Dictionary) or not (d.get("si") is float or d.get("si") is int):
		return null
	for field in ["stats", "folk", "unlocked"]:
		if d.has(field) and not (d[field] is Dictionary):
			return null
	return d

static func _read(path: String):
	var f := FileAccess.open(path, FileAccess.READ)
	return _parse(f.get_as_text()) if f != null else null

static func occupied(path: String) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".old")

static func read_slot(path: String):
	var current = _read(path)
	if current != null:
		return current
	var previous = _read(path + ".old")
	if previous != null:
		return previous
	return _read(path + ".bak") if occupied(path) else null

static func from_backup(path: String) -> bool:
	return _read(path) == null and read_slot(path) != null

static func _stage(tmp: String, data: Dictionary) -> bool:
	var text := JSON.stringify(data)
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok or FileAccess.get_file_as_string(tmp) != text:
		return false
	return _parse(text) != null

static func write_slot(path: String, data: Dictionary) -> bool:
	var dst := ProjectSettings.globalize_path(path)
	var tmp := dst + ".tmp"
	var old := dst + ".old"
	var bak := dst + ".bak"
	if not _stage(tmp, data):
		if FileAccess.file_exists(tmp):
			DirAccess.remove_absolute(tmp)
		return false
	# All renames stay on the same filesystem. The destination of the commit
	# rename is always absent, including on platforms that unlink on replace.
	var ok := _publish(dst, tmp, old, bak)
	if not ok and FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(tmp)
	return ok

static func _publish(dst: String, tmp: String, old: String, bak: String) -> bool:
	if not FileAccess.file_exists(dst) and FileAccess.file_exists(old):
		if DirAccess.rename_absolute(old, dst) != OK:
			return false
	var exists := FileAccess.file_exists(dst)
	var healthy := exists and _read(dst) != null
	if exists:
		# A corrupted primary must never displace the good backup.
		if FileAccess.file_exists(old):
			if not healthy and _read(old) != null:
				if DirAccess.rename_absolute(old, bak) != OK:
					return false
			elif DirAccess.remove_absolute(old) != OK:
				return false
		if DirAccess.rename_absolute(dst, old) != OK:
			return false
	elif FileAccess.file_exists(bak) and DirAccess.remove_absolute(bak) != OK:
		return false
	if DirAccess.rename_absolute(tmp, dst) != OK:
		if exists:
			DirAccess.rename_absolute(old, dst)
		return false
	if healthy:
		if DirAccess.rename_absolute(old, bak) != OK:
			push_warning("Could not rotate slot backup. Previous save kept in .old.")
	elif exists:
		DirAccess.remove_absolute(old)
	return true
