extends RefCounted
## Chapter 19, «Aquí no ha pasao ná» (guion/fable/mision_19.md, approved 25 Dec 2026). The mayor's minutes say the
## whole town sat in a council meeting that night. You go from door to door and show each neighbour the one paper that
## knocks their alibi down; the round ends in your own house, which the Paca opens with her key.
##   - one alibi, one paper: FALLS; the minutes, a paper that nearly does and any other each get an answer of their own;
##   - inside a day the stops are done in any order; nothing can be lost;
##   - «¿Quién entró primero?» comes by itself the first time you talk to somebody again after their stop.
## stats: coartadas = llamada > acta > ronda1 > noche > manana > alberto > ronda2 > paca > done; co_vistos (stops
## done), co_quien (who has answered the loose question), co_base and co_dia (the days the calls count from).
const Fair = preload("res://scripts/feria_mazo.gd")
const Papers = preload("res://scripts/panel_coartadas.gd")
const DAY1 := ["eco","asun","fel","ven"]
const DAY2 := ["eus","mar","jos"]
const NPC := {"eco":"ecoletas","asun":"asuncion","fel":"felipe","ven":"venancio","alb":"alberto","eus":"eusebio","mar":"maruja","jos":"josefa"}
## the papers of the bag (inventario.gd key_items) and the key of each one's name
const PAPERS := [["libreta_eufrasia","trapos_book"],["dibujo_mazo","mazo_draw"],["ficha_sintrom","sin_token"],
	["calco_maruja","ar_token"],["albaran_eufrasia","ol_old"],["entrada_autos","au_ticket"],
	["acta_coartadas","co_acta_name"],["reclamacion_coartadas","co_recl_name"]]
const FALLS := {"eco":["entrada_autos"],"asun":["entrada_autos"],"alb":["calco_maruja"],"eus":["albaran_eufrasia"],
	"mar":["reclamacion_coartadas"],"jos":["libreta_eufrasia","entrada_autos"]}
const NEAR := {"eco":["calco_maruja"],"asun":["calco_maruja"],"alb":["entrada_autos"],
	"eus":["calco_maruja","entrada_autos"],"mar":["calco_maruja","ficha_sintrom"],"jos":["calco_maruja"]}
const SIGNED := ["eus","jos"]                    # (they put their names to Alberto's sheet: an answer of their own to it)
const LOOSE := ["anselmo","koke"]                # (no alibi here: the question only, from the minutes on)
const ORDER := ["llamada","acta","ronda1","noche","manana","alberto","ronda2","paca","done"]
const PLAZA := Vector2(-2.6,1.4)                 # Alberto's place for his stop, from the Maruja's in the square
var G
var panel
var last := ""
var waited := {}                                 # (who has already said their «come back later» in this sitting)
var previous := []
var figure
var pot
var busy := false                                # (the scene of the house is on)
var _t := 0.0
const SEARCH_HINT_DELAY := 90.0
var _search := 0.0

func _init(game) -> void:
	G = game
	panel = Papers.new()
	G.hud.root.add_child(panel)
	panel.setup(self)

func reset() -> void:
	panel.close()
	_strike()
	last = ""
	_search = 0.0
	waited.clear()

func available() -> bool:
	return G.autos!=null and G.autos.available() and G.autos.done()

func stage() -> String:
	return String(G.stats.get("coartadas","llamada")) if available() else ""

func done() -> bool:
	return G.stats.get("coartadas","")=="done"

func active() -> bool:
	return stage() not in ["","llamada","done"]

func past(st: String) -> bool:
	return ORDER.find(String(G.stats.get("coartadas","llamada")))>=ORDER.find(st)

func seen() -> Array:
	return G.stats.get("co_vistos",[])

func asked() -> Array:
	return G.stats.get("co_quien",[])

## the stops still open now, in the order the objective lists them
func open_stops() -> Array:
	match stage():
		"ronda1": return DAY1.filter(func(id): return id not in seen())
		"alberto": return ["alb"]
		"ronda2": return DAY2.filter(func(id): return id not in seen())
	return []

func _morning(from: float,after: String) -> bool:
	return G.day_n>int(G.stats.get(after,G.day_n)) and G.clock>=from and G.clock<14.0

func _morning1() -> bool:
	return stage()=="llamada" and _morning(8.5,"co_base")

func _evening() -> bool:
	return stage()=="noche" and (G.day_n>int(G.stats.get("co_dia",G.day_n)) or G.clock>=19.0)

func _morning2() -> bool:
	return stage()=="manana" and _morning(9.0,"co_dia")

func _advance(st: String) -> void:
	G.stats["coartadas"] = st
	if st in ["noche","manana"]:
		G.stats["co_dia"] = G.day_n
	G._save(G.save_si)
	G._show_step()

func _ring(id: String,lines: String,valid: Callable,next: String) -> void:
	if G.phone_call!=null or G.llamadas.pending(id) or not G.named.has(id):
		return
	G.llamadas.ring({"npc":id,"lines":lines,"plain":true,"free_hands":true,"valid":valid,"after":_advance.bind(next)})

func tick(dt: float) -> void:
	if not available():
		return
	if not G.stats.has("co_base"):               # (the first look with the 18 done: the mayor rings the morning after)
		G.stats["co_base"] = G.day_n
	var st := stage()
	if st=="done" or busy or G.phase not in ["play","free"] or G.dlg!=null or G._ask!=null or G.cine_lock or G.side!=null or G.in_mission():
		return
	if _morning1():
		_ring("alcalde","co_call_alcalde",_morning1,"acta")
	elif _evening():
		_ring("paca","co_call_paca",_evening,"manana")
	elif _morning2():
		_ring("alberto","co_call_alberto",_morning2,"alberto")
	_t -= dt
	if _t<=0.0:
		_t = 1.0
		if st=="alberto":
			_put_alberto()
	var key := st+str(G.indoors)+str(seen().size())
	if key!=last and active():
		last = key
		_search = 0.0
		G._show_step()
	if st in ["ronda1","ronda2"]:
		_search_hint(dt)

## Seeing the tip during the signatures is not the same as ever marking a neighbour.
func _search_hint(dt: float) -> void:
	if G.stats.get("agenda_vecinos_senalado",false) or G.stats.get("co_pista_agenda",false):
		return
	if G.indoors or G.in_car!=null or G.recadera.riding or G.phone_call!=null or G.track_pick!="auto" or not G.comunidad.has_agenda():
		return
	_search += dt
	if _search<SEARCH_HINT_DELAY or G.hud.card_box.active or G.hud._toast_t>0.0:
		return
	_search = SEARCH_HINT_DELAY-1.0
	for n in givers(true):
		if not n.away and G.comunidad.met(n.id) and G.comunidad.in_guide(n.id) and G.player.p.distance_to(n.p)>6.0:
			G.stats["co_pista_agenda"] = true
			G._agenda_follow_hint()
			return

## Alberto in the square for his stop, as the station's door had him (plataforma.gd): put there when nobody sees it
func plaza_spot() -> Vector2:
	var m = G.named.get("maruja")
	return (m.home as Vector2)+PLAZA if m!=null else Vector2.ZERO

func _put_alberto() -> void:
	var a = G.named.get("alberto")
	if a==null or not is_instance_valid(a) or a.away or G.talk_npc==a or (G.dlg!=null and G.dlg.get("from")==a):
		return
	var at := plaza_spot()
	if at==Vector2.ZERO or (a.p as Vector2).distance_to(at)<2.0 or G.sees(a.p) or G.sees(at):
		return
	a.p = at
	a.sync()

# ---------------- who, where ----------------
func _npc(stop: String):
	var n = G.named.get(String(NPC.get(stop,stop)))
	return n if n!=null and is_instance_valid(n) else null

func _felipe_in() -> bool:
	var n = _npc("fel")
	return n!=null and G.perchos!=null and G.perchos.is_open() and not n.away      # (not «visible»: far away nobody is drawn)

func _name(who: String) -> String:
	var n = _npc(who)
	return n.shown_name() if n!=null else Loc.t("n_"+String(NPC.get(who,who)))

func _voice(who: String) -> String:
	var n = _npc(who)
	return String(n.voice) if n!=null else "old_f"

## who has something of this chapter for you now (marcas.gd: the green arrow; rondas.gd keeps them where they are)
func givers(free_hands: bool) -> Array:
	var out := []
	if not free_hands or not available():
		return out
	var ids := []
	match stage():
		"acta": ids = ["alcalde"]
		"paca": ids = ["paca"]
		_:
			for stop in open_stops():
				if stop=="asun" or (stop=="fel" and not _felipe_in()):
					continue
				ids.append(stop)
	for id in ids:
		var n = _npc(id)
		if n!=null:
			out.append(n)
	return out

func _line(stop: String) -> String:
	return Loc.t("co_obj_"+stop)

func objective() -> String:
	var st := stage()
	if st in ["","llamada","done"]:
		return Loc.t("log_done")
	match st:
		"acta": return Loc.t("co_obj_acta")
		"noche","manana": return Loc.t("co_obj_noche")
		"alberto": return Loc.t("co_obj_alb")
		"paca": return Loc.t("co_obj_paca")
	return "\n".join(open_stops().map(_line))

func _where(stop: String) -> Array:
	if stop=="asun":
		var room = G.world.centro_dia.dentro if G.world.centro_dia!=null else null
		if room==null or G.inside_of==room:
			return [null,null]
		return [room.door_out,null]
	if stop=="fel" and not _felipe_in():
		return [G.perchos.spot_throw() if G.perchos!=null else null,null]
	var n = _npc(stop)
	return [n.p,n] if n!=null else [null,null]

## [what the objective says, where the arrow goes, whom it follows]: with several stops open, the nearest
func visit() -> Array:
	if not active():
		return []
	var text := objective()
	match stage():
		"noche","manana": return [text,null]
		"acta": return [text]+_where("alcalde")
		"paca": return [text]+_where("paca")
	var best := [null,null]
	var near := INF
	for stop in open_stops():
		var w := _where(stop)
		if w[0]==null:
			continue
		var d: float = (G.player.p as Vector2).distance_to(w[0])
		if G.indoors or d<near:
			near = d
			best = w
			if G.indoors:
				break
	return [text]+best

# ---------------- talking ----------------
func _say(who: String,key: String,after = null,n = null) -> void:
	G.say(_name(who),Loc.t(key),_voice(who),after,n if n!=null else _npc(who))

## the two answers alter one beat, then the talk goes on (noche_autos.gd _choice)
func _choice(who: String,key: String,after: Callable,n = null) -> void:
	G.hud.card_box.hide()
	G.hud.toast_slot.hide()
	var a: Array = Loc.t(key)
	var buttons := []
	for i in 2:
		buttons.append([a[1+i],_picked.bind(G.phase,who,a[3+i],after,n)])
	G.ask(n if n!=null else _npc(who),_name(who),a[0],buttons)

func _picked(phase: String,who: String,answer: String,after: Callable,n) -> void:
	G.phase = phase
	G.say(_name(who),answer,_voice(who),after,n if n!=null else _npc(who))

func _can_ask(who: String) -> bool:
	if who in asked() or not available():
		return false
	if who in LOOSE:
		return past("ronda1")
	if who=="alcalde":
		return "eco" in seen()
	return who in seen()

func _question(who: String) -> bool:
	var list: Array = asked().duplicate()
	list.append(who)
	G.stats["co_quien"] = list
	G._save(G.save_si)
	var lines: Array = Loc.t("co_ask").duplicate()
	lines.append(Loc.t("co_%s_quien" % who))
	G.say(_name(who),lines,_voice(who),null,_npc(who))
	return true

func _once(who: String,key: String) -> bool:
	if waited.has(who):
		return false
	waited[who] = true
	_say(who,key)
	return true

## talked to in the street (game.gd talk_to, ahead of everybody else's talk): true if it was this chapter's
func talk(n) -> bool:
	if not available() or busy or G.side!=null or G.phase not in ["play","free"]:
		return false
	var st := stage()
	var id: String = n.id
	if id=="alcalde":
		if st=="acta":
			_say("alcalde","co_alcalde",_advance.bind("ronda1"))
			return true
		if _can_ask("alcalde"):
			return _question("alcalde")
		return st=="ronda1" and _once("alcalde","co_alcalde_wait")
	if id in LOOSE:
		return _can_ask(id) and _question(id)
	if id=="paca":
		if st=="paca":
			_say("paca","co_paca_door",_go_in)
			return true
		return st=="ronda2" and _once("paca","co_paca_wait")
	var stop := ""
	for k in NPC:
		if NPC[k]==id:
			stop = k
	if stop=="":
		return false
	if stop in open_stops():
		if stop=="fel" and not _felipe_in():
			return false
		_stop(stop)
		return true
	return _can_ask(stop) and _question(stop)

func _stop(stop: String) -> void:
	match stop:
		"fel": _say("fel","co_fel",_fall.bind("fel"))
		"ven": _choice("ven","co_ven",_say.bind("ven","co_ven_2",_fall.bind("ven")))
		_: _say(stop,"co_"+stop,panel.open.bind("show",stop))

## the Asunción only sits at the day centre's card table: her stop hangs from that table's menu (sobremesa.gd)
func asun_entry() -> bool:
	return available() and not busy and ("asun" in open_stops() or _can_ask("asun"))

func asuncion() -> void:
	if "asun" in open_stops():
		_stop("asun")
	elif _can_ask("asun"):
		_question("asun")

## the papers you carry now, as [id, name]
func held() -> Array:
	var have := []
	for it in G.inventario.key_items():
		have.append(String(it.id))
	return PAPERS.filter(func(p): return p[0] in have)

func verdict(stop: String,paper: String) -> String:
	if paper in FALLS.get(stop,[]): return "ok"
	if paper=="acta_coartadas": return "acta"
	if paper=="reclamacion_coartadas" and stop in SIGNED: return "recl"
	return "casi" if paper in NEAR.get(stop,[]) else "no"

## from the panel: this paper shown at this stop
func shown(stop: String,paper: String) -> void:
	if stop not in open_stops():
		return
	var kind := verdict(stop,paper)
	if kind!="ok":
		_say(stop,"co_%s_%s" % [stop,kind],panel.open.bind("show",stop))
	elif stop=="alb":
		panel.open("rub",stop)
	else:
		_say(stop,"co_jos_ok2" if stop=="jos" and paper=="entrada_autos" else "co_%s_ok" % stop,_fall.bind(stop))

## from the panel: the last line of Alberto's sheet rubbed
func rubbed() -> void:
	if "alb" in open_stops():
		_say("alb","co_alb_ok",_fall.bind("alb"))

func _fall(stop: String) -> void:
	if stop not in open_stops():
		return
	var list: Array = seen().duplicate()
	list.append(stop)
	G.stats["co_vistos"] = list
	var st := stage()
	if st=="ronda1" and DAY1.all(func(id): return id in list):
		_advance("noche")
	elif st=="alberto":
		_advance("ronda2")
	elif st=="ronda2" and DAY2.all(func(id): return id in list):
		_advance("paca")
	else:
		G._save(G.save_si)
		G._show_step()

func read_acta() -> void:
	G.say(Loc.t("co_acta_name"),Loc.t("co_acta"),"old_m")

# ---------------- the house ----------------
## the first neighbour ever to come into your house: a figure by the way in, which is there whatever the works have
## made of the rest; the Paca herself stays in the street
func _go_in() -> void:
	if stage()!="paca" or busy:
		return
	busy = true
	G.cine_lock = true
	G.escenas.fade(1.0,0.4,_inside)

func _inside() -> void:
	if not busy:
		return
	if not (G.indoors and G.inside_of==G.casa):
		G._use_door(true,G.casa)
	var room = G.casa
	figure = Fair.guest(room,"paca",Vector3(0.75,0,1.75),-PI/2,G.named.paca.look_data)
	pot = Fair.part(room,"ball",0x9a2f25,Vector3(1.25,0.15,1.3),Vector3(0.36,0.3,0.36))
	room._indoors(figure)
	room._indoors(pot)
	G.player.p = room.INSIDE+Vector2(-0.65,1.65)
	G.player.h = PI/2
	G.player.sync()
	_frame(room.to_global(Vector3(0.25,1.6,4.7)),room.to_global(Vector3(0.05,1.15,1.6)))
	G.escenas.fade(0.0,0.5,_scene.bind(0))

func _frame(eye: Vector3,focus: Vector3,fov := 46.0) -> void:
	if previous.is_empty():
		previous = [G.cam_pos,G.cam_look,G.cam.global_transform,G.cam.fov,G.beacon.visible]
	G.beacon.hide()
	G.hud.toast("")
	G.hud.card_box.hide()
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus
	G.cam.global_position = eye
	G.cam.fov = fov
	G.cam.look_at(focus)

## the beats of the scene, one after another (her page of the notebook is shown as the 13 shows the Josefa's)
func _scene(i: int) -> void:
	if not busy:
		return
	var next := _scene.bind(i+1)
	match i:
		0: _say("paca","co_paca_in",next,figure)
		1: G.say(Loc.t("trapos_book"),Loc.t("co_page"),"old_f",next)
		2: _say("paca","co_paca_in2",next,figure)
		3: _choice("paca","co_paca_viva",next,figure)
		4: _say("paca","co_paca_tres",next,figure)
		5: _choice("paca","co_paca_susto",next,figure)
		6: _say("paca","co_paca_cinta",next,figure)
		_: G.escenas.fade(1.0,0.45,_leave)

func _strike() -> void:
	if is_instance_valid(figure): figure.queue_free()
	if is_instance_valid(pot): pot.queue_free()
	figure = null
	pot = null
	if not previous.is_empty():
		G.cam_fixed = null
		G.cam_pos = previous[0]
		G.cam_look = previous[1]
		G.cam.global_transform = previous[2]
		G.cam.fov = previous[3]
		G.beacon.visible = previous[4]
		previous.clear()
	if busy:
		busy = false
		G.cine_lock = false

func _leave() -> void:
	if not busy:
		return
	var home: bool = G.indoors and G.inside_of==G.casa
	_strike()
	if home:
		G.player.p = G.casa.in_spawn
		G.player.h = 0.0
		G.player.sync()
	_finish()
	G.escenas.fade(0.0,0.6)

func _finish() -> void:
	if stage()!="paca":
		return
	G.stats["coartadas"] = "done"
	G.add_pc(5,true)
	G.diario.publish("coartadas")
	G.chismes.mission_over("coartadas")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
