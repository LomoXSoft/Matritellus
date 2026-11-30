extends RefCounted
## Jumps for the oil run (the user, 30 Nov 2026: "Añadir contenedores y remolques rampa en arroyuelo alto durante la
## misión del aceite. Así el jugador puede saltar un poco en esa misión"). While the oil is being loaded and taken to
## the kiosk (the story's steps "load" and "deliver"), the Calle del Arroyuelo Alto has tipping trailers at the kerb, their
## tailgates the way you drive from the cooperative, and rows of the big kerb bins to go through. They go once the oil
## has been delivered (or the mission left), when you are not looking at them. Each jump pays (game.gd jump_prize).
## Nothing of it is saved: it is there whenever those steps are.

const STREET := "Calle del Arroyuelo Alto"
const STEPS := ["load", "deliver"]
const TRAILERS := 3
const BIN_ROWS := 3
const GONE_AWAY := 90.0                  # taken away only this far from you (and out of sight)

var G
var built := false
var _bodies: Array = []                  # the trailers (StaticBody3D) and their ramps' rows
var _ramp_rows: Array = []
var _bins: Array = []
var _t := 0.0

func setup(game) -> void:
	G = game

func wanted() -> bool:
	if G.chavisca or G.phase != "play" or G.si < 0 or G.si >= G.steps.size():
		return false
	return STEPS.has(String(G.steps[G.si].get("id", "")))

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if wanted():
		if not built:
			build()
	elif built and _out_of_sight():
		clear()

func _out_of_sight() -> bool:
	var pp: Vector2 = G.in_car.p if G.in_car != null else G.player.p
	for b in _bodies + _bins:
		if is_instance_valid(b):
			var p: Vector2 = b.get_meta("p", Vector2.ZERO)
			if p.distance_to(pp) < GONE_AWAY or G.sees(p):
				return false
	return true

## the street's pieces, longest first, each with the way you drive it from the cooperative
func _segments() -> Array:
	var from: Vector2 = G.places["coop_yard"]["p"]
	var out: Array = []
	for s in MapData.segs:
		if String(s.road.get("n", "")) != STREET:
			continue
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		if a.distance_to(from) > b.distance_to(from):
			var t := a
			a = b
			b = t
		out.append({"a": a, "b": b, "hw": float(s.hw), "len": a.distance_to(b)})
	out.sort_custom(func(x, y): return x["len"] > y["len"])
	return out

func _free_spot(p: Vector2, r: float) -> bool:
	for c in G.cars:
		if is_instance_valid(c) and c.p.distance_to(p) < r:
			return false
	for e in _bodies:
		if (e.get_meta("p") as Vector2).distance_to(p) < 22.0:
			return false
	return true

func build() -> void:
	built = true
	var segs := _segments()
	var trailers := 0
	var rows := 0
	for sg in segs:
		var a: Vector2 = sg["a"]
		var b: Vector2 = sg["b"]
		var L: float = sg["len"]
		if L < 24.0:
			continue
		var u := (b - a) / L
		var right := Vector2(u.y, -u.x)
		var hw: float = sg["hw"]
		# a trailer a third of the way along, on the right as you drive (a second one further on in a long stretch).
		# (`right` is the map's: on the screen, the left as you drive; the trailers go on the other side, by the pavement)
		for f in ([0.3, 0.72] if L > 70.0 else [0.4]):
			if trailers >= TRAILERS:
				break
			var at: Vector2 = a + u * L * f - right * hw * 0.3
			if not _free_spot(at, 7.0):
				continue
			var body = G.props._trailer(at, atan2(u.x, u.y))
			body.set_meta("p", at)
			_bodies.append(body)
			_ramp_rows.append(G.props.ramps[G.props.ramps.size() - 1])
			trailers += 1
		# a row of the big bins across the far kerb, a little after it: to go through, or to land on
		if rows < BIN_ROWS and L >= 30.0:
			var at2: Vector2 = a + u * L * 0.55 + right * hw * 0.55
			if _free_spot(at2, 4.0):
				for k in range(4):
					var bp: Vector2 = at2 + u * (k - 1.5) * 1.6
					var bin = G.props._prop("container", bp, atan2(right.x, right.y), k)
					if bin != null:
						bin.set_meta("heat", 0.5)        # (the Tricornios have better things to do today)
						_bins.append(bin)
				rows += 1

func clear() -> void:
	for body in _bodies:
		if is_instance_valid(body):
			body.queue_free()
	for row in _ramp_rows:
		G.props.ramps.erase(row)
	for bin in _bins:
		if is_instance_valid(bin):
			G.props.forget(bin)
			bin.queue_free()
	_bodies.clear()
	_ramp_rows.clear()
	_bins.clear()
	built = false
