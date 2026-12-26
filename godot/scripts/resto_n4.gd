extends "res://scripts/explanadas_n4.gd"
## The rest of the old Madrid–Cádiz road, and a corner of the west: seventh place of the tour with Street View (the user,
## 24 Dec 2026: «Visto bueno y a por las siguientes»). From Street View (November 2024; the corner, 2013-2019), the IGN's
## aerial photo and Catastro's picture of the machinery dealer. Where the game had fields up to the fronts:
##   taller      the forecourt of the car showroom and its workshop, with its kerbed beds, plane trees and cars
##   valla       across the road, the bed of trees, the walk and the wire fence of the open plot
##   venta       the restaurant's yard: its asphalt, its garden with the hedge, the white wall that shuts it
##   maquinaria  the farm machinery dealer's: the brick house, the nave with its sign, the fence, the yard of tractors,
##               and the tall pale nave on the corner of the track (none of them was in the map)
##   isleta      the kerbed strip with the three cypresses before the café-bar
##   reparto     the delivery vans' forecourt, the beige front with its blue gates and the glass offices
##   naves       the forecourt of the white naves, the grey wall with its rusty gate and the shed behind it
##   esquina     the Calle de los Cipreses' corner: the white yard's gate, the dirt track, the brick wall, the bins
## The houses are casas_calles.gd's (ate_*, atr_*, atq_*, tri_*, cip_t60): what goes on them here stands in front.

const TRAMOS := ["taller", "valla", "venta", "maquinaria", "isleta", "reparto", "naves", "esquina", "luces_norte", "luces_sur", "luces_cipreses", "luces_alto", "luces_tinaja"]
## the middle of the road, from the north down (the map's own bends)
const VIA := [Vector2(292.7, -1824.1), Vector2(286.3, -1782.4), Vector2(280.6, -1741.1), Vector2(278.3, -1721.3), Vector2(276.4, -1701.7), Vector2(275.1, -1681.4), Vector2(274.3, -1661.4), Vector2(273.7, -1641.0), Vector2(273.3, -1620.7), Vector2(274.4, -1581.3), Vector2(275.2, -1567.3),
	Vector2(276.8, -1543.6), Vector2(277.8, -1531.7), Vector2(279.4, -1514.5), Vector2(281.7, -1496.0), Vector2(284.2, -1477.6), Vector2(285.5, -1467.8), Vector2(287.2, -1457.8), Vector2(291.6, -1434.0), Vector2(295.9, -1413.0), Vector2(301.6, -1386.9), Vector2(308.3, -1360.1), Vector2(320.1, -1319.1), Vector2(326.0, -1300.7), Vector2(330.4, -1288.7), Vector2(339.0, -1265.7), Vector2(346.1, -1249.0),
	Vector2(361.2, -1214.3), Vector2(390.6, -1147.1), Vector2(402.9, -1118.9), Vector2(438.8, -1036.9), Vector2(460.4, -987.7), Vector2(466.3, -974.4), Vector2(476.0, -951.8), Vector2(510.4, -873.0), Vector2(560.0, -759.0),
	Vector2(887.6, 15.4), Vector2(893.4, 46.0), Vector2(896.0, 64.4), Vector2(897.9, 80.4), Vector2(899.5, 93.2), Vector2(901.1, 108.5), Vector2(902.0, 124.3), Vector2(902.6, 142.5), Vector2(902.4, 170.3), Vector2(902.0, 183.2), Vector2(900.0, 200.0)]
const FENCE := [Vector2(408.7, -1150.6), Vector2(432.0, -1094.0), Vector2(470.6, -1110.6)]      # the dealer's: along the road, then along the field
const HOUSE := [Vector2(415.2, -1148.5), Vector2(424.35, -1131.2), Vector2(432.0, -1135.2), Vector2(422.85, -1152.5)]
const NAVE_R := [Vector2(424.55, -1131.0), Vector2(430.8, -1117.36), Vector2(457.3, -1128.65), Vector2(451.2, -1142.6)]
const ALTA := [Vector2(404.6, -1158.6), Vector2(408.3, -1151.2), Vector2(438.6, -1165.7), Vector2(422.1, -1188.3)]
const RUST_WALL := [Vector2(503.8, -931.05), Vector2(514.9, -913.8)]      # between the white naves and the plumber's
const SHED_E := [Vector2(520.2, -935.4), Vector2(532.0, -940.9), Vector2(541.0, -922.3), Vector2(527.5, -916.9)]
const BEIGE := [Vector2(467.51, -907.09), Vector2(458.18, -928.96)]       # (tri_e147's side to the road)
const GAP := [Vector2(472.05, -889.98), Vector2(467.51, -907.09)]
const OFFICES := [Vector2(481.39, -868.15), Vector2(472.05, -889.98)]     # (tri_e145's)
## [along (the z of the road's middle), out, size]: the plane trees (the ones at -1158.3, -1055.2 and -850.7 are the
## avenue's own, put back: the boxes of these plots took them away)
const ARBOLES := {
	"taller": [[45.5, 6.7, 1.0], [59.7, 6.8, 1.2], [76.5, 6.9, 1.2], [88.0, 6.9, 1.4], [92.5, 6.8, 1.25], [131.6, 6.9, 1.05], [161.4, 6.8, 1.15], [173.9, 6.8, 1.2]],
	"valla": [[50.0, -6.4, 0.9], [64.0, -6.4, 0.95], [76.6, -6.4, 1.1], [89.3, -6.4, 1.2], [106.0, -6.4, 1.55], [126.7, -6.4, 0.95], [133.5, -6.4, 0.9]],
	"venta": [[159.5, -6.4, 1.1], [181.0, -6.4, 0.75]],
	"maquinaria": [[-1158.3, -6.9, 1.05], [-1055.2, -6.9, 1.1], [-1137.4, -6.7, 1.05], [-1122.0, -6.8, 1.1], [-1101.5, -6.7, 0.9], [-1092.0, -6.7, 1.15], [-1084.5, -6.7, 1.2], [-1070.0, -6.8, 1.2]],
	"isleta": [], "esquina": [],
	"reparto": [[-934.7, 6.8, 1.15], [-922.6, 6.8, 1.1], [-914.8, 6.9, 1.45], [-886.0, 6.9, 1.5], [-875.2, 6.8, 1.1], [-863.6, 6.9, 1.3], [-850.7, 6.7, 1.1]],
	"naves": [[-964.5, -7.0, 1.2], [-953.3, -7.0, 1.1], [-940.8, -7.0, 1.0], [-931.0, -7.0, 0.8], [-907.0, -7.0, 0.95], [-897.0, -7.0, 0.85]]}
## The street lamps, each where Street View has it (24 Dec 2026: taken from two photos or more, by where they cross). In
## places of their own that clear nothing round them (matojos.gd): in the others the box round them would grow with
## them and fell the avenue. [along, out]; the Cipreses' ones are points, on the west side of the street down to the
## Labradores (photos of 2013). "luces_alto" and "luces_tinaja" (25 Dec 2026) carry the row on to the end of the road, on
## this side and on the other of the roundabout with the jar.
const FAROLAS := {
	"luces_norte": [[-1209.7, 6.6], [-1181.7, -7.2], [-1153.0, 6.6], [-1123.4, -7.4], [-1096.8, 6.4], [-1068.5, -7.2], [-1051.3, 6.4], [-1011.9, -7.2], [-983.4, 6.6],
		[-958.1, -7.4], [-927.6, 6.4], [-899.2, -7.2], [-868.8, 6.4]],
	"luces_alto": [[-1500.0, 6.6], [-1472.0, -7.2], [-1447.0, 6.6], [-1406.0, -7.2], [-1383.0, 6.6], [-1350.0, -7.2], [-1320.0, 6.6], [-1295.0, -7.2], [-1266.0, 6.6], [-1243.0, -7.2]],
	"luces_tinaja": [[-1810.0, -7.2], [-1778.0, 6.6], [-1752.0, -7.2], [-1725.0, 6.6], [-1694.0, -7.2], [-1669.0, 6.6], [-1641.0, -7.2], [-1613.0, 6.6]],
	"luces_sur": [[48.1, 7.2], [78.1, -7.2], [104.0, 6.5], [138.3, -7.0], [169.3, 6.2]],
	"luces_cipreses": [Vector2(-834.6, -527.4), Vector2(-838.9, -521.9), Vector2(-858.6, -496.2)]}
const CIPRESES := [Vector2(-827.1, -530.0), Vector2(-860.1, -487.0), 3.75]
## where the cars stand: [their nose, which way they back out]
const PLAZAS := {
	"taller": [[Vector2(884.7, 130.9), Vector2(1, 0)], [Vector2(884.7, 127.4), Vector2(1, 0)], [Vector2(884.5, 117.0), Vector2(1, 0)], [Vector2(884.4, 113.8), Vector2(1, 0)], [Vector2(884.2, 107.6), Vector2(1, 0)], [Vector2(884.0, 104.4), Vector2(1, 0)], [Vector2(890.2, 119.3), Vector2(0, 1)], [Vector2(890.2, 112.6), Vector2(0, 1)]],
	"venta": [[Vector2(916.4, 160.2), Vector2(-0.96, 0.28)], [Vector2(916.5, 156.6), Vector2(-0.96, 0.28)], [Vector2(946.6, 179.0), Vector2(-1, 0)]],
	"maquinaria": [[Vector2(413.2, -1140.3), Vector2(-0.92, 0.4)], [Vector2(416.4, -1132.6), Vector2(-0.92, 0.4)], [Vector2(424.6, -1112.4), Vector2(-0.92, 0.4)], [Vector2(428.4, -1103.4), Vector2(-0.92, 0.4)]],
	"reparto": [[Vector2(481.6, -871.8), Vector2(0.92, -0.39)], [Vector2(480.3, -875.0), Vector2(0.92, -0.39)], [Vector2(478.9, -878.2), Vector2(0.92, -0.39)], [Vector2(477.5, -881.4), Vector2(0.92, -0.39)], [Vector2(476.1, -884.6), Vector2(0.92, -0.39)], [Vector2(488.0, -881.6), Vector2(0.92, -0.39)], [Vector2(486.6, -884.8), Vector2(0.92, -0.39)], [Vector2(461.0, -925.2), Vector2(0.92, -0.39)]],
	"naves": [[Vector2(502.4, -936.4), Vector2(-0.92, 0.39)], [Vector2(496.2, -950.6), Vector2(-0.92, 0.39)], [Vector2(490.4, -964.4), Vector2(-0.92, 0.39)], [Vector2(518.6, -903.2), Vector2(-0.92, 0.39)], [Vector2(517.2, -906.6), Vector2(-0.92, 0.39)]]}
const CUANTOS := {"taller": [6, 3], "venta": [2, 1], "maquinaria": [3, 1], "reparto": [6, 7], "naves": [4, 2]}      # [by day, at night]
const CIPRES := Vector2(892.9, 101.7)              # the map's own cypress, on the workshop's forecourt
const CERCA := 260.0                             # (from further off nobody can see them: they are not kept)

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in TRAMOS:
		var place = load("res://scripts/resto_n4.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

## where the road's middle has that z, and `d` metres out from it (+ west, - east)
static func rz(z: float, d := 0.0) -> Vector2:
	var c := _mid(z)
	var u := (_mid(z + 3.0) - _mid(z - 3.0)).normalized()
	return c + Vector2(-u.y, u.x) * d

static func _mid(z: float) -> Vector2:
	for i in range(1, VIA.size()):
		var a: Vector2 = VIA[i - 1]
		var b: Vector2 = VIA[i]
		if z <= b.y or i == VIA.size() - 1:
			return a + (b - a) * ((z - a.y) / (b.y - a.y))
	return Vector2.ZERO

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "RestoN4_" + which
	what = "the rest of the old Madrid–Cádiz road, " + which
	if parte == "esquina" or parte.begins_with("luces"):
		set_meta("weeds_by_ring", true)          # (matojos.gd: the plot inside the brick wall keeps its dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["asfalto_viejo"] = W._tmat(0xa39e96, "asphalt", 3.8)
	_mats["losa_verde"] = W._tmat(0xb4b9a6, "asphalt", 3.1)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	_mats["blanco_tapia"] = _mats["blanco"]      # (its walls carry no UVs, the others' do)
	_mats["beis"] = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.74)), 0.05)
	_mats["gris"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["fibro"] = _sheets(Color.WHITE)
	var red: String = Tex.pick("brick_red")
	_mats["ladrillo"] = Tex.mat(red, Color.WHITE)
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.68) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	var net := StandardMaterial3D.new()
	net.albedo_color = Color(0.72, 0.73, 0.7, 0.3)
	net.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["malla"] = net
	for i in range(1, VIA.size()):
		if (VIA[i] as Vector2).distance_to(VIA[i - 1]) < 400.0:      # (the town's whole length lies between two of them)
			lane.append([VIA[i - 1], VIA[i], 5.5])
	if parte == "luces_cipreses":
		lane = [CIPRESES]
	if has_method("_suelo_" + parte):
		call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	if has_method("_obra_" + parte):
		call("_obra_" + parte)
	home()
	_commit()
	for l in FAROLAS.get(parte, []):
		_lamp(l if l is Vector2 else rz(l[0], l[1]))
		home()
		_commit()
	for q: Array in ARBOLES.get(parte, []):
		var p := rz(q[0], q[1])
		trees_put.append([p.x, p.y, 0, q[2], float(q[0])])
	var first: int = W.tree_info.size()
	W.add_trees(trees_put)
	for i in range(first, W.tree_info.size()):
		W.tree_info[i]["outdoor_verge"] = true      # (matojos.gd takes away those near a set built off the town: the café-bar's)

# ---------------- the pieces they share ----------------
## The ground of a forecourt between z0 and z1 of the road: up from its edge in the first metre, then flat to `far`, the
## points beyond, from the z1 end back to the z0 one (explanadas_n4.gd found out why the slope runs on under the flat)
func _apron(z0: float, z1: float, side: float, far: Array, key := "asfalto_viejo") -> void:
	home()
	var n := maxi(1, roundi((z1 - z0) / 4.0))
	var line: Array = []
	var edge: Array = []
	for i in n + 1:
		line.append(rz(lerpf(z0, z1, float(i) / n), 5.9 * side))
		edge.append(rz(lerpf(z0, z1, float(i) / n), 5.58 * side))
	for i in n:
		var s0 := lerpf(z0, z1, float(i) / n)
		var s1 := lerpf(z0, z1, float(i + 1) / n)
		for r: Array in [[5.58, 0.015, 5.8, TOP - 0.012], [5.8, TOP - 0.012, 6.7, TOP - 0.012]]:
			var a := MapData.at(rz(s0, float(r[0]) * side), r[1])
			var b := MapData.at(rz(s1, float(r[0]) * side), r[1])
			var c := MapData.at(rz(s1, float(r[2]) * side), r[3])
			var d := MapData.at(rz(s0, float(r[2]) * side), r[3])
			tri(a, b, c, key, Vector3.UP)
			tri(a, c, d, key, Vector3.UP)
	_lay(line + far, key, TOP)
	_no_furniture(ccw(edge + far))

## the free edge of an apron, down to the field
func _lip(line: Array, out: Vector2) -> void:
	home()
	for i in range(1, line.size()):
		var a: Vector2 = line[i - 1]
		var b: Vector2 = line[i]
		var n := maxi(1, roundi(a.distance_to(b) / 2.5))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			tri(MapData.at(p, TOP), MapData.at(q, TOP), MapData.at(q + out * 1.1, -0.24), "arcen", Vector3.UP)
			tri(MapData.at(p, TOP), MapData.at(q + out * 1.1, -0.24), MapData.at(p + out * 1.1, -0.24), "arcen", Vector3.UP)

## a kerbed bed along the road, z0 to z1, from d0 to d1 metres out, its top of `key`
func _strip(z0: float, z1: float, d0: float, d1: float, side: float, key: String, lift: float) -> void:
	home()
	pieces += 1
	var n := maxi(1, roundi((z1 - z0) / 3.0))
	for i in n:
		var a := lerpf(z0, z1, float(i) / n)
		var b := lerpf(z0, z1, float(i + 1) / n)
		for d: float in [d0, d1]:
			bar(MapData.at(rz(a, d * side), lift - 0.01), MapData.at(rz(b, d * side), lift - 0.01), 0.15, 0.22, 0xb9b3a7)
		var c := [rz(a, (d0 + 0.06) * side), rz(b, (d0 + 0.06) * side), rz(b, (d1 - 0.06) * side), rz(a, (d1 - 0.06) * side)]
		var y := lift + 0.075
		tri(MapData.at(c[0], y), MapData.at(c[1], y), MapData.at(c[2], y), key, Vector3.UP)
		tri(MapData.at(c[0], y), MapData.at(c[2], y), MapData.at(c[3], y), key, Vector3.UP)
	for z: float in [z0, z1]:
		bar(MapData.at(rz(z, (d0 - 0.07) * side), lift - 0.01), MapData.at(rz(z, (d1 + 0.07) * side), lift - 0.01), 0.15, 0.21, 0xb4aea2)

func _weeds_along(z0: float, z1: float, d0: float, d1: float, side: float, step: float) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + int(absf(z0))
	var z := z0 + 0.4
	while z < z1 - 0.3:
		_tuft(rz(z, rng.randf_range(d0, d1) * side), rng.randf_range(0.12, 0.42), rng)
		z += step * rng.randf_range(0.5, 1.6)

## a solid wall of that key from a to b with its coping, as high over its highest ground as told; a is its left end
func _muro(a: Vector2, b: Vector2, tall: float, key, cap := 0xc9c5bb) -> Vector2:
	var ln := face(a, b)
	var y := _span(a, b)
	var top := y.y + tall
	box(0.0, y.x - 0.4, -0.24, ln, top - y.x + 0.4, 0.24, key)
	box(-0.02, top, -0.28, ln + 0.04, 0.07, 0.32, cap)
	solid(_xf * Vector3(ln / 2.0, (y.x + top) / 2.0, -0.12), Vector3(ln, top - y.x + 1.0, 0.26), _xf.basis.get_euler().y)
	runs.append([a, b])
	return y

## a shutter of ribbed sheet on the wall being dressed
func _chapa(x: float, y: float, w: float, h: float, hex: int, frame: int, z := 0.03) -> void:
	box(x - 0.09, y - 0.015, z, w + 0.18, h + 0.105, 0.03, frame)
	box(x, y, z + 0.012, w, h, 0.045, hex)
	for k in roundi(w / 0.3):
		box(x + 0.13 + k * 0.3, y + 0.04, z + 0.05, 0.05, h - 0.1, 0.022, hex - 0x060606)

func _cartel(s: String, x: float, y: float, w: float, h: float, back: int, ink: int, z := 0.05) -> void:
	box(x, y, z, w, h, 0.07, back)
	_sign(s, Vector3(x + w / 2.0, y + h / 2.0, z + 0.084), 64, ink, minf(h * 0.62 / 64.0, w * 1.45 / 64.0 / s.length()))

func _bin(p: Vector2, to: Vector2, kind: int) -> void:
	W.extra_props.append(["container", p, atan2((to - p).x, (to - p).y), kind])

# ---------------- the showroom and its workshop ----------------
func _suelo_taller() -> void:
	_apron(48.0, 178.0, 1.0, [Vector2(883.1, 177.3), Vector2(883.1, 167.6), Vector2(883.5, 159.8), Vector2(884.05, 152.6), Vector2(883.85, 142.7), Vector2(883.65, 133.89), Vector2(883.17, 110.18), Vector2(882.96, 99.77), Vector2(881.24, 85.02), Vector2(879.68, 71.67), Vector2(877.58, 53.75), Vector2(876.9, 49.0)])
	_lip([Vector2(876.9, 49.0), rz(48.0, 5.9)], Vector2(-0.1, -1.0))
	_lay([Vector2(886.6, 143.2), Vector2(894.6, 143.0), Vector2(894.6, 152.4), Vector2(886.8, 152.7)], "cemento_viejo", TOP + 0.012)

func _obra_taller() -> void:
	_strip(48.6, 65.0, 5.75, 8.1, 1.0, "arcen", TOP)
	_strip(70.5, 99.5, 5.75, 8.3, 1.0, "losa_verde", TOP)
	_strip(127.4, 135.4, 5.75, 8.3, 1.0, "losa_verde", TOP)
	_strip(156.0, 177.0, 5.75, 8.2, 1.0, "cemento_viejo", TOP)
	_weeds_along(48.6, 65.0, 6.0, 7.8, 1.0, 0.7)
	_weeds_along(71.0, 99.0, 5.95, 6.3, 1.0, 1.6)
	_alcorque(CIPRES)
	_bin(rz(125.6, 7.0), rz(125.6, 0.0), 0)
	_bin(rz(180.4, 7.2), rz(180.4, 0.0), 0)

# ---------------- the open plot across the road ----------------
func _suelo_valla() -> void:
	home()

func _obra_valla() -> void:
	_strip(46.5, 135.5, 5.72, 7.05, -1.0, "arcen", 0.03)
	_strip(46.5, 135.5, 7.2, 9.0, -1.0, "losa_verde", 0.02)
	_weeds_along(46.8, 135.0, 5.95, 6.85, -1.0, 0.95)
	# concrete posts and four wires
	home()
	var prev := Vector2.ZERO
	var n := 29
	for i in n + 1:
		var p := rz(lerpf(46.5, 135.2, float(i) / n), -9.75)
		var y := _h(p)
		box(p.x - 0.06, y - 0.3, p.y - 0.06, 0.12, 1.95, 0.12, 0xc4beb1)
		if i > 0:
			for h: float in [0.35, 0.75, 1.15, 1.52]:
				bar(MapData.at(prev, h), MapData.at(p, h), 0.018, 0.018, 0x8c8a84)
			var d := p - prev
			solid(MapData.at((p + prev) / 2.0, 0.8), Vector3(d.length() + 0.05, 1.8, 0.14), -atan2(d.y, d.x))
		prev = p
	runs.append([rz(46.5, -9.75), rz(90.0, -9.75)])
	_weeds_along(46.8, 135.0, 9.35, 10.1, -1.0, 0.6)

# ---------------- the restaurant's yard ----------------
func _suelo_venta() -> void:
	_apron(137.5, 183.0, -1.0, [Vector2(917.6, 183.7), Vector2(947.9, 183.7), Vector2(947.87, 176.45), Vector2(938.05, 176.1), Vector2(938.17, 172.65), Vector2(932.04, 172.3), Vector2(932.4, 162.05), Vector2(917.53, 161.56), Vector2(917.73, 155.95), Vector2(933.9, 156.5), Vector2(933.9, 149.3), Vector2(933.0, 138.6), Vector2(916.0, 137.4)])
	_lip([rz(137.5, -5.9), Vector2(916.0, 137.4), Vector2(933.0, 138.6)], Vector2(0.05, -1.0))

func _obra_venta() -> void:
	_strip(139.0, 165.5, 5.72, 7.05, -1.0, "arcen", TOP)
	_strip(139.0, 165.5, 7.2, 8.9, -1.0, "losa_verde", TOP)
	_weeds_along(139.4, 165.0, 5.95, 6.85, -1.0, 1.0)
	_strip(179.5, 182.6, 5.75, 8.0, -1.0, "cemento_viejo", TOP)
	_bin(rz(168.0, -6.7), rz(168.0, 0.0), 0)
	# the white wall that shuts the yard to the south, and the grey gate at its end
	_muro(Vector2(948.0, 183.95), Vector2(917.5, 183.95), 1.75, "blanco")
	home()
	var ln := face(Vector2(947.95, 176.5), Vector2(947.95, 183.7))
	var y := _span(Vector2(947.9, 176.5), Vector2(947.9, 183.7)).x
	box(0.13, y + 0.03, -0.03, ln - 0.16, 2.04, 0.06, 0x7e858a)         # (seen from both sides, so not the kit's gate)
	for yy: float in [0.0, 1.02, 2.03]:
		box(0.1, y + yy, -0.045, ln - 0.1, 0.07, 0.09, 0x8a9196)
	for k in 3:
		box(0.092 + k * (ln - 0.154) / 2.0, y - 0.01, -0.055, 0.07, 2.12, 0.11, 0x8a9196)
	solid(_xf * Vector3(ln / 2.0, y + 1.1, 0.0), Vector3(ln, 2.6, 0.14), _xf.basis.get_euler().y)
	home()
	# the garden before the ochre house: its kerb, the hedge, the trees and the lamp with its white globe
	var ring := [Vector2(921.5, 162.0), Vector2(931.6, 162.4), Vector2(931.2, 171.9), Vector2(923.5, 171.5), Vector2(921.2, 168.8)]
	_lay(ring, "arcen", TOP + 0.05)
	for i in range(1, ring.size() + 1):
		bar(MapData.at(ring[i - 1], TOP + 0.03), MapData.at(ring[i % ring.size()], TOP + 0.03), 0.15, 0.24, 0xb9b3a7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 163
	for r: Array in [[ring[0], ring[4]], [ring[4], ring[3]], [ring[3], ring[2]]]:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var mid := (a + b) / 2.0
		var inn := (Vector2(926.4, 167.0) - mid).normalized() * 0.75
		var m := maxi(2, roundi(a.distance_to(b) / 0.95))
		for i in m:
			var p := a.lerp(b, (i + 0.5) / m) + inn
			ball(MapData.at(p, TOP + 0.62), rng.randf_range(0.62, 0.78), [0x4d6b34, 0x5c7a3c, 0x456030][rng.randi() % 3], 1.0, 8, 6)
		var d := b - a
		solid(MapData.at(mid + inn, 0.8), Vector3(d.length(), 1.4, 0.9), -atan2(d.y, d.x))
	var post := MapData.at(Vector2(922.9, 170.9), TOP)
	drum(post, 0.05, 0.04, 2.3, 0x2f3a34, 8)
	ball(post + Vector3.UP * 2.45, 0.19, 0xf4f1e4, 1.0, 10, 7)
	feet.append(Vector2(922.9, 170.9))
	for q: Array in [[925.4, 165.0, 1.05], [929.2, 169.0, 0.95], [927.2, 143.2, 1.3], [919.4, 141.0, 1.25], [929.4, 150.4, 1.1]]:
		trees_put.append([q[0], q[1], 0, q[2], float(q[0])])
	for q: Vector2 in [Vector2(927.2, 143.2), Vector2(919.4, 141.0), Vector2(929.4, 150.4)]:
		_alcorque(q)

## the square of earth at the foot of a tree that stands on the asphalt
func _alcorque(p: Vector2) -> void:
	home()
	var o := MapData.at(p, TOP)
	box(o.x - 0.6, o.y - 0.13, o.z - 0.6, 1.2, 0.155, 1.2, "arcen")
	for k in 2:
		var s := -0.67 if k == 0 else 0.57
		box(o.x - 0.67, o.y - 0.1, o.z + s, 1.34, 0.17, 0.1, 0xb9b3a7)
		box(o.x + s, o.y - 0.1, o.z - 0.565, 0.1, 0.17, 1.13, 0xb4aea2)

# ---------------- the machinery dealer's ----------------
func _suelo_maquinaria() -> void:
	var f: Array = FENCE
	_apron(-1140.0, -1064.0, -1.0, [rz(-1064.0, -9.4), rz(-1092.0, -9.4), f[1], f[0], ALTA[1], Vector2(403.4, -1152.4)], "cemento_viejo")
	_lip([rz(-1064.0, -9.4), rz(-1092.0, -9.4), f[1]], Vector2(0.92, -0.4))
	_lip([rz(-1064.0, -5.9), rz(-1064.0, -9.4)], Vector2(0.4, 0.92))
	# the yard behind the fence
	_lay([f[0], f[1], f[2], Vector2(467.42, -1112.67), Vector2(460.35, -1122.8), Vector2(433.46, -1111.36), Vector2(430.85, -1117.4), NAVE_R[0], HOUSE[1], HOUSE[0]], "asfalto_viejo", TOP + 0.014)
	_no_furniture(ccw([f[0], f[1], f[2], Vector2(460.3, -1122.9), Vector2(433.4, -1111.3), NAVE_R[0], HOUSE[0]]))
	_lip([f[1], f[2]], Vector2(-0.4, 0.92))

func _obra_maquinaria() -> void:
	_strip(-1139.0, -1127.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	_strip(-1124.0, -1108.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	_strip(-1103.5, -1065.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	_weeds_along(-1103.0, -1066.0, 5.95, 6.3, -1.0, 1.5)
	_casa_ladrillo()
	_nave_rotulo()
	_nave_alta()
	# the fence: a low brick wall with bars, two ways in
	var a: Vector2 = FENCE[0]
	var b: Vector2 = FENCE[1]
	for q: Array in [[0.0, 0.33], [0.42, 0.66], [0.755, 1.0]]:
		_verja(a.lerp(b, q[0]), a.lerp(b, q[1]))
	_verja(b, FENCE[2])
	# the tractors for sale, in their rows
	var u := ((FENCE[2] as Vector2) - b).normalized()
	var v := Vector2(u.y, -u.x)                   # (into the yard)
	for i in 7:
		_tractor(b + u * (4.6 + i * 4.3) + v * 4.0, atan2(-v.x, -v.y) + [0.0, 0.08, -0.06, 0.0, 0.1, -0.05, 0.04][i], [0x3f8a3a, 0x2f62a8, 0x3f8a3a, 0xb23327, 0x4d9440, 0x2f62a8, 0xb23327][i])
	for q: Array in [[0.5, 0x3f8a3a], [0.6, 0x4d9440]]:
		_tractor(a.lerp(b, q[0]) + Vector2(0.92, -0.38) * 3.4, -1.18, q[1])

## brown bars on a low wall of brick, from a to b on the map, in runs of four metres that go down with the ground
func _verja(a: Vector2, b: Vector2) -> void:
	home()
	var n := maxi(1, roundi(a.distance_to(b) / 4.0))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var ln := face(p, q)
		var top := y.y + TOP + 0.62
		box(0.0, y.x - 0.35, -0.12, ln, top - y.x + 0.35, 0.24, "ladrillo_tapia")
		box(-0.01, top, -0.15, ln + 0.02, 0.05, 0.3, 0xb7a793)
		for yy: float in [top + 0.16, top + 1.32]:
			box(0.05, yy, -0.02, ln - 0.1, 0.045, 0.04, 0x4a3a30)
		for k in roundi(ln / 0.2):
			box(0.1 + k * 0.2, top + 0.04, -0.012, 0.022, 1.42, 0.022, 0x4f3f34)
		box(-0.07, y.x - 0.3, -0.075, 0.14, top + 1.75 - y.x + 0.3, 0.15, 0x57453a)
		if i == n - 1:
			box(ln - 0.07, y.x - 0.3, -0.07, 0.14, top + 1.75 - y.x + 0.3, 0.14, 0x57453a)
		solid(_xf * Vector3(ln / 2.0, y.x + 1.2, 0.0), Vector3(ln, 3.0, 0.24), _xf.basis.get_euler().y)
		home()
	runs.append([a, b])

## the ring as a block with a flat lid, solid from side to side of its frame a-b (a: the left end of its front)
func _bloque(ring: Array, tall: float, key, lid = "fibro") -> float:
	home()
	var lo := INF
	var hi := -INF
	for p: Vector2 in ring:
		lo = minf(lo, _h(p))
		hi = maxf(hi, _h(p))
	var top := hi + tall
	_walls_under(ring, key, func(_q: Vector2) -> float: return top, lid)
	var hull := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for p: Vector2 in ring:
		pts.append(Vector3(p.x, lo - 1.0, p.y))
		pts.append(Vector3(p.x, top, p.y))
	hull.points = pts
	var shape := CollisionShape3D.new()
	shape.shape = hull
	_solids().add_child(shape)
	return top

func _casa_ladrillo() -> void:
	var top := _bloque(HOUSE, 6.7, "ladrillo")
	var ln := face(HOUSE[0], HOUSE[1])
	var y := _span(HOUSE[0], HOUSE[1]).y + TOP
	box(0.0, y - 0.6, 0.0, ln, 3.75, 0.05, "beis")
	box(-0.05, y + 3.15, -0.02, ln + 0.1, 0.16, 0.52, 0xd8d2c4)
	# below, the shop's wide openings behind their grilles, and the grey board
	for q: Array in [[0.7, 3.6], [5.0, 3.3], [11.6, 3.5], [15.9, 2.6]]:
		box(q[0], y + 0.25, 0.04, q[1], 2.05, 0.03, 0x2a3037)
		box(float(q[0]) - 0.06, y + 0.17, 0.045, float(q[1]) + 0.12, 0.08, 0.08, 0xb9b3a7)
		for k in roundi(float(q[1]) / 0.85) + 1:
			box(float(q[0]) + k * float(q[1]) / roundi(float(q[1]) / 0.85) - 0.03, y + 0.262, 0.055, 0.06, 2.026, 0.045, 0x8d9296)
	box(8.9, y - 0.3, 0.04, 1.9, 2.6, 0.03, 0x3a4249)
	box(9.82, y - 0.32, 0.055, 0.06, 2.605, 0.045, 0x9aa0a4)
	_cartel("TALLER Y RECAMBIOS", 5.2, y + 2.42, 7.0, 0.62, 0x5d656c, 0xf2f2ee)
	# above, white blinds, two balconies with their rail, an air conditioner
	for q: Array in [[1.1, 1.3, false], [4.2, 1.4, true], [8.0, 1.3, false], [11.4, 1.4, true], [14.9, 1.3, false], [17.4, 1.2, false]]:
		var tall_door: bool = q[2]
		var yy := y + (3.42 if tall_door else 4.2)
		var h := 2.2 if tall_door else 1.4
		box(float(q[0]) - 0.07, yy - 0.05, 0.0, float(q[1]) + 0.14, h + 0.12, 0.04, 0xd9cdb8)
		box(q[0], yy, 0.02, q[1], h, 0.045, 0xf0efe9)
		for k in 8:
			box(float(q[0]) + 0.012, yy + 0.1 + k * h / 8.0, 0.06, float(q[1]) - 0.024, 0.02, 0.012, 0xd2d1ca)
		if tall_door:
			box(float(q[0]) - 0.9, y + 3.2, 0.0, 3.2, 0.14, 0.95, 0xcfc8ba)
			for yb: float in [3.45, 4.25]:
				box(float(q[0]) - 0.9, y + yb, 0.88, 3.2, 0.05, 0.05, 0xe8e6df)
			for k in 17:
				box(float(q[0]) - 0.89 + k * 0.198, y + 3.34, 0.89, 0.025, 0.95, 0.025, 0xe8e6df)
	box(6.6, y + 5.5, 0.02, 0.85, 0.6, 0.34, 0xe8e8e2)
	box(6.7, y + 5.58, 0.355, 0.44, 0.44, 0.02, 0x55585a)
	roof([Vector3(-0.3, top + 0.14, -0.6), Vector3(ln + 0.3, top + 0.14, -0.6), Vector3(ln + 0.3, top - 0.1, 0.62), Vector3(-0.3, top - 0.1, 0.62)])
	box(-0.3, top - 0.24, 0.0, ln + 0.6, 0.13, 0.6, 0xd9cdb8)
	home()

func _nave_rotulo() -> void:
	var top := _bloque(NAVE_R, 5.1, "beis")
	var ln := face(NAVE_R[0], NAVE_R[1])
	var y := _span(NAVE_R[0], NAVE_R[1]).y + TOP
	# the sheet front with its board: a blue band and the trade on it, no name
	box(-0.1, y + 3.1, 0.01, ln + 0.2, top - y - 2.75, 0.09, 0xdadcda)
	for k in int(ln / 0.42):
		box(0.1 + k * 0.42, y + 3.12, 0.1, 0.05, top - y - 2.8, 0.016, 0xc6c9c8)
	box(0.55, y + 3.45, 0.085, ln - 1.1, 0.62, 0.06, 0x5f93bd)
	_sign("TRACTORES Y APEROS", Vector3(ln / 2.0, y + 3.76, 0.16), 64, 0xf4f4f0, 0.0062)
	_sign("MAQUINARIA AGRÍCOLA", Vector3(ln / 2.0, y + 4.62, 0.13), 64, 0x33373c, 0.0108)
	# its door, open on the dark, with the two leaves folded back
	box(6.412, y - 0.4, 0.006, 4.576, 3.45, 0.02, 0x23272b)
	for x: float in [6.4, 9.95]:
		box(x, y - 0.42, 0.015, 1.05, 3.42, 0.055, 0x59616a)
		box(x + 0.5, y - 0.38, 0.06, 0.04, 3.36, 0.02, 0x474e56)
	box(1.2, y + 0.9, 0.0, 0.7, 0.95, 0.03, 0xb9bec2)
	box(12.0, y + 1.0, 0.0, 2.3, 1.0, 0.05, 0xf1f1ec)
	home()

func _nave_alta() -> void:
	var top := _bloque(ALTA, 7.4, "blanco")
	var ln := face(ALTA[0], ALTA[1])
	var y := _span(ALTA[0], ALTA[1])
	box(0.0, y.x - 0.4, 0.004, ln, top - y.x + 0.55, 0.05, 0xa8a89f)
	for h: float in [4.4, 5.9]:
		box(0.012, y.y + h, 0.05, ln - 0.024, 0.03, 0.012, 0x8f8f87)
	box(1.2, y.y - 0.35, 0.05, ln - 2.4, 4.5, 0.04, 0xdfe0dc)
	for k in 11:
		box(1.22, y.y + 0.1 + k * 0.37, 0.088, ln - 2.44, 0.03, 0.012, 0xc9cac5)
	box(-0.1, top, -0.1, ln + 0.2, 0.12, 0.2, 0x8f8f87)
	# the joints of its long side, seen from the road
	ln = face(ALTA[1], ALTA[2])
	y = _span(ALTA[1], ALTA[2])
	for h: float in [2.45, 4.9]:
		box(0.1, y.y + h, 0.004, ln - 0.2, 0.03, 0.012, 0xb5b3aa)
	for k in range(1, 6):
		box(k * ln / 6.0, y.x - 0.2, 0.004, 0.03, top - y.x + 0.1, 0.009, 0xb5b3aa)
	home()

## a tractor for show: nothing of any maker on it, and nobody can drive it
func _tractor(p: Vector2, turn: float, hex: int) -> void:
	var y := MapData.height(p) + TOP
	var base := Transform3D(Basis(Vector3.UP, turn - PI / 2.0), Vector3(p.x, y, p.y))        # (x forward)
	_xf = base
	box(-0.75, 0.75, -0.32, 2.6, 0.4, 0.64, 0x35383b)
	box(0.35, 1.1, -0.36, 1.65, 0.72, 0.72, hex)
	box(0.33, 1.8, -0.3, 1.5, 0.07, 0.6, hex - 0x080808)
	box(2.0, 1.16, -0.3, 0.05, 0.58, 0.6, 0x2b2e30)
	box(-0.98, 1.0, -0.62, 1.3, 0.5, 1.24, hex)
	box(-0.88, 1.5, -0.56, 1.1, 0.98, 1.12, 0x33454f)
	for x: float in [-0.92, 0.18]:
		for z: float in [-0.6, 0.53]:
			box(x, 1.48, z, 0.07, 1.04, 0.07, 0x2b2e30)
	box(-1.02, 2.5, -0.68, 1.34, 0.12, 1.36, hex)
	drum(Vector3(1.35, 1.85, 0.27), 0.045, 0.045, 0.75, 0x2b2e30, 7)
	for z: float in [-0.86, 0.86]:
		for q: Array in [[-0.55, 0.78, 0.42], [1.55, 0.5, 0.3]]:
			_xf = base * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(q[0], q[1], z * (1.0 if q[0] < 0.0 else 0.88) - float(q[2]) / 2.0))
			drum(Vector3.ZERO, q[1], q[1], q[2], 0x232325, 14)
			drum(Vector3(0, -0.012, 0), float(q[1]) * 0.5, float(q[1]) * 0.5, float(q[2]) + 0.024, 0xe4dcc4 if hex != 0x2f62a8 else 0xd8dadb, 10)
			_xf = base
		box(-1.2, 1.5, z - 0.2, 1.3, 0.06, 0.4, hex)
	home()
	solid(Vector3(p.x, y + 1.3, p.y), Vector3(3.6, 2.6, 2.1), turn - PI / 2.0)
	feet.append(p)

# ---------------- the cypresses before the café-bar ----------------
func _suelo_isleta() -> void:
	home()

func _obra_isleta() -> void:
	_strip(-1131.5, -1124.0, 5.75, 8.2, 1.0, "losa_verde", 0.03)
	_strip(-1106.5, -1090.0, 5.75, 7.9, 1.0, "losa_verde", 0.03)
	for q: Array in [[-1128.6, 6.95, 0.8], [-1103.6, 6.8, 0.72], [-1092.2, 6.8, 0.66]]:
		var p := rz(q[0], q[1])
		trees_put.append([p.x, p.y, 2, q[2], float(q[0])])

# ---------------- the delivery vans' forecourt ----------------
func _suelo_reparto() -> void:
	_apron(-938.0, -856.5, 1.0, [Vector2(486.95, -856.95), OFFICES[0], OFFICES[1], BEIGE[0], BEIGE[1], Vector2(457.6, -932.0), Vector2(464.5, -936.4)], "cemento_viejo")
	_lip([Vector2(486.95, -856.95), rz(-856.5, 5.9)], Vector2(0.4, 0.92))
	_lip([Vector2(457.6, -932.0), BEIGE[1]], Vector2(-0.9, 0.0))

func _obra_reparto() -> void:
	_strip(-937.0, -919.5, 5.75, 8.8, 1.0, "losa_verde", TOP)
	_strip(-917.0, -911.0, 5.75, 8.4, 1.0, "losa_verde", TOP)
	_strip(-889.0, -858.0, 5.75, 8.4, 1.0, "arcen", TOP)
	_weeds_along(-889.0, -858.0, 6.0, 8.1, 1.0, 0.8)
	# the long beige front: tri_e147's blind side and the yard's wall carried on up to the offices
	var y := _muro(GAP[0], GAP[1], 4.4, "beis")
	_chapa(11.6, y.y + TOP, 3.5, 3.0, 0x2c4a86, 0x9d968a, 0.004)
	var ln := face(BEIGE[0], BEIGE[1])
	y = _span(BEIGE[0], BEIGE[1])
	box(0.0, y.x - 0.4, 0.005, ln, y.y + 4.33 - y.x + 0.4, 0.025, "beis")
	box(0.0, y.x - 0.42, 0.028, ln, y.y - y.x + 0.97, 0.014, 0xa79f92)
	box(2.9, y.y - 0.3, 0.035, 3.3, 2.75, 0.02, 0x24292e)
	box(4.5, y.y - 0.32, 0.045, 0.06, 2.755, 0.035, 0x8d9296)
	box(2.4, y.y + 2.75, 0.03, 4.3, 1.15, 0.12, 0xf1f1ec)
	_sign("CARPINTERÍA", Vector3(4.55, y.y + 3.32, 0.165), 64, 0x3a3f46, 0.0078)
	box(11.0, y.y + 1.0, 0.03, 1.9, 1.15, 0.03, 0x2d3a46)
	for k in 12:
		box(11.02 + k * 0.17, y.y + 1.0, 0.09, 0.025, 1.15, 0.025, 0x4a4a48)
	_chapa(14.6, y.y + TOP - 0.02, 3.0, 2.9, 0x2c4a86, 0x9d968a, 0.045)
	home()
	_oficinas()
	# the row of evergreens at the end
	for i in 6:
		var p := rz(-873.0 + i * 3.1, 10.6)
		trees_put.append([p.x, p.y, 2, [0.72, 0.85, 0.78, 0.9, 0.8, 0.7][i], float(i)])
		_alcorque(p)

## the grey offices with their two rows of glass, on tri_e145's side to the road
func _oficinas() -> void:
	var ln := face(OFFICES[0], OFFICES[1])
	var y := _span(OFFICES[0], OFFICES[1]).y + TOP
	box(0.0, y - 0.6, 0.004, ln, 7.3, 0.03, 0xc3c6c6)
	box(-0.012, y + 6.55, 0.0, ln + 0.024, 0.18, 0.12, 0x9ea3a4)
	box(0.5, y + 0.45, 0.034, ln - 1.0, 2.55, 0.02, 0x27313a)
	var n := 11
	for k in n + 1:
		box(0.5 + k * (ln - 1.0) / n - 0.1, y - 0.4, 0.02, 0.2, 3.5, 0.115, 0xb4b8b8)
	box(0.4, y + 1.72, 0.05, ln - 0.8, 0.07, 0.05, 0x9aa0a4)
	box(0.0, y + 3.05, 0.034, ln, 0.3, 0.22, 0xa9aeae)
	for k in 3:
		var x := 0.9 + k * (ln - 1.8 + 0.6) / 3.0
		var w := (ln - 1.8 + 0.6) / 3.0 - 0.6
		box(x + 0.012, y + 4.4, 0.034, w - 0.024, 1.3, 0.03, 0x4f7fb0)
		for j in 5:
			box(x + j * (w - 0.05) / 4.0, y + 4.36, 0.05, 0.05, 1.38, 0.04, 0xdadddd)
		for yy: float in [y + 4.34, y + 5.68]:
			box(x - 0.04, yy, 0.05, w + 0.08, 0.06, 0.05, 0xdadddd)
	home()

# ---------------- the white naves across from it ----------------
func _suelo_naves() -> void:
	_apron(-969.0, -892.0, -1.0, [Vector2(522.2, -894.6), Vector2(514.96, -913.7), RUST_WALL[0], Vector2(495.31, -950.78), Vector2(485.2, -974.24)])
	_lip([rz(-969.0, -5.9), Vector2(485.2, -974.24)], Vector2(-0.4, -0.92))
	_lip([rz(-892.0, -5.9), Vector2(522.2, -894.6)], Vector2(0.4, 0.92))

func _obra_naves() -> void:
	_strip(-968.0, -951.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	_strip(-947.5, -922.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	_strip(-911.5, -893.0, 5.75, 8.6, -1.0, "losa_verde", TOP)
	# the grey wall with the rusty gate, and the pale shed that shows over it
	var y := _muro(RUST_WALL[0], RUST_WALL[1], 2.7, "gris")
	_chapa(7.6, y.y + TOP, 4.2, 2.5, 0x8a4a2c, 0x6f6a62, 0.004)
	box(15.6, y.y + TOP, 0.004, 0.95, 2.1, 0.05, 0x7b5a40)
	home()
	var top := _bloque(SHED_E, 5.2, "gris")
	var ln := face(SHED_E[0], SHED_E[3])
	box(0.0, top - 0.45, 0.004, ln, 0.47, 0.06, 0xb4b8b8)
	for k in 3:
		box(2.0 + k * 6.2, top - 1.7, 0.004, 2.6, 0.7, 0.03, 0x4a565e)
	home()

# ---------------- the corner of the Calle de los Cipreses ----------------
const PORTON := [Vector2(-825.33, -540.03), Vector2(-818.5, -541.35)]
const TAPIA := [Vector2(-800.0, -577.4), Vector2(-813.4, -576.2), Vector2(-812.0, -556.5), Vector2(-811.1, -545.5), Vector2(-788.2, -549.7)]

func _suelo_esquina() -> void:
	# the dirt track between the white yard and the brick wall
	_lay([Vector2(-818.3, -541.55), Vector2(-817.2, -541.0), Vector2(-812.2, -541.9), Vector2(-811.5, -545.5), Vector2(-812.4, -556.5), Vector2(-813.8, -576.2), Vector2(-814.6, -584.0), Vector2(-819.8, -584.0), Vector2(-821.0, -572.0), Vector2(-821.3, -557.5)], "tierra_n4")
	_no_furniture(ccw([Vector2(-818.3, -541.5), Vector2(-811.5, -542.5), Vector2(-814.6, -584.0), Vector2(-819.8, -584.0), Vector2(-821.3, -557.5)]))
	_shelf([Vector2(-819.8, -584.0), Vector2(-814.6, -584.0)], Vector2(0.0, -1.0))
	_shelf([Vector2(-821.0, -572.0), Vector2(-819.8, -584.0)], Vector2(-1.0, 0.0))
	_shelf([Vector2(-813.8, -576.2), Vector2(-814.6, -584.0)], Vector2(1.0, 0.0))

func _obra_esquina() -> void:
	# the white yard's south side, beside cip_t60: the dark green gate under its little roof
	var a: Vector2 = PORTON[1]                    # (from the street, looking north, the west is on the left)
	var y := _muro(PORTON[0], a, 2.5, "blanco")
	_chapa(1.5, y.y, 3.9, 2.55, 0x33402f, 0xe9e6dd, 0.004)
	box(1.1, y.y + 2.72, -0.35, 4.7, 0.16, 0.75, 0xe4e0d4)
	roof([Vector3(1.0, y.y + 3.14, -0.2), Vector3(5.9, y.y + 3.14, -0.2), Vector3(5.9, y.y + 2.88, 0.5), Vector3(1.0, y.y + 2.88, 0.5)])
	box(0.0, y.x - 0.35, 0.004, 1.4, y.y - y.x + 0.9, 0.03, 0x9a9a98)
	box(5.5, y.x - 0.35, 0.004, 1.45, y.y - y.x + 0.9, 0.03, 0x9a9a98)
	home()
	_tapia(a, Vector2(-821.2, -557.35), 2.45, false, "blanco_tapia", 5.5)
	# the brick wall round the plot, whitened at its foot
	for i in range(1, TAPIA.size()):
		if i != 2:
			_tapia(TAPIA[i], TAPIA[i - 1], 1.9, false, "ladrillo_tapia", 6.0)
	_tapia(TAPIA[2], Vector2(-812.75, -567.0), 1.9, false, "ladrillo_tapia", 6.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 821
	home()
	for r: Array in [[TAPIA[3], TAPIA[4], 0.45], [TAPIA[2], TAPIA[3], -0.4], [Vector2(-818.0, -543.0), Vector2(-820.6, -557.0), 0.3]]:
		for k in 16:
			_tuft((r[0] as Vector2).lerp(r[1], rng.randf()) + Vector2(r[2], absf(r[2]) if r[2] == 0.45 else 0.0), rng.randf_range(0.14, 0.45), rng)
	# the row of bins on the edge of the Camino de Toledo
	for i in 5:
		var p := Vector2(-844.6, -533.4).lerp(Vector2(-836.4, -526.6), i / 4.0)
		_bin(p, p + Vector2(0.64, -0.77), [1, 0, 2, 3, 0][i])

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return PLAZAS.has(parte)

func makes() -> Array:
	match parte:
		"reparto": return ["z15"]
		"maquinaria": return ["z15", "panda", "julietta"]
		"venta": return ["panda", "cuatrolatas"]
	return ["z15", "panda", "cuatrolatas", "julietta", "z15", "tunero"]

func bays() -> int:
	return PLAZAS[parte].size()

func wanted(hour: float) -> int:
	return CUANTOS[parte][0 if hour >= 8.0 and hour < 21.0 else 1]

func bay(i: int, kind: String) -> Array:
	var q: Array = PLAZAS[parte][i]
	var out := (q[1] as Vector2).normalized()
	return [(q[0] as Vector2) + out * (0.5 + float(CarS.SPECS[kind]["len"]) / 2.0), atan2(-out.x, -out.y)]

func _tend_cars(G, now := false) -> void:
	if G.get("player") == null:
		return
	var here: Vector2 = bay(0, "z15")[0]          # (cantarranas.gd has bays of its own)
	var d: float = G.player.p.distance_to(here)
	var cam := get_viewport().get_camera_3d()     # (a scene's camera, or the pictures', may be here without the player)
	var eye := cam.global_position if cam != null else Vector3(9e6, 0, 0)
	if not now and minf(d, Vector2(eye.x, eye.z).distance_to(here)) > CERCA:
		for e: Dictionary in parked:
			var c = e["car"]
			if is_instance_valid(c) and c != G.in_car and c.p.distance_to(e["at"]) < 3.0:
				G.cars.erase(c)
				c.queue_free()
		parked.clear()
		return
	super(G, now or d > 140.0)                    # (coming along the road: they are there before they can be told apart)
