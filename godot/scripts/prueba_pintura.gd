extends RefCounted

const Car = preload("res://scripts/car.gd")
const Models = preload("res://scripts/modelos.gd")
const Moped = preload("res://scripts/mobileta.gd")
const Parts = preload("res://scripts/parts.gd")

func _tap(g,key: String) -> void:
	var e := InputEventAction.new()
	e.action = key
	e.pressed = true
	g._horn_cool = 0.0
	g._input_lock = 0.0
	g._unhandled_input(e)

func _photo(t,key: String) -> void:
	if t.shots:
		await t._shot("taller_"+key)

func _finish(t,g,bay) -> void:
	var cash: int = g.money
	var cost: int = g.taller_panel.cost(g.taller_panel.service)
	_tap(g,"m_accept")
	t._check(g.taller_panel.confirm and g.money==cash,"review before payment")
	_tap(g,"m_accept")
	t._check(not g.taller_panel.visible and bay.busy and g.mending!=null and g.money==cash,"shutter starts first")
	for i in 145:
		g._garages_tick(0.05,bay.spot)
	t._check(not bay.busy and not g.mending and g.money==cash-cost,"work completed and billed once")
	await t._frames(14)

func _check_rims(t,c,expected: int) -> void:
	var hits := 0
	for mi in c.model.get_meta("wheels"):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name.begins_with("Part42Mtl"):
				var actual: Color = mi.get_surface_override_material(i).albedo_color
				if actual.is_equal_approx(Parts.col(expected)):
					hits += 1
	t._check(hits==4,"Yondir swaps all four rims")

func _painted_surfaces(b: Node3D,col: int,metal: bool) -> int:
	var found := 0
	for mi in b.find_children("*","MeshInstance3D",true,false):
		if not mi.mesh:
			continue
		for i in mi.mesh.get_surface_count():
			var m = mi.get_active_material(i)
			if m is StandardMaterial3D and m.albedo_color.is_equal_approx(Parts.col(col)) and (m.metallic>0.2)==metal:
				found += 1
	return found

func visit(t,g) -> void:
	var ui = g.taller_panel
	var cash: int = g.money
	var phase: String = g.phase
	t._check(g.cine_lock and g.cam_fixed!=null and g.dlg.lines==Loc.t("xandro_persiana"),"First look at the workshop")
	if t.shots:
		g.dlg.cool = 0
		g.dialog_advance()
		await t._frames(62)
		await _photo(t,"persiana")
	await t._skip_dialog(false)
	t._check(not g.escenas.on and not g.cine_lock and g.dlg!=null and g.dlg.lines==Loc.t("xandro_chapa"),"Back to Xandro for the offer")
	await t._skip_dialog(false)
	t._check(g._ask!=null and g._ask.options.size()==2,"Preview or straight to the race")
	if g._ask==null: return
	await _photo(t,"eleccion")
	g._ask_pick(0)
	await t._frames(4)
	t._check(ui.visible and ui.resume_tour.is_valid() and ui.service=="paint","Colour samples first")
	if not ui.visible: return
	ui.action("metal")
	ui.action("swatch_6")
	ui.action("turn")
	await _photo(t,"muestra")
	ui.action("ok")
	await t._frames(3)
	t._check(not ui.visible and g.phase==phase and g.money==cash and g.mending==null and not g.stats.has("taller_regalo_usado") and g.dlg!=null and g.dlg.lines[0]==Loc.t("xandro_legal"),"The sample returns to the job without payment or repaint")

func run(t,g) -> void:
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
	g.police.reset()
	g.money = 900
	g._refresh_counts()
	var bay = g.garages.filter(func(r): return r.id=="errejota")[0]
	var pos: Vector2 = bay.spot
	var h := atan2(-bay.out.x,-bay.out.y)
	var ui = g.taller_panel
	var a = g.garaje_casa
	var c = g.paca_car
	g._enter_car(c)
	c.place(pos,h)
	c.damage(35)
	await t._frames(42)
	_tap(g,"horn")
	t._check(g.phase=="taller" and ui.visible and ui.service=="repair","horn opens the menu")
	if not ui.visible:
		return
	var initial: int = c.paint
	var health: float = c.hp
	var due: int = g.repair_price(c)
	await _photo(t,"reparar")
	ui.action("paint")
	ui.action("swatch_3")
	await _photo(t,"color")
	t._check(ui.colour()==0xd42027 and c.paint==initial and c.hp==health,"preview is isolated")
	_tap(g,"m_accept")
	_tap(g,"m_back")
	_tap(g,"m_back")
	t._check(g.in_car==c and c.paint==initial and g.money==900 and not g.mending and g.phase=="free","cancel leaves car, camera and cash intact")
	_tap(g,"horn")
	ui.action("metal")
	ui.action("swatch_6")
	await _photo(t,"metal")
	await _finish(t,g,bay)
	t._check(g.money==750 and c.metallic and c.paint==0x1b82ba and is_equal_approx(c.hp,health),"metallic paint does not fix dents")
	var save: Dictionary = JSON.parse_string(JSON.stringify(g._slot_data(0)))
	c.repaint(0xff0000)
	g.stats = save.stats
	a.restore()
	t._check(c.metallic and c.paint==0x1b82ba,"Paca paint roundtrip")
	_tap(g,"horn")
	ui.action("repair")
	await _finish(t,g,bay)
	t._check(g.money==750-due and c.metallic and c.paint==0x1b82ba and c.hp==c.spec.hp,"repair keeps paint and finish")
	_tap(g,"horn")
	ui.action("original")
	await _finish(t,g,bay)
	t._check(c.paint==initial and not c.metallic,"original van restored")
	_tap(g,"horn")
	ui.action("paint")
	ui.action("swatch_5")
	await _finish(t,g,bay)
	t._check(c.paint==0xe6c229 and not c.metallic,"pick an off-catalogue colour")
	var cash: int = g.money
	t._check(g.stats.get("taller_reparado",false) and g.stats.get("taller_pintado",false),"Completed work remembered before meeting Xandro")
	g.stats.xandro_intro = true
	_tap(g,"horn")
	ui.action("paint")
	ui.action("swatch_4")
	t._check(ui.cost("paint")==0 and ui.cost("metal")==150 and ui.cost("random")==10 and ui.cost("original")==25,"Only a solid colour is a gift")
	await _photo(t,"regalo")
	ui.action("ok")
	ui.action("back")
	ui.action("back")
	t._check(not g.stats.has("taller_regalo_usado") and c.paint==0xe6c229,"Cancelling keeps the gift")
	_tap(g,"horn")
	ui.action("paint")
	ui.action("swatch_4")
	await _finish(t,g,bay)
	t._check(c.paint==0xef7f1a and g.money==cash and g.stats.get("taller_regalo_usado",false),"Gift billed once at zero")
	t._check(g.llamadas.pending("xandro") or (g.phone_call!=null and g.phone_call.get("lines","")=="xandro_discreto"),"Xandro's tip follows a real paint job")
	await t._hush_phone("Xandro's paint tip")
	g.stats = JSON.parse_string(JSON.stringify(g._slot_data(0))).stats
	_tap(g,"horn")
	t._check(ui.cost("paint")==50,"After reload a second colour costs the regular price")
	ui.action("random")
	await _finish(t,g,bay)
	t._check(c.paint!=0xef7f1a and g.money==cash-10,"random always differs")
	g.money = 1
	_tap(g,"horn")
	ui.action("metal")
	ui.action("ok")
	t._check(ui.visible and not ui.confirm and g.money==1,"cannot charge unaffordable paint")
	ui.close()
	var paint: int = c.paint
	c.damage(30)
	g.police.chasing = true
	g.police.heat = 98
	_tap(g,"horn")
	t._check(c.paint!=paint and c.hp==c.spec.hp and not g.police.chasing and g.police.heat==0 and not ui.visible and not g.mending and g.money==0,"one horn getaway without waiting even if broke")
	g._drop_car()
	c.place(g._paca_boot[0],g._paca_boot[1])
	g.money = 800
	await t._frames(4)
	for kind in ["pitufo","tricornio","yondir","tractor","brofost","primo","gaseosas"]:
		c = Car.new()
		g.add_child(c)
		c.setup(kind,Car.SPECS[kind].colors[0],pos,h)
		g.cars.append(c)
		g._enter_car(c)
		await t._frames(20)
		paint = c.paint
		cash = g.money
		if g.cop_car(c):
			g.police.chasing = true
			_tap(g,"horn")
			c.repaint(0xff00ff,true)
			t._check(not g.at_garage and c.paint==paint and not c.metallic and not ui.visible and g.police.chasing and g.money==cash,kind+" cannot use the workshop or repaint")
			g.police.reset()
		elif kind=="yondir":
			_check_rims(t,c,Models.Y_YELLOW)
			_tap(g,"horn")
			t._check(ui.options==["repair","swap"] and ui.colour()==Models.Y_YELLOW,"only green and yellow")
			await _photo(t,"yondir")
			await _finish(t,g,bay)
			_check_rims(t,c,Models.Y_GREEN)
			t._check(c.paint==Models.Y_YELLOW and not c.metallic and g.money==cash-10,"Yondir swaps paint")
			g.police.chasing = true
			_tap(g,"horn")
			t._check(c.paint==Models.Y_GREEN and not g.police.chasing,"Yondir quick respray")
			_check_rims(t,c,Models.Y_YELLOW)
		else:
			_tap(g,"horn")
			var van: bool = kind in ["brofost","primo","gaseosas"]
			if van:
				t._check(ui.visible and ui.model is Car and ui.model!=c,kind+" independent preview")
				if not ui.visible or not (ui.model is Car):
					return
				var real: StandardMaterial3D = c.inner.get_node(kind.capitalize()).enamel
				var sample: StandardMaterial3D = ui.model.inner.get_node(kind.capitalize()).enamel
				ui.action("metal")
				ui.action("swatch_2")
				t._check(sample!=real and _painted_surfaces(ui.model,0xaf213b,true)>0,kind+" preview paints separate panels")
				t._check(real.albedo_color.is_equal_approx(Parts.col(paint)) and is_zero_approx(real.metallic) and c.paint==paint and not c.metallic,kind+" live van unchanged")
				_tap(g,"m_accept")
				t._check(ui.confirm and g.money==cash,kind+" review before cancellation")
				_tap(g,"m_back")
				_tap(g,"m_back")
				t._check(not ui.visible and g.in_car==c and g.money==cash and g.phase=="free" and not g.mending and c.paint==paint and not c.metallic and real.albedo_color.is_equal_approx(Parts.col(paint)) and is_zero_approx(real.metallic),kind+" cancel preserves van and cash")
				_tap(g,"horn")
			ui.action("metal")
			ui.action("swatch_5")
			await _photo(t,"hebro" if kind=="tractor" else kind)
			await _finish(t,g,bay)
			t._check(c.paint==0x16865c and c.metallic and g.money==cash-150,kind+" takes custom paint and charges once")
			if van:
				t._check(_painted_surfaces(c,0x16865c,true)>0,kind+" confirmed paint reaches live panels")
		g._drop_car()
		g.cars.erase(c)
		c.queue_free()
		await t._frames(4)
	for sku in ["mobileta","avispino","rula"]:
		g.money = 800  # Each bike needs its own budget, including the first after the vans.
		a.grant(sku)
		g.stats.garaje.selected = sku
		var b = a._spawn(sku,{"p":pos,"h":h})
		var number: int = b.number
		paint = b.paint
		g.recadera.mount(b)
		await t._frames(15)
		_tap(g,"horn")
		t._check(ui.visible and not "repair" in ui.options and g.recadera.riding==b,sku+" workshop mounted")
		if not ui.visible:
			return
		ui.action("metal")
		ui.action("swatch_2")
		await _photo(t,sku)
		t._check(_painted_surfaces(ui.model,0xaf213b,true)>0 and b.paint==paint,sku+" preview only")
		await _finish(t,g,bay)
		t._check(b.paint==0xaf213b and b.metallic and b.number==number and g.recadera.riding==b and _painted_surfaces(b,b.paint,true)>0,sku+" keeps the rider and decals")
		g.recadera.dismount(false)
		a.store()
		b = a._spawn(sku,{"p":pos,"h":h})
		t._check(b.paint==0xaf213b and b.metallic and b.number==number and b.factory_paint==paint,sku+" restored from home")
		g.recadera.mount(b)
		await t._frames(8)
		g.police.chasing = true
		_tap(g,"horn")
		t._check(not g.police.chasing and not ui.visible and b.paint!=0xaf213b and not g.mending,sku+" instant escape")
		_tap(g,"horn")
		ui.action("original")
		if b.paint!=paint:
			await _finish(t,g,bay)
		else:
			ui.close()
		t._check(b.paint==paint and not b.metallic,sku+" original finish")
		g.recadera.dismount(false)
		a.clear()
	for bike in [preload("res://scripts/apreta.gd").new(),preload("res://scripts/moto_reparto.gd").new()]:
		bike.build(false)
		bike.repaint(0x254196)
		t._check(_painted_surfaces(bike,0x254196,false)>0,bike.model+" paintable shell")
		bike.free()
	await t._frames(5)
