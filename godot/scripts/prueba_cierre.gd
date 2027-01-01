extends RefCounted
## --cierre: the close, from the night after the square to the street given back. NEVER RUN yet.
## With `shots`: fin_calle, fin_vecina, fin_vecino, fin_suena, fin_llamada, fin_abre, fin_ojos, fin_suspiro, fin_titulo,
## fin_vuelo_0..4, fin_despues.

func skip(g) -> void:
	for i in 80:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

## one line on: what is on the bubble is read, and the next comes up
func line(g) -> void:
	if g.dlg==null: return
	g.dlg.cool = 0
	g.dlg.shown = 10000
	g.dialog_advance()

func until(t,cond: Callable,frames := 900) -> bool:
	for i in frames:
		if cond.call(): return true
		await t._frames(1)
	return cond.call()

## the whole scene, up to the flight: the pictures on the way when `pics`
func scene(t,g,c,pics: bool) -> void:
	await until(t,func(): return c.on and g.dlg!=null)
	t._check(c.on and g.cine_lock and g.clock_hold and g.cam_fixed!=null and not g.named["paca"].visible,
		"Out of your door the scene begins: your hands off, the clock held, the Paca of the town put away")
	if pics:
		await t._frames(12)
		await t._shot("fin_calle")
	t._check(String(g.dlg.lines[0])==Loc.t("fin_escena")[0],"It opens on your street, like the first day")
	line(g)
	for who in ["vecina","vecino"]:
		var ok: bool = await until(t,func(): return g.dlg!=null and c.folk.has(who))
		var said: String = String(g.dlg.lines[0]) if g.dlg!=null else ""
		var key := "fin_hola" if who=="vecina" else "fin_otra"
		t._check(c.outside.get(who,false),"The %s comes into the picture over its edge" % who)
		t._check(ok and said==String(Loc.t(key)[c._hour()]).replace("{nombre}",g.padron.player_name()) and said.contains(g.padron.player_name())
			and g.dlg.from==c.folk[who] and c.going.any(func(w): return w[0]==c.folk[who]),
			"The %s of the street greets you by your name and walks on (%s)" % [who,said])
		if pics:
			await t._frames(8)
			await t._shot("fin_"+who)
		line(g)
		await until(t,func(): return g.dlg!=null)
		line(g)
	var rang: bool = await until(t,func(): return g.phone_call!=null)
	t._check(rang and not g.phone_call.on and g.phone_call.npc=="paca" and c.folk.has("paca") and c.beat=="ring"
		and not g.cam.is_position_in_frustum(c.folk["paca"].global_position+Vector3(0,1.3,0)) and not c.going.any(func(w): return w[3]=="vecino"),
		"The phone rings: the Paca, who is already two steps away, out of the picture")
	if pics:
		await t._frames(10)
		await t._shot("fin_suena")
	line(g)                                        # («Suena el teléfono»)
	await t._frames(3)
	t._check(g.phone_call!=null and not g.phone_call.on,"It rings until you take it")
	Input.action_press("interact")
	await t._frames(2)
	Input.action_release("interact")
	var took: bool = await until(t,func(): return g.phone_call!=null and g.phone_call.on and g.dlg!=null,120)
	t._check(took and g.player.phone and String(g.dlg.lines[0])==Loc.t("fin_paca_tel")[0],"You take the call: «¿Ande andas?»")
	if pics:
		await t._frames(8)
		await t._shot("fin_llamada")
	line(g)
	await until(t,func(): return c.opening.is_empty() and c.seen==1,400)
	var paca = c.folk.get("paca")
	t._check(paca!=null and paca.visible and paca.phone and absf(angle_difference(paca.h,c._heading(c._spot(),c._spot()+c._along())))<0.05
		and is_equal_approx(g.cam.fov,44.0) and g.cam.is_position_in_frustum(paca.global_position+Vector3(0,1.3,0))
		and absf(angle_difference(g.player.h,paca.h))<0.3,
		"The picture opens: she is on her pavement of always with the phone at her ear, looking the other way")
	t._check(g.hud.dlg_name.text=="","What you see carries nobody's name")
	if pics:
		await t._frames(6)
		await t._shot("fin_abre")
	line(g)
	await t._frames(3)
	t._check(g.hud.dlg_name.text==g.named["paca"].shown_name(),"Her next line carries hers again")
	line(g)                                        # («Que necesito que me hagas un recao»: she hangs up)
	await until(t,func(): return c.beat=="after" and g.dlg!=null,120)
	t._check(g.phone_call==null and not g.player.phone and not paca.phone and paca._eyes_glad!=null and paca._eyes_glad.visible
		and not paca._eyes_open.visible and not paca._eyes_closed.visible,
		"She hangs up without looking at you, and her eyes go glad")
	if pics:
		await t._frames(20)
		await t._shot("fin_ojos")
	for i in 40:                                   # (glad, they do not blink)
		paca.idle_tick(0.2)
	t._check(paca._eyes_glad.visible and not paca._eyes_open.visible and not paca._eyes_closed.visible,"Glad eyes stay glad through the blinking")
	line(g)
	await until(t,func(): return c.sigh>=0.0,60)
	t._check(c.sigh>=0.0 and String(g.dlg.lines[g.dlg.i])==Loc.t("fin_paca_tel")[4],"You sigh")
	if pics:
		var at: float = c.sigh
		c.sigh = -1.0                              # (held for the picture)
		c._sigh(2.0)
		await t._frames(8)
		await t._shot("fin_suspiro")
		c.sigh = at
	line(g)
	await until(t,func(): return c.beat=="title" and g.dlg!=null,120)
	line(g)
	var flying: bool = await until(t,func(): return c.beat=="fly" and g.phase=="flyover",120)
	t._check(flying and is_instance_valid(c.roll) and c.shots.size()==5 and c.shot_i==0 and g.cam_fixed==null,
		"MATRITELLUS: the flight back begins, five shots")

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_cierre_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	if g.in_car!=null: g._exit_car()
	await t._frames(6)
	g.fondo_casa.ocio_quiet = true
	g.eventos.set_paused(true)
	g.rain_rolls = false
	var c = g.cierre
	var pics: bool = t.shots
	if OS.get_cmdline_user_args().has("--ojos5"):      # (the arches of the eyes of kind 5, alone: a picture before and after chara.gd's change)
		var look: Dictionary = {"shirt":0x7b5ea7,"skin":0xe9b58c,"hair":0x5a3a22,"eyes":5,"scale":1.0}
		var at: Vector2 = g.player.p+Vector2(3.0,0.0)
		var fig = load("res://scripts/feria_mazo.gd").guest(g,"prueba_ojo5",MapData.at(at,0.0),0.0,look)
		c._frame(MapData.at(at+Vector2(0.5,2.7),1.5),MapData.at(at,1.36),30.0)      # (the head is a metre across)
		g.cine_lock = true
		g.hud.play_ui.visible = false
		await t._frames(20)
		await t._shot("fin_ojo5")
		t._check(fig._eyes_open==null and fig._eyes_closed==null,"Eyes of kind 5 are arches, with no open or shut set")
		g.stats["cierre"] = "hecho"
		return
	# blinking as ever for whoever has no glad eyes (chara.gd set_blink)
	var plain = load("res://scripts/feria_mazo.gd").guest(g,"prueba_ojos",MapData.at(g.player.p+Vector2(30.0,0.0),0.0),0.0,{"shirt":0x7b5ea7,"skin":0xe9b58c,"hair":0x5a3a22,"scale":1.0})
	plain.set_blink(1.0)
	var shut: bool = plain._eyes_closed.visible and not plain._eyes_open.visible
	plain.set_blink(0.4)
	var half: bool = plain._eyes_open.visible and not plain._eyes_closed.visible and plain._eyes_open.scale.y<0.9
	plain.set_blink(0.0)
	t._check(shut and half and plain._eyes_open.visible and not plain._eyes_closed.visible and is_equal_approx(plain._eyes_open.scale.y,1.0) and plain._eyes_glad==null,
		"Without glad eyes a figure blinks exactly as before, and carries no third set")
	plain.glad_eyes(false)
	t._check(plain._eyes_glad==null,"Glad eyes taken off somebody who never had them make nothing")
	plain.glad_eyes(true)
	plain.set_blink(1.0)
	var stays: bool = plain._eyes_glad.visible and not plain._eyes_open.visible and not plain._eyes_closed.visible
	plain.glad_eyes(false)
	plain.set_blink(1.0)
	var again: bool = plain._eyes_closed.visible and not plain._eyes_open.visible and not plain._eyes_glad.visible
	plain.set_blink(0.0)
	t._check(stays and again and plain._eyes_open.visible,"Glad eyes do not blink; taken off, the figure blinks again")
	plain.queue_free()
	t._check(not c.available() and c.stage()=="" and not c.active() and c.visit().is_empty() and not c.done(),"No close before the square")
	g.stats.merge({"rosco":"done","descansemos":"done","cierre":"duerme"},true)
	if g.padron.player_name()=="": g.stats["nombre"] = "Ana María"
	var nm: String = g.padron.player_name()
	t._check(c.available() and c.active() and c.stage()=="duerme" and c.objective()==Loc.t("obj_sleep") and g._step_key().contains("|cierre|duerme"),
		"The square emptied: to bed")
	t._check(c.visit().size()==2 and c.visit()[1] is Vector2 and (c.visit()[1] as Vector2).distance_to(g.casa.door_out)<3.0,"The arrow leads to your door")
	# no name: what anybody would call you
	g.stats.erase("nombre")
	t._check(c._yours("Buenos días, {nombre}.")=="Buenos días, "+String(Loc.t("fin_sin_nombre"))+"." and not String(Loc.t("fin_sin_nombre")).contains("|"),
		"With no name in the Padrón the greeting says %s" % String(Loc.t("fin_sin_nombre")))
	g.stats["nombre"] = nm
	# the street does not know you yet
	var n = g.spawn_neighbour(g.player.p+Vector2(40,0),true)
	var hush := ["¡Ay, hermosa! Tiés cara de calcetín hervío."]
	g.near_npc = n
	var who: String = g.generic_name(n)
	t._check(not g.padron.street_knows() and g.padron.by_name(hush,who)==hush,"Before the close the street does not know your name")
	g.near_npc = null
	# out in the street with the night still to sleep: nothing
	await t._frames(30)
	t._check(not c.on and c.stage()=="duerme","Nothing at your door before you have slept")
	# to bed, in your own house
	g._use_door(true,g.casa)
	await t._frames(6)
	t._check(c.visit().size()==2 and c.visit()[1]==null,"Inside, no arrow: the bed is in sight")
	g.set_time(23.0)
	var day: int = g.day_n
	g._wake_up(true)
	await t._frames(6)
	t._check(c.stage()=="sal" and g.day_n==day+1 and absf(g.clock-8.0)<0.2 and c.objective()==Loc.t("fin_obj_sal") and not c.on,
		"You wake at eight with one thing to do: step out")
	var saved = g._load_slot(g.slot)
	t._check(saved is Dictionary and saved.get("stats",{}).get("cierre","")=="sal","The morning is saved, before the scene")
	g.set_time(9.5)
	var hour: float = g.clock
	g.set_rain(true)
	g._use_door(false,g.casa)
	await scene(t,g,c,pics)
	hour = g.clock                                 # (held since the scene began)
	# the flight and the credits
	var total: int = Loc.credits().size()
	var lines := PackedStringArray()
	for row in c.column.get_children():
		if row is Label:
			lines.append(row.text)
	t._check(lines.size() >= 2 and lines[1] == "LomoXGames", "The studio is on its own line below its role")
	if not Loc.QA_TESTERS.is_empty():
		var qa := lines.find("Testers · QA")
		t._check(qa >= 0 and qa + 1 < lines.size() and lines[qa + 1] == "\n".join(Loc.QA_TESTERS)
			and lines.count("Testers · QA") == 1, "Each tester appears on a separate line below the QA heading")
	t._check(c.column.get_child_count()>=total-2 and c.column.position.y>=c.column.get_parent().size.y and not g.paca_car.visible,"The menu's credits come up from under the screen")
	var title: bool = await until(t,func(): return g.hud.title_name.modulate.a>0.97,600)
	t._check(title,"The name comes in, painted, as the camera leaves your pavement")
	if pics: await t._shot("fin_titulo")
	var first: Vector3 = c.shots[0][0]
	t._check(first.distance_to(c._pair()[1])<0.01 and (c.shots[0][1] as Vector3).y>first.y+30.0,"The first shot rises from the last of the opening")
	for k in 5:
		var there: bool = await until(t,func(): return c.shot_i==k and c.shot_t>c.dwell*0.5,2400)
		t._check(there and g._fly_shots.size()==1 and g._fly_shots[0]==c.shots[k],"Shot %d of the flight back" % k)
		if pics: await t._shot("fin_vuelo_%d" % k)
		if k<4: c.shot_t = c.dwell-0.05               # (on to the next)
	t._check(g.hud.title_name.modulate.a<0.05,"The name is gone before the text reaches it")
	t._check(c.stage()=="sal" and g.clock_hold and is_equal_approx(g.clock,hour),"Nothing is saved inside, and the clock waits")
	# the text runs out: dark, and the street is yours
	c.column.position.y = -c.column.size.y-40.0
	var over: bool = await until(t,func(): return not c.on,600)
	await t._frames(40)
	var paca = g.named["paca"]
	t._check(over and c.done() and c.stage()=="hecho" and not c.active() and g.phase=="free" and not g.cine_lock and not g.clock_hold and g.cam_fixed==null
		and not is_instance_valid(c.roll) and c.folk.is_empty(),"The credits over: the story is whole and the street is yours")
	t._check(g.cam.fov>40.0 and g.player.p.distance_to(c._spot())<0.2 and absf(g.clock-hour)<0.1 and g.raining
		and paca.visible and paca.p.distance_to(c._spot())<3.0 and not paca.phone and g.paca_car.visible,
		"You are on your pavement at the hour you came out, the rain back, the Paca two steps away")
	var entry: Array = g.RegistroS.todas().filter(func(m): return m.id=="cierre")
	var story: Array = g.registro().de_tipo("historia")
	t._check(entry.size()==1 and g.registro().hecha(entry[0]) and story.back().id=="cierre",
		"The close is the last entry of the story in the register, and it is done (this test jumps to the end: %.0f %% of the story)" % [g.registro().progreso_historia()*100.0])
	if pics:
		await t._frames(30)
		await t._shot("fin_despues")
	# the street knows your name
	g.near_npc = n
	var named_now: Array = g.padron.by_name(hush,who)
	var pool: Array = g.whisper_pool(n)
	var hello: Array = c.greetings()
	t._check(g.padron.street_knows() and String(named_now[0]).contains(nm) and hello.size()==4 and hello.all(func(w): return String(w).contains(nm) and pool.has(w))
		and not pool.any(func(w): return String(w).contains("Eufrasia")),
		"From the close the street calls you by your name, mutters it and greets you aloud (%s)" % String(hello[0]))
	t._check(not g.whisper_pool(paca).any(func(w): return hello.has(w)),"A neighbour with a name does not greet like the street")
	g.near_npc = null
	# told again if it was cut short, and skipped by holding the button
	g.stats["cierre"] = "sal"
	g._use_door(true,g.casa)
	await t._frames(6)
	g._use_door(false,g.casa)
	await scene(t,g,c,false)
	await t._frames(20)
	t._check(c.held==0.0 and not c.closing,"The credits wait for the button")
	Input.action_press("interact")
	var held: bool = await until(t,func(): return c.closing,600)
	Input.action_release("interact")
	var out: bool = await until(t,func(): return not c.on,600)
	await t._frames(30)
	t._check(held and out and c.done() and g.phase=="free" and not is_instance_valid(c.roll),"Held a second, the credits are skipped")
	# left half way: a game loaded finds nothing of the scene standing
	g.stats["cierre"] = "sal"
	g._use_door(true,g.casa)
	await t._frames(6)
	g._use_door(false,g.casa)
	await until(t,func(): return c.on and g.dlg!=null)
	c.reset()
	g.dlg = null
	g.hud.dlg_slot.visible = false
	t._check(not c.on and not g.cine_lock and not g.clock_hold and g.cam_fixed==null and c.folk.is_empty() and g.named["paca"].visible,
		"Left half way, nothing of the scene is left standing")
	g.stats["cierre"] = "hecho"
