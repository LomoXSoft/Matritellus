extends RefCounted

const PAIR := "camarero_onis|camarero_rize"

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
	var a = g.named.camarero_rize
	var b = g.named.camarero_onis
	for n in [a,b]:
		var shop: Dictionary = m.shop(n.id.trim_prefix("camarero_"))
		var place: String = g.comunidad.neighbour_area(n.id,true,{})
		t._check(g.comunidad.in_guide(n.id) and place==("Cafetería Rize" if n==a else "Onis Café") and
			g.gacha.FIGURES.find(n.id)==(117 if n==a else 118),"Agenda and figure | "+n.id+" · "+place)
		for near in [true,false]:
			for day in 7:
				g.weekday = day
				g.day_n = day
				g.player.p = far
				g.set_time(11.0)
				m.settle()
				t._check(m.at_work(shop)==(n==b or day!=0),"Morning | %s %d"%[n.id,day])
				var start := 15.5
				if n==a:
					start = [12.0,17.0,17.0,19.0,23.0,23.0,19.0][day]
				g.set_time(start)
				g.time += 4.0
				var plan: Array = m._plan(n.id)
				var kind: String = plan[0]
				var end: float = plan[1]
				var elapsed := 0
				var reached_at := -1
				var target: Vector2 = m._walk_to(kind,n.id,g._pavement(m.posts[n.id]))
				var stop := 18.0 if n==b else (end+24 if end<start else end)
				var budget := roundi((stop-start)*g.day_seconds/24.0)
				while elapsed<budget:
					g.player.p = n.p+Vector2(3,0) if near else far
					m.off_shift(n,null,m.open(shop),false)
					if reached_at<0 and m._arrived.has(n.id) and m.outing.get(n.id)==kind and n.p.distance_to(target)<(0.65 if day==0 else 3.0):
						reached_at = elapsed
						if n==a: break
					sim._step(n)
					elapsed += 1
					g.time += 1.0
					g.clock += 24.0/g.day_seconds
					if g.clock>=24.0:
						g.clock -= 24.0
						g.weekday = (day+1)%7
						g.day_n += 1
				var label := "%s day %d %s near=%s in %ds, %ds left"%[n.id,day,kind,near,reached_at,budget-reached_at]
				t._check(reached_at>=0 and budget-reached_at>=sim.h.VISIT and p.out(n) and not m.at_work(shop),label)
				if n==b:
					t._check(n.p.distance_to(p.walk_spot(n))<3.0,"Return | "+label)
					g.set_time(18.0)
					m._clerks_tick()
					t._check(m.at_work(shop) and n.p.distance_to(m.posts[n.id])<0.2,"Sales resume | "+label)
	g.weekday = 0
	g.set_time(16.0)
	g.player.p = far
	m.settle()
	p.horarios.reset()
	m._clerks_tick()
	var gap: float = a.p.distance_to(b.p)
	t._check(gap>1.0 and gap<p.CORRO_R and p.out(a) and p.out(b),"Monday meeting | "+str(gap))
	g.player.p = a.p+Vector2(4,0)
	for n in [a,b]:
		n.visible = true
		n.tick_bark(30.0)
		n.sync()
	var previous: Array = p.stories.recent.duplicate()
	p.stories.recent = ["vec_dos_barras"]
	p._corro_find()
	p._corro_tick(0.4)
	t._check(p.corrillo_with(a) and p.corrillo_with(b) and b.is_barking() and p.stories.last.get(PAIR)=="vec_dos_cafes","Rivals discuss their coffee")
	if t.shots and p.corrillo_with(a):
		g.phase = "selfshot"
		g.player.sync()
		g.hud.play_ui.hide()
		g.player.hide()
		var centre: Vector3 = (a.global_position+b.global_position)*0.5+Vector3.UP*1.52
		var side: Vector2 = g.world.salv_bar.out_of
		g.lights.tick(0.5,a.p)
		for i in 4:
			if i>0:
				a.tick_bark(p.CORRO_GAP)
				b.tick_bark(p.CORRO_GAP)
				p._corro_tick(p.CORRO_GAP)
			await t._view_at(centre+Vector3(side.x*5,1.05,side.y*5),centre,"camareros_onis_"+str(i),42.0)
		g.player.show()
		g.hud.play_ui.show()
		g.phase = "free"
	for i in (1 if t.shots else 4):
		a.tick_bark(p.CORRO_GAP+0.5)
		b.tick_bark(p.CORRO_GAP+0.5)
		p._corro_tick(p.CORRO_GAP+0.5)
	t._check(not p.corrillo_with(a) and not p.corrillo_with(b),"Conversation ends")
	p.stories.recent = previous
	p.stories.last.erase(PAIR)
	g.chavisca = true
	g.player.p = far
	m._clerks_tick()
	t._check(m.at_work(m.shop("rize")) and m.at_work(m.shop("onis")),"Both bars serve in Golismeo")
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
