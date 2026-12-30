extends RefCounted
## Sentando cátedra. A second thread after the racing lesson, independent of G.side.
const COST := 10
const PRIZE := 5
const DAILY := 5
const PIECES := {"posavasos":1,"serijo":2,"esterilla":2,"espuerta":3,"tapete":1,"jersey":4,"bufanda":2,"gorro":2,"manta":3}
const Yarn = preload("res://scripts/lana.gd")
const Creator = preload("res://scripts/creator.gd")
const Plait = preload("res://scripts/pleita.gd")
const Crochet = preload("res://scripts/ganchillo.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")

class Asuncion extends RefCounted:
	var look_data: Dictionary = Centre.TABLE_LOOKS["asuncion"]
	var voice := "old_f"
	func shown_name() -> String:
		return Loc.t("n_asuncion")

var G
var panel
var plait
var crochet
var before := "play"
var opening := 0.0
var tutorial := false
var hid_player := false

func _init(game) -> void:
	G = game

func school():
	return G.world.comunal

func done() -> bool:
	return bool(G.stats.get("uc_done",false))

func legacy() -> bool:
	return G.stats.has("trapos")

func offered() -> bool:
	return not G.coop and not G.chavisca and (G.stats.get("xandro_won",false) or legacy())

func active() -> bool:
	return offered() and not done() and (G.stats.has("uc_call") or G.stats.has("uc_open"))

func opened() -> bool:
	return G.chavisca or done() or bool(G.stats.get("uc_open",false))

func restore() -> void:
	opening = 0.0
	if panel!=null and panel.visible:
		panel.close()
	if hid_player:
		G.player.visible = true
		hid_player = false
	if school()!=null:
		school().set_school(opened())

func needs_call() -> bool:
	return offered() and not done() and not active() and not legacy() and not G.viaje.visiting()

func tick(dt: float) -> void:
	if opening>0.0:
		opening = maxf(0.0,opening-dt)
		if opening<=0.0:
			G.cam_fixed = null
			G.cine_lock = false
			G._show_step()
		return
	if G.phase not in ["play","free"] or G.indoors or G.cine_lock or G.side!=null or G.dlg!=null or G.phone_call!=null:
		return
	if needs_call() and not G.in_mission() and not G.llamadas.pending("asuncion"):
		G.llamadas.ring({"npc":"asuncion","contact":Asuncion.new(),"lines":"uc_call","plain":true,"valid":needs_call,
			"free_hands":true,"after":_invited})

func _invited() -> void:
	G.stats.uc_call = true
	G.hud.show_card(Loc.t("uc_title"),"")
	G._save(G.save_si)
	G._show_step()

func objective() -> String:
	if done(): return Loc.t("log_done")
	return Loc.t("uc_obj_aula") if opened() else Loc.t("uc_obj")%COST

func guides() -> bool:
	if not active() or G.viaje.visiting(): return false
	if G.indoors: return G.inside_of==school().aula
	if G.player.p.distance_to(school().door)<3.0: return true
	if legacy(): return false
	return G.stats.has("careta_done") or (not G.stats.get("eco_called",false) and not G.stats.has("eco_done"))

func visit() -> Array:
	if not active() or G.viaje.visiting(): return []
	var a = school().aula
	return [objective(),a.ORIGIN+a.TABLE-Vector2(0,1.2) if G.inside_of==a else school().door]

func here() -> bool:
	if G.coop or G.viaje.visiting() or G.in_car!=null or G.cine_lock or G.phase not in ["play","free"] or G.side!=null or G.dlg!=null or G.phone_call!=null:
		return false
	var c = school()
	if c==null: return false
	if not G.indoors:
		return not c.aula.open and offered() and G.player.p.distance_to(c.door)<2.05
	return G.inside_of==c.aula and G.player.p.distance_to(c.aula.ORIGIN+c.aula.TABLE)<2.14

func cold() -> bool:
	# The village has rain and an actual calendar, but no thermometer.
	var calendar = G.recuerdos
	return G.raining or (calendar!=null and (calendar.current=="navidad" or calendar.today>=1201 or (calendar.today>0 and calendar.today<301)))

func wool_side() -> bool:
	return (G.chavisca or done()) and G.player.p.x>school().aula.ORIGIN.x+0.18

func prompt() -> String:
	if G.indoors and wool_side(): return Loc.t("gan_prompt")
	return Loc.t("uc_taller") if G.indoors else Loc.t("uc_abrir")%COST

func interact() -> void:
	if not here(): return
	before = G.phase
	if not G.indoors:
		if G.pc<COST:
			G.hud.toast_warning(Loc.t("t_puente_short")%[COST,G.pc],4.0)
			return
		G.phase = "talking"
		G.ask(null,Loc.t("uc_name"),Loc.t("uc_pago")%[COST,G.pc],[[Loc.t("uc_yes"),_pay],[Loc.t("uc_luego"),_return]])
	elif wool_side():
		if crochet==null:
			crochet = Crochet.new()
			G.hud.root.add_child(crochet)
		panel = crochet
		tutorial = false
		panel.begin(self,false)
	elif G.chavisca or done():
		_weave(false)
	else:
		_view()
		_line("asuncion","uc_padre",_line.bind("felipe","uc_frio",_line.bind("asuncion","uc_prisa",
			_line.bind("felipe","uc_clase",_weave.bind(true)))))

func _pay() -> void:
	_return()
	if not here() or G.pc<COST or opened(): return
	G.pc -= COST
	G.stats.uc_open = true
	if not G._save(G.save_si):
		G.stats.erase("uc_open")
		G.pc += COST
		return
	G._refresh_counts()
	var c = school()
	c.set_school(true,true)
	G.cine_lock = true
	opening = 1.85
	G.cam_fixed = [c.transform*Vector3(7,3.1,10.15),c.transform*Vector3(8.42,2.21,3.6)]
	Sfx.jingle([392,494,587,784],0.13)
	G.hud.toast(Loc.t("uc_inaug"),2.6)

func _view() -> void:
	var a = school().aula
	if G.player.visible:
		G.player.visible = false
		hid_player = true
	G.phase = "talking"
	G.cam_fixed = [a.position+Vector3(0,2.14,3.96),a.position+Vector3(0,1.21,6.35)]

func _line(id: String,key: String,after: Callable) -> void:
	G.say(Loc.t("n_"+id),Loc.t(key),"old_f" if id=="asuncion" else "old_m",after,school().aula.people[id])

func _return() -> void:
	if hid_player:
		G.player.visible = true
		hid_player = false
	G.cam_fixed = null
	G.phase = before
	G._input_lock = 0.2
	G._show_step()

func _weave(first: bool) -> void:
	tutorial = first
	if plait==null:
		plait = Plait.new()
		G.hud.root.add_child(plait)
	panel = plait
	panel.begin(self,first)

func completed(sku: String) -> void:
	panel.close()
	_view()
	if tutorial:
		_line("felipe","uc_marca",_plate)
	else:
		var amount := mini(remaining(),int(PIECES[sku]))
		var teacher := "asuncion" if panel==crochet else "felipe"
		var garment := Yarn.GARMENTS.has(sku)
		var keep: Callable = _keep_garment.bind(sku) if garment else _keep.bind(sku,false)
		var choices := [[Loc.t("gan_wear" if garment else "uc_keep"),keep]]
		if amount>0:
			choices.append([Loc.t("uc_give")%amount,_donate.bind(sku)])
		else:
			choices.append([Loc.t("uc_full"),Callable()])
		var item = Loc.t(("gan_" if garment else "mueble_")+sku)
		G.ask(school().aula.people[teacher],Loc.t("n_"+teacher),Loc.t("uc_result")%item,choices)

func _plate() -> void:
	var a = school().aula
	G.cam_fixed = [a.position+Vector3(-3.9,1.48,7.19),a.position+Vector3(-3.9,1.42,10.51)]
	G.say(Loc.t("uc_name"),Loc.t("uc_placa"),"old_m",_question)

func _question() -> void:
	_view()
	G.ask(school().aula.people.felipe,Loc.t("n_felipe"),Loc.t("uc_q"),
		[[Loc.t("uc_hechos"),_reply.bind("uc_si")],[Loc.t("uc_compra"),_reply.bind("uc_no")]])

func _reply(key: String) -> void:
	_line("felipe",key,_line.bind("felipe","uc_invierno",_discount))

func _discount() -> void:
	G.ask(school().aula.people.felipe,Loc.t("n_felipe"),Loc.t("uc_mes"),[[Loc.t("uc_rebaja"),_punchline]])

func _punchline() -> void:
	_line("felipe","uc_espera",_line.bind("asuncion","uc_foto",_line.bind("felipe","uc_entierro",
		_line.bind("asuncion","uc_atajo",_keep.bind("serijo",true)))))

func _keep(sku: String,first: bool) -> void:
	if first and done():
		_return()
		return
	var state: Dictionary = G.muebles.state
	state.items.append({"uid":int(state.next),"sku":sku,"room":"","x":0,"z":0,"turn":0})
	if sku in ["tapete","manta"]: state.items.back().yarn = crochet.recipe()
	state.next += 1
	if first:
		G.stats.uc_done = true
		G.add_pc(PRIZE)
	if not G._save(G.save_si):
		state.items.pop_back()
		state.next -= 1
		if first:
			G.stats.erase("uc_done")
			G.pc -= PRIZE
			G._refresh_counts()
		_return()
		return
	_return()
	if first:
		G.chismes.mission_over("universidad")
		G.hud.stamp(Loc.t("stamp_done"))
		G._mission_done()
		G.hud.toast(Loc.t("uc_done")%PRIZE,5.0)
	else:
		G.hud.toast(Loc.t("uc_casa")%Loc.t("mueble_"+sku),3.0)

func remaining() -> int:
	if G.chavisca or not G.pc_on(): return 0
	if int(G.stats.get("uc_day",-1))!=G.day_n: return DAILY
	return maxi(0,DAILY-int(G.stats.get("uc_pc",0)))

func _donate(sku: String) -> void:
	var paid := mini(remaining(),int(PIECES[sku]))
	if paid==0:
		if Yarn.GARMENTS.has(sku): _keep_garment(sku)
		else: _keep(sku,false)
		return
	var old_day := int(G.stats.get("uc_day",-1))
	var old_pc := int(G.stats.get("uc_pc",0))
	var gifts: Dictionary = G.stats.get("uc_donados",{})
	var count := int(gifts.get(sku,0))
	G.stats.uc_pc = DAILY-remaining()+paid
	G.stats.uc_day = G.day_n
	gifts[sku] = count+1
	G.stats.uc_donados = gifts
	var yarn_key := "uc_abrigo" if sku=="jersey" else "uc_"+sku
	var wool: bool = sku in Crochet.WORKS
	var previous := int(G.stats.get(yarn_key,-1))
	if wool: G.stats[yarn_key] = crochet.recipe()
	var debut: bool = sku=="jersey" and not G.stats.get("uc_padre_jersey",false)
	if debut: G.stats.uc_padre_jersey = true
	G.add_pc(paid)
	if not G._save(G.save_si):
		if debut: G.stats.erase("uc_padre_jersey")
		if wool:
			if previous<0: G.stats.erase(yarn_key)
			else: G.stats[yarn_key] = previous
		G.pc -= paid
		G._refresh_counts()
		G.stats.uc_day = old_day
		G.stats.uc_pc = old_pc
		gifts[sku] = count
		if count==0: gifts.erase(sku)
	else:
		school().aula.sync_gifts()
		if wool:
			var piece: String = Loc.t(("gan_" if Yarn.GARMENTS.has(sku) else "mueble_")+sku)
			G.hud.toast(Loc.t("gan_centro")%[piece,paid,remaining()],4.5)
		else:
			G.hud.toast(Loc.t("uc_centro" if sku=="serijo" else "uc_aula")%[paid,remaining()],4.5)
		if debut:
			_fathers_jumper()
			return
	_return()

func _keep_garment(sku: String) -> void:
	var opt: int = Yarn.GARMENTS[sku]
	var model := Yarn.model(opt)
	var collection: String = Yarn.COLLECTIONS[opt]
	var code: int = crochet.recipe()
	var own: Dictionary = G.armario_owned().duplicate(true)
	var old := {}
	var keys := ["uc_padre_jersey",collection,"armario","tintes"]
	for k in keys:
		if G.stats.has(k): old[k] = G.stats[k]
	var recipes: Array = G.stats.get(collection,[]).duplicate()
	var same := recipes.any(func(item): return int(item)==code)
	if not same: recipes.append(code)
	G.stats[collection] = recipes
	if model not in own[str(opt)]: own[str(opt)].append(model)
	G.stats.armario = own
	if sku=="jersey":
		var primary: int = Yarn.selection(code)[0]
		if primary not in own["2"]: own["2"].append(primary)
		var dyes: Array = G._owned_dyes(opt,model)
		if primary not in dyes: dyes.append(primary)
		G.stats.tintes = G.stats.tintes.merged({G._dye_key(opt,model):dyes},true)
		G.stats.uc_padre_jersey = true
	if not G._save(G.save_si):
		for k in keys:
			if old.has(k): G.stats[k] = old[k]
			else: G.stats.erase(k)
		_return()
		return
	G.hud.toast(Loc.t("gan_repeat") if same else Loc.t("gan_saved")%Loc.t("gan_"+sku),3.3)
	if sku=="jersey" and not old.get("uc_padre_jersey",false): _fathers_jumper()
	else: _return()

func _fathers_jumper() -> void:
	# Hers and the player's are different jumpers, even on a donation.
	_line("asuncion","gan_padre",_line.bind("felipe","gan_ahora",_line.bind("asuncion","gan_pon",_try_on)))

func _try_on() -> void:
	school().aula.dress_felipe(true)
	_line("felipe","gan_mio",_line.bind("asuncion","gan_resucita",_return))
