extends RefCounted
var g_
## The Calle de Dulcinea del Toboso (dulcinea.gd): python tools/run_tests.py lote=dulcinea
const S := preload("res://scripts/dulcinea.gd")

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
			return "%s standing still, speed %.2f, by it:%s" % [what, c.linear_velocity.length() if c is VehicleBody3D else 0.0, near]
	return "more than a dozen cars"

func run(t, g) -> void:
	g_ = g
	var list: Array = g.world.dulcinea
	t._check(list.size() == S.PARTES_DU.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_DU.size():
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
	print("DULCINEA%s" % line)
	t._check(total < 220, "it is drawn with %d meshes:%s" % [total, line])
	# the map's own faces: just those of the low store, none of its neighbours'
	var out_walls := 0
	for w in MapData.walls:
		for i in range(0, w.size() - 6, 7):
			out_walls += int(S.quita_du(Vector4(w[i], w[i + 1], w[i + 2], w[i + 3])))
	var roofs := 0
	for r in MapData.roofs_flat:
		roofs += int(S.quita_techo_du(r))
	t._check(out_walls == S.CARAS_DU.size() and roofs == S.TECHOS_DU.size(), "%d plain walls and %d plain roofs of the map left out" % [out_walls, roofs])
	# every wall solid and clear of the asphalt
	var bad := ""
	var n_runs := 0
	for q in list:
		for r: Array in q.runs:
			n_runs += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			for k: float in [0.06, 0.35, 0.65, 0.94]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.8), MapData.at(m - n, 0.8), 1)).is_empty():
					bad += " open (%.1f, %.1f)" % [m.x, m.y]
				if MapData.road_edge_dist(m) < 0.05:
					bad += " on the road (%.1f, %.1f) %.2f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(n_runs >= 26 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# shut from end to end, gates and all, from one house's corner to the next's
	bad = ""
	for l: Array in [[S.T1B, S.T1A_S], [S.T1A_N, S.T3B], [S.T122, S.PANEL[0]], [S.PANEL[0], S.PANEL[1]], [S.T4, S.CERCADO_DU[0]], [S.CERCADO_DU[0], S.CERCADO_DU[1]], [S.CERCADO_DU[1], S.CERCADO_DU[2]],
			[S.MOL, S.CORRAL[0]], [S.CORRAL[0], S.CORRAL[1]], [S.T18, S.T16], [S.OBRADOR[0], S.OBRADOR[1]], [S.OBRADOR[1], S.OBRADOR[2]], [S.OBRADOR[2], S.OBRADOR[3]], [S.OBRADOR[3], S.OBRADOR[4]], [S.OBRADOR[4], S.OBRADOR[5]],
			[S.OBRADOR[5], S.OBRADOR_N[0]], [S.CREMA[0], S.CREMA[1]], [S.CREMA[2], S.CREMA[0]], S.ALAMBRE]:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		var o := (b - a).normalized().orthogonal()
		var s := 0.2
		while s < a.distance_to(b) - 0.15:
			var m := a + (b - a).normalized() * s
			# (both ways: a ray that starts inside a solid block does not see it)
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + o * 0.9, 0.7), MapData.at(m - o * 0.9, 0.7), 1)).is_empty() and space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m - o * 0.9, 0.7), MapData.at(m + o * 0.9, 0.7), 1)).is_empty():
				bad += " (%.1f, %.1f)" % [m.x, m.y]
			s += 0.3
	t._check(bad == "", "the walls are shut from end to end%s" % bad.left(400))
	# ways: both lanes of the street, the race's lane behind the houses, the fork, the open plots, up to the shut gates
	bad = ""
	var ways: Array = [
		[S.du(-8.0, 1.8), S.du(90.0, 1.8), S.du(182.0, 1.8)], [S.du(-8.0, -1.8), S.du(90.0, -1.8), S.du(182.0, -1.8)],
		[S.du(2.0, 0.0), Vector2(-327.0, -651.0), Vector2(-339.1, -675.6), Vector2(-332.0, -721.0), Vector2(-325.6, -762.5), Vector2(-307.8, -787.4), Vector2(-292.0, -800.5)],
		[Vector2(-278.6, -812.0), Vector2(-295.2, -821.0), Vector2(-317.0, -843.0)], [Vector2(-278.0, -817.0), Vector2(-274.5, -847.0)], [Vector2(-276.0, -814.5), Vector2(-246.8, -808.8), Vector2(-226.0, -809.6)],
		[S.du(-4.0, -4.6), S.du(19.2, -4.6)], [S.du(47.2, -4.6), S.du(66.8, -4.6)], [S.du(132.0, 4.6), S.du(175.0, 4.6)],
		[S.du(53.5, -3.0), S.du(53.5, -18.0)], [S.du(150.0, 3.0), S.du(150.0, 24.0), Vector2(-330.0, -776.0)], [Vector2(-277.8, -614.0), Vector2(-277.4, -636.0)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# no lamp stands in a gate
	bad = ""
	var gates := 0
	for l: Array in [[S.T4, S.CERCADO_DU[0], 20.35, 22.8], [S.MOL, S.CORRAL[0], 68.8, 71.6], [S.T122, S.PANEL[0], 126.9, 130.75], [S.T18, S.T16, 159.75, 162.4]]:
		gates += 1
		for k in 7:
			var m: Vector2 = S.corte(l[0], l[1], lerpf(l[2], l[3], k / 6.0))
			for e: Dictionary in g.world.lamp_bodies:
				if Vector2(e["body"].global_position.x, e["body"].global_position.z).distance_to(m) < 1.1:
					bad += " (%.1f, %.1f)" % [m.x, m.y]
					break
	t._check(bad == "", "the %d gates on the street are clear of lamps%s" % [gates, bad])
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
	t._check(n_trees >= 11 and bad == "", "%d trees%s" % [n_trees, bad])
