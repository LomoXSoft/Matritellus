extends RefCounted
var g_
## The old Madrid road north of the Clavel (clavel_norte.gd): python tools/run_tests.py lote=clavel-norte
const S := preload("res://scripts/clavel_norte.gd")

## what stands in the way from a to b, a metre up, a wall or a lamp behind a car too. A car on the road is followed for
## up to 20 s: driving on it is only traffic; one that does not move is told with its speed and what it touches
func _corta(t, space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2) -> String:
	var y: float = maxf(MapData.height(a), MapData.height(b)) + 1.0
	var skip: Array[RID] = []
	for i in 12:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y))
		ray.exclude = skip
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			return ""
		var c = hit["collider"]
		var what := "%s %s at (%.1f, %.1f)" % [c.get_class(), c.name, hit["position"].x, hit["position"].z]
		if not (c is VehicleBody3D or c is CharacterBody3D):
			return what
		skip.append(hit["rid"])
		if c is VehicleBody3D and g_.cars.has(c) and not c.running:      # (one the game leaves parked by the kerb, game.gd _park_near)
			print("  (parked by the kerb: %s)" % what)
			continue
		var from: Vector3 = c.global_position
		var gone := false
		for k in 40:
			await t._frames(30)
			if not is_instance_valid(c) or c.global_position.distance_to(from) > 2.0:
				gone = true
				print("  (passing by: %s, gone in %d frames)" % [what, (k + 1) * 30])
				break
		if not gone:
			var near := ""
			var ball := SphereShape3D.new()
			ball.radius = 3.2
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = ball
			q.transform = Transform3D(Basis(), c.global_position + Vector3.UP * 3.6)
			q.exclude = [hit["rid"]]
			for o in space.intersect_shape(q, 8):
				near += " %s:%s" % [o["collider"].get_class(), o["collider"].name]
			return "%s standing still, speed %.2f, by it:%s" % [what, c.linear_velocity.length() if c is VehicleBody3D else 0.0, near]
	return "more than a dozen cars"

func run(t, g) -> void:
	g_ = g
	var list: Array = g.world.clavel_norte
	t._check(list.size() == S.PARTES_CN.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_CN.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var total := 0
	var line := ""
	for q in list:
		var draws := 0
		var tris := 0
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
			tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
		total += draws
		line += " %s %d/%d" % [q.parte, draws, tris]
	print("NORTE%s" % line)
	t._check(total < 120, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors, nor in the air over them
	var bad := ""
	var spots: Array = [S.cv(-50.0, -7.8), S.cv(-30.0, -7.8), S.cv(-11.0, -7.8), S.cv(-52.0, 8.2), S.cv(-20.0, 8.2), S.cv(8.0, 8.2), S.cv(-40.0, 11.0), S.cv(-10.0, 11.0), S.cv(-42.0, 22.0), S.cv(-26.0, 27.0)]
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	bad = ""
	var n := 0
	for q in list:
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 5.0)
			if twins != 1 or MapData.road_edge_dist(p) < 0.6:
				bad += " tree (%.1f, %.1f) %d, %.2f" % [p.x, p.y, twins, MapData.road_edge_dist(p)]
	t._check(n == S.ARBOLES_CN.size() + S.ARBOLITOS_CN.size() and bad == "", "%d trees in their places%s" % [n, bad.left(400)])
	# the lamps of alumbrado.gd find room between them
	n = 0
	for l: Dictionary in g.world.lamp_bodies:
		var p := Vector2(l["body"].global_position.x, l["body"].global_position.z)
		for side: float in [-1.0, 1.0]:
			for k in 70:
				if p.distance_to(S.cv(-62.0 + k, side * 6.32)) < 0.5:
					n += 1
					break
	print("NORTE lamps %d" % n)
	t._check(n >= 3, "%d lamps stand along it" % n)
	bad = ""
	var ways: Array = [[S.cv(-56.0, -7.5), S.cv(-10.0, -7.5)], [S.cv(-56.0, 8.2), S.cv(9.5, 8.2)], [S.cv(-62.0, -2.7), S.cv(10.0, -2.7)], [S.cv(-62.0, 2.7), S.cv(10.0, 2.7)], [S.cv(-54.0, 11.2), S.cv(4.0, 11.2)], [S.cv(-61.9, 12.0), S.cv(-60.9, 34.0)], [S.cv(-44.0, 9.6), S.cv(-33.0, 40.0)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
