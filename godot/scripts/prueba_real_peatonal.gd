extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.player.visible = false
	g.player.p = MapData.nodes[779]
	g.player.sync()
	await t._frames(18)
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var rc = g.world.get("real_cruce")
	t._check(rc != null,"Real peatonal | crossing loaded")
	if rc == null:
		return
	var route := PackedVector2Array([MapData.nodes[778],MapData.nodes[779],MapData.nodes[452]])
	var stones := PackedVector2Array()
	# Inspect the actual batch. The pale courses are the only strips
	# at this relief offset, including on the two sides of the bend.
	for mesh in rc.get_children():
		if mesh is MeshInstance3D:
			for vertex: Vector3 in mesh.mesh.get_faces():
				var v: Vector3 = mesh.transform * vertex + rc.position
				var p := Vector2(v.x,v.z)
				if absf(v.y-MapData.height(p)-preload("res://scripts/real_peatonal.gd").STONE_Y)<.001:
					stones.append(p)
	for offset in [-1.0,0.0,1.0]:
		var path: PackedVector2Array = rc._side(route,absf(offset),signf(offset))
		var trip := [path[0],path[1],path[2],path[1],path[0]]
		var clear: bool = survey._walk_body(g.player,trip)
		if not clear:
			_locate(g.player,trip)
		t._check(clear,
			"Real peatonal | both ways at %.1f m"%offset)
		var contacts := 0
		var gaps := 0
		for i in 2:
			var a := path[i]
			var b := path[i+1]
			var steps := ceili(a.distance_to(b)/.12)
			for k in steps:
				var p := a.lerp(b,k/float(steps))
				if absf(MapData.sunk(p))>.001 or absf(MapData.foot(p)-MapData.height(p))>.05:
					contacts += 1
				if offset == 0.0 or p.distance_to(route[0])<7.3 or p.distance_to(route[2])<6.0:
					continue
				var expected: Vector2 = p-a.direction_to(b).orthogonal()*offset*(rc.MINE-1.0-rc.ROW*.5)
				var found := false
				for q in stones:
					if expected.distance_squared_to(q)<.36*.36:
						found = true
						break
				if not found:
					gaps += 1
		t._check(contacts==0,"Real peatonal | ground at %.1f m (%d differences)"%[offset,contacts])
		if offset != 0.0:
			t._check(gaps==0,"Real peatonal | continuous granite at side %.1f (%d gaps)"%[offset,gaps])
	await t._real_cruce_checks()
	await t._real_palma_checks()
	t._real_torre_checks()
	t._real_dany_checks()
	t._real_marcos_checks()
	t._real_corral_checks()
	t._real_casona_checks()
	await t._real_ladrillo_checks()
	await t._real_porton_checks()
	await t._real_parroquia_checks()
	await t._real_garra_checks()

func _locate(player,trip: Array) -> void:
	var pose: Transform3D = player.global_transform
	for i in trip.size()-1:
		var a: Vector2 = trip[i]
		var b: Vector2 = trip[i+1]
		var hit := KinematicCollision3D.new()
		var steps := ceili(a.distance_to(b)/.14)
		for k in steps:
			var p := a.lerp(b,k/float(steps))
			pose.origin = Vector3(p.x,MapData.foot(p)+player.CLEAR,p.y)
			if player.test_move(pose,Vector3(b.x-a.x,0,b.y-a.y)/steps,hit,.001,true):
				var body = hit.get_collider()
				print("Real obstruction ",p," at ",hit.get_position()," ",body.get_path()," layer ",body.collision_layer)
				break
