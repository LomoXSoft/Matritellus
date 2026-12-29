extends RefCounted
var g_
## The yard of the silos and its neighbours (silos.gd): python tools/run_tests.py lote=patio-silos
const S := preload("res://scripts/silos.gd")

func _cerca(l: Array, p: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, l[0], l[1]).distance_to(p)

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
		if c is VehicleBody3D and g_.cars.has(c) and not c.running:      # (one the game leaves parked by the kerb, game.gd _park_near)
			print("  (parked by the kerb: %s)" % what)
			continue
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
			for e: Dictionary in g_.traffic.list:
				if e["car"] == c:
					near += " [traffic: wait %.1f stuck %.1f tries %s dbg %s a %s b %s]" % [float(e.get("wait", 0.0)), float(e.get("stuck", 0.0)), e.get("tries", 0), e.get("dbg", []), e.get("a"), e.get("b")]
			return "%s standing still, speed %.2f, by it:%s" % [what, c.linear_velocity.length() if c is VehicleBody3D else 0.0, near]
	return "more than a dozen cars"

func run(t, g) -> void:
	g_ = g
	var list: Array = g.world.silos
	t._check(list.size() == S.PARTES_SI.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_SI.size():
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
	print("SILOS%s" % line)
	t._check(total < 200, "it is drawn with %d meshes:%s" % [total, line])
	# the map's own faces: just those of the two outlines, none of the neighbours'
	var out_walls := 0
	var bad := ""
	var mine: Array = []
	for poly in MapData.outlines:
		for p: Vector2 in poly:
			if p.distance_to(Vector2(55.29, -1092.22)) < 0.05 or p.distance_to(Vector2(68.27, -1033.78)) < 0.05:
				mine.append(poly)
	for w in MapData.walls:
		for i in range(0, w.size() - 6, 7):
			var a := Vector2(w[i], w[i + 1])
			var b := Vector2(w[i + 2], w[i + 3])
			var near := false
			for poly in mine:
				var d0 := INF
				var d1 := INF
				for k in poly.size():
					d0 = minf(d0, _cerca([poly[k], poly[(k + 1) % poly.size()]], a))
					d1 = minf(d1, _cerca([poly[k], poly[(k + 1) % poly.size()]], b))
				near = near or (d0 < 0.35 and d1 < 0.35)
			var gone: bool = S.quita_si(Vector4(a.x, a.y, b.x, b.y))
			out_walls += int(gone)
			if gone != near:
				bad += " %s (%.1f, %.1f)" % ["gone" if gone else "left", a.x, a.y]
	var roofs := 0
	for r in MapData.roofs_flat:
		roofs += int(S.quita_techo_si(r))
	for r in MapData.roofs_gable:
		roofs += int(S.quita_aguas_si(r))
	t._check(mine.size() == 2 and out_walls == 26 and roofs == 9 and bad == "", "%d plain walls and %d plain roofs of the map left out%s" % [out_walls, roofs, bad.left(300)])
	# every wall solid and clear of the asphalt
	bad = ""
	var n_runs := 0
	for q in list:
		for r: Array in q.runs:
			n_runs += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			for k: float in [0.06, 0.35, 0.65, 0.94]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.8), MapData.at(m - n, 0.8), 1)).is_empty():
					bad += " open (%.1f, %.1f)" % [m.x, m.y]
				if MapData.road_edge_dist(m) < 1.2:
					bad += " on the road (%.1f, %.1f) %.2f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(n_runs >= 18 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# shut from end to end but for the yard's open gate
	bad = ""
	for l: Array in [[S.si(S.CASA_S[0], S.CASA_W), S.si(S.CASA_S[1], S.CASA_W)], [S.si(S.CASA_S[1], S.CARA), S.si(S.PUERTA_P[0], S.CARA)], [S.si(S.PUERTA_P[1], S.CARA), S.si(S.FIN_OX, S.CARA)],
			[S.muro(S.FIN_OX), S.muro(60.0)], [S.muro(60.0), S.muro(S.PUERTA_N[0])], [S.muro(S.PUERTA_N[0]), S.muro(S.PUERTA_N[1])], [S.muro(S.PUERTA_N[1]), S.muro(S.NORTE_S)], S.LINDE, [S.si(S.CAMPO_E[0], S.CAMPO_W), S.si(S.CAMPO_E[1], S.CAMPO_W)]]:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		var o := (b - a).normalized().orthogonal()
		var s := 0.15
		while s < a.distance_to(b) - 0.1:
			var m := a + (b - a).normalized() * s
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + o * 0.9, 0.7), MapData.at(m - o * 0.9, 0.7), 1)).is_empty():
				bad += " (%.1f, %.1f)" % [m.x, m.y]
			s += 0.3
	t._check(bad == "", "the walls and the fences are shut from end to end%s" % bad.left(300))
	# ways: both lanes, the east pavement, into the yard by its open gate and round it, up to the two shut gates
	bad = ""
	var mid: float = (S.HUECO_P[0] + S.HUECO_P[1]) / 2.0
	var ways: Array = [
		[S.si(-66.0, 2.2), S.si(60.0, 2.2), S.si(200.0, 2.2)], [S.si(-66.0, -2.2), S.si(60.0, -2.2), S.si(200.0, -2.2)],
		[S.si(mid, 3.0), S.si(mid, 14.0), Vector2(76.0, -1080.0), Vector2(77.0, -1088.0), Vector2(68.5, -1086.0), Vector2(68.5, -1068.0), Vector2(63.5, -1058.0), S.si(-30.0, 14.0), S.si(mid, 14.0)],
		[S.si(mid - 1.8, 5.0), S.si(mid - 1.8, 12.0)], [S.si(mid + 1.8, 5.0), S.si(mid + 1.8, 12.0)],
		[S.si(130.0, 3.0), S.si(130.0, 10.9)], [S.si(-49.9, 5.0), S.si(-49.9, 10.2)], [S.si(-57.5, 5.0), S.si(-57.5, 10.2)],
		[S.si(-60.0, -9.0), S.si(28.0, -9.0)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# nothing of the avenue's planted before a gate, no lamp in one
	bad = ""
	var av = g.world.find_child("AvenidaNorte", false, false)
	var near_shrubs := 0
	if av != null:
		for p: Vector2 in av.shrubs:
			near_shrubs += int(p.distance_to(S.si(40.0)) < 110.0)
			if S.paso_si(p):
				bad += " oleander (%.1f, %.1f)" % [p.x, p.y]
	for l: Dictionary in g.world.lamp_bodies:
		var p := Vector2(l["body"].global_position.x, l["body"].global_position.z)
		for q: Array in [S.HUECO_P, S.PUERTA_N]:
			for k in 9:
				if p.distance_to(S.si(lerpf(q[0], q[1], k / 8.0), 6.5)) < 1.6:
					bad += " lamp (%.1f, %.1f)" % [p.x, p.y]
					break
	t._check(av != null and near_shrubs >= 6 and bad == "", "the gates are clear of oleanders and lamps (%d oleanders along the walls)%s" % [near_shrubs, bad])
	# the trees: none on the asphalt nor in a wall, none on another
	bad = ""
	var n_trees := 0
	for q in list:
		for e: Array in q.trees_put:
			n_trees += 1
			var p := Vector2(e[0], e[1])
			if MapData.road_edge_dist(p) < 1.0:
				bad += " road (%.1f, %.1f)" % [p.x, p.y]
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 2.0)
			if twins > 1:
				bad += " twin (%.1f, %.1f)" % [p.x, p.y]
			for k in list:
				for r: Array in k.runs:
					if _cerca(r, p) < 0.6:
						bad += " wall (%.1f, %.1f)" % [p.x, p.y]
	t._check(n_trees >= 6 and bad == "", "%d trees%s" % [n_trees, bad])
