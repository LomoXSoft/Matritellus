extends "res://scripts/parcela.gd"
## The lanes behind the Calle del Doctor Fleming (Street View, November 2024 and March 2013): the little front yards of
## the row of eight -- of the four whose lane leaves room for one -- each behind its own low wall, its gate standing
## open before the door; and, on the lane behind, the railings of the terraces over their garages.
## The houses are casas.gd's (casas_calles.gd, flm_*).

# house: how deep its yard, its wall, the wall's coping, its floor, its iron, 1 with upright bars (0: two rails along it), the door's place
const PATIOS := {
	"flm_w1": [3.7, "barro", 0xa85a3c, "barro", 0x232326, 0, 0.2],
	"flm_w2": [3.4, "piedra", 0xa85a3c, "rosado", 0x5a3a30, 1, 0.8],
	"flm_w3": [2.8, "arena", 0xe4dac2, "rosado", 0x1e1e20, 1, 0.2],
	"flm_w4": [2.2, "arena", 0xd8c8a8, "rosado", 0x2c2c30, 1, 0.8],
}
# the terraces' edge over the lane: a colour of iron, or stone balusters
const BARANDAS := {"flm_e1": 0x232326, "flm_e2": 0x232326, "flm_e3": 0x2c2c30, "flm_e4": -1, "flm_e5": 0x232326, "flm_e6": 0x2c2c30}
const ALTO := 0.85              # the yards' walls
const GRUESO := 0.18
const HUECO := 1.0              # the gates

var yards: Array = []           # (the self-test) where each gate is, before it and behind it, and its floor
var rails := 0

func build(world) -> void:
	W = world
	name = "Fleming"
	set_meta("landscaped_outdoors", true)
	W.add_child(self)
	home()
	_mats["barro"] = Tex.mat("granular_concrete", Color(0.72, 0.42, 0.30), false)
	_mats["rosado"] = Tex.mat("granular_concrete", Color(0.80, 0.58, 0.48), false)
	_mats["piedra"] = W._tmat(0xc9a892, "pavement", 1.4)
	_mats["arena"] = W._tmat(0xd2c09c, "pavement", 1.6)
	for h: Dictionary in MapData.houses:
		if PATIOS.has(h.id):
			_patio(h, PATIOS[h.id])
		elif BARANDAS.has(h.id):
			_baranda(h, BARANDAS[h.id])
	_commit()

## a piece in a house's own frame: x along its front, z out of it, y on the map; `solido`: people run into it
func _pieza(h: Dictionary, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, key, solido := false) -> void:
	var u := Vector2(h.u[0], h.u[1])
	var m := Vector2(h.o[0], h.o[1]) + u * ((x0 + x1) / 2.0) + Vector2(-u.y, u.x) * ((z0 + z1) / 2.0)
	var size := Vector3(x1 - x0, y1 - y0, z1 - z0)
	var at := Vector3(m.x, (y0 + y1) / 2.0, m.y)
	tbox(Transform3D(Basis(Vector3.UP, -u.angle()) * Basis.from_scale(size), at), key)
	if solido:
		solid(at, size, -u.angle())

func _punto(h: Dictionary, x: float, z: float) -> Vector2:
	var u := Vector2(h.u[0], h.u[1])
	return Vector2(h.o[0], h.o[1]) + u * x + Vector2(-u.y, u.x) * z

func _patio(h: Dictionary, p: Array) -> void:
	var L: float = h.len
	var d: float = p[0]
	var low := INF
	var high := -INF
	for x: float in [0.0, L / 2.0, L]:
		for z: float in [0.1, d / 2.0, d]:
			var g := MapData.height(_punto(h, x, z))
			low = minf(low, g)
			high = maxf(high, g)
	var y := maxf(float(h.base) - 0.02, high + 0.07)          # its floor: at the door's sill, and over the ground all round
	var foot := low - 0.3
	var last: bool = h.id == "flm_w4"
	_pieza(h, 0.012, L - 0.012, foot, y, 0.045, d - 0.01, p[3], true)
	# the walls between one yard and the next (each house its left one; the last its right one too)
	_pieza(h, 0.004, GRUESO, y - 0.01, y + ALTO, 0.05, d - GRUESO, p[1], true)
	_pieza(h, 0.0, GRUESO + 0.03, y + ALTO, y + ALTO + 0.06, 0.05, d - GRUESO, p[2])
	if last:
		_pieza(h, L - GRUESO, L - 0.004, y - 0.01, y + ALTO, 0.05, d - GRUESO, p[1], true)
		_pieza(h, L - GRUESO - 0.03, L, y + ALTO, y + ALTO + 0.06, 0.05, d - GRUESO, p[2])
	# the front one, in two lengths, and the gate between them, before the door
	var g0: float = clampf(L * float(p[6]) - HUECO / 2.0, 0.5, L - HUECO - 0.5)
	var g1 := g0 + HUECO
	for r: Vector2 in [Vector2(0.004, g0), Vector2(g1, L - 0.004)]:
		_pieza(h, r.x, r.y, foot, y + ALTO, d - GRUESO, d, p[1], true)
		_pieza(h, r.x, r.y, y + ALTO, y + ALTO + 0.06, d - GRUESO - 0.03, d + 0.03, p[2])
		if r.y - r.x > 1.0:
			if int(p[5]) == 1:
				var n := int((r.y - r.x) / 0.16)
				for i in range(1, n):
					var x := lerpf(r.x, r.y, float(i) / n)
					_pieza(h, x - 0.009, x + 0.009, y + ALTO + 0.06, y + ALTO + 0.52, d - 0.1, d - 0.08, p[4])
				_pieza(h, r.x, r.y, y + ALTO + 0.52, y + ALTO + 0.55, d - 0.11, d - 0.07, p[4])
			else:
				for k: float in [0.22, 0.46]:
					_pieza(h, r.x, r.y, y + ALTO + k, y + ALTO + k + 0.05, d - 0.115, d - 0.065, p[4])
	for x: float in [g0 - 0.3, g1]:                            # its two piers
		_pieza(h, x, x + 0.3, foot, y + 1.45, d - 0.27, d + 0.045, p[1] if int(p[5]) == 1 else 0xf0ede6, true)
		_pieza(h, x - 0.03, x + 0.33, y + 1.45, y + 1.51, d - 0.3, d + 0.075, p[2])
	for i in 7:                                                # the gate, open against the yard's side of its pier
		var z := d - 0.34 - 0.14 * i
		_pieza(h, g0 - 0.03, g0 - 0.01, y + 0.08, y + 1.3, z - 0.01, z + 0.01, p[4])
	for k: float in [0.08, 0.7, 1.27]:
		_pieza(h, g0 - 0.035, g0 - 0.005, y + k, y + k + 0.03, d - 1.2, d - 0.33, p[4])
	# the step up to it from the pavement, where it takes one
	var out := MapData.height(_punto(h, (g0 + g1) / 2.0, d + 0.4)) + 0.04
	var step := y - out
	if step > 0.2:
		_pieza(h, g0, g1, foot, out + step / 2.0, d - 0.01, d + 0.3, p[3], true)
	yards.append([h.id, _punto(h, (g0 + g1) / 2.0, d + 0.75), _punto(h, (g0 + g1) / 2.0, d - 0.9), y, step, d])

func _baranda(h: Dictionary, iron: int) -> void:
	var L: float = h.len
	var y := float(h.base) + float(h.h) + 0.03
	var stone := iron < 0
	var key: int = 0xd8ccb0 if stone else iron
	var n := int(L / (0.24 if stone else 0.17))
	var w := 0.055 if stone else 0.009
	for i in range(1, n):
		var x := lerpf(0.0, L, float(i) / n)
		_pieza(h, x - w, x + w, y, y + 0.68, -0.13 - w, -0.13 + w, key)
	_pieza(h, 0.004, L - 0.004, y + 0.68, y + (0.78 if stone else 0.72), -0.21 if stone else -0.155, -0.05 if stone else -0.105, key)
	for x: float in [0.004, L - 0.204]:
		if stone:
			_pieza(h, x, x + 0.2, y, y + 0.86, -0.24, -0.03, key)
	rails += 1
