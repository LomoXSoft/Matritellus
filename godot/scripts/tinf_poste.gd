extends "res://scripts/obra.gd"
## The barber's pole of the barber's shop at house 15 of the Calle del Teniente Infante (house tin_15 of the map, north
## side, its west shop by the brick of house 13). The house itself stays the generic one of casas_calles.gd (the user,
## 3 December 2026, with a photo of the shop: «Esto es lo que hay en la 15 ahora. Bastante genérico, lo podemos dejar
## así. Pero me gustaría añadir el rotativo tricolor funcional a la pared de la barbería»).
## On the pier east of the shop, at the height of its board: a chrome plate on the wall, two arms, a chrome cap above
## and below, a glass sleeve, inside it a drum striped red, white, blue and white. While the barber's is open the
## stripes turn and the drum is lit; when it shuts it stops and goes dark.
## Mine: the hours (no source), the sizes (against the door in the photo).
##
## Frame: the front's own (x east along it from its west end, y up from the pavement, z out to the street).

const HOUSE := "tin_15"
const AT_X := 3.2                 # along the front from its west end: the pier east of the barber's shutter
const FOOT := 1.95                # its foot over the pavement...
const TALL := 0.72                # ...how tall, caps and all...
const OUT := 0.17                 # ...its axis off the wall
const CROMO := 0xc4c8cc
const SPEED := 0.45               # turns a second
const HOURS_P := [[0, 4, Vector2(9.5, 14.0)], [0, 4, Vector2(16.5, 20.5)], [5, 5, Vector2(9.5, 14.0)]]   # Mon-Fri, Saturday mornings

var fits := false
var spinning := true
var turn := 0.0                   # how far the stripes have turned (the self-test)
var axis := Vector2.ZERO          # where it hangs, on the map (the self-test)
var wall_out := Vector2.ZERO
var stripes: StandardMaterial3D

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	fits = o.distance_to(Vector2(-52.53, 93.43)) < 0.3 and u.x > 0.9
	if not fits:
		push_warning("tinf_poste.gd: the front of %s is not the expected one" % HOUSE)
		return
	var out := Vector2(-u.y, u.x)
	wall_out = out
	var p := o + u * AT_X
	axis = p + out * OUT
	level = MapData.height(p + out * 0.4)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(p.x, level, p.y))
	W.add_child(self)
	home()
	# the plate on the pier and its two arms
	box(-0.05, FOOT + 0.06, 0.0, 0.1, TALL - 0.12, 0.025, CROMO)
	for y: float in [FOOT + 0.1, FOOT + TALL - 0.14]:
		box(-0.015, y, 0.02, 0.03, 0.03, OUT - 0.06, CROMO)
	# the caps: a cup below, a crown with its dome above
	drum(Vector3(0, FOOT - 0.02, OUT), 0.04, 0.082, 0.1, CROMO, 16)
	drum(Vector3(0, FOOT + TALL - 0.12, OUT), 0.082, 0.082, 0.05, CROMO, 16)
	drum(Vector3(0, FOOT + TALL - 0.07, OUT), 0.082, 0.06, 0.02, CROMO, 16)
	ball(Vector3(0, FOOT + TALL - 0.05, OUT), 0.058, CROMO, 0.75, 16)
	pieces += 6
	_commit()
	# the striped drum and the glass round it
	var hh := TALL - 0.2
	var mid := Vector3(0, FOOT + 0.08 + hh / 2.0, OUT)
	var drum_m := CylinderMesh.new()
	drum_m.top_radius = 0.055
	drum_m.bottom_radius = 0.055
	drum_m.height = hh
	drum_m.radial_segments = 20
	drum_m.rings = 1
	stripes = StandardMaterial3D.new()
	var tex := ImageTexture.create_from_image(_franjas())
	stripes.albedo_texture = tex
	stripes.emission_enabled = true
	stripes.emission = Color.WHITE
	stripes.emission_texture = tex
	stripes.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	stripes.roughness = 0.4
	var di := MeshInstance3D.new()
	di.mesh = drum_m
	di.material_override = stripes
	di.position = mid
	di.name = "Franjas"
	add_child(di)
	var glass_m := CylinderMesh.new()
	glass_m.top_radius = 0.072
	glass_m.bottom_radius = 0.072
	glass_m.height = hh + 0.02
	glass_m.radial_segments = 20
	glass_m.rings = 1
	glass_m.cap_top = false
	glass_m.cap_bottom = false
	var gm := StandardMaterial3D.new()
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(0.85, 0.9, 0.95, 0.16)
	gm.roughness = 0.05
	gm.metallic_specular = 0.9
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gi := MeshInstance3D.new()
	gi.mesh = glass_m
	gi.material_override = gm
	gi.position = mid
	gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gi)
	pieces += 2
	set_open(true)

## the stripes: red, white, blue, white, wound twice round the drum
func _franjas() -> Image:
	var n := 128
	var im := Image.create_empty(n, n, false, Image.FORMAT_RGB8)
	var cols := [Color(0.82, 0.08, 0.1), Color(0.97, 0.97, 0.95), Color(0.1, 0.22, 0.72), Color(0.97, 0.97, 0.95)]
	for y in range(n):
		for x in range(n):
			var t := float(x) / n * 2.0 + float(y) / n * 2.5
			im.set_pixel(x, y, cols[int(floor(t * 4.0)) % 4])
	return im

func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h in HOURS_P:
		if day >= int(h[0]) and day <= int(h[1]) and hour >= (h[2] as Vector2).x and hour < (h[2] as Vector2).y:
			return true
	return false

func set_open(on: bool) -> void:
	spinning = on
	if stripes != null:
		stripes.emission_energy_multiplier = 0.7 if on else 0.0

## the stripes turn on by `dt` seconds
func spin(dt: float) -> void:
	turn = fposmod(turn + dt * SPEED, 1.0)
	stripes.uv1_offset = Vector3(turn, 0.0, 0.0)

func _process(delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o := open_at(int(game.weekday), float(game.clock))
		if o != spinning:
			set_open(o)
	if not spinning or stripes == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null and cam.global_position.distance_squared_to(global_position) > 3600.0:
		return                 # (nobody sees it turn from 60 m)
	spin(delta)
