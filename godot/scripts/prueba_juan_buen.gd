extends RefCounted
## Juan XXIII and Buen Suceso (juan_buen.gd): python tools/run_tests.py lote=juan-buen
const S := preload("res://scripts/juan_buen.gd")

func run(t, g) -> void:
	var list: Array = g.world.juan_buen
	t._check(list.size() == S.PARTES_JB.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_JB.size():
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
	print("JUANBUEN%s" % line)
	t._check(total < 160, "it is drawn with %d meshes:%s" % [total, line])
	var walls := 0
	for m in MapData.walls:
		for i in range(0, m.size() - 6, 7):
			if S.quita_jb(Vector4(m[i], m[i + 1], m[i + 2], m[i + 3])):
				walls += 1
	t._check(walls == 6, "the automatic faces it stands for are where the map has them (%d)" % walls)
	# every wall: solid, off the asphalt
	var bad := ""
	var n_runs := 0
	for q in list:
		for r: Array in q.runs:
			n_runs += 1
			var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
			for k: float in [0.08, 0.5, 0.92]:
				var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.8), MapData.at(m - n, 0.8), 1)).is_empty():
					bad += " open (%.1f, %.1f)" % [m.x, m.y]
				if MapData.road_edge_dist(m) < 0.6:
					bad += " on the road (%.1f, %.1f)" % [m.x, m.y]
	if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(Vector2(612.4, -348.6), 1.0), MapData.at(Vector2(612.1, -351.4), 1.0), 1)).is_empty():
		bad += " a way in by the brick house"
	t._check(n_runs >= 45 and bad == "", "%d stretches of wall, solid and off the road%s" % [n_runs, bad.left(400)])
	# both streets are driven, and the lanes and the winery's mouth are open
	bad = ""
	var ways: Array = []
	for d: float in [-2.0, 2.0]:
		ways.append([S.bs(496.0 + 24.0, d), S.bs(568.0, d), S.bs(600.0, d), S.bs(660.0, d)])
		ways.append([Vector2(516.1 + d, -331.0), Vector2(530.4 + d, -412.8), Vector2(535.0 + d, -439.0)])
		ways.append([Vector2(515.0 + d, -323.0), Vector2(507.3 + d, -278.0)])
	ways.append([Vector2(524.0, -379.2), Vector2(512.0, -377.9), Vector2(490.0, -374.9), Vector2(479.0, -372.6)])
	ways.append([Vector2(531.0, -422.6), Vector2(507.0, -420.8), Vector2(480.0, -418.9)])
	ways.append([Vector2(512.0, -379.0), Vector2(508.0, -389.0)])
	ways.append([Vector2(535.0, -440.6), Vector2(545.0, -440.6)])
	for wy: Array in ways:
		for i in range(1, wy.size()):
			if t._parcel_wall(space, wy[i - 1], wy[i]):
				bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [wy[i - 1].x, wy[i - 1].y, wy[i].x, wy[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# lamps and poles: off the asphalt, clear of the walls
	bad = ""
	var n_feet := 0
	for q in list:
		for p: Vector2 in q.feet:
			n_feet += 1
			if MapData.road_edge_dist(p) < 0.25:
				bad += " road (%.1f, %.1f)" % [p.x, p.y]
			for q2 in list:
				for r: Array in q2.runs:
					if Geometry2D.get_closest_point_to_segment(p, r[0], r[1]).distance_to(p) < 0.12:
						bad += " wall (%.1f, %.1f)" % [p.x, p.y]
	t._check(n_feet == 15 and bad == "", "%d lamps, poles and signs, each in its place%s" % [n_feet, bad])
	# feet, wheels and what is seen agree on the ground laid
	bad = ""
	for q: Array in [[Vector2(505.0, -377.2), 0.02], [Vector2(510.0, -421.5), 0.02], [Vector2(594.0, -352.0), 0.03], [Vector2(586.0, -352.0), 0.012], [Vector2(654.0, -338.0), 0.03]]:
		var up: float = MapData.foot(q[0]) - MapData.height(q[0])
		if absf(up - float(q[1])) > 0.03:
			bad += " (%.1f, %.1f) %.3f" % [q[0].x, q[0].y, up]
	t._check(bad == "", "the ground laid is where the feet go%s" % bad)
	# the heap: higher than the wall in front of it, too steep at its edge to be climbed, solid
	var top := 0.0
	var gentle := ""
	for v: Array in list[1].monte:
		var mid: Vector3 = ((v[0] as Vector3) + v[1] + v[2]) / 3.0
		var up := mid.y - MapData.height(Vector2(mid.x, mid.z))
		top = maxf(top, up)
		var nn: Vector3 = ((v[1] as Vector3) - v[0]).cross((v[2] as Vector3) - v[0]).normalized()
		if up > 0.8 and up < 2.2 and rad_to_deg(acos(absf(nn.y))) < 45.0:
			gentle += " (%.1f, %.1f) %.0f" % [mid.x, mid.z, rad_to_deg(acos(absf(nn.y)))]
	var c := Vector2(548.0, -380.0)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(c, 9.0), MapData.at(c, 0.3), 1))
	t._check(top > 4.0 and top < 5.2 and not hit.is_empty() and gentle.count("(") < 12, "the heap is %.1f m high, solid; %d soft spots on its flank%s" % [top, gentle.count("("), gentle.left(200)])
	var turba := PackedVector2Array(preload("res://scripts/industrial_antigua.gd").TURBA)
	bad = ""
	for v: Array in list[1].monte:
		for p: Vector3 in v:
			if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), turba) and p.y > MapData.height(Vector2(p.x, p.z)) + 0.6:
				bad += " (%.1f, %.1f)" % [p.x, p.z]
	t._check(bad == "", "it keeps off the peat yard next to it%s" % bad.left(200))
	# the bins, the towers, the words
	var bins := 0
	for e: Array in g.world.extra_props:
		if e[0] == "container" and (e[1] as Vector2).x > 528.0 and (e[1] as Vector2).x < 545.0 and (e[1] as Vector2).y < -335.0 and (e[1] as Vector2).y > -345.0:
			bins += 1
	t._check(bins == 6 and list[2].torres.size() == 1 and list[3].torres.size() == 1, "%d bins, two electricity towers" % bins)
	var said: Array = []
	for q in list:
		for l in q.find_children("*", "Label3D", true, false):
			said.append((l as Label3D).text)
	t._check(said.size() == 3, "what is written: %s" % ", ".join(said))
