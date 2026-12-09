extends "res://scripts/obra.gd"
## The abandoned skeleton of a block of flats on the Calle de Don Pedro de Castilla, on the plot north-east of its
## narrow stretch, between the house of the Florido's corner (flo_x3) and the long yards of dpc_8d (the user, 9
## December 2026, through Texturas: «pasale Pedro Castilla a Pretil»). Building stopped at the frame: three floors
## of bare concrete pillars and slabs, the stair's wells left open, the iron of the next pillars sticking up from
## the top; the ground floor walled up in hollow red brick, a row of air holes along its top, the green wooden gate
## with a white leaf beside it, the meter box on its little stand of brick. On the first open floor the green steel
## props still hold up the slab above.
## Nothing of it is in the Catastro and the map has the plot empty: its outline is measured on the orthophoto (the
## top slab with its two wells, PNOA 2024, the plot's grid of 10 m) and on flo_x3's west wall, which it runs along.
## Left out: every scrawl on its bricks (some are hateful symbols), and the "for sale" sign with its phone number.
##
## Sources: Street View, 2013 (the only one on that stretch: the gate, the bricks, the props, the slabs from below),
## the orthophoto (the slab is still there). Measured on the photos' proportions.
##
## Frame: face(WEST, SOUTH): x along the front from its west corner, +z out to the street, the plot at z < 0.

# the plot's corners (the town's x, z): the front from WEST to SOUTH, its back from NORTH to EAST
const WEST := Vector2(-638.22, 40.8)
const SOUTH := Vector2(-621.69, 50.75)     # (10 cm short of flo_x3's west corner: its wall is that house's)
const NORTH := Vector2(-630.49, 27.95)
const EAST := Vector2(-613.95, 37.9)
const NEIGHBOURS := ["flo_x3", "flo_x3t", "dpc_8d"]

const LONG := 19.3                         # the front, x
const DEPTH := 15.0                        # front to back, -z
const PX := [0.15, 4.85, 9.65, 14.45, 19.15]        # the pillars' middles along the front...
const PZ := [-0.15, -5.0, -10.0, -14.85]             # ...and back from it
const PIL := 0.3                           # a pillar's side
const TOPS := [3.3, 6.2, 9.1]              # the slabs' tops over the level
const SLAB := 0.3                          # a slab's thickness
const BEAM := 0.32                         # how far the beams hang under the slabs
const BEAM_W := 0.26
const IN := 0.01                           # the slabs and beams this far in from the pillars' outer faces
const WALL_TOP := TOPS[0] - SLAB - BEAM    # the bricks of the ground floor up to the beams
const WALL_IN := 0.05                      # the bricks' outer face this far behind the pillars'
const WALL_T := 0.14
# the slabs' holes: the stair's well and the narrow shaft beside it (x0, x1, z0, z1)
const HOLES := [[5.4, 8.0, -8.9, -6.3], [13.2, 16.6, -8.7, -7.4]]
const GATE_BAY := 1                        # the gate fills the second bay of the front

const HORMIGON := 0xc8c4bc
const VERDE := 0x4f8a5c
const HIERRO_O := 0x6a3e26                 # the rusted iron left sticking up
const PUNTAL := 0x3c8a50                   # the props' green paint

var fits := false
var pillars := 0
var slabs := 0
var wells := 0
var ribs := 0
var irons := 0
var props := 0
var gates := 0
var gate_spot: Array = []                  # [middle on the map, out (unit), foot over the level]
var clear_by := 99.0                       # how far it keeps from its neighbours' walls (m)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"hormigon":         # the bare concrete of the frame
			m = _glow(Tex.mat("granular_concrete", Color(0.84, 0.82, 0.78)), 0.06)
		"ladrillo":         # the hollow red bricks of the ground floor
			m = Tex.mat("brick_wall_003@1.7", Color(1.0, 0.9, 0.9))   # (bigger bricks than the town's, paler)
		"solera":           # the concrete floor of the ground floor
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		_:
			return super(key)
	_mats[key] = m
	return m

static func levantar(world) -> Node3D:
	var e = load("res://scripts/dpc_esqueleto.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "EsqueletoDonPedro"
	# it keeps clear of the houses round it
	var mine := PackedVector2Array([WEST, NORTH, EAST, SOUTH])
	fits = true
	for hd in MapData.houses:
		var hid := String(hd["id"])
		var raw: Array = hd["pieces"][0]["ring"]
		var ring := PackedVector2Array()
		for i in range(0, raw.size(), 2):
			ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
		var near := false
		for q: Vector2 in ring:
			if q.distance_to(WEST) < 40.0:
				near = true
		if not near:
			continue
		if not Geometry2D.intersect_polygons(mine, ring).is_empty():
			fits = false
			push_warning("dpc_esqueleto.gd: the skeleton's plot runs into the house %s" % hid)
		if hid in NEIGHBOURS:
			for i in range(ring.size()):
				for c: Vector2 in mine:
					clear_by = minf(clear_by, Geometry2D.get_closest_point_to_segment(c, ring[i], ring[(i + 1) % ring.size()]).distance_to(c))
	# its level: the middle of the ground along its front
	var lows := 99.0
	var highs := -99.0
	for t in range(7):
		var hh := MapData.height(WEST.lerp(SOUTH, t / 6.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	level = (lows + highs) / 2.0
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	face(WEST, SOUTH)
	_pilares()
	for k in range(TOPS.size()):
		_forjado(k)
	_planta_baja()
	_escaleras()
	_puntales()
	_esperas()
	home()
	_commit()
	_prism([WEST, NORTH, EAST, SOUTH], -2.0, TOPS[0])

## where people stand before the front, x along it, `out` m out, over the level
func _pie(x: float, out := 0.5) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, out)
	return MapData.foot(Vector2(p.x, p.z)) - level

# ---------------- the frame ----------------
func _pilares() -> void:
	for x: float in PX:
		for z: float in PZ:
			var y := -1.2
			for k in range(TOPS.size()):
				var top: float = TOPS[k] - SLAB
				box(x - PIL / 2.0, y, z - PIL / 2.0, PIL, top - y, PIL, "hormigon")
				pillars += 1
				y = TOPS[k]

## the x-runs of solid slab in a band of z, round the holes
func _runs(z0: float, z1: float) -> Array:
	var runs: Array = [[IN, LONG - IN]]
	for hl: Array in HOLES:
		if float(hl[2]) < z1 - 0.001 and float(hl[3]) > z0 + 0.001:
			var next: Array = []
			for r: Array in runs:
				var a: float = r[0]
				var b: float = r[1]
				if float(hl[1]) <= a or float(hl[0]) >= b:
					next.append(r)
					continue
				if float(hl[0]) > a:
					next.append([a, float(hl[0])])
				if float(hl[1]) < b:
					next.append([float(hl[1]), b])
			runs = next
	return runs

## the z-runs of solid slab along a line of x, round the holes
func _zruns(x: float) -> Array:
	var runs: Array = [[-DEPTH + IN, -IN]]
	for hl: Array in HOLES:
		if x > float(hl[0]) and x < float(hl[1]):
			var next: Array = []
			for r: Array in runs:
				if float(hl[2]) > float(r[0]):
					next.append([float(r[0]), float(hl[2]) - 0.004])     # (a hair short of the well's edge)
				if float(hl[3]) < float(r[1]):
					next.append([float(hl[3]) + 0.004, float(r[1])])
			runs = next
	return runs

## one floor's slab: its plate round the wells, the beams under it along the pillars' lines and round its edge, the
## joists' ribs between them
func _forjado(k: int) -> void:
	var top: float = TOPS[k]
	var y0 := top - SLAB
	var zs: Array = [-DEPTH + IN, -IN]
	for hl: Array in HOLES:
		zs.append(float(hl[2]))
		zs.append(float(hl[3]))
	zs.sort()
	for i in range(zs.size() - 1):
		var z0: float = zs[i]
		var z1: float = zs[i + 1]
		if z1 - z0 < 0.001:
			continue
		for r: Array in _runs(z0, z1):
			box(float(r[0]), y0, z0, float(r[1]) - float(r[0]), SLAB, z1 - z0, "hormigon")
	slabs += 1
	if k == 0:
		wells += HOLES.size()
	# the beams: along the front at each line of pillars (their faces 2 cm in from the pillars' sides), and the
	# edge beams along the two sides
	var yb := y0 - BEAM
	for z: float in PZ:
		var bz: float = clampf(z - BEAM_W / 2.0, -DEPTH + IN, -IN - BEAM_W)
		for i in range(PX.size() - 1):
			var xa: float = float(PX[i]) + PIL / 2.0
			var xb: float = float(PX[i + 1]) - PIL / 2.0
			box(xa, yb, bz, xb - xa, BEAM, BEAM_W, "hormigon")
	for x: float in [PX[0], PX[PX.size() - 1]]:
		var bx: float = clampf(x - BEAM_W / 2.0, IN, LONG - IN - BEAM_W)
		for i in range(PZ.size() - 1):
			var za: float = float(PZ[i + 1]) + PIL / 2.0
			var zb: float = float(PZ[i]) - PIL / 2.0
			box(bx, yb, za, BEAM_W, BEAM, zb - za, "hormigon")
	# the ribs of the joists under the plate, front to back between the beams (in 6 mm from the plate's underside
	# would leave a gap: they hang from it, their tops in it)
	var x := 0.75
	while x < LONG - 0.5:
		var near := false
		for px: float in PX:
			if absf(x - px) < 0.3:
				near = true
		if not near:
			for r: Array in _zruns(x):
				for i in range(PZ.size() - 1):
					var za: float = maxf(float(r[0]), float(PZ[i + 1]) + BEAM_W / 2.0 + 0.004)
					var zb: float = minf(float(r[1]), float(PZ[i]) - BEAM_W / 2.0 - 0.004)
					if zb - za > 0.2:
						box(x - 0.06, y0 - 0.07, za, 0.12, 0.074, zb - za, "hormigon")
						ribs += 1
		x += 0.72

# ---------------- the ground floor, walled up ----------------
## the hollow bricks between the pillars all round, the gate in the front's second bay, the meter box, the air holes
func _planta_baja() -> void:
	# the floor inside (seen down the wells)
	box(IN, -0.4, -DEPTH + IN, LONG - 2.0 * IN, 0.45, DEPTH - 2.0 * IN, "solera")
	# the front (+z), the back (-z), the west end (x 0) and the east end (x LONG): bays between the pillars
	for i in range(PX.size() - 1):
		var xa: float = float(PX[i]) + PIL / 2.0
		var xb: float = float(PX[i + 1]) - PIL / 2.0
		if i != GATE_BAY:
			_pano(Vector3(xa, 0.0, -WALL_IN - WALL_T), Vector3(xb, 0.0, -WALL_IN), 1)
		_pano(Vector3(xa, 0.0, -DEPTH + WALL_IN), Vector3(xb, 0.0, -DEPTH + WALL_IN + WALL_T), -1)
	for i in range(PZ.size() - 1):
		var za: float = float(PZ[i + 1]) + PIL / 2.0
		var zb: float = float(PZ[i]) - PIL / 2.0
		_pano(Vector3(WALL_IN, 0.0, za), Vector3(WALL_IN + WALL_T, 0.0, zb), -2)
		_pano(Vector3(LONG - WALL_IN - WALL_T, 0.0, za), Vector3(LONG - WALL_IN, 0.0, zb), 2)
	_porton()
	_contador_e()

## a panel of bricks from a to b (x and z; the wall's foot well under the ground, its top under the beam) and the
## air holes along its top on its outer face (`side`: 1 +z, -1 -z, 2 +x, -2 -x)
func _pano(a: Vector3, b: Vector3, side: int) -> void:
	box(a.x, -1.5, a.z, b.x - a.x, WALL_TOP + 1.5, b.z - a.z, "ladrillo")
	var run := (b.x - a.x) if absi(side) == 1 else (b.z - a.z)
	var n := int((run - 0.2) / 0.3)
	for row in range(2):
		var y := WALL_TOP - 0.3 - row * 0.2
		for t in range(n):
			if row == 1 and t % 3 != 1:
				continue
			var s := 0.1 + (run - 0.2) * (t + 0.5) / n - 0.065 + (0.15 if row == 1 else 0.0)
			if s + 0.13 > run - 0.05:
				continue
			match side:
				1:
					box(a.x + s, y, b.z, 0.13, 0.09, 0.004, 0x1c1612)
				-1:
					box(a.x + s, y, a.z - 0.004, 0.13, 0.09, 0.004, 0x1c1612)
				2:
					box(b.x, y, a.z + s, 0.004, 0.09, 0.13, 0x1c1612)
				-2:
					box(a.x - 0.004, y, a.z + s, 0.004, 0.09, 0.13, 0x1c1612)

## the gate: a white leaf of sheet on the left, the two green leaves of planks, shut, a dark gap over them to the beam
func _porton() -> void:
	var xa: float = float(PX[GATE_BAY]) + PIL / 2.0
	var xb: float = float(PX[GATE_BAY + 1]) - PIL / 2.0
	var mid := (xa + xb) / 2.0
	var foot := _pie(mid) + 0.004
	var top := 2.55
	var z := -0.2
	box(xa, top, z - 0.3, xb - xa, WALL_TOP - top, 0.02, 0x14110e)                 # the dark gap over it
	var wl := 0.72
	box(xa, foot, z, wl, top - foot, 0.04, 0xe8e6e0)                             # the white leaf
	box(xa + 0.08, foot + 0.1, z + 0.04, 0.012, top - foot - 0.2, 0.006, 0xc8c6c0)
	var gw := (xb - xa - wl) / 2.0
	for k in range(2):
		var x0 := xa + wl + k * gw
		box(x0, foot, z, gw, top - foot, 0.05, VERDE)
		var np := 7
		for p in range(1, np):
			box(x0 + gw * p / np - 0.006, foot + 0.02, z + 0.05, 0.012, top - foot - 0.04, 0.004, 0x3a6a46)
		for y: float in [foot + 0.25, foot + (top - foot) * 0.55, top - 0.2]:
			box(x0 + 0.05, y, z + 0.054, gw - 0.1, 0.1, 0.03, 0x447a52)         # its rails (over the planks' lines)
	box(xa + wl + gw - 0.01, foot, z + 0.05, 0.02, top - foot, 0.04, 0x2e4a36)   # the leaves' meeting
	box(xa + wl + gw - 0.18, foot + 1.1, z + 0.08, 0.06, 0.18, 0.03, 0x6a6a66)  # the lock
	# the sides of the bay down to the gate (the pillars' insides show already)
	var m3: Vector3 = _xf * Vector3(mid, 0.0, 0.0)
	var o3: Vector3 = _xf.basis * Vector3(0.0, 0.0, 1.0)
	gate_spot = [Vector2(m3.x, m3.z), Vector2(o3.x, o3.z).normalized(), foot]
	gates += 1

## the glazed meter box let into the bricks right of the gate, on its little stand of brick
func _contador_e() -> void:
	var x0: float = float(PX[GATE_BAY + 1]) + PIL / 2.0 + 0.25
	var f := _pie(x0 + 0.3)
	box(x0, f - 0.3, -WALL_IN, 0.6, 0.85 + 0.3, 0.3, "ladrillo")             # its stand, out from the wall
	box(x0 + 0.08, f + 0.85, -WALL_IN - 0.06, 0.44, 0.5, 0.12, 0x9a9c98)
	box(x0 + 0.12, f + 0.9, -WALL_IN + 0.06, 0.36, 0.4, 0.006, 0x7a8890)       # its window
	box(x0 + 0.16, f + 0.98, -WALL_IN + 0.066, 0.28, 0.12, 0.004, 0x2a2a2c)    # the meters behind it

# ---------------- what is left of the building of it ----------------
## the stairs: two flights in the well between each floor and the next, a landing at the back
func _escaleras() -> void:
	var hl: Array = HOLES[0]
	var x0: float = float(hl[0]) + 0.05
	var x1: float = float(hl[1]) - 0.05
	var zf: float = float(hl[3]) - 0.05
	var zb: float = float(hl[2]) + 0.05
	var fw := (x1 - x0) / 2.0 - 0.05
	for k in range(TOPS.size() - 1):
		var y0: float = TOPS[k]
		var y2: float = TOPS[k + 1]
		var ym := (y0 + y2) / 2.0
		var land := 1.0
		# the landing at the back of the well
		box(x0, ym - 0.18, zb, x1 - x0, 0.18, land, "hormigon")
		# up from the floor going back, then up again coming forward
		bar(Vector3(x0 + fw / 2.0, y0 - 0.09, zf), Vector3(x0 + fw / 2.0, ym - 0.09, zb + land), fw, 0.18, "hormigon")
		bar(Vector3(x1 - fw / 2.0, ym - 0.09, zb + land), Vector3(x1 - fw / 2.0, y2 - 0.09, zf), fw, 0.18, "hormigon")
		var nst := 9
		var tread := (zf - zb - land) / nst
		for st in range(nst):                             # the steps on the flights (end to end, a hair in from the sides)
			var t := (st + 0.5) / nst
			var za := lerpf(zf, zb + land, t)
			var ya := lerpf(y0, ym, t)
			box(x0 + 0.004, ya - 0.02, za - tread / 2.0, fw - 0.008, 0.17, tread, "hormigon")
			var zc := lerpf(zb + land, zf, t)
			var yc := lerpf(ym, y2, t)
			box(x1 - fw + 0.004, yc - 0.02, zc - tread / 2.0, fw - 0.008, 0.17, tread, "hormigon")

## the green steel props still standing on the first open floor, under the slab above
func _puntales() -> void:
	var y0: float = TOPS[0]
	var y1: float = TOPS[1] - SLAB
	for q in [[1.2, -1.4], [2.4, -1.6], [3.5, -1.3], [1.5, -3.2], [2.8, -3.4], [3.9, -3.0], [10.6, -2.2], [12.0, -2.5]]:
		var x: float = q[0]
		var z: float = q[1]
		box(x - 0.08, y0, z - 0.08, 0.16, 0.012, 0.16, 0x4a4a48)                 # its foot plate
		box(x - 0.025, y0 + 0.012, z - 0.025, 0.05, (y1 - y0) * 0.55, 0.05, PUNTAL)
		box(x - 0.018, y0 + 0.012 + (y1 - y0) * 0.55, z - 0.018, 0.036, (y1 - y0) * 0.45 - 0.024, 0.036, PUNTAL)
		box(x - 0.08, y1 - 0.012, z - 0.08, 0.16, 0.012, 0.16, 0x4a4a48)          # its head plate
		props += 1

## the iron left sticking up from the top for the next floor's pillars, rusted
func _esperas() -> void:
	var y: float = TOPS[TOPS.size() - 1]
	for x: float in PX:
		for z: float in PZ:
			for q in [[-0.09, -0.09], [0.09, -0.09], [0.09, 0.09], [-0.09, 0.09]]:
				var h := 0.65 + 0.12 * sin(x * 3.1 + z * 1.7 + float(q[0]) * 20.0)
				bar(Vector3(x + float(q[0]), y, z + float(q[1])), Vector3(x + float(q[0]) * 1.4, y + h, z + float(q[1]) * 1.4), 0.018, 0.018, HIERRO_O)
				irons += 1
