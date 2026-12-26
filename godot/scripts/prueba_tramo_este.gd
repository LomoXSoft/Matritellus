extends RefCounted
## The row at the east end of the town (tramo_este.gd, the houses alb_* and their high pavement):
## python tools/run_tests.py lote=tramoeste
const C := preload("res://scripts/tramo_este.gd")

func run(t, g) -> void:
	var q = g.world.tramo_este
	t._check(q != null, "the beds of the east end stand")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("TRAMO ESTE %d beds, %d flights, %d trees, %d with no room %s, %d meshes, %d pieces" % [q.beds, q.stairs, q.planted.size(), q.skipped.size(), q.skipped, q.find_children("*", "MeshInstance3D", true, false).size(), q.pieces])
	t._check(MapData.aceras.filter(func(a): return a["street"] == "Tramo del este").size() == 1, "its high pavement")
	t._check(q.beds == C.ARRIATES.size() and q.stairs == C.PUERTAS.size(), "every bed and every flight (%d, %d)" % [q.beds, q.stairs])
	var bad := ""
	for e: Array in q.planted:
		var p := Vector2(e[0], e[1])
		if is_nan(C.High.top_at(p + C.A_LO_LARGO * 0.05)) or MapData.road_edge_dist(p) < 0.4:
			bad += " (%.1f, %.1f)" % [p.x, p.y]
	t._check(q.planted.size() >= 7 and bad == "", "%d trees in the beds%s" % [q.planted.size(), bad])
	# the walk between the beds and the steps is free from end to end
	bad = ""
	var cast := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.5
	cast.shape = cap
	cast.collision_mask = 1 | 8
	var s := 27.0
	while s < 145.0:
		var p := C.punto(s, 5.62)
		cast.transform = Transform3D(Basis(), Vector3(p.x, C.suelo(p) + 1.05, p.y))
		for hit: Dictionary in space.intersect_shape(cast, 2):
			bad += " %.0f:%s" % [s, hit["collider"].name]
		s += 1.0
	t._check(bad == "", "the walk is free%s" % bad.left(300))
	# no step stands higher than the player climbs
	bad = ""
	for d: Vector2 in C.PUERTAS:
		var sill: float = q._umbral(d.x)
		var low: float = C.suelo(C.punto(d.x, C.FRENTE - 0.5))
		if is_nan(sill) or sill - low < 0.1 or sill - low > 1.5:
			bad += " %.1f:%.2f" % [d.x, sill - low]
	t._check(bad == "", "the doors stand up to a metre and a half over the walk%s" % bad)
	# no dry plants on the pavements round a corner nor on a workshop's paving
	var mj = g.world.get("matojos")
	bad = ""
	for g2: Dictionary in MapData.garages:
		var o2 := Vector2(g2["n"][0], g2["n"][1])
		var reach: float = load("res://scripts/garage.gd").FORECOURT.get(g2["id"], 11.0)
		for k in range(5):
			if mj._ground_ok(Vector2(g2["m"][0], g2["m"][1]) + o2 * reach * k / 4.0) > 0.0:
				bad += " %s:%d" % [g2["id"], k]
	var looked := 0
	for sq: Vector2i in MapData._corner_cells:
		for k in range(16):
			var p2 := Vector2(sq) * 8.0 + Vector2(k % 4, k / 4) * 2.0 + Vector2(1.1, 1.1)
			if MapData.on_corner(p2):
				looked += 1
				if mj._ground_ok(p2) > 0.0:
					bad += " (%.1f, %.1f)" % [p2.x, p2.y]
	t._check(looked > 1000 and bad == "", "no dry plants on %d spots of the corner pavements nor before the workshops%s" % [looked, bad.left(300)])
	await t._aceras_altas_checks()
