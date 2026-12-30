extends Node
## Autoload. Loads data/map.json (baked from OpenStreetMap by tools/bake_map.py) and answers
## spatial questions: nearest road, street clearance, GPS route. (Collisions are Godot physics, see world.gd.) Ground positions are Vector2(x, z) in metres.

const CELL := 40.0

## Which town is loaded (the user, 11 Dec 2026: Camuñas, made in Coconia, as "otro sitio al que viajar" from Madridejos).
## One town at a time: "" is Madridejos, the game's own, whose files are in data/ as ever; any other is a town to travel
## to, baked into a folder of its own, data/<town>/ (map.json, campo.json, sierras.json, aceras_suelos.json), and read
## in its place. data_file() is what everybody asks for those four; cache_tag() goes into the name of what is kept in
## user:// from them (envio.gd user_path), so that one town's caches never take the other's place. For now the town is
## chosen when the game opens: `--pueblo=camunas`.
var town := ""

func data_file(file: String) -> String:
	return "res://data/" + (town + "/" if town != "" else "") + file

func cache_tag() -> String:
	return town + "_" if town != "" else ""

## the saves of a game opened on a town to travel to (--pueblo=) are apart, whichever town it is in now (viaje.gd)
func save_tag() -> String:
	var t := _town_asked()
	return t + "_" if t != "" else ""

func _town_asked() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pueblo="):
			var t: String = a.substr(9).strip_edges().to_lower()
			if t != "" and t != "madridejos" and t.is_valid_identifier() and FileAccess.file_exists("res://data/%s/map.json" % t):
				return t
	return ""

class Seg:
	var a: Vector2
	var b: Vector2
	var hw: float
	var road: Dictionary
	var na: int
	var nb: int

var nodes: Array = []          # Vector2 per road node
var roads: Array = []          # {w, k, h, n, p: PackedInt32Array}
var clr: Array = []            # free half-width of the street at each node (distance to the nearest building)
var walls: Array = []          # per facade style: flat [x1, z1, x2, z2, height, floors, tint, ...]
var roofs_gable: Array = []    # [cx, cz, long, short, rot, h, colour]
var roofs_flat: Array = []     # [h, colour, x, z, x, z, ...]
var outlines: Array = []       # PackedVector2Array per city block (collision + map drawing)
var towers: Array = []
var coop: Dictionary = {}        # the cooperative's frame: {o: [x, z] on the avenue, u: [x, z] north along it, len, depth}
var townhall: Dictionary = {}    # the town hall's frame: {m: [x, z], u: [x, z] along the facade, len, depth}
var wall_y: Array = []           # per facade style: the level each of those walls' buildings stands at
var looks: Array = []            # the houses drawn after the real ones: the look (fachadas.gd) of facade style 7, 8, 9...
var houses: Array = []           # the houses built by hand (casas.gd): {id, o: left end of the front, u: along it, len, h, base}
# the relief: a grid of heights, rg metres apart, starting at (rx0, rz0); inside a square the ground is two flat
# triangles split along the diagonal from its (x0, z0) corner to its (x1, z1) corner
var rh := PackedFloat32Array()
var rg := 12.0
var rx0 := 0.0
var rz0 := 0.0
var rnx := 0
var rnz := 0
var salud: Dictionary = {}       # the health centre's frame: {o: south-west corner, u: east along the Callejón Pando}
var reloj: Dictionary = {}       # another town's clock tower, where its bake has measured it: {x, z, side, u}; none: {}
var plaza_ryc := PackedVector2Array()        # ...and the paved ground of the square it stands in, as its bake has it; none: empty
var church: Dictionary = {}      # the parish church's frame: {o: south-west corner, u: east along the south wall, len, wid, tower}
var petril: Dictionary = {}      # the Petril's frame (petril.gd): {o: south-west corner of its church, u: east along the church's front}
var molino: Dictionary = {}      # the windmill's (molino.gd): {o: the middle of the mill, u: east along the north wall of its corral}; empty on a map baked without it
var toros: Dictionary = {}       # the old bullring's (toros.gd): {o: the middle of its ring}; empty on a map baked without it
var calasanz: Dictionary = {}    # the nursery school of the Calle del Palo's (calasanz.gd): {o: the north-west corner of its front, u: along the front}; empty on a map baked without it
var caridad: Dictionary = {}     # the hermitage of the Caridad's island (caridad.gd): {o: the hermitage's south-west corner, u: along its south side}; empty on a map baked without it
var mercamona: Dictionary = {}   # the supermarket's (mercamona.gd): {o: the shop's north-west corner, u: along its west side, low: its car park's level}; empty on a map baked without it
var correos: Dictionary = {}     # the post office of the Calle de Zaragoza's (correos.gd): {o: its front's middle}; empty on a map baked without it
var polideportivo: Dictionary = {}   # the Polideportivo Municipal (polideportivo.gd): {o: its north-west corner, u: along its north wall, to the east}; empty on a map baked without it
var veterinario: Dictionary = {} # the veterinary clinic (veterinario.gd): {o: its front's south end, u: along its front, to the north}; empty on a map baked without it
var sorpasso: Dictionary = {}    # the pizzeria of the Paseo del Cristo (sorpasso.gd): {o: its front's east end, u: along its front, to the west}; empty on a map baked before it
var estacion: Dictionary = {}    # the bus station (estacion.gd): {o: the north edge of its roof where the west end begins, u: along the building, to the east}; empty on a map baked without it
var cristobal: Dictionary = {}   # the little hermitage of San Cristóbal (cristobal.gd): {o: its south-west corner, u: the street's way}; empty on a map baked without it
var almazara: Dictionary = {}    # the oil mill of the road to Villacañas (almazara.gd): {o: its corner on the road, u: along its front}; empty on a map baked without it
var cuevas: Dictionary = {}      # the dance hall of the old Madrid-Cádiz road (cuevas.gd): {o: Catastro's north-west corner of the hall, u: along its front}; empty on a map baked without it
var rize: Dictionary = {}        # the Cafetería Rize and its alley, off the Avenida de Juan Carlos I (rize.gd): {o: the corner of the café and the end wall}; empty on a map baked without it
var travesia: Dictionary = {}    # the Travesía del Clavel, a raised walk for people on foot (travesia.gd): {o: the south end of its east row's front, u: north along it}; empty on a map baked without it
var cristoprado: Dictionary = {}   # the hermitage of the Cristo del Prado (cristoprado.gd): {o: the nave's south-west corner, u: its south side's way}; empty on a map baked without it
var residencia: Dictionary = {}   # the old people's home beside it (residencia.gd): {o: its frame's origin}; empty on a map baked without it
var sebastian: Dictionary = {}   # the hermitage of San Sebastián and its park (sebastian.gd): {o: its front's south-west corner, u: the front's way}; empty on a map baked without it
var cultura: Dictionary = {}     # the block of the Casa Grande, the library and the music school (cultura.gd): {o: its north-west corner}; empty on a map baked without it
var merkocarry: Dictionary = {}  # the supermarket of the Calle de Santa Ana's (merkocarry.gd): {o: the middle of its front}; empty on a map baked without it
var masahorro: Dictionary = {}   # the supermarket of the Calle de las Viñas's (masahorro.gd): {o: the corner of its front on the Noria, u: along the front}; empty on a map baked without it
var noche: Dictionary = {}       # the Noche of the Calle del Teniente Infante's (noche.gd): {o: the east end of its front, u: along the front}; empty on a map baked without it
var cuartel: Dictionary = {}     # the barracks' (cuartel.gd): {o: the north end of its main front, u: along that front}; empty on a map baked without it
var colegio: Dictionary = {}     # the old school's (colegio.gd): {o: the south-west corner of its west tower, u: along its front}; empty on a map baked without it
var santaana: Dictionary = {}    # the convent of Santa Ana's (santaana.gd): {o: the south end of its front, u: along the front}; empty on a map baked without it
var puente: Dictionary = {}      # the old bridge of the Arroyuelo Medio's (puente.gd): {o: its middle, u: down the bed, top: its deck, pav: [[z, level], ...] the pavements}; empty on a map baked without it
var aceras: Array = []          # high pavements on walls of rubble (aceras_altas.gd): [{street, side, h, w, pts: [[x, z, nx, nz, top, node a, node b, f], ...]}]; empty on a map baked without them
var decks: Array = []            # things people walk over: {o, ax: along it, half, wide (half-width), top: its height, ramp} (the old bridge)
var _blocked := {}               # stretches of street no car can use (Seg -> true)
const GARAGE_APRON := 1.3        # paved distance in front of the shutter, also reserved before garages spawn
var garages: Array = []          # the garages you drive into: {id, m: doorway [x, z], n: out into the street, w, d, left, right}
var areas: Array = []
var trees: Array = []
var pois: Array = []
var xmin: float
var xmax: float
var zmin: float
var zmax: float

var segs: Array = []
var _seg_grid := {}
var _node_grid := {}
var _wall_grid := {}
var _seg_of := {}               # Vector2i(lower node, higher node) -> Seg
var _adj: Array = []
var main_comp := PackedByteArray()

var road_hit: Seg = null        # set by road_edge_dist()

var route_active := false
var route_target := Vector2.ZERO
var route_pts := PackedVector2Array()
var _dist := PackedFloat64Array()
var _next := PackedInt32Array()

## During Android startup the main scene still has to load its scripts. Prepare
## plain arrays on a separate thread. All live objects, carving, rendering and
## physics stay on the main thread. A change of town always builds a new grid.
var _relief_worker: Thread
var _initial_grid: Array = []

func _init(opening := true) -> void:
	if not opening:
		return
	var args := OS.get_cmdline_user_args()
	if (OS.get_name() == "Android" or args.has("--relieve-anticipado")) and not args.has("--relieve-serie") and _town_asked() == "":
		_relief_worker = Thread.new()
		if _relief_worker.start(_read_initial_grid) != OK:
			_relief_worker = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _relief_worker != null:
		_relief_worker.wait_to_finish()
		_relief_worker = null

static func _read_initial_grid() -> Array:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/map.json"))
	if not data is Dictionary or not data.has("relief"):
		return []
	var rel: Dictionary = data["relief"]
	var nx := int(rel.get("nx", 0))
	var nz := int(rel.get("nz", 0))
	if nx < 2 or nz < 2 or nx * nz != rel.get("h", []).size():
		return []
	var heights := _heights(rel)
	return [data, heights, _terrain_arrays(nx, nz, float(rel["g"]), float(rel["x0"]), float(rel["z0"]), heights)]

static func _heights(rel: Dictionary) -> PackedFloat32Array:
	var hh: Array = rel["h"]
	var values := PackedFloat32Array()
	values.resize(hh.size())
	for i in hh.size():
		values[i] = float(hh[i]) * 0.01
	return values

func take_terrain() -> Array:
	if _initial_grid.is_empty():
		return _terrain_arrays(rnx, rnz, rg, rx0, rz0, rh)
	var result := _initial_grid
	_initial_grid = []
	return result

static func _terrain_arrays(nx: int, nz: int, g: float, x0: float, z0: float, rh: PackedFloat32Array) -> Array:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	verts.resize(nx * nz)
	norms.resize(nx * nz)
	for j in range(nz):
		for i in range(nx):
			var o := j * nx + i
			verts[o] = Vector3(x0 + i * g, rh[o], z0 + j * g)
			norms[o] = Vector3(rh[o - 1 if i > 0 else o] - rh[o + 1 if i < nx - 1 else o], 2.0 * g, rh[o - nx if j > 0 else o] - rh[o + nx if j < nz - 1 else o]).normalized()
	var idx := PackedInt32Array()
	var faces := PackedVector3Array()
	idx.resize((nx - 1) * (nz - 1) * 6)
	faces.resize((nx - 1) * (nz - 1) * 6)
	var q := 0
	for j in range(nz - 1):
		for i in range(nx - 1):
			var a := j * nx + i
			var c := a + nx + 1
			idx[q] = a; idx[q + 1] = a + 1; idx[q + 2] = c; idx[q + 3] = a; idx[q + 4] = c; idx[q + 5] = a + nx
			faces[q] = verts[a]; faces[q + 1] = verts[a + 1]; faces[q + 2] = verts[c]; faces[q + 3] = verts[a]; faces[q + 4] = verts[c]; faces[q + 5] = verts[a + nx]
			q += 6
	return [verts, norms, idx, faces]

func _ready() -> void:
	town = _town_asked()
	_read()

## Travelling (the user, 11 Dec 2026: Camuñas is "un pueblo al que viajar dentro de Matritellus"; viaje.gd): the other
## town read in the place of this one, inside the game as it runs. Everything this node holds goes back to what it is
## when the game opens -- the map, what was measured on it, what the town built handed over (slabs, floors, built
## squares, the route) -- and the town's files are read as _ready reads them. The game's scene is built again after
## (viaje.gd cambia). `viaje` is what the trip carries across: it alone is kept.
var viaje := {}
const KEPT := ["viaje"]

func load_town(t: String) -> void:
	var fresh = (get_script() as Script).new(false)
	for p in (get_script() as Script).get_script_property_list():
		var n: String = p["name"]
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not KEPT.has(n):
			set(n, fresh.get(n))
	fresh.free()
	town = t if t != "madridejos" and FileAccess.file_exists("res://data/%s/map.json" % t) else ""
	_read()

func _read() -> void:
	var prepared: Array = []
	if _relief_worker != null:
		prepared = _relief_worker.wait_to_finish()
		_relief_worker = null
		if town != "":
			prepared.clear()
		if not prepared.is_empty():
			_initial_grid = prepared[2]
			if OS.get_cmdline_user_args().has("--timing"):
				print("ground: initial grid ready ", prepared[1].size())
	var data = prepared[0] if not prepared.is_empty() else JSON.parse_string(FileAccess.get_file_as_string(data_file("map.json")))
	var nn: Array = data["nodes"]
	for i in range(0, nn.size(), 2):
		nodes.append(Vector2(nn[i], nn[i + 1]))
	for r in data["roads"]:
		var p := PackedInt32Array()
		for v in r["p"]:
			p.append(int(v))
		roads.append({"w": float(r["w"]), "k": int(r["k"]), "h": String(r["h"]), "n": fictional(String(r["n"])), "p": p, "paved": int(r.get("paved", 0)), "ow": int(r.get("ow", 0))})   # (paved 1: a pedestrian street in setts and brick; 2: a lane in grey pavers, closed to traffic -- empedrado.gd)
	clr = data["clr"]
	walls = data["walls"]
	roofs_gable = data["roofs_gable"]
	roofs_flat = data["roofs_flat"]
	towers = data["towers"]
	townhall = data.get("townhall", {})
	coop = data.get("coop", {})
	garages = data.get("garages", [])
	var ch = data.get("church", {})          # (a town with none may bring 0 here)
	church = ch if ch is Dictionary else {}
	reloj = data.get("reloj", {}) if data.get("reloj", {}) is Dictionary else {}
	var pz = data.get("plaza_ryc", {})
	if pz is Dictionary and pz.get("ring") is Array:
		for i in range(0, (pz["ring"] as Array).size() - 1, 2):
			plaza_ryc.append(Vector2(float(pz["ring"][i]), float(pz["ring"][i + 1])))
	salud = data.get("salud", {})
	petril = data.get("petril", {})
	molino = data.get("molino", {})
	toros = data.get("toros", {})
	puente = data.get("puente", {})
	aceras = data.get("aceras", [])
	calasanz = data.get("calasanz", {})
	caridad = data.get("caridad", {})
	santaana = data.get("santaana", {})
	colegio = data.get("colegio", {})
	cuartel = data.get("cuartel", {})
	mercamona = data.get("mercamona", {})
	masahorro = data.get("masahorro", {})
	merkocarry = data.get("merkocarry", {})
	correos = data.get("correos", {})
	cultura = data.get("cultura", {})
	sebastian = data.get("sebastian", {})
	cristobal = data.get("cristobal", {})
	polideportivo = data.get("polideportivo", {})
	estacion = data.get("estacion", {})
	veterinario = data.get("veterinario", {})
	sorpasso = data.get("sorpasso", {})
	almazara = data.get("almazara", {})
	rize = data.get("rize", {})
	cuevas = data.get("cuevas", {})
	travesia = data.get("travesia", {})
	cristoprado = data.get("cristoprado", {})
	residencia = data.get("residencia", {})
	noche = data.get("noche", {})
	wall_y = data.get("wall_y", [])
	looks = data.get("looks", [])
	houses = data.get("houses", [])
	# The house cache tracks the survey and builder in lotes.gd and caches_envio.py.
	if town == "":
		preload("res://scripts/medianeras.gd").apply(houses)
		# Heights at the eaves (54) and front gable (74).
		for house: Dictionary in houses:
			if house.id in ["clavel_54","clavel_74"]:
				house.clavel = true
				house.h = 6.89 if house.id == "clavel_54" else 7.0005
	var rel: Dictionary = data.get("relief", {})
	if not rel.is_empty():
		rg = float(rel["g"]); rx0 = float(rel["x0"]); rz0 = float(rel["z0"])
		rnx = int(rel["nx"]); rnz = int(rel["nz"])
		rh = prepared[1] if not prepared.is_empty() else _heights(rel)
	for o in data["outlines"]:
		var ring := PackedVector2Array()
		for i in range(0, o.size(), 2):
			ring.append(Vector2(o[i], o[i + 1]))
		outlines.append(ring)
	if town == "":
		preload("res://scripts/medianeras.gd").align_corners(houses,outlines)
		preload("res://scripts/zaragoza_alameda.gd").open_yard(self)
		preload("res://scripts/arroyuelo_alto.gd").avenida(self)
	areas = data["areas"]
	trees = data["trees"]
	pois = data["pois"]
	var b: Array = data["bounds"]
	xmin = b[0]; xmax = b[1]; zmin = b[2]; zmax = b[3]
	_build_segments()
	_build_graph()
	_measure_town()

## What the game knows of a town without being told its name (from Coconia, 6 Dec 2026): where its streets with houses
## are. A node "of the town" is one of a street a car can use with a building within TOWN_ROOM of it; the roads across
## the fields are not. town_centre is the middle of those nodes, town_radius the distance nine in ten of them lie
## within, town_reach how far the farthest is, town_segs the stretches between two of them and town_len what they add
## up to, in metres. Madridejos keeps the numbers it was tuned with; a town to travel to is measured by these.
const TOWN_ROOM := 14.0
var town_centre := Vector2.ZERO
var town_radius := 0.0
var town_reach := 0.0
var town_segs: Array = []
var town_len := 0.0

func in_town(node: int) -> bool:
	return main_comp[node] == 1 and float(clr[node]) < TOWN_ROOM

func _measure_town() -> void:
	town_segs.clear()
	town_len = 0.0
	var seen := {}
	var sum := Vector2.ZERO
	for s: Seg in segs:
		if not drivable(s) or not in_town(s.na) or not in_town(s.nb):
			continue
		town_segs.append(s)
		town_len += s.a.distance_to(s.b)
		for n: int in [s.na, s.nb]:
			if not seen.has(n):
				seen[n] = true
				sum += nodes[n]
	if seen.is_empty():
		return
	town_centre = sum / float(seen.size())
	var far: Array = []
	for n: int in seen:
		far.append(nodes[n].distance_to(town_centre))
	far.sort()
	town_radius = far[mini(far.size() - 1, int(far.size() * 0.9))]
	town_reach = far[far.size() - 1]

## how high the ground is at a spot
## Where one stands on the pavements carried out to the street (data/aceras_esquinas_pisar.json; aceras_esquinas.gd lays
## them), empty where there are none: another town, `--sin_esquinas` (the pictures before) and `--perfiles` (the floors they are made from).
var _corners = null          # the bits, 128 bytes to a square
var _corner_cells := {}      # square of 8 m -> where its 32 x 32 bits begin in them
var _kerbs_twice := {}       # square of 1 m -> the middles of the houses' half metres of kerb that would run beside the street's
func corners() -> PackedByteArray:
	if _corners == null:
		_corners = PackedByteArray()
		var args := OS.get_cmdline_user_args()
		if FileAccess.file_exists("res://data/aceras_esquinas_pisar.json") and not args.has("--sin_esquinas") and not args.has("--perfiles"):
			var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_esquinas_pisar.json"))
			_corners = Marshalls.base64_to_raw(data["puntos"])
			var keys := Marshalls.base64_to_raw(data["casillas"]).to_int32_array()
			for i in range(0, keys.size(), 2):
				_corner_cells[Vector2i(keys[i], keys[i + 1])] = i * 64
			var twice: Array = data.get("dobles", [])
			for i in range(0, twice.size(), 2):
				var p := Vector2(twice[i], twice[i + 1])
				var at := Vector2i(floori(p.x), floori(p.y))
				if not _kerbs_twice.has(at):
					_kerbs_twice[at] = PackedVector2Array()
				_kerbs_twice[at].append(p)
	return _corners if town == "" else PackedByteArray()

## ...and whether a spot is on one of them, to 25 cm: there nobody's feet sink to the map's flat pavement (sunk), and a
## house's kerb would run across the middle of the pavement (casas.gd)
func on_corner(p: Vector2) -> bool:
	if corners().is_empty():
		return false
	var at: int = _corner_cells.get(Vector2i(floori(p.x / 8.0), floori(p.y / 8.0)), -1)
	if at < 0:
		return false
	var bit := (floori(p.y * 4.0) & 31) * 32 + (floori(p.x * 4.0) & 31)
	return (_corners[at + (bit >> 3)] >> (bit & 7)) & 1 == 1

## ...and whether a house's kerb there, in the middle of its half metre, would run beside the one at the road's edge (tools/aceras_esquinas.py: twice)
func kerb_twice(p: Vector2) -> bool:
	if corners().is_empty():
		return false
	for x in [floori(p.x - 0.12), floori(p.x + 0.12)]:
		for z in [floori(p.y - 0.12), floori(p.y + 0.12)]:
			for q: Vector2 in _kerbs_twice.get(Vector2i(x, z), PackedVector2Array()):
				if q.distance_squared_to(p) < 0.0144:
					return true
	return false

func height(p: Vector2) -> float:
	if rnx == 0:
		return 0.0
	var fx := clampf((p.x - rx0) / rg, 0.0, rnx - 1.001)
	var fz := clampf((p.y - rz0) / rg, 0.0, rnz - 1.001)
	var i := int(fx)
	var j := int(fz)
	fx -= i
	fz -= j
	var o := j * rnx + i
	var a := rh[o]
	var c := rh[o + rnx + 1]
	if fx >= fz:
		var b := rh[o + 1]
		return a + fx * (b - a) + fz * (c - b)
	var d := rh[o + rnx]
	return a + fz * (d - a) + fx * (c - d)

## that spot in the world, `lift` metres above the ground
func at(p: Vector2, lift := 0.0) -> Vector3:
	return Vector3(p.x, height(p) + lift, p.y)

## which way is up there (the ground's normal)
func normal(p: Vector2) -> Vector3:
	if rnx == 0:
		return Vector3.UP
	var fx := clampf((p.x - rx0) / rg, 0.0, rnx - 1.001)
	var fz := clampf((p.y - rz0) / rg, 0.0, rnz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var o := j * rnx + i
	var a := rh[o]
	var c := rh[o + rnx + 1]
	if fx - i >= fz - j:
		var b := rh[o + 1]
		return Vector3(a - b, rg, b - c).normalized()
	var d := rh[o + rnx]
	return Vector3(d - c, rg, a - d).normalized()

func _cell(v: float) -> int:
	return floori(v / CELL)

func _grid_add(grid: Dictionary, lo: Vector2, hi: Vector2, item) -> void:
	for cx in range(_cell(lo.x), _cell(hi.x) + 1):
		for cz in range(_cell(lo.y), _cell(hi.y) + 1):
			var k := Vector2i(cx, cz)
			if not grid.has(k):
				grid[k] = []
			grid[k].append(item)

## Where OpenStreetMap has the way a street runs wrong, and Street View says otherwise: [street, from node, to node], the
## stretch of that street between them one way, driving from the first to the second. The last block of the Calle de
## Santa Ana, from the Calle del Romero to the crossroads of the traffic lights, runs only towards the crossroads (two
## lanes coming in, no entry at its mouth: Pretil in Street View, 2024; the user, 22 Nov 2026: "Solo el último tramo").
# Only the final block from Miguel Hernández to the old highway is exit-only.
const ONE_WAY_FIX := [["Calle de Santa Ana", 969, 974], ["Calle de Vista Alegre", 300, 296]]
var _ow_fix := {}                  # Vector2i(a, b) -> +1 that way allowed, -1 against

func _fix_one_way() -> void:
	_ow_fix.clear()
	for f in ONE_WAY_FIX:
		for r in roads:
			if String(r.get("n", "")) != String(f[0]):
				continue
			var p: PackedInt32Array = r["p"]
			var i0: int = p.find(int(f[1]))
			var i1: int = p.find(int(f[2]))
			if i0 < 0 or i1 < 0:
				continue
			var step: int = 1 if i1 > i0 else -1
			var i := i0
			while i != i1:
				_ow_fix[Vector2i(p[i], p[i + step])] = 1
				_ow_fix[Vector2i(p[i + step], p[i])] = -1
				i += step

func _build_segments() -> void:
	_fix_one_way()
	var pad := Vector2(12, 12)
	for r in roads:
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var s := Seg.new()
			s.a = nodes[p[i]]; s.b = nodes[p[i + 1]]; s.hw = r["w"] / 2.0; s.road = r; s.na = p[i]; s.nb = p[i + 1]
			segs.append(s)
			_seg_of[Vector2i(mini(s.na, s.nb), maxi(s.na, s.nb))] = s
			_grid_add(_seg_grid, s.a.min(s.b) - pad, s.a.max(s.b) + pad, s)

func _build_graph() -> void:
	var n := nodes.size()
	_adj.resize(n)
	for i in range(n):
		_adj[i] = []
	for r in roads:
		if r["k"] == 2:
			continue
		var h: String = r["h"]
		var mult := 2.2 if r["k"] == 1 else (4.0 if h.begins_with("motorway") else (1.5 if h == "service" else 1.0))
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var c: float = nodes[p[i]].distance_to(nodes[p[i + 1]]) * mult
			_adj[p[i]].append(p[i + 1]); _adj[p[i]].append(c)
			_adj[p[i + 1]].append(p[i]); _adj[p[i + 1]].append(c)
	# biggest connected piece, so missions never point at an orphan service road
	var comp := PackedInt32Array(); comp.resize(n); comp.fill(-1)
	var best_id := -1
	var best_size := 0
	for i in range(n):
		if comp[i] >= 0 or _adj[i].is_empty():
			continue
		var stack := [i]
		comp[i] = i
		var size := 0
		while not stack.is_empty():
			var u: int = stack.pop_back()
			size += 1
			var a: Array = _adj[u]
			for k in range(0, a.size(), 2):
				var v: int = a[k]
				if comp[v] < 0:
					comp[v] = i
					stack.append(v)
		if size > best_size:
			best_size = size; best_id = i
	main_comp.resize(n)
	for i in range(n):
		main_comp[i] = 1 if comp[i] == best_id else 0
		if main_comp[i] == 1:
			var k := Vector2i(_cell(nodes[i].x), _cell(nodes[i].y))
			if not _node_grid.has(k):
				_node_grid[k] = PackedInt32Array()
			_node_grid[k].append(i)
	_dist.resize(n); _next.resize(n)

# ---------------- roads ----------------
func seg_point(s: Seg, p: Vector2) -> Vector2:
	var d := s.b - s.a
	var l := d.length_squared()
	var t := clampf((p - s.a).dot(d) / l, 0.0, 1.0) if l > 0.0 else 0.0
	return s.a + d * t

## distance past the edge of the nearest road (<= 0 means on it); the road is left in road_hit
func road_edge_dist(p: Vector2) -> float:
	var best := 99.0
	road_hit = null
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			var d := seg_point(s, p).distance_to(p) - s.hw
			if d < best:
				best = d; road_hit = s
	return best

func drivable(s: Seg) -> bool:
	var h: String = s.road["h"]
	return s.road["k"] == 0 and not h.begins_with("motorway") and main_comp[s.na] == 1 and not _blocked.has(s)

## closes a stretch of street to cars: the traffic will not take it, and routes go round (it costs half a kilometre)
func block(s: Seg) -> void:
	_blocked[s] = true
	for pair in [[s.na, s.nb], [s.nb, s.na]]:
		var a: Array = _adj[pair[0]]
		for k in range(0, a.size(), 2):
			if a[k] == pair[1]:
				a[k + 1] = float(a[k + 1]) + 500.0

## the same, but for a while: a street shut and opened again (the footbridge across the Arroyuelo Medio when it rains)
var _shut := {}
func shut(s: Seg, on: bool) -> void:
	if on == _shut.has(s):
		return
	if on:
		_shut[s] = true
	else:
		_shut.erase(s)
	for pair in [[s.na, s.nb], [s.nb, s.na]]:
		var a: Array = _adj[pair[0]]
		for k in range(0, a.size(), 2):
			if a[k] == pair[1]:
				a[k + 1] = float(a[k + 1]) + (500.0 if on else -500.0)

## how high somebody on foot stands at a spot: the ground, or the deck of a bridge if they are on one (its steps
## carry them up from the ground at either end)
## A deck is {o, ax, half, wide, top, ramp}: a strip `half` long each way along ax and `wide` to each side, that rises
## from the ground to `top` over `ramp` at both ends. With "low" it is a flight of steps instead: from that level at
## its -ax end up to `top` over `ramp`, and level from there on. With "poly" (and o, r2: a circle round it) it is a
## level floor of that outline (the raised pavement and the square above the Arroyuelo, plaza.gd) -- or, with "grad"
## (how much it rises to the metre, as a vector on the map), one that slopes: `top` is its height at o (puente.gd).
##
## The decks are found through a grid (the user's 2K at 30-odd fps, 16 Nov 2026): every step of every neighbour asks
## this, and going through all of them -- nearly three hundred, with the places built by hand -- took 89 microseconds
## a call. Each cell keeps the decks that reach into it, in their order in `decks` (the first that holds the spot is
## the one: a flight of steps is put before the floors it joins). The grid is made again whenever `decks` is another
## list or changes length (the places add theirs when they are built; the footbridge by the plaza while it is across).
const DECK_CELL := 16.0
var _deck_cells := {}
var _deck_list = null
var _deck_n := -1
var _ramps: Array = []           # those with a "ramp", in the same order (ramps)

func _index_decks() -> void:
	_deck_cells.clear()
	_ramps = decks.filter(func(d): return d.has("ramp"))
	_deck_list = decks
	_deck_n = decks.size()
	for i in range(decks.size()):
		var d: Dictionary = decks[i]
		var lo := Vector2(1e9, 1e9)
		var hi := Vector2(-1e9, -1e9)
		if d.has("poly"):
			for q in (d["poly"] as PackedVector2Array):
				lo = lo.min(q)
				hi = hi.max(q)
		else:
			var o: Vector2 = d["o"]
			var ax: Vector2 = d["ax"]
			var side := Vector2(-ax.y, ax.x) * float(d["wide"])
			var end: Vector2 = ax * float(d.get("reach", d["half"]))      # ("reach": one that comes and goes, pasarela.gd)
			for q in [o + end + side, o + end - side, o - end + side, o - end - side]:
				lo = lo.min(q)
				hi = hi.max(q)
		for cx in range(floori(lo.x / DECK_CELL), floori(hi.x / DECK_CELL) + 1):
			for cy in range(floori(lo.y / DECK_CELL), floori(hi.y / DECK_CELL) + 1):
				var key := Vector2i(cx, cy)
				if not _deck_cells.has(key):
					_deck_cells[key] = PackedInt32Array()
				var arr: PackedInt32Array = _deck_cells[key]
				arr.append(i)
				_deck_cells[key] = arr

## the decks a fast car can take off from (car.gd _ramp_launch): it went through all of them, 1,260 and more, each step
func ramps() -> Array:
	if not is_same(decks, _deck_list) or decks.size() != _deck_n:
		_index_decks()
	return _ramps

## whether a deck holds the spot (the same search as foot())
func on_deck(p: Vector2) -> bool:
	if decks.is_empty():
		return false
	if not is_same(decks, _deck_list) or decks.size() != _deck_n:
		_index_decks()
	var cell = _deck_cells.get(Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL)))
	if cell == null:
		return false
	for i in (cell as PackedInt32Array):
		var d: Dictionary = decks[i]
		var rel: Vector2 = p - (d["o"] as Vector2)
		if d.has("poly"):
			if rel.length_squared() < float(d["r2"]) and Geometry2D.is_point_in_polygon(p, d["poly"]):
				return true
			continue
		var ax: Vector2 = d["ax"]
		if absf(rel.dot(ax)) < float(d["half"]) and absf(rel.dot(Vector2(-ax.y, ax.x))) < float(d["wide"]):
			return true
	return false

func foot(p: Vector2) -> float:
	var h := height(p)
	if decks.is_empty():
		return h + _up(p)
	if not is_same(decks, _deck_list) or decks.size() != _deck_n:
		_index_decks()
	var cell = _deck_cells.get(Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL)))
	if cell == null:
		return h + _up(p)
	for i in (cell as PackedInt32Array):
		var d: Dictionary = decks[i]
		var rel: Vector2 = p - (d["o"] as Vector2)
		if d.has("poly"):
			if rel.length_squared() < float(d["r2"]) and Geometry2D.is_point_in_polygon(p, d["poly"]):
				if d.has("pisa"):                        # (the bed of the river, height by height: variante_cauce.gd)
					return (d["pisa"] as Callable).call(d, p)
				return float(d["top"]) + (rel.dot(d["grad"]) if d.has("grad") else 0.0)
			continue
		var ax: Vector2 = d["ax"]
		var s := rel.dot(ax)
		var a := absf(s)
		if a < float(d["half"]) and absf(rel.dot(Vector2(-ax.y, ax.x))) < float(d["wide"]):
			if d.has("low"):
				return lerpf(float(d["low"]), float(d["top"]), clampf((float(d["half"]) + s) / float(d["ramp"]), 0.0, 1.0))
			return lerpf(h, float(d["top"]), clampf((float(d["half"]) - a) / float(d["ramp"]), 0.0, 1.0))
	return h + _up(p)

## How far under the ground everybody stands at the drawn floor is at a spot of the street (0 or less): the pavements.
## The world draws its flat layers one under another so that they do not flicker (world.gd _ground_list): the asphalt at
## the ground's own level, the pavements PAVEMENT_DOWN under it. Somebody stood on a pavement was that far up in the air
## (the user, 27 Nov 2026: "Parece que levita el jugador"), so the figure of a person goes down by this (chara.gd sync;
## the body, and everything else that asks foot() or height(), stays where it was).
## It is 0 wherever something is drawn over the pavement's sheet: the asphalt (fitted between the facades, as the world
## fits it), a footpath or a square, a street paved in brick and setts (empedrado.gd), the slabs and kerb a house
## lays along its own front, 3 and 5 cm over the ground (casas.gd _acera: `slabs`, below, read from the houses' merged
## meshes as they join the town), and whatever a hand-built place lays over the strip with no deck of its own
## (`floors`, below). Over the first SUNK_RAMP from the asphalt or a house's kerb it comes down little by little, so
## nobody drops a step on crossing a kerb that is not there.
## What it leaves alone, as before: dirt tracks, fields and bare ground (drawn lower still), and footpaths (3 cm).
const PAVEMENT_DOWN := 0.06       # (world.gd: asphalt at ROAD_Y + 0.18, pavements at ROAD_Y + 0.12)
const PAVEMENT_OUT := 3.2         # (world.gd: the pavements' ribbon is the street and this much more)
const SUNK_RAMP := 0.25
const SUNK_CELL := 10.0
const FLOOR_CELL := 0.5           # `floors`: squares this size where something built lies over the pavement's sheet
const Cuadros = preload("res://scripts/cuadros.gd")
var floors := Cuadros.new()       # the squares that are, a bit each (data/aceras_suelos.json, written by the self-test's --aceras-suelos)
var floors_off := false           # the houses were not merged (--casas-sueltas): where their slabs are is not known, nobody is set down
var _floors_ok := false           # data/aceras_suelos.json was read. Without it, or without a slab of the houses' known, nobody is set down
                                  # either: better 6 cm up in the air, as it was, than as much again into every floor laid over a pavement
var sunk_hold_at := -9            # the frame somebody asked that nobody be set down (game.gd: the creator and the wardrobe, on a set's floor)
const SLAB_CELL := 6.0
const SLAB_EDGE := 0.24           # (the kerb beyond a house's slabs: casas.gd _acera, 0.22)
var _slab_v := PackedVector2Array()       # the houses' slabs: three corners a triangle
var _slab_box := PackedFloat32Array()     # four a triangle: the box round it, grown by SLAB_EDGE + SUNK_RAMP
var _slab_cells := {}                     # Vector2i(cell) -> PackedInt32Array of triangles
var sunk_eye := Vector2.INF       # where the camera is: nobody's feet are looked at from far off (game.gd sets it
var sunk_eye_at := -9             #  each frame it moves the townspeople, with the frame's number: stale, it is not heeded)
var _sk_cells = null              # Vector2i(cell) -> PackedInt32Array of the stretches near it
var _sk_a := PackedVector2Array()
var _sk_d := PackedVector2Array()
var _sk_il := PackedFloat32Array()        # 1 / length squared (0: no length)
var _sk_top0 := PackedFloat32Array()      # half the width of what is drawn over the pavement there, at each end
var _sk_top1 := PackedFloat32Array()
var _sk_out := PackedFloat32Array()       # half the width of its pavements' ribbon (0: it has none)

## is this street paved level from front to front, with no kerb? In Madridejos, any the map marks `paved`. In Camuñas
## (camunas_empedrado.gd) its `paved` 1 to 3 are; one of concrete (4, 5) is not: it has its pavements and their kerbs
func level_paving(r: Dictionary) -> bool:
	var kind := int(r.get("paved", 0))
	if town != "":
		return kind >= 1 and kind <= 3
	return kind != 0

func _sunk_index() -> void:
	_sk_cells = {}
	_sk_a.clear(); _sk_d.clear(); _sk_il.clear(); _sk_top0.clear(); _sk_top1.clear(); _sk_out.clear()
	for r in roads:
		var k := int(r["k"])
		if k == 1:
			continue
		var wide: float = (float(r["w"]) + PAVEMENT_OUT) / 2.0
		var paved := level_paving(r)
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var a: Vector2 = nodes[p[i]]
			var b: Vector2 = nodes[p[i + 1]]
			var top0: float = float(r["w"]) / 2.0
			var top1 := top0
			if paved:
				top0 = wide; top1 = wide
			elif k == 0:
				top0 = minf(top0, maxf(1.8, float(clr[p[i]]) - 0.5))
				top1 = minf(top1, maxf(1.8, float(clr[p[i + 1]]) - 0.5))
			var d := b - a
			var l := d.length_squared()
			var n := _sk_a.size()
			_sk_a.append(a); _sk_d.append(d); _sk_il.append(1.0 / l if l > 0.0001 else 0.0)
			_sk_top0.append(top0); _sk_top1.append(top1)
			_sk_out.append(wide if (k == 0 and not paved) else 0.0)
			var pad := Vector2(wide + SUNK_RAMP, wide + SUNK_RAMP)
			var lo := a.min(b) - pad
			var hi := a.max(b) + pad
			for cx in range(floori(lo.x / SUNK_CELL), floori(hi.x / SUNK_CELL) + 1):
				for cy in range(floori(lo.y / SUNK_CELL), floori(hi.y / SUNK_CELL) + 1):
					var key := Vector2i(cx, cy)
					if not _sk_cells.has(key):
						_sk_cells[key] = PackedInt32Array()
					var arr: PackedInt32Array = _sk_cells[key]
					arr.append(n)
					_sk_cells[key] = arr
	if not _floors_loaded:
		_floors_load()

## Feet up on the floors the hand-built places lay a few centimetres over the ground with no deck of their own (a
## square's flags, a yard's concrete, a park's walk): in Pretil's count of 27 Nov 2026, 17 200 m2 in 16 places where
## the shoes went 4 to 9 cm into the floor (the user: "Lo arreglamos"). `ups`: how far over the ground the floor is in
## each square of FLOOR_CELL, from data/aceras_suelos.json too (the self-test's --aceras-suelos works it out from the
## places' own meshes: 3.5 to 10 cm up, covering most of the square, out of any solid, the same in every state a place
## can be in). foot() stands people there; a deck still goes first.
var ups := Cuadros.new(false)     # millimetres over the ground, a byte a square
var lift_on := true               # (the self-test turns it off while it works out what goes in the file)
var _floors_loaded := false

# Exact surface of the recently surveyed pavements. A visual correction only:
# keep the original collision terrain, raised decks and NPC paths. The optional
# index is built offline by prueba_pisadas from the static meshes in these cells.
const WALK_CELL := 2.0
var _walk_cells := {}
var _walk_edges := {}
var _walk_faces := PackedVector3Array()

func load_walk_surfaces() -> void:
	_walk_cells.clear()
	_walk_edges.clear()
	_walk_faces.clear()
	var path := data_file("aceras_repaso.json")
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("cell",0)!=WALK_CELL or not data.has("xyz"):
		return
	_walk_faces = Marshalls.base64_to_raw(data.xyz).to_vector3_array()
	for edge in data.get("edges",[]):
		_walk_edges[Vector2i(edge[0],edge[1])] = true
	for row in data.cells:
		_walk_cells[Vector2i(row[0],row[1])] = PackedInt32Array(row.slice(2))

# Only opt-in decks with a continuous slope tilt the shoes.
func shoe_grade(p: Vector2) -> Vector2:
	var cell = _deck_cells.get(Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL)))
	if cell != null:
		for i in (cell as PackedInt32Array):
			var d: Dictionary = decks[i]
			if d.get("fit_shoes",false) and Geometry2D.is_point_in_polygon(p,d.poly):
				return d.grad
	return Vector2.ZERO

# Signed distance below terrain at a tyre contact. Sample the footprint
# before the half-metre depth cache, which cannot resolve a 12 cm lip.
func tyre_depth(p: Vector2) -> float:
	var key := Vector2i(floori(p.x/WALK_CELL),floori(p.y/WALK_CELL))
	if _walk_edges.has(key) and not floors_off and not on_deck(p):
		var measured := walk_surface(p,height(p))
		if is_finite(measured):
			return -measured
	return drawn_depth(p)

func walk_surface(p: Vector2,ground: float) -> float:
	var key := Vector2i(floori(p.x/WALK_CELL),floori(p.y/WALK_CELL))
	var ids = _walk_cells.get(key)
	if ids == null:
		return -INF
	var edge := _walk_edges.has(key)
	var surface := -INF
	for i in (ids as PackedInt32Array):
		var a := _walk_faces[i]
		var b := _walk_faces[i+1]
		var c := _walk_faces[i+2]
		# Include shared edges and vertices. At a terrain grid corner the
		# foot can be exactly on the boundary of every paving triangle.
		var ab := (b.x-a.x)*(p.y-a.z)-(b.z-a.z)*(p.x-a.x)
		var bc := (c.x-b.x)*(p.y-b.z)-(c.z-b.z)*(p.x-b.x)
		if ab*bc < 0.0:
			continue
		var ca := (a.x-c.x)*(p.y-c.z)-(a.z-c.z)*(p.x-c.x)
		if ca*ab < 0.0 or ca*bc < 0.0:
			continue
		var n := (b-a).cross(c-a)
		if absf(n.y)>0.00001:
			var y := a.y-((p.x-a.x)*n.x+(p.y-a.z)*n.z)/n.y
			# Limit raised thresholds at the footprint, even on sloping terrain.
			if not edge or y-ground<=0.20:
				surface = maxf(surface,y)
	if edge:
		return surface-ground if surface-ground>=-0.19 else -INF
	if absf(surface-ground)>0.085:
		return -INF
	return surface-ground

func _floors_load() -> void:
	_floors_loaded = true
	load_walk_surfaces()
	floors = Cuadros.new()
	ups = Cuadros.new(false)
	_floors_ok = false
	var f := FileAccess.open(data_file("aceras_suelos.json"), FileAccess.READ)
	if f == null:
		return
	var got = JSON.parse_string(f.get_as_text())
	if not (got is Dictionary) or float(got.get("cell", 0.0)) != FLOOR_CELL:
		return
	if not (got.get("cells") is Dictionary and got.get("up") is Dictionary):
		push_error("data/aceras_suelos.json is in the old form, a list of squares: python tools/suelos_bits.py")
		return
	_floors_ok = floors.lee(got["cells"]) and ups.lee(got["up"])

func _up(p: Vector2) -> float:
	if not lift_on:
		return 0.0
	if not _floors_loaded:
		_floors_load()
	if ups.is_empty():
		return 0.0
	return ups.at(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL))) / 1000.0

func slabs_clear() -> void:
	_slab_v.clear()
	_slab_box.clear()
	_slab_cells.clear()

## the slabs of a mesh of houses' pavements (lotes.gd, as each joins the town), `xf` its place in the world
func slabs_add(mesh: Mesh, xf: Transform3D) -> void:
	var grow := SLAB_EDGE + SUNK_RAMP
	for sf in range(mesh.get_surface_count()):
		var arr: Array = mesh.surface_get_arrays(sf)
		if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var vs: PackedVector3Array = xf * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var ix = arr[Mesh.ARRAY_INDEX]
		var n: int = (ix as PackedInt32Array).size() if ix != null else vs.size()
		for i in range(0, n - 2, 3):
			var a3: Vector3 = vs[ix[i]] if ix != null else vs[i]
			var b3: Vector3 = vs[ix[i + 1]] if ix != null else vs[i + 1]
			var c3: Vector3 = vs[ix[i + 2]] if ix != null else vs[i + 2]
			_slab_one(Vector2(a3.x, a3.z), Vector2(b3.x, b3.z), Vector2(c3.x, c3.z), grow)

func _slab_one(a: Vector2, b: Vector2, c: Vector2, grow: float) -> void:
	var lo: Vector2 = a.min(b).min(c) - Vector2(grow, grow)
	var hi: Vector2 = a.max(b).max(c) + Vector2(grow, grow)
	var t := _slab_v.size() / 3
	_slab_v.append(a); _slab_v.append(b); _slab_v.append(c)
	_slab_box.append(lo.x); _slab_box.append(lo.y); _slab_box.append(hi.x); _slab_box.append(hi.y)
	for cx in range(floori(lo.x / SLAB_CELL), floori(hi.x / SLAB_CELL) + 1):
		for cy in range(floori(lo.y / SLAB_CELL), floori(hi.y / SLAB_CELL) + 1):
			var key := Vector2i(cx, cy)
			if not _slab_cells.has(key):
				_slab_cells[key] = PackedInt32Array()
			var cell: PackedInt32Array = _slab_cells[key]
			cell.append(t)
			_slab_cells[key] = cell

func slab_count() -> int:
	return _slab_v.size() / 3

## how clear of the houses' slabs and kerbs a spot is: 0 on one, 1 from SUNK_RAMP past a kerb on
func _slab_clear(p: Vector2) -> float:
	var list = _slab_cells.get(Vector2i(floori(p.x / SLAB_CELL), floori(p.y / SLAB_CELL)))
	if list == null:
		return 1.0
	var best := SLAB_EDGE + SUNK_RAMP
	for t in (list as PackedInt32Array):
		var o: int = t * 4
		if p.x < _slab_box[o] or p.y < _slab_box[o + 1] or p.x > _slab_box[o + 2] or p.y > _slab_box[o + 3]:
			continue
		var a: Vector2 = _slab_v[t * 3]
		var b: Vector2 = _slab_v[t * 3 + 1]
		var c: Vector2 = _slab_v[t * 3 + 2]
		if Geometry2D.point_is_inside_triangle(p, a, b, c):
			return 0.0
		var d: float = minf(Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p), minf(Geometry2D.get_closest_point_to_segment(p, b, c).distance_to(p), Geometry2D.get_closest_point_to_segment(p, c, a).distance_to(p)))
		if d < best:
			best = d
	return clampf((best - SLAB_EDGE) / SUNK_RAMP, 0.0, 1.0)

## (`plain`: by the streets alone, without the houses' slabs or `floors` -- what the self-test asks to fill `floors`)
## How far under the level everybody stands at the ground drawn at a spot lies (the user, 1 Dec 2026: «El tunero parece
## que flota en tierra»). world.gd stacks its flat sheets under the asphalt, which is the physics' ground: pavements
## 6 cm down, dirt tracks 9, grass, parks and water 12, vineyards and the earth and ploughed fields 15, the bare earth
## 18. A car stands on the physics' ground, so off the streets it was seen that much over the earth; car.gd lowers what
## is seen of it (never its body) by this. 0, as before, wherever it cannot be told that nothing else is drawn there:
## on a street and its pavements, a footpath, a deck or a floor laid higher, a house's slabs, a square kept in
## data/aceras_suelos.json, and anything a hand-built place or a zone lays near the ground (`built`, from the meshes
## themselves); and if the town was not given to it (built_roots empty) or the houses' slabs are not known.
const DRAWN_AREA := [0.12, 0.12, 0.15, 0.15, 0.15, 0.12]     # (world.gd _ground_areas: ROAD_Y + 0.06 / 0.03, by kind)
const DRAWN_EARTH := 0.18                                    # (world.gd _terrain: at ROAD_Y)
const DRAWN_TRACK := 0.09                                    # (world.gd: dirt tracks at ROAD_Y + 0.09)
const BUILT_CELL := 2.0
var built_roots: Array = []       # game.gd: the world and the zones, whose hand-built meshes keep a car off this
var _built := {}                  # Vector2i(square of BUILT_CELL) -> true: something laid near the ground there
var _built_n := -1                # how many children the roots had when it was worked out
var _area_cells = null            # Vector2i(cell) -> Array of [kind, PackedVector2Array, Rect2]

func built_refresh() -> void:
	_built_check(true)

## the end of the loading on the way to the logo and the title: what is left to go over is gone over while they are up
## (game.gd _process, one slice per visual frame, including after an early Continue)
func built_title() -> void:
	if _pending.is_empty():
		_built_check()

## (kept by squares of DRAWN_CELL: the townspeople ask it as they walk; forgotten when the built squares are worked out again)
const DRAWN_CELL := 0.5
var _drawn_memo := {}

func drawn_depth(p: Vector2) -> float:
	if built_roots.is_empty() or floors_off or not _floors_ok or _slab_v.is_empty():
		return 0.0
	_built_check()
	if built_holding:
		# Only a visual offset. Never finish the queue from a physics query, even after Android suspends us.
		return 0.0
	var key := Vector2i(floori(p.x / DRAWN_CELL), floori(p.y / DRAWN_CELL))
	var got = _drawn_memo.get(key)
	if got != null:
		return got
	if _drawn_memo.size() > 60000:
		_drawn_memo.clear()
	var d := _drawn_depth((Vector2(key) + Vector2(0.5, 0.5)) * DRAWN_CELL)
	_drawn_memo[key] = d
	return d

func _drawn_depth(p: Vector2) -> float:
	var h := height(p)
	if absf(foot(p) - h) > 0.004:
		return 0.0
	if floors.has(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL))):
		return 0.0
	# Corner infills are world sheets. Some extend past both the road
	# ribbon and the last house slab, where the base terrain drops 18 cm.
	if _slab_clear(p) < 1.0 or on_corner(p):
		return 0.0
	if _built.has(Vector2i(floori(p.x / BUILT_CELL), floori(p.y / BUILT_CELL))):
		return 0.0
	var depth := DRAWN_EARTH
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			var d := seg_point(s, p).distance_to(p) - s.hw
			var k: int = int(s.road["k"])
			if k == 0 and d < PAVEMENT_OUT / 2.0:
				return 0.0
			if k == 2 and d < 0.0:
				return 0.0
			if k == 1 and d < 0.0:
				depth = DRAWN_TRACK
	if depth == DRAWN_TRACK:
		return depth
	if _area_cells == null:
		_area_index()
	var cell = _area_cells.get(Vector2i(_cell(p.x), _cell(p.y)))
	if cell != null:
		for a in cell:
			if (a[2] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, a[1]):
				depth = minf(depth, float(DRAWN_AREA[int(a[0])]))
	return depth

func _area_index() -> void:
	_area_cells = {}
	for a in areas:
		var ap: Array = a["p"]
		if ap.size() < 6:
			continue
		var pts := PackedVector2Array()
		for i in range(0, ap.size(), 2):
			pts.append(Vector2(ap[i], ap[i + 1]))
		var box := Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			box = box.expand(q)
		var k: int = clampi(int(a["k"]), 0, DRAWN_AREA.size() - 1)
		_grid_add(_area_cells, box.position, box.end, [k, pts, box])

## the squares where a hand-built place or a zone lays something near the ground (its meshes whose foot is within a
## hand of it): worked out at the end of the loading (game.gd _boot_done), and again when a root has gained or lost a
## child, but not more than once every BUILT_AGAIN seconds (it takes some 50 ms on the PC)
const BUILT_AGAIN := 20.0
var built_runs := 0               # how many times it has been worked out (the self-test)
var _built_at := -1e9
const FloorCache = preload("res://scripts/suelo_cache.gd")
var floor_cache: FloorCache

## --suelo-origen: static meshes whose source positions are available before
## the first floor scan. Keep signatures, plus bounded local geometry on Android.
## Add --suelo-origen-cotejar to read back as usual and compare every token.
var floor_origin := _origin_enabled()
var _origin_audit := OS.get_cmdline_user_args().has("--suelo-origen-cotejar")
var _origins := {}         # node id -> [mesh id, transform bytes, signature, vertices, serial, site, format]
# Android only, while collecting the first Madridejos floor. Keep the
# original --suelo-origen-cotejar pass independent of this optimization.
const CLOTH_FORMAT := 34360254719
const SMALL_BYTES := 1048576
const SHAPE_BYTES := 524288
const MAX_SHAPES := 128
var _mobile_sources := floor_origin and OS.get_name() == "Android"
var floor_reuse := _mobile_sources and not _origin_audit and not OS.get_cmdline_user_args().has("--suelo-lecturas-desactivar")
var _reuse_audit := floor_reuse and OS.get_cmdline_user_args().has("--suelo-lecturas-auditar")
var _reuse_shapes := floor_reuse and not OS.get_cmdline_user_args().has("--suelo-lecturas-sin-formas")
var _shape_pool := {}
var _shape_bytes := 0
var _small_bytes := 0
var _reuse_hits := [0, 0, 0]      # small meshes, restored cloth, repeated primitive
var _reuse_checked := [0, 0, 0]
var _reuse_reads := 0

var _origin_serial := 0
var _origin_used := [0, 0]
var _origin_tris := 0
var _origin_checked := 0
var _origin_by_source := [0, 0]
var _origin_errors := 0
var _origin_rejected := 0
var _origin_us := 0
var _origin_peak := 0

static func _origin_enabled() -> bool:
	var args := OS.get_cmdline_user_args()
	if not args.has("--suelo-origen") or (OS.has_feature("editor") and not args.has("--envio-prueba")):
		return false
	for flag in ["--preparar", "--hornear-suelo", "--sin-envio", "--suelo-sin-cache", "--suelo-junto"]:
		if args.has(flag):
			return false
	return FileAccess.file_exists(FloorCache.FILE)

## Casas builds the curtain before world._houses attaches the house.
## Drop the handed-off bytes if the mesh changes before tree_entered.
func offer_curtain(mi: MeshInstance3D, surface: Dictionary) -> void:
	if not floor_reuse or town != "" or built_runs != 0:
		return
	var pending := [surface]
	var cancel := func(): pending.clear()
	if mi.mesh.changed.connect(cancel, CONNECT_ONE_SHOT) != OK:
		return
	mi.tree_entered.connect(_attach_curtain.bind(mi, mi.mesh.get_instance_id(), pending, cancel), CONNECT_ONE_SHOT)

func _attach_curtain(mi: MeshInstance3D, mesh_id: int, pending: Array, cancel: Callable) -> void:
	if pending.is_empty():
		return
	if mi.mesh == null or mi.mesh.get_instance_id() != mesh_id:
		pending.clear()
		return
	mi.mesh.changed.disconnect(cancel)
	offer_floor(mi, pending.pop_back())

func _reuse_error(kind: int) -> void:
	_origin_errors += 1
	push_error("floor reuse: %s differs from renderer" % ["small", "cloth", "primitive"][kind])

func _check_source(scan: FaceScan, m: Mesh, row: Array, kind: int) -> bool:
	if _reuse_audit:
		_reuse_reads += 1
		var live := m.surface_get_arrays(0)
		if live.size() != Mesh.ARRAY_MAX or not (live[Mesh.ARRAY_VERTEX] is PackedVector3Array) or live[Mesh.ARRAY_INDEX] != null:
			_reuse_error(kind)
			return false
		var v: PackedVector3Array = live[Mesh.ARRAY_VERTEX]
		if kind == 0:
			if v != row[7]:
				_reuse_error(kind)
				return false
		elif FloorCache.signature(scan.xf * v, PackedInt32Array()) != row[2]:
			_reuse_error(kind)
			return false
		_reuse_checked[kind] += 1
	_reuse_hits[kind] += 1
	return true

## Local positions and winding only. The node's transform, materials, UVs,
## culling and the wind shader are never shared or replaced by the floor.
static func _shape_key(m: Mesh) -> PackedByteArray:
	var prim := m as PrimitiveMesh
	if prim == null or prim.add_uv2 or m.get_script() != null or m.get_surface_count() != 1:
		return PackedByteArray()
	var key: Array
	match m.get_class():
		"SphereMesh":
			var s := m as SphereMesh
			key = ["s", s.radius, s.height, s.radial_segments, s.rings, s.is_hemisphere]
		"CylinderMesh":
			var c := m as CylinderMesh
			key = ["c", c.top_radius, c.bottom_radius, c.height, c.radial_segments, c.rings, c.cap_top, c.cap_bottom]
		"BoxMesh":
			var b := m as BoxMesh
			key = ["b", b.size, b.subdivide_width, b.subdivide_height, b.subdivide_depth]
		_:
			return PackedByteArray()
	key.append(prim.flip_faces)
	return var_to_bytes(key)

func _floor_geometry(m: Mesh, surface: int) -> Array:
	var token := _shape_key(m) if _reuse_shapes and surface == 0 else PackedByteArray()
	var cached = _shape_pool.get(token) if not token.is_empty() else null
	if cached != null and not _reuse_audit:
		_reuse_hits[2] += 1
		return cached
	_reuse_reads += 1
	var arr := m.surface_get_arrays(surface)
	if cached != null:
		if arr.size() != Mesh.ARRAY_MAX or arr[Mesh.ARRAY_VERTEX] != cached[Mesh.ARRAY_VERTEX] or arr[Mesh.ARRAY_INDEX] != cached[Mesh.ARRAY_INDEX]:
			_reuse_error(2)
			_shape_pool.erase(token)
			_reuse_shapes = false
			return arr
		_reuse_checked[2] += 1
		_reuse_hits[2] += 1
		return arr
	if token.is_empty() or _shape_pool.size() >= MAX_SHAPES or arr.size() != Mesh.ARRAY_MAX:
		return arr
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return arr
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx = arr[Mesh.ARRAY_INDEX]
	if v.is_empty() or (idx != null and not (idx is PackedInt32Array)):
		return arr
	var count: int = idx.size() if idx != null else v.size()
	var cost := v.size() * 12 + (count * 4 if idx != null else 0)
	if count > 0 and count % 3 == 0 and cost + _shape_bytes <= SHAPE_BYTES:
		var geom := []
		geom.resize(Mesh.ARRAY_MAX)
		geom[Mesh.ARRAY_VERTEX] = v
		geom[Mesh.ARRAY_INDEX] = idx
		_shape_pool[token] = geom
		_shape_bytes += cost
	return arr

func offer_floor(mi: MeshInstance3D, source) -> void:
	if not floor_origin or built_runs != 0 or town != "" or not mi.is_inside_tree():
		return
	var t := Time.get_ticks_usec()
	_capture_floor(mi, source)
	var us := Time.get_ticks_usec() - t
	_origin_us += us
	_origin_peak = maxi(_origin_peak, us)

func _capture_floor(mi: MeshInstance3D, source) -> void:
	var m := mi.mesh as ArrayMesh
	if m == null or m.get_surface_count() != 1 or m.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return
	var n := m.surface_get_array_len(0)
	var tiny := n < FloorCache.MIN_VERTICES
	if tiny and (not floor_reuse or n < 3 or _small_bytes + n * 12 > SMALL_BYTES):
		return
	if n > 150000 or n % 3 != 0 or m.surface_get_array_index_len(0) != 0:
		return
	if (m.surface_get_format(0) & (Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)) != 0:
		return
	var xf := mi.global_transform
	var bb := xf * m.get_aabb()
	if bb.size.y >= BUILT_TALL:
		return
	var mid := Vector2(bb.position.x + bb.size.x / 2.0, bb.position.z + bb.size.z / 2.0)
	var rel := bb.position.y - height(mid)
	if (rel > -0.4 and rel < 0.3 and bb.size.x < 400.0 and bb.size.z < 400.0) or not _may_touch_ground(bb):
		return  # a conservative early filter only. _built_mesh remains authoritative.
	var v := PackedVector3Array()
	if source is PackedVector3Array:
		v = source
	elif source is SurfaceTool:
		var a: Array = source.commit_to_arrays()
		if a.size() < Mesh.ARRAY_MAX or a[Mesh.ARRAY_INDEX] != null or not (a[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			return
		v = a[Mesh.ARRAY_VERTEX]
	elif source is Dictionary:
		var cloth := floor_reuse and m.surface_get_format(0) == CLOTH_FORMAT
		if floor_reuse and source.get("format") != m.surface_get_format(0):
			return
		v = _site_positions(source, n, cloth)
	if v.size() != n:
		return
	var id := mi.get_instance_id()
	var mesh_id := m.get_instance_id()
	# Godot treats two binds of the same method as one signal connection.
	# Give each instance its own callback. Capture IDs only, never the mesh.
	var serial := _origin_serial + 1
	var invalidate := func(): _origin_changed(id, mesh_id, serial)
	if m.changed.connect(invalidate, CONNECT_ONE_SHOT) != OK:
		return
	_origin_serial += 1
	var token := "" if tiny else FloorCache.signature(xf * v, PackedInt32Array())
	_origins[id] = [mesh_id, var_to_bytes(xf), token, n, _origin_serial, source is Dictionary, m.surface_get_format(0)]
	if tiny:
		_origins[id].append(v.duplicate())
		_small_bytes += n * 12

## Only the specific uncompressed single-precision layouts verified on
## the mobile package. Positions are a contiguous prefix, not 20-byte strides.
static func _site_positions(s: Dictionary, n: int, cloth := false) -> PackedVector3Array:
	var none := PackedVector3Array()
	if s.get("format") not in [34359738375, 34359738383, 34359738391] and not (cloth and s.get("format") == CLOTH_FORMAT):
		return none
	if s.get("primitive") != Mesh.PRIMITIVE_TRIANGLES:
		return none
	if s.get("vertex_count") != n or s.get("index_count", 0) != 0 or s.has("index_data"):
		return none
	var data = s.get("vertex_data")
	if not (data is PackedByteArray) or data.size() != n * 20:
		return none
	# Use the engine's own header. Only the count and packed float payload vary.
	var raw := var_to_bytes(PackedVector3Array([Vector3.ZERO]))
	if raw.size() != 20 or raw.decode_u32(4) != 1:
		return none
	raw.resize(8)
	raw.encode_u32(4, n)
	raw.append_array((data as PackedByteArray).slice(0, n * 12))
	var v = bytes_to_var(raw)
	return v if v is PackedVector3Array else none

func _origin_changed(id: int, mesh_id: int, serial: int) -> void:
	var row = _origins.get(id)
	if row != null and row[4] == serial:
		_origins.erase(id)
	var memo = _faces_memo.get(id)
	if memo != null and memo.size() >= 3 and memo[2] == mesh_id:
		_faces_memo.erase(id)

func _origin_matches(mi: MeshInstance3D, row: Array) -> bool:
	var m := mi.mesh as ArrayMesh
	return (m != null and row[0] == m.get_instance_id() and row[1] == var_to_bytes(mi.global_transform)
			and m.get_surface_count() == 1 and m.surface_get_array_len(0) == row[3] and m.surface_get_format(0) == row[6]
			and m.surface_get_array_index_len(0) == 0 and m.surface_get_primitive_type(0) == Mesh.PRIMITIVE_TRIANGLES)

func _finish_origins() -> void:
	if not floor_origin:
		return
	if _floor_timing or _origin_audit:
		print("floor origin: %d captured, %d obra, %d sites, %d triangles, %d checked, %d mismatch, %d fallback, %.2f ms capture, %.2f ms peak" % [
			_origin_serial, _origin_used[0], _origin_used[1], _origin_tris, _origin_checked, _origin_errors,
			_origin_rejected, _origin_us * 0.001, _origin_peak * 0.001])
		if _origin_audit:
			print("floor origin audit: %d obra, %d sites checked" % _origin_by_source)
	if OS.get_name() == "Android" and (_floor_timing or _reuse_audit):
		print("floor reuse: enabled=%s audit=%s shapes=%s hits=%s checked=%s errors=%d reads=%d small=%d shapes_bytes=%d unique=%d" % [
			floor_reuse and town == "", _reuse_audit, _reuse_shapes, _reuse_hits, _reuse_checked,
			_origin_errors, _reuse_reads, _small_bytes, _shape_bytes, _shape_pool.size()])
	_shape_pool.clear()
	_mobile_sources = false
	floor_reuse = false
	_origins.clear()
	floor_origin = false

func floor_key() -> Array:
	return [town, BUILT_CELL, rnx, rnz, rx0, rz0, rg, FloorCache.digest(rh.to_byte_array())]

func _start_floor_cache() -> void:
	var args := OS.get_cmdline_user_args()
	if town != "" or args.has("--suelo-sin-cache") or args.has("--suelo-junto"):
		return
	if args.has("--hornear-suelo") and (args.has("--preparar") or args.has("--selftest")):
		floor_cache = FloorCache.new()
		floor_cache.baking = true
	elif not args.has("--sin-envio") and (not OS.has_feature("editor") or args.has("--envio-prueba")) and FileAccess.file_exists(FloorCache.FILE):
		var saved := FloorCache.new()
		if saved.read_file(FloorCache.FILE, floor_key()):
			floor_cache = saved
		else:
			push_warning("Ignoring incompatible floor cache, using the incremental scan")

func bake_floor() -> bool:
	built_refresh()
	if floor_cache == null or not floor_cache.baking:
		return false
	var key := floor_key()
	if not floor_cache.write_file(FloorCache.OUTPUT, key):
		return false
	var check := FloorCache.new()
	if not check.read_file(FloorCache.OUTPUT, key) or check.records != floor_cache.records:
		return false
	print("floor cache: packed %d surfaces for %d squares" % [check.records.size(), _built.size()])
	return true

func _built_check(now := false) -> void:
	if not _pending.is_empty():
		if not now:
			return
		built_step(INF)
	var n := 0
	for r in built_roots:
		if is_instance_valid(r):
			n += (r as Node).get_child_count()
	if n == _built_n:
		return
	var t := Time.get_ticks_msec() / 1000.0
	if not now and _built_n >= 0 and t - _built_at < BUILT_AGAIN:
		return
	_built_at = t
	_built_n = n
	if built_runs == 0:
		_start_floor_cache()
	built_runs += 1
	_drawn_memo.clear()
	_built.clear()
	built_work_ms = 0.0
	built_left = 0
	built_max_ms = 0.0
	built_slices = 0
	_floor_us.fill(0)
	_floor_peak.fill(0)
	_spreading = built_spread and not now and built_gen == 0
	var t0 := Time.get_ticks_usec()
	for k in range(built_roots.size()):
		var r = built_roots[k]
		if not is_instance_valid(r):
			continue
		for c in (r as Node).get_children():
			if c is MeshInstance3D:
				if k > 0:                      # (the world's own are its sheets: those are what is measured here)
					_built_mesh(c)
				continue
			if String(c.name).begins_with("lote_") or not (c is Node3D):
				continue                       # (the houses: their slabs are known)
			_built_add(c)
	_spreading = false
	built_ms = (Time.get_ticks_usec() - t0) / 1000.0
	if _pending.is_empty():
		built_gen += 1
		_finish_origins()
	else:
		built_holding = true

var built_ms := 0.0               # how long working the squares out took, the last time (the self-test's suelo-coche)

func _built_add(n: Node) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			_built_mesh(c)
		if c.get_child_count() > 0 and not (c is CharacterBody3D) and not (c is VehicleBody3D):
			_built_add(c)

func _built_mesh(mi: MeshInstance3D) -> void:
	if mi.mesh == null:                  # (shown or not: a place's other look, a shop's set while you are outside it)
		return
	var bb: AABB = mi.global_transform * mi.mesh.get_aabb()
	var mid := Vector2(bb.position.x + bb.size.x / 2.0, bb.position.z + bb.size.z / 2.0)
	var rel := bb.position.y - height(mid)
	if rel > -0.4 and rel < 0.3 and bb.size.x < 400.0 and bb.size.z < 400.0:
		for i in range(floori((bb.position.x - 0.5) / BUILT_CELL), floori((bb.end.x + 0.5) / BUILT_CELL) + 1):
			for j in range(floori((bb.position.z - 0.5) / BUILT_CELL), floori((bb.end.z + 0.5) / BUILT_CELL) + 1):
				_built[Vector2i(i, j)] = true
	elif bb.size.y < BUILT_TALL and _may_touch_ground(bb):
		_built_faces(mi)

## whether any face of what is in box `bb` could lie near the ground (in _built_faces' reach, -0.4 to 0.3 m off it): not
## if all of it is higher than the highest ground under it, or lower than the lowest. The relief is flat triangles over
## a grid of RG metres, so its highest and lowest over the box are at grid points of the cells the box is over. (A
## roof, a sign, a wall's top: 7,000 surfaces read one triangle at a time, 3 s of the loading; Optimización, 11 Dec 2026)
func _may_touch_ground(bb: AABB) -> bool:
	if rnx == 0:
		return true
	var i0 := clampi(floori((bb.position.x - rx0) / rg), 0, rnx - 1)
	var i1 := clampi(floori((bb.end.x - rx0) / rg) + 1, 0, rnx - 1)
	var j0 := clampi(floori((bb.position.z - rz0) / rg), 0, rnz - 1)
	var j1 := clampi(floori((bb.end.z - rz0) / rg) + 1, 0, rnz - 1)
	var lo := INF
	var hi := -INF
	for j in range(j0, j1 + 1):
		var o := j * rnx
		for i in range(i0, i1 + 1):
			var h: float = rh[o + i]
			lo = minf(lo, h)
			hi = maxf(hi, h)
	return bb.position.y < hi + 0.31 and bb.end.y > lo - 0.41

## A mesh too long, or laid over too much of the relief, for its box to say where it lies near the ground: its faces that
## look up and lie near the ground, one by one (the user, 9 Dec 2026: «Los pies clippean tanto el asfalto de la carretera
## como el suelo del recinto en el mapa del cementerio»: the zone's road is 1.1 km long, the cemetery's floors merged by
## their material span 190 m of the relief and its walls, and the shoes went 18 cm down into both, as on the bare earth).
## Kept by the mesh and where it stands: the squares are worked out again each time the roots change.
const BUILT_TALL := 20.0          # (taller than this, it is not a floor: the far town's picture round a zone, 400 m)
var _faces_memo := {}             # instance id -> [transform, Array of Vector2i]
func _built_faces(mi: MeshInstance3D) -> void:
	var id := mi.get_instance_id()
	var xf: Transform3D = mi.global_transform
	var got = _faces_memo.get(id)
	if got == null or got[0] != xf or (got.size() >= 3 and got[2] != mi.mesh.get_instance_id()):
		if _spreading:
			_pending.append(id)                  # (gone over a few at a time by the loading's breaths: built_step)
			return
		got = _faces_one(mi)
	for k in got[1]:
		_built[k] = true

## (12 Dec 2026, Optimización, step 3) The first time the squares are worked out, behind the loading board (at the first
## figure's placing, in the middle of the actors), the meshes to go over are only listed; game.gd's breaths go over them
## a few at a time (built_step: some BUILT_STEP_MS each time the board is given a frame), each mesh read, gone over and
## let go before the next. On the phone, reading them all and then going over them held the board still 4 s, and every
## surface read stayed in memory until the end (the 0.4.8 way, 50-95 MB at once where a phone is fullest). Until the
## list is done drawn_depth answers 0, as before the town was given to it; then built_gen goes up and the figures work
## their sinking out again (chara.gd _sink; the cars look again by themselves, car.gd _dip_tick). Only an explicit
## built_refresh (tests, trailer, arrival) finishes the queue synchronously. --suelo-junto keeps the reference path.
var built_spread: bool = not OS.get_cmdline_user_args().has("--suelo-junto")
const BUILT_STEP_MS := 12.0
const BUILT_TITLE_MS := 16.0
const BUILT_PLAY_MS := 4.0
const FACE_BATCH := 256 * 3        # vertex/index entries, always a whole number of triangles
var built_holding := false        # meshes listed, still to go over: by the breaths, then under the logo and the title
var built_gen := 0                # goes up each time the squares have been worked out
var built_work_ms := 0.0          # how long reading and going over the faces took, the last time (--timing --respiros)
var built_left := 0               # (--respiros: how many meshes the end of the loading still had to go over at once)
var _spreading := false           # (while the roots are being looked over, the first time)
var _pending: Array = []          # instance ids of the meshes still to go over
var built_max_ms := 0.0
var built_slices := 0
## --suelo-firma-entera keeps the original scheduling for comparison. Both
## paths use the same file, signatures and order of cells.
var _slice_floor := not OS.get_cmdline_user_args().has("--suelo-firma-entera")
var _floor_timing := OS.get_cmdline_user_args().has("--timing")
var _read_cutoff := 0
var _floor_us := [0, 0, 0, 0]
var _floor_peak := [0, 0, 0, 0]

func _floor_measure(part: int, start: int) -> void:
	var elapsed := Time.get_ticks_usec() - start
	_floor_us[part] += elapsed
	_floor_peak[part] = maxi(_floor_peak[part], elapsed)

## At most one surface survives a frame. Keep the instance ID in _pending until all its triangles are done.
class FaceScan:
	var mesh_id: int
	var xf: Transform3D
	var surface := 0
	var deferred := false
	var local := PackedVector3Array()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var lookup: FloorCache.Lookup
	var source: FloorCache
	var origin_serial := 0
	var origin_token := ""
	var origin_count := 0
	var from_site := false
	var offset := 0
	var cells := {}

	func _init(mi: MeshInstance3D) -> void:
		mesh_id = mi.mesh.get_instance_id()
		xf = mi.global_transform

func _begin_faces(mi: MeshInstance3D) -> FaceScan:
	var scan := FaceScan.new(mi)
	if not floor_origin or floor_cache == null or floor_cache.baking:
		return scan
	var row = _origins.get(mi.get_instance_id())
	if row == null:
		return scan
	if not _origin_matches(mi, row):
		_origin_rejected += 1
		return scan
	scan.from_site = row[5]
	if row.size() == 8:
		# Below the baking threshold: rasterize as usual, with local positions
		# from capture. The serial still invalidates interrupted scans.
		if _check_source(scan, mi.mesh, row, 0):
			scan.origin_serial = row[4]
			scan.local = row[7]
		return scan
	if _origin_audit:
		scan.origin_token = row[2]
		return scan    # regular path, full readback and independent SHA-256
	if not floor_cache.records.has(row[2]):
		_origin_rejected += 1
		return scan
	if floor_reuse and row[5] and row[6] == CLOTH_FORMAT and not _check_source(scan, mi.mesh, row, 1):
		return scan
	scan.source = floor_cache
	scan.source.profile = _floor_timing
	scan.lookup = FloorCache.Lookup.new()
	scan.lookup.token = row[2]
	scan.lookup.pairs = floor_cache.records[row[2]]
	scan.origin_serial = row[4]
	scan.origin_count = row[3]
	return scan

var _scan: FaceScan
var _commit_keys := []
var _committed := 0

## go over listed meshes for up to `budget_ms` (game.gd _boot_breath, when the board is given a frame)
func built_step(budget_ms: float = BUILT_STEP_MS) -> void:
	if _pending.is_empty():
		return
	if is_inf(budget_ms):
		built_left = _pending.size()
	var t0 := Time.get_ticks_usec()
	var deadline := 0 if is_inf(budget_ms) else t0 + int(budget_ms * 1000.0)
	_read_cutoff = t0 + (deadline - t0) / 2 if deadline else 0
	while not _pending.is_empty():
		var id: int = _pending.back()
		if _commit_keys.is_empty():
			var mi := instance_from_id(id) as MeshInstance3D
			if mi != null and mi.is_inside_tree() and mi.mesh != null:
				if _scan != null and _scan.origin_serial != 0:
					var row = _origins.get(id)
					if row == null or row[4] != _scan.origin_serial or not _origin_matches(mi, row):
						_scan = null   # discard partially restored cells, use actual geometry
				# Sample the transform once. Restarting on motion could starve the whole queue.
				if _scan == null or _scan.mesh_id != mi.mesh.get_instance_id():
					_scan = _begin_faces(mi)
				if not _scan_faces(_scan, mi.mesh, deadline):
					break
				var start := Time.get_ticks_usec() if _floor_timing else 0
				var keys := _scan.cells.keys()
				_faces_memo[id] = [_scan.xf, keys, _scan.mesh_id] if _scan.origin_serial else [_scan.xf, keys]
				if not _slice_floor:
					for k in keys:
						_built[k] = true
				elif deadline and keys.size() > FloorCache.CELL_BATCH:
					_commit_keys = keys
				else:
					_built.merge(_scan.cells)
				if _floor_timing:
					_floor_measure(3, start)
			_scan = null
		# A single mesh may contribute over 27,000 cells. Once accepted, publish
		# its snapshot in order, even if the scene changes between slices.
		if not _commit_keys.is_empty():
			var start := Time.get_ticks_usec() if _floor_timing else 0
			while _committed < _commit_keys.size():
				var end := mini(_committed + FloorCache.CELL_BATCH, _commit_keys.size())
				for i in range(_committed, end):
					_built[_commit_keys[i]] = true
				_committed = end
				if deadline and Time.get_ticks_usec() >= deadline:
					break
			if _floor_timing:
				_floor_measure(3, start)
			if _committed < _commit_keys.size():
				break
			_commit_keys = []   # the memo owns the array now
			_committed = 0
		_pending.pop_back()
		if deadline and Time.get_ticks_usec() >= deadline:
			break
	var took := (Time.get_ticks_usec() - t0) / 1000.0
	built_work_ms += took
	built_max_ms = maxf(built_max_ms, took)
	built_slices += 1
	if _pending.is_empty():
		_drawn_memo.clear()
		built_gen += 1
		built_holding = false
		_finish_origins()
		if _floor_timing:
			print("floor ready: %d ms, pass %d, %.3f ms work" % [Time.get_ticks_msec(), built_runs, built_work_ms])
			if floor_cache != null:
				floor_cache.report()
			print("floor work us (read, transform, triangles, commit): total %s, peak %s" % [_floor_us, _floor_peak])

## a mesh's faces that look up and lie near the ground: read one surface at a time and let go (kept in _faces_memo)
func _faces_one(mi: MeshInstance3D) -> Array:
	var scan := _begin_faces(mi)
	_scan_faces(scan, mi.mesh, 0)
	var got := [scan.xf, scan.cells.keys()]
	if scan.origin_serial:
		got.append(scan.mesh_id)
	_faces_memo[mi.get_instance_id()] = got
	return got

func _scan_faces(scan: FaceScan, m: Mesh, deadline: int) -> bool:
	# Each surface's own vertices, read and let go: not Mesh.get_faces(), which keeps a copy of every triangle and a
	# search tree inside the mesh for good (on a phone, 435 MB of the town's long meshes held at the first figure's
	# placing: the system's keyboard took minutes to come up over the Padrón's sheet; the user, 10 Dec 2026)
	var cutoff := deadline if _slice_floor else 0
	if scan.origin_serial != 0 and scan.lookup != null:
		var tris := scan.origin_count / 3
		if scan.source.lookup_step(scan.lookup, scan.vertices, scan.indices, scan.cells, tris, cutoff) == FloorCache.Result.PENDING:
			return false
		_origin_used[int(scan.from_site)] += 1
		_origin_tris += tris
		return true
	while scan.surface < m.get_surface_count():
		if scan.vertices.is_empty():
			if scan.local.is_empty():
				if m is ArrayMesh and (m as ArrayMesh).surface_get_primitive_type(scan.surface) != Mesh.PRIMITIVE_TRIANGLES:
					scan.surface += 1
					continue
				# The renderer must return the entire array in one call. If most of
				# the slice has gone, start large reads with a fresh budget, once.
				if (cutoff and not scan.deferred and m is ArrayMesh
						and (m as ArrayMesh).surface_get_array_len(scan.surface) >= 32768
						and Time.get_ticks_usec() >= _read_cutoff):
					scan.deferred = true
					return false
				scan.deferred = false
				var read_at := Time.get_ticks_usec() if _floor_timing else 0
				var use_sources := _mobile_sources and town == "" and floor_cache != null and not floor_cache.baking
				var arr := _floor_geometry(m, scan.surface) if use_sources else m.surface_get_arrays(scan.surface)
				if _floor_timing:
					_floor_measure(0, read_at)
				if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
					scan.surface += 1
					continue
				scan.local = arr[Mesh.ARRAY_VERTEX]
				if arr[Mesh.ARRAY_INDEX] != null:
					scan.indices = arr[Mesh.ARRAY_INDEX]
				if cutoff and Time.get_ticks_usec() >= cutoff and not scan.local.is_empty():
					return false
			var xf_at := Time.get_ticks_usec() if _floor_timing else 0
			scan.vertices = scan.xf * scan.local
			scan.local = PackedVector3Array()
			if _floor_timing:
				_floor_measure(1, xf_at)
			if floor_cache != null:
				var count := scan.vertices.size() if scan.indices.is_empty() else scan.indices.size()
				if count >= FloorCache.MIN_VERTICES and not floor_cache.baking:
					scan.lookup = FloorCache.Lookup.new()
					scan.source = floor_cache
					floor_cache.profile = _floor_timing
				elif count >= FloorCache.MIN_VERTICES:
					_bake_faces(scan, count)
					scan.offset = count
				else:
					floor_cache.scanned += count / 3
			if deadline and (cutoff or scan.lookup == null) and Time.get_ticks_usec() >= deadline and not scan.vertices.is_empty():
				return false
		var n := scan.vertices.size() if scan.indices.is_empty() else scan.indices.size()
		if scan.lookup != null:
			var state := scan.source.lookup_step(scan.lookup, scan.vertices, scan.indices, scan.cells, n / 3, cutoff)
			if state == FloorCache.Result.PENDING:
				return false
			if not scan.origin_token.is_empty():
				_origin_checked += 1
				_origin_by_source[int(scan.from_site)] += 1
				if scan.origin_token != scan.lookup.token:
					_origin_errors += 1
					push_error("floor origin: %s surface of %d vertices differs from renderer" % ["site" if scan.from_site else "obra", n])
			scan.lookup = null
			if state == FloorCache.Result.HIT:
				scan.offset = n
			else:
				scan.source.scanned += n / 3
			scan.source = null
			if deadline and Time.get_ticks_usec() >= deadline:
				return false
		while scan.offset < n:
			var end := mini(scan.offset + FACE_BATCH, n) if deadline else n
			var scan_at := Time.get_ticks_usec() if _floor_timing else 0
			_faces_cells(scan.vertices, scan.indices, scan.cells, scan.offset, end)
			if _floor_timing:
				_floor_measure(2, scan_at)
			scan.offset = end
			if deadline and Time.get_ticks_usec() >= deadline:
				return false
		scan.surface += 1
		scan.offset = 0
		scan.vertices = PackedVector3Array()
		scan.indices = PackedInt32Array()
	return true

func _bake_faces(scan: FaceScan, count: int) -> void:
	var token := FloorCache.signature(scan.vertices, scan.indices)
	var cells := {}
	_faces_cells(scan.vertices, scan.indices, cells, 0, count)
	floor_cache.keep(token, cells)
	scan.cells.merge(cells)

func _faces_cells(v: PackedVector3Array, idx: PackedInt32Array, cells: Dictionary, i: int, n: int) -> void:
	var by_idx := not idx.is_empty()
	while i + 2 < n:
		var a: Vector3 = v[idx[i]] if by_idx else v[i]
		var b: Vector3 = v[idx[i + 1]] if by_idx else v[i + 1]
		var c: Vector3 = v[idx[i + 2]] if by_idx else v[i + 2]
		i += 3
		var nrm := (b - a).cross(c - a)
		var l2 := nrm.length_squared()
		if l2 < 1e-8 or nrm.y * nrm.y < 0.81 * l2:
			continue
		var m2 := Vector2((a.x + b.x + c.x) / 3.0, (a.z + b.z + c.z) / 3.0)
		var r := (a.y + b.y + c.y) / 3.0 - height(m2)
		if r <= -0.4 or r >= 0.3:
			continue
		for ci in range(floori((minf(a.x, minf(b.x, c.x)) - 0.5) / BUILT_CELL), floori((maxf(a.x, maxf(b.x, c.x)) + 0.5) / BUILT_CELL) + 1):
			for cj in range(floori((minf(a.z, minf(b.z, c.z)) - 0.5) / BUILT_CELL), floori((maxf(a.z, maxf(b.z, c.z)) + 0.5) / BUILT_CELL) + 1):
				cells[Vector2i(ci, cj)] = true

func sunk(p: Vector2, plain := false) -> float:
	if _sk_cells == null:
		_sunk_index()
	if not plain and on_corner(p):
		return 0.0
	var list = _sk_cells.get(Vector2i(floori(p.x / SUNK_CELL), floori(p.y / SUNK_CELL)))
	if list == null:
		return 0.0
	var inside := 0.0             # how far in from the outer edge of a pavement's ribbon
	var off := 1e9                # how far out from the edge of whatever is drawn over it
	for i in (list as PackedInt32Array):
		var rel: Vector2 = p - _sk_a[i]
		var d: Vector2 = _sk_d[i]
		var t := clampf(rel.dot(d) * _sk_il[i], 0.0, 1.0)
		var dist := (rel - d * t).length()
		var o := dist - lerpf(_sk_top0[i], _sk_top1[i], t)
		if o <= 0.0:
			return 0.0
		if o < off:
			off = o
		if _sk_out[i] - dist > inside:
			inside = _sk_out[i] - dist
	if inside <= 0.0:
		return 0.0
	var k := minf(1.0, minf(off, inside) / SUNK_RAMP)
	if not plain:
		if floors_off or not _floors_ok or _slab_v.is_empty() or floors.has(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL))):
			return 0.0
		if on_deck(p):           # (a deck laid over the pavement's sheet -- Pretil's strip by the mural, 5 Dec 2026 --: foot() stands people on it)
			return 0.0
		k = minf(k, _slab_clear(p))
	return -PAVEMENT_DOWN * k

## slow full scan, for setup only. Returns {p: point on the road, u: unit direction, seg}
## (29 Nov 2026, the loading.) It used to go through all 3600-odd stretches of street every time, and some hand-built
## places ask it every two metres along their fences. It now looks in the cells of _seg_grid round `p`, a ring at a
## time, until no stretch further out could be nearer, and between stretches as near as each other it keeps the one
## that comes first in `segs`: exactly the answer the full search gave (_nearest_road_scan, kept, which the test
## `cerca` compares it with).
const RING_MAX := 25             # rings of cells looked at before falling back to the full search (25 x 40 m: a kilometre)
var _seg_index := {}             # Seg -> its place in segs
var _seg_lo := Vector2i.ZERO     # the corners of _seg_grid, in cells
var _seg_hi := Vector2i.ZERO

func nearest_road(p: Vector2, any_road := false) -> Dictionary:
	if _seg_index.size() != segs.size():
		_seg_index.clear()
		for i in range(segs.size()):
			_seg_index[segs[i]] = i
		var first := true
		for k: Vector2i in _seg_grid:
			_seg_lo = k if first else Vector2i(mini(_seg_lo.x, k.x), mini(_seg_lo.y, k.y))
			_seg_hi = k if first else Vector2i(maxi(_seg_hi.x, k.x), maxi(_seg_hi.y, k.y))
			first = false
	var best: Seg = null
	var bd := 1e12
	var bi := 1 << 30
	var bp := Vector2.ZERO
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	var last := maxi(maxi(cx - _seg_lo.x, _seg_hi.x - cx), maxi(cz - _seg_lo.y, _seg_hi.y - cz))
	var r := 0
	while r <= last:
		if r > RING_MAX:                          # (far out of the town, or nothing open near: the full search, as before)
			return _nearest_road_scan(p, any_road)
		var ring: Array = [Vector2i(cx, cz)] if r == 0 else []
		for i in range(-r, r + 1):                # (only the ring's own cells: its top and bottom rows, then its sides)
			if r > 0:
				ring.append(Vector2i(cx + i, cz - r)); ring.append(Vector2i(cx + i, cz + r))
		for j in range(-r + 1, r):
			ring.append(Vector2i(cx - r, cz + j)); ring.append(Vector2i(cx + r, cz + j))
		for k in ring:
			var list = _seg_grid.get(k)
			if list == null:
				continue
			for s: Seg in list:
				if any_road:
					if s.road["h"] == "motorway":
						continue
				elif not drivable(s):
					continue
				var q := seg_point(s, p)
				var d := q.distance_squared_to(p)
				if d < bd or (d == bd and _seg_index[s] < bi):
					bd = d; best = s; bp = q; bi = _seg_index[s]
		var reach := r * CELL - 0.01              # (every stretch not looked at yet is further than this)
		if best != null and reach > 0.0 and bd < reach * reach:
			break
		r += 1
	if best == null:
		return _nearest_road_scan(p, any_road)
	return {"p": bp, "u": (best.b - best.a).normalized(), "seg": best}

## the full search, as it always was
func _nearest_road_scan(p: Vector2, any_road := false) -> Dictionary:
	var best: Seg = null
	var bd := 1e12
	var bp := Vector2.ZERO
	for s: Seg in segs:
		if any_road:
			if s.road["h"] == "motorway":
				continue
		elif not drivable(s):
			continue
		var q := seg_point(s, p)
		var d := q.distance_squared_to(p)
		if d < bd:
			bd = d; best = s; bp = q
	return {"p": bp, "u": (best.b - best.a).normalized(), "seg": best}

## Ground a hand-built place takes at the edge of a street, where people would walk: a bar's terrace on the
## carriageway (tinf_trece.gd, Pretil and the user's «Ponlas», 3 Dec 2026). Polygons on the map. Strolling neighbours,
## dogs and customers bend their line round it and keep WALK_CLEAR off it (walk_line); a car getting by something in
## its lane does not swerve into it (traffic.gd). One place, one call (keep_walk_clear); a second call with the same
## polygon -- the town built again -- adds nothing.
var sin_paso: Array = []
const WALK_CLEAR := 0.5
const WALK_WALL := 0.6                # (walk_line, on a stretch with ground of sin_paso: this far off the fronts)

func keep_walk_clear(poly: PackedVector2Array) -> void:
	for q in sin_paso:
		if q == poly:
			return
	sin_paso.append(poly)

## the ground of sin_paso along the stretch from -> to, on the side `sg` of its middle (+1: Vector2(-u.y, u.x)), whose
## nearest edge comes within `reach` of the middle: [along from, along to, that edge], in metres from `from`
func paso_cuts(from: Vector2, to: Vector2, sg: float, reach: float) -> Array:
	var out: Array = []
	if sin_paso.is_empty():
		return out
	var d := to - from
	var length := d.length()
	if length < 0.01:
		return out
	var u := d / length
	var perp := Vector2(-u.y, u.x) * sg
	for poly: PackedVector2Array in sin_paso:
		var ta := INF
		var tb := -INF
		var qa := INF
		var qb := -INF
		for v in poly:
			var r := v - from
			ta = minf(ta, r.dot(u))
			tb = maxf(tb, r.dot(u))
			qa = minf(qa, r.dot(perp))
			qb = maxf(qb, r.dot(perp))
		if tb < -2.0 or ta > length + 2.0 or qb <= 0.0 or qa >= reach:
			continue
		out.append([ta, tb, qa])
	return out

## a walker's line along the stretch from -> to, `off` metres to one side of its middle (less than 0: the other side),
## cut `inset` short of each end: the two ends, or more points where it bends round ground of sin_paso
func walk_line(from: Vector2, to: Vector2, off: float, inset: float) -> Array:
	var d := to - from
	var length := maxf(d.length(), 0.01)
	var u := d / length
	var perp := Vector2(-u.y, u.x)
	var sg := 1.0 if off >= 0.0 else -1.0
	var cuts := paso_cuts(from, to, sg, absf(off) + WALK_CLEAR)
	if cuts.is_empty():
		return [from + u * inset + perp * off, to - u * inset + perp * off]
	# (on such a stretch the line also keeps WALK_WALL off the fronts all along it: the nodes' room is not the room
	# between them -- by the churros bar the line ran 0.15 m off house 13, and a neighbour stuck there never got by)
	var base := absf(off)
	var wt := inset
	while wt <= length - inset:
		var r := room_at(from + u * wt + perp * off)
		if r < WALK_WALL:
			base = minf(base, absf(off) - (WALK_WALL - r))
		wt += 1.0
	base = maxf(0.3, base)
	var ts: Array = [inset, length - inset]
	for c in cuts:
		for t: float in [c[0] - 2.0, c[0] - WALK_CLEAR, c[1] + WALK_CLEAR, c[1] + 2.0]:
			if t > inset and t < length - inset:
				ts.append(t)
	ts.sort()
	var pts: Array = []
	for tt: float in ts:
		var o := base
		for c in cuts:
			if tt >= c[0] - WALK_CLEAR - 0.01 and tt <= c[1] + WALK_CLEAR + 0.01:
				o = minf(o, maxf(0.3, c[2] - WALK_CLEAR))
		pts.append(from + u * tt + perp * o * sg)
	return pts

## a spot out of the ground of sin_paso (and WALK_CLEAR off it): `p` itself, or moved towards `toward` until it is
func off_paso(p: Vector2, toward: Vector2) -> Vector2:
	if sin_paso.is_empty():
		return p
	var dir := toward - p
	if dir.length() < 0.01:
		return p
	dir = dir.normalized()
	var q := p
	for k in range(60):
		var inside := false
		for poly: PackedVector2Array in sin_paso:
			if Geometry2D.is_point_in_polygon(q, poly):
				inside = true
				break
			for i in range(poly.size()):
				if Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % poly.size()]).distance_to(q) < WALK_CLEAR:
					inside = true
					break
			if inside:
				break
		if not inside:
			return q
		q += dir * 0.25
	return q

## how far from the centre line something can stand/park at this road spot without touching a building
func side_room(r: Dictionary) -> float:
	return room_at(r["p"])

## distance from any point to the nearest building wall (capped at 30 m)
func room_at(p: Vector2) -> float:
	if _wall_grid.is_empty():
		for ring in outlines:
			for i in range(ring.size()):
				var a: Vector2 = ring[i]
				var b: Vector2 = ring[(i + 1) % ring.size()]
				_grid_add(_wall_grid, a.min(b), a.max(b), [a, b])
	var best := 30.0
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	# Each wall is indexed in every cell its bounds touch. Look here first.
	# A wall closer than best must then touch a cell within best on both axes.
	# Leave a centimetre at the boundaries for the segment's float projection.
	var x := p.x - cx * CELL
	var z := p.y - cz * CELL
	for ax in [0, -1, 1]:
		if (ax == -1 and x > best + 0.01) or (ax == 1 and CELL - x > best + 0.01):
			continue
		for az in [0, -1, 1]:
			if (az == -1 and z > best + 0.01) or (az == 1 and CELL - z > best + 0.01):
				continue
			var list = _wall_grid.get(Vector2i(cx + ax, cz + az))
			if list == null:
				continue
			for e in list:
				best = minf(best, Geometry2D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p))
	return best

func poi(name_part: String) -> Vector2:
	for q in pois:
		if String(q["n"]).contains(name_part):
			return Vector2(q["x"], q["z"])
	return Vector2.ZERO

## the places of a kind the map has ("fuel", "townhall", "place_of_worship"...), where each is; none: an empty list
func pois_of(kind: String) -> Array:
	var out: Array = []
	for q in pois:
		if String(q.get("t", "")) == kind:
			out.append(Vector2(q["x"], q["z"]))
	return out

# ---------------- GPS: one Dijkstra from the target, then follow pointers ----------------
func _nearest_node(p: Vector2, need_reach: bool) -> int:
	var best := -1
	var bd := 1e12
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	for ring in range(1, 8):
		for ax in range(-ring, ring + 1):
			for az in range(-ring, ring + 1):
				var l = _node_grid.get(Vector2i(cx + ax, cz + az))
				if l == null:
					continue
				for i: int in l:
					if need_reach and _dist[i] == INF:
						continue
					var d: float = nodes[i].distance_squared_to(p)
					if d < bd:
						bd = d; best = i
		if best >= 0:
			break
	return best

func set_route_target(p: Vector2) -> void:
	if route_active and route_target.distance_squared_to(p) < 0.01:
		return
	route_target = p
	route_active = true
	_dist.fill(INF)
	_next.fill(-1)
	var src := _nearest_node(p, false)
	if src < 0:
		return
	_dist[src] = 0.0
	var heap := [[0.0, src]]
	while not heap.is_empty():
		# pop
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var m := i
				if l < heap.size() and heap[l][0] < heap[m][0]: m = l
				if r < heap.size() and heap[r][0] < heap[m][0]: m = r
				if m == i:
					break
				var tmp = heap[m]; heap[m] = heap[i]; heap[i] = tmp
				i = m
		var d: float = top[0]
		var u: int = top[1]
		if d > _dist[u]:
			continue
		var a: Array = _adj[u]
		for k in range(0, a.size(), 2):
			var v: int = a[k]
			var nd: float = d + a[k + 1]
			if nd < _dist[v]:
				_dist[v] = nd
				_next[v] = u
				heap.append([nd, v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if heap[par][0] <= heap[j][0]:
						break
					var t2 = heap[par]; heap[par] = heap[j]; heap[j] = t2
					j = par

func clear_route() -> void:
	route_active = false
	route_pts = PackedVector2Array()

func update_route(p: Vector2) -> void:
	route_pts = PackedVector2Array()
	if not route_active:
		return
	# Start from the street we are standing on, and from whichever END of it is really on the way.
	# (Starting from the nearest node pointed the arrow backwards, or down a parallel street.)
	var n := -1
	var best := 30.0
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			if s.road["k"] == 2 or _dist[s.na] == INF or _dist[s.nb] == INF:
				continue
			var d := seg_point(s, p).distance_to(p)
			if d < best:
				best = d
				n = s.na if p.distance_to(s.a) + _dist[s.na] <= p.distance_to(s.b) + _dist[s.nb] else s.nb
	if n < 0:
		n = _nearest_node(p, true)
	var guard := 0
	while n >= 0 and guard < 800:
		route_pts.append(nodes[n])
		n = _next[n]
		guard += 1
	route_pts.append(route_target)

# ---------------- extras for street furniture and the police ----------------
## how many streets meet at a node (>= 3 is a junction)
func degree(node: int) -> int:
	return _adj[node].size() / 2

## Check every node within the radius, including the other side of a grid boundary.
## The nearest node alone may be a bend just before the crossing.
func near_junction(p: Vector2, radius: float) -> bool:
	for x in range(_cell(p.x - radius), _cell(p.x + radius) + 1):
		for z in range(_cell(p.y - radius), _cell(p.y + radius) + 1):
			var cell = _node_grid.get(Vector2i(x, z))
			if cell != null:
				for i: int in cell:
					if degree(i) >= 3 and p.distance_squared_to(nodes[i]) <= radius * radius:
						return true
	return false

## a random road node between rmin and rmax metres from p, or null
func random_node_near(p: Vector2, rmin: float, rmax: float):
	var found: Array = []
	var reach := int(ceil(rmax / CELL))
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	for ax in range(-reach, reach + 1):
		for az in range(-reach, reach + 1):
			var l = _node_grid.get(Vector2i(cx + ax, cz + az))
			if l == null:
				continue
			for i: int in l:
				var d: float = nodes[i].distance_to(p)
				if d >= rmin and d <= rmax and float(clr[i]) > 2.6:
					found.append(nodes[i])
	return found.pick_random() if not found.is_empty() else null

## shortest street route between two points (A*), as a list of points ending at `to`
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var a := _nearest_node(from, false)
	var b := _nearest_node(to, false)
	if a < 0 or b < 0:
		out.append(to)
		return out
	var ids := node_path(a,b)
	for i in range(1,ids.size()):
		out.append(nodes[ids[i]])
	out.append(to)
	return out

## The same A* by distance, optionally restricted to streets a vehicle can take.
func node_path(a: int,b: int,allowed := Callable()) -> Array:
	var restricted := allowed.is_valid()
	var goal: Vector2 = nodes[b]
	var g := {a: 0.0}
	var came := {}
	var heap := [[nodes[a].distance_to(goal), a]]
	var guard := 0
	while not heap.is_empty() and guard < 6000:
		guard += 1
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var m := i
				if l < heap.size() and heap[l][0] < heap[m][0]: m = l
				if r < heap.size() and heap[r][0] < heap[m][0]: m = r
				if m == i:
					break
				var tmp = heap[m]; heap[m] = heap[i]; heap[i] = tmp
				i = m
		var u: int = top[1]
		if u == b:
			break
		var gu: float = g[u]
		var adj: Array = _adj[u]
		for k in range(0, adj.size(), 2):
			var v: int = adj[k]
			var nd: float = gu + adj[k + 1]
			if not g.has(v) or nd < g[v]:
				if restricted and not allowed.call(u,v):
					continue
				g[v] = nd
				came[v] = u
				heap.append([nd + nodes[v].distance_to(goal), v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if heap[par][0] <= heap[j][0]:
						break
					var t2 = heap[par]; heap[par] = heap[j]; heap[j] = t2
					j = par
	var chain: Array = []
	var n := b
	while came.has(n) and chain.size() < 800:
		chain.append(n)
		n = came[n]
	if n != a:
		return []
	chain.append(a)
	chain.reverse()
	return chain

## the road nodes one street-segment away from this one
func neighbours(node: int) -> Array:
	var out: Array = []
	var a: Array = _adj[node]
	for k in range(0, a.size(), 2):
		out.append(a[k])
	return out

func seg_between(a: int, b: int) -> Seg:
	return _seg_of.get(Vector2i(mini(a, b), maxi(a, b)))

## A one-way street of the map's source (OpenStreetMap; the bake's "ow"): may it be driven from node a to node b? Only in
## the order of its points. Any other stretch (two-way, a footpath, no stretch at all): yes.
func one_way_says(a: int, b: int) -> int:
	var fixed: int = _ow_fix.get(Vector2i(a, b), 0)
	if fixed != 0:
		return fixed
	var s = seg_between(a, b)
	if s == null or int(s.road.get("ow", 0)) == 0 or int(s.road["k"]) != 0:
		return 0                                     # (it says nothing)
	return 1 if s.na == a else -1

func nearest_node(p: Vector2) -> int:
	return _nearest_node(p, false)

## half-width of the asphalt actually drawn on this stretch (narrower where the facades close in)
## (Camuñas) half the lane of setts of a street paved in setts and brick, where the fronts are `room` from its middle:
## four metres of it where there is room (the Calle Imperial, between its bollards), and never less than three
func cam_paved_lane(room: float) -> float:
	return clampf(room - 1.5, 1.5, 2.1)

func fitted_hw(s: Seg) -> float:
	if s.road["k"] != 0:
		return s.hw
	if town != "" and int(s.road.get("paved", 0)) == 3:      # (Camuñas: a street paved in setts, the lane between its two rows of bollards, camunas_empedrado.gd)
		return cam_paved_lane(minf(float(clr[s.na]), float(clr[s.nb])))
	return minf(s.hw, maxf(1.8, minf(float(clr[s.na]), float(clr[s.nb])) - 0.5))

## Street signs show the real names. (The game is called Matritellus; the town in it is Madridejos.)
## If a name ever needs a stand-in, add it here: {"Real name": "Name shown"}.
## The town's patroness (and everything named after her) is "Valdeacero" in the game.
const PLACE_NAMES := {"Valdehierro": "Valdeacero"}
func fictional(name: String) -> String:
	for real in PLACE_NAMES:
		name = name.replace(real, PLACE_NAMES[real])
	return name

## a spot at the cooperative: s metres north along the avenue from its south corner, d metres in from the centre of the avenue
func coop_point(s: float, d: float) -> Vector2:
	if coop.is_empty():
		return poi("Labradores")
	var u := Vector2(coop["u"][0], coop["u"][1])
	return Vector2(coop["o"][0], coop["o"][1]) + u * s + Vector2(-u.y, u.x) * d
