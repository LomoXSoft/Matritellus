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
	p.stories.recent = ["vec_fruta_paseo","vec_espia"]
	p._corro_find()
	p._corro_tick(0.4)
	t._check(p.corrillo_with(a) and p.corrillo_with(b) and b.is_barking() and p.stories.last.get(PAIR)=="vec_tomates","Rivals use a street conversation")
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
			t._check(a.is_barking()!=b.is_barking(),"Only one speaker at a time | "+str(i))
			var shift := Vector3(axis.x,0,axis.y)*(-1.7 if i%2==0 else 1.7)
			await t._view_at(centre-side*6.2+shift+Vector3.UP*0.85,centre,"fruteros_plaza_"+str(i),41.0)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	for i in (1 if t.shots else 4):
		a.tick_bark(p.CORRO_GAP+0.5)
		b.tick_bark(p.CORRO_GAP+0.5)
		p._corro_tick(p.CORRO_GAP+0.5)
	t._check(not p.corrillo_with(a) and not p.corrillo_with(b),"Conversation ends")
	for n in [a,b]:
		t._check(p.strolling(n),"Walk after the conversation | %s, %s, %d nodes"%[n.id,m.outing.get(n.id),n.beat.size()])
	var duo := {"a":a,"b":b}
	p.stories.choose(duo,PAIR,g)
	t._check(duo.a==b and duo.topic!="vec_tomates" and duo.scripted.size()==4,"Basilio starts a different exchange")
	p.stories.recent = previous
	p.stories.last.erase(PAIR)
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
