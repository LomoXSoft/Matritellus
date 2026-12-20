extends "res://scripts/recadera_modelo.gd"
## El Chispas. The rider keeps one foot on the board through a push,
## then brings the other one back on as the electric drive takes over.
enum Finish { CORAL, MINT, HONEY, GRAPE, REPARTO }
const COLOURS := {
	Finish.CORAL: [0x303343, 0xff5142],
	Finish.MINT: [0xe3e6dc, 0x00a992],
	Finish.HONEY: [0x194677, 0xffb426],
	Finish.GRAPE: [0x553599, 0xff82b5],
	Finish.REPARTO: [0x104741, 0xffb521],
}
const HALF := 0.50
const TYRE := 0.131
const BOARD := 0.174
const GRIP := Vector3(0.303, 1.235, 0.277)
const FRONT_FOOT := Vector3(0.096, BOARD, -0.052)
const BACK_FOOT := Vector3(-0.219, BOARD, 0.072)
const PLANTED := Vector3(-0.077, 0, 0.32)
const PUSH_LENGTH := 0.32
var paint: int
var accent: int
var beam := SpotLight3D.new()
var brake_light := Node3D.new()
var push := 0.0
var _lift := 0.0
var _last_speed := 0.0

func _init(finish: Finish = Finish.CORAL) -> void:
	model = "chispas"
	title = "El Chispas"
	motor = true
	electric = true
	paint = COLOURS[finish][0]
	accent = COLOURS[finish][1]
	top_speed = 25.0 / 3.6
	thrust = Vector2(3.55, 1.84)
	wheelbase = HALF * 2.0

func build(_crate: bool) -> void:
	add_child(frame)
	frame.rotation.y = -PI/2
	_group(frame)
	# Rubber deck, battery shell, reflector strips, hinge and rear stays.
	box(paint, -0.045, 0.12, 0, 0.73, 0.085, 0.262)
	box(RUBBER, -0.045, 0.165, 0, 0.718, 0.018, 0.247)
	for j in 9:
		box(IRON, -0.34 + 0.073*j, BOARD, 0, 0.014, 0.004, 0.178, 0.0)
	for s in [-1, 1]:
		box(accent, -0.046, 0.122, 0.132*s, 0.716, 0.028, 0.007)
		box(LIGHT, 0.224, 0.122, 0.137*s, 0.062, 0.021, 0.006)
		if street_decals:
			for j in 3:
				box(LIGHT,-0.27+j*0.058,0.12,0.137*s,0.027,0.068,0.005,-0.47)
		rod(paint, -0.352, 0.14, -HALF, TYRE, 0.027, s*0.063)
		rod(IRON, -HALF, TYRE, -0.596, 0.246, 0.009, s*0.06)
	rod(paint, 0.26, 0.125, 0.47, 0.316, 0.048)
	rod(accent, 0.323, 0.18, 0.394, 0.246, 0.051)
	mud(paint, -HALF, TYRE+0.055, 0.116, 0.30, 2.86)
	box(DARK, -0.648, 0.253, 0, 0.042, 0.063, 0.116, -0.44)
	box(RED, -0.671, 0.263, 0, 0.016, 0.037, 0.097, -0.44)
	P.merge_under(frame)
	_group(brake_light, Vector3.ZERO, frame)
	box(0xff3f18, -0.68, 0.267, 0, 0.014, 0.046, 0.114, -0.44)
	brake_light.hide()
	_group(stand, Vector3.ZERO, frame)
	bar(IRON, Vector3(-0.238,0.12,0.114), Vector3(-0.307,0.014,0.233), 0.013)
	box(RUBBER, -0.307, 0.014, 0.233, 0.069, 0.026, 0.047)
	P.merge_under(stand)

	_group(fork, STEM, frame)
	for s in [-1, 1]:
		rod(paint, HALF, TYRE, 0.464, 0.331, 0.025, s*0.061)
		rod(GOLD, 0.49, 0.155, 0.475, 0.236, 0.012, s*0.087)
	mud(paint, HALF, TYRE+0.055, 0.108, 0.63, 2.95)
	axle(DARK, 0.463, 0.327, 0.047, 0.166)
	axle(accent, 0.463, 0.327, 0.026, 0.179)
	rod(paint, 0.467, 0.323, GRIP.x, GRIP.y, 0.038)
	rod(accent, 0.457, 0.372, 0.444, 0.447, 0.042)
	rod(DARK, 0.443, 0.448, 0.439, 0.474, 0.044)
	rod(accent, 0.331, 1.079, 0.32, 1.144, 0.042)
	# Exposed brake cable loops back into the steering tube.
	var cable := [Vector3(0.35,1.202,0.192), Vector3(0.479,1.095,0.16),
		Vector3(0.493,0.919,0.105), Vector3(0.386,0.803,0.026)]
	for j in cable.size()-1:
		bar(accent, cable[j], cable[j+1], 0.008)
	axle(paint, GRIP.x, GRIP.y, 0.023, 0.678)
	for s in [-1, 1]:
		axle(RUBBER, GRIP.x, GRIP.y, 0.033, 0.162, GRIP.z*s)
		axle(accent, GRIP.x, GRIP.y, 0.034, 0.023, 0.359*s)
		axle(accent, GRIP.x, GRIP.y, 0.036, 0.02, 0.192*s)
	bar(IRON, Vector3(0.31,1.23,0.171), Vector3(0.403,1.205,0.31), 0.012)
	ball(CHROME, 0.312, 1.278, 0.141, 0.042, 0.03, 0.042)
	box(paint, 0.30, 1.236, 0, 0.15, 0.084, 0.139, -0.13)
	box(DARK, 0.288, 1.277, 0, 0.106, 0.009, 0.103, -0.13)
	box(0x7cf2de, 0.286, 1.285, 0, 0.027, 0.006, 0.064, -0.13)
	box(LIGHT, 0.38, 1.228, 0, 0.018, 0.049, 0.103, -0.13)
	P.merge_under(fork)
	fork.add_child(beam)
	beam.position = Vector3(0.414, 1.225, 0) - STEM
	beam.rotation = Vector3(-0.256, -PI/2, 0)
	beam.light_color = Color("e2f5ff")
	beam.light_energy = 2.05
	beam.spot_angle = 19.0
	beam.spot_range = 9.5
	beam.hide()

	for x in [-HALF, HALF]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		_group(wheel, Vector3(x, TYRE, 0), frame if x < 0 else fork)
		hoop(RUBBER, x, TYRE, 0, TYRE-0.037, 0.037)
		axle(IRON, x, TYRE, 0.096, 0.066)
		for s in [-1, 1]:
			hoop(accent, x, TYRE, 0.033*s, 0.082, 0.009)
			for j in 5:
				var a := TAU*j/5.0
				rod(DARK, x, TYRE, x+0.063*cos(a), TYRE+0.063*sin(a), 0.013, 0.034*s)
		axle(CHROME, x, TYRE, 0.032, 0.168)
		P.merge_under(wheel)
	P.thin(self)

func pose(distance: float, effort: float, steer: float) -> void:
	roll = fposmod(roll - distance/TYRE, TAU)
	for w in wheels:
		w.rotation.z = roll
	fork.rotation.y = steer
	# Match the contact patch to the distance actually travelled, even at a wall.
	if effort > 0.0:
		push = minf(1.0, push + distance/PUSH_LENGTH)

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(GRIP.x, GRIP.y, GRIP.z*side) - STEM)

func seat_rider(person, speed: float, dt := 0.0) -> void:
	if speed < 0.08:
		push = 0.0
	elif dt == 0.0 and speed > 1.0:
		# A passing neighbour enters the street already moving.
		push = 1.0
		_lift = 1.0
	elif speed > 1.1:
		push = 1.0
	var braking := speed < _last_speed - dt * 2.0
	brake_light.visible = braking
	_last_speed = speed
	var target := smoothstep(0.12, 1.0, speed) if push >= 1.0 or _lift > 0.0 else 0.0
	_lift = move_toward(_lift, target, dt*3.6)
	var foot := PLANTED - Vector3.RIGHT * PUSH_LENGTH * push
	foot = foot.lerp(BACK_FOOT, _lift)
	foot.y += 0.095 * sin(PI*_lift)
	var pitch := 0.022 + 0.045*speed/top_speed + 0.052*sin(PI*push) - (0.10 if braking else 0.0)
	person.vis.global_basis = (global_basis * Basis(Vector3.RIGHT, pitch)).scaled(Vector3.ONE*person.size)
	person.vis.global_position = frame.to_global(Vector3(-0.121, BOARD+0.052-0.028*sin(PI*push), 0))
	var local: Transform3D = person.inner.global_transform.affine_inverse()
	person._hl.position = local * grip(1.0)
	person._hr.position = local * grip(-1.0)
	person._fr.position = local * frame.to_global(FRONT_FOOT) + Vector3(0,0.13,-0.032)
	person._fl.position = local * frame.to_global(foot) + Vector3(0,0.13,-0.032)

func running(_dt: float, _revs: float, night: bool) -> void:
	beam.visible = night

func unseat(_person) -> void:
	push = 0.0
	_lift = 0.0
	_last_speed = 0.0
	brake_light.hide()
	beam.hide()
