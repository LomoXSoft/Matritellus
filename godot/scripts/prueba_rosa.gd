extends RefCounted
## The passage of the Calle de la Rosa and its lane (rosa.gd): python tools/run_tests.py lote=rosa
const S := preload("res://scripts/rosa.gd")

func run(t, g) -> void:
	var q = g.world.rosa
	t._check(q != null, "the passage of the Rosa stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("ROSA %.0f m2 laid, %d pieces, %d meshes, %d walls, lamps %s" % [q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.runs.size(), str(q.alumbran)])
	# every wall and front stops whoever walks into it, both ways
	var bad := ""
	for r: Array in q.runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n: Vector2 = (b - a).normalized().orthogonal()
		for k: float in [0.15, 0.5, 0.85]:
			var m := a.lerp(b, k)
			if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) and t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
				bad += " (%.1f, %.1f)" % [m.x, m.y]
	for r: Array in q.frentes + [S.CASA_ROSA, [S.ANEJO[0], S.ANEJO[1]], [S.ANEJO[1], S.ANEJO[2]], [S.ANEJO[2], S.ANEJO[3]]]:      # (whole buildings: from outside)
		var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
		for k: float in [0.15, 0.5, 0.85]:
			var m := (r[0] as Vector2).lerp(r[1], k)
			if not t._parcel_wall(space, m - n * 1.2, m + n * 1.2):
				bad += " (%.1f, %.1f)" % [m.x, m.y]
	t._check(q.runs.size() >= 14 and bad == "", "%d walls and fronts are solid%s" % [q.runs.size(), bad])
	# on foot from the Calle de la Rosa to the Calle del Santo: a body as wide as a person, all the way
	var way := [Vector2(-363.0, -122.6), Vector2(-361.4, -120.4), Vector2(-359.9, -118.0), Vector2(-359.0, -114.6), Vector2(-360.2, -112.7), Vector2(-359.5, -107.0), Vector2(-358.0, -99.0), Vector2(-351.0, -90.9), Vector2(-342.0, -84.6), Vector2(-338.0, -81.2)]
	var ball := CapsuleShape3D.new()
	ball.radius = 0.35
	ball.height = 1.5
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = ball
	cast.collision_mask = 1 | 8
	bad = _along(space, cast, way, 1.05)
	t._check(bad == "", "you walk from the Rosa to the Calle del Santo%s" % bad.left(300))
	# the hidden saffron: once, in the lane, behind its pots, and near enough to be taken from where one can stand
	var fl: Array = g.flowers.filter(func(f): return String(f.get("id", "")) == "rosa")
	var near := INF
	if fl.size() == 1:
		for k in 48:
			for d: float in [0.5, 0.7, 0.9, 1.1, 1.25]:
				var p: Vector2 = q.saffron_spot + Vector2.from_angle(TAU * k / 48.0) * d
				cast.transform = Transform3D(Basis(), MapData.at(p, 1.05))
				if d < near and Geometry2D.is_point_in_polygon(p, PackedVector2Array(S.callejon())) and space.intersect_shape(cast, 1).is_empty():
					near = d
	t._check(fl.size() == 1 and bool(fl[0].get("hidden", false)) and is_instance_valid(fl[0]["node"]) and near < 1.26, "one hidden saffron in the lane, taken from %.2f m" % near)
	# the garden, the terrace's yard and the two side yards are shut: straight in from the way, a wall is met
	bad = ""
	for l: Array in [[Vector2(-360.2, -119.0), Vector2(-355.8, -118.0)], [Vector2(-358.6, -109.0), Vector2(-354.0, -110.5)], [Vector2(-359.9, -115.5), Vector2(-363.4, -115.2)],
			[Vector2(-391.2, -133.2), Vector2(-390.0, -138.5)], [Vector2(-395.6, -127.8), Vector2(-396.4, -122.0)], [Vector2(-360.6, -97.0), Vector2(-364.0, -91.5)]]:
		if not t._parcel_wall(space, l[0], l[1]):
			bad += " (%.0f, %.0f)" % [l[1].x, l[1].y]
	t._check(bad == "", "the garden, the yards and the lane's end are shut%s" % bad)
	# a car gets into the lane from the Calle del Santo, but not on to the passage
	var box := BoxShape3D.new()
	box.size = Vector3(1.9, 1.0, 2.0)
	cast.shape = box
	cast.collision_mask = 1
	bad = _along(space, cast, [Vector2(-338.0, -81.2), Vector2(-342.0, -84.6), Vector2(-351.0, -90.9), Vector2(-357.5, -97.5)], 1.0)
	t._check(bad == "", "a car can get into the lane%s" % bad.left(300))
	t._check(_along(space, cast, [Vector2(-362.6, -121.9), Vector2(-360.0, -118.4)], 1.0) != "", "and the bollards keep it out of the passage")
	# the traffic of the Rosa keeps its lane
	bad = ""
	var n2 := 0
	for e in MapData.segs:
		if String(e.road["n"]) != "Calle de la Rosa de Santa María":
			continue
		for w in [[e.a, e.b, 1], [e.b, e.a, -1]]:
			if int(e.road.get("ow", 0)) * int(w[2]) < 0:
				continue
			var u: Vector2 = (w[0] as Vector2).direction_to(w[1])
			var side := Vector2(-u.y, u.x) * clampf(MapData.fitted_hw(e) * 0.3, 0.6, 1.25)
			n2 += 1
			bad += _along(space, cast, [(w[0] as Vector2) + side, (w[1] as Vector2) + side], 1.0)
	t._check(n2 > 3 and bad == "", "the traffic's lane is free, %d stretches%s" % [n2, bad.left(300)])
	# who strolls along the Rosa meets no wall of these
	bad = ""
	n2 = 0
	for e in MapData.segs:
		if String(e.road["n"]) != "Calle de la Rosa de Santa María" or not Rect2(-404, -150, 60, 32).has_point((e.a + e.b) * 0.5):      # (by these walls; further north the street is other places')
			continue
		var room: float = minf(float(MapData.clr[e.na]), float(MapData.clr[e.nb]))
		for sg: float in [-1.0, 1.0]:
			var off: float = clampf(MapData.fitted_hw(e) + 0.9, 0.9, maxf(0.9, room - 0.55)) * sg
			var line: Array = MapData.walk_line(e.a, e.b, off, minf(4.6, e.a.distance_to(e.b) * 0.3))
			for i in range(1, line.size()):
				n2 += 1
				if t._parcel_wall(space, line[i - 1], line[i]):
					bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [line[i - 1].x, line[i - 1].y, line[i].x, line[i].y]
	t._check(n2 >= 4 and bad == "", "%d stretches walked along the street meet no wall%s" % [n2, bad.left(300)])
	# nothing stands on the asphalt, and the lamps are there
	bad = ""
	for p: Vector2 in q.feet:
		for sg in MapData.segs:
			if int(sg.road["k"]) == 0 and MapData.seg_point(sg, p).distance_to(p) < MapData.fitted_hw(sg) + 0.1:
				bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "bollards and lamps keep off the asphalt%s" % bad)
	t._check(q.alumbran.size() == S.LUCES.size(), "%d lamps with a hooked arm" % q.alumbran.size())

## a shape carried along a way, every 25 cm: where it meets something
func _along(space: PhysicsDirectSpaceState3D, cast: PhysicsShapeQueryParameters3D, way: Array, up: float) -> String:
	var bad := ""
	for i in range(1, way.size()):
		var a: Vector2 = way[i - 1]
		var b: Vector2 = way[i]
		var u := a.direction_to(b)
		var steps := ceili(a.distance_to(b) / 0.25)
		for k in steps + 1:
			var p := a.lerp(b, float(k) / steps)
			cast.transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)), MapData.at(p, up))
			var found := space.intersect_shape(cast, 1)
			if not found.is_empty():
				bad += " (%.1f, %.1f) %s" % [p.x, p.y, found[0]["collider"].name]
	return bad
