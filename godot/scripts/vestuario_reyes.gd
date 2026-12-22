extends "res://scripts/adorno_reyes.gd"
## La misma indumentaria en los tronos y en el Ayuntamiento.
const LAMPS := 0xfff1a8
const NAVY := 0x152752
const GOLD := 0xffc34b
const FUR := 0xfff0cf
const ROBES := [0xb52236,0x08765c,0x622678]
const GEMS := [0x2fbda6,0xc83534,0x27a4e2]

func costume(i: int) -> Dictionary:
	var robe: int = ROBES[i]
	return {"skin":[0xf5c69b,0xeaa071,0x78432e][i],"hair":[0xfff5e1,0xa53f1a,0x2b1c22][i],
		"hair_style":[2,0,3][i],"face":[6,6,2][i],"brows":1,"top":1,"shirt":robe,"pants":robe,
		"shoes":[0x372328,0x612c19,0x243364][i]}

func dress(n,i: int) -> void:
	var robe: int = ROBES[i]
	_crown(n.neck,i)
	# Capa, esclavina de armiño y broche. Los zapatos asoman bajo el borde.
	drum(Vector3(0,0.294,-0.038),0.439,0.366,0.625,robe,24)
	drum(Vector3(0,0.297,-0.038),0.449,0.444,0.075,FUR,24)
	for j in 17:
		var a := (j-8)*0.255
		var p := Vector3(sin(a)*0.358,0.883-0.081*cos(a),cos(a)*0.371-0.115)
		ball(p,0.111,FUR,0.834,9,6)
		if j%3==0: ball(p+Vector3(sin(a),0,cos(a))*0.102,0.029,NAVY)
	ball(Vector3(0,0.736,0.372),0.103,GOLD)
	ball(Vector3(0,0.747,0.432),0.073,GEMS[i])
	_commit_merged(n.inner)

func _crown(parent: Node3D,i: int) -> void:
	var jewel: int = GEMS[i]
	if i==2:
		ball(Vector3.UP*1.803,0.509,FUR,0.584,20)
		for side in [-1,1]:
			_xf = Transform3D(Basis(Vector3.BACK,side*0.215),Vector3.UP*1.799)
			ball(Vector3(side*0.072,0,0),0.452,ROBES[i],0.356,20)
		_xf = Transform3D.IDENTITY
		for j in 6:
			ball(Vector3(0.032*j,1.98+j*0.058,0.296-0.015*j*j),0.104-j*0.006,FUR,1.4)
	else:
		drum(Vector3.UP*1.665,0.463,0.432,0.193,GOLD,24)
		drum(Vector3.UP*1.708,0.47,0.457,0.106,ROBES[i],24)
		ball(Vector3.UP*1.823,0.393,ROBES[i],0.486)
		for j in 10:
			var a := TAU*j/10
			var h := 2.086 if j%2==0 else 2.008
			var p := Vector3(0.455*sin(a),h,0.455*cos(a))
			var left := Vector3(0.443*sin(a-PI/10),1.835,0.443*cos(a-PI/10))
			var right := Vector3(-left.x,left.y,left.z).rotated(Vector3.UP,2*a)
			tri(left,right,p,GOLD,Vector3(sin(a),0,cos(a)))
			ball(p,0.048,LAMPS)
			ball(Vector3(sin(a)*0.47,1.763,cos(a)*0.47),0.05,jewel)
	ball(Vector3(0,1.809,0.479),0.119,GOLD)
	ball(Vector3(0,1.817,0.539),0.092,jewel,1.03)
	_commit_merged(parent)

# El trineo y el balcón de Nochebuena comparten a Papá Noel y dos duendes.
func noel_costume(i: int) -> Dictionary:
	var look := costume(i)
	look.hat = "invierno" if i==0 else "duende"
	look.shirt = [0xce2335,0x126948,0x258454][i]
	look.pants = 0xb72635 if i!=1 else 0x174c3e
	look.hair_style = [2,3,1][i]
	look.face = 6 if i==0 else 0
	look.glasses = 1 if i==0 else 0
	return look

func dress_noel(n,i: int) -> void:
	var coat: int = [0xce2335,0x126948,0x258454][i]
	var trim := FUR if i==0 else 0xe43442
	if i==0:
		for j in 22:
			var a := j*TAU/22
			ball(Vector3(sin(a)*0.471,1.752,cos(a)*0.471),0.097,FUR,1.064,8,6)
		for j in 9:
			var u := (j-4)*0.25
			ball(Vector3(u*0.326,1.022+0.192*u*u,0.381-0.114*u*u),0.127,FUR,1.23,9,6)
		_commit_merged(n.neck)
	drum(Vector3.UP*0.322,0.425,0.353,0.59,coat,20)
	drum(Vector3.UP*0.32,0.432,0.422,0.073,trim,20)
	drum(Vector3.UP*0.51,0.416,0.406,0.129,0x30222b,20)
	cbox(Vector3(0,0.572,0.419),Vector3(0.221,0.166,0.058),GOLD)
	cbox(Vector3(0,0.572,0.449),Vector3(0.117,0.079,0.018),0x30222b)
	for j in 13:
		var a := (j-6)*0.295
		ball(Vector3(0.341*sin(a),0.876-0.053*cos(a),0.344*cos(a)),0.092,trim,1,7,5)
	_commit_merged(n.inner)
