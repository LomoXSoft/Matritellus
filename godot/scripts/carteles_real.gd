extends "res://scripts/obra.gd"
## The two fresh bills on the brick wall facing Covadonga. Keep the changing
## lettering out of the baked house batches, even when loading from disk.
const Pan = preload("res://scripts/pancarta.gd")
const UV := [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]
const INK := 0x321f19
var lines: Array[Label3D] = []
var plate: Label3D

func build(world, house: Dictionary) -> void:
	W = world
	name = "CartelesReal"
	var u: Array = house.u
	position = Vector3(house.o[0],house.base,house.o[1])
	rotation.y = atan2(-float(u[1]),float(u[0]))
	W.add_child(self)
	var flower := StandardMaterial3D.new()
	flower.albedo_texture = preload("res://assets/tinf_mural/flor.png")
	flower.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_mats["saffron"] = flower
	_mats["paper"] = Pan.tela()
	Pan.oculta(flower,self)
	_bill(1.47,1.52,-.024)
	_bill(3.92,1.46,.017)
	_telegraph()
	_commit()

func _bill(x: float, y: float, tilt: float) -> void:
	_xf = Transform3D(Basis(Vector3.BACK,tilt),Vector3(x,y,.084))
	# Slightly uneven pasted white margins. Both bills cover the old print.
	box(-.683,-.872,0,1.37,1.74,.005,0xf4ecd9)
	quad(Vector3(-.65,-.78,.01),Vector3(.65,-.78,.01),Vector3(.65,.837,.01),
		Vector3(-.65,.837,.01),"paper",Vector3.BACK)
	quad(Vector3(-.54,-.58,.018),Vector3(.54,-.58,.018),Vector3(.54,.5,.018),
		Vector3(-.54,.5,.018),"saffron",Vector3.BACK,UV)
	Pan.frutas(self,_xf*Transform3D(Basis(),Vector3(0,-.17,.019)),1.18)
	for i in 2:
		var l := _text(Pan.linea(i),Vector3(0,.557 if i==0 else -.677,.026),
			84 if i==0 else 48,Pan.color(i),.00158 if i==0 else .00176)
		l.double_sided = false
		l.font = Pan._negrita()
		if i==0:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.width = 750
		Pan.apunta(l,i,0.0 if i==0 else 1.18)
		lines.append(l)

func _telegraph() -> void:
	# November 2024. The enamel plate sits over the cable, a third of the
	# way along the wall. Its lettering and left arrow never change.
	_xf = Transform3D(Basis(Vector3.BACK,.012),Vector3(2.48,2.902,.014))
	box(-.62,-.178,0,1.24,.356,.048,0x6d3920)
	box(-.61,-.165,.046,1.22,.33,.009,0xefa91d)
	box(-.565,-.153,.054,1.13,.307,.005,0xffc634)
	for side in [-1,1]:
		for corner in [-1,1]:
			box(side*.584-.012,corner*.131-.012,.056,.024,.024,.008,INK)
	box(-.472,-.111,.062,.986,.022,.005,INK)
	tri(Vector3(-.543,-.1,.068),Vector3(-.437,-.06,.068),Vector3(-.437,-.14,.068),INK,Vector3.BACK)
	plate = _text("TELEGRAFOS",Vector3(0,.045,.072),96,INK,.00251)
	plate.double_sided = false
	plate.font = Pan._negrita()
	var width := plate.font.get_string_size(plate.text,HORIZONTAL_ALIGNMENT_LEFT,-1,plate.font_size).x
	plate.scale.x = 1.073/(width*plate.pixel_size)
	home()
