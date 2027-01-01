extends RefCounted
## Virginia's bag swings with one hand. Her council papers are on the other.
const Parts = preload("res://scripts/parts.gd")
const GOLD := 0xefbd5c
const LEATHER := 0x3c2030

static func _held(hand, label: String) -> Node3D:
	var prop := Node3D.new()
	prop.name = label
	hand.add_child(prop)
	prop.scale = Vector3.ONE / hand.scale
	return prop

static func _box(holder, colour: int, p: Vector3, size: Vector3) -> void:
	holder.add_child(Parts.part("box", colour, p, size))

static func handbag(n) -> void:
	var bag := _held(n._hl, "Bolso")
	bag.rotation.y = -0.64
	for side in [-1, 1]:
		var handle := Parts.part("box", LEATHER, Vector3(side * 0.075,-0.099,0), Vector3(0.026,0.21,0.025))
		handle.rotation.z = side * 0.50
		bag.add_child(handle)
		_box(bag, GOLD, Vector3(side * 0.118,-0.175,0), Vector3(0.036,0.038,0.034))
	_box(bag, LEATHER, Vector3(0,-0.302,0), Vector3(0.372,0.228,0.142))
	_box(bag, 0x602e41, Vector3(0,-0.24,0.011), Vector3(0.38,0.115,0.15))
	_box(bag, GOLD, Vector3(0,-0.295,0.092), Vector3(0.08,0.045,0.015))
	_box(bag, LEATHER, Vector3(0,-0.295,0.102), Vector3(0.036,0.012,0.012))
	bag.position = Vector3(-0.064,0,0.02) / n._hl.scale
	Parts.merge_under(bag, [], true)

static func accessories(n) -> void:
	handbag(n)
	var wrist := _held(n._hr, "Pulsera")
	for dy in [0.048,0.074]:
		wrist.add_child(Parts.part("cyl", GOLD, Vector3(0,dy,0), Vector3(0.119,0.019,0.119)))
	Parts.merge_under(wrist, [], true)

	var folder := _held(n._hr, "Carpeta")
	folder.position = Vector3(-0.02,-0.06,0.087) / n._hr.scale
	folder.rotation = Vector3(-0.13,1.05,0.21)
	papers(folder)
	folder.hide()

static func papers(folder: Node3D) -> void:
	_box(folder, 0xf6e8cd, Vector3(0,0.012,0), Vector3(0.426,0.31,0.042))
	for side in [-1,1]:
		_box(folder, 0x185356, Vector3(0,0,side * 0.027), Vector3(0.45,0.30,0.013))
	_box(folder, 0xf8dfa1, Vector3(-0.094,0.09,0.036), Vector3(0.166,0.046,0.008))
	_box(folder, GOLD, Vector3(0.131,0,0.036), Vector3(0.016,0.305,0.008))
	_box(folder, 0xc15932, Vector3(0.065,0.174,0), Vector3(0.068,0.038,0.011))
	Parts.merge_under(folder, [], true)
