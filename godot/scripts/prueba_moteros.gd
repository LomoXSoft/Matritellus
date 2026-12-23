extends RefCounted

func _parking_intact(r) -> bool:
	# Ana's bicycle and Loli's Mobileta have their own permanent places.
	var expected: Array = r.private_parking.duplicate()
	expected.append(r.ana)
	expected.append(r.loli)
	if r.owners.size() != expected.size():
		return false
	for bike in expected:
		if not is_instance_valid(bike) or not r.owners.has(bike) or r.mounts.count(bike) != 1:
			return false
	return true

func _beside(g,b,side: float) -> void:
	g.player.global_position = b.global_position+b.basis.x*(1.09*side)
	g.player.sync()
	for i in 4:
		g._find_interaction()

func _photo(t,g,target: Vector3,offset: Vector3,key: String) -> void:
	if not t.shots:
		return
	g.phase = "selfshot"
	g.cam.global_position = target+offset
	g.cam.look_at(target)
	g.cam.fov = 40
	g.cam.reset_physics_interpolation()
	await t._shot("moteros_"+key)

func run(t,g) -> void:
	var r = g.recadera
	var a = r.youth[0]
	g.phase = "free"
	g.set_time(17.25)
	g.set_rain(false,1e9)
	g.weekday = 1
	g.chavisca = false
	g.dev_blind = true
	g.hud.play_ui.hide()
	g.player.hide()
	r.reset()
	r.neighbour.wait = 9999
	await t._frames(8)
	var weights := [0,0,0,0]
	for i in 100:
		weights[a.model_index((i+0.5)/100.0)] += 1
	t._check(weights==[45,15,25,15],"weighted fleet "+str(weights))
	t._check(r.youth.size()==(1 if Settings.lean() else 3) and r.youth.all(func(s):return s._hours()),"afternoon traffic slots")
	g.set_time(10.0)
	t._check(a._hours() and not a._busy() and not g.ninos.street_time(),"weekday morning")
	g.weekday = 5
	t._check(a._busy() and g.ninos.street_time(),"weekend morning")
	g.set_time(23.5)
	t._check(not a._hours(),"no new riders at night")
	g.set_time(17.25)
	t._check(r.bays.size()==8 and _parking_intact(r),"eight real places, randomized parking, Ana and Loli")
	t._check(r.bikes.size()==17 and r.bikes.all(func(b):return not r.owners.has(b)) and r.couriers.all(func(c):return not r.mounts.has(c.bike)),"loan bikes and deliveries excluded")
	var b = r.private_parking[0]
	var saved: Transform3D = b.transform
	# Probe each bay with one bike, without putting two in the same spot.
	for other in r.private_parking:
		if other!=b:
			other.hide()
	for i in r.bays.size():
		b.transform = r.bays[i]
		var clear := true
		for off in [-0.82,-0.41,0,0.41,0.82]:
			var mid: Vector3 = b.global_position+b.basis.z*off+Vector3.UP*0.49
			var across: Vector3 = b.basis.x*0.44
			var ray := PhysicsRayQueryParameters3D.create(mid-across,mid+across,g.ON_FOOT_MASK,[g.player.get_rid()])
			clear = clear and g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
		_beside(g,b,1)
		if r.nearby()!=b:
			_beside(g,b,-1)
		t._check(clear and r.nearby()==b,"bay "+str(i)+" clear at "+str(b.position))
	b.transform = saved
	for other in r.private_parking:
		other.show()
	_beside(g,b,1)
	if r.nearby()!=b:
		_beside(g,b,-1)
	var before: int = g.stats.get("com_steals",0)
	g.police.reset()
	g.interact()
	t._check(r.riding==b and g.stats.get("com_steals",0)==before+1 and is_equal_approx(g.police.heat,20.0),"parked theft and police")
	r.dismount()
	g.police.reset()
	t._check(r.interact() and r.riding==b and g.stats.get("com_steals",0)==before+1 and g.police.heat==0,"remount free")
	r.dismount()
	var pl = g.world.plaza
	var hub: Vector2 = pl.spot(0.6,8.75)
	var axis: Vector2 = (pl.spot(1,1)-pl.spot(0,1)).normalized()
	var along := Vector3(axis.x,0,axis.y)
	var out := Vector3(-axis.y,0,axis.x)
	var mid := Vector3(hub.x,pl.level+0.08,hub.y)
	g.lights.tick(0.5,hub)
	for n in g.npcs:
		if n.p.distance_to(hub)<14:
			n.hide()
	for index in 4:
		g.phase = "free"
		a.reset()
		a.chosen = index
		var forward := -axis.rotated(-0.45)
		a._begin(1,2,hub,forward)
		var unit = a.bike
		var person = a.rider
		var look: Dictionary = person.look_data
		t._check(person.age_group=="young" and (index<2 or not person.is_minor()) and person._handheld==null,"rider age and empty hands "+unit.model)
		t._check(person._hl.global_position.distance_to(unit.grip(1))<0.01 and person._hr.global_position.distance_to(unit.grip(-1))<0.01,"handlebars "+unit.model)
		g.player.p = hub+Vector2(7,7)
		await _photo(t,g,mid+Vector3.UP*1.14,out*4.35+Vector3.UP*0.93,unit.model)
		g.phase = "free"
		_beside(g,unit,1)
		t._check(a.speed>=5 and r.nearby()!=unit,"too fast to steal "+unit.model)
		a.speed = 0.3
		t._check(r.nearby()==unit and r.prompt(unit)==Loc.t("moto_robar")%unit.title,"slow enough "+unit.model)
		g.police.reset()
		before = g.stats.get("com_steals",0)
		var total: int = g.npcs.size()
		g.interact()
		t._check(r.riding==unit and a.rider==null and not a.exhaust.playing and r.mounts.count(unit)==1 and not r.owners.has(unit),"exact transfer "+unit.model)
		if r.riding!=unit:
			a.reset()
			continue
		t._check(g.npcs.size()==total+1 and g.stats.get("com_steals",0)==before+1 and is_equal_approx(g.police.heat,75),"occupied theft and police "+unit.model)
		var owner = g.npcs.back()
		t._check(owner.state=="down" and owner.is_barking() and owner.age_years==look.age_years and owner.look_data.youth_style==look.youth_style and owner.voice==person.voice,"same dazed rider "+unit.model)
		r.tick(0.016,1,0,false)
		r.dismount()
		var visible := true
		for step in 28:
			owner.down_tick(0.08)
			var head: Vector3 = owner.inner.transform * owner.neck.transform * Vector3(0,1.38,0)
			visible = visible and owner._stars.visible
			for star in owner._stars.get_children():
				var delta: Vector3 = owner._stars.transform*star.position-head
				visible = visible and delta.dot(owner._stars.basis.y)>0.80 and delta.length()>0.86
		t._check(visible,"three stars clear of helmet throughout stun "+unit.model)
		g.player.p = hub+Vector2(7,7)
		if index==0 or index==2:
			var target: Vector3 = owner.global_position+Vector3.UP*1.04-owner.basis.z*0.33
			var offset: Vector3 = -owner.basis.x*4.6+owner.basis.z*1.5+Vector3.UP*(3.25 if index==0 else 5.0)
			g.cam.global_position = target+offset
			g.cam.look_at(target)
			owner.down_tick(0.01)
			await _photo(t,g,target,offset,"caida_"+unit.model)
		for step in 80:
			if owner.down_tick(0.06):
				break
		t._check(not owner._stars.visible and owner.inner.transform.is_equal_approx(Transform3D.IDENTITY),"stands up "+unit.model)
		owner.hide()
		g.phase = "free"
		_beside(g,unit,1)
		var remount: bool = r.interact() and r.riding==unit
		if remount:
			for step in 64:
				r.tick(1.0/60,1,0,false)
		t._check(remount and r.speed>0.1 and g.stats.com_steals==before+1 and g.police.heat==75,"drive again without another offence "+unit.model)
		r.dismount()
		unit.hide()
	# Bare hair and helmets use the same halo. Check several camera pitches
	# on a driver with a tall fringe, including the first second on the ground.
	var other = g._make_npc("",preload("res://scripts/jovenes.gd").model(3),"adult_m",hub)
	other.h = atan2(axis.x,axis.y)
	other.robbed()
	for height in [0.8,4.0,12.0]:
		g.cam.global_position = mid+out*3.4+Vector3.UP*height
		g.cam.look_at(mid)
		other.down_tick(0.06)
		var skull: Vector3 = other.neck.to_global(Vector3(0,1.38,0))
		var up: Vector3 = (g.cam.global_position-skull).normalized()
		var projected := true
		for star in other._stars.get_children():
			var delta: Vector3 = star.global_position-skull
			projected = projected and delta.slide(up).length()>0.79*other.size
		t._check(projected and other.fall_t<0 and other._stars.visible,"visible from camera height "+str(height))
	other.hide()
	g.player.fall_pose(1.0,false,PI/2)
	t._check(g.player._stars.visible and g.player._stars.get_child_count()==3,"player also gets three stars")
	g.player.stand_up()
	t._check(not g.player._stars.visible,"player recovers")
	g.phase = "free"
	g.player.p = hub
	r.reset()
	g.police.reset()
	t._check(r.stolen.is_empty() and _parking_intact(r),"reset cleans up thefts")
	# Discard the traffic snapshot from the thefts. With dev_blind set, the
	# camera check always succeeds, even for a visible spawn.
	g.traffic.clear()
	g.dev_blind = false
	for s in r.youth:
		s.wait = 9999
	var origins := [hub,g.world.ies.FRONT_S,g.world.paseo.O,g.world.climatizada.ORIGIN]
	for i in 40:
		var origin: Vector2 = origins[i/10]
		if i%10 == 0:
			g.player.p = origin
			g.player.sync()
			g.traffic._gather(origin)
			g.traffic._index()
		if a._spawn(origin):
			break
	t._check(a.rider!=null and not g.sees(a.rider.p),"real street spawn out of view")
	if a.rider:
		var start: Vector2 = a.rider.p
		await t._frames(45)
		t._check(a.rider and a.rider.p.distance_to(start)>0.1 and g.traffic._moving.any(func(o):return o[4]==a.rider),"street movement registered by traffic")
	if r.youth.size()>1:
		# Pick a real segment with a clear stretch for two friends.
		g.traffic.clear()
		var friend = r.youth[1]
		for i in 60:
			var origin: Vector2 = origins[i/15]
			g.player.p = origin
			g.player.sync()
			g.traffic._gather(origin)
			g.traffic._index()
			if a._spawn(origin) and (a.mate or a._pair(origin)):
				break
			a.reset()
		t._check(a.mate==friend and friend.mate==a and a.route.slice(a.route.size()-friend.route.size())==friend.route,"two friends share a route off camera")
		if a.mate:
			var start_a: Vector2 = a.rider.p
			var start_b: Vector2 = friend.rider.p
			await t._frames(35)
			t._check(a.rider and friend.rider and a.rider.p.distance_to(start_a)>0.1 and friend.rider.p.distance_to(start_b)>0.1 and a.rider.p.distance_to(friend.rider.p)>2.0,"friends moving in single file")
			if a.mate:
				var pos: Vector3 = (a.rider.global_position+friend.rider.global_position)*0.5
				await _photo(t,g,pos+Vector3.UP*1.1,a.rider.basis*Vector3(8,3.8,7.4),"colegas")
				g.phase = "free"
				friend.speed = 0.1
				_beside(g,friend.bike,1)
				if r.nearby()!=friend.bike:
					_beside(g,friend.bike,-1)
				t._check(r.interact() and a.mate==null and a.rider and not friend.rider,"taking the leader leaves the other rider in traffic")
				r.dismount()
	g.traffic.clear()
	t._check(r.youth.all(func(s):return not s.rider) and _parking_intact(r),"traffic clearing preserves parking")
