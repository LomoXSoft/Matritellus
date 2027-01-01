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
	var lang := Loc.code()
	# Entering and leaving Japanese notifies the entire town of the locale change.
	# Exercise Loc.t for every scene, switching languages just once per catalogue.
	var scene_keys := Loc.TX.keys().filter(func(k): return String(k).begins_with("cruce_"))
	var complete := true
	for locale in Loc.LANGS:
		Loc.lang = locale
		for key in scene_keys:
			var lines = Loc.t(key)
			if not (lines is Array and lines.size() == 4 and lines.all(func(line): return line is String and not line.strip_edges().is_empty())):
				print("Invalid four-turn scene: ", locale, " ", key)
				complete = false
	Loc.lang = lang
	t._check(complete and scene_keys.size() >= 50, "%d four-turn scenes in each language" % scene_keys.size())
	# Cover all villagers loaded into this town, including off-duty workers.
	var cook = g.named.gachitas
	# Familiar names belong to direct speech only. The boy keeps his full nickname in the Agenda.
	Loc.lang = "es"
	var nicknames := {"alcalde":"Fede","alcaldesa":"Vicky","ecoletas":"Rober","nino_negro":"Enzo"}
	var staff := {"cajera_noche":"Nati la Automática","cajera_mercamona":"Trini la Primera","cajera_masahorro":"Berta la Segunda","dependiente_vet":"Teodoro «El Perrero»","frutera_cajal":"Chelo la Celestina","frutero_zaragoza":"Basilio el Melones","camarero_rize":"Tino «El Cortao»","camarero_onis":"Blas «El Cierres»"}
	for id in staff:
		var actor = g.mostrador.clerks[id]
		t._check(actor==g.named[id] and actor.shown_name()==staff[id] and g.folk_name(id)==staff[id] and g.comunidad.name_of(id)==staff[id],
			"Same name in the shop, street and agenda: "+staff[id])
		nicknames[id] = staff[id].get_slice(" ",0)
	for id in nicknames:
		var public_name: String = g.named[id].shown_name()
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
		if id in g.gacha.DOGS or g.named.has(id):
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
	t._check(varied,"Different Gachitas scenes on repeat crossings in all four age groups")
	g.stats.chismes = []
	g.stats.chismes_pool = []
	# Off-duty couriers are created on demand, separate from their vehicles.
	var actors: Dictionary = g.named.duplicate()
	var extras := []
	for id in preload("res://scripts/descanso_reparto.gd").CLOTHES:
		if actors.has(id): continue
		var walker = preload("res://scripts/npc.gd").new()
		walker.id = id
		actors[id] = walker
		extras.append(walker)
	passer.free()
	var roles := true
	var connections := {}
	for key in s.PAIRS:
		var ids = key.split("|")
		if "gachitas" not in ids:
			for id in ids:
				connections[id] = int(connections.get(id,0))+1
	var isolated := []
	for id in actors:
		if id not in p.NO_CORRO and id not in ["gachitas","goat","katakumba"] and int(connections.get(id,0))<2:
			isolated.append(id)
	t._check(isolated.is_empty(),"Street neighbours with fewer than two named partners besides Gachitas: "+str(isolated))
	for key in s.PAIRS:
		var ids = key.split("|")
		if not actors.has(ids[0]) or not actors.has(ids[1]):
			print("Missing actors: ",key)
			roles = false
			continue
		for i in 2:
			var duo := {"a":actors[ids[i]],"b":actors[ids[1-i]]}
			var live_key: String = p._pair(duo.a,duo.b)
			s.choose(duo,live_key,g)
			if live_key != key or duo.a.id != s.PAIRS[key][0] or duo.scripted.size() != 4:
				roles = false
				print("Wrong scene: ",key," ",live_key," ",duo)
	for walker in extras:
		walker.free()
	t._check(roles,"%d partner scenes put the opener first, regardless of encounter order"%s.PAIRS.size())
	t._check(s.news(g.stats,"","").is_empty() and s.snub("mariajo|ruz_madre",g.stats),"No premature news or reconciliation")
	g.stats.chismes = [{"id":"toalla_heredia","n":1}]
	g.stats.chismes_pool = ["puente"]
	var q: Array = g.stats.chismes.duplicate(true)
	var mums := {"a":g.named.mariajo,"b":g.named.ruz_madre}
	s.choose(mums,p._pair(mums.a,mums.b),g)
	t._check(mums.topic == "merienda" and not s.snub("mariajo|ruz_madre",g.stats),"Mothers remember the truce")
	t._check(s.news(g.stats,"","") == ["toalla_heredia"] and s.news(g.stats,"mariajo","") == ["puente"] and q == g.stats.chismes,"Fresh before older news, no third-person self gossip or spent chances")
	_table_talk(t,g)
	_ring_talk(t,g)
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
	_prop_encounters(t,g,hub,axis)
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
	_counters(t,g,street[0])
	_shifts(t,g)
	_arcade(t,g)
	_shop_walks(t,g)

func _prop_encounters(t,g,hub: Vector2,axis: Vector2) -> void:
	var p = g.paseos
	var sweeper = g.multiusos
	var bets = g.apuestas
	var cast: Array = g.npcs
	var court: String = g.petanca.venue
	var post = sweeper.at
	g.petanca.venue = "barrio"
	sweeper.at = "cementerio"
	for pair in [[bets.n,g.named.rufiano,"vec_empate"],[sweeper.n,g.named.arturito,"vec_bolas"]]:
		var a = pair[0]
		var b = pair[1]
		g.npcs = [a,b]
		_at(a,hub-axis*1.12,0.25)
		_at(b,hub+axis*1.12,0.3)
		a.still = true
		b.still = true
		p.horarios.clear(a.id)
		p.horarios.clear(b.id)
		p._last_t.erase(a.id)
		p._last_t.erase(b.id)
		var key: String = p._pair(a,b)
		p._crossed.erase(key)
		p._pair_t.erase(key)
		if a == bets.n:
			bets.playing = true
			t._check(not p._street_free(a),"A match takes priority over Julianito's chat")
			bets.playing = false
		else:
			sweeper.at = "huelga"
			t._check(not p._street_free(a),"No street turn while seated on strike")
			sweeper.at = "cementerio"
			sweeper._t = 5.0
			sweeper._say_t = 5.0
			sweeper._process(0.1)
		var hand = a.hand_at
		a.hand_at = Vector3(0,1.8,0)
		t._check(not p._street_free(a),"Other hand actions still block "+a.id)
		a.hand_at = hand
		p._corro_find()
		var started: bool = p.corrillo_with(a) and p.corrillo_with(b)
		t._check(started and hand!=null,"Proximity starts a chat with prop in hand: "+a.id)
		if started:
			var c: Dictionary = p._talks.back()
			for i in 4:
				a.tick_bark(3.0)
				b.tick_bark(3.0)
				p._corro_tick(0.01 if i==0 else p.CORRO_GAP)
				if a == sweeper.n:
					sweeper._process(0.1)
			t._check(c.lines==Loc.t("cruce_"+pair[2]) and a.hand_at==hand,"Four lines with prop intact: "+a.id)
			p._corro_tick(4.0)
			t._check(a.state=="idle" and b.state=="idle" and is_equal_approx(a.h,0.25),"Back to the original post: "+a.id)
		if a == sweeper.n:
			sweeper._process(0.1)
			t._check(a.hand_at!=hand and p._street_free(a),"Wenceslao sweeps again")
			sweeper.chase_start("acera")
			t._check(not p._free_for_corro(a.id,a) and not p._street_free(a),"No conversation during a broom chase")
			sweeper._chase_end()
		a.hide()
		b.hide()
	g.npcs = cast
	g.petanca.venue = court
	sweeper.at = post

func _counters(t,g,walker) -> void:
	var p = g.paseos
	g.phase = "free"
	g.indoors = false
	g.chavisca = false
	g.stats.ju_done = true
	g.weekday = 5
	g.clock = 11.0
	p.on = true
	g.mostrador.settle()
	for id in p.stories.COUNTERS:
		var seller = g.named[id]
		var at: Vector2 = seller.p
		var h: float = seller.h
		g.player.p = at+Vector2(sin(h),cos(h))*1.6
		g.player.sync()
		_at(walker,at+Vector2(sin(h),cos(h)),h+PI)
		p.stories.recent.clear()
		var available: bool = p._free_for_corro(id,seller) and p._street_free(seller)
		p.start_corrillo(walker,seller)
		p._corro_tick(0.1)
		var c: Dictionary = p._talks.back()
		t._check(available and c.a==seller and c.get("topic","")==p.stories.COUNTERS[id] and seller.is_barking(),"Shopkeeper opens from post: "+id)
		g.talk_to(seller)
		var sale: bool = not p.corrillo_with(seller) and g._ask!=null and g._ask.from==seller and g._ask.options[0][0]==Loc.t("venta_comprar")
		if sale:
			g._ask_pick(0)
			sale = not g.mostrador.win.is_empty()
			g.mostrador.close()
		t._check(sale and seller.p==at and seller.state=="idle","Shopping interrupts the chat: "+id)
		g.talk_npc = null
		g.phase = "free"
	var waiter = g.named.camarero_rize
	var dj = g.named.marciano
	waiter.tick_bark(30.0)
	p._last_t.erase(waiter.id)
	_at(dj,g.world.rize.marciano_spot,g.world.rize.marciano_h)
	g.player.p = (waiter.p+dj.p)*0.5
	p._corro_find()
	p._corro_tick(0.1)
	t._check(p.corrillo_with(dj) and p.corrillo_with(waiter) and waiter.is_barking(),"Rize waiter and Marciano can hear one another from their actual posts")
	p.interrupt(waiter)
	var j = g.juani
	g.indoors = true
	g.inside_of = g.world.mercamona.tienda
	j._arrive("compras",j._destination("compras"),true)
	g.player.p = g.inside_of.in_spawn
	var ok: bool = j._plan()=="compras"
	for i in 4:
		j.tick(2.81)
		var bubble = j.checkout.label
		ok = ok and is_instance_valid(bubble) and bubble.visible and bubble.text==Loc.t("cruce_vec_difuntos")[i]
	g.indoors = false
	g.inside_of = null
	j.tick(0.01)
	t._check(ok and j.checkout.turn==0,"Juani and cashier on Saturday morning, stop on leaving Mercamona")

func _shifts(t,g) -> void:
	var p = g.paseos
	var shop = g.mostrador
	var posts := {}
	g.dev_blind = true
	g.weekday = 2
	g.clock = 11.0
	g.indoors = false
	g.inside_of = null
	g.chavisca = false
	g.phase = "free"
	p.horarios.reset()
	p._last_t.clear()
	shop.settle()
	for id in p.SHIFT_CLERKS:
		var n = g.named[id]
		posts[id] = n.p
		n.tick_bark(30.0)
		t._check(not n.away and not p.out(n) and p._free_for_corro(id,n)==p.stories.COUNTERS.has(id),"On duty, only outdoor clerks can chat from work: "+id)
	var vet = g.named.dependiente_vet
	g.clock = 14.0
	shop._clerks_tick()
	t._check(p.out(vet) and shop.outing.get(vet.id)=="comida" and not p.out(g.named.cajera_noche),"Vet leaves for lunch while supermarkets stay open")
	var fruit = g.named.frutero_zaragoza
	var waiter = g.named.camarero_onis
	var rize = g.named.camarero_rize
	t._check(shop.outing.get("frutera_cajal")=="bar" and shop.outing.get(fruit.id)=="precios" and shop.shop(fruit.id).slot==posts[fruit.id],"Greengrocers leave, shop and price check stay put")
	var duo := {"a":fruit,"b":g.named.sinai_hijo}
	p.stories.choose(duo,p._pair(duo.a,duo.b),g)
	t._check(duo.topic!="vec_sandia","No sales scenes away from the stall")
	g.clock = 15.5
	shop._clerks_tick()
	t._check(shop.outing.get(waiter.id)=="comida" and not p.out(rize),"Onis lunch during the split shift")
	g.clock = 16.99
	shop._clerks_tick()
	t._check(shop.outing.get(vet.id)=="volver" and not p._free_for_corro(vet.id,vet),"Return before the afternoon shift")
	g.clock = 17.0
	shop._clerks_tick()
	t._check(not p.out(vet) and vet.p==posts[vet.id],"Vet back at the counter")
	t._check(not p.out(fruit) and posts[fruit.id]==fruit.p and shop.outing.get(rize.id)=="bar","Fruit stand reopens as Rize closes")
	g.clock = 18.0
	shop._clerks_tick()
	t._check(not p.out(waiter) and waiter.p==posts[waiter.id],"Onis evening shift")
	g.clock = 0.5
	shop._clerks_tick()
	t._check(shop.outing.get(waiter.id)=="pub","Onis last round after midnight")
	# At half past midnight all eight businesses are closed.
	for id in p.SHIFT_CLERKS:
		var n = g.named[id]
		var free: bool = p.out(n) and not n.away and p._free_for_corro(id,n) and not shop.talk(n)
		t._check(free and Loc.t(id+"_calle") is Array and (p.stories.COUNTERS.has(id) or n.p.distance_to(posts[id])>20.0),"Off duty, street dialogue, no shop: "+id)
	g.weekday = 6
	g.clock = 11.0
	shop._clerks_tick()
	t._check(shop.outing.get("frutera_cajal")=="cristo" and shop.outing.get(fruit.id)=="square","Sunday walks for the two greengrocers")
	var a = g.named.cajera_noche
	var b = g.named.cajera_mercamona
	var c = g.named.cajera_masahorro
	t._check(a.p.distance_to(b.p)<p.CORRO_R and b.p.distance_to(c.p)<p.CORRO_R and a.p!=c.p,"Sunday strolls cross on the square")
	p.start_corrillo(a,b)
	p._corro_tick(0.1)
	t._check(a.is_barking() and p._talks.back().topic=="vec_pitido","Cashiers have their own exchange")
	g.weekday = 0
	g.clock = 9.0
	p.entering(g.world.noche.tienda)
	t._check(not p.out(a) and not p.corrillo_with(b) and a.p==posts[a.id] and p.out(b),"Door fade recalls only the right cashier and ends the conversation")
	g.clock = 10.0
	shop._clerks_tick()
	t._check(shop.outing.get(rize.id)=="barrio" and p.out(rize),"Rize Monday off near home")
	g.clock = 12.0
	shop._clerks_tick()
	t._check(shop.outing.get(rize.id)=="dos_barras" and not p.out(waiter),"Tino heads to Onis while Blas still works")
	g.clock = 10.0
	g.weekday = 1
	shop._clerks_tick()
	for id in p.SHIFT_CLERKS:
		var n = g.named[id]
		t._check(not p.out(n) and n.p==posts[id] and n.still and not n.walker and not n.away and not shop.outing.has(id),"Same actor back on shift: "+id)

func _shop_walks(t,g) -> void:
	var p = g.paseos
	var stores = g.tiendas_ropa
	var station = g.taquilla
	var room = g.world.estacion.dentro
	var restored: bool = g.world.estacion.restored
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.player.p = Vector2(7000,7000)
	p.on = true
	p._last_t.clear()
	g.weekday = 2
	var shops := ["tetoqa","romeral","real_grados","cantos","gruta","pelu","dario","tinf_barberia"]
	var staff := {}
	for id in shops:
		g.world.get(id).dentro.open = true
		p.entering(g.world.get(id).dentro)
		for n in (stores.duo.barbers if id=="gruta" else [stores.clerks[id]]):
			staff[n.id] = n.p
			n.tick_bark(30.0)
	t._check(staff.size()==9 and staff.moda_gruta_juanma!=staff.moda_gruta_josemi,"Nine distinct fashion and salon workers")
	g.set_time(14.5)
	for id in shops:
		g.world.get(id).dentro.open = false
	stores.tick(1.0)
	for id in staff:
		var n = g.named[id]
		t._check(p.out(n) and not n.away and p._free_for_corro(id,n) and not stores.talk(n) and n.p.distance_to(staff[id])>10 and Loc.t(n.lines_key) is Array,"Lunch out, no sales: "+id)
	g.set_time(19.0)
	stores.tick(1.0)
	t._check(g.mostrador.outing.get("moda_gruta_josemi")=="recreativos" and g.mostrador.outing.get("moda_gruta_juanma")=="square","The two barbers go their separate ways")
	g.set_time(11.0)
	for id in shops:
		g.world.get(id).dentro.open = true
		p.entering(g.world.get(id).dentro)
	for id in staff:
		var n = g.named[id]
		t._check(not p.out(n) and n.p==staff[id] and not n.away and not p._free_for_corro(id,n),"Reopen at the right counter or chair: "+id)
	g.world.estacion.set_restored(false)
	station.tick(1.0)
	t._check(station.n.away and station.n2.away,"No shifts at the abandoned station")
	g.world.estacion.set_restored(true)
	for h in [11.0,18.0,22.0,3.0,8.0]:
		g.set_time(h)
		station.tick(1.0)
		var duty = station.n if h>=7 and h<21 else station.n2
		var free = station.n2 if duty==station.n else station.n
		t._check(not duty.away and duty.p==room.clerk_spot and not p.out(duty) and not p._free_for_corro(duty.id,duty) and p.out(free) and not free.away and p._free_for_corro(free.id,free) and Loc.t(free.lines_key) is Array,"One clerk at the window, one outside at "+str(h))
	g.set_time(21.05)
	p.entering(room)
	g.indoors = true
	g.inside_of = room
	station.tick(1.0)
	t._check(station.n2.p==room.clerk_spot and station.relief==station.n and p.corrillo_with(station.n) and p._talks.back().topic=="vec_billete_vuelta","Evening handover with their own exchange")
	g.talk_to(station.n2)
	t._check(not p.corrillo_with(station.n) and g._ask!=null and g._ask.from==station.n2 and g._ask.options.back()[0]==Loc.t("bus_nada"),"Bea interrupts the handover to sell tickets")
	g._ask = null
	g.talk_npc = null
	g.phase = "free"
	g.talk_to(station.n)
	t._check(g._ask==null and g.dlg!=null,"Dorotea chats instead of selling after her shift")
	g.dlg = null
	g.talk_npc = null
	g.phase = "free"
	g.indoors = false
	g.inside_of = null
	station.tick(1.0)
	t._check(p.out(station.n) and not p.corrillo_with(station.n2) and station.n2.p==room.clerk_spot,"The outgoing clerk leaves after handover")
	g.world.estacion.set_restored(restored)

func _arcade(t,g) -> void:
	var rec = g.recress
	g.clock = 18.5
	g.stats.recress = {"stage":"hecho","posters":[]}
	rec.load_state()
	g.indoors = true
	g.inside_of = rec.sala
	rec.sala.approach(rec.sala.in_spawn,true)
	g.pandillas._hall()
	var group = g.pandillas.arcade
	if group:
		g.player.p = group.mid
		var kata = g.named.katakumba
		var start: Vector2 = kata.p
		var ok: bool = group.kata==null
		group.tick(group.ROUND)
		for i in 4:
			var who = kata if i%2==0 else group.members[1]
			if i>0: group.tick(group.GAP+0.001)
			ok = ok and group.kata==kata and who.is_barking() and who._label.text==group.lines[i]
			who.tick_bark(4.0)
		group.tick(group.ROUND-group.elapsed+0.01)
		t._check(ok and group.kata==null and kata.p==start,"Katakumba trades four lines from his cabinet then gives the regulars their turn")
	else:
		t._check(false,"Arcade group missing")
	g.indoors = false
	g.inside_of = null
	g.pandillas._hall()

func _table_talk(t,g) -> void:
	var room = g.world.centro_dia.dentro
	var at: Vector2 = g.player.p
	var visible: bool = room.visible
	room.visible = true
	g.player.p = room.ORIGIN + room.CARDS
	var chat = preload("res://scripts/corrillos.gd").Seated.new()
	var ok := true
	for row in room.TALK:
		for i in 4:
			chat.tick(25.0 if i==0 else 2.81,g,room.guests,room.TALK)
			var actor = room.guests[row[i%2]]
			ok = ok and chat.label!=null and chat.label.visible and chat.label.text==Loc.t("cruce_vec_"+row[2])[i] \
				and chat.label.global_position.is_equal_approx(actor.global_position+Vector3.UP*2.08)
		chat.tick(2.81,g,room.guests,room.TALK)
		ok = ok and chat.label!=null and not chat.label.visible
	t._check(ok,"Four exchanges above the right chairs at the day centre")
	if chat.label!=null: chat.label.queue_free()
	room.visible = visible
	g.player.p = at

func _ring_talk(t,g) -> void:
	var q = g.mazo
	var before := [g.player.p,g.stats.duplicate(true),g.chavisca]
	g.chavisca = false
	g.stats.trapos = "done"
	for stage in ["entradas","ensayo","done"]:
		g.stats.mazo = stage
		g.player.p = q.place(stage)
		var row: Array = q.BOX_OFFICE_CHAT[0] if stage=="entradas" else q.TRAINING_CHAT[0]
		var ok := true
		for i in 4:
			q.tick(2.81)
			var label = q.banter.label
			ok = ok and is_instance_valid(label) and label.visible and label.text==Loc.t("cruce_vec_"+row[2])[i] \
				and label.global_position.is_equal_approx(q.fair.people[row[i%2]].global_position+Vector3.UP*2.08)
		g.player.p = before[0]
		q.tick(0.01)
		t._check(ok and q.banter.turn==0 and q.stage()==stage,"Bullring exchange ends on leaving, no mission change: "+stage)
	q.reset()
	g.stats = before[1]
	g.chavisca = before[2]
