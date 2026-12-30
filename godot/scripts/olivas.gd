extends RefCounted
## Chapter 17. The phone, Eusebio and the kiosk all book the same working day.
const FieldPanel = preload("res://scripts/panel_olivas.gd")
const PRICE := 45
const ICON := '<path d="M56 202 Q122 122 199 55" stroke="#573e2e" fill="none" stroke-width="14"/><path d="M116 142 Q46 128 34 47 Q121 76 116 142 M147 108 Q156 26 225 28 Q203 101 147 108" fill="#6d973f" stroke="#fffbea" stroke-width="6"/><ellipse cx="92" cy="170" rx="39" ry="48" fill="#414032" stroke="white" stroke-width="6"/><ellipse cx="165" cy="153" rx="39" ry="49" fill="#98a336" stroke="#fffbea" stroke-width="6"/><circle cx="151" cy="133" r="10" fill="#e1e991"/><circle cx="80" cy="151" r="10" fill="#b9ad86"/>'
const Zone = preload("res://scripts/zona_actividad.gd")
var zone: Zone
var G
var panel
var previous := ""
var last := ""

func _init(game) -> void:
	G = game
	panel = FieldPanel.new()
	G.hud.root.add_child(panel)
	panel.setup(self)

func reset() -> void:
	panel.close()
	last = ""
	if zone != null:
		zone.ready_today = false
		zone.hide()

func available() -> bool:
	return G.stats.get("archivo_maruja","")=="done" and not G.chavisca and not G.coop and MapData.town=="" and (G.viaje==null or not G.viaje.visiting())

func done() -> bool:
	return G.stats.get("olivas","")=="done"

func active() -> bool:
	return available() and not done()

func stage() -> String:
	if not available(): return ""
	if G.stats.has("ol_turno"): return "resume"
	if done(): return "done"
	if not G.stats.has("olivas"): return "call"
	return "start" if owns() else "shop"

func owns() -> bool:
	return G.stats.get("ol_hato",false)

func ready() -> bool:
	return available() and G.phase in ["play","free"] and G.side==null and not G.in_mission() and not G.cine_lock and G.in_car==null and not G.recadera.riding and G.dlg==null and G._ask==null and G.phone_call==null and G.sitting.is_empty() and G.comida.faint==null and not G.motin.busy() and not G.player.is_knocked()

func marker():
	# Preparation, the title and other towns may never tick this activity.
	# Allocate the marker and its meshes only when we can attach it.
	if zone == null and G.places.has("kiosk") and MapData.town == "":
		var point := MapData.poi("Kiosko")
		var curb: Vector2 = G._pavement(point)
		var outward: Vector2 = G.places.kiosk.p.direction_to(curb)
		zone = Zone.new()
		zone.setup(G,curb+outward*1.52,false,ICON)
	return zone.p if zone != null else null

func tick() -> void:
	if zone == null and marker() == null: return
	zone.update_marker(G,available(),ready())
	var k := stage()
	if last!=k and ready():
		last = k
		G._show_step()

func objective() -> String:
	return Loc.t("ol_"+stage()) if stage() not in ["done",""] else Loc.t("log_done")

func visit() -> Array:
	if not active() and not G.stats.has("ol_turno"): return []
	var target = G.world.real_paso.door_tienda if stage()=="shop" else marker()
	return [objective(),target] if target != null else []

func at_shop() -> bool:
	return ready() and not G.indoors and not owns() and G.world.real_paso!=null and G.player.p.distance_to(G.world.real_paso.door_tienda)<2.4

func shop() -> void:
	if not G.world.real_paso.open_at(G.weekday,G.clock):
		G.hud.toast(Loc.t("ol_hours"),5)
		return
	panel.open("shop")

func buy() -> void:
	if owns() or G.money<PRICE: return
	G.money -= PRICE
	# El Hato also sells the kit before the first conversation at the kiosk.
	if not G.stats.has("olivas"):
		G.stats.olivas = "hato_primero"
	G.stats.ol_hato = true
	G._refresh_counts()
	panel.close()
	G._save(G.save_si)
	G._show_step()
	if G.stats.get("agenda_llamada",false):
		G.hud.toast(Loc.t("ol_owned"),4)
	else:
		G.hud.toast("%s\n%s → %s → %s" % [Loc.t("ol_owned"),Loc.t("m_comunidad"),Loc.t("com_folk").capitalize(),G.comunidad.name_of("eusebio")],5)

func meet(n) -> void:
	previous = G.phase
	G.ask(n,n.shown_name(),Loc.t("ol_ask"),[
		[Loc.t("ol_game"),_pick.bind(offer)],
		[Loc.t("ol_chat"),_pick.bind(G._chat.bind(n,G.steps[G.si]))],
		[Loc.t("ol_later"),_pick.bind(_dismiss)]])

func _pick(cb: Callable) -> void:
	G.phase = previous
	cb.call()

func _dismiss() -> void:
	G.talk_npc = null

func use_stop() -> void:
	if ready(): dial("kiosk")

func dial(source := "agenda") -> void:
	if G.paused: G._close_pause()
	G.menu.close()
	if not ready():
		G.hud.toast(Loc.t("log_not_now"),3)
		return
	if source=="agenda":
		G.stats["agenda_llamada"] = true
	var greeting := "ol_booth" if source=="booth" else "ol_ring"
	# Keep Eusebio on the line for the whole conversation, including Paca's note.
	G.phone_call = {"npc":"eusebio","lines":greeting,"say":Loc.t(greeting)+_offer_lines(),"plain":true,"after":_end_offer}
	G._answer_call()

func _first_visit() -> bool:
	return G.stats.get("olivas","") in ["","hato_primero"]

func _offer_lines() -> Array:
	var lines := []
	if not owns():
		lines.append_array(Loc.t("ol_intro"))
	if _first_visit():
		if not owns() and not G.stats.get("agenda_llamada",false):
			lines.append(Loc.t("ol_toca"))
		lines.append_array(Loc.t("ol_no_coger"))
	return lines

func offer() -> void:
	var lines := _offer_lines()
	if lines.is_empty():
		_end_offer()
		return
	var who = G.named.eusebio
	G.say(who.shown_name(),lines,who.voice,_end_offer,who)

func _end_offer() -> void:
	_dismiss()
	if _first_visit():
		G.stats.olivas = "hato"
		G._save(G.save_si)
		G._show_step()
	if owns():
		panel.open("book")

func depart(level: int) -> void:
	if not owns() or not available(): return
	if G.indoors: G._use_door(false,G.inside_of)
	if not G.stats.has("ol_turno"):
		G.stats.slept_h = G.llamadas.now()
		G.day_n += 1
		G.weekday = (G.weekday+1)%7
		G.police.reset()
		G.set_time(7.5)
		G.stats.ol_turno = {"level":level if done() else 0,"seed":randi_range(0,100000),"part":0,
			"fruit":0,"floor":0,"trees":0,"mistakes":0,"clean":false,"role":0,"start_role":-1,
			"mixed":false,"supplied":true,"bonus":0,"meal":0,"route":false}
		G._save(G.save_si)
	panel.enter(G.stats.ol_turno.duplicate(true))

func checkpoint(state: Dictionary) -> void:
	G.stats.ol_turno = state.duplicate(true)
	G._save(G.save_si)

func suspend_day() -> void:
	panel.close()
	G.player.p = G.casa.out_spawn
	G.player.sync()
	G.player.reset_physics_interpolation()
	G._show_step()
	G.hud.toast(Loc.t("ol_checkpoint"),4)

func finish(s: Dictionary,pay: int,kilos: int) -> void:
	if not G.stats.has("ol_turno"): return
	var first := not done()
	G.stats.erase("ol_turno")
	G.stats.olivas = "done"
	var records: Dictionary = G.stats.get("ol_historial",{})
	var key := str(s.level)+"_"+str(s.start_role)
	if not s.mixed: records[key] = maxi(kilos,records.get(key,0))
	records[str(s.level)] = maxi(kilos,records.get(str(s.level),0))
	records.days = int(records.get("days",0))+1
	G.stats.ol_historial = records
	var earned: Array = G.stats.get("ol_logros",[])
	var all_four := true
	for i in 4:
		if not records.has("2_"+str(i)): all_four = false
	var checks := [true,kilos>=800,kilos>=1000,kilos==1200,s.level==2,s.level==2 and kilos>=1000,s.clean,not s.mixed and s.start_role==3 and s.supplied,s.mistakes==0,all_four]
	var unlock := ""
	for i in checks.size():
		if checks[i] and str(i) not in earned:
			earned.append(str(i))
			unlock = Loc.t("ol_badges")[i]
	G.stats.ol_logros = earned
	panel.close()
	G.set_time(20.0+minf(30.0,s.mistakes*3.0+s.trees*0.8)/60.0)
	G.player.p = G.casa.out_spawn
	G.player.h = G.casa.out_h
	G.player.velocity = Vector3.ZERO
	G.player.sync()
	G.player.reset_physics_interpolation()
	G.cam_yaw = G.player.h
	G.cam_look = G.player.global_position+Vector3.UP*1.3
	G.cam_pos = G.cam_look-Vector3(sin(G.player.h),0,cos(G.player.h))*5.0+Vector3.UP*2.5
	G.money += pay
	G._refresh_counts()
	if first:
		G.add_pc(5,true)
		G.diario.publish("olivas")
		G._input_lock = 0
		G.diario.tick()
		G.chismes.mission_over("olivas")
		G._mission_done()
	G._save(G.save_si)
	G._show_step()
	if unlock!="": G.hud.toast("★  "+unlock,4)
