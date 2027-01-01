extends RefCounted
## Use the selftest save prefix only. Exercise the real wardrobe, pool and bag.
func _drink(g) -> bool:
	var bag = g.inventario
	bag.tab = 0
	bag.show_bag()
	for i in bag._list_cache.size():
		if bag._list_cache[i].id=="vino":
			bag.sel = i
			return bag.use_selected()
	bag.close()
	return false

func _day(g,count := 1) -> void:
	g.day_n += count
	g.fisico.new_day()

func _run(g,metres: int) -> void:
	for i in metres:
		g.fisico.distance(1.0,g.fisico.RUN)

func _movement(t,g) -> void:
	await t._hush_phone("before testing riding")
	var ride = g.recadera
	ride.neighbour.wait = 9999.0
	var d: Dictionary = g.stats.fisico
	for motor in [true,false]:
		var bike = ride.bikes.filter(func(b): return b.motor==motor)[0]
		g.player.global_position = bike.global_position+bike.basis.x*1.08
		g.player.h = bike.rotation.y
		await t._frames(16)
		var mounted: bool = ride.interact() and ride.riding==bike
		if not mounted:
			print("  ..    bike blocked, available %s, phase %s, phone %s, inside %s, dialog %s, distance %.2f" % [ride.available(),g.phase,g.phone_call!=null,g.indoors,g.dlg!=null,g.player.global_position.distance_to(bike.global_position)])
		if mounted:
			ride.ignition = 0
			Input.action_press("forward")
			await t._frames(45)
			Input.action_release("forward")
		t._check(mounted and ride.speed>0 and (d.fraction==0 if motor else d.fraction>0),"Training only while pedalling, motor %s" % motor)
		ride.dismount()
	var previous := float(d.fraction)
	g.cam_yaw = g.player.h
	Input.action_press("forward")
	await t._frames(8)
	t._check(d.fraction==previous,"Walking earns nothing")
	Input.action_press("run")
	await t._frames(12)
	Input.action_release("run")
	Input.action_release("forward")
	t._check(d.fraction!=previous or d.trained>0,"Running with the actual movement controls earns progress")

# Josefa's note and the shared memory of all the fitting rooms.
func hechuras(t,g,shots: bool) -> void:
	var bag = g.inventario
	var f = g.fisico
	var meal = g.comida
	var saved := {"stats":g.stats.duplicate(true),"look":g.look_sel.duplicate(),"money":g.money,
		"day":meal.day,"meals":meal.meals,"p":g.player.p,"wd":g.weekday,"clock":g.clock}
	await t._hush_phone("Las hechuras")
	g.stats.erase("fisico")
	g.stats.erase("hechuras_seen")
	g.stats.vizum = g.day_n
	g.look_sel[meal.BUILD] = meal.WIDTHS[0]
	g._apply_look()
	var data: Dictionary = f._record()
	data.strength = 50
	data.stamina = 75
	data.excess = 17
	bag.show_bag()
	await t._frames(6)
	var lit: bool = bag._glow>0.0 and bag._hit.has("hechuras")
	t._check(not is_instance_valid(g.diario.clipping) or not g.diario.clipping.visible,"A delivery clipping cannot cover the note")
	if shots:
		await t._shot("hechuras_mochila")
	if lit:
		var tap := InputEventScreenTouch.new()
		tap.position = bag.get_global_transform() * (bag._board() * bag._hit.hechuras.get_center())
		tap.pressed = true
		bag.input(tap)
		tap.pressed = false
		bag.input(tap)
	await t._frames(3)
	t._check(lit and bag._sheet_open and bag._hit.size()==2 and f.level("excess")==17,"Bag highlights the three levels and opens only the note")
	if shots:
		await t._shot("hechuras_nota")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_LEFT_STICK
	button.pressed = true
	bag.input(button)
	var returned: bool = bag.open and not bag._sheet_open and g.CarS.held
	var key := InputEventKey.new()
	key.physical_keycode = KEY_H
	key.pressed = true
	bag.input(key)
	await t._frames(3)
	var opened: bool = bag._sheet_open
	if opened:
		bag._tap(bag._hit.close.get_center())
	bag.close()
	bag.show_bag()
	await t._frames(4)
	t._check(returned and opened and not bag._sheet_open and bag._glow==0.0,"Stick, H and tap return to the bag, with only one highlight")
	bag.close()
	t._check(f.fitting().is_empty(),"First fitting takes measurements silently")
	g.look_sel[meal.BUILD] = meal.WIDTHS[1]
	var gain: Array = f.fitting()
	g.look_sel[meal.BUILD] = meal.WIDTHS[0]
	var slim: Array = f.fitting()
	data.physique = "mazao"
	var strong: Array = f.fitting()
	data.physique = ""
	t._check(gain.size()==1 and gain[0] in Loc.t("fit_gain") and slim.size()==1 and slim[0] in Loc.t("fit_slim") and strong.size()==1 and strong[0] in Loc.t("fit_strong") and f.fitting().is_empty(),"Size up, size down and muscle gain have distinct lines")
	g.money = 0
	meal.reset()
	g._food_offer(g.javi.n)
	g._ask_pick(0)
	t._check(g._ask!=null and not data.has("regular") and meal.today()==0,"No credit and no visit for an unaffordable meal")
	g._ask_pick(g._ask.options.size()-1)
	await t._skip_dialog(false)
	g.money = 50
	for n in [g.named.henry,g.javi.n]:
		g._food_offer(n)
		g._ask_pick(0)
		t._check(not data.get("regular",{}).has(n.id),"Wait until eating at "+n.id)
		await t._skip_dialog(false)
	t._check(meal.today()==2 and g.money==40 and data.get("regular",{}).size()==2,"Two meals, one at each counter, cost ten euros")
	# Saved numbers come back as floats, including the last size and phrase index.
	g.stats.fisico = JSON.parse_string(JSON.stringify(data))
	t._check(f.fitting().is_empty(),"Loading a slot does not repeat the last remark")
	meal.eat()
	meal.eat()
	g.weekday = 0
	g.set_time(11.0)
	var shop = g.maxi._inside()
	g.player.p = g.entradas.spot(shop,false)
	g.player.sync()
	await t._frames(12)
	# Koke can ring at the door after the Vizum. Interact would answer him.
	await t._hush_phone("before entering MaxiPrecio")
	g.interact()
	await t._frames(25)
	var entered: bool = g.indoors and g.inside_of==shop and not g.player.phone and g.phone_call==null
	t._check(entered,"Reached Maxi's counter without picking up a call")
	if not entered:
		return
	g.player.p = shop.client_spot
	g.player.h = shop.client_h
	g.player.sync()
	await t._frames(16)
	# The previous exercise can leave Modo Chavisca enabled. Shopkeepers
	# only chat there. Test the actual sales conversation in regular mode.
	var was_chavisca: bool = g.chavisca
	g.chavisca = false
	g.talk_to(g.maxi.n)
	await t._skip_dialog(false)
	t._check(g._ask != null and g._ask.options[0][0] == Loc.t("maxi_yes"), "Maxi offers the fitting room")
	g._ask_pick(0)
	var joke: bool = g.dlg!=null and g.dlg.lines==Loc.t("fit_both")
	if shots and joke:
		g.dlg.cool = 0.0
		g.dialog_advance()
		g.hud.toast_slot.hide()
	await t._frames(16)
	var head: Vector3 = g.maxi.n.global_position+Vector3.UP*1.55*float(g.maxi.n.look_data.get("scale",1.0))
	var at = g.hud.dlg_pointer.at
	t._check(joke and g.dlg.from==g.maxi.n and at!=null and at.distance_to(g.cam.unproject_position(head))<2.0,"Maxi's bubble points to him before opening the fitting room")
	if shots and joke:
		await t._shot("hechuras_maxi")
	await t._skip_dialog(false)
	t._check(joke and g.phase=="armario" and f.fitting().is_empty(),"Maxi delivers the double punchline once before opening the fitting room")
	if g.phase=="armario":
		g._close_armario(false)
	await t._skip_dialog(false)
	g.chavisca = was_chavisca
	if g.indoors:
		g.player.p = g.entradas.spot(shop,true)
		g.entradas.leave()
		await t._frames(20)
	g.stats = saved.stats
	g.look_sel = saved.look
	g.money = saved.money
	g.weekday = saved.wd
	g.set_time(saved.clock)
	g.player.p = saved.p
	g.player.sync()
	meal.day = saved.day
	meal.meals = saved.meals
	g._apply_look()
	g._refresh_counts()

func run(t,g,shots: bool) -> void:
	var f = g.fisico
	var meal = g.comida
	g.chavisca = true
	g.slot = 0
	g.save_prefix = "user://selftest_forma_"
	g.stats.erase("fisico")
	g.day_n = 0
	g.look_sel = g.Creator.defaults()
	g.look_sel[meal.BUILD] = meal.WIDTHS[0]
	g._apply_look()
	g.set_time(13)
	meal.reset()
	t._check(f.shape()=="" and meal.width()==0 and not g.stats.has("fisico"),"Old save keeps its build without new fields")
	g.stats.inv = {"vino":5}
	var visit: Dictionary = g._slot_data(g.save_si).duplicate(true)
	visit.stats.inv.m_sarten = 1
	t._check(_drink(g) and int(g.stats.inv.vino)==4 and g.stats.fisico.excess==0 and meal.today()==0,"First wine from bag, distinct from meals")
	t._check(_drink(g) and g.stats.fisico.excess==17 and meal.width()==0,"Second wine adds half a daily excess")
	t._check(_drink(g) and meal.width()==1 and int(g.stats.inv.vino)==2,"Third wine adds one size, unopened packs still available")
	if shots:
		g.inventario.show_bag()
		await t._shot("forma_morral")
		g.inventario.close()
	for i in 4:
		meal.eat()
	t._check(meal.width()==1 and g.stats.fisico.excess==34,"One daily excess limit for wine and food together")
	_day(g)
	for i in 3:
		meal.eat()
	t._check(meal.width()==1 and g.stats.fisico.excess==34,"Three meals have no penalty")
	t._check(meal.eat()=="wider" and meal.width()==2 and f.shape()=="","Second day reaches Hermoso")
	_day(g)
	for i in 4:
		meal.eat()
	t._check(f.shape()=="ternesco" and g.player.physique==f.shape() and meal.faint!=null,"Ternesco and original food blackout")
	f.pack_visit(visit)
	t._check(visit.stats.fisico.physique=="ternesco" and visit.look[meal.BUILD]==2 and visit.meals[1]==4 and visit.stats.inv.vino==2 and visit.stats.inv.m_sarten==1,"Trip keeps body and spent provisions without overwriting mission items")
	_run(g,50)
	t._check(g.stats.fisico.trained==0,"Staggering is not training")
	meal._clear()
	_run(g,8)
	t._check(g._save(g._idx("tbc")),"Selftest save")
	g.stats.erase("fisico")
	g._apply_look()
	t._check(g.player.physique=="","Different slot shows no special shape")
	g._continue(0)
	await t._frames(8)
	t._check(g.player.physique=="ternesco" and meal.today()==4 and int(g.stats.fisico.base)==0 and int(g.stats.fisico.wine)==0,"Continue restores shape, meals and original build")
	_run(g,8)
	t._check(g.stats.fisico.trained==1 and f.shape()=="ternesco","Fractional metres carried through save, no instant size loss")
	var before: Vector2 = g.player.p
	g._open_armario()
	await t._frames(5)
	var panel = g.hud.probador
	t._check(panel._look(g.look_sel).physique=="ternesco" and (panel.mirror==null or panel.mirror.get_child(2).physique=="ternesco"),"Wardrobe preview wears the earned shape")
	if shots:
		await t._shot("forma_armario")
	g._close_armario(false)
	g.player.p = before
	g.player.sync()
	t._check(g.player.physique=="ternesco","Leaving mirror preserves shape")
	_run(g,800)
	t._check(f.shape()=="" and g.stats.fisico.stamina==25 and g.stats.fisico.excess==75 and meal.width()==2,"Daily training cap and first size loss")
	_day(g)
	for i in 800:
		f.distance(1.0,f.BIKE)
	t._check(g.stats.fisico.stamina==50 and g.stats.fisico.excess==50 and meal.width()==1,"Cycling toward natural build")
	_day(g)
	_run(g,400)
	t._check(g.stats.fisico.stamina==75 and f.shape()=="","Three full sessions of running")
	_day(g)
	var p = g.world.climatizada.dentro
	g.set_time(13)
	g._use_door(true,p)
	await t._frames(25)
	var b = p.bath
	b._change(1)
	b.basin = 0
	b._place(Vector2(40,-6.02))
	for i in 20:
		b.travel(Vector2.ZERO,5,0.04)
	t._check(g.stats.fisico.trained==0,"Floating earns nothing")
	for lap in 6:
		var dir: Vector2 = (p.spot(44,-6.02)-p.spot(40,-6.02)).normalized()
		for i in 120:
			b.swim_move(dir if lap%2==0 else -dir,3.8,0.05)
	b.pose(0.02)
	t._check(g.player.physique=="" and g.stats.fisico.stamina==100 and g.stats.fisico.strength==0 and meal.width()==0,"Full stamina alone never gives Mazao")
	t._check(is_equal_approx(f.pace(9.0),9.9) and is_equal_approx(f.pace(5.2),5.2),"Full stamina: a tenth faster at a run, a stroll as it was")
	g.stats.fisico.strength = 75
	t._check(f.train(40,true)==25 and g.stats.fisico.trained==25,"Weights have a daily cap of their own")
	b.pose(0.02)
	t._check(g.player.physique=="mazao" and g.stats.fisico.strength==100 and b.suit==1 and g.player.look.shirt==b.SUITS[1][0],"Weights give Mazao while keeping swimwear")
	g._use_door(false,p)
	await t._frames(20)
	t._check(g.player.physique=="mazao" and g.player.look.build==0.86 and g.pool_visit==null,"Street clothes and natural width after swimming")
	_day(g,3)
	t._check(g.stats.fisico.strength==100 and g.stats.fisico.stamina==100 and f.shape()=="mazao","Two full days off do not cost fitness")
	_day(g,5)
	t._check(g.stats.fisico.strength==75 and g.stats.fisico.stamina==75 and f.shape()=="" and g.player.look.build==0.86,"Time skip returns to natural shape")
	_day(g,30)
	t._check(g.stats.fisico.strength==0 and g.stats.fisico.stamina==0 and g.stats.fisico.excess==0 and meal.width()==0,"Long break clamps every counter")
	g.stats.fisico = {"base":0,"excess":0,"fitness":100,"physique":"mazao","day":g.day_n,"loaded":0,"trained":10,"fraction":0.0,"wine":0,"last_excess":g.day_n,"last_training":g.day_n}
	f.new_day()
	t._check(f.level("strength")==100 and f.level("stamina")==100 and f.shape()=="mazao" and f.remaining()==15 and f.remaining(true)==15 and not g.stats.fisico.has("fitness"),"A game with the old single bar keeps its shape")
	g.stats.erase("fisico")
	g._apply_look()
	f.new_day()
	f._record()
	await _movement(t,g)
	for base in [1,2]:
		g.stats.erase("fisico")
		g.look_sel[meal.BUILD] = meal.WIDTHS[base]
		g._apply_look()
		for day in 3:
			_day(g)
			f.excess(f.MEAL)
		t._check(f.shape()=="ternesco","Reach Ternesco from build %d" % base)
		_day(g,30)
		t._check(f.shape()=="" and meal.width()==base,"Return to build %d without dropping below it" % base)
