extends RefCounted

func _start(g) -> bool:
	var a = g.named.angelus
	g.player.p = a.p+Vector2(1.3,0)
	g.player.sync()
	g.talk_to(a)
	if g._ask==null: return false
	var opt: int = g._ask.options.size()-3
	if opt<0: return false
	g._ask_pick(opt)
	for i in 8:
		if g.dlg==null: break
		g.dlg.cool = 0.0
		g.dlg.shown = 10000.0
		g.dialog_advance()
	return g.nadie.active()

func _arrive(g) -> void:
	var m = g.nadie
	var at: Vector2 = m.destination()
	g.player.p = at
	g.player.global_position = MapData.at(at)
	g.player.sync()
	g.paseos._put(m.n,at+Vector2(1.7,0))
	g._side_tick(0.1,at)

func _skip(m) -> void:
	for i in 18:
		if m.scene==null: break
		m.animate(10.0)

# Retake the three in-world newspaper photographs only on request.
func _photo(t,m,code: String) -> void:
	m.remaining += 6.0
	m.last._label.hide()
	m.cast.player.hide()
	await t._frames(5)
	await RenderingServer.frame_post_draw
	var frame: Image = t.get_viewport().get_texture().get_image()
	var box := Rect2i(0,0,int(frame.get_width()*0.62),int(frame.get_width()*0.62*278/552))
	box.position = Vector2i(int(frame.get_width()*0.52),int(frame.get_height()*0.54))-box.size/2
	var photo := frame.get_region(box)
	photo.resize(552,278,Image.INTERPOLATE_LANCZOS)
	photo.save_png("res://assets/diario/nadie_"+code+".png")
	m.cast.player.show()
	m.last._label.show()

func run(t,g) -> void:
	var m = g.nadie
	var a = g.fiesta.angelus
	var q = g.fiesta.pensador.questions
	g.phase = "free"
	g.clock_hold = true
	g.chavisca = false
	g.stats.pc_on = true
	g.day_n = 10
	g.weekday = 1
	g.set_time(13.0)
	g.paseos.on = true
	g.fiesta.sync(true)
	g.player.p = Vector2(7000,7000)
	if not g.paseos.out(a): g.paseos.take(a,g.fiesta._town_spot(),false)
	a.show()
	g.hud.play_ui.show()
	g.player.show()
	g.stats.angelus_respuestas = {}
	for i in 4: g.stats.angelus_respuestas[q.ANYWHERE[i]] = [0,0,i]
	t._check(not m.available(),"Still locked after four questions")
	g.stats.angelus_respuestas["patos"] = [2,1,7]
	g.marcas.sync_hours()
	t._check(a in m.givers(true) and m.available(),"Unlocked after five answers")
	t._check(not g.paseos._wanted(a),"The offer does not stop his own outings")
	var entry: Dictionary = g.registro().una("nadie")
	t._check(g.registro().linea(entry)[1]==Loc.t("ns_available"),"Offer in the journal")
	var lang := Loc.code()
	for locale in Loc.LANGS:
		Loc.lang = locale
		var text_ok: bool = Loc.t("ns_acto")[1].contains("%s") and Loc.t("ns_quote").contains("%s")
		for stage in m.Stops: text_ok = text_ok and Loc.t("ns_hint_"+stage)!="ns_hint_"+stage
		for option in ["a","b","c"]:
			var article: Dictionary = g.diario.Copy.article({"id":"nadie","final":option})
			text_ok = text_ok and article.title.to_upper()==Loc.t("di_story_nadie_"+option)[0].to_upper()
		t._check(text_ok and Loc.t("c_values")[15].size()==m.Cr.OPTIONS[15].values.size(),"Dialogues, news and wardrobe "+locale)
	Loc.lang = lang
	var pc: int = g.pc
	var friend: int
	if not _start(g):
		t._check(false,"Could not start via normal interaction")
		return
	t._check(a.look_data.top==m.Jersey.INCOGNITO and m.active(),"Angelus puts on the outfit")
	if t.shots: await t._shot("nadie_camino")
	g.player.p = m.destination()+Vector2(7.5,0.0)
	g.paseos._put(a,g.player.p+Vector2(70.0,0.0))
	m.tick(g.player.p)
	t._check(a.p.distance_to(g.player.p)<2.0 and a.p!=g.player.p,"Catches up after a long drive")
	g.player.p += Vector2(5.0,0.0)
	g.player.global_position = MapData.at(g.player.p)
	m.tick(g.player.p)
	t._check(g.paseos._wanted(a),"His routine gives way to the errand")
	t._check(a.still and a.home==g.player.p,"Follows on foot from %s towards %s (player %s)"%[a.p,a.home,g.player.p])
	var gap: float = a.p.distance_to(g.player.p)
	await t._frames(18)
	t._check(a.p.distance_to(g.player.p)<gap,"Walks closer to the player")
	g.talk_to(a)
	t._check(g.dlg!=null and g._ask==null,"Disguised Angelus gives a reminder")
	if g.dlg!=null:
		g.dlg.cool = 0.0
		g.dlg.shown = 10000.0
		g.dialog_advance()
	for stage in ["plaza","centro","estacion"]:
		_arrive(g)
		t._check(m.scene!=null and g.side.stage==stage,"Overhear "+stage)
		if m.scene==null: return
		if t.shots:
			m.remaining += 4.0
			await t._shot("nadie_"+stage)
			if stage=="estacion":
				var station = g.world.estacion
				var previous: bool = station.restored
				station.set_restored(not previous)
				m.remaining += 3.0
				await t._shot("nadie_otra_estacion")
				station.set_restored(previous)
			t._check(not a.visible and not g.player.visible and not g.hud.play_ui.visible,"No duplicate or talk prompt in "+stage)
		m.animate(0.38)
		m.advance()
		m.animate(0.02)
		t._check(m.index==2,"Advance a murmur")
		_skip(m)
		if stage=="plaza":
			var checkpoint = g._load_slot(0)
			t._check(checkpoint.stats.nadie_paso=="centro","Saved next meeting")
			m.abort()
			t._check(a.look_data.top==m.Jersey.TOP and not m.active(),"Return his shirt after abandoning")
			if not _start(g):
				t._check(false,"Could not resume")
				return
			t._check(g.side.stage=="centro","Rejoin at the right meeting")
	for k in 3:
		var code: String = ["a","b","c"][k]
		if k>0:
			g.diario.clear()
			g.stats.erase("nadie_fin")
			g.stats.nadie_paso = "cementerio"
			g.stats.hemeroteca = []
			m.restore()
			if not _start(g):
				t._check(false,"Could not restart before "+code)
				return
		_arrive(g)
		t._check(g._ask!=null and g._ask.options.size()==3,"Three endings")
		if g._ask==null: return
		if t.shots and k==2: await t._shot("nadie_elige")
		friend = g.folk.trust("angelus")
		g._ask_pick(k)
		t._check(m.script_lines[2][1].contains(Loc.t("an_q_patos")[3][0]),"Eulogy quotes the player")
		if k==1 and t.shots:
			m.animate(10.0)
			m.animate(10.0)
			m.remaining += 4.0
			await t._shot("nadie_recuerdo")
		if k==2 and t.shots:
			for i in 5: m.animate(10.0)
			m.animate(0.31)
			m.remaining += 4.0
			await t._shot("nadie_final")
		if t.shots and OS.get_cmdline_user_args().has("--fotos-nadie"):
			await _photo(t,m,code)
		_skip(m)
		t._check(g.registro().linea(entry)[1]==Loc.t("log_done"),"Journal marked complete")
		var saved = g._load_slot(0)
		t._check(saved.stats.get("nadie_fin")==code and not saved.stats.has("nadie_paso"),"Ending "+code+" saved")
		t._check(not m.active() and m.scene==null and g.cam_fixed==null and g.player.visible and a.look_data.top==m.Jersey.TOP,"Stage cleaned up")
		t._check(g.pc==pc+5*(k+1),"Points "+str(g.pc))
		t._check(g.folk.trust("angelus")==mini(100,friend+10),"Friendship %d -> %d"%[friend,g.folk.trust("angelus")])
		t._check(g.armario_owned()["15"].count(m.Cr.incognito_index)==1,"Single disguise")
		t._check(g.diario.issues().back().final==code and g.chismes.said("nadie",a).size()>0 and Loc.t("murmullo_nadie_"+code) in g.chismes.whispers(),"News and gossip "+code)
		t._check(m.givers(true).is_empty() and Loc.resucitado==(k==2) and a.shown_name()==Loc.t("n_resucitao" if k==2 else "n_angelus"),"Name and no repeat "+code)
		if k==2:
			g.stats.erase("nadie_fin")
			m.restore()
			t._check(a.shown_name()!=Loc.t("n_resucitao"),"No leak to another slot")
			g.stats.nadie_fin = saved.stats.nadie_fin
			m.restore()
			t._check(a.shown_name()==Loc.t("n_resucitao") and a.id=="angelus","Persistent nickname, stable id")
			if t.shots:
				t.get_tree().process_frame.disconnect(t._read_news)
				g.diario.tick()
				await t._shot("nadie_diario")
				t.get_tree().process_frame.connect(t._read_news)
			g.diario.clear()
			var sel := preload("res://scripts/creator.gd").defaults()
			sel[15] = m.Cr.incognito_index
			var outfit: Dictionary = m.Cr.look(sel)
			g.player.set_look(outfit)
			t._check(outfit.top==m.Jersey.INCOGNITO and m.Cr.wardrobe_only(15,sel[15]) and not m.Cr.shop_only(15,sel[15]),"Wardrobe only outfit on the player")
			if t.shots:
				g.hud.quiet()
				g.hud.card_box.clear()
				g.talk_to(a)
				await t._shot("nadie_mote")

	# Load the actual slot via the same entry point as the main menu.
	if g._ask!=null: g._ask_pick(g._ask.options.size()-1)
	Loc.resucitado = false
	g._continue(0)
	await t._frames(15)
	t._check(m.done() and Loc.resucitado and g.named.angelus.shown_name()==Loc.t("n_resucitao"),"Continue restores Angelus's name")
	t._check(g.armario_owned()["15"].count(m.Cr.incognito_index)==1 and g.diario.has_issue("nadie"),"Wardrobe and news after Continue")
