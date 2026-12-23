extends Node3D
## La Recadera. Authored side-on (+X forward), with the wheels, fork and crank
## kept separate when batching the rest of the painted parts.
const P = preload("res://scripts/parts.gd")
# Scale the artwork around ground level. Keep the handling and turning radius
# independent of the illustrated proportions of the riders.
const FRAME_SCALE := 1.12
const RADIUS := 0.351
const CRANK := Vector3(-0.06, 0.314, 0)
const STEM := Vector3(0.39, 0.75, 0)
const SADDLE := Vector3(-0.185, 0.95, 0)
const DARK := 0x23252c
const RUBBER := 0x222128
const IRON := 0x545767
const CHROME := 0xb3c3ca
const LIGHT := 0xfef5d6
const RED := 0xc33422
const OLIVE := 0x174c42
const GOLD := 0xe59029

var frame := Node3D.new()
var fork := Node3D.new()
var stand := Node3D.new()
var wheels: Array[Node3D] = []
var pedals: Array[Node3D] = []
var crank: Node3D
var root: Node3D
var origin := Vector3.ZERO
var roll := 0.0
var phase := 0.0
var street_decals := false
var motor := false
var electric := false
var model := "bici"
var title := "La Recadera"
var thrust := Vector2(3.4, 1.7)
var start_delay := 0.0
var horn_hz := 0.0
var saddle := SADDLE
var rider_pitch := Vector2(0.10, 0.15)
var wheelbase := 1.10
var top_speed := 20.0 / 3.6

## Common drivetrain for town riding and both racers. The caller resolves
## contact with the street or the temporary course, then seats the rider.
func drive_step(state, dt: float, at: Vector2, heading: float, input: float, turn: float, driving: bool, braking: bool) -> float:
	var cap := top_speed
	var f := Vector2(sin(heading), cos(heading))
	var axle := f * (wheelbase * 0.5)
	var grade := clampf((MapData.foot(at + axle) - MapData.foot(at - axle)) / wheelbase, -0.22, 0.22)
	state.slope = lerpf(state.slope, atan(grade), 1.0 - exp(-10.0 * dt))
	var ratio: float = state.speed / cap
	var drive := lerpf(thrust.x, thrust.y, ratio)
	var resistance: float = 0.49 + 0.0105 * state.speed * state.speed if motor else 0.38 + 0.033 * state.speed * state.speed
	if state.speed > 0.0 or driving:
		state.speed = clampf(state.speed + dt * ((drive * input if driving else 0.0) - resistance - grade * 8.5), 0.0, cap)
	if braking:
		state.speed = move_toward(state.speed, 0.0, (9.5 if motor else 7.8) * dt)
	state.steer = lerpf(state.steer, clampf(turn, -1.0, 1.0) * lerpf(0.65, 0.155 if motor and not electric else 0.31, ratio), 1.0 - exp(-9.0 * dt))
	# Pivot on the planted foot at walking pace, even when a wall stops the wheel.
	# Ground probes use the real axle spacing, steering keeps its original tuning.
	var steering_base := wheelbase / frame.scale.x
	var yaw_rate := lerpf(turn * 1.65, float(state.speed) * tan(state.steer) / steering_base, smoothstep(0.0, 1.65, state.speed))
	return yaw_rate

func uses_bell() -> bool:
	return not motor or electric

## Both the player and passing neighbours hold the actual grips and footrests.
func seat_rider(person, speed: float, _dt := 0.0) -> void:
	var body := global_basis * Basis(Vector3.RIGHT, lerpf(rider_pitch.x, rider_pitch.y, speed / top_speed))
	person.vis.global_basis = body.scaled(Vector3.ONE * person.size)
	# The lower part of the flared outfit straddles the saddle.
	var hip := 0.36 if motor else 0.405
	person.vis.global_position = frame.to_global(saddle) - person.vis.global_basis.y * hip
	var local: Transform3D = person.inner.global_transform.affine_inverse()
	person._hl.position = local * grip(1.0)
	person._hr.position = local * grip(-1.0)
	for i in 2:
		var foot: Node3D = person._fl if i == 0 else person._fr
		var contact := pedals[i].global_position
		if i == 0:
			contact = contact.lerp(to_global(Vector3(-0.4, 0, -0.06)), 1.0 - smoothstep(0.0, 0.95, speed))
		foot.position = local * contact + Vector3(0, 0.135, -0.035)

func _build_frame() -> void:
	add_child(frame)
	frame.rotation.y = -PI/2
	frame.scale = Vector3.ONE * FRAME_SCALE
	wheelbase *= FRAME_SCALE
	_group(frame)

func build(crate: bool) -> void:
	_build_frame()
	for a in [[-0.55, 0.351, -0.21, 0.84], [-0.55, 0.351, -0.06, 0.314], [-0.06, 0.314, -0.21, 0.84], [-0.06, 0.314, 0.392, 0.75], [-0.21, 0.83, 0.337, 0.884], [0.39, 0.74, 0.306, 0.974]]:
		rod(OLIVE, a[0], a[1], a[2], a[3], 0.019)
	for i in [-1, 1]:
		rod(CHROME, -0.55, 0.351, -0.906, 0.537, 0.008, 0.047*i)
	rod(CHROME, -0.21, 0.84, -0.235, 0.923, 0.016)
	ball(0x392622, -0.231, 0.925, 0, 0.13, 0.04, 0.096)
	rod(GOLD, 0.107, 0.487, 0.243, 0.608, 0.007, 0.021)
	box(RED, -0.941, 0.58, 0, 0.034, 0.061, 0.07)
	axle(IRON, -0.06, 0.314, 0.091, 0.14)
	rod(IRON, -0.55, 0.351, -0.07, 0.314, 0.034, 0.062)
	mud(CHROME, -0.55, 0.406, 0.071, 0.7, 3.54)
	basket(-0.82, 0.779, crate)
	P.merge_under(frame)

	_group(stand, Vector3.ZERO, frame)
	bar(IRON, Vector3(-0.24, 0.32, 0), Vector3(-0.33, 0.02, 0.22), 0.013)
	box(DARK, -0.33, 0.018, 0.22, 0.07, 0.02, 0.05)
	P.merge_under(stand)

	_group(fork, STEM, frame)
	for i in [-1, 1]:
		rod(CHROME, 0.55, 0.351, 0.894, 0.527, 0.008, 0.047*i)
		rod(OLIVE, 0.55, 0.351, 0.387, 0.75, 0.015, 0.045*i)
	rod(CHROME, 0.306, 0.97, 0.294, 1.05, 0.017)
	bars(0.294, 1.05, 0.365, 0.075)
	bar(IRON, Vector3(0.408, 0.833, 0), Vector3(0.508, 0.833, 0), 0.051)
	bar(LIGHT, Vector3(0.508, 0.833, 0), Vector3(0.521, 0.833, 0), 0.043)
	ball(CHROME, 0.247, 1.167, -0.20, 0.04, 0.035, 0.04)
	mud(CHROME, 0.55, 0.406, 0.071, 0.15, 3.54)
	if not crate:
		for s in [-1, 1]:
			var z = s*0.185
			var bag = 0x91af78 if s==1 else 0xe9c1b0
			for dx in [-0.059, 0.059]:
				rod(bag, 0.22, 1.135, 0.36+dx, 0.97, 0.012, z)
			ball(bag, 0.364, 0.888, z, 0.105, 0.147, 0.072)
			if s==1:
				ball(0xd89044, 0.415, 1.07, z, 0.054, 0.165, 0.05).rotation.z = -0.32
				for j in 3:rod(LIGHT, 0.391+0.018*j, 1.07+0.044*j, 0.439+0.018*j, 1.056+0.044*j, 0.006, z+0.045)
	P.merge_under(fork)
	for x in [-0.55, 0.55]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		_group(wheel, Vector3(x, RADIUS, 0), frame if x<0 else fork)
		hoop(RUBBER, x, RADIUS, 0, 0.327, 0.024)
		hoop(CHROME, x, RADIUS, 0, 0.304, 0.014)
		for j in 22:
			var a := TAU*j/22.0
			rod(IRON, x, RADIUS, x+cos(a)*0.3, RADIUS+sin(a)*0.3, 0.005)
		axle(CHROME, x, RADIUS, 0.063, 0.078)
		axle(IRON, x, RADIUS, 0.028, 0.098)
		box(GOLD, x+0.239, RADIUS, 0, 0.059, 0.02, 0.015)
		P.merge_under(wheel)
	crank = Node3D.new()
	_group(crank, CRANK, frame)
	for sign_x in [1, -1]:
		rod(CHROME, -0.06, 0.314, -0.06+sign_x*0.16, 0.314, 0.014, 0.1*sign_x)
	P.merge_under(crank)
	for sign_x in [1, -1]:
		var pedal := P.part("box", DARK, Vector3(0.16*sign_x, 0, 0.18*sign_x), Vector3(0.099, 0.026, 0.153))
		crank.add_child(pedal)
		pedals.append(pedal)
	pose(0.0, 0.0, 0.0)
	P.thin(self)

func pose(distance: float, effort: float, steer: float) -> void:
	roll = fposmod(roll - distance / (RADIUS * FRAME_SCALE), TAU)
	for w in wheels:
		w.rotation.z = roll
	phase = fposmod(phase - distance * effort * TAU / 4.1, TAU)
	crank.rotation.z = phase
	for p in pedals:
		p.rotation.z = -phase
	fork.rotation.y = steer

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(0.22, 1.125, side * 0.32) - STEM)

func _group(node: Node3D, pivot := Vector3.ZERO, parent: Node3D = null) -> void:
	if parent != null:
		parent.add_child(node)
		node.position = pivot - (STEM if parent == fork else Vector3.ZERO)
	origin = pivot
	root = node

func part(k, c, p, sc):
	var m = P.part(k, c, p-origin, sc)
	root.add_child(m)
	return m

func box(c, x, y, z, w, h, d, a = 0.):
	var m = part("box", c, Vector3(x, y, z), Vector3(w, h, d))
	m.rotation.z = a
	return m

func ball(c, x, y, z, w, h, d):
	return part("ball", c, Vector3(x, y, z), Vector3(w, h, d))

func bar(c, a, b, r):
	var v = b-a
	var m = part("cyl", c, (a+b)*0.5, Vector3(r, v.length(), r))
	m.quaternion = Quaternion(Vector3.UP, v.normalized())
	return m

func rod(c, x, y, u, v, r, z = 0.):
	return bar(c, Vector3(x, y, z), Vector3(u, v, z), r)

func axle(c, x, y, r, w, z = 0.):
	return bar(c, Vector3(x, y, z-w/2.), Vector3(x, y, z+w/2.), r)

func hoop(c, x, y, z, r, w):
	var t = TorusMesh.new()
	t.inner_radius = r-w
	t.outer_radius = r+w
	t.rings = 36
	t.ring_segments = 8
	var m = MeshInstance3D.new()
	m.mesh = t
	m.position = Vector3(x, y, z)-origin
	m.rotation.x = PI/2.
	m.material_override = P.mat(c)
	root.add_child(m)

func mud(c, x, r, w, start = -0.25, end = 2.98):
	for i in 17:
		var a = lerp(start, end, (i+0.5)/17.)
		box(c, x+cos(a)*r, r-0.055+sin(a)*r, 0, r*(end-start)/16.5, 0.025, w, a+PI/2.)

func bars(x, y, width, high = 0.11):
	for s in [-1, 1]:
		bar(CHROME, Vector3(x, y, 0), Vector3(x-0.04, y+high, s*width*0.64), 0.015)
		bar(DARK, Vector3(x-0.04, y+high, s*width*0.64), Vector3(x-0.107, y+high, s*width), 0.022)
		bar(IRON, Vector3(x-0.04, y+high-0.012, s*width*0.66), Vector3(x-0.03, y+high-0.055, s*width*0.97), 0.009)

func basket(x, y, crate):
	box(0xb7804c, x, y, 0, 0.49, 0.032, 0.36)
	for i in [-1, 1]:
		box(0x825127, x, y+0.017, i*0.153, 0.48, 0.008, 0.007)
		rod(IRON, x-0.16, y, -0.55, 0.355, 0.012, i*0.096)
		rod(IRON, x+0.20, y, -0.55, 0.355, 0.012, i*0.096)
		if crate:
			for k in 3:
				box(0xb94a25, x, y+0.05+k*0.067, i*0.175, 0.48, 0.045, 0.02)
				box(0xc95f2f, x+i*0.23, y+0.05+k*0.067, 0, 0.02, 0.045, 0.35)
			for j in [-1, 0, 1]:
				box(0x9f351c, x+j*0.211, y+0.12, i*0.169, 0.034, 0.22, 0.026)
	if crate:
		for i in range(4):
			for j in range(3):
				var u = x-0.153+i*0.103
				var v = -0.099+j*0.10
				var h = y+0.196+0.018*sin(i*3+j)
				ball([0xdf3922, 0xee8d24, 0xb7bf43][(i+j)%3], u, h, v, 0.055, 0.057, 0.055)
				ball(OLIVE, u, h+0.052, v, 0.023, 0.009, 0.023)
	for i in [-1, 1]:
		var a = x+0.143*i
		var b = y+(0.255 if crate else 0.026)
		var cord = 0xe9bd79 if crate else DARK
		var rr = 0.009 if crate else 0.006
		bar(cord, Vector3(a, b, -0.19), Vector3(a, b, 0.19), rr)
		for j in [-1, 1]:
			rod(cord, a, b, a, y-0.032, rr, j*0.19)
		bar(cord, Vector3(a, y-0.032, -0.19), Vector3(a, y-0.032, 0.19), rr)
		rod(cord, a, y+0.008, a+0.046, y-0.058, 0.006, 0.19)
