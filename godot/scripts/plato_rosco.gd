extends Node3D
## Temporary rearrangement of the existing Radio Patio studio. The desk,
## hosts and camera are restored before the conversation about the tape.
const Fair = preload("res://scripts/feria_mazo.gd")
const LAYER := 1<<10
const SEAT := Vector3(1.43,0,0)
const HUB := Vector3(1.43,1.56,0.72)
const RAD := 1.335
const NAVY := 0x14283c
const TEAL := 0x165467
const RED := 0xb42748
const GOLD := 0xffc252
const IVORY := 0xfff6d9
const WHITE := 0xf4f3ec
const LOCUTORS := {"justi":Vector3(-0.74,0,-0.13),"wences":Vector3(-2.39,0.12,-0.65),"maruja":Vector3(-3.91,0.12,-0.62)}
const LENSES := [Color("1464ae"),Color("098459"),Color("c12a43"),Color("b66511")]
const LIT := Color("ffdb58")
var ui
var studio
var hidden := []
var saved := {}
var actor
var lap_hands: Array
var dots := []
var faces := []
var glyphs := []
var cards: Node3D
var dividers := []
var earpiece: Node3D
var meter := []
var chair: Node3D
var active := -1

func mount(panel) -> void:
	ui = panel
	studio = get_parent()
	position = Vector3(0,0,8.05)
	rotation.y = PI
	var room = studio.get_parent()
	# The exit marker can still be visible on entry from the replay menu.
	for prop in [room.table_props,studio.cast.get("multiusos"),ui.G.entradas.mark_of(room,true)]:
		if prop!=null and prop.visible:
			prop.hide()
			hidden.append(prop)
	# Keep the original painted wall. Fold away the three regular desks.
	for n in studio.get_children():
		if n is VisualInstance3D and n.visible and (n.position.z<10.36 or n is Label3D):
			n.hide()
			hidden.append(n)
	for id in LOCUTORS:
		var a = studio.cast[id]
		saved[id] = [a.transform,a.neck.rotation,a.inner.rotation,a._hl.position,a._hr.position]
		a.transform = transform*Transform3D(Basis(Vector3.UP,0.2 if id=="justi" else 0.30),LOCUTORS[id])
		a.reset_physics_interpolation()
	_booth()
	_chair()
	_ring()
	for n in find_children("*","VisualInstance3D",true,false):
		n.layers = LAYER
		if n is GeometryInstance3D: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func dismantle() -> void:
	for id in saved:
		var a = studio.cast[id]
		a.glad_eyes(false)
		a.transform = saved[id][0]
		a.neck.rotation = saved[id][1]
		a.inner.rotation = saved[id][2]
		a.box_hands(saved[id][3],saved[id][4])
		a.reset_physics_interpolation()
	for n in hidden: n.show()
	hide()
	queue_free()
	ui.G.archivo.studio_view()
	ui.G.cam.reset_physics_interpolation()

func _box(parent,c: int,at: Vector3,size: Vector3) -> MeshInstance3D:
	return Fair.part(parent,"box",c,at,size)

func _rod(parent,c: int,a: Vector3,b: Vector3,width: float,depth := 0.0) -> MeshInstance3D:
	var bar := Fair.part(parent,"box" if depth>0 else "cyl",c,(a+b)*0.5,Vector3(width,a.distance_to(b)+0.006,depth if depth>0 else width))
	bar.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
	return bar

func _wire(points: Array) -> void:
	for i in range(1,points.size()): _rod(self,0x26202a,points[i-1],points[i],0.017)

func _booth() -> void:
	# Two folded acoustic screens, a worn oval rug and the operator's desk.
	for j in range(-13,14):
		var length := 0.1+0.36*absf(sin(j*0.52)*cos(j*0.17))
		_box(self,IVORY,Vector3(j*0.119,2.52,-2.36),Vector3(0.062,length,0.05))
	for side: int in [-1,1]:
		var wing := Fair.group(self,Vector3(side*4.24,0,-2.16))
		wing.rotation.y = -side*0.17
		_box(wing,TEAL,Vector3(0,1.65,0),Vector3(3.12,3.3,0.12))
		for j in 9:
			_box(wing,0x113c50,Vector3(-1.36+j*0.34,1.65,0.064),Vector3(0.092,3.25,0.07))
		for y in [0.26,2.52,2.92]:
			_box(wing,GOLD if y==2.52 else IVORY,Vector3(0,y,0.11),Vector3(3.1,0.035,0.03))
	for i in 3:
		Fair.part(self,"cyl",[NAVY,GOLD,TEAL][i],Vector3(-0.2,0.015+i*0.009,0),Vector3(4.05-i*0.12,0.022,1.74-i*0.055))
	var desk := Fair.group(self,Vector3(-3.15,0,-0.13))
	_box(desk,NAVY,Vector3(0,0.47,0),Vector3(2.84,0.94,0.64))
	_box(desk,0x965036,Vector3(0,0.96,0),Vector3(2.95,0.1,0.77))
	_box(desk,RED,Vector3(0,0.58,0.33),Vector3(2.66,0.5,0.035))
	Fair.label(desk,"RADIO PATIO",Vector3(0,0.58,0.36),0.0043).outline_size = 0
	_box(desk,0x2d3e51,Vector3(0.75,1.066,0),Vector3(0.98,0.12,0.49))
	for j in 6:
		_box(desk,[RED,IVORY,GOLD][j%3],Vector3(0.42+j*0.13,1.14,0.06),Vector3(0.075,0.042,0.14))
		meter.append(_box(desk,0x99ffce,Vector3(0.42+j*0.13,1.072,0.25),Vector3(0.079,0.066,0.016)))
	var stand := Fair.group(self,Vector3(-0.74,0,0.52))
	stand.rotation.y = 0.14
	_box(stand,NAVY,Vector3(0,0.46,0),Vector3(0.97,0.92,0.44))
	_box(stand,TEAL,Vector3(0,0.52,0.22),Vector3(0.88,0.73,0.04))
	_box(stand,GOLD,Vector3(0,0.93,0),Vector3(1.10,0.072,0.59))
	for j in 7:
		_box(stand,IVORY,Vector3((j-3)*0.089,0.57,0.26),Vector3(0.048,0.36-absf(j-3)*0.08,0.028))
	for x in [-4.26,-2.78,-1.13]:
		var p := Vector3(x,0.96,0.60 if x>-1.5 else -0.07)
		_rod(self,NAVY,p,p+Vector3.UP*0.29,0.022)
		Fair.part(self,"ball",RED,p+Vector3.UP*0.29,Vector3(0.094,0.117,0.094))
	_card_file()
	earpiece = Fair.group(self)
	Fair.part(earpiece,"ball",NAVY,Vector3.ZERO,Vector3(0.093,0.154,0.14))
	Fair.part(earpiece,"ball",TEAL,Vector3(-0.049,0,0.032),Vector3(0.065,0.112,0.105))
	cards = Fair.group(self)
	cards.scale = Vector3.ONE*0.83
	for i in 3:
		var card := Fair.group(cards,Vector3(i*0.012,i*0.01,i*0.007))
		card.rotation.z = -0.11+i*0.11
		_box(card,IVORY,Vector3.ZERO,Vector3(0.48,0.292,0.009))
	_box(cards,RED,Vector3(0.024,0.017,0.024),Vector3(0.36,0.085,0.01)).rotation.z = 0.11
	_wire([Vector3(-0.84,0.07,0.69),Vector3(-1.23,0.07,1.12),Vector3(-1.02,0.07,1.31),Vector3(-0.37,0.07,1.04),Vector3(0.24,0.07,1.27),Vector3(0.64,0.07,0.73)])
	_box(self,0x4c4947,Vector3(0.10,0.085,1.22),Vector3(0.092,0.018,0.236)).rotation.y = -0.12

func _card_file() -> void:
	# A wooden recipe box on the lectern, with three staggered index tabs.
	var file := Fair.group(self,Vector3(-0.77,0.969,0.605))
	file.scale = Vector3(0.84,0.76,0.84)
	_box(file,0x964f37,Vector3(0,0.075,0),Vector3(0.57,0.15,0.30))
	_box(file,0xe6a45e,Vector3(0,0.151,0),Vector3(0.588,0.026,0.315))
	_box(file,0x673c32,Vector3(0,0.075,0.151),Vector3(0.283,0.09,0.009))
	_box(file,GOLD,Vector3(0,0.081,0.166),Vector3(0.148,0.025,0.028))
	for i in 3:
		var page := Fair.group(file,Vector3(0,0.158,0.093-0.085*i))
		dividers.append(page)
		_box(page,IVORY,Vector3(0,0.046,0),Vector3(0.51,0.142,0.044))
		var tag := Vector3((i-1)*0.154,0.157,0)
		_box(page,[TEAL,RED,NAVY][i],tag,Vector3(0.132,0.11,0.026))
		Fair.label(page,["A","Ñ","Z"][i],tag+Vector3(0,0,0.015),0.00155).outline_size = 0

func _chair() -> void:
	# Stackable white terrace chair. Splayed legs, slotted fan back, a single
	# bowed rim that runs down to the armrests. +Z is the front of the seat.
	chair = Fair.group(self,SEAT+Vector3.UP*0.054)
	chair.rotation.y = -0.13
	Fair.part(chair,"pollard",WHITE,Vector3(0,0.515,0),Vector3(0.626,0.07,0.483))
	for s: int in [-1,1]:
		for z: int in [-1,1]:
			_rod(chair,WHITE,Vector3(0.598*s,0,0.443*z),Vector3(0.501*s,0.515,0.339*z),0.105,0.098)
		_rod(chair,WHITE,Vector3(s*0.506,0.49,0.349),Vector3(s*0.59,0.93,0.36),0.091,0.095)
		_rod(chair,WHITE,Vector3(s*0.59,0.92,0.39),Vector3(s*0.587,0.955,-0.304),0.108,0.069)
		_rod(chair,WHITE,Vector3(s*0.586,0.935,-0.271),Vector3(s*0.622,1.39,-0.52),0.047)
		_rod(chair,WHITE,Vector3(s*0.52,0.52,-0.29),Vector3(s*0.605,1.18,-0.411),0.092,0.086)
	# Outward-curved back gives the character room for the seated lean.
	for j in range(-4,5):
		var x := j/4.0
		_rod(chair,WHITE,Vector3(0.43*x,0.53,-0.43+0.07*x*x),Vector3(0.559*x,1.667-0.18*x*x,-0.88+0.231*x*x),0.080,0.052)
	for j in 16:
		var a := PI*j/16.0
		var b := PI*(j+1)/16.0
		_rod(chair,WHITE,_rim(a),_rim(b),0.056)
	_rod(chair,WHITE,Vector3(-0.49,0.72,-0.456),Vector3(0.49,0.72,-0.456),0.067,0.051)
	actor = Fair.Guest.new()
	actor.name = "Concursante"
	actor.look_data = ui.G.player.look.duplicate()
	chair.add_child(actor)
	actor.add_child(actor.sit(actor.look_data,false))
	actor.position = Vector3(0,0.578-0.26*actor.vis.scale.y,0.055)
	actor.collision_layer = 0
	actor.collision_mask = 0
	lap_hands = [actor._hl.position,actor._hr.position]

func _rim(a: float) -> Vector3:
	return Vector3(0.622*cos(a),1.37+0.321*sin(a),-0.52-0.36*sin(a))

func _ring() -> void:
	var hoop := Fair.group(self,HUB)
	for s: int in [-1,1]:
		var x := s*0.79
		_box(hoop,NAVY,Vector3(x,-1.245,0),Vector3(0.082,0.51,0.08))
		_box(hoop,0x574b47,Vector3(x,-1.476,0),Vector3(0.217,0.063,0.68))
	var wire := TorusMesh.new()
	wire.inner_radius = RAD-0.055
	wire.outer_radius = RAD+0.055
	wire.rings = 64
	wire.ring_segments = 6
	var rim := Fair.part(hoop,"ring",GOLD,Vector3.ZERO,Vector3.ONE,Vector3(PI/2,0,0))
	rim.mesh = wire
	for i in ui.LETTERS.size():
		var a: float = TAU*i/ui.LETTERS.size()
		var p := Vector3(sin(a),cos(a),0)*RAD
		var dot := Fair.group(hoop,p)
		var rot := Vector3(PI/2,0,0)
		Fair.part(dot,"cyl",NAVY,Vector3.ZERO,Vector3(0.169,0.116,0.169),rot)
		var f := Fair.part(dot,"cyl",0xffffff,Vector3(0,0,0.063),Vector3(0.141,0.032,0.141),rot)
		var face := StandardMaterial3D.new()
		face.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		f.material_override = face
		var letter := Fair.label(dot,ui._letter(i),Vector3(0,0,0.092),0.00445)
		letter.outline_size = 0
		dots.append(dot)
		faces.append(face)
		glyphs.append(letter)
		if i in [3,14,20]:
			var tape := Fair.group(hoop,Vector3(sin(a+0.13),cos(a+0.13),0)*RAD)
			tape.rotation.z = -a-0.13
			_box(tape,0x433d40,Vector3.ZERO,Vector3(0.055,0.127,0.125))

func lights() -> void:
	active = ui.at if ui.page=="rosco" and ui.answer<0 else -1
	for i in dots.size():
		var state: int = ui.state[i]
		var col: Color = LENSES[state]
		faces[i].albedo_color = LIT if i==active else col
		glyphs[i].modulate = Color("192941") if i==active else Color.WHITE
		dots[i].scale = Vector3.ONE
		dots[i].position.z = 0.0
		dots[i].rotation.z = 0.0
