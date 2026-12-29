extends "res://scripts/prolongacion.gd"
## The south end of the Calle de la Rosa del Azafrán (first place of the second tour with Street View; the user, 25 Dec
## 2026: «Puedes seguir»). The map's road stops at (258, 737) in a bare field; the real one goes on some sixty metres
## more, between the big nave and a walled plot, and turns into a dirt track. From Street View (November 2024) and the
## IGN's aerial photo:
##   calle   the street laid on (driven on, but no road of the map: no traffic takes it), its east pavement and lamps, the
##           concrete before the gates, the dirt track round the nave and the gravel way to the park
##   finca   on the west: the thick row of trees, the wire fence, the grey wall of panels with its sheet gate, the poles
##   nave    on the east: the nave's fronts over the map's own blocks (their collision stays), and the plot with its trees
## The orchard's gateway (rza_cancela, Texturas's until 25 Dec 2026) is built here too; the name painted on it is left out.

const PARTES_RS := ["calle", "finca", "nave"]
const EJE := [Vector2(258.0, 737.0), Vector2(247.1, 762.8)]
const PISTA := [Vector2(238.3, 796.4), Vector2(240.7, 803.8), Vector2(248.6, 816.6), Vector2(249.0, 821.0), Vector2(244.4, 837.4), Vector2(241.0, 860.0), Vector2(236.5, 884.0), Vector2(231.0, 906.0)]
const GRAVA := [Vector2(262.2, 712.4), Vector2(240.0, 705.6), Vector2(214.0, 697.4), Vector2(191.0, 690.2), Vector2(177.0, 686.4)]        # the gravel way to the park
const MEDIO := 3.75
const PANEL_GRIS := [Vector2(235.2, 783.0), Vector2(242.0, 761.3)]           # the panels, seen from the street (a: the south end)
const PUERTA := [Vector2(231.9, 794.6), Vector2(235.2, 783.0)]
const CERCA_F := [[Vector2(242.0, 761.3), Vector2(195.0, 745.6)], [Vector2(195.0, 745.6), Vector2(185.4, 742.6)], [Vector2(185.4, 742.6), Vector2(180.0, 766.0)],
	[Vector2(180.0, 766.0), Vector2(191.5, 781.5)], [Vector2(191.5, 781.5), Vector2(211.6, 790.4)], [Vector2(226.2, 794.7), Vector2(231.9, 796.4)], [Vector2(231.9, 796.4), Vector2(231.9, 794.6)]]
const PORTADA := [Vector2(254.6, 731.4), Vector2(256.3, 727.1)]           # the orchard's gateway (rza_cancela's own front; a: the south end)
const ALAMBRE := [[Vector2(255.6, 726.7), Vector2(240.0, 718.6)], [Vector2(240.0, 718.6), Vector2(221.6, 711.6)], [Vector2(251.0, 735.0), Vector2(253.8, 731.5)]]
## the nave's blocks as the map has them, from the north corner of its front round to the left as seen from outside
const N0 := Vector2(302.3, 793.64)
const N1 := Vector2(248.28, 768.71)
const N2 := Vector2(243.04, 789.51)
const N3 := Vector2(295.29, 812.36)
const RESTO := [Vector2(243.04, 789.51), Vector2(243.62, 801.91), Vector2(253.57, 817.59), Vector2(247.65, 837.8), Vector2(281.85, 852.34)]
const TECHO_E := [Vector2(355.64, 851.36), Vector2(344.62, 879.02), Vector2(281.85, 852.34), Vector2(295.29, 812.36), Vector2(348.1, 834.23), Vector2(343.08, 846.48)]
const TECHO_MAPA := -12.91               # the map's flat roof under the new one
const HUERTA := [[231.0, 725.0, 1.1], [224.6, 737.4, 1.25], [216.6, 744.0, 1.0], [227.4, 716.6, 0.95], [247.4, 728.6, 0.9], [238.6, 727.6, 0.8],
	[203.0, 755.5, 1.0], [208.6, 758.0, 0.9], [220.0, 760.0, 0.85], [184.6, 774.0, 0.9]]
const SOLAR := [[268.4, 754.6, 0, 1.0], [272.6, 757.6, 0, 0.8], [277.2, 760.6, 0, 1.15], [276.0, 768.4, 0, 1.1], [282.8, 771.4, 0, 1.25], [288.6, 774.6, 0, 1.1], [262.0, 770.6, 2, 0.62]]
const AZUL_P := 0x5f8fc0
const AZUL_J := 0x3a5f8c

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_RS:
		var place = load("res://scripts/rosa_sur.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `s` metres on from the end of the map's road, `d` out of its middle (+ east)
static func en(s: float, d := 0.0) -> Vector2:
	var a: Vector2 = EJE[0]
	var u: Vector2 = (EJE[1] - a).normalized()
	return a + u * s + Vector2(u.y, -u.x) * d

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "RosaSur_" + which
	what = "the south end of the Calle de la Rosa del Azafrán, " + which
	set_meta("weeds_by_ring", true)          # (matojos.gd: the plots keep their dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["grava"] = W._tmat(0xaaa69c, "tierra", 1.7)
	_mats["calzada"] = W._tmat(0x77727a, "asphalt", 3.0)          # (the streets' own: world.gd's "asphalt to the kerbs")
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["bloque_pardo"] = _glow(_blocks(Color(0.98, 0.86, 0.78)), 0.08)
	_mats["chapa_ocre"] = _sheets(Color(1.42, 1.36, 1.14))
	_mats["chapa_gris"] = _sheets(Color(0.8, 0.86, 0.93))
	_mats["chapa_techo"] = _sheets(Color(0.86, 0.94, 1.02))
	var net := StandardMaterial3D.new()
	net.albedo_color = Color(0.5, 0.46, 0.42, 0.3)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["malla"] = net
	lane = [[EJE[0], EJE[1], MEDIO]]
	if parte == "calle":
		_suelo_calle()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	if parte == "calle":
		for p: Vector2 in [en(2.2, MEDIO + 0.62), en(25.6, MEDIO + 0.62)]:
			_lamp(p)
			home()
			_commit()
	W.add_trees(trees_put)

# ---------------- the ground ----------------
## a band of the map along a line, `half` to each side of it
static func _banda(line: Array, half: float) -> Array:
	var l: Array = []
	var r: Array = []
	for i in line.size():
		var u: Vector2 = ((line[mini(i + 1, line.size() - 1)] as Vector2) - line[maxi(i - 1, 0)]).normalized()
		l.append((line[i] as Vector2) + Vector2(u.y, -u.x) * half)
		r.push_front((line[i] as Vector2) - Vector2(u.y, -u.x) * half)
	return l + r

func _suelo_calle() -> void:
	var road := [en(-0.25, -MEDIO), en(-0.25, MEDIO), en(28.0, MEDIO), en(28.0, -MEDIO)]
	_lay(road, "calzada", 0.012)
	_no_furniture(ccw(road))
	var hard := [en(28.0, -MEDIO), en(28.0, MEDIO), Vector2(248.1, 768.7), Vector2(242.9, 789.5), Vector2(243.3, 796.4), Vector2(232.0, 796.4), Vector2(235.3, 783.0), Vector2(242.1, 761.4)]
	_lay(hard, "cemento_viejo", 0.012)
	_no_furniture(ccw(hard))
	var track := _banda(PISTA, 1.9)
	_lay(track, "tierra_n4", 0.012)
	_no_furniture(ccw(track))
	var way := _banda(GRAVA, 1.9)
	_lay(way, "grava", 0.012)
	_no_furniture(ccw(way))
	_anden(PackedVector2Array([en(0.35, MEDIO), en(0.35, MEDIO + 1.7), en(26.6, MEDIO + 1.7), en(27.4, MEDIO + 0.9), en(27.4, MEDIO)]), ALZA, "losas")

func _obra_calle() -> void:
	home()
	# the west kerb, low, and the leaves and weeds along it
	for i in 9:
		bar(MapData.at(en(0.2 + i * 3.0, -MEDIO - 0.08), 0.0), MapData.at(en(3.2 + i * 3.0, -MEDIO - 0.08), 0.0), 0.16, 0.2, 0xb4aea2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 262
	for i in 60:
		_tuft(en(rng.randf_range(0.4, 27.0), -MEDIO - rng.randf_range(0.3, 2.6)), rng.randf_range(0.15, 0.5), rng)
	for i in 170:                                  # the plot behind the pavement, waist high near it
		var d := MEDIO + 1.9 + rng.randf() * rng.randf() * 12.0
		_tuft(en(rng.randf_range(-6.0, 26.0), d), rng.randf_range(0.25, 0.7), rng)
	for i in 70:                                   # both sides of the track
		var k := rng.randi_range(0, PISTA.size() - 2)
		var u: Vector2 = (PISTA[k + 1] - PISTA[k]).normalized()
		_tuft((PISTA[k] as Vector2).lerp(PISTA[k + 1], rng.randf()) + Vector2(u.y, -u.x) * (2.2 + rng.randf() * 0.5) * (1.0 if i % 2 else -1.0), rng.randf_range(0.2, 0.6), rng)

# ---------------- the west side ----------------
func _obra_finca() -> void:
	home()
	# the trees, one against another, with their undergrowth
	for i in 8:
		var p := en(3.4 + i * 3.2, -MEDIO - 1.75 - 0.35 * sin(i * 2.1))
		trees_put.append([p.x, p.y, 0, 1.6 + 0.2 * sin(i * 1.7), i * 1.3])
	for i in 13:
		var q := en(2.6 + i * 1.95, -MEDIO - 1.7 - 0.5 * sin(i * 1.3))
		ball(MapData.at(q, 0.7 + 0.15 * sin(i * 2.3)), 1.15 + 0.2 * sin(i * 1.9), "arbusto", 1.15, 9, 5)
	for t: Array in HUERTA:
		trees_put.append([t[0], t[1], 0, t[2], t[0]])
	for w: Array in ALAMBRE:
		_alambre(w[0], w[1])
	_alambre(en(1.0, -MEDIO - 3.4), en(26.8, -MEDIO - 3.4))
	_portada()
	_paneles(PANEL_GRIS[0], PANEL_GRIS[1])
	for w: Array in CERCA_F:
		_tapia(w[0], w[1], 2.05, false, "bloque")
	# the gate of ribbed sheet between two dark posts
	var ln := face(PUERTA[0], PUERTA[1])
	var y := _span(PUERTA[0], PUERTA[1])
	for x: float in [0.0, ln - 0.3]:
		box(x, y.x - 0.4, -0.16, 0.3, y.y - y.x + 2.75, 0.32, 0x4a4f54)
	_gate(0.3, y.x + 0.03, ln - 0.6, y.y - y.x + 2.2, 0x9aa3a8)
	solid(_xf * Vector3(ln / 2.0, y.x + 1.2, 0.0), Vector3(ln, 3.2, 0.2), _xf.basis.get_euler().y)
	runs.append([PUERTA[0], PUERTA[1]])
	for p: Vector2 in [en(0.7, -MEDIO - 0.75), en(26.9, -MEDIO - 0.75), Vector2(240.2, 812.7), Vector2(236.0, 850.0), Vector2(228.4, 890.0)]:
		_pole(p)
	_wires()

## the white gateway with its blue foot, its wooden lintel, its roof of tiles and its gate of blue-grey panels
func _portada() -> void:
	var ln := face(PORTADA[0], PORTADA[1])
	var y := _span(PORTADA[0], PORTADA[1])
	var lo := y.x - 0.5
	var top := y.y + 2.55
	for q: Array in [[0.0, 0.62], [ln - 1.05, 1.05]]:
		box(q[0], lo, -0.8, q[1], top - lo, 0.8, 0xf1eee5)
		box(q[0] - 0.02, lo, -0.82, q[1] + 0.04, y.y + 0.8 - lo, 0.84, 0x2a5aa8)
	box(0.4, top - 0.3, -0.62, ln - 0.95, 0.24, 0.5, 0xa9793f)
	box(-0.06, top, -0.86, ln + 0.12, 0.1, 0.92, 0xe4ddcd)
	var x0 := 0.62
	var w := ln - 1.67
	var gy := y.x + 0.05
	var gt := top - 0.42
	box(x0, gy, -0.42, w, gt - gy, 0.06, 0x4d6475)
	var nx := 10
	var ny := 8
	for i in nx:
		for k in ny:
			box(x0 + 0.05 + (w - 0.1) * i / nx + 0.03, gy + 0.06 + (gt - gy - 0.12) * k / ny + 0.03, -0.36, (w - 0.1) / nx - 0.06, (gt - gy - 0.12) / ny - 0.06, 0.025, 0x5b7487)
	box(x0 + w / 2.0 - 0.02, gy, -0.37, 0.04, gt - gy, 0.045, 0x33434f)
	var eave := top + 0.1
	for s: float in [1.0, -1.0]:
		roof([Vector3(-0.25, eave, -0.4 + s * 0.72), Vector3(ln + 0.25, eave, -0.4 + s * 0.72), Vector3(ln + 0.25, eave + 0.36, -0.4), Vector3(-0.25, eave + 0.36, -0.4)])
	home()

## a wire fence on rusty posts
func _alambre(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 3.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var h0 := _h(p)
		var h1 := _h(q)
		quad(Vector3(0, h0, 0), Vector3(run, h1, 0), Vector3(run, h1 + 1.5, 0), Vector3(0, h0 + 1.5, 0), "malla", Vector3(0, 0, 1))
		for v: float in [0.75, 1.5]:
			bar(Vector3(0, h0 + v, 0), Vector3(run, h1 + v, 0), 0.02, 0.02, 0x6a5a4c)
		box(-0.03, h0 - 0.3, -0.03, 0.06, 1.95, 0.06, 0x6b4a38)
		if i == n - 1:
			box(run - 0.03, h1 - 0.3, -0.03, 0.06, 1.95, 0.06, 0x6b4a38)
		solid(_xf * Vector3(run / 2.0, (h0 + h1) / 2.0 + 0.7, 0.0), Vector3(run, 1.9, 0.1), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## the wall of grey concrete panels between its posts: three panels a bay, one on another
func _paneles(a: Vector2, b: Vector2) -> void:
	var n := roundi(a.distance_to(b) / 4.4)
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var run := face(p, q)
		var top := y.y + 2.25
		box(0.0, y.x - 0.4, -0.05, run, top - y.x + 0.4, 0.1, 0x8f8f8c)
		for k in 3:
			var y0 := y.y + 0.04 + k * 0.735
			box(0.14, y0, -0.062, run - 0.28, 0.715, 0.124, [0xa3a29d, 0x9b9a96, 0xa9a8a2][(i + k) % 3])
		box(-0.12, y.x - 0.4, -0.12, 0.24, top - y.x + 0.46, 0.24, 0x7d7f80)
		if i == n - 1:
			box(run - 0.12, y.x - 0.4, -0.12, 0.24, top - y.x + 0.46, 0.24, 0x7d7f80)
		solid(_xf * Vector3(run / 2.0, (y.x + top) / 2.0, 0.0), Vector3(run, top - y.x + 0.9, 0.2), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

# ---------------- the nave ----------------
## a skin on a front, from x0 to x1 and y0 to y1 of the frame, `z` out of it; `per`: metres a picture
func _piel(x0: float, x1: float, y0: float, y1: float, z: float, key, per := 1.6) -> void:
	pieces += 1
	quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), key, Vector3(0, 0, 1),
		[Vector2(x0, -y0) / per, Vector2(x1, -y0) / per, Vector2(x1, -y1) / per, Vector2(x0, -y1) / per] if _con_uv(key) else null)

func _obra_nave() -> void:
	for t: Array in SOLAR:
		trees_put.append([t[0], t[1], t[2], t[3], t[0]])
	var g := _span(N1, N2)
	var eave := maxf(g.y + 6.6, TECHO_MAPA + 0.7)
	var ridge := eave + 1.25
	# the north side: brick at its foot, a blue rail, ochre sheet up to the eave
	var ln := face(N0, N1)
	var y := _span(N0, N1)
	_piel(0.0, ln, y.x - 0.5, y.y + 2.0, 0.05, 0x9a948c)
	box(0.0, y.y + 2.0, 0.0, ln, 0.3, 0.09, 0x7f9db8)
	_piel(0.0, ln, y.y + 2.3, eave, 0.05, "chapa_ocre")
	box(-0.05, eave - 0.16, -0.05, ln + 0.1, 0.22, 0.22, 0x8fa9c0)
	box(ln - 0.16, y.x - 0.5, 0.0, 0.2, eave - y.x + 0.4, 0.1, 0x8fa9c0)
	# the low wall before it, of brown blocks under a red coping
	var n := 10
	for i in n:
		var x0 := 8.0 + (ln - 7.2) * i / n
		var x1 := 8.0 + (ln - 7.2) * (i + 1) / n
		var gy := _span(N0.lerp(N1, x0 / ln), N0.lerp(N1, x1 / ln))
		var top := gy.y + 1.62
		_xf = _xf.translated_local(Vector3(0, 0, 0.42))
		_block_box(x0, x1, gy.x - 0.45, top, 0.2, "bloque_pardo")
		box(x0 - 0.01, top, -0.14, x1 - x0 + 0.02, 0.06, 0.28, 0x9a5b45)
		solid(_xf * Vector3((x0 + x1) / 2.0, (gy.x + top) / 2.0, 0.0), Vector3(x1 - x0, top - gy.x + 0.9, 0.2), _xf.basis.get_euler().y)
		_xf = _xf.translated_local(Vector3(0, 0, -0.42))
	# the front: blue gates from side to side, grey sheet over them, up to the ridge
	ln = face(N1, N2)
	var gate := g.y + 4.3
	_piel(0.0, ln, g.x - 0.5, gate + 0.3, 0.03, 0x24272c)
	var leaves := 12
	var w := (ln - 1.1) / leaves
	for i in leaves:
		var x := 0.55 + i * w
		var gl := _span(N1.lerp(N2, x / ln), N1.lerp(N2, (x + w) / ln)).x
		box(x + 0.012, gl + 0.03, 0.0, w - 0.024, gate - gl - 0.03, 0.09 if i % 2 else 0.075, AZUL_P if i % 3 else 0x6b99c6)
		for k in 3:
			box(x + w * (k + 0.5) / 3.0 - 0.02, gl + 0.08, 0.07, 0.04, gate - gl - 0.16, 0.034, AZUL_J)
	for x: float in [0.0, ln - 0.5]:
		box(x, g.x - 0.5, 0.0, 0.5, eave - g.x + 0.44, 0.11, AZUL_J)
	box(0.0, gate, 0.0, ln, 0.16, 0.15, 0x2f3338)
	_piel(0.5, ln - 0.5, gate + 0.16, eave, 0.05, "chapa_gris")
	_hastial_n(N1, N2, eave, ridge)
	_hastial_n(N3, N0, eave, ridge)
	ln = face(N2, N3)                             # its south side, over the other block's roof
	_piel(0.0, ln, TECHO_MAPA - 0.6, eave, 0.04, "chapa_gris")
	home()
	var a := (N1 + N2) / 2.0
	var b := (N0 + N3) / 2.0
	var u := (a - b).normalized() * 0.3
	for q: Array in [[N1, N0], [N2, N3]]:
		var o: Vector2 = ((q[0] as Vector2) - a).normalized() * 0.35
		var p0: Vector2 = q[0] + u + o
		var p1: Vector2 = q[1] - u + o
		roof([Vector3(p0.x, eave - 0.02, p0.y), Vector3(p1.x, eave - 0.02, p1.y), Vector3((b - u).x, ridge + 0.03, (b - u).y), Vector3((a + u).x, ridge + 0.03, (a + u).y)], "chapa_techo")
	bar(Vector3(a.x + u.x, ridge + 0.06, a.y + u.y), Vector3(b.x - u.x, ridge + 0.06, b.y - u.y), 0.4, 0.06, 0x9fb4c6)
	# the rest of it: blocks at the foot, sheet over them
	for i in range(1, RESTO.size()):
		ln = face(RESTO[i - 1], RESTO[i])
		y = _span(RESTO[i - 1], RESTO[i])
		_piel(0.0, ln, y.x - 0.5, y.y + 1.7, 0.055, "bloque")
		_piel(0.0, ln, y.y + 1.7, TECHO_MAPA + 0.12, 0.04, "chapa_gris")
		box(-0.03, TECHO_MAPA + 0.02, -0.1, ln + 0.06, 0.16, 0.2, 0x8fa9c0)
	home()
	# the flat roofs of the map's blocks, under sheet too (from above the whole nave is one)
	for q: Array in [[RESTO + [N3], TECHO_MAPA + 0.07], [TECHO_E, -13.40]]:
		var flat := PackedVector2Array(q[0])
		var idx := Geometry2D.triangulate_polygon(flat)
		for i in range(0, idx.size(), 3):
			roof([Vector3(flat[idx[i]].x, q[1], flat[idx[i]].y), Vector3(flat[idx[i + 1]].x, q[1], flat[idx[i + 1]].y), Vector3(flat[idx[i + 2]].x, q[1], flat[idx[i + 2]].y)], "chapa_techo")

## the triangle of sheet over a front, from the eave to the ridge
func _hastial_n(a: Vector2, b: Vector2, eave: float, ridge: float) -> void:
	var ln := face(a, b)
	pieces += 1
	tri(Vector3(0, eave, 0.05), Vector3(ln, eave, 0.05), Vector3(ln / 2.0, ridge, 0.05), "chapa_gris", Vector3(0, 0, 1), [Vector2(0, 0), Vector2(ln / 1.6, 0), Vector2(ln / 3.2, (eave - ridge) / 1.6)])
	for q: Array in [[0.0, 1.0], [ln, -1.0]]:
		bar(Vector3(q[0], eave - 0.03, 0.06), Vector3(ln / 2.0, ridge - 0.03, 0.06), 0.1, 0.18, 0x8fa9c0)
