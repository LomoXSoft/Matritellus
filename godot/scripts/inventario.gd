extends Control
## The field bag opens on foot with I, Y, Triangle or the touch button.
## Two tabs:
##   0 - Objetos       (usable / consumable / discardable items: saffron, takeaway food, pitillos, etc.)
##   1 - Objetos clave (non-sellable, non-droppable key & mission items: phone, peña neckerchief, bat, spray, posters...)

const Creator = preload("res://scripts/creator.gd")

const COLS := 4
const ROWS := 3
const SLOTS := COLS * ROWS

const CREAM := Color("ffedc5")
const INK := Color("392516")
const GREEN := Color("385135")
const RED := Color("a8331e")
const BLUE := Color("193b62")
const BOARD := Vector2(1440,810)
const SHEET := Rect2(918,72,440,626)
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
const VERBS := {"cafe":"bag_drink","jamon_taper":"bag_eat","kebab":"bag_eat","bocata":"bag_eat",
	"galletas_perro":"bag_feed","agenda":"bag_agenda","camara":"bag_camera"}

var G
var open := false
var tab := 0
var sel := 0                    # absolute index, even on later pages
var _mouse_was := Input.MOUSE_MODE_CAPTURED
var _list_cache: Array = []
var _hit := {}
var _pending := ""
var _confirm := false
var _cloth: Texture2D
var _pieces: Texture2D
var _serif: SystemFont
var _heavy: FontVariation
var _pen: Font
var _notice := ""
var _timer := Timer.new()
var _desk := preload("res://scripts/fondo_panoramico.gd").new()

func setup(game) -> void:
	G = game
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

func show_bag() -> void:
	if open:
		return
	_cloth = load("res://assets/morral/lona.png")
	_pieces = load("res://assets/morral/piezas.png")
	if _serif == null:
		_serif = SystemFont.new()
		_serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
		_serif.fallbacks = [ThemeDB.fallback_font]
		_heavy = FontVariation.new()
		_heavy.base_font = _serif
		_heavy.variation_embolden = 0.7
		_pen = preload("res://scripts/menu.gd").paint_font()
	open = true
	visible = true
	sel = 0
	_mouse_was = Input.mouse_mode
	G._hold_world(true)
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.beep(660.0, 0.05, 1, -16.0)
	_refresh()
	Touch._context_tick()

func close() -> void:
	if not open:
		return
	open = false
	_pending = ""
	_notice = ""
	_hit.clear()
	_timer.stop()
	_cloth = null
	_pieces = null
	_desk.clear()
	visible = false
	G._hold_world(false)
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
			"usable": key_id in ["kebab", "jamon_taper", "bocata", "galletas_perro", "cafe"],
			"droppable": true,
		})
	return out

func key_items() -> Array:
	var out: Array = []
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
	# Peña neckerchief
	var pena: String = Creator.PENAS[G.look_sel[11]] if G.look_sel.size() > 11 else ""
	out.append({
		"id": "panuelo",
		"icon": "panuelo",
		"name": Loc.t("inv_n_panuelo"),
		"desc": String(Loc.t("inv_d_panuelo")) % pena,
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
	if bool(G.stats.get("camara", false)):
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

func use_selected() -> bool:
	if tab != 0:
		var key = _selected_item()
		if key != null and bool(key.get("usable", false)) and String(key["id"]) == "pitillo":
			close()
			return G.fumar.use()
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
		close()
		return G.fumar.use()
	if id == "cafe" and G.get("mostrador") != null and G.mostrador != null:      # drunk: a quarter faster for a day (mostrador.gd)
		close()
		return G.mostrador.drink()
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
	tab = which
	_notice = ""
	sel = 0
	Sfx.beep(600.0, 0.04, 1, -18.0)
	_refresh()

func _ask_drop() -> void:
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
		drop_selected()

func _board() -> Transform2D:
	var s := _desk.menu_scale(size)
	return Transform2D(0.0, Vector2.ONE*s, 0.0, (size-BOARD*s)*0.5)

func _tap(p: Vector2) -> void:
	for id in _hit:
		if not _hit[id].has_point(p):
			continue
		if _pending != "":
			_answer(id == "discard")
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
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:
			if _pending == "" and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				_flip(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			return
		_tap((_board().affine_inverse() * get_global_transform().affine_inverse()) * e.position)
		return
	var back := e.is_action_pressed("inventory") or e.is_action_pressed("pause") or e.is_action_pressed("m_back")
	var accept := e.is_action_pressed("m_accept") or e.is_action_pressed("interact")
	if _pending != "":
		if back or accept:
			_answer(not back and _confirm)
		elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
			_confirm = e.is_action_pressed("m_right")
			queue_redraw()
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
	var i := ART.find(id)
	if i < 0:
		i = ART.find("otro")
	return Rect2((i%7)*224,floori(i/7.0)*224,224,224)

func _icon(id: String, centre: Vector2, width: float, angle := 0.0, parent := Transform2D.IDENTITY) -> void:
	var r := Rect2(centre-Vector2.ONE*width*0.5,Vector2.ONE*width)
	var src := art_region(id)
	draw_set_transform_matrix(_board()*parent*_tilt(r,angle))
	draw_texture_rect_region(_pieces,r,src)
	draw_set_transform_matrix(_board()*parent)

func _button(id: String, title: String, r: Rect2, ink: Color, parent := Transform2D.IDENTITY) -> void:
	_hit[id] = parent*r
	draw_rect(Rect2(r.position+Vector2(1,4),r.size),INK)
	draw_rect(r,ink)
	draw_rect(r,INK,false,2,true)
	var seam := r.grow(-6)
	var points := [seam.position,Vector2(seam.end.x,seam.position.y),seam.end,Vector2(seam.position.x,seam.end.y)]
	for i in 4:
		draw_dashed_line(points[i],points[(i+1)%4],Color("f9d99d"),1.4,5)
	_text(title,r.grow(-10),26,CREAM,_heavy)

func _draw() -> void:
	if not open:
		return
	_refresh_selection()
	_hit.clear()
	var board := _board()
	draw_set_transform_matrix(board)
	_desk.paint(self,board.origin/board.get_scale())
	draw_texture(_cloth,Vector2.ZERO)
	_icon("azafran",Vector2(343,111),58,-4)
	_text(Loc.t("bag_title"),Rect2(374,74,239,67),42,GREEN,_pen)
	for i in 2:
		var r := Rect2(94+i*231,184,218 if i == 0 else 258,61)
		_hit["normal" if i == 0 else "key"] = r
		var src := Rect2(193,1344,256,77) if i == tab else Rect2(456,1344,261,77)
		draw_texture_rect_region(_pieces,r.grow_individual(3,5,3,10),src)
		_icon("bolsillo" if i == 0 else "llave",r.position+Vector2(29,30),34)
		_text(Loc.t(LABELS[i]),r.grow_individual(-50,-6,-12,-6),25,INK if i == tab else CREAM,_heavy)
	for side in [-1,1]:
		var r := Rect2(693+side*75,188,54,51)
		if _pages() > 1:
			_hit["prev" if side < 0 else "next"] = r.grow(5)
		draw_rect(r,Color("82431e") if _pages()>1 else Color("66442677"))
		draw_rect(r.grow(-2),Color("c39758"),false,2)
		_text("‹" if side < 0 else "›",r,39,CREAM if _pages()>1 else Color("bba579"),_heavy)
	_text("%d / %d" % [_page()+1,_pages()],Rect2(674,184,92,57),24,CREAM,_heavy)
	for cell in SLOTS:
		var r := Rect2(93+(cell%COLS)*188,267+floori(cell/float(COLS))*144,173,132)
		var index := _page()*SLOTS+cell
		if index >= _list_cache.size():
			draw_circle(r.get_center(),4,Color("43352277"))
			continue
		var it: Dictionary = _list_cache[index]
		_hit[str(index)] = r
		if index == sel:
			draw_texture_rect_region(_pieces,r.grow(8),Rect2(0,1342,189,148))
		_icon(it.id,r.get_center()+Vector2(0,-2 if index == sel else 2),114 if index == sel else 107,-7 if cell%2 == 0 else 6)
		if it.qty > 1:
			var width := 28 + str(it.qty).length()*14
			var ticket := Rect2(r.end-Vector2(width+9,37),Vector2(width,30))
			draw_set_transform_matrix(_board()*_tilt(ticket,-4))
			draw_rect(ticket,CREAM)
			draw_rect(ticket,INK,false,1)
			_text("×%d" % it.qty,ticket,21,INK,_heavy)
			draw_set_transform_matrix(_board())
	_draw_sheet()
	draw_set_transform_matrix(_board())
	_hit.close = Rect2(1350,22,64,64)
	draw_circle(_hit.close.get_center(),31,RED,true,-1,true)
	draw_circle(_hit.close.get_center(),31,CREAM,false,3,true)
	_text("×",_hit.close,46,CREAM,_serif)
	_footer()
	if _pending != "":
		_draw_dialog()
	elif not _notice.is_empty():
		var r := Rect2(76,650,764,66)
		draw_rect(r,Color("18332a"))
		draw_rect(r,CREAM,false,2)
		_text(_notice,r.grow(-8),23,CREAM,_heavy,false,true)

func _draw_sheet() -> void:
	var tilt := _tilt(SHEET,1.4)
	draw_set_transform_matrix(_board()*tilt)
	_text(Loc.t("bag_pocket" if tab == 0 else "bag_important").to_upper(),Rect2(990,99,296,37),21,RED,_heavy)
	for y in [137,141]:
		draw_line(Vector2(957,y),Vector2(1319,y),RED,1.3,true)
	var it = _selected_item()
	if it == null:
		_icon("azafran",Vector2(1138,268),190,-6,tilt)
		_text(Loc.t("inv_empty_obj" if tab == 0 else "inv_empty_key"),Rect2(953,365,370,200),26,INK,_serif,false,true)
		_button("back",Loc.t("tch_close"),Rect2(947,608,382,60),BLUE,tilt)
		return
	_icon(it.id,Vector2(1138,255),204,-7,tilt)
	var stamp := Rect2(1241,316,78,40)
	draw_set_transform_matrix(_board()*tilt*_tilt(stamp,7))
	for n in [0,4]:
		draw_rect(stamp.grow(-n),RED,false,1.5,true)
	_text("× %d" % it.qty,stamp.grow(-5),23,RED,_heavy)
	draw_set_transform_matrix(_board()*tilt)
	_text(it.name,Rect2(946,365,384,61),37,BLUE,_pen)
	_text(it.desc,Rect2(954,430,368,89),23,INK,_serif,false,true)
	var tech := tech_line(it.id).trim_prefix("(").trim_suffix(")")
	if it.id == "agenda":
		tech = Loc.t("bag_news")
	elif it.id == "panuelo":
		tech = Loc.t("bag_scarf")
	elif tech == "" and tab == 1:
		tech = Loc.t("inv_key_lock")
	elif tech == "" and it.id.begins_with("m_"):
		tech = Loc.t("bag_market")
	for y in [526,595]:
		draw_dashed_line(Vector2(956,y),Vector2(1320,y),Color("af8154"),1.5,5)
	_text(tech,Rect2(954,531,368,59),21,GREEN,_heavy,false,true)
	var usable: bool = it.get("usable",false)
	var can_drop: bool = tab == 0 and it.get("droppable",false)
	var r := Rect2(947,611,183 if can_drop else 382,60)
	if usable:
		_button("use",Loc.t(VERBS.get(it.id,"inv_use")),r,GREEN,tilt)
	else:
		_button("back",Loc.t("tch_close"),r,BLUE,tilt)
	if can_drop:
		_button("drop",Loc.t("inv_drop"),Rect2(1146,611,183,60),RED,tilt)

func _draw_dialog() -> void:
	_hit.clear()
	draw_rect(_board().affine_inverse()*Rect2(Vector2.ZERO,size),Color("251507bd"))
	var r := Rect2(420,262,600,286)
	draw_rect(r,CREAM)
	draw_rect(r.grow(-10),Color("996735"),false,3)
	_text(Loc.t("bag_ask"),Rect2(460,284,520,59),40,BLUE,_pen)
	var it = _selected_item()
	_text(it.name,Rect2(453,352,534,42),27,INK,_heavy)
	if it.qty > 1:
		_text(Loc.t("bag_amount") % it.qty,Rect2(453,397,534,36),23,INK,_serif)
	_button("keep",Loc.t("bag_keep"),Rect2(460,451,248,61),BLUE)
	_button("discard",Loc.t("bag_one" if it.qty > 1 else "inv_drop"),Rect2(732,451,248,61),RED)
	draw_rect(_hit["discard" if _confirm else "keep"].grow(6),Color("db9323"),false,5)

func _footer() -> void:
	if Touch.on:
		_text(Loc.t("bag_touch"),Rect2(50,750,1340,55),25,CREAM,_pen)
		return
	var pad := Controls.pad
	var hints := [["LB RB" if pad else "Tab","bag_tabs"],["← ↑ ↓ →","bag_select"]]
	if _pages() > 1 and not pad:
		hints.append(["PgUp / PgDn","bag_page"])
	if _hit.has("use"):
		hints.append([Controls.glyph("ok"),"inv_use"])
	if _hit.has("drop"):
		hints.append(["X" if pad else ("Supr" if Loc.lang=="es" else "Del"),"inv_drop"])
	hints.append([Controls.glyph("esc"),"tch_close"])
	var width := 1372.0/hints.size()
	for i in hints.size():
		var key := Rect2(34+i*width,763,17+12*hints[i][0].length(),33)
		draw_rect(key,CREAM)
		_text(hints[i][0],key,18,INK,_serif)
		_text(Loc.t(hints[i][1]),Rect2(key.end.x+10,753,width-key.size.x-22,53),21,CREAM,_serif,true)
