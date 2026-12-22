extends "res://scripts/plataforma_noel.gd"
## Un abeto que gira entre los paquetes del taller de los duendes.
const COLORS := [RED,0x259c84,0x3064ac,0x982954,GOLD]
var fir := Node3D.new()

func parcel(parent: Node3D,i: int) -> Node3D:
	var gift := Node3D.new()
	parent.add_child(gift)
	_present(Vector3.ZERO,0.321,i)
	_commit_merged(gift)
	return gift

func _present(p: Vector3,k: float,i: int) -> void:
	var ribbon := SNOW if i%2 else GOLD
	_xf = Transform3D(Basis(Vector3.UP,0.13*sin(i)).scaled(Vector3.ONE*k),p)
	cbox(Vector3.ZERO,Vector3.ONE,COLORS[i%5])
	cbox(Vector3.UP*0.411,Vector3(1.05,0.198,1.05),COLORS[i%5])
	cbox(Vector3.ZERO,Vector3(0.15,1.04,1.06),ribbon)
	cbox(Vector3.ZERO,Vector3(1.06,1.04,0.15),ribbon)
	for s in [-1,1]:
		bar(Vector3.UP*0.53,Vector3(s*0.29,0.724,0),0.126,0.091,ribbon)
		bar(Vector3.UP*0.53,Vector3(s*0.29,0.577,0),0.126,0.091,ribbon)
		ball(Vector3(s*0.29,0.645,0),0.09,ribbon,1.27,7,5)
	_xf = Transform3D.IDENTITY

func build() -> void:
	chassis(0x107158,RED,"duende",1)
	deck(RED)
	for side in [-1,1]:
		for i in 3:
			var p := Vector3((i-1)*0.783,1.465,0.2+side*1.69)
			_present(p,0.72,i+2*side+5)
			if i==1: _present(p+Vector3.UP*0.606,0.49,i+3)
		for j in 4: _present(Vector3(side*0.953,1.33,-0.742+j*0.58),0.455,j+1)
	drum(Vector3(0,1.1,0.2),0.615,0.494,0.22,GOLD)
	_commit_merged(trailer)
	trailer.add_child(fir)
	fir.position = Vector3(0,1.3,0.2)
	for j in 3:
		var r := 1.11-j*0.224
		var base := Vector3.UP*(j*0.521)
		drum(base,r,0.077,1.056,GREEN if j%2==0 else 0x239265,16)
		for i in 18:
			var a := TAU*i/18
			ball(base+Vector3(sin(a)*r,0.04,cos(a)*r),0.102,[RED,LAMPS,GOLD][i%3],1,8,5)
	for k in 5:
		var ray := Vector3.UP.rotated(Vector3.BACK,k*TAU/5)
		bar(Vector3.UP*2.16,Vector3.UP*2.16+ray*0.362,0.122,0.115,LAMPS)
	_commit_merged(fir)
	song.install(trailer,preload("res://assets/navidad/desfile_regalos.ogg"),1.52)

func roll(route,s: float,night: float) -> void:
	place(route,s,night)
	fir.rotation.y = s*0.43
