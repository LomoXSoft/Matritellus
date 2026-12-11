extends Node
## The lights of the places (shop and hall interiors, houses, garages) cut off beyond a distance from the camera.
## (Optimización, 10 Dec 2026, plan step 1: about 215 of them stay lit day and night all over the town, each on the big
## merged house meshes around it -- on the user's phone, driving in Baja, 41 → 29-34 ms a frame without them.)
## Each light's own `visible` stays its place's (they switch them on and off as they open and shut): only Light3D's
## distance fade is set. A place's lights are cut together, from max(30 m, how far apart they are + 20 m), so that from
## anywhere inside a big hall (the sports hall, the Sala Cavernas, the Mercamona) none of its own goes out.
## Not touched: the sun, the lanterns of lights.gd (by day they are off; at night they follow you), the cars' lights,
## and any light that already has its own fade. `--luces-siempre`: as before.

static var ON: bool = not OS.get_cmdline_user_args().has("--luces-siempre")
const MIN_BEGIN := 30.0
const PAD := 20.0
const FADE := 10.0
const SKIP := ["lights.gd", "car.gd"]

var groups := {}                # the place (nearest node with a script) → its lights
var _pending: Array = []
var cut := 0                    # (how many lights have been given the fade: for the tests)

func _ready() -> void:
	if not ON:
		return
	get_tree().node_added.connect(_added)
	for l in get_tree().root.find_children("*", "Light3D", true, false):
		_added(l)

func _added(n: Node) -> void:
	if n is Light3D and not (n is DirectionalLight3D):
		_pending.append(n)
		set_process(true)

## (a frame later: by then the place has put its light where it goes)
func _process(_dt: float) -> void:
	set_process(false)
	var touched := {}
	for l in _pending:
		if not is_instance_valid(l) or not (l as Node).is_inside_tree() or (l as Light3D).distance_fade_enabled:
			continue
		var place: Node = (l as Node).get_parent()
		while place != null and place.get_script() == null:
			place = place.get_parent()
		if place == null or place.get_script().resource_path.get_file() in SKIP:
			continue
		if not groups.has(place):
			groups[place] = []
		groups[place].append(l)
		touched[place] = true
	_pending.clear()
	for place in touched:
		var ls: Array = (groups[place] as Array).filter(func(x): return is_instance_valid(x) and (x as Node).is_inside_tree())
		groups[place] = ls
		var spread := 0.0
		for i in range(ls.size()):
			for j in range(i + 1, ls.size()):
				spread = maxf(spread, (ls[i] as Node3D).global_position.distance_to((ls[j] as Node3D).global_position))
		var begin := maxf(MIN_BEGIN, spread + PAD) if ls.size() > 1 else MIN_BEGIN
		for l in ls:
			var lt := l as Light3D
			if not lt.distance_fade_enabled:
				cut += 1
			lt.distance_fade_enabled = true
			lt.distance_fade_begin = begin
			lt.distance_fade_length = FADE
