extends Node3D
## La vista desde el asiento delantero. Un decorado cerrado sobre la calle
## evita mover a los vecinos reales, cambiar la hora o tocar la luz del pueblo.
const Fair = preload("res://scripts/feria_mazo.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")
const VINYL := 0x38334a
const DARK := 0x191b32
const YELLOW := 0xf6b13f
var cast := {}
var passing := []

func box(p: Vector3,size: Vector3,colour: int) -> void:
	Fair.part(self,"box",colour,p,size)

func build(g,people: Array,hour: String) -> void:
	global_position = g.in_car.global_position+Vector3.UP*64
	box(Vector3(0,1.19,-1.69),Vector3(9,5,0.12),0x212944)
	for i in 16:
		var light := Fair.part(self,"box",0xf4bc6a if i%3 else 0xc46b55,Vector3(i*0.49-4,1.49+0.13*(i%3),-1.6),Vector3(0.13,0.29,0.06))
		passing.append(light)
	box(Vector3(0,0.4,-0.89),Vector3(7,1.82,0.26),DARK)
	box(Vector3(0,0.02,0),Vector3(5,0.3,1.73),VINYL)
	box(Vector3(0,1.11,-0.81),Vector3(3.43,0.4,0.28),YELLOW)
	for j in 17:
		box(Vector3((j-8)*0.18,0.57,-0.54),Vector3(0.17,0.99,0.24),VINYL)
	for side in [-1,1]:
		box(Vector3(side*1.72,1.25,1.1),Vector3(0.38,4,4.6),DARK)
		box(Vector3(side*1.23,1.37,-0.54),Vector3(0.55,0.12,0.11),0x8c8390)
		box(Vector3(side*0.71,1.16,-0.58),Vector3(1.05,0.51,0.27),VINYL)
		box(Vector3(side*1.44,1.77,-0.49),Vector3(0.12,1.08,0.19),0x54516b)
	# El cristal trasero y las luces de las casas que pasan por detrás.
	box(Vector3(0,2.38,0.53),Vector3(5,0.37,5),VINYL)
	box(Vector3(0,2.137,-0.38),Vector3(3.12,0.14,0.13),YELLOW)
	box(Vector3(0,2.05,-0.35),Vector3(0.46,0.065,0.18),0xffe6a3)
	for j in people.size():
		var id: String = people[j]
		var look: Dictionary = Centre.TABLE_LOOKS[id] if Centre.TABLE_LOOKS.has(id) else g.named[id].look_data
		var n := Fair.Guest.new()
		n.id = id
		n.look_data = look.duplicate()
		add_child(n)
		var figure := n.sit(n.look_data,false)
		n.add_child(figure)
		n.position = Vector3(0 if people.size()==1 else (j-0.5)*1.36,0.03,0)
		n.rotation.y = -0.21*n.position.x
		cast[id] = n
	var clock := Fair.label(self,hour,Vector3(1.13,1.928,-0.21),0.0031)
	clock.modulate = Color("ffc45b")
	g.sintrom.frame(to_global(Vector3(0,1.24,2.71)),to_global(Vector3(0,0.99,0)),48)

func _process(dt: float) -> void:
	for light in passing:
		light.position.x = wrapf(light.position.x+dt*0.54,-4,4)
	for n in cast.values():
		n.neck.rotation.x = 0.047*sin(Time.get_ticks_msec()*0.004+n.position.x)
