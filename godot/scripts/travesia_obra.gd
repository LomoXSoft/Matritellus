extends "res://scripts/esqueleto.gd"
## The concrete frame nobody finished on the corner of the Travesía de Santa Ana with the Calle de la Batalla del
## Salado (the user, 28 December 2026, through Texturas: «Pásaselo»): three level slabs on square pillars that run out
## over both streets, the ground floor shut with hollow red brick to over a man's head, a band of concrete round it and
## the dark above, the two floors over it open, with their brick partitions left toothed; rusted trusses lie on the top
## slab. In its first bay on the Batalla del Salado, by the white party wall over the garden next door, a red sheet
## door; at its north end on the Travesía, against the ochre house, an open way in under the slab with a car in it.
##
## The streets climb 1.7 m to its west end (the relief is the real one two and a half times over) and the slabs are
## level, as they are: the bricks of each bay step up with the street, as the real ones do.
##
## Everything is given on the map itself (the frame is the map's: `marco` stays as it is). Its outlines, pillars, beams
## and back walls are in travesia_obra_trazo.gd, fitted against the neighbours. The strip bds_sa96 of the map is its
## front on the Batalla del Salado: casas_calles.gd hands it over with ["obra"].
##
## Sources: Street View November 2024 from both streets, the aerial picture. Measured on them. Left out: the scrawls.

const T := preload("res://scripts/travesia_obra_trazo.gd")
const ID := "bds_sa96"
const BESIDE := ["tsa_6", "sta_pe", "sta_po", "sta_jp", "sta_j"]
const A_ := Vector2(706.9, 279.262)        # the front on the Batalla del Salado, from its west end...
const B_ := Vector2(736.6, 282.06)         # ...to the corner of the two streets...
const N_ := Vector2(746.8, 249.1)          # ...and up the Travesía to the ochre house
const JARDIN := Vector2(704.2, 279.01)     # where the garden wall next door ends on the map
const TOPS := [4.6, 7.5, 10.4]             # the slabs' tops over the level (the corner's ground)
const VUELO := [0.8, 0.8, 0.95]            # how far they run out over the streets
const VIGA_Y := TOPS[0] - SLAB - 0.003 - BEAM         # the underside of the first slab's beams
const PUERTA := 0x9a3b35                   # the red sheet doors...
const PUERTA_S := 0x7d2d29                 # ...and their louvres
const CERCHA := 0x6e3a2c                   # the red-brown steel
const POSTE_AM := 0xc9a227                 # the yellow posts of the safety rail
const VADO_T := [26.95, 33.5, 6.0]         # the way in on the Travesía: from, to (along it), how deep

var tops: Array = TOPS                     # (for the self-test)
var partitions := 0
var walls := 0
var front_spots: Array = []                # [middle of a shut bay on the map, out (unit)]
var coche = null                           # who looks after the car in the way in

static func levantar(world) -> Node3D:
	var e = load("res://scripts/travesia_obra.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "EsqueletoSantaAna"
	var ring := PackedVector2Array(T.BAJO)
	_encaja(ring, ID, BESIDE, "travesia_obra.gd")
	var lows := 99.0
	for l: Array in [[A_, B_], [B_, N_]]:
		for t in 13:
			lows = minf(lows, MapData.height((l[0] as Vector2).lerp(l[1], t / 12.0)))
	level = lows
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	marco = Transform3D.IDENTITY
	for p: Array in T.PILARES:
		_poste_ts(p)
	_losa(PackedVector2Array(T.LOSA1), TOPS[0])
	_losa(PackedVector2Array(T.LOSA2), TOPS[1])
	_losa(PackedVector2Array(T.LOSA3), TOPS[2])
	for k in T.VIGAS.size():
		var v: Array = T.VIGAS[k]
		for f in int(v[2]):
			_viga(_pie_ts(v[0]), _pie_ts(v[1]), float(TOPS[f]) - 0.002 * (k % 6))      # (where two cross, neither lies in the other's face)
	_viguetas()
	_bajos()
	_vado()
	_fondos()
	_plantas()
	_cubierta()
	_murete()
	_commit()
	_macizo(PackedVector2Array(T.MACIZO), TOPS[0])
	W.street_plots.append({"id": "travesia_obra", "cleared": _horario(T.BAJO)})      # (matojos.gd: no dry plants in it)
	coche = load("res://scripts/travesia_obra_coche.gd").new()
	coche.pon(world)

static func _horario(pts: Array) -> PackedVector2Array:      # (counter-clockwise, as parcela.gd's ccw leaves them)
	var p := PackedVector2Array(pts)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

## a place along each street and `d` out from the front (in with d < 0)
static func en_batalla(s: float, d := 0.0) -> Vector2:
	var u := (B_ - A_).normalized()
	return A_ + u * s + Vector2(-u.y, u.x) * d

static func en_travesia(t: float, d := 0.0) -> Vector2:
	var u := (N_ - B_).normalized()
	return B_ + u * t + Vector2(-u.y, u.x) * d

func _pie_ts(i: int) -> Vector2:
	return Vector2(T.PILARES[i][0], T.PILARES[i][1])

## the frames of the two fronts: x along the street, +z out to it
func _de_batalla() -> float:
	return _tramo(A_, B_)

func _de_travesia() -> float:
	return _tramo(B_, N_)

# ---------------- the frame ----------------
## a pillar, turned with its street, cut where each slab passes
func _poste_ts(p: Array) -> void:
	var q := Vector2(p[0], p[1])
	_xf = Transform3D(Basis(Vector3.UP, float(p[2])), Vector3(q.x, 0.0, q.y))
	var y := _tierra(q) - 1.2
	for k in int(p[3]):
		var top: float = float(TOPS[k]) - SLAB
		box(-PIL / 2.0, y, -PIL / 2.0, PIL, top - y, PIL, "hormigon")
		y = float(TOPS[k])
	pillars += 1

## the joists: across the Batalla del Salado in its wing, along the Travesía in the other
func _viguetas() -> void:
	var out := (en_travesia(0.0, 1.0) - B_)
	for wing: Array in [[T.SUR, A_, B_, [0.15, 4.6, 9.3, 14.3, 18.9, 25.5, 29.67]], [T.ESTE, B_ - out, B_, [0.85, -4.4, -9.6, -15.0]]]:
		_marco(wing[1], wing[2])
		var poly := PackedVector2Array()
		for q: Vector2 in wing[0]:
			poly.append(_propio(q))
		var lines: Array = []
		for x: float in wing[3]:
			lines.append(Vector2(x, 0.0))
		for top: float in TOPS:
			_nervios(poly, top, lines)
	marco = Transform3D.IDENTITY

# ---------------- the ground floor ----------------
func _bajos() -> void:
	for i in T.DE_FACHADA - 2:                    # (the last one is the way in)
		var a := _pie_ts(i)
		var b := _pie_ts(i + 1)
		var mid := (a + b) / 2.0
		var d := (b - a).normalized()
		var out := Vector2(-d.y, d.x)
		front_spots.append([mid + out * PIL / 2.0, out])
		if i == 0:
			_puerta_ts(a, b)
			continue
		var low := minf(_tierra(a), _tierra(b))
		var high := maxf(_tierra(a), _tierra(b))
		_pano(a, b, minf(low + 2.6, VIGA_Y - 0.45), 0)
		var ln := _tramo(a, b)
		box(PIL / 2.0 - 0.03, high + 0.85, 0.03, ln - PIL + 0.06, 0.28, 0.105, "hormigon")      # the band
	# the partitions behind them, toothed, and the walls that shut the back of what one sees over the bricks
	var under: float = TOPS[0] - SLAB - 0.004
	for s: float in [4.95, 9.65, 14.65, 19.25]:
		_tabique(en_batalla(s, -0.8), en_batalla(s, -5.0), _tierra(en_batalla(s, -3.0)) - 1.0, under)
	for t: float in [9.05, 13.55, 18.15, 22.65]:
		_tabique(en_travesia(t, -0.8), en_travesia(t, -5.0), _tierra(en_travesia(t, -3.0)) - 1.0, under)
	_tapa(en_batalla(1.6, -7.2), en_batalla(24.0, -7.2), under)
	_tapa(en_travesia(5.6, -7.2), en_travesia(26.4, -7.2), under)
	for q: Vector2 in [en_batalla(7.0, -1.6), en_batalla(16.8, -1.9), en_travesia(20.1, -1.4), en_travesia(11.4, -1.8)]:
		_puntal(q, _tierra(q) - 0.2, under)

## the first bay: the red sheet door by the party wall, brick up to the beam in the rest
func _puerta_ts(a: Vector2, b: Vector2) -> void:
	var foot := minf(_tierra(a), _tierra(b))
	var sill := _tierra(a.lerp(b, 0.28)) + 0.02
	var ln := _tramo(a, b)
	var x0 := 0.2
	var x1 := 2.35
	var head := minf(sill + 2.4, VIGA_Y - 0.03)
	box(x0, foot - 1.0, -0.02, x1 - x0, sill - foot + 1.0, 0.12, "hormigon")
	box(x1, foot - 1.0, -0.02, ln - PIL / 2.0 + 0.03 - x1, VIGA_Y - 0.004 - foot + 1.0, 0.12, "ladrillo")
	if VIGA_Y - head > 0.05:
		box(x0, head, -0.02, x1 - x0, VIGA_Y - 0.004 - head, 0.12, "ladrillo")
	_hojas_ts(x0, x1, sill, head, 0.03)

## a pair of leaves of red sheet with louvres at their head and foot, on the wall being built
func _hojas_ts(x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	var mid := (x0 + x1) / 2.0
	for l: Array in [[x0, mid - 0.006], [mid + 0.006, x1]]:
		box(l[0], y0, z, l[1] - l[0], y1 - y0, 0.05, PUERTA)
		for k in 5:
			for y: float in [y0 + 0.07 + k * 0.075, y1 - 0.11 - k * 0.075]:
				box(l[0] + 0.07, y, z + 0.05, l[1] - l[0] - 0.14, 0.035, 0.014, PUERTA_S)
		box(l[0] + 0.02, (y0 + y1) / 2.0 - 0.02, z + 0.05, l[1] - l[0] - 0.04, 0.04, 0.01, PUERTA_S)

## a brick partition from a (its toothed end) to b
func _tabique(a: Vector2, b: Vector2, y0: float, y1: float) -> void:
	var ln := _tramo(a, b)
	box(0.0, y0, -0.06, ln, y1 - y0, 0.12, "ladrillo")
	var y := y1 - 0.3
	while y > maxf(y0 + 0.1, y1 - 3.0):
		box(-0.13, y, -0.056, 0.135, 0.19, 0.112, "ladrillo")
		y -= 0.38
	partitions += 1
	_en_marco()

## a plain wall under a slab, along a street's back rooms, with the dark of two doorways
func _tapa(a: Vector2, b: Vector2, y1: float) -> void:
	var foot := minf(_tierra(a), _tierra(b)) - 1.0
	var ln := _tramo(a, b)
	box(0.0, foot, -0.12, ln, y1 - foot, 0.12, "ladrillo")
	for k: float in [0.22, 0.55, 0.83]:
		var g := _tierra(a.lerp(b, k))
		quad(Vector3(ln * k, g, 0.012), Vector3(ln * k + 0.95, g, 0.012), Vector3(ln * k + 0.95, g + 2.15, 0.012), Vector3(ln * k, g + 2.15, 0.012), HUECO, Vector3(0, 0, 1))
	walls += 1
	_en_marco()

func _puntal(q: Vector2, y0: float, y1: float) -> void:
	home()
	drum(Vector3(q.x, y0, q.y), 0.035, 0.035, (y1 - y0) * 0.55, HIERRO_O, 6)
	drum(Vector3(q.x, y0 + (y1 - y0) * 0.5, q.y), 0.024, 0.024, (y1 - y0) * 0.5, HIERRO_O, 6)
	box(q.x - 0.07, y1 - 0.012, q.y - 0.07, 0.14, 0.01, 0.14, HIERRO_O)

# ---------------- the way in on the Travesía ----------------
func _vado() -> void:
	var t0: float = VADO_T[0]
	var t1: float = VADO_T[1]
	var deep: float = VADO_T[2]
	var under: float = TOPS[0] - SLAB - 0.004
	var foot := minf(_tierra(en_travesia(t0)), _tierra(en_travesia(t1))) - 1.0
	_de_travesia()
	box(t0 - 0.2, foot, -deep - 0.12, 0.12, under - foot, deep - 0.18, "ladrillo")            # its two sides...
	box(t1 + 0.02, foot, -deep - 0.12, 0.12, under - foot, deep - 0.18, "ladrillo")
	box(t0 - 0.08, foot, -deep - 0.12, t1 - t0 + 0.1, under - foot, 0.12, "ladrillo")          # ...and its back, with another red door
	var g := maxf(_tierra(en_travesia(t0 + 1.2, -deep)), _tierra(en_travesia(t0 + 3.4, -deep))) + 0.035
	_hojas_ts(t0 + 1.0, t0 + 3.4, g, g + 2.4, -deep + 0.004)
	var end := B_.distance_to(N_)
	box(t1 + 0.35, foot, -0.17, end - t1 - 0.36, under - foot, 0.12, "ladrillo")               # (what is left up to the ochre house)
	# its floor of worn concrete, laid on the ground as it goes, from the asphalt's edge in
	home()
	var nt := 7
	var nd := 6
	var h := func(t: float, d: float) -> Vector3:
		var p := en_travesia(t, d)
		return Vector3(p.x, _tierra(p) + 0.03, p.y)
	for i in nt:
		for j in nd:
			var ta := lerpf(t0, t1, float(i) / nt)
			var tb := lerpf(t0, t1, float(i + 1) / nt)
			var da := lerpf(0.2, -deep, float(j) / nd)
			var db := lerpf(0.2, -deep, float(j + 1) / nd)
			var a: Vector3 = h.call(ta, da)
			var b: Vector3 = h.call(tb, da)
			var c: Vector3 = h.call(tb, db)
			var e: Vector3 = h.call(ta, db)
			tri(a, b, c, "hormigon", Vector3.UP)
			tri(a, c, e, "hormigon", Vector3.UP)
			if j == 0:
				var o := en_travesia(0.0, 1.0) - B_
				quad(a - Vector3.UP * 0.15, b - Vector3.UP * 0.15, b, a, "hormigon", Vector3(o.x, 0.0, o.y))
	_en_marco()

# ---------------- the walls that shut it behind ----------------
func _fondos() -> void:
	for w: Array in T.MUROS:
		var a := Vector2(w[0], w[1])
		var b := Vector2(w[2], w[3])
		var which := int(w[4])
		var foot := minf(_tierra(a), _tierra(b)) - 1.0
		var ln := _tramo(a, b)
		match which:
			1:           # the party wall over the garden: white, higher than the last slab, a strip of bare brick across it
				box(0.0, foot, -0.1, ln - 0.02, TOPS[2] + 0.22 - foot, 0.112, "encalado_ts")
				quad(Vector3(ln - 5.4, 6.55, 0.022), Vector3(ln - 0.5, 7.15, 0.022), Vector3(ln - 0.5, 7.85, 0.022), Vector3(ln - 5.4, 7.05, 0.022), "ladrillo", Vector3(0, 0, 1))
				box(ln - 0.3, TOPS[2] + 0.22, -0.13, 0.28, 0.05, 0.16, 0x9a8f80)
			2:           # round the low part
				box(0.0, foot, -0.1, ln, TOPS[0] + 0.9 - foot, 0.112, "medianera")
			3:           # the backs, up to the last slab
				box(0.0, foot, -0.1, ln, TOPS[2] + 0.02 - foot, 0.112, "ladrillo")
			4:           # over the low part's roof
				for k in [1, 2]:
					var y0: float = TOPS[k - 1]
					box(0.0, y0 + 0.002, -0.14, ln, float(TOPS[k]) - SLAB - 0.004 - y0, 0.12, "ladrillo")
		blind += 1
	_en_marco()

# ---------------- the open floors ----------------
func _plantas() -> void:
	for k in [1, 2]:
		var y0: float = float(TOPS[k - 1]) + 0.002
		var y1: float = float(TOPS[k]) - SLAB - 0.004
		for s: float in ([4.95, 9.65, 14.65] if k == 1 else [4.95, 9.65, 14.65, 19.25]):
			_tabique(en_batalla(s, -0.7), en_batalla(s, -5.0), y0, y1)
		for t: float in ([] if k == 1 else [4.65, 9.05, 13.55]):
			_tabique(en_travesia(t, -0.7), en_travesia(t, -5.0), y0, y1)
	_puntal(en_travesia(15.4, -0.9), TOPS[0], TOPS[1] - SLAB - 0.004)
	_puntal(en_batalla(21.8, -1.5), TOPS[0], TOPS[1] - SLAB - 0.004)
	# a pallet of bricks nobody came back for
	_de_travesia()
	box(19.2, TOPS[0], -1.75, 1.2, 0.12, 1.0, 0x8a6f4c)
	box(19.24, TOPS[0] + 0.12, -1.7, 1.12, 0.42, 0.9, "ladrillo")
	box(19.24, TOPS[0] + 0.54, -1.7, 0.6, 0.2, 0.88, "ladrillo")
	# the rail of the first floor: yellow posts clamped to the slab's edge and rusted bars on the Batalla del Salado...
	var edge: float = VUELO[0]
	_de_batalla()
	var posts: Array = []
	var s2 := 3.2
	while s2 < 29.6:
		box(s2 - 0.025, TOPS[0] - SLAB - 0.06, edge + 0.004, 0.05, 1.42, 0.045, POSTE_AM)
		box(s2 - 0.03, TOPS[0] + 0.01, edge - 0.22, 0.06, 0.03, 0.22, POSTE_AM)
		posts.append(s2)
		s2 += 2.18
	for i in posts.size() - 1:
		var sag := 0.05 * float(i % 3)
		bar(Vector3(posts[i] - 0.1, TOPS[0] + 0.95 - sag, edge + 0.062), Vector3(posts[i + 1] + 0.1, TOPS[0] + 0.98 - 0.05 * float((i + 1) % 3), edge + 0.062), 0.022, 0.022, HIERRO_O)
		if i % 4 != 2:
			bar(Vector3(posts[i], TOPS[0] + 0.52, edge + 0.062), Vector3(posts[i + 1], TOPS[0] + 0.46 + sag, edge + 0.062), 0.022, 0.022, HIERRO_O)
	# ...one bar from pillar to pillar on the Travesía, and the rusted angle left under that edge
	_de_travesia()
	bar(Vector3(4.3, TOPS[0] + 0.92, 0.03), Vector3(17.8, TOPS[0] + 0.98, 0.03), 0.03, 0.03, HIERRO_O)
	bar(Vector3(17.8, TOPS[0] + 0.98, 0.03), Vector3(33.7, TOPS[0] + 0.9, 0.03), 0.03, 0.03, HIERRO_O)
	box(0.3, TOPS[0] - SLAB - 0.012, edge - 0.045, 33.0, 0.06, 0.06, CERCHA)
	_en_marco()

# ---------------- the steel on the top slab ----------------
func _cubierta() -> void:
	var y: float = TOPS[2] + 0.1
	# the ladder of steel that runs out past the edge, for the eaves that never came
	for f: Array in [[true, 2.4, 14.8], [false, 27.4, 33.4]]:
		if f[0]:
			_de_batalla()
		else:
			_de_travesia()
		var s0: float = f[1]
		var s1: float = f[2]
		var zi := 1.05
		var zo := 1.85
		box(s0, y + 0.02, zi, s1 - s0, 0.09, 0.08, CERCHA)
		box(s0, y + 0.02, zo, s1 - s0, 0.09, 0.08, CERCHA)
		var n := int((s1 - s0) / 1.24)
		for i in n + 1:
			var s := lerpf(s0 + 0.05, s1 - 0.05, float(i) / n)
			if i % 3 == 0:
				box(s - 0.045, y - 0.1, -1.2, 0.09, 0.115, zi + 1.2, CERCHA)      # (what holds it, lying on the slab)
			bar(Vector3(s, y + 0.065, zi + 0.06), Vector3(s, y + 0.065, zo + 0.02), 0.06, 0.06, CERCHA)
			if i < n and i % 2 == 0:
				bar(Vector3(s + 0.08, y + 0.065, zi + 0.08), Vector3(s + (s1 - s0) / n - 0.08, y + 0.065, zo), 0.045, 0.045, CERCHA)
	# the beams over the pillars' lines and the straps across them
	_de_batalla()
	for d: float in [-5.4, -10.6]:
		box(1.0, TOPS[2] + 0.002, d - 0.06, 24.0, 0.16, 0.12, CERCHA)
	for s: float in [4.6, 9.3, 14.3, 18.9]:
		box(s - 0.05, TOPS[2] + 0.17, -13.5, 0.1, 0.1, 12.0, CERCHA)
	_de_travesia()
	for d: float in [-3.0, -9.0]:
		box(8.0, TOPS[2] + 0.002, d - 0.06, 25.0, 0.16, 0.12, CERCHA)
	for t: float in [13.2, 17.8, 22.3, 26.8, 31.0]:
		box(t - 0.05, TOPS[2] + 0.17, -11.0, 0.1, 0.1, 10.0, CERCHA)
	_en_marco()

# ---------------- the garden wall next door, carried on up to the party wall ----------------
## The map ends it 2.7 m short, with nothing to see where one is stopped: the same low brick wall as bds_23's, and the
## tall pier it dies against
func _murete() -> void:
	var foot := minf(_tierra(JARDIN), _tierra(A_)) - 0.6
	var g := maxf(_tierra(JARDIN), _tierra(A_))
	var top := clampf(_cima("bds_23", level + g + 0.75) - level, g + 0.5, g + 1.2)
	var ln := _tramo(JARDIN, A_)
	box(0.004, foot, -0.3, ln - 0.45, top - 0.05 - foot, 0.29, "ladrillo_ts")
	box(0.004, top - 0.05, -0.33, ln - 0.45, 0.06, 0.35, 0x6d4038)
	box(ln - 0.446, foot, -0.4, 0.42, top + 1.05 - foot, 0.41, "ladrillo_ts")
	box(ln - 0.48, top + 1.05, -0.43, 0.46, 0.07, 0.47, 0x6d4038)
	home()
	var d := (A_ - JARDIN).normalized()
	var back := Vector2(d.y, -d.x) * 0.36
	_prism([JARDIN, A_, A_ + back, JARDIN + back], foot, top + 0.9)
	_en_marco()

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"encalado_ts":      # the white party wall, weathered
			m = Tex.mat("painted_plaster_wall", Color(0.96, 0.95, 0.92))
		"ladrillo_ts":      # the buff brick of the garden wall
			m = Tex.mat("brick_wall_003@1.7", Color(0.98, 0.86, 0.74))
		_:
			return super(key)
	_mats[key] = m
	return m
