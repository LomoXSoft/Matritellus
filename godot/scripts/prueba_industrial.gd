extends RefCounted
## The west side of the old Madrid road (industrial_antigua.gd): python tools/run_tests.py industrial
const S := preload("res://scripts/industrial_antigua.gd")

func run(t, g) -> void:
	var parts: Array = g.world.industrial_antigua
	t._check(parts.size() == S.PARTES_I.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_I.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("INDUSTRIAL %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				for k: float in [0.0, 0.5]:
					var p := poly[i].lerp(poly[(i + 1) % poly.size()], k)
					if MapData.road_edge_dist(p) < 0.0:
						bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the roads%s" % bad)
	# four races run along here: the road and eleven metres to its west are free of anything new
	var far := func(p: Vector2) -> float:
		var d := INF
		for i in range(1, S.EJE_I.size()):
			d = minf(d, Geometry2D.get_closest_point_to_segment(p, S.EJE_I[i - 1], S.EJE_I[i]).distance_to(p))
		return d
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
				if not (t._parcel_wall(space, m + n * 1.0, m - n * 1.0) or t._parcel_wall(space, m - n * 1.0, m + n * 1.0)):
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
				if far.call(m) < 11.0:
					bad += " near the road (%.0f, %.0f)" % [m.x, m.y]
		for e: Array in q.trees_put:
			if far.call(Vector2(e[0], e[1])) < 11.0:
				bad += " tree near the road (%.0f, %.0f)" % [e[0], e[1]]
		for p: Vector2 in q.feet:
			if far.call(p) < 11.0:
				bad += " foot near the road (%.0f, %.0f)" % [p.x, p.y]
	t._check(walls >= 14 and bad == "", "%d walls are solid, and nothing new stands within eleven metres of the road's middle%s" % [walls, bad])
	bad = ""
	for o: float in [-4.0, 0.0, 4.0, 6.4]:
		for i in range(1, S.EJE_I.size()):
			var u: Vector2 = (S.EJE_I[i] - S.EJE_I[i - 1]).normalized()
			var a: Vector2 = S.EJE_I[i - 1] + u.orthogonal() * o
			var b: Vector2 = S.EJE_I[i] + u.orthogonal() * o
			var n := ceili(a.distance_to(b) / 3.0)
			for k in n:
				var p := a.lerp(b, float(k) / n)
				var y: float = MapData.height(p) + 1.0
				var e := a.lerp(b, float(k + 1) / n)
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, y, p.y), Vector3(e.x, MapData.height(e) + 1.0, e.y)))
				if not hit.is_empty() and hit.collider is Node and String(hit.collider.get_path()).contains("IndustrialAntigua"):
					bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "the road and its west pavement are clear of it from end to end%s" % bad)
	bad = ""
	for w: Array in [[Vector2(558.0, -539.4), Vector2(584.0, -555.5), Vector2(613.0, -577.6), Vector2(626.0, -583.5)], [Vector2(590.0, -479.4), Vector2(620.0, -484.6), Vector2(650.0, -489.0), Vector2(665.0, -489.5)], [Vector2(655.0, -492.0), Vector2(640.0, -500.0), Vector2(622.0, -505.0)]]:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [w[i - 1].x, w[i - 1].y, w[i].x, w[i].y]
	t._check(bad == "", "the two dirt ways go through to the road and the field is open%s" % bad)
	bad = ""
	for p: Vector2 in [Vector2(628.0, -520.0), Vector2(628.0, -532.0), Vector2(610.6, -522.3), Vector2(611.0, -518.1), Vector2(652.5, -428.0).lerp(Vector2(673.0, -412.0), 0.5)]:
		var any := false
		for a in 8:
			any = any or t._parcel_wall(space, p + Vector2.from_angle(a * PI / 4.0) * 14.0, p)
		if not any:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "tank, shed, trailers and the big heap are solid%s" % bad)
	bad = ""
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		if p.distance_to(Vector2(628.0, -520.0)) < 5.4 or Geometry2D.is_point_in_polygon(p, PackedVector2Array(S.TURBA)):
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	for q in parts:
		for e: Array in q.trees_put:
			if not g.world.tree_info.any(func(o): return not o["down"] and (o["p"] as Vector2).distance_to(Vector2(e[0], e[1])) < 0.3):
				bad += " missing (%.0f, %.0f)" % [e[0], e[1]]
	t._check(bad == "", "its bushes stand and no tree is in the way%s" % bad)
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(640.0, -586.0), Vector2(694, -460)], [Vector2(712.0, -413.0), Vector2(650, -557)], [Vector2(677.0, -496.0), Vector2(630, -500)]]:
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
		print("INDUSTRIAL draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
