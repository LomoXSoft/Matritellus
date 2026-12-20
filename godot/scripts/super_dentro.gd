extends "res://scripts/obra.gd"
## The inside of a big supermarket: the Mercamona (mercamona.gd) and the MasAhorro (masahorro.gd), each with its own
## colour and its name. The user, 10 December 2026, on buying from the clerks (mostrador.gd): "Podríamos aprovechar y
## hacer sus interiores, con dependientas sin nombre de momento y sus huecos de objeto de misión" -- and, asked which
## first: "Primero interiores". A set built far out in the fields, like the Noche's (noche_dentro.gd, whose generic
## little supermarket this one grows from), walked into by the green arrow before the shop's doors (entradas.gd).
##
## A generic big supermarket, no photo of either inside: the automatic doors in a wall of glass; on the right as you come
## in (looking in, +x is on your left) three tills in a row, the first one manned (`keeper_spot`, the cashier with no name: mostrador.gd), and at its end a
## little stand of the shop's colour, the slot where a mission's thing waits (`slot`); on the left the fruit; five
## runs of shelving going in, an end of offers at the door's end of each; cold cabinets down the left wall, drinks down
## the right; the dairy across the back under the shop's name. Goods are plain packets with no brand.
##
## What a place you go into has to give (game.gd _use_door): `door_out` and `out_spawn`, `out_h` on the street;
## `in_door` and `in_spawn` in the set; `open` (the shop's own script keeps it). The room: 16 m wide, 24 deep; +z goes
## deeper in, the street door at z = 0, y = 0 its floor.

const HALF := 8.0                               # half its width
const D := 24.0                                 # how deep it is
const TALL := 3.6
const TINTS: Array = [0xd8243a, 0xf2c230, 0x2c7a3a, 0x2a5fb0, 0xf4f2ec, 0xe2702a, 0x8a3a8a, 0x6a4a2a, 0x2a8ab0, 0xb2ce34, 0x1f3a6a, 0xe85aa8]
const TILLS := [-3.2, -5.2, -7.2]               # the tills' left sides (x); the first is the one manned

var INSIDE := Vector2.ZERO      # where the set is (given by its shop)
var BRAND := 0x1f9a55           # the shop's colour
var door_out: Vector2           # its door on the street
var out_spawn: Vector2          # where you stand when you come out
var out_h := 0.0
var in_door: Vector2            # the same door seen from inside
var in_spawn: Vector2
var open := false               # the shop's hours (its own script)
var counter_front: Vector2      # where a customer stands at the manned till
var keeper_spot: Vector2        # where the cashier stands
var slot: Vector2               # where a mission's thing waits (mostrador.gd)
var _name := ""
var _rng := RandomNumberGenerator.new()

## --super-cerca: only the packets and bottles on the shelves are deferred.
## No collision, deck, counter, light, mission slot or cashier is deferred.
const STOCK_NEAR := 65.0
const STOCK_BUDGET_US := 1500
var _defer_goods := OS.get_cmdline_user_args().has("--super-cerca") or preload("res://scripts/precarga_pc.gd").enabled
var _shelves := []
var _next_shelf := 0
var _packets := []
var _bottles := []
var _stock_us := 0
var _stock_peak_us := 0
var _stock_frames := 0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"pared":
			m = _lit(Color(0.95, 0.95, 0.93), 0.3)
		"techo":
			m = _lit(Color(0.97, 0.97, 0.96), 0.34)
		"suelo":            # big pale tiles
			var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
			img.set_pixel(0, 0, Parts.col(0xe4e1da)); img.set_pixel(1, 1, Parts.col(0xe4e1da))
			img.set_pixel(1, 0, Parts.col(0xd6d2c9)); img.set_pixel(0, 1, Parts.col(0xd6d2c9))
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE / 1.5
			m.roughness = 0.8
		"calle":            # the street through the glass: all light
			m = _lit(Color(0.86, 0.93, 1.0), 1.5)
		"luz":
			m = _lit(Color(1.0, 0.98, 0.92), 2.2)
		"frio":
			m = _lit(Color(0.9, 0.96, 1.0), 0.9)
		"vidrio":
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.8, 0.9, 0.95, 0.22)
			m.roughness = 0.1
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_:
			return super(key)
	_mats[key] = m
	return m

func _lit(c: Color, how: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how
	return m

## its name and colour, where the set stands; then its door on the street, where you come out to and which way you face
func build(world, shown: String, brand: int, inside: Vector2, at: Vector2, out: Vector2, heading: float, seed_n := 1210) -> void:
	W = world
	_name = shown
	BRAND = brand
	INSIDE = inside
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9                                  # its floor a deck at one height, whatever the field under it does
	for dx in range(-int(HALF) - 2, int(HALF) + 3, 2):
		for dz in range(-2, int(D) + 3, 2):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var ring := PackedVector2Array([INSIDE + Vector2(-HALF - 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, D + 0.6), INSIDE + Vector2(-HALF - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, D / 2.0), "poly": ring, "r2": (HALF + 2.0) * (HALF + 2.0) + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(2.0, 0.45)
	in_spawn = INSIDE + Vector2(2.0, 2.2)
	var x0: float = TILLS[0]
	keeper_spot = INSIDE + Vector2(x0 - 0.5, 2.6)
	counter_front = INSIDE + Vector2(x0 + 1.35, 2.6)
	slot = INSIDE + Vector2(x0 + 1.35, 4.7)
	_defer_goods = _defer_goods and not no_write and not OS.get_cmdline_user_args().has("--preparar")
	_rng.seed = seed_n
	_shell()
	_tills()
	_fruit()
	_runs()
	_cold()
	_drinks()
	_back()
	_lamps()
	home()
	_commit()
	_indoors(self)
	set_process(not _shelves.is_empty())

func _process(_dt: float) -> void:
	var game = W.get_parent()
	if game == null:
		return
	var center := INSIDE + Vector2(0, D * 0.5)
	var nearest := INF
	var inside: bool = game.get("inside_of") == self
	var player = game.get("player")
	if player != null:
		var p: Vector2 = player.p
		inside = inside or center.distance_squared_to(p) < 900.0
		nearest = door_out.distance_squared_to(p)
	var others = game.get("others")
	if others is Array:
		for p: Vector2 in others:                  # the other local players
			inside = inside or center.distance_squared_to(p) < 900.0
			nearest = minf(nearest, door_out.distance_squared_to(p))
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		inside = inside or _camera_in(cam, center)
	var cameras = game.get("other_cams")
	if cameras is Array:
		for c in cameras:
			if is_instance_valid(c) and c.is_inside_tree() and _camera_in(c, center):
				inside = true
				break
	if inside:
		_fill_shelves(0)
	elif _next_shelf > 0 or (open and game.get("phase") in ["play", "free"] and nearest < STOCK_NEAR * STOCK_NEAR):
		_fill_shelves(STOCK_BUDGET_US)

func _camera_in(cam: Camera3D, center: Vector2) -> bool:
	var pos := cam.global_position
	return center.distance_squared_to(Vector2(pos.x, pos.z)) < 900.0

func _fill_shelves(budget_us: int) -> void:
	if _shelves.is_empty():
		return
	var start := Time.get_ticks_usec()
	while _next_shelf < _shelves.size():
		var r: Array = _shelves[_next_shelf]
		_fill_row(r[0], r[1], r[2], r[3], r[4])
		_next_shelf += 1
		if budget_us > 0 and Time.get_ticks_usec() - start >= budget_us:
			break
	var count := (_packets.size() + _bottles.size()) / 16
	if _next_shelf == _shelves.size():
		_publish_goods()
	var us := Time.get_ticks_usec() - start
	_stock_us += us
	_stock_peak_us = maxi(_stock_peak_us, us)
	_stock_frames += 1
	if _shelves.is_empty() and OS.get_cmdline_user_args().has("--timing"):
		print("super stock: %s %d units, %d slices, %d us total, %d us peak, %d us at door" % [
			_name, count, _stock_frames, _stock_us, _stock_peak_us, us if budget_us == 0 else 0])

## Two meshes for the whole shop, with the original box and eight-sided
## tapered bottle geometry. The instance contains its scale, position and tint.
func _stock(out: Array, foot: Vector3, size: Vector3, hex: int) -> void:
	var c := Parts.col(hex)
	out.append_array([size.x, 0.0, 0.0, foot.x, 0.0, size.y, 0.0, foot.y, 0.0, 0.0, size.z, foot.z, c.r, c.g, c.b, 1.0])
	pieces += 1

func _publish_goods() -> void:
	var mat := Parts.mat(0xffffff).duplicate() as StandardMaterial3D
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	var before := pieces
	for bottle in [false, true]:
		var buf: Array = _bottles if bottle else _packets
		if buf.is_empty():
			continue
		if bottle:
			drum(Vector3.ZERO, 0.45, 0.3, 1.0, 0xffffff, 8)
		else:
			box(0, 0, 0, 1, 1, 1, 0xffffff)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _tools[0xffffff].commit()
		_tools.clear()
		mm.instance_count = buf.size() / 16
		mm.buffer = PackedFloat32Array(buf)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.layers = 1 << 10
		mi.material_override = mat
		if Parts.mid_on and not OS.get_cmdline_user_args().has("--todo"):
			Parts._range(mi, Parts.MID_FAR)
		add_child(mi)
		buf.clear()
	pieces = before
	_shelves.clear()
	set_process(false)

## the room for the camera inside (entradas.gd): the whole hall, its door wall the front (the doors are off its middle)
func room_at(_pp: Vector2) -> Dictionary:
	_fill_shelves(0)                             # a door, a save or a sudden camera cut
	return {"o": INSIDE, "fwd": Vector2(0.0, 1.0), "side": Vector2(-1.0, 0.0), "half": HALF, "deep": D, "tall": TALL}

## indoors: the sun does not reach any of this (its cull mask in game.gd leaves this layer out)
func _indoors(n: Node) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

func _tint() -> int:
	return TINTS[_rng.randi() % TINTS.size()]

## words on a wall: `turn` 0 faces +z (read from deeper in), PI faces the door
func _words(s: String, at: Vector3, turn: float, px: int, hex: int, pixel := 0.004) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = px
	l.pixel_size = pixel
	l.modulate = Parts.col(hex)
	l.outline_size = 0
	l.double_sided = false
	l.position = at
	l.rotation.y = turn
	add_child(l)
	return l

## a shelf's worth of goods: packets side by side from `from`, `run` metres along `along`, standing `deep` across
func _goods(from: Vector3, along: Vector3, run: float, deep: float, clear: float) -> void:
	if _defer_goods:
		_shelves.append([from, along, run, deep, clear])
		return
	_fill_row(from, along, run, deep, clear)

func _fill_row(from: Vector3, along: Vector3, run: float, deep: float, clear: float) -> void:
	var across := Vector3(-along.z, 0, along.x)
	var s := 0.0
	var c := _tint()
	var kind := _rng.randi() % 3
	while s < run - 0.05:
		var w := _rng.randf_range(0.07, 0.16) if kind != 2 else 0.09
		if _rng.randf() < 0.18:
			c = _tint()
			kind = _rng.randi() % 3
		if _rng.randf() < 0.05:
			s += w
			continue
		var h := clear * (_rng.randf_range(0.5, 0.85) if kind == 0 else (_rng.randf_range(0.3, 0.5) if kind == 1 else 0.75))
		var a := from + along * s
		var b := a + along * minf(w, run - s) + across * deep
		if _defer_goods and kind == 2:
			_stock(_bottles, a + along * w / 2.0 + across * deep / 2.0, Vector3(w, h, w), c)
		elif _defer_goods:
			_stock(_packets, Vector3(minf(a.x, b.x), from.y, minf(a.z, b.z)), Vector3(absf(b.x - a.x) - 0.004, h, absf(b.z - a.z)), c)
		elif kind == 2:
			drum(a + along * w / 2.0 + across * deep / 2.0, w * 0.45, w * 0.3, h, c, 8)
		else:
			box(minf(a.x, b.x), from.y, minf(a.z, b.z), absf(b.x - a.x) - 0.004, h, absf(b.z - a.z), c)
		s += w + 0.006

# ---------------- the room ----------------
func _shell() -> void:
	quad(Vector3(-HALF, 0, 0), Vector3(HALF, 0, 0), Vector3(HALF, 0, D), Vector3(-HALF, 0, D), "suelo", Vector3.UP)
	quad(Vector3(-HALF, TALL, 0), Vector3(HALF, TALL, 0), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "techo", Vector3.DOWN)
	quad(Vector3(-HALF, 0, D), Vector3(HALF, 0, D), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "pared", Vector3(0, 0, -1))
	quad(Vector3(-HALF, 0, 0), Vector3(-HALF, 0, D), Vector3(-HALF, TALL, D), Vector3(-HALF, TALL, 0), "pared", Vector3(1, 0, 0))
	quad(Vector3(HALF, 0, 0), Vector3(HALF, 0, D), Vector3(HALF, TALL, D), Vector3(HALF, TALL, 0), "pared", Vector3(-1, 0, 0))
	# the front: glass all along, bright with the street, on a low dark sill; the automatic doors before in_door
	quad(Vector3(-HALF, 0.3, -0.1), Vector3(HALF, 0.3, -0.1), Vector3(HALF, 2.7, -0.1), Vector3(-HALF, 2.7, -0.1), "calle", Vector3(0, 0, 1))
	box(-HALF, 0.0, -0.08, 2.0 * HALF, 0.3, 0.1, 0x3b3e42)
	quad(Vector3(-HALF, 2.7, 0), Vector3(HALF, 2.7, 0), Vector3(HALF, TALL, 0), Vector3(-HALF, TALL, 0), "pared", Vector3(0, 0, 1))
	var x := -HALF
	while x < HALF + 0.01:                               # the mullions
		box(x - 0.04, 0.0, -0.06, 0.08, 2.7, 0.06, 0x3b3e42)
		x += 1.6
	box(-HALF, 2.65, -0.06, 2.0 * HALF, 0.08, 0.08, 0x3b3e42)
	box(1.0, 2.4, -0.05, 2.0, 0.12, 0.06, 0x1a1a1a)                                         # the doors' sensor box
	box(1.2, 0.0, 0.25, 1.6, 0.012, 1.2, 0x5a5c5e)                                          # the mat
	box(-HALF, 2.9, 0.02, 2.0 * HALF, 0.3, 0.02, BRAND)                                     # a band of the shop's colour round the walls
	box(-HALF + 0.02, 2.9, 0.0, 0.02, 0.3, D, BRAND)
	box(HALF - 0.04, 2.9, 0.0, 0.02, 0.3, D, BRAND)
	solid(Vector3(0, TALL / 2.0, -0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(0, TALL / 2.0, D + 0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	for sx in [-1.0, 1.0]:
		solid(Vector3(sx * (HALF + 0.2), TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(0, TALL + 0.1, D / 2.0), Vector3(2.0 * HALF + 0.8, 0.2, D + 0.8))

## three tills on the right as you come in: counters with their belts, a screen each, their numbers on posts; the cashier's chair at the
## first; at its end the slot, a little stand of the shop's colour
func _tills() -> void:
	for i in range(TILLS.size()):
		var x0: float = TILLS[i]
		box(x0, 0.0, 1.4, 0.9, 0.88, 2.6, 0x3d4045)
		box(x0 + 0.05, 0.88, 1.5, 0.8, 0.02, 1.8, 0x161616)
		box(x0 + 0.05, 0.89, 3.35, 0.8, 0.02, 0.6, 0xc9ccd0)
		box(x0 - 0.05, 0.88, 3.0, 0.08, 0.35, 0.4, 0x2a2a2c)
		box(x0 - 0.04, 0.95, 3.04, 0.01, 0.25, 0.32, BRAND)
		box(x0 + 0.1, 0.9, 3.4, 0.35, 0.12, 0.3, 0x2a2a2c)
		drum(Vector3(x0 + 0.45, 0.9, 1.6), 0.03, 0.03, 1.2, 0x9a9da0, 6)
		box(x0 + 0.3, 2.1, 1.58, 0.3, 0.3, 0.04, BRAND)
		_words(str(i + 1), Vector3(x0 + 0.45, 2.25, 1.555), PI, 64, 0xfdfcf8, 0.004)
		for k in range(6):
			box(x0 + 0.1 + k * 0.12, 0.6, 4.02, 0.1, 0.25, 0.02, 0xf2f0ea)
		solid(Vector3(x0 + 0.45, 0.45, 2.7), Vector3(0.9, 0.9, 2.6))
	_prop_chair(Vector3(TILLS[0] - 0.75, 0.0, 3.0))
	# the slot: a low stand of the shop's colour at the first till's end, a mission's thing turns over it
	var sl := slot - INSIDE
	box(sl.x - 0.35, 0.0, sl.y + 0.45, 0.7, 0.55, 0.4, BRAND)
	box(sl.x - 0.37, 0.55, sl.y + 0.43, 0.74, 0.03, 0.44, 0xf4f4f0)
	solid(Vector3(sl.x, 0.3, sl.y + 0.65), Vector3(0.7, 0.6, 0.4))
	for i in range(10):                                  # baskets stacked by the door, trolleys in a row
		box(3.6, i * 0.09, 0.7, 0.55, 0.12, 0.38, BRAND)
	for k in range(4):
		var z := 0.6 + k * 0.35
		box(5.0, 0.15, z, 0.6, 0.55, 0.9, 0x9a9da0)
		box(5.0, 0.95, z + 0.85, 0.6, 0.04, 0.04, BRAND)
	solid(Vector3(5.3, 0.5, 1.6), Vector3(0.8, 1.0, 2.2))

func _prop_chair(at: Vector3) -> void:
	drum(at, 0.25, 0.04, 0.05, 0x2a2a2c, 8)
	drum(at + Vector3(0, 0.05, 0), 0.03, 0.03, 0.45, 0x8a8d90, 6)
	box(at.x - 0.22, 0.5, at.z - 0.22, 0.44, 0.08, 0.44, 0x2a2a2c)
	box(at.x - 0.22, 0.5, at.z + 0.18, 0.44, 0.5, 0.06, 0x2a2a2c)

## the fruit and vegetables on the left: crates on stepped stands
func _fruit() -> void:
	var colours: Array = [0xe2702a, 0xd8243a, 0x9ac23a, 0xf2c230, 0x5a8a2a, 0x8a3a5a, 0xe8e0a0, 0x7a4a2a]
	for j in range(3):
		var x0: float = 2.4 + j * 1.8
		box(x0, 0.0, 3.6, 1.4, 0.55, 1.2, 0x6a4a2a)
		box(x0, 0.55, 4.2, 1.4, 0.3, 0.6, 0x6a4a2a)
		for k in range(4):
			var cx: float = x0 + 0.2 + (k % 2) * 0.62
			var cz: float = 3.7 + (k / 2) * 0.6
			var cy: float = 0.55 + (k / 2) * 0.3
			var c: int = colours[(j * 4 + k) % colours.size()]
			box(cx - 0.05, cy, cz, 0.55, 0.1, 0.5, 0xb98a52)
			for n in range(6):
				ball(Vector3(cx + 0.06 + (n % 3) * 0.17, cy + 0.15, cz + 0.12 + (n / 3) * 0.25), 0.08, c, 0.9, 6, 4)
		solid(Vector3(x0 + 0.7, 0.45, 4.2), Vector3(1.4, 0.9, 1.2))
	_words("FRUTA Y VERDURA", Vector3(5.0, 3.05, 0.03), 0.0, 64, BRAND, 0.005)

## five runs of shelving going in, goods on four shelves each side, an end of offers at the door's end of each
func _runs() -> void:
	for xr in [-6.0, -3.4, -0.8, 1.8, 4.4]:
		var x0: float = xr
		var z0 := 7.4
		var z1 := 18.8
		box(x0, 0.0, z0, 0.9, 1.75, z1 - z0, 0xd9dadb)
		for j in range(4):
			var y := 0.12 + j * 0.42
			for side in [0, 1]:
				var x: float = x0 - 0.02 if side == 0 else x0 + 0.9
				box(x, y - 0.03, z0, 0.02, 0.03, z1 - z0, 0xb9bcbf)
				var px: float = x - 0.015 if side == 0 else x + 0.02
				box(px, y - 0.035, z0, 0.015, 0.06, z1 - z0, 0xf4f4f0)
				_goods(Vector3(x + 0.34 if side == 1 else x, y, z0 + 0.05), Vector3(0, 0, 1), z1 - z0 - 0.1, 0.32, 0.38)
		box(x0 - 0.1, 0.0, z0 - 0.6, 1.1, 1.4, 0.6, 0xf4f4f0)
		box(x0 - 0.12, 1.4, z0 - 0.62, 1.14, 0.3, 0.64, BRAND)
		_words("OFERTA", Vector3(x0 + 0.45, 1.55, z0 - 0.63), PI, 64, 0xfdfcf8, 0.004)
		for j in range(3):
			_goods(Vector3(x0 - 0.05, 0.15 + j * 0.42, z0 - 0.62), Vector3(1, 0, 0), 1.0, 0.25, 0.36)
		solid(Vector3(x0 + 0.45, 0.9, (z0 - 0.6 + z1) / 2.0), Vector3(1.2, 1.8, z1 - z0 + 0.6))

## the cold cabinets down the left wall
func _cold() -> void:
	var z0 := 6.4
	var z1 := 22.6
	var x0 := -HALF
	box(x0, 0.0, z0, 0.8, 2.1, z1 - z0, 0xf4f4f0)
	box(x0 + 0.05, 0.25, z0 + 0.05, 0.7, 1.7, z1 - z0 - 0.1, "frio")
	for j in range(4):
		var y := 0.3 + j * 0.42
		box(x0 + 0.1, y - 0.02, z0 + 0.065, 0.6, 0.02, z1 - z0 - 0.13, 0xc9ccd0)
		_goods(Vector3(x0 + 0.45, y, z0 + 0.1), Vector3(0, 0, 1), z1 - z0 - 0.2, 0.3, 0.36)
	var z := z0
	while z < z1 - 0.1:
		quad(Vector3(x0 + 0.8, 0.25, z), Vector3(x0 + 0.8, 0.25, z + 0.9), Vector3(x0 + 0.8, 1.95, z + 0.9), Vector3(x0 + 0.8, 1.95, z), "vidrio", Vector3(1, 0, 0))
		box(x0 + 0.78, 0.25, z, 0.04, 1.7, 0.04, 0x8a8d90)
		box(x0 + 0.79, 1.0, z + 0.8, 0.04, 0.3, 0.03, 0x5a5c5e)
		z += 0.95
	_words("FRESCOS", Vector3(x0 + 0.02, 3.05, (z0 + z1) / 2.0), PI / 2.0, 90, BRAND, 0.004)
	solid(Vector3(x0 + 0.4, 1.05, (z0 + z1) / 2.0), Vector3(0.8, 2.1, z1 - z0))

## drinks down the right wall: bottles on shelving, packs of water at its foot
func _drinks() -> void:
	var z0 := 6.4
	var z1 := 22.6
	var x0 := HALF - 0.5
	box(HALF - 0.03, 0.0, z0, 0.03, 2.0, z1 - z0, 0xd9dadb)
	for j in range(5):
		var y := 0.1 + j * 0.4
		box(x0, y - 0.03, z0, 0.47, 0.03, z1 - z0, 0xb9bcbf)
		if j == 0:
			var z := z0 + 0.1
			while z < z1 - 0.5:
				box(x0 + 0.05, y, z, 0.38, 0.3, 0.45, 0xa8d0e8)
				box(x0 + 0.04, y + 0.12, z - 0.006, 0.4, 0.08, 0.462, 0x2a82d8)
				z += 0.5
		else:
			_goods(Vector3(x0 + 0.44, y, z0 + 0.05), Vector3(0, 0, 1), z1 - z0 - 0.1, 0.32, 0.36)
	_words("BEBIDAS", Vector3(HALF - 0.04, 3.05, (z0 + z1) / 2.0), -PI / 2.0, 90, BRAND, 0.004)
	solid(Vector3(HALF - 0.25, 1.0, (z0 + z1) / 2.0), Vector3(0.5, 2.0, z1 - z0))

## the back: the dairy in a long open cabinet; over it the shop's name in its colour
func _back() -> void:
	var z := D - 0.9
	box(-HALF + 1.0, 0.0, z, 2.0 * HALF - 2.0, 1.9, 0.9, 0xf4f4f0)
	box(-HALF + 1.05, 0.3, z + 0.02, 2.0 * HALF - 2.1, 1.4, 0.75, "frio")
	for j in range(3):
		var y := 0.35 + j * 0.44
		box(-HALF + 1.05, y - 0.02, z + 0.035, 2.0 * HALF - 2.1, 0.02, 0.68, 0xc9ccd0)
		_goods(Vector3(-HALF + 1.1, y, z + 0.2), Vector3(1, 0, 0), 2.0 * HALF - 2.2, 0.35, 0.38)
	box(-HALF + 1.0, 1.9, z, 2.0 * HALF - 2.0, 0.12, 0.9, BRAND)
	solid(Vector3(0, 0.95, z + 0.45), Vector3(2.0 * HALF - 2.0, 1.9, 0.9))
	box(-3.4, 2.2, D - 0.03, 6.8, 0.9, 0.02, 0xfdfcf8)
	_words(_name, Vector3(0.0, 2.65, D - 0.05), PI, 160, BRAND, 0.006)

## the strip lamps along the ceiling, and the light they give
func _lamps() -> void:
	for z in [2.0, 6.0, 10.0, 14.0, 18.0, 22.0]:
		for sx in [-5.0, -1.6, 1.6, 5.0]:
			cbox(Vector3(sx, TALL - 0.035, z), Vector3(0.18, 0.05, 1.6), "luz")
			cbox(Vector3(sx, TALL - 0.01, z), Vector3(0.26, 0.02, 1.7), 0xd9d6cc)
	for at in [Vector3(-4.0, 3.0, 3.0), Vector3(4.0, 3.0, 3.0), Vector3(-4.0, 3.0, 11.0), Vector3(4.0, 3.0, 11.0), Vector3(-4.0, 3.0, 19.0), Vector3(4.0, 3.0, 19.0)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(1.0, 0.98, 0.92)
		lamp.omni_range = 9.0
		lamp.light_energy = 0.55
		lamp.shadow_enabled = false
		add_child(lamp)
