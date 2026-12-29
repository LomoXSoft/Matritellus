extends RefCounted
var g_
## The empty streets of the Curtidores estate (curtidores_calles.gd): python tools/run_tests.py lote=curtidores-calles
const S := preload("res://scripts/curtidores_calles.gd")
const VIAS := ["a", "b", "c", "s"]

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
	var list: Array = g.world.curtidores_calles
	t._check(list.size() == S.PARTES_PN.size(), "its %d parts stand" % list.size())
	if list.size() != S.PARTES_PN.size():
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
	print("CURTIDORES%s" % line)
	t._check(total < 260, "it is drawn with %d meshes:%s" % [total, line])
	# the section, every nine metres: concrete level with the road, the pavement a step up and really there, bare earth behind
	var bad := ""
	var n := 0
	for via: String in VIAS:
		for r: Array in S.ORILLAS[via]:
			var k := float(r[2])
			var s := float(r[0]) + 2.0
			while s < float(r[1]) - 1.0:
				n += 1
				var strip: Vector2 = S.pn(via, s, k * 4.8)
				var walk: Vector2 = S.pn(via, s, k * 7.2)
				if absf(MapData.foot(strip) - MapData.height(strip)) > 0.03 or MapData.sunk(strip) < -0.012:
					bad += " strip %s %.0f (%.2f, sunk %.3f)" % [via, s, MapData.foot(strip) - MapData.height(strip), MapData.sunk(strip)]
				if absf(MapData.foot(walk) - MapData.height(walk) - S.ALZA) > 0.03:
					bad += " pavement %s %.0f (%.2f)" % [via, s, MapData.foot(walk) - MapData.height(walk)]
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(walk, 0.6), MapData.at(walk, -0.5), 1))
				if hit.is_empty() or absf(float(hit["position"].y) - MapData.height(walk) - S.ALZA) > 0.04:
					bad += " pavement not solid %s %.0f" % [via, s]
				s += 9.0
	t._check(n > 120 and bad == "", "the strip and the pavement are at their height at %d spots%s" % [n, bad.left(500)])
	# what stands: clear of the road and of the concrete, no lamp twice, and the lamps' heads over the road's edge
	bad = ""
	var n_lamps := 0
	var n_feet := 0
	for q in list:
		for p: Vector2 in q.feet:
			n_feet += 1
			if MapData.road_edge_dist(p) < 2.2:
				bad += " foot (%.1f, %.1f) %.2f" % [p.x, p.y, MapData.road_edge_dist(p)]
		for m: RigidBody3D in q.masts:
			n_lamps += 1
			var at := Vector2(m.global_position.x, m.global_position.z)
			for l: Dictionary in g.world.lamp_bodies:
				if l["body"] == m:
					if MapData.road_edge_dist(Vector2(l["at"].x, l["at"].z)) > 1.9:
						bad += " head (%.1f, %.1f)" % [l["at"].x, l["at"].z]
				elif Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(at) < 12.0:
					bad += " twin (%.1f, %.1f)" % [at.x, at.y]
	t._check(n_lamps == 40 and bad == "", "%d lamps and %d posts, all behind the concrete%s" % [n_lamps, n_feet, bad.left(400)])
	bad = ""
	for c: Array in S.CASETAS:
		var m: Vector2 = S.pn(c[0], absf(c[1]), signf(c[1]) * 9.55)
		var o: Vector2 = S.pn(c[0], absf(c[1]), signf(c[1]) * 7.2)
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(o, 1.0), MapData.at(m, 1.0), 1)).is_empty():
			bad += " open %s %.0f" % [c[0], c[1]]
	for via: String in VIAS:
		for s in S.ARMARIOS[via]:
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(S.pn(via, absf(s), signf(s) * 7.4), 0.9), MapData.at(S.pn(via, absf(s), signf(s) * S.VALLADO), 0.9), 1)).is_empty():
				bad += " open box %s %.0f" % [via, s]
	t._check(bad == "", "the huts and the meter boxes are solid%s" % bad.left(300))
	# the crossings: where the arrows and stop lines expect them, and none painted twice
	var painted: Array = preload("res://scripts/pasos_cebra.gd").new().crossings        # (the world lets its own go once built)
	bad = ""
	for z: Array in S.BOCAS:
		var p: Vector2 = S.pn(z[0], z[1])
		var near := INF
		for c in painted:
			near = minf(near, (c.centre as Vector2).distance_to(p))
		if near > 0.7:
			bad += " %s %.0f: the nearest at %.1f m" % [z[0], z[1], near]
	for z: Array in S.PASOS_PN:
		for c in painted:
			if (c.centre as Vector2).distance_to(S.pn(z[0], z[1])) < 4.0:
				bad += " %s %.0f twice" % [z[0], z[1]]
	t._check(bad == "", "%d crossings with their stop lines%s" % [S.BOCAS.size() + S.PASOS_PN.size(), bad])
	# the saffron seller of this street (azafran.gd) still has the room they stand in
	bad = ""
	var seller: Vector2 = g.azafran.spots[1]
	for q in list:
		for p: Vector2 in q.feet:
			if p.distance_to(seller) < 1.2:
				bad += " post (%.1f, %.1f)" % [p.x, p.y]
	for s in S.ARMARIOS["c"]:
		if S.pn("c", absf(s), signf(s) * S.VALLADO).distance_to(seller) < 1.2:
			bad += " box %.0f" % s
	t._check(bad == "" and MapData.road_edge_dist(seller) > 0.3, "the saffron seller has room at (%.1f, %.1f)%s" % [seller.x, seller.y, bad])
	# ways: the four streets, both pavements of each, and across the kerb
	bad = ""
	var n_ways := 0
	for via: String in VIAS:
		var ways: Array = [[8.0, S.largo_pn(via) - 6.0, 0.0]]
		for r: Array in S.ORILLAS[via]:
			ways.append([float(r[0]) + 1.0, float(r[1]) - 1.0, float(r[2]) * 7.25])
			ways.append([float(r[0]) + 1.0, float(r[1]) - 1.0, float(r[2]) * 4.85])
		for w: Array in ways:
			n_ways += 1
			var s: float = w[0]
			while s < float(w[1]) - 0.5:
				var e := minf(s + 12.0, w[1])
				var hit: String = await _corta(t, space, S.pn(via, s, w[2]), S.pn(via, e, w[2]))
				if hit != "":
					bad += " %s %.0f-%.0f at %.1f: %s" % [via, s, e, w[2], hit]
				s = e
	t._check(bad == "", "%d ways are open%s" % [n_ways, bad.left(500)])
