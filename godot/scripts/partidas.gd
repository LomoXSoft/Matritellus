extends "res://scripts/carga_pared.gd"
## The saves are read by game.gd. This book only shows the checkpoint,
## even if the player is still in a different town or a different game.
const BOOK_LAYER := "PartidasCarga"
const BOOK := Rect2(176, 161, 1048, 444)
const LEFT := 48
const ROW := 94
const FIRST := 88
const CLOSE := Vector2(1335,78)
const CONTINUE := 4  # 0..2 preview a save, 3 goes back.
var _rings_panel: Control
var _resume: Label
var _finger := -1
var _start := Vector2.ZERO
var _target := -1
var loading := false
var selected := -1
var _book: Control
var _page: Control
var _rows: Array = []
var _portraits: Array = []
var _back: Label
var _task: Label
var _note: Label
var _town: Label
var _picture: Control
var _figures: Texture2D
var _who := ""
var _clock := false
var _turn: Tween
var _foot: RichTextLabel

## After the bridge all chapters share the same step. Show only errands
## that the save has already revealed. Never call into the live NPCs.
static func after_bridge(st: Dictionary, pc: int, station_cost: int) -> Array:
	if st.has("ol_turno") or st.get("olivas","")=="hato":
		return ["ol_title","eusebio","ol_resume" if st.has("ol_turno") else ("ol_call" if st.get("ol_hato",false) else "ol_shop")]
	if st.get("descansemos","")=="done" and st.get("cierre","hecho")!="hecho":
		return ["fin_title","paca","obj_sleep" if st.cierre=="duerme" else "fin_obj_sal"]
	if st.get("rosco","")=="done" and st.has("descansemos") and st.descansemos!="done":
		var qp := String(st.descansemos)
		return ["qp_title","maruja","qp_obj_"+("sube" if qp=="sube" else ("cinta" if qp in ["p8","despues"] else "orden"))]
	if st.get("autos","")=="done" and st.get("coartadas","")=="done" and st.get("rosco","")!="done":
		return ["ro_title","paca","ro_obj_"+String(st.get("rosco","cinta1"))]
	if st.get("autos","")=="done" and st.has("coartadas") and st.coartadas!="done":
		var co := String(st.coartadas)
		var left: Array = (["eco","asun","fel","ven"] if co=="ronda1" else ["eus","mar","jos"]).filter(func(x): return x not in st.get("co_vistos",[]))
		var key: String = {"llamada":"obj_espera","acta":"co_obj_acta","noche":"co_obj_noche","manana":"co_obj_noche","alberto":"co_obj_alb","paca":"co_obj_paca"}.get(co,"co_obj_"+String(left[0]) if not left.is_empty() else "co_obj_noche")
		return ["co_title","alcalde",key]
	if st.get("olivas","")=="done" and st.get("autos","")!="done":
		var clue := String(st.get("autos","koke"))
		return ["au_title","koke","au_"+clue if clue in ["koke","bego","reme","cuenta"] else "au_cuenta"]
	if st.has("archivo_maruja") and st.archivo_maruja!="done":
		return ["ar_title","maruja","obj_ar_"+String(st.archivo_maruja)]
	if st.has("sintrom") and st.sintrom!="done":
		return ["sin_title","paca","obj_sin_"+String(st.sintrom)]
	var chapter := String(st.get("trapos",""))
	if chapter=="done" and st.get("mazo","")!="done":
		var step := String(st.get("mazo","josefa"))
		var face := "josefa" if step in ["josefa","entrega"] else ("paca" if step=="paca" else "")
		return ["mazo_title",face,"obj_mazo_"+step]
	if chapter in ["maruja","paca","josefa","tienda","casa"]:
		return ["trapos_title",chapter if chapter in ["maruja","paca","josefa"] else "", "obj_trapos_"+chapter]
	if st.get("est_done", false) and not st.get("ju_done", false):
		return ["ju_title", "juani", "log_ju_noche" if st.get("ju_on", false) else "obj_ju_meet"]
	if not st.has("estacion") and not st.get("est_done", false):
		if st.get("est_tres", false):
			return ["est_title", "alberto", "obj_est_pagar" if pc >= station_cost else "obj_est_pc", station_cost]
		if st.get("est_on", false):
			var n := 0
			for key in ["est_felipe", "est_eco", "est_alcalde"]:
				if st.get(key, false):
					n += 1
			return ["est_title", "alberto", "obj_est_tres", n]
		if st.get("est_called", false) or st.get("est_met", false):
			return ["est_title", "alberto", "obj_est_meet"]
	if (st.get("eco_called", false) or st.get("eco_met", false)) and not st.get("eco_done", false):
		return ["eco_title", "ecoletas", "obj_ver_eco"]
	if not st.has("trapos") and not st.get("uc_done",false) and (st.has("uc_call") or st.has("uc_open")):
		if st.get("uc_open",false): return ["uc_title","felipe","uc_obj_aula"]
		return ["uc_title","felipe","uc_obj",preload("res://scripts/universidad.gd").COST]
	if (st.get("xandro_called", false) or st.get("xandro_intro", false)) and not st.get("xandro_won", false):
		return ["xandro_story_title", "xandro", "obj_ver_xandro"]
	if st.has("koke") and not st.has("koke_ok") and not st.has("koke_done_h") and not st.get("xandro_won", false):
		return ["koke_story_title", "koke", "obj_koke_coche" if st.has("koke_brief") else "obj_ver_koke"]
	if st.get("casa") is Dictionary and st["casa"].get("st") == "paca":
		return ["reg_herencia", "paca", "obj_casa_paca"]
	return []

func _layout() -> void:
	super()
	if _book != null:
		_fit_book()
	if _resume != null:
		_resume.position.y = (size.y - sheet.position.y) / sheet.scale.y - 62

# Keep the spine under the title. The translucent gameplay controls can
# overlap the paper. Leave the whole centre of each row available to tap.
func _fit_book() -> void:
	var k := sheet.scale.x
	if k <= 0.0:
		return
	var centre := BOOK.get_center()
	var fit := 1.0
	var compact := Touch.on and not loading
	heading.position.y = 20 if compact else 31
	stroke.position.y = 101 if compact else 112
	_book.size.y = 378.0 if compact else BOOK.size.y
	_book.pivot_offset = _book.size * 0.5
	if compact:
		var extent := (Transform2D(_book.rotation, Vector2.ZERO) * Rect2(Vector2.ZERO, _book.size)).size * k
		var top := sheet.position.y + (stroke.position.y + stroke.size.y) * k + 10.0
		var bottom := size.y - 78.0 * k
		fit = minf(1.22, minf((size.x - 156.0 * k) / extent.x, (bottom - top) / extent.y))
		centre.y = (top + extent.y * fit * 0.5 - sheet.position.y) / k
	var shift := 80.0 if _who.is_empty() else 0.0
	_picture.scale = Vector2.ONE * (0.78 if compact else 1.0)
	_picture.position = Vector2(102 + shift if compact else 43, 210 if compact else 232)
	_town.position = Vector2(66 + shift if compact else 32, 300 if compact else 353)
	_rings_panel.scale.y = _book.size.y / BOOK.size.y
	_book.queue_redraw()
	_page.queue_redraw()
	_book.scale = Vector2.ONE * fit
	_book.position = centre - _book.pivot_offset

func _controls() -> void:
	_finger = -1
	_fit_book()
	_back.visible = not loading and not Touch.on
	_foot.visible = loading or not Touch.on
	_resume.visible = Touch.on and not loading and selected >= 0
	_resume.text = Loc.t("m_back") if selected == 3 else Loc.t("menu_continue")+"  ›"
	top_crack = not Touch.on or loading  # Leave the corner clear for the close button.
	queue_redraw()
	sheet.queue_redraw()

func _close_icon() -> void:
	if Touch.on and not loading:
		Menu.draw_touch_close(sheet,CLOSE)

func _ready() -> void:
	super()
	title(Loc.t("book_title"))
	_book = panel(sheet, BOOK)
	_book.pivot_offset = _book.size * 0.5
	_book.rotation = -0.017
	_book.draw.connect(_cover)
	label(_book, Rect2(LEFT, 19, 437, 62), Loc.t("m_saves"), 40 if Touch.on else 35, INK, true)
	for i in 3:
		var y := FIRST + i * ROW
		var row := panel(_book, Rect2(LEFT, y, 444, ROW))
		row.draw.connect(_row.bind(row, i))
		var number := label(row, Rect2(0, 17, 44, 44), str(i+1), 27)
		var mission := label(row, Rect2(60, -3, 310, 48), "", 29, INK, true)
		var data := label(row, Rect2(60, 42, 310, 36), "", 20, MUTED, true)
		data.add_theme_font_override("font", ThemeDB.fallback_font)
		_rows.append([row, number, mission, data])
	_back = label(_book, Rect2(LEFT, 371, 440, 49), Loc.t("m_back"), 27, MUTED)
	_page = panel(_book, Rect2(524, 0, 524, 444))
	_page.draw.connect(_paper.bind(_page))
	_task = label(_page, Rect2(48, 24, 429, 57), "", 36, BLUE, true)
	_note = label(_page, Rect2(48, 83, 433, 119), "", 29, INK, true, true)
	_note.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_town = label(_page, Rect2(32, 353, 228, 53), "", 31, BLUE)
	_town.rotation = -0.06
	_picture = panel(_page, Rect2(43, 232, 428, 178))
	_picture.draw.connect(_illustrate)
	_rings_panel = panel(_book, Rect2(497, 0, 54, 444))
	_rings_panel.draw.connect(_rings.bind(_rings_panel))
	_foot = RichTextLabel.new()
	_foot.bbcode_enabled = true
	_foot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_foot.offset_top = -51
	_foot.offset_bottom = -7
	_foot.scroll_active = false
	_foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_foot.add_theme_font_size_override("normal_font_size", 19)
	_foot.add_theme_color_override("default_color", PAPER)
	add_child(_foot)
	_resume = label(sheet,Rect2(510,658,380,62),"",40,PAPER)
	sheet.draw.connect(_close_icon)
	Controls.device_changed.connect(_controls)
	_layout()
	_controls()

func row_at(pos: Vector2, items: Array, preview := false) -> int:
	if loading:
		return -1
	if Touch.on:
		if Touch.blocks_tap(pos):
			return -1
		if (sheet.get_global_transform_with_canvas().affine_inverse() * pos).distance_to(CLOSE) <= 50:
			return 3
		if _resume.visible and _resume.get_global_rect().grow(10).has_point(pos):
			return CONTINUE if preview and selected != 3 else selected
	var p := _book.get_global_transform_with_canvas().affine_inverse() * pos
	if p.x < 25 or p.x > 505:
		return -1
	if _back.visible and p.y >= 370 and p.y <= 429:
		return 3
	var i := floori((p.y - FIRST) / ROW)
	return i if i >= 0 and i < 3 and items[i].has("do") else -1

# Only commit a tap on release, on the same target. The highlighted row confirms the preview.
func touch_target(e: InputEvent, items: Array) -> int:
	if e is InputEventScreenDrag:
		if e.index == _finger and e.position.distance_to(_start) > 24:
			_target = -1
		return -1
	if e.canceled:
		if e.index == _finger:
			_finger = -1
		return -1
	var hit := row_at(e.position,items,true)
	if e.pressed:
		if _finger == -1:
			_finger = e.index
			_start = e.position
			_target = hit
	elif _finger == e.index:
		_finger = -1
		if hit == _target and e.position.distance_to(_start) <= 24:
			return hit
	return -1

func show_slots(items: Array, pick: int, opening := false) -> void:
	if loading:
		return
	loading = opening
	_foot.text = Loc.t("loading") if loading else Loc.t("m_foot")
	_back.add_theme_color_override("font_color", BLUE if pick == 3 else MUTED)
	if loading:
		for frame in _portraits:
			frame.queue_free()
		_portraits.clear()
	for i in 3:
		var it: Dictionary = items[i]
		var row: Array = _rows[i]
		var enabled := it.has("summary")
		var colour := BLUE if i == pick else (INK if enabled else MUTED)
		row[1].add_theme_color_override("font_color", PAPER if i == pick else colour)
		row[2].add_theme_color_override("font_color", colour)
		fit(row[2], it["mission"], 36 if Touch.on else 29)
		fit(row[3], it.get("summary", ""), 28 if Touch.on else 20)
		row[0].queue_redraw()
		if selected == -1 and not loading and enabled:
			var face := Menu.Portrait.framed(it["face"], Vector2i(51, 63))
			face.position = Vector2(378, 6)
			row[0].add_child(face)
			_portraits.append(face)
	var changed := selected != pick
	selected = pick
	if pick != 3:
		_who = items[pick]["who"]
	_controls()
	if pick == 3:
		if not items.slice(0, 3).any(func(it): return it.has("summary")):
			_task.text = Loc.t("m_empty")
			_picture.hide()
			_foot.text = ""
		return
	_page.visible = true
	var current: Dictionary = items[pick]
	_clock = current["camunas"]
	var town := "Camuñas" if _clock else "Madridejos"
	_town.text = town
	fit(_task, current["task"], 42 if Touch.on else 36)
	fit(_note, current["objective"], 36 if Touch.on else 29)
	_picture.queue_redraw()
	if opening:
		title(Loc.t("book_return") % town)
		set_progress(0)
	if changed or opening:
		if _turn != null:
			_turn.kill()
		_page.scale.x = 0.96 if opening else 0.78
		_page.modulate.a = 1.0 if opening else 0.38
		_turn = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_turn.tween_property(_page, "scale:x", 1.0, 0.24)
		_turn.tween_property(_page, "modulate:a", 1.0, 0.18)

func _row(row: Control, i: int) -> void:
	row.draw_circle(Vector2(22,39), 20, BLUE if i == selected else INK, i == selected, -1 if i == selected else 2, true)
	if i == selected:
		brush(row, 57, 78, 296)

func _cover() -> void:
	var r := Rect2(Vector2.ZERO, _book.size)
	_book.draw_rect(Rect2(Vector2(4,8),r.size), Color(INK,0.17))
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(14)
	sb.set_border_width_all(4)
	sb.bg_color = Color("854c35")
	sb.border_color = Color("5b3324")
	_book.draw_style_box(sb, r)
	_book.draw_rect(Rect2(14,14,1020,r.size.y-26), Color("dcc9ab"))
	_paper(_book)
	_book.draw_colored_polygon(PackedVector2Array([Vector2(70,r.size.y-18),Vector2(103,r.size.y-18),Vector2(103,r.size.y+30),Vector2(87,r.size.y+18),Vector2(70,r.size.y+30)]),RED)

func _paper(c: Control) -> void:
	var x := 14 if c == _book else 0
	c.draw_rect(Rect2(x,13,510,_book.size.y-31), PAPER)
	for i in (8 if _book.size.y < 400 else 10):
		c.draw_line(Vector2(x,53+i*40), Vector2(x+510,53+i*40), Color(BLUE,0.16),1,true)
	for j in 8:
		c.draw_rect(Rect2(520-j*4 if c == _book else j*4,13,4,_book.size.y-31), Color(INK, 0.12-j*0.015))

func _rings(c: Control) -> void:
	for i in 9:
		var y := 46 + 44*i
		c.draw_line(Vector2(6,y+2),Vector2(48,y+2),Color(INK,0.22),12)
		c.draw_line(Vector2(5,y),Vector2(49,y),Color("755f49"),10)
		c.draw_line(Vector2(6,y-1),Vector2(48,y-1),Color("dbc5a0"),6)
		c.draw_line(Vector2(7,y-2),Vector2(47,y-2),PAPER,2)

func _illustrate() -> void:
	var c := _picture
	if _clock:
		# The Reloj and the blue skirting of the map's houses.
		for x in [31, 126]:
			c.draw_rect(Rect2(x,86,47,38), PAPER)
			c.draw_rect(Rect2(x,86,47,38), INK,false,2)
			c.draw_rect(Rect2(x,117,47,7),BLUE)
			c.draw_rect(Rect2(x+16,104,14,20),INK)
			c.draw_colored_polygon(PackedVector2Array([Vector2(x-4,86),Vector2(x+4,74),Vector2(x+43,74),Vector2(x+51,86)]),TILES[0])
		c.draw_rect(Rect2(78,36,48,88),INK,false,2)
		c.draw_arc(Vector2(102,61),16,0,TAU,32,INK,2,true)
		c.draw_polyline(PackedVector2Array([Vector2(102,49),Vector2(102,61),Vector2(111,65)]),INK,2,true)
		c.draw_rect(Rect2(87,13,30,23),INK,false,2)
		c.draw_rect(Rect2(97,20,10,16),INK)
		c.draw_colored_polygon(PackedVector2Array([Vector2(82,13),Vector2(102,-9),Vector2(122,13)]),RED)
	else:
		if _figures == null:
			_figures = load(Menu.FIGURES)
		c.draw_texture_rect(_figures,Rect2(23,1,160,120),false)
	if _who != "":
		c.draw_set_transform(Vector2(278,-9),0.105,Vector2.ONE)
		var caption := String(Loc.t("n_" + _who)).get_slice(" (",0)
		photo(c, _who, 128, caption)

