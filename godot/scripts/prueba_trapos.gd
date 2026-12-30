extends RefCounted

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_trapos_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(20)
	var q = g.trapos
	t._check(q.stage()=="" and q.visit().is_empty(),"No chapter before the mask")
	g.fondo_casa.ocio_quiet = true
	g._dev_side("trapos")
	g.eventos.set_paused(true)
	await t._frames(16)
	t._check(q.stage()=="maruja" and g.named.maruja in g.marcas.givers(),"Jump to Maruja in the square")
	g.stats.erase("trapos")
	g.stats.careta_dia = g.day_n
	g.chavisca = true
	t._check(q.stage()=="" and q.givers(true).is_empty(),"No story in Golismeo")
	g.chavisca = false
	g.set_time(9.0)
	await t._frames(8)
	t._check(g.phone_call==null and not q._morning(),"Does not call on the day of the mask")
	g.day_n += 1
	g.stats.erase("uc_done")
	t._check(not q._morning(),"Maruja waits for Felipe’s first stool")
	g.stats.uc_done = true
	t._check(q._morning(),"The workshop and mask can be completed in either order")
	await t._frames(10)
	var rang: bool = g.phone_call!=null and g.phone_call.get("lines")=="trapos_call"
	t._check(rang,"Maruja rings next morning")
	if not rang:
		return
	g.phone_call.left = 0.0
	await t._frames(5)
	t._check(g.phone_call==null and g.llamadas.pending("maruja") and q.stage()=="wait","Missed call waits its turn")
	g.set_time(10.5)
	# Other neighbours may also have been waiting for the line.
	for i in 12:
		await t._frames(4)
		if g.phone_call!=null:
			if g.phone_call.get("lines")=="trapos_call":
				break
			print("Other call before Maruja retries: ",g.phone_call.get("npc")," ",g.phone_call.get("lines"))
			g._hang_up()
		g.set_time(10.5+i*0.1)
	if g.phone_call==null or g.phone_call.get("lines")!="trapos_call":
		t._check(false,"Call was not retried")
		return
	g._answer_call()
	await t._skip_dialog()
	t._check(q.stage()=="maruja" and g._load_slot(0).stats.get("trapos")=="maruja","Call persists in old save")
	g.talk_to(g.named.maruja)
	await t._skip_dialog(false)
	if g.menu.visible:
		g._choose(1)
	await t._skip_dialog()
	t._check(q.stage()=="maruja" and g.named.maruja in g.marcas.givers(),"Can decline and return")
	for pair in [["maruja","josefa"],["josefa","paca"],["paca","tienda"]]:
		g.talk_to(g.named[pair[0]])
		await t._skip_dialog()
		t._check(q.stage()==pair[1] and g._load_slot(0).stats.get("trapos")==pair[1],"Next clue saved after "+pair[0])
	var entry: Dictionary = g.registro().una("trapos")
	t._check(g.registro().estado(entry)=="ahora" and g.registro().linea(entry)==[Loc.t("trapos_title"),Loc.t("obj_trapos_tienda")],"Mission book follows the investigation")
	if q.stage()!="tienda":
		return
	var shop = g.world.cash_mover
	var d = shop.dentro
	t._check(not shop.open_at(6,11.0) and q.visit()[1]==d.door_out,"Sunday closing keeps the destination")
	g.weekday = 1
	g.set_time(11.0)
	g.llamadas.reset()
	if g.phone_call!=null:
		g._hang_up()
	g._use_door(true,d)
	await t._frames(20)
	g.player.p = d.spot(0.7,10.16)
	g.player.sync()
	await t._frames(5)
	var money: int = g.money
	var pcs: int = g.pc
	var s = g.muebles
	t._check(q.near() and d.exhibits.size()==6 and is_instance_valid(q.exhibit),"Seventh piece at the counter")
	await t._shot("trapos_aparador")
	if t.shots:
		if OS.get_cmdline_user_args().has("--prensa"):
			await _press_photo(g,d)
		await preload("res://scripts/prueba_muebles.gd").new()._photo(t,g,"trapos_detalle",d.spot(0,9.34),d.spot(0,11.36),1.04,0.6,49)
		g.phase = "play"
	g.day_n+=1
	await t._frames(6)
	t._check(q.near() and d.exhibits.size()==6 and s.owned(q.SKU)==0,"Daily rotation preserves the heirloom")
	var ui = s.panel
	g._input_lock = 0
	g._door_cool = 0
	g.interact()
	t._check(ui.visible and ui.heirloom==q.SKU and s.receipt.is_empty(),"Return opens a preview without a sales receipt")
	if not ui.visible:
		return
	await t._shot("trapos_ficha")
	_key(ui,KEY_R)
	t._check(ui.spin==1,"Rotate the sideboard in the shop")
	ui.action("back")
	t._check(q.stage()=="tienda" and s.owned(q.SKU)==0 and g.money==money,"Cancel preview without changing ownership")
	for answer in [0,2,1]:
		g._input_lock = 0
		g._door_cool = 0
		g.interact()
		ui.action("ok")
		t._check(g._ask!=null,"Claim the sideboard from its card")
		if g._ask==null:
			return
		g._ask_pick(answer)
		await t._skip_dialog()
		if answer!=1:
			t._check(q.stage()=="tienda" and s.owned(q.SKU)==0,"Wrong answer can be retried")
	t._check(q.stage()=="casa" and s.owned(q.SKU)==1 and g.money==money and not is_instance_valid(q.exhibit),"Free return, once")
	g._use_door(false,d)
	g._continue(0)
	await t._frames(12)
	t._check(q.stage()=="casa" and s.owned(q.SKU)==1 and g.pc==pcs,"Storage survives loading without awarding points")
	if g.in_car!=null:
		g._exit_car()
	g._use_door(true,g.casa)
	await t._frames(15)
	for save in [false,true]:
		ui.decorate()
		var idx: int = ui.items.find_custom(func(p): return p.sku==q.SKU)
		if idx<0:
			t._check(false,"Heirloom missing from editor")
			return
		t._check(ui.selected==idx and ui._lesson()=="pick","Open at the heirloom in storage")
		if not save:
			await t._shot("trapos_elegir")
			ui.action("down")
			t._check(ui._lesson()=="find","Changing selection explains how to free space")
			ui.action("row"+str(idx))
			ui.action("ok")
			var start := Vector2i(ui.moving.x,ui.moving.z)
			ui._move(Vector2i(4,10))
			t._check(ui._lesson()=="blocked" and ui.status!="","A collision gives guidance")
			await t._shot("trapos_rojo")
			ui._move(start)
			var old_pad: bool = Controls.pad
			Controls.pad = true
			_pad(ui,JOY_BUTTON_X)
			t._check(ui.moving.turn==1,"Controller rotates the piece")
			for i in 3:
				_pad(ui,JOY_BUTTON_X)
			t._check(ui._lesson()=="move" and Vector2i(ui.moving.x,ui.moving.z)==start,"A full turn restores the same valid cell by the wall")
			await t._shot("trapos_mando")
			Controls.pad = old_pad
			ui.action("ok")
			t._check(ui._lesson()=="save","Confirming is still a draft")
			_key(ui,KEY_Z)
			t._check(ui._lesson()=="pick","Undo also takes the guide back")
			ui.action("ok")
			ui.action("ok")
			ui.action("store")
			t._check(ui._lesson()=="pick","Storing the piece restores the first hint")
			ui.action("undo")
		else:
			var old_touch: bool = Touch.on
			Touch.on = true
			if t.shots:
				await t._frames(3)
				_tap(ui,"ok")
				await t._shot("trapos_tactil")
				_tap(ui,"ok")
			else:
				ui.action("ok")
				ui.action("ok")
			Touch.on = old_touch
			ui.queue_redraw()
			t._check(ui._lesson()=="save","Touch placement leads to Save")
			await t._shot("trapos_guardar")
		t._check(ui.moving.is_empty() and ui.items[idx].room!="","Fits in unrenovated house")
		if save:
			_key(ui,KEY_F)
		else:
			ui.action("back")
		await t._frames(6)
		if not save:
			t._check(not ui.visible and q.stage()=="casa" and g.dlg==null and g.pc==pcs,"Discarded layout gives nothing")
			if ui.visible:
				ui.close()
	t._check(g.dlg!=null and q.stage()=="casa","Saved layout reveals false bottom")
	await t._skip_dialog()
	if t.shots and g.dlg!=null:
		g.dlg.shown = float(g.dlg.lines[0].length())
		g.hud.dlg_text.visible_characters = -1
	await t._shot("trapos_libreta")
	t._check(_editions(g).is_empty(),"No headline before finishing the ledger")
	# Normally the test runner dismisses successful editions on the next frame.
	t.get_tree().process_frame.disconnect(t._read_news)
	await t._skip_dialog()
	await t._frames(18)
	var paper = g.diario.front
	t._check(paper!=null and not paper.small and not g.diario.reading and _editions(g).size()==1,"The chapter ends on one full front page")
	if paper!=null:
		_check_photos(t,paper)
		await t._shot("trapos_portada")
		paper.dismissed.emit()
	t.get_tree().process_frame.connect(t._read_news)
	t._check(g.registro().estado(entry)=="hecha","Mission marked complete")
	var saved = g._load_slot(0)
	var printed: int = g.day_n
	t._check(saved.stats.get("hemeroteca",[]).any(func(issue): return issue.id=="trapos" and int(issue.day)==printed),"The completion save includes today's issue")
	t._check(q.done() and g.pc==pcs+5 and saved.stats.get("trapos")=="done" and saved.pc==g.pc,"Ledger and five points in save")
	t._check(g.mazo.stage()=="josefa" and g._story_visit().front()==Loc.t("obj_mazo_josefa"),"The next story objective is to show Josefa the ledger")
	var bag = g.inventario
	bag.tab = 1
	bag.show_bag()
	bag.sel = bag.key_items().find_custom(func(it): return it.id=="libreta_eufrasia")
	t._check(bag.use_selected() and g.dlg!=null,"Read the ledger from the bag")
	await t._skip_dialog()
	g.casa.set_state(5)
	await t._frames(10)
	t._check(q.done() and g.pc==pcs+5 and s.owned(q.SKU)==1 and q.visit().is_empty(),"No second award on reread or renovation")
	ui.decorate()
	t._check(ui.visible and ui._lesson()=="","Regular editor after the chapter")
	ui.close()
	t._check(_editions(g).size()==1,"Rereading the ledger and renovating do not reprint the story")
	g._continue(0)
	await t._frames(12)
	g._open_pause()
	g._goto("com_diario")
	var archive = g.menu.libreta
	var pages: Array = archive.rows.filter(func(row): return row.get("issue",{}).get("id")=="trapos")
	t._check(pages.size()==1 and int(pages[0].issue.day)==printed and g.diario.front==null,"Reload restores the dated issue in the archive without replaying it")
	if pages.size()==1:
		archive._select(archive.rows.find(pages[0]))
		t._check(archive.scene!=null and not pages[0].headline.is_empty(),"Archive lists the headline with its photograph")
		await t._shot("trapos_agenda")
		archive._action()
		t._check(g.diario.reading and g.diario.front!=null and not g.diario.front.small,"Archive opens the full edition")
		if g.diario.front!=null:
			_check_photos(t,g.diario.front)
		await t._shot("trapos_hemeroteca")
		g.diario.close()
		t._check(_editions(g).size()==1 and g.pc==pcs+5 and g.diario.front==null,"Reading the archive leaves the edition and reward unchanged")
	g._close_pause()

func _check_photos(t,paper) -> void:
	var photos := []
	for pic in paper.find_children("*","TextureRect",true,false):
		if pic.texture!=null:
			photos.append(pic.texture.resource_path)
	t._check("res://assets/diario/aparador.png" in photos,"Front page carries the Cash Mover photograph")
	t._check("res://assets/testamento/retrato.png" in photos and "res://assets/menu/vecinos/maruja.png" not in photos,"Front page uses Eufrasia's portrait from the will")

func _editions(g) -> Array:
	return g.diario.issues().filter(func(entry): return entry.id=="trapos")

# Take the newspaper photo in the showroom with the player's UI and label out of frame.
func _press_photo(g,d) -> void:
	g.player.visible = false
	var tag: Label3D = g.trapos.exhibit.find_children("*","Label3D",false,false)[0]
	tag.hide()
	await preload("res://scripts/foto_prensa.gd").shoot(g,d.to_global(Vector3(0.56,0.44,9.12)),d.to_global(Vector3(0.58,0.78,11.36)),43,"trapos_prensa")
	tag.show()
	g.player.visible = true

func _key(ui,code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	ui.input(event)

func _pad(ui,code: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.pressed = true
	ui.input(event)

func _tap(ui,cmd: String) -> void:
	if not ui.hits.has(cmd):
		return
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = ui._board()*ui.hits[cmd].get_center()
	ui.input(tap)
