extends RefCounted
## The Calle del Santo (santo.gd and its high pavements): python tools/run_tests.py lote=santo
const C := preload("res://scripts/santo.gd")

func run(t, g) -> void:
	var q = g.world.santo
	t._check(q != null, "the Calle del Santo's trees stand")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("SANTO %d trees, %d with no room %s, %d meshes, %d pieces" % [q.planted.size(), q.skipped.size(), q.skipped, q.find_children("*", "MeshInstance3D", true, false).size(), q.pieces])
	var bad := ""
	for p: Vector2 in C.LINEA:
		if not Array(MapData.nodes).any(func(n): return n.distance_to(p) < 0.2):
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "" and absf(C.LINEA[0].distance_to(C.LINEA[1]) - C.CERO) < 0.02, "it follows the map's own line%s" % bad)
	var mine: Array = MapData.aceras.filter(func(a): return a["street"] == "Calle del Santo")
	t._check(mine.size() == 4, "four stretches of high pavement (%d)" % mine.size())
	# trees: off the asphalt and the crossings, on their pavement's floor, clear of the fronts
	var bars: Array = preload("res://scripts/pasos_cebra.gd").new().crossings
	var over := func(p: Vector2, more: float) -> bool:
		return bars.any(func(z): return absf(z.along.dot(p - z.centre)) < 1.3 + more and absf(z.along.orthogonal().dot(p - z.centre)) < z.span() + more)
	bad = ""
	var up := 0
	for e: Array in q.planted:
		var p := Vector2(e[0], e[1])
		var info: Array = g.world.tree_info.filter(func(i): return i["p"].distance_to(p) < 0.05)
		var top: float = C.High.top_at(p)
		if not is_nan(top):
			up += 1
		var foot: float = info[0]["shape"].position.y - 2.0 if info.size() == 1 else NAN
		if is_nan(foot) or absf(foot - (MapData.foot(p) if is_nan(top) else top)) > 0.05:
			bad += " (%.1f, %.1f) stands at %.2f" % [p.x, p.y, foot]
		if over.call(p, 0.3) or MapData.road_edge_dist(p) < 0.4:
			bad += " (%.1f, %.1f) in the way, %.2f m from the asphalt" % [p.x, p.y, MapData.road_edge_dist(p)]
	t._check(q.planted.size() >= 15 and up >= 6 and bad == "", "%d trees, %d of them on the high pavements%s" % [q.planted.size(), up, bad])
	# the walls and their steps keep off the crossings
	bad = ""
	for a in mine:
		for end: Array in [[0, 1], [a["pts"].size() - 1, a["pts"].size() - 2]]:
			var e: Array = a["pts"][end[0]]
			var i: Array = a["pts"][end[1]]
			var c := Vector2(e[0], e[1])
			var foot: Vector2 = c + Vector2(e[2], e[3]) * 4.6 + (c - Vector2(i[0], i[1])).normalized() * 0.9
			if over.call(foot, 0.0):
				bad += " (%.1f, %.1f)" % [foot.x, foot.y]
	t._check(bad == "", "their steps stop short of the crossings%s" % bad)
	# the lanes as the traffic drives them
	bad = ""
	var n := 0
	var box := BoxShape3D.new()
	box.size = Vector3(1.95, 1.0, 2.2)
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = box
	cast.collision_mask = 1 | 8
	cast.exclude = g.props.ramps.map(func(r): return r["body"].get_rid())
	for s in MapData.segs:
		var m: Vector2 = (s.a + s.b) * 0.5
		if s.road["k"] != 0 or not MapData.drivable(s) or String(s.road["n"]) != "Calle del Santo" or not Rect2(-175, -445, 100, 140).has_point(m):
			continue
		for way in [[s.a, s.b, 1], [s.b, s.a, -1]]:
			if int(s.road.get("ow", 0)) * int(way[2]) < 0:
				continue
			var u: Vector2 = (way[0] as Vector2).direction_to(way[1])
			var side := Vector2(-u.y, u.x) * clampf(MapData.fitted_hw(s) * 0.3, 0.6, 1.25)
			var steps := ceili((way[0] as Vector2).distance_to(way[1]))
			for k in steps + 1:
				var p: Vector2 = (way[0] as Vector2).lerp(way[1], float(k) / steps) + side
				n += 1
				cast.transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)), MapData.at(p, 0.95))
				for hit: Dictionary in space.intersect_shape(cast, 2):
					bad += " (%.0f, %.0f) %s" % [p.x, p.y, hit["collider"].name]
	t._check(n > 200 and bad == "", "the traffic's lanes are free, %d places%s" % [n, bad.left(400)])
	# every high pavement of the town, up its steps
	await t._aceras_altas_checks()
