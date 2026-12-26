extends "res://scripts/obra.gd"
## What is behind the back wall of the house you inherit, for the epilogue «Echar perlas a los cerdos»
## (guion/fable/epilogo.md, approved by the user on 26 December 2026: "1/3 gorrinera 2/3 patio donde puedes poner muebles
## también"; Pretil, 0.6.6): the patio, open to the sky, two thirds of it; the pigsty, the third on the left, where
## the hole in the wall gives; a low wall with a wicket between the two.
##
## casa_estado.gd builds it with its fifth state, from the moment the hole is open, and takes over what it makes
## (hand_over): its meshes and solids are then that state's own, as the furniture's plan (plano_muebles.gd) reads them.
## The frame is casa_dentro.gd's: x to the right as you come in from the street, +z deeper in (the south), y = 0 the floor.
## It is in the open air: nothing of it is on the indoor render layer (game.gd's 11), so the sun and the night are the town's.
## Nobody in it, no pigs (Texturas's) and no furniture (yours): only what is fixed.

const E := preload("res://scripts/casa_estado.gd")
const TAPIA := 1.0                  # how high the low wall between the two is
const MURO := 2.5                   # ...and the walls round them where no house stands
const ALTO := 5.95                  # ...and the upper floor's, over the patio's far side and the stairs'
const ALERO := 3.05                 # the eaves of the ground floor's roof
const RINCON := Vector2(-1.75, 9.6) # the corner of the sty the pigs do not get to: from here to its far left corner
const COMEDERO := Rect2(-1.55, 10.0, 0.95, 0.4)      # their trough...
const SOBRAS := 0.15                # ...and how high what is in it comes (its rim, 0.22)

var epilogo := 1
var lamps: Array = []               # the two lanterns, lit at night (casa_dentro.gd)
var gate: Node3D                    # the wicket's leaf, on its hinge
var loose: Array = []               # its nodes that are not meshes of its own (the lanterns, the wicket)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal_vieja":        # the sty's lime wash, years without a brush
			m = _glow(Tex.mat("white_rough_plaster", Color(0.88, 0.82, 0.71)), 0.1)
		"tablas":           # old boards
			m = Tex.mat("weathered_planks", Color(0.78, 0.68, 0.56))
		"baldosa":          # the patio's fired tiles, their joints pale
			var img := Image.create(16, 16, false, Image.FORMAT_RGB8)
			for y in range(16):
				for x in range(16):
					var c := Color(0.69, 0.4, 0.27).lightened(0.045 * fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0))
					img.set_pixel(x, y, Color(0.8, 0.73, 0.63) if x == 0 or y == 0 else c)
			img.generate_mipmaps()
			var t := StandardMaterial3D.new()
			t.albedo_texture = ImageTexture.create_from_image(img)
			t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
			t.uv1_triplanar = true
			t.uv1_world_triplanar = true
			t.uv1_scale = Vector3.ONE / 0.33
			t.roughness = 1.0
			m = t
		"farol":
			var f := StandardMaterial3D.new()
			f.albedo_color = Color(1.0, 0.93, 0.76)
			f.emission_enabled = true
			f.emission = Color(1.0, 0.86, 0.58)
			f.emission_energy_multiplier = 1.0
			m = f
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, at: Transform3D, stage: int) -> void:
	W = world
	epilogo = stage
	level = at.origin.y
	transform = at
	W.add_child(self)
	_floors()
	_house_back()
	_round()
	_beyond()
	_low_wall()
	_patio()
	_sty()
	home()
	_commit()
	_wicket()

## its meshes and its solids to the state of the house that asked for it: [its meshes and other nodes]
func hand_over(house) -> Array:
	var out: Array = []
	for c in get_children():
		remove_child(c)
		house.add_child(c)
		out.append(c)
	for c in body.get_children():
		body.remove_child(c)
		house._solids().add_child(c)
	body.queue_free()
	body = null
	return out

## a flat upright wall seen from the side `n`, from a to b (x, z)
func _face(a: Vector2, b: Vector2, y0: float, y1: float, n: Vector3, key) -> void:
	quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, n)
	pieces += 1

## a wall on the patio's side, with the band of añil blue at its foot
func _blue(a: Vector2, b: Vector2, y1: float, n: Vector3) -> void:
	_face(a, b, 0.0, y1, n, "white")
	var lo := a.min(b)
	var size := (a - b).abs()
	if size.x > size.y:
		box(lo.x, 0.0, lo.y - (0.012 if n.z < 0.0 else 0.0), size.x, 0.62, 0.012, 0x3f62a8)
	else:
		box(lo.x - (0.012 if n.x < 0.0 else 0.0), 0.0, lo.y, 0.012, 0.62, size.y, 0x3f62a8)

# ---------------- what you stand on ----------------
func _floors() -> void:
	var p: Rect2 = E.PATIO
	var g: Rect2 = E.GORRINERA
	quad(Vector3(p.position.x, 0, p.position.y), Vector3(p.end.x, 0, p.position.y), Vector3(p.end.x, 0, p.end.y), Vector3(p.position.x, 0, p.end.y), "baldosa", Vector3.UP)
	quad(Vector3(g.position.x, 0, g.position.y), Vector3(p.position.x, 0, g.position.y), Vector3(p.position.x, 0, g.end.y), Vector3(g.position.x, 0, g.end.y), 0x80613f, Vector3.UP)
	# the drain in the middle of the patio
	box(1.8, 0.0, 8.25, 0.3, 0.01, 0.3, 0x55565a)
	for k in range(5):
		box(1.83 + k * 0.05, 0.01, 8.28, 0.022, 0.006, 0.24, 0x232427)

# ---------------- the house, seen from behind ----------------
func _house_back() -> void:
	var z: float = E.PATIO.position.y
	var g: Rect2 = E.GORRINERA
	var p: Rect2 = E.PATIO
	var n := Vector3(0, 0, 1)
	# the sty's side: old lime over adobe, the hole through it (boarded up once the patio is open)
	var h: Rect2 = E.HUECO
	_face(Vector2(g.position.x, z), Vector2(h.position.x, z), 0.0, ALERO, n, "cal_vieja")
	_face(Vector2(h.end.x, z), Vector2(p.position.x, z), 0.0, ALERO, n, "cal_vieja")
	_face(Vector2(h.position.x, z), Vector2(h.end.x, z), 0.0, h.position.y, n, "cal_vieja")
	_face(Vector2(h.position.x, z), Vector2(h.end.x, z), h.end.y, ALERO, n, "cal_vieja")
	# where it has crumbled away: the earth showing round the hole, and what fell of it at its foot
	var edge := [Vector2(-1.36, 0.02), Vector2(-1.27, 0.5), Vector2(-1.33, 0.86), Vector2(-1.1, 1.12), Vector2(-0.84, 1.06), Vector2(-0.62, 1.2), Vector2(-0.49, 1.02), Vector2(-0.46, 0.02)]
	var hole := [Vector2(h.position.x, 0.02), h.position, h.position + Vector2(0, h.size.y * 0.6), Vector2(h.position.x, h.end.y), Vector2(h.get_center().x, h.end.y), Vector2(h.end.x, h.end.y), Vector2(h.end.x, h.position.y), Vector2(h.end.x, 0.02)]
	for i in range(edge.size() - 1):
		var a: Vector2 = edge[i]
		var b: Vector2 = edge[i + 1]
		var c: Vector2 = hole[i + 1]
		var d: Vector2 = hole[i]
		quad(Vector3(a.x, a.y, z + 0.012), Vector3(b.x, b.y, z + 0.012), Vector3(c.x, c.y, z + 0.012), Vector3(d.x, d.y, z + 0.012), 0xa5794f, n)
	quad(Vector3(h.position.x, 0.02, z + 0.012), Vector3(h.end.x, 0.02, z + 0.012), Vector3(h.end.x, h.position.y, z + 0.012), Vector3(h.position.x, h.position.y, z + 0.012), 0xa5794f, n)
	for q in [[-1.06, 0.13, 0.17], [-0.83, 0.1, 0.2], [-0.62, 0.12, 0.12], [-1.24, 0.08, 0.1]]:
		ball(Vector3(q[0], 0.0, z + q[1]), q[2], 0x9a7049, 0.5, 8, 4)
	if epilogo >= 2:                                 # (closed on this side too: three old boards nailed over it)
		for k in range(3):
			box(h.position.x - 0.1, h.position.y - 0.01 + k * 0.2, z + 0.013, h.size.x + 0.17 - 0.03 * (k % 2), 0.18, 0.025, "tablas")
	# the patio's side: white and blue, the way out to it with its frame and its leaf of planks folded back
	var d0: float = E.PORTILLO.x
	var d1: float = E.PORTILLO.y
	if epilogo >= 2:
		_blue(Vector2(p.position.x, z), Vector2(d0, z), ALERO, n)
		_blue(Vector2(d1, z), Vector2(p.end.x, z), ALERO, n)
		_face(Vector2(d0, z), Vector2(d1, z), E.PORTILLO_H, ALERO, n, "white")
		box(d0 - 0.07, 0.0, z, 0.07, E.PORTILLO_H + 0.07, 0.03, 0x5a3a22)
		box(d0, E.PORTILLO_H, z, d1 - d0 + 0.05, 0.07, 0.03, 0x5a3a22)
		var x := d0 - 0.09 - (d1 - d0)
		box(x, 0.03, z + 0.035, d1 - d0, E.PORTILLO_H - 0.04, 0.035, "tablas")
		for y in [0.3, 1.5]:
			box(x + 0.04, y, z + 0.07, d1 - d0 - 0.08, 0.1, 0.02, 0x4a3020)
		box(x + 0.05, 0.98, z + 0.07, 0.05, 0.12, 0.03, 0x232427)
	else:
		_blue(Vector2(p.position.x, z), Vector2(p.end.x, z), ALERO, n)
	# its eaves and the tiles going up over the rooms
	var x0 := -3.6
	var x1: float = p.end.x
	box(x0, ALERO, z - 0.05, x1 - x0, 0.09, 0.24, "white")
	roof([Vector3(x0, ALERO + 0.09, z + 0.36), Vector3(x1, ALERO + 0.09, z + 0.36), Vector3(x1, ALERO + 1.39, z - 3.4), Vector3(x0, ALERO + 1.39, z - 3.4)])
	box(x0, ALERO + 0.05, z + 0.19, x1 - x0, 0.045, 0.16, 0x9a5a3c)
	ridge(Vector3(x0, ALERO + 1.4, z - 3.4), Vector3(x1, ALERO + 1.4, z - 3.4))

# ---------------- the walls round it ----------------
func _round() -> void:
	var p: Rect2 = E.PATIO
	var g: Rect2 = E.GORRINERA
	var z1: float = p.end.y
	var up: float = E.UPPER.position.x - 0.4          # the upper floor's left-hand wall, from outside
	# the stairs' side, on the right
	_blue(Vector2(p.end.x, p.position.y), Vector2(p.end.x, z1), ALTO, Vector3(-1, 0, 0))
	# the far side: the house's upper floor stands over most of it
	_blue(Vector2(p.position.x, z1), Vector2(p.end.x, z1), MURO, Vector3(0, 0, -1))
	_face(Vector2(up, z1), Vector2(p.end.x, z1), MURO, ALTO, Vector3(0, 0, -1), "white")
	_face(Vector2(up, z1), Vector2(up, E.UPPER.end.y + 0.4), 0.0, ALTO, Vector3(-1, 0, 0), "white")
	_face(Vector2(g.position.x, z1), Vector2(p.position.x, z1), 0.0, MURO, Vector3(0, 0, -1), "cal_vieja")
	_face(Vector2(g.position.x, p.position.y), Vector2(g.position.x, z1), 0.0, MURO, Vector3(1, 0, 0), "cal_vieja")
	# the tiles on top of the two that are only walls
	for w in [[Vector3(g.position.x - 0.36, MURO, p.position.y), Vector3(g.position.x + 0.06, MURO, z1 + 0.36)], [Vector3(g.position.x + 0.06, MURO, z1 - 0.06), Vector3(up, MURO, z1 + 0.36)]]:
		var a: Vector3 = w[0]
		var b: Vector3 = w[1]
		box(a.x, a.y, a.z, b.x - a.x, 0.05, b.z - a.z, 0x9a5a3c)
		if b.x - a.x < b.z - a.z:
			var mx := (a.x + b.x) / 2.0
			roof([Vector3(b.x + 0.04, MURO + 0.05, a.z), Vector3(b.x + 0.04, MURO + 0.05, b.z), Vector3(mx, MURO + 0.19, b.z), Vector3(mx, MURO + 0.19, a.z)])
			ridge(Vector3(mx, MURO + 0.17, a.z), Vector3(mx, MURO + 0.17, b.z))
		else:
			var mz := (a.z + b.z) / 2.0
			roof([Vector3(a.x, MURO + 0.05, a.z - 0.04), Vector3(b.x, MURO + 0.05, a.z - 0.04), Vector3(b.x, MURO + 0.19, mz), Vector3(a.x, MURO + 0.19, mz)])
			ridge(Vector3(a.x, MURO + 0.17, mz), Vector3(b.x, MURO + 0.17, mz))
	# the upper floor's window onto the patio, its green shutters to, and its eaves
	var wx := 2.1
	box(wx - 0.52, 3.55, z1 - 0.05, 1.04, 1.3, 0.05, 0x5a3a22)
	for sx in [-0.46, 0.02]:
		box(wx + sx, 3.61, z1 - 0.075, 0.44, 1.18, 0.025, 0x3f6b4a)
		for k in range(9):
			box(wx + sx + 0.05, 3.7 + k * 0.115, z1 - 0.086, 0.34, 0.03, 0.011, 0x2c5038)
	box(wx - 0.6, 3.47, z1 - 0.13, 1.2, 0.08, 0.13, "white")
	box(up - 0.2, ALTO, z1 - 0.2, p.end.x + 0.5 - up, 0.09, 0.3, "white")
	box(up - 0.2, ALTO, z1 + 0.1, 0.3, 0.09, E.UPPER.size.y + 0.8, "white")
	var ze: float = E.UPPER.end.y + 0.8
	roof([Vector3(up - 0.34, ALTO + 0.09, z1 - 0.34), Vector3(p.end.x + 0.4, ALTO + 0.09, z1 - 0.34), Vector3(p.end.x + 0.4, ALTO + 1.2, z1 + 3.4), Vector3(up - 0.34, ALTO + 1.2, z1 + 3.4)])
	tri(Vector3(up, ALTO + 0.09, z1), Vector3(up, ALTO + 0.09, ze), Vector3(up, ALTO + 1.19, z1 + 3.4), "white", Vector3(-1, 0, 0))
	# the top of the stairs' wall
	box(p.end.x - 0.06, ALTO, p.position.y - 0.05, 0.5, 0.07, z1 - p.position.y - 0.16, 0x9a5a3c)
	# what stops you: the far side and the left (the house's back and the stairs' wall are casa_estado.gd's)
	solid(Vector3((g.position.x + p.end.x) / 2.0, 1.5, z1 + 0.2), Vector3(p.end.x - g.position.x + 0.8, 3.0, 0.4))
	solid(Vector3(g.position.x - 0.2, 1.5, (p.position.y + z1) / 2.0), Vector3(0.4, 3.0, z1 - p.position.y + 0.8))

## What shows over the walls: the neighbours' backs and roofs (no fields: it is a yard in the middle of a town). Plain.
func _beyond() -> void:
	for h in [[-10.5, 5.2, 6.6, 7.4, 4.3], [-9.6, 13.0, 8.6, 6.0, 5.3]]:          # x, z, wide, deep, eaves
		box(h[0], 0.0, h[1], h[2], h[4], h[3], "white")
		var x0: float = h[0] - 0.3
		var x1: float = h[0] + h[2] + 0.3
		var z0: float = h[1] - 0.3
		var z1: float = h[1] + h[3] + 0.3
		var y: float = h[4]
		var mx := (x0 + x1) / 2.0
		roof([Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(mx, y + 1.3, z1), Vector3(mx, y + 1.3, z0)])
		roof([Vector3(x0, y, z0), Vector3(x0, y, z1), Vector3(mx, y + 1.3, z1), Vector3(mx, y + 1.3, z0)])
		for z in [h[1], h[1] + h[3]]:
			tri(Vector3(h[0], y, z), Vector3(h[0] + h[2], y, z), Vector3(mx, y + 1.24, z), "white", Vector3(0, 0, -1 if z == h[1] else 1))
		ridge(Vector3(mx, y + 1.3, z0), Vector3(mx, y + 1.3, z1))
	box(-6.3, 5.1, 7.2, 0.6, 1.25, 0.6, "white")      # a chimney, and an aerial
	box(-6.38, 6.35, 7.12, 0.76, 0.08, 0.76, 0x9a5a3c)
	bar(Vector3(-5.2, 4.9, 15.5), Vector3(-5.2, 7.9, 15.5), 0.04, 0.04, 0x6d6f73)
	for k in range(4):
		bar(Vector3(-5.2 - 0.3, 7.2 + k * 0.17, 15.5), Vector3(-5.2 + 0.3, 7.2 + k * 0.17, 15.5), 0.025, 0.025, 0x6d6f73)

# ---------------- between the two ----------------
func _low_wall() -> void:
	var x: float = E.GORRINERA.end.x
	var w: float = E.PATIO.position.x - x
	var z0: float = E.PATIO.position.y
	var z1: float = E.PATIO.end.y
	for s in [[z0, E.CANCELA.x], [E.CANCELA.y, z1]]:
		var ln: float = s[1] - s[0]
		box(x, 0.0, s[0], w, TAPIA - 0.07, ln, "white")
		box(x + w, 0.0, s[0], 0.01, 0.4, ln, 0x3f62a8)
		var n := maxi(2, roundi(ln / 0.13))                 # its coping of bricks on edge
		for k in range(n):
			box(x - 0.025, TAPIA - 0.07, s[0] + ln * k / n + 0.006, w + 0.05, 0.075, ln / n - 0.012, [0xa9583a, 0x9c4f35, 0xb4633f][k % 3])
		box(x + 0.01, TAPIA - 0.07, s[0], w - 0.02, 0.06, ln, 0xb9ac98)
		solid(Vector3(x + w / 2.0, 0.6, (s[0] + s[1]) / 2.0), Vector3(w, 1.2, ln))

## the wicket's leaf: old boards on two bars, on its hinge at the near post (casa_dentro.gd opens it as you come up)
func _wicket() -> void:
	gate = Node3D.new()
	gate.position = Vector3((E.GORRINERA.end.x + E.PATIO.position.x) / 2.0, 0.0, E.CANCELA.x + 0.03)
	add_child(gate)
	var ln: float = E.CANCELA.y - E.CANCELA.x - 0.06
	for y in [0.2, 0.7]:
		box(-0.035, y, 0.0, 0.025, 0.08, ln, 0x5a3f2a)
	for k in range(6):
		box(-0.01, 0.06, 0.01 + k * ln / 6.0, 0.022, 0.84 + 0.05 * ((k * 2) % 3), ln / 6.0 - 0.025, 0x8a6a48)
	box(-0.05, 0.6, ln - 0.1, 0.07, 0.03, 0.08, 0x232427)
	_commit_merged(gate)

# ---------------- the patio ----------------
## Its floor is left free for your furniture: a vine along the far wall, geraniums on it, a tap and a lantern.
func _patio() -> void:
	var p: Rect2 = E.PATIO
	var z1: float = p.end.y
	# the vine: its trunk in the corner by the low wall, along a wire over the far wall
	for q in [[Vector3(-0.17, 0.0, z1 - 0.12), Vector3(-0.1, 0.9, z1 - 0.09), 0.075], [Vector3(-0.1, 0.88, z1 - 0.09), Vector3(-0.16, 1.7, z1 - 0.1), 0.06], [Vector3(-0.16, 1.68, z1 - 0.1), Vector3(0.05, 2.28, z1 - 0.1), 0.05],
			[Vector3(0.03, 2.26, z1 - 0.1), Vector3(1.5, 2.36, z1 - 0.1), 0.035], [Vector3(1.48, 2.36, z1 - 0.1), Vector3(2.75, 2.31, z1 - 0.1), 0.022]]:
		bar(q[0], q[1], q[2], q[2], 0x5b4632)
	bar(Vector3(p.position.x, 2.33, z1 - 0.1), Vector3(p.end.x, 2.33, z1 - 0.1), 0.01, 0.01, 0x55565a)
	var leaves := RandomNumberGenerator.new()
	leaves.seed = 41
	for k in range(64):                              # (thick over its trunk, thinning out along the wire: the game's camera hangs at that end)
		var x := 0.02 + 2.75 * pow(k / 63.0, 1.35)
		ball(Vector3(x, 2.31 + leaves.randf_range(-0.13, 0.11), z1 - leaves.randf_range(0.05, 0.17)), leaves.randf_range(0.05, 0.1), [0x5c8a3c, 0x4d7a34, 0x6a9646, 0x7aa34f][k % 4], 0.7, 6, 3)
	# geraniums in their rings on the far wall
	for k in range(4):
		var x := 0.75 + k * 0.92
		var col: int = [0xd23a3a, 0xe86a8a, 0xd23a3a, 0xf0f0ea][k]
		drum(Vector3(x, 1.5, z1 - 0.13), 0.065, 0.095, 0.16, 0xb0623a, 10)
		drum(Vector3(x, 1.6, z1 - 0.13), 0.1, 0.1, 0.014, 0x232427, 10)
		ball(Vector3(x, 1.72, z1 - 0.14), 0.13, 0x4a7a3a, 0.75, 7, 4)
		for j in range(4):
			ball(Vector3(x + 0.08 * cos(j * 1.7 + k), 1.78 + 0.03 * (j % 2), z1 - 0.15 + 0.06 * sin(j * 1.7 + k)), 0.035, col, 1.0, 5, 3)
	# the tap on the stairs' wall
	bar(Vector3(p.end.x - 0.025, 0.62, 10.0), Vector3(p.end.x - 0.025, 1.0, 10.0), 0.025, 0.025, 0x9a9da0)
	bar(Vector3(p.end.x - 0.01, 0.98, 10.0), Vector3(p.end.x - 0.14, 0.98, 10.0), 0.03, 0.03, 0xb08a3a)
	bar(Vector3(p.end.x - 0.13, 0.98, 10.0), Vector3(p.end.x - 0.13, 0.91, 10.0), 0.025, 0.025, 0xb08a3a)
	box(p.end.x - 0.11, 1.0, 9.97, 0.05, 0.035, 0.06, 0xb08a3a)
	# the lantern by the door
	_lantern(Vector3(2.2, 2.2, p.position.y), Vector3(0, 0, 1), 1.0, 5.5)

func _lantern(at: Vector3, n: Vector3, how: float, reach: float) -> void:
	var o := at + n * 0.16
	bar(at + Vector3(0, 0.16, 0), o + Vector3(0, 0.16, 0), 0.02, 0.02, 0x232427)
	box(o.x - 0.07, o.y + 0.1, o.z - 0.07, 0.14, 0.03, 0.14, 0x232427)
	box(o.x - 0.05, o.y - 0.1, o.z - 0.05, 0.1, 0.2, 0.1, "farol")
	box(o.x - 0.06, o.y - 0.13, o.z - 0.06, 0.12, 0.03, 0.12, 0x232427)
	var l := OmniLight3D.new()
	l.position = o + n * 0.12
	l.light_color = Color(1.0, 0.86, 0.62)
	l.omni_range = reach
	l.light_energy = how
	l.shadow_enabled = false
	l.light_cull_mask = 1
	l.set_meta("full", how)
	add_child(l)
	lamps.append(l)

# ---------------- the sty ----------------
func _sty() -> void:
	var g: Rect2 = E.GORRINERA
	var x0: float = g.position.x
	var z1: float = g.end.y
	# trodden earth: a puddle, darker patches, straw all over
	for q in [[-1.25, 8.35, 0.62, 0.42, 0x5f4429, 0.010], [-1.95, 7.1, 0.5, 0.36, 0x735436, 0.010], [-1.2, 8.38, 0.36, 0.22, 0x4c3927, 0.020]]:
		var pts := PackedVector2Array()
		for k in range(14):
			var a := TAU * k / 14.0
			var r := 1.0 + 0.13 * sin(k * 2.3 + q[0])
			pts.append(Vector2(q[0] + cos(a) * q[2] * r, q[1] + sin(a) * q[3] * r))
		flat(pts, q[5], q[4])
	var rng := RandomNumberGenerator.new()
	rng.seed = 605
	for k in range(70):
		var at := Vector2(rng.randf_range(x0 + 0.1, g.end.x - 0.1), rng.randf_range(g.position.y + 0.1, z1 - 0.1))
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.06, 0.13)
		bar(Vector3(at.x, 0.03, at.y) - d, Vector3(at.x, 0.03, at.y) + d, 0.014, 0.008, [0xd9bd6a, 0xc9a856, 0xe3cd86][k % 3])
	# the lean-to: two posts, a beam, old tiles from the left-hand wall down
	var zr := 7.75
	for z in [zr + 0.12, z1 - 0.1]:
		box(-1.44, 0.0, z - 0.05, 0.1, 2.04, 0.1, 0x6a4d35)
		solid(Vector3(-1.39, 1.0, z), Vector3(0.12, 2.0, 0.12))
	box(-1.45, 2.02, zr, 0.12, 0.12, z1 - zr, 0x5a3f2a)
	for k in range(5):
		var z := zr + 0.1 + k * (z1 - zr - 0.2) / 4.0
		bar(Vector3(x0, 2.34, z), Vector3(-1.25, 2.13, z), 0.07, 0.08, 0x6a4d35)
	quad(Vector3(x0, 2.385, zr), Vector3(-1.2, 2.17, zr), Vector3(-1.2, 2.17, z1), Vector3(x0, 2.385, z1), 0x8a6a4a, Vector3.DOWN)
	roof([Vector3(x0, 2.43, zr), Vector3(-1.2, 2.215, zr), Vector3(-1.2, 2.215, z1), Vector3(x0, 2.43, z1)])
	box(x0, 2.17, zr - 0.02, 0.05, 0.27, 0.02, 0x9a5a3c)
	# their bed under it
	for q in [[-2.25, 8.35, 0.5, 0.24], [-2.05, 8.85, 0.52, 0.2], [-2.35, 8.95, 0.42, 0.28], [-1.95, 8.3, 0.4, 0.17]]:
		ball(Vector3(q[0], 0.0, q[1]), q[2], 0xc4a24e, q[3] / q[2], 11, 5)
		for k in range(34):                              # (straw every way over it)
			var a := rng.randf() * TAU
			var r := sqrt(rng.randf()) * 0.95
			var up: float = q[3] * sqrt(1.0 - r * r) + 0.012
			var d := Vector3(cos(a * 5.0), 0.12, sin(a * 5.0)) * rng.randf_range(0.07, 0.14)
			var m := Vector3(q[0] + cos(a) * r * q[2], up, q[1] + sin(a) * r * q[2])
			bar(m - d, m + d, 0.018, 0.012, [0xd9bd6a, 0xb8943f, 0xe3cd86][k % 3])
	# their trough, against the far wall, in sight of the hole
	var c := COMEDERO
	for b in [[c.position.x, c.position.y, c.size.x, 0.07], [c.position.x, c.end.y - 0.07, c.size.x, 0.07], [c.position.x, c.position.y + 0.07, 0.08, c.size.y - 0.14], [c.end.x - 0.08, c.position.y + 0.07, 0.08, c.size.y - 0.14]]:
		box(b[0], 0.0, b[1], b[2], 0.22, b[3], "granite")
	box(c.position.x + 0.08, 0.05, c.position.y + 0.07, c.size.x - 0.16, SOBRAS - 0.05, c.size.y - 0.14, 0x9a8048)
	for k in range(9):
		ball(Vector3(c.position.x + 0.15 + k * 0.082, SOBRAS, c.position.y + 0.13 + 0.07 * (k % 3)), 0.035, [0xc9a24a, 0x8aa04a, 0xb5563a][k % 3], 0.6, 5, 3)
	solid(Vector3(c.get_center().x, 0.3, c.get_center().y), Vector3(c.size.x, 0.6, c.size.y))
	_nook()
	# the bulb over the hole: on whatever the hour while the hole is open, that light is what is seen through it
	_lantern(Vector3(-1.75, 1.95, g.position.y), Vector3(0, 0, 1), 1.1 if epilogo >= 2 else 1.7, 4.2)

## The corner the pigs do not get to (the hidden saffron grows in it: casa_dentro.gd _saffron): boards on two posts across
## the far left of the lean-to, and behind them a broken jar and whatever has been put away there.
func _nook() -> void:
	var x0: float = E.GORRINERA.position.x
	var z1: float = E.GORRINERA.end.y
	var x := RINCON.x
	var z := RINCON.y
	for q in [Vector2(x, z), Vector2(x0 + 0.05, z), Vector2(x, z1 - 0.06)]:
		box(q.x - 0.04, 0.0, q.y - 0.04, 0.08, 0.72, 0.08, 0x5a3f2a)
	for k in range(3):
		var y := 0.06 + k * 0.215
		box(x0 + 0.02, y, z - 0.065 - 0.006 * (k % 2), x - x0, 0.17, 0.025, "tablas")
		box(x + 0.04 + 0.006 * (k % 2), y, z, 0.025, 0.17, z1 - z - 0.02, "tablas")
	solid(Vector3((x0 + x) / 2.0, 0.6, z), Vector3(x - x0 + 0.1, 1.2, 0.12))
	solid(Vector3(x, 0.6, (z + z1) / 2.0), Vector3(0.12, 1.2, z1 - z))
	drum(Vector3(x0 + 0.26, 0.0, z1 - 0.28), 0.12, 0.2, 0.3, 0xa9694a, 12)
	drum(Vector3(x0 + 0.26, 0.3, z1 - 0.28), 0.2, 0.17, 0.12, 0xa9694a, 12)
	bar(Vector3(x0 + 0.62, 0.0, z1 - 0.1), Vector3(x0 + 0.5, 1.35, z1 - 0.05), 0.035, 0.035, 0x8a6a48)      # an old broom
	box(x0 + 0.52, 0.0, z1 - 0.16, 0.22, 0.2, 0.09, 0xc9a856)
