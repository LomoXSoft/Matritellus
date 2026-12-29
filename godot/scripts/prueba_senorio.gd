extends RefCounted
var g_
## The old road by the side street of the terraces (senorio.gd): python tools/run_tests.py lote=senorio
const S := preload("res://scripts/senorio.gd")
const T := preload("res://scripts/senorio_trazo.gd")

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
	var list: Array = g.world.senorio
	t._check(list.size() == S.PARTES_SN.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_SN.size():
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
	print("SENORIO%s" % line)
	t._check(total < 200, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors
	var bad := ""
	var spots: Array = [S.sn(53.0, -9.0), S.sn(60.5, -12.6), S.sn(70.0, -11.8), S.sn(86.0, -7.5), S.sn(100.0, -11.8), S.sn(123.5, -9.0), S.sn(133.0, -17.5), S.sn(139.0, -11.8), S.sn(162.0, -8.0), S.sn(163.0, -12.8), S.sn(187.0, -8.0),
		S.sn(192.0, -14.0), S.sn(204.0, -8.0), S.sn(224.0, -13.5), S.sn(250.0, -13.5), S.sn(272.0, -13.0), S.sn(262.0, -20.0), S.sn(230.0, -19.0), S.sn(60.0, 11.5), S.sn(200.0, 11.5), S.sn(288.0, 13.0), S.sn(306.0, 13.5), S.sn(336.0, 13.0)]
	for a: Array in S.ACERAS_SN:
		for k: float in [0.2, 0.5, 0.8]:
			spots.append(S.sn(lerpf(a[0], a[1], k), float(a[2]) * 8.6))
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	# the walls and gates without a hole
	bad = ""
	var shut: Array = [["front", [T.ESQ_N, T.CASA_S]], ["north", T.CALLE_N], ["south", T.CALLE_S], ["east", T.ESTE_S], ["inner", T.DENTRO], ["back", T.HUECO], ["iron", [S.sn(124.6, -13.95), S.sn(129.0, -14.0)]]]
	for w: Array in shut:
		var l: Array = w[1]
		for i in l.size() - 1:
			var a: Vector2 = l[i]
			var b: Vector2 = l[i + 1]
			var u := (b - a).normalized()
			var out := Vector2(-u.y, u.x) * 0.9
			var k := 0.15
			while k < a.distance_to(b) - 0.1:
				var p := a + u * k
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p + out, 0.8), MapData.at(p - out, 0.8), 1)).is_empty():
					bad += " %s %d:%.1f" % [w[0], i, k]
				k += 0.25
	t._check(bad == "", "the walls are shut%s" % bad.left(300))
	# what stands is off the road and out of the way of the races, and no two trees at one spot
	bad = ""
	var n := 0
	for q in list:
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 0.6:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
			for i in S.EJE_SN.size() - 1:
				if Geometry2D.get_closest_point_to_segment(p, S.EJE_SN[i], S.EJE_SN[i + 1]).distance_to(p) < 9.0:
					bad += " near the road (%.1f, %.1f)" % [p.x, p.y]
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 3.0)
			if twins != 1 or MapData.road_edge_dist(p) < 0.6:
				bad += " tree (%.1f, %.1f) %d %.2f" % [p.x, p.y, twins, MapData.road_edge_dist(p)]
	t._check(n >= 50 and bad == "", "%d trees and posts in their places%s" % [n, bad.left(400)])
	var pq := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.5
	pq.shape = ball
	pq.transform = Transform3D(Basis(), MapData.at(S.sn(S.BIDON[0], S.BIDON[1]), 0.8))
	t._check(not space.intersect_shape(pq, 4).is_empty(), "the bin stands by the kerb")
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
		[S.sn(86.0, -6.5), S.sn(86.0, -11.8), S.sn(118.0, -11.6)], [S.sn(123.6, -7.0), S.sn(127.0, -10.5), S.sn(145.0, -10.8)],
		[S.sn(162.0, -6.5), S.sn(162.0, -12.4), S.sn(186.5, -12.4), S.sn(196.0, -13.6)], [S.sn(187.0, -6.5), S.sn(187.0, -12.4)], [S.sn(290.0, 12.5), S.sn(308.0, 13.0), S.sn(338.0, 13.0)]]
	var lane: Array = []
	for s: float in S.quiebros_sn(220.0, 285.0):
		lane.append(S.sn(s, -13.4))
	ways.append(lane)
	for a: Array in S.ACERAS_SN:
		var way: Array = []
		for s: float in S.quiebros_sn(float(a[0]) + 0.5, float(a[1]) - 0.5):
			way.append(S.sn(s, float(a[2]) * 8.5))
		ways.append(way)
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
