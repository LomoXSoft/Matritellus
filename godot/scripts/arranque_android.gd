extends RefCounted
## An unfinished Android launch can fail even in Muy baja. Remember the last
## completed checkpoint and bypass the optional shader tour on the next launch.
## This is independent of Settings.data.warm (only a complete tour can set it).
const ExitInfo = preload("res://scripts/salida_android.gd")
const GRAPHICS := ["graphics", "enable", "models", "hud", "day", "lamps", "night", "cleanup", "settle", "first", "title"]
const BUILD := ["build", "houses", "sites", "details", "actors", "props", "traffic", "floor"]

var failed := false
var skip_tour := false
var previous := {}
var stage := ""
var _mark: String
var _report: String
var _key := ""
var _started_ms := 0
var _paused := false
var _history := {}

func _init(mark: String, report: String) -> void:
	_mark = mark
	_report = report
	_history = _read(_report)
	# A valid JSON document can still contain nulls, arrays or numeric keys.
	# A damaged diagnostic must never prevent the next boot.
	for field in ["avoid", "stage_view", "bad_staging"]:
		if not _history.get(field, "") is String:
			_history.erase(field)
	if not FileAccess.file_exists(_mark):
		return
	var old := _read(_mark)
	if not _valid_checkpoint(old):
		old = {}  # Use the same fallback as a pre-checkpoint installation.
	var since := int(old.get("time_ms", int(FileAccess.get_modified_time(_mark)) * 1000))
	var info := ExitInfo.last()
	if int(info.get("time_ms", 0)) < since:
		info = {"known": false}  # Android only has an older process on record.
	var away := ExitInfo.away(info) if info.get("known", false) else bool(old.get("paused", false))
	failed = not away
	previous = {"stage": str(old.get("stage", "legacy")), "key": str(old.get("key", "")),
		"elapsed_ms": int(old.get("elapsed_ms", -1)), "exit": info, "away": away, "skip": bool(old.get("skip", false))}
	_history["last"] = previous
	_write(_report, _history)
	print("boot-android: previous ", JSON.stringify(previous))

## Use the smaller working set on 3 GB devices from the very first launch.
## Also help bigger devices for one retry after a confirmed foreground LMK.
## A SIGKILL, missing exit data or a background eviction alone is ambiguous.
static func memtotal_gib(text: String) -> float:
	# MemAvailable changes under pressure and must never select the hardware class.
	var line := text.get_slice("\n", 0).strip_edges()
	if not line.begins_with("MemTotal:") or not line.ends_with("kB"):
		return -1.0
	var kb := line.trim_prefix("MemTotal:").trim_suffix("kB").strip_edges()
	if not kb.is_valid_int() or int(kb) <= 0:
		return -1.0
	return float(kb) / 1048576.0

static func small_device(ram_gib: float) -> bool:
	return ram_gib > 0.0 and ram_gib <= 3.25

func compact(ram_gib: float) -> bool:
	var info: Dictionary = previous.get("exit", {})
	return small_device(ram_gib) or (failed and info.get("known", false) and info.get("reason", 0) == ExitInfo.LOW_MEMORY)

func begin(key: String, simulate := false) -> void:
	_key = key
	_started_ms = Time.get_ticks_msec()
	if simulate:
		previous = {"stage": "models", "key": key, "exit": {"known": false}, "simulated": true}
		failed = true
		print("boot-android: simulated previous interruption")
	# Pre-checkpoint versions left only an ISO timestamp. Give that player
	# a way in on upgrade too. New markers are scoped to one shader key.
	if failed and (previous.stage == "legacy" or (previous.stage in GRAPHICS and previous.key == key)):
		_history["avoid"] = key
		_write(_report, _history)
	skip_tour = _history.get("avoid", "") == key
	print("boot-android: skip_tour=", skip_tour, " key=", key)
	checkpoint("build")

## The tester can photograph this code on the next loading screen before
## the menu is available. The number is Android's ApplicationExitInfo reason.
func badge() -> String:
	if not failed:
		return ""
	return " · %s/%s" % [previous.stage, str(previous.exit.get("reason", "?"))]

func checkpoint(next: String) -> void:
	if _key == "":
		return
	stage = next
	var elapsed := Time.get_ticks_msec() - _started_ms
	_write(_mark, {"stage": stage, "key": _key, "skip": skip_tour, "paused": _paused,
		"time_ms": int(Time.get_unix_time_from_system() * 1000), "elapsed_ms": elapsed})
	print("boot-android: stage=", stage, " ms=", elapsed, " paused=", _paused)

func pause(on: bool) -> void:
	if _paused != on:
		_paused = on
		checkpoint(stage)

func finish() -> void:
	_key = ""
	if FileAccess.file_exists(_mark):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_mark))

static func _valid_checkpoint(data: Dictionary) -> bool:
	var phase = data.get("stage")
	if not phase is String or (phase not in GRAPHICS and phase not in BUILD):
		return false
	if not data.get("key") is String or data["key"].is_empty():
		return false
	for field in ["time_ms", "elapsed_ms"]:
		var number = data.get(field, 0)
		if not (number is int or number is float) or not is_finite(float(number)) or number < 0 or number > 9007199254740991:
			return false
	return data.get("skip", false) is bool and data.get("paused", false) is bool

static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > 16384:
		return {}
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return {}  # old plain-text timestamp, or an incomplete write
	return json.data

## Never truncate the previous checkpoint if the process dies during I/O.
static func _write(path: String, value: Dictionary) -> void:
	var dst := ProjectSettings.globalize_path(path)
	var f := FileAccess.open(dst + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	var bytes := JSON.stringify(value).to_utf8_buffer()
	f.store_buffer(bytes)
	f.flush()
	var complete := f.get_error() == OK and f.get_length() == bytes.size()
	f.close()
	if not complete:
		DirAccess.remove_absolute(dst + ".tmp")
		return
	if DirAccess.rename_absolute(dst + ".tmp", dst) != OK:
		push_warning("boot-android: cannot replace " + path.get_file())
