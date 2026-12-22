extends Node3D
## Las carpas y sus tenderos viven en la misma rama que el alumbrado.
const Booth = preload("res://scripts/caseta_navidad.gd")
const Catalog = preload("res://scripts/catalogo_muebles.gd")
const Goods = preload("res://scripts/genero_mercao.gd")
const Retail = preload("res://scripts/mercao.gd")
const Creator = preload("res://scripts/creator.gd")
const TOYS := ["m_oso","m_pelota","m_muneca"]
const GOODS := {0:Goods.STALLS.dulces,1:["m_queso","m_chorizo","m_aceitunas","m_berenjena"],2:TOYS,6:Goods.STALLS.churros}
const GIFTS := {4:["na_abeto","na_flor"],5:["na_portal","na_velas"]}
const HATS := ["invierno","duende"]
const SITES := [[-23,18.85,0],[-17,18.85,0],[-11,18.85,0],[-5,18.85,0],[-6.6,26,PI/2],[-6.6,31.9,PI/2],[0,36.3,PI],[6,36.3,PI]]
var G
var booths := []
var arch := preload("res://scripts/entrada_mercadillo.gd").new()
var opened := false
var initialized := false

func setup(game,lights) -> void:
	G = game
	global_transform = G.world.plaza.global_transform
	add_child(arch)
	arch.position = Vector3(-25.85,0.06,22.94)
	arch.rotation.y = -PI/2
	arch.build(lights)
	var foot := _local(arch)
	if not G.indoors and G.in_car==null and absf(absf(foot.x)-arch.R)<0.88 and absf(foot.z)<0.88:
		var free := arch.to_global(Vector3(signf(foot.x)*1.38,0,0))
		G.player.p = Vector2(free.x,free.z)
		G.player.sync()
	lights.market_canopy(self)
	for i in SITES.size():
		var pos: Array = SITES[i]
		var b = Booth.new()
		add_child(b)
		b.position = Vector3(pos[0],0.07,pos[1])
		b.rotation.y = pos[2]
		b.build(i,lights)
		booths.append(b)
		# La medianoche del calendario puede montar una carpa sobre el jugador.
		var at := _local(b)
		if not G.indoors and G.in_car==null and absf(at.x)<2.57 and absf(at.z)<1.7:
			var front: Vector3 = b.to_global(Vector3(0,0,2.1))
			G.player.p = Vector2(front.x,front.z)
			G.player.sync()
	tick()

func _local(b) -> Vector3:
	return b.to_local(Vector3(G.player.p.x,global_position.y,G.player.p.y))

func _open() -> bool:
	return G.clock>=11 and G.clock<22

func tick(dt := 0.0) -> void:
	var before := opened
	opened = _open()
	var opening := opened and not before
	var change := opened!=before or not initialized
	initialized = true
	for b in booths:
		if change:
			b.shutter.visible = not opened
			b.display.visible = opened
			if b.table_shape!=null:
				b.table_shape.set_deferred("disabled",not opened)
				var at: Vector3 = _local(b)-b.table_shape.position
				if opening and not G.indoors and G.in_car==null and Vector2(at.x,at.z).length()<0.86:
					var free: Vector3 = b.to_global(b.table_shape.position+Vector3.BACK*1.25)
					G.player.p = Vector2(free.x,free.z)
					G.player.sync()
		if not opened: continue
		b.clerk.tick_bark(dt)
		if b.clerk.p.distance_squared_to(G.player.p)<625:
			b.clerk.idle_tick(dt)
			for visitor in b.customers: visitor.idle_tick(dt)

func near_index() -> int:
	if not G.phase in ["play","free"] or G.indoors or G.in_car!=null or not G.sitting.is_empty(): return -1
	if G.player.p.distance_squared_to(booths[4].clerk.p)>625: return -1
	for i in booths.size():
		if _in_front(i): return i
	return -1

func _in_front(i: int) -> bool:
	var v := _local(booths[i])
	return absf(v.x)<=2.24 and v.z>1.1 and v.z<3.36

func prompt() -> String:
	var i := near_index()
	if i<0: return ""
	return Loc.t("na_stalls")[i] if _open() else Loc.t("na_hours")

func talk() -> void:
	var i := near_index()
	if i<0: return
	if not _open():
		G.hud.toast(Loc.t("na_hours"),3)
		return
	var n = booths[i].clerk
	if GOODS.has(i):
		var catalog := {}
		for id in GOODS[i]:
			catalog[id] = {"name":"inv_n_"+id,"price":Retail.retail_price(id),"units":1}
		G.mostrador._window(n,{"id":"navidad","catalog":catalog,"goods":catalog.keys(),"selling":false,"trade":purchase.bind(i)},G.phase)
		return
	var choices := []
	if GIFTS.has(i):
		for id in GIFTS[i]:
			choices.append(["%s · %d €"%[Catalog.title(id),Catalog.price(id)],_pick.bind(G.phase,i,id)])
	elif i==3:
		for id in HATS:
			var idx: int = Creator.OPTIONS[0]["values"].find(id)
			if not idx in G.armario_owned()["0"]:
				choices.append([Loc.t("c_values")[0][idx]+" · 12 €",_pick.bind(G.phase,i,id)])
	else:
		if G.clock>=13.5:
			choices.append([Loc.t("na_meals")[G.day_n%3]+" · 3 €",_pick.bind(G.phase,i,"meal")])
		choices.append([Loc.t("na_give"),_pick.bind(G.phase,i,"give")])
	choices.append([Loc.t("na_stroll"),_pick.bind(G.phase,i,"")])
	G.ask(n,n.shown_name(),Loc.t("na_chat")[i-3 if i<7 else 3],choices)

func _pick(before: String,i: int,id: String) -> void:
	G.phase = before
	G._input_lock = 0.28
	if id=="" or not _open() or not _in_front(i): return
	if id=="give":
		var choices := []
		for toy in TOYS:
			if int(G.stats.get("inv",{}).get(toy,0))>0:
				choices.append([Loc.t("inv_n_"+toy),_pick.bind(before,i,toy)])
		var n = booths[i].clerk
		if choices.is_empty():
			n.bark(Loc.t("na_empty"),4)
			return
		choices.append([Loc.t("na_stroll"),_pick.bind(before,i,"")])
		G.ask(n,n.shown_name(),Loc.t("na_which"),choices)
		return
	purchase(id,i)

func purchase(id: String,i: int) -> bool:
	if not _open() or not _in_front(i): return false
	var cost := 0
	var hat := -1
	var message := ""
	if GOODS.has(i) and id in GOODS[i]:
		cost = Retail.retail_price(id)
		if cost<=0: return false
	elif GIFTS.has(i) and id in GIFTS[i]:
		if not is_same(G.muebles.state,G.stats.get("muebles")): return false
		cost = Catalog.price(id)
	elif i==3 and id in HATS:
		hat = Creator.OPTIONS[0]["values"].find(id)
		if hat<0 or hat in G.armario_owned()["0"]: return false
		cost = 12
	elif i==7 and id=="meal" and G.clock>=13.5:
		cost = 3
	elif i==7 and id in TOYS:
		if int(G.stats.get("inv",{}).get(id,0))<1: return false
	else:
		return false
	if G.money<cost:
		G.hud.toast_warning(Loc.t("t_vino_no_money")%cost,3)
		return false
	G.money -= cost
	if hat>=0:
		G.armario_owned()["0"].append(hat)
		G.stats.tintes[G._dye_key(0,hat)] = [1 if id=="invierno" else 0]
		message = "na_wardrobe"
	elif GIFTS.has(i):
		var state: Dictionary = G.muebles.state
		state.items.append({"uid":int(state.next),"sku":id,"room":"","x":0,"z":0,"turn":0})
		state.next = int(state.next)+1
		message = "na_home"
	elif i!=7:
		G.inventario.add_item(id)
	elif id=="meal":
		G.comida.eat()
	else:
		G.inventario.remove_item(id)
		message = "na_thanks"
	G._refresh_counts()
	if not G.coop: G._save(G.save_si)
	if message!="": booths[i].clerk.bark(Loc.t(message),3.7)
	return true
