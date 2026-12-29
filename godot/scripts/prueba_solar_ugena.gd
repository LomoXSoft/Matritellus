extends RefCounted
## The empty plot of Tembleque and Ugena (solar_ugena.gd): python tools/run_tests.py lote=solar-ugena
const S := preload("res://scripts/solar_ugena.gd")

func run(t, g) -> void:
	var q = g.world.solar_ugena
	t._check(q != null, "it stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	var tris := 0
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
		tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
	print("SOLAR %d pieces, %d meshes, %d triangles, bank %.2f m" % [q.pieces, draws, tris, q.cumbre])
	t._check(draws < 40, "it is drawn with %d meshes" % draws)
	t._check(q.cumbre > 0.7 and q.cumbre < 1.0, "the bank is %.2f m high" % q.cumbre)
	var steep := 0.0
	for tr: Array in q.lomo:
		var up: Vector3 = ((tr[1] as Vector3) - tr[0]).cross((tr[2] as Vector3) - tr[0]).normalized()
		steep = maxf(steep, rad_to_deg(acos(minf(1.0, absf(up.y)))))
	t._check(steep < 43.0, "it is climbed on foot: %.0f degrees at its steepest" % steep)
	# feet, wheels and what is seen agree, all over the bank and the pavement
	var bad := ""
	var n := 0
	for tr: Array in q.lomo:
		var m: Vector3 = (tr[0] + tr[1] + tr[2]) / 3.0
		var p := Vector2(m.x, m.z)
		if m.y - MapData.height(p) < 0.03:
			continue
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(m + Vector3.UP * 0.25, m - Vector3.UP * 0.6))
		n += 1
		if absf(MapData.foot(p) - m.y) > 0.03 or hit.is_empty() or absf(hit["position"].y - m.y) > 0.03:
			bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(n > 100 and bad == "", "%d faces of the bank are stepped on where they are seen%s" % [n, bad])
	bad = ""
	for s: float in [6.0, 14.6, 22.0, 33.5]:
		for d: float in [3.6, 4.75]:
			var p: Vector2 = S.te(s, d)
			if absf(MapData.foot(p) - MapData.height(p) - q.ALZA) > 0.03:
				bad += " %.1f, %.2f: %.3f" % [s, d, MapData.foot(p) - MapData.height(p)]
	t._check(bad == "", "the pavement of Tembleque is stepped on where it is seen%s" % bad)
	# nothing on the asphalt, nothing in anything, the implements inside the plot
	bad = ""
	for p: Vector2 in q.postes:
		if MapData.road_edge_dist(p) < 0.3:
			bad += " post on the road (%.1f, %.1f)" % [p.x, p.y]
	var ring := PackedVector2Array(S.solar())
	for i in q.stock.size():
		var a: Array = q.stock[i]
		if not Geometry2D.is_point_in_polygon(a[0], ring):
			bad += " out (%.1f, %.1f)" % [a[0].x, a[0].y]
		for j in i:
			var b: Array = q.stock[j]
			if (a[0] as Vector2).distance_to(b[0]) < float(a[1]) + float(b[1]):
				bad += " together (%.1f, %.1f)" % [a[0].x, a[0].y]
	t._check(q.stock.size() == S.APEROS.size() + S.MATAS_S.size() and q.postes.size() == 3 and bad == "", "what is left there has its place%s" % bad)
	# it is still crossed from street to street, and walked along both
	bad = ""
	for w: Array in [[S.te(24.0, 4.7), S.te(24.0, 9.0), S.ug(24.0, 14.0), S.ug(24.0, 4.6)], [S.te(5.0, 4.9), S.te(12.0, 5.0), S.te(33.0, 5.0)], [S.ug(10.0, 4.4), S.ug(48.0, 4.4)]]:
		for i in range(1, w.size()):
			var a: Vector2 = w[i - 1]
			var b: Vector2 = w[i]
			var steps := maxi(1, ceili(a.distance_to(b) / 2.0))
			for k in steps:
				var p := a.lerp(b, float(k) / steps)
				var r := a.lerp(b, float(k + 1) / steps)
				if not space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, MapData.foot(p) + 0.9, p.y), Vector3(r.x, MapData.foot(r) + 0.9, r.y))).is_empty():
					bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "it is walked across and along%s" % bad)
