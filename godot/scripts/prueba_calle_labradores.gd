extends RefCounted
var g_
## The Calle de los Labradores (calle_labradores.gd): python tools/run_tests.py lote=calle-labradores
const S := preload("res://scripts/calle_labradores.gd")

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
	var list: Array = g.world.calle_labradores
	t._check(list.size() == S.PARTES_LB.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_LB.size():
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
	print("LABRADORES%s" % line)
	t._check(total < 140, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors, nor in the air over them
	var bad := ""
	var spots: Array = [S.lb(40.0, 4.6), S.lb(57.0, 4.6), S.lb(44.2, 12.0), S.lb(39.2, 30.0), S.lb(52.0, 26.0), S.lb(17.0, 35.0), S.lb(28.0, 35.0), S.lb(22.5, 41.0), S.lb(7.0, 10.0), S.lb(7.4, 30.0), S.lb(108.0, 20.0), S.lb(108.0, 40.0), S.lb(105.0, 4.7), S.cam(60.0, -5.2), S.cam(90.0, -5.2)]
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	# its lamps stand, and no two of the town's side by side here
	bad = ""
	var n := 0
	var lamps: Array[Vector2] = []
	for l: Dictionary in g.world.lamp_bodies:
		var p := Vector2(l["body"].global_position.x, l["body"].global_position.z)
		if p.distance_to(S.lb(56.0, 0.0)) < 80.0:
			lamps.append(p)
	for q: Array in S.FAROLAS_LB:
		n += int(lamps.any(func(p): return p.distance_to(S.lb(q[0], q[1])) < 0.5))
	for q: Array in S.FAROLAS_CAM:
		n += int(lamps.any(func(p): return p.distance_to(S.cam(q[0], q[1])) < 0.5))
	for i in lamps.size():
		for j in i:
			if lamps[i].distance_to(lamps[j]) < 6.0:
				bad += " two at (%.1f, %.1f)" % [lamps[i].x, lamps[i].y]
	# nor any inside the house or the shed the map does not know of
	for r: Array in [[S.CASA_LB[0], S.CASA_LB[1], S.CASA_LB[2], 21.95], [9.05, 13.15, S.COBERTIZO_LB[0], S.COBERTIZO_LB[1]]]:
		var ring := PackedVector2Array([S.lb(r[0], r[2]), S.lb(r[1], r[2]), S.lb(r[1], r[3]), S.lb(r[0], r[3])])
		for p in lamps:
			if Geometry2D.is_point_in_polygon(p, ring):
				bad += " inside a house (%.1f, %.1f)" % [p.x, p.y]
	print("LABRADORES lamps %d of its own" % n)
	t._check(n >= 3 and bad == "", "%d of its lamps stand%s" % [n, bad])
	# what shuts, shuts: the house, the shed, the walls of the plot and of the yards
	bad = ""
	var shut: Array = [[S.lb(81.0, 1.0), S.lb(81.0, 8.0)], [S.lb(6.0, 23.0), S.lb(12.0, 23.0)], [S.lb(7.0, 36.0), S.lb(11.0, 36.0)], [S.lb(38.0, 34.0), S.lb(33.0, 34.0)], [S.lb(6.6, -28.0), S.lb(10.5, -28.0)], [S.lb(111.5, -22.0), S.lb(107.0, -22.0)]]
	for wy: Array in shut:
		if await _corta(t, space, wy[0], wy[1]) == "":
			bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [wy[0].x, wy[0].y, wy[1].x, wy[1].y]
	t._check(bad == "", "%d walls are solid%s" % [shut.size(), bad])
	bad = ""
	var ways: Array = [[S.lb(1.0, -2.0), S.lb(112.0, -2.0)], [S.lb(1.0, 2.2), S.lb(112.0, 2.2)], [S.lb(44.6, 0.0), S.lb(44.2, 12.0), S.lb(41.0, 20.0), S.lb(39.4, 30.0), S.lb(39.4, 47.0)], [S.lb(22.9, 47.0), S.lb(22.9, 36.0), S.lb(26.5, 34.5)],
		[S.lb(8.4, 5.0), S.lb(8.5, 33.0), S.lb(8.5, 42.0)], [S.lb(108.4, 6.0), S.lb(108.4, 43.0)], [S.lb(5.5, -25.3), S.lb(11.0, -25.3)], [S.lb(112.0, -25.3), S.lb(106.5, -25.3)], [S.cam(58.0, -5.7), S.cam(95.0, -5.7)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
