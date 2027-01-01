extends RefCounted

func run(t,g) -> void:
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.paseos.on = true
	g.clock_hold = true
	g.eventos.set_paused(false)
	g.set_rain(false,1e9)
	g.player.hide()
	g.hud.play_ui.hide()
	var f = g.fiesta
	var a = f.pensador
	var n = f.angelus
	if OS.get_cmdline_user_args().has("--litrona"):
		await preload("res://scripts/prueba_litrona.gd").new().run(t,g)
		return
	if OS.get_cmdline_user_args().has("--preguntas"):
		await preload("res://scripts/prueba_grandes_preguntas.gd").new().run(t,g)
		return
	const Cr = preload("res://scripts/creator.gd")
	var sel := Cr.defaults()
	var cut: int = f.ANGELUS_LOOK.hair_style
	sel[10] = Cr.OPTIONS[10].values.find(cut)
	t._check(sel[10]==56 and not Cr.skipped(10,sel[10]) and Cr.look(Cr.clean(sel)).hair_style==cut,"Creator and Angelus share the same selectable haircut")
	var initial := Loc.code()
	for locale in Loc.LANGS:
		Loc.lang = locale
		t._check(Loc.t("c_values")[10].size()==Cr.OPTIONS[10].values.size(),"Hairstyle names "+locale)
	Loc.lang = initial
	t._check(a!=null and n!=null and g.npcs.count(n)==1,"one Ángelus")
	for site in ["calle","kueva","plaza","patos","cementerio","caridad","cerro","paseo","estacion","ruina"]:
		var direct: String = {"calle":"angelus_calle","kueva":"angelus"}.get(site,"angelus_charla_"+site)
		for pool in [direct,"angelus_piensas_"+site]:
			var lines: Array = Loc.t(pool)
			var cycle := []
			for turn in lines.size(): cycle.append(a.next_line(pool,lines))
			t._check(lines.size()>=4 and lines.all(func(entry): return entry in cycle) and a.next_line(pool,lines)==cycle.front(),"Full rotation "+pool)
	for i in a.PLAN.size():
		var row: Array = a.PLAN[i]
		g.day_n = i
		g.weekday = i
		g.player.p = Vector2(7000,7000)
		g.set_time(row[1]+0.25)
		f.sync(true)
		if not g.paseos.out(n): g.paseos.take(n,f._town_spot(),false)
		a._schedule(f)
		a._schedule(f)
		t._check(a.activity==row[0] and a._arrived and n.still and not n.away, "Visit "+str(row[0])+" at "+str(n.p))
		if a._arrived:
			g.player.p = n.p + Vector2(4,4)
			g.player.sync()
			n.show()
			await t._frames(32)
			g.phase = "selfshot"
			n.show()
			a._elapsed = 5.2
			a.pose(false)
			n.sync()
			t._check(a._posing and a._arrived, "Pose "+str(row[0]))
			var site: String = "ruina" if row[0]=="estacion" and not g.world.estacion.restored else row[0]
			var chat = Loc.t(a.chat_key("angelus_calle"))
			t._check(chat.size()>=4 and chat[0] is Array and a.chat_key("")=="angelus_charla_"+site,"Local conversation at "+site)
			if row[0] in ["cerro","caridad","paseo"]:
				t._check(a._bottle.visible,"Bottle at "+row[0])
			if i==4:
				var st = g.world.estacion
				t._check(n.p.distance_to(st.map_at(12.2,6.45))<0.2 and not a._aisle.is_empty(),"Wait on the coach side of the station")
			if t.shots:
				var aim := Vector3(sin(n.h),0,cos(n.h))
				var centre: Vector3 = n.global_position + Vector3.UP*0.98
				if i==0:
					await t._view_at(centre+aim.rotated(Vector3.UP,1.3)*2.65+Vector3.UP*0.73,centre+Vector3.UP*0.2,"angelus_perfil",40)
				if i==4:
					var st = g.world.estacion
					var camera: Vector2 = st.map_at(18.5,8.0)
					var across: Vector2 = st.map_at(12.8,4.0)
					await t._view_at(Vector3(camera.x,centre.y+1.6,camera.y),Vector3(across.x,centre.y,across.y),"angelus_darsena",54)
				var angle := -1.16 if i==1 else 0.46
				await t._view_at(centre+aim.rotated(Vector3.UP,angle)*3.65+Vector3.UP*(2.15 if i==1 else 0.9),centre,"angelus_"+row[0],42)
			g.phase = "free"
			n.tick_bark(30.0)
			a._silence = 0.0
			a.tick(0.1,f)
			t._check(n.is_barking(),"Murmur "+str(row[0]))
			if i==1:
				t._check(a.Seats._taken(n.p+Vector2(0,0.65),g),"Space for the whole body on the bench")
			if t.shots and row[0] in ["paseo","cerro","caridad"]:
				g.phase = "selfshot"
				var look := Vector3(sin(n.h),0,cos(n.h))
				var eye: Vector3 = n.global_position + Vector3.UP*1.5
				var suffix: String = "" if i==3 else "_"+row[0]
				await t._view_at(eye+look.rotated(Vector3.UP,0.64)*5.5+Vector3.UP,eye,"angelus_murmullo"+suffix,40)
				if i>4:
					n.tick_bark(30.0)
					var far: Vector3 = eye+look*4.2
					var camera: Vector3 = eye+look.rotated(Vector3.UP,-2.36 if i==5 else 2.4)*6.5 + Vector3.UP*2.35
					await t._view_at(camera,far,"angelus_parque_"+row[0],52)
				g.phase = "free"
			a.interrupt()
			t._check(not a._posing and n.inner.transform.is_equal_approx(Transform3D.IDENTITY) and (a._bottle==null or not a._bottle.visible),"Interrupt "+str(row[0]))
		g.set_time(row[2]+0.1)
		a._schedule(f)
		if i>4: t._check(n.wpts.size()>=4 and a.chat_key("angelus_calle")=="angelus_calle","Back to street through park entrance")
		if i==2: t._check(n.wpts.has(g.luto.cm.gate_out) and n.wpts.has(g.luto.cm.gate_in),"Route back through open arch")
		t._check(a.activity=="" and not n.still and n.walker, "Resume walk after "+str(row[0]))
	var p = g.paseos
	var count := 0
	var cast: Dictionary = g.named.duplicate()
	# Off-duty couriers and occasional appearances are not all instantiated at boot.
	var extra: Array = []
	for id in preload("res://scripts/gacha.gd").FIGURES+["madre_alcalde","comentarista","repartidor","chino","copista","dronero","faenas","pescadera"]:
		if cast.has(id) or id in g.gacha.DOGS: continue
		var b = preload("res://scripts/npc.gd").new()
		b.id = id
		cast[id] = b
		extra.append(b)
	var stories = p.stories
	var original := {}
	var keys := [a.questions.BOOK,"angelus_contado","angelus_ultimo"]
	for stat in keys:
		if g.stats.has(stat): original[stat] = g.stats[stat]
	g.stats[a.questions.BOOK] = {"patos":[1,1,1]}
	var replies_checked := 0
	var third := 0
	for id in cast:
		if id in ["angelus","goat"] or id in g.gacha.DOGS or not is_instance_valid(cast[id]): continue
		var b = cast[id]
		var key: String = p._pair(n,b)
		var expected := ["an_"+id,"an2_"+id]
		if Loc.TX.has("cruce_an3_"+id):
			expected.append("an3_"+id)
			third+=1
		var opener = b if id in ["tiburcia","gachitas","ezequiel"] else n
		if stories.PAIRS.has(key): expected = stories.PAIRS[key].slice(1)
		var seen := []
		var ordered := true
		stories.last.erase(key)
		stories.recent.clear()
		for turn in expected.size():
			var c := {"a":b if turn%2 else n,"b":n if turn%2 else b}
			stories.choose(c,key,g)
			ordered = ordered and c.a==opener and c.scripted is Array and c.scripted.size()==4 and c.topic in expected and c.topic not in seen
			seen.append(c.topic)
		t._check(ordered and seen.has("an_"+id) and seen.has("an2_"+id) and (not Loc.TX.has("cruce_an3_"+id) or seen.has("an3_"+id)),"Personal scenes, correct speaker "+str(id))
		if ordered: count+=1
		var reply_key: String = "an_oye_"+id
		var personal: bool = Loc.TX.has(reply_key)
		if personal:
			var replies: Array = Loc.t(reply_key)
			var heard := []
			for turn in replies.size():
				var anecdote: Array = a.questions.anecdote("patos",b)
				var pair := [anecdote[1],anecdote[3]]
				personal = personal and pair in replies and pair not in heard and "" not in pair
				heard.append(pair)
				a.questions.told({"b":b,"anecdote":"patos"})
			personal = personal and heard.size()>=2
			if personal: replies_checked+=1
		t._check(personal,"Personal response to the player's answers "+str(id))
	for stat in keys:
		if original.has(stat): g.stats[stat] = original[stat]
		else: g.stats.erase(stat)
	t._check(count==replies_checked and count>=131 and third>=27,"All named partners covered")
	print("ANGELUS personal dialogues with ",count," neighbours, ",third," third scenes, ",replies_checked," personal responses")
	for b in extra: b.free()
	var passer = preload("res://scripts/npc.gd").new()
	for age in ["kid","young","adult","old"]:
		passer.age_group = age
		var previous := ""
		for i in 4:
			var c := {"a":passer,"b":n}
			stories.choose(c,"#"+age+"|angelus",g)
			t._check(c.a==n and c.topic in ["an_"+age,"an2_"+age,"an_calle"] and c.topic!=previous,"Bystander "+age)
			previous = c.topic
	passer.free()
	var friend = g.named.tiburcia
	g.phase = "selfshot"
	g.set_time(13.0)
	var square: Vector2 = g.world.plaza.spot(23.0,28.0)
	g.player.p = square+Vector2(3.0,4.0)
	g.player.sync()
	for actor in [friend,n]:
		p._put(actor,square+Vector2(1.0 if actor==friend else -1.0,0))
		actor.away = false
		actor.show()
		actor.state = "idle"
		actor.tick_bark(30.0)
		actor.h = -1.1 if actor==friend else 1.1
		actor.sync()
	await t._frames(25)
	p.stories.last[p._pair(friend,n)] = "an2_tiburcia"
	p.stories.recent = ["an3_tiburcia"]
	p.start_corrillo(friend,n)
	t._check(p.corrillo_with(n) and p._talks.back().b==n and p._talks.back().scripted.size()==4,"Tiburcia answers him and he has the last word")
	var meeting: Dictionary = p._talks.back()
	for turn in 4:
		friend.tick_bark(4.0)
		n.tick_bark(4.0)
		p._corro_tick(0.01 if turn==0 else p.CORRO_GAP)
	t._check(meeting.lines==Loc.t("cruce_an_tiburcia") and n.is_barking(),"All four lines spoken in order")
	if t.shots:
		var focus: Vector3 = (n.global_position+friend.global_position)*0.5+Vector3.UP*1.53
		await t._view_at(focus+Vector3(-1.4,1.3,5.9),focus,"angelus_tiburcia",38)
	p.interrupt(n)
	g.phase = "free"
	g.player.p = Vector2(7000,7000)
	g.weekday = 5
	g.set_time(2.0)
	f.restore(true)
	f.sync(true)
	f.tick(1.0)
	g._use_door(true,f.dentro)
	g.player.p = f.dentro.kueva_spots[6]+Vector2(-1.8,0.9)
	g.player.sync()
	await t._frames(32)
	t._check(f.on and f._down and not n.away and not p.out(n) and n.p.distance_to(f.angelus_spot())<0.2 and n.still,"Back at the bar downstairs, no dancing")
	if t.shots:
		var aim := Vector3(sin(n.h),0,cos(n.h))
		var centre: Vector3 = n.global_position + Vector3.UP*0.99
		await t._view_at(centre+aim.rotated(Vector3.UP,0.32)*3.65+Vector3.UP*0.35,centre,"angelus_kueva",42)
