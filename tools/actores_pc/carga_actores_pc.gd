extends RefCounted
# Per Game instance. The worker loads code only. Keep the audio clip of
# ruedo_mazo reachable even after the initial desktop scene has gone away.
const _RETAINED := [preload("res://assets/diario/aplausos.wav")]
const PACK := "res://scripts/actores_pc.gd"
const TOWN := "res://scripts/pueblo.gd"

var scripts
var town
var _loader
var _pending := false
var _closed := false

func _init(loader = ResourceLoader) -> void:
	_loader = loader

func start(background: bool) -> void:
	if background and not _closed and not _pending and scripts == null:
		_pending = _loader.load_threaded_request(PACK, "GDScript") == OK

func waiting() -> bool:
	return _pending and _loader.load_threaded_get_status(PACK) == ResourceLoader.THREAD_LOAD_IN_PROGRESS

func _take() -> void:
	if not _pending:
		return
	_pending = false
	if _loader.load_threaded_get_status(PACK) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		scripts = _loader.load_threaded_get(PACK)

func close() -> void:
	_closed = true
	_take()
	scripts = null
	town = null

func finish(travelling: bool, expected: int) -> bool:
	if _closed or waiting():
		return false
	_take()
	if scripts == null:
		scripts = _loader.load(PACK)
	if not (scripts is Script) or not scripts.can_instantiate():
		return false
	var constants: Dictionary = scripts.get_script_constant_map()
	if constants.size() != expected:
		return false
	for entry in constants.values():
		if not (entry is Script) or not entry.can_instantiate():
			return false
	town = null
	if travelling:
		town = _loader.load(TOWN)
		if not (town is Script) or not town.can_instantiate():
			return false
	return true
