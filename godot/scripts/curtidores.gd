extends "res://scripts/rosa_sur.gd"
## The yards of the naves on the side street behind the north end of the old Madrid–Cádiz road (Street View, November
## 2024, and the IGN's aerial photo): low walls with their railings, the two containers, the panel wall, the boards over
## the gates -- which say only what is done there, never a name --, the red roof of the second-hand cars and five lamps.
## The naves themselves are casas.gd's (casas_calles.gd, cur_*). (Texturas, 26 Dec 2026)

# the fronts, from their left end as you face them
const N1F := [Vector2(340.44, -1836.11), Vector2(360.93, -1838.16)]
const N2F := [Vector2(360.93, -1838.16), Vector2(376.53, -1839.73)]
const N3F := [Vector2(408.84, -1843.0), Vector2(422.73, -1844.568)]
const N4F := [Vector2(422.75, -1844.57), Vector2(449.42, -1847.58)]
const N5F := [Vector2(449.42, -1847.58), Vector2(455.14, -1849.82)]
const N5C := [Vector2(455.14, -1849.82), Vector2(458.84, -1854.48)]
const N6F := [Vector2(484.82, -1852.93), Vector2(491.8, -1849.76)]
const N8F := [Vector2(360.28, -1814.78), Vector2(344.25, -1813.22)]
const N9F := [Vector2(421.65, -1820.73), Vector2(402.04, -1818.65)]
const N9L := [Vector2(395.46, -1813.09), Vector2(398.55, -1784.18)]
const VIA_C := [Vector2(307.4, -1822.2), Vector2(382.3, -1829.0), Vector2(473.4, -1837.2), Vector2(563.6, -1847.0)]      # the street's middle
const LUCES := [352.0, 411.0, 447.0, 486.0, 522.0]              # the lamps on its north pavement (x)

var fences := 0                      # (the self-test) how many lengths of fence, and the spots a car goes in by
var ways_in: Array = []
var boards := 0

## a spot `s` metres along a front and `d` out of it
static func punto(f: Array, s: float, d: float) -> Vector2:
	var u: Vector2 = ((f[1] as Vector2) - (f[0] as Vector2)).normalized()
	return (f[0] as Vector2) + u * s + Vector2(-u.y, u.x) * d

func build(world) -> void:
	W = world
	name = "Curtidores"
	what = "the yards of the naves behind the north end of the old Madrid–Cádiz road"
	set_meta("weeds_by_ring", true)          # (matojos.gd: the empty plots between them keep their dry plants)
	set_meta("landscaped_outdoors", true)
	W.add_child(self)
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["chapa_roja"] = _sheets(Color(1.05, 0.5, 0.46))
	for i in range(1, VIA_C.size()):
		lane.append([VIA_C[i - 1], VIA_C[i], 3.5])
	home()
	_naves_norte()
	_naves_sur()
	_techo_rojo()
	home()
	_commit()
	for x: float in LUCES:
		_lamp(_en_via(x, -4.3))
		home()
		_commit()

## the spot at `x` of the map on the street, `d` off its middle (- north)
static func _en_via(x: float, d: float) -> Vector2:
	for i in range(1, VIA_C.size()):
		var a: Vector2 = VIA_C[i - 1]
		var b: Vector2 = VIA_C[i]
		if x <= b.x or i == VIA_C.size() - 1:
			var u := (b - a).normalized()
			return a + (b - a) * ((x - a.x) / (b.x - a.x)) + Vector2(-u.y, u.x) * d
	return Vector2.ZERO

# ---------------- pieces ----------------
## A low wall with a railing of upright bars on it, along `pts`: the wall `low` high, the bars up to `tall`; `cada`
## metres from bar to bar; pointed when `lanza`
func _reja_baja(pts: Array, low: float, tall: float, wall_key, hex: int, cada := 0.2, lanza := false) -> void:
	for j in range(1, pts.size()):
		var a: Vector2 = pts[j - 1]
		var b: Vector2 = pts[j]
		var n := maxi(1, ceili(a.distance_to(b) / 5.0))
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var q := a.lerp(b, float(i + 1) / n)
			var y := _span(p, q)
			var run := face(p, q)
			var top := y.y + low
			if low > 0.0:
				if str(wall_key).begins_with("bloque"):      # (the blocks go by their UVs: camino_hondo.gd)
					_block_box(0.0, run, y.x - 0.4, top, 0.2, wall_key)
				else:
					box(0.0, y.x - 0.4, -0.1, run, top - y.x + 0.4, 0.2, wall_key)
				box(-0.004, top, -0.125, run + 0.008, 0.05, 0.25, 0xcfc8b8)
			var from := top + 0.1
			for v: float in [from, y.y + tall - 0.12]:
				box(0.0, v, -0.02, run, 0.04, 0.04, hex)
			var m := maxi(1, roundi(run / cada))
			for k in m:
				box(run * (k + 0.5) / m - 0.009, from, -0.009, 0.018, y.y + tall - from + (0.06 if lanza else 0.0), 0.018, hex)
			box(-0.04, top - 0.02, -0.04, 0.08, y.y + tall - top + 0.04, 0.08, hex)
			if j == pts.size() - 1 and i == n - 1:
				box(run - 0.04, top - 0.02, -0.04, 0.08, y.y + tall - top + 0.04, 0.08, hex)
			solid(_xf * Vector3(run / 2.0, (y.x + y.y + tall) / 2.0, 0.0), Vector3(run, tall + y.y - y.x + 0.4, 0.2), _xf.basis.get_euler().y)
			fences += 1
			runs.append([p, q])
	home()

## a pier of white blocks, `d` out of a front
func _pilar(p: Vector2, along: Vector2, tall: float) -> void:
	var g := _h(p)
	var run := face(p - along * 0.22, p + along * 0.22)
	_block_box(0.0, run, g - 0.4, g + tall, 0.44)
	solid(_xf * Vector3(run / 2.0, g + tall / 2.0, 0.0), Vector3(run, tall + 0.4, 0.44), _xf.basis.get_euler().y)
	home()

## a sheet-metal box to stand on a yard: a container of ribbed sheet, its frame of another colour
func _contenedor(f: Array, s: float, d: float, largo: float, y0: float, alto: float, hex: int, marco: int) -> void:
	var a := punto(f, s, d)
	var b := punto(f, s + largo, d)
	var g := _span(a, b).y + y0
	face(a, b)
	box(0.0, g, -2.35, largo, alto, 2.35, hex)
	var n := roundi(largo / 0.28)
	for i in n:
		box(largo * (i + 0.5) / n - 0.05, g + 0.14, 0.0, 0.1, alto - 0.28, 0.03, hex - 0x0a0a0a)
	for v: float in [g, g + alto - 0.13]:
		box(-0.03, v, -2.38, largo + 0.06, 0.13, 2.425, marco)
	for u: float in [-0.03, largo - 0.1]:
		box(u, g + 0.13, -0.09, 0.13, alto - 0.26, 0.135, marco)
	solid(_xf * Vector3(largo / 2.0, g + alto / 2.0, -1.175), Vector3(largo, alto, 2.35), _xf.basis.get_euler().y)
	home()

## the meters' little white box by the kerb
func _contador(p: Vector2, along: Vector2) -> void:
	var g := _h(p)
	face(p, p + along)
	box(0.0, g - 0.2, -0.15, 0.55, 1.15, 0.3, 0xe4ded0)
	box(0.06, g + 0.42, 0.15, 0.43, 0.42, 0.012, 0xf4f4f2)
	home()

## a board on a front: from `s`, `y` over the nave's floor, `w` by `h`
func _rotulo(f: Array, base: float, s: float, y: float, w: float, h: float, paper: int, lines: Array, ink: int) -> void:
	face(punto(f, 0.0, 0.0), punto(f, 1.0, 0.0))
	box(s, base + y, 0.004, w, h, 0.07, paper)
	for i in lines.size():
		var each := h / lines.size()
		var words: String = lines[i]
		_sign(words, Vector3(s + w / 2.0, base + y + h - each * (i + 0.5), 0.082), 96, ink, minf(each * 0.62 / 96.0, w * 0.9 / (words.length() * 68.0)))
	home()
	boards += 1

static func _piso_de(id: String) -> float:
	for h: Dictionary in MapData.houses:
		if h.id == id:
			return h.base
	return 0.0

# ---------------- the north pavement ----------------
func _naves_norte() -> void:
	var u1: Vector2 = (N1F[1] - N1F[0]).normalized()
	# the two containers behind their low wall, a skip of rubble by the gate, the brick wall at the side
	_reja_baja([punto(N1F, 0.1, 3.0), punto(N1F, 10.4, 3.0)], 0.85, 0.86, 0xddd4be, 0xcfc8b8, 99.0)
	_contenedor(N1F, 0.7, 2.75, 6.1, 0.0, 2.45, 0xf0f0ec, 0xb8bab8)
	_contenedor(N1F, 0.7, 2.75, 5.0, 2.47, 2.35, 0xe2e4d8, 0x6a9a78)
	var g := _span(punto(N1F, 0.0, 0.1), punto(N1F, 0.0, 3.0))
	var run := face(punto(N1F, 0.0, 0.06), punto(N1F, 0.0, 3.0))
	box(0.0, g.x - 0.4, -0.12, run, g.y - g.x + 2.4, 0.24, "brick")
	solid(_xf * Vector3(run / 2.0, g.y + 0.9, 0.0), Vector3(run, 2.6, 0.24), _xf.basis.get_euler().y)
	home()
	var sk := punto(N1F, 8.4, 1.4)
	face(sk, sk + u1)
	var gs := _h(sk)
	box(-0.75, gs + 0.02, -0.6, 1.5, 0.75, 1.2, 0xb04030)
	box(-0.68, gs + 0.78, -0.53, 1.36, 0.12, 1.06, 0xa89c88)
	solid(_xf * Vector3(0.0, gs + 0.45, 0.0), Vector3(1.5, 0.9, 1.2), _xf.basis.get_euler().y)
	home()
	_contador(punto(N1F, 3.1, 3.3), u1)
	ways_in.append(punto(N1F, 12.8, 4.0))
	# the white block walls with their railings either side of the way in
	var u2: Vector2 = (N2F[1] - N2F[0]).normalized()
	for part: Array in [[0.3, 4.6], [10.8, 15.4]]:
		_reja_baja([punto(N2F, part[0], 3.0), punto(N2F, part[1], 3.0)], 0.75, 1.75, "bloque", 0x8c9294, 0.1)
	for s: float in [0.3, 4.6, 10.8, 15.4]:
		_pilar(punto(N2F, s, 3.0), u2, 1.8)
	ways_in.append(punto(N2F, 7.7, 4.0))
	# the new nave: the site's fence before it, a gap at the gate
	_reja_baja([punto(N3F, 0.0, 3.4), punto(N3F, 5.0, 3.4)], 0.0, 1.9, 0xb8b8b4, 0xa4a8aa, 0.16)
	_reja_baja([punto(N3F, 9.4, 3.4), punto(N3F, 13.8, 3.4)], 0.0, 1.9, 0xb8b8b4, 0xa4a8aa, 0.16)
	_contador(punto(N3F, -0.9, 3.6), (N3F[1] - N3F[0]).normalized())
	ways_in.append(punto(N3F, 7.2, 4.4))
	# the workshop's railing, on round the corner before the showroom
	_reja_baja([punto(N4F, 0.1, 3.5), punto(N4F, 8.6, 3.5)], 0.55, 1.95, 0xdcd2ba, 0x2a2a2c, 0.2, true)
	_reja_baja([punto(N4F, 16.6, 3.5), punto(N4F, 26.4, 3.5), punto(N5F, 4.9, 3.5), punto(N5C, 1.4, 3.6), punto(N5C, 5.6, 3.7)], 0.55, 1.95, 0xdcd2ba, 0x2a2a2c, 0.2, true)
	ways_in.append(punto(N4F, 12.6, 4.5))
	var b4 := _piso_de("cur_4")
	_rotulo(N4F, b4, 9.6, 4.6, 5.5, 1.05, 0xe8c86a, ["TALLER MECÁNICO", "CAMBIO DE NEUMÁTICOS"], 0x2a4aa0)
	_rotulo(N4F, b4, 6.0, 3.35, 2.7, 0.95, 0xeceae6, ["CHAPA", "Y PINTURA"], 0xb03028)
	var b5 := _piso_de("cur_5")
	_rotulo(N5F, b5, 1.0, 5.2, 3.6, 1.0, 0x2e2e30, ["COCHES DE OCASIÓN"], 0xf2f2f0)
	_rotulo(N5C, b5, 1.1, 4.6, 3.7, 0.75, 0x2a50c0, ["NEUMÁTICOS"], 0xf2f2f0)
	# the second-hand cars' board; the wall of panels and the sheet gate of the plot beside them
	_rotulo(N6F, _piso_de("cur_6"), 0.5, 3.75, 3.0, 1.2, 0x26347a, ["COMPRAVENTA", "DE COCHES"], 0xf2f2f0)
	var pa := Vector2(495.95, -1850.16)
	var pb := Vector2(510.6, -1851.66)
	var d := (pb - pa).normalized()
	for i in 3:
		var p := pa + d * (3.4 * i)
		var q := pa + d * (3.4 * (i + 1))
		var y := _span(p, q)
		var r := face(p, q)
		box(0.0, y.x - 0.4, -0.07, r, y.y - y.x + 3.15, 0.14, 0xdcd2bc)
		for k in 3:
			box(0.1, y.y + 0.1 + k * 0.89, 0.07, r - 0.2, 0.85, 0.012, [0xe2d8c4, 0xd8ceb8, 0xe6dcc8][(i + k) % 3])
		box(-0.1, y.x - 0.4, -0.12, 0.2, y.y - y.x + 3.25, 0.24, 0xc4beb0)
		solid(_xf * Vector3(r / 2.0, y.y + 1.3, 0.0), Vector3(r, 3.4, 0.2), _xf.basis.get_euler().y)
		home()
	var gp := pa + d * 10.2
	var yg := _span(gp, pb)
	var rg := face(gp, pb)
	_gate(0.05, yg.y + 0.05, rg - 0.1, 2.6, 0xd4d8da, false)
	solid(_xf * Vector3(rg / 2.0, yg.y + 1.2, 0.0), Vector3(rg, 3.0, 0.16), _xf.basis.get_euler().y)
	home()
	_contador(punto(N6F, 7.9, 1.2) , d)

# ---------------- the south pavement ----------------
func _naves_sur() -> void:
	# the cleaning goods: a low wall, blue railings, and the blue gate shut across the way in
	_reja_baja([punto(N8F, 0.0, 3.6), punto(N8F, 9.0, 3.6)], 0.72, 1.85, 0xd4ccba, 0x1c3f94, 0.15)
	_reja_baja([punto(N8F, 14.6, 3.6), punto(N8F, 15.9, 3.6)], 0.72, 1.85, 0xd4ccba, 0x1c3f94, 0.15)
	_reja_baja([punto(N8F, 0.0, 0.1), punto(N8F, 0.0, 3.6)], 0.72, 1.85, 0xd4ccba, 0x1c3f94, 0.15)
	_reja_baja([punto(N8F, 9.0, 3.6), punto(N8F, 9.25, 0.75)], 0.0, 1.8, 0x1c3f94, 0x1c3f94, 0.15)      # (its leaf, open)
	_contador(punto(N8F, 2.8, 3.85), (N8F[1] - N8F[0]).normalized())
	ways_in.append(punto(N8F, 11.9, 4.6))
	_rotulo(N8F, _piso_de("cur_8"), 6.4, 3.75, 2.3, 0.95, 0xe8c040, ["PRODUCTOS", "DE LIMPIEZA"], 0x5a2a1a)
	# the farm machinery: rusty bars on a grey wall, from its gate round the corner and down the other street
	_reja_baja([punto(N9F, 14.6, 4.0), punto(N9F, 19.6, 4.0), punto(N9F, 23.0, 3.4), punto(N9F, 25.8, 1.4), punto(N9L, -1.2, 4.0), punto(N9L, 2.6, 3.2)], 0.6, 1.95, 0xbab4a4, 0x5a3c2c, 0.2, true)
	_reja_baja([punto(N9L, 4.2, 3.2), punto(N9L, 28.8, 3.2)], 0.6, 1.95, 0xbab4a4, 0x5a3c2c, 0.2, true)
	ways_in.append(punto(N9F, 12.0, 5.0))
	ways_in.append(punto(N9L, 3.4, 3.2))
	_rotulo(N9L, _piso_de("cur_9b"), 0.9, 2.6, 3.4, 0.82, 0xf2f2f0, ["AZAFRÁN"], 0x54307a)
	# old pallets leant in its yard
	for i in 4:
		var p := punto(N9L, 17.0 + i * 1.5, 1.3 + (i % 2) * 0.35)
		var y := _h(p)
		face(p, p + (N9L[1] - N9L[0]).normalized())
		for k in 5:
			box(0.0, y + 0.02 + k * 0.17, -0.5, 1.2, 0.03, 1.0, 0x9a7e58 if (i + k) % 2 else 0x8a7050)
			box(0.04, y + 0.05 + k * 0.17, -0.5, 0.1, 0.12, 1.0, 0x6e5a42)
			box(1.06, y + 0.05 + k * 0.17, -0.5, 0.1, 0.12, 1.0, 0x6e5a42)
		home()
	# the meters' brick box on the pavement of the long low nave
	var m := Vector2(470.6, -1805.0)
	var gm := _h(m)
	box(m.x - 0.3, gm - 0.2, m.y - 0.45, 0.6, 1.0, 0.9, "brick")
	box(m.x - 0.34, gm + 0.8, m.y - 0.49, 0.68, 0.06, 0.98, 0xc8c2b6)
	box(m.x + 0.3, gm + 0.14, m.y - 0.32, 0.018, 0.54, 0.64, 0xa9adb0)

# ---------------- the roof ----------------
## the low red roof of the second-hand cars, its ridge going back from the street
func _techo_rojo() -> void:
	var y := _piso_de("cur_6") + 5.7 + 0.3
	var alto := 1.0
	var w := [Vector2(483.6, -1855.0), Vector2(483.4, -1857.93), Vector2(481.6, -1876.8)]
	var e := [Vector2(495.5, -1851.2), Vector2(495.0, -1857.68), Vector2(493.0, -1877.9)]
	for i in 2:
		var w0 := Vector3(w[i].x, y, w[i].y)
		var w1 := Vector3(w[i + 1].x, y, w[i + 1].y)
		var e0 := Vector3(e[i].x, y, e[i].y)
		var e1 := Vector3(e[i + 1].x, y, e[i + 1].y)
		var c0 := (w0 + e0) / 2.0 + Vector3.UP * alto
		var c1 := (w1 + e1) / 2.0 + Vector3.UP * alto
		var ln := c0.distance_to(c1) / 1.6
		var sl := w0.distance_to(c0) / 1.6
		var uv := [Vector2(0, sl), Vector2(ln, sl), Vector2(ln, 0), Vector2(0, 0)]
		quad(w1, w0, c0, c1, "chapa_roja", Vector3(-0.16, 0.98, 0.0).normalized(), uv)
		quad(e0, e1, c1, c0, "chapa_roja", Vector3(0.16, 0.98, 0.0).normalized(), uv)
		if i == 0:
			tri(w0, e0, c0, 0xf0eee8, Vector3(0, 0, 1))
		else:
			tri(e1, w1, c1, 0xf0eee8, Vector3(0, 0, -1))
