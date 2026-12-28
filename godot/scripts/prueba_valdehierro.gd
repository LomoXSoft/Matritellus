extends RefCounted
## The road to the hermitage and the bypass (valdehierro.gd): python tools/run_tests.py lote=valdehierro
const S := preload("res://scripts/valdehierro.gd")

func run(t, g) -> void:
	var q = g.world.valdehierro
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
	var mm: int = q.find_children("*", "MultiMeshInstance3D", true, false).size()
	print("VALDEHIERRO %d meshes, %d triangles, %d lots of grass, rails %s" % [draws, tris, mm, str(q.rails)])
	t._check(draws + mm < 60, "it is drawn with %d meshes and %d lots of grass" % [draws, mm])
	# the crossing is where the map has it, and both lines lie on the map's roads
	var bad := ""
	for l: Array in [S.EJE_V, S.VARIANTE]:
		for i in l.size() - 1:
			var m: Vector2 = (l[i] as Vector2).lerp(l[i + 1], 0.5)
			if MapData.road_edge_dist(m) > -3.0:
				bad += " (%.0f, %.0f) %.1f" % [m.x, m.y, MapData.road_edge_dist(m)]
	t._check(bad == "" and S.s_cruce() > 0.0, "drawn along the map's own roads%s" % bad)
	# the rails are solid, along all their length, and stop before the bypass
	bad = ""
	for r: Array in q.rails:
		if float(r[1]) - float(r[0]) < 60.0:
			bad += " short %s" % str(r)
		var s: float = float(r[0]) + 1.0
		while s < float(r[1]) - 1.0:
			var off: float = r[2]
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(S.rc(s, off - signf(off) * 0.8), 0.5), MapData.at(S.rc(s, off + signf(off) * 0.8), 0.5), 1)).is_empty():
				bad += " %.0f" % s
			s += 9.0
	t._check(q.rails.size() == 4 and bad == "", "four rails, solid%s" % bad)
	# one drives along both roads and walks along their edges, over the crossing and in and out of the tracks and the field
	bad = ""
	var ways: Array = []
	for off: float in [0.0, -2.0, 2.0, 4.85, -4.85]:
		ways.append(S.linea(S.EJE_V, 4.0, 390.0, off))
	var c: float = S.s_cruce()
	for off: float in [0.0, -3.0, 3.0, 6.1, -6.1]:
		ways.append(S.linea(S.VARIANTE, c - 80.0, c + 80.0, off))
	ways.append(S.linea(S.VEREDA, 0.0, S.largo(S.VEREDA) - 1.0, 0.0))
	var gate: Vector2 = (S.VERJA[2] as Vector2).lerp(S.VERJA[3], 0.5)
	var along: Vector2 = ((S.VERJA[3] as Vector2) - (S.VERJA[2] as Vector2)).normalized()
	ways.append(PackedVector2Array([gate + along.orthogonal() * 2.5, gate - along.orthogonal() * 2.5]))
	for w: PackedVector2Array in ways:
		for i in range(1, w.size()):
			var n := maxi(1, ceili(w[i - 1].distance_to(w[i]) / 5.0))
			for k in n:
				var a: Vector2 = w[i - 1].lerp(w[i], float(k) / n)
				var b: Vector2 = w[i - 1].lerp(w[i], float(k + 1) / n)
				if t._parcel_wall(space, a, b):
					bad += " (%.0f, %.0f)" % [a.x, a.y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# no floor changes: the feet stay on the ground
	bad = ""
	for p: Vector2 in [S.rc(20.0, 4.7), S.rc(90.0, -4.7), S.rc(385.0, 5.0), S.rc(110.0, 6.2)]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 1.5), MapData.at(p, -1.0), 1))
		if hit.is_empty() or absf(hit["position"].y - MapData.height(p)) > 0.03 or absf(MapData.foot(p) - MapData.height(p)) > 0.03:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "one stands on the same ground as before%s" % bad)
	# no zebra crossing out here
	bad = ""
	for z in g.world.pasos.crossings if g.world.pasos != null else preload("res://scripts/pasos_cebra.gd").new().crossings:
		if z.count > 0 and S.a_la(S.EJE_V, z.centre) < 8.0 and not S.en_corrales(z.centre):
			bad += " (%.0f, %.0f)" % [z.centre.x, z.centre.y]
	t._check(bad == "", "no zebra crossings on the country road%s" % bad)
	# the trees stand, off the roads, the tracks, the rails and the others
	bad = ""
	for e: Array in q.trees_put:
		var p := Vector2(e[0], e[1])
		var stands := false
		for o: Dictionary in g.world.tree_info:
			var far: float = (o["p"] as Vector2).distance_to(p)
			if far < 0.05:
				stands = not o["down"]
			elif far < 2.5 and not o["down"]:
				bad += " another by (%.1f, %.1f)" % [p.x, p.y]
		if not stands:
			bad += " taken away (%.0f, %.0f)" % [p.x, p.y]
		var edge: float = MapData.road_edge_dist(p)
		if (edge < 0.35 and not (edge > -0.35 and MapData.road_hit.road["k"] == 1)) or S.a_la(S.VEREDA, p) < 2.0:
			bad += " on a way (%.1f, %.1f) %.2f" % [p.x, p.y, edge]
	t._check(bad == "" and q.trees_put.size() == S.ARBOLES.size(), "%d trees stand clear%s" % [q.trees_put.size(), bad])
