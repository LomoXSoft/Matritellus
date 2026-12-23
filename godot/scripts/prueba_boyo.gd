extends RefCounted

func run(t,g) -> void:
	var place = g.world.boyo
	var room = place.tienda
	var service = g.mostrador.boyo
	var n = service.clerk
	g.menu.close()
	g.phase = "free"
	g.set_rain(false,1e9)
	g.weekday = 1
	g.set_time(11.0)
	g.hud.play_ui.visible = false
	g.player.p = place.spot(2.5,13)
	g.player.sync()
	g.mostrador.settle()
	t._check(room in g.entradas.shops() and g.entradas.set_id_of(room)=="set_boyo","Boyo | entrada y nombre")
	t._check(n==g.named.boyo and n.shown_name()=="Boyo" and n.look_data.face==0 and n.look_data.build<1.0,"Boyo | Sergio")
	t._check(place.open_at(1,11.0),"Boyo | abre")
	t._check(place.open_at(1,15.0)==g.chavisca and place.open_at(6,11.0)==g.chavisca and place.open_at(5,18.0),"Boyo | horario")
	if t.shots:
		place.set_process(false)
		g.entradas.hide()
		for state in [false,true]:
			place.set_open(state)
			t._check(room.open==state and place.closed.visible!=state and place.daytime.visible==state,"Boyo | cancela y puerta")
			await t._view_at(MapData.at(place.spot(2.7,6.17),1.72),MapData.at(place.spot(2.55,0),2.29),"boyo_abierto" if state else "boyo_cerrado",51)
		await t._view_at(MapData.at(place.spot(-2.2,3.8),1.62),MapData.at(place.spot(3.55,0),2.18),"boyo_calle",55)
		place.set_process(true)
		g.entradas.show()
	place.set_open(true)
	g.player.p = g.entradas.spot(room,false)
	g.player.sync()
	g._door_cool = 0.0
	g.entradas.tick(1.0)
	t._check(g.entradas.enter_here()==room,"Boyo | flecha de la calle")
	g.entradas.enter()
	var camera: Dictionary = g.entradas.room(room)
	t._check(camera.deep==14.0 and camera.half==4.8,"Boyo | cámara hasta el fondo")
	t._check(g.inside_of==room and not n.away and service._present(),"Boyo | dependiente presente")
	g.player.p = room.counter_front
	g.player.h = -PI/2
	g.player.sync()
	if t.shots:
		g.player.visible = false
		g.entradas.hide()
		await t._frames(24)
		await t._view_at(room.to_global(Vector3(3.6,2.18,.98)),room.to_global(Vector3(-1.6,1.42,5.16)),"boyo_bazar",71)
		await t._view_at(room.to_global(Vector3(-.96,1.96,3.37)),room.to_global(Vector3(-3.8,1.52,2.8)),"boyo_sergio",55)
		g.player.visible = true
		g.entradas.show()
	else:
		await t._frames(24) # Let the shop and character enter the camera, as in the photo run.
	g.player.p = room.in_door+Vector2(1.7,10.8)
	g.player.h = 0
	g.player.sync()
	g.mostrador._clerks_tick()
	# A turn left over from serving us up close is not evidence of tracking at distance.
	var before: Transform3D = g.cam.global_transform
	# Stand the camera in the aisle. Headless rendering has no frustum, so
	# keep Boyo inside the normal near-camera animation radius.
	g.cam.make_current()
	g.cam.look_at_from_position(n.global_position.lerp(g.player.global_position,0.4)+Vector3.UP*1.6,n.global_position+Vector3.UP)
	n.neck.rotation.y = 0.0
	for i in 12: g._update_npcs(.04,g.player.p)
	print("BOYO mirada: cliente ",g.player.p.distance_to(n.p),"m, cuello ",n.neck.rotation.y,", cámara ",MapData.sunk_eye.distance_to(n.p),"m")
	g.cam.global_transform = before
	g.cam.reset_physics_interpolation()
	t._check(g.player.p.distance_to(n.p)>9 and g.mostrador.watching==n and n.neck.rotation.y<-.1 and n.p.distance_to(room.keeper_spot)<.1,"Boyo | sigue al cliente a más de nueve metros")
	service.cooldown = 0.0
	n._bark_t = 0
	var old: int = service.next_line
	service.tick(4.5)
	t._check(service.next_line==old+1 and n.is_barking(),"Boyo | improperio al darle la espalda")
	if t.shots:
		await t._view_at(room.to_global(Vector3(.34,2.07,5.04)),room.to_global(Vector3(-3.8,1.85,2.8)),"boyo_grito",55)
	g.player.h = g.player.p.angle_to_point(n.p)*-1+PI/2
	service.tick(.5)
	t._check(service.observing and service.quiet==0,"Boyo | se corta")
	g.player.p = room.counter_front
	g.player.h = -PI/2
	g.player.sync()
	var food: Dictionary = service.catalog("comida")
	var stock: Dictionary = service.catalog("bazar")
	print("BOYO productos ",food.size()+stock.size()," comida ",food.size()," bazar ",stock.size())
	t._check(food.cafe.price==2 and food.vino.price==10 and stock.galletas_perro.price==7 and stock.galletas_perro.units==5,"Boyo | precios y lotes")
	var complete := true
	for item in food.keys()+stock.keys():
		complete = complete and Loc.TX.has("inv_n_"+item)
	t._check(complete,"Boyo | nombres de los artículos")
	t._check(service.catalog("casa").is_empty() and service.catalog("moda").is_empty(),"Boyo | sin muebles ni probador")
	var blocked := true
	var balance: int = g.money
	for id in ["m_chandal","m_bragas","m_bragas4","m_pijama","m_calcetines","m_babuchas","m_cinturon","m_monedero","m_bolso","careta","enea"]:
		blocked = blocked and not stock.has(id) and not food.has(id) and not service.buy(id,"bazar")
	t._check(blocked and not service.buy("enea","casa") and g.money==balance,"Boyo | sin compras indirectas")
	t._check(stock.has_all(["m_olla","m_hilo","m_tela","m_manta","m_alfombra","m_geranio","m_oso"]) and food.has_all(["kebab","gaseosa","m_pollo"]),"Boyo | conserva el resto del surtido")
	g.talk_to(n)
	t._check(g._ask!=null,"Boyo | hablar")
	g._ask_pick(0)
	t._check(g._ask.options.size()==3 and g._ask.options[0][0]==Loc.t("boyo_comida") and g._ask.options[1][0]==Loc.t("boyo_bazar"),"Boyo | dos secciones y salir")
	if t.shots: await t._shot("boyo_menu")
	g._ask_pick(0)
	t._check(g.phase=="compra" and g.mostrador.till._price("cafe")==2,"Boyo | caja")
	var was: int = g.money
	g.money = 1
	t._check(not service.buy("cafe","comida") and g.money==1,"Boyo | sin saldo")
	g.money = 500
	var coop_before: bool = g.coop
	var coffees: int = g.stats.get("inv",{}).get("cafe",0)
	g.coop = true
	g.mostrador.input("pick_"+str(food.keys().find("cafe")))
	g.mostrador.input("accept")
	g.coop = coop_before
	t._check(g.money==498 and g.stats.inv.cafe==coffees+1 and g.mostrador.till.spent==2,"Boyo | pago e inventario")
	if t.shots: await t._shot("boyo_caja")
	g.mostrador.close()
	service.browse("bazar","free")
	var bowls: int = g.stats.inv.get("m_olla",0)
	g.coop = true
	g.mostrador.input("pick_"+str(stock.keys().find("m_olla")))
	g.mostrador.input("accept")
	g.coop = coop_before
	t._check(g.money==479 and g.stats.inv.get("m_olla",0)==bowls+1,"Boyo | menaje con recargo redondeado")
	if t.shots: await t._shot("boyo_menaje")
	g.mostrador.close()
	g.money = was
	g.player.p = g.entradas.spot(room,true)
	g.player.sync()
	g._door_cool = 0.0
	g.entradas.tick(1.0)
	t._check(g.entradas.exit_here()==room,"Boyo | flecha de salida")
	g.entradas.leave()
	t._check(not g.indoors and not service.buy("cafe","comida") and g.player.p.distance_to(room.out_spawn)<.05,"Boyo | salida")
	_routines(t,g,service)

func _routines(t,g,service) -> void:
	var p = g.paseos
	var n = service.clerk
	var room = service.inside
	var shop = g.mostrador.shop("boyo")
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.phase = "free"
	g.talk_npc = null
	g.dlg = null
	g._ask = null
	g.side = null
	g.marcas._list.clear()
	for row in [[0,14.0,17.0,"precios"],[1,14.0,17.0,"barrio"],[1,21.0,24.0,"tapa"],[5,21.0,24.0,"plaza"],[6,10.0,14.0,"plaza"],[6,16.0,22.0,"molino"],[0,21.0,24.0,"barrio"]]:
		g.weekday = row[0]
		g.set_time(row[1])
		g.player.p = room.out_spawn
		g.mostrador.settle()
		g.mostrador._clerks_tick()
		var label: String = "%s %s" % [row[0],row[3]]
		t._check(p.out(n) and not n.away and not g.mostrador.at_work(shop) and not g.mostrador.talk(n),"Boyo | fuera del bazar "+label)
		var reached := false
		var door: Vector2 = p.walk_spot(n)
		var goal: Vector2 = service._destination(row[3])
		var duration: float = sim.h._duration(door,p.route(door,goal),n.wspeed)
		while g.clock < row[2]:
			g.player.p = n.p + Vector2(3,0)
			service.outside(false,false)
			if service.activity == row[3] and service.arrived and n.p.distance_to(goal) <= 2.5:
				reached = true
			sim._step(n)
			g.clock += 24.0/g.day_seconds
			g.time += 1
		print("BOYO ",label," trayecto ",duration,"s, llega ",reached,", final ",service.activity," a ",n.p.distance_to(door),"m de casa")
		t._check(reached,"Boyo | llega andando "+label)
		if row[2] == 17:
			t._check(n.p.distance_to(door)<=2.5 and service.activity=="volver","Boyo | vuelve antes de abrir "+label)
			g.set_time(17.0)
			g.mostrador._clerks_tick()
			t._check(not p.out(n) and g.mostrador.at_work(shop),"Boyo | turno de tarde")
	for id in ["chino","gachitas"]:
		var c := {"a":n,"b":g.named[id]}
		p.stories.choose(c,"boyo|"+id,g)
		t._check(c.topic==("boyo_pilas" if id=="chino" else "gc_boyo") and c.scripted.size()==4,"Boyo | cruce con "+id)
	g.set_time(9.0)
	p.entering(room)
	t._check(not p.out(n) and g.mostrador.at_work(shop) and not p._free_for_corro("boyo",n),"Boyo | entrada tras saltar de hora")
	g.weekday = 6
	g.set_time(11.0)
	g.chavisca = true
	g.mostrador._clerks_tick()
	t._check(not p.out(n) and g.mostrador.at_work(shop),"Boyo | Golismeo")
