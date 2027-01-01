extends Node3D
## Temporary visitors, attached to the existing rooms. +Z points into the room.
const Fair = preload("res://scripts/feria_mazo.gd")
const Post = preload("res://scripts/correa_moto.gd")
const WENCES := {"shirt":0x22666f,"top":6,"hair":0x563320,"hair_style":4,"brows":1,"glasses":2,"skin":0xe1a177}
const JUSTI := {"shirt":0xcc3859,"top":3,"hair":0x732f24,"hair_style":54,"earrings":2,"lashes":2,
	"glasses":13,"head_shape":1,"brows":5,"mark":3}
const ROSE := 0xb52648
const TEAL := 0x155268
const GOLD := 0xffb534
const CREAM := 0xffefcb
var kind := ""
var cast := {}
var elapsed := 0.0
const Sweeper = preload("res://scripts/multiusos.gd")

func guest(id: String,x: float,z: float,look: Dictionary,h := PI):
	var a = Fair.guest(self,id,Vector3(x,0,z),h,look)
	cast[id] = a
	return a

func sign_at(text: String,x: float,y: float,z: float,k: float,ink := 0xfff3d4) -> Label3D:
	var l := Fair.label(self,text,Vector3(x,y,z),k)
	l.rotation.y = PI
	l.outline_size = 0
	l.modulate = Color.hex((ink<<8)+255)
	return l

func box(c: int,x: float,y: float,z: float,w: float,h: float,depth: float) -> void:
	Fair.part(self,"box",c,Vector3(x,y,z),Vector3(w,h,depth))

func build(q,id: String) -> void:
	kind = id
	match id:
		"office":
			var room = q.G.world.correos.tienda
			for i in [2,3]:
				var p: Vector2 = q.window(i).keeper-room.INSIDE
				var who := "salva" if i==2 else "chechu"
				var a = guest(who,p.x,p.y,Post.SALVA if i==2 else Post.CHECHU)
				Post.uniform(a,who)
				sign_at(Loc.t("n_"+who),p.x,2.24,p.y-0.6,0.0036).outline_size = 12
		"radio":
			_radio(q)
		"archive":
			_archive(q)
			return
	for m in find_children("*","VisualInstance3D",true,false):
		m.layers = 1<<10

func _radio(q) -> void:
	# Leave the walk to the notice board clear on both sides.
	box(TEAL,0,1.65,10.64,5.55,3.3,0.12)
	var solid := StaticBody3D.new()
	add_child(solid)
	solid.collision_mask = 0
	var bounds := CollisionShape3D.new()
	solid.add_child(bounds)
	var shape := BoxShape3D.new()
	shape.size = Vector3(5.45,2,2.04)
	bounds.position = Vector3(0,1,9.6)
	bounds.shape = shape
	if q.G.day_n%3==0:
		var cleaner = guest("multiusos",-3.14,10.38,Sweeper.LOOK,PI+0.56)
		cleaner._hr.add_child(Sweeper.broom())
	box(ROSE,0,2.52,10.51,5.52,0.78,0.13)
	for s in [-1,1]:
		for i in 8:
			box(GOLD,s*(2.55-i*0.115),2.52,10.42,0.065,0.13+0.38*absf(sin(i*1.3)),0.05)
	for y in [0.2,2.05,2.97]:
		box(CREAM,0,y,10.49,5.52,0.046,0.06)
	sign_at("RADIO PATIO",0,2.55,10.415,0.0065)
	for i in 3:
		var x := (1-i)*1.58
		var id: String = ["wences","justi","maruja"][i]
		var a = guest(id,x,9.43,[WENCES,JUSTI,q.G.named.maruja.look_data][i],PI+(1-i)*0.23)
		var c: int = [TEAL,ROSE,TEAL][i]
		box(0x875035,x,0.42,8.85,1.43,0.84,0.44)
		box(c,x,0.46,8.61,1.36,0.63,0.06)
		box(GOLD,x,0.89,8.85,1.5,0.10,0.55)
		sign_at(Loc.t("n_"+id).to_upper(),x,0.47,8.565,0.0035)
		box(CREAM,x-0.16,0.95,8.85,0.44,0.016,0.28)
		box(0x25212b,x+0.37,1.08,8.9,0.036,0.29,0.036)
		Fair.part(self,"ball",ROSE if i!=1 else TEAL,Vector3(x+0.37,1.195,8.9),Vector3(0.102,0.11,0.102))
		if i<2: headphones(a)

static func headphones(a) -> void:
	# Sit the band behind Justi's quiff, above the higher crown.
	if a.look.get("hair_style",0)==preload("res://scripts/peinados_plaza.gd").RULO_ALTO:
		var headset := Fair.group(a.neck,Vector3(0,1.36,0))
		headset.rotation.x = -0.22
		var arc := PackedVector2Array([Vector2(0.49,0.10),Vector2(0.52,0.32),Vector2(0.49,0.52),
			Vector2(0.41,0.67),Vector2(0.30,0.76),Vector2(0.16,0.81),Vector2(0,0.83)])
		for s in [-1,1]:
			Fair.part(headset,"ball",0x211c29,Vector3(s*0.48,0,0),Vector3(0.11,0.195,0.17))
			for i in range(1,arc.size()):
				var mid := (arc[i-1]+arc[i])*0.5
				var step := arc[i]-arc[i-1]
				Fair.part(headset,"box",0x211c29,Vector3(s*mid.x,mid.y,0),Vector3(step.length()+0.012,0.042,0.10),Vector3(0,0,s*step.angle()))
		Fair.Parts.merge_under(headset)
		return
	for s in [-1,1]:
		Fair.part(a.neck,"ball",0x211c29,Vector3(s*0.49,1.31,0),Vector3(0.11,0.195,0.17))
	Fair.part(a.neck,"ball",0x211c29,Vector3(0,1.83,-0.05),Vector3(0.31,0.045,0.093))

func _archive(q) -> void:
	guest("maruja",-0.65,0,q.G.named.maruja.look_data,PI-0.3)
	box(0x79544b,0,1.7,1.18,10,5,0.18)
	box(0x9a6546,0,-0.1,0,10,0.2,10)
	for i in 6:
		var x := 2.45-i*0.98
		for j in 4:
			var y := 0.35+j*0.64
			box(0x4b2824,x,y,0.8,0.98,0.64,0.52)
			box(0x99583b,x,y,0.505,0.91,0.58,0.09)
			box(0xf4deaf,x,y+0.085,0.45,0.84,0.28,0.03)
			box(0x442f30,x,y-0.16,0.39,0.36,0.063,0.1)
			var tag: String = Loc.t("ar_file"+str(i)) if j==3 else ["P – Z","G – O","A – F"][j]
			sign_at(tag,x,y+0.085,0.42,0.00137,0x382221)
	box(0x6a362d,0,0.73,-0.89,4.5,0.13,0.98)
	for i in 5:
		box(CREAM,1.26,0.84+i*0.098,-0.83,0.65,0.095,0.62)
		box(ROSE if i%2 else TEAL,1.26,0.89+i*0.098,-0.83,0.68,0.018,0.65)
	box(CREAM,-0.22,0.81,-0.96,1.15,0.026,0.71)
	var lamp := OmniLight3D.new()
	add_child(lamp)
	lamp.position = Vector3(1,2.7,-2.3)
	lamp.light_color = Color("ffe0ac")
	lamp.omni_range = 7
	lamp.light_energy = 1.65

func tick(dt: float) -> void:
	elapsed += dt
	for a in cast.values():
		if a.name=="multiusos":
			a.hand_at = Sweeper.HAND + Vector3(sin(elapsed*3)*0.16,0,0)
		a.anim(false,dt,0)
		a.neck.rotation.y = 0.17*sin(elapsed+2*a.position.x)
