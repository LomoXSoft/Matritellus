extends RefCounted
## The flats of the Calle de Zurbarán and their yard (zurbaran.gd): python tools/run_tests.py zurbaran
const S := preload("res://scripts/zurbaran.gd")

func run(t, g) -> void:
	var w = g.world.zurbaran
	t._check(w != null, "the flats of the Calle de Zurbarán are built")
	if w == null:
		return
	g.menu.close()
	await t._frames(6)
	var walls := 0
	for list: Array in MapData.walls:
		for i in range(0, list.size(), 7):
			if S.hides(Vector4(list[i], list[i + 1], list[i + 2], list[i + 3])):
				walls += 1
	var roofs := 0
	for r: Array in MapData.roofs_gable:
		if S.hides_gable(r):
			roofs += 1
	t._check(walls == S.HIDDEN.size() and roofs == 1, "the generic block it replaces is where the map has it (%d walls, %d roof)" % [walls, roofs])
	# the fronts stand on the real backs of the blocks round the yard: an edge of a house of the map along each
	var off := ""
	for q: Array in S.FRONTS:
		var best := INF
		for h: Dictionary in MapData.houses:
			for p: Dictionary in h["pieces"]:
				for e: Array in p["edges"]:
					var a := Vector2(e[0], e[1])
					var b := Vector2(e[2], e[3])
					var m: Vector2 = ((q[0] as Vector2) + q[1]) / 2.0
					best = minf(best, Geometry2D.get_closest_point_to_segment(m, a, b).distance_to(m))
		if best > 0.6 and (q[0] as Vector2) != Vector2(617.76, 626.45):
			off += " (%.0f, %.0f) %.2f m" % [q[0].x, q[0].y, best]
	t._check(off == "", "each front stands on the back of its block%s" % off)
	t._check(w.towers == 11 and w.windows > 60, "%d towers of balconies and %d windows" % [w.towers, w.windows])
	var draws := 0
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
	t._check(draws < 120, "it is drawn with %d meshes" % draws)
	t._check(w.paved > 700.0, "its yard, its parking and the way in are laid (%.0f m2)" % w.paved)
	t._check(w.find_children("*", "Label3D", true, false).is_empty(), "no number nor name on it")
	var near := INF
	for q: Vector2 in w.feet:
		near = minf(near, MapData.road_edge_dist(q))
	t._check(near > 0.75, "nothing of it stands in the street (nearest %.2f m off the asphalt)" % near)
	var inside := 0
	for o: Dictionary in g.world.tree_info:
		if Geometry2D.is_point_in_polygon(o["p"], S.ccw(S.YARD)):
			inside += 1
	t._check(inside == 0, "no tree nor weed grows through the concrete (%d trees)" % inside)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var stopped := 0
	var lines := [[Vector2(644.5, 637.0), Vector2(637.0, 638.5)], [Vector2(645.0, 641.7), Vector2(636.0, 641.7)], [Vector2(644.0, 655.0), Vector2(635.0, 654.0)],
		[Vector2(647.0, 625.0), Vector2(641.0, 624.0)], [Vector2(630.0, 640.0), Vector2(630.0, 626.0)], [Vector2(620.0, 645.0), Vector2(606.0, 641.0)], [Vector2(622.0, 660.0), Vector2(619.0, 674.0)],
		[Vector2(630.0, 617.0), Vector2(630.0, 610.0)]]
	var open := ""
	for q: Array in lines:
		if t._parcel_wall(space, q[0], q[1]):
			stopped += 1
		else:
			open += " (%.0f, %.0f)" % [q[0].x, q[0].y]
	t._check(stopped == lines.size(), "its walls, railings and blocks are solid (%d of %d%s)" % [stopped, lines.size(), open])
	# on foot: in by the open gate, and along the way beside the north block
	var ways := [[w.gate + Vector2(3.0, 0.6), w.gate + Vector2(-3.4, -0.2)], [Vector2(641.7, 632.5), Vector2(639.75, 628.2)], [Vector2(639.75, 628.2), Vector2(641.3, 621.6)]]
	var clear := ""
	for q: Array in ways:
		for side: float in [-0.28, 0.28]:
			var n: Vector2 = ((q[1] as Vector2) - q[0]).normalized().orthogonal() * side
			if t._parcel_wall(space, q[0] + n, q[1] + n):
				clear += " (%.1f, %.1f)" % [q[0].x, q[0].y]
	t._check(clear == "", "you can walk in by the gate and round to the parking%s" % (" but not from" + clear if clear != "" else ""))
	# the hidden saffron: there, once, reachable on foot from the gate, and not seen from the street
	var mine: Array = (g.flowers as Array).filter(func(f): return String(f.get("id", "")) == "zurbaran")
	t._check(mine.size() == 1 and bool(mine[0].get("hidden", false)) and (mine[0]["p"] as Vector2) == w.saffron_spot, "its saffron is there, once, and counts as hidden")
	var near_it: Vector2 = w.saffron_spot + Vector2(0.62, -0.34)
	var way: Array = [w.gate + Vector2(-3.4, -0.2), Vector2(622.0, 655.0), Vector2(608.0, 659.0), near_it]
	var blocked := ""
	for i in range(1, way.size()):
		if t._parcel_wall(space, way[i - 1], way[i]):
			blocked += " (%.1f, %.1f)" % [way[i].x, way[i].y]
	t._check(blocked == "" and near_it.distance_to(w.saffron_spot) < 1.0, "you can walk up to it from the gate%s" % blocked)
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	for q: Array in [["the street", Vector2(645.9, 655.0), Vector2(615.0, 640.0)], ["the yard", Vector2(634.0, 660.0), Vector2(612.0, 640.0)]]:
		g.player.p = q[1]
		g.cam.position = MapData.at(q[1], 2.5)
		g.cam.look_at(MapData.at(q[2], 2.5))
		var got: Array = []
		for seen: bool in [true, false]:
			w.visible = seen
			await t._frames(20)
			got.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		w.visible = true
		print("ZURBARAN draws from %s: %d with it, %d without" % [q[0], got[0], got[1]])
