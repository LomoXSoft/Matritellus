extends RefCounted
## Chapter 14. Only confirmed clues advance the save. The actual town owns the renovation.
const Feria = preload("res://scripts/feria_mazo.gd")
const PanelMazo = preload("res://scripts/mazo_panel.gd")
const CAST := {"r":["Reme la Taquillera","old_f"],"m":["Modesto el Chato","old_m"],"n":["Nico el Quiebros","adult_m"]}
const LINES := {
	"inicio": [["j","mazo_d_inicio_0"]],
	"cuenta": [["j","mazo_d_cuenta_0"]],
	"deuda": [["j","mazo_d_deuda_0"]],
	"callar": [["j","mazo_d_callar_0"]],
	"luto": [["j","mazo_d_luto_0"]],
	"paca": [["p","mazo_d_paca_0"]],
	"seguro": [["p","mazo_d_seguro_0"]],
	"cojera": [["p","mazo_d_cojera_0"]],
	"pie": [["p","mazo_d_pie_0"]],
	"reme": [["r","mazo_d_reme_0"]],
	"ayuda": [["r","mazo_d_ayuda_0"]],
	"luego": [["r","mazo_d_luego_0"]],
	"sombra": [["r","mazo_d_sombra_0"]],
	"obra": [["r","mazo_d_obra_0"]],
	"piedra": [["r","mazo_d_piedra_0"]],
	"sol": [["r","mazo_d_sol_0"]],
	"familia": [["n","mazo_d_familia_0"],["r","mazo_d_familia_1"],["n","mazo_d_familia_2"],["r","mazo_d_familia_3"],["m","mazo_d_familia_4"],["r","mazo_d_familia_5"],["m","mazo_d_familia_6"],["n","mazo_d_familia_7"],["m","mazo_d_familia_8"],["n","mazo_d_familia_9"],["m","mazo_d_familia_10"],["n","mazo_d_familia_11"],["m","mazo_d_familia_12"],["n","mazo_d_familia_13"],["m","mazo_d_familia_14"]],
	"fecha": [["r","mazo_d_fecha_0"]],
	"traer": [["r","mazo_d_traer_0"]],
	"misa": [["n","mazo_d_misa_0"],["m","mazo_d_misa_1"],["n","mazo_d_misa_2"],["m","mazo_d_misa_3"],["n","mazo_d_misa_4"],["m","mazo_d_misa_5"]],
	"ensayo": [["m","mazo_d_ensayo_0"],["n","mazo_d_ensayo_1"],["m","mazo_d_ensayo_2"],["n","mazo_d_ensayo_3"]],
	"falta": [["n","mazo_d_falta_0"]],
	"padre": [["m","mazo_d_padre_0"],["n","mazo_d_padre_1"],["m","mazo_d_padre_2"],["n","mazo_d_padre_3"],["m","mazo_d_padre_4"]],
	"final": [["n","mazo_d_final_0"]],
	"funda": [["n","mazo_d_funda_0"],["m","mazo_d_funda_1"]],
	"marca": [["r","mazo_d_marca_0"]],
	"peso": [["r","mazo_d_peso_0"]],
	"dos": [["r","mazo_d_dos_0"]],
	"hielo": [["r","mazo_d_hielo_0"]],
	"noche": [["r","mazo_d_noche_0"]],
	"salida": [["r","mazo_d_salida_0"]],
	"entrega": [["j","mazo_d_entrega_0"],["r","mazo_d_entrega_1"],["j","mazo_d_entrega_2"],["r","mazo_d_entrega_3"],["j","mazo_d_entrega_4"],["r","mazo_d_entrega_5"],["j","mazo_d_entrega_6"],["r","mazo_d_entrega_7"],["j","mazo_d_entrega_8"],["r","mazo_d_entrega_9"],["j","mazo_d_entrega_10"]],
}
var G
var panel
var fair
var layout := ""
var fixed := false
var was_visible := true
var delay := 0.0
var waiting := ""
var delivery
var saved_eye: Vector3
var saved_focus: Vector3

func _init(game) -> void:
	G = game
	panel = PanelMazo.new()
	G.hud.root.add_child(panel)
	panel.setup(self)

func reset() -> void:
	if panel.visible:
		panel.close()
	_release()
	waiting = ""
	layout = ""
	banter.stop()
	if is_instance_valid(fair):
		fair.queue_free()
	fair = null

func available() -> bool:
	return G.stats.get("trapos","")=="done" and not G.chavisca and not G.coop and (G.viaje==null or not G.viaje.visiting())

func stage() -> String:
	return String(G.stats.get("mazo","josefa")) if available() else ""

func done() -> bool:
	return stage()=="done"

func active() -> bool:
	return stage() not in ["","josefa","done"]

func objective() -> String:
	return Loc.t("log_done" if done() else "obj_mazo_"+stage())

func _person() -> String:
	match stage():
		"josefa","entrega": return "josefa"
		"paca": return "paca"
	return ""

func givers(free_hands: bool) -> Array:
	var id := _person()
	return [G.named[id]] if free_hands and id!="" and G.named.has(id) else []

func place(st: String) -> Vector2:
	var ring = G.world.toros
	match st:
		"obra": return G.arreglos.spot("toros")
		"ensayo","final","done": return ring.spot(7,11.45)
		"padre": return ring.spot(-13.78,6.42)
		"maquina": return ring.spot(23.7,19.5)+Vector2(3.0,1.63).rotated(-0.88)
		"salida": return ring.spot(23.7,19.5)+Vector2(0,4.7).rotated(-0.88)
	return ring.spot(23.7,19.5)+Vector2(0,2.4).rotated(-0.88)

func visit() -> Array:
	var st := stage()
	if st in ["","done"]:
		return []
	var id := _person()
	if id!="":
		var n = G.named.get(id)
		return [objective(),n.p,n] if n!=null else []
	return [objective(),place(st)]

func _ready_to_talk() -> bool:
	return G.phase in ["play","free"] and G.side==null and not G.indoors and not G.cine_lock and G.in_car==null and G.dlg==null and G.phone_call==null and G._ask==null and not G.in_mission()

func near() -> bool:
	var st := stage()
	if st in ["","obra","josefa","paca","entrega"] or not _ready_to_talk() or not is_instance_valid(fair) or not fair.visible:
		return false
	return G.player.p.distance_to(place(st))<2.35

func prompt() -> String:
	match stage():
		"maquina": return Loc.t("obj_mazo_maquina")
		"salida": return Loc.t("obj_mazo_salida")
		"done": return Loc.t("mazo_go")
		"ensayo","final": return CAST.n[0]
		"padre": return CAST.m[0]
	return CAST.r[0]

func _arrange() -> void:
	var st := stage()
	var open: bool = G.world.toros.restored
	var key := st+str(open)
	if fair==null:
		fair = Feria.new()
		G.add_child(fair)
		fair.build(G.world.toros)
	if key!=layout:
		banter.stop()
		fair.arrange(st,open)
		fair.post.visible = st!="obra"
		fair.post.position = Vector3(place(st).x-fair.position.x,2.8,place(st).y-fair.position.z)
		fair.post.text = "◆  "+prompt()
		layout = key
	fair.visible = true
	fair.post.visible = not fixed and not panel.visible and st!="obra" and G.player.p.distance_to(place(st))<27

const TRAINING_CHAT := [["n","m","pase_carro"]]
const BOX_OFFICE_CHAT := [["r","n","taquilla_quiebro"]]
var banter = preload("res://scripts/corrillos.gd").Seated.new()

func tick(dt: float) -> void:
	var st := stage()
	if st=="" or _person()!="" or G.indoors or G.world.toros==null:
		if fair!=null:
			banter.stop()
			fair.hide()
		return
	if st=="obra" and G.world.toros.restored and G.inaug.stage=="" and _ready_to_talk():
		_advance("entradas")
		return
	if G.player.p.distance_to(G.world.toros.O)<88.0:
		_arrange()
		if st in ["entradas","ensayo","done"] and not fixed and not panel.visible and waiting=="" and _ready_to_talk():
			banter.tick(dt,G,fair.people,BOX_OFFICE_CHAT if st=="entradas" else TRAINING_CHAT)
		else:
			banter.stop()
	elif fair!=null:
		banter.stop()
		fair.hide()
	if waiting!="" and _ready_to_talk() and not G.paused and not G.menu.visible:
		delay -= dt
		if delay<=0 or G.player.p.distance_to(place("reme"))>3.9:
			waiting = ""
			_say(["sombra"] if G.world.toros.restored else ["sombra","obra"],_release)

func _advance(st: String) -> void:
	_release()
	G.stats.mazo = st
	G._save(G.save_si)
	G._show_step()
	layout = ""

func _release() -> void:
	if fixed:
		G.cam_fixed = null
		G.cam_pos = saved_eye
		G.cam_look = saved_focus
		G.cam.global_position = saved_eye
		if saved_eye.distance_to(saved_focus)>0.01:
			G.cam.look_at(saved_focus)
		G.player.visible = was_visible
		fixed = false
	if is_instance_valid(delivery):
		delivery.queue_free()
	delivery = null

func _shot(eye: Vector3,focus: Vector3) -> void:
	if not fixed:
		was_visible = G.player.visible
		saved_eye = G.cam_pos
		saved_focus = G.cam_look
	fixed = true
	G.player.visible = false
	if fair!=null:
		fair.post.hide()
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.look_at(focus)

func _booth() -> void:
	_shot(fair.booth.to_global(Vector3(2.55,2.05,4.55)),fair.booth.to_global(Vector3(0,0.83,0.52)))

func _speaker(code: String):
	if is_instance_valid(delivery) and delivery.people.has(code):
		return delivery.people[code]
	if code=="j" or code=="p":
		return G.named["josefa" if code=="j" else "paca"]
	return fair.people[code] if fair!=null and fair.visible else null

func _names(code: String) -> Array:
	if CAST.has(code):
		return CAST[code]
	var npc = G.named["josefa" if code=="j" else "paca"]
	return [npc.shown_name(),npc.voice]

func _say(keys: Array,finish: Callable) -> void:
	var lines := []
	for key in keys:
		lines.append_array(LINES[key])
	_line(lines,finish)

func _line(lines: Array,finish: Callable) -> void:
	if lines.is_empty():
		finish.call()
		return
	var row: Array = lines.pop_front()
	var id: String = row[0]
	if Feria.NEIGHBOURS.has(id):
		G.folk.amistad.encounter(Feria.NEIGHBOURS[id])
	var who := _names(id)
	match row[1]:
		"mazo_d_familia_3":
			fair.people.n.hide()
			_shot(fair.booth.to_global(Vector3(-3.15,1.69,0.8)),fair.booth.to_global(Vector3(0.25,1.10,0.57)))
		"mazo_d_familia_5":
			fair.people.m.create_tween().tween_property(fair.people.m,"position",fair.booth.transform*Vector3(0.97,0,1.65),0.45)
		"mazo_d_familia_6":
			fair.people.n.show()
			fair.people.m.rotation.y = fair.booth.rotation.y-1.42
			_shot(fair.booth.to_global(Vector3(0,1.85,5.0)),fair.booth.to_global(Vector3(0,0.91,1.0)))
		"mazo_d_entrega_2":
			var treadle: Tween = delivery.pedal.create_tween().set_loops(5)
			treadle.tween_property(delivery.pedal,"rotation:x",0.31,0.17)
			treadle.tween_property(delivery.pedal,"rotation:x",-0.24,0.17)
	G.say(who[0],Loc.t(row[1]),who[1],_line.bind(lines,finish),_speaker(id))

func _choice(code: String,question: String,a: String,yes: Callable,b: String,no: Callable) -> void:
	var old: String = G.phase
	G.ask(_speaker(code),_names(code)[0],question,[
		[Loc.t("mazo_"+a),_pick.bind(old,yes)],[Loc.t("mazo_"+b),_pick.bind(old,no)]])

func _pick(old: String,next: Callable) -> void:
	G.phase = old
	next.call()

func _question(code: String,key: String,a: String,yes: Callable,b: String,no: Callable) -> void:
	_choice(code,Loc.t(LINES[key][0][1])[0],a,yes,b,no)

func talk(n) -> bool:
	if G.side!=null or n.id=="" or n.id!=_person():
		return false
	match stage():
		"josefa":
			G.hud.show_card(Loc.t("mazo_title"),"")
			_say(["inicio"],panel.open.bind("recibos"))
		"paca":
			_ask_paca()
		"entrega":
			delivery = Feria.new()
			G.add_child(delivery)
			delivery.global_position = n.global_position+Vector3.UP*65
			delivery.sewing_room(n.look_data)
			_shot(delivery.to_global(Vector3(0.1,2.06,4.29)),delivery.to_global(Vector3(0,0.89,0.32)))
			_say(["entrega"],_finish)
		_: return false
	return true

func _ask_paca() -> void:
	var finish := _advance.bind("reme")
	_question("p","paca","pedal",_say.bind(["seguro","pie"],finish),"limp",_say.bind(["cojera","pie"],finish))

func interact() -> void:
	if not near() or waiting!="":
		return
	match stage():
		"reme":
			_booth()
			_say(["reme"],_offer)
		"entradas":
			_booth()
			_say(["piedra"],panel.open.bind("entradas"))
		"ensayo","final":
			var st := stage()
			_shot(fair.to_global(Vector3(8,2.18,14.2)),fair.to_global(Vector3(6.7,0.84,10)))
			_say([st],panel.open.bind(st))
		"padre":
			_shot(fair.to_global(Vector3(-10.7,2.35,4.35)),fair.to_global(Vector3(-13.55,0.79,7.45)))
			_say(["padre"],_advance.bind("final"))
		"maquina":
			panel.open("maquina")
		"salida":
			_shot(fair.booth.to_global(Vector3(-1.35,1.9,6.31)),fair.booth.to_global(Vector3(0,0.85,3.35)))
			_say(["salida"],_advance.bind("entrega"))
		"done":
			var old: String = G.phase
			G.ask(_speaker("n"),CAST.n[0],Loc.t("mazo_repeat"),[
				[Loc.t("mazo_contest"),_pick.bind(old,panel.open.bind("libre"))],
				[Loc.t("mazo_practice"),_pick.bind(old,panel.open.bind("practica"))],
				[Loc.t("mazo_endless"),_pick.bind(old,panel.open.bind("racha"))],
				[Loc.t("mazo_later"),_pick.bind(old,_release)]])

func _offer() -> void:
	_question("r","ayuda","yes",_accept,"later",_say.bind(["luego"],_release))

func _accept() -> void:
	G.stats.mazo_previa = G.world.toros.restored
	_advance("entradas" if G.stats.mazo_previa else "obra")
	waiting = "sombra"
	delay = 1.65

func _calendar() -> void:
	# Reme says why she leaves: the machine has to stay in the story during the ring scenes.
	var next := _say.bind(["traer"],_advance.bind("ensayo"))
	_question("r","fecha","calendar",_say.bind(["misa"],next),"start",next)

func _weight() -> void:
	var finish := _advance.bind("salida")
	_question("r","peso","who",_say.bind(["dos","noche"],finish),"foot",_say.bind(["hielo","noche"],finish))

func solved(mode: String) -> void:
	match mode:
		"recibos":
			var next := _advance.bind("paca")
			_question("j","cuenta","debt",_say.bind(["deuda","luto"],next),"silence",_say.bind(["callar","luto"],next))
		"entradas":
			_booth()
			_say(["sol","familia"] if G.stats.get("mazo_sol",false) else ["familia"],_calendar)
		"ensayo":
			_arrange()
			_say(["falta"],_advance.bind("padre"))
		"final":
			_arrange()
			_say(["funda"],_advance.bind("maquina"))
		"maquina":
			_booth()
			_say(["marca"],_weight)
		"libre","practica","racha":
			for id in Feria.NEIGHBOURS.values():
				G.folk.amistad.encounter(id,true)
			_release()

func _finish() -> void:
	if stage()!="entrega":
		return
	_release()
	G.stats.mazo = "done"
	G.stats.mazo_dia = G.day_n
	G.add_pc(5)
	G.hud.stamp(Loc.t("stamp_done"))
	G.diario.publish("mazo")
	G.chismes.mission_over("mazo")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
	layout = ""
