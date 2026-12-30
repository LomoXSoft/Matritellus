extends SceneTree
## Godot --headless --path godot --script <absolute path to this file> -- --selftest --android-carga --calentar
## Only test-owned marker files are written. No Android device or 3D viewport needed.
const Boot = preload("res://scripts/arranque_android.gd")
const ExitInfo = preload("res://scripts/salida_android.gd")
const KEY := "1|test|GPU|0.5.6"
var prefix := "user://test_boot_%s_" % OS.get_process_id()
var mark := prefix + "marker.txt"
var report := prefix + "report.json"
var total := 0
var failed := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		push_error(label)

func _reset() -> void:
	for path in [mark, report, mark + ".tmp", report + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	ExitInfo.fake = {"known": false}

func _exit(reason: int, importance := 100, offset_ms := 100) -> void:
	ExitInfo.fake = {"known": true, "reason": reason, "importance": importance,
		"time_ms": int(Time.get_unix_time_from_system() * 1000) + offset_ms}

func _run() -> void:
	var settings = root.get_node("Settings")
	if not settings.testing_boot or not OS.get_cmdline_user_args().has("--calentar"):
		push_error("Use -- --selftest --android-carga --calentar")
		quit(1)
		return
	var warmer = load("res://scripts/calentar.gd")
	for script in ["game", "prueba_android_carga", "settings", "calentar"]:
		var code = load("res://scripts/" + script + ".gd")
		_check(code != null and code.can_instantiate(), "cannot instantiate " + script)
	_check(settings.android_boot == null and warmer.needed(), "PC ignores Android policy")
	_check(Boot.small_device(2.72) and Boot.small_device(3.0) and not Boot.small_device(3.7)
		and not Boot.small_device(-1.0) and not Boot.small_device(0.0), "physical memory classes")
	_check(Boot.small_device(Boot.memtotal_gib("MemTotal:  2949120 kB\nMemFree: 734 kB")), "3 GB before first boot")
	_check(Boot.memtotal_gib("MemTotal:\t7579504 kB\nMemAvailable: 100 kB") > 7.2, "Realme physical RAM")
	_check(Boot.small_device(3.25) and not Boot.small_device(3.2501), "compact RAM threshold")
	for invalid in ["", "MemAvailable: 512 kB", "MemTotal: -2 kB", "MemTotal: 123", "MemTotal: ? kB"]:
		_check(Boot.memtotal_gib(invalid) == -1.0, "unknown RAM stays unknown")
	for stage in Boot.GRAPHICS + Boot.BUILD:
		_reset()
		var first := Boot.new(mark, report)
		first.begin(KEY)
		first.checkpoint(stage)
		_exit(3)
		var next := Boot.new(mark, report)
		next.begin(KEY)
		_check(next.failed and next.skip_tour == (stage in Boot.GRAPHICS), "wrong recovery at " + stage)
		_check(next.badge().contains(stage + "/3"), "missing diagnostic for " + stage)
		_check(next.compact(7.5), "foreground low memory retry at " + stage)
		next.finish()
		next.checkpoint("title")
		_check(not FileAccess.file_exists(mark), "late checkpoint revived a clean launch")
		var again := Boot.new(mark, report)
		_check(not again.compact(7.5) and again.compact(2.8), "healthy boot restores device budget")
		again.begin(KEY)
		_check(not again.failed and again.skip_tour == next.skip_tour, "recovery forgotten on clean restart")
		again.finish()
		var upgrade := Boot.new(mark, report)
		upgrade.begin(KEY + ".new")
		_check(not upgrade.skip_tour and upgrade.badge() == "", "recovery leaked across shader keys")
	for event in [[10, 100, false], [11, 100, false], [3, 400, false], [5, 400, true], [6, 100, true], [4, 100, true]]:
		_reset()
		var interrupted := Boot.new(mark, report)
		interrupted.begin(KEY)
		interrupted.checkpoint("hud")
		_exit(event[0], event[1])
		var retry := Boot.new(mark, report)
		_check(not retry.compact(7.5), "background eviction or unrelated crash did not change budget")
		retry.begin(KEY)
		_check(retry.failed == event[2] and retry.skip_tour == event[2], "wrong exit handling " + str(event))
	_reset()
	var paused := Boot.new(mark, report)
	paused.begin(KEY)
	paused.checkpoint("day")
	paused.pause(true)
	_check(not Boot.new(mark, report).failed, "paused launch counted when Android has no data")
	paused.pause(false)
	_exit(10, 100, -60000)
	var stale := Boot.new(mark, report)
	_check(stale.failed and stale.badge().contains("day/?"), "stale exit attached to a new death")
	stale.begin(KEY + ".new")
	_check(not stale.skip_tour, "different GPU inherited the failed launch")
	_reset()
	var legacy := FileAccess.open(mark, FileAccess.WRITE)
	legacy.store_string(Time.get_datetime_string_from_system())
	legacy.close()
	var migrated := Boot.new(mark, report)
	migrated.begin(KEY)
	_check(migrated.skip_tour and migrated.badge().contains("legacy"), "legacy marker did not migrate")
	for field in ["elapsed_ms", "time_ms", "paused", "skip", "key", "stage"]:
		_reset()
		var malformed := {"stage": "actors", "key": KEY, "paused": false, "skip": false, "time_ms": 1, "elapsed_ms": 5}
		malformed[field] = null
		Boot._write(mark, malformed)
		var recovered := Boot.new(mark, report)
		recovered.begin(KEY)
		_check(recovered.skip_tour and recovered.badge().contains("legacy/?"), "corrupt marker field " + field)
		recovered.finish()
	_reset()
	Boot._write(report, {"avoid": [], "stage_view": true, "bad_staging": 3})
	var invalid_history := Boot.new(mark, report)
	invalid_history.begin(KEY)
	_check(not invalid_history.failed and not invalid_history.skip_tour, "bad history blocked healthy start")
	invalid_history.checkpoint("night")
	var partial := FileAccess.open(mark + ".tmp", FileAccess.WRITE)
	partial.store_string('{"stage":"first"')
	partial.close()
	var from_previous := Boot.new(mark, report)
	from_previous.begin(KEY)
	_check(from_previous.skip_tour and from_previous.badge().contains("night/?"), "incomplete write replaced checkpoint")
	_check(not FileAccess.file_exists(mark + ".tmp"), "temporary checkpoint orphaned")
	from_previous.finish()
	_reset()
	for option in settings.GRAPHICS:
		settings.data[option] = settings.PRESETS[0][option]
	var original: Dictionary = settings.data.duplicate(true)
	settings.android_boot = Boot.new(mark, report)
	settings.boot_mark(true, KEY)
	_check(warmer.needed(), "a healthy forced tour was skipped")
	settings.boot_stage("night")
	_exit(5)
	settings.android_boot = Boot.new(mark, report)
	_check(not settings.first_and_safe(settings.android_boot.failed, false), "already in preset 0")
	settings.boot_mark(true, KEY)
	_check(settings.skip_tour() and not warmer.needed(), "forced tour won over a recorded crash")
	_check(settings.data == original, "graphics settings or warm key changed")
	settings.boot_stage("title")
	settings.boot_mark(false)
	_check(not FileAccess.file_exists(mark), "completion left a marker")
	_reset()
	var simulated := Boot.new(mark, report)
	simulated.begin(KEY, true)
	_check(simulated.skip_tour, "lab simulation did not bypass the tour")
	_reset()
	settings.android_boot = null
	ExitInfo.fake = null
	print("ANDROID RECOVERY ", total, " checks, ", failed, " failed")
	quit(1 if failed else 0)
