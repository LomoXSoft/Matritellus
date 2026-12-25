extends Node3D
## Travelling between towns (the user, 11 Dec 2026: «un pueblo al que viajar dentro de Matritellus», «Diversas puertas
## que iríamos poniendo (A4 sería una) y desde la estación»; one town loaded at a time, a full load on each trip:
## «ya rebajaremos las cargas en el futuro con Optimización»; «De momento solo paseo»).
##
## cambia(): the other town in the place of this one, inside the game as it runs. The map is read again
## (MapData.load_town), what the scripts keep of a town between games is put away, and the game's scene is built anew,
## with its usual loading board. What the trip carries across is in MapData.viaje, which the new game reads once its
## town is built (game.gd _boot_done -> resume()).
##
## The game's own node of this (G.viaje) is the rest:
##   - the gates on the road, with the look of the zones' (zonas.gd): «CAMUÑAS» on Madridejos's Autovía del Sur going
##     south, «MADRIDEJOS» on Camuñas's stretch of it going north. Driven or walked through, or the button before one.
##   - the bus: Madridejos's ticket window sells Camuñas (autobuses.gd asks here), and the bus sets you down at the
##     shelter by the crossroads (camunas_paradas.gd); at any of Camuñas's three shelters the button takes it back,
##     if the game's station is open (restored in the story, always in the Modo Golismeo).
##   - the save. A game has ONE save, Madridejos's, and it says which town you are in ("town", "at", "car"). In a town
##     to travel to there is only walking about, so the game there runs as the Modo Golismeo does whatever the save is,
##     and the save is never made again from what the town has: it is the one the trip came with (`base`), word for
##     word, with only the money, the clock and the day as they are now (ALLOW) and where you stand. Back in Madridejos
##     the game is loaded from it as from the title: the story at the start of the mission it was on.
##   - so a trip is refused in the middle of a mission (blocked(): the step is not the one the save holds), as it is
##     with the police after you, in a job against the clock and the rest of what shuts a zone's gate.

const ZonasS = preload("res://scripts/zonas.gd")
const CarS = preload("res://scripts/car.gd")
const Creator = preload("res://scripts/creator.gd")
const Paradas = preload("res://scripts/camunas_paradas.gd")
const BusEscena = preload("res://scripts/bus_escena.gd")
const Salida = preload("res://scripts/salida_android.gd")
const ViajeMapa = preload("res://scripts/viaje_mapa.gd")
const SaveStore = preload("res://scripts/guardado_seguro.gd")

const FARE := 3                       # euros to another town (mine: the town bus is 2; the user gave no price)
const TOWNS := ["camunas"]            # the towns to travel to ("" is Madridejos)
const ALLOW := ["money", "clock", "weekday", "day_n"]      # what a visit may change in the save
## ...and, in a story's game, these of its stats: what was bought here (the wardrobe), the hidden saffron found here, and
## the errand that travels with you (careta.gd: every key of its own begins with ALLOW_PRE); and the mask you have on
const ALLOW_STATS := ["armario", "ropa_comprada", "saffron_hidden", "lluvia", "lluvia_mañana"]      # (and the day's weather)
const ALLOW_PRE := "careta_"
const MASK := 33                      # creator.gd OPTIONS: the mask (careta.gd's stall sells them)
const HOME := "madridejos"            # how the save says Madridejos (a save with no town is of wherever it was made)
const TALL := 6.2
const BOARD := 1.3
const NEAR_FOOT := 5.0
const NEAR_CAR := 9.0
const NEAR_STOP := 1.5                 # a shelter's bus: this near where you wait for it, under the edge of its roof (its bench, a step in, is free to sit on)
const SLOW := 3.0
## in: the town it stands in; to: where it takes you; p, out: about where, and the way you go through it (it is set on
## the nearest road, across it); arrive, way: about where the other town's gate leaves you, and the way you face
const GATES := [
	{"in": "", "to": "camunas", "p": Vector2(750, 1643), "out": Vector2(-0.503, 0.864), "words": "CAMUÑAS",
		"arrive": Vector2(-1150, 496), "way": Vector2(0.640, 0.768)},
	{"in": "camunas", "to": "", "p": Vector2(-1190, 417), "out": Vector2(-0.621, -0.784), "words": "MADRIDEJOS",
		"arrive": Vector2(724, 1722), "way": Vector2(0.575, -0.818)},
]

var G
var gates: Array = []                 # {def, p, out, post, node, wall, was}
var base := {}                        # a visit: the save it came with
var path := ""                        # ...and its file
var car_ref = null                    # the car you came in
var going := false                    # a trip under way: the screen going black
var written := false                  # ...and its save written: nothing saves over it while this town goes (save(), game.gd _save)
var _ticket := {}                     # price and original trip count until the destination is committed
var arrived := ""                     # how the last arrival here was ("bus", "car", "foot", "load"; the self-test)
var _trip := {}
static var wrote := {}               # the save as the last trip left it (the self-test: it outlives the scene)
var _spin := 0.0
var _said := -99.0                    # when a gate last said why you may not go
var _here = null
var _stop = null
var _zb                               # a zones' engine of nothing, to ask what shuts a gate where there are no zones
var _curtain: ShaderMaterial
var _steel: StandardMaterial3D
var _board: StandardMaterial3D
var _diamond: StandardMaterial3D

# ---------------- a trip that kills the game ----------------
## A phone short of memory may die reading the other town. The save says by then that the game is there, so every
## start after it would read that town again, and die again. So (Sistemas's conditions, 13 Dec 2026): the town a trip
## goes to is written down while it is read and first drawn (MARK, as the safe start's own mark: settings.gd); a start
## that finds it knows the last one died on the way there (`died`, and FALLOS counts them for this version of the
## game), and a save that says that town then goes on in Madridejos, as a save of a town this copy does not bring
## does: written again without the town, and told why (takes()). Only that: a death anywhere else changes nothing here.
const MARK := "viaje_en_curso.txt"
const FALLOS := "viaje_fallos.json"
const MARK_AFTER := 12.0              # seconds of the town drawn before its mark goes (game.gd BOOT_SAFE_AFTER)
static var mark_test := ""            # the self-test's own files ("user://selftest_viaje_"); without it a test leaves no mark
static var died := "?"                # the town the last start died reading ("" none; "?" not looked at yet)

static func _marks() -> String:
	return mark_test if Settings.testing else "user://"

## `town` is being gone to ("" takes the mark away: the town is up, or the trip is home)
static func mark(town: String) -> void:
	var dir := _marks()
	if dir == "":
		return
	if town == "":
		if FileAccess.file_exists(dir + MARK):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + MARK))
		return
	var f := FileAccess.open(dir + MARK, FileAccess.WRITE)
	if f != null:
		f.store_string(town)

static func unmark() -> void:
	mark("")

## What watches over a trip's mark while the town is read: the game's own node of this is not there yet (game.gd makes
## it with the town's actors), so a node of the window's own, put there when the trip begins and left there. The window
## closed by hand is no death; nor is a phone's game put away (a swipe off the recent ones comes after that, a kill for
## want of memory in the middle of the game does not): the mark is lifted while it is away, and put back on return.
## On a phone the notice of being put away may not come in time, the game busy reading the town (seen on the RMX5051,
## 13 Dec 2026): there the start after asks Android how the last one ended (salida_android.gd, look_died()).
class Guard extends Node:
	var held := ""
	func _notification(what: int) -> void:
		if what == NOTIFICATION_WM_CLOSE_REQUEST:
			held = ""
			_lift()
		elif what == NOTIFICATION_APPLICATION_PAUSED:
			held = _lift()
		elif what == NOTIFICATION_APPLICATION_RESUMED and held != "":
			_put(held)
			held = ""
	func _lift() -> String:
		var V = load("res://scripts/viaje.gd")
		var dir: String = V._marks()
		var was := ""
		if dir != "" and FileAccess.file_exists(dir + V.MARK):
			was = FileAccess.get_file_as_string(dir + V.MARK).strip_edges()
		V.unmark()
		return was
	func _put(town: String) -> void:
		load("res://scripts/viaje.gd").mark(town)

static func _guard(tree: SceneTree) -> void:
	if tree.root.get_node_or_null("ViajeGuard") == null:
		var gd := Guard.new()
		gd.name = "ViajeGuard"
		tree.root.add_child(gd)

static func _version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", ""))

static func _fails() -> Dictionary:
	var dir := _marks()
	if dir == "" or not FileAccess.file_exists(dir + FALLOS):
		return {}
	var got = JSON.parse_string(FileAccess.get_file_as_string(dir + FALLOS))
	if got is Dictionary:
		return got
	return {}

## how many starts died reading `town`, in this version of the game
static func fails(town: String) -> int:
	var e = _fails().get(town)
	if e is Dictionary and String((e as Dictionary).get("v", "")) == _version():
		return int((e as Dictionary).get("n", 0))
	return 0

## once a start, before any trip of its own: did the last one die on its way to a town?
static func look_died() -> void:
	if died != "?":
		return
	died = ""
	var dir := _marks()
	if dir == "" or not FileAccess.file_exists(dir + MARK):
		return
	var t := FileAccess.get_file_as_string(dir + MARK).strip_edges()
	var since := int(FileAccess.get_modified_time(dir + MARK)) * 1000 - 3000      # (when the trip began, a little before)
	unmark()
	if not TOWNS.has(t):
		return
	if Salida.away(Salida.last(), since):        # (a phone's game put away while it read the town, and closed there by
		return                                   # Android or by the player: the guard's notice does not always come)
	died = t
	var all := _fails()
	all[t] = {"n": fails(t) + 1, "v": _version()}
	var f := FileAccess.open(dir + FALLOS, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(all))

func _tell(key: String) -> void:
	if G != null and is_instance_valid(G) and G.hud != null:
		G.hud.toast(Loc.t(key), 10.0)

static func has_town(t: String) -> bool:
	return t == "" or (TOWNS.has(t) and FileAccess.file_exists("res://data/%s/map.json" % t))

func is_town(id: String) -> bool:
	return TOWNS.has(id)

func visiting() -> bool:
	return not base.is_empty()

## the car that is yours in a town to travel to: the one you came in or, failing that (the bus), the one the town
## leaves by where its game begins (pueblo.gd). An arrest seats you in it (game.gd busted), a rescue brings it round
func own_car():
	if car_ref != null and is_instance_valid(car_ref):
		return car_ref
	return G.paca_car

## After a rescue there (rescate.gd, the user, 12 Dec 2026: at the foot of the Reloj «con tu coche en la calle»): your
## car, mended, by the kerb of the street where the town leaves a car (pueblo.gd home: never on its setts), on the
## side you stand on, a few metres along if another is there. And the camera where it has room: a step from the clock's
## door, with the tower at your back, it would sit on your head (as on arriving: _stand)
func bring_car() -> void:
	if G.player != null and G.in_car == null:
		_stand(G.player.p, G.player.h)
	var c = own_car()
	if c == null or not is_instance_valid(c) or not (G._start is Dictionary) or not (G._start as Dictionary).has("seg"):
		return
	var st: Dictionary = G._start
	var u: Vector2 = st["u"]
	var mid: Vector2 = st["p"]
	var k := Vector2(-u.y, u.x) * (1.0 if ((G.player.p as Vector2) - mid).dot(Vector2(-u.y, u.x)) >= 0.0 else -1.0)
	var at: Vector2 = mid + k * maxf(0.0, float(st["seg"].hw) - 1.7)
	for along: float in [0.0, 8.0, -8.0, 14.0, -14.0, 20.0, -20.0]:
		var q: Vector2 = at + u * along
		if not G.cars.any(func(o): return o != c and is_instance_valid(o) and (o.p as Vector2).distance_to(q) < 3.2):
			at = q
			break
	c.repair()
	c.place(at, atan2(u.x, u.y))
	c.park()

func setup(game) -> void:
	G = game
	look_died()
	_curtain = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = ZonasS.CURTAIN_SHADER
	_curtain.shader = sh
	_steel = StandardMaterial3D.new()
	_steel.albedo_color = Color(0.2, 0.22, 0.25)
	_steel.roughness = 0.6
	_steel.metallic = 0.3
	_board = StandardMaterial3D.new()
	_board.albedo_color = Color(0.06, 0.07, 0.09)
	_board.roughness = 0.8
	_diamond = StandardMaterial3D.new()
	_diamond.albedo_color = Color(ZonasS.CYAN, 0.85)
	_diamond.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_diamond.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_diamond.cull_mode = BaseMaterial3D.CULL_DISABLED
	for def in GATES:
		if String(def["in"]) == MapData.town and has_town(String(def["to"])):
			var g := _gate(def)
			if not g.is_empty():
				gates.append(g)

func _exit_tree() -> void:
	if _zb != null and is_instance_valid(_zb):
		_zb.free()
	_zb = null

## the Autovía's carriageway that goes `way`, nearest a spot: [the point on its middle, the way it runs, half its
## asphalt]; [] if none within 60 m (MapData.nearest_road leaves the motorway out: the town's traffic keeps off it)
func _on_road(near: Vector2, way: Vector2) -> Array:
	var best := 3600.0
	var out: Array = []
	for s in MapData.segs:
		if String(s.road["h"]) != "motorway":
			continue
		var u: Vector2 = ((s.b - s.a) as Vector2).normalized()
		if u.dot(way) < 0.5:
			continue
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(near, s.a, s.b)
		var d: float = q.distance_squared_to(near)
		if d < best:
			best = d
			out = [q, u, float(s.hw)]
	return out

## A gate across the road, of the zones' look (zonas.gd _gate): two posts, the board with the town's name on both
## faces, the curtain, the diamond; as wide as the road it stands on
func _gate(def: Dictionary) -> Dictionary:
	var rd: Array = _on_road(def["p"], def["out"])
	if rd.is_empty():
		return {}
	var p: Vector2 = rd[0]
	var out: Vector2 = rd[1]
	var post: float = float(rd[2]) + 1.2
	var root := Node3D.new()
	root.name = "viaje_" + (String(def["to"]) if String(def["to"]) != "" else HOME)
	var zf := Vector3(-out.x, 0.0, -out.y)                 # its face looks back at who comes to it
	var xf := Vector3.UP.cross(zf)
	root.transform = Transform3D(Basis(xf, Vector3.UP, zf), Vector3(p.x, MapData.height(p), p.y))
	add_child(root)
	for sx: float in [-1.0, 1.0]:
		var pm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.7, TALL + 0.6, 0.7)
		pm.mesh = bm
		pm.material_override = _steel
		pm.position = Vector3(sx * post, (TALL + 0.6) / 2.0 - 0.6, 0.0)
		root.add_child(pm)
	var board := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(post * 2.0 + 1.2, BOARD, 0.5)
	board.mesh = bb
	board.material_override = _board
	board.position = Vector3(0.0, TALL - BOARD / 2.0, 0.0)
	root.add_child(board)
	for face: float in [1.0, -1.0]:
		var l := Label3D.new()
		l.text = String(def["words"])
		l.font_size = 150
		l.pixel_size = 0.0062
		l.outline_size = 18
		l.modulate = ZonasS.CYAN
		l.outline_modulate = Color(0.02, 0.1, 0.16)
		l.shaded = false
		l.double_sided = false
		l.position = Vector3(0.0, TALL - BOARD / 2.0, face * 0.26)
		l.rotation.y = 0.0 if face > 0.0 else PI
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(l)
	var cur := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(post * 2.0 - 0.7, TALL - BOARD)
	cur.mesh = qm
	cur.material_override = _curtain
	cur.position = Vector3(0.0, (TALL - BOARD) / 2.0, 0.0)
	cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cur)
	var dia := MeshInstance3D.new()
	dia.name = "diamond"
	var prism := PrismMesh.new()
	prism.size = Vector3(0.9, 0.7, 0.18)
	dia.mesh = prism
	dia.material_override = _diamond
	dia.position = Vector3(0.0, 2.6, 0.0)
	dia.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var low := MeshInstance3D.new()
	low.mesh = prism
	low.material_override = _diamond
	low.position = Vector3(0.0, -0.7, 0.0)
	low.rotation.z = PI
	low.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dia.add_child(low)
	root.add_child(dia)
	# Its posts are solid; its curtain never is. A zone's is a wall while you may not cross, but this one stands across
	# the Autovía, where a car comes at full speed in the middle of a mission (the user, 6 Dec 2026, of the cemetery's:
	# «puedes estropear el coche al estamparte con la puerta»): gone through when you may not, it only says why
	var body := StaticBody3D.new()
	root.add_child(body)
	for b in [[Vector3(-post, TALL / 2.0, 0.0), Vector3(0.7, TALL + 1.0, 0.7)], [Vector3(post, TALL / 2.0, 0.0), Vector3(0.7, TALL + 1.0, 0.7)]]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = b[1]
		cs.shape = bs
		cs.position = b[0]
		body.add_child(cs)
	return {"def": def, "p": p, "out": out, "post": post, "node": root, "was": 0.0}

# ---------------- may you go ----------------
## why not just now ("" if you may): what shuts a zone's gate (the police, a job against the clock, the phone...), a
## side mission, two players, and the middle of a mission -- the save holds its start, and a trip is a save and a load
func blocked() -> String:
	if going:
		return "t_zona_no"
	if bool(G.get("coop")) or (G.get("side") != null and not _errand()):      # (one errand travels: careta.gd, Maruja to see the Pecados)
		return "t_zona_no"
	var zn = G.get("zonas")
	if zn == null:
		if _zb == null:
			_zb = ZonasS.new()
			_zb.G = G
		zn = _zb
	var why: String = zn._blocked()
	if why != "":
		return why
	if MapData.town == "" and not bool(G.chavisca) and int(G.si) != int(G.save_si):
		return "t_viaje_mision"
	return ""

## the errand that goes from town to town with you (careta.gd), or null
func careta():
	var c = G.get("careta")
	return c if c != null and c.unlocked() else null

func _errand() -> bool:
	var c = careta()
	var sd = G.get("side")
	return c != null and sd != null and String(sd.get("id", "")) == "careta" and bool(c.travels())

## a story's game on a visit (it runs as the Modo Golismeo: what it may do that the Modo Golismeo may not asks this)
func story_visit() -> bool:
	return visiting() and not bool(base.get("chavisca", false))

## what the bus to another town costs you now: two tickets with somebody of an errand's beside you
func fare() -> int:
	var c = careta()
	return FARE * (2 if c != null and not (c.companion() as Dictionary).is_empty() else 1)

## where this town is left from: its gate on the road (in a car, or with no bus), or where its bus is taken; null if neither
func way_out(by_car: bool):
	if not by_car:
		if MapData.town == "":
			var es = G.world.get("estacion") if G.world != null else null
			if es != null and es.get("door") != null and (G.stats as Dictionary).has("estacion"):
				return es.door
		elif bus_back():
			var best = null
			for st in Paradas.stops:
				if best == null or (st["p"] as Vector2).distance_to(G.player.p) < (best as Vector2).distance_to(G.player.p):
					best = st["p"]
			if best != null:
				return best
	for g in gates:
		return g["p"]
	return null

## (the trip over, you where it leaves you) whoever the errand has with you, there too
func _with() -> void:
	var c = careta()
	if c != null:
		c.landed()

## the bus to another town is sold (autobuses.gd: Madridejos's ticket window)
func can_go(town: String) -> bool:
	return is_town(town) and has_town(town) and MapData.town != town and not bool(G.get("coop"))

## where the bus from another town sets you down in Madridejos: before the station's door, your back to it
func bus_spot() -> Array:
	var bay: Array = G.autobuses.arrival() if G.get("autobuses") != null and G.autobuses != null else []      # (on its platform, where you wait for one: autobuses.gd)
	if bay.size() == 2 and MapData.room_at(bay[0]) > 0.3:
		return bay
	var es = G.world.get("estacion") if G.world != null else null
	if es == null or es.get("door") == null:
		return []
	var d: Vector2 = es.door
	var mid := Vector2.ZERO
	var ring: Array = es.body_ring() if es.has_method("body_ring") else []
	for c in ring:
		mid += c as Vector2
	var away: Vector2 = (d - mid / float(ring.size())).normalized() if not ring.is_empty() else Vector2(0, 1)
	return [d + away * 1.2, atan2(away.x, away.y)]

## what the slate says on a story game's visit (game.gd _obj_free)
func obj() -> String:
	var c = careta()
	if c != null and String(c.obj()) != "":      # (the errand that came with you: careta.gd)
		return String(c.obj())
	return "obj_chavisca" if bool(base.get("chavisca", false)) else "obj_visita_" + MapData.town

## the bus back from this town runs: the game's station is open
func bus_back() -> bool:
	if MapData.town == "":
		return false
	if visiting():
		return bool(base.get("chavisca", false)) or (base.get("stats", {}) as Dictionary).has("estacion")
	return bool(G.chavisca) or (G.stats as Dictionary).has("estacion")

# ---------------- every frame ----------------
func tick(dt: float) -> void:
	_spin += dt
	_here = null
	_stop = null
	if G == null or G.player == null or going:
		return
	var pp: Vector2 = G.player.p
	var car = G.in_car
	var open := false
	var asked := false
	for g in gates:
		var rel: Vector2 = pp - (g["p"] as Vector2)
		if rel.length() > 120.0:
			g["was"] = 0.0
			continue
		var dia: Node3D = (g["node"] as Node3D).get_node("diamond")
		dia.rotation.y = _spin * 1.6
		dia.position.y = 2.6 + sin(_spin * 2.2) * 0.12
		var out: Vector2 = g["out"]
		var ahead: float = -rel.dot(out)                    # > 0 before it, on the side you come from
		var across: float = absf(rel.dot(Vector2(-out.y, out.x)))
		var was: float = g["was"]
		g["was"] = ahead
		if was > 0.0 and ahead <= 0.0 and was < 8.0 and across < float(g["post"]) - 0.3:      # (through it)
			if not asked:
				open = _can_cross()
				asked = true
			if open:
				_cross(g)
				return
			var why := blocked()
			if why != "" and _spin - _said > 4.0 and (G.phase == "play" or G.phase == "free"):
				_said = _spin
				G.hud.toast_warning(Loc.t(why), 3.0)
		var reach := NEAR_CAR if car != null else NEAR_FOOT
		if ahead > -0.5 and ahead < reach and across < float(g["post"]):
			if car == null or (car.linear_velocity as Vector3).length() <= SLOW:
				_here = g
	if _here == null and car == null and MapData.town != "":
		for st in Paradas.stops:
			if (st["p"] as Vector2).distance_to(pp) < NEAR_STOP:
				_stop = st
				break

func _can_cross() -> bool:
	if G._door_cool > 0.0 or not (G.phase == "play" or G.phase == "free") or G.dlg != null or G.cine_lock or G.menu.visible or G.indoors:
		return false
	return blocked() == ""

## what you stand before: a gate, or a shelter the bus back stops at
func here():
	if (_here == null and _stop == null) or G._door_cool > 0.0 or going:
		return null
	if not (G.phase == "play" or G.phase == "free") or G.dlg != null or G.cine_lock or G.menu.visible or G.indoors:
		return null
	if _here != null:
		return _here
	return _stop if bus_back() else null

func prompt() -> String:
	var h = here()
	if h == null:
		return ""
	if h == _here:
		var to := String((h["def"] as Dictionary)["to"])
		return Loc.t("viaje_a_" + (to if to != "" else HOME))
	return Loc.t("viaje_bus_" + HOME) % FARE

## the button pressed there
func go() -> bool:
	var h = here()
	if h == null:
		return false
	var why := blocked()
	if why != "":
		G.hud.toast_warning(Loc.t(why), 2.6)
		return false
	if h == _here:
		_cross(h)
		return true
	if int(G.money) < fare():
		G.hud.toast_warning(Loc.t("t_viaje_sin") % fare(), 2.6)
		return false
	# asked first: the bus sets you down on this very spot, and a press of habit must not cost a ticket and two loads
	var before: String = G.phase
	G.ask(null, Loc.t("viaje_parada"), Loc.t("viaje_bus_q") % fare(), [[Loc.t("viaje_bus_si"), _take_bus.bind(before)], [Loc.t("viaje_bus_no"), _stay.bind(before)]])
	return true

func _stay(before: String) -> void:
	G.phase = before if before != "talking" and before != "" else "play"
	G._door_cool = 0.6

func buy_ticket(price: int, station: bool) -> void:
	_ticket = {"price": price, "station": station, "count": G.stats.get("bus_viajes"),
		"p": G.player.p, "h": G.player.h}
	G.money -= price
	if station:
		G.stats["bus_viajes"] = int(G.stats.get("bus_viajes", 0)) + 1
	G._refresh_counts()

func _take_bus(before: String) -> void:
	_stay(before)
	var why := blocked()
	if why != "" or int(G.money) < fare():
		G.hud.toast_warning(Loc.t(why) if why != "" else Loc.t("t_viaje_sin") % fare(), 2.6)
		return
	buy_ticket(fare(), false)
	Sfx.noise(0.8, -16.0)
	var at: Dictionary = {}                      # (the shelter you are at: its coach comes for you, bus_escena.gd)
	for st in Paradas.stops:
		if at.is_empty() or (st["p"] as Vector2).distance_to(G.player.p) < (at["p"] as Vector2).distance_to(G.player.p):
			at = st
	var trip := {"slot": int(G.slot), "how": "bus", "chavisca": _mode()}
	if not at.is_empty() and BusEscena.of(G).board("parada", [at["p"], float(at["h"])], func(): _leave("", trip)):
		going = true
		G._door_cool = 30.0
		return
	depart("", "bus")

func _cross(g: Dictionary) -> void:
	Sfx.jingle([880, 1175, 1568], 0.12)
	depart(String((g["def"] as Dictionary)["to"]), "car" if G.in_car != null else "foot")

# ---------------- leaving ----------------
## the screen goes black, and then the other town
func depart(to: String, how: String) -> void:
	if going:
		return
	going = true
	G.cine_lock = true
	G._door_cool = 3.0
	var trip := {"slot": int(G.slot), "how": how, "chavisca": _mode()}
	if how == "car" and G.in_car != null:
		trip["car"] = _car_of(G.in_car)
	if G.get("escenas") != null and G.escenas != null and G.hud != null:
		G.escenas.fade(1.0, 0.5, func(): _leave(to, trip))
	else:
		_leave(to, trip)

## (autobuses.gd, its coach gone and the screen black already)
func leave(to: String, how: String) -> void:
	if going:
		return
	going = true
	G.cine_lock = true
	_leave(to, {"slot": int(G.slot), "how": how, "chavisca": _mode()})

func _leave(to: String, trip: Dictionary) -> void:
	# the shelter's coach comes here by itself, its scene over and the game let go (bus_escena.gd _finish): held again, or the
	# frames until the town goes are a calm moment, and an autosave that was due wrote this town's name over the trip's save
	# (the Realme, 14 Dec 2026: back from Camuñas, Madridejos read «camunas» in it and sent you straight back there)
	going = true
	G.cine_lock = true
	var c = careta()
	if c != null and not (c.companion() as Dictionary).is_empty():      # (somebody comes with you: what she says on the way, viaje_mapa.gd)
		trip["dice"] = c.gossip()
	if G.hud != null:
		G.hud.fade.modulate.a = 1.0
	if not _write(to):
		_cancel_departure()
		return
	_ticket.clear()
	var carry := _kept()
	carry["trip"] = trip
	cambia(get_tree(), to, carry)

func _cancel_departure() -> void:
	going = false
	written = false
	if not _ticket.is_empty():
		G.money += int(_ticket["price"])
		if _ticket["station"]:
			if _ticket["count"] == null:
				G.stats.erase("bus_viajes")
			else:
				G.stats["bus_viajes"] = _ticket["count"]
		# The boarding scene may have left us inside the departed coach. Return
		# to the platform (unless still inside the ticket office) or shelter.
		if not G.indoors:
			var spot: Array = bus_spot() if _ticket["station"] else [_ticket["p"], _ticket["h"]]
			if not spot.is_empty():
				_stand(spot[0], float(spot[1]))
			_with()
		_ticket.clear()
		G._refresh_counts()
	_black_in()
	G._save_error()

## the mode of the game that travels (a visit runs as the Modo Golismeo whatever it is)
func _mode() -> bool:
	return bool(base.get("chavisca", false)) if visiting() else bool(G.chavisca)

func _car_of(c) -> Dictionary:
	var data := {"kind": String(c.kind), "paint": int(c.paint), "original":c.factory_paint, "metal":c.metallic, "hp": float(c.hp), "fuel": float(c.fuel)}
	if c.has_meta("garaje_casa"):
		data["personal"] = true
		if c.gold_edition:
			data.merge({"gold":true,"nitro":c.nitro,"burnt":c.burnt})
	return data

## what of MapData.viaje goes on from trip to trip (the self-test's own)
func _kept() -> Dictionary:
	var out := {}
	for k in ["test", "fails", "prefix", "notes"]:
		if MapData.viaje.has(k):
			out[k] = MapData.viaje[k]
	return out

# ---------------- the save ----------------
func _file() -> String:
	return path if visiting() else String(G._slot_path(G.slot))

func save_locked() -> bool:
	return written or going or not _ticket.is_empty()

## a visit's save: the one it came with, and only what ALLOW names as it is now; where you are, and the car you have
func _visit_dict() -> Dictionary:
	var d: Dictionary = base.duplicate(true)
	for k in ALLOW:
		d[k] = G.get(k)
	if story_visit():                            # (a story's game: what it brings back besides, ALLOW_STATS)
		var st: Dictionary = d.get("stats", {})
		var now: Dictionary = G.stats
		for k in st.keys():
			if String(k).begins_with(ALLOW_PRE) and not now.has(k):
				st.erase(k)
		for k in now.keys():
			if String(k) in ALLOW_STATS or String(k).begins_with(ALLOW_PRE):
				st[k] = now[k].duplicate(true) if (now[k] is Array or now[k] is Dictionary) else now[k]
		d["stats"] = st
		d["saffron"] = int(G.saffron)
		var lk: Array = Creator.clean(d.get("look"))
		var on: Array = G.look_sel
		if MASK < lk.size() and MASK < on.size() and int(lk[MASK]) != int(on[MASK]):
			lk[MASK] = int(on[MASK])
			d["look"] = lk
	G.fisico.pack_visit(d)
	d["town"] = MapData.town
	var p: Vector2 = G.player.p if G.player != null else Vector2.ZERO
	d["at"] = [p.x, p.y, float(G.cam_yaw)]
	d.erase("car")
	var c = G.in_car if G.in_car != null else car_ref
	if c != null and is_instance_valid(c):
		var cd := _car_of(c)
		cd["p"] = [float(c.p.x), float(c.p.y), float(c.h)]
		d["car"] = cd
	return d

## game.gd _save, in a visit (the pause menu's Save, a step begun)
func save() -> bool:
	if not visiting() or save_locked():
		return false
	if SaveStore.write_slot(_file(), _visit_dict()):
		return true
	G._save_error()
	return false

## the save as it must be for the game to go on in `to`
func _write(to: String) -> bool:
	var d: Dictionary
	if visiting():
		d = _visit_dict()
	else:
		if not bool(G.chavisca):
			G.armario_owned()                        # (the wardrobe's rows as they are now, the newest too: a visit may add to them, ALLOW_STATS)
		d = G._slot_data(int(G.save_si))
	d["town"] = to if to != "" else HOME
	d.erase("at")
	d.erase("car")
	if not SaveStore.write_slot(_file(), d):
		return false
	written = true
	wrote = d.duplicate(true)
	return true

## game.gd _continue: is this save another town's, or a visit to this one? Then it is dealt with here (true)
func takes(d: Dictionary, from_slot: int) -> bool:
	# Loading a different slot while boarding abandons the pending ticket.
	if not _ticket.is_empty() and not written:
		_ticket.clear()
		going = false
	if not d.has("town"):
		return false                               # (a save that never travelled: of the town the game is in)
	var t := String(d["town"])
	if t == HOME:
		t = ""
	if t != MapData.town:
		if not has_town(t):
			return false                           # (a town this copy of the game does not bring: it goes on here)
		if died == t:                              # (the last start died reading it: the game goes on here too, and says why)
			d.erase("town")
			d.erase("at")                          # (where you stood, and the car you had, were that town's)
			d.erase("car")
			if not SaveStore.write_slot(String(G._slot_path(from_slot)), d):
				G._save_error()
				return true
			died = ""
			_tell.call_deferred("t_viaje_fallo_" + t if fails(t) < 2 else "t_viaje_fallo2_" + t)
			return false
		var carry := _kept()
		carry["trip"] = {"slot": from_slot, "how": "load", "chavisca": bool(G.chavisca)}
		G.keep_book(from_slot)
		G.menu.close()
		G.hud.fade.modulate.a = 1.0
		going = true
		cambia(get_tree(), t, carry)
		return true
	if MapData.town == "":
		return false
	_begin_visit(d, from_slot)
	return true

## game.gd _boot_done: the town is built and a trip was under way. True if a game goes on from it
func resume() -> bool:
	if not MapData.viaje.has("trip"):
		return false
	_trip = MapData.viaje["trip"]
	MapData.viaje.erase("trip")
	if MapData.town != "" and G.is_inside_tree():
		G.get_tree().create_timer(MARK_AFTER).timeout.connect(unmark)      # (the town read and drawn a while: the trip went well)
	if String(_trip.get("how", "")) == "menu":
		return false
	G.chavisca = bool(_trip.get("chavisca", false))        # (which of the slot's two files: game.gd _slot_path)
	var slot := int(_trip.get("slot", 0))
	if G._load_slot(slot) == null:
		_trip = {}
		return false
	G._continue(slot)
	if MapData.town == "":
		_arrive_home()
	_trip = {}
	return true

func _begin_visit(d: Dictionary, from_slot: int) -> void:
	path = String(G._slot_path(from_slot))       # (named while the game's mode is still the save's)
	base = d.duplicate(true)
	G.slot = from_slot
	G.chavisca = true                            # only walking about here: as the Modo Golismeo, whatever the save is
	G.weekday = int(d.get("weekday", 0)) % 7
	G.day_n = int(d.get("day_n", 0))
	G.stats = (d.get("stats", {}) as Dictionary).duplicate(true)      # (your name; nothing of it goes back)
	G.stats.erase("agenda")                      # (Tía Paca's Agenda is of Madridejos's people: none of them here)
	G.menu.close()
	var meals = d.get("meals")
	if meals is Array and meals.size()==2:
		G.comida.day = int(meals[0])
		G.comida.meals = int(meals[1])
	G.look_sel = Creator.clean(d.get("look"))
	G._apply_look()
	G.money = int(d.get("money", 0))
	G.saffron = int(d.get("saffron", 0))
	G.pc = int(d.get("pc", 0))
	G.set_time(float(d.get("clock", 9.0)))
	G.start_game(G._idx("tbc"))
	G.hud.bare = bool(base.get("chavisca", false))      # (a story game keeps its little map, its clock and its slate; the Modo Golismeo has none anywhere)
	for f in G.flowers:                          # (the saffron hidden here: a story's game's to find, once; none in the Modo Golismeo: game.gd _take_flower)
		if f.get("hidden", false):
			f["gone"] = not story_visit() or String(f.get("id", "")) in (G.stats.get("saffron_hidden", []) as Array)
			if is_instance_valid(f["node"]):
				f["node"].visible = not bool(f["gone"])
	G.hud.set_objective(G._tag(), Loc.t(obj()))
	_arrive_town(d)

# ---------------- arriving ----------------
func _black_in() -> void:
	G.cine_lock = false
	G._door_cool = 1.5
	G.hud.fade.modulate.a = 1.0
	if G.get("escenas") != null and G.escenas != null:
		G.escenas.fade(0.0, 0.9)
	else:
		G._blink()

## on foot at `p`, facing `h`; the camera on the nearest bearing to it with room behind (pueblo.gd _open_yaw: with a
## wall at your back -- the shelter, the station -- it would sit on your head)
func _stand(p: Vector2, h: float) -> void:
	if G.in_car != null:
		G.in_car.set_speed(Vector2.ZERO)
		G._exit_car()
	G.player.p = p
	G.player.h = h
	G.player.sync()
	var ch: float = load("res://scripts/pueblo.gd")._open_yaw(p, h)
	G.cam_yaw = ch
	G.cam_pos = Vector3(p.x - sin(ch) * 1.6, MapData.height(p) + 2.2, p.y - cos(ch) * 1.6)
	G.cam_look = MapData.at(p, 1.6)
	G.pull = 0.3

## the car the trip brought, at the wheel of it on the road: Tía Paca's own if it is one of its kind
func _drive_in(cd: Dictionary, p: Vector2, h: float, enter := true):
	var kind := String(cd.get("kind", "z15"))
	if not CarS.SPECS.has(kind):
		kind = "z15"
	var gold: bool = cd.get("gold",false) and cd.get("personal",false) and kind=="z15" and G.garaje_casa.owns(CarS.Gold.ID)
	if cd.get("gold",false) and not gold:
		cd = {"kind":"z15","fuel":cd.get("fuel",1.0)}
	var c = null
	if G.paca_car != null and is_instance_valid(G.paca_car) and String(G.paca_car.kind) == kind and MapData.town == "" and not cd.get("personal",false):
		c = G.paca_car
		if G.in_car != null and G.in_car != c:
			G.in_car.set_speed(Vector2.ZERO)
			G._exit_car()
		c.place(p, h)
	else:
		if G.in_car != null:
			G.in_car.set_speed(Vector2.ZERO)
			G._exit_car()
		if cd.get("personal",false):
			c = G.garaje_casa.returning(kind,p,h,gold)
		if c == null:
			c = CarS.new()
			G.add_child(c)
			c.setup(kind, int(cd.get("paint", 0xf4f4f0)), p, h,gold)
			G.cars.append(c)
			if cd.get("personal",false):
				c.set_meta("garaje_casa",true)
				c.set_meta("keep",true)
	if not G.cop_car(c):
		if c!=G.paca_car:
			c.factory_paint = int(cd.get("original",c.factory_paint))
			if kind=="yondir":
				c.factory_paint = CarS.Modelos.yondir_paint(c.factory_paint)
		if cd.has("paint") and (int(cd.paint)!=c.paint or cd.get("metal",false)!=c.metallic):
			c.repaint(int(cd.paint),cd.get("metal",false))
	if gold:
		c.nitro = clampf(float(cd.get("nitro",1.0)),0.0,1.0)
		c.burnt = cd.get("burnt",false)
	else:
		c.hp = clampf(float(cd.get("hp", c.hp)), 1.0, float(c.spec["hp"]))
	c.fuel = clampf(float(cd.get("fuel", 1.0)), 0.0, 1.0)
	c.set_speed(Vector2.ZERO)
	car_ref = c
	if enter:
		if G.in_car != c:
			G.player.p = p
			G.player.sync()
			G._enter_car(c)
		G.cam_yaw = h
	else:
		c.park()
	return c

## where the gate that leads here from `from` leaves you: [p, heading, half the road]; [] if there is none
func _gate_arrival(from: String) -> Array:
	for def in GATES:
		if String(def["in"]) == from and String(def["to"]) == MapData.town:
			var rd: Array = _on_road(def["arrive"], def["way"])
			if not rd.is_empty():
				return [rd[0], atan2((rd[1] as Vector2).x, (rd[1] as Vector2).y), rd[2]]
	return []

func _arrive_by_road(from: String) -> bool:
	var at: Array = _gate_arrival(from)
	if at.is_empty():
		return false
	var h: float = at[1]
	if _trip.has("car") and _trip["car"] is Dictionary:
		_drive_in(_trip["car"], at[0], h)
		arrived = "car"
	else:                                        # (on foot through the gate: on the road's edge)
		var u := Vector2(sin(h), cos(h))
		_stand((at[0] as Vector2) + Vector2(-u.y, u.x) * (float(at[2]) + 0.6), h)
		arrived = "foot"
	return true

## in a town to travel to, the game begun (at the clock's door): to where the trip leaves you, or the save had you
func _arrive_town(d: Dictionary) -> void:
	var how := String(_trip.get("how", "load"))
	var from := String(MapData.viaje.get("from", ""))
	arrived = ""
	var stop: Array = []
	if how == "bus":
		for st in Paradas.stops:
			if String(st["id"]) == Paradas.ARRIVE:
				_stand(st["p"], float(st["h"]))
				stop = [st["p"], float(st["h"])]
				arrived = "bus"
	elif how == "car" or how == "foot":
		if _arrive_by_road(from):
			G.hud.toast(Loc.t("t_viaje_llegas_" + MapData.town), 5.0)
	elif d.get("at") is Array and (d["at"] as Array).size() >= 3:
		var a: Array = d["at"]
		_stand(Vector2(float(a[0]), float(a[1])), float(a[2]))
		var cd = d.get("car")
		if cd is Dictionary and cd.get("p") is Array and (cd["p"] as Array).size() >= 3:
			var cp := Vector2(float(cd["p"][0]), float(cd["p"][1]))
			_drive_in(cd, cp, float(cd["p"][2]), cp.distance_to(G.player.p) < 3.0)
		arrived = "load"
	_with()
	save()
	if arrived == "bus":
		_set_down("parada", stop, "t_viaje_bus_" + MapData.town)
		return
	_black_in()

## off the coach where the bus leaves you, as a scene (bus_escena.gd), or in a black if there can be none; then the word
func _set_down(where: String, stop: Array, word: String) -> void:
	var landed := func():
		_stand(stop[0], float(stop[1]))
		_with()
		G._door_cool = 1.5
		Sfx.jingle([392, 523], 0.12)
		G.hud.toast(Loc.t(word), 5.0)
	G.hud.fade.modulate.a = 1.0
	if BusEscena.of(G).alight(where, stop, landed):
		return
	landed.call()
	_black_in()

## in Madridejos, the game loaded from the save as from the title: to the station's door, or the road
func _arrive_home() -> void:
	var how := String(_trip.get("how", ""))
	var from := String(MapData.viaje.get("from", ""))
	arrived = ""
	if how == "bus":
		var at: Array = bus_spot()
		if not at.is_empty():
			_stand(at[0], float(at[1]))
			arrived = "bus"
			_set_down("estacion", at, "t_viaje_bus_" + HOME)
			return
	elif how == "car" or how == "foot":
		if _arrive_by_road(from):
			_with()
			G.hud.toast(Loc.t("t_viaje_llegas_" + HOME), 5.0)
	if arrived != "":
		_black_in()

## game.gd _quit_to_menu, in a town the game travelled to: the title is Madridejos's
func quit_menu() -> bool:
	if not _ticket.is_empty() and not written:
		_ticket.clear()
		going = false
	if MapData.town == "" or MapData.town == MapData._town_asked() or going:
		return false
	going = true
	G.hud.fade.modulate.a = 1.0
	var carry := _kept()
	carry["trip"] = {"how": "menu"}
	cambia(get_tree(), "", carry)
	return true

# ---------------- one town in the place of another ----------------
const MAIN := "res://main.tscn"

## what a script keeps of the town it was built in (static: it outlives the scene): the seats of its hand-built places,
## what the zones drew on the map's plan, how much its streets were given
static func _olvida() -> void:
	var As = load("res://scripts/asientos.gd")
	As.list = []
	As._benches = []
	As._props_n = -1
	load("res://scripts/minimap.gd").extras = []
	var Det = load("res://scripts/detalles.gd")
	Det.placed = 0
	Det.skips = 0
	load("res://scripts/camunas_paradas.gd").stops = []
	load("res://scripts/aceras_altas.gd")._areas = []
	load("res://scripts/car.gd").held = false
	var Pan = load("res://scripts/pancarta.gd")
	Pan.letreros = []
	Pan.telas_mas = []
	Pan.ocultas = []
	Pan.frutas_n = []
	Pan._mercado = false

## `town`: "" Madridejos, or a town to travel to (data/<town>/); `carry`: what the game there is to do once built.
## Whoever calls is part of the scene that goes, so nothing is done here but leave word: the town goes at the next
## frame's beginning (_fuera), and the other is read and built at the one after (_dentro), with nothing of the old left.
static var _lap_at := 0               # --timing: when the trip's last step ended (ms)

## --timing: how long each step of the black between two towns takes (Optimización's, for the load by zones)
static func _lap(what: String) -> void:
	if not OS.get_cmdline_user_args().has("--timing"):
		return
	var now := Time.get_ticks_msec()
	if what != "":
		print("viaje: %-36s %6d ms" % [what, now - _lap_at])
	_lap_at = now

static func cambia(tree: SceneTree, town: String, carry: Dictionary) -> void:
	_lap("")
	MapData.viaje = carry.duplicate(true)
	MapData.viaje["town"] = town
	MapData.viaje["from"] = MapData.town
	mark(town)                                   # (the town being gone to, until it is up; none on the way home)
	if town != "":
		_guard(tree)
	# the trip's map over the black (viaje_mapa.gd): up and drawn before the town goes -- the game's only thread is
	# then busy taking it down, and what is on the screen at that moment is what stays on it
	var mapa = ViajeMapa.abre(tree, town, carry.get("trip", {}))
	if mapa != null:
		mapa.pintado.connect(func(): tree.process_frame.connect(_fuera.bind(tree, town), CONNECT_ONE_SHOT), CONNECT_ONE_SHOT)
	else:
		tree.process_frame.connect(_fuera.bind(tree, town), CONNECT_ONE_SHOT)

static func _fuera(tree: SceneTree, town: String) -> void:
	tree.paused = false
	Engine.time_scale = 1.0
	_lap("black: to the frame after")
	if OS.get_cmdline_user_args().has("--viaje-perfil"):
		_perfil(tree)
	else:
		tree.unload_current_scene()              # (the town that was: gone before the other is read, not both at once)
	_lap("black: the town that was, unloaded")
	ViajeMapa.paso(ViajeMapa.BLACK * 0.4)
	tree.process_frame.connect(_dentro.bind(tree, town), CONNECT_ONE_SHOT)

## --viaje-perfil: the town that goes, taken down piece by piece and timed, to see what of it costs (T2 of
## guion/plan_zonas.md: leaving the tree apart from the freeing, and each of the game's children by itself)
static func _census(n: Node, kinds: Dictionary) -> int:
	var c := 1
	kinds[n.get_class()] = int(kinds.get(n.get_class(), 0)) + 1
	for k in n.get_children():
		c += _census(k, kinds)
	return c

static func _perfil_free(n: Node, pre: String, rows: Array, sums: Dictionary) -> void:
	var sc = n.get_script()
	var what := "%s%s (%s%s)" % [pre, n.name, n.get_class(), (", " + String(sc.resource_path).get_file()) if sc is Script else ""]
	var count := _census(n, {})
	var t := Time.get_ticks_usec()
	n.free()
	var took := Time.get_ticks_usec() - t
	rows.append([took, what, count])
	var s: Array = sums.get(pre, [0, 0, 0])
	sums[pre] = [int(s[0]) + took, int(s[1]) + count, int(s[2]) + 1]

static func _perfil(tree: SceneTree) -> void:
	var sc: Node = tree.current_scene
	if sc == null:
		return
	var kinds := {}
	var total := _census(sc, kinds)
	var ks: Array = kinds.keys()
	ks.sort_custom(func(a, b): return int(kinds[a]) > int(kinds[b]))
	var said: Array = []
	for k in ks.slice(0, 16):
		said.append("%s %d" % [k, int(kinds[k])])
	print("viaje: perfil: %s goes, %d nodes: %s" % [MapData.town if MapData.town != "" else HOME, total, ", ".join(said)])
	var t := Time.get_ticks_usec()
	tree.root.remove_child(sc)
	tree.current_scene = null
	print("viaje: perfil: out of the tree          %6d ms" % ((Time.get_ticks_usec() - t) / 1000))
	var rows: Array = []
	var sums := {}
	for c in sc.get_children():
		if c.get_child_count() >= 40:                # (a holder of many: each of its own by itself)
			for k in c.get_children():
				_perfil_free(k, String(c.name) + "/", rows, sums)
		_perfil_free(c, "", rows, sums)
	t = Time.get_ticks_usec()
	sc.free()
	print("viaje: perfil: the game's own node      %6d ms" % ((Time.get_ticks_usec() - t) / 1000))
	var pres: Array = sums.keys()
	pres.sort_custom(func(a, b): return int(sums[a][0]) > int(sums[b][0]))
	for p in pres.slice(0, 12):
		print("viaje: perfil: all of %-24s %6d ms, %d nodes in %d pieces" % ["«%s»" % p, int(sums[p][0]) / 1000, int(sums[p][1]), int(sums[p][2])])
	rows.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	for r in rows.slice(0, 30):
		print("viaje: perfil:   %6.1f ms  %6d nodes  %s" % [float(r[0]) / 1000.0, int(r[2]), String(r[1])])

static func _dentro(tree: SceneTree, town: String) -> void:
	_lap("black: a frame with no town")
	_olvida()
	MapData.load_town(town)
	_lap("black: the other town's map read")
	ViajeMapa.paso(ViajeMapa.BLACK)
	tree.change_scene_to_file(MAIN)
	ViajeMapa.espera()                           # (its loading board is to take the map on: game.gd _ready)
	_lap("black: its scene read")
	tree.process_frame.connect(_lap.bind("black: its scene in, to its frame"), CONNECT_ONE_SHOT)
