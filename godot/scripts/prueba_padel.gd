extends RefCounted
const B = preload("res://scripts/bola_padel.gd")

func physics(t) -> void:
	var results := []
	for fps in [30,60,144]:
		var b := B.new()
		b.launch(Vector3(0,1.3,-6.8),Vector2(-3.84,7.9),1.03)
		var contacts := []
		for i in 4*fps:
			b.tick(1.0/fps)
			contacts.append_array(b.events)
			if b.end!="": break
		results.append(b.p)
		t._check(contacts==["floor","glass","glass","floor"] and b.end=="double","Padel | double glass before second bounce at "+str(fps))
	t._check(results[0].is_equal_approx(results[1]) and results[0].is_equal_approx(results[2]),"Padel | independent of frame time")
	for row in [[Vector2(4.42,3.1),1.03,"wire","double"],[Vector2(7,4),1.08,"wire","out"],
			[Vector2(0,6),0.23,"net","net"],[Vector2(0,5.2),2.6,"floor","escape"]]:
		var b := B.new()
		b.launch(Vector3(0,1.3,-6.8),row[0],row[1])
		b.tick(5.0)
		t._check(row[2] in b.events and b.end==row[3],"Padel | %s %s %s"%[row[2],b.events,b.end])

func tactics(t) -> void:
	var m := preload("res://scripts/partido_padel.gd").new()
	m.rng.seed = 123
	m.score = [3,3]
	t._check(m.golden(),"Doubles | deciding point at 40 all")
	m._point(1,"double")
	m.tick(2.1,Vector2.ZERO)
	t._check(m.games==[0,1] and m.score==[0,0] and m.server==2,"Doubles | sudden death and alternating server")
	m.tick(1.82,Vector2.ZERO)
	t._check(m.hits==1 and m.receiver==0 and m.ball.destination.x>0 and not m.reachable(0),"Doubles | diagonal serve with compulsory bounce")
	m.feet = [Vector2(2.8,7.1),Vector2(-2.8,6.6),Vector2(-2,-6.8),Vector2(2,-5.5)]
	m.ball.p = Vector3(0,1.3,-6.8)
	m._launch(2,Vector2(-3.84,7.9),1.03)
	t._check(m.receiver==1 and m.goals[0].x>0 and m.planned_walls>0,"Doubles | teammate takes the left glass, player covers right")
	m.feet[0] = Vector2(-2.7,7.1)
	m.feet[1] = Vector2(2.7,7.1)
	m._launch(2,Vector2(-3.84,7.9),1.03)
	t._check(m.receiver==0 and m.goals[1].x>0,"Doubles | swap coverage after crossing")
	m.manual = 0.22
	m.contact = m.age+0.65
	m.feet[0] = Vector2(3.9,7)
	m.feet[1] = m.goals[0]+Vector2.RIGHT
	m._move(Vector2.RIGHT)
	t._check(m.receiver==1 and m.goals[1].x<0,"Doubles | partner rescues a ball abandoned mid-run")
	m.feet[2] = Vector2(-2,-2.8)
	m.feet[3] = Vector2(2,-3.1)
	m.ball.p = Vector3(-2,1.15,6.3)
	m._strike(1)
	t._check(m.ball.destination.y < -8.5 and m.ball.v.y>9,"Doubles | lob the pair at the net")

func run(t) -> void:
	physics(t)
	tactics(t)
	var g = t.g
	var v = g.tenis.viuda
	g.save_prefix = "user://selftest_padel_"
	g.dev_blind = true
	g.paseos.on = true
	g.weekday = 3
	g.set_time(17.0)
	g.tenis.tick(3)
	g.tenis.tick(0.1)
	for id in ["maite","nuria"]:
		var n = g.named[id]
		t._check(g.comunidad.in_guide(id) and g.comunidad.female(id) and n.lines_key==id+"_padel" and n.look.top==39 and n._hr.has_node("Pala") and not n.away and n.p.distance_to(v.n.p)<3,"Padel | "+id+" at Oasis")
		t._check(Loc.t("amistad_voz_"+id).size()==4 and Loc.t(n.lines_key) is Array,"Padel | personal street and friendship dialogue for "+id)
	var earnings: int = g.money
	g.player.p = v.n.p+Vector2(0,-1.7)
	g.player.sync()
	g.dev_blind = false
	var tracks = g.get_tree().get_nodes_in_group("pistas_padel")
	t._check(tracks.size()==3 and v.sports,"Padel | all three courts at the Oasis, afternoon practice")
	if tracks.size()!=3 or not v.sports: return
	if t.shots:
		g.phase = "selfshot"
		g.hud.play_ui.hide()
		var c = tracks[1]
		await t._view_at(c.to_global(Vector3(10,21,28)),c.to_global(Vector3(0,0.8,0)),"padel_oasis",45)
		g.phase = "free"
		g.hud.play_ui.show()
	for i in 3:
		g.talk_to(v.n)
		t._check(g._ask!=null and g._ask.options.size()==4,"Padel | match, practice, chat or leave")
		if g._ask==null: return
		var prev := [g.player.global_transform,v.n.global_transform,g.cam.global_transform,g.cam.fov,v.paddle.transform]
		g._ask_pick(1)
		var panel = v.panel
		if panel==null:
			t._check(false,"Padel | missing panel")
			return
		t._check(g.phase=="padel" and panel.court==tracks[i] and not panel.court.back.visible and not v.ball.visible,"Padel | use court "+str(i+1))
		var tap := InputEventAction.new()
		tap.action = "interact"
		tap.pressed = true
		if i==0: await t._shot("padel_practica")
		if i==1:
			Touch._show(true)
			var main: Vector2 = Touch._buttons[0].centre
			t._box_touch(0,main,true)
			t._box_touch(0,main,false)
			if t.shots: await t._shot("padel_tactil")
		else:
			panel.input(tap)
		t._check(not panel.waiting,"Padel | start from action or touch")
		var returned := 0
		for j in 1600:
			panel.tick(1.0/60)
			if panel.play.walls>0 and panel.reachable():
				if t.shots and i==2 and returned==0:
					g.phase = "selfshot"
					await t._shot("padel_cristal")
					g.phase = "padel"
				panel.input(tap)
				panel.tick(1.0/60)
				if panel.play.receiver<0: returned += 1
			if returned>=6: break
		t._check(returned==6,"Padel | all six feeds playable after wall: "+str(returned))
		tap.action = "m_back"
		panel.input(tap)
		t._check(g.phase=="free" and not panel.visible and panel.court.back.visible,"Padel | restore the wall and the street")
		t._check(g.player.global_transform.is_equal_approx(prev[0]) and v.n.global_transform.is_equal_approx(prev[1]),"Padel | both actors back")
		t._check(g.cam.global_transform.is_equal_approx(prev[2]) and g.cam.fov==prev[3] and v.paddle.transform.is_equal_approx(prev[4]),"Padel | restore camera and paddle")
		if i==1: Touch._show(false)
	t._check(g.money==earnings and not g.stats.has("padel_victorias_viuda"),"Padel | no awards in practice")
	await doubles(t)
	g.dev_blind = true
	# Jump out of sight. A player at the gate would see them walk away.
	g.player.p = Vector2.ZERO
	g.player.sync()
	g.set_time(10.5)
	g.tenis.tick(3)
	t._check(g.named.maite.lines_key=="maite_cafe" and g.named.nuria.lines_key=="nuria_paseo" and g.named.nuria.look.top==1 and g.named.maite.look.top==2 and not g.named.maite._hr.has_node("Pala"),"Padel | morning routines in street clothes")
	g.dev_blind = false

func doubles(t) -> void:
	var g = t.g
	var v = g.tenis.viuda
	var original: Vector2 = g.player.p
	var coach: Vector2 = v.n.p
	for side in 2:
		g.talk_to(v.n)
		g._ask_pick(0)
		t._check(g._ask!=null and g._ask.options.size()==3,"Doubles | choose partner or return")
		if g._ask==null: return
		g._ask_pick(side)
		var panel = v.panel
		var m = panel.game
		m.rng.seed = 455+side
		t._check(g.phase=="padel" and panel.players.size()==4 and panel.players[1+side]==v.n and panel.rackets.size()==4,"Doubles | four players and Viuda on chosen team")
		var tap := InputEventAction.new()
		tap.action = "interact"
		tap.pressed = true
		if side==0:
			await t._shot("padel_dobles")
			panel.input(tap)
		else:
			Touch._show(true)
			var main: Vector2 = Touch._buttons[0].centre
			t._check(Touch._buttons[1].action=="punch" and Touch._buttons[2].action=="box_punch_other" and Touch._buttons[1].centre.distance_to(main)>155,"Doubles | separate native buttons for lob and drive")
			t._box_touch(0,main,true)
			t._box_touch(0,main,false)
			if t.shots: await t._shot("padel_parejas")
		t._check(m.state!=m.READY,"Doubles | start with controls")
		tap.action = "pause"
		panel.input(tap)
		var pos: Vector3 = m.ball.p
		panel.tick(0.1)
		t._check(panel.paused and m.ball.p==pos,"Doubles | pause freezes play")
		panel.input(tap)
		tap.action = "interact"
		var earned: int = g.money
		var partner := "viuda" if side==0 else "maite"
		var trust: int = g.folk.trust(partner)
		var heard := false
		var exchange := false
		var played := {}
		var capture: bool = side==0 and t.shots
		for j in 14500:
			if m.state==m.READY and m.server==0: panel.input(tap)
			if m.receiver==0 and panel.reachable():
				if capture and m.hits>1:
					g.phase = "selfshot"
					await t._shot("padel_punto")
					g.phase = "padel"
					capture = false
				panel.input(tap)
			panel.tick(1.0/30)
			if panel.bubble.visible:
				heard = true
				if m.state==m.GAME and m.age>2 and not exchange:
					exchange = true
					if t.shots and side==0:
						g.phase = "selfshot"
						await t._shot("padel_murmullos")
						g.phase = "padel"
			if m.sound=="hit": played[m.hitter] = true
			if m.state==m.FINISHED: break
		t._check(played.size()==4,"Doubles | everyone returns a ball "+str(played))
		t._check(m.state==m.FINISHED and m.games.max()==2,"Doubles | best of three "+str(m.games))
		t._check(heard and exchange and not panel.bubble.visible,"Doubles | murmurs, exchange before serve and quiet results")
		panel.tick(0.5)
		t._check(g.money==earned+(15 if m.winner==0 else 0) and g.folk.trust(partner)>trust and panel.receipt.pc==(2 if m.winner==0 else 0),"Doubles | one settlement with "+partner)
		earned = g.money
		trust = g.folk.trust(partner)
		if side==0: await t._shot("padel_final")
		panel.input(tap)
		t._check(panel.game!=m and panel.game.games==[0,0],"Doubles | rematch and clear score")
		tap.action = "pause"
		panel.input(tap)
		tap.action = "m_right"
		panel.input(tap)
		tap.action = "interact"
		panel.input(tap)
		t._check(g.phase=="free" and g.player.p==original and v.n.p==coach and panel.court.back.visible and panel.players.is_empty() and not is_instance_valid(panel.prop),"Doubles | leave and restore the whole court")
		t._check(g.money==earned and g.folk.trust(partner)==trust and panel.receipt.is_empty(),"Doubles | abandoned rematch pays nothing")
		if side==1: Touch._show(false)
		var key := "padel_victorias_"+partner
		for j in range(int(g.stats.get(key,0)),2): g.tenis.padel_reward(side==0,true)
		var prize: Dictionary = g.tenis.padel_reward(side==0,true)
		var creator = preload("res://scripts/creator.gd")
		t._check(prize.kit in g.armario_owned()["15"] and creator.wardrobe_only(15,prize.kit) and not creator.shop_only(15,prize.kit) and Loc.t("c_values")[15].size()==creator.OPTIONS[15].values.size(),"Doubles | exclusive wardrobe reward "+partner)
		t._check(prize.cup==(side==1) and g.muebles.owned("copa_padel")==side,"Doubles | cup requires both partners")
		if t.shots and side==1:
			# Inspect the actual inventory item in the game's lighting.
			var trophy = preload("res://scripts/mueble.gd").new()
			trophy.build("copa_padel",false)
			g.add_child(trophy)
			for part in trophy.get_children(): part.layers = 1
			trophy.global_position = v.n.global_position+Vector3.UP*15
			var focus: Vector3 = trophy.global_position+Vector3.UP*0.44
			g.phase = "selfshot"
			g.hud.play_ui.hide()
			await t._view_at(focus+Vector3(0.26,0.28,-2.1),focus,"padel_copa",32)
			g.phase = "free"
			g.hud.play_ui.show()
			trophy.free()
		var again: Dictionary = g.tenis.padel_reward(side==0,true)
		t._check(again.kit==-1 and not again.cup and g.muebles.owned("copa_padel")==side,"Doubles | no duplicate awards")
	var cup = preload("res://scripts/mueble.gd").new()
	cup.build("copa_padel",false)
	t._check(cup.height_m>0 and cup.find_children("*","Label3D",false,false).size()==1,"Doubles | engraved trophy")
	cup.free()
	var saved = g._load_slot(g.slot)
	t._check(saved.stats.get("padel_copa",false) and saved.stats.muebles.items.any(func(item): return item.sku=="copa_padel"),"Doubles | saved trophy")
	var loss: Dictionary = g.tenis.padel_reward(true,false)
	t._check(loss.money==0 and loss.pc==0 and loss.friendship==1 and loss.wins==4,"Doubles | losing still grows friendship")

