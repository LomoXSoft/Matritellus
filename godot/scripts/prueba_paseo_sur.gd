extends RefCounted
## The far end of the Paseo del Cristo (paseo_sur.gd): python tools/run_tests.py paseosur
const S := preload("res://scripts/paseo_sur.gd")

func run(t, g) -> void:
	var parts: Array = g.world.paseo_sur
	t._check(parts.size() == 3, "the end of the Paseo del Cristo is built, in its three parts")
	if parts.size() < 3:
		return
	g.menu.close()
	await t._frames(6)
	# the sheds it leaves unpainted are still the map's: the same walls, the same roofs
	var walls := 0
	for list: Array in MapData.walls:
		for i in range(0, list.size(), 7):
			if S.hides(Vector4(list[i], list[i + 1], list[i + 2], list[i + 3])):
				walls += 1
	var roofs := 0
	for r: Array in MapData.roofs_flat:
		if S.hides_roof(r):
			roofs += 1
	t._check(walls == S.HIDDEN.size() and roofs == S.HIDDEN_ROOFS.size(), "the %d automatic walls and %d roofs it replaces are where the map has them (%d, %d)" % [S.HIDDEN.size(), S.HIDDEN_ROOFS.size(), walls, roofs])
	var draws := 0
	var laid := 0.0
	var near := INF
	var bad := ""
	var words := ""
	for p in parts:
		laid += p.paved
		for mi in p.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
		for l in p.find_children("*", "Label3D", true, false):
			words += " " + (l as Label3D).text
		for q: Vector2 in p.feet:
			var d: float = MapData.road_edge_dist(q)
			if d < near:
				near = d
				bad = "%s (%.0f, %.0f)" % [p.lado, q.x, q.y]
	t._check(near > 1.5, "nothing of it stands in the street nor on the strip people walk along (nearest %.2f m, %s)" % [near, bad])
	t._check(laid > 9000.0, "its ground is laid (%.0f m2)" % laid)
	t._check(draws < 300, "it is drawn with %d meshes" % draws)
	t._check(words.strip_edges() == "HIERROS Y FERRALLA", "its sign says the trade and no company (%s)" % words.strip_edges())
	# the trees: standing, off the asphalt, and not one inside another or in a wall
	var n := 0
	var tnear := INF
	var close := INF
	for p in parts:
		for q: Array in p.trees_put:
			var at := Vector2(q[0], q[1])
			n += 1
			tnear = minf(tnear, MapData.road_edge_dist(at))
			for o: Dictionary in g.world.tree_info:
				var od: float = (o["p"] as Vector2).distance_to(at)
				if od > 0.05:
					close = minf(close, od)
	t._check(n > 45 and tnear > 1.8, "%d trees, the nearest %.2f m off the asphalt" % [n, tnear])
	t._check(close > 2.4, "no tree stands in another (%.2f m)" % close)
	# what is solid stops you, and the pavement strips are free from one end to the other
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var w = parts[0]
	var stopped := 0
	var spots := [[60.0, 1.0], [76.5, 1.0], [82.0, 1.0], [95.0, 1.0], [120.0, 1.0], [133.0, 1.0], [160.0, 1.0], [215.0, 1.0],
		[84.0, -1.0], [95.0, -1.0], [103.0, -1.0], [111.0, -1.0], [119.7, -1.0], [126.0, -1.0], [160.0, -1.0], [190.0, -1.0], [215.0, -1.0]]
	var open := ""
	for q: Array in spots:
		if t._parcel_wall(space, w.spot(q[0], 5.0 * q[1]), w.spot(q[0], 14.0 * q[1])):
			stopped += 1
		else:
			open += " %.0f/%+.0f" % [q[0], q[1]]
	t._check(stopped == spots.size(), "its fronts, walls and gates are solid (%d of %d%s)" % [stopped, spots.size(), open])
	var blocked := ""
	for side: float in [-1.0, 1.0]:
		for i in 23:
			var a: Vector2 = w.spot(60.0 + i * 10.0, 4.65 * side)
			var b: Vector2 = w.spot(70.0 + i * 10.0, 4.65 * side)
			if t._parcel_wall(space, a, b):
				blocked += " %.0f/%+.0f" % [60.0 + i * 10.0, side]
	t._check(blocked == "", "you can walk along both sides of it, end to end%s" % blocked)
	# the ground is known to the feet
	var off := 0
	for q: Array in [[70.0, 5.0], [150.0, 5.0], [100.0, -5.0], [200.0, -5.0], [270.0, 5.0], [270.0, -5.0]]:
		if MapData._slab_clear(w.spot(q[0], q[1])) > 0.0:
			off += 1
	t._check(off == 0, "nobody's shoes sink in the laid ground (%d spots of 6 unknown)" % off)
	if DisplayServer.get_name() == "headless":
		return
	# (in a window: what it costs to draw, from the middle of the avenue at (349, 900), with it and without it)
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	for look: Array in [["south", 40.0], ["north", -40.0]]:
		var eye: Vector2 = w.spot(147.0, 0.0)
		var at: Vector2 = w.spot(147.0 + look[1], 0.0)
		g.player.p = eye
		g.cam.position = MapData.at(eye, 2.5)
		g.cam.look_at(MapData.at(at, 2.5))
		var got: Array = []
		for seen: bool in [true, false, true]:
			for p in parts:
				p.visible = seen
			await t._frames(20)
			got.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		print("PASEOSUR draws from (349, 900) looking %s: %d with it, %d without, %d with it again" % [look[0], got[0], got[1], got[2]])
