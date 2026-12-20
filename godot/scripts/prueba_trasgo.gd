extends RefCounted

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.weekday = 5
	g.rain = 0
	g.raining = false
	var c = g.world.trasgo
	t._check(c!=null,"north hotel on cons_164")
	if c==null:
		return
	var d = c.dentro
	t._check(g.entradas.set_id_of(d)=="set_trasgo" and d in g.entradas.shops() and g.entradas.set_at(d.in_spawn)==d,"registered room")
	t._check(g.entradas.way_to(d.in_spawn).distance_to(d.door_out)<0.02,"directions through the east terrace")
	var clear := true
	for room in g.entradas.shops():
		if room!=null and room!=d and room.get("in_door") is Vector2:
			clear = clear and room.in_door.distance_to(d.in_door)>60
	t._check(clear and d.body==null,"separate lazy dining room")
	var checks = preload("res://scripts/prueba_centro_dia.gd").new()
	t._check(checks._walk(g,[c.spot(c.DOOR,14.74),c.spot(c.DOOR,7.36),g.entradas.spot(d,false)]),"clear from the roadside via ramp")
	var y := MapData.foot(c.spot(c.DOOR,14.4))
	var step := 0.0
	for i in 132:
		var next := MapData.foot(c.spot(c.DOOR,14.3-0.1*i))
		step = maxf(step,absf(next-y))
		y = next
	t._check(step<0.125 and absf(y-c.level)<0.01,"continuous ramp and landing, worst step "+str(step))
	t._check(c.chairs.size()==16 and c.tables.size()==16,"terrace seating")
	_at(g,g.entradas.spot(d,false))
	for h in [6.5,7.1,23.8,13.55]:
		g.set_time(h)
		await t._frames(5)
		g._door_cool = 0
		g.entradas.tick(1)
		var on: bool = h>=7 and h<23.5
		t._check(d.open==on and c.closed.visible!=on and c.screens.visible!=on and (c._mats.bar.emission_energy_multiplier>0)==on,"door, screens and lights at "+str(h))
		t._check(g.entradas.enter_here()==d if on else g.entradas.shut_here()==d,"access at "+str(h))
		if shots and h==23.8:
			await _photo(t,g,c,"cierre",[16,2.38,15.2],[13.2,2.84,0],52)
	await t._frames(16)
	var outside = c.service
	var hall = d.service
	t._check(outside.active and outside.waiter.visible and not hall.active,"terrace staff on duty")
	var peak: int = outside.occupied.size()
	t._check(peak==outside.seats().size() and peak>=6 and not outside.occupied.has(0),"Saturday lunch with a table kept free")
	t._check(_seats_taken(g,c),"no occupied terrace chair can be selected")
	g.raining = true
	var wet: Array = outside.seats()
	t._check(wet.size()<peak and wet.all(func(i): return i/2 in [2,3,5,6]),"rain favours covered tables")
	_at(g,c.spot(15.65,5.66))
	for i in 430:
		outside.tick(0.1)
	t._check(outside.occupied.size()==wet.size() and outside.occupied.keys().all(func(i): return i in wet),"diners actually leave the uncovered tables")
	t._check(outside.patrons.size()==peak,"reuse the same pool when it rains")
	g.raining = false
	g.set_time(7.43)
	t._check(outside.seats().size()<peak,"quiet before breakfast")
	for i in 310:
		outside.tick(0.1)
	t._check(outside.occupied.size()==1,"only the early customer stays for breakfast")
	g.set_time(13.55)
	for i in 430:
		outside.tick(0.1)
	t._check(outside.occupied.size()==peak and outside.occupied.values().all(func(v): return v.path.is_empty() and not v.leaving),"arrivals reach their seats for lunch")
	_at(g,g.entradas.spot(d,false))
	if shots:
		g.set_time(21.3)
		await t._frames(6)
		await _photo(t,g,c,"cena",[15.66,1.65,11.67],[13.4,2.43,0],53)
		g.set_time(13.55)
		await t._frames(6)
		await _photo(t,g,c,"acceso",[16.92,1.64,8.48],[11.23,3.072,1.02],55)
		await _photo(t,g,c,"avenida",[20,2.69,27.61],[14.14,2.36,0],43)
		await _photo(t,g,c,"terraza",[28.88,1.71,6.11],[20,1.37,3.8],50)
		await _photo(t,g,c,"aerea",[39.8,57.7,34],[28,0,1.44],57)
		await _photo(t,g,c,"norte",[52,1.89,6.3],[23.74,2.31,2.28],39)
	g.money = 38
	g.comida.reset()
	var arrival: Vector2 = c.chairs[0]+c.normal*0.75
	_at(g,arrival)
	g.interact()
	t._check(not g.sitting.is_empty() and d.prompt()==Loc.t("tr_seated"),"sit on terrace and see menu action")
	if g.sitting.is_empty():
		return
	g.interact()
	if g._ask!=null:
		var repeat: Callable = g._ask.options[0][1]
		g._choose(0)
		repeat.call()
	t._check(g.money==36 and g.comida.today()==1,"replaying an old callback cannot charge twice")
	t._check(g.money==36 and g.comida.today()==1 and is_instance_valid(d.dish) and d.dish.get_parent()==c,"breakfast served on terrace")
	t._check(outside.carrying and d.dish.position.distance_to(outside.destination)>0.42,"breakfast travels on the tray")
	g.interact()
	if g._ask!=null:
		t._check(g._ask.sel==4 and not g._ask.options[0][1].is_valid(),"no second charge while waiting")
		g._choose(4)
	for i in 120:
		outside.tick(0.05)
		if not outside.carrying:
			break
	t._check(not outside.carrying and d.dish.position.distance_to(outside.destination)<0.01,"breakfast reaches the right terrace table")
	if shots:
		await _photo(t,g,c,"camarero",[9.77,1.91,6.432],[8.34,1.164,4.14],53)
	g.interact()
	if g._ask!=null:
		g._choose(5)
	t._check(g.sitting.is_empty() and g.player.p.distance_to(arrival)<0.01,"stand clear of table")
	_at(g,g.entradas.spot(d,false))
	g._door_cool = 0
	g.entradas.tick(1)
	g.entradas.enter()
	t._check(g.indoors and g.inside_of==d and d.visible and d.dish==null,"enter from the terrace")
	if not g.indoors:
		return
	t._check(not outside.active and outside.occupied.is_empty() and not outside.waiter.visible,"terrace released while inside")
	await t._frames(22)
	t._check(absf(MapData.foot(d.in_spawn)-d.level)<0.01 and d.chairs.size()==10,"dining room floor and seats")
	t._check(checks._walk(g,[d.in_spawn,d.spot(0,8.52),d.spot(-3.2,8.52)]),"walk to the bar")
	t._check(hall.active and hall.bartender.visible and hall.waiter.visible and hall.occupied.size()>=4,"both staff and customers in dining room")
	t._check(_seats_taken(g,d) and not hall.occupied.has(0),"dining seats reserved")
	if shots:
		await _photo(t,g,d,"vecinos",[-3.86,1.61,4.14],[-4.22,1.23,6.68],53)
	if shots:
		await _photo(t,g,d,"comedor",[0,2.87,0.62],[0,1.36,7.64],63)
		await _photo(t,g,d,"barra",[-3.42,1.823,6.96],[-3.486,1.792,12.4],48)
		await _photo(t,g,d,"mesas",[3.32,1.63,7.62],[4.11,1.163,10.05],56)
	if not hall.occupied.is_empty():
		var neighbour = hall.occupied.values()[0].npc
		_at(g,neighbour.p-Vector2(0,0.98))
		t._check(g.near_npc==neighbour and neighbour.lines_key=="tr_lunch","select seated diner from the aisle")
		g.interact()
		t._check(g.dlg!=null and g.dlg.get("from")==neighbour,"chat about the meal")
		checks._finish_chat(g)
		if not g.sitting.is_empty():
			g.stand_up()
	_at(g,d.spot(-2.87,8.89))
	g.money = 1
	g.interact()
	t._check(g._ask!=null and g._ask.sel==4 and g._ask.options.size()==5,"no money, only cancellation")
	if g._ask==null:
		return
	g._choose(2)
	g._choose(4)
	t._check(g.money==1 and g.comida.today()==1 and g.phase=="free","no sale on credit or cancellation")
	g.money = 36
	g.interact()
	if g._ask!=null:
		g._choose(1)
	t._check(g.money==30 and g.comida.today()==2 and is_instance_valid(d.dish),"bar ticket updates cash and meal count")
	d._process(7)
	t._check(d.dish==null and not d.is_processing(),"clear plate and stop timer")
	_at(g,d.chairs[0]+Vector2(0,0.74))
	g.interact()
	t._check(not g.sitting.is_empty() and d.prompt()==Loc.t("tr_seated"),"indoor table order")
	g.interact()
	if g._ask!=null:
		t._check(g._ask.options[5][0]==Loc.t("tr_up") and not "[" in g._ask.options[5][0],"plain label for standing up in the choice bubble")
		if shots:
			await t._shot("trasgo_carta")
		g._choose(2)
	t._check(g.money==23 and g.comida.today()==3 and d.dish!=null and d.dish.get_parent()==d,"pisto on dining table")
	t._check(hall.carrying and hall.hungry==0,"waitress has the right ticket")
	var shown := false
	for i in 180:
		hall.tick(0.05)
		if shots and not shown and hall.dropping>0.21:
			shown = true
			await _photo(t,g,d,"bandeja",[6.01,2.04,3.87],[3.86,1.12,1.954],47)
		if not hall.carrying:
			break
	t._check(not hall.carrying and d.dish.position.distance_to(hall.destination)<0.01,"pisto delivered in dining room")
	for i in 49:
		hall.tick(0.05)
	t._check(hall.waiter.position.distance_to(Vector3(3.89,0,1.31))>1.91,"waitress leaves the table after serving")
	if shots:
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		g.cam.position = d.transform*Vector3(4.78,1.91,0.17)
		g.cam.look_at(d.transform*Vector3(3.73,1.14,2.74))
		g.cam.fov = 51
		await t._shot("trasgo_servicio")
		g.hud.play_ui.visible = true
		g.phase = "free"
		await _photo(t,g,d,"plato",[4.02,1.89,1.62],[3.91,0.865,2.74],43)
	g.interact()
	if g._ask!=null:
		g._choose(5)
	t._check(g.sitting.is_empty(),"player can leave a crowded table")
	_at(g,d.spot(-1.3,8.84))
	g.interact()
	if g._ask!=null:
		g._choose(3)
	t._check(g.money==12 and g.comida.today()==4,"fourth meal uses the town's existing food rules")
	g.comida.reset()
	g.set_time(23.84)
	await t._frames(4)
	t._check(not hall.active and not hall.waiter.visible and not hall.bartender.visible and hall.patrons.all(func(v): return v.npc.away and not v.meal.visible and not v.coffee.visible),"closed room releases staff, diners and props")
	t._check(not d.open and not d.order() and g.money==12,"no service once closed")
	_at(g,g.entradas.spot(d,true))
	g._door_cool = 0
	g.entradas.tick(1)
	g.entradas.leave()
	t._check(not g.indoors and not d.visible and g.player.p.distance_to(d.out_spawn)<0.03 and d.body.collision_layer==0,"exit after closing, disable room")
	g._use_door(true,d)
	t._check(d.chairs.size()==10,"reuse dining room")
	g.faint_wake("-")
	t._check(not g.indoors and g.inside_of==null and not d.visible and d.body.collision_layer==0,"medical exit releases room")

func _seats_taken(g,area) -> bool:
	for i in area.service.occupied:
		if not preload("res://scripts/asientos.gd").near(area.chairs[i],g,0.22).is_empty():
			return false
	return true

func _at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g.entradas.tick(1)
	for i in 4:
		g._find_interaction()

func _photo(t,g,c,title: String,eye: Array,aim: Array,fov: float) -> void:
	g.phase = "selfshot"
	g.entradas.tick(0)
	g.player.visible = false
	g.hud.play_ui.visible = false
	var old: float = g.cam.fov
	g.cam.position = c.transform*Vector3(eye[0],eye[1],eye[2])
	g.cam.look_at(c.transform*Vector3(aim[0],aim[1],aim[2]))
	g.cam.fov = fov
	await t._shot("trasgo_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
