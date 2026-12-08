extends Node
## The petrol stations' prices, a new one every day (the user, 8 Dec 2026: «Que el precio de la gasolina varíe
## aleatoriamente cada día entre 1.19 y 1.99»). A station's script puts one of these under itself and hands it the
## Label3D of each price on its signs with a key of its own (the station and the fuel); when the game's day changes
## (game.day_n) every label shows that day's price for its key: from 1.199 to 1.989, ending in 9 like the real ones.
## The price is drawn from the day and the key, so a day keeps its prices when you load it again, and the two faces of
## one sign (same key) agree. Built by Pretil (autolavado.gd, gasolinera_europa.gd, pedroprix.gd).

const LOW := 119                 # in cents: 1.19 ...
const HIGH := 198                # ... to 1.98 (with the 9 of the thousandth, 1.989: under 1.99)

var labels: Array = []           # [Label3D, key]
var game = null                  # the game (the world's parent), for its day_n
var _day := -9999

## the price of `key` on day `day`, as the sign writes it ("1.459")
static func price(day: int, key: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [key, day])
	var c := rng.randi_range(LOW, HIGH)
	return "%d.%02d9" % [c / 100, c % 100]

## a price label to keep up to date
func add(l: Label3D, key: String) -> void:
	labels.append([l, key])
	l.text = price(_today(), key)

func _today() -> int:
	return int(game.get("day_n")) if game != null and game.get("day_n") != null else 0

func _process(_dt: float) -> void:
	var d := _today()
	if d == _day:
		return
	_day = d
	for e: Array in labels:
		if is_instance_valid(e[0]):
			(e[0] as Label3D).text = price(d, String(e[1]))
