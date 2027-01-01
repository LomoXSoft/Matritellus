extends RefCounted

func run(t,g) -> void:
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.paseos.on = true
	g.clock_hold = true
	g.set_time(10.5)
	g.set_rain(false,1e9)
	g.player.hide()
	g.hud.play_ui.hide()
	var v = g.venancio
	var n = v.n
	_pairs(t,g)
	_schedule(t,g)
	g.set_time(10.5)
	var f = g.fiambre
	var p = g.paseos
	f.settle()
	var car = f.cars.get("tanatorio")
	var door: Vector2 = f.tan_door()[1]
	var side: Vector2 = f.tan_at(f.TAN_CAR-Vector2(1.7,0))
	t._check(is_instance_valid(car) and g.named.venancio==n and g.npcs.count(n)==1,"One undertaker and a parked Fiambre")
	if not is_instance_valid(car): return
	g.player.p = side+f.tan_out()*4.0
	g.player.sync()
	await t._frames(28)
	g.phase = "selfshot"
	p.interrupt(n)
	p.untether(n)
	p.settle(n)
	n.away = false
	n.show()
	n.state = "idle"
	n.still = true
	n.home = door
	p._put(n,door)
	v.reset()
	var stops: Array = p._route(n.id,n,door,n.h)
	t._check(stops.any(func(stop): return stop.has("polish")),"Washes the parked car from his normal route")
	var wash: Dictionary = stops[0]
	p._put(n,side)
	n.home = side
	n.tick_bark(30.0)
	g.phase = "free"
	p._effects(n,wash,true)
	v.tick(0.6)
	t._check(v.action=="cera" and n.is_barking(),"Polish and murmur on arrival")
	if v.action!="cera": v._start("cera","cera",car)
	await _show(t,g,"cera")
	f.entered(car)
	t._check(v.action=="" and not v._kit.cera.visible and n.is_barking() and Loc.t("fiambre_venancio").has(n._label.text),"Theft puts away the cloth, keeps his reaction")
	p._effects(n,wash,false)
	t._check(not p._route(n.id,n,door,n.h).any(func(stop): return stop.has("polish")),"Never polish an empty bay")
	p._put(n,door)
	n.home = door
	g.player.p = door+f.tan_out()*2.5
	g.player.sync()
	for kind in ["metro","tarjeta","pulso"]:
		n.tick_bark(30.0)
		n.h = atan2(f.tan_out().x,f.tan_out().y)
		v._start(kind,kind,g.player)
		await _show(t,g,kind)
		t._check(v._posing and n.is_barking(),"Pose and murmur "+kind)
		v.interrupt()
		t._check(n.neck.transform.is_equal_approx(Transform3D.IDENTITY) and v._kit.values().all(func(prop): return not prop.visible),"No leftover props "+kind)
	g.phase = "free"
	var b = g.named.raimundo
	p._put(b,g.player.p)
	b.away = false
	b.show()
	b.state = "down"
	v._alarm = 0.0
	v.tick(0.55)
	t._check(v.action=="caida","Checks on a fallen neighbour")
	var before: Vector2 = n.p
	v.move(0.08,false)
	t._check(n.p.distance_to(b.p)<before.distance_to(b.p) and n.home==door,"Takes a step without taking over the route")
	b.state = "idle"
	v.tick(0.1)
	t._check(v.action=="","Stops when the neighbour gets up")
	n.tick_bark(30.0)
	g.comida.faint = {}
	v._alarm = 0.0
	v.tick(0.7)
	t._check(v.action=="tarjeta" and Loc.t("ven_dice_mareo").has(v._line),"Reacts to fainting")
	g.comida.faint = null
	p.start_corrillo(n,b)
	t._check(v.action=="" and p.corrillo_with(n) and not v._kit.tarjeta.visible,"Conversation takes priority over gesture")
	p.interrupt(n)
	v.interrupt()
	for zone in v.PLACES+["tanatorio","calle"]:
		t._check(Loc.t("ven_charla_"+zone).size()>=3 and Loc.t("ven_dice_"+zone).size()>=4,"Local words "+zone)
	_walk(t,g)
	g.phase = "selfshot"

# Follow him on foot for one full rotation, including the trip back to work.
func _walk(t,g) -> void:
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.r = g.rondas
	sim.h = g.paseos.horarios
	var n = g.venancio.n
	sim.r.bring_home(n)
	g.marcas._list.clear()
	g.side = null
	g.day_seconds = g.DAY_SECONDS
	var hour := int(g.day_seconds/24.0)
	var missed := []
	var shortest := INF
	seed(29318)
	for day in 12:
		var shifts := [[8,14],[14,32]] if day%4==3 else [[8,14],[14,21],[21,32]]
		for shift in shifts:
			var stayed := 0
			var target := ""
			for sec in range(shift[0]*hour,shift[1]*hour):
				g.day_n = day+int(sec>=24*hour)
				g.clock = fposmod(float(sec)/hour,24.0)
				g.time += 1.0
				sim._step(n)
				if sec%3!=0: continue
				g.player.p = n.p+Vector2(4,1)
				target = sim.r.intent(n.id,"undertaker","")[0]
				sim.r._visit(n,n.id,"undertaker","")
				if not sim.h.walking(n) and sim.r._at.get(n.id,{}).get("kind","home")==target:
					stayed += 3
			if day<4: print("Venancio ",day," ",target," stay ",stayed," s")
			shortest = minf(shortest,stayed)
			if stayed<sim.h.VISIT: missed.append([day,shift,target])
	t._check(missed.is_empty(),"Venancio on foot, 33 visits, shortest stay %.0f s, missed %s"%[shortest,missed])

func _schedule(t,g) -> void:
	var r = g.rondas
	var first: int = g.day_n
	var combinations := {}
	var stable := true
	var last := ["",""]
	for i in 12:
		g.day_n = first+i
		g.clock = 14.0
		var afternoon: String = r.intent("venancio","undertaker","")[0]
		g.clock = 21.0
		var night: String = r.intent("venancio","undertaker","")[0]
		stable = stable and afternoon in ["salud","comida","church","cementerio"] and night in ["pub","cristo","square","cementerio"]
		stable = stable and (afternoon=="cementerio")==(night=="cementerio")
		stable = stable and afternoon != last[0] and night != last[1]
		last = [afternoon,night]
		combinations[afternoon+"_"+night] = true
		for hour in range(8,32):
			g.day_n = first+i+int(hour>=24)
			g.clock = float(hour%24)
			var plan: Array = r.intent("venancio","undertaker","")
			var expected: String = "home" if hour<14 else (afternoon if hour<21 else night)
			var end := 14 if hour<14 else (21 if hour<21 and afternoon!="cementerio" else 32)
			stable = stable and plan[0]==expected and plan[1]==end-24*int(hour>=24)
			stable = stable and r.cementerio("venancio")==(expected=="cementerio")
	g.day_n = first
	t._check(stable and combinations.size()==4,"Four outings in rotation for twelve days, no change at midnight")

func _pairs(t,g) -> void:
	var p = g.paseos
	var n = g.venancio.n
	var cast: Dictionary = g.named.duplicate()
	var extra := []
	for id in preload("res://scripts/gacha.gd").FIGURES+["madre_alcalde","comentarista","repartidor","chino","copista","dronero","faenas","pescadera"]:
		if cast.has(id) or id in g.gacha.DOGS: continue
		var b = preload("res://scripts/npc.gd").new()
		b.id = id
		cast[id] = b
		extra.append(b)
	var missing := []
	var count := 0
	var s = p.stories
	for id in cast:
		if id in ["venancio","goat"] or id in g.gacha.DOGS or not is_instance_valid(cast[id]): continue
		var b = cast[id]
		var key: String = p._pair(n,b)
		var row: Array = s.PAIRS.get(key,["venancio","ven_"+id])
		if id=="angelus": row = ["angelus","an_venancio","an2_venancio","an3_venancio"]
		var seen := []
		s.last.erase(key)
		s.recent.clear()
		for turn in maxi(2,row.size()-1):
			var c := {"a":n if turn%2 else b,"b":b if turn%2 else n}
			s.choose(c,key,g)
			if c.a.id!=row[0] or c.topic not in row.slice(1) or not c.scripted is Array or c.scripted.size()!=4:
				missing.append(id)
			seen.append(c.topic)
		for topic in row.slice(1):
			if topic not in seen: missing.append(topic)
		count+=1
	for b in extra: b.free()
	t._check(count>=131 and missing.is_empty(),"Venancio with %d named contacts, missing %s"%[count,missing])
	var stranger = preload("res://scripts/npc.gd").new()
	for age in ["kid","young","adult","old"]:
		stranger.age_group = age
		var lines := []
		for turn in 2:
			var c := {"a":stranger,"b":n}
			s.choose(c,"#"+age+"|venancio",g)
			if c.a==n and c.scripted is Array and c.scripted.size()==4 and c.topic not in lines: lines.append(c.topic)
		t._check(lines.size()==2,"Two street scenes for "+age)
	stranger.free()

func _show(t,g,kind: String) -> void:
	var v = g.venancio
	var n = v.n
	for i in 45: v.move(0.033,false)
	n.anim(false,0.0,0.0)
	v._elapsed = 1.91
	v.pose()
	n.sync()
	g.phase = "selfshot"
	if not t.shots: return
	var aim := Vector3(sin(n.h),0,cos(n.h))
	var at: Vector3 = n.global_position+Vector3.UP*1.4
	if kind=="cera":
		await t._view_at(at+aim.rotated(Vector3.UP,1.98)*5.5+Vector3.UP*0.78,at+aim*0.84,"venancio_"+kind,42.0)
	else:
		await t._view_at(at+aim.rotated(Vector3.UP,0.22)*4.8+Vector3.UP*0.37,at,"venancio_"+kind,40.0)
