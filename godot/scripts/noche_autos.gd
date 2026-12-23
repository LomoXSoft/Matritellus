extends RefCounted
## Las horas de la entrada son de aquella noche. El pueblo sigue con su propio reloj.
const RIDES := ["viaje1","viaje2","viaje3","viaje4"]
const FARES := [["josefa","paca"],["felipe","asuncion"],["alcalde","ecoletas"],["anselmo"]]
const TIMES := ["21:08","21:21","21:34","21:46"]
const AMOUNTS := ["9,00","8,50","7,00","4,50"]
const PICKUP := [-1,1343,1717,205]
const DROP := [1082,2400,1362,-1]
var G
var last := ""
var driving := false
var previous := []
var ring
var cast := {}
var cabin
var hid_ui := false
var dwell := 0.0

func _init(game) -> void:
	G = game

func available() -> bool:
	return G.olivas!=null and G.olivas.available() and G.olivas.done() and not G.stats.has("ol_turno")

func stage() -> String:
	return String(G.stats.get("autos","koke")) if available() else ""

func done() -> bool:
	return G.stats.get("autos","")=="done"

func active() -> bool:
	return available() and not done()

func at_rank() -> bool:
	return active() and not driving and stage()!="bego" and stage()!="reme"

func objective() -> String:
	var st := stage()
	if st in ["","done"]: return Loc.t("log_done")
	if driving: return _guide_text()
	if st in RIDES: return Loc.t("au_resume")% (RIDES.find(st)+1)
	return Loc.t("au_"+st)

func visit() -> Array:
	if not active(): return []
	if driving: return [objective(),G.side.to]
	match stage():
		"bego":
			var room = G.world.cuevas.dentro
			return [objective(),room.INSIDE+G.sintrom.SPOTS.ropero if G.inside_of==room else G.fiesta.fix_spot()]
		"reme": return [objective(),G.mazo.place("reme")]
	return [objective(),G.koke.n.p,G.koke.n]

func tick() -> void:
	if not active() or driving or not G.phase in ["free","play"] or G.side!=null: return
	var key := stage()+str(G.indoors)
	if key!=last and G.dlg==null and G._ask==null:
		last = key
		G._show_step()

func _advance(st: String) -> void:
	G.sintrom.release()
	G.mazo._release()
	G.stats.autos = st
	if st=="bego": G.hud.show_card(Loc.t("au_title"),"")
	if at_rank(): G.koke.sync_routine(true)
	G._save(G.save_si)
	last = ""
	G._show_step()

func here() -> String:
	if not active() or not G.olivas.ready(): return ""
	if at_rank() and not G.indoors and not G.koke.n.away and G.player.p.distance_to(G.koke.n.p)<2.1: return "koke"
	if stage()=="bego":
		if G.indoors:
			if G.sintrom.here()=="ropero": return "ropero"
		elif not G.fiesta.open() and G.clock<18 and G.player.p.distance_to(G.fiesta.fix_spot())<4.2:
			return "wait"
	if stage()=="reme" and not G.indoors and G.player.p.distance_to(G.mazo.place("reme"))<2.45 and is_instance_valid(G.mazo.fair):
		return "reme"
	return ""

func prompt() -> String:
	match here():
		"koke": return Loc.t("au_title")
		"wait": return Loc.t("sin_wait")
		"ropero": return Loc.t("au_counter")
	return G.mazo.CAST.r[0]

func meet() -> bool:
	if not at_rank() or not G.olivas.ready() or G.indoors: return false
	if stage()=="koke":
		_choice("koke","start",_say.bind("koke","secret",_advance.bind("bego")))
	elif stage()=="cuenta":
		_choice("koke","tax",_say.bind("koke","slip",_start))
	else:
		_choice("koke","again",_start)
	return true

func interact() -> void:
	match here():
		"koke": meet()
		"wait": _choice("bego","wait",G.sintrom._wait)
		"ropero":
			G.sintrom.scene.shot("ropero")
			_choice("bego","hanger",G.sintrom.panel.open.bind("resguardos"))
		"reme":
			G.mazo._booth()
			_choice("reme","ink",_say.bind("reme","realise",_open_ticket))

func matched() -> void:
	if stage()!="bego": return
	G.stats.autos_dia = G.day_n
	G.sintrom.scene.shot("ropero")
	_say("bego","raid",_advance.bind("reme"))

func _open_ticket() -> void:
	G.mazo._release()
	G.sintrom.panel.open("carreras")

func ticket() -> void:
	if stage()=="reme": _advance("cuenta")

func _person(id: String):
	if cast.has(id): return cast[id]
	if id=="reme": return G.mazo._speaker("r")
	if id=="bego": return G.sintrom.speaker(id)
	if driving: return null
	return G.named.get(id)

func _name(id: String) -> String:
	match id:
		"reme": return G.mazo.CAST.r[0]
		"bego": return "Bego la del Ropero"
		"asuncion": return "Asunción la Malfollá"
	return Loc.t("n_"+id)

func _voice(id: String) -> String:
	if id in ["josefa","paca","reme","asuncion"]: return "old_f"
	if id=="bego": return "adult_f"
	return "old_m" if id in ["felipe","anselmo"] else "adult_m"

func _say(id: String,key: String,after: Callable) -> void:
	G.say(_name(id),Loc.t("au_"+key),_voice(id),after,_person(id))

# The two replies alter one beat of dialogue, then rejoin the same clue.
func _choice(id: String,key: String,after: Callable) -> void:
	G.hud.card_box.hide()
	G.hud.toast_slot.hide()
	var a: Array = Loc.t("au_"+key)
	var buttons := []
	for i in 2:
		buttons.append([a[1+i],_picked.bind(G.phase,id,a[3+i],after)])
	G.ask(_person(id),_name(id),a[0],buttons)

func _picked(phase: String,id: String,answer: String,after: Callable) -> void:
	G.phase = phase
	G.say(_name(id),answer,_voice(id),after,_person(id))

func _start() -> void:
	if not at_rank() or G.side!=null: return
	var k = G.koke
	var c = k.car
	if stage()=="cuenta": _advance(RIDES[0])
	previous = [G.police.muted,c.unbreakable,k.n.away,k.n.visible]
	driving = true
	k.n.away = true
	k.n.hide()
	k._put(c,k.spot)
	c.repair()
	c.unbreakable = true
	if G.police.chasing or G.police.heat>0: G.police.reset()
	G.police.muted = true
	G.side = {"id":"autos","stage":"","to":k.spot}
	G.player.p = G._free_side(c)
	G.player.sync()
	G._enter_car(c)
	c.seat(k.n.look_data,1)
	_leg(RIDES.find(stage())!=0)

func _leg(pickup: bool) -> void:
	var i := RIDES.find(stage())
	var node: int = PICKUP[i] if pickup else DROP[i]
	var p: Vector2 = MapData.nodes[node] if node>=0 else MapData.nearest_road(G.HOME_DOOR).p
	G.side.stage = stage()+("_in" if pickup else "_out")
	G.side.to = p
	dwell = 0
	if is_instance_valid(ring): ring.queue_free()
	ring = G.koke._ring({"p":p},0xffbd47ff if pickup else 0x68e4d7ff)
	guide()
	G.koke._say(Loc.t("au_hints")[2*i+int(not pickup)],5.2)

func _guide_text() -> String:
	var i := RIDES.find(stage())
	return "%d/4  ·  %s  ·  %s €\n%s"%[i+1,TIMES[i],AMOUNTS[i],Loc.t("au_stops")[2*i+int(G.side.stage.ends_with("_out"))]]

func guide() -> void:
	if not driving: return
	G.set_target(G.side.to,true)
	G.hud.set_objective(Loc.t("au_title"),_guide_text())

func drive(dt: float) -> void:
	if not driving: return
	if G.in_car!=G.koke.car:
		abort()
		return
	if G.dlg!=null or G._ask!=null or G.phone_call!=null or G.mending!=null: return
	var c = G.in_car
	if c.p.distance_to(G.side.to)>8 or c.vel.length()>2.7:
		dwell = 0
		return
	dwell += dt
	if dwell<0.32: return
	dwell = 0
	Sfx.beep(660,0.06,2,-16)
	if G.side.stage.ends_with("_in"):
		_leg(false)
		return
	c.set_speed(Vector2.ZERO)
	if is_instance_valid(ring): ring.hide()
	_memory(RIDES.find(stage()))

func _memory(i: int) -> void:
	G.set_target(null,false)
	G.koke._said_t = 0
	hid_ui = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	cabin = preload("res://scripts/recuerdo_taxi.gd").new()
	G.add_child(cabin)
	cabin.build(G,FARES[i],TIMES[i])
	cast = cabin.cast
	_line(i,0)

func _line(i: int,j: int) -> void:
	var rows: Array = Loc.t("au_ride"+str(i))
	if j>=rows.size():
		_next(i)
		return
	var id: String = FARES[i][j%2] if i<3 else ("koke" if j%2==0 else "anselmo")
	G.say(_name(id),rows[j],_voice(id),_line.bind(i,j+1),_person(id))

func _clear_memory(keep_hidden := false) -> void:
	if not keep_hidden and hid_ui:
		G.hud.play_ui.visible = not G.hud_hidden
		hid_ui = false
	if is_instance_valid(cabin):
		G.sintrom.release()
		cabin.queue_free()
	cabin = null
	cast = {}

func _next(i: int) -> void:
	_clear_memory(i+1==RIDES.size())
	if i+1<RIDES.size():
		_advance(RIDES[i+1])
		_leg(true)
	else:
		G.hud.fade.modulate.a = 1.0
		G.create_tween().tween_property(G.hud.fade,"modulate:a",0.0,0.42)
		_choice("koke","end",_say.bind("koke","seats",_finish))

func _release() -> void:
	_clear_memory()
	if is_instance_valid(ring): ring.queue_free()
	ring = null
	if not driving: return
	driving = false
	var k = G.koke
	G.police.muted = previous[0]
	k.car.unbreakable = previous[1]
	k.car.seat({},1)
	k.n.away = previous[2]
	k.n.visible = previous[3]
	k.n.sync()
	if G.side!=null and G.side.id=="autos": G.side = null
	previous.clear()

func reset() -> void:
	_release()
	last = ""

func abort() -> void:
	_release()
	G._show_step()
	G.hud.toast(Loc.t("au_resume")%(1+RIDES.find(stage())),4)

func _finish() -> void:
	if not driving or done(): return
	G.in_car.set_speed(Vector2.ZERO)
	G.hud.fade.modulate.a = 1.0
	G._exit_car()
	_release()
	G.koke._put(G.koke.car,G.koke.spot)
	G.create_tween().tween_property(G.hud.fade,"modulate:a",0.0,0.62)
	G.stats.autos = "done"
	G.stats.erase("autos_dia")
	G.add_pc(5,true)
	G.diario.publish("autos")
	G.chismes.mission_over("autos")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
