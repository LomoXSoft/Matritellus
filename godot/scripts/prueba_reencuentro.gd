extends RefCounted

func run(t,g,shots: bool) -> void:
	var c = g.world.reencuentro
	t._check(c!=null,"frontage in town")
	if c==null:
		return
	g.chavisca = false
	g.rain = 0
	g.raining = false
	g.weekday = 5
	g.player.p = c.spot(15.8,8.94)
	g.player.sync()
	g.set_time(13.45)
	c._gate_tick(g,true,2.0)
	for i in 3:
		c._tend_vehicles(g,true,true)
	await t._frames(24)
	_audit(t,c,"open")
	t._check(c.parked.size()==3 and c.parked.all(func(e): return g.cars.has(e.car) and e.car.p.distance_to(e.at)<0.35),"three parked cars in their marked bays")
	var gutter_clear := true
	for i in range(1,c.pavement_edge.size()):
		for j in 17:
			var q: Vector2 = c.pavement_edge[i-1].lerp(c.pavement_edge[i],j/16.0)
			var p: Vector2 = c.spot(q.x,q.y)
			var r := MapData.nearest_road(p)
			var dist := (r.p as Vector2).distance_to(p)
			gutter_clear = gutter_clear and dist<5.35 and dist>4.65
	t._check(gutter_clear,"concrete meets all three sidewalk segments and leaves road clear")
	t._check(c.spot(0,0).distance_to(c.EAST)<0.01 and c.spot(26.69,0).distance_to(c.WEST)<0.02,"Viñas lot line")
	t._check(not c.closed.visible and not c.lit,"Saturday lunch")
	var checks = preload("res://scripts/prueba_centro_dia.gd").new()
	var drive := [c.spot(10,17),c.spot(10,9.43)]
	var walk := [c.spot(13.45,17),c.spot(13.45,10.71)]
	t._check(c.aperture==1.0 and checks._walk(g,drive) and checks._walk(g,walk),"open sliding gates from pavement")
	t._check(t._parcel_wall(g.world.get_world_3d().direct_space_state,c.spot(3,14),c.spot(3,11)),"solid fence beside driveway")
	for x in [11.74,13.55]:
		var path := [c.spot(x,11.1),c.spot(x,8.44),c.spot(x,5.43),c.spot(x,2.85),c.spot(x,1.81),c.spot(c.DOOR,1.81),c.spot(c.DOOR,0.96)]
		t._check(checks._walk(g,path),"clear to front door via "+str(x))
		var y := MapData.foot(c.spot(x,9.0))
		var step := 0.0
		for i in 83:
			var next := MapData.foot(c.spot(x,8.9-0.1*i))
			step = maxf(step,absf(next-y))
			y = next
		t._check(step<0.124 and absf(y-c.level)<0.01,"continuous approach "+str(x)+", worst step "+str(step))
	if shots:
		await _photo(t,g,c,"frente",[12.58,2.52,18.98],[13.35,1.56,0],55)
		await _photo(t,g,c,"calle",[1.9,2.45,17.92],[11.68,1.79,1],53)
		await _photo(t,g,c,"acera",[8.9,1.42,22.94],[13.17,0.93,6],54)
		await _photo(t,g,c,"sombra",[14.14,0.98,10.57],[5.3,0.37,6.17],60)
		await _photo(t,g,c,"acceso",[12.34,0.65,8.74],[13.06,1.46,0],60)
		await _photo(t,g,c,"planta",[14,28,21],[13,0,1.65],60)
	await _porch(t,g,shots,c,checks)
	g.set_time(21.75)
	await t._frames(5)
	t._check(c.lit and c._mats.garland.emission_energy_multiplier>1.0 and not c.closed.visible,"evening lighting")
	if shots:
		await _photo(t,g,c,"noche",[10.47,1.28,15.77],[12.22,1.94,1.1],57)
		await _photo(t,g,c,"entrada",[12.63,0.69,6.37],[13.28,1.26,0],66)
	g.set_time(23.8)
	await t._frames(5)
	t._check(not c.service.active and c.service.occupied.is_empty() and not c.service.waiter.visible,"porch empty at closing")
	t._check(not c.lit and c.closed.visible and c._mats.window.emission_energy_multiplier==0,"shutters and dining lights after hours")
	t._check(c.aperture==1.0 and checks._walk(g,walk),"egress kept clear for last customer")
	g.player.p = c.spot(6.7,17.1)
	g.player.sync()
	if not c.parked.is_empty():
		var car = c.parked[0].car
		var initial: Transform3D = car.global_transform
		car.global_position = MapData.at(c.spot(10,12.41),0.38)
		c._gate_tick(g,false,2.0)
		t._check(c.aperture==1.0,"car in doorway prevents closing")
		car.global_transform = initial
	c._gate_tick(g,false,0.36)
	t._check(c.aperture>0 and c.aperture<1,"gate in motion")
	c._gate_tick(g,false,2.0)
	for i in 3:
		c._tend_vehicles(g,false,true)
	await t._frames(3)
	_audit(t,c,"shut")
	var space: PhysicsDirectSpaceState3D = g.world.get_world_3d().direct_space_state
	t._check(c.aperture==0 and t._parcel_wall(space,drive[0],drive[1]) and t._parcel_wall(space,walk[0],walk[1]),"both gate leaves block entry")
	t._check(c.parked.is_empty(),"parking clears after hours")
	g.weekday = 0
	g.set_time(11.5)
	await t._frames(5)
	t._check(c.closed.visible and c._mats.bulb.emission_energy_multiplier==0,"Monday rest")
	if shots:
		await _photo(t,g,c,"cancela",[8.9,1.42,22.94],[13.17,0.93,6],54)
		await _photo(t,g,c,"lunes",[13.32,0.86,7.61],[13.34,1.42,0],62)
	g.player.p = c.spot(10,9.43)
	g.player.sync()
	c._traffic_timer = 0.0
	c._gate_tick(g,false,2.0)
	t._check(c.aperture==1.0,"safe exit after restoring a player inside a locked yard")
	g.player.p = c.spot(6.7,17.1)
	g.player.sync()
	c._gate_tick(g,false,2.0)
	g.chavisca = true
	await t._frames(4)
	c._gate_tick(g,true,2.0)
	await t._frames(2)
	t._check(not c.closed.visible and checks._walk(g,walk) and checks._walk(g,drive),"Golismeo reopens both entrances")

	await _inside(t,g,shots,c,checks)

func _porch(t,g,shots: bool,c,checks) -> void:
	var d = c.dentro
	var util = preload("res://scripts/prueba_trasgo.gd").new()
	var yard = c.service
	var first: Vector2 = c.spot(c.DOOR,c.PORCH_AISLE)
	t._check(c.tables.size()==8 and c.chairs.size()==8 and yard.active and not d.service.active,"four pairs and a separate porch service")
	for end in [1.23,25.39]:
		t._check(checks._walk(g,[first,c.spot(end,c.PORCH_AISLE)]),"continuous service lane to "+str(end))
	var peak: int = yard.seats().size()
	t._check(peak==(4 if Settings.lean() else 6) and yard.occupied.size()==peak and not yard.occupied.has(0) and not yard.occupied.has(1),"weekend peak leaves the first table free")
	t._check(util._seats_taken(g,c),"occupied seats unavailable")
	g.raining = true
	t._check(yard.seats().size()<=4,"rain reduces the porch crowd")
	g.raining = false
	g.set_time(16.33)
	for i in 360:
		yard.tick(0.1)
	t._check(yard.occupied.size()==1,"afternoon lull")
	g.set_time(13.45)
	for i in 420:
		yard.tick(0.1)
	t._check(yard.patrons.size()==peak and yard.occupied.size()==peak and yard.occupied.values().all(func(v): return v.path.is_empty() and not v.leaving),"lunch crowd walks in and reuses the same neighbours")
	if shots:
		util._at(g,c.spot(20.3,c.PORCH_AISLE))
		await t._frames(3)
		await _photo(t,g,c,"porche",[20.78,2.77,7.95],[20.75,1.27,1.53],64)
		util._at(g,c.spot(13.45,3.54))
		await t._frames(3)
		await _photo(t,g,c,"porche_este",[0.59,2.37,0.35],[2.78,1.215,1.79],58)
	if not yard.occupied.is_empty():
		var neighbour = yard.occupied.values()[0].npc
		util._at(g,neighbour.p-c.normal*0.99)
		g.interact()
		t._check(g.dlg!=null and g.dlg.get("from")==neighbour and neighbour.lines_key=="re_porch","talk to a diner from the porch aisle")
		checks._finish_chat(g)
		g.stand_up()
	var arrival: Vector2 = c.chairs[0]-c.normal*0.94
	util._at(g,arrival)
	g.money = 25
	g.comida.reset()
	g.interact()
	t._check(not g.sitting.is_empty() and g._dining_here()==d and d.prompt()==Loc.t("tr_seated"),"sit on porch and access this restaurant's menu")
	if not g.sitting.is_empty():
		g.interact()
		t._check(g._ask!=null and g._ask.options[3][0].contains(Loc.t("tr_solomillo")),"porch uses the local dishes")
		if g._ask!=null:
			g._choose(3)
		t._check(yard.carrying and g.money==13 and g.comida.today()==1 and d.dish.get_parent()==c,"only one payment, steak on the outdoor tray")
		g.interact()
		if g._ask!=null:
			t._check(not g._ask.options[3][1].is_valid(),"no repeat while the waiter is on his way")
			g._choose(4)
		var snap := false
		for i in 260:
			yard.tick(0.05)
			if not yard.carrying:
				break
			if shots and not snap and yard.waiter.position.x>9 and yard.waiter.position.x<10.9:
				snap = true
				await _photo(t,g,c,"bandeja",[7.05,1.82,2.25],[9.8,1.22,0.91],58)
		t._check(not yard.carrying and is_instance_valid(d.dish) and d.dish.position.distance_to(yard.destination)<0.02 and g.money==13,"steak arrives at the right chair")
		if shots:
			g.cam_yaw = atan2(-c.normal.x,-c.normal.y)
			g.cam_pitch = 0.39
			await t._frames(44)
			await t._shot("reencuentro_jugando")
			await _photo(t,g,c,"solomillo",[9.42,1.823,0.35],[7.28,1.12,1.72],60)
		g.stand_up()
		t._check(g.player.p.distance_to(arrival)<0.06,"stand back up in the clear lane")
	util._at(g,c.spot(15.8,8.94))

func _inside(t,g,shots: bool,c,checks) -> void:
	var d = c.dentro
	var util = preload("res://scripts/prueba_trasgo.gd").new()
	g.chavisca = false
	g.weekday = 5
	g.set_time(13.45)
	g.money = 46
	g.comida.reset()
	var clear := true
	for room in g.entradas.shops():
		if room!=d and room!=null and room.get("in_door") is Vector2:
			clear = clear and room.in_door.distance_to(d.in_door)>60
	t._check(clear and d.body==null and g.entradas.set_id_of(d)=="set_reencuentro" and g.entradas.set_at(d.in_spawn)==d,"registered independent lazy dining room")
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,false))
	await t._frames(5)
	g.entradas.tick(1)
	t._check(g.entradas.enter_here()==d,"door at the top of the ramp")
	g.entradas.enter()
	await t._frames(25)
	t._check(g.indoors and g.inside_of==d and d.visible and not c.service.active and c.service.occupied.is_empty(),"enter restaurant and release porch guests")
	if g.inside_of!=d:
		return
	t._check(d.chairs.size()==10 and absf(MapData.foot(d.in_spawn)-d.level)<0.02 and g.entradas.room(d).half>7,"seats, floor and camera")
	t._check(d.service.active and d.service.waiter.visible and d.service.bartender.visible and d.service.occupied.size()>=4 and not d.service.occupied.has(0),"Saturday lunch with table for the player")
	t._check(checks._walk(g,[d.in_spawn,d.spot(0,8.41),d.spot(-3.2,8.41),d.spot(-3.2,9.01)]),"route to counter")
	t._check(checks._walk(g,[d.in_spawn,d.spot(0,8.52),d.spot(4.1,8.52)]),"route through arch")
	if shots:
		await _photo(t,g,d,"comedor",[0.66,2.6,1.86],[0.02,1.47,8.16],68)
		await _photo(t,g,d,"barra",[-2.54,1.936,6.99],[-3.585,1.81,10.64],63)
		await _photo(t,g,d,"reloj",[0.72,1.681,4.14],[6.69,1.533,5.46],61)
		await _photo(t,g,d,"salon",[1.21,2.067,5.91],[4.58,1.95,10.04],64)
		await _photo(t,g,d,"mantel",[4.36,1.834,7.99],[4.11,1.138,10.17],51)
	if not d.service.occupied.is_empty():
		var neighbour = d.service.occupied.values()[0].npc
		util._at(g,neighbour.p-Vector2(0,0.98))
		g.interact()
		t._check(g.dlg!=null and g.dlg.get("from")==neighbour and neighbour.lines_key=="re_lunch","indoor conversation is local to the restaurant")
		checks._finish_chat(g)
		g.stand_up()
	util._at(g,d.spot(-3.22,8.89))
	g.interact()
	t._check(g._ask!=null and g._ask.options[2][0].contains(Loc.t("tr_gachas")),"own menu at bar")
	if g._ask!=null:
		if shots:
			await t._shot("reencuentro_carta")
		g._choose(2)
	t._check(g.money==39 and g.comida.today()==1 and is_instance_valid(d.dish),"gachas at counter")
	util._at(g,d.chairs[0]+Vector2(0,0.74))
	g.interact()
	t._check(not g.sitting.is_empty(),"sit down in cafe")
	g.interact()
	if g._ask!=null:
		g._choose(1)
	t._check(d.service.carrying and g.money==36 and g.comida.today()==2,"flan goes on tray")
	var clears_arch := true
	var captured := false
	for i in 200:
		d.service.tick(0.05)
		var tray_at: Vector3 = d.to_local(d.service.tray.global_position)
		clears_arch = clears_arch and not Rect2(1.47,7.25,0.98,1.03).has_point(Vector2(tray_at.x,tray_at.z)) and tray_at.y>0.90
		var q: Vector3 = d.service.waiter.position
		if shots and not captured and d.service.carrying:
			if absf(q.x-d.service.lane_x)<0.12 and q.z>3.6 and q.z<5.35:
				captured = true
				await _photo(t,g,d,"camarera",[-0.74,1.91,q.z-2.67],[0.52,1.22,q.z],52)
			elif q.z<1.50 and q.x>=2.0:
				captured = true
				await _photo(t,g,d,"camarera",[3.63,1.89,3.98],[2.30,1.15,1.26],53)
		if not d.service.carrying:
			break
	t._check(clears_arch,"tray clears the dining arch and table tops")
	t._check(is_instance_valid(d.dish) and not d.service.carrying and d.dish.position.distance_to(d.service.destination)<0.03,"dessert reaches player")
	if shots:
		await _photo(t,g,d,"flan",[4.19,1.831,4.27],[3.86,1.12,2.55],54)
	g.stand_up()
	var machine = d.maquinas_bar
	t._check(checks._walk(g,[d.in_spawn,d.spot(0,4.48),d.spot(-6.07,4.48)]),"aisle to machines")
	await _machines(t,g,d,util,shots,0)
	g.set_time(23.86)
	await t._frames(5)
	t._check(not d.service.active and machine.prompt().is_empty() and not d.open,"service and games close for the night")
	util._at(g,g.entradas.spot(d,true))
	g._door_cool = 0
	g.entradas.tick(1)
	g.entradas.leave()
	t._check(not g.indoors and not d.visible and d.body.collision_layer==0 and g.player.p.distance_to(d.out_spawn)<0.04,"leave after closing")
	g.set_time(13.45)
	await t._frames(3)
	g._use_door(true,d)
	t._check(d.maquinas_bar==machine and d.chairs.size()==10,"room reused")
	g.faint_wake("-")
	t._check(g.inside_of==null and not d.visible and not d.service.active,"medical exit")
	g.phase = "free"
	var tr = g.world.trasgo.dentro
	g._use_door(true,tr)
	await t._frames(8)
	await _machines(t,g,tr,util,shots,1)
	g._use_door(false,tr)
	var club = g.world.cuevas.dentro
	var was_open: bool = club.open
	club.open = true
	g._use_door(true,club)
	await t._frames(5)
	club.open = true
	await _machines(t,g,club,util,shots,2)
	g._use_door(false,club)
	club.open = was_open

func _machines(t,g,room,util,shots: bool,index: int) -> void:
	var m = room.maquinas_bar
	var a: Vector3 = m.global_transform*Vector3(0,0,1.57)
	util._at(g,Vector2(a.x,a.z))
	t._check(m.model==index and m.near()==0 and m.prompt().contains(m.NAMES[index]),"machine "+str(index)+" accessible")
	for ob in [m,room] if index==0 else [m]:
		var audit: Dictionary = t._zfight_scan_obra(ob)
		for group in audit.clusters.values():
			if group[0]>0.02:
				print("Surface ",ob.name," ",group[0]," ",group[7]," ",group[8]," at ",group[4]/group[5])
		t._check(audit.exact_area<=0.01,str(ob.name)+" overlap "+str(audit.exact_area)+" m², near "+str(audit.near_area))
	g.interact()
	t._check(g._ask!=null,"reels offered "+str(index))
	if g._ask==null:
		return
	g._choose(1)
	g.money = 0
	g.interact()
	t._check(g._ask!=null and g._ask.sel==1 and not g._ask.options[0][1].is_valid(),"no play on credit")
	g._choose(1)
	g.money = 1
	g.interact()
	g.money = 0
	g._choose(0)
	t._check(g.money==0 and m.fixed==-1 and g._ask==null,"recheck balance when confirming")
	g.money = 8
	g._refresh_counts()
	g.hud.tally._process(2.0)
	g.stats["rodillos_"+str(index)] = 250
	g.interact()
	var duplicate: Callable = g._ask.options[0][1]
	g._choose(0)
	duplicate.call()
	t._check(g.money==7 and m.fixed==0 and m.values.size()==(3 if index==0 else 9) and m.faces.size()==m.values.size(),"one euro for correct number of windows")
	m._process(0.32)
	g._choose(0)
	var snapshot: Array = m.values.duplicate()
	m._process(0.32)
	t._check(m.fixed==1 and m.values[0]==snapshot[0] and (index==0 or (m.values[3]==snapshot[3] and m.values[6]==snapshot[6])) and m.panel.visible,"first column held")
	g.entradas.camera(1.0,g.player.p)
	var frame: Array = m.view()
	t._check(g.cam.position.distance_to(frame[0])<0.24,"cabinet close-up")
	if shots and index==0:
		await t._shot("reencuentro_rodillos")
	g._choose(0)
	# Known boards isolate the wallet and UI from the random symbol stream.
	m.values = [[4,4,4],[2,2,2,1,1,1,0,1,3],[0,2,1,4,0,3,5,6,0]][index].duplicate()
	m._set_faces()
	duplicate = g._ask.options[0][1]
	g._choose(0)
	duplicate.call()
	var payout: int = [10,20,20][index]
	t._check(m.fixed==3 and g.money==7+payout and g.stats[m.record_key]==payout,"winning lines paid once")
	t._check(g.stats["rodillos_"+str(index)]==250,"old points separate from money")
	if shots and index>0:
		await t._shot("reencuentro_nueve"+str(index))
	if index==2:
		g._choose(1)
		if shots:
			await t._shot("reencuentro_elegir")
		g._choose(2)
		t._check(g.money==27 and m.pick<0,"keep the prize instead of guessing")
		for face in [0,1]:
			var balance: int = g.money
			g._choose(0)
			m.values = [0,2,3,1,1,1,2,3,4]
			m._set_faces()
			g._choose(1)
			t._check(g.money==balance-1+6,"stop all and collect a row")
			g._choose(1)
			duplicate = g._ask.options[face][1]
			g._choose(face)
			duplicate.call()
			t._check(m.flipping and m.pick==face and g.money==balance-1,"only the last prize at stake")
			m.side = 0
			m._process(0.44)
			t._check(m.flipping and m.flight>0 and g.money==balance-1,"coin animated before reveal")
			duplicate = g._ask.options[0][1]
			if face==0:
				m._process(1.16)
			else:
				g._choose(0)
			duplicate.call()
			t._check(not m.flipping and g.money==balance-1+(12 if face==0 else 0),"coin resolves once, win or loss")
			if shots:
				await t._shot("reencuentro_moneda" if face==0 else "reencuentro_cruz")
	g._choose(1)
	t._check(g.phase=="free" and m.panel==null and g._ask==null,"game exited")
	g.money = 1
	g.interact()
	g._choose(0)
	m.values = [0,1,2] if index==0 else [0,1,2,2,3,4,4,0,1]
	g._choose(1)
	t._check(g.money==0 and g._ask.sel==1 and m.prize==0,"last coin lost, replay disabled")
	g._choose(1)
	if shots:
		var eye: Vector3 = m.transform*Vector3(1.48,1.42,3.38)
		var aim: Vector3 = m.transform*Vector3(0.56,1.12,0.45)
		await _photo(t,g,room,"maquina"+str(index),[eye.x,eye.y,eye.z],[aim.x,aim.y,aim.z],50)
	if index!=0:
		return
	var hits: Array = []
	t._check(m.payout([1,4,1],0,hits)==1 and m.payout([0,0,0],0,hits)==5 and m.payout([4,4,4],0,hits)==10,"easy refund, triple and hearts")
	var cross := [0,2,0,3,0,4,0,1,0]
	t._check(m.payout(cross,1,hits)==0 and m.payout(cross,2,hits)==40 and hits.size()==2,"only hard scores diagonals")
	t._check(m.payout([0,0,0,0,0,0,0,0,0],2,hits)==100 and hits.size()==5,"five distinct winning lines")
	a = m.global_transform*Vector3(1.15,0,1.537)
	util._at(g,Vector2(a.x,a.z))
	g.stats.tomasa = ""
	g.interact()
	t._check(g._ask!=null and g._ask.sel==1,"locked before Tomasa")
	if g._ask==null:
		return
	g._choose(1)
	g.stats.tomasa = "done"
	g.money = 5
	g.interact()
	t._check(g._ask!=null and g._ask.sel==1,"cannot buy on credit")
	g._choose(1)
	g.money = 18
	g._refresh_counts()
	var old: int = g.fumar.charges()
	var bag = g.inventario
	var n: int = g.stats.get("inv",{}).get("cajetilla",0)
	g.interact()
	var stale: Callable = g._ask.options[0][1]
	g._choose(0)
	stale.call()
	t._check(g.money==12 and g.fumar.charges()==old and g.stats.inv.get("cajetilla",0)==n+1,"one sealed pack, no loose cigarettes, even after replay")
	g.interact()
	g._choose(0)
	t._check(g.money==6 and g.stats.inv.get("cajetilla",0)==n+2,"pack stack")
	bag.tab = 0
	bag.show_bag()
	bag.sel = bag.normal_items().find_custom(func(it): return it.id=="cajetilla")
	bag.queue_redraw()
	if shots:
		await t._shot("reencuentro_cajetilla")
	var today: int = g.fumar.today()
	t._check(bag.use_selected() and g.stats.inv.get("cajetilla",0)==n+1 and g.fumar.charges()==old+20,"unseal just one pack")
	t._check(g.stats.tomasa=="done" and g.fumar.today()==today,"opening a pack does not smoke or change the quest")
	bag.close()

func _audit(t,c,state: String) -> void:
	var audit: Dictionary = t._zfight_scan_obra(c)
	t._check(audit.exact_area<0.01,state+" overlap "+str(audit.exact_area)+" m², near "+str(audit.near_area)+" m²")

func _photo(t,g,c,title: String,eye: Array,aim: Array,fov: float) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	var old: float = g.cam.fov
	g.cam.position = c.transform*Vector3(eye[0],eye[1],eye[2])
	g.cam.look_at(c.transform*Vector3(aim[0],aim[1],aim[2]))
	g.cam.fov = fov
	await t._shot("reencuentro_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
