extends RefCounted

func run(t,g,shots: bool) -> void:
	var road = g.world.avenida_terradas
	if OS.get_cmdline_user_args().has("--cabinas"):
		g.menu.close()
		g.hud.play_ui.visible = false
		g.chavisca = false
		g.set_rain(false,1e9)
		g.set_time(13.45)
		await _phones(t,g,road.booth,shots)
		return
	t._check(road!=null and road.booth!=null,"avenue and public telephone")
	if road==null or road.booth==null:
		return
	await preload("res://scripts/prueba_salida_consuegra.gd").new().run(t,g,shots)
	if OS.get_cmdline_user_args().has("--glorieta"):
		return
	var phone = road.booth.terradas
	var b = phone.kiosk
	var p: Vector2 = phone.at
	var old: Transform3D = b.global_transform
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.chavisca = false
	g.set_rain(false,1e9)
	g.set_time(13.45)
	g.player.p = p+phone.facing*1.41
	g.player.sync()
	await t._frames(13)
	while road.next_car<road.PARK.size():
		road.park_next(g)
	t._check(road.trees.size()>=55 and road.lamps.size()==10 and road.signs.size()==4,"two tree lines and ten twin lamps")
	var clearance := INF
	for tree in road.trees:
		var q := Vector2(tree[0],tree[1])
		clearance = minf(clearance,MapData.road_edge_dist(q))
	t._check(clearance>0.42,"tree clearance %.2f m"%clearance)
	t._check(road.parked.size()>=4 and road.parked.all(func(c):return g.cars.has(c) and not c.running),"cars parked on the avenue")
	t._check(road.lamps.all(func(m):return m.get_child(1).scale.x<0.24),"thin lamp lenses")
	t._check(road.signs.all(func(m):return MapData.road_edge_dist(Vector2(m.global_position.x,m.global_position.z))>0.15),"street signs clear of both lanes")
	t._check(road.lamps.all(func(m):return m.freeze and m.get_meta("kind","")=="farola"),"lamps adopted")
	t._check(b.freeze and b.get_meta("kind","")=="cabina" and phone.near(g),"standing booth available")
	if shots:
		g.phase = "selfshot"
		g.player.visible = false
		await _photo(t,g,road,"paso",Vector3(-8.36,2.44,-2.36),Vector3(26,3.54,-1.37),55)
		await _photo(t,g,road,"esquina",Vector3(-6.13,2.13,-1.85),Vector3(1.7,1.58,-10.78),59)
		await _photo(t,g,road,"pino",Vector3(-2.21,2.18,-1.48),Vector3(6.39,2.72,10.22),56)
		await _photo(t,g,road,"cabina",Vector3(6.11,1.59,6.32),Vector3(7.87,1.45,10.42),47)
		await _photo(t,g,road,"aire",Vector3(-18,50,5.7),Vector3(82,0,0),57)
		g.player.p = road.spot(203,4)
		g.player.sync()
		await _photo(t,g,road,"salida",Vector3(171,13,0),Vector3(223,0.2,-1),48)
		g.set_time(23)
		g.player.p = road.spot(8,3)
		g.player.sync()
		await t._frames(6)
		await _photo(t,g,road,"noche",Vector3(-2,2.31,4),Vector3(29,2.86,2),58)
	g.set_time(13.4)
	g.player.visible = true
	g.phase = "free"
	g.player.p = p+phone.facing*1.55
	g.player.h = atan2(-phone.facing.x,-phone.facing.y)
	g.cam_yaw = g.player.h
	g.player.sync()
	await t._frames(6)
	g.interact()
	t._check(g._ask!=null and g._ask.options[-1][0]==Loc.t("cab_end"),"call menu only")
	if g._ask!=null:
		if shots:
			await t._shot("avenida_menu")
		g._choose(g._ask.options.size()-1)
		t._check(g.phase=="free" and g.phone_call==null,"hang up without a call")
		g.interact()
		if g._ask!=null:
			var money: int = g.money
			g._choose(g._ask.options.size()-2)
			t._check(g.phone_call!=null and g.phone_call.npc=="paca" and not g.player.phone and g.money==money,"courtesy call to Paca")
			await t._skip_dialog(false)
			t._check(g.phone_call==null and g.dlg==null,"line released")
			var saved: Array = g.recalls.duplicate()
			g.recalls.clear()
			g.recalls.append({"npc":"paca","kind":"ham"})
			g.interact()
			if g._ask!=null:
				t._check(g._ask.options.size()==2 and g._ask.options[0][0]==g.outgoing_calls()[0].text,"same callback as Agenda, no duplicate Paca")
				g._choose(0)
				t._check(g.phone_call!=null and g.phone_call.get("late",false) and g.recalls.is_empty(),"returning a missed errand respects the time limit")
				await t._skip_dialog(false)
			g.recalls.assign(saved)
	g.player.p = p-phone.facing*1.3
	t._check(not phone.near(g),"rear of booth does not trigger")
	g.player.p = p+phone.facing*1.42
	g.player.sync()
	var hit: Array = g.props.punch(p,Vector2.UP)
	t._check(hit[0]==1 and not b.freeze and not phone.near(g) and g.props.punch(p,Vector2.UP)[0]==0,"punch disables calls, no duplicate break")
	g.props.mend(true)
	t._check(b.freeze and phone.near(g) and b.global_transform.is_equal_approx(old),"phone works again after repair")
	g.player.p = p+phone.facing*5
	g.player.sync()
	var car := {"vel":Vector2(0,-4),"off":1.1,"h":PI,"p":p+Vector2(0,1.3),"spec":{},"r":0.83,"linear_velocity":Vector3(0,0,-4)}
	var crash: Array = g.props.sweep(car)
	await t._frames(58)
	t._check(crash[0]==1 and not b.freeze and b.global_position.distance_to(old.origin)>0.25,"vehicle knocks booth down")
	if shots:
		g.phase = "selfshot"
		g.player.visible = false
		var m: Vector3 = road.to_local(b.to_global(Vector3.UP*1.32))
		await _photo(t,g,road,"golpe",m+Vector3(-4,4.14,-3),m,55)
	g.props.mend(true)
	g.phase = "free"
	g.player.visible = true
	await _phones(t,g,road.booth,shots)

func _phones(t,g,phones,shots: bool) -> void:
	for phone in [phones.constitucion,phones.arcos]:
		var wall: bool = phone.wall_mounted
		var place := "arcos" if wall else "constitucion"
		var pos: Vector2 = phone.at
		var front: Vector2 = phone.facing
		var old: Transform3D = phone.kiosk.global_transform
		g.phase = "selfshot"
		g.player.visible = false
		g.player.p = pos+front*1.21
		g.player.sync()
		await t._frames(9)
		if shots:
			if wall:
				await _view(t,g,phone,place,Vector3(3.21,1.91,1.58),Vector3(-0.15,1.49,0),57)
				await _view(t,g,phone,"zaragoza",Vector3(6.89,2.01,2.07),Vector3(0,1.41,0.27),50)
				await _view(t,g,phone,"mural",Vector3(0.52,1.65,1.79),Vector3(0,1.41,0),56)
			else:
				await _view(t,g,phone,place,Vector3(1.59,2.64,7.36),Vector3(0.84,1.53,0),48)
				await _view(t,g,phone,"regidor",Vector3(3.82,1.85,4.36),Vector3(0,1.49,0),45)
				await _view(t,g,phone,"acera",Vector3(3.45,8.52,3.55),Vector3(0,0.45,0),61)
		g.phase = "free"
		g.player.visible = true
		g.player.h = atan2(-front.x,-front.y)
		g.cam_yaw = g.player.h
		g.player.sync()
		await t._frames(4)
		t._check(phones.near(g) and phone.near(g) and phone.kiosk.get_meta("kind","")=="cabina",place+" public telephone")
		var before: int = phone.serial
		g.interact()
		t._check(g._ask!=null and phone.serial==before+1 and g._ask.options[-1][0]==Loc.t("cab_end"),place+" dial at this phone")
		if g._ask!=null:
			var money: int = g.money
			g._choose(g._ask.options.size()-2)
			t._check(g.phone_call!=null and g.phone_call.npc=="paca" and not g.player.phone and g.money==money,place+" free call")
			await t._skip_dialog(false)
			t._check(g.phone_call==null and g.dlg==null,place+" released")
		g.player.p = pos-front
		t._check(not phones.near(g),place+" cannot dial through the back")
		g.player.p = pos+front*1.26
		g.player.sync()
		var hit: Array = g.props.punch(pos,front)
		t._check(hit[0]==1 and not phone.kiosk.freeze and not phones.near(g) and phones.terradas.kiosk.freeze,place+" isolated break")
		await t._frames(6)
		g.props.mend(true)
		await t._frames(3)
		t._check(phone.kiosk.freeze and phone.kiosk.visible and phone.kiosk.global_transform.is_equal_approx(old),place+" repaired in place")
		# The loose booth may have pushed the player away. Step back up to it.
		g.player.p = pos+front*1.28
		g.player.sync()
		await t._frames(3)
		g.interact()
		t._check(g._ask!=null and g._ask.options[-1][0]==Loc.t("cab_end"),place+" dial again after repair")
		if g._ask!=null:
			g._choose(g._ask.options.size()-1)
		var a: Vector2 = g.world.plaza.spot(30.7,-1.92) if wall else pos+front*2.15-phones.OUT*1.25
		var b: Vector2 = g.world.plaza.spot(24.4,-1.92) if wall else a-front*4.29
		g.player.p = a
		g.player.sync()
		await t._frames(3)
		var left: float = await t._walk_at(b,2.4)
		t._check(left<0.42,place+" walk past phone %.2f"%left)

func _view(t,g,phone,id: String,eye: Vector3,aim: Vector3,angle: float) -> void:
	var base: Transform3D = phone.global_transform
	if phone.wall_mounted:
		base.origin.y -= 1.41
	g.cam.global_position = base*eye
	g.cam.look_at(base*aim)
	g.cam.fov = angle
	g.lights.tick(0.61,phone.at)
	await t._shot("cabina_"+id)

func _photo(t,g,road,id: String,eye: Vector3,aim: Vector3,angle: float) -> void:
	var pt: Vector2 = road.spot(aim.x,aim.z)
	g.cam.global_position = MapData.at(road.spot(eye.x,eye.z),eye.y)
	g.cam.look_at(MapData.at(pt,aim.y))
	g.cam.fov = angle
	g.lights.tick(0.61,pt)
	await t._shot("avenida_"+id)
