extends Node3D
## The sky of a rainy day (the user, 25 Dec 2026: «antes de que empiece a llover se podría empezar a nublar y poner gris
## las nubes poco a poco hasta que empieza a llover. Incluso algún rayo de vez en cuando en la parte más torrencial (sin
## que parezca un huracán)»).
##   - For an hour and a half of the clock before the day's shower (three minutes) the clouds swell and go grey, the blue
##     goes out of the sky and the sun loses its strength; in the hour after it, it all clears again.
##   - In the middle of the shower the drops fall harder and, every half a minute or so, there is a soft flash; now and
##     then the bolt is seen, far off. The thunder comes behind it, later the farther it fell.
## game.gd _weather_tick calls tick() while you play, and _apply_sky paint() after the hour's own light. Nothing is kept:
## it all comes from the clock and from G.rain, so a loaded game has the sky it was saved with.

const BEFORE := 1.5               # hours of the clock: the clouds coming...
const AFTER := 1.0                # ...and going
const EASE := 25.0                # seconds from clear to grey when the rain was asked for (set_rain, the co-op room)
const EVERY := Vector2(22.0, 48.0)      # seconds between flashes at the hardest of it
const GREY_TOP := Color(0.50, 0.525, 0.555)
const GREY_HOR := Color(0.70, 0.715, 0.73)

var G
var cloud := 0.0                  # 0 the sky of any day .. 1 all grey
var hard := 0.0                   # 0 a shower .. 1 the hardest of it
var bolts := 0                    # how many flashes so far (the self-test)
var _clock := -1.0
var _wait := 12.0
var _flash := -1.0                # seconds since the flash in hand began, or -1
var _amb := 0.0                   # the shade's own strength, which the flash is added to
var _bolt: MeshInstance3D
var _bolt_mat: StandardMaterial3D
var _thunder: Array = []          # [seconds to go, how far 0..1]
var _warm := 20                   # frames the first bolt is still to be drawn unseen, and...
var _asked := false               # ...the sounds of the storm asked for

func setup(game) -> void:
	G = game
	_make_bolt()
	if G.siesta.skip_previews():
		_warm = 0
		_bolt.visible = false

## The bolt and its material, made with the town and drawn unseen for a few frames while it loads: made at the first
## flash, the graphics card had to work out how to draw it right then, and the game stopped for half a second.
func _make_bolt() -> void:
	_bolt_mat = StandardMaterial3D.new()
	_bolt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bolt_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bolt_mat.albedo_color = Color(0.93, 0.95, 1.0, 0.0)
	_bolt_mat.disable_fog = true
	_bolt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_bolt = MeshInstance3D.new()
	_bolt.material_override = _bolt_mat
	_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bolt.layers = 1 << 11                 # (as the clouds: the ink outline leaves it alone)
	_bolt.extra_cull_margin = 16384.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ribbon(st, [Vector2(0.0, 1.0), Vector2.ZERO], 0.1, Vector3.RIGHT)
	_bolt.mesh = st.commit()
	add_child(_bolt)

## (again once the 3D is on, at the end of the loading: game.gd _ensaya_lluvia. Those first frames were spent with it off)
func ensaya(cam: Camera3D) -> void:
	_bolt.global_position = cam.global_position - cam.global_basis.z * 20.0
	_bolt.visible = true
	_warm = 4

## how grey the sky is at an hour of a day whose shower goes from `a` to `b` (0, 0: none)
static func cloud_at(hour: float, a: float, b: float) -> float:
	if b <= a:
		return 0.0
	if hour < a:
		return smoothstep(a - BEFORE, a - 0.1, hour)
	return 1.0 if hour <= b else 1.0 - smoothstep(b, b + AFTER, hour)

## and how hard it falls: the middle of the shower
static func hard_at(hour: float, a: float, b: float) -> float:
	if b <= a or hour <= a or hour >= b:
		return 0.0
	var x := (hour - a) / (b - a)
	return smoothstep(0.25, 0.42, x) * (1.0 - smoothstep(0.62, 0.8, x))

func reset() -> void:
	cloud = 0.0
	hard = 0.0
	_clock = -1.0
	_thunder.clear()
	_end_flash()

func tick(dt: float, plan) -> void:
	var want := 1.0 if G.raining else 0.0
	var strong := 0.6 if G.raining else 0.0          # (asked for by hand: no beginning or end to go by)
	if plan is Array and plan.size() == 3:
		want = cloud_at(G.clock, float(plan[1]), float(plan[2]))
		strong = hard_at(G.clock, float(plan[1]), float(plan[2]))
	# the clock jumps when a game is loaded or you sleep: then the sky is already as it has to be
	var jump: float = absf(wrapf(G.clock - _clock, -12.0, 12.0))
	if _clock < 0.0 or jump > 0.25:
		cloud = want
	cloud = move_toward(cloud, want, maxf(dt / EASE, jump * 1.2 if _clock >= 0.0 else 0.0))      # (the hours may be flying: a pitillo, a game of chess)
	if cloud > 0.0 and not _asked:               # (read on another thread: minutes before the first drop)
		_asked = true
		Ambience.ask(["lluvia", "lluvia_fuerte", "lluvia_techo", "trueno_0", "trueno_1", "arroyo", "rodada"])      # (the last two, crecida.gd's)
	hard = strong * G.rain * smoothstep(0.8, 1.0, cloud)
	_clock = G.clock
	if hard > 0.5:
		_wait -= dt
		if _wait <= 0.0:
			_wait = randf_range(EVERY.x, EVERY.y)
			strike()
	for i in range(_thunder.size() - 1, -1, -1):
		_thunder[i][0] -= dt
		if _thunder[i][0] <= 0.0:
			_rumble(_thunder[i][1])
			_thunder.remove_at(i)

## a flash, its bolt if one is to be seen, and the thunder on its way
func strike(seen := randf() < 0.5) -> void:
	bolts += 1
	var far := randf()
	_thunder.append([lerpf(1.2, 4.5, far), far])
	_flash = 0.0
	if seen and not G.under_roof():
		_draw_bolt(far)

func _rumble(far: float) -> void:
	Ambience._shot("trueno_%d" % (randi() % 2), lerpf(-9.0, -18.0, far) - (9.0 if G.under_roof() else 0.0), randf_range(0.88, 1.06) * lerpf(1.0, 0.85, far))

## two soft beats, never more: the light goes up by half and dies away in under a second
static func beat(t: float) -> float:
	if t < 0.0 or t > 0.9:
		return 0.0
	var f := 0.6 * exp(-t * 13.0) * smoothstep(0.0, 0.03, t)
	return f if t < 0.24 else f + exp(-(t - 0.24) * 7.0) * smoothstep(0.24, 0.27, t)

func _process(dt: float) -> void:
	if _warm > 0:
		_warm -= 1
		if _warm == 0 and _flash < 0.0:
			_bolt.visible = false
	if _flash < 0.0:
		return
	_flash += dt
	if _flash > 0.9:
		_end_flash()
		return
	var f := beat(_flash) if not G.under_roof() else 0.0
	G.env.ambient_light_energy = _amb * (1.0 + 0.75 * f)
	G.env.background_energy_multiplier = 1.0 + 0.45 * f
	if _bolt.visible:
		_bolt_mat.albedo_color.a = clampf(f * 1.3, 0.0, 1.0)

func _end_flash() -> void:
	if _flash >= 0.0:
		G.env.background_energy_multiplier = 1.0
		if _amb > 0.0:
			G.env.ambient_light_energy = _amb
	_flash = -1.0
	_bolt.visible = false

## a crooked line of light from the clouds to behind the roofs, mostly where you are looking
func _draw_bolt(far: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var d := lerpf(650.0, 1150.0, far)
	var near := minf(1.0, cam.far * 0.9 / d)     # (a phone draws only the near town: the same on the screen, closer)
	var ahead := -cam.global_basis.z
	var turn := atan2(ahead.x, ahead.z) + randf_range(-0.6, 0.6)
	var dir := Vector3(sin(turn), 0.0, cos(turn))
	var side := Vector3(dir.z, 0.0, -dir.x)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trunk := _crooked(Vector2(0.0, 300.0), Vector2(randf_range(-60.0, 60.0), -30.0), 11, 17.0)
	_ribbon(st, trunk, 3.4, side)
	for k: int in [4, 7]:                       # two short branches
		var from: Vector2 = trunk[k]
		_ribbon(st, _crooked(from, from + Vector2(randf_range(30.0, 75.0) * (1.0 if randf() < 0.5 else -1.0), randf_range(-90.0, -55.0)), 5, 9.0), 1.6, side)
	_bolt.mesh = st.commit()
	_bolt.scale = Vector3.ONE * near
	_bolt.global_position = Vector3(cam.global_position.x, cam.global_position.y * (1.0 - near), cam.global_position.z) + dir * d * near
	_bolt_mat.albedo_color.a = 0.0
	_bolt.visible = true

static func _crooked(a: Vector2, b: Vector2, n: int, wide: float) -> Array:
	var out := []
	for i in range(n + 1):
		var t := i / float(n)
		out.append(a.lerp(b, t) + (Vector2(randf_range(-wide, wide), randf_range(-wide, wide) * 0.35) if i > 0 and i < n else Vector2.ZERO))
	return out

static func _ribbon(st: SurfaceTool, line: Array, width: float, side: Vector3) -> void:
	for i in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var w0 := width * (1.0 - 0.7 * i / float(line.size() - 1))
		var w1 := width * (1.0 - 0.7 * (i + 1) / float(line.size() - 1))
		var p := [Vector2(a.x - w0, a.y), Vector2(a.x + w0, a.y), Vector2(b.x + w1, b.y), Vector2(b.x - w1, b.y)]
		for k: int in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(side * p[k].x + Vector3(0.0, p[k].y, 0.0))

## over the hour's own light (game.gd _apply_sky, four times a second): returns the sky's two colours
func paint(colours: Array) -> Array:
	_amb = G.env.ambient_light_energy
	var shut: bool = G.under_roof()
	G.sun.shadow_opacity = 1.0 if shut else lerpf(1.0, 0.45, cloud)
	G.sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY if cloud > 0.6 and not shut else DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	if cloud <= 0.0 or shut:
		return colours
	var k := cloud * (0.93 + 0.07 * hard)
	var lum := lerpf(1.0, 0.13, G.sky_fx.night)
	var top: Color = (colours[0] as Color).lerp(Color(GREY_TOP.r * lum, GREY_TOP.g * lum, GREY_TOP.b * lum), 0.97 * k)
	var hor: Color = (colours[1] as Color).lerp(Color(GREY_HOR.r * lum, GREY_HOR.g * lum, GREY_HOR.b * lum), 0.9 * k)
	G.sky_mat.sky_top_color = top
	G.sky_mat.sky_horizon_color = hor
	G.sky_mat.ground_horizon_color = hor
	# a clouded sun: weaker and white, its shadows faint, the shade grey and even
	G.sun.light_energy *= lerpf(1.0, 0.42, k)
	G.sun.light_color = (G.sun.light_color as Color).lerp(Color(0.92, 0.95, 1.0), 0.75 * k)
	G.env.ambient_light_color = (G.env.ambient_light_color as Color).lerp(Color(0.86, 0.90, 0.95).lerp(top, 0.5 * G.sky_fx.night), 0.7 * k)
	G.env.ambient_light_energy *= lerpf(1.0, 1.12, k * (1.0 - G.sky_fx.night))
	G.env.fog_light_color = (G.env.fog_light_color as Color).lerp(hor, k)
	var luz = G.luz_fx
	if luz != null and luz.level > 0 and not G.indoors:      # (level 0 leaves the fog and the rays to the graphics options; in an open-air set
		# luz.gd does not put the fog back each time, and it would thicken without end)
		luz.bounce.light_energy *= 1.0 - 0.85 * k
		luz._ray_strength *= 1.0 - k
		G.env.fog_sun_scatter *= 1.0 - k
		if not luz.silent:
			G.env.fog_density *= 1.0 + 0.5 * k
	if G.sky_fx.near_on:
		G.sky_mat.ground_bottom_color = G.env.fog_light_color
		G.sky_mat.ground_horizon_color = G.env.fog_light_color
	_amb = G.env.ambient_light_energy
	return [top, hor]
