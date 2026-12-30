extends "res://scripts/antigua_buen.gd"
## Where the Calle del Clavel and the Calle de la Alegría come out on the old Madrid–Cádiz road (fourth tour with Street
## View, the ninth place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras Sistemas contesta»). The map had the
## workshops, the fruit store and the furniture house standing round a crossing of bare field. From Street View
## (November 2024) and today's aerial:
##   arriates  the strips along the road, a band of gravel with its trees and a pavement of concrete, their kerbs and lamps
##   cuna      the asphalt before the workshops and round the island with its olive, the signs
##   solar     the bins of the Clavel, the bare plot beside the fruit store, the old asphalt lane along the strip
##   campo     the wired field with its rusty gate, the dirt tracks round it, the low wire along the scrub to the south
##   parking   the asphalt by the furniture house: the car shelter with its hedge of cypress
## The houses are casas_calles.gd's (ale_eu63, atn_3006, clavel_eu2, ale_sa137, atn_alm*, atq_913), the furniture houses
## muebleria.gd's (the strip begins where Cash Mover's paving ends), the lamps north of here alumbrado.gd's, the zebras pasos_cebra.gd's: none of them is moved.
## Races run along this road: but for the trees and lamps nothing solid stands within nine metres of its middle.
## Along the road everything is told in [s, d]: metres down it from (821.1, -164.8), metres out to the east (west: < 0).

const TrazoCV := preload("res://scripts/clavel_cruce_trazo.gd")
const PARTES_CV := ["arriates", "cuna", "solar", "campo", "parking"]
const EJE_CV := [Vector2(821.1, -164.8), Vector2(847.9, -103.4), Vector2(857.4, -81.1), Vector2(864.2, -63.8), Vector2(866.3, -57.7), Vector2(870.5, -46.4), Vector2(878.8, -20.0), Vector2(883.2, -3.8), Vector2(887.6, 15.4)]
const ARRIATES := [[54.0, 65.0, -1.0], [80.8, 103.0, -1.0], [122.0, 191.5, -1.0], [15.5, 53.5, 1.0], [68.5, 108.0, 1.0], [119.5, 191.5, 1.0]]
const GRAVA_D := 5.5
const LOSA_D := 6.9
const TRAS_D := 9.3
const ARBOL_D := 6.35
## [s, side, size]: the broad planes of the west, the thin acacias of the east
const ARBOLES_CV := [[59.1, -1.0, 1.05], [82.8, -1.0, 1.1], [90.2, -1.0, 0.75], [97.6, -1.0, 0.85], [124.2, -1.0, 1.05], [147.4, -1.0, 0.7], [163.1, -1.0, 1.1], [183.0, -1.0, 0.95],
	[26.2, 1.0, 0.7], [36.6, 1.0, 0.75], [51.2, 1.0, 0.75], [75.9, 1.0, 0.75], [89.1, 1.0, 0.62], [104.1, 1.0, 0.85], [122.0, 1.0, 0.65], [131.5, 1.0, 0.7], [140.5, 1.0, 0.95], [154.3, 1.0, 0.85], [168.1, 1.0, 1.0], [177.7, 1.0, 0.62], [186.9, 1.0, 0.75]]
const FAROLAS_CV := [[101.6, -1.0], [152.0, -1.0], [71.0, 1.0], [127.0, 1.0], [172.5, 1.0]]
const OLIVO := Vector2(841.3, -70.4)
const CUBO_FUERA := Vector2(846.42, -91.32)
# the wired field; seen from outside the first point is on the left
const CAMPO_CV := [Vector2(894.44, -142.7), Vector2(882.6, -143.2), Vector2(861.6, -114.4), Vector2(867.2, -98.0), Vector2(888.2, -92.6), Vector2(887.95, -117.95)]
const CANCELA := 30.3                                  # its gate, from here to the corner, metres along the side that gives on the lane
const TECHO_CV := [Vector2(859.22, -136.82), Vector2(853.38, -126.49)]      # the shelter's front, on the outline that the map had there
const SETO_CV := [Vector2(857.3, -124.5), Vector2(865.0, -138.2)]
const CONTENEDORES := [[847.5, 0], [844.3, 0], [842.4, 1], [840.5, 1], [838.6, 2], [836.7, 2], [834.8, 2]]
## the neighbours' cars: where, and the way they look
const SITIOS_CV := {
	"cuna": [[Vector2(829.6, -91.6), Vector2(-0.93, 0.36)], [Vector2(828.4, -94.6), Vector2(-0.93, 0.36)], [Vector2(825.9, -101.1), Vector2(-0.93, 0.36)], [Vector2(824.8, -104.0), Vector2(-0.93, 0.36)]],
	"parking": [[Vector2(857.0, -146.6), Vector2(0.49, 0.87)], [Vector2(849.0, -128.0), Vector2(0.87, 0.49)]]}

static func largos_cv() -> Array:
	var out: Array = [0.0]
	for i in EJE_CV.size() - 1:
		out.append(float(out[i]) + (EJE_CV[i] as Vector2).distance_to(EJE_CV[i + 1]))
	return out

## the spot s metres down the road and d out to the east; at a bend it lies on the line that halves the corner
static func cv(s: float, d := 0.0) -> Vector2:
	var ls := largos_cv()
	var n := EJE_CV.size()
	var i := 0
	while i < n - 2 and s > float(ls[i + 1]):
		i += 1
	var u: Vector2 = ((EJE_CV[i + 1] as Vector2) - (EJE_CV[i] as Vector2)).normalized()
	for j: int in [i, i + 1]:
		if j > 0 and j < n - 1 and absf(s - float(ls[j])) < 0.001:
			var v: Vector2 = ((EJE_CV[j] as Vector2) - (EJE_CV[j - 1] as Vector2)).normalized()
			var w: Vector2 = ((EJE_CV[j + 1] as Vector2) - (EJE_CV[j] as Vector2)).normalized()
			var mid := (v + w).normalized()
			return (EJE_CV[j] as Vector2) + Vector2(mid.y, -mid.x) * d
	return (EJE_CV[i] as Vector2) + u * (s - float(ls[i])) + Vector2(u.y, -u.x) * d

static func rumbo_cv(s: float) -> Vector2:
	return (cv(s + 0.4) - cv(s - 0.4)).normalized()

## the places along the road where a line from s0 to s1 has to bend
static func quiebros(s0: float, s1: float) -> Array:
	var out: Array = [s0]
	for l: float in largos_cv():
		if l > s0 + 0.05 and l < s1 - 0.05:
			out.append(l)
	out.append(s1)
	return out

static func franja(s0: float, s1: float, d0: float, d1: float) -> Array:
	var ss := quiebros(s0, s1)
	var out: Array = []
	for s: float in ss:
		out.append(cv(s, d0))
	ss.reverse()
	for s: float in ss:
		out.append(cv(s, d1))
	return out

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_CV:
		var place = load("res://scripts/clavel_cruce.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "ClavelCruce_" + which
	what = "the old Madrid road by the Calle del Clavel, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["asfalto_cv"] = W._tmat(0x77727a, "asphalt", 3.0)
	_mats["asfalto_viejo"] = W._tmat(0x8d877e, "asphalt", 2.6)
	_mats["hormigon_cv"] = W._tmat(0xc9c1b0, "asphalt", 3.6)
	_mats["grava_cv"] = W._tmat(0x9c9080, "tierra", 1.1)
	_mats["piedra_roja"] = W._tmat(0xa87d66, "tierra", 0.9)
	_mats["terrizo_cv"] = W._tmat(0xcdb48e, "tierra", 2.9)
	_mats["pista_cv"] = W._tmat(0xd6c19c, "tierra", 2.2)
	_mats["escombro"] = W._tmat(0xb3a79a, "tierra", 1.3)
	_mats["arcen"] = W._tmat(0xa58c6b, "tierra", 2.7)
	_mats["cipres_cv"] = W._tmat(0x3f5530, "leaf", 1.2)
	_mats["cipres_claro"] = W._tmat(0x566b3b, "leaf", 1.2)
	_mats["mata_cv"] = W._tmat(0x7d8450, "leaf", 1.0)
	_mats["hormigon"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.22, 1.21, 1.17)), 0.08)
	_mats["red"] = _alambre()
	if parte == "cuna":                                     # (props.gd's random litter bin stood on a corner of pavement that is asphalt now)
		W.sin_muebles.append(Rect2(CUBO_FUERA, Vector2.ZERO).grow(1.5))
	lane = []
	for i in EJE_CV.size() - 1:
		lane.append([EJE_CV[i], EJE_CV[i + 1], 5.5])
	_build_street_shell()
	if parte == "cuna":
		_senal_cv(cv(104.6, -9.6), Vector2(-0.98, 0.2), "stop")
		_senal_cv(cv(82.0, -9.6), Vector2(-0.44, 0.9), "stop")
	if parte == "campo":
		_senal_cv(cv(79.0, 9.55), rumbo_cv(79.0), "ojo", 30)
	if parte == "parking":
		_senal_cv(cv(52.4, 9.55), Vector2(0.45, 0.89), "paso")
	for f: Array in (FAROLAS_CV if parte == "arriates" else []):
		var p := cv(f[0], float(f[1]) * 6.25)
		if _farola_cabe_cv(p):
			_lamp(p)
			home()
			_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _farola_cabe_cv(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 12.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 12.0:
			return false
	return true

## the slope round a floor (ortega.gd), of asphalt where it gives on to a street or the floor is asphalt itself: of earth
## it drew an ochre line between the two
var _firme := false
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
			var out := r.lerp(t, 0.5)
			var street: bool = MapData.road_edge_dist(out) < 0.1 and int(MapData.road_hit.road["k"]) == 0
			var key := "asfalto_cv" if _firme or street else "arcen"
			tri(MapData.at(p, lift), MapData.at(q, lift), MapData.at(t, -0.24), key, Vector3.UP)
			tri(MapData.at(p, lift), MapData.at(t, -0.24), MapData.at(r, -0.24), key, Vector3.UP)

# ---------------- the strips along the road ----------------
func _suelo_arriates() -> void:
	for a: Array in ARRIATES:
		var sg: float = a[2]
		_plancha(franja(a[0], a[1], sg * GRAVA_D, sg * TRAS_D), "grava_cv", 0.076, "clavel_arriate")
		_lay(franja(float(a[0]) + 0.12, float(a[1]) - 0.12, sg * LOSA_D, sg * (TRAS_D - 0.1)), "hormigon_cv", 0.089)
	for a: Array in ARRIATES:                              # the joints of the pavement
		var s: float = float(a[0]) + 3.0
		while s < float(a[1]) - 1.0:
			_lay_map(ccw(franja(s, s + 0.03, float(a[2]) * (LOSA_D + 0.12), float(a[2]) * (TRAS_D - 0.22))), 0.099, 0x958d7e)
			s += 3.0

func _bordillo_cv(a: Vector2, b: Vector2, up := 0.05, hex := 0xc3bcae) -> void:
	home()
	var n := maxi(1, ceili(a.distance_to(b) / 3.0))
	for i in n:
		bar(MapData.at(a.lerp(b, float(i) / n), up), MapData.at(a.lerp(b, float(i + 1) / n), up), 0.14, 0.15, hex)

func _obra_arriates() -> void:
	for a: Array in ARRIATES:
		var sg: float = a[2]
		for d: float in [GRAVA_D + 0.08, LOSA_D - 0.04, TRAS_D - 0.06]:
			var ss := quiebros(a[0], a[1])
			for i in ss.size() - 1:
				_bordillo_cv(cv(ss[i], sg * d), cv(ss[i + 1], sg * d), 0.05 if d < 9.0 else 0.03)
		for s: float in [float(a[0]) + 0.06, float(a[1]) - 0.06]:
			_bordillo_cv(cv(s, sg * GRAVA_D), cv(s, sg * TRAS_D))
	for t: Array in ARBOLES_CV:
		var p := cv(t[0], float(t[1]) * ARBOL_D)
		trees_put.append([p.x, p.y, 0, t[2], float(t[0])])
	var rng := RandomNumberGenerator.new()
	rng.seed = 8201
	home()
	for a: Array in ARRIATES:                              # dry leaves and tufts in the gravel
		var s: float = float(a[0]) + 0.8
		while s < float(a[1]) - 0.6:
			var p := cv(s, float(a[2]) * rng.randf_range(GRAVA_D + 0.35, LOSA_D - 0.35))
			if rng.randf() < 0.55:
				_tuft(p, rng.randf_range(0.12, 0.3), rng)
			s += rng.randf_range(0.7, 1.9)

# ---------------- signs ----------------
## a sign on its post that looks to `to`: "stop", "paso", "ojo" (the triangle) with the limit under it if `kmh` is not 0
func _senal_cv(p: Vector2, to: Vector2, kind: String, kmh := 0) -> void:
	_street_post(_draw_senal_cv.bind(p,to,kind,kmh))

func _draw_senal_cv(p: Vector2, to: Vector2, kind: String, kmh := 0) -> void:
	_xf = Transform3D(Basis(Vector3.UP, atan2(to.x, to.y)), Vector3(p.x, _h(p) + 0.05, p.y))
	box(-0.03, -0.3, -0.07, 0.06, 2.95, 0.05, 0x9a9d9e)
	match kind:
		"stop":
			for ring: Array in [[0.38, 0.0, 0xf0efea], [0.345, 0.012, 0xc1272d]]:
				for i in 8:
					var a := (i + 0.5) * TAU / 8.0
					var b := (i + 1.5) * TAU / 8.0
					var o := Vector3(0, 2.3, float(ring[1]))
					tri(o, o + Vector3(cos(a), sin(a), 0) * float(ring[0]), o + Vector3(cos(b), sin(b), 0) * float(ring[0]), ring[2], Vector3(0, 0, 1))
			for i in 8:                                    # (its grey back)
				var a := (i + 0.5) * TAU / 8.0
				var b := (i + 1.5) * TAU / 8.0
				tri(Vector3(0, 2.3, -0.012), Vector3(cos(a) * 0.38, 2.3 + sin(a) * 0.38, -0.012), Vector3(cos(b) * 0.38, 2.3 + sin(b) * 0.38, -0.012), 0x9a9d9e, Vector3(0, 0, -1))
			_text("STOP", Vector3(0, 2.3, 0.03), 48, 0xf4f3ee, 0.0044)
		"paso":
			box(-0.36, 1.86, -0.02, 0.72, 0.92, 0.02, 0xf1f0ea)
			box(-0.27, 2.12, 0.0, 0.54, 0.54, 0.008, 0x1f58a8)
			tri(Vector3(-0.22, 2.16, 0.014), Vector3(0.22, 2.16, 0.014), Vector3(0, 2.6, 0.014), 0xf4f3ee, Vector3(0, 0, 1))
			box(-0.028, 2.3, 0.016, 0.056, 0.13, 0.006, 0x1d1f22)
			box(-0.075, 2.19, 0.016, 0.045, 0.1, 0.006, 0x1d1f22)
			box(0.03, 2.19, 0.016, 0.045, 0.1, 0.006, 0x1d1f22)
			_text("ATENCIÓN", Vector3(0, 1.97, 0.02), 40, 0xb3272b, 0.0032)
		_:
			for ring: Array in [[0.42, 0.0, 0xc1272d], [0.29, 0.01, 0xf4f3ee]]:
				var o := Vector3(0, 2.52, float(ring[1]))
				var r: float = ring[0]
				tri(o + Vector3(-r * 0.87, -r * 0.5, 0), o + Vector3(r * 0.87, -r * 0.5, 0), o + Vector3(0, r, 0), ring[2], Vector3(0, 0, 1))
			tri(Vector3(-0.365, 2.31, -0.012), Vector3(0.365, 2.31, -0.012), Vector3(0, 2.94, -0.012), 0x9a9d9e, Vector3(0, 0, -1))
			box(-0.02, 2.47, 0.014, 0.04, 0.15, 0.006, 0x1d1f22)
	if kmh > 0:
		for ring: Array in [[0.29, 0.0, 0xc1272d], [0.215, 0.012, 0xf4f3ee]]:
			for i in 16:
				var a := i * TAU / 16.0
				var b := (i + 1) * TAU / 16.0
				var o := Vector3(0, 1.98, float(ring[1]))
				tri(o, o + Vector3(cos(a), sin(a), 0) * float(ring[0]), o + Vector3(cos(b), sin(b), 0) * float(ring[0]), ring[2], Vector3(0, 0, 1))
		for i in 16:
			var a := i * TAU / 16.0
			var b := (i + 1) * TAU / 16.0
			tri(Vector3(0, 1.98, -0.012), Vector3(cos(a) * 0.29, 1.98 + sin(a) * 0.29, -0.012), Vector3(cos(b) * 0.29, 1.98 + sin(b) * 0.29, -0.012), 0x9a9d9e, Vector3(0, 0, -1))
		_text(str(kmh), Vector3(0, 1.98, 0.03), 48, 0x1d1f22, 0.0052)
	home()
	solid(MapData.at(p, 1.4), Vector3(0.08, 2.8, 0.08))
	feet.append(p)

# ---------------- the asphalt before the workshops, the island ----------------
func _suelo_cuna() -> void:
	_firme = true
	_plancha(TrazoCV.TALLERES, "asfalto_cv", 0.02, "clavel_talleres")
	_plancha(TrazoCV.CUNA, "asfalto_cv", 0.02, "clavel_cuna")
	_firme = false
	_lay(TrazoCV.ISLETA, "piedra_roja", 0.08)

func _obra_cuna() -> void:
	var n: int = TrazoCV.ISLETA.size()
	for i in n:
		_bordillo_cv(TrazoCV.ISLETA[i], TrazoCV.ISLETA[(i + 1) % n], 0.06)
	trees_put.append([OLIVO.x, OLIVO.y, 1, 0.72, 1.1])
	var rng := RandomNumberGenerator.new()
	rng.seed = 8211
	home()
	var ring := ccw(TrazoCV.ISLETA)
	var left := 80
	for i in 600:                                          # the broken red stone that covers it
		var p := Vector2(rng.randf_range(837.6, 845.2), rng.randf_range(-77.0, -66.8))
		if left > 0 and Geometry2D.is_point_in_polygon(p, ring) and p.distance_to(OLIVO) > 0.35:
			left -= 1
			ball(MapData.at(p, 0.09), rng.randf_range(0.05, 0.1), [0xa87862, 0xb98d75, 0x8f6957, 0xc7a48c][rng.randi() % 4], 0.6, 5, 3)
	# who comes out on the main road stops

# ---------------- the bins and the bare plot ----------------
func _suelo_solar() -> void:
	_plancha(TrazoCV.CARRIL, "asfalto_viejo", 0.02, "clavel_carril")
	_plancha(TrazoCV.SOLAR, "terrizo_cv", 0.02, "clavel_solar")

## the spot of the Clavel's south kerb at that x, `out` metres past the asphalt
static func borde_clavel(x: float, out: float) -> Vector2:
	var a := Vector2(826.3, -59.3)
	var b := Vector2(845.6, -61.6)
	if x > 845.6:
		a = b
		b = Vector2(866.3, -57.7)
	var u := (b - a).normalized()
	return a + u * ((x - a.x) / u.x) + Vector2(-u.y, u.x) * (3.75 + out)

func _obra_solar() -> void:
	for c: Array in CONTENEDORES:                          # (the town's own bins, props.gd: they can be knocked over)
		W.extra_props.append(["container", borde_clavel(c[0], 0.75), PI, c[1]])
	# the bell for the glass, green, with its two round mouths and the ring that lifts it
	var p := borde_clavel(851.1, 1.0)
	home()
	var o := MapData.at(p)
	drum(o - Vector3.UP * 0.1, 0.84, 0.8, 0.45, 0x2f7d3c, 14)
	drum(o + Vector3.UP * 0.35, 0.8, 0.66, 0.75, 0x35883f, 14)
	ball(o + Vector3.UP * 1.1, 0.66, 0x35883f, 0.55, 14, 6)
	bar(o + Vector3.UP * 1.4, o + Vector3.UP * 1.62, 0.05, 0.05, 0x3a3c3e)
	for s: float in [-0.36, 0.36]:
		ball(o + Vector3(s, 1.02, -0.6), 0.13, 0x16181a, 1.0, 8, 5)
	box(o.x - 0.2, o.y + 0.6, o.z - 0.79, 0.4, 0.22, 0.02, 0x2b57a5)
	solid(o + Vector3.UP * 0.75, Vector3(1.4, 1.7, 1.4))
	feet.append(p)
	# the orange one for the oil
	p = borde_clavel(849.2, 0.75)
	o = MapData.at(p)
	box(o.x - 0.38, o.y - 0.1, o.z - 0.36, 0.76, 1.45, 0.72, 0xd9642a)
	box(o.x - 0.41, o.y + 1.35, o.z - 0.39, 0.82, 0.07, 0.78, 0xb9501e)
	box(o.x - 0.22, o.y + 1.05, o.z - 0.375, 0.44, 0.16, 0.02, 0x2a2c30)
	solid(o + Vector3.UP * 0.7, Vector3(0.78, 1.5, 0.74))
	feet.append(p)
	# the weeds that grow over the plot, thickest to the south and at the foot of the store
	_prado(Array(ccw([Vector2(842.3, -50.2), Vector2(844.6, -50.0), Vector2(847.8, -22.0), Vector2(845.9, -21.0)])), 90, 8221, 0.15, 0.5, 0.75)
	_prado(Array(ccw([Vector2(847.0, -38.0), Vector2(856.2, -37.0), Vector2(859.6, -21.5), Vector2(848.2, -23.0)])), 120, 8222, 0.15, 0.45, 0.3)
	_prado(Array(ccw([cv(156.5, -18.4), cv(191.0, -18.6), cv(191.0, -24.0), cv(156.5, -23.0)])), 150, 8223, 0.25, 0.6, 0.6)
	# the hedge gone wild behind the store
	var rng := RandomNumberGenerator.new()
	rng.seed = 8224
	_seto_cv(Vector2(823.3, -38.0), Vector2(825.6, -21.5), 1.15, 3.4, rng)
	for q: Array in [[849.4, -36.6, 0.2], [850.1, -36.1, 0.14], [848.9, -35.9, 0.12], [858.4, -24.6, 0.16]]:
		home()
		ball(MapData.at(Vector2(q[0], q[1]), float(q[2]) * 0.4), q[2], 0xb3a48f, 0.6, 6, 4)

## a tall hedge of cypress grown together, and what stops you
func _seto_cv(a: Vector2, b: Vector2, r: float, tall: float, rng: RandomNumberGenerator) -> void:
	home()
	var ln := a.distance_to(b)
	var n := maxi(2, roundi(ln / (r * 1.15)))
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n) + Vector2(rng.randf_range(-0.15, 0.15), rng.randf_range(-0.15, 0.15))
		var o := MapData.at(p)
		var h := tall * rng.randf_range(0.86, 1.08)
		var key: String = "cipres_cv" if rng.randf() < 0.65 else "cipres_claro"
		ball(o + Vector3.UP * h * 0.27, r, key, h * 0.3 / r, 8, 5)
		ball(o + Vector3.UP * h * 0.62, r * 0.82, key, h * 0.36 / r, 8, 5)
	var d := b - a
	var turn := atan2(-d.y, d.x)
	for i in maxi(1, ceili(ln / 4.0)):
		var m := maxi(1, ceili(ln / 4.0))
		var q := a.lerp(b, (i + 0.5) / m)
		solid(MapData.at(q, tall * 0.45), Vector3(ln / m, tall, r * 1.5), turn)

# ---------------- the wired field and the tracks ----------------
func _suelo_campo() -> void:
	_plancha(TrazoCV.TERRIZO, "terrizo_cv", 0.02, "clavel_terrizo")
	_plancha(TrazoCV.PISTA_S, "pista_cv", 0.032, "clavel_pista_s")
	_plancha(TrazoCV.PISTA_L, "pista_cv", 0.02, "clavel_pista_l")
	_plancha(TrazoCV.ERA, "terrizo_cv", 0.02, "clavel_era")

func _obra_campo() -> void:
	var c: Array = CAMPO_CV
	_cerca_campo(c[0], c[1], 1.5)
	var u: Vector2 = ((c[2] as Vector2) - (c[1] as Vector2)).normalized()
	var g0: Vector2 = (c[1] as Vector2) + u * CANCELA
	var g1: Vector2 = c[2]
	_cerca_campo(c[1], g0, 1.5)
	_cancela_cv(g0, g1)
	for i in range(2, 5):
		_cerca_campo(c[i], c[i + 1], 1.5)
	# the low wire along the back of the pavement, before the scrub
	for l: Array in [[93.0, 107.5], [120.5, 191.0]]:
		var ss := quiebros(l[0], l[1])
		for i in ss.size() - 1:
			_cerca_campo(cv(ss[i + 1], 9.9), cv(ss[i], 9.9), 1.15)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8231
	home()
	for i in 26:                                           # the heap of rubble inside the corner, the white slab at the far one
		var t := rng.randf() * TAU
		var p := Vector2(866.6, -109.0) + Vector2(cos(t) * 1.9, sin(t) * 1.2) * sqrt(rng.randf())
		var r := rng.randf_range(0.14, 0.34)
		ball(MapData.at(p, r * 0.4), r, [0xb9ac97, 0xb58a70, 0xa89c88, 0xcfc6b4][rng.randi() % 4], 0.6, 6, 4)
	_pared(Vector2(882.0, -95.1), Vector2(886.9, -93.9), 0.5, "blanco", 0xcfc8b8, 0.4)
	_prado(Array(ccw([Vector2(863.2, -114.2), Vector2(868.2, -99.2), Vector2(886.6, -94.6), Vector2(886.2, -117.6), Vector2(884.6, -133.0), Vector2(882.8, -140.4)])), 260, 8232, 0.25, 0.7, 0.45)
	_prado(Array(ccw([cv(94.0, 11.2), cv(107.0, 11.2), Vector2(884.0, -64.4), Vector2(898.0, -65.0), Vector2(899.0, -82.0), Vector2(880.0, -85.6)])), 170, 8233, 0.3, 0.8, 0.35)
	_prado(Array(ccw([cv(121.0, 11.0), cv(191.0, 11.0), cv(191.0, 26.0), cv(121.0, 24.0)])), 260, 8234, 0.3, 0.85, 0.35)
	for q: Array in [[Vector2(903.4, -43.0), 3.4, 0.36], [Vector2(898.8, -33.0), 2.9, 0.34], [Vector2(906.2, -40.2), 2.2, 0.38]]:      # the white earth somebody tipped there
		home()
		var r: float = q[1]
		var up: float = q[2]
		ball(MapData.at(q[0], -0.25), r, "escombro", up, 12, 6)
		solid(MapData.at(q[0], r * up * 0.3), Vector3(r * 1.1, r * up, r * 1.1))
		feet.append(q[0])

## the gate of rusty bars, two leaves between their posts
func _cancela_cv(a: Vector2, b: Vector2) -> void:
	_reja_ca(a, b, 0.05, 1.55, 0x6b3f2c, 0.16)
	home()
	for p: Vector2 in [a, b]:
		box(p.x - 0.08, _h(p) - 0.3, p.y - 0.08, 0.16, 2.0, 0.16, 0x5b3527)
	var m := a.lerp(b, 0.5)
	box(m.x - 0.05, _h(m) - 0.05, m.y - 0.05, 0.1, 1.72, 0.1, 0x5b3527)

# ---------------- the parking of the furniture house ----------------
func _suelo_parking() -> void:
	_firme = true
	_plancha(TrazoCV.APARCAMIENTO, "asfalto_cv", 0.02, "clavel_parking")
	_firme = false

## the shelter for the cars: dark steel, its roof of slats, the railing they lean on, the hedge behind
func _obra_parking() -> void:
	var a: Vector2 = TECHO_CV[0]
	var b: Vector2 = TECHO_CV[1]
	var ln := face(a, b)
	_xf.origin.y = _h((a + b) / 2.0)
	var deep := 2.84
	for i in 5:
		var x := 0.06 + (ln - 0.12) * i / 4.0
		for z: float in [-0.06, -deep + 0.06]:
			box(x - 0.05, -0.5, z - 0.05, 0.1, 2.85, 0.1, 0x2d2a28)
		box(x - 0.04, 2.22, -deep, 0.08, 0.14, deep, 0x2d2a28)
	for z: float in [-0.12, -deep + 0.02]:
		box(0.0, 2.3, z, ln, 0.14, 0.1, 0x2d2a28)
	for k in 9:
		box(-0.1, 2.44, -0.1 - k * (deep - 0.16) / 8.0, ln + 0.2, 0.035, 0.14, 0x3a3431)
	for k in 6:                                            # (the boards of its front, low, and of its back, high)
		box(0.05, 0.12 + k * 0.17, -0.09, ln - 0.1, 0.11, 0.03, 0x453a33)
	for k in 11:
		box(0.05, 0.12 + k * 0.19, -deep + 0.05, ln - 0.1, 0.13, 0.03, 0x453a33)
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8241
	_seto_cv(SETO_CV[0], SETO_CV[1], 1.1, 3.9, rng)
	# the big jar of clay at the corner, and the white cone by it
	var p := Vector2(853.6, -121.6)
	home()
	var o := MapData.at(p, 0.02)
	drum(o, 0.3, 0.52, 0.55, 0xa9623f, 12)
	drum(o + Vector3.UP * 0.55, 0.52, 0.34, 0.55, 0xb06a45, 12)
	drum(o + Vector3.UP * 1.1, 0.34, 0.39, 0.12, 0x9c5737, 12)
	solid(o + Vector3.UP * 0.6, Vector3(0.85, 1.3, 0.85))
	feet.append(p)
	drum(MapData.at(Vector2(855.0, -120.9), 0.02), 0.22, 0.05, 0.6, 0xe9e6dd, 10)

# ---------------- the neighbours' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return SITIOS_CV.has(parte)

func makes() -> Array:
	return ["z15", "panda", "julietta", "panda", "cuatrolatas"]

func bays() -> int:
	return SITIOS_CV[parte].size()

func wanted(hour: float) -> int:
	var day := hour >= 8.0 and hour < 20.0
	return (4 if day else 2) if parte == "cuna" else (2 if day else 0)

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_CV[parte][i]
	var u: Vector2 = q[1]
	return [q[0], atan2(u.x, u.y)]
