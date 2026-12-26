extends RefCounted
## The south end of the Calle de la Rosa del Azafrán (rosa_sur.gd): python tools/run_tests.py lote=rosasur
const S := preload("res://scripts/rosa_sur.gd")

func run(t, g) -> void:
	var parts: Array = g.world.rosa_sur
	t._check(parts.size() == S.PARTES_RS.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_RS.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	for q in parts:
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
		print("ROSASUR %s: %.0f m2 laid, %d pieces, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.masts.size(), q.trees_put.size()])
	t._check(draws < 300, "it is drawn with %d meshes" % draws)
	# the walls stop you
	var bad := ""
	var walls := 0
	var all: Array = [S.PORTADA, [S.N1, S.N2], [S.N0.lerp(S.N1, 0.2), S.N1]]
	for i in range(1, S.RESTO.size()):
		all.append([S.RESTO[i - 1], S.RESTO[i]])
	for q in parts:
		all.append_array(q.runs)
	for r: Array in all:
		walls += 1
		var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
		for k: float in [0.1, 0.35, 0.65, 0.9]:
			var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
			if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(walls >= 15 and bad == "", "%d walls, fences and fronts are solid%s" % [walls, bad])
	t._check(not t._parcel_wall(space, Vector2(259.4, 725.5), Vector2(256.8, 720.5)), "nothing solid is left where the gateway used to be")
	# the way on is open: down the middle, by both sides of it (a car's width), along the pavement and out by the track
	bad = ""
	var ways: Array = [[S.en(-12.0), S.en(0.0), S.EJE[1], Vector2(243.4, 773.0), Vector2(239.4, 787.0)] + S.PISTA, [S.en(-1.0, 2.6), S.en(27.0, 2.6)], [S.en(-1.0, -2.6), S.en(27.0, -2.6)],
		[S.en(0.6, 5.0), S.en(26.6, 5.0)], [Vector2(244.6, 765.0), Vector2(238.6, 786.0)], [Vector2(246.6, 768.0), Vector2(241.6, 788.0)], S.GRAVA]
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)" % [w[i].x, w[i].y]
	t._check(bad == "", "the street, its pavement, the gates' concrete and the track are open%s" % bad)
	# feet, wheels and what is seen agree
	bad = ""
	for q: Array in [[S.en(12.0, 4.9), S.ALZA], [S.en(22.0, 4.9), S.ALZA], [S.en(8.0), 0.0], [S.en(20.0, -2.0), 0.0], [Vector2(242.0, 778.0), 0.0], [Vector2(244.9, 836.0), 0.0]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(q[0], 3.0), MapData.at(q[0], -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(q[0])) if not hit.is_empty() else -9.0
		if absf(up - float(q[1])) > 0.03 or absf(solid_up - float(q[1])) > 0.04:
			bad += " (%.0f, %.0f) %.2f %.2f" % [q[0].x, q[0].y, up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# nothing stands on the map's road nor on the street laid on; the trees stand, none in a wall or in another
	bad = ""
	var lamps := 0
	var n_trees := 0
	for q in parts:
		lamps += q.masts.size()
		for p: Vector2 in q.feet:
			var c := Geometry2D.get_closest_point_to_segment(p, S.EJE[0], S.EJE[1])
			if MapData.road_edge_dist(p) < 0.4 or c.distance_to(p) < S.MEDIO + 0.3:
				bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
		for e: Array in q.trees_put:
			var at := Vector2(e[0], e[1])
			n_trees += 1
			if MapData.road_edge_dist(at) < 0.8 or Geometry2D.get_closest_point_to_segment(at, S.EJE[0], S.EJE[1]).distance_to(at) < S.MEDIO + 0.8:
				bad += " tree (%.0f, %.0f)" % [at.x, at.y]
			var stands := false
			for o: Dictionary in g.world.tree_info:
				var far: float = (o["p"] as Vector2).distance_to(at)
				if far < 0.05:
					stands = not o["down"]
				elif far < 2.4 and not o["down"]:
					bad += " two trees (%.0f, %.0f)" % [at.x, at.y]
			if not stands:
				bad += " taken away (%.0f, %.0f)" % [at.x, at.y]
	t._check(lamps == 2 and n_trees == 8 + S.HUERTA.size() + S.SOLAR.size() and bad == "", "%d lamps and %d trees, all in their places%s" % [lamps, n_trees, bad])
	bad = ""
	for o: Dictionary in g.world.tree_info:
		for poly: PackedVector2Array in parts[0].laid:
			if not o["down"] and Geometry2D.is_point_in_polygon(o["p"], poly):
				bad += " (%.1f, %.1f)" % [o["p"].x, o["p"].y]
	t._check(bad == "", "no tree stands in the street%s" % bad)
	# the nave's blocks are still where the map had them
	var found := 0
	for list: Array in MapData.walls:
		for i in range(0, list.size(), 7):
			if Vector2(list[i], list[i + 1]).distance_to(S.N2) < 0.02 or Vector2(list[i], list[i + 1]).distance_to(S.N1) < 0.02:
				found += 1
	t._check(found == 2, "the nave's walls are where the map has them (%d of 2)" % found)
