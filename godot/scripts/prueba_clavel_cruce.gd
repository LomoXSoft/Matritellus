extends RefCounted
var g_
## The crossing of the Calle del Clavel (clavel_cruce.gd): python tools/run_tests.py lote=clavel-cruce
const S := preload("res://scripts/clavel_cruce.gd")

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
	var list: Array = g.world.clavel_cruce
	t._check(list.size() == S.PARTES_CV.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_CV.size():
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
	print("CLAVEL%s" % line)
	t._check(total < 200, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors
	var bad := ""
	var spots: Array = [Vector2(831.0, -88.0), Vector2(847.0, -75.0), Vector2(845.0, -68.5), Vector2(850.0, -45.0), Vector2(859.0, -40.0), Vector2(864.0, -10.0), Vector2(850.0, -135.0), Vector2(860.3, -105.0), Vector2(895.0, -100.0), Vector2(876.0, -90.6)]
	for a: Array in S.ARRIATES:
		for k: float in [0.2, 0.5, 0.8]:
			spots.append(S.cv(lerpf(a[0], a[1], k), float(a[2]) * 8.1))
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	# the field shut all round
	bad = ""
	for i in S.CAMPO_CV.size() - 1:
		var a: Vector2 = S.CAMPO_CV[i]
		var b: Vector2 = S.CAMPO_CV[i + 1]
		var u := (b - a).normalized()
		var out := Vector2(-u.y, u.x) * 0.6
		var k := 0.4
		while k < a.distance_to(b) - 0.1:
			var p := a + u * k
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p + out, 0.8), MapData.at(p - out, 0.8), 1)).is_empty():
				bad += " %d:%.1f" % [i, k]
			k += 0.25
	t._check(bad == "", "the wired field is shut%s" % bad.left(300))
	# what stands is off the road and out of the way of the races, and no two trees at one spot
	bad = ""
	var n := 0
	for q in list:
		var masts: Array = q.masts.map(func(m): return Vector2(m.global_position.x, m.global_position.z))
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 0.6:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
			if masts.any(func(m): return m.distance_to(p) < 0.3):
				continue
			for i in S.EJE_CV.size() - 1:
				if Geometry2D.get_closest_point_to_segment(p, S.EJE_CV[i], S.EJE_CV[i + 1]).distance_to(p) < 9.0:
					bad += " near the road (%.1f, %.1f)" % [p.x, p.y]
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 3.0)
			if twins != 1 or MapData.road_edge_dist(p) < 0.6:
				bad += " tree (%.1f, %.1f) %d %.2f" % [p.x, p.y, twins, MapData.road_edge_dist(p)]
	t._check(n >= 30 and bad == "", "%d trees and posts in their places%s" % [n, bad.left(400)])
	# the town's bins came
	var bins := 0
	for c: Array in S.CONTENEDORES:
		var p: Vector2 = S.borde_clavel(c[0], 0.75)
		var ball := SphereShape3D.new()
		ball.radius = 0.5
		var pq := PhysicsShapeQueryParameters3D.new()
		pq.shape = ball
		pq.transform = Transform3D(Basis(), MapData.at(p, 0.8))
		bins += int(not space.intersect_shape(pq, 4).is_empty())
	t._check(bins == S.CONTENEDORES.size(), "%d bins stand in their row" % bins)
	var loose := 0
	for b in g.props.get_children():
		if b.has_meta("p") and (b.get_meta("p") as Vector2).distance_to(S.CUBO_FUERA) < 1.5:
			loose += 1
	t._check(loose == 0, "no loose bin on the asphalt of the crossing (%d)" % loose)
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
	var ways: Array = [
		[Vector2(829.0, -66.0), Vector2(832.5, -80.0), Vector2(838.0, -97.0)], [Vector2(847.0, -64.8), Vector2(847.3, -78.5), Vector2(845.6, -88.0)],
		[Vector2(847.5, -54.0), Vector2(851.0, -35.0), Vector2(859.8, -34.0), Vector2(863.4, -20.0), Vector2(868.0, 0.0)],
		[Vector2(843.0, -128.0), Vector2(847.0, -139.0), Vector2(860.0, -147.0)], [Vector2(858.8, -99.0), Vector2(860.6, -113.0)]]
	ways.append([Vector2(864.0, -95.2), Vector2(875.7, -90.6), Vector2(889.1, -88.4), Vector2(900.4, -88.2), Vector2(913.9, -81.2), Vector2(926.2, -76.1), Vector2(939.7, -73.4)])
	ways.append([Vector2(899.8, -153.4), Vector2(907.1, -147.4), Vector2(914.4, -138.5), Vector2(917.7, -127.2), Vector2(918.8, -111.5), Vector2(922.9, -95.8), Vector2(930.7, -83.4)])
	for a: Array in S.ARRIATES:
		var way: Array = []
		for s: float in S.quiebros(float(a[0]) + 0.5, float(a[1]) - 0.5):
			way.append(S.cv(s, float(a[2]) * 8.1))
		ways.append(way)
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
