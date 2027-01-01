extends RefCounted

## No somos nadie. Save the next meeting, never a camera or a borrowed actor.
const Parts = preload("res://scripts/parts.gd")
const Cr = preload("res://scripts/creator.gd")
const Jersey = preload("res://scripts/camiseta_angelus.gd")
const Stops := ["plaza","centro","estacion","cementerio"]
const NPC = preload("res://scripts/npc.gd")
var G
var n
var original := {}
var post := {}
var trail: Array[Vector2] = []
var scene: Node3D
var cast := {}
var hidden := []
var old_cam
var player_shown := true
var ui_shown := true
var phase := "free"
var at: Vector2
var along: Vector2
var front: Vector2
var script_lines := []
var index := 0
var remaining := 0.0
var ending := ""
var last
var action := ""
var elapsed := 0.0

func _init(game):
	G = game

func restore() -> void:
	Loc.resucitado = G.stats.get("nadie_fin","")=="c"

func active() -> bool:
	return G.side!=null and G.side.get("id")=="nadie"

func done() -> bool:
	return G.stats.has("nadie_fin")

func available() -> bool:
	return G.stats.has("nadie_paso") or G.stats.get("angelus_respuestas",{}).size()>=5

func givers(free_hands: bool) -> Array:
	if not free_hands or done() or not available() or G.chavisca or G.coop or MapData.town!="": return []
	var a = G.named.get("angelus")
	if a==null or a.away or G.eventos.keeper_at("angelus"): return []
	return [a]

func start(previous: String) -> void:
	n = G.named.angelus
	phase = previous
	G.talk_npc = n
	G.say(n.shown_name(),Loc.t("ns_again" if G.stats.has("nadie_paso") else "ns_start"),n.voice,_join,n)

func _back() -> void:
	G.talk_npc = null
	G.phase = phase
	G.comunidad.talk_over()

func _join() -> void:
	_back()
	if G.side!=null or done(): return
	G.side = {"id":"nadie","stage":"","who":"angelus"}
	G.fiesta.pensador.reset()
	G.paseos.interrupt(n)
	G.paseos.horarios.clear(n.id)
	# If we met downstairs at La Kueva he has no street walk to give back.
	if not G.paseos.out(n):
		post = {"p":n.p,"h":n.h,"y":n.y,"still":n.still}
	G.paseos.settle(n)
	n.still = true
	n.home = n.p
	n.tick_bark(30.0)
	original = n.look_data.duplicate()
	var look := original.duplicate()
	look.top = Jersey.INCOGNITO
	n.set_look(look)
	n.look_data = look
	trail.clear()
	G.hud.show_card(Loc.t("ns_title"),"")
	_step(G.stats.get("nadie_paso",Stops[0]))

func _step(stage: String) -> void:
	G.side.stage = stage
	G.stats.nadie_paso = stage
	G.marcas.sync_hours()
	show()
	G._save(G.save_si)

func objective() -> String:
	if done(): return Loc.t("log_done")
	if not active(): return Loc.t("ns_available")
	return Loc.t("ns_obj_"+str(G.stats.get("nadie_paso",Stops[0])))

func destination() -> Vector2:
	match G.side.stage:
		"plaza": return G.world.plaza.spot(24.0,26.0)
		"centro": return Vector2(78.8,559.4)
		"estacion": return G.world.estacion.map_at(13.45,5.25)
	return G.luto.cm.map_at(89.5,120.0)

func show() -> void:
	if not active() or scene!=null: return
	G.hud.set_objective(G._tag(),objective())
	G.set_target(destination(),true)

func _follow(pp: Vector2) -> void:
	if n.state not in ["walk","idle"] or G.in_car!=null: return
	# Keep control after getting back on his feet or cancelling a previous walk.
	if n.walker: G.paseos.settle(n)
	n.still = true
	var dist: float = n.p.distance_to(pp)
	if dist>23.0 and not G.watching_spawn(n.p):
		# The player may have driven across town, or just come out of the club.
		var behind := Vector2(sin(G.player.h),cos(G.player.h))*1.65
		for i in 8:
			var spot := pp-behind.rotated(PI*i/4.0)
			if absf(MapData.foot(spot)-MapData.foot(pp))<0.24 and G.paseos._clear(pp,spot):
				G.paseos._put(n,spot)
				n.home = n.p
				trail.clear()
				return
	if dist<1.85:
		trail.clear()
		n.home = n.p
		return
	if trail.is_empty() or trail.back().distance_to(pp)>0.88:
		trail.append(pp)
	while trail.size()>1 and (trail.size()>22 or n.p.distance_to(trail.front())<0.7):
		trail.pop_front()
	n.home = trail.front()

func tick(pp: Vector2) -> void:
	if G.indoors or G.cine_lock or G.dlg!=null or G._ask!=null or G.comida.faint!=null: return
	_follow(pp)
	if G.in_car!=null or G.phone_call!=null or G.police.chasing or not G.sitting.is_empty(): return
	if n.state not in ["walk","idle"] or pp.distance_to(destination())>2.65 or n.p.distance_to(pp)>5.5: return
	phase = G.phase
	G.phase = "talking"
	G.set_target(null,false)
	if G.side.stage=="cementerio":
		var options := []
		for code in ["a","b","c"]:
			options.append([Loc.t("ns_choose_"+code),_open.bind(code)])
		G.ask(n,n.shown_name(),Loc.t("ns_choice"),options)
	else:
		_open("")

func abort() -> void:
	if not active(): return
	_close()
	G.side = null
	G.set_target(null,false)
	if is_instance_valid(n):
		n.set_look(original)
		n.look_data = original
		n.home = n.p
		n.still = false
		if not post.is_empty():
			n.still = post.still
			n.h = post.h
			n.y = post.y
			n.home = post.p
			G.paseos._put(n,post.p)
			n.away = not G.fiesta._down
			n.visible = not n.away
		elif G.paseos.out(n):
			G.paseos.stroll(n,n.p,G.paseos.SHOP_R)
	post.clear()
	n = null
	G.marcas.sync_hours()

func _finish() -> void:
	if not active() or done() or ending not in ["a","b","c"]: return
	G.stats.nadie_fin = ending
	G.stats.erase("nadie_paso")
	restore()
	abort()
	G.add_pc(5,true)
	G.folk.add("angelus",10)
	var own: Array = G.armario_owned()["15"]
	if Cr.incognito_index not in own: own.append(Cr.incognito_index)
	G._refresh_counts()
	G.chismes.mission_over("nadie")
	if not G.diario.has_issue("nadie"): G.diario.publish("nadie")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
	Sfx.jingle([523,659,784,1047],0.1)

# The neighbours in the tableaux are stand-ins. Their shifts, their routes and
# their own missions should still be where we left them when the camera cuts back.
func _actor(id: String,x: float,z: float,turn: float) -> void:
	var a = NPC.new()
	a.id = id
	if id=="player":
		a.look_data = G.player.look.duplicate()
	elif id=="angelus":
		a.look_data = (original if ending=="a" else n.look_data).duplicate()
	elif id.begins_with("vecina"):
		a.look_data = G.luto._look(false)
	elif G.named.has(id):
		a.look_data = G.named[id].look_data.duplicate()
	else:
		a.look_data = preload("res://scripts/centro_dia_sala.gd").TABLE_LOOKS[id].duplicate()
	a.collision_layer = 0
	a.collision_mask = 0
	scene.add_child(a)
	a.setup(a.look_data)
	a.h = atan2(front.x,front.y)+turn
	_place(a,x,z)
	a.sync()
	cast[id] = a

func _place(a,x: float,z: float) -> void:
	a.p = at+along*x+front*z
	a.global_position = MapData.at(a.p,MapData.foot(a.p)-MapData.height(a.p))

# A twenty-euro wreath on a folding stand, just in front of the chapel.
func _flowers() -> void:
	var stand := Node3D.new()
	scene.add_child(stand)
	stand.global_position = MapData.at(at-along*1.52-front*2.39)
	stand.rotation.y = atan2(front.x,front.y)
	for sign in [-1,1]:
		var leg := Parts.part("box",0x593921,Vector3(sign*0.2,0.89,0),Vector3(0.048,1.82,0.05))
		leg.rotation.z = sign*0.22
		stand.add_child(leg)
	var centre := Vector3(0,1.39,0.05)
	for i in 20:
		var theta := TAU*i/20.0
		var petal := Vector3(sin(theta),cos(theta),0)
		var sprig := Parts.part("ball",0x275738 if i%2 else 0x397541,centre+petal*0.52,Vector3(0.17,0.22,0.115))
		sprig.rotation.z = 0.6-theta
		stand.add_child(sprig)
		var pos := centre+petal*0.5+Vector3(0,0,0.106)
		stand.add_child(Parts.part("ball",0xc42e43 if i%4 in [0,1] else 0xfff6dc,pos,Vector3(0.106,0.11,0.085)))
		stand.add_child(Parts.part("ball",0xffc448,pos+Vector3(0,0,0.072),Vector3(0.04,0.042,0.026)))
	for sign in [-1,1]:
		var ribbon := Parts.part("box",0x34273d,centre+Vector3(sign*0.12,-0.73,0.17),Vector3(0.14,0.62,0.023))
		ribbon.rotation.z = sign*0.37
		stand.add_child(ribbon)
		stand.add_child(Parts.part("ball",0x493856,centre+Vector3(sign*0.12,-0.47,0.21),Vector3(0.14,0.095,0.05)))
	Parts.merge_under(stand)

func _open(code: String) -> void:
	if not active(): return
	G.talk_npc = null
	ending = code
	at = destination()
	along = Vector2.RIGHT
	match G.side.stage:
		"centro": along = Vector2(0.31,-0.95).normalized()
		# Look down the platform. Facing the bays puts the camera inside the ticket office.
		"estacion": along = G.world.estacion.EV
		"cementerio": along = G.luto.cm.ex
	front = Vector2(-along.y,along.x)
	scene = Node3D.new()
	G.add_child(scene)
	old_cam = G.cam_fixed
	player_shown = G.player.visible
	G.player.hide()
	ui_shown = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	G.hud.hide_answers()
	for label in G.floats:
		if label.visible:
			hidden.append(label)
			label.hide()
	G.hud.toast("")
	G.hud.card_box.clear()
	for entity in G.npcs + G.cars:
		if not is_instance_valid(entity) or not entity.visible: continue
		var d: Vector2 = entity.p-at
		if entity==n or (absf(d.dot(along))<4.8 and d.dot(front)>-3.5 and d.dot(front)<9.0):
			hidden.append(entity)
			entity.hide()
	var focus := MapData.at(at,1.43)
	var eye := focus+Vector3(front.x*6.8,1.66,front.y*6.8)
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	_actor("player",-2.85,1.05,1.92)
	if code=="":
		_actor("angelus",-1.78,0.78,1.14)
		match G.side.stage:
			"plaza":
				_actor("chiki",0.48,-0.15,0.87)
				_actor("gachitas",2.0,-0.05,-1.0)
				_lines("ns_plaza",["chiki","gachitas","angelus","chiki","angelus"])
			"centro":
				_actor("facundo",0.0,0.0,0.78)
				_actor("raimundo",1.33,-0.64,-0.54)
				_actor("solteron",2.57,0.36,-1.2)
				_lines("ns_centro",["solteron","raimundo","facundo","raimundo","angelus"])
			"estacion":
				_actor("tiburcia",0.2,0.25,1.0)
				_actor("vecina1",1.48,-0.6,0.1)
				_actor("vecina2",2.65,0.34,-1.24)
				_lines("ns_estacion",["tiburcia","vecina1","vecina2","vecina1","vecina2","angelus","tiburcia"])
	else:
		_flowers()
		_actor("tiburcia",-1.96,-0.31,0.8)
		_actor("vecina1",1.29,0.88,0.44)
		_actor("vecina2",2.29,-0.38,-0.94)
		_actor("solteron",3.15,0.98,-1.66)
		_actor("angelus",-0.52,0.73,0.93)
		_lines("ns_acto",["tiburcia","vecina1"])
		_memory()
		match code:
			"a": _lines("ns_a",["player","angelus","vecina2","tiburcia"])
			"b": _lines("ns_b",["vecina2","angelus","solteron","angelus"])
			"c":
				script_lines.append(["angelus","","salir"])
				_lines("ns_c",["angelus","vecina1","vecina2","tiburcia","angelus","angelus"])
	index = 0
	_next()

func _lines(key: String,actors: Array) -> void:
	var lines: Array = Loc.t(key)
	for i in actors.size():
		script_lines.append([actors[i],lines[i],"panic" if key=="ns_c" and i==0 else ""])

func _memory() -> void:
	# Quote the actual answer, even after changing language or reloading a save.
	var history: Dictionary = G.stats.get("angelus_respuestas",{})
	var latest := -1
	var quote := ""
	var question := ""
	for id in history:
		var record: Array = history[id]
		var q = Loc.t("an_q_"+str(id))
		if q is Array and int(record[2])>=latest:
			latest = int(record[2])
			question = q[0][0]
			quote = q[1+int(record[0])][0]
	script_lines.back()[1] = script_lines.back()[1]%question
	if quote!="":
		script_lines.append(["vecina1",Loc.t("ns_quote")%quote,""])
		script_lines.append(["angelus",Loc.t("ns_stolen"),"aside" if ending=="c" else ""])

func _next() -> void:
	if last!=null: last.tick_bark(30.0)
	if index==script_lines.size():
		_close()
		if ending!="": _finish()
		else: _step(Stops[Stops.find(G.side.stage)+1])
		return
	var line: Array = script_lines[index]
	index += 1
	var speaker = cast[line[0]]
	action = line[2]
	elapsed = 0.0
	if action=="salir":
		remaining = 1.65
		_place(speaker,3.2,-4.5)
		speaker.set_look(original)
		speaker.show()
		return
	if speaker.id=="tiburcia": speaker.wave_left = 1.45
	last = speaker
	remaining = clampf(1.0+String(line[1]).length()*0.047,2.1,6.6)
	speaker.bark(line[1],remaining)
	speaker._label.width = 530
	speaker._label.pixel_size = 0.0068
	speaker._label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	speaker._label.position.y = 2.1*speaker.size
	if action=="aside": remaining = maxf(remaining,3.6)

func advance() -> void:
	if elapsed<0.35 or action in ["salir","aside"]: return
	if action=="panic" and elapsed<1.32: return
	remaining = 0.0

func animate(dt: float) -> void:
	if scene==null or G.paused: return
	elapsed += dt
	remaining -= dt
	for a in cast.values():
		var walk: bool = (a==cast.angelus and action in ["aside","salir"]) or (a.id=="solteron" and action=="panic")
		a.anim(walk,dt,3.2 if walk else 0.0)
		if a.wave_left>0.0:
			a.wave_left = maxf(0.0,a.wave_left-dt)
			a.wave_pose()
		a.sync()
	var star = cast.angelus
	if action=="aside" and elapsed>1.3:
		var t := smoothstep(1.3,3.55,elapsed)
		var x := -0.52-2.7*smoothstep(0.25,0.72,t)
		var z := 0.73-2.06*minf(1.0,t*3.0)-3.7*smoothstep(0.72,1.0,t)
		_place(star,x,z)
		star.h = atan2(front.x,front.y)-2.65
		if t>=1.0: star.hide()
	elif action=="salir":
		var t := minf(1.0,elapsed/1.65)
		_place(star,3.2-3.47*smoothstep(0.32,1.0,t),-4.5+4.38*minf(1.0,t*1.26))
		star.h = atan2(front.x,front.y)-sin(t*PI)*1.3
	elif action=="panic":
		var t := smoothstep(0.0,0.22,elapsed)
		var reach := 0.43+0.22*t
		var lift := 0.68+t*(0.45+0.08*sin(11.0*elapsed))
		star._hl.position = Vector3(-reach,lift,0.18)
		star._hr.position = Vector3(reach,lift,0.18)
		cast.vecina1.vis.rotation.x = -0.9*smoothstep(0.22,0.68,elapsed)
		cast.solteron.h = atan2(front.x,front.y)+1.2
		_place(cast.solteron,3.15+elapsed*3.4,0.98+elapsed*1.24)
		if elapsed>1.3: cast.solteron.hide()
	if remaining<=0.0: _next()

func _close() -> void:
	if scene==null: return
	scene.hide()
	scene.queue_free()
	scene = null
	last = null
	cast.clear()
	script_lines.clear()
	G.cam_fixed = old_cam
	G.player.visible = player_shown
	G.hud.play_ui.visible = ui_shown
	for entity in hidden:
		if is_instance_valid(entity) and (not entity is NPC or not entity.away): entity.show()
	hidden.clear()
	_back()
