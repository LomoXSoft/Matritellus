extends RefCounted
## Only PC packages with the prepared rooms and portraits. The installer
## still needs the complete scene, as do the editor and ordinary self-tests.
static var enabled: bool = _enabled()

static func _enabled() -> bool:
	if OS.has_feature("editor") or OS.get_name() not in ["Windows", "Linux"]:
		return false
	var args := OS.get_cmdline_user_args()
	for option in ["--preparar", "--selftest", "--sin-envio", "--sin-precarga-pc", "--trailer"]:
		if args.has(option):
			return false
	return FileAccess.file_exists("res://envio/interiores.rect") and FileAccess.file_exists("res://envio/huellas_pc.txt")
