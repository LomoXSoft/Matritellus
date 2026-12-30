extends RefCounted
## The same silhouette on the street, on the guide card and in sports kit.
const Wear = preload("res://scripts/jovenes.gd")
const Parts = preload("res://scripts/parts.gd")
const FACE := {"futura_viuda":true,"gender":1,"skin":0xedb082,"hair_style":21,"hair":0xdca252,
	"eyes":2,"eye_color":0x5b7346,"brows":9,"brow_color":0x583128,"lashes":2,"nose":6,
	"build":1.2,"scale":1.0,"earrings":2,"mark":3}
const STREET := {"shirt":0x1b5260,"shirt2":0xffe6c6,"top":1,"bottom":3,"shoe_type":15,"shoes":0x672838}
const SPORT := {"hat":"visera","hat_color":0xfffcf4,"shirt":0xeb146b,"top":39,"tennis_trim":0xffeecb,
	"bottom":4,"shoe_type":23,"shoes":0xfff9f0}

static func outfit(sport: bool) -> Dictionary:
	return FACE.merged(SPORT if sport else STREET)

static func dress(c,kit: bool) -> void:
	# Dark parting underneath the blonde ponytail.
	c._acc("ball",0x9b622f,Vector3(0,1.919,0.075) if not kit else Vector3(0,1.886,0.075),Vector3(0.019,0.023,0.19)).rotation.x=0.18
	if kit: return
	for sign_x in [-1,1]:
		var at := Vector3(sign_x*0.157,1.787,0.367)
		var rot := Vector3(-0.74,0.27*sign_x,sign_x*0.13)
		c._acc("ball",0x652535,at,Vector3(0.145,0.108,0.033)).rotation=rot
		c._acc("ball",0x251e32,at+Vector3(0,0.014,0.015),Vector3(0.127,0.089,0.03)).rotation=rot
		c._acc("ball",0x94798a,at+Vector3(0.022,0.048,0.014),Vector3(0.059,0.013,0.014)).rotation=rot
		Wear._wire(c.neck,0x652535,[at+Vector3(sign_x*0.113,0,0),Vector3(0.422*sign_x,1.69,0.075),Vector3(0.484*sign_x,1.42,-0.04)],0.016)
	Wear._wire(c.neck,0x652535,[Vector3(-0.06,1.8,0.406),Vector3(0.06,1.8,0.406)],0.017)
	for row in 3:
		for i in 10:
			var a := i*TAU/10+0.29*(row%2)+0.13
			var y := 0.39+row*0.19
			for j in 5:
				c._dot(0xffe4b7 if (i+row)%2 else 0xeb7463,a+cos(j*TAU/5)*0.07,y+sin(j*TAU/5)*0.032,0.027,0.31,0.01)
			c._dot(0xffb120,a,y,0.019,0.6,0.019)
	# Wine-coloured shoulder bag with a flap, piping and a brass clasp.
	var leather := 0x712339
	Wear._wire(c.inner,leather,[Vector3(-0.48,0.515,0.24),Vector3(-0.32,0.926,0.194),Vector3(-0.36,0.944,-0.13),Vector3(-0.54,0.5,-0.15)],0.026)
	for item in [[leather,0.434,0.215,0.273,0.466],[0xa2384d,0.512,0.24,0.129,0.472],[0xf5bd4a,0.455,0.265,0.067,0.083]]:
		c._acc("box",item[0],Vector3(-0.541,item[1],0.07),Vector3(item[2],item[3],item[4]))

static func racket() -> Node3D:
	var root := Node3D.new()
	root.name="Pala"
	for row in [[0x241733,0.23,0.046],[0xfe2877,0.209,0.05],[0x302440,0.193,0.054]]:
		# Broad solid face with a fluorescent rim and a staggered pattern of holes.
		Wear._part(root,"cyl",row[0],Vector3(0,0.422,0),Vector3(row[1],row[2],row[1]*1.12)).rotation.x=PI/2
	for x in range(-2,3):
		for y in range(-2,3):
			if x*x+y*y>6: continue
			Wear._part(root,"cyl",0xec84ac if x==0 or y==0 else 0x0d0915,Vector3(x*0.064,0.422+y*0.073,0),Vector3(0.015,0.059,0.015)).rotation.x=PI/2
	for side in [-1,1]:
		Wear._wire(root,0xff2770,[Vector3(0,0.08,0),Vector3(side*0.108,0.242,0)],0.027)
	Wear._part(root,"cyl",0xfdf6e1,Vector3.ZERO,Vector3(0.037,0.268,0.037))
	Wear._part(root,"cyl",0xf72263,Vector3(0,-0.134,0),Vector3(0.046,0.041,0.046))
	Parts.merge_under(root)
	root.scale=Vector3.ONE/0.12
	return root
