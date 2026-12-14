extends "res://scripts/esqueleto.gd"
## The concrete frame nobody finished at the foot of the Calle de Toledo, on its south side, between the green-doored
## store of no. 17 and the buff brick house of no. 19 (the user, 13 December 2026, through Texturas, with a photo
## from the Arroyuelo's corner: «se parece más bien poco por el lado de calle toledo»). Two open floors of square
## pillars and slabs over a ground floor shut in: the first bay beside the store boarded with galvanised sheet,
## builder's mesh over it up to the beam, the other four in hollow red brick with a chequer of air holes along the
## top; a top slab, and on it the stair's hut, a lid on four pillars. A white board on the corner pillar of the
## first floor, with nothing written on it.
## Not in the Catastro (it stands on the plot of Oliva 4): the map has it as the house "toledo_15", and
## casas_calles.gd hands it over (["obra"]). Its front and depth are read from the map; its back is drawn 0.9 m
## in, for Oliva 4's outline runs that far into it along the east half.
## The street climbs 2.5 m along its front (the relief is the real one two and a half times over) and the slabs
## are level, as they are: the first one stands where the photo has it over the store at the low end, and the
## bricks of the last bay are a low strip under it at the high end.
## Its neighbours' walls: the map draws no wall of Oliva 4, of the store or of the yard of the Arroyuelo where
## this house hid them, so the back has a blind wall of its own up to Oliva 4's top, the west end another, and
## the east end its bricks up to the beam.
## Left out: the scrawls on its bricks, the cloth hanging from the first slab.
##
## Sources: the user's photo (guion/fotos/image-1797196746395.webp), Street View 2024 from the corner and from
## both ends of the stretch, the orthophoto. Measured on the photos' proportions.
##
## Frame: _marco(east, west): x along the front from its east corner (the store's), +z out to the street.

const ID := "toledo_15"
const EAST0 := Vector2(-173.1, -181.7)     # the front's corners and the depth, if the map had not the house
const WEST0 := Vector2(-192.3, -194.6)
const DEPTH0 := 10.0
const BACK_IN := 0.9                       # the back this far in from the map's (Oliva 4's outline runs 0.87 m into it)
const BESIDE := ["oliva_4", "toledo_17", "toledo_19", "arroyuelo_t17b"]
const BAYS := 5
const TOPS := [4.4, 7.3, 10.2]             # the slabs' tops over the level (the low corner's ground)
const WALL_TOP := TOPS[0] - SLAB - 0.003 - BEAM      # the bricks of the ground floor up to the beams
const WELL := [5.0, 7.6, -8.2, -5.4]       # the stair's well through every slab (x0, x1, z0, z1)
const SHEET := 2.7                         # the hoarding's sheet over the ground before it
const HUT := 2.4                           # the stair's hut over the top slab
const IN := 0.01                           # the slabs this far in from the pillars' outer faces

var east := EAST0
var west := WEST0
var long := 0.0
var depth := DEPTH0 - BACK_IN
var px: Array = []                         # the pillars' middles along the front...
var pz: Array = []                         # ...and back from it
var tops: Array = TOPS                    # (for the self-test)
var wells := 0
var flights := 0
var back_top := 0.0                        # the blind wall of the back, over the level
var from_map := false                      # whether the front is the map's
var front_spots: Array = []                # [middle of a bay on the map, out (unit), "sheet" or "brick"]

static func levantar(world) -> Node3D:
	var e = load("res://scripts/toledo_15.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "EsqueletoToledo15"
	var hd := _casa(ID)
	var mine_ring := _anillo(ID)
	if not hd.is_empty() and mine_ring.size() >= 4:
		var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
		var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
		var back := Vector2(u.y, -u.x)
		var far := 0.0
		for q: Vector2 in mine_ring:
			far = maxf(far, (q - o).dot(back))
		if far > 6.0 and o.distance_to(EAST0) < 3.0 and (o + u * float(hd["len"])).distance_to(WEST0) < 3.0:
			east = o
			west = o + u * float(hd["len"])
			depth = far - BACK_IN
			from_map = true
	long = east.distance_to(west)
	var d := (west - east).normalized()
	var inw := Vector2(d.y, -d.x)
	var mine := PackedVector2Array([east, west, west + inw * depth, east + inw * depth])
	_encaja(mine, ID, BESIDE, "toledo_15.gd")
	# its level: the lowest ground along its front (the corner of the store)
	var lows := 99.0
	for t in range(9):
		lows = minf(lows, MapData.height(east.lerp(west, t / 8.0)))
	level = lows
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	_marco(east, west)
	px = []
	for i in range(BAYS + 1):
		px.append(PIL / 2.0 + (long - PIL) * i / BAYS)
	pz = [-PIL / 2.0, -depth / 2.0, -depth + PIL / 2.0]
	for x: float in px:
		for z: float in pz:
			_pilar(Vector2(x, z), TOPS)
	for k in range(TOPS.size()):
		_forjado(k)
	_planta_baja()
	_escaleras()
	_caseton()
	_cartel()
	_commit()
	_macizo(mine, TOPS[0])

# ---------------- the frame ----------------
## one floor's slab: its plate round the stair's well, the beams under it along the three lines of pillars and
## down the two ends, the joists' ribs between them
func _forjado(k: int) -> void:
	_en_marco()
	var top: float = TOPS[k]
	var y0 := top - SLAB
	var x0: float = WELL[0]
	var x1: float = WELL[1]
	var z0: float = WELL[2]
	var z1: float = WELL[3]
	# (four plates round the well, their undersides in the shade)
	_losa(PackedVector2Array([Vector2(IN, -depth + IN), Vector2(long - IN, -depth + IN), Vector2(long - IN, z0), Vector2(IN, z0)]), top)        # behind the well
	_losa(PackedVector2Array([Vector2(IN, z0), Vector2(x0, z0), Vector2(x0, z1), Vector2(IN, z1)]), top)                                      # beside it, east
	_losa(PackedVector2Array([Vector2(x1, z0), Vector2(long - IN, z0), Vector2(long - IN, z1), Vector2(x1, z1)]), top)                        # beside it, west
	_losa(PackedVector2Array([Vector2(IN, z1), Vector2(long - IN, z1), Vector2(long - IN, -IN), Vector2(IN, -IN)]), top)                      # before it
	slabs -= 4
	slabs += 1
	wells += 1
	for z: float in pz:
		for i in range(px.size() - 1):
			_viga(Vector2(float(px[i]), z), Vector2(float(px[i + 1]), z), top)
	for x: float in [px[0], px[px.size() - 1]]:
		for i in range(pz.size() - 1):
			_viga(Vector2(x, float(pz[i + 1])), Vector2(x, float(pz[i])), top)
	var lines: Array = []
	for x: float in px:
		lines.append(Vector2(x, 0.0))
	_nervios(PackedVector2Array([Vector2(IN, -IN), Vector2(x0, -IN), Vector2(x0, -depth + IN), Vector2(IN, -depth + IN)]), top, lines)
	_nervios(PackedVector2Array([Vector2(x1, -IN), Vector2(long - IN, -IN), Vector2(long - IN, -depth + IN), Vector2(x1, -depth + IN)]), top, lines)
	_nervios(PackedVector2Array([Vector2(x0, -IN), Vector2(x1, -IN), Vector2(x1, z1), Vector2(x0, z1)]), top, lines)
	_nervios(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, -depth + IN), Vector2(x0, -depth + IN)]), top, lines)

# ---------------- the ground floor, shut in ----------------
func _planta_baja() -> void:
	# the front: the hoarding in the first bay, by the store; bricks in the rest
	for i in range(BAYS):
		var a := Vector2(float(px[i]), float(pz[0]))
		var b := Vector2(float(px[i + 1]), float(pz[0]))
		var mid := (a + b) / 2.0
		var before := _acera(mid + Vector2(0.0, 0.8))
		var out3: Vector3 = marco.basis * Vector3(0.0, 0.0, 1.0)
		front_spots.append([_mapa(mid + Vector2(0.0, PIL / 2.0)), Vector2(out3.x, out3.z).normalized(), "sheet" if i == 0 else "brick"])
		if i == 0:
			_valla(a, b, minf(before + SHEET, WALL_TOP - 0.6), WALL_TOP)
		else:
			var high := maxf(_acera(a + Vector2(0.0, 0.8)), _acera(b + Vector2(0.0, 0.8)))
			_pano(a, b, WALL_TOP, clampi(int((WALL_TOP - high - 0.45) / 0.19), 0, 4))
	# the east end, over the store's roof and the yard's: bricks up to the beam
	for i in range(pz.size() - 1, 0, -1):
		_pano(Vector2(float(px[0]), float(pz[i])), Vector2(float(px[0]), float(pz[i - 1])), WALL_TOP)
	# the back: the blind wall of Oliva 4, of grey blocks, up to that house's top; the west end: no. 19's
	back_top = _cima("oliva_4", 6.46) - level + 0.02
	_ciega(Vector2(long - 0.2, -depth), Vector2(0.2, -depth), back_top, "bloque")
	_ciega(Vector2(long, -0.2), Vector2(long, -depth + 0.2), float(TOPS[TOPS.size() - 1]) - SLAB - 0.01, "medianera")

# ---------------- what is left of the building of it ----------------
## the stairs: two flights in the well between each open floor and the next, a landing at the back
func _escaleras() -> void:
	_en_marco()
	var x0: float = float(WELL[0]) + 0.05
	var x1: float = float(WELL[1]) - 0.05
	var zf: float = float(WELL[3]) - 0.05
	var zb: float = float(WELL[2]) + 0.05
	var fw := (x1 - x0) / 2.0 - 0.05
	for k in range(TOPS.size() - 1):
		var y0: float = TOPS[k]
		var y2: float = TOPS[k + 1]
		var ym := (y0 + y2) / 2.0
		var land := 1.0
		box(x0, ym - 0.18, zb, x1 - x0, 0.18, land, "hormigon")
		bar(Vector3(x0 + fw / 2.0, y0 - 0.09, zf), Vector3(x0 + fw / 2.0, ym - 0.09, zb + land), fw, 0.18, "hormigon")
		bar(Vector3(x1 - fw / 2.0, ym - 0.09, zb + land), Vector3(x1 - fw / 2.0, y2 - 0.09, zf), fw, 0.18, "hormigon")
		var nst := 9
		var tread := (zf - zb - land) / nst
		for st in range(nst):
			var t := (st + 0.5) / nst
			var za := lerpf(zf, zb + land, t)
			var ya := lerpf(y0, ym, t)
			box(x0 + 0.004, ya - 0.02, za - tread / 2.0, fw - 0.008, 0.17, tread, "hormigon")
			var zc := lerpf(zb + land, zf, t)
			var yc := lerpf(ym, y2, t)
			box(x1 - fw + 0.004, yc - 0.02, zc - tread / 2.0, fw - 0.008, 0.17, tread, "hormigon")
		flights += 2

## the stair's hut on the top slab: a lid of concrete on four thin pillars round the well, nothing between them
func _caseton() -> void:
	_en_marco()
	var top: float = TOPS[TOPS.size() - 1]
	var x0: float = float(WELL[0]) - 0.3
	var x1: float = float(WELL[1]) + 0.3
	var z0: float = float(WELL[2]) - 0.3
	var z1: float = float(WELL[3]) + 0.3
	for q: Array in [[x0, z0], [x1 - 0.25, z0], [x0, z1 - 0.25], [x1 - 0.25, z1 - 0.25]]:
		box(float(q[0]), top, float(q[1]), 0.25, HUT - 0.2, 0.25, "hormigon")
	box(x0 - 0.15, top + HUT - 0.2, z0 - 0.15, x1 - x0 + 0.3, 0.2, z1 - z0 + 0.3, "hormigon")

## the white board on the corner pillar of the first floor, looking down the street to the Arroyuelo: blank
func _cartel() -> void:
	_en_marco()
	var y: float = float(TOPS[0]) + 0.95
	box(-0.035, y, -0.5, 0.03, 0.7, 0.7, 0xe4e2da)
	box(-0.04, y + 0.02, -0.48, 0.005, 0.66, 0.66, 0xf0eee8)
