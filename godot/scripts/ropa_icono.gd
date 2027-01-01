extends RefCounted
## Detail photographs for the current page of the fitting room.
const Chara = preload("res://scripts/chara.gd")

static func viewport(look: Dictionary, option: int) -> SubViewport:
	var feet := option == 17
	var face := option in [0, 12, 13, 30, 32, 33]
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(240, 150)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("cedbd6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32.0, 160.0, 0.0)
	sun.light_energy = 0.85
	vp.add_child(sun)
	var who := Chara.new()
	vp.add_child(who)
	var lk := look.duplicate()
	if option != 0:
		lk["hat"] = ""
	if option != 33:
		lk["careta"] = ""
	who.setup(lk)
	who.collision_layer = 0
	who.collision_mask = 0
	who.rotation.y = 0.9 if feet else (0.3 if face else 0.35)
	var tall: float = float(look.get("scale", 1.0))
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.position = Vector3(0.0, 0.42 * tall, 1.5 * tall) if feet else Vector3(0.0, 0.72 * tall, 2.55 * tall)
	var aim := Vector3(0.0, 0.12 * tall, 0.0) if feet else Vector3(0.0, 0.66 * tall, 0.0)
	if face:                                     # (the saved games' photos frame the head at 1.3; closer, for the glasses)
		cam.fov = 22.0
		cam.position = Vector3(0.0, 1.4 * tall, 2.5 * tall)
		aim = Vector3(0.0, 1.36 * tall, 0.0)
	if option == 0:
		cam.fov = 27.0
		aim.y = 1.72 * tall
		cam.position.y = aim.y
	elif option == 34:
		aim.y = 0.4 * tall
		cam.position.y = 0.52 * tall
		cam.fov = 18.0
	elif option == 14 and int(look.get("pendant",0))==20:
		aim = Vector3(-0.54,0.44,0)*tall
		cam.position = aim + Vector3(-1.25,0.35,2.1)*tall
		cam.fov = 20.0
	elif option == 14 and int(look.get("pendant",0))==19:
		aim.y = 0.675*tall
		cam.position.y = aim.y
		cam.fov = 24.0
	elif option == 14 and int(look.get("pendant",0)) in [13,14,18]:
		aim.y = 0.64*tall
		cam.position.y = aim.y
		cam.fov = 23.0
	elif option in [14, 20, 28]:
		aim.y = 0.88 * tall
		cam.position.y = aim.y
		cam.fov = 22.0
	elif not face and not feet:
		cam.fov = 24.0
	vp.add_child(cam)
	cam.look_at_from_position(cam.position, aim)
	cam.current = true
	return vp
