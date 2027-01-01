extends CharacterBody3D

const CLEAR := 0.3             # how far off the ground a walker is carried over a slope (see walk)
## A cute round villager built from primitives, with a capsule collider. Used for the player and (via npc.gd) everyone else.
## p is the ground position (x, z); h the heading, forward = (sin h, cos h).
##
## look keys:
##   shirt, skin, shoes   colours
##   top         what they wear: 0 T-shirt · 1 shirt · 2 striped T-shirt · 3 checked shirt · 4 tracksuit · 5 dungarees
##               · 6 shirt and braces · 7 flowery housecoat · 8 vest · 9 black leather jacket over a top, patterned skirt
##   build       girth of the body (1 = normal)          scale   overall size
##   hair        colour, or null = bald
##   hair_style  0 short · 1 bun · 2 long · 3 cropped · 4 afro · 5 ponytail · 6 mohawk · 7 pigtails · 8 quiff · 9 bob
##               · 10 bald on top · 11 curls · 12 plait
##   face        0 shaved · 1 moustache · 2 beard · 3 goatee · 4 big moustache · 5 stubble · 6 long beard · 7 sideburns
##               · 8 moustache and goatee
##   brows       0 thin · 1 bushy · 2 unibrow · 3 none      eyes  0 normal · 1 big · 2 sleepy      eye_color
##   glasses     0 none · 1 thin · 2 thick · 3 tube goggles · 4 opaque · 5 sunglasses · 6 aviators
##   earrings    0 none · 1 studs · 2 hoops · 3 a single hoop · 4 long · 5 pearls · 6 silver hoops
##   head_shape  0 round · 1 long · 2 wide · 3 petite · 4 oversized (independent of physique)
##   ears        0 subtle · 1 round · 2 protruding · 3 long lobes
##   blush       0 original · 1 off · 2 peach · 3 rosy · 4 hatched
##   lashes      eyelashes: 0 none · 1 fine · 2 a doll's          hat_band  the ribbon round a straw hat (-1: red and gold)
##   pendant     0 none · 1 gold chain · 2 medal · 3 cross · 4 pearls · 5 fiesta neckerchief (colour: kerchief)
##   shoe_type   0 trainers · 1 boots · 2 alpargatas · 3 flip-flops (their colour is "shoes")
##   hat         "cap" | "beret" | "straw" | "bun" | "tricorn" | "tophat" | "horns" | "collar" | ""      hat_color, emblem
##   canas       grey hairs through the hair: 0 none · 1 streaks · 2 salt and pepper · 3 mostly grey (25 Nov 2026)
##   mark        0 none, 1 freckles, 2/3 beauty spot, 4 scar, 5 wart, 6 spots (Dani)
##   bags        0 none, 1 light, 2 dark circles
##   brow_color  the eyebrows' own colour (-1: the hair's)      nose  0 none · 1 a pink button · 2 a button
##   estampado   the print on a dress: 0 plain · 1 little flowers · 2 polka dots · 3 checks
##   toquilla    a crocheted shawl over the shoulders, its colour (-1: none)    mandil  a gingham apron, its colour (-1: none)
##   tatu_cara   a tattoo on the face: 0 none · 1 teardrop · 2 three dots · 3 star · 4 tribal · 5 cobweb · 6 cross · 7 heart
##               · 8 scratches        tatu_manos  on the hands: 0 none · 1 ink · 2 silver rings · 3 gold rings · 4 tribal and
##               rings · 5 knuckle dots · 6 ink and a ring (6 Dec 2026: _tatu_cara, _tatu_manos)
##   piercing    in the left eyebrow: 0 none · 1 silver hoop · 2 gold hoop · 3 silver bar · 4 gold bar (_piercing)

const Parts = preload("res://scripts/parts.gd")
const Brand = preload("res://scripts/brand.gd")
const Peinados := preload("res://scripts/peinados_plaza.gd")
const FigureLight := preload("res://scripts/sombras_vecinos.gd")

var p: Vector2:
	get:
		return Vector2(global_position.x, global_position.z)
	set(v):
		if Vector2(global_position.x, global_position.z).distance_squared_to(v) > 25.0:
			_sunk = 0.0            # (put somewhere else at once: what they were sunk to there is not this floor's; the user,
			_sunk_want = 0.0       #  7 Dec 2026, of the optician back from her walk: «Fátima si estaba hundida, como si sus
			_sunk_p = Vector2.INF  #  pies atravesasen el suelo». Worked out again here, or when they are next near enough)
		global_position = Vector3(v.x, MapData.foot(v), v.y)
var h := 0.0
var y := 0.0               # visual lift (being thrown through the air)
var vis: FigureLight       # scaled, lifted
var inner: Node3D          # bobbing / tumbling
var neck: Node3D           # the head and all that goes on it: it turns on its own, a little, to look at things
const NECK := 1.0          # whatever is put on at this height or above goes on the head
const NECK_TURN := 1.25    # how far the head turns either way (radians): about seventy degrees, never right round
var _shoe_grade := Vector2.ZERO
var _shoes_tilted := false
var _fl: Node3D
var _fr: Node3D
const HAND_SIZE := Vector3(0.12, 0.12, 0.12)
var _hl: MeshInstance3D
var _hr: MeshInstance3D
var _walk := 0.0
## Running (the user, 30 Nov 2026: "Carrera: montalas todas", the six ideas put to them): from a brisk walk up to a full
## run the figure leans forward (about 10 degrees), takes longer strides with the heel kicking up behind, pumps its arms
## close to the body from hip to chest against the feet, bounces with a moment in the air and a little squash as it
## lands, and turns its shoulders against its hips. Starting off it leans into the push, pulling up short from a run it
## leans back; on bare earth the player's feet kick up dust (game.gd _run_dust). All of it eased in and out.
const RUN_FROM := 5.6           # speed (m/s) where the run starts to show...
const RUN_FULL := 8.6           # ...and where it is all there (the player's run is 9)
const RUN_LEAN := 0.17          # radians forward at a full run (~10 degrees)
const SURGE_LEAN := 0.12        # extra forward on a start, back on a sudden stop
const PUSH_FOR := 0.35          # seconds of the push-off lean, off from standing into a run
const BRAKE_FOR := 0.5          # seconds of the lean back, pulled up short from a run
const RUN_TWIST := 0.13         # shoulders against hips
var run_k := 0.0                # how much of a run it is now, 0..1
var step_foot := 0              # this frame a foot came down at a run: -1 left, 1 right, 0 none
var _vel_s := 0.0               # the speed, smoothed (a start from standing is told by it)
var _push_t := 0.0
var _brake_t := 0.0
var _off := randf() * TAU
var _rate := randf_range(0.85, 1.2)     # (each one breathes at their own pace: in a scene they all went in and out together; the user, 5 Dec 2026)
var run_from := RUN_FROM        # where this figure's run starts to show, and is all there (npc.gd: lower, people run
var run_full := RUN_FULL        # at the speeds they really go; the user, 5 Dec 2026: "Los NPCs no tienen animación de correr")
var scene_idle := false         # held in a pose by a scene ("busy"), and still alive: breath, blinks, a shift of weight (idle_tick)
## the figure's own clock, in game time (dt), for the breath, and the rubbed back (the stars of a daze keep _star_t): the wall clock
## ran them a dozen times too fast in the trailer, recorded far slower than it plays (the user, 3 Dec 2026: «parecía
## que "botaban" o respiraban fuerte»)
var _clock := 0.0
var _star_t := 0.0
## Fading in and out far off instead of popping (the user, 3 Dec 2026: «Si voy conduciendo en una carretera larga y recta
## de repente aparecen 10/15 NPCs de la nada en frente mío»): game.gd hides a neighbour past its distance (185 m, 120
## with fewer people) and they came on whole at that line. Every piece is drawn no further than FADE_BAND short of
## it, fading out over FADE_BAND (Godot's visibility range, from the camera), so by the line they are already gone and
## coming nearer they grow in. 0: no cap (in a scene's picture, kept drawn as far as the scene's camera reaches).
## The pieces the graphics options draw only so far (Parts.thin: eyes 32 m, a head 60, a body 110... times the
## "Distancia de dibujo") fade too at their own distance, over an eighth of it, instead of popping on 4 m past it.
const FADE_BAND := 20.0
var fade_cap := -1.0
func fade_far(d: float) -> void:
	if fade_cap == d:
		return
	fade_cap = d
	Parts.retune(vis)                            # (back to the ranges the graphics options give the small pieces)
	for gi in vis.find_children("*", "GeometryInstance3D", true, false):
		var gm := gi as GeometryInstance3D
		var base: float = gm.visibility_range_end if gm.has_meta("far0") else 0.0      # (0: drawn from any distance)
		var end := base
		var band := maxf(4.0, base * 0.125)
		if d > 0.0 and (base == 0.0 or base > d - FADE_BAND):
			end = maxf(1.0, d - FADE_BAND)
			band = FADE_BAND
		gm.visibility_range_end = end
		gm.visibility_range_end_margin = band if end > 0.0 else 0.0
		gm.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if end > 0.0 else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
var size := 1.0
var guard := false         # fists up in front of the face (boxing)
var phone := false         # holding a phone to the ear
var hand_at = null         # Vector3: where the right hand is held up, whatever else (motin.gd: a weapon shown off), null as usual
var _carro: Node3D = null  # the shopping trolley an old neighbour pulls along (look "carro"), its axle on the ground
var _carro_k := 0.0        # 0 stood upright beside them .. 1 tipped back on its wheels, pulled along
const CARRO_TIP := 0.68    # how far it leans back when pulled (radians from upright)
const CARRO_LONG := 0.72   # from its axle to its handle
const YouthWear := preload("res://scripts/jovenes.gd")
var _handheld: Node3D
var _phone: Node3D
var punch := 0.0          # > 0 while throwing a punch (seconds left)
var look: Dictionary = {}  # what they were last made to look like
var _hop := 0.0            # > 0 while in the air of a little jump (seconds left)
const HOP := 0.6
var bat_t := 0.0           # > 0 while swinging the bat (seconds left): out it comes, round it goes, and away again
const BAT_SWING := 0.7
var _bat: Node3D
var _eyes_open: Node3D
var _eyes_closed: Node3D
var _blink_wait := -1.0        # seconds until next blink (< 0 -> uninitialized random phase)
var _blink_t := -1.0           # >= 0 while a blink is in progress
var _blink_dur := 0.17         # total duration of the current blink (varies slightly each time)
var _blink_double := false     # true when a natural quick double-blink is queued
var track_layers := false      # when true (audit_clip.gd), tags each child node with its semantic layer meta

func _tag_since(tag: String, i0: int, n0: int) -> void:
	if not track_layers:
		return
	for k in range(i0, inner.get_child_count()):
		if not inner.get_child(k).has_meta("layer"):
			inner.get_child(k).set_meta("layer", tag)
	for k in range(n0, neck.get_child_count()):
		if not neck.get_child(k).has_meta("layer"):
			neck.get_child(k).set_meta("layer", tag)

## Henry's bat, kept after the ham (the user, 14 November 2026): drawn over the right shoulder, swung across from
## right to left, and put away again
func swing_bat() -> void:
	if _bat == null or not is_instance_valid(_bat):
		_bat = Node3D.new()
		_bat.scale = Vector3.ONE / 0.12        # (the hand is a ball of 0.12: the bat keeps its own size)
		_bat.add_child(Parts.part("cyl", 0xc9a26b, Vector3(0, 0.4, 0), Vector3(0.05, 0.9, 0.05)))
		_bat.add_child(Parts.part("cyl", 0xb58a52, Vector3(0, 0.68, 0), Vector3(0.08, 0.36, 0.08)))
		_hr.add_child(_bat)
	_bat.visible = true
	bat_t = BAT_SWING

## where the hand is, and which way the bat points ([x tilt, turn]), through the swing (k 0..1)
## (the heads here are a metre across: the hand goes well out to the side and in front, or the bat is inside the head)
const _BAT_KEYS := [[0.0, Vector3(0.3, 0.7, 0.05), Vector2(0.2, 0.3)], [0.3, Vector3(0.75, 1.05, -0.35), Vector2(-0.5, 0.6)],
	[0.45, Vector3(0.8, 0.95, 0.4), Vector2(1.45, 2.2)], [0.6, Vector3(0.1, 0.9, 1.0), Vector2(1.5, -0.3)],
	[0.78, Vector3(-0.65, 0.95, 0.6), Vector2(1.5, -1.6)], [1.0, Vector3(0.2, 0.75, 0.3), Vector2(0.7, -0.9)]]
func bat_pose(k: float, bat: Node3D, reach := 1.0) -> void:
	for i in range(_BAT_KEYS.size() - 1):
		var a: Array = _BAT_KEYS[i]
		var b: Array = _BAT_KEYS[i + 1]
		if k <= float(b[0]):
			var t := smoothstep(float(a[0]), float(b[0]), k)
			_hr.position = (a[1] as Vector3).lerp(b[1], t)
			var r: Vector2 = (a[2] as Vector2).lerp(b[2], t)
			_hr.position.x *= reach
			bat.rotation = Vector3(r.x, r.y, 0.0)
			return

## A jump, on the spot or on the run. The body goes up with the figure, so a jump gets you up a step, a kerb or a raised
## pavement as high as it reaches (the user, 16 November 2026, stuck in the sunk bed by the bridge: "Se suponía que
## habíamos puesto el salto para poder saltar a aceras"). It is measured from the height it left (_hop_base), it
## comes down on whatever the feet are over (MapData.foot: the ground, a pavement, a deck), and never over a car.
var _hop_base := 0.0
var _drop := 0.0           # still in the air after a jump down off something (metres over the ground), and how fast it falls
var _drop_v := 0.0
func hop() -> bool:
	if _hop > 0.0:
		return false
	_hop = HOP
	hop_k = HOP_TAP
	_hop_base = global_position.y
	_drop = 0.0
	return true

## how high the feet are, in the jump, over the ground they are above now (0: on it)
func _hop_air() -> float:
	if _hop <= 0.0:
		return 0.0
	var up := sin((1.0 - _hop / HOP) * PI)
	return clampf(_hop_base + up * HOP_TOP * hop_k - global_position.y, 0.0, HOP_TOP + 2.0)      # (a stale jump, out of a car somewhere else, lifts no one)

## a car where the step would take you, at the height people walk (a jump does not carry you over one)
func _car_ahead(motion: Vector3) -> bool:
	var keep := collision_mask
	collision_mask = keep & 2
	var hit := collision_mask != 0 and test_move(global_transform, motion)
	collision_mask = keep
	return hit

## The jump goes higher the longer the key is held, while still on the way up (the user, 15 November 2026: a little
## higher than it was, and how high up to you). game.gd calls this every tick the key is down.
var hop_k := 0.5
const HOP_TAP := 0.55                # how much of the full height a tap gets
const HOP_TOP := 1.45                # metres, held all the way (it was 0.8 for any jump)
func hop_more(dt: float) -> void:
	if _hop > HOP * 0.5:                     # (only on the way up)
		hop_k = minf(1.0, hop_k + dt * 2.2)
var _hx := 0.46            # how far out the hands hang (further on a wider body)
var _girth := 1.0
const Silhouette := preload("res://scripts/silueta.gd")
var physique := ""

func setup(o: Dictionary) -> void:
	setup_body()
	set_look(o)

func setup_body() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.6
	cs.shape = cap
	cs.position.y = 0.82
	add_child(cs)
	floor_snap_length = 0.3
	vis = FigureLight.new()
	add_child(vis)

## For a neighbour (game.gd _make_npc): a ball round the head and whatever is on it, as wide as they are, so that it
## stops at a wall or a fence with the body (the capsule is narrower than a head with a hat: they put their heads into
## the fronts of the houses; the user, 3 Dec 2026). Measured from the figure as it is made, before it turns.
var head_r := 0.0
func head_ball() -> void:
	var inv := global_transform.affine_inverse()
	var box := AABB()
	var any := false
	var todo: Array = [neck]
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		if n is VisualInstance3D:
			var b: AABB = (inv * (n as VisualInstance3D).global_transform) * (n as VisualInstance3D).get_aabb()
			box = box.merge(b) if any else b
			any = true
		for c in n.get_children():
			todo.append(c)
	if not any:
		return
	var r: float = clampf(maxf(maxf(-box.position.x, box.end.x), maxf(-box.position.z, box.end.z)), 0.0, 0.6)
	if r <= 0.4:                      # (no wider than the body: the capsule does)
		return
	head_r = r
	var cs := CollisionShape3D.new()
	var ball := SphereShape3D.new()
	ball.radius = r
	cs.shape = ball
	cs.position.y = box.get_center().y
	add_child(cs)

## The same person as a figure only, sitting: for a seat in a car (car.gd). Nothing of what walks or is bumped into
## comes with it -- the figure is handed over on its own, and this node is then thrown away. Their legs are not
## shown (they are under the dashboard); they lean back into the seat, and the head stays upright, looking at the
## road; hands on the wheel if they are driving, in the lap if they are not.
const LEAN := 0.3               # how far back a sitter leans (radians)
## Off a car's seat the feet show, against the front of the body at the seat's edge and a little up, toes raised, as a
## small child sits (the user, 10 Dec 2026: «No se ven los pies cuando un personaje está sentado»; on the floor before
## the seat they looked cut off: «parecen amputados, no se podrían colocar pegados al cuerpo y un poco levantados? Como
## un niño pequeño?»). In a car they are hidden, as ever (they went through the floor of the smaller ones).
func sit(o: Dictionary, driving: bool) -> Node3D:
	var as_they_are: Dictionary = o
	if not o.has("shirt") or o.has("carro"):
		as_they_are = o.duplicate()
		as_they_are.erase("carro")                  # (no shopping trolley in a car's seat or at a table)
		if not o.has("shirt"):
			as_they_are["shirt"] = 0x3b5fa8
	vis = FigureLight.new()
	add_child(vis)
	set_look(as_they_are)
	_fl.visible = not driving
	_fr.visible = not driving
	if not driving:
		for f in [_fl, _fr]:
			f.position = Vector3(f.position.x * 0.85, 0.27, 0.54 if physique==Silhouette.TERNESCO else 0.4)
			f.rotation.x = -0.35
	# everything from the neck down leans back about the hips; everything above goes with the neck, and stays upright
	var torso := Node3D.new()
	torso.name = "torso"
	var head := Node3D.new()
	head.name = "head"
	for n in inner.get_children():
		if n == _fl or n == _fr or n == _hl or n == _hr or n == _phone or n == neck or not (n is Node3D):
			continue
		var high: bool = (n as Node3D).position.y >= 1.04
		inner.remove_child(n)
		(head if high else torso).add_child(n)
	inner.add_child(torso)
	inner.add_child(head)
	inner.remove_child(neck)                 # (what was already on the head goes with it)
	head.add_child(neck)
	var hip := Vector3(0, 0.3, 0)
	var back := Basis(Vector3.RIGHT, -LEAN)
	torso.transform = Transform3D(back, hip - back * hip)
	var neck := Vector3(0, 1.0, 0)
	head.position = torso.transform * neck - neck
	if driving:
		_hl.position = Vector3(-0.3, 0.74, 0.8)
		_hr.position = Vector3(0.3, 0.74, 0.8)
	else:
		var lap := 0.71 if physique==Silhouette.TERNESCO else 0.36
		_hl.position = Vector3(-0.2, 0.5, lap)
		_hr.position = Vector3(0.2, 0.5, lap)
	var todo: Array = [vis]
	while not todo.is_empty():          # (inside a car nobody's own shadow is missed, and there are many of these parts)
		var n: Node = todo.pop_back()
		if n is GeometryInstance3D:
			(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for c in n.get_children():
			todo.append(c)
	remove_child(vis)
	return vis

# ---------------- little helpers for building the model ----------------
static func _mix(a: int, b: int, t: float) -> int:
	var c := Parts.col(a).lerp(Parts.col(b), t)
	return (int(c.r * 255.0) << 16) | (int(c.g * 255.0) << 8) | int(c.b * 255.0)

func _add(kind: String, hex: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
	var m := Parts.part(kind, hex, pos, scl)
	(neck if pos.y >= NECK else inner).add_child(m)
	return m

## a small accessory: like _add, but it casts no shadow (there are a lot of these in a busy street)
func _acc(kind: String, hex: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
	var m := _add(kind, hex, pos, scl)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

## radius of the body at height y (it is a cone: wider at the bottom)
func _r(at_y: float) -> float:
	return (0.44 - (at_y - 0.245) * 0.18667) * _girth

## exact surface radius of the 12-gon body cone at height y and angle ang (0 = front)
func _r_at(at_y: float, ang: float) -> float:
	var sector := fposmod(ang, TAU / 12.0) - TAU / 24.0
	return _r(at_y) * (cos(TAU / 24.0) / cos(sector))

static var _band_meshes := {}
## a conical hoop hugging the body's slope (same 12-gon alignment as the body)
func _band(hex: int, at_y: float, tall: float, extra := 0.007) -> void:
	var y0 := at_y - tall / 2.0
	var y1 := at_y + tall / 2.0
	var key := "%d_%d_%d" % [int(round(y0 * 1000.0)), int(round(y1 * 1000.0)), int(round(extra * 1000.0))]
	if int(look.get("top", 0)) >= 31 or int(look.get("bottom", 0)) > 0:
		key = "new"+key
	if not _band_meshes.has(key):
		var c := CylinderMesh.new()
		c.top_radius = (0.44 - (y1 - 0.245) * 0.18667) + extra
		c.bottom_radius = (0.44 - (y0 - 0.245) * 0.18667) + extra
		c.height = tall
		c.radial_segments = 24 if key.begins_with("new") else 12
		c.rings = 1
		_band_meshes[key] = c
	var mi := MeshInstance3D.new()
	mi.mesh = _band_meshes[key]
	mi.material_override = Parts.mat(hex)
	mi.position = Vector3(0, at_y, 0)
	mi.scale = Vector3(_girth, 1.0, _girth)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inner.add_child(mi)

## surface slope angle of the body cone for the current build width (radians)
func _slope() -> float:
	return atan(0.18667 * _girth)

## a strip lying on the body's surface, running up it at angle `ang` round the body (0 = front)
func _strip(hex: int, ang: float, y0: float, y1: float, wide: float, lift := 0.012, depth := 0.02) -> void:
	var ym := (y0 + y1) / 2.0
	var r := _r(ym) + lift
	var m := _acc("box", hex, Vector3(sin(ang) * r, ym, cos(ang) * r), Vector3(wide, (y1 - y0) * 1.02, depth))
	m.rotation = Vector3(-_slope(), ang, 0)

func _dot(hex: int, ang: float, at_y: float, r: float, flat := 0.45, extra := 0.002) -> void:
	var rr := _r_at(at_y, ang) + extra
	var m := _acc("ball", hex, Vector3(sin(ang) * rr, at_y, cos(ang) * rr), Vector3(r, r, maxf(r * flat, 0.008)))
	m.rotation = Vector3(-_slope(), ang, 0)

## flat multi-petal tropical hibiscus + palm leaves hugging the 12-gon body cone (for the Hawaiian shirt)
func _hibiscus(ang: float, at_y: float, petal: int, leaf: int) -> void:
	var sl := -_slope()
	var rr := _r_at(at_y, ang)
	var d_ang := 0.095
	var d_y := 0.030
	for p: Vector2 in [Vector2(-1.0, 0.7), Vector2(1.0, 0.7), Vector2(-1.0, -0.7), Vector2(1.0, -0.7)]:
		var pa: float = ang + p.x * d_ang
		var py: float = at_y + p.y * d_y
		var pr := _r_at(py, pa) + 0.003
		var pm := _acc("ball", petal, Vector3(sin(pa) * pr, py, cos(pa) * pr), Vector3(0.030, 0.028, 0.008))
		pm.rotation = Vector3(sl, pa, 0)
	for side: float in [-1.0, 1.0]:
		var la: float = ang + side * 0.165
		var ly: float = at_y - 0.015 * side
		var lr := _r_at(ly, la) + 0.001
		var lm := _acc("ball", leaf, Vector3(sin(la) * lr, ly, cos(la) * lr), Vector3(0.034, 0.018, 0.007))
		lm.rotation = Vector3(sl, la, side * 0.45)
	var cm := _acc("ball", 0xf2c230, Vector3(sin(ang) * (rr + 0.006), at_y, cos(ang) * (rr + 0.006)), Vector3(0.017, 0.017, 0.008))
	cm.rotation = Vector3(sl, ang, 0)

## (re)builds the visible character; safe to call again when the look changes (character creation)
## A neighbour's figure (game.gd _make_npc sets it before setup): the pieces that never move against the part they are
## on -- the body and the clothes, the head and what is on it, each foot, the eyes open and the eyes shut -- merged into
## a mesh or two each (Parts.merge_under). The optimisation pass of 3 Dec 2026 (the user: «Sigue con los vecinos»):
## ~50 pieces each, all moved every tick. Not yours (the creator and the fitting room change one piece at a time).
var merge_ok := false
static var _share_npc := not OS.get_cmdline_user_args().has("--vecinos-mallas-unicas")
static var _shared_meshes := {}
static var _eye_templates := {}
const MAX_SHARED_MESHES := 384

func _merge_pieces(eye_key: Array, ready_eye: ArrayMesh, piece := -1) -> void:
	var stop: Array = [neck, _fl, _fr, _hl, _hr, _phone, _bat, _carro, _eyes_open, _eyes_closed, _stars]
	var holders := [inner, neck, _fl, _fr, _eyes_open, _eyes_closed]
	for h in (holders if piece < 0 else [holders[piece]]):
		if h == null:
			continue
		if h == _eyes_open and not eye_key.is_empty():
			_merge_eyes(eye_key, ready_eye, stop)
		elif _share_npc and (h == _fl or h == _fr or h == _eyes_open):
			_merge_repeat(h, stop)
		else:
			Parts.merge_under(h, stop, true)       # (packed: parts.gd merge_under)

## Most open eyes are a dozen pieces all in Parts.thin's smallest tier.
## Keep their largest unscaled dimension to check the tier at another size.
## A hit needs only a fresh instance, attached after thin like the usual merge.
func _merge_eyes(key: Array, ready: ArrayMesh, stop: Array) -> void:
	if ready != null:
		var mi := MeshInstance3D.new()
		mi.name = "merged"
		mi.mesh = ready
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Parts._range(mi, 32.0)
		_eyes_open.add_child(mi)
		return
	var longest := 0.0
	for mi: MeshInstance3D in _eyes_open.get_children():
		var box := mi.mesh.get_aabb().size * mi.scale.abs()
		longest = maxf(longest, maxf(box.x, maxf(box.y, box.z)))
	_merge_repeat(_eyes_open, stop)
	if _eyes_open.get_child_count() != 1:
		return
	var eye := _eyes_open.get_child(0) as MeshInstance3D
	if eye != null and eye.name == "merged" and eye.get_meta("far0", 0.0) == 32.0:
		if _eye_templates.size() >= 128:
			_eye_templates.clear()
		_eye_templates[key] = [weakref(eye.mesh), longest]

## Identical open eyes or shoes may share their final mesh, never their nodes.
## Use the actual pieces after thin: the same shoe at another scale can have
## a different range and the right foot is mirrored. Keys use object IDs and
## values use weak references so the cache cannot keep a town's meshes alive.
func _merge_repeat(holder: Node3D, stop: Array) -> void:
	var children := holder.get_children()
	var key := [Parts.merge_colours, Parts.pack_ok]
	for c in children:
		if not (c is MeshInstance3D) or c.get_child_count() != 0 or stop.has(c) or not c.visible or not Parts._flat_ok(c):
			Parts.merge_under(holder, stop, true)
			return
		var mi := c as MeshInstance3D
		key.append([mi.mesh.get_instance_id(), mi.transform, mi.cast_shadow, mi.visibility_range_end,
			mi.visibility_range_end_margin, mi.visibility_range_fade_mode, mi.get_meta("far0", 0.0)])
		for i in mi.mesh.get_surface_count():
			var mat := Parts._flat_mat(mi, i)
			key.append(mat.get_instance_id() if mat != null else 0)
	if _shared_meshes.has(key):
		var row: Array = _shared_meshes[key]
		var mesh: ArrayMesh = row[0].get_ref()
		if mesh != null:
			var mi := MeshInstance3D.new()
			mi.name = "merged"
			mi.mesh = mesh
			mi.cast_shadow = row[1]
			mi.visibility_range_end = row[2]
			mi.visibility_range_end_margin = row[3]
			mi.visibility_range_fade_mode = row[4]
			if row[5] > 0.0:
				mi.set_meta("far0", row[5])
			holder.add_child(mi)
			for child in children:
				child.free()
			return
	# Only reuse a single, fully merged output. Leave other cases to Parts.
	if Parts.merge_under(holder, stop, true) == 0 or holder.get_child_count() != 1:
		return
	var merged := holder.get_child(0) as MeshInstance3D
	if _shared_meshes.size() >= MAX_SHARED_MESHES:
		_shared_meshes.clear()
	_shared_meshes[key] = [weakref(merged.mesh), merged.cast_shadow, merged.visibility_range_end,
		merged.visibility_range_end_margin, merged.visibility_range_fade_mode, merged.get_meta("far0", 0.0)]

func set_look(o: Dictionary) -> void:
	o = _look_clothes(o)
	var eyes := _look_features(o)
	_look_feet(o)
	_look_hair(o)
	_look_acc(o)
	if o.get("futura_viuda",false):
		preload("res://scripts/pintas_viuda.gd").dress(self,o.get("hat","")=="visera")
	_handheld = YouthWear.dress(self,o) if o.has("youth_style") else null
	Parts.thin(vis)
	if merge_ok and not track_layers:
		_merge_pieces(eyes[0], eyes[1])
	_look_mask(o)

func _look_clothes(o: Dictionary) -> Dictionary:
	look = o
	if o.get("top")==Jersey.INCOGNITO:
		# Rendering only. Taking off the coat restores the player's own face.
		o = o.duplicate()
		o.merge({"glasses":5,"glasses_color":0x201e1c,"face":4,"barba3":0,"shirt":Jersey.COAT,"bottom":0},true)
	var careta := String(o.get("careta", ""))        # (a mask of Camuñas's Pecados, from their stall: careta.gd)
	if careta != "":                             # (over the face: no glasses nor beard under it, and no hat over it -- its band and its horns came through the brim)
		o = o.duplicate()
		o["glasses"] = 0
		o["face"] = 0
		o["barba3"] = 0
		o["hat"] = ""
	if inner != null:
		inner.free()
	size = float(o.get("scale", 1.0))
	vis.scale = Vector3.ONE * size
	inner = Node3D.new()
	vis.add_child(inner)
	neck = Node3D.new()
	inner.add_child(neck)
	var skin: int = o.get("skin", 0xf6c9a0)
	physique = Silhouette.profile(o)
	_girth = float(o.get("build", 1.0)) if physique=="" else 1.0
	var top_id: int = int(o.get("top", 0))
	_hx = _r(0.68) + 0.096 + _top_pad(top_id) * _girth * 0.62
	var body_hex: int = o["shirt"]
	if top_id == 2:                                                  # suit and tie: crisp white shirt (soft ice-blue under a white jacket)
		var sc0 := Parts.col(body_hex)
		body_hex = 0xdbe6f2 if sc0.r * 0.3 + sc0.g * 0.59 + sc0.b * 0.11 > 0.85 else 0xf4f1e8
	elif top_id == 22:                                               # dress: bare shoulders / neckline above the bodice
		body_hex = skin
	elif top_id == REBECA_VESTIDO:                                   # a cardigan open over a dress: the dress shows down the front
		body_hex = _dress_hex(o)
	elif top_id == 24:                                               # lab/work coat: Colour 2 undershirt, or scrub-blue / white contrast
		var s2_b: int = int(o.get("shirt2", -1))
		if s2_b >= 0:
			body_hex = s2_b
		else:
			var sc_b := Parts.col(body_hex)
			body_hex = 0x3b78a8 if sc_b.r * 0.3 + sc_b.g * 0.59 + sc_b.b * 0.11 > 0.72 else 0xf4f1e8
	elif top_id == AMERICANA:                                        # Sunday jacket: a white shirt under it
		body_hex = 0xf4f1e8
	elif top_id == ABRIGO:                                           # cloth coat: a blouse at its neck, light or dark against it
		var sc_a := Parts.col(body_hex)
		body_hex = 0x3a3d48 if sc_a.r * 0.3 + sc_a.g * 0.59 + sc_a.b * 0.11 > 0.72 else 0xf4f1e8
	elif top_id == FIRST_ROPA + 4 or top_id == FIRST_ROPA + 5:       # open-front waistcoat and cardigan show a contrasting undershirt
		var sc := Parts.col(body_hex)
		body_hex = 0x2a2d36 if sc.r * 0.3 + sc.g * 0.59 + sc.b * 0.11 > 0.72 else 0xf4f1e8
	var _ti := inner.get_child_count(); var _tn := neck.get_child_count()
	_add("body", body_hex, Vector3(0, 0.62, 0), Vector3(_girth, 1.0, _girth))
	_tag_since("body", _ti, _tn)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	var skull := _add("head", skin, Vector3(0, 1.38, 0), Vector3.ONE)
	if physique==Silhouette.TERNESCO:
		skull.mesh = Silhouette.cheeks(skull.mesh,0.0)
	_tag_since("head", _ti, _tn)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	_clothes(top_id, o["shirt"], skin)
	Confeccion.bottom(self, int(o.get("bottom", 0)), top_id, _ti)
	if o.get("folding_rule",false):
		preload("res://scripts/palmos.gd").ruler(self)
	_tag_since("top", _ti, _tn)
	_layers(top_id)                              # (a toquilla and a mandil, over any top: 25 Nov 2026)
	if physique!="":
		Silhouette.fit_since(self,1) # The neck is the first child.
		var ease := _top_pad(top_id)
		if physique==Silhouette.TERNESCO and top_id in [22,29,34,44,61,63,65,68,74,84,86,87,88]:
			ease += 0.033 # room for the waist sash
		if int(o.get("toquilla",-1))>=0:
			ease += 0.079
		if int(o.get("mandil",-1))>=0 or int(o.get("pendant",0))==8:
			ease += 0.028
		_hx = Silhouette.hand_x(physique,ease)
		if physique==Silhouette.MAZAO:
			var sleeve: int = skin if top_id in [8,Jersey.TOP,22,49,51,89] else Confeccion.fabric_colour(top_id,o["shirt"])
			for side in [-1,1]:
				var shoulder := _add("ball",sleeve,Vector3(side*0.531,0.835,0),Vector3(0.164,0.151,0.199))
				shoulder.rotation.z = -side*0.35
	return o

func _look_features(o: Dictionary) -> Array:
	var skin: int = o.get("skin", 0xf6c9a0)
	var hair = o.get("hair", 0x4a3424)
	var hair_c: int = hair if hair != null else 0x4a3424
	var _ti: int
	var _tn: int
	# eyes, cheeks, brows
	var eye_c: int = o.get("eye_color", 0x5a3a22)
	var eyes: int = o.get("eyes", 0)
	var lashes: int = o.get("lashes", 0)
	var eye_key := []
	var ready_eye: ArrayMesh
	# Smiling eyes never blink. Tired eyes put shadows on the cheeks too.
	if merge_ok and not track_layers and _share_npc and Parts._reuse_npc and eyes != 5 and eyes != 6:
		eye_key = [eyes, eye_c, lashes, Parts.merge_colours, Parts.pack_ok]
		var template = _eye_templates.get(eye_key)
		if template != null and template[1] * absf(size) < 0.29999:   # leave borderline sizes to Parts.thin
			ready_eye = template[0].get_ref()
	var eh := _eyes(eyes, eye_c, lashes, skin, ready_eye != null)
	Rasgos.ears(self,int(o.get("ears",0)),skin)
	Rasgos.cheeks(self,o,skin)
	if o.get("careta","")=="":
		Rasgos.skin_detail(self,o,skin,eh)
	_nose(int(o.get("nose", 0)), skin)
	var brows: int = o.get("brows", 3)
	var brow_c: int = int(o.get("brow_color", -1))
	_brows(brows, brow_c if brow_c >= 0 else hair_c, eh)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	_beard(int(o.get("face", 0)), hair_c, skin)
	if int(o.get("face", 0)) != 5:
		_tag_since("beard", _ti, _tn)
	if int(o.get("barba3", 0)) == 1 and int(o.get("face", 0)) != 5:      # (three days' beard: an option of its own, with any beard or none)
		_barba3(hair_c)
	_tatu_cara(int(o.get("tatu_cara", 0)))
	_piercing(int(o.get("piercing", 0)))
	return [eye_key, ready_eye]

func _look_feet(o: Dictionary) -> void:
	var skin: int = o.get("skin", 0xf6c9a0)
	var shoes: int = o.get("shoes", 0x4a3424)
	var ankle: int = o.get("socks", skin)            # (socks under sandals or slides: the foot shows in their colour)
	var shod: int = int(o.get("shoe_type", FIRST_CALZADO))     # (neighbours who say nothing of it: the new trainers, as the user asked on 16 Nov 2026)
	var fx: float = 0.17 * lerpf(1.0, _girth, 0.55)
	if physique!="":
		fx = 0.229 if physique==Silhouette.TERNESCO else 0.186
	_fl = _foot(-fx, shoes, shod, ankle)
	_fr = _foot(fx, shoes, shod, ankle)
	_hl = Parts.part("ball", skin, Vector3(-_hx, 0.68, 0), HAND_SIZE)
	_hl.name = "hand_l"
	_hr = Parts.part("ball", skin, Vector3(_hx, 0.68, 0), HAND_SIZE)
	_hr.name = "hand_r"
	if physique!="":
		for hand in [_hl,_hr]:
			hand.scale = Silhouette.hand_size(physique)
		for foot in [_fl,_fr]:
			foot.scale.x = 1.16 if physique==Silhouette.TERNESCO else 1.065
	for n in [_fl, _fr, _hl, _hr]:
		inner.add_child(n)
	_tatu_manos(int(o.get("tatu_manos", 0)))
	if o.get("vicky", false):
		preload("res://scripts/virginia.gd").accessories(self)
	elif int(o.get("pendant",0))==20:
		preload("res://scripts/virginia.gd").handbag(self)
	_phone = Parts.part("box", 0x1b1b1f, Vector3(0.54, 1.4, 0.1), Vector3(0.05, 0.24, 0.13))
	_phone.visible = false
	inner.add_child(_phone)

func _look_hair(o: Dictionary) -> void:
	var skin: int = o.get("skin", 0xf6c9a0)
	var hair = o.get("hair", 0x4a3424)
	var hat: String = o.get("hat", "")
	if hair != null:
		var style_id: int = int(o.get("hair_style", 0))
		var n0 := neck.get_child_count()
		var i0 := inner.get_child_count()
		var open_top := hat in ["visera","cinta"]
		var tufts := style_id in [6,CUATRO_PELOS]
		if o.get("youth_crop",false) and hat=="":
			YouthWear.crop(self,hair)
		else:
			_hair(style_id, hair, skin, 0 if open_top and tufts else hat_cut(hat))
		# Keep the sides tucked under the band, with hair above the opening.
		if open_top and style_id<46 and not tufts and style_id not in [3,10,CALVO,RASURADO,CORTITO]:
			_add("dome",hair,Vector3(0,1.732,0),Vector3(0.407,0.192,0.407))
		_tag_since("hair", i0, n0)
		var canas_lvl: int = int(o.get("canas", 0))
		var has_fade: bool = style_id == 8 or (PELOS_CORTOS.has(style_id) and bool((PELOS_CORTOS[style_id] as Array)[1]))
		if canas_lvl > 0 and not (canas_lvl == 4 and has_fade):
			_canas(int(hair), canas_lvl, neck.get_children().slice(n0) + inner.get_children().slice(i0))

static var _panama_crown: CylinderMesh

func _look_acc(o: Dictionary) -> void:
	var hair = o.get("hair", 0x4a3424)
	var hair_c: int = hair if hair != null else 0x4a3424
	var hat: String = o.get("hat", "")
	var hatc: int = o.get("hat_color", 0xd9643a)
	var _ti := inner.get_child_count(); var _tn := neck.get_child_count()
	match hat:
		"beret":
			var brt_c: int = hatc if bool(o.get("harina", false)) else 0x26262b      # (harina: all of him white with flour, the Juani's Tío Gerardo)
			var brt := _add("ball", brt_c, Vector3(0.04, 1.79, -0.01), Vector3(0.50, 0.145, 0.50))
			brt.rotation.z = -0.10
			_add("ball", brt_c, Vector3(0.055, 1.935, -0.01), Vector3.ONE * 0.048)
		"bun":
			_add("ball", hair_c, Vector3(0, 1.93, -0.12), Vector3.ONE * 0.2)
		"tricorn":
			_add("cyl", 0x1b1b1f, Vector3(0, 1.86, 0), Vector3(0.42, 0.22, 0.42))
			_add("box", 0x1b1b1f, Vector3(0, 1.9, -0.36), Vector3(0.9, 0.34, 0.08))
		"tophat":
			_add("cyl", 0x1b1b1f, Vector3(0, 1.84, 0), Vector3(0.56, 0.05, 0.56))
			_add("cyl", 0x1b1b1f, Vector3(0, 2.08, 0), Vector3(0.34, 0.5, 0.34))
		"cap":
			if hatc < 0:                         # red, with the gold on its peak and button
				hatc = 0xc0392b
			# a dome with a flat rim: it sits ON the head with a clean edge instead of blending into it
			_add("dome", hatc, Vector3(0, 1.6, -0.02), Vector3(0.535, 0.42, 0.545))
			_add("cyl", hatc, Vector3(0, 1.6, -0.02), Vector3(0.537, 0.035, 0.547))
			_add("box", hatc, Vector3(0, 1.6, 0.56), Vector3(0.5, 0.04, 0.36))
			_add("ball", hatc, Vector3(0, 2.02, -0.02), Vector3.ONE * 0.045)
			if int(o.get("hat_color", 0)) < 0:
				_add("box", 0xf2c230, Vector3(0, 1.625, 0.56), Vector3(0.5, 0.012, 0.36))
				_add("ball", 0xf2c230, Vector3(0, 2.03, -0.02), Vector3.ONE * 0.05)
			if o.has("emblem"):       # the mark of Ahorros Rurales on the front panel: the bank gives these caps away
				var mk := Brand.mark(0.3, o["emblem"])
				mk.position = Vector3(0, 1.8, 0.482)
				mk.rotation.x = -0.5
				neck.add_child(mk)
		"chef":                                      # classic pleated Animal Crossing chef toque (crisp dark outline rim + band + puffy cloud crown)
			_add("cyl", 0x38363a, Vector3(0, 1.70, 0), Vector3(0.432, 0.026, 0.432))
			_add("cyl", 0xf8f8f6, Vector3(0, 1.825, 0), Vector3(0.415, 0.23, 0.415))
			_add("ball", 0xf8f8f6, Vector3(0, 2.03, 0), Vector3(0.43, 0.21, 0.43))
			for k in range(6):
				var a := k * TAU / 6.0
				_add("ball", 0xf8f8f6, Vector3(sin(a) * 0.20, 2.01, cos(a) * 0.20), Vector3(0.27, 0.18, 0.27))
		"panama":
			var straw := 0xf0cd83
			var ribbon: int = o.get("hat_band",0x785034)
			_add("cyl",straw,Vector3(0,1.688,0),Vector3(0.656,0.026,0.64))
			_add("ring_thin",straw,Vector3(0,1.689,0),Vector3(0.669,0.23,0.652))
			if _panama_crown == null:
				_panama_crown = CylinderMesh.new()
				_panama_crown.radial_segments = 24
				_panama_crown.rings = 1
				_panama_crown.bottom_radius = 0.455
				_panama_crown.top_radius = 0.383
				_panama_crown.height = 0.314
			_add("cyl",straw,Vector3(0,1.849,0),Vector3.ONE).mesh = _panama_crown
			_add("cyl",ribbon if ribbon>=0 else 0xc0392b,Vector3(0,1.745,0),Vector3(0.467,0.055,0.467))
			if ribbon<0:
				_add("cyl",0xf2c230,Vector3(0,1.745,0),Vector3(0.478,0.028,0.478))
		"straw":                                     # (down onto the head where it is as wide as the crown: it used to sit up on top, 16 Nov 2026)
			_add("cyl", 0xe6c56a, Vector3(0, 1.69, 0), Vector3(0.78, 0.04, 0.78))
			_add("cyl", 0xe6c56a, Vector3(0, 1.79, 0), Vector3(0.4, 0.22, 0.4))
			var band: int = o.get("hat_band", 0x26262b)          # the ribbon round the crown takes the colour chosen
			if band < 0:                                         # ...or the red, gold and red of the flag
				_add("cyl", 0xc0392b, Vector3(0, 1.745, 0), Vector3(0.412, 0.07, 0.412))
				_add("cyl", 0xf2c230, Vector3(0, 1.745, 0), Vector3(0.416, 0.034, 0.416))
			else:
				_add("cyl", band, Vector3(0, 1.745, 0), Vector3(0.412, 0.065, 0.412))
		"invierno", "duende":
			var cloth := 0xc52b37 if hat=="invierno" else 0x137152
			var edge := 0xfff1d7 if hat=="invierno" else 0xc42e30
			_add("cone",cloth,Vector3(0,1.997,0),Vector3(0.502,0.486,0.502))
			_add("cyl",edge,Vector3(0,1.745,0),Vector3(0.525,0.17,0.525))
			_add("ball",0xfff1d7 if hat=="invierno" else 0xffc537,Vector3(0,2.23,0),Vector3.ONE*0.097)
		"lana", "visera", "cinta", "pescador", "copa":
			Confeccion.hat(self, hat, hatc if hatc >= 0 else 0xc0392b)
		"panoleta", "panoleta_lunares", "panoleta_encaje", "mantilla_encaje":
			Peinados.scarf(self,hat,hatc if hatc>=0 else 0xc0392b)
		"mantilla":
			_wear("gorro_mantilla", 0x1b1b1f, true)
		"horns":
			for sx in [-1.0, 1.0]:
				_add("cone", 0x8a7a66, Vector3(sx * 0.25, 1.98, 0), Vector3(0.09, 0.4, 0.09))
			_add("ball", 0xffffff, Vector3(0, 1.12, 0.42), Vector3(0.1, 0.2, 0.08))
		"collar":
			_add("box", 0xffffff, Vector3(0, 0.98, 0.3), Vector3(0.16, 0.08, 0.06))
		_:
			if SOMBREROS.has(hat):                   # (from free models: in the colour chosen; red for the red-and-gold)
				var piece := _wear(SOMBREROS[hat], hatc if hatc >= 0 else 0xc0392b, true)
				if piece != null and hat == "diadema" and int(o.get("brows",0)) == 9:
					# Tilt the front above the raised eyebrow about the head centre.
					var pivot := Vector3.UP * 1.38
					piece.rotation.x = -0.145
					piece.position = pivot - piece.basis * pivot
	_tag_since("hat", _ti, _tn)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	_glasses(int(o.get("glasses", 0)), int(o.get("glasses_color", -1)))
	_tag_since("glasses", _ti, _tn)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	_earrings(int(o.get("earrings", 0)), int(o.get("hoop_color", -1)))
	var lobe: float = Rasgos.LOBE[clampi(int(o.get("ears",0)),0,Rasgos.LOBE.size()-1)]
	if physique==Silhouette.TERNESCO or lobe>0.0:
		# Move the whole earring, including its clasp, to the wider temple.
		for i in range(_tn,neck.get_child_count()):
			var jewel := neck.get_child(i) as Node3D
			var extra := lobe
			if physique==Silhouette.TERNESCO: extra += 0.014 if int(o.get("earrings",0))>=10 else 0.024
			jewel.position.x += signf(jewel.position.x)*extra
			if lobe>0: jewel.position.z += 0.047
	_tag_since("earrings", _ti, _tn)
	_ti = inner.get_child_count(); _tn = neck.get_child_count()
	var neckwear_start := _ti
	_pendant(int(o.get("pendant", 0)), int(o.get("kerchief", 0xd23b3b)))
	_tag_since("pendant", _ti, _tn)
	if int(o.get("panuelo", 0)) == 1:
		_ti = inner.get_child_count(); _tn = neck.get_child_count()
		_panuelo(int(o.get("pena", 0)), int(o.get("kerchief", 0xd23b3b)))
		_tag_since("panuelo", _ti, _tn)
	if physique!="":
		Silhouette.fit_since(self,neckwear_start)
	if String(o.get("mote_se_ve", "")) != "":
		_mote_se_ve(String(o["mote_se_ve"]))
	if bool(o.get("smoke", false)):
		_cigarette()
	_carro = null
	if bool(o.get("carro", false)):
		_carrito(int(o.get("carro_color", 0xb8202a)), String(o.get("carro_dibujo", "")))

func carpeta(show_papers: bool) -> void:
	var folder = _hr.get_node_or_null("Carpeta")
	if folder != null:
		folder.visible = show_papers

func _look_mask(o: Dictionary) -> void:
	var careta := String(o.get("careta", ""))
	if careta != "":                             # (load, not preload: the festival's costumes know of this script, and few figures wear one)
		load("res://scripts/camunas_fiesta_trajes.gd").careta_on(self, careta)
	# Both incremental and immediate models reach this point after merging.
	# Scale the complete head including the frames, jewellery, hair and hat.
	# The neck stays free to turn and the eyelids keep their own animation.
	_blink_height = 1.0
	if int(o.get("head_shape",0))!=0:
		var fit := Rasgos.head_fit(o)
		_blink_height = fit.basis.y.y
		for child in neck.get_children():
			if child is Node3D and child.name!="cigarette":
				child.transform = fit*child.transform
	# Keep the independent studio lights in portrait and clothes previews.
	if not is_inside_tree() or get_viewport() == get_tree().root:
		FigureLight.dress(inner)
		vis.dressed()

## What a neighbour's nickname shows (motes.gd; the user, 12 Dec 2026: «quizás podríamos añadir muletas o parches para
## una coja y un tuerto y cosas así»): a crutch under the right arm, a black patch over the right eye with its strap, a
## bandaged right hand. In colours the town already has (no new materials: guion/plan_optimizacion.md).
func _mote_se_ve(se: String) -> void:
	match se:
		"parche":
			_acc("ball", 0x1b1b1f, Vector3(-0.17, 1.41, 0.475), Vector3(0.15, 0.13, 0.05))
			var strap := _acc("cyl", 0x1b1b1f, Vector3(0, 1.45, 0), Vector3(0.53, 0.016, 0.53))
			strap.rotation.z = 0.32
		"muleta":
			var x: float = -(_hx + 0.07)
			_acc("cyl", 0xb9bec4, Vector3(x, 0.47, 0.04), Vector3(0.04, 0.9, 0.04))
			_acc("box", 0x1b1b1f, Vector3(x, 0.93, 0.04), Vector3(0.07, 0.05, 0.16))
			_acc("box", 0x1b1b1f, Vector3(x, 0.66, 0.04), Vector3(0.05, 0.035, 0.11))
			_acc("ball", 0x1b1b1f, Vector3(x, 0.03, 0.04), Vector3.ONE * 0.06)
		"vendaje":
			var b := Parts.part("ball", 0xf4f1e8, Vector3.ZERO, Vector3.ONE * 1.18)
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_hl.add_child(b)

## The Manchegan shopping trolley (the user, 25 Nov 2026: "quiero que lleven un carro de compra manchego los NPCs
## ancianos", with a photo): a tartan bag on a metal frame, a black flap over its top, two wheels, the handle in the right
## hand. Pulled along behind on its wheels; stood upright beside them when they stop. Built with its axle at the origin.
static var _tartan := {}
func _carrito(base: int, dibujo := "") -> void:
	var c := Node3D.new()
	c.name = "carro"
	inner.add_child(c)
	_carro = c
	_carro_k = 0.0
	var tkey := "%x_%s" % [base, dibujo]
	if not _tartan.has(tkey):
		var img := Image.create(16, 16, false, Image.FORMAT_RGB8)
		var b := Parts.col(base)
		var dark := Color(0.08, 0.08, 0.16)
		var cream := Color(0.95, 0.9, 0.72)
		for py in range(16):
			for px in range(16):
				var col := b
				if dibujo == "liso":                 # plain, a seam along its edge
					if px == 0 or py == 0:
						col = b.darkened(0.25)
				elif dibujo == "flores":             # little flowers on it: a pale bloom with a dot, in a staggered grid
					var fx: int = (px + (8 if (py / 8) % 2 == 1 else 0)) % 8
					var fy: int = py % 8
					var dd: int = absi(fx - 3) + absi(fy - 3)
					if dd == 0:
						col = Color(0.98, 0.82, 0.25)
					elif dd == 1:
						col = cream
					elif dd == 2 and (fx == 3 or fy == 3):
						col = b.lerp(cream, 0.5)
				else:                                # tartan
					var bx: bool = px < 3
					var by: bool = py < 3
					if bx and by:
						col = dark.lerp(b, 0.15)
					elif bx or by:
						col = b.lerp(dark, 0.62)
					if px == 9 or py == 9:
						col = col.lerp(cream, 0.7)
					elif px == 6 or py == 6 or px == 12 or py == 12:
						col = col.lerp(dark, 0.35)
				img.set_pixel(px, py, col)
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 2.2
		m.roughness = 0.9
		_tartan[tkey] = m
	var metal := 0xb9bec4
	for sx in [-1.0, 1.0]:
		var w := Parts.part("cyl", 0x1c1c1e, Vector3(sx * 0.17, 0.0, 0.0), Vector3(0.17, 0.045, 0.17))
		w.rotation.z = PI / 2.0
		c.add_child(w)
		var hub := Parts.part("cyl", 0xd8d8d4, Vector3(sx * 0.19, 0.0, 0.0), Vector3(0.07, 0.012, 0.07))
		hub.rotation.z = PI / 2.0
		c.add_child(hub)
		c.add_child(Parts.part("cyl", metal, Vector3(sx * 0.14, 0.36, 0.11), Vector3(0.022, 0.72, 0.022)))      # the frame's two uprights
	var axle := Parts.part("cyl", metal, Vector3(0.0, 0.0, 0.0), Vector3(0.02, 0.36, 0.02))
	axle.rotation.z = PI / 2.0
	c.add_child(axle)
	var grip := Parts.part("cyl", 0x1a1a1a, Vector3(0.0, CARRO_LONG, 0.11), Vector3(0.035, 0.34, 0.035))
	grip.rotation.z = PI / 2.0
	c.add_child(grip)
	c.add_child(Parts.part("box", metal, Vector3(0.0, 0.06, -0.02), Vector3(0.3, 0.018, 0.26)))                   # the foot plate
	var bag := Parts.part("box", base, Vector3(0.0, 0.33, -0.02), Vector3(0.31, 0.46, 0.24))
	bag.material_override = _tartan[tkey]
	c.add_child(bag)
	c.add_child(Parts.part("box", 0x151515, Vector3(0.0, 0.575, -0.025), Vector3(0.325, 0.07, 0.255)))           # the flap over its top
	c.add_child(Parts.part("box", 0x151515, Vector3(0.0, 0.5, -0.146), Vector3(0.2, 0.14, 0.012)))               # ...hanging down its front
	c.add_child(Parts.part("box", 0x2a2a2a, Vector3(0.0, 0.44, -0.15), Vector3(0.05, 0.03, 0.014)))              # its buckle
	_carro_pose()

## where the trolley is for how far it is tipped (_carro_k): stood beside them, a little ahead, or pulled a step behind
func _carro_pose() -> void:
	if _carro == null:
		return
	_carro.position = Vector3(lerpf(_hx + 0.12, _hx + 0.06, _carro_k), 0.085, lerpf(0.1, -0.68, _carro_k))
	_carro.rotation = Vector3(CARRO_TIP * _carro_k, 0.0, 0.0)

## the right hand on the trolley's handle, wherever the trolley is
func _carro_hand() -> Vector3:
	var a := CARRO_TIP * _carro_k
	var at := _carro.position
	return Vector3(at.x, 0.085 + CARRO_LONG * cos(a) - 0.11 * sin(a), at.z + CARRO_LONG * sin(a) + 0.11 * cos(a))

## A lit cigarette at the corner of the mouth (5 % of adult/elderly neighbours, never kids, plus Tomasa once she gets hers).
static var _ember_mat: StandardMaterial3D
static var _smoke_mesh: SphereMesh
func _cigarette() -> void:
	var cig := Node3D.new()
	cig.name = "cigarette"
	cig.position = Vector3(0.12, 1.19, 0.47)
	cig.rotation = Vector3(0.16, 0.22, -0.14)
	if int(look.get("head_shape",0))!=0: cig.transform = Rasgos.head_fit(look)*cig.transform
	neck.add_child(cig)
	var add_bit := func(col: int, z: float, length: float, rad := 0.017) -> MeshInstance3D:
		var m := Parts.part("cyl", col, Vector3(0.0, 0.0, z), Vector3(rad, length, rad))
		m.rotation.x = PI / 2.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cig.add_child(m)
		return m
	add_bit.call(0xd99b4a, 0.03, 0.06, 0.018)        # orange filter butt
	add_bit.call(0xf4f2ec, 0.125, 0.13, 0.017)       # white paper tube
	add_bit.call(0x4a4846, 0.20, 0.024, 0.016)       # grey ash
	if _ember_mat == null:
		_ember_mat = StandardMaterial3D.new()
		_ember_mat.albedo_color = Color(1.0, 0.38, 0.08)
		_ember_mat.emission_enabled = true
		_ember_mat.emission = Color(1.0, 0.34, 0.06)
		_ember_mat.emission_energy_multiplier = 2.6
	var ember: MeshInstance3D = add_bit.call(0xff5514, 0.218, 0.016, 0.015)
	ember.material_override = _ember_mat
	var puff := CPUParticles3D.new()
	puff.position = Vector3(0.0, 0.01, 0.22)
	puff.amount = 4
	puff.lifetime = 1.1
	puff.explosiveness = 0.0
	puff.randomness = 0.35
	puff.direction = Vector3(0.0, 1.0, 0.0)
	puff.spread = 22.0
	puff.gravity = Vector3(0.0, 0.18, 0.0)
	puff.initial_velocity_min = 0.16
	puff.initial_velocity_max = 0.32
	puff.scale_amount_min = 0.55
	puff.scale_amount_max = 1.25
	if _smoke_mesh == null:
		_smoke_mesh = SphereMesh.new()
		_smoke_mesh.radius = 0.035
		_smoke_mesh.height = 0.07
		_smoke_mesh.radial_segments = 6
		_smoke_mesh.rings = 3
		var sm := StandardMaterial3D.new()
		sm.albedo_color = Color(0.86, 0.86, 0.88, 0.38)
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_smoke_mesh.material = sm
	puff.mesh = _smoke_mesh
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cig.add_child(puff)

## One foot, shod: 0 canvas trainers · 1 boots · 2 alpargatas · 3 flip-flops · 4 barefoot · 5..14 custom shoes (CALZADO)
func _foot(x: float, hex: int, kind: int, skin: int) -> Node3D:
	var f := Node3D.new()
	f.position = Vector3(x, 0.13, 0.05)
	var put := func(shape: String, colour: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
		var m := Parts.part(shape, colour, pos, scl)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.add_child(m)
		return m
	if kind == BAREFOOT:                         # nothing on: the plain foot, a ball (the user: "pies estándar sin calzado (dos bolas)")
		put.call("ball", skin, Vector3(0, -0.02, 0.02), Vector3(0.14, 0.11, 0.18))
		return f
	if kind >= 15 and kind <= 23:
		Confeccion.shoe(put,kind,hex,skin,signf(x))
		return f
	var shoe_name := ""
	if kind >= FIRST_CALZADO and kind - FIRST_CALZADO < CALZADO.size():
		shoe_name = CALZADO[kind - FIRST_CALZADO]
	elif kind >= 0 and kind < CALZADO_BASE.size():
		shoe_name = CALZADO_BASE[kind]
	var m := pieza(shoe_name) if shoe_name != "" else null
	if m != null:
		var shoe := _dressed(m, hex)
		shoe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if x > 0.0:
			shoe.scale.x = -1.0
		f.add_child(shoe)
		if shoe_name == "calzado_tacones":       # lifted & pitched inside the arched heel so the foot never pokes underneath
			var ft: MeshInstance3D = put.call("ball", skin, Vector3(0, 0.015, 0.005), Vector3(0.088, 0.062, 0.142))
			ft.rotation.x = 0.24
		elif shoe_name == "calzado_bailarinas":  # clean instep showing through the low-cut ballet flat opening
			put.call("ball", skin, Vector3(0, -0.025, 0.005), Vector3(0.095, 0.065, 0.138))
		elif shoe_name in OPEN_SHOES:            # flip-flops & sandals: bare/sock foot sitting on the contoured footbed
			put.call("ball", skin, Vector3(0, -0.028, 0.015), Vector3(0.105, 0.068, 0.160))
		return f
	put.call("ball", hex, Vector3.ZERO, Vector3(0.15, 0.13, 0.2))
	return f

# ---------------- clothes ----------------
const Jersey = preload("res://scripts/camiseta_angelus.gd")
const Confeccion = preload("res://scripts/confeccion.gd")
func _clothes(top: int, shirt: int, skin: int) -> void:
	if top==Jersey.INCOGNITO:
		Jersey.coat(self)
		return
	if top==Jersey.TOP:
		_clothes(8,Jersey.GREEN,skin)
		Jersey.jersey(self)
		return
	if (top >= 31 and top <= Confeccion.ULTIMA) or top in [Confeccion.GANCHILLO,Confeccion.X_PROPIACION]:
		Confeccion.top(self, top, shirt, skin)
		return
	if top == PENA_TEE:                          # the peña's T-shirt: plain, in the peña's colour (creator.gd look), its logo printed on the chest
		_pena_print(int(look.get("pena", 0)))
		return
	var sc := Parts.col(shirt)
	var detail: int = 0x2a2a30 if sc.r * 0.3 + sc.g * 0.59 + sc.b * 0.11 > 0.55 else 0xf4f1e8
	if top == REBECA_VESTIDO:                    # a cardigan (colour 1) open over a dress (colour 2, with its print) to the knee
		var dress := _wear("ropa_vestido", _dress_hex(look), false)
		_print_on(dress, _dress_hex(look))
		var cardi := _wear("ropa_rebeca", shirt, false, [-1, int(look.get("shirt3", -1))])
		if cardi != null:
			cardi.scale *= Vector3(1.07, 1.0, 1.07)           # (over the dress, all round: at 1.035 it poked through at the back)
		# its fronts buttoned up from the hips to the chest, a V open above it to the neck (as on the picture), three
		# buttons and two patch pockets
		var lift: float = 0.05 * _girth
		var fronts := MeshInstance3D.new()
		fronts.mesh = _cardi_fronts(_girth, lift)
		fronts.material_override = _vc_hair(shirt)
		inner.add_child(fronts)
		for sx in [-1.0, 1.0]:
			_strip(_mix(shirt, 0x101018, 0.14), sx * 0.5, 0.37, 0.49, 0.13 * _girth, lift + 0.006, 0.012)
		for by in [0.6, 0.5, 0.4]:
			_dot(_mix(shirt, 0x101018, 0.35), 0.0, by, 0.022, 0.45, lift + 0.012 - (_r_at(by, 0.0) - _r(by)))
		return
	if top == 22:                                # dress (CC0 Cocktail Dress + waist sash in Colour 2)
		var dress22 := _wear("ropa_vestido", shirt, false)
		_print_on(dress22, shirt)
		var s2_v: int = int(look.get("shirt2", -1))
		var sash: int = s2_v if s2_v >= 0 else (0x2a2d36 if sc.r * 0.3 + sc.g * 0.59 + sc.b * 0.11 > 0.72 else 0xf4f1e8)
		_band(sash, 0.58, 0.055, 0.040)
		return
	if top == 23:                                # Hawaiian shirt: open camp collar, coconut buttons, flat tropical hibiscus + palm leaves
		var col_c := _mix(shirt, 0xffffff, 0.25)
		for sx in [-1.0, 1.0]:
			var c := _acc("box", col_c, Vector3(sx * 0.12, 0.962, _r(0.96) - 0.005), Vector3(0.16, 0.068, 0.045))
			c.rotation.z = sx * 0.62
		_dot(skin, 0.0, 0.965, 0.058, 0.25, 0.005)
		for by in [0.82, 0.67, 0.52, 0.37]:
			_dot(0xd9b37c, 0.0, by, 0.018, 0.45, 0.004)
		var warm := sc.r > 0.6 and sc.g < 0.48
		var petals: Array = [0xfaf6ee, 0x3bc2c2, 0xf7c948] if warm else [0xf2647d, 0xfaf6ee, 0xff9f43]
		var leaf_c: int = 0x1e6b3a if sc.g > 0.55 and sc.r < 0.55 else 0x2e8b57
		var spots := [
			Vector2(0.55, 0.76), Vector2(-0.62, 0.56), Vector2(0.45, 0.40),
			Vector2(-1.35, 0.72), Vector2(1.42, 0.50), Vector2(-1.50, 0.36),
			Vector2(2.35, 0.74), Vector2(-2.40, 0.54), Vector2(2.75, 0.38), Vector2(3.14, 0.72),
		]
		for i in range(spots.size()):
			var sp: Vector2 = spots[i]
			_hibiscus(sp.x, sp.y, int(petals[i % petals.size()]), leaf_c)
		return
	if top == 24:                                # lab/work coat (CC0 buttoned Blazer + buttons + pockets + pen)
		_wear("ropa_bata", shirt, false)
		var pock_c := _mix(shirt, detail, 0.22)
		for by in [0.68, 0.53, 0.38]:
			_dot(detail, 0.0, by, 0.019, 0.40, 0.043 * _girth)
		for sx in [-1.0, 1.0]:
			_strip(pock_c, sx * 0.46, 0.31, 0.46, 0.135 * _girth, 0.044 * _girth, 0.014)
		_strip(pock_c, -0.44, 0.68, 0.78, 0.092 * _girth, 0.043 * _girth, 0.014)
		_strip(0x2f6bb5, -0.42, 0.76, 0.83, 0.018, 0.047 * _girth, 0.014)      # pocket pen
		return
	if top == CHOLO_CAMISA:                      # Xandro's cholo plaid shirt buttoned at the neck over white long sleeves & baggy dark trousers
		var cw0: float = lerpf(1.0, _girth, 0.65)
		var plaid_w := 0xeef0f6
		var plaid_m := _mix(shirt, 0xffffff, 0.35)
		var pants_c := 0x25272d
		_band(pants_c, 0.32, 0.17, 0.012)
		for by in [0.89, 0.76, 0.63, 0.50]:
			_band(plaid_w, by, 0.026, 0.009)
			_band(plaid_m, by - 0.06, 0.018, 0.008)
		for k in range(8):
			_strip(plaid_w, k * TAU / 8.0 + 0.39, 0.42, 0.97, 0.028, 0.009)
			_strip(plaid_m, k * TAU / 8.0, 0.42, 0.97, 0.020, 0.008)
		for sx in [-1.0, 1.0]:
			var cc := _acc("box", plaid_m, Vector3(sx * 0.1 * cw0, 0.965, _r(0.96) - 0.004), Vector3(0.17 * cw0, 0.072, 0.05))
			cc.rotation.z = sx * 0.52
		for by in [0.92, 0.79, 0.66, 0.53]:
			_dot(plaid_w, 0.0, by, 0.019, 0.45, 0.012)
		for sx in [-1.0, 1.0]:
			var sl := _acc("cyl", 0xf2f2ee, Vector3(sx * (_r(0.68) + 0.06), 0.68, 0.02), Vector3(0.085, 0.24, 0.085))
			sl.rotation.z = sx * 0.35
		return
	if top == AMERICANA:                         # Sunday jacket, open over a white shirt buttoned to the neck, no tie; trousers of its cloth
		_wear("ropa_americana", shirt, false)
		_band(_mix(shirt, 0x101018, 0.35), 0.292, 0.094, 0.012)
		var cwa: float = lerpf(1.0, _girth, 0.65)
		for sx in [-1.0, 1.0]:
			var ca := _acc("box", 0xfbfaf4, Vector3(sx * 0.1 * cwa, 0.965, _r(0.96) - 0.005), Vector3(0.17 * cwa, 0.07, 0.05))
			ca.rotation.z = sx * 0.55
		for by in [0.50, 0.41]:
			_dot(0xf5c15a if look.get("vicky", false) else _mix(shirt, 0x18181c, 0.55), 0.0, by, 0.018, 0.40, 0.043 * _girth)
		_strip(0xfbfaf4, -0.44, 0.70, 0.735, 0.07 * _girth, 0.045 * _girth, 0.012)      # a handkerchief in the breast pocket
		return
	if top == ABRIGO:                            # cloth coat to the knee: a wide darker collar, two rows of buttons, a gold brooch
		_wear("ropa_abrigo", shirt, false)
		var dark := _mix(shirt, 0x101018, 0.45)
		_band(dark, 0.93, 0.07, 0.074)
		for sx in [-1.0, 1.0]:
			for by in [0.68, 0.50]:
				_dot(dark, sx * 0.17, by, 0.022, 0.40, 0.066 * _girth)
		_dot(0xe6b422, -0.46, 0.80, 0.036, 0.40, 0.068 * _girth)
		_dot(0xb23a3a, -0.46, 0.80, 0.015, 0.40, 0.076 * _girth)
		return
	if top == VESTIDO_MISA:                      # a dress closed to the neck: white collar, two buttons, a belt with its buckle
		_wear("ropa_vestido", shirt, false)
		var cwv: float = lerpf(1.0, _girth, 0.65)
		for sx in [-1.0, 1.0]:
			var cv := _acc("box", 0xfbfaf4, Vector3(sx * 0.1 * cwv, 0.965, _r(0.96) - 0.005), Vector3(0.17 * cwv, 0.07, 0.05))
			cv.rotation.z = sx * 0.55
		for by in [0.86, 0.76]:
			_dot(0xfbfaf4, 0.0, by, 0.016, 0.45, 0.022 * _girth)
		_band(_mix(shirt, 0x101018, 0.4), 0.58, 0.045, 0.040)
		_dot(0xe6b422, 0.0, 0.58, 0.026, 0.40, 0.046 * _girth)
		return
	if top == JERSEY_PICO:                       # a child's V-neck jersey over a white shirt
		var trim := _mix(shirt, 0x101018, 0.3)
		_dot(0xfbfaf4, 0.0, 0.905, 0.06, 0.25, 0.003)
		for sx in [-1.0, 1.0]:
			var vn := _acc("box", trim, Vector3(sx * 0.055, 0.875, _r(0.875) + 0.008), Vector3(0.03, 0.17, 0.014))
			vn.rotation = Vector3(-_slope(), 0.0, sx * 0.48)
			var cj := _acc("box", 0xfbfaf4, Vector3(sx * 0.1, 0.965, _r(0.96) - 0.005), Vector3(0.17, 0.07, 0.05))
			cj.rotation.z = sx * 0.55
		_band(trim, 0.30, 0.05, 0.008)
		return
	if top >= FIRST_ROPA:
		if top - FIRST_ROPA < ROPA.size():
			_wear(ROPA[top - FIRST_ROPA], shirt, false, [int(look.get("shirt2", -1)), int(look.get("shirt3", -1))])      # (its other parts: colour 2 and 3)
		return
	var cw: float = lerpf(1.0, _girth, 0.65)
	var collar := func(hex: int) -> void:
		for sx in [-1.0, 1.0]:
			var c := _acc("box", hex, Vector3(sx * 0.1 * cw, 0.965, _r(0.96) - 0.005), Vector3(0.17 * cw, 0.07, 0.05))
			c.rotation.z = sx * 0.55
	match top:
		1:      # shirt: a collar and a row of buttons
			collar.call(_mix(shirt, 0xffffff, 0.45))
			for by in [0.84, 0.69, 0.54, 0.39]:
				_dot(detail, 0.0, by, 0.022)
		2:      # suit and tie (CC0 OverScore Proxy: buttoned Blazer + Neck Tie)
			_wear("ropa_traje", shirt, false, [int(look.get("shirt2", -1)), int(look.get("shirt3", -1))])
			var btn := _mix(shirt, 0x18181c, 0.55)
			for by in [0.60, 0.45]:
				_dot(btn, 0.0, by, 0.018, 0.40, 0.043 * _girth)
		3:      # checked shirt
			collar.call(_mix(shirt, 0xffffff, 0.45))
			for by in [0.86, 0.7, 0.54, 0.38]:
				_band(detail, by, 0.035)
			for k in range(8):
				_strip(detail, k * TAU / 8.0 + 0.39, 0.28, 0.97, 0.035)
		4:      # tracksuit: a zip, a white collar and a stripe down each arm
			_strip(0xf4f1e8, 0.0, 0.3, 0.95, 0.03)
			_band(0xf4f1e8, 0.955, 0.07)
			for sx in [-1.0, 1.0]:
				_strip(0xf4f1e8, sx * PI / 2.0, 0.28, 0.93, 0.075)
		5:      # dungarees (denim; or the second colour, if it has one: any colour the look asks for)
			var denim: int = int(look.get("shirt2", -1)) if int(look.get("shirt2", -1)) >= 0 else 0x3b5f8f
			_band(denim, 0.42, 0.34, 0.012)
			_strip(denim, 0.0, 0.52, 0.84, 0.36 * _girth)
			for sx in [-1.0, 1.0]:
				_strip(denim, sx * 0.44, 0.78, 0.985, 0.07)
				_strip(denim, PI + sx * 0.44, 0.55, 0.985, 0.07)
				_dot(0xe6b422, sx * 0.44, 0.8, 0.028)
		6:      # shirt and braces
			collar.call(_mix(shirt, 0xffffff, 0.45))
			var floured: bool = bool(look.get("harina", false))
			_band(0xdedad2 if floured else 0x3a3a40, 0.36, 0.22, 0.012)
			var brace := 0xe6e3dc if floured else (0x2a3b5c if sc.r > 0.6 and sc.g < 0.48 else 0xb23a3a)
			for sx in [-1.0, 1.0]:
				_strip(brace, sx * 0.4, 0.46, 0.985, 0.055)
				_strip(brace, PI + sx * 0.4, 0.46, 0.985, 0.055)
		7:      # a housecoat with flowers on it
			collar.call(_mix(shirt, 0xffffff, 0.6))
			for i in range(16):
				_dot([0xf4f1e8, 0xef8fa9, 0xf2c230, 0xf4f1e8][i % 4], i * 2.4, 0.3 + fmod(i * 0.37, 0.62), 0.036, 0.25)
			for by in [0.82, 0.62, 0.42]:
				_dot(detail, 0.0, by, 0.024)
		9:      # a black leather jacket, open over the top, and a skirt with red all over it
			var leather := 0x1b1b1f
			for k in range(9):
				_strip(leather, 0.72 + k * (TAU - 1.44) / 8.0, 0.52, 0.99, 0.3, 0.02)
			for sx in [-1.0, 1.0]:
				_strip(0x303036, sx * 0.5, 0.56, 0.99, 0.1, 0.03)                # the lapels
				_dot(0xc9ced4, sx * 0.62, 0.66, 0.022)                           # a stud on each
			_band(0xe9e2d0, 0.4, 0.3, 0.012)
			for i in range(26):
				_dot(0xd9523c, i * 2.4, 0.28 + fmod(i * 0.37, 0.24), 0.045)
		10:     # a big sweatshirt with half a zip: white collar, a white band across the chest, red on the sleeves; leopard-print trousers below
			_band(0xf1eee6, 0.66, 0.11, 0.012)
			for sx in [-1.0, 1.0]:
				_strip(0xd42a2a, sx * PI / 2.0, 0.5, 0.58, 0.34, 0.016)              # the red band on each sleeve
				_strip(0xf1eee6, sx * PI / 2.0, 0.62, 0.72, 0.34, 0.017)
			_strip(0x9aa0a6, 0.0, 0.72, 0.965, 0.025, 0.02)                          # the zip
			collar.call(0xf1eee6)
			for sx in [-1.0, 1.0]:                                                   # the three colours along the collar's edge
				var trim := _acc("box", 0xe6b422, Vector3(sx * 0.1, 0.94, _r(0.94) + 0.012), Vector3(0.17, 0.014, 0.05))
				trim.rotation.z = sx * 0.55
			_band(0xc9a070, 0.36, 0.24, 0.014)                                       # the trousers
			for i in range(34):
				_dot(0x2a1c14, i * 2.4, 0.26 + fmod(i * 0.37, 0.2), 0.03)
				_dot(0x7a5230, i * 2.4 + 0.07, 0.27 + fmod(i * 0.37, 0.2), 0.017)
		8:      # a vest: bare shoulders
			_band(skin, 0.948, 0.098, 0.005)
			for sx in [-1.0, 1.0]:
				_strip(shirt, sx * 0.46, 0.896, 0.996, 0.068, 0.004, 0.012)
				_strip(shirt, PI + sx * 0.46, 0.896, 0.996, 0.068, 0.004, 0.012)

# ---------------- hair, beards and eyebrows from free models ----------------
## The user, 16 November 2026: "Tenemos que importar assets de peinados, barbas y cejas, los que tenemos son muy básicos
## y algunos terribles (de momento no se borra nada) ... tienen que tener nuestra estética y ser de libre uso". These
## are free models (CC0: Quaternius, OverScore, The Wild Dodo; assets/creador/CREDITOS.txt) fitted onto our round heads
## by tools/creador/pelo.py (piezas.json): assets/creador/pelo/<name>.glb, in this model's own frame. A hairstyle has a
## second mesh, "gorro", for under a cap or a hat (nothing of it above the rim). They take the hair's colour, flat, as
## the rest of the model. The old styles stay where they were; these come after them.
const PELOS := ["pelo_raya", "pelo_rapao_fino", "pelo_melena_larga", "pelo_dos_monos", "pelo_rapao_ella", "pelo_afro", "pelo_pixie",
	"pelo_mullet", "pelo_coleta_alta", "pelo_trenza_larga", "pelo_rizos_cortos", "pelo_bob", "pelo_coletas_bajas", "pelo_cardado",
	"pelo_mono_abuela", "pelo_ondas", "pelo_flequillo", "pelo_desfilado"]          # hair_style 13 on
const BARBAS := ["barba_recortada", "barba_poblada", "barba_candao", "bigote_morsa"]      # face 9 on
const CEJAS := ["cejas_pobladas", "cejas_arqueadas"]                                    # brows 4 on
const FIRST_PELO := 13
const FIRST_BARBA := 9
const FIRST_CEJAS := 4
static var _piezas := {}

## the mesh of a piece; for hair under a hat, `cut` 1 is what shows under a cap (the "gorro" mesh, nothing over 1.6) and
## 2 what shows under a hat that sits higher (the "gorro_alto" mesh, nothing over 1.7: a straw hat, a beret); null if
## nothing of it shows under one
static func pieza(name: String, cut := 0) -> Mesh:
	if not _piezas.has(name):
		var got: Array = [null, null, null]
		var path := "res://assets/creador/pelo/%s.glb" % name
		if ResourceLoader.exists(path):
			var inst: Node = (load(path) as PackedScene).instantiate()
			for n in inst.find_children("*", "MeshInstance3D", true, false):
				var nm := String(n.name)
				got[2 if nm.begins_with("gorro_alto") else (1 if nm.begins_with("gorro") else 0)] = (n as MeshInstance3D).mesh
			inst.free()
		_piezas[name] = got
	return _piezas[name][clampi(cut, 0, 2)]

## how much of the hair a hat leaves: 0 all of it, 1 what is under a cap's rim, 2 what is under a higher hat's, 3 fitted to the head under cloth
static func hat_cut(hat: String) -> int:
	if hat in Peinados.PANOS:
		return 3 # Close-fitting hair under the cloth and its openwork.
	if hat in ["beret", "straw", "panama", "tophat", "tricorn", "chef", "invierno", "duende", "lana", "gorro_joven", "copa", "pescador"]:
		return 2
	if hat in ["cap", "visera", "cinta", "casco_emir"] or (SOMBREROS.has(hat) and hat != "diadema"):
		return 1
	return 0

## for hair, eyebrows and beards: the same, drawn on both sides (the packs make some locks single sheets; from the side
## they face away they were not drawn, and the scalp showed through: the user, 16 Nov 2026, "se ven calvas")
static func _vc_hair(hex: int) -> StandardMaterial3D:
	return Parts.palette(hex, Parts.Finish.HAIR)

## the flat colours of the pieces from free models, with the shading of their folds and layers (a vertex colour each
## carries: tools/creador/pelo.py dirt) multiplied in
static func _vc(hex: int) -> StandardMaterial3D:
	return Parts.palette(hex, Parts.Finish.CLOTH)

## Clothes, hats, things round the neck and shoes from free models (the user, the same day: "Lo mismo que lo anterior
## pero con la ropa y complementos" and "Rework al calzado ... Usaremos assets de libre uso o pies estándar sin calzado
## (dos bolas)"), fitted by the same tool. The part of each with most of it takes the colour chosen (the shirt's, the
## hat's, the shoes'); the rest keeps its own (soles, buttons, stripes).
const SOMBREROS := {"parpusa": "gorro_parpusa", "fedora": "gorro_fedora", "bombin": "gorro_bombin", "pamela": "gorro_pamela",
	"diadema": "gorro_diadema", "beisbol": "gorro_beisbol", "beisbol_atras": "gorro_beisbol_atras",
	"vaquero": "gorro_vaquero"}
const ROPA := ["ropa_camisa_cuello", "ropa_sudadera_capucha", "ropa_jersey_cuello_alto", "ropa_plumas", "ropa_chaleco", "ropa_rebeca",
	"ropa_reflectante", "ropa_futbol", "ropa_marinera", "ropa_anorak"]       # top 11 on
const CUELLO := ["cuello_corbata", "cuello_pajarita", "cuello_delantal", "cuello_bufanda",
	"cuello_camara", "cuello_flores", "cuello_gargantilla"]       # pendant 6 on
const GAFAS := {5: "gafas_sol", 6: "gafas_aviador", 8: "gafas_gato", 9: "gafas_corazon", 11: "gafas_parche"}
const CALZADO_BASE := ["calzado_lona", "calzado_botas", "calzado_alpargatas", "calzado_chanclas"]  # shoe_type 0..3
const CALZADO := ["calzado_zapatillas", "calzado_botas_faena", "calzado_botas_agua", "calzado_sandalias", "calzado_bailarinas",
	"calzado_camperas", "calzado_zapatillas_casa", "calzado_tacones", "calzado_misa", "calzado_zuecos"]  # shoe_type 5..14 (4: bare feet)
const FIRST_ROPA := 11
const FIRST_CUELLO := 6
const BAREFOOT := 4
const FIRST_CALZADO := 5
const OPEN_SHOES := ["calzado_chanclas", "calzado_sandalias", "calzado_bailarinas", "calzado_tacones"]
static var _own_mats := {}

## a piece in its colours: the first part in `hex`, the others in `extra` (the creator's colour 2 and 3 of the clothes;
## -1: as the piece comes) or else their own, matt (as everything here is)
static func _dressed(m: Mesh, hex: int, extra: Array = []) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.lod_bias = 100.0                     # (as the hair: the whole piece at any distance)
	for si in range(m.get_surface_count()):
		if si == 0:
			mi.set_surface_override_material(0, _vc(hex))
			continue
		if si - 1 < extra.size() and int(extra[si - 1]) >= 0:
			mi.set_surface_override_material(si, _vc(int(extra[si - 1])))
			continue
		var src := m.surface_get_material(si)
		if not _own_mats.has(src):
			var c := (src as BaseMaterial3D).albedo_color if src is BaseMaterial3D else Color(0.5, 0.5, 0.5)
			var own := _vc((int(c.r * 255.0) << 16) | (int(c.g * 255.0) << 8) | int(c.b * 255.0)) if c.a > 0.0 else _vc(0x808080)
			_own_mats[src] = own
		mi.set_surface_override_material(si, _own_mats[src])
	return mi

## puts a piece of clothing (or a hat) on: on the head (`head`) or the body, in `hex`
func _wear(name: String, hex: int, head: bool, extra: Array = []) -> MeshInstance3D:
	var m := pieza(name)
	if m == null:
		return null
	var mi := _dressed(m, hex, extra)
	if head:
		neck.add_child(mi)
	else:
		mi.scale = Vector3(_girth, 1.0, _girth)          # (as wide as the body is)
		inner.add_child(mi)
	return mi

## puts a piece on the head, in this colour (`lift`: up or down a little, as the eyebrows go with the eyes' size)
func _pieza_on(name: String, hex: int, cut := 0, lift := 0.0) -> MeshInstance3D:
	var m := pieza(name, cut)
	if m == null:
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _vc_hair(hex)
	mi.lod_bias = 100.0                     # (never Godot's simplified meshes: thinned, the hair let the scalp show through in specks from a few metres)
	mi.position.y = lift
	neck.add_child(mi)
	return mi

# ---------------- La Pili's look (the user, 25 Nov 2026, with a picture: "La Pili se parece muy poco a la referencia.
# Crea nuevos elementos de Lustre y Pintas si lo ves necesario") ----------------
const MATA := 35                                 # hair_style: a big mop of tight curls, round and wide, the ears and the forehead clear
const REBECA_VESTIDO := 25                       # top: a knitted cardigan open over a dress with a print, to the knee
## The Sunday clothes (Eventos, 14 Dec 2026): sold in shops only (creator.gd SHOP_ONLY_VALUES), worn to mass (misa_gente.gd)
const AMERICANA := 27                            # top: a Sunday jacket, no tie (ropa_americana.glb)
const ABRIGO := 28                               # top: a cloth coat with a brooch (ropa_abrigo.glb)
const VESTIDO_MISA := 29                         # top: a dress closed to the neck, for mass (ropa_vestido.glb)
const JERSEY_PICO := 30                          # top: a child's V-neck jersey (the neighbours' children: not sold)
const CHOLO_CAMISA := 26                         # top: Xandro's cholo plaid shirt buttoned at the neck over white long sleeves & baggy dark trousers
const VESTIDO_DE_SERIE := 0x2b3352               # the dress's colour when colour 2 is "as it comes": navy

static func _dress_hex(o: Dictionary) -> int:
	var s2: int = int(o.get("shirt2", -1))
	return s2 if s2 >= 0 else VESTIDO_DE_SERIE

## the cardigan's body over the dress (the free model's gives it its sleeves, collar and hem), curved round the body: from the hips up, meeting down the middle
## (buttoned), a V open from the chest to the neck; cached by how wide the body is
static var _cardi_meshes := {}
func _cardi_fronts(girth: float, lift: float) -> ArrayMesh:
	var key := "%d" % int(round(girth * 100.0))
	if _cardi_meshes.has(key):
		return _cardi_meshes[key]
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var ROWS := 10
	var COLS := 16
	var sl: float = _slope()
	for side in [-1.0, 1.0]:
		var base := verts.size()
		for a in range(ROWS + 1):
			var y: float = lerpf(0.31, 0.97, float(a) / float(ROWS))
			var open_k: float = clampf((y - 0.62) / 0.35, 0.0, 1.0)
			var a0: float = -0.03 + 0.48 * open_k          # (just over the middle where it is buttoned)
			var a1: float = PI + 0.03                       # (round to the back as well: the free model's cardigan leaves a gap there)
			var r: float = _r(y) + lift + (0.004 if side < 0.0 else 0.0)
			for b in range(COLS + 1):
				var ang: float = side * lerpf(a0, a1, float(b) / float(COLS))
				verts.append(Vector3(sin(ang) * r, y, cos(ang) * r))
				norms.append(Vector3(sin(ang) * cos(sl), sin(sl), cos(ang) * cos(sl)))
				cols.append(Color(0.92, 0.92, 0.92))
		for a in range(ROWS):
			for b in range(COLS):
				var i0: int = base + a * (COLS + 1) + b
				var i1: int = i0 + COLS + 1
				if side > 0.0:
					idx.append_array([i0, i1, i0 + 1, i0 + 1, i1, i1 + 1])
				else:
					idx.append_array([i0, i0 + 1, i1, i0 + 1, i1 + 1, i1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_cardi_meshes[key] = m
	return m

## the mop: a hundred-odd lumpy curls on a shell round the head (none over the face, the hairline high on the forehead,
## down to the nape behind and to the top of the ears at the sides), over the ordinary head of hair so nothing shows
## between them. One mesh for everybody (cached), shaded at the bottom of each curl; under a hat, only what is under it.
static var _mata_mesh := {}
func _mata(hair: int, cut: int) -> void:
	if cut > 0:
		_under_hat(hair,cut)
	else:
		_add("ball", hair, Vector3(0, 1.5, -0.06), Vector3(0.5, 0.42, 0.5))
	var key: int = clampi(cut, 0, 2)
	if not _mata_mesh.has(key):
		_mata_mesh[key] = _build_mata(key)
	var mi := MeshInstance3D.new()
	mi.mesh = _mata_mesh[key]
	if look.get("hat","") == "casco_emir":
		# Compress the curls under the helmet rim, anchored at the nape.
		mi.scale = Vector3(0.96,0.78,0.96)
		mi.position.y = 1.08*(1.0-mi.scale.y)
	mi.material_override = _vc_hair(hair)
	mi.lod_bias = 100.0
	neck.add_child(mi)

static func _build_mata(cut: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3535
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var C := Vector3(0.0, 1.40, -0.03)
	var top: float = 1.55 if cut >= 1 else 99.0
	var n := 250
	for i in range(n):
		var yy: float = 1.0 - 2.0 * (float(i) + 0.5) / float(n)
		var rr: float = sqrt(maxf(0.0, 1.0 - yy * yy))
		var th: float = float(i) * 2.39996
		var d := Vector3(cos(th) * rr, yy, sin(th) * rr)
		d = (d + Vector3(rng.randf_range(-0.07, 0.07), rng.randf_range(-0.07, 0.07), rng.randf_range(-0.07, 0.07))).normalized()
		var zf: float = d.z
		var ymin: float
		if zf > 0.3:
			ymin = lerpf(0.30, 0.60, (zf - 0.3) / 0.7)
		elif zf > -0.3:
			ymin = lerpf(-0.18, 0.30, (zf + 0.3) / 0.6)
		else:
			ymin = lerpf(-0.18, -0.55, (-0.3 - zf) / 0.7)
		var keep_r1 := rng.randf()
		var keep_r2 := rng.randf()
		var keep_r3 := rng.randf()
		if d.y < ymin:
			continue
		var R: float = 0.51 + keep_r1 * 0.05 + 0.05 * maxf(d.y, 0.0)
		var c: Vector3 = C + d * R * Vector3(1.1, 1.0, 0.94)          # (wider at the sides than behind)
		if c.y > top:
			continue
		var s: float = lerpf(0.07, 0.10, keep_r2)
		var ph: float = keep_r3 * TAU
		var base := verts.size()
		var SEG := 7
		var RING := 5
		for a in range(RING + 1):
			var v: float = PI * float(a) / float(RING)
			for b in range(SEG + 1):
				var u: float = TAU * float(b) / float(SEG)
				var nn := Vector3(sin(v) * cos(u), cos(v), sin(v) * sin(u))
				var wob: float = 1.0 + 0.16 * sin(3.0 * u + ph) * sin(2.0 * v) + 0.06 * sin(5.0 * v + ph)
				var p: Vector3 = c + nn * s * wob
				verts.append(p)
				norms.append(nn)
				var out_k: float = clampf(nn.dot(d) * 0.5 + 0.5, 0.0, 1.0)
				var low_k: float = clampf((p.y - (C.y - 0.3)) / 0.5, 0.0, 1.0)
				var sh: float = lerpf(0.40, 1.0, out_k) * lerpf(0.7, 1.0, low_k)
				cols.append(Color(sh, sh, sh))
		for a in range(RING):
			for b in range(SEG):
				var i0: int = base + a * (SEG + 1) + b
				var i1: int = i0 + SEG + 1
				idx.append_array([i0, i0 + 1, i1, i0 + 1, i1 + 1, i1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## Grey hairs through any head of hair: whatever of the hairstyle is in the hair's colour gets a material that turns
## locks of it grey (patches of a noise, finely streaked, more of them the greyer you are). The procedural parts keep their
## own size in the noise, so the locks are the same size on all of them.
const CANAS_GREY := 0xcdcdd2
const CANAS_AMOUNT := [0.0, 0.30, 0.50, 0.78]
static var _canas_shader: Shader
static var _canas_mats := {}
static func _canas_mat(hex: int, level: int, vc: bool) -> ShaderMaterial:
	var key := "%x_%d_%s" % [hex, level, vc]
	if not _canas_mats.has(key):
		if _canas_shader == null:
			_canas_shader = Shader.new()
			_canas_shader.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec4 base;
uniform vec4 grey;
uniform float figure_rim = 0.35;
uniform float amount;
uniform float use_vc;
varying vec3 op;
varying vec4 vcol;
float h3(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float vnoise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	op = VERTEX * sc;
	vcol = COLOR;
}
void fragment() {
	float n = vnoise(op * vec3(4.5, 3.4, 4.5)) * 0.75 + vnoise(op * 10.0 + 7.0) * 0.25;
	float fine = vnoise(op * vec3(16.0, 34.0, 16.0));
	float t = 1.0 - amount;
	float g = smoothstep(t - 0.025, t + 0.025, n + (fine - 0.5) * 0.10);
	vec3 c = mix(base.rgb, grey.rgb, g);
	c *= mix(vec3(1.0), vcol.rgb, use_vc);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	RIM = figure_rim;
	RIM_TINT = 0.6;
}
"""
		var m := ShaderMaterial.new()
		m.shader = _canas_shader
		m.set_shader_parameter("base", Parts.col(hex).srgb_to_linear())          # (linear, as the material's albedo is)
		m.set_shader_parameter("grey", Parts.col(CANAS_GREY).srgb_to_linear())
		m.set_shader_parameter("amount", float(CANAS_AMOUNT[clampi(level, 0, CANAS_AMOUNT.size() - 1)]))
		m.set_shader_parameter("use_vc", 1.0 if vc else 0.0)
		FigureLight.register(m)
		_canas_mats[key] = m
	return _canas_mats[key]

static var _sienes_shader: Shader
static var _sienes_mats := {}
static func _sienes_mat(hex: int, vc: bool, head_off: Vector3) -> ShaderMaterial:
	var key := "%x_%s_%d_%d_%d" % [hex, vc, int(round(head_off.x * 100.0)), int(round(head_off.y * 100.0)), int(round(head_off.z * 100.0))]
	if not _sienes_mats.has(key):
		if _sienes_shader == null:
			_sienes_shader = Shader.new()
			_sienes_shader.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec4 base;
uniform vec4 grey;
uniform float figure_rim = 0.35;
uniform float use_vc;
uniform vec3 head_off;
varying vec3 hp;
varying vec4 vcol;
void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	hp = VERTEX * sc + head_off;
	vcol = COLOR;
}
void fragment() {
	float side = smoothstep(0.27, 0.44, abs(hp.x));
	float temple = side * (1.0 - smoothstep(1.56, 1.72, hp.y));
	float nape = (1.0 - smoothstep(1.36, 1.56, hp.y)) * smoothstep(0.05, -0.18, hp.z);
	float g = clamp(max(temple, nape * 0.85), 0.0, 1.0);
	vec3 c = mix(base.rgb, grey.rgb, g);
	c *= mix(vec3(1.0), vcol.rgb, use_vc);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	RIM = figure_rim;
	RIM_TINT = 0.6;
}
"""
		var m := ShaderMaterial.new()
		m.shader = _sienes_shader
		m.set_shader_parameter("base", Parts.col(hex).srgb_to_linear())
		m.set_shader_parameter("grey", Parts.col(0x9a968f).srgb_to_linear())
		m.set_shader_parameter("use_vc", 1.0 if vc else 0.0)
		m.set_shader_parameter("head_off", head_off)
		FigureLight.register(m)
		_sienes_mats[key] = m
	return _sienes_mats[key]

func _canas(hex: int, level: int, nodes: Array) -> void:
	var want := Parts.col(hex)
	var todo: Array = nodes.duplicate()
	while not todo.is_empty():
		var n = todo.pop_back()
		todo.append_array(n.get_children())
		if not (n is MeshInstance3D):
			continue
		var mat = n.material_override
		if mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_color.is_equal_approx(want):
			var use_vc: bool = (mat as StandardMaterial3D).vertex_color_use_as_albedo
			if level == 4:
				var off: Vector3 = (n as Node3D).position if n.get_parent() == neck else Vector3.ZERO
				n.material_override = _sienes_mat(hex, use_vc, off)
			else:
				n.material_override = _canas_mat(hex, level, use_vc)

const Rasgos = preload("res://scripts/rasgos.gd")
func _nose(kind: int, skin: int) -> void:
	if kind>=3:
		if look.get("careta","")=="": Rasgos.nose(self,kind,skin)
		return
	match kind:
		1:
			_acc("ball", _mix(skin, 0xf08a80, 0.55), Vector3(0.0, 1.345, 0.488), Vector3(0.062, 0.044, 0.036))
		2:
			_acc("ball", _mix(skin, 0x8a5c4a, 0.18), Vector3(0.0, 1.345, 0.49), Vector3(0.056, 0.05, 0.04))

## A print on a dress (estampado): little flowers (cream with an orange heart, and blue specks between them, as on the
## user's picture), polka dots or checks over the colour, a pattern laid on from all sides (as the trolley's tartan).
static var _prints := {}
func _print_on(mi: MeshInstance3D, hex: int) -> void:
	var kind: int = int(look.get("estampado", 0))
	if mi == null or kind <= 0:
		return
	var key := "%x_%d" % [hex, kind]
	if not _prints.has(key):
		var N := 48
		var img := Image.create(N, N, false, Image.FORMAT_RGB8)
		var b := Parts.col(hex)
		var light: bool = b.r * 0.3 + b.g * 0.59 + b.b * 0.11 > 0.6
		var cream := Color(0.95, 0.90, 0.76) if not light else Color(0.25, 0.3, 0.5)
		var heart := Color(0.93, 0.6, 0.25)
		var speck := Color(0.5, 0.6, 0.82) if not light else Color(0.85, 0.45, 0.5)
		img.fill(b)
		match kind:
			1:
				var spots := [Vector2i(6, 7), Vector2i(30, 4), Vector2i(18, 21), Vector2i(41, 25), Vector2i(7, 36), Vector2i(29, 40), Vector2i(44, 44)]
				for sp: Vector2i in spots:
					for dy in range(-3, 4):
						for dx in range(-3, 4):
							var rr2: int = dx * dx + dy * dy
							var ang: float = atan2(float(dy), float(dx))
							var petal: float = 2.2 + 0.9 * cos(5.0 * ang)
							if rr2 <= 1:
								img.set_pixel(posmod(sp.x + dx, N), posmod(sp.y + dy, N), heart)
							elif float(rr2) <= petal * petal:
								img.set_pixel(posmod(sp.x + dx, N), posmod(sp.y + dy, N), cream)
				for sp in [Vector2i(18, 6), Vector2i(42, 12), Vector2i(4, 21), Vector2i(31, 17), Vector2i(15, 33), Vector2i(40, 36), Vector2i(20, 46), Vector2i(4, 46)]:
					for o in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
						img.set_pixelv(Vector2i(posmod(sp.x + o.x, N), posmod(sp.y + o.y, N)), speck)
			2:
				for sp in [Vector2i(6, 6), Vector2i(30, 6), Vector2i(18, 18), Vector2i(42, 18), Vector2i(6, 30), Vector2i(30, 30), Vector2i(18, 42), Vector2i(42, 42)]:
					for dy in range(-3, 4):
						for dx in range(-3, 4):
							if dx * dx + dy * dy <= 9:
								img.set_pixel(posmod(sp.x + dx, N), posmod(sp.y + dy, N), cream)
			3:
				for py in range(N):
					for px in range(N):
						var c := b
						if px % 24 < 7 or py % 24 < 7:
							c = b.lerp(cream, 0.35)
						if px % 24 < 7 and py % 24 < 7:
							c = b.lerp(cream, 0.6)
						img.set_pixel(px, py, c)
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * (2.4 if kind == 1 else 2.0)
		m.uv1_triplanar_sharpness = 12.0                   # (no smears where the sides blend)
		m.vertex_color_use_as_albedo = true
		m.roughness = 1.0
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.6
		_prints[key] = m
	mi.set_surface_override_material(0, _prints[key])

# ---------------- the toquilla and the mandil (the user, 25 Nov 2026, with pictures: "Para las ancianas habría que
# añadir de ropa posible una toquilla (negra para el cementerio, de colores fuera) y para todas las mujeres no niñas un
# posible mandil") ----------------
## look "toquilla": the colour of a crocheted shawl of open mesh over the shoulders, its two ends crossed and twisted on
## the chest (-1 or missing: none). look "mandil": the colour of a gingham pinafore apron, front and back, piped round,
## with a band of embroidered flowers under the bust and two pockets with flowers along their tops (-1: none). Both go
## over whatever top is worn, the shawl over the apron.
const TOQUILLA_CELL := 0.085                     # one tile of the shawl's mesh (two holes, staggered), metres
const GACHITAS := 0xdf4659
const GINGHAM_TILE := 0.07                       # two checks of the apron
static func _surf_code(top_id: int) -> int:
	if top_id in [12, 20]:
		return 1
	if top_id in [1, 3, 6, 7, 10, 23]:
		return 2
	if top_id == 5:
		return 3
	return 0

## localized bump clearance (m) over back hoods, folded 3D box collars, and dungarees bibs
func _extra_surface(top_id: int, ang: float, y: float) -> float:
	var code := _surf_code(top_id)
	if code == 1:
		return 0.088 * _girth * smoothstep(0.18, -0.45, cos(ang)) * smoothstep(0.72, 0.86, y)
	if code == 2:
		return 0.040 * smoothstep(0.88, 0.94, y) * (1.0 - smoothstep(0.40, 0.90, absf(wrapf(ang, -PI, PI))))
	if code == 3:
		return 0.032 * _girth * (1.0 - smoothstep(0.48, 0.82, absf(wrapf(ang, -PI, PI)))) * smoothstep(0.48, 0.56, y)
	return 0.0

func _layers(top_id: int) -> void:
	var pad: float = _top_pad(top_id) * _girth
	var mandil: int = int(look.get("mandil", -1))
	if mandil >= 0:
		var i0 := inner.get_child_count(); var n0 := neck.get_child_count()
		_mandil(mandil, pad, top_id)
		_tag_since("mandil", i0, n0)
	var toq: int = int(look.get("toquilla", -1))
	if toq >= 0:
		var i1 := inner.get_child_count(); var n1 := neck.get_child_count()
		_toquilla(toq, pad + (0.024 if mandil >= 0 else 0.0), top_id)
		_tag_since("toquilla", i1, n1)

## A piece of cloth on a shell round the body. `at` maps (u, v), both 0..1, to Vector3(angle round the body (0 the
## front), height, lift off the body). Its uv: metres round the body, and metres up (or v itself, with `v_uv`, for a
## band with one row of pattern). The outermost `rim` of it (in u and v) has the vertex colour `edge`: piping. Cached
## by `key` (which must say everything the shape depends on: the build and the lift).
# All builds and colours of a cut have the same sampling points and triangles.
# The shared grid has no reference to a character, a material or its final mesh.
static var _cloth_grids := {}
static func _cloth_grid(cols: int, rows: int, rim: float) -> Array:
	var key := [cols, rows, rim]
	if _cloth_grids.has(key):
		return _cloth_grids[key]
	var us: Array = []
	var vs: Array = []
	for pair in [[us, cols], [vs, rows]]:
		var out: Array = pair[0]
		var n: int = pair[1]
		if rim > 0.0:                            # (two lines close together at each edge: the piping ends sharp)
			out.append_array([0.0, rim])
			for k in range(n - 3):
				out.append(lerpf(rim + 0.004, 1.0 - rim - 0.004, float(k) / float(maxi(1, n - 4))))
			out.append_array([1.0 - rim, 1.0])
		else:
			for k in range(n + 1):
				out.append(float(k) / float(n))
	var idx := PackedInt32Array()
	var w: int = us.size()
	idx.resize((vs.size() - 1) * (w - 1) * 6)
	var dest := 0
	for a in range(vs.size() - 1):
		for b in range(w - 1):
			var i0: int = a * w + b
			var i1: int = i0 + w
			idx[dest] = i0
			idx[dest + 1] = i0 + 1
			idx[dest + 2] = i1
			idx[dest + 3] = i0 + 1
			idx[dest + 4] = i1 + 1
			idx[dest + 5] = i1
			dest += 6
	var border := PackedByteArray()
	for v: float in vs:
		for u: float in us:
			var piping := rim > 0.0 and (u <= rim + 0.0001 or u >= 1.0 - rim - 0.0001 or v <= rim + 0.0001 or v >= 1.0 - rim - 0.0001)
			border.append(int(piping))
	var grid := [us, vs, idx, border]
	_cloth_grids[key] = grid
	return grid

static var _shells := {}
func _shell(key: String, cols: int, rows: int, at: Callable, edge := Color(1, 1, 1), rim := 0.0, v_uv := false, u_uv := false) -> ArrayMesh:
	if _shells.has(key):
		return _shells[key]
	var grid := _cloth_grid(cols, rows, rim)
	var us: Array = grid[0]
	var vs: Array = grid[1]
	var idx: PackedInt32Array = grid[2]
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var colours := PackedColorArray()
	var uvs := PackedVector2Array()
	var border: PackedByteArray = grid[3]
	var count := border.size()
	verts.resize(count)
	norms.resize(count)
	colours.resize(count)
	uvs.resize(count)
	var point := 0
	var sl: float = _slope()
	var sl_sin := sin(sl)
	var sl_cos := cos(sl)
	for v: float in vs:
		for u: float in us:
			var q: Vector3 = at.call(u, v)
			var r: float = _r(q.y) + q.z
			var sn := sin(q.x)
			var cs := cos(q.x)
			verts[point] = Vector3(sn * r, q.y, cs * r)
			norms[point] = Vector3(sn * sl_cos, sl_sin, cs * sl_cos)
			uvs[point] = Vector2(1.0-u if u_uv else q.x * r, (1.0 - v) if v_uv else -q.y)
			colours[point] = edge if border[point] else Color.WHITE
			point += 1
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = colours
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_shells[key] = m
	return m

func _put_shell(m: ArrayMesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inner.add_child(mi)
	return mi

## a matt cloth material over a texture (drawn on both sides; vertex colours multiplied in, for the piping)
static func _cloth(tex: Texture2D, tint: Color, tile: Vector2, scissor := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = tint
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.uv1_scale = Vector3(1.0 / tile.x, 1.0 / tile.y, 1.0)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.6
	if scissor:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
	return m

## the shawl: from the neck over the shoulders and down to the elbows at the sides, lower behind than at the neck, the
## two ends coming down across the chest from the shoulders, crossing low in the middle and twisted into a knot there;
## an open mesh of round holes, staggered (the shirt shows through), thick yarn round them
static var _toq_tex: ImageTexture = null
static var _toq_mats := {}
func _toquilla(hex: int, pad: float, top_id := 0) -> void:
	if _toq_tex == null:
		var N := 32
		var img := Image.create(N, N, true, Image.FORMAT_RGBA8)
		for py in range(N):
			for px in range(N):
				var p := Vector2((float(px) + 0.5) / N, (float(py) + 0.5) / N)
				var d: float = 9.0
				for c in [Vector2(0.25, 0.25), Vector2(0.75, 0.75), Vector2(-0.25, 0.75), Vector2(1.25, 0.25), Vector2(0.75, -0.25), Vector2(0.25, 1.25), Vector2(-0.25, -0.25), Vector2(1.25, 1.25)]:
					d = minf(d, p.distance_to(c))
				var hole: bool = d < 0.215
				var shade: float = clampf(0.62 + 2.2 * (d - 0.215), 0.62, 1.0)       # (darker into the holes: the yarn is round)
				var bump: float = 0.92 + 0.08 * sin(float(px + py) * 1.6)             # (the twist of the stitches)
				img.set_pixel(px, py, Color(shade * bump, shade * bump, shade * bump, 0.0 if hole else 1.0))
		img.generate_mipmaps()
		_toq_tex = ImageTexture.create_from_image(img)
	if not _toq_mats.has(hex):
		_toq_mats[hex] = _cloth(_toq_tex, Parts.col(hex), Vector2(TOQUILLA_CELL, TOQUILLA_CELL), true)
	var mat: Material = _toq_mats[hex]
	var scode: int = _surf_code(top_id)
	for side in [-1.0, 1.0]:
		var extra: float = pad + (0.008 if side < 0.0 else 0.0)
		var key := "toq_%d_%d_%d_%d" % [int(round(_girth * 100.0)), int(round(extra * 1000.0)), int(side), scode]
		var at := func(u: float, v: float) -> Vector3:
			var ybot: float = lerpf(0.50, 0.71, smoothstep(0.0, 0.42, u)) if u < 0.42 else lerpf(0.71, 0.655, (u - 0.42) / 0.58)
			var y: float = lerpf(ybot, 1.0, v)
			var a0: float = -0.11 + 0.56 * clampf((y - 0.56) / 0.40, 0.0, 1.0)      # (the V open at the neck, crossed below)
			var ang: float = lerpf(a0, PI + 0.03, u)
			var drape: float = lerpf(0.02, 0.058, sin(clampf(ang, 0.0, PI)))      # (furthest out over the arms)
			var s_ang: float = side * ang
			return Vector3(s_ang, y, extra + 0.026 + (1.0 - v) * drape + _extra_surface(top_id, s_ang, y))
		_put_shell(_shell(key, 20, 12, at), mat)
	var knot_c: int = _mix(hex, 0x000000, 0.06)
	for k in range(3):                           # the knot where the ends are crossed and twisted
		var ky: float = 0.505 + 0.035 * k
		var kr: float = _r(ky) + pad + 0.06 - 0.008 * k
		var kb := _acc("ball", knot_c, Vector3((k - 1) * 0.03, ky, kr), Vector3(0.07 - 0.01 * k, 0.042, 0.04))
		kb.rotation.z = 0.5 * (1 - k)
		kb.material_override = _toq_knot(knot_c)

static var _knot_mats := {}
func _toq_knot(hex: int) -> Material:
	if not _knot_mats.has(hex):
		_knot_mats[hex] = _cloth(_toq_tex, Parts.col(hex), Vector2(TOQUILLA_CELL * 0.4, TOQUILLA_CELL * 0.4))
	return _knot_mats[hex]

## the apron: a panel in front from the knees to the bust, its straps over the shoulders, the arms out through its open
## sides, and one behind; gingham (white, the colour, and the half where the stripes cross), piped round in the colour,
## a band of flowers on dark blue under the bust and two pockets low in front, flowers along their tops
static var _ging := {}
static var _flores_tex: ImageTexture = null
func _mandil(hex: int, pad: float, top_id := 0) -> void:
	if not _ging.has(hex):
		var N := 32
		var img := Image.create(N, N, true, Image.FORMAT_RGB8)
		var c := Parts.col(hex)
		var white := Color(0.97, 0.97, 0.95)
		for py in range(N):
			for px in range(N):
				var a: bool = (px % 16) < 8
				var b: bool = (py % 16) < 8
				img.set_pixel(px, py, c if (a and b) else (white.lerp(c, 0.5) if (a or b) else white))
		img.generate_mipmaps()
		_ging[hex] = _cloth(ImageTexture.create_from_image(img), Color(1, 1, 1), Vector2.ONE * (GINGHAM_TILE*1.65 if hex==GACHITAS else GINGHAM_TILE))
	if _flores_tex == null:
		var W := 64
		var H := 16
		var img2 := Image.create(W, H, true, Image.FORMAT_RGB8)
		img2.fill(Color(0.11, 0.15, 0.33))
		var petals := [Color(0.88, 0.22, 0.22), Color(0.95, 0.76, 0.19), Color(0.94, 0.5, 0.66), Color(0.35, 0.69, 0.91)]
		for f in range(4):
			var cx: int = 8 + f * 16
			for dy in range(-6, 7):
				for dx in range(-6, 7):
					var rr: float = sqrt(float(dx * dx + dy * dy))
					var ang: float = atan2(float(dy), float(dx))
					var px: int = posmod(cx + dx, W)
					var py: int = 8 + dy
					if py < 1 or py > H - 2:
						continue
					if rr < 1.6:
						img2.set_pixel(px, py, Color(0.98, 0.85, 0.3))
					elif rr < 3.2 + 1.6 * cos(5.0 * ang):
						img2.set_pixel(px, py, petals[f])
			for lx in [cx + 7, cx + 8]:                  # (green leaves between the flowers)
				for ly in [6, 7, 9, 10]:
					img2.set_pixel(posmod(lx, W), ly, Color(0.2, 0.6, 0.3))
		img2.generate_mipmaps()
		_flores_tex = ImageTexture.create_from_image(img2)
	var ging: Material = _ging[hex]
	var edge := Parts.col(hex)
	var g100: int = int(round(_girth * 100.0))
	var flare: float = 0.07 if int(look.get("top", 0)) in [22, REBECA_VESTIDO, VESTIDO_MISA, ABRIGO] else 0.0      # (a dress's skirt flares out: over it, not through it)
	if top_id in Confeccion.DRESSES or int(look.get("bottom", 0)) in [5,6,7]:
		flare = 0.18 if top_id == 68 else 0.115
	var scode: int = _surf_code(top_id)
	var p1000: int = int(round(pad * 1000.0)) + int(round(flare * 100.0)) * 10000 + scode * 1000000
	var out := func(y: float) -> float:
		return pad + flare * pow(clampf((0.64 - y) / 0.34, 0.0, 1.0), 1.6)
	var front := func(u: float, v: float) -> Vector3:
		var ang: float = lerpf(-1.15, 1.15, u)
		var a: float = absf(ang)
		var top: float = lerpf(0.80, 0.985, smoothstep(0.30, 0.44, a))      # (the bib, and up into the straps)
		top = lerpf(top, 0.72, smoothstep(0.74, 0.92, a))                     # (the arms out through the side)
		var y: float = lerpf(0.29, top, v)
		return Vector3(ang, y, out.call(y) + 0.018 + _extra_surface(top_id, ang, y))
	var back := func(u: float, v: float) -> Vector3:
		var ang: float = lerpf(-0.95, 0.95, u)
		var a: float = absf(ang)
		var top: float = lerpf(0.87, 0.985, smoothstep(0.28, 0.40, a))
		top = lerpf(top, 0.72, smoothstep(0.66, 0.85, a))
		var y: float = lerpf(0.30, top, v)
		return Vector3(PI + ang, y, out.call(y) + 0.020 + _extra_surface(top_id, PI + ang, y))
	_put_shell(_shell("mf_%d_%d" % [g100, p1000], 28, 10, front, edge, 0.018), ging)
	_put_shell(_shell("mb_%d_%d" % [g100, p1000], 22, 10, back, edge, 0.02), ging)
	if hex == GACHITAS:
		if not _ging.has("croqueta"):
			_ging.croqueta = _cloth(preload("res://scripts/mandil_gachitas.gd").pockets(),Color.WHITE,Vector2.ONE,true)
		var pups := func(u: float, v: float) -> Vector3:
			var ang: float = lerpf(-0.88,0.88,u)
			var y: float = lerpf(0.35,0.657,v)
			return Vector3(ang,y,out.call(y)+0.029+_extra_surface(top_id,ang,y))
		_put_shell(_shell("gc_%d_%d" % [g100,p1000],24,8,pups,Color.WHITE,0.0,true,true),_ging.croqueta)
		return
	var flores: Material = _cloth(_flores_tex, Color(1, 1, 1), Vector2(0.24, 1.0)) if not _ging.has("flores") else _ging["flores"]
	_ging["flores"] = flores
	var band := func(u: float, v: float) -> Vector3:
		var ang_b: float = lerpf(-0.74, 0.74, u)
		var yb: float = lerpf(0.69, 0.745, v)
		return Vector3(ang_b, yb, pad + 0.024 + _extra_surface(top_id, ang_b, yb))
	_put_shell(_shell("mband_%d_%d" % [g100, p1000], 20, 1, band, Color(1, 1, 1), 0.0, true), flores)
	for sx in [-1.0, 1.0]:
		var pocket := func(u: float, v: float) -> Vector3:
			var ang_p: float = sx * 0.5 + lerpf(-0.2, 0.2, u)
			var y: float = lerpf(0.37, 0.52, v)
			return Vector3(ang_p, y, out.call(y) + 0.025 + _extra_surface(top_id, ang_p, y))
		_put_shell(_shell("mpk_%d_%d_%d" % [g100, p1000, int(sx)], 8, 6, pocket, edge, 0.05), ging)
		var ptop := func(u: float, v: float) -> Vector3:
			var ang_pt: float = sx * 0.5 + lerpf(-0.2, 0.2, u)
			var y: float = lerpf(0.485, 0.52, v)
			return Vector3(ang_pt, y, out.call(y) + 0.031 + _extra_surface(top_id, ang_pt, y))
		_put_shell(_shell("mpt_%d_%d_%d" % [g100, p1000, int(sx)], 6, 1, ptop, Color(1, 1, 1), 0.0, true), flores)

## The classic head of an old lady's on a Saturday (the user, 16 November 2026: "para viejos, me gustaría añadir una
## cabeza con rulos clásica de señora mayor"): her hair short and close (the "pelusilla" piece) and, over the top of
## her head, rollers of pink, blue and yellow plastic with the hair wound round them, lying across the head in rows.
## (No free model of rollers was to be found: a roller is a drum, and the game has drums.) Under a hat, the hair only.
const RULOS := 31                                # hair_style
const _RULO_SPOTS := [[0.0, 52.0], [0.0, 74.0], [180.0, 72.0], [180.0, 48.0], [180.0, 26.0], [44.0, 46.0], [-44.0, 46.0],
	[90.0, 36.0], [-90.0, 36.0], [136.0, 40.0], [-136.0, 40.0], [62.0, 70.0], [-62.0, 70.0], [118.0, 64.0], [-118.0, 64.0]]     # [bearing, elevation] in degrees
const _RULO_PLASTIC := [0xf28cb5, 0x8cc3f2, 0xf2d36b]
func _rulos(hair: int, cut: int) -> void:
	_pieza_on("pelo_rapao_ella", hair, cut)
	if cut > 0:
		return
	for i in range(_RULO_SPOTS.size()):
		var b := deg_to_rad(float(_RULO_SPOTS[i][0]))
		var el := deg_to_rad(float(_RULO_SPOTS[i][1]))
		var out := Vector3(sin(b) * cos(el), sin(el), cos(b) * cos(el))          # (from the middle of the head)
		var along := Vector3(cos(b), 0.0, -sin(b))                               # (round the head, as a roller lies)
		var side := along.cross(out)                                             # (a drum's length is its y: along the head)
		var at := Vector3(0, 1.38, 0) + out * 0.565
		var core := _acc("cyl", hair, at, Vector3.ONE)                           # the hair wound round it
		core.transform = Transform3D(Basis(side * 0.062, along * 0.17, out * 0.062), at)
		var plastic: int = _RULO_PLASTIC[i % _RULO_PLASTIC.size()]
		for e in [-1.0, 1.0]:                                                    # and the plastic showing at its two ends
			var end := _acc("cyl", plastic, at, Vector3.ONE)
			end.transform = Transform3D(Basis(side * 0.074, along * 0.028, out * 0.074), at + along * e * 0.088)

## Bald, and shaved (the user, 16 November 2026: "Añade también calvo y rasurado (zona del cabello gris semitransparente)
## como peinados"): the shaved head is the scalp where the hair would grow -- the crown, the sides, the back down to
## the nape, up to the hairline in front -- in a see-through grey, its edge fading out. Built once (_rasurado_mesh).
const CALVO := 32                               # hair_style
const RASURADO := 33
const CORTITO := 17                             # buzz cut (1-2 mm) in the hair's own colour (replaces Pelusilla, which was a clone of Tazón; 22 Nov 2026)
const CUATRO_PELOS := 34                        # four stylized cartoon strands springing from a bare crown (22 Nov 2026)
static var _rasurado_mesh: ArrayMesh
static var _cortito_mesh: ArrayMesh
static var _cortito_mats := {}
static var _cuatro_mesh: ArrayMesh
static var _barba3_mesh: ArrayMesh
static var _shave_mat: StandardMaterial3D

## A see-through grey skin over part of the head (shaved hair, three days' beard): the ball a hair's breadth out, each
## point as solid as `alpha` says for its bearing round the head (radians, 0 in front, + to the left) and elevation
## (degrees), from elevation e0 up to e1. One material for both (_shave_mat).
static func _shave_zone(alpha: Callable, e0: float, e1: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const R := 0.506
	var at := func(b: float, e: float) -> Array:
		var d := Vector3(sin(b) * cos(deg_to_rad(e)), sin(deg_to_rad(e)), cos(b) * cos(deg_to_rad(e)))
		return [Vector3(0, 1.38, 0) + d * R, d, clampf(float(alpha.call(b, e)), 0.0, 1.0)]
	const NB := 72
	const DE := 3.0
	for i in range(NB):
		var b0 := TAU * i / NB - PI
		var b1 := TAU * (i + 1) / NB - PI
		var e := e0
		while e < e1:
			var ee := minf(e1, e + DE)
			var q: Array = [at.call(b0, e), at.call(b1, e), at.call(b1, ee), at.call(b0, ee)]
			if q[0][2] + q[1][2] + q[2][2] + q[3][2] > 0.0:
				for k in [0, 2, 1, 0, 3, 2]:
					st.set_normal(q[k][1])
					st.set_color(Color(1, 1, 1, q[k][2]))
					st.add_vertex(q[k][0])
			e = ee
	if _shave_mat == null:
		_shave_mat = StandardMaterial3D.new()
		_shave_mat.albedo_color = Color(0.26, 0.27, 0.29, 0.62)      # grey, see-through: the skin shows under it
		_shave_mat.vertex_color_use_as_albedo = true
		_shave_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_shave_mat.roughness = 1.0
		_shave_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return st.commit()

## (in the beard's colour: the user, 16 Nov 2026) where a beard grows on our faces: the jaw and the chin from ear to ear, over the lip, never up on the cheeks (their
## blush is at about 40 degrees round and 13 down); its edge fading out
static var _barba3_mats := {}
func _barba3(hex: int) -> void:
	if _barba3_mesh == null:
		const FADE := 8.5
		_barba3_mesh = _shave_zone(func(b: float, e: float) -> float:
			var side: float = absf(b)                                   # 0 in front, PI/2 at the ears
			var top: float = lerpf(-11.0, -22.0, smoothstep(0.0, 0.72, side)) + 16.0 * smoothstep(0.82, 1.38, side)      # up to under the nose, below the blush, softening into sideburns
			var a_top: float = 1.0 - smoothstep(top - FADE, top, e)
			var a_side: float = 1.0 - smoothstep(1.36, 1.72, side)         # softer profile taper (not a hard vertical block)
			return a_top * a_side, -75.0, 12.0)
	var mi := MeshInstance3D.new()
	mi.mesh = Silhouette.cheeks(_barba3_mesh) if physique==Silhouette.TERNESCO else _barba3_mesh
	if not _barba3_mats.has(hex):                  # (in the beard's colour: the hair's, see-through)
		var m := _shave_mat.duplicate() as StandardMaterial3D
		m.albedo_color = Color(Parts.col(hex), 0.55)
		_barba3_mats[hex] = m
	mi.material_override = _barba3_mats[hex]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

func _rasurado(hair: int) -> void:
	if _rasurado_mesh == null:
		const FADE := 7.0                            # degrees over which its edge fades out
		_rasurado_mesh = _shave_zone(func(b: float, e: float) -> float:
			var lowest: float = lerpf(-20.0, 36.0, pow((1.0 + cos(b)) / 2.0, 1.3))     # how far down the hair grows (1 in front, 0 behind)
			return smoothstep(lowest, lowest + FADE, e), -30.0, 90.0)
	var mi := MeshInstance3D.new()
	mi.mesh = _rasurado_mesh
	mi.material_override = _shave_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

## Buzz cut (1-2 mm) flush against the skull, in the hair's own colour (22 Nov 2026: "Cortito"): richer and more covered
## than Rasurao (which is a faint grey shave shadow), with a real hairline and subtle sideburns, and zero helmet bulk.
func _cortito(hex: int) -> void:
	if _cortito_mesh == null:
		const FADE := 5.0
		_cortito_mesh = _shave_zone(func(b: float, e: float) -> float:
			var side := absf(b)                                          # 0 front, PI/2 sides, PI back
			var base: float = lerpf(-18.0, 30.0, pow((1.0 + cos(b)) / 2.0, 1.5))
			# subtle sideburn dip around the temples (~65..95 deg)
			var burn := 14.0 * exp(-pow((side - 1.38) / 0.24, 2.0))
			var lowest := base - burn
			return smoothstep(lowest, lowest + FADE, e), -30.0, 90.0)
	if not _cortito_mats.has(hex):
		var m := _shave_mat.duplicate() as StandardMaterial3D
		m.albedo_color = Color(Parts.col(hex), 0.86)
		_cortito_mats[hex] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _cortito_mesh
	mi.material_override = _cortito_mats[hex]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

## Four stylized low-poly hair strands arching out of an otherwise bare crown (22 Nov 2026: "Cuatro pelos").
## Built once as tapered curved tubes so the silhouette and screen-space outlines stay crisp from every angle.
static func _add_strand(st: SurfaceTool, pts: Array, r0: float, r1: float, sides := 6) -> void:
	var n := pts.size()
	var rings: Array = []
	for i in range(n):
		var p: Vector3 = pts[i]
		var tang: Vector3
		if i == 0:
			tang = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			tang = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			tang = (pts[i + 1] - pts[i - 1]).normalized()
		var ref := Vector3.RIGHT if absf(tang.dot(Vector3.RIGHT)) < 0.85 else Vector3.FORWARD
		var u := tang.cross(ref).normalized()
		var v := tang.cross(u).normalized()
		var t := float(i) / float(n - 1)
		var rad := lerpf(r0, r1, t * t)
		var ring: Array = []
		for k in range(sides):
			var a := TAU * float(k) / float(sides)
			var dir := u * cos(a) + v * sin(a)
			ring.append([p + dir * rad, dir])
		rings.append(ring)
	for i in range(n - 1):
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in range(sides):
			var kn := (k + 1) % sides
			for q in [a[k], b[k], b[kn], a[k], b[kn], a[kn]]:
				st.set_normal(q[1])
				st.add_vertex(q[0])
	# close tip
	var tip: Vector3 = pts[n - 1]
	var tn: Vector3 = ((pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)).normalized()
	var last: Array = rings[n - 1]
	for k in range(sides):
		var kn := (k + 1) % sides
		st.set_normal(last[k][1]); st.add_vertex(last[k][0])
		st.set_normal(tn); st.add_vertex(tip + tn * r1 * 0.6)
		st.set_normal(last[kn][1]); st.add_vertex(last[kn][0])

func _cuatro_pelos(hex: int, cut: int) -> void:
	if cut > 0:                                      # hidden cleanly under any hat
		return
	if _cuatro_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# 4 playful curved arcs springing from the top of the R=0.50 skull (centered at (0, 1.38, 0), face +z)
		_add_strand(st, [
			Vector3(-0.04, 1.855, 0.06), Vector3(-0.08, 1.955, 0.13),
			Vector3(-0.16, 1.985, 0.21), Vector3(-0.22, 1.935, 0.26), Vector3(-0.24, 1.875, 0.275)
		], 0.023, 0.008)
		_add_strand(st, [
			Vector3(0.01, 1.86, 0.01), Vector3(0.04, 1.99, 0.06),
			Vector3(0.11, 2.045, 0.13), Vector3(0.165, 2.01, 0.18), Vector3(0.185, 1.95, 0.195)
		], 0.025, 0.008)
		_add_strand(st, [
			Vector3(0.07, 1.855, -0.03), Vector3(0.145, 1.94, -0.01),
			Vector3(0.23, 1.96, 0.01), Vector3(0.285, 1.905, 0.02), Vector3(0.30, 1.845, 0.025)
		], 0.022, 0.007)
		_add_strand(st, [
			Vector3(-0.02, 1.85, -0.08), Vector3(-0.055, 1.955, -0.155),
			Vector3(-0.105, 1.985, -0.225), Vector3(-0.145, 1.93, -0.27), Vector3(-0.16, 1.87, -0.285)
		], 0.022, 0.007)
		_cuatro_mesh = st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = _cuatro_mesh
	mi.material_override = Parts.mat(hex)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

## The sides and back cut short and faded, under a quiff (the user's photo, 17 Nov 2026): the same zone as the shaved
## head, but in the hair's colour, thin at the bottom and thicker going up, where the quiff takes over.
static var _degradado_mesh: ArrayMesh
static var _degradado_mats := {}
func _degradado(hex: int) -> void:
	if _degradado_mesh == null:
		const FADE := 6.0
		_degradado_mesh = _shave_zone(func(b: float, e: float) -> float:
			var lowest: float = lerpf(-20.0, 36.0, pow((1.0 + cos(b)) / 2.0, 2.2))      # (lower down the temples than the shaved head's: short hair there too)
			return smoothstep(lowest, lowest + FADE, e) * lerpf(0.55, 1.0, smoothstep(lowest, lowest + 22.0, e)), -30.0, 90.0)
	if not _degradado_mats.has(hex):
		var m := _shave_mat.duplicate() as StandardMaterial3D
		m.albedo_color = Color(Parts.col(hex), 0.92)
		_degradado_mats[hex] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _degradado_mesh
	mi.material_override = _degradado_mats[hex]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

# ---------------- hair ----------------
# The old 0.495-radius hair ball sat inside the 0.50-radius skull.
# Follow the head from a parted fringe down past the temples to the nape.
# Keep the edge tucked under the brim, with just the front showing in a scarf.
static var _under_hat_meshes := {}

static func _under_hat_mesh(fit: String) -> ArrayMesh:
	if _under_hat_meshes.has(fit):
		return _under_hat_meshes[fit]
	var scarf := fit=="scarf"
	var lining := fit=="lining"
	var upper := 0.46 if fit in ["high","lining","backwards"] else (0.30 if fit in ["wool","panama"] else 0.236)
	var radius := 0.511 if scarf or lining else 0.522
	var steps := 44
	if scarf: upper = radius
	var rows := 11 if scarf else 7
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in steps+1:
		var a := lerpf(-PI,PI,float(i)/steps)
		var side := absf(a)
		var fringe := 0.274+0.033*cos(5.0*a-1.0)-0.02*sin(8.0*a)
		var low := lerpf(fringe,-0.01,smoothstep(0.65,1.35,side))
		low -= 0.085*exp(-pow((side-1.26)/0.14,2.0))
		low = lerpf(low,-0.24+0.012*cos(10*a),smoothstep(1.47,2.56,side))
		# The backwards cap has an opening above the strap.
		if fit=="backwards": low = minf(low,0.192)
		if fit=="panama":
			low = lerpf(0.344,low,smoothstep(0.78,1.18,side))
		# The imported cuts have open edges between locks. Keep a thin layer
		# inside the hairstyle, clear of the eyebrows, ears and nape.
		if scarf:
			low = lerpf(low,-.262+.015*cos(8*a),smoothstep(1.34,2.1,side))
		if lining:
			low = lerpf(0.211+0.006*cos(5*a),0.018,smoothstep(0.30,1.56,side))
		low = minf(low,upper-0.01)
		# A little volume over the ears hides the ends of the glasses' arms.
		var temple := 0.0 if scarf or lining else 0.02*exp(-pow((side-1.54)/0.28,2.0))
		for j in rows+1:
			var t := clampf(float(j-1)/(rows-1 if scarf else rows-2),0,1)
			var r := 0.478 if j==0 or (j==rows and not scarf) else radius+temple*(1.0-t*t)
			var y := lerpf(low,upper,t)
			if lining or scarf:
				# Equal angular spacing keeps even the uppermost faces outside the skull.
				y = radius*sin(lerpf(asin(low/radius),asin(upper/radius),t))
			var w := sqrt(maxf(0,r*r-y*y))
			var v := Vector3(w*sin(a),y,w*cos(a))
			st.set_normal(v.normalized())
			st.add_vertex(Vector3.UP*1.38+v)
			if i>0 and j>0:
				var p := i*(rows+1)+j
				for index in [p-rows-2,p,p-1,p-rows-2,p-rows-1,p]:
					st.add_index(index)
	var mesh := st.commit()
	_under_hat_meshes[fit] = mesh
	return mesh

func _under_hat(hair: int, cut: int, lining := false) -> void:
	var hat := String(look.get("hat",""))
	var fit := "cap"
	if lining:
		fit = "lining"
	elif cut==3:
		fit = "scarf"
	elif hat=="panama":
		fit = "panama"
	elif hat=="beisbol_atras":
		fit = "backwards"
	elif hat in ["beret","tricorn","tophat","chef","copa"]:
		fit = "high"
	elif cut==2 or hat in ["visera","cinta"]:
		fit = "wool"
	var locks := MeshInstance3D.new()
	locks.mesh = _under_hat_mesh(fit)
	if physique==Silhouette.TERNESCO:
		locks.mesh = Silhouette.cheeks(locks.mesh)
	locks.material_override = Parts.mat(hair)
	neck.add_child(locks)

## Custom short/men's hairstyles (tools/creador/pelos_cortos.py): [asset_name, has_degradado_sides].
## Faded styles draw _degradado(hair) on the sides and hide the top mesh under any hat; full-cap styles swap to gorro/gorro_alto.
const PELOS_CORTOS := {
	36: ["pelo_pincho", true],
	37: ["pelo_patras", false],
	38: ["pelo_brocoli", true],
	39: ["pelo_alborotao", false],
	40: ["pelo_entradas", false],
	41: ["pelo_monito", true],
	42: ["pelo_flequillo_lao", false],
	43: ["pelo_cepillo", true],
	44: ["pelo_raya_medio", false],
	45: ["pelo_rastas_cortas", true],
}

func _hair(style: int, hair: int, skin: int, cut: int) -> void:
	if style in [46,47,48,49,50,51] and cut<3:
		Rasgos.hair(self,style,hair,cut)
		return
	if cut >= 3:
		# Keep bulky styles and knots inside the cloth. Never fill a shaved or bald forehead.
		if style not in [3,6,8,10,14,40,47,48,CALVO,RASURADO,CORTITO,CUATRO_PELOS] and not (PELOS_CORTOS.has(style) and PELOS_CORTOS[style][1]):
			_under_hat(hair,cut)
		return
	if style==Peinados.RAPADO_NUDO:
		if cut==0 or look.get("hat","") in ["visera","cinta"]:
			_rapado_con_nudo(hair)
		else:
			_under_hat(hair,cut)
		return
	if style>=Peinados.MONO_BAJO and style<=Peinados.PUNTAS:
		Peinados.hair(self,style,hair,cut)
		return
	var hatted := cut > 0
	if style == CALVO:                      # nothing on top at all
		return
	if style == RASURADO:
		_rasurado(hair)
		return
	if style == CORTITO:
		_cortito(hair)
		return
	if style == CUATRO_PELOS:
		_cuatro_pelos(hair, cut)
		return
	if style == RULOS or (style>=FIRST_PELO and style<FIRST_PELO+PELOS.size()):
		# Keep the original locks and tails. A flat dome used to leave a strip
		# of skin between their cut edges and the brim, especially on the sides.
		if hatted: _under_hat(hair,cut,true)
		var pcut := 1 if cut==2 and look.get("hat","")!="beret" else cut
		if style==RULOS: _rulos(hair,pcut)
		else: _pieza_on(PELOS[style-FIRST_PELO],hair,pcut)
		return
	if style == MATA:
		_mata(hair, cut)
		return
	var default_fade: int = 0x9a968f if int(look.get("canas", 0)) == 4 else hair
	var fade_hex: int = int(look.get("fade_color", default_fade))
	if PELOS_CORTOS.has(style):
		var spec: Array = PELOS_CORTOS[style]
		if bool(spec[1]):
			_degradado(fade_hex)
		if not bool(spec[1]) or not hatted:
			# The high variant follows the scalp right up to the crown, including
			# the receding hairline. A visor or band leaves that part visible.
			var high: bool = look.get("hat","") in ["visera","cinta"]
			_pieza_on(String(spec[0]), hair, 2 if high else cut)
		return
	if style >= FIRST_PELO: return
	if style == 3:                          # shaved close, the scalp showing through. The creator no longer offers it (the user, 17 Nov 2026: it cuts
		if hatted:
			_cortito(_mix(hair, skin, 0.35))
		else:
			_add("ball", _mix(hair, skin, 0.35), Vector3(0, 1.53, -0.05), Vector3(0.506, 0.37, 0.506))      # through the head; Rasurao instead), but the neighbours who wear it keep it
	elif style == 6:
		_rasurado(hair)                     # shaved close on the sides (the see-through grey, as the shaved head)
	elif style == 10:
		_add("ball", hair, Vector3(0, 1.34, -0.1), Vector3(0.515, 0.22, 0.48))             # only round the back and sides
	elif style == 8:                        # quiff: the top combed up from the forehead and back, the sides faded (it was a ball over the forehead
		_degradado(fade_hex)                # till the user, 17 Nov 2026, showed a photo: "debería ser algo como la foto"; tools/creador/tupe.py)
		if not hatted:
			_pieza_on("pelo_tupe", hair)
	elif style != 4 or hatted:
		if hatted:
			_under_hat(hair,cut)
		else:
			_add("ball", hair, Vector3(0, 1.5, -0.06), Vector3(0.5, 0.42, 0.5))            # the ordinary head of hair
			_add("dome", hair, Vector3(0, 1.665, 0.0), Vector3(0.43, 0.232, 0.43))      # ...and over the crown and the top of the forehead
	match style:
		1:      # bun (bigger: the user, 17 Nov 2026); none under a kerchief or a cap, it is tucked under the cloth (it came
			if not hatted:                  # through Josefa's kerchief, even low on the nape: the user, 23 Nov 2026, "el moño le clippea el pañuelo")
				_add("ball", hair, Vector3(0, 1.76, -0.46), Vector3(0.27, 0.25, 0.27))
		2:      # long, down to the shoulders
			_add("ball", hair, Vector3(0, 1.22, -0.235), Vector3(0.5, 0.52, 0.35))
		4:      # afro (0.0.22: scaled closer to the head and centered so it no longer dwarfs the body)
			if hatted:
				for sx in [-1.0, 1.0]:
					_add("ball", hair, Vector3(sx * 0.41, 1.34, -0.14), Vector3(0.23, 0.23, 0.28))
				_add("ball", hair, Vector3(0, 1.33, -0.39), Vector3(0.42, 0.24, 0.25))
			else:
				_add("ball", hair, Vector3(0, 1.56, -0.08), Vector3(0.6, 0.54, 0.56))
				_add("ball", hair, Vector3(0, 1.77, 0.12), Vector3(0.38, 0.18, 0.26))
		5:      # ponytail
			_add("ball", hair, Vector3(0, 1.62, -0.5), Vector3.ONE * 0.1)
			_add("ball", hair, Vector3(0, 1.32, -0.6), Vector3(0.12, 0.32, 0.12))
		6:      # mohawk: spikes, each pointing out from the head (pointed, not round: the user, 17 Nov 2026)
			if not hatted:
				for k in range(6):
					var a := -0.75 + k * 0.42
					var spike := _add("cone", hair, Vector3(0, 1.4 + cos(a) * 0.62, -sin(a) * 0.62), Vector3(0.06, 0.34, 0.14))
					spike.rotation.x = -a
		7:      # pigtails (0.0.22: seated closer against the temples with ties sitting cleanly on the join)
			for sx in [-1.0, 1.0]:
				var pig := _add("ball", hair, Vector3(sx * 0.47, 1.35, -0.1), Vector3(0.14, 0.24, 0.15))
				pig.rotation.z = sx * 0.18
				_acc("ball", 0xd23b3b, Vector3(sx * 0.45, 1.54, -0.1), Vector3.ONE * 0.055)
		9:      # bob
			_add("ball", hair, Vector3(0, 1.33, -0.155), Vector3(0.53, 0.39, 0.42))
		11:     # curls (0.0.22: tighter, overlapping puffs seated closer to the skull for a cohesive silhouette)
			for i in range(13):
				var phi := i * 2.39996 + 0.45
				var el := 0.22 + (i % 4) * 0.28
				var at := Vector3(cos(el) * sin(phi), sin(el), cos(el) * cos(phi)) * 0.44
				if (at.z > 0.2 and at.y < 0.32) or (hatted and at.y > 0.14):
					continue                         # not over the face, not through the hat
				_add("ball", hair, Vector3(0, 1.42, -0.04) + at, Vector3.ONE * 0.165)
		12:     # a plait down the back (0.0.22: slightly tighter bead overlap for a continuous braid silhouette)
			for k in range(4):
				_add("ball", hair, Vector3(0, 1.34 - k * 0.165, -0.49 + k * k * 0.004), Vector3.ONE * (0.135 - k * 0.01))
			_acc("ball", 0xd23b3b, Vector3(0, 0.74, -0.46), Vector3.ONE * 0.05)

static var _happy_eye_mesh: ArrayMesh
static var _blink_mesh: ArrayMesh
static var _sliced_eye_cache := {}
const _EYE_PIVOT_Y := 1.416

## Cached D-shaped ellipsoid sliced cleanly along `ny <= cut_y + slope * nx`, eliminating any skin-box masking
## artifact under screen-space ink outlines while keeping the signature forward-facing 3D relief.
static func _sliced_ellipsoid(rx: float, ry: float, rz: float, cut_y: float, slope: float) -> ArrayMesh:
	var key := "%d_%d_%d_%d_%d" % [int(round(rx * 1000.0)), int(round(ry * 1000.0)), int(round(rz * 1000.0)), int(round(cut_y * 1000.0)), int(round(slope * 1000.0))]
	if _sliced_eye_cache.has(key):
		return _sliced_eye_cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS := 10
	const SEGS := 20
	var grid: Array = []
	for r in range(RINGS + 1):
		var phi: float = -PI * 0.5 + PI * float(r) / float(RINGS)
		var row: Array = []
		for s in range(SEGS + 1):
			var th: float = TAU * float(s) / float(SEGS)
			var nx: float = cos(phi) * cos(th)
			var ny: float = sin(phi)
			var nz: float = cos(phi) * sin(th)
			var lim: float = cut_y + slope * nx
			var cy: float = minf(ny, lim)
			var p := Vector3(nx * rx, cy * ry, nz * rz)
			var nrm := Vector3(nx / maxf(rx, 0.001), (1.0 if ny > lim else ny) / maxf(ry, 0.001), nz / maxf(rz, 0.001)).normalized()
			row.append([p, nrm])
		grid.append(row)
	for r in range(RINGS):
		for s in range(SEGS):
			var a: Array = grid[r][s]
			var b: Array = grid[r][s + 1]
			var c: Array = grid[r + 1][s + 1]
			var d: Array = grid[r + 1][s]
			for v in [a, b, c, a, c, d]:
				st.set_normal(v[1]); st.add_vertex(v[0])
	var mesh := st.commit()
	_sliced_eye_cache[key] = mesh
	return mesh

func _eacc(kind: String, hex: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
	var m := Parts.part(kind, hex, pos - Vector3(0.0, _EYE_PIVOT_Y, 0.0), scl)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eyes_open.add_child(m)
	return m

func _eye_part(mesh: ArrayMesh, hex: int, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = Parts.mat(hex)
	mi.position = pos - Vector3(0.0, _EYE_PIVOT_Y, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eyes_open.add_child(mi)
	return mi

## Eyes (0 normal · 1 big · 2 siesta · 3 almond · 4 button · 5 happy · 6 droopy · 7 sparkly · 8 sly)
## and eyelashes (0 none · 1 fine · 2 doll's · 3 winged liner). Keeps the signature forward-facing toy relief,
## wires organic blinking (_eyes_open / _eyes_closed), and returns the effective eye half-height for eyebrows.
func _eyes(kind: int, eye_c: int, lashes: int, skin: int, already_built := false) -> float:
	_eyes_open = null
	_eyes_closed = null
	_eyes_glad = null
	_blink_t = -1.0
	if kind == 5:                                # joyful closed smiling arches (^ ^): already closed, never blinks
		_beard_mesh_on(_happy_arches(), 0x17110d)
		if lashes > 0:
			for sx in [-1.0, 1.0]:
				_add_lashes(sx, sx * 0.17, 1.405, 0.082, 0.032, lashes, 0.0, false)
		return 0.084

	_eyes_open = Node3D.new()
	_eyes_open.position = Vector3(0.0, _EYE_PIVOT_Y, 0.0)
	neck.add_child(_eyes_open)

	_eyes_closed = Node3D.new()
	_eyes_closed.visible = false
	neck.add_child(_eyes_closed)
	if _blink_mesh == null:                      # relaxed curved closed eyelids for natural mid-blink frames
		var bst := SurfaceTool.new()
		bst.begin(Mesh.PRIMITIVE_TRIANGLES)
		for sx in [-1.0, 1.0]:
			var bpts: Array = []
			var brx: Array = []
			var bry: Array = []
			for i in range(9):
				var t: float = -1.0 + 2.0 * float(i) / 8.0
				var b: float = sx * (0.34 + t * 0.17)
				var e_deg: float = 4.6 - 2.6 * (1.0 - t * t)
				bpts.append(_head_pt(b, e_deg, 0.512))
				var tap: float = 1.0 - 0.22 * t * t
				brx.append(0.019 * tap)
				bry.append(0.018 * tap)
			_add_face_tube(bst, bpts, brx, bry, false, 8)
		_blink_mesh = bst.commit()
	var bmi := MeshInstance3D.new()
	bmi.mesh = _blink_mesh
	bmi.material_override = Parts.mat(0x17110d)
	bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eyes_closed.add_child(bmi)

	var ew := 0.080
	var eh := 0.098
	var brow_eh := 0.098
	var ey := 1.420
	var eye_tilt := 0.0
	var gaze_x := 0.0
	match kind:
		1:                                       # Ojazos (big adorable eyes)
			ew = 0.100; eh = 0.125; brow_eh = 0.125
		2:                                       # De siesta (clean D-shaped half-closed relaxed eye, zero skin box)
			ew = 0.086; eh = 0.086; brow_eh = 0.072; ey = 1.414
		3:                                       # Rasgaos (sleek tilted almond eye)
			ew = 0.094; eh = 0.062; brow_eh = 0.082; ey = 1.422; eye_tilt = 0.25
		4:                                       # De botón (classic plush/AC glossy dark button eyes)
			ew = 0.068; eh = 0.074; brow_eh = 0.086; ey = 1.418
		6:                                       # Cansaos (clean droopy outer-sloping D-shaped eye + subtle shadow)
			ew = 0.084; eh = 0.088; brow_eh = 0.076; ey = 1.414
		7:                                       # Brillantes (sparkly expressive anime eyes)
			ew = 0.098; eh = 0.120; brow_eh = 0.120; ey = 1.420
		8:                                       # De listo (clean flat-top D-shaped eye + sly side-eye)
			ew = 0.088; eh = 0.086; brow_eh = 0.078; ey = 1.416; gaze_x = 0.024
		9:
			brow_eh = 0.125
		10: # startled, with plenty of white round the iris
			ew = 0.098; eh = 0.101; brow_eh = 0.119
		11: # tiny, round ink dots
			ew = 0.043; eh = 0.044; brow_eh = 0.069
		12: # lids angled down towards the bridge
			ew = 0.092; eh = 0.084; brow_eh = 0.085; ey = 1.426
		13: # narrow, slightly drooping outer corners
			ew = 0.090; eh = 0.045; brow_eh = 0.071; eye_tilt = -0.13
	if already_built:
		return brow_eh

	for sx in [-1.0, 1.0]:
		var ex: float = sx * 0.17
		var tilt: float = sx * eye_tilt
		if kind == 11:
			_eacc("ball",0x17110d,Vector3(ex,ey,0.463),Vector3(ew+0.006,eh+0.006,0.023)).rotation.y = sx*0.35
			_eacc("ball",eye_c,Vector3(ex,ey,0.475),Vector3(ew*0.85,eh*0.85,0.018)).rotation.y = sx*0.35
			_eacc("ball",0xffffff,Vector3(ex+0.010,ey+0.013,0.492),Vector3.ONE*0.011)
			if lashes>0: _add_lashes(sx,ex,ey,ew,eh,lashes,0.0,true)
			continue
		if kind == 9:                            # Simple ink ovals, flush against the face.
			_eacc("ball",eye_c,Vector3(sx*0.178,1.409,0.465),Vector3(0.048,0.078,0.022)).rotation.y = sx*0.36
			if lashes>0:
				_add_lashes(sx,sx*0.178,1.409,0.048,0.078,lashes,0.0,true)
			continue
		if kind == 4:                            # glossy dark button eye with subtle colour rim & dual highlights
			_eacc("ball", 0x17110d, Vector3(ex, ey, 0.464), Vector3(ew, eh, 0.044))
			_eacc("ball", eye_c, Vector3(ex, ey - 0.002, 0.482), Vector3(ew * 0.74, eh * 0.74, 0.030))
			_eacc("ball", 0x0c0908, Vector3(ex, ey - 0.002, 0.494), Vector3(ew * 0.50, eh * 0.50, 0.022))
			_eacc("ball", 0xffffff, Vector3(ex + 0.020, ey + 0.022, 0.504), Vector3.ONE * 0.020)
			_eacc("ball", 0xffffff, Vector3(ex - 0.017, ey - 0.019, 0.503), Vector3.ONE * 0.009)
		elif kind in [2, 6, 8, 12]:                  # D-shaped sliced eyelids (no protruding skin box!)
			var cut_y: float = 0.12 if kind == 2 else (0.16 if kind == 6 else 0.24)
			var slope: float = -float(sx) * 0.34 if kind == 6 else 0.0
			if kind==12: slope = sx*0.46
			_eye_part(_sliced_ellipsoid(ew + 0.017, eh + 0.017, 0.040, cut_y + 0.10, slope), 0x17110d, Vector3(ex, ey, 0.446))
			_eye_part(_sliced_ellipsoid(ew, eh, 0.045, cut_y, slope), 0xffffff, Vector3(ex, ey, 0.456))
			var ir_x: float = ew * 0.64
			var ir_y: float = eh * 0.64
			var iy: float = ey - 0.014
			var ix: float = ex + gaze_x
			var ir_cut: float = (ey + cut_y * eh - iy) / ir_y
			_eye_part(_sliced_ellipsoid(ir_x, ir_y, 0.030, ir_cut, slope), eye_c, Vector3(ix, iy, 0.478))
			_eye_part(_sliced_ellipsoid(ir_x * 0.52, ir_y * 0.52, 0.020, ir_cut / 0.52, slope), 0x0c0908, Vector3(ix, iy, 0.492))
			var gy: float = minf(iy + ir_y * 0.32, ey + cut_y * eh - 0.016)
			_eacc("ball", 0xffffff, Vector3(ix + 0.018, gy, 0.502), Vector3.ONE * 0.013)
			# Crisp dark upper lid crease right along the sliced top edge
			var bar := _eacc("box", 0x17110d, Vector3(ex, ey + (cut_y + 0.04) * eh, 0.492), Vector3(ew * 2.15, 0.020, 0.022))
			bar.rotation.z = atan(slope * eh / ew)
			if kind == 6 and int(look.get("bags",0))==0:  # subtle soft under-eye shadow stays fixed on cheek during blinks
				var bag := _acc("ball", _mix(skin, 0x8a5c4a, 0.24), Vector3(ex, ey - eh - 0.016, 0.456), Vector3(ew * 0.78, 0.014, 0.012))
				bag.rotation.z = -sx * 0.10
		else:
			var out_m := _eacc("ball", 0x17110d, Vector3(ex, ey, 0.446), Vector3(ew + 0.017, eh + 0.017, 0.040))
			var wh_m := _eacc("ball", 0xffffff, Vector3(ex, ey, 0.456), Vector3(ew, eh, 0.045))
			if tilt != 0.0:
				out_m.rotation.z = tilt
				wh_m.rotation.z = tilt
			var ir_x: float = ew * (0.72 if kind == 7 else 0.68)
			var ir_y: float = minf(eh * (0.72 if kind == 7 else 0.68), ir_x * 1.12)
			if kind==10:
				ir_x = 0.039
				ir_y = 0.041
			var iy: float = ey - 0.005
			var ix: float = ex + gaze_x
			_eacc("ball", eye_c, Vector3(ix, iy, 0.478), Vector3(ir_x, ir_y, 0.030))
			if kind == 7:                        # bright anime lower-iris sheen crescent
				_eacc("ball", _mix(eye_c, 0xffffff, 0.48), Vector3(ix, iy - ir_y * 0.34, 0.488), Vector3(ir_x * 0.68, ir_y * 0.36, 0.020))
			_eacc("ball", 0x0c0908, Vector3(ix, iy, 0.492), Vector3(ir_x * 0.52, ir_y * 0.52, 0.020))
			if kind == 7:                        # triple sparkly highlights
				_eacc("ball", 0xffffff, Vector3(ix + 0.024, iy + ir_y * 0.42, 0.503), Vector3(0.023, 0.026, 0.014))
				_eacc("ball", 0xffffff, Vector3(ix - 0.022, iy - ir_y * 0.36, 0.502), Vector3.ONE * 0.013)
				_eacc("ball", 0xffffff, Vector3(ix - 0.016, iy + ir_y * 0.48, 0.502), Vector3.ONE * 0.009)
			else:                                # lively double catchlight
				var g_sz: float = 0.018 if kind == 1 else 0.014
				_eacc("ball", 0xffffff, Vector3(ix + 0.020, iy + ir_y * 0.38, 0.502), Vector3.ONE * g_sz)
				_eacc("ball", 0xffffff, Vector3(ix - 0.016, iy - ir_y * 0.34, 0.501), Vector3.ONE * (g_sz * 0.48))
		if lashes > 0:
			var lash_y := ey + (0.014 if kind == 2 else (0.016 if kind == 6 else (0.024 if kind == 8 else 0.0)))
			if kind==12: lash_y = ey+0.052
			var lash_eh := 0.012 if kind in [2, 6, 8, 12] else eh
			_add_lashes(sx, ex, lash_y, ew, lash_eh, lashes, tilt, true)
	return brow_eh

## Eyelashes fanning gracefully along the outer upper corner of the eye (never poking up into the eyebrows).
## 1 fine · 2 doll's (lush fan) · 3 winged cat-eye eyeliner
func _add_lashes(sx: float, ex: float, ey: float, ew: float, eh: float, lashes: int, tilt: float, on_open := true) -> void:
	var put := func(pos: Vector3, scl: Vector3) -> MeshInstance3D:
		return _eacc("box", 0x17110d, pos, scl) if on_open else _acc("box", 0x17110d, pos, scl)
	if lashes == 3:                              # sleek winged cat-eye eyeliner flick at the outer corner
		var wx: float = ex + sx * (ew + 0.024)
		var wy: float = ey + eh * 0.28 + (0.012 if tilt != 0.0 else 0.0)
		var w1: MeshInstance3D = put.call(Vector3(wx, wy, 0.472), Vector3(0.058, 0.022, 0.016))
		w1.rotation.z = sx * 0.34
		var w2: MeshInstance3D = put.call(Vector3(wx + sx * 0.020, wy + 0.012, 0.470), Vector3(0.036, 0.013, 0.014))
		w2.rotation.z = sx * 0.52
		return
	var degs: Array = [42.0, 20.0, -2.0] if lashes == 1 else [54.0, 34.0, 14.0, -6.0]
	var l_len: float = 0.034 if lashes == 1 else 0.048
	var l_w: float = 0.010 if lashes == 1 else 0.014
	for d in degs:
		var ang: float = deg_to_rad(float(d)) + tilt * 0.5
		var bx: float = ex + sx * (cos(ang) * (ew + 0.010))
		var by: float = ey + sin(ang) * (eh + 0.010)
		var dx: float = sx * cos(ang) * (l_len * 0.48)
		var dy: float = sin(ang) * (l_len * 0.48)
		var stroke: MeshInstance3D = put.call(Vector3(bx + dx, by + dy, 0.468), Vector3(l_len, l_w, 0.012))
		stroke.rotation.z = sx * ang

## Organic, non-periodic human blink interval: skewed distribution (mostly 1.7–4.6 s, occasional long gazes up to
## 8.2 s or quick blinks down to 0.65 s). Double-blinks are handled separately inside _blink_tick().
static func _next_blink_gap() -> float:
	var r := randf()
	if r < 0.08:
		return randf_range(0.65, 1.55)
	if r < 0.78:
		return randf_range(1.70, 4.60)
	return randf_range(4.60, 8.20)

var _blink_height := 1.0

## Sets blink closure directly (0.0 open .. 1.0 fully closed). Used by _blink_tick() and visual tests.
func set_blink(amount: float) -> void:
	if _eyes_open == null or _eyes_closed == null:
		return
	if _eyes_glad != null and _eyes_glad.visible:
		return                                   # (glad: they stay so)
	if amount <= 0.0:
		if not _eyes_open.visible:
			_eyes_open.visible = true
		if not is_equal_approx(_eyes_open.scale.y,_blink_height):
			_eyes_open.scale.y = _blink_height
		if _eyes_closed.visible:
			_eyes_closed.visible = false
	elif amount >= 0.72:
		if _eyes_open.visible:
			_eyes_open.visible = false
		if not _eyes_closed.visible:
			_eyes_closed.visible = true
	else:
		if not _eyes_open.visible:
			_eyes_open.visible = true
		_eyes_open.scale.y = _blink_height*lerpf(1.0, 0.14, amount / 0.72)
		if _eyes_closed.visible:
			_eyes_closed.visible = false

## The joyful arches of the eyes of kind 5 (^ ^): one mesh for everybody who has them.
static func _happy_arches() -> ArrayMesh:
	if _happy_eye_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for sx in [-1.0, 1.0]:
			var pts: Array = []
			var rx: Array = []
			var ry: Array = []
			for i in range(9):
				var t: float = -1.0 + 2.0 * float(i) / 8.0
				var b: float = sx * (0.34 + t * 0.165)
				var e_deg: float = 2.5 + 7.5 * (1.0 - t * t)
				pts.append(_head_pt(b, e_deg, 0.510))
				var tap: float = 1.0 - 0.25 * t * t
				rx.append(0.021 * tap)
				ry.append(0.020 * tap)
			_add_face_tube(st, pts, rx, ry, false, 8)
		_happy_eye_mesh = st.commit()
	return _happy_eye_mesh

## Glad eyes and no smile (the Paca's at the close, cierre.gd; the user, 26 Dec 2026: «a la Paca le podemos poner ojos de
## alegría aunque no haya sonrisa»): the same arches over a face with eyes of its own, for as long as it is on. A third
## set beside the open and the shut ones, made the first time it is asked for: nobody else carries it, and nothing of
## what the others show changes.
var _eyes_glad: Node3D
func glad_eyes(on: bool) -> void:
	if _eyes_open == null or _eyes_closed == null:
		return                                   # (arches already, or no eyes of their own)
	if on and _eyes_glad == null:
		_eyes_glad = Node3D.new()
		_eyes_glad.transform = Rasgos.head_fit(look)
		neck.add_child(_eyes_glad)
		var mi := MeshInstance3D.new()
		mi.mesh = Silhouette.cheeks(_happy_arches()) if physique==Silhouette.TERNESCO else _happy_arches()
		mi.material_override = Parts.mat(0x17110d)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_eyes_glad.add_child(mi)
	if _eyes_glad == null:
		return
	_eyes_glad.visible = on
	_eyes_closed.visible = false
	_eyes_open.visible = not on
	_eyes_open.scale.y = _blink_height
	_blink_t = -1.0

## Advances natural asynchronous blinking: asymmetric close/hold/open curve, variable speed, and ~18 % double-blinks.
func _blink_tick(dt: float) -> void:
	if _eyes_open == null or _eyes_closed == null or dt <= 0.0:
		return
	if _blink_wait < 0.0:                        # desynchronise every character on spawn
		_blink_wait = randf_range(0.35, 5.20)
	if _blink_t < 0.0:
		_blink_wait -= dt
		if _blink_wait <= 0.0:
			_blink_t = 0.0
			_blink_dur = randf_range(0.12, 0.16) if _blink_double else randf_range(0.14, 0.21)
		return
	_blink_t += dt
	var u := _blink_t / _blink_dur
	if u >= 1.0:
		_blink_t = -1.0
		set_blink(0.0)
		if not _blink_double and randf() < 0.18: # natural occasional double-blink (~18 %)
			_blink_double = true
			_blink_wait = randf_range(0.14, 0.28)
		else:
			_blink_double = false
			_blink_wait = _next_blink_gap()
		return
	var k := (u / 0.30) if u < 0.30 else (1.0 if u < 0.64 else (1.0 - u) / 0.36)
	set_blink(clampf(k, 0.0, 1.0))

# ---------------- eyebrows ----------------
## Curved sphere-hugging eyebrows (0.0.22): built once in head-centred space (origin at (0, 1.38, 0)) so pitching
## around X by `-(eh - 0.098) * 2.0` moves them cleanly along the forehead for all three eye sizes without clipping.
static var _brow_meshes := {}

static func _brow_pt(b: float, e_deg: float, rad := 0.503) -> Vector3:
	var e := deg_to_rad(e_deg)
	return Vector3(sin(b) * cos(e), sin(e), cos(b) * cos(e)) * rad

static func _add_brow_tube(st: SurfaceTool, pts: Array, rx: Array, ry: Array, sides := 8) -> void:
	var n := pts.size()
	var rings: Array = []
	for i in range(n):
		var p: Vector3 = pts[i]
		var prev_p: Vector3 = pts[maxi(i - 1, 0)]
		var next_p: Vector3 = pts[mini(i + 1, n - 1)]
		var tang: Vector3 = (next_p - prev_p).normalized()
		var out_n: Vector3 = p.normalized()
		var side_v: Vector3 = tang.cross(out_n).normalized()
		var rad_v: Vector3 = side_v.cross(tang).normalized()
		var u: Vector3 = rad_v
		var v: Vector3 = side_v
		if u.cross(v).dot(tang) < 0.0:
			v = -v
		var ring: Array = []
		for k in range(sides):
			var a := TAU * float(k) / float(sides)
			var du := cos(a)
			var dv := sin(a)
			var off: Vector3 = u * (du * float(ry[i])) + v * (dv * float(rx[i]))
			var nrm: Vector3 = (u * (du / maxf(float(ry[i]), 0.001)) + v * (dv / maxf(float(rx[i]), 0.001))).normalized()
			ring.append([p + off, nrm])
		rings.append(ring)
	for i in range(n - 1):
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in range(sides):
			var kn := (k + 1) % sides
			for q in [a[k], b[k], b[kn], a[k], b[kn], a[kn]]:
				st.set_normal(q[1])
				st.add_vertex(q[0])
	var p0: Vector3 = pts[0]
	var t0: Vector3 = ((pts[0] as Vector3) - (pts[1] as Vector3)).normalized()
	var r0: Array = rings[0]
	for k in range(sides):
		var kn := (k + 1) % sides
		st.set_normal(r0[kn][1]); st.add_vertex(r0[kn][0])
		st.set_normal(t0); st.add_vertex(p0 + t0 * float(rx[0]) * 0.45)
		st.set_normal(r0[k][1]); st.add_vertex(r0[k][0])
	var pe: Vector3 = pts[n - 1]
	var te: Vector3 = ((pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)).normalized()
	var re: Array = rings[n - 1]
	for k in range(sides):
		var kn := (k + 1) % sides
		st.set_normal(re[k][1]); st.add_vertex(re[k][0])
		st.set_normal(te); st.add_vertex(pe + te * float(rx[n - 1]) * 0.45)
		st.set_normal(re[kn][1]); st.add_vertex(re[kn][0])

static func _make_brow_mesh(kind: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == 2:       # unibrow: single curved sweep across the forehead
		var pts: Array = []
		var rx: Array = []
		var ry: Array = []
		for i in range(13):
			var t := -1.0 + 2.0 * float(i) / 12.0
			var b := t * 0.50
			var e := 22.5 + 1.2 * sin(absf(t) * PI) - 1.5 * exp(-t * t * 14.0)
			pts.append(_brow_pt(b, e, 0.503))
			rx.append(0.028 * (1.0 - 0.16 * t * t))
			ry.append(0.015)
		_add_brow_tube(st, pts, rx, ry, 8)
		return st.commit()
	# paired left/right brows: specs = [[b_abs, elev_deg, half_height, half_depth], ...]
	var specs: Array = []
	match kind:
		0:      # thin, friendly curved brows
			specs = [[0.18, 22.8, 0.015, 0.011], [0.27, 23.3, 0.016, 0.011], [0.36, 22.6, 0.015, 0.011], [0.45, 21.2, 0.013, 0.010], [0.52, 19.6, 0.011, 0.009]]
		1:      # thick classic Animal Crossing brows
			specs = [[0.17, 23.4, 0.031, 0.015], [0.26, 23.6, 0.032, 0.015], [0.35, 23.0, 0.031, 0.015], [0.44, 22.0, 0.029, 0.014], [0.51, 20.8, 0.025, 0.013]]
		6:      # angry: bold diagonal slant down toward the bridge
			specs = [[0.14, 17.5, 0.028, 0.015], [0.24, 20.2, 0.027, 0.015], [0.34, 23.0, 0.025, 0.014], [0.44, 25.4, 0.022, 0.013], [0.52, 27.2, 0.018, 0.012]]
		7:      # worried / puppy-dog: raised in the middle, drooping toward the temples
			specs = [[0.17, 26.8, 0.020, 0.013], [0.26, 25.4, 0.021, 0.013], [0.35, 23.2, 0.019, 0.012], [0.44, 20.4, 0.017, 0.011], [0.52, 17.8, 0.014, 0.010]]
		8:      # grandpa: extra-bushy, slightly shaggy overhanging caterpillar brows
			specs = [[0.13, 22.6, 0.042, 0.022], [0.23, 24.0, 0.046, 0.024], [0.34, 23.8, 0.045, 0.024], [0.45, 22.6, 0.042, 0.023], [0.55, 20.6, 0.035, 0.020]]
	for sx in [-1.0, 1.0]:
		var pts: Array = []
		var rx: Array = []
		var ry: Array = []
		for s in specs:
			pts.append(_brow_pt(sx * float(s[0]), float(s[1]), 0.504))
			rx.append(float(s[2]))
			ry.append(float(s[3]))
		_add_brow_tube(st, pts, rx, ry, 8)
	return st.commit()

func _brows(kind: int, hair_c: int, eh: float) -> void:
	if kind == 3:                                    # none
		return
	if kind >= FIRST_CEJAS and kind - FIRST_CEJAS < CEJAS.size():      # (Quaternius fitted models: 4 Espesas, 5 Arqueás)
		_pieza_on(CEJAS[kind - FIRST_CEJAS], hair_c, 0, eh - 0.098)
		return
	if not _brow_meshes.has(kind):
		_brow_meshes[kind] = Rasgos.brows(self,kind) if kind in [9,10,11,12,13,14,15] else _make_brow_mesh(kind)
	var mi := MeshInstance3D.new()
	mi.mesh = _brow_meshes[kind]
	mi.material_override = Parts.mat(hair_c)
	mi.position = Vector3(0.0, 1.38, 0.0)
	mi.rotation.x = -(eh - 0.098) * 2.0              # glides cleanly up/down along the sphere for Ojazos / De siesta
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

# ---------------- beards ----------------
static var _bigote_mesh: ArrayMesh
static var _mostacho_mesh: ArrayMesh
static var _patillas_mesh: ArrayMesh
static var _candao_mesh: ArrayMesh

## A point on the head sphere (centred at (0, 1.38, 0), face +z) at bearing `b` (rad, 0 front) and elevation `e_deg` (deg).
static func _head_pt(b: float, e_deg: float, rad := 0.506) -> Vector3:
	var e := deg_to_rad(e_deg)
	return Vector3(0.0, 1.38, 0.0) + Vector3(sin(b) * cos(e), sin(e), cos(b) * cos(e)) * rad

## Builds a closed curved tube (oval cross-section: `rx` across the head, `ry` radially off the sphere) along `pts`.
static func _add_face_tube(st: SurfaceTool, pts: Array, rx: Array, ry: Array, closed := false, sides := 8) -> void:
	var n := pts.size()
	var rings: Array = []
	for i in range(n):
		var p: Vector3 = pts[i]
		var prev_p: Vector3 = pts[(i - 1 + n) % n] if closed else pts[maxi(i - 1, 0)]
		var next_p: Vector3 = pts[(i + 1) % n] if closed else pts[mini(i + 1, n - 1)]
		var tang: Vector3 = (next_p - prev_p).normalized()
		var out_n: Vector3 = (p - Vector3(0.0, 1.38, 0.0)).normalized()
		var side_v: Vector3 = tang.cross(out_n).normalized()
		var rad_v: Vector3 = side_v.cross(tang).normalized()       # radial outward, orthogonal to tang and side_v
		# ensure right-handed frame (u x v == tang) for outward CW winding
		var u: Vector3 = rad_v
		var v: Vector3 = side_v
		if u.cross(v).dot(tang) < 0.0:
			v = -v
		var ring: Array = []
		for k in range(sides):
			var a := TAU * float(k) / float(sides)
			var dir_u := cos(a)
			var dir_v := sin(a)
			var off: Vector3 = u * (dir_u * float(ry[i])) + v * (dir_v * float(rx[i]))
			var nrm: Vector3 = (u * (dir_u / maxf(float(ry[i]), 0.001)) + v * (dir_v / maxf(float(rx[i]), 0.001))).normalized()
			ring.append([p + off, nrm])
		rings.append(ring)
	var segs := n if closed else n - 1
	for i in range(segs):
		var a: Array = rings[i]
		var b: Array = rings[(i + 1) % n]
		for k in range(sides):
			var kn := (k + 1) % sides
			for q in [a[k], b[k], b[kn], a[k], b[kn], a[kn]]:
				st.set_normal(q[1])
				st.add_vertex(q[0])
	if not closed:
		# cap start
		var p0: Vector3 = pts[0]
		var t0: Vector3 = ((pts[0] as Vector3) - (pts[1] as Vector3)).normalized()
		var r0: Array = rings[0]
		for k in range(sides):
			var kn := (k + 1) % sides
			st.set_normal(r0[kn][1]); st.add_vertex(r0[kn][0])
			st.set_normal(t0); st.add_vertex(p0 + t0 * float(rx[0]) * 0.45)
			st.set_normal(r0[k][1]); st.add_vertex(r0[k][0])
		# cap end
		var pe: Vector3 = pts[n - 1]
		var te: Vector3 = ((pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)).normalized()
		var re: Array = rings[n - 1]
		for k in range(sides):
			var kn := (k + 1) % sides
			st.set_normal(re[k][1]); st.add_vertex(re[k][0])
			st.set_normal(te); st.add_vertex(pe + te * float(rx[n - 1]) * 0.45)
			st.set_normal(re[kn][1]); st.add_vertex(re[kn][0])

func _beard_mesh_on(mesh: ArrayMesh, hair_c: int) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = Silhouette.cheeks(mesh) if physique==Silhouette.TERNESCO else mesh
	mi.material_override = Parts.mat(hair_c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck.add_child(mi)

# A narrow beard from temple to temple, with a separate, parted moustache.
static var _perfilada: ArrayMesh
static func _barba_perfilada() -> ArrayMesh:
	if _perfilada != null:
		return _perfilada
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []
	var widths := []
	var depths := []
	for i in range(-20,21):
		var t := i/20.0
		var b := 1.39*t
		var e := -54.0 + 51.0*pow(absf(t),2.75)
		pts.append(_head_pt(b,e,0.508))
		widths.append(lerpf(0.074,0.023,pow(absf(t),1.6)))
		depths.append(0.018)
	_add_face_tube(st,pts,widths,depths)
	# A small, flat tuft at the centre of the chin.
	_add_face_tube(st,[_head_pt(0,-36),_head_pt(0,-42),_head_pt(0,-49)],
		[0.029,0.036,0.038],[0.012,0.012,0.012])
	for side in [-1,1]:
		pts.clear()
		widths.clear()
		depths.clear()
		for row in [[0.008,-13.6,0.012],[0.055,-13.8,0.028],[0.146,-15.0,0.034],
				[0.224,-16.8,0.031],[0.286,-19.2,0.021],[0.34,-22.3,0.004]]:
			pts.append(_head_pt(side*row[0],row[1],0.511))
			widths.append(row[2])
			depths.append(minf(0.018,row[2]))
		_add_face_tube(st,pts,widths,depths)
	_perfilada = st.commit()
	return _perfilada

func _beard(kind: int, hair_c: int, skin: int) -> void:
	if kind >= 14 and kind <= 24:
		_beard_mesh_on(Rasgos.beard(self,kind),hair_c)
		return
	if kind == 13:
		_beard_mesh_on(_barba_perfilada(),hair_c)
		return
	if kind >= FIRST_BARBA:
		if kind - FIRST_BARBA < BARBAS.size():
			var piece := _pieza_on(BARBAS[kind - FIRST_BARBA], hair_c)
			if physique==Silhouette.TERNESCO and piece!=null:
				piece.mesh = Silhouette.cheeks(piece.mesh)
		return
	match kind:
		1:      # moustache (0.0.22: curved to hug the sphere instead of a flat floating box)
			if _bigote_mesh == null:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var pts: Array = []
				var rx: Array = []
				var ry: Array = []
				for i in range(9):
					var t := -1.0 + 2.0 * float(i) / 8.0
					pts.append(_head_pt(t * 0.27, -14.0 - 1.5 * t * t, 0.506))
					var taper := 1.0 - 0.18 * t * t
					rx.append(0.029 * taper)
					ry.append(0.022 * taper)
				_add_face_tube(st, pts, rx, ry, false, 8)
				_bigote_mesh = st.commit()
			_beard_mesh_on(_bigote_mesh, hair_c)
		2:      # beard (0.0.22: tucked closer to the jaw with soft cheek wrap; clears high collars cleanly)
			_add("ball", hair_c, Vector3(0, 1.18, 0.262), Vector3(0.36, 0.22, 0.27))
			for sx in [-1.0, 1.0]:
				_add("ball", hair_c, Vector3(sx * 0.285, 1.21, 0.21), Vector3(0.145, 0.145, 0.165))
		3:      # goatee (0.0.22: seated flush along the chin tangent)
			var g := _acc("ball", hair_c, Vector3(0, 1.09, 0.378), Vector3(0.11, 0.125, 0.08))
			g.rotation.x = 0.35
		4:      # the big moustache, ends drooping (0.0.22: curved handlebar hugging the cheeks cleanly in 3/4 and profile)
			if _mostacho_mesh == null:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var specs := [[-0.39, -31.0, 0.032], [-0.36, -22.0, 0.038], [-0.28, -14.5, 0.041], [-0.14, -13.0, 0.042],
					[0.0, -12.5, 0.042], [0.14, -13.0, 0.042], [0.28, -14.5, 0.041], [0.36, -22.0, 0.038], [0.39, -31.0, 0.032]]
				var pts: Array = []
				var rx: Array = []
				var ry: Array = []
				for s in specs:
					pts.append(_head_pt(float(s[0]), float(s[1]), 0.506))
					rx.append(float(s[2]))
					ry.append(float(s[2]) * 0.65)
				_add_face_tube(st, pts, rx, ry, false, 8)
				_mostacho_mesh = st.commit()
			_beard_mesh_on(_mostacho_mesh, hair_c)
		5:      # three days without shaving: the shaved head's see-through grey, over where a beard grows (the user, 16 Nov 2026:
			# "Cambia la barba de tres días ... por el mismo efecto que rasurado, pero en la zona de la barba"; it was dots)
			_barba3(hair_c)
		6:      # the long beard (drapes forward over bulky chests/neckwear instead of sinking into them)
			_add("ball", hair_c, Vector3(0, 1.175, 0.262), Vector3(0.365, 0.225, 0.27))
			for sx in [-1.0, 1.0]:
				_add("ball", hair_c, Vector3(sx * 0.285, 1.21, 0.21), Vector3(0.145, 0.145, 0.165))
			var pend_extra: float = 0.055 if int(look.get("pendant", 0)) in [6, 7, 9, 10, 11] else (0.028 if int(look.get("pendant", 0)) > 0 else 0.0)
			var chest_out: float = maxf(0.0, (_r(0.84) + (_neck_pad(int(look.get("top", 0))) + pend_extra) * _girth) - 0.335)
			var low := _add("ball", hair_c, Vector3(0, 1.00, 0.336 + chest_out * 0.95), Vector3(0.285, 0.295, 0.185))
			low.rotation.x = -0.18
		7:      # sideburns (0.0.22: curved low-poly strips hugging the temples/cheeks, replacing floating flat boxes)
			if _patillas_mesh == null:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for sx in [-1.0, 1.0]:
					var pts: Array = []
					var rx: Array = []
					var ry: Array = []
					var rows := [[10.0, 1.30, 0.055], [2.0, 1.28, 0.062], [-7.0, 1.25, 0.068], [-16.0, 1.21, 0.072], [-24.0, 1.16, 0.064]]
					for r in rows:
						pts.append(_head_pt(sx * float(r[1]), float(r[0]), 0.502))
						rx.append(float(r[2]))
						ry.append(0.017)
					_add_face_tube(st, pts, rx, ry, false, 8)
				_patillas_mesh = st.commit()
			_beard_mesh_on(_patillas_mesh, hair_c)
		8:      # moustache and goatee, joined up (0.0.22: curved horseshoe hugging the face + full sculpted chin goatee)
			if _candao_mesh == null:
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var arch_pts := [
					[-0.21, -33.0, 0.028], [-0.23, -24.0, 0.025], [-0.23, -15.0, 0.028], [-0.12, -13.5, 0.030],
					[0.0, -13.2, 0.030], [0.12, -13.5, 0.030], [0.23, -15.0, 0.028], [0.23, -24.0, 0.025], [0.21, -33.0, 0.028]
				]
				var pts: Array = []
				var rx: Array = []
				var ry: Array = []
				for s in arch_pts:
					pts.append(_head_pt(float(s[0]), float(s[1]), 0.506))
					rx.append(float(s[2]))
					ry.append(float(s[2]) * 0.72)
				_add_face_tube(st, pts, rx, ry, false, 8)
				_candao_mesh = st.commit()
			_beard_mesh_on(_candao_mesh, hair_c)
			var chin := _acc("ball", hair_c, Vector3(0, 1.09, 0.376), Vector3(0.14, 0.135, 0.088))
			chin.rotation.x = 0.35

# ---------------- glasses ----------------
## `col`: a colour of their own for the frames (Tomasa's pink cat's eyes: the user, 23 Nov 2026); -1, the model's own
func _glasses(kind: int, col := -1) -> void:
	if kind <= 0:
		return
	if kind == 18:
		var ink := col if col>=0 else 0x292327
		for sx in [-1.0,1.0]:
			_acc("ring_thin",ink,Vector3(sx*0.184,1.407,0.504),Vector3.ONE*0.152).rotation = Vector3(PI/2,sx*0.15,0)
			_acc("box",ink,Vector3(sx*0.358,1.448,0.483),Vector3(0.076,0.032,0.022))
			var arm := _acc("box",ink,Vector3(sx*0.457,1.448,0.234),Vector3(0.024,0.031,0.526))
			arm.rotation.y = -sx*0.28
			_acc("ball",ink,Vector3(sx*0.023,1.448,0.529),Vector3(0.032,0.012,0.011)).rotation.z = -sx*0.29
		return
	if kind >= 12:
		Confeccion.frames(self,kind)
		return
	if GAFAS.has(kind):                              # custom sculpted glasses/eyepatch meshes in their own colours
		var gname: String = GAFAS[kind]
		var gm := pieza(gname)
		if gm != null and col >= 0:
			_wear(gname, col, true)
		elif gm != null:
			var gsrc := gm.surface_get_material(0)
			var gc: Color = (gsrc as BaseMaterial3D).albedo_color if gsrc is BaseMaterial3D else Color(0.15, 0.15, 0.15)
			_wear(gname, (int(gc.r * 255.0) << 16) | (int(gc.g * 255.0) << 8) | int(gc.b * 255.0), true)
		return
	var frame: int = [0, 0xb9a36a, 0x1b1b1f, 0x4a4a52, 0x8d99ae, 0x1b1b1f, 0xc9a23a, 0x1b1b1f, 0xb22234, 0xe83b5c, 0xd4aa3b][mini(kind, 10)]
	var thick := 0.032 if kind == 2 else (0.022 if kind == 7 else 0.014)
	var ey := 1.42
	if kind == 10:                                   # monocle on left eye (+X) with delicate draped gold chain
		var ex := 0.17
		_acc("ring_thin", frame, Vector3(ex, ey, 0.532), Vector3.ONE * 0.125).rotation.x = PI / 2.0
		_acc("ball", 0xdceef6, Vector3(ex + 0.045, ey + 0.045, 0.534), Vector3(0.022, 0.012, 0.008)).rotation.z = -0.5
		for k in range(13):
			var t: float = float(k) / 12.0
			var a: float = lerpf(0.55, 1.48, t)
			var py: float = lerpf(1.415, 1.215, t) - 0.035 * sin(t * PI)
			var rr: float = sqrt(maxf(0.04, 0.514 * 0.514 - (py - 1.38) * (py - 1.38)))
			var point := Vector3(sin(a)*rr,py,cos(a)*rr)
			if physique==Silhouette.TERNESCO:
				point = Vector3.UP*1.38+Silhouette.cheek_point(point-Vector3.UP*1.38)
			_acc("ball", frame, point, Vector3.ONE * 0.011)
		return
	for sx in [-1.0, 1.0]:
		var ex: float = sx * 0.17
		match kind:
			1:
				_acc("ring_thin", frame, Vector3(ex, ey, 0.53), Vector3.ONE * 0.12).rotation.x = PI / 2.0
			2:
				_acc("ring", frame, Vector3(ex, ey, 0.535), Vector3.ONE * 0.132).rotation.x = PI / 2.0
			3:      # tube goggles: compact mechanic goggles with metallic rims on a leather strap
				_acc("cyl", frame, Vector3(ex, ey, 0.538), Vector3(0.106, 0.115, 0.106)).rotation.x = PI / 2.0
				_acc("ring_thin", 0x9aa2aa, Vector3(ex, ey, 0.594), Vector3.ONE * 0.105).rotation.x = PI / 2.0
				_acc("cyl", 0x9fb7a0, Vector3(ex, ey, 0.590), Vector3(0.088, 0.018, 0.088)).rotation.x = PI / 2.0
			4:      # opaque: wide enough to hide the eyes cleanly in 3/4 view too
				_acc("ball", 0xe8f0f4, Vector3(ex, ey, 0.528), Vector3(0.126, 0.126, 0.032))
				_acc("ring_thin", frame, Vector3(ex, ey, 0.534), Vector3.ONE * 0.128).rotation.x = PI / 2.0
			7:      # rectangular, of black acetate (frames the whole eye cleanly)
				for e in [[0.0, 0.072, 0.245, 0.024], [0.0, -0.072, 0.245, 0.024], [-0.112, 0.0, 0.024, 0.144], [0.112, 0.0, 0.024, 0.144]]:
					_acc("box", frame, Vector3(ex + float(e[0]), ey + float(e[1]), 0.53), Vector3(float(e[2]), float(e[3]), 0.022))
		if kind != 3:       # flush hinge and sleek temple arm clearing the side of the head cleanly
			var hy := ey + (0.042 if kind == 7 else 0.018)
			_acc("box", frame, Vector3(sx * 0.308, hy, 0.512), Vector3(0.068, thick, 0.020))
			var arm := _acc("box", frame, Vector3(sx * 0.436, hy, 0.258), Vector3(thick, thick, 0.50))
			arm.rotation.y = -sx * 0.360
	var by := ey + (0.030 if kind == 7 else 0.018)
	_acc("box", frame, Vector3(0, by, 0.532), Vector3(0.105, thick * 1.15, 0.020))       # bridge
	if kind == 3:
		_acc("ring_thin", 0x5a4636, Vector3(0, ey + 0.015, 0.0), Vector3.ONE * 0.524)

# ---------------- earrings ----------------
# ---------------- tattoos (the user, 6 Dec 2026: «Estaría bien añadir un sistema de tatuajes, lo añadimos al creador de
# personajes y si quieres cambiártelo puedas ir a Tatuajes Veneno. Necesitamos varios tatuajes (sobre todo en cara y
# cosas para las manos)») ----------------
const TINTA := 0x1d2433                 # the ink: black going blue under the skin
const PLATA := 0xd8dde2
const ORO := 0xe6b422
static var _tatu_meshes := {}

## a stroke of ink on the head: `pts` are [dx, dy] in degrees round the bearing `b0` and elevation `e0` (dx towards the
## figure's left, +x; dy up), `w0` its half-width at the start and `w1` at the end, in metres (or each point's own, as a
## third number: [dx, dy, w])
static func _ink(st: SurfaceTool, b0: float, e0: float, pts: Array, w0: float, w1 := -1.0, closed := false) -> void:
	if w1 < 0.0:
		w1 = w0
	var ps: Array = []
	var rx: Array = []
	var ry: Array = []
	var n := pts.size()
	for i in range(n):
		var e: float = e0 + float(pts[i][1])
		ps.append(_head_pt(b0 + deg_to_rad(float(pts[i][0])) / cos(deg_to_rad(e)), e, 0.504))
		rx.append(float(pts[i][2]) if (pts[i] as Array).size() > 2 else lerpf(w0, w1, float(i) / maxf(1.0, float(n - 1))))      # (a third number: that point's own half-width)
		ry.append(0.0035)
	_add_face_tube(st, ps, rx, ry, closed, 6)

## a dot of ink, `r` across
static func _ink_dot(st: SurfaceTool, b0: float, e0: float, x: float, y: float, r: float) -> void:
	_ink(st, b0, e0, [[x - 0.25, y], [x + 0.25, y]], r)

## a ring of `n` points round [x, y], `rx` by `ry` degrees (`wob`: every other point that much further in)
static func _ink_loop(x: float, y: float, rx: float, ry: float, n: int, wob := 1.0, turn := 0.0) -> Array:
	var out: Array = []
	for k in range(n):
		var a: float = turn + TAU * float(k) / float(n)
		var f: float = wob if k % 2 == 1 else 1.0
		out.append([x + sin(a) * rx * f, y + cos(a) * ry * f])
	return out

static func _tatu_cara_mesh(kind: int) -> ArrayMesh:
	if _tatu_meshes.has(kind):
		return _tatu_meshes[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:
		1:      # a teardrop under the right eye
			var b0 := -0.36
			var e0 := -10.0
			_ink(st, b0, e0, [[0.0, 3.2], [1.1, 0.6], [1.4, -0.7], [0.9, -1.9], [0.0, -2.3], [-0.9, -1.9], [-1.4, -0.7], [-1.1, 0.6]], 0.0042, -1.0, true)
			_ink(st, b0, e0, [[0.0, 1.6], [0.6, -0.3], [0.0, -1.2], [-0.6, -0.3]], 0.005, -1.0, true)
		2:      # three dots by the outer corner of the right eye
			for d in [[0.0, 1.7], [-1.5, -0.9], [1.5, -0.9]]:
				_ink_dot(st, -0.66, 0.0, d[0] * 1.3, d[1] * 1.3, 0.0105)
		3:      # a star on the left cheekbone
			_ink(st, 0.6, -5.0, _ink_loop(0.0, 0.0, 4.4, 4.4, 10, 0.42), 0.0042, -1.0, true)
		4:      # the tribal round the right eye (Kiko el Tatus's; the user's picture, 6 Dec 2026: «Algo así»): two hooked
			# swirls, one over the end of the brow curling down the temple, one under the eye curling on the cheekbone,
			# each a thin point towards the nose, thick in the middle, and spikes back towards the ear
			var b0 := -0.62
			var e0 := 6.0
			_ink(st, b0, e0, [[8.0, 18.0, 0.002], [5.0, 20.0, 0.006], [1.0, 21.5, 0.011], [-3.0, 21.0, 0.015], [-7.0, 18.5, 0.018], [-9.5, 14.5, 0.018],
				[-10.0, 10.0, 0.016], [-8.5, 6.5, 0.013], [-5.5, 5.5, 0.01], [-3.5, 7.5, 0.007], [-4.5, 10.0, 0.005], [-6.5, 10.0, 0.002]], 0.0)
			_ink(st, b0, e0, [[-6.0, 19.5, 0.009], [-10.0, 23.0, 0.005], [-14.0, 24.0, 0.001]], 0.0)
			_ink(st, b0, e0, [[-10.0, 13.0, 0.008], [-13.5, 12.5, 0.004], [-16.0, 10.0, 0.001]], 0.0)
			_ink(st, b0, e0, [[7.0, -11.0, 0.002], [3.0, -12.0, 0.006], [-1.0, -13.5, 0.011], [-5.0, -16.0, 0.016], [-7.5, -20.0, 0.017], [-7.0, -24.5, 0.015],
				[-4.0, -26.5, 0.012], [-1.0, -25.0, 0.009], [-1.0, -22.0, 0.006], [-3.0, -21.0, 0.004], [-4.5, -22.5, 0.002]], 0.0)
			_ink(st, b0, e0, [[-5.5, -15.0, 0.009], [-9.5, -12.0, 0.005], [-13.0, -11.5, 0.001]], 0.0)
			_ink(st, b0, e0, [[-6.0, -25.0, 0.008], [-2.0, -29.0, 0.004], [1.0, -29.5, 0.001]], 0.0)
		5:      # a cobweb on the left temple
			var b0 := 1.02
			var e0 := 12.0
			for k in range(6):
				var a: float = TAU * float(k) / 6.0 + 0.3
				_ink(st, b0, e0, [[0.0, 0.0], [sin(a) * 7.5, cos(a) * 7.5]], 0.0028)
			for rr in [3.0, 5.8]:
				var ring: Array = []
				for k in range(12):
					var a2: float = TAU * float(k) / 12.0 + 0.3
					var f: float = 1.0 if k % 2 == 0 else 0.86
					ring.append([sin(a2) * rr * f, cos(a2) * rr * f])
				_ink(st, b0, e0, ring, 0.0024, -1.0, true)
		6:      # a little cross on the left cheekbone, under the eye
			_ink(st, 0.42, -10.0, [[0.0, 2.6], [0.0, -2.6]], 0.0045)
			_ink(st, 0.42, -10.0, [[-1.5, 0.9], [1.5, 0.9]], 0.0045)
		7:      # a heart under the right eye
			var pts: Array = []
			for k in range(18):
				var t: float = TAU * float(k) / 18.0
				pts.append([0.18 * 16.0 * pow(sin(t), 3.0), 0.18 * (13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))])
			_ink(st, -0.48, -11.0, pts, 0.0042, -1.0, true)
		8:      # three scratches down the left cheek
			for i in range(3):
				var x0: float = -3.0 + i * 2.5
				_ink(st, 0.74, -6.0, [[x0, 4.8], [x0 + 1.2, 0.0], [x0 + 2.4, -4.8]], 0.0025, 0.0065)
		9:
			var stars := [[-6,1],[-3,5],[0,-1],[5,1],[9,6]]
			_ink(st,0.66,-8.0,stars,0.003)
			for star in stars:
				_ink_dot(st,0.66,-8.0,star[0],star[1],0.012)
	_tatu_meshes[kind] = st.commit()
	return _tatu_meshes[kind]

func _tatu_cara(kind: int) -> void:
	if kind <= 0 or kind > 9:
		return
	_beard_mesh_on(_tatu_cara_mesh(kind), TINTA)

## a mark on a hand (a hand is a ball of radius one in its own measures): lying on it at `dir`, `scl` its size there (its
## third, how much it stands off the skin); a ring lies flat on the skin
func _hand_mark(hand: Node3D, dir: Vector3, scl: Vector3, hex: int, kind := "ball") -> void:
	var d := dir.normalized()
	var m := Parts.part(kind, hex, d * (0.99 if kind == "ball" else 1.0), Vector3.ONE)
	var up := Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT
	var turn := Basis(Vector3.RIGHT, PI / 2.0) if kind.begins_with("ring") else Basis()
	m.basis = Basis.looking_at(d, up) * turn * Basis.from_scale(scl)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.add_child(m)

func _tatu_manos(kind: int) -> void:
	if kind <= 0 or kind > 7:
		return
	for hand in [_hl, _hr]:
		if hand == null:
			continue
		var sx: float = signf(hand.position.x)
		var dot := Vector3(0.16, 0.16, 0.06)
		if kind == 7:
			_hand_mark(hand,Vector3(0,0,1),Vector3.ONE*0.33,TINTA,"ring")
			for i in 8:
				var a := i*TAU/8
				_hand_mark(hand,Vector3(sin(a)*0.63,cos(a)*0.63,1),dot,TINTA)
		if kind == 1 or kind == 6:      # ink here and there on the backs (as Foski's)
			for d in [Vector3(sx * 0.75, 0.6, 0.25), Vector3(sx * 0.9, 0.05, 0.42), Vector3(sx * 0.62, 0.3, -0.72), Vector3(sx * 0.3, 0.9, -0.3), Vector3(sx * 0.95, -0.3, -0.1)]:
				_hand_mark(hand, d, dot, TINTA)
		if kind == 2 or kind == 3 or kind == 4:      # rings on the knuckles
			for d in [Vector3(sx * 0.35, -0.25, 0.9), Vector3(sx * 0.62, -0.05, 0.78), Vector3(sx * 0.08, -0.45, 0.88)]:
				_hand_mark(hand, d, Vector3.ONE * 0.2, ORO if kind == 3 else PLATA, "ring")
		if kind == 4:                   # a band of tribal round the outside, with its spikes
			var a := Vector3(sx * 0.8, 0.55, -0.25).normalized()
			var b := Vector3(sx * 0.55, -0.2, 0.8).normalized()
			for i in range(8):
				var t: float = float(i) / 7.0
				var s: float = lerpf(0.2, 0.1, t)
				_hand_mark(hand, a.slerp(b, t), Vector3(s, s, 0.06), TINTA)
			for spike in [[0.3, Vector3(0, 0.5, 0)], [0.65, Vector3(0, -0.5, 0)]]:
				var at: Vector3 = a.slerp(b, float(spike[0]))
				for j in range(1, 3):
					_hand_mark(hand, (at + (spike[1] as Vector3) * 0.25 * j).normalized(), Vector3.ONE * (0.12 - 0.03 * j) * Vector3(1, 1, 0.5), TINTA)
		if kind == 5:                   # a dot on each knuckle
			for i in range(4):
				_hand_mark(hand, Vector3(sx * (0.12 + 0.2 * i), -0.3, 0.94), Vector3(0.1, 0.1, 0.05), TINTA)
		if kind == 6 and sx > 0.0:      # ...and one ring
			_hand_mark(hand, Vector3(sx * 0.35, -0.25, 0.9), Vector3.ONE * 0.2, PLATA, "ring")

## a piercing through the outer end of the left eyebrow (the user, 6 Dec 2026: «piercing en las cejas en plata y oro
## también, de aro y de punto»): a hoop through its lower edge, or a bar with a ball above and below it
func _piercing(kind: int) -> void:
	if kind == 5:
		for a in [0.46,0.62]:
			_acc("ring",PLATA,_head_pt(a,19.5,0.52),Vector3.ONE*0.034).rotation.z = PI/2.0
	elif kind == 6:
		_acc("cone",0x1d1922,_head_pt(0.51,21.0,0.54),Vector3(0.03,0.09,0.03)).rotation.x = 1.08
	if kind <= 0 or kind > 4:
		return
	var metal: int = PLATA if kind % 2 == 1 else ORO
	const B := 0.47
	if kind <= 2:
		var hoop := _acc("ring", metal, _head_pt(B, 18.8, 0.514), Vector3.ONE * 0.026)
		var t := Vector3(cos(B), 0.0, -sin(B))      # (along the brow: the hoop's axis, so it stands out of the skin)
		var nrm := (_head_pt(B, 18.8, 1.0) - Vector3(0.0, 1.38, 0.0)).normalized()
		hoop.basis = Basis(nrm.cross(t).normalized(), t, nrm).orthonormalized() * Basis.from_scale(Vector3.ONE * 0.026)
	else:
		_acc("ball", metal, _head_pt(B, 25.0, 0.508), Vector3.ONE * 0.017)      # (a bit bigger: the silver one got lost on light skin)
		_acc("ball", metal, _head_pt(B, 17.0, 0.508), Vector3.ONE * 0.017)

func _earrings(kind: int, hoop_color := -1) -> void:
	if kind >= 10:
		Confeccion.ears(self, kind)
		return
	if kind <= 0:
		return
	var gold := 0xe6b422 if kind != 6 else 0xd8dde2           # (6: the same hoops, in silver)
	for sx in [-1.0, 1.0]:
		if kind == 3 and sx < 0.0:
			continue                       # single hoop on the left ear (+X)
		match kind:
			1:
				_acc("ball", gold, Vector3(sx * 0.502, 1.275, 0.025), Vector3.ONE * 0.041)
			2, 3, 6:                       # hoops oriented parallel to the cheek (slightly angled forward to read from front & side)
				var hoop := _acc("ring", gold if hoop_color < 0 else hoop_color, Vector3(sx * 0.502, 1.215, 0.022), Vector3.ONE * 0.072)
				hoop.rotation = Vector3(0.0, sx * 0.36, PI / 2.0)
			4:                             # drop earrings: gold stud, slender cylindrical wire, ruby teardrop
				_acc("ball", gold, Vector3(sx * 0.502, 1.275, 0.025), Vector3.ONE * 0.032)
				_acc("cyl", gold, Vector3(sx * 0.504, 1.200, 0.025), Vector3(0.010, 0.118, 0.010))
				_acc("ball", gold, Vector3(sx * 0.504, 1.142, 0.025), Vector3.ONE * 0.022)
				_acc("ball", 0xd23b3b, Vector3(sx * 0.504, 1.102, 0.025), Vector3(0.040, 0.056, 0.040))
			5:
				if look.get("vicky", false):
					# Pin the pearl at the front of the bob, clear of the hair.
					_acc("ball", gold, Vector3(sx * 0.438, 1.265, 0.267), Vector3.ONE * 0.026)
					_acc("ball", 0xf8f4ea, Vector3(sx * 0.438, 1.213, 0.276), Vector3.ONE * 0.047)
				else:
					_acc("ball", 0xf8f4ea, Vector3(sx * 0.505, 1.260, 0.025), Vector3.ONE * 0.052)
			7:                             # festive 5-petal fiesta flowers hugging the side of the head
				var froot := Node3D.new()
				froot.position = Vector3(sx * 0.504, 1.255, 0.028)
				froot.rotation.y = sx * (PI / 2.0 - 0.30)
				neck.add_child(froot)
				var fcenter := Parts.part("ball", 0xf4c430, Vector3(0.0, 0.0, 0.014), Vector3(0.024, 0.024, 0.016))
				fcenter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				froot.add_child(fcenter)
				for k in range(5):
					var pa: float = k * TAU / 5.0
					var pet := Parts.part("ball", 0xef5b84, Vector3(cos(pa) * 0.032, sin(pa) * 0.032, 0.008), Vector3(0.026, 0.026, 0.014))
					pet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					froot.add_child(pet)
			8:                             # matte black plug/button studs
				var rim := _acc("cyl", 0x383842, Vector3(sx * 0.500, 1.265, 0.025), Vector3(0.045, 0.018, 0.045))
				rim.rotation.z = PI / 2.0
				var btn := _acc("cyl", 0x1b1b20, Vector3(sx * 0.508, 1.265, 0.025), Vector3(0.039, 0.018, 0.039))
				btn.rotation.z = PI / 2.0
			9:                             # hanging silver cross earring
				var croot := Node3D.new()
				croot.position = Vector3(sx * 0.504, 1.265, 0.025)
				croot.rotation.y = sx * (PI / 2.0 - 0.35)
				neck.add_child(croot)
				for part_spec in [
					["ball", Vector3(0.0, 0.008, 0.004), Vector3(0.024, 0.024, 0.024)],
					["cyl",  Vector3(0.0, -0.025, 0.006), Vector3(0.008, 0.045, 0.008)],
					["box",  Vector3(0.0, -0.095, 0.008), Vector3(0.020, 0.115, 0.014)],
					["box",  Vector3(0.0, -0.072, 0.008), Vector3(0.076, 0.020, 0.014)],
				]:
					var pm := Parts.part(String(part_spec[0]), 0xd8dde2, part_spec[1], part_spec[2])
					pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					croot.add_child(pm)

## extra radial clearance (m) for tops so chains, ties, aprons, scarves, shawls and neckerchiefs never sink into them
static func _top_pad(top_id: int) -> float:
	if (top_id >= 31 and top_id <= Confeccion.ULTIMA) or top_id in [Confeccion.GANCHILLO,Confeccion.X_PROPIACION]:
		return Confeccion.pad(top_id)
	match top_id:
		ABRIGO:             return 0.080      # cloth coat: thick, with its collar
		AMERICANA:          return 0.064      # Sunday jacket, as the suit's
		VESTIDO_MISA:       return 0.030      # mass dress, as the dress
		JERSEY_PICO:        return 0.022
		REBECA_VESTIDO:     return 0.088      # cardigan (x1.07) + buttoned fronts & pockets over dress
		14:                 return 0.068      # puffer vest (thickest quilted torso)
		12, 13, 20, 2, 24:  return 0.064      # hoodie, turtleneck, anorak, suit jacket, lab coat
		15, 16, 18:         return 0.052      # waistcoat, cardigan, football shirt
		11, 17:             return 0.044      # collared shirt, hi-vis vest
		5, 6:               return 0.036      # dungarees bib, shirt & braces
		22:                 return 0.030      # dress (+ waist sash)
		1, 3, 7, 9, 10, 23: return 0.030      # collared/checked/Hawaiian shirts, housecoat, NPC jackets
		4, 19, PENA_TEE:    return 0.022      # tracksuit, Breton, peña chest print
		8:                  return 0.014      # vest straps
	return 0.0

## clearance at the collar/neck (y ~ 0.92..0.95): bare-neck tops stay snug; necklaces/ties sit under a shawl (over_shawl=false)
func _collar_pad(top_id: int, over_shawl := false) -> float:
	var p: float = 0.010 if top_id in [5, 8, 22, PENA_TEE] else (0.052 if top_id == REBECA_VESTIDO else _top_pad(top_id))
	if int(look.get("mandil", -1)) >= 0:
		p += 0.016 / maxf(_girth, 0.85)
	if over_shawl and int(look.get("toquilla", -1)) >= 0:
		p += 0.046 / maxf(_girth, 0.85)
	return p

## cumulative radial clearance (m) on the chest/back outside top + mandil (+ toquilla only for outer wraps)
func _neck_pad(top_id: int, over_shawl := false) -> float:
	var base_t: float = (0.042 if int(look.get("mandil", -1)) < 0 else 0.082) if top_id == REBECA_VESTIDO else _top_pad(top_id)
	var p: float = base_t
	if int(look.get("mandil", -1)) >= 0:
		p += 0.036 / maxf(_girth, 0.85)
	if over_shawl and int(look.get("toquilla", -1)) >= 0:
		p += 0.088 / maxf(_girth, 0.85)
	return p

# ---------------- round the neck ----------------
func _pendant(kind: int, kerchief: int) -> void:
	if kind == 20: return # Virginia’s bag is attached to the hand.
	if kind >= 13:
		Confeccion.neckwear(self, kind)
		return
	if kind <= 0:
		return
	var top_id: int = int(look.get("top", 0))
	var over_shawl: bool = kind in [5, 9, 10, 11]
	var pad := _neck_pad(top_id, over_shawl)
	var cpad := _collar_pad(top_id, over_shawl)
	if kind >= FIRST_CUELLO:                     # custom sculpted neckwear meshes, in their own colours
		if kind - FIRST_CUELLO < CUELLO.size():
			var cname: String = CUELLO[kind - FIRST_CUELLO]
			var m := pieza(cname)
			if m != null:
				var src := m.surface_get_material(0)
				var c: Color = (src as BaseMaterial3D).albedo_color if src is BaseMaterial3D else Color(0.5, 0.5, 0.5)
				var mi := _wear(cname, (int(c.r * 255.0) << 16) | (int(c.g * 255.0) << 8) | int(c.b * 255.0), false)
				if mi!=null and physique!="" and cname=="cuello_camara":
					mi.set_meta("camera_strap",true)
				var base_p: float = cpad if cname in ["cuello_pajarita", "cuello_gargantilla"] else pad
				var eff_pad: float = base_p + (0.048 if (cname == "cuello_delantal" and (top_id in [22, REBECA_VESTIDO, VESTIDO_MISA] or int(look.get("mandil", -1)) >= 0)) else 0.0)
				if mi != null and eff_pad > 0.0:
					var k_pad: float = 1.0 + eff_pad / (0.34 if cname == "cuello_bufanda" else (0.33 if cname == "cuello_camara" else 0.30))
					mi.scale = Vector3(_girth * k_pad, 1.0, _girth * k_pad)
		return
	var metal := 0xcfd4d8 if kind == 3 else 0xe6b422
	var gp := pad * _girth
	var sl := _slope()
	var hang := 0.0                              # how far what hangs from the chain goes down on a wide build, with it
	if kind <= 3:
		var rc: float = maxf(0.0, cpad - 0.014)
		var rp: float = maxf(0.0, minf(pad, 0.072) - 0.014)
		var collar := kind == 1 and top_id in [39, Confeccion.SOBRECAMISA]
		if collar:
			rp += 0.024 # plain chain drapes over the two points of a turned-down collar
		_acc("ring_thin", metal, Vector3(0, 0.916, 0.018 + (rp - rc) * 0.48 * _girth), Vector3((0.354 + rc) * _girth, 0.354, (0.354 + (rp + rc) * 0.5) * _girth)).rotation.x = 0.35 if collar else 0.24
		# The hoop is tilted 0.24 and grows with the build: its front hangs this much lower than on a build of 1.
		hang = maxf(0.0, (0.354 + (rp + rc) * 0.5) * (_girth - 1.0) * sin(0.24))
	match kind:
		2:      # a medal, pitched flush with the torso slope; on a wide build it hangs lower, with the chain
			var med := _acc("cyl", metal, Vector3(0, 0.785 - hang, _r(0.785 - hang) + 0.028 + gp), Vector3(0.068, 0.016, 0.068))
			med.rotation.x = PI / 2.0 - sl
		3:      # a cross, pitched flush with the torso slope; on a wide build it hangs lower, with the chain
			var c_v := _acc("box", metal, Vector3(0, 0.745 - hang, _r(0.745 - hang) + 0.028 + gp), Vector3(0.030, 0.145, 0.018))
			c_v.rotation.x = -sl
			var c_h := _acc("box", metal, Vector3(0, 0.775 - hang, _r(0.775 - hang) + 0.028 + gp), Vector3(0.095, 0.030, 0.018))
			c_h.rotation.x = -sl
		4:      # full 360-degree string of pearls round the neck
			var count := 38 if look.get("vicky", false) else 20
			for k in range(count):
				var a: float = k * TAU / count
				var py: float = 0.942 - 0.062 * cos(a)
				var rr: float = _r(py) + 0.030 + lerpf(cpad, minf(pad, 0.076), maxf(0.0, cos(a))) * _girth
				_acc("ball", 0xf8f4ea, Vector3(sin(a) * rr, py, cos(a) * rr), Vector3.ONE * 0.034)
		5:      # the neckerchief of the fiestas, knotted in front & hugging the chest slope
			_acc("ring", kerchief, Vector3(0, 0.945, 0.0), Vector3((0.352 + cpad) * _girth, 0.352, (0.352 + cpad) * _girth)).rotation.x = 0.15
			_acc("ball", kerchief, Vector3(0, 0.905, _r(0.905) + 0.038 + gp), Vector3(0.068, 0.052, 0.044))
			var tip := _acc("cone", kerchief, Vector3(0, 0.805, _r(0.805) + 0.034 + gp), Vector3(0.148, 0.215, 0.028))
			tip.rotation = Vector3(-sl, 0.0, PI)

## Your peña's neckerchief, from the wardrobe at home (the user, 16 November 2026, with a photo of a fiesta neckerchief
## worn point down the back: "Un pañuelo del color de la peña con el graffiti estampado detrás"): rolled round the neck
## and knotted at the front, its point hanging down the back, lying on it, with the peña's logo printed on the cloth
## (assets/creador/panuelo_<id>.png, tools/creador/panuelos.py).
const PANUELO_IDS := ["nietos", "croquetilla", "bordillo", "centradito", "costrola", "al_prao"]      # (creator.gd PENA_IDS)
static var _panuelo_mats := {}
func _panuelo(pena: int, hex: int) -> void:
	var top_id: int = int(look.get("top", 0))
	var pad := _neck_pad(top_id, true)
	var cpad := _collar_pad(top_id, true)
	var gp := pad * _girth
	var roll := _acc("ring", hex, Vector3(0, 0.945, 0.0), Vector3((0.352 + cpad) * _girth, 0.42, (0.352 + cpad) * _girth))       # the roll round the neck
	roll.rotation.x = 0.12
	var front := _r(0.9) + 0.038 + gp
	_acc("ball", hex, Vector3(0, 0.9, front), Vector3(0.075, 0.06, 0.05))                                      # the knot...
	for sx in [-1.0, 1.0]:                                                                                        # ...and its two ends
		var end := _acc("cone", hex, Vector3(sx * 0.05, 0.82, front - 0.004), Vector3(0.05, 0.13, 0.02))
		end.rotation = Vector3(0.0, 0.0, PI + sx * 0.35)
	# the point down the back: a triangle of cloth laid over the body (a cone), narrowing to its tip
	var id: String = PANUELO_IDS[clampi(pena, 0, PANUELO_IDS.size() - 1)]
	if not _panuelo_mats.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_texture = Parts.texture("res://assets/creador/panuelo_%s.png" % id)
		if m.albedo_texture == null:
			m.albedo_color = Parts.col(hex)
		m.roughness = 1.0
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.6
		_panuelo_mats[id] = m
	const ROWS := 8
	const COLS := 8
	const TOP := 0.955               # where it comes out from under the roll
	const TIP := 0.4                 # how far down the back the point reaches
	const SPAN := 1.12               # how far round the back it reaches at the top, either way (radians)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(u: float, v: float) -> Array:
		var ang: float = PI + (u - 0.5) * 2.0 * SPAN * (1.0 - v)
		var yy: float = lerpf(TOP, TIP, v)
		var rr: float = _r(yy) + 0.026 + 0.014 * (1.0 - v) + gp + _extra_surface(top_id, ang, yy)
		return [Vector3(sin(ang) * rr, yy, cos(ang) * rr), Vector2(0.5 + (u - 0.5) * (1.0 - v), v), Vector3(sin(ang), 0.19, cos(ang)).normalized()]
	for r in range(ROWS):
		for c in range(COLS):
			var q: Array = [at.call(float(c) / COLS, float(r) / ROWS), at.call(float(c + 1) / COLS, float(r) / ROWS),
				at.call(float(c + 1) / COLS, float(r + 1) / ROWS), at.call(float(c) / COLS, float(r + 1) / ROWS)]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal(q[k][2])
				st.set_uv(q[k][1])
				st.add_vertex(q[k][0])
	var cloth := MeshInstance3D.new()
	cloth.mesh = st.commit()
	cloth.material_override = _panuelo_mats[id]
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inner.add_child(cloth)

## The peña's T-shirt, from the wardrobe at home (the user, 16 November 2026: "Aparte del pañuelo el armario también
## tiene una camiseta básica con el logo de la peña y su color principal"): the plain T-shirt (the body in the peña's
## colour) with the peña's logo printed across the chest, lying on the body (a cone) as the neckerchief lies on the back.
const PENA_TEE := 21                         # top
static var _print_mats := {}
func _pena_print(pena: int, lift := 0.01) -> void:
	var id: String = PANUELO_IDS[clampi(pena, 0, PANUELO_IDS.size() - 1)]
	if not _print_mats.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_texture = Parts.texture("res://assets/penas/%s.png" % id)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 1.0
		m.albedo_color = Color(0.96, 0.96, 0.96)       # (a print on cotton, a touch duller than the paint on a wall)
		_print_mats[id] = m
	var m: StandardMaterial3D = _print_mats[id]
	var aspect := 1.0
	if m.albedo_texture != null:
		aspect = float(m.albedo_texture.get_width()) / float(m.albedo_texture.get_height())
	const TALL := 0.36                       # how tall the print is
	const MID := 0.66                        # the height of its middle
	var wide := TALL * aspect
	var r_mid := _r(MID) + 0.01
	var span := wide / r_mid                 # (radians round the body)
	const ROWS := 6
	const COLS := 10
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(u: float, v: float) -> Array:
		var ang: float = (u - 0.5) * span
		var yy: float = MID + (0.5 - v) * TALL
		var rr: float = _r(yy) + lift
		return [Vector3(sin(ang) * rr, yy, cos(ang) * rr), Vector2(u, v), Vector3(sin(ang), 0.19, cos(ang)).normalized()]
	for row in range(ROWS):
		for c in range(COLS):
			var q: Array = [at.call(float(c) / COLS, float(row) / ROWS), at.call(float(c + 1) / COLS, float(row) / ROWS),
				at.call(float(c + 1) / COLS, float(row + 1) / ROWS), at.call(float(c) / COLS, float(row + 1) / ROWS)]
			for k in [0, 1, 2, 0, 2, 3]:            # (clockwise, seen from in front)
				st.set_normal(q[k][2])
				st.set_uv(q[k][1])
				st.add_vertex(q[k][0])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inner.add_child(mi)

## walk with real collisions: slides along walls, cars and trees
## (People are carried a hand's breadth over the ground while they move and set down again where they end up: the
## slope of the street is then never an obstacle, and walls, cars and trees still are.)
## In a jump they are carried as high as their feet are, over a kerb or a pavement's wall (see hop).
func walk(dir: Vector2, speed: float) -> void:
	var air := _hop_air()
	var was := global_position.y
	global_position.y = _stand(p, was, air, false) + CLEAR
	velocity = Vector3(dir.x * speed, 0.0, dir.y * speed)
	# (the player can jump on to a car: its shape stops a jump that does not clear it, car.gd. Nobody else jumps at one)
	if air > 0.0 and (car_floor.is_valid() or not _car_ahead(velocity * get_physics_process_delta_time() + Vector3(dir.x, 0.0, dir.y) * 0.1)):
		global_position.y += air
	move_and_slide()
	global_position.y = _stand(p, was, air, true)

## On a car (the user, 17 Nov 2026: "Me gustaría poder subirme a un capó de un salto"): the player stands on the roof, the
## bonnet or the boot of a car under them if their feet are up there already -- a jump that has cleared it, or standing on
## it -- and comes off it walking over its edge (the rest of the way down a fall). `car_floor`: game.gd car_floor_at,
## [the car, the height of its top there] or null; only the player has one.
var car_floor := Callable()
var on_car = null                          # the car stood on, if it is one (it carries you: game.gd _ride_car)
var _raised := false                       # standing on something over the ground (a car, a parapet, a low wall)
const CAR_STEP := 0.35                     # how far under a car's top the feet may be and still go up on to it
func _stand(q: Vector2, was: float, air: float, final: bool) -> float:
	var ground := MapData.foot(q)
	if not car_floor.is_valid():
		return ground
	var top = car_floor.call(q, was + air)
	if top != null and float(top[1]) > ground + 0.05 and was + air >= float(top[1]) - CAR_STEP:
		if final:
			on_car = top[0]
			_raised = true
		return float(top[1])
	if final:
		if _raised and _hop <= 0.0 and was - ground > 0.3:      # walked off it: the rest of the way down is a fall
			_drop = maxf(_drop, was - ground)
			_drop_v = 0.0
		on_car = null
		_raised = false
	return ground

## move without sliding (thrown through the air). Returns true if it hit something.
func shove(delta_pos: Vector2) -> bool:
	if knock_over:
		p += delta_pos
		global_position.y = MapData.foot(p)
		return false
	global_position.y = MapData.foot(p) + CLEAR
	var hit := move_and_collide(Vector3(delta_pos.x, 0.0, delta_pos.y)) != null
	global_position.y = MapData.foot(p)
	return hit

## Every part is written only when it has moved: writing a position, even the one it already has, sends every piece
## under that part off to be placed again, and a body is fifty pieces (the user's 2K at 30-odd fps, 16 Nov 2026).
## `bob`: the little rise and fall of somebody standing about (nobody sees it from more than a few metres off).
func anim(moving: bool, dt: float, speed: float, bob := true) -> void:
	_clock += dt
	var was_c := cos(_walk)
	var sp := speed if moving else 0.0
	if run_k > 0.5 and sp < 2.0 and _brake_t <= 0.0:      # pulled up short from a run (not from a stroll)
		_brake_t = BRAKE_FOR
		_push_t = 0.0
	if sp >= run_from and _vel_s < 1.0 and _push_t <= 0.0:      # off from standing into a run
		_push_t = PUSH_FOR
	_vel_s = lerpf(_vel_s, sp, 1.0 - exp(-5.0 * dt))
	run_k = move_toward(run_k, clampf((sp - run_from) / (run_full - run_from), 0.0, 1.0), dt * (7.0 if _brake_t > 0.0 else 3.2))
	var surge := 0.0
	if _push_t > 0.0:
		_push_t = maxf(0.0, _push_t - dt)
		surge += sin((1.0 - _push_t / PUSH_FOR) * PI)
	if _brake_t > 0.0:
		_brake_t = maxf(0.0, _brake_t - dt)
		surge -= sin((1.0 - _brake_t / BRAKE_FOR) * PI)
	var rk := run_k
	_walk += dt * ((9.0 + speed * (1.0 - rk * 0.18)) if moving else 0.0)      # (at a run the strides are longer, not only quicker)
	var s := sin(_walk) if moving else 0.0
	var c := cos(_walk) if moving else 0.0
	step_foot = 0
	if moving and rk > 0.35:                     # a foot coming down at the front of its stride
		if was_c > 0.0 and c <= 0.0:
			step_foot = -1
		elif was_c < 0.0 and c >= 0.0:
			step_foot = 1
	var stride := 0.22 + rk * 0.13
	var kick := rk * 0.36                        # the heel up behind, as it swings through
	# (each foot's own x, as it was made: read back from the foot it drifted, frame after frame, once the twist below
	# moved it -- the feet walked off on their own, the user, 30 Nov 2026: "Los pies se separan y se van del jugador")
	if not _fl.has_meta("x0"):
		_fl.set_meta("x0", _fl.position.x)
		_fr.set_meta("x0", _fr.position.x)
	var fl := Vector3(float(_fl.get_meta("x0")), 0.13 + maxf(0.0, s) * 0.1 + kick * maxf(0.0, c) * maxf(0.0, -s), 0.05 + s * stride)
	var fr := Vector3(float(_fr.get_meta("x0")), 0.13 + maxf(0.0, -s) * 0.1 + kick * maxf(0.0, -c) * maxf(0.0, s), 0.05 - s * stride)
	var hx := _hx * (1.0 - rk * 0.2)             # running arms: in close, elbows bent, hip to chest against the feet
	if physique!="":
		hx = _hx*(1.0-rk*0.05)
	var hl := Vector3(-hx, 0.68 + rk * (0.09 + 0.13 * maxf(0.0, -s)), -s * (0.2 + rk * 0.1))
	var hr := Vector3(hx, 0.68 + rk * (0.09 + 0.13 * maxf(0.0, s)), s * (0.2 + rk * 0.1))
	var twist := -RUN_TWIST * rk * s             # the shoulders go round with the arm that is forward; the hips do not
	if twist != 0.0:
		fl = fl.rotated(Vector3.UP, -twist)
		fr = fr.rotated(Vector3.UP, -twist)
	var lean := RUN_LEAN * rk + SURGE_LEAN * surge + (0.14 if rub_t > 0.0 else 0.0)      # (bent a little over a sore back)
	var tilt := Vector3(lean, twist, 0.0)
	if physique==Silhouette.TERNESCO and moving:
		tilt.z = 0.056*c*(1.0-0.42*rk)
	if absf(tilt.x) < 0.002 and absf(tilt.y) < 0.002 and absf(tilt.z) < 0.002:
		tilt = Vector3.ZERO
	if not vis.rotation.is_equal_approx(tilt):
		vis.rotation = tilt
	var squash := rk * pow(1.0 - absf(s), 3.0) if moving else 0.0      # landing: a little down and out
	# Standing, they breathe: a little taller and broader from the feet up, and down again, the soles where they are
	# (the user, 2 Dec 2026: «solo parece que flotan arriba y abajo (levitando un poco separando los pies del suelo)»;
	# it was the whole body going up and down 1.5 cm, feet and all)
	var breath: float = sin(_clock * 1000.0 / 420.0 * _rate + _off) if bob and not moving else 0.0
	var sq := Vector3(1.0 + squash * 0.04 + breath * 0.007, 1.0 - squash * 0.06 + breath * 0.013, 1.0 + squash * 0.04 + breath * 0.007)
	if squash < 0.01 and breath == 0.0:
		sq = Vector3.ONE
	if not inner.scale.is_equal_approx(sq):
		inner.scale = sq
	if _handheld!=null:
		_handheld.visible = not (guard or phone or hand_at!=null or rub_t>0 or punch>0 or bat_t>0)
		if _handheld.visible:
			hr = YouthWear.grip(look.item,sin(_walk)*0.029 if moving else 0.0)
	if guard:
		hl = Vector3(-0.2, 1.16, 0.44)
		hr = Vector3(0.2, 1.16, 0.44)
	if phone:
		hr = Vector3(0.5, 1.28, 0.12)
	if _carro != null and not phone and not guard:      # (the trolley: its handle in the right hand)
		var want := 1.0 if moving else 0.0
		_carro_k = move_toward(_carro_k, want, dt * 2.5)
		_carro_pose()
		hr = _carro_hand()
	if hand_at != null:
		hr = hand_at
	if rub_t > 0.0:                    # up again after a fall: a hand to the small of the back, rubbing it
		rub_t = maxf(0.0, rub_t - dt)
		hr = Vector3(_hx * 0.5, 0.6 + sin(_clock * 1000.0 / 90.0) * 0.06, -0.34)
	if _phone.visible != phone:
		_phone.visible = phone
	if punch > 0.0:                    # right hand shoots forward and back
		punch = maxf(0.0, punch - dt)
		var k := sin((1.0 - punch / 0.28) * PI)
		hr.z = 0.15 + k * 0.6
		hr.y = 0.68 + k * 0.3
	if bat_t > 0.0 and _bat != null:   # the bat: up over the shoulder, round, and down
		bat_t = maxf(0.0, bat_t - dt)
		bat_pose(1.0 - bat_t / BAT_SWING, _bat)
		_bat.visible = bat_t > 0.0
		hr = _hr.position              # (the swing has put the hand where it goes)
	var iy := lerpf(absf(cos(_walk)) * 0.07, 0.11 * pow(absf(s), 1.5), rk) if moving else 0.0      # (a run: up off the ground between strides; standing, the breath above is a stretch, not a lift)
	if _drop > 0.0 and _hop <= 0.0:
		_drop_v += 22.0 * dt
		_drop = maxf(0.0, _drop - _drop_v * dt)
		iy += _drop
	if _hop > 0.0:
		_hop = maxf(0.0, _hop - dt)
		var up := sin((1.0 - _hop / HOP) * PI)
		var air := _hop_air()                    # (over what is under them now: less up on a pavement, more off one)
		if _hop < HOP * 0.5 and air <= 0.0:      # on the way down, and something higher than where they left is under them: landed
			_hop = 0.0
		elif _hop <= 0.0 and air > 0.05:         # jumped off something: the rest of the way down is a fall
			_drop = air
			_drop_v = 0.0
		iy += air
		fl.y += up * 0.12              # knees up, arms out
		fr.y += up * 0.12
		hl.y += up * 0.25
		hr.y += up * 0.25
	# Keep the torso upright. Offset each ankle independently during the
	# stride, and rotate the soles into the slope in the character's frame.
	if _shoe_grade!=Vector2.ZERO and _hop<=0 and _drop<=0 and y<=0 and set_down:
		var grade := _shoe_grade.rotated(h)
		var normal := Vector3(-grade.x,1.0,-grade.y).normalized()
		var angle := Quaternion(Vector3.UP,normal)
		var ankle := 0.13*(1.0/normal.y-1.0)
		fl.y += grade.dot(Vector2(fl.x,fl.z))+ankle
		fr.y += grade.dot(Vector2(fr.x,fr.z))+ankle
		_fl.quaternion = angle
		_fr.quaternion = angle
		_shoes_tilted = true
	elif _shoes_tilted:
		_fl.quaternion = Quaternion.IDENTITY
		_fr.quaternion = Quaternion.IDENTITY
		_shoes_tilted = false
	if not _fl.position.is_equal_approx(fl):
		_fl.position = fl
	if not _fr.position.is_equal_approx(fr):
		_fr.position = fr
	if not _hl.position.is_equal_approx(hl):
		_hl.position = hl
	if not _hr.position.is_equal_approx(hr):
		_hr.position = hr
	if absf(inner.position.y - iy) > 0.00001:
		inner.position.y = iy
	if _carro != null:                           # (the trolley's wheels stay on the ground under the bob)
		_carro.position.y = 0.085 - iy
	_blink_tick(dt)

## Held in a pose by a scene (state "busy", scene_idle): alive all the same, without touching the feet or the hands it
## was posed with -- the breath, the blinks, a slow shift of weight, and a punch thrown in a cheer (the user, 5 Dec 2026:
## "En las cinemáticas dejaría la animación de idle de los NPCs, queda muy estático si no, y que lleven distintos tiempos")
func idle_tick(dt: float) -> void:
	_clock += dt
	var breath: float = sin(_clock * 1000.0 / 420.0 * _rate + _off)
	var sq := Vector3(1.0 + breath * 0.007, 1.0 + breath * 0.013, 1.0 + breath * 0.007)
	if not inner.scale.is_equal_approx(sq):
		inner.scale = sq
	if absf(inner.rotation.x) < 0.01 and absf(inner.rotation.z) < 0.06:      # (standing up: a slow sway from foot to foot)
		inner.rotation.z = sin(_clock * 0.8 * _rate + _off * 1.7) * 0.022
	if punch > 0.0:
		punch = maxf(0.0, punch - dt)
		var k := sin((1.0 - punch / 0.28) * PI)
		_hr.position = Vector3(_hx, 0.68 + k * 0.3, 0.15 + k * 0.6) if punch > 0.0 else Vector3(_hx, 0.68, 0.0)
	_blink_tick(dt)

## Ring colours keep the fists visible against these big heads and the crowd.
func box_gloves(colour := -1) -> void:
	var mat := FigureLight.finish(Parts.mat(int(look.get("skin", 0xf6c9a0)) if colour < 0 else colour))
	for hand in [_hl, _hr]:
		hand.material_override = mat
		var bare := HAND_SIZE if physique=="" else Silhouette.hand_size(physique)
		hand.scale = bare if colour < 0 else Vector3(0.18, 0.17, 0.20)

## Final hand positions for the ring, after the ordinary standing animation.
func box_hands(left: Vector3, right: Vector3) -> void:
	_hl.position = left
	_hr.position = right

## The head turns towards `at` (a spot on the map), as far as a neck goes and no further; with nothing to look at
## (null), or with it behind them, it comes back to the front. The body goes on facing wherever it was going.
func look_at_spot(at, dt: float) -> void:
	var want := 0.0
	if at != null:
		var to: Vector2 = (at as Vector2) - p
		var turn := angle_difference(h, atan2(to.x, to.y))
		if absf(turn) < 2.3 and to.length_squared() > 0.09:      # (not craning at what is right behind)
			want = clampf(turn, -NECK_TURN, NECK_TURN)
	var now := lerp_angle(neck.rotation.y, want, 1.0 - exp(-7.0 * dt))
	if absf(now - neck.rotation.y) > 0.002:
		neck.rotation.y = now

func sync() -> void:
	if rotation.y != h:                # (writing a transform, even the same one, sends every part of the model off to be updated)
		rotation.y = h
	var lift := y + _sink()
	if vis.position.y != lift:
		vis.position.y = lift

## On a pavement the figure goes down to the pavement's own sheet, which the world draws 6 cm under the ground people
## stand at (MapData.sunk; the user, 27 Nov 2026: "Parece que levita el jugador"). Only the figure: the body, the
## camera and whatever is measured from the ground stay put. Not on a deck, a car or anything else that holds them at
## a height of its own, not up in the air, and worked out again only when they have moved and are near enough to see.
## Only somebody out in the street (`set_down`: the player and the townspeople, npc.gd): a figure stood somewhere by
## hand -- a statue, a mannequin, a chess piece, a portrait -- stays where it was put.
## Off the streets too (the user, 1 Dec 2026, after the cars: «Sucede con la gente también?» ... «Si, bájala también»): on
## the bare earth, a field or a dirt track the figure goes down to the sheet drawn there (MapData.drawn_depth, 9 to 18
## cm, 0 wherever a pavement's sinking is the one that counts), by SINK_STEP a frame, so a kerb of the sheets is a step
## and not a jump.
const SINK_SEEN := 60.0
const SINK_STEP := 0.03
var set_down := false
var _sunk := 0.0
var _sunk_want := 0.0
var _sunk_drawn := false        # what it goes to is the earth's (eased), not a pavement's (as before: at once, on its own slope)
var _sunk_p := Vector2.INF
var _sunk_gen := 0              # (MapData.built_gen when it was last worked out)
func _sink() -> float:
	if not set_down or Engine.get_process_frames() - MapData.sunk_hold_at < 3:
		_shoe_grade = Vector2.ZERO
		_sunk = 0.0
		_sunk_want = 0.0
		_sunk_p = Vector2.INF
		return 0.0
	if y > 0.0:
		return _sunk * maxf(0.0, 1.0 - y / 0.3)
	var q := p
	if _sunk_gen != MapData.built_gen:          # (the drawn squares worked out since -- on another core while the town loads,
		_sunk_gen = MapData.built_gen          #  MapData _built_check --: looked at again, even standing still)
		_sunk_p = Vector2.INF
	if Engine.get_process_frames() - MapData.sunk_eye_at < 3 and q.distance_squared_to(MapData.sunk_eye) > SINK_SEEN * SINK_SEEN:
		_sunk_p = Vector2.INF          # (looked at again when they are near)
		return _sunk
	if q.distance_squared_to(_sunk_p) > 0.0009:
		var first: bool = _sunk_p == Vector2.INF
		_sunk_p = q
		var ground := MapData.height(q)
		var on_ground := absf(global_position.y-ground)<0.004
		var was_drawn := _sunk_drawn
		_sunk_drawn = false
		_shoe_grade = Vector2.ZERO if on_ground else MapData.shoe_grade(q)
		var up := global_position.y-ground
		var pavement := on_ground or (up>0.0 and up<0.11 and absf(MapData._up(q)-up)<0.004 and not MapData.on_deck(q))
		var measured := MapData.walk_surface(q,ground) if pavement else -INF
		if is_finite(measured):
			_sunk_want = measured-up
		elif on_ground and MapData.on_corner(q):
			_sunk_want = preload("res://scripts/aceras_esquinas.gd").FLOOR
		else:
			_sunk_want = MapData.sunk(q) if on_ground else 0.0
			if on_ground and _sunk_want == 0.0:
				_sunk_want = -MapData.drawn_depth(q)
				_sunk_drawn = _sunk_want != 0.0
		if first or absf(_sunk - _sunk_want) > 0.3 or not (was_drawn or _sunk_drawn):
			_sunk = _sunk_want
	if _sunk != _sunk_want:
		_sunk = move_toward(_sunk, _sunk_want, SINK_STEP)
	return _sunk

# ================= knocked over: the tumble, lying there and getting up again =================
# The user, 30 Nov 2026: "los personajes cuando los atropeyas y salen volando giran sobre su eje en los pies. Quedaría
# más natural si fueses sobre su cintura y botasen un poco. Y además si tuvieran animación de levantarse (girarse
# bocabajo y usar su manos para levantarse)". So: the tumble turns about the waist, never lets the head or the feet
# into the ground (the lowest point of them sets how high the waist rides), they settle face up or face down, and get
# up: rolled over onto the front if they lie face up, a push up on both hands, and up onto their feet. And, on the
# user's yes to my four ideas the same night ("Me parecen genial tus cuatro ideas"): stars round the head while they
# lie there dazed, dust where they land on bare earth (game.gd), a hand to the small of the back or an insult once up
# (game.gd), and you yourself going down the same way in the ham riot (motin.gd). Here: the poses, for anybody (the
# townspeople's flight and its state are npc.gd's); only the inner node, the hands and the stars are moved.
const WAIST := 0.62              # the pivot, inside the figure (the body's middle)
const LIE_Y := 0.35              # how high the waist is when lying on the ground (half a body's thickness)
const HEAD_TOP := 0.98           # from the waist to the top of the head
const DOWN_SETTLE := 0.25        # the last of the landing: from however they came down to flat
const DOWN_LIE := 1.8            # how long they lie there, all told, before they start getting up
const DOWN_ROLL := 0.5           # rolling over onto the front, if they landed face up
const DOWN_PUSH := 0.55          # the push up on both hands
const DOWN_RISE := 0.6           # and up onto the feet
const PUSHED := 1.0              # how far up (from flat, radians off the upright) the push up gets them
const RUB_FOR := 1.6             # a hand to the small of the back, once up
var fall_a := 0.0                # the tumble about the waist (radians, about the figure's own x; -PI/2 = face up)
var fall_up := true              # lying face up (false: face down)
var fall_t := 0.0                # time on the ground so far
var _fall_from := 0.0
var rub_t := 0.0                 # > 0: rubbing the small of the back (seconds left; anim)
var _stars: Node3D = null
static var _star_tex: ImageTexture = null

## how high the waist must be for nothing to be under the ground, tumbled `a` about it
static func waist_h(a: float) -> float:
	var c := cos(a)
	return maxf(LIE_Y, maxf(WAIST * c, -HEAD_TOP * c + 0.1))

## the figure tumbled `a` about its waist and lifted clear of the ground (y = 0 is where its lowest point touches)
func tumble_pose(a: float) -> void:
	var b := Basis(Vector3.RIGHT, a)
	var w := Vector3(0.0, WAIST, 0.0)
	inner.transform = Transform3D(b, w - b * w + Vector3(0.0, waist_h(a) - WAIST, 0.0))
	if inner.scale != Vector3.ONE:
		inner.scale = Vector3.ONE

## how long, all told, they are on the ground (sc: the whole of it quicker or slower)
func down_for(face_up := true, sc := 1.0) -> float:
	return (DOWN_LIE + (DOWN_ROLL if face_up else 0.0) + DOWN_PUSH + DOWN_RISE) * sc

static func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

## Face down and `th` off the upright, the feet's place on the ground drawn in under them as they come up
## (th = PI/2 is the same pose as lying face down after the tumble).
func _rise_pose(th: float) -> void:
	var s := sin(th)
	inner.transform = Transform3D(Basis(Vector3.RIGHT, th), Vector3(0.0, LIE_Y * s, -WAIST * s))

## a hand put on the ground under its shoulder, wherever the body is (side: -1 left, 1 right)
func _hand_down(side: float) -> Vector3:
	var shoulder: Vector3 = inner.transform * Vector3(side * _hx, 1.0, 0.1)
	var on_ground := Vector3(shoulder.x + side * 0.06, 0.06, shoulder.z)
	return inner.transform.affine_inverse() * on_ground

## The pose `t` seconds after they hit the ground, come down tumbled `from_a`, face up or down. Face up, it goes as far
## as the end of the roll (rolled right over they lie face down the other way round: whoever keeps the time turns
## them half round and goes on face down, npc.gd down_tick). Returns true once they are back on their feet (the inner
## node as it was, the hands where they hang).
func fall_pose(t: float, face_up: bool, from_a: float, sc := 1.0) -> bool:
	var flat := -PI / 2.0 if face_up else PI / 2.0
	# A robbed driver starts flat, with an extra hold before the normal fall clock.
	var settled := t > DOWN_SETTLE * sc * 0.5 or is_equal_approx(from_a,flat)
	if t < DOWN_SETTLE * sc:                             # coming down flat
		tumble_pose(lerp_angle(from_a, flat, _ease(t / (DOWN_SETTLE * sc))))
		dazed(settled)
		return false
	if t < DOWN_LIE * sc:
		tumble_pose(flat)
		dazed(true)
		_hl.position = Vector3(-_hx - 0.16, WAIST, 0.0)
		_hr.position = Vector3(_hx + 0.16, WAIST, 0.0)
		return false
	t -= DOWN_LIE * sc
	if face_up:                                          # over onto the front, about the body's length
		var r := PI * _ease(t / (DOWN_ROLL * sc))
		tumble_pose(flat)
		var waist := Vector3(0.0, LIE_Y, 0.0)
		var turn := Basis(Vector3.FORWARD, -r)
		inner.transform = Transform3D(turn, waist - turn * waist) * inner.transform
		dazed(r < PI*0.5)
		_hl.position = Vector3(-_hx - 0.1, WAIST + 0.1, 0.0)
		_hr.position = Vector3(_hx + 0.1, WAIST + 0.1, 0.0)
		return false
	dazed(false)
	if t < DOWN_PUSH * sc:                               # a push up on both hands
		_rise_pose(lerpf(PI / 2.0, PUSHED, _ease(t / (DOWN_PUSH * sc))))
		_hl.position = _hand_down(-1.0)
		_hr.position = _hand_down(1.0)
		return false
	t -= DOWN_PUSH * sc
	if t < DOWN_RISE * sc:                               # and up, the hands leaving the ground as they come up
		var k := _ease(t / (DOWN_RISE * sc))
		_rise_pose(lerpf(PUSHED, 0.0, k))
		_hl.position = _hand_down(-1.0).lerp(Vector3(-_hx, 0.68, 0.0), minf(1.0, k * 1.6))
		_hr.position = _hand_down(1.0).lerp(Vector3(_hx, 0.68, 0.0), minf(1.0, k * 1.6))
		return false
	stand_up()
	return true

## back on their feet as if nothing had happened
func stand_up() -> void:
	inner.transform = Transform3D.IDENTITY
	fall_a = 0.0
	fall_t = 0.0
	dazed(false)
	_hl.position = Vector3(-_hx, 0.68, 0.0)
	_hr.position = Vector3(_hx, 0.68, 0.0)

## Three little stars going round over the head while they lie there dazed (my idea 1, the user's yes).
func dazed(on: bool) -> void:
	if not on:
		if _stars != null and _stars.visible:
			_stars.visible = false
		return
	if _stars == null:
		_stars = Node3D.new()
		_stars.name = "stars"
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = _star_texture()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var q := QuadMesh.new()
		q.size = Vector2(0.32, 0.32)
		q.material = mat
		for k in range(3):
			var s := MeshInstance3D.new()
			s.mesh = q
			s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_stars.add_child(s)
		vis.add_child(_stars)
	var starting := not _stars.visible or _star_t==0.0
	_stars.visible = true
	# Keep the halo above the silhouette, including from the high driving
	# camera. Depth testing still lets a wall hide the stars.
	var head: Vector3 = inner.transform * neck.transform * Vector3(0.0,1.38,0.0)
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var axes := Basis.IDENTITY
	if camera:
		var view := vis.to_local(camera.global_position)-head
		if view.length_squared()>0.01:
			var up := vis.global_basis.inverse()*camera.global_basis.y
			axes = Basis.looking_at(-view,up)
	_stars.transform = Transform3D(axes,head+axes.y*1.03)
	_star_t += get_process_delta_time()      # (game time too, its own: lying down there may be no anim())
	var a0 := _star_t * 4.2
	for k in range(3):
		var a := a0 + TAU * k / 3.0
		(_stars.get_child(k) as Node3D).position = Vector3(cos(a)*0.61,sin(a)*0.20,sin(a)*0.36)
	if starting:
		_stars.reset_physics_interpolation()

static func _star_texture() -> ImageTexture:
	if _star_tex != null:
		return _star_tex
	var n := 32
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var pts := PackedVector2Array()
	for k in range(10):
		var a := -PI / 2.0 + PI * k / 5.0
		var r := 15.0 if k % 2 == 0 else 6.5
		pts.append(Vector2(16.0 + cos(a) * r, 16.5 + sin(a) * r))
	var inner_pts := PackedVector2Array()
	for k in range(10):
		var a := -PI / 2.0 + PI * k / 5.0
		var r := 11.0 if k % 2 == 0 else 4.4
		inner_pts.append(Vector2(16.0 + cos(a) * r, 16.5 + sin(a) * r))
	for y in range(n):
		for x in range(n):
			var q := Vector2(x + 0.5, y + 0.5)
			if Geometry2D.is_point_in_polygon(q, inner_pts):
				img.set_pixel(x, y, Color(1.0, 0.86, 0.2))
			elif Geometry2D.is_point_in_polygon(q, pts):
				img.set_pixel(x, y, Color(0.45, 0.3, 0.12))
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	_star_tex = ImageTexture.create_from_image(img)
	return _star_tex

# ================= knocked over: shared player physics & animation (NPC-style) =================
var knock_state := ""            # "" | "fly" | "down"
var knock_vel := Vector2.ZERO
var knock_vy := 0.0
var knock_spin := 0.0
var knock_t := 0.0
var knock_cool := 0.0

func is_knocked() -> bool:
	return knock_state != ""

## thrown clean over whatever is in front (off a motorbike: recadera.gd), until the first touch of the ground
var knock_over := false

func knock_launch(vel2: Vector2, vy0: float, spin0: float) -> void:
	knock_over = false
	knock_state = "fly"
	knock_vel = vel2
	knock_vy = vy0
	knock_spin = spin0
	fall_a = 0.0
	fall_t = 0.0
	_fall_from = 0.0
	fall_up = true
	rub_t = 0.0
	if vel2.length() > 0.1:
		h = atan2(-vel2.x, -vel2.y)

func knock_clear() -> void:
	var was := is_knocked() or fall_t > 0.0 or fall_a != 0.0
	knock_state = ""
	knock_over = false
	knock_vel = Vector2.ZERO
	knock_vy = 0.0
	knock_spin = 0.0
	knock_t = 0.0
	knock_cool = 0.0
	y = 0.0
	if was:
		stand_up()
		sync()

func knock_tick(dt: float, on_land := Callable()) -> bool:
	if knock_cool > 0.0:
		knock_cool = maxf(0.0, knock_cool - dt)
	if knock_state == "fly":
		knock_vy -= 22.0 * dt
		y += knock_vy * dt
		fall_a = wrapf(fall_a + knock_spin * dt, -PI, PI)
		tumble_pose(fall_a)
		if vis.rotation != Vector3.ZERO:
			vis.rotation = Vector3.ZERO
		_hl.position = Vector3(-_hx - 0.12, 1.12, 0.12)
		_hr.position = Vector3(_hx + 0.12, 1.12, 0.12)
		if shove(knock_vel * dt):
			knock_vel *= -0.3
		if y <= 0.0 and knock_vy < 0.0:
			y = 0.0
			knock_over = false
			var hard := knock_vy < -3.0
			if on_land.is_valid():
				on_land.call(p, hard)
			if hard:
				knock_vy *= -0.4
				knock_vel *= 0.55
				knock_spin *= 0.6
				Sfx.noise(0.08, -20.0)
			else:
				knock_state = "down"
				fall_t = 0.0
				_fall_from = wrapf(fall_a, -PI, PI)
				fall_up = _fall_from < 0.0
				knock_spin = 0.0
				knock_t = down_for(fall_up)
		sync()
		return true
	if knock_state == "down":
		fall_t += dt
		knock_t -= dt
		if fall_up and fall_t >= DOWN_LIE + DOWN_ROLL:
			h = wrapf(h + PI, -PI, PI)
			rotation.y = h
			reset_physics_interpolation()
			fall_up = false
			fall_t -= DOWN_ROLL
			_rise_pose(PI / 2.0)
			inner.reset_physics_interpolation()
		if fall_pose(fall_t, fall_up, _fall_from):
			knock_state = ""
			knock_cool = 0.6
			rub_t = RUB_FOR
			sync()
			return false
		sync()
		return true
	return false

## Ángelus. The forelock dips in the middle, narrows towards the tie and leaves the temples shaved.
static func _combed_point(u: float, t: float) -> Vector3:
	var a := deg_to_rad(lerpf(32.0 + 17.0 * smoothstep(0.0, 0.9, absf(u)), 143.0, t))
	var x := u * lerpf(0.26, 0.075, smoothstep(0.38, 1.0, t)) + 0.025 * sin(t * TAU)
	var r := 0.546 - 0.061 * pow(absf(u), 8.0) - 0.057 * (1.0 - smoothstep(0.0, 0.1, t))
	var yz := sqrt(r*r - x*x)
	return Vector3(x, 1.38 + yz*sin(a), yz*cos(a))

func _rapado_con_nudo(hair: int) -> void:
	_rasurado(hair)
	var cap := SurfaceTool.new()
	var locks := SurfaceTool.new()
	cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	locks.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev: Array[Vector3] = []
	for i in range(17):
		var row: Array[Vector3] = []
		for j in range(17):
			var p := _combed_point(i/8.0-1.0, j/16.0)
			row.append(p)
			if i>0 and j>0:
				for v in [prev[j-1],prev[j],p,prev[j-1],p,row[j-1]]:
					cap.set_normal((v - Vector3.UP*1.38).normalized())
					cap.add_vertex(v)
		if i in [2,5,9,13,14]:
			_add_strand(locks,row,0.008,0.003,5)
		prev = row
	# Loose ends below the knot, curling out from the nape.
	for s in [-1,0,1]:
		_add_strand(cap,[Vector3(0,1.79,-0.43),Vector3(s*0.043,1.69,-0.51),
			Vector3(s*0.061,1.56,-0.58),Vector3(s*0.048+0.02,1.43,-0.61),
			Vector3(s*0.03+0.06,1.33+absf(s)*0.065,-0.56)],0.051,0.009)
	for st in [cap,locks]:
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = Parts.mat(hair if st==cap else _mix(hair,0xa27b63,0.24))
		neck.add_child(mi)
	_add("ball",0x181519,Vector3(0,1.766,-0.41),Vector3(0.108,0.094,0.079))
	for side in [-1,1]:
		_add("ball",hair,Vector3(side*0.052,1.828,-0.46),Vector3(0.099,0.102,0.097)).rotation.z = side*0.3
