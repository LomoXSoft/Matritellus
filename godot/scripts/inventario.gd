extends Control
## The field bag opens on foot with I, Y, Triangle or the touch button.
## Two tabs:
##   0 - Objetos       (usable / consumable / discardable items: saffron, takeaway food, pitillos, etc.)
##   1 - Objetos clave (non-sellable, non-droppable key & mission items: phone, peña neckerchief, bat, spray, posters...)

const Creator = preload("res://scripts/creator.gd")

const COLS := 4
const ROWS := 3
const SLOTS := COLS * ROWS
const SCARF := 20  # Same clothing option as the wardrobe.

const Menu = preload("res://scripts/menu.gd")
const CREAM := Color("fffcef")
const INK := Menu.INK
const GREEN := Color("495934")
const RED := Menu.ALMAGRE
const BLUE := Menu.ANIL
const Tally = preload("res://scripts/hud_recursos.gd")
const Goods = preload("res://scripts/genero_mercao.gd")
const ProduceArt = preload("res://scripts/dibujo_mercao.gd")
const BOARD := Vector2(1440,810)
const SHEET := Rect2(920,69,440,642)
const FIELDS := ["strength","stamina","excess"]
const LABELS := ["inv_tab_obj","inv_tab_key"]
# Row order in the atlas exported by tools/morral.mjs.
const ART := [
	"cafe","azafran","kebab","galletas_perro","jamon_taper","vino","m_sarten",
	"m_claveles","m_calcetines","m_manta","m_pimenton","m_acelgas","m_cinturon","m_bolso",
	"movil_propio","movil","agenda","panuelo","firmas","spray","aceite",
	"camara","carteles","bate","pitillo","tabaco","dron","bolsas",
	"bragas","m_alfombra","m_cremallera","m_hule","m_bacalao","pollo","medio",
	"bacaladitos","bocata","jamon","otro","llave","bolsillo"
]
const VERBS := {"don_juan":"una_use","roster":"bag_drink","gaseosa":"bag_drink","m_chocolate":"bag_drink","m_horchata":"bag_drink","cajetilla":"bag_unseal","cafe":"bag_drink","vino":"bag_drink","jamon_taper":"bag_eat","kebab":"bag_eat","bocata":"bag_eat",
	"galletas_perro":"bag_feed","agenda":"bag_agenda","camara":"bag_camera","libreta_eufrasia":"trapos_read","acta_coartadas":"trapos_read","cinta_entrada":"ro_verb","cinta_programa":"ro_verb"}

var G
var open := false
var tab := 0
var recipient = null
var _saved_tab := 0
var sel := 0                    # absolute index, even on later pages
var _mouse_was := Input.MOUSE_MODE_CAPTURED
var _list_cache: Array = []
var _hit := {}
var _finger := -1
var _start := Vector2.ZERO
var _dragged := false
const TAP_SLOP := 22.0
const SWIPE_DISTANCE := 82.0
var _sheet_open := false
var _glow := 0.0
var _pulse: Tween
var _pending := ""
var _preview_minute := -1
var _smokes := 0:
	set(value):
		_smokes = value
		set_process(value > 0)
var _confirm := false
var _pieces: Texture2D
var _scarf_logo: Texture2D
var _scarf_club := -1
var _sans: Font
var _pen: Font
var _notice := ""
var _timer := Timer.new()

func setup(game) -> void:
	G = game
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_process(false)
	_timer.one_shot = true
	_timer.timeout.connect(func():
		_notice = ""
		queue_redraw())
	add_child(_timer)
	Controls.device_changed.connect(queue_redraw)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func toggle() -> void:
	if open:
		close()
	else:
		show_bag()

func show_gifts(n) -> void:
	if open: return
	recipient = n
	# Keep pending world notices behind the gift picker and its confirmation.
	z_index = G.hud.toast_slot.z_index+1
	_saved_tab = tab
	tab = 0
	show_bag()

func show_bag() -> void:
	if open:
		return
	_pieces = load("res://assets/morral/piezas.png")
	_sans = ThemeDB.fallback_font
	_pen = Menu.paint_font()
	open = true
	visible = true
	if recipient==null and not G.coop and G.stats.has("vizum") and not G.stats.get("hechuras_seen",false):
		G.stats.hechuras_seen = true
		_pulse = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_pulse.tween_method(_shine,0.0,1.0,0.45)
		_pulse.tween_method(_shine,1.0,0.0,1.0)
	sel = 0
	_mouse_was = Input.mouse_mode
	G._hold_world(true)
	# A brief already on its way out sits above the HUD. Don't let it cover the page.
	if is_instance_valid(G.diario.clipping):
		G.diario.clipping.hide()
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.beep(660.0, 0.05, 1, -16.0)
	_refresh()
	Touch._context_tick()

func close() -> void:
	if not open:
		return
	open = false
	if recipient!=null:
		tab = _saved_tab
		z_index = 0
		recipient = null
	_sheet_open = false
	if _pulse:
		_pulse.kill()
		_pulse = null
	_glow = 0.0
	_finger = -1
	_smokes = 0
	_pending = ""
	_notice = ""
	_hit.clear()
	_timer.stop()
	_pieces = null
	visible = false
	G._hold_world(false)
	if is_instance_valid(G.diario.clipping):
		G.diario.clipping.show()
	if not G.paused and not Touch.on:
		Input.mouse_mode = _mouse_was
	Sfx.beep(480.0, 0.05, 1, -18.0)
	Touch._context_tick()

## Adds a normal (non-key) pocket item to G.stats["inv"].
func add_item(id: String, qty := 1) -> void:
	if qty <= 0:
		return
	var inv: Dictionary = G.stats.get("inv", {})
	inv[id] = int(inv.get(id, 0)) + qty
	G.stats["inv"] = inv
	if open:
		_refresh()

func remove_item(id: String, qty := 1) -> void:
	if id == "pitillo":                          # (what you have of them is fumar.gd's count)
		G.stats["pitillos"] = maxi(0, int(G.stats.get("pitillos", 0)) - qty)
		if open:
			_refresh()
		return
	if id == "azafran":
		G.saffron = maxi(0, G.saffron - qty)
		G._refresh_counts()
		if open:
			_refresh()
		return
	var inv: Dictionary = G.stats.get("inv", {})
	var left: int = int(inv.get(id, 0)) - qty
	if left <= 0:
		inv.erase(id)
	else:
		inv[id] = left
	G.stats["inv"] = inv
	if open:
		_refresh()

func normal_items() -> Array:
	var out: Array = []
	if G.saffron > 0:
		out.append({
			"id": "azafran",
			"icon": "azafran",
			"name": Loc.t("inv_n_azafran"),
			"desc": Loc.t("inv_d_azafran"),
			"qty": G.saffron,
			"usable": false,
			"droppable": true,
		})
	# Pitillos: smoke one and six hours go by (fumar.gd). Spent as you smoke them, so with the things you use up, not
	# with the key items (the user, 28 Nov 2026: "los cigarrillos son consumibles así que deberían estar en la mochila normal")
	if G.get("fumar") != null and G.fumar.charges() > 0:
		out.append({
			"id": "pitillo",
			"icon": "pitillo",
			"name": Loc.t("inv_n_pitillo"),
			"desc": Loc.t("inv_d_pitillo"),
			"qty": G.fumar.charges(),
			"usable": true,
			"droppable": true,
		})
	var inv: Dictionary = G.stats.get("inv", {})
	for id in inv.keys():
		var qty: int = int(inv[id])
		if qty <= 0:
			continue
		var key_id := String(id)
		out.append({
			"id": key_id,
			"icon": key_id,
			"name": Loc.t("inv_n_" + key_id) if Loc.TX.has("inv_n_" + key_id) else key_id,
			"desc": Loc.t("inv_d_" + key_id) if Loc.TX.has("inv_d_" + key_id) else "",
			"qty": qty,
			"usable": key_id in Goods.MEALS or key_id in Goods.HOME or key_id in ["cajetilla", "kebab", "jamon_taper", "bocata", "galletas_perro", "cafe", "roster"] or (key_id=="vino" and not G.coop),
			"droppable": true,
		})
	return out

func _club() -> int:
	return clampi(int(G.look_sel[11]),0,Creator.PENAS.size()-1) if G.look_sel.size() > 11 else 0

func _wearing_scarf() -> bool:
	return G.look_sel.size() > SCARF and G.look_sel[SCARF] == 1

func key_items() -> Array:
	# Read-only balances share the HUD totals. The normal pocket still handles
	# individual flowers for trading and discarding.
	var out: Array = [{"id":"euros", "icon":"euros", "name":Loc.t("inv_n_euros"),
		"desc":Loc.t("inv_d_euros"), "qty":G.money, "key":true, "amount":Tally.number(G.money) + " €"}]
	if not G.chavisca:
		out.append({"id":"azafran", "icon":"azafran", "name":Loc.t("inv_n_azafran"),
			"desc":Loc.t("inv_d_azafran"), "qty":G.saffron, "key":true, "amount":"×" + Tally.number(G.saffron)})
	if G.stats.get("asuntos_paso","")=="volver":
		out.append({"id":"asuntos_carpeta","icon":"agenda","name":Loc.t("as_carpeta_verde"),"desc":Loc.t("as_abrir"),"qty":1,"key":true})
	if G.folk.golden("solteron"):
		out.append({"id":"don_juan","icon":"don_juan","name":Loc.t("una_bottle"),"desc":Loc.t("una_desc"),"qty":1,"key":true,"usable":true})
	# Phone: always carried
	out.append({
		"id": "movil_propio",
		"icon": "movil",
		"name": Loc.t("inv_n_movil_propio"),
		"desc": Loc.t("inv_d_movil_propio"),
		"qty": 1,
		"key": true,
	})
	# The Agenda: Tía Paca's, from the first talk (comunidad.gd); used, it opens on its first page
	if G.comunidad != null and G.comunidad.has_agenda():
		out.append({
			"id": "agenda",
			"icon": "agenda",
			"name": Loc.t("inv_n_agenda"),
			"desc": Loc.t("inv_d_agenda"),
			"qty": 1,
			"key": true,
			"usable": true,
		})
	if G.folk.amistad.revealed("ruz_padre"):
		out.append({"id":"reserva_ruz","icon":"aceite","name":Loc.t("amistad_aceite"),
			"desc":Loc.t("amistad_etiqueta"),"qty":1,"key":true,"usable":false})
	if G.stats.get("ol_hato",false) and not G.chavisca:
		out.append({"id":"hato_campo","icon":"agenda","name":Loc.t("ol_hato"),"desc":Loc.t("ol_kit"),"qty":1,"key":true,"usable":false})
	if G.get("rosco")!=null and G.rosco!=null and not G.chavisca:
		out.append_array(G.rosco.tapes())
	if G.get("coartadas")!=null and G.coartadas!=null and not G.chavisca:
		if G.coartadas.past("ronda2"):
			out.append({"id":"reclamacion_coartadas","icon":"agenda","name":Loc.t("co_recl_name"),"desc":Loc.t("co_recl_desc"),"qty":1,"key":true,"usable":false})
		if G.coartadas.past("ronda1"):
			out.append({"id":"acta_coartadas","icon":"agenda","name":Loc.t("co_acta_name"),"desc":Loc.t("co_acta_desc"),"qty":1,"key":true,"usable":true})
	if G.stats.get("autos","") in ["reme","cuenta","viaje1","viaje2","viaje3","viaje4","done"] and not G.chavisca:
		out.append({"id":"entrada_autos","icon":"agenda","name":Loc.t("au_ticket"),"desc":Loc.t("au_clue" if G.stats.autos=="done" else "au_back"),"qty":1,"key":true,"usable":false})
	if G.stats.get("olivas","")=="done" and not G.chavisca:
		out.append({"id":"albaran_eufrasia","icon":"agenda","name":Loc.t("ol_old"),"desc":Loc.t("ol_clue"),"qty":1,"key":true,"usable":false})
	if G.stats.get("archivo_maruja","")=="done" and not G.chavisca:
		out.append({"id":"calco_maruja","icon":"agenda","name":Loc.t("ar_token"),"desc":Loc.t("ar_clue"),"qty":1,"key":true,"usable":false})
	if G.stats.get("sintrom","")=="done" and not G.chavisca:
		out.append({"id":"ficha_sintrom","icon":"agenda","name":Loc.t("sin_token"),"desc":Loc.t("sin_clue"),"qty":1,"key":true,"usable":false})
	if G.stats.has("mazo") and not G.chavisca:
		out.append({"id":"dibujo_mazo","icon":"agenda","name":Loc.t("mazo_draw"),
			"desc":Loc.t("mazo_clue" if G.stats.mazo in ["entrega","done"] else "mazo_desc"),"qty":1,"key":true,"usable":false})
	if G.stats.get("trapos","")=="done" and not G.chavisca:
		out.append({"id":"libreta_eufrasia","icon":"agenda","name":Loc.t("trapos_book"),
			"desc":G.descansemos.book_desc(Loc.t("trapos_desc")) if G.get("descansemos")!=null and G.descansemos!=null else Loc.t("trapos_desc"),"qty":1,"key":true,"usable":true})
	# Peña neckerchief
	var pena: String = Creator.PENAS[_club()]
	out.append({
		"id": "panuelo",
		"icon": "panuelo",
		"name": Loc.t("inv_n_panuelo"),
		"desc": String(Loc.t("inv_d_panuelo")) % pena,
		"usable": true,
		"qty": 1,
		"key": true,
	})
	# Baseball bat
	if G.has_bat() or (G.side != null and G.side.get("id", "") == "menu"):
		out.append({
			"id": "bate",
			"icon": "bate",
			"name": Loc.t("inv_n_bate"),
			"desc": Loc.t("inv_d_bate"),
			"qty": 1,
			"key": true,
		})
	# Spray can
	if G.pintadas != null and G.pintadas.unlocked():
		out.append({
			"id": "spray",
			"icon": "spray",
			"name": Loc.t("inv_n_spray"),
			"desc": Loc.t("inv_d_spray"),
			"qty": 1,
			"key": true,
		})
	# Tokken 9 posters
	if G.recress != null and G.recress.stage() == "carteles":
		var left: int = maxi(1, G.recress.POSTERS - (G.recress.st.get("posters", []) as Array).size())
		out.append({
			"id": "carteles",
			"icon": "carteles",
			"name": Loc.t("inv_n_carteles"),
			"desc": Loc.t("inv_d_carteles"),
			"qty": left,
			"key": true,
		})
	# Josefa's phone (Day 2 V.I.P. step)
	if G.phase == "play" and G.si >= 0 and G.si < G.steps.size():
		var sid: String = String(G.steps[G.si].get("id", ""))
		if sid in ["vip", "josefa_back"]:
			out.append({
				"id": "movil",
				"icon": "movil",
				"name": Loc.t("inv_n_movil"),
				"desc": Loc.t("inv_d_movil"),
				"qty": 1,
				"key": true,
			})
	# Roast ham being delivered to Josefa
	if G.side != null and G.side.get("id", "") in ["menu", "ham"] and G.side.get("stage", "") == "bring":
		out.append({
			"id": "jamon",
			"icon": "jamon",
			"name": Loc.t("inv_n_jamon"),
			"desc": Loc.t("inv_d_jamon"),
			"qty": 1,
			"key": true,
		})
	# Bridge signatures sheet
	if G.firmas != null:
		out.append({
			"id": "firmas",
			"icon": "firmas",
			"name": Loc.t("inv_n_firmas"),
			"desc": String(Loc.t("inv_d_firmas")) % [int(G.firmas.get("got", 0)), int(G.firmas.get("need", 10))],
			"qty": 1,
			"key": true,
		})
	# Oil bottles
	if G.bottles > 0:
		out.append({
			"id": "aceite",
			"icon": "aceite",
			"name": Loc.t("inv_n_aceite"),
			"desc": Loc.t("inv_d_aceite"),
			"qty": G.bottles,
			"key": true,
		})
	# El Ecoletas's reusable bags: with them the dog muck can be picked up (cacas.gd)
	if bool(G.stats.get("bolsas", false)):
		out.append({
			"id": "bolsas",
			"icon": "bolsas",
			"name": Loc.t("inv_n_bolsas"),
			"desc": String(Loc.t("inv_d_bolsas")) % int(G.stats.get("cacas", 0)),
			"qty": 1,
			"key": true,
		})
	# the drone (dron.gd, El del dron's): used, the camera flies free over the map; B (or Space) brings it back
	if G.get("dron") != null and G.dron != null and G.dron.has():
		out.append(G.dron.bag_row())
	# the Juani's video camera (juani.gd, camara.gd): used, through your own eyes with «REC»; used again, put away
	if bool(G.stats.get("camara", false)) or (G.hipoteca!=null and G.hipoteca.active()):
		out.append({
			"id": "camara",
			"icon": "camara",
			"name": Loc.t("inv_n_camara"),
			"usable": true,
			"desc": Loc.t("inv_d_camara"),
			"qty": 1,
			"key": true,
		})
	# what an event's errand has put in your pockets (Josefa's knickers from El Mercao': bragas.gd, through eventos.gd)
	if G.get("eventos") != null and G.eventos != null:
		for row in G.eventos.carried():
			out.append(row)
	# Tobacco pack for Tomasa Malvora
	if G.get("tomasa") != null and G.tomasa.has_tobacco():
		out.append({
			"id": "tabaco",
			"icon": "tabaco",
			"name": Loc.t("inv_n_tabaco"),
			"desc": Loc.t("inv_d_tabaco"),
			"qty": 1,
			"key": true,
		})
	return out

func _current_list() -> Array:
	if recipient!=null: return G.regalos.items(recipient)
	return normal_items() if tab == 0 else key_items()

func _refresh() -> void:
	_refresh_selection()
	queue_redraw()

func _refresh_selection() -> void:
	_list_cache = _current_list()
	sel = clampi(sel, 0, maxi(0, _list_cache.size() - 1))
	if _pending != "" and (_selected_item() == null or _selected_item().id != _pending):
		_pending = ""

## an item's technical line, "(what it does)", or "" if it has none (Loc inv_t_<id>)
static func tech_line(id: String) -> String:
	var k := "inv_t_" + id
	return "(%s)" % String(Loc.t(k)) if Loc.TX.has(k) else ""

func _selected_item():
	return _list_cache[sel] if sel >= 0 and sel < _list_cache.size() else null

# The town clock keeps running while the bag is open.
func _process(_delta: float) -> void:
	var minute := floori(G.clock * 60.0)
	if minute != _preview_minute:
		_preview_minute = minute
		queue_redraw()

func _choose_smokes() -> bool:
	if not G.fumar.can_use():
		close()
		return false
	_smokes = 1
	_hit.clear()
	queue_redraw()
	return true

func _smoke_action(id: String) -> void:
	match id:
		"less": _smokes = maxi(1, _smokes - 1)
		"more": _smokes = mini(G.fumar.available(), _smokes + 1)
		"back":
			_smokes = 0
			_hit.clear()
		"close": close()
		"smoke":
			var amount := _smokes
			close()
			G.fumar.use(amount)
			return
		_: return
	queue_redraw()

func use_selected() -> bool:
	if recipient!=null:
		var gift = _selected_item()
		if gift==null: return false
		_pending = gift.id
		_confirm = false
		_hit.clear()
		queue_redraw()
		return true
	if tab != 0:
		var key = _selected_item()
		if key != null and bool(key.get("usable", false)) and String(key["id"]) == "pitillo":
			return _choose_smokes()
		if key != null and key.id=="don_juan":
			close()
			G.ultima.apply_scent()
			return true
		if key != null and key.id == "panuelo":
			if G.look_sel.size() <= SCARF:
				G.look_sel = Creator.clean(G.look_sel)
			G.look_sel[SCARF] = int(not _wearing_scarf())
			G._apply_look()
			close()
			return true
		if key != null and String(key["id"]) == "acta_coartadas":
			close()
			G.coartadas.read_acta()
			return true
		if key != null and String(key["id"]) in ["cinta_entrada","cinta_programa"]:
			close()
			return G.rosco.watch(String(key["id"]))
		if key != null and String(key["id"]) == "libreta_eufrasia":
			close()
			G.trapos.read_book()
			return true
		if key != null and String(key["id"]) == "agenda":
			close()
			G.open_agenda()
			return true
		if key != null and String(key["id"]) == "dron" and G.get("dron") != null and G.dron != null:
			close()
			return G.dron.toggle()
		if key != null and String(key["id"]) == "camara" and G.get("camara") != null and G.camara != null:
			close()
			return G.camara.toggle()
		Sfx.beep(196.0, 0.08, 1, -16.0)
		return false
	var it = _selected_item()
	if it == null or not bool(it.get("usable", false)):
		return false
	var id: String = String(it["id"])
	if id == "pitillo":
		return _choose_smokes()
	if id in Goods.MEALS or id in Goods.HOME:
		var left: int = G.stats.get("inv",{}).get(id,0)
		if left < 1:
			return false
		if left == 1 and G.stats.get("recao") == "give" and G.stats.get("recao_cosa") == id:
			_tell(Loc.t("puesto_reserved"))
			return false
		if id in Goods.HOME:
			if G.muebles == null or not G.muebles.store_from_bag(id):
				_tell(Loc.t("mob_write"))
				return false
			_tell(Loc.t("mob_delivered") % it.name)
			return true
	if id == "cajetilla":
		if not G.fumar.open_pack():
			return false
		_tell(Loc.t("bag_unsealed")%G.fumar.PACK)
		return true
	if id in ["cafe","roster"] and G.get("mostrador") != null and G.mostrador != null:
		close()
		return G.mostrador.drink(id)
	if id=="vino":
		if G.coop or int(G.stats.get("inv",{}).get(id,0))<1:
			return false
		remove_item(id,1)
		close()
		G.fisico.drink()
		return true
	if id == "galletas_perro":
		if G.perros != null:
			var dog = G.perros.near(G.player.p, 4.5)
			if dog != null:
				close()
				return G.perros.feed(dog)
		Sfx.beep(196.0, 0.12, 1, -14.0)
		_tell(Loc.t("t_galletas_no_dog"))
		return false
	remove_item(id, 1)
	close()
	G.comida.eat()
	return true

func drop_selected() -> bool:
	if recipient!=null: return false
	if tab != 0:
		Sfx.beep(196.0, 0.08, 1, -16.0)
		_tell(Loc.t("inv_no_drop"))
		return false
	var it = _selected_item()
	if it == null or not bool(it.get("droppable", false)):
		return false
	var nm: String = String(it["name"])
	remove_item(String(it["id"]), 1)
	Sfx.beep(320.0, 0.07, 1, -16.0)
	_tell(Loc.t("inv_dropped") % nm)
	_refresh()
	return true

func _tell(message: String) -> void:
	_notice = message
	_timer.start(2.4)
	queue_redraw()

func _page() -> int:
	return floori(sel / float(SLOTS))

func _pages() -> int:
	return maxi(1, ceili(_list_cache.size() / float(SLOTS)))

func _select(index: int) -> void:
	_notice = ""
	sel = clampi(index, 0, maxi(0, _list_cache.size() - 1))
	Sfx.beep(520.0, 0.03, 1, -20.0)
	queue_redraw()

func _flip(step: int) -> void:
	if _pages() > 1:
		_select(posmod(_page() + step, _pages()) * SLOTS + sel % SLOTS)

func _switch(which: int) -> void:
	if recipient!=null: return
	tab = which
	_notice = ""
	sel = 0
	Sfx.beep(600.0, 0.04, 1, -18.0)
	_refresh()

func _ask_drop() -> void:
	if recipient!=null: return
	var it = _selected_item()
	if tab != 0 or it == null or not it.get("droppable", false):
		return
	_notice = ""
	_pending = it.id
	_confirm = false
	_hit.clear()
	queue_redraw()

func _answer(discard: bool) -> void:
	var id := _pending
	_pending = ""
	_hit.clear()
	_refresh()
	if discard and tab == 0 and _selected_item() != null and _selected_item().id == id:
		if recipient!=null:
			var n = recipient
			close()
			G.regalos.deliver(n,id)
		else:
			drop_selected()

func _board() -> Transform2D:
	var fit := minf(size.x / BOARD.x, size.y / BOARD.y)
	return Transform2D(0.0, Vector2.ONE * fit, 0.0, (size - BOARD * fit) * 0.5)

func _swipe(step: int) -> void:
	if _sheet_open or _pending != "" or _smokes > 0:
		return
	# On the tabs, switch pockets directly. In the grid, page through each pocket first.
	var next_page := _page() + step
	if _start.y >= 254 and next_page >= 0 and next_page < _pages():
		_flip(step)
	elif tab + step in [0, 1]:
		_switch(tab + step)
		if step < 0 and _start.y >= 254 and _pages() > 1:
			sel = (_pages() - 1) * SLOTS

func _touch(e: InputEvent) -> void:
	var p: Vector2 = _board().affine_inverse() * (get_global_transform().affine_inverse() * e.position)
	if e is InputEventScreenTouch and e.pressed and not e.canceled:
		if _finger == -1:
			_finger = e.index
			_start = p
			_dragged = false
		return
	if e.index != _finger:
		return
	var diff := p - _start
	_dragged = _dragged or diff.length() > TAP_SLOP
	if e is InputEventScreenDrag:
		return
	_finger = -1
	if e.canceled:
		return
	# Commit on release so a swipe starting over Use or Discard never presses it.
	if not _dragged:
		_tap(_start)
	elif absf(diff.x) >= SWIPE_DISTANCE and absf(diff.x) > 1.5 * absf(diff.y):
		_swipe(1 if diff.x < 0 else -1)

func _tap(p: Vector2) -> void:
	for id in _hit:
		if not _hit[id].has_point(p):
			continue
		if _smokes > 0:
			_smoke_action(id)
			return
		if _pending != "":
			_answer(id == "discard")
			return
		if _sheet_open or id == "hechuras":
			_fitness()
			return
		match id:
			"close", "back": close()
			"drop": _ask_drop()
			"use": use_selected()
			"prev": _flip(-1)
			"next": _flip(1)
			"normal", "key": _switch(int(id == "key"))
			_: _select(int(id))
		return

func input(e: InputEvent) -> void:
	if not open:
		return
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		_touch(e)
		return
	if e is InputEventMouseButton:
		if not e.pressed or e.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			if not _sheet_open and _pending == "" and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				if _smokes > 0:
					_smoke_action("more" if e.button_index == MOUSE_BUTTON_WHEEL_UP else "less")
				else:
					_flip(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			return
		_tap((_board().affine_inverse() * get_global_transform().affine_inverse()) * e.position)
		return
	var back := e.is_action_pressed("inventory") or e.is_action_pressed("pause") or e.is_action_pressed("m_back")
	var accept := e.is_action_pressed("m_accept") or e.is_action_pressed("interact")
	if _smokes > 0:
		if back or accept:
			_smoke_action("back" if back else "smoke")
		elif e.is_action_pressed("m_left", true) or e.is_action_pressed("m_right", true):
			_smoke_action("more" if e.is_action_pressed("m_right", true) else "less")
		return
	if _pending != "":
		if back or accept:
			_answer(not back and _confirm)
		elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
			_confirm = e.is_action_pressed("m_right")
			queue_redraw()
		return
	if _sheet_open:
		if back or accept or _fitness_input(e):
			_fitness()
		return
	if recipient==null and not G.coop and _fitness_input(e):
		_fitness()
		return
	if back:
		close()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_TAB, KEY_Q:
				_switch(1 - tab)
				return
			KEY_PAGEUP, KEY_PAGEDOWN:
				_flip(-1 if e.physical_keycode == KEY_PAGEUP else 1)
				return
			KEY_DELETE:
				_ask_drop()
				return
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		_switch(1 - tab)
		return
	var n := _list_cache.size()
	if n == 0:
		return
	if e.is_action_pressed("m_left", true):
		_select(posmod(sel-1, n))
	elif e.is_action_pressed("m_right", true):
		_select((sel+1) % n)
	elif e.is_action_pressed("m_up", true) or e.is_action_pressed("m_down", true):
		var col := sel % COLS
		var last_row := n - 1 - (n - 1) % COLS
		if e.is_action_pressed("m_up", true):
			_select(sel-COLS if sel >= COLS else mini(n-1,last_row+col))
		else:
			_select(col if sel >= last_row else mini(n-1,sel+COLS))
	elif accept:
		use_selected()
	elif e.is_action_pressed("punch"):
		_ask_drop()

func _text(value: String, r: Rect2, px: int, ink: Color, font: Font, left := false, wrap := false) -> void:
	if value.is_empty():
		return
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var align := HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var measure := font.get_multiline_string_size(value,align,r.size.x,px,-1,flags)
		while measure.y > r.size.y and px > 12:
			px -= 1
			measure = font.get_multiline_string_size(value,align,r.size.x,px,-1,flags)
		var start := r.position + Vector2(0,(r.size.y-measure.y)*0.5+font.get_ascent(px))
		draw_multiline_string(font,start,value,align,r.size.x,px,-1,ink,flags)
		return
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > r.size.x:
		px = maxi(12,floori(px*r.size.x/w))
	draw_string(font, Vector2(r.position.x,r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5),value,align,r.size.x,px,ink)

func _tilt(rect: Rect2, degrees: float) -> Transform2D:
	var centre := rect.get_center()
	return Transform2D(deg_to_rad(degrees),centre).translated_local(-centre)

static func art_region(id: String) -> Rect2:
	id = Goods.ATLAS.get(id,id)
	var i := ART.find("tabaco" if id=="cajetilla" else ("agenda" if id in ["libreta_eufrasia","acta_coartadas","reclamacion_coartadas"] else ("camara" if id in ["cinta_entrada","cinta_programa"] else id)))
	if i < 0:
		i = ART.find("otro")
	return Rect2((i%7)*224,floori(i/7.0)*224,224,224)

static func draw_item(canvas: CanvasItem, atlas: Texture2D, id: String, r: Rect2, tint := Color.WHITE) -> void:
	var icon := ProduceArt.texture(id)
	if icon != null:
		canvas.draw_texture_rect(icon,r,false,tint)
	else:
		canvas.draw_texture_rect_region(atlas,r,art_region(id),tint)

func _coins(centre: Vector2, width: float) -> void:
	var edge := Color("754222")
	var radius := width * 0.30
	for i in 2:
		var p := centre + Vector2(0.13,-0.10) * width * (1 if i == 0 else -1)
		draw_circle(p + Vector2.DOWN*radius*0.12, radius*1.05, edge, true, -1, true)
		draw_circle(p, radius*1.05, edge, true, -1, true)
		draw_circle(p, radius, Color("f5bb48"), true, -1, true)
		draw_arc(p, radius*0.91, PI, 1.65*PI, 22, Color("fff0a5"), radius*0.09, true)
		draw_circle(p, radius*0.73, Color("a86e32"), true, -1, true)
		draw_circle(p, radius*0.67, Color("fff1cb"), true, -1, true)
		_text("€",Rect2(p-Vector2.ONE*radius,Vector2.ONE*2*radius),roundi(radius*1.35),edge,_sans)

func _scarf(centre: Vector2, width: float) -> void:
	var club := _club()
	var cloth: Color = Creator.PENA_COLORS[club]
	var edge := Color("472810")
	var stroke := width * 0.028
	var triangle := PackedVector2Array([centre + Vector2(-0.41,-0.23)*width,
		centre + Vector2(0,0.42)*width, centre + Vector2(0.41,-0.23)*width])
	draw_colored_polygon(triangle,cloth)
	draw_polyline(triangle,edge,stroke,true)
	# Roll the top edge of the cloth, leaving room below it for the peña's graffiti.
	var fold := PackedVector2Array()
	for i in 17:
		var x := (i - 8) / 8.0
		fold.append(centre + Vector2(0.46*x, -0.22-0.09*x*x)*width)
	for i in 17:
		var x := (8 - i) / 8.0
		fold.append(centre + Vector2(0.415*x, -0.10-0.08*x*x)*width)
	draw_colored_polygon(fold,cloth.lightened(0.36))
	fold.append(fold[0])
	draw_polyline(fold,edge,stroke,true)
	if _scarf_club != club:
		_scarf_logo = load("res://assets/penas/%s.png" % Creator.PENA_IDS[club])
		_scarf_club = club
	var patch := _scarf_logo.get_size()
	patch *= width * minf(0.37 / patch.x,0.26 / patch.y)
	draw_texture_rect(_scarf_logo,Rect2(centre + Vector2.DOWN*width*0.045 - patch*0.5,patch),false)

func _icon(id: String, centre: Vector2, width: float, angle := 0.0) -> void:
	var r := Rect2(centre-Vector2.ONE*width*0.5,Vector2.ONE*width)
	if angle != 0:
		draw_set_transform_matrix(_board()*_tilt(r,angle))
	if id == "euros":
		_coins(centre, width)
	elif id=="don_juan":
		# Mismo frasco verde petróleo y dorado que usa entre puntos.
		var unit := width/100.0
		var gold := Color("f5c953")
		var dark := Color("152f3d")
		_box(Rect2(centre+Vector2(-12,-44)*unit,Vector2(24,22)*unit),gold,4,dark,2)
		_box(Rect2(centre+Vector2(-30,-29)*unit,Vector2(60,70)*unit),Color("17616c"),8,dark,3)
		_box(Rect2(centre+Vector2(-20,-10)*unit,Vector2(40,28)*unit),gold,3,dark,2)
		_text("Nº 5",Rect2(centre+Vector2(-20,-10)*unit,Vector2(40,28)*unit),int(18*unit),dark,_pen)
		draw_line(centre+Vector2(-24,-21)*unit,centre+Vector2(-24,29)*unit,Color("79bbbd"),3*unit)
	elif id == "panuelo":
		_scarf(centre, width)
	else:
		draw_item(self,_pieces,id,r)
	if angle != 0:
		draw_set_transform_matrix(_board())

func _box(r: Rect2, fill: Color, radius: int, edge := Color.TRANSPARENT, border := 0, bottom := -1) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	if bottom >= 0:
		box.corner_radius_bottom_left = bottom
		box.corner_radius_bottom_right = bottom
	box.border_color = edge
	box.set_border_width_all(border)
	draw_style_box(box,r)

func _underline(value: String, r: Rect2, px: int) -> void:
	var font := Loc.cjk as Font if Loc.lang == "ja" and Loc.cjk != null else _pen
	var w := minf(r.size.x,font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+14)
	var centre := r.get_center()+Vector2(0,px*0.64)
	draw_colored_polygon(Transform2D(Menu.LEAN,centre)*Menu.brush_stroke(w,0,0.5),RED)

func _button(id: String, title: String, r: Rect2, ink: Color, selected := false) -> void:
	_hit[id] = r
	_text(title,r.grow(-6),29,ink,_pen)
	if selected:
		_underline(title,r.grow(-6),29)

func _draw_bag() -> void:
	var bag := Rect2(47,56,828,666)
	var edge := Color("485533")
	var brass := Color("f4c769")
	_box(Rect2(286,12,348,176),Color.TRANSPARENT,170,Color("925937"),21)
	_box(Rect2(bag.position+Vector2(3,6),bag.size),Color("5c48252e"),83,Color.TRANSPARENT,0,49)
	_box(bag,Color("738050"),83,edge,5,49)
	for x in [65,857]:
		draw_dashed_line(Vector2(x,144),Vector2(x,686),Color("ded9ad99"),2,5)
	draw_dashed_line(Vector2(82,704),Vector2(840,704),Color("ded9ad99"),2,5)
	_box(Rect2(46,56,830,106),Color("88945b"),83,edge,5,14)
	for x in [180,742]:
		_box(Rect2(x-22,58,44,104),Color("9b5b39"),4,Color.TRANSPARENT,0,21)
		_box(Rect2(x-30,79,60,40),Color.TRANSPARENT,7,brass,6)
		draw_line(Vector2(x,95),Vector2(x,118),brass,6)
		draw_circle(Vector2(x,137),6.5,brass,true,-1,true)
	_box(Rect2(294,69,334,75),Color("fbf1d8"),8)
	_box(Rect2(300,75,322,63),Color.TRANSPARENT,6,Color("d6bd93"),1)
	_icon("azafran",Vector2(371,105),48)
	_text(Loc.t("bag_title"),Rect2(400,73,202,66),38,GREEN,_pen)

func _shine(value: float) -> void:
	_glow = value
	queue_redraw()

func _fitness() -> void:
	if G.coop:
		return
	_sheet_open = not _sheet_open
	G.stats.hechuras_seen = true
	_hit.clear()
	Sfx.beep(660 if _sheet_open else 480,0.05,1,-16)
	queue_redraw()

func _fitness_input(e: InputEvent) -> bool:
	return (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_H) \
		or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_LEFT_STICK)

func _draw_levels() -> void:
	var r := Rect2(442,177,170,70)
	if _glow>0.0:
		_box(r.grow(3+4*_glow),Color(1.0,0.83,0.35,0.6*_glow),12)
	_box(r,CREAM,7)
	for i in FIELDS.size():
		var ink := RED if i==2 else BLUE
		_text(Loc.t("body_"+FIELDS[i]),Rect2(450,179+i*22,86,21),15,ink,_sans,true)
		_text("%d%%"%G.fisico.level(FIELDS[i]),Rect2(536,179+i*22,42,21),15,ink,_sans)
	var p := Vector2(594,212)
	draw_circle(p,12+2*_glow,BLUE.lerp(RED,_glow),true,-1,true)
	_text("i",Rect2(p-Vector2(12,14),Vector2(24,28)),20,CREAM,_sans)
	_hit.hechuras = r.grow(5)

# The little drawings use the same inks as the bag and the actual meal icons.
func _sketch(i: int, centre: Vector2, ink: Color) -> void:
	draw_circle(centre,47,ink.lightened(0.86),true,-1,true)
	if i==2:
		_icon("pollo",centre+Vector2(-9,6),84,-9)
		_icon("vino",centre+Vector2(25,-5),69,12)
		return
	draw_set_transform_matrix(_board()*Transform2D(deg_to_rad(-17 if i==0 else 8),centre))
	if i==0:
		_box(Rect2(-42,-5,84,10),ink,4)
		for s in [-1,1]:
			_box(Rect2(s*23-7,-26,14,52),ink,5)
			_box(Rect2(s*35-4,-17,8,34),ink,3)
			draw_line(Vector2(s*23-3,-19),Vector2(s*23-3,-6),CREAM,2,true)
	else:
		var shoe := PackedVector2Array([Vector2(-31,-16),Vector2(-19,-8),Vector2(-7,-17),Vector2(13,0),Vector2(30,4),Vector2(35,12),Vector2(31,19),Vector2(-33,19),Vector2(-35,9),Vector2(-31,-16)])
		draw_colored_polygon(shoe,ink)
		draw_polyline(shoe,ink,2,true)
		draw_line(Vector2(-32,13),Vector2(32,13),CREAM,3,true)
		for k in 3:
			var start := Vector2(-4+6*k,-12+5*k)
			draw_line(start,start+Vector2(-7,7),CREAM,2.6,true)
			draw_line(Vector2(-42+4*k,-27+6*k),Vector2(-23+2*k,-27+6*k),ink,3,true)
	draw_set_transform_matrix(_board())

func _draw_fitness() -> void:
	_hit.clear()
	draw_rect(_board().affine_inverse()*Rect2(Vector2.ZERO,size),Color("28231499"))
	var paper := Rect2(182,46,1076,690)
	_box(Rect2(paper.position+Vector2(5,7),paper.size),Color("51342966"),8)
	_box(paper,CREAM,8,Color("d4bd9b"),2)
	draw_line(Vector2(250,47),Vector2(250,735),Color("d8998e"),1.8,true)
	for y in [128,316,504,692]:
		draw_circle(Vector2(215,y),11,Color("d4bd9b"),true,-1,true)
		draw_circle(Vector2(215,y+1),9,Color("514838"),true,-1,true)
	var title := Rect2(290,62,895,78)
	_text(Loc.t("body_sheet"),title,53,BLUE,_pen)
	_underline(Loc.t("body_sheet"),title,53)
	for i in FIELDS.size():
		var field: String = FIELDS[i]
		var y := 219+i*132
		var ink: Color = [BLUE,GREEN,RED][i]
		var level: int = G.fisico.level(field)
		_sketch(i,Vector2(332,y),ink)
		_text(Loc.t("body_"+field),Rect2(404,y-37,172,46),31,ink,_pen,true)
		_text("%d%%"%level,Rect2(575,y-34,66,42),22,ink,_sans)
		var bar := Rect2(405,y+18,226,11)
		_box(bar,ink.lightened(0.78),6)
		if level>0:
			_box(Rect2(bar.position,Vector2(bar.size.x*level/100.0,bar.size.y)),ink,6)
		_text(Loc.t("body_tip_"+field),Rect2(675,y-55,540,110),23,INK,_sans,true,true)
		draw_line(Vector2(272,y+66),Vector2(1227,y+66),Color("acbfca"),1.6,true)
	_text(Loc.t("body_postscript"),Rect2(289,561,910,87),28,BLUE,_pen,true,true)
	_text("— "+Loc.t("n_josefa"),Rect2(296,643,345,60),32,BLUE,_pen,true)
	_button("hechuras",Loc.t("tch_back"),Rect2(924,644,273,66),GREEN,true)
	_hit.close = Rect2(1168,48,86,86)
	_text("×",_hit.close,42,RED,_sans)

func _draw_tabs() -> void:
	if recipient!=null:
		var tag := Rect2(92,183,555,60)
		_box(tag,BLUE,8)
		_text(Loc.t("rg_for") % recipient.shown_name(),tag.grow(-7),28,CREAM,_pen)
	else:
		for i in 2:
			var r := Rect2(92 if i == 0 else 239,183,135 if i == 0 else 193,60)
			_hit["normal" if i == 0 else "key"] = r
			_box(r,BLUE if i == tab else Color("f1e7c9"),8)
			_text(Loc.t(LABELS[i]),r.grow(-7),26,CREAM if i == tab else INK,_pen)
		if not G.coop:
			_draw_levels()
	var enabled := _pages() > 1
	if Touch.on and not enabled:
		return
	for side in [-1,1]:
		var r := Rect2(711+side*64,183,62,60)
		if enabled:
			_hit["prev" if side < 0 else "next"] = r.grow(6) if Touch.on else r
		var c := r.get_center()
		if Touch.on:
			draw_circle(c,26,CREAM,true,-1,true)
		var ink := BLUE if Touch.on else (CREAM if enabled else Color("fffcef77"))
		var chevron := PackedVector2Array([c + Vector2(-4*side,-8), c + Vector2(4*side,0), c + Vector2(-4*side,8)])
		draw_polyline(chevron,ink,4.5,true)
	_text("%d / %d" % [_page()+1,_pages()],Rect2(707,183,70,60),22,CREAM,_sans)

func _draw_pocket(cell: int) -> void:
	var r := Rect2(92+(cell%COLS)*188,264+floori(cell/float(COLS))*144,173,132)
	var index := _page()*SLOTS+cell
	var empty := index >= _list_cache.size()
	var active := not empty and index == sel
	if active:
		_box(r.grow(4),CREAM,10,BLUE,4,26)
	else:
		if not empty:
			_box(Rect2(r.position+Vector2(0,3),r.size),Color("4e5e3b"),6,Color.TRANSPARENT,0,22)
		_box(r,Color("85915f") if empty else Color("c9cda6"),6,Color.TRANSPARENT,0,22)
	var lip := Color("667648") if empty else Color("aab17c")
	_box(Rect2(r.position,Vector2(r.size.x,6)),BLUE if active else lip,4,Color.TRANSPARENT,0,0)
	if empty:
		draw_circle(r.get_center(),3,Color("5a6940"))
		return
	var it: Dictionary = _list_cache[index]
	_hit[str(index)] = r
	_icon(it.id,r.get_center()+Vector2(0,-3 if active else 0),106 if active else 100)
	if it.has("amount") or it.qty > 1:
		var label: String = it.get("amount","×%d" % it.qty)
		var width := mini(159, 16 + ceili(_sans.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x))
		var ticket := Rect2(r.end-Vector2(width+7,36),Vector2(width,30))
		_box(ticket,BLUE if active else CREAM,4)
		_text(label,ticket,19,CREAM if active else INK,_sans)

func _draw() -> void:
	if not open:
		return
	_refresh_selection()
	_hit.clear()
	var board := _board()
	draw_rect(Rect2(Vector2.ZERO,size),Menu.LIME)
	var base := 65.0*board.get_scale().y
	draw_rect(Rect2(0,size.y-base,size.x,base),BLUE)
	draw_set_transform_matrix(board)
	_draw_bag()
	_draw_tabs()
	for cell in SLOTS:
		_draw_pocket(cell)
	_draw_sheet()
	if Touch.on:
		var c := Vector2(1340,82)
		_hit.close = Rect2(c - Vector2(50,50),Vector2(100,100))
		Menu.draw_touch_close(self,c)
	else:
		_hit.close = Rect2(1370,8,64,64)
		_text("×",_hit.close,38,GREEN,_sans)
		var footer := board
		footer.origin.y = size.y - BOARD.y*board.get_scale().y
		draw_set_transform_matrix(footer)
		_footer()
		draw_set_transform_matrix(board)
	if _sheet_open:
		_draw_fitness()
	elif _pending != "":
		_draw_dialog()
	elif not _notice.is_empty():
		var r := Rect2(76,650,764,66)
		_box(r,CREAM,6,GREEN,2)
		_text(_notice,r.grow(-8),23,INK,_sans,false,true)

func _draw_sheet() -> void:
	_box(Rect2(SHEET.position+Vector2(2,4),SHEET.size),Color("d4bd9b"),6)
	_box(SHEET,CREAM,6,Color("d6cbb9"),1)
	_text(Loc.t("rg_pocket" if recipient!=null else ("bag_pocket" if tab == 0 else "bag_important")).to_upper(),Rect2(960,96,360,40),18,RED,_sans)
	draw_line(Vector2(960,144),Vector2(1320,144),Color("cdbfa9"),1)
	var it = _selected_item()
	if it == null:
		_icon("azafran",Vector2(1140,268),190,-6)
		_text(Loc.t("inv_empty_obj" if tab == 0 else "inv_empty_key"),Rect2(955,365,370,200),26,INK,_sans,false,true)
		_button("back",Loc.t("tch_close"),Rect2(949,628,382,60),BLUE)
		return
	if it.has("amount"):
		_icon(it.id,Vector2(1140,231),165,-4)
		_text(it.amount,Rect2(952,315,376,43),31,INK,_sans)
	else:
		_icon(it.id,Vector2(1140,253),185,-4)
		_text("× %d" % it.qty,Rect2(1228,309,104,40),22,INK,_sans)
	if _smokes > 0:
		_draw_smokes()
		return
	var title := Rect2(948,359,384,61)
	_text(it.name,title,37,BLUE,_pen)
	_underline(it.name,title,37)
	_text(it.desc,Rect2(956,431,368,98),21,INK,_sans,false,true)
	if recipient!=null:
		_text(G.regalos.known_label(recipient.id,it.id),Rect2(954,534,372,85),27,GREEN,_pen)
		_button("use",Loc.t("rg_give"),Rect2(949,628,183,60),BLUE)
		_button("back",Loc.t("tch_back"),Rect2(1148,628,183,60),RED)
		return
	var tech := tech_line(it.id).trim_prefix("(").trim_suffix(")")
	if it.id in Goods.MEALS or it.id in Goods.HOME:
		tech = Loc.t(Goods.effect(it.id))
	elif it.id=="vino" and not G.coop:
		tech = Loc.t("body_drink")
	elif it.id=="don_juan":
		tech = Loc.t("una_scent_on" if G.ultima.scented() else "una_effect")
	elif it.id == "agenda":
		tech = Loc.t("bag_news")
	elif it.id == "panuelo":
		tech = Loc.t("bag_scarf_on" if _wearing_scarf() else "bag_scarf")
	elif tech == "" and tab == 1:
		tech = Loc.t("inv_key_lock")
	elif tech == "" and it.id.begins_with("m_"):
		tech = Loc.t("bag_market")
	_text(tech,Rect2(954,534,372,85),25,GREEN,_pen,false,true)
	draw_line(Vector2(948,626),Vector2(1332,626),Color("cdbfa9"),1)
	var usable: bool = it.get("usable",false)
	var can_drop: bool = tab == 0 and it.get("droppable",false)
	var r := Rect2(949,628,183 if can_drop else 382,60)
	if usable:
		var verb: String = "puesto_store" if it.id in Goods.HOME else VERBS.get(it.id,"bag_eat" if it.id in Goods.MEALS else "inv_use")
		if it.id == "panuelo":
			verb = "bag_take_off" if _wearing_scarf() else "bag_wear"
		_button("use",Loc.t(verb),r,BLUE)
	else:
		_button("back",Loc.t("tch_close"),r,BLUE)
	if can_drop:
		_button("drop",Loc.t("inv_drop"),Rect2(1148,628,183,60),RED)

func _draw_smokes() -> void:
	var name_key := "inv_n_pitillo" if _smokes == 1 else "pitillos_tag_buy"
	var label := "%d %s" % [_smokes, Loc.t(name_key).to_lower()]
	var title := Rect2(1020,358,240,73)
	_text(label,title,37,BLUE,_pen)
	_underline(label,title,37)
	for side in [-1,1]:
		var r := Rect2(1140 + side * 156 - 36,354,72,82)
		var enabled: bool = _smokes > 1 if side < 0 else _smokes < G.fumar.available()
		_hit["less" if side < 0 else "more"] = r
		var c := r.get_center()
		draw_colored_polygon(PackedVector2Array([c + Vector2(11*side,0),c + Vector2(-9*side,14),c + Vector2(-9*side,-14)]), BLUE if enabled else Color("cdc3b3"))
	_text(tech_line("pitillo").trim_prefix("(").trim_suffix(")"),Rect2(954,438,372,66),20,INK,_sans,false,true)
	_text(G.rest_target(_smokes),Rect2(954,521,372,77),32,GREEN,_pen)
	draw_line(Vector2(948,626),Vector2(1332,626),Color("cdbfa9"),1)
	_button("smoke",Loc.t("smoke_verb"),Rect2(949,628,183,60),BLUE,true)
	_button("back",Loc.t("tch_back"),Rect2(1148,628,183,60),RED)

func _draw_dialog() -> void:
	_hit.clear()
	draw_rect(_board().affine_inverse()*Rect2(Vector2.ZERO,size),Color("251507ad"))
	_box(Rect2(430,270,580,270),CREAM,8)
	_text(Loc.t("rg_one" if recipient!=null else "bag_ask"),Rect2(460,300,520,59),40,BLUE,_pen)
	var it = _selected_item()
	var label: String = it.name
	if recipient!=null:
		label = "1 × "+it.name+"  →  "+recipient.shown_name()
	elif it.qty > 1:
		label += " · " + Loc.t("bag_amount") % it.qty
	_text(label,Rect2(456,365,528,60),22,INK,_sans,false,true)
	_button("keep",Loc.t("bag_keep"),Rect2(460,443,248,61),BLUE,not _confirm)
	_button("discard",Loc.t("rg_give" if recipient!=null else ("bag_one" if it.qty > 1 else "inv_drop")),Rect2(732,443,248,61),GREEN if recipient!=null else RED,_confirm)

func _footer() -> void:
	var pad := Controls.pad
	var hints := [[Controls.pad_label("lb")+" "+Controls.pad_label("rb") if pad else "Tab","bag_tabs"],["← ↑ ↓ →","bag_select"]]
	if recipient!=null: hints.pop_front()
	if _pages() > 1 and not pad:
		hints.append(["PgUp / PgDn","bag_page"])
	if _hit.has("use"):
		hints.append([Controls.glyph("ok"),"rg_give" if recipient!=null else "inv_use"])
	if _hit.has("drop"):
		hints.append([Controls.pad_label("x") if pad else Loc.t("key_delete"),"inv_drop"])
	if recipient==null and not G.coop:
		hints.append([("L3" if Controls.playstation() else "LS") if pad else "H","body_sheet"])
	hints.append([Controls.glyph("esc"),"tch_close"])
	if _sheet_open:
		hints = [[Controls.glyph("esc"),"tch_back"]]
	elif _smokes > 0:
		hints = [["← →","bag_select"],[Controls.glyph("ok"),"smoke_verb"],[Controls.glyph("esc"),"tch_back"]]
	var width := 1372.0/hints.size()
	for i in hints.size():
		var key := Rect2(34+i*width,763,17+12*hints[i][0].length(),33)
		_box(key,Color.TRANSPARENT,4,Color("fffcef99"),1)
		_text(hints[i][0],key,18,CREAM,_sans)
		_text(Loc.t(hints[i][1]),Rect2(key.end.x+10,753,width-key.size.x-22,53),18,CREAM,_sans,true)
