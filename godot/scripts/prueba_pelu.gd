extends RefCounted

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.player.visible = false
	g.weekday = 0
	g.chavisca = false
	g.set_time(12.0)
	g.set_rain(false,1e9)
	var shop = g.world.pelu
	var d = shop.dentro
	var normal: Vector2 = d.door_out.direction_to(d.out_spawn)
	var hero: Vector2 = g.entradas.spot(d,false)
	g.player.p = hero
	g.player.sync()
	g.stats.erase("vizum")
	var tr = g.tiendas_ropa
	t._check(tr.shut(d) and not d in g.entradas.shops(),"Garaje | locked before Vizum")
	g.stats.vizum = 1
	g.stats.koke = g.day_n
	g.look_sel = g.Creator.defaults()
	g.stats.armario = g.Creator.wardrobe_from(g.look_sel)
	await t._frames(25)
	tr.tick(1.0)
	var n = tr.clerks.pelu
	t._check(g.entradas.is_shop(d) and g.entradas.set_at(d.in_spawn)==d and tr.marks().count({"p":shop.door,"kind":"pelu"})==1,"Garaje | unique room, shop and scissors pin")
	t._check(d.open and shop.display.visible and not n.away,"Garaje | on duty at noon")
	var walk = preload("res://scripts/prueba_manzanas.gd").new()
	var doorstep: Vector2 = shop.door+normal*0.52
	t._check(walk._walk_body(g.player,[arr(d.out_spawn+normal*0.5),arr(doorstep)]) and not walk._walk_body(g.player,[arr(doorstep),arr(shop.door-normal)]),"Garaje | walk up to the door but not through the window")
	t._check(absf(MapData.foot(d.out_spawn)-MapData.foot(hero))<.055,"Garaje | pavement return")
	if t.shots:
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		var aim: Vector2 = shop.door+Vector2(-normal.y,normal.x)*.86
		var eye := aim+normal*6.79
		var y := MapData.foot(hero)
		for shot in [["pelu_real",12.0],["pelu_cerrada",15.0],["pelu_luz",20.75]]:
			g.set_time(shot[1])
			await t._frames(7)
			await t._view_at(Vector3(eye.x,y+1.93,eye.y),Vector3(aim.x,y+1.93,aim.y),shot[0],42)
		g.set_time(12.0)
		await t._frames(6)
		await t._view_at(Vector3(-15.05,y+1.67,-252.62),Vector3(-10.48,y+1.89,-247.33),"pelu_calle",46)
		g.phase = "free"
	g.set_time(15.0)
	await t._frames(6)
	tr.tick(1.0)
	t._check(not d.open and shop.shutter.visible and not shop.display.visible and (n.away or (g.paseos.out(n) and not n.away and n.p.distance_to(d.clerk_spot)>2.0)),"Garaje | afternoon closure")
	g.set_time(18.0)
	g.player.visible = true
	g._door_cool = 0
	await t._frames(13)
	tr.tick(1.0)
	g.entradas.enter()
	t._check(g.inside_of==d,"Garaje | street action")
	if g.inside_of!=d:
		return
	await t._frames(28)
	await t._shot("pelu_entrada")
	t._check(walk._walk_body(g.player,[arr(d.in_spawn),arr(d.client_spot),arr(d.probador_spot),arr(d.in_spawn)]),"Garaje | passage to reception, mirror and exit")
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		await t._view_at(d.position+Vector3(.34,1.98,.33),d.position+Vector3(0,1.35,5.6),"pelu_sala",70)
		await t._view_at(d.position+Vector3(1.31,1.78,3.54),d.position+Vector3(.06,1.28,7.75),"pelu_sillas",58)
		await t._view_at(d.position+Vector3(.28,2.1,3.8),d.position+Vector3(-2.87,1.28,3.52),"pelu_maribel",47)
		g.phase = "free"
		g.player.visible = true
	g.player.p = d.client_spot
	g.player.sync()
	await t._frames(6)
	g.look_sel[0] = 2
	g.look_sel[4] = 1
	g.look_sel[10] = 0
	var old: Array = g.look_sel.duplicate()
	g.money = 40
	g.talk_to(n)
	await t._frames(6)
	t._check(g.phase=="armario" and g.shop_ropa!=null and g.shop_ropa.store=="pelu","Garaje | hair service")
	var ui = g.hud.probador
	var sale: Array = ui.items
	t._check(sale.size()==49 and not 3 in sale and ui.dyes.size()==8 and not 5 in ui.dyes,"Garaje | current styles and real dyes")
	t._check(not g.sitting.is_empty() and not ui.trying and ui.outfit[0]==3 and g.look_sel==old,"Garaje | seated without hat, saved look untouched")
	await t._frames(17)
	await t._shot("pelu_lista")
	g._armario_input("down")
	if t.shots:
		await t._frames(3)
		tap(ui,"accept")
	else:
		g._armario_input("accept")
	t._check(ui.trying and ui.outfit[10]==sale[1] and g.money==40,"Garaje | choosing is free")
	g._armario_input("back")
	t._check(not ui.trying and ui.outfit==ui.original and not g.sitting.is_empty(),"Garaje | reject and stay seated")
	g._armario_input("pick_%d"%sale.find(8))
	g._armario_input("dye_3")
	await t._frames(33)
	await t._shot("pelu_espejo")
	g._armario_input("turn_right")
	t._check(ui.outfit[4]==3 and g.look_sel==old,"Garaje | cut and dye only on seated model")
	if t.shots:
		tap(ui,"beard")
	else:
		g._armario_input("beard")
	t._check(ui.items.size()==24 and not 5 in ui.items and ui.outfit[10]==8,"Garaje | beard tab preserves haircut and omits retired stubble")
	g._armario_input("pick_%d"%ui.items.find(1))
	if t.shots:
		await t._frames(3)
		tap(ui,"stubble")
	else:
		g._armario_input("stubble")
	t._check(ui.outfit[8]==1 and ui.outfit[23]==1 and g.look_sel==old,"Garaje | moustache with stubble, free preview")
	await t._frames(25)
	await t._shot("pelu_bigote")
	g.money = 9
	g._armario_input("accept")
	t._check(g.money==9 and ui.trying and g.look_sel==old,"Garaje | short of cash")
	g._armario_input("back")
	g._armario_input("back")
	t._check(g.sitting.is_empty() and g.look_sel==old and g.player.p.distance_to(d.client_spot)<.05 and n.p.distance_to(d.clerk_spot)<.05,"Garaje | leave without paying, stylist and customer restored")
	g.money = 40
	var p: Vector3 = d.chairs[1].global_position
	g.player.p = Vector2(p.x,p.z-.96)
	g.player.sync()
	await t._frames(8)
	g._find_interaction()
	g.interact()
	await t._frames(6)
	ui = g.hud.probador
	t._check(ui!=null and ui.swivel==d.chairs[1],"Garaje | second chair from the floor")
	if ui==null:
		return
	g._armario_input("accept")
	g._armario_input("accept")
	t._check(g.money==40 and ui.trying,"Garaje | no charge for unchanged hair")
	g._armario_input("dye_2")
	g._armario_input("accept")
	t._check(g.money==30 and g.look_sel[4]==2 and g.sitting.is_empty(),"Garaje | dye only")
	tr._browse(n,d,"pelu")
	g._armario_input("pick_%d"%sale.find(14))
	g._armario_input("dye_3")
	g._armario_input("turn_left")
	g._armario_input("turn_left")
	await t._frames(32)
	await t._shot("pelu_perfil")
	ui = g.hud.probador
	var tab := InputEventKey.new()
	tab.pressed = true
	tab.physical_keycode = KEY_TAB
	ui.input_event(tab)
	var beards: Array = ui.items
	t._check(beards.size()==24 and ui.outfit[10]==14,"Garaje | keyboard switches to beard")
	g._armario_input("pick_%d"%beards.find(13))
	g._armario_input("turn_right")
	g._armario_input("turn_right")
	await t._frames(26)
	await t._shot("pelu_barba")
	g._armario_input("hair")
	t._check(ui.outfit[8]==13 and ui.outfit[10]==14 and ui.outfit[4]==3,"Garaje | haircut and beard share dye across tabs")
	g._armario_input("accept")
	g._armario_input("accept")
	old[4] = 3
	old[10] = 14
	old[8] = 13
	t._check(g.money==20 and g.shop_ropa==null and g.sitting.is_empty(),"Garaje | one charge for cut and colour")
	t._check(g.look_sel==old and not g.stats.armario.has("10"),"Garaje | only the confirmed look persists, hat restored")
	g.money = 60
	tr._browse(n,d,"pelu")
	ui = g.hud.probador
	var button := InputEventJoypadButton.new()
	button.pressed = true
	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
	ui.input_event(button)
	t._check(ui.items.size()==24,"Garaje | pad switches to beard")
	await t._frames(10)
	await t._shot("pelu_barbas")
	g._armario_input("pick_%d"%beards.find(0))
	g._armario_input("accept")
	old[8] = 0
	t._check(g.money==50 and g.look_sel==old,"Garaje | shave without changing haircut")
	tr._browse(n,d,"pelu")
	g._armario_input("beard")
	g._armario_input("accept")
	button.button_index = JOY_BUTTON_Y
	g.hud.probador.input_event(button)
	g._armario_input("accept")
	old[23] = 1
	t._check(g.money==40 and g.look_sel==old,"Garaje | stubble alone with pad")
	g.look_sel[4] = 5
	tr._browse(n,d,"pelu")
	g._armario_input("beard")
	g._armario_input("pick_%d"%beards.find(9))
	g._armario_input("dye_2")
	g._armario_input("accept")
	t._check(g.money==30 and g.look_sel[10]==32 and g.look_sel[4]==2 and g.look_sel[8]==9 and g.look_sel[23]==1,"Garaje | dye beard without growing hair")
	g.money = 20
	g.look_sel[4] = 5
	tr._browse(n,d,"pelu")
	t._check(g.hud.probador.original[10]==32,"Garaje | bald legacy save")
	g._armario_input("pick_%d"%sale.find(6))
	g._armario_input("accept")
	t._check(g.look_sel[4]!=5 and g.look_sel[10]==6 and g.money==10,"Garaje | new style on bald head")
	# A customer returning from La Gruta can still get a shave.
	g.look_sel[10] = 50
	g.look_sel[8] = 1
	g.look_sel[23] = 0
	g.money = 20
	tr._browse(n,d,"pelu")
	ui = g.hud.probador
	t._check(ui.items.has(50) and not ui.items.has(51),"pelu | only the existing fade")
	g._armario_input("beard")
	g._armario_input("pick_0")
	g._armario_input("accept")
	t._check(g.look_sel[10]==50 and g.look_sel[8]==0 and g.money==10,"pelu | keep fade after shaving")
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(8)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.1,"Garaje | exit to Real")
	await t._frames(5)

func tap(ui,id: String) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.pressed = down
		e.position = ui.get_global_transform()*ui.hit[id].get_center()
		ui.input_event(e)

func arr(p: Vector2) -> Array:
	return [p.x,p.y]
