extends RefCounted
## Run with mercao puestos shots cache-casas.
func run(t,g,M,shots: bool) -> void:
	g.weekday = 1
	g.set_time(12.0)
	M.sync(true)
	await t._frames(5)
	var shop = g.mostrador
	var bag = g.inventario
	var catalog = M.Goods
	var missed := []
	var seen := {}
	g.stats.pitillos = 0
	g.stats.inv = {}
	g.money = 5000
	for e in M.people:
		var stall: String = e.txt
		if not catalog.STALLS.has(stall):
			if M.fitting(stall,g.day_n).is_empty():
				missed.append(stall)
			continue
		M._counter(e.n,stall,false,"free")
		if shop.win.is_empty():
			missed.append(stall)
			continue
		for id in catalog.STALLS[stall]:
			var cost: int = M.retail_price(id)
			var before: int = g.money
			var had: int = g.stats.inv.get(id,0)
			var units: int = M.PerrosS.BISCUIT_PACK if id=="galletas_perro" else 1
			var visible_art: bool = bag.ART.has(catalog.ATLAS.get(id,id)) or id=="cajetilla" or bag.ProduceArt.texture(id)!=null
			var worth: Array = M.sale_of(id)
			shop.input("accept")
			if not visible_art or cost<1 or shop.till.selected!=id or not Loc.TX.has("inv_n_"+id) or g.money!=before-cost or int(g.stats.inv.get(id,0))!=had+units or worth.is_empty() or worth[1]*units>cost*worth[0]:
				missed.append(stall+"/"+id)
			seen[id] = true
			shop.input("right")
		shop.input("back")
	t._check(missed.is_empty() and seen.size()==74 and seen.has_all(["m_ajo","m_cebolla","m_patata","m_calabacin"]),"all %d traders, %d distinct goods with art, names, prices and no resale profit. Missing %s"%[M.people.size(),seen.size(),str(missed)])
	g.stats.inv = {}
	g.stats.vizum = 1
	var wrong_stall: bool = not M.trade("m_pollo",M.seller("flores"),"flores",false)
	t._check(wrong_stall and g.stats.inv.is_empty(),"cannot order a product from the wrong counter")
	g.money = 23
	g.comida.meals = 0
	g._refresh_counts()
	for pair in [["flores","m_geranio"],["pollos","m_pollo"],["juguetes","m_oso"]]:
		var n = M.seller(pair[0])
		g.player.p = n.p + Vector2(1.0,0.0)
		g.player.sync()
		g.dlg = null
		g.talk_to(n)
		await t._frames(3)
		await t._skip_dialog(false)
		if g._ask == null:
			t._check(false,"missing stall offer "+pair[0])
			return
		g._ask_pick(0)
		await t._frames(3)
		t._check(g.phase=="compra" and shop.till.selected==pair[1],"counter from dialogue "+pair[0])
		if shop.win.is_empty():
			return
		shop.input("accept")
		if shots:
			await t._shot("puesto_"+pair[0])
		if pair[0]=="flores":
			shop.input("right")
			shop.input("accept")
			shop.input("right")
			shop.input("accept")
		shop.input("back")
		await t._frames(3)
	t._check(g.money==1 and g.comida.meals==0 and g.stats.inv.m_pollo==1,"groceries stay in the bag, receipt charged once")
	M._counter(M.seller("flores"),"flores",false,"free")
	shop.input("accept")
	t._check(g.money==1 and g.stats.inv.m_geranio==1 and shop.till.spent==0,"refuse without funds")
	shop.input("back")
	for id in ["m_sarten","m_bolso","m_cinturon","m_pimenton"]:
		bag.add_item(id)
	g.dlg = null
	g.talk_to(M.seller("menaje"))
	await t._frames(3)
	await t._skip_dialog(false)
	if g._ask==null:
		t._check(false,"sale option")
		return
	g._ask_pick(1)
	await t._frames(3)
	if shop.win.is_empty():
		t._check(false,"sale counter")
		return
	var index: int = shop.till.stock.find("m_sarten")
	shop.input("pick_%d"%index)
	if shots:
		await t._shot("puesto_venta")
	shop.input("accept")
	shop.input("accept")
	t._check(index>=4 and g.money==6 and not g.stats.inv.has("m_sarten") and shop.till.spent==5 and shop.till.exhausted,"past the fourth item, one payment only")
	shop.input("right")
	if shots:
		await t._shot("puesto_cobro")
	shop.input("back")
	await t._frames(5)
	bag.tab = 0
	bag.show_bag()
	bag.sel = bag.normal_items().find_custom(func(it): return it.id=="m_pollo")
	bag.queue_redraw()
	if shots:
		await t._shot("puesto_comida")
	t._check(bag.use_selected() and g.comida.meals==1 and not g.stats.inv.has("m_pollo"),"eat the chicken exactly once")
	await t._frames(5)
	g.casa.set_state(0)
	g.hud.toast_slot.hide()
	g.muebles.restore()
	var s = g.muebles
	bag.tab = 0
	bag.show_bag()
	var placed := []
	for id in catalog.HOME:
		if not g.stats.inv.has(id):
			bag.add_item(id)
		bag.sel = bag.normal_items().find_custom(func(it): return it.id==id)
		bag.queue_redraw()
		if shots and id=="m_geranio":
			await t._shot("puesto_guardar")
		var before: int = s.owned(id)
		t._check(bag.use_selected() and s.owned(id)==before+1 and not g.stats.inv.has(id),"moved to home storage "+id)
		var item = s.state.items.back()
		placed.append(item)
	bag.close()
	g._use_door(true,g.casa)
	g.player.p = g.casa.INSIDE + Vector2(-1.6,2.4)
	g.player.sync()
	await t._frames(12)
	for i in placed.size():
		var piece: Dictionary = placed[i]
		piece.room = "sala"
		var point: Vector2i = [Vector2i(7,5),Vector2i(8,5),Vector2i(9,4),Vector2i(7,4),Vector2i(7,3),Vector2i(9,5),Vector2i(10,5),Vector2i(10,4)][i]
		piece.x = point.x
		piece.z = point.y
		var issue: String = s.plan.validate(piece,s.state.items)
		t._check(issue=="","grid "+piece.sku+" "+issue)
	s.render(s.state.items)
	await t._frames(10)
	var built: bool = placed.all(func(p): return s.models.has(int(p.uid)))
	t._check(built,"market decorations render from saved item IDs")
	var saved: Dictionary = s.state.duplicate(true)
	s.render([])
	g.stats.muebles = saved
	s.restore()
	built = placed.all(func(p): return s.models.has(int(p.uid)))
	t._check(built,"all eight placed pieces survive restoring the furniture collection")
	if shots and built:
		await t._hush_phone("market decorations")
		g.hud.root.visible = false
		var pos: Vector3 = s.models[int(placed[4].uid)].global_position
		await t._view_at(pos+Vector3(0.82,1.52,-2.62),pos+Vector3(0,0.28,0),"puesto_casa",42)
		g.hud.root.visible = true
		s.panel.decorate()
		await t._shot("puesto_trastero")
		s.panel.close()
