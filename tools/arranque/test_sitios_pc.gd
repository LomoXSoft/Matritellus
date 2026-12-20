extends SceneTree
## Godot --headless --path godot --script <absolute path to this file> -- --selftest
## Exercise a small graph through the real wrapper, without loading the town or
## touching its caches. The existing prueba_sitios_plaza.gd checks a full site.

class Fixture extends Node3D:
	var real_ocre
	var lamp_spots := []
	var extra_props := []
	var sin_muebles := []

	func _build_real_ocre() -> void:
		set_meta("builds", get_meta("builds", 0) + 1)
		real_ocre = load("res://scripts/real_ocre.gd").new()
		real_ocre.W = self
		real_ocre.panes = 7
		add_child(real_ocre)
		var shape := MeshInstance3D.new()
		shape.mesh = BoxMesh.new()
		real_ocre.add_child(shape)
		lamp_spots.append(Vector2(2, 3))

var checks := 0
var failed := 0
var cache
var path := "user://test_sitios_pc_%d" % OS.get_process_id()
var file := path + "/_build_real_ocre.bin"

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if not OS.get_cmdline_user_args().has("--selftest"):
		push_error("Use -- --selftest")
		quit(2)
		return
	var world = load("res://scripts/world.gd")
	for platform in ["Windows", "Linux"]:
		for mode in ["--preparar", "--timing"]:
			var args := PackedStringArray([mode])
			_check(world._use_place_cache(args, platform, false), platform + mode)
			_check(not world._use_place_cache(args, platform, true), "editor")
		for opt in ["--sin-sitios-cache", "--selftest", "--cache-envio", "--sitios-medida"]:
			_check(not world._use_place_cache(PackedStringArray([opt]), platform, false), opt)
	_check(not world._use_place_cache(PackedStringArray(), "Android", false), "Android default")
	_check(world._use_place_cache(PackedStringArray(["--sitios-cache"]), "Android", false), "Android package")
	_check(world._use_place_cache(PackedStringArray(["--sitios-cache", "--selftest"]), "Linux", true), "editor override")
	_check(not world._use_place_cache(PackedStringArray(["--sitios-cache", "--sin-sitios-cache"]), "Windows", false), "negative override")
	cache = load("res://scripts/sitios_cache.gd")
	cache._dir = path
	cache._said = true
	cache._baking = false
	cache._ship_key = ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	await _step(true)
	if FileAccess.file_exists(file):
		await _roundtrip()
	else:
		_check(false, "first write")
	for name in [file, file + ".%d.tmp" % OS.get_process_id(), path]:
		var absolute := ProjectSettings.globalize_path(name)
		if FileAccess.file_exists(name) or DirAccess.dir_exists_absolute(absolute):
			DirAccess.remove_absolute(absolute)
	print("SITIOS PC ", checks, " checks, ", failed, " failed")
	quit(1 if failed else 0)

func _step(build: bool) -> void:
	var site := Fixture.new()
	var steps: Array = cache.wrap(site, [["house", site._build_real_ocre]], true, false)
	await steps[0][1].call()
	_check(site.get_meta("builds", 0) == int(build), "builder runs only on a miss")
	_check(site.get_child_count() == 1 and site.real_ocre.panes == 7 and site.real_ocre.W == site, "one live place")
	_check(site.real_ocre.get_child_count() == 1 and site.real_ocre.get_child(0).mesh is BoxMesh, "mesh")
	_check(site.lamp_spots == [Vector2(2, 3)], "one list entry")
	site.free()

func _roundtrip() -> void:
	var pristine := FileAccess.get_file_as_bytes(file)
	await _step(false)
	_check(pristine == FileAccess.get_file_as_bytes(file), "warm read is read-only")
	var f := FileAccess.open(file, FileAccess.READ)
	var header: Dictionary = f.get_var(false)
	var packed := f.get_buffer(f.get_32())
	f.close()
	_check(not cache._publish(file, header, PackedByteArray()), "reject empty data")
	_check(pristine == FileAccess.get_file_as_bytes(file), "bad write preserves previous cache")
	for fault in ["short", "header", "truncated", "checksum", "key", "step", "fingerprint", "malformed_version", "malformed_hash"]:
		var h := header.duplicate(true)
		match fault:
			"short", "header", "truncated":
				var broken := pristine.slice(0, 3 if fault == "short" else pristine.size() - 1)
				if fault == "header":
					broken.encode_u32(0, broken.size())
				f = FileAccess.open(file, FileAccess.WRITE)
				f.store_buffer(broken)
				f.close()
			"checksum": h.hash += 1
			"malformed_version": h.v = "bad"
			"malformed_hash": h.hash = "bad"
			"key": h.key = "stale"
			"step": h.step = "_build_ies"
			"fingerprint": h.fp.shapes += 1
		if h != header:
			_check(cache._publish(file, h, packed), "write fixture " + fault)
		await _step(true)
		await _step(false)
		_check(not FileAccess.file_exists(file + ".%d.tmp" % OS.get_process_id()), "no temporary file after " + fault)
