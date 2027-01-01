extends RefCounted

func _read(g) -> void:
	for i in 20:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dialog_advance()

func run(t,g) -> void:
	g.phase = "free"
	g.phone_call = null
	g.hud.phone(false)
	g.dlg = null
	g.stats.nombre = "Dani"
	var a = g.folk.amistad
	var mum = g.named.mariajo
	t._check(not a.greet(mum,0.0) and not a.chat(mum),"No greetings or personal stories at zero")
	g.folk.add(mum.id,25)
	t._check(not a.greet(mum,0.99) and a.greet(mum,0) and not mum._label.text.contains("Dani"),"An acquaintance greets without the name")
	t._check(not a.greet(mum,0) and g.folk.trust(mum.id)==25,"No free trust or repeat greetings")
	mum.tick_bark(30)
	g.day_n+=1
	g.folk.add(mum.id,25)
	mum.state = "idle"
	mum.anim(false,0.016,0.0)
	mum.p = g.player.p+Vector2(sin(g.player.h),cos(g.player.h))*3.8
	mum.h = g.player.h+PI
	mum.away = false
	mum.visible = true
	mum.sync()
	mum.reset_physics_interpolation()
	var waved: bool = a.passing(2.0,g.player.p)
	t._check(a.nearby.has(mum.id),"The pedestrian notices the player approaching on the street")
	t._check((waved or a.greet(mum,0.0)) and mum._label.text.contains("Dani"),"Personal greeting from 50")
	mum.tick_bark(0.35)
	mum.wave_pose()
	t._check(mum._hl.position.y>1.25,"Raised free hand")
	if t.shots:
		g.hud.play_ui.hide()
		g.player.hide()
		var p: Vector3 = mum.global_position
		await t._view_at(p+Vector3(sin(mum.h),0.37,cos(mum.h))*4.7,p+Vector3.UP*1.32,"amistad_saludo")
		g.player.show()
		g.hud.play_ui.show()
	# The introduction can ring during the screenshot. Keep the call for
	# one check, then run all the conversations in the same frame.
	if g.phone_call!=null:
		t._check(not a.chat(mum),"No interruptions during a call")
		g.phone_call = null
		g.hud.phone(false)
	mum.tick_bark(30)
	mum.anim(false,0.016,0.0)
	t._check(mum._hl.position.y<1 and not mum.is_barking(),"Hand lowered after the greeting")
	g.folk.add(mum.id,25)
	g.talk_to(mum,true)
	t._check(g.dlg!=null and not g.stats.get("inv",{}).has("bocata"),"Gift waits until the conversation ends")
	_read(g)
	t._check(g.stats.get("inv",{}).get("bocata",0)==1,"Mariajo hands over lunch")
	var over := true
	for id in a.FAMILY:
		var n = g.named[id]
		g.folk.add(id,100)
		over = over and not a.revealed(id) and a.note(id).contains("???")
		for i in 4:
			if not a.chat(n):break
			_read(g)
			if id=="ruz_hijo" and g._ask!=null:
				g._ask_pick(0)
				_read(g)
		over = over and a.revealed(id) and a.note(id)==Loc.t("amistad_nota_"+id) and a._record(id).heard.size()==4
	t._check(over,"Four conversations and a personal notebook entry for each family member")
	t._check(g.inventario.key_items().filter(func(item):return item.id=="reserva_ruz").size()==1,"Family reserve is a single keepsake")
	var v = g.named.victoria_heredia
	var follow: bool = a.chat(v)
	t._check(follow and g.dlg.lines[0]==Loc.t("amistad_victoria_respuesta")[0],"Victoria remembers the walk")
	_read(g)
	var saved = g._load_slot(g.slot)
	t._check(saved!=null and saved.stats.get("amistades",{}).get("victoria_heredia",{}).get("answer",false),"The reply survives a save")
	if not over or saved==null: return
	g.stats = saved.stats
	g.folk.restore(saved.folk)
	a._finish("mariajo",3)
	t._check(g.stats.inv.bocata==1 and not a.chat(v) and a.revealed("ruz_padre"),"No duplicate gifts or secrets after loading")
	g.stats.amistades.victoria_heredia.erase("answer")
	g.stats.amistades.ruz_hijo.heard.erase("4")
	a.chat(g.named.ruz_hijo)
	_read(g)
	g._ask_pick(1)
	_read(g)
	t._check(a.chat(v) and g.dlg.lines[0]==Loc.t("amistad_victoria_respuesta")[1],"The book leads to the other reply")
	_read(g)
	var pair := {"a":g.named.ruz_madre,"b":mum}
	mum.p = g.player.p + Vector2(3,0)
	pair.a.p = g.player.p + Vector2(24,0)
	a.conversation(pair,0)
	t._check(not pair.has("scripted"),"The player is too far from the speaker to hear a remark")
	pair.a.p = mum.p + Vector2(1.4,0)
	a.conversation(pair,0)
	t._check(pair.a==mum and pair.get("scripted",[]).size()==4 and pair.scripted[0].contains("Dani"),"A friend talks about the player in a street conversation")
	var scene := {"a":mum,"b":g.named.ruz_madre,"scripted":["existing"]}
	a.conversation(scene,0)
	t._check(scene.scripted==["existing"],"A scripted scene keeps priority")
	g.stats.arturito_paseo = true
	t._check(a.note("arturito")==Loc.t("amistad_nota_arturito"),"Arturito remembers the walk at the first trust mark")
	g.stats.chiki_maria = true
	t._check(a.note("chiki")==Loc.t("amistad_nota_chiki") and not a.note("paca").is_empty(),"Existing confidences use their own save flags")
	_town(t,g,a)
	if t.shots:
		for id in a.FAMILY:
			g.comunidad.meet(id,true)
		g.open_agenda()
		for frame in 600:
			if g.gacha.studio_done: break
			await t._frames(1)
		g.menu.rebuild()
		g.hud.toast_slot.hide()
		g.hud._toast_t = 0.0
		var book = g.menu.libreta
		book._select(book.rows.find_custom(func(r):return r.get("who","")=="mariajo" and not r.has("phone_only")))
		var row: Dictionary = book.rows[book.cursor]
		t._check(row.get("bond",0)==4 and row.get("confidence_note","")==a.note("mariajo") and row.tex!=null,"Agenda shows the portrait, bond and confidence")
		await t._shot("amistad_agenda")
		book._select(book.rows.find_custom(func(r): return r.get("who","")=="paca" and not r.has("phone_only")))
		await t._shot("amistad_paca")
		g._close_pause()
		await t._frames(4)

func _town(t,g,a) -> void:
	var all_lines := true
	var voices := 0
	var missing := []
	var roster: Array = g.comunidad.roster()
	for id in roster:
		if id in a.FAMILY: continue
		var b: Array = Loc.t("amistad_voz_"+id)
		all_lines = all_lines and b.size()==4 and b.all(func(line): return line is String and not line.is_empty())
		voices+=1
		if id not in a.BY_POST and id not in a.DOGS and not g.named.has(id): missing.append(id)
	t._check(voices==roster.size()-10 and all_lines,"Every new profile has four personal lines")
	t._check(missing==["katakumba"] or missing.is_empty(),"All neighbours are reachable in town, by post or after the arcade opens")
	t._check(a.note("goat").is_empty() and not a.note("paca").is_empty(),"Only roster characters have personal entries")
	g.folk.add("paca",25)
	var paca = g.named.paca
	g.comunidad.meet("paca",true)
	var row := {"who":"paca"}
	var news = g.NovedadesS.new(g,g.AGENDA)
	news.read("com_folk",row)
	t._check(a.chat(paca) and not a.note("paca").contains(g.dlg.lines[0]),"A story stays private until the last line")
	t._check(not g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",row),"No pin for points or an unfinished conversation")
	_read(g)
	news = g.NovedadesS.new(g,g.AGENDA)
	t._check(news.has_row("com_folk",row),"A new quote relights an already read neighbour")
	news.read("com_folk",row)
	t._check(not g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",row),"Reading the quote clears the pin")
	t._check(a.note("paca").contains(Loc.t("amistad_voz_paca")[0]) and not a.chat(paca),"First story goes in the notebook once")
	g.folk.add("paca",50)
	var qty := int(g.stats.inv.get("bocata",0))
	a.chat(paca)
	_read(g)
	t._check(g.stats.inv.bocata==qty+1 and a.pending("paca")==2,"A one-off gift and the earlier story are both available")
	g.folk.add("paca",25)
	a.chat(paca)
	_read(g)
	g.NovedadesS.new(g,g.AGENDA).read("com_folk",row)
	a.chat(paca)
	_read(g)
	t._check(not g.NovedadesS.new(g,g.AGENDA).has_row("com_folk",row),"Catching up on an older anecdote does not relight the card")
	var masks: int = g.eco.masks()
	g.stats.eco_masks = 4
	t._check(a.has_confidence() and g.eco._accepted_lines(false).size()==1,"A veteran gets the usual fifth mask")
	g.stats.eco_masks = masks
	t._check(a.note("paca").contains(Loc.t("amistad_voz_paca")[3]) and g.stats.inv.bocata==qty+1,"An older story cannot replace the final confidence")
	g.folk.add("edut",100)
	t._check(a.pending("edut")==3,"The established confession must happen first")
	g.stats.edut_verdad = 0
	t._check(a.pending("edut")==4 and a.revealed("edut"),"A confession on day zero counts")
	a.encounter("facundo",true)
	a.encounter("facundo",true)
	t._check(g.folk.trust("facundo")==6 and "facundo" in g.cartas.recipients(),"Playing at the centre earns trust and allows letters")
	for id in g.paseos.noria.people:
		g.folk.add(id,25)
		var line: String = Loc.t("amistad_voz_"+id)[0]
		t._check(a.note(id).contains(line) and a.chat(g.named[id]) and g.dlg.lines[0]==line,"The table and the street share a confidence: "+id)
		_read(g)
		t._check(a.pending(id)==0,"Street confidence is heard once: "+id)
	a.encounter("emir_kaya")
	a.encounter("emir_kaya")
	t._check(g.folk.trust("emir_kaya")==3,"Emir can greet once per day")
	g.comunidad.meet("reme",true)
	g.folk.add("reme",20)
	var letter := {"to":"reme","good":true,"due":0,"done":false}
	g.cartas.letters().append(letter)
	g.cartas.tick(1.0)
	g.cartas.tick(1.0)
	t._check(letter.done and g.folk.trust("reme")==25 and a.note("reme").contains(Loc.t("amistad_voz_reme")[0]),"An off-map reply arrives once, without a phone actor")
	var second := {"to":"reme","good":false,"due":0,"done":false}
	g.cartas.letters().append(second)
	g.cartas.tick(1.0)
	t._check(second.done and g.folk.trust("reme")==25,"A rude letter respects the existing trust floor")
	g.folk.add("rodolfo",100)
	t._check("rodolfo" not in g.cartas.recipients() and a.note("rodolfo")==Loc.t("amistad_voz_rodolfo")[3],"Rodolfo has no human dialogue")
	g.folk.add("izan_pre",75)
	g.folk.add("ruben_macros",75)
	for i in 2:
		g.stats.get("amistades",{}).erase("izan_pre")
		g.stats.get("amistades",{}).erase("ruben_macros")
		a.chat(g.named.izan_pre)
		_read(g)
		g._ask_pick(i)
		t._check(a.chat(g.named.ruben_macros) and g.dlg.lines[0]==Loc.t("amistad_gym_eco")[i],"Héctor remembers cardio route %d" % i)
		_read(g)
		t._check(a._record("ruben_macros").get("answer",false) and g.phase=="free","Route response completes without leaving the player in a menu")
	var store = g.named.get("moda_tetoqa")
	if store!=null:
		g.folk.add(store.id,50)
		var visited := []
		a.chat(store,func(): visited.append(true))
		_read(g)
		t._check(visited.size()==1,"A clerk returns to the shop after telling a story")
