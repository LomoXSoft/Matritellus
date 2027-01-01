extends RefCounted

const PAIR := "frutera_cajal|frutero_zaragoza"

func run(t,g) -> void:
	var p = g.paseos
	var m = g.mostrador
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = p.horarios
	var original := [g.day_n,g.weekday,g.clock,g.time,p.on,g.dev_blind,g.player.p,g.chavisca]
	g.menu.close()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.set_rain(false,1e9)
	var far := Vector2(7000,7000)
	var a = g.named.frutera_cajal
	var b = g.named.frutero_zaragoza
	for n in [a,b]:
		t._check(g.comunidad.in_guide(n.id) and g.comunidad.female(n.id)==(n==a) and g.comunidad.name_of(n.id)==n.shown_name(),"Agenda | "+n.id)
		for near in [true,false]:
			for day in 7:
				g.weekday = day
				g.day_n = day
				g.set_time(12.0)
				g.player.p = far
				m.settle()
				var shop: Dictionary = m.shop(n.id)
				t._check(m.at_work(shop)==(day!=6),"Noon | %s %d"%[n.id,day])
				var start := (9.0 if n==a else 10.5) if day==6 else (20.5 if day in [1,3] else 14.0)
				g.set_time(start)
				g.time += 4.0
				var plan: Array = m._plan(n.id)
				var kind: String = plan[0]
				var end: float = plan[1]
				var elapsed := 0
				var reached_at := -1
				var target: Vector2 = m._walk_to(kind,n.id,g._pavement(m.posts[n.id]))
				while g.clock<end:
					g.player.p = n.p+Vector2(3,0) if near else far
					m.off_shift(n,null,m.open(shop),false)
					if reached_at<0 and m._arrived.has(n.id) and m.outing.get(n.id)==kind and n.p.distance_to(target)<(0.65 if day==5 else 3.0):
						reached_at = elapsed
						if day==5 or end!=17.0: break
					sim._step(n)
					elapsed += 1
					g.time += 1.0
					g.clock += 24.0/g.day_seconds
				var spare := roundi((end-start)*g.day_seconds/24.0)-reached_at
				var label := "%s %d %s near=%s in %ds, %ds left"%[n.id,day,kind,near,reached_at,spare]
				t._check(kind!="barrio" and reached_at>=0 and p.out(n) and not m.at_work(shop) and spare>=sim.h.VISIT,label)
				if day!=5 and end==17.0:
					t._check(n.p.distance_to(p.walk_spot(n))<3.0,"Return | "+label)
					g.set_time(17.0)
					m._clerks_tick()
					t._check(m.at_work(shop) and n.p.distance_to(shop.slot)<0.2,"Sales resume | "+label)
	await _chelo(t,g,a,b)
	g.weekday = 5
	g.set_time(13.5)
	g.player.p = far
	m.settle()
	g.set_time(16.0)
	m._clerks_tick()
	g.time += 36
	g.clock += 0.3
	m._clerks_tick()
	var gap: float = a.p.distance_to(b.p)
	t._check(gap>1.0 and gap<p.CORRO_R and p.out(a) and p.out(b),"Saturday meeting | "+str(gap))
	g.player.p = a.p+Vector2(4,0)
	for n in [a,b]:
		n.visible = true
		n.tick_bark(30.0)
		n.sync()
	# Use the live proximity scan, keeping the example reproducible for screenshots.
	var previous: Array = p.stories.recent.duplicate()
	p.stories.recent = p.stories.PAIRS[PAIR].slice(1)
	p.stories.recent.erase("che_pera")
	p._corro_find()
	p._corro_tick(1.52)
	m.chelo.tick(0.01)
	t._check(m.chelo._pear.visible and m.chelo._pear.get_parent()==b.inner,"Basilio offers his pear")
	t._check(p.corrillo_with(a) and p.corrillo_with(b) and b.is_barking() and p.stories.last.get(PAIR)=="che_pera","Basilio tries to tell her with a pear")
	if t.shots and p.corrillo_with(a):
		g.phase = "selfshot"
		g.player.sync()
		g.hud.play_ui.hide()
		g.player.hide()
		var centre: Vector3 = (a.global_position+b.global_position)*0.5+Vector3.UP*1.52
		var axis: Vector2 = a.p.direction_to(b.p)
		var side := Vector3(-axis.y,0,axis.x)
		g.lights.tick(0.5,a.p)
		for i in 4:
			if i>0:
				a.tick_bark(p.CORRO_GAP)
				b.tick_bark(p.CORRO_GAP)
				p._corro_tick(p.CORRO_GAP)
				m.chelo._exchange(p._talks.back())
			t._check(a.is_barking()!=b.is_barking(),"Only one speaker at a time | "+str(i))
			var shift := Vector3(axis.x,0,axis.y)*(-1.7 if i%2==0 else 1.7)
			await t._view_at(centre-side*5.25+shift*0.66+Vector3.UP*0.72,centre,"chelo_basilio_"+str(i),39.0)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	for i in (1 if t.shots else 4):
		a.tick_bark(p.CORRO_GAP)
		b.tick_bark(p.CORRO_GAP)
		p._corro_tick(p.CORRO_GAP)
		m.chelo.tick(p.CORRO_GAP)
	t._check(not p.corrillo_with(a) and not p.corrillo_with(b),"Conversation ends")
	for n in [a,b]:
		t._check(p.strolling(n),"Walk after the conversation | %s, %s, %d nodes"%[n.id,m.outing.get(n.id),n.beat.size()])
	var duo := {"a":a,"b":b}
	p.stories.choose(duo,PAIR,g)
	t._check(duo.a==b and duo.topic!="che_pera" and duo.scripted.size()==4,"Basilio starts a different exchange")
	var cycle := ["che_pera",duo.topic]
	for i in p.stories.PAIRS[PAIR].size()-3:
		p.stories.choose(duo,PAIR,g)
		if duo.topic not in cycle: cycle.append(duo.topic)
	t._check(cycle.size()==12 and p.stories._fruit_left.is_empty(),"Twelve different exchanges before a repeat")
	p.stories.recent = previous
	p.stories.last.erase(PAIR)
	_neighbours(t,g,a,b)
	g.day_n = original[0]
	g.weekday = original[1]
	g.time = original[3]
	g.set_time(original[2])
	p.on = original[4]
	g.dev_blind = original[5]
	g.player.p = original[6]
	g.chavisca = original[7]
	g.player.sync()
	m.settle()

func _chelo(t,g,a,b) -> void:
	var m = g.mostrador
	var che = m.chelo
	var p = g.paseos
	g.weekday = 1
	g.set_time(11.0)
	m.settle()
	a.show()
	a.tick_bark(30)
	var dir := Vector2(sin(a.h),cos(a.h))
	g.player.p = a.p+dir*2.7
	a.anim(false,0.1,0.0)
	che.tick(1.6)
	t._check(che._pear.visible and che._pear.get_parent()==a.inner and a.is_barking(),"Chelo weighs a pear at her stall")
	if t.shots: await _portrait(t,g,a,"chelo_fruteria")
	g.talk_npc = a
	che.tick(0.1)
	t._check(not che._pear.visible and not a.is_barking(),"Hand free and murmur stops on player interaction")
	g.talk_npc = null
	g.player.p = Vector2(7000,7000)
	g.set_time(21.0)
	m._clerks_tick()
	g.time += 36
	g.clock += 0.3
	m._clerks_tick()
	g.player.p = a.p+Vector2(3,0)
	a.show()
	a.anim(false,0.1,0.0)
	che.tick(1.8)
	t._check(che._sat and a.has_meta("whole_bench") and a._fl.rotation.x<0,"Tuesday bench and seated pose")
	if t.shots and che._sat: await _portrait(t,g,a,"chelo_banco")
	if che._sat:
		var walkers := []
		for i in 2:
			var bystander = preload("res://scripts/npc.gd").new()
			g.add_child(bystander)
			bystander.p = a.p+che._seat.f*(1.4+i)
			walkers.append(bystander)
		a.tick_bark(30)
		che._quiet = 0.0
		walkers[0].age_years = 9
		che.overheard(walkers[0],walkers[1])
		t._check(not a.is_barking(),"No matchmaking with children")
		walkers[0].age_years = 37
		che.overheard(walkers[0],walkers[1])
		t._check(a.is_barking() and a._label.text in Loc.t("chelo_oido"),"Chelo comments once the neighbours finish")
		for x in walkers: x.free()
		a.tick_bark(30)
	g.clock += 0.7
	che.tick(0.5)
	t._check(not che._sat and not a.has_meta("whole_bench") and is_zero_approx(a._fl.rotation.x) and p.strolling(a),"Chelo releases the seat and walks")
	g.weekday = 3
	g.clock = 20.6
	t._check(m._plan(a.id)[0]=="fruteros" and m._plan(b.id)[0]=="fruteros","Thursday terrace after both shutters close")
	che._clear_pose()

func _portrait(t,g,a,file: String) -> void:
	g.phase = "selfshot"
	g.player.sync()
	g.hud.play_ui.hide()
	g.player.hide()
	g.lights.tick(0.5,a.p)
	var centre: Vector3 = a.global_position+Vector3.UP*1.46
	var d := Vector3(sin(a.h),0,cos(a.h))
	await t._view_at(centre+d*4.82+Vector3.UP*0.56+d.cross(Vector3.UP)*1.22,centre,file,42)
	g.player.show()
	g.hud.play_ui.show()
	g.phase = "free"

func _neighbours(t,g,a,b) -> void:
	var stories = preload("res://scripts/corrillos.gd").new()
	var missing := []
	var actors: Dictionary = g.named.duplicate()
	var extras := []
	for id in preload("res://scripts/descanso_reparto.gd").CLOTHES:
		if actors.has(id): continue
		var courier = preload("res://scripts/npc.gd").new()
		courier.id = id
		actors[id] = courier
		extras.append(courier)
	var count := 0
	for id in actors:
		if id in [a.id,b.id,"goat"]: continue
		count += 1
		var other = actors[id]
		var key: String = g.paseos._pair(a,other)
		for pair in [[a,other],[other,a]]:
			var c := {"a":pair[0],"b":pair[1]}
			stories.choose(c,key,g)
			var author = other if id in ["angelus","juani","venancio"] else a
			if c.a!=author or (c.topic!="che_"+id and not c.topic.ends_with("_frutera_cajal")) or not c.scripted is Array or c.scripted.size()!=4:
				missing.append([id,c.topic])
	t._check(missing.is_empty(),"Chelo has personal dialogue with %d neighbours in either order, plus Basilio. Missing %s"%[count,missing])
	for x in extras: x.free()
