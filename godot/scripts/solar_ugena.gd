extends "res://scripts/rosa_sur.gd"
## The empty plot between the Calle de Tembleque and the Calle de Ugena (second tour with Street View, sixth place; the user,
## 28 Dec 2026: «Sigue con lo siguiente para la 0.7.1»). It is bare in the real town too, but not featureless. From Street
## View (November 2024):
##   the earth     bare and orange, with a bank of about 80 cm over the pavement of Ugena
##   what is left  three old farm implements gone to rust, dry bushes, a white stone, broken concrete at the point
##   the street    tiled pavement along Tembleque, a concrete post on it, two wooden ones along Ugena
## The brick wall of the north, its pole and the houses are of tembleque_norte.gd.

const J_TE := Vector2(-262.6, -462.6)         # Tembleque's middle, from here north...
const E_TE := Vector2(0.43005, -0.90281)
const N_TE := Vector2(-0.90281, -0.43005)     # ...and out of it, to the plot
const K_UG := Vector2(-264.4, -458.7)         # Ugena's, from here north-west
const E_UG := Vector2(-0.66369, -0.74801)
const N_UG := Vector2(0.74801, -0.66369)
const WOOD_STATIONS := [12.4, 31.8]
const CONCRETE_STATION := 13.4
const LOMO := [9.5, 50.0]                     # the bank, along Ugena
## across it: how far from the street's middle, how high
const PERFIL := [[5.3, -0.07], [5.95, 0.27], [6.95, 0.7], [8.0, 0.8], [12.0, 0.42], [18.0, -0.08]]
const APEROS := [[-280.0, -496.3, 0.5, "vertedera"], [-275.4, -492.5, -0.35, "cultivador"], [-286.5, -508.0, 0.55, "grada_discos"]]
const MATAS_S := [[-289.2, -502.4, 1.25], [-283.6, -495.2, 0.95], [-278.6, -505.6, 0.8], [-258.6, -496.6, 0.75], [-270.5, -499.5, 0.6]]

var stock: Array = []                 # (the self-test) [where, how wide]
var lomo: Array = []                  # the bank's triangles
var cumbre := 0.0                     # ...and its highest point over the ground
var postes: Array = []

## `s` along Tembleque from the corner, `d` from its middle; the same of Ugena
static func te(s: float, d: float) -> Vector2:
	return J_TE + E_TE * s + N_TE * d
static func ug(u: float, d: float) -> Vector2:
	return K_UG + E_UG * u + N_UG * d
## the plot, inside its pavements
static func solar() -> Array:
	return [te(4.4, 5.5), te(34.0, 5.5), Vector2(-272.4, -506.4), Vector2(-277.4, -509.6), Vector2(-281.0, -510.0), Vector2(-288.7, -514.2), Vector2(-295.6, -501.4), ug(50.0, 5.5), ug(9.5, 5.5)]

func levanta(world) -> void:
	W = world
	parte = "solar_ugena"
	name = "SolarUgena"
	what = "the empty plot of Tembleque and Ugena"
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	_mats["losas"] = W._tmat(0xe2d8c6, "pavement", 1.6)
	_mats["tierra_s"] = W._tmat(0xb78255, "tierra", 3.4)
	_mats["talud"] = W._tmat(0xa8724a, "tierra", 2.3)
	var ring := ccw(solar())
	W.street_plots.append({"id": "solar_ugena", "cleared": ring})
	_no_furniture(ccw(solar()))
	_anden(PackedVector2Array([te(4.4, 5.4), te(34.3, 5.4), te(34.3, 3.49), te(4.4, 3.26)]), ALZA, "losas")      # (its kerb on the asphalt's own edge, which is painted short of the street's 3.75 here)
	_lay([te(4.4, 5.4), te(34.0, 5.4), Vector2(-272.4, -506.7), Vector2(-277.5, -509.9), Vector2(-281.0, -510.4), Vector2(-288.8, -514.6), Vector2(-296.0, -501.4), ug(50.0, 5.33), ug(8.6, 5.33)], "tierra_s", 0.02)
	_lomo()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_postes()
	for q: Array in APEROS:
		_apero(Vector2(q[0], q[1]), q[2], q[3])
	_suelto()
	home()
	_commit()

# ---------------- the bank ----------------
## a point of it: the row along, the row across
func _punto(i: int, j: int, n: int) -> Vector3:
	var u := lerpf(LOMO[0], LOMO[1], float(i) / n)
	var k := smoothstep(9.5, 16.0, u) * (1.0 - 0.75 * smoothstep(43.0, 50.0, u))
	var wide := clampf(((0.921 * u - 5.95) / 0.39 - 5.5) / 12.5, 0.1, 1.0)      # (by the point, Tembleque's pavement is near)
	k *= (1.0 + 0.07 * sin(u * 1.7) + 0.04 * sin(u * 3.9 + 1.0)) * wide        # (lower there too: it is climbed on foot, 45 degrees at most)
	var d: float = 5.3 + (float(PERFIL[j][0]) - 5.3) * wide
	if j in [1, 2]:
		d += 0.07 * wide * sin(u * 2.3 + j)
	var up: float = PERFIL[j][1]
	var p := ug(u, d)
	return MapData.at(p, up * k if up > 0.0 else up)

func _lomo() -> void:
	home()
	pieces += 1
	var n := 20
	var faces := PackedVector3Array()
	for i in n:
		for j in PERFIL.size() - 1:
			var a := _punto(i, j, n)
			var b := _punto(i + 1, j, n)
			var c := _punto(i + 1, j + 1, n)
			var d := _punto(i, j + 1, n)
			for t: Array in [[a, b, c], [a, c, d]]:
				_ladera(t[0], t[1], t[2], "talud" if j < 2 else "tierra_s")
				faces.append_array(PackedVector3Array(t))
				_pisable(t)
				lomo.append(t)
	for i in n + 1:
		var top := _punto(i, 3, n)
		cumbre = maxf(cumbre, top.y - _h(Vector2(top.x, top.z)))
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)

func _ladera(a: Vector3, b: Vector3, c: Vector3, key: String) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.y < 0.0:
		n = -n
	tri(a, b, c, key, n, [Vector2(a.x, a.z) / 3.0, Vector2(b.x, b.z) / 3.0, Vector2(c.x, c.z) / 3.0] if _con_uv(key) else null)

## people stand on it: the triangle's plane, or the ground where that is higher
func _pisable(t: Array) -> void:
	var a := Vector2(t[0].x, t[0].z)
	var b := Vector2(t[1].x, t[1].z)
	var c := Vector2(t[2].x, t[2].z)
	var v1 := b - a
	var v2 := c - a
	var det := v1.cross(v2)
	if absf(det) < 0.0001:
		return
	var hb: float = t[1].y - t[0].y
	var hc: float = t[2].y - t[0].y
	var grad := Vector2(hb * v2.y - hc * v1.y, v1.x * hc - v2.x * hb) / det
	var o := (a + b + c) / 3.0
	var top: float = float(t[0].y) + grad.dot(o - a)
	var r2 := maxf(o.distance_squared_to(a), maxf(o.distance_squared_to(b), o.distance_squared_to(c)))
	MapData.decks.append({"o": o, "poly": PackedVector2Array([a, b, c]), "r2": r2 + 1.0, "top": top, "grad": grad, "solar_ugena": true,
		"pisa": func(d: Dictionary, p: Vector2) -> float: return maxf(MapData.height(p), float(d["top"]) + (p - (d["o"] as Vector2)).dot(d["grad"]))})

## the earth's height there, bank and all
func _alto(p: Vector2) -> float:
	return MapData.foot(p)

# ---------------- the posts ----------------
func _postes() -> void:
	home()
	var tops: Array = []
	for u: float in WOOD_STATIONS:              # two of wood, by Ugena
		var p := ug(u, 5.2)
		drum(MapData.at(p, -0.4), 0.13, 0.09, 7.5, 0x6b5240, 8)
		solid(MapData.at(p, 3.4), Vector3(0.24, 7.2, 0.24))
		tops.append(MapData.at(p, 6.9))
		postes.append(p)
	var q := te(CONCRETE_STATION, 4.35)                    # one of concrete, on Tembleque's pavement, with its hollows
	var y := _h(q)
	_xf = Transform3D(Basis(Vector3.UP, atan2(N_TE.x, N_TE.y)), Vector3(q.x, y, q.y))
	box(-0.13, -0.3, -0.1, 0.26, 7.9, 0.2, 0xaaa498)
	for k in 8:
		for s: float in [-0.106, 0.1]:
			box(-0.055, 0.75 + k * 0.84, s, 0.11, 0.5, 0.006, 0x7f7a70)
	box(-0.16, 7.2, -0.13, 0.32, 0.07, 0.26, 0x55595c)
	home()
	solid(Vector3(q.x, y + 3.7, q.y), Vector3(0.28, 7.6, 0.28))
	postes.append(q)
	tops.append(Vector3(q.x, y + 7.25, q.y))
	for e: Array in [[tops[1], tops[0]], [tops[0], tops[2]]]:
		var prev: Vector3 = e[0]
		for k in range(1, 8):
			var t := k / 7.0
			var next: Vector3 = (e[0] as Vector3).lerp(e[1], t) - Vector3.UP * 1.8 * t * (1.0 - t)
			bar(prev, next, 0.03, 0.03, 0x232326)
			prev = next

# ---------------- the old implements ----------------
const OXIDO := 0x6e4630
const OXIDO2 := 0x54382b
const NARANJA := 0xc9622e

func _apero(p: Vector2, turn: float, kind: String) -> void:
	home()
	_xf = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, _alto(p) - 0.02, p.y))
	var size := Vector3(2.2, 0.9, 1.1)
	match kind:
		"vertedera":                            # a reversible plough: the beam, its curved boards up and down, the hitch, a wheel
			bar(Vector3(-1.2, 0.62, 0.0), Vector3(1.15, 0.66, 0.0), 0.13, 0.13, OXIDO2)
			for k in 3:
				var x := -0.85 + k * 0.72
				for s: float in [1.0, -1.0]:
					var mid := 0.62
					bar(Vector3(x, mid, 0.0), Vector3(x + 0.1, mid - 0.5 * s, 0.05 * s), 0.09, 0.06, OXIDO2)
					for g in 3:                      # the board, in three bent leaves
						var x0 := x - 0.18 + g * 0.2
						var z0 := 0.06 + 0.1 * g * g * 0.5
						var z1 := 0.06 + 0.1 * (g + 1) * (g + 1) * 0.5
						var lo := mid - 0.6 * s
						var hi := mid - 0.2 * s
						for back: float in [1.0, -1.0]:
							quad(Vector3(x0, lo, z0), Vector3(x0 + 0.2, lo + 0.03 * s, z1), Vector3(x0 + 0.17, hi, z1 + 0.1), Vector3(x0 - 0.02, hi, z0 + 0.05), OXIDO if g % 2 else 0x7a4e35, Vector3(0.2 * back, 0, back).normalized())
			for a: Array in [[-0.36, 0.5], [0.36, 0.5], [0.0, 1.12]]:
				bar(Vector3(1.1, 0.66, 0.0), Vector3(1.4, a[1], a[0]), 0.07, 0.07, OXIDO2)
			_rueda(Vector3(-1.15, 0.33, -0.5), 0.33, 12)
			bar(Vector3(-1.1, 0.62, 0.0), Vector3(-1.15, 0.33, -0.46), 0.06, 0.06, OXIDO2)
			size = Vector3(2.6, 1.15, 1.0)
		"cultivador":                           # tines bent every way on a crooked frame
			for z: float in [-0.42, 0.42]:
				bar(Vector3(-0.95, 0.42, z), Vector3(0.95, 0.52, z), 0.07, 0.07, OXIDO2)
			for x: float in [-0.95, 0.0, 0.95]:
				bar(Vector3(x, 0.47, -0.42), Vector3(x, 0.47, 0.42), 0.07, 0.07, OXIDO)
			for k in 9:
				var x := -0.9 + (k % 5) * 0.44
				var z := -0.42 if k < 5 else 0.42
				var way := 0.16 * sin(k * 2.1)
				bar(Vector3(x, 0.47, z), Vector3(x - 0.22, 0.62, z + way), 0.035, 0.05, OXIDO)
				bar(Vector3(x - 0.22, 0.62, z + way), Vector3(x - 0.3, 0.34, z + way), 0.035, 0.05, OXIDO)
				bar(Vector3(x - 0.3, 0.34, z + way), Vector3(x - 0.08, 0.03, z + way), 0.035, 0.05, OXIDO)
			bar(Vector3(0.95, 0.5, 0.0), Vector3(1.55, 0.72, 0.1), 0.06, 0.06, OXIDO2)
			size = Vector3(2.2, 0.7, 1.1)
		"grada_discos":                         # the disc harrow, what is left of its orange paint
			for z: float in [-0.5, 0.5]:
				bar(Vector3(-1.35, 0.52, z), Vector3(1.35, 0.52, z), 0.1, 0.1, NARANJA)
			for x: float in [-1.35, -0.45, 0.45, 1.35]:
				bar(Vector3(x, 0.54, -0.5), Vector3(x, 0.54, 0.5), 0.09, 0.09, NARANJA)
			for s: float in [-1.0, 1.0]:
				bar(Vector3(-1.3, 0.26, 0.5 * s), Vector3(1.3, 0.26, 0.5 * s), 0.04, 0.04, OXIDO2)
				for k in 8:
					var x := -1.2 + k * 0.34
					bar(Vector3(x - 0.012, 0.26, 0.5 * s), Vector3(x + 0.012, 0.26, 0.5 * s), 0.5, 0.5, OXIDO, 0.4)
			bar(Vector3(1.35, 0.54, 0.0), Vector3(2.1, 0.4, 0.0), 0.08, 0.08, NARANJA)
			size = Vector3(2.8, 0.62, 1.3)
	solid(_xf * Vector3(0, size.y / 2.0, 0), size, turn)
	stock.append([p, 1.2])
	home()

func _rueda(c: Vector3, r: float, n: int) -> void:
	for k in n:
		var a := TAU * k / n
		var b := TAU * (k + 1) / n
		bar(c + Vector3(cos(a), sin(a), 0) * r, c + Vector3(cos(b), sin(b), 0) * r, 0.05, 0.05, OXIDO)
		if k % 3 == 0:
			bar(c, c + Vector3(cos(a), sin(a), 0) * r, 0.03, 0.03, OXIDO2)

# ---------------- loose things ----------------
func _suelto() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 295
	for q: Array in MATAS_S:
		_broza(Vector2(q[0], q[1]), q[2], rng)
	# the broken concrete at the point
	for k in 17:
		var p := te(4.9 + rng.randf() * 2.6, 5.85 + rng.randf() * 1.5)
		var s := rng.randf_range(0.14, 0.42)
		_xf = Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.35, 0.35)), Vector3(p.x, _alto(p) + s * 0.12, p.y))
		cbox(Vector3.ZERO, Vector3(s * 1.4, s * 0.55, s), [0xb9b4a9, 0xa8a397, 0xc4bfb4][k % 3])
	# a white stone, and a scatter of small ones
	var w := Vector2(-264.6, -494.5)
	_xf = Transform3D(Basis(Vector3.UP, 0.6), Vector3(w.x, _alto(w), w.y))
	box(-0.28, -0.05, -0.2, 0.56, 0.15, 0.4, 0xe9e6de)
	box(-0.05, 0.1, -0.1, 0.18, 0.3, 0.16, 0xe2dfd6)
	var ring := PackedVector2Array(solar())
	var box2 := Rect2(ring[0], Vector2.ZERO)
	for p in ring:
		box2 = box2.expand(p)
	var stones := 0
	var tufts := 0
	for k in 420:
		var p := box2.position + Vector2(rng.randf(), rng.randf()) * box2.size
		if not Geometry2D.is_point_in_polygon(p, ring) or (stones >= 46 and tufts >= 60):
			continue
		if stones < 46:
			var s := rng.randf_range(0.05, 0.13)
			_xf = Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, _alto(p), p.y))
			cbox(Vector3.ZERO, Vector3(s * 1.5, s, s), [0xa98b6b, 0xb9a488, 0x8f7558][k % 3])
			stones += 1
		else:
			_xf = Transform3D(Basis(), Vector3(p.x, _alto(p), p.y))
			_mata_s(rng.randf_range(0.12, 0.3), rng, 5)
			tufts += 1
	home()

## blades round a point of the frame, dry
func _mata_s(tall: float, rng: RandomNumberGenerator, n: int, wide := 0.12, brown := false) -> void:
	pieces += 1
	for i in n:
		var t := rng.randf() * TAU
		var d := Vector3(cos(t), 0.0, sin(t))
		var o := d * wide * rng.randf()
		var w := Vector3(-d.z, 0.0, d.x) * (0.03 if brown else 0.018)
		var tip := o + d * tall * rng.randf_range(0.2, 0.8) + Vector3.UP * tall * rng.randf_range(0.6, 1.0)
		var hex: int = [0xa8985a, 0x9a8350, 0xb59a58, 0x857044][rng.randi() % 4] if not brown else [0x6e5a38, 0x7f6842, 0x5d4c31, 0x8c7448][rng.randi() % 4]
		for s: float in [1.0, -1.0]:
			tri(o - w, o + w, tip, hex, (d * s + Vector3.UP * 0.4).normalized())

## a dry bush: a tangle as wide as `r`
func _broza(p: Vector2, r: float, rng: RandomNumberGenerator) -> void:
	for k in int(34 + 26 * r):
		var t := rng.randf() * TAU
		var q := p + Vector2(cos(t), sin(t)) * r * sqrt(rng.randf())
		var high := 0.7 * r * (1.15 - p.distance_to(q) / r * 0.75)
		_xf = Transform3D(Basis(), Vector3(q.x, _alto(q) - 0.02, q.y))
		_mata_s(high, rng, 8, 0.34 * r, true)
	stock.append([p, r])
	home()
