extends RefCounted
var g_
## The end of the Calle de los Segadores (segadores_fin.gd): python tools/run_tests.py lote=segadores-fin
const S := preload("res://scripts/segadores_fin.gd")

## what stands in the way from a to b, a metre up, a wall or a lamp behind a car too. A car on the road is followed for
## up to 20 s: driving on it is only traffic; one that does not move is told with its speed and what it touches
func _corta(t, space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2) -> String:
	var y: float = maxf(MapData.height(a), MapData.height(b)) + 1.0
	var skip: Array[RID] = []
	for i in 12:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y))
		ray.exclude = skip
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			return ""
		var c = hit["collider"]
		var what := "%s %s at (%.1f, %.1f)" % [c.get_class(), c.name, hit["position"].x, hit["position"].z]
		if not (c is VehicleBody3D or c is CharacterBody3D):
			return what
		skip.append(hit["rid"])
		if c is VehicleBody3D and g_.cars.has(c) and not c.running:      # (one the game leaves parked by the kerb, game.gd _park_near)
			print("  (parked by the kerb: %s)" % what)
			continue
		var from: Vector3 = c.global_position
		var gone := false
		for k in 40:
			await t._frames(30)
			if not is_instance_valid(c) or c.global_position.distance_to(from) > 2.0:
				gone = true
				print("  (passing by: %s, gone in %d frames)" % [what, (k + 1) * 30])
				break
		if not gone:
			var near := ""
			var ball := SphereShape3D.new()
			ball.radius = 3.2
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = ball
			q.transform = Transform3D(Basis(), c.global_position + Vector3.UP * 3.6)
			q.exclude = [hit["rid"]]
			for o in space.intersect_shape(q, 8):
				near += " %s:%s" % [o["collider"].get_class(), o["collider"].name]
			return "%s standing still, speed %.2f, by it:%s" % [what, c.linear_velocity.length() if c is VehicleBody3D else 0.0, near]
	return "more than a dozen cars"

func run(t, g) -> void:
	g_ = g
	var list: Array = g.world.segadores_fin
	t._check(list.size() == S.PARTES_SG.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_SG.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var total := 0
	var line := ""
	for q in list:
		var draws := 0
		var tris := 0
		for mi in q.find_children("*", "MeshInstance3D", true, false):
			draws += (mi as MeshInstance3D).mesh.get_surface_count()
			tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
		total += draws
		line += " %s %d/%d" % [q.parte, draws, tris]
	print("SEGADORES%s" % line)
	t._check(total < 200, "it is drawn with %d meshes:%s" % [total, line])
	# nobody sunk in the new floors, nor in the air over them
	var bad := ""
	var spots: Array = [S.cam(50.0, 5.9), S.cam(70.0, 5.9), S.cam(85.0, 5.9), S.cam(100.0, 6.2), S.cam(117.0, 5.9), S.cam(118.4, 0.0), S.cam(118.4, 3.0), S.cam(118.4, -3.0), S.cam(108.0, -8.6), S.cam(116.0, -9.5),
		S.seg(14.0, 4.4), S.seg(30.0, 4.4), S.seg(48.0, 4.4), S.seg(17.0, 8.5), S.seg(21.0, 9.5), S.CORRAL_SG[0].lerp(S.CORRAL_SG[6], 0.5), Vector2(-776.0, -360.0), Vector2(-760.0, -390.0), Vector2(-785.0, -340.0), Vector2(-790.0, -334.0)]
	for q: Array in S.CAMINO_SG:
		spots.append(S.seg(q[0], q[1]))
	for p: Vector2 in spots:
		if absf(MapData.foot(p) - MapData.height(p)) > 0.12 or MapData.sunk(p) < -0.012:
			bad += " (%.1f, %.1f) %.2f sunk %.3f" % [p.x, p.y, MapData.foot(p) - MapData.height(p), MapData.sunk(p)]
	t._check(bad == "", "people stand on %d spots of the new floors%s" % [spots.size(), bad.left(300)])
	# the walls, gates and fences without a hole, and the way into the yard open
	bad = ""
	var t0: float = S.ESQ_T[0]
	var t1: float = S.ESQ_T[1]
	var shut: Array = [["wall", [S.pie_tapia(45.15), S.pie_tapia(80.0), S.pie_tapia(119.6)]], ["corner", [S.seg(t0, S.ESQ_D[1]), S.seg(t0, S.FRENTE_SG), S.seg(t1, S.FRENTE_SG), S.seg(t1, S.ESQ_D[1]), S.seg(t0, S.ESQ_D[1])]],
		["wire", [S.seg(S.SOLAR_T[0], S.FRENTE_SG + 0.1), S.seg(S.SOLAR_T[1], S.FRENTE_SG + 0.1)]], ["field", [S.LINDE[0], S.LINDE[1]]], ["field2", [S.LINDE[2], S.LINDE[3], S.LINDE[4]]], ["east", S.MALLA_E]]
	for w: Array in shut:
		var l: Array = w[1]
		for i in l.size() - 1:
			var a: Vector2 = l[i]
			var b: Vector2 = l[i + 1]
			var u := (b - a).normalized()
			var out := Vector2(-u.y, u.x) * 0.9
			var k := 0.2
			while k < a.distance_to(b) - 0.15:
				var p := a + u * k
				var y := maxf(MapData.height(p + out), MapData.height(p - out)) + 0.8
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x + out.x, y, p.y + out.y), Vector3(p.x - out.x, y, p.y - out.y), 1)).is_empty():
					bad += " %s %d:%.1f" % [w[0], i, k]
				k += 0.25
	t._check(bad == "", "the walls are shut%s" % bad.left(300))
	bad = ""
	var n := 0
	for q in list:
		for p: Vector2 in q.feet:
			n += 1
			if MapData.road_edge_dist(p) < 0.6:
				bad += " (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
		for e: Array in q.trees_put:
			n += 1
			var p := Vector2(e[0], e[1])
			var twins := 0
			for o: Dictionary in g.world.tree_info:
				twins += int((o["p"] as Vector2).distance_to(p) < 3.0)
			if twins != 1:
				bad += " tree (%.1f, %.1f) %d" % [p.x, p.y, twins]
	t._check(n >= 17 and bad == "", "%d shrubs, posts and trees in their places%s" % [n, bad.left(400)])
	bad = ""
	for q in list:
		if not q.has_cars():
			continue
		for i in q.bays():
			var b: Array = q.bay(i, "z15")
			var u := Vector2(sin(b[1]), cos(b[1]))
			for k: float in [-2.1, 0.0, 2.1]:
				var p: Vector2 = b[0] + u * k
				if MapData.road_edge_dist(p) < 0.3:
					bad += " %s %d (%.1f, %.1f)" % [q.parte, i, p.x, p.y]
	t._check(bad == "", "the parked cars have room%s" % bad.left(300))
	bad = ""
	var track: Array = S.CAMINO_SG.map(func(q): return S.seg(q[0], q[1])) + S.CAMINO_FIN.map(func(q): return S.cam(q[0], q[1]))
	var ways: Array = [[S.cam(50.0, 6.2), S.cam(98.0, 6.0)], [S.cam(106.0, -8.4), S.cam(119.0, -8.4), S.cam(121.0, -6.0)], [S.seg(6.0, 4.35), S.seg(29.0, 4.35), S.seg(53.0, 4.35)], [S.cam(100.0), S.cam(118.0)], track,
		[S.seg(30.0, 25.0), S.seg(30.0, 9.0)], [S.LINDE[1].lerp(S.LINDE[2], 0.5) + Vector2(-2.2, 3.3), S.LINDE[1].lerp(S.LINDE[2], 0.5) + Vector2(1.6, -2.4), Vector2(-776.0, -357.0), Vector2(-776.0, -376.0), Vector2(-764.0, -388.0)]]
	for wy: Array in ways:
		for i in range(1, wy.size()):
			var hit: String = await _corta(t, space, wy[i - 1], wy[i])
			if hit != "":
				bad += " (%.0f, %.0f)-(%.0f, %.0f) %s" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y, hit]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad.left(500)])
	await _check_map(t,g)

# Only the two roofs, not the forecourt, solar or the parallel dirt track.
func _check_map(t,g) -> void:
	const L := preload("res://scripts/calle_labradores.gd")
	const MM := preload("res://scripts/minimap.gd")
	var prior := []
	for item in MM.extras:
		var line: PackedVector2Array = item[1]
		if item[0] != 3 or line.size() != 5 or line[0] != line[4]:
			prior.append(item)
			continue
		if Geometry2D.is_point_in_polygon(S.seg(17.5, 15.0), line):
			t._check(not Geometry2D.is_point_in_polygon(S.seg(17.5, 8.0), line) and not Geometry2D.is_point_in_polygon(S.seg(30.0, 15.0), line), "Segadores | map leaves yard and vacant plot clear")
		elif Geometry2D.is_point_in_polygon(L.lb(81.0, 12.0), line):
			t._check(not Geometry2D.is_point_in_polygon(L.lb(81.0, 3.0), line), "Labradores | map leaves pavement clear")
		else:
			prior.append(item)
	t._check(MM.extras.size() - prior.size() == 2, "Segadores and Labradores | two closed outlines")
	if not t.shots:
		return
	var current: Array = MM.extras
	g._set_map(true)
	var mm = g.hud.bigmap
	mm.zoom = g.MAP_ZOOM_MAX
	mm.pan = Vector2(-809, -427) - Vector2(MapData.xmin + MapData.xmax, MapData.zmin + MapData.zmax) * 0.5
	for stage in ["antes", "ahora"]:
		MM.extras = prior if stage == "antes" else current
		mm.queue_redraw()
		await t._shot("segadores_mapa_" + stage)
	g._set_map(false)
