extends Node
## Autoload. Player settings: display, volumes, language and key bindings. Saved to user://.

const RESOLUTIONS := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]     # (only ever added to: saves keep an index)
const FPS_CAPS := [0, 30, 60, 120, 144]         # 0 = no limit

var path := "user://matritellus_settings.json"
var testing := false
## An installer can time out or be cancelled. It must neither consume a real
## crash marker nor leave one that lowers the player's graphics on next boot.
var installer_boot := OS.get_cmdline_user_args().has("--preparar") and not OS.has_feature("mobile")
var testing_boot := false          # --selftest --android-carga uses the normal mobile preset and boot path
## Matritellus Lite (the user, 5 Dec 2026: "Vamos a probar a añadir una versión Lite con los puntos 1 a 4", and then "Si a
## todos"): a package of its own for the humblest phones (tools/android_copia.py, the export feature "lite": the
## Compatibility renderer, the textures at half), or --lite to try it on a computer. Its graphics are Muy baja, always
## (game.gd shows no rows for them), with a fog at 170 m and fewer neighbours (game.gd), and its settings go to a file of
## their own, so a computer's --lite never touches the game's.
var lite: bool = OS.has_feature("lite") or OS.get_cmdline_user_args().has("--lite")
## A phone's Muy baja goes further than a computer's (the user, 8 Dec 2026: "Sigue yendo muy lento en móviles de
## media-baja gama", and "1 y 2" to Optimización's proposals): what the Lite did, on the game's own renderer -- the town
## drawn to 175 m in a fog, the hills away, half the anonymous neighbours (from the next start). Only Lite still
## fixes the 3D height. Muy baja is told by its far neighbours ("gente" 0). --movil-ligero: on a computer.
var lean_flag: bool = OS.get_cmdline_user_args().has("--movil-ligero")
const LEAN_TALL := 540.0
var lean_force := -1                             # (a self-test's say: 0 never, 1 always; -1 as above)
func lean() -> bool:
	if lean_force >= 0:
		return lean_force == 1
	return lite or ((OS.has_feature("mobile") or lean_flag) and int(data.get("gente", 1)) == 0)
## The set a phone starts in (the same day): Muy baja or Baja -- none higher, as before -- from its graphics chip's
## name and its memory. 6 GB or less goes in Muy baja whatever its chip: the game took 3.1-3.3 GB on the user's 7.5 GB
## phone, most of it swapped out. Unknown chips go by the memory alone. The graphics page says which it was.
var phone_pick := -1
static func phone_tier(gpu: String, ram_gb: float) -> int:
	if ram_gb > 0.0 and ram_gb < 6.5:
		return 0
	var m := RegEx.create_from_string("(adreno|mali|immortalis|xclipse)\\D*?(\\d+)").search(gpu.to_lower())
	if m == null:
		return 1 if ram_gb >= 7.0 else 0
	var n := int(m.get_string(2))
	match m.get_string(1):
		"adreno":                                # (610-644 and 710-722 the cheaper ones; 650/660, 730 on and the 8xx,
			return 1 if (n >= 650 and n < 700) or n >= 730 else 0       # the user's 810 among them, Baja)
		"mali":                                  # (G31-G68 and G610/G615 the cheaper ones; G76-G78, G710 on, Baja)
			return 1 if (n >= 76 and n < 100) or n >= 710 else 0
	return 1                                     # (Immortalis, Xclipse: the dearer phones' chips)

static func phone_ram_gb() -> float:
	var p = OS.get_memory_info().get("physical", -1)
	if int(p) > 0:
		return float(p) / 1073741824.0
	var f := FileAccess.open("/proc/meminfo", FileAccess.READ)      # (Android: Godot gives -1 there; its first line, MemTotal, in kB)
	if f != null:
		var ram := AndroidBoot.memtotal_gib(f.get_buffer(256).get_string_from_utf8())
		if ram > 0.0:
			return ram
	# Android's FileAccess may not open procfs even when the process can read it.
	# Use the same fixed-command fallback as Game.proc_mem(), once at startup.
	if OS.get_name() == "Android":
		var lines := []
		if OS.execute("/system/bin/cat", ["/proc/meminfo"], lines) == 0 and not lines.is_empty():
			return AndroidBoot.memtotal_gib(String(lines[0]))
	return -1.0
## a new install: no settings saved yet (the game asks for its language first, before it looks for a newer version:
## the user, 1 Dec 2026). The self-test pretends one with --idioma.
var fresh := false
var ticks_flag := 0                              # (--fisica=N) the ticks a second whatever the settings say
var steps_flag := 0                              # (--pasos=N) and the most of them in one frame
## the split screen (coop_local.gd start/stop) runs the game's tick at 30 a second, as the phone does: each view draws the
## town again, the frames come slower, and at 60 a second the ticks piled up three a frame (the user, 5 Dec 2026: "en la
## pantalla partida lógica a 30Hz"). --fisica=N still wins.
var split_30 := false
var intro_seen := false                          # so going back to the main menu does not replay the studio logo
## Safe start (the user, 7 Dec 2026, after two players on Windows saw the game close as its loading ended: "Hago el
## arranque seguro y lo de la gráfica integrada"): a mark is left in user:// while the town is built and first drawn
## (game.gd), and taken away once the title has been up a while or the window is closed. Still there at the next
## start: that one died on the way, so this one starts in Muy baja and says so (game.gd _after_intro). And while nobody
## has chosen, a graphics chip built into the processor starts in Baja, as a phone does.
const BOOT_MARK := "user://arranque_en_curso.txt"
## A mark left behind is no death when Android says the game had been put away, or closed by the player, after it
## was left (13 Dec 2026, ImportarCoconia on the RMX5051: Home pressed while the town loads, and Android closing the
## game it no longer shows; its notice of being put away never came, the thread busy building). salida_android.gd.
const Salida = preload("res://scripts/salida_android.gd")
const AndroidBoot = preload("res://scripts/arranque_android.gd")
var android_boot: AndroidBoot
var compact_memory := false
var safe_boot := false                           # (this start was put in Muy baja because the last one died)
var boot_test := ""                              # (the self-test's own mark, so the real one is never touched)
var data := {"res": 0, "fullscreen": false, "vsync": true, "fps": 0, "master": 8, "music": 7, "sfx": 8, "lang": "es", "keys": {},
	"window": 0, "shadows": 2, "textures": 2, "draw": 1, "fov": 55, "fx": 2, "aa": 2, "ssao": true, "glow": true, "scale": 3, "traffic": 1,
	"dynres": false, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "filtro": 0, "foco": true, "dev": false,
	"r9_camera": false, "r9_fx": false, "r9_rumble": true,
	"temblor": true, "bright": 6, "warm": "", "sombras": "", "fisica": 0, "medidor": false, "gente": 1, "luz": 2, "aviso_lento": false, "subir": {}, "movil_v": 0,
	"autoguardado": true}         # (warm: which version of the game has had its shaders made on this graphics card: calentar.gd)

## The graphics options (game.gd, apply_graphics, does what they say). The defaults are the game as it always was.
##   window     0 in a window · 1 full screen (borderless) · 2 full screen, exclusive
##   shadows    0 none · 1 low · 2 medium · 3 high          textures   0 low · 1 medium · 2 high (how sharp they stay)
##   draw       0 short · 1 normal · 2 long · 3 no limit (how far away small things are still drawn)
##   fov        degrees                                     fx         0 no particles · 1 few · 2 all (rain, smoke)
##   aa         0 none · 1 MSAA 2x · 2 MSAA 4x              ssao, glow  on or off
##   scale      the 3D drawn at SCALES[scale] % of the screen and scaled up      traffic    0 light · 1 normal
## (asked for by the user on 14 November 2026:)
##   dynres     the 3D drawn smaller of itself while the frames drop, and back up when there is room (game.gd _dynres)
##   upscale    how the 3D drawn small is brought up to the screen: 0 bilinear · 1 FSR 1 · 2 FSR 2 (only bilinear on a
##              phone, whose renderer has no FSR at all: Godot warns and draws bilinear; the row is hidden there, 1 Dec 2026)
##   lod        far things simplified: the engine's levels of detail, and small details drawn less far
##   occlusion  what is hidden behind the houses is not drawn (the walls of the town stand in front of it)
##   silent     "Modo Silent Hill": a street or two drawn, in a thick fog -- for the humblest machines
## (and, the user, 17 Nov 2026, the title by morning "un poco quemada" on the Steam Machine's television, where the same
## picture is fine on a computer's screen -- a television, or SteamOS stretching the picture for HDR, can push the
## bright colours over the top:)
##   bright     the whole picture, as it goes to the screen, times BRIGHT[bright] (6, 100 %, as it always was): after
##              the tone curve, so that 80 % is 80 % (before it, as the exposure, the curve swallowed most of it). Not
##              part of the presets: it is for the screen, not the machine.
## (and, the user's Realme 14 Pro+ at 8 to 12 frames driving and frozen for seconds, 30 Nov 2026:)
##   fisica     the game's ticks a second: 0, 60 (as it always was) · 1, 30 -- the phone's default. The time goes on the
##              game's own tick (game.gd, the town's 250 neighbours and 100 cars), not on the drawing; at 30 ticks, and
##              no more than two of them in a frame, a phone that cannot keep up goes slower instead of freezing while
##              it catches up. Not part of the presets: it is for the machine, like the brightness is for the screen.
##   medidor    the meter in a corner (medidor.gd): frames, ticks, milliseconds, the parts that took longest
##   gente      the neighbours a long way off: 1 as always (hidden past 185 m, a quarter as often past 55 m) ·
##              0 fewer (past 120 m and 35 m): the processor's share of Muy baja
##   foco       the soft focus (desenfoque.gd): in talks and scenes, on or off. Not part of the
##              presets, and nothing on a phone, whose renderer has none.
## (and, the user, 1 Dec 2026, "La luz del juego la encuentro algo plana" -- luz.gd:)
##   luz        0 the light as it always was · 1 more depth (palette, two-tone shade, haze; Muy baja and Baja) ·
##              2 that and sun rays, warmer lamps (Media and up). A phone stays at 1 at most.
const BRIGHT := [0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.05, 1.1]
const SCALES := [67, 75, 85, 100]
const MIN_SHARPNESS := SCALES[0] / 100.0

## Keep the 0.5.2 file numbering (1..4), including when downgrading.
## The retired 0 (50%) loads as Baja. Menu indices start at zero.
static func scale_from_disk(value: int) -> int:
	return clampi(value - 1, 0, SCALES.size() - 1)

static func scale_to_disk(index: int) -> int:
	return clampi(index, 0, SCALES.size() - 1) + 1

const DRAW := [0.6, 1.0, 1.6, 0.0]               # (0: no limit)
const FOV := [45, 90]
## Ready-made sets: Low, Medium, High (the game as it always was, but for the sun's shadows), Ultra. The user, 16 Nov 2026:
## "Alto a 100 m, Muy Alto a 140 m" -- High draws the sun's shadows to 100 m (they cost a frame a fifth of its time at
## 140 m in 2K), Ultra to 140 m.
const GRAPHICS := ["shadows", "textures", "draw", "fx", "aa", "ssao", "glow", "scale", "traffic", "dynres", "upscale", "lod", "occlusion", "silent", "gente", "luz"]
## (Muy baja, first since 30 Nov 2026: no shadows, no smoothing, the 3D at 67 % and the far neighbours fewer)
const PRESETS := [
	{"shadows": 0, "textures": 1, "draw": 0, "fx": 0, "aa": 0, "ssao": false, "glow": false, "scale": 0, "traffic": 0, "dynres": true, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "gente": 0, "luz": 1},
	{"shadows": 1, "textures": 1, "draw": 0, "fx": 1, "aa": 0, "ssao": false, "glow": false, "scale": 1, "traffic": 0, "dynres": true, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "gente": 1, "luz": 1},
	{"shadows": 2, "textures": 2, "draw": 1, "fx": 2, "aa": 1, "ssao": false, "glow": true, "scale": 3, "traffic": 1, "dynres": true, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "gente": 1, "luz": 2},
	{"shadows": 2, "textures": 2, "draw": 1, "fx": 2, "aa": 2, "ssao": true, "glow": true, "scale": 3, "traffic": 1, "dynres": false, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "gente": 1, "luz": 2},
	{"shadows": 3, "textures": 2, "draw": 2, "fx": 2, "aa": 2, "ssao": true, "glow": true, "scale": 3, "traffic": 1, "dynres": false, "upscale": 1, "lod": false, "occlusion": true, "silent": false, "gente": 1, "luz": 2},
]

const LOW := 1                                  # (where Low and High are in PRESETS)
## A phone's sets (the user, 9 Dec 2026: «Todo», to Optimización's proposals): Muy baja, Baja and Media -- Media and
## Alta measured on the user's RMX5051 at 12-13 fps driving, the same both (its renderer has no SSAO, and their long
## shadows and smoothing are what a phone cannot pay). Its Media: Baja's short shadows (40 m, one split, game.gd), no
## smoothing nor glow, and the rest of a computer's Media: sharper textures, things drawn further, the 3D whole, all
## the smoke and rain, the traffic as it is. --presets-movil: a phone's sets on a computer.
const PHONE_MEDIA := {"shadows": 1, "textures": 2, "draw": 1, "fx": 2, "aa": 0, "ssao": false, "glow": false, "scale": 3, "traffic": 1, "dynres": true, "upscale": 1, "lod": true, "occlusion": true, "silent": false, "gente": 1, "luz": 1}
var phone_flag: bool = OS.get_cmdline_user_args().has("--presets-movil")
func presets() -> Array:
	return [PRESETS[0], PRESETS[1], PHONE_MEDIA] if OS.has_feature("mobile") or phone_flag else PRESETS
const HIGH := 3

## the ways of scaling the 3D up there are here (FSR 1 and 2 are Forward+ only: a phone's renderer has bilinear alone)
func upscalers() -> int:
	return 1 if OS.has_feature("mobile") or RenderingServer.get_current_rendering_method() != "forward_plus" else 3

## which of the ready-made sets the options now are (-1: none of them, set by hand)
func preset() -> int:
	var ps := presets()
	for k in range(ps.size()):
		var same := true
		for key in GRAPHICS:
			if data[key] != ps[k][key]:
				same = false
		if same:
			return k
	return -1

## on to the next (or previous) ready-made set
func step_preset(by: int) -> void:
	var now := preset()
	var ps := presets()
	var top: int = mini(HIGH, ps.size() - 1)
	var k: int = (now + by + ps.size()) % ps.size() if now >= 0 else (top if by > 0 else top - 1)
	for key in GRAPHICS:
		data[key] = ps[k][key]
	apply()
	save()

## the graphics a start begins with: Muy baja if the last start died loading (`died`), Baja if nobody has chosen yet
## and the graphics chip is the processor's own (`adapter`: RenderingDevice.DeviceType, -1 to ask); true if changed
func first_and_safe(died: bool, nobody_chose: bool, adapter := -1) -> bool:
	if adapter < 0:
		adapter = RenderingServer.get_video_adapter_type()
	var want := -1
	if died and preset() != 0:
		want = 0
	elif not died and nobody_chose and not OS.has_feature("mobile") and adapter == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU and (preset() > LOW or preset() == -1):
		want = LOW
	if want < 0:
		return false
	for key in GRAPHICS:
		data[key] = PRESETS[want][key]
	safe_boot = died
	return true

## the safe start's mark: left while the town is built and first drawn, taken away when that went well
func boot_mark(on: bool, warm_key := "") -> void:
	if installer_boot and boot_test == "":
		return
	if android_boot != null and boot_test == "":
		if on:
			android_boot.begin(warm_key, testing_boot and OS.get_cmdline_user_args().has("--simular-fallo-grafico"))
		else:
			android_boot.finish()
		return
	if testing and boot_test == "":
		return
	var p := boot_test if boot_test != "" else BOOT_MARK
	if on:
		var f := FileAccess.open(p, FileAccess.WRITE)
		if f != null:
			f.store_string(Time.get_datetime_string_from_system())
	elif FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

func boot_stage(stage: String) -> void:
	if android_boot != null:
		android_boot.checkpoint(stage)

func skip_tour() -> bool:
	return android_boot != null and android_boot.skip_tour

## the last start died loading: its mark is still there, and Android does not say the game was put away or closed
## by the player after the mark was left (a crash or a hang always is a death; where Android cannot tell, the mark
## alone, as before)
func boot_died(p := BOOT_MARK) -> bool:
	if not FileAccess.file_exists(p):
		return false
	return not Salida.away(Salida.last(), int(FileAccess.get_modified_time(p)) * 1000)

## a number that goes up and down between two ends (the field of view), `by` at a time
func nudge(key: String, by: int, lo: int, hi: int) -> void:
	data[key] = clampi(int(data[key]) + by, lo, hi)
	apply()
	save()

func _ready() -> void:
	if lite:
		path = "user://matritellus_settings_lite.json"
	testing = OS.get_cmdline_user_args().has("--selftest")
	testing_boot = testing and OS.get_cmdline_user_args().has("--android-carga")
	fresh = OS.get_cmdline_user_args().has("--idioma") if testing else not FileAccess.file_exists(path)
	for bus in ["Music", "SFX"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for p in Sfx.get_children():
		if p is AudioStreamPlayer:
			p.bus = "SFX"
	if OS.has_feature("mobile"):              # every phone starts in Muy baja (the user, 9 Dec 2026: «Sí, todos»: on their mid-high
		phone_pick = 0                           # RMX5051 it gave 40-47 fps; Baja 20 driving, a phone's Media 13.5; phone_tier is unused)
	if OS.has_feature("mobile") and (testing or not FileAccess.file_exists(path)):      # a phone, the first time: Low (the game asks a lot of one as it is)
		# (and the self-test on a phone too, since 1 Dec 2026: High's first frames hung a mid-range phone's graphics card)
		for key in GRAPHICS:
			data[key] = PRESETS[LOW if testing and not testing_boot else phone_pick][key]
		data["window"] = 1
		if not testing or testing_boot:
			data["fps"] = 1                      # (30 frames at most: steadier, and a phone that heats less slows less)
			data["movil_v"] = 2
	if OS.has_feature("mobile"):                 # (and 30 ticks a second, also where the settings were saved before there was the choice)
		data["fisica"] = 1
	for arg in OS.get_cmdline_user_args():      # (--fisica=N, --pasos=N: the ticks a second and most in a frame, to measure what a phone keeps up with)
		if arg.begins_with("--fisica="):
			ticks_flag = int(arg.substr(9))
		if arg.begins_with("--pasos="):
			steps_flag = int(arg.substr(8))
	if (not testing or OS.get_cmdline_user_args().has("--ajustes-jugador")) and FileAccess.file_exists(path):      # (--ajustes-jugador: a test with the player's own graphics settings; it saves none)
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			fresh = bool(d.get("fresh", false))  # (saved by the installer's own run, --preparar: still nobody has chosen)
			for k in data:
				if d.has(k):
					data[k] = d[k]
			if d.has("scale"):
				data["scale"] = scale_from_disk(int(d["scale"]))
			if not d.has("luz"):                 # (saved before there was the choice: as its set would have it)
				data["luz"] = 1 if int(data["shadows"]) <= 1 else 2
			if not d.has("window"):              # (settings saved before there were three kinds of window)
				data["window"] = 1 if bool(d.get("fullscreen", false)) else 0
			if preset() == -1 and int(data["shadows"]) == 3:      # (High as it was before 16 Nov 2026, shadows to 140 m: High still)
				data["shadows"] = 2
				if preset() != HIGH:
					data["shadows"] = 3
	var moved := false
	if OS.has_feature("mobile") and not testing and int(data.get("movil_v", 0)) < 1:      # (a phone set up before 8 Dec 2026:
		if preset() == LOW:                      # still at the Baja it was given, its own set now; 30 frames at most)
			for key in GRAPHICS:
				data[key] = PRESETS[phone_pick][key]
		if int(data["fps"]) == 0:
			data["fps"] = 1
		data["movil_v"] = 1
		moved = true
	if OS.has_feature("mobile") and not testing and int(data.get("movil_v", 0)) < 2:      # (9 Dec 2026: a phone in a
		for k in range(2, PRESETS.size()):       # computer's Media, Alta or Ultra goes to a phone's Media)
			var same := true
			for key in GRAPHICS:
				if data[key] != PRESETS[k][key]:
					same = false
			if same:
				for key in GRAPHICS:
					data[key] = PHONE_MEDIA[key]
		data["movil_v"] = 2
		moved = true
	if OS.has_feature("android"):
		if not testing:
			android_boot = AndroidBoot.new(BOOT_MARK, "user://arranque_android.json")
		elif testing_boot and OS.get_cmdline_user_args().has("--prueba-recuperacion"):
			android_boot = AndroidBoot.new("user://prueba_arranque_en_curso.txt", "user://prueba_arranque_android.json")
	if OS.has_feature("android"):
		var ram := phone_ram_gb()
		compact_memory = android_boot.compact(ram) if android_boot != null else AndroidBoot.small_device(ram)
	if testing_boot and OS.get_cmdline_user_args().has("--ram-3gb"):
		compact_memory = true
	if compact_memory:
		# Read by the ARM64 .ctex loader before allocating the town's textures.
		ProjectSettings.set_setting("matritellus/compact_textures", true)
		print("boot-android: compact memory")
	var died := not testing and not installer_boot and (android_boot.failed if android_boot != null else boot_died())
	if not testing and (first_and_safe(died, fresh) or moved):
		save()
	if lite:                                    # (Muy baja, whatever was saved)
		for key in GRAPHICS:
			data[key] = PRESETS[0][key]
	Controls.load_keys(data["keys"])
	apply()

## Running in gamescope, the compositor of the Steam Machine's (and the Steam Deck's) game mode
static func gamescope() -> bool:
	return OS.get_environment("GAMESCOPE_WAYLAND_DISPLAY") != "" or OS.get_environment("XDG_CURRENT_DESKTOP").to_lower() == "gamescope" 		or OS.get_environment("SteamGamepadUI") == "1"

func save() -> void:
	data["keys"] = Controls.keys
	if testing:
		return
	var out := data.duplicate()
	out["scale"] = scale_to_disk(int(data["scale"]))
	if fresh:
		out["fresh"] = true                      # (the installer's run saves its shaders' key before anyone has played)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(out))

func step(key: String, by: int, count: int) -> void:
	data[key] = (int(data[key]) + by + count) % count
	apply()
	save()

func toggle(key: String) -> void:
	data[key] = not bool(data[key])
	apply()
	save()

## the game's ticks a second and the most of them in a frame: the fisica setting, the split screen, --fisica / --pasos
func apply_ticks() -> void:
	var hz: int = ticks_flag if ticks_flag > 0 else (30 if int(data.get("fisica", 0)) == 1 or split_30 else 60)
	if Engine.physics_ticks_per_second != hz:
		Engine.physics_ticks_per_second = hz
	Engine.max_physics_steps_per_frame = steps_flag if steps_flag > 0 else (2 if hz <= 30 else 8)

func apply() -> void:
	Loc.lang = String(data["lang"])
	for pair in [["Master", "master"], ["Music", "music"], ["SFX", "sfx"]]:
		var v := float(data[pair[1]]) / 10.0
		var i := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_mute(i, v <= 0.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))
	Engine.max_fps = FPS_CAPS[int(data["fps"])]
	apply_ticks()
	# Android owns the native surface, even with an older windowed PC save.
	if OS.has_feature("mobile"):
		data["window"] = 1
	data["fullscreen"] = int(data["window"]) != 0
	var game = get_tree().current_scene if get_tree() != null else null
	if game != null and game.has_method("apply_graphics"):
		game.apply_graphics()
	if testing or DisplayServer.get_name() == "headless":
		return                                   # the test run keeps whatever window it was given
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(data["vsync"]) else DisplayServer.VSYNC_DISABLED)
	if int(data["window"]) == 2:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	elif int(data["window"]) == 1 or gamescope():
		# (under gamescope -- the Steam Machine's game mode -- a window is left as it is, in a corner on black, and
		# never scaled: there it is always the full screen, and the resolution is what the 3D is drawn at)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var size: Vector2i = RESOLUTIONS[int(data["res"])]
		size = size.min(DisplayServer.screen_get_usable_rect().size)      # (no bigger than the screen it is on)
		DisplayServer.window_set_size(size)
		var screen := DisplayServer.screen_get_usable_rect()
		DisplayServer.window_set_position(screen.position + (screen.size - size) / 2)
