extends RefCounted
## Foot route and two jobs. The active round lives in Trabajos, never in the saved outfit.
const Post = preload("res://scripts/correa_moto.gd")
const F = preload("res://scripts/feria_mazo.gd")
const Npc = preload("res://scripts/npc.gd")
const Fleet = preload("res://scripts/recados.gd")
const Taxi = preload("res://scripts/koke.gd")
const LETTERS := ["eusebio","venancio","federica","felipe","koke"]
const PACKAGES := ["kiosk","toti","youth","henry","tanatorio_puerta","day"]
var G
var q:
	get: return G.archivo
var salva
var leisure
var path := PackedVector2Array()
var stop := 0
var rest := 0.0
var loan
var box
var next := Vector2.ZERO
var distance := 0.0
var waiting := false
var trolley
var correct := false
var sequence := []
var destination := ""

func _init(story) -> void:
	G = story.G
	leisure = Post.Break.new(G,"salva",Post.SALVA,Vector2.ZERO)

func reset() -> void:
	clear()
	leisure.reset()
	path.clear()
	stop = 0
	rest = 0
	if is_instance_valid(salva):
		salva.hide()

func position_of(id: String) -> Vector2:
	match id:
		"office": return G.world.correos.tienda.out_spawn
		"day","felipe": return G.world.centro_dia.dentro.out_spawn
		"toti": return G.world.toti.spot(4.5,0.15)
		"youth": return G.world.juventud.dentro.out_spawn
		"eusebio": return G.places.kiosk.p.move_toward(G._pavement(G.places.kiosk.p),1.2)
		"venancio": return G._pavement(G.places.tanatorio_puerta.p)
		"koke": return G.koke.stop_point()
		"federica":
			for h in MapData.houses:
				if h.id=="zaragoza_8":
					return G._pavement(Vector2(h.o[0],h.o[1])+Vector2(h.u[0],h.u[1])*float(h.len)*0.5)
			return G._pavement(G.places.coop.p)
	return G.places[id].p

func walk(dt: float) -> void:
	if G.coop or G.indoors:
		if is_instance_valid(salva): salva.hide()
		leisure.reset()
		return
	var working: bool = G.world.correos.delivery_shift(G.weekday,G.clock)
	if not working:
		# Walk out of view with the cart before going out in street clothes.
		if not is_instance_valid(salva) or not salva.visible or not G.watching_spawn(salva.p):
			if is_instance_valid(salva) and salva.visible:
				salva.hide()
				salva.tick_bark(30.0)
			path.clear()
			stop = 0
			rest = 0
			leisure.tick(dt)
			return
	elif not leisure.leave():
		return
	if not is_instance_valid(salva):
		salva = Npc.new()
		G.add_child(salva)
		salva.id = "salva"
		salva.name_key = "n_salva"
		salva.display_name = salva.shown_name()
		salva.setup(Post.SALVA.duplicate())
		salva.collision_layer = 0
		salva.collision_mask = 0
		Post.uniform(salva,"salva")
		salva.p = position_of("office")
	if not salva.visible:
		if path.is_empty() and stop==0:
			salva.p = position_of("office")
		if G.watching_spawn(salva.p): return
		salva.sync()
		salva.reset_physics_interpolation()
		salva.show()
	salva.tick_bark(dt)
	if G.dlg != null and G.dlg.get("from") == salva:
		salva.anim(false,dt,0)
		return
	if rest>0:
		rest -= dt
		salva.anim(false,dt,0)
		return
	if path.is_empty():
		var to := position_of(["federica","eusebio","koke","office"][stop] if working else "office")
		if not working and salva.p.distance_to(to)<0.3:
			salva.anim(false,dt,0)
			return
		path = MapData.path(salva.p,to)
		for i in path.size():
			path[i] = G._pavement(path[i])
		path.append(to)
		stop = (stop+1)%4
	var dir: Vector2 = path[0]-salva.p
	if dir.length()<0.22:
		path.remove_at(0)
		if path.is_empty():
			rest = 5
			if working and stop!=0:
				G.folk.amistad.witness_delivery("salva",salva.p)
			if working and G.player.p.distance_to(salva.p)<21:
				salva.bark(Loc.t("salva_reparto").pick_random(),4)
		return
	salva.h = atan2(dir.x,dir.y)
	salva.p = salva.p.move_toward(path[0],dt*1.72)
	salva.sync()
	salva.anim(true,dt,1.72)

func chat(person) -> bool:
	var c = G.recadera.chechu
	var line: String
	var voice := "adult_m"
	if person == salva:
		salva.h = atan2(G.player.p.x-salva.p.x, G.player.p.y-salva.p.y)
		salva.sync()
		line = Loc.t("ar_bills")
	elif c != null and person == c.rider:
		voice = "adult_f"
		# Traffic is paused during dialogue. Resume from rest on the same leg.
		c.speed = 0.0
		c._place(0.0,0.0,0.0)
		if c.stop_time > 0 and not c.returning and c.home == "casa":
			c.clear_notices()
			line = Loc.t("ar_caught")
		else:
			line = Loc.t("ar_cafe")
	else:
		return false
	person.tick_bark(30.0)
	G.talk_npc = person
	G.say(Loc.t("n_"+person.id),line,voice,null,person)
	return true

func current() -> String:
	return G.trabajos.kind()

func start(kind: String) -> void:
	if G.side!=null: return
	var letters := kind=="cartas"
	var first: bool = q.stage()==kind
	sequence = (LETTERS if letters else PACKAGES).duplicate()
	if not first: sequence.shuffle()
	sequence.resize(3)
	G._use_door(false,G.world.correos.tienda)
	if letters:
		G.player._carrito(Post.SUN,"liso")
		trolley = G.player._carro
		Post.cart(G.player)
	else:
		loan = Post.DeliveryBike.new()
		Post.livery(loan)
		Fleet.build_ride(G.recadera,loan,false)
		var road := MapData.nearest_road(G.player.p)
		var pos: Vector2 = road.p
		var forward: Vector2 = road.seg.b-road.seg.a
		if MapData.one_way_says(road.seg.na,road.seg.nb)<0: forward = -forward
		var h := atan2(forward.x,forward.y)
		loan.global_transform = Transform3D(Basis(Vector3.UP,h),Vector3(pos.x,MapData.foot(pos),pos.y))
		G.recadera.mount(loan)
		G.recadera._clear_hint()
		G.cam_yaw = h
		G.player.reset_physics_interpolation()
		loan.reset_physics_interpolation()
	G.trabajos._begin(kind,{"stage":"salida","t":Taxi.START,"story":first,"cash":0,"got":0})
	_next()

func _next() -> void:
	if sequence.is_empty():
		finish(true)
		return
	destination = sequence.pop_front()
	G.side.stage = destination
	waiting = false
	G.koke._stay(false,0)
	if current()=="cartas":
		correct = true
		q.panel.open("letter")
	else:
		next = MapData.nearest_road(position_of(destination)).p
		distance = G.player.p.distance_to(next)
		show()

func sorted_letter() -> void:
	next = position_of(destination)
	if is_instance_valid(box): box.queue_free()
	box = Node3D.new()
	G.add_child(box)
	box.global_position = MapData.at(next,0)
	F.part(box,"cyl",Post.BLUE,Vector3(0,0.59,0),Vector3(0.06,1.18,0.06))
	F.part(box,"box",Post.SUN,Vector3(0,1.2,0),Vector3(0.46,0.55,0.26))
	F.part(box,"box",Post.BLUE,Vector3(0,1.33,0),Vector3(0.36,0.064,0.27))
	G.recadera.chechu.moto._logo(box,Vector3(0,1.1,0.14),Vector3.ZERO,0.395)
	show()

func show() -> void:
	if G.side.stage=="salida": return
	var title: String = Loc.t("ar_to_"+destination)
	var desc: String = Loc.t("ar_walk") if current()=="cartas" else Loc.t("ar_stop")
	if can_skip(): desc = Loc.t("ar_horn")
	G.hud.set_objective(G._tag(),"%d/3 · %s · %s"%[3-sequence.size(),title,desc])
	G.set_target(next,current()=="paquetes")

func can_skip() -> bool:
	return current()=="paquetes" and not (G.side.story and destination=="youth") and G.player.p.distance_to(next)<9

func deliver(skip := false) -> void:
	var letters := current()=="cartas"
	if skip and not can_skip(): return
	if not skip:
		var value := 30 if correct else 15
		if not letters:
			var pay: Array = G.koke.fare_pay(distance,float(G.side.t)/Taxi.START)
			value = roundi((pay[0]+pay[1])/10.0)*5
			G.side.t += Taxi.bonus(G.side.got)
		G.side.cash += value
		G.side.got += 1
		G.hud.toast(Loc.t("ar_paid")%value,2.4)
	else:
		G.hud.toast(Loc.t("ar_unpaid"),2.4)
	if is_instance_valid(box):
		box.queue_free()
		box = null
	_next()

func tick(dt: float) -> void:
	if current()=="cartas":
		if G.in_car!=null or G.recadera.riding or G.indoors:
			G.trabajos.abort()
			G._show_step()
		return
	if G.recadera.riding!=loan and not G.recadera.remount(loan):
		finish(false)
		return
	G.side.t -= dt
	G.trabajos._timer(true)
	if G.side.t<=0:
		finish(false)
		return
	var near: bool = G.player.p.distance_to(next)<9
	if near!=waiting:
		waiting = near
		show()
	if G.koke._stay(near and absf(G.recadera.speed)<Taxi.STOP,dt): deliver()

func clear() -> void:
	if is_instance_valid(loan):
		if G.recadera.riding==loan: G.recadera.dismount(false)
		loan.hide()
		loan.queue_free()
		loan = null
	if is_instance_valid(box):
		box.queue_free()
		box = null
	if is_instance_valid(trolley):
		if G.player._carro==trolley: G.player._carro = null
		trolley.queue_free()
	trolley = null
	sequence.clear()

func finish(full: bool) -> void:
	var job := current()
	var story: bool = G.side.story
	var pay: int = G.side.cash
	clear()
	if pay>0:
		G.trabajos._paid(pay,Loc.t("faena_title_"+job))
	else:
		G.trabajos._fail("ar_unpaid")
	if story and full:
		q.advance("paquetes" if job=="cartas" else "radio")
		G.hud.toast(Loc.t("ar_route_"+job),5.5)
	elif not full:
		G.hud.toast(Loc.t("ar_end"),4)
	elif not story:
		G.player.p = position_of("office")
		G.player.sync()
		G.player.reset_physics_interpolation()
