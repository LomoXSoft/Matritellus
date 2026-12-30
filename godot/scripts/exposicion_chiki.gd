extends RefCounted
## A small show on the town hall forecourt. Only the chosen work and confirmed guests persist.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Show = preload("res://scripts/verbena_chiki.gd")
const PERSONAL := ["paca","anselmo","maruja","alberto","josefa"]
const WORKS := ["ch_croqueta","ch_farola","ch_monda"]
const QUORUM := 3
const FRIEND := 25
var G
var before: String

func _init(game) -> void:
	G = game

func active() -> bool:
	return G.stats.has("expo_art") and not G.stats.get("expo_done",false)

func available() -> bool:
	return not G.coop and not G.chavisca and G._protest_over and G.pintadas.unlocked() \
		and (active() or G.folk.trust("chiki")>=FRIEND or G.stats.get("expo_done",false))

func guests() -> Array:
	return G.stats.get("expo_guests",[])

func ready() -> bool:
	return guests().size()>=QUORUM

func can_help() -> bool:
	return G.side==null and not G.in_mission() and not G.cine_lock \
		and not G.coop and not G.chavisca and not G.stats.get("expo_done",false)

func objective() -> String:
	if G.stats.get("expo_done",false): return Loc.t("log_done")
	if not active(): return Loc.t("expo_find")
	if ready(): return Loc.t("expo_open")
	return Loc.t("expo_invites") % guests().size()

func targets() -> Array:
	# The Vecinos map already shows the whole town. Keep the mission arrow for the easel.
	if not available() or not can_help() or (active() and not ready()): return []
	return [G.named.chiki] if G.pintadas.exhibiting() else []

func option(options: Array) -> void:
	if not available() or not can_help(): return
	before = G.phase
	if active() and not ready():
		options.append([Loc.t("expo_remind"),_remind])
	else:
		options.append([Loc.t("expo_start" if not active() else "expo_ribbon"),_begin])

func _remind() -> void:
	G.phase = before
	_say(G.named.chiki,objective())

func _say(n,words,after = null) -> void:
	G.talk_npc = n
	G.say(n.shown_name(),words,n.voice,after,n)

func _begin() -> void:
	G.phase = before
	var n = G.named.chiki
	if active():
		if ready() and G.pintadas.exhibiting():
			_say(n,Loc.t("expo_nerves"),_open)
		return
	_say(n,Loc.t("expo_intro"),func():
		var choices := []
		for id in WORKS:
			choices.append([Cat.title(id),_choose.bind(id)])
		choices.append([Loc.t("expo_later"),_choose.bind("")])
		G.ask(n,n.shown_name(),Loc.t("expo_pick"),choices))

func _choose(id: String) -> void:
	G.phase = before
	if id=="" or active(): return
	G.stats.expo_art = id
	G.stats.expo_guests = []
	_say(G.named.chiki,[Loc.t("expo_work")[WORKS.find(id)],Loc.t("expo_task"),objective()])

# Dialogue profiles affect persuasion only. Every individual neighbour can be invited.
func eligible(id: String) -> bool:
	return active() and not ready() and id not in ["","chiki","goat","chris","bamboleos"] and id not in G.gacha.DOGS \
		and id not in guests() and can_help()

func can_dial(id: String) -> bool:
	return eligible(id) and G.comunidad.met(id) and G.comunidad.in_guide(id) \
		and G.phone_call==null and G.dlg==null and G._ask==null and G.phase in ["play","free"] \
		and not G.gacha.look_of(id).is_empty()

func dial(id: String) -> void:
	if not can_dial(id): return
	if G.paused: G._close_pause()
	G.menu.close()
	before = G.phase
	G.talk_npc = null
	G.stats["agenda_llamada"] = true
	G.phone_call = {"npc":id,"on":true}
	G.player.phone = true
	G.hud.phone(true,G.comunidad.name_of(id),Loc.t("ph_talking"),G.gacha.look_of(id))
	_give(id,null)

func invite(n) -> bool:
	if not eligible(n.id) or G.phone_call!=null: return false
	before = G.phase
	G.talk_npc = n
	G.ask(n,n.shown_name(),Loc.t("expo_hello"),[
		[Loc.t("expo_give"),_give.bind(n.id,n)],
		[Loc.t("expo_chat"),_chat.bind(n)]])
	return true

func _chat(n) -> void:
	G.phase = before
	G.talk_npc = null
	G._talk_business(n,false)

func _profile(id: String,n) -> int:
	if id=="gachitas": return 5
	if id.begins_with("moda_") or id in ["primo","brofost","gaseosas","emir_kaya","henry","luis","boyo","estanquera","maxi","manuela","fatima","kiko","javi","dalia"]:
		return 4
	if id in ["facundo","raimundo","asuncion","lola_tute"]: return 1
	var person = n if n!=null else G.named.get(id)
	if is_instance_valid(person):
		match person.age_group:
			"old": return 1
			"young": return 2
			"kid": return 3
	return 0

func _word(key: String,id: String,n) -> String:
	var i := PERSONAL.find(id)
	if i>=0: return Loc.t("expo_"+key)[i]
	return Loc.t("expo_more_"+key)[_profile(id,n)]

func _give(id: String,n) -> void:
	G.phase = before
	if n!=null:
		G._greet_neighbour(n)
	if G.folk.trust(id)>=FRIEND:
		_accept(id,n,true)
		return
	var i := PERSONAL.find(id)
	var answers := [[_word("hook",id,n),_accept.bind(id,n,false)],[_word("dud",id,n),_miss.bind(id,n)]]
	if (i if i>=0 else id.hash())%2==0: answers.reverse()
	G.ask(n,n.shown_name() if n!=null else G.comunidad.name_of(id),_word("doubt",id,n),answers)

func _reply(id: String,n,key: String,accepted: bool) -> void:
	G.phase = before
	var words := _word(key,id,n)
	var after := func():
		if n==null: G._hang_up()
		if accepted: G.hud.toast(objective(),5.0)
	if n!=null:
		_say(n,words,after)
	else:
		var actor = G.named.get(id)
		var voice: String = actor.voice if is_instance_valid(actor) else ("adult_f" if G.comunidad.female(id) else "adult_m")
		G.say(G.comunidad.name_of(id),words,voice,after)

func _miss(id: String,n) -> void:
	_reply(id,n,"no",false)

func _accept(id: String,n,friend: bool) -> void:
	if not active() or ready() or id in guests(): return
	guests().append(id)
	# Couriers and some temporary workers aren't stored in named after a shift.
	if n!=null and G.gacha.look_of(id).is_empty():
		if not G.stats.has("expo_cast"): G.stats.expo_cast = {}
		G.stats.expo_cast[id] = {"look":n.look.duplicate(true),"voice":n.voice}
	_reply(id,n,"friend" if friend else "yes",true)

func _open() -> void:
	if not active() or not ready(): return
	G.talk_npc = null
	var show := Show.new()
	G.add_child(show)
	G.escenas.extras.append(show)
	show.start(G,G.stats.expo_art,guests(),_finish)

func _finish() -> void:
	G.escenas.end()
	if not active(): return
	G.stats["expo_done"] = true
	G.stats.erase("expo_cast")
	G.folk.add("chiki",20)
	G.add_pc(3,true)
	G.chismes.mission_over("expo")
	G.hud.toast(Loc.t("expo_reward"),5.0)
