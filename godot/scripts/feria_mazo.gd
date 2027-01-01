extends Node3D
## Stage the booth, practices and contest in the existing bullring.
const Parts = preload("res://scripts/parts.gd")
const Chara = preload("res://scripts/chara.gd")
const RED := 0xa5352c
const SUN := 0xf6c653
const WHITE := 0xfff0cc
const IRON := 0x29262a
const OAK := 0x925332
const NEIGHBOURS := {"r":"reme", "m":"modesto", "n":"nico"}
const LOOKS := {
	"r":{"shirt":0x287a72,"hair":0xaaa19b,"hair_style":53,"glasses":13,"earrings":5,"top":7,"nose":1,
		"mark":7,"blush":2,"scale":0.95,"skin":0xf0b584,"lashes":1},
	"m":{"shirt":0xf8e4ba,"hair":0x878681,"hair_style":10,"hat":"beret","face":4,"brows":1,"top":6,"skin":0xe7a674,"shoes":0x412f22,"build":1.1},
	"n":{"shirt":0x2773a5,"hair":0x4c3021,"hair_style":8,"face":5,"top":4,"skin":0xe4a375,"shoes":0xfffaf3,"scale":1.04},
}
class Guest extends Chara:
	var id := ""
	var look_data := {}

var people := {}
var booth: Node3D
var machine: Node3D
var lid: Node3D
var pedal: Node3D
var cart: Node3D
var post: Label3D
var ring

static func part(parent,kind: String,color: int,at: Vector3,size: Vector3,rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := Parts.part(kind,color,at,size)
	parent.add_child(mesh)
	mesh.rotation = rot
	return mesh

static func group(parent,at := Vector3.ZERO) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = at
	return node

static func label(parent,words: String,at: Vector3,px: float) -> Label3D:
	var sign := Label3D.new()
	parent.add_child(sign)
	sign.text = words
	sign.position = at
	sign.font_size = 56
	sign.outline_size = 9
	sign.pixel_size = px
	sign.modulate = Color("fff3d4")
	sign.outline_modulate = Color("57281c")
	return sign

static func guest(parent,id: String,at: Vector3,face: float,look: Dictionary) -> Guest:
	var actor := Guest.new()
	parent.add_child(actor)
	actor.name = id
	actor.look_data = look.duplicate()
	actor.setup(actor.look_data)
	actor.collision_layer = 0
	actor.collision_mask = 0
	actor.position = at
	actor.h = face
	actor.sync()
	dress(actor,id)
	return actor

static func dress(actor, id: String) -> void:
	if id=="m":
		# A very long, rounded nose. Keep both eyes clear from the front.
		actor._acc("ball",0xd98b5f,Vector3(0,1.35,0.594),Vector3(0.103,0.098,0.195)).rotation.x = 0.18
		actor._acc("ball",0xe39769,Vector3(0,1.315,0.73),Vector3(0.116,0.093,0.108))
	if id=="n":
		actor._acc("box",0x182535,Vector3(-0.385,0.73,0.052),Vector3(0.14,0.092,0.13))

func build(place) -> void:
	ring = place
	global_position = ring.global_position
	booth = group(self,Vector3(23.7,0.04,19.5))
	booth.rotation.y = 0.88
	var b := booth
	part(b,"box",0x296451,Vector3(0,0.48,0.36),Vector3(2.84,0.94,0.42))
	for x in [-1.34,1.34]:
		for z in [-0.74,-0.22]:
			part(b,"box",OAK,Vector3(x,1.5,z),Vector3(0.095,2.38,0.095))
	part(b,"box",OAK,Vector3(0,0.95,0.36),Vector3(2.94,0.10,0.64))
	part(b,"box",OAK,Vector3(0,0.12,-0.42),Vector3(2.55,0.24,1.10))
	for i in 13:
		part(b,"box",RED if i%2==0 else WHITE,Vector3((i-6)*0.245,2.53,0),Vector3(0.245,0.12,2.02),Vector3(0.14,0,0))
		part(b,"box",RED if i%2==0 else WHITE,Vector3((i-6)*0.245,2.27,0.98),Vector3(0.245,0.25,0.05))
	part(b,"box",RED,Vector3(0,2.56,0.85),Vector3(2.12,0.37,0.1))
	label(b,"T A Q U I L L A",Vector3(0,2.56,0.91),0.0043)
	for i in 3:
		part(b,"box",SUN if i==0 else WHITE,Vector3(-0.86+i*0.24,1.016,0.35),Vector3(0.18,0.028,0.33),Vector3(0,i*0.17,0))
	make_machine(b,Vector3(3.0,0,0.43))
	for id in LOOKS:
		people[id] = guest(self,id,Vector3.ZERO,0,LOOKS[id])
	cart = charge(self,true)
	post = label(self,"",Vector3.ZERO,0.0048)
	post.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	post.no_depth_test = true

func make_machine(parent,at: Vector3) -> void:
	machine = group(parent,at)
	var b := machine
	for x in [-0.57,0.57]:
		for z in [-0.24,0.24]:
			part(b,"box",IRON,Vector3(x,0.41,z),Vector3(0.063,0.81,0.066))
		part(b,"box",IRON,Vector3(x,0.05,0),Vector3(0.10,0.09,0.67))
	part(b,"box",OAK,Vector3(0,0.84,0),Vector3(1.48,0.119,0.785))
	lid = group(b,Vector3(-0.74,0.874,0))
	part(lid,"box",0xc88b56,Vector3(-0.345,0,0),Vector3(0.70,0.058,0.76))
	part(lid,"box",SUN,Vector3(0,0.022,0),Vector3(0.045,0.03,0.44))
	var mark := label(lid,"M · R  ─────",Vector3(-0.34,0.033,0),0.0016)
	mark.rotation.x = -PI/2
	mark.modulate = Color("613421")
	mark.outline_size = 0
	pedal = group(b,Vector3(0,0.16,0.06))
	for i in 7:
		part(pedal,"box",IRON,Vector3((i-3)*0.081,0,0),Vector3(0.05,0.04,0.38))
	for z in [-0.16,0.16]:
		part(pedal,"box",IRON,Vector3(0,0,z),Vector3(0.58,0.03,0.04))
	part(b,"box",IRON,Vector3(0,0.93,0),Vector3(0.98,0.07,0.45))
	part(b,"cyl",IRON,Vector3(0.26,1.13,0),Vector3(0.145,0.41,0.145))
	part(b,"box",IRON,Vector3(-0.045,1.316,0),Vector3(0.78,0.177,0.24))
	part(b,"box",SUN,Vector3(-0.045,1.326,0.121),Vector3(0.61,0.016,0.008))
	part(b,"cyl",IRON,Vector3(-0.36,1.26,0),Vector3(0.101,0.27,0.107))
	part(b,"cyl",0xbfc4c1,Vector3(-0.36,1.047,0),Vector3(0.011,0.18,0.011))
	part(b,"ring_thin",IRON,Vector3(0.486,1.276,0),Vector3.ONE*0.209,Vector3(0,0,PI/2))
	part(b,"cyl",RED,Vector3(0.21,1.47,0),Vector3(0.068,0.129,0.068))
	part(b,"ring_thin",IRON,Vector3(0.48,0.47,0),Vector3.ONE*0.31,Vector3(0,0,PI/2))
	for i in 4:
		part(b,"box",IRON,Vector3(0.48,0.47,0),Vector3(0.033,0.58,0.024),Vector3(i*PI/4,0,0))

# A self-contained room for the return. Josefa can be met anywhere on her route.
func sewing_room(look: Dictionary) -> void:
	part(self,"box",0xf4deba,Vector3(0,1.9,-1.49),Vector3(18,6,0.2))
	part(self,"box",0xc57442,Vector3(0,-0.07,1),Vector3(18,0.14,8))
	for i in 15:
		part(self,"box",0x64807a if i%2 else 0x597471,Vector3((i-7)*0.69,0.44,-1.37),Vector3(0.68,0.88,0.085))
	part(self,"box",OAK,Vector3(0,0.91,-1.37),Vector3(16,0.075,0.19))
	# Lace curtains, thread shelf and two embroidered flowers in wooden hoops.
	part(self,"box",OAK,Vector3(-2.61,1.91,-1.31),Vector3(1.8,1.94,0.14))
	for i in 4:
		part(self,"box",0xabe1ea,Vector3(-3.01+(i%2)*0.8,1.49+floorf(i/2.0)*0.87,-1.23),Vector3(0.73,0.80,0.03))
	for i in 8:
		part(self,"cyl",WHITE if i%2 else 0xf0dcbd,Vector3(-3.51+0.12*(i%4)+1.4*floorf(i/4.0),1.85,-1.13),Vector3(0.107,2.09,0.089))
	for i in 2:
		var frame := group(self,Vector3(0.14+i*0.68,2.15-i*0.28,-1.26))
		part(frame,"cyl",OAK,Vector3.ZERO,Vector3(0.32,0.09,0.32),Vector3(PI/2,0,0))
		part(frame,"cyl",WHITE,Vector3(0,0,0.05),Vector3(0.279,0.018,0.279),Vector3(PI/2,0,0))
		for k in 6:
			var a := k*PI/3
			part(frame,"ball",RED if i else 0x397d75,Vector3(sin(a)*0.11,cos(a)*0.11,0.063),Vector3(0.068,0.068,0.014))
		part(frame,"ball",SUN,Vector3(0,0,0.07),Vector3(0.07,0.07,0.018))
	part(self,"box",OAK,Vector3(2.4,1.58,-1.14),Vector3(1.8,0.079,0.42))
	for i in 6:
		var bobbin := group(self,Vector3(1.75+i*0.26,1.78,-1.12))
		part(bobbin,"cyl",WHITE,Vector3.ZERO,Vector3(0.106,0.32,0.106))
		part(bobbin,"cyl",[RED,SUN,IRON,0x29716d,0xc96a6a,0x6a87b4][i],Vector3.ZERO,Vector3(0.111,0.25,0.111))
	make_machine(self,Vector3(0.19,0,0.68))
	people.j = guest(self,"j",Vector3(-0.74,0,0.03),0.57,look)
	people.r = guest(self,"r",Vector3(1.29,0,0.15),-0.63,LOOKS.r)
	part(self,"box",RED,Vector3(-0.86,0.94,0.77),Vector3(0.58,0.075,0.43))
	var light := OmniLight3D.new()
	add_child(light)
	light.position = Vector3(-1,3.8,2.5)
	light.omni_range = 8.0
	light.light_energy = 0.63

func _put(id: String,pos: Vector3,yaw: float) -> void:
	var n = people[id]
	n.position = pos
	n.h = yaw
	n.sync()
	n.show()

func arrange(st: String,restored: bool) -> void:
	for actor in people.values():
		actor.hide()
	booth.visible = restored
	machine.visible = st in ["maquina","salida"]
	lid.rotation.z = 0
	pedal.rotation.x = -0.21
	cart.visible = st in ["ensayo","padre"]
	if st in ["reme","obra","entradas","maquina","salida","done"]:
		var offs := Vector3(0,0.24,-0.46) if restored else Vector3(0,0,0.6)
		_put("r",booth.transform*offs,booth.rotation.y)
	if st=="salida":
		_put("r",booth.transform*Vector3(0,0,3.35),booth.rotation.y)
		lid.rotation.z = -PI
		pedal.rotation.x = PI/2
	if st=="entradas":
		_put("m",booth.transform*Vector3(0.62,0,1.16),booth.rotation.y+PI+0.52)
		_put("n",booth.transform*Vector3(-1.14,0,1.32),booth.rotation.y+1.39)
	if st in ["ensayo","final","done"]:
		_put("n",Vector3(7,0.05,10),0.61)
		_put("m",Vector3(5,0.05,10),-2.65)
		cart.position = Vector3(8.7,0.05,10)
		cart.rotation.y = PI
	if st=="padre":
		_put("m",Vector3(-14,0.05,7.6),2.35)
		_put("n",Vector3(-12.2,0.05,8.35),-1.6)
		cart.position = Vector3(-14.21,0.05,5.78)
		cart.rotation.y = 1.24

func _process(dt: float) -> void:
	if visible:
		for n in people.values():
			if n.visible:
				n.idle_tick(dt)

static func charge(parent,training: bool,coat := 0x332a28) -> Node3D:
	var rig := group(parent)
	var hide_color := coat if not training else 0x875032
	if training:
		part(rig,"box",RED,Vector3(0,0.775,0),Vector3(0.92,0.87,1.35))
		for s in [-1,1]:
			part(rig,"cyl",IRON,Vector3(s*0.49,0.32,0),Vector3(0.32,0.104,0.32),Vector3(0,0,PI/2))
			part(rig,"cyl",SUN,Vector3(s*0.555,0.32,0),Vector3(0.127,0.106,0.127),Vector3(0,0,PI/2))
			part(rig,"box",OAK,Vector3(s*0.35,0.86,-1.03),Vector3(0.075,0.069,1.42))
			part(rig,"box",WHITE,Vector3(s*0.465,0.94,0),Vector3(0.014,0.133,1.34))
	else:
		part(rig,"ball",hide_color,Vector3(0,1.0,0),Vector3(0.59,0.62,1.12))
		part(rig,"ball",hide_color,Vector3(0,1.17,0.52),Vector3(0.68,0.69,0.74))
		for i in 4:
			var foot := group(rig,Vector3(0.36 if i%2 else -0.36,0.86,0.67 if i<2 else -0.64))
			foot.name = "Leg"+str(i)
			part(foot,"ball",hide_color,Vector3(0,-0.28,0),Vector3(0.143,0.39,0.167))
			part(foot,"cyl",hide_color,Vector3(0,-0.58,0),Vector3(0.099,0.45,0.099))
			part(foot,"box",0x191719,Vector3(0,-0.775,0.035),Vector3(0.184,0.151,0.23))
		part(rig,"cyl",hide_color,Vector3(0,0.91,-1.06),Vector3(0.042,0.95,0.042),Vector3(0.38,0,0))
		part(rig,"ball",IRON,Vector3(0,0.45,-1.24),Vector3(0.082,0.19,0.09))
	var head := group(rig,Vector3(0,0.97,0.85 if training else 1.14))
	head.name = "Testuz"
	part(head,"ball",hide_color,Vector3.ZERO,Vector3(0.477,0.47,0.475))
	part(head,"ball",0x715249,Vector3(0,-0.15,0.365),Vector3(0.325,0.223,0.244))
	for s in [-1,1]:
		part(head,"ball",IRON,Vector3(s*0.133,-0.127,0.588),Vector3(0.043,0.033,0.035))
		part(head,"ball",WHITE,Vector3(s*0.247,0.096,0.377),Vector3.ONE*0.077)
		part(head,"ball",IRON,Vector3(s*0.239,0.093,0.433),Vector3.ONE*0.048)
		part(head,"ball",hide_color,Vector3(s*0.47,0.086,-0.16),Vector3(0.214,0.086,0.102),Vector3(0,0,s*0.34))
		part(head,"cyl",WHITE,Vector3(s*0.472,0.312,0),Vector3(0.106,0.443,0.108),Vector3(0,0,-s*1.21))
		part(head,"cone",WHITE,Vector3(s*0.725,0.572,0.083),Vector3(0.111,0.435,0.109),Vector3(0.42,0,-s*0.26))
		if training:
			part(head,"ball",RED,Vector3(s*0.78,0.762,0.17),Vector3.ONE*0.105)
	return rig
