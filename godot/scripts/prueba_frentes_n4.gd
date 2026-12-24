extends RefCounted
## The fronts of the old Madrid–Cádiz road (frentes_n4.gd): python tools/run_tests.py frentesn4
const S := preload("res://scripts/frentes_n4.gd")

## on a street's asphalt (the earth track beside the road does not count: it runs over the same bare ground)
func _asphalt(p: Vector2) -> bool:
	for sg in MapData.segs:
		if int(sg.road["k"]) == 0 and MapData.seg_point(sg, p).distance_to(p) < MapData.fitted_hw(sg) - 0.05:
			return true
	return false

func run(t, g) -> void:
	var parts: Array = g.world.frentes_n4
	t._check(parts.size() == 3, "the three stretches of the road's fronts stand")
	if parts.size() != 3:
		return
	g.menu.close()
	await t._frames(6)
	var w = parts[0]
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("FRENTES N4 %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size()])
	# nothing laid lies on the asphalt or runs into a house
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				var p := poly[i].lerp(poly[(i + 1) % poly.size()], 0.5)
				if _asphalt(p):
					bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "the earth and the cement keep off the road%s" % bad)
	bad = ""
	for r: Array in w.runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.06, 0.3, 0.5, 0.7, 0.94]:
			var m := a.lerp(b, k)
			if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(w.runs.size() == 2 and bad == "", "the flats and the workshop are solid at their fronts%s" % bad)
	# the way in: over the forecourt to the flats, and through the gateway into the yard; the track across the road
	bad = ""
	for q: Array in [[S.at(112.0, 6.4), S.at(112.0, 22.0)], [S.at(127.0, 6.4), S.at(127.0, 22.0)], [S.at(76.5, 6.2), S.at(76.5, 20.0)], [S.at(66.0, -6.6), S.at(86.0, -6.6)],
			[S.at(150.0, 11.6), S.at(195.0, 11.6)], [S.at(160.0, -9.0), S.at(215.0, -9.0)]]:
		var y: float = maxf(MapData.height(q[0]), MapData.height(q[1])) + 1.0
		var ray := PhysicsRayQueryParameters3D.create(Vector3(q[0].x, y, q[0].y), Vector3(q[1].x, y, q[1].y))
		ray.exclude = g.cars.filter(func(c): return is_instance_valid(c)).map(func(c): return c.get_rid())      # (the neighbours' cars stand in their bays: _tend_cars)
		var hit := space.intersect_ray(ray)
		if not hit.is_empty():
			bad += " (%.0f, %.0f) by %s of %s at %s" % [q[0].x, q[0].y, hit["collider"].name, hit["collider"].get_parent().name, hit["position"]]
	for sg in MapData.segs:
		if int(sg.road["k"]) == 1 and Rect2(836, 560, 14, 110).has_point((sg.a + sg.b) / 2.0) and t._parcel_wall(space, sg.a, sg.b):
			bad += " track"
	t._check(bad == "", "the forecourt, the yard's gateway, the lane and the track are open%s" % bad)
	bad = ""
	var lamps := 0
	for q in parts:
		for m: Node3D in q.masts:
			lamps += 1
			if MapData.road_edge_dist(Vector2(m.position.x, m.position.z)) < 0.8:
				bad += " lamp (%.0f, %.0f)" % [m.position.x, m.position.z]
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.8:
				bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(lamps == 4 and bad == "", "%d lamps, and the posts, trees and pylons are off the asphalt%s" % [lamps, bad])
	# the bins stand in their row, and the avenue keeps its trees but for the two stretches before the flats and the canes
	var bins := 0
	for e: Array in g.world.extra_props:
		if e[0] == "container" and (e[1] as Vector2).distance_to(S.at(109.0, 7.35)) < 8.0:
			bins += 1
	var before := 0
	var rest := 0
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		var near: float = MapData.road_edge_dist(p)
		if near > 3.0 or p.x < 805.0 or p.x > 865.0 or p.y < 465.0 or p.y > 640.0:
			continue
		if p.y > 566.0 and p.y < 618.0:
			before += 1
		elif p.y < 550.0:
			rest += 1
	print("FRENTES N4 avenue trees: %d on the two stretches, %d further north" % [before, rest])
	t._check(bins == 4, "its row of %d bins" % bins)
	t._check(before == 0 and rest >= 4, "no tree of the avenue on the forecourt or among the canes, the others stay (%d, %d)" % [before, rest])
	var walk := false
	for b: Node3D in g.world.senales_urbanas.posts:
		walk = walk or (b.get_meta("panel") == "walk" and Vector2(b.position.x, b.position.z).distance_to(S.at(93.0, -6.1)) < 11.0)
	t._check(walk, "the crossing keeps its sign across the road")
	# the neighbours' cars
	w.settle_cars(g)
	await t._frames(4)
	bad = ""
	for e: Dictionary in w.parked:
		var c = e["car"]
		if MapData.road_edge_dist(c.p) < 4.0:
			bad += " (%.0f, %.0f)" % [c.p.x, c.p.y]
	t._check(w.parked.size() == S.cars_wanted(float(g.clock)) and bad == "", "%d cars nose to the flats%s" % [w.parked.size(), bad])
	if DisplayServer.get_name() == "headless":
		return
	# what it costs to draw, with it and without it
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(822.3, 622.9), Vector2(827.6, 593.4)], [Vector2(833.0, 565.0), Vector2(806.0, 585.0)], [Vector2(848.0, 492.0), Vector2(842.0, 522.0)]]:
		cam.global_position = MapData.at(v[0], 2.4)
		cam.look_at(MapData.at(v[1], 2.4))
		var n: Array = []
		for on: bool in [true, false]:
			for q in parts:
				q.visible = on
			await t._frames(12)
			n.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		for q in parts:
			q.visible = true
		print("FRENTES N4 draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
