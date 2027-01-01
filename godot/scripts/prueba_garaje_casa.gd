extends RefCounted

func _gate(g) -> void:
	var a = g.garaje_casa
	var f = a.house.fronts[0]
	var d: Vector2 = f.spot(8,0)-f.spot(8,1)
	g.player.p = a.gate
	g.player.h = atan2(d.x,d.y)
	g.cam_yaw = g.player.h
	g.player.sync()
	g.player.reset_physics_interpolation()
	g._input_lock = 0.0

func _shot(t,key: String) -> void:
	if t.shots:
		await t._shot("garaje_"+key)

func _view(t,g,key: String,eye: Vector3,focus: Vector3,fov: float) -> void:
	if not t.shots:
		return
	g.set_physics_process(false)
	var cam: Camera3D = g.cam
	var was := cam.global_transform
	var lens := cam.fov
	cam.global_position = eye
	cam.look_at(focus)
	cam.fov = fov
	cam.reset_physics_interpolation()
	g.player.hide()
	g.hud.play_ui.hide()
	g.entradas.hide()
	await _shot(t,key)
	g.entradas.show()
	g.hud.play_ui.show()
	g.player.show()
	cam.global_transform = was
	cam.fov = lens
	cam.reset_physics_interpolation()
	g.set_physics_process(true)

func _walk(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g.player.reset_physics_interpolation()
	g._door_cool = 0
	g.entradas.tick(0.7)

func _sales(t,g) -> void:
	var a = g.garaje_casa
	var ui = a.panel
	t._check(a.shops.size()==6 and a.marks.size()==6,"six anchored sites")
	for id in a.shops:
		var s = a.shops[id]
		var at: Vector2 = g.entradas.spot(s,false)
		_walk(g,at)
		await t._frames(6)
		t._check(s.open and g.entradas.enter_here()==s and MapData.room_at(at)>0.31,id+" accessible door")
		t._check(g.entradas.door_of_set_id(g.entradas.set_id_of(s),Vector2.ZERO)==s.door_out,id+" wayfinding")
		var f = s.front
		var distance: float = {"valdeacero":8,"xandro":16,"errejota":15,"motor":13,"renol":19,"agro":23}[id]
		var offset: float = {"valdeacero":2.35,"xandro":6,"errejota":-5}.get(id,0)
		await _view(t,g,id+"_fachada",f.to_global(Vector3(offset-3,3.2,distance)),f.to_global(Vector3(offset,2.52,0)),52)
		_walk(g,at)
		g.interact()
		t._check(g.inside_of==s,id+" interaction enters")
		if g.inside_of!=s:
			g._use_door(true,s)
		await t._frames(23)
		t._check(s.display!=null and s.tags.size()==s.stock.size(),id+" full stock")
		await _view(t,g,id+"_sala",s.to_global(Vector3(0,2.66,0.28)),s.to_global(Vector3(0,1.42,7.15)),72)
		if id in ["motor","errejota","renol"]:
			await _shot(t,id+"_jugador")
		for sku in s.stock:
			var pad: Vector2 = s.pads[sku]
			var inspect := pad+Vector2(0,-s._half(sku).y-0.84)
			_walk(g,s.origin+inspect)
			t._check(a.buying()==sku and a.offer(sku,g.day_n)!=a.offer(sku,g.day_n+1),sku+" physical display and colour rotation")
			if sku=="panda":
				await t._frames(17)
				await _shot(t,"panda_jugador")
			g.interact()
			t._check(ui.visible and ui.id==sku and ui.dealer==s,sku+" only the item in front of you")
			if not ui.visible:
				continue
			ui.action("right")
			t._check(ui.id==sku and a.purchase(sku,g.day_n-1)=="gar_expired",sku+" no remote or stale sale")
			if sku in ["julietta","avispino","tunero"]:
				await _shot(t,sku)
			if sku=="julietta":
				ui.action("ok")
				t._check(not ui.confirm and not a.owns(sku),"insufficient funds")
			if sku in ["panda","avispino"]:
				var cost: int = a.price(sku)
				var cash: int = g.money
				ui.action("ok")
				t._check(ui.confirm and g.money==cash,"confirm before charging")
				t._check(a.purchase(sku,g.day_n-1)=="gar_expired" and g.money==cash,"offer expires at midnight")
				if sku=="panda":
					await _shot(t,"compra")
				ui.action("back")
				t._check(not ui.confirm and not a.owns(sku),"cancel purchase")
				ui.action("ok")
				ui.action("ok")
				t._check(g.money==cash-cost and a.owns(sku) and a.live==null and g.in_car==null and a.colour(sku)==a.offer(sku,g.day_n),"paid once and sent home")
				g.interact()
				ui.action("ok")
				t._check(g.money==cash-cost,"no duplicate purchase")
			ui.close()
		var prior_day: int = g.day_n
		g.day_n += 1
		await t._frames(3)
		t._check(s.day==prior_day+1 and s.display!=null,id+" daily restock on site")
		g.day_n = prior_day
		g.set_time(22)
		await t._frames(3)
		_walk(g,g.entradas.spot(s,true))
		t._check(not s.open and g.entradas.exit_here()==s and a.buying()=="",id+" no sales after hours, exit stays open")
		g.interact()
		t._check(not g.indoors,id+" exit")
		_walk(g,at)
		t._check(g.entradas.shut_here()==s and not s.display,id+" closed and unloaded")
		g.set_time(11.25)
		await t._frames(3)

func run(t,g) -> void:
	g.weekday = 1
	g.menu.close()
	g.phase = "free"
	g.set_time(13.25)
	g.hud.play_ui.show()
	g.set_rain(false,1e9)
	g.dev_blind = true
	g.chavisca = false
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.player.show()
	g.money = 5300
	g._refresh_counts()
	g.stats.erase("garaje")
	var a = g.garaje_casa
	var ui = a.panel
	var r = g.recadera
	var mounts: int = r.mounts.size()
	var van = g.paca_car
	t._check(ui!=null and a.owns("z15") and a.selected()=="z15","old save begins with the Z15")
	if not ui:
		return
	g.player.p = a.house.door
	t._check(not a.here(),"separate from the front door")
	for k in 6:
		a.house.set_state(k)
		_gate(g)
		t._check(a.here(),"gate accessible at stage %d"%k)
	await t._frames(18)
	await _shot(t,"puerta")
	g.interact()
	t._check(ui.visible and g.phase=="garaje_casa" and ui.id=="z15","open with interact")
	if not ui.visible:
		return
	await _shot(t,"paca")
	ui.action("left")
	t._check(ui.id=="fiambre" and not a.owns("fiambre") and g.money==5300,"Venancio's hearse is locked at the end of the garage")
	ui.action("left")
	t._check(ui.id=="mototruca" and not a.owns("mototruca") and g.money==5300,"exclusive bike locked")
	for k in ui.ids:
		ui.choose(k)
		t._check(is_instance_valid(ui.model) and ui.speed>0 and ui.power>0,k+" showroom")
	ui.choose("tunero")
	await _shot(t,"bloqueado")
	ui.action("ok")
	t._check(not ui.visible and g.map_pin==a.shops.xandro.door_out and not a.owns("tunero"),"locked models guide you to their dealer")
	g.map_pin = null
	g.select_mission("none",false,true)
	await _sales(t,g)
	t._check(g.stats.get("gar_tip",false),"first purchase sets aside the storage tip")
	_gate(g)
	g.entradas.tick(0.7)
	g.interact()
	ui.choose("panda")
	ui.action("ok")
	t._check(g.money==4000 and a.owns("panda") and g.in_car!=null and g.in_car==a.live,"driving the purchased Panda")
	if g.in_car==null:
		print("Garage: ",ui.message," ",a.gate, MapData.nearest_road(a.gate).p)
		ui.close()
		return
	await t._frames(20)
	t._check(not g.stats.has("gar_tip") and g.hud.toast_label.text==Loc.t("gp_store"),"storage tip on first collection")
	await _shot(t,"calle")
	var old = a.live
	old.fuel = 0.45
	old.damage(35)
	g._drop_car()
	_gate(g)
	g.interact()
	await _shot(t,"propio")
	ui.choose("avispino")
	ui.action("ok")
	t._check(not g.cars.has(old) and a.live!=null and r.riding==a.live and r.mounts.size()==mounts+1 and not r.owners.has(a.live),"swap to owned moped")
	if not r.riding:
		ui.close()
		return
	await t._frames(12)
	await _shot(t,"salida")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(g._slot_data(0)))
	r.dismount(false)
	a.clear()
	g.stats = saved.stats
	a.restore()
	t._check(a.selected()=="avispino" and a.owns("panda") and g.money==4000 and r.mounts.size()==mounts+1,"JSON roundtrip restores selection and collection")
	_gate(g)
	g.interact()
	ui.action("store")
	t._check(a.live==null and a.owns("avispino") and r.mounts.size()==mounts,"store without taking another")
	ui.choose("panda")
	ui.action("ok")
	t._check(g.in_car!=null and g.in_car==a.live and g.money==4000,"no repurchase")
	if not g.in_car:
		ui.close()
		return
	t._check(is_equal_approx(g.in_car.fuel,0.45) and is_equal_approx(g.in_car.hp,65.0),"damage and fuel kept")
	var trip: Dictionary = g.viaje._car_of(g.in_car)
	var quantity: int = g.cars.size()
	g._drop_car()
	var returned = g.viaje._drive_in(trip,a.live.p,a.live.h,false)
	t._check(returned==a.live and g.cars.size()==quantity and trip.get("personal",false),"return from road trip reuses the same vehicle")
	_gate(g)
	g.interact()
	ui.choose("z15")
	ui.action("ok")
	t._check(g.in_car==van and a.live==null and g.cars.count(van)==1 and g.money==4000,"recall Paca without a clone")
	g._drop_car()
	_gate(g)
	t._check(a.grant("tractor") and not a.grant("tractor") and not a.grant("unknown") and g.money==4000,"one-off unlock")
	# Deliberately fill the street with a temporary solid to exercise the
	# same occupancy query as live traffic. No purchase can go through.
	var obstacle := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(44,4,44)
	shape.shape = box
	obstacle.collision_layer = 16
	obstacle.collision_mask = 0
	obstacle.add_child(shape)
	g.add_child(obstacle)
	obstacle.global_position = MapData.at(a.gate,1.3)
	await t._frames(3)
	_gate(g)
	ui.open()
	ui.choose("panda")
	ui.action("ok")
	t._check(ui.visible and ui.message!="" and g.money==4000 and not a.live,"street occupied, no vehicle spawned")
	ui.close()
	obstacle.queue_free()
	await t._frames(4)
	_gate(g)
	ui.open()
	var e := InputEventAction.new()
	e.pressed = true
	e.action = "m_right"
	g._unhandled_input(e)
	t._check(ui.id=="avispino","controller menu action")
	e.action = "m_back"
	g._unhandled_input(e)
	t._check(not ui.visible and g.phase=="free" and g.hud.play_ui.visible,"input and HUD restored")
	g._input_lock = 0.0
	ui.open()
	await t._frames(3)
	if not ui.hits.is_empty():
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		tap.position = ui._board()*ui.hits.right.get_center()
		g._unhandled_input(tap)
		t._check(ui.id=="avispino","tap advances exactly once")
		var angle: float = ui.model.rotation.y
		tap.position = ui._board()*ui.PHOTO.get_center()
		g._unhandled_input(tap)
		var slide := InputEventScreenDrag.new()
		slide.relative = Vector2(24,0)
		g._unhandled_input(slide)
		t._check(not is_equal_approx(angle,ui.model.rotation.y),"drag rotates the preview")
	ui.choose("panda")
	ui.action("ok")
	if not g.in_car:
		t._check(false,"Panda available after the street clears")
		ui.close()
		return
	g.in_car.damage(100)
	g.in_car.fuel = 0
	g._drop_car()
	_gate(g)
	ui.open()
	ui.action("ok")
	t._check(ui.confirm and a.price("panda")==g.REPAIR_MAX+10 and g.money==4000,"maintenance needs confirmation")
	ui.action("ok")
	t._check(g.in_car!=null and g.in_car.fuel>0 and g.in_car.hp==100 and g.money==4000-g.REPAIR_MAX-10,"service charged once")
	g._drop_car()
	a.snapshot()
	a.restore()
	t._check(a.live!=null and g.cars.has(a.live) and a.live.kind=="panda" and a.live.fuel>0,"stored car spawns at home on load")
	# Factory variants sharing the same base model are distinct keys.
	var owned: Dictionary = g.stats.garaje
	for sku in ["carga","rula","mobileta","yondir"]:
		a.grant(sku)
		owned.selected = sku
		owned.paints[sku] = a.offer(sku,g.day_n+1)
		a.restore()
		t._check(a.live!=null and a.live!=g.paca_car and a.live_id==sku,sku+" delivered")
		if not a.live:
			continue
		if sku=="carga":
			var trip_data: Dictionary = g.viaje._car_of(a.live)
			var truck = g.viaje._drive_in(trip_data,a.live.p,a.live.h,false)
			t._check(truck==a.live and truck!=g.paca_car,"commercial van travels independently of the Z15")
		elif sku=="rula":
			t._check(a.live.number in [27,74],"Rula 06 stays exclusive")
		else:
			t._check(a.live.paint==owned.paints[sku],"vehicle in purchased paint "+sku)
	a.clear()
	for k in g.xandro.ROUTES.size():
		a.podium(k,g.xandro.ROUTES.size())
		if k==0:
			g.stats.gar_podiums = JSON.parse_string(JSON.stringify(g.stats.gar_podiums))
			a.podium(k,g.xandro.ROUTES.size())
			t._check(g.stats.gar_podiums.size()==1,"podium on the same route counts once across saves")
	t._check(a.owns("racing") and not a.owns("mototruca"),"Xandro podiums unlock only the racing edition")
	for k in ["maxi_best_ms","maxi_plaza_best_ms","maxi_reina_best_ms"]:
		g.stats[k] = 77000
	a.restore()
	t._check(a.owns("supersonico"),"existing victories count toward the Paseíto")
	owned.selected = "supersonico"
	a.restore()
	t._check(a.live and a.live.taken and a.live in r.mounts and not r.owners.has(a.live),"prize chair cannot be stolen from yourself")
	a.clear()
	for k in ["maxi_best_ms","maxi_plaza_best_ms","maxi_reina_best_ms"]:
		g.stats.erase(k)
	await t._frames(8)
	g.stats.erase("garaje")
	a.restore()
	t._check(a.selected()=="z15" and not a.owns("tractor") and not a.owns("panda") and a.live==null,"no carryover")
	await _gold(t,g)

func _gold(t,g) -> void:
	var a = g.garaje_casa
	var ui = a.panel
	var ads = g.anuncios
	var prior := [ads.premium,ads.fake,ads.cfg_path]
	ads.fake = true
	ads.premium = false
	ads.cfg_path = "user://prueba_oro_%d.cfg" % Time.get_ticks_usec()
	var jumpsuit: int = g.Creator.manchega_index
	var worn: Array = g.look_sel.duplicate()
	var wardrobe: Array = g.armario_owned()["15"]
	wardrobe.append(jumpsuit)
	t._check(jumpsuit not in g.armario_owned()["15"] and jumpsuit not in g.ropa_for_sale() and g.Creator.skipped(15,jumpsuit),"Mono manchego requires Honor even with a copied wardrobe")
	t._check(Loc.t("ad_manchega") in ads.cards()[1].lines,"Honor lists the jumpsuit before purchase")
	var id: String = a.GOLD_VAN
	var cash: int = g.money
	g.stats.garaje = {"owned":[id],"selected":id}
	a.restore()
	t._check(a.selected()=="z15" and not a.owns(id) and not a.grant(id) and a.live==null,"save data cannot unlock Premium")
	g.stats.erase("garaje")
	_gate(g)
	ui.open()
	ui.choose(id)
	t._check(a.take(id,true)=="" and a.live==null and not a.owns(id) and ui._can_see_premium(),"gold preview is locked")
	await _shot(t,"oro_bloqueada")
	ads.buy()
	var outfit := worn.duplicate()
	outfit[15] = jumpsuit
	t._check(g.armario_owned()["15"].count(jumpsuit)==1 and g.look_sel==worn and jumpsuit not in g.ropa_for_sale(),"Honor adds the jumpsuit once, keeps current outfit and leaves shop stock intact")
	t._check(g.Creator.not_used(outfit,2) and g.Creator.look(g.Creator.clean(outfit)).top==g.Creator.CharaS.Confeccion.MANCHEGA,"Mono manchego has a fixed fabric and survives outfit reload")
	t._check(a.owns(id) and a.selected()=="z15" and not g.stats.has("garaje") and Loc.t("ad_gold_van") in ads.cards()[0].lines,"purchase applies to an existing slot without replacing Paca")
	await _shot(t,"oro")
	ui.action("ok")
	var c = a.live
	t._check(c!=null and c==g.in_car and c!=g.paca_car and g.money==cash,"gold van delivered at no euro cost")
	if c:
		var hp: float = c.hp
		c.damage(hp*10)
		c.repaint(0xff0000)
		t._check(c.hp==hp and c.knocks>0 and not c.broken() and c.paint==a.Car.Gold.PAINT and not g._can_garage(c,{"garage":true}),"impacts counted but cannot wreck or respray the gold van")
		t._check(roundi(c.spec.max*3.6)==110 and roundi(c.spec.max*c.spec.turbo.max*3.6)==155 and not g.paca_car.spec.has("turbo") and not g.paca_car.unbreakable,"only the gold edition has the upgraded spec")
		c.turbo = true
		c.drive(1.0,0.0,false,true,0.25)
		t._check(c.boosting and c.nitro<1.0,"the ordinary nitro control draws from the tank")
		c.fuel = 0.41
		c.nitro = 0.23
		c.burnt = true
		var trip: Dictionary = g.viaje._car_of(c)
		g._drop_car()
		g.viaje._drive_in(trip,c.p,c.h,false)
		t._check(a.live==c and c.burnt and is_equal_approx(c.nitro,0.23) and c.gold_edition,"gold edition survives a road trip")
		a.snapshot()
		g.stats.garaje = JSON.parse_string(JSON.stringify(g.stats.garaje))
		ads.premium = false
		t._check(jumpsuit not in g.armario_owned()["15"],"Without Honor the jumpsuit stays locked")
		ads._on_purchases({"response_code":0,"purchases":[{"product_ids":[ads.PRODUCT],"purchase_state":ads.PURCHASED,"is_acknowledged":true}]})
		a.restore()
		t._check(g.armario_owned()["15"].count(jumpsuit)==1 and Loc.t("ad_manchega") in ads.cards()[0].lines,"Purchase restoration also restores the jumpsuit")
		t._check(a.live and a.live.gold_edition and is_equal_approx(a.live.fuel,0.41) and a.live.burnt and is_equal_approx(a.live.nitro,0.23),"restored purchase and reloaded garage keep fuel and nitro")
	a.clear()
	g.stats.erase("garaje")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ads.cfg_path))
	ads.premium = prior[0]
	ads.fake = prior[1]
	ads.cfg_path = prior[2]
	g.armario_owned()
	ads.honor_plaque()
