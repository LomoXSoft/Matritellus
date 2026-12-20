extends "res://scripts/recadera_modelo.gd"
## Four-wheel mobility scooter. Model X is forward, Z runs across the axles.
const TYRE := 0.194
const AXLE := 0.558
const TRACK := 0.376
const DECK := 0.236
const SEAT := Vector3(-0.233,0.784,0)
const PIVOT := Vector3(0.555,0.405,0)
const HAND := Vector3(0.35,1.146,0.337)
const VINYL := 0x343338
const TRIM := 0x55575e
const METAL := 0xe1e3df
const BASKET := 0x2a2a31
var paint: int
var shopping: bool
var taken := false
var bay := Transform3D.IDENTITY
var beam := SpotLight3D.new()
var brake_light := Node3D.new()
var _last_speed := 0.0

func _init(colour := 0x295ab5, loaded := false) -> void:
	model = "paseito"
	title = "El Paseíto"
	motor = true
	electric = true
	top_speed = 20.0/3.6
	thrust = Vector2(2.28,1.43)
	wheelbase = 2*AXLE
	saddle = SEAT
	horn_hz = 715
	paint = colour
	shopping = loaded

func uses_bell() -> bool:
	return false

func build(_crate: bool) -> void:
	add_child(frame)
	frame.rotation.y = -PI/2
	_group(frame)
	# Platform, anti-slip ribs, battery, rear fenders and charging socket.
	box(DARK,0,0.153,0,1.36,0.118,0.601)
	box(paint,0,0.177,0,1.08,0.084,0.777)
	box(RUBBER,0.14,0.217,0,0.665,0.038,0.716)
	for i in 9:
		box(TRIM,-0.109+i*0.057,DECK,0,0.013,0.009,0.633)
	box(DARK,-0.411,0.373,0,0.59,0.343,0.574)
	box(TRIM,-0.411,0.536,0,0.61,0.064,0.59)
	ball(paint,-0.51,0.389,0,0.315,0.115,0.502)
	box(paint,AXLE,0.344,0,0.41,0.143,0.57)
	ball(paint,AXLE,0.369,0,0.271,0.082,0.475)
	for s in [-1,1]:
		var z: float = TRACK*s
		for x in [-AXLE,AXLE]:
			ball(paint,x,0.418,z,0.265,0.055,0.137)
			axle(IRON,x,TYRE,0.048,0.298,0.219*s)
		box(RED,-0.778,0.402,z*0.86,0.037,0.058,0.108)
		box(GOLD,0.792,0.391,z*0.87,0.028,0.045,0.092)
		box(METAL,0.023,0.193,z*1.04,0.614,0.018,0.012)
		box(TRIM,-0.199,0.377,s*0.291,0.117,0.087,0.016)
		axle(DARK,-0.199,0.378,0.029,0.032,s*0.299)
	# Seat with a piped edge, adjustable post, padded back and armrests.
	rod(IRON,-0.26,0.511,-0.26,0.675,0.097)
	rod(CHROME,-0.26,0.587,-0.26,0.707,0.073)
	box(DARK,-0.25,0.658,0,0.557,0.076,0.715)
	ball(VINYL,SEAT.x,0.712,0,0.398,0.077,0.476)
	ball(TRIM,SEAT.x,0.708,0,0.402,0.024,0.479)
	box(VINYL,-0.68,1.124,0,0.12,0.414,0.74,0.1)
	ball(VINYL,-0.7,1.279,0,0.094,0.117,0.417)
	ball(TRIM,-0.615,1.165,0,0.069,0.192,0.382)
	for s in [-1,1]:
		rod(DARK,-0.55,0.685,-0.694,1.245,0.028,s*0.275)
		rod(IRON,-0.544,0.664,-0.477,1.032,0.026,s*0.482)
		axle(IRON,-0.544,0.671,0.025,0.222,s*0.387)
		rod(DARK,-0.495,1.012,0.036,1.012,0.031,s*0.482)
		box(VINYL,-0.228,1.053,s*0.482,0.582,0.067,0.116)
		ball(TRIM,-0.228,1.085,s*0.482,0.291,0.024,0.058)
	box(RED,-0.758,1.118,0,0.019,0.055,0.29,0.1)
	P.merge_under(frame)
	_group(brake_light,Vector3.ZERO,frame)
	box(0xff3725,-0.774,1.118,0,0.014,0.044,0.269,0.1)
	brake_light.hide()
	_group(stand,Vector3.ZERO,frame)
	_group(fork,PIVOT,frame)
	rod(DARK,0.555,0.388,0.459,1.152,0.046)
	rod(paint,0.555,0.404,0.491,0.917,0.073)
	rod(CHROME,0.496,0.88,0.473,1.065,0.036)
	axle(DARK,0.411,1.136,0.036,0.78)
	for s in [-1,1]:
		axle(RUBBER,HAND.x,HAND.y,0.041,0.149,(HAND.z-0.017)*s)
		axle(CHROME,HAND.x,HAND.y,0.043,0.013,0.396*s)
		axle(TRIM,HAND.x,1.078,0.015,0.18,0.248*s)
		rod(IRON,0.35,1.078,0.425,1.126,0.016,0.177*s)
	box(DARK,0.41,1.142,0,0.248,0.104,0.287,0.12)
	box(TRIM,0.401,1.195,0,0.181,0.018,0.231,0.12)
	box(0x67e3c9,0.435,1.212,0,0.049,0.01,0.115,0.12)
	ball(GOLD,0.363,1.205,-0.07,0.024,0.013,0.024)
	ball(RED,0.363,1.205,0.07,0.024,0.013,0.024)
	_basket()
	P.merge_under(fork)
	frame.add_child(beam)
	beam.position = Vector3(0.85,0.38,0)
	beam.rotation = Vector3(-0.146,-PI/2,0)
	beam.light_color = Color("fff3dc")
	beam.light_energy = 2.4
	beam.spot_angle = 22
	beam.spot_range = 8.5
	beam.hide()
	_group(frame)
	box(TRIM,0.777,0.38,0,0.094,0.099,0.224)
	box(LIGHT,0.826,0.38,0,0.022,0.071,0.18)
	for x in [-AXLE,AXLE]:
		for s in [-1,1]:
			_wheel(x,s)
	P.thin(self)

func _wheel(x: float, s: float) -> void:
	var z := s*TRACK
	var wheel := Node3D.new()
	wheels.append(wheel)
	_group(wheel,Vector3(x,TYRE,z),frame)
	hoop(RUBBER,x,TYRE,z,TYRE-0.052,0.052)
	axle(DARK,x,TYRE,0.151,0.091,z)
	hoop(METAL,x,TYRE,z+s*0.047,0.12,0.012)
	for j in 5:
		var a := j*TAU/5.0
		box(METAL,x+0.072*cos(a),TYRE+0.072*sin(a),z+s*0.049,0.09,0.035,0.012,a)
	axle(CHROME,x,TYRE,0.052,0.024,z+s*0.057)
	axle(IRON,x,TYRE,0.026,0.013,z+s*0.072)
	P.merge_under(wheel)

func _basket() -> void:
	# Tapered open wire basket, carried by the tiller.
	box(BASKET,0.781,0.628,0,0.405,0.039,0.412)
	box(BASKET,0.583,0.794,0,0.04,0.319,0.153)
	for s in [-1,1]:
		for i in 6:
			var k := i/5.0
			var w := 0.202+0.054*k
			var r := 0.011 if i<5 else 0.021
			rod(BASKET,0.781-w,0.634+k*0.363,0.781+w,0.634+k*0.363,r,s*w)
			axle(BASKET,0.781+s*w,0.634+k*0.363,r,2*w)
		for j in 7:
			var d := (j-3)/3.0
			bar(BASKET,Vector3(0.781+0.202*d,0.631,s*0.202),Vector3(0.781+0.256*d,0.99,s*0.256),0.009)
			if j in [0,6]:
				continue
			bar(BASKET,Vector3(0.781+0.202*s,0.631,d*0.202),Vector3(0.781+0.256*s,0.99,d*0.256),0.009)
	if shopping:
		box(0xb78a58,0.783,0.814,0,0.331,0.319,0.345)
		var bread = ball(0xd99743,0.826,1.033,-0.077,0.078,0.273,0.074)
		bread.rotation.z = -0.293
		for i in 3:
			ball(0xffca71,0.902+i*0.008,1.101+i*0.059,-0.077,0.016,0.012,0.052)
		ball(0xb93022,0.73,0.989,0.08,0.105,0.097,0.1)
		ball(0x6f932f,0.744,1.09,0.093,0.027,0.041,0.07)
		ball(0xe38a21,0.893,0.961,0.116,0.081,0.088,0.084)

func pose(distance: float, _effort: float, steer: float) -> void:
	roll = fposmod(roll-distance/TYRE,TAU)
	fork.rotation.y = steer
	for w in wheels:
		w.rotation = Vector3(0,steer if w.position.x>0 else 0.0,roll)

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(HAND.x,HAND.y,HAND.z*side)-PIVOT)

func seat_rider(person, speed: float, dt := 0.0) -> void:
	person.vis.global_basis = global_basis.scaled(Vector3.ONE*person.size)
	person.vis.global_position = frame.to_global(SEAT)-person.vis.global_basis.y*0.245
	var local: Transform3D = person.inner.global_transform.affine_inverse()
	person._hl.position = local*grip(1)
	person._hr.position = local*grip(-1)
	person._fl.position = local*frame.to_global(Vector3(0.226,DECK+0.126,0.17))
	person._fr.position = local*frame.to_global(Vector3(0.226,DECK+0.126,-0.17))
	brake_light.visible = speed<_last_speed-dt*1.2
	_last_speed = speed

func running(_dt: float, _revs: float, night: bool) -> void:
	beam.visible = night

func unseat(_person) -> void:
	beam.hide()
	brake_light.hide()
	_last_speed = 0.0
