extends RefCounted
## The yards along the road to the hermitage (corrales.gd): python tools/run_tests.py lote=corrales
const S := preload("res://scripts/corrales.gd")

## something solid between the two, 0.35 m over the ground (the walls of rough stone are 0.45 and 0.8 m tall)
func _hit(space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2) -> bool:
	return not space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(a, 0.35), MapData.at(b, 0.35), 1)).is_empty()

func run(t, g) -> void:
	var parts: Array = g.world.corrales
	t._check(parts.size() == S.PARTES_O.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_O.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var meshes := 0
	for q in parts:
		var n: int = q.find_children("*", "MeshInstance3D", true, false).size()
		meshes += n
		print("CORRALES %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, n, q.masts.size(), q.trees_put.size()])
	t._check(meshes <= 300, "%d meshes in all" % meshes)
	# the map still has the blocks it leaves unpainted
	var walls := 0
	for m in MapData.walls:
		for i in range(0, m.size() - 6, 7):
			if S.quita_o(Vector4(m[i], m[i + 1], m[i + 2], m[i + 3])):
				walls += 1
	var roofs := MapData.roofs_flat.filter(func(r): return S.quita_techo_o(r)).size() + MapData.roofs_gable.filter(func(r): return S.quita_aguas_o(r)).size()
	t._check(walls == 48 and roofs == 11, "the automatic blocks it stands for are where the map has them (%d walls, %d roofs)" % [walls, roofs])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				for k: float in [0.0, 0.5]:
					var p := poly[i].lerp(poly[(i + 1) % poly.size()], k)
					if MapData.road_edge_dist(p) < -0.01 and p.distance_to(Vector2(-687.0, 1091.0)) > 14.0 and p.distance_to(Vector2(-692.0, 900.0)) > 9.0:
						bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the road%s" % bad.left(300))
	bad = ""
	var n_walls := 0
	for q in parts:
		for r: Array in q.runs:
			n_walls += 1
			var a: Vector2 = r[0]
			var b: Vector2 = r[1]
			var n: Vector2 = (b - a).normalized().orthogonal()
			for k: float in [0.1, 0.35, 0.65, 0.9]:
				var m := a.lerp(b, k)
				if a.distance_to(b) > 0.5 and not (_hit(space, m + n, m - n) or _hit(space, m - n, m + n)):
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
				if MapData.road_edge_dist(m) < 0.8:
					bad += " on the road (%.1f, %.1f)" % [m.x, m.y]
	t._check(n_walls >= 60 and bad == "", "%d walls and gates are solid and off the road%s" % [n_walls, bad.left(300)])
	bad = ""
	for q in parts:
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.4:
				bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "no lamp stands on the road%s" % bad)
	# the trees: off the asphalt, out of the gates, none in a wall
	bad = ""
	var trees := 0
	for q in parts:
		for tr: Array in q.trees_put:
			trees += 1
			var p := Vector2(tr[0], tr[1])
			if MapData.road_edge_dist(p) < 1.2:
				bad += " by the road (%.1f, %.1f)" % [p.x, p.y]
			for o in parts:
				for w: Vector2 in o.ways_in:
					if w.distance_to(p) < 1.4:
						bad += " in a gate (%.1f, %.1f)" % [p.x, p.y]
				for r: Array in o.runs:
					if Geometry2D.get_closest_point_to_segment(p, r[0], r[1]).distance_to(p) < 0.3:
						bad += " in a wall (%.1f, %.1f)" % [p.x, p.y]
	t._check(trees >= 50 and bad == "", "%d trees, each with its room%s" % [trees, bad.left(300)])
	# the ways in are open ground; both verges can be walked from end to end beside the walls
	var cast := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	cast.shape = ball
	cast.collision_mask = 1 | 8
	bad = ""
	var ways := 0
	for q in parts:
		for p: Vector2 in q.ways_in:
			ways += 1
			cast.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 0.9)
			for hit: Dictionary in space.intersect_shape(cast, 2):
				bad += " (%.0f, %.0f):%s" % [p.x, p.y, hit["collider"].name]
	t._check(ways >= 13 and bad == "", "the ways in are open (%d)%s" % [ways, bad.left(300)])
	bad = ""
	for side: int in [-1, 1]:
		var z := 908.0 if side < 0 else 965.0
		while z < (1184.0 if side < 0 else 1080.0):
			cast.transform = Transform3D(Basis(), MapData.at(Vector2(S.borde(z, side) + 0.7 * side, z)) + Vector3.UP * 0.9)
			for hit: Dictionary in space.intersect_shape(cast, 1):
				bad += " (%d, %.0f):%s" % [side, z, hit["collider"].name]
			z += 1.0
	t._check(bad == "", "both edges of the road can be walked%s" % bad.left(300))
	bad = ""
	for p: Vector2 in [Vector2(-683.7, 887.1), Vector2(-694.3, 1085.3)]:
		for z in preload("res://scripts/pasos_cebra.gd").new().crossings:
			if z.centre.distance_to(p) < 12.0:
				bad += " (%.0f, %.0f)" % [z.centre.x, z.centre.y]
	t._check(bad == "", "no white bars where the dirt tracks meet the road%s" % bad)
	var said := 0
	for q in parts:
		said += q.find_children("*", "Label3D", true, false).size()
	t._check(said == 0, "no board says anything")
