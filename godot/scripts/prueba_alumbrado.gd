extends RefCounted
## Matched stills and render timings. Keep the same player, clock, camera and
## traffic in both runs. Move the light pool to the street actually being viewed.
const VIEWS := [
	[353,126,376,132], [427,143,401,138], [104.6,-120,108,-104],
	[794,-224,808,-194], [185,76.4,209,85], [238,97.8,263,104.7],
	[323,118,298,113], [386,134.5,411,140], [453,149,431,144],
	[106,-96,103,-116], [122,-109,102,-112], [822,-165,809,-192],
	[753,-319,765,-292], [153,71,180,75], [285,109,265,105]
]

const BARRIOS := [
	[-263,-463,2.5,-267,-487,2], [-521,-507,2.4,-532,-499,2.1],
	[730,-195,2.4,733,-160,2], [-311,-641,2.1,-310,-668,1.9],
	[-282,-421,2.1,-260,-466,2.4], [-516,-490,2,-521,-507,2],
	[733,-159,2,730,-201,2], [-302,-689,2.1,-314,-625,2.4],
	[-285,-482,2,-263,-460,2], [-272,-447,2.1,-259,-446,3.8],
	[-522,-502,2,-519,-514,2], [-275,-429,2.3,-282,-436,2.4],
	[-266,-455,2.3,-256,-470,3.8], [-520,-504,2.3,-514,-506,4.0],
	[731,-188,2.3,731,-204,3.5], [-306,-657,2.3,-315,-647,4.1]
]

# --ronda2 compares just the second pass at its three original viewpoints.
const SEGUNDA := [
	[743,288,2.3,732,274,4.2],
	[-832,-404,2.2,-802,-381,2],
	[-155,-746,2.5,-150,-776,2.2],
	[747,259,2,738,280,3.8],
	[709,282,2.25,748,285,2.8],
	[-799,-380,2,-820,-395,2],
	[-883,-443,2.1,-850,-419,2.45],
	[-142,-778,2,-162,-709,2],
	[-163,-707,2.2,-149,-755,2.5],
	[-136,-797,2.35,-147,-785,3.3],
	[740,279,2.25,749,264,3.9],
	[-835,-402,2.3,-837,-413,3.6],
	[-151,-762,2.5,-152,-766,4.6],
	[734,280,2.4,727,288,4.1]
]

func run(t,g) -> void:
	var lamps = g.lights
	var street = g.world.get_node_or_null("Alumbrado")
	t._check(street!=null,"lighting pass built")
	if street==null:
		return
	_check_street(t,g)
	var timing_only := OS.get_cmdline_user_args().has("--medir-alumbrado")
	if not t.shots and not timing_only:
		return
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(),true)
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	cam.fov = 63
	# Compare without respawning traffic or villagers. Remove just our spots
	# from the nearest-light search and hide their distant glows as well.
	var second := OS.get_cmdline_user_args().has("--ronda2")
	var barrios := second or OS.get_cmdline_user_args().has("--ronda")
	var views := SEGUNDA if second else (BARRIOS if barrios else VIEWS)
	var measured := 3 if second else 4
	var poles: Array = [] if second else street.posts.slice(street.first_post if barrios else 0)
	var meshes: Array = street.get_children()
	var arms: Array = street.arms
	if second:
		meshes = meshes.slice(street.second_mesh)
		arms = arms.slice(street.second_arm)
	elif barrios:
		meshes = meshes.slice(street.first_mesh,street.second_mesh)
		arms = arms.slice(street.first_arm,street.second_arm)
	if barrios:
		cam.fov = 65
		g.player.visible = false
	var original: Dictionary = lamps._grid
	var reduced := original.duplicate(true)
	var added := {}
	for p in arms:
		added[lamps.spots.find(p)] = true
	for k in lamps._lamp_of:
		if poles.has(lamps._lamp_of[k][0]):
			added[k] = true
	for cell in reduced.values():
		for i in range(cell.size()-1,-1,-1):
			if added.has(cell[i]):
				cell.remove_at(i)
	# Repeat a single nocturnal view without taking screenshots when
	# a slow frame makes a short comparison inconclusive.
	var focus := -1
	if timing_only:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--encuadre="):
				focus = clampi(int(arg.get_slice("=",1)),0,measured-1)
	for period in ["dia","noche"]:
		if focus>=0 and period=="dia":
			continue
		g.set_time(12.5 if period=="dia" else 23.0)
		for i in (measured if timing_only else views.size()):
			if focus>=0 and i!=focus:
				continue
			var v: Array = views[i]
			var eye := Vector2(v[0],v[1])
			var target := Vector2(v[3],v[4]) if barrios else Vector2(v[2],v[3])
			if barrios:
				g.player.p = eye
				cam.position = MapData.at(eye,v[2])
				cam.look_at(MapData.at(target,v[5]))
				g.cam.global_transform = cam.global_transform
			else:
				cam.position = MapData.at(eye,2.38)
				cam.look_at(MapData.at(target,2.57))
			if barrios and i<measured:
				# Warm up the new view and its materials before timing either state.
				await t._frames(45)
			var samples := [false,true,true,false] if i<measured else [false,true]
			if focus>=0:
				samples = [false,true,true,false,true,false,false,true]
				samples.append_array(samples.duplicate())
			for j in samples.size():
				var on: bool = samples[j]
				var label: String = ("alobra" if on else "albase")+period+str(i)
				if barrios:
					label = ("rc" if second else "rb")+label
				for mesh in meshes:
					mesh.visible = on
				for body in poles:
					body.visible = on
				lamps._grid = original if on else reduced
				lamps._snap = true
				lamps.tick(0.5,eye if barrios else eye.lerp(target,0.35))
				for k in added:
					lamps._glow.multimesh.set_instance_transform(lamps._glow_of[k],lamps._glow_at(k,on))
				if j<2 and not timing_only and (not barrios or period=="noche" or i>=measured):
					await t._shot("vista_"+label)
				if i<measured:
					await t._measure(label,1.0)
	cam.queue_free()

func _check_street(t,g) -> void:
	var street = g.world.get_node("Alumbrado")
	var lamps = g.lights
	t._check(street.first_arm==24 and street.second_arm-street.first_arm==13 and street.arms.size()-street.second_arm==15 and street.spans==7,"wall lights and overhead pairs")
	t._check(street.lowest>5.0,"minimum wire height %.2f m"%street.lowest)
	t._check(street.first_mesh<=18 and street.second_mesh-street.first_mesh<=8 and street.get_child_count()-street.second_mesh<=6 and street.find_children("*","Light3D",true,false).is_empty(),"batched iron, glass and cables, no extra light sources")
	var registered := true
	for p in street.arms:
		registered = registered and lamps.spots.has(p)
	t._check(registered,"brackets registered in the light pool")
	var safe := true
	for pole in street.posts:
		var p := Vector2(pole.position.x,pole.position.z)
		safe = safe and pole.freeze and pole.get_meta("kind","")=="farola" and MapData.road_edge_dist(p)>0.47 and not g.props._near_tree(p,3.75)
	t._check(safe and street.posts.size()>=6,"breakable poles clear of the carriageway and trees")
	var old: float = lamps.night
	lamps.set_night(1.0)
	var lit := true
	for p in street.arms:
		lamps._snap = true
		lamps.tick(0.55,Vector2(p.x,p.z))
		lit = lit and lamps._spot.has(lamps.spots.find(p))
	t._check(lit and lamps._glass.emission_energy_multiplier>0 and lamps._pool.size()==lamps.POOL,"nearby lanterns light up within the existing pool")
	var free := true
	for body in street.posts.slice(street.first_post):
		var pos: Vector2 = body.get_meta("p")
		var gap := MapData.road_edge_dist(pos)
		print("BARRIOS post ",pos," kerb ",gap," room ",MapData.room_at(pos))
		free = free and gap>0.47 and MapData.room_at(pos)>0.8
	t._check(free and street.posts.size()-street.first_post==4,"four new posts clear of walls and roads")
	var reachable := true
	for point in [Vector2(-264,-459),Vector2(-271,-445),Vector2(-278,-430),Vector2(-521,-507),Vector2(-523,-521),Vector2(730,-201),Vector2(731,-177),Vector2(733,-159),Vector2(-314,-625),Vector2(-310,-650),Vector2(-304,-675)]:
		var nearest := _nearest(lamps,point)
		print("BARRIOS ",point," nearest ",nearest)
		reachable = reachable and nearest<12.0
	t._check(reachable,"junctions and pavements within reach of an active lamp")
	var route := true
	for point in [Vector2(747,259),Vector2(743,271),Vector2(740,284),Vector2(726,284),Vector2(712,282),
			Vector2(-813,-390),Vector2(-832,-404),Vector2(-852,-420),Vector2(-874,-437),
			Vector2(-160,-719),Vector2(-155,-746),Vector2(-147,-763),Vector2(-139,-791)]:
		var distance := _nearest(lamps,point)
		print("RONDA2 ",point," nearest ",distance)
		route = route and distance<12.0
	t._check(route,"Santa Ana, Segadores and the last Tembleque gates have active lighting")
	if not street.posts.is_empty():
		var pole: RigidBody3D = street.posts[-1]
		var glass: MeshInstance3D
		for e in g.world.lamp_bodies:
			if e.body==pole:
				glass = e.glass[0]
				break
		var before := glass.material_override
		g.props.punch(pole.get_meta("p"),Vector2.RIGHT)
		lamps._watch_broken()
		t._check(not pole.freeze and glass.material_override!=before,"a fallen post goes dark")
		g.props.mend(true)
		lamps._watch_broken()
		t._check(pole.freeze and glass.material_override==before,"up and lit after repair")
	# the light of every lamp that falls is at its bulbs, not on its mast (the user, 24 Dec 2026)
	var off := ""
	for i in lamps._lamp_of:
		var e: Array = lamps._lamp_of[i]
		var panes: Array = e[1]
		if panes.is_empty() or not lamps._standing(e[0]):
			continue
		var mid := Vector2.ZERO
		for gm in panes:
			mid += Vector2(gm.global_position.x,gm.global_position.z)/panes.size()
		var wrong: bool = mid.distance_to(Vector2(lamps.spots[i].x,lamps.spots[i].z))>0.35
		for gm in panes:
			var near := INF
			for j in lamps._arms_of.get(i,[0]).size():
				near = minf(near,lamps._glow_at(i,true,j).origin.distance_to(gm.global_position))
			wrong = wrong or near>0.6
		if wrong:
			off += " %s (%.0f, %.0f)"%[e[0].get_parent().name,e[0].global_position.x,e[0].global_position.z]
	t._check(off=="","the light of the %d lamps that fall is at their bulbs (%d with several arms)%s"%[lamps._lamp_of.size(),lamps._arms_of.size(),off.left(600)])
	lamps.set_night(0.0)
	t._check(lamps._glass.emission_energy_multiplier==0,"lantern glow off at noon")
	lamps.set_night(old)

func _nearest(lamps,point: Vector2) -> float:
	lamps._snap = true
	lamps.tick(0.55,point)
	var nearest := INF
	for source in lamps._pool:
		if source.visible and source.light_energy>0.01:
			var p: Vector3 = source.global_position
			nearest = minf(nearest,point.distance_to(Vector2(p.x,p.z)))
	return nearest
