extends RefCounted
## The way out to the north, west side (tembleque_norte.gd): python tools/run_tests.py lote=tembleque-norte
const S := preload("res://scripts/tembleque_norte.gd")

func _hit(space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2) -> bool:
	return not space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(a, 0.6), MapData.at(b, 0.6), 1)).is_empty()

func run(t, g) -> void:
	var parts: Array = g.world.tembleque_norte
	t._check(parts.size() == S.PARTES_TB.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_TB.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var meshes := 0
	for q in parts:
		var n: int = q.find_children("*", "MeshInstance3D", true, false).size()
		meshes += n
		print("TEMBLEQUE %s: %.0f m2 laid, %d pieces, %d meshes, %d trees" % [q.parte, q.paved, q.pieces, n, q.trees_put.size()])
	t._check(meshes <= 300, "%d meshes in all" % meshes)
	var walls := 0
	for m in MapData.walls:
		for i in range(0, m.size() - 6, 7):
			if S.quita_tb(Vector4(m[i], m[i + 1], m[i + 2], m[i + 3])):
				walls += 1
	var roofs := MapData.roofs_flat.filter(func(r): return S.quita_techo_tb(r)).size() + MapData.roofs_gable.filter(func(r): return S.quita_aguas_tb(r)).size()
	t._check(walls == 49 and roofs == 10, "the automatic blocks it stands for are where the map has them (%d walls, %d roofs)" % [walls, roofs])
	var bad := ""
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
				if MapData.road_edge_dist(m) < 0.4:
					bad += " on the road (%.1f, %.1f)" % [m.x, m.y]
	t._check(n_walls >= 60 and bad == "", "%d walls and gates are solid and off the road%s" % [n_walls, bad.left(300)])
	bad = ""
	var trees := 0
	for q in parts:
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.4:
				bad += " pole (%.1f, %.1f)" % [p.x, p.y]
			for o in parts:
				for w: Vector2 in o.ways_in:
					if w.distance_to(p) < 1.3:
						bad += " pole in a gate (%.1f, %.1f)" % [p.x, p.y]
		for tr: Array in q.trees_put:
			trees += 1
			var p := Vector2(tr[0], tr[1])
			for o in parts:
				for r: Array in o.runs:
					if Geometry2D.get_closest_point_to_segment(p, r[0], r[1]).distance_to(p) < 0.3:
						bad += " tree in a wall (%.1f, %.1f)" % [p.x, p.y]
			for ring in MapData.outlines:
				if Geometry2D.is_point_in_polygon(p, ring):
					bad += " tree in a house (%.1f, %.1f)" % [p.x, p.y]
	t._check(trees >= 14 and bad == "", "%d trees and the poles, each with its room%s" % [trees, bad.left(300)])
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
	t._check(ways >= 14 and bad == "", "the ways in are open (%d)%s" % [ways, bad.left(300)])
	# the pavement can be walked from end to end, and the lane driven, round the back to the track of the north
	bad = ""
	var s := -9.0
	while s < 160.0:
		var p := S.pt(s, S.canto(s) - 0.6 if s < 130.0 else S.filo(s) - 0.6)
		cast.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 0.9)
		for hit: Dictionary in space.intersect_shape(cast, 1):
			bad += " pavement %.0f:%s" % [s, hit["collider"].name]
		s += 1.0
	ball.radius = 1.3
	var lane: Array = [S.pt(21.4, 3.0), S.pt(20.4, -5.0)] + S.CALLEJA_TB
	for i in range(1, lane.size()):
		var n := ceili((lane[i - 1] as Vector2).distance_to(lane[i]))
		for k in n:
			var p: Vector2 = (lane[i - 1] as Vector2).lerp(lane[i], float(k) / n)
			cast.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 1.75)
			for hit: Dictionary in space.intersect_shape(cast, 1):
				bad += " lane (%.0f, %.0f):%s" % [p.x, p.y, hit["collider"].name]
	t._check(bad == "", "the pavement and the lane are clear%s" % bad.left(400))
	var said := 0
	for q in parts:
		said += q.find_children("*", "Label3D", true, false).size()
	t._check(said == 0, "no board says anything")
