extends Node
## The first night with shadows, on a phone: under lanterns and headlights every material needs other shaders, and all of
## them were made at once when it got dark, with stops of up to two seconds. Here they are made beforehand, one at a time,
## in a tiny picture of its own that nobody sees: a world apart, with the same sky, sun and lamps (Optimización, 28 Dec 2026).
## Each is a short stop too, so only while you would not feel it: talking, with the map or a menu open, or standing still
## with your hands off, and always out of doors (indoors the light is another, and they would be of no use). Once for each
## version; what is not done by nightfall is made when it is seen, as before.

const Muestrario = preload("res://scripts/muestrario.gd")
const Calentar = preload("res://scripts/calentar.gd")
const SIZE := 32
const MARK := "noche"                            # in the settings: the version whose night has been made
const MOST := 100                                # kinds of material, what is seen most first
const STILL := 2.0                               # seconds without moving
const HANDS := 0.6                               # and without touching anything
const PARTS := 3                                 # by day: without the sun, with it, and its shadow
const LIGHTS := [[false, false], [true, false], [false, true], [true, true]]      # lantern, headlights

var G
var view: SubViewport
var cam: Camera3D
var sun: DirectionalLight3D
var second: DirectionalLight3D                   # luz.gd's bounce
var lamp: OmniLight3D
var beam: SpotLight3D
var tile: ArrayMesh
var S                                            # siesta.gd: whether this phone needs it
var off := false                                 # (a test)
var made := 0                                    # steps done, and the longest frame of them (the test)
var worst := 0
var _busy := false
var _filled := false
var _still := 0.0
var _wait := 0.0
var _at := Vector3.ZERO
var _touched := 0
var keep: Array = [_stars(), _sticker()]          # held for good, so that what is made for them stays made
var queue := []                                  # [material, many at a time, how many wear it, which of LIGHTS, second sun, which of PARTS]

func setup(game, siesta) -> void:
	G = game
	S = siesta
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(e: InputEvent) -> void:
	if not (e is InputEventMouseMotion) and not (e is InputEventJoypadMotion and absf(e.axis_value) < 0.3):
		_touched = Time.get_ticks_msec()

func _process(dt: float) -> void:
	if off or G == null or not G._booted or G.luz_fx == null:
		return
	var here: bool = int(Settings.data["shadows"]) > 0 and S._here()
	G.luz_fx.all_night = int(Settings.data["shadows"]) > 0 and S._phone()      # (a PowerVR's too: its going out would ask for more)
	if not here or _busy or String(Settings.data.get(MARK, "")) == Calentar.key() or not _calm(dt):
		return
	_wait -= minf(dt, 0.1)
	if _wait > 0.0:
		return
	_busy = true
	if not _filled:
		_filled = true
		build()
		fill(MOST)
		_wait = 0.5
	elif queue.is_empty():
		Settings.data[MARK] = Calentar.key()
		if not Settings.testing:
			Settings.save()
		view.queue_free()
		view = null
	else:
		var ms: int = await step()
		_wait = 0.0 if ms < 50 else clampf(ms * 0.0015, 0.3, 0.8)      # (made already, another time: the next at once)
	_busy = false

## out of doors, and nothing on the screen moving by your hand
func _calm(dt: float) -> bool:
	if not (G.phase in ["play", "free", "talking"]) or S.on or S.holds() or not S.made() or G.luz_fx.level <= 0 or G.indoors or G.cine_lock or G.coop \
			or G.side != null or G.get_viewport().get_camera_3d() == null or (G.epilogo != null and G.epilogo.on):
		_still = 0.0
		return false
	var at: Vector3 = (G.in_car if G.in_car != null else G.player).global_position
	_still = _still + minf(dt, 0.1) if at.distance_squared_to(_at) < 0.0004 else 0.0
	_at = at
	if Time.get_ticks_msec() - _touched < HANDS * 1000.0:
		return false
	return (_still >= STILL and G.phase != "talking") or G.dlg != null or G.phone_call != null or G.map_open or G.menu.visible or G.paused

func build() -> void:
	var main: Viewport = G.get_viewport()
	view = SubViewport.new()
	view.own_world_3d = true
	view.world_3d = World3D.new()
	view.size = Vector2i(SIZE, SIZE)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for p in ["msaa_3d", "screen_space_aa", "use_taa", "use_hdr_2d", "scaling_3d_mode", "scaling_3d_scale", "use_debanding"]:
		view.set(p, main.get(p))
	add_child(view)
	var we := WorldEnvironment.new()
	we.environment = G.env
	view.add_child(we)
	cam = Camera3D.new()
	cam.position = Vector3(0, 0, 4)
	cam.current = true
	view.add_child(cam)
	sun = DirectionalLight3D.new()
	view.add_child(sun)
	second = DirectionalLight3D.new()
	second.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	second.light_specular = 0.0
	second.light_energy = 0.1
	view.add_child(second)
	lamp = OmniLight3D.new()
	lamp.position = Vector3(0, 0.5, 1.0)
	lamp.omni_range = 4.0
	view.add_child(lamp)
	beam = SpotLight3D.new()
	beam.position = Vector3(0, 0, 2.0)
	beam.spot_range = 6.0
	beam.spot_angle = 40.0
	view.add_child(beam)
	var m := Muestrario.new()
	tile = m._tile()
	m.free()

func _match_sun() -> void:
	for p in ["shadow_enabled", "directional_shadow_mode", "directional_shadow_blend_splits", "directional_shadow_max_distance", "sky_mode",
			"shadow_blur", "shadow_bias", "shadow_normal_bias", "light_specular", "light_angular_distance", "rotation"]:
		sun.set(p, G.sun.get(p))

## everything the town wears, the commonest first; every mixture of lights of one before the next
func fill(most := 0) -> void:
	queue = []
	var all := Muestrario.gather(G)
	for m in keep.slice(0, 2):                   # (nobody may be wearing them now)
		all.push_front([m, false, 1])
	# Kind by kind, the most seen first: its day, which the board may not have reached (a stop where it is first seen; what it
	# did make goes by at once), in three short pauses and not a long one, and then its night. Last, the day of what is rare
	for i in all.size():
		var a: Array = all[i]
		for part in PARTS:
			queue.append([a[0], a[1], a[2], 0, true, part])
		if most <= 0 or i < most:
			for l in range(1, LIGHTS.size()):    # (by night the second sun stays on: luz.gd)
				queue.append([a[0], a[1], a[2], l, true, PARTS - 1])

## the stars over somebody knocked down (chara.gd dazed): made at the first knock, the one shader nothing in the town has before
static func _stars() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## the pictures stuck on the delivery vans (furgoneta_body.gd decal): the vans are made anew every day, and their kind went with the old ones
static func _sticker() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.texture_repeat = false
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.45
	return m

## one of them; the milliseconds of the longest frame
func step() -> int:
	var q: Array = queue.pop_front()
	if q[3] == 0 and q[5] == 0:
		keep.append(q[0])                        # (the engine throws a shader away with the last material that wears it)
	_match_sun()
	lamp.visible = LIGHTS[q[3]][0]
	beam.visible = LIGHTS[q[3]][1]
	second.visible = q[4]
	sun.visible = q[5] > 0
	var m := Muestrario.new()
	var g: GeometryInstance3D = m._show(tile, q[0], q[1])
	m.free()
	g.ignore_occlusion_culling = true
	if q[5] < PARTS - 1:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(g)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var longest := 0
	for i in 2:
		var t := Time.get_ticks_msec()
		await get_tree().process_frame
		longest = maxi(longest, Time.get_ticks_msec() - t)
	g.queue_free()
	made += 1
	worst = maxi(worst, longest)
	return longest
