extends RefCounted
## Una y nos vamos. One borrowed neighbour, no duplicate of the tennis player.
const Parts = preload("res://scripts/parts.gd")
const FRIENDS := {"koke":"koke","marciano":"marciano","izan_pre":"gym","ruben_macros":"gym",
	"divorciado":"pareja","gachitas":"gachas","maximiliano":"carrera"}
const DRINKS := ["gaseosa","cafe","roster"]
var G
var before := "free"
var n
var lady
var club := false
var story := 0
var trail := []
var encountered := []
var dist := 0.0
var at := Vector2.ZERO
var scan := 0.0
var mutter := 0.0
var lag := false
var stopped := false
var stream: Node3D
var elapsed := 0.0
var keys: Node3D
var partner
var next_scent := 0.0

func _init(game):
	G = game

func active() -> bool:
	return G.side!=null and G.side.get("id")=="ultima"

func available() -> bool:
	return not G.coop and not G.chavisca and MapData.town=="" and not G.stats.has("ultima_fin") and G.folk.trust("solteron")>=30

func givers(free_hands: bool) -> Array:
	if not free_hands or not available(): return []
	var t = G.tenis
	var a = G.named.solteron
	var plan: Array = t.soltero.outing(G)
	if plan.is_empty() or t.activity.get(a.id)!=plan[0] or a.away or not a.still or G.eventos.keeper_at(a.id): return []
	return [a]

func objective() -> String:
	if G.stats.has("ultima_fin"): return Loc.t("log_done")
	if not active(): return Loc.t("una_gate")
	return Loc.t("una_obj_"+("espera" if lag else G.side.stage))

func show() -> void:
	var target: Vector2 = n.p
	if not lag:
		match G.side.stage:
			"pregunta": target = lady.p
			"calle": target = G.world.sopiss.portal
			"barra": target = G.world.real_bar.door_bar
	G.hud.set_objective(G._tag(),objective())
	G.set_target(target,not lag and G.side.stage in ["calle","barra"])

func _step(stage: String) -> void:
	G.phase = before
	G.talk_npc = null
	G.side.stage = stage
	lag = false
	show()

func offer(who) -> bool:
	if who not in givers(G.side==null and not G.in_mission() and G.comida.faint==null): return false
	before = G.phase
	G.ask(who,who.shown_name(),Loc.t("una_offer"),[
		[Loc.t("una_title"),start],
		[Loc.t("jg_charlar"),_chat.bind(who)],
		[Loc.t("jg_adios"),_back]])
	return true

func _back() -> void:
	G.phase = before

func _chat(who) -> void:
	_back()
	G._chat(who,{})

func _say(actor,lines,done: Callable) -> void:
	G.phase = "talking"
	if active(): G.beacon.visible = false
	actor.tick_bark(30.0)
	G.talk_npc = actor
	G.say(Loc.t("una_client") if actor==lady else G.generic_name(actor),lines,actor.voice,done,actor)

func start() -> void:
	_back()
	if G.side!=null or not available(): return
	n = G.named.solteron
	var t = G.tenis
	club = not t.soltero.dance.is_empty()
	G.side = {"id":"ultima","who":n.id,"stage":"inicio"}
	G.marcas.sync_hours()
	G.paseos.interrupt(n)
	G.paseos.horarios.clear(n.id)
	G.paseos.settle(n)
	t.activity.erase(n.id)
	t.soltero.stop_dance()
	n.home = n.p
	n.tick_bark(30.0)
	n.still = true
	encountered.clear()
	trail.clear()
	stopped = false
	dist = 0
	mutter = 4
	scan = 2
	lag = false
	G.hud.show_card(Loc.t("una_title"),"")
	if G.stats.get("una_vuelta",false):
		_depart()
	elif G.stats.has("una_invita"):
		_introduce()
	else:
		_say(n,Loc.t("una_intro"),_order)

func _order() -> void:
	var opts := []
	for id in DRINKS: opts.append([Loc.t("inv_n_"+id),_drink.bind(id)])
	G.ask(n,n.shown_name(),Loc.t("una_order"),opts)

func _drink(id: String) -> void:
	if not active() or G.stats.has("una_invita"): return
	G.inventario.add_item(id)
	G.stats.una_invita = id
	G.hud.toast("+1 · "+Loc.t("inv_n_"+id))
	G._save(G.save_si)
	_introduce()

func _introduce() -> void:
	story = randi_range(0,4)
	var pos: Vector2 = G.fiesta.dentro.client_spots.back()+Vector2(1.7,0) if club else G.world.real_bar.spot(0.9,1.3)
	var look: Dictionary = G._neighbour_look("adult_f")
	for prop in ["carro","mandil","smoke"]: look.erase(prop)
	look.age_years = [43,38,41,48,42][story]
	look.toquilla = -1
	lady = G._make_npc("",look,"adult_f",pos)
	lady.still = true
	lady.h = atan2(n.p.x-pos.x,n.p.y-pos.y)
	lady.sync()
	lady.display_name = "6"
	G.fiesta._glass(lady)
	_say(n,Loc.t("una_target"),_step.bind("pregunta"))

func _dismiss() -> void:
	if not is_instance_valid(lady): return
	if G.target_npc==lady: G.target_npc = null
	if G.talk_npc==lady: G.talk_npc = null
	G.npcs.erase(lady)
	G._npc_lists_t = 0
	lady.queue_free()
	lady = null

func _report() -> void:
	G.ask(n,n.shown_name(),Loc.t("una_news"),[
		[Loc.t("una_truth"),_say.bind(n,Loc.t("una_honest")[story],_depart)],
		[Loc.t("una_lie"),_say.bind(n,Loc.t("una_spin"),_depart)]])

func _depart() -> void:
	G.stats.una_vuelta = true
	G.tenis.soltero.put_down()
	_say(n,Loc.t("una_taxi" if club else "una_walk"),_walk)

func _walk() -> void:
	_dismiss()
	if club:
		# Taxi desde la sala hasta la boca de la calle peatonal.
		if G.indoors: G._use_door(false)
		var bar = G.world.real_bar
		G.player.p = bar.spot(3,3.3)
		G.player.h = PI
		G.player.sync()
		G.player.reset_physics_interpolation()
		G.cam_yaw = PI
		G.cam_look = MapData.at(G.player.p,1.6)
		G.cam_pos = G.cam_look+Vector3(0,0.6,1.6)
		G.paseos._put(n,bar.spot(5.15,1.35))
		club = false
	n.home = n.p
	at = n.p
	_step("calle")
	G._save(G.save_si)

func talk(actor) -> bool:
	if not active(): return false
	if actor==lady:
		if G.side.stage=="pregunta": _ask_lady()
		else: _say(lady,Loc.t("una_reply")[story],_back)
		return true
	if actor!=n: return false
	match G.side.stage:
		"noticia": _report()
		"pregunta": _say(n,Loc.t("una_target"),_back)
		"calle": _say(n,Loc.t("una_slur").pick_random(),_back)
		"regreso": _say(n,Loc.t("una_found"),_finish)
		_: _say(n,objective(),_back)
	return true

func _ask_lady() -> void:
	_say(lady,Loc.t("una_reply")[story],_step.bind("noticia"))

func tick(dt: float,pp: Vector2) -> void:
	if G.dlg!=null or G._ask!=null or G.phone_call!=null or G.cine_lock: return
	if club and (G.inside_of!=G.fiesta.dentro or not G.fiesta.open()):
		abort()
		G._show_step()
		return
	if G.side.stage=="pis":
		_relief(dt)
		return
	if G.indoors!=club or G.in_car!=null or G.police.chasing or n.state in ["down","fly"]: return
	var gap := pp.distance_to(n.p)
	match G.side.stage:
		"pregunta":
			if pp.distance_to(lady.p)<2.35: _ask_lady()
		"noticia":
			if gap<2.6: _report()
		"calle": _follow(dt,pp,gap)
		"parada":
			if not G.paseos.corrillo_with(n):
				partner = null
				scan = 5
				_step("calle")
		"barra":
			if pp.distance_to(G.world.real_bar.door_bar)<3.5:
				G.phase = "talking"
				G.say(Loc.t("expo_think"),Loc.t("una_empty"),"",_step.bind("regreso"))
		"regreso":
			if gap<2.6: _say(n,Loc.t("una_found"),_finish)

func _follow(dt: float,pp: Vector2,gap: float) -> void:
	dist += at.distance_to(n.p)
	at = n.p
	if dist>=19 and not stopped and gap<6:
		_stop()
		return
	if stopped and n.p.distance_to(G.world.sopiss.portal)<5 and pp.distance_to(G.world.sopiss.portal)<4 and gap<5:
		n.home = n.p
		n.inner.rotation.z = 0
		G.set_target(null,false)
		_ring()
		_say(n,Loc.t("una_lost"),_pockets)
		return
	# Keep the player's corners instead of aiming through buildings.
	if lag:
		if gap>4.5: return
		lag = false
		trail.clear()
		show()
	elif gap>22:
		lag = true
		n.home = n.p
		n.bark(Loc.t("una_slow"),3.2)
		show()
		return
	var last: Vector2 = trail.back() if not trail.is_empty() else n.p
	if last.distance_to(pp)>1.05: trail.append(pp)
	while not trail.is_empty() and n.p.distance_to(trail.front())<0.92: trail.pop_front()
	if gap<2.0:
		trail.clear()
		n.home = n.p
	elif not trail.is_empty():
		var aim: Vector2 = trail.front()
		var sway := sin(G.time*3.1)*minf(0.4,dist*0.02)
		n.home = aim+n.p.direction_to(aim).orthogonal()*sway
	n.inner.rotation.z = sin(G.time*3.1)*minf(0.14,dist*0.007)
	mutter -= dt
	scan -= dt
	if gap<6 and scan<=0 and dist>6:
		scan = 0.65
		if _meet(): return
	if mutter<=0 and gap<10 and not n.is_barking():
		mutter = randf_range(9,15)
		n.bark(Loc.t("una_slur").pick_random(),3.2)

func _meet() -> bool:
	if encountered.size()>=3 or n.is_barking(): return false
	var other
	for b in G.npcs:
		if b==n or b.away or not b.visible or b.p.distance_squared_to(n.p)>6.25: continue
		var known := FRIENDS.has(b.id)
		if not known and (not b.has_meta("street_index") or b.age_group not in ["old","adult"]): continue
		if b in encountered or not G.paseos._free_for_corro(G.paseos._corro_id(b),b) or not G.paseos._street_free(b): continue
		if b.p.distance_to(n.p)<0.85: continue
		var ray := PhysicsRayQueryParameters3D.create(n.global_position+Vector3.UP,b.global_position+Vector3.UP,1)
		if not G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): continue
		if known:
			other = b
			break
		if other==null and randf()<0.32: other = b
	if other==null: return false
	_pause(other)
	return true

func _pause(other) -> void:
	encountered.append(other)
	partner = other
	n.inner.rotation.z = 0
	n.home = n.p
	var topic: String = FRIENDS.get(other.id,"vecino")
	G.ask(n,n.shown_name(),Loc.t("una_hi_"+topic)[0],[
		[Loc.t("una_drag"),_continue],
		[Loc.t("una_wait"),_listen.bind(topic,false)],
		[Loc.t("una_join"),_listen.bind(topic,true)]])

func _continue() -> void:
	partner = null
	mutter = 7
	scan = 6
	n.bark(Loc.t("una_bye"),2.8)
	_step("calle")

func _listen(topic: String,join: bool) -> void:
	if not is_instance_valid(partner) or partner.away or partner.state not in ["idle","walk"]:
		_continue()
		return
	var lines: Array = Loc.t("una_hi_"+topic).slice(1)
	if join:
		_say(partner,lines[0],_join.bind(lines))
	else:
		G.paseos.start_corrillo(partner,n,lines)
		_step("parada")

func _join(lines: Array) -> void:
	_say(n,lines[1],_reply.bind(lines))

func _reply(lines: Array) -> void:
	G.ask(n,n.shown_name(),Loc.t("una_stay"),[
		[Loc.t("una_excuse"),_say.bind(n,Loc.t("una_medic"),_continue)],
		[Loc.t("una_hear"),_say.bind(partner,lines[2],_say.bind(n,lines[3],_continue))]])

func _stop() -> void:
	# La cámara sigue libre. De espaldas al jugador y completamente vestido.
	stopped = true
	elapsed = 0
	n.home = n.p
	n.state = "busy"
	n.inner.rotation.z = 0
	var away: Vector2 = G.player.p.direction_to(n.p)
	n.h = atan2(away.x,away.y)
	n.sync()
	n.bark(Loc.t("una_pis"),3.5)
	stream = Node3D.new()
	n.add_child(stream)
	for i in 12:
		stream.add_child(Parts.part("ball",0xf4dc78,Vector3.ZERO,Vector3(0.018,0.023,0.027)))
	for i in 3:
		stream.add_child(Parts.part("cyl",0xada16a,Vector3(0.085*(i-1),0.018,1.08+0.07*(i%2)),Vector3.ONE*0.01))
	_step("pis")
	_relief(0)

func _relief(dt: float) -> void:
	elapsed += dt
	n.inner.rotation.x = 0.1
	n.box_hands(Vector3(-0.19,0.59,0.44),Vector3(0.19,0.59,0.44))
	for i in 12:
		var drop = stream.get_child(i)
		var k := fposmod(elapsed*1.6+i/12.0,1.0)
		drop.visible = elapsed>0.6+k*0.6 and elapsed<4.8+k*0.6
		drop.position = Vector3(sin(elapsed*3-k)*0.065*k,0.47+0.29*k-0.74*k*k,0.49+0.62*k)
	for i in 3:
		stream.get_child(i+12).scale = Vector3(0.13,0.007,0.093)*maxf(0.001,smoothstep(1.2,5,elapsed))
	if elapsed<6.2: return
	_clear_pose()
	n.bark(Loc.t("una_ah"),3.0)
	scan = 4
	mutter = 9
	_step("calle")

func _ring() -> void:
	keys = Node3D.new()
	n._hr.add_child(keys)
	keys.scale = Vector3.ONE*1.25/0.12
	keys.position = Vector3(0,-0.06,0.09)/0.12
	for i in 2:
		var key = Node3D.new()
		keys.add_child(key)
		key.rotation.z = 0.31 if i==0 else -0.43
		var col := 0xe9b540 if i==0 else 0xc3d3de
		key.add_child(Parts.part("cyl",col,Vector3.DOWN*0.12,Vector3(0.019,0.23,0.019)))
		key.add_child(Parts.part("box",col,Vector3(0.026,-0.2,0),Vector3(0.066,0.05,0.026)))
		var head = Parts.part("cyl",col,Vector3.ZERO,Vector3(0.065,0.026,0.065))
		head.rotation.x = PI/2
		key.add_child(head)
	n.hand_at = Vector3(0.38,1.04,0.66)

func _pockets() -> void:
	G.ask(n,n.shown_name(),Loc.t("una_help"),[
		[Loc.t("una_search"),_step.bind("barra")],
		[Loc.t("una_check"),_say.bind(n,Loc.t("una_pockets"),_insist)]])

func _insist() -> void:
	G.ask(n,n.shown_name(),Loc.t("una_still"),[
		[Loc.t("una_hand"),_say.bind(n,Loc.t("una_found"),_finish)],
		[Loc.t("una_search"),_step.bind("barra")]])

func _finish() -> void:
	if not active() or G.stats.has("ultima_fin"): return
	G.stats["ultima_fin"] = true
	G.stats.una_tenis = true
	if G.clock>=21 or G.clock<7:
		G.stats.una_descanso = (G.day_n+(1 if G.clock>=21 else 0))*24+7
	G.stats.erase("una_vuelta")
	G.stats.erase("una_invita")
	G.money += 25
	G.add_pc(15,true)
	G.folk.add("solteron",20)
	abort()
	G.chismes.mission_over("ultima")
	G._mission_done()
	G._refresh_counts()
	G._save(G.save_si)
	G._show_step()
	G.hud.show_card(Loc.t("una_title"),Loc.t("una_reward"))

func _clear_pose() -> void:
	if is_instance_valid(stream):
		stream.queue_free()
		stream = null
		if n.state=="busy": n.state = "idle"
	if is_instance_valid(keys):
		keys.queue_free()
		keys = null
	n.hand_at = null
	n.inner.rotation.x = 0
	n.inner.rotation.z = 0

func abort() -> void:
	if not active(): return
	G.paseos.interrupt(n)
	G.talk_npc = null
	_clear_pose()
	_dismiss()
	G.tenis.soltero.clear()
	G.side = null
	partner = null
	if club:
		G.paseos.release(n)
		n.away = true
		n.visible = false
	else:
		n.home = n.p
	G.set_target(null,false)
	if G.phase=="talking": _back()

func scented() -> bool:
	return G.stats.has("don_juan_hasta") and G.folk.golden("solteron") and G.mostrador.now_h()<float(G.stats.don_juan_hasta)

func apply_scent() -> void:
	if not G.folk.golden("solteron"): return
	G.stats.don_juan_hasta = G.mostrador.now_h()+24.0
	next_scent = 0
	Sfx.noise(0.22,-16.0)
	G.hud.toast(Loc.t("una_scent_on"))
	G._save(G.save_si)

func remark() -> bool:
	if not scented() or G.time<next_scent or G._ask!=null: return false
	for b in G.npcs:
		if b.away or not b.visible or b.voice=="goat" or b.state not in ["idle","walk"] or b.is_barking() or b==G.target_npc: continue
		if b.p.distance_squared_to(G.player.p)>22 or b==n and active(): continue
		b.bark(Loc.t("una_smell").pick_random(),3.1)
		next_scent = G.time+35.0
		return true
	return false
