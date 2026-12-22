extends "res://scripts/recadera_modelo.gd"
## Shared motorised two-wheeler parts and riding animation.
# Top, upper right, lower right, bottom, lower left, upper left, middle.
const DIGITS := ["abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc", "abcdefg", "abcdfg"]
var number := 0
const AVISPINO := "avispino"
var paint := 0x7d919e
var factory_paint := -1
var metallic := false
var stripe := 0x195483
var bar_height := 1.145
var _rolling := false
var _nod := 0.0
const TYRE := 0.294
var mirror := Node3D.new()
var beam := SpotLight3D.new()
var shake := 0.0

func _init(kind := "mobileta") -> void:
	model = kind
	motor = true
	title = "La Mobileta"
	top_speed = 40.0 / 3.6
	thrust = Vector2(3.8, 1.85)
	horn_hz = 445.0
	start_delay = 0.36
	saddle = Vector3(-0.255, 0.817, 0)
	if model == AVISPINO:
		title = "El Avispino"
		top_speed = 45.0 / 3.6
		thrust = Vector2(4.85, 2.26)
		horn_hz = 539.0
		start_delay = 0.20
		paint = 0xc32a1e
		stripe = 0xffd285
		bar_height = 1.102

# Keep just the painted panels as a separate surface in the merged
# frame. Override that surface per instance, preserving decals and trim.
func _merge_shell(group: Node3D) -> void:
	factory_paint = paint
	P.merge_under(group,[],false,P.mat(factory_paint))

static func coat(target: Node3D,original: int,colour: int,metal: bool) -> void:
	var base := P.mat(original)
	var finish := P.mat(colour)
	if metal:
		finish = finish.duplicate()
		finish.metallic = 0.62
		finish.roughness = 0.24
		finish.clearcoat_enabled = true
		finish.clearcoat = 0.75
	for mi in target.find_children("*","MeshInstance3D",true,false):
		if not mi.mesh:
			continue
		if mi.material_override==base or mi.has_meta("body_paint"):
			mi.set_meta("body_paint",true)
			mi.material_override = finish
			continue
		for surface in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(surface)==base:
				mi.set_surface_override_material(surface,finish)

func repaint(colour: int,metal := false) -> void:
	coat(self,factory_paint,colour,metal)
	paint = colour
	metallic = metal

func build(_crate: bool) -> void:
	add_child(frame)
	frame.rotation.y = -PI/2
	_group(frame)
	mud(paint, -0.556, 0.349, 0.112, 0.75, 3.55)
	rod(paint, -0.35, 0.72, -0.237, 0.36, 0.076)
	rod(paint, 0.44, 0.662, 0.346, 0.976, 0.064)
	if model == AVISPINO:
		# The low U-shaped frame leaves the step open above the engine.
		rod(paint, -0.24, 0.377, 0.049, 0.377, 0.049)
		rod(paint, 0.04, 0.377, 0.203, 0.46, 0.049)
		rod(paint, 0.193, 0.459, 0.37, 0.796, 0.049)
	else:
		rod(paint, -0.18, 0.377, 0.379, 0.812, 0.082)
	box(paint, -0.051, 0.317, 0, 0.478, 0.128, 0.205)
	box(paint, -0.407, 0.618, 0, 0.349, 0.18, 0.158)
	box(paint, -0.331, 0.476, 0, 0.194, 0.22, 0.158, 0.23)
	for s in [-1, 1]:
		rod(IRON, -0.55, 0.29, -0.06, 0.31, 0.023, s*0.071)
		rod(CHROME, -0.54, 0.29, -0.38, 0.683, 0.025, s*0.075)
		rod(DARK, -0.5, 0.4, -0.452, 0.52, 0.028, s*0.075)
		if model != AVISPINO:
			rod(stripe, -0.126, 0.428, 0.344, 0.79, 0.023, s*0.079)
			rod(LIGHT, 0.09, 0.595, 0.25, 0.718, 0.005, s*0.102)
		box(stripe, -0.069, 0.316, s*0.104, 0.371, 0.038, 0.006)
		box(LIGHT, -0.066, 0.317, s*0.108, 0.174, 0.008, 0.003)
		box(LIGHT, -0.413, 0.73, s*0.115, 0.459, 0.007, 0.005, 0.026)
		box(DARK, -0.41, 0.648, s*0.084, 0.162, 0.042, 0.005)
		box(LIGHT, -0.409, 0.648, s*0.088, 0.085, 0.011, 0.005)
		if street_decals:
			for j in 3:
				box(stripe,-0.46+j*0.066,0.574,s*0.082,0.035,0.075,0.005,-0.44)
	axle(IRON, -0.215, 0.304, 0.094, 0.254)
	axle(CHROME, -0.215, 0.304, 0.061, 0.27)
	rod(IRON, -0.48, 0.172, 0.07, 0.15, 0.033, 0.103)
	rod(DARK, 0.07, 0.15, 0.174, 0.254, 0.028, 0.103)
	rod(CHROME, -0.57, 0.179, -0.23, 0.169, 0.041, 0.108)
	box(0x302a2b, -0.408, 0.763, 0, 0.479, 0.106, 0.227, 0.026)
	ball(0x302a2b, -0.162, 0.771, 0, 0.066, 0.049, 0.107)
	rod(IRON, -0.553, 0.298, -0.682, 0.56, 0.009, 0.071)
	box(RED, -0.765, 0.558, 0, 0.073, 0.06, 0.12)
	rod(CHROME, -0.72, 0.537, -0.586, 0.673, 0.012)
	_merge_shell(frame)
	for s in [1, -1]:
		var peg := P.part("box", DARK, Vector3(0.013, 0.269, s*0.18), Vector3(0.097, 0.04, 0.156))
		frame.add_child(peg)
		pedals.append(peg)
	_group(stand, Vector3.ZERO, frame)
	for s in [-1, 1]:
		bar(IRON, Vector3(-0.14, 0.29, 0), Vector3(-0.23, 0.02, s*0.16), 0.013)
		box(DARK, -0.23, 0.018, s*0.16, 0.07, 0.02, 0.05)
	P.merge_under(stand)
	_group(fork, STEM, frame)
	for s in [-1, 1]:
		rod(CHROME, 0.556, 0.294, 0.463, 0.628, 0.025, s*0.065)
		rod(GOLD if model == AVISPINO else paint, 0.531, 0.39, 0.45, 0.676, 0.032, s*0.065)
		rod(paint, 0.452, 0.667, 0.362, 0.973, 0.033, s*0.065)
	mud(paint, 0.556, 0.349, 0.112, 0.12, 3.55)
	rod(CHROME, 0.35, 0.968, 0.35, 1.036, 0.016)
	bars(0.35, 1.017, 0.328, bar_height - 1.017)
	if model == AVISPINO:
		box(paint, 0.425, 0.953, 0, 0.179, 0.129, 0.189)
		box(CHROME, 0.517, 0.953, 0, 0.014, 0.098, 0.162)
		box(LIGHT, 0.526, 0.953, 0, 0.01, 0.081, 0.142)
	else:
		rod(IRON, 0.388, 0.927, 0.488, 0.927, 0.077)
		rod(LIGHT, 0.488, 0.927, 0.501, 0.927, 0.065)
	_merge_shell(fork)
	_group(mirror, Vector3(0.32, bar_height, 0.207), fork)
	bar(CHROME, origin, Vector3(0.415, 1.365, 0.332), 0.011)
	ball(DARK, 0.415, 1.365, 0.332, 0.034, 0.067, 0.067)
	ball(CHROME, 0.395, 1.365, 0.332, 0.018, 0.059, 0.059)
	_merge_shell(mirror)
	_headlight(Vector3(0.54, 0.953, 0) if model == AVISPINO else Vector3(0.51, 0.927, 0))
	for x in [-0.556, 0.556]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		_group(wheel, Vector3(x, TYRE, 0), frame if x<0 else fork)
		hoop(RUBBER, x, TYRE, 0, 0.253, 0.041)
		hoop(CHROME, x, TYRE, 0, 0.214, 0.014)
		var count := 6 if model == AVISPINO else 20
		for j in count:
			var a := TAU*j/count
			rod(CHROME if model == AVISPINO else IRON, x, TYRE, x+cos(a)*0.207, TYRE+sin(a)*0.207, 0.016 if model == AVISPINO else 0.005)
		axle(CHROME, x, TYRE, 0.053, 0.111)
		axle(IRON, x, TYRE, 0.024, 0.127)
		P.merge_under(wheel)
	P.thin(self)

func _race_number(side: int, cx: float, cy: float, depth: float) -> void:
	var digits := "%02d" % number
	for i in 2:
		var segments: String = DIGITS[int(digits[i])]
		var x := cx + (i*2-1)*0.043*side
		var z := depth*side
		for j in 3:
			if "agd"[j] in segments:
				box(DARK, x, cy+(1-j)*0.044, z, 0.068, 0.015, 0.006)
		for j in 2:
			var y := cy+(1-2*j)*0.022
			if "fe"[j] in segments:
				box(DARK, x-0.027*side, y, z, 0.016, 0.045, 0.006)
			if "bc"[j] in segments:
				box(DARK, x+0.027*side, y, z, 0.016, 0.045, 0.006)

func _headlight(at: Vector3) -> void:
	fork.add_child(beam)
	beam.position = at - STEM
	beam.rotation = Vector3(-0.18, -PI/2, 0)
	beam.light_color = Color("fff0c1")
	beam.light_energy = 2.4
	beam.spot_angle = 24
	beam.spot_range = 13
	beam.hide()

func pose(distance: float, _effort: float, steer: float) -> void:
	roll = fposmod(roll - distance / TYRE, TAU)
	for w in wheels:
		w.rotation.z = roll
	fork.rotation.y = steer
	if stand.visible:
		beam.hide()
		mirror.rotation.z = 0.0

# The chassis and rider settle together. Keep the tyres on the road, including
# on variants with different radii and a front wheel parented to the fork.
var _rest_y: Array[float] = []
func suspension(drop: float) -> void:
	if _rest_y.is_empty():
		if drop == 0.0:
			return
		for wheel in wheels:
			_rest_y.append(wheel.position.y)
	for i in wheels.size():
		wheels[i].position.y = _rest_y[i] + drop
	if drop == 0.0:
		_rest_y.clear()

func running(dt: float, revs: float, night: bool) -> void:
	shake = fposmod(shake + dt * (48.0 + revs * 24.0), TAU)
	mirror.rotation.z = (0.034 - 0.018 * revs) * sin(shake)
	beam.visible = night

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(0.279, bar_height, side * 0.287) - STEM)

func seat_rider(person, speed: float, dt := 0.0) -> void:
	super.seat_rider(person, speed, dt)
	if model != AVISPINO:
		return
	# One small chin lift when the foot touches down, never on a cold start.
	if speed > 1.5:
		_rolling = true
	elif _rolling and speed < 0.25:
		_rolling = false
		_nod = 0.48
	_nod = maxf(0.0, _nod - dt)
	person.neck.rotation.x = -0.17 * sin(PI * _nod / 0.48)

func unseat(person) -> void:
	if model == AVISPINO:
		_rolling = false
		_nod = 0.0
		person.neck.rotation.x = 0.0
