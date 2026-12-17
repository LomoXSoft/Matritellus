extends RefCounted

func run(t,g,shots: bool) -> void:
	var street = g.world.climatizada
	var p = street.dentro
	var summer = g.world.piscina_verano.dentro
	g.chavisca = false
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
	g.interact()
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
	g.set_time(22.5)
	await checks._arrow(t,g,p,true)
	g.interact()
	await t._frames(10)
	t._check(not g.indoors and not p.visible and p.body.collision_layer==0 and p.site.r2==0 and g.player.p.distance_to(p.out_spawn)<0.35,"Return even after closing, deck and collisions disabled")
	g.set_time(12)
	await checks._arrow(t,g,p,false)
	g.interact()
	await t._frames(8)
	t._check(g.inside_of==p and p.get_child_count()==count and p.site.r2>0,"No duplicated furnishings on second entry")
	if g.indoors:
		g._use_door(false,p)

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
