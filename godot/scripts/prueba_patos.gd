extends RefCounted

func run(t,g) -> void:
	if OS.get_cmdline_user_args().has("--perdices"):
		await preload("res://scripts/prueba_perdices.gd").new().run(t,g)
		return
	g.phase = "selfshot"
	g.set_time(13.45)
	g.rain = 0.0
	g.raining = false
	g.player.visible = false
	g.hud.play_ui.visible = false
	await t._frames(6)
	var park = g.world.parque_patos
	var path = preload("res://scripts/prueba_centro_dia.gd").new()
	t._check(path._walk(g,[Vector2(-7,-1495.96),Vector2(-14.9,-1496.78),Vector2(-18.8,-1496.3),Vector2(-38.9,-1498.9),Vector2(-65.3,-1501.8),Vector2(-88.3,-1505.5),Vector2(-109.7,-1510.1),Vector2(-132.5,-1498),Vector2(-136.7,-1495.7),Vector2(-152.9,-1477.9),Vector2(-155.5,-1475.3)]),"main path to west")
	t._check(path._walk(g,[Vector2(-38.9,-1498.9),Vector2(-35.9,-1520.8),Vector2(-35.4,-1529)]),"access to picnic area")
	t._check(path._walk(g,[Vector2(-164.3,-1491.8),Vector2(-164.3,-1477.1)]),"east bank")
	t._check(not preload("res://scripts/asientos.gd").near(Vector2(-81.4,-1544),g).is_empty(),"picnic seat")
	t._check(not preload("res://scripts/asientos.gd").near(Vector2(-180.4,-1484),g).is_empty(),"lakeside bench")
	var lake = park.lake
	var start: Vector3 = lake.birds[0].position
	g.player.p = Vector2(-164.3,-1485)
	g.player.sync()
	await t._frames(6)
	lake._process(0.7)
	t._check(lake.birds.size()==8 and lake.birds[0].position.distance_to(start)>0.01,"ducks swim")
	var standing := 0
	for tr in g.world.tree_info:
		if not tr.down and Rect2(-200,-1574,192,129).has_point(tr.p):
			standing += 1
	t._check(standing>=112,"park trees preserved after indoor clearance (%d)" % standing)
	t._check(path._walk(g,[Vector2(-12,-1465),Vector2(-72.5,-1472.3),Vector2(-73.7,-1459.5),Vector2(-14,-1452.36)]),"both parking accesses")
	t._check(path._walk(g,[Vector2(-104.7,-1458.9),Vector2(-79.6,-1456.0),Vector2(-76.3,-1480.5)]),"south footpath")
	t._check(path._walk(g,[Vector2(-15.9,-1518.4),Vector2(-18.8,-1496.3),Vector2(-22,-1474.2)]),"both sides of gate")
	var clear := true
	for tr in g.world.tree_info:
		if tr.down or not Rect2(-201,-1575,197,130).has_point(tr.p):
			continue
		var point: Vector2 = tr.p
		var gap: Vector2 = point-park.LAKE
		if Vector2(gap.x/5.6,gap.y/13.95).length()<1:
			clear = false
	t._check(clear,"no trunks in the pond")
	await _visits(t,g,lake)
	if t.shots:
		for v in [
			["entrada",-1,-1497.8,2.1,-15,-1495.7,1.35,47],
			["paseo",-19.1,-1496.6,1.69,-52,-1500,1.46,59],
			["merendero",-69,-1540,2.22,-47,-1562,1.28,56],
			["juegos",-107.0,-1537.8,2.1,-116,-1548,1.33,58],
			["glorieta",-135.6,-1516.1,2.2,-146,-1523,1.39,55],
			["plaza",-106.7,-1475.1,2.18,-104,-1487,1.49,60],
			["oeste",-163.3,-1477.3,2.15,-172.0,-1486.1,0.68,56],
			["orilla",-178.2,-1488.5,1.39,-171.3,-1484.6,0.27,57],
			["sur",-172,-1467.9,5.8,-171.4,-1486,0.32,58],
			["parque",-96,-1434,97,-105,-1508,0.0,59],
			["plano",-103,-1509,121,-103,-1510,0.0,58],
			["tobogan",-111.8,-1549.6,2.4,-119,-1546,1.35,57],
			["mesas",-61,-1549.5,2.0,-54,-1557.5,1.1,60],
			["noche",-164,-1481,1.76,-172,-1486,0.93,62]]:
			if v[0]=="noche":
				g.set_time(22.7)
			g.player.p = Vector2(v[1],v[2])
			g.player.sync()
			g.lights.tick(0.55,g.player.p)
			g.cam.position = MapData.at(g.player.p,v[3])
			g.cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
			g.cam.fov = v[7]
			await t._shot("patos_"+v[0])

func _place(g, p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	for i in 4:
		g._find_interaction()

func _photo(t,g,key: String,eye: Vector2,h: float,aim: Vector2,y: float,fov: float) -> void:
	g.cam.position = MapData.at(eye,h)
	g.cam.look_at(MapData.at(aim,y))
	g.cam.fov = fov
	await t._shot("patos_"+key)

func _visits(t,g,lake) -> void:
	var park = g.vecinos_patos
	var n = park.hunter
	var place := Vector2(-177.86,-1486.5)
	g.phase = "free"
	g.dev_blind = true
	g.weekday = 5
	g.set_time(18.25)
	_place(g,place)
	park.sync_visit(true)
	var full: int = park.count_wanted()
	t._check(park.guests.size()==full and full==(5 if Settings.lean() else 10),"park afternoon crowd and reduced crowd option")
	t._check(n==g.named.saturnino and g.comunidad.in_guide(n.id) and Loc.t(n.lines_key) is Array,"Saturnino is a unique resident with dialogue and an album entry")
	var figure = g.gacha.figure(n.id)
	t._check(figure.find_child("Reclamo",true,false)!=null and Loc.TX.has("firma_si_saturnino") and Loc.TX.has("firma_no_saturnino"),"duck call on the figurine and signature lines")
	figure.free()
	const seats = preload("res://scripts/asientos.gd")
	var placed := true
	for i in park.PICNIC:
		if park.guests.has(i):
			var guest = park.guests[i].n
			var slot: Dictionary = seats.near(guest.p,null,0.1)
			placed = placed and not slot.is_empty() and absf(angle_difference(guest.h,slot.h))<0.02
	t._check(placed,"visitors sit on registered picnic seats facing each other")
	var walker = park.guests[0]
	var before: Vector2 = walker.n.p
	for i in 30:
		park._move(0,walker,0.05)
	t._check(before.distance_to(walker.n.p)>2 and park.guests[1].n.y>0.1,"lap round the pond and pensioner seated")
	_place(g,Vector2(-180.16,-1489.28))
	t._check(g.near_npc==n and not park.can_feed(),"talk to the hunter by his bush")
	g.interact()
	t._check(g.dlg!=null and g.dlg.get("from")==n and g.dlg.lines[0]==Loc.t("saturnino")[0][0],"hunter speaks in person")
	for step in 12:
		if g.dlg==null:
			break
		g.dlg.cool = 0
		g.dialog_advance()
	if g._ask!=null:
		g._ask_pick(2)
	_place(g,place)
	t._check(park.can_feed() and g.near_npc==null,"feed interaction at water")
	g.interact()
	t._check(lake.feeding and not park.can_feed() and not lake.scatter(place),"one handful at a time")
	for i in 90:
		lake._feed_step(0.055)
		park._watch(0.055)
	t._check(n.is_barking(),"Saturnino reacts to the grain")
	n.tick_bark(30)
	for i in 100:
		lake._feed_step(0.05)
	var near := true
	for bird in lake.birds:
		near = near and Vector2(bird.position.x,bird.position.z).distance_to(lake._meal)<1.55
	t._check(near and lake._eaten==8 and lake._grain.all(func(grain): return not grain.visible),"all eight reach the food and peck it up")
	for i in 210:
		lake._feed_step(0.05)
	t._check(not lake.feeding and park.can_feed(),"normal swim resumes")
	g.raining = true
	park.sync_visit(true)
	t._check(park.guests.values().filter(func(v): return not v.n.away).size()==1,"rain thins the crowd")
	g.raining = false
	g.set_time(23)
	park.sync_visit(true)
	t._check(park.guests.values().all(func(v): return v.n.away),"late at night the paths clear")
	g.set_time(13.45)
	park.sync_visit(true)
	t._check(park.guests.size()==full and park.guests[0].n==walker.n,"visitors return without duplicating villagers")
	g.phase = "selfshot"
	if not t.shots:
		return
	g.set_time(18.25)
	park.sync_visit(true)
	lake.set_process(false)
	park._cycle = 1.17
	park._watch(0.04)
	n.h = 1.56
	n.sync()
	n.visible = true
	await _photo(t,g,"saturnino",Vector2(-178.8,-1489.24),1.45,park.HIDE,1.08,49)
	park._cycle = 3.2
	park._watch(0.05)
	await _photo(t,g,"escondite",Vector2(-177.24,-1486.96),1.72,park.HIDE,0.98,44)
	_place(g,Vector2(-165.78,-1485.5))
	g.player.visible = true
	g.phase = "free"
	park.feed()
	g.phase = "selfshot"
	park._throw = 0
	g.player._hr.position = Vector3(0.45,1.04,0.52)
	lake._feed_step(0.46)
	await _photo(t,g,"grano",Vector2(-163.66,-1483.5),2.3,Vector2(-168.04,-1485.84),0.63,52)
	g.player.anim(false,0.05,0)
	for i in 171:
		lake._feed_step(0.05)
	await _photo(t,g,"comiendo",Vector2(-164.88,-1482.35),2.71,Vector2(-168.13,-1485.07),0.46,57)
	lake._feed_step(13)
	g.player.visible = false
	lake.set_process(true)
	await _photo(t,g,"visitas",Vector2(-164.58,-1477.8),1.85,Vector2(-163.62,-1484.32),1.02,62)
	if park.guests.has(6):
		for step in 92:
			park._move(6,park.guests[6],0.05)
		park._move(5,park.guests[5],0.05)
	await _photo(t,g,"familia",Vector2(-113.4,-1539.65),1.7,Vector2(-115.3,-1544.6),0.92,62)
	await _photo(t,g,"merienda",Vector2(-60.8,-1554.48),1.86,Vector2(-57.2,-1555),1.0,52)
