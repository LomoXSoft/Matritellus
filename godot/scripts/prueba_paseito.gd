extends RefCounted

func _photo(t,g,b,key: String,offset: Vector3,high: float) -> void:
	if not t.shots:
		return
	# Selfshot deliberately dismounts the player. Keep play active while
	# photographing a ride and use a separate camera for that frame.
	var camera: Camera3D = g.cam
	if g.recadera.riding:
		camera = Camera3D.new()
		g.add_child(camera)
		camera.make_current()
	else:
		g.phase = "selfshot"
	var at: Vector3 = b.global_position+Vector3.UP*high
	camera.global_position = at+b.basis*offset
	camera.look_at(at)
	camera.fov = 43
	g.lights.tick(0.55,g.player.p)
	await t._shot("paseito_"+key)
	if camera!=g.cam:
		g.cam.make_current()
		camera.queue_free()
	g.phase = "free"

func _beside(g,b,side: float) -> void:
	g.player.global_position = b.global_position+b.basis.x*(1.12*side)
	g.player.sync()
	for k in 4:
		g._find_interaction()

func run(t,g) -> void:
	var r = g.recadera
	var e = r.neighbour
	g.phase = "free"
	g.set_time(11.25)
	g.set_rain(false,1e9)
	g.chavisca = false
	g.dev_blind = true
	g.hud.play_ui.hide()
	g.player.hide()
	e.wait = 9999
	await t._frames(8)
	t._check(r.scooters.size()==3 and e.mobility.size()==2 and r.bikes.size()==17,"three parking spots, separate from the two-wheelers")
	var poses := ["centro","salud","parque"]
	var prior: int = g.stats.get("com_steals",0)
	t._check(is_equal_approx(e.mobility_chance,0.25) and e._hours(),"quarter chance during errands")
	g.set_time(22.5)
	t._check(not e._hours(),"no new errands after hours")
	g.set_time(11.25)
	for i in r.scooters.size():
		var b = r.scooters[i]
		var side := 1.0 if i==0 else -1.0
		_beside(g,b,side)
		if r.nearby()!=b:
			side = -side
			_beside(g,b,side)
		t._check(r.nearby()==b and not b.taken and r.prompt(b)==Loc.t("paseito_robar"),"accessible at "+poses[i])
		t._check(b.wheels.size()==4 and b.electric and b.motor and not b.uses_bell(),"four wheels and electric horn "+poses[i])
		var free := true
		for off in [-0.66,-0.27,0.27,0.66]:
			var mid: Vector3 = b.global_position+b.basis.z*off+Vector3.UP*0.49
			var across: Vector3 = b.basis.x*0.49
			var ray := PhysicsRayQueryParameters3D.create(mid-across,mid+across,g.ON_FOOT_MASK,[g.player.get_rid()])
			free = free and g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
		t._check(free,"clear of fences and furniture at "+poses[i])
		await _photo(t,g,b,poses[i],Vector3(2.58*side,0.89,1.92),0.72)
		await _photo(t,g,b,poses[i]+"_sitio",Vector3(5.5*side,2.38,4.12),1.32)
		if r.nearby()!=b:
			continue
		g.interact()
		prior += 1
		t._check(r.riding==b and b.taken and g.in_car==null and g.stats.get("com_steals",0)==prior,"first theft "+poses[i])
		if r.riding!=b:
			continue
		t._check(g.hud.gauge.top==20 and g.hud.gauge.fuel<0 and is_equal_approx(b.top_speed*3.6,20.0),"electric speedometer")
		r.dismount()
		_beside(g,b,side)
		t._check(r.prompt(b)==Loc.t("paseito_montar") and r.interact() and g.stats.get("com_steals",0)==prior,"remount is not a second theft")
		r.dismount()
	# Check the seated pose on each of the four neighbours, even while turning.
	var unit = e.mobility[0]
	unit.global_transform = r.scooters[0].global_transform
	r.scooters[0].hide()
	for i in e.LOOKS.size():
		var person = e.people[i]
		person.global_position = unit.global_position
		person.h = unit.rotation.y
		person.show()
		unit.show()
		e.rider = person
		e.bike = unit
		e.speed = 2.5
		e._place(0.1,0.24,0.5)
		t._check(person._hl.global_position.distance_to(unit.grip(1))<0.006 and person._hr.global_position.distance_to(unit.grip(-1))<0.006,"both hands follow the tiller")
		t._check(absf(unit.global_basis.y.y-1)<0.001 and absf(unit.wheels[0].rotation.y)<0.001 and absf(unit.wheels[3].rotation.y)>0.1,"only front wheels steer, no motorcycle lean")
		t._check(absf(unit.frame.to_local(person._fr.global_position).y-unit.DECK-0.126)<0.01,"feet on board")
		e._place(0,0,0)
		g.player.p = person.p+Vector2(3,0)
		await _photo(t,g,unit,["vecino","vecina","barba","moño"][i],Vector3(3.22,0.58,2.33),1.19)
		e.reset()
	r.scooters[0].show()
	r.reset()
	g.police.reset()
	g.player.p = Vector2(r.bikes[7].position.x,r.bikes[7].position.z)
	e.mobility_chance = 1.0
	e.last_motor = false
	g.set_time(9.5)
	for k in 32:
		if e._spawn(g.player.p):
			break
	t._check(e.rider!=null and e.bike in e.mobility and e.rider.has_meta("elder_voice"),"older neighbour assigned on a real road")
	if e.rider==null:
		return
	var moving = e.bike
	var before: Vector2 = e.rider.p
	await t._frames(45)
	t._check(e.rider!=null and e.rider.p.distance_to(before)>0.08 and e.speed<=2.5,"errand rider moves slowly")
	if not e.rider:
		return
	_beside(g,moving,1)
	if r.nearby()!=moving:
		_beside(g,moving,-1)
	var voice: String = e.rider.get_meta("elder_voice")
	var total: int = g.npcs.size()
	g.interact()
	t._check(r.riding==moving and not e.rider and not e.exhaust.playing and moving.taken,"street theft transfers the same scooter")
	if r.riding!=moving:
		return
	t._check(g.npcs.size()==total+1 and g.npcs.back().voice==voice and g.npcs.back().is_barking() and g.police.heat>0,"recognisable owner on foot, protest and police heat")
	t._check(e._pick_mobility()!=moving and g.stats.com_steals==prior+1,"stolen scooter cannot duplicate in traffic")
	g.player.show()
	r.tick(1.0/60,0,0,false)
	await _photo(t,g,moving,"jugador",Vector3(0.18,0.91,5.67),1.3)
	t._check(r.riding==moving,"player stays seated after taking over")
	if not r.riding:
		return
	g.player.p = Vector2(-105,-1610)
	g.player.h = PI
	g.set_time(22)
	for k in 420:
		r.tick(1.0/60,1,0,false)
	t._check(is_equal_approx(r.speed*3.6,20.0) and moving.beam.visible,"20 km/h cap under full throttle and night light")
	r.tick(1.0/60,1,0.74,false)
	t._check(is_zero_approx(r.lean) and g.player._hr.global_position.distance_to(moving.grip(-1))<0.01,"player follows steering without leaning")
	r.interact()
	r.tick(1.0/60,0,0,false)
	t._check(moving.brake_light.visible,"brake lamp")
	for k in 80:
		if r.riding:
			r.tick(1.0/60,0,0,false)
	t._check(not r.riding and moving.visible and not moving.beam.visible and not moving.brake_light.visible,"stop and step off")
	r.reset()
	t._check(not moving.visible and not moving.taken and r.scooters.all(func(s): return not s.taken and s.transform==s.bay),"reset restores parking and loan fleet")
