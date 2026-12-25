extends RefCounted
## The boulevard of Santa Ana (bulevar.gd): python tools/run_tests.py lote=bulevar
const B := preload("res://scripts/bulevar.gd")

func run(t, g) -> void:
	var q = g.world.bulevar
	t._check(q != null, "the boulevard stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("BULEVAR %d stretches of deck, %d crossings, %d lamps, %d trees (%d with no room), %d meshes, %d pieces" % [q.tops.size(), q.zebras.size(), q.masts.size(), q.planted.size(), q.skipped.size(),
		q.find_children("*", "MeshInstance3D", true, false).size(), q.pieces])
	for p: Vector2 in q.skipped:
		print("BULEVAR no room for the tree of (%.1f, %.1f): %.2f m to the wall" % [p.x, p.y, B.AvenidaNorteS.clear_of_walls(p)])
	# its two lines are the map's
	var bad := ""
	for line: Array in [B.NORTE, B.SUR]:
		for p: Vector2 in line:
			var near := INF
			for n: Vector2 in MapData.nodes:
				near = minf(near, n.distance_to(p))
			if near > 0.2:
				bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "the median follows the map's own two lines%s" % bad)
	# what is stood on, for the bodies and for the feet
	bad = ""
	for top: PackedVector2Array in q.tops:
		var m := (top[0] + top[2]) * 0.5
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m, 3.0), MapData.at(m, -3.0), 1))
		var h := MapData.height(m)
		if hit.is_empty() or absf(hit["position"].y - h - B.TOP) > 0.03 or absf(MapData.foot(m) - h - B.TOP) > 0.03:
			bad += " (%.0f, %.0f)" % [m.x, m.y]
	t._check(q.tops.size() > 40 and bad == "", "%d stretches of median, 13 cm up for bodies and feet%s" % [q.tops.size(), bad])
	# the lanes as the traffic drives them
	bad = ""
	var n := 0
	var box := BoxShape3D.new()
	box.size = Vector3(1.95, 1.0, 2.2)
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = box
	cast.collision_mask = 1
	cast.exclude = g.props.ramps.map(func(r): return r["body"].get_rid())      # (the jumps: a trailer stands by the kerb at (667, 197), four metres clear of the median)
	for s in MapData.segs:
		var m: Vector2 = (s.a + s.b) * 0.5
		if s.road["k"] != 0 or not MapData.drivable(s) or not Rect2(495, 120, 320, 150).has_point(m):
			continue
		for way in [[s.a, s.b, 1], [s.b, s.a, -1]]:
			if int(s.road.get("ow", 0)) * int(way[2]) < 0:
				continue
			var u: Vector2 = (way[0] as Vector2).direction_to(way[1])
			var side := Vector2(-u.y, u.x) * clampf(MapData.fitted_hw(s) * 0.3, 0.6, 1.25)
			var steps := ceili((way[0] as Vector2).distance_to(way[1]))
			for k in steps + 1:
				var p: Vector2 = (way[0] as Vector2).lerp(way[1], float(k) / steps) + side
				n += 1
				cast.transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.y)), MapData.at(p, 0.95))
				var found := space.intersect_shape(cast, 1)
				if not found.is_empty():
					bad += " (%.0f, %.0f) %s" % [p.x, p.y, found[0]["collider"].name]
				for w in [-0.8, 0.8]:
					var r: Vector2 = p + u.orthogonal() * w
					if q.tops.any(func(top): return Geometry2D.is_point_in_polygon(r, top)):
						bad += " (%.0f, %.0f) over the median" % [p.x, p.y]
	t._check(n > 600 and bad == "", "the traffic's lanes are free, %d places%s" % [n, bad.left(400)])
	# lamps and trees
	var bars: Array = preload("res://scripts/pasos_cebra.gd").new().crossings
	var over := func(p: Vector2, more: float) -> bool:
		return bars.any(func(z): return absf(z.along.dot(p - z.centre)) < 1.3 + more and absf(z.along.orthogonal().dot(p - z.centre)) < z.span() + more)
	bad = ""
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	var near2 := PhysicsShapeQueryParameters3D.new()
	near2.shape = ball
	for mast in q.masts:
		var p := Vector2(mast.global_position.x, mast.global_position.z)
		near2.exclude = [mast.get_rid()]
		near2.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 1.2)
		for hit: Dictionary in space.intersect_shape(near2, 4):
			bad += " (%.0f, %.0f) against %s" % [p.x, p.y, hit["collider"].name]
		if not g.world.lamp_bodies.any(func(l): return l["body"] == mast):
			bad += " (%.0f, %.0f) unlit" % [p.x, p.y]
		if over.call(p, 0.3):
			bad += " (%.0f, %.0f) on a crossing" % [p.x, p.y]
		if not q.tops.any(func(top): return Geometry2D.is_point_in_polygon(p, top)):
			bad += " (%.0f, %.0f) off the median" % [p.x, p.y]
	t._check(q.masts.size() == B.FAROLAS.size() and bad == "", "%d lamps on the median, clear, lit, off the crossings%s" % [q.masts.size(), bad])
	bad = ""
	for e: Array in q.planted:
		var p := Vector2(e[0], e[1])
		if MapData.road_edge_dist(p) < 0.8 or over.call(p, 0.6):
			bad += " (%.0f, %.0f) in the way" % [p.x, p.y]
		if not g.world.tree_info.any(func(o): return (o["p"] as Vector2).distance_to(p) < 0.1 and not o["down"]):
			bad += " (%.0f, %.0f) gone" % [p.x, p.y]
	t._check(q.planted.size() >= 55 and bad == "", "%d trees on the pavements%s" % [q.planted.size(), bad])
	var where := []
	for top: PackedVector2Array in q.tops:
		for z in bars:
			if absf(z.along.dot((top[1] - top[0]).normalized())) > 0.7 and z.span() + 0.5 > absf(z.along.orthogonal().dot((top[0] + top[2]) * 0.5 - z.centre)) \
					and minf(absf(z.along.dot(top[0] - z.centre)), absf(z.along.dot(top[1] - z.centre))) < 1.3:
				where.append(z.centre)
	t._check(where.is_empty(), "the median is open at the crossings %s" % str(where))
	_ways(t, g)
	await _over(t, g)

## the autopilot keeps to the one-way streets, and the rivals of the races to the road between the median and the kerb
func _ways(t, g) -> void:
	var ends := [Vector2(498.3, 158.1), Vector2(1000.0, 308.0), Vector2(647.3, 184.1), Vector2(837.2, 223.7)]
	var bad := ""
	var n := 0
	var before := 0
	for a: Vector2 in ends:
		for b: Vector2 in ends:
			if a == b:
				continue
			var ids: Array = g.traffic.route_nodes(a, b, true)
			if ids.size() < 2 or MapData.nodes[ids[-1]].distance_to(b) > 25.0:
				bad += " no way %s %s" % [a, b]
			for i in ids.size() - 1:
				n += 1
				if MapData.one_way_says(ids[i], ids[i + 1]) < 0:
					bad += " (%.0f, %.0f)" % [MapData.nodes[ids[i]].x, MapData.nodes[ids[i]].y]
			var old: Array = g.traffic.route_nodes(a, b)
			for i in old.size() - 1:
				before += int(MapData.one_way_says(old[i], old[i + 1]) < 0)
	t._check(n > 20 and bad == "", "the autopilot takes no one-way street the wrong way, %d stretches (the shortest way: %d of them)%s" % [n, before, bad])
	for r in g.xandro.ROUTES.size():
		var rd: Dictionary = g.xandro.get_route(r)
		g.xandro._measure_walls(rd)
		var pts: PackedVector2Array = rd["pts"]
		var closest := INF
		var turn := 0.0
		var in_it := 0
		for k in range(1, pts.size() - 1):
			if not Rect2(495, 120, 320, 150).has_point(pts[k]):
				continue
			in_it += 1
			turn = maxf(turn, absf((pts[k] - pts[k - 1]).angle_to(pts[k + 1] - pts[k])))
			var u := (pts[k + 1] - pts[k - 1]).normalized()
			for s in [[-1.0, rd["cl"][k]], [1.0, rd["cr"][k]]]:
				var p: Vector2 = pts[k] + Vector2(-u.y, u.x) * float(s[0]) * maxf(0.3, minf(rd["hw"][k], s[1]) - 1.05)
				for m: RigidBody3D in g.world.bulevar.masts:
					closest = minf(closest, p.distance_to(Vector2(m.global_position.x, m.global_position.z)))
		if in_it > 0:
			t._check(closest > 1.2 and turn < 2.4, "race «%s» by the boulevard, %d points: as far over as they go, %.1f m from its lamps; sharpest bend %d°" % [g.xandro.ROUTES[r]["id"], in_it, closest, int(rad_to_deg(turn))])

## a car driven slantwise over the median: it bumps, and goes on
func _over(t, g) -> void:
	var said := ""
	var ok := true
	for x: float in [605.0, 725.0]:
		for kmh: float in [20.0, 55.0]:
			var a := B.punto(x, 4.5)
			var u := (B.punto(x + 7.0, -4.0) - a).normalized()
			var c = load("res://scripts/car.gd").new()
			g.add_child(c)
			c.setup("z15", 0xe8e4d8, a, atan2(u.x, u.y))
			await t._frames(4)
			var v := kmh / 3.6
			var top := 0.0
			var there := false
			var tilt := 0.0
			for k in 300:
				if there:
					break
				c.drive(0.6, 0.0, false, true, 1.0 / 60.0)
				if Vector2(c.linear_velocity.x, c.linear_velocity.z).length() < v and k < 8:
					c.linear_velocity = Vector3(u.x * v, c.linear_velocity.y, u.y * v)
				await t.get_tree().physics_frame
				top = maxf(top, c.global_position.y - MapData.height(c.p))
				tilt = maxf(tilt, c.global_basis.y.angle_to(Vector3.UP))
				there = (c.p - a).dot(u) > 9.0
			said += " %d km/h %s (up %.2f, tilt %d°);" % [int(kmh), "over" if there else "STUCK", top, int(rad_to_deg(tilt))]
			ok = ok and there and tilt < 0.6
			c.queue_free()
			g.cars.erase(c)
			await t._frames(2)
	t._check(ok, "a car gets over the median:%s" % said)
	await _al_volante(t, g)

## the Edison's autopilot along it, and a patrol car after you with a car left standing in its lane (25 Dec 2026)
func _al_volante(t, g) -> void:
	var CarS = load("res://scripts/car.gd")
	var carril := func(x: float) -> Vector2: return Vector2(x, B._z(B.SUR, x))
	var was_phase: String = g.phase
	g.phase = "free"
	g.police.reset()
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	var a: Vector2 = carril.call(572.0)
	var u: Vector2 = a.direction_to(carril.call(582.0))
	var car = CarS.new()
	g.add_child(car)
	car.setup("edison", 0, a, atan2(u.x, u.y))
	await t._frames(10)
	g._enter_car(car)
	await t._frames(5)
	var goal: Vector2 = carril.call(760.0)
	g.target = goal
	g._toggle_autopilot()
	await t._frames(3)
	var hp: float = car.hp
	var took := 0.0
	while g.autopilot != null and took < 60.0:
		await t.get_tree().physics_frame
		g.target = goal
		took += 1.0 / Engine.physics_ticks_per_second
	t._check(g.autopilot == null and car.p.distance_to(goal) < 18.0 and car.hp >= hp - 1.0, "the autopilot goes along the boulevard: %.0f m off after %.0f s, %.0f hp lost" % [car.p.distance_to(goal), took, hp - car.hp])
	g.target = null
	g.autopilot = null
	# the patrol car
	var at: Vector2 = carril.call(735.0)
	car.repair()
	car.place(at, atan2(u.x, u.y))
	var block = CarS.new()
	g.add_child(block)
	block.setup("panda", 0xd9643a, carril.call(690.0), atan2(u.x, u.y))
	block.park()
	await t._frames(10)
	g.police.reset()
	g.police.add_heat(250.0)
	g.police.arrive()
	while g.police.cops.size() > 1:
		g.police.cops.pop_back()["car"].queue_free()
	var chaser = g.police.cops[0]["car"]
	chaser.place(carril.call(645.0), atan2(u.x, u.y))
	var reached := 0.0
	while reached < 20.0 and chaser.p.distance_to(car.p) >= 9.0:
		await t.get_tree().physics_frame
		g.police.heat = 100.0
		g.police.bust_t = 0.0
		reached += 1.0 / Engine.physics_ticks_per_second
		if fmod(reached, 2.0) < 1.0 / Engine.physics_ticks_per_second:
			print("  the patrol car at %.1f s: %s, %.0f km/h" % [reached, str(chaser.p), chaser.forward_speed() * 3.6])
	t._check(chaser.p.distance_to(car.p) < 9.0, "and a patrol car gets to you along it past a car left in the lane, in %.1f s" % reached)
	g.police.reset()
	g._exit_car()
	await t._frames(3)
	for c in [car, block]:
		c.queue_free()
		g.cars.erase(c)
	g.traffic._spawn_t = 3.0
	g.phase = was_phase
