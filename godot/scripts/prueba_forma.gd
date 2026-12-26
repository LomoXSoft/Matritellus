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
	var ride = g.recadera
	ride.neighbour.wait = 9999.0
	var d: Dictionary = g.stats.fisico
	for motor in [true,false]:
		var bike = ride.bikes.filter(func(b): return b.motor==motor)[0]
		g.player.global_position = bike.global_position+bike.basis.x*1.08
		g.player.h = bike.rotation.y
		await t._frames(16)
		var mounted: bool = ride.interact() and ride.riding==bike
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
