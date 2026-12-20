extends "res://scripts/obra.gd"
## The wall round the big walled plot behind the old hostal (Catastro 5090002, Calle de Santa Ana 137; the map's
## ale_sa137 pieces stay as they are, the old stores inside it): the user, 7 December 2026, over the picture of the
## hostal seen from above: «faltaría el muro de ladrillo que lo rodea (en rojo, ubicación aproximada)». Their red line
## runs along the Calle de Santa Ana from the corner store (ale_sa137's low piece) to the west and turns up to the
## houses of the Máximo García de la Torre; the orthophoto shows the wall's line there (tools/casas/5090002VJ5659S).
## As the user's photos of 6 December from the pavement (Pretil's notes, hostal_camas/solar_usuario_1..3): panels of
## sandy blocks over a plinth of the same, a band of brick a little over half a metre up, a band of brick and a cap at
## the top, slim brick pilasters every few metres; a gate of green corrugated sheets between two brick piers; beside
## it a stretch of old brick, broken at the top, with a tag sprayed on it.
##
## Each run of the wall is a place of its own turned along it (levantar() hangs them on the world), so that what goes
## by a place's box (the dry plants of matojos.gd) sees a thin strip along the wall and not the whole plot.

const RUNS := [                 # [from, to] on the map, +z of each run out to the street
	[Vector2(803.0, 187.35), Vector2(803.2, 205.82)],          # up the Máximo García de la Torre, from mgt_2's corner
	[Vector2(803.2, 205.82), Vector2(850.95, 212.73)],         # along the Calle de Santa Ana, into the corner store
]
const ENDS := [Vector2(803.0, 187.4), Vector2(850.77, 206.36)]      # mgt_2's south-west corner, ale_sa137's store
const GATE := [6.1, 9.1]        # the green gate along the Santa Ana run (s from the corner)
const PIER := 0.5               # its brick piers
const BROKEN := [9.6, 13.8]     # the old brick, broken at the top, east of the gate
const STEP := 3.6               # about this far between the pilasters
const BAND := [0.55, 0.78]      # the brick band low down
const TOP_BAND := 1.92          # the brick band at the top...
const CAP := 2.065              # ...and the cap over it
const HIGH := 2.115
const PIL_H := 2.25             # the pilasters
const PIER_H := 2.6             # the gate's piers
const TAG := "costrola"         # a peña's tag on the old brick (assets/penas)
const CAPA := 0xc9c2b4          # the caps' concrete

var fits := false
var segments := 0               # stretches of block wall (self-test)
var pilasters := 0
var gate_done := false
var run := 0
var a0 := Vector2.ZERO
var u := Vector2.ZERO           # along the run
var n := Vector2.ZERO           # out of it, to the street
var len_run := 0.0

## builds the two runs on the world; [] if the map is not the expected one
static func levantar(world, kerbs := PackedFloat64Array()) -> Array:
	var found := 0
	for hd in MapData.houses:
		var hid := String(hd["id"])
		if hid != "mgt_2" and hid != "ale_sa137":
			continue
		for pc in hd["pieces"]:
			var raw: Array = pc["ring"]
			for i in range(0, raw.size(), 2):
				var p := Vector2(float(raw[i]), float(raw[i + 1]))
				for q: Vector2 in ENDS:
					if p.distance_to(q) < 0.12:
						found += 1
	if found < 2:
		push_warning("tapia_solar.gd: mgt_2 / ale_sa137 are not where the wall expects them")
		return []
	var out: Array = []
	for k in range(RUNS.size()):
		var t = load("res://scripts/tapia_solar.gd").new()
		t.build_run(world, k, kerbs)
		out.append(t)
	return out

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"bloque":           # the sandy blocks
			m = _glow(Tex.mat("granular_concrete", Color(1.08, 0.9, 0.66)), 0.08)
		"ladrillo":         # the bands and the pilasters, as the hostal's
			var nm := Tex.pick("brick_orange")
			if nm != "":
				m = Tex.mat(nm, Color(1.18, 0.9, 0.74) if Tex.info(nm.get_slice("@", 0))["tint"] else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(1.18, 0.9, 0.74)
				m = bm
		"ladrillo_viejo":   # the old stretch, darker and duller
			var no := Tex.pick("brick_orange")
			if no != "":
				m = Tex.mat(no, Color(0.98, 0.74, 0.6) if Tex.info(no.get_slice("@", 0))["tint"] else Color(0.86, 0.8, 0.76))
			else:
				m = Tex.mat("medieval_red_brick", Color(1.0, 0.86, 0.78))
		"chapa_verde":      # the gate's sheets (casas.gd's corrugated sheet, painted green and gone rusty)
			var um := StandardMaterial3D.new()
			var cs: Variant = load("res://scripts/casas.gd")
			um.albedo_texture = cs._uralita_tex()
			um.albedo_color = Color(0.62, 0.86, 0.36)
			um.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			um.roughness = 0.95
			um.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = um
		"baldosa":         # the pavement's slabs, the world's own colour
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"tag":
			var tm := StandardMaterial3D.new()
			tm.albedo_texture = load("res://assets/penas/%s.png" % TAG)
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			tm.alpha_scissor_threshold = 0.4
			tm.albedo_color = Color(0.9, 0.9, 0.9)
			tm.roughness = 0.9
			m = tm
		_:
			return super(key)
	_mats[key] = m
	return m

func build_run(world, k: int, kerbs := PackedFloat64Array()) -> void:
	W = world
	run = k
	a0 = RUNS[k][0]
	var b: Vector2 = RUNS[k][1]
	len_run = a0.distance_to(b)
	u = (b - a0) / len_run
	n = Vector2(-u.y, u.x)
	level = MapData.height(a0)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(a0.x, level, a0.y))
	name = "TapiaSolar%d" % k
	W.add_child(self)
	fits = true
	if k == 0:
		var marks := _marks(0.0, len_run - 0.15)          # (its end in the corner's pilaster)
		_pilaster(0.16, 0.32, 0.155)
		for i in range(marks.size() - 1):
			_stretch(marks[i], marks[i + 1])
		for i in range(1, marks.size() - 1):
			_pilaster(marks[i], 0.32, 0.155)
	else:
		_pilaster(0.0, 0.4, 0.2)                                     # the corner
		_stretch(0.0, GATE[0] - PIER + 0.06)
		_pilaster((GATE[0] - PIER) / 2.0, 0.32, 0.155)
		_gate()
		_broken(BROKEN[0] - 0.02, BROKEN[1])
		var marks := _marks(BROKEN[1], len_run)
		for i in range(marks.size() - 1):
			_stretch(marks[i], marks[i + 1])
		for i in range(marks.size() - 1):
			_pilaster(marks[i], 0.32, 0.155)
		_acera(kerbs)
	home()
	_commit()

# ---------------- shared ----------------
## where the pilasters stand from s0 to s1, about STEP apart (both ends included)
func _marks(s0: float, s1: float) -> Array:
	var k := maxi(1, int(round((s1 - s0) / STEP)))
	var out: Array = []
	for i in range(k + 1):
		out.append(s0 + (s1 - s0) * i / k)
	return out

## the map's point at s along the run, d out of it
func _at(s: float, d: float) -> Vector2:
	return a0 + u * s + n * d

## the ground there (the pavement's top on the street side), over this run's own level
func _g(s: float, d := 0.35) -> float:
	return MapData.foot(_at(s, d)) - level

## the lowest ground under the wall from s0 to s1, over the level
func _low(s0: float, s1: float) -> float:
	var lo := INF
	for s: float in [s0, (s0 + s1) / 2.0, s1]:
		for d: float in [-0.4, 0.0, 0.4]:
			lo = minf(lo, MapData.height(_at(s, d)) - level)
	return lo

# ---------------- the block wall ----------------
## a stretch of block wall from s0 to s1 (its ends hidden in the pilasters), stepped to the ground of its middle
func _stretch(s0: float, s1: float) -> void:
	var g := (_g(s0) + _g(s1)) / 2.0
	var lo := _low(s0, s1) - 0.3
	var a := s0 + 0.02                # (2 cm into the pilasters' middles each side: no end meets another end or a face)
	var w := s1 - s0 - 0.04
	box(a, lo, -0.11, w, g + TOP_BAND + 0.01 - lo, 0.22, "bloque")
	box(a - 0.008, g + BAND[0], -0.13, w + 0.016, BAND[1] - BAND[0], 0.26, "ladrillo")
	box(a - 0.008, g + TOP_BAND, -0.13, w + 0.016, CAP - TOP_BAND + 0.003, 0.26, "ladrillo")
	box(a - 0.016, g + CAP, -0.14, w + 0.032, HIGH - CAP, 0.28, CAPA)
	_prism([Vector2(s0, -0.16), Vector2(s1, -0.16), Vector2(s1, 0.16), Vector2(s0, 0.16)], lo, g + HIGH + 0.4)
	segments += 1

## a brick pilaster at s, `w` along the wall, `half` out of each face, a concrete cap on it
func _pilaster(s: float, w: float, half: float) -> void:
	var g := maxf(_g(s - w / 2.0), _g(s + w / 2.0))
	var lo := _low(s - w / 2.0, s + w / 2.0) - 0.3
	box(s - w / 2.0, lo, -half, w, g + PIL_H - lo, half * 2.0, "ladrillo")
	box(s - w / 2.0 - 0.03, g + PIL_H - 0.004, -half - 0.03, w + 0.06, 0.06, half * 2.0 + 0.06, CAPA)
	pilasters += 1

# ---------------- the gate ----------------
## two brick piers, stepped caps, the two leaves of green sheet in a frame of tube, shut
func _gate() -> void:
	for pr: Array in [[GATE[0] - PIER, GATE[0]], [GATE[1], GATE[1] + PIER]]:
		var p0: float = pr[0]
		var p1: float = pr[1]
		var g := maxf(_g(p0), _g(p1))
		var lo := _low(p0, p1) - 0.3
		box(p0, lo, -0.25, p1 - p0, g + PIER_H - lo, 0.5, "ladrillo")
		box(p0 - 0.04, g + PIER_H - 0.004, -0.29, p1 - p0 + 0.08, 0.07, 0.58, "ladrillo")      # a course out...
		box(p0 + 0.06, g + PIER_H + 0.062, -0.19, p1 - p0 - 0.12, 0.12, 0.38, "ladrillo")      # ...a step back...
		box(p0 + 0.02, g + PIER_H + 0.178, -0.23, p1 - p0 - 0.04, 0.05, 0.46, CAPA)            # ...and the cap
		_prism([Vector2(p0, -0.25), Vector2(p1, -0.25), Vector2(p1, 0.25), Vector2(p0, 0.25)], lo, g + PIER_H + 0.5)
	var a := GATE[0] + 0.01
	var b := GATE[1] - 0.01
	var g0 := _g((a + b) / 2.0) + 0.04
	var top := g0 + 2.2
	var mid := (a + b) / 2.0
	var tube := 0x3f5a2c
	for lf: Array in [[a, mid - 0.01], [mid + 0.01, b]]:
		var x0: float = lf[0]
		var x1: float = lf[1]
		quad(Vector3(x0 + 0.04, g0 + 0.04, 0.0), Vector3(x1 - 0.04, g0 + 0.04, 0.0), Vector3(x1 - 0.04, top - 0.04, 0.0), Vector3(x0 + 0.04, top - 0.04, 0.0),
			"chapa_verde", Vector3(0, 0, 1), [Vector2(x0 * 1.6, 2.2 * 1.0), Vector2(x1 * 1.6, 2.2 * 1.0), Vector2(x1 * 1.6, 0.0), Vector2(x0 * 1.6, 0.0)])
		box(x0, g0, -0.025, 0.045, top - g0, 0.05, tube)
		box(x1 - 0.045, g0, -0.025, 0.045, top - g0, 0.05, tube)
		box(x0 + 0.045, g0, -0.022, x1 - x0 - 0.09, 0.045, 0.044, tube)
		box(x0 + 0.045, top - 0.045, -0.022, x1 - x0 - 0.09, 0.045, 0.044, tube)
		box(x0 + 0.045, g0 + 1.05, 0.004, x1 - x0 - 0.09, 0.04, 0.03, tube)     # (a rail across, on the street side)
	box(mid - 0.12, g0 + 1.0, 0.035, 0.24, 0.05, 0.04, 0x2a2622)               # the bolt
	_prism([Vector2(a, -0.06), Vector2(b, -0.06), Vector2(b, 0.06), Vector2(a, 0.06)], g0 - 0.5, top + 0.3)
	gate_done = true

# ---------------- the old brick ----------------
## a stretch of old brick from s0 to s1, its top broken in steps, a tag on its street face
func _broken(s0: float, s1: float) -> void:
	var tops := [2.32, 2.02, 1.66, 1.78, 1.9, 2.12]
	var k := tops.size()
	var w := (s1 - s0) / k
	var g := (_g(s0) + _g(s1)) / 2.0
	var lo := _low(s0, s1) - 0.3
	for i in range(k):
		var x0 := s0 + i * w
		box(x0, lo, -0.12, w, g + float(tops[i]) - lo, 0.24, "ladrillo_viejo")
		if i % 2 == 1:                                                      # a loose brick or two left on the break
			box(x0 + w * 0.3, g + float(tops[i]), -0.07, 0.24, 0.07, 0.12, "ladrillo_viejo")
	# its tag, a hand over the pavement
	var tx := s0 + 0.5
	var tw := minf(2.4, s1 - s0 - 1.0)
	var th := tw * 0.5
	var ty := g + 0.45
	quad(Vector3(tx, ty, 0.124), Vector3(tx + tw, ty, 0.124), Vector3(tx + tw, ty + th, 0.124), Vector3(tx, ty + th, 0.124), "tag", Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	_prism([Vector2(s0, -0.12), Vector2(s1, -0.12), Vector2(s1, 0.12), Vector2(s0, 0.12)], lo, g + 2.6)

# ---------------- the pavement up to it ----------------
## The Santa Ana's pavement runs up to the wall (the user's photos: tiles from the kerb to its foot, nothing growing
## there). The town's pavement ribbon does not reach so far, so the slabs are laid from the wall's face out to KERB_GAP
## short of the asphalt, over the ribbon (4 mm over its sheet, which is drawn PAVEMENT_DOWN under the ground) and over
## the bare ground behind it; people walk on their top (MapData.decks, as tinf_mural.gd's pavement)
const KERB_GAP := 0.6
const SLAB_UP := -0.056
var paved := 0.0                # the area laid (self-test)
var slab_decks: Array = []

func _slab_y(s: float, d: float) -> float:
	return MapData.height(_at(s, d)) - level + SLAB_UP

## Only the road search is expensive. Replay its widths at full precision,
## then place the real paving and decks in their normal construction order.
static func prepare_kerbs() -> PackedFloat64Array:
	var origin: Vector2 = RUNS[1][0]
	var end: Vector2 = RUNS[1][1]
	var length := origin.distance_to(end)
	var axis := (end - origin) / length
	var outward := Vector2(-axis.y, axis.x)
	var k := maxi(1, int(ceil(length / 2.0)))
	var widths := PackedFloat64Array()
	for i in range(k + 1):
		widths.append(_to_kerb(origin, axis, outward, length * i / k))
	return widths

func _acera(kerbs: PackedFloat64Array) -> void:
	var k := maxi(1, int(ceil(len_run / 2.0)))
	var use_kept := kerbs.size() == k + 1
	for width in kerbs:
		if not is_finite(width) or width < 0.15 or width > 12.1:
			use_kept = false
			break
	var prev: Array = []
	for i in range(k + 1):
		var s := len_run * i / k
		var row := [s, kerbs[i] if use_kept else _to_kerb(a0, u, n, s)]
		if not prev.is_empty() and (float(prev[1]) > 0.45 or float(row[1]) > 0.45):
			var s0: float = prev[0]
			var d0: float = prev[1]
			var s1: float = row[0]
			var d1: float = row[1]
			var y00 := _slab_y(s0, 0.15)
			var y01 := _slab_y(s0, d0)
			var y11 := _slab_y(s1, d1)
			var y10 := _slab_y(s1, 0.15)
			quad(Vector3(s0, y00, 0.15), Vector3(s0, y01, d0), Vector3(s1, y11, d1), Vector3(s1, y10, 0.15), "baldosa", Vector3.UP)
			paved += (s1 - s0) * ((d0 + d1) / 2.0 - 0.15)
			var ring := PackedVector2Array([_at(s0, 0.15), _at(s0, d0), _at(s1, d1), _at(s1, 0.15)])
			var mid := (ring[0] + ring[1] + ring[2] + ring[3]) / 4.0
			var reach := (s1 - s0) / 2.0 + maxf(d0, d1) + 0.5
			var ya := (y00 + y01) / 2.0 + level
			var yb := (y10 + y11) / 2.0 + level
			var across := ((y01 + y11) - (y00 + y10)) / 2.0 / maxf(0.01, (d0 + d1) / 2.0 - 0.15)     # (the pavement falls to the kerb)
			slab_decks.append({"o": mid, "poly": ring, "r2": reach * reach, "top": (ya + yb) / 2.0, "grad": u * ((yb - ya) / maxf(0.01, s1 - s0)) + n * across})
		prev = row
	MapData.decks = slab_decks + MapData.decks       # (a new array: MapData indexes its decks again)

## how far out from the wall at s the slabs go: straight out, until KERB_GAP short of the asphalt (straight out, not
## to the nearest street: at the corner the Máximo's asphalt is nearer, and the Santa Ana's pavement left a wedge of dirt)
static func _to_kerb(origin: Vector2, axis: Vector2, outward: Vector2, s: float) -> float:
	var d := 0.15
	while d < 12.0:
		var q := origin + axis * s + outward * (d + 0.1)
		var nr: Dictionary = MapData.nearest_road(q)
		if not nr.is_empty() and q.distance_to(nr["p"]) - MapData.fitted_hw(nr["seg"]) < KERB_GAP:
			break
		d += 0.1
	return d
