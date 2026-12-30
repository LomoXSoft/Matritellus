extends RefCounted
const P := preload("res://scripts/palmos.gd")

func _point(v: Vector3) -> Vector3:
	return MapData.at(P.point(v.x,v.z),v.y)

func _view(t,g,id: String,eye: Vector3,focus: Vector3,fov: float) -> void:
	g.cam.global_position = _point(eye)
	g.cam.look_at(_point(focus))
	g.cam.fov = fov
	g.lights.tick(0.61,P.EDGE)
	await t._shot("palmos_"+id)

func _clear(g,a: Vector3,b: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(_point(a),_point(b),1|8|16)
	return g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

# --palmos --shots --foto-linde. Photograph the actual neighbours for Tierra Plana.
func _photo(t,g,r,m) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.paseos.interrupt(r)
	var z := P.TREE-2.77
	for n in [r,m]:
		g.paseos.untether(n)
		var side := 1.0 if n==r else -1.0
		n.p = P.point(1.18*side,z)
		n.h = (P.point(-0.2*side,z-1.6)-n.p).angle_to(Vector2.DOWN)
		n.tick_bark(30.0)
		n.look_at_spot(null,1.0)
		n.sync()
		n.reset_physics_interpolation()
	await t._frames(6)
	await _view(t,g,"retrato",Vector3(0,0.79,10.98),Vector3(0,1.2,z),45.0)
	var image: Image = t.get_viewport().get_texture().get_image()
	var h := roundi(image.get_width()*278.0/552.0)
	var frame := image.get_region(Rect2i(0,(image.get_height()-h)/2,image.get_width(),h))
	frame.resize(828,417,Image.INTERPOLATE_LANCZOS)
	frame.save_png("res://shots/palmos_prensa.png")

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_palmos_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g._drop_car()
	g.paseos.on = true # disabled by default during self-tests
	g.eventos.set_paused(true)
	g.stats.erase("curro")
	g.diario.clear()
	g.set_time(11.25)
	g.set_rain(false,1e9)
	g.hud.play_ui.visible = false
	g.player.p = P.point(0,0.2)
	g.player.h = -P.ALONG.angle()
	g.cam_yaw = g.player.h
	g.player.sync()
	g.phase = "free"
	g.player.reset_physics_interpolation()
	await t._frames(45)
	t._check(g.named.has("rufino") and g.named.has("gumersindo"),"Neighbours at their plots")
	var r = g.named.rufino
	var m = g.named.gumersindo
	if OS.get_cmdline_user_args().has("--desde-hito"):
		g.stats.curro = true
		g.stats.vizum = g.day_n
		g.stats.vizum_h = g.llamadas.now()
		g.stats.palmos_paso = "cuentas"
		g.cam.fov = 36.0
		g.hud.play_ui.visible = true
		await t._hush_phone("palmos")
		await _close(t,g,g.registro().una("palmos"))
		return
	if t.shots and OS.get_cmdline_user_args().has("--foto-linde"):
		await _photo(t,g,r,m)
		return
	for i in 12:
		if g.paseos.corrillo_with(r): break
		await t._frames(5)
	for n in [r,m]:
		t._check(n.visible and not n.away and n.p.distance_to(P.point(0,P.STONE))<1.6,"Present at the boundary "+n.id)
	t._check(r.p.distance_to(m.p)<2.6 and r.p.distance_to(m.p)>2.0,"Room on either side of the hito")
	t._check(_clear(g,Vector3(-16,0.6,-1.7),Vector3(16,0.6,-1.7)),"The dirt lane stays open")
	t._check(not _clear(g,Vector3(0,0.36,3.0),Vector3(0,0.36,4.6)),"Solid boundary stone")
	t._check(not _clear(g,Vector3(0,0.56,7.0),Vector3(0,0.56,11.0)),"Solid pump and well")
	for s in [-1,1]:
		t._check(_clear(g,Vector3(s*1.94,0.58,-1),Vector3(s*1.94,0.58,18)),"Walk beside well and tree %d"%s)
		t._check(not _clear(g,Vector3(s*7.8,0.68,1.3),Vector3(s*7.8,0.68,7.2)),"Parked tractor %d"%s)
	for id in P.LOOKS:
		var n = g.named[id]
		t._check(g.gacha.album().count(id)==1 and g.gacha.look_of(id)==n.look_data,"Figure "+id)
		t._check(g.comunidad.in_guide(id) and Loc.t("amistad_voz_"+id).size()==4,"Guide and friendship "+id)
		var last: Vector2 = n.home
		var route: Array = g.paseos._route(id,n,last,n.h)
		t._check(not g.paseos._indoors(id,last) and route==P.rounds(id),"Outdoor walk "+id)
		for stop in route:
			t._check(g.paseos._clear(last,stop.p),"Clear field round "+id)
			last = stop.p
		t._check(g.paseos._clear(last,n.home),"Back to the boundary "+id)
	t._check(g.paseos.corrillo_with(r) and g.paseos.corrillo_with(m),"Spontaneous banter at the hito")
	if t.shots:
		g.phase = "selfshot"
		g.player.visible = false
		await _view(t,g,"piques",Vector3(0,2.22,-3.83),Vector3(0,1.56,3.8),32)
		g.player.visible = true
		g.phase = "free"
	g.paseos.interrupt(r)
	await t._frames(38)
	if t.shots:
		g.phase = "selfshot"
		g.player.visible = false
		await t._frames(5)
		await _view(t,g,"linde",Vector3(0,2.01,-1.72),Vector3(0,1.09,3.62),34)
		await _view(t,g,"camino",Vector3(-0.2,3.44,-7.2),Vector3(0,1.21,5.1),48)
		await _view(t,g,"fincas",Vector3(6,23,-14),Vector3(0,0,12.6),54)
		await _view(t,g,"pozo",Vector3(3.82,2.36,4.8),Vector3(0,1.08,9.4),42)
		for id in P.LOOKS:
			var s := 1 if id=="rufino" else -1
			await _view(t,g,id,Vector3(s*3.1,2.09,-2.83),Vector3(s*7.1,1.1,4.5),39)
		g.player.visible = true
	g.phase = "free"
	g.hud.play_ui.visible = true
	for id in P.LOOKS:
		var n = g.named[id]
		g.player.p = n.p-P.INTO*1.52
		g.player.h = -P.ALONG.angle()
		g.player.sync()
		g.player.reset_physics_interpolation()
		g._input_lock = 0
		await t._frames(14)
		g.interact()
		t._check(g.dlg!=null and g.dlg.get("from")==n,"Talk to "+id+" in person")
		for i in 12:
			if g.dlg==null: break
			g.dlg.cool = 0
			g.dlg.shown = 10000
			g.dialog_advance()
		t._check(g.comunidad.met(id) and g.comunidad.kin(id).has(Loc.t("palmos_ficha_"+id)),"Agenda entry "+id)
	await _measure(t,g,r,m)

func _place(t,g,x: float,z: float,back := false) -> void:
	g.player.p = P.point(x,z)
	g.player.h = -P.ALONG.angle()+(PI if back else 0.0)
	g.cam_yaw = g.player.h
	g.player.sync()
	g.player.reset_physics_interpolation()
	g._input_lock = 0
	await t._frames(14)

func _read(g) -> void:
	for i in 16:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func _measure(t,g,r,m) -> void:
	var q = g.palmos
	var entry: Dictionary = g.registro().una("palmos")
	var home: Vector2 = m.home
	t._check(not q.available() and g.registro().linea(entry).is_empty(),"Before the inheritance")
	# Start after Josefa’s call, before Koke rings.
	g.stats.vizum = g.day_n
	g.stats.vizum_h = g.llamadas.now()
	g.stats.curro = true
	await t._hush_phone("palmos")
	g.marcas.sync_hours()
	t._check(q.givers(true)==[r] and q.givers(false).is_empty() and r in g.marcas._list and g.registro().estado(entry)=="abierta","One mission marker after Hacienda")
	if t.shots: await t._frames(315) # Allow both earlier Agenda notices to clear.
	await _place(t,g,-1.21,2.1)
	g.interact()
	t._check(g._ask!=null and g._ask.from==m,"Either neighbour offers the reel")
	if g._ask==null: return
	await t._shot("palmos_oferta")
	g._ask_pick(2)
	t._check(not q.active() and not g.stats.has("palmos_paso"),"Leave them arguing")
	g.talk_to(m)
	g._ask_pick(1)
	t._check(not q.active() and g.dlg!=null and g.dlg.from==m,"Ordinary chat remains available")
	_read(g)
	await _place(t,g,1.21,2.1)
	g.interact()
	if g._ask==null:
		t._check(false,"Rufino offers the reel")
		return
	g._ask_pick(0)
	t._check(g.dlg!=null and g.dlg.from==r,"Rufino speaks first")
	_read(g)
	t._check(q.active() and g.side.stage=="fondo" and g.registro().estado(entry)=="ahora","Follow the boundary to the far post")
	if not q.active(): return
	t._check(not q.here() and q.cord.reading()==2,"No shortcut at the near post")
	if t.shots: await t._frames(202)
	await _place(t,g,-1.61,41.85)
	await t._shot("palmos_fondo")
	g.interact()
	t._check(g.side.stage=="oliva" and q.cord.spool.visible,"Tie off and unroll")
	await _place(t,g,-1.45,24,true)
	await t._shot("palmos_hilo")
	if t.shots:
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		await _view(t,g,"tendido",Vector3(-7.3,3.34,20),Vector3(-1.35,1.08,26.35),36)
		g.phase = "free"
		g.hud.play_ui.visible = true
	await _place(t,g,-2.32,18.26,true)
	g.interact()
	t._check(g.side.stage=="camino" and q.cord.fixed_line.visible,"Hook the fork by the olive tree")
	await _place(t,g,2.4,P.WELL,true)
	t._check(g.side.stage=="oliva" and not q.cord.carrying and q.cord.fixed_line.visible,"The well snags a line taken round the wrong side")
	await _place(t,g,-2.48,18.05,true)
	g.interact()
	await _place(t,g,-2.54,P.WELL,true)
	t._check(g.side.stage=="camino","Clear along the furrows")
	var kit = q.cord
	await _place(t,g,0,-20)
	t._check(g.side==null and not is_instance_valid(kit) and m.home==home and g.stats.get("palmos_paso")=="camino","Leaving releases the scene and keeps the tied line")
	await _place(t,g,1.21,2.1)
	g.interact()
	if g._ask==null:
		t._check(false,"Resume at the field")
		return
	g._ask_pick(0)
	t._check(q.active() and g.side.stage=="oliva" and not q.cord.carrying and g.dlg==null,"Pick up by the olive without repeating the argument")
	await _place(t,g,-2.4,18.2,true)
	g.interact()
	await _place(t,g,-2.43,10.75,true)
	if t.shots: await t._frames(132)
	await _place(t,g,-2.71,5.25,true)
	await t._shot("palmos_camino_cordel")
	g.interact()
	t._check(g._ask!=null and q.inspection and g.cam_fixed!=null,"Read the gauge")
	if g._ask==null: return
	await t._shot("palmos_medir")
	g._ask_pick(0)
	g._ask_pick(2)
	t._check(q.inspection and g._ask!=null and g.stats.palmos_paso=="camino","Can correct either error")
	g._ask_pick(1)
	t._check(g.dlg!=null and g.dlg.from==m and g.cam_fixed==null and g.player.visible and not q.cord.visible,"The neighbours react after gathering the line")
	if t.shots:
		g.dlg.shown = 10000
		g.hud.dlg_text.visible_characters = -1
		await t._frames(32)
		await t._shot("palmos_resultado")
	_read(g)
	await t._frames(5)
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.get("palmos_paso")=="medida","Save the lead, not the equipment")
	t._check(g.side==null and m.home==home and q.cord==null and q.givers(true).is_empty(),"Plots released after measuring")
	t._check(not g.registro().hecha(entry) and g.registro().linea(entry)[1]==Loc.t("palmos_pista"),"Open lead in the Agenda, no premature reward")
	await _archive(t,g,r,m,entry)

func _line(t,g,id: String) -> void:
	if not t.shots or g.dlg==null: return
	g.dlg.shown = 10000
	g.hud.dlg_text.visible_characters = -1
	await t._frames(37)
	await t._shot("palmos_"+id)

func _next(g) -> void:
	if g.dlg!=null:
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

func _archive(t,g,r,m,entry: Dictionary) -> void:
	var q = g.palmos
	var pl = g.world.plaza
	var desk: Vector2 = pl.archive_desk()
	t._check(q.to_archive() and g._guide_target()==desk and g._map_missions().any(func(row): return row.id=="palmos" and row.p==desk),"Guide to the archive after measuring")
	g.player.p = desk+Vector2(pl.basis.z.x,pl.basis.z.z)*1.13
	g.player.h = pl.rotation.y+PI
	g.cam_yaw = g.player.h
	g.player.sync()
	g.player.reset_physics_interpolation()
	await t._frames(48)
	t._check(q.here() and q.prompt()==Loc.t("palmos_timbre"),"Window reachable on foot")
	if not q.here(): return
	g.side = {"id":"other"}
	t._check(not q.here() and not q.to_archive(),"No archive during other jobs")
	g.side = null
	g.interact()
	if g._ask==null:
		t._check(false,"Archive bell")
		return
	await t._frames(241 if t.shots else 2) # travel time for the previous lead to disappear
	t._check(not g.arrow.visible and g._guide_target()==desk,"Keep the route but clear the archive sign")
	await t._shot("palmos_ventanilla")
	g._ask_pick(2)
	t._check(g.cam_fixed==null and g.player.visible and q.here() and g.stats.palmos_paso=="medida","Can leave the queue")
	g.interact()
	g._ask_pick(0)
	var first: String = g.dlg.lines[0]
	_read(g)
	t._check(g.stats.palmos_paso=="plano" and not q.here(),"The roadside stone leads to the plan")
	# Replay from the measurement checkpoint, like a save from before the visit existed.
	g.stats.palmos_paso = "medida"
	g.marcas.sync_hours()
	g.interact()
	g._ask_pick(1)
	t._check(g.dlg!=null and first!=g.dlg.lines[0],"Ask about either stone")
	await _line(t,g,"lapiz")
	_next(g)
	t._check(q.papers!=null and not q.papers.receipts,"The plan and the invoice together")
	_next(g)
	await _line(t,g,"plano")
	_read(g)
	await t._frames(4)
	var saved = g._load_slot(0)
	t._check(saved.stats.palmos_paso=="plano" and not q.to_archive() and not q.here() and q.papers==null and g.cam_fixed==null and g.player.visible,"Take a copy and put the file away")
	t._check(g.registro().linea(entry)[1]==Loc.t("palmos_volver") and not g._map_missions().any(func(row): return row.id=="palmos"),"Lead back to the farms in the Agenda")
	await _place(t,g,-1.21,2.1)
	await t._frames(35)
	t._check(q.givers(true)==[r],"Return to either farmer")
	if not q.offer(m):
		t._check(false,"The Fanegas recognises the plan")
		return
	var homes := [r.home,m.home]
	g._ask_pick(0)
	_read(g)
	t._check(q.active() and g.side.stage=="pozo" and q.cord==null and g.target==q._pump(),"Off to the well without the cord")
	await _place(t,g,0,-22)
	t._check(g.side==null and [r.home,m.home]==homes and g.stats.palmos_paso=="pozo","Walking away releases both farmers")
	await _place(t,g,1.21,2.1)
	if not q.offer(r):
		t._check(false,"Resume at the well")
		return
	g._ask_pick(0)
	await _place(t,g,0.2,P.WELL-2.85)
	await t._frames(156)
	t._check(q.here() and q.prompt()==Loc.t("palmos_mirar") and r.p.distance_to(r.home)<0.8 and m.p.distance_to(m.home)<0.8,"Both farmers by the pump")
	if not q.here(): return
	await t._shot("palmos_mirar")
	g.interact()
	t._check(q.inspection and g.cam_fixed!=null and g.dlg!=null and g.dlg.lines[0].contains(P.SERIAL),"Read the serial on the pump")
	await _line(t,g,"chapa")
	for i in 3: _next(g)
	await _line(t,g,"gafas")
	_next(g)
	t._check(q.papers!=null and q.papers.receipts and not g.player.visible and g.cam_fixed!=null,"Compare two receipts")
	_next(g)
	await _line(t,g,"recibos")
	_read(g)
	t._check(q.papers==null and g._ask!=null and g._ask.from==m,"The player draws the conclusion")
	if g._ask==null: return
	await t._shot("palmos_cuenta")
	g._ask_pick(1)
	await _line(t,g,"doble")
	for i in 3: _next(g)
	await _line(t,g,"viudo")
	_read(g)
	await t._frames(4)
	saved = g._load_slot(0)
	t._check(saved.stats.palmos_paso=="cuentas" and g.side==null and [r.home,m.home]==homes and g.cam_fixed==null and g.player.visible,"Save the double charge, restore the plots")
	t._check(q.givers(true).is_empty() and not q.here() and not q.to_archive() and not g.registro().hecha(entry) and g.registro().linea(entry)[1]==Loc.t("palmos_linde"),"Keep the hito as the next lead")
	# The other short answer reaches the same conclusion, including when
	# running straight to the pump before the two farmers have walked over.
	g.stats.palmos_paso = "pozo"
	await _place(t,g,1.21,2.1)
	if not q.offer(r):
		t._check(false,"Second route to the well")
		return
	g._ask_pick(0)
	await _place(t,g,-0.52,P.WELL-2.47)
	g.interact()
	_read(g)
	if g._ask==null:
		t._check(false,"Both receipts when hurrying")
		return
	g._ask_pick(0)
	t._check(g.dlg.lines[0]==Loc.t("palmos_una")[0][1],"One pump between you")
	_read(g)
	t._check(g.stats.palmos_paso=="cuentas" and g.side==null and not q.inspection and q.papers==null and g.player.visible,"The same lead after either answer")
	await _close(t,g,entry)

func _count_papers(g) -> int:
	return g.diario.issues().filter(func(issue): return issue.id=="palmos").size()

func _close(t,g,entry: Dictionary) -> void:
	var q = g.palmos
	var old := Vector3(P.BACK_X,0.28,P.BACK)
	var right := Vector3(0,0.28,P.BACK)
	var up := Vector3.UP*1.1
	g.stats.pc_on = true
	var pc: int = g.pc
	var day: int = g.day_n
	await _place(t,g,-0.27,P.BACK-1.42)
	t._check(not _clear(g,old+up,old) and _clear(g,right+up,right),"Before straightening, only the old stone is solid")
	t._check(q.here() and q.prompt()==Loc.t("palmos_mover") and q.stop_at()==P.point(P.BACK_X,P.BACK),"The lead points at the far stone")
	if not q.here(): return
	g.interact()
	if g._ask==null:
		t._check(false,"Look at the stripe")
		return
	await t._shot("palmos_hito")
	g._ask_pick(1)
	t._check(g._ask!=null and q.inspection and g.stats.palmos_paso=="cuentas","Try the other way without losing the lead")
	g._ask_pick(0)
	await t._frames(47)
	await _line(t,g,"recta")
	_read(g)
	await t._frames(4)
	t._check(g.side!=null and g.side.stage=="aceituna" and q.thread==null and not q.inspection,"From a true line to the tree")
	t._check(_clear(g,old+up,old) and not _clear(g,right+up,right),"The obstruction also moves two handspans")
	var saved = g._load_slot(0)
	t._check(saved.stats.palmos_paso=="aceituna" and not saved.stats.has("palmos_fin") and _count_papers(g)==0,"Intermediate save, without a reward")
	await _place(t,g,0,-23)
	t._check(g.side==null and q.stop_at()==q._tree() and g.pc==pc,"Leave and return straight to the olive")
	await _place(t,g,0,P.TREE-3.68)
	if not q.here():
		t._check(false,"Resume at the olive")
		return
	g.interact()
	await _line(t,g,"oliva")
	t._check(g.cam_fixed!=null and _clear(g,Vector3(0,1.74,P.TREE-6.0),Vector3(0,1.04,P.TREE-3.0)) and (g.cam_fixed[0] as Vector3).distance_to(g.cam_fixed[1])<3.2,"Keep the camera clear of the well")
	_read(g)
	t._check(g._ask!=null and g._ask.from==g.named.rufino,"Two short proposals at the olive")
	if g._ask==null: return
	await t._shot("palmos_reparto")
	g._ask_pick(1)
	t._check(g.dlg.lines[0]==Loc.t("palmos_turnos")[0][1] and not q.done(),"The off year is disputed")
	# Interrupt before the punchline, then take the other branch.
	g.dlg = null
	g.hud.dlg_slot.visible = false
	q.abort()
	g._show_step()
	g._continue(0)
	g.phase = "free"
	g._drop_car()
	await t._hush_phone("palmos")
	await _place(t,g,0,P.TREE-3.68)
	t._check(g.pc==pc and _count_papers(g)==0 and not _clear(g,right+up,right),"Reload mid-dispute keeps only the straightened stone")
	t._check(q.here(),"Resume after loading the saved olive (%s, %s, %s)"%[q.stop_at(),g.named.rufino.p,g.named.gumersindo.p])
	if not q.here(): return
	g.interact()
	_read(g)
	if g._ask==null: return
	g._ask_pick(0)
	t._check(g.dlg.lines[0]==Loc.t("palmos_medias")[0][1],"Pruning for one, olives for the other")
	for i in 7: _next(g)
	await _line(t,g,"metro")
	t._check(g.pc==pc and _count_papers(g)==0,"Hold the reward until they finish")
	t.get_tree().process_frame.disconnect(t._read_news)
	_read(g)
	await t._frames(48)
	t._check(q.done() and not q.active() and g.cam_fixed==null and g.player.visible and q.givers(true).is_empty(),"Release the actors and finish once")
	t._check(g.pc==pc+3 and g.registro().hecha(entry) and g.registro().linea(entry)[1]==Loc.t("log_done"),"Three P.C. and the completed Agenda entry")
	t._check(g.chismes.whispers().has(Loc.t("murmullo_palmos")),"News of the olive reaches town")
	t._check(g.diario.front!=null and not g.diario.front.small and not g.diario.reading and _count_papers(g)==1,"New full front page")
	if g.diario.front!=null:
		t._check(g.diario.front.find_children("*","TextureRect",true,false).any(func(pic): return pic.texture!=null and pic.texture.resource_path=="res://assets/diario/palmos.png"),"The photograph belongs to these two farmers")
		await t._shot("palmos_portada")
		g.diario.close()
		t._check(g.hud.toast_label.text==Loc.t("palmos_premio"),"Reward announced on folding the newspaper")
	q._complete()
	g._continue(0)
	await t._frames(20)
	t._check(q.done() and g.pc==pc+3 and _count_papers(g)==1 and not q.here() and q.stop_at()==null and not _clear(g,right+up,right),"Reload keeps the newspaper, points and moved stone")
	g._open_pause()
	g._goto("com_diario")
	var archive = g.menu.libreta
	var pages: Array = archive.rows.filter(func(row): return row.get("issue",{}).get("id")=="palmos")
	t._check(pages.size()==1 and int(pages[0].issue.day)==day,"A single dated issue in the archive")
	if pages.size()==1:
		archive._select(archive.rows.find(pages[0]))
		t._check(archive.scene!=null and pages[0].headline==Loc.t("di_story_palmos")[0].replace("\n"," "),"Matching archive headline and photograph")
		await t._shot("palmos_agenda")
		archive._action()
		await t._frames(41)
		t._check(g.diario.reading and g.diario.front!=null and not g.diario.front.small,"Read the same full edition again")
		await t._shot("palmos_hemeroteca")
		g.diario.close()
	g._close_pause()
	t.get_tree().process_frame.connect(t._read_news)
	t._check(_count_papers(g)==1 and g.pc==pc+3 and q.givers(true).is_empty(),"Reopening gives no duplicate")
