extends "res://scripts/obra.gd"
## The bus station (the user, 28 Nov 2026, with a street map and a red line round it and the park north of it: "Ponte
## ahora con la estación de autobuses y el parque que hay detrás... que a la estación se pueda pasar"): the station
## inside the loop between the Calle del Cristo, the Travesía del Cristo and the Calle de Solos del Toledillo, east
## of the hermitage of the Cristo del Prado. Built by hand from Catastro's two parts of it (4687001VJ5648N: part 2 is
## the roof's outline, part 1 the building under it), the IGN's orthophoto and Street View (November 2024 from the
## Calle del Cristo, the roundabout and the Calle de Solos del Toledillo; 2023 along the loop on its north side).
##
## What it is: a long roof of grey sheet on slender brown columns, 47 m by 18, with a faceted round end either way:
## along its sides a thin eave with the sheet showing above it, round its ends a deep band of ribbed sheet. Under its
## south half, the building: a white round drum at the west end (the bar, its terrace closed in with white frames and
## clear sheets), a straight body of brick with a band of barred windows, a quarter drum of brick at the east end; over
## the brick, cream ribbed sheet up to the roof. The north half is open: the platform along the wall and the bays
## notched into it, where the coaches stand under the roof. On the south, the pavement with its benches and the
## station's sign, and across the service road a taller roof on four columns over the crossing (the saffron fair's
## banner hangs from its far end). It is walked under and round; the building itself is shut (its doors are drawn).
##
## The map: the generic block Catastro's parts made is not raised once READY says so (tools/bake_godot.py,
## ESTACION_RC); the relief is left as it is. The ground falls over a metre from the north side to the south and
## rises to the east: the roof and the brick's top are level, the walls and columns go down to the ground, the
## paving is laid on the ground itself (cut along the relief's facets), each door's sill is at the ground before it
## and the north side's windows are set by the ground of the platform. The paving is whatever the loop of streets
## leaves inside it, as the game lays them (each stretch a capsule of MapData.fitted_hw).
## Frame (u, v): u along the building from the west drum's middle (0) to the east, v from the roof's north edge (0)
## to the south; y = 0 the ground before the main door, on the south.
##
## Two states (the user, 9 Dec 2026: «Haz una versión "abandonada" de la estación de autobuses, me gustaría que fuese
## otra zona desbloqueable del juego, como Sala Cavernas»; then: unlocked with 30 P.C. at its door, shut while
## abandoned, a rusted coach in the bays, the park abandoned too). The game starts with it abandoned: the roof's sheet
## rusted with sheets gone, the columns rusted, the windows broken or boarded, the doors boarded up («CERRADO» sprayed
## on the main one), the bar's letters fallen, the terrace's sheets torn, the lamps dead, weeds and litter, the peñas'
## tags, one old coach rusting on blocks in a bay and no other; its inside cannot be entered. set_restored(true) shows
## it as it was built first (the Sumar and the Bolsa, the bar El Stop, the lamps, the way in). Both are built at the
## start (nodes "nuevo" and "viejo"), the ground once for both; their solids are the same but for the coaches. Paying
## at its door is Sistemas's (as the Sala Cavernas's); user arg --estacion-arreglada boots it restored.

const READY := true                 # (tools/bake_godot.py: the map leaves the plot to this script once this says so)
const NAME := "ESTACIÓN DE AUTOBUSES"
const A := Vector2(361.6, 493.2)
const EU := Vector2(0.8351, 0.5501)
const EV := Vector2(-0.5501, 0.8351)
const LEN := 28.8                   # the roof's straight part (u 0 to LEN)
const WID := 18.45                  # how wide the roof is (v 0 to WID)
const C := 9.225                    # its middle: the ridge
const MID := 9.24                   # the building's north wall
const SOUTH := 15.5                 # ...and its south wall
const RB := 6.26                    # the drums' radius
const END := 10.0                   # how far each end of the roof reaches past the straight part
const EAVE := 5.0                   # the roof's underside at its edges
const RISE := 1.3                   # ...and how much higher at the ridge
const SKIN := 0.1
const BRICK := 3.3                  # the top of the brick (the cream sheet goes on up to the roof)
const DOWN := -2.4                  # the walls go down to here
const BAY := 5.76                   # from column to column along the sides
const DentroS = preload("res://scripts/estacion_dentro.gd")
const Pancarta = preload("res://scripts/pancarta.gd")      # the fair banners' one text (data/pancarta.json)
const BUS := "res://assets/estacion/bus.glb"        # the coaches' model
const BUS_S := 0.052                # ...and its size in the game: 8.2 m long, 2.34 wide, 2.54 tall
const COACHES := [[1, "SUMAR", 0x1b3a7a, 0xe8792a, ""], [3, "BOLSA", 0xf4f4f0, 0xf2c230, "res://assets/estacion/bus_bolsa.png"]]     # which bay, its name, the letters' colour, its stripe's, its paint (none: the model's own white)
const PU0 := 11.1                   # the roof over the crossing: from here...
const PU1 := 17.45                  # ...to here along u
const PH := 6.4                     # its eaves
const PRISE := 0.85
const WHITE := 0xf2f0ea
const FRAME := 0xf4f4f0             # white window frames
const PILLAR := 0x9b6c5d            # the columns and girders: brown, faded to pink
const EDGE := 0x6b4a3c              # the eaves' board
const WOOD := 0x8a5a36
const BLUE := 0x1f4f9c
const RED := 0xb5261e
const RUST := 0x6e4636              # the columns and girders, abandoned
const WRECK_BAY := 2                # the bay of the rusted coach
## the rusted coach's paint: the model's palette (five flat blocks of colour) with each block turned to rust or dirt
const WRECK_PAINT := [[Rect2i(0, 0, 128, 256), Color(0.227, 0.251, 0.243)], [Rect2i(128, 0, 63, 128), Color(0.188, 0.165, 0.149)], [Rect2i(191, 0, 65, 128), Color(0.573, 0.408, 0.282)],
	[Rect2i(128, 128, 63, 128), Color(0.408, 0.196, 0.118)], [Rect2i(191, 128, 65, 128), Color(0.502, 0.306, 0.173)]]
const TAGS := ["bordillo", "nietos", "al_prao", "croquetilla"]  # the peñas' tags sprayed on it, abandoned (assets/penas/)
## the middle of the streets round it, on the map: the service loop, the street on its east, the service road on its south
const RING: Array = [Vector2(355.3, 519.4), Vector2(343.5, 511.4), Vector2(340.4, 508.0), Vector2(337.9, 502.6), Vector2(337.9, 498.9), Vector2(338.8, 495.0), Vector2(340.6, 491.4),
	Vector2(343.2, 488.4), Vector2(346.5, 486.1), Vector2(350.3, 484.6), Vector2(354.2, 484.0), Vector2(358.2, 484.4), Vector2(362.0, 485.8), Vector2(385.9, 500.7), Vector2(389.2, 502.9),
	Vector2(392.0, 505.8), Vector2(393.9, 509.4), Vector2(395.0, 513.3), Vector2(396.5, 521.2), Vector2(389.6, 527.8), Vector2(386.3, 530.2), Vector2(378.0, 534.8), Vector2(361.3, 523.4)]

var door: Vector2                   # before its main door, on the map
var blocks: Array = []              # the outlines of what it builds, on the map (the little map, the self-test)
var lamps: Array = []
var columns := 0
var openings := 0                   # windows and doors
var bays := 0                       # the coaches' bays
var coaches: Array = []             # the coaches that stand in them: {name, ring: its four corners on the map, mid}
var shut := 0                       # how many stretches of the station's loop are shut to the traffic
var dentro                          # its inside (estacion_dentro.gd)
var island := PackedVector2Array()  # the ground inside the loop, on the map
var pad := PackedVector2Array()     # the islet across the service road, where the crossing's roof stands
var porch_far := 28.8               # where its far columns stand (v)
var paved := 0.0                    # square metres of paving really laid (the triangles' own area)
var apron := 0.0                    # ...of the coaches' asphalt
var pad_laid := 0.0                 # ...of the islet
var lost := 0.0                     # ...that would not be laid (a piece that would not be triangulated)
var _caps: Array = []               # the streets' asphalt round it, each stretch a capsule on the map
var restored := false               # as it was built first (the Sumar and the Bolsa, El Stop, the way in), or abandoned
var wreck: Dictionary = {}          # the rusted coach of the abandoned station: {ring: its four corners on the map, mid}
var wreck_saffron := Vector2.ZERO   # the hidden saffron under it, on the map (id "estacion_bus"; the user, 9 Dec 2026: «Visto bueno con azafrán»)
var boards := 0                     # windows and doors boarded up, abandoned
var broken := 0                     # windows broken, abandoned
var sheets_gone := 0                # the roof's sheets gone, abandoned
var weeds := 0                      # the tufts of weeds, abandoned
var litter := 0
var _old := false                   # building the abandoned station
var _into: Node3D = null            # the node of the state being built
var _state := {}                    # "nuevo" / "viejo" -> its node
var _own_solids := false            # what is being built now stops you only in its own state (the coaches)
var _shapes := {"nuevo": [], "viejo": []}       # ...those solids
var _ring_cols: Array = []          # the roof's columns in order, round it

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":
			m = Tex.mat("brick_wall_003@0.9", Color(1.0, 0.86, 0.78))
		"blanco":           # the bar's end, painted
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.94, 0.9)), 0.1)
		"chapa":            # the roof's grey sheet
			m = _ribbed(Color(0.66, 0.69, 0.7), 0.3)
		"fascia":           # the band round the ends: grey gone green
			m = _ribbed(Color(0.6, 0.66, 0.6), 0.25)
		"crema":            # the cream sheet over the brick and under the roof
			m = _ribbed(Color(0.95, 0.9, 0.74), 0.25)
		"clara":            # the pale sheet of the roof over the crossing
			m = _ribbed(Color(0.9, 0.9, 0.86), 0.3)
		"baldosa":          # the salmon paving
			m = W._tmat(0xc9917f, "pavement", 1.2)
		"asfalto":
			m = W._tmat(0x6f6c73, "asphalt", 3.0)
		"bordillo":
			m = Tex.mat("granular_concrete", Color(0.82, 0.8, 0.76))
		"isleta":           # the islet's painted concrete
			m = W._tmat(0x8ea58a, "pavement", 1.5)
		"vidrio":
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.25, 0.31, 0.35)
			gm.roughness = 0.25
			gm.metallic_specular = 0.6
			m = gm
		"plastico", "poli":         # the terrace's clear sheets, its roof
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.93, 0.95, 0.95, 0.3 if String(key) == "plastico" else 0.75)
			pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pm.cull_mode = BaseMaterial3D.CULL_DISABLED
			pm.roughness = 0.2
			m = pm
		"foco":
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.98, 0.92)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.96, 0.86)
			fm.emission_energy_multiplier = 1.5
			m = fm
		"pancarta":         # the fair's banner: its cloth is every banner's (pancarta.gd, data/pancarta.json)
			m = Pancarta.tela()
		# abandoned
		"chapa_v":          # the roof's sheet, rusted
			m = _ribbed(Color(0.55, 0.47, 0.41), 0.3)
		"fascia_v":
			m = _ribbed(Color(0.5, 0.49, 0.43), 0.25)
		"crema_v":          # the cream sheet, dirty and streaked
			m = _ribbed(Color(0.79, 0.71, 0.56), 0.25)
		"clara_v":
			m = _ribbed(Color(0.72, 0.7, 0.64), 0.3)
		"blanco_v":         # the bar's end, gone grey
			m = Tex.mat("painted_plaster_wall", Color(0.76, 0.74, 0.69))
		"plastico_v", "poli_v":
			var pv := StandardMaterial3D.new()
			pv.albedo_color = Color(0.74, 0.73, 0.66, 0.45 if String(key) == "plastico_v" else 0.85)
			pv.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pv.cull_mode = BaseMaterial3D.CULL_DISABLED
			pv.roughness = 0.6
			m = pv
		"tabla":            # the boards nailed over windows and doors
			m = Tex.mat("weathered_planks", Color(0.78, 0.72, 0.63))
		"hierba":
			m = W._tmat(0x748a44, "leaf", 1.0)
		"seca":
			m = W._tmat(0x9c8c58, "leaf", 1.0)
		"vidrio_v":         # what glass is left, dirty
			var gv := StandardMaterial3D.new()
			gv.albedo_color = Color(0.3, 0.34, 0.33)
			gv.roughness = 0.5
			gv.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = gv
		_:
			if key is String and (key as String).begins_with("tag_"):        # a peña's tag sprayed on it (assets/penas/), as cuevas.gd's
				var tm := StandardMaterial3D.new()
				tm.albedo_texture = Parts.texture("res://assets/penas/%s.png" % String(key).substr(4))
				tm.albedo_color = Color(0.85, 0.83, 0.8)
				tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				tm.alpha_scissor_threshold = 0.4
				tm.roughness = 1.0
				tm.metallic_specular = 0.0
				tm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				m = tm
			else:
				return super(key)
	_mats[key] = m
	return m

## the abandoned station's own key for a surface that changes with it
func _k(key: String) -> String:
	return key + "_v" if _old and key in ["chapa", "fascia", "crema", "clara", "blanco", "plastico", "poli"] else key

## the columns' and girders' colour
func _pil() -> int:
	return RUST if _old else PILLAR

## a number from 0 to 1 that a spot always gives (which window is boarded, which sheet is gone: never the rng)
static func _hash(x: float) -> float:
	return fposmod(sin(x * 12.9898 + 78.233) * 43758.5453, 1.0)

## The two states share their solids: the abandoned one's are not made again (but for what stands only in one of them,
## built with _own_solids: those come and go with their state)
func solid(mid: Vector3, size: Vector3, turn := 0.0) -> void:
	if _old and not _own_solids:
		return
	super(mid, size, turn)
	if _own_solids and _into != null:
		var bd := _solids()
		(_shapes[String(_into.name)] as Array).append(bd.get_child(bd.get_child_count() - 1))

## its words go with the state being built
func _text(s: String, at: Vector3, px: int, hex: int, pixel := 0.004) -> Label3D:
	var l := super(s, at, px, hex, pixel)
	if _into != null:
		remove_child(l)
		_into.add_child(l)
	return l

## a picture on the wall being built (a peña's tag), x0..x1 and y0..y1, out z
func _pic(x0: float, x1: float, y0: float, y1: float, z: float, key) -> void:
	pieces += 1
	quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), key, Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])

## ribbed sheet: a rib every `pitch` metres, upright on walls and down the slope on roofs
func _ribbed(base: Color, pitch: float) -> StandardMaterial3D:
	var img := Image.create(8, 2, false, Image.FORMAT_RGB8)
	for x in range(8):
		var c := base.darkened(0.24) if x == 0 else (base.darkened(0.08) if x == 1 or x == 7 else base)
		img.set_pixel(x, 0, c)
		img.set_pixel(x, 1, c)
	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	sm.uv1_triplanar = true
	sm.uv1_scale = Vector3.ONE / pitch
	sm.roughness = 0.6
	sm.metallic = 0.15
	return sm

# ---------------- the coaches ----------------
## Two coaches in the bays behind (the user, 28 Nov 2026: "pon un par en las dársenas de detrás. Uno que sea un Sumar
## (en vez de un Samara) y otro un Bolsa en vez de un ALSA"): a free model ("Bus" by Poly by Google, CC-BY 3.0:
## assets/estacion/CREDITOS.txt, readied by tools/estacion/autocar.py), nose in along a bay's slanted kerb, one white
## and one blue, each with its made-up name on both sides and behind. They are short (8.2 m): the lane behind the bays
## is 5 m of asphalt and a longer one would shut it; as it is their tails stand in it, which is why the traffic keeps
## out of the station's loop (_close_loop). They stand still and stop you.
func _coaches() -> void:
	var scene: PackedScene = load(BUS)
	if scene == null:
		return
	var d := Vector2(3.2, 5.0).normalized()         # along a bay's slanted kerb, nose in
	var n := Vector2(d.y, -d.x)                     # across, away from that kerb
	var wide := 45.0 * BUS_S                        # (the model's own measures: 45 wide with no mirrors, 157.46 long, 48.81 tall; its sides' panels 21.1 from its middle; its axles 39.5 before and 48 behind it)
	var length := 157.46 * BUS_S
	var tall := 48.81 * BUS_S
	var gap := 0.35
	for c in COACHES:
		var u0: float = 0.9 + BAY * int(c[0])
		var t := (4.1 - n.x * (gap + wide)) / d.x                       # (its off front corner 20 cm short of the bay's straight kerb)
		var lf := Vector2(u0, -0.6) + d * t + n * gap                    # its front corner by the slanted kerb...
		var rf := lf + n * wide
		var lr := lf - d * length
		var rr := rf - d * length
		var mid := (lf + rr) / 2.0
		var front_g: float = ground(mid.x + d.x * 39.5 * BUS_S, mid.y + d.y * 39.5 * BUS_S)
		var back_g: float = ground(mid.x - d.x * 48.0 * BUS_S, mid.y - d.y * 48.0 * BUS_S)
		var g := (front_g * 48.0 + back_g * 39.5) / 87.5 + 0.03          # (on the asphalt, its wheels where the ground is: it leans as the apron does)
		var pitch := -atan2(front_g - back_g, 87.5 * BUS_S)
		var bus: Node3D = scene.instantiate()
		bus.transform = Transform3D((Basis(Vector3.UP, atan2(d.x, d.y)) * Basis(Vector3.RIGHT, pitch)).scaled_local(Vector3.ONE * BUS_S), Vector3(mid.x, g, mid.y))
		if String(c[4]) != "":
			for mi in bus.find_children("*", "MeshInstance3D", true, false):
				var m0 := (mi as MeshInstance3D).get_active_material(0)
				if m0 is BaseMaterial3D:
					var m1 := m0.duplicate() as BaseMaterial3D
					m1.albedo_texture = load(String(c[4]))
					(mi as MeshInstance3D).set_surface_override_material(0, m1)
		_into.add_child(bus)
		_own_solids = true
		solid(Vector3(mid.x, g + tall / 2.0, mid.y), Vector3(wide, tall, length), atan2(d.x, d.y))
		_own_solids = false
		var inset := (22.5 - 21.1) * BUS_S                               # (how far in from its widest its sides' panels are)
		for side in [[lr, lf], [rf, rr]]:                                # its name and a stripe along each side, between the axles...
			var ln := face(side[0], side[1], g)
			var mx: float = ln * (78.73 - 4.0) / 157.46 if side[0] == lr else ln * (78.73 + 4.0) / 157.46
			box(mx - 1.75, 17.0 * BUS_S, -inset, 3.5, 0.05, 0.016, int(c[3]))
			var l := _text(String(c[1]), Vector3(mx, 11.4 * BUS_S, -inset + 0.02), 104, int(c[2]), 0.005)
			l.double_sided = false
		var back := face(rr, lr, g)                                      # ...and behind, under the rear glass
		var l2 := _text(String(c[1]), Vector3(back / 2.0, 17.5 * BUS_S, 0.014), 56, int(c[2]), 0.005)
		l2.double_sided = false
		home()
		coaches.append({"name": String(c[1]), "ring": PackedVector2Array([map_at(lf.x, lf.y), map_at(rf.x, rf.y), map_at(rr.x, rr.y), map_at(lr.x, lr.y)]), "mid": map_at(mid.x, mid.y)})

## The station's loop is its own service street, one way: in by the front, round the bar and out behind the bays,
## where the coaches' tails stand in it. The traffic keeps out of it (Sistemas, 28 Nov 2026: cars took it, "si no los
## quieres, MapData.block(s) en sus tramos"); you may still drive in.
func _close_loop() -> void:
	var middle := map_at(LEN / 2.0, MID)
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0 or String(sg.road["h"]) != "service":
			continue
		var half: Vector2 = (sg.a + sg.b) / 2.0
		if half.distance_to(middle) > 70.0:
			continue
		for i in range(RING.size()):
			if Geometry2D.get_closest_point_to_segment(half, RING[i], RING[(i + 1) % RING.size()]).distance_to(half) < 0.5:
				MapData.block(sg)
				shut += 1
				break

func build(world) -> void:
	W = world
	level = MapData.height(map_at(14.3, SOUTH + 0.6))
	transform = Transform3D(Basis(Vector3(EU.x, 0, EU.y), Vector3.UP, Vector3(EV.x, 0, EV.y)), Vector3(A.x, level, A.y))
	W.add_child(self)
	door = map_at(14.3, SOUTH + 0.9)
	_island()
	_grounds()                          # (the ground: the same in both states)
	home()
	_commit()
	for st in ["nuevo", "viejo"]:
		_old = st == "viejo"
		_into = Node3D.new()
		_into.name = st
		add_child(_into)
		_tools = {}
		var keep := [columns, openings, yard.size(), lamps.size()]
		_ring_cols.clear()
		_body()
		_columns()
		_roof()
		_porch()
		_terrace()
		_things()
		if _old:
			_wreck()
			_ruin()
		else:
			_coaches()
		home()
		_commit_merged(_into)
		_tools = {}
		if _old:                        # (what is counted is the station's: once)
			columns = keep[0]
			openings = keep[1]
			yard.resize(keep[2])
			lamps.resize(keep[3])
		_state[st] = _into
	_old = false
	_into = null
	_tell_map()
	_close_loop()
	dentro = DentroS.new()              # its inside, the waiting room and the ticket window (estacion_dentro.gd): by the green arrow before the glass door
	dentro.build(world, map_at(14.3, SOUTH + 0.6), map_at(14.3, SOUTH + 2.0), atan2(EV.x, EV.y))
	set_restored(OS.get_cmdline_user_args().has("--estacion-arreglada"))

## Abandoned or as it was built first. Restored, its inside is open (no hours: the user gave none), its lamps light,
## the Sumar and the Bolsa stand in the bays; abandoned, it is shut and only the rusted coach is there.
func set_restored(on: bool) -> void:
	restored = on
	for st in _state:
		(_state[st] as Node3D).visible = (st == "nuevo") == on
	for st in _shapes:
		for cs in _shapes[st]:
			(cs as CollisionShape3D).disabled = (st == "nuevo") != on
	for p in lamps:
		if on and not W.lamp_spots.has(p):
			W.lamp_spots.append(p)
		elif not on:
			W.lamp_spots.erase(p)
	if dentro != null:
		dentro.open = on
	var pq = W.get("estacion_parque")         # (the park behind it goes with it: estacion_parque.gd)
	if pq != null and pq.has_method("set_restored"):
		pq.set_restored(on)

## where to stand to have it restored (paying at its main door, boarded up while it is abandoned): Sistemas's
func fix_spot() -> Vector2:
	return door


# ---------------- the frame ----------------
## a spot of the station (u, v) on the map
func map_at(u: float, v: float) -> Vector2:
	return A + EU * u + EV * v

## a spot of the map in the station's frame
func to_uv(p: Vector2) -> Vector2:
	var d := p - A
	return Vector2(d.dot(EU), d.dot(EV))

func _mp(uv_pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in uv_pts:
		out.append(map_at(q.x, q.y))
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out

func _rect(u0: float, v0: float, u1: float, v1: float) -> Array:
	return [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]

## the seven corners of one end of the roof, from its north side round to its south (`grow`: that much farther out)
func _end(u0: float, way: float, grow := 0.0) -> Array:
	var out: Array = []
	for k in range(7):
		var t := PI * k / 6.0
		out.append(Vector2(u0 + way * (END + grow) * sin(t), C - (C + grow) * cos(t)))
	return out

## the roof's outline (u, v)
func canopy(grow := 0.0) -> Array:
	var east: Array = _end(LEN, 1.0, grow)
	east.reverse()
	return _end(0.0, -1.0, grow) + east

## the building's outline (u, v)
func body_ring() -> Array:
	var out: Array = []
	for k in range(11):                 # the west drum, from its north round to its south
		out.append(_drum_pt(PI * k / 10.0))
	for k in range(5, -1, -1):          # the quarter drum at the east end, from the south wall round to the north wall
		var s := PI / 2.0 * k / 5.0
		out.append(Vector2(LEN + RB * cos(s), MID + RB * sin(s)))
	out.append(Vector2(0.0, MID))
	return out

## a point of the west drum (t: 0 its north, a quarter turn its west, half a turn its south)
func _drum_pt(t: float, r := RB) -> Vector2:
	return Vector2(-r * sin(t), MID - r * cos(t))

## how high the roof's underside is over a spot of the straight part
func _under(v: float) -> float:
	return EAVE + RISE * (1.0 - absf(v - C) / C)

# ---------------- laying things on the ground ----------------
## a flat thing lying on the ground with this outline (u, v), `lift` over it, cut along the relief's facets
func _lay(uv_pts: Array, lift: float, key) -> void:
	_lay_map(_mp(uv_pts), lift, key)

## ...and says how many square metres it really laid (the triangles' own area, on the map)
func _lay_map(wpoly: PackedVector2Array, lift: float, key, retry_local := false) -> float:
	var laid := 0.0
	if wpoly.size() < 3:
		return laid
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var cell := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet in [PackedVector2Array([cell, cell + Vector2(g, 0), cell + Vector2(g, g)]), PackedVector2Array([cell, cell + Vector2(g, g), cell + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for piece in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					if idx.is_empty() and retry_local:
						# A crack a few centimetres wide may lose precision hundreds
						# of metres from the origin. Use local coordinates only to find
						# the indices. The original points still sit on the facet.
						var relative := PackedVector2Array()
						for vertex in piece:
							relative.append(vertex - piece[0])
						idx = Geometry2D.triangulate_polygon(relative)
					if idx.is_empty():              # (a piece it will not triangulate, pinched to no width somewhere: shrunk a hair and grown back it comes apart into sound ones)
						var got := 0.0
						var tris: Array = []            # (gathered first and laid once: the two ways never lie on each other)
						for small: PackedVector2Array in _outer(Geometry2D.offset_polygon(piece, -0.002)):
							for sound: PackedVector2Array in _outer(Geometry2D.offset_polygon(small, 0.002)):
								var idx2 := Geometry2D.triangulate_polygon(sound)
								for t in range(0, idx2.size(), 3):
									tris.append([sound[idx2[t]], sound[idx2[t + 1]], sound[idx2[t + 2]]])
									got += absf((sound[idx2[t + 1]] - sound[idx2[t]]).cross(sound[idx2[t + 2]] - sound[idx2[t]])) / 2.0
						if got < _area(piece) - 0.001:      # (nor that: its convex parts, each a fan -- the engine writes an error in the log when it cannot, so this comes last)
							var fans: Array = []
							var fanned := 0.0
							for part: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(piece):
								for t in range(1, part.size() - 1):
									fans.append([part[0], part[t], part[t + 1]])
									fanned += absf((part[t] - part[0]).cross(part[t + 1] - part[0])) / 2.0
							if fanned > got:
								tris = fans
								got = fanned
						for tr: Array in tris:
							tri(_on(tr[0], lift), _on(tr[1], lift), _on(tr[2], lift), key, Vector3.UP)
						laid += got
						lost += maxf(0.0, _area(piece) - got)
						continue
					for t in range(0, idx.size(), 3):
						tri(_on(piece[idx[t]], lift), _on(piece[idx[t + 1]], lift), _on(piece[idx[t + 2]], lift), key, Vector3.UP)
						laid += absf((piece[idx[t + 1]] - piece[idx[t]]).cross(piece[idx[t + 2]] - piece[idx[t]])) / 2.0
	return laid

## no random furniture on that ground, no car parked at random (world.sin_muebles: Rect2s): the ground itself, in
## bands two metres deep, each as wide as the ground is across its middle -- not its bounding box, which would take
## in the streets round it
func _no_furniture(ground_poly: PackedVector2Array) -> void:
	if W.get("sin_muebles") == null or ground_poly.size() < 3:
		return
	var lo := ground_poly[0]
	var hi := ground_poly[0]
	for q in ground_poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var z := lo.y
	while z < hi.y:
		var mid := z + 1.0
		var x0 := INF
		var x1 := -INF
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ground_poly, PackedVector2Array([Vector2(lo.x - 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid + 0.01), Vector2(lo.x - 1.0, mid + 0.01)])):
			for q in part:
				x0 = minf(x0, q.x)
				x1 = maxf(x1, q.x)
		if x1 - x0 > 1.0:
			W.sin_muebles.append(Rect2(Vector2(x0 + 0.3, z), Vector2(x1 - x0 - 0.6, 2.0)))
		z += 2.0

## a spot on the map as a point of the frame, `lift` over the ground there
func _on(w: Vector2, lift: float) -> Vector3:
	var f := to_uv(w)
	return Vector3(f.x, MapData.height(w) - level + lift, f.y)

## the outlines among those pieces (a hole comes the other way round)
func _outer(list: Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in list:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			out.append(p)
	return out

## those pieces with every cutter taken out of them
func _minus(polys: Array, cutters: Array) -> Array:
	for c: PackedVector2Array in cutters:
		var kept: Array = []
		for p: PackedVector2Array in polys:
			kept.append_array(_cut(p, c))
		polys = kept
	return polys

## One piece less one cutter. A cutter lying wholly inside the piece would leave a hole (and the hole is not a piece:
## the outline would be kept whole, the cutter's patch then lying on it): the piece is split in two through the
## cutter's middle first, so that the cut reaches an edge of each half.
func _cut(p: PackedVector2Array, c: PackedVector2Array, depth := 0) -> Array:
	var res := Geometry2D.clip_polygons(p, c)
	var hole := false
	for r in res:
		if Geometry2D.is_polygon_clockwise(r):
			hole = true
	if not hole or depth > 3:
		return _outer(res)
	var lo := c[0]
	var hi := c[0]
	for q in c:
		lo = lo.min(q)
		hi = hi.max(q)
	var mx := (lo.x + hi.x) / 2.0
	var out: Array = []
	for half in [PackedVector2Array([Vector2(mx - 1e5, -1e5), Vector2(mx, -1e5), Vector2(mx, 1e5), Vector2(mx - 1e5, 1e5)]), PackedVector2Array([Vector2(mx, -1e5), Vector2(mx + 1e5, -1e5), Vector2(mx + 1e5, 1e5), Vector2(mx, 1e5)])]:
		for h: PackedVector2Array in _outer(Geometry2D.intersect_polygons(p, half)):
			out.append_array(_cut(h, c, depth + 1))
	return out

func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(p.size()):
		s += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	return absf(s) / 2.0

## The ground inside the loop: what the streets round the station leave, as the game lays them. And the islet across
## the service road on the south, under the far end of the crossing's roof.
func _island() -> void:
	var mid := map_at(LEN / 2.0, MID)
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0:
			continue
		if MapData.seg_point(sg, mid).distance_to(mid) > 70.0:
			continue
		var d: Vector2 = sg.b - sg.a
		if d.length() < 0.01:
			continue
		var hw: float = MapData.fitted_hw(sg)
		var th := atan2(d.y, d.x)
		var poly := PackedVector2Array()
		for k in range(9):
			var t := th - PI / 2.0 + PI * k / 8.0
			poly.append(sg.b + Vector2(cos(t), sin(t)) * hw)
		for k in range(9):
			var t := th + PI / 2.0 + PI * k / 8.0
			poly.append(sg.a + Vector2(cos(t), sin(t)) * hw)
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		_caps.append(poly)
	var ring := PackedVector2Array(RING)
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	for p: PackedVector2Array in _minus([ring], _caps):
		if Geometry2D.is_point_in_polygon(map_at(14.0, 17.5), p):
			island = p
	var um := (PU0 + PU1) / 2.0
	for p: PackedVector2Array in _minus([_mp(_rect(PU0 - 2.2, 25.0, PU1 + 2.2, 31.2))], _caps):
		if Geometry2D.is_point_in_polygon(map_at(um, 30.4), p):
			pad = p
	if pad.size() >= 3:                 # the far columns: on the islet, half a metre in from the asphalt
		var v := 26.0
		while v < 30.6:
			if Geometry2D.is_point_in_polygon(map_at(PU0 + 0.3, v - 0.5), pad) and Geometry2D.is_point_in_polygon(map_at(PU1 - 0.3, v - 0.5), pad):
				break
			v += 0.1
		porch_far = clampf(v, 28.6, 30.6)

func _grounds() -> void:
	if island.size() < 3:
		return
	_no_furniture(island)
	var north := _mp(_rect(-90.0, -90.0, 130.0, MID))
	var south := _mp(_rect(-90.0, MID, 130.0, 90.0))
	var apron_box := _mp(_rect(-5.5, -90.0, 34.0, MID))
	var plat := _mp(canopy(0.6))
	var notches: Array = []
	for k in range(5):
		var u0 := 0.9 + BAY * k
		notches.append(_mp([Vector2(u0, -3.0), Vector2(u0 + 4.3, -3.0), Vector2(u0 + 4.3, 3.2), Vector2(u0 + 3.2, 4.4), Vector2(u0, -0.6)]))
		bays += 1
	var paving: Array = _outer(Geometry2D.intersect_polygons(island, south))
	var asphalt: Array = []
	for p: PackedVector2Array in _outer(Geometry2D.intersect_polygons(island, north)):
		paving.append_array(_outer(Geometry2D.clip_polygons(p, apron_box)))
		for q: PackedVector2Array in _outer(Geometry2D.intersect_polygons(p, apron_box)):
			paving.append_array(_outer(Geometry2D.intersect_polygons(q, plat)))
			asphalt.append_array(_outer(Geometry2D.clip_polygons(q, plat)))
	paving = _minus(paving, notches)
	for nt: PackedVector2Array in notches:
		for p: PackedVector2Array in _outer(Geometry2D.intersect_polygons(nt, island)):
			asphalt.append_array(_outer(Geometry2D.intersect_polygons(p, plat)))
	for p: PackedVector2Array in paving:
		paved += _lay_map(p, 0.06, "baldosa")
	for p: PackedVector2Array in asphalt:
		apron += _lay_map(p, 0.03, "asfalto")
	# the kerbs: round the island where it is paved, along the platform's edge and round each bay
	for i in range(island.size()):
		var a := island[i]
		var b := island[(i + 1) % island.size()]
		var m := to_uv((a + b) / 2.0)
		if m.y > MID or m.x < -5.5 or m.x > 34.0 or Geometry2D.is_point_in_polygon((a + b) / 2.0, plat):
			_kerb(a, b, 0.17)
	var edge: Array = [Vector2(0.0, -0.6)]
	for k in range(5):
		var u0 := 0.9 + BAY * k
		edge.append(Vector2(u0, -0.6))
		_kerb_uv([edge[-2], edge[-1]])
		_kerb_uv([Vector2(u0, -0.6), Vector2(u0 + 3.2, 4.4), Vector2(u0 + 4.3, 3.2), Vector2(u0 + 4.3, -0.6)])
		edge.append(Vector2(u0 + 4.3, -0.6))
	_kerb_uv([edge[-1], Vector2(LEN, -0.6)])
	_kerb_uv([Vector2(0.0, -0.6), _end(0.0, -1.0, 0.6)[1]])
	_kerb_uv([Vector2(LEN, -0.6), _end(LEN, 1.0, 0.6)[1]])
	# the islet across the service road, and the crossing painted between the two
	if pad.size() >= 3:
		pad_laid = _lay_map(pad, 0.06, "isleta")
		for i in range(pad.size()):
			_kerb(pad[i], pad[(i + 1) % pad.size()], 0.17, pad)
	var v := SOUTH + 6.0
	while v < porch_far:
		for piece: PackedVector2Array in _minus([_mp(_rect(PU0 + 1.2, v, PU1 - 1.2, v + 0.5))], [island, pad] if pad.size() >= 3 else [island]):
			_lay_map(piece, 0.02, WHITE)
		v += 1.0

## a kerb along a to b (on the map), what of it lies on `within`
func _kerb(a: Vector2, b: Vector2, half: float, within := PackedVector2Array()) -> void:
	if a.distance_to(b) < 0.02:
		return
	if within.size() < 3:
		within = island
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * half
	var q := PackedVector2Array([a - d * 0.02 - n, b + d * 0.02 - n, b + d * 0.02 + n, a - d * 0.02 + n])
	if Geometry2D.is_polygon_clockwise(q):
		q.reverse()
	for piece: PackedVector2Array in _outer(Geometry2D.intersect_polygons(q, within)):
		_lay_map(piece, 0.085, "bordillo")

## a kerb along those points (u, v)
func _kerb_uv(pts: Array) -> void:
	for i in range(pts.size() - 1):
		_kerb(map_at(pts[i].x, pts[i].y), map_at(pts[i + 1].x, pts[i + 1].y), 0.08)

# ---------------- the building ----------------
## how high the ground is before a spot of the wall being built (x along it), over the station's floor
func _gy(x: float, out := 0.5) -> float:
	var q := _xf * Vector3(x, 0, out)
	return ground(q.x, q.z)

## A stretch of wall on the frame being built: brick (or the bar's white) with its windows and doors up to BRICK, the
## cream sheet from there to the roof (top0 at its left end, top1 at its right). wins: Rect2; doors: [x, width, head, kind].
func _facade(ln: float, top0: float, top1: float, wins: Array, doors: Array, key = "ladrillo", bars := true) -> void:
	var holes: Array = []
	var drs: Array = []
	for r: Rect2 in wins:
		holes.append(r)
	for d in doors:
		var sill: float = _gy(float(d[0]) + float(d[1]) / 2.0) + 0.07
		var r := Rect2(float(d[0]), sill, float(d[1]), float(d[2]) - sill)
		holes.append(r)
		drs.append([r, String(d[3])])
	masonry(0.0, ln, DOWN, BRICK, holes, [], _k(key))
	pieces += 1
	quad(Vector3(0, BRICK, 0), Vector3(ln, BRICK, 0), Vector3(ln, top1, 0), Vector3(0, top0, 0), _k("crema"), Vector3(0, 0, 1))
	for r: Rect2 in wins:
		_ventana(r, bars)
	for d in drs:
		_door(d[0], d[1])
		openings += 1

## a window in its hole, its sill and its bars; abandoned, its glass broken or boarded up
func _ventana(r: Rect2, bars := true) -> void:
	if not _old:
		window(r, FRAME, 0x2a3a44, 0)
	else:
		var w := _xf * Vector3(r.position.x, r.position.y, 0.0)
		window(r, 0xb9b3a5, 0x101213, 0)                # (dirty frames; where the glass was, the dark inside)
		if _hash(w.x * 0.37 + w.z * 0.71) < 0.5:
			_boards(r)
		else:                                           # what is left of the glass: two shards
			var z := -DEEP + 0.046
			tri(Vector3(r.position.x + 0.05, r.end.y - 0.05, z), Vector3(r.position.x + 0.05, r.end.y - r.size.y * 0.55, z), Vector3(r.position.x + r.size.x * 0.4, r.end.y - 0.05, z), "vidrio_v", Vector3(0, 0, 1))
			tri(Vector3(r.end.x - 0.05, r.position.y + 0.05, z), Vector3(r.end.x - r.size.x * 0.45, r.position.y + 0.05, z), Vector3(r.end.x - 0.05, r.position.y + r.size.y * 0.4, z), "vidrio_v", Vector3(0, 0, 1))
			broken += 1
	box(r.position.x - 0.05, r.position.y - 0.06, -0.03, r.size.x + 0.1, 0.05, 0.09, 0xa9a397 if _old else 0xcfc9bb)
	if bars:
		grille(r, 0.09, 0x4a3226 if _old else IRON)
	openings += 1

## boards nailed across a hole, a little askew, out over the wall's face
func _boards(r: Rect2) -> void:
	var n := maxi(2, int(r.size.y / 0.3))
	for i in range(n):
		var y := r.position.y + (r.size.y - 0.2) * (i + 0.5) / n + 0.1
		var tilt := (_hash(y * 3.3 + r.position.x) - 0.5) * 0.16
		bar(Vector3(r.position.x - 0.1, y - tilt, 0.035 + 0.0035 * (i % 2)), Vector3(r.end.x + 0.1, y + tilt, 0.035 + 0.0035 * (i % 2)), 0.025, 0.17, "tabla")
	boards += 1

## a door in its hole: "cristal" glass in white frames, "marron" or "blanca" a sheet door; abandoned, boarded up
func _door(r: Rect2, kind: String) -> void:
	var z := -DEEP + 0.05
	if _old:
		box(r.position.x + 0.01, r.position.y + 0.01, z - 0.03, r.size.x - 0.02, r.size.y - 0.02, 0.05, 0x2a2826)
		box(r.position.x - 0.06, r.position.y, 0.012, r.size.x + 0.12, r.size.y + 0.05, 0.022, 0x9c8a68)      # a sheet of chipboard over it...
		for t in [[0.0, 0.0, 1.0, 1.0], [1.0, 0.0, 0.0, 1.0]]:                                                 # ...two boards across it
			bar(Vector3(r.position.x + r.size.x * t[0], r.position.y + r.size.y * t[1] + 0.1, 0.05 + 0.004 * t[0]), Vector3(r.position.x + r.size.x * t[2], r.position.y + r.size.y * t[3] - 0.1, 0.05 + 0.004 * t[0]), 0.025, 0.17, "tabla")
		bar(Vector3(r.position.x - 0.08, r.position.y + r.size.y * 0.55, 0.072), Vector3(r.end.x + 0.08, r.position.y + r.size.y * 0.55, 0.072), 0.025, 0.17, "tabla")
		box(r.position.x - 0.12, r.position.y - 0.7, -0.02, r.size.x + 0.24, 0.69, 0.42, "bordillo")
		boards += 1
		return
	if kind == "cristal":
		box(r.position.x + 0.012, r.position.y + 0.012, z - 0.03, r.size.x - 0.024, r.size.y - 0.024, 0.03, "vidrio")
		var n := maxi(2, int(round(r.size.x / 1.0)))
		for i in range(n + 1):
			box(r.position.x + (r.size.x - 0.07) * i / n, r.position.y, z - 0.012, 0.07, r.size.y, 0.062, FRAME)
		box(r.position.x + 0.004, r.end.y - 0.08, z - 0.008, r.size.x - 0.008, 0.076, 0.062, FRAME)
		box(r.position.x + 0.004, r.position.y + 0.004, z - 0.008, r.size.x - 0.008, 0.1, 0.062, FRAME)
		if r.size.y > 2.3:              # a fanlight over the leaves
			box(r.position.x + 0.004, r.position.y + 2.1, z - 0.008, r.size.x - 0.008, 0.07, 0.062, FRAME)
	else:
		box(r.position.x + 0.01, r.position.y + 0.01, z - 0.03, r.size.x - 0.02, r.size.y - 0.02, 0.05, 0x6f4a38 if kind == "marron" else FRAME)
		box(r.position.x + r.size.x - 0.16, r.position.y + 1.0, z + 0.016, 0.1, 0.03, 0.04, 0x8f969b)
	# its step, down to the ground (buried where the ground is higher)
	box(r.position.x - 0.12, r.position.y - 0.7, -0.02, r.size.x + 0.24, 0.69, 0.42, "bordillo")

func _body() -> void:
	var wtop := 5.47                    # (just into the roof over the drums' walls)
	var stop := _under(SOUTH) + 0.04
	var rtop := EAVE + RISE + 0.04
	# the south side: the bar's white end, the way in under the crossing's roof, the windows
	var ln := face(Vector2(0.0, SOUTH), Vector2(LEN, SOUTH))
	var holes: Array = [Rect2(0.9, 1.25, 1.5, 1.15), Rect2(3.0, 1.25, 1.5, 1.15), Rect2(18.2, 1.25, 1.9, 1.15), Rect2(20.6, 1.25, 1.9, 1.15), Rect2(23.6, 1.25, 1.9, 1.15), Rect2(26.0, 1.25, 1.9, 1.15)]
	var white := Rect2(0.0, DOWN, 8.2, BRICK - DOWN)
	var sill_bar: float = _gy(5.9) + 0.07
	var sill_main: float = _gy(14.3) + 0.07
	var d_bar := Rect2(5.4, sill_bar, 1.0, 2.2 - sill_bar)
	var d_main := Rect2(11.9, sill_main, 4.8, 2.65 - sill_main)
	masonry(0.0, ln, DOWN, BRICK, holes + [d_bar, d_main], [white], "ladrillo", _k("blanco"))
	pieces += 1
	quad(Vector3(0, BRICK, 0), Vector3(ln, BRICK, 0), Vector3(ln, stop, 0), Vector3(0, stop, 0), _k("crema"), Vector3(0, 0, 1))
	for r: Rect2 in holes:
		_ventana(r)
	_door(d_bar, "blanca")
	_door(d_main, "cristal")
	openings += 2
	if not _old:
		var bar_name := _text("CAFETERÍA EL STOP", Vector3(3.3, 2.78, 0.02), 72, RED, 0.005)      # (the user, 28 Nov 2026: "Lo llamaremos El Stop")
		bar_name.double_sided = false
	else:                               # abandoned: the bar's old letters, faded, some fallen; «CERRADO» sprayed on the main door's boards
		var old_name := _text("CAF  TER A", Vector3(3.3, 2.78, 0.02), 72, 0x9a7068, 0.005)
		old_name.double_sided = false
		var shut_word := _text("CERRADO", Vector3(d_main.position.x + d_main.size.x / 2.0, d_main.position.y + 1.3, 0.095), 96, 0xa3221c, 0.0045)
		shut_word.double_sided = false
		shut_word.rotation.z = 0.05
		_pic(10.45, 11.8, 0.3, 1.55, 0.006, "tag_" + TAGS[0])
		_pic(7.0, 8.0, 0.3, 1.0, 0.006, "tag_" + TAGS[1])
	# the north side: on the platform
	ln = face(Vector2(LEN + RB, MID), Vector2(0.0, MID))
	var base: float = _gy(ln / 2.0)
	var wins: Array = []
	for u in [2.2, 9.0, 11.4, 14.6, 22.4, 25.0, 27.6, 32.4]:
		wins.append(Rect2(ln - u - 1.5, base + 1.3, 1.5, 1.0))
	_facade(ln, EAVE + RISE * (1.0 - RB / END) + 0.04, rtop, wins, [[ln - 6.0 - 1.7, 1.7, base + 2.2, "cristal"], [ln - 18.6 - 1.7, 1.7, base + 2.2, "cristal"], [ln - 30.2 - 0.95, 0.95, base + 2.15, "marron"]])
	for u in [0.5, 1.5]:                # the air conditioners, by the drum (abandoned: one is gone, its brackets left)
		if _old and u > 1.0:
			for x in [ln - u - 0.8, ln - u - 0.2]:
				box(x, base + 2.33, -0.01, 0.04, 0.04, 0.36, 0x5a3a2a)
			continue
		box(ln - u - 0.85, base + 2.35, -0.01, 0.8, 0.6, 0.34, 0xb8b4a8 if _old else 0xdcdcd6)
		box(ln - u - 0.78, base + 2.42, 0.32, 0.5, 0.46, 0.02, 0x5a5d60)
	if _old:
		_pic(ln - 12.6, ln - 10.6, base + 0.35, base + 1.15, 0.006, "tag_" + TAGS[2])
		_pic(ln - 26.0, ln - 24.4, base + 0.25, base + 1.12, 0.006, "tag_" + TAGS[3])
	# the west drum: the bar, white, ten sides
	for i in range(10):
		var p := _drum_pt(PI * i / 10.0)
		var q := _drum_pt(PI * (i + 1) / 10.0)
		ln = face(p, q)
		var w: Array = []
		var d: Array = []
		if i == 1 or i == 9:
			w.append(Rect2(ln / 2.0 - 0.6, 1.3, 1.2, 1.05))
		if i == 3:
			d.append([ln / 2.0 - 0.75, 1.5, 2.25, "cristal"])
		_facade(ln, wtop, wtop, w, d, "blanco")
		if i == 9 and not _old:
			var l := _text("EL STOP", Vector3(ln / 2.0, 2.72, 0.02), 64, RED, 0.005)
			l.double_sided = false
	ln = face(Vector2(0.0, MID), Vector2(0.0, MID - RB))      # its flat side, to the coaches
	_facade(ln, rtop, _under(MID - RB) + 0.04, [Rect2(2.2, _gy(3.0) + 1.3, 1.8, 1.0)], [], "blanco")
	# the quarter drum at the east end: brick, five sides
	for i in range(5):
		var s0 := PI / 2.0 * i / 5.0
		var s1 := PI / 2.0 * (i + 1) / 5.0
		ln = face(Vector2(LEN + RB * cos(s1), MID + RB * sin(s1)), Vector2(LEN + RB * cos(s0), MID + RB * sin(s0)))
		var w: Array = []
		var d: Array = []
		if i == 3:
			w.append(Rect2(ln / 2.0 - 0.6, 1.25, 1.2, 1.15))
		if i == 1:
			d.append([ln / 2.0 - 0.5, 1.0, _gy(ln / 2.0) + 2.2, "marron"])
		_facade(ln, wtop, wtop, w, d)
	home()
	# what you run into
	solid(Vector3(LEN / 2.0, 1.5, (MID + SOUTH) / 2.0), Vector3(LEN, 8.0, SOUTH - MID))
	for sl in [[0.0, 2.2, 5.95], [2.2, 4.2, 5.2], [4.2, 5.5, 3.7], [5.5, 6.26, 1.9]]:
		solid(Vector3(-(sl[0] + sl[1]) / 2.0, 1.5, MID), Vector3(sl[1] - sl[0], 8.0, 2.0 * sl[2]))
		solid(Vector3(LEN + (sl[0] + sl[1]) / 2.0, 1.5, MID + sl[2] / 2.0), Vector3(sl[1] - sl[0], 8.0, sl[2]))

# ---------------- the roof on its columns ----------------
func _col(u: float, v: float, top: float, r := 0.15) -> void:
	var g := ground(u, v)
	drum(Vector3(u, g - 0.5, v), r, r, top - g + 0.5, _pil(), 10)
	drum(Vector3(u, g + 0.05, v), r + 0.09, r + 0.09, 0.03, 0x77706a, 10)
	solid(Vector3(u, g + 1.6, v), Vector3(2.2 * r, 4.2, 2.2 * r))
	yard.append(map_at(u, v))
	columns += 1

## a lattice girder from a to b (its top), `deep` down
func _girder(a: Vector3, b: Vector3, deep := 0.5) -> void:
	var low := Vector3(0, deep, 0)
	bar(a, b, 0.07, 0.07, _pil())
	bar(a - low, b - low, 0.07, 0.07, _pil())
	var n := maxi(2, int(round(a.distance_to(b) / 0.95)))
	for i in range(n):
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		if i % 2 == 0:
			bar(p, q - low, 0.04, 0.04, _pil())
		else:
			bar(p - low, q, 0.04, 0.04, _pil())

func _columns() -> void:
	var inset := 0.4
	for k in range(6):                  # the north side, west to east
		_ring_cols.append(Vector2(BAY * k, inset))
	for side in [[LEN, 1.0], [0.0, -1.0]]:
		var pts: Array = _end(side[0], side[1])
		var mid := Vector2(side[0], C)
		var here: Array = []
		for k in range(1, 6):
			var p: Vector2 = pts[k]
			here.append(p + (mid - p).normalized() * inset)
		if side[1] < 0.0:
			here.reverse()              # (the west end is gone round from the south)
		_ring_cols.append_array(here)
		if side[1] > 0.0:
			for k in range(5, -1, -1):  # the south side, east to west
				_ring_cols.append(Vector2(BAY * k, WID - inset))
	for c: Vector2 in _ring_cols:
		_col(c.x, c.y, EAVE - 0.03)
	for i in range(_ring_cols.size()):
		var a: Vector2 = _ring_cols[i]
		var b: Vector2 = _ring_cols[(i + 1) % _ring_cols.size()]
		_girder(Vector3(a.x, EAVE - 0.06, a.y), Vector3(b.x, EAVE - 0.06, b.y))
	# the trusses' ties across the open sides, a strut or two up to the sheet
	for k in range(6):
		var u := BAY * k
		bar(Vector3(u, EAVE - 0.3, SOUTH + 0.05), Vector3(u, EAVE - 0.3, WID - inset), 0.08, 0.14, _pil())
		if k > 0:
			bar(Vector3(u, EAVE - 0.3, inset), Vector3(u, EAVE - 0.3, MID - 0.05), 0.08, 0.14, _pil())
			for v in [3.1, 6.2]:
				bar(Vector3(u, EAVE - 0.3, v), Vector3(u, _under(v) + 0.02, v), 0.05, 0.05, _pil())
				bar(Vector3(u, EAVE - 0.3, v), Vector3(u, _under(v - 3.0) + 0.02, v - 3.0), 0.04, 0.04, _pil())

func _roof() -> void:
	var e := EAVE
	var r := EAVE + RISE
	var up := Vector3(0, SKIN, 0)
	var nn := Vector3(0, C, -RISE).normalized()        # the north slope faces up and north
	var ns := Vector3(0, C, RISE).normalized()
	pieces += 4
	if not _old:
		roof([Vector3(0, e, 0) + up, Vector3(LEN, e, 0) + up, Vector3(LEN, r, C) + up, Vector3(0, r, C) + up], "chapa")
		roof([Vector3(0, e, WID) + up, Vector3(LEN, e, WID) + up, Vector3(LEN, r, C) + up, Vector3(0, r, C) + up], "chapa")
		quad(Vector3(0, e, 0), Vector3(LEN, e, 0), Vector3(LEN, r, C), Vector3(0, r, C), "crema", -nn)
		quad(Vector3(0, e, WID), Vector3(LEN, e, WID), Vector3(LEN, r, C), Vector3(0, r, C), "crema", -ns)
	else:                               # abandoned: sheet by sheet, some gone (the sky through the girders)
		var n := 24
		for i in range(n):
			var u0 := LEN * i / n
			var u1 := LEN * (i + 1) / n
			for side in [[0.0, nn, 3], [WID, ns, 7]]:
				if i in ([3, 4, 9, 15, 16, 21] if int(side[2]) == 3 else [6, 12, 13, 19]):
					sheets_gone += 1
					continue
				var v0: float = side[0]
				roof([Vector3(u0, e, v0) + up, Vector3(u1, e, v0) + up, Vector3(u1, r, C) + up, Vector3(u0, r, C) + up], "chapa_v")
				quad(Vector3(u0, e, v0), Vector3(u1, e, v0), Vector3(u1, r, C), Vector3(u0, r, C), "crema_v", -(side[1] as Vector3))
	bar(Vector3(0, e + 0.04, 0.02), Vector3(LEN, e + 0.04, 0.02), 0.06, 0.22, EDGE)       # the eaves' boards
	bar(Vector3(0, e + 0.04, WID - 0.02), Vector3(LEN, e + 0.04, WID - 0.02), 0.06, 0.22, EDGE)
	for side in [[0.0, -1.0], [LEN, 1.0]]:              # the ends: the sheet falls to each side, the deep band hides it
		var pts: Array = _end(side[0], side[1])
		var top := Vector3(side[0], r, C)
		for j in range(6):
			var p: Vector2 = pts[j]
			var q: Vector2 = pts[j + 1]
			var a3 := Vector3(p.x, e, p.y)
			var b3 := Vector3(q.x, e, q.y)
			var n3 := (b3 - a3).cross(top - a3).normalized()
			if n3.y < 0.0:
				n3 = -n3
			pieces += 2
			if _old and j == (2 if side[1] < 0.0 else 4):
				sheets_gone += 1
			else:
				tri(top + up, a3 + up, b3 + up, _k("chapa"), n3)
				tri(top, a3, b3, _k("crema"), -n3)
			bar(Vector3(p.x, e + 0.63, p.y), Vector3(q.x, e + 0.63, q.y), 0.07, 1.56, _k("fascia"))

	# The roof stops the game's camera (game.gd _clear_to: a ray from your head to where the camera would be): under
	# it the camera comes in under the roof with you instead of looking at the sheet from above. A slab over the
	# straight part and three over each end, from the eaves' height up.
	solid(Vector3(LEN / 2.0, e + 0.8, C), Vector3(LEN, 1.6, WID))
	for sl in [[0.0, 3.3, 8.9], [3.3, 6.6, 8.0], [6.6, END, 5.1]]:
		for side in [[0.0, -1.0], [LEN, 1.0]]:
			solid(Vector3(side[0] + side[1] * (sl[0] + sl[1]) / 2.0, e + 0.8, C), Vector3(sl[1] - sl[0], 1.6, 2.0 * sl[2]))

# ---------------- the roof over the crossing ----------------
func _porch() -> void:
	var um := (PU0 + PU1) / 2.0
	var v0 := WID - 0.6
	var v1 := porch_far + 0.6
	var ua := PU0 + 0.3
	var ub := PU1 - 0.3
	var near := WID + 0.9
	for c in [Vector2(ua, near), Vector2(ub, near), Vector2(ua, porch_far), Vector2(ub, porch_far)]:
		_col(c.x, c.y, PH - 0.03, 0.17)
	var e := PH
	var r := PH + PRISE
	var up := Vector3(0, 0.08, 0)
	var half := um - (PU0 - 0.35)
	pieces += 4
	roof([Vector3(PU0 - 0.35, e, v0) + up, Vector3(PU0 - 0.35, e, v1) + up, Vector3(um, r, v1) + up, Vector3(um, r, v0) + up], _k("clara"))
	roof([Vector3(PU1 + 0.35, e, v0) + up, Vector3(PU1 + 0.35, e, v1) + up, Vector3(um, r, v1) + up, Vector3(um, r, v0) + up], _k("clara"))
	quad(Vector3(PU0 - 0.35, e, v0), Vector3(PU0 - 0.35, e, v1), Vector3(um, r, v1), Vector3(um, r, v0), _k("clara"), -Vector3(-PRISE, half, 0).normalized())
	quad(Vector3(PU1 + 0.35, e, v0), Vector3(PU1 + 0.35, e, v1), Vector3(um, r, v1), Vector3(um, r, v0), _k("clara"), -Vector3(PRISE, half, 0).normalized())
	for u in [PU0 - 0.33, PU1 + 0.33]:                  # white boards along the eaves and up the gables
		bar(Vector3(u, e + 0.02, v0), Vector3(u, e + 0.02, v1), 0.05, 0.26, WHITE)
		for v in [v0 + 0.02, v1 - 0.02]:
			bar(Vector3(u, e + 0.03, v), Vector3(um, r + 0.03, v), 0.05, 0.22, WHITE)
	_girder(Vector3(ua, PH - 0.06, near), Vector3(ua, PH - 0.06, porch_far), 0.6)
	_girder(Vector3(ub, PH - 0.06, near), Vector3(ub, PH - 0.06, porch_far), 0.6)
	_girder(Vector3(ua, PH - 0.06, near), Vector3(ub, PH - 0.06, near), 0.6)
	_girder(Vector3(ua, PH - 0.06, porch_far), Vector3(ub, PH - 0.06, porch_far), 0.6)
	solid(Vector3(um, PH + 0.6, (v0 + v1) / 2.0), Vector3(PU1 - PU0 + 0.7, 1.2, v1 - v0))      # (it stops the game's camera, as the big roof does)
	for v in [near, porch_far]:                         # a king post at each end
		bar(Vector3(um, PH - 0.06, v), Vector3(um, r, v), 0.05, 0.05, _pil())
	# the banner of the saffron fair, hung from its far end (abandoned: a rag of it left on one string)
	var by := ground(um, porch_far) + 4.1
	if _old:
		box(ua + 0.25, by + 1.25, porch_far + 0.195, 0.02, PH - 0.7 - by - 1.25, 0.01, 0x3a3a3a)
		bar(Vector3(ua + 0.3, by + 1.24, porch_far + 0.21), Vector3(ua + 0.75, by + 0.35, porch_far + 0.21), 0.012, 0.32, 0xcfc4ae)
		return
	box(ua + 0.25, by, porch_far + 0.19, ub - ua - 0.5, 1.25, 0.02, "pancarta")
	for u in [ua + 0.25, ub - 0.27]:
		box(u, by + 1.25, porch_far + 0.195, 0.02, PH - 0.7 - by - 1.25, 0.01, 0x3a3a3a)
	var t1 := _text(Pancarta.linea(0), Vector3(um, by + 0.74, porch_far + 0.218), 96, Pancarta.color(0), 0.0042)
	t1.double_sided = false
	var t2 := _text(Pancarta.linea(1), Vector3(um, by + 0.3, porch_far + 0.218), 48, Pancarta.color(1), 0.0042)
	t2.double_sided = false
	Pancarta.apunta(t1, 0, ub - ua - 0.74)                              # (its words are every banner's: data/pancarta.json)
	Pancarta.apunta(t2, 1, ub - ua - 0.74)
	Pancarta.frutas_esquinas(_into, _xf, ua + 0.25, ub - 0.25, by, porch_far + 0.214, Pancarta.media_linea2(48, 0.0042))     # (the market's fruit, Tuesdays)

# ---------------- the bar's terrace, closed in ----------------
func _terrace() -> void:
	var ro := RB + 2.6
	var n := 4
	var t0 := deg_to_rad(98.0)
	var t1 := deg_to_rad(170.0)
	var outer: Array = []
	var inner: Array = []
	for i in range(n + 1):
		var t: float = lerpf(t0, t1, float(i) / n)
		outer.append(_drum_pt(t, ro))
		inner.append(_drum_pt(t, RB - 0.05))
	var runs: Array = []
	for i in range(n):
		runs.append([outer[i], outer[i + 1]])
	runs.append([_drum_pt(t0, RB + 0.02), outer[0]])
	runs.append([outer[n], _drum_pt(t1, RB + 0.02)])
	for run in runs:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var ln := face(a, b)
		var g := _gy(ln / 2.0, 0.3)
		var fr := 0xb9b3a5 if _old else FRAME
		box(0.014, g - 0.6, -0.05, ln - 0.028, 1.5, 0.05, 0xb8b09c if _old else 0xe7e0cc)      # the low band (its ends inside the end posts)
		if not _old:
			box(0.012, g + 0.9, -0.03, ln - 0.024, 1.55, 0.012, "plastico")   # the clear sheet
		elif _hash(a.x * 1.7 + a.y) < 0.55:     # abandoned: torn, a flap of it left at the top
			box(0.012, g + 1.75, -0.03, ln - 0.024, 0.7, 0.012, "plastico_v")
		var k := maxi(1, int(round(ln / 1.3)))
		for j in range(k + 1):
			box((ln - 0.07) * j / k, g - 0.58, -0.062, 0.07, 3.08, 0.074, fr)
		box(0.004, g + 2.44, -0.058, ln - 0.008, 0.07, 0.074, fr)
		box(0.004, g + 1.62, -0.046, ln - 0.008, 0.04, 0.05, fr)
		home()
		var d := (b - a).normalized()
		var m := (a + b) / 2.0
		solid(Vector3(m.x, ground(m.x, m.y) + 1.2, m.y), Vector3(a.distance_to(b), 2.6, 0.14), atan2(-d.y, d.x))
		yard.append(map_at(m.x, m.y))
	var top := PackedVector2Array()
	for q: Vector2 in outer:
		top.append(q)
	for i in range(n, -1, -1):
		top.append(inner[i])
	var m0: Vector2 = outer[2]
	flat(top, ground(m0.x, m0.y) + 2.56, _k("poli"))

# ---------------- what stands round it ----------------
func _bench(u: float, v: float) -> void:
	var g := ground(u, v) + 0.06
	var wd := 0x6f665a if _old else WOOD          # (abandoned: grey, a slat or two gone)
	for i in range(3):
		if _old and i == 1:
			continue
		box(u - 0.9, g + 0.42, v - 0.2 + 0.14 * i, 1.8, 0.035, 0.11, wd)
	for i in range(2):
		if _old and i == 1 and u > 15.0:
			continue
		box(u - 0.9, g + 0.6 + 0.16 * i, v - 0.275, 1.8, 0.11, 0.035, wd)
	for s in [-0.78, 0.74]:
		box(u + s, g - 0.1, v - 0.22, 0.04, 0.515, 0.4, 0x4a3226 if _old else IRON)
		box(u + s, g + 0.41, v - 0.29, 0.04, 0.48, 0.04, 0x4a3226 if _old else IRON)
	solid(Vector3(u, g + 0.4, v - 0.05), Vector3(1.8, 0.8, 0.5))
	seat(u, g + 0.455, v - 0.03, 0.85)
	yard.append(map_at(u, v))

func _lamp(u: float, v: float) -> void:
	var y := _under(v) - 0.1
	if _old:                            # abandoned: dead, one in three hanging by its cable
		if _hash(u * 3.7 + v) < 0.4:
			bar(Vector3(u - 0.28, y + 0.03, v), Vector3(u + 0.26, y - 0.4, v), 0.16, 0.06, 0x4a4c4e)
			bar(Vector3(u + 0.3, y + 0.05, v), Vector3(u + 0.24, y - 0.36, v), 0.012, 0.012, 0x1a1a1a)
		else:
			box(u - 0.3, y, v - 0.08, 0.6, 0.06, 0.16, 0x4a4c4e)
			box(u - 0.27, y - 0.014, v - 0.06, 0.54, 0.014, 0.12, 0x2a2b2c)
		return
	box(u - 0.3, y, v - 0.08, 0.6, 0.06, 0.16, 0x5a5d60)
	box(u - 0.27, y - 0.014, v - 0.06, 0.54, 0.014, 0.12, "foco")
	var w: Vector3 = transform * Vector3(u, y - 0.3, v)
	lamps.append(w)                     # (lit only restored: set_restored puts them in W.lamp_spots)

func _things() -> void:
	for u in [9.4, 19.6, 24.9]:         # the benches against the south wall
		_bench(u, SOUTH + 0.42)
	var g := ground(22.3, SOUTH + 0.4) + 0.06
	drum(Vector3(22.3, g, SOUTH + 0.4), 0.2, 0.22, 0.8, 0x4a4a3a if _old else 0x3f5a47, 10)       # a bin
	solid(Vector3(22.3, g + 0.4, SOUTH + 0.4), Vector3(0.4, 0.8, 0.4))
	if _old:                            # (overflowing: black bags round its foot)
		for q in [[-0.45, 0.2, 0.3], [0.42, 0.25, 0.26], [0.05, 0.55, 0.24]]:
			ball(Vector3(22.3 + float(q[0]), g + float(q[2]) * 0.6, SOUTH + 0.4 + float(q[1])), float(q[2]), 0x1c1c1e, 0.65, 8, 5)
			litter += 1
	# the station's sign on its post, at the pavement's edge
	var su := 21.8
	var sv := WID + 1.2
	g = ground(su, sv) + 0.06
	drum(Vector3(su, g - 0.2, sv), 0.035, 0.035, 3.3, 0x8f969b, 8)
	var wh := 0xd2cfc4 if _old else WHITE          # (abandoned: faded)
	var bl := 0x5d7391 if _old else BLUE
	box(su - 0.4, g + 2.0, sv + 0.03, 0.8, 1.1, 0.03, wh)
	box(su - 0.415, g + 2.74, sv + 0.015, 0.83, 0.375, 0.06, bl)
	box(su - 0.24, g + 2.28, sv + 0.05, 0.48, 0.22, 0.025, 0x9a6a62 if _old else RED)             # a coach, drawn
	box(su - 0.2, g + 2.39, sv + 0.065, 0.4, 0.07, 0.025, wh)
	for k in [-0.15, 0.12]:
		box(su + k, g + 2.24, sv + 0.065, 0.07, 0.07, 0.025, 0x222226)
	var t := _text("ESTACIÓN DE\nAUTOBUSES", Vector3(su, g + 2.92, sv + 0.082), 40, 0xdedbd2 if _old else 0xffffff, 0.0026)
	t.double_sided = false
	var t2 := _text("La Mancha", Vector3(su, g + 2.11, sv + 0.065), 30, bl, 0.0022)
	t2.double_sided = false
	solid(Vector3(su, g + 1.2, sv), Vector3(0.12, 2.6, 0.12))
	yard.append(map_at(su, sv))
	# two high tables and their stools by the bar's door
	for tt in [deg_to_rad(40.0), deg_to_rad(56.0)]:
		var c := _drum_pt(tt, RB + 1.3)
		g = ground(c.x, c.y) + 0.06
		var mt := 0x7a6a5e if _old else 0xb8bcc0
		drum(Vector3(c.x, g, c.y), 0.2, 0.2, 0.02, mt, 10)
		drum(Vector3(c.x, g, c.y), 0.03, 0.03, 1.06, mt, 8)
		drum(Vector3(c.x, g + 1.06, c.y), 0.31, 0.31, 0.03, mt, 12)
		solid(Vector3(c.x, g + 0.55, c.y), Vector3(0.5, 1.1, 0.5))
		yard.append(map_at(c.x, c.y))
		for side in [-1.0, 1.0]:
			var s := c + Vector2(side * 0.5, 0.36)
			drum(Vector3(s.x, g, s.y), 0.025, 0.025, 0.74, 0x6a5a50 if _old else 0x8f969b, 6)
			if not _old:                # (abandoned: their seats gone)
				drum(Vector3(s.x, g + 0.74, s.y), 0.16, 0.16, 0.04, 0xa8342c, 10)
	# the bollards along the pavement's edge, north-west
	for deg in [14.0, 26.0, 38.0, 50.0, 62.0, 74.0]:
		var tb := deg_to_rad(deg)
		var c := Vector2(-(END + 0.25) * sin(tb), C - (C + 0.25) * cos(tb))
		g = ground(c.x, c.y)
		drum(Vector3(c.x, g, c.y), 0.05, 0.05, 0.95, 0x4a3226 if _old else IRON, 8)
		ball(Vector3(c.x, g + 0.97, c.y), 0.065, 0x4a3226 if _old else IRON, 1.0, 8, 5)
		solid(Vector3(c.x, g + 0.5, c.y), Vector3(0.14, 1.0, 0.14))
		yard.append(map_at(c.x, c.y))
	# the lamps under the roof
	for k in range(5):
		_lamp(BAY * k + BAY / 2.0, 4.6)
	for u in [8.6, 20.2, 27.4]:
		_lamp(u, 17.0)

# ---------------- abandoned ----------------
## The rusted coach in a bay (the user, 9 Dec 2026: «Un autobús oxidado»): the coaches' model in its rusted paint
## (WRECK_PAINT), sunk on its flat tyres and leaning, on blocks under its belly, no name left on it.
func _wreck() -> void:
	var scene: PackedScene = load(BUS)
	if scene == null:
		return
	var d := Vector2(3.2, 5.0).normalized()
	var n := Vector2(d.y, -d.x)
	var wide := 45.0 * BUS_S
	var length := 157.46 * BUS_S
	var tall := 48.81 * BUS_S
	var u0: float = 0.9 + BAY * WRECK_BAY
	var t := (4.1 - n.x * (0.35 + wide)) / d.x
	var lf := Vector2(u0, -0.6) + d * t + n * 0.55
	var rf := lf + n * wide
	var lr := lf - d * length
	var rr := rf - d * length
	var mid := (lf + rr) / 2.0
	var g: float = ground(mid.x, mid.y) - 0.1
	var bus: Node3D = scene.instantiate()
	bus.transform = Transform3D((Basis(Vector3.UP, atan2(d.x, d.y)) * Basis(Vector3.FORWARD, 0.045) * Basis(Vector3.RIGHT, -0.02)).scaled_local(Vector3.ONE * BUS_S), Vector3(mid.x, g, mid.y))
	var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
	for blk in WRECK_PAINT:
		img.fill_rect(blk[0], blk[1])
	var paint := ImageTexture.create_from_image(img)
	for mi in bus.find_children("*", "MeshInstance3D", true, false):
		var m0 := (mi as MeshInstance3D).get_active_material(0)
		if m0 is BaseMaterial3D:
			var m1 := m0.duplicate() as BaseMaterial3D
			m1.albedo_texture = paint
			m1.roughness = 0.95
			(mi as MeshInstance3D).set_surface_override_material(0, m1)
	_into.add_child(bus)
	_own_solids = true
	solid(Vector3(mid.x, g + tall / 2.0, mid.y), Vector3(wide, tall, length), atan2(d.x, d.y))
	_own_solids = false
	for q in [[0.3, 0.25], [0.7, 0.25], [0.3, 0.75], [0.7, 0.75]]:       # the blocks under its belly
		var at: Vector2 = lr.lerp(lf, float(q[0])).lerp(rr.lerp(rf, float(q[0])), float(q[1]))
		var ga := ground(at.x, at.y) + 0.03
		face(at - d * 0.2, at + d * 0.2, ga)
		box(0.0, 0.0, -0.1, 0.4, 0.2, 0.2, 0x8e8b84)
		home()
	wreck = {"ring": PackedVector2Array([map_at(lf.x, lf.y), map_at(rf.x, rf.y), map_at(rr.x, rr.y), map_at(lr.x, lr.y)]), "mid": map_at(mid.x, mid.y)}
	# the hidden saffron (my proposal, the user's «Visto bueno con azafrán», 9 Dec 2026): on the ground under its open
	# side, halfway along, peeping out between its blocks; in the abandoned station's node, so it is there only while
	# the station is abandoned
	var sq: Vector2 = rr.lerp(rf, 0.5) - n * 0.05
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = Vector3(sq.x, ground(sq.x, sq.y) + 0.06, sq.y)
	flower.scale = Vector3.ONE * 0.5
	_into.add_child(flower)
	wreck_saffron = map_at(sq.x, sq.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": wreck_saffron, "id": "estacion_bus", "hidden": true})      # (hidden: Sistemas keeps count of these)

## Weeds, cracks and litter (the abandoned station's): tufts along the walls' feet, by the platform's edge and round
## the columns; cracks across the paving; cans, bottles, papers, a mattress against the south wall, a pallet, a
## sheet of the roof fallen on the platform.
func _ruin() -> void:
	var tufts: Array = []
	var u := -3.0
	while u < LEN + 3.0:
		for v in [SOUTH + 0.25, MID - 0.22, -0.35, WID - 0.15]:
			if _hash(u * 1.31 + v * 0.77) < 0.42:
				tufts.append(Vector2(u + _hash(u + v) * 0.8, v))
		u += 0.9
	for c: Vector2 in _ring_cols:
		tufts.append(c + Vector2(0.28, 0.12))
	for k in range(26):                 # loose over the paving
		var lv: float = (WID + 0.4 + _hash(k * 5.1) * 3.0) if k % 2 == 0 else (0.5 + _hash(k * 4.3) * 7.5)
		tufts.append(Vector2(-6.0 + _hash(k * 2.7) * (LEN + 12.0), lv))
	for p: Vector2 in tufts:
		if not _loose_ok(p):
			continue
		var hh := _hash(p.x * 7.1 + p.y * 3.3)
		var g := ground(p.x, p.y) + 0.06
		ball(Vector3(p.x, g + 0.04, p.y), 0.13 + 0.17 * hh, "seca" if hh > 0.6 else "hierba", 0.55, 7, 4)
		if hh > 0.45:
			for s in range(3):
				var a := TAU * s / 3.0 + hh * 5.0
				bar(Vector3(p.x, g, p.y), Vector3(p.x + cos(a) * 0.14, g + 0.35 + 0.25 * hh, p.y + sin(a) * 0.14), 0.012, 0.012, "seca")
		weeds += 1
	# cracks across the paving: thin dark zigzags laid a hair over it (what of them would not be laid is not the paving's loss)
	var lost0 := lost
	for k in range(14):
		var cv: float = (WID + 0.6 + _hash(k * 1.7) * 2.6) if k % 3 != 0 else (1.2 + _hash(k * 2.2) * 6.0)
		var p := Vector2(-4.0 + _hash(k * 3.9) * (LEN + 8.0), cv)
		var dir := Vector2(1, 0).rotated(_hash(k * 6.1) * TAU)
		for s in range(4):
			var q := p + dir * (0.5 + 0.4 * _hash(k + s * 1.3))
			dir = dir.rotated((_hash(k * 9.0 + s) - 0.5) * 1.4)
			var a := map_at(p.x, p.y)
			var b := map_at(q.x, q.y)
			var nn := (b - a).orthogonal().normalized() * 0.012
			var strip := PackedVector2Array([a - nn, b - nn, b + nn, a + nn])
			if Geometry2D.is_polygon_clockwise(strip):
				strip.reverse()
			for piece: PackedVector2Array in _outer(Geometry2D.intersect_polygons(strip, island)):
				_lay_map(piece, 0.065, 0x3c3a36, true)
			p = q
	lost = lost0
	# litter: cans, bottles, papers
	for k in range(30):
		var lv: float = (SOUTH + 0.6 + _hash(k * 3.7) * 4.0) if k % 2 == 0 else (0.3 + _hash(k * 2.9) * 8.0)
		var p := Vector2(-4.0 + _hash(k * 1.9 + 0.3) * (LEN + 8.0), lv)
		if not _loose_ok(p):
			continue
		var g := ground(p.x, p.y) + 0.06
		var kind := k % 3
		if kind == 0:                   # a can on its side
			bar(Vector3(p.x - 0.06, g + 0.033, p.y), Vector3(p.x + 0.06, g + 0.033, p.y + 0.02), 0.066, 0.066, [0xb02a22, 0xc8ccd0, 0x2a5a9a][(k / 3) % 3])
		elif kind == 1:                 # a bottle
			bar(Vector3(p.x, g + 0.04, p.y), Vector3(p.x + 0.22, g + 0.035, p.y + 0.08), 0.075, 0.075, 0x3a5a2a)
		else:                           # a paper
			box(p.x, g + 0.004, p.y, 0.22, 0.006, 0.3, 0xe8e4d8)
		litter += 1
	# the mattress against the south wall, the pallet, the fallen roof sheet on the platform
	var gm := ground(17.4, SOUTH + 0.5) + 0.06
	bar(Vector3(17.4, gm, SOUTH + 0.62), Vector3(17.4, gm + 1.75, SOUTH + 0.16), 0.9, 0.18, 0xb9a98c)
	gm = ground(27.5, SOUTH + 0.7) + 0.06
	box(26.9, gm, SOUTH + 0.3, 1.2, 0.03, 0.8, 0x8a7656)
	for x in [26.95, 27.45, 27.95]:
		box(x, gm + 0.03, SOUTH + 0.3, 0.1, 0.09, 0.8, 0x8a7656)
	box(26.9, gm + 0.12, SOUTH + 0.3, 1.2, 0.025, 0.8, 0x8a7656)
	var gs := ground(8.2, 6.6) + 0.06
	bar(Vector3(7.0, gs + 0.05, 6.2), Vector3(9.4, gs + 0.3, 7.0), 1.1, 0.02, "chapa_v")
	litter += 3

## a spot (u, v) where something may lie loose: on the station's ground, not in its drums or the bar's terrace
func _loose_ok(p: Vector2) -> bool:
	if not Geometry2D.is_point_in_polygon(map_at(p.x, p.y), island):
		return false
	if p.x < 0.5 and p.distance_to(Vector2(0.0, MID)) < RB + 2.8:
		return false
	return not (p.x > LEN - 0.5 and p.y > MID - 0.5 and p.distance_to(Vector2(LEN, MID)) < RB + 0.3)

# ---------------- what the map should know ----------------

## its outline, for the little map and for whoever asks the map how much room there is
func _tell_map() -> void:
	var pts := PackedVector2Array()
	for q: Vector2 in body_ring():
		pts.append(map_at(q.x, q.y))
	blocks.append(pts)
	MapData.outlines.append(pts)
	if not MapData._wall_grid.is_empty():
		for i in range(pts.size()):
			var a: Vector2 = pts[i]
			var c: Vector2 = pts[(i + 1) % pts.size()]
			MapData._grid_add(MapData._wall_grid, a.min(c), a.max(c), [a, c])
