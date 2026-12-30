extends RefCounted
## --cierre_recao: the errand of the close (cierre_recao.gd), from the Paca's pavement to the kiosk and back, with a run that
## fails on the way. selftest.gd calls run(t,g) with the game in free roam.

func line(g) -> void:
	if g.dlg==null: return
	g.dlg["cool"] = 0.0
	g.dlg["shown"] = 9999.0
	g.dialog_advance()

func through(t,g,frames := 60) -> void:
	for i in frames:
		if g.dlg==null: return
		line(g)
		await t._frames(2)

func until(t,cond: Callable,frames := 900) -> bool:
	for i in frames:
		if cond.call(): return true
		await t._frames(1)
	return cond.call()

## a picture of two who stand at a and b, from one side of them
func pair(t,g,a: Vector2,b: Vector2,name: String,side := 1.0,back := 3.4) -> void:
	if not t.shots: return
	if g.phone_call!=null: g._hang_up()
	var mid: Vector2 = (a+b)*0.5
	var across: Vector2 = (b-a).normalized().orthogonal()*side
	g.cam_fixed = [MapData.at(mid+across*back,1.7),MapData.at(mid,1.15)]
	await t._frames(20)
	await t._shot(name)
	g.cam_fixed = null

func run(t,g) -> void:
	var c = g.cierre
	var r = c.recao
	t._check(not r.available() and r.stage()=="" and r.visit().is_empty() and not r.gate(),"No errand before the close")
	g._dev_side("cierre")                          # (the whole chain behind you, as in a game that got here)
	await t._frames(20)
	g.stats["cierre"] = "hecho"
	if g.phone_call!=null: g._hang_up()
	g.stats.erase("fin_recao")
	if g.padron.player_name()=="": g.stats["nombre"] = "Ana María"
	var paca = g.named["paca"]
	var loli = g.named["loli"]
	paca.p = g._home_pavement+Vector2(2.0,0.0)
	paca.visible = true
	paca.sync()
	g._show_step()
	await t._frames(40)
	var why := [r.active(),r.stage(),c.guides(),r.objective()==Loc.t("obj_paca"),r.visit()[2]==paca,paca in g.marcas.givers(),g.target,paca.p,g.phase,g.fondo_casa.leaf(),g.side]
	t._check(r.active() and r.stage()=="paca" and c.guides() and r.objective()==Loc.t("obj_paca") and r.visit()[2]==paca and paca in g.marcas.givers()
		and g.target!=null and (g.target as Vector2).distance_to(paca.p)<1.0,
		"With the credits over the Paca has an errand: the objective of the first day, and the arrow on her %s" % str(why))
	g.player.p = paca.p-c._along()*1.6
	g.player.h = c._heading(g.player.p,paca.p)
	g.player.sync()
	await pair(t,g,g.player.p,paca.p,"fin_recao_paca",1.0 if c._out().dot((paca.p-g.player.p).orthogonal())>0.0 else -1.0)
	var story: float = g.registro().progreso_historia()
	t._check(c.done() and not c.active(),"The close is done: the errand is no part of the story")
	# she sends you
	t._check(c.talk(paca) and g.dlg!=null and String(g.dlg.lines[0])==Loc.t("fin_paca")[0],"She puts her phone away first")
	await through(t,g)
	t._check(g._ask!=null and g._ask.options.size()==2,"Paca asks for her garage back")
	if t.shots: await t._shot("fin_recao_garaje")
	if g._ask!=null: g._ask_pick(1)
	t._check(g.dlg!=null and g.dlg.lines[0]==Loc.t("gp_last")[4],"The rent joke")
	await through(t,g)
	t._check(r.stage()=="loli" and r.objective()==Loc.t("obj_coop") and loli in g.marcas.givers() and not r.gate(),"To the co-op: the Loli has the arrow")
	t._check(r.visit().size()==4 and r.visit()[2]==loli and g.target!=null and (g.target as Vector2).distance_to(loli.p)<1.0,
		"And the map leads you to her from your street, far as she is (%s, seen %s)" % [str(g.target),str(loli.visible)])
	var saved = g._load_slot(g.slot)
	t._check(saved is Dictionary and saved.get("stats",{}).get("fin_recao","")=="loli","Saved on the way")
	t._check(c.talk(paca) and String(g.dlg.lines[0])==Loc.t("fin_paca_espera")[0],"Talked to again, the Paca hurries you")
	await through(t,g)
	# the Loli, whatever the day and the hour
	g.set_time(22.5)
	await t._frames(60)
	t._check(g.paseos._wanted(loli),"The Loli is kept at the gate though the co-op is shut %s" % str([loli in g.marcas._list,loli in g.marcas.givers(),r.givers(true),g.phase]))
	g.player.p = loli.p+(g.places["coop_yard"]["p"]-loli.p).normalized().orthogonal()*1.5
	g.player.h = c._heading(g.player.p,loli.p)
	g.player.sync()
	t._check(c.talk(loli) and String(g.dlg.lines[1]).contains("albarán"),"The Loli has you sign with your name")
	line(g)
	await t._frames(30)
	await pair(t,g,g.player.p,loli.p,"fin_recao_loli",-1.0)
	await through(t,g)
	await t._frames(4)
	t._check(r.stage()=="carga" and r.gate() and g.world.coop.gate_open and r.visit()[3]==true and g._raw_beacon,
		"The gate opens and the column of light is on the pallet %s" % str([r.stage(),r.gate(),g.world.coop.gate_open,r.visit(),g._raw_beacon,g.target]))
	if t.shots:
		var yard0: Vector2 = g.places["coop_yard"]["p"]
		g.cam_fixed = [MapData.at(loli.p+(loli.p-yard0).normalized()*4.0,3.0),MapData.at(yard0,0.8)]
		await t._frames(20)
		await t._shot("fin_recao_carga")
		g.cam_fixed = null
	# the run: one that runs out of time, and then the good one
	var money: int = g.money
	g._enter_car(g.paca_car)
	var yard: Dictionary = g.places["coop_yard"]
	g.paca_car.place(yard["p"],atan2(-yard["u"].x,-yard["u"].y))
	var loaded: bool = await until(t,func(): return r.stage()=="reparto",600)
	t._check(loaded and g.bottles==6 and g.hud.timer_slot.visible and absf(r.left-r.TIME)<2.0 and r.objective()==Loc.t("obj_kiosk"),"Six bottles up and the clock running")
	if t.shots:
		g.set_time(11.0)
		await t._frames(40)
		await t._shot("fin_recao_reparto")
	saved = g._load_slot(g.slot)
	g._save(g.save_si)
	saved = g._load_slot(g.slot)
	t._check(saved.get("stats",{}).get("fin_recao","")=="carga","A run is not saved half way")
	g._crash(g.in_car,9.0)
	t._check(g.bottles==5,"A knock, a bottle less")
	g.paca_car.repair()
	r.left = 0.3
	var late: bool = await until(t,func(): return g.phase=="failed",300)
	t._check(late and r.failed and g.diario.front!=null,"Out of time: the newspaper of the first day")
	if t.shots:
		await t._frames(40)
		await t._shot("fin_recao_fallo")
	g.diario.close()
	var again: bool = await until(t,func(): return r.stage()=="reparto" and not r.failed and g.bottles==6,300)
	t._check(again and g.phase=="free" and g.in_car==g.paca_car and g.in_car.p.distance_to(yard["p"])<3.0 and absf(r.left-r.TIME)<3.0,
		"Shut, you are back at the pallet with six bottles and the whole clock")
	g._crash(g.in_car,9.0)
	g.paca_car.repair()
	var kiosk: Vector2 = g.places["kiosk"]["p"]
	g.set_time(12.5)                               # (the Eusebio at his bar)
	await t._frames(90)
	g.paca_car.place(kiosk+Vector2(3.0,0.0),0.0)
	var there: bool = await until(t,func(): return r.stage()=="paca_fin",600)
	var eus = g.named["eusebio"]
	t._check(there and g.money==money+r.PAY+5*r.EACH and g.bottles==0 and not g.hud.timer_slot.visible
		and g.dlg!=null and String(g.dlg.lines[0])==Loc.t("fin_eusebio")[0],"At the kiosk: 50 € and 5 € a bottle, and the Eusebio signs off %s" % str([there,g.money-money,g.bottles,g.hud.timer_slot.visible,g.dlg!=null,eus.visible,eus.away,eus.p.distance_to(kiosk),g.clock]))
	if t.shots:
		await t._frames(40)
		await t._shot("fin_recao_entrega")
	await through(t,g)
	g._exit_car()
	await t._frames(6)
	g.player.p = g._home_pavement                 # (back at your door, where she is)
	g.player.sync()
	paca.p = g._home_pavement+c._along()*2.3
	paca.h = c._heading(paca.p,g.player.p)
	paca.visible = true
	paca.sync()
	await t._frames(6)
	t._check(not r.gate() and r.objective()==Loc.t("obj_paca") and (paca in g.marcas.givers()),"Back to the Paca")
	paca.visible = false                           # (as the game leaves whoever is far away)
	t._check(r.visit().size()==4 and r.visit()[2]==paca,"And the way back to her is marked though she is out of sight")
	paca.visible = true
	# back to her: the glad eyes, and it is soon over
	t._check(c.talk(paca) and String(g.dlg.lines[0])==Loc.t("fin_paca_fin")[0],"The Paca has the last word")
	line(g)
	await t._frames(2)
	line(g)
	await t._frames(3)
	t._check(g.dlg!=null and String(g.dlg.lines[0])==Loc.t("fin_paca_fin")[2] and paca._eyes_glad!=null and paca._eyes_glad.visible,"Her eyes go glad")
	if t.shots:
		if g.phone_call!=null: g._hang_up()
		var to_you: Vector2 = (g.player.p-paca.p).normalized()
		g.cam_fixed = [MapData.at(paca.p+to_you*1.5+c._out()*0.55,1.4),MapData.at(paca.p,1.28)]
		g.hud.toast("")
		await t._frames(80)
		await t._shot("fin_recao_ojos")
		g.cam_fixed = null
	line(g)
	await t._frames(3)
	t._check(r.done() and not r.active() and not paca._eyes_glad.visible and paca._eyes_open.visible and r.visit().is_empty() and not c.guides()
		and g.money==money+r.PAY+5*r.EACH and is_equal_approx(g.registro().progreso_historia(),story),"And it is soon over: the errand done, paid the once, the story where it was")
	t._check(((g.stats.get("chismes",[]) as Array).any(func(e): return String(e["id"])=="cierre") or (g.stats.get("chismes_pool",[]) as Array).has("cierre")) and g.chismes.whispers().has(Loc.t("murmullo_cierre"))
		and Loc.t("murmullo_cierre")!="murmullo_cierre" and (g.chismes.said("cierre",paca) as Array).size()==2,
		"And the town talks of it: the errand's gossip is queued, and its murmur behind your back («%s»)" % Loc.t("murmullo_cierre"))
	t._check(not c.talk(paca),"After it the Paca talks as she always does")
	# a game loaded in the middle of a run is back at the pallet
	g.stats["fin_recao"] = "carga"
	r.running = true
	g.bottles = 4
	t._check(r.stage()=="reparto","(a run going)")
	r.reset()
	t._check(r.stage()=="carga" and g.bottles==0,"Loaded half way through a run, you are at the pallet again")
	g.stats["fin_recao"] = "done"
	await muebles(t,g)

## part B: a piece of the Eufrasia's each morning at your door (cierre_muebles.gd)
func muebles(t,g) -> void:
	var c = g.cierre
	var v = c.vuelven
	for k in ["fin_muebles","fin_mueble_fuera","fin_mueble_leida"]: g.stats.erase(k)
	g.stats["fin_mueble_dia"] = int(g.day_n)
	await t._frames(4)
	t._check(v.out()=="" and v.piece==null and c.here()=="" and v.count()==0,"Nothing at your door the day of the close")
	g._use_door(true,g.casa)
	await t._frames(6)
	g.set_time(23.0)
	g._wake_up(true)
	await t._frames(6)
	t._check(v.out()=="lampara" and is_instance_valid(v.piece) and v.shown=="lampara","The next morning the lamp is at your door")
	var saved = g._load_slot(g.slot)
	t._check(saved is Dictionary and saved.get("stats",{}).get("fin_mueble_fuera","")=="lampara","And the morning's save has it")
	g._use_door(false,g.casa)
	await t._frames(6)
	var at := Vector2(v.piece.position.x,v.piece.position.z)
	t._check(at.distance_to(c._door())<2.2 and MapData.room_at(at)<0.8,"It stands by your door, against your own front (%.2f m from it, %.2f m of room)" % [at.distance_to(c._door()),MapData.room_at(at)])
	g.player.p = at+c._out()*1.0
	g.player.sync()
	await t._frames(4)
	t._check(c.here()=="nota" and c.prompt()==Loc.t("fin_mueble_leer"),"Near it: «Leer la nota»")
	if t.shots:
		if g.phone_call!=null: g._hang_up()
		g.player.p = at-c._along()*0.95+c._out()*0.35
		g.player.h = c._heading(g.player.p,at)
		g.player.sync()
		g.cam_fixed = [MapData.at(at+c._out()*2.7+c._along()*0.6,1.25),MapData.at(at,0.55)]
		await t._frames(20)
		await t._shot("fin_mueble")
		g.cam_fixed = null
	c.interact()
	t._check(g.dlg!=null and String(g.dlg.lines[0])==Loc.t("fin_nota_lampara") and g.dlg.get("from")==null
		and g.hud.dlg_name.text==g.named["anselmo"].shown_name(),"The note: don Anselmo's line, under his name, with nobody there")
	await through(t,g)
	await t._frames(3)
	t._check(c.here()=="meter" and c.prompt()==Loc.t("fin_mueble_meter"),"Read, it can be taken in")
	var had: int = g.muebles.owned("lampara_eufrasia")
	c.interact()
	await t._frames(4)
	t._check(v.count()==1 and v.out()=="" and v.piece==null and c.here()=="" and g.muebles.owned("lampara_eufrasia")==had+1,
		"Taken in: it is in the trastero and the door is clear")
	saved = g._load_slot(g.slot)
	t._check(saved.get("stats",{}).get("fin_muebles",0)==1,"Saved")
	await t._frames(20)
	t._check(v.out()=="","No other the same day")
	# the next one does not come while you look at the door
	g.stats["fin_mueble_dia"] = int(g.day_n)-1
	await t._frames(6)
	t._check(v.out()=="","Nor while you stand at your door")
	for i in range(1,v.PIECES.size()):
		g._use_door(true,g.casa)
		g.stats["fin_mueble_dia"] = int(g.day_n)-1
		await t._frames(6)
		var id: String = v.PIECES[i][0]
		t._check(v.out()==id and v.shown==id and Loc.t("fin_nota_"+id) is String,"Then the %s, of %s" % [id,v.PIECES[i][1]])
		g._use_door(false,g.casa)
		await t._frames(4)
		if t.shots and id in ["sillon","espejo"]:
			var here := Vector2(v.piece.position.x,v.piece.position.z)
			g.player.p = here-c._along()*1.1+c._out()*0.35
			g.player.h = c._heading(g.player.p,here)
			g.player.sync()
			g.cam_fixed = [MapData.at(here+c._out()*2.9+c._along()*0.6,1.3),MapData.at(here,0.7)]
			await t._frames(20)
			await t._shot("fin_mueble_"+id)
			g.cam_fixed = null
		g.stats["fin_mueble_leida"] = true
		v._take()
		await t._frames(3)
	t._check(v.done() and v.out()=="" and v.PIECES.all(func(p): return g.muebles.owned(p[0]+"_eufrasia")>=1),"The six are in the house")
	g._use_door(true,g.casa)
	g.stats["fin_mueble_dia"] = int(g.day_n)-1
	await t._frames(6)
	t._check(v.out()=="" and v.piece==null,"And nothing more comes")
