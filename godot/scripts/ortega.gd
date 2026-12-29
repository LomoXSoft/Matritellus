extends "res://scripts/juan_buen.gd"
## The Calle de Ortega y Gasset by the old Madrid–Cádiz road (third tour with Street View, third place; the user, 28 Dec
## 2026: «Sigue con Ortega y Gasset mientras esperas el turno»). The map had open fields here; the real ones are fenced.
## From Street View (the street: March 2013; the road: November 2024), Catastro and today's aerial picture:
##   patio    the south: the long low wall of concrete with its rusty posts and its chain-link, the grey gate between
##            white piers, the yard of the two big stores with its brick annex, its almond trees and its scrap
##   esquina  the corner with the Calle del Triunfo: the brick walls between blue posts, the blue gate, the little garden
##   campa    the north: the tall wall of blocks on rubble, the low one with chain-link up to the hermitage's
##            (cristobal.gd's, not touched), the lorries' ground behind it, two tanks, the street lamps
## The stores are casas_calles.gd's (oyg_eu153, tri_*): nothing here moves them.

const PARTES_OG := ["patio", "esquina", "campa"]
const A0 := Vector2(339.9, -926.2)               # the street's middle: from its bend here...
const A1 := Vector2(450.2, -983.4)               # ...to the road's mouth...
const A2 := Vector2(332.5, -921.9)               # ...and west of the bend
const A3 := Vector2(274.8, -881.7)
const S_D := 5.6                                 # the fence, out from the middle of the street
const N_D := -6.83                               # the north walls: cristobal.gd's own line
const TRIUNFO := [Vector2(476.0, -951.8), Vector2(453.5, -939.0), Vector2(379.7, -825.8)]
# the south fence, east to west: the gate's pier, the two bends, the brick pier
const VS := [Vector2(441.72, -972.7), Vector2(342.55, -921.25), Vector2(335.55, -917.2), Vector2(317.2, -904.42), Vector2(315.23, -903.05)]
const PUERTA_G := [Vector2(444.0, -967.4), Vector2(441.72, -972.7)]                      # the grey gate, seen from the road
const ESTE := [Vector2(452.28, -946.23), Vector2(444.0, -967.4)]                       # the brick wall to the road, south to north
const TRI := [Vector2(445.475, -935.945), Vector2(452.28, -946.23)]                    # ...and to the Triunfo, from tri_e151's corner
# the brick wall behind the Triunfo's stores, north to south, and the stores' own corners it ends at
const DENTRO := [[Vector2(443.86, -967.2), Vector2(430.115, -945.42)], [Vector2(425.205, -936.95), Vector2(420.545, -928.89)], [Vector2(416.385, -921.71), Vector2(406.095, -903.94)], [Vector2(406.08, -903.925), Vector2(403.17, -905.62)]]
const NAVE_G := [Vector2(383.06, -921.42), Vector2(342.99, -852.91)]                   # the big store's west side, north to south
const NAVE_V := [Vector2(341.86, -879.68), Vector2(298.85, -894.64)]                   # the green one's side to the yard, east to west
# the north walls, west to east, then round the lorries' ground
const VN := [Vector2(332.8, -930.0), Vector2(336.6, -932.2), Vector2(380.79, -955.1), Vector2(418.18, -974.5)]
const OESTE := [Vector2(330.2, -977.5), Vector2(332.8, -930.0)]
const NOROESTE := [Vector2(368.5, -1005.95), Vector2(330.2, -977.5)]
const CASETA := [Vector2(370.67, -1003.2), Vector2(381.8, -1009.96)]                   # the map's own store there, its south side
const JARDIN := [Vector2(446.4, -965.9), Vector2(450.6, -971.6), Vector2(451.6, -964.4), Vector2(454.7, -961.6), Vector2(456.2, -956.1), Vector2(455.7, -949.6), Vector2(453.4, -947.5)]
const CAMPA := [Vector2(355.3, -978.6), Vector2(358.2, -969.9), Vector2(365.0, -962.6), Vector2(371.5, -961.4), Vector2(381.6, -965.0), Vector2(393.3, -970.9), Vector2(405.0, -976.6), Vector2(415.4, -981.2),
	Vector2(424.3, -983.6), Vector2(424.9, -988.3), Vector2(434.6, -991.0), Vector2(438.4, -985.2), Vector2(452.3, -991.6), Vector2(434.0, -1033.3), Vector2(427.5, -1032.7), Vector2(415.9, -1034.6), Vector2(411.5, -1035.5), Vector2(400.0, -1031.6), Vector2(399.4, -1022.3), Vector2(392.3, -1018.8), Vector2(382.6, -1010.9), Vector2(371.0, -1003.7), Vector2(366.0, -998.1), Vector2(358.2, -990.3)]
const PATIO := [Vector2(436.6, -964.9), Vector2(343.6, -917.0), Vector2(337.4, -912.9), Vector2(320.4, -901.0), Vector2(313.4, -900.0), Vector2(302.8, -893.0), Vector2(341.9, -879.4), Vector2(334.0, -856.7), Vector2(342.8, -853.1), Vector2(382.9, -921.7),
	Vector2(405.3, -909.4), Vector2(403.3, -905.9), Vector2(405.9, -904.3), Vector2(416.2, -922.0), Vector2(420.3, -929.2), Vector2(425.0, -937.3), Vector2(429.9, -945.8), Vector2(443.2, -967.0), Vector2(441.3, -970.6)]

static var _red_tex: ImageTexture

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_OG:
		var place = load("res://scripts/ortega.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## `t` metres along the street from its bend eastwards, `d` metres out from its middle (+ south, - north)
static func og(t: float, d := 0.0) -> Vector2:
	var u := (A1 - A0).normalized()
	return A0 + u * t + Vector2(-u.y, u.x) * d
static func pt(l: Array, t: float) -> Vector2:
	return (l[0] as Vector2) + ((l[1] as Vector2) - l[0]).normalized() * t
## the same, moved `d` out of the wall (to the side it is seen from)
static func fuera(l: Array, t: float, d: float) -> Vector2:
	var u: Vector2 = ((l[1] as Vector2) - l[0]).normalized()
	return pt(l, t) + Vector2(-u.y, u.x) * d

static func faroles(which: String) -> Array:
	return [og(79.7, -4.75), og(52.3, -4.75), og(25.3, -4.75), Vector2(333.35, -928.5), Vector2(309.5, -911.6)] if which == "campa" else []

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Ortega_" + which
	what = "the Calle de Ortega y Gasset, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc9b797, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["grava"] = W._tmat(0xaaa49a, "tierra", 2.6)
	_mats["grava_osc"] = W._tmat(0x958e83, "tierra", 1.3)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.7, 0.62))
	_mats["hormigon_bajo"] = Tex.mat("painted_plaster_wall", Color(0.57, 0.54, 0.47))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.92, 0.85, 0.72))
	_mats["piedra"] = Tex.mat("stone_wall", Color(0.86, 0.72, 0.56))
	_mats["bloque"] = _glow(_blocks(Color(1.06, 1.02, 0.95)), 0.08)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["red"] = _alambre()
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.7) if tints else Color.WHITE)
	lane = [[A0, A1, 3.75], [A0, A2, 3.75], [A2, A3, 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in faroles(parte):
		_lamp(p)
		home()
		_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _plancha(ring: Array, key: String, lift: float, id: String) -> void:
	_lay(ring.duplicate(), key, lift)
	_talud(ccw(ring.duplicate()), lift)
	_no_furniture(ccw(ring.duplicate()))
	W.street_plots.append({"id": "ortega_" + id, "cleared": ccw(ring.duplicate())})          # (matojos.gd: no dry plants on it)

## the slope of earth round a floor's edge, down to the field (drawn 0.18 m under the ground you walk on): without it
## the edge stands in the air with a dark line under it
func _talud(ring: PackedVector2Array, lift: float) -> void:
	home()
	var n := ring.size()
	var far: Array[Vector2] = []
	for i in n:
		var p := ring[i]
		var u := (p - ring[posmod(i - 1, n)]).normalized()
		var v := (ring[(i + 1) % n] - p).normalized()
		var w := (Vector2(u.y, -u.x) + Vector2(v.y, -v.x)).normalized() * 0.8
		if Geometry2D.is_point_in_polygon(p + w * 0.05, ring):
			w = -w
		far.append(p + w)
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var m := maxi(1, roundi(a.distance_to(b) / 2.5))
		for k in m:
			var p := a.lerp(b, float(k) / m)
			var q := a.lerp(b, float(k + 1) / m)
			var r := far[i].lerp(far[(i + 1) % n], float(k) / m)
			var t := far[i].lerp(far[(i + 1) % n], float(k + 1) / m)
			tri(MapData.at(p, lift), MapData.at(q, lift), MapData.at(t, -0.24), "arcen", Vector3.UP)
			tri(MapData.at(p, lift), MapData.at(t, -0.24), MapData.at(r, -0.24), "arcen", Vector3.UP)

# ---------------- pieces ----------------
## chain-link: its wires drawn on a clear sheet, 0.4 m a side (from afar the mipmaps leave a grey haze)
static func _alambre() -> StandardMaterial3D:
	if _red_tex == null:
		var n := 128
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.55, 0.55, 0.52, 0.0))
		for i in n:
			for k in 4:
				for s: int in [1, -1]:
					var y := posmod(s * i + k * 32, n)
					for w in 3:
						img.set_pixel(i, (y + w) % n, Color(0.6, 0.6, 0.57, [0.55, 0.95, 0.55][w]))
		img.generate_mipmaps()
		_red_tex = ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_texture = _red_tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 1.0
	return m

## the net from post to post, `lo` to `hi` over the ground, with the rusty posts; `arms`: their tops lean out to the
## street with three barbed wires. `foot`: how deep the posts go into what they stand on
func _alambrada(a: Vector2, b: Vector2, lo: float, hi: float, arms: bool, every := 2.9, z := -0.1) -> void:
	home()
	var u := (b - a).normalized()
	var out := Vector2(-u.y, u.x)
	var ln := a.distance_to(b)
	var n := maxi(1, roundi(ln / every))
	var o3 := Vector3(out.x, 0, out.y)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n) + out * z
		var g := _h(p)
		var top := Vector3(p.x, g + hi + 0.04, p.y)
		bar(Vector3(p.x, g + lo - 0.12, p.y), top, 0.055, 0.055, 0x6e4a36)
		var tip := top + o3 * 0.3 + Vector3.UP * 0.3
		if arms:
			bar(top - Vector3.UP * 0.02, tip, 0.045, 0.045, 0x6e4a36)
		if i % 7 == 3:                             # (a stay on each side, every so many posts)
			for s: float in [-1.0, 1.0]:
				var f := p + u * s * 1.05
				bar(Vector3(p.x, g + hi - 0.25, p.y), Vector3(f.x, _h(f) + lo - 0.02, f.y), 0.045, 0.045, 0x8b8378)
		if i == n:
			break
		var q := a.lerp(b, float(i + 1) / n) + out * z
		var h := _h(q)
		var w := p.distance_to(q) / 0.4
		var tall := (hi - lo) / 0.4
		quad(Vector3(p.x, g + lo, p.y), Vector3(q.x, h + lo, q.y), Vector3(q.x, h + hi, q.y), Vector3(p.x, g + hi, p.y), "red", o3, [Vector2(0, tall), Vector2(w, tall), Vector2(w, 0), Vector2(0, 0)])
		bar(Vector3(p.x, g + hi, p.y), Vector3(q.x, h + hi, q.y), 0.018, 0.018, 0x77706a)
		if arms:
			for k: float in [0.1, 0.2, 0.3]:
				bar(Vector3(p.x, g + hi + 0.04 + k, p.y) + o3 * k, Vector3(q.x, h + hi + 0.04 + k, q.y) + o3 * k, 0.014, 0.014, 0x5f4a3e)

## a wall of blocks that goes down with the ground, from y0 to y1 over it: courses counted from the top. a on the left
func _hiladas(a: Vector2, b: Vector2, y0: float, y1: float, thick := 0.2) -> void:
	pieces += 1
	home()
	var u := (b - a).normalized()
	var out := Vector2(-u.y, u.x)
	var ln := a.distance_to(b)
	var n := maxi(1, ceili(ln / 3.0))
	var v := (y1 - y0) / 1.6
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var x0 := ln * i / n / 1.6
		var x1 := ln * (i + 1) / n / 1.6
		for back: bool in [false, true]:
			var z := out * (-thick if back else 0.0)
			quad(Vector3(p.x + z.x, _h(p) + y0, p.y + z.y), Vector3(q.x + z.x, _h(q) + y0, q.y + z.y), Vector3(q.x + z.x, _h(q) + y1, q.y + z.y), Vector3(p.x + z.x, _h(p) + y1, p.y + z.y), "bloque", Vector3(out.x, 0, out.y) * (-1.0 if back else 1.0),
				[Vector2(x0, v), Vector2(x1, v), Vector2(x1, 0), Vector2(x0, 0)])
		var r := -out * thick
		quad(Vector3(p.x, _h(p) + y1, p.y), Vector3(q.x, _h(q) + y1, q.y), Vector3(q.x + r.x, _h(q) + y1, q.y + r.y), Vector3(p.x + r.x, _h(p) + y1, p.y + r.y), "bloque", Vector3.UP, [Vector2(x0, 0.01), Vector2(x1, 0.01), Vector2(x1, 0.1), Vector2(x0, 0.1)])
	for q: Array in [[a, -1.0], [b, 1.0]]:
		var p: Vector2 = q[0]
		var r := p - out * thick
		quad(Vector3(r.x, _h(p) + y0, r.y), Vector3(p.x, _h(p) + y0, p.y), Vector3(p.x, _h(p) + y1, p.y), Vector3(r.x, _h(p) + y1, r.y), "bloque", Vector3(u.x, 0, u.y) * float(q[1]), [Vector2(0, v), Vector2(0.12, v), Vector2(0.12, 0), Vector2(0, 0)])

## the north walls: rubble below, blocks on it
func _tapia_piedra(a: Vector2, b: Vector2, stone: float, top: float) -> void:
	_pared(a, b, stone, "piedra", 0x9c8c74, 0.26)
	var u := (b - a).normalized()
	var r := Vector2(-u.y, u.x) * -0.03
	_hiladas(a + r, b + r, stone + 0.05, top)
	_macizo(a, b, top, 0.26)

## a brick wall with its piers on the side it is seen from (`post`: blue iron posts that stand out over it instead)
func _ladrillo(a: Vector2, b: Vector2, tall: float, every: float, post := false, from := 0.0) -> void:
	_pared(a, b, tall, "ladrillo_tapia", 0xa5634a, 0.14)
	var ln := face(a, b)
	var x := from
	while x < ln - 0.2:
		var g := _h(pt([a, b], x))
		if post:
			for q: Array in [[x - 0.075, 0.0, 0.02], [x - 0.075, 0.13, 0.02], [x - 0.012, 0.02, 0.11]]:
				box(q[0], g - 0.3, q[1], 0.024 if q[2] > 0.1 else 0.15, tall + 0.92, q[2], 0x5f8cc4)
		else:
			box(x - 0.14, g - 0.4, 0.0, 0.28, tall + 0.42, 0.13, "ladrillo_tapia")
		x += every
	home()

## wheels on one axle of a frame
func _eje_ruedas(base: Transform3D, x: float) -> void:
	for z: float in [-0.95, 0.95]:
		_wheel(base, x, z)

## a lorry's box without its tractor, on its three axles and its legs: plain white, no name on it
func _semi(p: Vector2, turn: float) -> void:
	var y := MapData.height(p) + 0.04
	var base := Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	_xf = base
	box(-6.4, 1.0, -0.5, 12.8, 0.24, 1.0, 0x34373b)
	box(-6.6, 1.26, -1.24, 13.2, 2.66, 2.48, 0xe9e9e4)
	box(-6.62, 1.22, -1.26, 13.24, 0.1, 2.52, 0x9aa0a4)
	box(-6.62, 3.84, -1.26, 13.24, 0.1, 2.52, 0xc7cac9)
	for k in 9:
		for z: float in [-1.255, 1.24]:
			box(-6.0 + k * 1.5, 1.34, z, 0.04, 2.48, 0.015, 0xcfd0cb)
	for z: float in [-0.62, 0.02]:                 # the back doors
		box(-6.625, 1.4, z * 1.9 - 0.01, 0.02, 2.38, 1.17, 0xdcdcd6)
		box(-6.65, 1.42, z * 1.9 + 0.56, 0.03, 2.34, 0.04, 0x8e9396)
	box(-6.6, 0.55, -1.15, 0.1, 0.12, 2.3, 0xb9372e)
	for x: float in [-5.0, -3.7, -2.4]:
		_eje_ruedas(base, x)
	for z: float in [-0.8, 0.68]:
		box(3.9, 0.05, z, 0.12, 0.98, 0.12, 0x55595d)
		box(3.8, 0.0, z - 0.08, 0.34, 0.06, 0.3, 0x55595d)
	home()
	solid(Vector3(p.x, y + 2.0, p.y), Vector3(13.3, 4.0, 2.6), turn)
	feet.append(p)

## a low farm trailer, rust all over
func _remolque(p: Vector2, turn: float) -> void:
	var y := MapData.height(p) + 0.03
	var base := Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	_xf = base
	box(-2.0, 0.72, -0.95, 4.0, 0.14, 1.9, 0x7a4a30)
	for q: Array in [[-2.0, -0.95, 4.0, 0.05], [-2.0, 0.9, 4.0, 0.05], [-2.0, -0.9, 0.05, 1.8], [1.95, -0.9, 0.05, 1.8]]:
		box(q[0], 0.86, q[1], q[2], 0.42, q[3], 0x8a5636)
	bar(Vector3(2.0, 0.7, -0.5), Vector3(3.2, 0.42, 0.0), 0.08, 0.08, 0x5d3c2a)
	bar(Vector3(2.0, 0.7, 0.5), Vector3(3.2, 0.42, 0.0), 0.08, 0.08, 0x5d3c2a)
	box(3.05, 0.0, -0.06, 0.1, 0.45, 0.12, 0x5d3c2a)
	_eje_ruedas(base, -0.5)
	home()
	solid(Vector3(p.x, y + 0.65, p.y), Vector3(4.1, 1.3, 2.1), turn)

## a harrow's frame with its tines
func _grada(p: Vector2, turn: float, hex: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, MapData.height(p), p.y))
	for z: float in [-0.7, 0.0, 0.7]:
		box(-1.5, 0.5, z - 0.05, 3.0, 0.1, 0.1, hex)
		for k in 6:
			bar(Vector3(-1.35 + k * 0.54, 0.52, z), Vector3(-1.27 + k * 0.54, 0.0, z + 0.12), 0.05, 0.05, hex - 0x101010)
	for x: float in [-0.9, 0.85]:
		box(x, 0.58, -0.75, 0.09, 0.09, 1.5, hex)
	bar(Vector3(-0.4, 0.62, 0.7), Vector3(0.0, 1.15, 0.9), 0.07, 0.07, hex)
	bar(Vector3(0.4, 0.62, 0.7), Vector3(0.0, 1.15, 0.9), 0.07, 0.07, hex)
	home()
	solid(MapData.at(p, 0.45), Vector3(3.0, 0.9, 1.6), turn)

func _palets(p: Vector2, turn: float, n: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP, turn), MapData.at(p, 0.02))
	for i in n:
		var y := i * 0.145
		for z: float in [-0.5, -0.06, 0.38]:
			box(-0.6, y, z, 1.2, 0.1, 0.12, 0x9a7a52)
		for k in 5:
			box(-0.6 + k * 0.265, y + 0.1, -0.5, 0.14, 0.022, 1.0, 0xb8966a)
	home()
	solid(MapData.at(p, n * 0.0725), Vector3(1.2, n * 0.145 + 0.1, 1.0), turn)

# ---------------- the south: the fence and the stores' yard ----------------
func _suelo_patio() -> void:
	_plancha(PATIO, "grava", 0.02, "patio")
	# the concrete before the green store, over it
	_lay([Vector2(320.0, -901.4), Vector2(313.6, -900.5), Vector2(303.4, -893.5), Vector2(341.0, -880.3), Vector2(350.5, -899.0)], "cemento_viejo", 0.035)

func _obra_patio() -> void:
	for i in range(1, 4):
		var a: Vector2 = VS[i]
		var b: Vector2 = VS[i - 1]
		_murete(a, b)
	# the brick pier it ends at, the open gate behind it
	_pared(VS[3] + (VS[4] - VS[3]).normalized() * 0.02, VS[4], 2.15, "ladrillo_tapia", 0xb5694a, 0.26)
	var g0: Vector2 = VS[4]
	var into := Vector2(0.5717, 0.8205)
	home()
	for q: Array in [[0.0, 0.1], [0.0, 1.05], [0.0, 2.0]]:       # (its leaf stands open, back against the yard)
		bar(MapData.at(g0 + into * 0.35, q[1]), MapData.at(g0 + into * 4.6, q[1]), 0.05, 0.05, 0x8d9396)
	for k in 5:
		var p := g0 + into * (0.35 + k * 1.0625)
		bar(MapData.at(p, 0.08), MapData.at(p, 2.03), 0.05, 0.05, 0x8d9396)
	var p0 := g0 + into * 0.35
	var p1 := g0 + into * 4.6
	quad(MapData.at(p0, 0.1), MapData.at(p1, 0.1), MapData.at(p1, 2.0), MapData.at(p0, 2.0), "red", Vector3(-into.y, 0, into.x), [Vector2(0, 4.75), Vector2(10.6, 4.75), Vector2(10.6, 0), Vector2(0, 0)])
	_macizo(p0, p1, 2.0, 0.1)
	# the grey gate to the road between its white piers, the green board on one of them left without a word
	var gl: float = PUERTA_G[0].distance_to(PUERTA_G[1])
	for t: float in [0.0, gl - 0.55]:
		_pilar(pt(PUERTA_G, t), PUERTA_G[1], 0.55, 2.35, 0.5, "blanco", 0xe4e2da)
		face(pt(PUERTA_G, t), PUERTA_G[1] + (PUERTA_G[1] - PUERTA_G[0]).normalized())
		var y := _span(pt(PUERTA_G, t), pt(PUERTA_G, t + 0.55)).y + 2.42
		var tip := Vector3(0.275, y + 0.36, -0.2)
		var c := [Vector3(-0.03, y, 0.08), Vector3(0.58, y, 0.08), Vector3(0.58, y, -0.48), Vector3(-0.03, y, -0.48)]
		for k in 4:
			tri(c[k], c[(k + 1) % 4], tip, "blanco", [Vector3(0, 0.6, 1), Vector3(1, 0.6, 0), Vector3(0, 0.6, -1), Vector3(-1, 0.6, 0)][k])
		if t > 0.0:
			box(0.05, y - 0.95, 0.05, 0.45, 0.62, 0.016, 0x2f7d4a)
			box(0.12, y - 0.8, 0.066, 0.31, 0.32, 0.008, 0xe9ebe4)
	home()
	var h0 := pt(PUERTA_G, 0.55)
	var h1 := pt(PUERTA_G, gl - 0.55)
	_portalon(h0, h1, 1.62, 0x868d91, 0x767d81, 0.55, 0.18)
	face(h0, h1)
	var gy := _span(h0, h1)
	for k in 22:
		var x := 0.18 + k * (h0.distance_to(h1) - 0.36) / 21.0
		box(x - 0.012, gy.y + 1.6, -0.2, 0.024, 0.52 + 0.1 * sin(PI * fposmod(k, 11.0) / 10.0), 0.024, 0x767d81)
	home()
	# the brick wall behind the Triunfo's stores; its end by the gate is rendered
	var w0: Array = DENTRO[0]
	_pared(w0[0], pt(w0, 4.4), 2.3, "revoco", 0xb3a68f, 0.14)
	_ladrillo(pt(w0, 4.4), w0[1], 2.55, 3.55, false, 0.2)
	_ladrillo(DENTRO[1][0], DENTRO[1][1], 2.55, 3.3, false, 1.5)
	_ladrillo(DENTRO[2][0], DENTRO[2][1], 2.55, 3.55, false, 1.6)
	_ladrillo(DENTRO[3][0], DENTRO[3][1], 2.55, 9.0, false, 9.0)
	_anejo()
	# the big store's door: its two leaves drawn back, the canopy over it
	face(NAVE_G[0], NAVE_G[1])
	var y := _span(pt(NAVE_G, 31.0), pt(NAVE_G, 38.0)).y
	box(33.0, y - 0.4, 0.012, 3.6, 4.2, 0.03, 0x24262a)
	for x: float in [31.1, 36.5]:
		box(x, y - 0.3, 0.02, 1.95, 4.15, 0.07, 0xdfe0db)
		for k in 7:
			box(x + 0.12 + k * 0.27, y - 0.2, 0.09, 0.04, 3.95, 0.012, 0xcacbc6)
	box(30.9, y + 3.95, 0.0, 7.8, 0.1, 0.85, 0xa9adae)
	for k in 11:                                 # the long windows under the eaves
		if k != 1 and k != 2:
			box(2.6 + k * 6.6, y + 4.75, 0.004, 3.1, 0.62, 0.03, 0x4a5055)
	# the green store's own, open too
	face(NAVE_V[0], NAVE_V[1])
	y = _span(pt(NAVE_V, 14.5), pt(NAVE_V, 28.5)).y
	box(18.4, y - 0.5, 0.012, 5.3, 5.3, 0.03, 0x202326)
	for q: Array in [[23.6, 5.0], [14.3, 4.2]]:
		box(q[0], y - 0.35, 0.02, q[1], 5.1, 0.07, 0x9fa6a8)
		for k in roundi(float(q[1]) / 0.6):
			box(float(q[0]) + 0.28 + k * 0.6, y - 0.3, 0.09, 0.03, 4.95, 0.01, 0x8b9294)
	box(14.1, y + 4.78, 0.0, 14.7, 0.12, 0.2, 0x6f7678)
	home()
	# the almond trees behind the fence, the weeds along it, what lies about
	for q: Array in [[370.8, -930.2, 0, 0.8, 0.4], [364.9, -926.4, 1, 0.85, 1.0], [349.6, -918.0, 1, 1.05, 2.1], [357.4, -922.2, 1, 0.75, 2.9], [342.6, -913.4, 1, 0.8, 0.2], [329.2, -904.2, 0, 0.75, 1.7], [337.0, -909.4, 1, 0.7, 4.0]]:
		trees_put.append(q)
	_prado([og(3.0, 6.2), og(106.0, 6.2), og(106.0, 9.2), og(3.0, 9.4)], 190, 4001, 0.14, 0.42, 0.75)
	_prado([Vector2(436.0, -962.0), Vector2(431.0, -948.0), Vector2(424.0, -940.0), Vector2(420.0, -946.0), Vector2(428.0, -958.0)], 70, 4002, 0.15, 0.45, 0.35)
	_remolque(Vector2(424.2, -943.4), 2.14)
	_grada(Vector2(420.4, -935.6), 2.1, 0x8a4a2c)
	_grada(Vector2(414.6, -925.2), 2.0, 0x39516e)
	_palets(Vector2(362.5, -893.3), 0.6, 7)
	_palets(Vector2(363.9, -894.5), 0.75, 4)
	_palets(Vector2(345.3, -883.6), 0.35, 6)
	_monton_s(Vector2(428.6, -955.6), 1.9, 0.75, "grava_osc")
	_monton_s(Vector2(430.5, -956.3), 1.4, 0.55, "grava_osc")
	_matas([[og(2.0, S_D - 0.26), og(110.0, S_D - 0.26), 1.7]], 4003)

## the low wall of concrete with its net, as the street sees it (a: its west end)
func _murete(a: Vector2, b: Vector2) -> void:
	# (the street is north of it: seen from there the east end is on the left)
	_pared(b, a, 0.95, "hormigon", 0x9d9586, 0.2)
	_cinta(b, a, -0.4, 0.2, 0.012, "hormigon_bajo")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4010 + int(a.x)
	var ln := b.distance_to(a)
	var x := 0.4
	while x < ln - 0.4:                            # (dark runs down from its top, where the posts stand)
		_cinta(pt([b, a], x), pt([b, a], x + rng.randf_range(0.03, 0.08)), 0.95 - rng.randf_range(0.12, 0.6), 0.95, 0.012, "hormigon_bajo")
		x += rng.randf_range(0.5, 1.9)
	_alambrada(b, a, 1.0, 2.4, true)
	_macizo(b, a, 2.6, 0.2)

## the brick annex along the big store's side: a low roof leaning on it
func _anejo() -> void:
	var u: Vector2 = (NAVE_G[1] - NAVE_G[0]).normalized()
	var out := Vector2(-u.y, u.x) * 3.5
	var a: Vector2 = pt(NAVE_G, 9.7) + out
	var b: Vector2 = pt(NAVE_G, 23.9) + out
	_pared(a, b, 2.62, "ladrillo_tapia", 0xa5634a, 0.2)
	for q: Array in [[a - out, a], [b, b - out]]:
		var p0: Vector2 = q[0]
		var p1: Vector2 = q[1]
		_pared(p0, p1, 2.62, "ladrillo_tapia", 0xa5634a, 0.2)
		var ln := face(p0, p1)
		var hi := 0.0 if p0.distance_to(a - out) < 0.01 else ln
		tri(Vector3(0, _h(p0) + 2.62, 0), Vector3(ln, _h(p1) + 2.62, 0), Vector3(hi, _h(p0 if hi == 0.0 else p1) + 3.45, 0), "ladrillo_tapia", Vector3(0, 0, 1))
	home()
	var e := out.normalized() * 0.3
	var l: Array = [MapData.at(a - u * 0.2 + e, 2.72), MapData.at(b + u * 0.2 + e, 2.72), MapData.at(b + u * 0.2 - out * 0.995, 3.55), MapData.at(a - u * 0.2 - out * 0.995, 3.55)]
	quad(l[0], l[1], l[2], l[3], "fibro", Vector3.UP, [Vector2(0, 0), Vector2(14.6, 0), Vector2(14.6, 3.9), Vector2(0, 3.9)])
	quad(l[0] - Vector3.UP * 0.05, l[1] - Vector3.UP * 0.05, l[2] - Vector3.UP * 0.05, l[3] - Vector3.UP * 0.05, 0x8d8b86, Vector3.DOWN)
	bar(l[0] - Vector3.UP * 0.03, l[1] - Vector3.UP * 0.03, 0.07, 0.09, 0xb7a58c)
	var run := face(a, b)
	var y := _span(a, b)
	for q: Array in [[1.2, 1.5], [6.2, 1.1], [7.9, 1.1], [9.6, 1.1]]:
		_win(q[0], y.y + 1.0, q[1], 1.0, 0.0, 0.0, true)
	_puerta(4.1, y.y, 0.95, 2.05, 0x6b4a34, 0xc9b79c)
	_puerta(run - 2.2, y.y, 0.95, 2.05, 0x8d9396, 0xc9b79c)
	home()

# ---------------- the corner with the Triunfo ----------------
func _suelo_esquina() -> void:
	_plancha(JARDIN, "arcen", 0.02, "jardin")

func _obra_esquina() -> void:
	var ln: float = ESTE[0].distance_to(ESTE[1])
	# the wall to the road: brick, the blue gate, brick
	_ladrillo(ESTE[0], pt(ESTE, 10.0), 2.85, 3.6, true, 1.9)
	_ladrillo(pt(ESTE, 14.2), ESTE[1], 2.85, 3.6, true, 3.7)
	_portalon(pt(ESTE, 10.0), pt(ESTE, 14.2), 2.9, 0x7f9cba, 0x3f6cb0, 0.0, 0.05)
	face(pt(ESTE, 10.0), pt(ESTE, 14.2))
	var y := _span(pt(ESTE, 10.0), pt(ESTE, 14.2))
	for x: float in [-0.1, 4.12]:
		box(x, y.x - 0.3, -0.09, 0.16, 3.85, 0.2, 0x3f6cb0)
	home()
	_ladrillo(TRI[0], TRI[1], 2.8, 3.6, true, 3.4)
	# the garden before it: its kerb, its stakes with a wire, the wicket, the tyres, the trees
	for i in range(1, JARDIN.size()):
		if i == 3:                                 # (the way in to the blue gate)
			continue
		var a: Vector2 = JARDIN[i - 1]
		var b: Vector2 = JARDIN[i]
		home()
		var n := maxi(1, roundi(a.distance_to(b) / 2.6))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			bar(MapData.at(p, 0.06), MapData.at(q, 0.06), 0.18, 0.26, 0xaaa396)
			for h: float in [0.5, 0.95]:
				bar(MapData.at(p, h), MapData.at(q, h), 0.014, 0.014, 0x6b625a)
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			bar(MapData.at(p, -0.2), MapData.at(p, 1.12), 0.06, 0.06, 0x6a3b2c)
	# the wicket of pipes, ajar
	var w0: Vector2 = JARDIN[2]
	var w1 := w0 + ((JARDIN[3] as Vector2) - w0).rotated(0.7) * 0.92
	for h: float in [0.15, 0.62, 1.1]:
		bar(MapData.at(w0, h), MapData.at(w1, h), 0.045, 0.045, 0x9a9a92)
	for k in 4:
		var p := w0.lerp(w1, k / 3.0)
		bar(MapData.at(p, 0.13), MapData.at(p, 1.12), 0.045, 0.045, 0x9a9a92)
	quad(MapData.at(w0, 0.15), MapData.at(w1, 0.15), MapData.at(w1, 1.1), MapData.at(w0, 1.1), "red", Vector3(0.6, 0, -0.8), [Vector2(0, 2.4), Vector2(9.6, 2.4), Vector2(9.6, 0), Vector2(0, 0)])
	var rng := RandomNumberGenerator.new()
	rng.seed = 4020
	for k in 6:                                  # old tyres along the kerb, half sunk
		var p := (JARDIN[4] as Vector2).lerp(JARDIN[3], 0.12 + k * 0.15) + Vector2(-0.5, -0.05)
		_rueda_vieja(p, atan2(-(JARDIN[4].y - JARDIN[3].y), JARDIN[4].x - JARDIN[3].x))
	home()
	for q: Array in [[449.6, -967.2, 1, 1.15, 0.5], [452.6, -957.2, 1, 1.3, 1.7], [453.9, -951.8, 1, 0.9, 3.0], [440.6, -957.9, 0, 0.95, 2.2]]:
		trees_put.append(q)
	_prado([Vector2(446.9, -965.6), Vector2(450.4, -970.6), Vector2(451.0, -964.6), Vector2(448.0, -961.8)], 26, 4021, 0.2, 0.5, 0.95)
	_prado([Vector2(450.6, -957.0), Vector2(455.6, -956.4), Vector2(455.0, -950.0), Vector2(453.4, -948.4)], 30, 4022, 0.15, 0.4, 0.8)
	_prado([Vector2(441.0, -960.0), Vector2(449.8, -948.6), Vector2(445.4, -938.2), Vector2(434.0, -946.4)], 40, 4023, 0.2, 0.5, 0.5)
	_poste_og()

func _rueda_vieja(p: Vector2, turn: float) -> void:
	for side: float in [0.0, PI]:                 # (ring() draws one face and half the turn: four of them make a tyre)
		for half: float in [0.0, PI]:
			_xf = Transform3D(Basis(Vector3.UP, turn + side) * Basis(Vector3.BACK, half), MapData.at(p, 0.14))
			ring(0.0, 0.0, 0.24, 0.4, 0.1, 0.1, 0x2e2e33, 10)
	home()

## the wooden pole by the gate and its two wires over the street to the hermitage's (cristobal.gd: 8.2 m up)
func _poste_og() -> void:
	var p := Vector2(445.35, -967.55)
	_pole(p)
	var far := Vector2(431.54, -980.83)
	home()
	for s: float in [-0.35, 0.35]:
		var a := MapData.at(p + Vector2(0.62, 0.78) * s, 7.2)
		var b := MapData.at(far + Vector2(0.62, 0.78) * s, 8.2)
		var prev := a
		for k in range(1, 7):
			var t := k / 6.0
			var next := a.lerp(b, t) - Vector3.UP * 1.6 * t * (1.0 - t)
			bar(prev, next, 0.03, 0.03, 0x232326)
			prev = next

# ---------------- the north: the lorries' ground ----------------
func _suelo_campa() -> void:
	_plancha(CAMPA, "tierra_n4", 0.02, "campa")
	# (matojos.gd plants no tree of the avenue with one of these rings six metres behind it: this one ends short of that)
	var libre := CAMPA.duplicate()
	libre[libre.find(Vector2(452.3, -991.6))] = Vector2(445.4, -988.5)
	libre[libre.find(Vector2(434.0, -1033.3))] = Vector2(427.0, -1030.2)
	(W.street_plots.back() as Dictionary)["cleared"] = ccw(libre)

func _obra_campa() -> void:
	# the tall wall, from the corner of the open plot to the gate's frame, then the low one with its net
	_tapia_piedra(VN[0], VN[1], 0.8, 3.1)
	_tapia_piedra(VN[1], VN[2], 0.8, 3.1)
	_tapia_piedra(VN[2] + (VN[3] - VN[2]).normalized() * 0.012, VN[3], 0.7, 1.12)
	_alambrada(VN[2] + (VN[3] - VN[2]).normalized() * 0.3, VN[3], 1.1, 2.75, false, 3.2, -0.13)
	_macizo(VN[2], VN[3], 2.8, 0.26)
	# the sides away from the street, blocks only
	_hiladas(OESTE[0], OESTE[1], -0.5, 2.3)
	_macizo(OESTE[0], OESTE[1], 2.3, 0.2)
	runs.append(OESTE)
	_hiladas(NOROESTE[0], NOROESTE[1], -0.5, 2.2)
	_macizo(NOROESTE[0], NOROESTE[1], 2.2, 0.2)
	runs.append(NOROESTE)
	# the green frame of a gate left against the wall's end, inside
	home()
	var v0: Vector2 = VN[2] + Vector2(0.1, -0.75)
	var v1 := v0 + Vector2(2.4, -2.6)
	for h: float in [0.35, 1.15, 1.95]:
		bar(MapData.at(v0, h), MapData.at(v1, h), 0.055, 0.055, 0x3f6b4c)
	for k in 3:
		var p := v0.lerp(v1, k / 2.0)
		bar(MapData.at(p, 0.0), MapData.at(p, 1.98), 0.055, 0.055, 0x3f6b4c)
	# two steel tanks by the store at the back, a lorry's box, weeds in the west and along the walls
	var u: Vector2 = (CASETA[1] - CASETA[0]).normalized()
	for t: float in [2.3, 4.9]:
		var p: Vector2 = CASETA[0] + u * t + Vector2(-u.y, u.x) * 1.75
		_tanque([p.x, p.y, 1.12, 4.3], false)
		home()
		solid(MapData.at(p, 2.2), Vector3(2.1, 4.6, 2.1))
		feet.append(p)
	_semi(Vector2(404.6, -1009.6), 0.49)
	for q: Array in [[365.4, -952.4, 0, 1.05, 0.3], [369.6, -955.6, 0, 0.8, 1.6], [345.0, -940.6, 1, 1.0, 2.0],
			[352.0, -1000.4, 0, 1.15, 0.9], [361.0, -1009.0, 0, 1.3, 2.2], [372.0, -1016.0, 0, 1.2, 3.1], [380.6, -1020.8, 0, 1.0, 4.4], [345.6, -994.0, 0, 0.9, 5.0]]:
		trees_put.append(q)
	_prado([Vector2(334.6, -934.0), Vector2(366.0, -951.0), Vector2(356.0, -969.0), Vector2(354.0, -982.0), Vector2(346.0, -988.0), Vector2(332.4, -977.6)], 330, 4031, 0.2, 0.62, 0.4)
	_prado([og(32.0, N_D - 0.8), og(76.0, N_D - 0.8), og(76.0, N_D - 5.0), og(32.0, N_D - 5.0)], 110, 4032, 0.15, 0.5, 0.7)
	_matas([[og(1.0, N_D + 0.26), og(88.0, N_D + 0.26), 1.5]], 4033)
