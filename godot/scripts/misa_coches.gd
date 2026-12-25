extends RefCounted
## The cars of the mass (guion/eventos.md 6, the fourth delivery; the user, 14 Dec 2026, «Sí, en la 0.5.0»): on
## Sundays from half past ten to two, those who came by car leave it in the bays painted against the church's north
## wall (Pretil's church.bay_spots), nose to the stone. Cars of the town's own makes and mix (game.gd _park_make, no
## tractors), standing there and nothing else (Sistemas and Optimización, 14 Dec 2026):
##   - frozen, no physics and no tick of their own (car.gd doze), no lights; not among the game's cars (nobody takes
##     them, the traffic and Xandro's races know nothing of them), so a bay that reaches the street's lanes stays empty;
##   - one made per frame, and only where you do not see it (or all of them, a frame each, when a game is loaded);
##   - as many as the level has (6 on Muy baja and on phones), never more than there are bays;
##   - gone at two once you do not see them, and at once when a game is loaded, the Events are put off or the town
##     goes (they hang from the world).

const CarS = preload("res://scripts/car.gd")
const FROM := 10.5
const UNTIL := 14.0
const LEVEL := [6, 8, 10, 12, 12]                # Muy baja ... Ultra (Optimización's plan)
const PHONE := 6
const UNSEEN := 35.0                             # made or taken away no nearer you than this, and where you do not see
const LANE_GAP := 0.3                            # a bay's open end this clear of the street's lanes, or no car in it

var M                                            # misa.gd
var G
var cars: Array = []                             # {car, bay}
var _now := false                                # (a load: made one a frame wherever you are)
var made_ms := 0.0                               # how long the last one took to make (Optimización's: --timing)
var _made_n := 0
var _made_t := 0.0
var _bays: Array = []
var _bays_ok := false
const SETTLE := 0.3                              # on its springs, wheels and all, before it is frozen

func setup(misa) -> void:
	M = misa
	G = misa.G

func want() -> int:
	if OS.has_feature("mobile"):
		return PHONE
	return int(LEVEL[clampi(M.gente.level(), 0, LEVEL.size() - 1)])

func hours() -> bool:
	return M.phase() != "" and not bool(G.get("coop")) and float(G.clock) >= FROM and float(G.clock) < UNTIL

## the bays a car may stand in: Pretil's, those whose open end is clear of the street's lanes
func bays() -> Array:
	if _bays_ok:
		return _bays
	var ch = G.world.get("church") if G != null and G.get("world") != null else null
	if ch == null or not (ch.get("bay_spots") is Array):
		return []
	var out: Array = []
	for b in ch.bay_spots:
		var at: Vector2 = b[0]
		var h: float = float(b[1])
		var deep: float = float(b[2])
		var tail: Vector2 = at - Vector2(sin(h), cos(h)) * (deep / 2.0)
		var r: Dictionary = MapData.nearest_road(tail)
		if not r.is_empty() and (r["p"] as Vector2).distance_to(tail) < float(r["seg"].hw) + LANE_GAP:
			continue
		out.append(b)
	_bays = out
	_bays_ok = true
	return out

## a game begun or loaded, the Events put off: none left, and those this hour has, made a frame each from now
func reset() -> void:
	clear()
	_bays_ok = false
	_made_n = 0
	_made_t = 0.0
	_now = hours()

func clear() -> void:
	for e in cars:
		if is_instance_valid(e["car"]):
			e["car"].queue_free()
	cars.clear()
	_now = false

## every frame (misa.gd tick): one more, or one less, where you do not see it
func tick(dt: float) -> void:
	if cars.is_empty() and (G == null or G.player == null or not hours()):
		_now = false
		return
	cars = cars.filter(func(e): return is_instance_valid(e["car"]))     # (the town gone: they went with it)
	for e in cars:
		if e.has("settle"):
			e["settle"] = float(e["settle"]) - dt
			if float(e["settle"]) <= 0.0:
				e.erase("settle")
				e["car"].set_lights(false)
				e["car"].doze(true)
	if G == null or G.player == null:
		return
	if not hours():
		_now = false
		if M.phase() == "" and int(G.weekday) != M.DAY:
			clear()                                   # (not even Sunday: a load, a jump)
			return
		for e in cars:
			var c = e["car"]
			if _p(c).distance_to(G.player.p) > UNSEEN and not G.sees(_p(c)):
				c.queue_free()
				cars.erase(e)
				return
		return
	if cars.size() >= want():
		_now = false
		return
	var free: Array = bays().filter(func(b): return not cars.any(func(e): return e["bay"] == b))
	if cars.size() >= mini(want(), cars.size() + free.size()) or free.is_empty():
		_now = false
		return
	var bay: Array = free.pick_random()
	var at: Vector2 = bay[0]
	if not _now and (G.player.p.distance_to(at) < UNSEEN or G.sees(at)):
		return
	if taken(bay):
		return                                    # (another frame, another bay)
	_make(bay)

## somebody stood in that bay: no car on top of them (the mass's people potter about their spots, the nearest a metre
## from the first bay; and you, after a load)
func taken(bay: Array) -> bool:
	var at: Vector2 = bay[0]
	var nose := Vector2(sin(float(bay[1])), cos(float(bay[1])))
	var side := Vector2(nose.y, -nose.x)
	for o in G.npcs + G.named.values() + [G.player]:
		if o == null or not is_instance_valid(o) or not o.visible:
			continue
		var d: Vector2 = (o.p as Vector2) - at
		if absf(d.dot(nose)) < float(bay[2]) / 2.0 + 0.7 and absf(d.dot(side)) < 2.0:
			return true
	return false

## a tractor of any make (the Hebro and the Yondir)
static func _tractor(kind: String) -> bool:
	return bool((CarS.SPECS.get(kind, {}) as Dictionary).get("tractor", false))

func _make(bay: Array) -> void:
	var t0 := Time.get_ticks_usec()
	var kind: String = G._park_make()
	for _k in range(6):
		if not _tractor(kind):
			break
		kind = G._park_make()
	if _tractor(kind):
		kind = "panda"
	var c = CarS.new()
	G.world.add_child(c)
	c.setup(kind, 0, bay[0], float(bay[1]))
	c.park()
	c.set_lights(false)
	c.set_meta("misa_coche", true)
	cars.append({"car": c, "bay": bay, "settle": SETTLE})
	made_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	_made_n += 1
	_made_t += made_ms
	if not _now or cars.size() >= mini(want(), bays().size()):
		if OS.get_cmdline_user_args().has("--timing") or OS.get_cmdline_args().has("--timing"):
			print("misa: %d cars in %.1f ms (the last %.1f ms)" % [_made_n, _made_t, made_ms])

static func _p(c) -> Vector2:
	return Vector2(c.global_position.x, c.global_position.z)
