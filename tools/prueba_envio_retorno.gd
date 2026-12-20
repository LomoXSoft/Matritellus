extends SceneTree
## Run only in a freshly baked disposable project with an isolated --envio-prueba profile.
## This exercises the real files and receipt parser without building a 3D world.

var checks := 0
var failures := 0

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("ENVIO FAIL ", label)

func _write(path: String, data: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(data)
	f.flush()
	return f.get_error() == OK

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var home := OS.get_user_data_dir().replace("\\", "/")
	if not OS.has_feature("editor") or not args.has("--selftest") or not args.has("--envio-prueba") or not home.contains("/qa_envio_retorno/"):
		quit(2)
		return
	var envio = load("res://scripts/envio.gd")
	var receipt: String = envio._done_path()
	var stamp: String = envio.sello()
	var names := ["casas.cache", "matojos.cache", "ground.cache"]
	if not envio.trying or receipt != "user://envio_prueba.txt" or FileAccess.file_exists(receipt) or stamp.is_empty():
		quit(2)
		return
	for name: String in names:
		if not FileAccess.file_exists("res://envio/" + name) or FileAccess.file_exists(envio.user_path(name)):
			quit(2)
			return
	for name: String in names:
		var dst: String = envio.user_path(name)
		var src := "res://envio/" + name
		var other := "otro.cache B\n"
		var mark := name + " " + stamp + "\n"
		var old := mark + other + name + " B\n"
		_check(_write(receipt, old), "history")
		# Same length as A. A size check alone could not detect this old B.
		var a := FileAccess.open(src, FileAccess.READ)
		var b := FileAccess.open(dst, FileAccess.WRITE)
		_check(a.get_length() > 0 and b.resize(a.get_length()) == OK, "old payload")
		b.close()
		a.close()
		_check(envio.fetch(name), "restore A " + name)
		_check(FileAccess.get_sha256(src) == FileAccess.get_sha256(dst), "same payload " + name)
		_check(FileAccess.get_file_as_string(receipt) == other + mark, "keep unrelated marks")
		_check(not envio.fetch(name), "no duplicate copy")
		if name == "ground.cache":
			_check(_write(dst, "cut"), "truncate")
			_check(envio.fetch(name), "repair short file")
			_check(DirAccess.remove_absolute(ProjectSettings.globalize_path(dst)) == OK, "remove fixture")
			_check(envio.fetch(name), "repair missing file")
			_check(FileAccess.get_sha256(src) == FileAccess.get_sha256(dst), "repaired data")
			_check(not envio.fetch("absent.cache"), "missing package entry")
			_check(FileAccess.get_file_as_string(receipt) == other + mark, "failed copy leaves receipt alone")
	print("ENVIO RETURN ", checks, " checks ", failures, " failures")
	quit(0 if failures == 0 else 1)
