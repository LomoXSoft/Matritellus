extends RefCounted
var g_
## Ortega y Gasset by the old road (ortega.gd): python tools/run_tests.py lote=ortega-gasset
const S := preload("res://scripts/ortega.gd")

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
	var list: Array = g.world.ortega
	t._check(list.size() == S.PARTES_OG.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_OG.size():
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
	print("ORTEGA%s" % line)
	t._check(total < 150, "it is drawn with %d meshes:%s" % [total, line])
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
				if MapData.road_edge_dist(m) < 1.2:
					bad += " on the road (%.1f, %.1f) %.2f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(n_runs >= 20 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# no way through all along: the fence, the gate, the walls behind the Triunfo's stores with the stores between, the north
	bad = ""
	for l: Array in [[S.VS[1], S.VS[0]], [S.VS[2], S.VS[1]], [S.VS[3], S.VS[2]], S.PUERTA_G, S.ESTE, S.TRI, [S.DENTRO[0][0], S.DENTRO[0][1]], [S.DENTRO[1][0], S.DENTRO[1][1]], [S.DENTRO[2][0], S.DENTRO[2][1]], S.DENTRO[3], [S.VN[0], S.VN[1]], [S.VN[1], S.VN[2]], [S.VN[2], S.VN[3]], S.OESTE, S.NOROESTE]:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		var out := (b - a).normalized().orthogonal()
		var s := 0.1
		while s < a.distance_to(b) - 0.05:
			var m := a + (b - a).normalized() * s
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + out * 0.9, 1.3), MapData.at(m - out * 0.9, 1.3), 1)).is_empty():
				bad += " (%.1f, %.1f)" % [m.x, m.y]
			s += 0.25
	t._check(bad == "", "the fences and the walls are shut from end to end%s" % bad.left(300))
	# the joints: each wall reaches the corner it ends at, and none lies on a store's own face
	bad = ""
	var corners := {}
	for h: Dictionary in MapData.houses:
		if String(h["id"]) in ["tri_e151", "tri_47", "tri_45", "oyg_eu153"]:
			for pc: Dictionary in h["pieces"]:
				var ring: Array = pc["ring"]
				for i in range(0, ring.size(), 2):
					corners[Vector2(ring[i], ring[i + 1])] = h["id"]
	for p: Vector2 in [S.TRI[0], S.DENTRO[0][1], S.DENTRO[1][0], S.DENTRO[1][1], S.DENTRO[2][0], S.DENTRO[2][1], S.DENTRO[3][0]]:
		var near := INF
		for c: Vector2 in corners:
			near = minf(near, c.distance_to(p))
		if near > 0.12:
			bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, near]
	t._check(corners.size() >= 20 and bad == "", "the walls end at the stores' corners%s" % bad)
	# ways: both lanes of the street and of the Triunfo, both pavements, into the yard by the open gate and round it, the lorries' ground
	bad = ""
	var ways: Array = []
	for d: float in [-1.9, 1.9]:
		ways.append([S.og(118.0, d), S.og(0.5, d), Vector2(331.5, -921.2) + Vector2(0.54, 0.84) * d, S.A3 + Vector2(0.5717, 0.8205) * d])
	ways.append([S.og(110.0, 4.6), S.og(2.0, 4.6)])
	ways.append([S.og(84.0, -5.9), S.og(81.0, -5.9)])
	ways.append([S.og(77.0, -5.9), S.og(55.0, -5.9)])
	ways.append([S.og(50.0, -5.9), S.og(28.0, -5.9)])
	ways.append([Vector2(306.5, -901.5), Vector2(313.0, -896.0), Vector2(347.0, -893.0), Vector2(368.0, -914.0), Vector2(392.0, -926.0), Vector2(430.0, -954.0), Vector2(438.0, -965.0)])
	ways.append([Vector2(456.5, -1000.0), Vector2(445.0, -1000.0), Vector2(420.0, -1001.5), Vector2(385.0, -990.0), Vector2(362.0, -975.0)])
	ways.append([Vector2(456.6, -967.5), Vector2(452.8, -962.4), Vector2(449.6, -959.6)])
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# the lamps: off the asphalt, no other lamp by them (the hermitage's is plain geometry: its foot, cristobal.gd)
	bad = ""
	var lamps: Array[Vector2] = []
	var other: Array[Vector2] = [Vector2(429.23, -981.43) + Vector2(0.8875, -0.461) * 6.6 + Vector2(0.461, 0.8875) * 1.6]
	for l: Vector3 in g.world.lamp_spots:
		other.append(Vector2(l.x, l.z))
	for p: Vector2 in S.faroles("campa"):
		lamps.append(p)
	for l: Dictionary in g.world.lamp_bodies:
		var at := Vector2(l["body"].global_position.x, l["body"].global_position.z)
		var mine := false
		for p: Vector2 in lamps:
			mine = mine or at.distance_to(p) < 0.3
		if not mine:
			other.append(at)
	for p: Vector2 in lamps:
		if MapData.road_edge_dist(p) < 0.3:
			bad += " road (%.1f, %.1f)" % [p.x, p.y]
		for o: Vector2 in other:
			if o.distance_to(p) < 9.0:
				bad += " lamp by (%.1f, %.1f)" % [p.x, p.y]
	t._check(lamps.size() == 5 and bad == "", "%d lamps, each in its place%s" % [lamps.size(), bad])
	# the trees: none on the asphalt nor in a wall
	bad = ""
	var n_trees := 0
	for q in list:
		for e: Array in q.trees_put:
			n_trees += 1
			var p := Vector2(e[0], e[1])
			if MapData.road_edge_dist(p) < 1.0:
				bad += " road (%.1f, %.1f)" % [p.x, p.y]
			for k in list:
				for r: Array in k.runs:
					if _cerca(r, p) < 0.6:
						bad += " wall (%.1f, %.1f)" % [p.x, p.y]
	t._check(n_trees >= 18 and bad == "", "%d trees%s" % [n_trees, bad])
