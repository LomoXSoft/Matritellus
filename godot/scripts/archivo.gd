extends RefCounted
## Chapter 16. The windows remain available as jobs after the introduction.
const SetPatio = preload("res://scripts/estudio_patio.gd")
const Post = preload("res://scripts/turnos_correa.gd")
const PatioPanel = preload("res://scripts/panel_archivo.gd")
const WINDOWS := ["","office","cartas","paquetes"]
const MIC := Vector2(0,7.65)
var G
var post
var panel
var scene
var hosts := []
var _walk_tick := 0.0
var previous := []
var last := ""

func _init(game) -> void:
	G = game
	post = Post.new(self)
	panel = PatioPanel.new()
	G.hud.root.add_child(panel)
	panel.setup(self)
	if G.world.juventud!=null and G.world.juventud.dentro!=null:
		var room = G.world.juventud.dentro
		for id in ["wences","justi"]:
			var look: Dictionary = SetPatio.WENCES if id=="wences" else SetPatio.JUSTI
			var n = G._make_npc(id,look.duplicate(),"adult_m" if id=="wences" else "adult_f",room.ORIGIN+MIC)
			n.still = true
			n.away = true
			n.hide()
			hosts.append(n)

# The set supplies its own actors. Their walks are independent of chapter 16.
func hosts_tick(dt: float) -> void:
	if hosts.is_empty() or G.phase not in ["free","play"] or G.paused or G.clock_frozen(): return
	_walk_tick -= dt
	if _walk_tick>0: return
	_walk_tick = 0.5
	var room = G.world.juventud.dentro
	var off_air: bool = G.clock>=8 and G.clock<16
	for n in hosts:
		if n.id=="justi" and G.descansemos!=null and G.descansemos.staged: continue
		G.mostrador.street_guest(n,room,off_air)

func reset() -> void:
	panel.close()
	release()
	clear()
	post.reset()
	last = ""

func available() -> bool:
	return G.stats.get("sintrom","")=="done" and not G.chavisca and not G.coop and (G.viaje==null or not G.viaje.visiting())

func stage() -> String:
	return String(G.stats.get("archivo_maruja","llamada")) if available() else ""

func active() -> bool:
	return stage() not in ["","llamada","done"]

func done() -> bool:
	return stage()=="done"

func morning() -> bool:
	return stage()=="llamada" and G.day_n>=int(G.stats.get("sin_dia",-2))+2 and G.weekday<5 and G.clock>=8 and G.clock<14

func advance(st: String) -> void:
	release()
	G.stats.archivo_maruja = st
	G._save(G.save_si)
	G._show_step()

func window(i: int) -> Dictionary:
	for w in G.world.correos.tienda.windows:
		if int(w.n)==i: return w
	return {}

func objective() -> String:
	var st := stage()
	if st in ["","done"]: return Loc.t("log_done")
	return Loc.t("obj_ar_"+st)

func visit() -> Array:
	if not active(): return []
	var st := stage()
	if st=="maruja":
		var m = G.named.maruja
		return [objective(),m.p,m]
	if st=="radio":
		var room = G.world.juventud.dentro
		return [objective(),room.ORIGIN+MIC if G.inside_of==room else room.door_out]
	var co = G.world.correos.tienda
	return [objective(),window(WINDOWS.find(st)).front if G.inside_of==co else co.door_out]

func clear() -> void:
	if is_instance_valid(scene):
		scene.hide()
		scene.queue_free()
	scene = null

func build(id: String) -> void:
	clear()
	if id=="": return
	scene = SetPatio.new()
	match id:
		"radio": G.world.juventud.dentro.add_child(scene)
		"office": G.world.correos.tienda.add_child(scene)
		"archive":
			G.add_child(scene)
			scene.position = Vector3(2480,84,-1640)
	scene.build(self,id)

func tick(dt: float) -> void:
	hosts_tick(dt)
	if G.world.correos==null or G.recadera.chechu==null: return
	if G.phase in ["free","play"] and not G.paused: post.walk(dt)
	if G.inside_of==G.casa and G.recadera.chechu.notices>0:
		G.hud.toast(Loc.t("ar_slips")%G.recadera.chechu.notices,4)
		G.recadera.chechu.clear_notices()
	if not available():
		if scene!=null: clear()
		return
	if morning() and G.sintrom._free() and not G.llamadas.pending("diurno") and not G.recadera.riding:
		G.llamadas.ring({"npc":"diurno","lines":"ar_call","plain":true,"free_hands":true,
			"valid":morning,"after":advance.bind("office")})
	if active() and G.sintrom._free():
		var key := stage()+str(G.indoors)
		if key!=last:
			last = key
			G._show_step()
	var id := ""
	if G.indoors and G.inside_of==G.world.correos.tienda and stage() not in ["llamada","office"]:
		id = "office"
	elif G.indoors and G.inside_of==G.world.juventud.dentro and stage() in ["radio","maruja","done"]:
		id = "radio"
	if previous.is_empty() and id!=("" if scene==null else scene.kind): build(id)
	if scene!=null: scene.tick(dt)

func here() -> String:
	if G.coop or G.in_car!=null or G.recadera.riding or not G.sitting.is_empty(): return ""
	var p: Vector2 = G.player.p
	if G.side!=null:
		if post.current()=="cartas" and p.distance_to(post.next)<3.0: return "drop"
		return ""
	if not available(): return ""
	if G.inside_of==G.world.correos.tienda and G.world.correos.is_open:
		var n := 0
		var distance := 2.0
		for w in G.inside_of.windows:
			var d := p.distance_to(w.front)
			if d<distance:
				distance = d
				n = w.n
		if n==1 and stage()=="office": return "office"
		if n==2 and stage() not in ["llamada","office"]: return "cartas"
		if n==3 and stage() not in ["llamada","office","cartas"]: return "paquetes"
	if G.inside_of==G.world.juventud.dentro and stage() in ["radio","maruja","done"] and p.distance_to(G.inside_of.ORIGIN+MIC)<2.05:
		return "radio"
	if stage()=="maruja" and not G.indoors and G.named.maruja.visible and p.distance_to(G.named.maruja.p)<2.9:
		return "maruja"
	return ""

func prompt() -> String:
	var k := here()
	if k in ["cartas","paquetes"]: return Loc.t("faena_title_"+k)
	return Loc.t("ar_p_"+k)

func frame(eye: Vector3,focus: Vector3,fov := 43.0) -> void:
	if previous.is_empty():
		previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.player.visible,G.beacon.visible]
	G.beacon.hide()
	G.hud.toast("")
	G.hud.card_box.hide()
	G.player.hide()
	aim(eye,focus,fov)

func studio_view() -> void:
	frame(scene.to_global(Vector3(0,1.87,4.45)),scene.to_global(Vector3(0,1.09,9.3)))

func aim(eye: Vector3,focus: Vector3,fov: float) -> void:
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.fov = fov
	G.cam.look_at(focus)

func release() -> void:
	if previous.is_empty(): return
	G.cam_fixed = null
	G.cam_pos = previous[0]
	G.cam_look = previous[1]
	G.cam.global_transform = previous[2]
	G.cam.fov = previous[3]
	G.player.visible = previous[4]
	G.beacon.visible = previous[5]
	previous.clear()
	if scene!=null and scene.kind=="archive": clear()

func speaker(id: String):
	if scene!=null and scene.cast.has(id): return scene.cast[id]
	if id=="salva": return post.salva
	if id=="chechu": return G.recadera.chechu.driver
	return G.named.get(id)

func lines(list: Array,finish: Callable) -> void:
	if list.is_empty():
		finish.call()
		return
	var pair: Array = list.pop_front()
	var id: String = pair[0]
	var voice := "adult_f" if id in ["justi","maruja","chechu"] else ("old_m" if id in ["diurno","nocturno"] else "adult_m")
	G.say(Loc.t("n_"+id),Loc.t("ar_"+pair[1]),voice,lines.bind(list,finish),speaker(id))

func choose(id: String,line: String,opts: Array) -> void:
	var buttons := []
	for opt in opts:
		buttons.append([Loc.t("ar_"+opt[0]),pick.bind(G.phase,opt[1])])
	G.ask(speaker(id),Loc.t("n_"+id),Loc.t("ar_"+line),buttons)

func pick(old: String,next: Callable) -> void:
	G.phase = old
	next.call()

func interact() -> void:
	var id := here()
	match id:
		"office":
			var clerk: String = G.cartas.on_duty(G.clock,true)
			var mail := [[clerk,clerk]]
			# Leave Salva's window as the last thing the player hears.
			if G.cartas.letters().is_empty() and G.cartas.can_send():
				mail.append([clerk,"personal_"+clerk])
			mail.append([clerk,"letters"])
			lines(mail,advance.bind("cartas"))
		"cartas","paquetes":
			if scene==null: build("office")
			var who := "salva" if id=="cartas" else "chechu"
			# The window uses a temporary actor, but it is the same neighbour.
			G.folk.amistad.encounter(who)
			if stage()!=id and not G.trabajos.hay_faena():
				G.say(Loc.t("n_"+who),Loc.t("faenas_no_hay"),"adult_m" if id=="cartas" else "adult_f")
				return
			var intro := [[who,id]] if stage()==id else [[who,"more_"+id]]
			lines(intro,choose.bind(who,"shift",[["yes",post.start.bind(id)],["no",release]]))
		"drop": post.deliver()
		"radio":
			if scene==null: build("radio")
			for n in hosts:
				G.comunidad.meet(n.id)
				G.folk.greet(n.id,G.day_n)
			studio_view()
			if G.rosco!=null and G.rosco.mic(self): return
			var intro := [["wences","welcome"],["justi","slow"],["maruja","oven"]] if stage()=="radio" else []
			lines(intro,choose.bind("wences","rules",[["play",panel.open.bind("quiz")],["no",release]]))
		"maruja":
			lines([["maruja","come"]],archive)

func result(score: int) -> void:
	G.stats.ar_best = maxi(score,G.stats.get("ar_best",0))
	if score>=6 and int(G.stats.get("ar_prize",-1))!=G.day_n:
		G.stats.ar_prize = G.day_n
		G.money += 50
		G._refresh_counts()
		G.hud.toast(Loc.t("ar_prize"),4)
	if stage()!="radio":
		release()
		G._save(G.save_si)
		return
	lines([["wences","twins"],["justi","impossible"],["maruja","hours"],["justi","proof"],["maruja","cord"]],advance.bind("maruja"))

func archive() -> void:
	build("archive")
	frame(scene.to_global(Vector3(0.12,1.66,-3.95)),scene.to_global(Vector3(0,1.27,0)))
	lines([["maruja","drawers"]],choose.bind("maruja","paper",[["yours",rub],["aunt_option",rub],["dots",rub]]))

func rub() -> void:
	lines([["maruja","missing"]],panel.open.bind("rub"))

func found() -> void:
	lines([["maruja","heart"],["maruja","bury"]],finish)

func finish() -> void:
	release()
	if stage()!="maruja": return
	G.stats.archivo_maruja = "done"
	G.add_pc(5,true)
	G.diario.publish("archivo")
	G.chismes.mission_over("archivo")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
