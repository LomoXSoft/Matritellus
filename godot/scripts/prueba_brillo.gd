extends RefCounted
## The Edison's shine (0.7.1, modelos.gd "shine"): its own metal, roughness and relief pictures reach the shader, also after
## a coat of paint, and the other painted cars stay as they were: run_tests.py lote=brillo   (--window shots: pictures)
const CarS = preload("res://scripts/car.gd")
const Modelos = preload("res://scripts/modelos.gd")
func paints(c) -> Array:
	var out: Array = []
	for mi in c.model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or String(mi.name).begins_with("luz"):
			continue
		for s in mi.mesh.get_surface_count():
			var m = mi.get_active_material(s)
			if m is ShaderMaterial and m.get_shader_parameter("tex") != null:
				out.append(m)
	return out
func shines(list: Array) -> bool:
	for m in list:
		if not m.shader.code.contains("#define SHINE") or m.get_shader_parameter("rough_map") == null or m.get_shader_parameter("metal_map") == null or m.get_shader_parameter("relief") == null:
			return false
	return not list.is_empty()
func run(t, g) -> void:
	var tag := "movil" if RenderingServer.get_current_rendering_method() == "gl_compatibility" else "pc"
	g.menu.close()
	g.phase = "free"
	g.hud.visible = false
	g.set_rain(false, 1e9)
	g.player.visible = false
	var at := Vector2(-686.0, 915.0)                # the road to the hermitage, open to the sun
	g.player.p = at + Vector2(9, 3)
	g.set_time(12.0)
	await t._frames(30)
	var cars: Array = []
	for d in [["edison", 0x1f1f24, -4.2], ["edison", 0xb01e24, -1.4], ["edison", 0xf0f0ee, 1.4], ["edison", 0x2a4f8f, 4.2], ["grua", 0xe4b430, 30.0]]:
		var c = CarS.new()
		g.add_child(c)
		c.setup(d[0], d[1], at + Vector2(d[2], 0.0), 0.35)
		c.park()
		cars.append(c)
	await t._frames(90)
	for i in range(4):
		t._check(shines(paints(cars[i])), "Edison %d: its own pictures are in the paint (%d surfaces)" % [i, paints(cars[i]).size()])
	var other := paints(cars[4])
	t._check(not other.is_empty() and not other[0].shader.code.contains("#define SHINE"), "the tow truck keeps the plain paint")
	var y: float = MapData.height(at)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 50.0
	cam.current = true
	if t.shots:
		for hora in [12.0, 22.0]:
			g.set_time(hora)
			for v in [["frente", Vector3(0.8, 2.2, 9.0)], ["detras", Vector3(1.0, 2.6, -9.0)]]:
				cam.position = Vector3(at.x, y, at.y) + v[1]
				cam.look_at(Vector3(at.x, y + 0.7, at.y))
				await t._shot("ed_%s_%s_%d" % [tag, v[0], int(hora)])
		g.set_time(12.0)
	# the workshop's metal paint, and back
	for metal in [true, false]:
		Modelos.repaint("edison", cars[0].model, 0x3a7a3a, metal)
		var p := paints(cars[0])
		t._check(shines(p) and p.any(func(m): return is_equal_approx(m.get_shader_parameter("metal_finish"), 1.0 if metal else 0.0)), "painted again (%s): it still shines" % ("metal" if metal else "plain"))
		if t.shots:
			cam.position = Vector3(at.x, y, at.y) + Vector3(-2.2, 1.6, 4.2)
			cam.look_at(Vector3(at.x - 4.2, y + 0.7, at.y))
			await t._shot("ed_%s_taller_%s" % [tag, "metal" if metal else "liso"])
	cam.queue_free()
	for c in cars:
		c.queue_free()
	g.player.visible = true
	g.hud.visible = true
