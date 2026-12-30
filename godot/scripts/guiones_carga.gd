extends RefCounted
## Script resources only. Construction and setup always run on the main thread.
## Keep a reference for the life of this town, including trips and cancellations.
var _path: String
var _pending := false
var _resource: Script

func _init(path: String) -> void:
	_path = path

func begin() -> void:
	var args := OS.get_cmdline_user_args()
	if _pending or _resource != null or args.has("--guiones-serie"):
		return
	# Loading these at first use can freeze the board for several seconds
	# on desktop too, especially when building from the source project.
	if OS.get_name() in ["Android", "Windows", "Linux"] or args.has("--guiones-paralelo"):
		_pending = ResourceLoader.load_threaded_request(_path, "GDScript") == OK

func finish() -> void:
	if _pending:
		_pending = false
		var start := Time.get_ticks_usec()
		_resource = ResourceLoader.load_threaded_get(_path) as Script
		if OS.get_cmdline_user_args().has("--timing"):
			print("boot scripts: ", _path, " wait ", (Time.get_ticks_usec() - start) / 1000, " ms")

func scripts():
	if _resource == null:
		finish()
		if _resource == null:
			_resource = load(_path)
	return _resource
