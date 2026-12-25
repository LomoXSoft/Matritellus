extends RefCounted
## The east side of the Calle del Suspiro (suspiro.gd): python tools/run_tests.py lote=suspiro
const S := preload("res://scripts/suspiro.gd")

func run(t, g) -> void:
	var q = g.world.suspiro
	t._check(q != null, "the Suspiro's side stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("SUSPIRO %.0f m2 laid, %d pieces, %d meshes, %d walls" % [q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.runs.size()])
	# every wall and shut gate stops whoever walks into it, both ways
	var bad := ""
	for r: Array in q.runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.15, 0.5, 0.85]:
			var m := a.lerp(b, k)
			if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) and t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(q.runs.size() >= 20 and bad == "", "%d walls and gates are solid%s" % [q.runs.size(), bad])
	# no gap along the fronts but the restaurant's gate
	var gaps := ""
	var open := 0
	var s := 0.3
	while s < 65.4:
		if not t._parcel_wall(space, S.pt(s, -0.9), S.pt(s, 1.1)):
			if s > S.GATE_IN[0] - 0.1 and s < S.GATE_IN[1] + 0.1:
				open += 1
			else:
				gaps += " %.1f" % s
		s += 0.25
	t._check(gaps == "", "the fronts are shut from end to end%s" % gaps)
	t._check(open >= 11, "the restaurant's gate is open, %.1f m" % (open * 0.25))
	# the walk in: from the street, through the garden, to the porch
	var way := [S.pt(52.0, -1.2), S.pt(52.0, 3.0), S.pt(52.0, 8.4)]
	bad = ""
	for i in range(1, way.size()):
		if t._parcel_wall(space, way[i - 1], way[i]):
			bad += " (%.0f, %.0f)" % [way[i].x, way[i].y]
	t._check(bad == "", "you walk in as far as the porch%s" % bad)
	# nothing stands on the asphalt, nor in the traffic's way
	bad = ""
	var n2 := 0
	for d: float in [-0.12, -0.2]:
		s = 0.5
		while s < 65.0:
			var at := S.pt(s, d)
			for sg in MapData.segs:
				if int(sg.road["k"]) == 0 and MapData.seg_point(sg, at).distance_to(at) < MapData.fitted_hw(sg) - 0.05:
					bad += " %.1f" % s
			s += 1.0
	t._check(bad == "", "the fronts keep off the asphalt%s" % bad)
	bad = ""
	var box := BoxShape3D.new()
	box.size = Vector3(1.95, 1.0, 2.2)
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = box
	cast.collision_mask = 1
	for e in MapData.segs:
		if String(e.road["n"]) != "Calle del Suspiro" or not Rect2(330, 300, 90, 110).has_point((e.a + e.b) * 0.5):
			continue
		for w in [[e.a, e.b, 1], [e.b, e.a, -1]]:
			if int(e.road.get("ow", 0)) * int(w[2]) < 0:
				continue
			var u: Vector2 = (w[0] as Vector2).direction_to(w[1])
			var side := Vector2(-u.y, u.x) * clampf(MapData.fitted_hw(e) * 0.3, 0.6, 1.25)
			var steps := ceili((w[0] as Vector2).distance_to(w[1]))
			for k in steps + 1:
				var p: Vector2 = (w[0] as Vector2).lerp(w[1], float(k) / steps) + side
				n2 += 1
				cast.transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)), MapData.at(p, 0.95))
				var found := space.intersect_shape(cast, 1)
				if not found.is_empty():
					bad += " (%.0f, %.0f) %s" % [p.x, p.y, found[0]["collider"].name]
	t._check(n2 > 80 and bad == "", "the traffic's lane is free, %d places%s" % [n2, bad.left(300)])
	# who strolls along the street keeps off the walls (as game.gd sets their line)
	bad = ""
	n2 = 0
	for e in MapData.segs:
		if String(e.road["n"]) != "Calle del Suspiro" or not Rect2(355, 320, 45, 66).has_point((e.a + e.b) * 0.5):
			continue
		var room: float = minf(float(MapData.clr[e.na]), float(MapData.clr[e.nb]))
		for sg: float in [-1.0, 1.0]:
			var off: float = clampf(MapData.fitted_hw(e) + 0.9, 0.9, maxf(0.9, room - 0.55)) * sg
			var line: Array = MapData.walk_line(e.a, e.b, off, minf(4.6, e.a.distance_to(e.b) * 0.3))
			for i in range(1, line.size()):
				n2 += 1
				if t._parcel_wall(space, line[i - 1], line[i]):
					bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [line[i - 1].x, line[i - 1].y, line[i].x, line[i].y]
	t._check(n2 >= 4 and bad == "", "%d stretches walked along the street meet no wall%s" % [n2, bad])
	bad = ""
	for p: Vector2 in q.feet:
		if not Geometry2D.is_point_in_polygon(p, PackedVector2Array(S.jardin())):
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "palms and lamps are inside the garden%s" % bad)
