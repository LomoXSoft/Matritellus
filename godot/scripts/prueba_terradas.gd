extends RefCounted

func run(t,g,shots: bool) -> void:
	await preload("res://scripts/prueba_avenida.gd").new().run(t,g,shots)
	if OS.get_cmdline_user_args().has("--avenida"):
		return
	var r = g.world.rotonda_terradas
	var b = g.world.cerveceria_terradas
	t._check(r != null and b != null,"island and bar built")
	if r==null or b==null:
		return
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.chavisca = false
	g.set_rain(false,1e9)
	g.player.p = b.spot(3.14,10.05)
	g.player.sync()
	g.set_time(13.5)
	await t._frames(14)
	var patio = b.service
	for i in 16:
		patio.tick(0.1)
	t._check(patio.active and patio.occupied.size()==patio.seats().size() and patio.waiter.visible,"terrace lunch rush")
	t._check(not patio.occupied.has(2) and not patio.occupied.has(3) and b.chairs.size()==18,"free table beside entrance")
	var util = preload("res://scripts/prueba_trasgo.gd").new()
	t._check(util._seats_taken(g,b),"no sitting on terrace guests")
	g.raining = true
	t._check(patio.seats().is_empty(),"rain sends terrace diners inside")
	g.raining = false
	util._at(g,b.spot(4.64,3.21))
	g.money = 25
	g.comida.reset()
	g.interact()
	t._check(not g.sitting.is_empty() and g._dining_here()==b.dentro,"table on the terrace belongs to the pub")
	if not g.sitting.is_empty():
		g.interact()
		if g._ask!=null:
			g._choose(3)
		t._check(patio.carrying and g.money==22 and b.dentro.dish.get_parent()==b,"terrace order accepted before room is built")
		for i in 115:
			patio.tick(0.08)
		t._check(not patio.carrying and is_instance_valid(b.dentro.dish) and b.dentro.dish.position.distance_to(patio.destination)<0.02,"waiter reaches outdoor table")
		g.stand_up()
		b.dentro._clear()
	util._at(g,b.spot(3.14,10.05))
	g.phase = "selfshot"
	g.player.visible = false
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	t._check(r.signs.size()==3 and r.heads.size()==4,"three roundabout discs and four lights")
	t._check(t._parcel_wall(space,r.spot(0,0.65),r.spot(0,-0.65)),"lamp has collision")
	var clearance := INF
	for p in r.signs+[r.CENTRE]:
		MapData.road_edge_dist(p)
		var seg = MapData.road_hit
		clearance = minf(clearance,MapData.seg_point(seg,p).distance_to(p))
	t._check(clearance>2.65,"clearance to nearest lane axis %.2f" % clearance)
	var gap := INF
	for p in b.centres:
		gap = minf(gap,MapData.road_edge_dist(p))
	t._check(b.centres.size()==9 and gap>1.3,"tables behind kerb %.3f" % gap)
	t._check(b.opened and not b.lit and not b.shutter.visible,"daytime frontage")
	t._check(t._parcel_wall(space,b.spot(b.DOOR,1),b.spot(b.DOOR,-0.4)),"exterior only")
	for offset in [-0.32,0.0,0.32]:
		var a: Vector2 = b.spot(b.DOOR+offset,1.3)
		var end: Vector2 = b.spot(6.14+offset,6.51)
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(a,0.53),MapData.at(end,0.53),1)
		var hit := space.intersect_ray(ray)
		if not hit.is_empty():
			print("Walkway ",hit.collider," at ",b.to_local(hit.position))
		t._check(hit.is_empty(),"walkway to the bar "+str(offset))
	for place in [b,r]:
		var audit: Dictionary = t._zfight_scan_obra(place)
		for group in audit.clusters.values():
			if group[9] and group[0]>0.0002:
				print("Surface ",group[0]," ",group[7]," ",group[8]," at ",group[4]/group[5])
		t._check(audit.exact_area<=0.01,"%s overlap %.4f near %.3f" % [place.name,audit.exact_area,audit.near_area])
	if shots:
		await _photo(t,g,"vecinos",b.spot(5.21,9.13),2.52,b.spot(3.57,3.59),1.2,63)
		await _photo(t,g,"frente",Vector2(-561.62,178.55),2.51,b.spot(7.56,0),2.46,51)
		await _photo(t,g,"terraza",Vector2(-551.9,175.79),2.53,b.spot(7.55,2.1),2.29,38)
		await _photo(t,g,"lateral",Vector2(-546.1,199.3),2.24,b.spot(0,-7),2.25,59)
		await _photo(t,g,"rotonda",Vector2(-548,177.1),2.41,r.CENTRE,3.8,43)
		await _photo(t,g,"cruce",Vector2(-519.4,158),2.92,Vector2(-539,176),4.12,47)
		await _photo(t,g,"aerea",Vector2(-546,144),49,Vector2(-546,180),0.02,52)
	g.set_time(22.4)
	await t._frames(4)
	t._check(b.lit and b.opened and b.lamps.emission_energy_multiplier>1 and r.lamp.emission_energy_multiplier>0.3,"night lights")
	if shots:
		await _photo(t,g,"noche",Vector2(-558,179.1),1.9,b.spot(6.9,0),2.6,42)
	g.set_time(4)
	await t._frames(4)
	t._check(not patio.active and patio.occupied.is_empty() and not patio.waiter.visible,"patio closes")
	t._check(not b.lit and not b.opened and b.shutter.visible,"shutter down after closing")
	await preload("res://scripts/prueba_prorroga.gd").new().run(t,g,shots)

func _photo(t,g,id: String,eye: Vector2,h: float,aim: Vector2,y: float,angle: float) -> void:
	g.cam.global_position = MapData.at(eye,h)
	g.cam.look_at(MapData.at(aim,y))
	g.cam.fov = angle
	g.lights.tick(0.55,aim)
	await t._shot("terradas_"+id)
