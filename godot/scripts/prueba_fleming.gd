extends RefCounted
## The lanes behind the Calle del Doctor Fleming (fleming.gd, the houses flm_*): python tools/run_tests.py lote=fleming
const C := preload("res://scripts/fleming.gd")

func run(t, g) -> void:
	var q = g.world.fleming
	t._check(q != null, "the yards behind the Calle del Doctor Fleming stand")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	print("FLEMING %d yards, %d railings, %d meshes, %d pieces %s" % [q.yards.size(), q.rails, q.find_children("*", "MeshInstance3D", true, false).size(), q.pieces, q.yards.map(func(y): return "%s step %.2f" % [y[0], y[4]])])
	t._check(MapData.houses.filter(func(h): return String(h.id).begins_with("flm_")).size() == 19, "its nineteen fronts")
	t._check(q.yards.size() == C.PATIOS.size() and q.rails == C.BARANDAS.size(), "every yard and every railing")
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var cast := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.4
	cast.shape = cap
	cast.collision_mask = 1 | 8
	for y: Array in q.yards:
		var bad := ""
		var a: Vector2 = y[1]
		var b: Vector2 = y[2]
		for i in 9:
			var p := a.lerp(b, i / 8.0)
			cast.transform = Transform3D(Basis(), Vector3(p.x, float(y[3]) + 0.8, p.y))
			for hit: Dictionary in space.intersect_shape(cast, 2):
				bad += " %d:%s" % [i, hit["collider"].name]
		t._check(bad == "", "the gate of %s lets you through%s" % [y[0], bad.left(200)])
		t._check(float(y[4]) > 0.0 and float(y[4]) < 0.6, "%s: its floor %.2f over the pavement" % [y[0], y[4]])
		t._check(MapData.road_edge_dist(a - (a - b).normalized() * 0.7) > 0.6, "%s: pavement left before it (%.2f)" % [y[0], MapData.road_edge_dist(a - (a - b).normalized() * 0.7)])
