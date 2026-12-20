extends "res://scripts/paseito.gd"
## Maximiliano's personal machine. The bottle, its cradle and regulator stay
## on the chair. Face tubing follows the head, not the spinning wheels.
const HOSE := 0x98d9cf
const CREAM := 0xfff6d5
const RACING := 0xff642a
const NUM := 79

func _init() -> void:
	super(0x075853,false)
	title = "Supersónico"

func build(crate: bool) -> void:
	super(crate)
	var kit := Node3D.new()
	_group(kit,Vector3.ZERO,frame)
	# Upright bottle on the left of the backrest. Two steel straps and foot.
	var x := -0.721
	var z := 0.486
	rod(DARK,x,0.462,x,0.57,0.154,z)
	rod(CREAM,x,0.561,x,1.376,0.137,z)
	ball(CREAM,x,1.373,z,0.137,0.136,0.137)
	rod(0x19867b,x,1.277,x,1.383,0.14,z)
	for h in [0.658,1.13]:
		rod(IRON,x,h,x,h+0.058,0.148,z)
		axle(DARK,x,h+0.029,0.031,0.3,0.315)
	rod(GOLD,x,1.482,x,1.61,0.059,z)
	rod(0x116c61,x,1.603,x,1.654,0.085,z)
	axle(TRIM,x,1.53,0.084,0.105,z+0.084)
	axle(CREAM,x,1.53,0.067,0.012,z+0.142)
	rod(RED,x,1.53,x-0.037,1.568,0.007,z+0.15)
	var hose := [Vector3(x,1.545,z),Vector3(-0.56,1.54,0.58),Vector3(-0.41,1.35,0.592),
		Vector3(-0.22,1.31,0.568),Vector3(-0.197,1.48,0.47),Vector3(-0.286,1.673,0.424)]
	for i in hose.size()-1:
		bar(HOSE,hose[i],hose[i+1],0.017)
	# Racing stripe, chequered nose and twin number plates.
	for s in [-1,1]:
		box(RACING,0,0.19,s*0.4,0.614,0.039,0.012)
		box(RACING,-0.23,1.034,s*0.544,0.43,0.035,0.014)
	for i in 8:
		for j in 2:
			box(CREAM if (i+j)%2==0 else DARK,0.775,0.659+j*0.055,(i-3.5)*0.055,0.454,0.055,0.055)
	box(RACING,-0.803,1.248,0,0.044,0.229,0.43)
	box(RACING,1.044,0.866,0,0.023,0.244,0.444)
	P.merge_under(kit)
	for s in [-1,1]:
		var tag := Label3D.new()
		tag.text = str(NUM)
		tag.font_size = 70
		tag.pixel_size = 0.0034
		tag.outline_size = 6
		tag.position = Vector3(1.064,0.866,0) if s==1 else Vector3(-0.833,1.248,0)
		tag.rotation.y = s*PI/2
		tag.visibility_range_end = 36
		frame.add_child(tag)
	P.thin(kit)
