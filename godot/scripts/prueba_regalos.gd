extends RefCounted

func _end(g) -> void:
	for i in 12:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000.0
		g.dialog_advance()

func _count(items: Array, id: String) -> int:
	for it in items:
		if it.id==id: return it.qty
	return 0

func _indicator(g, n, points: int) -> bool:
	if points==0: return g.floats.is_empty()
	if g.floats.size()!=1: return false
	var label: Label3D = g.floats[0]
	var offset: Vector3 = label.global_position-n.global_position
	var expected := ("+%d" % points) if points>0 else ("−%d" % -points)
	return label.text==expected and label.is_visible_in_tree() and label.modulate.a>0.0 \
		and offset.y>1.0 and Vector2(offset.x,offset.z).length()<0.5

# Optional capture for --window --video-regalos, run with --fixed-fps 30.
var recording := false
var frames := 0

func _moment(t, scene, target: float, title: String) -> void:
	for frame in 350:
		if not is_instance_valid(scene) or scene.elapsed>=target: break
		if recording:
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://../tmp/regalos_video/%04d.jpg"%frames,0.96)
			frames+=1
		else:
			await t.get_tree().physics_frame
	if not t.shots: return
	if not recording: await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_png("res://shots/regalos_"+title+".png")

func _check_stock(t,g,n,stock: Array) -> void:
	const Gifts = preload("res://scripts/regalos.gd")
	const Goods = preload("res://scripts/genero_mercao.gd")
	const Market = preload("res://scripts/mercao.gd")
	const Icons = preload("res://scripts/dibujo_mercao.gd")
	var known := {}
	var valid := true
	for item in Gifts.Tastes.LIKES:
		var price := Market.retail_price(item)
		var good: bool = price>0 and item in stock and Icons.texture(item)!=null
		for prefix in ["inv_n_","inv_d_"]:
			good = good and Loc.TX.has(prefix+item) and Loc.t(prefix+item)!=""
		var lovers := 0
		for who in Gifts.PEOPLE:
			if Gifts.rank(who,item)==0:
				lovers+=1
				known[who]=true
		for who in Gifts.Tastes.LIKES[item]:
			good = good and who in Gifts.PEOPLE and Gifts.rank(who,item)==1
			known[who]=true
		if not good or lovers==0:
			print("Invalid shop gift ",item)
			valid = false
	t._check(valid and known.size()==Gifts.PEOPLE.size(),"New gifts have a seller, price, drawing and fans across the roster")
	var money: int = g.money
	var initial: Dictionary = g.stats.inv.duplicate()
	g.money = 500
	var expected := 500
	var counters := {"chinos":Goods.BAZAAR,"noche":Goods.NIGHT,"frutera_cajal":Goods.GREENS,"mercamona":Goods.GROCERIES}
	for shop_id in counters:
		var shop: Dictionary = g.mostrador.shop(shop_id)
		var paid := not shop.is_empty()
		if paid:
			g.mostrador._window(shop.clerk,shop,g.phase)
			for item in counters[shop_id]:
				if item not in Gifts.Tastes.LIKES: continue
				if item not in shop.goods or item not in g.mostrador.goods_catalog:
					paid=false
					continue
				g.mostrador.input("pick_%d"%shop.goods.find(item))
				g.mostrador.input("accept")
				expected-=Market.retail_price(item)
				paid = paid and _count(g.regalos.items(n),item)==1 and g.money==expected
			g.mostrador.input("back")
		t._check(paid,"Purchase to gift bag at "+shop_id)
	t._check(_count(g.regalos.items(n),"aceite")==0 and _count(g.regalos.items(n),"m_aceite")==1,"Retail oil is separate from the story bottle")
	g.stats.inv = initial
	g.money = money
	g._refresh_counts()

func _variety(who: String, examples: Dictionary) -> bool:
	const Gifts = preload("res://scripts/regalos.gd")
	var key := "rg_more_"+who
	if not Loc.TX.has(key): return false
	for lang in Loc.LANGS:
		var rows: Array = Loc.raw_for(key,lang)
		if rows.size()<2: return false
		for row in rows:
			if row.size()!=Gifts.POINTS.size() or row.has(""): return false
		for tier in Gifts.POINTS.size():
			var replies := [Loc.raw_for("rg_voice_"+who,lang)[tier]]
			for row in rows:
				if row[tier] in replies: return false
				replies.append(row[tier])
	# Mix the five tastes and exercise both a full cycle and a return visit.
	var memory := {}
	var recent := {}
	for day in 8:
		for tier in examples:
			var item: String = examples[tier]
			var reply := Gifts.next_reply(who,item,memory)
			var last: Array = recent.get_or_add(tier,[])
			if reply.is_empty() or reply[0] in last: return false
			last.append(reply[0])
			if last.size()>2: last.pop_front()
	# Switching favourites must introduce each item's own line, then vary it.
	memory.clear()
	var previous := []
	for visit in 3:
		for item in Gifts.PEOPLE[who][0]:
			var reply := Gifts.next_reply(who,item,memory)
			if reply.is_empty() or reply[0] in previous: return false
			if visit==0:
				if who=="vasile" and item=="vino":
					if reply not in Loc.t("vasile_gracias"): return false
				elif reply[0]!=Gifts.reaction(who,item): return false
			previous.append(reply[0])
			if previous.size()>2: previous.pop_front()
	return true

func _check_neighbours(t,g) -> void:
	const Gifts = preload("res://scripts/regalos.gd")
	const Goods = preload("res://scripts/genero_mercao.gd")
	var stock := ["roster","cafe","gaseosa","bocata","kebab","jamon_taper","pollo","pitillo","tabaco"]
	for shop in g.mostrador.shops(): stock.append_array(shop.goods)
	for items in Goods.STALLS.values(): stock.append_array(items)
	_check_stock(t,g,g.fiesta.angelus,stock)
	var profiles := 0
	var favourites := 0
	for who in g.comunidad.roster():
		if who in g.gacha.DOGS: continue
		var key: String = "rg_voice_"+who
		if not Gifts.PEOPLE.has(who) or not Loc.TX.has(key):
			t._check(false,"Missing gift profile for "+who)
			continue
		profiles += 1
		var fav: Array = Gifts.PEOPLE[who][0]
		var hate: Array = Gifts.PEOPLE[who][1]
		var valid := fav.size()>=2 and not hate.is_empty()
		var replies := {}
		for lang in Loc.LANGS:
			var lines: Array = Loc.raw_for(key,lang)
			valid = valid and lines.size()==Gifts.POINTS.size() and not lines.has("")
		for item in fav+hate:
			var tier := Gifts.rank(who,item)
			var line := Gifts.reaction(who,item)
			valid = valid and item in stock and Loc.TX.has("inv_n_"+item) and tier==(0 if item in fav else 4)
			valid = valid and line!="" and not line.begins_with("rg_") and not replies.has(line)
			replies[line] = true
		var seen := {}
		var actor = g.named.get(who)
		for item in stock:
			if item in Gifts.ADULT and is_instance_valid(actor) and actor.is_minor(): continue
			var tier := Gifts.rank(who,item)
			if not seen.has(tier) and Gifts.reaction(who,item)!="": seen[tier] = item
		if not _variety(who,seen): t._check(false,"Gift reply variation for "+who)
		if "tabaco" in hate:
			valid = valid and Gifts.rank(who,"pitillo")==4 and Gifts.rank(who,"cajetilla")==4
		if not valid or seen.size()!=Gifts.POINTS.size():
			t._check(false,"Invalid gift profile for %s (%s)"%[who,seen.keys()])
		favourites += fav.size()
	t._check(profiles==Gifts.PEOPLE.size(),"%d neighbours, %d favourites, varied replies for all five reactions"%[profiles,favourites])

func run(t,g) -> void:
	var gifts = g.regalos
	const Model = preload("res://scripts/objeto_regalo.gd")
	var all_props := true
	for item in Model.Food.keys()+Model.MINIATURES.keys()+Model.PASTIMES+Model.SMALL+Model.DRINKS+["m_agua","m_almortas"]:
		var model = Model.new()
		model.build(item)
		if model.extent.length()<0.25 or model.extent.length()>0.87 or model.wrapped!=(item=="m_almortas"):
			all_props = false
			print("Invalid prop ",item," ",model.extent," ",model.wrapped)
		model.free()
	t._check(all_props,"Real props, normalised grips and wrapped fallback")
	var bag = g.inventario
	var n = g.fiesta.angelus
	g.phase = "free"
	g.clock_hold = true
	g.chavisca = false
	g.dev_trust = false
	g.day_n = 10
	g.weekday = 1
	g.set_time(13.0)
	g.set_rain(false,1e9)
	g.paseos.on = true
	g.fiesta.sync(true)
	g.player.p = Vector2(7000,7000)
	if not g.paseos.out(n): g.paseos.take(n,g.fiesta._town_spot(),false)
	n.away = false
	n.show()
	g.hud.play_ui.show()
	g.player.show()
	var square: Vector2 = g.world.plaza.spot(23.0,28.0)
	g.player.p = square+Vector2(0,1.65)
	g.player.sync()
	g.paseos._put(n,square)
	n.state = "idle"
	n.sync()
	g.hud.toast("")
	g.cam_yaw = 0.0
	g.saffron = 0
	g.stats.inv = {"roster":2,"cafe":1,"m_claveles":1,"m_chocolate":3,"m_pipas":1,"m_tomate":2,"m_pimientos":1,"m_pijama":1,"m_almortas":1,"m_geranio":1,"vino":1,"m_mantecao":1,"m_queso":1,"cajetilla":1,"m_pienso":1}
	g.stats.pitillos = 0
	g.stats.pisto = "fetch"
	g.stats.recao = "give"
	g.stats.recao_cosa = "m_queso"
	g.stats.multiusos = {"want":"tabaco"}
	_check_neighbours(t,g)
	var choices: Array = gifts.items(n)
	t._check(_count(choices,"m_tomate")==1 and _count(choices,"m_pimientos")==0 and _count(choices,"m_queso")==0 and _count(choices,"cajetilla")==0,"Mission quantities reserved")
	var age = n.age_years
	n.age_years = 15
	g.stats.pitillos = 2
	t._check(_count(gifts.items(n),"vino")==0 and _count(gifts.items(n),"pitillo")==0 and _count(gifts.items(n),"cajetilla")==0,"No alcohol or tobacco for minors")
	n.age_years = age
	g.stats.pitillos = 0
	g.comunidad.meet("angelus",true)
	g.folk.meet("angelus")
	g.folk.data.angelus.t = 9
	t._check(not gifts.deliver(n,"movil_propio") and not gifts.deliver(n,"m_pimientos") and not gifts.today("angelus"),"No key items, no reserved items")
	t._check(gifts.offer(n),"Can choose between chat and gift")
	g._ask_pick(2)
	t._check(g.phase=="free" and not gifts.today(n.id) and g._ask==null,"Goodbye cancels without cost")
	g.near_npc = n
	g.interact()
	if g._ask==null:
		print("REGALOS: ",g.phase," ",n.id," ",n.state," ",n.visible," ",n.p," ",g.player.p," ",gifts._can(n))
		t._check(false,"Gift option missing")
		return
	await t._frames(25)
	g.hud.toast("")
	await t._shot("regalos_hablar")
	g._ask_pick(1)
	if not bag.open:
		t._check(false,"Gift bag did not open")
		return
	bag._switch(1)
	bag._ask_drop()
	t._check(bag.tab==0 and bag._pending=="" and not bag.drop_selected(),"Pocket locked")
	await t._shot("regalos_mochila")
	bag.use_selected()
	await t._shot("regalos_confirmar")
	bag._answer(false)
	t._check(not g.folk.data.angelus.has("gift_replies"),"Cancelling does not advance gift dialogue")
	t._check(bag.open and g.stats.inv.roster==2 and not gifts.today("angelus"),"Back keeps gift and allowance")
	bag.use_selected()
	await t._frames(2)
	if t.shots: bag._tap(bag._hit.discard.get_center())
	else: bag._answer(true)
	t._check(g.folk.trust("angelus")==14 and g.stats.inv.roster==1 and gifts.today("angelus"),"Roster +5 once, independent from greetings")
	if g.dlg==null: return
	t._check(g.dlg.lines[0].contains("despiertos"),"Angelus and the world of the awake")
	var exchange = g.dlg.delivery
	recording = t.shots and OS.get_cmdline_user_args().has("--video-regalos")
	if recording: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/regalos_video"))
	t._check(g.dlg.has("offering") and not g.hud.dlg_slot.visible,"Reaction waits for the hand-off")
	await _moment(t,exchange,0.73,"sacar")
	t._check(_indicator(g,n,5),"Roster shows +5 over Angelus")
	await _moment(t,exchange,1.18,"entrega")
	t._check(exchange.prop.visible and exchange.giving.global_position.distance_to(exchange.prop.global_position)<0.31 and exchange.taking.global_position.distance_to(exchange.prop.global_position)<0.31,"Both hands meet the can")
	await _moment(t,exchange,1.92,"recibe")
	if recording:
		await _moment(t,exchange,5.5,"reaccion")
		recording = false
	t._check(not g.dlg.has("offering") and g.hud.dlg_slot.visible and exchange.taking.global_position.distance_to(exchange.prop.global_position)<0.32,"Neighbour holds the gift as the reply starts")
	g.dlg.shown = 10000.0
	g.hud.dlg_text.visible_characters = -1
	t._check(g.floats.is_empty(),"The friendship indicator fades after the hand-off")
	await t._shot("regalos_despiertos")
	t._check(n.is_visible_in_tree() and n.p.distance_to(g.player.p)<3.0,"Neighbour still beside the player")
	_end(g)
	t._check(exchange.finished,"The presentation ends with the reply")
	t._check(not gifts.offer(n) and not gifts.deliver(n,"roster") and g.stats.inv.roster==1,"Cannot gift twice")
	var loaded = g._load_slot(0)
	if loaded!=null: g.folk.restore(loaded.folk)
	t._check(not gifts.deliver(n,"roster") and gifts.known_label("angelus","roster")=="Le encanta","Daily limit survives reloading")
	t._check(loaded!=null and int(loaded.folk.angelus.gift_day)==10 and "roster" in loaded.folk.angelus.gift_known and int(loaded.stats.inv.roster)==1,"Daily limit, discoveries and amount on disk")
	var history: Dictionary = g.folk.data.angelus.get("gift_replies",{}).duplicate(true)
	t._check(history.get("0",[])==["roster"] and gifts.next_reply("angelus","roster",history)[0]!=gifts.reaction("angelus","roster"),"The next gift reply survives a save and reload")
	for id in ["cafe","m_tomate","m_pienso","m_pijama"]:
		g.day_n += 1
		var before: int = g.folk.trust(n.id)
		var points: int = {"cafe":3,"m_tomate":2,"m_pienso":0,"m_pijama":-1}[id]
		t._check(gifts.deliver(n,id) and g.folk.trust(n.id)==before+points and gifts.today(n.id),"%s %+d friendship" % [id,points])
		if g.dlg!=null and g.dlg.has("delivery"):
			var reply = g.dlg.delivery
			await _moment(t,reply,0.73,"indicador_"+id)
			t._check(_indicator(g,n,points),"Indicator matches the actual change for "+id)
			await _moment(t,reply,1.81,"respuesta_"+id)
			t._check(reply.tier==gifts.rank(n.id,id) and not g.dlg.has("offering") and reply.prop.visible and g.paseos._in_dialogue(n),"Holding the gift during the reaction to "+id)
		else:
			t._check(false,"Gift animation missing for "+id)
		_end(g)
	t._check(g.stats.inv.m_tomate==1 and not gifts.today("gachitas"),"Spare tomato only and a separate allowance")
	g.comunidad.meet("gachitas",true)
	t._check(gifts.hint()!="" and gifts.hint()=="" and not gifts.today("gachitas"),"Hint without consuming daily allowance")
	g.menu.open("com_folk")
	var book = g.menu.libreta
	var index: int = book.rows.find_custom(func(r): return r.get("who","")=="angelus")
	book._select(index)
	await t._shot("regalos_ficha")
	book._tap(book.TASTE_BUTTON.get_center())
	t._check(book.taste_page==0,"Discoveries in Comunidad")
	await t._shot("regalos_gustos")
	book._toggle_tastes()
	var levels: Dictionary = book.rows[index].tastes
	t._check(levels.keys()==[0,1,3,4] and gifts.known_label(n.id,"m_tomate")=="","Neutral gifts stay out of tastes and the bag labels")
	t._check([0,1,3,4].map(func(tier): return gifts.label(tier))==["Le encanta","Le gusta","No le gusta","Lo detesta"],"Only descriptive labels")
	levels[1].append_array(["B","C","D"])
	var shortcut := InputEventJoypadButton.new()
	shortcut.button_index = JOY_BUTTON_X
	shortcut.pressed = true
	book.handle(shortcut)
	book._tap(book.BAR.end-Vector2(10,10))
	t._check(book.taste_page==1,"Controller opens tastes and touch pages through discoveries")
	g.menu.close()
	var v = g.vasile
	g.stats.inv.vino = 2
	var trust: int = g.folk.trust("vasile")
	v._give("free")
	_end(g)
	t._check(v.packs()==1 and g.folk.trust("vasile")==trust+5 and v._drunk>0.0 and gifts.today("vasile"),"Wine keeps his reaction and shares the daily limit")
	v._give("free")
	t._check(v.packs()==1 and not gifts.available(v.n,"roster"),"No duplicate through the original wine dialogue")
	g.stats.pisto = "done"
	g.gachitas.dish = 1
	var before_g: int = g.folk.trust("gachitas")
	g.gachitas._choose("free","extra")
	t._check(g.folk.trust("gachitas")==before_g+5 and not gifts.available(g.gachitas.n,"roster"),"Special ingredient uses the same slot")
	_end(g)
	g.day_n+=1
	g.folk.data.angelus.floor = 25
	g.folk.data.angelus.t = 25
	g.stats.inv.m_pijama = 1
	t._check(not gifts.hand_over(n,"m_pijama").is_empty() and g.folk.trust(n.id)==25,"Friendship floor preserved")
	g.day_n+=1
	# Days have passed while testing other people. Rejoin Angelus before opening the bag again.
	g.paseos._put(n,square)
	bag.tab = 1
	if gifts.offer(n):
		g._ask_pick(1)
		await t._shot("regalos_conocido")
		bag.use_selected()
		g.stats.inv.erase("roster")
		bag._answer(true)
		t._check(not gifts.today(n.id) and g.stats.inv.has("m_claveles"),"A disappearing item never gives its replacement")
		bag.close()
		t._check(bag.tab==1 and bag.recipient==null and bag.z_index==0,"Cancelling restores the previous pocket")
	else:
		t._check(false,"Gift option returns tomorrow")
	g.folk.data.gachitas.t = 95
	g.stats.inv.m_almortas = 1
	t._check(not gifts.hand_over(g.gachitas.n,"m_almortas").is_empty() and g.folk.golden("gachitas") and g.stats.get("gc_apron",false),"A gift can still unlock the full trust reward")
	g.hud.toast("")
	g.llamadas.reset()
	g.phone_call = null
	g.hud.phone(false)
	g.stats.inv.m_chocolate = 2
	var prior: int = g.folk.trust(n.id)
	g.paseos._put(n,square+Vector2(5,0))
	t._check(not gifts.deliver(n,"m_chocolate") and g.stats.inv.m_chocolate==2 and not gifts.today(n.id),"Moving beyond reach keeps the item and today's gift")
	g.paseos._put(n,square)
	var started: bool = gifts.deliver(n,"m_chocolate") and g.dlg!=null and g.dlg.has("delivery")
	t._check(started,"Confirm chocolate")
	if not started: return
	var midway = g.dlg.delivery
	await _moment(t,midway,1.16,"chocolate")
	g.dlg = null
	await t._frames(4)
	t._check(not is_instance_valid(midway) and not gifts.deliver(n,"m_chocolate") and g.stats.inv.m_chocolate==1 and g.folk.trust(n.id)==prior+2,"Interrupting cannot duplicate a gift or its points")
	t._check(g.paseos.out(n) and not g.paseos._in_dialogue(n) and not n.away,"Interruption releases the neighbour back to the town routine")
	# The idle frames above can trigger a story call. Keep it out of the remaining model shots.
	g.llamadas.reset()
	g.phone_call = null
	g.hud.phone(false)
	g.day_n+=1
	g.stats.erase("recao")
	g.stats.erase("recao_cosa")
	for example in ["m_agua","m_horchata","m_bocachorizo","m_geranio","m_queso","m_almortas","m_polo","m_sandia","m_rosquillas","m_berenjena"]:
		g.paseos._put(n,square)
		g.stats.inv[example] = 1
		var delivered: bool = gifts.deliver(n,example) and g.dlg!=null and g.dlg.has("delivery")
		t._check(delivered,"Confirmed "+example)
		if delivered:
			await _moment(t,g.dlg.delivery,1.16,example)
			_end(g)
		g.day_n+=1
	t._check(g.hud.handoff==null and g.dlg==null and n.state not in ["down","fly","busy"],"No hand-off left pending")
	var first_level: int = g.folk.trust("angelus")
	if gifts.offer(n):
		g._ask_pick(0)
		t._check(not gifts.today(n.id) and g.folk.trust("angelus")==first_level+3,"Normal chat grants the independent greeting")
	else:
		t._check(false,"Chat option after cancelling")
	if t.shots and OS.get_cmdline_user_args().has("--muestra-regalos"):
		_end(g)
		# Normal chat with Ángelus can open his question menu.
		g._ask = null
		g.talk_npc = null
		g.hud.hide_answers()
		g.hud.dlg_slot.hide()
		n.hide()
		g.day_n+=1
		await _examples(t,g,square)

# Optional screenshots using the actual villagers and their ordinary dialogue camera.
func _examples(t,g,square: Vector2) -> void:
	var examples := {"chiki":"m_chocolate","tiburcia":"m_ajo","facundo":"vino","raimundo":"m_aceitunas",
		"julito":"m_agua","mariajo":"m_pijama","ruz_hijo":"m_claveles","venancio":"cafe","gachitas":"galletas_perro"}
	if OS.get_cmdline_user_args().has("--regalos-nuevos"):
		examples = {"chiki":"m_pinceles","saturnino":"m_patito","facundo":"m_baraja","raimundo":"m_baraja",
			"viuda":"m_pala","gachitas":"m_mortero","abraham":"m_consola","tiburcia":"m_uvas",
			"maximiliano":"m_bolido","gumersindo":"m_tractor","felisa_tesorera":"m_cuaderno"}
	for who in examples:
		var actor = g.named[who]
		var item: String = examples[who]
		var shot: String = item+"_"+who if item in g.regalos.Tastes.LIKES else who
		var original: Vector2 = actor.p
		g.phase = "free"
		g.player.p = square+Vector2(0,1.65)
		g.player.sync()
		g.paseos.take(actor,square,false,true)
		g.paseos._put(actor,square)
		actor.away = false
		actor.show()
		actor.h = 0
		actor.state = "idle"
		actor.sync()
		g.folk.meet(who)
		g.comunidad.meet(who,true)
		g._interrupt_neighbour(actor)
		if who=="maximiliano":
			actor.state = "busy"
			actor.home = square
			g.maximiliano.pose(0,0,0,0)
		g.stats.inv[item] = 1
		if not g.regalos.deliver(actor,item) or g.dlg==null or not g.dlg.has("delivery"):
			t._check(false,"Cannot offer sample to "+who)
			continue
		var scene = g.dlg.delivery
		await _moment(t,scene,1.17,shot+"_entrega")
		await _moment(t,scene,2.1,shot+"_gesto")
		if is_instance_valid(scene):
			g.dlg.shown = 10000.0
			g.hud.dlg_text.visible_characters = -1
			await t._shot("regalos_"+shot)
		t._check(is_instance_valid(scene) and not g.stats.inv.has(item) and g.regalos.today(who),"In-person reaction from "+who)
		if who in ["gumersindo","maximiliano"] and is_instance_valid(scene):
			var offset: Vector3 = scene.prop.global_position-actor.inner.global_position
			var clear: bool = offset.dot(scene.front)>0.42 if who=="maximiliano" else offset.length_squared()-offset.y*offset.y>0.74
			t._check(clear and scene.taking.global_position.distance_to(scene.prop.global_position)<0.36,"Gift clears the torso or basket of "+who)
		if who=="gachitas": t._check(not g.gachitas.spoon.visible,"Gachitas puts away his spoon to take the present")
		_end(g)
		g.paseos._put(actor,original)
