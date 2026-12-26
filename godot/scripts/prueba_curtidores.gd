extends RefCounted
## The yards of the naves behind the north end of the old road (curtidores.gd and the houses cur_*):
## python tools/run_tests.py lote=curtidores
const C := preload("res://scripts/curtidores.gd")
const CASAS := ["cur_1", "cur_2", "cur_3", "cur_4", "cur_5", "cur_6", "cur_7", "cur_8", "cur_9", "cur_9b", "cur_10", "cur_11"]

func run(t, g) -> void:
	var q = g.world.curtidores
	t._check(q != null, "the yards of the naves stand")
	if q == null:
		return
	g.menu.close()
	await t._frames(6)
	var ids := {}
	for h: Dictionary in MapData.houses:
		ids[h.id] = h
	var bad := ""
	for id: String in CASAS:
		if not ids.has(id):
			bad += " " + id
	t._check(bad == "", "the twelve bodies are on the map%s" % bad)
	print("CURTIDORES %d lengths of fence, %d boards, %d lamps, %d meshes" % [q.fences, q.boards, q.masts.size(), q.find_children("*", "MeshInstance3D", true, false).size()])
	t._check(q.boards == 7 and q.masts.size() == C.LUCES.size(), "boards and lamps (%d, %d)" % [q.boards, q.masts.size()])
	# nothing of the yards stands on the asphalt
	bad = ""
	for r: Array in q.runs:
		for k in 5:
			var p: Vector2 = (r[0] as Vector2).lerp(r[1], k / 4.0)
			if MapData.road_edge_dist(p) < 0.4:
				bad += " (%.1f, %.1f)" % [p.x, p.y]
	for p: Vector2 in q.feet:
		if MapData.road_edge_dist(p) < 0.3:
			bad += " foot (%.1f, %.1f)" % [p.x, p.y]
	t._check(bad == "", "fences and lamps are off the asphalt%s" % bad.left(300))
	# a car goes in at every way in
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var cast := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.5
	cast.shape = ball
	cast.collision_mask = 1 | 8
	bad = ""
	for p: Vector2 in q.ways_in:
		cast.transform = Transform3D(Basis(), MapData.at(p) + Vector3.UP * 1.0)
		for hit: Dictionary in space.intersect_shape(cast, 2):
			bad += " (%.0f, %.0f):%s" % [p.x, p.y, hit["collider"].name]
	t._check(bad == "" and q.ways_in.size() == 7, "the ways in are open (%d)%s" % [q.ways_in.size(), bad.left(300)])
	# no board says a real name: only these words
	bad = ""
	for l: Label3D in q.find_children("*", "Label3D", true, false):
		if not l.text in ["TALLER MECÁNICO", "CAMBIO DE NEUMÁTICOS", "CHAPA", "Y PINTURA", "COCHES DE OCASIÓN", "NEUMÁTICOS", "COMPRAVENTA", "DE COCHES", "PRODUCTOS", "DE LIMPIEZA", "AZAFRÁN"]:
			bad += " " + l.text
	t._check(bad == "", "the boards say only what is sold%s" % bad)
