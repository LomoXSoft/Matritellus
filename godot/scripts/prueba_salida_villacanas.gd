extends RefCounted
## The way out by the Carretera de Villacañas (salida_villacanas.gd): python tools/run_tests.py salida-ne
const S := preload("res://scripts/salida_villacanas.gd")

func run(t, g) -> void:
	var parts: Array = g.world.salida_villacanas
	t._check(parts.size() == S.PARTES_S.size(), "its %d parts stand" % parts.size())
	if parts.size() != S.PARTES_S.size():
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for q in parts:
		print("SALIDA %s: %.0f m2 laid, %d pieces, %d meshes, %d lamps, %d trees" % [q.parte, q.paved, q.pieces, q.find_children("*", "MeshInstance3D", true, false).size(), q.masts.size(), q.trees_put.size()])
	var bad := ""
	for q in parts:
		for poly: PackedVector2Array in q.laid:
			for i in poly.size():
				for k: float in [0.0, 0.5]:
					var p := poly[i].lerp(poly[(i + 1) % poly.size()], k)
					var d := INF
					for i2 in range(1, S.EJE_S.size()):
						d = minf(d, Geometry2D.get_closest_point_to_segment(p, S.EJE_S[i2 - 1], S.EJE_S[i2]).distance_to(p))
					if d < 5.0:
						bad += " %s (%.1f, %.1f)" % [q.parte, p.x, p.y]
	t._check(bad == "", "the ground keeps off the road%s" % bad)
	# nothing solid within eight and a half metres of the road's middle, and every wall is
	var far := func(p: Vector2) -> float:
		var d := INF
		for i in range(1, S.EJE_S.size()):
			d = minf(d, Geometry2D.get_closest_point_to_segment(p, S.EJE_S[i - 1], S.EJE_S[i]).distance_to(p))
		return d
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
				var hit := false
				for h: float in [0.25, 1.0]:
					var y: float = MapData.height(m) + h
					for w: float in [1.0, -1.0]:
						var e := m - n * w
						var o := m + n * w
						hit = hit or not space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(o.x, y, o.y), Vector3(e.x, y, e.y))).is_empty()
				if not hit:
					bad += " %s (%.0f, %.0f)" % [q.parte, m.x, m.y]
				if far.call(m) < 8.4:
					bad += " near the road (%.0f, %.0f)" % [m.x, m.y]
		for e: Array in q.trees_put:
			if far.call(Vector2(e[0], e[1])) < 9.5:
				bad += " tree near the road (%.0f, %.0f)" % [e[0], e[1]]
		for p: Vector2 in q.feet:
			if far.call(p) < 8.4:
				bad += " foot near the road (%.0f, %.0f)" % [p.x, p.y]
	t._check(walls >= 14 and bad == "", "%d walls are solid, and nothing new stands by the road%s" % [walls, bad])
	bad = ""
	for o: float in [-7.9, -5.9, -4.0, 0.0, 4.0, 5.9, 7.9]:
		for k in 55:
			var a: Vector2 = S.v(12.0 + k * 3.0, o)
			var b: Vector2 = S.v(15.0 + k * 3.0, o)
			for h: float in [0.4, 1.0]:
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x, MapData.height(a) + h, a.y), Vector3(b.x, MapData.height(b) + h, b.y)))
				if not hit.is_empty() and hit.collider is Node and String(hit.collider.get_path()).contains("SalidaVillacanas"):
					bad += " (%.0f, %.0f)" % [a.x, a.y]
	t._check(bad == "", "the road and both pavements are clear of it from end to end%s" % bad)
	bad = ""
	var ways := [[S.v(60.0, -4.0), Vector2(640.0, -814.6), Vector2(656.4, -802.6), Vector2(668.0, -791.1), Vector2(676.8, -775.5), Vector2(689.4, -738.6)], [Vector2(668.0, -793.0), Vector2(672.0, -802.0), Vector2(684.0, -798.0), Vector2(697.0, -797.0)],
		[S.v(40.0, 15.2), S.v(64.0, 15.0), S.v(88.0, 15.0), S.v(99.0, 11.0), S.v(101.0, 4.0)], [S.v(80.0, -11.4), S.v(170.0, -11.4)], [S.v(116.0, 11.3), S.v(170.0, 11.3)]]
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [w[i - 1].x, w[i - 1].y, w[i].x, w[i].y]
	t._check(bad == "", "the paved way, the nave's yard, the asphalt behind the trees and the farm tracks are open%s" % bad)
	bad = ""
	for p: Vector2 in [Vector2(725.3, -779.6), Vector2(580.6, -872.0), S.v(78.0, 18.0), Vector2(629.0, -774.8), Vector2(698.9, -819.9), Vector2(723.2, -818.6), Vector2(685.5, -809.2)]:
		var any := false
		for a in 8:
			any = any or t._parcel_wall(space, p + Vector2.from_angle(a * PI / 4.0) * 28.0, p)
		if not any:
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	t._check(bad == "", "nave, shed, lorry, trailer and stacks are solid%s" % bad)
	# the map's own zebras keep their stripes to themselves
	bad = ""
	for s: float in S.BANDAS_S:
		for z: float in [4.6, 59.9, 69.1]:
			if s + 1.65 > z - 1.6 and s < z + 1.6:
				bad += " %.1f" % s
	t._check(bad == "", "the white bands miss the zebras%s" % bad)
	bad = ""
	for o: Dictionary in g.world.tree_info:
		var p: Vector2 = o["p"]
		if not o["down"] and (Geometry2D.is_point_in_polygon(p, PackedVector2Array(S.NAVE_S)) or Geometry2D.is_point_in_polygon(p, PackedVector2Array(S.COBERTIZO_S))):
			bad += " (%.0f, %.0f)" % [p.x, p.y]
	for q in parts:
		for e: Array in q.trees_put:
			if not g.world.tree_info.any(func(o): return not o["down"] and (o["p"] as Vector2).distance_to(Vector2(e[0], e[1])) < 0.3):
				bad += " missing (%.0f, %.0f)" % [e[0], e[1]]
	t._check(bad == "", "its bushes stand and no tree is in the way%s" % bad)
	if DisplayServer.get_name() == "headless":
		return
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = 75.0
	cam.far = 1200.0
	cam.make_current()
	for v: Array in [[S.v(20.0, -2.0), S.v(100.0, 4.0)], [S.v(130.0, 2.0), S.v(40.0, 2.0)], [Vector2(655.0, -802.0), Vector2(705.0, -795.0)]]:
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
		print("SALIDA draws from (%.0f, %.0f): %d with it, %d without" % [v[0].x, v[0].y, n[0], n[1]])
