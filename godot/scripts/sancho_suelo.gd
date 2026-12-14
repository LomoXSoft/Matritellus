extends "res://scripts/obra.gd"
## The floor of the Paseo de Sancho Álvarez, from the Calle de Ramón y Cajal to the Calle Real: small tiles in squares
## of red and cream, as its two mouths show them (Street View, 2013-2024; the user, 14 December 2026: "Trazado real,
## por desgracia no hay fotos por dentro ... habrá que inventar un poco"). It is laid on the ground, cut along the
## relief's own triangles (world.gd _drape), over the plain footpath the world draws there and over the brick the Calle
## Real runs on under its houses.
##
## And the floor of the garage's ramp under the block of Ramón y Cajal (cajal_5.gd builds its railings): the game's
## ground cannot be dug this near a street, so the ramp does not go down. Its concrete darkens to black between the
## railings, as the real one is lost in the dark a couple of metres in.
## No characters. No lights.

const ROAD_Y := -0.18                     # (world.gd's: the flat layers stacked just under the ground)
const LIFT := 0.18                        # the tiles: over the footpath (0.15) and the Calle Real's brick (0.165) and setts (0.175)
const RAMP_LIFT := 0.19                   # the ramp's concrete, over them
const TILE := 0.2
const BENCHES := [7.0, 17.5, 28.0]        # the benches: this far along the north side from the block...
const BENCH_OFF := 1.2                    # ...and this far south of the lane's middle: clear of who walks down it and of who walks along the fronts
const BENCH_STONE := 0xcfc8ba
const BENCH_FOOT := 0xb9b3a6
const PF := Vector2(-97.11, 50.58)        # the brick house of the Calle Real (real_paso.gd): the far end of its side on the Paseo...
const PA := Vector2(-89.1, 50.6)          # ...and its corner on the Calle Real
const GA := Vector2(-89.54, 57.02)        # the grey house's corner across the mouth (real_gris.gd)...
const GC := Vector2(-106.65, 58.28)       # ...and the far end of its side
const NOOK := [Vector2(-100.33, 48.21), Vector2(-97.0, 48.32)]      # the corner the brick house's back leaves open by the end of the north side
const RAMP := [[0.0, 1.0, 0x6f6d68], [1.0, 2.2, "rampa_1"], [2.2, 3.4, "rampa_2"], [3.4, 99.0, "rampa_3"]]      # the ramp's concrete, from the street in: [from, to, colour]

var area := 0.0                           # m2 of tiles laid
var ramp_parts := 0                       # the strips of the ramp
var benches: Array = []                   # the middle of each bench, on the map
var bench_parts: Array = []               # ...and of each bench and planter, with half its width: [place, half]
var outline := PackedVector2Array()       # the tiles' outline, on the map
var saffron_spot := Vector2.ZERO          # where its hidden saffron is, on the map
var _e: Vector2                           # along the Paseo...
var _f: Vector2                           # ...and across it (the squares run with it)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	if key is String and String(key).begins_with("rampa_"):      # the ramp's concrete going into the dark: no sky in it, and at its end no light on it either (the two before it dim with the night like the rest)
		var dark := StandardMaterial3D.new()
		dark.roughness = 1.0
		dark.metallic_specular = 0.0
		if String(key) == "rampa_3":
			dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dark.albedo_color = {"rampa_1": Color(0.24, 0.24, 0.23), "rampa_2": Color(0.1, 0.1, 0.095), "rampa_3": Color(0.012, 0.012, 0.013)}[String(key)]
		_mats[key] = dark
		return dark
	if not (key is String and String(key) == "damero"):
		return super(key)
	var px := 64
	var img := Image.create(px * 2, px * 2, false, Image.FORMAT_RGB8)
	for y in range(px * 2):
		for x in range(px * 2):
			var c := Color(0.84, 0.8, 0.7) if (x < px) == (y < px) else Color(0.62, 0.34, 0.29)
			if x % px == 0 or y % px == 0:
				c = c.darkened(0.22)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.roughness = 1.0
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[key] = sm
	return sm

func build(world) -> void:
	W = world
	var blk = W.cajal_5
	var north = W.sancho_lados["sancho_n"]
	var south = W.sancho_lados["sancho_s"]
	var n0: Vector2 = north.spot(0.0, 0.0)
	var n1: Vector2 = north.spot(float(north.long), 0.0)
	var s0: Vector2 = south.spot(0.0, 0.0)
	var s1: Vector2 = south.spot(float(south.long), 0.0)
	_e = (n1 - n0).normalized()
	_f = Vector2(-_e.y, _e.x)
	level = MapData.height((n0 + s0) / 2.0)
	transform = Transform3D(Basis.IDENTITY, Vector3(0.0, level, 0.0))
	W.add_child(self)
	var a: Vector2 = blk.paso_at(0.0, 0.0)
	var b: Vector2 = blk.paso_at(float(blk.paso_l), 0.0)
	var c: Vector2 = blk.spot((blk.corners[2] as Vector2).x, (blk.corners[2] as Vector2).y)
	var d: Vector2 = blk.spot((blk.corners[3] as Vector2).x, (blk.corners[3] as Vector2).y)
	var pts: Array = [a, b, n0, n1, NOOK[0], NOOK[1], PF, PA, GA, GC, s0, s1, c, d]
	for p: Vector2 in pts:
		if outline.is_empty() or outline[outline.size() - 1].distance_to(p) > 0.05:
			outline.append(p)
	area = _tender(outline, LIFT, "damero", true)
	for strip: Array in RAMP:
		var l0: float = float(strip[0])
		var l1: float = minf(float(strip[1]), float(blk.R1) - float(blk.KERB_W) / 2.0)
		var sa: float = float(blk.ANDEN) + float(blk.KERB_W) / 2.0
		var sb: float = float(blk.RAMPA) - float(blk.KERB_W) / 2.0
		if l1 <= l0:
			continue
		var plan := PackedVector2Array([blk.paso_at(l0, sa), blk.paso_at(l1, sa), blk.paso_at(l1, sb), blk.paso_at(l0, sb)])
		if _tender(plan, RAMP_LIFT, strip[2], false) > 0.0:
			ramp_parts += 1
	var wide: float = (s1 - n0).dot(_f)
	for t: float in BENCHES:
		_banco(n0 + _e * t + _f * (wide / 2.0 + BENCH_OFF))
	_azafran()
	_commit()

## A bench of stone along the lane, its planter by its end; you sit on it looking across the lane
func _banco(at: Vector2) -> void:
	var gy: float = MapData.height(at) - level
	face(at - _e * 0.8, at + _e * 0.8, gy)
	box(0.0, 0.38, -0.225, 1.6, 0.08, 0.45, BENCH_STONE)
	for x: float in [0.14, 1.32]:
		box(x, -0.4, -0.19, 0.14, 0.78, 0.38, BENCH_FOOT)
	seat(0.8, 0.46, 0.0, 0.7, Vector3(0, 0, -1))
	var px := 1.95
	for q: Array in [[px, -0.35, 0.7, 0.07], [px, 0.28, 0.7, 0.07], [px, -0.28, 0.07, 0.56], [px + 0.63, -0.28, 0.07, 0.56]]:
		box(float(q[0]), -0.4, float(q[1]), float(q[2]), 0.95, float(q[3]), BENCH_FOOT)
	box(px + 0.07, 0.3, -0.28, 0.56, 0.17, 0.56, 0x5a4a3a)
	box(px + 0.12, 0.47, -0.23, 0.46, 0.3, 0.46, 0x4d6b3c)
	box(px + 0.2, 0.77, -0.15, 0.3, 0.14, 0.3, 0x587a45)
	home()
	var turn: float = atan2(-_e.y, _e.x)
	solid(Vector3(at.x, gy + 0.2, at.y), Vector3(1.6, 0.9, 0.45), turn)
	var pm: Vector2 = at + _e * (px + 0.35 - 0.8)
	solid(Vector3(pm.x, gy + 0.3, pm.y), Vector3(0.7, 1.4, 0.7), turn)
	benches.append(at)
	bench_parts.append([at, 0.225])
	bench_parts.append([pm, 0.35])

## A saffron flower in a little pot of clay in the corner the brick house's back leaves open by the end of the north
## side, against both walls (proposed with the Paseo; the user, 14 Dec 2026: «Si, ponlo»). The flower is the game's to
## take away; the pot stays.
func _azafran() -> void:
	var along: Vector2 = ((NOOK[1] as Vector2) - (NOOK[0] as Vector2)).normalized()
	var into := Vector2(-along.y, along.x)
	if into.y < 0.0:                                    # (into the lane: south)
		into = -into
	var at: Vector2 = (NOOK[0] as Vector2) + along * 0.42 + into * 0.42
	var gy: float = MapData.height(at) - level + 0.02
	drum(Vector3(at.x, gy, at.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(at.x, gy + 0.15, at.y), 0.12, 0.12, 0.022, 0x5a3a26, 10)      # (the earth: 12 mm over the pot's own top)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, gy + 0.12, at.y)
	add_child(flower)
	saffron_spot = at
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "sancho", "hidden": true})      # (hidden: Sistemas keeps count of these)

## lays an outline of the map on the ground, `lift` over the world's flat layers; returns its area
func _tender(plan: PackedVector2Array, lift: float, key, squares: bool) -> float:
	var idx := Geometry2D.triangulate_polygon(plan)
	if idx.is_empty():
		return 0.0
	var verts := PackedVector3Array()
	for q: Vector2 in plan:
		verts.append(Vector3(q.x, 0.0, q.y))
	var laid: Array = W._drape(verts, idx, ROAD_Y + lift)
	var v: PackedVector3Array = laid[0]
	var got := 0.0
	for t in range(0, v.size() - 2, 3):
		var uvs = null
		if squares:
			uvs = [_uv(v[t]), _uv(v[t + 1]), _uv(v[t + 2])]
		pieces += 1
		tri(v[t] - Vector3(0.0, level, 0.0), v[t + 1] - Vector3(0.0, level, 0.0), v[t + 2] - Vector3(0.0, level, 0.0), key, Vector3.UP, uvs)
		got += absf((Vector2(v[t + 1].x, v[t + 1].z) - Vector2(v[t].x, v[t].z)).cross(Vector2(v[t + 2].x, v[t + 2].z) - Vector2(v[t].x, v[t].z))) / 2.0
	return got

func _uv(p: Vector3) -> Vector2:
	var q := Vector2(p.x, p.z)
	return Vector2(q.dot(_e), q.dot(_f)) / (2.0 * TILE)
