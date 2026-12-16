extends "res://scripts/interior_cerca.gd"
## The inside of «Tatuajes Veneno», the tattoo and piercing shop in the cut corner of house 22 of the Calle del
## Teniente Infante (tinf_c22.gd builds its front). The user, 6 December 2026, through Sistemas: «hacer tatuajes
## veneno por dentro con un tatuador [...] que se llame Kiko el Tatus». A set built far out in the fields, like the
## other shops', walked into by the green arrow before its door (entradas.gd).
##
## There is no photo of the real shop's inside: the room is my own.
##   - a floor of dark grey tiles, white walls and a black back wall, a black ceiling with two lit panels;
##   - the front from inside: the glazed door in the middle, the shop window at your right with the backs of the
##     designs taped to it;
##   - at the back on your right, the tattooing bed: black padding on a steel foot, its back raised towards the back
##     wall, a little steel trolley at its side with the machine, the ink caps and a box of gloves, a stool, and a
##     lamp on an arm over it;
##   - on the back wall, the shop's name in green light over a green drop, and a tall mirror at its left end;
##   - on your left, the counter: black, with a glass case of earrings and studs (the piercings), the book of designs
##     and a till; behind it a shelf of ink bottles;
##   - framed sheets of designs on the side walls (roses, snakes, daggers, swallows, anchors, hearts: nobody in them),
##     a bench of black padding under the window for whoever waits, a plant in the corner.
## Nobody is modelled here: Kiko el Tatus is Sistemas's (kiko.gd), and so are the tattoos and the earrings.
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` on the street; `in_door`
## and `in_spawn` in the set; `open` (the shop's hours: tinf_c22.gd keeps it). For Sistemas: `kiko_spot` and `kiko_h`
## (beside the bed, looking at whoever comes in), `client_spot` and `client_h` (before him), `chair_spot` (where you
## sit on the bed: its x and z in the world, its y the seat's top) and `chair_h` (which way you face sitting: the door),
## `counter_front` and `counter_h` (before the counter, facing it), `sale_spot` (over the counter's glass case, in the
## world). The room: +z deeper in, the door at z = 0, in the middle of x = 0; looking in, +x is on your left.

const INSIDE := Vector2(2150.0, 1150.0)         # where the set is: 206 m from any street, 86 m from the map's nearest
                                                # tree, 430 m from the nearest other set (the one at (1800, 1400))
const X0 := -2.2                                # its right wall as you come in (the window's side)...
const X1 := 2.3                                 # ...and its left wall
const D := 6.4                                  # how deep it is
const TALL := 2.9
const HALF := 2.2                               # (for the camera inside, entradas.gd room(): half the room across)
const DOOR_HALF := 0.5
const DOOR_TOP := 2.3
const SHOP_WIN := Rect2(-2.0, 0.55, 1.15, 1.8)  # the shop window from inside: from x, from y, how wide, how high
const COUNTER := Rect2(1.15, 1.7, 1.15, 2.0)    # the counter along the left wall: from x, from z, how deep (x), how long (z)
const C_H := 1.0
const BED := Rect2(-1.75, 3.6, 0.72, 1.95)      # the bed: from x, from z, how wide (x), how long (z)
const BED_H := 0.72                             # its padding's top
const BACK_UP := 0.55                           # its back, raised at the far end: how much higher
const KIKO := Vector2(-0.05, 4.0)               # where Kiko stands, beside the bed (in the room)
const SIDE_WIN := Rect2(0.35, 0.85, 1.2, 1.55)  # the window on your left (the Cervantes's, its glass shelves): from z, from y, how long, how high
const BLACK := 0x1c1c1e
const STEEL := 0xb9bbbd
const STEEL_D := 0x7a7c80
const WOOD := 0x6a4a34
const CARD := 0xf2eee4
const GREEN := 0x2f9a44
const INKS := [0x1c1c1e, 0xb02a2a, 0x2f7a3a, 0x23407a, 0xd9a520, 0x7a3a8a, 0xe06a2a, 0xf2eee4]

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := false               # the shop's hours (tinf_c22.gd)
var kiko_spot: Vector2          # beside the bed...
var kiko_h := PI                # ...looking at whoever comes in
var client_spot: Vector2        # before him
var client_h := 0.0
var chair_spot: Vector3         # where you sit on the bed (y: the seat's top, in the world)
var chair_h := PI               # facing the door
var counter_front: Vector2      # before the counter...
var counter_h := PI / 2.0       # ...facing it (+x)
var furniture: Array = []       # what stands on the floor, as rects of the room (x, z): for the self-test
var sale_spot: Vector3          # over the counter's glass case, in the world
var saffron_spot: Vector2       # the hidden saffron, in the till's drawer (in the game's flowers, "id": "tatus")
var props := 0
var designs := 0                # how many sheets of designs hang on the walls (the self-test)
var sign_words: Array = []
var _n := 0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # dark grey tiles
			var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var c := Color(0.27, 0.27, 0.28)
					if x % 16 == 0 or y % 16 == 0:
						c = Color(0.17, 0.17, 0.18)
					img.set_pixel(x, y, c)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(1.0 / 0.6, 1.0, 1.0 / 0.6)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(0.5, 0.5, 0.52)
			m.emission_energy_multiplier = 0.18
		"pared":            # white
			m = _lit(Color(0.94, 0.94, 0.92), 0.3)
		"negra":            # the back wall and the ceiling
			m = _lit(Color(0.13, 0.13, 0.14), 0.25)
		"calle":            # the street's light at the door and the window
			m = _lit(Color(0.88, 0.94, 1.0), 1.4)
		"luz":              # the ceiling's lit panels
			m = _lit(Color(1.0, 0.99, 0.95), 1.8)
		"neon":             # the shop's name in green light
			m = _lit(Color(0.35, 1.0, 0.45), 2.2)
		"espejo":
			m = _lit(Color(0.72, 0.78, 0.8), 0.6)
			m.metallic = 0.9
			m.roughness = 0.05
		"cristal":          # the glass of the case
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.75, 0.88, 0.9, 0.22)
			m.roughness = 0.1
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_:
			var pm := Parts.mat(int(key)).duplicate() as StandardMaterial3D      # (plain colours, with a little light of their own: it is a set, lit by its lamps alone)
			pm.emission_enabled = true
			pm.emission = pm.albedo_color
			pm.emission_energy_multiplier = 0.25
			_mats[key] = pm
			return pm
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

## its door on the street, where you come out to and which way you face there
func build(world, at: Vector2, out: Vector2, heading: float) -> void:
	W = world
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9
	for dx in range(int(X0) - 2, int(X1) + 3):
		for dz in range(-2, int(D) + 3):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var edge := PackedVector2Array([INSIDE + Vector2(X0 - 0.6, -0.6), INSIDE + Vector2(X1 + 0.6, -0.6), INSIDE + Vector2(X1 + 0.6, D + 0.6), INSIDE + Vector2(X0 - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2((X0 + X1) / 2.0, D / 2.0), "poly": edge, "r2": 5.0 * 5.0 + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(0.0, 0.45)
	in_spawn = INSIDE + Vector2(0.0, 1.4)
	kiko_spot = INSIDE + KIKO
	client_spot = INSIDE + Vector2(KIKO.x, KIKO.y - 1.25)
	chair_spot = Vector3(INSIDE.x + BED.position.x + BED.size.x / 2.0, level + BED_H, INSIDE.y + BED.position.y + 0.75)
	counter_front = INSIDE + Vector2(COUNTER.position.x - 0.65, COUNTER.position.y + 0.6)
	sale_spot = Vector3(INSIDE.x + COUNTER.position.x + 0.3, level + C_H + 0.3, INSIDE.y + COUNTER.position.y + 0.6)
	_shell()
	_front()
	_counter()
	_bed()
	_back_wall()
	_designs_on_walls()
	_bench()
	_lamps()
	home()
	_commit()
	_indoors(self)

## the hidden saffron: small, standing in the till's open drawer. The game takes it within 1.26 m (game.gd).
func _saffron(at: Vector3) -> void:
	props += 1
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = at
	flower.scale = Vector3.ONE * 0.4
	add_child(flower)
	saffron_spot = INSIDE + Vector2(at.x, at.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "tatus", "hidden": true})      # (hidden: Sistemas keeps count of these)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

# ---------------- the room ----------------
func _shell() -> void:
	home()
	quad(Vector3(X0, 0, 0), Vector3(X1, 0, 0), Vector3(X1, 0, D), Vector3(X0, 0, D), "suelo", Vector3.UP)
	quad(Vector3(X0, TALL, 0), Vector3(X1, TALL, 0), Vector3(X1, TALL, D), Vector3(X0, TALL, D), "negra", Vector3.DOWN)
	quad(Vector3(X0, 0, 0), Vector3(X0, 0, D), Vector3(X0, TALL, D), Vector3(X0, TALL, 0), "pared", Vector3(1, 0, 0))
	quad(Vector3(X0, 0, D), Vector3(X1, 0, D), Vector3(X1, TALL, D), Vector3(X0, TALL, D), "negra", Vector3(0, 0, -1))
	# the left wall, with the Cervantes's window in it: the backs of its glass shelves, the street bright beyond
	face(Vector2(X1, 0.0), Vector2(X1, D))              # (x from the front, z into the room)
	var sw := SIDE_WIN
	masonry(0.0, D, 0.0, TALL, [sw], [], "pared", "pared")
	quad(Vector3(sw.position.x, sw.position.y, -0.3), Vector3(sw.end.x, sw.position.y, -0.3), Vector3(sw.end.x, sw.end.y, -0.3), Vector3(sw.position.x, sw.end.y, -0.3), "calle", Vector3(0, 0, 1))
	box(sw.position.x, sw.end.y - 0.45, -0.26, sw.size.x, 0.45, 0.01, CARD)                          # the white sheet over the top
	for k in range(3):                                                                                 # the glass shelves...
		var y := sw.position.y + 0.08 + k * 0.33
		box(sw.position.x + 0.04, y, -0.24, sw.size.x - 0.08, 0.012, 0.18, 0xd8e4e6)
		for j in range(9):                                                                             # ...and what stands on them
			var kx := sw.position.x + 0.1 + j * (sw.size.x - 0.2) / 8.0
			box(kx - 0.02, y + 0.012, -0.18, 0.04, 0.05 + 0.03 * ((j + k) % 3), 0.04, [0xd9a520, 0xc0c0c8, 0x1c1c1e][(j + k) % 3])
			props += 1
	box(sw.position.x - 0.04, sw.position.y - 0.05, 0.0, sw.size.x + 0.08, 0.05, 0.05, 0xd8d0c0)      # its sill inside
	home()
	box(X0 - 0.015, 0.0, 0.0, 0.035, 0.1, D, BLACK)            # a black skirting round the side walls (its back into the wall)
	box(X1 - 0.02, 0.0, 0.0, 0.035, 0.1, D, BLACK)
	pieces += 7
	var wide := X1 - X0
	var cx := (X0 + X1) / 2.0
	solid(Vector3(cx, TALL / 2.0, -0.2), Vector3(wide + 0.8, TALL, 0.4))
	solid(Vector3(cx, TALL / 2.0, D + 0.2), Vector3(wide + 0.8, TALL, 0.4))
	solid(Vector3(X1 + 0.2, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(X0 - 0.2, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(cx, TALL + 0.1, D / 2.0), Vector3(wide + 0.8, 0.2, D + 0.8))

## The front from inside: the glazed door in the middle, the street bright beyond; at your right the shop window, the
## backs of the designs taped to it
func _front() -> void:
	face(Vector2(X0, 0.0), Vector2(X1, 0.0))            # (x from the right wall, z into the room)
	var dx0 := -DOOR_HALF - X0
	var dx1 := DOOR_HALF - X0
	var wx0 := SHOP_WIN.position.x - X0
	var win := Rect2(wx0, SHOP_WIN.position.y, SHOP_WIN.size.x, SHOP_WIN.size.y)
	masonry(0.0, X1 - X0, 0.0, TALL, [Rect2(dx0, 0.0, dx1 - dx0, DOOR_TOP), win], [], "pared")
	quad(Vector3(dx0, 0, -0.3), Vector3(dx1, 0, -0.3), Vector3(dx1, DOOR_TOP, -0.3), Vector3(dx0, DOOR_TOP, -0.3), "calle", Vector3(0, 0, 1))
	for q in [[dx0, 0.0, 0.07, DOOR_TOP], [dx1 - 0.07, 0.0, 0.07, DOOR_TOP], [dx0 + 0.07, DOOR_TOP - 0.07, dx1 - dx0 - 0.14, 0.07], [dx0 + 0.07, 0.0, dx1 - dx0 - 0.14, 0.1]]:
		box(float(q[0]), float(q[1]), -0.1, float(q[2]), float(q[3]), 0.1, 0x3a2c22)
	box(dx1 - 0.14, 1.0, 0.0, 0.03, 0.22, 0.04, STEEL)                            # its handle
	box(dx0 - 0.1, 0.0, 0.25, dx1 - dx0 + 0.2, 0.014, 0.8, 0x2a2a2c)              # the mat
	quad(Vector3(win.position.x, win.position.y, -0.3), Vector3(win.end.x, win.position.y, -0.3), Vector3(win.end.x, win.end.y, -0.3), Vector3(win.position.x, win.end.y, -0.3), "calle", Vector3(0, 0, 1))
	for q in [[win.position.x, win.position.y, 0.06, win.size.y], [win.end.x - 0.06, win.position.y, 0.06, win.size.y],
			[win.position.x + 0.06, win.end.y - 0.06, win.size.x - 0.12, 0.06], [win.position.x + 0.06, win.position.y, win.size.x - 0.12, 0.06]]:
		box(float(q[0]), float(q[1]), -0.09, float(q[2]), float(q[3]), 0.09, 0x3a2c22)
	for row in range(2):                                 # the designs' backs, white
		for col in range(2):
			box(win.position.x + 0.1 + col * 0.5, win.position.y + 0.3 + row * 0.75, -0.25, 0.42, 0.55, 0.004, CARD)
	home()
	pieces += 4

## On your left: the black counter along the wall, its glass case of earrings and studs, the book of designs, the
## till; behind it, on the wall, a shelf of ink bottles
func _counter() -> void:
	home()
	var x0 := COUNTER.position.x
	var x1 := X1
	var z0 := COUNTER.position.y
	var z1 := COUNTER.end.y
	box(x0, 0.0, z0, x1 - 0.02 - x0, C_H - 0.04, z1 - z0, BLACK)
	box(x0 - 0.04, C_H - 0.04, z0 - 0.02, x1 - 0.02 - x0 + 0.04, 0.04, z1 - z0 + 0.04, 0x3a3a3c)
	box(x0 - 0.012, 0.12, z0 + 0.1, 0.012, C_H - 0.3, z1 - z0 - 0.2, 0x2a2a2c)   # a panel on its front
	# the glass case of earrings: a steel tray, rows of little studs and rings, the glass over it
	var gz := z0 + 0.25
	box(x0 + 0.05, C_H, gz, 0.5, 0.03, 0.7, STEEL_D)
	for r in range(4):
		for c in range(7):
			var at := Vector3(x0 + 0.1 + r * 0.11, C_H + 0.04, gz + 0.06 + c * 0.09)
			if (r + c) % 3 == 0:
				ball(at, 0.014, [0xd9a520, 0xc0c0c8, GREEN, 0xb02a2a][(r + c) % 4], 1.0, 6, 3)
			else:
				box(at.x - 0.012, C_H + 0.03, at.z - 0.012, 0.024, 0.02, 0.024, [0xc0c0c8, 0xd9a520][(r * 7 + c) % 2])
			props += 1
	box(x0 + 0.05, C_H + 0.03, gz, 0.5, 0.18, 0.01, "cristal")
	box(x0 + 0.05, C_H + 0.03, gz + 0.69, 0.5, 0.18, 0.01, "cristal")
	box(x0 + 0.05, C_H + 0.21, gz, 0.5, 0.01, 0.7, "cristal")
	box(x0 + 0.05, C_H + 0.03, gz, 0.01, 0.18, 0.7, "cristal")
	# the book of designs, open, and the till
	box(x0 + 0.08, C_H, z1 - 0.75, 0.36, 0.03, 0.5, 0x2a2a2c)
	box(x0 + 0.1, C_H + 0.03, z1 - 0.73, 0.32, 0.012, 0.22, CARD)
	box(x0 + 0.1, C_H + 0.03, z1 - 0.49, 0.32, 0.016, 0.22, CARD)
	box(x0 + 0.2, C_H + 0.046, z1 - 0.68, 0.12, 0.002, 0.12, 0xb02a2a)
	box(x0 + 0.2, C_H + 0.046, z1 - 0.44, 0.12, 0.002, 0.12, 0x2f7a3a)
	box(x0 + 0.55, C_H, z1 - 0.4, 0.3, 0.08, 0.3, BLACK)
	box(x0 + 0.58, C_H + 0.08, z1 - 0.38, 0.28, 0.2, 0.03, 0x111112)
	box(x0 + 0.6, C_H + 0.1, z1 - 0.39, 0.24, 0.16, 0.004, 0x4a7ab0)
	# the till's drawer, left a hand open on your side, and in it the hidden saffron (the user, 6/12: «Sí, donde propones»)
	box(x0 + 0.37, C_H + 0.004, z1 - 0.37, 0.18, 0.012, 0.24, 0x111112)
	for q in [[x0 + 0.37, z1 - 0.37, 0.18, 0.012], [x0 + 0.37, z1 - 0.142, 0.18, 0.012], [x0 + 0.37, z1 - 0.358, 0.012, 0.216]]:
		box(float(q[0]), C_H + 0.016, float(q[1]), float(q[2]), 0.05, float(q[3]), BLACK)
	box(x0 + 0.36, C_H + 0.004, z1 - 0.37, 0.01, 0.075, 0.24, 0x2a2a2c)      # (its front)
	_saffron(Vector3(x0 + 0.47, C_H + 0.016, z1 - 0.25))
	solid(Vector3((x0 + x1) / 2.0, 0.55, (z0 + z1) / 2.0), Vector3(x1 - x0 + 0.06, 1.1, z1 - z0 + 0.06))
	furniture.append(Rect2(x0 - 0.04, z0 - 0.02, x1 - x0 + 0.04, z1 - z0 + 0.04))
	# the shelf of inks on the wall behind
	face(Vector2(X1, z0), Vector2(X1, z1))              # (x along the wall, z out of it)
	box(0.05, 1.45, 0.0, z1 - z0 - 0.1, 0.03, 0.2, WOOD)
	var bx := 0.1
	while bx < z1 - z0 - 0.15:
		_n += 1
		box(bx, 1.48, 0.06, 0.05, 0.12, 0.05, INKS[_n % INKS.size()])
		box(bx + 0.012, 1.6, 0.072, 0.026, 0.03, 0.026, 0x111112)
		bx += 0.08
		props += 1
	box(0.05, 1.85, 0.0, z1 - z0 - 0.1, 0.03, 0.2, WOOD)
	bx = 0.1
	while bx < z1 - z0 - 0.15:
		_n += 1
		box(bx, 1.88, 0.06, 0.05, 0.12, 0.05, INKS[(_n * 3) % INKS.size()])
		bx += 0.08
	home()
	pieces += 10

## At the back on your right: the bed (black padding on a steel foot, its back raised to the back wall), the trolley
## with the machine, the ink caps and the gloves, the stool, the lamp on its arm
func _bed() -> void:
	home()
	var b := BED
	var x0 := b.position.x
	var x1 := b.end.x
	var z0 := b.position.y
	var z1 := b.end.y
	var zb := z1 - 0.62                                  # where its back starts to rise
	box(x0 + 0.2, 0.0, z0 + 0.35, x1 - x0 - 0.4, 0.04, z1 - z0 - 0.7, STEEL_D)              # its foot
	box((x0 + x1) / 2.0 - 0.06, 0.04, (z0 + z1) / 2.0 - 0.06, 0.12, BED_H - 0.16, 0.12, STEEL)
	box(x0 + 0.04, BED_H - 0.14, z0 + 0.04, x1 - x0 - 0.08, 0.04, zb - z0 - 0.04, STEEL_D)  # its frame
	box(x0, BED_H - 0.1, z0, x1 - x0, 0.1, zb - z0, BLACK)                                  # the padding
	# the back, raised: a slab tilted up towards the back wall
	var lo := Vector3(0.0, BED_H, zb)
	var hi := Vector3(0.0, BED_H + BACK_UP, z1)
	var t := Transform3D(Basis(Vector3.RIGHT, -atan2(BACK_UP, z1 - zb)), Vector3((x0 + x1) / 2.0, (lo.y + hi.y) / 2.0 - 0.05, (lo.z + hi.z) / 2.0))
	tbox(t.scaled_local(Vector3(x1 - x0, 0.1, Vector2(z1 - zb, BACK_UP).length())), BLACK)
	box(x0 + 0.05, BED_H - 0.04, z1 - 0.2, 0.04, BACK_UP - 0.25, 0.04, STEEL_D)            # (its hinge's struts, under the back)
	box(x1 - 0.09, BED_H - 0.04, z1 - 0.2, 0.04, BACK_UP - 0.25, 0.04, STEEL_D)
	furniture.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	box(x0 + 0.08, BED_H, z0 + 0.06, x1 - x0 - 0.16, 0.004, zb - z0 - 0.12, 0xe8e8ea)     # a paper sheet over it
	solid(Vector3((x0 + x1) / 2.0, BED_H / 2.0 - 0.1, (z0 + z1) / 2.0), Vector3(x1 - x0, BED_H - 0.2, z1 - z0))
	# the trolley at its side, towards the room: a steel cart of two shelves
	var cx := x1 + 0.25
	var cz := z0 + 1.3
	for q in [[cx, cz], [cx + 0.4, cz], [cx, cz + 0.4], [cx + 0.4, cz + 0.4]]:
		box(float(q[0]), 0.0, float(q[1]), 0.025, 0.85, 0.025, STEEL)
	box(cx, 0.3, cz, 0.425, 0.02, 0.425, STEEL)
	box(cx, 0.85, cz, 0.425, 0.02, 0.425, STEEL)
	box(cx + 0.05, 0.87, cz + 0.05, 0.14, 0.05, 0.08, 0x2a2a2c)                            # the machine
	box(cx + 0.09, 0.92, cz + 0.08, 0.03, 0.03, 0.16, 0x8a8c90)
	for i in range(6):                                                                     # the ink caps
		ball(Vector3(cx + 0.24 + (i % 3) * 0.05, 0.885, cz + 0.08 + int(i / 3) * 0.06), 0.014, INKS[i + 1], 1.0, 6, 3)
	box(cx + 0.2, 0.87, cz + 0.25, 0.2, 0.1, 0.12, 0x5a7ab0)                                # the box of gloves
	box(cx + 0.1, 0.32, cz + 0.1, 0.2, 0.15, 0.2, CARD)                                      # paper towels below
	solid(Vector3(cx + 0.21, 0.45, cz + 0.21), Vector3(0.45, 0.9, 0.45))
	furniture.append(Rect2(cx, cz, 0.425, 0.425))
	# the stool, black on steel, at the bed's side
	var sx := x1 + 0.3
	var sz := z0 + 0.55
	furniture.append(Rect2(sx - 0.2, sz - 0.2, 0.4, 0.4))
	box(sx - 0.03, 0.0, sz - 0.03, 0.06, 0.52, 0.06, STEEL)
	box(sx - 0.2, 0.0, sz - 0.02, 0.4, 0.03, 0.04, STEEL_D)
	box(sx - 0.02, 0.0, sz - 0.2, 0.04, 0.03, 0.4, STEEL_D)
	box(sx - 0.19, 0.52, sz - 0.19, 0.38, 0.08, 0.38, BLACK)
	# the lamp on its arm, from the right wall over the bed
	var ly := 2.05
	box(X0, ly - 0.1, (z0 + z1) / 2.0 - 0.06, 0.04, 0.2, 0.12, STEEL_D)
	bar(Vector3(X0 + 0.04, ly, (z0 + z1) / 2.0), Vector3(x0 + 0.3, ly + 0.15, (z0 + z1) / 2.0 - 0.3), 0.03, 0.03, STEEL_D)
	bar(Vector3(x0 + 0.3, ly + 0.15, (z0 + z1) / 2.0 - 0.3), Vector3(x0 + 0.5, ly - 0.25, (z0 + z1) / 2.0 - 0.45), 0.03, 0.03, STEEL_D)
	box(x0 + 0.38, ly - 0.33, (z0 + z1) / 2.0 - 0.57, 0.24, 0.06, 0.24, 0xd8d8da)
	box(x0 + 0.4, ly - 0.338, (z0 + z1) / 2.0 - 0.55, 0.2, 0.004, 0.2, "luz")
	pieces += 12
	props += 5

## The back wall: the shop's name in green light over a green drop, and a tall mirror at its left end
func _back_wall() -> void:
	face(Vector2(X1, D), Vector2(X0, D))                # (x from the left corner, z out of the wall)
	var w := X1 - X0
	var cx := w / 2.0 + 0.3
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Arial Black", "Impact", "DejaVu Sans", "sans-serif"])
	font.font_weight = 900
	var words := ["TATUAJES", "VENENO"]
	for i in range(words.size()):
		var l := _text(words[i], Vector3(cx, 2.42 - i * 0.3, 0.02), 96, 0x55ff6a, 0.0034)
		l.font = font
		l.double_sided = false
		l.shaded = false
		l.modulate = Color(0.45, 1.0, 0.55)
		sign_words.append(words[i])
	ball(Vector3(cx, 1.6, 0.06), 0.11, "neon", 1.4, 10, 6)                  # the drop
	box(cx - 0.04, 1.72, 0.012, 0.08, 0.1, 0.04, "neon")
	box(cx - 0.75, 1.42, 0.0, 1.5, 0.012, 0.03, "neon")                    # a line of light under it all
	# the mirror, tall, in a black frame
	box(0.25, 0.3, 0.0, 0.7, 1.75, 0.03, BLACK)
	box(0.29, 0.34, 0.03, 0.62, 1.67, 0.006, "espejo")
	home()
	pieces += 5
	props += 2

## Framed sheets of designs on the side walls: over the bench on your right, over the counter on your left
func _designs_on_walls() -> void:
	face(Vector2(X0, D), Vector2(X0, 0.0))              # the right wall: x from the back, z out of it
	for col in range(4):
		for row in range(2):
			_sheet(0.4 + col * 0.52 + (2.6 if col > 1 else 0.0), 1.35 + row * 0.62, col * 2 + row)
	home()
	face(Vector2(X1, 0.0), Vector2(X1, D))              # the left wall: x from the front, z out of it
	for col in range(4):
		for row in range(2):
			_sheet(3.85 + col * 0.6, 1.25 + row * 0.62, col * 2 + row + 3)
	home()

## one framed sheet of designs, its corner at (x, y) on the wall of the frame being built
func _sheet(x: float, y: float, k: int) -> void:
	var w := 0.44
	var h := 0.54
	box(x, y, 0.0, w, h, 0.02, BLACK)
	box(x + 0.03, y + 0.03, 0.02, w - 0.06, h - 0.06, 0.004, CARD)
	var cx := x + w / 2.0
	var cy := y + h / 2.0
	var z := 0.024
	var bits: Array = []
	match k % 6:
		0:      # a rose
			bits = [[-0.01, -0.17, 0.02, 0.15, 0x3c6a34], [-0.07, -0.02, 0.14, 0.12, 0xb02a2a], [-0.04, 0.02, 0.08, 0.06, 0x7a1a1a]]
		1:      # a snake
			for sg in range(5):
				bits.append([-0.12 + sg * 0.05, -0.06 + (0.05 if sg % 2 == 0 else -0.02), 0.06, 0.035, 0x2f7a3a])
			bits.append([0.12, -0.01, 0.05, 0.04, 0x1e4a24])
		2:      # a dagger
			bits = [[-0.012, -0.14, 0.024, 0.22, 0x9aa0a6], [-0.07, 0.08, 0.14, 0.024, 0x2a2a2c], [-0.016, 0.1, 0.032, 0.08, 0x5a3a24]]
		3:      # a swallow
			bits = [[-0.12, 0.0, 0.24, 0.045, 0x23407a], [-0.035, -0.07, 0.07, 0.12, 0x23407a], [-0.022, -0.035, 0.044, 0.035, 0xc23a2a]]
		4:      # an anchor
			bits = [[-0.012, -0.12, 0.024, 0.22, 0x1c1c1e], [-0.09, -0.12, 0.18, 0.026, 0x1c1c1e], [-0.055, 0.08, 0.11, 0.022, 0x1c1c1e]]
		_:      # a heart with a banner
			bits = [[-0.08, -0.04, 0.16, 0.12, 0xc02a3a], [-0.05, -0.09, 0.1, 0.06, 0xc02a3a], [-0.13, -0.01, 0.26, 0.04, 0xe8d8a0]]
	for i in range(bits.size()):
		var q: Array = bits[i]
		box(cx + float(q[0]), cy + float(q[1]), z + 0.004 + i * 0.0032, float(q[2]), float(q[3]), 0.002, int(q[4]))
	designs += 1

## A bench of black padding along the right wall, by the window, for whoever waits
func _bench() -> void:
	face(Vector2(X0, D), Vector2(X0, 0.0))              # (x from the back, z out of the wall)
	var a := D - 2.75
	var b := D - 0.6
	box(a, 0.0, 0.0, b - a, 0.4, 0.42, STEEL_D)
	box(a, 0.4, 0.0, b - a, 0.08, 0.44, BLACK)
	box(a, 0.7, 0.0, b - a, 0.4, 0.06, BLACK)
	home()
	solid(Vector3(X0 + 0.22, 0.25, D - (a + b) / 2.0), Vector3(0.44, 0.5, b - a))
	furniture.append(Rect2(X0, D - b, 0.44, b - a))
	furniture.append(Rect2(X0 + 0.05, 0.05, 0.5, 0.5))              # (the plant)
	# a plant in the corner by the window
	var px := X0 + 0.3
	var pz := 0.3
	drum(Vector3(px, 0.0, pz), 0.17, 0.2, 0.36, BLACK, 10)
	for i in range(7):
		var ang := TAU * i / 7.0
		bar(Vector3(px, 0.36, pz), Vector3(px + 0.25 * cos(ang), 0.95 + 0.12 * (i % 3), pz + 0.25 * sin(ang)), 0.05, 0.02, 0x3c7a3a)
	pieces += 3
	props += 2

## Two lit panels in the ceiling, and three lamps that cast no shadows: over the door, over the bed, over the counter
func _lamps() -> void:
	home()
	for z: float in [1.8, 4.5]:
		box(-0.6, TALL - 0.025, z - 0.15, 1.2, 0.02, 0.3, "luz")
		box(-0.63, TALL - 0.009, z - 0.18, 1.26, 0.008, 0.36, 0x3a3a3c)
	for at in [Vector3(0.0, 2.45, 1.4), Vector3(-1.3, 2.4, 4.5), Vector3(1.4, 2.4, 2.7)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(1.0, 0.97, 0.92)
		lamp.omni_range = 5.0
		lamp.light_energy = 0.45
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
	var glow := OmniLight3D.new()                         # (the name's green glow on the back wall)
	glow.position = Vector3(0.3 - 0.3, 2.0, D - 0.5)
	glow.light_color = Color(0.4, 1.0, 0.5)
	glow.omni_range = 2.5
	glow.light_energy = 0.3
	glow.shadow_enabled = false
	glow.light_cull_mask = 1 << 10
	add_child(glow)
