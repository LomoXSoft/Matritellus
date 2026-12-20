extends SceneTree
# Optional engine test against a prepared, isolated PC copy only.
# --headless --path <copy> --script <absolute path to prueba_carga.gd> -- --selftest

class FakeLoader extends RefCounted:
	var status: int = ResourceLoader.THREAD_LOAD_LOADED
	var request_error: int = OK
	var async_result
	var catalog
	var village
	var requests := 0
	var gets := 0
	var retries := 0
	var trips := 0

	func load_threaded_request(_path, _hint):
		requests += 1
		return request_error

	func load_threaded_get_status(_path):
		return status

	func load_threaded_get(_path):
		gets += 1
		return async_result

	func load(path):
		if path.ends_with("/pueblo.gd"):
			trips += 1
			return village
		retries += 1
		return catalog

var errors := 0
var checks := 0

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
	var job = load("res://scripts/carga_actores_pc.gd")
	var group = load("res://scripts/actores_pc.gd")
	var village = load("res://scripts/pueblo.gd")
	if job == null or group == null or village == null:
		quit(2)
		return
	var real = job.new()
	real.start(true)
	var start := Time.get_ticks_msec()
	while real.waiting() and Time.get_ticks_msec() - start < 30000:
		await process_frame
	_check(real.finish(false, 91), "engine resource request")
	real.close()
	for target in [false, true, false]:
		var f := FakeLoader.new()
		f.async_result = group
		f.village = village
		var stage = job.new(f)
		stage.start(true)
		stage.start(true)
		_check(stage.finish(target, 91), "Madridejos / Camuñas / Madridejos")
		_check(stage.scripts == group and f.requests == 1 and f.gets == 1 and not f.retries, "single request")
		_check(f.trips == int(target) and (stage.town == village) == target, "travel only")
		stage.close()
		_check(stage.town == null and stage.scripts == null, "drop references")
	for state in [ResourceLoader.THREAD_LOAD_IN_PROGRESS, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED]:
		var f := FakeLoader.new()
		f.status = state
		var stage = job.new(f)
		stage.start(true)
		if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_check(stage.waiting() and not stage.finish(false, 91) and not f.gets, "pending request")
		stage.close()
		stage.close()
		_check(f.gets == int(state != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE), "drain once")
		_check(not stage.finish(true, 91) and not f.trips and not f.retries, "no retry on cancellation")
	for mode in ["failed", "invalid", "rejected", "sync", "missing", "incomplete", "bad_trip"]:
		var f := FakeLoader.new()
		f.catalog = null if mode == "missing" else group
		f.status = ResourceLoader.THREAD_LOAD_INVALID_RESOURCE if mode == "invalid" else ResourceLoader.THREAD_LOAD_FAILED
		if mode == "rejected":
			f.request_error = ERR_UNAVAILABLE
		var stage = job.new(f)
		stage.start(mode != "sync")
		_check(stage.finish(mode == "bad_trip", 90 if mode == "incomplete" else 91) == (mode not in ["missing", "incomplete", "bad_trip"]), "fallback " + mode)
		_check(f.retries == 1 and f.gets == int(mode not in ["invalid", "rejected", "sync"]), "request pairing " + mode)
		stage.close()
	print("actors PC checks ", checks, " failures ", errors)
	quit(1 if errors else 0)
