extends "res://scripts/parcela.gd"
## The flats of the Calle de Zurbarán and the yard they close (the user, 23 Dec 2026, on the second place of the tour with
## Street View: «Visto bueno. Ponte ahora con 1»). In the game the north block was a white and blue generic one in a plot
## full of weeds, and the backs of the others, blank walls. From Street View (November 2024) and the IGN's aerial photo:
## three floors of cream render over a dark foot, windows framed in orange, balconies with brick parapets (some glazed in),
## orange end walls, a concrete yard behind a low wall with an iron railing, its gate set back from the street.
## The blocks of the Ruiseñor and Vista Alegre are Texturas's (rui_blq1/6/7, vta_blq, zur_blq): this only puts a front of
## its own before their blank backs. The north block's collision is still the map's.
##
## Frame: x along the north block towards the Calle de Zurbarán, z southwards (out of its yard front), y the world's own.

const ORIGIN := Vector2(636.94, 632.11)
const ALONG := Vector2(0.95916, 0.28301)
const HIDDEN := {
	Vector4(639.76, 622.6, 636.94, 632.11): true, Vector4(636.94, 632.11, 617.76, 626.45): true,
	Vector4(620.58, 616.93, 639.76, 622.6): true,
}
const HIDDEN_GABLE := Vector2(628.76, 624.53)
static func hides(ends: Vector4) -> bool:
	return HIDDEN.has(ends) and MapData.town == ""
static func hides_gable(r: Array) -> bool:
	return MapData.town == "" and Vector2(r[0], r[1]) == HIDDEN_GABLE

const TRIM := 0xd59a62                # the frames round the windows
const FOOT := 0x5d4437                # the dark foot, with its vents
const SOFFIT := 0xb97a4c
const RAIL := 0x4b302a
const ALU := 0xeeeeea
const DARK := 0x232c34

const YARD := [Vector2(636.94, 632.11), Vector2(638.3, 634.6), Vector2(640.4, 639.3), Vector2(641.3, 644.1), Vector2(638.05, 670.9), Vector2(637.86, 672.64),
	Vector2(632.51, 671.07), Vector2(631.76, 673.59), Vector2(619.72, 670.05), Vector2(601.36, 664.64), Vector2(604.46, 654.14), Vector2(607.21, 654.95),
	Vector2(612.83, 635.97), Vector2(615.98, 636.91), Vector2(618.4, 628.76), Vector2(617.17, 628.4), Vector2(617.76, 626.45)]
const PARKING := [Vector2(614.5, 608.85), Vector2(641.4, 617.1), Vector2(645.0, 618.5), Vector2(642.8, 630.6), Vector2(641.3, 628.6), Vector2(638.62, 626.6),
	Vector2(639.76, 622.6), Vector2(620.58, 616.93), Vector2(611.3, 614.0)]
const RECESS := [Vector2(638.62, 626.6), Vector2(641.3, 628.6), Vector2(642.8, 630.6), Vector2(645.05, 618.7), Vector2(646.1, 618.6), Vector2(643.6, 633.6), Vector2(641.85, 644.5), Vector2(640.05, 655.5),
	Vector2(639.9, 655.4), Vector2(641.3, 644.1),
	Vector2(640.4, 639.3), Vector2(638.3, 634.6), Vector2(636.94, 632.11)]

## The fronts on the yard, each seen from the yard: [left end, right end, eave (the block's own), what it has: kind, middle].
## w a window, n a narrow one, t a tower of balconies, s the brick strip of the stairs.
const FRONTS := [
	[Vector2(637.86, 672.64), Vector2(632.51, 671.07), -9.26, [["t", 1.45], ["w", 4.1]]],
	[Vector2(631.76, 673.59), Vector2(619.72, 670.05), -9.26, [["w", 1.3], ["t", 3.8], ["n", 5.85], ["t", 8.0], ["w", 10.8]]],
	[Vector2(619.72, 670.05), Vector2(601.36, 664.64), -9.21, [["s", 0.95], ["w", 2.9], ["t", 5.4], ["n", 7.4], ["w", 9.2], ["s", 11.0], ["t", 13.3], ["w", 15.9]]],
	[Vector2(601.36, 664.64), Vector2(604.46, 654.14), -8.66, [["w", 2.6], ["t", 5.3], ["n", 7.4], ["w", 9.3]]],
	[Vector2(607.21, 654.95), Vector2(612.83, 635.97), -7.94, [["w", 1.3], ["t", 3.8], ["w", 6.5], ["s", 8.4], ["w", 10.3], ["t", 12.9], ["n", 15.0], ["w", 17.6]]],
	[Vector2(615.98, 636.91), Vector2(618.4, 628.76), -7.41, [["w", 1.3], ["t", 3.9], ["w", 6.6]]],
	[Vector2(617.76, 626.45), Vector2(636.94, 632.11), -7.41, [["n", 2.3], ["w", 4.0], ["s", 5.9], ["w", 7.9], ["t", 10.6], ["w", 13.4], ["t", 16.1], ["n", 18.4]]],
]
const STEPS := [      # the short sides where one block stands forward of the next: plain render
	[Vector2(632.51, 671.07), Vector2(631.76, 673.59), -9.26], [Vector2(604.46, 654.14), Vector2(607.21, 654.95), -7.94],
	[Vector2(612.83, 635.97), Vector2(615.98, 636.91), -7.41],
]

var gate := Vector2.ZERO              # the open gate on foot, on the map (self-test)
var saffron_spot := Vector2.INF        # where the saffron is hidden, on the map
var towers := 0
var windows := 0

func build(world) -> void:
	W = world
	name = "Zurbaran"
	what = "the flats of the Calle de Zurbarán"
	W.add_child(self)
	_frame(ORIGIN, ALONG.normalized(), 0.0)
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.94, 0.82)), 0.17)
	_mats["ladrillo"] = Tex.mat("medieval_red_brick", Color(1.0, 0.7, 0.56))
	_mats["naranja"] = _glow(Tex.mat("painted_plaster_wall", Parts.col(0xd8925e)), 0.05)
	_mats["tapia"] = Tex.mat("painted_plaster_wall", Parts.col(0xcf9a6c))
	_mats["hormigon_patio"] = W._tmat(0xb4ada0, "asphalt", 3.6)
	_mats["losa"] = W._tmat(0xe6e2d8, "pavement", 2.0)
	paved += _lay_map(ccw(YARD), 0.022, "hormigon_patio")
	paved += _lay_map(ccw(PARKING), 0.022, "hormigon_patio")
	paved += _lay_map(ccw(RECESS), 0.03, "losa")
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	for q: Array in [YARD, PARKING, RECESS]:
		_no_furniture(ccw(q))
	_bloque_norte()
	for i in FRONTS.size():
		_frente(i)
	for q: Array in STEPS:
		_canto(q[0], q[1], q[2])
	_tapias()
	_azafran()
	home()
	_commit()

func _f(w: Vector2) -> Vector2:
	return _to_frame(w)

## the lowest and the highest ground along a line of the map
func _span(a: Vector2, b: Vector2) -> Vector2:
	var lo := INF
	var hi := -INF
	for i in 9:
		var h: float = MapData.height(a.lerp(b, i / 8.0))
		lo = minf(lo, h)
		hi = maxf(hi, h)
	return Vector2(lo, hi)

func _in(d: Vector3) -> void:
	_xf = _xf.translated_local(d)

# ---------------- the fronts on the yard ----------------
const SKIN := 0.05

func _canto(a: Vector2, b: Vector2, top: float) -> void:
	var y := _span(a, b)
	var ln := face(_f(a), _f(b))
	box(0.0, y.x - 0.4, -0.02, ln, top - y.x + 0.4, 0.02 + SKIN, "crema")
	box(0.0, y.x - 0.4, SKIN, ln, y.y + 0.62 - y.x + 0.4, 0.03, FOOT)
	_alero(0.0, ln, top, 0.45)
	home()

## the eave: tiles sloping out over the front, its boards under it
func _alero(x0: float, x1: float, top: float, out: float) -> void:
	roof([Vector3(x0, top + 0.05, out), Vector3(x1, top + 0.05, out), Vector3(x1, top + 0.34, -0.25), Vector3(x0, top + 0.34, -0.25)])
	quad(Vector3(x0, top - 0.02, SKIN), Vector3(x1, top - 0.02, SKIN), Vector3(x1, top - 0.02, out), Vector3(x0, top - 0.02, out), SOFFIT, Vector3.DOWN)
	quad(Vector3(x0, top - 0.02, out), Vector3(x1, top - 0.02, out), Vector3(x1, top + 0.05, out), Vector3(x0, top + 0.05, out), SOFFIT, Vector3(0, 0, 1))
	for s: float in [-1.0, 1.0]:
		var x := x0 if s < 0.0 else x1
		tri(Vector3(x, top - 0.02, SKIN), Vector3(x, top - 0.02, out), Vector3(x, top + 0.34, SKIN), SOFFIT, Vector3(s, 0, 0))
		tri(Vector3(x, top + 0.05, out), Vector3(x, top - 0.02, out), Vector3(x, top + 0.34, SKIN), SOFFIT, Vector3(s, 0, 0))

func _frente(i: int) -> void:
	var a: Vector2 = FRONTS[i][0]
	var b: Vector2 = FRONTS[i][1]
	var top: float = FRONTS[i][2]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5200 + i
	var y := _span(a, b)
	var ln := face(_f(a), _f(b))
	box(0.0, y.x - 0.4, -0.02, ln - 0.012, top - y.x + 0.4, 0.02 + SKIN, "crema")
	_in(Vector3(0, 0, SKIN))
	var foot := y.y + 0.62
	box(0.0, y.x - 0.4, 0.0, ln, foot - y.x + 0.4, 0.03, FOOT)
	var tall := (top - foot) / 3.0
	for q: Array in FRONTS[i][3]:
		var x: float = q[1]
		match String(q[0]):
			"t":
				_torre(x, y.x, foot, tall, top, rng)
			"s":
				_escalera(x, foot, tall, top)
			_:
				var wide := 1.55 if q[0] == "w" else 0.75
				for k in 3:
					_hueco(x - wide / 2.0, foot + k * tall + 0.92, wide, 1.2, k == 0, rng)
				if q[0] == "w":           # the vents of the half-sunk basement
					box(x - 0.45, foot - 0.4, 0.03, 0.9, 0.24, 0.012, 0x2a211d)
					for g in 6:
						box(x - 0.4 + g * 0.15, foot - 0.4, 0.042, 0.03, 0.24, 0.012, 0x7a6254)
	_in(Vector3(0, 0, -SKIN))
	_alero(0.0, ln, top, 0.45)
	home()

## a window in its orange frame, its blind part of the way down; bars on the lowest floor; now and then the box of an
## air conditioner beside it
func _hueco(x: float, y: float, w: float, h: float, bars: bool, rng: RandomNumberGenerator) -> void:
	windows += 1
	for q: Array in [[x - 0.13, y - 0.13, 0.13, h + 0.26], [x + w, y - 0.13, 0.13, h + 0.26], [x, y + h, w, 0.13], [x, y - 0.13, w, 0.13]]:
		box(q[0], q[1], 0.0, q[2], q[3], 0.045, TRIM)
	box(x, y, 0.0, w, h, 0.012, DARK)
	var down: float = [0.0, 0.25, 0.45, 0.7, 1.0][rng.randi() % 5]
	if down > 0.0:
		box(x, y + h * (1.0 - down), 0.012, w, h * down, 0.012, [0xf0ece2, 0xe3dccb, 0xd9cfba][rng.randi() % 3])
	if down < 1.0:
		var hh := h * (1.0 - down)
		for q: Array in [[x, y, 0.05, hh], [x + w - 0.05, y, 0.05, hh], [x + 0.05, y, w - 0.1, 0.05]]:
			box(q[0], q[1], 0.012, q[2], q[3], 0.02, ALU)
		if w > 1.0:
			box(x + w / 2.0 - 0.035, y + 0.05, 0.012, 0.07, hh - 0.05, 0.02, ALU)
	if bars:
		var n := roundi(w / 0.13)
		for i in n:
			box(x + w * (i + 0.5) / n - 0.009, y - 0.03, 0.07, 0.018, h + 0.06, 0.018, IRON)
		for v: float in [0.08, 0.5, 0.92]:
			box(x - 0.04, y + h * v, 0.045, w + 0.08, 0.025, 0.025, IRON)
	elif w > 1.0 and rng.randf() < 0.34:
		_aire(x + (0.1 if rng.randf() < 0.5 else w - 0.9), y - 0.85)

func _aire(x: float, y: float) -> void:
	box(x, y, 0.06, 0.8, 0.55, 0.28, 0xe8e6df)
	box(x + 0.09, y + 0.07, 0.34, 0.44, 0.41, 0.012, 0x9da09e)
	box(x + 0.1, y - 0.06, 0.0, 0.05, 0.06, 0.3, 0x8f8f8a)
	box(x + 0.65, y - 0.06, 0.0, 0.05, 0.06, 0.3, 0x8f8f8a)

## a tower of three balconies: a brick parapet each, some glazed in with white aluminium, some open with an awning
const TW := 2.6
const TD := 0.95
func _torre(x: float, lo: float, foot: float, tall: float, top: float, rng: RandomNumberGenerator) -> void:
	towers += 1
	var x0 := x - TW / 2.0
	for k in 3:
		var y := foot + k * tall - 0.12
		var up := y + 1.1                                           # the parapet's top
		var over := foot + (k + 1) * tall - 0.12 if k < 2 else top - 0.02
		box(x0 + 0.11, y + 0.012, 0.012, TW - 0.22, 0.13, TD - 0.122, 0xcbbfa9)                    # its floor
		box(x0, y, TD - 0.12, TW, 1.1, 0.12, "ladrillo")
		box(x0, y, 0.012, 0.12, 1.1, TD - 0.132, "ladrillo")
		box(x0 + TW - 0.12, y, 0.012, 0.12, 1.1, TD - 0.132, "ladrillo")
		box(x0 - 0.02, up, TD - 0.14, TW + 0.04, 0.05, 0.16, 0xc9a27e)
		var how := rng.randi() % 5
		if how < 3:                                                 # glazed in
			var hh := over - up - 0.05
			var gh := hh - 0.012
			box(x0 + 0.03, up + 0.05, TD - 0.07, TW - 0.06, gh, 0.012, 0x3d4c55 if how else 0xbfc7c4)
			for s: float in [x0 + 0.03, x0 + TW - 0.042]:
				box(s, up + 0.05, 0.0, 0.012, gh, TD - 0.07, 0x3d4c55)
			for m in 5:
				box(x0 + 0.02 + (TW - 0.1) * m / 4.0, up + 0.05, TD - 0.085, 0.06, hh, 0.05, ALU)
			for v: float in [0.0, 0.66, 1.0]:
				box(x0 + 0.02, up + 0.05 + (hh - 0.06) * v, TD - 0.08, TW - 0.04, 0.06, 0.05, ALU)
			for s: float in [x0 + 0.01, x0 + TW - 0.05]:
				box(s, up + 0.05, 0.4, 0.04, hh, 0.05, ALU)
		else:                                                       # open: the glass door behind, the awning, some washing
			box(x0 + 0.5, y + 0.14, 0.0, 1.6, 2.1, 0.02, DARK)
			for s: float in [0.5, 1.27, 2.04]:
				box(x0 + s, y + 0.14, 0.02, 0.06, 2.1, 0.02, ALU)
			box(x0 + 0.5, y + 2.24, 0.0, 1.6, 0.07, 0.04, ALU)
			if k < 2:
				box(x0, over - 0.1, 0.0, TW, 0.1, TD, 0xcbbfa9)
			if how == 3:
				var c: int = [0x3f6b4f, 0x8f7a52, 0x4d6e58][rng.randi() % 3]
				var h0 := over - 0.16
				quad(Vector3(x0 + 0.06, h0, TD - 0.1), Vector3(x0 + TW - 0.06, h0, TD - 0.1), Vector3(x0 + TW - 0.06, h0 - 0.55, TD + 0.35), Vector3(x0 + 0.06, h0 - 0.55, TD + 0.35), c, Vector3(0, 0.6, 0.8).normalized())
				quad(Vector3(x0 + 0.06, h0 - 0.02, TD - 0.1), Vector3(x0 + TW - 0.06, h0 - 0.02, TD - 0.1), Vector3(x0 + TW - 0.06, h0 - 0.57, TD + 0.35), Vector3(x0 + 0.06, h0 - 0.57, TD + 0.35), c, Vector3(0, -0.6, -0.8).normalized())
				box(x0 + 0.06, h0 - 0.72, TD + 0.35, TW - 0.12, 0.16, 0.012, c)
			else:
				box(x0 + 0.1, up + 0.02, TD + 0.06, TW - 0.2, 0.012, 0.012, 0xb9b9b4)
				var s := x0 + 0.2
				while s < x0 + TW - 0.7:
					var cw := rng.randf_range(0.32, 0.5)
					box(s, up - rng.randf_range(0.5, 0.78), TD + 0.055, cw, 0.5, 0.02, [0x33476e, 0xe9e7e2, 0x9a3f42, 0x8fa3b5][rng.randi() % 4])
					s += cw + 0.1
	_alero(x0 - 0.1, x0 + TW + 0.1, top + 0.012, TD + 0.3)
	var g := lo - 0.3
	solid(_xf * Vector3(x, (g + foot + 1.0) / 2.0, TD / 2.0), Vector3(TW, foot + 1.0 - g, TD), _xf.basis.get_euler().y)

## the strip of brick where a staircase is, with its small windows
func _escalera(x: float, foot: float, tall: float, top: float) -> void:
	box(x - 0.7, foot, 0.0, 1.4, top - foot - 0.02, 0.035, "ladrillo")
	for k in 3:
		box(x - 0.3, foot + k * tall + 1.3, 0.035, 0.6, 0.8, 0.012, DARK)
		for q: Array in [[-0.36, 1.24, 0.06, 0.92], [0.3, 1.24, 0.06, 0.92], [-0.3, 2.1, 0.6, 0.06], [-0.3, 1.24, 0.6, 0.06]]:
			box(x + q[0], foot + k * tall + q[1], 0.035, q[2], q[3], 0.03, ALU)

# ---------------- the north block ----------------
const LONG := 20.0
const WIDE := 9.92
const TOP := -7.41
const RISE := 2.1

## its street side (north) and its end on the Zurbarán, of orange render; and the roof
func _bloque_norte() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5290
	var y := _span(Vector2(620.58, 616.93), Vector2(639.76, 622.6))
	# the walls themselves (the map's are left unpainted): the yard front's skin goes on the first
	var ln := face(Vector2(0.0, -WIDE), Vector2(-LONG, -WIDE))
	box(0.0, y.x - 0.5, -0.25, ln, TOP - y.x + 0.5, 0.25, "naranja")
	var foot := y.y + 0.62
	var tall := (TOP - foot) / 3.0
	box(0.0, y.x - 0.5, 0.0, ln, foot - y.x + 0.5, 0.04, 0xf0e4c8)
	for x: float in [6.2, 9.0, 15.4]:                             # the cream bays
		box(x - 0.75, foot + 0.02, 0.0, 1.5, TOP - foot - 0.03, 0.02, "crema")
	for x: float in [2.6, 6.2, 9.0, 12.2, 15.4, 18.2]:
		for k in 3:
			var wide := 0.9 if x in [6.2, 9.0, 15.4] else 1.4
			if x == 9.0 and k == 0:                               # the door, up its steps
				box(x - 0.5, y.y + 0.5, 0.02, 1.0, 2.2, 0.03, 0x7a5a3a)
				box(x - 0.4, y.y + 1.5, 0.05, 0.8, 1.05, 0.012, DARK)
				for st in 3:
					box(x - 0.8 - 0.012 * st, y.x - 0.2 - 0.02 * st, 0.02 - 0.004 * st, 1.6 + 0.024 * st, y.y + 0.5 - 0.17 * st - y.x + 0.2 + 0.02 * st, 0.5 + 0.28 * st, 0xb8b0a2)
				continue
			_in(Vector3(0, 0, 0.02))
			_hueco(x - wide / 2.0, foot + k * tall + 0.95, wide, 1.2, k == 0, rng)
			_in(Vector3(0, 0, -0.02))
	_alero(0.0, ln, TOP, 0.45)
	# the end on the street: three small windows one over another, two with their air conditioners
	var e := _span(Vector2(639.76, 622.6), Vector2(636.94, 632.11))
	ln = face(Vector2(0.0, 0.0), Vector2(0.0, -WIDE))
	box(0.0, e.x - 0.5, -0.25, ln, TOP - e.x + 0.5, 0.25, "naranja")
	box(0.0, e.x - 0.5, 0.0, ln, e.y + 0.55 - e.x + 0.5, 0.04, 0xf0e4c8)
	for k in 3:
		var wy := foot + k * tall + 0.95
		_hueco(6.3, wy, 0.8, 1.2, false, rng)
		if k < 2:
			_aire(7.3, wy + 0.1)
	_alero(0.0, ln, TOP, 0.45)
	# behind the yard front
	face(Vector2(-LONG, 0.0), Vector2(0.0, 0.0))
	box(0.0, e.x - 0.9, -0.25, LONG, TOP - e.x + 0.9, 0.22, "naranja")
	home()
	# the roof: a hip at the street's end, and on into the roof of the next block at the other
	var o := 0.0
	var yy := TOP + 0.3
	var zm := -WIDE / 2.0
	var r0 := Vector3(-LONG - 2.6, yy + RISE, zm)
	var r1 := Vector3(-WIDE * 0.5, yy + RISE, zm)
	var a := Vector3(-LONG - 0.6, yy, o)
	var b := Vector3(0.0, yy, o)
	var c := Vector3(0.0, yy, -WIDE)
	var d := Vector3(-LONG - 0.6, yy, -WIDE)
	roof([a, b, r1, r0])
	roof([c, d, r0, r1])
	roof([b, c, r1])
	for q: Array in [[b, r1], [c, r1], [r0, r1]]:
		ridge(q[0], q[1])
	# a chimney with its cap, and an aerial
	box(-13.4, yy + 1.2, -4.0, 0.7, 1.9, 0.7, "crema")
	box(-13.5, yy + 3.1, -4.1, 0.9, 0.1, 0.9, 0xb0633f)
	drum(Vector3(-9.0, yy + 1.9, zm), 0.03, 0.02, 2.6, 0x9a9d9e, 6)
	for v: float in [3.6, 3.95, 4.25]:
		box(-9.6, yy + v, zm - 0.012, 1.2, 0.024, 0.024, 0x9a9d9e)

# ---------------- the low walls and their railings ----------------
const LOW := 0.85
const HIGH := 2.05

## a low wall on the map from a to b with the railing on it, in steps as the ground falls; solid
func _verja(a: Vector2, b: Vector2, step := 2.6) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / step))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var ln := face(_f(p), _f(q))
		box(0.0, y.x - 0.4, -0.12, ln, y.y + LOW - y.x + 0.4, 0.24, "tapia")
		box(-0.003, y.y + LOW, -0.14, ln + 0.006, 0.05, 0.28, 0xb98a63)
		_reja(0.0, ln, y.y + LOW + 0.05, y.y + HIGH)
		solid(_xf * Vector3(ln / 2.0, (y.x + y.y + HIGH) / 2.0, 0.0), Vector3(ln + 0.1, y.y + HIGH - y.x + 0.6, 0.24), _xf.basis.get_euler().y)
	home()
	feet.append(a)
	feet.append(b)

func _reja(x0: float, x1: float, y0: float, y1: float) -> void:
	var ln := x1 - x0
	box(x0 - 0.03, y0, -0.03, 0.06, y1 - y0 + 0.06, 0.06, RAIL)
	box(x0, y0 + 0.08, -0.018, ln, 0.035, 0.036, RAIL)
	box(x0, y1 - 0.2, -0.018, ln, 0.035, 0.036, RAIL)
	var n := maxi(1, roundi(ln / 0.17))
	for i in range(1, n):
		var x := x0 + ln * i / n
		box(x - 0.01, y0, -0.01, 0.02, y1 - y0 - 0.08, 0.02, RAIL)
		tri(Vector3(x - 0.032, y1 - 0.09, 0.0), Vector3(x + 0.032, y1 - 0.09, 0.0), Vector3(x, y1 + 0.03, 0.0), RAIL, Vector3(0, 0, 1))
		tri(Vector3(x - 0.032, y1 - 0.09, -0.004), Vector3(x + 0.032, y1 - 0.09, -0.004), Vector3(x, y1 + 0.03, -0.004), RAIL, Vector3(0, 0, -1))

func _poste_reja(p: Vector2, h := 2.15) -> void:
	home()
	var f := _f(p)
	var y: float = MapData.height(p)
	box(f.x - 0.08, y - 0.3, f.y - 0.08, 0.16, h + 0.3, 0.16, RAIL)
	solid(Vector3(f.x, y + h / 2.0, f.y), Vector3(0.18, h + 0.4, 0.18))

func _tapias() -> void:
	# the curve from the block's corner to the gate, and the gate for cars, shut: sheet below, bars above
	_verja(Vector2(637.05, 632.45), Vector2(638.3, 634.6))
	_verja(Vector2(638.3, 634.6), Vector2(639.5, 636.9))
	_verja(Vector2(639.5, 636.9), Vector2(640.4, 639.3))
	var g0 := Vector2(640.45, 639.5)
	var g1 := Vector2(641.27, 643.9)
	_poste_reja(g0)
	_poste_reja(g1)
	var y := _span(g0, g1)
	var ln := face(_f(g0), _f(g1))
	for i in 2:
		var x := 0.1 + i * (ln / 2.0 - 0.08)
		var w := ln / 2.0 - 0.13
		box(x, y.y + 0.06, -0.02, w, 0.62, 0.04, RAIL)
		_reja(x, x + w, y.y + 0.68, y.y + 1.95)
		box(x + w - 0.04, y.y + 0.06, -0.025, 0.05, 1.9, 0.05, RAIL)
	solid(_xf * Vector3(ln / 2.0, y.y + 0.9, 0.0), Vector3(ln, 2.6, 0.12), _xf.basis.get_euler().y)
	home()
	# along the street, down to the gate on foot, which stands open into the yard
	var s1 := Vector2(638.24, 669.3)
	_verja(Vector2(641.3, 644.1), s1)
	_poste_reja(s1)
	var hinge := Vector2(637.98, 671.0)
	_poste_reja(hinge)
	gate = (s1 + hinge) / 2.0
	var yg: float = MapData.height(hinge)
	face(_f(hinge), _f(hinge + Vector2(-1.35, -0.42)))
	box(0.09, yg + 0.12, -0.018, 1.3, 0.55, 0.036, RAIL)
	_reja(0.09, 1.39, yg + 0.67, yg + 1.95)
	home()
	_verja(hinge + Vector2(-0.02, 0.2), Vector2(637.88, 672.4))
	# the parking strip to the north: its rounded corner, the street's side up to the hut, and the wall at its back
	_verja(Vector2(640.35, 627.7), Vector2(641.6, 628.7))         # (a way in on foot is left by the block's wall)
	_verja(Vector2(641.6, 628.7), Vector2(642.65, 630.5))
	_verja(Vector2(642.65, 630.5), Vector2(644.95, 618.6))
	var a := Vector2(641.35, 617.15)
	var b := Vector2(615.4, 609.2)
	for i in 5:
		var p := a.lerp(b, i / 5.0)
		var q := a.lerp(b, (i + 1) / 5.0)
		var h := _span(p, q)
		var l := face(_f(q), _f(p))
		box(0.0, h.x - 0.4, -0.11, l, h.y + 2.2 - h.x + 0.4, 0.22, "crema")
		box(-0.003, h.y + 2.2, -0.15, l + 0.006, 0.07, 0.3, 0xb0633f)
		solid(_xf * Vector3(l / 2.0, (h.x + h.y + 2.2) / 2.0, 0.0), Vector3(l, h.y + 2.2 - h.x + 0.6, 0.22), _xf.basis.get_euler().y)
	home()
	feet.append(b)

## A saffron flower in a clay pot, in the corner at the back of the yard, behind the lowest balcony of the south side
## (proposed with the place; the user, 23 Dec 2026: «Esconde ahi un azafrán, visto bueno»). The pot stays.
func _azafran() -> void:
	home()
	saffron_spot = Vector2(601.97, 664.35)
	var q := _f(saffron_spot)
	var gy: float = MapData.height(saffron_spot) + 0.022
	drum(Vector3(q.x, gy, q.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(q.x, gy + 0.15, q.y), 0.12, 0.12, 0.022, 0x5a3a26, 10)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(q.x, gy + 0.12, q.y)
	add_child(flower)
	var game = W.get_parent()
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "zurbaran", "hidden": true})      # (hidden: Sistemas keeps count of these)
