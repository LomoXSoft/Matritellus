extends RefCounted
var g_
## The Calle de Santa Margarita (santa_margarita.gd): python tools/run_tests.py lote=santa-margarita
const S := preload("res://scripts/santa_margarita.gd")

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
	var list: Array = g.world.santa_margarita
	t._check(list.size() == S.PARTES_SM.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_SM.size():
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
	print("MARGARITA%s" % line)
	t._check(total < 130, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new pavement nor up in the air over it
	var bad := ""
	for t0: float in [25.0, 31.0, 39.0, 45.0, 52.0, 60.0, 66.0, 73.0, 79.0]:
		for d: float in [4.4, 5.2, 7.0, 10.4]:
			var p: Vector2 = S.sm(t0, d)
			if absf(MapData.foot(p) - MapData.height(p)) > 0.03 or MapData.sunk(p) < -0.012:
				bad += " (%.0f, %.1f) %.2f sunk %.3f" % [t0, d, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on the pavement and the drives%s" % bad.left(300))
	# the yards shut from end to end, gates and garages and all
	bad = ""
	var s := 19.1
	while s < 57.1:
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(S.sm(s, S.VALLA_D - 0.9), 0.5), MapData.at(S.sm(s, S.VALLA_D + 0.12), 0.5), 1)).is_empty():
			bad += " %.1f" % s
		s += 0.3
	t._check(bad == "", "the front yards are shut%s" % bad.left(300))
	# what stands is off the road, and not two at one spot
	bad = ""
	var n := 0
	for q in list:
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 1.2:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 1.8)
			if twins != 1 or MapData.road_edge_dist(p) < 1.2:
				bad += " tree (%.1f, %.1f) %d" % [p.x, p.y, twins]
	t._check(n >= 13 and bad == "", "%d trees and posts, off the road%s" % [n, bad.left(300)])
	# the cars' places: on the drives and the gravel, clear of what stands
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
					bad += " road %s %d" % [q.parte, i]
				for o in list:
					for f: Vector2 in o.feet:
						if f.distance_to(p) < 1.15:
							bad += " post %s %d" % [q.parte, i]
	t._check(bad == "", "the parked cars have room%s" % bad.left(300))
	bad = ""
	var ways: Array = [
		[S.sm(2.0), S.sm(40.0), S.sm(80.0)], [S.sm(24.0, 4.45), S.sm(52.0, 4.45), S.sm(80.0, 4.45)], [S.sm(20.0, 11.2), S.sm(57.0, 11.0), S.sm(66.0, 10.6), S.sm(78.0, 10.4)],
		[S.sm(-43.0, -1.0), S.sm(-30.0, -0.8), S.sm(-14.0, 1.2), S.sm(-5.0, 5.2), S.sm(4.0, 5.4), S.sm(14.0, 5.0)],
		S.SENDAS[0].duplicate(), S.SENDAS[1].duplicate()]
	for e: Array in S.ENTRADAS:
		ways.append([S.sm(float(e[0]) + 1.1, 1.0), S.sm(float(e[0]) + 1.1, 11.0)])
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
