extends Node
## Technical Showcase Trailer Director — Matritellus v0.4.7 ("Compara y Cunde Más")
## 100% scripted deterministic choreography + professional stabilized camera paths.
## Synced to: "Con cabeza" — Francisco Osasuna (Koka y Ná FM, unused OST track).
##   --trailer                   -> 3840x2160 @ 60 FPS (16:9 Master, 57.587s <= 59.9s)
##   --trailer --trailer_vertical -> 1080x1920 @ 60 FPS (9:16 Shorts/TikTok/Reels, 42.307s)
##   --trailer_preview           -> fast 1-keyframe-per-shot sanity screenshots in res://shots/

const Parts = preload("res://scripts/parts.gd")
const CarS = preload("res://scripts/car.gd")
const JuaniS = preload("res://scripts/juani.gd")
const PerchosS = preload("res://scripts/perchos.gd")
const AutobusesS = preload("res://scripts/autobuses.gd")
const Asientos = preload("res://scripts/asientos.gd")

const TARGET_SIZE_16X9 := Vector2i(3840, 2160)
const TARGET_SIZE_9X16 := Vector2i(1080, 1920)
const RECORD_FPS := 60
const BEAT := 0.400

var TARGET_SIZE := TARGET_SIZE_16X9
var DURATION := 57.587
var is_vertical := false
var preview_only := false
var recording := false
var active := false

var G
var render_vp: SubViewport
var cam: Camera3D
var look_target: Marker3D
var outline: MeshInstance3D
var canvas: CanvasLayer
var fade_rect: ColorRect
var flash_rect: ColorRect
var end_holder: Control
var anim_player: AnimationPlayer

# In-engine technical HUD overlays (Guardao + Juani REC viewfinder)
var guardao_panel: PanelContainer
var rec_ctrl: Control
var rec_spot: SpotLight3D
var _rec_green_tex: Texture2D
var _env_saved := {}
var _siluetas_saved := false

var _shots: Array = []
var _shot_keypoints: Dictionary = {}
var _shot_idx := -1
var _shot_t := 0.0
var _global_t := 0.0
var _cam_roll_deg := 0.0
var _fp_bob := false
var _shot_cars: Array = []
var _shot_walkers: Array = []
var _shot_props: Array = []
var _hidden_parked: Array = []
var _hidden_npcs: Array = []
var _gag_stage := 0
var _bus_anim := {}
var _force_est_before := false

# 18 tight scripted cuts — 16:9 Master (TOTAL = 57.587s < 59.9s)
const SHOTS_16X9 := [
	# Act 1: Performance Wipe, Load/Silhouettes & Autosave (0.000 -> 12.350)
	{"id": 1,  "src": 1,  "t0": 0.000,  "t1": 5.950,  "clock": 12.5, "fov0": 54.0, "fov1": 50.0, "roll0": 0.0,  "roll1": 0.0,  "name": "01_fps_wipe_conduccion"},
	{"id": 2,  "src": 2,  "t0": 5.950,  "t1": 9.350,  "clock": 18.1, "fov0": 52.0, "fov1": 44.0, "roll0": -1.0, "roll1": 0.8,  "name": "02_carga_siluetas_horizonte"},
	{"id": 3,  "src": 3,  "t0": 9.350,  "t1": 12.350, "clock": 11.2, "fov0": 52.0, "fov1": 48.0, "roll0": 1.2,  "roll1": -1.0, "name": "03_autoguardado_calle"},

	# Act 2: Drop 1 — Complex New 0.4.3–0.4.7 Buildings (12.350 -> 18.750, 1.28s each)
	{"id": 4,  "src": 4,  "t0": 12.350, "t1": 13.630, "clock": 10.6, "fov0": 54.0, "fov1": 46.0, "roll0": -2.5, "roll1": 1.5,  "whip_in": 0.40,  "whip_out": -0.35, "name": "04_arq_cpsana"},
	{"id": 5,  "src": 5,  "t0": 13.630, "t1": 14.910, "clock": 11.4, "fov0": 56.0, "fov1": 48.0, "roll0": 2.0,  "roll1": -2.0, "whip_in": -0.35, "whip_out": 0.35,  "name": "05_arq_labradores_tanatorio"},
	{"id": 6,  "src": 6,  "t0": 14.910, "t1": 16.190, "clock": 16.4, "fov0": 56.0, "fov1": 48.0, "roll0": -2.0, "roll1": 2.0,  "whip_in": 0.35,  "whip_out": -0.35, "name": "06_arq_la_llana_silos"},
	{"id": 7,  "src": 7,  "t0": 16.190, "t1": 17.470, "clock": 15.2, "fov0": 54.0, "fov1": 46.0, "roll0": 2.5,  "roll1": -1.5, "whip_in": -0.35, "whip_out": 0.35,  "name": "07_arq_pedroprix_repostaje"},
	{"id": 8,  "src": 8,  "t0": 17.470, "t1": 18.750, "clock": 13.6, "fov0": 54.0, "fov1": 46.0, "roll0": -2.0, "roll1": 1.5,  "whip_in": 0.35,  "whip_out": 0.0,   "name": "08_arq_esqueleto_dpc"},

	# Act 3: Verse — New Interiors & Details (18.750 -> 34.150)
	{"id": 9,  "src": 9,  "t0": 18.750, "t1": 22.750, "clock": 12.0, "fov0": 62.0, "fov1": 56.0, "roll0": 0.0,  "roll1": 0.0,  "name": "09_interior_mercamona"},
	{"id": 10, "src": 10, "t0": 22.750, "t1": 26.350, "clock": 12.0, "fov0": 58.0, "fov1": 52.0, "roll0": 1.0,  "roll1": -1.0, "name": "10_interior_vet_valdeacero"},
	{"id": 11, "src": 11, "t0": 26.350, "t1": 30.350, "clock": 16.0, "fov0": 52.0, "fov1": 46.0, "roll0": -1.5, "roll1": 1.5,  "name": "11_detalles_fiambre_bancos"},
	{"id": 12, "src": 12, "t0": 30.350, "t1": 34.150, "clock": 11.5, "fov0": 52.0, "fov1": 46.0, "roll0": 1.5,  "roll1": -1.5, "name": "12_estacion_parque_perchos"},

	# Act 4: Chorus ("¡AHORA COMPARA!") — Station Before/After & Fast Travel (34.150 -> 47.150)
	{"id": 13, "src": 13, "t0": 34.150, "t1": 40.350, "clock": 12.4, "fov0": 56.0, "fov1": 48.0, "roll0": 0.0,  "roll1": 0.0,  "name": "13_estacion_wipe_antes_despues"},
	{"id": 14, "src": 14, "t0": 40.350, "t1": 44.350, "clock": 17.0, "fov0": 54.0, "fov1": 46.0, "roll0": -1.5, "roll1": 1.0,  "name": "14_viaje_rapido_bus_darsena"},
	{"id": 15, "src": 15, "t0": 44.350, "t1": 47.150, "clock": 20.6, "fov0": 54.0, "fov1": 48.0, "roll0": 1.5,  "roll1": -1.0, "name": "15_viaje_rapido_llegada"},

	# Act 5: Drop 2 ("¡CUNDE MÁS!") — Juani REC, Impatient Traffic & End-Card (47.150 -> 57.587)
	{"id": 16, "src": 16, "t0": 47.150, "t1": 51.550, "clock": 23.4, "fov0": 64.0, "fov1": 54.0, "roll0": 0.0,  "roll1": 0.0,  "name": "16_juani_camara_rec_noche"},
	{"id": 17, "src": 17, "t0": 51.550, "t1": 53.820, "clock": 13.2, "fov0": 54.0, "fov1": 48.0, "roll0": -2.5, "roll1": 2.5,  "name": "17_trafico_impaciente_gag"},
	{"id": 18, "src": 18, "t0": 53.820, "t1": 57.587, "clock": 21.8, "fov0": 56.0, "fov1": 62.0, "roll0": 0.0,  "roll1": 0.0,  "name": "18_cierre_v047"},
]

# 14 curated 9:16 vertical cuts (1080x1920 @ 60 FPS, TOTAL = 42.307s)
const SHOTS_9X16 := [
	{"id": 1,  "src": 1,  "t0": 0.000,  "t1": 5.950,  "clock": 12.5, "fov0": 66.0, "fov1": 60.0, "roll0": 0.0,  "roll1": 0.0,  "name": "v01_fps_wipe_conduccion"},
	{"id": 2,  "src": 2,  "t0": 5.950,  "t1": 9.350,  "clock": 18.1, "fov0": 62.0, "fov1": 54.0, "roll0": -1.0, "roll1": 1.0,  "name": "v02_carga_siluetas"},
	{"id": 3,  "src": 3,  "t0": 9.350,  "t1": 12.350, "clock": 11.2, "fov0": 64.0, "fov1": 58.0, "roll0": 1.0,  "roll1": -1.0, "name": "v03_autoguardado"},
	{"id": 4,  "src": 4,  "t0": 12.350, "t1": 13.614, "clock": 10.6, "fov0": 64.0, "fov1": 56.0, "roll0": -2.5, "roll1": 1.5,  "name": "v04_arq_cpsana"},
	{"id": 5,  "src": 5,  "t0": 13.614, "t1": 14.878, "clock": 11.4, "fov0": 66.0, "fov1": 58.0, "roll0": 2.0,  "roll1": -2.0, "name": "v05_arq_labradores"},
	{"id": 6,  "src": 6,  "t0": 14.878, "t1": 16.142, "clock": 16.4, "fov0": 66.0, "fov1": 58.0, "roll0": -2.0, "roll1": 2.0,  "name": "v06_arq_la_llana"},
	{"id": 7,  "src": 7,  "t0": 16.142, "t1": 17.406, "clock": 15.2, "fov0": 64.0, "fov1": 56.0, "roll0": 2.5,  "roll1": -1.5, "name": "v07_arq_pedroprix"},
	{"id": 8,  "src": 8,  "t0": 17.406, "t1": 18.670, "clock": 13.6, "fov0": 64.0, "fov1": 56.0, "roll0": -2.0, "roll1": 1.5,  "name": "v08_arq_esqueleto"},
	{"id": 9,  "src": 13, "t0": 18.670, "t1": 24.420, "clock": 12.4, "fov0": 68.0, "fov1": 58.0, "roll0": 0.0,  "roll1": 0.0,  "name": "v09_estacion_wipe"},
	{"id": 10, "src": 9,  "t0": 24.420, "t1": 27.620, "clock": 12.0, "fov0": 72.0, "fov1": 64.0, "roll0": 0.0,  "roll1": 0.0,  "name": "v10_interior_mercamona"},
	{"id": 11, "src": 14, "t0": 27.620, "t1": 31.420, "clock": 17.0, "fov0": 66.0, "fov1": 58.0, "roll0": -1.5, "roll1": 1.0,  "name": "v11_viaje_rapido_bus"},
	{"id": 12, "src": 16, "t0": 31.420, "t1": 36.120, "clock": 23.4, "fov0": 72.0, "fov1": 62.0, "roll0": 0.0,  "roll1": 0.0,  "name": "v12_juani_rec_noche"},
	{"id": 13, "src": 17, "t0": 36.120, "t1": 38.540, "clock": 13.2, "fov0": 64.0, "fov1": 56.0, "roll0": -2.5, "roll1": 2.5,  "name": "v13_trafico_gag"},
	{"id": 14, "src": 18, "t0": 38.540, "t1": 42.307, "clock": 21.8, "fov0": 68.0, "fov1": 74.0, "roll0": 0.0,  "roll1": 0.0,  "name": "v14_cierre_vertical"},
]

func _ready() -> void:
	name = "TrailerDirector"
	G = get_parent()
	var args := OS.get_cmdline_user_args()
	is_vertical = args.has("--trailer_vertical")
	preview_only = args.has("--trailer_preview")
	recording = args.has("--record") or args.has("--trailer") or preview_only

	DURATION = 42.307 if is_vertical else 57.587
	_shots = SHOTS_9X16 if is_vertical else SHOTS_16X9
	if preview_only:
		TARGET_SIZE = Vector2i(1080, 1920) if is_vertical else Vector2i(1920, 1080)
	else:
		TARGET_SIZE = TARGET_SIZE_9X16 if is_vertical else TARGET_SIZE_16X9

	if recording:
		call_deferred("_run")

func _configure_viewport() -> void:
	if not DisplayServer.get_name().to_lower().contains("headless"):
		var scr := DisplayServer.screen_get_usable_rect()
		if is_vertical:
			var win_h := mini(920, maxi(680, scr.size.y - 80))
			var win_w := int(round(win_h * 9.0 / 16.0))
			DisplayServer.window_set_size(Vector2i(win_w, win_h))
			DisplayServer.window_set_position(scr.position + Vector2i((scr.size.x - win_w) / 2, (scr.size.y - win_h) / 2))
		else:
			var win_w := mini(1280, maxi(960, scr.size.x - 80))
			var win_h := int(round(win_w * 9.0 / 16.0))
			DisplayServer.window_set_size(Vector2i(win_w, win_h))
			DisplayServer.window_set_position(scr.position + Vector2i((scr.size.x - win_w) / 2, (scr.size.y - win_h) / 2))

func _configure_max_graphics() -> void:
	var vp: Viewport = get_viewport()
	vp.msaa_3d = Viewport.MSAA_4X
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 1.0
	vp.mesh_lod_threshold = 0.0
	vp.texture_mipmap_bias = 0.0
	if G.env != null:
		G.env.ssao_enabled = true
		G.env.ssao_radius = 1.6
		G.env.ssao_intensity = 1.85
		G.env.glow_enabled = true
		G.env.glow_intensity = 0.34
		G.env.glow_hdr_threshold = 1.15
		G.env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		G.env.tonemap_white = 1.8
		G.env.adjustment_enabled = true
		G.env.adjustment_saturation = 1.22
		G.env.adjustment_contrast = 1.07
		G.env.adjustment_brightness = 1.0
		G.env.fog_enabled = true
		G.env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		G.env.fog_density = 0.00018
		G.env.fog_depth_begin = 160.0
		G.env.fog_depth_end = 290.0
		G.env.fog_depth_curve = 1.0
		G.env.fog_sky_affect = 0.10
		if G.get("luz_fx") != null and G.luz_fx != null:
			G.luz_fx.fog_base = 0.00018
			G.luz_fx.silent = false
			G.luz_fx.set_level(2)
		_env_saved = {
			"sat": G.env.adjustment_saturation,
			"con": G.env.adjustment_contrast,
			"bri": G.env.adjustment_brightness,
			"fog_d": G.env.fog_density,
			"fog_mode": G.env.fog_mode,
			"fog_b": G.env.fog_depth_begin,
			"fog_e": G.env.fog_depth_end,
			"fog_sky": G.env.fog_sky_affect,
			"fog_lc": G.env.fog_light_color,
			"amb": G.env.ambient_light_energy,
		}
	if G.sun != null:
		G.sun.shadow_enabled = true
		G.sun.directional_shadow_max_distance = 190.0
		G.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		G.sun.shadow_blur = 1.35
		RenderingServer.directional_shadow_atlas_set_size(4096, true)
	G.cam.far = 2000.0
	Parts.draw = 1.0
	Parts.fx = 1.0
	Parts.detail = 1.0
	Parts.retune(G)

func _hide_all_hud() -> void:
	if G.menu != null:
		G.menu.close()
		G.menu.visible = false
	if G.hud != null:
		G.hud.play_ui.visible = false
		G.hud.bar_top.visible = false
		G.hud.bar_bottom.visible = false
		G.hud.dlg_slot.visible = false
		G.hud.bigmap.visible = false
		G.hud.title_name.visible = false
		G.hud.title_press.visible = false
		G.hud.fps_label.visible = false
		G.hud.fade.modulate.a = 0.0
	if G.arrow != null:
		G.arrow.visible = false
	if G.get("beacon") != null:
		G.beacon.visible = false
	if G.get("pickups") != null and G.pickups != null:
		G.pickups.visible = false
	if G.player != null:
		G.player.visible = false
	if G.get("camara") != null and G.camara != null:
		G.camara.visible = false
	Touch._show(false)
	Ambience.town(0.0, "morning", 999.0, false)
	for p in Ambience._players:
		if p != null and p.playing:
			p.stop()

func _load_tex(res_path: String) -> Texture2D:
	var abs_p := ProjectSettings.globalize_path(res_path) if res_path.begins_with("res://") else res_path
	if FileAccess.file_exists(abs_p):
		var img := Image.load_from_file(abs_p)
		if img != null:
			return ImageTexture.create_from_image(img)
	if ResourceLoader.exists(res_path):
		return load(res_path)
	return null

func _make_rec_green_tex() -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var g := randf_range(0.08, 0.22)
			var scan := 0.28 if (y % 4 == 0) else 0.06
			img.set_pixel(x, y, Color(0.05, 0.45 + g, 0.08, scan + 0.08))
	return ImageTexture.create_from_image(img)

func _draw_rec_hud() -> void:
	if rec_ctrl == null or not rec_ctrl.visible:
		return
	var sz := rec_ctrl.size
	var w := sz.x
	var h := sz.y
	var pad := minf(w, h) * 0.055
	var arm := minf(w, h) * 0.075
	var col := Color(0.75, 1.0, 0.78, 0.92)
	var th := maxf(3.0, minf(w, h) * 0.0045)

	# 4 Viewfinder corner brackets
	rec_ctrl.draw_line(Vector2(pad, pad), Vector2(pad + arm, pad), col, th)
	rec_ctrl.draw_line(Vector2(pad, pad), Vector2(pad, pad + arm), col, th)
	rec_ctrl.draw_line(Vector2(w - pad, pad), Vector2(w - pad - arm, pad), col, th)
	rec_ctrl.draw_line(Vector2(w - pad, pad), Vector2(w - pad, pad + arm), col, th)
	rec_ctrl.draw_line(Vector2(pad, h - pad), Vector2(pad + arm, h - pad), col, th)
	rec_ctrl.draw_line(Vector2(pad, h - pad), Vector2(pad, h - pad - arm), col, th)
	rec_ctrl.draw_line(Vector2(w - pad, h - pad), Vector2(w - pad - arm, h - pad), col, th)
	rec_ctrl.draw_line(Vector2(w - pad, h - pad), Vector2(w - pad, h - pad - arm), col, th)

	# Center focus square & detection fill meter (Juani hunt aesthetic!)
	var box_r := minf(w, h) * 0.145
	var mid := Vector2(w * 0.5, h * 0.5)
	var bc := Color(0.55, 1.0, 0.55, 0.85)
	var barm := box_r * 0.36
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var c := mid + Vector2(sx * box_r, sy * box_r)
			rec_ctrl.draw_line(c, c - Vector2(sx * barm, 0.0), bc, th)
			rec_ctrl.draw_line(c, c - Vector2(0.0, sy * barm), bc, th)

	var fill := clampf(_shot_t / 3.2, 0.08, 1.0)
	var mw := box_r * 1.5
	var mh := maxf(10.0, h * 0.012)
	var mx := mid.x - mw * 0.5
	var my := mid.y + box_r + h * 0.028
	rec_ctrl.draw_rect(Rect2(mx - 2.0, my - 2.0, mw + 4.0, mh + 4.0), Color(0.0, 0.12, 0.0, 0.65), true)
	rec_ctrl.draw_rect(Rect2(mx, my, mw * fill, mh), Color(0.45, 1.0, 0.5, 0.92), true)
	rec_ctrl.draw_rect(Rect2(mx - 2.0, my - 2.0, mw + 4.0, mh + 4.0), bc, false, maxf(1.5, th * 0.55))

	# Top-left ● REC blinking + Timecode
	var fnt := ThemeDB.fallback_font
	var fsz := int(clampf(minf(w, h) * 0.028, 18.0, 62.0))
	var blink := fmod(_shot_t, 0.8) < 0.55
	var rdot := Vector2(pad + fsz * 0.45, pad + fsz * 0.45)
	if blink:
		rec_ctrl.draw_circle(rdot, fsz * 0.32, Color(0.95, 0.16, 0.14, 0.95))
	rec_ctrl.draw_string(fnt, Vector2(pad + fsz * 1.05, pad + fsz * 0.78), "REC  00:00:%02d.%02d" % [int(_shot_t), int(fmod(_shot_t, 1.0) * 60.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)

	# Top-right NIGHT SHOT + battery glyph
	var bw := fsz * 1.8
	var bh := fsz * 0.88
	var bx := w - pad - bw
	var by := pad + fsz * 0.08
	rec_ctrl.draw_rect(Rect2(bx, by, bw, bh), col, false, maxf(2.0, th * 0.7))
	rec_ctrl.draw_rect(Rect2(bx + bw, by + bh * 0.25, fsz * 0.18, bh * 0.5), col, true)
	rec_ctrl.draw_rect(Rect2(bx + 4.0, by + 4.0, (bw - 8.0) * 0.82, bh - 8.0), Color(0.55, 1.0, 0.55, 0.9), true)
	rec_ctrl.draw_string(fnt, Vector2(bx - fsz * 6.8, pad + fsz * 0.78), "NIGHT", HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, bc)

func _build_nodes() -> void:
	look_target = Marker3D.new()
	look_target.name = "LookTarget"
	add_child(look_target)

	render_vp = SubViewport.new()
	render_vp.name = "TrailerRenderViewport"
	render_vp.size = TARGET_SIZE
	render_vp.world_3d = get_viewport().world_3d
	render_vp.msaa_3d = Viewport.MSAA_4X
	render_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	render_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	render_vp.scaling_3d_scale = 1.0
	render_vp.mesh_lod_threshold = 0.0
	render_vp.texture_mipmap_bias = -0.5
	render_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(render_vp)
	get_viewport().disable_3d = true

	var preview_layer := CanvasLayer.new()
	preview_layer.name = "WindowPreviewLayer"
	preview_layer.layer = 90
	add_child(preview_layer)
	var preview_tex := TextureRect.new()
	preview_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_tex.texture = render_vp.get_texture()
	preview_layer.add_child(preview_tex)

	cam = Camera3D.new()
	cam.name = "TrailerCamera3D"
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.keep_aspect = Camera3D.KEEP_WIDTH if is_vertical else Camera3D.KEEP_HEIGHT
	cam.fov = 54.0
	cam.near = 0.14
	cam.far = 2000.0
	render_vp.add_child(cam)
	cam.make_current()

	rec_spot = SpotLight3D.new()
	rec_spot.name = "RecFlashlight"
	rec_spot.light_color = Color(0.85, 1.0, 0.88)
	rec_spot.light_energy = 7.5
	rec_spot.spot_range = 48.0
	rec_spot.spot_angle = 28.0
	rec_spot.spot_attenuation = 0.7
	rec_spot.shadow_enabled = false
	rec_spot.visible = false
	cam.add_child(rec_spot)

	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var osh := Shader.new()
	osh.code = G.OUTLINE_SHADER
	var omat := ShaderMaterial.new()
	omat.shader = osh
	omat.set_shader_parameter("width", 2.0)
	outline = MeshInstance3D.new()
	outline.name = "InkOutline"
	outline.mesh = quad
	outline.material_override = omat
	outline.extra_cull_margin = 16384.0
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(outline)

	canvas = CanvasLayer.new()
	canvas.name = "TrailerCanvas"
	canvas.layer = 92
	render_vp.add_child(canvas)

	var root_ctrl := Control.new()
	root_ctrl.name = "TrailerUI"
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root_ctrl)

	# Camcorder night-vision green overlay + viewfinder control
	_rec_green_tex = _make_rec_green_tex()
	rec_ctrl = Control.new()
	rec_ctrl.name = "RecOverlay"
	rec_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	rec_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rec_ctrl.visible = false
	var grain := TextureRect.new()
	grain.set_anchors_preset(Control.PRESET_FULL_RECT)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.stretch_mode = TextureRect.STRETCH_TILE
	grain.texture = _rec_green_tex
	grain.modulate = Color(1, 1, 1, 0.42)
	rec_ctrl.add_child(grain)
	rec_ctrl.draw.connect(_draw_rec_hud)
	root_ctrl.add_child(rec_ctrl)

	# Genuine "Guardao" autosave indicator (top-right, matching hud.gd)
	guardao_panel = PanelContainer.new()
	guardao_panel.name = "GuardaoMark"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.09, 0.08, 0.88)
	sb.border_color = Color(0.96, 0.77, 0.40, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	guardao_panel.add_theme_stylebox_override("panel", sb)
	guardao_panel.anchor_left = 0.72 if is_vertical else 0.82
	guardao_panel.anchor_right = 0.96 if is_vertical else 0.97
	guardao_panel.anchor_top = 0.04
	guardao_panel.anchor_bottom = 0.095 if is_vertical else 0.11
	guardao_panel.visible = false
	var glbl := Label.new()
	glbl.text = "● Guardao"
	glbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	glbl.add_theme_font_size_override("font_size", 36 if is_vertical else 44)
	guardao_panel.add_child(glbl)
	root_ctrl.add_child(guardao_panel)

	flash_rect = ColorRect.new()
	flash_rect.name = "FlashRect"
	flash_rect.color = Color(1.0, 0.94, 0.85, 0.0)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(flash_rect)

	end_holder = Control.new()
	end_holder.name = "EndHolder"
	end_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	end_holder.modulate.a = 0.0
	root_ctrl.add_child(end_holder)

	var tlogo := TextureRect.new()
	tlogo.texture = _load_tex("res://assets/titulo/matritellus.png")
	tlogo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tlogo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_vertical:
		tlogo.anchor_left = 0.05; tlogo.anchor_right = 0.95; tlogo.anchor_top = 0.11; tlogo.anchor_bottom = 0.25
	else:
		tlogo.anchor_left = 0.20; tlogo.anchor_right = 0.80; tlogo.anchor_top = 0.09; tlogo.anchor_bottom = 0.31
	end_holder.add_child(tlogo)

	var tver := TextureRect.new()
	tver.texture = _load_tex("C:/Users/luis_/.gemini/antigravity/brain/75d4f1b0-b465-4f75-9b9c-57d2cfc9d044/scratch/version_047.png")
	tver.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tver.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_vertical:
		tver.anchor_left = 0.28; tver.anchor_right = 0.72; tver.anchor_top = 0.255; tver.anchor_bottom = 0.325
	else:
		tver.anchor_left = 0.39; tver.anchor_right = 0.61; tver.anchor_top = 0.315; tver.anchor_bottom = 0.405
	end_holder.add_child(tver)

	var tnueva := TextureRect.new()
	var nueva_path := "C:/Users/luis_/.gemini/antigravity/brain/75d4f1b0-b465-4f75-9b9c-57d2cfc9d044/scratch/nueva_act_vert.png" if is_vertical else "C:/Users/luis_/.gemini/antigravity/brain/75d4f1b0-b465-4f75-9b9c-57d2cfc9d044/scratch/nueva_act.png"
	tnueva.texture = _load_tex(nueva_path)
	tnueva.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tnueva.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_vertical:
		tnueva.anchor_left = 0.06; tnueva.anchor_right = 0.94; tnueva.anchor_top = 0.64; tnueva.anchor_bottom = 0.755
	else:
		tnueva.anchor_left = 0.14; tnueva.anchor_right = 0.86; tnueva.anchor_top = 0.665; tnueva.anchor_bottom = 0.765
	end_holder.add_child(tnueva)

	var bsteam := TextureRect.new()
	bsteam.texture = _load_tex("res://assets/titulo/badge_steam.png")
	bsteam.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bsteam.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_vertical:
		bsteam.anchor_left = 0.06; bsteam.anchor_right = 0.485; bsteam.anchor_top = 0.765; bsteam.anchor_bottom = 0.835
	else:
		bsteam.anchor_left = 0.32; bsteam.anchor_right = 0.49; bsteam.anchor_top = 0.775; bsteam.anchor_bottom = 0.885
	end_holder.add_child(bsteam)

	var bandroid := TextureRect.new()
	bandroid.texture = _load_tex("res://assets/titulo/badge_android.png")
	bandroid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bandroid.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if is_vertical:
		bandroid.anchor_left = 0.515; bandroid.anchor_right = 0.94; bandroid.anchor_top = 0.765; bandroid.anchor_bottom = 0.835
	else:
		bandroid.anchor_left = 0.51; bandroid.anchor_right = 0.68; bandroid.anchor_top = 0.775; bandroid.anchor_bottom = 0.885
	end_holder.add_child(bandroid)

	fade_rect = ColorRect.new()
	fade_rect.name = "FadeRect"
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(fade_rect)

	anim_player = AnimationPlayer.new()
	anim_player.name = "TrailerAnimationPlayer"
	add_child(anim_player)

func _src_id(sh: Dictionary) -> int:
	return int(sh.get("src", sh["id"]))

func _pt(p: Vector2, h := 0.0) -> Vector3:
	return MapData.at(p, h)

func _piece(arr, key: String):
	if arr == null or not (arr is Array):
		return null
	for x in arr:
		if is_instance_valid(x) and x.get("what") == key:
			return x
	return arr[0] if arr.size() > 0 else null

func _compute_shot_keypoints() -> void:
	_shot_keypoints.clear()

	# 1. Shot 01 (FPS Wipe): Crisp 141m straight town avenue with multiple cars + sidewalk pedestrians
	var r1_a := Vector2(195.0, 126.0)
	var r1_b := Vector2(315.0, 158.6)
	var r1_fwd := (r1_b - r1_a).normalized()
	var r1_rt := Vector2(-r1_fwd.y, r1_fwd.x)
	_shot_keypoints[1] = {
		"p0": _pt(r1_a + r1_fwd * 6.0 - r1_rt * 0.85, 2.0),
		"p1": _pt(r1_a + r1_fwd * 38.0 - r1_rt * 0.85, 2.05),
		"l0": _pt(r1_a + r1_fwd * 24.0 - r1_rt * 0.3, 1.3),
		"l1": _pt(r1_a + r1_fwd * 68.0 - r1_rt * 0.3, 1.3),
		"car_a": r1_a + r1_fwd * 15.0 + r1_rt * 1.1,
		"car_b": r1_a + r1_fwd * 88.0 + r1_rt * 1.1,
		"opp_a": r1_a + r1_fwd * 62.0 - r1_rt * 1.3,
		"opp_b": r1_a + r1_fwd * 4.0 - r1_rt * 1.3,
		"walk_a": r1_a + r1_fwd * 14.0 - r1_rt * 3.5,
		"walk_b": r1_a + r1_fwd * 66.0 - r1_rt * 3.5,
	}

	# 2. Shot 02 (300m ceiling + depth fog + Osborne Bull distant silhouette)
	var toro := Vector2(669.5, 1980.5)
	var s2_p0 := Vector2(540.0, 1735.0)
	var s2_p1 := Vector2(595.0, 1742.0)
	_shot_keypoints[2] = {
		"p0": _pt(s2_p0, 14.0), "p1": _pt(s2_p1, 18.0),
		"l0": _pt(toro, 10.5), "l1": _pt(toro, 11.5),
	}

	# 3. Shot 03 (Autosave "Guardao" down wide 9m street)
	var r3_a := Vector2(-92.0, 103.5)
	var r3_b := Vector2(-146.0, 110.4)
	var r3_fwd := (r3_b - r3_a).normalized()
	var r3_rt := Vector2(-r3_fwd.y, r3_fwd.x)
	_shot_keypoints[3] = {
		"p0": _pt(r3_a + r3_fwd * 4.0 + r3_rt * 1.2, 2.4),
		"p1": _pt(r3_a + r3_fwd * 28.0 + r3_rt * 1.2, 2.1),
		"l0": _pt(r3_a + r3_fwd * 24.0, 1.5),
		"l1": _pt(r3_a + r3_fwd * 50.0, 1.5),
		"walk_a": r3_a + r3_fwd * 12.0 - r3_rt * 4.2,
		"walk_b": r3_a + r3_fwd * 46.0 - r3_rt * 4.2,
		"car_a": r3_a + r3_fwd * 44.0 - r3_rt * 1.5,
		"car_b": r3_a + r3_fwd * 4.0 - r3_rt * 1.5,
	}

	# 4. Shot 04 (C.P. Santona: main brick block, balcony crest & 3 waving flags)
	var cp = _piece(G.world.get("cpsana"), "edificio")
	var cp_eye0: Vector2 = cp.spot(-17.0, 9.0) if cp != null and cp.has_method("spot") else Vector2(746.0, 315.0)
	var cp_eye1: Vector2 = cp.spot(-18.0, 21.0) if cp != null and cp.has_method("spot") else Vector2(740.0, 326.0)
	var cp_tgt: Vector2 = cp.spot(2.5, 13.6) if cp != null and cp.has_method("spot") else Vector2(766.0, 328.0)
	_shot_keypoints[4] = {
		"p0": _pt(cp_eye0, 2.5), "p1": _pt(cp_eye1, 5.8),
		"l0": _pt(cp_tgt, 3.8), "l1": _pt(cp_tgt, 5.8),
	}

	# 5. Shot 05 (Comunidad de Labradores San Isidro + Tanatorio)
	var lr0 := Vector2(621.5, -619.1)
	var lrd := Vector2(-0.39982, -0.91659)
	var lrn := Vector2(-0.91659, 0.39982) # +lrn points West into plot, -lrn points East onto road
	var l_p0 := lr0 + lrd * (-16.0) - lrn * 18.0
	var l_p1 := lr0 + lrd * 8.0 - lrn * 18.0
	var l_t0 := lr0 + lrd * (-8.0) + lrn * 22.0
	var l_t1 := lr0 + lrd * 12.0 + lrn * 22.0
	_shot_keypoints[5] = {
		"p0": _pt(l_p0, 4.4), "p1": _pt(l_p1, 5.2),
		"l0": _pt(l_t0, 3.0), "l1": _pt(l_t1, 3.6),
	}

	# 6. Shot 06 (Café-Bar "La Llana" red porch & Segundo Tanatorio / silos)
	var ca := Vector2(360.67, -1079.63)
	var cu := Vector2(0.8946, -0.447)
	var cv := Vector2(0.447, 0.8946)
	var cb_p0 := ca + cu * 40.0 + cv * 14.0
	var cb_p1 := ca + cu * 37.0 - cv * 15.0
	var cb_tgt := ca + cu * 12.0 - cv * 2.0
	_shot_keypoints[6] = {
		"p0": _pt(cb_p0, 4.8), "p1": _pt(cb_p1, 5.6),
		"l0": _pt(cb_tgt, 2.8), "l1": _pt(cb_tgt + Vector2(-8.0, -18.0), 3.4),
	}

	# 7. Shot 07 (Pedroprix pumps & refueling)
	var pco := Vector2(853.51, 304.83)
	var pcu := Vector2(0.98588, 0.16764)
	var pcv := Vector2(-0.16764, 0.98588)
	var px_p0 := pco + pcu * 23.0 - pcv * 14.0
	var px_p1 := pco + pcu * 10.0 - pcv * 15.0
	var px_tgt := pco + pcu * 7.5 + pcv * 5.5
	_shot_keypoints[7] = {
		"p0": _pt(px_p0, 2.3), "p1": _pt(px_p1, 3.2),
		"l0": _pt(px_tgt, 2.2), "l1": _pt(px_tgt, 2.6),
		"car_at": pco + pcu * 7.0 + pcv * 6.0, "car_h": atan2(pcv.x, pcv.y),
	}

	# 8. Shot 08 (Don Pedro de Castilla 3-slab concrete skeleton upward crane pan from intersection)
	_shot_keypoints[8] = {
		"p0": _pt(Vector2(-614.0, 61.5), 2.1), "p1": _pt(Vector2(-623.5, 53.5), 8.2),
		"l0": _pt(Vector2(-630.0, 39.5), 2.4), "l1": _pt(Vector2(-630.0, 39.5), 7.4),
	}

	# 9. Shot 09 (Mercamona supermercado interior: aisles + manned till counter)
	var mt = G.world.mercamona.get("tienda") if G.world.get("mercamona") != null else null
	var m_in: Vector2 = mt.INSIDE if mt != null else Vector2(-500.0, -1500.0)
	var m_lvl: float = float(mt.level) if mt != null else MapData.height(m_in) + 0.03
	_shot_keypoints[9] = {
		"p0": Vector3(m_in.x + 2.4, m_lvl + 1.65, m_in.y + 1.2),
		"p1": Vector3(m_in.x - 0.2, m_lvl + 1.70, m_in.y + 2.6),
		"l0": Vector3(m_in.x - 1.4, m_lvl + 1.35, m_in.y + 5.2),
		"l1": Vector3(m_in.x - 0.6, m_lvl + 1.35, m_in.y + 7.2),
		"inside": m_in,
	}

	# 10. Shot 10 (Centro Veterinario Valdeacero interior)
	var vd = G.world.vet2.get("dentro") if G.world.get("vet2") != null else null
	var v_in: Vector2 = vd.INSIDE if vd != null else Vector2(1750.0, 1000.0)
	var v_lvl: float = float(vd.level) if vd != null else MapData.height(v_in) + 0.03
	_shot_keypoints[10] = {
		"p0": Vector3(v_in.x + 1.5, v_lvl + 1.55, v_in.y + 1.1),
		"p1": Vector3(v_in.x - 1.2, v_lvl + 1.60, v_in.y + 2.6),
		"l0": Vector3(v_in.x - 0.3, v_lvl + 1.35, v_in.y + 5.2),
		"l1": Vector3(v_in.x - 0.1, v_lvl + 1.35, v_in.y + 5.3),
		"inside": v_in,
	}

	# 11. Shot 11 (Seated bench neighbor on sunlit left sidewalk + Volsvaguen Fiambre hearse gliding in right lane)
	var r11_a := Vector2(-92.0, 103.5)
	var r11_b := Vector2(-146.0, 110.4)
	var r11_fwd := (r11_b - r11_a).normalized()
	var r11_rt := Vector2(-r11_fwd.y, r11_fwd.x)
	var bench_pos := r11_a + r11_fwd * 25.0 - r11_rt * 3.2
	_shot_keypoints[11] = {
		"p0": _pt(r11_a + r11_fwd * 14.0 - r11_rt * 0.5, 1.85),
		"p1": _pt(r11_a + r11_fwd * 19.0 - r11_rt * 0.2, 2.00),
		"l0": _pt(r11_a + r11_fwd * 26.0 - r11_rt * 0.5, 1.15),
		"l1": _pt(r11_a + r11_fwd * 30.0 - r11_rt * 0.2, 1.20),
		"bench": bench_pos, "bench_f": r11_rt,
		"hearse_a": r11_a + r11_fwd * 40.0 + r11_rt * 1.1, "hearse_b": r11_a + r11_fwd * 14.0 + r11_rt * 1.1,
	}

	# 12. Shot 12 (Station park strip + Felipe El Perchos 3/4 side view + station behind)
	var pspot: Vector2 = G.perchos.spot_throw() if G.get("perchos") != null and G.perchos != null else Vector2(375.0, 470.0)
	var es = G.world.get("estacion")
	var es_tgt: Vector2 = es.map_at(14.0, 12.0) if es != null and es.has_method("map_at") else Vector2(374.0, 504.0)
	_shot_keypoints[12] = {
		"p0": _pt(pspot + Vector2(-4.8, 3.8), 2.0),
		"p1": _pt(pspot + Vector2(1.2, 5.2), 2.4),
		"l0": _pt(pspot + Vector2(1.0, -0.5), 1.25),
		"l1": _pt(es_tgt, 2.5),
		"perchos": pspot,
	}

	# 13. Shot 13 (Estación de Autobuses Wipe Before/After — EXACT same camera path!)
	var e_p0: Vector2 = es.map_at(1.5, 31.5) if es != null else Vector2(346.0, 520.0)
	var e_p1: Vector2 = es.map_at(16.5, 28.5) if es != null else Vector2(360.0, 524.0)
	var e_l0: Vector2 = es.map_at(14.0, 11.5) if es != null else Vector2(367.0, 509.0)
	var e_l1: Vector2 = es.map_at(14.5, 11.5) if es != null else Vector2(367.5, 509.0)
	_shot_keypoints[13] = {
		"p0": _pt(e_p0, 3.6), "p1": _pt(e_p1, 4.2),
		"l0": _pt(e_l0, 2.4), "l1": _pt(e_l1, 2.8),
	}

	# 14. Shot 14 (Viaje Rápido: unobstructed platform view of bay 2 coach arriving & door opening)
	var b_p0: Vector2 = es.map_at(16.5, 8.2) if es != null else Vector2(374.0, 508.0)
	var b_p1: Vector2 = es.map_at(15.0, 7.6) if es != null else Vector2(372.0, 507.0)
	var bus_tgt: Vector2 = es.map_at(11.5, 3.4) if es != null else Vector2(369.0, 502.0)
	var es_ev: Vector2 = es.EV if es != null else Vector2(0.0, 1.0)
	_shot_keypoints[14] = {
		"p0": _pt(b_p0, 2.2), "p1": _pt(b_p1, 2.1),
		"l0": _pt(bus_tgt, 1.5), "l1": _pt(bus_tgt + es_ev * 1.6, 1.6),
	}

	# 15. Shot 15 (Viaje Rápido arrival at Cementerio bus shelter at dusk)
	var cm = G.world.get("cementerio")
	var c_stop: Vector2 = cm.bus_stop if cm != null and cm.bus_stop != Vector2.ZERO else Vector2(-120.0, -1420.0)
	var c_h: float = float(cm.bus_h) if cm != null and cm.get("bus_h") != null else 0.0
	var c_fwd := Vector2(sin(c_h), cos(c_h))
	var c_rt := Vector2(c_fwd.y, -c_fwd.x)
	_shot_keypoints[15] = {
		"p0": _pt(c_stop + c_fwd * 12.0 + c_rt * 4.5, 2.2),
		"p1": _pt(c_stop + c_fwd * 5.0 - c_rt * 3.5, 2.6),
		"l0": _pt(c_stop - c_fwd * 1.5, 1.8),
		"l1": _pt(c_stop - c_fwd * 2.5, 2.0),
		"stop": c_stop, "h": c_h,
	}

	# 16. Shot 16 (Juani La Apariciones: 1st-person night vision REC + Tío Gerardo enharinado!)
	var j_u0: Vector2 = cm.map_at(41.5, 86.0) if cm != null else c_stop
	var j_u1: Vector2 = cm.map_at(50.5, 86.0) if cm != null else c_stop + Vector2(9, 0)
	var j_ghost: Vector2 = cm.map_at(59.5, 86.2) if cm != null else c_stop + Vector2(18, 0)
	var j_juani: Vector2 = cm.map_at(53.0, 88.2) if cm != null else c_stop + Vector2(11, 2)
	_shot_keypoints[16] = {
		"p0": _pt(j_u0, 1.62), "p1": _pt(j_u1, 1.62),
		"l0": _pt(j_ghost, 1.35), "l1": _pt(j_ghost, 1.35),
		"ghost": j_ghost, "juani": j_juani,
	}

	# 17. Shot 17 (Traffic impatience gag: pedestrian idle on sunny wide road bumped after wait)
	var r17_a := Vector2(214.7, 317.5)
	var r17_b := Vector2(328.5, 355.5)
	var r17_fwd := (r17_b - r17_a).normalized()
	var r17_rt := Vector2(-r17_fwd.y, r17_fwd.x)
	var g_ped := r17_a + r17_fwd * 58.0
	_shot_keypoints[17] = {
		"p0": _pt(g_ped + r17_rt * 1.4 + r17_fwd * 15.0, 2.0),
		"p1": _pt(g_ped + r17_rt * 1.4 + r17_fwd * 10.5, 2.15),
		"l0": _pt(g_ped + r17_fwd * 1.0, 1.25),
		"l1": _pt(g_ped + r17_fwd * 1.8 - r17_rt * 0.4, 1.35),
		"ped": g_ped, "fwd": r17_fwd, "rt": r17_rt,
	}

	# 18. Shot 18 (Illuminated night crane over restored Bus Station + End-Card)
	var n_p0: Vector2 = es.map_at(-8.0, 38.0) if es != null else Vector2(342.0, 535.0)
	var n_p1: Vector2 = es.map_at(24.0, 44.0) if es != null else Vector2(378.0, 540.0)
	var n_tgt: Vector2 = es.map_at(14.5, 10.0) if es != null else Vector2(368.0, 506.0)
	_shot_keypoints[18] = {
		"p0": _pt(n_p0, 9.5), "p1": _pt(n_p1, 17.5),
		"l0": _pt(n_tgt, 3.0), "l1": _pt(n_tgt, 2.2),
	}

func _build_animation() -> void:
	var anim := Animation.new()
	anim.length = DURATION

	var tr_pos := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_pos, "TrailerRenderViewport/TrailerCamera3D:global_position")
	anim.track_set_interpolation_type(tr_pos, Animation.INTERPOLATION_LINEAR)

	var tr_look := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_look, "LookTarget:global_position")
	anim.track_set_interpolation_type(tr_look, Animation.INTERPOLATION_LINEAR)

	var tr_fov := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_fov, "TrailerRenderViewport/TrailerCamera3D:fov")
	anim.track_set_interpolation_type(tr_fov, Animation.INTERPOLATION_LINEAR)

	for sh in _shots:
		var sid := _src_id(sh)
		var t0: float = float(sh["t0"])
		var t1: float = float(sh["t1"])
		var dur: float = maxf(0.01, t1 - t0)
		var kp: Dictionary = _shot_keypoints[sid]
		var p0: Vector3 = kp["p0"]
		var p1: Vector3 = kp["p1"]
		var l0: Vector3 = kp["l0"]
		var l1: Vector3 = kp["l1"]
		var fov0: float = float(sh["fov0"])
		var fov1: float = float(sh["fov1"])

		var steps := maxi(8, int(ceil(dur * 24.0)))
		for s in range(steps + 1):
			var u := float(s) / float(steps)
			var kt := t0 + u * (dur - 0.002)
			var ease_u := u * u * (3.0 - 2.0 * u)
			anim.track_insert_key(tr_pos, kt, p0.lerp(p1, ease_u))
			anim.track_insert_key(tr_look, kt, l0.lerp(l1, ease_u))
			anim.track_insert_key(tr_fov, kt, lerpf(fov0, fov1, ease_u))

	var tr_fade := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_fade, "TrailerRenderViewport/TrailerCanvas/TrailerUI/FadeRect:color:a")
	anim.track_set_interpolation_type(tr_fade, Animation.INTERPOLATION_CUBIC)
	anim.track_insert_key(tr_fade, 0.0, 1.0)
	anim.track_insert_key(tr_fade, 0.22, 0.0)
	anim.track_insert_key(tr_fade, DURATION - 0.55, 0.0)
	anim.track_insert_key(tr_fade, DURATION - 0.05, 1.0)
	anim.track_insert_key(tr_fade, DURATION, 1.0)

	var flash_times := [12.350, 18.670, 31.420] if is_vertical else [12.350, 18.750, 34.150, 47.150]
	var tr_flash := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_flash, "TrailerRenderViewport/TrailerCanvas/TrailerUI/FlashRect:color:a")
	anim.track_set_interpolation_type(tr_flash, Animation.INTERPOLATION_LINEAR)
	anim.track_insert_key(tr_flash, 0.0, 0.0)
	for ft in flash_times:
		anim.track_insert_key(tr_flash, ft - 0.03, 0.0)
		anim.track_insert_key(tr_flash, ft, 0.42)
		anim.track_insert_key(tr_flash, ft + 0.14, 0.0)

	var end_t0 := 38.600 if is_vertical else 53.880
	var tr_end := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(tr_end, "TrailerRenderViewport/TrailerCanvas/TrailerUI/EndHolder:modulate:a")
	anim.track_set_interpolation_type(tr_end, Animation.INTERPOLATION_CUBIC)
	anim.track_insert_key(tr_end, 0.0, 0.0)
	anim.track_insert_key(tr_end, end_t0, 0.0)
	anim.track_insert_key(tr_end, end_t0 + 0.42, 1.0)
	anim.track_insert_key(tr_end, DURATION - 0.55, 1.0)
	anim.track_insert_key(tr_end, DURATION - 0.05, 0.0)

	var lib := AnimationLibrary.new()
	lib.add_animation("trailer_main", anim)
	anim_player.add_animation_library("", lib)

func _clear_shot_actors() -> void:
	_bus_anim.clear()
	for e in _shot_cars:
		if is_instance_valid(e["car"]):
			e["car"].queue_free()
	_shot_cars.clear()
	for e in _shot_walkers:
		if is_instance_valid(e["npc"]):
			G.npcs.erase(e["npc"])
			e["npc"].queue_free()
	_shot_walkers.clear()
	for p in _shot_props:
		if is_instance_valid(p):
			p.queue_free()
	_shot_props.clear()
	for c in _hidden_parked:
		if is_instance_valid(c):
			c.visible = true
	_hidden_parked.clear()
	for n in _hidden_npcs:
		if is_instance_valid(n):
			n.visible = not n.away
	_hidden_npcs.clear()

	# Reset temporary visual states between shots
	if rec_ctrl != null:
		rec_ctrl.visible = false
	if rec_spot != null:
		rec_spot.visible = false
	if guardao_panel != null:
		guardao_panel.visible = false
	if G.env != null and not _env_saved.is_empty():
		G.env.adjustment_saturation = float(_env_saved["sat"])
		G.env.adjustment_contrast = float(_env_saved["con"])
		G.env.adjustment_brightness = float(_env_saved["bri"])
		G.env.fog_enabled = true
		G.env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		G.env.fog_density = 0.00018
		G.env.fog_depth_begin = 160.0
		G.env.fog_depth_end = 290.0
		G.env.fog_depth_curve = 1.0
		G.env.fog_sky_affect = 0.10
		G.env.ambient_light_energy = float(_env_saved["amb"])
	if cam != null:
		cam.far = 2000.0
	if G.get("siluetas") != null and G.siluetas != null:
		G.siluetas.set_on(G, false)

func _hide_near(center: Vector2, radius: float) -> void:
	for c in G.cars:
		if is_instance_valid(c) and c.visible and c.p.distance_to(center) < radius:
			c.visible = false
			_hidden_parked.append(c)
	for e in G.traffic.list:
		var tc = e["car"]
		if is_instance_valid(tc) and tc.visible and tc.p.distance_to(center) < radius:
			tc.visible = false
			_hidden_parked.append(tc)
	for n in G.npcs:
		if is_instance_valid(n) and n.visible and n.p.distance_to(center) < radius:
			n.visible = false
			_hidden_npcs.append(n)

func _spawn_scripted_car(kind: String, hex: int, p0: Vector2, p1: Vector2, speed := 10.0, role := "drive", opts: Dictionary = {}) -> Dictionary:
	var c := CarS.new()
	c.name = "TrailerCar_%d" % _shot_cars.size()
	c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	c.collision_layer = 0
	c.collision_mask = 0
	c.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	c.freeze = true
	c.set_physics_process(false)
	var d := (p1 - p0).normalized() if p1.distance_to(p0) > 0.05 else Vector2(0, 1)
	var hd := float(opts.get("h", atan2(d.x, d.y)))
	add_child(c)
	c.setup(kind, hex, p0, hd)
	c.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	c.freeze = true
	c.set_physics_process(false)
	c.collision_layer = 0
	c.collision_mask = 0
	c.global_position = Vector3(p0.x, MapData.height(p0) + 0.06, p0.y)
	c.rotation = Vector3(0.0, hd, 0.0)
	c.reset_physics_interpolation()
	var entry := {"car": c, "p": p0, "p0": p0, "p1": p1, "dir": d, "h": hd, "speed": speed, "role": role, "t": 0.0}
	_shot_cars.append(entry)
	return entry

func _spawn_scripted_npc(p0: Vector2, p1: Vector2, role := "walk", voice := "", custom_look: Dictionary = {}, opts: Dictionary = {}) -> Dictionary:
	var voices := ["old_f", "old_m", "adult_f", "adult_m", "old_f", "adult_f"]
	var v: String = voice if voice != "" else voices[_shot_walkers.size() % voices.size()]
	var lk: Dictionary = custom_look.duplicate() if not custom_look.is_empty() else G._neighbour_look(v)
	var n = G.spawn_neighbour(p0, false, lk)
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	n.walker = false
	n.still = true
	n.away = false
	n.visible = true
	if "fade_own" in n:
		n.fade_own = 999.0
	n.collision_layer = 0
	n.collision_mask = 0
	var dir := (p1 - p0).normalized() if p1.distance_to(p0) > 0.05 else Vector2(0, 1)
	n.h = float(opts.get("h", atan2(dir.x, dir.y)))
	n.p = p0
	var base_y: float = float(opts.get("y", MapData.foot(p0)))
	n.global_position = Vector3(p0.x, base_y, p0.y)
	n.sync()
	n.reset_physics_interpolation()
	if bool(opts.get("sit", false)) and n.has_method("set_sit"):
		n.set_sit(true, float(opts.get("seat_y", base_y + 0.49)))
		n.sync()
	var entry := {
		"npc": n, "role": role, "p0": p0, "p1": p1, "dir": dir, "base_y": base_y, "base_h": n.h,
		"lock_y": opts.has("y"),
		"speed": float(opts.get("speed", 1.35)), "phase": randf() * TAU, "hit_t": float(opts.get("hit_t", 1.15)),
		"knock_dir": opts.get("knock_dir", Vector2(0.0, -1.0)),
	}
	_shot_walkers.append(entry)
	return entry

func _spawn_lane_crowd(a: Vector2, b: Vector2, count: int, width := 1.4, speed_lo := 1.1, speed_hi := 1.65) -> void:
	var dir := (b - a).normalized()
	var ln := a.distance_to(b)
	var rt := Vector2(-dir.y, dir.x)
	for i in range(count):
		var frac := (float(i) + 0.5) / float(maxi(1, count))
		var side := -1.0 if (i % 2 == 0) else 1.0
		var lat := side * width
		var p0 := a + dir * (frac * ln) + rt * lat
		var forward := (i % 2 == 0)
		var p1 := (b if forward else a) + rt * lat
		_spawn_scripted_npc(p0, p1, "walk", "", {}, {"speed": lerpf(speed_lo, speed_hi, float(i % 5) / 4.0)})

func _sync_world_for_shot(clock_val: float, focus2: Vector2) -> void:
	G.weekday = 2
	G.clock = clock_val
	if G.get("luz_fx") != null and G.luz_fx != null:
		G.luz_fx.fog_base = 0.00018
		G.luz_fx.silent = false
	G.set_time(clock_val)
	if G.env != null:
		G.env.fog_enabled = true
		G.env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		G.env.fog_density = minf(G.env.fog_density, 0.00045)
	if G.sky_fx != null and clock_val >= 20.5:
		G.sky_fx.night = 1.0
	if G.eventos != null:
		G.eventos.set_paused(true)
	G.player.p = focus2 + Vector2(95.0, 95.0)
	G.player.sync()
	G.player.visible = false

func _orient_camera() -> void:
	var dist := cam.global_position.distance_to(look_target.global_position)
	if dist > 0.05:
		cam.look_at(look_target.global_position, Vector3.UP)
		if _shot_idx >= 0 and _shot_idx < _shots.size():
			var sh: Dictionary = _shots[_shot_idx]
			var dur: float = maxf(0.01, float(sh["t1"]) - float(sh["t0"]))
			var wi: float = float(sh.get("whip_in", 0.0))
			var wo: float = float(sh.get("whip_out", 0.0))
			var yaw_off := 0.0
			if absf(wi) > 0.01 and _shot_t < 0.14:
				var u := 1.0 - clampf(_shot_t / 0.14, 0.0, 1.0)
				yaw_off += wi * u * u
			if absf(wo) > 0.01 and _shot_t > dur - 0.14:
				var u2 := clampf((_shot_t - (dur - 0.14)) / 0.14, 0.0, 1.0)
				yaw_off += wo * u2 * u2
			if absf(yaw_off) > 0.001:
				cam.rotate_y(yaw_off)
		if absf(_cam_roll_deg) > 0.05:
			cam.rotate_object_local(Vector3.FORWARD, deg_to_rad(_cam_roll_deg))

func stage_shot(id: int, force_est_abandoned := false) -> void:
	_clear_shot_actors()
	_shot_idx = -1
	for i in range(_shots.size()):
		if int(_shots[i]["id"]) == id:
			_shot_idx = i
			break
	if _shot_idx < 0:
		return
	var sh_info: Dictionary = _shots[_shot_idx]
	var sid := _src_id(sh_info)
	_shot_t = 0.0
	_fp_bob = (sid == 16)

	var kp: Dictionary = _shot_keypoints[sid]
	var focus2 := Vector2(kp["l0"].x, kp["l0"].z)
	_sync_world_for_shot(float(sh_info["clock"]), focus2)
	_hide_all_hud()

	var use_abandoned := force_est_abandoned or _force_est_before
	print("  [stage_shot] id=%d src=%d abandoned=%s" % [id, sid, str(use_abandoned)])
	var es = G.world.get("estacion")
	if es != null and es.has_method("set_restored"):
		es.set_restored(not use_abandoned)

	cam.global_position = kp["p0"]
	look_target.global_position = kp["l0"]
	cam.fov = float(sh_info["fov0"])
	_cam_roll_deg = float(sh_info["roll0"])
	_orient_camera()
	cam.reset_physics_interpolation()

	match sid:
		1: # FPS Wipe driving shot (multi-car + pedestrians so 18 vs 60 fps pops)
			_hide_near(focus2, 65.0)
			_spawn_scripted_car("z15", 0xf4f4f0, kp["car_a"], kp["car_b"], 5.4, "drive")
			_spawn_scripted_car("edison", 0x1f1f24, kp["opp_a"], kp["opp_b"], 8.5, "drive")
			_spawn_lane_crowd(kp["walk_a"], kp["walk_b"], 8, 0.55, 1.3, 1.65)
		2: # 300m ceiling + depth fog + Osborne bull distant silhouette
			_hide_near(Vector2(570.0, 1740.0), 60.0)
			cam.far = 310.0
			if G.env != null:
				G.env.fog_enabled = true
				G.env.fog_mode = Environment.FOG_MODE_DEPTH
				G.env.fog_density = 1.0
				G.env.fog_depth_begin = 140.0
				G.env.fog_depth_end = 285.0
				G.env.fog_depth_curve = 1.0
				G.env.fog_sky_affect = 0.5
			if G.get("siluetas") != null and G.siluetas != null:
				G.siluetas.set_on(G, true)
				for p_pair in G.siluetas._parts:
					(p_pair[0] as Node3D).visible = true
					(p_pair[1] as Node3D).visible = false
				if G.siluetas._mat != null and G.sierras != null and G.sierras.get("_hito_mat") != null:
					var hm: ShaderMaterial = G.sierras._hito_mat
					var hc: Color = hm.get_shader_parameter("haze")
					G.siluetas._mat.set_shader_parameter("haze", Color(hc.r * 0.72, hc.g * 0.72, hc.b * 0.72))
					G.siluetas._mat.set_shader_parameter("night", 0.0)
		3: # Autosave "Guardao" over lively street
			_hide_near(focus2, 55.0)
			_spawn_lane_crowd(kp["walk_a"], kp["walk_b"], 8, 0.7, 1.25, 1.5)
			_spawn_scripted_car("panda", 0x6fb7e6, kp["car_a"], kp["car_b"], 8.5, "drive")
			guardao_panel.visible = true
		4, 5, 6, 8: # Rapid architectural showcase shots
			_hide_near(focus2, 45.0)
		7: # Pedroprix canopy + parked refueling car
			_hide_near(focus2, 45.0)
			_spawn_scripted_car("z15", 0xf4f4f0, kp["car_at"], kp["car_at"], 0.0, "still", {"h": float(kp["car_h"])})
		9: # Mercamona supermarket interior + cashier at till 1
			if G.env != null:
				G.env.fog_enabled = false
			var mt = G.world.mercamona.tienda
			if mt != null:
				mt.visible = true
				var ksp: Vector2 = mt.keeper_spot
				var fsp: Vector2 = mt.counter_front
				var dr := (fsp - ksp).normalized()
				_spawn_scripted_npc(ksp, fsp, "still", "adult_f", {}, {"y": float(mt.level), "h": atan2(dr.x, dr.y)})
				_spawn_scripted_npc(kp["inside"] + Vector2(-1.4, 6.2), kp["inside"] + Vector2(-1.4, 13.5), "walk", "old_f", {}, {"y": float(mt.level), "speed": 1.05})
		10: # Centro Veterinario Valdeacero interior + vet assistant
			if G.env != null:
				G.env.fog_enabled = false
			var vd = G.world.vet2.dentro
			if vd != null:
				vd.visible = true
				var csp: Vector2 = vd.clerk_spot
				_spawn_scripted_npc(csp, csp + Vector2(0.0, -1.0), "still", "adult_m", {}, {"y": float(vd.level), "h": PI})
		11: # Bench sitter + Volsvaguen Fiambre hearse
			_hide_near(focus2, 55.0)
			var b_at: Vector2 = kp["bench"]
			var bf: Vector2 = kp["bench_f"]
			var bh := atan2(bf.x, bf.y)
			var bench_nd := Node3D.new()
			bench_nd.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			add_child(bench_nd)
			bench_nd.global_position = Vector3(b_at.x, MapData.foot(b_at), b_at.y)
			bench_nd.rotation.y = bh
			bench_nd.add_child(Parts.part("box", 0x9c6234, Vector3(0.0, 0.45, 0.0), Vector3(1.5, 0.08, 0.46)))
			bench_nd.add_child(Parts.part("box", 0x9c6234, Vector3(0.0, 0.80, -0.20), Vector3(1.5, 0.36, 0.07)))
			bench_nd.add_child(Parts.part("box", 0x26262a, Vector3(-0.60, 0.22, 0.0), Vector3(0.09, 0.44, 0.40)))
			bench_nd.add_child(Parts.part("box", 0x26262a, Vector3(0.60, 0.22, 0.0), Vector3(0.09, 0.44, 0.40)))
			_shot_props.append(bench_nd)
			_spawn_scripted_npc(b_at, b_at + bf, "sit", "old_m", {}, {"sit": true, "seat_y": MapData.foot(b_at) + 0.49, "h": bh})
			_spawn_scripted_car("fiambre", 0x16161a, kp["hearse_a"], kp["hearse_b"], 5.5, "drive")
		12: # Station park + Felipe El Perchos
			_hide_near(focus2, 50.0)
			_spawn_scripted_npc(kp["perchos"], focus2, "still", "old_m", PerchosS.LOOK.duplicate(), {"h": 0.4})
			_spawn_lane_crowd(kp["perchos"] + Vector2(-8.0, 2.0), kp["perchos"] + Vector2(10.0, 2.0), 4, 0.9, 1.1, 1.35)
		13: # Station before/after wipe
			_hide_near(focus2, 65.0)
			if not use_abandoned and es != null:
				_spawn_lane_crowd(es.map_at(3.0, 17.5), es.map_at(26.0, 17.5), 6, 0.9, 1.2, 1.45)
		14: # Fast Travel: Bus driving smoothly into bay 2 & opening door
			_hide_near(focus2, 55.0)
			if es != null and G.get("autobuses") != null and G.autobuses != null and load(es.BUS) != null:
				var bay: Dictionary = G.autobuses._bay_of(es)
				var d: Vector2 = bay["d"]
				var mid: Vector2 = bay["mid"]
				var coach := Node3D.new()
				coach.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
				var model: Node3D = (load(es.BUS) as PackedScene).instantiate()
				model.scale = Vector3.ONE * float(es.BUS_S)
				coach.add_child(model)
				var wide: float = float(bay["wide"])
				var x: float = -wide / 2.0
				var leaf := Node3D.new()
				leaf.add_child(Parts.part("box", 0x2c3034, Vector3.ZERO, Vector3(0.05, 1.9, 0.9)))
				leaf.add_child(Parts.part("box", 0x7d97a6, Vector3(-0.012, 0.12, 0.0), Vector3(0.04, 1.4, 0.76)))
				leaf.position = Vector3(x - 0.03, 0.38 + 0.95, 3.34)
				coach.add_child(leaf)
				add_child(coach)
				_shot_props.append(coach)
				var start_f: Vector2 = mid - d * 11.5
				var end_f: Vector2 = mid
				var dir_w: Vector2 = (es.map_at(end_f.x + d.x, end_f.y + d.y) - es.map_at(end_f.x, end_f.y)).normalized()
				coach.rotation = Vector3(float(bay["pitch"]), atan2(dir_w.x, dir_w.y), 0.0)
				_bus_anim = {"coach": coach, "leaf": leaf, "es": es, "f0": start_f, "f1": end_f, "g": float(bay["g"]), "leaf_x0": x - 0.03}
				var p_wait: Vector2 = es.map_at(end_f.x - bay["n"].x * 0.9, end_f.y - bay["n"].y * 0.9)
				_spawn_scripted_npc(p_wait - es.EV * 1.4, p_wait, "walk", "adult_m", {}, {"speed": 1.15})
		15: # Arrival at Cemetery bus stop at dusk
			_hide_near(focus2, 45.0)
			var fw := Vector2(sin(float(kp["h"])), cos(float(kp["h"])))
			_spawn_scripted_npc(kp["stop"], kp["stop"] + fw * 3.5, "walk", "adult_m", {}, {"speed": 1.25})
		16: # Juani La Apariciones: 1st-person night vision REC + Tío Gerardo enharinado!
			_hide_near(focus2, 55.0)
			rec_ctrl.visible = true
			rec_spot.visible = true
			if G.env != null:
				G.env.adjustment_enabled = true
				G.env.adjustment_saturation = 0.25
				G.env.adjustment_brightness = 1.45
				G.env.adjustment_contrast = 1.22
				G.env.ambient_light_energy = 0.85
			_spawn_scripted_npc(kp["juani"], kp["ghost"], "still", "adult_f", JuaniS.LOOK.duplicate())
			var g0 = G.named.get("genaro")
			var glk: Dictionary = (g0.look_data as Dictionary).duplicate() if g0 != null and is_instance_valid(g0) else {"face": 6, "top": 6, "brows": 1, "hat": "beret"}
			glk["skin"] = 0xe8d3bd
			glk["shirt"] = 0xf5f4f0
			glk["shirt2"] = 0xefede8
			glk["hair"] = 0xffffff
			glk["brow_color"] = 0xffffff
			glk["harina"] = true
			_spawn_scripted_npc(kp["ghost"], kp["juani"], "still", "old_m", glk)
		17: # Impatient traffic barge gag
			var ped: Vector2 = kp["ped"]
			var fwd: Vector2 = kp["fwd"]
			var rt17: Vector2 = kp["rt"]
			_hide_near(ped, 55.0)
			var kd := (fwd - rt17 * 0.4).normalized()
			_spawn_scripted_npc(ped, ped + fwd, "knock", "adult_m", {}, {"h": atan2(fwd.x, fwd.y), "hit_t": 0.90, "knock_dir": kd})
			_spawn_scripted_car("panda", 0x3b5fa8, ped - fwd * 3.8, ped + fwd * 10.0, 7.6, "barge")
		18: # Night bus station climax + End-Card
			_hide_near(focus2, 85.0)
			_spawn_lane_crowd(es.map_at(3.0, 17.5), es.map_at(26.0, 17.5), 6, 0.9, 1.2, 1.45)

func _tick_shot_actors(dt: float) -> void:
	_shot_t += dt

	# Bus sliding into station bay 2 + door opening
	if not _bus_anim.is_empty():
		var coach: Node3D = _bus_anim["coach"]
		var leaf: Node3D = _bus_anim["leaf"]
		var es = _bus_anim["es"]
		var u := clampf(_shot_t / 2.6, 0.0, 1.0)
		var ease_u := 1.0 - pow(1.0 - u, 3.0)
		var f: Vector2 = (_bus_anim["f0"] as Vector2).lerp(_bus_anim["f1"], ease_u)
		var w2: Vector2 = es.map_at(f.x, f.y)
		coach.global_position = Vector3(w2.x, float(_bus_anim["g"]), w2.y)
		var du := clampf((_shot_t - 2.65) / 0.65, 0.0, 1.0)
		var ds := du * du * (3.0 - 2.0 * du)
		leaf.position = Vector3(float(_bus_anim["leaf_x0"]) - ds * 0.08, leaf.position.y, 3.34 + ds * 0.92)
		coach.reset_physics_interpolation()

	for ce in _shot_cars:
		var c = ce["car"]
		if not is_instance_valid(c):
			continue
		var role: String = ce["role"]
		ce["t"] = float(ce["t"]) + dt
		var speed := float(ce["speed"])
		if role == "barge":
			speed = 0.0 if float(ce["t"]) < 0.60 else float(ce["speed"])
		if speed > 0.05:
			var np: Vector2 = (ce["p"] as Vector2) + (ce["dir"] as Vector2) * speed * dt
			ce["p"] = np
			c.global_position = Vector3(np.x, MapData.height(np) + 0.06, np.y)
			c.rotation = Vector3(0.0, float(ce["h"]), 0.0)
			if c.has_method("spin_wheels"):
				c.spin_wheels(speed * dt)
			c.reset_physics_interpolation()

	for e in _shot_walkers:
		var n = e["npc"]
		if not is_instance_valid(n):
			continue
		var role: String = e["role"]
		var spd: float = float(e["speed"])
		match role:
			"walk":
				n.p += (e["dir"] as Vector2) * spd * dt
				var wy: float = float(e["base_y"]) if bool(e.get("lock_y", false)) else MapData.foot(n.p)
				n.global_position = Vector3(n.p.x, wy, n.p.y)
				n.anim(true, dt, spd)
			"sit":
				n.anim(false, dt, 0.0)
			"knock":
				var ht := float(e["hit_t"])
				if _shot_t >= ht:
					var kt := _shot_t - ht
					var kd: Vector2 = e.get("knock_dir", Vector2(0.0, -1.0))
					n.p += kd * 7.8 * dt
					var arc_y := maxf(0.0, 1.6 * sin(minf(kt / 0.95, 1.0) * PI))
					n.global_position = Vector3(n.p.x, MapData.foot(n.p) + arc_y, n.p.y)
					n.inner.rotation.x = minf(kt * 3.5, 1.45)
				n.anim(false, dt, 0.0)
			"still":
				n.anim(false, dt, 0.0)
		n.sync()
		n.reset_physics_interpolation()

	if rec_ctrl != null and rec_ctrl.visible:
		rec_ctrl.queue_redraw()
	if guardao_panel != null and guardao_panel.visible:
		var a := clampf(1.0 - absf(_shot_t - 1.5) / 1.35, 0.0, 1.0)
		guardao_panel.modulate.a = a

func _step_world(dt: float) -> void:
	_global_t += dt

	var focus2 := Vector2(look_target.global_position.x, look_target.global_position.z)
	if G.sky_fx != null:
		G.sky_fx.tick(dt, cam.global_position, focus2)
	if G.lights != null:
		G.lights.tick(dt, focus2)

	_tick_shot_actors(dt)

	if _fp_bob:
		# Subtle realistic handheld breathing/camcorder motion (stabilizes at t > 2.2s as breath holds!)
		var shake_k := lerpf(1.0, 0.22, clampf((_shot_t - 1.6) / 1.0, 0.0, 1.0))
		cam.global_position.y += sin(_shot_t * 3.6) * 0.018 * shake_k
		look_target.global_position.x += sin(_shot_t * 2.9) * 0.06 * shake_k
		look_target.global_position.y += cos(_shot_t * 4.1) * 0.045 * shake_k

	_orient_camera()
	cam.reset_physics_interpolation()
	_hide_all_hud()

func _run() -> void:
	while not G._booted:
		await get_tree().process_frame
	G.phase = "trailer"
	_configure_viewport()
	_configure_max_graphics()
	_hide_all_hud()
	_build_nodes()
	_compute_shot_keypoints()
	_build_animation()

	active = true
	await get_tree().process_frame
	await get_tree().process_frame

	if preview_only:
		await _preview_keyframes()
	else:
		await _record_trailer()

func _preview_keyframes() -> void:
	var shots_dir := ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var dt := 1.0 / 30.0
	anim_player.play("trailer_main")
	anim_player.pause()

	var prefix := "t047v" if is_vertical else "t047"
	print("TECH 0.4.7 PREVIEW (%s): Capturing keyframes for %d shots..." % [prefix, _shots.size()])
	for sh in _shots:
		var id: int = int(sh["id"])
		var sid: int = _src_id(sh)
		var t0: float = float(sh["t0"])
		var t1: float = float(sh["t1"])
		var dur: float = t1 - t0
		var sample_at := dur * (0.72 if id == int(_shots[-1]["id"]) else 0.55)

		# Capture "before" state for station match-cut preview
		if sid == 13:
			_force_est_before = true
			stage_shot(id, true)
			anim_player.seek(t0 + sample_at, true, true)
			_step_world(dt)
			await RenderingServer.frame_post_draw
			var img_b: Image = render_vp.get_texture().get_image()
			img_b.save_png("%s/%s_%s_BEFORE.png" % [shots_dir, prefix, String(sh["name"])])
			print("  ok: Saved %s_%s_BEFORE.png" % [prefix, String(sh["name"])])
			_force_est_before = false

		stage_shot(id, false)
		var steps := maxi(2, int(round(dur * 30.0)))
		for s in range(steps):
			var elapsed := s * dt
			var t_now := t0 + elapsed
			anim_player.seek(t_now, true, true)
			_step_world(dt)
			await RenderingServer.frame_post_draw
			if elapsed >= sample_at or s == steps - 1:
				var img: Image = render_vp.get_texture().get_image()
				var out_name := "%s_%s.png" % [prefix, String(sh["name"])]
				img.save_png("%s/%s" % [shots_dir, out_name])
				print("  ok: Saved %s (t = %.2fs)" % [out_name, t_now])
				break

	_clear_shot_actors()
	print("TECH 0.4.7 PREVIEW OK (0 failed)")
	get_tree().quit(0)

func _record_trailer() -> void:
	var tag := "9x16" if is_vertical else "4k"
	var frames_dir := ProjectSettings.globalize_path("res://../logs/trailer_047_%s_frames" % tag)
	var est_dir := ProjectSettings.globalize_path("res://../logs/trailer_047_%s_est_before" % tag)
	DirAccess.make_dir_recursive_absolute(frames_dir)
	DirAccess.make_dir_recursive_absolute(est_dir)

	var total_frames := int(round(DURATION * RECORD_FPS))
	var dt := 1.0 / float(RECORD_FPS)

	anim_player.play("trailer_main")
	anim_player.pause()

	# Pass 0: Render Station Wipe "BEFORE" frames with abandoned state (set_restored(false))
	var wipe_sh := {}
	for sh in _shots:
		if _src_id(sh) == 13:
			wipe_sh = sh
			break
	if not wipe_sh.is_empty():
		var wf0 := int(floor(float(wipe_sh["t0"]) * RECORD_FPS))
		var wf1 := int(ceil(float(wipe_sh["t1"]) * RECORD_FPS))
		print("TECH 0.4.7 EST-BEFORE PASS: Recording frames %d..%d..." % [wf0, wf1])
		_force_est_before = true
		stage_shot(int(wipe_sh["id"]), true)
		for f_idx in range(wf0, mini(wf1 + 2, total_frames)):
			var t_now := f_idx * dt
			anim_player.seek(t_now, true, true)
			_step_world(dt)
			await RenderingServer.frame_post_draw
			var img_b: Image = render_vp.get_texture().get_image()
			img_b.save_jpg("%s/frame_%04d.jpg" % [est_dir, f_idx], 0.96)
		_force_est_before = false

	# Pass 1: Main Production Sequence
	print("TECH 0.4.7 TRAILER: Recording %d frames (%.3f s at %d FPS, %dx%d)..." % [total_frames, DURATION, RECORD_FPS, TARGET_SIZE.x, TARGET_SIZE.y])
	var t_start := Time.get_ticks_msec()
	_shot_idx = -1

	for f_idx in range(total_frames):
		var t_now := f_idx * dt
		for sh in _shots:
			if t_now >= float(sh["t0"]) - 0.0001 and t_now < float(sh["t1"]) - 0.0001:
				if _shot_idx < 0 or int(_shots[_shot_idx]["id"]) != int(sh["id"]):
					stage_shot(int(sh["id"]), false)
				break
		anim_player.seek(t_now, true, true)
		_step_world(dt)

		await RenderingServer.frame_post_draw
		var img: Image = render_vp.get_texture().get_image()
		img.save_jpg("%s/frame_%04d.jpg" % [frames_dir, f_idx], 0.96)
		if f_idx % 120 == 0 or f_idx == total_frames - 1:
			var pct := 100.0 * float(f_idx + 1) / float(total_frames)
			print("  [%5.1f%%] frame %d / %d (t = %.2fs)" % [pct, f_idx + 1, total_frames, t_now])

	var elapsed_s := float(Time.get_ticks_msec() - t_start) / 1000.0
	_clear_shot_actors()
	print("TECH 0.4.7 TRAILER OK (0 failed) — %d frames rendered in %.1f s" % [total_frames, elapsed_s])
	get_tree().quit(0)
