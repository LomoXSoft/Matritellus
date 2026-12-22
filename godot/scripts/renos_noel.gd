extends "res://scripts/camellos_cabalgata.gd"
## Dos vecinos por disfraz, con la misma zancada y los mismos relevos.
const PINE := 0x116c51
const RED := 0xd63037
const ANTLER := 0x703728

func _saddle(node: Node3D,i: int) -> void:
	var coat: int = COATS[i]
	for j in 28:
		var a := TAU*j/28
		var b := TAU*(j+1)/28
		var normal := Vector3(sin((a+b)*0.5),0,cos((a+b)*0.5))
		for row in [[0.48,0.598,CREAM],[0.598,0.95,PINE if i%2 else RED],[0.95,1.495,coat]]:
			quad(_rim(a,row[0]),_rim(b,row[0]),_rim(b,row[1]),_rim(a,row[1]),row[2],normal)
		if j%2==0:
			ball(_rim(a,0.761),0.065,LAMP,1,7,5)
	_xf = Transform3D(Basis.from_scale(Vector3(1,1,1.98)),Vector3.UP*1.466)
	ball(Vector3.ZERO,0.663,coat,0.535,18,8)
	_xf = Transform3D.IDENTITY
	_commit_merged(node)

func _profile(neck: Node3D,face: Node3D,chin: Node3D,i: int) -> void:
	var coat: int = COATS[i]
	for k in 6:
		ball(Vector3(0,k*0.19,k*0.073),0.405-0.017*k,coat,1,10,6)
	drum(Vector3(0,0.47,0.217),0.408,0.392,0.218,PINE if i==0 else RED)
	for j in 9:
		var a := TAU*j/9
		ball(Vector3(sin(a)*0.398,0.484,0.217+cos(a)*0.398),0.087,GOLD,1.17,8,5)
	_commit_merged(neck)
	ball(Vector3.ZERO,0.51,coat,1.04,18,10)
	ball(Vector3(0,-0.139,0.43),0.39,CREAM,0.674)
	ball(Vector3(0,-0.061,0.79),0.153,RED if i==0 else INK,0.87)
	ball(Vector3(0.055,-0.024,0.924),0.034,LAMP)
	for side in [-1,1]:
		var eye := Vector3(side*0.229,0.134,0.419)
		ball(eye,0.132,CREAM,1.27)
		ball(eye+Vector3(0,0,0.076),0.101,INK,1.24)
		ball(eye+Vector3(0.033,0.036,0.159),0.037,CREAM)
		_xf = Transform3D(Basis(Vector3.BACK,-side*1.1),Vector3(side*0.483,0.29,0))
		ball(Vector3.ZERO,0.151,coat,1.68)
		ball(Vector3.BACK*0.056,0.118,0xf39683,1.51)
		_xf = Transform3D.IDENTITY
		var p := Vector3(side*0.254,0.371,-0.091)
		for j in 3:
			var q := p+Vector3(side*0.148,0.19,-0.03)
			bar(p,q,0.081,0.089,ANTLER)
			bar(q,q+Vector3(-side*0.046,0.216,0),0.066,0.073,ANTLER)
			ball(q+Vector3(-side*0.046,0.216,0),0.055,LAMP)
			p = q
	_commit_merged(face)
	ball(Vector3(0,-0.086,0.178),0.287,CREAM,0.485)
	ball(Vector3(0,-0.031,0.191),0.264,INK,0.278)
	_commit_merged(chin)

func _line_text(i: int) -> String:
	return Loc.t("na_noel_deer")[i]
