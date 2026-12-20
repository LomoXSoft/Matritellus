extends "res://scripts/car.gd"
## An unattended Panda at the plaza kerb, just before the blue kiosk.
const AT := Vector2(-159.4, -1.42)
const ALONG := Vector2(-100.9, 5.3)
const TOTI_RED := 0xd42124
const SIGN := preload("res://assets/toti/rotulo.png")
var taken := false

func build() -> void:
	# Keep the regular Panda palette and gauges intact for the rest of the town.
	set_meta("keep", true) # Traffic must not clear a deliberately parked car.
	setup("panda", 0xf4f4f0, AT, atan2(ALONG.x, ALONG.y))
	spec = spec.duplicate()
	spec["name"] = "Toti Móvil"
	repaint(TOTI_RED)
	park()
	var vinyl := StandardMaterial3D.new()
	vinyl.albedo_texture = SIGN
	vinyl.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	vinyl.roughness = 0.72
	var panel := QuadMesh.new()
	panel.size = Vector2(0.89, 0.89 / SIGN.get_size().aspect())
	for side in [-1,1]:
		var logo := MeshInstance3D.new()
		logo.name = "TotiLeft" if side < 0 else "TotiRight"
		logo.mesh = panel
		logo.material_override = vinyl
		logo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The Panda's door slopes in towards the window. Keep the lettering
		# upright on both sides, attached to the sprung body even on mobile.
		if model != null:
			logo.position = Vector3(0.747*side, 0.686, 0.142)
			logo.basis = Basis(Vector3.BACK,side*0.058) * Basis(Vector3.UP,side*PI/2)
			model.add_child(logo)
		else:
			logo.position = Vector3(0.88*side, 1.035, 0.142)
			logo.rotation.y = side*PI/2
			inner.add_child(logo)

func return_to_plaza() -> void:
	taken = false
	park()
	repair()
	fuel = 1.0
	if paint != TOTI_RED:
		repaint(TOTI_RED)
	place(AT, atan2(ALONG.x, ALONG.y))
