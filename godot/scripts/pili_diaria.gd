extends RefCounted
## Once per game day, independent of the errand slot. Story numbers are
## save IDs. Append new entries rather than reordering existing ones.
const TOTAL := 40
const KEY := "pili_cotilleos"
const PC := 3
const TRUST := 2
var G
var serial := 0

func ready() -> bool:
	var data: Dictionary = G.stats.get(KEY,{})
	return G.clock>=8.0 and G.clock<22.0 and int(data.get("day",-1))!=G.day_n

func progress() -> int:
	var data: Dictionary = G.stats.get(KEY,{})
	if data.get("badge",false):
		return TOTAL
	return TOTAL-data.bag.size() if data.has("bag") else 0

func note(with_count := true) -> String:
	var data: Dictionary = G.stats.get(KEY,{})
	var key := "pili_diaria_hoy"
	if int(data.get("day",-1))==G.day_n:
		key = "pili_diaria_fin" if data.has("last") else "pili_diaria_manana"
	elif G.clock>=22:
		key = "pili_diaria_manana"
	var mark := str(progress())+"/"+str(TOTAL) if with_count else ""
	if data.get("badge",false):
		mark = Loc.t("pili_logro")+(" · "+mark if with_count else "")
	return Loc.t(key)+("  "+mark if mark!="" else "")

func start(who) -> void:
	var data: Dictionary = G.stats.get(KEY,{})
	var bag: Array = data.get("bag",[])
	if bag.is_empty():
		bag = range(TOTAL)
		bag.shuffle()
		if int(bag.back())==int(data.get("last",-1)):
			bag.reverse()
		data["bag"] = bag
		G.stats[KEY] = data
	serial += 1
	var id := int(bag.back())
	var next := _ask.bind(who,id,serial) if Loc.TX.has("pili_mas_"+str(id)) else _finish.bind(id,serial)
	G.say(who.shown_name(),Loc.t("pili_secreto_"+str(id)),who.voice,next,who)

func _ask(who,id: int,token: int) -> void:
	if token!=serial:
		return
	var prompts: Array = Loc.t("pili_pregunta")
	var choices := []
	for i in prompts.size():
		choices.append([prompts[i],_answer.bind(who,id,token,G.phase,i)])
	G.ask(who,who.shown_name(),Loc.t("pili_discreta"),choices)

func _answer(who,id: int,token: int,phase: String,choice: int) -> void:
	if token!=serial:
		return
	serial += 1
	G.phase = phase
	var key: String = ["pili_borde","pili_mas_"+str(id),"pili_prisa","pili_familia"][choice]
	var lines: Array = Loc.t(key)
	if choice!=1:
		lines = [lines.pick_random()]
	G.say(who.shown_name(),lines,who.voice,_finish.bind(id,serial),who)

func _finish(id: int,token: int) -> void:
	if token!=serial or not G.pili.done():
		return
	serial += 1
	var data: Dictionary = G.stats.get(KEY,{})
	if int(data.get("day",-1))==G.day_n or not data.has("bag") or data.bag.is_empty() or int(data.bag.back())!=id:
		return
	data.bag.pop_back()
	data["day"] = G.day_n
	G.chismes.mission_over("pili_diaria")
	data["last"] = id
	var unlock: bool = data.bag.is_empty() and not data.get("badge",false)
	if unlock:
		data["badge"] = true
	G.add_pc(PC,true)
	G.folk.add("pili",TRUST)
	var reward: String = Loc.t("pili_diaria_pc")%[PC,progress(),TOTAL]
	if unlock:
		G.hud.show_card(Loc.t("pili_logro"),Loc.t("pili_logro_sub"))
		G.hud.toast(reward,4.0)
	else:
		G.hud.show_card(Loc.t("pili_diaria"),reward)
