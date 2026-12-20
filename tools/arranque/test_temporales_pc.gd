extends SceneTree
## Run with --headless --script ... -- --selftest. Only touch this run's fixture.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if not OS.get_cmdline_user_args().has("--selftest"):
		quit(2)
		return
	var folder := "user://test_temporales_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(ProjectSettings.globalize_path(folder)) != OK:
		quit(2)
		return
	var shell = load("res://scripts/inicio_pc.gd")
	var now := int(Time.get_unix_time_from_system())
	var stale := "casas.cache.2147483646.tmp"
	var keep := ["casas.cache", "casas.cache.tmp", "casas.cache.0.tmp", "casas.cache.-2.tmp",
		"casas.cache.1.bak.tmp", "casas.cache.%d.tmp" % OS.get_process_id(), "save_1.json"]
	var dir := DirAccess.open(folder)
	for name in keep + [stale]:
		var f := FileAccess.open(folder.path_join(name), FileAccess.WRITE)
		f.store_8(1)
		f.close()
	shell._clean_house_temps(folder, now)
	var ok := dir.get_files().size() == keep.size() + 1
	shell._clean_house_temps(folder, now + 7200)
	ok = ok and not dir.file_exists(stale)
	for name in keep:
		ok = ok and dir.file_exists(name)
	for name in keep + [stale]:
		if dir.file_exists(name):
			dir.remove(name)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	print("PC temp cleanup ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)
