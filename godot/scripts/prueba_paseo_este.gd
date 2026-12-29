extends RefCounted
## The Paseo del Cristo, its east side (paseo_este.gd): python tools/run_tests.py lote=paseo-este
const S := preload("res://scripts/paseo_este.gd")

func run(t, g) -> void:
	var parts: Array = g.world.paseo_este
	t._check(parts.size() == S.PARTES_PE.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_PE.size():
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
		print("PASEO %s: %.0f m2 laid, %d pieces, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.masts.size(), q.trees_put.size()])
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
	t._check(walls >= 10 and bad == "", "%d walls and gates are solid%s" % [walls, bad])
	# nobody slips between the fronts: from the low house to the side street, and from there to the brick building
	bad = ""
	for span: Array in [[-25.0, 24.4], [44.7, 83.9]]:
		var s: float = span[0]
		while s < float(span[1]):
			if not t._parcel_wall(space, S.pp(s, 10.6), S.pp(s, 16.0)):
				bad += " %.1f" % s
			s += 0.4
	t._check(bad == "", "the fronts have no slit%s" % bad)
	# the ways are open: both lanes, the pavements, the side street, each bay
	bad = ""
	var ways: Array = [[S.pp(-30.0, 1.8), S.pp(95.0, 1.8)], [S.pp(12.0, -1.8), S.pp(95.0, -1.8)], [S.pp(29.0, 0.0), S.pp(29.4, 40.0)],
		[S.pp(-25.0, 10.9), S.pp(-19.0, 10.9), S.pp(5.0, 10.9), S.pp(24.8, 10.95)], [S.pp(45.0, 10.0), S.pp(83.8, 10.0)]]
	for q in parts:
		for h: float in S.HUECOS_PE[q.parte]:
			ways.append([S.pp(h, 2.0), S.pp(h, 6.0 if q.parte == "solar_pe" else 8.3)])
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.1f, %.1f)" % [w[i].x, w[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# feet, wheels and what is seen agree
	bad = ""
	for q: Array in [[-20.0, 6.5], [-20.0, 10.6], [-8.0, 7.0], [2.0, 10.4], [7.0, 7.5], [13.0, 8.0], [18.5, 7.6], [20.0, 10.8], [50.0, 5.8], [60.0, 8.2], [70.0, 10.2], [80.0, 5.8]]:
		var p: Vector2 = S.pp(q[0], q[1])
		var up: float = MapData.foot(p) - MapData.height(p)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 0.9), MapData.at(p, -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(p)) if not hit.is_empty() else -9.0
		print("PASEO suelo (%.1f, %.1f) pies %.3f choque %.3f" % [q[0], q[1], up, solid_up])
		if absf(up - S.ALTO_VN) > 0.03 or absf(solid_up + MapData._up(p) - S.ALTO_VN) > 0.03:
			bad += " (%.0f, %.0f) %.2f %.2f" % [q[0], q[1], up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# nothing stands in the road, in a crossing nor in another tree
	for o: Dictionary in g.world.tree_info:
		var r: Vector2 = o["p"] - S.A_PE
		var at := Vector2(r.dot(S.S_PE), r.dot(S.N_PE))
		if at.x > -28.0 and at.x < 86.0 and at.y > 2.0 and at.y < 27.0:
			print("PASEO arbol a %.1f m, %.1f fuera, %s" % [at.x, at.y, o.get("k", "?")])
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
			for kind: String in ["z15", "julietta", "panda", "cuatrolatas"]:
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
			if z.count > 0 and (z.centre as Vector2).distance_to(S.pp(30.0)) < 75.0:
				print("PASEO paso (%.1f, %.1f)" % [(z.centre - S.A_PE).dot(S.S_PE), (z.centre - S.A_PE).dot(S.N_PE)])
				for e: Array in spots:
					if (z.centre as Vector2).distance_to(e[0]) < 5.0:
						bad += " %s by a crossing (%.1f, %.1f)" % [e[2], e[0].x, e[0].y]
	for e: Array in spots:                        # (the crossing painted before the south house)
		var at := (e[0] as Vector2) - S.A_PE
		if at.dot(S.S_PE) > 2.7 and at.dot(S.S_PE) < 6.8 and at.dot(S.N_PE) < 9.0:
			bad += " %s before the crossing" % e[2]
	t._check(bad == "", "cars, trees and posts stand clear of the road and the walls%s" % bad)
	for q in parts:
		if q.has_cars():
			q.settle_cars(g)
			print("PASEO coches %s: %d de %d" % [q.parte, q.parked.size(), q.wanted(float(g.clock))])
