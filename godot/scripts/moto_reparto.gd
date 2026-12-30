extends "res://scripts/mobileta.gd"
## Small step-through delivery bike. Local X runs along the frame, towards the front.
const TOTI := preload("res://assets/toti/rotulo.png")
const MIGUEL := preload("res://assets/miguelangel/letrero.png")
const TOTI_PAINT := 0xfff9ea
const TOTI_STRIPE := 0x961e32
const MIGUEL_PAINT := 0x182444
const MIGUEL_STRIPE := 0x8db8f5
const CASE_X := -0.853
const HINGE := Vector3(-1.184,1.35,0)
var toti: bool
var lid := Node3D.new()
var badge := StandardMaterial3D.new()
var trim: int

func _init(for_toti := true) -> void:
	super("reparto")
	toti = for_toti
	title = "Pizzería Toti" if toti else "Burger Pizzería Miguel Ángel"
	paint = TOTI_PAINT if toti else MIGUEL_PAINT
	stripe = TOTI_STRIPE if toti else MIGUEL_STRIPE
	trim = 0xb6292f if toti else 0xad1641
	badge.albedo_texture = TOTI if toti else MIGUEL
	badge.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	badge.roughness = 0.87
	saddle = Vector3(-0.165,0.835,0)
	wheelbase = 1.22
	bar_height = 1.158
	rider_pitch = Vector2(0.06,0.13)

func _logo(parent: Node3D, at: Vector3, angles: Vector3, width: float) -> void:
	stamp(parent,at,angles,width,badge)

static func stamp(parent: Node3D, at: Vector3, angles: Vector3, width: float, material: StandardMaterial3D) -> void:
	var face := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(width,width/material.albedo_texture.get_size().aspect())
	face.mesh = quad
	face.material_override = material
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(face)
	face.position = at
	face.rotation = angles

func build(_crate: bool) -> void:
	_build_frame()
	# Pressed spine, apron, side covers and horizontally mounted engine.
	rod(DARK,-0.36,0.68,-0.093,0.325,0.089)
	rod(stripe,-0.105,0.312,0.357,0.777,0.078)
	box(paint,0.259,0.616,0,0.59,0.135,0.308,0.94)
	box(paint,0.403,0.849,0,0.242,0.13,0.32,1.48)
	box(stripe,0.442,0.881,0,0.054,0.112,0.332,-0.09)
	box(paint,-0.29,0.623,0,0.624,0.196,0.287,0.16)
	box(paint,-0.13,0.512,0,0.252,0.204,0.265,-0.34)
	box(DARK,-0.24,0.778,0,0.471,0.113,0.302,0.046)
	ball(DARK,-0.021,0.786,0,0.116,0.054,0.143)
	axle(IRON,-0.104,0.314,0.139,0.316)
	axle(CHROME,-0.105,0.313,0.092,0.332)
	for j in 5:
		box(IRON if j%2 else DARK,0.04+j*0.033,0.297,0,0.03,0.156,0.19,0.08)
	mud(DARK,-0.61,0.36,0.15,0.41,3.54)
	rod(IRON,0.13,0.26,0.05,0.166,0.036,-0.123)
	rod(DARK,0.05,0.166,-0.672,0.259,0.046,-0.136)
	rod(CHROME,-0.25,0.209,-0.692,0.267,0.065,-0.14)
	for s in [-1,1]:
		rod(DARK,-0.61,TYRE,-0.122,0.31,0.031,s*0.089)
		rod(CHROME,-0.6,TYRE,-0.431,0.69,0.022,s*0.107)
		rod(stripe,-0.545,0.414,-0.433,0.681,0.036,s*0.107)
		box(stripe,-0.264,0.638,s*0.146,0.459,0.042,0.008,0.16)
		box(trim,0.243,0.59,s*0.157,0.274,0.026,0.008,0.94)
		# Triangulated rack, independent of the seat.
		rod(IRON,-0.43,0.747,-1.082,0.815,0.023,s*0.12)
		rod(IRON,-0.612,0.32,-0.942,0.816,0.018,s*0.104)
		box(GOLD,-0.991,0.769,s*0.188,0.076,0.056,0.073)
	box(RED,-1.047,0.773,0,0.047,0.089,0.269)
	box(DARK,CASE_X,0.839,0,0.676,0.047,0.574)
	# Hollow thermal carrier with reflective tape, hinged lid and shop signs.
	box(paint,CASE_X,0.886,0,0.658,0.062,0.686)
	for s in [-1,1]:
		box(paint,CASE_X,1.119,0.327*s,0.662,0.45,0.036)
		box(paint,CASE_X+s*0.312,1.119,0,0.036,0.45,0.633)
		for t in [-1,1]:
			box(stripe,CASE_X+s*0.321,1.113,0.336*t,0.035,0.46,0.035)
	box(stripe,CASE_X,0.892,0,0.68,0.045,0.709)
	for s in [-1,1]:
		box(stripe,CASE_X,1.34,0.335*s,0.68,0.045,0.039)
		box(stripe,CASE_X+s*0.321,1.34,0,0.038,0.045,0.664)
	box(LIGHT,CASE_X,0.929,0,0.671,0.017,0.699)
	_merge_shell(frame)
	# Both couriers inherit a stand. The delivery model has no visible
	# kickstand, but it still needs a parent when the vehicle is freed.
	frame.add_child(stand)
	stand.hide()
	for s in [-1,1]:
		_logo(frame, Vector3(CASE_X,1.124,0.348*s),Vector3(0,0 if s==1 else PI,0),0.593 if toti else 0.493)
	_logo(frame, Vector3(CASE_X-0.334,1.124,0), Vector3(0,-PI/2,0),0.604 if toti else 0.493)
	_group(lid,HINGE,frame)
	box(paint,CASE_X,1.391,0,0.701,0.066,0.721)
	box(stripe,CASE_X,1.368,0,0.71,0.024,0.73)
	box(DARK,-0.493,1.348,0,0.026,0.077,0.098)
	_merge_shell(lid)
	_logo(lid,Vector3(CASE_X,1.426,0)-HINGE,Vector3(-PI/2,0,0),0.582)
	for s in [1,-1]:
		var peg := P.part("box",DARK,Vector3(0.031,0.282,s*0.186),Vector3(0.126,0.047,0.161))
		frame.add_child(peg)
		pedals.append(peg)
	# Steering assembly with headlight, indicators and twin mirrors.
	_group(fork,STEM,frame)
	for s in [-1,1]:
		rod(CHROME,0.61,TYRE,0.414,0.876,0.029,0.085*s)
		rod(paint,0.61,TYRE,0.525,0.541,0.042,0.085*s)
		ball(GOLD,0.466,1.075,0.176*s,0.042,0.039,0.043)
	mud(paint,0.61,0.367,0.16,0.41,3.43)
	rod(IRON,0.42,0.79,0.35,1.103,0.042)
	bars(0.35,1.073,0.328,bar_height-1.073)
	box(paint,0.397,1.092,0,0.204,0.172,0.371,0.071)
	box(CHROME,0.492,1.101,0,0.041,0.132,0.269,0.071)
	box(LIGHT,0.516,1.102,0,0.013,0.106,0.241,0.071)
	_merge_shell(fork)
	_group(mirror,Vector3(0.32,bar_height,0),fork)
	for s in [-1,1]:
		bar(IRON,Vector3(0.314,bar_height,s*0.192),Vector3(0.415,1.369,s*0.365),0.012)
		ball(DARK,0.415,1.368,s*0.365,0.038,0.061,0.086)
		ball(CHROME,0.395,1.368,s*0.365,0.024,0.052,0.076)
	_merge_shell(mirror)
	_headlight(Vector3(0.54,1.1,0))
	for x in [-0.61,0.61]:
		var wheel := Node3D.new()
		wheels.append(wheel)
		_group(wheel,Vector3(x,TYRE,0),frame if x<0 else fork)
		hoop(RUBBER,x,TYRE,0,0.248,0.046)
		hoop(CHROME,x,TYRE,0,0.203,0.017)
		for j in 8:
			var a := TAU*j/8.0
			rod(IRON,x,TYRE,x+cos(a)*0.205,TYRE+sin(a)*0.205,0.015)
		axle(CHROME,x,TYRE,0.077,0.123)
		axle(IRON,x,TYRE,0.028,0.199)
		P.merge_under(wheel)
	P.thin(self)
