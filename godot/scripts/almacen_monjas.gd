extends "res://scripts/rosa_sur.gd"
## The builders' yard of the Calle de las Monjas, by the corner of the Silos de la Magdalena (second tour with Street View,
## seventh place; the user, 28 Dec 2026: «Sigue con lo siguiente para la 0.7.1»). The game had bare field there, open to the
## street, and the map's own hut with a blue foot. From Street View (November 2024) and Catastro:
##   the front   a cream wall with a brick-coloured foot and the trade painted on it, its stepped end, the wide gate open
##   the yard    worn concrete that climbs with the ground, walled round; the white store with the rest of what they sell
##   the stock   pallets of hollow brick, tiles, blocks and sacks, the open shed on its posts, sand and gravel at the back
## No firm's name nor brand is put up. The porch next door (esquinas_pendientes.gd) and the houses are not touched; it stands
## where the real store's front is, so here the store keeps to the map's block behind it.

const A0 := Vector2(-532.04, -493.55)        # the front: the corner of the house of the south (sil_25)...
const PC := Vector2(-526.86, -503.91)        # ...and the corner of the porch
const S_GATE := 7.4                          # the wall is this long; from there to the porch, the gate
const CASETA := [Vector2(-535.88, -504.97), Vector2(-530.64, -504.35), Vector2(-531.16, -507.40), Vector2(-535.53, -507.92)]      # the map's block: the store
const NAVE_M := [Vector2(-550.99, -493.68), Vector2(-550.64, -496.19), Vector2(-554.66, -496.76), Vector2(-559.15, -497.39), Vector2(-560.24, -488.33)]      # ...and the shed's outside, on the yard
const SUR := Vector2(-546.45, -495.59)       # sil_25's back corner
const OESTE := [Vector2(-566.5, -489.36), Vector2(-567.28, -511.72)]       # the brick wall of the back, from the south
const NORTE := [Vector2(-561.65, -511.05), Vector2(-543.23, -508.85)]      # the wall towards the Cipreses
const LINDE := [Vector2(-567.28, -511.72), Vector2(-561.65, -511.05), Vector2(-543.23, -508.85), Vector2(-536.47, -508.04), Vector2(-535.53, -507.92)]
## from the road's edge to the gate: [on the front's line, out to the edge]
const BORDE := [[6.6, 3.42], [7.4, 3.17], [8.4, 2.86], [9.4, 2.56], [10.4, 2.25], [11.5, 1.91]]
const ALTO_M := 0.09
const TEJA := 0xc9805c
const CREMA := 0xe9dfc4
## the pallets: [x, z, turn, what]
const PALES := [[-541.6, -506.75, 0.0, "hueco"], [-543.3, -506.95, 0.03, "hueco"], [-545.0, -507.2, -0.04, "hueco"], [-546.8, -507.35, 0.0, "bloque"], [-548.5, -507.6, 0.05, "bloque"],
	[-541.9, -505.3, 0.06, "hueco"], [-543.6, -505.45, -0.02, "caja"], [-551.4, -507.9, 0.0, "teja"], [-553.1, -508.1, 0.04, "teja"], [-554.8, -508.35, -0.05, "hueco"], [-556.5, -508.5, 0.0, "sacos"],
	[-548.4, -497.9, 0.1, "caja"], [-550.1, -498.1, 0.13, "caja"], [-551.9, -498.3, 0.1, "sacos"], [-553.6, -498.6, 0.16, "sacos"], [-555.3, -498.8, 0.1, "teja"], [-557.0, -499.1, 0.15, "caja"]]
const MONTONES := [[-564.3, -493.3, 1.75, 1.2, "arena"], [-564.6, -498.3, 1.9, 1.35, "gravilla"], [-565.0, -503.4, 1.8, 1.15, "arena"]]
const CUBETAS := [[-560.4, -507.9, 0.12, 0xd9a520], [-534.4, -496.4, 0.14, 0x4b7a56]]

const AZAFRAN := Vector2(-565.65, -490.45)   # the hidden saffron: the far corner, behind the first heap of sand (the user, 28 Dec 2026: «añadiría un azafrán dentro de materiales de construcción»)

var saffron_spot := Vector2.INF
var stock: Array = []                # (the self-test) where the pallets and the rest stand

static func _es(p: Vector2, q: Vector2) -> bool:
	return absf(p.x - q.x) < 0.06 and absf(p.y - q.y) < 0.06
## the map's own faces drawn here in another way (world.gd asks; they stay solid)
static func quita(ends: Vector4) -> bool:
	if ends.x < -561.0 or ends.x > -530.0 or ends.y < -509.0 or ends.y > -488.0 or MapData.town != "":
		return false
	var a := Vector2(ends.x, ends.y)
	var b := Vector2(ends.z, ends.w)
	for l: Array in [CASETA, NAVE_M]:
		if l.any(func(p: Vector2) -> bool: return _es(p, a)) and l.any(func(p: Vector2) -> bool: return _es(p, b)):
			return true
	return false

## `s` metres along the front, `d` out of it
static func fr(s: float, d := 0.0) -> Vector2:
	var u := (PC - A0).normalized()
	return A0 + u * s + Vector2(-u.y, u.x) * d

func levanta(world) -> void:
	W = world
	parte = "almacen_monjas"
	name = "AlmacenMonjas"
	what = "the builders' yard of the Calle de las Monjas"
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["cemento_viejo"] = W._tmat(0xbdb7ab, "asphalt", 3.6)
	_mats["parche"] = W._tmat(0x9a968e, "asphalt", 3.1)
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(1.2, 1.13, 0.96)), 0.08)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	_mats["arena"] = W._tmat(0xe0c48d, "tierra", 1.7)
	_mats["gravilla"] = W._tmat(0xaaa69e, "tierra", 1.1)
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["chapa_gris"] = _sheets(Color(0.86, 0.9, 0.93))
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.68) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	_suelo_patio()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_delantera()
	_caseta()
	_cerca()
	_tejavana()
	_genero()
	_azafran()
	home()
	_commit()

# ---------------- the ground ----------------
static func patio() -> Array:
	return [A0, fr(S_GATE), PC, CASETA[1], CASETA[0]] + [LINDE[4], LINDE[3], LINDE[2], LINDE[1], LINDE[0], OESTE[0], Vector2(-560.23, -488.33), NAVE_M[3], NAVE_M[1], SUR]

func _suelo_patio() -> void:
	var yard := patio()
	_lay(yard, "cemento_viejo", ALTO_M)
	_no_furniture(ccw(yard.duplicate()))
	W.street_plots.append({"id": "almacen_monjas", "cleared": ccw(yard.duplicate())})      # (matojos.gd: no dry plants on it)
	var foot := [fr(0.0, 0.01), fr(6.62, 0.01), fr(6.62, 1.95), fr(0.0, 3.98)]      # the strip before the wall, out to the pavement
	_lay(foot, "parche", 0.02)
	_no_furniture(ccw(foot.duplicate()))
	W.street_plots.append({"id": "almacen_monjas_pie", "cleared": ccw(foot.duplicate())})
	# from the gate down to the road, over the pavement and its kerb
	home()
	var near: Array = []
	for i in range(1, BORDE.size()):
		var a: Array = BORDE[i - 1]
		var b: Array = BORDE[i]
		for r: Array in [[0.09, 0.012, 0.01, ALTO_M - 0.012], [0.01, ALTO_M - 0.012, -1.0, ALTO_M - 0.012]]:
			var p := MapData.at(fr(a[0], float(a[1]) + float(r[0])), r[1])
			var q := MapData.at(fr(b[0], float(b[1]) + float(r[0])), r[1])
			var q2 := MapData.at(fr(b[0], float(b[1]) + float(r[2])), r[3])
			var p2 := MapData.at(fr(a[0], float(a[1]) + float(r[2])), r[3])
			tri(p, q, q2, "parche", Vector3.UP)
			tri(p, q2, p2, "parche", Vector3.UP)
	for b: Array in BORDE:
		near.append(fr(b[0], float(b[1]) - 0.4))
	var apron := [fr(S_GATE - 0.8, 0.0)] + near + [fr(11.5, 0.0)]
	_lay(apron, "parche", ALTO_M)
	_no_furniture(ccw(apron.duplicate()))
	_falda(fr(6.6, 0.0), fr(6.6, 3.4), fr(-0.6) - fr(0.0), ALTO_M, 0.0, "parche")
	_falda(fr(11.5, 0.0), fr(11.5, 1.9), fr(0.5) - fr(0.0), ALTO_M, 0.0, "parche")

# ---------------- the front ----------------
func _delantera() -> void:
	var ln := face(A0, fr(S_GATE))
	var y := _span(A0, fr(S_GATE))
	var top := y.y + 2.62
	box(0.0, y.x - 0.4, -0.24, ln, top - y.x + 0.4, 0.24, "crema")
	box(0.0, y.x - 0.4, -0.02, ln, y.y - y.x + 1.17, 0.045, TEJA)
	box(-0.0, top, -0.3, ln, 0.07, 0.38, 0xd9d5c8)
	solid(_xf * Vector3(ln / 2.0, (y.x + top) / 2.0, -0.12), Vector3(ln, top - y.x + 1.0, 0.26), _xf.basis.get_euler().y)
	runs.append([A0, fr(S_GATE)])
	# its end by the gate climbs in steps
	for k in 3:
		box(ln - 0.96 + k * 0.32, top + 0.07, -0.26, 0.96 - k * 0.32, 0.17 * (k + 1), 0.3, 0xf2efe6)
	# the trade, in black letters
	for q: Array in [["MATERIALES", 2.12, 0.0068], ["DE", 1.68, 0.0052], ["CONSTRUCCIÓN", 1.24, 0.0068]]:
		_sign(q[0], Vector3(2.75, y.y + float(q[1]), 0.012), 64, 0x24221f, q[2])
	# ...and a little house in blue
	var c := Vector3(5.72, y.y + 1.32, 0.012)
	for q: Array in [[-0.5, 0.42, 0.0, 0.86], [0.0, 0.86, 0.5, 0.42], [-0.34, 0.5, -0.34, 0.0], [0.34, 0.5, 0.34, 0.0], [-0.34, 0.03, 0.34, 0.03]]:
		bar(c + Vector3(q[0], q[1], 0), c + Vector3(q[2], q[3], 0), 0.07, 0.03, 0x2f5f9c)
	# the damp of its foot, a patch, the cable and the meter box
	_piel(2.3, 2.9, y.y + 0.12, y.y + 0.55, 0.03, 0xb4ada0)
	_piel(4.3, 5.3, y.y + 0.0, y.y + 0.2, 0.03, 0xb9775a)
	bar(Vector3(0.1, top - 0.12, 0.02), Vector3(ln - 0.2, top - 0.18, 0.02), 0.03, 0.03, 0x36363a)
	# the two leaves of the gate, open inwards: one behind the wall, the other along the porch's
	for q: Array in [[fr(S_GATE + 0.06, -0.2), fr(S_GATE - 1.95, -0.62)], [PC + Vector2(-0.15, 0.32), PC + Vector2(-2.15, 0.1)]]:
		_hoja_patio(q[0], q[1])
	home()

## a leaf of grey sheet on its frame, seen from both sides
func _hoja_patio(a: Vector2, b: Vector2) -> void:
	var ln := face(a, b)
	var y := _span(a, b)
	var y0 := y.y + ALTO_M + 0.06
	box(0.0, y0, -0.02, ln, 2.2, 0.04, "chapa_gris")
	for r: Array in [[0.0, 0.0, 0.06, 2.2], [ln - 0.06, 0.0, 0.06, 2.2], [0.0, 0.0, ln, 0.06], [0.0, 2.14, ln, 0.06], [0.0, 1.05, ln, 0.06]]:
		box(r[0], y0 + float(r[1]), -0.035, r[2], r[3], 0.07, 0x767c80)
	solid(_xf * Vector3(ln / 2.0, y0 + 1.1, 0.0), Vector3(ln, 2.3, 0.1), _xf.basis.get_euler().y)
	home()

# ---------------- the store ----------------
func _caseta() -> void:
	var lo := INF
	for p: Vector2 in CASETA:
		lo = minf(lo, _h(p))
	var top := 22.44                         # (a little under the map's flat roof, which stays under the sheet)
	for i in 4:
		var a: Vector2 = CASETA[i]
		var b: Vector2 = CASETA[(i + 1) % 4]
		var ln := face(a, b)
		_piel(0.0, ln, lo - 0.5, top, 0.012, "crema", 2.6)
		if i in [0, 3]:
			_piel(0.0, ln, lo - 0.5, _span(a, b).y + 0.72, 0.024, TEJA)
	# its face on the yard: the door, the words, the fibre-cement edge over them
	var w := face(CASETA[0], CASETA[1])
	var y := _span(CASETA[0], CASETA[1]).y + ALTO_M
	_chapa(0.35, y + 0.02, 1.0, 2.1, 0x8a9094, 0x6b7074, 0.02)
	var words := ["AZULEJOS", "PAVIMENTOS", "CHIMENEAS", "GRÚAS Y", "CONTENEDORES"]
	for i in words.size():
		_sign(words[i], Vector3(3.62, y + 2.86 - i * 0.42, 0.03), 64, 0x24221f, 0.0052)
	box(1.55, y + 0.6, 0.012, 0.42, 0.36, 0.04, 0xd8cfb4)
	box(-0.12, top + 0.03, -0.2, w + 0.1, 0.1, 0.42, 0xb9b6ab)
	home()
	var h0 := top + 0.1
	roof([Vector3(CASETA[0].x, h0, CASETA[0].y + 0.2), Vector3(CASETA[1].x, h0, CASETA[1].y + 0.2), Vector3(CASETA[2].x, h0 + 0.35, CASETA[2].y), Vector3(CASETA[3].x, h0 + 0.35, CASETA[3].y)], "fibro")

# ---------------- the walls ----------------
func _cerca() -> void:
	_muro_patio(OESTE[0], OESTE[1], 2.5, "ladrillo_tapia", 0xb9a999)
	_muro_patio(NORTE[0], NORTE[1], 2.5, "crema", 0xc9c5bb)
	_muro_patio(SUR, NAVE_M[1], 2.5, "ladrillo_tapia", 0xb9a999)
	# the shed's outside, where the map's own paint is taken away
	for i in range(1, NAVE_M.size()):
		var a: Vector2 = NAVE_M[i - 1]
		var b: Vector2 = NAVE_M[i]
		var ln := face(a, b)
		var lo := _span(a, b).x
		_piel(0.0, ln, lo - 0.5, 22.87, 0.012, "ladrillo_tapia" if i == 4 else "blanco", 2.6)
	home()

## a wall in stretches that step with the ground
func _muro_patio(a: Vector2, b: Vector2, tall: float, key, cap: int) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 4.6))
	for i in n:
		_muro(a.lerp(b, float(i) / n), a.lerp(b, float(i + 1) / n), tall, key, cap)
	home()

# ---------------- the open shed ----------------
func _tejavana() -> void:
	var ln := face(SUR, NAVE_M[3])
	var y := _span(SUR, NAVE_M[3])
	var back := 22.72
	var front := 22.3
	var deep := 4.6
	for i in 4:
		var x := 0.35 + (ln - 0.7) * i / 3.0
		var foot := _h(Vector2(SUR).lerp(NAVE_M[3], x / ln))
		box(x - 0.07, foot - 0.3, deep - 0.3, 0.14, front - foot + 0.3, 0.14, 0x3f4347)
		solid(_xf * Vector3(x, (foot + front) / 2.0, deep - 0.23), Vector3(0.18, front - foot + 0.6, 0.18), _xf.basis.get_euler().y)
		bar(Vector3(x, front + 0.02, deep - 0.05), Vector3(x, back + 0.02, 0.1), 0.09, 0.12, 0x3f4347)
	box(0.0, front - 0.06, deep - 0.3, ln, 0.14, 0.12, 0x3f4347)
	roof([Vector3(-0.1, front + 0.12, deep + 0.25), Vector3(ln + 0.1, front + 0.12, deep + 0.25), Vector3(ln + 0.1, back + 0.12, 0.05), Vector3(-0.1, back + 0.12, 0.05)], "fibro")
	# the floor beams stacked beside its end post
	for k in 9:
		box(ln - 3.7, y.y + ALTO_M + 0.02 + (k / 3) * 0.17, 0.5 + (k % 3) * 0.2, 3.4, 0.13, 0.14, 0xb9b4a8 if k % 2 else 0xaba69a)
	home()

# ---------------- the stock ----------------
func _genero() -> void:
	for q: Array in PALES:
		_pale(Vector2(q[0], q[1]), q[2], q[3])
	for q: Array in MONTONES:
		_monton(Vector2(q[0], q[1]), q[2], q[3], q[4])
	# the low walls between one heap and the next
	for z: float in [-495.8, -500.9]:
		_muro(Vector2(-567.0, z), Vector2(-563.2, z - 0.4), 1.15, "bloque", 0xb1aca0)
	for q: Array in CUBETAS:
		_cubeta(Vector2(q[0], q[1]), q[2], q[3])
	var rng := RandomNumberGenerator.new()
	rng.seed = 117
	home()
	for i in 26:
		var p: Vector2 = (NORTE[0] as Vector2).lerp(NORTE[1], rng.randf())
		_tuft(p + Vector2(0.0, rng.randf_range(0.15, 0.4)), rng.randf_range(0.1, 0.3), rng)
	for i in 12:
		_tuft(OESTE[0].lerp(OESTE[1], rng.randf()) + Vector2(rng.randf_range(0.2, 0.45), 0.0), rng.randf_range(0.15, 0.4), rng)

## the flower is the game's to take away; hidden ones count once a game (id "almacen_monjas")
func _azafran() -> void:
	var flower: Node3D = preload("res://scripts/pickups.gd").saffron_mesh()
	flower.position = MapData.at(AZAFRAN, ALTO_M)
	add_child(flower)
	saffron_spot = AZAFRAN
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "almacen_monjas", "hidden": true})

func _planta(p: Vector2, turn: float) -> float:
	var y := _h(p) + ALTO_M
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	return y

## a pallet and what is on it; about 1.2 x 1 m
func _pale(p: Vector2, turn: float, kind: String) -> void:
	_planta(p, turn)
	for z: float in [-0.46, -0.05, 0.36]:
		box(-0.6, 0.0, z, 1.2, 0.09, 0.1, 0x9b7a50)
	for k in 5:
		box(-0.6 + k * 0.265, 0.09, -0.5, 0.14, 0.03, 1.0, 0xb08d5f)
	var tall := 1.1
	match kind:
		"hueco":                             # hollow brick in courses, each with the dark of its holes
			for k in 5:
				var o := 0.02 * (k % 2)
				box(-0.56 + o, 0.12 + k * 0.2, -0.46, 1.1, 0.19, 0.92, [0xbd6a43, 0xb4623d, 0xc4734b][k % 3])
				for s: float in [-0.47, 0.46]:
					for j in 5:
						box(-0.5 + o + j * 0.215, 0.17 + k * 0.2, s, 0.14, 0.09, 0.012, 0x6e3a26)
		"bloque":
			for k in 4:
				box(-0.58, 0.12 + k * 0.21, -0.48, 1.16, 0.2, 0.96, 0xa9a59b if k % 2 else 0x9f9b91)
				for j in 3:
					box(-0.4 + j * 0.39 - 0.01, 0.12 + k * 0.21, -0.485, 0.012, 0.2, 0.97, 0x7f7b72)
			tall = 0.96
		"teja":
			for k in 3:
				for j in 6:
					bar(Vector3(-0.47 + j * 0.19, 0.29 + k * 0.33, -0.46), Vector3(-0.47 + j * 0.19, 0.29 + k * 0.33, 0.46), 0.165, 0.3, 0xc06f46 if (j + k) % 2 else 0xb0603a)
			tall = 1.12
		"sacos":
			for k in 5:
				for j in 3:
					box(-0.57 + j * 0.385, 0.12 + k * 0.145, -0.47 + 0.03 * (k % 2), 0.37, 0.135, 0.9, 0xcfc8b6 if (j + k) % 2 else 0xb9bcb8)
			tall = 0.85
		"caja":                              # boxes of tile under their film
			box(-0.55, 0.12, -0.45, 1.1, 0.78, 0.9, 0xe3ded2)
			for k in 3:
				box(-0.555, 0.31 + k * 0.2, -0.455, 1.11, 0.014, 0.91, 0xb9b09c)
			for x: float in [-0.25, 0.22]:
				box(x, 0.12, -0.46, 0.03, 0.79, 0.92, 0x3c6fa0)
			tall = 0.9
	solid(_xf * Vector3(0, tall / 2.0, 0), Vector3(1.2, tall, 1.0), turn)
	stock.append([p, 0.62])
	home()

## a heap, never quite round
func _monton(p: Vector2, r: float, tall: float, key: String) -> void:
	home()
	pieces += 1
	var n := 14
	var rings: Array = []
	for q: Array in [[1.0, 0.02], [0.62, 0.5], [0.22, 0.93]]:
		var l: Array = []
		for i in n:
			var t := TAU * i / n
			var far := r * float(q[0]) * (1.0 + 0.09 * sin(t * 3.0 + p.y) + 0.05 * sin(t * 5.0 + p.x))
			var w := p + Vector2(cos(t), sin(t)) * far
			l.append(Vector3(w.x, lerpf(_h(w), _h(p), 1.0 - float(q[0])) + ALTO_M + tall * float(q[1]), w.y))
		rings.append(l)
	var tip := Vector3(p.x, _h(p) + ALTO_M + tall, p.y)
	for i in n:
		var j := (i + 1) % n
		for k in 2:
			_ladera(rings[k][i], rings[k][j], rings[k + 1][j], key)
			_ladera(rings[k][i], rings[k + 1][j], rings[k + 1][i], key)
		_ladera(rings[2][i], rings[2][j], tip, key)
	var hull := ConvexPolygonShape3D.new()
	var list := PackedVector3Array([tip])
	for l: Array in rings:
		for v: Vector3 in l:
			list.append(v)
	hull.points = list
	var cs := CollisionShape3D.new()
	cs.shape = hull
	_solids().add_child(cs)
	stock.append([p, r])

func _ladera(a: Vector3, b: Vector3, c: Vector3, key: String) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.y < 0.0:
		n = -n
	tri(a, b, c, key, n, [Vector2(a.x, a.z) / 1.7, Vector2(b.x, b.z) / 1.7, Vector2(c.x, c.z) / 1.7])

## a rubble skip: its two ends slope
func _cubeta(p: Vector2, turn: float, hex: int) -> void:
	_planta(p, turn)
	var w := 0.85
	for s: float in [-1.0, 1.0]:
		var z := w * s
		quad(Vector3(-1.05, 0.08, z), Vector3(1.05, 0.08, z), Vector3(1.6, 1.2, z), Vector3(-1.6, 1.2, z), hex, Vector3(0, 0, s))
		quad(Vector3(-1.05, 0.12, z * 0.95), Vector3(1.05, 0.12, z * 0.95), Vector3(1.55, 1.2, z * 0.95), Vector3(-1.55, 1.2, z * 0.95), hex - 0x181410, Vector3(0, 0, -s))
		quad(Vector3(1.05 * s, 0.08, -w), Vector3(1.05 * s, 0.08, w), Vector3(1.6 * s, 1.2, w), Vector3(1.6 * s, 1.2, -w), hex, Vector3(s, -0.45, 0).normalized())
		quad(Vector3(1.0 * s, 0.12, -w), Vector3(1.0 * s, 0.12, w), Vector3(1.54 * s, 1.2, w), Vector3(1.54 * s, 1.2, -w), hex - 0x181410, Vector3(-s, 0.45, 0).normalized())
		box(-1.64, 1.17, z - 0.04, 3.28, 0.07, 0.08, hex - 0x101010)
		box(1.6 * s - 0.04, 1.17, -w, 0.08, 0.07, 2.0 * w, hex - 0x101010)
		for x: float in [-0.7, 0.7]:
			box(x - 0.05, 0.1, z - 0.05, 0.1, 1.08, 0.1, hex - 0x101010)
	box(-1.05, 0.02, -w, 2.1, 0.12, 2.0 * w, hex - 0x181410)
	box(-1.2, 0.42, -w * 0.93, 2.4, 0.06, 1.86 * w, 0x9c8e7c)      # (rubble, half way up)
	for k in 9:
		cbox(Vector3(-0.95 + k * 0.235, 0.52 + 0.05 * sin(k * 2.3), 0.5 * sin(k * 1.9)), Vector3(0.24, 0.16, 0.2), 0xb4704f if k % 3 else 0xa8a298)
	solid(_xf * Vector3(0, 0.6, 0), Vector3(3.0, 1.24, 1.74), turn)
	stock.append([p, 1.65])
	home()
