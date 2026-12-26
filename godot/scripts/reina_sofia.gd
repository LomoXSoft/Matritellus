extends "res://scripts/frentes_n4.gd"
## The Avenida de la Reina Sofía, from Ramón y Cajal to the Arroyuelo Bajo (second tour with Street View; the user, 26 Dec
## 2026: «Si»). The houses were right and the street was bare. From Street View (November 2024) and the IGN's aerial
## photo, where every crown can be told: thirteen round clipped trees in their squares of brick on both pavements, the
## dashed bays along both kerbs with the neighbours' cars, the four recycling bins before the brick wall, and the
## painted wedge where the street forks. The street is one-way: its broken middle line is taken away (world.gd).
## The game's street is some 2 m narrower than the real one: the trunks stand 1.38 m and more out from the asphalt, clear
## of the walkers' line, and the crowns by the houses are cut to the room there is.

## the middle of the street, westwards (as the map has it)
const EJE_R := [Vector2(-151.2, 268.5), Vector2(-176.0, 257.3), Vector2(-240.5, 230.6), Vector2(-245.4, 228.5), Vector2(-264.1, 219.7)]
const MEDIA := 3.75
## [along, out (+ the north pavement, - the south one), how wide the crown is]. Three of the south side stand a metre or
## so from where they do, so as not to be before a door: by the bar, by the house next to it and by the red brick one
const COPAS := [[38.3, 5.15, 2.6], [45.1, 5.15, 2.7], [51.6, 5.15, 4.0], [58.9, 5.15, 4.6], [74.0, 5.15, 3.0], [81.8, 5.15, 3.8], [87.0, 5.25, 3.6],
	[56.7, -5.15, 3.5], [65.9, -5.15, 3.5], [83.6, -5.17, 3.6], [98.35, -5.3, 4.4]]
## the thirteenth, by the fork, was in the map already: only its square is laid
const COPA_MAPA := Vector2(-235.8, 227.8)
const COPA_CRUCE := [Vector2(-261.1, 233.6), 4.2]          # the last one, past the fork
const CONTENEDORES := [[83.0, 2], [85.1, 3], [87.3, 1], [89.4, 0]]           # [along, colour]
## the rows of bays: [from, to, side], open before the wide gates and the crossings
const FILAS := [[27.0, 53.4, 1], [65.6, 81.8, 1], [90.8, 101.0, 1], [15.0, 50.4, -1], [54.8, 61.0, -1], [64.4, 75.8, -1], [79.2, 98.2, -1]]
const LARGO := 5.0
const HONDO := 1.95                                  # how far the bays come out from the kerb
const COCHES := ["panda", "z15", "cuatrolatas", "z15", "panda", "julietta"]
const RAYA := 0xe6e3d8
const RAYA_UP := 0.02

## `s` metres along the street westwards, `d` out from its middle (+ north, - south)
static func rs(s: float, d := 0.0) -> Vector2:
	var left := s
	for i in range(1, EJE_R.size()):
		var a: Vector2 = EJE_R[i - 1]
		var b: Vector2 = EJE_R[i]
		var ln := a.distance_to(b)
		if left <= ln or i == EJE_R.size() - 1:
			var u := (b - a) / ln
			return a + u * left + Vector2(-u.y, u.x) * d
		left -= ln
	return Vector2.ZERO

static func rumbo_r(s: float) -> Vector2:
	return (rs(s + 0.5) - rs(s - 0.5)).normalized()

## the middle line world.gd draws down the two-lane streets: not on this one
static func sin_raya(p: Vector2) -> bool:
	for i in range(1, EJE_R.size()):
		if Geometry2D.get_closest_point_to_segment(p, EJE_R[i - 1], EJE_R[i]).distance_to(p) < 0.6:
			return true
	return false

var huecos: Array = []                               # the bays: [along (their middle), side]
var cruces: Array = []                               # the crossings of the street (pasos_cebra.gd), kept for the test
var squares: Array = []                              # where the trees' squares lie

func build(world) -> void:
	W = world
	parte = "reina"
	name = "ReinaSofia"
	what = "the Avenida de la Reina Sofía"
	set_meta("weeds_by_ring", true)                  # (matojos.gd: nothing is cleared round it)
	W.add_child(self)
	for i in range(1, EJE_R.size()):
		lane.append([EJE_R[i - 1], EJE_R[i], MEDIA])
	if W.pasos != null:
		for z in W.pasos.crossings:                  # (its own index is emptied when they are painted, before this)
			if z.count > 0 and (z.centre as Vector2).distance_to(rs(60.0)) < 80.0:
				cruces.append(z)
	_plazas()
	_horquilla()
	home()
	for t: Array in COPAS:
		_arbol(rs(t[0], t[1]), t[2], rumbo_r(t[0]))
	_arbol(COPA_CRUCE[0], COPA_CRUCE[1], Vector2.RIGHT)
	_alcorque(COPA_MAPA, rumbo_r(94.0), 0.5)
	home()
	_commit()
	for b: Array in CONTENEDORES:
		var p := rs(b[0], MEDIA - 0.66)
		var to := rs(b[0]) - p
		W.extra_props.append(["container", p, atan2(to.x, to.y), b[1]])
	W.add_trees(trees_put)

func _arbol(p: Vector2, wide: float, along: Vector2) -> void:
	_alcorque(p, along)
	trees_put.append([p.x, p.y, 0, wide / 4.4, p.x])

## the square: a rim of brick and the earth in it, on the pavement
func _alcorque(p: Vector2, along: Vector2, half := 0.55) -> void:
	var n := along.orthogonal()
	# (how high the pavement is beside it, never under it: data/aceras_suelos.json keeps the square itself as a floor, and
	# measured on that it would climb 2 cm every time the file is written)
	var up := 0.03
	for q: Vector2 in [p + along * (half + 0.75), p - along * (half + 0.75)]:
		up = maxf(up, MapData.foot(q) - MapData.height(q))
	for q: Array in [[half, 0xa5563f, 0.012], [half - 0.15, 0x7d6149, 0.022]]:
		var h: float = q[0]
		_lay_map(ccw([p + along * h + n * h, p - along * h + n * h, p - along * h - n * h, p + along * h - n * h]), up + float(q[2]), q[1])
	squares.append(p)

func _franja(a: Vector2, b: Vector2, wide := 0.1) -> void:
	var n := (b - a).normalized().orthogonal() * wide / 2.0
	paved += _lay_map(ccw([a + n, b + n, b - n, a - n]), RAYA_UP, RAYA)

func _libre(s: float, side: int) -> bool:
	for z in cruces:
		if en_paso(z, rs(s, side * 2.8), rumbo_r(s) * LARGO / 2.0):
			return false
	return true

## whether a bay `half` long to each side of `p` comes within half a metre of a crossing
static func en_paso(z, p: Vector2, half: Vector2) -> bool:
	var d: Vector2 = p - z.centre
	return absf(d.dot(z.along)) < float(z.half_length) + 0.5 + absf(half.dot(z.along)) and absf(d.cross(z.along)) < z.span() + 1.0 + absf(half.cross(z.along))

func _plazas() -> void:
	for f: Array in FILAS:
		var side: int = f[2]
		var n := int((float(f[1]) - float(f[0])) / LARGO)
		var s0: float = (float(f[0]) + float(f[1]) - n * LARGO) / 2.0
		var before := false
		for i in n + 1:
			var s := s0 + i * LARGO
			var here := i < n and _libre(s + LARGO / 2.0, side)
			if here:
				huecos.append([s + LARGO / 2.0, side])
				for k: float in [0.9, 2.5, 4.1]:             # the dashes towards the roadway
					_franja(rs(s + k - 0.45, side * (MEDIA - HONDO)), rs(s + k + 0.45, side * (MEDIA - HONDO)))
			if here != before:                               # the line that shuts each end of a row
				_franja(rs(s, side * (MEDIA - HONDO)), rs(s, side * (MEDIA - 0.1)))
			elif here:
				_franja(rs(s, side * (MEDIA - HONDO)), rs(s, side * (MEDIA - HONDO + 0.55)))
			before = here
		if before:
			var e := s0 + n * LARGO
			_franja(rs(e, side * (MEDIA - HONDO)), rs(e, side * (MEDIA - 0.1)))

## the wedge painted between the two arms, hatched
func _horquilla() -> void:
	var tip := Vector2(-250.4, 227.4)
	var a := Vector2(-262.2, 223.85)
	var b := Vector2(-262.2, 225.85)
	_franja(tip, a, 0.12)
	_franja(tip, b, 0.12)
	_franja(a, b, 0.12)
	for k: float in [0.45, 0.62, 0.8]:
		# (cut along the two sides, so as not to stick out of them)
		paved += _lay_map(ccw([tip.lerp(a, k + 0.08), tip.lerp(a, k + 0.12), tip.lerp(b, k - 0.03), tip.lerp(b, k - 0.07)]), RAYA_UP, RAYA)

# ---------------- the cars (frentes_n4.gd looks after them) ----------------
func has_cars() -> bool:
	return true

func makes() -> Array:
	return COCHES

func bays() -> int:
	return huecos.size()

func wanted(hour: float) -> int:
	return mini(7 if hour >= 8.0 and hour < 21.0 else 10, huecos.size() - 3)

## all of them the way the street is driven
func bay(i: int, _kind: String) -> Array:
	var q: Array = huecos[i]
	var u := rumbo_r(q[0])
	return [rs(q[0], float(q[1]) * (MEDIA - 0.98)), atan2(u.x, u.y)]
