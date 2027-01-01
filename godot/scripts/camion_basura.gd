extends Node3D
## Madridejos side loader. +Z is the cab, -X is the kerb.
const Parts = preload("res://scripts/parts.gd")
const Signs = preload("res://scripts/furgoneta_body.gd")
const STEEL := 0x343f49
const BLACK := 0x192029
const WHITE := 0xf3f5ef
const BLUE := 0x057dc8
const HOOK := Vector3(-1.25,0.82,0.68)
const BIN := Vector3(-0.54,-0.78,0)
var fork := Node3D.new()
var flash := Node3D.new()
var work := Node3D.new()
var pump := AudioStreamPlayer3D.new()
var enamel := StandardMaterial3D.new()

func _box(tint: int, pos: Vector3, size: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var part := Parts.part("box",tint,pos,size)
	(parent if parent != null else self).add_child(part)
	return part

func build(car) -> float:
	name = "Basura"
	car.inner.add_child(self)
	add_child(fork)
	add_child(flash)
	add_child(work)
	fork.position = HOOK
	enamel.albedo_color = Parts.col(car.paint)
	var amber := StandardMaterial3D.new()
	amber.albedo_color = Color("ffc134")
	amber.emission_enabled = true
	amber.emission = Color("ff9109")
	amber.emission_energy_multiplier = 4.0
	var badge: Texture2D = load("res://icon.png")
	var script: Font = load("res://assets/fuentes/KaushanScript-Regular.ttf")
	# Chassis, pressed rear door and the open hopper between the body and cab.
	_box(STEEL,Vector3(0,0.78,0),Vector3(1.95,0.47,6.52))
	_box(WHITE,Vector3(0,2.24,-1.57),Vector3(2.23,2.16,2.93)).material_override = enamel
	_box(0xdce3df,Vector3(0,2.18,-3.15),Vector3(2.15,1.52,0.32))
	for s in [-1.0,1.0]:
		_box(WHITE,Vector3(0,2.18+s*0.88,-3.07),Vector3(2.15,0.52,0.34)).rotation.x = s*0.47
	_box(0xb9c6c7,Vector3(0.44,1.76,0.76),Vector3(1.24,1.49,1.68))
	_box(STEEL,Vector3(0.44,2.51,0.76),Vector3(1.21,0.07,1.66))
	for z in [0.08,0.19,1.18,1.30]:
		_box(STEEL,Vector3(-0.2,1.76,z),Vector3(0.09,1.46,0.065))
	_box(0xdce3df,Vector3(-0.26,1.46,0.68),Vector3(0.15,0.12,1.49))
	_box(0xdce3df,Vector3(-0.26,2.36,0.68),Vector3(0.15,0.12,1.49))
	_box(BLUE,Vector3(-0.24,1.38,1.36),Vector3(0.19,0.62,0.31))
	_box(0x55be52,Vector3(-0.23,2.18,1.35),Vector3(0.16,0.46,0.29))
	_box(WHITE,Vector3(1.05,2.22,0.76),Vector3(0.15,2.02,1.7))
	_box(0x61bb59,Vector3(0.87,2.34,1.43),Vector3(0.35,1.5,0.15))
	_box(BLUE,Vector3(0.87,1.59,1.43),Vector3(0.39,0.68,0.17))
	# Pump controls beside the rear axles, within reach of the second worker.
	_box(STEEL,Vector3(-1.16,1.39,-1.55),Vector3(0.13,0.29,0.46))
	for i in 3:
		var key := Parts.part("cyl",[0xc53826,0xf2bc2e,0x71bc44][i],Vector3(-1.24,1.4,-1.68+0.13*i),Vector3(0.047,0.04,0.047))
		key.rotation.z = PI/2
		add_child(key)
	# Cab with a recessed windscreen and an open view of the driver.
	_box(WHITE,Vector3(0,1.49,2.48),Vector3(2.15,0.82,1.62))
	_box(WHITE,Vector3(0,2.39,1.69),Vector3(2.14,1.25,0.13))
	_box(WHITE,Vector3(0,2.95,2.43),Vector3(2.22,0.19,1.67))
	car._p("box",0xcfe8f2,Vector3(0,2.38,3.16),Vector3(1.96,1.01,0.025)).rotation.x = -0.116
	_box(BLACK,Vector3(0,2.87,3.19),Vector3(2.19,0.085,0.24))
	_box(BLACK,Vector3(0,1.92,3.22),Vector3(2.06,0.095,0.09))
	_box(BLACK,Vector3(0,1.47,3.32),Vector3(1.43,0.64,0.1))
	_box(STEEL,Vector3(0,0.84,3.24),Vector3(2.23,0.49,0.32))
	_box(0xe4e9ed,Vector3(0,0.86,3.41),Vector3(0.62,0.15,0.02))
	for i in 3:
		_box(0x586371,Vector3(0,1.28+0.18*i,3.38),Vector3(1.34,0.04,0.03))
	for s in [-1.0,1.0]:
		car._p("box",0xcfe8f2,Vector3(s*1.03,2.39,2.6),Vector3(0.025,1.0,1.12))
		_box(BLACK,Vector3(s*0.49,2.01,3.22),Vector3(0.71,0.035,0.035)).rotation.z = 0.11
		_box(BLACK,Vector3(s*1.07,1.08,-1.76),Vector3(0.28,0.11,2.38))
		_box(0xcfd4d9,Vector3(s*1.04,0.51,0.58),Vector3(0.14,0.09,1.67))
		_box(STEEL,Vector3(s*1.04,0.64,1.22),Vector3(0.1,0.31,0.1))
		_box(STEEL,Vector3(s*1.04,0.64,-0.05),Vector3(0.1,0.31,0.1))
		_box(BLACK,Vector3(s*0.99,2.4,3.16),Vector3(0.13,1.06,0.17)).rotation.x = -0.116
		_box(BLACK,Vector3(s*1.04,2.42,2.02),Vector3(0.11,1.1,0.12))
		_box(BLACK,Vector3(s*1.18,2.79,3.08),Vector3(0.43,0.06,0.07))
		_box(STEEL,Vector3(s*1.37,2.52,3.08),Vector3(0.14,0.56,0.19))
		_box(BLUE,Vector3(s*1.083,1.51,1.97),Vector3(0.03,0.72,0.61))
		_box(BLUE,Vector3(s*1.083,1.41,2.29),Vector3(0.03,0.45,0.43)).rotation.x = -0.67
		_box(BLACK,Vector3(s*1.105,1.80,2.74),Vector3(0.04,0.23,0.88))
		_box(BLACK,Vector3(s*1.09,1.1,2.29),Vector3(0.26,0.15,1.4))
		_box(0xfff3a8,Vector3(s*0.87,0.9,3.4),Vector3(0.34,0.19,0.05),car.inner)
		_box(0xd23b2e,Vector3(s*0.84,0.87,-3.29),Vector3(0.41,0.15,0.08),car.inner)
		_box(0xced8d9,Vector3(s*1.14,1.21,-1.62),Vector3(0.12,0.14,3.04))
		_box(0xced8d9,Vector3(s*1.14,3.21,-1.62),Vector3(0.12,0.14,3.04))
		_box(WHITE,Vector3(s*1.15,2.24,-2.61),Vector3(0.16,2.4,0.18)).rotation.x = 0.26
		_box(WHITE,Vector3(s*1.15,2.24,-0.24),Vector3(0.16,2.32,0.13))
		_box(STEEL,Vector3(s*1.01,0.38,-3.57),Vector3(0.51,0.1,0.69))
		_box(0xffbb29,Vector3(s*1.01,0.39,-3.92),Vector3(0.51,0.08,0.03))
		_box(STEEL,Vector3(s*1.00,1.53,-3.36),Vector3(0.065,1.63,0.065))
		for y in [0.63,1.19]:
			_box(0xfafafa,Vector3(s*1.12,y,-0.33),Vector3(0.08,0.09,0.53))
			_box(0xdb3428,Vector3(s*1.16,y,-0.33),Vector3(0.02,0.09,0.18))
		var logo := Label3D.new()
		logo.text = "gestad"
		logo.font = script
		logo.font_size = 100
		logo.pixel_size = 0.0061
		logo.outline_size = 0
		logo.modulate = Parts.col(0x075542)
		logo.position = Vector3(s*1.13,2.36,-1.39)
		logo.rotation.y = s*PI/2
		add_child(logo)
		var lamp := Parts.part("cyl",0xf48916,Vector3(s*0.83,3.16,1.89),Vector3(0.11,0.22,0.11))
		add_child(lamp)
		var bulb := Parts.part("cyl",0xffca36,lamp.position,Vector3(0.12,0.23,0.12))
		bulb.material_override = amber
		flash.add_child(bulb)
		_box(STEEL,Vector3(-1.04,1.89,HOOK.z+s*0.82),Vector3(0.14,2.53,0.1))
		_box(0xf1ad26,Vector3(0,0,s*0.59),Vector3(0.1,0.52,0.12),fork)
		_box(0xffffff,Vector3(-1.15,3.05,HOOK.z+s*0.82),Vector3(0.12,0.12,0.23),work).material_override = amber
	Signs.decal(self,badge,Vector3(0,2.28,-3.32),Vector2(0.52,0.52),PI)
	_box(STEEL,Vector3.ZERO,Vector3(0.12,0.15,1.43),fork)
	_box(0xb8c3c6,Vector3(0.14,0,0),Vector3(0.28,0.12,1.33),fork)
	Parts.merge_under(self,[flash,work,fork],false,enamel)
	Parts.merge_under(fork)
	var light := OmniLight3D.new()
	light.position = Vector3(-1.6,2.95,0.7)
	light.omni_range = 5.0
	light.light_energy = 1.15
	light.distance_fade_enabled = true
	light.distance_fade_begin = 20.0
	light.distance_fade_length = 8.0
	work.add_child(light)
	flash.hide()
	work.hide()
	pump.stream = load("res://assets/audio/vehiculos/motor_maquinaria.ogg")
	pump.bus = "SFX"
	pump.unit_size = 3.0
	pump.max_distance = 23.0
	pump.volume_db = -11.0
	pump.position = HOOK
	add_child(pump)
	return 3.41

func lift(k: float) -> void:
	fork.position = HOOK + Vector3.UP*2.32*smoothstep(0.0,0.72,k) + Vector3.RIGHT*0.76*smoothstep(0.64,1.0,k)
	fork.rotation.z = -2.37*smoothstep(0.5,1.0,k)

func bin_pose() -> Transform3D:
	return fork.global_transform * Transform3D(Basis(Vector3.UP,PI/2),BIN)

func stow() -> void:
	lift(0.0)
	pump.stop()
	work.hide()
	flash.hide()
