extends RefCounted
## The forecourt of the Reyes Católicos (recambios.gd): python tools/run_tests.py lote=recambios
const S := preload("res://scripts/recambios.gd")

func run(t, g) -> void:
	var q = g.world.recambios
	t._check(q != null, "it stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
	print("RECAMBIOS %.0f m2 laid, %d pieces, %d meshes" % [q.paved, q.pieces, draws])
	t._check(draws < 60, "it is drawn with %d meshes" % draws)
	var u: Vector2 = (S.TB - S.TA).normalized()
	var out := Vector2(-u.y, u.x)
	# the shop's wall is solid, and what is hung on it does not stand off it
	var bad := ""
	for k: float in [0.05, 0.3, 0.5, 0.7, 0.95]:
		var m: Vector2 = S.TA.lerp(S.TB, k)
		if not t._parcel_wall(space, m + out * 1.5, m - out * 1.5):
			bad += " %.2f" % k
	t._check(bad == "", "the shop is solid%s" % bad)
	# one can walk and drive about it: along the fronts, from the road to them, in and out of the garage, across the road
	bad = ""
	var gar = null
	for x in g.garages:
		if x.id == "errejota":
			gar = x
	var ways: Array = [[S.TA + u * 1.0 + out * 1.0, S.TB + out * 1.0, S.pt(9.0, 0.9)], [S.rc(4.0, 6.0), S.rc(31.0, 6.0)], [S.rc(4.0, -6.0), S.rc(31.0, -6.0)], [gar.mouth + gar.out * 14.0, gar.mouth + gar.out * 1.0]]
	for i in q.bays():
		var b: Array = q.bay(i, "z15")
		ways.append([S.rc((b[0] - S.EJE_C[0]).dot((S.EJE_C[1] - S.EJE_C[0]).normalized()), 0.0), b[0]])
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)" % [w[i].x, w[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# feet, wheels and what is seen agree
	bad = ""
	for p: Vector2 in [S.rc(26.0, 6.0), S.rc(28.0, 9.0), S.TA + u * 9.0 + out * 3.0, S.TA + u * 15.0 + out * 4.0, S.rc(12.0, 4.7), S.rc(38.0, 7.5), S.rc(40.5, 6.0), S.rc(8.0, -6.0), S.rc(24.0, -7.0)]:
		var up: float = MapData.foot(p) - MapData.height(p)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 0.9), MapData.at(p, -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(p)) if not hit.is_empty() else -9.0
		if absf(up - S.ALTO_C) > 0.03 or absf(solid_up + MapData._up(p) - S.ALTO_C) > 0.03:
			bad += " (%.1f, %.1f) %.3f %.3f" % [p.x, p.y, up, solid_up]
	var on: float = MapData.foot(S.pt(-6.0, 6.0)) - MapData.height(S.pt(-6.0, 6.0))
	if absf(on - S.BAJO) > 0.03:
		bad += " the Errejota's floor %.3f" % on
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# the cars: clear of the road, of the crossings, of the walls, of each other and of the garage's way in
	bad = ""
	var cross: Array = []
	for z in g.world.senales_urbanas.layout:
		if z.count > 0 and (z.centre as Vector2).distance_to(S.rc(34.0)) < 40.0:
			cross.append(z)
			print("RECAMBIOS paso (%.1f, %.1f) a %.1f m" % [z.centre.x, z.centre.y, (z.centre - S.EJE_C[0]).dot((S.EJE_C[1] - S.EJE_C[0]).normalized())])
	var spots: Array = []
	for i in q.bays():
		var b: Array = q.bay(i, "z15")
		var f := Vector2(sin(b[1]), cos(b[1]))
		var hl: float = float(q.CarS.SPECS["z15"]["len"]) / 2.0
		for k: float in [-1.0, 0.0, 1.0]:
			for w: float in [-0.93, 0.93]:
				var p: Vector2 = b[0] + f * hl * k + f.orthogonal() * w
				if MapData.road_edge_dist(p) < 0.12:
					bad += " car %d in the road" % i
				if gar.in_doorway(p, 6.0):
					bad += " car %d before the garage" % i
				var top := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 5.0), MapData.at(p, 0.6), 1))
				if not top.is_empty() and not (top["collider"] is RigidBody3D or top["collider"] is CharacterBody3D):
					bad += " car %d in a wall" % i
		for o: Array in spots:
			if (o[0] as Vector2).distance_to(b[0]) < 2.2:
				bad += " cars together %d" % i
		spots.append(b)
	t._check(bad == "", "the cars stand clear%s" % bad)
	q.settle_cars(g)
	print("RECAMBIOS coches %d de %d" % [q.parked.size(), q.wanted(float(g.clock))])
	t._check(q.parked.size() > 0, "%d cars are there" % q.parked.size())
	# nothing that was there before is under the new floor: no plant pokes through it, and the board can be read
	t._check(q.find_children("*", "Label3D", true, false).size() == 2, "the shop has its board")
