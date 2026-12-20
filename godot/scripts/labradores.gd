extends "res://scripts/parcela.gd"
## The farmers' co-op's petrol station on the Carretera Antigua, beside the Tanatorio (Catastro 4898004; the user,
## 6 Dec 2026: «Tanatorio y Gasolinera para Pretil»). By hand, as Street View 2023-2026 shows it (Pretil's notes,
## tanatorio_coop/) and the orthophoto. NAME is its own name (the user, 7 Dec 2026: «Comunidad de labradores está bien»).
##   - the block (Catastro parts 1 and 3): two storeys of orange brick on a rubble plinth, a white stretch with two
##     doors, a warehouse door, windows; a gable roof with solar panels on its south slope;
##   - the shed behind the lane's fence (not in Catastro): white walls, a blue-grey sheet roof, open to the yard;
##   - two canopies: A (part 4) with its white fascia and the name, B (part 5, where the orthophoto shows it) with its
##     blue one; a pump island under each, two red pumps on it;
##   - the car wash (part 2): a red steel portal, its brushes;
##   - the hut by the lane (part 6): a white hut under a blue roof, a slatted cage beside it;
##   - the fenced yard: a low red wall and a green mesh on it, a gate on each street; the banner on the lane's fence
##     (the name, «al servicio de todos sus socios») and the security notice; the service lane and its pavement.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own
## turned its own way (levantar() hangs them on the world).

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4898004VJ5649N"
const NAME := "COMUNIDAD DE LABRADORES"     # (the user, 7 Dec 2026: not a brand nor a business, it may be shown)

# the block: its south-west corner, its south-east one (the yard's side), north-east, the kink, north-west
const M := [Vector2(567.2, -607.3), Vector2(593.2, -617.2), Vector2(589.0, -628.2), Vector2(587.4, -627.5), Vector2(569.4, -620.1)]
const M_EAVE := 6.2
const M_RIDGE := 7.6
const M_MID := -5.75                # (the ridge, in the block's frame)
# the road (Carretera Antigua) along the plot, as tanatorio.gd's
const R0 := Vector2(621.5, -619.1)
const RD := Vector2(-0.39982, -0.91659)
const RN := Vector2(-0.91659, 0.39982)
const RIB := 8.7
const LANE := 13.2
# the yard: its corners (north-west on the block's south face, south-west, south-east, the office's front corner)
const Y_NW := Vector2(568.06, -607.63)
const Y_SW := Vector2(559.74, -544.08)
const Y_SE := Vector2(618.68, -586.79)
const OF1 := Vector2(603.51, -621.03)       # (tanatorio.gd's office, the yard's north-east corner)
const T_SE := -28.48                # (along the road: the yard's south-east corner...)
const T_OF := 8.96                  # (...and the office's front)
const GATE_W := [Vector2(564.70, -582.0), Vector2(563.79, -575.0)]     # the gate on the back street (north, south)
const GATE_E := [-22.0, -14.0]      # the gate on the lane (along the road)
const BANNER := [-11.0, 4.0]        # the banner on the lane's fence (along the road)
# canopy A (part 4), B (part 5, as the orthophoto has it), the car wash (part 2), the hut (part 6): corner, along, sizes
const CA := Vector2(582.21, -607.45)
const CA_U := Vector2(0.9455, -0.3253)
const CA_SIZE := Vector2(9.9, 10.4)
const CB := Vector2(589.93, -579.89)
const CB_U := Vector2(0.795, -0.607)
const CB_SIZE := Vector2(13.6, 9.1)
const LV := Vector2(574.15, -565.04)
const LV_U := Vector2(0.8289, -0.5594)
const LV_SIZE := Vector2(7.8, 6.8)
const HU := Vector2(609.65, -589.54)
const HU_U := Vector2(0.9096, -0.4153)
const HU_SIZE := Vector2(5.06, 4.36)
# the shed: from (along the road) S_T0 to S_T1, S_OFF0 to S_OFF1 from its middle
const S_T0 := -11.2
const S_T1 := 5.1
const S_OFF0 := 16.7
const S_OFF1 := 22.3
const LIFT := 0.015
const KERB := 0.1

const RED := 0xc4262c
const BLUE := 0x2a52a0
const WHITE := 0xf2f1ec
const FENCE_RED := 0x8e2a26
const ISIDRO := "res://assets/labradores/san_isidro.png"     # San Isidro Labrador in the game's own way (tools/labradores/san_isidro.gd)
const ISIDRO_TXT := "ISIDRO EL LABRADOR, NACE EN MADRID ALLÁ POR EL AÑO 1082, MUERE EL 30 DE NOVIEMBRE DE 1172. EL PAPA PAULO V LO BEATIFICÓ EN 1619"

var parts_built: Array = []         # (self-test)
var pumps := 0
var fill_spot := Vector2.ZERO          # (a canopy: where a car stops to fill up, beside its island; surtidores())
var columns := 0
var panels := 0
var fence_m := 0.0
var canopy_tops: Array = []         # [spot, height over the ground] of each canopy's deck (self-test)
var saffron_spot := Vector2.ZERO    # the hidden saffron, in the shed (the user, 7 Dec 2026: «el azafrán solo en la comunidad»)

## builds the co-op's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("labradores.gd: the map still has Catastro's box on the co-op (rebake with LABRADORES_RC)")
		return []
	var out: Array = []
	for k: String in ["bloque", "cobertizo", "marquesina_a", "marquesina_b", "lavado", "caseta", "patio"]:
		var s = load("res://scripts/labradores.gd").new()
		s.build(world, k)
		out.append(s)
	return out

static func _generic_here() -> bool:
	var probe := Vector2(578.0, -614.0)
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the orange brick of the block
			m = Tex.mat("brick_wall_003@1.15", Color(1.1, 0.84, 0.72))
		"piedra":           # its rubble plinth
			m = Tex.mat("stone_wall", Color(0.88, 0.84, 0.78))
		"blanco":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.965, 0.95)), 0.12)
		"techo":            # a canopy's ceiling, lit from the floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.94)), 0.3)
		"patio":            # the yard's grey asphalt
			m = W._tmat(0x8d8c88, "asphalt", 3.6)
		"isla":
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"panel":            # the solar panels
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.1, 0.14, 0.26)
			pm.roughness = 0.25
			pm.metallic_specular = 0.7
			m = pm
		"chapa":            # the shed's sheet roof
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.33, 0.42, 0.5)
			cm.roughness = 0.55
			cm.metallic = 0.3
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"cepillo":          # the car wash's brushes
			m = _glow(Tex.mat("granular_concrete", Color(0.2, 0.4, 0.85)), 0.1)
		"isidro":          # the saint's picture (the user, 7 Dec 2026: «Me faltan las imágenes de san isidro labrador»)
			var im := StandardMaterial3D.new()
			im.albedo_texture = Parts.texture(ISIDRO)
			im.roughness = 0.8
			m = _glow(im, 0.12)
		"saco":
			m = Tex.mat("granular_concrete", Color(0.95, 0.94, 0.9))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "Labradores_" + k
	match k:
		"bloque":
			_frame(M[0], (M[1] - M[0]).normalized(), _mean_ground(M))
			W.add_child(self)
			_bloque()
		"cobertizo":
			_frame(_road(S_T0, S_OFF0), RD, _mean_ground([_road(S_T0, S_OFF0), _road(S_T1, S_OFF1), _road(S_T0, S_OFF1), _road(S_T1, S_OFF0)]))
			W.add_child(self)
			_cobertizo()
		"marquesina_a":
			_frame(CA, CA_U, _rect_ground(CA, CA_U, CA_SIZE))
			W.add_child(self)
			_marquesina(CA_SIZE, 4.6, 1.0, WHITE, RED, [2.4, 7.5], [4.1, 5.8], ["-x", "+z"])
		"marquesina_b":
			_frame(CB, CB_U, _rect_ground(CB, CB_U, CB_SIZE))
			W.add_child(self)
			_marquesina(CB_SIZE, 4.8, 0.85, BLUE, WHITE, [3.6, 10.0], [5.4, 8.2], ["-x", "+z"])
		"lavado":
			_frame(LV, LV_U, _rect_ground(LV, LV_U, LV_SIZE))
			W.add_child(self)
			_lavado()
		"caseta":
			_frame(HU, HU_U, _rect_ground(HU, HU_U, HU_SIZE))
			W.add_child(self)
			_caseta()
		"patio":
			_frame(Y_SE, Vector2(1, 0), MapData.height(Y_SE))
			W.add_child(self)
			_patio()
			_vallas()
			_pancarta()
	home()
	_commit()
	parts_built.append(k)
	fits = true

func _road(t: float, off: float) -> Vector2:
	return R0 + RD * t + RN * off

func _rect_ground(o: Vector2, u: Vector2, size: Vector2) -> float:
	var v := Vector2(-u.y, u.x)
	return _mean_ground([o, o + u * size.x, o + v * size.y, o + u * size.x + v * size.y])

# ---------------- the block ----------------
func _bloque() -> void:
	var p := _frame_pts(M)                  # SW (0, 0), SE, NE, kink, NW
	var g := _low(p)
	var sw: Vector2 = p[0]
	var se: Vector2 = p[1]
	var ne: Vector2 = p[2]
	var nw: Vector2 = p[4]
	# the south face, to the yard
	var ln := face(sw, se)
	var doors: Array = [Rect2(2.0, 0.0, 1.0, 2.2), Rect2(9.0, 0.0, 1.1, 2.2), Rect2(11.6, 0.0, 1.1, 2.2), Rect2(24.5, 0.0, 1.1, 2.2)]
	var big := Rect2(16.0, 0.0, 3.5, 3.0)
	var wins: Array = [Rect2(4.5, 1.1, 1.2, 1.1), Rect2(21.5, 1.1, 1.2, 1.1)]
	for x: float in [2.4, 5.0, 9.0, 12.0, 15.6, 19.0, 22.0, 25.0]:
		wins.append(Rect2(x, 4.0, 1.2, 1.2))
	var holes: Array = doors + wins
	holes.append(big)
	var white := Rect2(8.0, g, 6.0, 3.1 - g)
	masonry(0.0, ln, g, M_EAVE, holes, [white], "ladrillo", "blanco")
	_plinth_cut(0.0, ln, 0.6, holes, [white])
	for r: Rect2 in wins:
		_window_shut(r, 0.35, 0xe8e6df, 0xf1efe9)
	var hues: Array = [0x6d3b26, 0x8a3326, 0x6a4a34, 0x6d3b26]
	for i in range(doors.size()):
		_door_leaf(doors[i], hues[i])
	box(big.position.x + 0.03, 0.0, -DEEP + 0.03, big.size.x - 0.06, big.size.y - 0.02, 0.05, 0x9a9d9f)     # a sectional grey door
	for i in range(1, 6):
		box(big.position.x + 0.03, i * 0.5, -DEEP + 0.083, big.size.x - 0.06, 0.02, 0.01, 0x7e8183)
	box(6.4, 2.6, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)                  # air units
	box(20.2, 2.7, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)
	box(-0.04, M_EAVE - 0.16, -0.02, ln + 0.08, 0.16, 0.07, 0xe9e2d6)
	# the west end, to the back street (its top follows the roof: a gable on a slanting end)
	ln = face(nw, sw)
	var wh: Array = [Rect2(5.0, 4.0, 1.2, 1.1), Rect2(8.5, 1.2, 1.0, 1.0)]
	masonry(0.0, ln, g, M_EAVE, wh, [], "ladrillo", "ladrillo")
	_plinth_cut(0.0, ln, 0.6, wh, [])
	for r: Rect2 in wh:
		_window_shut(r, 0.4, 0xe8e6df, 0xf1efe9)
	var s_mid := ln * (nw.y - M_MID) / nw.y          # (where the ridge crosses it)
	var y_nw := _north_y(nw.y)
	tri(Vector3(0, M_EAVE, 0), Vector3(s_mid, M_RIDGE, 0), Vector3(0, y_nw, 0), "ladrillo", Vector3.BACK)
	tri(Vector3(0, M_EAVE, 0), Vector3(ln, M_EAVE, 0), Vector3(s_mid, M_RIDGE, 0), "ladrillo", Vector3.BACK)
	box(3.0, 2.3, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)
	# the north face over the Tanatorio's roof (2.5 cm in from the party wall)
	var na := ne + Vector2(0, 0.025)
	var nb := nw + Vector2(0, 0.025)
	ln = face(na, nb)
	var nh: Array = [Rect2(5.0, 4.7, 0.8, 0.8), Rect2(13.0, 4.7, 0.8, 0.8)]
	masonry(0.0, ln, g, M_EAVE, nh, [], "ladrillo", "ladrillo")
	for r: Rect2 in nh:
		_window_shut(r, 0.5, 0xe8e6df, 0xf1efe9)
	# the east gable over the office's back (below it the office's own wall)
	ln = face(Vector2(se.x - 0.025, 0.0), Vector2(se.x - 0.025, ne.y))
	var e_mid := -M_MID
	tri(Vector3(0, M_EAVE, 0), Vector3(ln, M_EAVE, 0), Vector3(e_mid, M_RIDGE, 0), "ladrillo", Vector3.BACK)
	home()
	# the roof: the south slope (the panels on it) and the north one; its west verge overhangs the slanting end
	var wv := _verge(0.35)
	var s0: Vector2 = wv[0]
	var s1: Vector2 = wv[1]
	var s2: Vector2 = wv[2]
	var e := se.x - 0.025
	roof([_south(Vector2(s0.x, 0.35)), _south(Vector2(e, 0.35)), _south(Vector2(e, M_MID)), _south(Vector2(s1.x, M_MID))])
	roof([_north(Vector2(s1.x, M_MID)), _north(Vector2(e, M_MID)), _north(Vector2(e, ne.y - 0.35)), _north(Vector2(s2.x, s2.y))])
	ridge(_south(Vector2(s1.x, M_MID)), _south(Vector2(e, M_MID)))
	ridge(_south(Vector2(s0.x, 0.35)), _south(Vector2(s1.x, M_MID)))
	ridge(_north(Vector2(s1.x, M_MID)), _north(Vector2(s2.x, s2.y)))
	quad(Vector3(0.0, M_EAVE - 0.1, 0.0), Vector3(e, M_EAVE - 0.1, 0.0), Vector3(e, M_EAVE - 0.1, 0.35), Vector3(s0.x, M_EAVE - 0.1, 0.35), 0xe9e2d6, Vector3.DOWN)
	# the solar panels: three rows on the south slope
	var k := (M_RIDGE - M_EAVE) / -M_MID
	var nn := Vector3(0, 1, k).normalized()
	for row: Array in [[-0.45, -2.05], [-2.15, -3.75], [-3.85, -5.45]]:
		var x := 4.2
		while x + 1.0 < e - 0.6:
			var z0: float = row[0]
			var z1: float = row[1]
			var lift := nn * 0.09
			quad(_south(Vector2(x, z0)) + lift, _south(Vector2(x + 1.0, z0)) + lift, _south(Vector2(x + 1.0, z1)) + lift, _south(Vector2(x, z1)) + lift, "panel", nn)
			bar(_south(Vector2(x + 0.5, z0)) + nn * 0.04, _south(Vector2(x + 0.5, z0)) + nn * 0.085, 0.04, 0.04, 0x9a9d9f)
			panels += 1
			x += 1.05
	_prism(p, g, M_RIDGE)
	for q: Vector2 in M:
		feet.append(q)

## the plinth of rubble along the south or west face, cut round the doors and the white stretch
func _plinth_cut(x0: float, x1: float, h: float, holes: Array, gaps: Array) -> void:
	var cuts: Array = []
	for r: Rect2 in holes + gaps:
		if r.position.y < h:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, h, h, "piedra", 0.04, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, h, h, "piedra", 0.04, -1.5)

## the roof's planes: a spot of the block's frame on the south slope, or the north one
func _south(q: Vector2) -> Vector3:
	return Vector3(q.x, M_EAVE + (M_RIDGE - M_EAVE) * (-q.y) / -M_MID, q.y)

func _north(q: Vector2) -> Vector3:
	return Vector3(q.x, _north_y(q.y), q.y)

func _north_y(z: float) -> float:
	return M_RIDGE - (M_RIDGE - M_EAVE) * (M_MID - z) / 5.7

## where the west verge (the slanting end moved `out` outward) meets the south eaves, the ridge and the north eaves
func _verge(out: float) -> Array:
	var p := _frame_pts(M)
	var a: Vector2 = p[0]
	var b: Vector2 = p[4]
	var d := (b - a).normalized()
	var nn := Vector2(d.y, -d.x)
	if nn.x > 0.0:
		nn = -nn
	var o := a + nn * out
	var res: Array = []
	for zz: float in [out, M_MID, b.y - out]:
		var s := (zz - o.y) / d.y
		res.append(Vector2(o.x + d.x * s, zz))
	return res

# ---------------- the shed ----------------
func _cobertizo() -> void:
	var ln := S_T1 - S_T0
	var dp := S_OFF1 - S_OFF0
	var g := _low([Vector2(0, 0), Vector2(ln, 0), Vector2(0, -dp), Vector2(ln, -dp)])
	var lo_y := 2.9
	var hi_y := 3.6
	# its walls: the lane's side (low), its two ends; open to the yard on posts
	box(0.0, g, -0.2, ln, lo_y - g, 0.2, "blanco")
	for x0: float in [0.0, ln - 0.2]:
		box(x0, g, -dp, 0.2, lo_y - g, dp - 0.2, "blanco")
		quad(Vector3(x0 + (0.2 if x0 > 0.0 else 0.0), lo_y, -0.2), Vector3(x0 + (0.2 if x0 > 0.0 else 0.0), lo_y, -dp), Vector3(x0 + (0.2 if x0 > 0.0 else 0.0), hi_y - 0.02, -dp), Vector3(x0 + (0.2 if x0 > 0.0 else 0.0), lo_y, -0.2), "blanco", Vector3(1 if x0 > 0.0 else -1, 0, 0))
	var x := 0.3
	while x < ln:
		box(minf(x, ln - 0.35), g, -dp, 0.15, hi_y - g, 0.15, 0x8f9396)          # (clear of the end walls)
		solid(Vector3(minf(x, ln - 0.35) + 0.075, (g + hi_y) / 2.0, -dp + 0.075), Vector3(0.15, hi_y - g, 0.15))
		x += 4.0
	box(0.2, hi_y - 0.22, -dp - 0.005, ln - 0.4, 0.2, 0.15, 0x8f9396)       # the beam over the open side, between the end walls
	# the sheet roof, falling to the lane; its ribs
	var a := Vector3(-0.3, lo_y + 0.03, 0.35)
	var b := Vector3(ln + 0.3, lo_y + 0.03, 0.35)
	var c := Vector3(ln + 0.3, hi_y + 0.05, -dp - 0.35)
	var d := Vector3(-0.3, hi_y + 0.05, -dp - 0.35)
	roof([a, b, c, d], "chapa")
	var rx := -0.2
	var up := (c - b).normalized()
	var nr := (b - a).normalized().cross(up).normalized()
	if nr.y < 0.0:
		nr = -nr
	while rx < ln + 0.25:
		bar(Vector3(rx, a.y, a.z) + nr * 0.02, Vector3(rx, d.y, d.z) + nr * 0.02, 0.04, 0.03, "chapa")
		rx += 0.3
	solid(Vector3(ln / 2.0, (g + lo_y) / 2.0, -0.1), Vector3(ln, lo_y - g, 0.2))
	solid(Vector3(0.1, (g + lo_y) / 2.0, -dp / 2.0), Vector3(0.2, lo_y - g, dp))
	solid(Vector3(ln - 0.1, (g + lo_y) / 2.0, -dp / 2.0), Vector3(0.2, lo_y - g, dp))
	# pallets of sacks under it
	for q: Vector2 in [Vector2(1.5, -2.2), Vector2(3.0, -2.2), Vector2(6.5, -3.0), Vector2(11.0, -2.0)]:
		box(q.x - 0.6, maxf(g, ground(q.x, q.y) - 0.05), q.y - 0.5, 1.2, 0.14, 1.0, 0x9c7a52)
		var sy := maxf(g, ground(q.x, q.y) - 0.05) + 0.14
		for j in range(3):
			box(q.x - 0.55, sy + j * 0.2, q.y - 0.45, 1.1, 0.19, 0.9, "saco")
		solid(Vector3(q.x, sy + 0.25, q.y), Vector3(1.2, 0.75, 1.0))
	_azafran(Vector2(4.75, -2.4))
	feet.append(_road(S_T0, S_OFF0))
	feet.append(_road(S_T1, S_OFF0))

## A saffron flower in a little clay pot, between the pallets of sacks in the shed (the user, 7 Dec 2026: «el azafrán
## solo en la comunidad», to Pretil's proposal). The flower is the game's to take away; the pot stays.
func _azafran(at: Vector2) -> void:
	var gy: float = ground(at.x, at.y) + 0.02
	drum(Vector3(at.x, gy, at.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(at.x, gy + 0.15, at.y), 0.12, 0.12, 0.022, 0x5a3a26, 10)      # (the earth: 12 mm over the pot's own top)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, gy + 0.12, at.y)
	add_child(flower)
	saffron_spot = spot(at.x, at.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "labradores", "hidden": true})      # (hidden: Sistemas keeps count of these)

# ---------------- a canopy over its island ----------------
## size (x along it, z across), the ceiling's height, the fascia's height and colours, the columns' and pumps' x on
## the island down its middle, the faces with the name ("-x", "+x", "-z", "+z")
func _marquesina(size: Vector2, under: float, fascia: float, board: int, letters: int, cols: Array, pumps_x: Array, named: Array) -> void:
	var lx := size.x
	var lz := size.y
	var top := under + fascia
	box(0.0, under, 0.0, lx, fascia, 0.12, board)
	box(0.0, under, lz - 0.12, lx, fascia, 0.12, board)
	box(0.0, under, 0.12, 0.12, fascia, lz - 0.24, board)
	box(lx - 0.12, under, 0.12, 0.12, fascia, lz - 0.24, board)
	var edge := BLUE if board != BLUE else 0x1f3f80
	box(-0.01, top - 0.16, -0.01, lx + 0.02, 0.17, 0.14, edge)           # a strip along its top edge, a centimetre proud (and over it)
	box(-0.01, top - 0.16, lz - 0.13, lx + 0.02, 0.17, 0.14, edge)
	box(-0.01, top - 0.16, 0.13, 0.14, 0.17, lz - 0.26, edge)
	box(lx - 0.13, top - 0.16, 0.13, 0.14, 0.17, lz - 0.26, edge)
	quad(Vector3(0.12, under + 0.08, 0.12), Vector3(lx - 0.12, under + 0.08, 0.12), Vector3(lx - 0.12, under + 0.08, lz - 0.12), Vector3(0.12, under + 0.08, lz - 0.12), "techo", Vector3.DOWN)
	quad(Vector3(0.12, top - 0.2, 0.12), Vector3(0.12, top - 0.2, lz - 0.12), Vector3(lx - 0.12, top - 0.2, lz - 0.12), Vector3(lx - 0.12, top - 0.2, 0.12), 0x9fa3a5, Vector3.UP)
	var nx := int(lx / 3.0)
	var nz := int(lz / 3.0)
	for i in range(nx):
		for j in range(nz):
			var cx := lx * (i + 0.5) / nx
			var cz := lz * (j + 0.5) / nz
			quad(Vector3(cx - 0.3, under + 0.07, cz - 0.3), Vector3(cx + 0.3, under + 0.07, cz - 0.3), Vector3(cx + 0.3, under + 0.07, cz + 0.3), Vector3(cx - 0.3, under + 0.07, cz + 0.3), "foco", Vector3.DOWN)
	# the name on its faces, half way up the board (a centimetre and a half proud of it)
	var ny := under + fascia * 0.45
	var px := 80 if fascia >= 0.95 else 66
	for f: String in named:
		var l: Label3D
		match f:
			"+z":
				l = _sign(NAME, Vector3(lx / 2.0, ny, lz + 0.015), px, letters, 0.0058)
			"-z":
				l = _sign(NAME, Vector3(lx / 2.0, ny, -0.015), px, letters, 0.0058, true)
			"-x":
				l = _sign(NAME, Vector3.ZERO, px, letters, 0.0058)
				l.transform = _xf * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.015, ny, lz / 2.0))
			"+x":
				l = _sign(NAME, Vector3.ZERO, px, letters, 0.0058)
				l.transform = _xf * Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(lx + 0.015, ny, lz / 2.0))
	# the saint's picture at the left end of each named face, and his line under the name (canopy A, as Street View shows it)
	if board == WHITE:
		var ph := fascia - 0.3
		var pw := ph * 0.8
		var uv: Array = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for f: String in named:
			match f:
				"+z":
					box(0.16, under + 0.05, lz - 0.004, pw + 0.08, ph + 0.08, 0.016, BLUE)
					quad(Vector3(0.2, under + 0.09, lz + 0.016), Vector3(0.2 + pw, under + 0.09, lz + 0.016), Vector3(0.2 + pw, under + 0.09 + ph, lz + 0.016), Vector3(0.2, under + 0.09 + ph, lz + 0.016), "isidro", Vector3(0, 0, 1), uv)
					_sign(ISIDRO_TXT, Vector3(lx / 2.0 + pw / 2.0, under + 0.1, lz + 0.015), 24, 0x5a1a1a, 0.0042)
				"-x":
					box(-0.012, under + 0.05, 0.16, 0.016, ph + 0.08, pw + 0.08, BLUE)
					quad(Vector3(-0.016, under + 0.09, 0.2), Vector3(-0.016, under + 0.09, 0.2 + pw), Vector3(-0.016, under + 0.09 + ph, 0.2 + pw), Vector3(-0.016, under + 0.09 + ph, 0.2), "isidro", Vector3(-1, 0, 0), uv)
					var it := _sign(ISIDRO_TXT, Vector3.ZERO, 24, 0x5a1a1a, 0.0042)
					it.transform = _xf * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.015, under + 0.1, lz / 2.0 + pw / 2.0))
	# the island down its middle, the columns on it, the pumps between them
	var iz := lz / 2.0
	var x0 := float(cols[0]) - 1.2
	var x1 := float(cols[cols.size() - 1]) + 1.2
	var g := _low([Vector2(x0, iz - 0.65), Vector2(x1, iz + 0.65), Vector2(x0, iz + 0.65), Vector2(x1, iz - 0.65)])
	var ih := 0.17
	box(x0 + 0.4, g, iz - 0.65, x1 - x0 - 0.8, ih - g, 1.3, "isla")
	box(x0, g, iz - 0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	box(x1 - 0.4, g, iz - 0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	solid(Vector3((x0 + x1) / 2.0, (g + ih) / 2.0, iz), Vector3(x1 - x0, ih - g, 1.3))
	for q: Vector2 in [Vector2(x0, iz - 0.65), Vector2(x1, iz + 0.65), Vector2(x0, iz + 0.65), Vector2(x1, iz - 0.65)]:
		feet.append(spot(q.x, q.y))
	for cx: float in cols:
		box(cx - 0.25, ih, iz - 0.25, 0.5, under + 0.08 - ih, 0.5, 0xd9dcde)
		solid(Vector3(cx, (ih + under) / 2.0, iz), Vector3(0.5, under - ih, 0.5))
		feet.append(spot(cx, iz))
		columns += 1
	for px_: float in pumps_x:
		_surtidor(px_, iz, ih)
	if pumps > 0:                          # (level with the middle of its pumps, 1.25 m off the island's side)
		var fx := 0.0
		for qx: float in pumps_x:
			fx += qx / pumps_x.size()
		fill_spot = spot(fx, iz - 0.65 - 1.25)
	drum(Vector3(x0 + 0.55, ih, iz), 0.2, 0.22, 0.75, 0x3d5d3a, 10)            # a bin at the island's end
	solid(Vector3(lx / 2.0, under + fascia / 2.0, lz / 2.0), Vector3(lx, fascia, lz))
	canopy_tops.append([spot(lx / 2.0, lz / 2.0), top])

## a red pump on the island, its two faces across it (to ±z)
func _surtidor(cx: float, cz: float, y0: float) -> void:
	var w := 1.1                  # along the island (x)
	var dd := 0.56                # across (z)
	var xa := cx - w / 2.0
	box(xa, y0, cz - dd / 2.0, w, 0.55, dd, RED)
	box(xa + 0.02, y0 + 0.55, cz - dd / 2.0 + 0.02, w - 0.04, 1.25, dd - 0.04, 0xd5d8da)
	box(xa, y0 + 1.8, cz - dd / 2.0, w, 0.32, dd, RED)
	for s: float in [-1.0, 1.0]:
		var zf := cz + s * (dd / 2.0 - 0.02 + 0.006)
		var n := Vector3(0, 0, s)
		for r: Array in [[y0 + 1.32, y0 + 1.62, "pantalla"], [y0 + 0.95, y0 + 1.22, 0x1d1f21]]:
			var ya: float = r[0]
			var yb: float = r[1]
			if s > 0.0:
				quad(Vector3(xa + 0.22, ya, zf), Vector3(xa + w - 0.22, ya, zf), Vector3(xa + w - 0.22, yb, zf), Vector3(xa + 0.22, yb, zf), r[2], n)
			else:
				quad(Vector3(xa + w - 0.22, ya, zf), Vector3(xa + 0.22, ya, zf), Vector3(xa + 0.22, yb, zf), Vector3(xa + w - 0.22, yb, zf), r[2], n)
		for k in range(2):
			var hx := xa + 0.25 + k * 0.6
			var hz := cz + s * (dd / 2.0 + 0.04)
			box(hx - 0.06, y0 + 0.95, hz - 0.05, 0.12, 0.22, 0.1, 0x2a2a2a if k == 0 else 0x1f7a3a)
			bar(Vector3(hx, y0 + 2.0, cz + s * 0.2), Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), 0.035, 0.035, 0x161616)
			bar(Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), Vector3(hx, y0 + 1.05, hz), 0.035, 0.035, 0x161616)
	solid(Vector3(cx, y0 + 1.06, cz), Vector3(w, 2.12, dd))
	feet.append(spot(cx, cz))
	pumps += 1

# ---------------- the car wash ----------------
func _lavado() -> void:
	var lx := LV_SIZE.x
	var lz := LV_SIZE.y
	var g := _low([Vector2(0, 0), Vector2(lx, 0), Vector2(0, lz), Vector2(lx, lz)])
	var h := 4.0
	# the concrete pad and its drain
	box(0.2, g, 0.4, lx - 0.4, 0.06 - g + 0.0, lz - 0.8, "isla")
	box(0.6, 0.06, lz / 2.0 - 0.15, lx - 1.2, 0.006, 0.3, 0x3a3c3e)
	# the red portal: posts, beams, the roof, the red board round its top with the name
	for x: float in [0.1, lx / 2.0 - 0.1, lx - 0.3]:
		for z: float in [0.3, lz - 0.5]:
			box(x, g, z, 0.2, h - g, 0.2, RED)
			solid(Vector3(x + 0.1, (g + h) / 2.0, z + 0.1), Vector3(0.2, h - g, 0.2))
			feet.append(spot(x + 0.1, z + 0.1))
	box(-0.05, h, 0.15, lx + 0.1, 0.7, 0.12, RED)
	box(-0.05, h, lz - 0.27, lx + 0.1, 0.7, 0.12, RED)
	box(-0.05, h, 0.27, 0.12, 0.7, lz - 0.54, RED)
	box(lx - 0.07, h, 0.27, 0.12, 0.7, lz - 0.54, RED)
	quad(Vector3(0.07, h + 0.02, 0.27), Vector3(lx - 0.07, h + 0.02, 0.27), Vector3(lx - 0.07, h + 0.02, lz - 0.27), Vector3(0.07, h + 0.02, lz - 0.27), "techo", Vector3.DOWN)
	quad(Vector3(0.07, h + 0.6, 0.27), Vector3(0.07, h + 0.6, lz - 0.27), Vector3(lx - 0.07, h + 0.6, lz - 0.27), Vector3(lx - 0.07, h + 0.6, 0.27), 0xb9bcbe, Vector3.UP)
	_sign("LAVADO", Vector3(lx / 2.0, h + 0.35, lz - 0.135), 72, WHITE, 0.0052)
	_sign("LAVADO", Vector3(lx / 2.0, h + 0.35, 0.135), 72, WHITE, 0.0052, true)
	var l := _sign("LAVADO", Vector3.ZERO, 72, WHITE, 0.0052)
	l.transform = _xf * Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-0.065, h + 0.35, lz / 2.0))
	# white panels high on its sides
	box(0.3, 2.6, 0.32, lx - 0.6, 1.394, 0.04, "blanco")
	box(0.3, 2.6, lz - 0.36, lx - 0.6, 1.394, 0.04, "blanco")
	# the brushes' gantry on its rails
	var gx := lx * 0.42
	box(0.5, 0.06, 0.95, lx - 1.0, 0.08, 0.12, 0x8a8f93)
	box(0.5, 0.06, lz - 1.07, lx - 1.0, 0.08, 0.12, 0x8a8f93)
	box(gx - 0.2, 0.14, 0.85, 0.4, 3.1, 0.35, 0xe6e6e2)
	box(gx - 0.2, 0.14, lz - 1.2, 0.4, 3.1, 0.35, 0xe6e6e2)
	box(gx - 0.2, 3.24, 0.85, 0.4, 0.4, lz - 1.7, 0xe6e6e2)
	for z: float in [1.75, lz - 1.75]:
		drum(Vector3(gx, 0.25, z), 0.5, 0.5, 2.6, "cepillo", 12)
	bar(Vector3(gx, 2.75, 1.3), Vector3(gx, 2.75, lz - 1.3), 0.7, 0.7, "cepillo", PI / 4.0)
	solid(Vector3(gx, 1.7, lz / 2.0), Vector3(0.4, 3.2, lz - 1.7))
	solid(Vector3(lx / 2.0, h + 0.35, lz / 2.0), Vector3(lx, 0.7, lz))

# ---------------- the hut by the lane ----------------
func _caseta() -> void:
	var lx := HU_SIZE.x
	var lz := HU_SIZE.y
	var g := _low([Vector2(0, 0), Vector2(lx, 0), Vector2(0, lz), Vector2(lx, lz)])
	var h := 3.0
	box(0.8, g, 0.9, 2.6, 2.5 - g, 2.4, "blanco")
	box(0.78, 2.5, 0.88, 2.64, 0.06, 2.44, 0xb9bcbe)
	box(1.6, 0.0, 3.3, 0.9, 2.05, 0.03, 0x5e6266)                         # its door, to the yard
	solid(Vector3(2.1, (g + 2.5) / 2.0, 2.1), Vector3(2.6, 2.5 - g, 2.4))
	for q: Vector2 in [Vector2(0.15, 0.15), Vector2(lx - 0.3, 0.15), Vector2(0.15, lz - 0.3), Vector2(lx - 0.3, lz - 0.3)]:
		box(q.x, g, q.y, 0.15, h - g, 0.15, 0x8f9396)
		solid(Vector3(q.x + 0.075, (g + h) / 2.0, q.y + 0.075), Vector3(0.15, h - g, 0.15))
	box(-0.05, h, -0.05, lx + 0.1, 0.12, lz + 0.1, 0xdadcdc)
	box(-0.07, h + 0.12, -0.07, lx + 0.14, 0.3, lz + 0.14, BLUE)
	quad(Vector3(0.0, h - 0.004, 0.0), Vector3(lx, h - 0.004, 0.0), Vector3(lx, h - 0.004, lz), Vector3(0.0, h - 0.004, lz), "techo", Vector3.DOWN)
	# the slatted cage beside the hut (bottles, a compressor): grey slats
	var x := 3.6
	while x < lx - 0.2:
		box(x, g, 0.6, 0.06, 1.6 - g, 0.04, 0x7f8487)
		box(x, g, 3.2, 0.06, 1.6 - g, 0.04, 0x7f8487)
		x += 0.12
	var z := 0.6
	while z < 3.25:
		box(lx - 0.3, g, z, 0.04, 1.6 - g, 0.06, 0x7f8487)
		z += 0.12
	solid(Vector3((3.6 + lx - 0.2) / 2.0, (g + 1.6) / 2.0, 1.9), Vector3(lx - 3.8, 1.6 - g, 2.7))
	feet.append(spot(2.1, 2.1))

# ---------------- the yard, its fences, the lane ----------------
func _patio() -> void:
	var cutters: Array = _caps(Vector2(590.0, -590.0), 90.0)
	var yd := ccw([Y_NW, Y_SW, Y_SE, OF1, M[1]])
	for p: PackedVector2Array in _minus([yd], cutters):
		paved += _lay_map(p, LIFT, "patio")
		_no_furniture(p)
	var walk := ccw([_road(T_SE, LANE), _road(T_OF, LANE), OF1, Y_SE])
	for p: PackedVector2Array in _minus([walk], cutters):
		paved += _lay_map(p, LIFT, "acera")
		_no_furniture(p)
	var lane := ccw([_road(T_SE - 3.0, RIB), _road(T_OF, RIB), _road(T_OF, LANE), _road(T_SE - 3.0, LANE)])
	for p: PackedVector2Array in _minus([lane], cutters):
		paved += _lay_map(p, LIFT, "asfalto")
	_kerb(T_SE, float(GATE_E[0]))
	_kerb(float(GATE_E[1]), T_OF)
	# a tall lamp post in the yard
	var lp := Vector2(588.0, -592.0)
	var f := _to_frame(lp)
	var gy := MapData.height(lp) - level
	drum(Vector3(f.x, gy - 0.2, f.y), 0.12, 0.08, 8.2, 0x8a8f93, 8)
	box(f.x - 0.3, gy + 7.7, f.y - 0.2, 0.6, 0.18, 0.4, 0x5a5e62)
	solid(Vector3(f.x, gy + 4.0, f.y), Vector3(0.25, 8.0, 0.25))
	feet.append(lp)

func _kerb(t0: float, t1: float) -> void:
	var k := ccw([_road(t0, LANE), _road(t1, LANE), _road(t1, LANE + 0.25), _road(t0, LANE + 0.25)])
	_lay_map(k, KERB, "bordillo")
	var n := maxi(1, int(ceil((t1 - t0) / 1.5)))
	for i in range(n):
		var a := _road(t0 + (t1 - t0) * i / n, LANE)
		var b := _road(t0 + (t1 - t0) * (i + 1) / n, LANE)
		var fa := _on(a, LIFT)
		var fb := _on(b, LIFT)
		quad(fa, fb, fb + Vector3(0, KERB - LIFT, 0), fa + Vector3(0, KERB - LIFT, 0), "bordillo", Vector3(-RN.x, 0.0, -RN.y))

## the point of the lane's fence (from the yard's south-east corner to the office's front) at t along the road
func _east(t: float) -> Vector2:
	return Y_SE.lerp(OF1, (t - T_SE) / (T_OF - T_SE))

func _vallas() -> void:
	var gw0: Vector2 = GATE_W[0]
	var gw1: Vector2 = GATE_W[1]
	var ofe := OF1 + (Y_SE - OF1).normalized() * 0.15
	var runs: Array = [[Y_NW + (Y_SW - Y_NW).normalized() * 0.05, gw0, 0.5, FENCE_RED], [gw1, Y_SW, 0.5, FENCE_RED],
		[Y_SW, Y_SE, 0.25, 0xb5b0a6], [Y_SE, _east(float(GATE_E[0])), 0.5, FENCE_RED], [_east(float(GATE_E[1])), ofe, 0.5, FENCE_RED]]
	for i in range(runs.size()):
		var r: Array = runs[i]
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		if i == 2 or i == 3:                     # (the next run starts a little in from the corner: no two walls' tops on one spot)
			a = a + (b - a).normalized() * 0.13
		_fence(a, b, float(r[2]) + i * 0.004, 1.6, int(r[3]))
		fence_m += a.distance_to(b)
	# the gates' pillars, brick-red
	for q: Vector2 in [gw0, gw1, _east(float(GATE_E[0])), _east(float(GATE_E[1]))]:
		var f := _to_frame(q)
		var gy := MapData.height(q) - level
		box(f.x - 0.22, gy - 0.3, f.y - 0.22, 0.44, 2.3, 0.44, FENCE_RED)
		box(f.x - 0.25, gy + 2.0, f.y - 0.25, 0.5, 0.06, 0.5, 0xb9b3a7)
		solid(Vector3(f.x, gy + 0.85, f.y), Vector3(0.44, 2.3, 0.44))
		feet.append(q)

## the banner on the lane's fence: the name in red, «al servicio de todos sus socios»; the green security notice
func _pancarta() -> void:
	var t0 := float(BANNER[0])
	var t1 := float(BANNER[1])
	var a := _east(t0) - RN * 0.16
	var b := _east(t1) - RN * 0.16
	var fa := _to_frame(a)
	var fb := _to_frame(b)
	var gy := minf(MapData.height(a), MapData.height(b)) - level
	face(fa, fb, gy)
	var ln := fa.distance_to(fb)
	var y0 := 0.85
	box(0.0, y0, -0.03, ln, 1.15, 0.03, WHITE)
	_sign(NAME.capitalize().replace(" De ", " de "), Vector3(ln / 2.0, y0 + 0.78, 0.014), 120, RED, 0.0052)
	_sign("al servicio de todos sus socios", Vector3(ln / 2.0, y0 + 0.3, 0.014), 84, 0x1a1a1a, 0.0048)
	box(0.12, y0 + 0.06, 0.0, 0.86, 1.03, 0.012, BLUE)                   # San Isidro at its left end, framed
	quad(Vector3(0.16, y0 + 0.1, 0.016), Vector3(0.94, y0 + 0.1, 0.016), Vector3(0.94, y0 + 1.07, 0.016), Vector3(0.16, y0 + 1.07, 0.016), "isidro", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	# the green notice before it, to the south
	box(-3.05, y0, -0.03, 2.9, 1.15, 0.03, 0x1f8a3c)
	var nt := _sign("TODO EL RECINTO\nPROTEGIDO POR\nCÁMARAS DE\nSEGURIDAD", Vector3(-2.25, y0 + 0.58, 0.014), 34, WHITE, 0.004)
	nt.line_spacing = -4
	nt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box(-0.8, y0 + 0.42, 0.0, 0.52, 0.3, 0.012, WHITE)                    # a camera, drawn (clear of the words)
	box(-0.48, y0 + 0.47, 0.012, 0.15, 0.19, 0.008, 0x1f8a3c)
	home()

## Where a car stops to fill its tank at this station's pumps (Sistemas's tank, 0.4.3; the user, 8 Dec 2026: «un cilindro
## de objetivo... más pequeño y al lado de los surtidores»): one {"p": the stopped car's middle on the map, beside the
## island, "key": the precios.gd key of the co-op's unleaded 95} for each canopy; the other pieces give none. Sistemas's
## props.gd puts the small cylinder there.
func surtidores() -> Array:
	if pumps == 0 or fill_spot == Vector2.ZERO:
		return []
	return [{"p": fill_spot, "key": "labradores_sp95"}]

## Keep the pump providers in scene order across arrivals and changes of town.
func _enter_tree() -> void:
	if not is_in_group(&"matritellus_fuel_stations"):
		add_to_group(&"matritellus_fuel_stations")
