extends "res://scripts/esqueleto.gd"
## The other concrete frame nobody finished at the foot of the Calle de Toledo, across the street from toledo_15.gd,
## on the corner of the Arroyuelo Medio beside the white house of Toledo 8 (the user, 13 December 2026, through
## Texturas: «Sí, a Pretil»). A ground floor of hollow red brick between the pillars, a chequer of air holes
## along its top, on the Calle de Toledo, on the Arroyuelo and round the back where the cars park; over it two
## open floors and a top slab, every slab flying half a step out over the two streets, the red vaults of clay
## showing between the joists from below; the iron of the pillars that never came left sticking up from the top.
## The map has it as the house "arroyuelo_55", two floors high; Street View has three slabs, and so has this.
## Its outline is the map's, corner by corner. Toledo 8 stands against its west side: a blind wall of its own
## there up to that house's top, whatever the map draws.
## Left out: the scrawls on its bricks; the no-entry sign on its corner pillar (the Calle de Toledo runs both
## ways in the game).
##
## Sources: Street View 2024 from the corner and from the Calle de Toledo; the orthophoto.
##
## Frame: _marco(P5, P4): x along the front of the Calle de Toledo from Toledo 8's corner to the Arroyuelo's, +z
## out to the street. The outline goes round as _tramo wants it: P5, P4, P3, P2, P1, P0, P7, P6.

const ID := "arroyuelo_55"
const BESIDE := ["toledo_8"]
# the map's outline (the town's x, z), as the map numbers it; read again from the map when it is built
const RING0 := [Vector2(-168.07, -197.85), Vector2(-164.4, -196.43), Vector2(-165.89, -193.92), Vector2(-161.79, -192.16),
		Vector2(-165.77, -184.52), Vector2(-170.7, -187.85), Vector2(-168.62, -191.33), Vector2(-170.64, -192.6)]
const ORDER := [5, 4, 3, 2, 1, 0, 7, 6]
const TOPS := [3.6, 6.5, 9.4]              # the slabs' tops over the level (the low corner's ground)
const WALL_TOP := TOPS[0] - SLAB - 0.003 - BEAM
const FLY := 0.45                          # how far the slabs fly out over the two streets

var corners: Array = []                    # the outline on the map, in ORDER
var outline := PackedVector2Array()        # the same in the building's frame
var posts: Array = []                      # the pillars' middles (the building's frame): the eight corners, then the others
var west_top := 0.0                        # the blind wall against Toledo 8, over the level
var from_map := 0                          # how many of its corners are the map's
var front_spots: Array = []                # [middle of a bay on the map, out (unit)]

static func levantar(world) -> Node3D:
	var e = load("res://scripts/arroyuelo_55.gd").new()
	e.build(world)
	return e

func build(world) -> void:
	W = world
	name = "EsqueletoArroyuelo55"
	var on_map := _anillo(ID)
	corners = []
	var mine := PackedVector2Array()
	for i: int in ORDER:
		var c: Vector2 = RING0[i]
		var best := 1.5
		var got := c
		for q: Vector2 in on_map:
			if q.distance_to(c) < best:
				best = q.distance_to(c)
				got = q
		if best < 1.5:
			from_map += 1
		corners.append(got)
		mine.append(got)
	_encaja(mine, ID, BESIDE, "arroyuelo_55.gd")
	# its level: the lowest ground along its two street fronts
	var lows := 99.0
	for t in range(7):
		lows = minf(lows, MapData.height((corners[0] as Vector2).lerp(corners[1], t / 6.0)))
		lows = minf(lows, MapData.height((corners[1] as Vector2).lerp(corners[2], t / 6.0)))
	level = lows
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	_marco(corners[0], corners[1])
	outline = PackedVector2Array()
	for c: Vector2 in corners:
		outline.append(_propio(c))
	# the pillars: one in every corner, one in the middle of each street front and of the back, one inside
	posts = []
	for i in range(outline.size()):
		posts.append(_dentro(outline, i, PIL / 2.0))
	var m0: Vector2 = ((posts[0] as Vector2) + posts[1]) / 2.0          # the Calle de Toledo's
	var m1: Vector2 = ((posts[1] as Vector2) + posts[2]) / 2.0          # the Arroyuelo's
	var m2: Vector2 = ((posts[2] as Vector2) + posts[3]) / 2.0          # the back's
	var inner := Vector2(m0.x, m1.y)
	posts.append_array([m0, m1, m2, inner])
	for q: Vector2 in posts:
		_pilar(q, TOPS)
	# the slabs: the outline with its two street sides flown out
	var n0 := _fuera(0)
	var n1 := _fuera(1)
	var plate := PackedVector2Array([outline[0] + n0 * FLY, outline[1] + (n0 + n1) * (FLY / (1.0 + n0.dot(n1))), outline[2] + n1 * FLY])
	for i in range(2, outline.size()):
		plate.append(outline[i])
	plate.append(outline[0])
	var chain: Array = [posts[0], m0, posts[1], m1, posts[2], m2, posts[3], posts[4], posts[5], posts[6], posts[7]]
	for k in range(TOPS.size()):
		var top: float = TOPS[k]
		_losa(plate, top, "bovedilla")
		_nervios(plate, top, [])
		for i in range(chain.size()):
			_viga(chain[i], chain[(i + 1) % chain.size()], top)
		for q: Vector2 in [m0, m1, m2, posts[7]]:
			_viga(inner, q, top)
	_planta_baja(m0, m1, m2)
	for q: Vector2 in posts:
		_esperas(q, float(TOPS[TOPS.size() - 1]))
	_commit()
	_macizo(mine, TOPS[0])

## which way is out of the outline's stretch i (from its corner i to the next)
func _fuera(i: int) -> Vector2:
	var d := (outline[(i + 1) % outline.size()] - outline[i]).normalized()
	return Vector2(-d.y, d.x)

# ---------------- the ground floor, shut in ----------------
func _planta_baja(m0: Vector2, m1: Vector2, m2: Vector2) -> void:
	# bricks on every side but Toledo 8's: the two street fronts in two bays each, the back and the yard behind
	var runs: Array = [[posts[0], m0, 0], [m0, posts[1], 0], [posts[1], m1, 1], [m1, posts[2], 1], [posts[2], m2, 2], [m2, posts[3], 2],
			[posts[3], posts[4], 3], [posts[4], posts[5], 4]]
	for r: Array in runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var out := _fuera(int(r[2]))
		var high := maxf(_tierra(a + out * 0.9), _tierra(b + out * 0.9))
		_pano(a, b, WALL_TOP, clampi(int((WALL_TOP - high - 0.45) / 0.19), 0, 4))
		if int(r[2]) < 2:
			var o3: Vector3 = marco.basis * Vector3(out.x, 0.0, out.y)
			front_spots.append([_mapa((a + b) / 2.0 + out * (PIL / 2.0)), Vector2(o3.x, o3.z).normalized()])
	# Toledo 8's blind walls: from the back corner (P0) round to the front (P5); their ends in the corner pillars,
	# but at the inner corner (P6), where they meet on the pillar's faces
	west_top = _cima("toledo_8", 5.89) - level + 0.02
	var p0 := outline[5]
	var p7 := outline[6]
	var p6 := outline[7]
	var p5 := outline[0]
	_ciega(p0 + (p7 - p0).normalized() * 0.2, p7 - (p7 - p0).normalized() * 0.2, west_top)
	_ciega(p7 + (p6 - p7).normalized() * 0.2, p6, west_top)
	_ciega(p6, p5 - (p5 - p6).normalized() * 0.2, west_top)
