extends RefCounted
## The north of the Avenida de la Constitución (avenida_norte.gd): python tools/run_tests.py avenidanorte
const S := preload("res://scripts/avenida_norte.gd")

func run(t, g) -> void:
	var w = g.world.avenida_norte
	t._check(w != null, "the north of the avenue is dressed")
	if w == null:
		return
	g.menu.close()
	await t._frames(6)
	print("AVENIDA NORTE %d trees put, %d left out, %d shrubs, %d lamps, %.0f m2 of earth" % [w.trees_put.size(), w.skipped, w.shrubs.size(), w.masts.size(), w.paved])
	t._check(w.trees_put.size() + w.skipped == S.TREES.size() and w.trees_put.size() >= 38, "%d of its %d trees are planted" % [w.trees_put.size(), S.TREES.size()])
	t._check(w.shrubs.size() >= 25 and w.masts.size() >= 8, "%d oleanders and %d lamps" % [w.shrubs.size(), w.masts.size()])
	# nothing in the street, nor in a wall, nor two trees in one place
	var bad := ""
	for o: Array in w.trees_put:
		var p := Vector2(o[0], o[1])
		var same := 0
		for i: Dictionary in g.world.tree_info:
			if (i["p"] as Vector2).distance_to(p) < 3.0:
				same += 1
		if same != 1 or MapData.road_edge_dist(p) < 0.9 or S.clear_of_walls(p) < 0.7:
			bad += " (%.0f, %.0f) x%d" % [p.x, p.y, same]
	t._check(bad == "", "each tree stands alone, off the asphalt and off the walls%s" % bad)
	bad = ""
	for p: Vector2 in w.shrubs:
		if MapData.road_edge_dist(p) < 1.2 or S.clear_of_walls(p) < 1.0:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	for m: Node3D in w.masts:
		var p := Vector2(m.position.x, m.position.z)
		if MapData.road_edge_dist(p) < 0.8 or S.clear_of_walls(p) < 0.7:
			bad += " lamp (%.0f, %.0f)" % [p.x, p.y]
		for i: Dictionary in g.world.tree_info:
			if (i["p"] as Vector2).distance_to(p) < 1.4:
				bad += " lamp in a tree (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "no shrub nor lamp in the street, in a wall or in a tree%s" % bad)
	bad = ""
	for p: Vector2 in w.hedge:
		if MapData.road_edge_dist(p) < 0.45:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(w.hedge.size() >= 6 and bad == "", "the hedge of the median is there and off the asphalt (%d bushes)%s" % [w.hedge.size(), bad])
	# the lamps' arms reach over the street
	bad = ""
	for m: Node3D in w.masts:
		var tip: Vector3 = m.to_global(Vector3(0, 7.9, 1.75))
		if MapData.road_edge_dist(Vector2(tip.x, tip.z)) >= MapData.road_edge_dist(Vector2(m.position.x, m.position.z)):
			bad += " (%.0f, %.0f)" % [m.position.x, m.position.z]
	t._check(bad == "", "the lamps lean over the street%s" % bad)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	bad = ""
	for i in range(1, S.LOT.size()):
		var a: Vector2 = S.LOT[i - 1]
		var b: Vector2 = S.LOT[i]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.1, 0.5, 0.9]:
			var m := a.lerp(b, k)
			if not t._parcel_wall(space, m + n * 1.2, m - n * 1.2):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
			if MapData.road_edge_dist(m) < 0.75:
				bad += " in the street (%.0f, %.0f)" % [m.x, m.y]
	t._check(bad == "", "the empty lot's wall is solid and off the asphalt%s" % bad)
	var draws := 0
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
	t._check(draws < 120, "it is drawn with %d meshes, trees apart" % draws)
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	for q: Array in [["the south", Vector2(28, -885), Vector2(37.8, -913.4)], ["the north", Vector2(190, -1329), Vector2(200.3, -1357.2)]]:
		g.player.p = q[1]
		g.cam.position = MapData.at(q[1], 2.5)
		g.cam.look_at(MapData.at(q[2], 4.0))
		var got: Array = []
		for seen: bool in [true, false]:
			w.visible = seen
			await t._frames(20)
			got.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		w.visible = true
		print("AVENIDA NORTE draws from %s: %d with it, %d without (trees in both)" % [q[0], got[0], got[1]])
