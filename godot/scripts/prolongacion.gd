extends "res://scripts/resto_n4.gd"
## The Prolongación de Santa Ana, its east side (point 12 of the third round, guion/tercera_vuelta_urbana.html; the user,
## 24 Dec 2026: «Si, empieza»). Across the road from the row of houses the map had bare field and a few loose blocks.
## From Street View (November 2024), the IGN's aerial photo and Catastro's plots, which leave the branch outside every one
## of them -- it is a public street, with its pavements and lamps, not a private way:
##   tapias    the pavement and the walls from the last nave to the empty plots: the green gate, the yellow blocks, the
##             brick yard
##   ramal     the branch up to the dirt track: asphalt, kerbs, the long island, the lamps. It is driven on, but it is no
##             road of the map: no traffic takes it
##   nave      the big white and blue nave, with the empty plots before it
##   patios    the ochre walls, the white nave, the brick garage and the last wall, down to the field
##   traseras  what stands behind, on the dirt way off the track: sheds and a house nobody can walk into
## The map's own blocks stay where they were, inside the new walls (a hand's width or more within them): no rebake.

const PARTES_P := ["tapias", "ramal", "nave", "patios", "traseras"]
const Trazo := preload("res://scripts/prolongacion_trazo.gd")
const SUELO := 0.02                     # the wide pavement along the road, a little over the map's own
const ALZA := 0.12                      # the branch's pavements, over its asphalt; kerb and all, they are stepped on
## the line of the fronts, from the west
const F0 := Vector2(951.35, 274.8)
const F1 := Vector2(958.73, 279.09)
const F2 := Vector2(969.11, 285.12)
const F3 := Vector2(982.24, 292.24)
const F4 := Vector2(1006.3, 305.5)
const NAVE_F := [Vector2(1034.85, 321.63), Vector2(1059.5, 335.2), Vector2(1063.65, 314.45), Vector2(1067.6, 294.6), Vector2(1051.2, 291.9)]
const NAVE_T := [Vector2(1067.62, 294.62), Vector2(1087.57, 297.78), Vector2(1084.34, 317.85), Vector2(1063.67, 314.47)]
const BLANCA := [Vector2(1071.12, 341.77), Vector2(1076.91, 345.02), Vector2(1082.39, 317.75), Vector2(1076.13, 316.8)]
const GARAJE := [Vector2(1082.44, 348.05), Vector2(1087.62, 350.96), Vector2(1090.1, 346.55), Vector2(1084.9, 343.64)]
const FIN := Vector2(1097.77, 356.65)
const POSTES := {"tapias": [Vector2(951.7, 275.5), Vector2(973.75, 288.35)], "patios": [Vector2(1092.3, 354.1)]}
const FAROLAS_P := {"ramal": [Vector2(1009.75, 299.4), Vector2(1015.55, 278.3), Vector2(1020.9, 258.6)], "nave": [Vector2(1042.8, 329.0)], "patios": [Vector2(1078.6, 347.6)]}
const EJE_RAMAL := [Vector2(1012.4, 311.0), Vector2(1020.5, 283.0), Vector2(1028.0, 243.0)]
const ARBOL_PATIO := Vector2(1061.2, 338.0)
## what stands behind, not in Catastro: [corners, height, walls, roof, rise (0: flat)]
const DETRAS := [
	[[Vector2(1068.8, 249.6), Vector2(1079.4, 250.8), Vector2(1077.9, 258.6), Vector2(1067.4, 257.4)], 3.6, "ladrillo_tapia", "fibro"],
	[[Vector2(1076.6, 263.4), Vector2(1095.4, 266.0), Vector2(1094.0, 274.2), Vector2(1075.2, 271.8)], 3.3, "blanco", "fibro"],
	[[Vector2(1064.4, 270.4), Vector2(1075.1, 271.85), Vector2(1080.6, 272.7), Vector2(1079.6, 279.0), Vector2(1063.4, 276.6)], 3.1, "ladrillo_tapia", "fibro"],
	[[Vector2(1085.4, 282.6), Vector2(1091.4, 283.5), Vector2(1090.3, 290.2), Vector2(1084.5, 289.3)], 2.7, "gris", "fibro"],
	[[Vector2(1087.6, 250.2), Vector2(1094.4, 251.2), Vector2(1093.7, 255.8), Vector2(1086.9, 254.9)], 2.8, "blanco", "fibro"],
	[[Vector2(1088.1, 298.2), Vector2(1098.9, 300.0), Vector2(1095.7, 318.4), Vector2(1084.9, 316.6)], 4.4, "beis", "fibro"],
	[[Vector2(1087.6, 319.2), Vector2(1092.9, 320.0), Vector2(1089.6, 338.4), Vector2(1084.5, 336.8)], 3.4, "gris", "fibro"],
	[[Vector2(1093.6, 320.1), Vector2(1103.2, 321.4), Vector2(1102.1, 327.6), Vector2(1092.5, 326.2)], 3.0, "ladrillo_tapia", "fibro"],
]
const AZUL := 0x3e63a6
const CHAPA := 0x7fa3c4

static func build_all(world) -> Array:
	var out: Array = []
	for which: String in PARTES_P:
		var place = load("res://scripts/prolongacion.gd").new()
		place.build_part(world, which)
		out.append(place)
	return out

static func pts(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0, flat.size(), 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out

func has_cars() -> bool:
	return false

func build_part(world, which: String) -> void:
	W = world
	parte = which
	name = "Prolongacion_" + which
	what = "the Prolongación de Santa Ana, " + which
	set_meta("weeds_by_ring", true)          # (matojos.gd: the plots left empty keep their dry plants)
	W.add_child(self)
	_mats["tierra_n4"] = W._tmat(0xc2ad8c, "tierra", 3.3)
	_mats["arcen"] = W._tmat(0x8f7c62, "tierra", 2.7)
	_mats["asfalto_viejo"] = W._tmat(0x8f8b87, "asphalt", 3.4)
	_mats["cemento_viejo"] = W._tmat(0xc9c1b2, "asphalt", 3.4)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["tactil"] = W._tmat(0xc98f7c, "pavement", 1.0)
	_mats["blanco"] = _glow(Tex.mat("painted_plaster_wall", Color(1.26, 1.25, 1.21)), 0.08)
	_mats["ocre"] = _glow(Tex.mat("painted_plaster_wall", Color(1.08, 0.83, 0.5)), 0.05)
	_mats["beis"] = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.74)), 0.05)
	_mats["gris"] = Tex.mat("painted_plaster_wall", Color(0.8, 0.79, 0.76))
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["bloque_claro"] = _glow(_blocks(Color(1.32, 1.27, 1.17)), 0.1)
	_mats["bloque_amarillo"] = _glow(_blocks(Color(1.5, 1.24, 0.8)), 0.1)
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["chapa_techo"] = _sheets(Color(0.62, 0.78, 0.92))
	var orange: String = Tex.pick("brick_orange")
	_mats["ladrillo_tapia"] = Tex.mat(orange, Color(1.05, 0.82, 0.68) if Tex.info(orange.get_slice("@", 0))["tint"] else Color.WHITE)
	for i in range(1, EJE_RAMAL.size()):
		lane.append([EJE_RAMAL[i - 1], EJE_RAMAL[i], 4.0])
	lane.append([Vector2(935.5, 276.0), Vector2(1009.7, 317.6), 3.75])
	lane.append([Vector2(1009.7, 317.6), Vector2(1162.4, 401.6), 3.75])
	call("_suelo_" + parte)
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	call("_obra_" + parte)
	home()
	_commit()
	for p: Vector2 in FAROLAS_P.get(parte, []):
		_lamp(p)
		home()
		_commit()
	W.add_trees(trees_put)

# ---------------- the ground ----------------
func _frente(flat: Array) -> void:
	var poly := pts(flat)
	_lay(Array(poly), "losas", SUELO)
	_no_furniture(ccw(Array(poly)))
	# its edge, down to the map's pavement (and to the earth at its ends)
	home()
	var turn := -1.0 if Geometry2D.is_polygon_clockwise(poly) else 1.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out: Vector2 = (b - a).normalized().orthogonal() * -turn
		if Geometry2D.is_point_in_polygon((a + b) / 2.0 + out * 0.05, poly):
			out = -out
		if out.y < -0.5:                          # (the side the walls stand on)
			continue
		_falda(a, b, out * 0.2, SUELO, -0.09, "losas")

## the slope from an edge down to what lies `out` of it
func _falda(a: Vector2, b: Vector2, out: Vector2, high: float, low: float, key) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / 2.5))
	for k in n:
		var p := a.lerp(b, float(k) / n)
		var q := a.lerp(b, float(k + 1) / n)
		tri(MapData.at(p, high), MapData.at(q, high), MapData.at(q + out, low), key, Vector3.UP)
		tri(MapData.at(p, high), MapData.at(q + out, low), MapData.at(p + out, low), key, Vector3.UP)

## a polygon cut on the relief's own triangles: [[corners], [the relief's triangle]] (as acceso_sur.gd's)
func _facetas(poly: PackedVector2Array) -> Array:
	var out := []
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var bx := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(floori((bx.position.x - MapData.rx0) / g), floori((bx.end.x - MapData.rx0) / g) + 1):
		for j in range(floori((bx.position.y - MapData.rz0) / g), floori((bx.end.y - MapData.rz0) / g) + 1):
			var o := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for t: PackedVector2Array in [PackedVector2Array([o, o + Vector2(g, 0), o + Vector2(g, g)]), PackedVector2Array([o, o + Vector2(g, g), o + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(t):
					t.reverse()
				for piece in Geometry2D.intersect_polygons(poly, t):
					if piece.size() > 2 and not Geometry2D.is_polygon_clockwise(piece):
						out.append([piece, t])
	return out

## A kerbed platform `lift` up that is really stepped on: its top, the kerb round it, the solid with a short slope so that
## a wheel climbs it, and the floor people stand at (MapData.decks)
func _anden(poly: PackedVector2Array, lift: float, key: String) -> void:
	home()
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var faces := PackedVector3Array()
	for part: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(poly):
		for e in _facetas(part.duplicate()):
			var piece: PackedVector2Array = e[0]
			var t: PackedVector2Array = e[1]
			for k in range(1, piece.size() - 1):
				for q in [piece[0], piece[k], piece[k + 1]]:
					faces.append(MapData.at(q, lift))
			var pa: Vector2 = t[0] * 0.98 + (t[1] + t[2]) * 0.01
			var v1: Vector2 = t[1] * 0.98 + (t[0] + t[2]) * 0.01 - pa
			var v2: Vector2 = t[2] * 0.98 + (t[0] + t[1]) * 0.01 - pa
			var ha := MapData.height(pa)
			var hb := MapData.height(pa + v1) - ha
			var hc := MapData.height(pa + v2) - ha
			var det := v1.cross(v2)
			var grad := Vector2(hb * v2.y - hc * v1.y, v1.x * hc - v2.x * hb) / det
			var o := Vector2.ZERO
			for q in piece:
				o += q / piece.size()
			var r2 := 0.0
			for q in piece:
				r2 = maxf(r2, o.distance_squared_to(q))
			MapData.decks.append({"o": o, "poly": piece, "r2": r2 + 1.0, "top": ha + grad.dot(o - pa) + lift, "grad": grad, "prolongacion": true})
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := (b - a).normalized().orthogonal()
		if Geometry2D.is_point_in_polygon((a + b) / 2.0 + out * 0.05, poly):
			out = -out
		var n := maxi(1, ceili(a.distance_to(b) / 2.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			quad(MapData.at(p, -0.2), MapData.at(q, -0.2), MapData.at(q, lift + 0.016), MapData.at(p, lift + 0.016), 0xb9b3a7, Vector3(out.x, 0, out.y))
			quad(MapData.at(p, lift + 0.016), MapData.at(q, lift + 0.016), MapData.at(q - out * 0.15, lift + 0.016), MapData.at(p - out * 0.15, lift + 0.016), 0xc4beb1, Vector3.UP)
			var p2 := MapData.at(p + out * 0.3, -0.04)
			var q2 := MapData.at(q + out * 0.3, -0.04)
			for v in [MapData.at(p, lift), p2, q2, MapData.at(p, lift), q2, MapData.at(q, lift)]:
				faces.append(v)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)
	_lay(Array(poly), key, lift)
	_no_furniture(ccw(Array(poly)))

func _suelo_tapias() -> void:
	_frente(Trazo.FRENTE_O)

func _suelo_ramal() -> void:
	var road := pts(Trazo.CALZADA)
	_lay(Array(road), "asfalto_viejo", 0.012)
	_no_furniture(ccw(Array(road)))
	home()
	# the end on the dirt track, which lies nine centimetres lower
	var north: Array = []
	for i in road.size():
		var a := road[i]
		var b := road[(i + 1) % road.size()]
		if a.y < 240.2 and b.y < 240.2 and a.distance_to(b) > 0.3:
			_falda(a, b, Vector2(0.17, -0.98) * 0.5, 0.012, -0.12, "arcen")
	_anden(pts(Trazo.ACERA_O), ALZA, "losas")
	_anden(pts(Trazo.ACERA_E), ALZA, "losas")
	_anden(pts(Trazo.ISLETA), ALZA + 0.02, "arcen")

func _suelo_nave() -> void:
	_frente(Trazo.FRENTE_E)

func _suelo_patios() -> void:
	home()

func _suelo_traseras() -> void:
	# the dirt way off the track, round behind the big nave (as low as the track itself)
	_lay([Vector2(1053.4, 249.4), Vector2(1066.0, 250.7), Vector2(1064.2, 262.0), Vector2(1062.4, 276.6), Vector2(1062.0, 288.6), Vector2(1099.4, 294.4), Vector2(1099.0, 298.6), Vector2(1088.0, 296.8), Vector2(1052.2, 291.1), Vector2(1055.2, 286.0), Vector2(1055.0, 268.0)], "tierra_n4", -0.1)

# ---------------- pieces ----------------
## walls on a ring up to the height `top` of the map, a flat lid and its coping; solid
func _caja(ring: Array, top: float, key, lid: String, cap := 0xd6d3ca) -> void:
	home()
	pieces += 1
	var mid := Vector2.ZERO
	var lo := INF
	for p: Vector2 in ring:
		mid += p / ring.size()
		lo = minf(lo, _h(p))
	for i in ring.size():
		var l := _lado(ring[i], ring[(i + 1) % ring.size()], mid)
		home()
		var out: Vector2 = ((l[1] as Vector2) - l[0]).normalized().orthogonal()
		if out.dot((l[0] as Vector2) - mid) < 0.0:
			out = -out
		quad(Vector3(l[0].x, lo - 0.5, l[0].y), Vector3(l[1].x, lo - 0.5, l[1].y), Vector3(l[1].x, top, l[1].y), Vector3(l[0].x, top, l[0].y), key, Vector3(out.x, 0, out.y))
		var ln := face(l[0], l[1])
		box(0.0, top, -0.2, ln, 0.07, 0.235, cap)
	home()
	for i in range(1, ring.size() - 1):
		roof([Vector3(ring[0].x, top + 0.02, ring[0].y), Vector3(ring[i].x, top + 0.02, ring[i].y), Vector3(ring[i + 1].x, top + 0.02, ring[i + 1].y)], lid)
	var hull := ConvexPolygonShape3D.new()
	var list := PackedVector3Array()
	for p: Vector2 in ring:
		list.append(Vector3(p.x, lo - 1.0, p.y))
		list.append(Vector3(p.x, top, p.y))
	hull.points = list
	var shape := CollisionShape3D.new()
	shape.shape = hull
	_solids().add_child(shape)

## the two ends of a side as they are seen from outside: the left one first
static func _lado(a: Vector2, b: Vector2, mid: Vector2) -> Array:
	var d := b - a
	return [a, b] if Vector2(-d.y, d.x).dot((a + b) / 2.0 - mid) > 0.0 else [b, a]

## the frame of a front, moved `z` out of it
func _delante(z: float) -> void:
	_xf = _xf.translated_local(Vector3(0, 0, z))

## (the kit's gate, its sheet a little within its frame: on the same faces they would flicker)
func _gate(x: float, y: float, w: float, h: float, hex: int, wicket := true) -> void:
	box(x + 0.006, y + 0.006, -0.03, w - 0.012, h - 0.012, 0.07, hex)
	var n := roundi(w / 0.24)
	for i in n:
		box(x + w * (i + 0.5) / n - 0.02, y + 0.07, 0.04, 0.04, h - 0.14, 0.02, hex - 0x080808)
	for r: Rect2 in [Rect2(x, y + h - 0.07, w, 0.07), Rect2(x, y, w, 0.07), Rect2(x, y + 0.07, 0.07, h - 0.14), Rect2(x + w - 0.07, y + 0.07, 0.07, h - 0.14), Rect2(x + w / 2.0 - 0.035, y + 0.07, 0.07, h - 0.14)]:
		box(r.position.x, r.position.y, -0.036, r.size.x, r.size.y, 0.108, hex + 0x0c0c0c)
	if wicket:
		box(x + w / 2.0 + 0.95, y + 0.1, 0.0, 0.05, 1.95, 0.079, hex + 0x0c0c0c)
		box(x + w / 2.0 + 0.8, y + 1.0, 0.04, 0.09, 0.14, 0.06, 0xc9b678)

## a plain door with its frame
func _puerta(x: float, y: float, w: float, h: float, hex: int, frame: int, z := 0.004) -> void:
	box(x - 0.09, y - 0.3, z, w + 0.18, h + 0.4, 0.035, frame)
	box(x, y - 0.29, z + 0.012, w, h + 0.29, 0.045, hex)
	box(x + w * 0.82, y + 1.0, z + 0.05, 0.05, 0.14, 0.04, 0xc9b678)

func _matas(list: Array, seed_n: int) -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	for r: Array in list:                         # [from, to, how far apart]
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var s := 0.3
		while s < a.distance_to(b):
			_tuft(a.lerp(b, s / a.distance_to(b)) + Vector2(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.1, 0.1)), rng.randf_range(0.12, 0.4), rng)
			s += float(r[2]) * rng.randf_range(0.5, 1.6)

# ---------------- the walls on the west ----------------
func _obra_tapias() -> void:
	var out := Vector2(-0.489, 0.872)
	# the green gate with its red frame, between two brick posts
	var y := _muro(F0.lerp(F1, 0.56), F1, 1.7, "blanco", 0xa9a497)
	var ln := F0.lerp(F1, 0.56).distance_to(F1)
	box(0.0, y.x - 0.3, 0.004, ln, y.y - y.x + 0.95, 0.025, "ocre")           # (whitewash above, ochre where it has come off)
	box(1.7, y.y + 0.6, 0.003, 1.1, 0.75, 0.02, "ocre")
	for q: Array in [[0.05, 0.44], [0.52, 0.4], [1.42, 0.42], [2.3, 0.4], [2.74, 0.36]]:
		box(q[0], y.y + 1.76, -0.2, q[1], 0.2, 0.18, 0x9d988c)
	ln = face(F0, F0.lerp(F1, 0.56))
	y = _span(F0, F0.lerp(F1, 0.56))
	for x: float in [0.0, ln - 0.42]:
		box(x, y.x - 0.35, -0.21, 0.42, y.y - y.x + 2.95, 0.42, "ladrillo_tapia")
		box(x - 0.04, y.y + 2.6, -0.25, 0.5, 0.07, 0.5, 0xb9b3a7)
	_gate(0.43, y.x + 0.05, ln - 0.86, y.y - y.x + 2.3, 0x4a8a58, false)
	for q: Rect2 in [Rect2(0.43, y.y + 2.28, ln - 0.86, 0.09), Rect2(0.43, y.x + 0.02, ln - 0.86, 0.09)]:
		box(q.position.x, q.position.y, -0.06, q.size.x, q.size.y, 0.15, 0xa3382c)
	for x: float in [0.421, ln / 2.0 - 0.045, ln - 0.511]:
		box(x, y.x + 0.01, -0.065, 0.09, y.y - y.x + 2.37, 0.16, 0xa3382c)
	solid(_xf * Vector3(ln / 2.0, y.x + 1.2, 0.0), Vector3(ln, 3.2, 0.2), _xf.basis.get_euler().y)
	runs.append([F0, F0.lerp(F1, 0.56)])
	# the yellow blocks, and the white gate between its brown posts under a little roof
	_tapia(F1 + Vector2(0.09, 0.05), F1.lerp(F2, 0.655), 2.45, false, "bloque_amarillo", 8.0)
	_tapia(F1.lerp(F2, 0.655), F2, 3.3, false, "bloque_amarillo", 6.0)          # (as high as the eaves of the little house behind it)
	face(F1, F2)
	y = _span(F1.lerp(F2, 0.12), F1.lerp(F2, 0.62))
	for x: float in [1.35, 6.95]:
		box(x, y.x - 0.35, 0.0, 0.5, y.y - y.x + 3.15, 0.3, 0x7a5a44)
	box(1.2, y.y + 2.62, 0.006, 6.4, 0.24, 0.34, 0x8a6a50)
	_chapa(1.94, y.y + 0.03, 4.92, 2.45, 0xe9eae6, 0xb7b9b6, 0.11)
	roof([Vector3(1.05, y.y + 3.12, 0.02), Vector3(7.75, y.y + 3.12, 0.02), Vector3(7.75, y.y + 2.86, 0.56), Vector3(1.05, y.y + 2.86, 0.56)])
	# the brick yard: the red door, the window bricked up, the big gate, the cupboard of the electricity
	y = _muro(F2 + Vector2(0.09, 0.05), F3, 2.75, "ladrillo_tapia", 0xb98f76)
	var g := _span(F2.lerp(F3, 0.05), F2.lerp(F3, 0.2)).x
	_puerta(1.1, g + 0.05, 0.95, 2.05, 0x9c2f26, 0x7e2620)
	box(0.85, g + 2.22, 0.004, 1.45, 0.24, 0.06, 0xe9e6dc)
	box(3.5, g + 0.95, 0.004, 1.3, 1.05, 0.02, 0xa5694c)
	box(3.36, g + 0.83, 0.004, 1.58, 0.11, 0.09, 0xc9c1b2)
	g = _span(F2.lerp(F3, 0.42), F2.lerp(F3, 0.75)).y
	_delante(0.05)
	_gate(6.3, g + 0.02, 4.7, 2.6, 0x6d7f90)
	_delante(-0.05)
	g = _span(F2.lerp(F3, 0.85), F2.lerp(F3, 0.9)).x
	box(12.1, g - 0.2, 0.004, 0.75, 1.45, 0.24, 0xe4e4de)
	box(12.17, g + 0.12, 0.24, 0.61, 1.05, 0.012, 0xcfd0ca)
	var e := F2.distance_to(F3) - 0.6
	box(e, y.x - 0.35, -0.3, 0.5, y.y - y.x + 3.35, 0.36, "ladrillo_tapia")
	box(e - 0.04, y.y + 3.0, -0.34, 0.58, 0.07, 0.44, 0xb9b3a7)
	home()
	# the sides of those yards, up to what the map has at their back
	_tapia(Vector2(958.95, 254.6), Vector2(951.3, 274.2), 1.9, false, "bloque", 5.0)
	_tapia(Vector2(967.2, 256.6), F1 + Vector2(0.15, -0.35), 1.9, false, "bloque", 5.0)
	_tapia(F2 + Vector2(0.7, -1.4), Vector2(975.7, 267.4), 1.9, false, "bloque", 5.0)
	_tapia(F3 + Vector2(-0.05, -0.35), Vector2(997.8, 250.3), 2.0, false, "bloque", 6.0)
	# the empty plots: what is left of a fence, and a board
	home()
	var prev := Vector2.INF
	for i in 9:
		var p := (F3 + Vector2(0.9, 0.45)).lerp(F4, i / 8.0)
		if i in [3, 6]:                           # (two posts gone)
			prev = Vector2.INF
			continue
		var gy := _h(p)
		var lean := 0.12 if i == 5 else 0.0
		bar(Vector3(p.x, gy - 0.25, p.y), Vector3(p.x + lean, gy + 1.45, p.y + lean), 0.07, 0.07, 0x8c8a84)
		if prev != Vector2.INF:
			for h: float in [0.55, 1.25]:
				bar(MapData.at(prev, h), MapData.at(p, h - (0.12 if i == 5 else 0.0)), 0.014, 0.014, 0x77756f)
		prev = p
	var at := F3.lerp(F4, 0.44) + Vector2(0.3, -0.55)
	face(at, at + Vector2(0.872, 0.489))
	var by := _h(at)
	for x: float in [0.12, 1.6]:
		box(x, by - 0.3, -0.05, 0.08, 2.3, 0.05, 0x8c7a5e)
	_cartel("SE VENDE", 0.0, by + 1.1, 1.8, 0.8, 0xf4f3ee, 0xb3241e, 0.0)
	_matas([[F0 + out * 0.2, F0.lerp(F1, 0.5) + out * 0.2, 1.3], [F0.lerp(F1, 0.6) + out * 0.15, F1 + out * 0.15, 0.7], [F2.lerp(F3, 0.2) + out * 0.15, F2.lerp(F3, 0.42) + out * 0.15, 0.9], [F3 - out * 0.35, F4 - out * 0.35, 0.45]], 951)
	for p: Vector2 in POSTES["tapias"]:
		_pole(p)
	_wires()

# ---------------- the branch ----------------
func _obra_ramal() -> void:
	home()
	# the lowered ends of the pavements, of pinkish slabs
	for q: Array in [[Vector2(1006.62, 305.72), Vector2(1007.98, 306.08), Vector2(-0.265, 0.964)], [Vector2(1016.05, 311.05), Vector2(1017.3, 311.82), Vector2(-0.535, 0.845)]]:
		_falda(q[0], q[1], (q[2] as Vector2) * 1.1, ALZA + 0.012, SUELO + 0.012, "tactil")
	# the drains
	for q: Array in [[Vector2(1013.6, 287.6), 1.3], [Vector2(1019.6, 265.6), 1.3], [Vector2(1032.1, 262.0), 1.6]]:
		var p := MapData.at(q[0], 0.0)
		_xf = Transform3D(Basis(Vector3.UP, q[1]), p)
		box(-0.35, -0.1, -0.2, 0.7, 0.124, 0.4, 0x3c3f42)
		for k in 6:
			box(-0.31 + k * 0.11, -0.1, -0.17, 0.05, 0.136, 0.34, 0x6a6e71)
	home()
	# the island: its box of cables and its weeds; the two little trees are planted
	var o := MapData.at(Vector2(1023.4, 283.6), ALZA)
	_xf = Transform3D(Basis(Vector3.UP, 1.0), o)
	box(-0.55, -0.1, -0.25, 1.1, 1.3, 0.5, 0xd9d8d0)
	box(-0.6, 1.2, -0.3, 1.2, 0.07, 0.6, 0xb9b8b0)
	for x: float in [-0.49, 0.02]:
		box(x, 0.12, 0.25, 0.47, 1.0, 0.012, 0xc6c6be)
	solid(_xf * Vector3(0, 0.6, 0), Vector3(1.1, 1.5, 0.5), 1.0)
	feet.append(Vector2(1023.4, 283.6))
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1022
	var ring := pts(Trazo.ISLETA_D)
	for i in 150:
		var p := Vector2(rng.randf_range(1018.4, 1027.4), rng.randf_range(270.6, 292.0))
		if Geometry2D.is_point_in_polygon(p, ring):
			_tuft(p, rng.randf_range(0.1, 0.34), rng)
	trees_put.append([1024.9, 273.6, 0, 0.62, 1.0])
	trees_put.append([1020.0, 289.4, 0, 0.55, 2.4])
	_matas([[Vector2(1006.2, 304.6), Vector2(1022.9, 244.4), 0.55], [Vector2(1018.0, 311.6), Vector2(1035.1, 284.2), 0.6], [Vector2(1035.0, 283.6), Vector2(1033.3, 245.8), 0.65]], 1006)

# ---------------- the big nave ----------------
func _obra_nave() -> void:
	var y := _span(NAVE_F[0], NAVE_F[1])
	var top := y.y + 7.0
	_caja(NAVE_F, top, "blanco", "chapa_techo")
	_caja(NAVE_T, top - 0.5, "blanco", "chapa_techo")
	var mid := Vector2(1056.0, 312.0)
	for q: Array in [[NAVE_F[1], NAVE_F[2], mid, top], [NAVE_F[3], NAVE_F[4], mid, top], [NAVE_F[4], NAVE_F[0], mid, top], [NAVE_T[0], NAVE_T[1], Vector2(1076, 306), top - 0.5], [NAVE_T[1], NAVE_T[2], Vector2(1076, 306), top - 0.5], [NAVE_T[2], NAVE_T[3], Vector2(1076, 306), top - 0.5]]:
		var l := _lado(q[0], q[1], q[2])
		var run := face(l[0], l[1])
		box(0.0, float(q[3]) - 1.5, 0.004, run, 1.49, 0.05, CHAPA)
		for k in int(run / 0.9):
			box(0.3 + k * 0.9, float(q[3]) - 1.48, 0.05, 0.07, 1.45, 0.02, CHAPA - 0x101010)
	# the skylights of its roof
	home()
	for q: Array in [[Vector2(1047.6, 301.6), Vector2(1051.8, 303.4)], [Vector2(1042.0, 311.4), Vector2(1046.2, 313.2)], [Vector2(1058.4, 297.4), Vector2(1056.9, 306.0)], [Vector2(1062.4, 304.0), Vector2(1060.8, 312.6)]]:
		bar(Vector3(q[0].x, top + 0.05, q[0].y), Vector3(q[1].x, top + 0.05, q[1].y), 0.8, 0.14, 0x4a5a68)
	# its front: the plinth, the ribbed sheet, the strip that lets the light in, the parapet in steps
	var ln := face(NAVE_F[0], NAVE_F[1])
	box(0.0, y.x - 0.4, 0.004, ln, y.y - y.x + 1.05, 0.045, AZUL)
	box(-0.03, y.y + 4.05, 0.004, ln + 0.06, top - y.y - 4.06, 0.07, CHAPA)
	for k in int(ln / 0.6):
		box(0.24 + k * 0.6, y.y + 4.08, 0.07, 0.08, top - y.y - 4.14, 0.03, CHAPA - 0x101010)
	box(0.5, y.y + 4.55, 0.08, ln - 1.0, 0.75, 0.04, 0xdfe9ec)
	for k in 14:
		box(0.495 + k * (ln - 1.05) / 13.0, y.y + 4.545, 0.1, 0.06, 0.76, 0.035, 0xb9c6cc)
	for q: Array in [[0.2, 0.6, 0.0, 0.55], [0.34, 0.32, 0.55, 0.5]]:
		box(ln * float(q[0]), top + float(q[2]) - 0.002, -0.17, ln * float(q[1]), q[3], 0.27, CHAPA)
		box(ln * float(q[0]) - 0.04, top + float(q[2]) + float(q[3]), -0.2, ln * float(q[1]) + 0.08, 0.06, 0.33, 0xe9e9e4)
	# the sliding gate on its rail, the two shut windows, the small door
	_chapa(2.4, y.y + 0.03, 6.0, 3.6, 0x2f5aa6, 0x274b8a, 0.055)
	box(2.1, y.y + 3.76, 0.004, 12.4, 0.13, 0.17, 0x8b9396)
	box(7.7, y.y + 1.0, 0.12, 0.09, 0.4, 0.05, 0xd9d9d2)
	for x: float in [15.6, 20.2]:
		_win(x, y.y + 2.35, 1.5, 1.05, 1.0, 0.0)
	var g := _span(NAVE_F[0].lerp(NAVE_F[1], 0.86), NAVE_F[0].lerp(NAVE_F[1], 0.92)).y
	_puerta(24.6, g + 0.03, 0.95, 2.1, 0x3a4148, 0x8b9396, 0.05)
	home()
	# a drainpipe on the corner, and the weeds of the two empty plots along the pavement
	_matas([[Vector2(1017.9, 311.75), Vector2(1034.4, 320.95), 0.4], [Vector2(1034.4, 320.3), Vector2(1050.4, 291.3), 0.8]], 1034)

# ---------------- the ochre walls, the white nave, the garage, the last wall ----------------
func _obra_patios() -> void:
	var out := Vector2(-0.489, 0.872)
	var a := Vector2(1059.62, 335.23)
	var b := Vector2(1071.08, 341.68)
	var y := _muro(a, b, 2.35, "blanco")
	box(0.0, y.x - 0.35, 0.004, a.distance_to(b), y.y - y.x + 1.35, 0.03, "ocre")
	_puerta(6.4, _span(a.lerp(b, 0.5), a.lerp(b, 0.6)).y + 0.03, 0.95, 2.02, 0xeeeeea, 0xc9c5bb, 0.03)
	# the white nave
	y = _span(BLANCA[0], BLANCA[1])
	var top := y.y + 5.85
	_caja(BLANCA, top, "blanco", "fibro")
	var ln := face(BLANCA[0], BLANCA[1])
	_chapa(1.45, y.y + 0.03, 3.7, 3.7, 0x2f5aa6, 0x274b8a, 0.004)
	for k in 3:
		box(1.75 + k * 1.1, y.y + 4.25, 0.004, 0.8, 0.42, 0.03, 0x55606a)
		for i in 3:
			box(1.78 + k * 1.1, y.y + 4.3 + i * 0.13, 0.03, 0.74, 0.05, 0.03, 0xaab2b8)
	box(0.0, y.x - 0.35, 0.004, 1.3, y.y - y.x + 0.75, 0.03, 0x9a9a98)
	box(5.3, y.x - 0.35, 0.004, ln - 5.3, y.y - y.x + 0.75, 0.03, 0x9a9a98)
	# the low ochre wall with its little door framed in brick
	a = Vector2(1076.98, 345.0)
	b = Vector2(1082.38, 348.0)
	y = _muro(a, b, 2.05, "ocre", 0xb98f76)
	box(2.35, y.x - 0.3, 0.004, 1.5, y.y - y.x + 2.45, 0.05, "ladrillo_tapia")
	_puerta(2.62, y.y + 0.03, 0.95, 1.92, 0x5a4334, 0x46342a, 0.05)
	# the brick garage under its tiled eave
	y = _span(GARAJE[0], GARAJE[1])
	_caja(GARAJE, y.y + 3.05, "ladrillo_tapia", "fibro")
	ln = face(GARAJE[0], GARAJE[1])
	_delante(0.05)
	_gate(0.95, y.y + 0.02, 4.0, 2.5, 0x8d9499, false)
	_delante(-0.05)
	box(0.7, y.y + 2.56, 0.004, 4.5, 0.2, 0.06, 0xc9c1b2)
	roof([Vector3(-0.1, y.y + 3.3, -0.35), Vector3(ln + 0.06, y.y + 3.3, -0.35), Vector3(ln + 0.06, y.y + 3.0, 0.45), Vector3(-0.1, y.y + 3.0, 0.45)])
	box(-0.05, y.y + 2.86, 0.0, ln + 0.06, 0.12, 0.36, 0x8a6a50)
	# the grey gate with red bars on it, and the long wall, white over ochre, down to its brick post
	a = Vector2(1087.7, 351.0)
	y = _muro(a, FIN, 2.2, "blanco")
	ln = a.distance_to(FIN)
	box(4.1, y.x - 0.35, 0.004, ln - 4.7, y.y - y.x + 1.4, 0.03, "ocre")
	var g := _span(a, a.lerp(FIN, 0.35)).y
	box(0.12, g - 0.3, 0.0, 0.36, y.y - g + 2.85, 0.12, "ladrillo_tapia")
	box(3.62, g - 0.3, 0.0, 0.36, y.y - g + 2.85, 0.12, "ladrillo_tapia")
	_chapa(0.6, g + 0.03, 2.9, 2.1, 0x8d9499, 0x70777c, 0.004)
	for k in 12:
		box(0.62 + k * 0.26, y.y + 2.262, -0.12, 0.03, 0.5, 0.03, 0xa3382c)
	box(0.52, y.y + 2.66, -0.125, 3.06, 0.04, 0.04, 0xa3382c)
	box(ln - 0.5, y.x - 0.42, -0.29, 0.51, y.y - y.x + 3.02, 0.37, "ladrillo_tapia")
	box(ln - 0.54, y.y + 2.6, -0.33, 0.59, 0.07, 0.44, 0xb9b3a7)
	home()
	# between the yards, and the side to the field
	_tapia(Vector2(1065.35, 338.05), Vector2(1069.5, 316.1), 2.0, false, "bloque", 5.6)
	_tapia(Vector2(1087.85, 350.35), Vector2(1090.05, 339.2), 2.0, false, "bloque", 5.6)
	_tapia(FIN + Vector2(-0.12, -0.45), Vector2(1102.55, 328.0), 2.0, false, "bloque", 5.6)
	# the big tree in its bed, by the road
	_alcorque(ARBOL_PATIO)
	trees_put.append([ARBOL_PATIO.x, ARBOL_PATIO.y, 0, 1.55, 0.7])
	_bin(Vector2(1067.6, 342.3), Vector2(1065.6, 345.8), 0)
	_bin(Vector2(1069.4, 343.3), Vector2(1067.4, 346.8), 1)
	_matas([[Vector2(1082.6, 348.4) + out * 0.1, Vector2(1083.2, 348.7) + out * 0.1, 0.3], [a.lerp(FIN, 0.4) + out * 0.14, FIN + out * 0.14, 0.8], [Vector2(1060.0, 335.6) + out * 0.12, Vector2(1064.6, 338.2) + out * 0.12, 0.9]], 1071)
	for p: Vector2 in POSTES["patios"]:
		_pole(p)
	home()
	for d in 2:                                   # its cables, to the garage's eave
		var s: Vector3 = poles[0][d]
		var to := MapData.at((GARAJE[1] as Vector2) + Vector2(-0.3 - d * 0.3, -0.2 - d * 0.15), 3.3)
		bar(s, s.lerp(to, 0.5) - Vector3.UP * 0.3, 0.03, 0.03, 0x232326)
		bar(s.lerp(to, 0.5) - Vector3.UP * 0.3, to, 0.03, 0.03, 0x232326)

# ---------------- what is behind ----------------
func _obra_traseras() -> void:
	for q: Array in DETRAS:
		var ring: Array = q[0]
		var hi := -INF
		for p: Vector2 in ring:
			hi = maxf(hi, _h(p))
		_caja(ring, hi + float(q[1]), q[2], q[3], 0xa9a497)
	# a few doors and windows on the sides that are seen from the dirt way and the track
	var r: Array = DETRAS[0][0]
	var l := _lado(r[0], r[1], Vector2(1073, 254))
	var ln := face(l[0], l[1])
	var y := _span(l[0], l[1])
	_chapa(1.2, y.y + 0.05, 3.2, 2.7, 0x7c858b, 0x5d656a, 0.004)
	_win(6.6, y.y + 1.2, 1.2, 1.0, 0.5, 0.0, true)
	r = DETRAS[2][0]
	l = _lado(r[4], r[0], Vector2(1072, 275))
	ln = face(l[0], l[1])
	y = _span(l[0], l[1])
	_puerta(ln / 2.0 - 0.5, y.y + 0.05, 0.95, 2.0, 0x5a4334, 0xc9c5bb)
	r = DETRAS[5][0]
	l = _lado(r[0], r[1], Vector2(1092, 308))
	face(l[0], l[1])
	y = _span(l[0], l[1])
	_chapa(3.2, y.y + 0.05, 4.2, 3.4, 0x6d7f90, 0x59616a, 0.004)
	r = DETRAS[4][0]
	l = _lado(r[0], r[1], Vector2(1090.6, 253))
	face(l[0], l[1])
	y = _span(l[0], l[1])
	_win(1.0, y.y + 0.95, 1.1, 1.1, 0.4, 0.0, true)
	_puerta(4.2, y.y + 0.05, 0.9, 2.0, 0x3f5f48, 0xc9c5bb)
	home()
	# the walls that shut those yards
	_tapia(Vector2(1067.35, 257.6), Vector2(1064.75, 270.2), 2.0, false, "bloque", 5.0)
	_tapia(Vector2(1063.2, 276.8), Vector2(1062.7, 285.9), 1.9, false, "bloque", 5.0)
	_tapia(Vector2(1062.7, 286.0), Vector2(1084.3, 289.3), 1.9, false, "bloque", 5.4)
	_tapia(Vector2(1079.6, 250.9), Vector2(1087.4, 250.3), 2.0, false, "bloque_claro", 5.0)
	_tapia(Vector2(1094.6, 251.3), Vector2(1097.9, 251.7), 2.0, false, "bloque_claro", 5.0)
	_tapia(Vector2(1097.9, 251.8), Vector2(1091.7, 289.9), 2.0, false, "bloque", 5.6)
	_matas([[Vector2(1062.4, 277.2), Vector2(1062.1, 285.8), 0.7], [Vector2(1063.0, 287.0), Vector2(1084.0, 290.3), 0.9], [Vector2(1066.8, 258.4), Vector2(1064.1, 270.0), 0.8]], 1062)
