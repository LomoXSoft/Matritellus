extends RefCounted
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Art = preload("res://scripts/lienzos.gd")

func _portraits(t,g,s,ui,n) -> void:
	var outfit: Dictionary = g.player.look.duplicate(true)
	var first := ""
	var last := ""
	g.money = 0
	g.talk_to(n)
	g._ask_pick(1)
	t._check(ui.visible and s.receipt.get("sku")==Cat.PORTRAITS[0],"Chiki | poses from her easel menu")
	if not ui.visible: return
	await t._frames(6)
	ui.action("ok")
	t._check(s.problem(1)=="mob_funds" and s.owned(Cat.PORTRAITS[0])==0,"Chiki | no portrait on credit")
	ui.action("back")
	g.money = 500
	s.inspect_painting(true)
	ui.action("left")
	t._check(s.problem(1)=="chiki_painting" and s.buy(1)!="" and g.money==500,"Chiki | cannot pay for an unrendered style")
	await t._frames(5)
	var abstract: String = ui.preview.snapshot()
	ui.action("right")
	await t._frames(4)
	ui.action("left")
	await t._frames(4)
	t._check(s.receipt.sku=="ch_abstracto" and abstract!="" and ui.preview.snapshot()==abstract,"Chiki | returning to the same abstract composition")
	ui.action("back")
	t._check(g.money==500 and s.owned("ch_abstracto")==0,"Chiki | backing out costs nothing")
	var prints := []
	for i in 5:
		if i==4:
			var change := outfit.duplicate(true)
			change.hat = "panama"
			change.shirt = 0x008488
			change.glasses = 18
			change.hair = 0x832618
			g.player.set_look(change)
		s.inspect_painting(true)
		for j in i%4: ui.action("right")
		var id: String = Cat.PORTRAITS[i%4]
		var money: int = g.money
		await t._frames(6)
		t._check(ui.portrait_ready() and s.receipt.sku==id and ui.hits.has("ok") and ui.hits.has("right"),"Chiki | preview "+id)
		if t.shots: await t._shot("chiki_pose_"+str(i))
		var code: String = ui.preview.snapshot()
		if code not in prints: prints.append(code)
		print("CHIKI PHOTO ",id," ",code.length())
		ui.action("ok")
		if ui.visible:
			t._check(false,"Chiki | purchase failed "+ui.status)
			return
		var copy = s.state.items.back()
		t._check(g.money==money-Cat.price(id) and copy.sku==id and copy.room=="" and copy.get("portrait","")==code and code!="","Chiki | stored the accepted print "+id)
		if i==0: first = code
		if i==4: last = code
	t._check(prints.size()==5 and first!=last,"Chiki | four styles and two different outfits")
	g.player.set_look(outfit)
	var saved = g._load_slot(g.slot)
	g.stats = saved.stats
	s.restore()
	var pieces = s.state.items.filter(func(piece): return piece.sku==Cat.PORTRAITS[0])
	t._check(pieces.size()==2 and pieces[0].portrait==first and pieces[1].portrait==last,"Chiki | independent of the current outfit after loading")
	g.set_time(15)
	g._use_door(true,g.casa)
	await t._frames(24)
	ui.decorate()
	ui.room = "salon"
	var shelf: int = ui.items.find_custom(func(piece): return piece.sku=="libreria")
	if shelf>=0:
		ui.action("row"+str(shelf))
		ui.action("store")
	for i in 2:
		var j: int = ui.items.find_custom(func(piece): return piece.uid==pieces[i].uid)
		ui.action("row"+str(j))
		ui.action("ok")
		ui._hang([3,4+i*3])
		t._check(ui.status=="","Chiki | hangs each portrait")
		ui.action("ok")
	if t.shots: await t._shot("chiki_pose_plano")
	ui.action("save")
	g.stats = g._load_slot(g.slot).stats
	s.restore()
	var frame = s.models.get(int(pieces[0].uid))
	var second = s.models.get(int(pieces[1].uid))
	t._check(frame!=null and second!=null and frame.portrait==first and second.portrait==last and frame._mats.canvas.albedo_texture!=second._mats.canvas.albedo_texture,"Chiki | different copies on the same wall")
	if t.shots and frame!=null and second!=null:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		g.entradas.tick(0)
		var centre: Vector3 = (frame.global_position+second.global_position)*0.5+Vector3.UP*0.39
		await t._view_at(centre-frame.global_basis.z*2.7+Vector3.UP*0.06,centre,"chiki_pose_casa",36.0)

func _gift(t,g,s,ui,n) -> void:
	var c = g.Creator
	var idx: int = c.chiki_index
	g.stats.erase("chiki_maria")
	g.stats.erase("chiki_gift")
	g.folk.data.erase("chiki")
	g.money = 0
	t._check(idx>=0 and idx not in g.armario_owned()["15"] and c.skipped(15,idx) and idx not in g.ropa_for_sale(),"Chiki | exclusive jacket")
	t._check(Cat.FAMILY not in Cat.PAINTINGS and Cat.FAMILY not in Cat.PORTRAITS,"Chiki | exclusive family portrait")
	g.folk.add("chiki",100)
	g.talk_to(n)
	t._check(g.dlg!=null and g.dlg.lines==g.pintadas._lines("chiki_maria"),"Chiki | family story before gift")
	await t._skip_dialog(false)
	await t._frames(6)
	t._check(g.dlg!=null and g.stats.get("chiki_gift",false) and g.hud.photo_slot!=null,"Chiki | opens the present")
	if g.dlg==null: return
	if t.shots:
		g.hud.toast_slot.hide()
		g.dlg.shown = 1000
		g.hud.dlg_text.visible_characters = -1
		await t._shot("chiki_regalo")
	await t._skip_dialog(false)
	t._check(g.armario_owned()["15"].count(idx)==1 and s.owned(Cat.FAMILY)==1 and g.money==0 and g.hud.photo_slot==null,"Chiki | one free set")
	if s.owned(Cat.FAMILY)!=1: return
	# A pre-gift save has the confidence but neither item. No repeat of Don Luis.
	s.state.items.pop_back()
	g.armario_owned()["15"].erase(idx)
	g.stats.erase("chiki_gift")
	g.talk_to(n)
	await t._frames(5)
	t._check(g.dlg!=null and g.dlg.lines==g.pintadas._lines("chiki_gift") and s.owned(Cat.FAMILY)==1 and g.armario_owned()["15"].count(idx)==1,"Chiki | retroactive gift")
	await t._skip_dialog(false)
	var original: String = s.state.items.back().portrait
	var sel: Array = g.look_sel.duplicate()
	sel[15] = idx
	t._check(c.not_used(sel,2) and c.look(sel).top==c.CharaS.Confeccion.CHIKI,"Chiki | fixed denim")
	if t.shots:
		g.hud.play_ui.hide()
		g.hud.toast_slot.hide()
		g.player.hide()
		var centre: Vector3 = g.player.global_position+Vector3(0,0.93,0.8)
		var figures := []
		for i in 2:
			var a = preload("res://scripts/chara.gd").new()
			g.add_child(a)
			a.setup(c.look(sel))
			a.collision_layer = 0
			a.collision_mask = 0
			a.position = g.player.global_position+Vector3(0.83-1.66*i,0,0.8)
			a.rotation.y = PI+0.07 if i==0 else 0.13
			figures.append(a)
		await t._view_at(centre+Vector3(0,0.28,-4.3),centre,"chiki_cazadora",32.0)
		for a in figures: a.queue_free()
		g.player.show()
		g.hud.play_ui.show()
	g._save(g.save_si)
	g.stats = g._load_slot(g.slot).stats
	s.restore()
	g.talk_to(n)
	t._check(g._ask!=null and g.armario_owned()["15"].count(idx)==1 and s.owned(Cat.FAMILY)==1,"Chiki | saved without duplicates")
	if g._ask!=null:
		g._ask_pick(g._ask.options.size()-1)
		await t._skip_dialog(false)
	g.set_time(15)
	g._use_door(true,g.casa)
	await t._frames(24)
	g._open_armario()
	g._armario_input("pick_"+str(g._wardrobe_choices(15).find(idx)))
	await t._frames(6)
	if t.shots: await t._shot("chiki_armario")
	g._armario_input("accept")
	t._check(g.look_sel[15]==idx and g.player.look.top==c.CharaS.Confeccion.CHIKI,"Chiki | wears the gift from the wardrobe")
	ui.decorate()
	ui.room = "salon"
	var shelf: int = ui.items.find_custom(func(piece): return piece.sku=="libreria")
	if shelf>=0:
		ui.action("row"+str(shelf))
		ui.action("store")
	var j: int = ui.items.find_custom(func(piece): return piece.sku==Cat.FAMILY)
	var uid: int = int(ui.items[j].uid)
	ui.action("row"+str(j))
	ui.action("ok")
	ui._hang([3,5])
	t._check(ui.status=="","Chiki | hangs family portrait")
	ui.action("ok")
	ui.action("save")
	g.stats = g._load_slot(g.slot).stats
	s.restore()
	var frame = s.models.get(uid)
	t._check(frame!=null and frame.portrait==original and not original.is_empty(),"Chiki | family picture persists")
	if t.shots and frame!=null:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		g.entradas.tick(0)
		var centre: Vector3 = frame.global_position+Vector3.UP*0.39
		await t._view_at(centre-frame.global_basis.z*1.6,centre,"chiki_familia",36.0)

func _expo(t,g,n) -> void:
	var p = g.pintadas
	var e = p.expo
	g.clock_hold = true
	g.si = g.steps.size()-1
	g.stats.pc_on = true
	var pc: int = g.pc
	var m = g.registro().una("expo")
	g.folk.data.erase("chiki")
	g.folk.add("chiki",20)
	t._check(not e.available() and not p.givers(true).has(n),"Expo | gated by friendship")
	g.folk.add("chiki",5)
	t._check(g.registro().estado(m)=="abierta" and p.givers(true).has(n),"Expo | ready in the square")
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==5,"Expo | art, portrait, exhibition, graffiti and chat")
	if g._ask==null or g._ask.options.size()!=5: return
	g._ask_pick(2)
	await t._skip_dialog(false)
	if g._ask==null: return
	g._ask_pick(3)
	t._check(not e.active() and g.phase=="free","Expo | decline")
	g.talk_to(n)
	g._ask_pick(2)
	await t._skip_dialog(false)
	g._ask_pick(0)
	await t._skip_dialog(false)
	t._check(g.registro().estado(m)=="ahora" and e.guests().is_empty() and g.stats.expo_art=="ch_croqueta","Expo | player chose Croqueta")
	for id in ["paca","anselmo","maruja"]:
		var visitor = g.named[id]
		g.folk.data.erase(id)
		g.folk.add(id,30 if id=="maruja" else 4)
		g.talk_to(visitor)
		t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("expo_give"),"Expo | invite "+id)
		if g._ask==null: return
		g._ask_pick(0)
		if id=="paca":
			g._ask_pick(0)
			await t._skip_dialog(false)
			t._check(e.guests().is_empty(),"Expo | bad argument can be retried")
			g.talk_to(visitor)
			g._ask_pick(0)
			g._ask_pick(1)
		elif id=="anselmo":
			g._ask_pick(0)
		t._check(g._ask==null and g.dlg!=null and id in e.guests(),"Expo | acceptance "+id)
		await t._skip_dialog(false)
		t._check(not e.invite(visitor),"Expo | no duplicate "+id)
	if OS.get_cmdline_user_args().has("--invitados"):
		g.stats.expo_guests = []
		var missing := []
		for who in g.comunidad.roster():
			if who=="chiki" or who in g.gacha.DOGS: continue
			g.comunidad.meet(who,true)
			if not e.can_dial(who): missing.append(who)
		t._check(missing.is_empty(),"Expo | all unique neighbours in guide except host and pets, missing "+str(missing))
		t._check(e.targets().is_empty() and not e.eligible("") and not e.eligible("chiki"),"Expo | no anonymous guests or self-invitation")
		g.stats.gc_intro = true
		g.talk_to(g.named.gachitas)
		g._ask_pick(1)
		t._check(g._ask!=null and g._ask.options[-1][0]==Loc.t("moto_later") and e.guests().is_empty(),"Expo | decline and talk to the cook as usual")
		if g._ask==null: return
		g._ask_pick(g._ask.options.size()-1)
		g.stats.archivo_maruja = "done"
		g.open_agenda()
		var book = g.menu.libreta
		t._check(book.rows.any(func(r): return r.get("call_label")=="ag_dial_olivas") and book.rows.any(func(r): return r.get("who")=="eusebio" and r.get("call_label")=="expo_dial"),"Expo | Eusebio keeps both phone actions")
		var idx: int = book.rows.find_custom(func(r): return r.get("who")=="facundo")
		t._check(idx>=0 and book.rows[idx].get("call_label")=="expo_dial","Expo | invite from community card")
		if idx<0 or not book.rows[idx].has("invite"): return
		book._select(idx)
		if t.shots:
			g.hud.toast_slot.hide()
			await t._shot("chiki_invitar")
		book._action()
		t._check(g.phone_call!=null and not g.paused and not g.menu.visible,"Expo | call a card player")
		if g._ask!=null:
			g._ask_pick(0 if g._ask.options[0][0]==e._word("hook","facundo",null) else 1)
		await t._skip_dialog(false)
		t._check(g.phone_call==null and not e.can_dial("facundo") and "facundo" in e.guests(),"Expo | hang up and keep invitation")
		for who in ["gachitas","saturnino"]:
			g.folk.add(who,35)
			g.talk_to(g.named[who])
			t._check(g._ask!=null and g._ask.options[0][0]==Loc.t("expo_give"),"Expo | invite "+who)
			if g._ask==null: return
			g._ask_pick(0)
			await t._skip_dialog(false)
		t._check(e.guests()==["facundo","gachitas","saturnino"],"Expo | three new guests")
		if not e.ready(): return
	g._save(g.save_si)
	var data = g._load_slot(g.slot)
	t._check(data.stats.expo_guests==e.guests() and data.stats.expo_art=="ch_croqueta","Expo | invitations saved")
	t._check(e.ready() and e.targets()==[n] and not e.invite(g.named.josefa),"Expo | back to easel")
	var trust: int = g.folk.trust("chiki")
	g.talk_to(n)
	g._ask_pick(2)
	await t._skip_dialog(false)
	t._check(g.escenas.on and g.cine_lock,"Expo | opening")
	if t.shots:
		g.escenas.speed = 0.1
		g.hud.toast_slot.hide()
		await t._shot("chiki_galeria")
	g.escenas.speed = 20
	for step in 90:
		if g.dlg!=null: break
		await t._frames(1)
	var show = g.escenas.extras[0]
	t._check(e.guests().all(func(id): return show.stars.has(id)) and show.crowd.size()==(8 if "gachitas" in e.guests() else 9),"Expo | invited cast without double cook")
	t._check(show.dog!=null and is_equal_approx(show.dog.position.y,MapData.foot(show.dog.p)),"Expo | Croqueta on the paving")
	for line in 7:
		if g.dlg==null: break
		if t.shots and line in [0,2,5]:
			g.dlg.shown = 1000
			g.hud.dlg_text.visible_characters = -1
			g.hud.toast_slot.hide()
			await t._shot("chiki_expo_"+str(line))
		t._check(g.dlg.lines[0]==Loc.t("expo_final")[line],"Expo | line "+str(line))
		await t._skip_dialog(false)
	t._check(g.pc==pc+3 and g.folk.trust("chiki")==trust+20,"Expo | civic points and trust")
	t._check(g.registro().estado(m)=="hecha" and not e.active() and not e.can_help(),"Expo | completed once")
	t._check(not g.cine_lock and g.escenas.extras.is_empty() and g.cam_fixed==null,"Expo | extras and camera released")
	t._check(Loc.t("murmullo_expo") in g.chismes.whispers(),"Expo | village knows")

func _rolls(t,g,n) -> void:
	var rolls = preload("res://scripts/rollos_chiki.gd")
	var p = g.pintadas
	var food = g.comida
	g.clock_hold = true
	g.stats.erase("chiki_roll_next")
	g.stats.erase("chiki_roll_fan")
	g.stats.erase("cafe_hasta")
	g.stats.erase("roster_hasta")
	g.stats.erase("chiki_roll_until")
	g.folk.data.erase("chiki")
	g.folk.add("chiki",6)
	g.stats.chiki_tags = g.day_n
	g.set_time(17)
	t._check(not rolls.available(g),"Chiki | first spray lesson has priority")
	g.day_n += 1
	g.set_time(15.99)
	t._check(not rolls.available(g),"Chiki | no rolls before the afternoon")
	g.set_time(17)
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==4 and g._ask.has("rolls"),"Chiki | rolls, hint and chat")
	if g._ask==null or not g._ask.has("rolls"): return
	food.reset()
	var trust: int = g.folk.trust("chiki")
	if t.shots:
		await t._frames(68)
		g.hud.toast_slot.hide()
		await t._shot("chiki_merienda")
		t._check(g.cam.unproject_position(p.rolls.global_position).y < g.hud.ans_box.global_position.y,"Chiki | plate above the answers")
		var pos: Vector3 = p.rolls.global_position
		var forward := Vector3(sin(n.h),0,cos(n.h))
		g.hud.dlg_slot.hide()
		g.hud.ans_box.hide()
		g.hud.play_ui.hide()
		g.player.hide()
		var centre := pos+Vector3.UP*0.23
		await t._view_at(centre+forward*3.55+Vector3.UP*0.93,centre,"chiki_hornada",38.0)
		await t._view_at(pos+forward*1.35+Vector3.UP*0.68,pos,"chiki_canela",33.0)
		g.hud.play_ui.show()
		g.player.show()
	g._ask_pick(1)
	await t._skip_dialog(false)
	t._check(food.today()==0 and g.folk.trust("chiki")==trust and not rolls.available(g) and not p.rolls.visible,"Chiki | polite refusal without penalty or repeat")
	g.stats.tags_done = true
	for result in [rolls.ROCK_HARD,rolls.DRY,rolls.UPSET,rolls.PERFECT]:
		var day: int = g.stats.chiki_roll_next
		for offset in 500:
			if rolls.recipe(day,int(g.stats.muebles.seed))==result: break
			day+=1
		g.day_n = day
		g.set_time(17)
		g.talk_to(n)
		t._check(g._ask!=null and g._ask.has("rolls") and p.rolls.taste==result,"Chiki | afternoon offer "+str(result))
		if g._ask==null or not g._ask.has("rolls"): return
		trust = g.folk.trust("chiki")
		g._ask_pick(0)
		t._check(g._ask!=null and g._ask.options.size()==2 and p.rolls.bun.visible==(result==rolls.ROCK_HARD),"Chiki | conditional feedback "+str(result))
		if result==rolls.ROCK_HARD:
			t._check(g._ask.from==n and g.hud.dlg_pointer.at==null and g.hud.dlg_name.text==Loc.t("expo_think"),"Chiki | the clunk is an inner thought")
			await t._frames(6)
			t._check(absf(n._hl.position.z-p.rolls.position.z)<0.06 and absf(n._hr.position.z-p.rolls.position.z)<0.06,"Chiki | holds the plate while waiting")
			var gap: float = g.hud.dlg_bubble.global_position.y-g.hud.ans_box.get_global_rect().end.y
			t._check(gap>=0 and gap<=12 and not g.hud.ans_box.get_global_rect().intersects(g.hud.dlg_tag.get_global_rect()),"Chiki | choices beside the thought tab")
			if t.shots: await t._shot("chiki_muela")
		var praise: bool = result==rolls.DRY
		g._ask_pick(0 if praise else 1)
		var liked: bool = praise or result==rolls.PERFECT
		t._check(g.dlg!=null and g.phase=="free" and g.folk.trust("chiki")==trust+(5 if liked else -2),"Chiki | reaction and trust "+str(result))
		await t._skip_dialog(false)
		t._check(not rolls.available(g) and g.stats.chiki_roll_next==day+(2 if liked else 4) and food.today()==int(result!=rolls.ROCK_HARD),"Chiki | one helping and next invitation "+str(result))
		var speed: float = g.mostrador.speed()
		t._check(is_equal_approx(speed,[1.0,1.0,0.75,1.2][result]),"Chiki | effect "+str(result))
		if result==rolls.PERFECT:
			g.stats.roster_hasta = g.mostrador.now_h()+6
			t._check(is_equal_approx(g.mostrador.speed(),1.4),"Chiki | no stacking with Roster")
			g.stats.erase("roster_hasta")
		g.set_time(17.26)
		t._check(is_equal_approx(g.mostrador.speed(),1.0),"Chiki | wears off")
	g._save(g.save_si)
	var data = g._load_slot(g.slot)
	t._check(data!=null and int(data.stats.chiki_roll_next)==g.stats.chiki_roll_next and data.stats.chiki_roll_fan,"Chiki | remembers the invitation after loading")
	g.day_n += 2
	g.set_time(21)
	t._check(not rolls.available(g),"Chiki | no rolls at night")
	g.set_time(18)
	g.folk.add("chiki",100)
	g.talk_to(n)
	t._check(g.dlg!=null and g.stats.has("chiki_maria"),"Chiki | family story before snack at full friendship")
	await t._skip_dialog(false)
	await t._skip_dialog(false) # friendship gift

func run(t,g) -> void:
	var p = g.pintadas
	var s = g.muebles
	var ui = s.panel
	var n = g.named.chiki
	g.save_prefix = ProjectSettings.globalize_path("res://../logs/chiki_arte_")
	g.slot = 0
	g._end_cutscene()
	g.phase = "free"
	g.chavisca = false
	g.dev_blind = true
	g.side = null
	g.marcas._list.clear()
	g.dlg = null
	g.talk_npc = null
	g.phone_call = null
	g._ask = null
	g.set_rain(false,1e9)
	g.stats.erase("muebles")
	g.casa.set_state(5)
	s.restore()
	g._protest_over = true
	g.stats.erase("chiki_tags")
	g.stats.erase("tags_done")
	g.rondas.bring_home(n)
	g.weekday = 2
	g.day_n = 7
	g.set_time(12)
	t._check(g.rondas.wanted(n) and not p.exhibiting(),"Chiki | bridge until the spray lesson")
	g.stats.chiki_tags = 1
	var seen := {}
	for day in 14:
		g.day_n = day
		var art: String = p.painting()
		var tx: Texture2D = Art.picture(art)
		seen[art] = true
		t._check(tx!=null and tx.get_size()==Vector2(600,480) and Cat.wall(art) and Cat.price(art)>0,"Chiki | original "+art)
	g.day_n = 14
	t._check(seen.size()==14 and p.painting()=="ch_croqueta","Chiki | full rotation")
	g.player.p = Vector2(7000,7000)
	g.paseos.horarios.reset()
	g.rondas.sync()
	print("CHIKI ",g.rondas._at.get("chiki")," ",n.p," ",n.state," ",n.still," ",n.walker)
	t._check(p.exhibiting(),"Chiki | morning arrival in the square")
	if not p.exhibiting(): return
	g.player.p = n.p+Vector2(0,-2)
	g.player.sync()
	g.lights.tick(0.5,n.p)
	n.show()
	p._hinted = true
	await t._frames(5)
	n.h = -2.36
	await t._frames(60)
	t._check(p.easel!=null and p.easel.brush.visible,"Chiki | paints even with someone watching")
	t._check(p.easel!=null and p.easel.visible and p.easel.sku==p.painting(),"Chiki | present with the right picture")
	if t.shots and p.easel!=null:
		g.player.hide()
		g.hud.play_ui.hide()
		for label in g.floats: label.hide()
		var ctr: Vector3 = n.global_position+Vector3(-0.49,1.04,0.2)
		await t._view_at(ctr+Vector3(0.34,0.38,-3.9),ctr,"chiki_plaza",36.0)
		g.player.show()
		g.hud.play_ui.show()
	if OS.get_cmdline_user_args().has("--regalo"):
		await _gift(t,g,s,ui,n)
		return
	if OS.get_cmdline_user_args().has("--expo"):
		await _expo(t,g,n)
		return
	if OS.get_cmdline_user_args().has("--rollos"):
		await _rolls(t,g,n)
		return
	if OS.get_cmdline_user_args().has("--retrato"):
		await _portraits(t,g,s,ui,n)
		return
	g.money = 0
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==4,"Chiki | painting, portrait, graffiti and conversation")
	if g._ask==null: return
	g._ask_pick(0)
	if not ui.visible:
		t._check(false,"Chiki | opens gallery")
		return
	ui.action("turn")
	ui.action("ok")
	t._check(s.problem(1)=="mob_funds" and s.owned(p.painting())==0 and g.money==0,"Chiki | no overdraft")
	ui.action("back")
	g.money = 100
	g.stats.tags_done = true
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==3,"Chiki | still offers art after graffiti")
	g._ask_pick(0)
	t._check(s.problem(2)=="mob_qty" and s.problem(1)=="","Chiki | one original only")
	await t._shot("chiki_venta")
	var id: String = p.painting()
	await t._frames(3)
	ui.action("ok")
	await t._frames(3)
	t._check(p.easel.red_dot.visible and not p.easel.brush.visible,"Chiki | sale marked in the square")
	var data = g._load_slot(g.slot)
	t._check(not ui.visible and g.money==100-Cat.price(id) and s.owned(id)==1 and data!=null and data.money==g.money,"Chiki | delivered and charged once")
	if data==null: return
	g.stats = data.stats
	s.restore()
	s.inspect_painting()
	t._check(s.problem(1)=="mob_sold" and s.owned(id)==1,"Chiki | cannot repurchase even after loading")
	ui.action("back")
	g.folk.add("chiki",100)
	g.talk_to(n)
	t._check(g.dlg!=null and g.dlg.lines==p._lines("chiki_maria") and g.stats.has("chiki_maria"),"Chiki | her brother at full friendship")
	await t._skip_dialog(false)
	await t._skip_dialog(false) # friendship gift
	g.day_n += 1
	s.inspect_painting()
	t._check(s.problem(1)=="" and s.receipt.sku!=id,"Chiki | tomorrow's canvas available")
	await t._shot("chiki_molino")
	ui.action("ok")
	var balance: int = 100-Cat.price(id)-Cat.price("ch_molino")
	t._check(g.money==balance and s.owned("ch_molino")==1,"Chiki | second day, a local painting")
	g.day_n += 1
	s.inspect_painting()
	g.set_time(15)
	t._check(s.buy(1)!="" and g.money==balance,"Chiki | offer expires on leaving")
	ui.close()
	g._use_door(true,g.casa)
	await t._frames(24)
	t._check(not p.exhibiting() and not p.easel.visible,"Chiki | packs up at lunch")
	ui.decorate()
	ui.room = "salon"
	# Free the section of wall behind the original bookcase via the real editor.
	var shelf: int = ui.items.find_custom(func(piece): return piece.sku=="libreria")
	if shelf>=0:
		ui.action("row"+str(shelf))
		ui.action("store")
	var index: int = ui.items.find_custom(func(piece): return piece.sku==id)
	t._check(index>=0,"Chiki | in the storage list")
	if index<0: return
	ui.action("row"+str(index))
	ui.action("ok")
	var uid := int(ui.moving.uid)
	t._check(ui.status=="","Chiki | finds an available wall")
	ui._hang([3,4])
	t._check(ui.status=="","Chiki | reposition along the living room wall "+ui.status)
	ui.action("ok")
	var mill: int = ui.items.find_custom(func(piece): return piece.sku=="ch_molino")
	ui.action("row"+str(mill))
	ui.action("ok")
	ui._hang([3,4])
	t._check(ui.status=="mob_busy","Chiki | prints cannot overlap")
	ui._hang([3,7])
	t._check(ui.status=="","Chiki | room for both pictures")
	ui.action("ok")
	ui.action("save")
	t._check(not ui.visible,"Chiki | both placements confirmed")
	data = g._load_slot(g.slot)
	g.stats = data.stats
	s.restore()
	t._check(s.state.items.filter(func(piece): return piece.sku in Cat.PAINTINGS and piece.room=="salon").size()==2,"Chiki | both frames persist")
	var frame = s.models.get(uid)
	t._check(frame!=null and frame.body.collision_layer==0 and frame._mats.canvas.albedo_texture==Art.picture(id),"Chiki | same print on the wall after loading, no floor collision")
	if t.shots and frame!=null:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		g.entradas.tick(0)
		var centre: Vector3 = frame.global_position+Vector3.UP*0.39+Vector3.BACK*0.75
		await t._view_at(centre-frame.global_basis.z*2.5+Vector3.UP*0.06,centre,"chiki_casa",36.0)

