extends "res://scripts/obra.gd"
## Sala de espera del hospitalillo. La puerta de Urgencias sigue aparte.
const ORIGIN := Vector2(2370,-1780)
const HALF := 4.4
const D := 14.4
const TALL := 3.85
const INDOORS := 1 << 10
const TEAL := 0x147575
const JADE := 0x99c6b7
const PAPER := 0xfffcf0
const METAL := 0x556771
const SEATS := [0,2,4,6]
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door := ORIGIN+Vector2(0,0.45)
var in_spawn := ORIGIN+Vector2(0,2.7)
var patients: Array[Node3D] = []

func build(world, centre) -> void:
	W = world
	name = "Hospitalillo"
	door_out = centre.spot(1.6,-25.15)
	out_spawn = centre.door
	var normal := (out_spawn-door_out).normalized()
	out_h = atan2(normal.x,normal.y)
	level = MapData.height(ORIGIN)+0.18
	position = Vector3(ORIGIN.x,level,ORIGIN.y)
	W.add_child(self)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-5,-1),Vector2(5,-1),Vector2(5,15),Vector2(-5,15)]),level))
	_shell()
	for i in 3:
		_consulta(i,6.1+3.1*i)
	_reception()
	_benches()
	_corner()
	_commit()
	for node in get_children():
		if node is VisualInstance3D:
			node.layers = INDOORS
	visible = false

func _shell() -> void:
	box(-HALF,-0.1,0,2*HALF,0.1,D,0xdedacc)
	box(-HALF,TALL,0,2*HALF,0.1,D,PAPER)
	for i in range(-5,6):
		box(0.8*i,0.001,0,0.012,0.002,D,0xb6b8af)
	for i in 18:
		box(-HALF,0.002,i*0.8,2*HALF,0.002,0.012,0xb6b8af)
	for s in [-1,1]:
		var x: float = s*(HALF+0.08)
		var z: float = D/2+s*(D/2+0.08)
		for band in [[0.0,0.14,METAL],[0.14,0.9,JADE],[1.04,0.11,TEAL],[1.15,2.75,PAPER]]:
			var y: float = band[0]
			var height: float = band[1]
			var color: int = band[2]
			cbox(Vector3(x,y+height/2,D/2),Vector3(0.16,height,D),color)
			cbox(Vector3(0,y+height/2,z),Vector3(2*HALF,height,0.16),color)
		solid(Vector3(x,2,D/2),Vector3(0.16,4,D))
		solid(Vector3(0,2,z),Vector3(2*HALF,4,0.16))
		for j in 4:
			var mid := 1.8+3.6*j
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(s*HALF,0,mid))
			box(-1.5,2.94,0,3.0,0.73,0.05,0xc0e2e8)
			for k in [-1,0,1]:
				box(1.49*k-0.03,2.94,0.056,0.06,0.73,0.035,0x829c99)
			for h in [2.91,3.64]:
				box(-1.54,h,0.01,3.08,0.06,0.12,0x829c99)
			home()
	box(-1.28,0,0.01,2.56,2.57,0.06,TEAL)
	for x in [-1.21,0.035]:
		box(x,0.1,0.075,1.17,2.38,0.04,0xafcdd1)
		box(x,1.0,0.122,1.17,0.12,0.04,TEAL)
	box(-0.56,2.69,0.04,1.12,0.34,0.05,TEAL)
	_text("SALIDA",Vector3(0,2.86,0.105),52,PAPER)
	box(-1.32,0.005,0.07,2.64,0.014,1.21,METAL)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,D))
	box(-2.27,1.63,0.02,4.54,0.86,0.06,TEAL)
	box(-1.98,1.97,0.09,0.54,0.18,0.02,PAPER)
	box(-1.8,1.79,0.09,0.18,0.54,0.02,PAPER)
	_text("CENTRO DE SALUD",Vector3(0.36,2.06,0.1),74,PAPER,0.0048)
	_text("SALA DE ESPERA",Vector3(0,1.4,0.05),56,TEAL)
	home()
	var bulb := StandardMaterial3D.new()
	bulb.albedo_color = Parts.col(0xf6ffff)
	_mats["lamp"] = _glow(bulb,1.05)
	for z in [2.4,7.2,12.0]:
		for x in [-2.1,2.1]:
			box(x-0.96,TALL-0.08,z-0.24,1.92,0.08,0.48,METAL)
			box(x-0.91,TALL-0.1,z-0.19,1.82,0.025,0.38,"lamp")
		var light := OmniLight3D.new()
		light.position = Vector3(0,TALL-0.4,z)
		light.light_cull_mask = INDOORS
		light.light_energy = 0.69
		light.omni_range = 8.6
		light.omni_attenuation = 0.65
		add_child(light)

func _consulta(i: int,z: float) -> void:
	_xf = Transform3D(Basis(Vector3.UP,PI/2),Vector3(-HALF,0,z))
	box(-0.79,0,0.01,1.58,2.63,0.06,TEAL)
	box(-0.71,0.01,0.07,1.42,2.54,0.035,0xc9986b)
	box(-0.56,1.67,0.11,1.12,0.52,0.03,0xe5efec)
	box(0.41,1.07,0.12,0.24,0.055,0.11,METAL)
	box(-1.38,1.42,0.015,0.49,0.49,0.05,TEAL)
	_text("%02d"%(i+1),Vector3(-1.135,1.67,0.075),80,PAPER)
	_text("ENFERMERÍA" if i==0 else "CONSULTA",Vector3(0,1.93,0.15),41,TEAL)
	home()

func _reception() -> void:
	_xf = Transform3D(Basis(Vector3.UP,PI/2),Vector3(-HALF,0,2.6))
	box(-1.56,1.15,0,3.12,1.39,0.05,TEAL)
	for x in [-1.5,0.04]:
		box(x,1.2,0.05,1.46,1.27,0.04,0x7d9ba1)
	_text("ADMISIÓN",Vector3(0,2.72,0.09),58,TEAL)
	box(-1.6,0,0,3.2,1.1,0.8,0xc9986b)
	box(-1.66,1.1,0,3.32,0.09,0.92,TEAL)
	for i in 5:
		box(-1.2+i*0.12,1.2,0.23,0.11,0.42,0.31,TEAL if i%2 else 0xc85947)
		box(-1.18+i*0.12,1.44,0.55,0.07,0.13,0.01,PAPER)
	home()
	solid(Vector3(-HALF+0.45,0.6,2.6),Vector3(0.9,1.2,3.32))
	_xf = Transform3D(Basis(Vector3.UP,-PI/2),Vector3(HALF,0,2.6))
	box(-1.4,1.2,0,2.8,1.35,0.07,0xb67c54)
	for i in 4:
		var x := -1.26+0.65*i
		var h := 1.43+0.12*(i%2)
		box(x,h,0.075,0.55,0.9,0.01,PAPER)
		box(x+0.04,h+0.7,0.09,0.47,0.13,0.01,TEAL if i%2 else 0xcd674d)
		for j in 5:
			box(x+0.07,h+0.5-j*0.07,0.09,0.38,0.018,0.01,METAL)
	home()

func _benches() -> void:
	for i in 8:
		var z := 5.0+1.12*i
		_xf = Transform3D(Basis(Vector3.UP,-PI/2),Vector3(HALF,0,z))
		box(-0.48,0.41,0.16,0.96,0.1,0.69,0x30749a)
		box(-0.48,0.54,0.13,0.96,0.59,0.11,0x30749a)
		box(-0.56,0.3,0.44,1.12,0.1,0.1,METAL)
		box(-0.055,0,0.44,0.11,0.33,0.1,METAL)
		box(-0.08,0.01,0.18,0.16,0.04,0.62,METAL)
		home()
	solid(Vector3(HALF-0.46,0.55,8.92),Vector3(0.92,1.1,8.96))

func _corner() -> void:
	# Two waiting-room details at the end of the hall.
	var pot := Vector3(3.54,0,D-0.8)
	drum(pot,0.27,0.39,0.53,0xab573c)
	drum(pot+Vector3.UP*0.48,0.42,0.42,0.12,0xc96a49)
	drum(pot+Vector3.UP*0.59,0.37,0.37,0.02,0x513a2c)
	for j in 17:
		var tip := Vector3(0.16+0.07*(j%6),1.24+0.13*(j%5),0).rotated(Vector3.UP,j*2.4)
		var base := pot+Vector3.UP*0.58
		bar(base,pot+tip,0.048,0.045,0x32654b)
		var leaf := tip.normalized()
		bar(pot+tip-leaf*0.56,pot+tip,0.17,0.09,0x529547 if j%2 else 0x327157)
	solid(pot+Vector3.UP*0.45,Vector3(0.7,0.9,0.7))
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(-3.17,0,D))
	box(-0.49,0.02,0,0.98,1.21,0.79,0xd4e1e3)
	box(-0.36,0.65,0.8,0.72,0.44,0.025,METAL)
	for s in [-1,1]:
		box(s*0.17-0.048,0.93,0.83,0.096,0.13,0.07,0xd44940 if s==1 else 0x48a4d5)
	drum(Vector3(0,1.24,0.38),0.18,0.34,0.17,0x669ec0)
	drum(Vector3(0,1.41,0.38),0.34,0.34,0.63,0x8bc4e1)
	drum(Vector3(0,2.04,0.38),0.34,0.27,0.08,0x669ec0)
	drum(Vector3(0,1.6,0.38),0.343,0.343,0.21,PAPER)
	home()
	solid(Vector3(-3.17,1.05,D-0.4),Vector3(0.98,2.1,0.8))

func prepare_visit(into: bool) -> void:
	visible = into
	if not into or not patients.is_empty():
		return
	var g = W.get_parent()
	for i in SEATS:
		var look: Dictionary = g._neighbour_look("old_f" if i<4 else ("adult_m" if i==4 else "old_m"))
		look.smoke = false
		look.hat = "beret" if i==6 else ""
		look.hair_style = [1,9,0,3][i>>1]
		look.top = [7,25,4,6][i>>1]
		look.shirt = [0x8074a6,0x48906e,0x3f6797,0xc89b55][i>>1]
		look.toquilla = -1
		var who = preload("res://scripts/chara.gd").new()
		var patient: Node3D = who.sit(look,false)
		who.free()
		add_child(patient)
		patient.position = Vector3(HALF-0.54,0.24,5.0+1.12*i)
		patient.rotation.y = -PI/2
		for mesh in patient.find_children("*","MeshInstance3D",true,false):
			mesh.layers = INDOORS
		patients.append(patient)
