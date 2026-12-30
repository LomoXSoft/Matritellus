extends Node
## The first time shadows are put on, on a phone: «Buscando sombra pa la siesta…» (the words are the user's, 27 Dec 2026;
## Optimización). A phone starts at Muy baja, with none, and that is what its shaders are made for at the first loading
## (calentar.gd). With shadows every material needs others, and they were made the first time each was seen, while you
## drove: stops of up to two seconds. Now shadows asked for in the menu, or by saying yes to better graphics
## (subir_calidad.gd), wait until you are on foot with nothing going on, or at the title; this board comes up, all of them
## are made at once (muestrario.gd), and they are put on. Once for each version of the game. It stays LIMIT at most: what
## the town wears least may be left, and is made when it is first seen.
## A computer never sees it: its renderer makes them on the side.

const Muestrario = preload("res://scripts/muestrario.gd")
const Cartel = preload("res://scripts/siesta_cartel.gd")
const Calentar = preload("res://scripts/calentar.gd")
const CALM := 0.6                                # seconds of nothing going on before it comes up
const MARK := "sombras"                          # in the settings: the version whose shadows have been made
const Goteo = preload("res://scripts/goteo.gd")
const LIMIT := 18000                             # milliseconds the board may stay: what is seen most is made first

var G
var on := false                                  # the board is up
var forced: bool = OS.get_cmdline_user_args().has("--siesta")      # (a test, on a computer)
var tiles = null
var board: Control
var limit := LIMIT
var took := 0                                    # milliseconds, the last time (the test)
var parts := ""                                  # where the time went (the test)
var _calm := 0.0
var told := false                                # that they will come later has been said
var _busy := 0.0
var goteo                                        # the first night's, one at a time and beforehand

func setup(game) -> void:
	G = game
	goteo = Goteo.new()
	add_child(goteo)
	goteo.setup(game, self)
	process_mode = Node.PROCESS_MODE_ALWAYS

## the graphics chip as the driver tells it: [name, maker] (a test says another)
var chip: Array = [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor()]

## PowerVR's own compiler falls, and the game with it, on some phones (a Motorola moto g64y in 0.7.0; godot#102413, open): there
## nothing is made beforehand, which is hundreds of chances of it. Shadows asked for are put on at once, and each thing's are made
## when it is seen (29 Dec 2026)
func _frail() -> bool:
	var who := ("%s %s" % chip).to_lower()
	return "powervr" in who or "imagination" in who or "bxm-8-256" in who

## Also cover the independent weather preview, even with shadows off.
## A previous graphics failure must not replay it on the recovery boot.
func skip_previews() -> bool:
	return Settings.compact_memory or Settings.skip_tour() or ((forced or OS.has_feature("android")) and _frail())

func _here() -> bool:
	return _phone() and not Settings.compact_memory and not _frail()

## only where shadows make a phone's renderer start again
func _phone() -> bool:
	if RenderingServer.get_current_rendering_method() != "gl_compatibility" or Settings.skip_tour():
		return false
	return forced or (not Settings.testing and (OS.has_feature("mobile") or Settings.phone_flag))

static func made() -> bool:
	return String(Settings.data.get(MARK, "")) == Calentar.key()

## the shadows are made (the loading made them, with shadows on already: calentar.gd; or this)
static func mark() -> void:
	Settings.data[MARK] = Calentar.key()

## game.gd apply_graphics: the shadows asked for are not put on yet
func holds() -> bool:
	return not on and int(Settings.data["shadows"]) > 0 and not made() and _here() and not (G._warming and Calentar.needed())

## at the title's first page, or in the town on foot with nothing on the screen, no errand and nobody after you
func _free() -> bool:
	if G._ask != null or G.cine_lock or G.indoors or G.coop or get_tree().paused:
		return false
	if G.phase == "title":
		return G.menu.visible and G.menu.page == "main"
	return G.phase in ["play", "free"] and not G.paused and not G.menu.visible and G.dlg == null and G.phone_call == null and G.in_car == null \
		and G.side == null and not G.map_open and (G.coop_local == null or not G.coop_local.active) \
		and (G.epilogo == null or not G.epilogo.on)

func _process(dt: float) -> void:
	if on or G == null or not G._booted:
		return
	if not holds():
		told = false
		_calm = 0.0
		_busy = 0.0
		return
	if not _free():
		_calm = 0.0
		_tell(dt)
		return
	_calm += minf(dt, 0.1)
	if _calm >= CALM:
		_calm = 0.0
		run()

## asked for while driving or in the middle of something: said once, or the setting would seem not to work
func _tell(dt: float) -> void:
	if told or not (G.phase in ["play", "free"]) or G.paused or G.menu.visible or G.map_open or G.dlg != null or G._ask != null or G.phone_call != null or G.cine_lock:
		_busy = 0.0
		return
	_busy += minf(dt, 0.1)
	if _busy >= CALM:
		told = true
		G.hud.toast(Loc.t("siesta_luego"), 6.0)

func run() -> void:
	var tree := get_tree()
	var cam := get_viewport().get_camera_3d()
	if on or cam == null:
		return
	var t0 := Time.get_ticks_msec()
	on = true
	tree.paused = true
	var layer := CanvasLayer.new()
	layer.layer = 96                             # (over the touch buttons)
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	board = Cartel.new()
	layer.add_child(board)
	for i in 2:
		await tree.process_frame
	# the town is out of the picture while the tiles are made: all of it at once was one stop of many seconds
	# (a camera leaves out the lights of the layers it does not see, too: without this the samples had no sun and were of no use)
	var saw := cam.cull_mask
	var cast: int = G.sun.shadow_caster_mask
	var suns: Array = [G.sun] if G.luz_fx == null else [G.sun, G.luz_fx.bounce]
	var layers: Array = suns.map(func(l): return l.layers)
	cam.cull_mask = Muestrario.LAYER
	G.sun.shadow_caster_mask = Muestrario.LAYER
	for l in suns:
		l.layers |= Muestrario.LAYER
	G.apply_graphics()                           # (the shadows, now that nothing holds them)
	tiles = Muestrario.new()
	await tiles.run(cam, G, func(f: float) -> void: board.set_progress(f * 97.0), limit)
	parts = tiles.parts                          # (now: it goes by itself at the end of this frame)
	tiles = null
	if is_instance_valid(cam):
		cam.cull_mask = saw
	G.sun.shadow_caster_mask = cast
	for i in suns.size():
		suns[i].layers = layers[i]
	for i in 3:                                  # what is before you, whole, still behind the board
		var f := Time.get_ticks_msec()
		await tree.process_frame
		parts += ", pueblo %d" % (Time.get_ticks_msec() - f)
	board.set_progress(100.0)
	mark()
	if not Settings.testing:
		Settings.save()
	took = Time.get_ticks_msec() - t0
	var since := Time.get_ticks_msec()           # (the shade gets to the chair: it is seen to end)
	while board.shade < 0.99 and Time.get_ticks_msec() - since < 900:
		await tree.process_frame
	layer.queue_free()
	board = null
	on = false
	tree.paused = false
	if OS.get_cmdline_user_args().has("--timing"):
		print("siesta: %d ms: %s" % [took, parts])
