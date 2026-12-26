extends "res://scripts/parcela.gd"
## The row at the east end of the town, past the Calle de Santa Ana (Street View, November 2024): before its north side,
## on the bake's high pavement (ACERAS_ALTAS in tools/bake_godot.py, aceras_altas.gd), the beds of grass and shrubs behind
## the kerb, their trees and black street lamps, and the steps up to the doors, which stand on a tall foot of tiles.
## The houses are casas.gd's (casas_calles.gd, alb_*).

const High := preload("res://scripts/aceras_altas.gd")
const AvenidaNorteS := preload("res://scripts/avenida_norte.gd")
const ORIGEN := Vector2(935.5, 276.0)          # where the street begins; `s` goes down it, `t` out to its south side
const A_LO_LARGO := Vector2(0.8723, 0.4890)
const AFUERA := Vector2(-0.4890, 0.8723)
const FRENTE := 7.6                            # the fronts
const BORDE := [3.98, 5.3]                     # the beds: behind the coping, to the walk
# the beds, from and to (the gaps between them: where the steps come up from the road)
const ARRIATES := [Vector2(26.5, 37.6), Vector2(41.8, 60.8), Vector2(65.0, 86.7), Vector2(90.9, 103.2), Vector2(107.4, 121.0), Vector2(124.8, 134.0)]
const ARBOLES := [Vector2(35.2, 2.6), Vector2(44.5, 3.0), Vector2(48.6, 2.8), Vector2(54.2, 2.6), Vector2(94.5, 2.6), Vector2(98.4, 3.0), Vector2(111.5, 3.2), Vector2(118.6, 3.0), Vector2(128.0, 2.6)]
const MATAS := [Vector2(28.0, 0.4), Vector2(30.4, 0.5), Vector2(32.6, 0.36), Vector2(43.0, 0.4), Vector2(46.6, 0.5), Vector2(51.8, 0.42), Vector2(57.6, 0.5), Vector2(66.8, 0.36), Vector2(70.0, 0.55), Vector2(73.2, 0.6),
	Vector2(76.4, 0.42), Vector2(79.6, 0.5), Vector2(83.0, 0.4), Vector2(85.6, 0.34), Vector2(92.4, 0.44), Vector2(101.6, 0.4), Vector2(109.2, 0.36), Vector2(115.2, 0.5), Vector2(126.2, 0.36), Vector2(131.4, 0.44)]
# the doors in the fronts: the middle of each, half its width of steps
const PUERTAS := [Vector2(25.52, 0.7), Vector2(38.85, 0.7), Vector2(40.55, 0.7), Vector2(50.85, 0.7), Vector2(52.55, 0.7), Vector2(62.05, 0.7), Vector2(63.75, 0.7), Vector2(73.15, 0.7), Vector2(74.85, 0.7)]
const PATIOS := [Vector2(86.4, 91.3), Vector2(103.0, 107.6), Vector2(117.1, 121.4), Vector2(130.3, 134.8)]      # the ways in between two arms

var planted: Array = []
var skipped: Array = []
var beds := 0
var stairs := 0
var courts: Array = []               # the ways in: where, how far in their steps end, how deep (the self-test)

static func punto(s: float, t: float) -> Vector2:
	return ORIGEN + A_LO_LARGO * s + AFUERA * t

static func suelo(p: Vector2) -> float:
	for d: float in [0.0, 0.05, -0.05]:                    # (on the joint of two lengths of the pavement neither of them answers)
		var y := High.top_at(p + A_LO_LARGO * d)
		if not is_nan(y):
			return y
	return MapData.height(p) + 0.04

func _en(s: float, t: float, up: float) -> Vector3:
	var p := punto(s, t)
	return Vector3(p.x, suelo(p) + up, p.y)

func build(world) -> void:
	W = world
	name = "TramoEste"
	set_meta("landscaped_outdoors", true)
	set_meta("weeds_by_ring", true)
	W.add_child(self)
	home()
	_mats["cesped"] = W._tmat(0x5f9440, "leaf", 1.3)
	_mats["canto"] = W._tmat(0xcfc6b2, "asphalt", 2.0)
	_mats["barro"] = Tex.mat("granular_concrete", Color(0.72, 0.42, 0.32), false)
	if not is_nan(High.top_at(punto(60.7, 4.6))):          # (a map baked without its high pavement)
		for r: Vector2 in ARRIATES:
			_arriate(r)
		_matas()
		_escalones()
		_arboles()
	_commit()
	W.add_trees(planted)

func _en_tierra(v: Vector2) -> Vector3:
	var p := punto(v.x, v.y)
	return Vector3(p.x, MapData.height(p) + 0.05, p.y)

func _arriate(r: Vector2) -> void:
	var n := ceili((r.y - r.x) / 1.5)
	for i in n:
		var a := lerpf(r.x, r.y, float(i) / n)
		var b := lerpf(r.x, r.y, float(i + 1) / n)
		quad(_en(a, BORDE[0], 0.06), _en(b, BORDE[0], 0.06), _en(b, BORDE[1], 0.06), _en(a, BORDE[1], 0.06), "cesped", Vector3.UP)
		bar(_en(a, BORDE[1], 0.03), _en(b, BORDE[1], 0.03), 0.12, 0.16, "canto")
	for s: float in [r.x, r.y]:
		bar(_en(s, BORDE[0], 0.026), _en(s, BORDE[1], 0.026), 0.12, 0.15, "canto")
	beds += 1

func _matas() -> void:
	for m: Vector2 in MATAS:
		var c := _en(m.x, 4.65, 0.06 + m.y * 0.6)
		ball(c, m.y, 0x4a6b34, 0.85, 10, 6)
		ball(c + Vector3(m.y * 0.45, m.y * 0.25, -m.y * 0.4), m.y * 0.62, 0x587a3a, 0.9, 9, 5)

## the steps to a door: from the walk up to the sill, which the house says (the height of its foot of tiles)
func _escalones() -> void:
	for d: Vector2 in PUERTAS:
		var sill := _umbral(d.x)
		if is_nan(sill):
			continue
		_tramo(d.x, d.y, FRENTE, sill)
	for q: Vector2 in PATIOS:                              # and the wide ones, before the ways in: down to the court's own floor
		_suelo_patio(q)

func _umbral(s: float) -> float:
	var p := punto(s, FRENTE + 0.4)
	for h: Dictionary in MapData.houses:
		if not String(h.id).begins_with("alb_w"):
			continue
		var o := Vector2(h.o[0], h.o[1])
		var at := (p - o).dot(Vector2(h.u[0], h.u[1]))
		if at > 0.0 and at < float(h.len):
			return float(h.base) + float(preload("res://scripts/casas_calles.gd").HOUSES[h.id][1].get_slice("h=", 1).get_slice(" ", 0))
	return NAN

func _tramo(s: float, half: float, t: float, top: float) -> void:
	var low := suelo(punto(s, t - 0.5))
	var n := maxi(1, roundi((top - low) / 0.18))
	var turn := -A_LO_LARGO.angle()
	for i in n:                                             # (the lowest reaches furthest out)
		var y := low + (top - low) * float(i + 1) / n
		var deep := 0.26 * (n - i)
		var m := punto(s, t - 0.004 - deep / 2.0)
		tbox(Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(half * 2.0, y - low + 0.1, deep)), Vector3(m.x, (y + low - 0.1) / 2.0, m.y)), "barro")
		solid(Vector3(m.x, (y + low - 0.1) / 2.0, m.y), Vector3(half * 2.0, y - low + 0.1, deep), turn)
	stairs += 1

## a way in between two arms: a white pier at each side, steps down from the walk and its floor of clay tiles, on the ground
func _suelo_patio(q: Vector2) -> void:
	var a := q.x + 0.02
	var b := q.y - 0.02
	var mid := (a + b) / 2.0
	var turn := -A_LO_LARGO.angle()
	var top := suelo(punto(mid, FRENTE - 0.3)) - 0.012
	var t := FRENTE + 0.42
	var y := top
	while t < 14.0:                                         # (each reaches down past the ground)
		var low := MapData.height(punto(mid, t + 0.3)) + 0.05
		if y < low + 0.06:
			break
		var m := punto(mid, t + 0.15)
		tbox(Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(b - a, 1.2, 0.3)), Vector3(m.x, y - 0.6, m.y)), "barro")
		solid(Vector3(m.x, y - 0.6, m.y), Vector3(b - a, 1.2, 0.3), turn)
		t += 0.3
		y -= 0.17
	courts.append([mid, t, top - y])
	var n := 6
	for i in n:
		var t0 := lerpf(t - 0.02, 15.88, float(i) / n)
		var t1 := lerpf(t - 0.02, 15.88, float(i + 1) / n)
		var c := [Vector2(a, t0), Vector2(b, t0), Vector2(b, t1), Vector2(a, t1)].map(_en_tierra)
		quad(c[0], c[1], c[2], c[3], "barro", Vector3.UP)
	for s: float in [a + 0.25, b - 0.25]:
		var p := _en(s, FRENTE - 0.25, 0.55)
		tbox(Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(0.4, 1.1, 0.4)), p), 0xf0ede6)
		solid(p, Vector3(0.4, 1.1, 0.4), turn)

func _arboles() -> void:
	for t: Vector2 in ARBOLES:
		var p := punto(t.x, 4.62)
		var room := AvenidaNorteS.clear_of_walls(p)
		if room < 1.0:
			skipped.append(p)
			continue
		planted.append([p.x, p.y, 4, minf(t.y, 2.0 * room + 0.2) / 3.4, -A_LO_LARGO.angle()])
