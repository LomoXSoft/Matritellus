extends "res://scripts/adorno_reyes.gd"
## El mismo Hebro y remolque de un eje para las carrozas del pueblo.
const Models = preload("res://scripts/modelos.gd")
const Car = preload("res://scripts/car.gd")
const Route = preload("res://scripts/recorrido_desfile.gd")
const LAMPS := 0xfff1a8
var tractor := AnimatableBody3D.new()
var trailer := AnimatableBody3D.new()
var wheels := []
var motor: Node3D
var bulb := StandardMaterial3D.new()

func _shell(node: AnimatableBody3D,at: Vector3,dims: Vector3) -> void:
	node.sync_to_physics = false
	node.collision_layer = 2
	node.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = dims
	shape.position = at
	node.add_child(shape)
	add_child(node)

func chassis(paint: int,shirt: int,hat: String,hair: int) -> void:
	_shell(tractor,Vector3(0,0.94,0),Vector3(1.86,1.88,3.54))
	_shell(trailer,Vector3(0,1.03,0.22),Vector3(2.5,2.06,4.4))
	motor = Models.make_from(Models.SK,"tractor",Car.SPECS.tractor,paint)
	tractor.add_child(motor)
	var driver := Car.rider({"top":1,"shirt":shirt,"hair_style":hair,"hair":0x49332b,"hat":hat,"hat_color":0x18394a,"skin":0xeaa481},true,motor.get_meta("rider"))
	driver.position = motor.get_meta("seat")
	motor.add_child(driver)
	for w in motor.get_meta("wheels"):
		wheels.append([w,w.basis,w.position.y,w.position.z>0])
	cbox(Vector3(0,0.52,-1.69),Vector3(0.19,0.14,0.57),IRON)
	drum(Vector3(0,0.47,-Route.HITCH),0.095,0.095,0.18,0xffae26)
	_commit_merged(tractor)
	for sign_x in [-1,1]:
		var hub := Node3D.new()
		hub.position = Vector3(sign_x*1.03,0.45,0)
		trailer.add_child(hub)
		_xf = Transform3D(Basis(Vector3.BACK,-PI/2*sign_x),Vector3.ZERO)
		drum(Vector3.DOWN*0.15,0.45,0.45,0.3,0x292831,24)
		drum(Vector3.UP*0.15,0.28,0.28,0.055,0xd4cbbc)
		drum(Vector3.UP*0.21,0.115,0.115,0.036,IRON)
		for j in 6:
			var a := j*TAU/6
			drum(Vector3(cos(a)*0.18,0.202,sin(a)*0.18),0.034,0.034,0.02,IRON)
		_xf = Transform3D.IDENTITY
		_commit_merged(hub)
		wheels.append([hub,Basis.IDENTITY,0.45,false])
	for sign_x in [-1,1]:
		bar(Vector3(sign_x*0.81,0.64,1.6),Vector3(0,0.52,Route.DRAW),0.11,0.14,IRON)
	_commit_merged(trailer)
	bulb.albedo_color = Parts.col(LAMPS)
	bulb.emission_enabled = true
	bulb.emission = Color("ffc261")
	_mats[LAMPS] = bulb

func place(route,s: float,night: float) -> void:
	var p: Vector2 = route.point(s)
	var f: Vector2 = route.forward(s)
	var pin := p-f*Route.HITCH
	var d: Vector2 = route.draw_direction(s)
	var axle := pin-d*Route.DRAW
	var pivot_y := MapData.foot(pin)
	var tractor_pitch := atan2(pivot_y-MapData.foot(p),Route.HITCH)
	var trailer_pitch := atan2(MapData.foot(axle)-pivot_y,Route.DRAW)
	var joint := Vector3(pin.x,pivot_y+0.52,pin.y)
	tractor.rotation = Vector3(tractor_pitch,atan2(f.x,f.y),0)
	trailer.rotation = Vector3(trailer_pitch,atan2(d.x,d.y),0)
	tractor.position = joint-tractor.basis*Vector3(0,0.52,-Route.HITCH)
	trailer.position = joint-trailer.basis*Vector3(0,0.52,Route.DRAW)
	var steer := -f.angle_to(route.forward(s+2))
	for w in wheels:
		w[0].basis = Basis(Vector3.UP,steer if w[3] else 0.0)*Basis(Vector3.RIGHT,s/w[2])*w[1]
	bulb.emission_energy_multiplier = 0.6+night*3

func enabled(on: bool) -> void:
	tractor.collision_layer = 2 if on else 0
	trailer.collision_layer = 2 if on else 0
