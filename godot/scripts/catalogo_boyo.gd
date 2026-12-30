extends RefCounted

const Market = preload("res://scripts/mercao.gd")
const Goods = preload("res://scripts/genero_mercao.gd")
const Dogs = preload("res://scripts/perros.gd")
const Food = preload("res://scripts/comida.gd")
const SECTIONS := ["comida","bazar"]
# El mercao también vende prendas fuera del probador. En la parada
# de alfombras hay babuchas, pero la alfombra sigue siendo menaje.
const EXCLUDED := ["m_chandal","m_bragas","m_bragas4","m_pijama","m_calcetines",
	"m_cinturon","m_bolso","m_monedero","m_babuchas"]
var G
var clerk
var inside
var observing := false
var quiet := 0.0
var cooldown := 0.0
var next_line := 0

func setup(game,n,room) -> void:
	G = game
	clerk = n
	inside = room

# Two visits at most. The remaining free time belongs to the neighbourhood
# and to the same events as the other off-duty shopkeepers.
var activity := ""
var arrived := false
var _next_aside := 0.0
var _stroll_at := INF

func _visit() -> Array:
	var h: float = G.clock
	if G.weekday == 6:
		if h >= 10 and h < 14:
			return ["plaza",14.0]
		if h >= 16 and h < 22:
			return ["molino",22.0]
	elif h >= 14 and h < 17:
		return ["precios" if G.weekday in [0,2,4] else "barrio",17.0]
	elif h >= 21:
		# The nearest terrace is too far for a round trip during siesta.
		if G.weekday in [1,3]:
			return ["tapa",24.0]
		if G.weekday == 5:
			return ["plaza",24.0]
	return ["barrio",9.0 if h < 9 and G.weekday != 6 else 24.0]

func _destination(kind: String) -> Vector2:
	match kind:
		"precios":
			var fruit = G.named.get("frutero_zaragoza")
			if fruit != null:
				return G._pavement(G.mostrador.posts[fruit.id])
		"tapa":
			if not G.rondas.zones.bar.is_empty():
				return G.paseos.horarios.closest(G.rondas.zones.bar,inside.out_spawn)
		"plaza":
			if not G.rondas.zones.square.is_empty():
				return G.rondas.zones.square.front()
		"molino":
			return G._pavement(MapData.poi("Molino del Tío Genaro"))
	return G.paseos.walk_spot(clerk)

func reset_walk() -> void:
	activity = ""
	arrived = false
	if G.paseos != null:
		G.paseos.horarios.clear(clerk.id)

# Return true while the street owns the actor. During a door fade we can
# restore his counter immediately, even after skipping time in front of him.
func outside(working: bool, entering: bool) -> bool:
	var p = G.paseos
	if p == null:
		return false
	var n = clerk
	var h = p.horarios
	if entering or G.inside_of == inside or not p.on:
		if p.out(n):
			p.recall(n)
			reset_walk()
		return false
	if p._in_dialogue(n) or (p.out(n) and n.state in ["down","fly"]):
		return true
	if working or p._wanted(n) or p._fetch.has(n.id):
		if p.out(n):
			p.interrupt(n)
			h.cancel(n)
			n.still = false
			p.fetch(n,p.walk_spot(n))
			if p.out(n):
				return true
			reset_walk()
		return false
	if G.phase not in ["free","play"] or n.state not in ["idle","walk"] or p.corrillo_with(n):
		return p.out(n)
	if not p.out(n):
		reset_walk()
		if not p.take(n,inside.out_spawn) or not p.out(n):
			return false
	if G.eventos != null and G.eventos.keeper_at(n.id):
		if activity != "":
			reset_walk()
		return true
	var visit := _visit()
	var kind: String = visit[0]
	var end: float = visit[1]
	var home: Vector2 = p.walk_spot(n)
	var before_shift := end == 9.0 or end == 17.0
	if before_shift and h.return_due(n,home,end):
		kind = "volver"
	if activity != kind:
		h.cancel(n)
		activity = kind
		arrived = false
		_stroll_at = INF
	if not arrived:
		var local := kind in ["volver","barrio"]
		var to: Vector2 = home if local else h.destination(n,kind,_destination)
		var result: int = h.trip(n,kind,to,end,local,home if before_shift else Vector2.INF)
		if result == h.WAIT:
			return true
		p.settle(n)
		if result == h.PLACE:
			p._put(n,to)
		n.home = n.p
		n.still = true
		arrived = true
		if kind in ["precios","tapa"]:
			_stroll_at = h.seconds() + (40.0 if kind == "precios" else 65.0)
			if kind == "precios" and G.named.has("frutero_zaragoza"):
				var dir: Vector2 = G.mostrador.posts.frutero_zaragoza-n.p
				n.h = atan2(dir.x,dir.y)
		elif kind in ["barrio","plaza","molino"]:
			p.stroll(n,to,85.0 if kind == "barrio" else 55.0)
	elif h.seconds() >= _stroll_at:
		_stroll_at = INF
		p.stroll(n,n.p,40.0)
	if kind != "volver" and not G.indoors and n.visible and not n.is_barking() and G.time >= _next_aside and n.p.distance_squared_to(G.player.p)<81:
		n.bark(Loc.t("boyo_paseo_"+kind).pick_random(),3.6)
		_next_aside = G.time+randf_range(30,48)
	return true

func _present() -> bool:
	return G.indoors and G.inside_of==inside and not clerk.away and clerk.state=="idle"

# Se queda manso en cuanto le vuelves a mirar. También le corta el
# desahogo cualquier otro cliente que siga dentro.
func tick(dt: float) -> void:
	if not _present() or G.phase not in ["play","free"]:
		quiet = 0
		observing = false
		return
	var diff: Vector2 = clerk.p-G.player.p
	var seen := diff.length_squared()<3.24 or diff.normalized().dot(Vector2(sin(G.player.h),cos(G.player.h)))>.32
	if not seen:
		for n in G.npcs:
			if n!=clerk and not n.away and n.p.distance_squared_to(clerk.p)<225:
				seen = true
				break
	cooldown = maxf(0,cooldown-dt)
	if seen:
		if quiet>=4 and clerk.is_barking():
			clerk.bark(Loc.t("boyo_ejem").pick_random(),2.6)
		quiet = 0
		observing = true
		return
	quiet += dt
	if quiet>=4 and cooldown<=0 and not clerk.is_barking():
		var lines: Array = Loc.t("boyo_solo")
		clerk.bark(lines[next_line%lines.size()],4.5)
		next_line += 1
		cooldown = 14
	observing = false

func talk(before: String) -> void:
	G.ask(clerk,clerk.shown_name(),Loc.t("venta_q_boyo").pick_random(),[
		[Loc.t("venta_comprar"),menu.bind(before)],
		[Loc.t("venta_hablar"),G.mostrador._chat.bind(clerk,before)],
		[Loc.t("venta_nada"),G.mostrador._no.bind(clerk,before)]])

func menu(before: String) -> void:
	var options := []
	for group in SECTIONS:
		options.append([Loc.t("boyo_"+group),browse.bind(group,before)])
	options.append([Loc.t("venta_nada"),G.mostrador._no.bind(clerk,before)])
	G.ask(clerk,clerk.shown_name(),Loc.t("boyo_elige"),options)

func _tobacco() -> bool:
	return not G.chavisca and G.tomasa!=null and G.tomasa.done()

static func price(base: int) -> int:
	return ceili(base*1.25)

func catalog(group: String) -> Dictionary:
	var result := {}
	if group not in SECTIONS: return result
	var items: Dictionary = G.mostrador.goods_catalog
	var list := items.keys()
	for stock in Goods.STALLS.values():
		for id in stock:
			if not id in list: list.append(id)
	list.append("kebab")
	for id in list:
		if id in EXCLUDED: continue
		if id in ["cajetilla","pitillo"] and not _tobacco(): continue
		var edible: bool = id in Goods.MEALS or id in Goods.GREENS or id in Goods.GROCERIES or id in ["cafe","vino","roster","kebab","m_comino","m_te","m_ras","m_curcuma"]
		if edible!=(group=="comida"): continue
		var base: int = items[id].price if items.has(id) else Market.retail_price(id)
		if id=="galletas_perro": base = Dogs.BISCUIT_PRICE
		if id=="kebab": base = Food.PRICE
		if base<=0: continue
		result[id] = {"price":price(base),"name":"inv_n_"+id,"units":Dogs.BISCUIT_PACK if id=="galletas_perro" else 1}
	return result

func browse(group: String,before: String) -> void:
	G.mostrador._back(before)
	if not _present() or not inside.open: return
	var entries := catalog(group)
	G.mostrador._window(clerk,{"id":"boyo","goods":entries.keys(),"catalog":entries,"trade":buy.bind(group)},before)

func buy(id: String,group: String) -> bool:
	if not _present() or not inside.open: return false
	var entries := catalog(group)
	if not entries.has(id): return false
	var cost: int = entries[id].price
	if cost>G.money:
		G.hud.toast_warning(Loc.t("t_vino_no_money")%cost,3)
		return false
	if id=="pitillo":
		G.fumar.give(1)
	else:
		G.inventario.add_item(id,entries[id].units)
	G.money -= cost
	G._refresh_counts()
	if not G.coop: G._save(G.save_si)
	return true
