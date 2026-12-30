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
	var shop = g.world.tinf_barberia
	var d = shop.dentro
	var normal: Vector2 = d.door_out.direction_to(d.out_spawn)
	var hero: Vector2 = g.entradas.spot(d,false)
	g.player.p = hero
	g.player.sync()
	g.stats.erase("vizum")
	var tr = g.tiendas_ropa
	t._check(tr.shut(d) and not d in g.entradas.shops(),"Primos | locked before Vizum")
	g.stats.vizum = 1
	g.stats.koke = g.day_n
	g.look_sel = g.Creator.defaults()
	g.stats.armario = g.Creator.wardrobe_from(g.look_sel)
	await t._frames(25)
	tr.tick(1.0)
	var n = tr.clerks.tinf_barberia
	t._check(g.entradas.is_shop(d) and g.entradas.set_at(d.in_spawn)==d and tr.marks().count({"p":shop.door,"kind":"pelu"})==1,"Primos | unique room, shop and scissors pin")
	t._check(d.open and shop.shop_open and not n.away,"Primos | on duty at noon")
	var walk = preload("res://scripts/prueba_manzanas.gd").new()
	# The continuous house collider is 16 cm forward of the wall. Allow the
	# walking capsule (38 cm) and 2 cm of clearance at the threshold.
	var doorstep: Vector2 = shop.door+normal*.56
	t._check(walk._walk_body(g.player,[arr(d.out_spawn+normal*.5),arr(hero),arr(d.out_spawn)]),"Primos | reach entry arrow and return")
	t._check(walk._walk_body(g.player,[arr(d.out_spawn),arr(doorstep)]),"Primos | reach doorstep")
	t._check(not walk._walk_body(g.player,[arr(doorstep),arr(shop.door+normal*.50)]),"Primos | house stops the player before the glass")
	t._check(absf(MapData.foot(d.out_spawn)-MapData.foot(hero))<.055,"Primos | pavement return")
	if t.shots:
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		var aim: Vector2 = shop.door+Vector2(-normal.y,normal.x)*.53
		var eye := aim+normal*6.79
		var y := MapData.foot(hero)
		for shot in [["primos_real",12.0],["primos_cerrada",15.0],["primos_luz",20.25]]:
			g.set_time(shot[1])
			await t._frames(7)
			await t._view_at(Vector3(eye.x,y+1.93,eye.y),Vector3(aim.x,y+1.93,aim.y),shot[0],42)
		g.set_time(12.0)
		await t._frames(6)
		await t._view_at(Vector3(eye.x-3,y+1.67,eye.y-1),Vector3(aim.x,y+1.89,aim.y),"primos_calle",46)
		g.phase = "free"
	g.set_time(15.0)
	await t._frames(6)
	tr.tick(1.0)
	t._check(not d.open and shop._shut.visible and not shop.shop_open and (n.away or (g.paseos.out(n) and not n.away and n.p.distance_to(d.clerk_spot)>2.0)),"Primos | afternoon closure")
	g.set_time(18.0)
	g.player.visible = true
	g._door_cool = 0
	await t._frames(13)
	tr.tick(1.0)
	g.entradas.enter()
	t._check(g.inside_of==d,"Primos | street action")
	if g.inside_of!=d:
		return
	await t._frames(28)
	await t._shot("primos_entrada")
	t._check(walk._walk_body(g.player,[arr(d.in_spawn),arr(d.client_spot),arr(d.probador_spot),arr(d.in_spawn)]),"Primos | passage to reception, mirror and exit")
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		await t._view_at(d.position+Vector3(.34,1.98,.33),d.position+Vector3(0,1.35,5.6),"primos_sala",70)
		await t._view_at(d.position+Vector3(1.31,1.78,3.54),d.position+Vector3(.06,1.28,7.75),"primos_sillas",58)
		await t._view_at(d.position+Vector3(.28,2.1,3.8),d.position+Vector3(-2.87,1.28,3.52),"primos_marcial",47)
		await t._view_at(d.position+Vector3(-.72,1.67,4.73),d.position+Vector3(3.41,1.39,2.77),"primos_banco",54)
		g.phase = "free"
		g.player.visible = true
	g.player.p = d.client_spot
	g.player.sync()
	await t._frames(6)
	g.look_sel[0] = 2
	g.look_sel[4] = 1
	g.look_sel[10] = 0
	g.look_sel[8] = 0
	g.look_sel[23] = 0
	var old: Array = g.look_sel.duplicate()
	g.money = 40
	g.talk_to(n)
	await t._frames(6)
	t._check(g.phase=="armario" and g.shop_ropa!=null and g.shop_ropa.store=="tinf_barberia","Primos | hair service")
	var ui = g.hud.probador
	if ui==null:
		return
	var sale: Array = ui.items
	t._check(ui.swivel==d.chairs[0] and sale.size()==49 and ui.dyes.size()==8,"Primos | first chair from counter")
	await t._frames(18)
	await t._shot("primos_lista")
	g._armario_input("pick_%d"%sale.find(8))
	g._armario_input("dye_3")
	t._check(ui.cost==9 and g.money==40 and g.look_sel==old,"Primos | free preview and haircut rate")
	await t._frames(28)
	await t._shot("primos_corte")
	g._armario_input("beard")
	g._armario_input("pick_%d"%ui.items.find(13))
	g._armario_input("turn_right")
	await t._frames(30)
	t._check(ui.cost==14 and ui.items.size()==24 and g.look_sel==old,"Primos | cut plus beard")
	await t._shot("primos_conjunto")
	g.money = 13
	g._armario_input("accept")
	t._check(g.money==13 and ui.trying and g.look_sel==old,"Primos | no credit")
	g._armario_input("back")
	g._armario_input("back")
	t._check(g.sitting.is_empty() and g.money==13 and g.look_sel==old and n.p.distance_to(d.clerk_spot)<.05,"Primos | cancel without charge")
	g.money = 28
	var p: Vector3 = d.chairs[1].global_position
	g.player.p = Vector2(p.x,p.z-.96)
	g.player.sync()
	await t._frames(8)
	g._find_interaction()
	g.interact()
	await t._frames(6)
	ui = g.hud.probador
	t._check(ui!=null and ui.swivel==d.chairs[1] and ui.stylist==n,"Primos | second chair from floor")
	if ui==null:
		return
	g._armario_input("beard")
	g._armario_input("pick_%d"%ui.items.find(1))
	g._armario_input("stubble")
	await t._frames(28)
	await t._shot("primos_barba")
	g._armario_input("stubble")
	for kind in range(17,25):
		g._armario_input("pick_%d"%ui.items.find(kind))
		t._check(ui.outfit[8]==kind and ui.cost==5 and g.look_sel==old and g.money==28,"Primos | preview beard "+str(kind))
		await t._shot("primos_barba_"+str(kind))
		if t.shots:
			g._armario_input("turn_right")
			await t._shot("primos_perfil_"+str(kind))
			g._armario_input("turn_left")
	g._armario_input("stubble")
	g._armario_input("accept")
	t._check(g.money==23 and g.look_sel[8]==24 and g.look_sel[23]==1 and g.look_sel[10]==0,"Primos | beard only")
	tr._browse(n,d,"tinf_barberia")
	g._armario_input("pick_%d"%sale.find(14))
	g._armario_input("accept")
	t._check(g.money==14 and g.look_sel[10]==14 and g.look_sel[8]==24,"Primos | cut only")
	tr._browse(n,d,"tinf_barberia")
	g._armario_input("pick_%d"%sale.find(6))
	g._armario_input("beard")
	g._armario_input("pick_0")
	g._armario_input("stubble")
	g._armario_input("accept")
	t._check(g.money==0 and g.look_sel[10]==6 and g.look_sel[8]==0 and g.look_sel[23]==0,"Primos | haircut and shave")
	# A customer returning from La Gruta can still get a shave.
	g.look_sel[10] = 50
	g.look_sel[8] = 1
	g.look_sel[23] = 0
	g.money = 20
	tr._browse(n,d,"tinf_barberia")
	ui = g.hud.probador
	t._check(ui.items.has(50) and not ui.items.has(51),"tinf_barberia | only the existing fade")
	g._armario_input("beard")
	g._armario_input("pick_0")
	g._armario_input("accept")
	t._check(g.look_sel[10]==50 and g.look_sel[8]==0 and g.money==15,"tinf_barberia | keep fade after shaving")
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(8)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.1,"Primos | exit to Teniente Infante")
	await t._frames(5)

func arr(p: Vector2) -> Array:
	return [p.x,p.y]
