extends RefCounted

func _at(n, pos: Vector2, heading: float) -> void:
	n.away = false
	n.visible = true
	n.state = "idle"
	n.still = false
	n.walker = false
	n.p = pos
	n.home = pos
	n.h = heading
	n.tick_bark(30.0)
	n.sync()
	n.reset_physics_interpolation()

func run(t,g) -> void:
	g.phase = "free"
	g.phone_call = null
	g.hud.phone(false)
	g.dlg = null
	g.talk_npc = null
	g._ask = null
	var p = g.paseos
	var s = p.stories
	var lang := String(Loc.lang)
	var count := 0
	var complete := true
	for key in Loc.TX:
		if not String(key).begins_with("cruce_"):
			continue
		count += 1
		for locale in ["es","en","pt","br","it","ja"]:
			Loc.lang = locale
			var lines = Loc.t(key)
			complete = complete and lines is Array and lines.size() == 4 and lines.all(func(line): return not line.is_empty())
	Loc.lang = lang
	t._check(complete and count >= 50, "%d four-turn scenes in each language" % count)
	# Cover all villagers loaded into this town, including off-duty workers.
	var cook = g.named.gachitas
	# Familiar names belong to direct speech only. The boy keeps his full nickname in the Agenda.
	Loc.lang = "es"
	var nicknames := {"alcalde":"Fede","alcaldesa":"Vicky","ecoletas":"Rober","nino_negro":"Enzo"}
	for id in nicknames:
		# Virginia only spawns during the Recress scene. Check her public name
		# from the same translation key until the actor exists.
		var public_name: String = Loc.t("n_alcaldesa") if id=="alcaldesa" and not g.named.has(id) else g.named[id].shown_name()
		var familiar: String = p.address(public_name,id)
		var greeting: String = Loc.t("cruce_gc_"+id)[0]
		t._check(familiar == nicknames[id] and greeting.contains("{otro}") and public_name != familiar,
			"Gachitas calls %s by the familiar name %s" % [public_name,familiar])
	t._check(g.named.nino_negro.shown_name() == "Niño Negro Gordo de Pueblo", "Enzo keeps his full nickname on screen")
	Loc.lang = lang
	var missing := []
	var neighbours := 0
	for id in g.named:
		if id in ["gachitas","goat"]:
			continue
		neighbours += 1
		var neighbour = g.named[id]
		var key_gc: String = p._pair(cook,neighbour)
		var scene: String = "gc_" + id
		var row: Array = s.PAIRS.get(key_gc,["gachitas",scene])
		var seen := []
		# One meeting per scene, and at least one from each side: every scene of the pair has to come up.
		for turn in maxi(2,row.size()-1):
			var talk := {"a":cook if turn%2==0 else neighbour,"b":neighbour if turn%2==0 else cook}
			s.choose(talk,key_gc,g)
			if talk.a.id!=row[0] or talk.topic not in row.slice(1) or not talk.scripted is Array or talk.scripted.size()!=4:
				missing.append(id)
			seen.append(talk.topic)
		if scene not in seen or not row.slice(1).all(func(one): return one in seen):
			missing.append(id)
	t._check(missing.is_empty(),"Gachitas has personal scenes for %d neighbours in either order. Missing %s" % [neighbours,missing])
	var passer = preload("res://scripts/npc.gd").new()
	var figures := preload("res://scripts/gacha.gd").FIGURES.duplicate()
	figures.append_array(["madre_alcalde","comentarista","repartidor"])
	var specials := []
	for id in figures:
		if id=="rodolfo" or g.named.has(id):
			continue
		passer.id = id
		var duo := {"a":passer,"b":cook}
		s.choose(duo,p._pair(passer,cook),g)
		if duo.a!=cook or duo.topic!="gc_"+id:
			specials.append(id)
	t._check(specials.is_empty(),"Special appearances also have a scene. Missing %s" % [specials])
	passer.id = ""
	var varied := true
	for age in s.GACHITAS_STREET:
		passer.age_group = age
		var prev := ""
		for i in 4:
			var chat := {"a":passer if i%2 else cook,"b":cook if i%2 else passer}
			s.choose(chat,"#test_"+age+"|gachitas",g)
			varied = varied and chat.a==cook and chat.topic in s.GACHITAS_STREET[age] and chat.topic!=prev
			prev = chat.topic
	passer.free()
	t._check(varied,"Different Gachitas scenes on repeat crossings in all four age groups")
	g.stats.chismes = []
	g.stats.chismes_pool = []
	var roles := true
	for key in s.PAIRS:
		var ids = key.split("|")
		for i in 2:
			var duo := {"a":g.named[ids[i]],"b":g.named[ids[1-i]]}
			var live_key: String = p._pair(duo.a,duo.b)
			s.choose(duo,live_key,g)
			if live_key != key or duo.a.id != s.PAIRS[key][0] or duo.scripted.size() != 4:
				roles = false
				print("Wrong scene: ",key," ",live_key," ",duo)
	t._check(roles,"All partner scenes put the opener first, regardless of encounter order")
	t._check(s.news(g.stats,"","").is_empty() and s.snub("mariajo|ruz_madre",g.stats),"No premature news or reconciliation")
	g.stats.chismes = [{"id":"toalla_heredia","n":1}]
	g.stats.chismes_pool = ["puente"]
	var q: Array = g.stats.chismes.duplicate(true)
	var mums := {"a":g.named.mariajo,"b":g.named.ruz_madre}
	s.choose(mums,p._pair(mums.a,mums.b),g)
	t._check(mums.topic == "merienda" and not s.snub("mariajo|ruz_madre",g.stats),"Mothers remember the truce")
	t._check(s.news(g.stats,"","") == ["toalla_heredia"] and s.news(g.stats,"mariajo","") == ["puente"] and q == g.stats.chismes,"Fresh before older news, no third-person self gossip or spent chances")
	var spot: Vector2 = MapData.poi("Plaza del Ayuntamiento")
	g.player.p = spot + Vector2(0,5)
	g.player.sync()
	var street: Array = g.npcs.filter(func(n): return n.has_meta("street_index"))
	var a = street[0]
	var b = street[1]
	_at(a,spot-Vector2(1,0),PI/2)
	_at(b,spot+Vector2(1,0),-PI/2)
	a.state = "walk"
	a.tgt = spot+Vector2(6,0)
	a.t = 4.0
	b.walker = true
	b.wpts = [spot-Vector2(7,0)]
	b.wi = 0
	var key: String = p._pair(a,b)
	t._check(p._street_free(a) and p._street_free(b) and p._corro_id(a) != p._corro_id(b),"Two distinct ambient pedestrians")
	t._check(not p._encounter(a,b,key,0.25) and not p._encounter(a,b,key,0.0) and p._crossed.has(key),"25 percent cutoff, no second roll in range")
	b.p += Vector2(5,0)
	p._corro_find()
	b.p -= Vector2(5,0)
	t._check(not p._crossed.has(key) and p._encounter(a,b,key,0.249),"A new crossing rolls again")
	p._crossed.erase(key)
	a.tgt = spot-Vector2(7,0)
	b.wpts = [spot+Vector2(7,0)]
	t._check(not p._encounter(a,b,key,0.0) and not p._crossed.has(key),"Walkers moving apart do not stop")
	a.tgt = spot+Vector2(6,0)
	b.wpts = [spot-Vector2(7,0)]
	t._check(not p._encounter(a,b,"henry|luis",0.15),"Rivals can snub a greeting that would usually pass")
	p._crossed.erase("henry|luis")
	a.phone = true
	t._check(not p._street_free(a),"A phone call has priority")
	a.phone = false
	p.start_corrillo(a,b)
	var c: Dictionary = p._talks.back()
	var ok := true
	for i in 4:
		a.tick_bark(3.0)
		b.tick_bark(3.0)
		p._corro_tick(0.01 if i == 0 else p.CORRO_GAP)
		var n = c.a if i%2 == 0 else c.b
		ok = ok and n.is_barking() and n._label.text == c.scripted[i] and not n._label.text.contains("{otro}")
	t._check(ok and c.lines == c.scripted, "Four alternating bubbles: " + " / ".join(c.lines))
	p._corro_tick(4.0)
	t._check(a.state == "walk" and a.t == 4.0 and a.tgt == spot+Vector2(6,0) and b.state == "idle" and b.walker and b.wpts[b.wi] == spot-Vector2(7,0),"Both routes survive the pause")
	t._check(not p._free_for_corro(p._corro_id(a),a) and p._pair_t.has(key),"Individual and pair cooldowns")
	p.start_corrillo(a,b)
	p._corro_tick(0.1)
	a.state = "down"
	p._corro_tick(0.1)
	t._check(a.state == "down" and b.state == "idle" and not p.corrillo_with(a),"A fall interrupts without overwriting the fall state")
	a.state = "idle"
	p.start_corrillo(a,b)
	p._corro_tick(0.1)
	p.interrupt(b)
	t._check(not p.corrillo_with(a) and not a.is_barking() and not b.is_barking(),"Player can interrupt either side")
	g.phase = "selfshot"
	g.dev_blind = true
	g.set_time(11.25)
	g.set_rain(false,1e9)
	var pl = g.world.plaza
	var hub: Vector2 = pl.spot(0.6,8.75)
	var axis: Vector2 = (pl.spot(1,1)-pl.spot(0,1)).normalized()
	var out := Vector3(-axis.y,0,axis.x)
	g.player.p = hub+Vector2(7,7)
	g.player.sync()
	g.lights.tick(0.5,hub)
	for n in g.npcs:
		if n.p.distance_to(hub)<14:
			n.hide()
	a = g.named.mariajo
	b = g.named.sinai_padre
	_at(a,hub-axis*1.12,atan2(out.x,out.z)+1.2)
	_at(b,hub+axis*1.12,atan2(out.x,out.z)-1.2)
	a.still = true
	b.still = true
	p._corro_find()
	t._check(p.corrillo_with(a) and p.corrillo_with(b),"Live proximity scan finds the couple in the square")
	p._corro_tick(0.1)
	if t.shots:
		g.hud.play_ui.hide()
		g.player.hide()
		var centre: Vector3 = (a.global_position+b.global_position)*0.5+Vector3.UP*1.52
		await t._view_at(centre+out*6.9+Vector3.UP*0.68,centre,"corrillos_heredia",44.0)
		g.player.show()
		g.hud.play_ui.show()
	p.interrupt(a)
	var k = g.named.koke
	var x = g.named.xandro
	g.xandro.venue = "ferial"
	p.start_corrillo(x,k)
	t._check(p._talks.back().scripted == Loc.t("xandro_koke") and p._talks.back().a == k,"Feria dialogue still takes priority")
	p.interrupt(x)
	a.hide()
	b.hide()
	var fran = g.named.ruz_hijo
	_at(cook,hub-axis*1.10,atan2(out.x,out.z)+1.2)
	_at(fran,hub+axis*1.10,atan2(out.x,out.z)-1.2)
	p.start_corrillo(fran,cook)
	var exchange: Dictionary = p._talks.back()
	for i in 4:
		cook.tick_bark(3.0)
		fran.tick_bark(3.0)
		p._corro_tick(0.01 if i==0 else p.CORRO_GAP)
		if t.shots and i==2:
			g.hud.play_ui.hide()
			g.player.hide()
			var focus: Vector3 = (cook.global_position+fran.global_position)*0.5+Vector3.UP*1.48
			await t._view_at(focus+out*6.3+Vector3.UP*0.68,focus,"gachitas_fran",38.0)
			g.player.show()
			g.hud.play_ui.show()
	t._check(exchange.a==cook and exchange.lines==Loc.t("cruce_gc_ruz_hijo"),"Fran asks the cook for discretion, four bubbles in order")
	p.interrupt(cook)
