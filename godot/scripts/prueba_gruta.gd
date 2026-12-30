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
	var shop = g.world.gruta
	var d = shop.dentro
	var normal: Vector2 = d.door_out.direction_to(d.out_spawn)
	var hero: Vector2 = g.entradas.spot(d,false)
	g.player.p = hero
	g.player.sync()
	g.stats.erase("vizum")
	var tr = g.tiendas_ropa
	t._check(tr.shut(d) and not d in g.entradas.shops(),"Gruta | locked before Vizum")
	g.stats.vizum = 1
	g.stats.koke = g.day_n
	g.look_sel = g.Creator.defaults()
	g.stats.armario = g.Creator.wardrobe_from(g.look_sel)
	await t._frames(25)
	tr.tick(1.0)
	var n = tr.clerks.gruta
	var josemi = tr.duo.second
	t._check(n.id=="moda_gruta_juanma" and josemi.id=="moda_gruta_josemi","Gruta | each barber has a separate identity")
	for barber in [n,josemi]:
		var id: String = barber.id
		t._check(g.comunidad.in_guide(id) and g.comunidad.neighbour_area(id,true,{})==Loc.t("moda_gruta") and barber.shown_name()==Loc.t("n_"+id),"Gruta | Agenda entry for "+id)
		t._check(Loc.t("amistad_voz_"+id).size()==4,"Gruta | four friendship lines for "+id)
	t._check(n!=josemi and not josemi.away and n.age_group=="young" and josemi.age_group=="young","Gruta | two young barbers")
	t._check(g.entradas.is_shop(d) and g.entradas.set_at(d.in_spawn)==d and tr.marks().count({"p":shop.door,"kind":"pelu"})==1,"Gruta | unique room, shop and scissors pin")
	t._check(d.open and shop.display.visible and not n.away,"Gruta | on duty at noon")
	var walk = preload("res://scripts/prueba_manzanas.gd").new()
	var axis := Vector2(normal.y,-normal.x)
	var pavement: Vector2 = shop.door+normal*.79
	t._check(walk._walk_body(g.player,[arr(pavement-3.68*axis),arr(pavement+6.84*axis)]),"Gruta | continuous pavement across the entrance and fence")
	t._check(walk._walk_body(g.player,[arr(hero+normal*1.1),arr(hero),arr(pavement)]),"Gruta | walk up from street")
	for x in [0.0,2.4,4.87]:
		var start: Vector2 = pavement+axis*x
		t._check(not walk._walk_body(g.player,[arr(start),arr(start-normal)]),"Gruta | closed perimeter at "+str(x))
	t._check(absf(MapData.foot(pavement)-MapData.foot(hero))<.055,"Gruta | pavement return")
	t._check(shop.open_at(5,14.25) and not shop.open_at(5,14.5) and not shop.open_at(0,14) and not shop.open_at(6,11),"Gruta | Saturday and Sunday hours")
	if t.shots:
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		var y := MapData.foot(hero)
		var aim := Vector3(shop.door.x,y+1.654,shop.door.y)
		var away := Vector3(normal.x,0,normal.y)
		var right := Vector3(axis.x,0,axis.y)
		for shot in [["gruta_abierta",12.0],["gruta_cerrada",15.0],["gruta_noche",21.5]]:
			g.set_time(shot[1])
			await t._frames(7)
			await t._view_at(aim+away*5.82+right*.57,aim+right*.49,shot[0],42)
		g.set_time(12.0)
		await t._frames(6)
		await t._view_at(aim+away*3.48-right*3.36-Vector3.UP*.29,aim-right*1.94-Vector3.UP*.57,"gruta_bolas",42)
		await t._view_at(aim+away*8.83+right*2.7,aim+right*2.59+Vector3.UP*1.45,"gruta_casa",48)
		await t._view_at(aim+away*6.56-right*6.34,aim+right*1.67+Vector3.UP*.4,"gruta_calle",46)
		await t._view_at(aim+away*6.87+right*8.6+Vector3.UP*5.6,aim+right*2.07,"gruta_verja",42)
		g.phase = "free"
	g.set_time(15.0)
	await t._frames(6)
	tr.tick(1.0)
	t._check(not d.open and shop.shutter.visible and not shop.display.visible and (n.away or g.paseos.out(n)) and (josemi.away or g.paseos.out(josemi)),"Gruta | afternoon closure")
	var machine = preload("res://scripts/gacha_sitios.gd").placed.gruta.m
	var ga = g.gacha
	var at: Vector2 = ga.where(machine)
	t._check(ga.front(machine).dot(normal)>.999 and at.distance_to(hero)>ga.REACH+g.entradas.STEP*1.35,"Gruta | slot faces the street outside door reach")
	for hand in [-1,1]:
		var stance: Vector2 = ga.stand_at(machine,hand)
		t._check(ga.near(stance)==machine and walk._walk_body(g.player,[arr(pavement),arr(stance)]),"Gruta | walk to machine from side "+str(hand))
	g.player.p = at+normal*.88
	g.player.visible = true
	g.player.sync()
	g.money = 2
	var before := int(g.stats.get("gacha_n",0))
	await t._frames(8)
	g.interact()
	t._check(ga.busy() and g.money==1 and int(g.stats.get("gacha_n",0))==before+1,"Gruta | one euro and one figure with the shutter down")
	if ga.busy():
		await t._frames(12)
		await t._shot("gruta_moneda")
		for frame in 160:
			if ga.stage=="reveal":
				break
			await t._frames(1)
		t._check(ga.stage=="reveal" and ga.count(ga.last)>0,"Gruta | figure revealed and registered")
		ga.close()
	g.player.p = hero
	g.player.sync()
	g.hud.play_ui.visible = false
	g.set_time(12.0)
	g.player.visible = true
	g._door_cool = 0
	await t._frames(13)
	tr.tick(1.0)
	g.interact()
	t._check(g.inside_of==d,"Gruta | street action")
	if g.inside_of!=d:
		return
	await t._frames(28)
	await t._shot("gruta_entrada")
	tr.tick(1.3)
	t._check(tr.duo.guest!=null and tr.duo.guest_years in range(13,26),"Gruta | young customer")
	t._check(n.is_barking(),"Gruta | Juanma opens")
	if t.shots:
		await t._frames(3)
		await t._shot("gruta_saludo")
	n.tick_bark(30)
	tr.tick(.34)
	t._check(josemi.is_barking(),"Gruta | Josemi replies")
	josemi.tick_bark(30)
	t._check(walk._walk_body(g.player,[arr(d.in_spawn),arr(d.client_spot),arr(d.probador_spot),arr(d.in_spawn)]),"Gruta | passage to both chairs and exit")
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		n.look_at_spot(d.in_spawn,2.0)
		josemi.look_at_spot(josemi.p+Vector2(2.9,-1.0),2.0)
		await t._view_at(d.position+Vector3(.34,1.98,.33),d.position+Vector3(-1,1.35,5.6),"gruta_sala",70)
		await t._view_at(d.position+Vector3(1.97,1.77,3.8),d.position+Vector3(-2.87,1.39,3.8),"gruta_sillas",56)
		for topic in [0,1,2]:
			tr.duo.topic = topic
			tr.duo.line = 0
			tr.duo.pause = 0
			var lines: Array = Loc.t("gruta_charla")[topic]
			for i in lines.size():
				var speaker = n if i%2==0 else josemi
				g.phase = "free"
				tr.tick(.3)
				g.phase = "selfshot"
				t._check(speaker.is_barking() and speaker._label.text==lines[i],"Gruta | banter %d, line %d"%[topic,i])
				var shot: String = ["gruta_broma","gruta_respuesta"][i] if topic==0 else ("gruta_futbol" if topic==1 else "gruta_trap")+str(i)
				await t._view_at(d.position+Vector3(2.39,1.72,3.8),d.position+Vector3(-2.87,1.64,3.8),shot,55)
				speaker.tick_bark(30)
		n.visible = false
		josemi.visible = false
		await t._view_at(d.position+Vector3(-.27,1.82,7.77),d.position+Vector3(-2.99,1.49,3.98),"gruta_foto",60)
		await t._view_at(d.position+Vector3(-1.6,1.94,4.24),d.position+Vector3(-3.48,2.1,4.25),"gruta_ciervo",72)
		await t._view_at(d.position+Vector3(-.72,1.67,4.73),d.position+Vector3(3.41,1.39,4.05),"gruta_banco",54)
		n.visible = true
		josemi.visible = true
		for j in 2:
			var barber = n if j==0 else tr.duo.second
			var focus: Vector3 = barber.global_position+Vector3.UP*1.25
			barber.look_at_spot(barber.p+Vector2(2.58,1.05),2.0)
			await t._view_at(focus+Vector3(2.58,.44,1.05),focus,"gruta_josemi" if j else "gruta_juanma",47)
		g.phase = "free"
		g.player.visible = true
	g.player.p = d.client_spot
	g.player.sync()
	await t._frames(8)
	g.look_sel[0] = 2
	g.look_sel[4] = 1
	g.look_sel[10] = 0
	g.look_sel[8] = 0
	g.look_sel[23] = 0
	var old: Array = g.look_sel.duplicate()
	g.money = 40
	g._find_interaction()
	g.interact()
	await t._frames(6)
	t._check(g.phase=="armario" and g.shop_ropa!=null and g.shop_ropa.store=="gruta","Gruta | hair service")
	var ui = g.hud.probador
	if ui==null:
		return
	t._check(ui.stylist==n and tr.duo.other==josemi and tr.duo.guest.position.z==d.chairs[1].position.z,"Gruta | spare seat serves the waiting neighbour")
	t._check(ui.swivel==d.chairs[0] and ui.items.size()==51 and ui.items.slice(0,2)==[50,51],"Gruta | first chair and both fades")
	g._armario_input("up")
	await t._frames(16)
	await t._shot("gruta_lista")
	g._armario_input("accept")
	g._armario_input("turn_right")
	await t._frames(27)
	await t._shot("gruta_alto")
	t._check(ui.outfit[10]==51 and ui.cost==8 and g.look_sel==old,"Gruta | high fade preview")
	g._armario_input("up")
	await t._shot("gruta_bajo")
	t._check(ui.outfit[10]==50 and ui.cost==8 and g.money==40,"Gruta | low fade preview")
	g._armario_input("beard")
	g._armario_input("pick_%d"%ui.items.find(22))
	t._check(ui.items.size()==24 and ui.cost==15,"Gruta | combination rate")
	g._armario_input("turn_left")
	await t._shot("gruta_barba")
	g._armario_input("back")
	g._armario_input("back")
	t._check(tr.duo.other==josemi and tr.duo.guest!=null and is_equal_approx(d.chairs[0].rotation.y,-PI/2),"Gruta | neighbour still getting a haircut after preview")
	t._check(g.look_sel==old and g.sitting.is_empty() and g.money==40 and n.p.distance_to(d.clerk_spot)<.05,"Gruta | cancel")
	if t.shots:
		g.phase = "selfshot"
		g.player.visible = false
		g.hud.play_ui.visible = false
		g.entradas.tick(0.0)
		await t._view_at(d.position+Vector3(-.072,2.028,3.546),d.position+Vector3(-2.086,1.28,5.791),"gruta_cliente",57)
		g.phase = "free"
		g.player.visible = true
	var p: Vector3 = d.chairs[1].global_position
	g.player.p = Vector2(p.x+.96,p.z)
	g.player.sync()
	await t._frames(8)
	g._find_interaction()
	g.interact()
	await t._frames(6)
	ui = g.hud.probador
	t._check(ui!=null and ui.swivel==d.chairs[1] and ui.stylist==tr.duo.second and tr.duo.other==null and tr.duo.guest==null,"Gruta | second chair")
	if ui==null: return
	await t._shot("gruta_segundo")
	g._armario_input("pick_%d"%ui.items.find(50))
	g._armario_input("accept")
	t._check(g.money==32 and g.look_sel[10]==50 and g.look_sel[0]==2 and g.Creator.clean(g.look_sel)[10]==50,"Gruta | saved fade, hat restored")
	tr._browse(n,d,"gruta")
	ui = g.hud.probador
	g._armario_input("beard")
	g._armario_input("pick_%d"%ui.items.find(18))
	g._armario_input("accept")
	t._check(g.money==25 and g.look_sel[8]==18 and g.look_sel[10]==50,"Gruta | beard rate")
	tr._browse(n,d,"gruta")
	ui = g.hud.probador
	g._armario_input("pick_%d"%ui.items.find(8))
	g._armario_input("accept")
	t._check(g.money==13 and g.look_sel[10]==8,"Gruta | standard cut rate")
	tr._browse(n,d,"gruta")
	ui = g.hud.probador
	g._armario_input("pick_%d"%ui.items.find(51))
	g._armario_input("beard")
	g._armario_input("pick_0")
	g._armario_input("accept")
	t._check(g.money==13 and ui.trying and g.look_sel[10]==8,"Gruta | short of cash")
	g.money = 15
	g._armario_input("accept")
	t._check(g.money==0 and g.look_sel[10]==51 and g.look_sel[8]==0,"Gruta | combination paid once")
	g.talk_to(josemi)
	ui = g.hud.probador
	t._check(ui!=null and ui.stylist==josemi and ui.swivel==d.chairs[1],"Gruta | talking to Josemi")
	if ui!=null: g._armario_input("back")
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(8)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<0.1,"Gruta | exit to Mirasierra")
	await t._frames(5)

	await _dario(t,g,tr)

func _dario(t,g,tr) -> void:
	var shop = g.world.dario
	var d = shop.dentro
	var normal: Vector2 = d.door_out.direction_to(d.out_spawn)
	g.player.p = g.entradas.spot(d,false)
	g.player.sync()
	g._door_cool = 0
	await t._frames(12)
	t._check(d.open and shop.display.visible and g.entradas.is_shop(d) and tr.marks().count({"p":shop.door,"kind":"pelu"})==1,"Santa Ana | scissors and opening")
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		g.entradas.tick(0.0)
		var aim := Vector3(shop.door.x,MapData.foot(shop.door)+1.78,shop.door.y)
		var away := Vector3(normal.x,0,normal.y)
		var right := Vector3(normal.y,0,-normal.x)
		await t._view_at(aim+away*8.93+right*2.35,aim+Vector3.UP*.43,"gruta_santa",42)
		g.phase = "free"
		g.player.visible = true
		g.entradas.tick(0.0)
	g.entradas.enter()
	await t._frames(18)
	t._check(g.inside_of==d,"Santa Ana | working door")
	if g.inside_of!=d:
		return
	if t.shots:
		g.player.visible = false
		g.phase = "selfshot"
		g.entradas.tick(0.0)
		await t._view_at(d.position+Vector3(.34,1.98,.33),d.position+Vector3(0,1.35,5.6),"gruta_dario",70)
		await t._view_at(d.position+Vector3(.28,1.91,3.8),d.position+Vector3(-2.87,1.28,3.52),"gruta_caja",47)
		g.phase = "free"
		g.player.visible = true
	g.player.p = d.client_spot
	g.player.sync()
	g.talk_to(tr.clerks.dario)
	await t._frames(6)
	var ui = g.hud.probador
	t._check(ui!=null and ui.stylist==tr.clerks.dario and ui.items.has(51) and not ui.items.has(50),"Santa Ana | Dario keeps a previous fade only")
	if ui==null: return
	g.money = 7
	g._armario_input("beard")
	g._armario_input("pick_%d"%ui.items.find(18))
	g._armario_input("accept")
	t._check(g.money==0 and g.look_sel[8]==18 and g.look_sel[10]==51,"Santa Ana | beard without losing fade")
	g.player.p = g.entradas.spot(d,true)
	g.player.sync()
	g._door_cool = 0
	await t._frames(8)
	g.entradas.leave()
	t._check(not g.indoors and g.player.p.distance_to(d.out_spawn)<.1,"Santa Ana | exit")
	g.set_time(15.0)
	await t._frames(9)
	tr.tick(1)
	t._check(not d.open and shop.shutter.visible and (tr.clerks.dario.away or g.paseos.out(tr.clerks.dario)),"Santa Ana | closed")

func arr(p: Vector2) -> Array:
	return [p.x,p.y]
