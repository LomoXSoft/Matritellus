extends RefCounted

## In-person gifts share the ordinary pocket, trust marks and game calendar.
const Tastes = preload("res://scripts/gustos.gd")
const PEOPLE = Tastes.PEOPLE
# A conversation can carry across a room. Both hands have to reach for a gift.
const REACH := 3.8
const POINTS := [5, 3, 2, 0, -1]
# Only explicit preferences appear in the bag and the book. Other gifts still count.
const TASTE_TIERS := [0, 1, 3, 4]
const ADULT := ["vino","pitillo","tabaco","cajetilla"]
const RELATED := [
	["m_geranio","m_albahaca","m_claveles","m_cactus","azafran"],
	["m_gominolas","m_garrapinas","m_chocolate","m_torta","m_churros","m_porra","m_flor","m_rosquillas","m_mantecao"],
	["m_helado","m_polo","m_horchata","gaseosa","m_sandia","m_melon","m_melocoton","m_naranja"],
	["m_aceitunas","m_queso","m_berenjena","m_cacahuetes","m_pipas","m_quicos","vino"],
	["m_lomo","m_panceta","m_chorizo","bocata","m_bocachorizo","jamon_taper","kebab"],
	["m_pollo","pollo","m_medio","medio","m_huevos","m_bacalao"],
	["roster","cafe","gaseosa","m_te"],
	["m_ajo","m_pimenton","m_almortas","m_patata","m_pimientos","m_tomate","m_cebolla","m_calabacin","m_acelgas","m_espinaca","m_comino","m_ras","m_curcuma","azafran"],
	["m_sarten","m_olla","m_hule","m_cubo","m_alfombra"],
	["m_tela","m_hilo","m_tijeras","m_cinta","m_cremallera","m_manta"],
	["m_pelota","m_agua","m_muneca","m_oso"],
	["m_chandal","m_pelota","m_calcetines","m_babuchas","m_pijama"],
	["m_cinturon","m_bolso","m_monedero"],
	["galletas_perro","m_pienso"],
]

var G

func _init(game) -> void:
	G = game

static func rank(who: String, item: String) -> int:
	var likes: Array = PEOPLE[who][0]
	if item in likes: return 0
	if ("tabaco" if item in ["pitillo","cajetilla"] else item) in PEOPLE[who][1]: return 4
	if Tastes.LIKES.has(item) and who in Tastes.LIKES[item]: return 1
	for group in RELATED:
		if item in group:
			for fav in likes:
				if fav in group: return 1
	if item in ["pitillo","tabaco","cajetilla","m_pienso","galletas_perro","m_bragas","m_bragas4"]: return 3
	return 2

static func label(tier: int) -> String:
	var row := TASTE_TIERS.find(tier)
	return Loc.t("rg_rank")[row] if row>=0 else ""

func today(who: String) -> bool:
	# Honour wine and cooking gifts recorded by earlier versions too.
	if who=="vasile" and int(G.stats.get("vasile_vino_dia",-1))==G.day_n: return true
	if who=="gachitas" and int(G.stats.get("gc_extra",-1))==G.day_n: return true
	return int(G.folk.data.get(who,{}).get("gift_day",-1)) == G.day_n

func _known(who: String) -> Array:
	return G.folk.data.get(who,{}).get("gift_known",[])

func known_label(who: String, item: String) -> String:
	return label(rank(who,item)) if item in _known(who) else Loc.t("rg_unknown")

func notes(who: String) -> Dictionary:
	var result := {}
	for tier in TASTE_TIERS:
		result[tier] = []
	for item in _known(who):
		var tier := rank(who,item)
		if result.has(tier):
			result[tier].append(Loc.t("inv_n_"+item))
	return result

func _learn(who: String, item: String) -> void:
	G.folk.meet(who)
	var known: Array = G.folk.data[who].get_or_add("gift_known",[])
	if item not in known:
		known.append(item)
		if rank(who,item) in TASTE_TIERS:
			G.stats.get(G.NovedadesS.STAMPS,{}).get("com_folk",{}).erase(who)

## Ordinary villagers occasionally pass on a favourite, never replacing scripted dialogue.
func hint() -> String:
	if G.coop or int(G.stats.get("gift_hint_day",-1)) == G.day_n: return ""
	var choices := []
	for who in PEOPLE:
		if not G.comunidad.met(who): continue
		var known := _known(who)
		var missing := []
		for item in PEOPLE[who][0]:
			# The older roast chicken ID is not a second discovery.
			if item=="pollo" or item in known or (item=="m_pollo" and "pollo" in known): continue
			missing.append(item)
		if not missing.is_empty():
			choices.append([who,missing.pick_random()])
	if choices.is_empty(): return ""
	var choice: Array = choices.pick_random()
	var id: String = choice[0]
	var fav: String = choice[1]
	_learn(id,fav)
	G.stats.gift_hint_day = G.day_n
	G._save(G.save_si)
	return Loc.t("rg_hint").pick_random() % [G.comunidad.name_of(id),Loc.t("inv_n_"+fav)]

## Reserve only the required number, including when two errands want the same thing.
func _reserved() -> Dictionary:
	var keep := {}
	if G.stats.get("pisto","")=="fetch":
		keep = {"m_tomate":1,"m_pimientos":1}
	if G.stats.get("recao","") in ["buy","give"]:
		var id: String = G.stats.get("recao_cosa","")
		keep[id] = int(keep.get(id,0))+1
	var want: String = G.stats.get("multiusos",{}).get("want","")
	if want=="tabaco":
		want = "pitillo" if G.fumar.charges()>0 else ("cajetilla" if int(G.stats.get("inv",{}).get("cajetilla",0))>0 else "tabaco")
	if want!="": keep[want] = int(keep.get(want,0))+1
	return keep

func items(n) -> Array:
	var out := []
	if not is_instance_valid(n) or n.id not in PEOPLE: return out
	var keep := _reserved()
	for it in G.inventario.normal_items():
		if n.is_minor() and it.id in ADULT: continue
		it.qty -= int(keep.get(it.id,0))
		if it.qty>0: out.append(it)
	return out

func _can(n) -> bool:
	if not is_instance_valid(n) or not n.is_visible_in_tree() or n.away or n.state in ["fly","down"]: return false
	if G.coop or G.phase not in ["free","play"] or G.dlg!=null or G._ask!=null: return false
	if n.id not in PEOPLE or not G.comunidad.met(n.id) or today(n.id): return false
	if G.phone_call!=null and G.phone_call.get("on",false): return false
	if n.id=="vasile" and G.vasile!=null and G.vasile.asleep: return false
	if n.id in ["alberto","chiki"] and G.phase=="play" and G.si<=G._idx("alberto_back"): return false
	if n.id=="luis" and not G.sabotaje.done(): return false
	return n.p.distance_to(G.player.p) <= REACH

func offer(n) -> bool:
	if not _can(n) or items(n).is_empty(): return false
	var prior: String = G.phase
	G._interrupt_neighbour(n)
	G.talk_npc = n
	n.h = atan2(G.player.p.x-n.p.x,G.player.p.y-n.p.y)
	G.ask(null,Loc.t("expo_think"),"(("+Loc.t("rg_choose")+"))",[
		[Loc.t("venta_hablar"),_resume.bind(n,prior)],
		[Loc.t("rg_offer"),_bag.bind(n,prior)],
		[Loc.t("jg_adios"),_back.bind(prior)]])
	G._ask.from = n
	return true

func _back(prior: String) -> void:
	G.phase = prior
	G.talk_npc = null

func _resume(n, prior: String) -> void:
	_back(prior)
	if is_instance_valid(n): G.talk_to(n)

func _bag(n, prior: String) -> void:
	_back(prior)
	if _can(n) and not items(n).is_empty():
		G.inventario.show_gifts(n)

static func reaction(who: String, id: String) -> String:
	var tier := rank(who,id)
	if tier==0 and id!=PEOPLE[who][0][0]:
		return Loc.t("rg_love_"+who+"_"+id)
	return Loc.t("rg_voice_"+who)[tier]

## Store line IDs, not translated text. Two recent replies per taste prevent an
## immediate repeat even when the player alternates items. Every new favourite
## has its own opening line. Hints and browsing the bag never advance this list.
static func next_reply(who: String, id: String, history: Dictionary, ingredient := false) -> Array:
	var tier := rank(who,id)
	var recent: Array = history.get_or_add(str(tier),[])
	var choices := {}
	if who=="vasile" and id=="vino":
		# Each toast is one conversation, including its second line.
		var toasts: Array = Loc.t("vasile_gracias")
		for i in toasts.size():
			choices["toast"+str(i)] = toasts[i]
	else:
		choices[id if tier==0 else "base"] = [reaction(who,id)]
		if ingredient: choices["recipe"] = Loc.t("gc_extra")
	var variants: Array = Loc.t("rg_more_"+who)
	for i in variants.size():
		choices["v"+str(i)] = [variants[i][tier]]
	# Keep the original as the introduction. On later visits prefer unused
	# responses, then the least recent one when the pool has been exhausted.
	var oldest: int = recent.size()
	var selected := ""
	for key in choices:
		var age := recent.find(key)
		if age<oldest:
			selected = key
			oldest = age
			if age<0: break
	recent.erase(selected)
	recent.append(selected)
	while recent.size()>choices.size()-1: recent.pop_front()
	return choices[selected]

## Also used by the original wine and cooking conversations.
func available(n, id: String) -> bool:
	return is_instance_valid(n) and n.id in PEOPLE and not today(n.id) and items(n).any(func(it): return it.id==id)

## An empty result means no transfer. Save the choice with the gift and its points.
func hand_over(n, id: String, ingredient := false) -> Array:
	if not available(n,id): return []
	G.inventario.remove_item(id)
	_learn(n.id,id)
	G.folk.data[n.id].gift_day = G.day_n
	if n.id=="vasile" and id=="vino":
		G.stats.vasile_vino_dia = G.day_n
		G.stats.vasile_vinos = int(G.stats.get("vasile_vinos",0))+1
	var lines := next_reply(n.id,id,G.folk.data[n.id].get_or_add("gift_replies",{}),ingredient)
	G.folk.add(n.id,POINTS[rank(n.id,id)])
	G._save(G.save_si)
	return lines

func present(n, id: String) -> void:
	if G.dlg==null or G.dlg.get("from")!=n or G.dlg.has("delivery"): return
	if not n.is_visible_in_tree() or n.away or G.player.p.distance_to(n.p)>REACH: return
	preload("res://scripts/entrega_regalo.gd").new().start(G,n,id,rank(n.id,id))

## Confirmation rechecks the recipient, day and pocket before changing either record.
func deliver(n, id: String) -> bool:
	if not _can(n): return false
	G.talk_npc = n
	var lines := hand_over(n,id)
	if lines.is_empty():
		G.talk_npc = null
		return false
	if n.id=="vasile" and id=="vino":
		G.vasile.wine(lines)
	else:
		G.say(n.shown_name(),lines,n.voice,null,n)
		present(n,id)
	return true
