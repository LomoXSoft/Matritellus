extends "res://scripts/traseras_bodega.gd"
## The Avenida de Juan XXIII and the Calle del Buen Suceso where they cross (third tour with Street View, first place; the
## user, 28 Dec 2026: «Sigue con lo siguiente para la 0.7.1»). The map had open field on every side of the crossing; the
## real streets run between walls. From Street View (November 2024), Catastro and the aerial picture:
##   poniente  Juan XXIII, west: brick walls and gates, the two dirt lanes, the green plot between them
##   orujo     Juan XXIII, east: the winery's grey wall, on from traseras_bodega.gd's, and the dark heap of grape skins that
##             shows over it; the row of bins at its foot
##   horno     Buen Suceso, north: the black railing of the bakery's yard, its nave, the brick yards on to the big house
##   solares   Buen Suceso, south: the old rendered wall of the corner plot, the block wall of the long one
## The walls stand in line with what was built already: bs_tapia_*, bs_43, bs_33, bs_j46, bs_34a, jx_44 (casas_calles.gd)
## and Texturas's wall in the north (e(-413)). No house of theirs is touched.

const PARTES_JB := ["poniente", "orujo", "horno", "solares"]
const EJE_BS := [Vector2(516.1, -329.9), Vector2(569.0, -339.1), Vector2(666.3, -351.9)]      # the Calle del Buen Suceso
const O_SUR := Vector2(515.0, -350.4)         # the west wall: bs_tapia_n's end...
const O_NORTE := Vector2(527.1, -427.3)       # ...and Texturas's
const ESQ := [Vector2(523.81, -341.0), Vector2(526.6, -338.5)]                      # the winery's corner, cut off
const TAPIA_B := Vector2(536.33, -413.56)                  # where the pier of traseras_bodega.gd's wall ends (its line: e(z))
const LIMITE := Vector2(582.6, -346.0)        # winery | bakery
const FIN_H := Vector2(611.4, -349.68)        # ...the bakery's fronts end by bs_43
const CASA_H := Vector2(612.95, -349.87)      # ...and its brick wall goes on to that house
const CELO := [Vector2(621.05, -350.87), Vector2(646.8, -354.05)]                   # the brick yards, bs_43 to bs_33
const NAVE_H := [Vector2(590.23, -375.39), Vector2(628.23, -380.35), Vector2(626.6, -392.81), Vector2(588.59, -387.86)]
const NAVE_PO := [Vector2(481.04, -376.82), Vector2(488.14, -377.95), Vector2(488.03, -393.15)]
const NAVE_LA := [Vector2(601.12, -368.15), Vector2(602.24, -358.18)]
const JS := [Vector2(521.0, -324.4), Vector2(511.55, -277.2)]                        # the corner plot on Juan XXIII...
const KS := [Vector2(536.2, -328.6), Vector2(522.7, -325.9)]                        # ...and on Buen Suceso
const RS := [Vector2(583.0, -336.1), Vector2(647.0, -344.5)]                        # the long plot
const ORUJO := [Vector2(525.6, -344.0), Vector2(529.0, -341.6), Vector2(560.0, -345.6), Vector2(565.5, -352.0), Vector2(571.0, -366.0), Vector2(576.4, -385.6), Vector2(573.6, -391.4),
	Vector2(564.4, -402.4), Vector2(560.8, -416.0), Vector2(556.0, -419.0), Vector2(546.0, -418.0), Vector2(538.6, -414.0)]      # (on from it, the peat yard of industrial_antigua.gd: no further than its edge)
const ALTO_ORUJO := 3.95
const TORRETAS := {"horno": Vector2(584.6, -363.4), "solares": Vector2(644.6, -341.6)}
const CARTEL_H := "HORNO DE LEÑA"

var monte: Array = []                 # (the self-test) the heap's triangles
var torres: Array = []

static func _igual(p: Vector2, q: Vector2) -> bool:
	return absf(p.x - q.x) < 0.06 and absf(p.y - q.y) < 0.06
## the map's own faces drawn here in another way (world.gd asks; they stay solid)
static func quita_jb(ends: Vector4) -> bool:
	if ends.x < 480.0 or ends.x > 629.0 or ends.y < -394.0 or ends.y > -358.0 or MapData.town != "":
		return false
	var a := Vector2(ends.x, ends.y)
	var b := Vector2(ends.z, ends.w)
	for q: Array in [[NAVE_H[0], NAVE_H[1]], [NAVE_H[2], NAVE_H[3]], [NAVE_H[3], NAVE_H[0]], [NAVE_PO[0], NAVE_PO[1]], [NAVE_PO[1], NAVE_PO[2]], NAVE_LA]:
		if (_igual(q[0], a) and _igual(q[1], b)) or (_igual(q[0], b) and _igual(q[1], a)):
			return true
	return false

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_JB:
		var place = load("res://scripts/juan_buen.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## the west wall of Juan XXIII at that z
static func o(z: float) -> Vector2:
	return O_SUR.lerp(O_NORTE, (z - O_SUR.y) / (O_NORTE.y - O_SUR.y))
## a point of a line at that x
static func en_x(l: Array, x: float) -> Vector2:
	return (l[0] as Vector2).lerp(l[1], (x - l[0].x) / (l[1].x - l[0].x))
static func en_z(l: Array, z: float) -> Vector2:
	return (l[0] as Vector2).lerp(l[1], (z - l[0].y) / (l[1].y - l[0].y))
## out of the middle of Buen Suceso at that x: `d` to the south
static func bs(x: float, d: float) -> Vector2:
	var l: Array = [EJE_BS[0], EJE_BS[1]] if x < EJE_BS[1].x else [EJE_BS[1], EJE_BS[2]]
	var u: Vector2 = (l[1] - l[0]).normalized()
	return en_x(l, x) + Vector2(-u.y, u.x) * d

static func farolas(which: String) -> Array:
	match which:
		"orujo":
			return [e(-345.0) + Vector2(-1.4, 0.0), e(-386.0) + Vector2(-1.4, 0.0)]
		"solares":
			return [bs(549.0, 4.15), bs(572.0, 4.15), bs(594.5, 4.15), bs(613.5, 4.15), bs(634.5, 4.15)]
	return []

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "JuanBuen_" + which
	what = "Juan XXIII and Buen Suceso, " + which
	set_meta("weeds_by_ring", true)          # (matojos.gd: the plots keep their dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["orujo"] = W._tmat(0x3d3330, "tierra", 2.9)      # (the peat yard's own, industrial_antigua.gd)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["asfalto_viejo"] = W._tmat(0x8f8b87, "asphalt", 3.4)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	_mats["cal"] = Tex.mat("painted_plaster_wall", Color(1.12, 1.04, 0.9))
	_mats["gris"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["revoco"] = Tex.mat("painted_plaster_wall", Color(0.77, 0.75, 0.7))
	_mats["revoco_bajo"] = Tex.mat("painted_plaster_wall", Color(0.67, 0.645, 0.59))
	_mats["pardo"] = Tex.mat("painted_plaster_wall", Color(0.86, 0.78, 0.67))
	_mats["pardo_bajo"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.67, 0.58))
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["fibro"] = _sheets(Color.WHITE)
	var orange: String = Tex.pick("brick_orange")
	var tints: bool = Tex.info(orange.get_slice("@", 0))["tint"]
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.84, 0.72) if tints else Color.WHITE)
	_mats["ladrillo_viejo"] = Tex.mat(orange, Color(0.93, 0.78, 0.7) if tints else Color(0.92, 0.9, 0.88))
	lane = [[EJE[1], EJE[2], 3.75], [EJE_BS[0], EJE_BS[1], 3.75], [EJE_BS[1], EJE_BS[2], 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in farolas(parte):
		_lamp(p)
		home()
		_commit()
	for p: Vector2 in feet:                  # (who strolls goes round the lamps and the poles)
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

# ---------------- pieces ----------------
func _piel(x0: float, x1: float, y0: float, y1: float, z: float, key, per := 1.6) -> void:
	pieces += 1
	quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), key, Vector3(0, 0, 1),
		[Vector2(x0, -y0) / per, Vector2(x1, -y0) / per, Vector2(x1, -y1) / per, Vector2(x0, -y1) / per] if _con_uv(key) else null)

func _suelo(ring: Array, key: String, lift := 0.02, id := "") -> void:
	_lay(ring.duplicate(), key, lift)
	_no_furniture(ccw(ring.duplicate()))
	if id != "":
		W.street_plots.append({"id": "juan_buen_" + id, "cleared": ccw(ring.duplicate())})      # (matojos.gd: no dry plants on it)

## stains, bare patches and lighter flakes along a wall
func _desconchones(a: Vector2, b: Vector2, y0: float, y1: float, key, n: int, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var d := (b - a).normalized()
	var ln := a.distance_to(b)
	for i in n:
		var s := rng.randf_range(0.3, ln - 2.2)
		var y := rng.randf_range(y0, y1)
		for k in 3:                              # (three bits one against another: never a plain rectangle)
			var s0 := s + k * 0.5 + rng.randf_range(-0.08, 0.08)
			var lo := y + rng.randf_range(-0.16, 0.12)
			_cinta(a + d * s0, a + d * (s0 + rng.randf_range(0.42, 0.62)), lo, minf(lo + rng.randf_range(0.18, 0.42), y1 + 0.3), 0.012 + 0.0035 * k, key)

## a tuft of green, broad leaves
func _verde(p: Vector2, tall: float, rng: RandomNumberGenerator) -> void:
	pieces += 1
	var hex: int = [0x4f7a35, 0x5f8a3c, 0x446b30, 0x7d9148][rng.randi() % 4]
	for i in 5:
		var t := rng.randf() * TAU
		var d := Vector3(cos(t), 0.0, sin(t))
		var side := Vector3(-d.z, 0.0, d.x) * tall * 0.3
		var foot := MapData.at(p, 0.01) + d * tall * 0.08
		var tip := foot + d * tall * 0.75 + Vector3.UP * tall * rng.randf_range(0.5, 0.95)
		for s: float in [1.0, -1.0]:
			tri(foot - side * 0.4, foot + side, tip, hex, (d * s + Vector3.UP * 0.8).normalized())

func _prado(ring: Array, n: int, seed_n: int, lo := 0.3, hi := 0.75, green := 0.8) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var poly := PackedVector2Array(ring)
	var bx := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bx = bx.expand(q)
	var left := n
	for i in n * 6:
		var p := bx.position + Vector2(rng.randf() * bx.size.x, rng.randf() * bx.size.y)
		if left > 0 and Geometry2D.is_point_in_polygon(p, poly):
			left -= 1
			if rng.randf() < green:
				_verde(p, rng.randf_range(lo, hi), rng)
			else:
				_tuft(p, rng.randf_range(lo, hi), rng)

## a lattice tower with its transformer, as the electricity company left them inside the yards
func _torreta(p: Vector2, turn: float) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	box(-0.75, -0.3, -0.75, 1.5, 0.55, 1.5, 0xa8a296)
	var tall := 10.2
	var iron := 0x8d959a
	var wide := func(h: float) -> float: return lerpf(0.5, 0.2, h / tall)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			bar(Vector3(0.5 * sx, 0.2, 0.5 * sz), Vector3(0.2 * sx, tall, 0.2 * sz), 0.075, 0.075, iron)
	var levels := 9
	for i in levels:
		var h0 := 0.3 + (tall - 0.4) * i / levels
		var h1 := 0.3 + (tall - 0.4) * (i + 1) / levels
		var w0: float = wide.call(h0)
		var w1: float = wide.call(h1)
		var s := 1.0 if i % 2 else -1.0
		for q: Array in [[Vector3(-w0 * s, h0, w0), Vector3(w1 * s, h1, w1)], [Vector3(w0 * s, h0, -w0), Vector3(-w1 * s, h1, -w1)], [Vector3(w0, h0, w0 * s), Vector3(w1, h1, -w1 * s)], [Vector3(-w0, h0, -w0 * s), Vector3(-w1, h1, w1 * s)]]:
			bar(q[0], q[1], 0.04, 0.04, iron)
	for h: float in [tall - 0.25, tall - 1.7]:              # the arms and their insulators
		box(-1.25, h, -0.06, 2.5, 0.1, 0.12, iron)
		for x: float in [-1.15, 0.0, 1.15]:
			drum(Vector3(x, h + 0.1, 0.0), 0.06, 0.04, 0.24, 0x7a4632, 6)
	box(-0.62, 6.1, 0.3, 1.24, 0.1, 0.9, iron)              # the transformer on its shelf
	box(-0.48, 6.2, 0.38, 0.96, 1.0, 0.66, 0x6f787c)
	for k in 6:
		box(-0.42 + k * 0.16, 6.28, 1.04, 0.05, 0.82, 0.1, 0x5d666a)
	for x: float in [-0.3, 0.0, 0.3]:
		drum(Vector3(x, 7.2, 0.7), 0.055, 0.035, 0.3, 0x7a4632, 6)
		bar(Vector3(x, 7.48, 0.7), Vector3(x * 3.6, tall - 1.45, 0.0), 0.02, 0.02, 0x2b2b2d)
	home()
	solid(Vector3(p.x, y + 5.0, p.y), Vector3(1.0, 10.4, 1.0), turn)
	torres.append(p)

## the railing: black bars with their points over a low white wall (`foot` 0: a gate, its lower part of sheet)
func _reja(a: Vector2, b: Vector2, foot: float) -> void:
	var hex := 0x33291f
	var n := maxi(1, roundi(a.distance_to(b) / 2.4))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var run := face(p, q)
		var y := _span(p, q)
		var y0 := y.y + (foot if foot > 0.0 else 0.09)
		if foot > 0.0:
			box(0.0, y.x - 0.4, -0.24, run, y0 - y.x + 0.4, 0.24, "blanco")
			box(-0.01, y0 - 0.002, -0.27, run + 0.02, 0.05, 0.3, 0xd3cfc4)
		else:
			box(0.05, y0, -0.15, run - 0.1, 0.55, 0.04, 0x4a4038)
		var top := y0 + (1.62 if foot > 0.0 else 1.98)
		for h: float in [y0 + 0.14, top - 0.2]:
			box(0.0, h, -0.145, run, 0.045, 0.03, hex)
		var m := roundi(run / 0.15)
		for k in m:
			var x := run * (k + 0.5) / m
			box(x - 0.011, y0 + 0.05, -0.141, 0.022, top - y0 - 0.05, 0.022, hex)
			tri(Vector3(x - 0.03, top - 0.01, -0.13), Vector3(x + 0.03, top - 0.01, -0.13), Vector3(x, top + 0.12, -0.13), hex, Vector3(0, 0, 1))
			tri(Vector3(x + 0.03, top - 0.01, -0.13), Vector3(x - 0.03, top - 0.01, -0.13), Vector3(x, top + 0.12, -0.13), hex, Vector3(0, 0, -1))
		box(-0.05, y.x - 0.2, -0.18, 0.1, top - y.x + 0.28, 0.1, hex)
		ball(Vector3(0.0, top + 0.14, -0.13), 0.07, hex, 1.0, 6, 4)
		solid(_xf * Vector3(run / 2.0, (y.x + top) / 2.0, -0.12), Vector3(run + 0.02, top - y.x + 0.6, 0.2), _xf.basis.get_euler().y)
	face(a, b)
	var ye := _h(b)
	box(a.distance_to(b) - 0.05, ye - 0.2, -0.18, 0.1, 2.15 + (foot if foot > 0.0 else 0.0), 0.1, hex)
	home()
	runs.append([a, b])

## a yield sign on its post, facing that way
func _ceda(p: Vector2, turn: float) -> void:
	home()
	var y := _h(p)
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, y, p.y))
	box(-0.03, -0.3, -0.06, 0.06, 2.85, 0.04, 0x81878b)
	for q: Array in [[0.45, 0.0, 0xc5352e], [0.29, 0.006, 0xfffcf4]]:
		var r: float = q[0]
		tri(Vector3(0, 2.2 - r * 1.0, q[1]), Vector3(r * 0.95, 2.2 + r * 0.6, q[1]), Vector3(-r * 0.95, 2.2 + r * 0.6, q[1]), q[2], Vector3(0, 0, 1))
	tri(Vector3(0, 1.75, -0.012), Vector3(-0.43, 2.47, -0.012), Vector3(0.43, 2.47, -0.012), 0x81878b, Vector3(0, 0, -1))
	home()
	solid(MapData.at(p, 1.3), Vector3(0.08, 2.6, 0.08))
	feet.append(p)

func _monton_s(p: Vector2, r: float, tall: float, key: String) -> void:
	home()
	ball(Vector3(p.x, _h(p) - 0.25, p.y), r, key, tall / r, 12, 6)
	solid(Vector3(p.x, _h(p) + tall * 0.3, p.y), Vector3(r * 1.25, tall * 0.9, r * 1.25))

# ---------------- Juan XXIII, the west side ----------------
static func prado_o() -> Array:
	return [Vector2(488.6, -379.2), Vector2(500.0, -381.9), o(-382.4), o(-398.6), Vector2(488.7, -396.2)]
func _suelo_poniente() -> void:
	_suelo([o(-375.9), o(-382.3), Vector2(500.0, -381.8), Vector2(488.6, -379.0), Vector2(488.2, -378.0), Vector2(481.0, -376.9), Vector2(476.0, -375.7), Vector2(476.2, -368.0), Vector2(483.2, -369.1), Vector2(510.8, -373.6)], "tierra_n4", 0.02, "carril")
	_suelo([o(-419.1), o(-426.8), Vector2(506.4, -425.2), Vector2(483.7, -423.2), Vector2(478.0, -422.6), Vector2(478.0, -415.0), Vector2(492.0, -416.3)], "tierra_n4", 0.02, "cierva")
	W.street_plots.append({"id": "juan_buen_prado", "cleared": ccw(prado_o())})

func _obra_poniente() -> void:
	var low := 2.85
	# the yard of the corner: two gates in its brick wall, a pier and a concrete post at its end
	_pared(o(-350.45), o(-352.4), 3.0, "ladrillo_tapia", 0x9a5b41)
	_portalon(o(-352.4), o(-357.0), 2.7, 0x8b9398, 0x5c6266, 0.0, 0.1)
	_pared(o(-357.0), o(-358.2), 3.0, "ladrillo_tapia", 0x9a5b41)
	_portalon(o(-358.2), o(-361.0), 2.6, 0xa39a8a, 0x6d665a, 0.0, 0.1)
	_pared(o(-361.0), o(-375.2), low, "ladrillo_tapia", 0x9a5b41)
	_cinta(o(-361.2), o(-375.0), -0.4, 0.42, 0.012, "ladrillo_viejo")
	_pilar(o(-375.2), o(-376.0), 0.5, low + 0.3, 0.45, "ladrillo_tapia", 0x9a5b41)
	_pared(o(-375.7) + Vector2(-0.35, 0.0), Vector2(511.0, -373.75), low, "ladrillo_tapia", 0x9a5b41)
	# the nave at the end of the green plot, in brick on that side
	var ln := face(NAVE_PO[1], NAVE_PO[2])
	var y := _span(NAVE_PO[1], NAVE_PO[2])
	_piel(0.0, ln, y.x - 0.5, y.y + 3.0, 0.012, "ladrillo_viejo", 2.6)
	_piel(0.0, ln, y.y + 3.0, 14.95, 0.012, "gris", 2.6)
	box(0.0, y.y + 2.95, 0.0, ln, 0.1, 0.05, 0x8a8378)
	ln = face(NAVE_PO[0], NAVE_PO[1])
	y = _span(NAVE_PO[0], NAVE_PO[1])
	_piel(0.0, ln, y.x - 0.5, 14.95, 0.012, "gris", 2.6)
	_chapa(1.2, y.y + 0.04, 3.4, 3.0, 0x55708f, 0x3f566f, 0.02)
	home()
	# the plot's north wall, and the property behind it: low, a gate under its little roof, high to the corner
	_pared(Vector2(488.4, -396.5), o(-398.9), 3.0, "ladrillo_tapia", 0x9a5b41)
	_cinta(Vector2(488.4, -396.5), Vector2(500.0, -397.31), -0.4, 0.9, 0.012, "revoco_bajo")
	_pared(Vector2(488.15, -393.2), Vector2(488.4, -396.5), 3.0, "ladrillo_tapia", 0x9a5b41)
	_pared(o(-398.95), o(-402.0), 3.0, "ladrillo_tapia", 0x9a5b41)
	var g0 := o(-402.0)
	var g1 := o(-406.6)
	_portalon(g0, g1, 2.65, 0x463b34, 0x2f2925, 0.0, 0.18)
	ln = face(g0, g1)
	y = _span(g0, g1)
	for x: float in [-0.02, ln - 0.3]:
		box(x, y.x - 0.4, -0.3, 0.32, y.y - y.x + 3.35, 0.36, 0x8d877c)
	box(-0.35, y.y + 2.95, -0.55, ln + 0.7, 0.16, 0.95, 0x77716a)
	home()
	_pared(g1, o(-411.2), 3.0, "ladrillo_tapia", 0x9a5b41)
	_pared(o(-411.2), o(-418.8), 4.0, "ladrillo_tapia", 0x9d968a)
	var shed := [Vector2(525.3, -418.72), Vector2(524.2, -411.9), Vector2(493.4, -409.4), Vector2(492.2, -415.7)]
	var hi := -INF
	for p: Vector2 in shed:
		hi = maxf(hi, _h(p))
	_caja(shed, hi + 3.3, "ladrillo_viejo", "fibro", 0x8a8378)
	_pared(Vector2(492.4, -409.6), Vector2(488.5, -396.6), 2.4, "ladrillo_viejo", 0x9a5b41)
	trees_put.append([497.0, -402.6, 0, 0.8, 0.7])
	# the green of the plot, and what grows along the walls
	_prado(prado_o(), 210, 2801)
	var out := Vector2(0.985, 0.155)
	_matas([[o(-361.2) + out * 0.13, o(-375.0) + out * 0.13, 1.6], [o(-407.0) + out * 0.13, o(-418.5) + out * 0.13, 1.3], [Vector2(511.0, -374.2), Vector2(500.5, -372.5), 0.5], [Vector2(494.0, -416.9), Vector2(524.0, -419.2), 0.6]], 2802)
	for p: Vector2 in [e(-348.6) + Vector2(-0.45, 0.0), o(-376.35) + Vector2(0.3, 0.0), o(-399.6) + Vector2(0.45, 0.0)]:
		_pole(p)
	_wires()

# ---------------- Juan XXIII, the east side: the winery's wall and its heap ----------------
func _suelo_orujo() -> void:
	W.street_plots.append({"id": "juan_buen_orujo", "cleared": ccw(ORUJO.duplicate())})
	_no_furniture(ccw(ORUJO.duplicate()))

func _obra_orujo() -> void:
	var dark := 0x5f574d
	_pared(TAPIA_B, ESQ[0], 2.3, "revoco")
	_cinta(TAPIA_B, ESQ[0], -0.5, 0.72, 0.02, "revoco_bajo")
	_canto(TAPIA_B, ESQ[0], 0.72, 0.0, 0.02, "revoco_bajo")
	_desconchones(e(-376.0), ESQ[0], 0.95, 1.95, "blanco", 13, 2811)
	_desconchones(e(-412.0), e(-378.0), 0.95, 1.9, "cal", 5, 2812)
	# the corner cut off, whiter, and the cream wall of Buen Suceso with its tiles on top
	_pared(ESQ[0], ESQ[1], 2.3, "blanco", dark)
	_cinta(ESQ[0], ESQ[1], -0.5, 0.86, 0.02, "revoco_bajo")
	_canto(ESQ[0], ESQ[1], 0.86, 0.0, 0.02, "revoco_bajo")
	_pared(ESQ[1], LIMITE, 2.55, "cal", 0xb08d6e)
	_desconchones(ESQ[1], LIMITE, 0.8, 2.1, "blanco", 15, 2813)
	_desconchones(ESQ[1], LIMITE, 0.0, 0.35, "revoco_bajo", 22, 2814)
	var n := 34                                  # (the coping's tiles, laid across)
	var d := (LIMITE - ESQ[1]).normalized()
	home()
	for i in n:
		var p: Vector2 = ESQ[1].lerp(LIMITE, (i + 0.5) / n)
		var q := p + Vector2(d.y, -d.x) * 0.31
		bar(MapData.at(p + Vector2(-d.y, d.x) * 0.09, 2.63), MapData.at(q, 2.68), 0.5, 0.05, 0xb98a68 if i % 3 else 0xa67a5c)
	# the bins, in a row at its foot
	var kinds := [0, 3, 2, 1, 0, 0]
	for i in kinds.size():
		var at: Vector2 = en_x([ESQ[1], LIMITE], 530.6 + i * 1.95 + (1.1 if i > 3 else 0.0)) + Vector2(-d.y, d.x) * 0.85
		_bin(at, at + Vector2(-d.y, d.x) * 3.0, kinds[i])
	_ceda(Vector2(524.6, -338.95), PI / 2.0)
	_monte()
	# the strip between the heap and the bakery: white sacks, rubble
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2815
	for i in 24:
		var z := -349.5 - i * 1.42
		var p := Vector2(lerpf(570.0, 577.0, (i % 3) / 2.0) + (-349.5 - z) * 0.05 + rng.randf_range(-0.4, 0.4), z)
		if Geometry2D.is_point_in_polygon(p, PackedVector2Array(ORUJO)):
			continue
		_xf = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), MapData.at(p, 0.0))
		var s := rng.randf_range(0.9, 1.15)
		box(-s / 2.0, -0.1, -s / 2.0, s, s + 0.05, s, 0xe6e4dc if i % 4 else 0xcfd3d2)
		solid(MapData.at(p, s / 2.0), Vector3(s, s, s), _xf.basis.get_euler().y)
	for q: Array in [[Vector2(569.0, -347.6), 2.0, 1.1], [Vector2(577.2, -349.4), 1.7, 0.9], [Vector2(579.0, -354.0), 1.4, 0.8]]:
		_monton_s(q[0], q[1], q[2], "escombro")
	# its boundary with the bakery, seen from both yards
	_pared(LIMITE, Vector2(579.3, -387.4), 2.4, "cal", 0xb9b2a4)
	_pared(Vector2(588.5, -388.0), Vector2(579.3, -387.4), 2.4, "cal", 0xb9b2a4)
	var out := Vector2(-0.985, -0.17)
	_matas([[e(-412.5) + out * 0.13, e(-342.0) + out * 0.13, 1.7], [ESQ[1] + Vector2(-d.y, d.x) * 0.13, LIMITE + Vector2(-d.y, d.x) * 0.13, 1.8]], 2816)

## how high the heap is there (below the ground outside it): steep at its edge, uneven on top
static func alto(p: Vector2) -> float:
	var ring := PackedVector2Array(ORUJO)
	var near := INF
	for i in ring.size():
		near = minf(near, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
	if not Geometry2D.is_point_in_polygon(p, ring):
		return -0.35 - near * 0.2
	var top := ALTO_ORUJO + 0.32 * sin(p.x * 0.21 + p.y * 0.09) + 0.24 * sin(p.y * 0.33 - p.x * 0.07) + 0.12 * sin(p.x * 1.1 + p.y * 0.8)
	return minf(top, near * 1.32 + 0.12 * sin(p.x * 1.7) * sin(p.y * 1.3))

func _monte() -> void:
	home()
	pieces += 1
	var ring := PackedVector2Array(ORUJO)
	var step := 1.7
	var bx := Rect2(ring[0], Vector2.ZERO)
	for q in ring:
		bx = bx.expand(q)
	bx = bx.grow(step)
	var nx := ceili(bx.size.x / step)
	var nz := ceili(bx.size.y / step)
	var pts_m: Array = []
	var ups: Array = []
	for i in nx + 1:
		for j in nz + 1:
			var p := bx.position + Vector2(i, j) * step
			var up := alto(p)
			ups.append(up)
			pts_m.append(MapData.at(p, up))
	var faces := PackedVector3Array()
	for i in nx:
		for j in nz:
			var a := i * (nz + 1) + j
			for t: Array in [[a, a + nz + 1, a + nz + 2], [a, a + nz + 2, a + 1]]:
				if maxf(ups[t[0]], maxf(ups[t[1]], ups[t[2]])) < 0.0:
					continue
				var v: Array = [pts_m[t[0]], pts_m[t[1]], pts_m[t[2]]]
				var nn: Vector3 = ((v[1] as Vector3) - v[0]).cross((v[2] as Vector3) - v[0]).normalized()
				tri(v[0], v[1], v[2], "orujo", nn if nn.y > 0.0 else -nn, [Vector2(v[0].x, v[0].z) / 2.9, Vector2(v[1].x, v[1].z) / 2.9, Vector2(v[2].x, v[2].z) / 2.9])
				faces.append_array(PackedVector3Array(v))
				monte.append(v)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)

# ---------------- Buen Suceso, the north side ----------------
func _suelo_horno() -> void:
	var yard := [LIMITE, FIN_H.lerp(LIMITE, 0.275), Vector2(602.1, -358.3), Vector2(601.0, -368.3), Vector2(600.9, -376.7), Vector2(590.2, -375.3), Vector2(580.7, -370.4)]
	_suelo(yard, "tierra_n4", 0.012, "horno")
	_lay([en_x([LIMITE, FIN_H], 590.5) + Vector2(0, -0.1), en_x([LIMITE, FIN_H], 596.7) + Vector2(0, -0.1), Vector2(597.2, -358.0), Vector2(599.8, -366.0), Vector2(600.2, -376.4), Vector2(591.4, -375.3), Vector2(591.8, -366.0), Vector2(590.2, -357.0)], "asfalto_viejo", 0.03)

func _obra_horno() -> void:
	var l := [LIMITE, FIN_H]
	# the railing and its wide gate, with the board
	_reja(en_x(l, 582.75), en_x(l, 590.4), 0.42)
	_reja(en_x(l, 590.4), en_x(l, 596.8), 0.0)
	_reja(en_x(l, 596.8), en_x(l, 603.4), 0.42)
	var ln := face(en_x(l, 590.4), en_x(l, 596.8))
	var y := _span(en_x(l, 590.4), en_x(l, 596.8))
	box(0.35, y.y + 1.12, -0.1, 1.15, 0.72, 0.03, 0xf2f0e8)
	_sign(CARTEL_H, Vector3(0.925, y.y + 1.6, -0.066), 64, 0x2a2622, 0.0021)
	_sign("PAN DEL DÍA", Vector3(0.925, y.y + 1.32, -0.066), 64, 0x2a2622, 0.0018)
	home()
	# its brick side, and the shed's
	_pared(Vector2(602.2, -358.1), en_x(l, 603.65) + Vector2(0.0, -0.3), 2.9, "ladrillo_viejo", 0x9a5b41)
	ln = face(NAVE_LA[0], NAVE_LA[1])
	y = _span(NAVE_LA[0], NAVE_LA[1])
	_piel(0.0, ln, y.x - 0.5, 10.18, 0.012, "ladrillo_viejo", 2.6)
	home()
	# the green gate at the back
	var b0 := Vector2(580.75, -370.6)
	var b1 := Vector2(590.15, -375.2)
	_pared(b0, b0.lerp(b1, 0.3), 2.5, "blanco")
	_pilar(b0.lerp(b1, 0.3), b1, 0.4, 2.8, 0.4, "blanco")
	_portalon(b0.lerp(b1, 0.34), b0.lerp(b1, 0.82), 2.5, 0x3f7d4a, 0x2f5f39)
	_pared(b0.lerp(b1, 0.82), b1, 2.5, "blanco")
	_nave_h()
	trees_put.append([598.9, -356.4, 0, 0.72, 0.3])
	trees_put.append([599.2, -363.0, 0, 0.85, 1.9])
	var t: Vector2 = TORRETAS["horno"]
	_torreta(t, 0.13)
	home()
	box(t.x + 0.9, _h(t) - 0.3, t.y - 0.5, 1.1, 2.5, 1.0, "ladrillo_viejo")
	box(t.x + 0.82, _h(t) + 2.2, t.y - 0.58, 1.26, 0.1, 1.16, 0x9a9488)
	solid(Vector3(t.x + 1.45, _h(t) + 1.0, t.y), Vector3(1.1, 2.6, 1.0))
	_prado([Vector2(583.4, -347.0), Vector2(589.6, -347.9), Vector2(589.2, -368.0), Vector2(582.0, -368.0)], 90, 2821, 0.2, 0.55, 0.45)
	# the yard next to bs_43: a gate under its lintel, brick over a grey foot
	var c0 := en_x(l, 603.65)
	var c1 := en_x(l, 607.85)
	_pilar(c0, FIN_H, 0.5, 3.0, 0.4, "gris")
	_portalon(en_x(l, 604.15), en_x(l, 607.3), 2.75, 0x8d969b, 0x5c6266, 0.0, 0.06)
	_pilar(en_x(l, 607.3), FIN_H, 0.55, 3.0, 0.4, "gris")
	face(c0, c1)
	y = _span(c0, c1)
	box(0.0, y.y + 2.78, -0.34, c0.distance_to(c1), 0.3, 0.385, "gris")
	home()
	_pared(c1, CASA_H, 3.1, "ladrillo_tapia", 0x9a5b41)
	_cinta(c1, CASA_H, -0.5, 0.78, 0.015, "gris")
	# from bs_43 to the big house: panels of open brickwork, two gates
	_pared(CELO[0], en_x(CELO, 634.5), 3.1, "ladrillo_tapia", 0xa4623f)
	for q: Array in [[622.6, 2.0], [626.6, 2.3], [630.3, 1.6], [632.8, 1.05]]:
		_celosia_l(en_x(CELO, q[0]), en_x(CELO, float(q[0]) + float(q[1])))
	ln = face(en_x(CELO, 629.2), en_x(CELO, 630.1))
	y = _span(en_x(CELO, 629.2), en_x(CELO, 630.1))
	box(0.06, y.y + 0.95, 0.0, 0.72, 0.62, 0.03, 0xdcdad2)
	box(0.12, y.y + 1.02, 0.03, 0.6, 0.48, 0.012, 0xb9bcb8)
	home()
	var g0 := en_x(CELO, 634.5)
	var g1 := en_x(CELO, 636.75)
	_portalon(g0, g1, 2.7, 0x929b97, 0x6a716e, 0.0, 0.05)
	ln = face(g0, g1)
	y = _span(g0, g1)
	roof([Vector3(-0.25, y.y + 3.12, -0.5), Vector3(ln + 0.25, y.y + 3.12, -0.5), Vector3(ln + 0.25, y.y + 2.82, 0.34), Vector3(-0.25, y.y + 2.82, 0.34)])
	box(-0.1, y.y + 2.72, -0.4, ln + 0.2, 0.09, 0.62, 0xa4623f)
	home()
	_pilar(g1, CELO[1], 0.4, 2.95, 0.4, "ladrillo_tapia", 0xa4623f)
	_portalon(en_x(CELO, 637.15), en_x(CELO, 640.0), 2.5, 0x6b4028, 0x4c2d1c, 0.0, 0.05)
	_pared(en_x(CELO, 640.0), CELO[1], 2.8, "ladrillo_tapia", 0xa4623f)
	var out := Vector2(-0.13, 0.99)
	_matas([[LIMITE + out * 0.13, en_x(l, 590.0) + out * 0.13, 0.9], [en_x(l, 597.0) + out * 0.13, en_x(l, 603.0) + out * 0.13, 0.8], [CELO[0] + out * 0.13, en_x(CELO, 634.0) + out * 0.13, 1.6]], 2822)
	for p: Vector2 in [en_x(l, 583.1) + out * 0.4, en_x(l, 610.6) + out * 0.4, en_x(CELO, 636.95) + out * 0.42]:
		_pole(p)
	_wires()

## a panel of bricks laid with gaps: darker, with rows of holes
func _celosia_l(a: Vector2, b: Vector2) -> void:
	var ln := face(a, b)
	var y := _span(a, b).y
	pieces += 1
	_piel(0.0, ln, y + 0.62, y + 2.42, 0.012, "ladrillo_viejo", 1.6)
	var cols := roundi(ln / 0.24)
	for r in 13:
		for k in cols - (r % 2):
			var x := ln * (k + 0.5 + 0.5 * (r % 2)) / cols
			var h := y + 0.69 + r * 0.135
			quad(Vector3(x - 0.055, h, 0.022), Vector3(x + 0.055, h, 0.022), Vector3(x + 0.055, h + 0.062, 0.022), Vector3(x - 0.055, h + 0.062, 0.022), 0x3a2620, Vector3(0, 0, 1))
	home()

## the bakery's nave: whitewash and a sheet roof over the map's block, the porch before it
func _nave_h() -> void:
	var eave := 11.0
	var lo := INF
	for p: Vector2 in NAVE_H:
		lo = minf(lo, _h(p))
	for i: int in [0, 2, 3]:
		var ln := face(NAVE_H[i], NAVE_H[(i + 1) % 4])
		_piel(0.0, ln, lo - 0.6, eave, 0.012, "blanco", 2.6)
		if i != 2:
			_piel(0.0, ln, lo - 0.6, _span(NAVE_H[i], NAVE_H[(i + 1) % 4]).y + 0.6, 0.024, "gris", 2.6)
	home()
	var r0: Vector2 = (NAVE_H[0] + NAVE_H[3]) / 2.0
	var r1: Vector2 = (NAVE_H[1] + NAVE_H[2]) / 2.0
	var ridge := eave + 1.15
	var u := (r0 - r1).normalized()
	tri(Vector3(NAVE_H[3].x, eave, NAVE_H[3].y), Vector3(NAVE_H[0].x, eave, NAVE_H[0].y), Vector3(r0.x, ridge, r0.y), "blanco", Vector3(u.x, 0, u.y), [Vector2(0, 0), Vector2(4.8, 0), Vector2(2.4, -0.45)] if _con_uv("blanco") else null)
	for q: Array in [[NAVE_H[0], NAVE_H[1]], [NAVE_H[3], NAVE_H[2]]]:
		var out: Vector2 = ((q[0] as Vector2) - r0).normalized() * 0.4
		var p0: Vector2 = q[0] + out + u * 0.25
		var p1: Vector2 = q[1] + out
		roof([Vector3(p0.x, eave - 0.02, p0.y), Vector3(p1.x, eave - 0.02, p1.y), Vector3(r1.x, ridge + 0.05, r1.y), Vector3((r0 + u * 0.25).x, ridge + 0.05, (r0 + u * 0.25).y)], "fibro")
	var w0 := face(NAVE_H[0], NAVE_H[1])
	var y := _span(NAVE_H[0], NAVE_H[0].lerp(NAVE_H[1], 0.5)).y
	# the porch: posts, its sheet, a green door, two windows, a bench of crates
	for k in 6:
		box(1.4 + k * 3.1, y - 0.6, 2.3, 0.18, 3.4, 0.18, 0xefece2)
		solid(_xf * Vector3(1.49 + k * 3.1, y + 1.3, 2.39), Vector3(0.2, 3.4, 0.2), _xf.basis.get_euler().y)
	box(1.2, y + 2.72, 2.28, 16.1, 0.14, 0.22, 0x9aa19f)
	roof([Vector3(1.0, y + 3.2, 0.03), Vector3(17.5, y + 3.2, 0.03), Vector3(17.5, y + 2.86, 2.75), Vector3(1.0, y + 2.86, 2.75)], "fibro")
	_chapa(9.0, y + 0.03, 2.4, 2.4, 0x3f7d4a, 0x2f5f39, 0.02)
	for x: float in [3.4, 13.6]:
		box(x - 0.08, y + 0.92, 0.024, 1.56, 1.16, 0.03, 0xd8d4c8)
		box(x, y + 1.0, 0.05, 1.4, 1.0, 0.02, 0x2b3640)
		box(x + 0.68, y + 1.0, 0.06, 0.05, 1.0, 0.03, 0xd8d4c8)
	for k in 3:
		box(6.0 + k * 0.62, y, 0.2, 0.55, 0.36, 0.4, 0xb98a4e)
	home()

# ---------------- Buen Suceso, the south side ----------------
func _suelo_solares() -> void:
	_suelo([en_x(RS, 646.6) + Vector2(0.6, 0.3), Vector2(658.5, -345.5), Vector2(660.7, -330.0), Vector2(657.0, -326.0), Vector2(651.8, -325.6)], "cemento_viejo", 0.03, "blanco")

func _obra_solares() -> void:
	var cap := 0x8f8576
	# the corner plot: the old wall along both streets, its corner of bare stone
	_pared(JS[0], en_z(JS, -308.5), 2.45, "pardo", cap)
	_pared(en_z(JS, -305.2), JS[1], 2.5, "pardo", cap)
	_pared(KS[1], JS[0], 2.4, "pardo", cap)
	_pared(KS[0], KS[1], 2.4, "pardo", cap)
	for q: Array in [[JS[0], en_z(JS, -308.8), 2831], [en_z(JS, -301.5), JS[1], 2832], [KS[0], KS[1], 2833]]:
		_desconchones(q[0], q[1], 1.1, 2.0, "cal", 5, q[2])
		_desconchones(q[0], q[1], 0.0, 0.5, "pardo_bajo", 9, int(q[2]) + 10)
	_cinta(KS[1], JS[0], 0.0, 2.38, 0.022, "escombro")
	# the gate between two whitewashed buttresses with round shoulders, the white door by it
	var g0 := en_z(JS, -308.5)
	var g1 := en_z(JS, -305.2)
	_portalon(g0, g1, 2.5, 0x5f6e80, 0x434e5b, 0.0, 0.12)
	for q: Array in [[g0, g1, -1.0], [g1, g0, 1.0]]:
		var a: Vector2 = q[0]
		face(g0, g1)
		var x := 0.0 if float(q[2]) < 0.0 else g0.distance_to(g1)
		var y := _h(a)
		var s: float = q[2]
		var shape := PackedVector2Array([Vector2(x - 0.12 * s, y - 0.4), Vector2(x + 1.05 * s, y - 0.4), Vector2(x + 1.05 * s, y + 2.35)])
		for k in 6:
			var t := PI / 2.0 * k / 5.0
			shape.append(Vector2(x + (0.35 + 0.7 * cos(t)) * s, y + 2.35 + 0.72 * sin(t)))
		shape.append(Vector2(x - 0.12 * s, y + 3.07))
		if Geometry2D.is_polygon_clockwise(shape):
			shape.reverse()
		slab(shape, 0.16, 0.42, "blanco")
		solid(_xf * Vector3(x + 0.46 * s, y + 1.4, -0.05), Vector3(1.17, 3.2, 0.42), _xf.basis.get_euler().y)
	home()
	var d0 := en_z(JS, -303.2)
	face(d0, JS[1])
	_puerta(0.0, _span(d0, en_z(JS, -302.2)).y + 0.04, 0.95, 2.02, 0xe9ebea, 0xd5d2c8, 0.02)
	home()
	# the block walls inside, back to the houses of the Calle de la Soledad
	_tapia(Vector2(516.8, -302.1), Vector2(560.5, -302.0), 1.9, false, "bloque", 7.4)
	_tapia(Vector2(557.3, -312.1), Vector2(560.6, -302.1), 1.9, false, "bloque", 5.2)
	_tapia(Vector2(560.7, -301.9), Vector2(565.0, -281.4), 1.9, false, "bloque", 7.0)
	for q: Array in [[524.6, -320.6, 0.85, 0.2], [529.4, -323.4, 0.8, 1.1], [523.2, -314.4, 0.75, 2.0], [533.0, -316.8, 0.8, 3.0]]:
		trees_put.append([q[0], q[1], 0, q[2], q[3]])
	home()
	for q: Array in [[526.2, -322.4, 1.3], [531.6, -324.6, 1.1], [523.4, -317.6, 1.2]]:
		ball(MapData.at(Vector2(q[0], q[1]), 0.6), q[2], "arbusto", 1.0, 9, 5)
	_prado([Vector2(522.0, -322.0), Vector2(535.0, -325.5), Vector2(552.0, -311.0), Vector2(558.0, -303.5), Vector2(518.5, -303.5)], 120, 2834, 0.25, 0.6, 0.5)
	# the long plot: the red gate, low blocks with a few bricks among them
	var r := RS
	_tapia(en_x(r, 585.6), en_x(r, 583.0), 2.9, false, "bloque", 6.0)
	var ln := face(en_x(r, 585.6), en_x(r, 583.0))
	var y := _span(en_x(r, 585.6), en_x(r, 583.0))
	box(1.1, y.y + 0.75, 0.0, 0.62, 0.85, 0.16, 0xe2e1da)
	home()
	_pilar(en_x(r, 591.35), en_x(r, 585.6), 0.5, 3.05, 0.4, "bloque")
	_portalon(en_x(r, 590.85), en_x(r, 586.05), 2.85, 0x8c3728, 0x6a2a1f, 0.0, 0.06)
	_pilar(en_x(r, 586.05), en_x(r, 583.0), 0.45, 3.05, 0.4, "bloque")
	face(en_x(r, 591.3), en_x(r, 585.6))
	y = _span(en_x(r, 591.3), en_x(r, 585.6))
	var iron := 0x5b4538
	for x: float in [0.25, 5.45]:
		bar(Vector3(x, y.y + 3.0, -0.12), Vector3(x + 0.06, y.y + 4.75, -0.12), 0.07, 0.07, iron)
	var prev := Vector3(0.31, y.y + 4.7, -0.12)
	for k in range(1, 7):
		var t := k / 6.0
		var next := Vector3(lerpf(0.31, 5.51, t), y.y + 4.7 - 1.1 * t * (1.0 - t), -0.12)
		bar(prev, next, 0.03, 0.03, 0x232326)
		prev = next
	_cartel("SE VENDE", 0.55, y.y + 2.35, 0.95, 0.5, 0xf4f3ee, 0xb3241e, 0.05)
	home()
	_tapia(en_x(r, 646.9), en_x(r, 591.35), 1.95, false, "bloque", 9.2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2835
	for x: float in [593.2, 603.0, 617.4, 624.0, 639.5]:      # (a course of brick here and there, where a pier was tied in)
		face(en_x(r, x + 0.4), en_x(r, x))
		var g := _h(en_x(r, x))
		for k in 5:
			box(0.05 + 0.1 * (k % 2), g + 0.2 + k * 0.36, 0.0, 0.24, 0.17, 0.12, 0xb8603e)
	home()
	_pila_losas(rng)
	_prado([Vector2(586.0, -333.0), Vector2(646.0, -340.5), Vector2(648.0, -318.0), Vector2(588.0, -305.0)], 230, 2836, 0.25, 0.6, 0.6)
	trees_put.append([613.4, -334.0, 0, 0.85, 0.9])
	trees_put.append([640.4, -337.6, 0, 0.75, 2.2])
	# the white yard by the last nave: its side, its wide gate between brick piers
	_tapia(en_x(r, 647.1) + Vector2(0.1, 0.35), Vector2(651.6, -325.4), 1.95, false, "bloque", 6.6)
	var p0 := en_x(r, 647.0)
	var p1 := Vector2(658.9, -346.05)
	_pilar(p1.lerp(p0, 0.24), p0, 0.6, 2.85, 0.5, "ladrillo_viejo", 0x9a5b41)
	_pared(p1, p1.lerp(p0, 0.24), 2.4, "ladrillo_viejo", 0x9a5b41)
	_portalon(p1.lerp(p0, 0.29), p1.lerp(p0, 0.93), 2.6, 0x8a857d, 0x5d5953, 0.0, 0.06)
	_pilar(p1.lerp(p0, 0.93), p0, 0.8, 2.85, 0.5, "ladrillo_viejo", 0x9a5b41)
	_torreta(TORRETAS["solares"], 0.13)
	var out := Vector2(0.13, -0.99)
	_matas([[en_x(r, 646.0) + out * 0.2, en_x(r, 592.0) + out * 0.2, 1.3], [KS[0] + out * 0.13, KS[1] + out * 0.13, 1.1], [JS[0] + Vector2(-0.14, 0.02), en_z(JS, -309.5) + Vector2(-0.14, 0.02), 1.1], [en_z(JS, -301.0) + Vector2(-0.14, 0.02), JS[1] + Vector2(-0.14, 0.02), 1.6]], 2837)
	_pole(Vector2(520.6, -326.2))

## paving slabs and pallets piled up in rows behind the low wall
func _pila_losas(rng: RandomNumberGenerator) -> void:
	for row in 3:
		for k in 9:
			if (row * 9 + k) % 7 == 3:
				continue
			var p := en_x(RS, 617.0 + k * 2.5) + Vector2(-0.35 * row, 3.0 + row * 2.6)
			if p.distance_to(Vector2(640.4, -337.6)) < 1.6 or p.distance_to(Vector2(613.4, -334.0)) < 1.6:
				continue
			_xf = Transform3D(Basis(Vector3.UP, 0.13 + rng.randf_range(-0.08, 0.08)), MapData.at(p, 0.0))
			var tall := 0.35 + 0.18 * ((k * 5 + row * 3) % 4)
			if (k + row) % 4 == 1:                   # (pallets)
				for q in 4:
					box(-0.6, q * 0.17, -0.5, 1.2, 0.03, 1.0, 0xa98455)
					box(-0.6, q * 0.17 + 0.03, -0.5, 1.2, 0.11, 0.1, 0x8d6b43)
					box(-0.6, q * 0.17 + 0.03, 0.4, 1.2, 0.11, 0.1, 0x8d6b43)
				tall = 0.68
			else:
				box(-0.6, -0.1, -0.45, 1.2, tall + 0.1, 0.9, 0xb7b1a4 if (k + row) % 2 else 0xa59f93)
				box(-0.57, tall, -0.42, 1.14, 0.07, 0.84, 0xc6c0b3)
			solid(MapData.at(p, tall / 2.0), Vector3(1.2, tall, 1.0), _xf.basis.get_euler().y)
	home()
