extends RefCounted
## The builders' yard of the Calle de las Monjas (almacen_monjas.gd): python tools/run_tests.py lote=almacen
const S := preload("res://scripts/almacen_monjas.gd")

func run(t, g) -> void:
	var q = g.world.almacen_monjas
	t._check(q != null, "it stands")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var draws := 0
	var tris := 0
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		draws += (mi as MeshInstance3D).mesh.get_surface_count()
		tris += (mi as MeshInstance3D).mesh.get_faces().size() / 3
	print("ALMACEN %.0f m2 laid, %d pieces, %d meshes, %d triangles" % [q.paved, q.pieces, draws, tris])
	t._check(draws < 60, "it is drawn with %d meshes" % draws)
	# the map still has the faces it draws in another way: the store's four and the shed's four
	var walls := 0
	for m in MapData.walls:
		for i in range(0, m.size() - 6, 7):
			if S.quita(Vector4(m[i], m[i + 1], m[i + 2], m[i + 3])):
				walls += 1
	t._check(walls == 8, "the automatic faces it stands for are where the map has them (%d)" % walls)
	# walled all round but for the gate
	var bad := ""
	for r: Array in q.runs:
		var n: Vector2 = ((r[1] as Vector2) - r[0]).normalized().orthogonal()
		for k: float in [0.1, 0.5, 0.9]:
			var m: Vector2 = (r[0] as Vector2).lerp(r[1], k)
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(m + n, 0.8), MapData.at(m - n, 0.8), 1)).is_empty():
				bad += " (%.1f, %.1f)" % [m.x, m.y]
			if MapData.road_edge_dist(m) < 0.5:
				bad += " on the road (%.1f, %.1f)" % [m.x, m.y]
	t._check(q.runs.size() >= 9 and bad == "", "%d stretches of wall, solid and off the road%s" % [q.runs.size(), bad])
	# a car drives in through the gate and to the back; one walks before the pallets, under the shed, along the street
	bad = ""
	var mouth: Vector2 = S.fr(9.45, 0.0)
	var ways: Array = [[S.fr(9.45, 4.5), mouth, Vector2(-534.5, -500.6), Vector2(-547.0, -502.9), Vector2(-560.0, -503.6)],
		[S.fr(8.5, 4.5), S.fr(8.5, 0.0), Vector2(-534.5, -499.4), Vector2(-547.0, -501.7)], [S.fr(10.4, 4.0), S.fr(10.4, 0.0), Vector2(-534.5, -501.8), Vector2(-547.0, -504.1)],
		[Vector2(-547.4, -501.0), Vector2(-547.4, -499.4), Vector2(-558.0, -500.8)], [S.fr(0.5, 1.2), S.fr(11.0, 1.2)], [Vector2(-535.4, -503.9), Vector2(-540.0, -503.9)]]
	for w: Array in ways:
		for i in range(1, w.size()):
			if t._parcel_wall(space, w[i - 1], w[i]):
				bad += " (%.0f, %.0f)-(%.0f, %.0f)" % [w[i - 1].x, w[i - 1].y, w[i].x, w[i].y]
	t._check(bad == "", "%d ways are open%s" % [ways.size(), bad])
	# feet, wheels and what is seen agree
	bad = ""
	for p: Vector2 in [mouth, S.fr(8.6, 1.4), Vector2(-534.5, -500.6), Vector2(-545.0, -502.5), Vector2(-558.0, -503.0), Vector2(-562.0, -500.9)]:
		var up: float = MapData.foot(p) - MapData.height(p)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(p, 0.9), MapData.at(p, -1.0)))
		var solid_up: float = (hit["position"].y - MapData.height(p)) if not hit.is_empty() else -9.0
		if absf(up - S.ALTO_M) > 0.03 or absf(solid_up + MapData._up(p) - S.ALTO_M) > 0.03:
			bad += " (%.1f, %.1f) %.3f %.3f" % [p.x, p.y, up, solid_up]
	t._check(bad == "", "feet, wheels and what is seen agree%s" % bad)
	# the stock: inside the yard, nothing in anything
	bad = ""
	var ring := PackedVector2Array(S.patio())
	for i in q.stock.size():
		var a: Array = q.stock[i]
		if not Geometry2D.is_point_in_polygon(a[0], ring):
			bad += " out (%.1f, %.1f)" % [a[0].x, a[0].y]
		for j in i:
			var b: Array = q.stock[j]
			if (a[0] as Vector2).distance_to(b[0]) < float(a[1]) + float(b[1]) - 0.1:
				bad += " together (%.1f, %.1f)" % [a[0].x, a[0].y]
	t._check(q.stock.size() == S.PALES.size() + S.MONTONES.size() + S.CUBETAS.size() and bad == "", "%d things in the yard, each in its place%s" % [q.stock.size(), bad])
	# the words: the trade alone
	var said: Array = []
	for l in q.find_children("*", "Label3D", true, false):
		said.append((l as Label3D).text)
	t._check(said.size() == 8, "the trade is painted on it: %s" % ", ".join(said))
	# the hidden saffron: once, unseen from the gate, and one walks from the gate to where it is taken
	var fl: Array = g.flowers.filter(func(f): return String(f.get("id", "")) == "almacen_monjas")
	bad = ""
	for s: float in [8.0, 9.45, 10.9]:
		for d: float in [0.3, 4.0]:
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(S.fr(s, d), 1.7), MapData.at(S.AZAFRAN, 0.8), 1)).is_empty():
				bad += " seen from %.1f, %.1f" % [s, d]
	var body := SphereShape3D.new()
	body.radius = 0.35
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = body
	cast.collision_mask = 1 | 8
	# (round the shed's last post, at -558.2, -501.7)
	var way: Array = [mouth, Vector2(-534.5, -500.6), Vector2(-547.0, -502.5), Vector2(-558.0, -503.2), Vector2(-561.6, -498.5), Vector2(-561.1, -493.0), Vector2(-562.2, -490.2), Vector2(-564.9, -490.2)]
	for i in range(1, way.size()):
		var n := ceili((way[i - 1] as Vector2).distance_to(way[i]) / 0.2)
		for k in n + 1:
			var p: Vector2 = (way[i - 1] as Vector2).lerp(way[i], float(k) / n)
			cast.transform = Transform3D(Basis(), MapData.at(p, 1.05))
			if not space.intersect_shape(cast, 1).is_empty():
				bad += " (%.1f, %.1f)" % [p.x, p.y]
	var near: float = (way[-1] as Vector2).distance_to(S.AZAFRAN)
	t._check(fl.size() == 1 and bool(fl[0].get("hidden", false)) and is_instance_valid(fl[0]["node"]) and near < 1.0 and bad == "", "one hidden saffron, not seen from the gate, taken from %.2f m%s" % [near, bad.left(300)])
