extends RefCounted
## The concrete frame of the Travesía de Santa Ana (travesia_obra.gd): python tools/run_tests.py lote=travesia-obra
const S := preload("res://scripts/travesia_obra.gd")
const T := preload("res://scripts/travesia_obra_trazo.gd")

func run(t, g) -> void:
	var q = g.world.get("travesia_obra")
	var handed: bool = str(preload("res://scripts/casas_calles.gd").HOUSES.get(S.ID, [])) == str(["obra"])
	t._check(q != null and handed, "the frame stands on the house casas_calles.gd hands over (handed: %s)" % handed)
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	t._check(q.fits and int(q.pillars) == T.PILARES.size() and int(q.slabs) == 3 and int(q.ribs) > 150 and int(q.panos) == T.DE_FACHADA - 3 and int(q.blind) == T.MUROS.size() and int(q.partitions) == 18,
		"it fits its plot: %s; %d pillars, %d slabs, %d beams, %d ribs, %d brick bays, %d walls behind, %d partitions" % [q.fits, q.pillars, q.slabs, q.beams, q.ribs, q.panos, q.blind, q.partitions])
	var draws := 0
	var tris := 0
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
		tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
	print("TRAVESIA %d meshes, %d triangles, level %.2f" % [draws, tris, q.level])
	t._check(draws < 60, "it is drawn with %d meshes" % draws)
	# room under the first slab along both streets, and the bays shut on their line
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var least := 99.0
	var most := 0.0
	for i in 21:
		for p: Vector2 in [S.en_batalla(29.5 * i / 20.0, 0.5), S.en_travesia(33.5 * i / 20.0, 0.5)]:
			var room: float = q.level + S.TOPS[0] - S.SLAB - MapData.foot(p)
			least = minf(least, room)
			most = maxf(most, room)
	t._check(least > 2.3 and most < 4.7, "under the first slab there are from %.2f to %.2f m" % [least, most])
	var bad := ""
	for e: Array in q.front_spots:
		var m: Vector2 = e[0]
		var o: Vector2 = e[1]
		var y: float = MapData.foot(m + o * 0.6) + 1.0
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(m.x + o.x * 1.2, y, m.y + o.y * 1.2), Vector3(m.x - o.x * 0.8, y, m.y - o.y * 0.8), 1))
		if hit.is_empty() or Vector2(hit.position.x, hit.position.z).distance_to(m) > 0.12:
			bad += " (%.1f, %.1f)" % [m.x, m.y]
	t._check((q.front_spots as Array).size() == T.DE_FACHADA - 2 and bad == "", "%d bays are shut on their fronts' line%s" % [(q.front_spots as Array).size(), bad])
	# the way in is open as far as its back wall, and one stands on its floor
	bad = ""
	for x: float in [27.5, 30.2, 33.0]:
		var a := S.en_travesia(x, 0.3)
		var b := S.en_travesia(x, -7.0)
		var y: float = maxf(MapData.height(a), MapData.height(b)) + 0.9
		var ray := PhysicsRayQueryParameters3D.create(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 1)
		var skip: Array[RID] = []
		for c in g.cars:
			if is_instance_valid(c):
				skip.append(c.get_rid())
		ray.exclude = skip
		var hit := space.intersect_ray(ray)
		var far: float = -1.0 if hit.is_empty() else Vector2(hit.position.x, hit.position.z).distance_to(a)
		if absf(far - 6.3) > 0.25:
			bad += " %.1f: %.2f" % [x, far]
		var p := S.en_travesia(x, -3.0)
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12:
			bad += " foot %.2f" % (MapData.foot(p) - MapData.height(p))
	t._check(bad == "", "the way in is open up to its back wall%s" % bad)
	var y2: float = MapData.foot(S.JARDIN.lerp(S.A_, 0.5) + Vector2(0.0, 0.7)) + 0.4
	var w := S.JARDIN.lerp(S.A_, 0.5)
	t._check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(w.x, y2, w.y + 0.9), Vector3(w.x, y2, w.y - 0.9), 1)).is_empty(), "the garden wall next door goes on up to it")
	var trees := 0
	for o: Dictionary in g.world.tree_info:
		trees += int(not o["down"] and Geometry2D.is_point_in_polygon(o["p"], PackedVector2Array(T.BAJO)))
	t._check(trees == 0, "no tree inside it (%d)" % trees)
	# its car
	q.coche.settle_cars(g)
	await t._frames(20)
	var at: Vector2 = q.coche.bay(0, "z15")[0]
	var there: Array = g.cars.filter(func(c): return is_instance_valid(c) and c.p.distance_to(at) < 1.0)
	t._check(there.size() == 1, "a car stands in the way in (%d)" % there.size())
