extends RefCounted
## La misa del domingo, the second of the Events (eventos.gd; guion/eventos.md 6): every Sunday in Madridejos, the
## mass of twelve at the parish church of El Salvador (iglesia.gd outside, Pretil's iglesia_dentro.gd inside). The
## user, 14 Dec 2026: «Desde las 7:00 que vayan yendo a la Iglesia, que a las 11:50 ya no quede nadie fuera, a las
## 12:00 empieza, a las 13:00 la gente sale y a las 14:00 todo el mundo a su casa».
##
## This is its first delivery (guion/eventos.md 6.2, 1): the clock and its phases, the church's door shut to visits
## during the mass, the three calls of the bells, the organ and the murmur heard at the door while it lasts, and the
## saffron hidden under a stone bench of the atrium (the user: «Vale, pon el azafrán ahí»), there only during mass.
## Its people outside are misa_gente.gd's (the second delivery); the scene inside, the cars and the Sunday clothes
## come in the next ones.
##
## Nothing of it is made with the town but the saffron's flower (Optimización, 14 Dec: the crowd and the cars only on
## Sundays in its hours; the flower has to be there from the start, or the game would count it as lying about).

const Parts = preload("res://scripts/parts.gd")
const Gente = preload("res://scripts/misa_gente.gd")      # its people outside (the second delivery)
const Escena = preload("res://scripts/misa_escena.gd")    # the mass inside (the third)
const Coches = preload("res://scripts/misa_coches.gd")    # the cars in the church's bays (the fourth)
const Ropa = preload("res://scripts/misa_ropa.gd")        # the Sunday clothes (the fifth)

const ID := "misa"
const DAY := 6                                # Sunday (0 = Monday)
## the hour of the Sunday -> its phase from then on
const PHASES := [[0.0, ""], [7.0, "llegan"], [11.0, "lleno"], [11.0 + 50.0 / 60.0, "dentro"], [13.0, "salen"], [14.0, ""]]
const MASS := [12.0, 13.0]                    # the mass itself
const SHUT := [12.0 + 10.0 / 60.0, 13.0]      # the door shut to whoever comes: after ten past twelve and until it ends
const ENTER := [11.0, 12.0 + 10.0 / 60.0]     # when going in is going in to mass (the next delivery's scene)
const CALLS := [11.0, 11.5, 11.75]            # the three calls of the bells, as in the villages
const CALL_LATE := 0.1                        # an hour's tenth (12 s): a call missed by more than this is not rung (a load, a jump)
const EVERY := 0.5

const BELLS := "res://assets/audio/campanas.wav"     # tools/misa/campanas.py
const ORGAN := "res://assets/audio/organo.wav"       # tools/fiambre/organo.py (the hearse's chorale)
const MURMUR := "res://assets/audio/murmur.wav"      # (El Mercao's, lower: people praying)
const BELLS_NEAR := 40.0                      # full loudness within this of the tower
const BELLS_DB := -4.0
const BELLS_LEAST := -38.0                    # as quiet as they get, anywhere in the town
const DOOR_FULL := 5.0                        # the organ and the murmur, round the west door
const DOOR_HEARD := 32.0
const ORGAN_DB := -12.0
const MURMUR_DB := -17.0
const MURMUR_PITCH := 0.82

## the atrium's stone benches (iglesia.gd _atrium): x in the church's frame, the second only where the atrium is long
## enough; the saffron goes under the one farthest east that is there, a little towards the wall
const BENCH_X := [12.0, 31.0]
const BENCH_Z := 1.2
const SAFFRON_Z := 1.25
const SAFFRON_SIZE := 0.3                     # (0.24 m tall, red tip included)
const SAFFRON_FLOOR := 0.035                  # (the atrium's flagstones)
const SEAT_UNDER := 0.35                      # where the bench's stone seat starts (iglesia.gd: 0.42 with 0.14 of stone)
## every saffron floats and bobs (pickups.gd dress: its turning part 0.42 m over the flower's place, 0.10 up and
## down): so that at its highest it is still under the seat, the place goes down into the flagstones, and at its
## lowest only the stem's foot dips into them; its ring stays under the floor, its halo shows just over the bench
const FLOAT_LIFT := 0.42
const FLOAT_BOB := 0.10
const FLOWER_TOP := 0.805                     # the red tip's top, in the flower's own size

var G
var off := false                              # put off (eventos.gd set_paused: the self-test)
var saffron_spot := Vector2.ZERO
var saffron_bench := -1.0                     # the bench it is under (its x in the church's frame), -1: none
var _saffron_holder: Node3D = null            # shown only during mass: the flower's node is the game's to hide once taken
var _t := 0.0
var _rung := {}                               # the hour of a call -> the day it was rung
var _bells: AudioStreamPlayer = null
var _door_sounds: Array = []                  # [organ, murmur] while the mass is on, near the door
var gente                                     # misa_gente.gd
var escena                                    # misa_escena.gd
var coches                                    # misa_coches.gd
var ropa                                      # misa_ropa.gd
var _door_was := false                        # what this script last told the inside's `misa`

func setup(game) -> void:
	G = game
	_make_saffron()
	gente = Gente.new()
	gente.setup(self)
	escena = Escena.new()
	escena.setup(self)
	coches = Coches.new()
	coches.setup(self)
	ropa = Ropa.new()
	ropa.setup(self)

func name_key() -> String:
	return "ev_misa"

# ---------------- when ----------------
static func phase_at(weekday: int, hour: float) -> String:
	if weekday != DAY:
		return ""
	var out := ""
	for row in PHASES:
		if hour >= float(row[0]):
			out = String(row[1])
	return out

## is there a mass in this town at all? (Madridejos only: Camuñas has a church of its own and no mass)
func here() -> bool:
	return MapData.town == "" and G != null and G.get("world") != null and G.world.get("church") != null

func phase() -> String:
	return "" if off or not here() else phase_at(int(G.weekday), float(G.clock))

## the mass itself, inside, from twelve to one
func in_mass() -> bool:
	if escena != null and escena.on:
		return true
	return phase() != "" and float(G.clock) >= MASS[0] and float(G.clock) < MASS[1]

## the door shut to visits (Pretil's iglesia_dentro `misa`)
func door_shut() -> bool:
	if escena != null and escena.on:
		return true
	return phase() != "" and float(G.clock) >= SHUT[0] and float(G.clock) < SHUT[1]

## people there, coming, inside or going (eventos.gd: those it calls are its own until two; whoever has "<id>_misa"
## says it standing in it)
func open() -> bool:
	return phase() != ""

func on() -> bool:
	return phase() != ""

# ---------------- its people (misa_gente.gd) ----------------
func calls(id: String) -> bool:
	return gente.calls(id)

func unique_spots() -> Array:
	return gente.unique_spots()

func guest_spot(id: String):
	return gente.guest_spot(id)

func guest_talk(id: String, n, chat_only := false) -> bool:
	return gente.guest_talk(id, n, chat_only)

func talk(n) -> bool:
	return gente.talk(n)

## [its middle on the map, how far it reaches]: the west door, the Salvador's paving and the atrium
func bounds() -> Array:
	if not here():
		return [Vector2.ZERO, 0.0]
	var ch = G.world.church
	return [ch.spot(float(ch.L) * 0.3, -float(ch.D) * 0.5), 45.0]

# ---------------- the clock ----------------
func begin() -> void:
	_t = 0.0
	_rung.clear()
	if phase() != "":
		for h in CALLS:                       # (a game loaded or begun past a call: not rung late)
			if float(G.clock) > float(h) + CALL_LATE:
				_rung[h] = int(G.day_n)
	if escena != null:
		escena.abort()                       # (a load, the Events put off: out of the scene, all of it undone)
	gente.reset()
	if coches != null:
		coches.reset()
	if ropa != null:
		ropa.sync(true)                    # (a load: the old women as the hour has them, at once)
	_sync()

func tick(dt: float) -> void:
	if coches != null:
		coches.tick(dt)                   # (one made or taken away a frame, where you do not see it)
	if escena != null:
		escena.tick(dt)                   # (in you came at the hour, or out of it some other way)
	if gente != null and phase() != "":
		gente.walk_tick(dt)               # (those on their way, every frame)
	_t -= dt
	if _t > 0.0:
		return
	sync_hours()

func sync_hours() -> void:
	_t = EVERY
	_sync()

func _sync() -> void:
	var ph := phase()
	if _saffron_holder != null and is_instance_valid(_saffron_holder):
		_saffron_holder.visible = in_mass()
	_door_sync()
	gente.sync()
	if ropa != null:
		ropa.sync()
	if ph == "":
		_sounds_free()
		return
	_calls()
	_door_sounds_sync()

## the church's door to visits: shut from ten past twelve until one (Pretil, 14 Dec: «`misa` (bool, false por
## defecto) es TUYO»), told only when it changes and only if the inside is there and has it
func _door_sync() -> void:
	var ch = G.world.get("church") if G != null and G.get("world") != null else null
	if ch != null and ch.has_method("set_door") and bool(ch.get("door_open")) != portal_open():
		ch.set_door(portal_open())             # (Pretil's open west portal: the user, 14 Dec 2026, «Perfecto así»)
	var d = G.world.get("iglesia_dentro") if G != null and G.get("world") != null else null
	if d == null:
		return
	var want := door_shut()
	if want != _door_was and d.get("misa") != null:
		d.set("misa", want)
		_door_was = want
	var ek := "misa_entrar" if enter_time() and escena != null and escena.can() else ""          # (its words at the door: Pretil's entradas.gd reads them)
	var ck := "misa_cerrada" if want else ""
	if d.get("enter_key") != null and String(d.enter_key) != ek:
		d.set("enter_key", ek)
	if d.get("closed_key") != null and String(d.closed_key) != ck:
		d.set("closed_key", ck)

## the west portal open: while they go in (eleven to ten past twelve) and while they come out (one to twelve past)
func portal_open() -> bool:
	if phase() == "":
		return false
	var h := float(G.clock)
	return (h >= ENTER[0] and h < ENTER[1]) or (h >= MASS[1] and h < MASS[1] + 12.0 / 60.0)

## going in now is going in to mass (from eleven to ten past twelve on Sundays)
func enter_time() -> bool:
	return phase() != "" and float(G.clock) >= ENTER[0] and float(G.clock) < ENTER[1]

# ---------------- the bells ----------------
func _calls() -> void:
	var h := float(G.clock)
	for c in CALLS:
		if h >= float(c) and h < float(c) + CALL_LATE and int(_rung.get(c, -1)) != int(G.day_n):
			_rung[c] = int(G.day_n)
			ring()

## a call of the bells, heard all over the town, the farther the quieter (inside the church, as near)
func ring() -> void:
	if not ResourceLoader.exists(BELLS):
		return
	if _bells == null or not is_instance_valid(_bells):
		_bells = AudioStreamPlayer.new()
		_bells.stream = load(BELLS)
		_bells.bus = "SFX"
		G.add_child(_bells)
	_bells.volume_db = bells_db()
	_bells.play()

func bells_db() -> float:
	if not here():
		return BELLS_LEAST
	var d := _from_tower()
	return clampf(BELLS_DB - 20.0 * log(maxf(d, BELLS_NEAR) / BELLS_NEAR) / log(10.0), BELLS_LEAST, BELLS_DB)

func _from_tower() -> float:
	var inside = G.world.get("iglesia_dentro")
	if inside != null and G.get("inside_of") == inside:
		return BELLS_NEAR
	if G.get("inside_of") != null:
		return BELLS_NEAR * 12.0                  # (in another set, far in the fields: hardly heard)
	var ch = G.world.church
	var tw: Array = MapData.church.get("tower", [0.0, 6.0, -6.0, 0.0])
	var at: Vector2 = ch.spot((float(tw[0]) + float(tw[1])) * 0.5, (float(tw[2]) + float(tw[3])) * 0.5)
	return (G.player.p as Vector2).distance_to(at)

# ---------------- at the door during mass ----------------
## the organ and a murmur of prayer by the west door while the mass lasts (made then, freed after)
func _door_sounds_sync() -> void:
	if not in_mass():
		_door_free()
		return
	if _door_sounds.is_empty():
		var at: Vector2 = G.world.church.spot(-1.0, -11.2)          # (the middle of the west door, outside: Pretil)
		for row in [[ORGAN, ORGAN_DB, 1.0], [MURMUR, MURMUR_DB, MURMUR_PITCH]]:
			if not ResourceLoader.exists(String(row[0])):
				continue
			var s = load(String(row[0]))
			if s is AudioStreamWAV:
				s = s.duplicate()
				s.loop_mode = AudioStreamWAV.LOOP_FORWARD
				s.loop_begin = 0
				s.loop_end = int(s.get_length() * s.mix_rate)
			var p := AudioStreamPlayer3D.new()
			p.stream = s
			p.bus = "SFX"
			p.pitch_scale = float(row[2])
			p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
			p.unit_size = DOOR_FULL
			p.max_distance = DOOR_HEARD
			p.volume_db = float(row[1])
			G.add_child(p)
			p.global_position = Vector3(at.x, MapData.height(at) + 1.6, at.y)
			_door_sounds.append(p)
	var near: bool = G.get("inside_of") == null and (G.player.p as Vector2).distance_to(G.world.church.spot(-1.0, -11.2)) < DOOR_HEARD + 8.0
	for p: AudioStreamPlayer3D in _door_sounds:
		if near and not p.playing:
			p.play(randf() * p.stream.get_length())
		elif not near and p.playing:
			p.stop()

func door_sounds_playing() -> bool:
	return _door_sounds.any(func(p): return is_instance_valid(p) and p.playing)

func _door_free() -> void:
	for p in _door_sounds:
		if is_instance_valid(p):
			p.queue_free()
	_door_sounds.clear()

func _sounds_free() -> void:
	_door_free()
	if _bells != null and is_instance_valid(_bells) and not _bells.playing:
		_bells.queue_free()
		_bells = null

# ---------------- the saffron ----------------
## under the atrium's easternmost stone bench, a small flower: always among the game's flowers (hidden: counted once
## a game, game.gd), shown -- and so to be picked, game.gd _flower_there -- only on Sundays during mass
func _make_saffron() -> void:
	if not here():
		return
	var ch = G.world.church
	saffron_bench = _bench()
	if saffron_bench < 0.0:
		return
	_saffron_holder = Node3D.new()
	_saffron_holder.name = "MisaAzafran"
	ch.add_child(_saffron_holder)
	_saffron_holder.visible = false
	var flower := Node3D.new()
	var s := SAFFRON_SIZE
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3 * s, 0), Vector3(0.03, 0.6, 0.03) * s))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12) * s, Vector3(0.11, 0.2, 0.11) * s))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74 * s, 0), Vector3(0.05, 0.13, 0.05) * s))
	flower.position = Vector3(saffron_bench, saffron_root(), SAFFRON_Z)
	_saffron_holder.add_child(flower)
	saffron_spot = ch.spot(saffron_bench, SAFFRON_Z)
	if G.get("flowers") != null:
		(G.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "misa", "hidden": true})

## the atrium's outer edge as iglesia.gd _atrium reckons it: the x of each of its points, west to east ([] if none)
func atrium_xs() -> Array:
	if not here():
		return []
	var ch = G.world.church
	var xs: Array = []
	for x in [-3.0, 3.5, 10.5, 18.6, 24.4, 31.0, 37.5, 44.0, 50.0]:          # (iglesia.gd _atrium's)
		var deep: float = minf(8.4, ch._room(x, 0.0, Vector2(0, 1), 9.0, 1.9))
		if deep < 2.6:
			if xs.is_empty():
				continue
			break
		xs.append(x)
	return xs if xs.size() >= 2 else []

## is there a way into the atrium? (iglesia.gd leaves its railing open between 18 and 25, opposite the south door)
func atrium_open() -> bool:
	var xs := atrium_xs()
	for k in range(xs.size() - 1):
		if float(xs[k]) >= 18.0 and float(xs[k + 1]) <= 25.0:
			return true
	return false

## the x of the easternmost atrium bench that iglesia.gd built (its own reckoning of where the atrium ends), -1 if none
func _bench() -> float:
	var xs := atrium_xs()
	if xs.is_empty():
		return -1.0
	var last: float = float(xs[-1])
	var out := -1.0
	for bx in BENCH_X:
		if not (bx > last - 2.0):
			out = bx
	return out

## the flower's place, in the church's frame: down so far that floating it stays under the seat
static func saffron_root() -> float:
	return SEAT_UNDER - (FLOAT_LIFT + FLOAT_BOB) - FLOWER_TOP * SAFFRON_SIZE - 0.005

func saffron_shown() -> bool:
	return _saffron_holder != null and is_instance_valid(_saffron_holder) and _saffron_holder.is_visible_in_tree()
