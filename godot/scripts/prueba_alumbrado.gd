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
	var original: Dictionary = lamps._grid
	var reduced := original.duplicate(true)
	var added := {}
	for p in street.arms:
		added[lamps.spots.find(p)] = true
	for k in lamps._lamp_of:
		if street.posts.has(lamps._lamp_of[k][0]):
			added[k] = true
	for cell in reduced.values():
		for i in range(cell.size()-1,-1,-1):
			if added.has(cell[i]):
				cell.remove_at(i)
	for period in ["dia","noche"]:
		g.set_time(12.5 if period=="dia" else 23.0)
		for i in (4 if timing_only else VIEWS.size()):
			var v: Array = VIEWS[i]
			var eye := Vector2(v[0],v[1])
			var target := Vector2(v[2],v[3])
			cam.position = MapData.at(eye,2.38)
			cam.look_at(MapData.at(target,2.57))
			var samples := [false,true,true,false] if i<4 else [false,true]
			for j in samples.size():
				var on: bool = samples[j]
				var label: String = ("alobra" if on else "albase")+period+str(i)
				street.visible = on
				for body in street.posts:
					body.visible = on
				lamps._grid = original if on else reduced
				lamps._snap = true
				lamps.tick(0.5,eye.lerp(target,0.35))
				for k in added:
					lamps._glow.multimesh.set_instance_transform(lamps._glow_of[k],lamps._glow_at(k,on))
				if j<2 and not timing_only:
					await t._shot("vista_"+label)
				if i<4:
					await t._measure(label,1.0)
	cam.queue_free()

func _check_street(t,g) -> void:
	var street = g.world.get_node("Alumbrado")
	var lamps = g.lights
	t._check(street.arms.size()==24 and street.spans==7,"wall lights and overhead pairs")
	t._check(street.lowest>5.0,"minimum wire height %.2f m"%street.lowest)
	t._check(street.get_child_count()<=18 and street.find_children("*","Light3D",true,false).is_empty(),"batched iron, glass and cables, no extra light sources")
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
	if not street.posts.is_empty():
		var pole: RigidBody3D = street.posts[0]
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
