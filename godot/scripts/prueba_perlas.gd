extends RefCounted
## --perlas: the epilogue (epilogo.gd): the sign on the back wall, the scene, the last picture, the morning after and
## the two pigs. selftest.gd calls run(t,g) with the game in free roam. (The house's own test is Pretil's: lote=epilogo.)

func line(g) -> void:
	if g.dlg==null: return
	g.dlg["cool"] = 0.0
	g.dlg["shown"] = 9999.0
	g.dialog_advance()

func until(t,cond: Callable,frames := 900) -> bool:
	for i in frames:
		if cond.call(): return true
		await t._frames(1)
	return cond.call()

func run(t,g) -> void:
	var e = g.epilogo
	var c = g.casa
	g._dev_side("cierre")                          # (the whole chain behind you, as in a game that got here)
	await t._frames(20)
	if g.phone_call!=null: g._hang_up()
	g.stats.erase("epilogo")
	g.stats["cierre"] = "sal"
	t._check(not e.available() and e.log_tail()=="" and e.stage()==0,"Nothing of it in the house as inherited")
	g.fondo_casa.data().merge({"st":"propia","debe":0,"estado":5,"obra":-1},true)
	g.fondo_casa._apply()
	g._use_door(true,c)
	await t._frames(8)
	t._check(int(c.state)==5 and c.epilogo==0 and c.senal_spot!=Vector2.ZERO,"The upper floor, and the loose bricks on the back wall")
	g.player.p = c.senal_spot+Vector2(1.3,0.3)       # (beside the bed's head, up against the back wall)
	g.player.sync()
	await t._frames(4)
	t._check(e.here()=="nota" and e.prompt()==Loc.t("ep_p_nota") and not e.available(),"Before the close: the builders' note, and no more")
	e.interact()
	t._check(g.dlg!=null and String(g.dlg.lines[0])==Loc.t("ep_nota"),"«No tocar...»")
	line(g)
	await t._frames(4)
	g.stats["cierre"] = "hecho"
	t._check(e.available() and e.here()=="quitar" and e.prompt()==Loc.t("ep_p_quitar") and e.log_tail()==Loc.t("ep_log_hueco")
		and String(g.fondo_casa.agenda()[1]).ends_with(Loc.t("ep_log_hueco")),
		"With the close seen the bricks come out, and the Agenda says the wall sounds hollow")
	if t.shots: await t._shot("ep_senal")
	g.player.p = c.senal_spot+Vector2(0.0,-2.3)      # (at the foot of the bed)
	t._check(e.here()=="","At the foot of the bed the button is the bed's")
	g.player.p = c.senal_spot+Vector2(-1.2,0.3)
	t._check(e.here()=="quitar","And from the other side of its head, the bricks again")
	# the scene
	var hour: float = g.clock
	var money: int = g.money
	var stood: Vector2 = g.player.p
	e._begin()
	var open: bool = await until(t,func(): return e.row==0 and g.dlg!=null,300)
	t._check(open and e.stage()==1 and c.epilogo==1 and not g.player.visible and e.pigs.has("chris") and e.pigs["chris"]["node"].tiene_billete()
		and g.player.p.distance_to(c.senal_spot)<0.05,"The bricks are out: the hole, and a pig at its far end with half a note in its mouth %s" % str([open,e.stage(),c.epilogo,g.cam.near,e.pigs.keys(),e.pigs["chris"]["node"].tiene_billete() if e.pigs.has("chris") else null,g.player.p.distance_to(c.senal_spot),e.row,g.dlg!=null]))
	var total: int = e.rows.size()
	t._check(total==34 or total==35,"The scene has its %d lines (35 with something moved from before the sign)" % total)
	var pics := {"hueco":false,"gorrino":false,"entra":false,"paca":false,"edmundo":false,"trio":false,"pared":false}
	var saw := {"paca":false,"edmundo":false,"suelta":false,"debe":false}
	for guard in 80:
		if not e.on or is_instance_valid(e.card) or e.row>=total: break
		var r: Array = e.rows[e.row]
		await t._frames(50 if r[3] in ["paca","edmundo","sale","asoma"] else 14)
		if t.shots and pics.has(r[2]) and not pics[r[2]]:
			pics[r[2]] = true
			if r[2] in ["paca","edmundo","trio","pared"]:      # (as whoever reads at their own pace sees it: they have got there)
				await until(t,func(): return e.going.is_empty(),500)
				await t._frames(6)
			await t._shot("ep_"+String(r[2]))
		if r[3]=="paca": saw["paca"] = e.folk.has("paca") and e.folk["paca"].visible
		if r[3]=="edmundo": saw["edmundo"] = e.folk.has("edmundo")
		if r[3]=="suelta": saw["suelta"] = not e.pigs["chris"]["node"].tiene_billete()
		if String(r[1])==Loc.t("ep_edm_nada") or String(r[1]).begins_with(String(Loc.t("ep_edm_debe")).get_slice("{",0)): saw["debe"] = true
		var was: int = e.row
		line(g)
		await until(t,func(): return e.row!=was or not e.on or is_instance_valid(e.card),200)
	t._check(saw["paca"] and saw["edmundo"] and saw["suelta"] and saw["debe"],"The Paca comes in, Edmundo behind her, the pig lets the half note go, and Edmundo says what you owe: %s" % str(saw))
	var card: bool = await until(t,func(): return is_instance_valid(e.card) and e.dark<0.02,400)
	t._check(card and e.card.get_child_count()>=4 and e.mascot!=null,"The last picture: «Creado por», the logo, the mascot and its name")
	if t.shots:
		await t._frames(20)
		await t._shot("ep_rotulo")
	var frame0: Rect2 = e.mascot.region if e.mascot!=null else Rect2()
	await t._frames(40)
	t._check(e.mascot!=null and e.mascot.region!=frame0,"The mascot moves")
	e.card_t = 9.5
	var back: bool = await until(t,func(): return not e.on and e.dark<0.02,600)
	t._check(back and e.stage()==1 and not g.cine_lock and g.player.visible and g.player.p.distance_to(stood)<0.05 and e.folk.is_empty() and absf(g.clock-hour)<0.05 and g.money==money
		and g.muebles.owned("billete_enmarcado")==1,"Back to you, in your room, at the hour it was, with the half note framed in the store room and not a euro more")
	t._check(((g.stats.get("chismes",[]) as Array).any(func(x): return String(x["id"])=="epilogo") or (g.stats.get("chismes_pool",[]) as Array).has("epilogo"))
		and Loc.t("chisme_epilogo") is Array and (Loc.t("chisme_epilogo") as Array).size()==2,"And the town has something to say of it: the epilogue's gossip is queued")
	var saved = g._load_slot(g.slot)
	t._check(saved is Dictionary and int(saved.get("stats",{}).get("epilogo",0))==1,"Saved there")
	t._check(e.here()=="" and e.log_tail()==Loc.t("ep_log_hecho") and String(g.fondo_casa.agenda()[1]).ends_with(Loc.t("ep_log_hecho")),"The sign asks nothing more; the Agenda: with its patio and its pigs")
	if t.shots:
		if g.phone_call!=null: g._hang_up()
		await t._frames(6)
		await t._shot("ep_despues")
	# the game loaded again that same day: the hole open, the pig behind it, no way out yet
	g.stats = {}
	g.casa.set_epilogo(0)
	g._continue(g.slot)
	await t._frames(30)
	c = g.casa
	e = g.epilogo
	if g.in_car!=null:                             # (a loaded game begins in the van, at your door)
		g._exit_car()
		await t._frames(4)
	if not e._home():
		g._use_door(true,c)
		await t._frames(12)
	t._check(e.stage()==1 and c.epilogo==1 and int(c.state)==5 and not e.on and g.muebles.owned("billete_enmarcado")==1 and e._home() and e.pigs.has("chris")
		and not e.pigs["chris"]["node"].tiene_billete(),
		"Loaded again that day: the hole open and the pig behind it, with no note %s" % str([e.stage(),c.epilogo,c.state,e._home(),e.pigs.keys()]))
	# the morning after
	await t._frames(10)
	t._check(e.stage()==1 and c.patio_door==Vector2.ZERO,"No way out the same day")
	g.set_time(23.0)
	g._wake_up(true)
	await t._frames(10)
	t._check(e.stage()==2 and c.epilogo==2 and c.patio_door!=Vector2.ZERO,"The morning after: the way out, the patio and the sty")
	await t._frames(10)
	t._check(e.pigs.size()==2 and e.pigs.values().all(func(p): return (c.gorrinos_area as Rect2).grow(0.05).has_point(c.INSIDE+p["at"])),"The two of them are in their sty")
	# a hello, and something to eat
	for k in ["ep_hola","ep_come"]: g.stats.erase(k)
	var inv: Dictionary = g.stats.get("inv",{})
	for id in e.FOOD+e.HAM: inv.erase(id)
	g.stats["inv"] = inv
	g.saffron = 0
	var chris: Dictionary = e.pigs["chris"]
	g.player.p = c.INSIDE+chris["at"]+Vector2(0.0,-0.9)
	g.player.sync()
	await t._frames(3)
	var trust: int = g.folk.trust("chris")
	t._check(e.here()=="hola:chris" and e.prompt()==Loc.t("ep_p_hola") % "Chris P. Beacon","By him: «Saludar a Chris P. Beacon» %s" % str([e.here(),e.prompt(),e._home(),e.on,g.dlg!=null,e._local(g.player.p),chris["at"],e.pigs["chris"]["at"],e.pigs["bamboleos"]["at"],g.stats.get("ep_hola"),g.day_n,e.stage()]))
	if t.shots:
		if g.phone_call!=null: g._hang_up()
		g.cam_fixed = [c.global_transform*Vector3(1.3,2.0,9.9),c.global_transform*Vector3(-1.5,0.3,8.3)]      # (from the patio, over the low wall)
		await t._frames(12)
		await t._shot("ep_gorrinos")
	e.interact()
	t._check(g.folk.trust("chris")==trust+5 and e.here()=="hola:chris" and g.folk_name("chris")=="Chris P. Beacon","His hello: +5, once a day")
	e.interact()
	t._check(g.folk.trust("chris")==trust+5,"A second hello counts for nothing; with nothing to eat on you, you are told so")
	g.inventario.add_item("kebab",1)
	g.saffron = 2
	t._check(e.here()=="come:chris" and e.prompt()==Loc.t("ep_p_comer") % "Chris P. Beacon" and e._food()=="kebab","With food on you: «Echarle de comer», and the saffron is kept for last")
	e.interact()
	t._check(g.folk.trust("chris")==trust+10 and int(g.stats.get("inv",{}).get("kebab",0))==0 and g.saffron==2 and e.here()=="hola:chris","He eats it: +5, once a day")
	chris = e.pigs["bamboleos"]
	var off: Vector2 = (chris["at"] as Vector2)-(e.pigs["chris"]["at"] as Vector2)      # (on his far side from the other one)
	g.player.p = c.INSIDE+chris["at"]+(off.normalized() if off.length()>0.01 else Vector2(0.0,-1.0))*0.9
	g.stats["ep_hola"] = {"bamboleos":int(g.day_n)}
	t._check(e.here()=="come:bamboleos" and e._food()=="azafran","With nothing but saffron, saffron it is %s" % str([e.here(),e._food(),g.stats.get("inv",{}),g.saffron,e._local(g.player.p),chris["at"],e.pigs["chris"]["at"]]))
	e.interact()
	t._check(g.saffron==1,"Pearls before swine: he eats it like anything else")
	g.folk.add("bamboleos",80)
	e.interact()
	t._check(int(e.pigs["bamboleos"]["node"].lustre)==3,"With trust they put on lustre")
	if t.shots:
		if g.phone_call!=null: g._hang_up()
		await t._frames(30)
		await t._shot("ep_lustre")
		g.cam_fixed = null
	# the Paca, afterwards
	var paca = g.named["paca"]
	t._check(e.talk(paca) and g.dlg!=null,"The Paca has a word about them, once a day")
	line(g)
	await t._frames(3)
	t._check(not e.talk(paca),"And then she talks as she always does")
	# and the game loaded again with the patio built: the two of them, as fat as they were, fed for today
	var fat: int = g.folk.trust("bamboleos")
	t._check(g._save(g.save_si),"Saved to the disk")
	g.stats = {}
	g.casa.set_epilogo(0)
	g._continue(g.slot)
	await t._frames(30)
	c = g.casa
	e = g.epilogo
	if g.in_car!=null:
		g._exit_car()
		await t._frames(4)
	if not e._home():
		g._use_door(true,c)
		await t._frames(12)
	t._check(e.stage()==2 and c.epilogo==2 and c.patio_door!=Vector2.ZERO and g.folk.trust("bamboleos")==fat and e._home() and e.pigs.size()==2
		and int((g.stats.get("ep_come",{}) as Dictionary).get("bamboleos",-1))==int(g.day_n),
		"Loaded again with the patio built: the two pigs, their trust and what they ate today %s" % str([e.stage(),c.epilogo,c.patio_door,g.folk.trust("bamboleos"),fat,e._home(),e.pigs.keys(),g.stats.get("ep_come",{})]))
	if e.pigs.has("bamboleos"):
		t._check(int(e.pigs["bamboleos"]["node"].lustre)==3,"And as glossy as he was")
