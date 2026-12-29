extends RefCounted
var g_
## The two empty plots of the Calle de la Santa María (solares_maria.gd): python tools/run_tests.py lote=solares-maria
const S := preload("res://scripts/solares_maria.gd")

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
	var list: Array = g.world.solares_maria
	t._check(list.size() == S.PARTES_MG.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_MG.size():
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
	print("MARIA%s" % line)
	t._check(total < 120, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors, nor in the air over them
	var bad := ""
	var spots: Array = [Vector2(710.0, -176.0), Vector2(713.4, -181.0), Vector2(717.4, -186.0), Vector2(721.6, -173.6), Vector2(724.0, -147.0), Vector2(740.8, -188.2), Vector2(745.0, -198.0), Vector2(743.0, -178.0), Vector2(753.0, -185.0), Vector2(756.0, -165.0), Vector2(757.0, -152.0)]
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	bad = ""
	for i in S.PATIO_MG.size() - 1:
		var a: Vector2 = S.PATIO_MG[i]
		var b: Vector2 = S.PATIO_MG[i + 1]
		var u := (b - a).normalized()
		var out := Vector2(-u.y, u.x) * 0.9
		var k := 0.2
		while k < a.distance_to(b) - 0.15:
			var p := a + u * k
			var y := maxf(MapData.height(p + out), MapData.height(p - out)) + 0.8
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x + out.x, y, p.y + out.y), Vector3(p.x - out.x, y, p.y - out.y), 1)).is_empty():
				bad += " %d:%.1f" % [i, k]
			k += 0.25
	t._check(bad == "", "the yard is shut%s" % bad.left(300))
	bad = ""
	var n := 0
	for q in list:
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 0.6:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
	t._check(n == 2 and bad == "", "%d signs in their places%s" % [n, bad.left(400)])
	bad = ""
	for o: Dictionary in g.world.tree_info:
		for q: Vector2 in S.FUERA:
			if not o["down"] and (o["p"] as Vector2).distance_to(q) < 0.5:
				bad += " (%.1f, %.1f)" % [q.x, q.y]
	t._check(bad == "", "the two trees that are not there are gone%s" % bad)
	bad = ""
	var b: Array = list[1].bay(0, "z15")
	var u2 := Vector2(sin(b[1]), cos(b[1]))
	for k: float in [-2.1, 0.0, 2.1]:
		var p: Vector2 = b[0] + u2 * k
		if MapData.road_edge_dist(p) < 0.3:
			bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "the parked car has room%s" % bad)
	bad = ""
	var ways: Array = [[Vector2(706.2, -165.0), Vector2(706.2, -185.0)], [Vector2(708.0, -166.0), Vector2(723.0, -190.0)], [Vector2(712.0, -186.5), Vector2(724.5, -165.0), Vector2(724.0, -144.0)], [Vector2(738.5, -194.0), Vector2(760.0, -152.0)],
		[Vector2(739.5, -166.0), Vector2(755.0, -201.0)], [Vector2(730.0, -197.0), Vector2(733.2, -158.0)], [Vector2(761.9, -204.0), Vector2(767.7, -150.0)], [Vector2(757.0, -196.0), Vector2(761.7, -152.0)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
