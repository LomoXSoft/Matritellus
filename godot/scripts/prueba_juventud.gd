extends RefCounted

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_juventud_"
	var c = g.world.juventud
	var d = c.dentro
	t._check(d!=null and c.strips.size()==82 and MapData.walls[5].size()==7*MapData.wall_y[5].size(),"ten cadastral parts transferred and heights paired")
	if d==null:
		return
	t._check(d in g.entradas.shops() and g.entradas.set_id_of(d)=="set_juventud" and g.entradas.set_at(d.in_spawn)==d,"registered room")
	t._check(g.entradas.way_to(d.in_spawn).distance_to(d.door_out)<0.02,"directions through court")
	var clear := true
	for room in g.entradas.shops():
		if room!=null and room!=d and room.get("in_door") is Vector2:
			clear = clear and room.in_door.distance_to(d.in_door)>60
	t._check(clear and d.body==null,"separate lazy hall")
	var checks = preload("res://scripts/prueba_centro_dia.gd").new()
	var path := [c.spot(53.6,27.35),c.spot(47,27.35),c.spot(40,27.35),g.entradas.spot(d,false)]
	t._check(checks._walk(g,path),"access from pavement through gate")
	g.player.p = path[-1]
	g.player.sync()
	g._door_cool = 0
	for h in [14.0,16.1,22.1,17.0]:
		g.set_time(h)
		await t._frames(4)
		g.entradas.tick(1)
		var on: bool = h>=16 and h<22
		t._check(d.open==on and c.leaves.visible!=on and (g.entradas.enter_here()==d if on else g.entradas.shut_here()==d),"entrance at "+str(h))
	if shots:
		await _photo(t,g,c,"calle",[58,1.37,33],[33,2.1,26],51)
		await _photo(t,g,c,"patio",[46,1.49,28.5],[35,1.57,27.35],49)
		await _photo(t,g,c,"aerea",[104,84,66],[9,0,27],59)
		await _photo(t,g,c,"pista",[25,3.8,79],[1,1.8,51],59)
	g.entradas.tick(1)
	g.entradas.enter()
	t._check(g.indoors and g.inside_of==d,"enter on foot")
	if not g.indoors:
		return
	await t._frames(12)
	t._check(d.visitors.size()==4 and d.visitors.all(func(n): return n.visible and not n.away),"four regulars")
	t._check(d.visitors.all(func(n): return n.look_data.get("hat","") not in ["straw","pamela"]),"indoor looks")
	t._check(absf(MapData.foot(d.in_spawn)-d.level)<0.02,"indoor floor")
	t._check(checks._walk(g,[d.in_spawn,d.spot(0,12.6)]) and checks._walk(g,[d.spot(-3.85,4.6),d.spot(3.95,4.6)]),"walk to both tables and noticeboard")
	if shots:
		await _photo(t,g,d,"sala",[0,3.58,0.23],[0,1.05,7.92],70)
		await _photo(t,g,d,"tablon",[0,1.74,6.11],[0,1.94,13.4],59)
		await _photo(t,g,d,"futbolin",[1.34,2.52,4.48],[4.12,1.11,6.35],47)
		await _photo(t,g,d,"pingpong",[-1.2,2.3,4],[-4.2,1.12,6.7],47)
	g.stats.erase("ci_doblete")
	g.stats.pc_on = true
	var pc: int = g.pc
	_at(g,d.spot(0,12.43))
	g.interact()
	if g._ask!=null:
		g._choose(0)
	t._check(d.stage()==0 and g.phase=="free","enrol in El doblete")
	var p = d.panel
	for kind in [1,2]:
		_at(g,d.spot(3.95 if kind==1 else -3.85,4.79))
		t._check(d.prompt()==Loc.t(d.KEYS[kind]),"table action "+str(kind))
		g.interact()
		t._check(g.phase=="recreo" and p.kind==kind,"start table "+str(kind))
		if g.phase!="recreo":
			return
		p.tick(0.25)
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		p.input(e)
		t._check(p.speed.x>0,"serve")
		p.ball = Vector2(-285,0)
		p.speed = Vector2(-400,0)
		p.tick(0.07)
		t._check(p.speed.x>0,"return off keeper or bat")
		p.ball = Vector2(-356,0)
		p.speed = Vector2(-475,0)
		p.scores = [0,2]
		var prior: int = d.stage()
		p.tick(0.03)
		t._check(p.scores[1]==3 and d.stage()==prior and p.message==Loc.t("ci_defeat"),"no stamp after defeat")
		p.tick(0.7)
		p.input(e)
		g.interact()
		t._check(p.visible and p.scores==[0,0],"rematch from zero")
		p.scores = [2,1]
		if shots:
			p.ball = Vector2(17,68)
			p.speed = Vector2(100,50)
			await t._shot("juventud_partida"+str(kind))
		p.ball = Vector2(355,0)
		p.speed = Vector2(480,0)
		p.tick(0.02)
		t._check(p.scores[0]==3 and d.stage()==(1 if kind==1 else 3),"third point awards one stamp")
		p.tick(0.7)
		p.input(e)
		t._check(g.phase=="free" and not p.visible,"resume after match")
		var card = g._load_slot(g.slot)
		t._check(card!=null and int(card.stats.ci_doblete)==d.stage(),"saved stamp "+str(kind))
		if kind==1:
			g._use_door(false,d)
			t._check(not d.visible and d.body.collision_layer==0 and d.visitors.all(func(n): return n.away),"empty hall on exit")
			g._use_door(true,d)
			t._check(d.stage()==1 and d.visitors.size()==4,"keep first stamp and reuse visitors")
	for i in 2:
		_at(g,d.spot(0,12.43))
		g.interact()
		if g._ask!=null:
			g._choose(0)
	t._check(g.pc==pc+3 and d.stage()==4,"one payout only")
	var saved = g._load_slot(g.slot)
	t._check(saved!=null and saved.get("stats",{}).get("ci_doblete")==4,"quest saved to test slot")
	_at(g,d.spot(3.95,4.79))
	g.interact()
	if p.visible:
		var e := InputEventScreenTouch.new()
		e.pressed = true
		e.position = p.get_global_transform()*p._board()*Vector2(185,322)
		p.tick(0.3)
		p.input(e)
		p.tick(0.11)
		t._check(p.user>10 and p.speed!=Vector2.ZERO,"touch movement and serve")
		e.position = p.get_global_transform()*p._board()*Vector2(871,37)
		p.input(e)
	t._check(not p.visible and g.phase=="free","leave a match")
	g.set_time(22.5)
	await t._frames(4)
	_at(g,g.entradas.spot(d,true))
	g._door_cool = 0
	g.entradas.tick(1)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.04,"return to yard after hours")

func _at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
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
	await t._shot("juventud_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
