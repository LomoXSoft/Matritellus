extends "res://scripts/real_entrada.gd"
## The pavements of the Calle del Teniente Infante between the Calle Real and Ramón y Cajal: the last of the seventeen
## places of the tour with Street View (the user, 25 Dec 2026: «Puedes continuar mientras tanto?»). In the pictures
## (November 2024) both are chequered, behind a kerb painted yellow, with a slim iron bollard every four metres. The
## game's street is 5.5 m from wall to wall there, and its middle lies nearer the north side: the kerbs go where the
## street's own fitted width ends (MapData.fitted_hw, 2.2 m from the middle), so nothing of the carriageway is taken, and
## that leaves 0.8 to 2 m of pavement on the south side, where the bollards are, and 0.2 to 0.6 on the north, where
## there is no room for any.
## The floor is the town's own paving (aspecto.gd), its kerb and its bollards real_entrada.gd's, whose tools these are.

const FROM := Vector2(-87.4, 102.9)       # the street's middle, at the Calle Real...
const TO := Vector2(-151.1, 111.1)        # ...and by Ramón y Cajal
const HALF := 2.2
## [along the middle from FROM, out from it (+ south, - north)]: the kerb's outer edge, the pavement on its left, and then
## the foot of the fronts, back to where it began, 5 cm into them. (The bank's house, up to 36.8 m: its upper floors stand
## 97 cm out over the pavement and the map has them, not the ground floor behind; laid up to the map's line, a strip of
## asphalt was seen along the wall -- the user, 25 Dec 2026: «como una linea de asfalto encima».)
const SUR := [[5.5, 4.27], [5.5, HALF], [63.5, HALF], [63.5, 3.83]]
const SUR_MURO := [[57.52, 3.87], [48.81, 3.94], [48.1, 3.95], [48.07, 3.19], [38.72, 3.29], [38.72, 4.04], [36.81, 4.04], [5.7, 4.3]]
const NORTE := [[63.5, -2.8], [63.5, -HALF], [9.0, -HALF], [9.0, -2.45]]
const NORTE_MURO := [[20.24, -2.45], [29.2, -2.45], [29.6, -2.6], [41.56, -2.65], [56.83, -2.77]]
const BOLARDOS := [7.4, 10.9, 15.0, 19.0, 23.0, 28.0, 32.0, 36.8, 40.2, 44.8, 48.6, 52.5, 57.3, 61.6]
const PUERTAS := [[11.75, 14.05], [24.75, 26.2], [34.25, 35.8], [41.2, 42.5], [46.2, 47.6], [53.8, 56.8], [57.9, 59.1]]      # (the bank's, the copy shop's, the energy office's, the lottery's, the arch, the garage, the corner's: left clear)
const DENTRO := 0.3                       # from the kerb's edge to a bollard's middle

## a centimetre over the town's own raised pavements (aceras_esquinas.gd, 2.8 cm), which reach under it by the garage
func _base(_q: Vector2) -> float:
	return 0.04

var aceras: Array = []                    # the two pavements, on the map
var bordillos: Array = []                 # their kerbs' outer edges

static func en(s: float, d: float) -> Vector2:
	var u := (TO - FROM).normalized()
	return FROM + u * s + Vector2(u.y, -u.x) * d

func _material(key) -> Material:
	if key is String and key == "acera" and not _mats.has(key):
		_mats[key] = W.AspectoS.paving(W._tmat(0xdcd5c8, "pavement", 2.0))
	return super(key)

func build(world) -> bool:
	W = world
	level = MapData.height(MID)
	transform = Transform3D(Basis.IDENTITY, Vector3(MID.x, level, MID.y))
	name = "TinfBolardos"
	W.add_child(self)
	_ramp = PackedVector2Array([Vector2(0, 0), Vector2(0.1, 0), Vector2(0.1, 0.1)])      # (there is no ramp here: far from everything)
	for lado: Array in [[SUR, SUR_MURO], [NORTE, NORTE_MURO]]:
		kerb = PackedVector2Array()
		for q: Array in lado[0]:
			kerb.append(en(q[0], q[1]))
		var ground := kerb.duplicate()
		for q: Array in lado[1]:
			ground.append(en(q[0], q[1]))
		ground = _ccw(ground)
		bordillos.append(kerb)
		aceras.append(ground)
		_put(ground, 0, "acera")
		_kerb()
		for i in range(ground.size()):
			var b: Vector2 = ground[(i + 1) % ground.size()]
			area += (ground[i].x * b.y - b.x * ground[i].y) / 2.0
	for s in range(5, 64):                   # (nothing at random on them, nor a car parked: a metre at a time, for the street slants)
		for lado: Array in [[2.0, 4.3], [-2.8, -2.0]]:
			var box := Rect2(en(s, lado[0]), Vector2.ZERO)
			for q: Vector2 in [en(s + 1.0, lado[0]), en(s, lado[1]), en(s + 1.0, lado[1])]:
				box = box.expand(q)
			W.sin_muebles.append(box)
	for s: float in BOLARDOS:
		bollards.append(en(s, HALF + DENTRO))
		W.extra_props.append(["bollard", bollards[-1], 0.0, 1])
	# (a neighbour is 38 cm in radius and would brush them on the line they all walk: it bends round this strip)
	MapData.keep_walk_clear(PackedVector2Array([en(BOLARDOS[0] - 0.5, HALF + DENTRO - 0.08), en(BOLARDOS[-1] + 0.5, HALF + DENTRO - 0.08), en(BOLARDOS[-1] + 0.5, HALF + DENTRO + 0.08), en(BOLARDOS[0] - 0.5, HALF + DENTRO + 0.08)]))
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			MapData.slabs_add(c.mesh, transform * c.transform)
	return true
