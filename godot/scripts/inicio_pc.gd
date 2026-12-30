extends Node
## Only the initial desktop scene. Trips keep using main.tscn directly.
## Load the same packed scene behind the skippable studio logo. Nothing
## instantiates the world until the language and update gates in Game.
const MAIN := "res://main.tscn"
const Intro = preload("res://scripts/intro.gd")
## Small dependencies of Game's scripts. Resolve them on the main thread
## before requesting main.tscn so its loader only has scripts to compile.
const _MAIN_RESOURCES := [
	preload("res://scripts/retrato_chiki.gdshader"),
	preload("res://scripts/climatizada_agua.gdshader"),
	preload("res://assets/fuentes/KaushanScript-Regular.ttf"),
	preload("res://assets/agenda/piezas.png"),
	preload("res://assets/kebab/mueble_pottedPlant.glb"),
	preload("res://assets/casa/mueble_lampRoundTable.glb"),
	preload("res://assets/toti/rotulo.png"),
	preload("res://assets/miguelangel/letrero.png"),
	preload("res://assets/correos/corto.png"),
	preload("res://assets/tinf_mural/flor.png"),
	preload("res://assets/diario/aplausos.wav"),
	preload("res://scripts/luces_real.gdshader"),
	preload("res://assets/brofost/helados.svg"),
	preload("res://assets/brofost/rotulo.svg"),
	preload("res://assets/primo/primo_arm.svg"),
	preload("res://assets/primo/primo_pri.svg"),
	preload("res://assets/navidad/aguinaldo.ogg"),
	preload("res://assets/navidad/banda.ogg"),
	preload("res://assets/navidad/desfile_copos.ogg"),
	preload("res://assets/navidad/desfile_estrella.ogg"),
	preload("res://assets/navidad/desfile_mantecaos.ogg"),
	preload("res://assets/navidad/desfile_nevada.ogg"),
	preload("res://assets/navidad/desfile_parchis.ogg"),
	preload("res://assets/navidad/desfile_regalos.ogg"),
	preload("res://assets/navidad/desfile_reyes.ogg"),
	preload("res://assets/navidad/desfile_trineo.ogg"),
	preload("res://assets/navidad/palmas.ogg"),
	preload("res://assets/navidad/sala.ogg"),
]
var _scene: PackedScene
var _pending := false
var _intro := false
var _timing := OS.get_cmdline_user_args().has("--timing")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if _timing:
		print("boot: shell ", Time.get_ticks_msec())
	if not Settings.testing:
		_clean_house_temps("user://", int(Time.get_unix_time_from_system()))
	if Settings.installer_boot:
		get_tree().auto_accept_quit = false
	if Settings.testing or args.has("--trailer") or args.has("--sin-intro-paralela") or DisplayServer.get_name() == "headless":
		_start.call_deferred()
		return
	var loading := Label.new()
	add_child(loading)
	loading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	loading.text = Loc.t("install_prepare" if Settings.installer_boot else "loading")
	# New players choose the language first and see the original intro later.
	_intro = not Settings.installer_boot and not Settings.fresh and not Settings.intro_seen
	if _intro:
		var logo := Intro.new()
		logo.finished.connect(_finish_logo)
		add_child(logo)
	_pending = ResourceLoader.load_threaded_request(MAIN, "PackedScene") == OK
	if not _pending and not _intro:
		_start.call_deferred()

# An interrupted installer can leave a partial file as big as the entire
# house cache. Only reap our own naming pattern after a grace period.
static func _clean_house_temps(folder: String, now: int) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	for file in dir.get_files():
		if not file.begins_with("casas.cache.") or not file.ends_with(".tmp"):
			continue
		var id := file.trim_prefix("casas.cache.").trim_suffix(".tmp")
		if not id.is_valid_int() or id.length() > 10:
			continue
		var pid := id.to_int()
		if pid <= 0 or pid > 2147483647 or str(pid) != id or dir.is_link(file):
			continue
		var modified := FileAccess.get_modified_time(folder.path_join(file))
		if modified > 0 and now - modified >= 3600 and pid != OS.get_process_id() and not OS.is_process_running(pid):
			dir.remove(file)

func _finish_logo() -> void:
	_intro = false
	Settings.intro_seen = true
	if _timing:
		print("boot: logo ended ", Time.get_ticks_msec())
	if not _pending:
		_start.call_deferred()

func _process(_delta: float) -> void:
	if not _pending:
		return
	var status := ResourceLoader.load_threaded_get_status(MAIN)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	_pending = false
	# Consume the request even on failure. _start can then retry synchronously.
	if status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_scene = ResourceLoader.load_threaded_get(MAIN) as PackedScene
	if _timing:
		print("boot: scene loaded ", Time.get_ticks_msec())
	if not _intro:
		_start.call_deferred()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and Settings.installer_boot:
		get_tree().quit(3)

func _exit_tree() -> void:
	if _pending:
		ResourceLoader.load_threaded_get(MAIN)
		_pending = false

func _start() -> void:
	if _scene == null:
		_scene = load(MAIN)
	if _scene == null or get_tree().change_scene_to_packed(_scene) != OK:
		push_error("Could not load main scene")
		get_tree().quit(2)
