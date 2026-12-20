extends RefCounted

func run(t,g,shots: bool) -> void:
	var c = g.world.taperia
	t._check(c!=null,"tapas court reserved")
	if c==null:
		return
	g.chavisca = false
	g.set_rain(false,1e9)
	g.weekday = 5
	g.player.p = c.spot(10,25)
	g.player.sync()
	g.set_time(13.45)
	c._process(2)
	for i in 4:
		c._parked(g,true,true)
	await t._frames(8)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var check = preload("res://scripts/prueba_centro_dia.gd").new()
	t._check(c.opened and c.aperture==1 and not c.shutters.visible,"Saturday lunch")
	t._check(c.spot(19.85,0).distance_to(Vector2(548.7,-877.91))<0.03,"follows atr_0005")
	t._check(c.tables.size()==17 and c.chairs.size()==34,"terrace furniture")
	for chair in c.chairs:
		var chair_p: Vector2 = chair
		t._check(preload("res://scripts/asientos.gd").list.any(func(s): return s.c.distance_to(chair_p)<0.03),"seat on terrace "+str(chair))
	var front: Vector2 = c.gate
	var outside: Vector2 = c.spot(front.x,front.y+2.55)
	var inside: Vector2 = c.spot(front.x,front.y-1.6)
	var path := [outside,inside,c.spot(10.2,9.3),c.spot(10.22,5.77),c.spot(8.43,4.87),c.spot(6.6,4.78),c.spot(5.96,1.05)]
	var gap := 0.0
	for j in 28:
		var p: Vector2 = c.spot(10,0.77+0.5*j)
		gap = maxf(gap,absf(MapData.foot(p)-MapData.height(p)-c.LIFT))
	t._check(gap<0.01,"continuous floor through the terrace "+str(gap))
	t._check(check._walk(g,path),"pass beneath the old shed and reach the bar")
	t._check(t._parcel_wall(space,c.spot(4.2,23),c.spot(4.2,19.5)),"fence on the left")
	t._check(t._parcel_wall(space,c.spot(15.7,22),c.spot(15.7,18.3)),"fence on the right")
	t._check(t._parcel_wall(space,c.spot(5.96,1.05),c.spot(5.96,-2)),"back wall retained")
	t._check(t._parcel_wall(space,c.spot(4.84,10),c.spot(2.4,10)),"decorative bus is solid")
	t._check(check._walk(g,[c.spot(10,11.06),c.spot(15,11.06),c.spot(15,15.2),c.spot(15.9,14.54),c.spot(19.77,14.54),c.spot(24.6,14.54),c.spot(26.77,14.54)]),"open aisle to far bay of tent")
	t._check(c.parked.size()==4 and c.parked.all(func(e): return g.cars.has(e.car) and MapData.road_edge_dist(e.at)>3.25),"four ordinary vehicles clear of the street")
	t._check(t._parcel_wall(space,c.spot(13.81,29.21),c.spot(15.5,29.21)),"street tree by the apron")
	t._check(c.B.x>28 and c.gate.y>20,"wide court and lane to the canopy")
	if shots:
		await _photo(t,g,c,"calle",Vector3(11.9,2.58,37.5),Vector3(14.5,2.73,15.6),59)
		await _photo(t,g,c,"patio",Vector3(16.81,2.73,30.09),Vector3(14.55,2.45,17.18),75)
		await _photo(t,g,c,"autobus",Vector3(10.8,2.16,12.77),Vector3(2.4,2.58,12.52),64)
		await _photo(t,g,c,"plataforma",Vector3(6.34,1.72,17.58),Vector3(3.31,1.77,15.92),65)
		await _photo(t,g,c,"carpa",Vector3(16.99,2.08,11.4),Vector3(23.4,1.81,15.7),70)
		await _photo(t,g,c,"lona",Vector3(16.1,2.09,14.55),Vector3(26.1,2.17,14.96),73)
		await _photo(t,g,c,"derecha",Vector3(22.32,2.20,31.43),Vector3(18,2.87,14.25),60)
		await _photo(t,g,c,"frente",Vector3(9.54,1.98,30.23),Vector3(9.76,3.43,18.57),58)
		await _photo(t,g,c,"aerea",Vector3(9,39.5,28),Vector3(14,1,11),55)
		await _photo(t,g,c,"terraza",Vector3(8.06,1.97,2.16),Vector3(18.14,1.76,9.65),66)
		await _photo(t,g,c,"mesas",Vector3(10.62,2.16,18.21),Vector3(7.5,1.69,6.45),69)
		g.set_time(22)
		c._process(2)
		await _photo(t,g,c,"noche",Vector3(9.54,1.98,30.23),Vector3(9.76,3.43,18.57),58)
		t._check(c.lit,"lit at night")
	var camera_before: Transform3D = g.cam.global_transform
	g.player.p = c.spot(21.33,15.21)
	g.cam.global_position = c.transform*Vector3(21.33,1.67,15.21)
	c._process(2)
	t._check(c.tent.visible and c.parasols.visible,"keep the tent in first person")
	g.cam.global_position = c.transform*Vector3(21.33,6.1,15.21)
	c._process(2)
	t._check(not c.tent.visible,"tent cuts away overhead")
	g.player.p = c.spot(10,7)
	g.cam.global_position = c.transform*Vector3(10,1.67,7)
	c._process(2)
	t._check(c.canopy.visible and c.parasols.visible,"keep the metal roof at eye level")
	g.cam.global_position = c.transform*Vector3(10,6.1,7)
	g.weekday = 1
	c._process(2)
	t._check(not c.opened and not c.lit and c.aperture==1 and c.shutters.visible,"Tuesday closing leaves the exit clear")
	t._check(not c.porch.visible or not c.canopy.visible,"canopy cuts away over player")
	g.cam.global_transform = camera_before
	g.player.p = c.spot(10,25)
	c._process(2)
	await t._frames(5)
	t._check(c.aperture==0 and t._parcel_wall(space,outside,inside),"closed gate blocks entry")
	g.set_time(11)
	for i in 4:
		c._parked(g,false,true)
	t._check(c.parked.is_empty(),"parking clears at closing")
	if shots:
		await _photo(t,g,c,"cerrada",Vector3(9.54,1.98,30.23),Vector3(9.76,3.43,18.57),58)
	g.chavisca = true
	c._process(2)
	await t._frames(4)
	t._check(c.aperture==1 and not t._parcel_wall(space,outside,inside),"Golismeo keeps the entrance open")
	await _inside(t,g,c,check,shots)

func _inside(t,g,c,check,shots: bool) -> void:
	var d = c.dentro
	var util = preload("res://scripts/prueba_trasgo.gd").new()
	var clear := true
	for room in g.entradas.shops():
		if room!=d and room!=null and room.get("in_door") is Vector2:
			clear = clear and room.in_door.distance_to(d.in_door)>60
	t._check(clear and d.body==null and g.entradas.set_id_of(d)=="set_taperia" and g.entradas.set_at(d.in_spawn)==d,"separate lazy dining room")
	g.chavisca = false
	g.weekday = 5
	g.set_time(13.45)
	g.money = 18
	g.comida.reset()
	g._door_cool = 0
	util._at(g,g.entradas.spot(d,false))
	await t._frames(5)
	g.entradas.tick(1)
	t._check(g.entradas.enter_here()==d and d.open,"door at the back of the terrace")
	g.entradas.enter()
	# Inspect the building before moving staff and meals join the scene.
	var audit: Dictionary = t._zfight_scan_obra(d)
	for group in audit.clusters.values():
		if group[9] and group[0]>0.0002:
			print("Surface ",group[0]," ",group[7]," ",group[8]," at ",group[4]/group[5])
	t._check(audit.exact_area<=0.01,"tapas room overlap "+str(audit.exact_area)+" near "+str(audit.near_area))
	await t._frames(25)
	t._check(g.indoors and g.inside_of==d and d.visible,"enter tapas bar")
	if g.inside_of!=d:
		return
	t._check(d.chairs.size()==10 and absf(MapData.foot(d.in_spawn)-d.level)<0.02 and g.entradas.room(d).half>7,"seats, floor and camera")
	t._check(d.minute==int(g.clock*60) and d.hands.size()==2,"wall clock shows game time")
	t._check(d.service.active and d.service.waiter.visible and d.service.bartender.visible and d.service.occupied.size()>=4 and not d.service.occupied.has(0),"Saturday lunch with two seats free")
	t._check(check._walk(g,[d.in_spawn,d.spot(0,8.41),d.spot(-3.2,8.41),d.spot(-3.2,9.01)]),"route to bar")
	t._check(check._walk(g,[d.in_spawn,d.spot(0,9.21),d.spot(0.85,10.65),d.spot(1.905,10.65)]),"aisle to machines")
	if shots:
		await _photo(t,g,d,"comedor",Vector3(0,2.48,1.91),Vector3(-0.49,1.51,8.22),69)
		await _photo(t,g,d,"barra",Vector3(-3.79,1.85,6.98),Vector3(-3.44,1.76,10.64),63)
		await _photo(t,g,d,"salon",Vector3(0.23,1.92,5.08),Vector3(4.36,1.69,9.81),67)
		await _photo(t,g,d,"puerta",Vector3(-0.98,2.01,6.51),Vector3(0.16,1.57,0),67)
		await _photo(t,g,d,"maquinas",Vector3(1.68,1.64,8.94),Vector3(1.31,1.19,11.73),55)
	var machine = d.maquinas_bar
	var a: Vector3 = machine.global_transform*Vector3(0,0,1.57)
	util._at(g,Vector2(a.x,a.z))
	await _bus(t,g,machine,util,shots)
	util._at(g,d.spot(-3.22,8.89))
	g.interact()
	t._check(g._ask!=null and g._ask.options[1][0].contains(Loc.t("tr_tortilla")),"menu at the counter")
	if g._ask!=null:
		if shots:
			await t._shot("partida_carta")
		g._choose(1)
	t._check(g.money==15 and g.comida.today()==1 and is_instance_valid(d.dish),"omelette at the counter")
	if shots:
		await _photo(t,g,d,"pincho",Vector3(-2.73,1.77,9.23),Vector3(-3.28,1.26,10.18),44)
	util._at(g,d.chairs[0]+Vector2(0,0.74))
	g.interact()
	t._check(not g.sitting.is_empty() and g._dining_here()==d,"seat and dining context")
	g.interact()
	if g._ask!=null:
		g._choose(3)
	t._check(d.service.carrying and g.money==8 and g.comida.today()==2,"gachas on the tray")
	for i in 200:
		if not d.service.carrying:
			break
		d.service.tick(0.05)
	t._check(is_instance_valid(d.dish) and not d.service.carrying and d.dish.position.distance_to(d.service.destination)<0.03,"gachas delivered to the right seat")
	if shots:
		await _photo(t,g,d,"gachas",Vector3(3.14,1.84,4.5),Vector3(4.06,1.04,2.68),50)
	g.stand_up()
	util._at(g,d.spot(-3.22,8.89))
	g.money = 1
	g.interact()
	t._check(g._ask!=null and not g._ask.options[0][1].is_valid(),"insufficient cash")
	if g._ask!=null:
		g._choose(4)
	g.weekday = 0
	g.set_time(16.55)
	await t._frames(6)
	t._check(d.minute==int(g.clock*60) and d.minute>=990,"wall clock follows time change")
	t._check(not d.open and not d.service.active and d.prompt().is_empty() and machine.prompt().is_empty() and c.aperture==1,"Monday close keeps the exit open")
	if shots:
		await _photo(t,g,d,"cierre",Vector3(0,2.52,1.93),Vector3(-0.49,1.51,8.22),69)
	util._at(g,g.entradas.spot(d,true))
	g._door_cool = 0
	g.entradas.tick(1)
	g.entradas.leave()
	t._check(not g.indoors and not d.visible and d.body.collision_layer==0 and g.player.p.distance_to(d.out_spawn)<0.04,"back under the porch after closing")
	g._door_cool = 0
	util._at(g,d.door_out)
	g.entradas.tick(1)
	t._check(g.entradas.enter_here()!=d and g.entradas.shut_here()==d,"closed bar denies re-entry")
	g.player.p = c.spot(10,25)
	c._process(2)
	t._check(c.aperture==0,"gate shuts once the last customer is out")
	g.set_time(13.45)
	await t._frames(3)
	g._use_door(true,d)
	t._check(d.maquinas_bar==machine and d.chairs.size()==10,"reuse dining room")
	g._use_door(false,d)

func _bus(t,g,m,util,shots: bool) -> void:
	var audit: Dictionary = t._zfight_scan_obra(m)
	for group in audit.clusters.values():
		if group[9]:
			print("Cabinet ",group[0]," ",group[7]," ",group[8]," at ",group[4]/group[5])
	t._check(audit.exact_area<=0.01,"bus cabinet overlap "+str(audit.exact_area))
	t._check(m.model==3 and m.near()==0 and m.prompt().contains(m.NAMES[3]),"two-decker reachable next to bar")
	var keep: int = g.money
	g.money = 0
	g.interact()
	t._check(g._ask!=null and not g._ask.options[0][1].is_valid(),"no play on credit")
	if g._ask==null:
		return
	g._choose(1)
	g.money = 10
	g._refresh_counts()
	g.interact()
	if g._ask==null:
		t._check(false,"missing spin prompt")
		return
	var stale: Callable = g._ask.options[0][1]
	g._choose(0)
	stale.call()
	t._check(g.money==9 and m.values.size()==6 and m.windows.size()==6 and m.icons.size()==7,"one euro for both decks")
	m._process(0.32)
	g._choose(0)
	var held: Array = m.values.duplicate()
	m._process(0.31)
	t._check(m.fixed==1 and m.values[0]==held[0] and m.values[3]==held[3],"first pair held together")
	g._choose(0)
	m.values = [0,1,0,1,0,1]
	m._set_faces()
	g._choose(0)
	t._check(m.transfer and g._ask.options.size()==3 and g.money==9,"one available transfer before payout")
	if shots:
		g._ask_move(1)
		g.entradas.camera(1.0,g.player.p)
		await t._shot("partida_transbordo")
	stale = g._ask.options[1][1]
	g._choose(1)
	stale.call()
	t._check(not m.transfer and m.prize==17 and g.money==26 and m.won_lines==[0,1],"free swap wins bus and mill triples exactly once")
	if shots:
		await t._shot("partida_premio")
	g._choose(0)
	m.values = [2,0,4,0,1,6]
	m._set_faces()
	g._choose(1)
	t._check(m.fixed==3 and not m.transfer and m.prize==0 and g.money==25,"no impossible transfer offered")
	g._choose(0)
	m.values = [4,4,3,1,6,4]
	m._set_faces()
	g._choose(1)
	t._check(m.transfer,"second spin offers a fresh transfer")
	g._choose(0)
	t._check(not m.transfer and m.prize==0 and g.money==24,"wrong column ends the spin")
	g._choose(0)
	m.values = [1,2,3,0,0,0]
	m._set_faces()
	g._choose(1)
	t._check(m.prize==12 and m.won_lines==[1] and g.money==35 and not m.transfer,"direct triple on lower deck")
	g._choose(1)
	t._check(g._ask==null and not m.is_processing() and m.panel==null and m.fixed==-1,"cabinet releases controls")
	var at: Vector3 = m.global_transform*Vector3(m.OFFSET,0,1.57)
	util._at(g,Vector2(at.x,at.z))
	t._check(m.near()==1 and m.prompt()==Loc.t("maq_tobacco"),"second machine reachable independently")
	var tomasa = g.stats.get("tomasa")
	g.stats.tomasa = ""
	g.interact()
	t._check(g._ask!=null and not g._ask.options[0][1].is_valid(),"tobacco still needs the delivery")
	if g._ask!=null:
		g._choose(1)
	g.stats.tomasa = "done"
	var packs: int = g.stats.get("inv",{}).get("cajetilla",0)
	var loose: int = g.fumar.charges()
	g.interact()
	if g._ask!=null:
		g._choose(0)
	t._check(g.money==29 and g.stats.inv.get("cajetilla",0)==packs+1 and g.fumar.charges()==loose,"one sealed pack for six euros")
	if tomasa==null:
		g.stats.erase("tomasa")
	else:
		g.stats.tomasa = tomasa
	g.money = keep
	g._refresh_counts()

func _photo(t,g,c,title: String,eye: Vector3,aim: Vector3,fov: float) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	var fov_before: float = g.cam.fov
	g.cam.global_position = c.transform*eye
	g.cam.look_at(c.transform*aim)
	g.cam.fov = fov
	if not g.indoors:
		g.lights.tick(0.55,c.spot(10,10))
	await t._shot("partida_"+title)
	g.cam.fov = fov_before
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
