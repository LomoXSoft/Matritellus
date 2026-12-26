extends RefCounted
## The Avenida de la Reina Sofía (reina_sofia.gd): python tools/run_tests.py lote=reina
const S := preload("res://scripts/reina_sofia.gd")

func run(t, g) -> void:
	var q = g.world.reina_sofia
	t._check(q != null and is_instance_valid(q), "it stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
	print("REINA %d draws, %.0f m2 of paint, %d bays, %d trees" % [draws, q.paved, q.bays(), q.trees_put.size()])
	t._check(draws < 40 and q.trees_put.size() == 12 and q.bays() >= 16, "12 trees and the one of the map, %d bays, drawn with %d meshes" % [q.bays(), draws])
	# every tree stands, on the pavement, clear of the walkers' line, of the walls, of lamps and signs and of the others
	var bad := ""
	for e: Array in q.trees_put:
		var p := Vector2(e[0], e[1])
		var stands := false
		for o: Dictionary in g.world.tree_info:
			var far: float = (o["p"] as Vector2).distance_to(p)
			if far < 0.05:
				stands = not o["down"]
			elif far < 3.0 and not o["down"]:
				bad += " another tree by (%.1f, %.1f): (%.1f, %.1f) number %d of %d" % [p.x, p.y, o["p"].x, o["p"].y, g.world.tree_info.find(o), g.world.tree_info.size()]
		if not stands:
			bad += " taken away (%.0f, %.0f)" % [p.x, p.y]
		var edge: float = MapData.road_edge_dist(p)
		if edge < 1.3:
			bad += " %.2f from the asphalt (%.1f, %.1f)" % [edge, p.x, p.y]
		var ball := PhysicsShapeQueryParameters3D.new()
		var sh := SphereShape3D.new()
		sh.radius = 0.45
		ball.shape = sh
		ball.transform = Transform3D(Basis.IDENTITY, MapData.at(p, 1.1))
		ball.collision_mask = 1 | 16
		for hit in space.intersect_shape(ball, 6):
			bad += " %s at the trunk (%.1f, %.1f)" % [hit["collider"].name if hit["collider"] else "?", p.x, p.y]
		sh = SphereShape3D.new()
		sh.radius = float(e[3]) * 2.2 - 0.25
		ball.shape = sh
		ball.collision_mask = 1
		ball.transform = Transform3D(Basis.IDENTITY, MapData.at(p, 2.2 + 1.9 * float(e[3])))
		var touch := space.intersect_shape(ball, 2)
		print("REINA arbol (%.1f, %.1f) al asfalto %.2f copa %.1f%s" % [p.x, p.y, edge, float(e[3]) * 4.4, " TOCA MURO" if not touch.is_empty() else ""])
	t._check(bad == "", "the trees stand clear%s" % bad)
	# the bays lie in the road, off the crossings; the middle stays open for the cars that go by
	bad = ""
	var cross: Array = []
	for z in q.cruces:
		cross.append(z)
		print("REINA paso (%.1f, %.1f) %d rayas, medio largo %.2f" % [z.centre.x, z.centre.y, z.count, z.half_length])
	for i in q.bays():
		var b: Array = q.bay(i, "z15")
		var f := Vector2(sin(b[1]), cos(b[1]))
		for z in cross:          # (the way pasos_cebra.gd blocks_dash looks at it; the map lets go of it when it is built)
			var d: Vector2 = (b[0] as Vector2) - z.centre
			if absf(d.dot(z.along)) < 0.4 + float(z.half_length) + absf((f * 2.4).dot(z.along)) and absf(d.cross(z.along)) < z.span() + absf((f * 2.4).cross(z.along)):
				bad += " bay %d on a crossing (%.1f, %.1f)" % [i, z.centre.x, z.centre.y]
	for s in range(8, 118, 5):
		var a: Vector2 = S.rs(s)
		var c: Vector2 = S.rs(s + 5)
		if t._parcel_wall(space, a, c):
			bad += " blocked at %d" % s
	t._check(not cross.is_empty() and bad == "", "the bays leave the crossings and the middle free%s" % bad)
	# the bins and the cars
	var bins := 0
	for n in g.find_children("*", "RigidBody3D", true, false):
		if n.has_meta("p") and n.get_meta("p") is Vector2:
			for b: Array in S.CONTENEDORES:
				if (n.get_meta("p") as Vector2).distance_to(S.rs(b[0], S.MEDIA - 0.66)) < 0.4:
					bins += 1
	t._check(bins == S.CONTENEDORES.size(), "%d bins by the kerb" % bins)
	q.settle_cars(g)
	bad = ""
	for e: Dictionary in q.parked:
		var c = e["car"]
		for o in g.cars:
			if o != c and is_instance_valid(o) and o.p.distance_to(c.p) < 2.2:
				bad += " two cars together (%.0f, %.0f)" % [c.p.x, c.p.y]
	t._check(q.parked.size() == q.wanted(float(g.clock)) and bad == "", "%d cars of %d in their bays%s" % [q.parked.size(), q.wanted(float(g.clock)), bad])
