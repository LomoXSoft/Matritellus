extends RefCounted

func _finish(g) -> void:
	for i in 18:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dialog_advance()

func _talk(g,c) -> void:
	g.talk_to(c.n)
	_finish(g)

func run(t,g) -> void:
	g.dev_blind = true
	g.phase = "free"
	g.phone_call = null
	g.hud.phone(false)
	g.dlg = null
	g._ask = null
	g.talk_npc = null
	g.chavisca = false
	# A new Monday, before the first conversation: the map still has his real position.
	g.day_n = 0
	g.weekday = 0
	g.set_time(9)
	var cook = g.gachitas
	cook.schedule()
	var rows = g.mapa_vistas.rows(1).filter(func(r): return r.id=="npc:gachitas")
	print("GACHITAS Monday ",cook.venue," ",cook.n.p," map ",rows)
	t._check(cook.venue=="cook" and not cook.n.away and rows.size()==1 and rows[0].label=="???" and rows[0].p==cook.n.p and g.mapa_vistas.shaded(cook.n),"First morning: Gachitas is on the map as an unknown neighbour")
	g.day_n = 5
	g.weekday = 2
	g.set_time(12)
	g.set_rain(false,1e9)
	g.mostrador.settle()
	if OS.get_cmdline_user_args().has("--pareja"):
		await _pareja(t,g)
		return
	var c = g.gachitas
	t._check(c.n.look.get("earrings")==3 and c.n.look.get("hoop_color")==0xd8dde2,"Gachitas wears one silver hoop")
	var original = preload("res://scripts/perro_dorado.gd").new()
	original.hide()
	g.add_child(original)
	original.pose_at(0.2,1.0,false)
	t._check(original.name=="PerroDorado" and c.dog.name=="Croqueta" and original.legs.size()==4 and c.dog.legs.size()==4,"Original golden and Croqueta have independent models")
	original.queue_free()
	var editor = preload("res://scripts/creator.gd")
	var sel = editor.defaults()
	sel[16] = 2 # Lustre: Hermoso
	sel[2] = 2 # White t-shirt
	var outfit = editor.look(sel)
	t._check(c.n.look.build==outfit.build and c.n.look.top==outfit.top and c.n.look.shirt==outfit.shirt,"Gachitas wears the standard white T-shirt on the creator's Hermoso build")
	var lang = Loc.lang
	var fits := true
	for opt in [0,5,8,12]:
		var options: Array = editor.OPTIONS[opt].values
		var idx: int = options.find(c.LOOK[editor.OPTIONS[opt].key])
		sel[opt] = idx
		fits = fits and idx>=0 and not editor.skipped(opt,idx)
		for locale in ["es","en","pt","br","it","ja"]:
			Loc.lang = locale
			fits = fits and Loc.t("c_values")[opt].size()==options.size()
	Loc.lang = lang
	t._check(fits and editor.clean(sel)==sel,"Four selectable features with matching labels in all creator languages")
	g.paseos.interrupt(c.n)
	c.n.away = true
	c.schedule()
	var sites := []
	var clear := true
	for day in 12:
		var s = c.choose_site(day)
		if not sites.has(s): sites.append(s)
		clear = clear and c.clear_ground(s)
	print("GACHITAS daily ",sites)
	t._check(sites.size()>4 and clear and sites.has(c.PARK),"Room for the fire in different outdoor places")
	t._check(c.venue=="cook" and not c.n.away and c.dish==5,"One outdoor meal")
	g.player.p = c.site + Vector2(0,1.58)
	g.player.sync()
	c._process(0.06)
	t._check(g.marcas.givers().has(c.n),"Map tracks the outdoor cook before the first encounter")
	var money = g.money
	_talk(g,c)
	t._check(g._ask!=null and g.folk.trust(c.ID)==30,"First encounter")
	g._ask_pick(0)
	_finish(g)
	_talk(g,c)
	t._check(c._today("eat") and g.money==money and g.folk.trust(c.ID)==40,"Free meal once per day")
	g._ask_pick(0)
	_finish(g)
	g._ask_pick(0)
	_finish(g)
	t._check(c.active() and g.money==money+5 and c.givers(true).has(c.n),"Errand, five euros in advance")
	var shops := true
	for id in ["frutera_cajal","frutero_zaragoza","mercamona","masahorro","merkocarry"]:
		var shop = g.mostrador.shop(id)
		if shop.is_empty() or shop.clerk==null:
			print("GACHITAS missing ",id)
			shops = false
			continue
		shops = shops and shop.goods.has("m_tomate") and shop.goods.has("m_pimientos") and shop.goods.has("m_calabacin")
		if id.begins_with("frut"):
			t._check(g.mostrador.talk(shop.clerk),"Can trade at "+id)
			g._ask_pick(0)
			g.mostrador.input("pick_%d"%shop.goods.find("m_tomate" if id=="frutera_cajal" else "m_pimientos"))
			g.mostrador.input("accept")
			g.mostrador.input("back")
		else:
			shops = shops and shop.goods.has("m_almortas") and shop.goods.has("m_huevos")
	t._check(shops and c._has("m_tomate")+c._has("m_pimientos")==2 and g.money==money,"Buy the ingredients at the two greengrocers, also stocked at supermarkets")
	_talk(g,c)
	g._ask_pick(0)
	_finish(g)
	t._check(c.done() and c._has("m_tomate")+c._has("m_pimientos")==0 and g.folk.trust(c.ID)==80,"Hand in once, earn 40 friendship")
	t._check(not g.marcas.givers().has(c.n),"Quest marker clears")
	t._check(not c._guests.is_empty(),"Neighbours join the meal")
	for i in 80: c._party_tick(0.1)
	t._check(c._guests.any(func(v): return v.said and v.n.p.distance_to(v.to)<0.1),"A guest walks up and chats")
	c._party_tick(27)
	g.player.p = c.dog.p
	for i in 8: g._find_interaction()
	t._check(g.near_dog==c.dog.d and g.near_npc==null,"The closest interaction belongs to Croqueta")
	c.pet()
	t._check(g.folk.trust(c.ID)==85 and c.dog.d.heart_t>0,"Pet Croqueta")
	c.dog.follow(4,c.n.p,c.dog.p,c.n.p,false,true)
	g.inventario.add_item("galletas_perro")
	c.pet()
	g._ask_pick(1)
	t._check(not g.perros.has_biscuits() and g.stats.get("perros_galletas",0)==1,"Give a biscuit")
	t._check(g.comunidad.met("croqueta") and g.folk.trust("croqueta")==10 and g.gacha.count("croqueta")==0
		and "croqueta" not in g.cartas.recipients(),"Petting and feeding Croqueta unlock her card, not her figure or mail")
	c.dog.follow(4,c.n.p,c.dog.p,c.n.p,false,true)
	c._pat(g.phase,false)
	t._check(g.folk.trust("croqueta")==10 and g.folk.trust(c.ID)==85,"One pet reward per dog and cook each day")
	var first = c.site
	c._plan()
	t._check(first==c.site and c.dish==5,"Reload keeps today's fire and recipe")
	g.day_n += 1
	c.n.away = true
	c.venue = ""
	c.schedule()
	g.player.p = c.site+Vector2(0,1.4)
	g.player.sync()
	c._process(0.08)
	t._check(c.dish==0 and c.venue=="cook","Pisto tomorrow")
	_talk(g,c)
	g._ask_pick(0)
	_finish(g)
	t._check(g.armario_owned()["29"].has(7),"100 friendship triggers reward automatically")
	c.award()
	g.look_sel[29] = 7
	g._apply_look()
	t._check(g.player.look.mandil==c.Chara.GACHITAS,"Wear the gingham apron")
	t._check(g.folk.golden(c.ID) and g.armario_owned()["29"].count(7)==1,"The matching apron once at full friendship")
	g.inventario.add_item("m_calabacin")
	_talk(g,c)
	g._ask_pick(0)
	_finish(g)
	t._check(g.regalos.today(c.ID) and c._has("m_calabacin")==0 and not g.regalos.available(c.n,"m_ajo"),"Extra ingredient for today's pisto")
	g.set_time(20)
	var ch = g.named.chiki
	ch.away = false
	ch.state = "idle"
	ch.aparte = null
	c.n.away = true
	c.venue = ""
	c.schedule()
	t._check(c.venue=="chiki" and c.n.p.distance_to(ch.p)<2.6 and not c.pan.visible and c.dog.p.distance_to(c.n.p)<2.2,"Evening at Chiki's, with dog and without fire")
	g.set_time(23)
	g.player.p = c.PARK
	c.schedule()
	t._check(not c.pan.visible and c.n.away,"No unattended fire at night")
	if t.shots:
		g.phase = "selfshot"
		g.set_time(12)
		c.dish = 1
		c._at(c.PARK,"cook")
		g.player.p = c.PARK+Vector2(0,4)
		g.player.sync()
		g.lights.tick(0.5,c.PARK)
		g.player.hide()
		g.hud.play_ui.hide()
		for label in g.floats: label.hide()
		c.n.show()
		c.n.tick_bark(30)
		c.dog.d.heart_t = 0
		if c.dog.d.heart!=null: c.dog.d.heart.hide()
		c.dog.show()
		c.dog.rotation.y = -0.42
		c.dog.pose_at(0.6,0.0,true)
		c.n.anim(false,0.1,0)
		c._animate(0.15,false)
		var ctr: Vector3 = c.n.global_position+Vector3(0.5,1.05,0.56)
		await t._view_at(ctr+Vector3(1.51,0.85,4.54),ctr,"gachitas_patos",39.0)
		c.dog.rotation.y = -0.22
		c.dog.pose_at(0.04,0.0,true)
		var focus_dog: Vector3 = c.dog.global_position+Vector3(0,0.66,0.14)
		await t._view_at(focus_dog+Vector3(0.35,0.66,3.8),focus_dog,"croqueta_parque",26.0)
		c.dish = 0
		c._at(c.site,"cook")
		g.player.p = c.site+Vector2(-1.54,0.24)
		g.player.h = 0.44
		g.player.sync()
		g.player.show()
		g.player.reset_physics_interpolation()
		g.lights.tick(0.5,c.site)
		c.dog.rotation.y = -0.68
		c.dog.pose_at(1,0.0,true)
		c.n.anim(false,0.1,0)
		c._animate(0.15,false)
		c.n.anim(false,0.1,0)
		c._animate(0.15,true)
		g.player.hide()
		var focus: Vector3 = c.n.global_position+Vector3(0.50,1.01,0.3)
		await t._view_at(focus+Vector3(0.23,0.56,4.23),focus,"gachitas_retrato",34.0)
		g.player.show()
		c._animate(0.15,false)
		ctr = c.n.global_position+Vector3(0,1.11,0.54)
		await t._view_at(ctr+Vector3(0.5,0.89,5.6),ctr,"gachitas_delantal",35.0)
	await _mercao(t,g,c)

func _pareja(t,g) -> void:
	var c = g.gachitas
	var ch = g.named.chiki
	var d = c.tarde
	var p = g.paseos
	g._protest_over = true
	g.side = null
	g.marcas._list.clear()
	g.stats.chiki_tags = 1
	g.stats.pisto = "done"
	var dog = c.dog
	for day in [1,0,2]:
		p.interrupt(ch)
		p.interrupt(c.n)
		g.rondas.bring_home(ch)
		g.day_n = day
		g.set_time(16.6)
		g.player.p = Vector2(7000,7000)
		p.horarios.reset()
		c.n.away = true
		c.schedule()
		g.rondas.sync()
		print("TARDE ",day," ",c.site," ",d.activity," ",g.rondas._at.get("chiki")," ",ch.p," ",ch.state)
		t._check(d.activity==["retrato","pintura","paseo"][day] and d.spot.is_finite() and ch.p.distance_to(d.spot)<0.7,"Chiki joins the cook "+str(day))
		if not d.spot.is_finite(): continue
		g.player.p = c.site+Vector2(2,5)
		g.player.sync()
		# The test jumps from outside the simulation radius. Let her be seen
		# before running the encounter scan, as in the normal NPC update.
		ch.show()
		g.lights.tick(0.5,c.site)
		p._pair_t.erase("chiki|gachitas")
		p._last_t.erase("chiki")
		p._last_t.erase("gachitas")
		c._process(0.01)
		p._corro_find()
		t._check(p.corrillo_with(ch) and p.corrillo_with(c.n),"They stop for a chat")
		if p.corrillo_with(ch):
			var expected: Array = Loc.t(d.conversation())
			var said := []
			for i in 4:
				ch.tick_bark(p.CORRO_GAP)
				c.n.tick_bark(p.CORRO_GAP)
				p._corro_tick(0.06 if i==0 else p.CORRO_GAP)
				var speaker = ch if i%2==0 else c.n
				if speaker.is_barking(): said.append(speaker._label.text)
				if day==1 and i==1:
					t._check(ch._hr.position.y>1.55,"She reaches the brim of his hat")
					if t.shots:
						g.phase = "selfshot"
						c.n.tick_bark(30)
						c._animate(0.01,true)
						c.tarde.straighten(ch,c.n,2.85)
						await _pair_shot(t,g,"sombrero",c.n.position+Vector3(-0.74,1.12,0),Vector3(-0.27,0.65,4.3))
						g.phase = "free"
			t._check(said==expected,"All four murmurs in order")
			p._corro_tick(p.CORRO_GAP+1)
		p._last_t.chiki = g.time
		p._last_t.gachitas = g.time
		for who in [c.n,ch]:
			who.tick_bark(30)
		for i in 120:
			c._process(0.017)
			g.pintadas._process(0.017)
		t._check(d.together and not g.pintadas.exhibiting() and c.pan.visible and c.dog==dog,"Same kitchen and dog, no sale")
		if day==1:
			t._check(g.pintadas.painting_now() and g.pintadas.easel.sku==d.STUDY and g.pintadas.easel.brush.visible,"Painting beside the fire")
		elif day==0:
			t._check(d.sketching and d.book!=null and d.book.visible and not g.pintadas.painting_now(),"Posing for her sketchbook")
		else:
			d.wait = 4
			c._process(0.05)
			var away := false
			for i in 650:
				var v: Vector2 = ch.p.direction_to(ch.home)
				ch.p = ch.p.move_toward(ch.home,0.048)
				ch.position = Vector3(ch.p.x,MapData.foot(ch.p),ch.p.y)
				ch.h = atan2(v.x,v.y)
				ch.sync()
				ch.anim(true,0.03,1.6)
				c._process(0.03)
				if dog.p.distance_to(c.site)>4.0 and d.leg==1 and not away:
					away = true
					if t.shots:
						g.phase = "selfshot"
						await _pair_shot(t,g,"paseo",(dog.position+ch.position)*0.5+Vector3(0,0.85,0),Vector3(0.85,1.28,4.5))
						g.phase = "free"
					g.player.p = dog.p
					c._pat("free",false)
					t._check(ch.is_barking() and ch._label.text==Loc.t("chiki_croqueta")[0],"La Chiki reacts when you pet Croqueta")
					ch.tick_bark(30)
			t._check(away and ch.p.distance_to(d.spot)<0.7 and dog.p.distance_to(c.site)<2.1 and not d.walking,"Out and back with Croqueta")
		if t.shots and day!=2:
			var centre: Vector3 = c.n.position+Vector3(-0.49,1.0,0)
			await _pair_shot(t,g,d.activity,centre,Vector3(-3.05,1.56,-5.92) if day==1 else Vector3(4.3,1.77,3.95))
		g.set_time(19.2)
		c._process(0.6)
		g.pintadas._process(0.1)
		t._check(not d.together and not d.walking and not g.pintadas.painting_now() and (d.book==null or not d.book.visible),"Evening cleanup")
	g.day_n = 3
	g.set_time(17)
	c.n.away = true
	c.schedule()
	t._check(g.rondas.intent("chiki","young_night","")[0]!="con_gachitas","Afternoons apart")

func _pair_shot(t,g,id: String,centre: Vector3,offset: Vector3) -> void:
	g.player.hide()
	g.hud.play_ui.hide()
	for label in g.floats: label.hide()
	await t._view_at(centre+offset,centre,"chiki_"+id,38.0)
	g.player.show()
	g.hud.play_ui.show()

func _mercao(t,g,c) -> void:
	g.phase = "free"
	g.day_n = 8
	g.weekday = 1
	g.set_time(7.5)
	g.stats.bragas = "done"
	var m = g.eventos.get_event("mercao")
	m.recao.quiet = true
	g.eventos.set_paused(false)
	g.player.p = c.PARK
	c.schedule()
	t._check(not c.pan.visible and m.cook_spot.is_finite(),"A gap between stalls, no early sales")
	if not m.cook_spot.is_finite():
		return
	g.set_time(12)
	m.sync(true)
	c.n.away = true
	c.venue = ""
	c.schedule()
	var at: Vector2 = m.cook_spot
	var out := Vector2.DOWN.rotated(-c.heading)
	var right := out.orthogonal()
	g.player.p = at+out*2.15
	g.player.h = atan2(-out.x,-out.y)            # (turned to him, as whoever wants to buy: you talk to the one you face)
	g.player.sync()
	c._process(0.05)
	for i in 8: g._find_interaction()
	t._check(g.near_npc==c.n,"Customers can reach Gachitas from the aisle")
	print("Gachitas market ",at," h=",c.heading," by ",m.stalls.filter(func(s):return at.distance_to(s.p)<7).map(func(s):return s.id))
	t._check(c.venue=="mercao" and c.n.p.distance_to(at)<0.1 and c.pan.visible and c.crates.visible and c.dog.visible and m.seller("gachitas")==null,"One unofficial cook with dog, crates and fire")
	t._check(m.stalls.all(func(s):return at.distance_to(s.p)>4.4) and m.bins.all(func(b):return at.distance_to(b.p)>3.2),"No overlap with traders or bins")
	g.money = c.PRICE-1
	var before: int = g.comida.today()
	_talk(g,c)
	t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("gc_buy")%[c.recipe(),c.PRICE],"The menu sells the dish on the fire")
	g._ask_pick(0)
	_finish(g)
	t._check(g.money==c.PRICE-1 and g.comida.today()==before and not c._today("eat"),"Not enough money, no meal")
	g.money = 12
	var sales := int(g.stats.get("mercao",0))
	for i in 2:
		_talk(g,c)
		g._ask_pick(0)
		_finish(g)
	t._check(g.money==12-2*c.PRICE and g.comida.today()==before+2 and c._today("eat") and g.stats.get("mercao")==sales+2,"Two paid servings count as meals and market sales")
	var plate = c.dish
	c._plan()
	t._check(c.dish==plate and c.pan.recipe==plate,"Same dish after a reload")
	if t.shots:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		for label in g.floats: label.hide()
		g.lights.tick(0.5,at)
		c.n.tick_bark(30)
		c.n.h = c.heading
		c.n.anim(false,0.1,0)
		c._animate(0.15,false)
		c.dog.reset_at(at+c.DOG_OFFSET.rotated(-c.heading),at+out*2.7)
		c.dog.pose_at(1,0.0,true)
		var center: Vector3 = c.n.global_position+Vector3(out.x,0, out.y)*0.45+Vector3.UP*1.03
		var forward := Vector3(out.x,0,out.y)
		var side := Vector3(right.x,0,right.y)
		await t._view_at(center+forward*5.25+side*0.88+Vector3.UP*1.04,center,"gachitas_mercao",36.0)
		await t._view_at(center+forward*8.6+side*2.9+Vector3.UP*5.7,center,"gachitas_hueco",54.0)
		g.phase = "free"
		g.player.show()
	g.set_time(22.5)
	c.schedule()
	t._check(c.venue=="mercao","Tuesday dinner at the market")
	_talk(g,c)
	g.set_time(23)
	g._ask_pick(0)
	_finish(g)
	g.player.p = c.PARK
	c.schedule()
	t._check(g.money==12-2*c.PRICE and not c.pan.visible and not c.crates.visible,"Closing while the offer is open cancels the sale and packs up")
	g.day_n += 7
	g.set_time(11)
	c._plan()
	t._check(c.dish!=plate,"Menu changes between Tuesdays")
