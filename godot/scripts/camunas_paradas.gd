extends "res://scripts/obra.gd"
## The bus shelters of Camuñas (the user, 12 Dec 2026, with two Street View pictures and a plan: «tengo las paradas
## que sí que existen: dos en calle Veracruz, antes y después del cruce ... Y creo que podríamos poner una tercera aquí
## en el aparcamiento enfrente de la casa en CM-400 cerca de Calle Horno y Calle Magallanes. Y que sea aquí donde te
## deja el autobús: más en el centro del pueblo y cerca del espectáculo de los Pecados y las iglesias»).
##
## What one is: the game's own bus shelter, "la blanca y azul" of the old school and of the cemetery's gate (colegio.gd
## _shelter, cementerio.gd _bus_shelter: the same pieces and measures), not the real ones of render with their tall
## blue panel that were built first (the user, 12 Dec 2026: «Podrías usar el modelo de parada que ya tenemos en
## Matritellus, así lo hacemos más homogéneo»). A white roof and fascia with «La Mancha» in blue, blue posts, a white
## back with its notices, scribbles and the Roster poster askew, a white screen at each end, a blue bench.
##
## Where: the two real ones where OpenStreetMap has them, on the Calle Veracruz (the CM-400) either side of the mouth
## of the Calle Emilio Martín Benito -- "veracruz_n" in the lay-by on the north-east side, "veracruz_s" across the road
## and a little farther out of town; and the new one, "cruce", against the front of the corner house on the east side
## of the same road, a few metres before it meets Horno, Magallanes and the Avenida: there the bus sets you down.
## Each is a node of this script; `stops` (static) is what viaje.gd reads: where you stand before it and which way
## you look then.

const POSTER := "res://assets/chinos/poster_roster.png"         # (the user's poster, as on the old school's shelter: colegio.gd)
const LONG := 4.4                   # along the pavement: its roof
const DEEP_IN := 1.65               # from its back to the edge of its roof
const ROAD := "Calle Veracruz"
# [id, a point by it on the map, which side of the road looking out of town (north-west): +1 its right (north-east)]
const WHERE := [["cruce", Vector2(287.8, 18.3), 1.0], ["veracruz_n", Vector2(248.1, -44.9), 1.0], ["veracruz_s", Vector2(224.1, -43.3), -1.0]]
const ARRIVE := "cruce"             # where the bus from Madridejos sets you down

static var stops: Array = []        # {id, p (where you stand before it), h (the way you look: at the road), at (its middle)}

var id := ""
var front := Vector2.ZERO           # the way it looks, on the map: at the road
var stand := Vector2.ZERO

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cartel":           # the poster in the shelter: printed paper, bright in the shade too (colegio.gd's)
			var pm := StandardMaterial3D.new()
			pm.albedo_texture = Parts.texture(POSTER)
			pm.roughness = 1.0
			m = _glow(pm, 0.3)
		_:
			return super(key)
	_mats[key] = m
	return m

## the nearest stretch of the road to `near`: [the point on its middle, the way it runs, half its asphalt]; [] if the
## town has no such road
static func _road_by(near: Vector2) -> Array:
	var best := 1e12
	var out: Array = []
	for s in MapData.segs:
		if String(s.road.get("n", "")) != ROAD:
			continue
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(near, s.a, s.b)
		var d: float = q.distance_squared_to(near)
		if d < best:
			best = d
			out = [q, (s.b - s.a).normalized(), MapData.fitted_hw(s)]
	return out

## every shelter of the town, built and handed to the world; the ones built
static func build_all(world) -> Array:
	stops = []
	var made: Array = []
	for w in WHERE:
		var rd: Array = _road_by(w[1])
		if rd.is_empty():
			continue
		var one = (load("res://scripts/camunas_paradas.gd") as Script).new()
		if one.build_one(world, String(w[0]), w[1], rd):
			made.append(one)
		else:
			one.free()
	return made

func build_one(world, which: String, near: Vector2, rd: Array) -> bool:
	W = world
	id = which
	# where the map has it; and if that is in the mouth of a side street (the real one stands in a lay-by the map does
	# not draw), along the road a metre at a time, either way, until it and whoever waits at it are off every asphalt
	var fit: Array = []
	for k in range(31):
		var shift: float = float((k + 1) / 2) * (1.0 if k % 2 == 1 else -1.0)
		var by: Vector2 = near + (rd[1] as Vector2) * shift
		var f: Array = _fit(by, _road_by(by))
		if f.is_empty():
			continue
		if fit.is_empty():
			fit = f                              # (the map's own spot, if none is clear)
		if _clear(f[0], f[1]):
			fit = f
			break
	if fit.is_empty():
		return false
	var at: Vector2 = fit[0]                     # the middle of its back wall's outer face
	front = fit[1]                               # (it looks back at the road)
	var along := Vector2(front.y, -front.x)      # +x of its frame: to the right as you look at it from the road
	level = -99.0                                # (on the highest of the ground under its four posts, as the school's)
	for c: Vector2 in [Vector2(-2.0, 0.0), Vector2(2.0, 0.0), Vector2(-2.0, 1.45), Vector2(2.0, 1.45)]:
		level = maxf(level, MapData.height(at + along * c.x + front * c.y))
	level += 0.06
	transform = Transform3D(Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(front.x, 0, front.y)), Vector3(at.x, level, at.y))
	name = "parada_" + id
	W.add_child(self)
	_shelter()
	_commit()
	var hl := LONG / 2.0
	solid(Vector3(0.0, 1.2, 0.0), Vector3(4.0, 2.6, 0.14))                         # its back,
	solid(Vector3(0.97, 0.25, 0.32), Vector3(1.8, 0.9, 0.4))                       # its bench
	for x: float in [-1.97, 1.97]:                                                 # and its front posts
		solid(Vector3(x, 1.2, 1.41), Vector3(0.14, 2.6, 0.14))
	var ring := PackedVector2Array([spot(-hl, 0.0), spot(hl, 0.0), spot(hl, DEEP_IN), spot(-hl, DEEP_IN)])
	for c in ring:
		yard.append(c)
	MapData.keep_walk_clear(ring)
	stand = spot(-0.9, DEEP_IN + 0.3)            # (before its open half, clear of the bench, a step out from the edge of its roof: on the pavement, off the asphalt)
	stops.append({"id": id, "p": stand, "h": atan2(front.x, front.y), "at": spot(0.0, DEEP_IN * 0.5), "node": self})
	return true

## where a shelter by `near` would stand on the side of the road it is on: [the middle of its back, the way it looks]
static func _fit(near: Vector2, rd: Array) -> Array:
	if rd.is_empty():
		return []
	var mid: Vector2 = rd[0]
	var to_it: Vector2 = near - mid
	if to_it.length() < 0.5:
		return []
	var u: Vector2 = rd[1]
	var n := Vector2(-u.y, u.x)
	if n.dot(to_it) < 0.0:
		n = -n
	# its back as far from the road as `near` says, but never into a wall behind it nor nearer the asphalt than a step
	var off: float = maxf(to_it.dot(n), float(rd[2]) + 1.1 + DEEP_IN)
	var at: Vector2 = mid + n * off
	for k in range(12):                          # (a house front behind it: it stands against it, not in it)
		if MapData.room_at(at - n * 0.2) > 0.18 or off < float(rd[2]) + 0.9 + DEEP_IN:
			break
		off -= 0.15
		at = mid + n * off
	return [at, -n]

## its four corners and where you wait at it, every one off the asphalt of the nearest street, whichever it is
static func _clear(at: Vector2, face: Vector2) -> bool:
	var along := Vector2(face.y, -face.x)
	var hl := LONG / 2.0
	for c: Vector2 in [Vector2(-hl, 0.0), Vector2(hl, 0.0), Vector2(hl, DEEP_IN), Vector2(-hl, DEEP_IN), Vector2(-0.9, DEEP_IN + 0.3)]:
		var q: Vector2 = at + along * c.x + face * c.y
		var r: Dictionary = MapData.nearest_road(q)
		if r.is_empty() or (q - (r["p"] as Vector2)).length() - float(r["seg"].hw) < 0.3:
			return false
	return true

## The old school's shelter, piece by piece (colegio.gd _shelter), in this node's frame: the middle of its back at the
## origin, its front to +z
func _shelter() -> void:
	home()
	var blue := 0x1f3f9a
	var white := 0xf1f0ea
	for x: float in [-1.97, 1.97]:
		box(x - 0.04, -0.7, 1.37, 0.08, 3.1, 0.08, blue)                              # its posts: the two at the front, the two at the back
		box(x - 0.035, -0.7, 0.0, 0.07, 3.0, 0.07, blue)
	box(-2.2, 2.4, -0.15, 4.4, 0.07, 1.78, white)                                   # the roof and its fascia
	box(-2.22, 2.18, 1.57, 4.44, 0.36, 0.06, white)
	for x: float in [-2.22, 2.16]:
		box(x, 2.18, -0.15, 0.06, 0.36, 1.72, white)
	box(-2.22, 2.18, -0.15, 4.44, 0.36, 0.05, white)
	var lm := _text("La Mancha", Vector3(0.0, 2.36, 1.635), 64, blue, 0.004)
	lm.outline_size = 12
	lm.outline_modulate = Parts.col(blue)
	box(-1.93, 0.32, 0.02, 3.86, 1.84, 0.03, white)                                 # the back
	box(-1.955, 0.32, 0.05, 0.03, 1.84, 0.78, white)                                # the screens at its ends
	box(1.925, 0.32, 0.05, 0.03, 1.84, 0.42, white)
	for y: float in [0.62, 1.02]:                   # the rails of the long screen
		box(-2.0, y, 0.83, 0.05, 0.05, 0.55, blue)
	box(-2.0, 0.62, 0.83, 0.05, 0.45, 0.05, blue)
	box(-1.5, 1.72, 0.052, 0.2, 0.3, 0.004, 0xdfe6ee)                               # two notices stuck on it
	box(-1.46, 1.84, 0.057, 0.12, 0.1, 0.003, 0x3a6ab0)
	box(-0.82, 1.5, 0.052, 0.3, 0.42, 0.004, 0xe6dcd8)
	box(-0.79, 1.68, 0.057, 0.24, 0.1, 0.003, 0xb8322e)
	box(-0.79, 1.56, 0.057, 0.24, 0.05, 0.003, 0x4a4a52)
	for q in [[-0.5, 1.2, -0.1, 1.32], [-0.1, 1.32, 0.2, 1.22], [-0.45, 1.08, 0.15, 1.12], [-1.3, 0.95, -0.9, 1.05], [-1.25, 0.82, -0.95, 0.8],
			[1.2, 1.7, 1.55, 1.78], [1.25, 1.02, 1.6, 0.94], [0.15, 1.75, 0.4, 1.9], [0.4, 1.9, 0.55, 1.74], [-0.2, 0.7, 0.3, 0.74]]:      # what has been scribbled on it
		bar(Vector3(q[0], q[1], 0.055), Vector3(q[2], q[3], 0.055), 0.004, 0.016, 0x7a808c)
	if Parts.texture(POSTER) != null:               # the poster, stuck on the back askew with two bits of tape
		var inner := _xf
		_xf = inner * Transform3D(Basis(Vector3(0, 0, 1), 0.16), Vector3(0.8, 1.36, 0.058))
		var pw := 0.46
		var ph: float = pw * 414.0 / 314.0
		quad(Vector3(-pw / 2.0, -ph / 2.0, 0), Vector3(pw / 2.0, -ph / 2.0, 0), Vector3(pw / 2.0, ph / 2.0, 0), Vector3(-pw / 2.0, ph / 2.0, 0), "cartel", Vector3(0, 0, 1),
			[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
		for sx: float in [-1.0, 1.0]:
			tbox(Transform3D(Basis(Vector3(0, 0, 1), sx * 0.6).scaled_local(Vector3(0.09, 0.028, 0.002)), Vector3(sx * (pw / 2.0 - 0.012), ph / 2.0 - 0.006, 0.002)), 0xe6dfc4)
		_xf = inner
	box(0.1, 0.42, 0.14, 1.75, 0.05, 0.36, blue)                                    # the bench, on its two legs
	for x: float in [0.32, 1.6]:
		box(x, -0.7, 0.28, 0.05, 1.12, 0.05, blue)
	seat(0.975, 0.47, 0.32, 0.8)
