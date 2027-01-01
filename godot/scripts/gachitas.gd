extends Node
## One pot per day. Only the day, the chosen outdoor site and quest progress
## are saved. Chiki and the diners are the real neighbours.
const Fire = preload("res://scripts/lumbre.gd")
const Dog = preload("res://scripts/croqueta.gd")
const Chara = preload("res://scripts/chara.gd")
const LOOK := {"hat":"panama","hat_band":0x795137,
	"hair":0x462e23,"hair_style":0,"brows":1,"glasses":18,"glasses_color":0x2b2627,
	"earrings":3,"hoop_color":0xd8dde2,
	"skin":0xffd5b3,"face":13,"eyes":9,"eye_color":0x262227,"nose":2,"shirt":0xf8f8f8,
	"build":1.2,"mandil":Chara.GACHITAS,"shoes":0x765034,"shoe_type":1,"top":0}
const EXTRA := ["m_calabacin","m_almortas","m_ajo","m_patata","m_cebolla","m_pimenton","m_huevos"]
const ID := "gachitas"
const QUEST := "pisto"
const PRICE := 2
var crates: Node3D
var heading := 0.0
const PAN_OFFSET := Vector2(0.71,0.82)
# Leave room for her snout when she turns to watch the food.
const DOG_OFFSET := Vector2(1.64,-0.43)
const PARK := Vector2(-60.4,-1541.3)
var G
var n
var dog: Dog
var tarde = preload("res://scripts/tardes_chiki.gd").new()
var pan: Fire
var spoon: Node3D
var dish := 0
var site := Vector2.INF
var venue := ""
var destination := Vector2.INF
var clock := 0.0
var _check := 0.0
var _line_at := 0.0
var _line := 0
var _talking := false
var _after := -1.0
var _camp_day := -1
var _cheer := 0.0
var _guests := []

func setup(game) -> void:
	G = game
	name = "Gachitas"
	process_priority = 116
	n = G._make_npc(ID,LOOK.duplicate(),"adult_m",PARK)
	n.still = true
	n.wspeed = 1.65
	n.away = true
	n.hide()
	spoon = Fire.spoon(n.inner)
	spoon.hide()
	pan = Fire.new()
	add_child(pan)
	pan.hide()
	dog = Dog.new()
	add_child(dog)
	dog.hide()

func done() -> bool:
	return G.stats.get(QUEST,"") == "done"

func active() -> bool:
	return G.stats.get(QUEST,"") == "fetch"

func available() -> bool:
	return not G.coop and not G.chavisca and G.comunidad.met(ID)

func can_offer() -> bool:
	return not G.coop and not G.chavisca and G.side == null and not G.in_mission() and not done()

func objective() -> String:
	if done():
		return Loc.t("log_done")
	return Loc.t("gc_list") % [_has("m_tomate"),_has("m_pimientos")] if active() else Loc.t("gc_ask")

func _has(id: String) -> int:
	return mini(1,int(G.stats.get("inv",{}).get(id,0)))

func _today(key: String) -> bool:
	return int(G.stats.get("gc_"+key,-1)) == G.day_n

func _daily(key: String, points: int, who := ID) -> void:
	if not _today(key):
		G.stats["gc_"+key] = G.day_n
		G.folk.add(who,points)

func award() -> void:
	var owned: Array = G.armario_owned()["29"]
	var index: int = preload("res://scripts/creator.gd").OPTIONS[29].values.find(Chara.GACHITAS)
	if index not in owned:
		owned.append(index)
		G.hud.toast(Loc.t("gc_reward"),6.0)
		G.stats.gc_apron = true

func recipe() -> String:
	return Loc.t("gc_plates")[dish]

# Look for a flat patch with room for him, the fire and Croqueta.
func clear_ground(pos: Vector2, radius := 1.95) -> bool:
	var road: Dictionary = MapData.nearest_road(pos)
	if not road.is_empty() and pos.distance_to(road.p) < road.seg.hw+radius+0.4:
		return false
	var y := MapData.foot(pos)
	for v in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		if absf(MapData.foot(pos+v*radius*0.8)-y)>0.26:
			return false
	for car in G.cars:
		if car.p.distance_squared_to(pos)<18.0:
			return false
	for door in G.entradas.shops():
		if pos.distance_squared_to(G.entradas.spot(door,false))<20.0:
			return false
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 1.93
	query.shape = shape
	query.transform.origin = Vector3(pos.x,y+1.23,pos.y)
	query.collision_mask = 1|8|16
	return G.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func choose_site(day: int) -> Vector2:
	var plaza = G.world.plaza
	var walk = G.world.paseo
	var rng := RandomNumberGenerator.new()
	rng.seed = 75413 + day*9851
	var candidates := []
	match posmod(day,5):
		0: candidates.append(PARK)
		1:
			for i in 5:
				candidates.append(plaza.spot(rng.randf_range(-10,10),rng.randf_range(6,15)))
		2:
			for i in 5:
				var x := rng.randf_range(26,104)
				candidates.append(walk.spot(x,walk.vc(x)))
		_:
			# Try open public margins all over town, on the outside of a
			# navigable road and with the full circle clear of buildings.
			for i in 36:
				var s = MapData.segs[rng.randi_range(0,MapData.segs.size()-1)]
				if not MapData.drivable(s) or s.a.length()>950 or s.a.distance_to(s.b)<14:
					continue
				var side := 1.0 if rng.randf()<0.5 else -1.0
				var along: Vector2 = s.a.direction_to(s.b)
				var kerb: Vector2 = s.a.lerp(s.b,rng.randf_range(0.24,0.76))+along.orthogonal()*s.hw*side
				var patch: Vector2 = kerb+along.orthogonal()*2.85*side
				if G.paseos._clear(kerb,patch):
					candidates.append(patch)
	candidates.append_array([plaza.spot(4.5,12.5),walk.spot(42,walk.vc(42)),PARK,Vector2(-74,-1544)])
	for pos in candidates:
		if clear_ground(pos):
			return pos
	return PARK

func _market():
	var m = G.eventos.get_event("mercao") if G.eventos!=null else null
	return m if m!=null and m.open() and m.cook_spot.is_finite() else null

func _cooking() -> bool:
	return venue in ["cook","mercao"]

func _plan() -> void:
	var day: int = G.day_n
	if int(G.stats.get("gc_day",-1))!=day or not G.stats.has("gc_site"):
		var point := choose_site(day)
		G.stats.gc_day = day
		G.stats.gc_site = [point.x,point.y]
		# A daily cycle of seven would put the same dish on sale every Tuesday.
		var turn := floori(day/7.0) if _market()!=null else day
		G.stats.gc_plate = 0 if int(G.stats.get("gc_pisto_day",-1))==day else posmod(turn,EXTRA.size())
	site = Vector2(G.stats.gc_site[0],G.stats.gc_site[1])
	dish = int(G.stats.gc_plate)
	_camp_day = day

func _chiki():
	var ch = G.named.get("chiki")
	if ch==null or ch.away or ch.p.length()>1900 or (G.fiesta!=null and G.fiesta.is_mine(ch.p)) or ch.aparte!=null or ch.state in ["down","fly"] or ch.has_meta("pool_guest") or ch.has_meta("trasgo_guest"):
		return null
	return ch

# In front of Chiki, or round him where nobody stands already.
func _beside(ch) -> Vector2:
	var first: Vector2 = ch.p+Vector2(sin(ch.h),cos(ch.h))*1.78
	for turn in [0.0,0.8,-0.8,1.6,-1.6,2.4,-2.4]:
		var q: Vector2 = ch.p+Vector2(sin(ch.h+turn),cos(ch.h+turn))*1.78
		if not G.paseos._held_by_other(n,q) and (turn==0.0 or G.paseos._clear(ch.p,q)):
			return q
	return first

func _at(p: Vector2, where: String, angle := 0.0) -> void:
	G.paseos.horarios.cancel(n)
	G.paseos.settle(n)
	n.still = true
	n.away = false
	n.visible = true
	n.state = "idle"
	n.home = p
	heading = angle
	n.h = heading
	G.paseos._put(n,p)
	venue = where
	destination = p
	_set_table(_cooking())
	dog.reset_at(p+DOG_OFFSET.rotated(-heading),p)
	_line_at = clock+3

func _set_table(on: bool) -> void:
	spoon.visible = on
	pan.visible = on
	if on and venue=="mercao":
		if crates==null:
			crates = Fire.market_crates(PRICE)
			add_child(crates)
		crates.position = n.position
		crates.rotation.y = heading
	if crates!=null:
		crates.visible = on and venue=="mercao"
	if on:
		pan.serve(dish)
		pan.rotation.y = heading
		var point: Vector2 = n.home+PAN_OFFSET.rotated(-heading)
		pan.position = Vector3(point.x,MapData.foot(point),point.y)

func schedule() -> void:
	if n.state in ["down","fly"] or G.paseos.corrillo_with(n) or G.target_npc==n or G.dlg!=null or G._ask!=null or (G.motin!=null and G.motin.has(n)):
		return
	var market = _market()
	if market==null and (G.clock<8 or G.clock>=22):
		if _cooking():
			_set_table(false)
			venue = "rest"
		if not n.away and not G.watching_spawn(n.p):
			G.paseos.horarios.cancel(n)
			G.paseos.settle(n)
			n.away = true
			n.hide()
			_set_table(false)
			dog.hide()
			venue = ""
		return
	if _camp_day!=G.day_n or not G.stats.has("gc_site") or not _today("day") or site!=Vector2(G.stats.gc_site[0],G.stats.gc_site[1]):
		_plan()
	var ch = _chiki() if market==null and G.clock>=19 else null
	var going := "mercao" if market!=null else ("chiki" if ch!=null else "cook")
	var goal: Vector2 = market.cook_spot if market!=null else site
	var angle: float = market.cook_heading if market!=null else 0.0
	if ch!=null:
		if venue=="chiki" and n.p.distance_to(ch.p)<2.6:
			return
		goal = destination if destination.distance_to(ch.p)<2.6 else _beside(ch)
	if venue==going and destination==goal and not n.away:
		return
	if n.away:
		if venue=="" or not G.watching_spawn(goal):
			_at(goal,going,angle)
		return
	# Street walking while watched, off-screen catch-up otherwise. Keep the
	# very same walker and waypoint list through every chat along the way.
	var via := []
	if n.p.distance_to(PARK)<4.0 and goal.distance_to(PARK)>80:
		via = [Vector2(-57,-1531),Vector2(-56,-1502),Vector2(-16,-1496)]
	var h = G.paseos.horarios
	var result: int = h.trip(n,ID+"_"+going,goal,23.0 if market!=null else (22.0 if going=="chiki" else 19.0),true,Vector2.INF,via)
	if result==h.WAIT:
		if n.walker:
			venue = "walk"
			destination = goal
			_set_table(false)
		return
	_at(goal,going,angle)

func givers(free: bool) -> Array:
	if n.away or not free or not can_offer():
		return []
	return [n]

func _say(lines, callback = null) -> void:
	G.talk_npc = n
	G.say(n.shown_name(),lines,n.voice,callback,n)

func talk() -> void:
	if not G.stats.get("gc_intro",false):
		G.stats.gc_intro = true
		_say(Loc.t("gc_intro"),_offer)
		return
	_offer()

func _offer() -> void:
	var opts := []
	var prior: String = G.phase
	var line: String = Loc.t("gc_invite") % recipe() if venue=="cook" else Loc.t("gc_going" if venue=="walk" else "gc_here")
	if G.stats.get("gc_apron",false):
		G.stats.gc_apron = false
		_say(Loc.t("gc_gift"),_offer)
		return
	if venue=="mercao" and _market()!=null:
		line = Loc.t("gc_pitch") % [recipe(),PRICE]
		opts.append([Loc.t("gc_buy") % [recipe(),PRICE],_choose.bind(prior,"buy")])
	elif venue=="cook" and not _today("eat"):
		opts.append([Loc.t("gc_eat")%recipe(),_choose.bind(prior,"eat")])
	if active():
		var have := _has("m_tomate")+_has("m_pimientos")==2
		line = Loc.t("gc_return") if have else objective()
		opts.append([Loc.t("gc_hand" if have else "gc_remind"),_choose.bind(prior,"hand" if have else "remind")])
	elif can_offer():
		opts.append([Loc.t("gc_title"),_choose.bind(prior,"start")])
	elif done() and _cooking() and G.regalos.available(n,EXTRA[dish]):
		opts.append([Loc.t("gc_give")%Loc.t("inv_n_"+EXTRA[dish]),_choose.bind(prior,"extra")])
	opts.append([Loc.t("venta_hablar"),_choose.bind(prior,"chat")])
	opts.append([Loc.t("moto_later"),_choose.bind(prior,"leave")])
	G.ask(n,n.shown_name(),line,opts)

func _choose(prior: String, action: String) -> void:
	G.phase = prior
	G.talk_npc = null
	match action:
		"buy":
			if venue!="mercao" or _market()==null:
				_say(Loc.t("gc_packed"))
				return
			if G.money<PRICE:
				_say(Loc.t("gc_short"))
				return
			G.money -= PRICE
			G._refresh_counts()
			G.stats.mercao = int(G.stats.get("mercao",0))+1
			G.comida.eat()
			_daily("eat",10)
			_say(Loc.t("gc_sold").pick_random())
		"eat":
			if venue=="cook" and not _today("eat"):
				G.comida.eat()
				_daily("eat",10)
				_say(Loc.t("gc_taste").pick_random())
		"start":
			if can_offer() and not active():
				_say(Loc.t("gc_request"),_confirm)
		"remind":
			_say(Loc.t("gc_where"))
		"hand":
			if active() and _has("m_tomate")>0 and _has("m_pimientos")>0:
				G.inventario.remove_item("m_tomate")
				G.inventario.remove_item("m_pimientos")
				G.stats[QUEST] = "done"
				# There is only one dish on the fire. Use the extra vegetables tomorrow.
				G.stats.gc_pisto_day = G.day_n+1
				G.folk.add(ID,40)
				G.chismes.mission_over(QUEST)
				if _cooking():
					_say(Loc.t("gc_surprise"),_party)
				else:
					_say(Loc.t("gc_surprise_out"))
		"extra":
			if not done(): return
			var lines: Array = G.regalos.hand_over(n,EXTRA[dish],true)
			if not lines.is_empty():
				_say(lines)
				G.regalos.present(n,EXTRA[dish])
		"chat":
			G.talk_npc = n
			if G.player.look.get("mandil",-1)==Chara.GACHITAS:
				_say(Loc.t("gc_twins"))
			else:
				G._chat(n,{})
		"leave":
			n.bark(Loc.t("gc_bye"),2.8)

func _confirm() -> void:
	var prior: String = G.phase
	G.ask(n,n.shown_name(),Loc.t("gc_yesno"),[[Loc.t("gc_yes"),_accept.bind(prior)],[Loc.t("moto_later"),_choose.bind(prior,"leave")]])

func _accept(prior: String) -> void:
	G.phase = prior
	G.talk_npc = null
	if active() or not can_offer():
		return
	G.stats[QUEST] = "fetch"
	G.money += 5
	G._refresh_counts()
	_say(Loc.t("gc_advance"))

func _party() -> void:
	_cheer = 26
	n.bark(Loc.t("gc_many"),3)
	# Friends come for a taste and leave on foot, without borrowing mission actors.
	# A person needs much less clearance than a whole kitchen. Try
	# several approaches around the pan, leaving the player's place free.
	for angle in [-1.12,0.0,1.12,-1.8,1.8,-0.56,0.56,-2.36,2.36,PI]:
		var i := _guests.size()
		if i>=3:
			break
		var dir := Vector2(sin(angle),cos(angle))
		var point: Vector2 = Vector2(pan.position.x,pan.position.z) + dir*2.35
		if point.distance_to(G.player.p)<1.22 or point.distance_to(dog.p)<1.18 or point.distance_to(n.p)<1.24:
			continue
		if not clear_ground(point,0.59) or not G.paseos._clear(point,n.p):
			continue
		var from := point + dir*4.5
		var flank := dir.orthogonal()*0.49
		if not clear_ground(from,0.59) or not G.paseos._clear(from,point) or not G.paseos._clear(from+flank,point+flank) or not G.paseos._clear(from-flank,point-flank):
			continue
		var guest = G.spawn_neighbour(from,true)
		guest.state = "busy"
		guest.set_meta("gc_guest",true)
		_guests.append({"n":guest,"from":from,"to":point,"i":i,"said":false})

func _party_tick(dt: float) -> void:
	_cheer -= dt
	for guest in _guests.duplicate():
		var who = guest.n
		if _cheer<=0 or not is_instance_valid(who):
			_guests.erase(guest)
			if is_instance_valid(who):
				G.npcs.erase(who)
				if G.near_npc==who:
					G.near_npc = null
				who.queue_free()
			continue
		if who.state!="busy":
			continue
		var v: Vector2 = guest.to if _cheer>5 else guest.from
		var walking: bool = who.p.distance_to(v)>0.05
		who.p = who.p.move_toward(v,dt*1.55)
		var dir: Vector2 = (v if walking else n.p)-who.p
		who.h = atan2(dir.x,dir.y)
		who.anim(walking,dt,1.55)
		who.sync()
		if not guest.said and _cheer<21-guest.i*4:
			guest.said = true
			who.bark(Loc.t("gc_guests")[guest.i],3.2)

func dog_near(pp: Vector2) -> bool:
	return dog.visible and not n.away and not G.indoors and dog.d.heart_t<=0 and pp.distance_to(dog.p)<1.86

func pet() -> void:
	if not dog_near(G.player.p): return
	if G.perros.has_biscuits():
		G.ask(null,Loc.t("n_croqueta"),Loc.t("gc_puppy"),[[Loc.t("gc_pet"),_pat.bind(G.phase,false)],[Loc.t("gc_feed"),_pat.bind(G.phase,true)],[Loc.t("moto_later"),_choose.bind(G.phase,"leave")]])
	else:
		_pat(G.phase,false)

func _pat(prior: String, feed: bool) -> void:
	G.phase = prior
	if not dog_near(G.player.p): return
	if feed:
		if not G.perros.has_biscuits(): return
		G.perros._use_biscuit()
		G.perros.feed_count += 1
		G.stats.perros_galletas = int(G.stats.get("perros_galletas",0))+1
	else:
		G.perros.pet_count += 1
		G.perros._count("perros_acariciados",10,"perros_caricias")
		_daily("pet",5)
	G.comunidad.meet("croqueta")
	_daily("croqueta_biscuit" if feed else "croqueta_pet",5,"croqueta")
	G.perros._pop_heart(dog.d)
	G.perros._woof(dog.d,1.0,1.0)
	if tarde.walking:
		var ch = G.named.chiki
		if not G.paseos.corrillo_with(ch):
			ch.bark(Loc.t("chiki_croqueta")[int(feed)],3.4)
	elif not G.paseos.corrillo_with(n):
		n.bark(Loc.t("gc_biscuit" if feed else "gc_fat").pick_random(),3.4)

func _animate(dt: float, talking: bool) -> void:
	var eating: bool = G.clock>=14 and G.clock<16
	var k := clock*2.35
	var hand := Vector3(0.50+cos(k)*0.060,0.77+sin(k*2)*0.028,0.33+sin(k)*0.055)
	var taste := 0.0
	if eating:
		taste = smoothstep(0.22,0.92,sin(clock*2.1))
		hand = hand.lerp(Vector3(0.28,1.03,0.57),taste)
	# The gift pose controls both hands until the answer is dismissed.
	var receiving: bool = G.dlg!=null and G.dlg.get("from")==n and G.dlg.has("delivery")
	spoon.visible = not receiving and not n.phone and n.state not in ["down","fly"] and n.hand_at==null
	pan.simmer(clock,not eating and dish!=4)
	if talking:
		# Keep the paddle in his hand when he turns to chat.
		spoon.position = n._hr.position
		spoon.basis = Basis(Vector3.FORWARD,0.52)
		return
	n.h = lerp_angle(n.h,heading,1.0-exp(-dt*5))
	n._hr.position = hand
	spoon.position = hand
	var tip := Vector3(PAN_OFFSET.x+cos(k)*0.178,0.622,PAN_OFFSET.y+sin(k)*0.134)
	tip = tip.lerp(Vector3(-0.02,1.12,0.56),taste)
	var delta := tip-hand
	spoon.basis = Basis(Quaternion(Vector3.UP,delta.normalized())).scaled_local(Vector3(1,delta.length()/0.65,1))
	n.sync()

func _process(dt: float) -> void:
	if G.player==null or G.phase not in ["free","play","talking"] or G.paused or G.menu.visible or G.in_cutscene():
		return
	clock += dt
	_check -= dt
	if _check<=0:
		_check = 0.55
		schedule()
	if not _guests.is_empty(): _party_tick(dt)
	var close: bool = not n.away and not G.indoors and n.p.distance_squared_to(G.player.p)<75*75
	dog.visible = close
	pan.visible = close and _cooking()
	if crates!=null:
		crates.visible = close and venue=="mercao"
	if not close:
		tarde.tick(self,dt,false,true)
		return
	var chatting: bool = G.paseos.corrillo_with(n)
	var busy: bool = chatting or n.state in ["down","fly"] or G.talk_npc==n or G.dlg!=null or G._ask!=null
	tarde.tick(self,dt,true,busy)
	if _cooking():
		_animate(dt,busy)
	var goal: Vector2 = n.p+DOG_OFFSET.rotated(-heading)
	var watch: Vector2 = n.p+PAN_OFFSET.rotated(-heading) if _cooking() else n.p
	var p: Vector2 = G.player.p
	if tarde.walking:
		var ch = G.named.chiki
		# Follow her actual footsteps instead of cutting corners towards her next stop.
		dog.follow(dt,ch.p,ch.p,ch.p,true,false,1.58)
		return
	if tarde.sketching:
		goal = n.home+Vector2(0.35,-1.55)
		watch = G.named.chiki.p
	if dog.d.heart_t>0 or (not n.walker and G.player.look.get("mandil",-1)==Chara.GACHITAS and p.distance_to(n.p)<4.0 and G.paseos._clear(dog.p,p)):
		watch = p
		goal = p+p.direction_to(n.p)*0.88
	dog.follow(dt,n.p,goal,watch,n.walker,_cooking())
	if chatting and not tarde.together: _talking = true
	if busy: return
	if _talking:
		_talking = false
		_after = clock + 1.65
	if _after>0 and clock>_after:
		_after = -1
		n.bark(Loc.t("gc_bye"),3.2)
	if venue=="chiki":
		var ch = _chiki()
		if ch!=null and n.p.distance_to(ch.p)<2.6:
			n.h = lerp_angle(n.h,atan2(ch.p.x-n.p.x,ch.p.y-n.p.y),dt*4)
	if _cooking() and not tarde.together and clock>=_line_at and n.p.distance_squared_to(p)<14*14 and not n.is_barking():
		_line_at = clock+randf_range(24,41)
		var lines: Array = Loc.t("gc_cries" if venue=="mercao" else "gachitas_aparte")
		n.bark(String(lines[_line%lines.size()]).replace("{plato}",recipe()),3.5)
		_line += 1
