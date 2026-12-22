extends "res://scripts/carroza_desfile.gd"
const COLORS := [0xe53543,0x138a65,0xffbb27,0x2669d2]
const CREAM := 0xffefcf
const INK := 0x232138
const GOLD := 0xffae26
var die := Node3D.new()
var song := preload("res://scripts/altavoz_cabalgata.gd").new()

func build() -> void:
	chassis(0x27834c,0x893741,"lana",4)
	# Faldones de casillas, bombillas de feria, un tablero y cuatro fichas de cartón.
	box(-1.25,0.65,-2,2.5,0.35,4.4,INK)
	box(-1.29,0.96,-2.04,2.58,0.09,4.48,GOLD)
	box(-1.27,1.05,-2.02,2.54,0.056,4.44,CREAM)
	for side in [-1,1]:
		for i in 20:
			var z := -1.89+0.22*i
			var x: float = 1.243*side
			var col: int = COLORS[(i/5+(2 if side<0 else 0))%4]
			var hem := 0.53 if absf(z)<0.51 else 0.32
			cbox(Vector3(x,0.95-hem*0.5,z),Vector3(0.07,hem,0.202),CREAM if i%5==2 else col)
			if i%5==2: ball(Vector3(x*1.027,0.78,z),0.069,INK)
			ball(Vector3(x*1.05,1,z),0.046,LAMPS)
		for i in 12:
			var x := (i-5.5)*0.208
			cbox(Vector3(x,0.72,0.2+2.2*side),Vector3(0.195,0.45,0.06),COLORS[(i/3)%4])
			ball(Vector3(x,1,0.2+2.257*side),0.045,LAMPS)
	for j in 4:
		var col: int = COLORS[j]
		var at := Vector3(0.71 if j%2==0 else -0.71,1.115,1.67 if j<2 else -1.27)
		cbox(at,Vector3(0.92,0.04,0.97),col)
		drum(at+Vector3.UP*0.02,0.415,0.415,0.055,CREAM)
		drum(at+Vector3.UP*0.075,0.35,0.36,0.12,col)
		drum(at+Vector3.UP*0.195,0.34,0.135,0.53,col)
		drum(at+Vector3.UP*0.67,0.22,0.22,0.08,col)
		ball(at+Vector3.UP*0.964,0.31,col)
	# Los dos altavoces dan a las aceras.
	for side in [-1,1]:
		cbox(Vector3(side*1.02,1.48,0.2),Vector3(0.36,0.76,0.49),INK)
		for j in 2:
			var pos := Vector3(side*1.21,1.36+j*0.325,0.2)
			ball(pos,0.172-j*0.067,0x4e5057)
			ball(pos+Vector3(side*0.109,0,0),0.089-j*0.042,IRON)
	drum(Vector3(0,1.09,0.2),0.7,0.65,0.19,GOLD)
	drum(Vector3(0,1.28,0.2),0.58,0.48,0.25,0xa63251)
	_commit_merged(trailer)
	trailer.add_child(die)
	die.position = Vector3(0,2.14,0.2)
	dice(die,1.32)
	song.install(trailer,preload("res://assets/navidad/desfile_parchis.ogg"),1.6)

func dice(holder: Node3D,edge: float) -> void:
	cbox(Vector3.ZERO,Vector3.ONE*edge,CREAM)
	for face in 6:
		var side := 1 if face<3 else -1
		var axis: Vector3 = [Vector3.BACK,Vector3.RIGHT,Vector3.UP][face%3]
		var up := Vector3.UP if face%3!=2 else Vector3.RIGHT
		var count: int = [5,3,6,2,4,1][face]
		for k in 9:
			if not k in [[],[4],[0,8],[0,4,8],[0,2,6,8],[0,2,4,6,8],[0,2,3,5,6,8]][count]: continue
			var p: Vector3 = axis*side*0.462+(up*(k%3-1)+up.cross(axis)*(floori(k/3.0)-1))*0.288
			ball(p*edge,edge*0.102,INK)
	_commit_merged(holder)

func roll(route,s: float,night: float) -> void:
	place(route,s,night)
	die.rotation = Vector3(-0.31+sin(s*1.24)*0.035,0.41,0.36+0.046*cos(s*0.76))
