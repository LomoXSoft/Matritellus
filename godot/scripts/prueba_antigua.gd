extends RefCounted
var g_
## The old Madrid road by the Calle del Buen Suceso (antigua_buen.gd): python tools/run_tests.py lote=antigua-buen
const S := preload("res://scripts/antigua_buen.gd")
## the shade trees the avenue had before (matojos.gd)
const ARBOLES := [Vector2(798.3, -233.8), Vector2(792.3, -247.2), Vector2(786.6, -260.0), Vector2(768.5, -266.6), Vector2(781.1, -272.2), Vector2(775.5, -284.7), Vector2(757.3, -292.1), Vector2(758.7, -323.4), Vector2(740.2, -331.3), Vector2(752.8, -336.8), Vector2(734.5, -344.4), Vector2(747.1, -349.9), Vector2(741.6, -362.3), Vector2(730.3, -387.7), Vector2(712.2, -394.6), Vector2(724.9, -400.1), Vector2(706.4, -408.1), Vector2(700.7, -421.2), Vector2(713.3, -426.7), Vector2(695.3, -433.4), Vector2(707.9, -438.9), Vector2(689.8, -446.0), Vector2(702.5, -451.5), Vector2(684.1, -459.1), Vector2(696.7, -464.6), Vector2(678.4, -472.2), Vector2(691.0, -477.7), Vector2(673.0, -484.5)]

func _cerca(l: Array, p: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, l[0], l[1]).distance_to(p)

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
	var list: Array = g.world.antigua_buen
	t._check(list.size() == S.PARTES_CA.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_CA.size():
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
	print("ANTIGUA%s" % line)
	t._check(total < 220, "it is drawn with %d meshes:%s" % [total, line])
	# every wall solid and clear of the asphalt
	var bad := ""
	var n_runs := 0
	for q in list:
		for r: Array in q.runs:
			n_runs += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			for k: float in [0.06, 0.35, 0.65, 0.94]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.3), MapData.at(m - n, 0.3), 1)).is_empty():
					bad += " open (%.1f, %.1f)" % [m.x, m.y]
				if MapData.road_edge_dist(m) < 0.05:
					bad += " on the road (%.1f, %.1f) %.2f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(n_runs >= 34 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# shut: the fences and walls, gates and all
	bad = ""
	for l: Array in [S.VALLA, S.FONDO_V, S.SETO_P, S.LETRERO, S.CORRAL_S, S.VERJA, S.CORRAL_CA, S.BLANCA_CA, S.HUERTO, S.PRETIL, S.BARANDA, S.ALAMBRE_T, S.YARDA_N, S.YARDA_W, S.YARDA_S, S.PATIO_S, S.PATIO_E, S.PARCELA]:
		for i in l.size() - 1:
			var a: Vector2 = l[i]
			var b: Vector2 = l[i + 1]
			var o := (b - a).normalized().orthogonal()
			var s := 0.2
			while s < a.distance_to(b) - 0.15:
				var m := a + (b - a).normalized() * s
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + o * 0.9, 0.4), MapData.at(m - o * 0.9, 0.4), 1)).is_empty():
					bad += " (%.1f, %.1f)" % [m.x, m.y]
				s += 0.3
	t._check(bad == "", "the fences are shut from end to end%s" % bad.left(400))
	# ways: both lanes of the road, its verges (the races run here), the inn's asphalt, the yard of the green doors, the lane
	bad = ""
	var ways: Array = [
		[S.ca(6.0, 2.6), S.ca(278.0, 2.6)], [S.ca(278.0, -2.6), S.ca(6.0, -2.6)], [S.ca(10.0, 8.6), S.ca(98.0, 8.6)], [S.ca(10.0, -8.6), S.ca(130.0, -8.6)],
		[S.ca(116.0, 5.0), S.ca(116.0, 18.0), S.ca(106.0, 20.0)], [S.ca(194.4, 7.0), S.ca(194.4, 24.0), S.ca(219.6, 24.0), S.ca(219.6, 7.0)],
		[S.ca(202.0, -7.5), S.ca(202.0, -14.0)], [S.ca(221.0, -14.0), S.ca(282.0, -14.0)], [Vector2(739.0, -354.4), Vector2(760.2, -357.0), Vector2(787.9, -354.3), Vector2(822.0, -344.7)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# the avenue's own trees still stand on both sides
	var kept := 0
	for p: Vector2 in ARBOLES:
		for o: Dictionary in g.world.tree_info:
			if (o["p"] as Vector2).distance_to(p) < 0.6:
				kept += 1
				break
	t._check(kept == ARBOLES.size(), "%d of the avenue's %d trees" % [kept, ARBOLES.size()])
	bad = ""
	var n_trees := 0
	for q in list:
		for e: Array in q.trees_put:
			n_trees += 1
			var p := Vector2(e[0], e[1])
			if MapData.road_edge_dist(p) < 1.0:
				bad += " road (%.1f, %.1f)" % [p.x, p.y]
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 2.0)
			if twins > 1:
				bad += " twin (%.1f, %.1f)" % [p.x, p.y]
			for k in list:
				for r: Array in k.runs:
					if _cerca(r, p) < 0.6:
						bad += " wall (%.1f, %.1f)" % [p.x, p.y]
	t._check(n_trees >= 16 and bad == "", "%d trees%s" % [n_trees, bad])
