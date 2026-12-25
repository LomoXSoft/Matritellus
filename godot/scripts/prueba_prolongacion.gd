extends RefCounted
## The Prolongación de Santa Ana, its east side (prolongacion.gd): python tools/run_tests.py prolongacion
const S := preload("res://scripts/prolongacion.gd")

func run(t, g) -> void:
	var parts: Array = g.world.prolongacion
	t._check(parts.size() == S.PARTES_P.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_P.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("PROLONGACION %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				for k: float in [0.0, 0.5]:
					var p := poly[i].lerp(poly[(i + 1) % poly.size()], k)
					if MapData.road_edge_dist(p) < 0.0:
						bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the roads%s" % bad)
	bad = ""
	var walls := 0
	for q in parts:
		for r: Array in q.runs:
			walls += 1
			var a: Vector2 = r[0]
			var b: Vector2 = r[1]
			var n: Vector2 = (b - a).normalized().orthogonal()
			for k: float in [0.1, 0.35, 0.65, 0.9]:
				var m := a.lerp(b, k)
				if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
	t._check(walls >= 18 and bad == "", "%d walls and gates are solid%s" % [walls, bad])
	bad = ""
	var rings: Array = [S.NAVE_F, S.NAVE_T, S.BLANCA, S.GARAJE]
	for q: Array in S.DETRAS:
		rings.append(q[0])
	for r: Array in rings:
		var mid := Vector2.ZERO
		for p: Vector2 in r:
			mid += p / r.size()
		for i in r.size():
			var m: Vector2 = (r[i] as Vector2).lerp(r[(i + 1) % r.size()], 0.5)
			var out: Vector2 = (m - mid).normalized()
			if not t._parcel_wall(space, m + out * 1.0, m - out * 1.0):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(bad == "", "nobody walks into the %d buildings%s" % [rings.size(), bad])
	# the branch from the road to the track by both sides of the island, its pavements, the one along the fronts, the dirt way behind
	bad = ""
	var ways := [[Vector2(1011.0, 314.5), Vector2(1014.6, 292.0), Vector2(1018.6, 276.0), Vector2(1024.4, 258.0), Vector2(1027.0, 241.0)],
		[Vector2(1011.0, 314.5), Vector2(1019.6, 299.0), Vector2(1029.9, 283.0), Vector2(1029.8, 268.0), Vector2(1027.0, 241.0)],
		[Vector2(953.0, 277.6), Vector2(980.0, 292.7), Vector2(1005.0, 306.4)], [Vector2(1018.0, 313.6), Vector2(1056.0, 334.9)], [Vector2(1064.0, 338.85), Vector2(1088.0, 352.2)],
		[Vector2(1059.5, 249.2), Vector2(1058.6, 268.0), Vector2(1058.0, 288.0), Vector2(1097.0, 295.6)]]
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)" % [w[i].x, w[i].y]
	t._check(bad == "", "the branch, the pavements and the way behind are open%s" % bad)
	# what is stepped on is where the feet are
	bad = ""
	for q: Array in [[Vector2(1012.6, 287.0), S.ALZA], [Vector2(1033.2, 262.0), S.ALZA], [Vector2(1022.6, 280.0), S.ALZA + 0.02], [Vector2(1015.6, 292.0), 0.0], [Vector2(1026.0, 254.0), 0.0], [Vector2(1040.0, 243.0 + 1.6), S.ALZA]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(q[0], 3.0), MapData.at(q[0], -1.0))
		var hit := space.intersect_ray(ray)
		var solid_up: float = (hit["position"].y - MapData.height(q[0])) if not hit.is_empty() else -9.0
		if absf(up - float(q[1])) > 0.02 or absf(solid_up - float(q[1])) > 0.04:
			bad += " (%.0f, %.0f) %.2f %.2f" % [q[0].x, q[0].y, up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree on the branch%s" % bad)
	bad = ""
	var lamps := 0
	for q in parts:
		lamps += q.masts.size()
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.4:
				bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
		for e: Array in q.trees_put:
			if MapData.road_edge_dist(Vector2(e[0], e[1])) < 0.5:
				bad += " tree (%.0f, %.0f)" % [e[0], e[1]]
	t._check(lamps == 5 and bad == "", "%d lamps, and nothing stands on the road%s" % [lamps, bad])
	bad = ""
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		var own: bool = parts.any(func(q): return q.trees_put.any(func(e): return Vector2(e[0], e[1]).distance_to(p) < 0.3))
		if own:
			if o["down"]:
				bad += " taken away (%.0f, %.0f)" % [p.x, p.y]
			continue
		for q in parts:
			for poly: PackedVector2Array in q.laid:
				if Geometry2D.is_point_in_polygon(p, poly):
					bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
		for r: Array in rings:
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(r)):
				bad += " inside (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "its own trees stand and no other is in the way%s" % bad)
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(948.0, 284.5), Vector2(1040, 332)], [Vector2(1100.0, 369.5), Vector2(1030, 326)], [Vector2(1027, 239), Vector2(1014, 300)]]:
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
		print("PROLONGACION draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
