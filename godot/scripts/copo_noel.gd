extends "res://scripts/estrella_cabalgata.gd"
## La misma cuadrilla de bastones cambia de uniforme para Nochebuena.
func _dress(n,front: bool) -> void:
	drum(Vector3.UP*1.63,0.493,0.47,0.14,CREAM)
	ball(Vector3.UP*1.777,0.474,TEAL if front else 0x67cfe7,0.64)
	ball(Vector3.UP*2.087,0.129,CREAM)
	_commit_merged(n.neck)
	drum(Vector3.UP*0.876,0.395,0.391,0.133,PINK if front else CREAM)
	cbox(Vector3(0.201,0.72,0.321),Vector3(0.13,0.461,0.08),PINK if front else CREAM)
	_commit_merged(n.inner)

func _standard() -> void:
	drum(Vector3.DOWN*0.51,0.048,0.048,2.77,TEAL)
	for i in 12:
		drum(Vector3.UP*(i*0.201-0.42),0.05,0.05,0.07,CREAM)
	_commit_merged(staff)
	staff.add_child(paper)
	paper.position.y = 2.45
	for i in 6:
		_xf = Transform3D(Basis(Vector3.BACK,i*PI/3),Vector3.ZERO)
		bar(Vector3.ZERO,Vector3.UP*0.925,0.092,0.088,0x71dfff)
		for s in [-1,1]:
			for j in 2:
				var p := Vector3.UP*(0.39+j*0.227)
				bar(p,p+Vector3(s*0.191,0.155,0),0.053,0.057,TIPS)
		ball(Vector3.UP*0.931,0.089,TIPS)
	_xf = Transform3D.IDENTITY
	ball(Vector3.ZERO,0.18,TIPS)
	_commit_merged(paper)
