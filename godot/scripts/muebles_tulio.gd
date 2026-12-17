extends "res://scripts/obra.gd"
## Santo 10, right of Kroketa. Window display only. Keep the house wall solid and out of the entrance registry.
const FRAME := 0x463637
const BRASS := 0xdabd7e
const NAVY := 0x223759
const DOOR_X := 5.33
var is_open := false
var showroom := Node3D.new()
var shutter := Node3D.new()
var sign_text: Label3D
var blade_letters: Array[Label3D] = []
var lamp := OmniLight3D.new()

func build(world, frame: Transform3D) -> void:
	W = world
	transform = frame
	showroom.name = "Abierto"
	shutter.name = "Cerrado"
	add_child(showroom)
	add_child(shutter)
	# Private materials so switching off the display never dims another shop.
	_light_material("sign", NAVY, 0x2865b0)
	_light_material("strip", 0x958674, 0xffe6ad)
	_light_material("shade", 0xb09d79, 0xffce77)
	_light_material("wall", 0x293443, 0xffc478)
	box(0.04,2.411,0.057,6.54,0.55,0.142,"sign")
	box(0.09,2.425,0.202,6.44,0.021,0.023,"strip")
	sign_text = _text("MUEBLES TULIO",Vector3(3.335,2.69,0.23),68,0xffefd7,0.0078)
	_blade()
	_window()
	# Shared frame and glazed transom above the sliding door.
	box(4.502,-0.16,0.046,1.656,2.54,0.046,FRAME)
	box(4.577,2.059,0.099,1.506,0.239,0.027,0x283744)
	_text("MUEBLES",Vector3(DOOR_X,2.178,0.155),40,0xffefd7,0.0043)
	for x in [4.502,6.083]:
		box(x,-0.12,0.10,0.075,2.498,0.19,FRAME)
	box(4.49,2.007,0.101,1.68,0.065,0.207,FRAME)
	box(4.49,-0.104,0.11,1.68,0.169,0.209,"granite")
	_commit()
	_open_display()
	_commit_merged(showroom)
	_roller()
	_commit_merged(shutter)
	_set_open(false)

func _blade() -> void:
	# Two faces, mounted by the right jamb above the existing fascia.
	const X := 6.29
	_light_material("neon",0x51637f,0x68c4ff)
	for y in [3.47,6.32]:
		box(X-0.13,y-0.15,0,0.26,0.3,0.07,IRON)
		box(X-0.048,y-0.052,0.058,0.096,0.104,0.38,IRON)
	box(X-0.094,3.18,0.32,0.188,3.43,0.87,"sign")
	for s in [-1,1]:
		var x := X+float(s)*0.097
		for z in [0.358,1.135]:
			box(x-0.009,3.225,z,0.018,3.338,0.017,"neon")
		for y in [3.226,6.549]:
			box(x-0.009,y,0.36,0.018,0.017,0.79,"neon")
		var letters := _text("M\nU\nE\nB\nL\nE\nS\n\nT\nU\nL\nI\nO",Vector3(x,4.90,0.755),64,0xf0faff,0.00305)
		letters.rotation.y = float(s)*PI/2
		letters.line_spacing = -10
		letters.double_sided = false
		blade_letters.append(letters)

func _light_material(key: String, base: int, glow: int) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(base)
	m.emission_enabled = true
	m.emission = Parts.col(glow)
	_mats[key] = m

func _window() -> void:
	box(0.28,0.524,0.052,3.78,1.846,0.066,FRAME)
	box(0.345,0.584,0.123,3.65,1.721,0.02,"wall")
	box(0.25,0.47,0.046,3.84,0.081,0.293,"granite")
	box(0.411,2.245,0.158,3.52,0.034,0.065,"strip")
	# Framed print, sofa with two cushions, brass reading lamp.
	box(1.235,1.556,0.157,1.078,0.509,0.023,BRASS)
	box(1.27,1.591,0.183,1.008,0.439,0.015,0xead8b8)
	ball(Vector3(1.96,1.875,0.208),0.099,0xd18c52)
	for i in 2:
		var x := 1.27+0.38*i
		tri(Vector3(x,1.593,0.212),Vector3(x+0.315,1.865,0.212),Vector3(x+0.62,1.593,0.212),0x46635c,Vector3.BACK)
	box(0.63,0.698,0.175,2.25,0.66,0.052,0xb78056)
	for j in 2:
		box(0.63+1.132*j,0.69,0.239,1.118,0.218,0.048,0xe1b081)
		box(0.53+2.165*j,0.625,0.215,0.264,0.512,0.096,0xa26b43)
		box(0.89+1.34*j,0.936,0.231,0.347,0.32,0.052,0xd1dfc5)
	drum(Vector3(3.46,0.588,0.236),0.146,0.128,0.029,BRASS)
	drum(Vector3(3.46,0.6,0.236),0.026,0.023,1.09,BRASS)
	drum(Vector3(3.46,1.576,0.242),0.288,0.172,0.399,"shade")
	lamp.position = Vector3(2.84,1.79,1.04)
	lamp.light_color = Color(1.0,0.82,0.59)
	lamp.omni_range = 3.15
	lamp.light_energy = 0.75
	lamp.shadow_enabled = false
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 20.0
	lamp.distance_fade_length = 8.0
	add_child(lamp)

func _open_display() -> void:
	# A glimpse of the oak shelves past the retracted panel, with no passage through the wall.
	box(4.577,0.065,0.098,1.506,1.942,0.021,"wall")
	for j in 3:
		var y := 0.434+j*0.44
		box(4.64,y,0.135,0.89,0.046,0.042,0x946140)
		for i in 3:
			box(4.698+i*0.078,y+0.047,0.141,0.067,0.188+0.032*i,0.034,[NAVY,0x985e43,BRASS][i])
		drum(Vector3(5.293,y+0.047,0.19),0.107,0.065,0.216,0xf2e5cf)
	box(5.59,0.065,0.201,0.49,1.94,0.041,FRAME)
	box(5.65,0.148,0.247,0.414,1.794,0.022,0x435769)
	box(5.696,0.84,0.276,0.043,0.417,0.044,BRASS)
	box(4.625,1.946,0.136,0.904,0.04,0.057,"strip")
	# A folding rack of upholstery samples, tucked against the pier on this narrow pavement.
	for x in [4.104,4.431]:
		for z in [0.133,0.455]:
			bar(Vector3(x,-0.13,z),Vector3(x,0.865,0.282),0.034,0.035,0x795033)
	box(4.075,0.163,0.37,0.386,0.716,0.046,0x825632)
	for j in 4:
		box(4.114,0.221+0.155*j,0.422,0.306,0.14,0.014,[0xb46241,0x6a927f,0xe7be86,0x304c70][j])

func _roller() -> void:
	box(4.577,-0.06,0.202,1.506,2.07,0.049,0xb7b8b5)
	for i in 21:
		box(4.58,0.093+i*0.093,0.252,1.5,0.013,0.015,0x888d90)
	box(4.572,0.047,0.27,1.516,0.077,0.035,0x72787d)
	box(5.27,0.156,0.271,0.12,0.065,0.022,FRAME)

func near_window(pos: Vector2) -> bool:
	return is_open and pos.distance_squared_to(spot(2.16,0.2))<=1.6*1.6

func open_at(day: int, hour: float) -> bool:
	if golismeo():
		return true
	if day == 5:
		return (hour >= 10 and hour < 14) or (hour >= 17 and hour < 20)
	return day < 5 and ((hour >= 9.5 and hour < 14) or (hour >= 16.5 and hour < 20.5))

func refresh(day: int, hour: float) -> void:
	var on := open_at(day,hour)
	if on != is_open:
		_set_open(on)

func _set_open(on: bool) -> void:
	is_open = on
	showroom.visible = on
	shutter.visible = not on
	lamp.visible = on
	sign_text.modulate = Parts.col(0xffefd7 if on else 0x969da7)
	sign_text.shaded = not on
	_mats["neon"].emission_energy_multiplier = 2.4 if on else 0.0
	for letters in blade_letters:
		letters.shaded = not on
		letters.modulate = Parts.col(0xf0faff if on else 0x9295a1)
	_mats["sign"].emission_energy_multiplier = 0.47 if on else 0.0
	_mats["strip"].emission_energy_multiplier = 1.6 if on else 0.0
	_mats["shade"].emission_energy_multiplier = 1.15 if on else 0.0
	_mats["wall"].emission_energy_multiplier = 0.17 if on else 0.0
