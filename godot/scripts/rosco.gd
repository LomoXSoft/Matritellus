extends RefCounted
## Chapter 20, «El último rosco» (guion/fable/mision_20.md, approved 25 Dec 2026). The tape the Paca gave you is
## watched at home, from the bag («Ver la cinta»): a shut door, a quiz far away, a cry and a thud. Radio Patio lends
## you that programme after a whole rosco of palabros; it gives the hour; the tape again, the frame held on the mirror,
## and the Eufrasia is seen to die alone, fifty-four minutes before a key turns in the lock.
## stats: rosco = cinta1 > radio > programa > cinta2 > avanza > paca > done; ro_oido (the Justi's deal heard).
## The tape's screen is cinta.gd; the rosco and the microphone's menu, panel_rosco.gd. Nothing here can be lost.
const Tape = preload("res://scripts/cinta.gd")
const Wheel = preload("res://scripts/panel_rosco.gd")
const ORDER := ["cinta1","radio","programa","cinta2","avanza","paca","done"]
const NEED := 17                                 # of 24, for the day's prize (shared with the 16's quiz: ar_prize)
var G
var screen
var panel
var last := ""
var waited := false

func _init(game) -> void:
	G = game
	screen = Tape.new()
	G.hud.root.add_child(screen)
	screen.setup(self)
	panel = Wheel.new()
	G.hud.root.add_child(panel)
	panel.setup(self)

func reset() -> void:
	screen.close()
	panel.close()
	last = ""
	waited = false

func available() -> bool:
	return G.coartadas!=null and G.coartadas.available() and G.coartadas.done()

func stage() -> String:
	return String(G.stats.get("rosco","cinta1")) if available() else ""

func done() -> bool:
	return G.stats.get("rosco","")=="done"

func active() -> bool:
	return stage() not in ["","done"]

func past(st: String) -> bool:
	return available() and ORDER.find(String(G.stats.get("rosco","cinta1")))>=ORDER.find(st)

func at_home() -> bool:
	return G.indoors and G.inside_of==G.casa

func objective() -> String:
	var st := stage()
	return Loc.t("log_done") if st in ["","done"] else Loc.t("ro_obj_"+st)

func visit() -> Array:
	if not active():
		return []
	var text := objective()
	match stage():
		"radio":
			var room = G.world.juventud.dentro
			return [text,room.ORIGIN+G.archivo.MIC if G.inside_of==room else room.door_out]
		"paca":
			var n = G.named.get("paca")
			return [text,n.p,n] if n!=null else [text,null]
	return [text,null if at_home() else G.places["home"]["p"]]

func givers(free_hands: bool) -> Array:
	var n = G.named.get("paca")
	return [n] if free_hands and stage()=="paca" and n!=null else []

func advance(st: String) -> void:
	G.stats["rosco"] = st
	G._save(G.save_si)
	if not screen.visible: G._show_step()        # (with the tape on, when it is put away: cinta.gd close)

func tick(_dt: float) -> void:
	if not active() or G.phase not in ["play","free"] or G.dlg!=null or G._ask!=null or G.side!=null:
		return
	var key := stage()+str(G.indoors)
	if key!=last:
		last = key
		G._show_step()

# ---------------- the bag ----------------
## the two tapes, as the bag shows them (inventario.gd key_items)
func tapes() -> Array:
	var out := []
	if not available():
		return out
	var desc := "co_cinta_desc" if stage()=="cinta1" else ("ro_cinta_desc2" if past("paca") else "ro_cinta_desc1")
	var seen: bool = G.stats.get("descansemos","")=="done"      # (chapter 21: the whole town has watched it; «Ver la cinta» goes)
	if seen: desc = "qp_cinta_desc"
	out.append({"id":"cinta_entrada","icon":"camara","name":Loc.t("co_cinta_name"),"desc":Loc.t(desc),"qty":1,"key":true,"usable":not seen})
	if past("programa") and not G.stats.get("qp_justi",false):      # (...and the Justi has hers back)
		out.append({"id":"cinta_programa","icon":"camara","name":Loc.t("ro_prog_name"),"desc":Loc.t("ro_prog_desc"),"qty":1,"key":true,"usable":true})
	return out

## «Ver la cinta», from the bag: only at home; each tape opens where the chapter has it
func watch(id: String) -> bool:
	if not available():
		return false
	if not at_home():
		G.hud.toast(Loc.t("ro_not_home"),3.5)
		return false
	# whichever tape is picked, a sitting left half way goes on where it was (mision_20.md, 3)
	match stage():
		"cinta1": screen.open("c1")
		"radio": screen.open("c1_again")
		"programa": screen.open("prog")
		"cinta2": screen.open("c2")
		"avanza": screen.open("av")
		_: screen.open("prog_again" if id=="cinta_programa" else "capped")
	return true

## from the screen, as each stretch is seen
func first_pass() -> void:
	if stage()=="cinta1":
		advance("radio")
		G.hud.toast(Loc.t("ro_clue1"),5.0)

func programme_seen() -> void:
	if stage()=="programa":
		advance("cinta2")

func memory_seen() -> void:
	if stage()=="cinta2":
		advance("avanza")

func key_heard() -> void:
	if stage()=="avanza":
		advance("paca")

# ---------------- the Paca ----------------
func talk(n) -> bool:
	if n.id!="paca" or not available() or G.side!=null or G.phase not in ["play","free"]:
		return false
	var st := stage()
	if st=="paca":
		G.say(n.shown_name(),Loc.t("ro_paca"),n.voice,_finish,n)
		return true
	if st in ["cinta1","radio","programa","cinta2","avanza"] and not waited:
		waited = true
		G.say(n.shown_name(),Loc.t("ro_paca_wait"),n.voice,null,n)
		return true
	return false

func _finish() -> void:
	if stage()!="paca":
		return
	G.stats["rosco"] = "done"
	G.stats["ro_dia"] = G.day_n                 # (the 21 opens the morning after)
	G.add_pc(5,true)
	G.diario.publish("rosco")
	G.chismes.mission_over("rosco")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()

# ---------------- Radio Patio ----------------
## at the microphone (archivo.gd interact, its studio built and its camera set): true if the rosco takes it. Until the
## tape has been watched once the microphone is the 16's, as it was.
func mic(ar) -> bool:
	var st := stage()
	if st in ["","cinta1"]:
		return false
	if st!="radio":
		panel.open("menu")
		return true
	if G.stats.get("ro_oido",false):
		_go(ar)
	else:
		_lines(ar,"ro_r_in",["wences","justi"],_ask.bind(ar))
	return true

func _voice(id: String) -> String:
	return "adult_f" if id in ["justi","maruja"] else "adult_m"

## a talk whose lines are not all the same person's: who says each (a line between ~~ goes under the name given too)
func _lines(ar,key: String,who: Array,after: Callable,i := 0) -> void:
	var a: Array = Loc.t(key)
	if i>=a.size():
		after.call()
		return
	var id: String = who[mini(i,who.size()-1)]
	G.say(Loc.t("n_"+id),a[i],_voice(id),_lines.bind(ar,key,who,after,i+1),ar.speaker(id))

func _ask(ar) -> void:
	var a: Array = Loc.t("ro_r_ask")
	var buttons := []
	for i in 2:
		buttons.append([a[1+i],_asked.bind(G.phase,ar,a[3+i])])
	G.ask(ar.speaker("justi"),Loc.t("n_justi"),a[0],buttons)

func _asked(phase: String,ar,answer: String) -> void:
	G.phase = phase
	G.say(Loc.t("n_justi"),answer,"adult_f",_deal.bind(ar),ar.speaker("justi"))

func _deal(ar) -> void:
	_lines(ar,"ro_r_deal",["wences","justi","maruja","justi","justi","justi"],_heard.bind(ar))

func _heard(ar) -> void:
	G.stats["ro_oido"] = true
	_go(ar)

func _go(ar) -> void:
	var a: Array = Loc.t("ro_r_go")
	G.ask(ar.speaker("justi"),Loc.t("n_justi"),a[0],[[a[1],_play.bind(G.phase)],[a[2],_later.bind(G.phase,ar,a[3])]])

func _play(phase: String) -> void:
	G.phase = phase
	panel.open("rosco")

func _later(phase: String,ar,answer: String) -> void:
	G.phase = phase
	G.say(Loc.t("n_justi"),answer,"adult_f",ar.release,ar.speaker("justi"))

## from the panel: the microphone's menu («tres rondas de tres», «el rosco», «a ná»)
func menu(pick: int) -> void:
	match pick:
		0: G.archivo.panel.open("quiz")        # (the 16's: its own result lets the camera go)
		1: panel.open("rosco")
		_: G.archivo.release()

## from the panel: a rosco finished with this many right. Did it pay?
func prize(score: int) -> bool:
	G.stats["ro_best"] = maxi(score,int(G.stats.get("ro_best",0)))
	if score<NEED or int(G.stats.get("ar_prize",-1))==G.day_n:
		return false
	G.stats["ar_prize"] = G.day_n
	G.money += 50
	G._refresh_counts()
	return true

## from the panel, closed after its result
func finished() -> void:
	var ar = G.archivo
	if stage()!="radio":
		ar.release()
		G._save(G.save_si)
		return
	_lines(ar,"ro_r_out",["wences","justi","justi","justi","justi"],_lent.bind(ar))

func _lent(ar) -> void:
	ar.release()
	if stage()=="radio":
		advance("programa")

# ---------------- the screens (game.gd, phase "rosco") ----------------
func input(e: InputEvent) -> void:
	if screen.visible: screen.input(e)
	elif panel.visible: panel.input(e)

func screen_tick(dt: float) -> void:
	if screen.visible: screen.tick(dt)
	elif panel.visible: panel.tick(dt)
