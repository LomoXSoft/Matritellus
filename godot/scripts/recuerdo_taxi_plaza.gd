extends Node3D
## The Koke's taxi as the square remembers it (chapter 21, cinta_plaza.gd): the cabin of recuerdo_taxi.gd box by box
## (that one puts itself over the car you are in and takes the sintrom's camera, and in the square there is no car),
## with what this chapter adds: the Koke alone at the wheel with the phone, and the seats loaded with furniture.
## A closed set over the Eufrasia's house, as her room is. NEVER RUN: written before this session's turn with the game.
const Fair = preload("res://scripts/feria_mazo.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")
const Salon = preload("res://scripts/recuerdo_salon.gd")
const VINYL := 0x38334a
const DARK := 0x191b32
const YELLOW := 0xf6b13f
const EAR := Vector3(0.54,1.4,0.1)          # (chara.gd: where a phone is held)
var cast := {}
var passing := []
var moving := true
var nod := 0.0
var clock: Label3D

func box(p: Vector3,size: Vector3,colour: int) -> void:
	Fair.part(self,"box",colour,p,size)

func build(g) -> void:
	g.add_child(self)
	global_position = g.casa.global_position+Vector3(0,64,40)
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
	box(Vector3(0,2.38,0.53),Vector3(5,0.37,5),VINYL)
	box(Vector3(0,2.137,-0.38),Vector3(3.12,0.14,0.13),YELLOW)
	box(Vector3(0,2.05,-0.35),Vector3(0.46,0.065,0.18),0xffe6a3)
	box(Vector3(0,-0.2,1.6),Vector3(5,0.2,4.6),DARK)                    # (a floor and a front: this cabin is seen from more sides)
	box(Vector3(0,1.2,3.45),Vector3(5,4,0.12),0x212944)
	clock = Fair.label(self,"",Vector3(1.13,1.928,-0.21),0.0031)
	clock.modulate = Color("ffc45b")

func _sitter(g,id: String,at: Vector3,driving := false):
	var look: Dictionary = Centre.TABLE_LOOKS[id] if Centre.TABLE_LOOKS.has(id) else g.named[id].look_data
	var n := Fair.Guest.new()
	n.id = id
	n.look_data = look.duplicate()
	add_child(n)
	n.add_child(n.sit(n.look_data,driving))
	n.position = at
	cast[id] = n
	return n

## the fares of a trip in the back seat, and its hour over them (recuerdo_taxi.gd); [eye, focus]
func ride(g,people: Array,hour: String) -> Array:
	for j in people.size():
		var n = _sitter(g,people[j],Vector3(0 if people.size()==1 else (j-0.5)*1.36,0.03,0))
		n.rotation.y = -0.21*n.position.x
	clock.text = hour
	return [to_global(Vector3(0,1.24,2.71)),to_global(Vector3(0,0.99,0))]

## the back seat with nobody in it... or with what he did bring: an armchair with its belt on and a chest of drawers
## behind, a wall clock in front
func back(loaded: bool) -> Array:
	clock.text = ""
	if loaded:
		var chair := Salon.bulto(self,"sillon",Vector3(-0.66,0.17,-0.02))
		chair.scale = Vector3.ONE*0.86
		Fair.part(chair,"box",0x1b1b1f,Vector3(0,0.74,0.3),Vector3(0.07,1.05,0.03),Vector3(0,0,0.62))   # its belt
		var chest := Salon.bulto(self,"comoda",Vector3(0.7,0.17,0.02))
		chest.scale = Vector3.ONE*0.92
		var hours := Salon.bulto(self,"reloj",Vector3(0.95,0.5,1.75))
		hours.rotation = Vector3(-0.5,0.5,0.0)
	return [to_global(Vector3(0,1.24,2.71)),to_global(Vector3(0,0.99,0))]

## stopped at the fairground, the Koke alone at the wheel, on the phone: seen from the dashboard, the other side
func parked(g) -> Array:
	moving = false
	clock.text = ""
	box(Vector3(0.72,0.72,1.2),Vector3(0.86,1.3,0.2),VINYL)             # his seat's back
	box(Vector3(-0.72,0.72,1.2),Vector3(0.86,1.3,0.2),VINYL)
	Fair.part(self,"box",0x14141c,Vector3(0.72,1.02,2.22),Vector3(0.46,0.46,0.05),Vector3(0.45,0,0))   # the wheel
	Fair.part(self,"box",0x14141c,Vector3(0.72,0.86,2.42),Vector3(0.07,0.07,0.5),Vector3(0.45,0,0))
	var n = _sitter(g,"koke",Vector3(0.72,0.03,1.62),true)
	phone(n,true)
	return [to_global(Vector3(-1.2,1.4,3.25)),to_global(Vector3(0.55,1.1,1.5))]

## the phone at his ear, or held away from it (the other end shouts)
func phone(n,at_ear: bool) -> void:
	var head = n.find_child("head",true,false)
	var off: Vector3 = head.position if head!=null else Vector3.ZERO
	var at: Vector3 = EAR+off if at_ear else Vector3(0.78,1.0,0.5)
	n._phone.visible = true
	n._phone.position = at
	n._hr.position = at+Vector3(0.02,-0.15,0.02)

## a paper in the other hand, to take the order down
func note(n) -> void:
	n._hl.position = Vector3(-0.22,0.86,0.62)
	Fair.part(n,"box",0xf2ecd6,Vector3(-0.22,0.93,0.66),Vector3(0.16,0.012,0.2),Vector3(0.5,0,0))
	nod = 1.6

func _process(dt: float) -> void:
	if moving:
		for light in passing:
			light.position.x = wrapf(light.position.x+dt*0.54,-4,4)
	nod = maxf(0.0,nod-dt)
	for n in cast.values():
		n.neck.rotation.x = 0.047*sin(Time.get_ticks_msec()*0.004+n.position.x)+(0.16*absf(sin(nod*7.0)) if nod>0.0 else 0.0)
