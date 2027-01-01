extends Node
## The soft focus of the trailer, in the game (the user, 28 Dec 2026: «Para la 0.7.1 miramos lo del desenfoque que me ha
## gustado como queda en el trailer»): you and whoever you talk to sharp, what is behind and right before the lens soft.
## Avanzado → Desenfoque de fondo (Settings "foco", on or off): in talks, scenes and the standby shots, never as you
## play. Of two strengths the user chose the stronger («B», 28 Dec 2026); as you walk it was hardly seen, and left out.
## The engine's own depth of field, which a phone's renderer (gl_compatibility) has not got: there it is always off, and
## the row is not in the menu. With nothing to soften the camera has no attributes at all, so it costs nothing.
const AMOUNT := 0.144            # how soft at 1080 lines (the engine counts it in pixels: scaled by the lines drawn)
const NEAR_ALL := 9.0            # a shot this close is softened whole; from here on less and less,
const FAR_NONE := 18.0           # and a wide shot not at all

var G
var att := CameraAttributesPractical.new()
var k := 0.0                     # how much there is now, 0..1
var tried := false               # (the self-test keeps the pictures as they were, but where it tries this)
const Words := preload("res://scripts/murmullo.gd")
var _d := 5.0                    # how far off is what is sharp

static func can() -> bool:
	return RenderingServer.get_current_rendering_method() != "gl_compatibility"

func setup(game) -> void:
	G = game
	process_priority = 60        # (after the game has put its camera where it goes)

## is the camera on a shot of somebody: a talk, a scene, standing by
func shot() -> bool:
	if not bool(Settings.data.get("foco", true)) or (Settings.testing and not tried) or G.cam == null or not G.cam.current or G.menu == null or G.menu.visible or G.map_open or G.paused:
		return false
	if (G.dron != null and G.dron.on) or (G.camara != null and G.camara.on) or G.air_cine:
		return false
	return (G.escenas != null and G.escenas.on) or G._talk_with != null or (G._car_idle_on and G.standby_on)

func _process(dt: float) -> void:
	if G == null or not can():
		return
	var want := 0.0
	if shot():
		var d: float = G.cam.global_position.distance_to(G.cam_look)
		want = 1.0 - smoothstep(NEAR_ALL, FAR_NONE, d)
		_d = d if k < 0.02 or absf(d - _d) > 3.0 else lerpf(_d, d, 1.0 - exp(-8.0 * dt))      # (a cut: at once)
	k = move_toward(k, want, dt * 2.0)
	if Words.soft != (k > 0.001):    # (the words over the neighbours' heads: murmullo.gd)
		Words.soft = k > 0.001
		get_tree().call_group("murmullos", "at_depth")
	if k <= 0.001:
		if G.cam != null and G.cam.attributes == att:
			G.cam.attributes = null
		return
	_put()

func _put() -> void:
	var vp := get_viewport()
	var lines: float = vp.get_visible_rect().size.y if vp is SubViewport else float(get_window().size.y)
	att.dof_blur_amount = AMOUNT * k * lines * vp.scaling_3d_scale / 1080.0
	att.dof_blur_far_enabled = true
	att.dof_blur_near_enabled = true
	# (sharp a step round what it looks at, and quickly soft: the wall behind a talk is 2 or 3 m off)
	att.dof_blur_far_distance = _d + 1.0
	att.dof_blur_far_transition = _d * 0.9
	att.dof_blur_near_distance = _d * 0.7
	att.dof_blur_near_transition = _d * 0.45
	if G.cam.attributes != att:
		G.cam.attributes = att
