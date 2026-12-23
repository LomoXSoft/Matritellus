extends "res://scripts/mobileta.gd"
## La Apreta RS. The fairing, twin lights and mirrors stay on the chassis
## when the clip-ons and front mudguard turn.
enum Livery { GRAPHITE_50, PEARL_12, VIOLET_93 }
const COLOURS := {
	Livery.GRAPHITE_50: [0x2a2a36, 0xe23323, 0xffb629, 50],
	Livery.PEARL_12: [0xd3d9df, 0x1566ba, 0x40d8e0, 12],
	Livery.VIOLET_93: [0x57358c, 0xff8440, 0xf6d852, 93],
}
const HALF := 0.665
const LENS := 0xfff8d3
const SCREEN := 0x344962
var trim: int

func _init(livery: Livery = Livery.GRAPHITE_50) -> void:
	super("apreta")
	var colours: Array = COLOURS[livery]
	paint = colours[0]
	stripe = colours[1]
	trim = colours[2]
	number = colours[3]
	title = "La Apreta RS"
	top_speed = 72.0 / 3.6
	thrust = Vector2(5.55, 5.25)
	start_delay = 0.24
	horn_hz = 572.0
	saddle = Vector3(-0.233, 0.814, 0)
	rider_pitch = Vector2(0.23, 0.58)
	wheelbase = HALF * 2.0
	bar_height = 0.969

# Each section gives x, bottom, top and half-width. Join the bevelled
# sections into one solid, with a flat normal on each facet.
func _shell(colour: int, sections: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var last := 0
	for i in sections.size():
		var a: Array = sections[i]
		var h: float = a[2] - a[1]
		var cur := i * 8
		for p in [Vector2(-0.62,0), Vector2(0.62,0), Vector2(1,0.22), Vector2(1,0.76),
				Vector2(0.65,1), Vector2(-0.65,1), Vector2(-1,0.76), Vector2(-1,0.22)]:
			st.add_vertex(Vector3(a[0], a[1]+p.y*h, a[3]*p.x) - origin)
		if i > 0:
			for j in 8:
				var k := (j+1)%8
				for idx in [last+j,last+k,cur+k, last+j,cur+k,cur+j]:
					st.add_index(idx)
		last = cur
	for j in range(1,7):
		for idx in [0,j+1,j, last,last+j,last+j+1]:
			st.add_index(idx)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = P.mat(colour)
	root.add_child(mi)

func build(_crate: bool) -> void:
	_build_frame()
	# Exposed alloy swingarm, chain and underseat exhaust.
	for s in [-1,1]:
		box(IRON,-0.397,0.36,0.099*s,0.56,0.072,0.037,0.242)
		rod(CHROME,-0.48,0.62,-0.125,0.395,0.026,0.09*s)
		rod(CHROME,-0.16,0.415,0.326,0.84,0.055,0.106*s)
		rod(IRON,-0.65,0.294,-0.365,0.43,0.018,0.101*s)
	for dy in [-0.061,0.061]:
		rod(DARK,-HALF,TYRE+dy,-0.128,0.415+dy,0.009,-0.124)
	axle(IRON,-0.064,0.465,0.13,0.276)
	axle(CHROME,-0.064,0.465,0.085,0.29)
	rod(IRON,-0.26,0.473,-0.54,0.737,0.039,0.116)
	rod(CHROME,-0.49,0.715,-0.897,0.824,0.055,0.058)
	rod(DARK,-0.87,0.819,-0.919,0.831,0.041,0.058)
	box(DARK,-0.165,0.645,0,0.184,0.246,0.203,-0.21)
	rod(IRON,-0.486,0.384,-0.346,0.649,0.038)
	for j in 6:
		box(stripe,-0.46+j*0.018,0.43+j*0.034,0,0.103,0.018,0.105,-0.48)
	box(stripe,-HALF+0.083,TYRE+0.053,0.066,0.042,0.084,0.032,-0.46)
	# Stepped seat, pointed tail and tank.
	_shell(paint,[[-0.94,0.88,0.941,0.074],[-0.717,0.762,0.926,0.142],[-0.593,0.701,0.877,0.14],[-0.388,0.605,0.775,0.14],[-0.20,0.56,0.762,0.126]])
	_shell(DARK,[[-0.796,0.91,0.957,0.122],[-0.593,0.85,0.922,0.153],[-0.388,0.741,0.819,0.151],[-0.124,0.743,0.814,0.146],[0.012,0.806,0.862,0.115]])
	_shell(paint,[[-0.136,0.68,0.812,0.107],[0.008,0.64,0.977,0.178],[0.156,0.681,1.005,0.189],[0.311,0.804,0.929,0.12]])
	box(CHROME,0.098,1.003,0,0.088,0.016,0.081,0.16)
	box(RED,-0.938,0.909,0,0.024,0.041,0.14)
	rod(DARK,-0.738,0.817,-0.913,0.664,0.018)
	box(DARK,-0.928,0.664,0,0.023,0.124,0.162,-0.34)
	box(0xfac23a,-0.944,0.669,0,0.012,0.099,0.136,-0.34)
	# Belly pan, side scoops, pointed nose and smoked screen.
	_shell(stripe,[[-0.373,0.264,0.339,0.103],[-0.14,0.184,0.391,0.17],[0.227,0.184,0.439,0.174],[0.34,0.346,0.5,0.139]])
	_shell(paint,[[-0.223,0.312,0.45,0.14],[-0.036,0.284,0.69,0.189],[0.282,0.302,0.832,0.189],[0.433,0.613,0.861,0.172],[0.56,0.747,0.895,0.134]])
	_shell(paint,[[0.317,0.711,0.825,0.126],[0.505,0.705,0.966,0.217],[0.693,0.764,0.946,0.181],[0.819,0.847,0.878,0.07]])
	_shell(SCREEN,[[0.357,1.093,1.121,0.119],[0.492,0.941,1.062,0.173],[0.706,0.899,0.934,0.113]])
	for s in [-1,1]:
		box(stripe,-0.623,0.816,0.143*s,0.342,0.035,0.017,-0.308)
		box(trim,-0.585,0.775,0.145*s,0.224,0.012,0.014,-0.308)
		box(stripe,0.13,0.593,0.192*s,0.491,0.097,0.013,0.53)
		box(trim,0.2,0.584,0.2*s,0.293,0.019,0.01,0.53)
		for j in 3:
			box(0x171820,0.203+0.052*j,0.44+0.027*j,0.195*s,0.025,0.107,0.009,-0.38)
		box(0xfff9e9,0.036,0.423,0.205*s,0.207,0.125,0.012,0.045)
		_race_number(s,0.036,0.423,0.215)
		box(stripe,0.54,0.827,0.218*s,0.125,0.033,0.016,0.21)
		var eye = ball(DARK,0.746,0.857,0.101*s,0.089,0.058,0.089)
		eye.rotation.y = -0.5*s
		var lens = ball(LENS,0.778,0.861,0.112*s,0.071,0.04,0.076)
		lens.rotation.y = -0.5*s
		ball(GOLD,0.545,0.867,0.226*s,0.038,0.018,0.017)
	_merge_shell(frame)
	_group(mirror,Vector3(0.48,0.93,0),frame)
	for s in [-1,1]:
		bar(DARK,Vector3(0.487,0.923,0.156*s),Vector3(0.424,1.094,0.309*s),0.012)
		ball(DARK,0.423,1.092,0.31*s,0.044,0.043,0.083)
		ball(CHROME,0.399,1.092,0.31*s,0.026,0.034,0.07)
	_merge_shell(mirror)
	frame.add_child(beam)
	beam.position = Vector3(0.854,0.862,0)
	beam.rotation = Vector3(-0.14,-PI/2,0)
	beam.light_color = Color("fff7de")
	beam.light_energy = 2.65
	beam.spot_angle = 23.0
	beam.spot_range = 16.0
	beam.hide()
	for s in [1,-1]:
		var peg := P.part("box",DARK,Vector3(-0.244,0.337,0.207*s),Vector3(0.109,0.034,0.143))
		frame.add_child(peg)
		pedals.append(peg)
	_group(stand,Vector3.ZERO,frame)
	bar(IRON,Vector3(-0.224,0.316,0.117),Vector3(-0.355,0.016,0.295),0.014)
	box(DARK,-0.355,0.014,0.295,0.083,0.026,0.054)
	P.merge_under(stand)
	_group(fork,STEM,frame)
	for s in [-1,1]:
		rod(CHROME,HALF,TYRE,0.324,0.94,0.027,0.09*s)
		rod(GOLD,0.556,0.506,0.359,0.876,0.034,0.09*s)
		rod(paint,0.569,0.494,0.58,0.63,0.02,0.072*s)
		bar(DARK,Vector3(0.344,0.921,0.067*s),Vector3(0.229,bar_height,0.357*s),0.018)
		bar(IRON,Vector3(0.276,0.949,0.231*s),Vector3(0.229,bar_height,0.357*s),0.025)
	box(stripe,HALF+0.083,TYRE+0.053,0.066,0.042,0.084,0.032,-0.46)
	mud(paint,HALF,TYRE+0.055,0.15,0.64,3.0)
	_merge_shell(fork)
	for x in [-HALF,HALF]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		_group(wheel,Vector3(x,TYRE,0),frame if x<0 else fork)
		hoop(RUBBER,x,TYRE,0,TYRE-0.059,0.059)
		hoop(IRON,x,TYRE,0,0.18,0.017)
		for s in [-1,1]:
			hoop(stripe,x,TYRE,s*0.017,0.181,0.006)
		for j in 5:
			var d := Vector2.from_angle(TAU*j/5.0)
			for k in [-1,1]:
				var p := Vector2(x,TYRE) + 0.178*d.rotated(0.16*k)
				rod(IRON,x,TYRE,p.x,p.y,0.012)
		axle(CHROME,x,TYRE,0.045,0.172)
		hoop(CHROME,x,TYRE,0.045,0.101,0.02)
		for j in 6:
			var d := Vector2.from_angle(TAU*j/6.0)
			rod(CHROME,x,TYRE,x+0.099*d.x,TYRE+0.099*d.y,0.012,0.045)
		P.merge_under(wheel)
	P.thin(self)

func grip(side: float) -> Vector3:
	return fork.to_global(Vector3(0.251,bar_height,side*0.304)-STEM)

func seat_rider(person, speed: float, dt := 0.0) -> void:
	speed = clampf(speed, 0.0, top_speed)
	super.seat_rider(person, speed, dt)
	var pace := speed / top_speed
	# The head mesh is authored in body space. Counter-rotate about the collar
	# so it travels with the shoulders as the rider tucks behind the fairing.
	var collar: Vector3 = Vector3.UP * person.NECK
	person.neck.rotation.x = -0.82 * lerpf(rider_pitch.x, rider_pitch.y, pace)
	person.neck.position = collar - person.neck.basis * collar - Vector3.UP * lerpf(0.045, 0.085, pace)

func unseat(person) -> void:
	person.neck.rotation.x = 0.0
	person.neck.position = Vector3.ZERO
