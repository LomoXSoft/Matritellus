extends RefCounted
## The Paraje Carril de Cantarranas (cantarranas.gd): python tools/run_tests.py lote=cantarranas
const S := preload("res://scripts/cantarranas.gd")

func run(t, g) -> void:
	var parts: Array = g.world.cantarranas
	t._check(parts.size() == S.PARTES_CA.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_CA.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	for q in parts:
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
		print("CANTARRANAS %s: %.0f m2 laid, %d pieces, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.masts.size(), q.trees_put.size()])
	t._check(draws < 300, "it is drawn with %d meshes" % draws)
	# walls and fences stop you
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
	t._check(walls >= 9 and bad == "", "%d walls and fences are solid%s" % [walls, bad])
	# the ways are open: the lanes, the pavement, along the bays by the road, from the road to each bay
	bad = ""
	var ways: Array = [[S.cv(2.0, 1.8), S.cv(49.0, 1.8), S.cv(84.0, 1.8)], [S.cv(2.0, -1.8), S.cv(49.0, -1.8), S.cv(84.0, -1.8)],
		[S.cv(10.5, 10.8), S.cv(49.0, 10.8), S.cv(79.0, 10.8)], [S.cv(20.5, -4.6), S.cv(39.0, -4.6)], [S.cv(53.0, -6.0), S.cv(79.0, -6.0)]]
	for q in parts:
		for h: Array in S.HUECOS[q.parte]:
			if h[0] is Vector2:
				ways.append([(h[0] as Vector2) + h[1] * 9.0, (h[0] as Vector2) + h[1] * 0.4])
			elif int(h[2]) == 0:
				ways.append([S.cv(h[0], 2.0 * signf(h[1])), S.cv(h[0], float(h[1]) - 0.4 * signf(h[1]))])
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)" % [w[i].x, w[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# the workshop's walls are the map's own, solid all round
	bad = ""
	var ring: Array = [S.NA, S.NB, S.NC, S.ND, S.NE]
	for i in 4:
		var out2: Vector2 = ((ring[i + 1] as Vector2) - ring[i]).normalized().orthogonal()
		for k: float in [0.12, 0.5, 0.88]:
			var m: Vector2 = (ring[i] as Vector2).lerp(ring[i + 1], k)
			if not (t._parcel_wall(space, m + out2 * 1.3, m - out2 * 1.0) or t._parcel_wall(space, m - out2 * 1.3, m + out2 * 1.0)):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(bad == "", "the workshop is solid%s" % bad)
	# feet, wheels and what is seen agree
	bad = ""
	for q: Array in [[S.cv(12.0, 6.0), S.ALTO], [S.cv(30.0, 8.0), S.ALTO], [S.cv(66.0, 6.0), S.ALTO], [S.cv(30.0, 10.8), S.ACERA], [S.cv(70.0, 10.8), S.ACERA], [S.cv(27.0, -5.5), S.ALTO], [S.cv(58.0, -8.0), S.ALTO], [S.cv(74.0, -8.0), S.ALTO], [S.NE.lerp(S.ND, 0.25) + S.ESTE * 9.0, 0.05], [S.NE.lerp(S.ND, 0.8) + S.ESTE * 9.0, 0.05]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(q[0], 0.9), MapData.at(q[0], -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(q[0])) if not hit.is_empty() else -9.0
		print("CANTARRANAS suelo (%.1f, %.1f) pies %.3f choque %.3f" % [q[0].x, q[0].y, up, solid_up])
		if absf(up - float(q[1])) > 0.03 or absf(solid_up + MapData._up(q[0]) - float(q[1])) > 0.03:          # (a car is drawn as much over what it stands on as MapData._up says: car.gd)
			bad += " (%.0f, %.0f) %.2f %.2f" % [q[0].x, q[0].y, up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# no car, tree, lamp nor pole stands in the road or in a crossing; the trees stand, none in another
	var cross: Array = []
	var signs = g.world.senales_urbanas if "senales_urbanas" in g.world else null
	if signs != null and signs.layout is Array:
		for z in signs.layout:
			if z.count > 0 and (z.centre as Vector2).distance_to(S.cv(45.0)) < 60.0:
				cross.append(z)
				var r: Vector2 = z.centre - S.cv(49.013)
				print("CANTARRANAS paso (%.1f, %.1f) a %.1f del cruce" % [z.centre.x, z.centre.y, r.length()])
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
	for s: Array in spots:
		var clear: float = MapData.road_edge_dist(s[0])
		for i in range(1, S.CARRIL.size()):       # (the Carril is drawn 5.6 m wide between its two naves, not the map's 7.5)
			var c: float = Geometry2D.get_closest_point_to_segment(s[0], S.CARRIL[i - 1], S.CARRIL[i]).distance_to(s[0]) - 2.8
			if c < 4.0 and MapData.seg_point(MapData.road_hit, s[0]).distance_to(Geometry2D.get_closest_point_to_segment(s[0], S.CARRIL[i - 1], S.CARRIL[i])) < 0.1:
				clear = c
		if clear < float(s[1]):
			bad += " %s in the road (%.1f, %.1f) %.2f" % [s[2], s[0].x, s[0].y, clear]
		var up := PhysicsRayQueryParameters3D.create(MapData.at(s[0], 5.0), MapData.at(s[0], 0.6), 1)
		var top := space.intersect_ray(up)
		if String(s[2]).begins_with("car") and not top.is_empty() and not (top["collider"] is RigidBody3D or top["collider"] is CharacterBody3D):
			bad += " %s in a wall (%.1f, %.1f)" % [s[2], s[0].x, s[0].y]
	t._check(bad == "", "cars, trees and posts stand clear of the road and the walls%s" % bad)
	# the cars come and go with the hour
	for q in parts:
		q.settle_cars(g)
		print("CANTARRANAS coches %s: %d de %d" % [q.parte, q.parked.size(), q.wanted(float(g.clock))])
