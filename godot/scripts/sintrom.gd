extends RefCounted
## Chapter 15. The invitation, endorsements and each finished shift survive leaving town.
const Hall = preload("res://scripts/verbena_sintrom.gd")
const PanelFiesta = preload("res://scripts/panel_sintrom.gd")
const PARTNERS := ["paca","asuncion","arturito","felipe","venancio"]
const GAMES := ["baile","barra","ropero"]
const VOTES := ["pocha","petanca","tute","perchos","bingo"]
const ACTIVE := ["fiesta","gusano","abrigo"]
const SPOTS := {"baile":Vector2(0,6.6),"barra":Vector2(-7.3,12.5),"ropero":Vector2(7.25,3.35)}
var G
var panel
var scene
var fixed := false
var previous := []
var beams := []
var last_guide := ""
var doorway
var couple := []
var _outing_tick := 0.0


func _init(game) -> void:
	G = game
	panel = PanelFiesta.new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	if G.world.cuevas!=null and G.world.cuevas.dentro!=null:
		var room = G.world.cuevas.dentro
		for id in ["bego","manolo"]:
			var look: Dictionary = Hall.BEGO if id=="bego" else Hall.MANOLO
			var n = G._make_npc(id,look.duplicate(),"adult_f" if id=="bego" else "adult_m",room.INSIDE+SPOTS.ropero)
			n.still = true
			n.away = true
			n.hide()
			couple.append(n)

# They live here even before Cavernas reopens. The set and rooftop have their own actors.
func couple_tick(dt: float) -> void:
	if couple.is_empty() or G.phase not in ["free","play"] or G.paused or G.clock_frozen() or fixed: return
	_outing_tick -= dt
	if _outing_tick>0: return
	_outing_tick = 0.5
	var room = G.world.cuevas.dentro
	var free: bool = G.clock>=9 and G.clock<18
	for n in couple:
		if n.id=="bego" and G.descansemos!=null and G.descansemos.staged: continue
		G.mostrador.street_guest(n,room,free,G.inside_of==room.azotea)

func meet(id: String) -> void:
	G.comunidad.meet(id)
	G.folk.greet(id,G.day_n)

func reset() -> void:
	panel.close()
	release()
	_clear()
	last_guide = ""

func available() -> bool:
	return G.stats.get("mazo","")=="done" and not G.chavisca and not G.coop and (G.viaje==null or not G.viaje.visiting())

func stage() -> String:
	return String(G.stats.get("sintrom","llamada")) if available() else ""

func done() -> bool:
	return stage()=="done"

func active() -> bool:
	return stage() not in ["","llamada","done"]

func supports() -> Array:
	var votes: Array = G.stats.get("sin_apoyos",[]).duplicate()
	var cards: Dictionary = G.stats.get("noria_partidas",{})
	for id in VOTES:
		var ok := int(cards.get(id,[0])[0])>0
		match id:
			"pocha": ok = ok or G.folk.trust("asuncion")>=25
			"petanca": ok = int(G.stats.get("petanca",0))>=2 or not G.stats.get("petanca_juegos",{}).is_empty() or G.folk.trust("arturito")>=25
			"tute": ok = ok or int(G.stats.get("noria_hermanos",0))>=2 or G.folk.trust("facundo")>=25 or G.folk.trust("raimundo")>=25
			"perchos": ok = int(G.stats.get("perchos_partidas",0))>0 or G.folk.trust("felipe")>=25
			"bingo": ok = ok or int(G.stats.get("noria_hermanos",0))>=4
		if ok and id not in votes:
			votes.append(id)
	return votes

func support(id: String) -> void:
	if stage()!="apoyos" or id not in VOTES:
		return
	var votes: Array = G.stats.get("sin_apoyos",[])
	if id in votes:
		return
	votes.append(id)
	G.stats.sin_apoyos = votes
	G.hud.toast(Loc.t("sin_vote")+"  %d/3"%mini(3,supports().size()),3.5)
	G._save(G.save_si)

func shifts() -> Array:
	return G.stats.get("sin_turnos",[])

func afternoon() -> bool:
	var st := stage()
	return (st in ACTIVE or (st=="done" and (G.weekday==6 or int(G.stats.get("sin_dia",-1))==G.day_n or G.stats.get("autos","")=="bego" or int(G.stats.get("autos_dia",-1))==G.day_n))) and G.clock>=18.0 and G.clock<23.0

func objective() -> String:
	var st := stage()
	if st in ["","done"]:
		return Loc.t("log_done")
	if st=="apoyos":
		return Loc.t("sin_return") if supports().size()>=3 else Loc.t("obj_sin_apoyos")+"  %d/3"%supports().size()
	if st=="obra" and G.world.cuevas.restored:
		return Loc.t("obj_sin_trato")
	if st in ACTIVE:
		if not afternoon():
			return Loc.t("sin_time")
		if st=="fiesta":
			var missing := PackedStringArray()
			for k in GAMES:
				if k not in shifts():
					missing.append(Loc.t("sin_"+k))
			return " · ".join(missing)
	return Loc.t("obj_sin_"+st)

func visit() -> Array:
	var st := stage()
	if st in ["","done","llamada"]:
		return []
	if st in ["centro","apoyos"]:
		var day = G.world.centro_dia.dentro
		return [objective(),day.ORIGIN+Vector2(0,3.8) if G.inside_of==day else day.door_out]
	var club = G.world.cuevas.dentro
	if G.inside_of in [club,club.azotea] and st in ACTIVE:
		for k in GAMES:
			if st=="fiesta" and k not in shifts():
				return [objective(),club.INSIDE+SPOTS[k]]
		return [objective(),club.INSIDE+SPOTS.ropero]
	return [objective(),G.fiesta.fix_spot()]

func _morning() -> bool:
	return stage()=="llamada" and G.day_n>int(G.stats.get("mazo_dia",-1)) and G.clock>=8 and G.clock<14

func _save() -> void:
	G._save(G.save_si)
	G._show_step()

func advance(st: String) -> void:
	release()
	G.stats.sintrom = st
	_save()

func _clear() -> void:
	if is_instance_valid(scene):
		scene.hide()
		scene.queue_free()
	scene = null

func _free() -> bool:
	return G.phase in ["free","play"] and G.side==null and not G.cine_lock and G.in_car==null and G.dlg==null and G._ask==null and G.phone_call==null and G.sitting.is_empty() and not G.in_mission()

func tick(dt: float) -> void:
	couple_tick(dt)
	var st := stage()
	if st=="":
		if scene!=null:
			_clear()
		return
	if _morning() and _free() and not G.llamadas.pending("paca"):
		G.llamadas.ring({"npc":"paca","lines":"sin_call","plain":true,"free_hands":true,
			"valid":_morning,"after":advance.bind("centro")})
	if active() and _free():
		var guide := objective()+str(G.indoors)
		if guide!=last_guide:
			last_guide = guide
			G._show_step()
	if st=="obra" and G.world.cuevas.restored and _free():
		advance("trato")
	var day = G.world.centro_dia.dentro
	var room = G.world.cuevas.dentro
	var key := ""
	if G.indoors:
		if G.inside_of==day and st in ["centro","apoyos"]:
			key = "centro"
		elif G.inside_of in [room,room.azotea] and (st in ACTIVE or st=="done"):
			if afternoon():
				key = "tarde"
			elif st=="done" and G.fiesta.open():
				key = "noche"
	if not fixed and ((scene==null and key!="") or (scene!=null and scene.kind!=key)):
		_clear()
		if key!="":
			scene = Hall.new()
			var parent = day if key=="centro" else room
			parent.add_child(scene)
			scene.build(self,key)
	if is_instance_valid(scene):
		if st=="fiesta" and scene.kind=="tarde" and not G.stats.get("sin_visita",false) and shifts().is_empty() and _free() and not fixed and not G.menu.visible and not G.map_open:
			_tour(0)
		scene.animate(dt)
		if st=="gusano" and scene.kind=="tarde" and _free() and not fixed:
			_incident()

# First afternoon only. Three moving shots, paced by the ordinary dialogue controls.
func _tour(i: int) -> void:
	if i==3:
		G.escenas.end()
		release()
		G.stats.sin_visita = true
		_save()
		return
	var room = G.world.cuevas.dentro
	var shots := [
		[Vector3(-4.9,2.36,12.7),Vector3(-7.55,2.34,16.46),Vector3(-10.2,1.85,17.95),Vector3(-10.4,2.14,21.48),3.6],
		[Vector3(-3.9,1.86,5.28),Vector3(-3.15,1.78,5.75),Vector3(-2.05,1.27,8.4),Vector3(-2.05,1.27,8.4),1.6],
		[Vector3(5.15,2.25,15.45),Vector3(9.84,3.44,18.05),Vector3(9.8,1.7,22.72),Vector3(10.48,0.82,23.55),2.8]
	]
	var shot: Array = shots[i]
	for k in 4:
		shot[k] = room.to_global(shot[k])
	frame(shot[0],shot[2],54.0)
	var paca := i==1
	G.escenas.talk(Loc.t("n_paca" if paca else "n_ezequiel"), [Loc.t("sin_visita")[i]],
		"old_f" if paca else "adult_m", [shot], _tour.bind(i+1))
	# Paca's stand-in is on the dance floor. Ezequiel speaks off camera.
	G.dlg["from"] = scene.cast.paca if paca else null

func here() -> String:
	if not _free() or not available():
		return ""
	var st := stage()
	if not G.indoors:
		if st=="trato" and G.player.p.distance_to(G.fiesta.fix_spot())<4.2:
			return "trato"
		if st in ACTIVE and G.clock<18 and G.player.p.distance_to(G.fiesta.fix_spot())<4.2:
			return "wait"
		if done() and int(G.stats.get("sin_bego",0))==1 and G.world.cuevas.on_roof(G.player.p) and G.player.p.distance_to(G.world.cuevas.dentro.azotea.door_out)>2.0:
			return "foto"
		return ""
	if not is_instance_valid(scene) or (scene.get_parent()!=G.inside_of and G.inside_of!=G.world.cuevas.dentro.azotea):
		return ""
	if scene.kind=="centro":
		if G.player.p.distance_to(G.inside_of.ORIGIN+Vector2(0,3.8))<1.6:
			return st
		return ""
	if st!="done" and not afternoon():
		return ""
	if "vasile" in scene.cast and G.player.p.distance_to(G.world.cuevas.dentro.INSIDE+Vector2(5.5,8))<1.6:
		return "again"
	for k in GAMES:
		if st=="abrigo" and k!="ropero":
			continue
		if G.player.p.distance_to(G.world.cuevas.dentro.INSIDE+SPOTS[k])<2.1:
			return "abrigo" if st=="abrigo" else k
	return ""

func prompt() -> String:
	var key := here()
	if key in ["centro","apoyos"]:
		return Loc.t("sin_committee")
	return Loc.t("sin_"+key)

func release() -> void:
	if is_instance_valid(doorway):
		doorway.queue_free()
		doorway = null
	if fixed:
		for beam in beams:
			if is_instance_valid(beam): beam.show()
		beams.clear()
		G.cam_fixed = null
		G.cam_pos = previous[0]
		G.cam_look = previous[1]
		G.cam.global_transform = previous[2]
		G.cam.fov = previous[3]
		G.player.visible = previous[4]
		fixed = false

func frame(eye: Vector3,target: Vector3,zoom := 46.0) -> void:
	if not fixed:
		previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.player.visible]
		fixed = true
		var room = G.world.cuevas.dentro
		if G.inside_of in [room,room.azotea]:
			for node in room.lasers+[G.entradas,G.beacon]:
				if node.visible:
					beams.append(node)
					node.hide()
			for h in room.heads:
				if h.beam.visible:
					beams.append(h.beam)
					h.beam.hide()
	G.player.hide()
	G.cam_fixed = [eye,target]
	G.cam_pos = eye
	G.cam_look = target
	G.cam.global_position = eye
	G.cam.fov = zoom
	G.cam.look_at(target)

func _appointment() -> void:
	var room = G.world.cuevas
	var origin: Vector2 = G.fiesta.fix_spot()
	var dir: Vector2 = (origin-room.dentro.door_out).normalized()
	doorway = Node3D.new()
	G.add_child(doorway)
	doorway.global_position = Vector3(origin.x,MapData.height(origin),origin.y)
	doorway.rotation.y = atan2(dir.x,dir.y)
	var fair = preload("res://scripts/feria_mazo.gd")
	fair.guest(doorway,"ezequiel",Vector3(-0.77,0,-0.65),0.38,G.fiesta.EZEQUIEL_LOOK)
	fair.guest(doorway,"paca",Vector3(0.77,0,-0.65),-0.38,G.named.paca.look_data)
	frame(doorway.to_global(Vector3(0,1.58,3.8)),doorway.to_global(Vector3(0,1.08,-0.65)))
	_choose("ezequiel","count",[["thirty",_deal],["alive",_deal]])

func speaker(id: String):
	if is_instance_valid(doorway) and doorway.has_node(id):
		return doorway.get_node(id)
	if is_instance_valid(scene) and id in scene.cast:
		return scene.cast[id]
	return G.named.get(id)

func _lines(list: Array,finish: Callable) -> void:
	if list.is_empty():
		finish.call()
		return
	var pair: Array = list.pop_front()
	var id: String = pair[0]
	if pair[1]=="worm":
		scene.worm = true
	var who = speaker(id)
	var title: String = {"asuncion":"Asunción la Malfollá","arturito":"Arturito el Bolas"}.get(id,Loc.t("n_"+id))
	var voice := "old_f" if id in ["paca","asuncion","josefa"] else ("adult_f" if id=="bego" else ("adult_m" if id in ["ezequiel","alcalde"] else "old_m"))
	G.say(title,Loc.t("sin_"+pair[1]),voice,_lines.bind(list,finish),who)

func _choose(id: String,line: String,opts: Array) -> void:
	var before: String = G.phase
	var buttons := []
	for opt in opts:
		buttons.append([Loc.t("sin_"+opt[0]),_pick.bind(before,opt[1])])
	G.ask(speaker(id),Loc.t("n_"+id),Loc.t("sin_"+line),buttons)

func _pick(old: String,next: Callable) -> void:
	G.phase = old
	next.call()

func interact() -> void:
	var k := here()
	if k in ["ropero","abrigo"]: meet("bego")
	match k:
		"centro":
			scene.shot("centro")
			_lines([["paca","grant"],["alcalde","museum"],["asuncion","plough"],["arturito","ambiente"],["felipe","which"],["arturito","nice"],["paca","votes"]],_meeting)
		"apoyos":
			if supports().size()>=3:
				_approved()
			else:
				panel.open("apoyos")
		"trato":
			_appointment()
		"wait":
			_choose("paca","wait_q",[["yes",_wait],["later",release]])
		"baile","barra","ropero":
			if k=="barra" and not G.stats.get("sin_bar_aprendida",false) and "barra" not in shifts() and not done():
				scene.shot("barra")
				_lines([["ezequiel","bar_intro"]],_open_bar)
			elif k=="ropero" and stage()=="fiesta" and k not in shifts():
				scene.shot("ropero")
				_lines([["bego","forty"]],panel.open.bind("ropero"))
			elif k=="ropero" and done() and int(G.stats.get("sin_bego",0))!=3:
				_bego()
			else:
				panel.open(k)
		"abrigo":
			scene.shot("ropero")
			_lines([["bego","check"],["paca","mink"],["bego","fan"]],panel.open.bind("abrigo"))
		"again":
			_lines([["arturito","grass"],["vasile","tiles"]],release)
		"foto":
			_photo()

func _open_bar() -> void:
	G.stats.sin_bar_aprendida = true
	_save()
	panel.open("barra")

func _meeting() -> void:
	advance("apoyos")
	panel.open("apoyos")

func _approved() -> void:
	_lines([["paca","enough"]],advance.bind("trato" if G.world.cuevas.restored else "obra"))

func _deal() -> void:
	_lines([["ezequiel","drink"],["paca","ice"],["ezequiel","booked"]],advance.bind("fiesta"))

func _wait() -> void:
	G.set_time(18.0)
	G.world.cuevas.set_open(true)
	G.fiesta.sync(true)
	_save()

func complete(key: String,score: int,mode: int) -> void:
	var records: Dictionary = G.stats.get("sin_records",{})
	var tag := key+str(mode)
	records[tag] = maxi(score,int(records.get(tag,0)))
	G.stats.sin_records = records
	if key=="barra":
		G.money += score
		G._refresh_counts()
	if key=="baile" and done() and score>=panel.rival():
		G.stats.sin_copas = int(G.stats.get("sin_copas",0))+1
		G.add_pc(1,true)
	if key=="baile" and score>=75:
		var own: Dictionary = G.armario_owned()
		var model: int = preload("res://scripts/creator.gd").OPTIONS[G.ROPA]["values"].find(23)
		if model>=0 and not G.stats.get("sin_premio",false):
			if model not in own[str(G.ROPA)]:
				own[str(G.ROPA)].append(model)
			G.stats.tintes[G._dye_key(G.ROPA,model)] = own[str(G.ROPA_COLOUR)].duplicate()
			G.stats.sin_premio = true
	if stage()=="fiesta" and key not in shifts():
		G.stats.sin_turnos = shifts()+[key]
		if shifts().size()==3:
			G.stats.sintrom = "gusano"
	_save()

func _incident() -> void:
	scene.fallen()
	scene.shot("gusano")
	_lines([["paca","dead"],["asuncion","air"],["venancio","size"],["josefa","shame"],["genaro","worm"]],_stand)

func _stand() -> void:
	scene.stand()
	advance("abrigo")

func found() -> void:
	scene.shot("ropero")
	_lines([["bego","maruja"],["bego","benidorm"],["paca","silence"]],_finish)

func _finish() -> void:
	release()
	if stage()!="abrigo":
		return
	G.stats.sintrom = "done"
	G.stats.sin_dia = G.day_n
	G.add_pc(5,true)
	G.diario.publish("sintrom")
	G.chismes.mission_over("sintrom")
	G._mission_done()
	_save()

func photo_done() -> bool:
	return done() and int(G.stats.get("sin_bego",0))==3

func photo_active() -> bool:
	return done() and int(G.stats.get("sin_bego",0)) in [1,2]

func photo_objective() -> String:
	return Loc.t(["sin_ropero","sin_roof","sin_snapshot","log_done"][clampi(int(G.stats.get("sin_bego",0)),0,3)])

func _bego() -> void:
	scene.shot("ropero")
	var n := int(G.stats.get("sin_bego",0))
	if n==0:
		_choose("bego","favor",[["photo_job",_errand],["ropero",panel.open.bind("ropero")]])
	elif n==1:
		_choose("bego","roof",[["ropero",panel.open.bind("ropero")],["later",release]])
	else:
		_lines([["bego","thanks"]],_gift)

func _errand() -> void:
	G.stats.sin_bego = 1
	_save()
	_lines([["bego","roof"]],release)

func _photo() -> void:
	panel.open("foto")

func snapshot() -> void:
	meet("manolo")
	G.stats.sin_bego = 2
	G.hud.toast(Loc.t("sin_snapshot"),3)
	_save()

func _gift() -> void:
	G.chismes.mission_over("bego")
	G.stats.sin_bego = 3
	G.add_pc(2,true)
	release()
	_save()

func rooftop() -> Node3D:
	var spot := Node3D.new()
	G.add_child(spot)
	spot.global_position = G.player.global_position
	spot.rotation.y = G.player.h
	var actors = preload("res://scripts/feria_mazo.gd")
	actors.guest(spot,"Bego",Vector3(-0.49,0,0),PI,Hall.BEGO)
	actors.guest(spot,"Marido",Vector3(0.52,0,0),PI,Hall.MANOLO)
	frame(spot.to_global(Vector3(0,1.63,-4.8)),spot.to_global(Vector3(0,1.04,0)))
	return spot
