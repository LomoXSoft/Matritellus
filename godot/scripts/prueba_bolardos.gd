extends RefCounted
## The pavements and bollards of the Teniente Infante (tinf_bolardos.gd): python tools/run_tests.py lote=bolardos
const S := preload("res://scripts/tinf_bolardos.gd")

func run(t, g) -> void:
	var q = g.world.tinf_bolardos
	t._check(q != null, "the pavements of the Teniente Infante are laid")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	print("BOLARDOS %.0f m2, %d pieces, %d meshes, %d bollards" % [q.area, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.bollards.size()])
	# the kerbs take nothing of the street's own width, nor do the cars touch them
	var seg = MapData.road_edge_dist(S.en(30.0, 0.0))
	var hw := 0.0
	if MapData.road_hit != null:
		hw = MapData.fitted_hw(MapData.road_hit)
	t._check(hw > 0.0 and hw <= S.HALF + 0.01, "the carriageway keeps its width: %.2f m to each side, the kerbs %.2f m off the middle" % [hw, S.HALF])
	t._check(S.HALF - clampf(hw * 0.3, 0.6, 1.25) - 0.95 > 0.4, "a car in its lane passes %.2f m off the kerb" % (S.HALF - clampf(hw * 0.3, 0.6, 1.25) - 0.95))
	# every bollard was made, stands on the pavement and leaves room to pass by the fronts
	var bad := ""
	var gap := 99.0
	var ball := CapsuleShape3D.new()
	ball.radius = 0.24
	ball.height = 1.5
	var here := PhysicsShapeQueryParameters3D.new()
	here.shape = ball
	here.collision_mask = 1 | 8 | 16      # (16: the street furniture, props.gd: only whoever is on foot bumps into it)
	for p: Vector2 in q.bollards:
		if not Geometry2D.is_point_in_polygon(p, q.aceras[0]):
			bad += " (%.1f, %.1f) off it" % [p.x, p.y]
		here.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 0.95)
		if space.intersect_shape(here, 4).filter(func(h): return h["collider"] is RigidBody3D).is_empty():
			bad += " (%.1f, %.1f) not made" % [p.x, p.y]
		var ring: PackedVector2Array = q.aceras[0]
		for k in range(ring.size()):
			var c := Geometry2D.get_closest_point_to_segment(p, ring[k], ring[(k + 1) % ring.size()])
			if (c - p).dot(S.en(0.0, 1.0) - S.en(0.0, 0.0)) > 0.2:
				gap = minf(gap, c.distance_to(p))
	t._check(q.bollards.size() == 14 and bad == "", "%d bollards on the south pavement%s" % [q.bollards.size(), bad])
	bad = ""
	for s: float in S.BOLARDOS:
		for d: Array in S.PUERTAS:
			if s > d[0] - 0.2 and s < d[1] + 0.2:
				bad += " %.1f" % s
	var bs = g.world.get("bancosancho")
	if bs != null:                           # (the two doors you go in by, from where that place has them: a body fits there)
		for at: Vector2 in [bs.door, bs.bank_door]:
			for p: Vector2 in q.bollards:
				if p.distance_to(at) < 0.9:
					bad += " (%.1f, %.1f) %.2f m from a way in" % [p.x, p.y, p.distance_to(at)]
	t._check(bad == "", "no bollard before a door%s" % bad)
	t._check(gap > 0.5, "%.2f m between a bollard and the front at the nearest" % gap)
	# nobody is stopped: along the middle of the street, and along the lines the neighbours walk
	bad = ""
	ball.radius = 0.9
	ball.height = 1.9
	for s in range(12, 122):
		here.transform = Transform3D(Basis(), MapData.at(S.en(s * 0.5, 0.0)) + Vector3.UP * 1.15)
		for hit: Dictionary in space.intersect_shape(here, 4):
			if hit["collider"] is StaticBody3D or hit["collider"] is RigidBody3D:
				bad += " %.1f %s" % [s * 0.5, hit["collider"].name]
	t._check(bad == "", "nothing stands down the street%s" % bad.left(300))
	ball.radius = 0.38                       # (a neighbour's body, chara.gd, on the very line game.gd gives them)
	ball.height = 1.5
	var room: float = 2.7
	for i in range(MapData.nodes.size()):
		if MapData.nodes[i].distance_to(S.TO) < 0.3:
			room = minf(5.3, float(MapData.clr[i]))
	var off := clampf(hw + 0.9, 0.9, maxf(0.9, room - 0.55))
	var u := (S.TO - S.FROM).normalized()
	for sg: float in [1.0, -1.0]:
		bad = ""
		var south: bool = (Vector2(-u.y, u.x) * sg).y > 0.0
		var pts: Array = MapData.walk_line(S.FROM, S.TO, off * sg, 4.6)
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			for k in range(int(a.distance_to(b) / 0.4) + 1):
				var p := a.move_toward(b, k * 0.4)
				here.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 0.95)
				for hit: Dictionary in space.intersect_shape(here, 6):
					var c: Vector3 = hit["collider"].global_position
					if q.bollards.any(func(b): return b.distance_to(Vector2(c.x, c.z)) < 0.05):      # (real_entrada.gd's two by the bank's corner are brushed, as they were before)
						bad += " (%.1f, %.1f)" % [p.x, p.y]
		t._check(pts.size() >= 2 and bad == "", "the neighbours pass clear of the furniture on the %s side (%d points)%s" % ["south" if south else "north", pts.size(), bad.left(300)])
	# it goes right up to the wall you see at the foot of the houses: no asphalt between the two
	bad = ""
	for s in range(13, 126):
		for lado in [0, 1]:
			var dir := 1.0 if lado == 0 else -1.0
			var from := S.en(s * 0.5, 1.5 * dir)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(from) + Vector3.UP * 0.3, MapData.at(S.en(s * 0.5, 6.0 * dir)) + Vector3.UP * 0.3, 1)
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or (lado == 1 and s < 19):
				continue
			var wall: float = Vector2(hit["position"].x, hit["position"].z).distance_to(S.en(s * 0.5, 0.0))
			if not Geometry2D.is_point_in_polygon(S.en(s * 0.5, (wall - 0.04) * dir), q.aceras[lado]):
				bad += " %.1f %s (wall %.2f m off)" % [s * 0.5, "south" if lado == 0 else "north", wall]
	if bs != null:                           # (the bank's house: what you bump into there is the map's line, that of its upper floors; its ground floor is behind)
		for k in range(1, 62):
			var foot: Vector2 = bs.spot(k * 0.5, 0.04)
			if not Geometry2D.is_point_in_polygon(foot, q.aceras[0]):
				bad += " %.1f bank's" % (k * 0.5)
	t._check(bad == "", "the pavements reach the fronts%s" % bad.left(600))
	# whoever steps on it stands on it, not in it
	var up := 99.0
	for s in [10.0, 30.0, 45.0, 60.0]:
		var p := S.en(s, 2.75)
		MapData.sunk_eye = p
		MapData.sunk_eye_at = Engine.get_process_frames()
		up = minf(up, MapData.sunk(p))
	t._check(absf(up) < 0.02, "feet keep on the pavement (%.3f m)" % up)
