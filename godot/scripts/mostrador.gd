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
##     MasAhorro Don Sifón; the Rize and the Onis Café coffee. Tobacco: a pack of three pitillos, 6 €; Don Sifón 8 €
##     (vasile.gd); a coffee 1 €.
##   - The cashiers and waiters with no name of their own (CLERKS): there while their place is open, gone (where nobody
##     sees it) when it shuts. The Noche's behind its till; the others before their doors till their shops are built
##     inside.
##   - The slot (hueco): one spot in each shop where a mission's thing turns, one mission at a time (Tomasa's tobacco has
##     the chinos' while she waits for it). Wenceslao El Multiusos's errand (multiusos.gd wants): his coffee or his
##     tobacco turns in the slot of every open shop that sells it till you have one, bought there with the button.
##   - The coffee: drunk from the bag, on foot you go a quarter faster for 24 hours of the game's (speed()); another one
##     starts the 24 hours again (it does not add up). A tab by the map says how long it has left.

const Chara = preload("res://scripts/chara.gd")
const GOODS := {
	"tabaco": {"price": 6, "name": "venta_n_tabaco", "tag": "venta_tag_tabaco"},      # (the window: «Tabaco», «3 pitillos · 6 €»)
	"vino": {"price": 8, "name": "inv_n_vino"},
	"cafe": {"price": 1, "name": "inv_n_cafe"},
}
const CAFE_HOURS := 24.0
const CAFE_SPEED := 1.25
const REACH := 2.0               # how near a slot's thing you have to be to buy it
const EVERY := 0.5
## the cashiers and waiters with no name (the user's answers, 10 Dec 2026): [look, voice]
const CLERKS := {
	"cajera_noche": [{"top": 0, "shirt": 0xd8202c, "skin": 0xeab38c, "hair": 0x2b1d16, "hair_style": 1, "brows": 1, "lashes": 1,
		"face": 0, "build": 1.0, "hat": ""}, "adult_f"],
	"cajera_mercamona": [{"top": 0, "shirt": 0x2e8b3d, "skin": 0xf1c7a3, "hair": 0x8a5a2b, "hair_style": 35, "brows": 0, "lashes": 1,
		"earrings": 1, "face": 0, "build": 1.05, "hat": ""}, "adult_f"],
	"cajera_masahorro": [{"top": 0, "shirt": 0xc8102e, "skin": 0xd9a37c, "hair": 0x1c1612, "hair_style": 15, "brows": 1, "lashes": 1,
		"face": 0, "build": 1.0, "hat": ""}, "adult_f"],
	"camarero_rize": [{"top": 0, "shirt": 0xf4f1ea, "skin": 0xe9b58c, "hair": 0x1c1612, "hair_style": 23, "brows": 1, "face": 0,
		"build": 1.1, "hat": ""}, "adult_m"],
	"dependiente_vet": [{"top": 0, "shirt": 0xe9f2ee, "skin": 0xeab38c, "hair": 0x3a2a1e, "hair_style": 23, "brows": 1, "face": 0,
		"glasses": 1, "build": 1.0, "hat": ""}, "adult_m"],      # (the vet's of the Constitución, in pale green: vet2_dentro.gd)
	"camarero_onis": [{"top": 0, "shirt": 0x1f1f24, "skin": 0xf0c4a0, "hair": 0x5a3a22, "hair_style": 41, "brows": 2, "face": 2,
		"beard": 2, "build": 1.0, "hat": ""}, "adult_m"],
}

var G
var clerks := {}                 # id -> their figure (npc.gd)
var _t := 0.0
var _through = null              # «Hablar»: the clerk whose own talk goes on (talk() lets them by once)
var _had_cafe := false

func setup(game) -> void:
	G = game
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
		clerks[id] = n

# ---------------- the shops ----------------
func _w():
	return G.world if G != null and G.get("world") != null else null

## where a clerk with no name stands: [spot, heading]
func _post(id: String) -> Array:
	var w = _w()
	if w == null:
		return []
	match id:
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
	var est = G.get("estanquera")
	if est != null and est.n != null and est._inside() != null:
		out.append({"id": "estanco", "place": est._shop(), "set": est._inside(), "clerk": est.n,
			"goods": ["tabaco"] if est.stocked() else [], "slot": est._sale(), "in": true})
	var tom = G.get("tomasa")
	if w.get("chinos") != null and w.chinos.get("tienda") != null and tom != null:
		var g: Array = ["vino", "cafe"]
		if tom.done() and not bool(G.chavisca):
			g.push_front("tabaco")
		out.append({"id": "chinos", "place": w.chinos, "set": w.chinos.tienda, "clerk": tom.keeper, "goods": g,
			"slot": w.chinos.tienda.tobacco_spot, "in": true})
	if w.get("noche") != null and w.noche.get("tienda") != null:
		out.append({"id": "noche", "place": w.noche, "set": w.noche.tienda, "clerk": clerks.get("cajera_noche"),
			"goods": ["vino", "cafe"], "slot": w.noche.tienda.counter_front, "in": true})
	var pili = G.get("pili")
	if w.get("merkocarry") != null and w.merkocarry.get("tienda") != null and pili != null:
		out.append({"id": "merkocarry", "place": w.merkocarry, "set": w.merkocarry.tienda, "clerk": pili.cajera,
			"goods": ["vino", "cafe"], "slot": w.merkocarry.tienda.counter_front, "in": true})
	for sid in ["mercamona", "masahorro"]:
		var su = w.get(sid)
		if su != null and su.get("tienda") != null:
			out.append({"id": sid, "place": su, "set": su.tienda, "clerk": clerks.get("cajera_" + sid),
				"goods": ["vino"], "slot": su.tienda.slot, "in": true})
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

# ---- the window: what they sell as pictures, as in the clothes shops but with no fitting room (hud.show_shop_grid) ----
var win := {}                    # open: {n, s, at, before, bought}
var _icons := {}                 # good -> its picture (drawn once)

func _window(n, s: Dictionary, before: String) -> void:
	win = {"n": n, "s": s, "at": 0, "before": before if before != "talking" and before != "" else "play", "bought": 0}
	G.phase = "compra"
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.beep(392.0, 0.06, 2, -16.0)
	_draw_window()
	for g in s["goods"]:
		if not _icons.has(g):
			_draw_icon(String(g))

func _draw_window() -> void:
	var goods: Array = win["s"]["goods"]
	var cells: Array = []
	for g in goods:
		var tag: String = Loc.t("arm_price") % int(GOODS[g]["price"])
		if GOODS[g].has("tag"):
			tag = Loc.t(String(GOODS[g]["tag"])) % int(GOODS[g]["price"])
		cells.append({"name": Loc.t(String(GOODS[g]["name"])), "tag": tag, "icon": _icons.get(g)})
	var sel: String = String(goods[int(win["at"])])
	G.hud.show_shop_grid(win["n"].shown_name(), cells, int(win["at"]), Loc.t("arm_buy") % int(GOODS[sel]["price"]), Loc.t("arm_leave"))

## a good's picture: its pickup's model on white, in a little world of its own, kept once drawn
func _draw_icon(g: String) -> void:
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(224, 224)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.9, 0.9, 0.88)      # (a little grey: the paper cup and the pack are white)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35.0, 25.0, 0.0)
	sun.light_energy = 0.9
	vp.add_child(sun)
	var m: Node3D = G.pickups._build_mesh(g)
	m.rotation = Vector3(0.0, -0.5, 0.0)          # (upright: the pickup's tilt is for turning in the street)
	vp.add_child(m)
	var cam := Camera3D.new()
	cam.fov = 30.0
	vp.add_child(cam)
	add_child(vp)
	await get_tree().process_frame
	var box := AABB()                            # framed to fit, whatever its size
	var first := true
	for v in m.find_children("*", "VisualInstance3D", true, false):
		var b: AABB = (v as VisualInstance3D).global_transform * (v as VisualInstance3D).get_aabb()
		box = b if first else box.merge(b)
		first = false
	var mid: Vector3 = box.get_center()
	var r: float = maxf(0.05, box.size.length() * 0.5)
	var back: float = r / tan(deg_to_rad(cam.fov * 0.5)) * 1.1
	cam.look_at_from_position(mid + Vector3(0.0, 0.35, 1.0).normalized() * back, mid)
	cam.current = true
	for k in range(3):
		await get_tree().process_frame
	_icons[g] = ImageTexture.create_from_image(vp.get_texture().get_image())
	vp.queue_free()
	if not win.is_empty():
		var i: int = (win["s"]["goods"] as Array).find(g)
		if i >= 0:
			G.hud.shop_grid_icon(i, _icons[g])

## the window's keys (game.gd sends them in phase "compra"): arrows and picks move, accept buys, back leaves
func input(what: String) -> void:
	if win.is_empty():
		return
	var goods: Array = win["s"]["goods"]
	var at: int = int(win["at"])
	var cols: int = G.hud.SHOP_COLS
	match what:
		"left":
			at = (at + goods.size() - 1) % goods.size()
		"right":
			at = (at + 1) % goods.size()
		"up":
			if at - cols >= 0:
				at -= cols
		"down":
			if at + cols < goods.size():
				at += cols
		"accept":
			var g: String = String(goods[at])
			if give(g):
				win["bought"] = int(win["bought"]) + 1
			else:
				var n = win["n"]
				if n != null and is_instance_valid(n):
					n.bark(String((Loc.t("venta_pobre") as Array).pick_random()), 3.0)
			return
		"back":
			close()
			return
		_:
			if not what.begins_with("pick_"):
				return
			at = clampi(int(what.substr(5)), 0, goods.size() - 1)
	if at == int(win["at"]):
		return
	win["at"] = at
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_draw_window()

func close() -> void:
	if win.is_empty():
		return
	var w := win
	win = {}
	G.hud.hide_creator()
	G.phase = String(w["before"])
	G.hud.play_ui.visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	G._door_cool = 0.4
	Sfx.beep(330.0, 0.06, 2, -16.0)
	var n = w["n"]
	if n == null or not is_instance_valid(n):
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
	var price: int = int(GOODS[what]["price"])
	if G.money < price:
		G.hud.toast(Loc.t("t_vino_no_money") % price, 3.0)
		Sfx.beep(196.0, 0.18, 1, -14.0)
		return false
	G.money -= price
	G._refresh_counts()
	match what:
		"tabaco":
			G.fumar.give(G.fumar.PACK)
			G.hud.toast(Loc.t("t_pitillos") % G.fumar.PACK, 3.0)
		"vino":
			G.inventario.add_item("vino", 1)
			G.hud.toast(Loc.t("t_vino_buy"), 2.8)
		"cafe":
			G.inventario.add_item("cafe", 1)
			G.hud.toast(Loc.t("t_cafe_buy"), 2.8)
	Sfx.jingle([523, 659, 784], 0.08)
	return true

func _chat(n, before: String) -> void:
	_back(before)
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

func _slots() -> void:
	if G.get("pickups") == null or G.pickups == null:
		return
	var want := mission_want()
	var keep := {}
	for s in shops():
		if want == "" or not (want in s["goods"]) or _claimed(s):
			continue
		var tag := _tag(want, s)
		var shown: bool = open(s) and at_work(s)
		var it = null
		for x in G.pickups.items:
			if String(x.get("tag", "")) == tag:
				it = x
		if it == null and shown:
			var at: Vector2 = s["slot"]
			var name_key: String = "inv_n_pitillo" if want == "tabaco" else String(GOODS[want]["name"])
			it = G.pickups.spawn("tabaco" if want == "tabaco" else want, at, {"tag": tag, "auto": false, "indoors": bool(s["in"]),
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
		if not (want in s["goods"]) or _claimed(s) or bool(s["in"]) != bool(G.indoors) or (s["in"] and G.inside_of != s["set"]):
			continue
		if G.player.p.distance_to(s["slot"]) >= REACH or not open(s) or not at_work(s):
			continue
		return [s, want]
	return []

func can_take() -> bool:
	return not _near_slot().is_empty()

func take_prompt() -> String:
	var ns := _near_slot()
	return Loc.t("p_buy_cosa") % int(GOODS[ns[1]]["price"]) if not ns.is_empty() else ""

func take_spot() -> Vector3:
	var ns := _near_slot()
	if ns.is_empty():
		return Vector3.ZERO
	var v: Vector2 = ns[0]["slot"]
	return Vector3(v.x, MapData.foot(v) + 1.85, v.y)

func take() -> bool:
	var ns := _near_slot()
	if ns.is_empty() or not give(String(ns[1])):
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

## on foot: a quarter faster while the coffee lasts
func speed() -> float:
	return CAFE_SPEED if coffee_left() > 0.0 else 1.0

## drunk from the bag
func drink() -> bool:
	if int((G.stats.get("inv", {}) as Dictionary).get("cafe", 0)) <= 0:
		return false
	G.inventario.remove_item("cafe", 1)
	G.stats["cafe_hasta"] = now_h() + CAFE_HOURS
	_had_cafe = true
	G.hud.toast(Loc.t("t_cafe_bebido"), 3.2)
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
	_slots()
	var left := coffee_left()
	if G.hud != null and G.hud.has_method("set_cafe"):
		G.hud.set_cafe(left)
	if _had_cafe and left <= 0.0:
		G.hud.toast(Loc.t("t_cafe_pasa"), 2.8)
	_had_cafe = left > 0.0

## the cashiers and waiters with no name: at their post while their place is open, gone when it shuts (unseen)
func _clerks_tick() -> void:
	for id in clerks:
		var n = clerks[id]
		if not is_instance_valid(n) or G.talk_npc == n:
			continue
		var s := {}
		for x in shops():
			if x["clerk"] == n:
				s = x
		if s.is_empty():
			continue
		var here: bool = open(s)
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
