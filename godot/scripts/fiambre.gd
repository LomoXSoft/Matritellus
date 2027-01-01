extends Node
## The Volsvaguen Fiambre: the hearse, a make that only stands parked at the funeral homes and at the cemetery (the user,
## 9 Dec 2026: «Y de paso diseñamos un coche nuevo, pero que solo esté disponible aparcado en los tanatorios y en el
## cementerio», and its name: «Lo llamaría Volsvaguen Fiambre»). The model: tools/blender/make_fiambre.py.
##   - Three spots (SPOTS): before the garden of the Tanatorio of the Carretera Antigua (tanatorio.gd), the bay nearest
##     the door of «La Llana»'s funeral home (tanatorio_sur.gd), and the cemetery's square by the road (cementerio.gd,
##     a zone of zonas.gd). One stands at each, nobody in it. Take one, and the next day another is there, out of sight
##     (as the Tricornios' at their barracks: cuartel_coche.gd). Not saved: a game loaded has them all in place.
##   - It is nobody's to steal from in particular: no heat. But take the Tanatorio's under Venancio's nose and he has
##     something to say about it.
##   - Its radio plays organ only (ORGAN, tools/fiambre/organo.py, a chorale of my own): the radio button turns it on
##     and off, the town's stations are not on its dial.
##   - Driven at a walk past the neighbours, they cross themselves and say a word for the departed.
## None in the town's traffic or for sale: car.gd SPECS "fiambre" is only ever made here (and in calentar.gd's warm-up).

const CarS = preload("res://scripts/car.gd")
const KIND := "fiambre"
const OFF := 4.0                        # out of its spot by this much, it has gone
const UNSEEN := 40.0                    # the next one is not parked under your nose
const ORGAN := "organo"                 # (assets/audio/organo.wav)
const SLOW := 9.0                       # m/s: at this or less, a funeral pace, the neighbours cross themselves...
const NEAR := 11.0                      # ...those this near the car...
const EACH := 90.0                      # ...each one once in this many seconds...
const GAP := 1.6                        # ...and one at a time
const SEEN_BY := 30.0                   # Venancio sees you take his from this far

## the Tanatorio's: in its front wing's frame (x along its front from T7 to T6, z out of it) -- before the garden, its
## nose to the low wall, north of the bench; Venancio's post at the garden's way in, and the car's stop before it
const TAN_CAR := Vector2(19.0, 8.2)
const TAN_POST := Vector2(8.6, 5.3)
const TAN_DOOR := Vector2(8.6, 1.0)
const TAN_STOP := Vector2(8.6, 9.0)
const TAN_BENCH := Vector2(16.4, 5.7)
## the cemetery's: on its square north of the island, along the road (u, v of cementerio.gd's frame)
const CEM_CAR := Vector2(-18.0, 66.0)

var G
var cars := {}                          # spot id -> the car standing there (absent while there is none)
var gone := {}                          # spot id -> the day the last one went
var taken := 0                          # how many you have driven off
var organ_on := true                    # its radio (the button flips it)
var _t := 0.0
var _cross_t := 0.0
var _crossed := {}                      # neighbour instance id -> when it last crossed itself (seconds on _clock)
var _clock := 0.0
var _spots := {}                        # (worked out once the places are built)

func setup(game) -> void:
	G = game

# ---------------- where ----------------
## a point of the Tanatorio's front wing frame on the map ({} if its script is not there)
static func tan_at(f: Vector2) -> Vector2:
	var T = load("res://scripts/tanatorio.gd")
	var t7: Vector2 = T.T7
	var t6: Vector2 = T.T6
	var t5: Vector2 = T.T5
	var along := (t6 - t7).normalized()
	var out := Vector2(-along.y, along.x)
	if (t5 - t7).dot(out) > 0.0:
		out = -out
	return t7 + along * f.x + out * f.y

static func tan_out() -> Vector2:
	return (tan_at(Vector2(0.0, 1.0)) - tan_at(Vector2.ZERO)).normalized()

## the Tanatorio's main door: [the car's stop before the garden, Venancio's post at its way in, the door itself]
static func tan_door() -> Array:
	return [tan_at(TAN_STOP), tan_at(TAN_POST), tan_at(TAN_DOOR)]

## spot id -> {at, h} for the places that are built
func spots() -> Dictionary:
	if not _spots.is_empty() or G == null or G.world == null:
		return _spots
	var w = G.world
	var ln: float = float(CarS.SPECS[KIND]["len"])
	if w.get("tanatorio") != null and not (w.tanatorio as Array).is_empty():
		var nose := -tan_out()
		_spots["tanatorio"] = {"at": tan_at(TAN_CAR), "h": atan2(nose.x, nose.y)}
	if w.get("tanatorio_sur") != null:
		for piece in w.tanatorio_sur:
			if piece != null and piece.get("bay_spots") != null and not (piece.bay_spots as Array).is_empty():
				var best := -1
				for bi in range(piece.bay_spots.size()):
					if best < 0 or (piece.bay_spots[bi][0] as Vector2).distance_to(piece.door_at) < (piece.bay_spots[best][0] as Vector2).distance_to(piece.door_at):
						best = bi
				var s: Array = piece.bay_spots[best]
				var dir: Vector2 = s[1]
				_spots["tanatorio_sur"] = {"at": (s[0] as Vector2) - dir * (ln / 2.0), "h": atan2(dir.x, dir.y)}
				break
	var cm = w.get("cementerio")
	if cm != null and cm.has_method("map_at"):
		var at: Vector2 = cm.map_at(CEM_CAR.x, CEM_CAR.y)
		var dir: Vector2 = (cm.map_at(CEM_CAR.x, CEM_CAR.y + 1.0) - at).normalized()
		_spots["cementerio"] = {"at": at, "h": atan2(dir.x, dir.y)}
	return _spots

# ---------------- parked ----------------
func _process(dt: float) -> void:
	_clock += dt
	_t -= dt
	if _t <= 0.0:
		_t = 0.5
		_tend()
	_cross_t -= dt
	if _cross_t <= 0.0:
		_cross_t = 0.4
		_crossing()

func _tend() -> void:
	if G == null or G.player == null or not ("cars" in G):
		return
	var all := spots()
	for id in all:
		var at: Vector2 = all[id]["at"]
		var c = cars.get(id)
		if c != null and (not is_instance_valid(c) or c == G.in_car or c.p.distance_to(at) > OFF):
			cars.erase(id)                           # (gone: the one you took is yours now, wherever you leave it)
			gone[id] = int(G.day_n)
			continue
		if c != null:
			continue
		if gone.has(id) and (int(G.day_n) <= int(gone[id]) or G.player.p.distance_to(at) < UNSEEN or G.sees(at)):
			continue                                 # (the first is there from the start; the next, the day after, unseen)
		if G.cars.any(func(o): return is_instance_valid(o) and o.p.distance_to(at) < 3.0):
			continue                                 # (somebody left a car in its spot)
		park(id)

func park(id: String) -> void:
	var s: Dictionary = spots().get(id, {})
	if s.is_empty():
		return
	var c = CarS.new()
	G.add_child(c)
	c.setup(KIND, 0, s["at"], s["h"])
	c.park()
	G.cars.append(c)
	cars[id] = c

## (the self-test, and a game started or loaded: all of them in place now)
func settle() -> void:
	gone.clear()
	_t = 0.0
	_tend()

func is_ours(c) -> bool:
	return c != null and is_instance_valid(c) and String(c.get("kind")) == KIND

## you have just got into a car: one of ours from its spot is gone from there (and Venancio may have seen it go)
func entered(c) -> void:
	if not is_ours(c):
		return
	organ_on = true
	for id in cars.keys():
		if cars[id] == c:
			cars.erase(id)
			gone[id] = int(G.day_n)
			if G.sencillo!=null and G.sencillo.active() and G.sencillo.car==c:
				return  # Venancio handed over the keys himself.
			taken += 1
			if id == "tanatorio":
				if G.venancio!=null: G.venancio.interrupt()
				var v = G.named.get("venancio")
				if v != null and is_instance_valid(v) and v.visible and not v.away and v.p.distance_to(c.p) < SEEN_BY:
					v.bark(Loc.t("fiambre_venancio").pick_random(), 4.5)
			return

# Only the garage edition. Leave the shared mesh and the town's hearses alone.
func dress(model: Node3D) -> void:
	if not model: return
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("edbd67")
	gold.metallic = 0.56
	gold.roughness = 0.26
	for part in model.get_children():
		if not part is MeshInstance3D or not part.mesh: continue
		for i in part.mesh.get_surface_count():
			var mat: Material = part.mesh.surface_get_material(i)
			if mat and mat.resource_name.begins_with("Chrome"):
				part.set_surface_override_material(i,gold)

var _march_until := 0

func march() -> void:
	if Time.get_ticks_msec()<_march_until: return
	_march_until = Time.get_ticks_msec()+2200
	var beat := 0.0
	for note in [[233.1,0.44],[233.1,0.32],[233.1,0.12],[233.1,0.46],[277.2,0.22],[261.6,0.22],[233.1,0.56]]:
		get_tree().create_timer(beat,false).timeout.connect(_brass.bind(note[0],note[1]*0.89))
		beat += note[1]

func _brass(hz: float,duration: float) -> void:
	Sfx.beep(hz,duration,3,-15.0)
	Sfx.beep(hz*0.5,duration,1,-11.0)

# ---------------- its radio ----------------
## the radio button in one of ours: the organ on or off; {} when it is off (and null in any other car: not ours to answer)
func radio_press():
	if G == null or not is_ours(G.in_car):
		return null
	organ_on = not organ_on
	if not organ_on:
		return {}
	return {"name": Loc.t("fiambre_radio"), "about": Loc.t("fiambre_radio_about"), "logo": null, "tracks": []}

## what the music is to be while you drive one of ours ("" for nothing), or null in any other car
func music():
	if G == null or not is_ours(G.in_car):
		return null
	return ORGAN if organ_on else ""

# ---------------- the neighbours ----------------
func _crossing() -> void:
	if G == null or not is_ours(G.in_car) or G.get("npcs") == null:
		return
	var car = G.in_car
	if car.linear_velocity.length() > SLOW or _clock - float(_crossed.get(-1, -99.0)) < GAP:
		return
	for n in G.npcs:
		if not is_instance_valid(n) or n.id != "" or not n.visible or n.away or not (n.state in ["idle", "walk"]) or n.voice == "goat":      # (standing or walking by)
			continue
		if n.is_barking() or n.p.distance_to(car.p) > NEAR:
			continue
		var k: int = n.get_instance_id()
		if _clock - float(_crossed.get(k, -999.0)) < EACH:
			continue
		_crossed[k] = _clock
		_crossed[-1] = _clock
		if not n.walker and n.state == "idle":
			var to: Vector2 = car.p - n.p
			n.h = atan2(to.x, to.y)
		n.bark(Loc.t("fiambre_paso").pick_random(), 3.0)
		return
