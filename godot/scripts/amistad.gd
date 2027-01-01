extends RefCounted
## Relationships use the same trust marks as the Agenda. Only facts (not
## translated dialogue, UI state or characters) are kept across visits.
const FAMILY := ["sinai_padre","mariajo","sinai_hijo","miriam","abraham","victoria_heredia",
	"ruz_padre","ruz_madre","ruz_hijo","ruz_hija"]
const OLD_SECRETS := {"dolores":"dolores_delanno","chiki":"chiki_maria","katakumba":"nachin",
	"edut":"edut_verdad","arturito":"arturito_paseo"}
const GREETINGS := ["facundo","raimundo","maximiliano","jonathan","julito","saturnino","moha","gachitas","solteron","divorciado","viuda","maite","nuria",
	"izan_pre","ruben_macros","julio_jogan","toni_pato","felisa_tesorera","arturito","paca","josefa"]
const PAIRS := [["mariajo","ruz_madre"],["facundo","raimundo"],["mariajo","sinai_padre"],
	["ruz_hijo","ruz_hija"],["victoria_heredia","abraham"],["ruz_padre","ruz_madre"],
	["paca","josefa"],["izan_pre","ruben_macros"],["koke","xandro"],["jonathan","moha"],
	["maruja","pili"],["maximiliano","saturnino"],["solteron","divorciado"],["viuda","divorciado"]]
# These neighbours take part in activities outside G.named. Their words
# go straight in the notebook, without creating a second actor to call.
const BY_POST := ["asuncion","facundo","raimundo","lola_tute","reme","modesto","nico","emir_kaya","alcaldesa",
	"reparto_toti","reparto_miguelangel","brofost","primo","salva","chechu","gaseosas"]
const GIFTS := {"mariajo":"bocata","paca":"bocata","eusebio":"cafe","henry":"jamon_taper",
	"javi":"bocata","pili":"bocata","luis":"kebab"}
const CHANCE := [0.0,0.28,0.46,0.64,0.80]
var G
var wait := 1.0
var nearby := {}

func _init(game) -> void:
	G = game

func reset() -> void:
	wait = 1.0
	nearby.clear()

const DOGS := ["rodolfo","croqueta"]
const GORRINOS := ["chris","bamboleos"]      # (the two pigs of the epilogue: as Rodolfo, by their marks; epilogo.gd)

func level(id: String) -> int:
	return clampi(int(G.folk.trust(id) / G.folk.MARK),0,4)

func _name() -> String:
	return G.padron.player_name()

func _record(id: String) -> Dictionary:
	return G.stats.get("amistades",{}).get(id,{})

func _write(id: String, data: Dictionary) -> void:
	if not G.stats.has("amistades"):
		G.stats.amistades = {}
	G.stats.amistades[id] = data

func _personal(id: String) -> bool:
	return Loc.TX.has("amistad_voz_"+id)

func revealed(id: String) -> bool:
	if id in BY_POST or id in DOGS or id in GORRINOS:
		return level(id)==4
	if OLD_SECRETS.has(id):
		return G.stats.has(OLD_SECRETS[id])
	return "4" in _record(id).get("heard",[])

# Infer this from the conversations already in the save, including older slots.
# The two families only put a story in the book after the last conversation.
func has_confidence() -> bool:
	var records: Dictionary = G.stats.get("amistades",{})
	for who in records:
		var heard: Array = records[who].get("heard",[])
		if not heard.is_empty() and (who not in FAMILY or "4" in heard):
			return true
	for flag in OLD_SECRETS.values():
		if G.stats.has(flag):
			return true
	return false

func note(id: String) -> String:
	if id in FAMILY:
		return Loc.t("amistad_nota_"+id) if revealed(id) else Loc.t("amistad_pendiente") % 100
	if not _personal(id):
		return ""
	var at := 0
	if id in BY_POST or id in DOGS or id in GORRINOS:
		at = level(id)
		if at==0:
			if id in DOGS:
				return Loc.t("amistad_croqueta_inicio" if id=="croqueta" else "amistad_perro")
			return Loc.t("amistad_gorrino" if id in GORRINOS else "amistad_por_carta")
	else:
		for stage in _record(id).get("heard",[]):
			at = maxi(at,int(stage))
	var memory := ""
	if OLD_SECRETS.has(id) and revealed(id):
		memory = Loc.t("amistad_nota_"+id)
		if at<4:
			return memory
	if at==0:
		return Loc.t("amistad_pendiente") % G.folk.MARK
	var quote: String = Loc.t("amistad_voz_"+id)[at-1]
	if id in DOGS or id in GORRINOS:
		return quote
	return (memory+"\n" if memory!="" else "")+"«"+quote+"»"

# The same four milestones are used for activities without a street actor.
func encounter(id: String, played := false) -> void:
	if id not in BY_POST or G.coop:
		return
	G.comunidad.meet(id)
	if played:
		G.folk.played(id)
	else:
		G.folk.greet(id,G.day_n)

# A nearby handoff in view counts as the day's greeting for the delivery drivers.
func witness_delivery(id: String, at: Vector2) -> void:
	if id in BY_POST and not G.indoors and at.distance_squared_to(G.player.p) <= 36.0 \
			and int(G.folk.data.get(id,{}).get("hi",-1))!=G.day_n and G.sees(at):
		encounter(id)

## Passing by is not a conversation. No trust points, no change of route,
## one chance on approach and at most one greeting per neighbour per day.
func passing(dt: float, pp: Vector2) -> bool:
	wait -= dt
	if wait>0:
		return false
	wait = 0.45
	if G.phase not in ["play","free"] or G.indoors or G.in_car!=null or G.dlg!=null or G._ask!=null \
			or G.cine_lock or G.phone_call!=null or (G.police!=null and G.police.chasing) or G.player.is_knocked() or G.paused:
		return false
	var now := {}
	var closest = null
	var distance := 49.0
	for id in G.folk.data:
		if id=="tiburcia" or G.folk.trust(id)<G.folk.MARK or id in DOGS or not G.comunidad.in_guide(id):
			continue
		var n = G.named.get(id)
		if not is_instance_valid(n) or n.away or not n.visible or n.state not in ["idle","walk"]:
			continue
		var d2: float = n.p.distance_squared_to(pp)
		if d2>81.0:
			continue
		if nearby.has(id):
			now[id] = true
			continue
		if d2<4.0 or d2>distance or n.is_barking() or n.phone or n.hand_at!=null or n.guard \
				or n==G.target_npc or n.has_meta("natacion") or n.has_meta("pandilla") or n.has_meta("gym_regular"):
			continue
		if int(_record(id).get("wave_day",-1))==G.day_n or not G.sees(n.p):
			continue
		if (pp-n.p).normalized().dot(Vector2(sin(n.h),cos(n.h))) < -0.25:
			continue
		closest = n
		distance = d2
	nearby = now
	if closest==null:
		return false
	var from: Vector3 = G.player.global_position + Vector3.UP*1.25
	var to: Vector3 = closest.global_position + Vector3.UP*closest.size*1.25
	if not G.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from,to,1)).is_empty():
		return false
	nearby[closest.id] = true
	if not greet(closest,randf()):
		return false
	wait = 12.0
	return true

func greet(n, roll: float) -> bool:
	var id: String = n.id
	var k := level(id)
	var data := _record(id)
	if roll>=CHANCE[k] or int(data.get("wave_day",-1))==G.day_n:
		return false
	var special := id in FAMILY or id in GREETINGS
	var pool: Array = Loc.t("amistad_hola_"+id if special else "amistad_hola_"+str(k))
	# Once they've said it in person, their short catchphrase can also
	# be heard in passing. Don't put a private anecdote over their head.
	if not special and _personal(id) and "1" in data.get("heard",[]):
		var hello: String = Loc.t("amistad_voz_"+id)[0]
		if hello.length()<=44:
			pool = [hello, pool[0], hello, pool[1]]
	var next := (int(data.wave_i)+1)%pool.size() if data.has("wave_i") else randi_range(0,pool.size()-1)
	var line: String = pool[next]
	if k>=2 and not _name().is_empty() and id!="raimundo":
		line = Loc.t("amistad_saludo") % [_name(),line]
	data.wave_day = G.day_n
	data.wave_i = next
	_write(id,data)
	n.bark(line,3.2)
	n.wave_left = 1.45
	return true

## Called only in the ordinary chat path, after deliveries, questions,
## event dialogue and the pool's mission menu have had their turn.
func pending(id: String) -> int:
	# Keep existing notebook unlocks for Virginia and the card players.
	# Outside they can also tell the player those stories in person.
	if not _personal(id) or id in DOGS or (id in BY_POST and id != "alcaldesa" and id not in G.paseos.noria.people):
		return 0
	var heard: Array = _record(id).get("heard",[])
	# Las cuatro confidencias de Edmundo forman un relato, incluso al saltar de nivel.
	var steps := range(1,level(id)+1) if id=="edmundo" else range(level(id),0,-1)
	for step in steps:
		# Let the original scene tell the secret before referring to it.
		if step==4 and OLD_SECRETS.has(id) and not revealed(id):
			continue
		if str(step) not in heard:
			return step
	return 0

func chat(n, resume := Callable()) -> bool:
	var id: String = n.id
	if G.phase not in ["play","free"] or G.phone_call!=null or G.cine_lock:
		return false
	if id=="ruben_macros" and level(id)>=3 and G.stats.has("consejo_izan") and not _record(id).get("answer",false):
		G.say(n.shown_name(),Loc.t("amistad_gym_eco")[int(G.stats.consejo_izan)],n.voice,_answer.bind(id),n)
		return true
	if id not in FAMILY:
		var step := pending(id)
		# Let him finish the story first. A gift or a previous save may already
		# have unlocked the shirt without an opportunity to speak to the player.
		if id=="edmundo" and step in [0,4] and G.folk.golden(id) and not _record(id).get("camiseta",false):
			var gift: Array = Loc.t("ed_camiseta").duplicate()
			if step==4:
				gift.push_front(Loc.t("amistad_voz_edmundo")[3])
			G.say(n.shown_name(),gift,n.voice,_shirt.bind(step,resume),n)
			return true
		if step==0:
			return false
		if id=="edmundo" and step==3:
			resume = G.recuerdos.tape.invite.bind(n,resume)
		var done := _ask_izan.bind(n) if id=="izan_pre" and step==3 else _finish.bind(id,step,resume)
		G.say(n.shown_name(),Loc.t("amistad_voz_"+id)[step-1],n.voice,done,n)
		return true
	var k := level(id)
	var data := _record(id)
	var heard: Array = data.get("heard",[])
	if id=="victoria_heredia" and k>=3 and G.stats.has("consejo_fran") and not data.get("answer",false):
		G.say(n.shown_name(),Loc.t("amistad_victoria_respuesta")[int(G.stats.consejo_fran)],n.voice,_answer.bind(id),n)
		return true
	# A returning player with high trust can hear the secret right away.
	for step in range(k,0,-1):
		if str(step) in heard:
			continue
		var lines: Array = Loc.t("amistad_"+id)[step-1]
		var after := _finish.bind(id,step)
		if id=="ruz_hijo" and step==4:
			after = _ask_fran.bind(n)
		G.say(n.shown_name(),lines,n.voice,after,n)
		return true
	if k>=2 and int(data.get("chat_day",-1))!=G.day_n:
		G.say(n.shown_name(),Loc.t("amistad_diario_"+id)[k-2],n.voice,_daily.bind(id),n)
		return true
	return false

func _shirt(step: int, resume: Callable) -> void:
	var data := _record("edmundo")
	data.camiseta = true
	_write("edmundo",data)
	if step==4:
		_finish("edmundo",step,resume)
	else:
		G._save(G.save_si)
		if resume.is_valid(): resume.call()

func _daily(id: String) -> void:
	var data := _record(id)
	data.chat_day = G.day_n
	_write(id,data)

func _finish(id: String, step: int, resume := Callable()) -> void:
	var data := _record(id)
	var heard: Array = data.get("heard",[])
	if str(step) in heard:
		return
	# A lower chapter heard out of order need not change the visible quote.
	var previous := note(id)
	var first := not has_confidence()
	heard.append(str(step))
	data.heard = heard
	data.chat_day = G.day_n
	_write(id,data)
	if step==3 and GIFTS.has(id):
		var item: String = GIFTS[id]
		G.inventario.add_item(item)
		G.hud.toast(Loc.t("amistad_bocata") if id=="mariajo" else G.comunidad.name_of(id)+"  ·  +1 "+Loc.t("inv_n_"+item),3.0)
	var updated: bool = previous!=note(id) and G.comunidad.met(id)
	if updated:
		G.stats.get(G.NovedadesS.STAMPS,{}).get("com_folk",{}).erase(id)
	if updated and first:
		# Let a gift or the neighbour's introduction finish first.
		G.comunidad.note("%s\n%s → %s" % [Loc.t("amistad_anotado") % G.comunidad.name_of(id),Loc.t("m_comunidad"),Loc.t("com_folk").capitalize()])
	elif step==4:
		G.hud.toast(Loc.t("amistad_anotado") % G.comunidad.name_of(id),4.0)
	G._save(G.save_si)
	if resume.is_valid():
		resume.call()

func _ask_fran(n) -> void:
	var options := []
	for i in 2:
		options.append([Loc.t("amistad_consejo")[i],_advise.bind(n,G.phase,i)])
	G.ask(n,n.shown_name(),Loc.t("amistad_pregunta"),options)

func _advise(n, phase: String, index: int) -> void:
	G.phase = phase
	G.say(n.shown_name(),Loc.t("amistad_fran_respuesta")[index],n.voice,_advised.bind(index),n)

func _advised(index: int) -> void:
	G.stats.consejo_fran = index
	_finish("ruz_hijo",4)

func _ask_izan(n) -> void:
	var options := []
	for i in 2:
		options.append([Loc.t("amistad_gym_opciones")[i],_route.bind(G.phase,i)])
	G.ask(n,n.shown_name(),Loc.t("amistad_gym_pregunta"),options)

func _route(phase: String, index: int) -> void:
	G.phase = phase
	G.stats.consejo_izan = index
	_finish("izan_pre",3)

func _answer(id: String) -> void:
	var data := _record(id)
	data.answer = true
	_write(id,data)
	G._save(G.save_si)

## Four alternating lines, using the existing corrillo timing and poses.
func conversation(c: Dictionary, roll: float) -> void:
	if c.has("scripted") or roll>=0.45 or _name().is_empty() or G.player.p.distance_to(c.a.p)>14.0:
		return
	for pair in PAIRS:
		if c.a.id not in pair or c.b.id not in pair or level(pair[0])<3:
			continue
		if c.a.id!=pair[0]:
			var first = c.b
			c.b = c.a
			c.a = first
		c.scripted = Loc.t("amistad_corro_"+pair[0]+"_"+pair[1]).map(func(line): return String(line).replace("{nombre}",_name()))
		return
