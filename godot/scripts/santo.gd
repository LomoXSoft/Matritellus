extends "res://scripts/parcela.gd"
## The Calle del Santo, from the Arroyuelo Medio up to the park of San Sebastián (Street View and the aerial photo,
## November 2024): the row of clipped trees on each pavement and, on the last stretch of the east one, the bed of grass
## and shrubs between its wall and the walk. The walls themselves, from the Travesía up, are the bake's high pavements
## (ACERAS_ALTAS in tools/bake_godot.py, built by aceras_altas.gd); the houses are casas.gd's.

const High := preload("res://scripts/aceras_altas.gd")
const AvenidaNorteS := preload("res://scripts/avenida_norte.gd")
const LINEA := [Vector2(-166.5, -309.9), Vector2(-126.0, -378.2), Vector2(-102.1, -413.5), Vector2(-85.4, -438.7)]
const CERO := 79.41                 # `s` counts from the Travesía (the second point), up the street
const JUNTO := 4.3                  # the trunks, from the middle: by the kerb
# the trees: how far up the street, how wide the crown (metres), as the aerial photo has them; those that would stand
# on a crossing of the game's, a step aside
const OESTE := [Vector2(-56.3, 3.7), Vector2(-45.7, 3.9), Vector2(-37.8, 4.0), Vector2(-25.9, 4.0), Vector2(-14.9, 4.0), Vector2(11.4, 3.6), Vector2(19.8, 3.6), Vector2(30.6, 3.4)]
const ESTE := [Vector2(-68.4, 4.0), Vector2(-57.7, 3.3), Vector2(-51.3, 4.0), Vector2(-39.0, 2.5), Vector2(-26.4, 3.9), Vector2(-7.6, 3.9), Vector2(32.3, 3.4), Vector2(53.2, 3.4), Vector2(62.0, 2.8)]
const ARRIATE := [52.0, 63.6]       # the bed: from, to...
const FONDO := [3.99, 4.9]          # ...and from the coping to the walk
const MATAS := [Vector2(54.9, 0.42), Vector2(55.7, 0.34), Vector2(57.1, 0.62), Vector2(58.6, 0.36), Vector2(60.3, 0.3), Vector2(63.1, 0.36)]

var planted: Array = []
var skipped: Array = []
var bed: Array = []                 # the bed's corners, along the kerb and along the walk (the self-test)

## the spot `s` metres up the street and `d` out from its middle (west is more)
static func punto(s: float, d: float) -> Vector2:
	var left := s + CERO
	for i in LINEA.size() - 1:
		var a: Vector2 = LINEA[i]
		var l := a.distance_to(LINEA[i + 1])
		if left <= l or i == LINEA.size() - 2:
			var u := a.direction_to(LINEA[i + 1])
			return a + u * left + Vector2(u.y, -u.x) * d
		left -= l
	return Vector2.ZERO

static func suelo(p: Vector2) -> float:
	var y := High.top_at(p)
	return MapData.height(p) + 0.04 if is_nan(y) else y

func build(world) -> void:
	W = world
	name = "CalleDelSanto"
	set_meta("landscaped_outdoors", true)
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	home()
	_mats["cesped"] = W._tmat(0x5f9440, "leaf", 1.3)
	_mats["alcorque"] = W._tmat(0x92755c, "tierra", 1.2)
	_mats["canto"] = W._tmat(0xcfc6b2, "asphalt", 2.0)
	_arriate()
	_arboles()
	_commit()
	W.add_trees(planted)

func _en(s: float, d: float, up: float) -> Vector3:
	var p := punto(s, d)
	return Vector3(p.x, suelo(p) + up, p.y)

func _arriate() -> void:
	if is_nan(High.top_at(punto(ARRIATE[0], -4.4))):        # (a map baked without its wall)
		return
	var n := ceili((ARRIATE[1] - ARRIATE[0]) / 1.5)
	for i in n:
		var a := lerpf(ARRIATE[0], ARRIATE[1], float(i) / n)
		var b := lerpf(ARRIATE[0], ARRIATE[1], float(i + 1) / n)
		quad(_en(a, -FONDO[0], 0.05), _en(a, -FONDO[1], 0.05), _en(b, -FONDO[1], 0.05), _en(b, -FONDO[0], 0.05), "cesped", Vector3.UP)
		bar(_en(a, -FONDO[1], 0.02), _en(b, -FONDO[1], 0.02), 0.1, 0.1, "canto")
		bed.append([punto(a, -FONDO[0]), punto(a, -FONDO[1])])
	for s: float in ARRIATE:
		bar(_en(s, -FONDO[0], 0.018), _en(s, -FONDO[1], 0.018), 0.1, 0.1, "canto")
	for m: Vector2 in MATAS:
		var c := _en(m.x, -4.42, 0.05 + m.y * 0.6)
		ball(c, m.y, 0x4a6b34, 0.85, 10, 6)
		ball(c + Vector3(m.y * 0.45, m.y * 0.25, -m.y * 0.4), m.y * 0.62, 0x587a3a, 0.9, 9, 5)
		if m.y > 0.35:
			ball(c + Vector3(-m.y * 0.5, m.y * 0.1, m.y * 0.45), m.y * 0.55, 0x3f5c2f, 0.9, 9, 5)

func _arboles() -> void:
	for row in [[OESTE, 1.0], [ESTE, -1.0]]:
		for t: Vector2 in row[0]:
			var p := punto(t.x, JUNTO * float(row[1]))
			var room := AvenidaNorteS.clear_of_walls(p)
			if room < 1.0:
				skipped.append(p)
				continue
			var u := punto(t.x - 0.5, 0.0).direction_to(punto(t.x + 0.5, 0.0))
			planted.append([p.x, p.y, 4, minf(t.y, 2.0 * room + 0.2) / 3.4, -u.angle()])
			if t.x > ARRIATE[0] and t.x < ARRIATE[1] and float(row[1]) < 0.0:
				continue
			var q := []
			for e: Vector2 in [Vector2(-0.4, -0.28), Vector2(0.4, -0.28), Vector2(0.4, 0.5), Vector2(-0.4, 0.5)]:      # (its square of earth, behind the kerb)
				q.append(_en(t.x + e.x, (JUNTO + e.y) * float(row[1]), 0.018))
			quad(q[0], q[1], q[2], q[3], "alcorque", Vector3.UP)
