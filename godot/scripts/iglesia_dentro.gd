extends "res://scripts/interior_cerca.gd"
## The inside of the parish church of El Salvador (iglesia.gd builds it in the town). The user, 14 December 2026, by
## Eventos: «Habría que hacer la iglesia por dentro también para las animaciones y escenas durante el sermón. Avisa a
## Pretil para que la haga, yo le paso las fotos por dentro», and to me, with five photographs and a video of it: «Te
## paso además las imagenes y videos de la iglesia el Salvador por dentro, te harán falta para lo que te pida Eventos
## luego» (guion/fotos/iglesia_dentro). A set built far out in the fields, like the other places you go into; Eventos's
## Sunday mass (misa.gd) fades you into it and reads its spots.
##
## What it is (the user's photographs): a hall church, three naves of the same height on six thick round columns of
## grey granite with ringed capitals, cream vaults with their ribs and broad arches between the bays, cream walls over
## a dado of grey granite, a round apse under a half dome of white coffers like a shell. Iron brackets of three lights
## on the columns and the walls. In it: pine pews in four blocks, the chancel three steps up with its red carpet, the
## altar under its cloth, the ambo, six red chairs; the great gilt retable across the apse and a smaller one at the head
## of each side nave; the draught lobbies of dark panelled wood inside the three doors; the confessional of light wood
## with its crosses; the font behind its iron screen; the Stations of the Cross.
##
## Nobody is modelled, and no figure of a person either (my standing rule): the retables are gilt architecture with
## empty niches and darkened paintings, the crosses are plain. The saints, the crucifix, the great mural of Saint
## Christopher and the Virgin on her stand are the user's to decide. No organ and no choir (none in the pictures).
##
## The set's frame: the west wall (the foot, where you come in) at z = 0, +z towards the altar (east); looking in, +x is
## on your left (the north); y = 0 the floor. It is not the real plan to the metre: the real door stands 2.5 m off the
## nave's middle because of the tower, here it is in the middle, since nobody sees both at once.
## Headings (`*_h`) as the other sets' `clerk_h`: atan2(dir.x, dir.z) in the world. Spots are places of the town.

const INSIDE := Vector2(1500.0, -820.0)         # where the set is: no street within 170 m, no house within 165 m, no tree of the map
                                                # within 90, no field within 85, the other sets 305 m off or more; flat (0.4 m). At (-970, 30) until 24 Dec 2026: the Amarguillo runs there
const HW := 12.0                                # half its width
const NAVE := 38.0                              # from the west wall to the east one
const COLS_X := 4.8                             # the columns' line, either side of the middle
const BAY := 9.5
const BAYS := 4
const COL_R := 0.8
const SPRING := 9.6                             # where the vaults begin: the top of the capitals
const RISE := 3.8                               # how far they rise from there to their crowns
const TOP := 14.4                               # the walls (hidden above the vaults)
const DADO := 1.7
const BAND := 7.1                               # the moulding round the walls
const APSE_R := 4.0
const APSE_SPRING := 8.4
const SEE := 100.0                              # nothing of it is drawn from farther off than this (it stands in the fields)
const N := 10                                   # how finely a vault is cut, each way
const CREAM := Color(0.88, 0.82, 0.66)
const RIB := Color(0.78, 0.7, 0.53)
const IRON_D := 0x1d1d20
const PEW_STEP := 1.25                          # from one pew's seat to the next
const PEW_FROM := 6.0                           # the last row (the nearest to the door)...
const PEW_TO := 29.0                            # ...and how far towards the altar they may go
const PLACE := 0.55                             # the room somebody takes on a pew
const STEP_Z := 31.0                            # where the chancel's first step begins
const STEP := 0.16
const TREAD := 0.4
const PLAT := 0.48                              # the chancel's floor, over the nave's
const PLAT_X := 4.4                             # half its width
const RET_Z := 1.95                             # the great retable's face, behind the apse's middle
const ENT := 0.34                               # a retable's entablature
const WEST_LOBBY := [2.2, 1.9, 4.4]             # the west door's lobby: half its width, how far it comes in, how tall
const SIDE_LOBBY := [2.2, 4.6]                  # the side doors': how far out of the wall, how tall
const PINE := 0xb8793f
const PINE_D := 0x9a5f2c
const STONE_S := 0xb9b2a2
const RED := 0x8e1c1c
const CLOTH := 0xf3f0e8
const BRASS := 0xb08a3a
const DARK := 0x1e1915
const WOOD_D := 0x1a1410
const CAM_BACK_SIDE := 5.0
const CAM_BACK := 7.0                          # the camera hangs this far behind you, towards the foot...
const CAM_DEEP := 14.0                         # ...and looks this far up the nave
const CAM_SIDE := 8.9                          # the middle of a side nave's room for the camera (clear of columns and lobbies)
# The old woman's round: spots clear of every pew, column and lobby, joined by straight walks (the foot's cross
# aisle, the centre aisle, the cross aisle before the steps, the heads of the side naves), and what she looks at
# where she stops.
const V_NODES := [Vector2(0.0, 5.2), Vector2(0.0, 30.3), Vector2(-7.4, 5.0), Vector2(9.9, 5.3), Vector2(8.4, 30.3), Vector2(-8.4, 30.3),
	Vector2(8.4, 36.2), Vector2(-8.4, 36.2), Vector2(10.9, 32.1), Vector2(-10.9, 32.1)]
const V_EDGES := [[0, 1], [0, 2], [0, 3], [1, 4], [1, 5], [4, 6], [5, 7], [4, 8], [5, 9]]
const V_LOOKS := {1: Vector2(0.0, 40.0), 2: Vector2(-10.2, 2.2), 3: Vector2(12.0, 5.3), 6: Vector2(8.4, 38.0), 7: Vector2(-8.4, 38.0),
	8: Vector2(12.0, 32.1), 9: Vector2(-12.0, 32.1)}
const V_STAY := Vector2(9.0, 22.0)             # seconds before each
const V_HOURS := Vector2(7.0, 21.0)            # she is about between these
const SKIN := 0xe0b592
const HALO_Z := 0.335                          # a halo's plane in a niche: before its dark panel (0.32), behind the head
const IMG_Z := 0.38                            # where an image stands in its niche
const LOBBY := Vector2(11.0, 17.5)              # the side doors' draught lobbies, along the walls (z from, to): the pews there are shorter

var door_out: Vector2           # before the stone doorway of the west front, in the town
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2            # the same door from inside
var in_spawn: Vector2
var open := true                # free to visit whenever there is no mass (the user, 14 Dec 2026): it follows `misa`
var misa := false:              # Eventos's: true while the mass has the door (no visits then, and the old woman is away)
	set(v):                     # (the door follows it at once, whether or not the set is being processed)
		misa = v
		open = not v
var hold_in := false            # Eventos's: true to keep you in while a scene runs (entradas.gd: no arrow out)
var enter_key := ""             # Eventos's: a Loc key for the button at the arrow instead of «Entrar» ("": the usual)
var closed_key := ""            # Eventos's: a Loc key for the word at the shut door instead of «Cerrao. Vuelve más tarde»
var puerta = null               # the place entradas.gd lists: this set itself, once it has a door in the town
var vieja = null                # the old woman who goes round it by day when there is no mass: an anonymous neighbour of the game's
var vieja_stops := 0            # how many times she has stopped before something (the self-test)
var _nave := 0                  # the nave the camera hangs in: -1 south, 0 the centre one, 1 north
var _v_at := 1                  # the spot of V_NODES she is at, or left last
var _v_path: Array = []         # the spots still to walk through, the last one where she stops
var _v_wait := 0.0
var _v_t := 0.0
var _v_in := false              # were you in here last time
var altar_spot: Vector2         # the priest behind the altar...
var altar_h := PI               # ...facing the pews
var ambo_spot: Vector2          # the priest at the ambo...
var ambo_h := PI                # ...facing the pews
var pews: Array = []            # {"c": the pew's middle, "y": its seat, "h": the way one faces (the altar), "half": half its length, "n": how many fit, "row": from the altar, "block": which}
var player_pew := -1            # yours by default: half way down the nave, on the centre aisle
var player_place: Vector2
var aisle: Array = []           # the centre aisle: from the foot to the altar's steps
var font_spot: Vector2          # by the font's screen, at the foot
var font_h := 0.0
var back_spots: Array = []      # standing room at the foot, by the door
var organ_spot: Vector2         # (no organ and no choir in the user's pictures: a spot over the door to hang the sound on)
var shots := {}                 # for escenas.gd: "fondo", "ambon", "altar" -> [from: Vector3, to: Vector3, fov]
var columns := 0                # free columns (the self-test)
var responds := 0               # half columns against the end walls
var corbels := 0
var vaults := 0
var arches := 0
var ribs := 0
var lamps := 0
var sconces := 0
var windows := 0
var crown := 0.0                # how high the vaults' crowns are
var sede_spot: Vector2          # the priest's chair, before the retable...
var sede_h := PI                # ...facing the pews
var font_at: Vector2            # the font itself
var pew_count := 0              # pews built (the self-test)
var chairs := 0
var retables := 0
var niches := 0
var lobbies := 0
var stations := 0
var images := 0                 # the images in the retables' niches, on the stand and on the walls (the user, 14 Dec 2026: «imágenes a nuestro estilo»)
var paintings := 0
var saffron_spot := Vector2.ZERO          # the saffron hidden in the open confessional (in the game's flowers, "id": "iglesia_dentro")
var _img: Array = []            # the images still to stand in the retable being built, niche by niche
var _pic := 0
var _foto: bool = OS.get_cmdline_user_args().has("--iglesia_foto")      # (for pictures: you count as inside, so the old woman is there, at the steps)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # pale polished stone in slabs of 60 cm, a darker joint
			var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var h := (x * 73 + y * 151 + (x * y) % 13 * 29) % 19
					var c := Color(0.6, 0.57, 0.5)
					if h < 3:
						c = Color(0.55, 0.52, 0.46)
					elif h < 6:
						c = Color(0.64, 0.61, 0.54)
					if x == 0 or y == 0:
						c = Color(0.44, 0.41, 0.36)
					img.set_pixel(x, y, c)
			m = _plain_tex(img, 0.6, 0.75)
			m.metallic_specular = 0.15
			_lit(m, Color(0.6, 0.57, 0.5), 0.1)
		"pared":            # cream plaster
			m = Tex.mat("painted_plaster_wall", CREAM)
			_glow(m, 0.1)
		"boveda":           # the vaults: the same, paler
			m = Tex.mat("painted_plaster_wall", Color(0.93, 0.88, 0.73))
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			_glow(m, 0.12)
		"nervio":           # ribs, arches, mouldings: the plaster a shade darker
			m = StandardMaterial3D.new()
			m.albedo_color = RIB
			m.roughness = 0.9
			_lit(m, RIB, 0.1)
		"granito":          # the columns and the dado: grey granite in courses of 45 cm, a joint every so often
			var gi := Image.create(64, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(64):
					var h2 := (x * 37 + y * 101 + (x * y) % 11 * 17) % 23
					var g := 0.6 + 0.012 * (h2 % 7)
					if h2 == 3 or h2 == 11:
						g -= 0.07
					var c2 := Color(g, g * 0.985, g * 0.96)
					var row := y / 16
					var joint := (x + row * 23) % 32 == 0
					if y % 16 == 0 or joint:
						c2 = Color(0.42, 0.41, 0.39)
					gi.set_pixel(x, y, c2)
			m = _plain_tex(gi, 1.8, 0.85)
			m.uv1_scale = Vector3(1.0 / 1.8, 1.0 / 0.9, 1.0 / 1.8)
			m.metallic_specular = 0.2
			_lit(m, Color(0.6, 0.59, 0.57), 0.05)
		"concha":           # the apse's half dome: white coffers, one to a cell of its UVs
			var ci := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var edge: int = mini(mini(x, 31 - x), mini(y, 31 - y))
					var c3 := Color(0.95, 0.93, 0.87)
					if edge < 3:
						c3 = Color(0.97, 0.96, 0.91)
					elif edge < 6:
						c3 = Color(0.7, 0.68, 0.62)
					elif edge < 9:
						c3 = Color(0.84, 0.82, 0.76)
					elif absi(x - 16) < 3 and absi(y - 16) < 3:
						c3 = Color(0.76, 0.72, 0.6)
					ci.set_pixel(x, y, c3)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(ci)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			m.roughness = 0.9
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.emission_enabled = true
			m.emission = Color.WHITE
			m.emission_texture = m.albedo_texture
			m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			m.emission_energy_multiplier = 0.16
		"oro", "oro_o", "oro_c":      # gilding: the flat of it, its shade, its bright edges
			var tone: Color = Color(0.74, 0.56, 0.22)
			if String(key) == "oro_o":
				tone = Color(0.58, 0.42, 0.17)
			elif String(key) == "oro_c":
				tone = Color(0.9, 0.74, 0.36)
			m = StandardMaterial3D.new()
			m.albedo_color = tone
			m.roughness = 0.42
			m.metallic = 0.25
			m.metallic_specular = 0.6
			_lit(m, tone, 0.14)
		"cancel":           # dark wood in little raised panels, 45 cm each
			var wi := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var e: int = mini(mini(x, 31 - x), mini(y, 31 - y))
					var c5 := Color(0.2, 0.13, 0.085)
					if e < 3:
						c5 = Color(0.29, 0.19, 0.125)
					elif e < 5:
						c5 = Color(0.1, 0.065, 0.045)
					elif e < 7:
						c5 = Color(0.25, 0.165, 0.11)
					wi.set_pixel(x, y, c5)
			m = _plain_tex(wi, 0.45, 0.85)
			m.metallic_specular = 0.1
			_lit(m, Color(0.2, 0.13, 0.085), 0.3)
		"luz":              # a bulb
			m = StandardMaterial3D.new()
			m.albedo_color = Color(1.0, 0.93, 0.74)
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"vidriera":         # coloured glass with the day behind it
			var vi := Image.create(8, 16, false, Image.FORMAT_RGB8)
			var tints := [Color(0.25, 0.45, 0.85), Color(0.9, 0.75, 0.25), Color(0.75, 0.2, 0.2), Color(0.3, 0.65, 0.4), Color(0.85, 0.85, 0.8)]
			for y in range(16):
				for x in range(8):
					var c4: Color = tints[((x / 2) * 3 + (y / 2) * 5 + (x / 2) * (y / 2)) % tints.size()]
					if x % 2 == 0 and y % 2 == 0:
						c4 = Color(0.12, 0.12, 0.14)
					vi.set_pixel(x, y, c4)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(vi)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(1.0 / 0.64, 1.0 / 1.28, 1.0 / 0.64)
		_:
			return super._material(key)
	_mats[key] = m
	return m

## a small picture laid over the world's own grid, `size` metres to a repeat
func _plain_tex(img: Image, size: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / size
	m.roughness = rough
	return m

## no sun in here (render layer 11): a little light of its own, so the far corners are not black
func _lit(m: StandardMaterial3D, c: Color, how: float) -> void:
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how

func build(world) -> void:
	W = world
	_interior_materials([], ["oro", "oro_o", "oro_c", "cancel", "nervio", "vidriera", "luz"])
	var ch = world.get("church")
	if ch != null and ch.has_method("spot"):
		door_out = ch.spot(-0.5, -11.2)
		out_spawn = ch.spot(-1.9, -11.2)
		var away: Vector2 = out_spawn - door_out
		out_h = atan2(away.x, away.y)
		puerta = self
	var deep: float = NAVE + 0.6 + APSE_R
	var high := -1e9
	for dx in range(-int(HW) - 2, int(HW) + 3):
		for dz in range(-2, int(deep) + 3):
			high = maxf(high, MapData.height(INSIDE + Vector2(dx, dz)))
	level = high + 0.03
	var edge := PackedVector2Array([INSIDE + Vector2(-HW - 0.6, -0.6), INSIDE + Vector2(HW + 0.6, -0.6), INSIDE + Vector2(HW + 0.6, deep + 0.6), INSIDE + Vector2(-HW - 0.6, deep + 0.6)])
	var ramp := PackedVector2Array([INSIDE + Vector2(-PLAT_X, STEP_Z - 0.1), INSIDE + Vector2(PLAT_X, STEP_Z - 0.1), INSIDE + Vector2(PLAT_X, STEP_Z + 0.9), INSIDE + Vector2(-PLAT_X, STEP_Z + 0.9)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, STEP_Z + 0.4), "poly": ramp, "r2": PLAT_X * PLAT_X + 4.0, "top": level + PLAT / 2.0, "grad": Vector2(0.0, PLAT / 1.0)})      # (the three steps, as a slope)
	var plat := PackedVector2Array([INSIDE + Vector2(-PLAT_X, STEP_Z + 0.9), INSIDE + Vector2(PLAT_X, STEP_Z + 0.9), INSIDE + Vector2(PLAT_X, deep + 0.6), INSIDE + Vector2(-PLAT_X, deep + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, (STEP_Z + 0.9 + deep) / 2.0), "poly": plat, "r2": 160.0, "top": level + PLAT})
	MapData.decks.append({"o": INSIDE + Vector2(0.0, deep / 2.0), "poly": edge, "r2": (HW + 2.0) * (HW + 2.0) + (deep / 2.0 + 2.0) * (deep / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	crown = SPRING + RISE
	_spots()
	_floor()
	_walls()
	_apse()
	_columns()
	_vaults()
	_windows()
	_pews()
	_chancel()
	_altar()
	_retablos()
	_lobbies()
	_confessional()
	_font()
	_stations()
	_stand()
	_walls_images()
	_lamps()
	home()
	_commit()
	_indoors(self)

## Free to visit when there is no mass (the user, 14 Dec 2026: «que cuando no haya misa se pueda visitar como un
## edificio más, que haya algún NPC de vieja dando vueltas»). The game is the world's parent.
func _process(dt: float) -> void:
	open = not misa
	var game = W.get_parent() if W != null and is_instance_valid(W) else null
	if game == null or game.get("npcs") == null or game.get("player") == null:
		return
	if _foto and String(game.get("phase")) == "free" and game.get("inside_of") != self:
		game.indoors = true
		game.inside_of = self
	_vieja_tick(game, dt)

## Where you are, for entradas.gd's camera. The hall is far too long and too full of columns for one camera on the
## door's wall: it hangs in the nave you are in (the centre one, or a side one, changed half a metre past the line of
## columns), behind you towards the foot, clear of the columns, the lobbies and the brackets, and comes up the nave
## with you.
func room_at(pp: Vector2) -> Dictionary:
	var p := pp - INSIDE
	if _nave == 0:
		if absf(p.x) > COLS_X + 0.5:
			_nave = 1 if p.x > 0.0 else -1
	elif absf(p.x) < COLS_X - 0.5 or p.x * _nave < 0.0:
		_nave = 0
	if _nave == 0:                                    # (clear of the west door's lobby)
		var zc: float = clampf(p.y - CAM_BACK, WEST_LOBBY[1] + 0.25, NAVE - 6.0)
		return {"o": INSIDE + Vector2(0.0, zc), "fwd": Vector2(0, 1), "side": Vector2(-1, 0), "half": 4.0, "deep": CAM_DEEP, "tall": TOP, "name": "nave"}
	var z0: float = clampf(p.y - CAM_BACK_SIDE, 1.75, NAVE - 6.0)      # (nearer in a side nave: the side door's lobby hides less of the wall's aisle behind it)
	if _nave == 0:
		return {"o": INSIDE + Vector2(0.0, z0), "fwd": Vector2(0, 1), "side": Vector2(-1, 0), "half": 4.0, "deep": CAM_DEEP, "tall": TOP, "name": "nave"}
	return {"o": INSIDE + Vector2(_nave * CAM_SIDE, z0), "fwd": Vector2(0, 1), "side": Vector2(_nave, 0), "half": 3.0, "deep": CAM_DEEP, "tall": TOP, "name": "lado"}

## the set taken down (another town loaded): she goes with it, out of the game's people
func _exit_tree() -> void:
	if vieja != null and is_instance_valid(vieja):
		var game = W.get_parent() if W != null and is_instance_valid(W) else null
		if game != null and game.get("npcs") != null:
			(game.npcs as Array).erase(vieja)
		vieja.queue_free()
	vieja = null

# ---------------- the old woman ----------------
## She is one of the game's anonymous old women (its look, its name, its lines: nothing of her own), made the first
## time you come in by day. She walks from one thing to another -- the retables, the steps, the font, the confessional,
## a Station of the Cross -- and stands a while before each. Nobody sees her come or go: whether she is here is
## settled as you come in through the door, and the mass (`misa`) sends her away.
func vieja_spot(k: int) -> Vector2:
	return town_at(V_NODES[k].x, V_NODES[k].y)

## the spots from one to another along the walks (breadth first), without the first
func vieja_route(from: int, to: int) -> Array:
	var prev := {from: from}
	var todo: Array = [from]
	while not todo.is_empty():
		var c: int = todo.pop_front()
		if c == to:
			break
		for e: Array in V_EDGES:
			var nx: int = -1
			if int(e[0]) == c:
				nx = int(e[1])
			elif int(e[1]) == c:
				nx = int(e[0])
			if nx >= 0 and not prev.has(nx):
				prev[nx] = c
				todo.append(nx)
	var out: Array = []
	if not prev.has(to):
		return out
	var k: int = to
	while k != from:
		out.push_front(k)
		k = prev[k]
	return out

## send her to one of the spots (the self-test; a scene)
func vieja_go(to: int) -> void:
	if vieja == null or not is_instance_valid(vieja):
		return
	_v_path = vieja_route(_v_at, to)
	_v_wait = 0.0
	if not _v_path.is_empty():
		vieja.home = vieja_spot(int(_v_path[0]))

func _vieja_make(game) -> void:
	var lk: Dictionary = game._neighbour_look("old_f")
	lk["voice_i"] = (game.NEIGHBOUR_VOICES as Array).find("old_f")
	lk.erase("carro")                            # (no shopping trolley and no cigarette in here)
	lk["smoke"] = false
	_v_at = [1, 6, 7, 8, 9].pick_random()        # (up the nave: not by the door you come in at)
	if _foto:
		_v_at = 1
	vieja = game.spawn_neighbour(vieja_spot(_v_at), true, lk)
	if vieja == null:
		return
	vieja.home = vieja.p
	vieja.set_meta("iglesia", true)
	_vieja_face()
	_v_path = []
	_v_wait = randf_range(3.0, 9.0)

func _vieja_face() -> void:
	if V_LOOKS.has(_v_at):
		var to: Vector2 = town_at(V_LOOKS[_v_at].x, V_LOOKS[_v_at].y) - vieja.p
		vieja.h = atan2(to.x, to.y)
		vieja.sync()

func _vieja_tick(game, dt: float) -> void:
	var inside: bool = bool(game.get("indoors")) and game.get("inside_of") == self
	if vieja != null and not is_instance_valid(vieja):
		vieja = null
	var hour: float = float(game.get("clock")) if game.get("clock") != null else 12.0
	var by_day: bool = not misa and hour >= V_HOURS.x and hour < V_HOURS.y
	if inside and (not _v_in or vieja == null):  # coming in (or a game loaded in here): here or not, as the door blinks
		if by_day and vieja == null and game.has_method("spawn_neighbour") and game.has_method("_neighbour_look"):
			_vieja_make(game)
		if vieja != null and not _v_in:
			vieja.away = not by_day
			vieja.visible = by_day
	_v_in = inside
	if vieja == null:
		return
	if misa and not vieja.away:                  # the mass: away (its scene fades in over it)
		vieja.away = true
		vieja.visible = false
	if vieja.away or not inside:
		return
	_v_t -= dt
	if _v_t > 0.0:
		return
	var step: float = 0.25 - _v_t
	_v_t = 0.25
	if vieja.state == "fly" or vieja.state == "down" or (game.get("dlg") != null and game.dlg.get("from") == vieja):
		return
	if (vieja.p as Vector2).distance_to(vieja.home) > 0.6:
		return                                   # (still on her way to the next spot)
	if not _v_path.is_empty():
		_v_at = int(_v_path.pop_front())
		if not _v_path.is_empty():
			vieja.home = vieja_spot(int(_v_path[0]))
			return
		_vieja_face()                            # there: a while before it
		vieja_stops += 1
		_v_wait = randf_range(V_STAY.x, V_STAY.y)
		return
	_v_wait -= step
	if _v_wait > 0.0:
		return
	var to_k: int = _v_at
	var stops: Array = V_LOOKS.keys()
	while to_k == _v_at:
		to_k = int(stops.pick_random())
	_v_path = vieja_route(_v_at, to_k)
	if not _v_path.is_empty():
		vieja.home = vieja_spot(int(_v_path[0]))

## on render layer 11 (no sun), and drawn only from near
func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
		if n.has_meta("far0"):                    # (a range of its own: the game's retune of the far pieces leaves it)
			n.remove_meta("far0")
		(n as GeometryInstance3D).visibility_range_end = SEE
		(n as GeometryInstance3D).visibility_range_end_margin = 4.0
	for c in n.get_children():
		_indoors(c)

## a spot of the set as a place of the town
func town_at(x: float, z: float) -> Vector2:
	return INSIDE + Vector2(x, z)

## a point of the set in the world (for a camera)
func point(x: float, y: float, z: float) -> Vector3:
	return Vector3(INSIDE.x + x, level + y, INSIDE.y + z)

## where the k-th of a pew's places is, counted from the centre aisle outwards
func pew_place(i: int, k: int) -> Vector2:
	if i < 0 or i >= pews.size():
		return in_spawn
	var p: Dictionary = pews[i]
	var c: Vector2 = p["c"]
	var half: float = p["half"]
	var side: float = 1.0 if c.x >= INSIDE.x else -1.0
	var inner: float = c.x - side * (half - PLACE / 2.0 - 0.08)
	return Vector2(inner + side * PLACE * clampi(k, 0, int(p["n"]) - 1), c.y)

# ---------------- the spots Eventos reads ----------------
func _spots() -> void:
	in_door = town_at(0.0, 2.2)
	in_spawn = town_at(0.0, 3.2)
	altar_spot = town_at(0.0, 35.75)
	ambo_spot = town_at(-3.3, 33.5)
	sede_spot = town_at(-1.35, 39.4)
	aisle = [town_at(0.0, 3.6), town_at(0.0, 30.4)]
	font_spot = town_at(-7.2, 3.0)
	back_spots = [town_at(-2.3, 2.4), town_at(2.3, 2.4), town_at(-3.6, 2.9), town_at(3.6, 2.9), town_at(5.0, 2.4)]
	organ_spot = town_at(0.0, 1.0)
	shots = {
		"fondo": [point(0.7, 2.3, 2.6), point(0.0, 4.6, 36.0), 62.0],
		"ambon": [point(-1.2, 2.0, 28.0), point(-3.3, PLAT + 1.45, 33.4), 38.0],
		"altar": [point(0.9, PLAT + 2.1, 36.7), point(0.0, 1.0, 18.0), 60.0],
	}
	# the pews, in four blocks: two in the centre nave either side of its aisle, one in each side nave
	var rows: int = int(floor((PEW_TO - PEW_FROM) / PEW_STEP)) + 1
	var best := 1e9
	for r in range(rows):
		var z: float = PEW_TO - r * PEW_STEP
		for b: Array in [["centro_izq", 0.9, 3.6], ["centro_der", -3.6, -0.9], ["lado_izq", 6.05, 10.6], ["lado_der", -10.6, -6.05]]:
			var x0: float = b[1]
			var x1: float = b[2]
			if z > LOBBY.x - 0.9 and z < LOBBY.y + 0.9:      # (the lobbies come out of the walls here)
				if x1 > 9.0:
					x1 = 9.0
				if x0 < -9.0:
					x0 = -9.0
			var half: float = (x1 - x0) / 2.0
			pews.append({"c": town_at((x0 + x1) / 2.0, z), "y": level + 0.45, "h": 0.0, "half": half, "n": int(floor((x1 - x0 - 0.16) / PLACE)), "row": r, "block": String(b[0])})
			if String(b[0]) == "centro_izq" and absf(z - 17.5) < best:
				best = absf(z - 17.5)
				player_pew = pews.size() - 1
	player_place = pew_place(player_pew, 0)

# ---------------- the shell ----------------
func _floor() -> void:
	quad(Vector3(-HW, 0, 0), Vector3(HW, 0, 0), Vector3(HW, 0, NAVE), Vector3(-HW, 0, NAVE), "suelo", Vector3.UP)
	var pts := PackedVector2Array([Vector2(APSE_R, NAVE)])
	for i in range(17):
		var a := PI * i / 16.0
		pts.append(Vector2(APSE_R * cos(a), NAVE + 0.6 + APSE_R * sin(a)))
	pts.append(Vector2(-APSE_R, NAVE))
	flat(pts, 0.0, "suelo")

## what every wall has, in its own frame (x along it, +z into the church): the plaster over the dado, the dado of
## granite standing 3 cm out, its ledge, the moulding half way up. `gaps`: stretches [from, to] of it left open.
func _wall(length: float, gaps: Array = []) -> void:
	var cuts: Array = [0.0]
	for gp: Array in gaps:
		cuts.append(float(gp[0]))
		cuts.append(float(gp[1]))
	cuts.append(length)
	for k in range(0, cuts.size(), 2):
		var x0: float = cuts[k]
		var x1: float = cuts[k + 1]
		if x1 - x0 < 0.01:
			continue
		quad(Vector3(x0, DADO, 0), Vector3(x1, DADO, 0), Vector3(x1, TOP, 0), Vector3(x0, TOP, 0), "pared", Vector3(0, 0, 1))
		quad(Vector3(x0, 0, 0.03), Vector3(x1, 0, 0.03), Vector3(x1, DADO, 0.03), Vector3(x0, DADO, 0.03), "granito", Vector3(0, 0, 1))
		var a: float = x0 + (0.01 if k > 0 else 0.0)              # (at a gap they stop a finger short of its jamb)
		var b: float = x1 - (0.01 if k + 2 < cuts.size() else 0.0)
		box(a, DADO, -0.05, b - a, 0.07, 0.11, "granito")
		box(a, BAND, -0.05, b - a, 0.14, 0.13, "nervio")
		box(a, BAND + 0.14, -0.05, b - a, 0.06, 0.09, "nervio")

func _walls() -> void:
	face(Vector2(-HW, 0.0), Vector2(HW, 0.0))            # the west wall, at the foot
	_wall(2.0 * HW)
	face(Vector2(-HW, NAVE), Vector2(-HW, 0.0))          # the south wall (at your right)
	_wall(NAVE)
	face(Vector2(HW, 0.0), Vector2(HW, NAVE))            # the north wall (at your left)
	_wall(NAVE)
	face(Vector2(HW, NAVE), Vector2(-HW, NAVE))          # the east wall, with the apse's arch in its middle
	_wall(2.0 * HW, [[HW - APSE_R, HW + APSE_R]])
	spandrels(HW, APSE_SPRING, APSE_R, 0.0, "pared", 10)
	quad(Vector3(HW - APSE_R, APSE_SPRING + APSE_R, 0), Vector3(HW + APSE_R, APSE_SPRING + APSE_R, 0), Vector3(HW + APSE_R, TOP, 0), Vector3(HW - APSE_R, TOP, 0), "pared", Vector3(0, 0, 1))
	ring(HW, APSE_SPRING, APSE_R - 0.02, APSE_R + 0.55, 0.07, 0.3, "nervio", 14)      # the arch's own stones, a hand proud of the wall
	for sx: float in [-1.0, 1.0]:                        # its imposts
		box(HW + sx * (APSE_R + 0.28) - 0.42, APSE_SPRING - 0.3, -0.05, 0.84, 0.3, 0.2, "nervio")
	home()
	for sx: float in [-1.0, 1.0]:                        # the corners up to there: the wall is 60 cm thick at the arch
		quad(Vector3(sx * APSE_R, 0, NAVE), Vector3(sx * APSE_R, 0, NAVE + 0.6), Vector3(sx * APSE_R, APSE_SPRING, NAVE + 0.6), Vector3(sx * APSE_R, APSE_SPRING, NAVE), "pared", Vector3(-sx, 0, 0))
	# what stops you: the four walls, and the apse's curve as three
	solid(Vector3(0, 3.0, -0.3), Vector3(2.0 * HW + 1.2, 6.0, 0.6))
	solid(Vector3(-HW - 0.3, 3.0, NAVE / 2.0), Vector3(0.6, 6.0, NAVE))
	solid(Vector3(HW + 0.3, 3.0, NAVE / 2.0), Vector3(0.6, 6.0, NAVE))
	for sx: float in [-1.0, 1.0]:
		solid(Vector3(sx * (HW + APSE_R) / 2.0, 3.0, NAVE + 0.3), Vector3(HW - APSE_R, 6.0, 0.6))
		solid(Vector3(sx * (APSE_R + 0.1), 3.0, NAVE + 0.6 + APSE_R * 0.45), Vector3(0.6, 6.0, APSE_R * 0.9 + 1.2), -sx * 0.5)
	solid(Vector3(0, 3.0, NAVE + 0.6 + APSE_R + 0.2), Vector3(APSE_R * 1.3, 6.0, 0.6))

## the apse: a round wall and, over it, a quarter of a ball of white coffers
func _apse() -> void:
	var n := 16
	var mid := Vector3(0, 0, NAVE + 0.6)
	var r: float = APSE_R
	for i in range(n):
		var a0 := PI * i / n
		var a1 := PI * (i + 1) / n
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var inw: Vector3 = -((d0 + d1) / 2.0).normalized()
		quad(mid + d0 * r + Vector3(0, DADO, 0), mid + d1 * r + Vector3(0, DADO, 0), mid + d1 * r + Vector3(0, APSE_SPRING, 0), mid + d0 * r + Vector3(0, APSE_SPRING, 0), "pared", inw)
		var rd: float = r - 0.03
		quad(mid + d0 * rd, mid + d1 * rd, mid + d1 * rd + Vector3(0, DADO, 0), mid + d0 * rd + Vector3(0, DADO, 0), "granito", inw)
		quad(mid + d0 * (r + 0.04) + Vector3(0, DADO, 0), mid + d1 * (r + 0.04) + Vector3(0, DADO, 0), mid + d1 * (rd - 0.04) + Vector3(0, DADO, 0), mid + d0 * (rd - 0.04) + Vector3(0, DADO, 0), "granito", Vector3.UP)
		# the cornice the dome stands on
		var rc: float = r - 0.16
		quad(mid + d0 * rc + Vector3(0, APSE_SPRING - 0.2, 0), mid + d1 * rc + Vector3(0, APSE_SPRING - 0.2, 0), mid + d1 * rc + Vector3(0, APSE_SPRING, 0), mid + d0 * rc + Vector3(0, APSE_SPRING, 0), "nervio", inw)
		quad(mid + d0 * (r + 0.04) + Vector3(0, APSE_SPRING - 0.2, 0), mid + d1 * (r + 0.04) + Vector3(0, APSE_SPRING - 0.2, 0), mid + d1 * rc + Vector3(0, APSE_SPRING - 0.2, 0), mid + d0 * rc + Vector3(0, APSE_SPRING - 0.2, 0), "nervio", Vector3.DOWN)
		var rings := 6
		for j in range(rings):
			var t0 := PI / 2.0 * j / rings
			var t1 := PI / 2.0 * (j + 1) / rings
			var p00 := mid + Vector3(0, APSE_SPRING, 0) + Vector3(d0.x * cos(t0), sin(t0), d0.z * cos(t0)) * r
			var p10 := mid + Vector3(0, APSE_SPRING, 0) + Vector3(d1.x * cos(t0), sin(t0), d1.z * cos(t0)) * r
			var p11 := mid + Vector3(0, APSE_SPRING, 0) + Vector3(d1.x * cos(t1), sin(t1), d1.z * cos(t1)) * r
			var p01 := mid + Vector3(0, APSE_SPRING, 0) + Vector3(d0.x * cos(t1), sin(t1), d0.z * cos(t1)) * r
			var nn: Vector3 = -(Vector3((d0.x + d1.x) / 2.0 * cos((t0 + t1) / 2.0), sin((t0 + t1) / 2.0), (d0.z + d1.z) / 2.0 * cos((t0 + t1) / 2.0))).normalized()
			if j == rings - 1:
				tri(p00, p10, p11, "concha", nn, [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 0.5, j + 1)])
			else:
				quad(p00, p10, p11, p01, "concha", nn, [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)])
	# the short straight stretch between the arch and the round: its ceiling, a half barrel
	for i in range(n):
		var b0 := PI * i / n
		var b1 := PI * (i + 1) / n
		var q0 := Vector3(cos(b0) * r, APSE_SPRING + sin(b0) * r, NAVE)
		var q1 := Vector3(cos(b1) * r, APSE_SPRING + sin(b1) * r, NAVE)
		quad(q0, q1, q1 + Vector3(0, 0, 0.6), q0 + Vector3(0, 0, 0.6), "pared", -Vector3(cos((b0 + b1) / 2.0), sin((b0 + b1) / 2.0), 0))

## One column: a low plinth, a moulded foot, the shaft, the ringed capital under its eight-sided block (a half column
## against an end wall is the same, its back in the wall).
func _column(x: float, z: float) -> void:
	var f := Vector3(x, 0, z)
	cbox(Vector3(x, 0.14, z), Vector3(2.25, 0.28, 2.25), "granito")
	drum(f + Vector3(0, 0.28, 0), 1.08, 1.02, 0.22, "granito", 18)
	drum(f + Vector3(0, 0.5, 0), 1.0, 0.86, 0.16, "granito", 18)
	drum(f + Vector3(0, 0.66, 0), COL_R, COL_R * 0.97, 7.84, "granito", 18)
	drum(f + Vector3(0, 8.5, 0), 0.86, 0.86, 0.1, "granito", 18)            # the necking
	drum(f + Vector3(0, 8.6, 0), COL_R * 0.97, 0.8, 0.14, "granito", 18)
	drum(f + Vector3(0, 8.74, 0), 0.82, 1.06, 0.3, "granito", 18)           # the bell
	drum(f + Vector3(0, 9.04, 0), 1.12, 1.12, 0.1, "granito", 18)           # a ring
	drum(f + Vector3(0, 9.14, 0), 1.04, 1.2, 0.14, "granito", 18)
	drum(f + Vector3(0, 9.28, 0), 1.3, 1.3, 0.2, "granito", 8)              # the block the arches stand on
	drum(f + Vector3(0, 9.48, 0), 1.18, 1.12, SPRING - 9.48 + 0.06, "nervio", 8)

func _columns() -> void:
	for k in range(1, BAYS):
		for sx: float in [-1.0, 1.0]:
			_column(sx * COLS_X, k * BAY)
			solid(Vector3(sx * COLS_X, 3.0, k * BAY), Vector3(1.5, 6.0, 1.5))
			solid(Vector3(sx * COLS_X, 3.0, k * BAY), Vector3(1.5, 6.0, 1.5), PI / 4.0)
			columns += 1
			for side: float in [-1.0, 1.0]:              # a bracket of three lights towards each nave
				_sconce(Vector3(sx * COLS_X + side * (COL_R - 0.02), 4.3, k * BAY), Vector3(side, 0, 0))
	for sx: float in [-1.0, 1.0]:                        # half columns against the end walls
		for z: float in [0.0, NAVE]:
			_column(sx * COLS_X, z)
			solid(Vector3(sx * COLS_X, 3.0, z), Vector3(1.6, 6.0, 1.6))
			responds += 1
	# where the vaults come down on the side walls: a corbel, no pilaster under it (the user's photographs)
	for k in range(1, BAYS):
		for sx: float in [-1.0, 1.0]:
			var f := Vector3(sx * HW, 0, k * BAY)
			drum(f + Vector3(0, 8.5, 0), 0.12, 0.62, 0.5, "nervio", 12)
			drum(f + Vector3(0, 9.0, 0), 0.7, 0.7, 0.1, "nervio", 12)
			drum(f + Vector3(0, 9.1, 0), 0.66, 0.84, 0.18, "nervio", 12)
			drum(f + Vector3(0, 9.28, 0), 0.92, 0.92, SPRING - 9.28 + 0.06, "nervio", 8)
			corbels += 1
			_sconce(Vector3(sx * (HW - 0.03), 3.6, k * BAY), Vector3(-sx, 0, 0))

## an iron bracket with three lights, on a column or a wall: `at` where it is fixed, `out` the way it sticks out
func _sconce(at: Vector3, out: Vector3) -> void:
	var across := Vector3(-out.z, 0, out.x)
	bar(at - out * 0.04, at + out * 0.42, 0.05, 0.05, IRON_D)
	bar(at + out * 0.42 - across * 0.32, at + out * 0.42 + across * 0.32, 0.05, 0.05, IRON_D)
	bar(at + Vector3(0, -0.34, 0) - out * 0.02, at + out * 0.34, 0.04, 0.04, IRON_D)
	for k in range(3):
		var p: Vector3 = at + out * 0.42 + across * (k - 1) * 0.3
		drum(p + Vector3(0, 0.025, 0), 0.065, 0.065, 0.02, IRON_D, 8)
		drum(p + Vector3(0, 0.045, 0), 0.028, 0.028, 0.17, 0xe9e4d6, 6)
		ball(p + Vector3(0, 0.28, 0), 0.07, "luz", 1.35, 6, 4)
	sconces += 1

# ---------------- the vaults ----------------
## how far along (0..1) and how high (0..1) the i-th cut of an arch is: even steps round its curve
func _u(i: int) -> float:
	return (1.0 - cos(PI * i / N)) / 2.0

func _g(i: int) -> float:
	return sin(PI * i / N)

## One bay's vault: two barrels crossing (each bay's ceiling is the higher of the two), cut along its groins.
func _vault(x0: float, x1: float, z0: float, z1: float) -> void:
	var p: Array = []
	for j in range(N + 1):
		var row: Array = []
		for i in range(N + 1):
			row.append(Vector3(lerpf(x0, x1, _u(i)), SPRING + RISE * maxf(_g(i), _g(j)), lerpf(z0, z1, _u(j))))
		p.append(row)
	var half: int = N / 2
	for j in range(N):
		for i in range(N):
			var a: Vector3 = p[j][i]
			var b: Vector3 = p[j][i + 1]
			var c: Vector3 = p[j + 1][i + 1]
			var d: Vector3 = p[j + 1][i]
			if (i < half) == (j < half):
				_down(a, b, c)
				_down(a, c, d)
			else:
				_down(a, b, d)
				_down(b, c, d)
	vaults += 1
	# its two ribs, under the groins
	for way in range(2):
		var line: Array = []
		for i in range(N + 1):
			line.append(p[i if way == 0 else N - i][i])
		_band(line, 0.2, 0.2)
		ribs += 1

## a three-sided piece of ceiling: it faces down
func _down(a: Vector3, b: Vector3, c: Vector3) -> void:
	var n: Vector3 = (b - a).cross(c - a).normalized()
	if n.y > 0.0:
		n = -n
	tri(a, b, c, "boveda", n)

## A band of plaster under the vaults, following `pts` (a curve in one upright plane, from one springing to the other):
## `w` wide, its two sides upright, its soffit `d` inside the curve. Its pieces meet edge to edge: no two share a plane.
func _band(pts: Array, w: float, d: float) -> void:
	var first: Vector3 = pts[0]
	var last: Vector3 = pts[pts.size() - 1]
	var along: Vector3 = Vector3(last.x - first.x, 0, last.z - first.z).normalized()
	var side: Vector3 = Vector3.UP.cross(along).normalized()
	var mid: Vector3 = (first + last) / 2.0
	var inner: Array = []
	for i in range(pts.size()):
		var here: Vector3 = pts[i]
		var t: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		var nrm: Vector3 = side.cross(t).normalized()
		if nrm.dot(mid - here) < 0.0:
			nrm = -nrm
		inner.append(here + nrm * d)
	var hw: Vector3 = side * (w / 2.0)
	for i in range(pts.size() - 1):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var q0: Vector3 = inner[i]
		var q1: Vector3 = inner[i + 1]
		var under: Vector3 = (q1 - q0).cross(side).normalized()
		if under.dot(mid - q0) < 0.0:
			under = -under
		quad(q0 - hw, q0 + hw, q1 + hw, q1 - hw, "nervio", under)
		quad(p0 + hw, p1 + hw, q1 + hw, q0 + hw, "nervio", side)
		quad(p0 - hw, p1 - hw, q1 - hw, q0 - hw, "nervio", -side)

## A broad arch under the meeting of two bays, from `a` to `b` on the floor's plan: it follows the vaults' own curve.
func _arch(a: Vector2, b: Vector2, w: float, d: float) -> void:
	var line: Array = []
	for i in range(N + 1):
		line.append(Vector3(lerpf(a.x, b.x, _u(i)), SPRING + RISE * _g(i), lerpf(a.y, b.y, _u(i))))
	_band(line, w, d)
	arches += 1

func _vaults() -> void:
	var xs: Array = [-HW, -COLS_X, COLS_X, HW]
	for k in range(BAYS):
		for n in range(3):
			_vault(xs[n], xs[n + 1], k * BAY, (k + 1) * BAY)
	for k in range(1, BAYS):                             # across the naves, between the bays
		for n in range(3):
			_arch(Vector2(xs[n], k * BAY), Vector2(xs[n + 1], k * BAY), 0.7, 0.34)
	for k in range(BAYS):                                # along the two lines of columns
		for sx: float in [-1.0, 1.0]:
			_arch(Vector2(sx * COLS_X, k * BAY), Vector2(sx * COLS_X, (k + 1) * BAY), 0.8, 0.38)

# ---------------- the windows, the lights ----------------
## small arched windows of coloured glass high in the south wall and one over the door
func _windows() -> void:
	face(Vector2(-HW, NAVE), Vector2(-HW, 0.0))
	for k in range(BAYS):
		_window(NAVE - (k + 0.5) * BAY, 9.9, 0.5, 1.3)
	face(Vector2(-HW, 0.0), Vector2(HW, 0.0))
	_window(HW, 9.6, 0.65, 1.7)
	home()

func _window(cx: float, y0: float, r: float, tall: float) -> void:
	arched(cx, y0, y0 + tall, r, 0.03, "vidriera", 10)
	ring(cx, y0 + tall, r, r + 0.16, 0.05, 0.02, "nervio", 10)
	for sx: float in [-1.0, 1.0]:
		box(cx + sx * (r + 0.08) - 0.08, y0, -0.05, 0.16, tall, 0.1, "nervio")
	box(cx - r - 0.22, y0 - 0.12, -0.05, 2.0 * r + 0.44, 0.12, 0.15, "nervio")
	windows += 1

## eight lights and no more (a phone's renderer takes eight to a mesh, and the whole set is a few meshes): none casts a shadow
func _lamps() -> void:
	var spots: Array = [
		[Vector3(0, 7.6, 5.5), 18.0, 0.5], [Vector3(0, 7.6, 19.0), 18.0, 0.5], [Vector3(0, 7.6, 31.0), 18.0, 0.55],
		[Vector3(-8.4, 6.6, 10.0), 15.0, 0.4], [Vector3(8.4, 6.6, 10.0), 15.0, 0.4],
		[Vector3(-8.4, 6.6, 28.5), 15.0, 0.4], [Vector3(8.4, 6.6, 28.5), 15.0, 0.4],
		[Vector3(0, 6.4, NAVE + 0.4), 12.0, 0.7],
	]
	for row: Array in spots:
		var lamp := OmniLight3D.new()
		lamp.position = row[0]
		lamp.light_color = Color(1.0, 0.92, 0.76)
		lamp.omni_range = row[1]
		lamp.light_energy = row[2]
		lamp.omni_attenuation = 0.7
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
		lamps += 1

# ---------------- the furniture ----------------
## the pews of pine, one for each of `pews`: seat, back, the rail on it, ends, and behind it the kneeler of the next row
func _pews() -> void:
	for pw: Dictionary in pews:
		var c: Vector2 = (pw["c"] as Vector2) - INSIDE
		var half: float = pw["half"]
		var x0: float = c.x - half
		var w: float = 2.0 * half
		box(x0 + 0.04, 0.4, c.y - 0.2, w - 0.08, 0.05, 0.4, PINE)
		box(x0 + 0.04, 0.5, c.y - 0.27, w - 0.08, 0.42, 0.04, PINE)
		box(x0 + 0.04, 0.92, c.y - 0.31, w - 0.08, 0.03, 0.12, PINE_D)
		box(x0 + 0.04, 0.13, c.y - 0.62, w - 0.08, 0.04, 0.16, PINE_D)
		var legs: Array = [x0, x0 + w - 0.05]
		if w > 3.4:
			legs.append(c.x - 0.025)
		for lx: float in legs:
			box(lx, 0.0, c.y - 0.31, 0.05, 0.97, 0.52, PINE_D)
			box(lx, 0.0, c.y - 0.64, 0.05, 0.19, 0.33, PINE_D)
		seat(c.x, 0.45, c.y, half - 0.1)
		solid(Vector3(c.x, 0.48, c.y - 0.06), Vector3(w, 0.96, 0.44))
		pew_count += 1

## the chancel: three steps up to a floor of stone that runs into the apse, a red carpet up its middle
func _chancel() -> void:
	var end: float = NAVE + 0.6
	for k in range(3):
		box(-PLAT_X, STEP * k, STEP_Z + TREAD * k, 2.0 * PLAT_X, STEP, end - STEP_Z - TREAD * k, STONE_S)
		var far: float = TREAD if k < 2 else 34.15 - STEP_Z - TREAD * k
		box(-1.2, STEP * (k + 1), STEP_Z + TREAD * k - 0.012, 2.4, 0.012, far, RED)
		box(-1.2, STEP * k, STEP_Z + TREAD * k - 0.012, 2.4, STEP, 0.012, RED)
	var pts := PackedVector2Array()
	for i in range(17):
		var a := PI * i / 16.0
		pts.append(Vector2((APSE_R - 0.02) * cos(a), end + (APSE_R - 0.02) * sin(a)))
	flat(pts, PLAT, STONE_S)
	for sx: float in [-1.0, 1.0]:                        # (nobody drops off its sides)
		solid(Vector3(sx * PLAT_X, 0.5, (STEP_Z + 0.9 + 36.9) / 2.0), Vector3(0.1, 1.0, 36.9 - STEP_Z - 0.9))

## the altar under its white cloth, six candles and a plain cross on it; the ambo; six red chairs before the retable
func _altar() -> void:
	var y: float = PLAT
	box(-1.15, y, 34.2, 2.3, 0.95, 0.8, STONE_S)
	box(-1.4, y + 0.95, 34.1, 2.8, 0.05, 1.0, CLOTH)
	box(-1.4, y + 0.62, 34.088, 2.8, 0.33, 0.012, CLOTH)
	box(-1.4, y + 0.56, 34.084, 2.8, 0.06, 0.012, 0xd9d2bd)
	for sx: float in [-1.0, 1.0]:
		for k in range(3):
			var f := Vector3(sx * (0.75 + 0.2 * k), y + 1.0, 34.85)
			drum(f, 0.05, 0.03, 0.03, BRASS, 8)
			drum(f + Vector3(0, 0.03, 0), 0.014, 0.014, 0.22 + 0.05 * k, BRASS, 6)
			drum(f + Vector3(0, 0.25 + 0.05 * k, 0), 0.018, 0.018, 0.2, 0xf0ead8, 6)
			ball(f + Vector3(0, 0.48 + 0.05 * k, 0), 0.022, "luz", 1.5, 6, 4)
	drum(Vector3(0, y + 1.0, 34.9), 0.07, 0.05, 0.04, BRASS, 8)
	box(-0.015, y + 1.04, 34.885, 0.03, 0.42, 0.03, BRASS)
	box(-0.1, y + 1.3, 34.888, 0.2, 0.03, 0.024, BRASS)
	solid(Vector3(0, y + 0.5, 34.6), Vector3(2.8, 1.0, 1.0))
	# the ambo, at the chancel's right-hand corner: white stone, a gilt round on its front
	box(-3.6, y, 32.55, 0.6, 1.05, 0.42, 0xe6e2d6)
	box(-3.66, y + 1.05, 32.5, 0.72, 0.05, 0.54, 0xdcd7c8)
	box(-3.43, y + 0.52, 32.538, 0.26, 0.26, 0.012, "oro_c")
	box(-3.38, y + 0.57, 32.526, 0.16, 0.16, 0.012, "oro")
	solid(Vector3(-3.3, y + 0.55, 32.76), Vector3(0.7, 1.1, 0.5))
	# the chairs, their backs to the retable
	for sx: float in [-1.0, 1.0]:
		for k in range(3):
			var cx: float = sx * (1.35 + 0.72 * k)
			var cz := 39.5
			box(cx - 0.25, y + 0.4, cz - 0.22, 0.5, 0.08, 0.45, RED)
			box(cx - 0.25, y + 0.48, cz + 0.2, 0.5, 0.62, 0.06, RED)
			box(cx - 0.28, y + 1.1, cz + 0.19, 0.56, 0.06, 0.08, "oro_c")
			for lx: float in [cx - 0.27, cx + 0.22]:
				box(lx, y, cz - 0.23, 0.05, 0.4, 0.05, "oro")
				box(lx, y, cz + 0.21, 0.05, 1.09, 0.06, "oro")
			chairs += 1
	seat(-1.35, y + 0.48, 39.5, 0.2, Vector3(0, 0, -1))

# -- the images (the user, 14 Dec 2026: «Estaría bien poner imágenes a nuestro estilo»): carved figures made the
#    way the game makes everything, of a few plain pieces each --
## An image standing at (cx, yb) in the frame being built, `tall` to its crown, its halo on the plane `halo_z`:
## im = [what it is, the robe's colour, the cloak's, the hair's (or the veil's)]. A robe, a cloak over the shoulders
## set back so the robe shows down its front, a round head with its hair, a gilt halo, the arms and what it holds.
func _imagen(cx: float, yb: float, zc: float, tall: float, halo_z: float, im: Array) -> void:
	var what := String(im[0])
	if what == "calvario" or what == "cruz":
		_cruz(cx, yb, zc - 0.02, tall, what == "calvario")
		images += 1
		return
	var robe: int = im[1]
	var cloak: int = im[2]
	var hair: int = im[3]
	var k: float = tall / 1.5
	var head_y: float = yb + tall * 0.86
	var wide: bool = what == "virgen"
	drum(Vector3(cx, yb, zc), (0.2 if not wide else 0.22) * k, 0.13 * k, tall * 0.76, robe, 8)
	drum(Vector3(cx, yb + (0.012 if wide else tall * 0.12), zc - (0.13 if wide else 0.09) * k), (0.3 if wide else 0.245) * k, 0.17 * k, tall * (0.78 if wide else 0.62), cloak, 6)      # (six sides to the robe's eight: no face of one lies along a face of the other)
	ball(Vector3(cx, head_y, zc), 0.115 * k, SKIN, 1.0, 8, 5)
	ball(Vector3(cx, head_y + 0.03 * k, zc - 0.04 * k), 0.124 * k, hair, 1.0, 10, 6)      # (cut otherwise than the head: no face of one along a face of the other)
	slab(oval(cx, head_y + 0.01 * k, 0.21 * k, 0.21 * k, 12), halo_z, 0.0, "oro_c")
	var sh: float = yb + tall * 0.68                 # the shoulders
	var lh := Vector3(cx + 0.12 * k, yb + tall * 0.5, zc + 0.2 * k)       # the left hand, as it holds something before it
	var rh := Vector3(cx - 0.12 * k, yb + tall * 0.5, zc + 0.2 * k)
	if what == "salvador" or what == "obispo":       # the right hand raised to bless
		rh = Vector3(cx - 0.22 * k, yb + tall * 0.8, zc + 0.14 * k)
	bar(Vector3(cx + 0.17 * k, sh, zc + 0.04 * k), lh, 0.075 * k, 0.075 * k, cloak)
	bar(Vector3(cx - 0.17 * k, sh, zc + 0.04 * k), rh, 0.075 * k, 0.075 * k, cloak)
	ball(lh, 0.045 * k, SKIN, 1.0, 6, 4)
	ball(rh, 0.045 * k, SKIN, 1.0, 6, 4)
	match what:
		"salvador":                                  # the Saviour: a tall gilt cross in his left hand
			drum(Vector3(lh.x + 0.04 * k, yb, lh.z), 0.014 * k, 0.014 * k, tall * 1.06, "oro_c", 6)
			box(lh.x + 0.04 * k - 0.1 * k, yb + tall * 0.94, lh.z - 0.012 * k, 0.2 * k, 0.03 * k, 0.024 * k, "oro_c")
		"llaves":                                    # Saint Peter: two keys in his right hand, a book in his left
			box(rh.x - 0.02 * k, rh.y - 0.2 * k, rh.z + 0.03 * k, 0.025 * k, 0.2 * k, 0.02 * k, "oro_c")
			box(rh.x + 0.02 * k, rh.y - 0.17 * k, rh.z + 0.035 * k, 0.025 * k, 0.17 * k, 0.02 * k, 0x9a9a98)
			box(lh.x - 0.06 * k, lh.y - 0.02 * k, lh.z + 0.02 * k, 0.12 * k, 0.16 * k, 0.04 * k, 0x6b1f1c)
		"libro":                                     # a book held before the breast
			box(cx - 0.07 * k, lh.y - 0.02 * k, lh.z + 0.02 * k, 0.14 * k, 0.18 * k, 0.04 * k, 0x6b1f1c)
		"palma":                                     # a martyr: her palm in her right hand
			bar(rh + Vector3(0, -0.05 * k, 0.02 * k), rh + Vector3(-0.06 * k, 0.5 * k, 0.0), 0.05 * k, 0.02 * k, 0x5f8a3a)
		"baston":                                    # a staff taller than he is, a knob on it
			drum(Vector3(rh.x - 0.03 * k, yb, rh.z), 0.016 * k, 0.016 * k, tall * 1.02, 0x5a3a22, 6)
			ball(Vector3(rh.x - 0.03 * k, yb + tall * 1.04, rh.z), 0.04 * k, 0x5a3a22, 1.0, 6, 4)
		"nino", "virgen":                            # the Child on the left arm
			drum(Vector3(lh.x + 0.02 * k, lh.y - 0.02 * k, lh.z - 0.02 * k), 0.07 * k, 0.05 * k, 0.2 * k, 0xf0ece0, 6)
			ball(Vector3(lh.x + 0.02 * k, lh.y + 0.24 * k, lh.z - 0.02 * k), 0.06 * k, SKIN, 1.0, 6, 4)
		"obispo":                                    # his crozier in his left hand
			drum(Vector3(lh.x + 0.05 * k, yb, lh.z), 0.014 * k, 0.014 * k, tall * 1.0, "oro_c", 6)
			ball(Vector3(lh.x + 0.02 * k, yb + tall * 1.0, lh.z), 0.045 * k, "oro_c", 1.0, 6, 4)
	if what == "virgen":                             # her crown
		drum(Vector3(cx, head_y + 0.13 * k, zc - 0.02 * k), 0.075 * k, 0.1 * k, 0.09 * k, "oro_c", 8)
	elif what == "obispo":                           # his mitre
		drum(Vector3(cx, head_y + 0.1 * k, zc - 0.02 * k), 0.1 * k, 0.03 * k, 0.2 * k, 0xf0ece0, 8)
	images += 1

## a cross of dark wood with the Christ on it, standing at (cx, yb) in the frame being built; `full`: the Calvary's
## (a taller one, a gilt halo behind his head)
func _cruz(cx: float, yb: float, z: float, tall: float, full: bool) -> void:
	var wood := 0x3a2414
	var arm: float = tall * 0.3
	var bar_y: float = yb + tall * 0.72
	box(cx - tall * 0.03, yb, z, tall * 0.06, tall, tall * 0.045, wood)
	box(cx - arm, bar_y, z + 0.012, 2.0 * arm, tall * 0.06, tall * 0.045, wood)
	var front: float = z + tall * 0.045 + 0.036
	var k: float = tall
	drum(Vector3(cx, yb + tall * 0.2, front + 0.035 * k), 0.032 * k, 0.05 * k, tall * 0.26, SKIN, 6)        # the legs
	drum(Vector3(cx, yb + tall * 0.4, front + 0.04 * k), 0.06 * k, 0.055 * k, tall * 0.08, 0xf0ece0, 6)       # the cloth
	drum(Vector3(cx, yb + tall * 0.48, front + 0.04 * k), 0.05 * k, 0.065 * k, tall * 0.22, SKIN, 6)        # the body
	ball(Vector3(cx + 0.012 * k, bar_y + tall * 0.035, front + 0.05 * k), 0.045 * k, SKIN, 1.0, 6, 4)
	ball(Vector3(cx + 0.012 * k, bar_y + tall * 0.045, front + 0.035 * k), 0.048 * k, 0x3a2a1c, 1.0, 8, 5)
	for sx: float in [-1.0, 1.0]:
		bar(Vector3(cx + sx * 0.05 * k, yb + tall * 0.68, front + 0.03 * k), Vector3(cx + sx * arm * 0.9, bar_y + tall * 0.04, front + 0.015 * k), 0.03 * k, 0.03 * k, SKIN)
	if full:
		slab(oval(cx + 0.012 * k, bar_y + tall * 0.04, 0.085 * k, 0.085 * k, 10), z + tall * 0.045 + 0.024, 0.0, "oro_c")

## the Virgin on her stand at the chancel's left-hand corner, facing the nave: a wide blue mantle, her crown, the
## Child on her arm, on a stand draped in silver grey
func _stand() -> void:
	var sxm := 3.5
	var szm := 33.2
	face(Vector2(sxm + 0.5, szm), Vector2(sxm - 0.5, szm))
	box(0.05, PLAT, -0.45, 0.9, 0.62, 0.9, 0xb9bdc4)
	box(0.0, PLAT + 0.62, -0.5, 1.0, 0.05, 1.0, 0xd6d9de)
	box(0.14, PLAT + 0.67, -0.36, 0.72, 0.12, 0.72, "oro_c")
	for ex: float in [0.1, 0.9]:
		for ez: float in [-0.4, 0.4]:
			drum(Vector3(ex, PLAT + 0.67, ez), 0.035, 0.035, 0.34, 0xd6d9de, 6)
			ball(Vector3(ex, PLAT + 1.05, ez), 0.05, 0xf0ece0, 1.0, 6, 4)
	slab(oval(0.5, PLAT + 0.79 + 1.3 * 0.87, 0.3, 0.3, 14), -0.12, 0.0, "oro_c")
	_imagen(0.5, PLAT + 0.79, 0.0, 1.3, -0.105, ["virgen", 0xf0ece0, 0x2c5a9a, 0xf0ece0])
	home()
	solid(Vector3(sxm, PLAT + 0.55, szm), Vector3(1.0, 1.1, 1.0))

## The great Saint Christopher painted on the south wall by the head of its nave, the Child on his shoulder, wading
## the river with his staff; and a crucifix on the north wall across from him.
func _walls_images() -> void:
	face(Vector2(-HW, 33.6), Vector2(-HW, 30.6))          # (between two Stations of the Cross)
	var x0 := 0.3
	var y0 := 2.95
	var w := 2.4
	var h := 4.0
	box(x0, y0, -0.05, w, h, 0.062, 0xd8c79a)                                # the plaster it is painted on
	for e: Array in [[x0 - 0.06, y0 - 0.06, w + 0.12, 0.06], [x0 - 0.06, y0 + h, w + 0.12, 0.06], [x0 - 0.06, y0, 0.06, h], [x0 + w, y0, 0.06, h]]:
		box(e[0], e[1], -0.05, e[2], e[3], 0.075, 0x7a5a2a)
	var mx: float = x0 + w / 2.0
	box(x0, y0, 0.012, w, 0.5, 0.01, 0x4f7088)                               # the river
	box(x0, y0 + 0.5, 0.012, w, 0.07, 0.02, 0x86a3b4)
	slab(oval(mx - 0.1, y0 + 3.05, 0.36, 0.36, 14), 0.022, 0.0, 0xc79a3a)      # his halo
	slab(oval(mx + 0.55, y0 + 3.52, 0.24, 0.24, 12), 0.022, 0.0, 0xe6bd5c)     # the Child's
	slab(PackedVector2Array([Vector2(mx - 1.0, y0 + 0.75), Vector2(mx + 0.95, y0 + 0.6), Vector2(mx + 0.62, y0 + 2.7), Vector2(mx - 0.72, y0 + 2.7)]), 0.032, 0.0, 0x2f4a36)      # the cloak, blown out behind
	for sx: float in [-1.0, 1.0]:                                             # the legs, in the water to the knee
		slab(PackedVector2Array([Vector2(mx + sx * 0.36 - 0.17, y0 + 0.3), Vector2(mx + sx * 0.36 + 0.17, y0 + 0.3), Vector2(mx + sx * 0.3 + 0.2, y0 + 1.3), Vector2(mx + sx * 0.3 - 0.2, y0 + 1.3)]), 0.042, 0.0, 0xb9825a)
	slab(PackedVector2Array([Vector2(mx - 0.66, y0 + 1.1), Vector2(mx + 0.62, y0 + 1.1), Vector2(mx + 0.52, y0 + 2.75), Vector2(mx - 0.6, y0 + 2.75)]), 0.052, 0.0, 0x8c2f2a)      # the tunic
	box(mx - 0.64, y0 + 1.82, 0.052, 1.24, 0.12, 0.01, 0x5a3a22)               # its belt
	slab(oval(mx - 0.1, y0 + 3.05, 0.24, 0.27, 12), 0.062, 0.0, 0xc9966a)     # his head, turned up to the Child
	slab(oval(mx - 0.1, y0 + 2.9, 0.22, 0.17, 10), 0.072, 0.0, 0x3a2a1c)       # his beard
	slab(PackedVector2Array([Vector2(mx + 0.2, y0 + 2.5), Vector2(mx + 0.5, y0 + 2.45), Vector2(mx + 0.66, y0 + 3.2), Vector2(mx + 0.44, y0 + 3.24)]), 0.062, 0.0, 0xc9966a)      # the arm that holds him
	slab(PackedVector2Array([Vector2(mx + 0.36, y0 + 3.0), Vector2(mx + 0.78, y0 + 3.0), Vector2(mx + 0.66, y0 + 3.42), Vector2(mx + 0.46, y0 + 3.42)]), 0.072, 0.0, 0xf0ece0)       # the Child, in white
	slab(oval(mx + 0.55, y0 + 3.52, 0.14, 0.15, 10), 0.082, 0.0, 0xe0b592)
	slab(oval(mx + 0.78, y0 + 3.3, 0.09, 0.09, 8), 0.082, 0.0, 0x2c5a9a)      # the world in his hand
	slab(PackedVector2Array([Vector2(mx - 0.62, y0 + 2.4), Vector2(mx - 0.4, y0 + 2.5), Vector2(mx - 0.78, y0 + 2.95), Vector2(mx - 0.95, y0 + 2.8)]), 0.062, 0.0, 0xc9966a)      # the arm on the staff
	box(mx - 0.98, y0 + 0.15, 0.07, 0.09, 3.45, 0.012, 0x5a3a22)             # the staff, a palm sprouting from its top
	for k in range(3):
		slab(PackedVector2Array([Vector2(mx - 0.935, y0 + 3.55), Vector2(mx - 0.935 + (k - 1) * 0.3 + 0.08, y0 + 3.92), Vector2(mx - 0.935 + (k - 1) * 0.3 - 0.08, y0 + 3.92)]), 0.092, 0.0, 0x5f8a3a)
	paintings += 1
	home()
	face(Vector2(HW, 30.6), Vector2(HW, 33.6))                                # the crucifix, across the church
	_cruz(1.5, 3.0, 0.012, 2.9, true)
	images += 1
	home()

# -- retables: gilt architecture, an image in each niche, a painting in each panel --
## a niche: a dark arched hollow in a bright frame, a little pedestal in it; `shrine`: the tabernacle instead
func _nicho(cx: float, y0: float, r: float, straight: float, shrine: bool) -> void:
	arched(cx, y0, y0 + straight, r, 0.32, DARK, 8)
	ring(cx, y0 + straight, r, r + 0.07, 0.36, 0.03, "oro_c", 8)
	for sx: float in [-1.0, 1.0]:
		box(cx + sx * (r + 0.035) - 0.035, y0, 0.25, 0.07, straight, 0.11, "oro_c")
	box(cx - r - 0.1, y0 - 0.08, 0.25, 2.0 * r + 0.2, 0.08, 0.17, "oro_c")
	if shrine:
		box(cx - 0.3, y0, 0.25, 0.6, 0.72, 0.3, "oro_c")
		box(cx - 0.13, y0 + 0.14, 0.55, 0.26, 0.42, 0.012, "oro_o")
		drum(Vector3(cx, y0 + 0.72, 0.4), 0.26, 0.05, 0.2, "oro", 10)
		ball(Vector3(cx, y0 + 0.96, 0.4), 0.05, "oro_c", 1.0, 6, 4)
	else:
		box(cx - 0.16, y0, 0.25, 0.32, 0.13, 0.17, "oro")
		if not _img.is_empty():
			var im = _img.pop_front()
			if im is Array:
				var room: float = straight + r - 0.3
				var tall: float = minf(room, 2.0 * r / 0.36)
				box(cx - r * 0.72, y0 + 0.13, 0.25, r * 1.44, 0.05, minf(0.2 + r * 0.5, 0.42), "oro_c")
				_imagen(cx, y0 + 0.18, IMG_Z, tall, HALO_Z, im)
	niches += 1

## a painting grown dark with the years, in its frame
func _cuadro(r: Rect2) -> void:
	var tones: Array = [[0x2c3a55, 0x8c2f2a], [0x3a2a3e, 0x2f5a46], [0x2f4034, 0xb07a2a], [0x4a2a28, 0x2c4a7a]]
	var tone: Array = tones[_pic % tones.size()]
	_pic += 1
	box(r.position.x, r.position.y, 0.25, r.size.x, r.size.y, 0.078, tone[0])
	# a figure in it, flat: its halo, its robe, its head
	var mx: float = r.position.x + r.size.x / 2.0
	var w: float = r.size.x
	var y0: float = r.position.y
	var top: float = y0 + minf(r.size.y * 0.72, w * 1.9)
	slab(oval(mx, top - w * 0.16, w * 0.24, w * 0.24, 10), 0.339, 0.0, "oro_c")
	slab(PackedVector2Array([Vector2(mx - w * 0.38, y0), Vector2(mx + w * 0.38, y0), Vector2(mx + w * 0.2, top - w * 0.3), Vector2(mx - w * 0.2, top - w * 0.3)]), 0.35, 0.0, tone[1])
	slab(oval(mx, top - w * 0.16, w * 0.14, w * 0.15, 10), 0.361, 0.0, SKIN)
	paintings += 1
	box(r.position.x - 0.07, r.position.y - 0.07, 0.25, r.size.x + 0.14, 0.07, 0.12, "oro_c")
	box(r.position.x - 0.07, r.end.y, 0.25, r.size.x + 0.14, 0.07, 0.12, "oro_c")
	box(r.position.x - 0.07, r.position.y, 0.25, 0.07, r.size.y, 0.12, "oro_c")
	box(r.end.x, r.position.y, 0.25, 0.07, r.size.y, 0.12, "oro_c")

## a little column of a retable, on its strip
func _columnilla(x: float, y: float, h: float) -> void:
	box(x - 0.11, y, 0.25, 0.22, h, 0.08, "oro")
	drum(Vector3(x, y, 0.44), 0.1, 0.085, 0.12, "oro_c", 8)
	drum(Vector3(x, y + 0.12, 0.44), 0.07, 0.06, h - 0.26, "oro_c", 8)
	drum(Vector3(x, y + h - 0.14, 0.44), 0.065, 0.105, 0.14, "oro_c", 8)

## A retable, in the frame of the wall it stands against (x along it from 0 to `wd`, +z out): a predella from `y0`,
## then each of `bodies` ([from, how tall]) in streets of `widths` between little columns under an entablature, and an
## attic over the middle.
func _retablo(wd: float, y0: float, widths: Array, bodies: Array, attic_h: float, shrine: bool, imgs: Array = []) -> void:
	_img = imgs.duplicate()
	var sum := 0.0
	for v: float in widths:
		sum += v
	var gap: float = (wd - 0.3 - sum) / maxf(1.0, widths.size() - 1.0)
	var top: float = y0
	for b: Array in bodies:
		top = maxf(top, float(b[0]) + float(b[1]) + ENT)
	var first: float = bodies[0][0]
	box(0.0, y0 + 0.02, 0.0, wd, top - y0 - 0.04, 0.3, "oro_o")
	box(-0.08, y0, 0.25, wd + 0.16, first - y0 - 0.12, 0.13, "oro")
	box(-0.14, first - 0.12, 0.25, wd + 0.28, 0.12, 0.2, "oro_c")
	var px := 0.15
	for si in range(widths.size()):
		var pw: float = widths[si]
		box(px + 0.1, y0 + 0.2, 0.2, pw - 0.2, first - y0 - 0.5, 0.2, "oro_o")
		px += pw + gap
	var mid_i: int = widths.size() / 2
	for bi in range(bodies.size()):
		var by: float = bodies[bi][0]
		var bh: float = bodies[bi][1]
		var x := 0.15
		for si in range(widths.size()):
			var w: float = widths[si]
			var outer: bool = si == 0 or si == widths.size() - 1
			if outer and widths.size() >= 5:
				_cuadro(Rect2(x + 0.14, by + 0.4, w - 0.28, bh - 0.8))
			else:
				var r: float = (w - 0.3) / 2.0
				_nicho(x + w / 2.0, by + 0.3, r, bh - 0.62 - r, shrine and si == mid_i and bi == 0)
			if si < widths.size() - 1:
				_columnilla(x + w + gap / 2.0, by, bh)
			x += w + gap
		_columnilla(0.04, by, bh)
		_columnilla(wd - 0.04, by, bh)
		box(-0.06, by + bh, 0.25, wd + 0.12, ENT - 0.1, 0.17, "oro")
		box(-0.14, by + bh + ENT - 0.1, 0.25, wd + 0.28, 0.1, 0.24, "oro_c")
	if attic_h > 0.0:
		var aw: float = float(widths[mid_i]) + 1.2
		var ax: float = wd / 2.0 - aw / 2.0
		box(ax, top + 0.02, 0.0, aw, attic_h - 0.04, 0.3, "oro_o")
		var ar: float = (float(widths[mid_i]) - 0.3) / 2.0
		_nicho(wd / 2.0, top + 0.3, ar, attic_h - 0.6 - ar, false)
		_columnilla(ax + 0.12, top, attic_h)
		_columnilla(ax + aw - 0.12, top, attic_h)
		slab(PackedVector2Array([Vector2(ax - 1.0, top), Vector2(ax, top), Vector2(ax, top + attic_h * 0.72)]), 0.28, 0.28, "oro")
		slab(PackedVector2Array([Vector2(ax + aw, top), Vector2(ax + aw + 1.0, top), Vector2(ax + aw, top + attic_h * 0.72)]), 0.28, 0.28, "oro")
		box(ax - 0.08, top + attic_h, 0.25, aw + 0.16, 0.12, 0.2, "oro_c")
		slab(PackedVector2Array([Vector2(ax - 0.1, top + attic_h + 0.12), Vector2(ax + aw + 0.1, top + attic_h + 0.12), Vector2(wd / 2.0, top + attic_h + 0.7)]), 0.36, 0.36, "oro")
		ball(Vector3(wd / 2.0, top + attic_h + 0.8, 0.2), 0.13, "oro_c", 1.0, 8, 5)
		for ex: float in [0.12, wd - 0.12]:
			drum(Vector3(ex, top - 0.03, 0.2), 0.1, 0.03, 0.43, "oro_c", 8)
			ball(Vector3(ex, top + 0.46, 0.2), 0.08, "oro_c", 1.0, 8, 5)
	retables += 1

func _retablos() -> void:
	var zb: float = NAVE + 0.6 + RET_Z + 0.3
	face(Vector2(3.5, zb), Vector2(-3.5, zb))            # the great one, across the apse
	# its images, niche by niche from the left of whoever looks at it: two saints by the tabernacle; El Salvador between
	# two more; the Calvary on top
	_retablo(7.0, PLAT, [1.1, 0.95, 1.6, 0.95, 1.1], [[2.0, 2.9], [5.24, 2.7]], 1.9, true, [
		["llaves", 0x2c4a7a, 0xc79a3a, 0x9a9a98], ["libro", 0x5a3d2a, 0x1f1c1a, 0xf0ece0],
		["libro", 0x2f5a46, 0x8c2f2a, 0x5a3a22], ["salvador", 0xf0ece0, 0xa3221f, 0x5a3a22], ["palma", 0x6a3a6e, 0xd9c8a0, 0xf0ece0],
		["calvario"]])
	home()
	solid(Vector3(0, 3.0, zb - 0.2), Vector3(7.0, 6.0, 0.6))
	for sx: float in [-1.0, 1.0]:                        # one at the head of each side nave, over its own altar
		var cx: float = sx * (HW + COLS_X) / 2.0
		face(Vector2(cx + 1.8, NAVE), Vector2(cx - 1.8, NAVE))
		box(0.15, 0.0, -0.05, 3.3, 0.95, 0.95, STONE_S)
		box(0.05, 0.95, -0.05, 3.5, 0.04, 1.05, CLOTH)
		box(0.05, 0.66, 1.0, 3.5, 0.29, 0.012, CLOTH)
		if sx > 0.0:                                     # the Virgin's, on the north: she and the Child, Saint Joseph, a holy woman with her book
			_retablo(3.6, 0.99, [0.75, 1.3, 0.75], [[2.1, 2.6]], 1.3, false, [
				["baston", 0x6a4a2e, 0x3d5a3a, 0x6b6b68], ["virgen", 0xf0ece0, 0x2c5a9a, 0xf0ece0], ["libro", 0x7a2e3a, 0x2f2a44, 0xf0ece0], ["cruz"]])
		else:                                            # a bishop's, on the south: he in his mitre, a friar with the Child, a pilgrim
			_retablo(3.6, 0.99, [0.75, 1.3, 0.75], [[2.1, 2.6]], 1.3, false, [
				["nino", 0x5a3d2a, 0x5a3d2a, 0x3a2a1c], ["obispo", 0xf0ece0, 0xa3221f, 0x9a9a98], ["baston", 0x4a4238, 0x6a4a2e, 0x3a2a1c], ["cruz"]])
		home()
		solid(Vector3(cx, 1.5, NAVE - 0.5), Vector3(3.6, 3.0, 1.0))

## The draught lobbies of dark panelled wood: one inside the west door, one inside each side door.
func _lobbies() -> void:
	var wl: Array = WEST_LOBBY
	box(-wl[0], 0.0, -0.08, 2.0 * wl[0], wl[2], wl[1] + 0.08, "cancel")
	box(-wl[0] - 0.1, wl[2], -0.05, 2.0 * wl[0] + 0.2, 0.14, wl[1] + 0.15, WOOD_D)
	box(-0.02, 0.0, wl[1], 0.04, 2.5, 0.014, WOOD_D)
	box(-1.0, 2.5, wl[1], 2.0, 0.07, 0.018, WOOD_D)
	for sx: float in [-1.0, 1.0]:
		box(sx * 1.0 - 0.035, 0.0, wl[1], 0.07, 2.5, 0.018, WOOD_D)
		drum(Vector3(sx * 0.12, 1.1, wl[1] + 0.014), 0.03, 0.03, 0.01, BRASS, 6)
	solid(Vector3(0, 2.2, wl[1] / 2.0), Vector3(2.0 * wl[0], 4.4, wl[1]))
	lobbies += 1
	var sl: Array = SIDE_LOBBY
	var zm: float = (LOBBY.x + LOBBY.y) / 2.0
	for sx: float in [-1.0, 1.0]:
		var x0: float = HW - sl[0] if sx > 0.0 else -HW - 0.08
		box(x0, 0.0, LOBBY.x, sl[0] + 0.08, sl[1], LOBBY.y - LOBBY.x, "cancel")
		box(x0 - 0.1, sl[1], LOBBY.x - 0.1, sl[0] + 0.25, 0.14, LOBBY.y - LOBBY.x + 0.2, WOOD_D)
		var fx: float = sx * (HW - sl[0])                # its face to the nave
		var skin: float = fx - 0.014 if sx > 0.0 else fx
		box(skin, 0.0, zm - 0.02, 0.014, 2.5, 0.04, WOOD_D)
		box(skin - (0.004 if sx > 0.0 else 0.0), 2.5, zm - 1.0, 0.018, 0.07, 2.0, WOOD_D)
		if sx < 0.0:                                     # two notices of cream cloth hung on the south one
			for bz: float in [zm - 1.9, zm + 1.2]:
				box(skin + 0.014, 1.7, bz, 0.012, 2.3, 0.7, 0xd9c8a0)
				box(skin + 0.014, 4.0, bz - 0.05, 0.03, 0.04, 0.8, WOOD_D)
		solid(Vector3(sx * (HW - sl[0] / 2.0), 2.3, zm), Vector3(sl[0], 4.6, LOBBY.y - LOBBY.x))
		lobbies += 1

## the confessional of light wood against the north wall, near the foot: six arched panels with a cross in each, the
## words over them
func _confessional() -> void:
	face(Vector2(HW, 0.0), Vector2(HW, NAVE))
	var x0 := 4.4
	# its first box stands open (the user, 14 Dec 2026: «pon uno de los confesionarios con la puerta abierta»): its
	# sides, back, floor and ceiling, the bench inside, the leaf swung out
	box(x0 + 0.75, 0.0, -0.08, 3.75, 2.05, 0.93, 0xb9824a)
	box(x0, 0.0, -0.08, 0.05, 2.05, 0.93, 0xb9824a)
	box(x0 + 0.05, 0.0, -0.08, 0.7, 2.05, 0.1, 0x6e4a26)
	box(x0 + 0.05, 0.0, 0.02, 0.7, 0.12, 0.83, 0x94602f)
	box(x0 + 0.05, 1.75, 0.02, 0.7, 0.3, 0.83, 0xb9824a)
	box(x0 + 0.05, 0.12, 0.02, 0.7, 0.38, 0.5, 0x7a5028)
	bar(Vector3(x0 + 0.03, 0.935, 0.87), Vector3(x0 - 0.4, 0.935, 1.36), 0.035, 1.63, 0x94602f)
	bar(Vector3(x0 - 0.19, 1.45, 1.135), Vector3(x0 - 0.19, 0.75, 1.135), 0.045, 0.05, 0x2a1a10, 0.0)
	box(x0 - 0.04, 2.05, -0.05, 4.58, 0.26, 0.94, 0xa87440)
	_text("DIOS POR SU HIJO NOS RECONCILIÓ CON ÉL", Vector3(x0 + 2.25, 2.18, 0.9), 40, 0x3a2414, 0.004)
	for k in range(1, 6):
		var cx: float = x0 + 0.375 + k * 0.75
		arched(cx, 0.25, 1.45, 0.27, 0.87, 0x94602f, 8)
		box(cx - 0.03, 0.7, 0.85, 0.06, 0.75, 0.035, 0x2a1a10)
		box(cx - 0.16, 1.15, 0.85, 0.32, 0.06, 0.043, 0x2a1a10)
	box(x0, 0.0, 0.85, 4.5, 0.12, 0.3, 0x94602f)
	home()
	solid(Vector3(HW - 0.55, 1.1, 6.65), Vector3(1.2, 2.3, 4.5))
	_saffron(Vector3(HW - 0.42, 0.5, x0 + 0.4))

## The saffron flower hidden in the open confessional, on its bench (the user, 14 Dec 2026: «Cuando se entre libremente
## pon uno de los confesionarios con la puerta abierta y ponlo dentro»). The game's to take away; it counts once a game,
## as the other hidden ones. `at`: in the set's own frame.
func _saffron(at: Vector3) -> void:
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = at
	add_child(flower)
	saffron_spot = town_at(at.x, at.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "iglesia_dentro", "hidden": true})      # (hidden: Sistemas keeps count of these)

## the font in its corner at the foot, behind a screen of iron bars with a round crest; a plain wooden cross by it
func _font() -> void:
	var fx := -10.2
	var fz := 2.2
	drum(Vector3(fx, 0.0, fz), 0.34, 0.26, 0.12, STONE_S, 10)
	drum(Vector3(fx, 0.12, fz), 0.2, 0.2, 0.5, STONE_S, 10)
	drum(Vector3(fx, 0.62, fz), 0.24, 0.62, 0.32, STONE_S, 12)
	drum(Vector3(fx, 0.94, fz), 0.66, 0.66, 0.06, STONE_S, 12)
	drum(Vector3(fx, 0.99, fz), 0.56, 0.56, 0.022, 0x3d4a52, 12)
	var sx0 := -8.3
	var sz0 := 4.1
	var n1: int = int((sz0 - 0.1) / 0.13)
	for k in range(n1):
		box(sx0 - 0.01, 0.0, 0.1 + (k + 0.5) * (sz0 - 0.1) / n1 - 0.01, 0.02, 2.2, 0.02, IRON_D)
	var n2: int = int((HW + sx0 - 0.1) / 0.13)
	for k in range(n2):
		box(-HW + 0.1 + (k + 0.5) * (HW + sx0 - 0.1) / n2 - 0.01, 0.0, sz0 - 0.01, 0.02, 2.2, 0.02, IRON_D)
	for y: float in [0.12, 2.2]:
		box(sx0 - 0.03, y, 0.0, 0.06, 0.07, sz0 + 0.03, IRON_D)
		box(-HW, y, sz0 - 0.03, HW + sx0 - 0.03, 0.07, 0.06, IRON_D)
	cbox(Vector3(sx0, 2.62, sz0 / 2.0), Vector3(0.04, 0.56, 0.56), IRON_D)
	cbox(Vector3(sx0, 2.62, sz0 / 2.0), Vector3(0.06, 0.4, 0.07), 0x8c8676)
	cbox(Vector3(sx0, 2.62, sz0 / 2.0), Vector3(0.08, 0.07, 0.4), 0x8c8676)
	box(-11.3, 0.0, 2.9, 0.1, 2.7, 0.1, 0x5a3a22)
	box(-11.31, 2.0, 2.5, 0.12, 0.1, 0.9, 0x5a3a22)
	solid(Vector3(sx0, 1.2, sz0 / 2.0), Vector3(0.12, 2.4, sz0))
	solid(Vector3((-HW + sx0) / 2.0, 1.2, sz0), Vector3(HW + sx0, 2.4, 0.12))
	font_at = town_at(fx, fz)

## the Stations of the Cross along the side walls: fourteen little plaques of dark wood, a cross on each
func _stations() -> void:
	for wall in range(2):
		if wall == 0:
			face(Vector2(-HW, NAVE), Vector2(-HW, 0.0))
		else:
			face(Vector2(HW, 0.0), Vector2(HW, NAVE))
		for z: float in [3.2, 6.6, 20.6, 23.4, 26.2, 30.6, 33.6]:
			var x: float = NAVE - z if wall == 0 else z
			box(x - 0.16, 2.7, -0.05, 0.32, 0.42, 0.09, 0x3a2a1c)
			box(x - 0.11, 2.76, -0.03, 0.22, 0.3, 0.08, 0x6b5238)
			box(x - 0.015, 3.12, -0.05, 0.03, 0.17, 0.08, 0x3a2a1c)
			box(x - 0.06, 3.21, -0.03, 0.12, 0.03, 0.05, 0x3a2a1c)
			stations += 1
	home()
