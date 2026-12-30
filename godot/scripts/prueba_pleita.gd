extends RefCounted

func run(t,g) -> void:
	var m = g.universidad
	var c = g.world.comunal
	var a = c.aula
	g.stats.pc_on = true
	g.stats.vizum = true
	g.stats.koke = 0
	g.stats.koke_ok = true
	g.stats.xandro_called = true
	g.stats.eco_called = true
	g.stats.eco_done = true
	g.phase = "free"
	g.set_time(12.0)
	g.si = g.Missions.index_of("tbc")
	g.save_si = g.si
	g.pc = 9
	var start: int = g.muebles.state.items.size()
	await t._hush_phone("before the university")
	t._check(not m.offered() and not a.open,"closed before Xandro")
	t._check(c._unrestored.visible and not c._courses.visible,"old paint and torn posters before reopening")
	g.stats.xandro_won = true
	g.player.p = c.spot(7.11,5.37)
	g.player.h = a.out_h+PI
	g.cam_yaw = g.player.h
	g.player.sync()
	m.tick(0.02)
	await t._frames(3)
	t._check(g.phone_call!=null and g.phone_call.npc=="asuncion","Asunción invites you after the podium")
	if g.phone_call!=null:
		g._answer_call()
		await t._skip_dialog(false)
	t._check(m.active() and m.here(),"mission active at the gate")
	g.interact()
	t._check(g.pc==9 and not a.open and g._ask==null,"cannot open on credit")
	g.pc = 12
	g._refresh_counts()
	g.hud.play_ui.visible = false
	await t._view_at(c.transform*Vector3(7,3.1,10.15),c.transform*Vector3(8.42,2.21,3.6),"uc_cerrada",49)
	if t.shots:
		await t._view_at(c.transform*Vector3(13.58,2.37,7.05),c.transform*Vector3(11.38,1.54,c._board_z()),"uc_tablon_cerrada",48)
	g.hud.play_ui.visible = true
	await t._frames(135)
	g.interact()
	await t._shot("uc_apertura")
	g._ask_pick(1)
	t._check(g.pc==12 and not a.open,"can decline without expense")
	g.interact()
	g._ask_pick(0)
	t._check(g.pc==2 and a.open and g.cine_lock,"pay 10 P.C. and open")
	t._check(not c._unrestored.visible and c._courses.visible,"replace weathered surfaces and board on payment")
	await t._frames(76)
	await t._shot("uc_verja")
	await t._frames(50)
	t._check(not g.cine_lock and c._leaf_angle>1.3,"gate swung open and camera freed")
	g.hud.play_ui.visible = false
	await t._view_at(c.transform*Vector3(7,3.1,10.15),c.transform*Vector3(8.42,2.21,3.6),"uc_abierta",49)
	if t.shots:
		await t._view_at(c.transform*Vector3(13.58,2.37,7.05),c.transform*Vector3(11.38,1.54,c._board_z()),"uc_tablon_abierta",48)
	g.hud.play_ui.visible = true
	g.player.p = c.door
	g.player.sync()
	await t._frames(38)
	t._check(g.entradas.enter_here()==a,"the gate has its own entry")
	g.interact()
	if g.inside_of!=a:
		t._check(false,"action button enters through the gate")
		g._use_door(true,a)
	await t._frames(45)
	t._check(not g._story_visit().is_empty() and g._story_visit()[0]==Loc.t("uc_obj_aula"),"classroom objective inside")
	await t._shot("uc_entrada")
	await t._view_at(a.position+Vector3(0,3.34,0.22),a.position+Vector3(0,1.08,6.51),"uc_aula",63)
	g.player.p = a.ORIGIN+Vector2(0,4.2)
	g.player.sync()
	await t._frames(14)
	g.interact()
	await t._frames(44)
	await t._shot("uc_clase")
	for i in 4: await t._skip_dialog(false)
	t._check(g.phase=="pleita","the first lesson starts directly")
	if g.phase!="pleita": return
	var p = m.panel
	p.play(1)
	t._check(p.hint and p.count==0,"miss without penalty")
	p.back()
	t._check(g.phase=="free" and not m.done() and m.opened(),"pause the lesson, keep the gate")
	await t._frames(22)
	g.interact()
	for i in 4: await t._skip_dialog(false)
	var old_touch := Touch.on
	Touch._show(true)
	t._check(Touch._activity_owns_touch(g) and Touch._wanted().is_empty(),"no walking buttons over the workshop")
	var touch := InputEventScreenTouch.new()
	touch.position = p.get_global_transform()*(p.size*0.5+Vector2(-395,97)*p._scale())
	touch.pressed = true
	g.get_viewport().push_input(touch,true)
	touch.position = p.get_global_transform()*(p.size*0.5)
	touch.pressed = false
	g.get_viewport().push_input(touch,true)
	Touch._show(old_touch)
	var right := InputEventAction.new()
	right.action = "m_right"
	right.pressed = true
	g.get_viewport().push_input(right,true)
	t._check(p.count==2,"drag and directional inputs through the game")
	await t._shot("uc_pleita")
	_finish(p)
	await t._skip_dialog(false)
	await t._frames(45)
	await t._shot("uc_placa")
	await t._skip_dialog(false)
	await t._frames(36)
	await t._shot("uc_pregunta")
	g._ask_pick(0)
	await t._skip_dialog(false)
	await t._skip_dialog(false)
	g._ask_pick(0)
	for i in 4: await t._skip_dialog(false)
	t._check(m.done() and g.pc==7 and g.muebles.state.items.size()==start+1 and g.muebles.state.items.back().sku=="serijo","first stool for the house and 5 PC once")
	if not m.done(): return
	g.interact()
	await t._shot("uc_taller")
	p.choose(1)
	_finish(p)
	g._ask_pick(1)
	t._check(g.pc==9 and m.remaining()==3 and g.stats.get("uc_donados",{}).get("serijo",0)==1,"stool for the day centre")
	g.interact()
	p.choose(2)
	_finish(p)
	g._ask_pick(1)
	t._check(g.pc==11 and a.gifts.esterilla.visible and m.remaining()==1,"donated mat in the school")
	g.interact()
	p.choose(3)
	for j in 16: p.play(p.side)
	await t._shot("uc_coser")
	_finish(p)
	await t._frames(54)
	await t._shot("uc_donar")
	g._ask_pick(1)
	t._check(g.pc==12 and m.remaining()==0 and a.gifts.espuerta.visible,"last donation capped at one")
	g.interact()
	p.choose(0)
	_finish(p)
	g._ask_pick(0)
	t._check(g.muebles.state.items.back().sku=="posavasos" and g.pc==12,"can still weave for the house")
	g.day_n += 1
	t._check(m.remaining()==5,"daily limit resets")
	var data = g._load_slot(g.slot)
	t._check(data!=null and data.stats.uc_done and int(data.stats.uc_donados.serijo)==1,"completion and gifts persisted")
	g.hud.play_ui.visible = false
	await t._view_at(a.position+Vector3(0,3.55,5.08),a.position+Vector3(0,0.84,1.9),"uc_donaciones",69)
	g.hud.play_ui.visible = true
	await _crochet(t,g,m,a)
	g._use_door(false,a)
	g._use_door(true,g.world.centro_dia.dentro)
	await t._frames(12)
	t._check(not g.inside_of.donated.is_empty() and g.inside_of.donated[0].visible,"donated serijo displayed")
	await t._view_at(g.inside_of.position+Vector3(1.7,1.34,2.73),g.inside_of.position+Vector3(2.77,0.51,0.51),"uc_centro",46)
	var room = g.inside_of
	t._check(room.doily!=null and room.doily.yarn==g.stats.get("uc_tapete"),"doily on the coffee table")
	g.set_rain(true,60.0)
	await t._frames(4)
	g.perchos._sync(false)
	t._check(g.named.felipe.look_data.top==111,"Felipe wears the jumper in the rain")
	t._check(room.knits[0]>=0 and room.knits[0]==g.stats.get("uc_abrigo"),"donated jumper on Facundo")
	t._check(room.knits.slice(1)==[g.stats.get("uc_bufanda"),g.stats.get("uc_gorro")] and room.blanket!=null and room.blanket.yarn==g.stats.get("uc_manta"),"Lola, Raimundo and donated throw")
	g.hud.play_ui.visible = false
	await t._view_at(room.position+Vector3(1.63,1.43,10.06),room.position+room.READING+Vector3.UP*0.68,"gan_butaca",47)
	await t._view_at(room.position+Vector3(5.41,2.03,5.25),room.position+Vector3(2.35,1.29,5.04),"gan_vecinos",47)
	await t._view_at(room.position+Vector3(3.43,2.38,6.82),room.position+Vector3(3.43,1.14,9.81),"gan_cafe",47)
	await t._view_at(room.position+Vector3(2.4,1.85,4.52),room.position+Vector3(2.94,1.17,6.04),"gan_facundo",50)
	g.hud.play_ui.visible = true
	g.set_rain(false,0.0)
	var gifts := {}
	for key in room.GIFTS:
		gifts[key] = g.stats.get(key,-1)
		g.stats.erase(key)
	room._show_wool(g)
	t._check(room.knits==[-1,-1,-1] and room.heads.size()==6,"restore all neighbours after switching saves")
	g.stats.merge(gifts,true)
	g._use_door(false,g.inside_of)
	g.stats.erase("uc_done")
	g.stats.erase("uc_open")
	g.stats.erase("uc_call")
	g.stats.trapos = "done"
	m.restore()
	t._check(m.offered() and not m.needs_call() and not m.active() and not a.open,"legacy save can visit without interrupting the story")
	g.chavisca = true
	m.restore()
	t._check(a.open and m.remaining()==0,"free play access without PC")

func _finish(panel) -> void:
	for i in 24:
		if not panel.visible: return
		panel.play(panel.side)

func _crochet(t,g,m,a) -> void:
	var creator := preload("res://scripts/creator.gd")
	var yarn := preload("res://scripts/lana.gd")
	g.player.p = a.ORIGIN+Vector2(0.94,4.27)
	g.player.sync()
	await t._frames(16)
	t._check(m.here() and m.prompt()==Loc.t("gan_prompt"),"Asunción's half of the table")
	g.interact()
	if m.crochet==null:
		t._check(false,"crochet panel")
		return
	var p = m.crochet
	await t._shot("gan_labor")
	p.choose(0)
	p.play(1)
	p.play(0)
	t._check(p.count==0 and p.error>=0,"wrong loop without penalty")
	var old_touch := Touch.on
	Touch._show(true)
	var touch := InputEventScreenTouch.new()
	touch.position = p.get_global_transform()*(p.size*0.5+(p._loop_at(1)-p.BASE*0.5)*p._scale())
	touch.pressed = true
	g.get_viewport().push_input(touch,true)
	touch.position.y += 52*p._scale()
	touch.pressed = false
	g.get_viewport().push_input(touch,true)
	Touch._show(old_touch)
	t._check(p.count==1,"pull a chain with touch")
	var action := InputEventAction.new()
	action.action = "m_right"
	action.pressed = true
	g.get_viewport().push_input(action,true)
	action.action = "m_accept"
	g.get_viewport().push_input(action,true)
	t._check(p.count==2,"move hook and pull with directional controls")
	p.undo()
	p.undo()
	t._check(p.count==0,"undo one cluster")
	p.play(1)
	p.back()
	p.play(0)
	t._check(p.stage=="choose","can unravel without giving anything")
	p.choose(0)
	p.play(0)
	_stitch(p)
	if p.visible: return
	g._ask_pick(0)
	var mat = g.muebles.state.items.back()
	t._check(mat.sku=="tapete" and mat.get("yarn",-1)==p.recipe(),"doily and palette kept")
	var preview: Array = g.muebles.state.items.duplicate(true)
	var table := {"uid":99980,"sku":"lacada","x":1,"z":1,"room":"sala","turn":0}
	var cloth: Dictionary = preview.back()
	cloth.merge({"room":"sala","on":table.uid,"slot":1},true)
	preview.append(table)
	g.muebles.render(preview)
	var decor = g.muebles.models.get(int(mat.uid))
	t._check(decor!=null and decor.yarn==p.recipe() and g.muebles.plan.validate(cloth,preview)=="","place the doily on a tabletop with its original colours")
	g.muebles.render(g.muebles.state.items)
	g.interact()
	p.choose(0)
	p.balls = [6,2,7]
	p.play(0)
	_stitch(p)
	g._ask_pick(1)
	t._check(m.remaining()==4 and int(g.stats.get("uc_tapete",-1))==p.recipe(),"one point and the cafe's colours")
	g.interact()
	p.choose(1)
	await t._shot("gan_lanas")
	p.play(0)
	for i in 12: p.play(p.target())
	await t._shot("gan_puntos")
	_stitch(p,true)
	await t._shot("gan_remate")
	p.play(1)
	if p.visible: return
	g._ask_pick(0)
	for i in 3: await t._skip_dialog(false)
	await t._frames(40)
	await t._shot("gan_felipe")
	await t._skip_dialog(false)
	await t._frames(50)
	await t._shot("gan_difunto")
	await t._skip_dialog(false)
	t._check(g.stats.get("uc_padre_jersey",false) and creator.wool_index in g.armario_owned()["15"] and a.people.felipe.look_data.top==111,"Felipe tries his own jumper once")
	if not g.stats.has("uc_jerseys"): return
	var first: int = p.recipe()
	g.interact()
	p.choose(1)
	p.balls = [p.balls[0],3,1]
	p.play(1)
	_stitch(p)
	g._ask_pick(0)
	t._check(g.stats.uc_jerseys.size()==2 and g.phase=="free","two patterns with identical base colour and no second cutscene")
	g.interact()
	p.choose(1)
	p.balls = [0,2,3]
	p.play(1)
	_stitch(p)
	g._ask_pick(1)
	t._check(m.remaining()==0 and g.stats.get("uc_abrigo",-1)==p.recipe(),"jumper shares the five point donation limit")
	var save = g._load_slot(g.slot)
	t._check(save!=null and save.stats.uc_jerseys.size()==2 and int(save.stats.uc_jerseys[0])==first and save.stats.uc_padre_jersey and save.stats.muebles.items.back().has("yarn"),"wool colours and scene saved")
	var pos = g.player.p
	g._open_armario()
	g._armario_input("pick_"+str(g._wardrobe_choices(15).find(creator.wool_index)))
	t._check(yarn.match_recipe(g.look_sel,g.stats.uc_jerseys)==0,"wardrobe previews the first crochet recipe")
	g._armario_input("save_1")
	g._armario_input("col_next")
	t._check(yarn.match_recipe(g.look_sel,g.stats.uc_jerseys)==1,"wardrobe switches all three colours")
	if t.shots: await t._frames(155)
	await t._shot("gan_armario")
	g._armario_input("load_1")
	t._check(yarn.match_recipe(g.look_sel,g.stats.uc_jerseys)==0,"outfit brings back the right contrast colours")
	g._close_armario(false)
	g.player.p = pos
	g.player.sync()
	# Also exercise a first jumper given away before owning a jumper.
	var kept: Array = g.stats.uc_jerseys
	g.stats.erase("uc_padre_jersey")
	g.stats.erase("uc_jerseys")
	g.day_n += 1
	await t._frames(29)
	g.interact()
	p.choose(1)
	p.play(1)
	_stitch(p)
	g._ask_pick(1)
	t._check(g.dlg!=null and not g.stats.has("uc_jerseys") and g.stats.get("uc_padre_jersey",false),"first donation also starts the father’s jumper dialogue")
	for i in 5: await t._skip_dialog(false)
	g.stats.uc_jerseys = kept
	await _winter(t,g,m,p)

func _winter(t,g,m,p) -> void:
	var creator := preload("res://scripts/creator.gd")
	var yarn := preload("res://scripts/lana.gd")
	var pos = g.player.p
	g.day_n += 1
	for i in [2,3,4]:
		var sku: String = p.WORKS[i]
		var colour: Array = [[5,2,0],[4,2,1],[4,2,0]][i-2]
		g.interact()
		if i==2:
			var touch := InputEventScreenTouch.new()
			touch.position = p.get_global_transform()*(p.size*0.5+(p._card(i).get_center()-p.BASE*0.5)*p._scale())
			touch.pressed = true
			p.input(touch)
			touch.pressed = false
			p.input(touch)
		elif i==4:
			var action := InputEventAction.new()
			action.pressed = true
			for key in ["m_down","m_right","m_accept"]:
				action.action = key
				p.input(action)
		else:
			p.choose(i)
		t._check(p.sku==sku and p.stage=="palette","choose "+sku)
		p.balls = colour
		p.queue_redraw()
		await t._shot("gan_"+sku)
		p.play(0)
		_stitch(p,true)
		t._check(p.stage=="finish" and p.count==[14,18,22][i-2],"finish "+sku)
		p.play(0)
		g._ask_pick(0)
		if i<4:
			var opt := 14 if i==2 else 0
			t._check(yarn.model(opt) in g.armario_owned()[str(opt)] and g.stats[yarn.COLLECTIONS[opt]]==[p.recipe()],"own "+sku)
			g.interact()
			p.choose(i)
			p.balls = [colour[0],1,6]
			p.play(0)
			_stitch(p)
			g._ask_pick(0)
		else:
			_drape(t,g,p)
		if i==4: g.day_n += 1
		g.interact()
		p.choose(i)
		p.balls = colour
		p.play(0)
		_stitch(p)
		g._ask_pick(1)
		t._check(int(g.stats.get("uc_"+sku,-1))==p.recipe() and m.remaining()==[3,1,2][i-2],"donate "+sku)
	g._open_armario()
	for opt in [15,14,0]:
		g._armario_input("section_"+str(opt))
		g._armario_input("pick_"+str(g._wardrobe_choices(opt).find(yarn.model(opt))))
		t._check(yarn.match_recipe(g.look_sel,g._knits(opt),opt)==0,"independent knits "+str(opt))
	g._armario_input("save_2")
	if t.shots: await t._frames(150)
	await t._shot("gan_invierno")
	for opt in [0,14]:
		g._armario_input("section_"+str(opt))
		g._armario_input("col_next")
		t._check(yarn.match_recipe(g.look_sel,g._knits(opt),opt)==1,"switch knit "+str(opt))
	g._armario_input("load_2")
	var dressed := creator.look(g.look_sel)
	t._check(dressed.get("hat_yarn",[])==yarn.colours(yarn.encode([4,2,1])) and dressed.get("scarf_yarn",[])==yarn.colours(yarn.encode([5,2,0])) and dressed.shirt2==yarn.colours(int(g.stats.uc_jerseys[0]))[1],"restore entire wool outfit")
	g._close_armario(true)
	var save = g._load_slot(g.slot)
	t._check(save!=null and creator.clean(save.look)==g.look_sel and int(save.stats.muebles.items.back().yarn)==p.recipe(),"worn colours and blanket saved on disk")
	g.player.p = pos
	g.player.sync()

func _drape(t,g,p) -> void:
	var items: Array = g.muebles.state.items.duplicate(true)
	var blanket: Dictionary = items.back()
	var chair := {"uid":99981,"sku":"petroleo","x":1,"z":1,"room":"sala","turn":1}
	blanket.merge({"room":"sala","x":1,"z":1},true)
	items.append(chair)
	var plan = g.muebles.plan
	blanket.merge(plan.perch(blanket,items),true)
	t._check(blanket.sku=="manta" and blanket.get("on")==chair.uid and plan.validate(blanket,items)=="","attach blanket to chair")
	g.muebles.render(items)
	var model = g.muebles.models.get(int(blanket.uid))
	t._check(model!=null and model.yarn==p.recipe() and model.draped_on==chair.sku and model.position==plan.centre(chair),"drape uses handmade pattern")
	var turn: Dictionary = chair.merged({"turn":2},true)
	var after: Array = plan.carry(items,items.size()-1,turn)
	t._check(after[-2].turn==2 and plan.validate(after[-2],after)=="","blanket turns with chair")
	var second := blanket.merged({"uid":99982},true)
	t._check(plan.validate(second,items)=="mob_busy","only one blanket on a seat back")
	var fits := true
	for id in ["sofa_casa","butaca_casa","sillon_eufrasia","pales","mecedora","damasco","tejano"]:
		chair.sku = id
		fits = fits and plan.perch(blanket,[chair]).get("on")==chair.uid and plan.validate(blanket,[chair,blanket])==""
		g.muebles.render([chair,blanket])
		fits = fits and g.muebles.models[int(blanket.uid)].draped_on==id
	t._check(fits,"blanket fits inherited furniture, Eufrasia’s chair and different backrests")
	chair.sku = "lacada"
	t._check(plan.perch(blanket,[chair]).is_empty() and plan.validate(blanket,[chair,blanket])=="mob_out","no hanging blanket on a dresser")
	g.muebles.render(g.muebles.state.items)

func _stitch(p,stop := false) -> void:
	for i in 40:
		if not p.visible or (stop and p.stage=="finish"): return
		p.play(p.target())
