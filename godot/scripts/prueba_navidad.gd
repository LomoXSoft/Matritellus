extends RefCounted
var date := 1220

func view(t,g,eye: Vector3,target: Vector3,name: String) -> void:
	if not t.shots: return
	g.player.p = Vector2(eye.x,eye.z)
	g.player.sync()
	g.player.hide()
	g.cam_fixed = [eye,target]
	g.cam_pos = eye
	g.cam_look = target
	g.cam.global_position = eye
	g.cam.look_at(target)
	g.cam.fov = 46
	await t._shot(name)

func _library(t,g,q) -> void:
	var r = q.routine
	var n = q.chema
	var v := Vector2(sin(r.facing),cos(r.facing))
	var w := v.orthogonal()
	g.player.p = r.library + v*1.6
	g.player.h = r.facing+PI
	g.player.sync()
	await t._frames(14)
	t._check(q.zone.p==r.library and q.zone.ring.visible and g._activity_here()==q and g.hud.prompt.text==g.hud.as_shown(g.hud.prompt,Loc.t("chema_llamar")),"Chema can be called at the library while he is out")
	if t.shots:
		var eye: Vector2 = r.library + v*4.4 - w*4.5
		g.cam_fixed = [MapData.at(eye,3.8), MapData.at(r.library,1.6)]
		g.cam_pos = g.cam_fixed[0]
		g.cam_look = g.cam_fixed[1]
		g.hud.toast("")
		await t._shot("chema_biblioteca_zona")
	var before := [g.pc,g.money]
	g.player.p = r.library
	g.player.sync()
	g._input_lock = 0
	g.interact()
	t._check(g.phone_call!=null and g.phone_call.npc=="chema" and g.dlg!=null and not q.zone.visible and g._activity_here()==null,"One outgoing call, no second interaction")
	if t.shots and g.phone_call!=null:
		g.dlg.shown = float(g.dlg.lines[0].length())
		g.hud.dlg_text.visible_characters = -1
		await t._shot("chema_biblioteca_telefono")
		g.cam_fixed = null
	await t._skip_dialog(false)
	await t._frames(32)
	t._check(g.phone_call==null and g.dlg!=null and g.talk_npc==n and n.visible and n.p==r.library and g.player.p.distance_to(n.p)>=1.1 and not q.zone.visible,"The same photographer arrives after the fade, clear of the player")
	await t._skip_dialog(false)
	t._check(q.panel.visible and g.phase=="recuerdos" and before==[g.pc,g.money] and not g.stats.has(q.KEY),"Calling him opens the album without buying a memory")
	q.panel.close()
	await t._frames(42)
	t._check(n.walker and g.paseos.horarios.walking(n),"Chema resumes his afternoon after the album closes")

func _cronista(t,g,q) -> void:
	var r = q.routine
	var n = q.chema
	var h = g.paseos.horarios
	var old := [g.weekday,g.player.p,g.dev_blind,g.paseos.on,g.clock_hold]
	g.paseos.on = true
	g.clock_hold = false
	g.set_time(14)
	for day in 7:
		g.weekday = day
		t._check(r.plan()==("plaza" if day%2==0 else "paseo"),"Chema, one afternoon destination on day %d"%day)
	q.parade_day = 0
	t._check(r.plan()=="library","No outing while covering the parade")
	q.parade_day = -1
	for day in 2:
		g.weekday = day
		g.set_time(14)
		r.reset()
		var dest: String = r.plan()
		var goal: Vector2 = r.spot(dest)
		g.player.p = r.library + Vector2(2,0)
		r.tick(0.1)
		t._check(n.p==r.library and n.walker and h.walking(n),"Chema sets out on foot for %s with time to return"%dest)
		g.dev_blind = true
		g.player.p = Vector2(1020,-980)
		h.reset()
		r._route()
		t._check(n.p==goal and r.at==dest and not n.walker,"Chema reaches "+dest)
		g.dev_blind = false
		g.player.p = goal+Vector2(3,0)
		g.player.sync()
		await t._frames(12)
		r._wait = 0
		r.tick(1.0)
		t._check(q.camera_mount.position.y>0.6,"Chema raises the camera in "+dest)
		if t.shots:
			var front := Vector3(sin(n.h),0,cos(n.h))
			var p: Vector3 = n.global_position
			g.hud.root.hide()
			await view(t,g,p+front*3.3+Vector3(-front.z,0,front.x)*1.5+Vector3.UP*1.6,p+Vector3.UP,"chema_"+dest)
			g.cam_fixed = null
			g.player.show()
			g.hud.root.show()
		t._check(g.tiburcia.n.away or n.p.distance_to(g.tiburcia.n.p)>1.5,"Chema has a spot of his own in "+dest)
		g.player.p = n.p + Vector2(sin(n.h),cos(n.h))*1.6
		g.player.sync()
		await t._frames(8)
		t._check(g.near_npc==n,"Chema can be approached in "+dest)
		g.talk_to(n)
		for line in 7:
			if g.dlg==null: break
			g.dlg.cool = 0
			g.dlg.shown = 10000
			g.dialog_advance()
		t._check(q.panel.visible and g.comunidad.met(n.id) and q.camera_mount.position==Vector3.ZERO,"Conversation lowers the camera, records Chema and opens the album in "+dest)
		q.panel.close()
		if day==1:
			await _library(t,g,q)
			# Let him finish the second outing before testing the evening return.
			g.player.p = Vector2(1020,-980)
			g.dev_blind = true
			g.set_time(17)
			r._route()
			t._check(n.p==goal and r.at==dest,"Back on the promenade after the call")
		g.set_time(22)
		g.player.p = Vector2(1020,-980)
		g.dev_blind = true
		r._route()
		t._check(n.p==r.library and r.at=="library" and q.camera_mount.position==Vector3.ZERO,"Chema returns from "+dest)
	g.weekday = old[0]
	g.player.p = old[1]
	g.player.sync()
	g.dev_blind = old[2]
	g.paseos.on = old[3]
	g.clock_hold = old[4]
	g.set_time(12)
	r.reset()

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_navidad_"
	g.slot = 0
	var q = g.recuerdos
	q.calendar = func():return date
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.eventos.set_paused(true)
	g.fondo_casa.ocio_quiet = true
	g.diario.clear()
	g.set_time(12)
	t._check(q.current=="" and g.named.get("chema")==q.chema,"20 Dec, Chema registered all year")
	if g.in_car!=null: g._exit_car()
	await _cronista(t,g,q)
	g.pc = 19
	t._check(not q.buy("navidad") and g.pc==19,"Not enough PC")
	var n = q.chema
	var p := Vector3(n.p.x,MapData.height(n.p),n.p.y)
	var front := Vector3(sin(n.h),0,cos(n.h))
	g.hud.root.hide()
	await view(t,g,p+front*2.7+Vector3(-front.z,0,front.x)*1.8+Vector3.UP*1.55,p+Vector3.UP,"nav_biblioteca")
	await view(t,g,p+front*3.25+Vector3.UP*1.46,p+Vector3.UP*0.97,"nav_chema")
	g.cam_fixed = null
	g.player.show()
	g.hud.root.show()
	g.player.p = n.p+Vector2(front.x,front.z)*1.6
	g.pc = 40
	g.player.sync()
	await t._frames(14)
	t._check(n.visible and g.near_npc==n and not q.zone.visible and g._activity_here()==null,"Chema at the library needs no call")
	g._input_lock = 0
	g.interact()
	for i in 7:
		if g.dlg==null: break
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()
	var panel = q.panel
	t._check(panel.visible and g.phase=="recuerdos","Chema opens album")
	t._check(panel.photo!=null,"Chronicle photo")
	await t._shot("nav_album")
	panel.act(false)
	panel.act(true)
	t._check(g.pc==40 and not panel.confirm,"Cancel costs nothing")
	panel.act(false)
	panel.act(false)
	t._check(q.current=="navidad" and g.pc==20 and is_equal_approx(q.remaining(),168.0),"20 PC for 168 game hours")
	if q.scene==null: return
	t._check(q.scene.magdalena.body.get_child_count()==3,"Magdalena in the memory")
	var saved = g._load_slot(0)
	t._check(saved.stats.has(q.KEY) and int(saved.pc)==20,"Charged and persisted together")
	t._check(not q.buy("navidad") and g.pc==20,"No double payment")
	panel.tick(1.5)
	t._check(not panel.visible and g.phase in ["play","free"],"Back from photograph")
	q.reset()
	g.stats = saved.stats.duplicate(true)
	q.refresh()
	t._check(q.current=="navidad","Reopen saved week")
	var portal = q.scene.magdalena
	var old_spot: Vector2 = g.player.p
	g.player.p = portal.SITE
	portal.clear_entry(g.player)
	var aisle: Vector2 = g.player.p
	portal.clear_entry(g.player)
	t._check(aisle.y>portal.SITE.y+3 and g.player.p==aisle,"Clear the portal but leave the aisle open")
	g.player.p = old_spot
	g.player.sync()
	panel.open()
	t._check(panel.hours_left()==168,"Album never shows 169 hours after loading")
	await t._shot("nav_pagado")
	panel.close()
	g.hud.root.hide()
	var pl = g.world.plaza
	g.muebles.restore()
	var market = q.market
	var lang := Loc.lang
	for code in Loc.LANGS:
		Loc.lang = code
		t._check(Loc.t("na_stalls").size()==8 and Loc.t("c_values")[0].size()==market.Creator.OPTIONS[0]["values"].size() and Loc.t("till_navidad")!="till_navidad","Stalls and hats in "+code)
	Loc.lang = lang
	var old_money = g.money
	g.money = 200
	t._check(market.opened and market.booths.size()==8,"Eight open stands in the memory")
	var van = market.booths[6]
	t._check(van.table_shape!=null and van.customers.size()==3,"Chocolate van with neighbours at the tall table")
	t._check(market.arch.body.get_child_count()==2 and market.arch.R>2.0,"Garland arch leaves the aisle clear")
	await view(t,g,pl.to_global(Vector3(-1.36,1.83,29.3)),pl.to_global(Vector3(1.14,1.44,36.3)),"nav_caravana")
	await view(t,g,pl.to_global(Vector3(-14,2.4,26)),pl.to_global(Vector3(-13,1.56,18.85)),"nav_feria")
	g.set_time(10.98)
	q.refresh()
	t._check(not market.opened and not market.booths[2].display.visible,"Morning shutters")
	t._check(van.shutter.visible and not van.display.visible,"Awning folded and neighbours away")
	await view(t,g,pl.to_global(Vector3(1.45,1.64,30.85)),pl.to_global(Vector3(0,1.42,36.3)),"nav_porton")
	await t._frames(2)
	t._check(van.table_shape.disabled,"No invisible table when closed")
	var table_center: Vector3 = van.table_shape.global_position
	g.player.p = Vector2(table_center.x,table_center.z)
	g.player.sync()
	g.set_time(11)
	q.refresh()
	await t._frames(2)
	t._check(not van.table_shape.disabled and g.player.p.distance_to(Vector2(table_center.x,table_center.z))>0.85,"Setting out the table leaves room for the player")
	t._check(market.opened and not market.booths[2].shutter.visible,"Opens at 11")
	g.set_time(18.6)
	q.refresh()
	t._check(q.scene.night>0.95 and market.opened,"Lights during trading")
	g.set_time(21.86)
	q.refresh()
	await view(t,g,pl.to_global(Vector3(-32.32,2.05,22.94)),pl.to_global(Vector3(-24,2.38,22.94)),"nav_arco")
	await view(t,g,pl.to_global(Vector3(-24.4,1.67,23.44)),pl.to_global(Vector3(-12,2.64,22.55)),"nav_guirnaldas")
	await view(t,g,pl.to_global(Vector3(-16.2,1.92,23.08)),pl.to_global(Vector3(-8.62,1.82,20.15)),"nav_paseo")
	await view(t,g,pl.to_global(Vector3(-1,2.2,24.5)),pl.to_global(Vector3(-13,1.55,18.9)),"nav_mercado")
	await view(t,g,pl.to_global(Vector3(0.49,1.92,29.54)),pl.to_global(Vector3(1.11,1.48,36.3)),"nav_churros")
	await view(t,g,pl.to_global(Vector3(-1.3,1.64,25.9)),pl.to_global(Vector3(-6.6,1.55,26)),"nav_adornos")
	await view(t,g,pl.to_global(Vector3(10.3,1.95,34.4)),pl.to_global(Vector3(7,3.55,22.4)),"nav_azul")
	await view(t,g,pl.to_global(Vector3(2,7.8,9.3)),pl.to_global(Vector3(0,10.15,0)),"nav_reloj")
	await view(t,g,pl.to_global(Vector3(5,2.1,19.5)),pl.to_global(Vector3(0,6.6,0)),"nav_ayuntamiento")
	g.cam_fixed = null
	g.player.show()
	g.hud.root.show()
	for i in [0,1,2,3,4,5,6,7]:
		var b = market.booths[i]
		var at: Vector3 = b.to_global(Vector3(0,0,2.1))
		g.player.p = Vector2(at.x,at.z)
		g.player.sync()
		g._input_lock = 0
		t._check(market.near_index()==i,"Can approach stand %d"%i)
		var before = g.money
		if i==4:
			g.cam_fixed = [b.to_global(Vector3(0.82,1.95,4.52)),b.to_global(Vector3(0,1.50,0))]
			g.player.h = b.global_rotation.y+PI
			g.player.sync()
			await t._frames(8)
		if i==0:
			g.money = 0
			t._check(not market.purchase("m_mantecao",0) and g.money==0,"No credit")
			g.money = before
		if i==3:
			t._check(not market.purchase("m_oso",3),"No toys at hat stall")
		g.interact()
		if market.GOODS.has(i):
			t._check(not g.mostrador.win.is_empty(),"Counter %d"%i)
			if not g.mostrador.win.is_empty():
				for item in g.mostrador.win.s.catalog.values():
					t._check(item.price>0,"Market price")
				if i==6: await t._shot("nav_compra")
				g.mostrador.input("accept")
				g.mostrador.close()
		elif i==7:
			t._check(g._ask!=null,"Charity table")
			if g._ask!=null:
				g._ask_pick(1)
				if g._ask!=null: g._ask_pick(0)
			t._check(g.money==before and int(g.stats.inv.get("m_oso",0))==0,"One toy donated")
			g._input_lock = 0
			g.interact()
			if g._ask!=null: g._ask_pick(0)
		else:
			t._check(g._ask!=null,"Gift choices %d"%i)
			if i==4:
				await t._shot("nav_regalo")
				g.cam_fixed = null
			if g._ask!=null: g._ask_pick(0)
		t._check(g.money<before and g.phase in ["play","free"],"Paid and free to stroll %d"%i)
	var ticket = g._load_slot(0)
	t._check(int(ticket.stats.inv.get("m_oso",0))==0 and ticket.stats.armario["0"].has(20.0) and int(ticket.money)==g.money,"Bag and wardrobe persisted")
	t._check(ticket.stats.muebles.items.any(func(item):return item.sku=="na_abeto") and g.armario_owned()["0"].has(20),"Saved tree and winter hat")
	g.set_time(22)
	q.refresh()
	g.hud.root.hide()
	await view(t,g,pl.to_global(Vector3(21.9,1.91,31.5)),pl.to_global(Vector3(10,3.2,23)),"nav_jardin")
	t._check(not market.opened and market.booths[0].shutter.visible and not market.purchase("meal",7),"Shut at 22")
	await view(t,g,pl.to_global(Vector3(-1.3,1.64,25.9)),pl.to_global(Vector3(-6.6,1.55,26)),"nav_cerrado")
	g.money = old_money
	g.set_time(12)
	q.refresh()
	g.hud.root.hide()
	var eye: Vector3 = pl.to_global(Vector3(3.25,4.15,21.3))
	var target: Vector3 = pl.to_global(Vector3(-5.4,6.1,6.7))
	var mailbox = q.scene.post
	var box: Vector3 = mailbox.global_position
	await view(t,g,box+mailbox.global_basis.z*3.1+Vector3.UP*1.52,box+Vector3.UP*0.99,"nav_buzon")
	g.cam_fixed = null
	g.player.show()
	g.hud.root.show()
	g.player.p = pl.spot(-8,12)
	t._check(not q.at_post(),"Jonathan's usual spot is clear")
	g.player.p = pl.spot(-10.64,12.68)
	g.player.h = pl.rotation.y+PI
	g.player.sync()
	g._input_lock = 0
	g.hud.toast_slot.hide()
	t._check(q.at_post(),"Mailbox reachable at tree")
	g.interact()
	t._check(g._ask!=null,"Mail a letter")
	if g._ask!=null:
		await t._shot("nav_carta")
		g._ask_pick(3)
		t._check(q.at_post() and not q.scene.envelope.visible,"Cancel keeps letter")
		g._input_lock = 0
		g.interact()
		g._ask_pick(0)
		t._check(q.scene.envelope.visible and not q.at_post() and g.pc==20,"Posted one letter for free")
	g.hud.root.hide()
	# Plano limpio para la página del álbum. Jonathan suele pasar justo por la boca.
	var jonathan = g.named.jonathan.vis
	var was_visible: bool = jonathan.visible
	jonathan.hide()
	t._check(q.scene.real.material.get_shader_parameter("night")==0.0,"Pedestrian lights off at midday")
	await view(t,g,eye,target,"nav_dia")
	var mag = q.scene.magdalena
	# Cámaras fijas en la calle. Un plano ligado al decorado ocultaría un giro de 180°.
	var entrance := MapData.at(Vector2(-524.9,-385.0),1.68)
	var target_mag := MapData.at(mag.SITE,2.21)
	t._check(mag.to_local(entrance).z>10 and mag.global_basis.z.dot(entrance.direction_to(target_mag)) < -0.8,"Magdalena faces the approach from Florido")
	await view(t,g,MapData.at(Vector2(-520.2,-389.6),1.87),target_mag,"nav_mag_dia")
	g.set_time(22.0)
	q.refresh()
	await view(t,g,eye,target,"nav_foto")
	jonathan.visible = was_visible
	await view(t,g,entrance,target_mag,"nav_mag_llegada")
	await view(t,g,MapData.at(Vector2(-507.95,-387.71),1.68),target_mag,"nav_mag_silos")
	await view(t,g,MapData.at(Vector2(-518.22,-389.65),1.8),target_mag,"nav_magdalena")
	await view(t,g,mag.to_global(Vector3(-0.48,1.31,2.45)),mag.to_global(Vector3(0,0.87,0)),"nav_misterio")
	await view(t,g,pl.to_global(Vector3(24.6,2.1,50.4)),pl.to_global(Vector3(15.6,2.88,49.75)),"nav_belen")
	t._check(q.next_joke()!=q.next_joke(),"Different local jokes")
	t._check(q.scene.spans.size()>=30 and q.near_lights(q.scene.spans[0]),"Santa Ana both halves")
	t._check(q.scene.real.material.get_shader_parameter("night")>0.9,"Pedestrian streets lit after dark")
	await _pedestrian(t,g,q.scene.real)
	var w: int = q.scene.west_start
	var last: int = q.scene.spans.size()-1
	t._check(w>=30 and last-w>=18 and q.scene.spans[last].x>-383 and q.scene.spans[last].x<-355,"Arches stop before Garcilaso")
	t._check(q.scene.spans[0].distance_to(MapData.nodes[974])<15,"Greeting at the lights")
	for x in [82,-35,-214,-345]:
		t._check(q.scene.spans.any(func(p):return absf(p.x-x)<=13),"Lights at %d"%x)
	for i in [0,2,20,w,w+6,w+12,last-1]:
		var a: Vector2 = q.scene.spans[i]
		var b: Vector2 = q.scene.spans[i+1]
		var u := a.direction_to(b)
		if i>=w: u = -u
		var y := MapData.height(a)
		if i==0:
			await view(t,g,Vector3(111,y+1.9,71.25),Vector3(a.x,y+4.4,a.y),"nav_cruce")
		await view(t,g,Vector3(a.x+u.x*14,y+1.85,a.y+u.y*14),Vector3(a.x,y+4.0,a.y),"nav_calle%d"%i)
	g.cam_fixed = null
	g.hud.root.show()
	g.player.show()
	await _breakfast(t,g,q,true)
	var end := float(g.stats[q.KEY].fin)
	g.day_n = floori(end/24)
	g.clock = fposmod(end,24)-0.02
	q.refresh()
	t._check(q.current=="navidad" and panel.hours_left()==1,"Final minute")
	g.clock += 0.03
	q.refresh()
	t._check(q.current=="" and g.pc==20 and not g.stats.has(q.KEY),"Expires without refund")
	t._check(q.buy("navidad"),"Replay after expiry")
	date = 1221
	q.refresh()
	q.refresh()
	t._check(q.current=="navidad" and g.pc==20 and not g.stats.has(q.KEY),"21 Dec once-only refund")
	panel.open()
	await t._shot("nav_gratis")
	panel.close()
	for d in [1231,101,107]:
		date = d
		q.refresh()
		t._check(q.current=="navidad" and not q.buy("navidad") and g.pc==20,"Free through 7 January")
	await _breakfast(t,g,q,false)
	date = 107
	q.refresh()
	await _concerts(t,g,q)
	var seasonal_portal = q.scene.magdalena
	date = 108
	q.refresh()
	await t._frames(2)
	t._check(not is_instance_valid(seasonal_portal),"Magdalena removed with its lights and collisions")
	t._check(q.current=="" and q.scene==null and q.market==null and not q.at_post(),"8 January lights and mailbox gone")
	g.muebles.restore()
	t._check(g.muebles.state.items.any(func(item):return item.sku=="na_abeto") and g.armario_owned()["0"].has(20),"Keep decorations and clothing after Christmas")
	g.coop = true
	t._check(not q.buy("navidad") and g.pc==20,"No spending from co-op")
	g.coop = false
	g.stats.na_test_done = true

# Opcional en PC: navidad shots costeluces. Comparamos el mismo fotograma
# con y sin los adornos, dejando que se vacíe la cola de la GPU entre tandas.
func _cost(g,real) -> void:
	var vp: RID = g.cam.get_viewport().get_viewport_rid()
	var tree: SceneTree = g.get_tree()
	var was_paused := tree.paused
	tree.paused = true
	RenderingServer.viewport_set_measure_render_time(vp,true)
	for active in [false,true,true,false]:
		real.visible = active
		for i in 12: await RenderingServer.frame_post_draw
		var gpu := []
		var calls := []
		for i in 36:
			await RenderingServer.frame_post_draw
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			calls.append(g.cam.get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		gpu.sort()
		calls.sort()
		print("REAL_LIGHTS visible=%s calls=%d gpu_ms=%.3f"%[active,calls[18],gpu[18]])
	real.show()
	RenderingServer.viewport_set_measure_render_time(vp,false)
	tree.paused = was_paused

func _shop_photos(t,g,shops) -> void:
	var ids: Array = []
	for id in shops.anchors:
		if id.begins_with("casa_") and id!="casa_completo": continue
		if id.begins_with("balcon_") or id.begins_with("local_") or id.begins_with("lado_"): continue
		ids.append(id)
	var page := Image.create_empty(1200,850,false,Image.FORMAT_RGB8)
	for i in ids.size():
		var id: String = ids[i]
		var frame: Transform3D = shops.anchors[id]
		var eye := frame*Vector3(-0.9,-0.65,4.7)
		if id in ["rize","miguelangel","teledurum","veterinario","trasgo","reencuentro","gasolinera","pedroprix"]:
			eye = frame*Vector3(0.35,-0.48,2.9)
		var focus := frame*Vector3(0,0.12,0)
		g.player.p = Vector2(eye.x,eye.z)
		g.player.sync()
		g.player.hide()
		g.cam_fixed = [eye,focus]
		g.cam_pos = eye
		g.cam_look = focus
		g.cam.global_position = eye
		g.cam.look_at(focus)
		g.cam.fov = 46
		await t._frames(7)
		await RenderingServer.frame_post_draw
		var shot: Image = t.get_viewport().get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(300,170,Image.INTERPOLATE_LANCZOS)
		page.blit_rect(shot,Rect2i(0,0,300,170),Vector2i(i%4*300,(i%20)/4*170))
		print("VISTA ",i," ",id)
		if i%20==19 or i==ids.size()-1:
			page.save_png("res://shots/nav_negocios%d.png"%(i/20))
			page.fill(Color.BLACK)

func _pedestrian(t,g,real) -> void:
	var spans: Array = real.flakes
	print("Real and Salvador: ",spans.size()," spans, ",real.fronts.size()," shop fronts")
	t._check(spans.size()>=14 and real.fronts.size()==13,"Christmas lights in both pedestrian streets")
	t._check(g.recuerdos.scene.find_children("*","Light3D",true,false).is_empty(),"No projected lights in Christmas streets, square, market or parade")
	var deco = g.recuerdos.scene
	var safe := true
	for m in deco.find_children("*","MeshInstance3D",true,false):
		if m.mesh==null or not m.mesh.get_surface_count(): continue
		var mat = m.mesh.surface_get_material(0)
		if mat==deco.bulbs or mat==deco.pin_lights or mat==deco.glow:
			safe = safe and m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and m.gi_mode==GeometryInstance3D.GI_MODE_DISABLED
	t._check(safe and not deco.bundles.is_empty(),"Plaza, stalls and street bulbs cast no shadows or indirect light")
	# las tres casas de la calle de Alemania (luces_alemania.gd): cinco superficies en total, sin sombras y solo de cerca
	var al = real.alemania
	var light := true
	var faces := 0
	for m in al.meshes:
		light = light and m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and m.visibility_range_end<=52 and m.mesh.surface_get_material(0) in [real.material,deco.solid]
		faces += m.mesh.get_faces().size()/3
	print("Calle de Alemania: ",al.done," ",al.meshes.size()," meshes, ",faces," triangles")
	t._check(al.done.size()==3 and al.meshes.size()==5 and light and faces<9000,"Three houses of the Calle de Alemania dressed for Christmas, five cheap meshes in all")
	var shops = real.businesses
	var ids: Array = shops.ENTRIES.keys()+g.tiendas_ropa.SHOPS.keys()+g.garaje_casa.shops.keys()+["tulio","recress","vip","quiosco","henry","kebab","toti","asador","doce","cafebar","teledurum","miguelangel","sorpasso","kebabdeluxe","todopizza","rize","sopiss","clinica"]
	var missing := ids.filter(func(id):return not shops.anchors.has(id))
	t._check(missing.is_empty(),"Shop entrances, missing %s"%[missing])
	t._check(not shops.anchors.has("casa_real_1_0") and not shops.anchors.has("casa_real_3_0"),"No duplicate strips from former shop fronts")
	for garage in g.garages: ids.append("taller_"+garage.id)
	ids.append_array(["casa_stana_27_0","casa_stana_27_1","casa_stana_75_0","casa_real_44_0","casa_stana_11_0","casa_sanjose_13b_0"])
	for id in shops.UNMARKED: ids.append("local_"+id)
	for id in shops.CORNERS:
		for i in range(1,shops.CORNERS[id].size()): ids.append("lado_%s_%d"%[id,i])
	for i in g.world.sancho_lados.sancho_s.shop_fronts: ids.append("sancho_%d"%i)
	ids.append_array(["museo_azafran","electricidad","pelotazo","eslabon","tanatorio","tanatorio_sur","camiones","sa_galerias_0","estrella_chaflan_0"])
	missing = ids.filter(func(id):return not shops.anchors.has(id))
	t._check(missing.is_empty(),"Undecorated corner shops and workshops %s"%[missing])
	print("Christmas balconies: ",shops.balconies,". Sancho: ",g.world.sancho_lados.sancho_s.shop_fronts)
	t._check(shops.balconies>20 and shops.balconies<120,"Scattered residential balconies")
	var strips := 0
	var grouped := true
	for m in shops.meshes:
		grouped = grouped and m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and m.gi_mode==GeometryInstance3D.GI_MODE_DISABLED and m.visibility_range_end<=48 and m.mesh.surface_get_material(0)==real.material
		strips += m.mesh.surface_get_array_index_len(0)/3
	print("Street decorations: ",shops.anchors.size()," strips, ",shops.meshes.size()," batches, ",strips," triangles")
	t._check(grouped and shops.anchors.size()>200 and shops.meshes.size()<shops.anchors.size(),"Shop lights share material and batches without shadows")
	var cheap := true
	var triangles := 0
	for m in spans+real.fronts:
		cheap = cheap and m.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and m.visibility_range_end<=100 and m.mesh.get_surface_count()==1
		triangles += m.mesh.surface_get_array_index_len(0)/3
	print("Pedestrian lighting triangles: ",triangles)
	t._check(cheap and triangles<5000,"Single surface, limited range, no shadows")
	t._check(spans.all(func(m): return m.mesh==spans[0].mesh),"All snowflakes reuse one mesh")
	if not t.shots: return
	if OS.get_cmdline_user_args().has("--fotonegocios"): await _shop_photos(t,g,shops)
	var homes := 0
	for id in shops.anchors:
		if not id.begins_with("balcon_"): continue
		var frame: Transform3D = shops.anchors[id]
		print("BALCON ",homes," ",id)
		await view(t,g,frame*Vector3(0.7,-1.98,5.25),frame*Vector3(0,-0.79,0),"nav_balcon%d"%homes)
		homes += 1
		if homes==4: break
	for id in ["comunal","asador","reencuentro","maxiprecio","doce","cafebar","taller_nave","casa_stana_27_0","casa_real_44_0","sancho_1","electricidad","local_stana_30","lado_md_rot_3","lado_sie_ind_1","sa_galerias_1","museo_azafran","tulio","mercamona","recress","toti","koketa","henry","kebab","taller_valdeacero","taperia","quiosco","vip"]:
		if not shops.anchors.has(id): continue
		var frame: Transform3D = shops.anchors[id]
		var eye := Vector3(-1,-0.72,6)
		if id=="tulio": eye = Vector3(3.12,-0.41,5.34)
		if id=="taperia": eye = Vector3(2.5,-0.85,4.5)
		if id=="quiosco": eye = Vector3(1.48,-0.67,4.43)
		var target := Vector3(0,-0.46,0)
		if id=="tulio": target.x = 0.91
		if id=="kebab": target.y = 0.35
		await view(t,g,frame*eye,frame*target,"nav_tira_"+id)
	var p: Vector2 = g.world.real_cruce.AT
	var eye := Vector3(p.x,MapData.height(p)+1.85,p.y)
	for i in [0,1,2,3]:
		var at := eye
		if i==2: at.x -= 2.45
		var aim := at+Vector3(0,2.1,-10).rotated(Vector3.UP,[-0.22,-1.82,3.09,1.56][i])
		await view(t,g,at,aim,"nav_copo%d"%i)
		if i==2 and OS.get_cmdline_user_args().has("--costeluces"): await _cost(g,real)
	for spec in [[g.world.real_dany,2.95,6.0],[g.world.real_chuches,2.0,4.85],[g.world.real_paso,7.0,4.0],[g.world.salv_bar,3.8,4.6],
			[g.world.real_garra,3.0,5.3],[g.world.real_salvador,1.7,4.1],[g.world.salv_bazar,8.0,5.0]]:
		var shop = spec[0]
		await view(t,g,shop.to_global(Vector3(spec[1]-1.4,1.7,spec[2])),shop.to_global(Vector3(spec[1],1.7,0)),"nav_"+shop.HOUSE)

func _breakfast(t,g,q,memory: bool) -> void:
	var cake = q.breakfast
	var day: int = g.day_n
	var clock: float = g.clock
	var phase: String = g.phase
	var old: Vector2 = g.player.p
	var saved := g._load_slot(0) as Dictionary
	if memory:
		t._check(int(saved.stats.carta_reyes.wish)==0,"Letter saved with the memory")
		g.day_n += q.parade.days_until(date,g.stats[q.KEY])
		q.refresh()
		t._check(q.parade.noel and q.parade_day==0 and not cake.delivered(),"Noel in the same memory without early breakfast")
		g.day_n += 3
	else:
		date = 20261231
		q.refresh()
		t._check(not g.stats.has("carta_reyes"),"A fresh Christmas has no old wish")
		q._post(phase,1)
		date = 20270105
	g.set_time(20.0)
	q.refresh()
	t._check(not cake.delivered(),"No breakfast on the eve")
	if not memory:
		t._check(int(g.stats.get("carta_reyes",{}).get("wish",-1))==1,"December wish preserved across New Year")
		q._post(phase,2)
	if memory: g.day_n += 1
	else: date = 20270106
	g.set_time(8.0)
	q.refresh()
	t._check(cake.delivered() and not cake.near(),"Morning follows the parade, even if missed")
	g._use_door(true,g.casa)
	await t._frames(8)
	g._input_lock = 0
	t._check(cake.near(),"Breakfast at the front of the house")
	if cake.near():
		var count: int = g.comida.today()
		g.interact()
		t._check(cake.visible and g.phase=="roscon" and cake.reply==(0 if memory else 2),"The last wish survives until breakfast")
		if cake.visible:
			t._check(Touch._activity_owns_touch(g) and Touch._wanted().is_empty(),"Breakfast owns touch without gameplay controls")
			await t._shot("nav_roscon" if memory else "nav_obras")
			var back := InputEventAction.new()
			back.action = "m_back"
			back.pressed = true
			cake.input(back)
			t._check(g.phase==phase and cake.near() and g.comida.today()==count,"Can leave the slice for later")
			if not memory:
				g.stats.erase("carta_reyes")
				cake.open()
				t._check(cake.reply==3,"A slice for players without a letter")
				cake.act(true)
			cake.open()
			var tap := InputEventScreenTouch.new()
			tap.position = cake.get_global_transform()*(cake.board()*cake.EAT.get_center())
			tap.pressed = true
			cake.input(tap)
			saved = g._load_slot(0)
			t._check(g.comida.today()==count+1 and not cake.near() and saved.stats.roscon_reyes==q.invite_id and not saved.stats.has("carta_reyes"),"One helping per Christmas, persisted")
	g._use_door(false,g.casa)
	g.day_n = day
	g.set_time(clock)
	g.player.p = old
	g.player.sync()
	g._input_lock = 0

func _concerts(t,g,q) -> void:
	var concert = q.concert
	var kids = q.round_kids
	var camera = g.get_viewport().get_camera_3d()
	var finish = preload("res://scripts/sombras_vecinos.gd")
	var old_day = g.day_n
	var old_money = g.money
	var door: Vector2 = g.world.cultura.portal
	g.player.p = door
	g.player.sync()
	g.set_time(17.4)
	g._input_lock = 0
	t._check(concert.at_door(),"Casa de la Cultura entrance")
	g.interact()
	t._check(not concert.visible,"No recital before 18")
	g.set_time(19.25)
	g.hud.root.hide()
	await view(t,g,Vector3(door.x-5,MapData.foot(door)+1.78,door.y+1.3),Vector3(door.x,MapData.foot(door)+1.48,door.y),"nav_cartel")
	g.cam_fixed = null
	g.hud.root.show()
	g.hud.toast_slot.hide()
	g.player.show()
	g.player.p = door
	g.player.sync()
	for i in 3:
		g.day_n = i+3
		g._input_lock = 0
		g.interact()
		t._check(g.phase=="concierto" and concert.visible and concert.movement==i,"Recital "+str(i))
		if concert.theater==null: break
		t._check(concert.theater.guests.size()==16,"Sixteen neighbours")
		t._check((concert.comment_for("maruja")==Loc.t("nc_asides")[0])==(i==1),"Maruja knows tonight's programme")
		concert.tick(2.2)
		t._check(concert.audio.playing and concert.audio.stream.get_length()>20,"Music played")
		var room = concert.theater
		t._check(room.find_children("*","Light3D",true,false).all(func(light): return not light.shadow_enabled),"Indoor concert lighting has no shadow maps")
		var program: Array = concert.PROGRAMS[i]
		var ensemble = room.music
		t._check(concert.piece==0 and program.size()==3 and ensemble.key==program[0] and concert.audio.stream.resource_path.ends_with("/"+program[0]+".ogg"),"Three pieces starting with the original")
		t._check(Loc.t("nc_pieces")[i].size()==3,"Three titles for the programme")
		t._check(room.lens.current and g.outline.get_parent()==room.lens,"Cinema camera carries the street outline")
		if i==2:
			var framed := true
			for seat in room.guests.size():
				var eye: Vector3 = room.guests[seat].global_position+Vector3.UP*1.1
				for at in [0.01,room.ASIDE-0.01]:
					var aside: bool = room.film(room.music.length_s*0.42+at,seat,-1)
					# Varios planos en el mismo fotograma. Medir el eje del objetivo sin esperar al render.
					var local: Vector3 = room.lens.to_local(eye)
					var top: Vector3 = room.lens.to_local(eye+Vector3.UP*1.22)
					framed = framed and aside and local.z<0 and local.y<0 and Vector3.FORWARD.angle_to(local)<deg_to_rad(12)
					framed = framed and Vector3.FORWARD.angle_to(top)<deg_to_rad(room.lens.fov*0.5)
			t._check(framed,"All sixteen seats framed at both ends of the close-up")
			room.film(0,concert.last_listener,-1)
		var opening: Vector3 = room.lens.position
		var duration: float = room.music.length_s
		concert.audio.seek(2.0)
		await t._frames(8)
		t._check(not finish._outside,"Indoor shading on the audience before sunset")
		t._check(room.lens.position.distance_to(opening)>0.05,"Dolly during the opening bars")
		await t._shot("nav_escena"+str(i))
		concert.audio.seek(duration*0.25)
		await t._frames(8)
		await t._shot("nav_detalle"+str(i))
		var listener: int = concert.last_listener
		var guest = room.guests[listener]
		concert.audio.seek(duration*0.44)
		await t._frames(8)
		t._check(guest.is_barking() and guest._label.visible and guest._label.text==concert.comment_for(guest.id),"Comment on cue")
		var face: Vector3 = guest.global_position+Vector3.UP*1.1
		t._check(room.lens.is_position_in_frustum(face) and room.lens.global_position.distance_to(face)<3.3,"Close shot of the speaking neighbour")
		var tip: Vector3 = guest._label.global_position
		t._check(room.lens.is_position_in_frustum(tip+Vector3.UP*0.38) and tip.y>face.y+0.80,"Street whisper above the face with room to wrap")
		await t._shot("nav_vecino"+str(i))
		concert.audio.seek(duration*0.43+room.ASIDE)
		await t._frames(8)
		t._check(not guest.is_barking() and not guest._label.visible and room.lens.position.z<4,"Back to musicians after the aside")
		if i==2:
			await t._shot("nav_butaca1")
			concert.audio.seek(duration*0.83)
			await t._frames(8)
			t._check(room.lens.position.y>8,"Balcony for the last bars")
			var eyes := 0
			for member in room.music.cast:
				for part in member[0]._eyes_open.find_children("*","MeshInstance3D",true,false):
					if part.visibility_range_end==0: eyes+=1
			t._check(eyes>=room.music.cast.size(),"Band eyes stay visible from the balcony")
			await t._shot("nav_butaca0")
			concert.audio.stop()
			concert.tick(0.1)
			t._check(concert.applause and concert.audio.playing,"Applause")
			var spectator = room.guests[0]
			room._clap(spectator,0,1.5/2.45)
			var contact: float = spectator._hl.position.distance_to(spectator._hr.position)
			room._clap(spectator,0,2.0/2.45)
			t._check(contact<0.25 and spectator._hl.position.y>0.85 and spectator._hl.position.distance_to(spectator._hr.position)>0.70,"Hands meet and separate above the seats")
			concert.audio.seek(1.0)
			await t._shot("nav_butaca2")
			concert.audio.stop()
			concert.tick(0.1)
			t._check(spectator._hl.position.y==0.5 and spectator._hr.position.y==0.5,"Hands back in lap after applause")
			t._check(not concert.applause and concert.last_listener!=listener and room.lens.position.z>10,"Next performance and new neighbour")
		else:
			concert.audio.stop()
			concert.tick(0.1)
			concert.audio.stop()
			concert.tick(0.1)
		for j in [1,2]:
			var track: String = program[j]
			var score: Dictionary = ensemble.Score.SCORE[track]
			t._check(concert.piece==j and not concert.start and room.music==ensemble and ensemble.key==program[0] and ensemble.cursor==0,"Same musicians ready for "+track)
			t._check(ensemble.bpm==score.bpm and ensemble.length_s==score.length and ensemble.notes==score.notes,"Score and tempo for "+track)
			concert.tick(2.2)
			t._check(concert.audio.playing and concert.audio.stream.resource_path.ends_with("/"+track+".ogg") and absf(concert.audio.stream.get_length()-score.length-2)<0.1,"Matching recording for "+track)
			await t._shot("nav_"+track)
			concert.audio.seek(score.length*0.46)
			await t._frames(8)
			t._check(ensemble.cursor>0 and room.guests[concert.last_listener].is_barking(),"New performance and aside for "+track)
			concert.audio.stop()
			concert.tick(0.1)
			t._check(concert.applause and concert.audio.playing and not room.guests[concert.last_listener].is_barking(),"Applause after "+track)
			concert.audio.stop()
			concert.tick(0.1)
		concert.tick(2.2)
		t._check(concert.piece==0 and concert.audio.stream.resource_path.ends_with("/"+program[0]+".ogg") and room.music==ensemble,"Full programme loops after the third piece")
		concert.close()
		await t._frames(2)
		t._check(g.outline.get_parent()==g.cam and finish._outside==g.sun.shadow_enabled,"Street outline and shading restored")
		t._check(g.get_viewport().get_camera_3d()==camera and g.phase in ["play","free"] and not concert.audio.playing,"Free exit and camera restored")
	g.hud.root.hide()
	var at: Vector2 = kids.CORNER
	var floor_y := MapData.foot(at)
	g.player.p = at+Vector2(-5,0)
	kids.tick(0.02)
	t._check(kids.band.visible and kids.brass.playing,"Calle Real band")
	await view(t,g,Vector3(at.x-6,floor_y+1.84,at.y+1.74),Vector3(at.x,floor_y+1.13,at.y),"nav_real")
	at = kids.pos
	floor_y = MapData.foot(at)
	await view(t,g,Vector3(at.x-4,floor_y+1.63,at.y+2.6),Vector3(at.x,floor_y+1.25,at.y),"nav_portal")
	g.cam_fixed = null
	g.player.show()
	g.hud.root.show()
	g.money = 3
	g.player.p = kids.pos+kids.outward*2.15
	g.player.h = atan2(-kids.outward.x,-kids.outward.y)
	g.player.sync()
	g._input_lock = 0
	kids.tick(0.02)
	t._check(kids.following and g._ask!=null and kids.voice.playing,"Asked for a Christmas tip")
	if g._ask!=null:
		g._ask_pick(0)
		t._check(g.money==3 and g.phase in ["play","free"],"Broke players can walk away")
		g.money = 9
		g._input_lock = 0
		g.cam_fixed = [Vector3(at.x-2.27,floor_y+1.91,at.y+2.41),Vector3(at.x,floor_y+1.03,at.y)]
		g.cam_pos = g.cam_fixed[0]
		g.cam_look = g.cam_fixed[1]
		await t._frames(9)
		g.interact()
		await t._shot("nav_aguinaldo")
		if g._ask!=null: g._ask_pick(0)
		t._check(g.money==4 and kids.paid() and not kids.near(),"A single five euro tip")
		var paid_slot = g._load_slot(0)
		t._check(int(paid_slot.stats.get(kids.PAID,-1))==g.day_n and int(paid_slot.money)==4,"Saved tip")
		g._input_lock = 0
		kids._answer(true)
		t._check(g.money==4,"Stale tip choice cannot double charge")
		kids.tick(4)
		kids.tick(0.1)
		t._check(not kids.carol.visible and not kids.voice.playing,"No second collection")
		g.cam_fixed = null
	g.set_time(22)
	kids.tick(0.1)
	t._check(not kids.brass.playing and not kids.band.visible,"Street winds down")
	g.money = old_money
	g.day_n = old_day
