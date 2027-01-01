extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g._end_cutscene()
	await t._frames(8)
	var f = g.fondo_casa
	var m = f.monedero
	var n = f.edmundo
	var p = g.paseos
	# The suite moves the player between the bank, the bar and a distant unloaded
	# street. Restore the street camera before the next visibility probe.
	var view := [g.player.h,g.cam_yaw,g.cam_pitch,g.cam_pos,g.cam_look,g.cam.transform,g.cam.fov]
	var orig := [g.day_n,g.weekday,g.clock,p.on,g.dev_blind,g.player.p,g.chavisca,g.phase]
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	p.on = true
	g.set_rain(false,1e9)
	var far := Vector2(7000,7000)
	g.player.p = far
	g.weekday = 2
	g.set_time(11.0)
	f._place_edmundo()
	var bank = g.world.bancosancho.banco
	t._check(not n.away and not p.out(n) and n.p.distance_to(bank.manager_spot)<0.1,"Edmundo is at his desk")
	g._use_door(true,bank)
	await t._frames(34)
	g.player.p = bank.client_spot
	g.player.sync()
	n.show()
	m._quiet = 0.0
	m._t = 0.0
	m.tick(1.7)
	t._check(g.indoors and m._mode=="banco" and m._props.has("taco") and m._props.taco.visible and n.is_barking(),"Bills and murmurs inside Banco Cantabria")
	if t.shots: await _portrait(t,g,n,"edmundo_banco")
	for time in [6.8,11.0,16.0]:
		m._pose("banco",time)
		if time==11: t._check(m._props.carpeta.visible and not m._props.taco.visible,"Contracts replace bills")
	g.talk_npc = n
	m.tick(0.1)
	t._check(not m._props.values().any(func(o): return o.visible) and not n.is_barking(),"No paperwork or murmur in dialogue")
	g.talk_npc = null
	await _tape(t,g,n)
	g._use_door(false,bank)
	await t._frames(34)
	g.player.p = far
	for plan in [[2,14.5,"cafe"],[0,17.1,"tasar"],[2,21.5,"bar"],[5,11.0,"plaza"],[0,7.0,"barrio"]]:
		g.weekday = plan[0]
		g.set_time(plan[1])
		p.horarios.reset()
		f._place_edmundo()
		t._check(p.out(n) and m.activity==plan[2] and m.arrived and not n.away,"Outing %s, %s at %s"%[plan,m.activity,n.p])
		g.player.p = n.p+Vector2(3,0)
		n.show()
		n.anim(false,0.01,0)
		n.tick_bark(30)
		m._quiet = 0.0
		m.tick(1.7)
		if m.activity=="cafe":
			t._check(m._props.has("cafe") and m._props.cafe.visible,"Coffee at the Rize")
			if t.shots: await _portrait(t,g,n,"edmundo_cafe")
		if m.activity=="bar":
			t._check(not n.neck.transform.is_equal_approx(Transform3D.IDENTITY),"He keeps the beat")
			if t.shots: await _portrait(t,g,n,"edmundo_onis")
		if plan[2]=="plaza":
			var strike = g.multiusos
			var was := [strike.at,strike.n.away,strike.n.p]
			strike.at = "huelga"
			strike.n.away = false
			strike.n.p = n.p+Vector2(2,0)
			n.tick_bark(30)
			m.tick(0.9)
			m.tick(0.1)
			t._check(n._hr.position.y>1.45 and n.is_barking(),"A fist at the picket line")
			m.tick(1.35)
			m.tick(0.1)
			t._check(absf(n._hr.position.x)<0.12 and n._hr.position.z>0.3,"Edmundo straightens his tie")
			strike.at = was[0]
			strike.n.away = was[1]
			strike.n.p = was[2]
		g.player.p = far
	g.weekday = 0
	g.set_time(8.5)
	f._place_edmundo()
	t._check(not p.out(n) and m.activity=="" and n.p.distance_to(bank.manager_spot)<0.1,"Return to work clears motion and route")
	_market(t,g,n)
	_checks(t,g,n)
	_shirt(t,g,n)
	_week(t,g,n)
	g.day_n = orig[0]
	g.weekday = orig[1]
	g.set_time(orig[2])
	p.on = orig[3]
	g.dev_blind = orig[4]
	g.player.p = orig[5]
	g.player.h = view[0]
	g.cam_yaw = view[1]
	g.cam_pitch = view[2]
	g.cam_pos = view[3]
	g.cam_look = view[4]
	g.cam.transform = view[5]
	g.cam.fov = view[6]
	g.cam.reset_physics_interpolation()
	g.chavisca = orig[6]
	g.phase = orig[7]
	g.player.sync()
	f._place_edmundo()

func _portrait(t,g,n,file: String) -> void:
	g.phase = "selfshot"
	g.hud.play_ui.hide()
	g.player.hide()
	g.lights.tick(0.5,n.p)
	var centre: Vector3 = n.global_position+Vector3.UP*1.52
	var d := Vector3(sin(n.h),0,cos(n.h))
	var bank := file=="edmundo_banco"
	var pos := centre+d*(2.25 if bank else 3.93)+Vector3.UP*(0.68 if bank else 0.49)+d.cross(Vector3.UP)*(-0.96 if bank else 0.84)
	var fov := 63 if bank else 42
	if file=="edmundo_cafe":
		var cafe = g.world.rize
		var along: Vector2 = cafe.CN.direction_to(cafe.CS)
		var walk: Vector2 = along*2.7+Vector2(-along.y,along.x)*0.95
		pos = centre+Vector3(walk.x,0.42,walk.y)
		fov = 55
	await t._view_at(pos,centre,file,fov)
	g.player.show()
	g.hud.play_ui.show()
	g.phase = "free"

func _checks(t,g,n) -> void:
	var a = g.folk.amistad
	var data: Dictionary = g.folk.data.duplicate(true)
	var book: Dictionary = g.stats.get("amistades",{}).duplicate(true)
	g.folk.meet(n.id)
	a._write(n.id,{"heard":[]})
	for step in 5:
		g.folk.data[n.id].t = step*25
		t._check(a.pending(n.id)==step,"Chapter at %d%%"%(step*25))
		if step>0:
			a._record(n.id).heard.append(str(step))
			t._check(a.note(n.id).contains(Loc.t("amistad_voz_edmundo")[step-1]),"Notebook at %d%%"%(step*25))
	_neighbours(t,g,n)
	g.folk.data = data
	g.stats.amistades = book

func _shirt(t,g,n) -> void:
	var cr = g.Creator
	var idx: int = cr.edmundo_index
	var a = g.folk.amistad
	var data: Dictionary = g.folk.data.duplicate(true)
	var stats: Dictionary = g.stats.duplicate(true)
	var cash: int = g.money
	var prefix: String = g.save_prefix
	g.save_prefix = "user://selftest_edmundo_"
	var initial: Array = g.look_sel.duplicate()
	g.folk.data.erase(n.id)
	g.armario_owned()["15"].erase(idx)
	g.folk.add(n.id,99)
	a._write(n.id,{"heard":["1","2","3"]})
	t._check(idx>=0 and idx not in g.armario_owned()["15"] and idx not in cr.wardrobe_from(initial)["15"] and cr.skipped(15,idx) and not cr.shop_only(15,idx) and idx not in g.ropa_for_sale(),"X-propiación | exclusive and locked at 99")
	var names := true
	for lang in Loc.LANGS:
		var labels: Array = Loc.raw_for("c_values",lang)[15]
		names = names and labels.size()==cr.OPTIONS[15].values.size() and labels[idx].contains("X-propiación") and Loc.raw_for("amistad_voz_edmundo",lang)[2].contains("Eddy World")
	t._check(names,"X-propiación | shirt and stage name in every language")
	g.folk.add(n.id,1)
	t._check(g.stats.armario["15"].count(idx)==1 and g.look_sel==initial and g.money==cash,"X-propiación | free at 100, keeps current outfit")
	var resume := [0]
	var offer := func(): resume[0]+=1
	var lines: Array = Loc.t("ed_camiseta")
	t._check(a.chat(n,offer) and g.dlg.lines==[Loc.t("amistad_voz_edmundo")[3]]+lines,"X-propiación | final confession, then the shirt")
	_read(g)
	t._check(not a.chat(n) and a.revealed(n.id) and resume[0]==1 and g.armario_owned()["15"].count(idx)==1,"X-propiación | one gift, resume banking")
	var sel: Array = initial.duplicate()
	sel[15] = idx
	t._check(cr.not_used(sel,2) and cr.look(cr.clean(sel)).top==cr.CharaS.Confeccion.X_PROPIACION and cr.look(sel).shirt==cr.CharaS.Confeccion.WASHED_BLACK,"X-propiación | fixed ink and colour, stable index")
	# Older players may have heard all four chapters before this item existed.
	a._record(n.id).erase("camiseta")
	g.armario_owned()["15"].erase(idx)
	t._check(idx in g._wardrobe_choices(15) and a.chat(n,offer) and g.dlg.lines==lines,"X-propiación | old save, only the new lines")
	_read(g)
	var slot = g._load_slot(g.slot)
	if slot!=null:
		g.stats = slot.stats
		g.folk.data = slot.folk
		# JSON decodes numbers as floats. Count the saved entries before the
		# wardrobe can repair a legacy save, then check its normalised list.
		var saved: Array = slot.stats.armario["15"].map(func(i): return int(i))
		t._check(saved.count(idx)==1 and g._wardrobe_choices(15).count(idx)==1,"X-propiación | one copy on disk and in wardrobe")
	t._check(slot!=null and a._record(n.id).get("camiseta",false) and not a.chat(n) and resume[0]==2,"X-propiación | dialogue remembered and banking resumed")
	g.save_prefix = prefix
	g.folk.data = data
	g.stats = stats

func _tape(t,g,n) -> void:
	var tape = g.recuerdos.tape
	var a = g.folk.amistad
	var data: Dictionary = g.folk.data.duplicate(true)
	var stats: Dictionary = g.stats.duplicate(true)
	var prefix: String = g.save_prefix
	g.save_prefix = "user://selftest_eddy_"
	var camera = g.get_viewport().get_camera_3d()
	var ink = g.outline.get_parent()
	var ui: bool = g.hud.play_ui.visible
	var mouse := Input.mouse_mode
	g.folk.data.erase(n.id)
	g.folk.add(n.id,75)
	a._write(n.id,{"heard":["1","2"]})
	var count := [0]
	var resume := func(): count[0] += 1
	t._check(not tape.menu(n) and a.chat(n,resume),"Eddy World | No spoilers before the confession")
	_read(g)
	t._check(g._ask!=null and a.pending(n.id)==0,"Eddy World | Offer right after chapter three")
	if g._ask!=null:
		g._ask_pick(1)
		t._check(g.phase=="free" and count[0]==1 and g.folk.trust(n.id)==75,"Eddy World | Decline, resume banking")
	var back := InputEventAction.new()
	back.action = "m_back"
	back.pressed = true
	for run in 2:
		if not tape.menu(n):
			t._check(false,"Eddy World | offer replay after prior confession")
			break
		g._ask_pick(1)
		t._check(g.phase=="concierto" and g.recuerdos.performance()==tape and tape.theater!=null,"Eddy World | Open tape")
		if tape.theater==null: break
		var stage = tape.theater
		t._check(stage.guests.size()==28 and stage.band.members.size()==4 and stage.lens.current and g.outline.get_parent()==stage.lens,"Eddy World | band, crowd and lens")
		if t.shots and run==0:
			tape.tick(0.6)
			await t._frames(2)
			await t._shot("eddy_cartela")
		tape.tick(3.7)
		t._check(tape.audio.playing and absf(tape.audio.stream.get_length()-148.014)<0.1 and not tape.audio.stream.loop,"Eddy World | entire song")
		tape.position_s = 9.99
		tape.input(back)
		t._check(tape.fade<0,"Eddy World | skip is locked")
		if run==0:
			for i in stage.CUTS.size():
				stage.perform(stage.CUTS[i][0]+0.5,-1)
				t._check(stage.shot==i and stage.lens.transform.is_finite(),"Eddy World | shot "+str(i))
			if t.shots:
				for s in [11.0,22.0,113.8]:
					tape.position_s = s
					tape.audio.seek(s)
					await t._frames(3)
					await t._shot("eddy_recuerdo_"+str(int(s)))
			var tap := InputEventScreenTouch.new()
			tap.pressed = true
			tap.position = tape.get_global_transform()*tape._frame()*tape.BUTTON.get_center()
			tape.position_s = 9.99
			tape.input(tap)
			t._check(tape.fade<0,"Eddy World | touch cannot skip early")
			tape.position_s = 10.0
			tape.input(tap)
			t._check(tape.fade>=0,"Eddy World | touch target unlocked")
			tape.fade = -1.0
			g._unhandled_input(back)
			t._check(tape.fade>=0,"Eddy World | skip at ten seconds")
		else:
			tape.position_s = 147.96
			tape.audio.stop()
			tape.tick(0.06)
			t._check(tape.applause and tape.audio.playing,"Eddy World | natural end and applause")
			tape.tick(2.2)
		tape.tick(0.5)
		t._check(g.phase=="free" and not tape.visible and tape.theater==null and tape.audio.stream==null and g.outline.get_parent()==ink and g.get_viewport().get_camera_3d()==camera and g.hud.play_ui.visible==ui and Input.mouse_mode==mouse,"Eddy World | return the camera, audio, input and HUD")
		t._check(g.folk.trust(n.id)==80 and a._record(n.id).get("cinta",false) and g.dlg!=null and g.dlg.get("eddy",false),"Eddy World | +5 once and back to the bank")
		g.fondo_casa.monedero.tick(0.20)
		t._check(g.fondo_casa.monedero._props.regla.visible,"Eddy World | the ruler comes out")
		if t.shots and run==0:
			await t._frames(8)
			await t._shot("eddy_regreso")
		_read(g)
		var slot = g._load_slot(g.slot)
		t._check(slot!=null and slot.stats.amistades.edmundo.get("cinta",false) and slot.folk.edmundo.t==80,"Eddy World | reward persisted")
		await t._frames(1)
	t._check(tape.menu(n),"Eddy World | ordinary conversation still available")
	if g._ask!=null:
		g._ask_pick(0)
		t._check(g.dlg!=null,"Eddy World | return to the ordinary dialogue")
		_read(g)
	g.save_prefix = prefix
	g.folk.data = data
	g.stats = stats
	g.talk_npc = null

func _read(g) -> void:
	for i in 12:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dialog_advance()

func _neighbours(t,g,n) -> void:
	var authors := {"paca":"paca","gachitas":"gachitas","frutera_cajal":"frutera_cajal","juani":"juani","angelus":"angelus","venancio":"venancio"}
	var people: Dictionary = g.named.duplicate()
	var extras := []
	var roster: Array = g.comunidad.roster().duplicate()
	roster.append_array(preload("res://scripts/descanso_reparto.gd").CLOTHES.keys())
	for id in roster:
		if people.has(id): continue
		var extra = preload("res://scripts/npc.gd").new()
		extra.id = id
		people[id] = extra
		extras.append(extra)
	var stories = preload("res://scripts/corrillos.gd").new()
	var missing := []
	var count := 0
	for id in people:
		if id in ["edmundo","goat","rodolfo","croqueta","chris","bamboleos"]: continue
		var other = people[id]
		var key: String = g.paseos._pair(n,other)
		count += 1
		g.folk.data[n.id].t = 0
		for pair in [[n,other],[other,n]]:
			var c := {"a":pair[0],"b":pair[1]}
			stories.choose(c,key,g)
			if c.a.id!=authors.get(id,"edmundo") or (id not in authors and id!="maxi" and c.topic!="ed_"+id) or not c.scripted is Array or c.scripted.size()!=4:
				missing.append([id,c.topic])
	t._check(missing.is_empty(),"Edmundo | %d neighbours both ways. Missing %s"%[count,missing])
	for id in stories.MONEDERO:
		var other = people[id]
		var key: String = g.paseos._pair(n,other)
		var c := {"a":n,"b":other}
		g.folk.data[n.id].t = stories.MONEDERO[id]*25-1
		stories.choose(c,key,g)
		var private_story: bool = not c.topic.begins_with("ed_antes_")
		g.folk.data[n.id].t += 1
		stories.choose(c,key,g)
		var first: bool = c.topic=="ed_antes_"+id and c.a==other and c.scripted is Array and c.scripted.size()==4
		stories.choose(c,key,g)
		t._check(private_story and first and not c.topic.begins_with("ed_antes_"),"Threshold and alternation | "+id)
	for extra in extras: extra.free()

func _week(t,g,n) -> void:
	var sim = preload("res://scripts/prueba_horarios.gd").new()
	sim.g = g
	sim.h = g.paseos.horarios
	var m = g.fondo_casa.monedero
	var now: float = g.time
	for near in [true,false]:
		var stays := {}
		var shifts := 0
		for day in 7:
			g.weekday = day
			g.day_n = day
			for i in int(g.day_seconds):
				g.clock = 24.0*i/g.day_seconds
				g.time += 1
				g.player.p = n.p+Vector2(3,0) if near else Vector2(7000,7000)
				g.fondo_casa._place_edmundo()
				if g.fondo_casa._bank_open():
					if not g.paseos.out(n) and not n.away: shifts+=1
					continue
				sim._step(n)
				if m.arrived and m.activity in ["cafe","tasar","bar","plaza"]:
					var key := str(day)+"-"+str(m.activity)
					if n.still or m.activity=="plaza": stays[key] = stays.get(key,0)+1
		t._check(shifts==int(g.day_seconds*5/4),"Five complete working days, near="+str(near))
		t._check(stays.size()==12 and stays.values().all(func(v):return v>=30),"Full visits, near=%s %s"%[near,stays])
	g.time = now
	g.player.p = Vector2(7000,7000)
	g.paseos.recall(n)
	m.reset()

func _market(t,g,n) -> void:
	var market = g.eventos.get_event("mercao")
	var was := [market.off,market.recao.quiet]
	market.off = false
	market.recao.quiet = true
	var m = g.fondo_casa.monedero
	g.weekday = 1
	g.clock = 13.0
	t._check(not market.calls(n.id),"No haggling during bank hours")
	g.clock = 15.0
	g.fondo_casa._place_edmundo()
	t._check(market.calls(n.id) and g.paseos.out(n),"Tuesday invitation after closing")
	# As in keepers_sync, reserve a real pitch, independent of how many
	# other shoppers the current device can render simultaneously.
	var stall: Dictionary = market.stalls.front()
	var at: Vector2 = market.Puestos.spot_of(stall,0.9,2.0)
	g.paseos.stand_at(n,at)
	g.eventos._keepers[n.id] = {"p":at,"until":g.time+30}
	g.player.p = at+Vector2(3,0)
	n.show()
	m.outside()
	m.tick(1.7)
	t._check(m.street_key()=="ed_charla_mercao" and m._mode=="mercao" and m._props.taco.visible,"He haggles at the market without a fixed post")
	g.clock = 17.0
	t._check(not market.calls(n.id),"No new market invitation at 17:00")
	g.player.p = Vector2(7000,7000)
	g.eventos._keepers.erase(n.id)
	g.paseos.recall(n)
	market.off = was[0]
	market.recao.quiet = was[1]
