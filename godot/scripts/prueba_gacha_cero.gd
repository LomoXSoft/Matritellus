extends RefCounted
## Run at the end of --gacha, with the Tele Dürum machine and an isolated slot.
const Store = preload("res://scripts/guardado_seguro.gd")

func _dismiss(g) -> void:
	if g.dlg!=null:
		g.dlg.cool = 0.0
		g.dlg.shown = 1000.0
		g.dialog_advance()

func _until(t, state: String) -> bool:
	for frame in 150:
		if t.g.gacha.stage==state: return true
		await t._frames(1)
	t._check(false,"Expected "+state+" but still in "+t.g.gacha.stage)
	return false

func run(t,m) -> void:
	var g = t.g
	var ga = g.gacha
	var ids: Array = ga.FIGURES
	var got := {}
	for id in ids: got[id] = 1
	got.erase(ids.back())
	got.paca = 35
	got.goat = 1
	g.stats.gacha = got
	g.stats.gacha_n = 140
	g.stats.erase("bate")
	g.stats.erase("menu_done")
	g.player.p = ga.stand_at(m,1.0)
	g.player.sync()
	g.money = 2
	ga.force = ids.back()
	ga.play(m)
	t._check(ga.count(ids.back())==1 and not ga.jammed() and ga.total()==ids.size()
		and ga.album()==ids and ga.count(ga.SECRET)==0,"Repeats and retired IDs cannot replace the last regular draw")
	ga.close()
	g.menu.open("log_gacha")
	g.menu.libreta._select(0)
	await t._shot("gacha_000_antes")
	g.menu.close()
	ga.play(m)
	t._check(ga.jammed() and g.money==0 and ga.last=="" and ga.count(ga.SECRET)==0
		and ga.owned()==ids.size() and g.stats.gacha_n==141,"One euro jams the machine without handing out a ball")
	if not await _until(t,""): return
	t._check(g.dlg!=null and g.dlg.lines[0]==Loc.t("gacha_stuck") and not g.cine_lock,"Thought after the clunk, player can leave")
	await t._frames(52)
	await t._shot("gacha_000_atasco")
	_dismiss(g)
	t._check(g.cam_fixed==null and not g.cine_lock,"Free camera and input after the thought")
	await t._frames(25)
	await t._shot("gacha_000_control")
	var path := "user://prueba_gacha_%d.json"%Time.get_ticks_usec()
	var saved := Store.write_slot(path,g._slot_data(0))
	var slot = Store.read_slot(path)
	t._check(saved and slot!=null and slot.stats.has(ga.JAM) and int(slot.money)==0,"Paid turn survives the normal slot format")
	if slot==null: return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	g.stats.erase(ga.JAM)
	g.stats[ga.JAM] = slot.stats[ga.JAM]
	g.stats.gacha = slot.stats.gacha
	got = g.stats.gacha
	g.stats.gacha_n = int(slot.stats.gacha_n)
	g.money = int(slot.money)
	got.erase(ids.back())
	t._check(not ga.jammed() and g.stats.has(ga.JAM),"Pending credit waits if the regular catalogue grows")
	got[ids.back()] = 1
	var dir: Vector2 = (ga.where(m)-g.player.p).normalized()
	g._punch_cool = 0.0
	g._punch()
	t._check(not ga.strike(dir) and ga.prompt()==Loc.t("p_gacha_jam") and ga.jammed(),"Without a bat the turn remains paid")
	var other = null
	for machine in ga.machines():
		if machine!=m and not machine.has_meta("inside") and not machine.get_meta("rota",false):
			other = machine
			break
	if other!=null:
		g.player.p = ga.stand_at(other,1.0)
		g.player.sync()
		ga.play(other)
		t._check(ga.jammed() and g.stats[ga.JAM]==ga._machine_key(other) and g.money==0,"A second working machine can recover the paid turn for free")
		_dismiss(g)
	g.player.p = ga.stand_at(m,1.0)
	g.player.sync()
	ga.play(m)
	_dismiss(g)
	g.stats.bate = true
	dir = (ga.where(m)-g.player.p).normalized()
	t._check(not ga.strike(-dir) and ga.jammed() and g.money==0,"A swing facing away cannot release the ball")
	m.set_meta("rota",true)
	t._check(not ga.strike(dir) and ga.jammed(),"A broken machine cannot deliver it")
	m.remove_meta("rota")
	var heat: float = g.police.heat
	g._punch_cool = 0.0
	g._punch()
	if not await _until(t,"strike"): return
	t._check(not ga.jammed() and ga.count(ga.SECRET)==1 and g.police.heat==heat and g.stats.gacha_n==142
		and g.money==0 and not ga.strike(dir),"Bat contact consumes just the paid turn with no police heat")
	if not await _until(t,"drop"): return
	await t._shot("gacha_000_bola")
	if not await _until(t,"reveal"): return
	await t._frames(19)
	await t._shot("gacha_000_confeti")
	await t._frames(25)
	await t._shot("gacha_000_figura")
	t._check(ga.shown_status=="N.º 000" and ga.shown_name==Loc.t("n_eufrasia"),"The golden ball reveals #000")
	ga.close()
	g.menu.open("log_gacha")
	for frame in 80:
		if ga.thumbs.has(ga.SECRET): break
		await t._frames(1)
	await t._frames(5)
	var book = g.menu.libreta
	book._select(0)
	t._check(book.rows[0].who==ga.SECRET and book.rows[0].number==0 and book.rows[1].who=="paca"
		and book.rows[1].number==1 and book._collection_note(book.rows[0])[1].contains(Loc.t("gacha_eufrasia"))
		and book.rows.size()==ids.size()+1 and ga.total()==ga.owned() and not g.comunidad.roster().has(ga.SECRET),
		"Bonus comes first without renumbering neighbours or joining the census")
	await t._shot("gacha_000_album")
	g.menu.close()
	g.money = 1
	ga.play(m)
	t._check(ga.last in ids and ga.count(ga.SECRET)==1 and not ga.jammed(),"After #000 only ordinary repeats can drop")
	ga.close()
	got.erase(ids.back())
	t._check(ga.album()[0]==ga.SECRET and ga.owned()==ga.total()-1,"An expanded collection never hides an earned #000")
