extends RefCounted
## The rest of the old Madrid–Cádiz road (resto_n4.gd): python tools/run_tests.py resto-n4
const S := preload("res://scripts/resto_n4.gd")

func run(t, g) -> void:
	var parts: Array = g.world.resto_n4
	t._check(parts.size() == S.TRAMOS.size(), "its %d stretches stand" % parts.size())
	if parts.size() != S.TRAMOS.size():
		return
	g.menu.close()
	await t._frames(6)
	var by := {}
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		by[q.parte] = q
		print("RESTO N4 %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				var p := poly[i].lerp(poly[(i + 1) % poly.size()], 0.5)
				if MapData.road_edge_dist(p) < -0.05:
					bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the roads%s" % bad)
	bad = ""
	var walls := 0
	for q in parts:
		for r: Array in q.runs:
			walls += 1
			var a: Vector2 = r[0]
			var b: Vector2 = r[1]
			var n: Vector2 = (b - a).normalized().orthogonal()
			for k: float in [0.1, 0.35, 0.65, 0.9]:
				var m := a.lerp(b, k)
				if not (t._parcel_wall(space, m + n * 1.2, m - n * 1.2) or t._parcel_wall(space, m - n * 1.2, m + n * 1.2)):
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
	t._check(walls >= 14 and bad == "", "%d walls, gates and fences are solid%s" % [walls, bad])
	bad = ""
	for r: Array in [S.HOUSE, S.NAVE_R, S.ALTA, S.SHED_E]:
		var mid := Vector2.ZERO
		for p: Vector2 in r:
			mid += p / r.size()
		for i in 4:
			var m: Vector2 = (r[i] as Vector2).lerp(r[(i + 1) % 4], 0.5)
			var out: Vector2 = (m - mid).normalized()
			if not t._parcel_wall(space, m + out * 1.0, m - out * 1.0):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(bad == "", "nobody walks into the four new buildings%s" % bad)
	# the ways that must stay open: along the forecourts, into the dealer's yard, into the restaurant's, up the dirt track
	bad = ""
	for q: Array in [["taller", S.rz(66.0, 6.2), Vector2(885.2, 102.0)], ["taller", S.rz(122.0, 6.0), Vector2(885.0, 122.0)], ["venta", S.rz(174.0, -6.0), Vector2(940.0, 180.0)],
			["maquinaria", S.rz(-1125.5, -6.0), Vector2(417.0, -1126.8)], ["maquinaria", (S.FENCE[0] as Vector2).lerp(S.FENCE[1], 0.375) + Vector2(-2.0, 0.8), (S.FENCE[0] as Vector2).lerp(S.FENCE[1], 0.375) + Vector2(3.0, -1.2)],
			["maquinaria", (S.FENCE[0] as Vector2).lerp(S.FENCE[1], 0.71) + Vector2(-2.0, 0.8), (S.FENCE[0] as Vector2).lerp(S.FENCE[1], 0.71) + Vector2(5.0, -2.0)],
			["reparto", S.rz(-904.0, 6.0), Vector2(470.5, -903.0)], ["naves", S.rz(-916.0, -6.0), Vector2(507.6, -921.5)], ["esquina", Vector2(-815.0, -542.0), Vector2(-817.4, -582.0)]]:
		if t._parcel_wall(space, q[1], q[2]):
			bad += " %s (%.0f, %.0f)" % [q[0], q[1].x, q[1].y]
	t._check(bad == "", "the forecourts, the yards and the track are open%s" % bad)
	bad = ""
	var lamps := 0
	var planted := 0
	for q in parts:
		lamps += q.masts.size()
		planted += q.trees_put.size()
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.4:
				bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
		for e: Array in q.trees_put:
			if MapData.road_edge_dist(Vector2(e[0], e[1])) < 0.5:
				bad += " tree (%.0f, %.0f)" % [e[0], e[1]]
	t._check(lamps == 21 and planted == 52 and bad == "", "%d lamps and %d trees off the asphalt%s" % [lamps, planted, bad])
	# the lamps stand clear of everything, light the town at night, and none is on a zebra crossing or before a door
	bad = ""
	var doors := ""
	var floors := ""
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	var near := PhysicsShapeQueryParameters3D.new()
	near.shape = ball
	var bars: Array = preload("res://scripts/pasos_cebra.gd").new().crossings      # (worked out again: the world lets its list go)
	t._check(bars.size() > 100, "%d zebra crossings to look at" % bars.size())
	for q in parts:
		for mast in q.masts:
			var p := Vector2(mast.global_position.x, mast.global_position.z)
			near.exclude = [mast.get_rid()]
			near.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 1.2)
			for hit: Dictionary in space.intersect_shape(near, 4):
				bad += " %s (%.0f, %.0f) against %s" % [q.parte, p.x, p.y, hit["collider"].name]
			if not g.world.lamp_bodies.any(func(l): return l["body"] == mast):
				bad += " %s (%.0f, %.0f) unlit" % [q.parte, p.x, p.y]
			for z in bars:
				if z.centre.distance_to(p) < 12.0 and absf(z.along.dot(p - z.centre)) < 1.3 + 0.3 and absf(z.along.orthogonal().dot(p - z.centre)) < z.span() + 0.3:
					bad += " %s (%.0f, %.0f) on a crossing" % [q.parte, p.x, p.y]
			var way: Vector2 = -Vector2(mast.global_basis.z.x, mast.global_basis.z.z).normalized()
			if t._parcel_wall(space, p + way * 0.3, p + way * 1.5):
				doors += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
			if MapData.floors.has(Vector2i(floori(p.x / MapData.FLOOR_CELL), floori(p.y / MapData.FLOOR_CELL))):
				floors += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the lamps stand clear, off the crossings, and are lit at night%s" % bad)
	t._check(doors == "", "none is up against a house%s" % doors)
	print("RESTO N4 lamps on squares of aceras_suelos.json:%s" % (floors if floors != "" else " none"))
	bad = ""
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		for q in parts:
			for poly: PackedVector2Array in q.laid:
				if Geometry2D.is_point_in_polygon(p, poly) and not q.trees_put.any(func(e): return Vector2(e[0], e[1]).distance_to(p) < 0.3) and p.distance_to(S.CIPRES) > 0.3:
					bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "no other tree on what was laid%s" % bad)
	bad = ""
	for q in parts:
		for e: Array in q.trees_put:
			if g.world.tree_info.any(func(o): return o["down"] and (o["p"] as Vector2).distance_to(Vector2(e[0], e[1])) < 0.1):
				bad += " %s (%.0f, %.0f)" % [q.parte, e[0], e[1]]
	t._check(bad == "", "none of its trees has been taken away%s" % bad)
	print("RESTO N4 terrazas: ", g.props.terrazas.map(func(o): return "%d,%d" % [o["p"].x, o["p"].y]))
	bad = ""
	var cars := 0
	for q in parts:
		if q.has_cars():
			q.settle_cars(g)
			cars += q.parked.size()
			if q.parked.size() != q.wanted(float(g.clock)):
				bad += " %s %d" % [q.parte, q.parked.size()]
			for e: Dictionary in q.parked:
				if MapData.road_edge_dist(e["car"].p) < 1.2 or not Geometry2D.is_point_in_polygon(e["car"].p, q.laid[0]):
					bad += " %s car (%.1f, %.1f)" % [q.parte, e["car"].p.x, e["car"].p.y]
	await t._frames(4)
	t._check(cars == 21 and bad == "", "%d cars in their places%s" % [cars, bad])
	# far from them all they are put away
	for q in parts:
		if q.has_cars():
			q._tend_cars(g)
	await t._frames(3)
	var left := 0
	for q in parts:
		left += q.parked.size() if q.has_cars() and g.player.p.distance_to(S.PLAZAS[q.parte][0][0]) > S.CERCA else 0
	t._check(left == 0, "and none is kept where nobody is near")
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[S.rz(150.0, 0.0), S.rz(110.0, 6.0)], [S.rz(150.0, 0.0), Vector2(930, 165)], [S.rz(-1133.0, 0.0), Vector2(425, -1130)], [S.rz(-900.0, 0.0), S.rz(-930.0, 3.0)], [S.rz(-900.0, 0.0), S.rz(-870.0, 6.0)], [Vector2(-824, -536), Vector2(-812, -550)]]:
		for q in parts:
			if q.has_cars():
				q.settle_cars(g)
		cam.global_position = MapData.at(v[0], 2.4)
		cam.look_at(MapData.at(v[1], 2.4))
		var n: Array = []
		for on: bool in [true, false]:
			for q in parts:
				q.visible = on
			await t._frames(12)
			n.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		for q in parts:
			q.visible = true
		print("RESTO N4 draws from (%.0f, %.0f) to (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, v[1].x, v[1].y, n[0], n[1]])
