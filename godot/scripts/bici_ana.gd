extends "res://scripts/recadera_modelo.gd"
## Ana uses the same Recadera that can be taken from outside ANB.
const SPEED := 3.6
var bay: Transform3D
var taken := false
var rider
var previous: Vector2
var walking_speed: float
var on_trip := false

func setup(store) -> void:
	var a: float = store.dentro.out_h
	var normal := Vector2(sin(a),cos(a))
	var axis := Vector2(normal.y,-normal.x)
	var p: Vector2 = store.door - axis * 2.12 + normal * 0.41
	bay = Transform3D(Basis(Vector3.UP,atan2(axis.x,axis.y)),Vector3(p.x,MapData.foot(p),p.y))
	title = "La Recadera de Ana"
	reset_bike()

func reset_bike() -> void:
	taken = false
	home()

func home() -> void:
	if taken:
		return
	_unseat()
	transform = bay
	stand.show()
	pose(0.0,0.0,0.0)
	on_trip = false
	show()
	reset_physics_interpolation()

func depart(n) -> void:
	if taken or rider == n:
		return
	rider = n
	walking_speed = n.wspeed
	on_trip = true
	n.wspeed = SPEED
	previous = n.p
	stand.hide()
	follow(0.0)
	reset_physics_interpolation()

func follow(dt: float) -> void:
	if rider == null:
		return
	visible = rider.visible and not rider.away
	var dist := previous.distance_to(rider.p)
	previous = rider.p
	if not visible or rider.inner == null:
		return
	var angle: float = angle_difference(rotation.y,rider.h)
	position = Vector3(rider.p.x,MapData.foot(rider.p),rider.p.y)
	basis = Basis(Vector3.UP,rider.h) * Basis(Vector3.BACK,-clampf(angle,-0.16,0.16))
	var pace := minf(SPEED,dist / maxf(dt,0.001))
	pose(minf(dist,1.0),1.0,clampf(angle,-0.38,0.38))
	seat_rider(rider,pace,dt)
	if rider.is_barking():
		rider._label.position.y = 2.45 * rider.size + rider.vis.position.y

func _unseat() -> void:
	if rider == null:
		return
	rider.vis.position = Vector3.ZERO
	rider.vis.rotation = Vector3.ZERO
	rider.wspeed = walking_speed
	rider.sync()
	if rider.inner != null:
		rider.anim(false,0.0,0.0,false)
	rider = null

func park() -> void:
	if rider == null:
		return
	var side := Vector2(cos(rider.h),-sin(rider.h))
	var p: Vector2 = rider.p + side * 0.98
	var a: float = rider.h
	_unseat()
	transform = Transform3D(Basis(Vector3.UP,a),Vector3(p.x,MapData.foot(p),p.y))
	stand.show()
	pose(0.0,0.0,0.0)
	show()
	reset_physics_interpolation()

## A shallow wooden fruit box with folded remnants, rolls and a tied strap.
func basket(x,y,_crate):
	super.basket(x,y,false)
	for sign_side in [-1,1]:
		for j in 3:
			box(0xb77a44,x,y+0.062+j*0.063,sign_side*0.177,0.48,0.049,0.018)
			box(0xc18950,x+sign_side*0.23,y+0.062+j*0.063,0,0.018,0.049,0.36)
		for edge in [-1,1]:
			box(0x865432,x+edge*0.208,y+0.126,sign_side*0.163,0.035,0.223,0.028)
	for j in 4:
		box([0x263e68,0xf7deaf,0xcb4651,0x378988][j],x+0.069,y+0.07+j*0.061,0,0.24,0.065,0.30,j*0.024)
	for j in 3:
		var col: int = [0xe8a137,0x304f91,0xf0b0a7][j]
		var at := Vector3(x-0.113,y+0.06,-0.102+j*0.101)
		var end := at + Vector3(-0.057,0.33-j*0.038,0)
		bar(col,at,end,0.05)
		bar(0x835032,end,end+Vector3.UP*0.005,0.021)
	for side in [-1,1]:
		box(0xe4c18c,x+0.059,y+0.166,side*0.19,0.027,0.295,0.012)
	box(0xe4c18c,x+0.059,y+0.312,0,0.027,0.011,0.39)
