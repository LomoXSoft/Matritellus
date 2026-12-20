extends RefCounted

func run(t,g,shots: bool) -> void:
	var street = g.world.climatizada
	var p = street.dentro
	var summer = g.world.piscina_verano.dentro
	g.fondo_casa.ocio_quiet = true
	g.chavisca = false
	g.day_n = 0
	g.stats.erase(p.PASS_KEY)
	g.weekday = 1
	g.set_time(13)
	g.player.p = street.spot(-8,street.DOOR)
	g.player.sync()
	await t._frames(25)
	t._check(not p.visible and p.body==null and not street.gate.visible,"Covered pool builds only on entry")
	t._check(p.door_out.y<summer.door_out.y and absf(p.door_out.distance_to(summer.door_out)-106.1)<0.6,"Two separate sites on the same road")
	t._check(g.entradas.way_to(p.spot(60,1))==p.door_out and g.entradas.set_id_of(p)=="set_climatizada","Long pool routes to its own door")
	var clear := true
	for other in g.entradas.shops():
		if other!=p and other.in_door.distance_to(p.site.o)<95:
			print("Set nearby ",other)
			clear = false
	t._check(clear,"No other interior overlaps the hall")
	var checks = preload("res://scripts/prueba_piscina_verano.gd").new()
	t._check(checks._walk(g,street,[[-10,-9.1],[1.44,-9.1]]),"Parking aisle to door")
	t._check(not checks._walk(g,street,[[-2,1],[2,1]],true),"Front screen blocks passage")
	t._check(checks._walk(g,street,[[-7,-9],[-7,25],[-7,49]]),"Continuous aisle towards summer pool")
	if shots:
		await _photo(t,g,street,"fachada",[-23.2,1.78,-10.65],[1,2.25,-3.3],53)
		await _photo(t,g,street,"puerta",[-9.5,1.88,-8],[1,1.85,-9.1],49)
		await _photo(t,g,street,"recinto",[-48,78,43],[34,0,9],46)
	for day in [0,5,6]:
		g.weekday = day
		g.set_time(9.9)
		var hours: bool = not p.open
		g.set_time(10)
		hours = hours and p.open
		g.set_time([22,22,22,22,22,18,14][day])
		street._process(0)
		t._check(hours and not p.open and street.gate.visible,"Shutter and opening hours "+str(day))
	await checks._arrow(t,g,p,false)
	t._check(g.entradas.enter_here()==null and g.entradas.shut_here()==p and g.entradas.shut_text()==Loc.t("cubierta_d"),"Sunday closed prompt at the door")
	g.chavisca = true
	t._check(p.open,"Golismeo keeps the door open")
	g.chavisca = false
	g.weekday = 1
	g.set_time(13)
	await checks._arrow(t,g,summer,false)
	t._check(g.entradas.enter_here()==summer,"Summer door still reaches the outdoor facility")
	await checks._arrow(t,g,p,false)
	t._check(g.entradas.enter_here()==p,"Entrance arrow")
	g.money = 0
	g._refresh_counts()
	g.interact()
	t._check(g._ask!=null and g._ask.sel==2 and not g.indoors,"Insufficient money leaves only cancel")
	if g._ask==null:
		return
	g._choose(0)
	t._check(g._ask!=null and not g.stats.has(p.PASS_KEY),"No ticket on credit")
	g._choose(2)
	g.money = 21
	g._refresh_counts()
	await checks._arrow(t,g,p,false)
	g.interact()
	if g._ask==null:
		t._check(false,"Ticket menu before admission")
		return
	if shots:
		await t._frames(88)
		await t._shot("cubierta_taquilla")
	g._choose(0)
	t._check(g.money==20 and p.taquilla.remaining(g)==1 and summer.taquilla.remaining(g)==0,"Daily swim costs one euro and only admits to this pool")
	await t._frames(12)
	t._check(g.inside_of==p and p.visible and p.body!=null and p.body.collision_layer==1,"Indoor pool active")
	if g.inside_of!=p:
		return
	t._check(absf(MapData.foot(p.in_spawn)-p.level)<0.06 and absf(MapData.foot(p.spot(60,1))-p.level)<0.06,"Dry deck level")
	t._check(checks._walk(g,p,[[1.5,0],[30,0],[30,9.5],[61,9.5],[61,-9.2],[30,-9.2]]),"Reception, stand and lap pool circuit")
	t._check(checks._walk(g,p,[[30,9.5],[30,12.8],[48.9,12.8],[48.9,22.64],[32,22.64]]),"Teaching pool circuit")
	for s in [1,-1]:
		t._check(checks._walk(g,p,[[13.35,0],[13.35,4*s],[21.52,4*s],[21.52,0]]),"Changing room pass-through "+str(s))
	t._check(checks._walk(g,p,[[3,0],[3,12],[3,14.6],[8,14.6]]),"Gym access")
	for r in [p.LAP,p.SCHOOL]:
		t._check(not checks._walk(g,p,[[42,r.position.y-1.6],[42,r.position.y+2]],true),"Basin has a safe edge")
	if shots:
		g.player.p = p.spot(30.58,1.3)
		g.player.h = p.in_h
		g.cam_yaw = p.in_h
		g.player.sync()
		await t._frames(32)
		await t._shot("cubierta_jugador")
		await _photo(t,g,p,"entrada",[0.57,1.79,0],[7.3,1.65,0.04],64)
		await _photo(t,g,p,"vestuario",[20.84,1.94,-3.02],[14.5,1.55,-8.58],63)
		await _photo(t,g,p,"gimnasio",[9.11,2.08,14.68],[4.4,1.09,11.02],69)
		await _photo(t,g,p,"calles",[60.44,1.71,-8.98],[37.31,1.56,2.84],52)
		await _photo(t,g,p,"aprendizaje",[30.95,1.83,21.94],[47.5,1.8,12.7],59)
		await _photo(t,g,p,"gradas",[29.5,2.17,5.84],[53.1,1.96,0.31],53)
	var count: int = p.get_child_count()
	await _swimming(t,g,p,shots)
	await checks._arrow(t,g,p,true)
	g.interact()
	await t._frames(10)
	t._check(not g.indoors and not p.visible and p.body.collision_layer==0 and p.site.r2==0 and g.player.p.distance_to(p.out_spawn)<0.35,"Return to parking, deck and collisions disabled")
	await checks._arrow(t,g,p,false)
	g.interact()
	await t._frames(8)
	t._check(g.inside_of==p and p.get_child_count()==count and p.site.r2>0 and g.money==20,"Same-day return without new charge or duplicate furnishings")
	await checks._arrow(t,g,p,true)
	g.interact()
	g.day_n = 1
	g.weekday = 5
	g.set_time(12)
	g.stats["piscina_verano_pase"] = {"start":1,"days":30}
	await checks._arrow(t,g,p,false)
	g.interact()
	t._check(g._ask!=null and not g.indoors and p.taquilla.remaining(g)==0 and summer.taquilla.remaining(g)==30,"Yesterday's ticket expires and the summer pass remains separate")
	if g._ask==null:
		return
	g._choose(1)
	var saved = g._load_slot(g.slot)
	t._check(saved!=null and int(saved.money)==0 and int(saved.stats[p.PASS_KEY].start)==1 and int(saved.stats[p.PASS_KEY].days)==30 and int(saved.stats.piscina_verano_pase.days)==30,"Both passes and wallet saved together")
	t._check(g.indoors and g.money==0 and p.taquilla.remaining(g)==30,"Monthly pass costs twenty euros and includes purchase day")
	var clothes: Dictionary = g.player.look.duplicate(true)
	var b = p.bath
	b._change(2)
	b._place(Vector2(34.84,-8.55))
	g.interact()
	await t._frames(35)
	b._place(Vector2(46,-6))
	g.interact()
	await t._frames(16)
	t._check(b.basin==0 and b._under>0,"Diving before closing")
	g.set_time(17.79)
	await t._frames(4)
	t._check(g.indoors and p.taquilla._warning_day==g.day_n,"Last swim warning on Saturday")
	g.set_time(18.05)
	await t._frames(8)
	t._check(not g.indoors and not p.visible and not p.is_processing() and g.pool_visit==null and b.basin<0 and b.suit<0 and g.player.look==clothes and g.player.p.distance_to(p.out_spawn)<0.35,"Closing underwater restores the player and street clothes")
	if saved!=null:
		g.stats = saved.stats.duplicate(true)
	g.day_n = 30
	g.set_time(13)
	await checks._arrow(t,g,p,false)
	g.interact()
	t._check(g.inside_of==p and g.money==0 and p.taquilla.remaining(g)==1,"Day 30 after save reload")
	await checks._arrow(t,g,p,true)
	g.interact()
	g.day_n = 31
	await checks._arrow(t,g,p,false)
	g.interact()
	t._check(g._ask!=null and not g.indoors and p.taquilla.remaining(g)==0,"Pass expires on day 31")
	if g._ask!=null:
		g._choose(2)
	g.chavisca = true
	g.set_time(23)
	await checks._arrow(t,g,p,false)
	g.interact()
	t._check(g.indoors and g.money==0 and p.taquilla.remaining(g)==0,"Exploration mode visits without a ticket")
	if g.indoors:
		g._use_door(false,p)

func _swimming(t,g,p,shots: bool) -> void:
	var b = p.bath
	var c = g.player
	var clothes: Dictionary = c.look.duplicate(true)
	var wardrobe: Array = g.look_sel.duplicate(true)
	t._check(g.pool_visit==b and b.water.size()==2 and b.ladders.size()==9 and b.showers.size()==5,"Indoor swim geometry")
	b._place(Vector2(34.84,-8.55))
	g.interact()
	t._check(b._action()=="need" and b.basin<0,"Street clothes stay dry")
	for side in [-1,1]:
		b._place(Vector2(13.18,5.1*side))
		c.sync()
		g.interact()
		t._check(g._ask!=null,"Dressing room "+str(side))
		if g._ask==null:
			return
		g._choose(3)
		t._check(b.suit<0 and c.look==clothes,"Cancel leaves outfit unchanged")
	g.interact()
	g._choose(0)
	t._check(b.suit==0 and g._slot_data(g.save_si).look==wardrobe,"Temporary suit leaves wardrobe unchanged")
	b._place(Vector2(19.88,8.9))
	c.sync()
	await t._frames(7)
	t._check(b.showered and b._spray>0 and b._drops.visible,"Locker room shower")
	b._place(Vector2(34.84,-8.55))
	c.sync()
	g.interact()
	await t._frames(36)
	t._check(b.basin==0 and b._crossing==0 and b._action()=="exit" and absf(b._at().y+6.23)<0.05,"Descent on the short axis")
	if b.basin!=0:
		return
	g.cam_yaw = p.in_h
	Input.action_press("forward")
	await t._frames(12)
	Input.action_release("forward")
	t._check(b._at().x>35.05,"Swim using standard player input")
	b._place(Vector2(40,-6.02))
	for i in 16:
		b.travel(Vector2.DOWN,6,0.05)
	t._check(b._at().y< -5.23,"Lane rope holds along the length")
	b._place(Vector2(34.3,-6.02))
	for i in 32:
		b.travel(Vector2.DOWN,6,0.05)
	t._check(b._at().y> -2.25,"Can switch lanes at the turn")
	c.h = p.in_h
	for i in 55:
		b.travel(Vector2.RIGHT,6,0.05)
		b.pose(0.05)
	c.sync()
	t._check(b._at().x>42 and b._action()=="dive" and c.inner.rotation.x>0.95,"Length stroke and dive prompt")
	if shots:
		await _swimmer(t,g,p,"nadar",Vector3(45.65,1.51,-3.6),Vector3(42.4,0.39,-1.3))
	g.interact()
	await t._frames(18)
	t._check(b._under>0 and b._depth>0.95 and b._action()=="surface" and b.water[0].get_shader_parameter("submerged")>0.9,"Diver visible below surface")
	if shots:
		await t._shot("cubierta_inmersion")
	g.interact()
	await t._frames(19)
	t._check(b._under==0 and b._depth==0,"Early surface")
	g.interact()
	for i in 160:
		b.travel(Vector2.RIGHT,6,0.05)
		b.pose(0.05)
	t._check(b._depth==0 and b._under==0 and b._at().x<58,"Automatic resurfacing and end wall")
	b._place(Vector2(56.16,6.65))
	g.interact()
	await t._frames(36)
	t._check(b.basin<0 and b._at().y>9,"Exit to dry deck across lane pool")
	b._place(Vector2(33.76,17.75))
	t._check(b._action()=="ramp","Teaching pool handrail prompt")
	g.interact()
	await t._frames(36)
	t._check(b.basin==1 and b._at().x>36,"Ramp entry on long axis")
	b._place(Vector2(39.8,17.75))
	c.sync()
	g.interact()
	await t._frames(6)
	t._check(b._action()=="float" and b._under==0 and b.games.mode=="" and b.towel==null,"Teaching pool float without summer activities")
	if shots:
		await _swimmer(t,g,p,"flotar",Vector3(43.1,1.68,16.75),Vector3(39.8,0.48,17.75))
	b._place(Vector2(46.16,20.44))
	g.interact()
	await t._frames(36)
	t._check(b.basin<0 and b._at().y>22,"Teaching pool ladder exit")
	b._place(Vector2(15,-5.04))
	g.interact()
	t._check(b.suit<0 and not b.showered and c.look==clothes,"Dress in the other locker room")

func _swimmer(t,g,p,title: String,eye: Vector3,focus: Vector3) -> void:
	var fov: float = g.cam.fov
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	g.cam.position = p.transform*eye
	g.cam.look_at(p.transform*focus)
	g.cam.fov = 46.0
	await t._shot("cubierta_"+title)
	g.cam.fov = fov
	g.phase = "free"
	g.hud.play_ui.visible = true

func _photo(t,g,p,title: String,eye: Array,aim: Array,fov: float) -> void:
	g.phase = "selfshot"
	g.entradas.tick(0)
	g.player.visible = false
	g.hud.play_ui.visible = false
	var old: float = g.cam.fov
	g.cam.position = p.transform*Vector3(eye[0],eye[1],eye[2])
	g.cam.look_at(p.transform*Vector3(aim[0],aim[1],aim[2]))
	g.cam.fov = fov
	await t._shot("cubierta_"+title)
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
