extends RefCounted

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.weekday = 0
	var c = g.world.centro_dia
	var d = c.dentro
	t._check(d in g.entradas.shops() and g.entradas.set_id_of(d)=="set_centro_dia","registered room")
	t._check(g.entradas.way_to(d.in_spawn).distance_to(c.point)<0.02,"directions through Noria")
	t._check(not c.open_at(0,9.99) and c.open_at(0,10) and not c.open_at(0,13.5) and c.open_at(0,16) and not c.open_at(0,20),"weekday split hours")
	t._check(not c.open_at(5,11) and not c.open_at(6,11) and c.open_at(5,17) and c.open_at(6,19.99),"weekends")
	g.chavisca = true
	t._check(c.open_at(6,0.5),"Golismeo")
	g.chavisca = false
	var separate := true
	for room in g.entradas.shops():
		if room!=null and room!=d and room.get("in_door") is Vector2:
			separate = separate and room.in_door.distance_to(d.in_door)>60
	t._check(separate and g.entradas.set_at(d.in_spawn)==d,"no other interior within 60 metres")
	var path := [Vector2(65,519.5),Vector2(92,528.2),c.GATE,Vector2(87,548),Vector2(85.1,557.86),c.ramp_at(-10.2,1.5),g.entradas.spot(d,false)]
	t._check(_walk(g,path),"access from Noria through gate and ramp")
	var smooth := true
	var last := MapData.foot(c.ramp_at(-10.2,1.5))
	for i in 69:
		var y := MapData.foot(c.ramp_at(-10.1+i*0.2,1.5))
		smooth = smooth and absf(y-last)<0.102
		last = y
	t._check(smooth and absf(last-c.level)<0.015,"walk up the ramp without a step")
	t._check(absf(MapData.foot(g.entradas.spot(d,false))-c.level)<0.01 and absf(MapData.foot(d.out_spawn)-c.level)<0.01,"door and return on landing")
	t._check(MapData.roofs_flat.all(func(r): return Vector2(r[2],r[3]) not in [c.NORTH[8],c.SOUTH[1]]),"both tile roofs replaced")
	var clean := true
	for i in range(0,MapData.walls[5].size(),7):
		var v := Vector2(MapData.walls[5][i],MapData.walls[5][i+1])
		clean = clean and not (v in c.NORTH or v in c.SOUTH)
	t._check(clean and MapData.walls[5].size()==7*MapData.wall_y[5].size(),"walls and base heights stay paired")
	g.player.p = g.entradas.spot(d,false)
	g.player.sync()
	g._door_cool = 0
	for h in [14.0,17.0,21.0,11.0]:
		g.set_time(h)
		await t._frames(6)
		g.entradas.tick(1.0)
		var on: bool = h in [11.0,17.0]
		t._check(d.open==on and c.glazing.visible==on and c.shade.visible!=on and (c._mats.sala.emission_energy_multiplier>0)==on,"front at "+str(h))
		t._check(g.entradas.enter_here()==d if on else g.entradas.shut_here()==d,"door at "+str(h))
		t._check(_present(c,false)==(2 if on else 0),"visitors on the walk at "+str(h))
		if shots and h==21:
			await _photo(t,g,"noche",Vector2(70,575),c.point,2.1,1.64,55)
	if shots:
		await _photo(t,g,"paseo",Vector2(74.96,562.14),Vector2(76.9,566.7),1.67,1.23,47)
		await _photo(t,g,"acceso",Vector2(88,529),Vector2(94,561),2.37,2.09,53)
		await _photo(t,g,"entrada",Vector2(69,575),c.point,2.21,1.84,56)
		await _photo(t,g,"parking",Vector2(107,541),Vector2(99,566),3.7,2.06,54)
		await _photo(t,g,"ferial",Vector2(117,629),Vector2(93,616),2.5,2.01,52)
		await _photo(t,g,"aerea",Vector2(32,515),Vector2(88,576),53,0.4,61)
	# Approach the middle bench from the side of the two walkers.
	g.player.p = Vector2(73.53,567.66)
	g.player.sync()
	_find(g)
	t._check(not g.seat_here.is_empty() and g.near_npc==null,"middle bench while the pair is nearby")
	g.player.p = g.entradas.spot(d,false)
	g.player.sync()
	_find(g)
	g.entradas.tick(1)
	g.entradas.enter()
	t._check(g.indoors and g.inside_of==d,"enter on foot")
	if not g.indoors:
		return
	await t._frames(36)
	t._check(_walk(g,[d.in_spawn,d.spot(0,3.08),d.spot(4.72,3.08),d.spot(4.72,5.05)]),"clear aisle to chair at card table")
	t._check(d.visible and d.guests.size()==6 and d.heads.size()==6 and d.empty.size()==6,"six neighbours and six free seats")
	t._check(absf(MapData.foot(d.in_spawn)-d.level)<0.01,"inside at floor height")
	await t._shot("centro_juego")
	if shots:
		await _photo(t,g,"sala",d.spot(0.86,0.27),d.spot(-0.15,6.18),3.32,1.14,70)
		await _photo(t,g,"cafeteria",d.spot(-5.65,6.53),d.spot(-2.11,9.58),2.23,1.4,60)
		await _photo(t,g,"cartas",d.spot(5.69,4.26),d.spot(2.77,5.13),2.27,1.06,56)
		await _photo(t,g,"domino",d.spot(-1.6,3.8),d.spot(-2.87,5.82),1.89,1.01,62)
	t._check(_present(c,true)==3 and _present(c,false)==0 and c.visitors.size()==5,"regulars in the hall, no duplicate visitors")
	for v in c.visitors:
		t._check(_walk(g,v.path),"walkable route for "+str(v.npc.voice))
	var patrons: Array = c.visitors.filter(func(v): return v.inside)
	if patrons.size()==3:
		var visitor = patrons[2].npc
		g.player.p = visitor.p+Vector2(1.25,0)
		g.player.sync()
		_find(g)
		g.interact()
		t._check(g.dlg!=null and g.dlg.get("from")==visitor and visitor.lines_key=="generic","talk to a visitor by the window")
		_finish_chat(g)
		var start: Vector2 = visitor.p
		patrons[2].wait = 0
		await t._frames(32)
		t._check(start.distance_to(visitor.p)>0.15,"visitor walks again after talking")
	for p in d.empty:
		g.player.p = p+Vector2(0,0.68)
		g.player.sync()
		_find(g)
		t._check(g.near_npc==null,"visitor does not block seat "+str(p))
		var rest: Dictionary = g._rest_near()
		t._check(not rest.is_empty() and rest.p.distance_to(p)<0.01,"free seat "+str(p))
	for q in d.guests:
		g.player.p = Vector2(q.global_position.x,q.global_position.z)
		t._check(g._rest_near().is_empty(),"occupied chair excluded")
	var at: Vector2 = d.empty[0]+Vector2(0.75,0)
	g.player.p = at
	g.player.sync()
	_find(g)
	g.interact()
	t._check(not g.sitting.is_empty() and g.player.p.distance_to(d.empty[0])<0.01,"sit at cards")
	await t._frames(52)
	await t._shot("centro_sentado")
	g.stand_up()
	t._check(g.sitting.is_empty() and g.player.p.distance_to(at)<0.01,"stand beside the chair")
	g.set_time(22)
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(6)
	g.entradas.tick(1.0)
	g.entradas.leave()
	await t._frames(4)
	t._check(not d.visible and not g.indoors and g.player.p.distance_to(d.out_spawn)<0.05,"leave after closing")
	t._check(c.visitors.size()==5 and c.visitors.all(func(v): return v.npc.away and not v.npc.visible),"all regulars off duty at night")
	await _afternoon(t,g,c,shots)
	_regulars(t,g,c)

func _regulars(t,g,c) -> void:
	var p = g.paseos
	var group = p.noria
	g.player.p = Vector2(7000,7000)
	g.dev_blind = true
	g.phase = "free"
	g.weekday = 2
	g.chavisca = false
	g.marcas._list = []
	p.on = true
	g.set_time(14)
	group.sync()
	t._check(group.people.size()==4,"Four permanent neighbours")
	for id in group.people:
		var n = group.people[id]
		t._check(n==g.named[id] and g.npcs.count(n)==1 and p.out(n) and not p.keeper(n) and not n.away and p.strolling(n) and not g.rondas._centre_free(n) and Loc.t(n.lines_key) is Array,"Outside for lunch, no second visitor or shop: "+id)
	g.set_time(16)
	group.sync()
	t._check(group.people.values().all(func(n): return n.away and not p.out(n)),"Back for the afternoon tables")
	g.set_time(21.5)
	g.perchos._sync(false)
	group.sync()
	var a = group.people.facundo
	var b = group.people.raimundo
	t._check(group.arrived.get("asuncion")=="perchos" and group.arrived.get("lola_tute")=="square","Asunción by Felipe and Lola in the square")
	t._check(a.p.distance_to(b.p)<2.6 and a.p.distance_to(b.p)>1.0 and p._free_for_corro(a.id,a) and p._free_for_corro(b.id,b),"Brothers within talking distance")
	var husband = g.perchos.n
	var wife = group.people.asuncion
	t._check(group.waiting and husband.p.distance_to(wife.p)<2.6 and p._free_for_corro(husband.id,husband) and p._free_for_corro(wife.id,wife),"Felipe waits for Asunción after his last throw")
	g.player.p = a.p+Vector2(0,4)
	p._corro_find()
	t._check(p.corrillo_with(a) and p.corrillo_with(b) and p._talks.back().topic in ["noria_lindes","noria_verbena"],"The brothers meet without forcing a conversation")
	g.player.p = Vector2(7000,7000)
	g.chavisca = true
	p.entering(c.dentro)
	t._check(not p.corrillo_with(a) and group.people.values().all(func(n): return n.away and not p.out(n)),"Entering after hours clears the street actors")
	g.chavisca = false
	g.set_time(22.0)
	group.sync()
	t._check(not group.waiting and p.strolling(husband) and p.strolling(wife),"Both resume walking after perchos")
	g.weekday = 5
	g.set_time(11.5)
	group.sync()
	var table: Vector2 = g.petanca._destination("facundo")
	g.petanca._arrive("facundo",table,true)
	group.sync()
	t._check(group.at_coffee and not a.away and not p.out(a) and a.p.distance_to(table)<2 and g.npcs.count(a)==1,"The real Facundo at Arturito's Saturday coffee")
	g.petanca._leave()
	g.petanca.venue = ""
	g.set_time(14.5)
	group.sync()
	t._check(not group.at_coffee and p.out(a) and a.p.distance_to(table)>50,"Facundo leaves the restaurant for Noria")
	p.entering(c.dentro)
	p.on = false

func _afternoon(t,g,c,shots: bool) -> void:
	var r = g.rondas
	var paca = g.named.paca
	var josefa = g.named.josefa
	var far := Vector2(1500,1500)
	var graves: Array = r.zones.cementerio
	var was_on: bool = g.paseos.on
	r.zones.cementerio = []
	g.player.p = far
	g.player.sync()
	await t._frames(8)
	g.paseos.on = true
	r.home_all()
	g.weekday = 0
	g.set_time(18)
	g.target_npc = null
	g.marcas._list = _others(g,"paca")
	r.tick(99)
	t._check(_walk(g,c.WALK),"path from Noria through gate and along the benches")
	t._check(r.at_centre(paca) and not r.at_centre(josefa) and paca.walker and paca.p.distance_to(c.WALK[-2])<0.1,"Paca gets a visit if the others are busy")
	var start: Vector2 = paca.p
	g.player.p = start+Vector2(-1,4)
	g.player.sync()
	await t._frames(43)
	t._check(paca.visible and paca.p.distance_to(start)>0.42 and g.npcs.count(paca)==1,"one Tía Paca walking past the benches")
	if shots:
		await _photo(t,g,"paca",paca.p+Vector2(-0.2,4.6),paca.p,1.58,1.0,45)
	g.player.p = paca.p+Vector2(1.0,0.2)
	g.player.sync()
	_find(g)
	g.interact()
	t._check(g.dlg!=null and g.dlg.get("from")==paca,"talk to Tía Paca in the garden")
	r.tick(99)
	t._check(r.at_centre(paca),"conversation holds the visitor")
	_finish_chat(g)
	g.marcas._list = [paca]
	r.tick(99)
	t._check(paca.walker and c.GATE in paca.wpts and paca.wpts.back()==r.base.paca[0],"when called home nearby, leave through the gate")
	g.player.p = far
	g.player.sync()
	await t._frames(8)
	g.marcas._list = [paca]
	r.tick(99)
	t._check(not r.at_centre(paca) and paca.p.distance_to(r.base.paca[0])<1.0,"mission gets Paca back")
	# Nobody is available. Then give each of the different controllers
	# a turn by marking the other elders as required by a mission.
	var elders: Array = _others(g,"")
	g.marcas._list = elders
	r.tick(99)
	t._check(r._visitor=="" and elders.all(func(n): return not r.at_centre(n)),"no guest when all are needed")
	g.cartas._shifts()
	var old_stats: Dictionary = g.stats.duplicate(true)
	g.stats.curro = true
	g.stats.pili = "done"
	g.stats.tomasa = "done"
	g.pili._sync_presence(true)
	g.tomasa._sync_presence(true)
	g.marcas._list = []
	print("Centre: seniors ",elders.map(func(n): return n.id)," free ",elders.filter(func(n): return r._centre_free(n)).map(func(n): return n.id))
	t._check(not r._centre_free(g.named.felipe) and not r._centre_free(g.named.nocturno) and not r._centre_free(g.named.maruja),"respect perchos, postal shift and age")
	for id in ["josefa","genaro","dolores","vasile","pili","tomasa","diurno"]:
		var n = g.named[id]
		g.marcas._list = _others(g,id)
		g.set_time(18)
		var prev_beat: Dictionary = n.beat
		var prev_speed: float = n.wspeed
		var prev_walk: bool = n.walker
		r.tick(99)
		t._check(r.at_centre(n) and n.walker and r._visitor==id and n.p.distance_to(c.WALK[-2])<0.1,"only available visitor "+id)
		g.marcas._list = []
		r.tick(99)
		t._check(r._visitor==id and elders.filter(func(other): return r.at_centre(other)).size()==1,"stable single visitor "+id)
		if shots and id=="vasile":
			g.player.p = n.p+Vector2(-1,4)
			g.player.sync()
			await t._frames(34)
			await _photo(t,g,"vasile",n.p+Vector2(-0.2,4.6),n.p,1.58,1.0,45)
			g.player.p = far
			g.player.sync()
			await t._frames(8)
		g.set_time(20.1)
		r.tick(99)
		var restored: bool = id in r.ROUNDS or (n.beat==prev_beat and n.walker==prev_walk and is_equal_approx(n.wspeed,prev_speed))
		t._check(not r.at_centre(n) and restored,"own routine after closing "+id)
	# Once Correa closes for the weekend either brother can come. A new
	# shift can reclaim the clerk before the next visit check.
	g.weekday = 5
	g.set_time(18)
	g.world.correos._process(0)
	g.cartas._shifts()
	g.marcas._list = _others(g,"nocturno")
	r.tick(99)
	var clerk = g.named.nocturno
	t._check(r.at_centre(clerk) and g.paseos.out(clerk),"Nocturno on a Saturday")
	g.weekday = 0
	g.world.correos._process(0)
	g.cartas._shifts()
	r.tick(99)
	t._check(not r.at_centre(clerk) and not g.paseos.out(clerk) and clerk.still and clerk.p.distance_to(clerk.home)<0.1,"Nocturno back on shift")
	var unlocked: Dictionary = g.unlocked.duplicate()
	g.unlocked.apuestas = 1
	g.weekday = 3
	g.apuestas.place_npc()
	g.marcas._list = _others(g,"cuartos")
	g.stats.cuartos = {"next":g.apuestas.now_h()+1}
	var bettor = g.named.cuartos
	r.tick(99)
	t._check(not r._centre_free(bettor) and g.apuestas.venue=="centro" and bettor.p==c.WALK[-1],"Julianito visits on Thursday without entering the guest draw")
	g.stats.cuartos.next = -1
	r.tick(99)
	t._check(g.apuestas.open_now() and bettor.p==c.WALK[-1],"Opening bets does not interrupt the visit")
	g.weekday = 0
	g.unlocked = unlocked
	g.apuestas.place_npc()
	g.stats = old_stats
	g.pili._sync_presence(true)
	g.tomasa._sync_presence(true)
	g.marcas._list = []
	var last := ""
	var varied := true
	var today: int = g.day_n
	for day in 8:
		g.day_n = today+day
		g.set_time(18)
		r.tick(99)
		var winner: String = r._visitor
		varied = varied and winner!="" and winner!=last and r.at_centre(g.named[winner])
		last = winner
		g.set_time(20.1)
		r.tick(99)
	g.day_n = today
	t._check(varied,"successive draws vary when alternatives are free")
	r.zones.cementerio = graves
	r.home_all()
	g.paseos.on = was_on

func _others(g,except: String) -> Array:
	return g.named.values().filter(func(n): return is_instance_valid(n) and n.voice in ["old_f","old_m"] and n.id!=except)

func _finish_chat(g) -> void:
	for i in 12:
		if g.dlg==null:
			break
		g.dlg.cool = 0
		g.dialog_advance()

func _present(c,room: bool) -> int:
	return c.visitors.filter(func(v): return v.inside==room and v.npc.visible and not v.npc.away).size()

func _find(g) -> void:
	for i in 3:
		g._find_interaction()

func _walk(g,path: Array) -> bool:
	var space: PhysicsDirectSpaceState3D = g.world.get_world_3d().direct_space_state
	for i in range(1,path.size()):
		var a: Vector2 = path[i-1]
		var b: Vector2 = path[i]
		var side := a.direction_to(b).orthogonal()*0.32
		for delta in [side,-side,Vector2.ZERO]:
			var start := Vector3(a.x+delta.x,MapData.foot(a)+0.75,a.y+delta.y)
			var end := Vector3(b.x+delta.x,MapData.foot(b)+0.75,b.y+delta.y)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1))
			if not hit.is_empty():
				print("Centro: path blocked at ",hit.position," by ",hit.collider)
				return false
	return true

func _photo(t,g,title: String,eye: Vector2,at: Vector2,h: float,y: float,fov: float) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	g.entradas.tick(0)
	var old: float = g.cam.fov
	g.cam.position = Vector3(eye.x,MapData.foot(eye)+h,eye.y)
	g.cam.look_at(Vector3(at.x,MapData.foot(at)+y,at.y))
	g.cam.fov = fov
	await t._shot("centro_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
