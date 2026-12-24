extends RefCounted
## The walls of the Camino Hondo (camino_hondo.gd): python tools/run_tests.py caminohondo
const S := preload("res://scripts/camino_hondo.gd")

func run(t, g) -> void:
	var w = g.world.camino_hondo
	t._check(w != null, "the walls of the Camino Hondo stand")
	if w == null:
		return
	g.menu.close()
	await t._frames(6)
	print("CAMINO HONDO %d walls, %d lamps, %d poles, %.0f m2 laid, %d pieces" % [w.runs.size(), w.masts.size(), w.poles.size(), w.paved, w.pieces])
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var bad := ""
	for r: Array in w.runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.06, 0.3, 0.5, 0.7, 0.94]:
			var m := a.lerp(b, k)
			if not t._parcel_wall(space, m + n * 1.2, m - n * 1.2):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
			if MapData.road_edge_dist(m) < 1.2:
				bad += " in the street (%.0f, %.0f)" % [m.x, m.y]
	t._check(w.runs.size() >= 14 and bad == "", "its %d walls and gates are solid and leave the pavement free%s" % [w.runs.size(), bad])
	# the yard is shut all round: from its middle no ray gets out
	bad = ""
	var c := Vector2(396.0, -372.0)
	for i in 72:
		var d := Vector2.from_angle(i * TAU / 72.0)
		var from := MapData.at(c + d * 8.0, 1.0)
		var hit := false
		for k in range(1, 60):
			var p := c + d * (8.0 + k)
			var q := c + d * (9.0 + k)
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 0.9), MapData.at(q, 0.9))).is_empty():
				hit = true
				break
		if not hit:
			bad += " %d" % (i * 5)
	t._check(bad == "", "the yard has no gap in its walls%s" % bad)
	# the lane, both its pavements and the track stay open to walk
	bad = ""
	for q: Array in w.lane:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		if a.x > 415.0 or b.x < 330.0:
			continue
		var n := (b - a).normalized().orthogonal()
		for off: float in [0.0, float(q[2]) + 0.6, -float(q[2]) - 0.6]:
			if t._parcel_wall(space, a + n * off, b + n * off):
				bad += " (%.0f, %.0f) %+.1f" % [a.x, a.y, off]
	for i in range(1, S.TRACK.size()):
		if t._parcel_wall(space, S.TRACK[i - 1], S.TRACK[i]):
			bad += " track %d" % i
	t._check(bad == "", "the lane, its pavements and the track are clear%s" % bad)
	bad = ""
	for m: Node3D in w.masts:
		var p := Vector2(m.position.x, m.position.z)
		var tip: Vector3 = m.to_global(Vector3(0, 6.7, 1.25))
		if MapData.road_edge_dist(p) < 0.8 or MapData.road_edge_dist(Vector2(tip.x, tip.z)) >= MapData.road_edge_dist(p):
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(w.masts.size() >= 2 and bad == "", "%d lamps lean over the lane%s" % [w.masts.size(), bad])
	bad = ""
	for p: Vector2 in S.POLES:
		if MapData.road_edge_dist(p) < 1.5:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
		for i in range(1, S.TRACK.size()):
			if Geometry2D.get_closest_point_to_segment(p, S.TRACK[i - 1], S.TRACK[i]).distance_to(p) < 2.3:
				bad += " on the track (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "its poles are off the road and the track%s" % bad)
	# the sheds you can walk up to are solid just where they are seen (the solids are the map's: world.gd, _block_faces)
	bad = ""
	for e: Array in S.SHED_FRONTS:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var n: Vector2 = (b - a).normalized().orthogonal() * 0.35
		for k: float in [0.05, 0.25, 0.5, 0.75, 0.95]:
			var m := a.lerp(b, k)
			if not t._parcel_wall(space, m + n, m - n):
				bad += " (%.1f, %.1f)" % [m.x, m.y]
	t._check(bad == "", "its sheds are solid where they are seen%s" % bad)
	var hid := 0
	for k in MapData.walls.size():
		var row = MapData.walls[k]
		for i in range(0, row.size() - 6, 7):
			if S.hides(Vector4(row[i], row[i + 1], row[i + 2], row[i + 3])):
				hid += 1
	t._check(hid == S.HIDDEN.size(), "the %d automatic walls it stands for are left unpainted (%d)" % [S.HIDDEN.size(), hid])
	t._check(preload("res://scripts/casas_calles.gd").HOUSES["cho_30"] == ["obra"], "the old hut is not drawn twice")
	var draws := 0
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
	t._check(draws < 120, "it is drawn with %d meshes" % draws)
	if DisplayServer.get_name() == "headless":
		return
	# what it costs to draw, from the road and from its two ends, with it and without it
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(379, -353), Vector2(398, -330)], [Vector2(334, -401), Vector2(358, -380)], [Vector2(406, -320.3), Vector2(385, -341)]]:
		cam.global_position = MapData.at(v[0], 2.4)
		cam.look_at(MapData.at(v[1], 2.4))
		var n: Array = []
		for on: bool in [true, false]:
			w.visible = on
			await t._frames(12)
			n.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		w.visible = true
		print("CAMINO HONDO draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
