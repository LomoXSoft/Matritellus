extends RefCounted
## San Rafael by Fray Petronilo Cobo (san_rafael.gd): python tools/run_tests.py lote=san-rafael
const S := preload("res://scripts/san_rafael.gd")

## what stands in the way from a to b, a metre up, a wall or a lamp behind a car too. A car on the road is followed for
## up to 20 s: driving on it is only traffic; one that does not move is told with its speed and what it touches
func _corta(t, space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2) -> String:
	var y: float = maxf(MapData.height(a), MapData.height(b)) + 1.0
	var skip: Array[RID] = []
	for i in 12:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y))
		ray.exclude = skip
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			return ""
		var c = hit["collider"]
		var what := "%s %s at (%.1f, %.1f)" % [c.get_class(), c.name, hit["position"].x, hit["position"].z]
		if not (c is VehicleBody3D or c is CharacterBody3D):
			return what
		skip.append(hit["rid"])
		var from: Vector3 = c.global_position
		var gone := false
		for k in 40:
			await t._frames(30)
			if not is_instance_valid(c) or c.global_position.distance_to(from) > 2.0:
				gone = true
				print("  (passing by: %s, gone in %d frames)" % [what, (k + 1) * 30])
				break
		if not gone:
			var near := ""
			var ball := SphereShape3D.new()
			ball.radius = 3.2
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = ball
			q.transform = Transform3D(Basis(), c.global_position + Vector3.UP * 3.6)
			q.exclude = [hit["rid"]]
			for o in space.intersect_shape(q, 8):
				near += " %s:%s" % [o["collider"].get_class(), o["collider"].name]
			return "%s standing still, speed %.2f, by it:%s" % [what, c.linear_velocity.length() if c is VehicleBody3D else 0.0, near]
	return "more than a dozen cars"

func run(t, g) -> void:
	# Taking this node and shifting two metres used to leave a parked
	# Panda across two of the test rays. Exercise both parking passes.
	var crossing: Vector2 = S.EJES[3][1]
	t._check(not g._ambient_parking_clear(crossing) and not g._ambient_parking_clear(crossing + Vector2(1.5, 2.8)), "random parking keeps the Clavel crossing clear")
	t._check(not g._ambient_parking_clear(S.EJES[4][0]), "no parked car blocks the narrow Clavel bend")
	t._check(not g._ambient_parking_clear(S.EJES[6][0]), "random parking leaves both lanes by the east bend clear")
	var list: Array = g.world.san_rafael
	t._check(list.size() == S.PARTES_SR.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_SR.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var total := 0
	var line := ""
	for q in list:
		var draws := 0
		var tris := 0
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
			tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
		total += draws
		line += " %s %d/%d" % [q.parte, draws, tris]
	print("SANRAFAEL%s" % line)
	t._check(total < 120, "it is drawn with %d meshes:%s" % [total, line])
	# every wall: solid; the long ones clear of the asphalt, the short ones in line with the houses
	var bad := ""
	var n_runs := 0
	for q in list:
		for r: Array in q.runs:
			n_runs += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			var short := false
			for l: Array in [S.SUR, S.ROJA, S.VERDE, S.CLAVEL]:
				for end: Vector2 in r:                # (the side walls of the garage end on that line)
					short = short or Geometry2D.get_closest_point_to_segment(end, l[0], l[1]).distance_to(end) < 0.3
			for k: float in [0.08, 0.5, 0.92]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.8), MapData.at(m - n, 0.8), 1)).is_empty():
					bad += " open (%.1f, %.1f)" % [m.x, m.y]
				if MapData.road_edge_dist(m) < (-0.75 if short else 1.0):
					bad += " on the road (%.1f, %.1f) %.2f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(n_runs >= 20 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# nobody gets into the plots: all the way round, no way through at a person's height
	bad = ""
	for ring: Array in [[S.PL[1], S.PL[0]], [S.PL[2], S.PL[1]], [S.PL[3], S.PL[2]], [S.HUECO[0], S.HUECO[1]], S.SUR, S.ROJA, S.VERDE, [S.OE[0], S.OE[1]], [S.OE[1], S.OE[2]], S.CLAVEL]:
		var a: Vector2 = ring[0]
		var b: Vector2 = ring[1]
		var out := (b - a).normalized().orthogonal()
		var s := 0.15
		while s < a.distance_to(b) - 0.1:
			var m := a + (b - a).normalized() * s
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + out * 1.2, 1.2), MapData.at(m - out * 1.2, 1.2), 1)).is_empty():
				bad += " (%.1f, %.1f)" % [m.x, m.y]
			s += 0.3
	t._check(bad == "", "the plots are shut all round%s" % bad.left(300))
	# the streets are driven, the pavement round the plot is walked
	bad = ""
	var ways: Array = []
	for d: float in [-1.9, 1.9]:
		for e: Array in S.EJES:
			var u: Vector2 = ((e[1] as Vector2) - e[0]).normalized().orthogonal()
			ways.append([(e[0] as Vector2) + u * d, (e[1] as Vector2) + u * d])
	ways.append([S.fuera([S.PL[1], S.PL[0]], 36.0, 0.55), S.fuera([S.PL[1], S.PL[0]], 3.2, 0.55)])
	ways.append([S.fuera([S.PL[2], S.PL[1]], 0.0, 0.6), S.fuera([S.PL[2], S.PL[1]], 33.5, 0.6)])
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# lamps and the sign: off the asphalt, no other lamp by them
	bad = ""
	var n_feet := 0
	var lamps: Array[Vector2] = []
	for q in list:
		for p: Vector2 in S.faroles(q.parte):
			lamps.append(p)
			if MapData.road_edge_dist(p) < 0.0:
				bad += " road (%.1f, %.1f)" % [p.x, p.y]
			for l: Vector3 in g.world.lamp_spots:
				if Vector2(l.x, l.z).distance_to(p) < 9.0:
					bad += " lamp by (%.1f, %.1f)" % [p.x, p.y]
			for l: Dictionary in g.world.lamp_bodies:
				var at := Vector2(l["body"].global_position.x, l["body"].global_position.z)
				if at.distance_to(p) > 0.3 and at.distance_to(p) < 9.0:
					bad += " lamp by (%.1f, %.1f)" % [p.x, p.y]
		for p: Vector2 in q.feet:
			n_feet += 1
			if MapData.road_edge_dist(p) < 0.2:
				bad += " sign on the road (%.1f, %.1f)" % [p.x, p.y]
	t._check(lamps.size() == 4 and n_feet >= 1 and bad == "", "%d lamps and %d feet, each in its place%s" % [lamps.size(), n_feet, bad])
	# the bins
	var bins := 0
	for e: Array in g.world.extra_props:
		if e[0] == "container" and (e[1] as Vector2).distance_to(Vector2(624.0, -82.0)) < 14.0:
			bins += 1
	t._check(bins == 4, "%d bins and the igloo on the Clavel" % bins)
