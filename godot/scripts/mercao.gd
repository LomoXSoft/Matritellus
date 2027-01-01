extends RefCounted
## El Mercao': the Tuesday market at the fairground, the first Event (eventos.gd; the user, 6 Dec 2026; the design
## and the user's answers are in guion/eventos.md).
##
## "que el mercao esté mejor todo el martes, que empiece a prepararse a las 00:00 y empiece a recoger a las 23:00":
## the vans come at midnight, the stalls go up through the small hours, they sell from eight to eleven at night, pack
## up until one in the morning of the Wednesday, and what they leave behind lies there until nine.
##
## Where: down both sides of the two side streets of the fairground's ring (STREETS) and on round its south bend
## (BEND), each stall with its van behind or a trailer; nothing under the square's blue frames, and the middle street
## left alone, with the place where it comes out into the bend: Koke's taxis are parked along it.
##
## Each layer of the market (mercao_puestos.gd) comes and goes only where nobody is looking, like the night's people
## of the Sala Cavernas (fiesta.gd); looked at for a long while, it changes behind a short fade.

const Goods = preload("res://scripts/genero_mercao.gd")
const Puestos = preload("res://scripts/mercao_puestos.gd")
const VasileS = preload("res://scripts/vasile.gd")
const PerrosS = preload("res://scripts/perros.gd")
const Creator = preload("res://scripts/creator.gd")

const ID := "mercao"
const DAY := 1                                # Tuesday (0 = Monday)
## hours from the Tuesday's midnight -> the market's phase from then on
const PHASES := [[0.0, "llegan"], [3.0, "montan"], [6.0, "colocan"], [8.0, "abierto"], [23.0, "recogen"], [24.0, "se_van"], [25.0, "restos"], [33.0, ""]]
const LAYERS := {
	"": [],
	"llegan": ["furgos", "bultos"],
	"montan": ["furgos", "armazon"],
	"colocan": ["furgos", "armazon", "genero", "trastos"],
	"abierto": ["furgos", "armazon", "genero", "trastos", "papeles"],
	"recogen": ["furgos", "armazon", "basura", "papeles"],
	"se_van": ["furgos", "bultos", "basura"],
	"restos": ["basura"],
}
const ALL_LAYERS := ["furgos", "bultos", "armazon", "genero", "trastos", "papeles", "luces", "basura"]
const DARK := 0.45                            # how dark the sky before the bulbs are lit (sky.gd night)
const EVERY := 0.5
const STARE := 45.0                           # seconds a change waits for you to look away before it comes behind a fade

# The fairground's ring street: its two side streets are the market's, both sides of each (the user, 6 Dec 2026: "Se
# deberían llenar de puestos las calles laterales del recinto ... podemos dejar la del medio libre para que koke siga
# allí. He visto que has puesto bajo las vigas azules, pero ahí no se suelen poner, mejor dejarlo todo en la calle
# circular del recinto ferial"). Each from its north end, at the street across the top, south to where the ring bends.
const STREETS := {
	"E": [Vector2(178.0, 610.0), Vector2(146.0, 694.0)],
	"W": [Vector2(134.0, 595.0), Vector2(102.0, 676.0)],
}
const MIDDLE := [Vector2(156.0, 603.0), Vector2(116.0, 707.0)]      # the middle one: Koke's taxis, nothing of the market
const PATH_HALF := 3.75                       # half a street's width
const FRONT := 3.35                           # a stall's table front, from the street's middle
const FIRST := 9.0                            # the first stall, metres down the street
const CLEAR := 2.3                            # no tree, lamp or post nearer a stall's middle than this
const W := 4.2
const D := 3.0
const GAP := 6.0                              # from a stall, or a pair of them, to the next of its row
const PAIR_SLIT := 0.34                       # between the two stalls of a pair: side by side, their tarps a hand apart
const PAIR_STEP := W + PAIR_SLIT              # ...so from the middle of one to the middle of the other
const PAIR_VAN := 0.6                         # how far out towards its free end the van of a pair's stall stands, more or less (mercao_puestos.gd _van)
const PITCH := 6.0                            # Vasile's and the tobacco man's pitches: this far past the middle of the last stall of their rows
const STREET_TRIES := 40                      # a stall or a pair looking for its place down its street: this many steps on from where the last one left room...
const STREET_STEP := 0.6                      # ...of this (a pair wants some ten metres clear of lamps and trees: found, not stood on one)
## The ring's south bend, between the two side streets' south ends (the map's own corners of it), where the middle
## street comes out into it: stalls there too, both sides ("que también haya puestos en la parte curva de la calle
## exterior", 7 Dec 2026), on from where each side street's rows end.
const BEND := [Vector2(102.1, 676.5), Vector2(100.5, 687.5), Vector2(102.8, 696.0), Vector2(106.5, 700.8), Vector2(112.7, 705.8), Vector2(116.2, 707.4),
	Vector2(123.3, 709.0), Vector2(129.3, 707.2), Vector2(137.6, 703.7), Vector2(142.4, 700.3), Vector2(145.7, 693.9)]
const BEND_PITCH := 2.0                       # its outer row starts this much farther on than the street's row would (Vasile's pitch in that gap), its inner one stops this short (the tobacco man's)
const BEND_APART := W + GAP                   # its outer stalls' fronts this far from the next of their side that is not their pair...
const BEND_BACKS := 7.0                       # ...and its inner stalls' backs, which is where those come closest
const BEND_VANS := 1.6                        # ...and inside it, the vans of two neighbours, lengthwise behind them, no nearer one another than this
const MOUTH := 6.6                            # nothing of a stall nearer the middle street's line than this, where it comes out into the bend

## The stalls: `kind` what it has (mercao_puestos.gd), `tarp` its colour, `van` its van's (null: none, a trailer),
## `who` who sells there ("manchego", "manchega", "moro", "mora", "gitano", "gitana"), `calle` the street ("E" or "W")
## and `lado` its side of it ("e" east, "o" west); they stand down each side in the order they are in here. Clothes
## and the like down the east street, food and the house down the west one (the order of each row is also what makes
## its pairs fall in the stretches clear of lamps and trees: move one and look at the self-test's «left out»). `como`: a second stall of goods the market
## has already, whose words and prices it shares; it comes right after its first here and stands beside it, the two a
## pair that one seller keeps (units, below). Round the bend ("S": "f" its outer side, "d" its inner one) the rows go
## on from where the side streets' end.
const STALLS := [
	# the east street, its east side
	{"id": "churros", "kind": "churros", "who": "manchega", "calle": "E", "lado": "e", "van": null},
	{"id": "bragas", "kind": "bragas", "who": "gitana", "calle": "E", "lado": "e", "tarp": "blanco", "back": true, "van": 0xf1f1ee},
	{"id": "gafas", "kind": "gafas", "who": "moro", "calle": "E", "lado": "e", "tarp": "blanco", "van": 0xf1f1ee},
	{"id": "ropa_m", "kind": "ropa_m", "who": "gitana", "calle": "E", "lado": "e", "tarp": "rojo", "back": true, "van": 0xf1f1ee},
	{"id": "ropa_m_2", "kind": "ropa_m", "como": "ropa_m", "who": "gitana", "calle": "E", "lado": "e", "tarp": "azul", "back": true, "van": 0xf1f1ee},
	{"id": "ropa_nino", "kind": "ropa_nino", "who": "gitana", "calle": "E", "lado": "e", "tarp": "verde", "back": true, "van": 0xf1f1ee},
	{"id": "ropa_nino_2", "kind": "ropa_nino", "como": "ropa_nino", "who": "gitana", "calle": "E", "lado": "e", "tarp": "amarillo", "back": true, "van": 0xf1f1ee},
	{"id": "merceria", "kind": "merceria", "who": "manchego", "calle": "E", "lado": "e", "tarp": "blanco", "van": 0xf1f1ee},
	# ...and its west side
	{"id": "helados", "kind": "helados", "who": "manchego", "calle": "E", "lado": "o", "van": null},
	{"id": "ropa_h", "kind": "ropa_h", "who": "gitano", "calle": "E", "lado": "o", "tarp": "azul", "back": true, "van": 0xf1f1ee},
	{"id": "ropa_h_2", "kind": "ropa_h", "como": "ropa_h", "who": "gitano", "calle": "E", "lado": "o", "tarp": "rojo", "back": true, "van": 0x9aa0a8},
	{"id": "zapatos", "kind": "zapatos", "who": "gitano", "calle": "E", "lado": "o", "tarp": "verde", "van": 0xd8d4c8},
	{"id": "zapatos_2", "kind": "zapatos", "como": "zapatos", "who": "gitano", "calle": "E", "lado": "o", "tarp": "blanco", "van": 0xd8d4c8},
	{"id": "alfombras", "kind": "alfombras", "who": "moro", "calle": "E", "lado": "o", "tarp": "amarillo", "van": 0xf1f1ee},
	{"id": "calcetines", "kind": "calcetines", "who": "gitano", "calle": "E", "lado": "o", "tarp": "blanco", "van": 0xe9e6dc},
	{"id": "calcetines_2", "kind": "calcetines", "como": "calcetines", "who": "gitano", "calle": "E", "lado": "o", "tarp": "amarillo", "van": 0xf1f1ee},
	# the west street, its east side
	{"id": "bocadillos", "kind": "bocadillos", "who": "manchega", "calle": "W", "lado": "e", "van": null},
	{"id": "fruta", "kind": "fruta", "who": "manchego", "calle": "W", "lado": "e", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "fruta_2", "kind": "fruta", "como": "fruta", "who": "manchego", "calle": "W", "lado": "e", "tarp": "azul", "van": 0xe9e6dc},
	{"id": "verdura", "kind": "verdura", "who": "manchega", "calle": "W", "lado": "e", "tarp": "verde", "van": 0xe9e6dc},
	{"id": "verdura_2", "kind": "verdura", "como": "verdura", "who": "manchega", "calle": "W", "lado": "e", "tarp": "blanco", "van": 0xd8d4c8},
	{"id": "bacalao", "kind": "bacalao", "who": "manchego", "calle": "W", "lado": "e", "tarp": "blanco", "van": 0xf1f1ee},
	{"id": "quesos", "kind": "quesos", "who": "manchego", "calle": "W", "lado": "e", "tarp": "amarillo", "van": 0xd8d4c8},
	{"id": "quesos_2", "kind": "quesos", "como": "quesos", "who": "manchego", "calle": "W", "lado": "e", "tarp": "blanco", "van": 0xd8d4c8},
	# ...and its west side
	{"id": "pollos", "kind": "pollos", "who": "manchego", "calle": "W", "lado": "o", "van": null},
	{"id": "melones", "kind": "melones", "who": "manchega", "calle": "W", "lado": "o", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "melones_2", "kind": "melones", "como": "melones", "who": "manchega", "calle": "W", "lado": "o", "tarp": "amarillo", "van": 0xf1f1ee},
	{"id": "vino", "kind": "vino", "who": "manchego", "calle": "W", "lado": "o", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "dulces", "kind": "dulces", "who": "manchega", "calle": "W", "lado": "o", "tarp": "blanco", "van": 0xe9e6dc},
	{"id": "dulces_2", "kind": "dulces", "como": "dulces", "who": "manchega", "calle": "W", "lado": "o", "tarp": "azul", "van": 0xe9e6dc},
	{"id": "aceitunas", "kind": "aceitunas", "who": "manchego", "calle": "W", "lado": "o", "tarp": "azul", "van": 0xd8d4c8},
	{"id": "aceitunas_2", "kind": "aceitunas", "como": "aceitunas", "who": "manchego", "calle": "W", "lado": "o", "tarp": "verde", "van": 0xf1f1ee},
	# round the bend, its outer side, from the west street's south end to the east street's
	{"id": "juguetes", "kind": "juguetes", "who": "gitano", "calle": "S", "lado": "f", "tarp": "amarillo", "van": 0xf1f1ee},
	{"id": "juguetes_2", "kind": "juguetes", "como": "juguetes", "who": "gitano", "calle": "S", "lado": "f", "tarp": "rojo", "van": 0xe9e6dc},
	{"id": "bolsos", "kind": "bolsos", "who": "mora", "calle": "S", "lado": "f", "tarp": "rojo", "van": 0x9aa0a8},
	{"id": "bolsos_2", "kind": "bolsos", "como": "bolsos", "who": "mora", "calle": "S", "lado": "f", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "flores", "kind": "flores", "who": "manchega", "calle": "S", "lado": "f", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "flores_2", "kind": "flores", "como": "flores", "who": "manchega", "calle": "S", "lado": "f", "tarp": "rojo", "van": 0x9aa0a8},
	{"id": "menaje", "kind": "menaje", "who": "manchego", "calle": "S", "lado": "f", "tarp": "verde", "van": 0x9aa0a8},
	{"id": "menaje_2", "kind": "menaje", "como": "menaje", "who": "manchego", "calle": "S", "lado": "f", "tarp": "azul", "van": 0xf1f1ee},
	{"id": "telas", "kind": "telas", "who": "mora", "calle": "S", "lado": "f", "tarp": "amarillo", "van": 0xd8d4c8},
	{"id": "telas_2", "kind": "telas", "como": "telas", "who": "mora", "calle": "S", "lado": "f", "tarp": "verde", "van": 0xf1f1ee},
	{"id": "bisuteria", "kind": "bisuteria", "who": "mora", "calle": "S", "lado": "f", "tarp": "azul", "van": 0xe9e6dc},
	# ...and its inner side, either side of where the middle street comes out
	{"id": "frutos_secos", "kind": "frutos_secos", "who": "manchega", "calle": "S", "lado": "d", "tarp": "rojo", "van": 0xf1f1ee},
	{"id": "frutos_secos_2", "kind": "frutos_secos", "como": "frutos_secos", "who": "manchega", "calle": "S", "lado": "d", "tarp": "amarillo", "van": 0xf1f1ee},
	{"id": "especias", "kind": "especias", "who": "moro", "calle": "S", "lado": "d", "tarp": "azul", "van": 0xe9e6dc},
	{"id": "especias_2", "kind": "especias", "como": "especias", "who": "moro", "calle": "S", "lado": "d", "tarp": "rojo", "van": 0xf1f1ee},
	{"id": "animales", "kind": "animales", "who": "manchega", "calle": "S", "lado": "d", "tarp": "verde", "van": 0xd8d4c8},
	{"id": "cinturones", "kind": "cinturones", "who": "gitano", "calle": "S", "lado": "d", "tarp": "azul", "van": 0x9aa0a8},
	{"id": "cinturones_2", "kind": "cinturones", "como": "cinturones", "who": "gitano", "calle": "S", "lado": "d", "tarp": "rojo", "van": 0x9aa0a8},
	{"id": "mantas", "kind": "mantas", "who": "gitano", "calle": "S", "lado": "d", "tarp": "rojo", "van": 0xf1f1ee},
]

var G
var stalls: Array = []                        # STALLS, each with where it stands: p, ang, w, d
var _by_id := {}                               # the very same dictionaries, once the positions are final
var layers := {}                              # layer -> its node (mercao_puestos.gd), built the first time it is wanted
var shown: Array = []                         # the layers shown now
var lit := false
var _t := 0.0
var _stare := 0.0
var _fading := false

func setup(game) -> void:
	G = game
	_aisles = ring()
	_near_aisles = Rect2(_aisles[0],Vector2.ZERO)
	for point in _aisles:
		_near_aisles = _near_aisles.expand(point)
	_near_aisles = _near_aisles.grow(6.1)
	_place()
	_make_people()
	_murmur_make()
	bragas = BragasS.new()               # (its errand: Josefa's knickers)
	bragas.setup(G, self)
	recao = RecaoS.new()               # (the week's errand after it: a neighbour's)
	recao.setup(G, self)

func name_key() -> String:
	return "ev_mercao"

# ---------------- when ----------------
## hours since the Tuesday's midnight (0..168)
static func since(weekday: int, hour: float) -> float:
	return float(posmod(weekday - DAY, 7)) * 24.0 + hour

static func phase_at(weekday: int, hour: float) -> String:
	var t := since(weekday, hour)
	var out := ""
	for row in PHASES:
		if t >= float(row[0]):
			out = String(row[1])
	return out

var off := false                 # put off (eventos.gd set_paused: the self-test)

func phase() -> String:
	return "" if off else phase_at(int(G.weekday), float(G.clock))

## are they selling?
func open() -> bool:
	return phase() == "abierto" and not stalls.is_empty()

## is anybody of the market there (stalls up or going up or coming down)?
func on() -> bool:
	return phase() not in ["", "restos"] and not stalls.is_empty()

# ---------------- where ----------------
func _ferial():
	return G.world.get("ferial") if G != null and G.get("world") != null else null

## a street's [north end, the way down it, how long it is]
static func street(key: String) -> Array:
	var st: Array = STREETS[key]
	var a: Vector2 = st[0]
	var b: Vector2 = st[1]
	return [a, (b - a).normalized(), a.distance_to(b)]

## what stands at the fairground already: nothing of the market within CLEAR of these
func _obstacles() -> Array:
	var out: Array = []
	var f = _ferial()
	if f != null:
		for p in f.yard:
			if p is Vector2:
				out.append(p)
		for l in f.lamps:
			if l is Vector3:
				out.append(Vector2(l.x, l.z))
	var mid := Vector2.ZERO
	for k in STREETS:
		mid += ((STREETS[k][0] as Vector2) + (STREETS[k][1] as Vector2)) / float(STREETS.size() * 2)
	for t in MapData.trees:
		var p := Vector2(float(t[0]), float(t[1]))
		if p.distance_squared_to(mid) < 95.0 * 95.0:
			out.append(p)
	return out

## Only used while laying out the market. Each point goes into its own cell
## and its immediate neighbours. The final distance check is unchanged.
class Layout:
	const CELL := 4.0
	var points: Array
	var cells := {}
	var placed := {}

	func _init(obstacles: Array):
		points = obstacles
		for p: Vector2 in points:
			var cell := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
			for x in range(-1, 2):
				for y in range(-1, 2):
					var key := cell + Vector2i(x, y)
					if not cells.has(key):
						cells[key] = PackedVector2Array()
					cells[key].append(p)

	func blocked(p: Vector2, radius: float) -> bool:
		if radius > CELL:
			return points.any(func(q): return q.distance_to(p) < radius)
		var cell := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
		if cells.has(cell):
			for q: Vector2 in cells[cell]:
				if q.distance_to(p) < radius:
					return true
		return false

class Footprint:
	var mid: Vector2
	var rear: Vector2
	var van: Vector2
	var line: Array

## The many trials round the bend all test against the same placed stalls.
## Replacing a row replaces its footprints. Only 'stalls' determines their order.
func _accept(unit: Array, layout: Layout) -> void:
	for s: Dictionary in unit:
		var fp := Footprint.new()
		fp.mid = Puestos.spot_of(s, 0.0, -D / 2.0)
		fp.rear = Puestos.spot_of(s, 0.0, -D)
		fp.van = van_spot(s)
		fp.line = _van_line(s)
		layout.placed[s["id"]] = fp
	stalls.append_array(unit)

func _place() -> void:
	cook_spot = Vector2.INF
	stalls.clear()
	_by_id.clear()
	if _ferial() == null:
		return
	var obstacles := Layout.new(_obstacles())
	var next := {}                                # street + side -> how far down it that row has got
	var all: Array = units()
	for u: Array in all:
		if String(u[0]["calle"]) != "S":
			_on_street(u, next, obstacles)
	_round_bend(all.filter(func(u): return String(u[0]["calle"]) == "S"), next, obstacles)      # (once the side streets' rows are down)
	_lane = Vector2(INF, -INF)
	for s: Dictionary in stalls:                  # (how far round the ring each stands: the shoppers' way)
		_by_id[s["id"]] = s
		s["s"] = ring_s(s["p"])
		_lane = Vector2(minf(_lane.x, float(s["s"])), maxf(_lane.y, float(s["s"])))
	if stalls.is_empty():
		_lane = Vector2.ZERO
	var e := street("E")                          # the one with the tobacco: past the last stall of the east street's west row
	var west := Vector2(-(e[1] as Vector2).y, (e[1] as Vector2).x)
	if west.x > 0.0:
		west = -west
	tout_spot = (e[0] as Vector2) + (e[1] as Vector2) * minf(float(next.get("Eo", FIRST + W + GAP)) - W - GAP + PITCH, float(e[2]) - 4.0) + west * (PATH_HALF + 1.0)
	var w := street("W")                          # Vasile's pitch: past the last stall of the west street's west row, facing the street
	var wout := Vector2(-(w[1] as Vector2).y, (w[1] as Vector2).x)
	if wout.x > 0.0:
		wout = -wout
	vasile_spot = (w[0] as Vector2) + (w[1] as Vector2) * minf(float(next.get("Wo", FIRST + W + GAP)) - W - GAP + PITCH, float(w[2]) - 4.0) + wout * (PATH_HALF + 1.0)
	saffron_spot = (w[0] as Vector2) + (w[1] as Vector2) * SAFFRON_AT - wout * (PATH_HALF + 1.0)      # the saffron buyer: at the west street's mouth, in the line of its east row, before the first stall
	_saffron_h = atan2(wout.x, wout.y)
	_vasile_h = atan2(-wout.x, -wout.y)
	_back_lot(obstacles)
	_bin_spots(obstacles)
	_cook_gap(obstacles)

# He takes what remains between two awnings, after every licensed pitch,
# van and bin has been placed. Nothing is added to the traders' register.
func _cook_gap(layout: Layout) -> void:
	for row in ["We","Wo","Eo","Ee"]:
		var previous := {}
		for s: Dictionary in stalls:
			if s.fila!=row:
				continue
			if not previous.is_empty() and previous.p.distance_to(s.p)>=W+GAP-0.01:
				# Keep the tripod and the front crate behind the raised kerb.
				var p: Vector2 = Puestos.spot_of(previous,0,-2.2).lerp(Puestos.spot_of(s,0,-2.2),0.5)
				if not layout.blocked(p,2.4) and _bin_free(p,row,layout) and not bins.any(func(b): return b.p.distance_to(p)<3.3):
					cook_spot = p
					cook_heading = s.ang
					return
			previous = s

# ---------------- behind the stalls ----------------
## What stands on the ground behind the vans, all round the outside of the ring and between the west street and the
## middle one, and on the middle street (the user, 7 Dec 2026, on a picture with that ground ringed in red and a
## stretch of the middle street in blue: "Añadiría alguna autocaravana y cajas y palets en la zona roja, y puede que
## un camión en la zona azul"): the motorhomes of those who live where they sell, piles of pallets, pallets with their
## load, heaps of boxes, and one big lorry against the middle street's east kerb, down by its mouth, where Koke's
## taxis do not stand and with the street's width left to drive by. Each: {i, kind ("autocaravana", "pila", "carga",
## "cajas", "camion"), p, ang (its nose to +z, its living side to +x), r (the room it takes), zona ("fuera", "dentro",
## "medio")}. Nothing of it on a road (but the lorry), by a tree, a lamp or a post, against a wall or a van.
const BACK_STEP := 5.0                        # a place looked at every so many metres round the ring
const BACK_OUT := [13.0, 18.5]                # how far from the ring's middle, outside it
const BACK_IN := [12.5, 15.5]                 # ...and inside it, towards the middle street
const CAMPERS := 5
const CAMPER_OUT := 15.6
const LORRY_UP := [24.0, 27.5, 20.5, 31.0, 17.0]      # the lorry: metres up the middle street from its mouth, the first that is free

var back: Array = []

static func _back_axes(ang: float) -> Array:      # [the way its nose points, the way its living side looks]
	return [Vector2(sin(ang), cos(ang)), Vector2(cos(ang), -sin(ang))]

func _back_free(p: Vector2, r: float, obstacles: Layout, segs: Array) -> bool:
	if obstacles.blocked(p, r + 1.5):
		return false
	if MapData.room_at(p) < r + 1.2:
		return false
	for sg in segs:
		if Geometry2D.get_closest_point_to_segment(p, sg.a, sg.b).distance_to(p) < float(sg.hw) + r + 1.0:
			return false
	for s: Dictionary in stalls:
		var fp: Footprint = obstacles.placed[s["id"]]
		if fp.van.distance_to(p) < r + 3.9 or fp.mid.distance_to(p) < r + 5.0:
			return false
	for e: Dictionary in back:
		if (e["p"] as Vector2).distance_to(p) < r + float(e["r"]) + 0.8:
			return false
	if absf(MapData.height(p + Vector2(r, 0.0)) - MapData.height(p - Vector2(r, 0.0))) > 0.3 or absf(MapData.height(p + Vector2(0.0, r)) - MapData.height(p - Vector2(0.0, r))) > 0.3:
		return false                              # (on a bank: it would float or sink)
	return true

func _back_lot(obstacles: Layout) -> void:
	back.clear()
	if stalls.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("mercao/atras")
	var mid: Vector2 = bounds()[0]
	var segs: Array = MapData.segs.filter(func(sg): return ((sg.a + sg.b) / 2.0).distance_to(mid) < 220.0)
	# the lorry, on the middle street
	var ma: Vector2 = MIDDLE[0]
	var mb: Vector2 = MIDDLE[1]
	var up: Vector2 = (ma - mb).normalized()
	var east := Vector2(-up.y, up.x)
	if east.x < 0.0:
		east = -east
	for at in LORRY_UP:
		var q: Vector2 = mb + up * float(at) + east * (PATH_HALF - 1.5)
		var nose_end: Vector2 = q - up * 4.5
		var load_end: Vector2 = q + up * 9.0
		if not obstacles.points.any(func(o): return Geometry2D.get_closest_point_to_segment(o, nose_end, load_end).distance_to(o) < 2.1) 				and not stalls.any(func(s): return Geometry2D.get_closest_point_to_segment(Puestos.spot_of(s, 0.0, -D - 1.9), nose_end, load_end).distance_to(Puestos.spot_of(s, 0.0, -D - 1.9)) < 6.0):
			back.append({"i": 0, "kind": "camion", "p": q, "ang": atan2(-up.x, -up.y), "r": 4.6, "zona": "medio"})      # (its nose to the mouth, what it brought on the street behind it)
			break
	# the places: outside the ring all round, and inside it down the west street
	var spots: Array = []
	var t: float = _lane.x - 4.0
	var w_len: float = (STREETS["W"][0] as Vector2).distance_to(STREETS["W"][1])
	while t <= _lane.y + 4.0:
		spots.append([t, 1.0])
		if t < w_len - 6.0:
			spots.append([t + BACK_STEP / 2.0, -1.0])
		t += BACK_STEP
	# the motorhomes first, spread round the outside: each at the free place nearest its share of the way
	var outer: Array = spots.filter(func(sp): return float(sp[1]) > 0.0)
	for k in range(CAMPERS):
		var share: float = (float(k) + 0.5) / float(CAMPERS) * float(outer.size())
		var order: Array = range(outer.size())
		order.sort_custom(func(a, b): return absf(float(a) + 0.5 - share) < absf(float(b) + 0.5 - share))
		for j in order.slice(0, 5):
			var at := ring_at(float(outer[j][0]))
			var out: Vector2 = at[2]
			var p: Vector2 = (at[0] as Vector2) + out * CAMPER_OUT
			var ang: float = atan2(-out.y, out.x)     # (alongside the vans, its door and its awning to the trees)
			var nose: Vector2 = _back_axes(ang)[0]
			var e := {"i": back.size(), "kind": "autocaravana", "p": p, "ang": ang, "r": 3.4, "zona": "fuera", "toldo": k % 2 == 0}
			# (its length and what it has out: the awning and the table at its side, or the washing line from its back)
			var room: Array = [p + nose * 2.4, p, p - nose * 2.4, p + out * 2.2 - nose * 1.2] if bool(e["toldo"]) else [p + nose * 2.4, p, p - nose * 2.4, p - nose * 4.6, p - nose * 6.6]
			if room.all(func(q): return _back_free(q, 1.3, obstacles, segs)):
				back.append(e)
				break
	# then pallets and boxes at what is left, not every place
	var kinds := ["pila", "carga", "cajas", "carga", "pila", "cajas", "carga"]
	for sp in spots:
		if rng.randf() < 0.22:
			continue
		var at := ring_at(float(sp[0]) + rng.randf_range(-1.2, 1.2))
		var inside: bool = float(sp[1]) < 0.0
		var reach: Array = BACK_IN if inside else BACK_OUT
		var out: Vector2 = (at[2] as Vector2) * float(sp[1])
		var p: Vector2 = (at[0] as Vector2) + out * rng.randf_range(float(reach[0]), float(reach[1]))
		if inside and Geometry2D.get_closest_point_to_segment(p, ma, mb).distance_to(p) < PATH_HALF + 3.6:
			continue                                  # (Koke stands on the earth by his taxis)
		var kind: String = kinds[rng.randi() % kinds.size()]
		var r: float = 1.9 if kind == "carga" else 1.4
		if _back_free(p, r, obstacles, segs):
			var along: Vector2 = at[1]
			back.append({"i": back.size(), "kind": kind, "p": p, "ang": atan2(along.x, along.y) + rng.randf_range(-0.5, 0.5), "r": r, "zona": "dentro" if inside else "fuera"})

## The stalls in the order they stand, as the units they are put down by: one on its own, or the two of a pair, a
## second stall (`como`) with the first it comes right after in STALLS, on its side of its street (the user, 7 Dec
## 2026, to lighten the market, of the 19 kinds of goods it has two stalls of: the two side by side and one seller
## for both, like one long stall; its 51 stalls and their tables stay, its sellers go from 52 to 33).
static func units() -> Array:
	var out: Array = []
	for def: Dictionary in STALLS:
		var last: Array = out[-1] if not out.is_empty() else []
		if def.has("como") and last.size() == 1 and String(last[0]["id"]) == String(def["como"]) and String(last[0]["calle"]) == String(def["calle"]) and String(last[0]["lado"]) == String(def["lado"]):
			last.append(def.duplicate())
		else:
			out.append([def.duplicate()])
	return out

func _stand(s: Dictionary, row: String, p: Vector2, out: Vector2) -> void:
	s["w"] = W
	s["d"] = D
	s["fila"] = row
	s["p"] = p
	s["ang"] = atan2(-out.x, -out.y)              # facing the street

## the two of a pair know each other: `pareja` the other's id, `junto` the side of its own frame the other stands at
## (1.0 its seller's left, -1.0 the right) and `raja` the slit between them (mercao_puestos.gd: what lies about a
## stall, and its van, keep to its free end)
func _pair_up(u: Array) -> void:
	if u.size() != 2:
		return
	for i in range(2):
		var s: Dictionary = u[i]
		var o: Dictionary = u[1 - i]
		s["pareja"] = String(o["id"])
		s["junto"] = 1.0 if ((o["p"] as Vector2) - (s["p"] as Vector2)).dot(Puestos.spot_of(s, 1.0, 0.0) - (s["p"] as Vector2)) > 0.0 else -1.0
		s["raja"] = PAIR_SLIT

## where a stall's van stands, more or less: behind it, a pair's out towards its free end
static func van_spot(s: Dictionary) -> Vector2:
	return Puestos.spot_of(s, -float(s.get("junto", 0.0)) * PAIR_VAN, -D - 1.9)

## a stall clear of what stands at the fairground, and its van too
func _clear(s: Dictionary, obstacles: Layout) -> bool:
	var mid: Vector2 = Puestos.spot_of(s, 0.0, -D / 2.0)
	return not obstacles.blocked(mid, CLEAR + 0.6) and (s.get("van") == null or not obstacles.blocked(van_spot(s), CLEAR + 0.4))

## a stall, or a pair, at the next free place of its side of its street: clear of what stands there, and its van too
func _on_street(u: Array, next: Dictionary, obstacles: Layout) -> void:
	var first: Dictionary = u[0]
	var st := street(String(first["calle"]))
	var a: Vector2 = st[0]
	var dir: Vector2 = st[1]
	var side: String = String(first["lado"])
	var row: String = String(first["calle"]) + side
	var out: Vector2 = Vector2(-dir.y, dir.x)     # from the street's middle to this side
	if (out.x < 0.0) == (side == "e"):
		out = -out
	var t: float = float(next.get(row, FIRST))
	var reach: float = float(u.size() - 1) * PAIR_STEP      # (from the middle of its first stall to that of its last)
	for _try in range(STREET_TRIES):
		for i in range(u.size()):
			_stand(u[i], row, a + dir * (t + float(i) * PAIR_STEP) + out * FRONT, out)
		_pair_up(u)
		if u.all(func(s): return _clear(s, obstacles)):
			break
		t += STREET_STEP
	next[row] = t + reach + W + GAP
	if t + reach < float(st[2]) - 4.0:
		_accept(u, obstacles)

## the ring's corners, from the west street's north end round the bend to the east street's
static func ring() -> Array:
	var out: Array = [STREETS["W"][0]]
	out.append_array(BEND)
	out.append(STREETS["E"][0])
	return out

static func ring_len() -> float:
	var pts := ring()
	var n := 0.0
	for i in range(pts.size() - 1):
		n += (pts[i] as Vector2).distance_to(pts[i + 1])
	return n

static func _ring_point(pts: Array, s: float) -> Vector2:
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var d := a.distance_to(b)
		if s <= d or i == pts.size() - 2:
			return a + (b - a) / d * s                # (past either end: straight on)
		s -= d
	return pts[pts.size() - 1]

## a spot of the ring, `s` metres along it: [where, the way along it there, the way out of the ring there]
static func ring_at(s: float) -> Array:
	var pts := ring()
	var dir: Vector2 = (_ring_point(pts, s + 2.5) - _ring_point(pts, s - 2.5)).normalized()
	return [_ring_point(pts, s), dir, Vector2(-dir.y, dir.x)]

## how far round the ring the spot of it nearest `p` is
static func ring_s(p: Vector2) -> float:
	var pts := ring()
	var best := INF
	var out := 0.0
	var run := 0.0
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		var d := q.distance_squared_to(p)
		if d < best:
			best = d
			out = run + a.distance_to(q)
		run += a.distance_to(b)
	return out

## The bend's two rows, on from where the side streets' rows end: each put down as tight as its rules allow, and the
## room then left at its end shared out among its gaps, as much of it as still lets every stall in.
var bend_room := {}                           # row -> metres left past its last stall, as it stands (the self-test)

func _round_bend(us: Array, next: Dictionary, obstacles: Layout) -> void:
	var base: int = stalls.size()
	var want := 0
	var count := {"Sf": 0, "Sd": 0}
	for u: Array in us:
		want += u.size()
		count["Sf" if String(u[0]["lado"]) == "f" else "Sd"] += 1
	var room: Dictionary = _bend_rows(us, next.duplicate(), obstacles, {})
	if stalls.size() - base < want:
		return                                    # (not all of them in even so: as they are -- the self-test says which are left out)
	for share in [1.0, 0.8, 0.6, 0.4, 0.2]:
		stalls.resize(base)
		var extra := {}
		for row in count:
			extra[row] = float(share) * maxf(0.0, float(room.get(row, 0.0))) / float(maxi(1, int(count[row])))
		_bend_rows(us, next.duplicate(), obstacles, extra)
		if stalls.size() - base == want:
			return
	stalls.resize(base)
	_bend_rows(us, next.duplicate(), obstacles, {})

func _bend_rows(us: Array, next: Dictionary, obstacles: Layout, extra: Dictionary) -> Dictionary:
	bend_room = {}
	for u: Array in us:
		_on_bend(u, next, obstacles, float(extra.get("Sf" if String(u[0]["lado"]) == "f" else "Sd", 0.0)))
	return bend_room

## a stall of the bend, or a pair (in a line, as one), at the next free place of its side: on from where the side
## street's row of that side ended, clear of what stands there, of the middle street's mouth, and of the stalls
## already down (`more`: that much farther from them than its rules say)
func _on_bend(u: Array, next: Dictionary, obstacles: Layout, more: float) -> void:
	var outer: bool = String(u[0]["lado"]) == "f"
	var row: String = "Sf" if outer else "Sd"
	var from: float = float(next.get(row, float(next.get("Wo" if outer else "We", FIRST)) + (BEND_PITCH if outer else 0.0)))
	var to: float = ring_len() - float(next.get("Ee" if outer else "Eo", FIRST)) - (0.0 if outer else BEND_PITCH)
	var half: float = float(u.size() - 1) * PAIR_STEP / 2.0
	var t := from + half                          # (its middle)
	while t + half <= to:
		var at := ring_at(t)
		var out: Vector2 = (at[2] as Vector2) * (1.0 if outer else -1.0)
		for i in range(u.size()):
			_stand(u[i], row, (at[0] as Vector2) + (at[1] as Vector2) * (float(i) * PAIR_STEP - half) + out * FRONT, out)
		_pair_up(u)
		if u.all(func(s): return _bend_free(s, outer, obstacles, more)):
			_accept(u, obstacles)
			bend_room[row] = to - t - half
			break
		t += 0.6
	next[row] = t + half + 1.0

func _bend_free(s: Dictionary, outer: bool, obstacles: Layout, more := 0.0) -> bool:
	var mid: Vector2 = Puestos.spot_of(s, 0.0, -D / 2.0)
	var back: Vector2 = Puestos.spot_of(s, 0.0, -D)
	var van: Vector2 = van_spot(s)
	var has_van: bool = s.get("van") != null
	if obstacles.blocked(mid, CLEAR + 0.6) or (has_van and obstacles.blocked(van, CLEAR + 0.4)):
		return false
	for q: Vector2 in ([mid, back, van] if has_van else [mid, back]):
		if Geometry2D.get_closest_point_to_segment(q, MIDDLE[0], MIDDLE[1]).distance_to(q) < MOUTH:
			return false
	var rows: Array = ["Wo", "Ee", "Sf"] if outer else ["We", "Eo", "Sd"]
	var mine: Array = _van_line(s) if not outer and has_van else []
	# All of a stall's checks are within this distance of its front: allow
	# both van half-lengths and offsets, both backs and the extra space.
	var far := maxf(2.0 * (D + 1.9 + PAIR_VAN + 2.6) + BEND_VANS, maxf(2.0 * D + BEND_BACKS, BEND_APART) + more) + 0.1
	var front: Vector2 = s["p"]
	for o: Dictionary in stalls:                  # (its pair is not among them yet: the two go down together)
		if front.distance_squared_to(o["p"]) > far * far:
			continue
		var fp: Footprint = obstacles.placed[o["id"]]
		if fp.mid.distance_to(mid) < 5.6:
			return false
		if rows.has(String(o.get("fila", ""))):
			if outer and (o["p"] as Vector2).distance_to(s["p"]) < BEND_APART + more:
				return false
			if not outer and fp.rear.distance_to(back) < BEND_BACKS + more:
				return false
			if not outer and has_van and o.get("van") != null:
				var theirs := fp.line
				var near: PackedVector2Array = Geometry2D.get_closest_points_between_segments(mine[0], mine[1], theirs[0], theirs[1])
				if near[0].distance_to(near[1]) < BEND_VANS:
					return false
	return true

## a stall's van as a line, end to end of it, lengthwise behind the stall (the short ones of inside the bend)
static func _van_line(s: Dictionary) -> Array:
	var x: float = -float(s.get("junto", 0.0)) * PAIR_VAN
	return [Puestos.spot_of(s, x - 2.6, -D - 1.9), Puestos.spot_of(s, x + 2.6, -D - 1.9)]

func stall(id: String) -> Dictionary:
	return _by_id.get(id, {})

## the market's middle and how far its farthest stall is from it
func bounds() -> Array:
	if stalls.is_empty():
		return [Vector2.ZERO, 0.0]
	var mid := Vector2.ZERO
	for s: Dictionary in stalls:
		mid += (s["p"] as Vector2) / float(stalls.size())
	var r := 0.0
	for s: Dictionary in stalls:
		r = maxf(r, mid.distance_to(s["p"]))
	return [mid, r]

# ---------------- the town's containers ----------------
## Three of the town's big kerb containers brought for the day (the user, 7 Dec 2026, of the pairs' pictures: «Pondría
## dos o tres contenedores de los que ya tenemos»): props.gd's own "container", knocked over like any other, in the
## widest gaps left between two stalls of a row -- where a lamp or a tree made a pair stand further on --, a street
## (or the bend) one at most, in the line of the tables and facing the street. There while anything of the market is,
## its litter too. Each: {p, ang, variant, fila}.
const BINS := [0, 2, 1]                       # beige with a green lid, blue (the cardboard), yellow
const BIN_GAP := 8.0                          # the clear span between two stalls' frames it wants, at least
const BIN_ENDS := 3.2                         # ...and this far from either frame: clear of what lies about a stall's end
const BIN_BACK := 1.0                         # behind the stalls' front line: off the street
var bins: Array = []
var _bin_nodes: Array = []

func _bin_spots(obstacles: Layout) -> void:
	bins.clear()
	var gaps: Array = []
	for i in range(stalls.size() - 1):
		var a: Dictionary = stalls[i]
		var b: Dictionary = stalls[i + 1]
		if String(a["fila"]) != String(b["fila"]) or String(a.get("pareja", "")) == String(b["id"]):
			continue
		var span: float = absf(float(b["s"]) - float(a["s"])) - W
		if span >= BIN_GAP:
			gaps.append([span, a, b])
	gaps.sort_custom(func(x, y): return float(x[0]) > float(y[0]))
	var used := {}
	for gp in gaps:
		if bins.size() >= BINS.size():
			break
		var a: Dictionary = gp[1]
		var row: String = String(a["fila"])
		if used.has(row.left(1)):
			continue
		var sa: float = float(a["s"])
		var sb: float = float(gp[2]["s"])
		var at0 := ring_at(sa)
		var side: float = 1.0 if ((a["p"] as Vector2) - (at0[0] as Vector2)).dot(at0[2]) > 0.0 else -1.0
		var room: float = float(gp[0]) / 2.0 - BIN_ENDS
		for off in [0.0, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0]:
			if absf(float(off)) > room:
				continue
			var at := ring_at((sa + sb) / 2.0 + float(off))
			var out: Vector2 = (at[2] as Vector2) * side
			var p: Vector2 = (at[0] as Vector2) + out * (FRONT + BIN_BACK)
			if _bin_free(p, row, obstacles):
				bins.append({"p": p, "ang": atan2(-out.x, -out.y), "variant": int(BINS[bins.size()]), "fila": row})
				used[row.left(1)] = true
				break

func _bin_free(p: Vector2, row: String, obstacles: Layout) -> bool:
	if obstacles.blocked(p, 1.7):
		return false
	if row == "Sd" and Geometry2D.get_closest_point_to_segment(p, MIDDLE[0], MIDDLE[1]).distance_to(p) < PATH_HALF + 2.0:
		return false                              # (inside the bend: not in the middle street's mouth)
	for q in [vasile_spot, tout_spot, saffron_spot]:
		if (q as Vector2).distance_to(p) < 3.0:
			return false
	for e: Dictionary in back:
		if (e["p"] as Vector2).distance_to(p) < float(e["r"]) + 1.6:
			return false
	for s: Dictionary in stalls:
		var fp: Footprint = obstacles.placed[s["id"]]
		if fp.mid.distance_to(p) < W / 2.0 + 2.6 or fp.van.distance_to(p) < 3.6:
			return false
	return true

## the containers stood there, or taken away (props.gd keeps them: knocked over and put back like the town's)
func _bins_sync(there: bool) -> void:
	_bin_nodes = _bin_nodes.filter(func(b): return is_instance_valid(b))
	if there == (not _bin_nodes.is_empty()) or G.get("props") == null or G.props == null:
		return
	if there:
		for e: Dictionary in bins:
			var b = G.props._prop("container", e["p"], float(e["ang"]), int(e["variant"]))
			b.set_meta("mercao_bin", true)
			_bin_nodes.append(b)
	else:
		for b in _bin_nodes:
			G.props.forget(b)
			b.queue_free()
		_bin_nodes.clear()

# ---------------- up and down ----------------
func _layer(key: String):
	if not layers.has(key):
		for s: Dictionary in stalls:                  # (the price on the cards of those that sell)
			var sold := String(s.get("como", s["id"]))
			if Goods.STALLS.has(sold) and sold != "merceria":
				s["precio"] = retail_price(Goods.STALLS[sold][0])
			elif SELL.has(sold):
				s["precio"] = fitting(sold, G.day_n).prices.values().min()
		var n = Puestos.new()
		n.build(G.world, key, stalls, [] if lean() else back)      # (no motorhomes, heaps or lorry in Muy baja and on phones)
		n.set_on(false)
		layers[key] = n
	return layers[key]

func _want() -> Array:
	var want: Array = (LAYERS.get(phase(), []) as Array) if not stalls.is_empty() else []
	if lean():                                    # (no clutter and no scraps there)
		want = want.filter(func(k): return k != "trastos" and k != "papeles")
	return want

## a layer made again the next time it is wanted (what stands behind the stalls is in it or not: lean)
func _forget(key: String) -> void:
	if not layers.has(key):
		return
	var n = layers[key]
	layers.erase(key)
	shown.erase(key)
	if is_instance_valid(n):
		n.set_on(false)
		if n.body != null and is_instance_valid(n.body):
			n.body.queue_free()
		n.queue_free()

## are you where you would see it come or go?
func _seen() -> bool:
	var b := bounds()
	if G.player.p.distance_to(b[0]) < float(b[1]) + 30.0:
		return true
	for s: Dictionary in stalls:
		if G.sees(s["p"]):
			return true
	return false

## the layers of this hour in, the others out (`force`: now, looked at or not: a game beginning, the self-test)
func sync(force := false) -> void:
	if lean() != _lean_built:                     # (the options changed, or the first time: with or without the back lot)
		_lean_built = lean()
		_forget("furgos")
		_forget("trastos")
		force = true
	var want := _want()
	if want != shown:
		if force or not _seen():
			_apply(want)
		elif not _fading:
			_stare += EVERY
			if _stare >= STARE and G.get("escenas") != null and G.escenas != null and (G.phase == "play" or G.phase == "free") and G.dlg == null:
				_fading = true                   # (you would not look away: a short fade, as when the day turns)
				G.escenas.fade(1.0, 0.35, func():
					_apply(_want())
					_fading = false
					G.escenas.fade(0.0, 0.45))
	_bins_sync(not shown.is_empty())              # (the town's containers: with the first of it, gone with the last)
	var dark: bool = G.get("sky_fx") != null and G.sky_fx != null and float(G.sky_fx.night) > DARK
	var bulbs: bool = dark and shown.has("armazon")
	if bulbs != lit:
		lit = bulbs
		if lit or layers.has("luces"):
			_layer("luces").set_on(lit)
	_crowd(force)
	_saffron_sync(force)

func _apply(want: Array) -> void:
	for key in ALL_LAYERS:
		if key == "luces":
			continue
		if want.has(key):
			_layer(key).set_on(true)
		elif layers.has(key):
			layers[key].set_on(false)
	shown = want.duplicate()
	_stare = 0.0
	_bins_sync(not shown.is_empty())              # (the town's containers under the same fade as the stalls)
	_staff(want.has("furgos"))
	_saffron_sync(true)                           # (with them, whoever is looking: the fade that brings or takes the stalls covers him too)

## a game begins or is loaded: the market as that hour has it, at once
func begin() -> void:
	_t = 0.0
	_fading = false
	_signs()
	sync(true)
	bragas.restore()
	recao.restore()

func sync_hours() -> void:
	if not stalls.is_empty():
		_signs()
		sync()

func tick(dt: float) -> void:
	_prepare_seller(dt, Engine.get_process_frames())
	_turn(dt)
	_hear(dt)
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	if stalls.is_empty():
		return
	sync_hours()
	_cries(EVERY)
	_tend()
	bragas.tick()
	recao.tick()
	_radio_tick()

# ================= the sellers =================
## One at each stall, and one for the two of a pair (units, above: `ids` both stalls', and they go to the one you
## stand before, _tend), nobody of the town's: anonymous, as the user had it ("Me parece bien": «El de la fruta», «La de
## las bragas»), with the same face every Tuesday. They are there from the vans' coming to their going; they cry
## their goods and sell only while the market is open.

## what a stall sells of what the town's shops sell, and what it costs there: "armario" opens the fitting room's
## screen on a creator's option (game.gd open_shop_ropa; only with Josefa's Vizum, like the shops), Goods.STALLS lists
## all items delivered to the bag, including meals and decorations.
const SELL := {
	"ropa_h": {"how": "armario", "shop": 20, "opt": ROPA},
	"ropa_m": {"how": "armario", "shop": 20, "opt": ROPA},
	"zapatos": {"how": "armario", "shop": 20, "opt": SHOE, "col": SHOE_COLOUR, "have": "arm_have_zapatos", "have_btn": "arm_have_btn_zapatos"},
	"gafas": {"how": "armario", "shop": 20, "opt": GLASSES, "col": -1, "have": "arm_have_gafas", "have_btn": "arm_have_btn_gafas"},
	"bisuteria": {"how": "armario", "shop": 20, "opt": EARRINGS, "col": -1, "wear": true, "have": "arm_have_pendientes", "have_btn": "arm_have_btn_pendientes"},
	"vino": {"how": "vino", "shop": 8},
	"animales": {"how": "galletas", "shop": 5},
	"estraperlo": {"how": "pitillos", "shop": 6},
	"merceria": {"how": "armario", "shop": 30, "opt": HAT, "col": -1},      # (the mass veil: the Sunday clothes, 14 Dec 2026)
}
const ROPA := 15                 # the creator's options: clothes, footwear and its colour, glasses, earrings
const HAT := 0                   # ...and what goes on the head: the mercería's mass veil
const SHOE := 17
const SHOE_COLOUR := 18
const GLASSES := 12
const EARRINGS := 13
const Catalog = preload("res://scripts/catalogo_moda.gd")

static func fitting(id: String, day := 1) -> Dictionary:
	if id == "merceria":
		return Catalog.fitting({"mantilla": price(30), "mantilla_encaje": price(30)}, HAT)
	if not Catalog.SHARED.has(id):
		return {}
	var opt := int(SELL[id].opt)
	var pair: Array = Catalog.SHARED[id]
	var base: Dictionary = Catalog.STOCK[pair[0]][opt]
	var prices := {}
	for v in pair[1]:
		prices[v] = price(base[v])
	if opt == ROPA:
		for v in Catalog.MARKET:
			if v in [31, 32, 33] or (v in [34, 38]) == (id == "ropa_m"):
				prices[v] = Catalog.MARKET[v]
		prices.merge(Catalog.stock("mercao", ROPA, day))
	return Catalog.fitting(prices, opt, "mercao")

const VOICES := {"manchego": "old_m", "manchega": "old_f", "moro": "adult_m", "mora": "adult_f", "gitano": "adult_m", "gitana": "adult_f"}
const CRY := [2.5, 5.5]          # seconds between one cry and the next, while you are near
const CRY_NEAR := 30.0

var people: Array = []           # {n, id, txt, who, and the one of a pair ids: its two stalls}: the sellers
var _next_seller := 0
var _seller_frame := -1
var _seller_delay := 0.0
var _seller_busy := false
var _seller_skipped := 0

func _prepare_seller(dt: float, frame: int) -> void:
	if off or _next_seller >= people.size() or since(int(G.weekday), float(G.clock)) < 167.0:
		return
	_seller_delay = maxf(0.0, _seller_delay - dt)
	if _seller_frame == frame:
		# Two physics ticks may share a frame. Keep the heavy parts separate.
		if _seller_busy:
			_seller_skipped = mini(_seller_skipped + 1, 3)
		return
	if not _seller_busy and _seller_delay > 0.000001:
		return
	_seller_frame = frame
	if not _seller_busy:
		_seller_delay = EVERY
	var n = people[_next_seller]["n"]
	_seller_busy = is_instance_valid(n) and not n.seller_step()
	if _seller_busy and _seller_skipped > 0 and n.seller_can_pair():
		_seller_skipped -= 1
		_seller_busy = not n.seller_step()
	if not _seller_busy:
		_seller_skipped = 0
		_next_seller += 1

var cook_spot := Vector2.INF
var cook_heading := 0.0
var tout_spot := Vector2.ZERO    # where the one with the tobacco «de estraperlo» stands, past the last stall
var _cry := 3.0
var _tout
var _offered_nearby := false
var _chat := {}

## 15 % off, rounded up to the whole euro, and never less than a euro off (the user, 6 Dec 2026): 5 -> 4, 6 -> 5, 8 -> 7, 20 -> 17
static func price(shop: int) -> int:
	return maxi(1, mini(shop - 1, int(ceil(float(shop) * 0.85))))

static func group(who: String) -> String:
	return "moro" if who.begins_with("mor") else ("gitano" if who.begins_with("gitan") else "manchego")

func _make_people() -> void:
	for s: Dictionary in stalls:
		if s.has("pareja") and s.has("como"):
			continue                              # (the second of a pair: its first one's seller keeps both)
		var txt := String(s.get("como", s["id"]))    # (whose words: a second stall of the same goods says the first one's)
		var at := seller_spot(s)
		if s.has("pareja"):                       # (of a pair: between its two tables until somebody stands before one, _tend)
			at = (at + seller_spot(stall(String(s["pareja"])))) / 2.0
		var e := {"n": _seller(String(s["id"]), String(s["who"]), at, float(s["ang"]), txt), "id": String(s["id"]), "txt": txt, "who": String(s["who"])}
		if s.has("pareja"):
			e["ids"] = [String(s["id"]), String(s["pareja"])]
		people.append(e)
	if tout_spot != Vector2.ZERO:
		var dir: Vector2 = street("E")[1]
		var facing := Vector2(dir.y, -dir.x) - dir * 0.45
		_tout = _seller("estraperlo", "gitano", tout_spot, atan2(facing.x, facing.y))
		people.append({"n": _tout, "id": "estraperlo", "txt": "estraperlo", "who": "gitano"})

## where a stall's seller stands: beside the trailer, or behind the table (one of a pair's, a step towards the other)
static func seller_spot(s: Dictionary) -> Vector2:
	if Puestos.TRAILERS.has(String(s["kind"])):
		return Puestos.spot_of(s, -2.75, 0.3)
	return Puestos.spot_of(s, float(s["junto"]) * 0.4 if s.has("junto") else 0.7, -1.5)

## you, stood before a stall's table (no deeper into the street than `deep`)
func _before(s: Dictionary, pp: Vector2, deep: float) -> bool:
	var v: Vector3 = Puestos.xf_of(s).affine_inverse() * Vector3(pp.x, MapData.height(s["p"]), pp.y)
	return absf(v.x) < float(s["w"]) / 2.0 + 0.3 and v.z > -0.3 and v.z < deep

## The seller of a pair keeps both its stalls, «un solo vendedor entre ambos»: they wait between the two tables and
## go behind the table of the one you stand before (their `home`: game.gd walks whoever keeps a place back to it), and
## that one is then the stall they sell at (try_on); with you before neither, back between the two. Turned back to the
## street when you are gone and not looking.
const TEND_NEAR := 12.0

## where the seller of a pair waits: between its two tables, behind the slit
func pair_rest(e: Dictionary) -> Vector2:
	return (seller_spot(stall(String(e["ids"][0]))) + seller_spot(stall(String(e["ids"][1])))) / 2.0

func _tend() -> void:
	if not on() or G.indoors or G.get("player") == null or G.player == null:
		return
	var pp: Vector2 = G.player.p
	for e in people:
		if not e.has("ids"):
			continue
		var n = e["n"]
		if not is_instance_valid(n) or n.away:
			continue
		if (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
			continue
		var d: float = (n.p as Vector2).distance_to(pp)
		var at: Vector2 = pair_rest(e)
		var before := ""
		if d <= TEND_NEAR:
			for id in e["ids"]:
				var s: Dictionary = stall(String(id))
				if not s.is_empty() and _before(s, pp, 2.6):
					at = seller_spot(s)
					before = String(id)
					break
		if at.distance_to(n.home) > 0.3:
			n.home = at
		if before != "":
			n.set_meta("mercao_puesto", before)
		if d > TEND_NEAR:
			var own: Dictionary = stall(String(n.get_meta("mercao_puesto", e["id"])))
			if not own.is_empty() and (n.p as Vector2).distance_to(n.home) < 0.3 and absf(angle_difference(n.h, float(own["ang"]))) > 0.2 and not G.sees(n.p):
				n.h = float(own["ang"])

## at their stall: where they stand, or one of a pair anywhere behind its two tables
func at_post(e: Dictionary) -> bool:
	var n = e["n"]
	if not is_instance_valid(n):
		return false
	if not e.has("ids"):
		return (n.p as Vector2).distance_to(n.home) <= 0.3
	var a: Vector2 = seller_spot(stall(String(e["ids"][0])))
	var b: Vector2 = seller_spot(stall(String(e["ids"][1])))
	return Geometry2D.get_closest_point_to_segment(n.p, a, b).distance_to(n.p) <= 0.5

func _seller(id: String, who: String, at: Vector2, h: float, txt := ""):
	if txt == "":
		txt = id
	var voice: String = VOICES[who]
	seed(hash("mercao/" + id))                    # (the same face every Tuesday, and every time the game is played)
	if who.begins_with("manche") and randf() < 0.4:
		voice = "adult_m" if who == "manchego" else "adult_f"
	var look: Dictionary = G._neighbour_look(voice)
	look.erase("carro")
	match who:
		"manchego":
			look["hat"] = ["beret", "beret", "cap", ""].pick_random()
			look["top"] = [3, 6, 16, 12].pick_random()
		"manchega":
			look["hat"] = ""
			look["top"] = [7, 7, 16, 24].pick_random()
			look["mandil"] = [0x2f5fb8, 0xd23b3b, 0x2f9a4a].pick_random()
		"moro":
			look.merge({"skin": 0xc98e5f, "hair": 0x111111, "face": [2, 3, 5].pick_random(), "top": [13, 4, 12].pick_random(), "hat": ["", "", "cap"].pick_random(), "eye_color": 0x2a1c14}, true)
		"mora":
			look.merge({"skin": 0xc98e5f, "hair": 0x111111, "hat": "panoleta", "hat_color": [0x2f6bb5, 0xc0392b, 0x1f9a55].pick_random(), "top": 22, "shirt": [0x5a3d7a, 0x1f6e6e, 0x8a2f4a].pick_random(), "eye_color": 0x2a1c14, "glasses": 0}, true)
		"gitano":
			look.merge({"skin": 0xd49a6a, "hair": 0x111111, "pendant": 1, "earrings": 3, "top": [1, 1, 3, 4].pick_random(), "shirt": [0x26262b, 0xf8f8f8, 0xb23a3a].pick_random(),
				"hat": ["", "", "fedora"].pick_random(), "eye_color": 0x2a1c14}, true)
		"gitana":
			look.merge({"skin": 0xd49a6a, "hair": 0x111111, "hair_style": [16, 21, 2].pick_random(), "earrings": 2, "pendant": 1, "top": 22, "estampado": 2,
				"shirt": [0xb23a3a, 0xe8553d, 0x26262b].pick_random(), "hat": "", "eye_color": 0x2a1c14, "lashes": 2}, true)
	if id == "estraperlo":
		look.merge({"top": 20, "shirt": 0x25445f, "hat": "cap", "hat_color": 0xa82d27, "pendant": 0}, true)
	randomize()
	var n = G._make_npc("", look, voice, at, true)
	n.name_key = "n_mercao_" + txt
	n.still = true
	if "fade_own" in n:                           # (not drawn far off, fading and never popping: see SELLER_FAR)
		n.fade_own = SELLER_FAR + SELLER_FADE
	n.home = at
	n.h = h
	n.away = true
	n.visible = false
	n.set_meta("mercao", txt)                     # (what they say and sell)
	n.set_meta("mercao_voice", group(who))
	n.set_meta("mercao_puesto", id)               # (their own stall)
	n.sync()
	return n

func seller(id: String):                      # (of either stall of a pair: the one who keeps both)
	for e in people:
		if String(e["id"]) == id or (e.get("ids", []) as Array).has(id):
			return e["n"]
	return null

## A couple of packs peeking out of his own jacket. Keep them on the bobbing
## torso and out of the shared clothing model, including on deferred sellers.
func _jacket_pocket(n) -> void:
	if n.inner.has_node("Bolsillo"):
		return
	var pocket := Node3D.new()
	pocket.name = "Bolsillo"
	var angle := -0.38
	var radius: float = n._r_at(0.58, angle) + 0.045
	pocket.position = Vector3(sin(angle) * radius, 0.58, cos(angle) * radius)
	pocket.rotation = Vector3(-0.18, angle, 0)
	n.inner.add_child(pocket)
	for side in [-1, 1]:
		var pack := Node3D.new()
		pack.position = Vector3(side * 0.059, 0.047 - side * 0.014, 0.0)
		pack.rotation.z = -side * 0.09
		pocket.add_child(pack)
		pack.add_child(Parts.part("box", 0xfff4da, Vector3.ZERO, Vector3(0.105, 0.148, 0.048)))
		pack.add_child(Parts.part("box", 0xc52e24 if side < 0 else 0x296f89, Vector3(0, 0.052, 0), Vector3(0.106, 0.052, 0.05)))
		pack.add_child(Parts.part("box", 0xe7b756, Vector3(0, 0.018, 0.025), Vector3(0.083, 0.009, 0.003)))
	pocket.add_child(Parts.part("box", 0x183149, Vector3(0, -0.043, 0.011), Vector3(0.273, 0.144, 0.07)))
	pocket.add_child(Parts.part("box", 0x476882, Vector3(0, 0.019, 0.045), Vector3(0.274, 0.021, 0.015)))

## at their stalls, or gone with their vans
func _staff(here: bool) -> void:
	if not here:
		_offered_nearby = false
	for e in people:
		var n = e["n"]
		if n == null or not is_instance_valid(n):
			continue
		if here:
			n.prepare_appearance()
			if n == _tout:
				_jacket_pocket(n)
		n.away = not here
		n.visible = here
		if here:
			n.p = n.home
			n.state = "idle"
			n.sync()
			n.reset_physics_interpolation()

## one of those near you cries their goods
func _cries(dt: float) -> void:
	_cry -= dt
	if not open() or G.dlg != null or G._ask != null or G.indoors or not (G.phase == "play" or G.phase == "free"):
		return
	# He speaks to a passer-by, not across the whole street. Re-arm only after leaving.
	if is_instance_valid(_tout) and not _tout.away:
		var distance: float = _tout.p.distance_to(G.player.p)
		if distance > 10.0:
			_offered_nearby = false
		elif distance < 4.5 and not _offered_nearby and G.in_car == null and not _tout.is_barking():
			_offered_nearby = true
			var line: String = Loc.t("mercao_chisteo") % price(SELL.estraperlo.shop) if G.fumar.known() else Loc.t("mercao_grito_estraperlo").pick_random()
			_tout.bark(line, 3.4)
			_cry = 3.5
			return
	if _cry > 0.0:
		return
	_cry = randf_range(CRY[0], CRY[1])
	var near: Array = people.filter(func(e): return e["n"] != _tout and is_instance_valid(e["n"]) and not e["n"].away and not e["n"].is_barking() and e["n"].p.distance_to(G.player.p) < CRY_NEAR)
	if near.is_empty():
		return
	var e: Dictionary = near.pick_random()
	e["n"].bark(String(Loc.t("mercao_grito_" + String(e.get("txt", e["id"]))).pick_random()), 3.4)

# ---------------- talking and buying ----------------
func talk(n) -> bool:
	if n == null or not is_instance_valid(n) or not n.has_meta("mercao"):
		return false
	var id: String = String(n.get_meta("mercao"))
	var who := "manchego" if id == "azafran" else "gitano"      # (the saffron buyer: one of the stalls' people while they set up or pack)
	for e in people:
		if String(e["id"]) == id:
			who = String(e["who"])
	var g := group(who)
	if not open():
		var late: bool = phase() in ["recogen", "se_van"]
		G.say(n.shown_name(), [Loc.t("mercao_%s_%s" % ["recogiendo" if late else "montando", g]).pick_random()], n.voice)
		return true
	if id == "azafran":                             # (selling, he is a saffron buyer before anything: azafran.gd talk)
		return G.get("azafran") != null and G.azafran.talk(n)
	if recao.sells(n):                             # (the week's errand: this stall has what you were sent for; recao.gd)
		recao.offer(n, g)
		return true
	var pool: Array = Loc.t("mercao_habla_" + id)
	var lines: Array = pool[int(_chat.get(id, 0)) % pool.size()]
	_chat[id] = int(_chat.get(id, 0)) + 1
	G.say(n.shown_name(), lines, n.voice, func(): _offer(n, id, g))
	return true

func _offer(n, id: String, g: String) -> void:
	var prev: String = G.phase
	var options := []
	var question: String = Loc.t("puesto_ask")
	var sell: Dictionary = SELL.get(id, {})
	var locked := false
	if sell.get("how", "") == "armario":
		if G.chavisca or int(G.stats.get("vizum", 0)) >= 1 or (G.tiendas_ropa != null and G.tiendas_ropa.unlocked()):
			var q: String = "mercao_q_" + id if Loc.TX.has("mercao_q_" + id) else "mercao_q_armario_" + g
			question = Loc.t(q) % fitting(id, G.day_n).prices.values().min()
			options.append([Loc.t("mercao_probar"), func():
				G.phase = prev
				try_on(n, id, g)])
		else:
			locked = true
			question = Loc.t("mercao_sin_vizum_" + g).pick_random()
	if id == "estraperlo" and not G.fumar.known():
		locked = true
		question = Loc.t("mercao_no_fumas")
	elif Goods.STALLS.has(id):
		var first: String = Goods.STALLS[id][0]
		var cost := retail_price(first)
		if sell.get("how", "") != "armario" and Loc.TX.has("mercao_q_" + id):
			question = Loc.t("mercao_q_" + id) % cost
		var label: String = Loc.t("mercao_comprar") % cost if Goods.STALLS[id].size() == 1 else Loc.t("venta_comprar")
		options.append([label, _counter.bind(n, id, false, prev)])
	if locked and options.is_empty() and sellable().is_empty():
		G.say(n.shown_name(), [question], n.voice)
		return
	options.append([Loc.t("mercao_vender"), _counter.bind(n, id, true, prev)])
	options.append([Loc.t("mercao_no"), func():
		G.phase = prev
		G.say(n.shown_name(), [Loc.t("mercao_adios_" + g).pick_random()], n.voice)])
	G.ask(n, n.shown_name(), question, options)

static func retail_price(id: String) -> int:
	match id:
		"vino": return price(SELL.vino.shop)
		"galletas_perro": return price(SELL.animales.shop)
		"cajetilla": return price(SELL.estraperlo.shop)
	if Goods.PRICES.has(id):
		return Goods.PRICES[id]
	return int(RecaoS.goods_of(id).get("price", 0))

func _available(n, stall_id: String) -> bool:
	return is_instance_valid(n) and not n.away and open() and n == seller(stall_id) and not G.indoors

func _counter(n, stall_id: String, selling: bool, prev: String) -> void:
	G.phase = prev
	if not _available(n, stall_id):
		return
	var catalog := {}
	if selling:
		for t in sellable():
			catalog[t.id] = {"name":"inv_n_" + t.id, "price":t.euros, "units":t.n}
		if catalog.is_empty():
			G.say(n.shown_name(), [Loc.t("puesto_none")], n.voice)
			return
	else:
		for id in Goods.STALLS[stall_id]:
			catalog[id] = {"name":"inv_n_" + id, "price":retail_price(id), "units":PerrosS.BISCUIT_PACK if id == "galletas_perro" else 1}
	G.mostrador._window(n, {"id":"mercao", "goods":catalog.keys(), "catalog":catalog,
		"selling":selling, "trade":trade.bind(n, stall_id, selling)}, prev)

## Revalidate against live stock and wallet at the moment of payment.
func trade(id: String, n, stall_id: String, selling: bool) -> bool:
	if not _available(n, stall_id):
		return false
	if selling:
		for t in sellable():
			if t.id == id:
				G.inventario.remove_item(id, t.n)
				G.money += t.euros
				G._refresh_counts()
				return true
		return false
	if id not in Goods.STALLS.get(stall_id, []) or (id == "cajetilla" and not G.fumar.known()):
		return false
	var cost := retail_price(id)
	if cost < 1 or G.money < cost:
		return false
	G.money -= cost
	G.stats["mercao"] = int(G.stats.get("mercao", 0)) + 1
	G.inventario.add_item(id, PerrosS.BISCUIT_PACK if id == "galletas_perro" else 1)
	G._refresh_counts()
	return true

## the fitting room's screen in the middle of the street, before the stall: what it has, at the market's price
func try_on(n, id: String, g: String) -> void:
	var sell: Dictionary = SELL[id]
	var s := stall(String(n.get_meta("mercao_puesto", id)) if n != null and is_instance_valid(n) else id)
	var spot: Vector2 = Puestos.spot_of(s, 0.0, 1.5)
	var kind := {"opt": int(sell["opt"]), "title": "arm_shop_title_mercao_" + id, "poor": "mercao_pobre_" + g, "bought": "mercao_vendido_" + g, "bye": "mercao_hasta_" + g}
	for k in ["col", "have", "have_btn", "wear"]:
		if sell.has(k):
			kind[k] = sell[k]
	kind.merge(fitting(id, G.day_n), true)
	G.open_shop_ropa(spot, float(s["ang"]), Vector2.ZERO, price(int(sell["shop"])), n, kind)

# ================= the shoppers =================
## Anonymous neighbours doing the market while it sells, old women with their trolleys above all: down both side
## streets and round the bend, going from stall to stall and standing to look at them, pottering about the way between
## times (game.gd's pottering, round a spot that moves on along it), and neighbours like any other to talk to. They
## turn up and go where you are not looking, one at a time. Many more of them since 7 Dec 2026 (the user: "Que parezca
## más vivo y repleto, como un verdadero mercado lleno de gente y actividad").
const CROWD := 44
const CROWD_PHONE := 20          # (on the phones, as many as it had before)
const CROWD_FEW := 12            # (the settings' "gente" at its lowest)
const CROWD_MIX := ["old_f", "old_f", "old_f", "adult_f", "adult_f", "old_m", "old_m", "adult_m"]
const CROWD_AWAY := 22.0         # nobody turns up or goes nearer you than this
const CROWD_MOVE := 50.0         # seconds, more or less, before one moves on along the stalls
## The shopping trolley: about six in ten of them pull one (the user, 7 Dec 2026: "Hay que aumentar la probabilidad
## de que salgan NPCs con carritos aquí. Como al 40%"; then, told that only the old women had it: "Entonces mejor al
## 60%, así vemos más carritos"). By voice, the chance for one who has not got it from the town's own looks (a fifth
## of the old women and one old man in twenty have): 85 % of the old women in all, 60 % of the other women, 45 % of
## the old men, one in five of the other men; with the mix above, 61 %.
const TROLLEY := {"old_f": 0.8125, "adult_f": 0.6, "old_m": 0.42, "adult_m": 0.2}
const TROLLEY_COLOURS := [0xb8202a, 0xb8202a, 0xb8202a, 0xa01c2c, 0x2a3f7a, 0x2f5a36, 0x2a2a2e, 0x6a4030, 0x6a3a8a, 0x7a7d80, 0xc8a040, 0x3a7a9a]
const BROWSE := 0.8              # of the times one has stood a while, how often the next thing is a stall to go and look at
const BROWSE_REACH := 16.0       # (no farther along the way than this)
const LOOK := [5.0, 12.0]        # seconds stood looking at a stall

var crowd: Array = []            # {n, and while they go to a stall: path (the spots to walk to), stall}
var crowd_cap := -1              # (the self-test's: no more than this, to measure what they cost)
var _lane := Vector2.ZERO        # from where to where round the ring (ring()) the stalls stand
var _turning: Array = []         # those turning to the stall they have come to

## Lighter where the machine is (the user through Optimización, 7 Dec 2026, on the market's cost -- it halved the
## frames where it is fullest -- yes to: the shoppers by the graphics' level; the sellers not drawn far off, «déjalo en
## 50 metros, no me gustaría que los vendedores hiciesen pop en pantalla de repente»; and no clutter, scraps or back
## lot in Muy baja and on phones).
## The shoppers by level: Muy baja, Baja, Media, Alta, Ultra (the figures are Eventos's). A phone, CROWD_PHONE at most.
const CROWD_LEVEL := [12, 22, 32, 44, 44]
## The sellers are whole up to here and fade out over the next metres (chara.gd fade_far, by game.gd's neighbours'
## loop: npc.gd fade_own, Optimización's), hidden and still past them.
const SELLER_FAR := 50.0
const SELLER_FADE := 20.0
var level_as := -1          # (the self-test's: the level to go by, whatever the options say)
var lean_as := -1           # (the self-test's: 1 lean, 0 not, whatever the machine is)
var _lean_built := false

## the graphics' level, 0 Muy baja to 4 Ultra: the preset chosen, or the nearest by how far it draws
func level() -> int:
	if Settings.lite or int(Settings.data.get("gente", 1)) <= 0:
		return 0
	if level_as >= 0:
		return level_as
	var k: int = Settings.preset()
	if k < 0:
		k = [1, 3, 4, 4][clampi(int(Settings.data.get("draw", 1)), 0, 3)]
	return clampi(k, 1, 4)

## Muy baja and phones: the stalls, their vans and their people, and nothing else
func lean() -> bool:
	if lean_as >= 0:
		return lean_as == 1
	return level() == 0 or OS.has_feature("mobile")

func crowd_limit() -> int:
	if not open():
		return 0
	var n: int = CROWD_LEVEL[level()]
	if OS.has_feature("mobile"):
		n = mini(n, CROWD_PHONE)
	return n if crowd_cap < 0 else mini(n, crowd_cap)

## The budget is for shoppers. Vendors are separate, as are passers-by
## on the middle street. Count each neighbour once, even while arriving.
var _aisles: Array
var _near_aisles: Rect2
var _named_count := 0

func _in_aisle(p: Vector2) -> bool:
	if not _near_aisles.has_point(p):
		return false
	for i in range(1, _aisles.size()):
		if Geometry2D.get_closest_point_to_segment(p,_aisles[i-1],_aisles[i]).distance_squared_to(p) <= 36.0:
			return true
	return false

func named_shoppers() -> int:
	if not open():
		return 0
	var count := 0
	var trips: Dictionary = G.paseos.horarios.trips
	for n in G.named.values():
		if not is_instance_valid(n) or n.away:
			continue
		if _in_aisle(n.p):
			count += 1
			continue
		var trip: Dictionary = trips.get(n.id,{})
		if trip.get("mode") in ["walk","travel"] and _in_aisle(trip.to):
			count += 1
	return count

func crowd_size() -> int:
	return maxi(0, crowd_limit() - named_shoppers())

## Keep visible shoppers in place. If there is no unseen shopper to
## replace, wait before offering another optional spot.
func room_for_shopper() -> bool:
	var left := crowd_size()
	if left <= 0:
		return false
	var needed := crowd.size() - left + 1
	if needed <= 0:
		return true
	for entry in crowd:
		var n = entry.n
		if not is_instance_valid(n) or (n.p.distance_to(G.player.p) > CROWD_AWAY and not G.sees(n.p)):
			needed -= 1
			if needed == 0:
				return true
	return false

## Several visitors can choose a spot during one frame. Balance once their
## moves and reservations are recorded, before drawing the next frame.
var _balance_pending := false

func _after_arrivals() -> void:
	if not _balance_pending:
		_balance_pending = true
		_balance.call_deferred()

func _balance() -> void:
	_balance_pending = false
	if open():
		_trim_shoppers(false)

## a spot of the way between the stalls, down either side street or round the bend: `at` metres round the ring, or
## anywhere along it; or not far from `around`
func _crowd_spot(around = null, at := -1.0) -> Vector2:
	if at < 0.0:
		at = randf_range(_lane.x - 3.0, _lane.y + 3.0)
	if around is Vector2:
		at = clampf(ring_s(around) + randf_range(-14.0, 14.0), _lane.x - 3.0, _lane.y + 3.0)
	var r := ring_at(at)
	return (r[0] as Vector2) + (r[2] as Vector2) * randf_range(-1.6, 1.6)

func _shopper(at: Vector2):
	var voice: String = CROWD_MIX.pick_random()
	var look: Dictionary = G._neighbour_look(voice)
	if not bool(look.get("carro", false)) and randf() < float(TROLLEY.get(voice, 0.0)):
		look["carro"] = true                          # (the shopping trolley, as the town's: game.gd _neighbour_look)
		look["carro_color"] = TROLLEY_COLOURS.pick_random()
		var cut := randf()
		if cut < 0.13:
			look["carro_dibujo"] = "liso"
		elif cut < 0.25:
			look["carro_dibujo"] = "flores"
	var kinds: Array = range(G.NEIGHBOUR_VOICES.size()).filter(func(i): return G.NEIGHBOUR_VOICES[i] == voice)
	look["voice_i"] = kinds.pick_random()
	var n = G.spawn_neighbour(at, false, look)
	n.home = at
	n.set_meta("mercao_gente", true)
	n.sync()
	return n

## as many as this hour has (`force`: at once, looked at or not: a game beginning, the self-test)
func _trim_shoppers(force: bool) -> int:
	_named_count = named_shoppers()
	var want := maxi(0, crowd_limit() - _named_count)
	var pp: Vector2 = G.player.p
	var i := crowd.size() - 1
	while i >= 0:
		var n = crowd[i]["n"]
		if not is_instance_valid(n):
			crowd.remove_at(i)
		elif crowd.size() > want and (force or (n.p.distance_to(pp) > CROWD_AWAY and not G.sees(n.p))):
			G.npcs.erase(n)
			n.queue_free()
			crowd.remove_at(i)
		i -= 1
	return want

func _crowd(force := false) -> void:
	var want := _trim_shoppers(force)
	var pp: Vector2 = G.player.p
	var tries := 160 if force else 1
	while crowd.size() < want and tries > 0:
		tries -= 1
		# (each to a stretch of the way of their own, so that no part of the market is left empty)
		var at := _crowd_spot(null, lerpf(_lane.x - 3.0, _lane.y + 3.0, (float(crowd.size()) + randf()) / float(maxi(1, want))))
		if force or (at.distance_to(pp) > CROWD_AWAY and not G.sees(at)):
			crowd.append({"n": _shopper(at)})
	if force:
		return
	for e in crowd:
		_browse(e)

## What one of them does next, looked at twice a second. Stood a while and with nothing to do, most times they pick a
## stall not far along the way and walk to it -- to the middle of the way before it, then up to its table -- and stand
## there looking at it (game.gd walks them: "walk" to `tgt`, and off somewhere else if they bump into something);
## the other times their spot moves on along the stalls and they potter about it as the town's neighbours do.
## `sure`: now, whatever the dice say (the self-test).
func _browse(e: Dictionary, sure := false) -> void:
	var n = e["n"]
	if not is_instance_valid(n) or n.away or (n.far_skip and not sure):
		return
	if n.state != "idle" or (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
		return
	var path: Array = e.get("path", [])
	if not path.is_empty():
		if (n.p as Vector2).distance_to(path[0]) > 1.0:   # (they never got there: something in the way)
			e.erase("path")
			return
		path.pop_front()
		if not path.is_empty():
			_walk_to(n, path[0])
			return
		e.erase("path")                               # at the stall: turned to it, a good look
		var s: Dictionary = stall(String(e.get("stall", "")))
		if not s.is_empty():
			var mid: Vector2 = Puestos.spot_of(s, 0.0, -0.4)
			e["face"] = atan2(mid.x - n.p.x, mid.y - n.p.y)
			if not _turning.has(e):
				_turning.append(e)
		n.t = randf_range(float(LOOK[0]), float(LOOK[1]))
		return
	if n.t > 0.6 and not sure:                        # (still stood there)
		return
	if not sure and randf() > BROWSE:
		if randf() < 0.5:
			n.home = _crowd_spot(n.home)
		return
	var here: float = ring_s(n.p)
	var near: Array = stalls.filter(func(s): return absf(float(s.get("s", -999.0)) - here) < BROWSE_REACH and String(s["id"]) != String(e.get("stall", "")))
	if near.is_empty():
		n.home = _crowd_spot(n.home)
		return
	var to: Dictionary = near.pick_random()
	var spot := Vector2.INF
	for _try in range(4):
		# (to one side or the other: the middle of its front is yours, where the fitting room and Josefa's knickers put you)
		var q: Vector2 = Puestos.spot_of(to, (1.0 if randf() < 0.5 else -1.0) * randf_range(0.8, float(to["w"]) / 2.0 - 0.55), randf_range(0.95, 1.3))
		if not G.npcs.any(func(o): return o != n and is_instance_valid(o) and not o.away and (o.p as Vector2).distance_to(q) < 0.85):
			spot = q
			break
	if spot == Vector2.INF:
		return
	var lane: Vector2 = (ring_at(float(to["s"]))[0] as Vector2).lerp(spot, 0.25)
	e["stall"] = String(to["id"])
	e["path"] = [spot] if (n.p as Vector2).distance_to(spot) < 3.5 else [lane, spot]
	n.home = lane
	_walk_to(n, (e["path"] as Array)[0])

func _walk_to(n, q: Vector2) -> void:
	n.tgt = q
	n.state = "walk"
	n.t = (n.p as Vector2).distance_to(q) / 1.3 + 3.0
	n.wstuck = 0.0

## those who have come to a stall turn to it (every tick: a turn made twice a second would be seen as jerks)
func _turn(dt: float) -> void:
	var i := _turning.size() - 1
	while i >= 0:
		var e: Dictionary = _turning[i]
		var n = e["n"]
		if not is_instance_valid(n) or n.state != "idle" or not e.has("face") or absf(angle_difference(n.h, float(e["face"]))) < 0.03:
			e.erase("face")
			_turning.remove_at(i)
		elif not ((G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n)):
			n.h = lerp_angle(n.h, float(e["face"]), 1.0 - exp(-6.0 * dt))
		i -= 1

## Whom you mean to talk to with one of them beside you at a stall: stood before its table, its seller (game.gd
## _find_interaction takes the nearest neighbour, and the seller is across the table). Only they give way: a
## neighbour with a name beside you is still who you talk to.
const SELLER_REACH := 3.4

func prefer(n):
	if not on() or n == null or not n.has_meta("mercao_gente"):
		return n
	var pp: Vector2 = G.player.p
	for e in people:
		var who = e["n"]
		if not is_instance_valid(who) or who.away or (who.p as Vector2).distance_to(pp) >= SELLER_REACH:
			continue
		for id in e.get("ids", [e["id"]]):          # (either stall of a pair: its seller comes to the one you stand before, _tend)
			var s: Dictionary = stall(String(id))
			if not s.is_empty() and (s["p"] as Vector2).distance_squared_to(pp) <= 36.0 and _before(s, pp, 1.9):
				return who
	if saffron_man != null and is_instance_valid(saffron_man) and not saffron_man.away and (saffron_man.p as Vector2).distance_to(pp) < SAFFRON_REACH:
		return saffron_man                        # (the saffron buyer before a shopper going by him)
	return n

# ================= its murmur =================
## The people of a market heard about its stalls while it sells and there is somebody doing it: the town's murmur (the
## terrazas', ambience.gd) from a few spots along the way, each at a pitch and a point of the recording of its own so
## that they are never heard in step; as loud as it is at MURMUR_FULL metres, a whisper past the vans.
const MURMUR := "res://assets/audio/murmur.wav"
const MURMUR_AT := 5             # spots round the ring
const MURMUR_DB := -9.0
const MURMUR_FULL := 9.0
const MURMUR_HEARD := 75.0
const MURMUR_PITCH := [1.0, 0.93, 1.06, 0.97, 1.03]

var _murmurs: Array = []         # AudioStreamPlayer3D

func murmur_on() -> bool:
	return open() and (not crowd.is_empty() or _named_count > 0)

func _murmur_make() -> void:
	if stalls.is_empty() or not ResourceLoader.exists(MURMUR):
		return
	var s = load(MURMUR)
	if s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD     # (with where it ends: without it the loop does not play on; ambience.gd _file_stream)
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	elif s != null:
		s.set("loop", true)
	if s == null:
		return
	for k in range(MURMUR_AT):
		var at: Vector2 = ring_at(lerpf(_lane.x, _lane.y, (float(k) + 0.5) / float(MURMUR_AT)))[0]
		var p := AudioStreamPlayer3D.new()
		p.stream = s
		p.bus = "SFX"
		p.pitch_scale = float(MURMUR_PITCH[k % MURMUR_PITCH.size()])
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		p.unit_size = MURMUR_FULL
		p.max_distance = MURMUR_HEARD
		p.volume_db = -60.0
		G.add_child(p)
		p.global_position = Vector3(at.x, MapData.height(at) + 1.5, at.y)
		_murmurs.append(p)

func _hear(dt: float) -> void:
	if _murmurs.is_empty():
		return
	var on_: bool = murmur_on() and G.phase in ["play", "free", "talking", "failed", "flyover", "cutscene"] and not G.paused and not G.map_open
	var few: float = clampf(float(crowd.size() + _named_count) / float(CROWD), 0.3, 1.0)       # (fewer people, less of it)
	for p: AudioStreamPlayer3D in _murmurs:
		var want: float = MURMUR_DB + linear_to_db(few) if on_ and p.global_position.distance_to(G.player.global_position) < MURMUR_HEARD + 10.0 else -60.0
		p.volume_db = move_toward(p.volume_db, want, 30.0 * dt)
		if p.volume_db > -58.0 and not p.playing:
			p.play(randf() * p.stream.get_length())
		elif p.volume_db <= -59.0 and p.playing:
			p.stop()

# ================= the neighbours with a name =================
## While it sells, the market calls every neighbour with a name who is free (the user, 6 Dec 2026: "todos los NPCs
## únicos que no tengan que estar en otra posición (trabajando, misiones), estarán participando en el Evento"; who is
## free is rondas.gd's to say). Until ALL_UNTIL all of them; after it about a third at a time, in turns of TURN hours
## ("Sí, adelante").
const ALL_UNTIL := 14.0
const TURN := 1.5

func calls(id: String) -> bool:
	if id == "alcaldesa":
		return open() and G.clock < 14.0 and not recao.keeps_home(id)
	# These neighbours have their own rounds. La Futura Viuda visits the stalls via her own plan.
	if id in ["tiburcia","viuda","maite","nuria","venancio"] or (id=="divorciado" and G.clock>=16.5 and G.clock<22.5): return false
	if not open():
		return false
	if recao.keeps_home(id):                       # (the one who rings this Tuesday cannot go: that is why they ring; recao.gd)
		return false
	if id=="edmundo": return 14.5<=G.clock and G.clock<17.0
	# Keep the general morning invitations and afternoon rotations. Between
	# shifts the co-op is too far for this trip. After work she gets a turn.
	if id == "loli" and (14.0 <= G.clock and G.clock < 16.0 or G.clock >= 19.5):
		return G.clock >= 19.5
	if id == "josefa" and bragas.keeps_home():      # (she cannot leave the house, she says: not until you have brought her knickers; bragas.gd)
		return false
	# Ana has a single window between shifts, across two general rotations.
	if id == "moda_amv" and G.clock >= 14.0 and G.clock < 17.0:
		return true
	if float(G.clock) < ALL_UNTIL:
		return true
	var ids: Array = G.named.keys()
	ids.sort()
	var i: int = ids.find(id)
	return posmod((i if i >= 0 else hash(id)) + int(float(G.clock) / TURN), 3) == 0

## where they stand: before the stalls, a spot each
func unique_spots() -> Array:
	var out: Array = []
	if not room_for_shopper():
		return out
	_after_arrivals()
	for s: Dictionary in stalls:
		for x in [-0.9, 0.9]:
			var q: Vector2 = Puestos.spot_of(s, x, 2.0)
			if not G.npcs.any(func(n): return is_instance_valid(n) and not n.away and n.p.distance_to(q) < 1.3):
				out.append(q)
	return out

# ================= its notice on the fair banners, its page, its word on the radio =================
## The town's fair banners (pancarta.gd: those hung over the streets, the bus station's, the stone arches', the
## corner's poster; «JORNADAS DEL AZAFRÁN» by default) say the market's notice all Tuesday, from midnight to midnight,
## and their own words the rest of the week ("Quita la pancarta y pon el cartel en los carteles de evento que tenemos
## (los que tienen por defecto jornadas del azafrán) y ahí los martes que ponga el aviso del mercao", 7 Dec 2026: the
## market has no banner of its own). The notice reads «MARTES» and the banners wear the market's look with it, pale
## grey and navy with fruit in the corners (the user to Pretil, 7 Dec 2026: «no hace falta "hoy", con que ponga martes
## mejor»; «que tenga colores completamente distintos para llamar la atención»: pancarta.gd cambiar(lines, true)). On
## its day what the banners say and wear is set against what they should (a game loaded hangs them anew with their own
## words and look); off its day their own are put back only if this market put the notice up, never over another's.
const Pancarta = preload("res://scripts/pancarta.gd")
const SIGN := ["MARTES, EL MERCAO'", "EN EL RECINTO FERIAL"]

func sign_day() -> bool:
	return not off and not stalls.is_empty() and int(G.weekday) == DAY

var _sign_up := false            # the notice up is this market's own doing

func _signs() -> void:
	if not sign_day():
		if _sign_up:
			_sign_up = false
			Pancarta.cambiar([Pancarta.linea(0), Pancarta.linea(1)], false)
		return
	_sign_up = true
	for e in Pancarta.letreros:
		var i := int(e[1])
		if not is_instance_valid(e[0]) or i >= SIGN.size():
			continue
		if (e[0] as Label3D).text != String(SIGN[i]) or not Pancarta.es_mercado():
			Pancarta.cambiar(SIGN, true)
			return

## its card in the Agenda's Eventos page (game.gd _comunidad_page): its name, when, where, what; `state` "now" while it
## sells, "today" from the vans' coming until then
func agenda() -> Dictionary:
	var from := 0.0
	var to := 0.0
	for row in PHASES:
		if String(row[1]) == "abierto":
			from = float(row[0])
		elif String(row[1]) == "recogen":
			to = float(row[0])
	var ph := phase()
	return {"name": Loc.t(name_key()), "state": "now" if ph == "abierto" else ("today" if ph in ["llegan", "montan", "colocan"] else ""),
		"lines": [Loc.t("ev_mercao_cuando") % [int(from), int(to)], Loc.t("ev_mercao_donde"), Loc.t("ev_mercao_que")]}

## the radio's word about it: the evening before, and the day itself until it packs up
func radio() -> String:
	if off or stalls.is_empty():
		return ""
	if phase() in ["llegan", "montan", "colocan", "abierto"]:
		return Loc.t("mercao_radio_hoy") if clips().is_empty() else ""      # (the town crier says it himself: _radio_tick)
	if since(int(G.weekday), float(G.clock)) >= 168.0 - (24.0 - TALK_EVE):
		return Loc.t("mercao_radio_manana")
	return ""

# ================= a word from those who do not come =================
## Those with a script of their own before game.gd's common talk, and those who never leave their post, say their word
## of the market once that Tuesday, and then what they always say (eventos.gd word_of; Loc "<id>_mercao", as the
## rest). WORD_THERE: only standing at it (Koke, by his taxis in the middle street; Eduț, brought to the stalls);
## WORD_AFAR: wherever they are. El Pochi has none: his talks are the user's own.
const WORD_THERE := ["koke", "edut"]
const WORD_AFAR := ["xandro", "ecoletas", "cuartos", "faenas", "marciano", "nino_negro", "katakumba", "alcaldesa", "madre_alcalde", "comentarista"]

func word_key(n) -> String:
	var id := String(n.id)
	if id == "cuartos" and G.apuestas.venue in ["campo","mercao"]:
		return "" # Use the match dialogue or his bargaining line here.
	if WORD_THERE.has(id):
		var b: Array = bounds()
		if (n.p as Vector2).distance_to(b[0]) > float(b[1]) + 8.0:
			return ""
	elif not WORD_AFAR.has(id):
		return ""
	if id == "edut" and G.stats.has("edut_verdad"):      # (he has told you he is no Romanian: no act with you)
		return "edut_mercao_manchego"
	return id + "_mercao"

# ================= the town crier on the radio =================
## The first time the radio is on in a car on its Tuesday (from the vans' coming until it packs up), whatever the
## station, the town crier reads its notice over the tune: one of the clips of radio/eventos/mercao at random, none
## again until all have been heard ("un audio que sonará la primera vez que pongas la radio un martes sea la cadena
## que sea, hay cuatro para que suene una al azar cada vez y que no se repitan", 7 Dec 2026; ambience.gd play_spot).
## Kept in G.stats: "mercao_pregon_dia" (the day it was last heard), "mercao_pregones" (the clips heard of this
## round, by file name). With it a written line, for those who play without sound. If the clips are missing, the
## written note of the radio's card does it (radio(), below).
const SPOT_AFTER := 2.0                       # seconds of radio before he comes in
var _spot_t := 0.0
var _clips = null                             # the clips, once looked for

func clips() -> Array:
	if _clips == null:
		_clips = Ambience.spots(ID)
	return _clips

## is it a day for it, and not heard yet today?
func spot_today() -> bool:
	return not off and not stalls.is_empty() and int(G.weekday) == DAY and phase() in ["llegan", "montan", "colocan", "abierto"] \
		and int(G.stats.get("mercao_pregon_dia", -1)) != int(G.day_n)

## one of those not heard in this round, at random; the round over, any but the last one
func spot_choice() -> String:
	var all: Array = clips()
	if all.is_empty():
		return ""
	var heard: Array = G.stats.get("mercao_pregones", [])
	var left: Array = all.filter(func(p): return not heard.has(String(p).get_file()))
	if left.is_empty():
		left = all.filter(func(p): return all.size() == 1 or heard.is_empty() or String(p).get_file() != String(heard.back()))
	return String(left.pick_random())

func spot_heard(path: String) -> void:
	var all: Array = clips()
	var heard: Array = (G.stats.get("mercao_pregones", []) as Array).duplicate()
	if all.all(func(p): return heard.has(String(p).get_file())):      # (all heard: another round)
		heard = []
	heard.append(path.get_file())
	G.stats["mercao_pregones"] = heard
	G.stats["mercao_pregon_dia"] = int(G.day_n)

func _radio_tick() -> void:
	var on_air: bool = G.in_car != null and String(Ambience.current()).begins_with("radio_") and (G.phase == "play" or G.phase == "free") \
		and G.dlg == null and G.phone_call == null and not G.in_cutscene()
	if not on_air or not spot_today():
		_spot_t = 0.0
		return
	_spot_t += EVERY
	if _spot_t < SPOT_AFTER:
		return
	_spot_t = 0.0
	var path := spot_choice()
	if path != "" and Ambience.play_spot(path):
		spot_heard(path)
		G.hud.toast(Loc.t("mercao_pregon"), 8.0)

# ================= its errand: Josefa's knickers =================
## bragas.gd: she rings a Tuesday morning after her Vizum, sends a euro, and you buy her «Bragas de vieja» before the
## knickers' stall. What game.gd asks of an event's errand (eventos.gd) is passed on to it.
const BragasS = preload("res://scripts/bragas.gd")
var bragas
## recao.gd: after hers, every Tuesday one of the neighbours you know rings for something from the stalls, sends its
## price, and the seller of that kind of stall sells it to you by talking. It has until Thursday.
const RecaoS = preload("res://scripts/recao.gd")
var recao

# ================= the saffron buyer =================
## A fifth buyer of saffron, at the market, who pays twice what the town's four do (the user, 7 Dec 2026, asked what a
## stall would give for saffron: «Podemos poner un quinto comprador de azafrán en el mercao, que lo compre al doble que
## los habituales»). The same figure and the same deal as theirs (azafran.gd: its LOOK, its talk and lines, its count in
## the stats, its circle on the map), «Vendedor Azafrán 5», from the day the four are there (Tía Paca's "curro"). He
## comes and goes with the stalls' people, unseen, and buys while the market sells: before and after he is one more of
## them setting up or packing (talk). Not one of `people`: he has no stall and no cries of theirs.
const AzafranS = preload("res://scripts/azafran.gd")
const SAFFRON_X := 2            # times the four's price
const SAFFRON_AT := 4.0         # metres down the west street
const SAFFRON_REACH := 2.2      # nearer than this he is whom you mean, not a shopper going by (prefer)
var saffron_spot := Vector2.ZERO
var saffron_man
var _saffron_h := 0.0

func _saffron_sync(force := false) -> void:
	var az = G.get("azafran")
	if az == null or saffron_spot == Vector2.ZERO:
		return
	var there: bool = shown.has("furgos") and bool(az.unlocked())
	if saffron_man == null or not is_instance_valid(saffron_man):
		if not there:
			return
		saffron_man = G._make_npc("", AzafranS.LOOK.duplicate(), "adult_m", saffron_spot)
		saffron_man.name_key = "n_azafran_5"
		saffron_man.still = true
		saffron_man.home = saffron_spot
		saffron_man.h = _saffron_h
		saffron_man.away = true
		saffron_man.visible = false
		if "fade_own" in saffron_man:
			saffron_man.fade_own = SELLER_FAR + SELLER_FADE
		saffron_man.set_meta("mercao", "azafran")
		saffron_man.set_meta("azafran_x", SAFFRON_X)
		saffron_man.sync()
	var n = saffron_man
	if there == bool(n.away) and (force or not G.sees(saffron_spot)):
		n.away = not there
		n.visible = there
		if there:
			n.p = n.home
			n.h = _saffron_h
			n.state = "idle"
			n.sync()
			n.reset_physics_interpolation()
	var buys: bool = not n.away and open()
	if buys != n.has_meta("azafran"):
		if buys:
			n.set_meta("azafran", az.sellers.size())
			if not az.guests.has(n):
				az.guests.append(n)
		else:
			n.remove_meta("azafran")
			az.guests.erase(n)

# ================= sold to a stall =================
## Any stall's seller buys what is in your pockets that is not a key item, for half what it costs new (the user, 7 Dec
## 2026, of the errand's things: «se puede vender por la mitad de lo que se compró»; and asked where: «En cualquier
## vendedor del puesto se puede vender objetos no clave»). After a stall's own talk, or as one more answer where it
## asks you to buy: «Vender algo» opens a separate till with the entire list of eligible lots.
## WORTH: id -> [how many go at a time, what those cost new] for what the shops sell (a brick of Don Sifón 8 €,
## ten pitillos 3 € of a pack of twenty at 6, two dog biscuits 2 € of a pack of five at 5, the kebab in your pocket 5 €, as
## one at the kebab house: comida.gd PRICE -- the user, asked: «El kebab si se puede vender» --, so 3 €: a half that
## is not whole is rounded up, the kebab's and any other, «Hmm, mejor por 3€. Mejor redondeamos a la mitad alta»); the
## errand's goods by their own price (recao.gd GOODS). Saffron is not theirs to buy: the market has
## its own buyer for it, who pays twice the town's price (the saffron buyer, above). Henry's ham and anything else of a
## mission is a key item, not in the bag's list of things, and is never sold (the user: «No se venden, son objetos de
## misión (objetos clave) desaparecen al completarla o al fracasarla»).
const WORTH := {"vino": [1, 8], "pitillo": [10, 3], "cajetilla": [1, 6], "galletas_perro": [2, 2], "kebab": [1, 5]}

## what a stall gives for it: [how many go at a time, euros], or nothing if it is not taken
func sale_of(id: String) -> Array:
	var good: Dictionary = RecaoS.goods_of(id)
	var w: Array = [1, int(good["price"])] if not good.is_empty() else WORTH.get(id, [])
	if Goods.PRICES.has(id):
		w = [1, Goods.PRICES[id]]
	if w.is_empty() or int(w[1]) < 1:
		return []
	return [int(w[0]), int(ceil(float(w[1]) / 2.0))]      # (the half, rounded up)

## what you carry that a stall would take: [{id, name, n, euros}] (the bag's own list of things that are not key items)
func sellable() -> Array:
	var out: Array = []
	if G == null or G.inventario == null:
		return out
	for it in G.inventario.normal_items():
		var s: Array = sale_of(String(it["id"]))
		if not s.is_empty() and int(it["qty"]) >= int(s[0]):
			out.append({"id": String(it["id"]), "name": String(it["name"]) + (" ×%d" % int(s[0]) if int(s[0]) > 1 else ""), "n": int(s[0]), "euros": int(s[1])})
	return out

func givers(free_hands: bool) -> Array:
	return (bragas.givers(free_hands) if bragas != null else []) + (recao.givers(free_hands) if recao != null else [])

func sale_on() -> bool:                         # (sale_* is Josefa's errand, not a regular transaction)
	return bragas != null and bragas.can_buy()

func sale_buy() -> void:
	bragas.buy()

func sale_prompt() -> String:
	return bragas.buy_prompt()

func sale_spot() -> Vector3:
	return bragas.buy_spot()

func side_show(id: String) -> bool:
	if id == "recao" and recao != null:
		recao.show()
		return true
	if id != "bragas" or bragas == null:
		return false
	bragas.show()
	return true

func side_drop(id: String) -> bool:
	if id == "recao" and recao != null:
		recao.abort()
		return true
	if id != "bragas" or bragas == null:
		return false
	bragas.abort()
	return true

func side_talk(n) -> bool:
	return bragas != null and bragas.talk(n)

## what an errand sent you for, for them: before anything of their own talk (game.gd talk_to, through eventos.gd)
func hand_over(n) -> bool:
	return recao != null and recao.talk(n)

func carried() -> Array:
	return bragas.carried() if bragas != null else []

# ================= known about =================
## its mark on the maps while it is there: the peseta's coin with an awning on it (minimap.gd _shop_icon "mercao")
func marks() -> Array:
	return [{"p": bounds()[0], "kind": "mercao"}] if on() else []

## the races and the like that keep off it while it is there (xandro.gd's route to the fairground: "Sí, adelante")
func routes_off() -> Array:
	return ["ferial"] if on() else []

## What the neighbours say of it (game.gd's generic talk, eventos.gd gossip): those doing the market, most times you
## talk to them; anybody in town that Tuesday, or from the Monday's evening, now and then.
const TALK_EVE := 18.0
const TALK_CHANCE := 0.25
const TALK_THERE := 0.7

func gossip(n) -> Array:
	if off or n == null or String(n.voice) == "kid":
		return []
	if open() and n.has_meta("mercao_gente"):
		return Loc.t("mercao_gente") if randf() < TALK_THERE else []
	var t := since(int(G.weekday), float(G.clock))
	if t >= 168.0 - (24.0 - TALK_EVE):
		return Loc.t("mercao_manana") if randf() < TALK_CHANCE else []
	if phase() in ["llegan", "montan", "colocan", "abierto"]:
		return Loc.t("mercao_hoy") if randf() < TALK_CHANCE else []
	return []

# ================= the neighbours with a place of their own =================
## What eventos.gd's guests find here (the user, 6 Dec 2026). Dolores and Feliciano say nothing at the market but
## what they have to say of it ("que no hable de su conversación de la calle, solo frases del Mercado, también
## Feliciano": Loc "<id>_mercao", in turn). Vasile has a pitch of his own past the last stall of the west street, a
## cardboard box at his feet, and resells there the Don Sifón he is given, dearer than the shops ("que él lo venda
## más caro (por supuesto que este don sifón es el que le has regalado y está revendiendo más caro para sacar
## dinero)"), VASILE_EXTRA euros over the shop's price; and he always has some to sell ("que Vasile siempre tenga
## don sifón que vender, ya que le pide a todo el pueblo", 7 Dec 2026). With a pack on you his own asking for it
## comes first (vasile.gd talk), and his sale the time after.
const GUEST_TALK := ["dolores", "feliciano"]
const VASILE_EXTRA := 2          # euros over the shops' price (his lines say "dos euros más")
const Parts = preload("res://scripts/parts.gd")

var vasile_spot := Vector2.ZERO
var _vasile_h := 0.0
var _vasile_asked := false       # his asking for the pack on you came last time: now the sale
var _guest_i := {}
var _box: Node3D = null

func guest_spot(id: String):
	return vasile_spot if id == "vasile" and vasile_spot != Vector2.ZERO else null

func guest_came(id: String, n) -> void:
	if id == "vasile":
		_after_arrivals()
		n.h = _vasile_h
		n.sync()
		_vasile_box(true)

func guest_went(id: String, _n) -> void:
	if id == "vasile":
		_vasile_box(false)

func vasile_price() -> int:
	return VasileS.PRICE + VASILE_EXTRA

func guest_talk(id: String, n, chat_only := false) -> bool:
	if id == "vasile":
		return not chat_only and _vasile_talk(n)
	if not (id in GUEST_TALK):                  # (while they are here, packing up or not: nothing of their own street)
		return false
	var lines: Array = []
	for l in _next(id + "_mercao"):
		lines.append(String(l).replace("{dias}", String(G.feliciano.days_left())) if id == "feliciano" and G.feliciano != null else String(l))
	G.say(n.shown_name(), lines, n.voice)
	return true

## the next of a key's dialogues, in turn
func _next(key: String) -> Array:
	var pool: Array = Loc.t(key)
	var i: int = int(_guest_i.get(key, 0))
	_guest_i[key] = i + 1
	return pool[i % pool.size()]

func _vasile_talk(n) -> bool:
	if G.vasile == null or not G.stats.has("vasile_hola") or not open():
		return false                             # (who he is comes first: vasile.gd)
	if G.vasile.packs() > 0 and not _vasile_asked:
		_vasile_asked = true
		return false                             # (a pack on you: he asks for it, as ever; his sale the next time)
	_vasile_asked = false
	G.say(n.shown_name(), _next("vasile_mercao_habla"), n.voice, func(): _vasile_offer(n))
	return true

func _vasile_offer(n) -> void:
	var cost := vasile_price()
	var prev: String = G.phase
	G.ask(n, n.shown_name(), Loc.t("vasile_mercao_q") % cost, [
		[Loc.t("mercao_comprar") % cost, func():
			G.phase = prev
			vasile_buy(n)],
		[Loc.t("mercao_no"), func():
			G.phase = prev
			G.say(n.shown_name(), [Loc.t("vasile_mercao_adios").pick_random()], n.voice)]])

func vasile_buy(n) -> bool:
	var cost := vasile_price()
	if G.money < cost:
		Sfx.beep(196.0, 0.18, 1, -14.0)
		G.say(n.shown_name(), [Loc.t("vasile_mercao_pobre").pick_random()], n.voice)
		return false
	G.money -= cost
	G._refresh_counts()
	G.stats["vasile_revendidos"] = int(G.stats.get("vasile_revendidos", 0)) + 1
	G.stats["mercao"] = int(G.stats.get("mercao", 0)) + 1
	G.inventario.add_item(VasileS.ITEM, 1)
	G.hud.toast(Loc.t("t_vino_buy"), 2.8)
	Sfx.jingle([523, 659, 784], 0.08)
	G.say(n.shown_name(), _next("vasile_mercao_vendido"), n.voice)
	return true

## his cardboard box on the ground beside him, three bricks of Don Sifón standing on it (he never runs out)
func _vasile_box(there: bool) -> void:
	if _box != null and is_instance_valid(_box):
		_box.queue_free()
	_box = null
	if not there or vasile_spot == Vector2.ZERO or G.world == null:
		return
	var right := Vector2(cos(_vasile_h), -sin(_vasile_h))
	var at: Vector2 = vasile_spot + right * 0.75
	_box = Node3D.new()
	G.world.add_child(_box)
	_box.position = MapData.at(at, MapData.foot(at) - MapData.height(at))
	_box.rotation.y = _vasile_h + 0.2
	_box.add_child(Parts.part("box", 0xb08a5a, Vector3(0.0, 0.16, 0.0), Vector3(0.5, 0.32, 0.38)))
	_box.add_child(Parts.part("box", 0x8f6e44, Vector3(0.0, 0.325, 0.0), Vector3(0.52, 0.012, 0.05)))
	for i in range(3):
		_box.add_child(Parts.part("box", 0x7a1f3d, Vector3(-0.14 + 0.14 * i, 0.43, 0.02 * (i % 2)), Vector3(0.09, 0.2, 0.065)))
		_box.add_child(Parts.part("box", 0xe8dcc0, Vector3(-0.14 + 0.14 * i, 0.44, 0.02 * (i % 2) + 0.034), Vector3(0.06, 0.07, 0.004)))
