extends "res://scripts/frentes_n4.gd"
## The neighbour's car in the way in of the concrete frame of the Travesía de Santa Ana (travesia_obra.gd): frentes_n4.gd
## looks after it, as after the others that stand off the street (it comes and goes where you are not looking)

const Obra := preload("res://scripts/travesia_obra.gd")

func pon(world) -> void:
	W = world
	parte = "travesia_obra"
	name = "CocheSantaAna"
	W.add_child(self)

func has_cars() -> bool:
	return true

func makes() -> Array:
	return ["z15", "panda", "julietta", "cuatrolatas"]

func bays() -> int:
	return 1

func wanted(_hour: float) -> int:
	return 1

func bay(_i: int, _kind: String) -> Array:
	var out := Obra.en_travesia(0.0, 1.0) - Obra.B_
	return [Obra.en_travesia(31.2, -2.9), atan2(out.x, out.y)]
