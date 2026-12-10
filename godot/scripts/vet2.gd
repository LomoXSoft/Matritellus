extends Node
## The other veterinary clinic, on the Avenida de la Constitución ("Centro Veterinario Valdeacero": the game's name for
## the real Valdehierro, as the IES's). Its house is an ordinary one of the map (constitucion_88, casas_calles.gd: a shop
## window on its ground floor), left as it is; this only gives it a way in, its hours and its inside (vet2_dentro.gd).
## The user, 10 December 2026: "haz interior con dependiente dentro, pero las galletas girando en su hueco de misión".
## Until then its dog biscuits turned on the pavement before it (perros.gd); now they turn inside, by its counter.
##
## Hours (mine, as the other clinic's sort): Monday to Friday 10:00-14:00 and 17:00-20:30, Saturday 10:00-14:00. In
## Modo Golismeo always open.

const DentroS = preload("res://scripts/vet2_dentro.gd")
const HOUSE := "constitucion_88"
const ALONG := 5.49                 # where its way in is along the house's front (from its north end): its street door ("door .7", casas_calles.gd)
const HOURS := {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]],
	3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0]]}

var W
var dentro                          # its inside (vet2_dentro.gd)
var door: Vector2                   # before its way in, on the pavement
var is_open := false

func build(world, hd: Dictionary) -> void:
	W = world
	name = "Vet2"
	var o := Vector2(hd["o"][0], hd["o"][1])
	var u := Vector2(hd["u"][0], hd["u"][1])
	var out := Vector2(-u.y, u.x)                    # the front faces the avenue, to the west
	var at := o + u * ALONG
	door = at + out * 0.9
	dentro = DentroS.new()
	dentro.build(world, at + out * 0.15, at + out * 1.6, atan2(out.x, out.y))
	world.add_child(self)
	set_open(open_at(0, 11.0))

func open_at(day: int, hour: float) -> bool:
	var game = W.get_parent() if W != null else null
	if game != null and bool(game.get("chavisca")):
		return true
	for span in HOURS.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

func set_open(on: bool) -> void:
	is_open = on
	if dentro != null:
		dentro.open = on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)
