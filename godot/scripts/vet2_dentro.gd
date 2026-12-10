extends "res://scripts/obra.gd"
## The inside of the other veterinary clinic, the one of the Avenida de la Constitución ("Centro Veterinario Valdeacero";
## vet2.gd puts its way in on its house of the map, constitucion_88). The user, 10 December 2026: "Hazlo como en la
## otra clínica, haz interior con dependiente dentro, pero las galletas girando en su hueco de misión. De momento como
## son el único objeto que tienen a la venta lo dejamos así". A set built far out in the fields, like the Clínica
## Veterinaria Matritellus's (veterinario_dentro.gd), walked into by the green arrow before its door (entradas.gd).
##
## No photo of its inside: a small clinic of my own. Pale green walls over white tiles to the waist, a floor of grey
## tiles; across the back a counter of white laminate with a grey top, the clerk with no name behind it (`clerk_spot`,
## mostrador.gd's "dependiente_vet"); on the wall behind him shelves of boxes and the clinic's name; on your left as
## you come in shelving of sacks of feed, on your right a row of chairs for the waiting; past the counter's end the shut
## door of the consulting room. At the counter's right end a little stand with the dog biscuits turning over it
## (`galletas`: perros.gd sells them there, as at the other clinic). No brand, no saffron, no other figure.
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` on the street; `in_door`
## and `in_spawn` in the set; `open` (vet2.gd keeps it). The room: +z deeper in, the door at z = 0 in the middle.

const INSIDE := Vector2(1750.0, 1000.0)         # where the set is: 232 m from any street, 403 m from the nearest other set
const HALF := 3.2
const D := 7.0
const TALL := 2.8
const GREEN := 0xb9d8c2

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := false
var clerk_spot: Vector2          # behind the counter
var clerk_h := PI                # looking at the door
var counter_front: Vector2       # before it
var galletas: Vector2            # the dog biscuits, turning over their stand (perros.gd)
var _rng := RandomNumberGenerator.new()

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"pared":
			m = _lit(Parts.col(GREEN), 0.28)
		"azulejo":
			m = _lit(Color(0.96, 0.96, 0.95), 0.3)
		"techo":
			m = _lit(Color(0.97, 0.97, 0.96), 0.34)
		"suelo":
			var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
			img.set_pixel(0, 0, Parts.col(0xc4c6c6)); img.set_pixel(1, 1, Parts.col(0xc4c6c6))
			img.set_pixel(1, 0, Parts.col(0xb4b7b7)); img.set_pixel(0, 1, Parts.col(0xb4b7b7))
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE / 0.6
			m.roughness = 0.8
		"calle":
			m = _lit(Color(0.86, 0.93, 1.0), 1.5)
		"luz":
			m = _lit(Color(1.0, 0.98, 0.94), 2.2)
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

func build(world, at: Vector2, out: Vector2, heading: float) -> void:
	W = world
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9
	for dx in range(-int(HALF) - 2, int(HALF) + 3):
		for dz in range(-2, int(D) + 3):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var ring := PackedVector2Array([INSIDE + Vector2(-HALF - 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, D + 0.6), INSIDE + Vector2(-HALF - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, D / 2.0), "poly": ring, "r2": (HALF + 2.0) * (HALF + 2.0) + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(0.0, 0.45)
	in_spawn = INSIDE + Vector2(0.0, 1.8)
	clerk_spot = INSIDE + Vector2(-0.4, 5.15)
	counter_front = INSIDE + Vector2(-0.4, 3.6)
	galletas = INSIDE + Vector2(1.85, 3.55)
	_rng.seed = 1213
	_shell()
	_counter()
	_sacks()
	_chairs()
	_lamps()
	home()
	_commit()
	_indoors(self)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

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

func _shell() -> void:
	quad(Vector3(-HALF, 0, 0), Vector3(HALF, 0, 0), Vector3(HALF, 0, D), Vector3(-HALF, 0, D), "suelo", Vector3.UP)
	quad(Vector3(-HALF, TALL, 0), Vector3(HALF, TALL, 0), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "techo", Vector3.DOWN)
	for w in [[Vector3(-HALF, 0, D), Vector3(HALF, 0, D), Vector3(0, 0, -1)], [Vector3(-HALF, 0, 0), Vector3(-HALF, 0, D), Vector3(1, 0, 0)],
			[Vector3(HALF, 0, D), Vector3(HALF, 0, 0), Vector3(-1, 0, 0)]]:
		var a: Vector3 = w[0]
		var b: Vector3 = w[1]
		var nrm: Vector3 = w[2]
		quad(a, b, b + Vector3(0, 1.1, 0), a + Vector3(0, 1.1, 0), "azulejo", nrm)
		quad(a + Vector3(0, 1.1, 0), b + Vector3(0, 1.1, 0), b + Vector3(0, TALL, 0), a + Vector3(0, TALL, 0), "pared", nrm)
	# the front from inside: the glass door in the middle, the shop window on either side, all bright with the street
	quad(Vector3(-HALF, 0.5, -0.1), Vector3(HALF, 0.5, -0.1), Vector3(HALF, 2.3, -0.1), Vector3(-HALF, 2.3, -0.1), "calle", Vector3(0, 0, 1))
	quad(Vector3(-0.55, 0.0, -0.09), Vector3(0.55, 0.0, -0.09), Vector3(0.55, 0.5, -0.09), Vector3(-0.55, 0.5, -0.09), "calle", Vector3(0, 0, 1))
	for q in [[-HALF, -0.6], [0.6, HALF]]:
		box(q[0], 0.0, -0.06, q[1] - q[0], 0.5, 0.08, 0xf4f4f0)
	quad(Vector3(-HALF, 2.3, 0), Vector3(HALF, 2.3, 0), Vector3(HALF, TALL, 0), Vector3(-HALF, TALL, 0), "pared", Vector3(0, 0, 1))
	for x in [-HALF, -0.6, 0.6, HALF - 0.06]:
		box(x, 0.0, -0.06, 0.06, 2.3, 0.06, 0x8a8d90)
	box(-HALF, 2.27, -0.06, 2.0 * HALF, 0.06, 0.06, 0x8a8d90)
	box(-0.7, 0.0, 0.2, 1.4, 0.012, 0.9, 0x4a6a52)                                          # the mat
	solid(Vector3(0, TALL / 2.0, -0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(0, TALL / 2.0, D + 0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	for sx in [-1.0, 1.0]:
		solid(Vector3(sx * (HALF + 0.2), TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(0, TALL + 0.1, D / 2.0), Vector3(2.0 * HALF + 0.8, 0.2, D + 0.8))

## the counter across the back, the clerk's side behind it; the shelves and the name on the wall; the stand of the
## biscuits at its right end; the shut door of the consulting room past it
func _counter() -> void:
	box(-2.6, 0.0, 4.3, 3.6, 0.8, 0.55, 0xf2f2ee)                                             # (as low as the tills: he shows over it)
	box(-2.65, 0.8, 4.25, 3.7, 0.04, 0.65, 0x8e9294)
	box(-2.1, 0.84, 4.35, 0.45, 0.32, 0.06, 0x2a2a2c)                                        # a screen, turned to his side
	box(-2.0, 0.84, 4.42, 0.25, 0.02, 0.2, 0x3a3a3c)
	box(0.4, 0.84, 4.35, 0.3, 0.1, 0.22, 0x2a6a3a)                                           # a box of leaflets
	solid(Vector3(-0.8, 0.4, 4.57), Vector3(3.6, 0.8, 0.55))
	# behind him: shelves of little boxes (medicines, collars) on the back wall
	for j in range(4):
		var y := 1.0 + j * 0.36
		box(-2.8, y, D - 0.32, 3.4, 0.03, 0.3, 0xe8e8e4)
		var x := -2.75
		while x < 0.5:
			var w := _rng.randf_range(0.1, 0.22)
			var cols := [0x2a8ab0, 0xe2702a, 0xf4f2ec, 0x2c7a3a, 0xd8243a, 0xf2c230]
			box(x, y + 0.03, D - 0.3, w - 0.02, _rng.randf_range(0.14, 0.26), 0.22, cols[_rng.randi() % cols.size()])
			x += w
	box(-2.8, 2.45, D - 0.03, 3.6, 0.3, 0.02, 0xf4f4f0)
	_words("CENTRO VETERINARIO", Vector3(-1.0, 2.6, D - 0.05), PI, 60, 0x2c6a4a, 0.004)
	_words("VALDEACERO", Vector3(-1.0, 2.2, D - 0.05), PI, 48, 0x2c6a4a, 0.004)
	solid(Vector3(-1.1, 1.4, D - 0.17), Vector3(3.4, 2.8, 0.34))
	# the stand of the biscuits: a little white table at the counter's right end
	var g := galletas - INSIDE
	box(g.x - 0.3, 0.0, g.y + 0.45, 0.6, 0.7, 0.4, 0xf4f4f0)
	box(g.x - 0.32, 0.7, g.y + 0.43, 0.64, 0.03, 0.44, 0x8e9294)
	solid(Vector3(g.x, 0.35, g.y + 0.65), Vector3(0.6, 0.7, 0.4))
	# the consulting room's door, shut, on the right of the back wall
	box(1.5, 0.0, D - 0.06, 0.95, 2.1, 0.05, 0xf2f2ee)
	box(1.45, 0.0, D - 0.04, 1.05, 2.15, 0.03, 0x8a8d90)
	box(2.3, 1.0, D - 0.1, 0.1, 0.03, 0.05, 0x9a9da0)
	box(1.75, 1.55, D - 0.09, 0.45, 0.18, 0.01, 0x2c6a4a)
	_words("CONSULTA", Vector3(1.975, 1.64, D - 0.1), PI, 40, 0xfdfcf8, 0.004)

## shelving of sacks of feed down the left wall as you come in
func _sacks() -> void:
	var x0 := HALF - 0.55
	box(x0, 0.0, 0.8, 0.55, 0.12, 2.9, 0xc8102e)
	for j in range(3):
		var y := 0.12 + j * 0.55
		box(x0, y + 0.5, 0.8, 0.55, 0.03, 2.9, 0xd9dadb)
		var z := 0.85
		while z < 3.6:
			var cols := [0xe2a43a, 0x2a5fb0, 0x6a8a3a, 0xc8102e, 0xf2e6c8]
			box(x0 + 0.05, y, z, 0.45, 0.45, 0.42, cols[_rng.randi() % cols.size()])
			box(x0 + 0.04, y + 0.15, z + 0.08, 0.005, 0.15, 0.26, 0xf4f4f0)
			z += 0.47
	solid(Vector3(x0 + 0.27, 0.9, 2.25), Vector3(0.55, 1.8, 2.9))

## chairs for the waiting along the right wall, a low table of magazines
func _chairs() -> void:
	var x := -HALF + 0.25
	for k in range(4):
		var z := 0.9 + k * 0.6
		box(x, 0.0, z, 0.06, 0.42, 0.06, 0x5a5c5e)
		box(x + 0.38, 0.0, z, 0.06, 0.42, 0.06, 0x5a5c5e)
		box(x - 0.02, 0.42, z - 0.22, 0.46, 0.05, 0.46, 0x2c6a4a)
		box(x - 0.06, 0.42, z - 0.22, 0.05, 0.45, 0.46, 0x2c6a4a)
	box(-HALF + 0.9, 0.0, 1.6, 0.5, 0.38, 0.8, 0xd9c8a8)
	box(-HALF + 1.0, 0.38, 1.7, 0.25, 0.01, 0.32, 0xe85a5a)
	solid(Vector3(-HALF + 0.5, 0.4, 1.85), Vector3(0.8, 0.8, 2.6))

func _lamps() -> void:
	for z in [2.0, 5.0]:
		cbox(Vector3(0.0, TALL - 0.035, z), Vector3(1.2, 0.05, 0.3), "luz")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0.0, 2.5, z)
		lamp.light_color = Color(1.0, 0.98, 0.94)
		lamp.omni_range = 6.0
		lamp.light_energy = 0.55
		lamp.shadow_enabled = false
		add_child(lamp)
