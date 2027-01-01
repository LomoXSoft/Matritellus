extends RefCounted
## Behind the depot of the Carretera de Villacañas (traseras_bodega.gd): python tools/run_tests.py traseras
const S := preload("res://scripts/traseras_bodega.gd")
const L := preload("res://scripts/traseras_trazo.gd")

func run(t, g) -> void:
	var parts: Array = g.world.traseras_bodega
	t._check(parts.size() == S.PARTES_T.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_T.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("TRASERAS %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	# the map still has the two blocks it leaves unpainted
	var walls := 0
	for m in MapData.walls:
		for i in range(0, m.size() - 6, 7):
			if S.quita(Vector4(m[i], m[i + 1], m[i + 2], m[i + 3])):
				walls += 1
	var roofs := MapData.roofs_flat.filter(func(r): return S.quita_techo(r)).size()
	t._check(walls == S.PAREDES_FUERA.size() and roofs == 3, "the two automatic blocks it stands for are where the map has them (%d walls, %d roofs)" % [walls, roofs])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				for k: float in [0.0, 0.5]:
					var p := poly[i].lerp(poly[(i + 1) % poly.size()], k)
					if MapData.road_edge_dist(p) < 0.0:
						bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the roads%s" % bad)
	bad = ""
	var n_walls := 0
	for q in parts:
		for r: Array in q.runs:
			n_walls += 1
			var a: Vector2 = r[0]
			var b: Vector2 = r[1]
			var n: Vector2 = (b - a).normalized().orthogonal()
			for k: float in [0.1, 0.35, 0.65, 0.9]:
				var m := a.lerp(b, k)
				if not (t._parcel_wall(space, m + n * 1.0, m - n * 1.0) or t._parcel_wall(space, m - n * 1.0, m + n * 1.0)):
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
				if MapData.road_edge_dist(m) < 0.0:
					bad += " on the road (%.0f, %.0f)" % [m.x, m.y]
	t._check(n_walls >= 35 and bad == "", "%d walls and gates are solid and off the road%s" % [n_walls, bad])
	# With the loading gates at rest there must be no other way out.
	var tanks: Array = L.BATERIA + L.NUEVOS + L.GRANDES + L.FILA + L.PONIENTE + L.NORTE + L.SUR + L.FRENTE + L.VERDE
	var seen := {}
	var todo: Array = [Vector2i(255, -270)]        # (in cells of two metres)
	seen[todo[0]] = true
	var out := ""
	while not todo.is_empty() and out == "" and seen.size() < 9000:
		var c: Vector2i = todo.pop_back()
		var p := Vector2(c) * 2.0
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var e := c + d
			if seen.has(e):
				continue
			var q := Vector2(e) * 2.0
			if t._parcel_wall(space, p, q):
				continue
			seen[e] = true
			todo.append(e)
			if MapData.road_edge_dist(q) < 1.0 or q.x < 330.0 or q.x > 562.0 or q.y > -470.0 or q.y < -645.0:
				out = " by (%.0f, %.0f)" % [q.x, q.y]
				break
	t._check(out == "" and seen.size() > 2000, "the yard is shut (%d m2 inside%s)" % [seen.size() * 4, out])
	t._check(not seen.has(Vector2i(264,-244)), "The loading lane keeps out of the brick plot")
	var solid_tanks := 0
	for tank: Array in tanks:
		var centre := Vector2(tank[0],tank[1])
		var r := float(tank[2])
		if t._parcel_wall(space,centre+Vector2.RIGHT*(r+.18),centre+Vector2.RIGHT*(r-.18)):
			solid_tanks += 1
	t._check(solid_tanks==68,"%d tanks have a solid shell"%solid_tanks)
	bad = ""
	for k: Array in tanks:
		if MapData.road_edge_dist(Vector2(k[0], k[1])) < float(k[2]) + 1.0:
			bad += " (%.0f, %.0f)" % [k[0], k[1]]
	t._check(tanks.size() == 68 and bad == "", "%d tanks, well off the streets%s" % [tanks.size(), bad])
	bad = ""
	for r: Array in [S.BLOQUES, S.PLACAS, S.BLANCA_T, S.ANEJO, S.PARDA]:
		var mid := Vector2.ZERO
		for p: Vector2 in r:
			mid += p / r.size()
		for i in r.size():
			var m: Vector2 = (r[i] as Vector2).lerp(r[(i + 1) % r.size()], 0.5)
			var o: Vector2 = (m - mid).normalized()
			if not t._parcel_wall(space, m + o * 1.0, m - o * 1.0):
				bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(bad == "", "the four buildings and enclosed portion of the solar shed are solid%s" % bad)
	# the pavement under the long wall, the lane, the two dirt ways, the open plot
	bad = ""
	var ways := [[S.w(-589.0) + Vector2(0.8, 0.1), S.w(-560.0) + Vector2(0.8, 0.1), S.w(-520.0) + Vector2(0.8, 0.1), S.w(-478.0) + Vector2(0.8, 0.1), S.w(-430.0) + Vector2(0.8, 0.1)],
		[Vector2(538.0, -472.4), Vector2(500.0, -472.4), Vector2(473.5, -472.4)], [Vector2(544.5, -473.3), Vector2(560.0, -475.2), Vector2(590.0, -479.4)],
		[Vector2(555.0, -533.5), Vector2(566.0, -541.5), Vector2(582.0, -553.5)], [Vector2(541.0, -440.5), Vector2(549.0, -439.4)], [S.e(-526.0) + Vector2(-0.42, 0.0), S.e(-501.0) + Vector2(-0.42, 0.0)], [S.e(-526.0) + Vector2(-1.4, 0.0), S.e(-501.0) + Vector2(-1.4, 0.0)]]
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [w[i - 1].x, w[i - 1].y, w[i].x, w[i].y]
	t._check(bad == "", "the pavement, the lane, the dirt ways and the plot's mouth are open%s" % bad)
	# the neighbours' own line, on both pavements (as game.gd works it out)
	bad = ""
	var walked := 0
	for side: float in [-1.0, 1.0]:
		for i in range(1, S.EJE.size()):
			var line: Array = MapData.walk_line(S.EJE[i - 1], S.EJE[i], 4.65 * side, 4.6)
			for j in range(1, line.size()):
				var n := ceili((line[j] as Vector2).distance_to(line[j - 1]) / 2.0)
				for k in n:
					var a: Vector2 = (line[j - 1] as Vector2).lerp(line[j], float(k) / n)
					var b: Vector2 = (line[j - 1] as Vector2).lerp(line[j], float(k + 1) / n)
					if a.y < -592.0 or b.y > -413.0:          # (further on it is not this place's)
						continue
					walked += 1
					for o: float in [0.0, 0.3, -0.3]:
						var oo := (b - a).normalized().orthogonal() * o
						var y: float = maxf(MapData.height(a), MapData.height(b)) + 1.0
						var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x + oo.x, y, a.y + oo.y), Vector3(b.x + oo.x, y, b.y + oo.y)))
						if not hit.is_empty():
							bad += " (%.1f, %.1f) %s" % [hit.position.x, hit.position.z, hit.collider.get_parent().name if hit.collider is Node else "?"]
							break
	t._check(walked > 150 and bad == "", "the neighbours stroll along both pavements and bump into nothing (%d stretches%s)" % [walked, bad])
	bad = ""
	var lamps := 0
	for q in parts:
		lamps += q.masts.size()
		for p: Vector2 in q.feet:
			if MapData.road_edge_dist(p) < 0.4:
				bad += " %s (%.0f, %.0f)" % [q.parte, p.x, p.y]
	t._check(lamps == 3 and bad == "", "%d lamps, and nothing stands on the road%s" % [lamps, bad])
	bad = ""
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		if p.distance_to(Vector2(520.6, -485.4)) < 0.3:
			if o["down"]:
				bad += " taken away (%.0f, %.0f)" % [p.x, p.y]
			continue
		for k: Array in tanks:
			if p.distance_to(Vector2(k[0], k[1])) < float(k[2]) + 0.5:
				bad += " in a tank (%.0f, %.0f)" % [p.x, p.y]
		for r: Array in [S.BLOQUES, S.PLACAS, S.BLANCA_T, S.ANEJO, S.PARDA]:
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(r)):
				bad += " inside (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "its tree stands and no other is in the way%s" % bad)
	# Xandro and the depot's front were not touched
	t._check(is_instance_valid(g.world.get("autolavado")[0]) and MapData.garages.any(func(d): return d["id"] == "xandro" and Vector2(d["m"][0], d["m"][1]).distance_to(Vector2(446.22, -645.94)) < 0.1), "Talleres Xandro is where it was")
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[Vector2(561.0, -598.0), Vector2(541, -490)], [Vector2(538.0, -455.0), Vector2(551, -545)], [Vector2(347.5, -590.0), Vector2(376, -576)]]:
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
		print("TRASERAS draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
