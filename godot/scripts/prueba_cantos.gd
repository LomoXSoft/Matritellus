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
	var shop = g.world.cantos
	var d = shop.dentro
	var normal: Vector2 = d.door_out.direction_to(d.out_spawn)
	var hero: Vector2 = g.entradas.spot(d,false)
	g.player.p = hero
	g.player.sync()
	g.stats.erase("vizum")
	var tr = g.tiendas_ropa
	t._check(tr.shut(d) and not d in g.entradas.shops(),"Cantos | locked before Vizum")
	g.stats.vizum = 1
	g.stats.koke = g.day_n
	g.look_sel = g.Creator.defaults()
	g.stats.armario = g.Creator.wardrobe_from(g.look_sel)
	await t._frames(25)
	tr.tick(1.0)
	var n = tr.clerks.cantos
	t._check(g.entradas.is_shop(d) and g.entradas.set_at(d.in_spawn)==d and tr.marks().count({"p":shop.door,"kind":"zapatos"})==1,"Cantos | unique room, shop and shoe pin")
	t._check(d.open and shop.display.visible and not n.away,"Cantos | on duty at noon")
	var walk = preload("res://scripts/prueba_manzanas.gd").new()
	var doorstep: Vector2 = shop.door+normal*0.52
	t._check(walk._walk_body(g.player,[arr(d.out_spawn+normal*0.5),arr(doorstep)]) and not walk._walk_body(g.player,[arr(doorstep),arr(shop.door-normal)]),"Cantos | walk through the recess and stop at the doors")
	t._check(absf(MapData.foot(doorstep)-MapData.foot(hero+normal*0.17))<0.08 and absf(MapData.foot(doorstep)-MapData.foot(hero))<0.002 and MapData.road_edge_dist(d.out_spawn)>0.42,"Cantos | level floor and pavement return")
	if t.shots:
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		await t._view_at(Vector3(103.2,MapData.height(Vector2(103.2,232.2))+1.8,232.2),Vector3(94.9,MapData.height(Vector2(94.9,232.2))+3.5,232.2),"cantos_calle",65)
		await front(t,hero,normal,"cantos_frente")
		g.set_time(20.8)
		await t._frames(6)
		await front(t,hero,normal,"cantos_tarde")
		g.set_time(15.0)
		await t._frames(6)
		await front(t,hero,normal,"cantos_cierre")
		g.phase = "free"
	g.set_time(15.0)
	await t._frames(5)
	tr.tick(1.0)
	t._check(not d.open and shop.shutter.visible and not shop.display.visible and (n.away or g.paseos.out(n)),"Cantos | afternoon closure")
	g.set_time(18.0)
	g.player.visible = true
	g._door_cool = 0
	await t._frames(15)
	tr.tick(1.0)
	g.entradas.enter()
	t._check(g.inside_of==d,"Cantos | enter with the street action")
	if g.inside_of!=d:
		return
	await t._frames(35)
	await t._shot("cantos_sala")
	var o: Vector2 = shop.INSIDE
	t._check(walk._walk_body(g.player,[arr(d.in_spawn),arr(d.client_spot),arr(o+Vector2(1.8,4)),arr(d.probador_spot)]),"Cantos | free path from entrance to till and fitting mirror")
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		await t._view_at(d.position+Vector3(-0.2,1.9,0.42),d.position+Vector3(0,1.25,5.7),"cantos_tienda",70)
		await t._view_at(d.position+Vector3(-0.42,1.63,2.4),d.position+Vector3(3.43,1.27,3.8),"cantos_estantes",57)
		g.phase = "free"
		g.player.visible = true
	g.player.p = d.client_spot
	g.player.sync()
	await t._frames(5)
	g.talk_to(n)
	await t._frames(4)
	t._check(g.phase=="armario" and g.shop_ropa!=null and g.shop_ropa.store=="cantos","Cantos | fitting service")
	if g.shop_ropa!=null:
		var sale: Array = g.ropa_for_sale()
		t._check(g._so()==17 and g._sc()==18 and sale.size()==14 and not sale.has(4),"Cantos | shoes and colour selection")
		g._armario_input("pick_%d" % sale.find(15))
		g.money = 100
		g._refresh_armario()
		await t._shot("cantos_probador")
		g.money = 39
		g._armario_input("accept")
		t._check(not g._shop_owns(15) and g.money==39,"Cantos | refuse a euro short")
		g.money = 40
		g._armario_input("accept")
		t._check(g.money==0 and g._shop_owns(15),"Cantos | correct price and wardrobe entry")
		g.money = 40
		g._armario_input("accept")
		t._check(g._shop_owns(15) and g.money==40 and g.shop_ropa.bought==1,"Cantos | moccasins bought just once")
		g._armario_input("back")
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(8)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.1,"Cantos | leave on foot")
	await t._frames(5)

func arr(p: Vector2) -> Array:
	return [p.x,p.y]

func front(t,hero: Vector2,normal: Vector2,shot: String) -> void:
	var eye := hero+normal*5.5
	var y := MapData.foot(hero)
	await t._view_at(Vector3(eye.x,y+1.6,eye.y),Vector3(hero.x,y+1.67,hero.y),shot,48)
