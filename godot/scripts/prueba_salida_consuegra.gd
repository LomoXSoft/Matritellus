extends RefCounted

func run(t,g,shots: bool) -> void:
	var road = g.world.avenida_terradas
	var r = road.exit_road
	t._check(r!=null and r.splitters.size()==3,"CM-400, all three arms")
	if r==null:
		return
	t._check(r.points[0].distance_to(road.spot(303,road._mid(303)))<0.02 and r.distance[-1]>183,"connected to end of existing avenue")
	var gap := 100.0
	for p in r.signs+r.yields:
		gap = minf(gap,MapData.road_edge_dist(p))
	t._check(r.signs.size()==3 and r.yields.size()==3 and gap>0.38,"traffic signs clear of the road %.2f"%gap)
	var trees: Array = r.grove+r.olives
	var verge := 100.0
	for tree in trees:
		verge = minf(verge,MapData.road_edge_dist(Vector2(tree[0],tree[1])))
	t._check(verge>1.5 and r.grove.size()>24 and r.olives.size()>55,"grove %d and olive trees %d, clearance %.2f"%[r.grove.size(),r.olives.size(),verge])
	var closest := 100.0
	for j in 128:
		closest = minf(closest,MapData.road_edge_dist(r.HUB+Vector2.from_angle(j*TAU/128)*r.RADIUS))
	t._check(closest>0.61,"central kerb inside lane by %.2f m"%closest)
	var standing := true
	for i in range(r.first_tree,r.first_tree+trees.size()):
		var tree: Dictionary = g.world.tree_info[i]
		standing = standing and not tree.down and not tree.shape.disabled and (not shots or tree.lm.get_instance_transform(tree.leaf_i).origin.y>MapData.height(tree.p))
	t._check(standing,"roadside trees stay visible after indoor vegetation culling")
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var free := true
	var rails_clear := true
	for i in r.points.size()-1:
		for side in [-1,1]:
			var n: Vector2 = r.points[i].direction_to(r.points[i+1]).orthogonal()*side*1.35
			var low := PhysicsRayQueryParameters3D.create(MapData.at(r.points[i]+n,0.57),MapData.at(r.points[i+1]+n,0.57))
			if not space.intersect_ray(low).is_empty():
				rails_clear = false
			if t._parcel_wall(space,r.points[i]+n,r.points[i+1]+n):
				free = false
	t._check(rails_clear,"guardrails clear both lanes up to the splitter")
	t._check(free,"clear road on both sides of the curve")
	t._check(r.heads.size()==7,"central four-way lamp and three lamps on bend")
	var captions := []
	for m in r.get_children():
		if m is Label3D:
			captions.append(m.text)
	for town in ["MADRIDEJOS","CONSUEGRA","CAMUÑAS","Toledo","Tomelloso","Madrid","Córdoba"]:
		t._check(captions.has(town),"destination: "+town)
	for leg: Vector2 in r.LEGS:
		var u: Vector2 = r.HUB.direction_to(leg)
		var island: PackedVector2Array = r.splitters[r.LEGS.find(leg)]
		for side: int in [-1,1]:
			var n := Vector2(-u.y,u.x)*side
			var edge := island[0 if side<0 else 1]
			var inner := edge+n*1.72
			var outside := leg+n*1.8
			t._check(not t._parcel_wall(space,outside,inner) and not t._parcel_wall(space,inner,inner-u*5),"free lane %d via %s"%[side,leg])
	t._check(not t._parcel_wall(space,r.FORK,Vector2(-916.4,255.6)),"turn onto old alignment still clear")
	# Follow the exact one-way polylines, including the traffic's right-hand offset.
	for id in [284,586,584,585,587,588,589]:
		var nodes: PackedInt32Array = MapData.roads[id].p
		var clear := true
		for j in nodes.size()-1:
			var a: Vector2 = MapData.nodes[nodes[j]]
			var b: Vector2 = MapData.nodes[nodes[j+1]]
			var seg = MapData.seg_between(nodes[j],nodes[j+1])
			var lane := clampf(MapData.fitted_hw(seg)*0.3,0.6,1.25)
			for offset: float in [-0.91,0.0,0.91]:
				var right := b.direction_to(a).orthogonal()*(lane+offset)
				var ray := PhysicsRayQueryParameters3D.create(MapData.at(a+right,0.57),MapData.at(b+right,0.57))
				if not space.intersect_ray(ray).is_empty():
					clear = false
		t._check(clear,"traffic clearance on arm/ring %d"%id)
	if not shots:
		return
	g.menu.close()
	g.hud.play_ui.visible = false
	g.chavisca = false
	g.set_rain(false,1e9)
	g.set_time(13.45)
	g.phase = "selfshot"
	g.player.visible = false
	await _photo(t,g,"bifurcacion",Vector2(-868,244),2.65,Vector2(-920,267),1.53,54)
	await _photo(t,g,"curva",Vector2(-918,259),10.85,Vector2(-967,309),1.82,59)
	await _photo(t,g,"llegada",Vector2(-985,328),2.1,Vector2(-1011,369),1.57,50)
	await _photo(t,g,"isleta",Vector2(-1002.35,349.3),2.83,Vector2(-1013,377),1.23,54)
	await _photo(t,g,"glorieta",Vector2(-1014,383),72,Vector2(-1014,378),0,59)
	await _photo(t,g,"tramo",Vector2(-949,323),154,Vector2(-949,309),0,72)
	await _photo(t,g,"pueblo",Vector2(-992,335),4.4,Vector2(-950,291),1.4,56)
	await _photo(t,g,"oeste",r.HUB+Vector2(-6,-9),2.42,r.HUB+Vector2(-22,-4),2.07,36)
	await _photo(t,g,"este",r.HUB+Vector2(-2,12),2.54,r.HUB+Vector2(18,13),2.02,34)
	await _photo(t,g,"madridejos",r.HUB+Vector2(11,-4),2.46,r.HUB+Vector2(13,-19),1.91,42)
	await _photo(t,g,"turismo",Vector2(-1001,363),2.3,Vector2(-993,350),2.26,39)
	g.set_time(23)
	await _photo(t,g,"noche",Vector2(-999,349),6.76,r.HUB,3.26,52)
	g.set_time(13.45)
	g.player.visible = true
	g.phase = "free"

func _photo(t,g,id: String,eye: Vector2,h: float,aim: Vector2,y: float,angle: float) -> void:
	g.player.p = eye
	g.player.sync()
	g.cam.global_position = MapData.at(eye,h)
	g.cam.look_at(MapData.at(aim,y))
	g.cam.fov = angle
	g.lights.tick(0.55,aim)
	await t._shot("salida_"+id)
