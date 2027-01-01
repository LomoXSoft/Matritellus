extends RefCounted
## Asuntos propios. The journal keeps the interviews and the bench collection
## point, never a reference to a van or a node in a previous game.
const V := "alcaldesa"
const PEOPLE := ["maruja","ecoletas","gachitas","tiburcia"]
const PRICE := 25
const Seats = preload("res://scripts/asientos.gd")
const Stage = preload("res://scripts/banco_maruja.gd")
var G
var stage
var before := "play"
var van
var street
var goods: Array = []
var last_stop := Vector2.INF
var next_check := 0.0

func _init(game):
	G = game
	stage = Stage.new(game)

func active() -> bool:
	return G.side!=null and G.side.get("id")=="asuntos"

func done() -> bool:
	return G.stats.get("asuntos_fin",false)

func available() -> bool:
	return G.stats.has("asuntos_paso") or (G.recress!=null and G.recress.done() and G.folk.trust(V)>=40)

func givers(free_hands: bool) -> Array:
	if done() or G.chavisca or G.coop or MapData.town!="" or not G.named.has(V): return []
	if active():
		var id := _person()
		return [G.named[id]] if id!="" and not G.named[id].away else []
	if free_hands and available() and not G.named[V].away:
		return [G.named[V]]
	return []

func _can_call() -> bool:
	return not done() and not G.stats.has("asuntos_paso") and not G.stats.get("asuntos_aviso",false) \
		and not G.chavisca and not G.coop and MapData.town=="" and G.clock>=9 and G.clock<21 \
		and G.side==null and not G.in_mission() and available()

func phone() -> void:
	if done():
		stage.seat_maruja()
		return
	if G.phase not in ["free","play"] or G.phone_call!=null or G.dlg!=null or G.time<next_check: return
	next_check = G.time+1.0
	if _can_call() and not G.llamadas.pending(V):
		G.llamadas.ring({"npc":V,"lines":"as_call","plain":true,"free_hands":true,
			"valid":_can_call,"question":_question})

func _question() -> void:
	before = G.phase
	G.stats["asuntos_aviso"] = true
	G.ask(null,G.named[V].shown_name(),Loc.t("as_secreto"),[
		[Loc.t("as_depende"),_intro.bind(true)],[Loc.t("as_luego"),_decline]])

func _decline() -> void:
	if G.phone_call!=null and G.phone_call.npc==V: G._hang_up()
	_back()
	G._save(G.save_si)

func _back() -> void:
	G.talk_npc = null
	G.phase = before

func offer(n) -> bool:
	if G.phase not in ["free","play"] or G.in_car!=null or G.chavisca or G.phone_call!=null: return false
	if active():
		if G.side.stage=="pistas" and n.id in _left():
			_speak(n,Loc.t("as_"+n.id),_heard.bind(n.id))
			return true
		if G.side.stage=="volver" and n.id==V:
			_speak(n,Loc.t("as_devolver"),_step.bind("banco"))
			return true
		return false
	if n.id!=V or G.side!=null or G.in_mission() or G.comida.faint!=null: return false
	before = G.phase
	if done():
		if G.stats.get("asuntos_paris",false): return false
		G.stats["asuntos_paris"] = true
		_speak(n,Loc.t("as_paris"),_back)
		return true
	if givers(true).is_empty(): return false
	var resume: bool = G.stats.has("asuntos_paso")
	G.ask(n,n.shown_name(),Loc.t("as_retomar" if resume else "as_secreto"),[
		[Loc.t("as_titulo" if resume else "as_depende"),_resume if resume else _intro.bind(false)],
		[Loc.t("jg_charlar"),_chat.bind(n)],[Loc.t("jg_adios"),_back]])
	return true

func _chat(n) -> void:
	_back()
	G._chat(n,{})

func _speak(n,lines,after: Callable) -> void:
	G.phase = "talking"
	G.talk_npc = n
	G.say(n.shown_name(),lines,n.voice,after,n)

func _intro(by_phone: bool) -> void:
	if by_phone:
		G.say(G.named[V].shown_name(),Loc.t("as_inicio"),G.named[V].voice,_start)
	else:
		_speak(G.named[V],Loc.t("as_inicio"),_start)

func _start() -> void:
	if G.phone_call!=null and G.phone_call.npc==V: G._hang_up()
	G.llamadas.forget(V)
	G.stats["asuntos_paso"] = "pistas"
	G.stats["asuntos_vistos"] = []
	_resume()

func _resume() -> void:
	_back()
	if G.side!=null or done(): return
	G.side = {"id":"asuntos","stage":"","who":"asuntos"}
	G.hud.show_card(Loc.t("as_titulo"),"")
	_step(G.stats.asuntos_paso)

func _left() -> Array:
	return PEOPLE.filter(func(id): return id not in G.stats.get("asuntos_vistos",[]))

func _person() -> String:
	if G.side.stage=="volver": return V
	if G.side.stage!="pistas": return ""
	var remaining := _left()
	for id in remaining:
		if not G.named[id].away: return id
	return remaining[0] if not remaining.is_empty() else ""

func _heard(id: String) -> void:
	if not active(): return
	if id not in G.stats.asuntos_vistos: G.stats.asuntos_vistos.append(id)
	if _left().is_empty():
		G.say(Loc.t("expo_think"),Loc.t("as_deduccion"),"",_step.bind("recress"))
	else:
		_step("pistas")

func _step(s: String) -> void:
	if not active(): return
	_back()
	G.side.stage = s
	# On foot again after a reload, the same purchase waits for collection.
	G.stats.asuntos_paso = "cargar" if s=="llevar" else s
	street = null
	_clear_goods()
	if s=="recress":
		goods.append(stage.folder(G.recress.sala))
	elif s=="banco":
		for shop in G.muebles.shops.values():
			goods.append(stage.display(shop.dentro,PRICE))
	elif s=="cargar":
		goods.append(stage.parcel(_pickup()))
	show()
	G.marcas.sync_hours()
	G._save(G.save_si)

func objective() -> String:
	if done(): return Loc.t("log_done")
	if not active(): return Loc.t("as_retomar" if G.stats.has("asuntos_paso") else "as_disponible")
	match G.side.stage:
		"pistas":
			var id := _person()
			return Loc.t("as_obj_pistas") % [G.stats.asuntos_vistos.size(),G.named[id].shown_name()]
		"recress": return Loc.t("as_obj_recress") % [int(G.recress.OPENS),int(G.recress.SHUTS)]
		"banco": return Loc.t("as_obj_banco") % PRICE
		"llevar":
			if G.in_car!=van and is_instance_valid(van) and van.p.distance_to(stage.at)>12: return Loc.t("as_subir")
	return Loc.t("as_obj_"+G.side.stage)

func _shop_at() -> Vector2:
	var best := Vector2.INF
	for shop in G.muebles.shops.values():
		var p: Vector2 = shop.dentro.out_spawn
		if p.distance_squared_to(G.player.p)<best.distance_squared_to(G.player.p): best = p
	return best

func _pickup() -> Vector2:
	var saved: Array = G.stats.asuntos_recogida
	return Vector2(saved[0],saved[1])

func show() -> void:
	if not active(): return
	var id := _person()
	var p := Vector2.INF
	var light := false
	if id!="":
		p = G.named[id].p
	else:
		match G.side.stage:
			"recress": p = G.recress.sala.door_out
			"banco": p = _shop_at()
			"cargar":
				p = _pickup()
				light = true
			"llevar":
				p = van.p if is_instance_valid(van) and G.in_car!=van and van.p.distance_to(stage.at)>12 else stage.at
				light = true
	last_stop = p
	G.hud.set_objective(G._tag(),objective())
	G.set_target(p if p.is_finite() else null,light)
	if id!="": G.target_follow = G.named[id]

func tick(_pp: Vector2) -> void:
	if G.side.stage=="llevar":
		if not is_instance_valid(van) or not van in G.cars or van.hp<=0:
			van = null
			_step("cargar")
			G.hud.toast(Loc.t("as_perdida"),5.0)
		elif (G.in_car==van or van.p.distance_to(stage.at)<=12)!=(last_stop==stage.at):
			show()
	elif G.side.stage=="pistas" and G.target_follow!=G.named[_person()]:
		show()

func _store():
	if G.indoors:
		for shop in G.muebles.shops.values():
			if G.inside_of==shop.dentro and G.player.p.distance_to(stage.display_at(shop.dentro))<2.1: return shop.dentro
	return null

func _bench():
	for b in Seats.street_benches(G):
		if not is_instance_valid(b) or not b is RigidBody3D or not b.freeze or b.collision_layer==0: continue
		var p: Vector2 = b.get_meta("p")
		if p.distance_squared_to(G.player.p)>2.7 or b.has_meta("keep") or b.has_meta("on_knock"): continue
		if not Seats._taken(p,G): return b
	return null

func here() -> bool:
	if not active() or G.phase not in ["free","play"] or G.dlg!=null or G.in_car!=null or not G.sitting.is_empty() or G.cine_lock: return false
	match G.side.stage:
		"recress": return G.indoors and G.inside_of==G.recress.sala and G.player.p.distance_to(G.recress.sala.seat_other)<2.35
		"banco":
			if G.indoors: return _store()!=null
			street = _bench()
			return street!=null
		"cargar": return not G.indoors and G.player.p.distance_to(_pickup())<2.25
		"llevar": return not G.indoors and G.player.p.distance_to(stage.at)<2.4
	return false

func prompt() -> String:
	return Loc.t("as_robar" if G.side.stage=="banco" and not G.indoors else "as_usar_"+G.side.stage)

func interact() -> void:
	if not here(): return
	match G.side.stage:
		"recress":
			G.ask(null,Loc.t("as_carpeta"),Loc.t("as_abrir"),[
				[Loc.t("as_leer"),_read],[Loc.t("as_guardar"),_step.bind("volver")]])
		"banco":
			if G.indoors:
				G.ask(null,Loc.t("as_banco"),Loc.t("as_comprar") % PRICE,[
					[Loc.t("as_pagar") % PRICE,_buy.bind(_store())],[Loc.t("as_luego"),_back]])
			else:
				G.ask(null,Loc.t("as_banco"),Loc.t("as_ajeno"),[
					[Loc.t("as_robar"),_steal],[Loc.t("as_sentarse"),_sit],[Loc.t("as_luego"),_back]])
		"cargar": _load(_pickup())
		"llevar":
			if not is_instance_valid(van) or van.p.distance_to(stage.at)>12:
				G.hud.toast(Loc.t("as_furgo"),4.0)
			elif G.police.chasing:
				G.hud.toast(Loc.t("as_pitufos"),4.0)
			else:
				G.phase = "talking"
				G.side.stage = "acto"
				G.set_target(null,false)
				stage.opening(_finish)

func _read() -> void:
	G.stats["asuntos_leida"] = true
	G.say(Loc.t("as_carpeta"),Loc.t("as_promesas"),"",_step.bind("volver"))

func _buy(room) -> void:
	_back()
	if not active() or G.side.stage!="banco" or _store()!=room: return
	if G.money<PRICE:
		G.hud.toast(Loc.t("as_suelto"),3.0)
		return
	G.money -= PRICE
	G._refresh_counts()
	var p: Vector2 = room.out_spawn
	G.stats["asuntos_recogida"] = [p.x,p.y]
	_step("cargar")

func _sit() -> void:
	_back()
	var seat := Seats.near(G.player.p,G,1.7)
	if not seat.is_empty(): G.sit_down(seat)

func _van_at(p: Vector2):
	var best = null
	var dist := 12.0
	for car in G.cars:
		if is_instance_valid(car) and car.kind in ["z15","kokas"] and car.hp>0 and car.riders[0].is_empty() and car.vel.length()<0.5 and car.p.distance_to(p)<dist:
			best = car
			dist = car.p.distance_to(p)
	return best

func _steal() -> void:
	_back()
	if not active() or G.side.stage!="banco" or not is_instance_valid(street) or _bench()!=street: return
	var p: Vector2 = street.get_meta("p")
	var taken = street
	if not _load(p): return
	G.props._knock(taken,Vector3.ZERO)
	G.props._tidy(taken,int(taken.get_meta("knocks")))
	if G.police.muted or G.police_off(): return
	for e in G.traffic.list:
		if e.car.kind=="pitufo" and G.police._can_see(e.car,p):
			G.traffic.list.erase(e)
			G.police.spotted(e.car,p,"as_visto")
			return
	for e in G.police.cops:
		if G.police._can_see(e.car,p):
			G.police.add_heat(100,true)
			return

func _load(p: Vector2) -> bool:
	van = _van_at(p)
	if van==null:
		G.hud.toast(Loc.t("as_furgo"),4.0)
		return false
	G.stats["asuntos_recogida"] = [p.x,p.y]
	_step("llevar")
	return true

func _finish() -> void:
	if not active() or G.side.stage!="acto" or done(): return
	G.stats["asuntos_fin"] = true
	for k in ["asuntos_paso","asuntos_vistos","asuntos_recogida"]: G.stats.erase(k)
	abort()
	G.money += 50
	G.add_pc(3,true)
	G.folk.add(V,15)
	G.folk.add("maruja",10)
	var owned: Array = G.armario_owned()["14"]
	var reward: int = preload("res://scripts/creator.gd").vicky_index
	if reward not in owned: owned.append(reward)
	G._refresh_counts()
	G.chismes.mission_over("asuntos")
	if not G.diario.has_issue("asuntos"): G.diario.publish("asuntos")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
	Sfx.jingle([523,659,784,1047],0.1)

func _clear_goods() -> void:
	for node in goods:
		if is_instance_valid(node):
			node.hide()
			node.queue_free()
	goods.clear()

func abort() -> void:
	_clear_goods()
	stage.close()
	if not active(): return
	G.side = null
	van = null
	street = null
	_back()
	G.set_target(null,false)
	G.marcas.sync_hours()

func restore() -> void:
	next_check = 0.0
	stage.restore(done())
