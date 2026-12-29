extends RefCounted
## The Carretera de Villacañas, its north side (villacanas_norte.gd): python tools/run_tests.py lote=villacanas-norte
const S := preload("res://scripts/villacanas_norte.gd")

func run(t, g) -> void:
	var parts: Array = g.world.villacanas_norte
	t._check(parts.size() == S.PARTES_VN.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_VN.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	var dark := ""
	for q in parts:
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
		for key in q._mats:
			if key is String and q._mats[key] == null:
				dark += " " + key
		print("VILLACANAS %s: %.0f m2 laid, %d pieces, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.masts.size(), q.trees_put.size()])
	t._check(draws < 300 and dark == "", "it is drawn with %d meshes%s" % [draws, dark])
	# walls, gates and meshes stop you
	var bad := ""
	var walls := 0
	for q in parts:
		for r: Array in q.runs:
			walls += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			for k: float in [0.1, 0.35, 0.65, 0.9]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
					bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(walls >= 14 and bad == "", "%d walls and gates are solid%s" % [walls, bad])
	# nobody slips between two walls: along the whole front, but at the open gate
	bad = ""
	var s := 168.35
	while s < 269.0:
		if (s < S.PUERTA_VN[0] or s > S.PUERTA_VN[1] + 0.1) and not t._parcel_wall(space, S.vv(s, 11.9), S.vv(s, 14.4)):
			bad += " %.1f" % s
		s += 0.4
	t._check(bad == "", "the front has no slit%s" % bad)
	# the ways are open: both lanes, the pavement, the open gate, the dirt lane from the road to the Triunfo, each bay
	bad = ""
	var ways: Array = [[S.vv(160.0, 1.8), S.vv(282.0, 1.8)], [S.vv(160.0, -1.8), S.vv(282.0, -1.8)], range(169, 269, 9).map(func(k: int) -> Vector2: return S.vv(k, 12.1)),
		[S.vv(225.0, 11.5), S.vv(225.0, 20.0)], [S.vv(277.0, 1.8), S.CARRIL_VN[0], S.CARRIL_VN[1], S.CARRIL_VN[2], S.CARRIL_VN[3]]]
	for q in parts:
		for h: float in S.HUECOS_VN[q.parte]:
			ways.append([S.vv(h, 2.0), S.vv(h, 10.3)])
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)" % [w[i].x, w[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# feet, wheels and what is seen agree
	bad = ""
	for q: Array in [[S.vv(172.0, 6.0), S.ALTO_VN], [S.vv(198.0, 8.0), S.ALTO_VN], [S.vv(240.0, 5.5), S.ALTO_VN], [S.vv(277.0, 8.0), S.ALTO_VN], [S.vv(277.0, 11.2), S.ALTO_VN], [S.vv(185.0, 11.9), S.ACERA_VN],
			[S.vv(245.0, 11.9), S.ACERA_VN], [S.vv(267.5, 10.0), S.ACERA_VN], [S.CARRIL_VN[1], 0.02], [S.CARRIL_VN[2], 0.02]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(q[0], 0.9), MapData.at(q[0], -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(q[0])) if not hit.is_empty() else -9.0
		print("VILLACANAS suelo (%.1f, %.1f) pies %.3f choque %.3f" % [q[0].x, q[0].y, up, solid_up])
		if absf(up - float(q[1])) > 0.03 or absf(solid_up + MapData._up(q[0]) - float(q[1])) > 0.03:
			bad += " (%.0f, %.0f) %.2f %.2f" % [q[0].x, q[0].y, up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# nothing stands in the road, in a crossing nor in another tree
	for o: Dictionary in g.world.tree_info:
		var r: Vector2 = o["p"] - S.vv(0.0)
		var at := Vector2(r.dot(S.vv(1.0) - S.vv(0.0)), r.dot(S.vv(0.0, 1.0) - S.vv(0.0)))
		if at.x > 165.0 and at.x < 285.0 and at.y > 0.0 and at.y < 16.0:
			print("VILLACANAS arbol a %.1f m, %.1f fuera, (%.2f, %.2f) %s" % [at.x, at.y, o["p"].x, o["p"].y, o.get("k", "?")])
	bad = ""
	var spots: Array = []
	for q in parts:
		for p: Vector2 in q.feet:
			spots.append([p, 0.35, "post"])
		for e: Array in q.trees_put:
			spots.append([Vector2(e[0], e[1]), 0.6, "tree"])
			var stands := false
			for o: Dictionary in g.world.tree_info:
				var far: float = (o["p"] as Vector2).distance_to(Vector2(e[0], e[1]))
				if far < 0.05:
					stands = not o["down"]
				elif far < 2.4 and not o["down"]:
					bad += " two trees (%.0f, %.0f)" % [e[0], e[1]]
			if not stands:
				bad += " taken away (%.0f, %.0f)" % [e[0], e[1]]
		for i in q.bays():
			for kind: String in ["z15", "julietta", "panda"]:
				var b: Array = q.bay(i, kind)
				var f := Vector2(sin(b[1]), cos(b[1]))
				var hl: float = float(q.CarS.SPECS[kind]["len"]) / 2.0
				for k: float in [-1.0, 0.0, 1.0]:
					for w: float in [-0.93, 0.93]:
						spots.append([(b[0] as Vector2) + f * hl * k + f.orthogonal() * w, 0.12, "car %d %s" % [i, kind]])
	for e: Array in spots:
		var clear: float = MapData.road_edge_dist(e[0])
		if clear < float(e[1]):
			bad += " %s in the road (%.1f, %.1f) %.2f" % [e[2], e[0].x, e[0].y, clear]
		if String(e[2]).begins_with("car"):
			var top := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(e[0], 5.0), MapData.at(e[0], 0.6), 1))
			if not top.is_empty() and not (top["collider"] is RigidBody3D or top["collider"] is CharacterBody3D):
				bad += " %s in a wall (%.1f, %.1f)" % [e[2], e[0].x, e[0].y]
	var signs = g.world.senales_urbanas if "senales_urbanas" in g.world else null
	if signs != null and signs.layout is Array:
		for z in signs.layout:
			if z.count > 0 and (z.centre as Vector2).distance_to(S.vv(225.0)) < 70.0:
				print("VILLACANAS paso (%.1f, %.1f)" % [z.centre.x, z.centre.y])
				for e: Array in spots:
					if (z.centre as Vector2).distance_to(e[0]) < 5.0:
						bad += " %s by a crossing (%.1f, %.1f)" % [e[2], e[0].x, e[0].y]
	t._check(bad == "", "cars, trees and posts stand clear of the road and the walls%s" % bad)
	for q in parts:
		if q.has_cars():
			q.settle_cars(g)
			print("VILLACANAS coches %s: %d de %d" % [q.parte, q.parked.size(), q.wanted(float(g.clock))])
