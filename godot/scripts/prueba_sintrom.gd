extends RefCounted
const Press = preload("res://scripts/foto_prensa.gd")

func at(g,p: Vector2) -> void:
	g.player.p = p
	g.player.sync()
	g._input_lock = 0
	g._door_cool = 0
	g.sintrom.tick(0.01)

func skip(g) -> void:
	for i in 55:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

# Capture the short key response before the usual 20-frame screenshot wait.
func _press_shot(t,tag: String,frames := 4) -> void:
	# The camera needs the same time to move when no screenshots are saved.
	await t._frames(frames)
	if not t.shots: return
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_png("res://shots/sin_"+tag+".png")

func _beat(ui,offset := 0.0) -> void:
	ui.t = (ui.first+ui.step*ui._spacing()+offset)/2.5

func _rehearsal(t,g,ui) -> void:
	var scene = g.sintrom.scene
	var eye: Transform3D = g.cam.global_transform
	var fov: float = g.cam.fov
	ui.start()
	await t._frames(3)
	var opening: Vector3 = g.cam.global_position
	if g.world.cuevas.dentro.station>0:
		t._check(ui.music.playing and ui.music.bus==&"Music" and ui.music.pitch_scale>0.96 and ui.music.pitch_scale<1.04,"Dance music on the club track, locked to the lane")
		t._check(g.world.cuevas.dentro._speaker.stream_paused or not g.world.cuevas.dentro._speaker.playing,"The normal speaker stays silent during a round")
	var press := InputEventKey.new()
	press.physical_keycode = KEY_LEFT
	press.pressed = true
	ui.input(press)
	t._check(ui.grade=="wait" and ui.step==0 and ui.pressed==0,"A very early key is acknowledged and the arrow stays")
	_beat(ui)
	ui.input(press)
	t._check(ui.grade=="perfect" and ui.earned==10 and ui.score==10 and ui.step==1,"Keyboard bullseye and visible points")
	await _press_shot(t,"clavao")
	_beat(ui,0.36)
	var tap := InputEventScreenTouch.new()
	tap.position = ui.get_global_transform()*ui.board()*ui.hits[1].get_center()
	tap.pressed = true
	ui.input(tap)
	t._check(ui.grade=="good" and ui.streak==2 and ui.earned==7 and ui.score==17,"Touch hit on the re-used button, including streak")
	await _press_shot(t,"palmas",11)
	t._check(g.cam.global_position.distance_to(opening)>0.6,"Camera crosses the floor")
	ui.seq[2] = 2
	_beat(ui)
	var stick := InputEventAction.new()
	stick.action = "m_down"
	stick.pressed = true
	ui.input(stick)
	t._check(ui.grade=="wrong" and ui.pressed==3 and ui.wanted==2 and ui.streak==0 and ui.step==3,"Distinguish a wrong direction from a missed beat")
	await _press_shot(t,"otra")
	_beat(ui,-0.65)
	ui.input(stick)
	t._check(ui.step==3 and ui.grade=="wrong","Held menu stick does not spend the next arrow")
	stick.pressed = false
	ui.input(stick)
	stick.pressed = true
	ui.input(stick)
	t._check(ui.step==4 and ui.grade=="early","Release and repeat gives a fresh edge")
	_beat(ui,0.64)
	ui.action(ui.seq[ui.step])
	t._check(ui.grade=="late" and ui.step==5,"Just too late")
	_beat(ui,0.83)
	ui.tick(0)
	t._check(ui.grade=="miss" and ui.pressed==-1 and ui.step==6 and ui.score==17,"No press this time")
	await _press_shot(t,"sin_pulsar")
	ui.seq[6] = 2
	_beat(ui)
	ui.action(2)
	await _press_shot(t,"vuelta",8)
	ui.seq[7] = 3
	_beat(ui)
	ui.action(3)
	await _press_shot(t,"equilibrio",11)
	ui.close()
	t._check(not ui.music.playing and ui.music.stream==null,"Drop the second playhead on cancel")
	t._check(scene.pair.is_empty() and not g.sintrom.fixed and g.cam.global_transform.is_equal_approx(eye) and g.cam.fov==fov,"Cancel returns the actor, camera and lens")
	ui.open("baile")
	ui.partner_index = 2
	ui.mode = 2
	ui.start()
	_beat(ui,0.57)
	ui.action(0)
	t._check(ui.grade=="good" and ui.step==1,"Arturito gives extra room on hard")
	ui.close()
	ui.open("baile")
	ui.partner_index = 0
	ui.mode = 2
	ui.start()
	_beat(ui,0.57)
	ui.action(0)
	t._check(ui.grade=="late","Same beat with Paca is outside the gold interval")
	ui.close()
	ui.mode = 0

# Model bounds in the same local coordinates as the two racks and counter.
func _check_bego(t,club,actor) -> void:
	var room: Transform3D = club.global_transform.affine_inverse()
	var bounds := AABB()
	for part in actor.find_children("*","MeshInstance3D",true,false):
		if not part.is_visible_in_tree() or part.mesh==null: continue
		var b: AABB = (room*part.global_transform)*part.get_aabb()
		bounds = bounds.merge(b) if bounds.has_volume() else b
	t._check(bounds.has_volume() and bounds.position.x>club.CLOAK_BAY.x and bounds.end.x<club.CLOAK_BAY.y and bounds.position.z>0.60 and bounds.end.z<1.98 and is_equal_approx(bounds.position.y,club.CLOAK_POS.y),"Bego clears clothes, rails, wall and counter: %s"%bounds)

func _rack_practice(t,g,ui) -> void:
	var q = g.sintrom
	_check_bego(t,g.world.cuevas.dentro,q.scene.cast.bego)
	t._check(ui.cursor==1,"Accept starts the shift on the default difficulty")
	await t._shot("sin_ejemplo")
	ui.action(1)
	ui.coats = [2,4,1]
	ui.clients = [4,2,-1,1]
	ui.tick(15.0)
	t._check(ui.review and ui.step==0 and ui.limit==0,"Easy leaves time to learn the numbered pegs")
	await t._shot("sin_perchas")
	ui.action(0)
	await t._frames(3)
	t._check(not ui.review and ui.limit-ui.t>11 and ui.hits.has(0),"Timed requests start after hiding the coats")
	await t._shot("sin_pedido")
	var tap := InputEventScreenTouch.new()
	tap.position = ui.get_global_transform()*ui.board()*ui.hits[0].get_center()
	tap.pressed = true
	ui.input(tap)
	t._check(ui.grade=="wrong" and ui.pressed==0 and ui.wanted==1 and ui.score==0,"Wrong peg reveals the right coat")
	ui.action(1)
	t._check(ui.step==0 and ui.score==0,"No second press during feedback")
	await _press_shot(t,"percha_fallo",6)
	ui.tick(1.7)
	t._check(ui.step==1 and ui.coats==[2,-2,1],"Bego returns the right coat, keeping the other one available")
	ui.action(1)
	t._check(ui.grade=="" and ui.step==1,"Empty pegs cannot cost a turn")
	var move := InputEventAction.new()
	move.action = "m_right"
	move.pressed = true
	ui.input(move)
	t._check(ui.cursor==2,"Menu navigation skips empty pegs")
	move.action = "m_down"
	ui.input(move)
	t._check(ui.cursor==3,"Down jumps to the no-coat button")
	move.action = "m_right"
	ui.input(move)
	ui.action(ui.cursor)
	await t._frames(2)
	t._check(ui.hint and ui.cursor==0 and not ui.hits.has(4) and not ui.hits.has(1),"One hint per request, focus returns to a full peg")
	var accept := InputEventAction.new()
	accept.action = "m_accept"
	accept.pressed = true
	ui.input(accept)
	t._check(ui.score==5 and ui.grade=="good","Assisted return earns five points")
	await _press_shot(t,"percha_acierto")
	ui.tick(1.1)
	t._check(not ui.hint and ui.step==2,"The next customer gets the full score again")
	ui.action(3)
	ui.tick(1.1)
	t._check(ui.score==15 and ui.step==3 and ui.coats[2]==1,"Shirtsleeves earn ten without taking a coat")
	ui.close()
	for level in [1,2]:
		ui.open("ropero")
		ui.mode = level
		ui.start()
		ui.tick(6.1)
		t._check(not ui.review and ui.coats.size()==3+level and is_equal_approx(ui.limit-ui.t,12.0-level),"Timed memory and full first turn at level "+str(level))
		ui.tick(12.1)
		t._check(ui.grade=="timeout" and ui.score==0 and ui.wanted==ui.coats.find(ui.clients[0]),"Timeout shows the answer at level "+str(level))
		ui.close()
	ui.open("ropero")
	ui.start()
	ui.action(0)
	ui.clients = ui.coats.duplicate()+[-1]
	for i in 3:
		ui.action(i)
		ui.tick(1.1)
	t._check(ui.cursor==3 and ui._rack_choices()==[3],"No paid hint when all the pegs are empty")
	ui.close()
	ui.open("ropero")
	t._check(ui.page=="intro" and ui.mode==0 and "ropero" not in q.shifts(),"Practice leaves no completed shift")

func _bar_practice(t,g,ui) -> void:
	var money: int = g.money
	for n in [2,0]:
		ui.mode = n
		ui.start()
		var round = ui.bar
		t._check(ui.total==(9 if n else 5) and round.order.size()==(3 if n else 2),"Bar order and shift length match the difficulty")
		ui.action(1)
		t._check(round.glass.is_empty() and round.left==round.length,"The customer gets the first word")
		ui.tick(1.1)
		ui.action(5)
		ui.tick(0.1)
		t._check(round.state=="delivery" and round.result=="wrong" and ui.score==0,"Incomplete drinks are rejected")
		if n==2:
			ui.tick(3)
			ui.tick(1.1)
			t._check(round.rush and round.left==round.length and round.length<5.0,"Rush order starts on a full, shorter clock")
			for ingredient in round.order: ui.action(ingredient)
			ui.action(5)
			ui.action(5)
			for j in 4: ui.tick(0.65)
			t._check(round.state=="delivery" and ui.score==4 and ui.streak==1,"Rapid pours finish before delivery and double taps cannot score twice")
			ui.tick(3)
			ui.tick(1.1)
			round.order = [2,0,3]
			ui.tick(2.5)
			t._check(round.state=="change" and round.order==[1,0,3] and not round.extra and round.note.text==Loc.t("sin_bar_changes")[1],"Only the lemon is crossed out, without extra time before pouring")
		ui.close_bar()
	ui.mode = 1
	ui.start()
	var b = ui.bar
	ui.tick(1.1)
	t._check(ui.total==7 and b.left==b.length and b.state=="mix","The clock starts after the camera settles")
	b.stock[1] = 0
	b.order = [1,3]
	await t._frames(2)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = ui.get_global_transform()*ui.board()*Vector2(333,615)
	ui.input(touch)
	t._check(b.stock[1]==4 and b.glass.is_empty(),"Restock does not pour")
	ui.tick(1.0)
	ui.action(2)
	t._check(b.mismatch()==0,"First wrong ingredient is marked")
	ui.action(4)
	t._check(b.glass.is_empty() and b.mismatch()<0,"Discard and recover")
	ui.tick(0.9)
	ui.action(1)
	ui.tick(0.3)
	await _press_shot(t,"chorro",1)
	b.change_at = 0.1
	var before: float = b.left
	ui.tick(0.1)
	var held: float = b.left
	ui.action(3)
	ui.tick(0.25)
	t._check(b.state=="change" and b.replaced==1 and b.order[0]!=1 and is_equal_approx(held,before+1.9) and b.left==held and b.glass==[1],"Changed order holds time and input, with two seconds for a restart")
	await _press_shot(t,"cambio")
	ui.tick(2.4)
	ui.tick(19)
	t._check(b.result=="timeout" and ui.score==0 and ui.streak==0,"Late service earns nothing")
	ui.close()
	t._check(g.money==money and not g.sintrom.fixed and g.fiesta.ezequiel.visible,"Abandoning a shift restores the club without paying")

func _bar_shift(t,g,ui) -> void:
	var start: int = g.money
	for i in ui.total:
		if i>0: ui.tick(1.1)
		var b = ui.bar
		t._check(b.state=="mix" and not b.rush and b.change_at<0 and b.order.size()==2,"Easy service without rush or changes")
		for ingredient in b.order:
			if b.stock[ingredient]==0: ui.action(ingredient)
			ui.action(ingredient)
		ui.action(5)
		for j in 10:
			if b.state!="tray": break
			ui.tick(0.65)
		t._check(b.state=="delivery" and b.gain==(4 if i>=2 else 3),"Quick service and tips from the third drink")
		if i==2:
			ui.tick(0.7)
			await _press_shot(t,"propina",2)
		ui.tick(5.6)
	t._check(ui.page=="remate" and ui.bar.state=="boss","Ezequiel recognises a perfect shift")
	await _press_shot(t,"perfecto")
	ui.action(0)
	t._check(g.money==start+ui.score and ui.score==18 and not g.sintrom.fixed,"Bar pays once and returns the camera")

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_sintrom_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	var q = g.sintrom
	var ui = q.panel
	var day = g.world.centro_dia.dentro
	var club = g.world.cuevas.dentro
	t._check(not q.available(),"No access before the sewing machine")
	g.fondo_casa.ocio_quiet = true
	g._dev_side("sintrom")
	g.eventos.set_paused(true)
	g.set_time(10.0)
	g.stats.mazo_dia = g.day_n
	t._check(not q._morning(),"No phone on the day of chapter 14")
	g.stats.mazo_dia = g.day_n-1
	g.coop = true
	t._check(not q.available(),"No commission in multiplayer")
	g.coop = false
	g.chavisca = true
	t._check(not q.available(),"No invitation in free exploration")
	g.chavisca = false
	g.diario.clear()
	q.tick(0.01)
	await t._frames(20)
	t._check(g.phone_call!=null and g.phone_call.npc=="paca","Paca calls the next morning (%s, %s)"%[q.stage(),g.phase])
	if g.phone_call!=null:
		g._answer_call()
		skip(g)
	t._check(q.stage()=="centro","Invitation accepted")
	if q.stage()!="centro":
		return
	g._use_door(true,day)
	at(g,day.in_spawn)
	await t._frames(22)
	t._check(q.here()=="centro","Commission by the entrance")
	g.interact()
	await t._frames(10)
	g.hud.toast_slot.hide()
	g.hud.dlg_text.visible_characters = -1
	await t._shot("sin_reunion")
	skip(g)
	t._check(ui.visible and ui.page=="apoyos","Meeting leads to the ballot")
	if not ui.visible: return
	await t._frames(4)
	await t._shot("sin_apoyos")
	ui.close()
	q.support("pocha")
	q.support("pocha")
	g.stats.noria_partidas = {"bingo":[1,0]}
	t._check(q.supports().size()==2,"Each activity counted once, no need to win")
	g.stats.perchos_partidas = 1
	g.stats.petanca = 6
	g.stats.noria_hermanos = 5
	t._check(q.supports().size()==5,"Earlier side stories and perchos count")
	g.interact()
	skip(g)
	g._use_door(false,day)
	t._check(q.stage()=="obra","Need the hall restored")
	var pc: int = g.pc
	g.fiesta.fix(true)
	at(g,g.fiesta.fix_spot())
	t._check(pc-g.pc==30 and q.here()=="trato","Actual renovation costs 30")
	g.interact()
	t._check(g._ask!=null,"Two short replies to Ezequiel")
	if g._ask==null: return
	await t._frames(14)
	await t._shot("sin_trato")
	g._ask_pick(1)
	skip(g)
	t._check(q.stage()=="fiesta" and q.here()=="wait","Booking and waiting")
	g.interact()
	if g._ask!=null: g._ask_pick(0)
	await t._frames(12)
	t._check(club.open and q.afternoon() and g.fiesta.open(),"Party opens at 18")
	g._use_door(true,club)
	await t._frames(28)
	t._check(q.scene!=null and q.scene.kind=="tarde","Afternoon decorations and guests")
	if q.scene==null: return
	t._check(g.escenas.on and g.cine_lock and q.fixed and g.dlg!=null,"First visit introduces both flights")
	for i in 3:
		if g.dlg==null: return
		t._check(g.dlg.lines[0]==Loc.t("sin_visita")[i],"Tour line "+str(i))
		g.hud.dlg_text.visible_characters = -1
		g.dlg.shown = 10000
		if t.shots: await t._frames([135,50,106][i])
		await t._shot(["sin_azotea","sin_paca","sin_kueva"][i])
		g.dlg.cool = 0
		g.dialog_advance()
	t._check(g.stats.get("sin_visita",false) and not g.cine_lock and not g.escenas.on and not q.fixed and g.player.visible,"Tour hands control back")
	t._check(g._load_slot(0).stats.get("sin_visita",false),"Tour remembered on disk")
	t._check(club.has_node("SubidaAzotea") and club.has_node("BajadaKueva"),"Two permanent signs")
	var landing: Vector2 = club.INSIDE+Vector2(10.6,club.K_Z0)
	t._check(club.kueva_mix(club.in_spawn)==0 and club.kueva_mix(landing)>club.kueva_mix(landing-Vector2(0,2)) and club.kueva_mix(landing-Vector2(0,2))>0 and club.kueva_mix(club.kueva_spots[0])>0.99,"Bass starts at the landing")
	g._use_door(false,club)
	q.tick(0.01)
	g._use_door(true,club)
	await t._frames(8)
	t._check(not g.escenas.on and g.dlg==null and not q.fixed and q.shifts().is_empty(),"No replay, no extra task")
	at(g,club.INSIDE+Vector2(0,4))
	await t._frames(22)
	q.scene.quiet = 0
	await t._frames(4)
	t._check(q.scene.remark_time>0 and q.scene.remark.is_visible_in_tree(),"First hint uses the neighbours' murmurs")
	await t._shot("sin_murmullo")
	var passer = q.scene.regular
	var hi := false
	var lo := false
	for i in 400:
		q.scene._stroll(0.1)
		hi = hi or (passer.position.y>0.2 and passer.position.y<1.4)
		lo = lo or passer.position.y < -2.0
	t._check(hi and lo and passer.collision_layer==0,"A regular walks both flights without blocking them")
	for k in q.GAMES:
		at(g,club.INSIDE+q.SPOTS[k])
		t._check(q.here()==k,"Accessible station "+k)
		g.interact()
		if k=="barra" and g.dlg!=null and t.shots:
			g.dlg.shown = 10000
			g.hud.dlg_text.visible_characters = -1
			await t._shot("sin_ezequiel")
		skip(g)
		t._check(ui.visible and ui.station==k,"Open "+k)
		if not ui.visible: return
		if k=="baile":
			await _rehearsal(t,g,ui)
		else:
			if k=="ropero": await _rack_practice(t,g,ui)
			elif k=="barra": await _bar_practice(t,g,ui)
			ui.close()
		t._check(k not in q.shifts() and g.player.visible,"Back does not complete "+k)
		g.interact()
		skip(g)
		await t._frames(4)
		if k=="baile": await t._shot("sin_parejas")
		if k=="barra":
			t._check(g.stats.get("sin_bar_aprendida",false) and ui.page=="intro","Ezequiel’s instructions remembered after backing out")
		ui.start()
		if k=="barra": ui.tick(1.1)
		await t._frames(8)
		await t._shot("sin_"+k)
		match k:
			"baile":
				ui.t = 0
				while ui.page=="play":
					ui.t = (ui.first+ui.step*ui._spacing())/2.5
					ui.action(ui.seq[ui.step])
				t._check(ui.page=="remate" and q.fixed and ui.grade=="perfect","Last verdict before the result")
				ui.tick(0.8)
				t._check(not q.fixed and q.scene.pair.is_empty() and ui.music.stream==null,"Camera released at the end of the last figure")
				t._check(ui.score>=75 and g.stats.sin_premio,"Shirt won by dancing")
			"barra": await _bar_shift(t,g,ui)
			"ropero":
				ui.action(0)
				for i in 7:
					if ui.page!="play": break
					var k2: int = ui.clients[ui.step]
					ui.action(ui.coats.find(k2) if k2>=0 else ui.coats.size())
					if i==ui.total-1:
						t._check(ui.page=="remate" and k in q.shifts(),"Final answer remains visible while the shift is saved")
					ui.tick(1.1)
				t._check(ui.score==40,"Cloakroom includes one customer without a coat")
		t._check(ui.page=="result" and k in q.shifts(),"Finished "+k)
		ui.close()
		await t._frames(4)
	t._check(q.stage()=="gusano" and q.scene.down,"The worm starts after three activities")
	t._check(g.comunidad.met("bego") and not g.comunidad.met("manolo"),"The cloakroom introduces Begoña alone")
	if not q.scene.down: return
	await t._frames(8)
	await t._shot("sin_gusano")
	if t.shots:
		await Press.shoot(g,club.to_global(Vector3(0,1.86,2.0)),club.to_global(Vector3(0,0.99,7.14)),33.0,"sin_prensa")
	skip(g)
	t._check(q.stage()=="abrigo","Gerardo is alive")
	at(g,club.INSIDE+q.SPOTS.ropero)
	g.interact()
	await t._frames(8)
	if g.dlg!=null: g.dlg.shown = 10000
	g.hud.dlg_text.visible_characters = -1
	await t._shot("sin_bego")
	skip(g)
	t._check(ui.visible and ui.page=="abrigo","Search the mink coat")
	ui.action(2)
	ui.action(1)
	t._check(ui.page=="list","Number 42 and Maruja's note")
	await t._frames(3)
	await t._shot("sin_lista")
	ui.action(0)
	if t.get_tree().process_frame.is_connected(t._read_news):
		t.get_tree().process_frame.disconnect(t._read_news)
	var gain: int = g.pc
	skip(g)
	q._finish()
	t._check(q.done() and g.pc==gain+5 and g.diario.issues().filter(func(x):return x.id=="sintrom").size()==1,"A single edition and 5 PC")
	t._check("furgoneta" in g.multiusos.available_secrets() and "papeles" not in g.multiusos.available_secrets(),"Chapter 15 rumour")
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.sintrom=="done" and saved.stats.sin_turnos.size()==3,"Disk checkpoint")
	await t._frames(24)
	t._check(g.diario.front!=null and g.diario.front.find_children("*","TextureRect",true,false).any(func(pic): return pic.texture!=null and pic.texture.resource_path=="res://assets/diario/sintrom.png"),"Gerardo and Venancio in the newspaper")
	if g.diario.front!=null:
		await t._shot("sin_portada")
		g.diario.close()
	g.diario.clear()
	var editions: Array = []
	g.diario.agenda(editions,Callable(),Callable())
	editions.front()["do"].call()
	t._check(g.diario.reading and g.diario.front!=null and editions.front().issue.id=="sintrom","Archive reopens the party")
	g.diario.close()
	t._check(g.inventario.key_items().any(func(o): return o.id=="ficha_sintrom"),"Coat evidence goes in the bag")
	g.weekday = 1
	g.day_n += 1
	g.set_time(19)
	q.tick(0.01)
	t._check(not q.afternoon(),"No permanent daytime opening")
	g.weekday = 6
	q.tick(0.01)
	t._check(q.afternoon(),"Weekly Sunday party")
	g.set_time(23.5)
	q.tick(0.01)
	t._check(q.scene!=null and q.scene.kind=="noche","Normal nights remain available")
	t._check(not g.cine_lock and not q.fixed,"The regular night opens without the tour")
	at(g,club.INSIDE+q.SPOTS.baile)
	g.interact()
	t._check(ui.visible,"Post-story dancing")
	if ui.visible:
		var trophies: int = g.stats.get("sin_copas",0)
		ui.start()
		while ui.page=="play":
			ui.t = (ui.first+ui.step*ui._spacing())/2.5
			ui.action(ui.seq[ui.step])
		ui.tick(0.8)
		t._check(int(g.stats.get("sin_copas",0))==trophies+1,"Post-story dance contest")
	ui.close()
	at(g,club.INSIDE+q.SPOTS.ropero)
	g.interact()
	if g._ask!=null: g._ask_pick(0)
	skip(g)
	t._check(g.stats.get("sin_bego",0)==1,"Bego offers an errand after the case")
	g._use_door(false,club.azotea)
	at(g,club.azotea.out_spawn+Vector2(sin(club.azotea.out_h),cos(club.azotea.out_h))*1.6)
	t._check(q.here()=="foto","Reachable rooftop camera")
	if q.here()=="foto":
		g.interact()
		await t._frames(20)
		await t._shot("sin_foto")
		ui.action(0)
		ui.action(0)
		g._use_door(true,club.azotea)
		at(g,club.INSIDE+q.SPOTS.ropero)
		g.interact()
		skip(g)
		t._check(g.stats.sin_bego==3 and q.photo_done() and not q.fixed,"Photo returned")
		t._check(g.comunidad.met("manolo") and g.comunidad.kin("bego").size()==1,"The rooftop photo introduces Manolo")
		g._use_door(false,club)
	q.tick(0.01)
	t._check(q.scene==null,"Temporary guests removed on exit")
