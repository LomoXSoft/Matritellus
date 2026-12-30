extends RefCounted
## The heirloom is a return, independent of the two shops' rotating stock.
## This chapter can wait while another errand owns the objective.
const Product = preload("res://scripts/mueble.gd")
const SKU := "aparador_eufrasia"
const PEOPLE := ["maruja","josefa","paca"]
const DISPLAY := Vector3(0, 0.015, 11.36)
var G
var exhibit
var before := "play"

func _init(game) -> void:
	G = game

func stage() -> String:
	if G.chavisca or G.coop or not G.stats.get("careta_done",false) or (G.viaje != null and G.viaje.visiting()):
		return ""
	return String(G.stats.get("trapos","wait"))

func done() -> bool:
	return stage()=="done"

func active() -> bool:
	return stage() in ["josefa","paca","tienda","casa"]

func _morning() -> bool:
	return stage()=="wait" and G.universidad.done() and G.day_n>int(G.stats.get("careta_dia",-1)) and G.clock>=8.0 and G.clock<12.0

func tick() -> void:
	var st := stage()
	if is_instance_valid(exhibit) and (st!="tienda" or not G.indoors or G.inside_of!=exhibit.get_parent()):
		exhibit.free()
		exhibit = null
	if st in ["","done"] or G.phase not in ["play","free"] or G.dlg!=null or G.cine_lock or G.side!=null or G.in_mission():
		return
	if st=="wait":
		if _morning() and G.phone_call==null and not G.llamadas.pending("maruja") and G.named.has("maruja"):
			G.llamadas.ring({"npc":"maruja","lines":"trapos_call","plain":true,"free_hands":true,
				"valid":_morning,"after":_advance.bind("maruja")})
		return
	if st=="tienda" and G.indoors and G.muebles.here=="cash_mover" and not is_instance_valid(exhibit):
		exhibit = Product.new()
		G.inside_of.add_child(exhibit)
		exhibit.position = DISPLAY
		exhibit.build(SKU)
		var tag := Label3D.new()
		tag.text = Loc.t("trapos_tag")
		tag.position.y = 1.24
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size = 48
		tag.pixel_size = 0.005
		tag.layers = 1<<10
		exhibit.add_child(tag)
	if st=="casa" and G.phone_call==null and G.indoors and G.inside_of==G.casa and _placed():
		G.say(Loc.t("trapos_name"),Loc.t("trapos_fondo"),"old_f",read_book.bind(true))

func _placed() -> bool:
	# The returned piece is usually last. Ignore the editor's draft.
	var items: Array = G.muebles.state.get("items",[])
	for i in range(items.size()-1,-1,-1):
		if items[i].sku==SKU:
			return items[i].room!=""
	return false

func givers(free_hands: bool) -> Array:
	var id := stage()
	return [G.named[id]] if free_hands and id in PEOPLE and G.named.has(id) else []

func visit() -> Array:
	var st := stage()
	if st in PEOPLE and G.named.has(st):
		var n = G.named[st]
		return [Loc.t("obj_trapos_"+st),n.p,n]
	if st=="tienda":
		return [Loc.t("obj_trapos_tienda"),G.world.cash_mover.dentro.door_out]
	if st=="casa":
		return [Loc.t("obj_trapos_casa"),G.places["home"]["p"]]
	return []

func talk(n) -> bool:
	var st := stage()
	if G.side!=null or st not in PEOPLE or n.id!=st:
		return false
	if st=="maruja":
		G.say(n.shown_name(),Loc.t("trapos_maruja"),n.voice,func():
			G._offer(n,Loc.t("trapos_title"),_begin,false,"step",G._show_step))
	else:
		G.say(n.shown_name(),Loc.t("trapos_"+st),n.voice,_advance.bind("paca" if st=="josefa" else "tienda"))
	return true

func _begin() -> void:
	G.hud.show_card(Loc.t("trapos_title"),"")
	_advance("josefa")

func _advance(st: String) -> void:
	G.stats["trapos"] = st
	G._save(G.save_si)
	G._show_step()

func near() -> bool:
	return (is_instance_valid(exhibit) and G.side==null and G.inside_of==exhibit.get_parent()
		and G.muebles.here=="cash_mover" and stage()=="tienda"
		and G.player.p.distance_to(G.inside_of.spot(DISPLAY.x,DISPLAY.z))<1.65)

func inspect() -> void:
	G.muebles.panel.inspect_item(SKU)

func claim() -> void:
	if not near():
		return
	before = G.phase
	G.ask(null,Loc.t("trapos_tag"),Loc.t("trapos_q"),[
		[Loc.t("trapos_brass"),_answer.bind("brass")],
		[Loc.t("trapos_spoon"),_answer.bind("spoon")],
		[Loc.t("trapos_key"),_answer.bind("key")]])

func _answer(answer: String) -> void:
	G.phase = before
	if stage()!="tienda":
		return
	if answer!="spoon":
		G.say(Loc.t("trapos_tag"),Loc.t("trapos_wrong_"+answer),"old_f")
		return
	var state: Dictionary = G.muebles.state
	var added: bool = G.muebles.owned(SKU)==0
	if added:
		state.items.append({"uid":int(state.next),"sku":SKU,"room":"","x":0,"z":0,"turn":0})
		state.next = int(state.next)+1
	G.stats["trapos"] = "casa"
	if not G._save(G.save_si):
		G.stats["trapos"] = "tienda"
		if added:
			state.items.pop_back()
			state.next -= 1
		return
	G.say(Loc.t("trapos_tag"),Loc.t("trapos_return"),"old_f",G._show_step)

func read_book(first := false) -> void:
	G.say(Loc.t("trapos_book"),Loc.t("trapos_page"),"old_f",_finish if first else null)

func _finish() -> void:
	if stage()!="casa":
		return
	G.stats["trapos"] = "done"
	G.add_pc(5)
	G.hud.stamp(Loc.t("stamp_done"))
	G.diario.publish("trapos")
	G.chismes.mission_over("trapos")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
