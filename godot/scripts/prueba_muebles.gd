extends RefCounted

func run(t,g,shots: bool) -> void:
	if OS.get_cmdline_user_args().has("--chiki-arte"):
		_names(t)
		await preload("res://scripts/prueba_chiki_arte.gd").new().run(t,g)
		return
	if OS.get_cmdline_user_args().has("--encima"):
		_names(t)
		await preload("res://scripts/prueba_muebles_encima.gd").new().run(t,g,shots)
		return
	# Both fronts share the house layer. Check its geometry as well as the new meshes.
	t._casas_checks()
	g.chavisca = false
	g.weekday = 0
	g.stats.erase("muebles")
	g.muebles.restore()
	g.muebles.state.seed = 416 # new dining chairs, pallet sofa, rocker and Serena
	g.muebles.state.day = -1
	g.muebles.tick()
	var tulio = g.world.koketa.tulio
	for hour in [11.0,20.5,20.25]:
		g.set_time(hour)
		await t._frames(3)
		var on: bool = hour!=20.5
		t._check(tulio.blade_letters.size()==2 and tulio.blade_letters[0].shaded!=on and tulio.blade_letters[1].shaded!=on and (tulio._mats.neon.emission_energy_multiplier>0)==on,"Tulio blade follows both sides at "+str(hour))
	if shots:
		g.player.p = tulio.spot(5,2)
		g.player.sync()
		await _photo(t,g,"tulio_neon",tulio.spot(-0.2,5.2),tulio.spot(5.5,0.3),2.35,3.54,64)
		g.set_time(21.5)
		await _photo(t,g,"tulio_cierre",tulio.spot(12,4.35),tulio.spot(4.87,0.3),2.35,3.38,62)
	await _window(t,g,tulio,shots)
	for id in ["cash_mover","alameda_decoracion"]:
		var shop = g.world.get(id)
		t._check(shop!=null and shop.dentro!=null,id+" on map")
		if shop==null or shop.dentro==null:
			continue
		var d = shop.dentro
		t._check(g.entradas.is_shop(d) and g.entradas.set_at(d.in_spawn)==d and g.entradas.set_id_of(d)=="set_"+id,id+" correct entrance registry")
		t._check(d.bays.size()==6 and d.in_spawn.distance_to(d.out_spawn)>200,id+" separate showroom, six bays")
		for p in d.bays:
			t._check(is_equal_approx(MapData.foot(p),d.level),id+" level floor at "+str(p))
		t._check(d.out_spawn.distance_to(d.door_out)>1.5 and d.door_out.distance_to(Vector2(788.09,-135.59) if shop.cash else Vector2(853.50,-162.86))<0.15,id+" street threshold")
		var dx: float = shop.CASH_DOOR if shop.cash else 14.85
		var top: float = shop.level+(shop.LANDING if shop.cash else 0.055)
		t._check(absf(MapData.foot(g.entradas.spot(d,false))-top)<0.02 and absf(MapData.foot(d.out_spawn)-top)<0.02,id+" entrance and exit on landing")
		var last := top
		var smooth := true
		for i in 28:
			var floor_y := MapData.foot(shop.spot(dx,1.52+0.2*i))
			smooth = smooth and absf(floor_y-last)<0.173
			last = floor_y
		t._check(smooth,id+" continuous approach from the forecourt")
		if shop.cash:
			var statue = shop.get_node("AlonsoQuijada")
			t._check(statue.has_node("Figura") and statue.find_children("*","CharacterBody3D",true,false).is_empty(),"Quijada is a static figure")
			var foot: Vector3 = statue.position
			t._check(absf(foot.y-shop.ground(foot.x,foot.z)-0.066)<0.01 and foot.x<12.0 and foot.z<shop._fence_point(foot.x).z-1.0,"tower behind the fence clear of the driveway")
			var wall := false
			for cs: CollisionShape3D in shop.body.get_children():
				if cs.shape is BoxShape3D and cs.transform.origin.distance_to(shop.transform*(foot+Vector3.UP*1.22))<0.01:
					wall = cs.shape.size.x>=1.7 and cs.shape.size.y>=2.45
			t._check(wall,"solid marble pedestal")
		t._check(shop.open_at(5,11) and not shop.open_at(6,11),id+" weekend")
		g.chavisca = true
		t._check(shop.open_at(6,0.5),id+" Golismeo")
		g.chavisca = false
		g.player.p = g.entradas.spot(d,false)
		g.player.sync()
		g._door_cool = 0
		for h in [9.25,9.5,10.0,14.0,17.0,20.5,11.0]:
			g.set_time(h)
			await t._frames(4)
			g.entradas.tick(1.0)
			var on: bool = h in [10.0,17.0,11.0] or (h==9.5 and not shop.cash)
			t._check(d.open==on and shop.lit.visible==on and shop.closed.visible!=on and (shop._mats.glass.emission_energy_multiplier>0)==on,id+" front at "+str(h))
			t._check(g.entradas.enter_here()==d if on else g.entradas.shut_here()==d,id+" door at "+str(h))
		if shots:
			var eye := Vector2(18.9,46.5) if shop.cash else Vector2(13.5,25)
			var target := Vector2(11,12) if shop.cash else Vector2(13.5,0)
			await _photo(t,g,id+"_calle",shop.spot(eye.x,eye.y),shop.spot(target.x,target.y),2.55,3.28,71 if shop.cash else 50)
			var near_eye := Vector2(6.5,17.3) if shop.cash else Vector2(7.3,15.2)
			var focus := Vector2(10.49,0) if shop.cash else Vector2(13.53,0)
			if shop.cash:
				await _photo(t,g,"cash_mover_recinto",shop.spot(29,47.5),shop.spot(6.5,18.5),2.63,2.38,47)
				await _photo(t,g,"cash_mover_mural",shop.spot(1,23),shop.spot(-17.7,14.4),1.81,3.54,48)
				var pos: Vector3 = shop.get_node("AlonsoQuijada").position
				var base: Vector2 = shop.spot(pos.x,pos.z)
				await _photo(t,g,"cash_mover_quijada",shop.spot(pos.x+2.55,pos.z+6.36),base,1.76,2.85,50)
				await _photo(t,g,"cash_mover_figura",shop.spot(pos.x-0.7,pos.z+4.55),base,2.54,3.87,43)
				await _photo(t,g,"cash_mover_torre",shop.spot(pos.x-4.9,pos.z+2.0),base,1.83,2.62,61)
				await _photo(t,g,"cash_mover_rotulo",shop.spot(25,41),shop.spot(32,26.8),2.14,1.98,53)
			for h in [11,20.25,21]:
				g.set_time(h)
				await _photo(t,g,id+"_"+str(h),shop.spot(near_eye.x,near_eye.y),shop.spot(focus.x,focus.y),2.04,2.7,55)
			g.set_time(11)
			await t._frames(6)
		g.entradas.tick(0.1)
		g.entradas.enter()
		t._check(g.inside_of==d and g.indoors,id+" enter on foot")
		if not g.indoors:
			continue
		await t._frames(42)
		await t._shot(id+"_entrada")
		if shots:
			await _photo(t,g,id+"_sala",d.spot(0,0.28),d.spot(0,8.35),3.29,1.08,68)
			await _photo(t,g,id+"_detalle",d.spot(0.44,6.19),d.spot(-3.63,10.76),1.81,1.23,63)
		await _sales(t,g,id,d)
		g.set_time(22)
		g.player.p = g.entradas.spot(d,true)
		g.player.sync()
		g._door_cool = 0
		await t._frames(5)
		g.entradas.tick(1.0)
		g.entradas.leave()
		t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.05,id+" can leave after closing")
		await t._frames(26)
	_names(t)
	await _home(t,g)
	await preload("res://scripts/prueba_muebles_encima.gd").new().run(t,g,shots)

## Every piece takes its name from the language files (Cat.title), and it is the one written in its table.
func _names(t) -> void:
	var bad := []
	for id in Cat.ITEMS.keys()+Cat.HEIRLOOMS.keys()+Cat.WALL.keys()+Cat.Home.INFO.keys()+["sofa_tulio"]:
		var row: Array = Cat.Home.INFO[id] if Cat.Home.INFO.has(id) else Cat.model(id)
		var tx = Loc.TX.get("mueble_"+String(id).replace("ó","o"))
		if tx==null or tx.es!=row[0] or tx.en!=row[1] or Cat.title(id).begins_with("mueble_"):
			bad.append(id)
	t._check(bad.is_empty(),"furniture names come from the language files %s"%[bad])

const Cat = preload("res://scripts/catalogo_muebles.gd")

func _window(t,g,tulio,shots: bool) -> void:
	var service = g.muebles
	var ui = service.panel
	g.player.p = tulio.spot(2.16,1.1)
	g.player.sync()
	g.set_time(21.5)
	await t._frames(4)
	service.tick()
	t._check(service.near<0,"Tulio display unavailable after closing")
	g.set_time(11)
	await t._frames(6)
	service.tick()
	t._check(service.here=="tulio" and service.prompt().contains(Cat.title("sofa_tulio")),"Tulio window on foot")
	var balance: int = g.money
	var saved: Dictionary = service.state.duplicate(true)
	g.interact()
	t._check(ui.visible and g.phase=="muebles","Tulio window opens display")
	if ui.visible:
		await t._frames(5)
		if shots:
			await t._shot("muebles_tulio_ficha")
		ui.action("turn")
		t._check(ui.spin==1 and not ui.hits.has("ok") and service.buy(1)=="mob_changed","Tulio preview rotates without a sale")
		ui.action("ok")
		t._check(not ui.visible and g.money==balance and saved==service.state,"Tulio leaves stock, inventory and balance intact")
	g.player.p = tulio.spot(tulio.DOOR_X,1.46)
	g.player.sync()
	service.tick()
	t._check(service.near<0,"Tulio window does not cover the door")

func _sales(t,g,id: String,d) -> void:
	var service = g.muebles
	var ui = service.panel
	await _range_check(t,g,id,d)
	var stock: Dictionary = service.state.shops[id]
	t._check(d.exhibits.size()==6 and stock.ids==d.current_stock,id+" six physical exhibits from save")
	var multi := -1
	var unique := -1
	var n := 0
	for i in 6:
		if Cat.repeatable(stock.ids[i]):
			if multi<0:
				multi = i
			n += 1
		elif unique<0:
			unique = i
		t._check(d.exhibits[i].sku==stock.ids[i] and d.tags[i].text.contains("€"),id+" model and price "+str(i))
	t._check(n==2,id+" two repeatable SKUs")
	var saved: int = g.day_n
	var slots := [multi,unique]
	if id=="alameda_decoracion":
		slots.append(5) # take today's bed home as well
	for slot in slots:
		var sku: String = stock.ids[slot]
		var count := 4 if slot==multi else 1
		var point: Vector2 = d.bays[slot]
		var width := Cat.cells(sku).x*0.25
		g.player.p = point+Vector2((-1 if point.x>d.position.x else 1)*(width+0.57),0)
		g.player.sync()
		g._door_cool = 0
		await t._frames(6)
		service.tick()
		t._check(service.near==slot and service.prompt().contains(Cat.title(sku)),id+" self-service prompt "+sku)
		if service.near!=slot:
			continue
		g.money = 0
		g.interact()
		t._check(g.phase=="muebles" and ui.visible,id+" physical action opens purchase card")
		if not ui.visible:
			continue
		var old: int = service.state.items.size()
		if count==1 and id=="cash_mover":
			await t._shot("muebles_sin_fondos")
		ui.action("ok")
		t._check(ui.visible and service.state.items.size()==old and g.money==0 and service.problem(1)=="mob_funds",id+" no money, no transaction")
		ui.action("back")
		g.money = 5000
		g._input_lock = 0
		g.interact()
		if not ui.visible:
			continue
		g.day_n+=1
		t._check(service.buy(1)=="mob_changed" and g.money==5000,id+" stale offer rejected")
		g.day_n = saved
		if count==4:
			for j in 3:
				ui.action("right")
		var hour: float = g.clock
		if slot!=5:
			await t._shot("muebles_compra_"+id+str(count))
		t._check(g.clock==hour,id+" day pauses at checkout")
		var ok := InputEventAction.new()
		ok.action = "interact"
		ok.pressed = true
		g._unhandled_input(ok)
		t._check(g.money==5000-count*Cat.price(sku) and service.owned(sku)==count and not ui.visible,id+" receipt, balance, units "+sku)
		t._check(stock.sold.has(sku)==(count==1) and (d.tags[slot].text==Loc.t("mob_sold"))==(count==1),id+" only unique items sold out")
		g._input_lock = 0
		g.interact()
		t._check(service.problem(1)==("mob_sold" if count==1 else ""),id+" repeat purchase check")
		if count==1 and id=="cash_mover":
			await t._shot("muebles_agotado")
		ui.close()
	var copy: Dictionary = service.state.duplicate(true)
	var data = g._load_slot(g.slot)
	t._check(data!=null and data.stats.has("muebles") and data.money==g.money,id+" autosave includes wallet and storage")
	if data!=null and data.stats.has("muebles"):
		g.stats = data.stats
		service.restore()
		t._check(service.state.shops[id].sold==copy.shops[id].sold and service.state.items.size()==copy.items.size(),id+" reload preserves sold tags and items")
	g.day_n += 1
	service.tick()
	t._check(service.state.shops[id].sold.is_empty() and d.current_stock!=copy.shops[id].ids,id+" new day refreshes models")
	g.day_n = saved
	service.tick()

func _range_check(t,g,id: String,d) -> void:
	var service = g.muebles
	var saved: int = g.day_n
	var balance: int = g.money
	var position: Vector2 = g.player.p
	for seed_value in [1,247,416,2147483646]:
		var prev := []
		var rotation := true
		var seen := {}
		for day in 64:
			if day%4==0:
				seen.clear()
			var list := Cat.stock(id,day,seed_value)
			rotation = rotation and list.size()==6 and list==Cat.stock(id,day,seed_value) and list.filter(Cat.repeatable).size()==2
			for i in list.size():
				var sku: String = list[i]
				rotation = rotation and not seen.has(sku) and not prev.has(sku) and sku in Cat.POOLS[id][i]
				seen[sku] = true
			prev = list
		t._check(rotation and seen.size()==24,id+" complete four-day cycles and no overnight repeats, seed "+str(seed_value))
	g.money = 1200
	for day in 4:
		g.day_n = day
		service.tick()
		for i in 6:
			var sku: String = d.current_stock[i]
			if sku!=Cat.POOLS[id][i][-1]:
				continue
			var point: Vector2 = d.bays[i]
			g.player.p = point+Vector2((-1 if point.x>d.position.x else 1)*(Cat.cells(sku).x*0.25+0.57),0)
			g.player.sync()
			service.inspect_item()
			t._check(service.panel.visible and service.receipt.get("sku")==sku and service.problem(1)=="" and d.exhibits[i].height_m>0.3 and d.exhibits[i].body.collision_layer==1,id+" inspect new "+sku)
			if service.panel.visible:
				await t._shot("muebles_nuevo_"+sku)
				service.panel.close()
	g.day_n = saved
	g.money = balance
	g.player.p = position
	g.player.sync()
	g._input_lock = 0
	service.tick()

func _home(t,g) -> void:
	var s = g.muebles
	var ui = s.panel
	g.set_time(11)
	g.casa.set_state(0)
	g._use_door(true,g.casa)
	await _originals(t,g)
	g.player.p = g.casa.INSIDE+Vector2(1.69,2.72)
	g.player.sync()
	await t._frames(35)
	g._door_cool = 0
	g._input_lock = 0
	g.interact()
	t._check(ui.visible and ui.editing and g.phase=="muebles","decorate from free space at home")
	if not ui.visible:
		return
	var example := {"uid":900,"sku":"cocina","room":"sala","turn":0,"x":5,"z":3}
	t._check(s.plan.validate(example,[])=="mob_block","cannot block front door")
	example.x = 4
	example.z = 10
	t._check(s.plan.validate(example,ui.items)=="mob_busy","cannot cover the bed")
	example.x = 12
	t._check(s.plan.validate(example,[])=="mob_out","cannot place past wall")
	var idx := -1
	for i in ui.items.size():
		if Cat.repeatable(ui.items[i].sku):
			idx = i
			break
	t._check(idx>=0,"delivered items available")
	if idx<0:
		ui.close()
		return
	ui.action("row"+str(idx))
	ui.action("ok")
	ui.action("turn")
	ui._move(Vector2i(9,4))
	t._check(ui.status=="" and ui.moving.turn==1,"rotate on unoccupied floor")
	await t._shot("muebles_colocacion")
	ui.action("ok")
	t._check(ui.moving.is_empty() and ui.items[idx].room=="sala","commit move to draft")
	ui.action("store")
	t._check(ui.items[idx].room=="","pick back up")
	ui.action("undo")
	t._check(ui.items[idx].room=="sala","undo pickup")
	await t._shot("muebles_trastero")
	ui.action("save")
	var uid: int = ui.shop.state.items[s.state.items.size()-idx-1].uid
	t._check(not ui.visible and s.models.has(uid) and s.models[uid].body.collision_layer==1,"saved furniture solid")
	if ui.visible:
		ui.close()
	var data = g._load_slot(g.slot)
	if data!=null and data.stats.has("muebles"):
		g.stats = data.stats
		s.restore()
		t._check(s.models.has(uid) and s.models[uid].position.distance_to(Vector3(1.75,0.026,2.25))<0.02,"position restored from disk")
	ui.decorate()
	ui.action("row"+str(idx))
	ui.action("store")
	ui.action("back")
	t._check(s.models.has(uid),"discard draft restores previous furniture")
	ui.decorate()
	var couch := -1
	for i in ui.items.size():
		if ui.items[i].uid>0 and Cat.ITEMS[ui.items[i].sku][2]=="sofa":
			couch = i
	t._check(couch>=0,"a sofa in storage")
	if couch>=0:
		ui.action("row"+str(couch))
		ui.action("ok")
		var pad := InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_X
		pad.pressed = true
		ui.input(pad)
		t._check(ui.moving.turn==1,"rotate from pad")
		ui._move(Vector2i(9,4))
		t._check(ui.status=="mob_busy","cannot overlap another purchase")
		await t._shot("muebles_ocupado")
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		var grid: Rect2 = ui._grid()
		tap.position = ui._board()*(grid.end-(Vector2(9,7)+Vector2(Cat.cells(ui.moving.sku,1))*0.5)*grid.size.x/12)
		ui.input(tap)
		t._check(ui.moving.x==9 and ui.moving.z==7 and ui.status=="","place rotated sofa by touch")
		await t._shot("muebles_sofa")
		ui.action("ok")
		ui.action("save")
		t._check(not ui.visible and s.models.keys().filter(func(k): return k>0).size()==2,"save two independent objects")
		await t._frames(25)
		await t._shot("muebles_en_casa")
	if ui.visible:
		ui.close()
	for k in range(6):
		g.casa.set_state(k)
		s.tick()
		for key in s.plan.rooms:
			var room: Dictionary = s.plan.rooms[key]
			t._check(s.plan.connected(room,room.blocks),"access to facilities in "+key+" / "+str(k))
	g.casa.set_state(0)
	s.tick()
	t._check(s.state.items.filter(func(p): return p.uid>0).size()==11,"all purchases survive renovations")
	await _rest(t,g)
	g._use_door(false,g.casa)

func _originals(t,g) -> void:
	var s = g.muebles
	var ui = s.panel
	var before: Dictionary = g.stats.duplicate(true)
	var cash: int = g.money
	var start_bed: Vector2 = g.casa.bed_spot
	var start_wardrobe: Vector2 = g.casa.wardrobe_spot
	# Pre-editor saves have purchases but no inherited entries.
	s.state.items = s.state.items.filter(func(p): return p.uid>0)
	s.restore()
	s.restore()
	t._check(s.models.size()==4 and s.state.items.size()==15,"migrate four originals once alongside eleven purchases")
	for stage in 6:
		g.casa.set_state(stage)
		s.tick()
		t._check(s.models.size()==[4,9,13,14,20,29][stage],"original furnishing at stage %d (%d placed)"%[stage,s.models.size()])
		t._check(g.casa.bed_spot==start_bed and g.casa.wardrobe_spot==start_wardrobe,"initial access after renovation "+str(stage))
	g.stats = before.duplicate(true)
	g.casa.set_state(0)
	s.restore()
	g.player.p = g.casa.INSIDE+Vector2(0,2.7)
	g.player.sync()
	await t._frames(32)
	ui.decorate()
	var indexes := {}
	for i in ui.items.size():
		indexes[int(ui.items[i].uid)] = i
	if not indexes.has(-10) or not indexes.has(-11):
		t._check(false,"missing original furniture in editor")
		ui.close()
		return
	ui.action("row"+str(indexes[-10]))
	await t._shot("muebles_heredados")
	var tile: Rect2 = ui._tile_rect(ui.items[indexes[-10]],ui._grid(),ui._grid().size.x/12)
	ui._point(ui._board()*tile.get_center(),true)
	t._check(ui.moving.get("uid")==-10,"pick the inherited bed directly from the floor")
	ui.action("store")
	t._check(not s.models.has(-10),"pack original bed in draft")
	ui.action("undo")
	t._check(s.models.has(-10) and ui.items[indexes[-10]].original,"undo restores exact original transform")
	ui.action("store")
	ui.action("back")
	t._check(s.models.has(-10) and g.casa.bed_spot==start_bed,"discard original furniture change")
	ui.decorate()
	for uid in [-10,-11,-12,-13]:
		ui.action("row"+str(indexes[uid]))
		ui.action("store")
	ui.action("save")
	var data = g._load_slot(g.slot)
	g.stats = data.stats
	s.restore()
	t._check(s.models.is_empty() and not g.casa.bed_near(start_bed) and not g.casa.wardrobe_near(start_wardrobe),"no ghost furniture after packing and loading")
	t._check(s.plan.validate({"uid":900,"sku":"cocina","room":"sala","turn":0,"x":4,"z":10},s.state.items)=="","former bed footprint free")
	await t._frames(70)
	await t._shot("muebles_cuarto_vacio")
	ui.decorate()
	ui.action("row"+str(indexes[-10]))
	ui.action("ok")
	ui._move(Vector2i(8,6))
	t._check(ui.status=="","relocate original bed")
	ui.action("ok")
	ui.action("row"+str(indexes[-11]))
	ui.action("ok")
	for i in 3:
		ui.action("turn")
	ui._move(Vector2i(1,0))
	t._check(ui.status=="mob_block","cannot turn wardrobe doors into wall")
	ui._move(Vector2i(1,10))
	t._check(ui.status=="" and ui.moving.turn==0,"turn original wardrobe onto rear wall")
	await t._shot("muebles_mover_armario")
	ui.action("ok")
	ui.action("save")
	if ui.visible:
		ui.close()
	data = g._load_slot(g.slot)
	g.stats = data.stats
	s.restore()
	t._check(s.models.size()==2 and s.models.has(-11) and s.models.has(-10) and cash==g.money,"reload relocated originals with no charge")
	if s.models.has(-11) and s.models.has(-10):
		g.player.p = g.casa.wardrobe_spot
		g.player.sync()
		await t._frames(10)
		t._check(g._can_dress() and not g.casa.wardrobe_near(start_wardrobe),"wardrobe action moves with doors")
		g.interact()
		t._check(g.phase=="armario","open rotated wardrobe")
		if g.phase=="armario":
			await t._shot("muebles_armario_girado")
			g._close_armario(false)
		g.player.p = g.casa.bed_spot
		g.player.sync()
		await t._frames(15)
		t._check(g._can_nap() and g._rest_near().get("uid")==-10,"use moved bed from accessible side")
		await t._shot("muebles_redistribuidos")
		g.casa.set_state(1)
		s.tick()
		t._check(not s.models.has(-12) and not s.models.has(-13) and s.models.has(-11),"stored items stay packed through works")
	g.stats = before
	g.casa.set_state(0)
	s.restore()

func _rest(t,g) -> void:
	var s = g.muebles
	var items: Array = s.state.items.duplicate(true)
	var pieces := {}
	for item in items:
		if item.uid<0:
			continue
		item.room = ""
		pieces[Cat.ITEMS[item.sku][2]] = item
	for type in ["chair","sofa","bed","armchair"]:
		if not pieces.has(type):
			t._check(false,"missing purchased "+type)
			return
	var chair: Dictionary = pieces.chair
	var sofa: Dictionary = pieces.sofa
	var bed: Dictionary = pieces.bed
	chair.merge({"room":"sala","x":9,"z":4,"turn":1},true)
	sofa.merge({"room":"sala","x":9,"z":7,"turn":0},true)
	g.player.p = g.casa.INSIDE+Vector2(0,2.7)
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	await t._frames(125) # allow the renovation notice to clear before the portraits
	t._check(s.apply(items)=="","place purchased chair and sofa against wall")
	if not s.models.has(int(sofa.uid)) or not s.models.has(int(chair.uid)):
		return
	t._check(s.rest_near().is_empty(),"decoration stays available in the middle")
	for piece in [chair,sofa]:
		var model = s.models[int(piece.uid)]
		var seat: Vector3 = model.places[-1]
		var start: Vector3 = model.to_global(Vector3(seat.x,0,-0.75 if piece==chair else -1.02))
		g.player.p = Vector2(start.x,start.z)
		g.player.h = model.rotation.y
		g.player.sync()
		await t._frames(7)
		var approach: Vector2 = g.player.p
		var target: Dictionary = g._rest_near()
		t._check(target.get("uid")==piece.uid and target.get("place")==seat and not g._can_nap(),"nearest cushion on "+piece.sku)
		if target.get("uid")!=piece.uid:
			continue
		g.interact()
		await t._frames(10)
		t._check(not g.sitting.is_empty() and not g.player.vis.visible and g.player.p.distance_to(target.p)<0.01 and g.player.global_basis.z.dot(-model.global_basis.z)>0.999,"sitting on "+piece.sku+" faces its front")
		await t._shot("muebles_sentado_"+("silla" if piece==chair else "sofa"))
		if piece==chair:
			g.interact()
		else:
			Input.action_press("left")
			await t._frames(2)
			Input.action_release("left")
		t._check(g.sitting.is_empty() and g.player.vis.visible and g.player.p.distance_to(approach)<0.55,"back on accessible side of "+piece.sku)
		g.stand_up()
		if s.panel.visible:
			s.panel.close()
	g.casa.set_state(5)
	s.tick()
	items = s.state.items.duplicate(true)
	for item in items:
		if item.uid>0:
			item.room = ""
			if item.sku==bed.sku:
				bed = item
	bed.merge({"room":"arriba","x":12,"z":4,"turn":0},true)
	t._check(s.plan.validate(bed,items)=="","bed footprint clears the upstairs chest and armchairs")
	t._check(s.apply(items)=="" and s.models.keys().filter(func(k): return k>0).size()==1,"store seats and place bed upstairs")
	if not s.models.has(int(bed.uid)):
		return
	var mattress = s.models[int(bed.uid)]
	var pillow: Vector3 = mattress.places[0]
	var foot: Vector3 = mattress.to_global(Vector3(pillow.x,0,-Cat.cells(bed.sku).y*0.25-0.5))
	g.player.p = Vector2(foot.x,foot.z)
	g.player.sync()
	g.stats.erase("slept_h")
	g.set_time(22)
	await t._frames(25)
	t._check(g._can_nap() and not g.casa.bed_near(g.player.p) and s.rest_near().get("place")==pillow,"sleep from foot of purchased bed")
	if not g._can_nap():
		return
	await t._shot("muebles_dormir")
	var day: int = g.day_n
	var before: Vector2 = g.player.p
	g.interact()
	t._check(g.phase=="ending" and is_instance_valid(s.sleeper) and is_instance_valid(s.quilt) and not g.player.vis.visible,"lying under the quilt on "+bed.sku)
	await t._shot("muebles_durmiendo")
	await t._frames(150)
	t._check(g.day_n==day+1 and absf(g.clock-8.0)<0.3 and g.player.vis.visible and s.sleeper==null and s.quilt==null and g.player.p.distance_to(before)<0.05,"wake at eight beside the same bed")
	t._check(not g._nap_ready() and g._can_nap(),"purchased bed enforces sleep cooldown")
	g.interact()
	t._check(g.phase!="ending" and g.day_n==day+1,"cannot advance twice")
	var step: int = g.si
	var flag = g._step_flag
	g.si = g._idx("deliver")
	t._check(not g._can_nap(),"delivery still blocks purchased bed")
	g.si = g._idx("sleep")
	g._step_flag = ""
	t._check(not g._can_nap(),"story dialogue before bedtime")
	g._step_flag = "bed"
	t._check(g._can_nap() and g._nap_ready(),"story bedtime overrides cooldown")
	g.si = step
	g._step_flag = flag
	g.player.p = g.casa.bed_spot
	g.player.sync()
	t._check(g._can_nap() and not g._nap_ready() and s.rest_near().get("uid")==-10,"shared cooldown with original bed")
	g.casa.set_state(0)
	s.tick()
	t._check(not s.models.has(int(bed.uid)) and s.rest_near().get("uid")==-10,"no interaction with items in storage")
	_rest_catalog(t,g)

func _rest_catalog(t,g) -> void:
	# Exercise the exact transforms used by saved rooms, without writing these
	# extra models into the test slot or going through every daily purchase.
	var s = g.muebles
	var saved: Array = s.state.items
	var at: Vector2 = g.player.p
	var total := 0
	var beds := 0
	for sku in Cat.ITEMS:
		var kind: String = Cat.ITEMS[sku][2]
		var seat: bool = kind in ["chair","armchair","bench","pouf","sofa"]
		var bed := kind=="bed"
		total += int(seat)
		beds += int(bed)
		var item := {"uid":9999,"sku":sku,"room":"sala","x":7,"z":2,"turn":0}
		s.state.items = [item]
		var matches := true
		for turn in 4:
			item.turn = turn
			s.render(s.state.items)
			var model = s.models[9999]
			# Approach from either side. For the largest sofas, approach at the
			# very end rather than the centre. The alert is measured from the edge.
			for sign_x in [-1,1]:
				var side: float = sign_x*(Cat.cells(sku).x*0.25+0.46)
				var point: Vector3 = model.to_global(Vector3(side,0,0))
				g.player.p = Vector2(point.x,point.z)
				var result: Dictionary = s.rest_near()
				if not seat and not bed:
					matches = matches and result.is_empty()
				else:
					var f: Vector3 = -model.global_basis.z
					var expected: Vector3 = model.places[0 if sign_x<0 else -1]
					matches = matches and result.get("bed")==bed and result.get("place")==expected and absf(angle_difference(result.h,atan2(f.x,f.z)))<0.01
		t._check(matches,sku+" rest action, both sides at four rotations")
	var offered := {}
	for shop in Cat.POOLS.values():
		for pool in shop:
			for sku in pool:
				offered[sku] = true
	t._check(total==23 and beds==8 and offered.size()==48,"23 usable seats and 8 beds among 48 shop products")
	s.state.items = saved
	s.render(saved)
	g.player.p = at
	g.player.sync()

func _photo(t,g,title: String,eye: Vector2,at: Vector2,h: float,y: float,fov: float) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	g.entradas.tick(0)
	var old: float = g.cam.fov
	g.cam.position = Vector3(eye.x,MapData.foot(eye)+h,eye.y)
	g.cam.look_at(Vector3(at.x,MapData.foot(at)+y,at.y))
	g.cam.fov = fov
	await t._shot("muebles_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
