extends RefCounted

func _close(g) -> void:
	for i in 4:
		if g.dlg==null: break
		g.dlg.cool = 0.0
		g.dlg.shown = 10000.0
		g.dialog_advance()
	g.talk_npc = null

func run(t,g) -> void:
	var a = g.fiesta.pensador
	var q = a.questions
	var n = a.n
	var p = g.paseos
	var ids: Array = q.SITES+q.ANYWHERE
	var ok: bool = ids.size()==30 and q.SCORES.size()==30
	var initial := Loc.code()
	for locale in Loc.LANGS:
		Loc.lang = locale
		ok = ok and Loc.t("c_values")[15].size()==q.Cr.OPTIONS[15].values.size()
		for id in ids:
			var rows: Array = Loc.t("an_q_"+id)
			ok = ok and rows.size()==4 and rows[0].size()==2 and rows[0][1].contains("%s")
			for i in 3:
				var b: Array = rows[i+1]
				ok = ok and b.size()==6 and b[2]!=b[4] and b[3]!=b[5] and b.all(func(l): return not l.is_empty())
				for j in 2:
					ok = ok and int(q.SCORES[id][i*2+j]) in [1,2,3]
	Loc.lang = initial
	t._check(ok,"30 questions with 180 paths, two choices and 8 locale lookups")
	g.phase = "free"
	g.clock_hold = true
	g.chavisca = false
	g.stats.pc_on = true
	g.stats.nombre = "Luis"
	var old_pc: int = g.pc
	g.day_n = 0
	g.weekday = 0
	g.set_time(12.5)
	g.fiesta.sync(true)
	if not p.out(n): p.take(n,g.fiesta._town_spot(),false)
	g.player.p = Vector2(7000,7000)
	a._schedule(g.fiesta)
	a._schedule(g.fiesta)
	g.player.p = n.p + Vector2(1.6,0.65)
	g.player.show()
	g.player.sync()
	g.hud.play_ui.show()
	n.show()
	if t.shots: await t._frames(32)
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==3 and q.book().is_empty(),"Enter through normal interaction")
	if g._ask==null: return
	g._ask_pick(2)
	g.talk_to(n)
	g._ask_pick(1)
	t._check(g.dlg!=null and q.available(),"Ordinary chat and leaving do not use up the day")
	_close(g)
	g.talk_to(n)
	g._ask_pick(0)
	t._check(g._ask.options.size()==3 and g._ask.options[2][0]==Loc.t("an_q_patos")[3][0],"Three answers at the duck pond")
	if t.shots:
		g.hud.toast("",0.0)
		for label in g.floats: label.hide()
		await t._shot("angelus_pregunta")
	g._ask_pick(2)
	t._check(g._ask.options.size()==2 and q.book().is_empty(),"Two branch-specific follow-ups before any progress")
	if t.shots: await t._shot("angelus_replica")
	var trust: int = g.folk.trust("angelus")
	g._ask_pick(0)
	t._check(not q.available() and g.phase=="free" and g.folk.trust("angelus")==trust+int(q.SCORES.patos[4]) and g.dlg.lines[0]==Loc.t("an_q_patos")[3][3],"Two choices select the ending and friendship")
	_close(g)
	g.talk_to(n)
	t._check(g._ask.options.size()==2 and q.book().size()==1,"Daily limit keeps chat available")
	g._ask_pick(1)
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.get(q.BOOK,{}).has("patos"),"First answer saved")
	if saved==null or not saved.stats.get(q.BOOK,{}).has("patos"): return
	g.stats[q.BOOK] = saved.stats[q.BOOK]
	var friend = g.named.saturnino
	var c := {"a":friend,"b":n}
	t._check(not q.remember(c,0.0),"No gossip on the same day")
	g.day_n += 1
	var heard: bool = q.remember(c,0.99)
	t._check(heard and c.a==n and c.scripted[0].contains("Luis") and c.scripted[2].contains(Loc.t("an_q_patos")[3][0]) and c.scripted[2].contains(Loc.t("an_q_patos")[3][2]),"Retells both choices from disk even if encountered in reverse order")
	for locale in Loc.LANGS:
		Loc.lang = locale
		var words: Array = q.anecdote("patos",friend)
		t._check(words[2].contains(Loc.t("an_q_patos")[3][2]),"Recalled in "+locale)
	Loc.lang = initial
	g.phase = "selfshot"
	p.interrupt(friend)
	p._put(friend,n.p+Vector2(-1.32,-1.67))
	for actor in [friend,n]:
		actor.away = false
		actor.state = "idle"
		actor.show()
		actor.tick_bark(30.0)
		actor.sync()
	g.player.hide()
	g.hud.play_ui.hide()
	p.start_corrillo(friend,n)
	var story: Dictionary = p._talks.back()
	for turn in 3:
		n.tick_bark(5.0)
		friend.tick_bark(5.0)
		p._corro_tick(0.01 if turn==0 else p.CORRO_GAP)
	t._check(story.lines==c.scripted.slice(0,3) and g.stats.get("angelus_contado",-1)==g.day_n,"Heard the anecdote through real street chatter")
	var next_reply: Array = q.anecdote("patos",friend)
	t._check(next_reply[1]!=c.scripted[1] and next_reply[3]!=c.scripted[3] and next_reply[2]==c.scripted[2],"Saturnino varies his reaction only after hearing both choices")
	if t.shots:
		var focus: Vector3 = (n.global_position+friend.global_position)*0.5+Vector3.UP*1.52
		for label in g.floats: label.hide()
		await t._view_at(focus+Vector3(-3.75,1.65,5.25),focus,"angelus_recuerdo",38)
	p.interrupt(n)
	g.phase = "free"
	t._check(not q.remember({"a":friend,"b":n},0.0),"Only one retelling per day")
	var ordered: Array = q.ANYWHERE + q.SITES.slice(1)
	var seen := ["patos"]
	var choices_ok := true
	for k in ordered.size():
		var id: String = q.next_id(ordered[k])
		if id=="" or id in seen:
			choices_ok = false
			break
		seen.append(id)
		q.menu(ordered[k])
		g._ask_pick(0)
		g._ask_pick(k%3)
		g._ask_pick(k%2)
		choices_ok = choices_ok and g.dlg.lines[0]==Loc.t("an_q_"+id)[1+k%3][3+2*(k%2)]
		_close(g)
		g.day_n += 1
		if seen.size()==25:
			t._check(q.next_id("")=="" and q.note().contains(Loc.t("an_visit")[1]),"Agenda points to location-only questions")
	t._check(choices_ok and seen.size()==30,"A full cycle without repeating")
	var shirt: int = q.Cr.angelus_index
	var owned: Array = g.armario_owned()["15"]
	var stored: Array = g.muebles.state.items.filter(func(it): return it.sku==q.BENCH)
	t._check(g.pc==old_pc+25 and owned.count(shirt)==1 and stored.size()==1 and stored[0].room=="" and q.note()==Loc.t("an_achievement"),"25 PC, vest, bench in storage, achievement")
	t._check(q.Cr.wardrobe_only(15,shirt) and not q.Cr.shop_only(15,shirt),"Exclusive number 13")
	var sel := preload("res://scripts/creator.gd").defaults()
	sel[15] = shirt
	var vp := preload("res://scripts/ropa_icono.gd").viewport(q.Cr.look(sel),15)
	g.add_child(vp)
	t._check(vp.find_child("angelus_dorsal",true,false)!=null and vp.find_child("angelus_dorsal_atras",true,false)!=null,"Same number on chest and back")
	if t.shots:
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("res://shots/angelus_camiseta.png")
	vp.queue_free()
	var stored_save = g._load_slot(0)
	t._check(stored_save.stats[q.BOOK].size()==30 and stored_save.stats.muebles.items.any(func(it): return it.sku==q.BENCH) and stored_save.stats.armario["15"].has(float(shirt)),"All rewards persist after saving")
	q.menu("")
	g._ask_pick(0)
	g._ask_pick(0)
	g._ask_pick(0)
	_close(g)
	t._check(g.pc==old_pc+25 and q.book().size()==30 and g.armario_owned()["15"].count(shirt)==1 and g.muebles.state.items.filter(func(it): return it.sku==q.BENCH).size()==1,"Replays never duplicate prizes")
	if not stored.is_empty():
		await _home(t,g,stored[0],q.Cr.look(sel))

func _home(t,g,piece: Dictionary,outfit: Dictionary) -> void:
	g.set_time(11.0)
	g.casa.set_state(0)
	g._use_door(true,g.casa)
	g.player.show()
	g.player.set_look(outfit)
	var s = g.muebles
	var at: Vector2 = g.player.p
	var items: Array = s.state.items
	var placed := piece.duplicate()
	placed.merge({"room":"sala","x":7,"z":2},true)
	s.state.items = [placed]
	var ok := true
	for turn in 4:
		placed.turn = turn
		s.render(s.state.items)
		var model = s.models[int(piece.uid)]
		for side in [-1,1]:
			var pos: Vector3 = model.to_global(Vector3(side*1.16,0,0))
			g.player.p = Vector2(pos.x,pos.z)
			g.player.sync()
			var seat: Dictionary = s.rest_near()
			ok = ok and seat.get("place")==model.places[0 if side==-1 else 1]
			if turn==2 and side==1 and not seat.is_empty():
				g.sit_down(seat)
				t._check(not g.sitting.is_empty() and not g.player.vis.visible,"Sit on the earned bench wearing number 13")
				if t.shots:
					g.hud.toast("",0.0)
					for label in g.floats: label.hide()
					var centre: Vector3 = model.global_position+Vector3.UP*0.98
					await t._view_at(centre+Vector3(1.25,0.91,3.55),centre,"angelus_banco",38)
				g.stand_up()
	t._check(ok,"Both seats in all four rotations")
	s.state.items = items
	s.render(items)
	g.player.p = at
	g.player.sync()
