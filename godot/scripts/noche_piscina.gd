extends RefCounted
## Removable strings tied between the lamps and awning posts. Only the four
## soft pools of light use real lights, independent of the number of bulbs.
const Parts := preload("res://scripts/parts.gd")

static func build() -> Node3D:
	var root := Node3D.new()
	root.name = "NocheDePiscina"
	var colours := []
	for col in [0xffc66b,0xff6655,0x68ecda,0xffeaae]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Parts.col(col)
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 1.65
		colours.append(mat)
	for row in [[-20.67,-24.0,-4.0,3.02],[-14.45,-28.35,28.35,3.85],[14.45,-28.35,28.35,3.85]]:
		var x: float = row[0]
		var count := 1 if x< -20 else 3
		var span: float = (row[2]-row[1])/count
		if count>1:
			for i in count+1:
				root.add_child(Parts.part("cyl",0x344962,Vector3(x,row[3]/2,row[1]+i*span),Vector3(0.046,row[3],0.046)))
		for i in count:
			var start := Vector3(x,row[3],row[1]+i*span)
			var last := start
			for k in range(1,17):
				var t := k/16.0
				var pt := start+Vector3(0,-0.46*sin(PI*t),span*t)
				var wire := Parts.part("box",0x243945,last.lerp(pt,0.5),Vector3(0.016,0.016,last.distance_to(pt)))
				wire.rotation.x = -atan2(pt.y-last.y,pt.z-last.z)
				root.add_child(wire)
				last = pt
				var bulb := Parts.part("ball",0xffddaa,pt-Vector3.UP*0.115,Vector3(0.102,0.129,0.102))
				bulb.material_override = colours[k%4]
				bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				root.add_child(bulb)
	Parts.merge_under(root,[],true)
	for pt in [Vector3(-24,2.7,-12),Vector3(-12.2,4.2,-17),Vector3(14,4.2,9),Vector3(31,4.3,17)]:
		var light := OmniLight3D.new()
		light.position = pt
		light.light_color = Color("ffcb83") if pt.x< -20 or pt.x>25 else Color("8edcff")
		light.light_energy = 2.45
		light.omni_range = 13
		light.shadow_enabled = false
		light.distance_fade_enabled = true
		light.distance_fade_begin = 34
		root.add_child(light)
	return root
