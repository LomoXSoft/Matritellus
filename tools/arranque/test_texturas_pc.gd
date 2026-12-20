extends SceneTree
## --headless --path godot --script .../test_texturas_pc.gd -- --selftest --sitios-cache
var checks := 0
var errors := 0
var folder := "user://test_texturas_pc_%d" % OS.get_process_id()

func _init() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		printerr("FAIL ", label)

func _run() -> void:
	if not OS.get_cmdline_user_args().has("--selftest"):
		quit(2)
		return
	var world = load("res://scripts/world.gd")
	var store = load("res://scripts/texturas_pc.gd")
	world._cache_sitios = false # No files outside the temporary directory.
	var w = world.new()
	w._tex("earth")
	var noise: PackedByteArray = w._noise
	_check(not noise.is_empty(), "noise generated")
	var cache = store.new(noise, folder)
	var expected := {}
	var kinds: Array = store.RGB.duplicate()
	kinds.append(store.OVERLAY)
	seed(45678)
	var roll := randi()
	seed(45678)
	for kind: String in kinds:
		var paint := Callable(w, "_paint_plaster") if kind == store.OVERLAY else Callable(w, "_paint_texture").bind(kind)
		expected[kind] = paint.call()
		_check(cache.pixels(kind, paint) == expected[kind], kind + " fresh")
	_check(cache.writes == kinds.size(), "every image persisted")
	_check(randi() == roll, "painting does not advance global RNG")
	cache = store.new(noise, folder)
	var missing := func(): return PackedByteArray()
	for kind: String in kinds:
		_check(cache.pixels(kind, missing) == expected[kind], kind + " restored bytes")
	_check(cache.reads == kinds.size() and cache.writes == 0, "read-only hits")
	w._tex_cache.clear()
	w._paint_cache = cache
	var earth = w._tex("earth")
	_check(earth.get_size() == Vector2(256, 256) and w._tex("earth") == earth, "same texture instance")
	_check(w._plaster().get_data() == expected[store.OVERLAY], "RGBA overlay with shared noise")
	_check(cache.reads == kinds.size() + 2, "both constructors read pixels")
	var file := folder + "/earth.pix"
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_8(0)
	f.close()
	var earth_fn := Callable(w, "_paint_texture").bind("earth")
	_check(cache.pixels("earth", earth_fn) == expected.earth and cache.writes == 1, "truncation repaired")
	f = FileAccess.open(file, FileAccess.READ_WRITE)
	f.seek_end(-1)
	var last := f.get_8()
	f.seek_end(-1)
	f.store_8(last ^ 1)
	f.close()
	_check(cache.pixels("earth", earth_fn) == expected.earth and cache.writes == 2, "corruption repaired")
	var changed := noise.duplicate()
	changed[0] ^= 1
	var invalid = store.new(changed, folder)
	_check(invalid.pixels("earth", earth_fn) == expected.earth and invalid.writes == 1, "different noise invalidates cache")
	_check(invalid.pixels("../unexpected", missing).is_empty() and invalid.writes == 1, "exact list of kinds")
	for kind: String in kinds:
		var absolute := ProjectSettings.globalize_path(folder + "/" + kind + ".pix")
		if FileAccess.file_exists(absolute):
			DirAccess.remove_absolute(absolute)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	w.free()
	print("TEXTURAS PC ", checks, " checks, ", errors, " failures")
	quit(1 if errors else 0)
