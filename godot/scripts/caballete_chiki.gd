extends "res://scripts/obra.gd"
## Local -Z is the painted face, the artist stands to the side.
const Art = preload("res://scripts/lienzos.gd")
const OFFSET := Vector3(-1.0,0,0.51)
const HONEY := 0xbf7438
const WALNUT := 0x713a25
var brush: Node3D
var red_dot: MeshInstance3D
var sku := ""

func setup(person,id: String,with_brush := true) -> void:
	name = "CaballeteChiki"
	for s in [-1,1]:
		bar(Vector3(s*0.46,0.01,-0.12),Vector3(s*0.075,1.8,0.15),0.065,0.059,HONEY)
		cbox(Vector3(s*0.45,0.047,-0.113),Vector3(0.077,0.094,0.072),WALNUT)
		ball(Vector3(s*0.38,0.38,-0.09),0.013,0xe9ad58)
		ball(Vector3(s*0.31,0.68,-0.25),0.013,0xe9ad58)
	bar(Vector3(0,0.015,0.68),Vector3(0,1.76,0.16),0.07,0.063,WALNUT)
	bar(Vector3(0,0.35,-0.015),Vector3(0,1.94,0.163),0.069,0.076,HONEY)
	cbox(Vector3(0,0.38,-0.057),Vector3(0.77,0.064,0.045),WALNUT)
	cbox(Vector3(0,0.676,-0.102),Vector3(1.13,0.057,0.27),HONEY)
	cbox(Vector3(0,0.68,-0.231),Vector3(1.13,0.067,0.027),WALNUT)
	_xf = Transform3D(Basis(Vector3.RIGHT,0.115),Vector3(0,0.71,-0.055))
	box(-0.455,0,-0.029,0.91,0.768,0.046,0xfff2d6)
	cbox(Vector3(0,0.778,0),Vector3(0.23,0.056,0.13),WALNUT)
	ball(Vector3(0,0.78,-0.068),0.022,0xe9ad58)
	sku = id
	Art.canvas(self,id)
	_xf = Transform3D.IDENTITY
	for i in 4:
		var at := Vector3(0.02-i*0.094,0.71,-0.157)
		var hue: int = [0xffbe29,0xc83534,0x3461b8,0x21736a][i]
		drum(at,0.038,0.04,0.073,hue)
		drum(at+Vector3.UP*0.021,0.039,0.04,0.033,0xffeed7)
		drum(at+Vector3.UP*0.073,0.041,0.041,0.009,WALNUT)
		drum(at+Vector3.UP*0.082,0.033,0.033,0.002,hue)
	drum(Vector3(-0.49,0.71,-0.137),0.049,0.056,0.146,0x60888c)
	for s in [-1,1]:
		var tip := Vector3(-0.49+s*0.078,1.04+s*0.037,-0.14)
		bar(Vector3(-0.49,0.72,-0.14),tip,0.016,0.016,HONEY)
		bar(tip,tip+Vector3(s*0.009,0.046,0),0.03,0.022,WALNUT)
	_commit()
	red_dot = Parts.part("ball",0xdb2523,Vector3(0.47,0.68,-0.252),Vector3(0.036,0.036,0.016))
	add_child(red_dot)
	if not with_brush: return
	brush = paintbrush()
	person.inner.add_child(brush)
	brush.hide()

static func paintbrush() -> Node3D:
	var tool := Node3D.new()
	tool.add_child(Parts.part("cyl",0x255774,Vector3.UP*0.072,Vector3(0.018,0.43,0.018)))
	tool.add_child(Parts.part("box",0xdfbe79,Vector3.UP*0.273,Vector3(0.05,0.075,0.024)))
	tool.add_child(Parts.part("box",0x9c4934,Vector3.UP*0.332,Vector3(0.053,0.05,0.023)))
	tool.add_child(Parts.part("box",0xf4ad3a,Vector3.UP*0.364,Vector3(0.054,0.02,0.025)))
	Parts.merge_under(tool)
	return tool

func exhibit(id: String,sold: bool) -> void:
	if sku!=id:
		sku = id
		_mats["canvas"].albedo_texture = Art.picture(id)
	red_dot.visible = sold

func stroke(n,time: float,dt: float) -> void:
	n.h = lerp_angle(n.h,-2.36,1.0-exp(-dt*5))
	n.sync()
	if absf(angle_difference(n.h,-2.36))>0.22:
		brush.hide()
		return
	var touch := 1.0-smoothstep(0.36,0.76,cos(time*1.25))
	var tip := Vector3(0.28+0.094*cos(time*2.7),0.99+0.14*sin(time*4.2),-0.058)
	tip.z += (tip.y-0.71)*0.115
	tip = tip.lerp(Vector3(0.23,0.92,-0.26),1.0-touch)
	var local: Vector3 = n.inner.to_local(to_global(tip))
	var grip := Vector3(0.51,0.84+0.095*sin(time*4.2),0.19)
	var delta := local-grip
	n._hr.position = grip
	brush.position = grip
	brush.basis = Basis(Quaternion(Vector3.UP,delta.normalized())).scaled_local(Vector3(1,delta.length()/0.375,1))
	brush.show()

