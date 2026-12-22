extends RefCounted

func _photo(t,g,n,offset: Vector3,h: float,key: String) -> void:
	if not t.shots:
		return
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.hide()
	var aim: Vector3 = n.global_position+Vector3.UP*h
	g.cam.global_position = aim+n.basis*offset
	g.cam.look_at(aim)
	g.cam.fov = 46
	g.lights.tick(0.5,n.p)
	await t._shot("maxi_"+key)
	g.player.visible = true
	g.hud.play_ui.show()
	g.phase = "free"

func _check_ring(g,q) -> bool:
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for i in 24:
		var p: Vector2 = q.at[q.site]+Vector2.from_angle(i*TAU/24)*q.radius()
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(p,0.27),MapData.at(p,1.66),g.ON_FOOT_MASK,[q.n.get_rid(),g.player.get_rid()])
		var hit := space.intersect_ray(ray)
		if not hit.is_empty():
			print("maxi blocked at ",q.site," ",p," by ",hit.collider)
			return false
	return true

func _press(p,key: String) -> void:
	var event := InputEventAction.new()
	event.action = key
	event.pressed = true
	p.input(event)

func run(t,g) -> void:
	var q = g.maximiliano
	var n = q.n
	var p = q.panel
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.set_rain(false,1e9)
	g.set_time(10.2)
	await t._frames(8)
	t._check(n==g.named.maximiliano and g.npcs.count(n)==1 and g.comunidad.in_guide(n.id),"one resident with agenda entry")
	t._check(n.neck.has_node("Canula") and q.bike.wheels.size()==4 and not g.recadera.mounts.has(q.bike),"cannula and dedicated four-wheeler")
	var f = g.gacha.figure(n.id)
	t._check(f.find_child("Canula",true,false)!=null,"figure wears the oxygen tube")
	f.free()
	_calendar(t,g,q)
	for key in q.SPINS:
		_clear_path(t,g,p,key)
	g.day_n = 1
	var centre: Vector2 = q.at.reina
	var cell: Vector2i = g.props._key(centre)
	var margin := 8.0
	for x in [-1,0,1]:
		for z in [-1,0,1]:
			for item in g.props._grid.get(cell+Vector2i(x,z),[]):
				margin = minf(margin,g.props._reach(item,centre))
	g.set_time(17.25)
	q.sync_site()
	t._check(margin>q.radius()+1.1,"room for the scooter around Reina Sofía, closest prop "+str(margin))
	var market = g.eventos.get_event("mercao")
	t._check(market.recao.has_lines(n.id) and Loc.t(n.id+"_recao_mal") is Array and Loc.t(n.id+"_recao_ok") is Array,"weekly market calls")
	g.stats.recao_quien = n.id
	g.stats.recao = "give"
	q.sync_site()
	t._check(q.site=="centro","market handoff keeps the resident in place")
	g.stats.erase("recao")
	g.stats.erase("recao_quien")
	for pair in [[9,"recados",0],[14,"centro",0],[17,"cristo",0],[17,"reina",1],[17,"plaza",2]]:
		g.day_n = pair[2]
		g.set_time(pair[0])
		q.sync_site()
		t._check(q.site==pair[1],"itinerary at "+str(pair[0]))
		g.player.p = n.p+Vector2(7,3)
		g.player.sync()
		n.show()
		if q.site in q.SPINS:
			t._check(_check_ring(g,q),"wheel path clear "+q.site)
			var pos: Vector2 = n.p
			for i in 12:
				q._process(0.04)
			t._check(n.p.distance_to(pos)>0.4 and absf(n.p.distance_to(q.at[q.site])-q.radius())<0.015,"donuts "+q.site)
			for i in 55:
				q._process(0.04)
			t._check(q._strip_count>10 and q._tracks.multimesh.visible_instance_count<=48,"bounded tyre tracks "+q.site)
			n.tick_bark(30)
			await _photo(t,g,n,Vector3(-4.3,4.4,5.1),1.02,q.site)
		elif q.site=="recados":
			var origin: Vector2 = n.p
			for i in 46:
				q._process(0.04)
			t._check(origin.distance_to(n.p)>1.3,"errand ride to day centre")
		elif q.site=="centro":
			await _photo(t,g,n,Vector3(-3.39,0.47,2.4),1.18,"retrato")
			await _photo(t,g,n,Vector3(-2.97,0.68,-2.61),1.19,"bombona")
		if q.site in q.SPINS:
			await _race(t,g,q,q.site)
		else:
			t._check(q.race_site()==q.daily_track(),"off-site challenge uses today's venue")
	g.day_n = 0
	t._check(q.race_site()=="plaza","encounter wins over clock if the rider is still visible")
	g.eventos.paused = false
	market.off = false
	market.recao.quiet = false
	g.stats.recao_quien = n.id
	g.stats.recao = "give"
	g.stats.recao_cosa = "m_calcetines"
	g.inventario.add_item(g.stats.recao_cosa)
	g.talk_to(n)
	t._check(not g.stats.has("recao") and g._ask==null and g.dlg!=null and not market.recao.has_item(),"market delivery takes priority over racing")

func _calendar(t,g,q) -> void:
	var day: int = g.day_n
	var spots := []
	var valid := true
	for d in 9:
		g.day_n = d
		var calls := []
		for step in 48:
			g.clock = step*0.5
			var site: String = q.appointment()
			if site!="centro" and (calls.is_empty() or site!=calls.back()):
				calls.append(site)
			if site in q.SPINS:
				valid = valid and site==q.SPINS[d%3]
		valid = valid and calls==["recados",q.SPINS[d%3]]
		spots.append(q.daily_track())
	t._check(valid and spots.slice(0,3)==q.SPINS and spots.slice(3,6)==q.SPINS,"two daily outings, one circuit per day, across nine days")
	g.day_n = day
	g.set_time(10.2)

func _clear_path(t,g,p,key: String) -> void:
	p.track = p.Track.new(g.world,key)
	var path = preload("res://scripts/prueba_centro_dia.gd").new()
	for lane in [-1.14,0.19,1.52]:
		var route := []
		for step in range(0,ceili(p.track.lap)+1):
			route.append(p._at(step,lane))
		t._check(path._walk(g,route),"clear lane "+key+" "+str(lane))
	t._check(p.track.gates[-1]<p.track.lap-6,"clear finish "+key+" "+str(p.track.length))
	if key=="plaza":
		t._check(p._at(0,0).distance_to(p._at(p.track.lap,0))<0.01 and p.track.laps==2,"oval loops back at the start")
	if key=="cristo":
		var edge := []
		for step in range(108,122):
			edge.append(p._at(step,-1.43))
		t._check(path._walk(g,edge),"left armrest clears the fountain")

func _race(t,g,q,key: String) -> void:
	var n = q.n
	var p = q.panel
	var wins := int(g.stats.get("maxi_wins",0))
	var prefix := "maxi_" if key=="cristo" else "maxi_"+key+"_"
	var record_key := "maxi_best_ms" if key=="cristo" else "maxi_"+key+"_best_ms"
	var previous := {}
	for k in ["maxi_best_ms","maxi_plaza_best_ms","maxi_reina_best_ms"]:
		if k!=record_key:
			previous[k] = g.stats.get(k,0)
	var parked := {}
	for b in g.recadera.mounts:
		parked[b] = b.visible
	g.player.p = n.p+Vector2(1.7,0)
	g.player.sync()
	var stop: Vector2 = n.p
	for i in 10:
		q._process(0.05)
	t._check(stop.distance_to(n.p)<0.001,"brakes to talk")
	g.talk_to(n)
	t._check(g._ask!=null and g._ask["from"]==n and g._ask.options.size()==3,"race, chat and exit")
	if g._ask==null:
		return
	g._ask_pick(0)
	t._check(g.phase=="paseitos" and p.visible and p.stage=="ready","race opens on loan scooter")
	if not p.visible:
		return
	t._check(p.track.site==key and p.track.key==record_key and p.checkpoints.size()==(9 if key=="cristo" else 14),"race at "+key)
	var back: Vector2 = p.before.p
	if t.shots:
		await t._shot(prefix+"inicio")
	p._lock = 0
	p.action("go")
	p.action("back")
	var cd: float = p.countdown
	p.tick(0.05)
	t._check(p.stage=="pause" and p.countdown==cd,"countdown can pause")
	_press(p,"m_right")
	t._check(p._exit_selected,"can select exit in pause")
	_press(p,"m_left")
	_press(p,"m_accept")
	t._check(p.stage=="count","resume countdown")
	var grid: Vector2 = p.me.p
	for i in 74:
		p.tick(0.05)
	t._check(p.stage=="run" and p.me.speed==0 and p.me.p==grid and absf(p.me.s)<0.001 and p.maxi.s>0,"player stays still without throttle")
	Input.action_press("forward")
	for i in 35:
		p.tick(0.05)
	Input.action_press("right")
	for i in 7:
		p.tick(0.05)
	Input.action_release("forward")
	Input.action_release("right")
	t._check(p.me.s>1 and p.me.z> -0.91 and p.me.steer<0,"pedal and steering change world pose")
	var rolling: float = p.me.speed
	Input.action_press("back")
	for i in 4:
		p.tick(0.05)
	Input.action_release("back")
	t._check(p.me.speed<rolling,"brake slows the loan scooter")
	if key=="cristo":
		var old_touch := Touch.on
		var old_pad := Controls.pad
		Touch._show(true)
		Touch._pressed(0)
		Touch._stick_id = 1
		Touch._stick_at = Vector2(225,490)
		Touch._move_stick(Vector2(182,471))
		t._check(Input.is_action_pressed("forward") and Input.get_axis("right","left")>0.25 and not Input.is_action_pressed("back"),"touch stick and pedal held together")
		if t.shots:
			p.queue_redraw()
			await t._shot("maxi_tactil")
		p.action("back")
		t._check(not Input.is_action_pressed("forward") and not Input.is_action_pressed("left"),"pause clears touch inputs")
		Touch._show(old_touch)
		Controls.pad = old_pad
	p.start()
	for i in 61:
		p.tick(0.05)
	var halfway := false
	var fountain := false
	var shot := false
	var peak := 0.0
	for i in 1900:
		if p.stage=="result":
			break
		# Drive the loan with ordinary analogue inputs, never set its pose.
		var controls: Vector2 = p.me.pilot(p.checkpoints,p.hazards,null,6.1)
		p._advance(0.04,controls.x,controls.y,false)
		peak = maxf(peak,p.me.speed)
		if t.shots and not shot and p.me.s>6:
			shot = true
			await _race_photo(t,g,p,prefix+"carrera")
		if t.shots and not halfway and p.me.s>(22 if key=="plaza" else 47):
			halfway = true
			await _race_photo(t,g,p,prefix+"mitad")
		if t.shots and not fountain and p.me.s>(91 if key=="plaza" else (110 if key=="cristo" else 124)):
			fountain = true
			await _race_photo(t,g,p,prefix+("fuente" if key=="cristo" else "final"))
	print("Copa ",key," time ",p.result_time," distances ",p.me.s," / ",p.maxi.s," hits ",p.hits)
	t._check(peak>4 and peak<=20.0/3.6+0.001,"speed bounded by motor")
	t._check(g.stats.get("chismes",[]).filter(func(item):return item.id=="paseito").size()==1,"One Paseíto story across all tracks")
	t._check(p.stage=="result" and p.won and p.record and g.stats.get("maxi_wins",0)==wins+1 and p.me.lap==p.track.laps and p.me.next==p.checkpoints.size(),"win after every checkpoint and save time")
	if t.shots:
		p.queue_redraw()
		await t._shot(prefix+"victoria")
	for k in previous:
		t._check(g.stats.get(k,0)==previous[k],"record untouched "+k)
	var best: int = g.stats.get(record_key,0)
	p._lock = 0
	p.action("go")
	for i in 1900:
		if p.stage=="result":
			break
		p.tick(0.04)
	t._check(p.stage=="result" and not p.won and not p.record and g.stats.get(record_key)==best and p.maxi.next==p.checkpoints.size(),"AI finishes alone and cannot claim player's record")
	_checks(t,p)
	p.close()
	t._check(g.phase=="free" and not p.visible and g.player.p.distance_to(back)<0.02 and n.p.distance_to(stop)<0.02 and not g.recadera.riding,"both return to conversation spot")
	t._check(absf(g.player.vis.position.z)<0.001,"player dismounts centred over feet")
	p.open()
	p._lock = 0
	p.action("go")
	p.action("back")
	_press(p,"m_right")
	_press(p,"m_accept")
	t._check(p.cones.is_empty() and not p.loan and not p.set_root and g.player.visible,"exit clears loan and scenery")
	for b in parked:
		if b.visible!=parked[b]:
			t._check(false,"changed parking after race "+key)
			return
	t._check(p.bystanders.is_empty(),"parking and bystanders restored "+key)

func _race_photo(t,g,p,name: String) -> void:
	g.phase = "selfshot"
	p.queue_redraw()
	await t._shot(name)
	g.phase = "paseitos"

func _checks(t,p) -> void:
	var r = p.Driver.new(p.loan,p.track,0)
	r.speed = 5.2
	for i in 5:
		r.drive(0.03,0,1,true)
	t._check(absf(r.slip)>0.25 and r.speed<5,"handbrake slides the rear")
	r.h = p.track.heading(r.s)+PI/2
	r.speed = 5
	for i in 20:
		r.drive(0.04,1,0,false)
	t._check(absf(r.z)<1.7 and r.speed<4,"barrier stops escape")
	# A contact with the rail must not suppress a subsequent vehicle hit.
	r.p = p.track.point(5,0)
	r.s = 5
	r.h = p.track.heading(5)
	r.speed = 5
	var ahead = p.Driver.new(p.host.bike,p.track,0)
	ahead.p = p.track.point(6.6,0)
	ahead.s = 6.6
	t._check(r.contact(ahead,0.04) and r.speed<3 and r.p.distance_to(ahead.p)>1.8,"rear contact separates both riders after fence hit")
	r.s = p.track.length
	t._check(p._crossing(r,r.s-0.1)==INF,"finish without checks rejected")
	p._reset_cones()
	r.next = 0
	r.s = p.checkpoints[0]-0.3
	r.p = p.track.point(r.s,p.hazards[0])
	r.speed = 5.0
	p._cross(r)
	t._check(r.speed<3 and p.fallen.has(0),"physical cone contact")
