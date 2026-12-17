extends RefCounted

func run(t,g,shots: bool) -> void:
	var street = g.world.piscina_verano
	var p = street.dentro
	t._check(p!=null and p.body==null and not p.visible and not p.is_processing(),"summer pool deferred")
	if p==null:
		return
	g.fondo_casa.ocio_quiet = true # Crossing a month in seconds would trigger the idle call.
	g.chavisca = false
	g.weekday = 0
	g.day_n = 0
	g.set_time(13)
	g.player.p = street.spot(-40,10)
	g.player.h = p.in_h
	g.cam_yaw = p.in_h
	g.player.sync()
	street._process(1.0)
	await t._frames(32)
	t._check(p.site.poly.size()>0 and Array(p.site.poly).all(func(q): return q.y>MapData.zmin and q.y<MapData.zmax and q.x>MapData.xmin and q.x<MapData.xmax),"entire set within map bounds")
	var smooth := true
	var last := MapData.foot(street.spot(-44.15,10.36))
	for i in 111:
		var y := MapData.foot(street.spot(-44.1+0.1*i,10.36))
		smooth = smooth and absf(y-last)<0.085
		last = y
	t._check(smooth,"no step on the ramp")
	t._check(_walk(g,street,[[-54,10.36],[-33,10.36]]),"road to the recessed door")
	t._check(not _walk(g,street,[[-33,10.36],[-30,10.36]],true),"closed street door")
	t._check(p.in_door.distance_to(p.door_out)>900 and g.entradas.way_to(p.spot(53,34))==p.door_out,"far corner routes to street")
	for other in g.entradas.shops():
		if other!=p and other.in_door.distance_to(p.INSIDE)<125:
			t._check(false,"another set beside pool "+str(other))
	if shots:
		await _photo(t,g,street,"entrada",[-50.6,1.98,11.44],[-32,1.48,10],52)
		await _photo(t,g,street,"norte",[-49,1.57,-1],[-34,1.28,-13],55)
		await _photo(t,g,street,"sur",[-50,1.71,11.4],[-36,1.36,33.2],56)
		await _photo(t,g,street,"recinto",[-80,56,36],[-16,0,9],62)
		g.player.p = street.spot(-37.92,10.36)
		g.player.sync()
		await t._frames(24)
		await t._shot("verano_acceso")
	await _arrow(t,g,p,false)
	t._check(g.entradas.enter_here()==p,"enter from street")
	g.money = 0
	g._refresh_counts()
	g.interact()
	t._check(g._ask!=null and not g.indoors and g._ask.sel==2,"no money, only cancellation available")
	if g._ask==null:
		return
	g._choose(0)
	t._check(g._ask!=null and g.money==0 and not g.indoors,"cannot buy on credit")
	g._choose(2)
	t._check(g.phase=="free" and not g.indoors and p.body==null,"cancel without loading grounds")
	g.money = 21
	g._refresh_counts()
	await _arrow(t,g,p,false)
	g.interact()
	t._check(g._ask!=null and g.money==21 and not g.indoors,"ticket prices before payment")
	if g._ask==null:
		return
	if shots:
		await t._frames(92)
		await t._shot("verano_taquilla")
	var start := Time.get_ticks_msec()
	g._choose(0)
	t._check(g.money==20 and p.taquilla.remaining(g)==1,"one euro for today")
	print("Summer pool first entry ms ",Time.get_ticks_msec()-start)
	await t._frames(10)
	t._check(g.indoors and g.inside_of==p and p.shown and p.visible and p.al_aire and p.basins.size()==2,"summer site")
	if not p.shown:
		return
	t._check(g.player.p.distance_to(p.in_spawn)<0.1 and MapData.foot(p.in_spawn)==p.level and p.body.collision_layer==1,"spawn and active floor")
	g.player.p = p.spot(-18,10)
	g.player.sync()
	await t._frames(6)
	var match_map := 0
	for a in MapData.areas:
		if int(a.k)!=5 or a.p.size()!=8:
			continue
		var mid := Vector2.ZERO
		for i in range(0,8,2):
			mid += Vector2(a.p[i],a.p[i+1])*0.25
		for b in p.basins:
			if street._to_frame(mid).distance_to(b.get_center())<1.6:
				match_map += 1
	t._check(match_map==2,"both original map pools aligned with the survey")
	t._check(p.shades>=20 and p.benches.size()==4,"sunshades and benches")
	t._check(p.canopy.visible,"roof from lawn")
	var near := true
	for pos in p.benches:
		near = near and not preload("res://scripts/asientos.gd").near(pos,g,1.1).is_empty()
	t._check(near,"four usable seats")
	t._check(_walk(g,p,[[-32.77,10.36],[-22,10],[-18,10],[-18,12.25],[-12.02,12.25]]),"ticket office and through shower")
	for z in [3.1,17]:
		t._check(_walk(g,p,[[-29,10],[-29,z]]),"entrance to changing room "+str(z))
	t._check(_walk(g,p,[[-18,10],[-18,-33.5],[19.4,-33.5],[36.8,-16.6],[44.5,-16.6]]),"path from entrance to children's pool")
	t._check(_walk(g,p,[[-18,10],[-18,33],[20,33],[20,12.25],[12,12.25]]),"south promenade and east shower")
	t._check(not _walk(g,p,[[-12,12.25],[0,12.25]],true) and not _walk(g,p,[[44.5,-16.6],[49.7,-16.6]],true),"water edges")
	t._check(not _walk(g,p,[[16,7],[13,7]],true),"mesh fence")
	print("Summer pool: ",p.pieces," pieces, ",p.body.get_child_count()," shapes, level ",p.level)
	if shots:
		await _photo(t,g,p,"panorama",[23.4,8.3,30.2],[-5,1.0,2.4],53)
		await _photo(t,g,p,"aerea",[17,109,66],[12,0,1],56)
		await _photo(t,g,p,"ducha",[25.8,1.72,12.65],[-24,1.38,10.4],32)
		await _photo(t,g,p,"grande",[12.74,2.16,27.9],[-3.4,0.31,-4],52)
		await _photo(t,g,p,"infantil",[48.4,1.74,2.1],[49.1,0.82,-16.5],56)
		await _photo(t,g,p,"jardin",[29.4,1.59,29.9],[16.4,1.06,9.3],64)
		await _photo(t,g,p,"terraza",[-18.85,1.66,-9.6],[-26.75,1.43,-10.3],68)
		await _photo(t,g,p,"voley",[48.88,1.76,23.2],[55.2,1.21,36],58)
	g.player.p = p.spot(-29,10)
	g.player.sync()
	await t._frames(6)
	t._check(not p.canopy.visible,"cutaway in passage")
	for side in [-1,1]:
		var color := "azul" if side<0 else "rosa"
		var z: float = 10.0+side*7.64
		t._check(_tiled_back(p,color,z),"visible full-height wall behind "+color+" cubicles")
		t._check(not _walk(g,p,[[-30,z],[-35,z]],true),"solid wall to car park "+color)
	if shots:
		await t._frames(25)
		await t._shot("verano_juego")
		g.cam_yaw = p.out_h
		g.player.h = p.out_h
		g.player.sync()
		await t._frames(30)
		await t._shot("verano_salida")
		g.cam_yaw = p.in_h
		g.player.h = p.in_h
		await _photo(t,g,p,"azul",[-29.18,1.72,7.44],[-29.54,1.32,-1],70)
		await _photo(t,g,p,"rosa",[-29.11,1.72,12.5],[-29.45,1.21,20],70)
	g.player.p = p.spot(-18,10)
	g.player.sync()
	await t._frames(5)
	t._check(p.canopy.visible,"roof restored")
	if shots:
		await t._frames(26)
		await t._shot("verano_paseo")
	await _family(t,g,p,shots)
	await _julito(t,g,p,shots)
	await _swimming(t,g,p,shots)
	await _summer_cafe(t,g,p,shots)
	await _summer_games(t,g,p,shots)
	await preload("res://scripts/prueba_historias_verano.gd").new().run(t,g,p,shots,_photo)
	var seats = preload("res://scripts/asientos.gd")
	g.player.p = p.benches[0]
	g.player.sync()
	t._check(not g._rest_near().is_empty(),"rest prompt while visiting")
	var count: int = seats.list.size()
	var decks := MapData.decks.size()
	await _arrow(t,g,p,true)
	t._check(g.entradas.exit_here()==p,"exit at ticket office")
	g.interact()
	await t._frames(4)
	t._check(not g.indoors and g.player.p.distance_to(p.out_spawn)<0.12,"back on the landing")
	t._check(p.visitors.active.is_empty() and p.visitors.guest==null and p.kiosk.G==null and p.kiosk._snack==null,"Kiosk and guests released on leaving")
	t._check(not p.visible and not p.is_processing() and p.body.collision_layer==0 and not MapData.on_deck(p.in_spawn) and seats.near(p.benches[0],g).is_empty(),"dormant geometry, seats, physics and floor")
	await _arrow(t,g,p,false)
	g.interact()
	t._check(p.shown and p.body.collision_layer==1 and MapData.on_deck(p.in_spawn) and seats.list.size()==count and MapData.decks.size()==decks,"second visit without duplicates")
	await _arrow(t,g,p,true)
	g.interact()
	t._check(not g.indoors and g.money==20,"day ticket permits return without charge")
	g.day_n = 1
	g.weekday = 1
	g.set_time(11.9)
	await _arrow(t,g,p,false)
	t._check(not p.open and g.entradas.shut_here()==p and g.entradas.enter_here()==null,"weekday closed before noon")
	g.weekday = 6
	t._check(p.open,"weekend opens at eleven")
	g.weekday = 1
	g.set_time(15.1)
	var kid = g.named["nino_negro"]
	g.ninos._street(true)
	street._visit_kiosk(g)
	t._check(p.contains(kid.p) and kid.lines_key=="verano_nino" and not p.visible,"one regular at the kiosk, dormant grounds")
	await _arrow(t,g,p,false)
	g.interact()
	t._check(g._ask!=null and not g.indoors,"new ticket required next day")
	if g._ask==null:
		return
	g._choose(1)
	await t._frames(16)
	t._check(g.indoors and g.money==0 and p.taquilla.remaining(g)==30,"twenty euros, day one of thirty")
	var saved = g._load_slot(g.slot)
	t._check(saved!=null and int(saved.money)==0 and int(saved.stats.piscina_verano_pase.start)==1 and int(saved.stats.piscina_verano_pase.days)==30,"money and pass persist together")
	g.player.p = p.spot(-24.44,-9.6)
	g.player.sync()
	await t._frames(30)
	t._check(absf(kid.global_position.y-p.level)<0.065,"arrives on the terrace floor")
	t._check(kid.visible and not kid.away and kid.p.distance_to(p.spot(-26.1,-9.1))<0.6,"playground regular visible on the terrace")
	if shots:
		await _photo(t,g,p,"merienda",[-21.85,1.4,-9.72],[-26.6,1.29,-9.05],54)
	var dressed: Dictionary = g.player.look.duplicate(true)
	var bath = g.pool_visit
	bath._change(2)
	bath._spread(Vector2(31.3,7.3))
	bath._climb(bath.ladders[0],false)
	await t._frames(29)
	bath._dry()
	bath._place(Vector2(0,-26.4))
	g.interact()
	if g._ask!=null:
		g._choose(2)
		g._choose(0)
	bath._under = 4.0
	t._check(bath.games.mode=="rings","Games opposite board before closing")
	g.set_time(20.05)
	await t._frames(6)
	t._check(not g.indoors and not p.shown and not p.open,"close safely at eight")
	t._check(bath.games.mode=="" and bath.games.panel==null and not bath.water[0].get_shader_parameter("hunt"),"Games interrupted safely at closing")
	t._check(g.pool_visit==null and bath.towel==null and bath.basin<0 and g.player.look==dressed,"Bath closing returns clothes even underwater")
	street._visit_kiosk(g)
	t._check(not p.contains(kid.p) and kid.lines_key=="nino_negro" and kid.home.distance_to(g.world.plaza.spot(g.world.plaza.PLAY.x,g.world.plaza.PLAY.y))<15,"back by the playground")
	g.stats = saved.stats.duplicate(true)
	g.player.p = Vector2.ZERO
	g.player.sync()
	await t._frames(25)
	var family = g.get_node("Heredia")
	var walks: bool = g.paseos.on
	g.paseos.on = true # The test runner normally suspends neighbourhood walks.
	family._schedule()
	var guard = g.get_node("Julito")
	guard._schedule()
	t._check(not guard.on_duty and guard.n.walker and not p.contains(guard.n.p) and guard.n.lines_key=="julito" and not guard._gear.visible,"Julito finishes his shift and strolls in town")
	g.paseos.on = walks
	for member in family.people:
		if not member.walker:
			print("Heredia walk ",member.id," ",member.p," ",member.state," ",member.away," ",member.lines_key)
	t._check(not family.visiting and family.people.all(func(n): return n.walker and not p.contains(n.p) and n.lines_key==n.id),"Heredia six out for a walk after closing")
	t._check(g.named.abraham.neck.position.is_zero_approx() and not family._console.visible,"Abraham leaves the handheld and seated pose behind")
	g.day_n = 30
	g.weekday = 2
	g.set_time(16)
	street._visit_kiosk(g)
	t._check(not p.contains(kid.p),"alternate afternoon at the playground")
	await _arrow(t,g,p,false)
	g.interact()
	t._check(g.indoors and g.money==0 and p.taquilla.remaining(g)==1,"pass valid on day thirty")
	await _arrow(t,g,p,true)
	g.interact()
	g.day_n = 31
	await _arrow(t,g,p,false)
	g.interact()
	t._check(not g.indoors and g._ask!=null and p.taquilla.remaining(g)==0,"pass expired on day thirty-one")
	if g._ask!=null:
		g._choose(2)

func _swim_shot(t,g,p,key: String,eye: Vector3,focus: Vector3) -> void:
	var fov: float = g.cam.fov
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	g.cam.position = p.transform*eye
	g.cam.look_at(p.transform*focus)
	g.cam.fov = 46.0
	await t._shot("verano_"+key)
	g.cam.fov = fov
	g.phase = "free"
	g.hud.play_ui.visible = true

func _summer_games(t,g,p,shots: bool) -> void:
	var b = p.bath
	var j = b.games
	var before: Dictionary = g.stats.duplicate(true)
	var hour: float = g.clock
	g.set_time(15)
	g.player.p = p.spot(0,26.32)
	g.player.h = p.rotation.y
	g.player.sync()
	await t._frames(5)
	g.interact()
	t._check(j.mode=="" and g._ask==null and b._action()=="games","Games pool board needs swimwear")
	b._change(1)
	b._spread(Vector2(31.3,7.3))
	g.hud.toast("") # The scripted walk from the lawn to the sign is instantaneous.
	g.interact()
	t._check(g._ask!=null and g._ask.options.size()==4,"Games choices at lane end")
	if g._ask==null:
		return
	g._choose(0)
	g._choose(0)
	t._check(j.mode=="fifty" and j.team.size()==2 and b.basin==0,"Games 50 m with two swimmers")
	if j.mode!="fifty":
		return
	await t._frames(26)
	j.ready = 0
	j.travel(Vector2.ZERO,0.05)
	g.interact()
	t._check(j.boost==0,"Games a mistimed stroke gives no boost")
	if shots:
		await t._shot("verano_carrera")
	var pause := InputEventAction.new()
	pause.action = "handbrake"
	pause.pressed = true
	b.input(pause)
	var stopped: float = j.elapsed
	j.travel(Vector2.ZERO,0.05)
	t._check(g._ask!=null and j.elapsed==stopped,"Games quit prompt freezes race")
	g._choose(0)
	t._check(j.panel.visible and j.mode=="fifty","Games resume countdown or race")
	for i in 550:
		if j.mode=="":
			break
		if j.in_zone():
			j.action()
		j.travel(Vector2.ZERO,0.05)
	t._check(j.mode=="" and j._best("fifty")>0 and j._best("fifty")<19 and j.meters[1]<50,"Games on-beat win and time recorded")
	if g._ask==null:
		return
	g._choose(0)
	t._check(j.mode=="fifty" and j.meters[0]==0,"Games race rematch")
	b.input(pause)
	g._choose(1)
	t._check(j.mode=="" and b.basin==-1 and b.towel!=null and b.suit==1 and p.visitors.playing.is_empty(),"Games cancel restores swimmer and towel")
	g.interact()
	g._choose(1)
	g._choose(0)
	j.ready = 0
	for i in 450:
		j.travel(Vector2.ZERO,0.05)
	t._check(j.mode=="hundred" and j.meters[0]>50 and cos(g.player.h-p.rotation.y)>0.99,"Games 100 m automatic turn")
	for i in 550:
		if j.mode=="":
			break
		j.travel(Vector2.ZERO,0.05)
	t._check(j.mode=="" and j.meters[1]==100 and j.meters[2]==100 and j._best("hundred")>40,"Games slower swimmer still finishes 100 m")
	if g._ask==null:
		return
	g._choose(1)
	g.interact()
	g._choose(2)
	g._choose(0)
	j.ready = 0
	b._place(j.marks[0])
	j.travel(Vector2.ZERO,0.05)
	t._check(j.awards==0 and b.water[0].get_shader_parameter("hunt"),"Games rings cannot be picked up on the surface")
	g.interact()
	for i in 10:
		b.travel(Vector2.ZERO,5,0.05)
	t._check(j.awards==1 and b._depth>0.85,"Games dive collects one ring once")
	if shots:
		await t._frames(24)
		await t._shot("verano_aros")
	for i in 150:
		j.travel(Vector2.ZERO,0.05)
	t._check(j.awards==1 and b._under==0 and b._depth==0,"Games automatic resurfacing and no double count")
	j.elapsed = j.LIMIT-0.01
	j.travel(Vector2.ZERO,0.05)
	t._check(j.mode=="" and j._best("rings")==0 and not b.water[0].get_shader_parameter("hunt"),"Games timeout clears the bottom")
	if g._ask==null:
		return
	g._choose(0)
	j.ready = 0
	for i in 900:
		if j.mode=="":
			break
		if b._under==0:
			j.action()
		var target: Vector2 = j.marks[j.awards]
		var mv: Vector2 = (p.spot(target.x,target.y)-g.player.p).normalized()
		b.travel(mv,5.2,0.05)
	t._check(j._best("rings")>0 and j.awards==5 and b.basin==-1,"Games all five rings reachable by swimming")
	if g._ask==null:
		return
	g._choose(1)
	b._restore()
	g.player.p = p.spot(53.85,25.15)
	g.player.sync()
	await t._frames(6)
	g.interact()
	t._check(g._ask!=null and b._action()=="volley","Games sand court in street clothes")
	if g._ask==null:
		return
	g._choose(0)
	var v = j.volley
	t._check(v!=null and j.team.size()==3 and p.visitors.playing.size()==3,"Games doubles borrow three bathers")
	if v==null:
		return
	await t._frames(25)
	j.ready = 0
	g.interact()
	t._check(v.receiver==2 and v.rally==1,"Games volley serve")
	if shots:
		await t._frames(7)
		await t._shot("verano_partido")
		for i in 145:
			if v.receiver==0:
				break
			j.travel(Vector2.ZERO,0.033)
		await t._shot("verano_devolucion")
	var sets := false
	for i in 2500:
		if j.mode=="":
			break
		if v.receiver==-1:
			j.action()
		sets = sets or v.receiver==1
		j.travel(Vector2.ZERO,0.033)
	t._check(sets and v.score==[0,5] and j.mode=="" and j._best("volley")==0,"Games unreturned balls lose the match with partner sets")
	if g._ask==null:
		return
	g._choose(0)
	v = j.volley
	j.ready = 0
	for i in 3000:
		if j.mode=="":
			break
		var mv := Vector2.ZERO
		if v.receiver==-1:
			j.action()
		elif v.receiver==0:
			mv = (v.landing-v.pos[0]).limit_length()
			if v.remaining<0.08:
				j.action()
		var dir: Vector2 = p.spot(-mv.x,-mv.y)-p.spot(0,0)
		j.travel(dir,0.033)
	t._check(v.score[0]==5 and j._best("volley")==1 and j.mode=="","Games winning doubles with timed returns")
	if g._ask==null:
		return
	g._choose(0)
	b.input(pause)
	g._choose(1)
	t._check(j.mode=="" and j.panel==null and p.visitors.playing.is_empty() and b._action()=="volley","Games leave court and return control")
	g.stats = before
	g.set_time(hour)
	await t._frames(4)

func _summer_cafe(t,g,p,shots: bool) -> void:
	var v = p.visitors
	var k = p.kiosk
	var original := {"cash":g.money,"day":g.comida.day,"meals":g.comida.meals,"look":g.look_sel.duplicate(true),
		"walk":g.paseos.on,"hour":g.clock,"blind":g.dev_blind,"rain":g.rain,"raining":g.raining,"weekday":g.weekday}
	g.raining = false
	g.rain = 0.0
	g.dev_blind = true
	g.paseos.on = true
	g.weekday = 1
	g.set_time(12.2)
	v._sync(true)
	var quiet: int = v.active.size()
	g.set_time(19.6)
	t._check(v.wanted().size()==2,"Kiosk tapers off before closing")
	g.set_time(20.0)
	t._check(v.wanted().is_empty() and not k.serving(),"Kiosk weekday closing time")
	g.weekday = 6
	g.set_time(17.2)
	v._sync(true)
	t._check(quiet==3 and v.active.size()>quiet and v.active.size()<=12,"Kiosk more bathers on weekend afternoons")
	t._check(v.active.has(3) and v.active.has(2) and v.reserved(Vector2(23.05,2.52)),"Kiosk duck ring and reserved towels")
	var count: int = g.npcs.size()
	var guest = v.guest
	t._check(guest!=null and p.contains(guest.p) and g.named[guest.id]==guest,"Kiosk a free, unique neighbour on the terrace")
	if guest!=null:
		var old_target = g.target_npc
		g.target_npc = guest
		v._sync(true)
		t._check(v.guest==null and not p.contains(guest.p) and not guest.has_meta("pool_guest"),"Kiosk yields immediately to a quest")
		g.target_npc = old_target
	g.raining = true
	v._sync(true)
	t._check(v.active.size()==3 and v.active.keys().all(func(i): return v.PLACES[i][0]=="table"),"Kiosk rainy afternoon under the awning")
	g.raining = false
	v._next_guest = 0
	v._sync(true)
	t._check(g.npcs.size()==count and v.active.size()==v.wanted().size(),"Kiosk reuses the same guests after rain")
	g.dev_blind = original.blind
	var diner = v.active[0].npc
	g.player.p = p.spot(-24.68,-17.35)
	g.player.sync()
	await t._frames(8)
	t._check(g._rest_near().is_empty(),"Kiosk cannot sit on another customer")
	g.talk_to(diner,true)
	t._check(g.dlg!=null and g.dlg.get("from")==diner and diner.lines_key=="pool_table","Kiosk chat with a seated neighbour")
	for line in 8:
		if g.dlg==null:
			break
		g.dlg.cool = 0
		g.dialog_advance()
	g.player.p = p.spot(-25.26,-12.1)
	g.player.h = p.out_h
	g.cam_yaw = p.out_h
	g.player.sync()
	await t._frames(17)
	t._check(k.clerk.visible and k.serving() and p.bath._action()=="order","Kiosk the served counter is reachable")
	if shots:
		v.quiet_terrace()
		await _photo(t,g,p,"chiringuito",[-23.44,1.91,-11.56],[-26.91,1.68,-12.08],41)
		await _photo(t,g,p,"tertulia",[-20.93,1.82,-15.99],[-24.04,1.14,-17.68],58)
		await _photo(t,g,p,"flotador",[48.35,1.36,-13.69],[51.96,0.59,-13.7],40)
	g.money = 2
	g.interact()
	if g._ask!=null:
		g._choose(3)
		t._check(g._ask!=null and g.money==2,"Kiosk mixed affordability keeps unaffordable dishes disabled")
		g._choose(k.GOODS.size())
	t._check(g.money==2 and g._ask==null,"Kiosk cancelling keeps the balance")
	g.money = 0
	g.interact()
	t._check(g._ask!=null and g._ask.sel==k.GOODS.size(),"Kiosk unaffordable food disabled")
	if g._ask!=null:
		g._choose(0)
		t._check(g._ask!=null and g.money==0,"Kiosk no credit")
		g._choose(k.GOODS.size())
	g.money = 20
	g.comida.day = g.day_n
	g.comida.meals = 0
	g.interact()
	if g._ask==null:
		t._check(false,"Kiosk no menu")
		return
	if shots:
		await t._frames(22)
		await t._shot("verano_carta")
	g._choose(4)
	await t._frames(4)
	t._check(g.money==18 and g.comida.meals==0 and is_instance_valid(k._snack),"Kiosk lemonade is a drink, exact price")
	g.interact()
	if g._ask!=null:
		g._choose(3)
	await t._frames(7)
	t._check(g.money==14 and g.comida.meals==1 and k._item==3,"Kiosk salchipapas count as a meal")
	if shots:
		g.player.h = p.in_h
		g.player.sync()
		await _swim_shot(t,g,p,"salchipapas",Vector3(-22.67,1.63,-10.97),Vector3(-25.28,1.10,-12.1))
	g.look_sel[g.comida.BUILD] = 0
	g._apply_look()
	p.bath._change(0)
	for id in [0,1,2]:
		g.interact()
		if g._ask!=null:
			g._choose(id)
	t._check(g.money==8 and g.comida.meals==4 and g.comida.width()==2 and p.bath.suit==0 and g.player.look.shirt==p.bath.SUITS[0][0],"Kiosk meals change build and keep swimwear")
	p.bath._restore()
	t._check(g.player.look.build==g.Creator.look(g.look_sel).build,"Kiosk changing back preserves new build")
	g.look_sel = original.look
	g._apply_look()
	g.interact()
	if g._ask!=null:
		g.set_time(21.1)
		g._choose(1)
	t._check(g.money==8 and not k.serving(),"Kiosk checks closing again before charging")
	g.money = original.cash
	g.comida.day = original.day
	g.comida.meals = original.meals
	g.weekday = original.weekday
	g.set_time(original.hour)
	g.rain = original.rain
	g.raining = original.raining
	g.paseos.on = original.walk
	g._refresh_counts()

func _swimming(t,g,p,shots: bool) -> void:
	var b = g.pool_visit
	var c = g.player
	var old: Dictionary = c.look.duplicate(true)
	var saved: Array = g.look_sel.duplicate(true)
	t._check(b==p.bath and b.ladders.size()==10 and b.showers.size()==5 and b.cabins.size()==8,"Bath geometry registered once")
	c.p = p.spot(-12.13,10)
	await t._frames(5)
	g.interact()
	t._check(b.basin<0 and b.suit<0 and b._action()=="need","Bath street clothes stay on land")
	for z in [2.4,17.6]:
		c.p = p.spot(-30.8,z)
		c.h = p.out_h
		c.sync()
		await t._frames(8)
		g.interact()
		t._check(g._ask!=null,"Bath cabin "+str(z))
		if g._ask==null:
			return
		g._choose(3)
		t._check(b.suit<0 and c.look==old,"Bath cancel keeps clothes")
	g.interact()
	g._choose(1)
	t._check(b.suit==1 and c.look.shirt==b.SUITS[1][0] and g._slot_data(g.save_si).look==saved,"Bath temporary coral suit and saved wardrobe")
	if b.suit<0:
		return
	if shots:
		c.h = p.in_h
		c.sync()
		await _swim_shot(t,g,p,"banador",Vector3(-27.9,1.67,16.9),Vector3(-30.8,1.04,17.6))
	c.p = p.spot(31.3,7.3)
	await t._frames(12)
	g.interact()
	t._check(b.towel!=null and b._action()=="towel","Bath spread striped towel on open lawn")
	if b.towel!=null:
		g.interact()
		g._choose(0)
		await t._frames(8)
		t._check(b.resting and c.inner.rotation.x< -1.5,"Bath lying down on towel")
		if shots:
			await _swim_shot(t,g,p,"toalla",Vector3(32.75,2.1,10.22),Vector3(31.3,0.42,7.3))
		g.interact()
		t._check(not b.resting and b.towel!=null,"Bath towel stays after getting up")
	c.p = p.spot(-14.75,12.25)
	c.h = p.in_h
	c.sync()
	await t._frames(10)
	t._check(b.showered and b._spray>0 and b._drops.visible,"Bath automatic shower at gate")
	if shots:
		await _swim_shot(t,g,p,"refrescar",Vector3(-11.45,1.67,11.38),Vector3(-14.75,1.22,12.25))
	c.p = p.spot(-12.13,10)
	await t._frames(4)
	g.interact()
	await t._frames(30)
	t._check(b.basin==0 and b._crossing==0 and b._action()=="exit" and c.inner.position.y< -0.5,"Bath ladder descent and float")
	if b.basin!=0:
		return
	g.cam_yaw = p.in_h
	var origin: Vector2 = c.p
	Input.action_press("forward")
	await t._frames(8)
	Input.action_release("forward")
	t._check(c.p.distance_to(origin)>0.22 and b._at().x> -9.63,"Bath ordinary movement drives swimming")
	b._place(Vector2(-9.78,10))
	var dir: Vector2 = p.spot(1,0)-p.spot(0,0)
	c.h = p.in_h
	c.sync()
	for i in 45:
		b.travel(dir,5.2,0.05)
		b.pose(0.05)
	t._check(b._at().x> -5.0 and b._at().x< -3 and c.inner.rotation.x>0.95 and b._action()=="dive","Bath moving stroke follows camera input")
	if shots:
		await _swim_shot(t,g,p,"nadar",Vector3(-0.88,1.69,12.5),Vector3(-4.05,0.39,10))
	g.interact()
	await t._frames(20)
	t._check(b._under>0 and b._depth>0.98 and b._action()=="surface","Bath dive below waterline")
	t._check(maxf(c._hl.global_position.y,c._hr.global_position.y)+0.13<p.level+b.SURFACE,"Bath both hands clear the surface underwater")
	if shots:
		await t._shot("verano_inmersion")
		await _swim_shot(t,g,p,"bucear",Vector3(-2,5.16,10),Vector3(-4.55,0,10))
	g.interact()
	await t._frames(17)
	t._check(b._depth==0 and b._under==0,"Bath early resurfacing")
	g.interact()
	for i in 160:
		b.travel(dir,9.0,0.05)
		b.pose(0.05)
	t._check(b._depth==0 and b._under==0 and b._at().x<10.8 and b._action()=="exit","Bath breath limit, wall and opposite steps")
	g.interact()
	await t._frames(30)
	t._check(b.basin<0 and b._at().x>11.8 and c.neck.position.is_zero_approx(),"Bath exit on dry land")
	var guard = g.get_node("Julito")
	# Test pickup and the reaction to trying to leave it on the deck.
	c.p = p.spot(31.3,7.3)
	await t._frames(8)
	g.interact()
	if g._ask!=null:
		g._choose(1)
	t._check(b.towel==null and not b.resting,"Bath pick up the towel")
	guard._quiet()
	guard._start_shift()
	g.named.mariajo.tick_bark(30)
	c.p = p.spot(-11.72,-17)
	await t._frames(5)
	g.interact()
	if g._ask!=null:
		g._choose(1)
	t._check(guard._act=="towel" and b.towel==null,"Bath guard keeps the deck clear")
	guard._quiet()
	guard._start_shift()
	g.named.mariajo.tick_bark(30)
	c.p = p.spot(-11.72,-17)
	await t._frames(5)
	g.interact()
	if g._ask!=null:
		g._choose(0)
	t._check(b.basin==0 and b._jump,"Bath cannonball from the deck")
	t._check(guard._act=="bomb" and guard.n.is_barking(),"Bath nearby lifeguard warns about cannonballs")
	await t._frames(30)
	t._check(b._burst>0 and b._splash!=null,"Bath splash on impact")
	if shots and b.basin==0:
		await _swim_shot(t,g,p,"bomba",Vector3(-5.1,2.1,-13.6),Vector3(-8.85,0.86,-17))
	if b.basin>=0:
		b._place(Vector2(-9.85,-21.8))
		g.interact()
		await t._frames(29)
	var small_steps: Vector2 = b.ladders[8].point
	b._place(small_steps+Vector2.LEFT*1.35)
	await t._frames(5)
	g.interact()
	await t._frames(30)
	t._check(b.basin==1 and b._action()=="exit","Bath paddling pool ladder")
	if b.basin==1:
		b._place(p.SMALL)
		b.pose(0.0)
		t._check(b._action()=="float" and b._under==0,"Bath shallow water has no diving")
		if shots:
			await _swim_shot(t,g,p,"flotar",Vector3(53.22,1.71,-15.86),Vector3(49.7,0.43,-16.6))
		b._place(small_steps+Vector2.RIGHT*0.98)
		g.interact()
		await t._frames(30)
	c.p = p.spot(-30.8,2.36)
	await t._frames(5)
	g.interact()
	t._check(b.suit<0 and b.towel==null and c.look==old and g.look_sel==saved,"Bath other cabin returns original look and collects towel")

func _julito(t,g,p,shots: bool) -> void:
	var j = g.get_node("Julito")
	var n = g.named.julito
	t._check(j.on_duty and j.n==n and n.shown_name()=="Julito Tomate" and g.comunidad.in_guide(n.id),"Julito unique guide entry")
	g.player.p = p.spot(-12.15,-19.35)
	g.player.sync()
	# Advance the actual patrol clock in small steps, independently of rendering.
	j.set_process(false)
	j._start_shift()
	g.rain = 0.0
	g.raining = false
	await t._frames(18)
	t._check(n.visible and n.y>1.75 and n.p.distance_to(j._point(0))<0.05 and j._sunny(),"Julito on the lifeguard chair")
	var print_back = j._gear.get_node_or_null("SOCORRISTA")
	t._check(n.look.shirt==j.WHITE and n.look.hat_color==j.RED and print_back!=null and print_back.is_visible_in_tree() and print_back.basis.z.z < -0.99,"Julito white shirt, red cap and SOCORRISTA on his back")
	g.raining = true
	t._check(not j._sunny(),"Julito out of direct sun in rain")
	g.raining = false
	if shots:
		await _photo(t,g,p,"julito",[-7.38,4.27,-17.42],[-12.95,2.01,-20.65],42)
		await _photo(t,g,p,"julito_pecas",[-9.65,3.54,-19.37],[-12.97,2.98,-20.65],37)
		await _photo(t,g,p,"julito_silla_atras",[-15.72,3.55,-22.12],[-12.93,2.82,-20.65],43)
	var freckles = n.neck.get_node_or_null("Pecas")
	var cool_ink: Color = j._freckles.albedo_color
	for k in 241:
		j._process(0.1)
	t._check(j.heat>0.95 and j._face.visible and j._nose.albedo_color.g<0.25,"Julito red nose and cheeks in sun")
	t._check(freckles!=null and freckles.is_visible_in_tree() and freckles.material_override.albedo_color.r<cool_ink.r,"Julito freckles stay visible on flushed cheeks")
	if shots:
		await _photo(t,g,p,"tomate",[-9.65,3.54,-19.37],[-12.97,2.98,-20.65],37)
	g.talk_to(n,true)
	t._check(g.dlg!=null and g.dlg.get("from")==n and n.lines_key=="julito_piscina","Julito talks from his chair")
	for step in 14:
		if g.dlg==null:
			break
		g.dlg.cool = 0
		g.dialog_advance()
	await t._frames(3)
	t._check(g.comunidad.met(n.id),"Julito recorded after a conversation")
	j._warnings(0.4,true)
	t._check(j._reply>0 and n.is_barking(),"Julito warns a runner")
	j._warnings(3.0,false)
	t._check(n._label.text==Loc.t("julito_gracias"),"Julito thanks a player who slows down")
	j._quiet()
	j._warnings(20.0,false)
	j._warnings(0.4,true)
	j._warnings(3.0,true)
	t._check("Jolines" in n._label.text and j._quip==1,"Julito ignored by runner")
	j._quiet()
	j._warnings(0.5,true)
	t._check(not n.is_barking(),"Julito cooldown between whistles")
	t._check(_walk(g,p,[[-13.82,-21.65],[-13.82,-26.91],[12.67,-26.91],[12.67,12.25],[20.3,12.25],[24.67,14.4],[23.6,9.91]]),"Julito route around pool through east shower")
	var crossed := false
	for k in 640:
		j._process(0.1)
		crossed = crossed or p.basins[0].has_point(p._to_frame(n.p))
		if j._stop==j.FAMILY:
			break
	t._check(not crossed and j._stop==j.FAMILY and n.y<0.1,"Julito walks to the lawn without crossing water")
	if shots:
		await _photo(t,g,p,"julito_espalda",[21.53,1.51,14.4],[24.67,1.04,14.4],41)
	g.player.p = p.spot(23.05,13.2)
	g.player.sync()
	await t._frames(15)
	g.named.mariajo.tick_bark(30.0)
	j._warnings(0.1,false)
	t._check(j._act=="family" and j.family.guard_call and j.family.wave>0,"Julito interrupts the Heredia laps")
	j._warnings(6.0,false)
	t._check(j.family.son_wait>0 and g.named.mariajo.is_barking(),"Julito and Mariajo stop the wrong Sinai")
	j._warnings(6.0,false)
	j._warnings(6.0,false)
	t._check(n._label.text==Loc.t("julito_heredia")[3],"Julito aside after the misunderstanding")
	if shots:
		await _photo(t,g,p,"julito_heredia",[20.4,4.0,12.74],[26.5,1.12,14.3],46)
	j._warnings(6.0,false)
	t._check(j.family.look_up>0 and g.named.abraham.is_barking(),"Julito makes Abraham look up")
	g.talk_to(n,true)
	j._process(0.1)
	t._check(g.dlg!=null and not j.family.guard_call and not g.named.abraham.is_barking(),"Julito yields to a conversation")
	for step in 14:
		if g.dlg==null:
			break
		g.dlg.cool = 0
		g.dialog_advance()
	await t._frames(3)
	j._warnings(14.0,false)
	t._check(j._act=="" and not j.family.guard_call,"Julito does not repeat interrupted scene")
	for k in 420:
		j._process(0.1)
		if j._stop==j.SHADE and j._wait<2:
			break
	t._check(j._stop==j.SHADE and not j._sunny() and j.heat<0.25,"Julito cools in parasol shade")
	if shots:
		await _photo(t,g,p,"julito_sombra",[19.31,1.59,10.96],[23.6,1.16,9.85],44)
		if OS.get_cmdline_user_args().has("--sombrasvecinos"):
			await preload("res://scripts/prueba_sombras_vecinos.gd").new().run(t,g,p,j)
	for k in 690:
		j._process(0.1)
		if j._stop==0:
			break
	t._check(j._stop==0 and n.y>1.75,"Julito climbs back to his chair")
	g.player.p = p.spot(-12.15,-19.35)
	g.player.sync()
	var old: float = g.clock
	g.set_time(19.8)
	j._warnings(0.1,false)
	t._check(j._act=="closing" and n.is_barking(),"Julito calls closing time")
	j._quiet()
	g.set_time(old)
	j.set_process(true)

func _family(t,g,p,shots: bool) -> void:
	var family = g.get_node("Heredia")
	var dad = g.named.sinai_padre
	var son = g.named.sinai_hijo
	t._check(dad!=son and dad.shown_name()=="Sinaí Heredia (Padre)" and son.shown_name()=="Sinaí Heredia (Hijo)","Sinaí father and son have different names")
	t._check(g.comunidad.name_of(dad.id)==dad.shown_name() and g.comunidad.name_of(son.id)==son.shown_name(),"Heredia full names in the guide")
	g.player.p = p.spot(23.86,14.4)
	g.player.sync()
	await t._frames(18)
	t._check(family.people.size()==6 and family.people.all(func(n): return p.contains(n.p) and n.visible and n.lines_key=="piscina_"+n.id),"Heredia six at the pool")
	var last: Vector2 = son.p
	var girl: Vector2 = g.named.miriam.p
	await t._frames(15)
	t._check(son.p.distance_to(last)>0.1 and g.named.miriam.p.distance_to(girl)>0.1,"Heredia both children running")
	t._check(dad.inner.rotation.x<-1.5 and g.named.victoria_heredia.inner.rotation.x<-1.5 and family._console.visible,"Heredia nap, sun and console")
	var boy = g.named.abraham
	var device: Transform3D = family._console.transform
	var head: Vector3 = boy.neck.transform*Vector3(0,1.38,0)
	var rim := device*Vector3(0,0.14,-0.04)
	t._check(head.distance_to(rim)>0.72 and head.y-rim.y>0.63,"Abraham holds the console clear of his chin")
	t._check(boy.neck.transform.basis.z.dot(head.direction_to(device.origin))>0.98 and (-device.basis.z).dot(device.origin.direction_to(head))>0.96,"Abraham looks at the screen facing him")
	t._check(boy._hl.position.distance_to(device*Vector3(-0.24,0,0))<0.11 and boy._hr.position.distance_to(device*Vector3(0.24,0,0))<0.11,"Abraham holds both grips")
	if shots:
		await _photo(t,g,p,"heredia",[21.6,6.6,13.58],[28.6,0.6,14.4],39)
		await _photo(t,g,p,"siesta",[31.92,2.97,16.33],[28.38,0.63,14.19],44)
		await _photo(t,g,p,"abraham",[26.0,1.31,10.43],[28.6,0.65,11.18],39)
		await _photo(t,g,p,"abraham_perfil",[28.12,1.12,8.35],[28.48,0.72,11.22],40)
	for n in [dad,son]:
		g.player.p = n.p+Vector2(-1.28,1.10)
		g.player.sync()
		g.talk_to(n,true)
		t._check(g.dlg!=null and g.dlg.get("from")==n,"Heredia talk "+n.shown_name())
		if g.dlg!=null:
			g.dlg.cool = 0.0
			g.dialog_advance()
			if shots:
				await t._frames(24)
				await t._shot("verano_"+n.id)
		for j in 10:
			if g.dlg==null:
				break
			g.dlg.cool = 0
			g.dialog_advance()
		await t._frames(3)
		t._check(g.comunidad.met(n.id) and g.folk.knows(n.id),"Heredia records "+n.shown_name())
	g.player.p = p.spot(24.1,14.4)
	g.player.sync()
	family._speech = 0.0
	await t._frames(4)
	t._check(g.named.mariajo.is_barking() and dad.inner.rotation.x<-1.5,"Heredia Mariajo shouts while dad stays asleep")

# A physics ray alone misses a hidden mesh. Check the actual tiled faces
# behind the cubicles with the roof off, looking out towards the parking lot.
func _tiled_back(p,color: String,z: float) -> bool:
	for child in p.get_children():
		if not child is MeshInstance3D or not child.is_visible_in_tree() or child.material_override!=p._mats[color]:
			continue
		var faces: PackedVector3Array = child.mesh.get_faces()
		for i in range(0,faces.size(),3):
			var a := Vector3(-32,2.6,z)
			if Geometry3D.segment_intersects_triangle(a,a+Vector3.LEFT*2,faces[i],faces[i+1],faces[i+2])!=null:
				return true
	return false

func _arrow(t,g,p,inside: bool) -> void:
	g.player.p = g.entradas.spot(p,inside)
	g.player.sync()
	g._door_cool = 0.0
	await t._frames(5)
	g.entradas.tick(1.0)

func _walk(g,p,points: Array,blocked := false) -> bool:
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for i in range(1,points.size()):
		var a: Vector2 = p.spot(points[i-1][0],points[i-1][1])
		var b: Vector2 = p.spot(points[i][0],points[i][1])
		var side := a.direction_to(b).orthogonal()*0.32
		for off in [Vector2.ZERO,side,-side]:
			var q := Vector3(a.x+off.x,MapData.foot(a)+0.75,a.y+off.y)
			var r := Vector3(b.x+off.x,MapData.foot(b)+0.75,b.y+off.y)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(q,r,1))
			if not hit.is_empty():
				if not blocked:
					print("Summer blocked ",p._to_frame(Vector2(hit.position.x,hit.position.z))," ",hit.collider)
				return false
	return true

func _photo(t,g,p,title: String,eye: Array,aim: Array,fov: float) -> void:
	g.phase = "selfshot"
	g.entradas.tick(0)
	g.player.visible = false
	g.hud.play_ui.visible = false
	var old: float = g.cam.fov
	g.cam.position = p.transform*Vector3(eye[0],eye[1],eye[2])
	g.cam.look_at(p.transform*Vector3(aim[0],aim[1],aim[2]))
	g.cam.fov = fov
	await t._shot("verano_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
