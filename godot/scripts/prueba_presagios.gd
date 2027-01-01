extends RefCounted

func run(t,g) -> bool:
	var j = g.juani
	var n = j.n
	var signs = j.presagios
	g.phase = "free"
	g.clock_hold = true
	g.chavisca = false
	g.paseos.on = true
	g.dev_blind = true
	g.side = null
	g.dlg = null
	g._ask = null
	g.talk_npc = null
	g.phone_call = null
	g.stats.ju_done = true
	g.player.hide()
	g.hud.play_ui.hide()
	g.set_rain(false,1e9)
	t.shots = OS.get_cmdline_user_args().has("--window")
	# Both encounter orders, including workers whose walking model only exists off shift.
	var people: Array = g.gacha.FIGURES.filter(func(id): return id not in g.gacha.DOGS)
	people.append_array(["chino","pescadera","copista","dronero","faenas","madre_alcalde","repartidor","comentarista"])
	var neighbour = preload("res://scripts/npc.gd").new()
	var missing := []
	var stories = g.paseos.stories
	for id in people:
		if id==n.id: continue
		neighbour.id = id
		var key: String = g.paseos._pair(n,neighbour)
		var prev := ""
		for swap in [true,false]:
			var c := {"a":n if swap else neighbour,"b":neighbour if swap else n}
			stories.choose(c,key,g)
			var personal: bool = c.topic in stories.PAIRS.get(key,[]).slice(1) if stories.PAIRS.has(key) else (
				c.topic in ["an_juani","an2_juani","an3_juani","gc_juani","ju_"+id])
			if not personal or c.scripted.size()!=4 or c.scripted.has("") or (stories.PAIRS.has(key) and prev==c.topic):
				missing.append(id)
			prev = c.topic
	t._check(missing.is_empty(),"Juani has a personal scene with %d people in either order. Missing %s"%[people.size()-1,missing])
	neighbour.id = ""
	for age in ["kid","young","adult","old"]:
		neighbour.age_group = age
		var a := {"a":neighbour,"b":n}
		var b := {"a":n,"b":neighbour}
		stories.choose(a,"#test|juani",g)
		stories.choose(b,"#test|juani",g)
		t._check(a.a==n and b.a==n and a.scripted!=b.scripted,"Juani alternates with passing "+age)
	neighbour.free()
	for value in [true,false]:
		g.stats.ju_cree = value
		signs.reset()
		signs.chat("juani_despues","plaza")
		var remembered: Array = signs.chat("juani_despues","plaza")
		t._check(remembered in Loc.t("ju_cuenta_cree" if value else "ju_cuenta_cuentos"),"Juani remembers belief: "+str(value))
	var lang := Loc.code()
	for code in ["es","en"]:
		Loc.lang = code
		for place in ["caridad","plaza","camara","noche"]:
			var words: Array = Loc.t("ju_mira_"+place)
			var tales: Array = Loc.t("ju_cuenta_"+place)
			t._check(words.size()==tales.size() and tales.size()>=3,"Every "+place+" murmur has a follow-up in "+code)
	Loc.lang = lang
	for row in [[2,11.0,"cementerio",2,"rezo"],[1,18.75,"caridad",1,"cruz"],[1,21.6,"caridad",0,"susto"],[5,19.0,"plaza",0,"escucha"]]:
		g.phase = "free"
		g.day_n = row[0]
		g.weekday = row[0]
		g.set_time(row[1])
		j.restore()
		n.state = "idle"
		n.show()
		j._wait = 99
		j._bark_t = 99
		var dir := Vector2(0.42,0.91).normalized()
		if row[2]=="caridad": dir = Vector2(-0.49,0.87).normalized()
		g.player.p = n.p + dir*4.0
		g.player.sync()
		await t._frames(28)
		n.h = atan2(dir.x,dir.y)
		n.sync()
		n.tick_bark(30.0)
		signs._murmur = row[3]
		signs._turns["ju_mira_"+row[2]] = 0
		signs._turns.ju_mira_noche = 1
		j._bark_t = 0.0
		j._mutter(0.5)
		t._check(j.venue==row[2] and n.is_barking() and signs.action==row[4],"On site: "+row[2]+" / "+row[4])
		var line: String = signs._line
		if line=="":
			print("Juani ",j.venue," visible ",n.is_visible_in_tree()," state ",n.state," ready ",signs.ready()," keeper ",g.eventos.keeper_at(n.id)," pos ",n.p," home ",n.home," idle ",n.still," from player ",n.p.distance_to(g.player.p)," sleep ",n.away," phone ",n.phone," guard ",n.guard," hand ",n.hand_at," talking ",g.paseos.corrillo_with(n)," travel ",g.paseos.horarios.walking(n))
			continue
		await t._frames(12)
		t._check(signs.action==row[4] and n.is_barking(),"Ambient animation survives the town tick: "+row[4])
		g.phase = "selfshot"
		n.anim(false,0.0,0.0)
		signs._time = {"susto":0.69,"cruz":2.60}.get(row[4],1.45)
		signs.pose()
		n.sync()
		if row[4]=="rezo":
			t._check(is_instance_valid(signs._beads) and signs._beads.visible,"She holds the rosary")
		if t.shots:
			var center: Vector3 = n.global_position+Vector3.UP*1.41
			var from := center + Vector3(dir.x,0.1,dir.y)*4.65
			await t._view_at(from,center,"juani_"+row[4],41.0)
		g.phase = "free"
		g._interrupt_neighbour(n)
		t._check(signs.action=="" and not n.is_barking() and (not is_instance_valid(signs._beads) or not signs._beads.visible) and n.neck.transform==Transform3D.IDENTITY,"No prop or pose left after interrupting "+row[4])
		if row[2]!="cementerio":
			var place: String = "noche" if row[4]=="susto" else row[2]
			var index: int = Loc.t("ju_mira_"+place).find(line)
			g._chat(n,{})
			t._check(index>=0 and g.dlg!=null and g.dlg.lines==Loc.t("ju_cuenta_"+place)[index],"Speaking after a murmur follows up on that exact sighting")
			await t._skip_dialog(false)
	return true
