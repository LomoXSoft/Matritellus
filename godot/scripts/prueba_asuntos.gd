extends RefCounted

func _next(g) -> void:
	if g.dlg==null: return
	g.dlg.cool = 0.0
	g.dlg.shown = 10000.0
	g.dialog_advance()

func _talk(g) -> void:
	for i in 16:
		if g.dlg==null: break
		_next(g)

func _resume(g) -> void:
	g.talk_to(g.named.alcaldesa)
	g._ask_pick(0)
	_talk(g)

func run(t,g) -> void:
	var a = g.asuntos
	t._check(g.registro().una("asuntos").marca==29 and "asuntos" in g.RegistroS.marcadores(),"Agenda and quest markers")
	var editor = preload("res://scripts/creator.gd")
	t._check(editor.skipped(14,20) and not editor.shop_only(14,20),"Bag reserved for reward")
	var outfit: Dictionary = g.player.look.duplicate()
	outfit.pendant = 20
	var bag := preload("res://scripts/ropa_icono.gd").viewport(outfit,14)
	t._check(bag.find_child("Bolso",true,false)!=null,"Bag attached to player's hand")
	g.add_child(bag)
	if t.shots:
		await RenderingServer.frame_post_draw
		bag.get_texture().get_image().save_png("res://shots/asuntos_bolso.png")
	bag.queue_free()
	g.phase = "free"
	g.dev_blind = true
	g.chavisca = false
	g.paseos.on = true
	g.set_rain(false,1e9)
	g.set_time(12.0)
	g.llamadas.reset()
	g.phone_call = null
	g.side = null
	g.money = 100
	g.folk.add("alcaldesa",39)
	t._check(not a.available(),"Tournament required")
	g.stats.recress = {"stage":"hecho","posters":[]}
	g.recress.load_state()
	t._check(not a.available(),"39% is not enough")
	g.folk.add("alcaldesa",1)
	t._check(a.available() and not 20 in g.armario_owned()["14"],"40%, bag locked")
	g.marcas.sync_hours()
	t._check(not g.rondas.wanted(g.named.alcaldesa) and not g.paseos._wanted(g.named.alcaldesa),"Offer does not pin Virginia to her home")
	a.next_check = 0
	a.phone()
	g.llamadas.tick(true)
	t._check(g.phone_call!=null and g.phone_call.npc=="alcaldesa","Call from Virginia")
	if g.phone_call==null: return
	g._answer_call()
	_talk(g)
	g._ask_pick(1)
	t._check(g.phone_call==null and not a.active() and g.named.alcaldesa in a.givers(true),"Defer without losing offer")
	g.stats.erase("asuntos_aviso")
	a.next_check = 0
	a.phone()
	g.llamadas.tick(true)
	g._answer_call()
	_talk(g)
	g._ask_pick(0)
	_talk(g)
	t._check(a.active() and g.side.stage=="pistas" and g.phone_call==null,"Accepted by phone")
	if not a.active(): return
	g.talk_to(g.named.ecoletas)
	_talk(g)
	g._side_drop()
	t._check(not a.active() and a._left().size()==3,"Interview saved on abandonment")
	_resume(g)
	for id in ["tiburcia","maruja","gachitas"]:
		g.talk_to(g.named[id])
		_talk(g)
	t._check(g.side!=null and g.side.stage=="recress" and a.goods.size()==1,"All four, out of order")
	if g.side==null or g.side.stage!="recress": return
	g.set_time(17.5)
	g._use_door(true,g.recress.sala)
	g.player.p = g.inside_of.seat_other
	g.player.sync()
	if t.shots:
		g.hud.card_box.clear()
		g.hud.toast("")
		await t._frames(25)
		await t._shot("asuntos_carpeta")
	g.interact()
	g._ask_pick(1)
	t._check(not g.stats.has("asuntos_leida") and g.side.stage=="volver","Keep the folder closed")
	a._step("recress")
	g.interact()
	g._ask_pick(0)
	_talk(g)
	t._check(g.stats.get("asuntos_leida",false) and g.side.stage=="volver","Read the folder")
	t._check(g.inventario.key_items().any(func(k): return k.id=="asuntos_carpeta"),"Folder in inventory")
	g._use_door(false,g.recress.sala)
	g.talk_to(g.named.alcaldesa)
	_talk(g)
	t._check(g.side.stage=="banco" and a.goods.size()==2,"Both furniture shops")
	if g.side.stage!="banco": return
	g._use_door(true,g.muebles.shops.cash_mover.dentro)
	g.player.p = a.stage.display_at(g.inside_of)
	g.player.p.y -= 1.65
	g.player.sync()
	if t.shots:
		await t._frames(25)
		await t._shot("asuntos_tienda")
	g.money = 0
	g.interact()
	g._ask_pick(0)
	t._check(g.side.stage=="banco" and g.money==0,"Insufficient funds")
	g.money = 100
	g.interact()
	g._ask_pick(0)
	t._check(g.side.stage=="cargar" and g.money==75,"One purchase")
	if g.side.stage!="cargar": return
	g._use_door(false,g.inside_of)
	g.set_time(12.0)
	g.player.p = a._pickup()
	var car = g.paca_car
	car.global_position = MapData.at(g.player.p+Vector2(45,0),0.2)
	g.interact()
	t._check(g.side.stage=="cargar","No loading from a distance")
	car.global_position = MapData.at(g.player.p+Vector2(4,0),0.2)
	car.linear_velocity = Vector3.ZERO
	g.interact()
	t._check(g.side.stage=="llevar" and a.van==car,"Loaded Paca’s van")
	var saved = g._load_slot(0)
	t._check(saved!=null and saved.stats.asuntos_paso=="cargar","Collection point persisted")
	g._side_drop()
	_resume(g)
	t._check(g.side.stage=="cargar" and g.money==75,"Recover paid bench on resume")
	g.interact()
	var st = a.stage
	t._check(st.at!=Vector2.ZERO,"House facade found")
	g.player.p = st.approach()
	g.player.sync()
	g.interact()
	t._check(g.side.stage=="llevar","Needs the loaded van")
	car.global_position = MapData.at(st.at+st.along*8.0+st.front*3.0,0.2)
	g.interact()
	t._check(g.hud.dlg_name.text==g.named.alcalde.shown_name() and not g.hud.dlg_name.text.is_empty(),"Mayor named in speech")
	t._check(g.side.stage=="acto" and st.cast.size()==6,"Opening ceremony")
	if g.side.stage!="acto": return
	g.dlg.shown = 9999
	g.hud.dlg_text.visible_characters = -1
	# Fast-forward past the overlapping Agenda notices from four instant interviews.
	await t._frames(45)
	g.hud.toast("")
	await t._shot("asuntos_banco")
	_next(g)
	g.dlg.shown = 9999
	g.hud.dlg_text.visible_characters = -1
	await t._shot("asuntos_federico")
	for i in 3: _next(g)
	g.dlg.shown = 9999
	g.hud.dlg_text.visible_characters = -1
	await t._frames(34)
	await t._shot("asuntos_cinta")
	var money: int = g.money
	var pc: int = g.pc+int(g.stats.get("pc_owed",0))
	var friendship: int = g.folk.trust("maruja")
	_talk(g)
	a._finish()
	t._check(a.done() and not a.active() and g.money==money+50 and g.pc+int(g.stats.get("pc_owed",0))==pc+3,"Only one payment")
	t._check(g.folk.trust("maruja")==friendship+10 and g.folk.trust("alcaldesa")==55 and 20 in g.armario_owned()["14"],"Bag and friendships")
	t._check(g.diario.has_issue("asuntos") and is_instance_valid(st.permanent) and st.ceremony==null,"News and permanent bench")
	t._check(Loc.t("murmullo_asuntos") in g.chismes.whispers(), "The neighbours gossip about Maruja's bench")
	a.restore()
	t._check(not a.Seats.near(g.player.p,g).is_empty(),"Can sit after restore")
	t.get_tree().process_frame.disconnect(t._read_news)
	g.diario.tick()
	await t._shot("asuntos_diario")
	t._check(g.diario._front_id=="asuntos","Asuntos on the front page")
	t.get_tree().process_frame.connect(t._read_news)
	g.diario.close()
	g.phase = "free"
	g.player.p = Vector2(7000,7000)
	g.set_time(17.0)
	g.rondas._visit(g.named.maruja,"maruja","adult","")
	g.player.p = st.at+st.front*4.0
	st.seat_maruja()
	t._check(is_instance_valid(st.seated),"Maruja uses the bench at five")
	if t.shots:
		g.phase = "selfshot"
		g.player.hide()
		g.hud.play_ui.hide()
		g.named.maruja.show()
		var centre := MapData.at(st.at,0.79)
		var eye := MapData.at(st.at+st.front*4.5,1.9)
		await t._view_at(eye,centre,"asuntos_maruja",42)
	g.phase = "free"
	g.stats.erase("asuntos_fin")
	a.restore()
	t._check(st.permanent==null and not is_instance_valid(st.seated),"Changing saves removes bench")
	g.stats.asuntos_paso = "banco"
	_resume(g)
	var found := false
	for b in a.Seats.street_benches(g):
		g.player.p = b.get_meta("p")
		if not a.here(): continue
		var taken = a.street
		g.police.muted = false
		g.police._spawn(g.player.p)
		var patrol = g.police.cops.pop_back().car
		patrol.global_position = MapData.at(g.player.p+Vector2(0.55,0.2),0.2)
		g.traffic.list.push_front({"car":patrol})
		car.global_position = MapData.at(g.player.p+Vector2(4,0),0.2)
		car.linear_velocity = Vector3.ZERO
		g.interact()
		g._ask_pick(0)
		found = g.side.stage=="llevar" and taken.collision_layer==0 and a._bench()!=taken
		break
	t._check(found and g.money==money+50,"Street theft without charge or ghost seat")
	t._check(g.police.chasing and g.police.heat>=100,"A witness patrol gives chase")
	a.abort()
