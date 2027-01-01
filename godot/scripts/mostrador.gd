extends Node
## Buying from whoever serves, the shops' slot for a mission's thing, and the coffee (the user, 10 Dec 2026: «los que
## salen 3D giratorios serán objetos de misión: Bate, Carteles, Spray, el Tabaco para Tomasa, el Don Sifón para Vasile,
## el Café para Wenceslao... Fuera de misión no estarán y se comprarán hablando con el dependiente (Tabaco, Don Sifón,
## Café, ...) así podemos poner un hueco en cada comercio para "spawn de objeto de misión" sin que se pisen entre ellos.
## (Además el café podemos darle el efecto de que andas/corres un 25% más rápido durante 24 horas in-game)»; and his
## answers: cashiers with no name for now at the Mercamona and the MasAhorro, a waiter with no name at the doors of the
## Rize and the Onis Café, Josefa's knickers a mission's thing).
##
##   - talk(n): the clerk of a shop open and stocked asks what it will be: one answer per thing sold («Café pa llevar ·
##     Comprar (1 €)», not to be taken without the money), «Hablar» (their own talk, as ever) and «Nada». Not while their
##     own mission wants them (the chino while Tomasa's tobacco is to be bought, the fishmonger while Pili's fish is).
##   - Who sells what (shops()): the estanco tobacco (once Tomasa's errand is done, estanquera.gd stocked); los chinos
##     tobacco (the same), Don Sifón and coffee; the Noche and the Merkocarry Don Sifón and coffee; the Mercamona and the
##     MasAhorro Don Sifón; the Rize and the Onis Café coffee. Tobacco: sealed packs, 6 €, singles at los chinos, 1 €; Don Sifón 8 €
##     (vasile.gd); a coffee 1 €.
##   - The cashiers and waiters with no name of their own (CLERKS): there while their place is open, gone (where nobody
##     sees it) when it shuts. The Noche's behind its till; the others before their doors till their shops are built
##     inside.
##   - The slot (hueco): one spot in each shop where a mission's thing turns, one mission at a time (Tomasa's tobacco has
##     the chinos' while she waits for it). Wenceslao El Multiusos's errand (multiusos.gd wants): his coffee or his
##     tobacco turns in the slot of every open shop that sells it till you have one, bought there with the button.
##   - The coffee: drunk from the bag, on foot you go a quarter faster for 24 hours of the game's (speed()); another one
##     starts the 24 hours again (it does not add up). A tab by the map says how long it has left.

const Till = preload("res://scripts/caja.gd")
const Produce = preload("res://scripts/genero_mercao.gd")
const GOODS := {
	"cajetilla": {"price": 6, "name": "inv_n_cajetilla"},
	"pitillo": {"price": 1, "name": "inv_n_pitillo"},
	"vino": {"price": 8, "name": "inv_n_vino"},
	"roster": {"price": 2, "name": "inv_n_roster"},
	"gaseosa": {"price": 1, "name": "inv_n_gaseosa"},
	"cafe": {"price": 1, "name": "inv_n_cafe"},
}
var goods_catalog := GOODS.duplicate()
const CAFE_HOURS := 24.0
const CAFE_SPEED := 1.25
const REACH := 2.0               # how near a slot's thing you have to be to buy it
const EVERY := 0.5
## the cashiers and waiters with no name (the user's answers, 10 Dec 2026): [look, voice]
const CLERKS := {
	"boyo": [{"top":1,"shirt":0x236b61,"hair":0x261910,"skin":0xbd8055,"build":.86,"hair_style":13,"brows":1,"face":0,"hat":""},"adult_m"],
	"frutera_cajal": [{"top":0,"shirt":0xfdf6ec,"mandil":0x2f9a4a,"hair":0x5c3122,"hair_style":29,
		"lashes":1,"eyes":8,"brows":9,"blush":2,"earrings":2},"adult_f"],
	"frutero_zaragoza": [{"top":0,"shirt":0x768fa7,"mandil":0x2f5fb8,"hair":0x533428,"face":8,"hair_style":1},"adult_m"],
	"cajera_noche": [{"top":15, "shirt":0xc92032, "shirt2":0xfff4df, "bottom":3, "shoe_type":14, "shoes":0x292234,
		"skin":0xeab38c, "hair":0x68606e, "hair_style":1, "brows":0, "brow_color":0x4b3443, "lashes":1, "glasses":8,
		"glasses_color":0x631637, "earrings":5, "build":1.13, "hat":""}, "adult_f"],
	"cajera_mercamona": [{"top":39, "shirt":0x157449, "bottom":1, "shoe_type":5, "shoes":0xf9eed6,
		"skin":0xf1c7a3, "hair":0xb4431c, "hair_style":35, "brows":0, "eyes":1, "eye_color":0x496b3d,
		"mark":1, "lashes":1, "earrings":12, "build":0.95, "hat":""}, "adult_f"],
	"cajera_masahorro": [{"top":44, "shirt":0xe8a623, "shoe_type":0, "shoes":0x9b192a,
		"skin":0xd9a37c, "hair":0x201421, "hair_style":19, "brows":0, "eyes":2, "lashes":2, "mark":2,
		"earrings":2, "build":1.02, "hat":""}, "adult_f"],
	"camarero_rize": [{"top": 0, "shirt": 0xf4f1ea, "skin": 0xe9b58c, "hair": 0x1c1612, "hair_style": 36, "brows": 13, "face": 0,
		"eyes": 10, "ears": 1, "nose": 6,
		"build": 1.1, "hat": ""}, "adult_m"],
	"dependiente_vet": [{"top": 0, "shirt": 0xe9f2ee, "skin": 0xeab38c, "hair": 0x3a2a1e, "hair_style": 23, "brows": 1, "face": 0,
		"glasses": 1, "build": 1.0, "hat": ""}, "adult_m"],      # (the vet's of the Constitución, in pale green: vet2_dentro.gd)
	"camarero_onis": [{"top": 0, "shirt": 0x1f1f24, "skin": 0xf0c4a0, "hair": 0x5a3a22, "hair_style": 39, "brows": 11, "face": 9,
		"eyes": 2, "bags": 1,
		"beard": 2, "build": 1.0, "hat": ""}, "adult_m"],
}

var G
var boyo
var chelo
var watching
var posts := {}                  # Fixed counter positions, even while the keeper is walking.
var clerks := {}                 # id -> their figure (npc.gd)
var _t := 0.0
var _through = null              # «Hablar»: the clerk whose own talk goes on (talk() lets them by once)
var _had_cafe := false

func setup(game) -> void:
	G = game
	for id in Produce.GREENS + Produce.GROCERIES + Produce.BAZAAR + Produce.NIGHT + ["m_horchata","m_chocolate"]:
		goods_catalog[id] = {"price":preload("res://scripts/mercao.gd").retail_price(id),"name":"inv_n_"+id}
	for id in CLERKS:
		var post: Array = _post(String(id))
		if post.is_empty():
			continue
		var n = G._make_npc(String(id), (CLERKS[id][0] as Dictionary).duplicate(), String(CLERKS[id][1]), post[0])
		n.still = true
		n.home = post[0]
		n.h = float(post[1])
		n.away = true
		n.visible = false
		n.sync()
		posts[id] = post[0]
		clerks[id] = n
		if id=="frutera_cajal":
			chelo = preload("res://scripts/chelo.gd").new(G,n)
		if id=="boyo":
			boyo = preload("res://scripts/catalogo_boyo.gd").new()
			boyo.setup(G,n,G.world.boyo.tienda)

# ---------------- the shops ----------------
func _w():
	return G.world if G != null and G.get("world") != null else null

## where a clerk with no name stands: [spot, heading]
func _post(id: String) -> Array:
	var w = _w()
	if w == null:
		return []
	match id:
		"boyo":
			if w.get("boyo")!=null:
				return [w.boyo.tienda.keeper_spot,PI/2]
		"frutera_cajal":
			if w.get("cajal_5") != null and w.cajal_5.fits:
				var p: Vector2 = w.cajal_5.spot(2.7,0.84)
				var d: Vector2 = w.cajal_5.spot(2.7,1.84)-p
				return [p,atan2(d.x,d.y)]
		"frutero_zaragoza":
			for house in MapData.houses:
				if house.id == "zaragoza_34":
					var u := Vector2(house.u[0],house.u[1]).normalized()
					var out := Vector2(-u.y,u.x)
					return [Vector2(house.o[0],house.o[1])+u*(0.28*house.len)+out*0.78,atan2(out.x,out.y)]
		"cajera_noche":
			if w.get("noche") != null and w.noche.get("tienda") != null:
				var t = w.noche.tienda
				var to: Vector2 = t.counter_front - t.keeper_spot
				return [t.keeper_spot, atan2(to.x, to.y)]
		"cajera_mercamona", "cajera_masahorro":      # (behind the first till of their inside: super_dentro.gd)
			var su = w.get(id.substr(7))
			if su != null and su.get("tienda") != null:
				var t = su.tienda
				var to: Vector2 = t.counter_front - t.keeper_spot
				return [t.keeper_spot, atan2(to.x, to.y)]
		"dependiente_vet":
			if w.get("vet2") != null and w.vet2.get("dentro") != null:
				return [w.vet2.dentro.clerk_spot, float(w.vet2.dentro.clerk_h)]
		"camarero_rize":
			if w.get("rize") != null and w.rize.get("door") is Vector2:
				return _by_door(w.rize.door)
		"camarero_onis":
			if w.get("salv_bar") != null and w.salv_bar.get("door_bar") is Vector2 and w.salv_bar.door_bar != Vector2.ZERO:
				return _by_door(w.salv_bar.door_bar)
	return []

## a step aside of a door, facing the street
func _by_door(door: Vector2) -> Array:
	var r: Dictionary = MapData.nearest_road(door, true)
	var out: Vector2 = ((r["p"] as Vector2) - door)
	out = out.normalized() if out.length() > 0.1 else Vector2(0, 1)
	var side := Vector2(-out.y, out.x)
	return [door + side * 1.3, atan2(out.x, out.y)]

## [{id, place (its hours), set (null: in the street), clerk, goods, slot, in}]
func shops() -> Array:
	var out: Array = []
	var w = _w()
	if w == null:
		return out
	for id in ["frutera_cajal","frutero_zaragoza"]:
		if clerks.has(id):
			out.append({"id":id,"place":null,"set":null,"clerk":clerks[id],"goods":Produce.GREENS,"slot":posts[id],"in":false})
	if boyo!=null:
		# No recibe objetos de misión. Su surtido se calcula al abrir la sección.
		out.append({"id":"boyo","place":w.boyo,"set":boyo.inside,"clerk":boyo.clerk,"goods":[],"slot":boyo.inside.counter_front,"in":true})
	var est = G.get("estanquera")
	if est != null and est.n != null and est._inside() != null:
		out.append({"id": "estanco", "place": est._shop(), "set": est._inside(), "clerk": est.n,
			"goods": ["cajetilla"] if est.stocked() else [], "slot": est._sale(), "in": true})
	var tom = G.get("tomasa")
	if w.get("chinos") != null and w.chinos.get("tienda") != null and tom != null:
		var g: Array = ["vino", "cafe"] + Produce.BAZAAR
		if tom.done() and not bool(G.chavisca):
			g.push_front("pitillo")
			g.push_front("cajetilla")
		out.append({"id": "chinos", "place": w.chinos, "set": w.chinos.tienda, "clerk": tom.keeper, "goods": g,
			"slot": w.chinos.tienda.tobacco_spot, "in": true})
	if w.get("noche") != null and w.noche.get("tienda") != null:
		out.append({"id": "noche", "place": w.noche, "set": w.noche.tienda, "clerk": clerks.get("cajera_noche"),
			"goods": ["vino", "cafe"] + Produce.NIGHT, "slot": w.noche.tienda.counter_front, "in": true})
	var pili = G.get("pili")
	if w.get("merkocarry") != null and w.merkocarry.get("tienda") != null and pili != null:
		out.append({"id": "merkocarry", "place": w.merkocarry, "set": w.merkocarry.tienda, "clerk": pili.cajera,
			"goods": ["vino", "cafe"] + Produce.GREENS + Produce.GROCERIES, "slot": w.merkocarry.tienda.counter_front, "in": true})
	for sid in ["mercamona", "masahorro"]:
		var su = w.get(sid)
		if su != null and su.get("tienda") != null:
			out.append({"id": sid, "place": su, "set": su.tienda, "clerk": clerks.get("cajera_" + sid),
				"goods": ["vino"] + Produce.GREENS + Produce.GROCERIES, "slot": su.tienda.slot, "in": true})
	if w.get("vet2") != null and w.vet2.get("dentro") != null:      # (nothing sold by talking: the dog biscuits turn by his counter, perros.gd)
		out.append({"id": "vet2", "place": w.vet2, "set": w.vet2.dentro, "clerk": clerks.get("dependiente_vet"),
			"goods": [], "slot": w.vet2.dentro.galletas, "in": true})
	if w.get("rize") != null and w.rize.get("door") is Vector2:
		out.append({"id": "rize", "place": w.rize, "set": null, "clerk": clerks.get("camarero_rize"),
			"goods": ["cafe"], "slot": w.rize.door, "in": false})
	if w.get("salv_bar") != null and w.salv_bar.get("door_bar") is Vector2 and w.salv_bar.door_bar != Vector2.ZERO:
		out.append({"id": "onis", "place": w.salv_bar, "set": null, "clerk": clerks.get("camarero_onis"),
			"goods": ["cafe"], "slot": w.salv_bar.door_bar, "in": false})
	return out

func shop(id: String) -> Dictionary:
	for s in shops():
		if String(s["id"]) == id:
			return s
	return {}

func open(s: Dictionary) -> bool:
	if s.id in ["frutera_cajal","frutero_zaragoza"]:
		return G.weekday != 6 and (8 <= G.clock and G.clock < 14 or G.weekday != 5 and 17 <= G.clock and G.clock < 20.5)
	if String(s["id"]) == "estanco":
		return bool(G.estanquera.open())
	var place = s["place"]
	return place == null or not place.has_method("open_at") or bool(place.open_at(int(G.weekday), float(G.clock)))

## the clerk behind the counter (or at the door), not out for a walk
func at_work(s: Dictionary) -> bool:
	var c = s["clerk"]
	if c == null or not is_instance_valid(c) or c.away:      # (not `visible`: the game hides whoever is far off)
		return false
	if G.get("paseos") != null and G.paseos != null and G.paseos.out(c):
		return false
	return true

# ---------------- what is said at the counter ----------------
func _shop_of(n) -> Dictionary:
	for s in shops():
		if s["clerk"] == n:
			return s
	return {}

## their own mission wants them: their talk, not the shop's
func _busy(n) -> bool:
	if n.id == "chino" and G.get("tomasa") != null and G.tomasa.stage() == "buy":
		return true
	if n.id == "pescadera" and G.get("pili") != null and G.pili.stage() == "fetch":
		return true
	return false

## the clerk asks what it will be (true: asked)
func talk(n) -> bool:
	if n == null:
		return false
	if _through == n:
		_through = null
		return false
	var s := _shop_of(n)
	if boyo!=null and n==boyo.clerk and boyo._present() and open(s) and G.in_car==null:
		boyo.talk(G.phase)
		return true
	if s.is_empty() or (s["goods"] as Array).is_empty() or not open(s) or not at_work(s) or _busy(n) or G.in_car != null:
		return false
	var before: String = G.phase
	# «Comprar» opens a window with what they sell (the user, 10 Dec 2026: "mejor que sea "Comprar" a secas y se abre una
	# ventana con los objetos disponibles, como con la ropa pero sin probador")
	var opts: Array = [[Loc.t("venta_comprar"), _window.bind(n, s, before)],
		[Loc.t("venta_hablar"), _chat.bind(n, before)],
		[Loc.t("venta_nada"), _no.bind(n, before)]]
	var q: String = "venta_q_" + String(n.id) if Loc.raw("venta_q_" + String(n.id)) != null else ("venta_q_camarero" if String(n.id).begins_with("camarero") else "venta_q")
	if _slot_here(s):                            # a mission's thing waits in this shop's slot: "that one is for you" (never who sent it)
		q = "venta_q_mision"
	G.ask(n, n.shown_name(), String((Loc.t(q) as Array).pick_random()), opts)
	return true

## does a mission's thing turn in this shop's slot now?
func _slot_here(s: Dictionary) -> bool:
	var tail := "_" + String(s["id"])
	for it in G.pickups.items:
		var t := String(it.get("tag", ""))
		if t.begins_with("mision_") and t.ends_with(tail) and (it["node"] as Node3D).visible:
			return true
	return false

# The shop owns the stock and handles payment. The till only displays this visit.
var win := {}
var till

func _window(n, s: Dictionary, before: String) -> void:
	if not win.is_empty() or s.goods.is_empty():
		return
	win = {"n": n, "s": s, "at": 0, "before": before if before != "talking" and before != "" else "play",
		"bought": 0, "receipt": {}}
	G.phase = "compra"
	G.dragging = false
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.beep(392.0, 0.06, 2, -16.0)
	till = Till.new()
	G.hud.root.add_child(till)
	till.pick.connect(input)
	var clerk: String = Loc.t("till_clerk") if s.id == "chinos" else n.shown_name()
	till.selling = s.get("selling", false)
	till.configure(s.id,clerk,s.goods,s.get("catalog", goods_catalog))
	_draw_window()

func _draw_window(direction := 0, paid := false) -> void:
	var id: String = win.s.goods[win.at]
	var count: int = G.fumar.charges() if id == "pitillo" else int(G.stats.get("inv",{}).get(id,0))
	till.display(win.at,G.money,count,win.receipt,direction,paid)

func input(what: String) -> void:
	if win.is_empty():
		return
	var goods: Array = win.s.goods
	var at: int = win.at
	var direction := 0
	match what:
		"left", "right":
			direction = -1 if what == "left" else 1
			at = posmod(at + direction,goods.size())
		"accept":
			var id: String = goods[at]
			var paid: bool = win.s.trade.call(id) if win.s.has("trade") else give(id)
			if paid:
				win.bought += 1
				var receipt: Dictionary = win.receipt
				var units := int(receipt.get(id,0)) + 1
				receipt.erase(id)
				receipt[id] = units
				if win.s.has("trade"):
					Sfx.beep(660.0, 0.06, 1, -16.0)
			elif win.s.has("trade"):
				Sfx.beep(196.0, 0.12, 1, -14.0)
			elif is_instance_valid(win.n):
				win.n.bark(String((Loc.t("venta_pobre") as Array).pick_random()),3.0)
			_draw_window(0,paid)
			return
		"back":
			close()
			return
		_:
			if not what.begins_with("pick_"):
				return
			at = clampi(int(what.substr(5)),0,goods.size()-1)
	if at != win.at:
		win.at = at
		Sfx.beep(520.0, 0.04, 1, -18.0)
		_draw_window(direction)

func close() -> void:
	if win.is_empty():
		return
	var w := win
	win = {}
	till.hide()
	till.queue_free()
	till = null
	G.phase = String(w["before"])
	G.hud.play_ui.visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	G._door_cool = 0.4
	Sfx.beep(330.0, 0.06, 2, -16.0)
	var n = w["n"]
	if n == null or not is_instance_valid(n):
		return
	if w.s.id in ["mercao","navidad"]:
		var greeting := "adios" if w.bought == 0 else ("hasta" if w.s.selling else "vendido")
		n.bark(Loc.t("mercao_%s_%s" % [greeting, n.get_meta("mercao_voice","manchego")]).pick_random(), 2.8)
		return
	if n.id=="gaseosas":
		n.bark(Loc.t("gaseosas_paid" if w.bought else "gaseosas_bye"), 3.2)
		return
	var key := "venta_adios"
	if int(w["bought"]) > 0:
		key = "chino_paid" if n.id == "chino" else ("estanquera_paid" if n.id == "estanquera" else "venta_gracias")
	var said = Loc.t(key)
	n.bark(String(said.pick_random() if said is Array else said), 3.5)

func _back(before: String) -> void:
	G.phase = before if before != "talking" and before != "" else "play"

## pay for it and have it: false without the money
func give(what: String) -> bool:
	var price: int = int(goods_catalog[what]["price"])
	if G.money < price:
		G.hud.toast_warning(Loc.t("t_vino_no_money") % price, 3.0)
		Sfx.beep(196.0, 0.18, 1, -14.0)
		return false
	G.money -= price
	G._refresh_counts()
	match what:
		"cajetilla":
			G.inventario.add_item("cajetilla")
			G.hud.toast(Loc.t("maq_bought"), 2.6)
		"pitillo":
			G.fumar.give(1)
			G.hud.toast(Loc.t("inv_n_pitillo") + " ×1", 2.6)
		"vino":
			G.inventario.add_item("vino", 1)
			G.hud.toast(Loc.t("t_vino_buy"), 2.8)
		"cafe":
			G.inventario.add_item("cafe", 1)
			G.hud.toast(Loc.t("t_cafe_buy"), 2.8)
		_:
			G.inventario.add_item(what)
	Sfx.jingle([523, 659, 784], 0.08)
	return true

func _chat(n, before: String) -> void:
	_back(before)
	if G.folk.amistad.chat(n): return
	_through = n
	G.talk_to(n)

func _no(n, before: String) -> void:
	_back(before)
	G.say(n.shown_name(), [String((Loc.t("venta_adios") as Array).pick_random())], n.voice)

# ---------------- the slot for a mission's thing ----------------
## Wenceslao's errand, while he waits for it and you have none: what turns in the slots ("" none)
func mission_want() -> String:
	var m = G.get("multiusos")
	if m == null or bool(G.chavisca):
		return ""
	var want: String = m.wants()
	if want == "" or m.has_it(want):
		return ""
	return want

## the slot is somebody else's: Tomasa's tobacco at los chinos while she waits for it
func _claimed(s: Dictionary) -> bool:
	return String(s["id"]) == "chinos" and G.get("tomasa") != null and G.tomasa.stage() == "buy"

func _tag(want: String, s: Dictionary) -> String:
	return "mision_%s_%s" % [want, String(s["id"])]

## Wenceslao wants one cigarette. Offer the cheapest available format at each counter.
func _product(want: String, s: Dictionary) -> String:
	if want == "tabaco":
		return "pitillo" if s.goods.has("pitillo") else "cajetilla"
	return want

func _slots() -> void:
	if G.get("pickups") == null or G.pickups == null:
		return
	var want := mission_want()
	var keep := {}
	for s in shops():
		var product := _product(want, s)
		if want == "" or not (product in s["goods"]) or _claimed(s):
			continue
		var tag := _tag(want, s)
		var shown: bool = open(s) and at_work(s)
		var it = null
		for x in G.pickups.items:
			if String(x.get("tag", "")) == tag:
				it = x
		if it == null and shown:
			var at: Vector2 = s["slot"]
			var name_key: String = String(GOODS[product]["name"])
			it = G.pickups.spawn(product, at, {"tag": tag, "auto": false, "indoors": bool(s["in"]),
				"caption": Loc.t(name_key), "label": Loc.t(name_key)})
			if it.get("p") is Vector2 and (it["p"] as Vector2).distance_to(at) > 0.01:      # (put out with you near, pickups.gd moves a thing off you: not this)
				it["p"] = at
				if it.get("node") is Node3D:
					(it["node"] as Node3D).position = Vector3(at.x, MapData.foot(at), at.y)
		if it != null:
			keep[tag] = true
			if it.get("node") is Node3D and is_instance_valid(it["node"]):
				(it["node"] as Node3D).visible = shown
	for x in G.pickups.items.duplicate():
		var t := String(x.get("tag", ""))
		if t.begins_with("mision_") and not keep.has(t):
			G.pickups.remove_tag(t)

## the slot's thing within reach of you (shown, its shop open): [shop, what] or []
func _near_slot() -> Array:
	var want := mission_want()
	if want == "" or G.player == null or G.in_car != null or G.get("pickups") == null or G.pickups == null:
		return []
	for s in shops():
		if not (_product(want, s) in s["goods"]) or _claimed(s) or bool(s["in"]) != bool(G.indoors) or (s["in"] and G.inside_of != s["set"]):
			continue
		if G.player.p.distance_to(s["slot"]) >= REACH or not open(s) or not at_work(s):
			continue
		return [s, want]
	return []

func can_take() -> bool:
	return not _near_slot().is_empty()

func take_prompt() -> String:
	var ns := _near_slot()
	return Loc.t("p_buy_cosa") % int(GOODS[_product(ns[1], ns[0])]["price"]) if not ns.is_empty() else ""

func take_spot() -> Vector3:
	var ns := _near_slot()
	if ns.is_empty():
		return Vector3.ZERO
	var v: Vector2 = ns[0]["slot"]
	return Vector3(v.x, MapData.foot(v) + 1.85, v.y)

func take() -> bool:
	var ns := _near_slot()
	if ns.is_empty() or not give(_product(ns[1], ns[0])):
		return false
	for x in G.pickups.items.duplicate():
		if String(x.get("tag", "")).begins_with("mision_" + String(ns[1]) + "_"):
			G.pickups.remove_tag(String(x["tag"]))
	return true

# ---------------- the coffee ----------------
func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func coffee_left() -> float:
	return maxf(0.0, float(G.stats.get("cafe_hasta", -1.0)) - now_h())

func roster_left() -> float:
	return maxf(0.0,float(G.stats.get("roster_hasta",-1.0))-now_h())

# The stronger drink takes priority. Both clocks run independently.
func speed() -> float:
	var pace := 1.4 if roster_left()>0.0 else (CAFE_SPEED if coffee_left()>0.0 else 1.0)
	if float(G.stats.get("chiki_roll_until",-1.0))>now_h():
		return maxf(pace,1.2) if G.stats.get("chiki_roll_good",false) else pace*0.75
	return pace

## drunk from the bag
func drink(id := "cafe") -> bool:
	if id not in ["cafe","roster"] or int(G.stats.get("inv", {}).get(id, 0)) <= 0:
		return false
	G.inventario.remove_item(id, 1)
	if id=="roster":
		G.stats["roster_hasta"] = now_h() + 6.0
	else:
		G.stats["cafe_hasta"] = now_h() + CAFE_HOURS
		_had_cafe = true
	G.hud.toast(Loc.t("t_"+id+"_bebido"), 3.2)
	Sfx.jingle([392, 523, 659], 0.07)
	return true

# ---------------- every so often ----------------
func _process(dt: float) -> void:
	if G == null or G.player == null:
		return
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	_clerks_tick()
	if boyo!=null: boyo.tick(EVERY)
	_slots()
	var left := coffee_left()
	if G.hud != null and G.hud.has_method("set_cafe"):
		var energy := roster_left()
		G.hud.set_cafe(energy if energy>0 else left,energy>0)
	if _had_cafe and left <= 0.0:
		G.hud.toast(Loc.t("t_cafe_pasa"), 2.8)
	_had_cafe = left > 0.0

# Regular walks use the same actor and street graph as the other shopkeepers.
# Hours only choose a destination. The shop itself decides whether they work.
var outing := {}
var _arrived := {}

func _plan(id: String) -> Array:
	var h: float = G.clock
	# At most two outings per day. Otherwise they wander near their own door.
	match id:
		"bego","manolo":
			# One outing a day. On weekends they meet for lunch, clear of the door.
			if G.weekday>=5: return ["dos_fichas",16.0] if h>=12.5 and h<16 else ["barrio",18.0]
			if (id=="bego")==(G.weekday%2==0):
				return ["compra",16.0] if h<16 else ["volver",18.0]
			return ["bar",18.0]
		"wences","justi":
			# One stop before the show. At weekends they have coffee together.
			if G.weekday>=5: return ["cafe_patio",16.0]
			return ["cristo" if (id=="wences")==(G.weekday%2==0) else "bar",16.0]
		"taquillera":
			if G.weekday in [0,2,4]:
				if h>=5 and h<G.taquilla.DAY_FROM: return ["parque_estacion",G.taquilla.DAY_FROM]
			elif h>=G.taquilla.DAY_TO:
				return ["cristo",24.0]
			return ["barrio",24.0]
		"taquinoche":
			if G.weekday in [1,3,4]:
				if h>=15 and h<G.taquilla.DAY_TO: return ["ferial",G.taquilla.DAY_TO]
			elif h>=G.taquilla.DAY_FROM and h<11:
				return ["bar",11.0]
			return ["barrio",24.0]
		"moda_gruta_juanma","moda_gruta_josemi":
			if h>=14 and h<17: return ["comida",17.0]
			if h>=18 and h<22: return ["square" if id=="moda_gruta_juanma" else "recreativos",22.0]
			return ["barrio",24.0]
		"moda_cantos":
			if G.weekday==6:
				if h>=10 and h<16: return ["park",16.0]
			elif G.weekday in [0,2,4]:
				if h>=14 and h<17: return ["plazoleta",17.0]
			elif h>=21:
				return ["cristo",24.0]
			return ["barrio",24.0]
		"moda_tetoqa","moda_romeral","moda_real_grados":
			if G.weekday==6:
				if h>=10 and h<14: return ["cristo" if id=="moda_tetoqa" else "bar",14.0]
				if h>=17 and h<21: return ["square",21.0]
			else:
				if h>=14 and h<17:
					return [{"moda_tetoqa":"bar","moda_romeral":"precios","moda_real_grados":"comida"}[id],17.0]
				if h>=20.5:
					return [{"moda_tetoqa":"escaparates","moda_romeral":"bar","moda_real_grados":"square"}[id],24.0]
			return ["barrio",24.0]
		"frutera_cajal","frutero_zaragoza":
			var cajal := id=="frutera_cajal"
			if G.weekday==6:
				if cajal and h>=9 and h<16: return ["cristo",16.0]
				if cajal and h>=17 and h<21: return ["banco_chelo",21.0]
				if not cajal and h>=10.5 and h<15: return ["square",15.0]
			elif G.weekday==5:
				if h>=14 and h<17: return ["fruteros",17.0]
			elif G.weekday in [0,2,4]:
				if h>=14 and h<17:
					return ["bar" if cajal else "precios",17.0]
			elif h>=20.5:
				if G.weekday==3: return ["fruteros",24.0]
				return ["banco_chelo" if cajal else "bar",24.0]
			return ["barrio",24.0]
		"camarero_rize":
			# Monday off. Get to the Onis terrace before Blas finishes lunch service.
			if G.weekday==0 and h>=12 and h<17.5:
				return ["dos_barras",17.5]
			if (G.weekday in [4,5] and h>=23) or (G.weekday in [5,6] and h<2):
				return ["cuevas" if G.fiesta!=null and G.fiesta.open(true) else "pub",2.0]
			if G.weekday in [1,2] and h>=17: return ["bar",24.0]
			if G.weekday in [3,6] and h>=19: return ["square",24.0]
			return ["barrio",24.0]
		"camarero_onis":
			if h<2 and G.weekday in [2,5,6]:
				return ["pub",2.0]
			if h>=15.5 and h<18:
				if G.weekday==0 and h<17.5: return ["dos_barras",17.5]
				if G.weekday!=0: return ["comida",18.0]
			return ["barrio",24.0]
		"cajera_noche","cajera_mercamona","cajera_masahorro":
			if G.weekday==6:
				# Mercamona is over a kilometre away. Give Trini a head start.
				var start: float = {"cajera_mercamona":8.0,"cajera_masahorro":9.5,"cajera_noche":10.5}[id]
				if h>=start and h<16: return ["cajeras",16.0]
			elif h>=21.5:
				if id=="cajera_noche" and G.weekday in [0,4]: return ["square",24.0]
				if id=="cajera_mercamona" and G.weekday in [1,3]: return ["vuelta",24.0]
				if id=="cajera_masahorro" and G.weekday in [2,5]: return ["comida",24.0]
		"dependiente_vet":
			# One outing a day. Save the long walk to the square for Sunday.
			if G.weekday==6 and h>=10 and h<18: return ["square",18.0]
			if G.weekday==5 and h>=16 and h<21: return ["cerro",21.0]
			if G.weekday in [1,3] and h>=20.5: return ["cerro",24.0]
			if G.weekday in [0,2,4] and h>=14 and h<17: return ["comida",17.0]
	return ["barrio",24.0]

# Only used while the business is closed, to allow enough time to walk back.
func _next_shift(id: String) -> float:
	var h: float = G.clock
	match id:
		"bego","manolo": return 18.0
		"wences","justi": return 16.0
		"taquillera": return G.taquilla.DAY_FROM
		"taquinoche": return G.taquilla.DAY_TO
		"moda_gruta_juanma","moda_gruta_josemi","moda_tetoqa","moda_romeral","moda_cantos","moda_real_grados":
			if G.weekday!=6 and h<10: return 10.0
			if id=="moda_tetoqa":
				if G.weekday<5 and h<17.5: return 17.5
			elif not id.begins_with("moda_gruta_") and G.weekday!=6 and h<17:
				return 17.0
			return -1.0
		"camarero_onis":
			if h<8: return 8.0
			if h<18: return 18.0
		"camarero_rize":
			if G.weekday!=0 and h<9: return 9.0
		"frutera_cajal","frutero_zaragoza":
			if G.weekday!=6 and h<8: return 8.0
			if G.weekday<5 and h<17: return 17.0
		"dependiente_vet":
			if G.weekday!=6 and h<10: return 10.0
			if G.weekday<5 and h<17: return 17.0
		_:
			if G.weekday!=6 and h<9: return 9.0
	return -1.0

func _walk_to(kind: String,id: String,home: Vector2) -> Vector2:
	match kind:
		"cerro":
			return G._pavement(MapData.poi("Parque del Cerro"))
		"comida":
			# Stay on the clinic's avenue at lunchtime, within walking distance of the counter.
			if id=="dependiente_vet": return G._pavement(home+Vector2(8,65))
			# Blas needs to get back to the Onis for his evening shift.
			if id=="camarero_onis": return G._pavement(G.world.toti.door)
		"dos_barras":
			# Outside the two high tables, clear of the doorway and barrels.
			return G.world.salv_bar.spot(6.0 if id=="camarero_rize" else 4.25,1.8)
		"vuelta":
			# Trini walks a few blocks towards the centre after closing.
			return G._pavement(home.move_toward(G.world.plaza.spot(0,0),145.0))
		"cajeras":
			# Three places within earshot on the open paving outside the town hall.
			match id:
				"cajera_noche": return G.world.plaza.spot(-0.6,8.75)
				"cajera_mercamona": return G.world.plaza.spot(0.6,10.4)
				_: return G.world.plaza.spot(1.8,8.75)
		"banco_chelo":
			return chelo.bench_approach()
		"fruteros":
			# Outside the terrace. Leave space between the two aprons.
			return G.world.plaza.spot(-6.3,54.1 if id=="frutera_cajal" else 55.8)
		"plazoleta":
			# Across from Calzados Cantos, between the benches and the tree.
			return Vector2(110.1,229.65)
		"compra":
			return G._pavement(G.world.mercamona.door) if G.world.mercamona!=null else home
		"dos_fichas":
			if G.world.todopizza==null: return home
			return G.world.todopizza.spot(6.6 if id=="bego" else 8.3,1.9)
		"cafe_patio":
			return preload("res://scripts/paseo_este.gd").pp(17.2 if id=="wences" else 18.9,5.0)
		"bar":
			if id in ["taquinoche","wences","justi","bego","manolo"]:
				# The terrace on the east side of the paseo, after her night shift.
				return G._pavement(preload("res://scripts/paseo_este.gd").pp(19.0,5.0))
		"ferial":
			return G._pavement(MapData.poi("Parque del Recinto Ferial"))
		"parque_estacion":
			return G._pavement(preload("res://scripts/estacion_parque.gd").SEATS[0][0])
		"escaparates":
			return G._pavement(G.world.koketa.dentro.out_spawn)
		"cristo":
			var paseo = G.world.paseo
			return G._pavement(paseo.spot(42,paseo.vc(42)))
		"precios":
			if G.world.boyo!=null:
				return G._pavement(G.world.boyo.door)
		"cuevas":
			return G._pavement(G.fiesta.fix_spot())
	var spots: Array = G.rondas.zones.get(kind,[])
	if spots.is_empty():
		return home
	var to: Vector2 = G.paseos.horarios.closest(spots,home)
	if kind=="square" and id in G.paseos.SHIFT_CLERKS:
		# Space out clerks visiting the square individually.
		to += Vector2.RIGHT * (G.paseos.SHIFT_CLERKS.find(id)-1)*1.25
	return to

func _clear_outing(n) -> void:
	if n.id=="frutera_cajal": chelo.leave_bench()
	outing.erase(n.id)
	_arrived.erase(n.id)
	G.paseos.horarios.clear(n.id)

# The outdoor copy is hidden when a scene takes over. Deliver Mercao orders in the street.
func street_guest(n,room,free: bool,entering := false) -> void:
	if free and not entering and G.inside_of!=room and G.paseos.out(n) and G.paseos._wanted(n): return
	if off_shift(n,room,not free,entering): return
	n.away = true
	n.hide()

func off_shift(n,room,working: bool,entering: bool) -> bool:
	var p = G.paseos
	if p==null:
		return false
	var street: bool = room==null
	if not p.on or (not street and (entering or G.inside_of==room)):
		if p.out(n):
			p.recall(n)
			_clear_outing(n)
		return false
	if p._in_dialogue(n) or n.state in ["down","fly"]:
		return true
	var trips = p.horarios
	if working or p._wanted(n) or p._fetch.has(n.id):
		if p.out(n):
			p.interrupt(n)
			if outing.has(n.id):
				trips.cancel(n)
				_clear_outing(n)
			n.still = false
			p.fetch(n,p.walk_spot(n))
		return p.out(n)
	if G.phase not in ["free","play"] or n.state not in ["idle","walk"] or p.corrillo_with(n):
		return p.out(n) or (street and p.on and not n.away)
	if not p.out(n):
		_clear_outing(n)
		var door: Vector2 = posts[n.id] if street else room.out_spawn
		# Outdoor sellers leave on foot even when the player is watching.
		if not p.take(n,door,true,street and not n.away) or not p.out(n):
			return false
	if G.eventos!=null and G.eventos.keeper_at(n.id):
		if outing.has(n.id):
			_clear_outing(n)
		return true
	var home: Vector2 = p.walk_spot(n)
	var plan := _plan(n.id)
	var kind: String = plan[0]
	var end: float = plan[1]
	var shift := _next_shift(n.id)
	if shift>0 and trips.return_due(n,home,shift):
		kind = "volver"
		end = shift
	if outing.get(n.id)!=kind:
		if n.id=="frutera_cajal": chelo.leave_bench()
		trips.cancel(n)
		outing[n.id] = kind
		_arrived.erase(n.id)
	if _arrived.has(n.id):
		return true
	var local := kind in ["barrio","volver"]
	var to: Vector2 = home if local else trips.destination(n,kind,_walk_to.bind(n.id,home))
	if not local and (n.id in ["bego","manolo"] or n.id.begins_with("cajera_") or kind=="parque_estacion" or (kind=="cerro" and G.weekday!=5)):
		n.wspeed = 1.75 # Brisk pace until stroll() takes over at the destination.
	var result: int = trips.trip(n,kind,to,end,local,home if shift>0 else Vector2.INF,[],false,shift)
	if result==trips.WAIT:
		return true
	p.settle(n)
	if result==trips.PLACE:
		p._put(n,p.free_spot(n,to) if n.id.begins_with("moda_") else to)
	n.home = n.p
	n.still = true
	_arrived[n.id] = true
	if kind=="banco_chelo":
		n.home = to
	elif kind in ["fruteros","cajeras","dos_barras","cafe_patio","dos_fichas"]:
		# trip() ends within 2.5 m. Finish the last steps to the meeting point.
		n.home = to
		if kind=="dos_fichas":
			var axis: Vector2 = preload("res://scripts/todopizza.gd").U
			n.h = atan2(axis.x,axis.y)+(0.0 if n.id=="bego" else PI)
		elif kind=="cafe_patio":
			var along: Vector2 = preload("res://scripts/paseo_este.gd").S_PE
			n.h = atan2(along.x,along.y)+(0.0 if n.id=="wences" else PI)
		elif kind in ["cajeras","dos_barras"]:
			var centre: Vector2 = G.world.salv_bar.spot(5.125,1.8) if kind=="dos_barras" else G.world.plaza.spot(0.6,9.3)
			var facing: Vector2 = centre-to
			n.h = atan2(facing.x,facing.y)
	elif kind!="volver":
		p.stroll(n,to,85.0 if local else 55.0)
	return true

## Each clerk's post and opening hours come from the same shop used for sales.
func _clerks_tick(entering = null) -> void:
	var stores := shops()
	watching = null
	var room = entering if entering!=null else (G.inside_of if G.indoors else null)
	if room!=null:
		for store in stores:
			if store.set==room and store.clerk!=null:
				watching = store.clerk
				break
		# Otros mostradores con vendedor propio, fuera del catálogo común.
		if watching==null:
			for shop in [G.javi,G.maxi,G.lucia,G.estanquera,G.manuela,G.fatima,G.dalia,G.kiko,G.taquilla]:
				if shop!=null and shop._inside()==room:
					watching = shop.n2 if shop==G.taquilla and not shop.shift_of(shop.n) else shop.n
					break
			if G.world.get("bancosancho")!=null and G.world.bancosancho.tienda==room:
				watching = G.named.get("copista")
	for id in clerks:
		var n = clerks[id]
		if not is_instance_valid(n) or G.talk_npc == n:
			continue
		var s := {}
		for x in stores:
			if x["clerk"] == n:
				s = x
		if s.is_empty() or (entering != null and entering != s["set"]):
			continue
		var here: bool = open(s)
		if G.paseos!=null and id in G.paseos.SHIFT_CLERKS and off_shift(n,s["set"],here,entering==s["set"]):
			continue
		if id == "boyo" and boyo.outside(here,entering == s["set"]):
			continue
		var seen: bool = (G.indoors and G.inside_of == s["set"]) if s["in"] else (not G.indoors and G.sees(n.p, 120.0))
		if here == (not n.away) or seen:
			continue
		var post: Array = _post(String(id))
		n.away = not here
		n.visible = here
		if here and not post.is_empty():
			n.p = post[0]
			n.home = post[0]
			n.h = float(post[1])
			n.state = "idle"
			n.sync()

## everybody where they should be now, seen or not (the self-test)
func settle() -> void:
	for id in clerks:
		var n = clerks[id]
		for x in shops():
			if x["clerk"] == n:
				if G.paseos!=null and id in G.paseos.SHIFT_CLERKS:
					G.paseos.recall(n)
					_clear_outing(n)
				if id == "boyo" and G.paseos != null:
					G.paseos.recall(n)
					boyo.reset_walk()
				var here: bool = open(x)
				var post: Array = _post(String(id))
				n.away = not here
				n.visible = here
				if not post.is_empty():
					n.p = post[0]
					n.home = post[0]
					n.h = float(post[1])
					n.state = "idle"
					n.sync()
	_slots()
