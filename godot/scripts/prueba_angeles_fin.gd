extends RefCounted
var g_
## The end of the Calle de los Ángeles (angeles_fin.gd): python tools/run_tests.py lote=angeles-fin
const S := preload("res://scripts/angeles_fin.gd")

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
	var list: Array = g.world.angeles_fin
	t._check(list.size() == S.PARTES_AN.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_AN.size():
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
	print("ANGELES%s" % line)
	t._check(total < 200, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors, nor in the air over them
	var bad := ""
	var spots: Array = [S.an(35.0, 9.0), S.an(50.0, 20.0), S.an(65.0, 30.0), S.an(60.0, 50.0), S.an(20.0, -25.0), S.an(28.0, -40.0), S.an(94.0, -8.0), S.an(103.0, -8.5), S.an(104.6, -14.5), S.an(109.6, -27.5)]
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	# the walls, gates and fences without a hole, and the way into the yard open
	bad = ""
	var shut: Array = [["earth", [S.an(S.TAPIAL_S[1], S.TAPIA_D), S.an(S.TAPIAL_S[0], S.TAPIA_D), S.an(S.ESQUINA_AN[0], S.ESQUINA_AN[1])]], ["shed", [S.an(27.7, S.TAPIA_D + 0.1), S.an(20.62, S.TAPIA_D + 0.1)]],
		["wire", [S.an(S.MALLA_S[1], S.TAPIA_D + 0.12), S.an(S.MALLA_S[0], S.TAPIA_D + 0.12)]], ["garden", [S.an(S.LINDE_AN[0][0], S.LINDE_AN[0][1]), S.an(S.LINDE_AN[1][0], S.LINDE_AN[1][1])]], ["brick", S.puntos_an(S.LADRILLO_AN)]]
	for w: Array in shut:
		var l: Array = w[1]
		for i in l.size() - 1:
			var a: Vector2 = l[i]
			var b: Vector2 = l[i + 1]
			var u := (b - a).normalized()
			var out := Vector2(-u.y, u.x) * 0.9
			var k := 0.2
			while k < a.distance_to(b) - 0.15:
				var p := a + u * k
				var y := maxf(MapData.height(p + out), MapData.height(p - out)) + 0.8
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x + out.x, y, p.y + out.y), Vector3(p.x - out.x, y, p.y - out.y), 1)).is_empty():
					bad += " %s %d:%.1f" % [w[0], i, k]
				k += 0.25
	t._check(bad == "", "the walls are shut%s" % bad.left(300))
	bad = ""
	var n := 0
	for q in list:
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 0.6:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 3.0)
			if twins != 1:
				bad += " tree (%.1f, %.1f) %d" % [p.x, p.y, twins]
	t._check(n >= 9 and bad == "", "%d palms, posts and trees in their places%s" % [n, bad.left(400)])
	bad = ""
	for q in list:
		if not q.has_cars():
			continue
		for i in q.bays():
			var b: Array = q.bay(i, "z15")
			var u := Vector2(sin(b[1]), cos(b[1]))
			for k: float in [-2.1, 0.0, 2.1]:
				var p: Vector2 = b[0] + u * k
				if MapData.road_edge_dist(p) < 0.3:
					bad += " %s %d (%.1f, %.1f)" % [q.parte, i, p.x, p.y]
	t._check(bad == "", "the parked cars have room%s" % bad.left(300))
	bad = ""
	var ways: Array = [[S.an(1.0, 4.6), S.an(13.6, 4.6)], [S.an(16.0, 4.6), S.an(71.0, 4.6)], [S.an(2.0), S.an(94.0)], [S.an(S.PASO_AN, -3.6), S.an(S.PASO_AN, 4.6)], [S.an(-0.5, -6.0), S.an(3.5, -42.0)], S.puntos_an(S.SENDA_AN), [S.an(102.2, -5.1), S.an(105.6, -5.1)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
	bad = ""
	for s: float in [16.0, 24.0, 33.0, 42.0]:
		var p: Vector2 = S.an(s, -7.4)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 6.0), MapData.at(p, -1.0), 1))
		var up: float = hit["position"].y - MapData.height(p) if not hit.is_empty() else -9.0
		if up < 0.7 or up > 1.6:
			bad += " %.0f: %.2f" % [s, up]
	t._check(bad == "", "the bank stands over the street%s" % bad)
