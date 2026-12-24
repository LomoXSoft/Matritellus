extends "res://scripts/frentes_n4.gd"
## The forecourts of the old Madrid–Cádiz road between the Mercamona and the abandoned bus station, sixth place of the
## tour with Street View (the user, 23 Dec 2026: «Sigue»). From Street View (November 2024) and the IGN's aerial photo:
## where the game had fields up to the fronts, the worn asphalt before the supermarket and the shops, with its cars nose
## to the wall, the white wall and the grey gate between them, and the lamp with its red guard; across the road the bare
## earth before the Sala Cavernas, with a tipper trailer left there; and on both sides the kerbed beds with the big plane
## trees. The houses are casas_calles.gd's (ats_*), the hall cuevas.gd's: neither is touched.
## Two nodes, one each side: matojos.gd clears the dry plants and the avenue's small trees from the box of each.

const LADOS := ["oeste", "este"]
const AXIS_A := Vector2(853.2, 458.3)            # the middle of the road here, northwards from the track's mouth
const AXIS_B := Vector2(877.0, 335.9)
const SUPER := [Vector2(846.2, 411.5), Vector2(849.2, 388.0)]            # the supermarket's front, its left end first
const SHOP_S := Vector2(845.1, 372.4)            # the shop's near corner, set back from the wall
const WALL_N := Vector2(851.08, 372.9)           # where the white wall turns in to it
const HALL := [Vector2(898.35, 399.28), Vector2(-0.23202, 0.97272), Vector2(-0.97272, -0.23202)]      # (cuevas.gd's frame)
const Rotulo := preload("res://scripts/rotulo_super.gd")       # the lettering of "Super Family"
const DOOR := 7.58                               # the middle of the supermarket's way in, along its front (casas_calles.gd: gar .32)
const TOP := 0.105                               # the west's asphalt, clear over casas.gd's own forecourts (0.04)
const NOSE := [["super", 1.75], ["super", 14.6], ["super", 18.2], ["super", 21.9], ["super", 26.0], ["super", 29.4], ["shop", 4.2], ["shop", 7.6], ["shop", 14.4]]
const LANES := [[63.5, 9.6, true], [21.5, 6.3, false], [30.0, -6.3, false]]      # the lamps: [along, out, with the red guard]
const PLANES := {"oeste": [[12.3, 6.3, 1.5], [33.0, 6.3, 1.25], [106.6, 9.3, 1.3], [111.2, 9.4, 1.5]], "este": [[41.8, -6.35, 1.45], [47.6, -6.3, 1.3], [53.0, -6.35, 1.5]]}

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in LADOS:
		var place = load("res://scripts/explanadas_n4.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `s` metres along this stretch northwards, `d` metres out from its middle (+ west, - east)
static func rd(s: float, d: float) -> Vector2:
	var u := (AXIS_B - AXIS_A).normalized()
	return AXIS_A + u * s + Vector2(u.y, -u.x) * d

static func hall(x: float, z: float) -> Vector2:
	return (HALL[0] as Vector2) + (HALL[1] as Vector2) * x + (HALL[2] as Vector2) * z

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "ExplanadasN4_" + which
	what = "the forecourts of the old Madrid–Cádiz road by the Mercamona, " + which
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["asfalto_viejo"] = W._tmat(0xa39e96, "asphalt", 3.8)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	lane.append([AXIS_A, AXIS_B, 5.5])
	if parte == "oeste":
		_ground_west()
	else:
		_ground_east()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	if parte == "oeste":
		_bed(9.5, 44.0, 1.0, TOP)
		_island()
		_wall_and_gate()
		_super_family()
		_edge_weeds()
	else:
		_bed(10.0, 57.0, -1.0, 0.02)
		_trailer(rd(48.5, -12.2))
	home()
	_commit()
	for l: Array in LANES:
		if (float(l[1]) > 0.0) == (parte == "oeste"):
			_lamp(rd(l[0], l[1]))
			if l[2]:
				_guard(rd(l[0], l[1]))
				_commit()          # (or the next lamp's mast would take it along)
	home()
	_commit()
	for q: Array in PLANES[parte]:
		var p := rd(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], float(q[0])])
	W.add_trees(trees_put)

# ---------------- the ground ----------------
func _ground_west() -> void:
	# up from the edge of the road in the first metre, then flat over what casas.gd laid before each house
	var edge: Array = []
	for i in 23:
		edge.append(8.0 + i * 5.0)
	home()
	for i in range(1, edge.size()):
		# (its last strip runs on under the flat: with the two edge to edge a slit showed the pavement below)
		for r: Array in [[5.58, 0.015, 5.8, TOP - 0.012], [5.8, TOP - 0.012, 6.7, TOP - 0.012]]:
			var a := MapData.at(rd(edge[i - 1], r[0]), r[1])
			var b := MapData.at(rd(edge[i], r[0]), r[1])
			var c := MapData.at(rd(edge[i], r[2]), r[3])
			var d := MapData.at(rd(edge[i - 1], r[2]), r[3])
			tri(a, b, c, "asfalto_viejo", Vector3.UP)
			tri(a, c, d, "asfalto_viejo", Vector3.UP)
	var poly: Array = []
	for s: float in edge:
		poly.append(rd(s, 5.9))
	poly += [Vector2(851.5, 337.6), Vector2(848.5, 352.9), SHOP_S, WALL_N, SUPER[1], SUPER[0], Vector2(837.3, 410.45), Vector2(838.0, 412.8), Vector2(836.7, 420.5), Vector2(834.0, 420.0), Vector2(828.6, 445.4)]
	_lay(poly, "asfalto_viejo", TOP)
	_no_furniture(ccw([rd(14.0, 5.58), rd(106.0, 5.58), Vector2(853.0, 354.0), SHOP_S, WALL_N, SUPER[1], SUPER[0], Vector2(836.7, 420.5), Vector2(829.6, 440.0)]))
	_shelf([Vector2(828.6, 445.4), Vector2(834.0, 420.0)], Vector2(-0.98, -0.2))
	_shelf([rd(8.0, 8.0), Vector2(828.6, 445.4)], Vector2(-0.19, 0.98))

func _ground_east() -> void:
	# from the abandoned station's earth (frentes_n4.gd) up to the Mercamona's slabs (mercamona.gd)
	var line: Array = []
	for i in 13:
		line.append(rd(8.0 + i * 5.26, -5.58))
	var far: Array = [Vector2(873.1, 389.66), Vector2(888.9, 392.6), Vector2(894.0, 394.6), hall(0.3, 1.2), hall(43.0, 1.2), hall(43.2, 8.7), hall(69.6, 8.7), Vector2(872.8, 466.0), at(230.0, -7.75), rd(0.0, -7.75), rd(8.0, -7.75)]
	_lay(line + far, "tierra_n4", 0.02)
	_no_furniture(ccw([rd(14.0, -5.58), rd(70.0, -5.58), Vector2(888.0, 392.0), hall(0.3, 1.4), hall(43.0, 1.4), hall(43.2, 8.9), hall(62.0, 8.9), rd(14.0, -20.0)]))
	_shelf([Vector2(888.9, 392.6), Vector2(894.0, 394.6), hall(0.3, 1.2)], Vector2(0.65, -0.75))
	_shelf([hall(0.3, 1.2), hall(43.0, 1.2)], Vector2(0.97, 0.23))

## a kerbed bed of earth along the road and the concrete walk behind it
func _bed(s0: float, s1: float, side: float, lift: float) -> void:
	home()
	pieces += 1
	var n := roundi((s1 - s0) / 4.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 97 + int(side)
	for i in n:
		var a := lerpf(s0, s1, float(i) / n)
		var b := lerpf(s0, s1, float(i + 1) / n)
		for d: float in [5.72, 7.02]:
			var p := MapData.at(rd(a, d * side), 0.045)
			var q := MapData.at(rd(b, d * side), 0.045)
			bar(p, q, 0.15, 0.2, 0xb9b3a7)
		for r: Array in [[5.78, 6.96, lift + 0.05, "arcen"], [7.08, 8.85, lift + 0.03, "cemento_viejo"]]:
			var c := [rd(a, float(r[0]) * side), rd(b, float(r[0]) * side), rd(b, float(r[1]) * side), rd(a, float(r[1]) * side)]
			tri(MapData.at(c[0], r[2]), MapData.at(c[1], r[2]), MapData.at(c[2], r[2]), r[3], Vector3.UP)
			tri(MapData.at(c[0], r[2]), MapData.at(c[2], r[2]), MapData.at(c[3], r[2]), r[3], Vector3.UP)
	for s: float in [s0, s1]:
		bar(MapData.at(rd(s, 5.65 * side), 0.045), MapData.at(rd(s, 7.09 * side), 0.045), 0.15, 0.19, 0xb4aea2)
	var t := s0 + 0.6
	while t < s1 - 0.4:
		_tuft(rd(t, rng.randf_range(5.95, 6.8) * side), rng.randf_range(0.12, 0.38), rng)
		t += rng.randf_range(0.5, 1.7)

# ---------------- the west side ----------------
## the kerbed island at the mouth of the service lane, with its two plane trees and their bushes
func _island() -> void:
	home()
	var ring: Array = []
	for i in 14:
		var a := i * TAU / 14.0
		ring.append(rd(109.0 + cos(a) * 5.2, 9.35 + sin(a) * 1.5))
	var mid := MapData.at(rd(109.0, 9.35), TOP + 0.09)
	for i in 14:
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % 14]
		bar(MapData.at(p, TOP + 0.03), MapData.at(q, TOP + 0.03), 0.15, 0.22, 0xb9b3a7)
		tri(mid, MapData.at(p, TOP + 0.09), MapData.at(q, TOP + 0.09), "arcen", Vector3.UP)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1112
	for k in 7:
		var p := rd(105.4 + k * 1.2, 9.35 + rng.randf_range(-0.5, 0.5))
		var r := rng.randf_range(0.35, 0.6)
		ball(MapData.at(p, TOP + 0.1 + r * 0.5), r, [0x7d8a45, 0x9a8f4a, 0x66783c][k % 3], 0.75, 8, 5)

func _wall_and_gate() -> void:
	var a: Vector2 = SUPER[1]
	var ln := face(a, WALL_N)
	var y := _span(a, WALL_N)
	var lo := y.x - 0.4
	var top := y.y + 2.45
	for q: Array in [[0.0, 6.9], [11.9, ln]]:
		box(q[0], lo, -0.24, float(q[1]) - float(q[0]), top - lo, 0.24, "blanco")
		box(float(q[0]) - 0.02, top, -0.28, float(q[1]) - float(q[0]) + 0.04, 0.07, 0.32, 0xc9c5bb)
	box(6.9, y.x - 0.05, -0.15, 5.0, top - y.x - 0.1, 0.06, 0x8f979c)          # the two grey leaves
	for k in 20:
		box(7.0 + k * 0.25, y.x + 0.08, -0.09, 0.05, top - y.x - 0.35, 0.025, 0xa3abb0)
	for yy: float in [y.x + 0.02, y.x + 1.2, top - 0.27]:
		box(6.92, yy, -0.092, 4.96, 0.08, 0.045, 0x7d858a)
	box(9.37, y.x, -0.094, 0.06, top - y.x - 0.2, 0.06, 0x6a7277)
	box(9.55, y.x + 1.0, -0.06, 0.12, 0.18, 0.05, 0x3a3d40)
	solid(_xf * Vector3(ln / 2.0, (lo + top) / 2.0, -0.12), Vector3(ln, top - lo + 1.0, 0.26), _xf.basis.get_euler().y)
	runs.append([a, WALL_N])
	var side := face(WALL_N, SHOP_S)
	box(0.0, lo, -0.24, side, top - lo, 0.24, "blanco")
	box(-0.02, top + 0.002, -0.28, side + 0.04, 0.07, 0.32, 0xc9c5bb)
	solid(_xf * Vector3(side / 2.0, (lo + top) / 2.0, -0.12), Vector3(side, top - lo + 1.0, 0.26), _xf.basis.get_euler().y)
	runs.append([WALL_N, SHOP_S])
	home()

## The supermarket's front (the user, 24 Dec 2026: «Me falta al supermercado ponerle un logo, quizás Super Family», with
## two pictures of it): the red board with its white letters standing out, the yellow dot, the little red sign with the
## trolley at the far corner, the joints of the concrete panels and the shop seen through its way in. casas_calles.gd
## leaves the hole ("k=hueco") and draws the wall and the window beside it.
func _super_family() -> void:
	_mats["super_blanco"] = _lit(0xf8f8f4, 0.3)
	_mats["super_rojo"] = _lit(0xcf2233, 0.2)
	_mats["super_punto"] = _lit(0xf5b41e, 0.3)
	_mats["super_techo"] = _lit(0xfff6e2, 0.9)
	_mats["super_fondo"] = _lit(0xe9e2d4, 0.25)
	var ln := face(SUPER[0], SUPER[1])
	var u := ((SUPER[1] as Vector2) - (SUPER[0] as Vector2)).normalized()
	var y := _span((SUPER[0] as Vector2) + u * (DOOR - 2.0), (SUPER[0] as Vector2) + u * (DOOR + 2.0)).y
	# the joints between the panels
	for x: float in [1.7, DOOR - 2.25, DOOR + 2.25, 14.2, 18.6]:
		box(x, y - 0.5, 0.004, 0.025, 7.2, 0.008, 0x9a978f)
	for h: float in [3.95, 6.15]:
		box(0.05, y + h, 0.014, ln - 0.1, 0.025, 0.008, 0x9a978f)
	# the board and its words
	var x0 := DOOR - 3.85
	var yb := y + 3.86
	box(x0, yb, 0.03, 7.7, 1.2, 0.09, "super_rojo")
	var k := 0.86
	var all := (float(Rotulo.WIDE[0]) + float(Rotulo.WIDE[1]) + 0.34) * k
	var base := _xf
	_word(Rotulo.SUPER, Vector3(DOOR - all / 2.0, yb + 0.25, 0.12), k, 0.11, "super_blanco")
	_word(Rotulo.FAMILY, Vector3(DOOR - all / 2.0 + (float(Rotulo.WIDE[0]) + 0.34) * k, yb + 0.25, 0.12), k, 0.11, "super_blanco")
	# the box of the shutter over the way in, with a lamp at each end
	box(DOOR - 2.08, y + 2.52, 0.02, 4.16, 1.08, 0.13, 0xe9e8e3)
	box(DOOR - 2.12, y + 3.6, 0.0, 4.24, 0.05, 0.19, 0xc9c6be)
	for x: float in [DOOR - 2.0, DOOR + 1.88]:
		box(x, y + 3.67, 0.02, 0.12, 0.1, 0.3, 0x55585c)
		box(x - 0.06, y + 3.6, 0.3, 0.24, 0.14, 0.14, 0x3d4044)
	_shop_inside(y)
	# the trolley sign, square to the wall at the far corner
	var bx := ln - 0.75
	box(bx + 0.02, y + 6.05, 0.0, 0.05, 0.06, 0.3, 0x55585c)
	box(bx + 0.02, y + 6.75, 0.0, 0.05, 0.06, 0.3, 0x55585c)
	box(bx, y + 5.8, 0.28, 0.09, 1.25, 1.25, "super_rojo")
	for side: float in [-1.0, 1.0]:
		_xf = base * Transform3D(Basis(Vector3(0, 0, -side), Vector3.UP, Vector3(side, 0, 0)), Vector3(bx + 0.045 + side * 0.045, y + 5.8, 0.905))
		_trolley()
	_xf = base
	home()

func _lit(hex: int, how: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(hex)
	m.roughness = 0.8
	m.emission_enabled = true
	m.emission = Parts.col(hex)
	m.emission_energy_multiplier = how
	return m

## a word of rotulo_super.gd standing `deep` out of the plane it is given on, `k` metres to a capital
func _word(letters: Array, o: Vector3, k: float, deep: float, key) -> void:
	pieces += 1
	for l: Array in letters:
		var kk = "super_punto" if l[0] else key
		var t := PackedFloat32Array(l[2])
		for i in range(0, t.size(), 6):
			tri(o + Vector3(t[i] * k, t[i + 1] * k, deep), o + Vector3(t[i + 2] * k, t[i + 3] * k, deep), o + Vector3(t[i + 4] * k, t[i + 5] * k, deep), kk, Vector3.BACK)
		if deep < 0.02:
			continue
		for n in (l[1] as Array).size():
			var r := PackedFloat32Array(l[1][n])
			var m := r.size() / 2
			var turn := 0.0
			for i in m:
				var j := (i + 1) % m
				turn += r[i * 2] * r[j * 2 + 1] - r[j * 2] * r[i * 2 + 1]
			var way := (1.0 if turn > 0.0 else -1.0) * (1.0 if n == 0 else -1.0)
			for i in m:
				var j := (i + 1) % m
				var a := Vector3(r[i * 2] * k, r[i * 2 + 1] * k, 0.0)
				var b := Vector3(r[j * 2] * k, r[j * 2 + 1] * k, 0.0)
				var e := b - a
				quad(o + a, o + b, o + b + Vector3(0, 0, deep), o + a + Vector3(0, 0, deep), 0xd9a01c if l[0] else 0xcfccc6, Vector3(e.y, -e.x, 0.0).normalized() * way)

## the sign's trolley, drawn on the plane of the frame round its middle, 1.25 m high
func _trolley() -> void:
	var z := 0.012
	quad(Vector3(-0.42, 0.98, z), Vector3(0.48, 0.98, z), Vector3(0.36, 0.45, z), Vector3(-0.28, 0.45, z), "super_blanco", Vector3.BACK)
	bar(Vector3(-0.42, 0.97, 0.01), Vector3(-0.55, 1.08, 0.01), 0.05, 0.012, 0xf4f4f0)
	bar(Vector3(-0.27, 0.45, 0.01), Vector3(-0.2, 0.32, 0.01), 0.045, 0.012, 0xf4f4f0)
	bar(Vector3(-0.2, 0.32, 0.01), Vector3(0.36, 0.32, 0.01), 0.045, 0.012, 0xf4f4f0)
	for x: float in [-0.13, 0.29]:
		var ring_pts: Array = []
		for i in 10:
			ring_pts.append(Vector3(x + cos(i * TAU / 10.0) * 0.075, 0.2 + sin(i * TAU / 10.0) * 0.075, z))
		for i in range(1, 9):
			tri(ring_pts[0], ring_pts[i], ring_pts[i + 1], "super_blanco", Vector3.BACK)
	_word(Rotulo.SUPER, Vector3(-0.27, 0.77, z), 0.17, 0.008, 0xcf2233)
	_word(Rotulo.FAMILY, Vector3(-0.25, 0.54, z), 0.16, 0.008, 0xcf2233)

## what is seen through the way in: the tills' end of the shop, 1.6 m of it, behind its glass doors' frame
func _shop_inside(y: float) -> void:
	var a := DOOR - 1.99
	var w := 3.98
	box(a + 0.012, y - 0.5, -1.59, w - 0.024, 0.56, 1.74, 0xb9b3a7)
	box(a, y + 0.03, -1.62, w, 2.55, 0.04, "super_fondo")
	box(a, y + 0.03, -1.6, 0.04, 2.55, 1.52, "super_fondo")
	box(a + w - 0.04, y + 0.03, -1.6, 0.04, 2.55, 1.52, "super_fondo")
	box(a + 0.01, y + 2.6, -1.59, w - 0.02, 0.04, 1.6, "super_techo")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	var goods := [0xd8452e, 0xf0b429, 0x3f8f4f, 0x2f6fa8, 0xe9e4d8, 0xc65a8a, 0x7a4a2c]
	# the shelves: along the back, and one behind each pane
	for r: Array in [[a + 0.1, w - 0.2, -1.5, 0.32, 5], [a + 0.08, 1.02, -0.62, 0.34, 4], [a + w - 1.1, 1.02, -0.62, 0.34, 4]]:
		for n in int(r[4]):
			var h := y + 0.12 + n * 0.44
			box(r[0], h, r[2], r[1], 0.035, r[3], 0x9c2a2a)
			var x := float(r[0]) + 0.05
			while x < float(r[0]) + float(r[1]) - 0.2:
				var ww := rng.randf_range(0.14, 0.3)
				if rng.randf() < 0.88:
					box(x, h + 0.035, float(r[2]) + 0.04, ww - 0.03, rng.randf_range(0.16, 0.36), float(r[3]) - 0.08, goods[rng.randi() % goods.size()])
				x += ww
	# sacks of earth stacked inside the left pane, plants inside the right one
	for n in 4:
		for i in 2:
			box(a + 0.1 + i * 0.5, y + 0.05 + n * 0.15, -0.25, 0.47, 0.135, 0.16, [0x4f7a3a, 0xe0d8c4][(n + i) % 2])
	for i in 3:
		drum(Vector3(a + w - 0.95 + i * 0.32, y + 0.03, -0.17), 0.08, 0.1, 0.2, 0xb0603c, 8)
		ball(Vector3(a + w - 0.95 + i * 0.32, y + 0.36, -0.17), 0.14, [0x4f7a3a, 0xb8323c, 0x5d8a45][i], 1.0, 7, 5)
	# the frame: the sliding leaves stand open in the middle
	for x: float in [a, a + 1.15, a + w - 1.21, a + w - 0.06]:
		box(x, y + 0.03, -0.06, 0.06, 2.45, 0.07, 0x3a3e42)
	box(a, y + 2.1, -0.055, w, 0.07, 0.06, 0x3a3e42)
	box(a, y + 2.44, -0.055, w, 0.1, 0.06, 0x3a3e42)
	for q: Array in [[a + 0.2, 1.45, 0xf4f2ea], [a + 0.55, 1.3, 0xe6c84a], [a + w - 1.0, 1.5, 0xf4f2ea], [a + w - 0.6, 1.35, 0xd8e2ea]]:
		box(q[0], y + float(q[1]), -0.04, 0.22, 0.3, 0.012, q[2])          # papers stuck on the glass
	var mid := _xf * Vector3(DOOR, y + 1.3, -0.35)
	solid(mid, Vector3(w, 2.8, 0.7), _xf.basis.get_euler().y)

## the red tubes round the foot of the lamp, so that nobody parks against it
func _guard(p: Vector2) -> void:
	var y := _h(p) + TOP
	var u := (AXIS_B - AXIS_A).normalized()
	_xf = Transform3D(Basis(Vector3.UP, -atan2(u.y, u.x)), Vector3(p.x, y, p.y))
	drum(Vector3(0, -0.05, 0), 0.62, 0.55, 0.28, 0xb5aea0, 10)
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.6, 0.6]:
			drum(Vector3(x, -0.1, z), 0.035, 0.035, 0.95, 0xc23a2c, 7)
	for s: float in [-0.6, 0.6]:
		bar(Vector3(-0.6, 0.82, s), Vector3(0.6, 0.82, s), 0.06, 0.06, 0xc23a2c)
		bar(Vector3(s, 0.8, -0.6), Vector3(s, 0.8, 0.6), 0.06, 0.06, 0xb83528)
	home()
	solid(Vector3(p.x, y + 0.4, p.y), Vector3(1.25, 0.9, 1.25), -atan2(u.y, u.x))

func _edge_weeds() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 834
	var a := Vector2(828.4, 445.4)
	var b := Vector2(833.7, 420.6)
	for i in 34:
		_tuft(a.lerp(b, rng.randf()) + Vector2(rng.randf_range(-0.7, 0.3), 0.0), rng.randf_range(0.2, 0.6), rng)

# ---------------- the east side ----------------
## a wheel lying across the trailer: `x` along it, `z` out from its middle
func _wheel(base: Transform3D, x: float, z: float) -> void:
	_xf = base * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x, 0.52, z - 0.15))
	drum(Vector3.ZERO, 0.52, 0.52, 0.3, 0x232325, 14)
	drum(Vector3(0, -0.012, 0), 0.27, 0.27, 0.324, 0xb4b8ba, 10)
	_xf = base

## a tipper trailer without its tractor, standing on its legs; no maker's nor haulier's name on it
func _trailer(p: Vector2) -> void:
	var u := (AXIS_B - AXIS_A).normalized()
	var y := MapData.height(p) + 0.03
	var base := Transform3D(Basis(Vector3.UP, -atan2(u.y, u.x)), Vector3(p.x, y, p.y))
	_xf = base
	box(-4.6, 1.02, -0.5, 9.4, 0.2, 1.0, 0x3a3d42)
	box(-4.7, 1.24, -1.22, 9.4, 1.75, 2.44, 0xaeb3b7)
	box(-4.78, 2.98, -1.28, 9.56, 0.12, 2.56, 0x7f868b)
	box(-4.6, 3.05, -1.1, 9.2, 0.09, 2.2, 0x3f5a6e)          # its sheet, rolled out
	for k in 12:
		for z: float in [-1.27, 1.22]:
			box(-4.6 + k * 0.82, 1.26, z, 0.09, 1.72, 0.05, 0x969ca1)
	for z: float in [-1.285, 1.265]:
		box(-4.7, 1.2, z, 9.4, 0.12, 0.02, 0x2f5f8a)
	box(-4.79, 1.3, -1.1, 0.06, 1.6, 2.2, 0x8a9196)
	for x: float in [-3.7, -2.45, -1.2]:
		for z: float in [-1.0, 1.0]:
			_wheel(base, x, z)
	for z: float in [-0.75, 0.75]:
		box(3.1, 0.06, z - 0.06, 0.12, 1.0, 0.12, 0x55595d)
		box(2.98, 0.0, z - 0.16, 0.36, 0.06, 0.32, 0x55595d)
	for z: float in [-1.05, 0.85]:
		box(-4.82, 1.02, z, 0.05, 0.14, 0.22, 0xb02a22)
	home()
	solid(Vector3(p.x, y + 1.6, p.y), Vector3(9.6, 3.2, 2.6), -atan2(u.y, u.x))
	feet.append(p)

# ---------------- the shoppers' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return parte == "oeste"

func makes() -> Array:
	return ["panda", "panda", "panda", "cuatrolatas", "cuatrolatas", "z15", "tunero", "julietta"]

func bays() -> int:
	return NOSE.size()

func wanted(hour: float) -> int:
	return 6 if hour >= 9.0 and hour < 21.0 else 2

func bay(i: int, kind: String) -> Array:
	var a: Vector2 = SUPER[0]
	var b: Vector2 = SUPER[1]
	if NOSE[i][0] == "shop":
		a = SHOP_S
		b = Vector2(848.5, 352.9)
	var u := (b - a).normalized()
	var out := Vector2(-u.y, u.x)
	if out.dot(rd(60.0, 0.0) - a) < 0.0:
		out = -out
	return [a + u * float(NOSE[i][1]) + out * (1.0 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-out.x, -out.y)]
