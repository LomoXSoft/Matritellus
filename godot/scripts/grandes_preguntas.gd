## One completed discussion a day. Only stable question IDs and the two choices
## go into the save, so the anecdote still works after a language change.
extends RefCounted

const Cr = preload("res://scripts/creator.gd")
const SITES := ["patos","cementerio","cerro","plaza","caridad","paseo"]
const ANYWHERE := ["tiempo","arbol","capital","muerte","llaves","siesta","eco","gratis","cabra","resaca","radio","bar","turno","santo","tractor","pan","ruido","ayer","perro","sombra","boda","pueblo","suerte","universo"]
const TOTAL := 30
const BOOK := "angelus_respuestas"
const BENCH := "banco_angelus"
const REWARDS := [5,10,20,TOTAL]
# Two scores for each of the three opening replies, in dialogue order.
const SCORES := {
	"patos":"132312",
	"cementerio":"231213",
	"cerro":"213213",
	"plaza":"123231",
	"caridad":"312132",
	"paseo":"321213",
	"tiempo":"122331",
	"arbol":"231213",
	"capital":"312321",
	"muerte":"213231",
	"llaves":"133212",
	"siesta":"231321",
	"eco":"123213",
	"gratis":"312132",
	"cabra":"231312",
	"resaca":"132321",
	"radio":"213123",
	"bar":"213231",
	"turno":"123231",
	"santo":"231312",
	"tractor":"132123",
	"pan":"321213",
	"ruido":"231213",
	"ayer":"132321",
	"perro":"312132",
	"sombra":"132132",
	"boda":"123213",
	"pueblo":"312321",
	"suerte":"231312",
	"universo":"312132"
}
var G
var n
var _gesture := ""
var _start := 0
var _next_reply := {}

func _init(game,actor) -> void:
	G = game
	n = actor

func book() -> Dictionary:
	return G.stats.get(BOOK,{})

func available() -> bool:
	return int(G.stats.get("angelus_dia",-1))!=G.day_n

func next_id(place: String) -> String:
	var done := book()
	if not available(): return ""
	if place in SITES and not done.has(place): return place
	# Vary the starting point by day without rerolling on each greeting.
	for i in ANYWHERE.size():
		var id: String = ANYWHERE[posmod(G.day_n+i,ANYWHERE.size())]
		if not done.has(id): return id
	if done.size()<TOTAL: return ""
	# Once the collection is complete, revisit the oldest eligible debate.
	var oldest: String = ANYWHERE[0]
	for id in done:
		if id!=place and id not in ANYWHERE: continue
		if int(done[id][2])<int(done[oldest][2]): oldest = id
	return oldest

func note() -> String:
	var count := book().size()
	if count==TOTAL: return Loc.t("an_achievement")
	if count==0: return ""
	var title: String = Loc.t("an_progress")%count
	if available() and next_id("")=="":
		for i in SITES.size():
			if not book().has(SITES[i]):
				return title+" · "+Loc.t("an_visit")[i]
	for k in REWARDS.size():
		if count<REWARDS[k]:
			return title+" · "+Loc.t("an_next")[k]
	return title

func menu(place: String) -> void:
	var phase: String = G.phase
	if G.nadie!=null and G.nadie.active():
		G.talk_npc = n
		G.phase = "talking"
		G.say(n.shown_name(),Loc.t("ns_hint_"+G.side.stage),n.voice,_leave.bind(phase),n)
		return
	var id := next_id(place)
	var opts := []
	var line: String = Loc.t("an_intro")%book().size()
	if id!="":
		opts.append([Loc.t("an_ask"),_open.bind(id,phase)])
	elif available():
		line = note()
	else:
		line = Loc.t("an_tomorrow")%book().size()
	if G.nadie!=null and n in G.nadie.givers(G.side==null and not G.in_mission() and G.comida.faint==null and G.in_car==null and G.phone_call==null):
		opts.append([Loc.t("ns_resume" if G.stats.has("nadie_paso") else "ns_title"),G.nadie.start.bind(phase)])
	var drinks = G.fiesta.pensador.drinks
	var share: bool = drinks.can_offer(place)
	if share:
		line = Loc.t("lit_offer_"+place)
		opts.append([Loc.t("lit_accept"),drinks.start.bind(phase,place)])
	opts.append([Loc.t("venta_hablar"),_chat.bind(phase)])
	opts.append([Loc.t("moto_later"),_leave.bind(phase)])
	G.hud.answers_edge = share
	G.ask(n,n.shown_name(),line,opts)
	if share:
		G._ask.litrona = true
		G._ask.lower_aim = 0.22

func _chat(phase: String) -> void:
	G.phase = phase
	var key: String = n.lines_key
	if G.paseos.out(n): n.lines_key = "angelus_calle"
	G._chat(n,{})
	n.lines_key = key

func _leave(phase: String) -> void:
	G.phase = phase
	G.talk_npc = null
	G.comunidad.talk_over()

func _open(id: String,phase: String) -> void:
	var q: Array = Loc.t("an_q_"+id)
	var opts := []
	for i in 3:
		opts.append([q[i+1][0],_follow.bind(id,phase,i)])
	_think("sky")
	G.ask(n,n.shown_name(),q[0][0],opts)

func _follow(id: String,phase: String,i: int) -> void:
	var branch: Array = Loc.t("an_q_"+id)[i+1]
	_think("beard")
	G.ask(n,n.shown_name(),branch[1],[
		[branch[2],_finish.bind(id,phase,i,0)],
		[branch[4],_finish.bind(id,phase,i,1)]])

func _finish(id: String,phase: String,i: int,j: int) -> void:
	G.phase = phase
	stop()
	if not available():
		_leave(phase)
		return
	var history := book()
	var fresh := not history.has(id)
	var count := history.size()+int(fresh)
	var lines := [Loc.t("an_q_"+id)[i+1][3+2*j]]
	if fresh and count==20 and not G.muebles.gift(BENCH):
		# No lost milestone if the house isn't ready during a transition.
		G.say(n.shown_name(),Loc.t("an_retry"),n.voice,null,n)
		return
	history[id] = [i,j,G.day_n]
	G.stats[BOOK] = history
	G.stats.angelus_dia = G.day_n
	var before: int = G.folk.trust("angelus")
	G.folk.add("angelus",int(SCORES[id][2*i+j]))
	var gain: int = G.folk.trust("angelus")-before
	var toast: String = Loc.t("an_score")%[count,gain] if gain>0 else Loc.t("an_progress")%count
	if fresh and count in REWARDS:
		match count:
			5: G.add_pc(25,true)
			10:
				var own: Array = G.armario_owned()["15"]
				if Cr.angelus_index not in own: own.append(Cr.angelus_index)
		if count==5: G.marcas.sync_hours()
		var k := REWARDS.find(count)
		lines.append(Loc.t("an_milestones")[k])
		toast = Loc.t("an_prizes")[k] if count!=TOTAL else Loc.t("an_achievement")
	G._save(G.save_si)
	G.say(n.shown_name(),lines,n.voice,G.hud.toast.bind(toast,5.0),n)

func _think(action: String) -> void:
	_gesture = action
	_start = Time.get_ticks_msec()

func stop() -> void:
	if _gesture=="": return
	_gesture = ""
	n.neck.transform = Transform3D.IDENTITY
	n.anim(false,0.0,0.0)

func thinking(stance) -> bool:
	if _gesture=="": return false
	if G._ask==null or G._ask.from!=n:
		stop()
		return false
	var t := (Time.get_ticks_msec()-_start)*0.001
	var lift := smoothstep(0.0,0.4,t)
	if _gesture=="sky":
		stance._look(-0.25*lift,0.12*sin(t))
	else:
		stance._look(0.085*lift,0.05*sin(t*2.0))
		n._hr.position = Vector3(0.44,0.61,0.05).lerp(Vector3(0.12,1.0+0.026*sin(10.0*t),0.49),lift)
	return true

# The first retelling is guaranteed on a later day. Subsequent anecdotes
# share the street with each neighbour's usual scenes. Only count a story
# once the player has actually had a chance to hear their own words.
func remember(c: Dictionary,roll: float) -> bool:
	if c.has("scripted") or (c.a!=n and c.b!=n) or G.chavisca: return false
	var history := book()
	var told: int = int(G.stats.get("angelus_contado",-1))
	if history.is_empty() or told==G.day_n or (told>=0 and roll>=0.35): return false
	var other = c.b if c.a==n else c.a
	var choices := []
	for id in history:
		if int(history[id][2])<G.day_n: choices.append(id)
	if choices.is_empty(): return false
	if choices.size()>1: choices.erase(G.stats.get("angelus_ultimo",""))
	var id: String = choices.pick_random()
	c.a = n
	c.b = other
	c.scripted = anecdote(id,other)
	c.anecdote = id
	return true

func _listener(other) -> String:
	if Loc.TX.has("an_oye_"+other.id): return other.id
	return other.age_group if other.age_group in ["kid","young","old"] else "adult"

# Browsing translations or interrupting before the quote must not consume the reply.
func told(c: Dictionary) -> void:
	G.stats.angelus_contado = G.day_n
	G.stats.angelus_ultimo = c.anecdote
	var voice := _listener(c.b)
	_next_reply[voice] += 1

func anecdote(id: String,other) -> Array:
	var record: Array = book()[id]
	var q: Array = Loc.t("an_q_"+id)
	var branch: Array = q[int(record[0])+1]
	var who: String = G.padron.player_name()
	if who.is_empty(): who = Loc.t("an_friend")
	var voice := _listener(other)
	var replies: Array = Loc.t("an_oye_"+voice)
	if not _next_reply.has(voice): _next_reply[voice] = randi_range(0,replies.size()-1)
	var i: int = _next_reply[voice] % replies.size()
	var response: Array = replies[i]
	return [q[0][1]%who,response[0],Loc.t("an_quote")%[branch[0],branch[2+2*int(record[1])]],response[1]]
