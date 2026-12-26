extends RefCounted
## The forecourts by the Mercamona (explanadas_n4.gd): python tools/run_tests.py explanadasn4
const S := preload("res://scripts/explanadas_n4.gd")

func run(t, g) -> void:
	var parts: Array = g.world.explanadas_n4
	t._check(parts.size() == 2, "both sides of the road stand")
	if parts.size() != 2:
		return
	g.menu.close()
	await t._frames(6)
	var w = parts[0]
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("EXPLANADAS N4 %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				var p := poly[i].lerp(poly[(i + 1) % poly.size()], 0.5)
				if int(p.y) > 0 and MapData.road_edge_dist(p) < -0.05 and p.distance_to(S.AXIS_A) > 9.0:
					bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "the ground keeps off the road%s" % bad)
	bad = ""
	for r: Array in w.runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.08, 0.3, 0.5, 0.7, 0.92]:
			var m := a.lerp(b, k)
			if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(w.runs.size() == 2 and bad == "", "the white wall and its gate are solid%s" % bad)
	# feet and wheels on what is seen (data/aceras_suelos.json kept no floor over 10 cm up, and these are at 10.5: selftest.gd SUELO_ALTOS lets them in)
	bad = ""
	for q: Array in [[S.rd(60.0, 9.0), S.TOP], [S.rd(74.0, 12.0), S.TOP], [S.rd(92.0, 13.0), S.TOP], [S.rd(22.0, 14.0), S.TOP], [S.rd(30.0, 8.0), S.TOP + 0.03]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		if absf(up - float(q[1])) > 0.03:
			bad += " (%.0f, %.0f) %.3f" % [q[0].x, q[0].y, up]
	t._check(bad == "", "feet and wheels stand on the forecourt's asphalt%s" % bad)
	# the supermarket: its board on the wall over the way in, and nobody walks into the hole of it
	var door: Vector2 = (S.SUPER[0] as Vector2).lerp(S.SUPER[1], S.DOOR / (S.SUPER[0] as Vector2).distance_to(S.SUPER[1]))
	t._check(w._mats.has("super_rojo") and t._parcel_wall(space, door + Vector2(1.5, 0.2), door - Vector2(1.5, 0.2)), "the Super Family has its board and its way in is shut to walking")
	# the ways across: to the supermarket's door, along both forecourts, and to the hall's door
	bad = ""
	for q: Array in [[S.rd(57.0, 6.2), Vector2(847.9, 403.6)], [S.rd(24.0, 12.0), S.rd(100.0, 13.0)], [S.rd(36.0, -6.0), S.hall(29.5, 5.0)], [S.rd(12.0, -20.0), S.rd(66.0, -20.0)]]:
		# (what stands there: a car that happens to be parked or passing does not shut a forecourt)
		var y: float = maxf(MapData.height(q[0]), MapData.height(q[1])) + 1.0
		var ray := PhysicsRayQueryParameters3D.create(Vector3(q[0].x, y, q[0].y), Vector3(q[1].x, y, q[1].y))
		for k in 12:
			var hit := space.intersect_ray(ray)
			if hit.is_empty():
				break
			var what: Object = hit["collider"]
			print("EXPLANADAS N4 en el paso: %s %s en (%.1f, %.1f)" % [what.get_class(), what.get("name"), hit["position"].x, hit["position"].z])
			if not (what is VehicleBody3D or what is CharacterBody3D):
				bad += " (%.0f, %.0f) %s" % [hit["position"].x, hit["position"].z, what.get_class()]
				break
			ray.exclude = ray.exclude + [hit["rid"]]
	t._check(bad == "", "both forecourts are open, up to the doors%s" % bad)
	bad = ""
	var lamps := 0
	var planes := 0
	for q in parts:
		lamps += q.masts.size()
		planes += q.trees_put.size()
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.5:
				bad += " (%.0f, %.0f)" % [p.x, p.y]
		for e: Array in q.trees_put:
			if MapData.road_edge_dist(Vector2(e[0], e[1])) < 0.5:
				bad += " tree (%.0f, %.0f)" % [e[0], e[1]]
	t._check(lamps == 3 and planes == 7 and bad == "", "%d lamps and %d plane trees off the asphalt%s" % [lamps, planes, bad])
	# none of the avenue's small trees left standing in the middle of what was laid
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		for q in parts:
			for poly: PackedVector2Array in q.laid:
				if Geometry2D.is_point_in_polygon(p, poly) and not q.trees_put.any(func(e): return Vector2(e[0], e[1]).distance_to(p) < 0.3):
					bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "no other tree on the forecourts%s" % bad)
	w.settle_cars(g)
	await t._frames(4)
	bad = ""
	for e: Dictionary in w.parked:
		if MapData.road_edge_dist(e["car"].p) < 3.0:
			bad += " (%.0f, %.0f)" % [e["car"].p.x, e["car"].p.y]
	t._check(w.parked.size() == w.wanted(float(g.clock)) and bad == "", "%d cars nose to the fronts%s" % [w.parked.size(), bad])
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(865, 397), Vector2(836, 391)], [Vector2(865, 397), Vector2(871, 368)], [Vector2(857.5, 436), Vector2(887, 442)]]:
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
		print("EXPLANADAS N4 draws from (%.0f, %.0f) to (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, v[1].x, v[1].y, n[0], n[1]])
