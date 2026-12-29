extends "res://scripts/antigua_buen.gd"
## The end of the Calle de los Segadores and of the street that comes down from the Camino de Toledo, by Kebab Luis
## (fourth tour with Street View, the tenth place; the user, 28 Dec 2026: «Sigue con lo siguiente mientras Sistemas acaba
## el tráiler»). The map had the two streets stopping in open field. From today's aerial, Street View from the Camino de
## Toledo (November 2024) and from the other end of the Segadores (March 2013); no car of Google's went down here:
##   tapia     the wall of concrete panels from the nave of the Camino de Toledo to the field, stepping down with the
##             slope, its rusty gate, the pavement and its clipped shrubs, those across the street, the lamps
##   corral    the yard behind it: a palm, the box of an old van, a container, a trailer, pallets, two sheds
##   esquina   the low nave with the red roof on the corner, its walled yard, the pavement round it
##   solar     the plot between it and the grey house, behind its wire and its pillars for the meters
##   campo     the concrete where the street ends, the dirt track behind the plots, the ploughed field, the heap of stone
## The houses are casas_calles.gd's (ctol_27, labradores_11...), and none is moved. Kebab Luis is kebab.gd's, up the street.
## cam(s, d): metres down the street from the Camino de Toledo, metres out from its middle to the wall;
## seg(t, d): metres up the Segadores from the crossing, metres out from its middle to the field.

const PARTES_SG := ["tapia", "corral", "esquina", "solar", "campo"]
const CAM0 := Vector2(-741.3, -462.0)
const CAM_U := Vector2(-0.54396, 0.83911)
const SEG0 := Vector2(-796.2, -377.4)
const SEG_U := Vector2(-0.7961, -0.60517)
const BORDE_SG := 3.78                                 # where the asphalt ends, in both
const TAPIA_S := [45.15, 48.6, 119.6]                   # the wall: its gate from, to; its end
const TAPIA_ALTO := 2.8
const FRENTE_SG := 4.92                                # the line of the fronts in the Segadores (labradores_11's)
const ESQ_T := [10.5, 24.4]                           # the corner plot, along the Segadores
const ESQ_D := [11.2, 19.0]                           # the nave, from its yard to the back
const PUERTA_SG := [6.4, 9.8]                          # the yard's gate, on the other street
const SOLAR_T := [24.6, 53.9]
## the clipped shrubs: [s, d, how big]
const SETOS_SG := [[18.0, 4.7, 0.62], [24.5, 4.7, 0.5], [31.0, 4.7, 0.66], [37.5, 4.7, 0.52], [53.0, 4.65, 0.56], [59.5, 4.65, 0.62], [63.0, 4.65, 0.5], [75.5, 4.65, 0.6], [79.0, 4.65, 0.55], [91.5, 4.65, 0.58], [112.0, 4.65, 0.7],
	[75.2, -7.7, 0.6], [81.2, -7.8, 0.66], [87.6, -7.8, 0.62]]
const FAROLAS_SG := [[64.5, -4.5], [90.5, -4.5], [117.4, -4.6]]
const POSTE_SG := [123.8, 5.4]
const CORRAL_SG := [Vector2(-761.4, -415.4), Vector2(-757.6, -415.9), Vector2(-749.5, -410.4), Vector2(-744.6, -409.0), Vector2(-727.6, -399.4), Vector2(-733.5, -384.0), Vector2(-745.0, -375.0), Vector2(-765.0, -335.6), Vector2(-799.6, -358.3)]
const LINDE := [Vector2(-800.4, -357.5), Vector2(-785.0, -347.3), Vector2(-781.0, -344.6), Vector2(-765.3, -334.2), Vector2(-740.0, -317.0)]      # the yard's fence on the field; its way in is between the second and the third
const MALLA_E := [Vector2(-745.0, -375.0), Vector2(-765.3, -334.2)]
const PALMERA_SG := Vector2(-755.0, -408.6)
const COBERTIZOS := [[[Vector2(-731.4, -381.2), Vector2(-725.4, -381.2), Vector2(-725.4, -374.2), Vector2(-731.4, -374.2)], 3.0, "revoco_sg"], [[Vector2(-729.7, -373.6), Vector2(-725.4, -373.6), Vector2(-725.6, -360.2), Vector2(-730.1, -360.2)], 2.5, "blanco"]]
const TIERRA_A := [Vector2(-801.6, -355.4), Vector2(-767.6, -332.2), Vector2(-780.0, -313.6), Vector2(-815.0, -337.0)]
const CAMINO_SG := [[66.0, 30.6], [54.0, 28.9], [36.0, 25.6], [18.4, 23.1], [10.0, 21.6]]       # in seg()...
const CAMINO_FIN := [[121.0, -7.5], [121.0, 4.7]]      # ...and its end, in cam()
const MONTON_SG := Vector2(-836.0, -357.0)
## the neighbours' cars: [s, d, 1 down the street, -1 up it]
const SITIOS_SG := {"esquina": [[111.4, -5.1, 1]], "tapia": [[104.6, 5.1, -1]]}

static func cam(s: float, d := 0.0) -> Vector2:
	return CAM0 + CAM_U * s + Vector2(CAM_U.y, -CAM_U.x) * d

static func seg(t: float, d := 0.0) -> Vector2:
	return SEG0 + SEG_U * t + Vector2(SEG_U.y, -SEG_U.x) * d

## the foot of the long wall, on the line of the nave's front
static func pie_tapia(s: float) -> Vector2:
	return cam(s, 8.05 - 0.0171 * (s - 45.4))

static func eje_camino() -> Array:
	return CAMINO_SG.map(func(q): return seg(q[0], q[1])) + CAMINO_FIN.map(func(q): return cam(q[0], q[1]))

static func acera_esquina() -> Array:
	return [seg(3.45, BORDE_SG), seg(SOLAR_T[1], BORDE_SG), seg(SOLAR_T[1], FRENTE_SG), seg(ESQ_T[0], FRENTE_SG), seg(ESQ_T[0], ESQ_D[1]), cam(119.6, -11.9), cam(119.6, -BORDE_SG)]

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_SG:
		var place = load("res://scripts/segadores_fin.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Segadores_" + which
	what = "the end of the Calle de los Segadores, " + which
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["losas_sg"] = W._tmat(0xd0c6b2, "pavement", 1.6)
	_mats["hormigon_sg"] = W._tmat(0xbdb5a6, "asphalt", 3.6)
	_mats["tierra_sg"] = W._tmat(0xc6b089, "tierra", 2.6)
	_mats["senda_sg"] = W._tmat(0xcbb28c, "tierra", 1.7)
	_mats["labor_sg"] = W._tmat(0xb48f61, "tierra", 1.6)
	_mats["firme_sg"] = W._tmat(0x77727a, "asphalt", 3.0)
	_mats["arcen"] = W._tmat(0xa8926c, "tierra", 1.6)
	_mats["piedra_sg"] = W._tmat(0xcdb48c, "tierra", 0.9)
	_mats["seto_sg"] = W._tmat(0x4a5f33, "leaf", 1.2)
	_mats["mata_sg"] = W._tmat(0x748048, "leaf", 1.2)
	_mats["palma_sg"] = W._tmat(0x5f7a3a, "leaf", 1.2)
	_mats["panel_sg"] = Tex.mat("painted_plaster_wall", Color(0.82, 0.79, 0.73))
	_mats["revoco_sg"] = Tex.mat("painted_plaster_wall", Color(0.9, 0.86, 0.78))
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.2, 1.19, 1.15)), 0.08)
	_mats["bloque"] = _glow(_blocks(Color(0.93, 0.92, 0.89)), 0.05)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["chapa_roja"] = _sheets(Color(0.74, 0.22, 0.17))
	_mats["red"] = _alambre()
	lane = [[cam(0.0), cam(116.5), 3.75], [seg(0.0), seg(117.0), 3.75]]
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for f: Array in (FAROLAS_SG if parte == "tapia" else []):
		var p := cam(f[0], f[1])
		if _farola_cabe_sg(p):
			_lamp(p)
			home()
			_commit()
	for p: Vector2 in feet:
		MapData.keep_walk_clear(PackedVector2Array([p + Vector2(-0.15, -0.15), p + Vector2(0.15, -0.15), p + Vector2(0.15, 0.15), p + Vector2(-0.15, 0.15)]))
	W.add_trees(trees_put)

func _farola_cabe_sg(p: Vector2) -> bool:
	for l: Vector3 in W.lamp_spots:
		if Vector2(l.x, l.z).distance_to(p) < 10.0:
			return false
	for l: Dictionary in W.lamp_bodies:
		if Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(p) < 10.0:
			return false
	return true

static func _tira_sg(l: Array, half: float) -> Array:
	var left: Array = []
	var right: Array = []
	for i in l.size():
		var u: Vector2 = ((l[mini(i + 1, l.size() - 1)] as Vector2) - l[maxi(i - 1, 0)]).normalized()
		left.append((l[i] as Vector2) + Vector2(u.y, -u.x) * half)
		right.push_front((l[i] as Vector2) - Vector2(u.y, -u.x) * half)
	return left + right

## the slope round a floor (ortega.gd), of asphalt where it gives on to a street: of earth it drew an
## ochre line there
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
			var key := "firme_sg" if street else "arcen"
			tri(MapData.at(p, lift), MapData.at(q, lift), MapData.at(t, -0.24), key, Vector3.UP)
			tri(MapData.at(p, lift), MapData.at(t, -0.24), MapData.at(r, -0.24), key, Vector3.UP)

# ---------------- the long wall and its street ----------------
func _suelo_tapia() -> void:
	_plancha([cam(45.3, BORDE_SG), cam(TAPIA_S[2], BORDE_SG), pie_tapia(TAPIA_S[2]), pie_tapia(45.3)], "losas_sg", 0.02, "segadores_acera_t")
	_lay_map(ccw([cam(45.3, BORDE_SG), cam(TAPIA_S[2], BORDE_SG), cam(TAPIA_S[2], BORDE_SG + 0.14), cam(45.3, BORDE_SG + 0.14)]), 0.034, 0xb7b1a5)

func _obra_tapia() -> void:
	_portalon(pie_tapia(TAPIA_S[0]), pie_tapia(TAPIA_S[1]), 2.45, 0x7a5a45, 0x553e30)
	var n := roundi((float(TAPIA_S[2]) - float(TAPIA_S[1])) / 5.0)
	var last := -INF
	for i in n:
		var a := pie_tapia(lerpf(TAPIA_S[1], TAPIA_S[2], float(i) / n))
		var b := pie_tapia(lerpf(TAPIA_S[1], TAPIA_S[2], float(i + 1) / n))
		var ln := face(a, b)
		var y := _span(a, b)
		var top := y.y + TAPIA_ALTO
		box(0.0, y.x - 0.5, -0.16, ln, top - y.x + 0.5, 0.16, "panel_sg")
		for k in 5:                                          # the joints of its slabs
			box(0.09, y.y + 0.42 + k * 0.5, 0.0, ln - 0.18, 0.025, 0.008, 0x9b9487)
		box(-0.09, y.x - 0.5, -0.2, 0.18, maxf(top, last) + 0.08 - y.x + 0.5, 0.26, 0xaaa395)
		if i == n - 1:
			box(ln - 0.09, y.x - 0.5, -0.2, 0.18, top + 0.08 - y.x + 0.5, 0.26, 0xaaa395)
		last = top
		solid(_xf * Vector3(ln / 2.0, (y.x + top) / 2.0 - 0.2, -0.08), Vector3(ln + 0.02, top - y.x + 0.5, 0.2), _xf.basis.get_euler().y)
	home()
	for q: Array in SETOS_SG:
		_seto_sg(cam(q[0], q[1]), q[2])
	var rng := RandomNumberGenerator.new()
	rng.seed = 9401
	for i in 46:                                             # what grows at the wall's foot
		var s := rng.randf_range(50.0, 119.0)
		_tuft(pie_tapia(s) - Vector2(CAM_U.y, -CAM_U.x) * rng.randf_range(0.28, 0.5), rng.randf_range(0.08, 0.24), rng)

## a shrub clipped into a ball, on its short trunk
func _seto_sg(p: Vector2, r: float) -> void:
	home()
	var o := MapData.at(p)
	drum(o - Vector3.UP * 0.2, 0.06, 0.05, 0.6, 0x5d4a38, 6)
	ball(o + Vector3.UP * (r + 0.22), r, "seto_sg", 0.98, 9, 6)
	solid(o + Vector3.UP * 0.6, Vector3(r * 1.1, 1.2, r * 1.1))
	feet.append(p)

# ---------------- the yard behind it ----------------
func _suelo_corral() -> void:
	_plancha(CORRAL_SG, "tierra_sg", 0.02, "segadores_corral")

func _obra_corral() -> void:
	for i: int in [0, 2, 3]:                                 # (nothing between the second and the third: the way in)
		_alambrada(LINDE[i], LINDE[i + 1], 0.05, 1.6, false, 4.0)
		_tope(LINDE[i], LINDE[i + 1], 1.6)
	_alambrada(MALLA_E[0], MALLA_E[1], 0.05, 1.6, false, 4.0)
	_tope(MALLA_E[0], MALLA_E[1], 1.6)
	for c: Array in COBERTIZOS:
		_bloque(c[0], c[1], c[2])
	home()
	_palmera_sg(PALMERA_SG, 3.6)
	trees_put.append([-746.9, -406.2, 0, 0.8, 1.3])
	_cajon(Vector2(-765.2, -379.0), 1.05, Vector3(4.4, 2.0, 2.0), 0xd8cdb4, 0x8a5a3c)      # an old van's box, on blocks
	_cajon(Vector2(-782.2, -364.5), -0.7, Vector3(5.2, 2.1, 2.1), 0xb4b7b4, 0x6f7472)
	_remolque(Vector2(-752.0, -397.4), 1.0)
	_grada(Vector2(-757.0, -369.6), 0.4, 0x7a4a30)
	for q: Array in [[-770.3, -382.6, 0.3, 6], [-771.8, -381.2, 0.5, 3], [-767.6, -368.4, 1.2, 4]]:
		_palets(Vector2(q[0], q[1]), q[2], q[3])
	for q: Array in [[-774.4, -374.0, 0.0], [-773.6, -373.2, 0.7], [-764.3, -364.9, 1.9], [-762.9, -366.0, 0.4]]:
		_rueda_vieja(Vector2(q[0], q[1]), q[2])
	for q: Array in [[-766.8, -400.8, 1.0], [-769.6, -396.4, 0.8], [-773.8, -389.2, 0.75], [-780.6, -379.8, 0.9], [-791.6, -361.8, 1.0], [-787.0, -353.6, 1.2], [-782.4, -350.0, 0.9], [-774.8, -345.0, 1.1], [-760.8, -353.4, 0.8]]:
		_arbusto(Vector2(q[0], q[1]), q[2], "mata_sg")
	_prado([Vector2(-797.0, -358.6), Vector2(-789.0, -366.0), Vector2(-770.0, -352.0), Vector2(-768.4, -339.8), Vector2(-783.0, -349.4)], 190, 9411, 0.25, 0.75, 0.6)
	_prado([Vector2(-763.0, -411.0), Vector2(-757.0, -404.0), Vector2(-785.0, -364.0), Vector2(-790.0, -367.0)], 120, 9412, 0.15, 0.5, 0.4)

## a box off some lorry or a container: its ribs, its two doors at one end, on wooden blocks
func _cajon(p: Vector2, turn: float, size: Vector3, hex: int, trim: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP, turn), MapData.at(p, 0.02))
	for x: float in [-0.36, 0.36]:
		for z: float in [-0.36, 0.36]:
			box(x * size.x - 0.12, -0.3, z * size.z - 0.12, 0.24, 0.62, 0.24, 0x6b573f)
	box(-size.x / 2.0, 0.32, -size.z / 2.0, size.x, size.y, size.z, hex)
	for y: float in [0.3, 0.3 + size.y - 0.08]:
		box(-size.x / 2.0 - 0.03, y, -size.z / 2.0 - 0.03, size.x + 0.06, 0.1, size.z + 0.06, trim)
	for s: float in [-1.0, 1.0]:
		for k in 7:
			box(-size.x / 2.0 + size.x * (k + 0.5) / 7.0 - 0.03, 0.42, s * (size.z / 2.0 + 0.012) - 0.012, 0.06, size.y - 0.22, 0.024, trim)
	for z: float in [-0.25, 0.25]:
		box(size.x / 2.0, 0.44, z * size.z - 0.02, 0.03, size.y - 0.26, 0.04, trim)
	box(size.x / 2.0, 0.42, -0.012, 0.012, size.y - 0.22, 0.024, 0x3a3734)
	home()
	solid(MapData.at(p, 0.3 + size.y / 2.0), Vector3(size.x, size.y + 0.6, size.z), turn)

func _palmera_sg(p: Vector2, tall: float) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9413
	var o := MapData.at(p)
	drum(o - Vector3.UP * 0.2, 0.34, 0.26, tall + 0.2, 0x7d6448, 9)
	for k in 5:
		drum(o + Vector3.UP * (0.4 + k * tall / 5.5), 0.36 - k * 0.015, 0.3 - k * 0.015, 0.2, 0x6a543c, 9)
	var top := o + Vector3.UP * tall
	ball(top, 0.4, "palma_sg", 0.8, 7, 4)
	for i in 20:
		var a := TAU * i / 20.0 + rng.randf_range(-0.1, 0.1)
		var up := rng.randf_range(0.1, 1.0)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var spine: Array = [top, top + out * 0.9 + Vector3.UP * (0.3 + up * 0.6), top + out * 1.8 + Vector3.UP * (up * 0.7), top + out * 2.5 + Vector3.UP * (up * 0.7 - 0.95)]
		var half: Array = [0.05, 0.24, 0.27, 0.03]
		for k in 3:
			for s: float in [1.0, -1.0]:
				quad(spine[k] - side * half[k], spine[k] + side * half[k], spine[k + 1] + side * half[k + 1], spine[k + 1] - side * half[k + 1], "palma_sg", (Vector3.UP + out * 0.3) * s,
					[Vector2(0, k), Vector2(1, k), Vector2(1, k + 1), Vector2(0, k + 1)] if _con_uv("palma_sg") else null)
	solid(o + Vector3.UP * tall / 2.0, Vector3(0.55, tall, 0.55))
	feet.append(p)

# ---------------- the nave on the corner ----------------
func _suelo_esquina() -> void:
	_plancha(acera_esquina(), "losas_sg", 0.02, "segadores_acera_e")
	_lay_map(ccw([seg(3.6, BORDE_SG), seg(SOLAR_T[1], BORDE_SG), seg(SOLAR_T[1], BORDE_SG + 0.14), seg(3.6, BORDE_SG + 0.14)]), 0.034, 0xb7b1a5)
	_lay_map(ccw([cam(104.6, -BORDE_SG), cam(119.6, -BORDE_SG), cam(119.6, -BORDE_SG - 0.14), cam(104.6, -BORDE_SG - 0.14)]), 0.034, 0xb7b1a5)
	_plancha([seg(ESQ_T[0] + 0.2, FRENTE_SG + 0.2), seg(ESQ_T[1] - 0.2, FRENTE_SG + 0.2), seg(ESQ_T[1] - 0.2, ESQ_D[0]), seg(ESQ_T[0] + 0.2, ESQ_D[0])], "hormigon_sg", 0.02, "segadores_patio")

func _obra_esquina() -> void:
	var t0: float = ESQ_T[0]
	var t1: float = ESQ_T[1]
	var d0: float = ESQ_D[0]
	var key := "revoco_sg"
	# the yard's walls (no photograph shows its gate: the ramp of concrete before it is in the aerial)
	_pared(seg(t0, FRENTE_SG), seg(t1, FRENTE_SG), 2.4, key, 0xb9b2a4, 0.2)
	_pared(seg(t1, FRENTE_SG + 0.24), seg(t1, d0), 2.4, key, 0xb9b2a4, 0.2)
	_pared(seg(t0, d0), seg(t0, PUERTA_SG[1]), 2.4, key, 0xb9b2a4, 0.2)
	_portalon(seg(t0, PUERTA_SG[1]), seg(t0, PUERTA_SG[0]), 2.3, 0x8f979a, 0x6b7072)
	_pared(seg(t0, PUERTA_SG[0]), seg(t0, FRENTE_SG + 0.24), 2.4, key, 0xb9b2a4, 0.2)
	_nave_roja(key)
	# (no house of the map stands here: nobody else knows of it, so no plants inside and no walk drawn across)
	var plot := ccw([seg(t0, FRENTE_SG), seg(t1, FRENTE_SG), seg(t1, ESQ_D[1]), seg(t0, ESQ_D[1])])
	W.street_plots.append({"id": "segadores_nave", "cleared": plot})
	MapData.keep_walk_clear(plot)

func _nave_roja(key: String) -> void:
	var a := seg(ESQ_T[0], ESQ_D[0])
	var b := seg(ESQ_T[1], ESQ_D[0])
	var deep: float = float(ESQ_D[1]) - float(ESQ_D[0])
	var lo := INF
	var hi := -INF
	for p: Vector2 in [a, b, seg(ESQ_T[0], ESQ_D[1]), seg(ESQ_T[1], ESQ_D[1])]:
		lo = minf(lo, _h(p))
		hi = maxf(hi, _h(p))
	var ln := face(a, b)
	_xf.origin.y = hi
	var under := lo - hi - 0.5
	var eave := 3.4                                          # low on the yard's side, higher at the back
	var ridge := 4.5
	quad(Vector3(0, under, 0), Vector3(ln, under, 0), Vector3(ln, eave, 0), Vector3(0, eave, 0), key, Vector3(0, 0, 1))
	quad(Vector3(ln, under, -deep), Vector3(0, under, -deep), Vector3(0, ridge, -deep), Vector3(ln, ridge, -deep), key, Vector3(0, 0, -1))
	quad(Vector3(0, under, -deep), Vector3(0, under, 0), Vector3(0, eave, 0), Vector3(0, ridge, -deep), key, Vector3(-1, 0, 0))
	quad(Vector3(ln, under, 0), Vector3(ln, under, -deep), Vector3(ln, ridge, -deep), Vector3(ln, eave, 0), key, Vector3(1, 0, 0))
	var k := (ridge - eave) / deep
	var z0 := 0.3
	var z1 := -deep - 0.15
	var y0 := eave + 0.05 - z0 * k
	var y1 := eave + 0.05 - z1 * k
	for s: float in [1.0, -1.0]:
		quad(Vector3(-0.1, y0 + s * 0.02, z0), Vector3(ln + 0.1, y0 + s * 0.02, z0), Vector3(ln + 0.1, y1 + s * 0.02, z1), Vector3(-0.1, y1 + s * 0.02, z1), "chapa_roja", Vector3(0, s, 0),
			[Vector2(0, -z0), Vector2(ln, -z0), Vector2(ln, -z1), Vector2(0, -z1)])
	for x: float in [-0.12, ln + 0.12]:
		bar(Vector3(x, y0, z0), Vector3(x, y1, z1), 0.1, 0.24, 0xe6e3da)
	box(-0.1, y0 - 0.14, z0 - 0.02, ln + 0.2, 0.11, 0.11, 0x8d9092)
	_chapa(4.8, 0.0, 4.0, 2.75, 0x8b979d, 0x6d777c)
	var hull := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for x: float in [0.0, ln]:
		for q: Vector3 in [Vector3(x, under, 0), Vector3(x, under, -deep), Vector3(x, eave + 0.05, 0), Vector3(x, ridge + 0.05, -deep)]:
			pts.append(_xf * q)
	hull.points = pts
	var shape := CollisionShape3D.new()
	shape.shape = hull
	_solids().add_child(shape)
	face(seg(ESQ_T[0], ESQ_D[1]), seg(ESQ_T[0], ESQ_D[0]))
	_xf.origin.y = hi
	for x: float in [1.7, 4.9]:                              # its two high windows on the street
		box(x - 0.06, 1.94, 0.0, 1.32, 0.77, 0.03, 0xb9b2a4)
		box(x, 2.0, 0.03, 1.2, 0.65, 0.012, 0x2f3a40)
		box(x + 0.58, 2.0, 0.042, 0.04, 0.65, 0.012, 0xb9bcba)
	home()

# ---------------- the plot ----------------
func _suelo_solar() -> void:
	pass

func _obra_solar() -> void:
	var a := seg(SOLAR_T[0], FRENTE_SG + 0.05)
	var b := seg(SOLAR_T[1], FRENTE_SG + 0.05)
	_alambrada(a, b, 0.05, 1.9, false, 2.9)
	_tope(a, b, 1.9)
	for t: float in [31.0, 43.0]:                            # the pillars for the meters
		var p := seg(t, FRENTE_SG + 0.16)
		face(p, seg(t + 0.6, FRENTE_SG + 0.16))
		_xf.origin.y = _h(p)
		box(0.0, -0.3, -0.34, 0.6, 1.8, 0.36, 0xcfcbc0)
		box(-0.03, 1.5, -0.37, 0.66, 0.06, 0.42, 0xb9b5aa)
		box(0.1, 0.55, 0.02, 0.4, 0.6, 0.015, 0x8f9496)
		solid(_xf * Vector3(0.3, 0.7, -0.16), Vector3(0.6, 1.8, 0.36), _xf.basis.get_euler().y)
		home()
	_hiladas(seg(53.8, 23.6), seg(37.0, 21.3), -0.4, 0.6)    # what is left of the wall at the back
	_macizo(seg(53.8, 23.6), seg(37.0, 21.3), 0.6, 0.2)
	_prado([seg(25.2, 5.7), seg(53.2, 5.7), seg(53.2, 23.0), seg(37.0, 20.7), seg(25.2, 20.4)], 330, 9431, 0.2, 0.6, 0.12)

# ---------------- where the street ends ----------------
func _suelo_campo() -> void:
	_plancha([cam(116.62, -3.7), cam(116.62, 3.7), cam(120.3, 3.7), cam(120.3, -3.7)], "hormigon_sg", 0.034, "segadores_fin")
	_plancha(_tira_sg(eje_camino(), 1.55), "senda_sg", 0.008, "segadores_camino")
	_plancha(TIERRA_A, "labor_sg", 0.03, "segadores_labor")

func _obra_campo() -> void:
	_pole(cam(POSTE_SG[0], POSTE_SG[1]))
	_monton_s(MONTON_SG, 3.2, 1.25, "piedra_sg")
	_monton_s(MONTON_SG + Vector2(-3.6, 2.2), 1.7, 0.7, "piedra_sg")
	home()
	for q: Array in [[12.4, 27.6, 1.5], [15.6, 28.8, 1.2], [21.0, 28.2, 1.0], [27.4, 30.0, 1.3], [44.0, 33.0, 1.1], [57.0, 36.0, 1.4]]:
		_arbusto(seg(q[0], q[1]), q[2], "seto_sg")
	_prado([seg(11.0, 25.4), seg(19.0, 26.2), seg(36.0, 28.8), seg(58.0, 33.2), seg(58.0, 40.0), seg(36.0, 36.5), seg(12.0, 33.0)], 420, 9441, 0.3, 0.95, 0.85)
	_prado([cam(123.0, -9.0), cam(123.0, 3.6), cam(126.6, 3.6), cam(126.6, -9.0)], 110, 9442, 0.25, 0.7, 0.55)

# ---------------- the neighbours' cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return SITIOS_SG.has(parte)

func makes() -> Array:
	return ["z15", "panda", "julietta", "cuatrolatas"]

func bays() -> int:
	return SITIOS_SG[parte].size()

func wanted(_hour: float) -> int:
	return 1

func bay(i: int, _kind: String) -> Array:
	var q: Array = SITIOS_SG[parte][i]
	var u := CAM_U * float(q[2])
	return [cam(q[0], q[1]), atan2(u.x, u.y)]

## the tall lamp with its arm bent out over the road (as santa_margarita.gd's)
func _lamp(p: Vector2) -> void:
	var to := Vector2.ZERO
	var near := INF
	for q: Array in lane:
		var c := Geometry2D.get_closest_point_to_segment(p, q[0], q[1])
		if c.distance_to(p) < near:
			near = c.distance_to(p)
			to = c - p
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 95
	mast.position = MapData.at(p, 0.02)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 7.2
	shape.radius = 0.09
	shaft.shape = shape
	shaft.position.y = 3.6
	mast.add_child(shaft)
	home()
	cbox(Vector3(0, 0.02, 0), Vector3(0.36, 0.05, 0.36), 0x84888a)
	drum(Vector3.ZERO, 0.11, 0.055, 7.0, 0x9fa3a5, 8)
	var from := Vector3(0, 6.95, 0)
	for i in range(1, 6):                                  # the bend
		var a := i / 5.0 * PI / 2.0 * 0.86
		var q := Vector3(0, 6.95 + sin(a) * 1.0, (1.0 - cos(a)) * 1.7)
		bar(from, q, 0.07, 0.07, 0x9fa3a5)
		from = q
	bar(from, from + Vector3(0, 0.07, 0.55), 0.06, 0.06, 0x9fa3a5)
	var head := from + Vector3(0, 0.07, 0.8)
	cbox(head, Vector3(0.27, 0.12, 0.66), 0x7c8184)
	var pane := Parts.part("box", 0xfff2ca, head + Vector3.DOWN * 0.075, Vector3(0.2, 0.035, 0.5))
	mast.add_child(pane)
	_commit_merged(mast)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.26})
	masts.append(mast)
	feet.append(p)
