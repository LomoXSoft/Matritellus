extends "res://scripts/mobileta.gd"
## La Rula RR. Each owner keeps the same colours and race number.
enum Livery { BLUE_06, RED_27, GREEN_74 }
const COLOURS := {
	Livery.BLUE_06:  { "base":0x1841aa, "panel":0x388bdf, "stripe":0xffca26, "number":6 },
	Livery.RED_27:   { "base":0xc51f24, "panel":0x282938, "stripe":0xffb534, "number":27 },
	Livery.GREEN_74: { "base":0x159344, "panel":0x11362e, "stripe":0xd7f13d, "number":74 }
}
const LEMON := 0xffca26
const WHITE := 0xfff9e9
const REAR := 0.335
const FRONT := 0.358
const TRACK := 0.647
var front_roll := 0.0
var panel: int

var tuned := false

func _init(livery: Livery = Livery.BLUE_06, competition := false) -> void:
	super("rula")
	var colours: Dictionary = COLOURS[livery]
	paint = colours.base
	panel = colours.panel
	stripe = colours.stripe
	number = colours.number
	title = "La Rula RR"
	top_speed = 60.0 / 3.6
	thrust = Vector2(6.1, 3.75)
	tuned = competition and livery==Livery.BLUE_06
	if tuned:
		title = "Rula RR Mototrucá"
		top_speed = 72.0 / 3.6
		thrust = Vector2(6.7,4.2)
	start_delay = 0.14
	horn_hz = 627.0
	saddle = Vector3(-0.15, 0.953, 0)
	wheelbase = TRACK * 2.0
	bar_height = 1.17

func _plate(side: int) -> void:
	# Leave the silencer clear and read left to right on both sides.
	var cx := -0.29 if side > 0 else -0.346
	box(WHITE, cx, 0.802, 0.137*side, 0.254, 0.135, 0.012, 0.05)
	_race_number(side, cx, 0.803, 0.146)

func build(_crate: bool) -> void:
	add_child(frame)
	frame.rotation.y = -PI/2
	_group(frame)
	# Swingarm, chain and the single rear shock.
	for s in [-1, 1]:
		box(IRON, -0.375, 0.403, 0.087*s, 0.59, 0.067, 0.036, 0.246)
		rod(CHROME, -0.44, 0.742, -0.046, 0.45, 0.024, 0.071*s)
		rod(IRON, -0.16, 0.78, 0.347, 0.92, 0.038, 0.081*s)
		rod(IRON, 0.36, 0.892, 0.215, 0.392, 0.029, 0.081*s)
		rod(IRON, 0.213, 0.39, -0.09, 0.405, 0.024, 0.081*s)
	for dy in [-0.058, 0.058]:
		rod(DARK, -TRACK, REAR+dy, -0.06, 0.47+dy, 0.01, -0.113)
	rod(IRON, -0.3, 0.43, -0.16, 0.767, 0.037)
	for j in 7:
		box(stripe, -0.278+j*0.014, 0.48+j*0.034, 0, 0.105, 0.019, 0.1, -0.38)
	# Cylinder fins, crankcase, expansion chamber and upswept silencer.
	box(DARK, 0.046, 0.553, 0, 0.27, 0.258, 0.185)
	for j in 5:
		box(IRON, 0.111+j*0.007, 0.56+j*0.032, 0, 0.159, 0.017, 0.226, -0.2)
	axle(IRON, -0.012, 0.495, 0.117, 0.252)
	axle(CHROME, -0.012, 0.495, 0.072, 0.265)
	axle(DARK, -0.012, 0.495, 0.042, 0.272)
	rod(0x87523b, 0.172, 0.603, 0.299, 0.523, 0.039, 0.122)
	ball(0xb68051, 0.149, 0.591, 0.15, 0.199, 0.068, 0.062).rotation.z = -0.28
	rod(0x87523b, 0.014, 0.625, -0.511, 0.769, 0.03, 0.143)
	rod(LEMON if tuned else CHROME, -0.426, 0.744, -0.859, 0.885, 0.058, 0.158)
	rod(DARK, -0.843, 0.88, -0.909, 0.901, 0.037, 0.158)
	# Long black saddle rising into the tank, matching plastics and stripe.
	box(paint, -0.566, 0.887, 0, 0.72, 0.06, 0.207, -0.151)
	box(RED, -0.881, 0.9, 0, 0.071, 0.056, 0.139)
	box(DARK, -0.841, 0.816, 0, 0.024, 0.165, 0.14, -0.42)
	box(LEMON, -0.857, 0.808, 0, 0.012, 0.105, 0.119, -0.42)
	box(DARK, -0.315, 0.911, 0, 0.68, 0.089, 0.233, -0.071)
	box(DARK, 0.107, 0.93, 0, 0.246, 0.091, 0.233, 0.31)
	ball(paint, 0.195, 0.876, 0, 0.218, 0.145, 0.154)
	box(DARK, 0.242, 1.021, 0, 0.09, 0.031, 0.071)
	for s in [-1, 1]:
		box(paint, 0.169, 0.794, 0.137*s, 0.429, 0.18, 0.049, 0.31)
		box(panel, 0.24, 0.824, 0.165*s, 0.29, 0.064, 0.007, 0.31)
		box(stripe, 0.128, 0.815, 0.171*s, 0.317, 0.037, 0.006, 0.54)
		box(WHITE, 0.213, 0.761, 0.171*s, 0.21, 0.016, 0.006, 0.54)
		box(paint, -0.303, 0.79, 0.108*s, 0.512, 0.159, 0.053, 0.05)
		_plate(s)
	_merge_shell(frame)
	for s in [1, -1]:
		var peg := P.part("box", DARK, Vector3(-0.093, 0.398, s*0.181), Vector3(0.094, 0.041, 0.162))
		frame.add_child(peg)
		pedals.append(peg)
	_group(stand, Vector3.ZERO, frame)
	bar(IRON, Vector3(-0.147, 0.414, 0.112), Vector3(-0.31, 0.014, 0.296), 0.017)
	box(DARK, -0.31, 0.014, 0.296, 0.088, 0.027, 0.055)
	P.merge_under(stand)
	_group(fork, STEM, frame)
	for s in [-1, 1]:
		rod(CHROME, TRACK, FRONT, 0.366, 1.075, 0.027, 0.088*s)
		rod(GOLD, 0.532, 0.652, 0.366, 1.075, 0.039, 0.088*s)
		rod(paint, 0.643, 0.366, 0.571, 0.548, 0.041, 0.088*s)
		box(paint, 0.338, 1.17, 0.314*s, 0.067, 0.076, 0.168, -0.14)
		box(stripe, 0.375, 1.166, 0.314*s, 0.008, 0.024, 0.146)
	box(paint, 0.62, 0.845, 0, 0.432, 0.054, 0.158, -0.097)
	box(paint, 0.901, 0.846, 0, 0.191, 0.049, 0.16, 0.207)
	box(paint, 0.465, 1.024, 0, 0.09, 0.259, 0.253, 0.244)
	box(WHITE, 0.514, 1.054, 0, 0.032, 0.176, 0.222, 0.244)
	box(DARK, 0.539, 1.027, 0, 0.019, 0.124, 0.195, 0.244)
	box(LIGHT, 0.551, 1.027, 0, 0.016, 0.095, 0.16, 0.244)
	axle(IRON, 0.37, 1.063, 0.035, 0.257)
	bars(0.372, 1.064, 0.388, bar_height-1.064)
	axle(stripe, 0.325, 1.141, 0.026, 0.255)
	_merge_shell(fork)
	_group(mirror, Vector3(0.31, bar_height, 0.213), fork)
	bar(DARK, origin, Vector3(0.335, 1.308, 0.355), 0.011)
	ball(DARK, 0.335, 1.308, 0.355, 0.028, 0.052, 0.081)
	ball(CHROME, 0.32, 1.308, 0.355, 0.017, 0.045, 0.07)
	_merge_shell(mirror)
	_headlight(Vector3(0.59, 1.027, 0))
	_wheel(-TRACK, REAR, frame)
	_wheel(TRACK, FRONT, fork)
	P.thin(self)

func _wheel(x: float, radius: float, parent: Node3D) -> void:
	var wheel := Node3D.new()
	wheels.append(wheel)
	_group(wheel, Vector3(x, radius, 0), parent)
	hoop(RUBBER, x, radius, 0, radius-0.065, 0.055)
	hoop(LEMON if tuned else CHROME, x, radius, 0, radius-0.123, 0.021 if tuned else 0.016)
	for j in 24:
		var a := TAU*j/24.0
		var d := Vector2.from_angle(a)
		var p := Vector2(x, radius) + d*(radius-0.015)
		box(DARK, p.x, p.y, 0.0, 0.031, 0.045, 0.093, a)
		rod(IRON, x, radius, x+d.x*(radius-0.126), radius+d.y*(radius-0.126), 0.006)
	axle(IRON, x, radius, 0.052, 0.183)
	hoop(CHROME, x, radius, 0.062, 0.095, 0.02)
	for j in 5:
		var a := TAU*j/5.0
		rod(CHROME, x, radius, x+0.093*cos(a), radius+0.093*sin(a), 0.013, 0.062)
	P.merge_under(wheel)

func pose(distance: float, _effort: float, steer: float) -> void:
	roll = fposmod(roll - distance / REAR, TAU)
	front_roll = fposmod(front_roll - distance / FRONT, TAU)
	wheels[0].rotation.z = roll
	wheels[1].rotation.z = front_roll
	fork.rotation.y = steer
	if stand.visible:
		beam.hide()
		mirror.rotation.z = 0.0

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(0.273, bar_height, side*0.343) - STEM)
