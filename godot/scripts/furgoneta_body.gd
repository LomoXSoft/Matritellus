extends Node3D
## +Z faces the bonnet, -X faces the pavement.
const Parts = preload("res://scripts/parts.gd")
const TRIM := 0x303443
const METAL := 0xa2abb5
var hatch: Node3D
var flash := Node3D.new()
var panels := Node3D.new()
var shell := Node3D.new()
var enamel := StandardMaterial3D.new()

func _box(col: int, pos: Vector3, size: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var part := Parts.part("box",col,pos,size)
	(parent if parent != null else shell).add_child(part)
	return part

static func decal(parent: Node3D, art: Texture2D, pos: Vector3, size: Vector2, yaw: float, pieces := 1, index := 0, cutout := true) -> void:
	var quad := QuadMesh.new()
	quad.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = art
	mat.texture_repeat = false
	mat.uv1_scale.x = 1.0 / pieces
	mat.uv1_offset.x = float(index) / pieces
	if cutout:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.45
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

# The hub holes rotate with the wheel rather than the van body.
static func rim(wheel: VehicleWheel3D, side: float) -> void:
	var rim_parts := Node3D.new()
	wheel.add_child(rim_parts)
	for i in 8:
		var theta := TAU*i/8
		var hole := Parts.part("cyl",TRIM,Vector3(side*0.171,cos(theta)*0.145,sin(theta)*0.145),Vector3(0.026,0.01,0.026))
		hole.rotation.z = PI/2
		rim_parts.add_child(hole)
	var cap := Parts.part("cyl",0x646e79,Vector3(side*0.18,0,0),Vector3(0.085,0.037,0.085))
	cap.rotation.z = PI/2
	rim_parts.add_child(cap)
	Parts.merge_under(rim_parts)


func _begin(c) -> void:
	name = c.kind.capitalize()
	c.inner.add_child(self)
	add_child(shell)
	add_child(flash)
	add_child(panels)

func _finish(c) -> void:
	Parts.merge_under(shell)
	Parts.merge_under(self,[shell,hatch,panels,flash])
	Parts.merge_under(hatch)
	Parts.merge_under(panels)
	enamel.albedo_color = Parts.col(c.paint)
	for mi in panels.get_children():
		if mi is MeshInstance3D: mi.material_override = enamel
	flash.hide()

func open_cargo(amount: float) -> void:
	hatch.rotation.y = -1.56*amount
