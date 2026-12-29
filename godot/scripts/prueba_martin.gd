extends RefCounted
var g_
## The Avenida de Martín Descalzo and the Calle de Camilo José Cela (martin.gd): python tools/run_tests.py lote=martin-descalzo
const S := preload("res://scripts/martin.gd")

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
	var list: Array = g.world.martin
	t._check(list.size() == S.PARTES_MD.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_MD.size():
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
	print("MARTIN%s" % line)
	t._check(total < 220, "it is drawn with %d meshes:%s" % [total, line])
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
	t._check(n_runs >= 15 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# shut from end to end, gates and all
	bad = ""
	for l: Array in [S.TAPIA_P, S.BLOQUES_MD, S.CELA_S, S.CELA_M, S.CELA_N, S.SUR, S.TAPIA_V, S.TAPIA_F, S.TAPIA_M, S.TAPIA_29]:
		for i in l.size() - 1:
			var a: Vector2 = l[i]
			var b: Vector2 = l[i + 1]
			var o := (b - a).normalized().orthogonal()
			var s := 0.2
			while s < a.distance_to(b) - 0.15:
				var m := a + (b - a).normalized() * s
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + o * 0.9, 0.7), MapData.at(m - o * 0.9, 0.7), 1)).is_empty():
					bad += " (%.1f, %.1f)" % [m.x, m.y]
				s += 0.3
	t._check(bad == "", "the walls are shut from end to end%s" % bad.left(400))
	# ways: across the park from one street to the other, the pavements, the open plot, both dirt lanes
	bad = ""
	var ways: Array = [
		[Vector2(286.6, -1003.3), Vector2(288.0, -1002.3), Vector2(291.0, -999.9), Vector2(296.4, -997.0), Vector2(294.3, -989.6), Vector2(301.0, -985.6), Vector2(306.5, -982.4), Vector2(313.5, -981.2), Vector2(316.6, -978.4), Vector2(318.3, -977.4)],
		[Vector2(301.74, -1026.39), Vector2(328.71, -1061.15)], [Vector2(313.0, -1030.0), Vector2(340.0, -1015.0)],
		[Vector2(320.4, -961.6), Vector2(291.3, -903.4)], [Vector2(313.8, -969.3), Vector2(283.0, -907.6)],
		S.VILLA + S.MORA.slice(1)]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# the park: its lamps light, its benches can be sat on, nothing planted on the ring of paving
	var setas := 0
	for p: Vector2 in S.SETAS:
		for e: Dictionary in g.world.lamp_bodies:
			if Vector2(e["body"].global_position.x, e["body"].global_position.z).distance_to(p) < 0.2:
				setas += 1
				break
	t._check(setas == S.SETAS.size(), "%d lamps in the park" % setas)
	bad = ""
	for q: Array in S.BANCOS:
		if (load("res://scripts/asientos.gd").near((q[0] as Vector2) + (q[1] as Vector2).normalized() * 0.7, g) as Dictionary).is_empty():
			bad += " %s" % q[0]
	t._check(bad == "", "its %d benches can be sat on%s" % [S.BANCOS.size(), bad])
	bad = ""
	var ring := PackedVector2Array(S.PASEO)
	for q: Array in S.MATAS_P + S.CIPRESES_MD:
		if Geometry2D.is_point_in_polygon(Vector2(q[0], q[1]), ring):
			bad += " (%.1f, %.1f)" % [q[0], q[1]]
	t._check(bad == "", "the bushes keep to their beds%s" % bad)
	# no lamp in a gate, the trees off the asphalt, the walls and each other
	bad = ""
	for k: Array in S.PORTADAS:
		for i in 7:
			var m: Vector2 = (k[0][0] as Vector2).move_toward(k[0][1], lerpf(k[1], k[2], i / 6.0))
			for e: Dictionary in g.world.lamp_bodies:
				if Vector2(e["body"].global_position.x, e["body"].global_position.z).distance_to(m) < 1.1:
					bad += " gate (%.1f, %.1f)" % [m.x, m.y]
					break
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
	t._check(n_trees >= 16 and bad == "", "%d trees, and the gates clear%s" % [n_trees, bad])
