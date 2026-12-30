extends "res://scripts/obra.gd"
## The wedge at Los Arcos and Castilla-La Mancha, November 2024.
## Leave MaxiPrecio, including the porch and both striped awnings, to maxiprecio.gd.

const TREE := Vector2(108.36,230.45)
const ALONG := Vector2(-0.132,0.99125)
const BENCHES := [Vector2(111.38,227.56),Vector2(110.61,233.35)]
const SIGN := Vector2(109.98,238.77)
const BIN := Vector2(111.06,230.97)
const POTS := [Vector2(106.49,227.22),Vector2(108.54,233.45),Vector2(109.26,236.0)]
const METAL := 0x303636
const TRIM := 0xd5c3a5

func build(world) -> void:
	W = world
	name = "PlazoletaArcos"
	W.add_child(self)
	W.sin_muebles.append(Rect2(102.9,224.4,10.4,15.2))
	W.add_trees([[TREE.x,TREE.y,4,0.96,0.23]])
	# Use the regular street seats: sit, knock over, reset and cull like every other bench.
	var front := Vector2(-ALONG.y,ALONG.x)
	for p in BENCHES:
		W.extra_props.append(["bench",p,atan2(front.x,front.y),1])
	W.extra_props.append(["bin",BIN,0.0,1])
	W.extra_props.append(["sign",SIGN,0.38,3])
	_planter(TREE,2.0,2.0,0.37,true)
	for p in POTS:
		_planter(p,1.08,0.49,0.39,false)
	_white_house()
	_brick_corner()
	home()
	_commit()

func _planter(p: Vector2, width: float, depth: float, h: float, tree: bool) -> void:
	var y := MapData.foot(p)
	face(p,p+ALONG,y)
	var x := -width/2
	var z := -depth/2
	box(x,-0.17,z,width,h+0.12,depth,0xc0ad8e if tree else 0xe7d9bb)
	box(x-0.034,h-0.05,z-0.034,width+0.068,0.068,depth+0.068,0xf5ebd2)
	var inset := 0.145 if tree else 0.034
	box(x+inset,h+0.018,z+inset,width-2*inset,0.019,depth-2*inset,0x684328)
	solid(Vector3(p.x,y+h*0.41,p.y),Vector3(width,h+0.16,depth),-ALONG.angle())
	if tree:
		for i in 12:
			var a := TAU*i/12.0
			var r := 0.68 if i%3 else 0.79
			ball(Vector3(cos(a)*r,h+0.13,sin(a)*r),0.265,0x53813a if i%2 else 0x3f7039,0.85,7,4)
	else:
		for i in 4:
			var at := Vector3(-0.38+0.25*i,h+0.128+(i%2)*0.043,0.03 if i%2 else -0.035)
			ball(at,0.19,0x4e7e34 if i%2 else 0x648f47,0.80,7,4)
			for k in 3:
				var pos := at+Vector3(0.048*(k-1),0.127 if k==1 else 0.084,(k-1)*0.105)
				ball(pos,0.054,0xfbf0d4 if (k+i)%3 else 0xe45f58,0.77,5,3)

func _white_house() -> void:
	var a := Vector2(103.27,225.42)
	var b := Vector2(112.29,224.21)
	var w := face(a,b,-4.05)
	box(0,3.025,0,w,0.135,0.24,0xeadcc9)
	box(0,0.66,0,w,0.047,0.052,TRIM)
	# Slim wall light on the centre line between the two balconies.
	box(w/2-0.031,3.1,0.056,0.062,3.53,0.068,0x7d7c72)
	bar(Vector3(w/2,6.51,0.09),Vector3(w/2,6.88,0.84),0.052,0.052,0x777a72)
	box(w/2-0.137,6.83,0.73,0.274,0.086,0.445,0x5d6464)
	box(w/2-0.11,6.816,0.803,0.22,0.018,0.33,0xe4e1c3)
	box(w-1.42,6.2,-1.34,0.51,1.44,0.50,0xf6efde)
	box(w-1.49,7.63,-1.41,0.65,0.09,0.64,0xd5baa1)
	for i in [0.0,0.4]:
		box(w-1.42+i,7.72,-1.34,0.11,0.21,0.5,0xf6efde)
	box(w-1.51,7.93,-1.43,0.70,0.085,0.68,0xae5235)
	w = face(b,Vector2(113.39,202.38),-4.05)
	box(0,3.025,0,w,0.135,0.19,0xeadcc9)
	box(0,0.66,0,w,0.047,0.052,TRIM)
	_wire(w,6.12,0.085)
	_plate("C. de los Arcos",0.67,2.65)

func _plate(title: String,x: float,y: float) -> void:
	box(x-0.39,y-0.14,0.025,0.78,0.28,0.052,0x596266)
	box(x-0.373,y-0.123,0.077,0.746,0.246,0.011,0xf7f2e3)
	_text(title,Vector3(x,y,0.098),35,0x273b4b,0.0025)

func _wire(w: float, y: float, sag: float) -> void:
	for i in 4:
		var x := w*i/4
		var h := y-sag*sin(PI*i/4)
		var high := y-sag*sin(PI*(i+1)/4)
		bar(Vector3(x,h,0.077),Vector3(x+w/4,high,0.077),0.033,0.033,0x4c4039)

func _brick_corner() -> void:
	var a := Vector2(120.59,223.42)
	for side in [true,false]:
		var w := face(Vector2(121.88,208.83),a,-3.93) if side else face(a,Vector2(132.92,226.09),-3.93)
		for edge in [0.0,w/2+1.04]:
			box(edge,0.88,0.008,w/2-1.04,0.08,0.072,TRIM)
		box(0,3.07,0.008,w,0.12,0.26,0xa9684a)
		for i in 3:
			var x := w*(0.18+0.32*i)
			if not side and i!=1:
				x = w*(0.2 if i==0 else 0.8)
			var span := 2.23 if i==1 else (3.98 if side else 3.56)
			box(x-span/2,2.68,0.01,span,0.23,0.075,0xb66e50)
			for j in int(span/0.115):
				box(x-span/2+0.115*j,2.69,0.084,0.012,0.21,0.008,0xd7b494)
		_wire(w,2.98,0.083)
		if side:
			box(w-0.33,2.41,0.015,0.24,0.39,0.123,0xd8c6ae)
		else:
			_plate("C. del Molino",0.78,2.69)
			box(1.34,2.45,0.04,0.9,0.56,0.39,0xe1dfd7)
			box(1.41,2.49,0.435,0.46,0.46,0.018,0x47505a)
			for j in 9:
				box(1.405,2.5+0.05*j,0.455,0.47,0.014,0.025,0xe1dfd7)

# Model variants for props.gd. Keep the existing seat origin, collision and reset behaviour.
static func iron_bench(b: Node3D) -> void:
	for i in 6:
		b.add_child(Parts.part("box",METAL,Vector3(0,0.462,-0.165+i*0.078),Vector3(1.7,0.056,0.057)))
	for s: float in [-0.78,0.78]:
		for z: float in [-0.194,0.194]:
			b.add_child(Parts.part("box",METAL,Vector3(s,0.195,z),Vector3(0.06,0.52,0.065)))
		b.add_child(Parts.part("box",METAL,Vector3(s,0.64,-0.201),Vector3(0.06,0.48,0.06)))
		b.add_child(Parts.part("box",METAL,Vector3(s,0.55,0.187),Vector3(0.042,0.21,0.042)))
		b.add_child(Parts.part("box",METAL,Vector3(s,0.66,0),Vector3(0.063,0.05,0.48)))
		b.add_child(Parts.part("ball",METAL,Vector3(s,0.877,-0.2),Vector3.ONE*0.047))
	b.add_child(Parts.part("box",METAL,Vector3(0,0.565,-0.2),Vector3(1.6,0.044,0.045)))
	for i in 8:
		var x := -0.6825+0.195*i
		var h := 0.374-x*x*0.22
		var rail := Parts.part("box",METAL,Vector3(x,0.565+h,-0.20),Vector3(0.214,0.044,0.047))
		rail.rotation.z = -0.44*x
		b.add_child(rail)
		for s: float in [-1,1]:
			var stem := Parts.part("box",METAL,Vector3(x,0.565+h/2,-0.20),Vector3(0.026,sqrt(h*h+0.038),0.026))
			stem.rotation.z = s*atan2(0.195,h)
			b.add_child(stem)

static func litter_bin(b: Node3D) -> void:
	b.add_child(Parts.part("cyl",METAL,Vector3(0,0.47,-0.19),Vector3(0.036,1.05,0.036)))
	b.add_child(Parts.part("cyl",0x737e85,Vector3(0,0.69,0),Vector3(0.19,0.49,0.19)))
	b.add_child(Parts.part("cyl",METAL,Vector3(0,0.94,0),Vector3(0.176,0.015,0.176)))
	for y in [0.47,0.90]:
		b.add_child(Parts.part("cyl",0xa1a8ac,Vector3(0,y,0),Vector3(0.20,0.04,0.20)))
