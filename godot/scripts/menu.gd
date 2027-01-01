extends Control
## The menus (main, saves, settings, controls, how to play, credits, pause), drawn as a whitewashed Manchego wall
## capped with roof tiles, with the options painted on it by a sign-writer's brush (Kaushan Script, OFL: assets/fuentes).
## The one selected is not boxed (the user, 23 Nov 2026: "No me gusta que sean textos entre cuadros el texto
## seleccionado, y la letra es muy básica"; of three looks, "Me gusta la A"): it turns añil, leans a little and grows,
## with a stroke of almagre brushed under it. The Agenda (the notebook) keeps its own look, plaques and all.
##
## game.gd supplies the content: `builder.call(page_id)` returns
##   {"title": String, "sub": String, "items": Array, "back": String page id | Callable | null}
## and each item is one of
##   {"text": String, "do": Callable}                                  an option
##   {"text": String, "value": String, "left": Callable, "right": Callable}   a setting changed with left / right
##   {"text": String, "plain": true}                                   a line of text (not selectable)
##   {"text", "do", "shine": true, "badge": String}                    an option in gold with a gleam going over it
##                                                                     and a little gold disc with a number (Premium)
##   {"duo": [card...], "pick": int, "pick_at": Callable, "do", "left", "right"}   cards side by side, one
##                                                                     of them picked (preferencias.gd)

const Portrait = preload("res://scripts/portrait.gd")
const INK := Color("2a221c")
const LIME := Color("f8f5ec")
const ANIL := Color("3f5fae")             # the chosen option on the wall
const ALMAGRE := Color("b0452a")          # the brush stroke under it
const MUTED := Color("7a6a58")
const LEAN := -0.035                      # (about two degrees)
const GROW := 1.08
const WALL_W := 1000.0                    # the wall at least this wide: a long low wall, not a square (the user, 23 Nov 2026:
                                          # "lo haría más panorámico, está muy cuadrado (o incluso alargado verticalmente)")
const PLINTH := 56.0
const WALL_FOOT := PLINTH + 22.0
const FIGURES := "res://assets/menu/quijote_sancho.svg"      # Don Quijote and Sancho in black sheet, as on the sign at the
                                          # old road's entrance (the user, 23 Nov 2026: "pondría alguna marca de ladrillo y
                                          # alguna pequeña grieta, un quijote y sancho en figuras negras en un lado, todo para
                                          # rellenar el hueco vacío ... (pero nosotros manteniendo el zócalo azul)")
static var _figs: Texture2D
static var _paint: Font                   # the sign-writer's letters
static var _dense: FontVariation          # the same, its lines closer (the long settings pages)

## the painted letters, with the plain font behind them for anything they lack
static func paint_font() -> Font:
	if _paint == null:
		var src = load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile
		if src == null:                     # (not imported yet: the plain letters, rather than an error)
			return ThemeDB.fallback_font
		var f: FontFile = src.duplicate()
		f.fallbacks = [ThemeDB.fallback_font]
		_paint = f
	return _paint

## "Lite" on a corner of the game's name or crest (Matritellus Lite, settings.gd lite; the user, 5 Dec 2026: "Ponle un
## Lite también en la esquina del logo en la introducción y en el menú"): the painted word in almagre, a little askew,
## at the bottom right of the picture as it is drawn (not of its box: the picture keeps its shape inside it)
static func lite_badge(pic: TextureRect, font_size: int, at := Vector2(0.7, 0.5)) -> Label:      # (at: how much of the word goes back over the corner)
	var l := Label.new()
	l.text = "Lite"
	l.add_theme_font_override("font", paint_font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", ALMAGRE)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", maxi(4, font_size / 6))
	l.rotation = deg_to_rad(-9.0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.add_child(l)
	var place := func() -> void:
		if pic.texture == null:
			return
		var ts: Vector2 = pic.texture.get_size()
		var k := minf(pic.size.x / ts.x, pic.size.y / ts.y)
		var drawn := ts * k
		var corner := (pic.size - drawn) / 2.0 + drawn
		var ls := l.get_combined_minimum_size()
		l.size = ls
		l.pivot_offset = ls / 2.0
		l.position = corner - ls * at
	pic.resized.connect(place)
	place.call()
	return l

## the painted letters with less room above and below them: its lines are tall, and the graphics page has 24 rows
static func dense_font() -> Font:
	if _dense == null:
		_dense = FontVariation.new()
		_dense.base_font = paint_font()
		_dense.spacing_top = -5
		_dense.spacing_bottom = -4
	return _dense

var builder: Callable
var over_wall := false           # The loading screen already paints the wall behind this menu.
var page := ""
var sel := 0
var capture = null              # a Callable waiting for the next key press (key rebinding)
var _items: Array = []
var _back = null
var _box: VBoxContainer
var _title: Label
var _sub: RichTextLabel
var _crest: TextureRect
var _list: VBoxContainer
var _foot: RichTextLabel
var _stones: Array = []
var _skin := ""                 # "" the wall; "notebook" the Agenda (and the Comunidad, in another cover)
var book                        # partidas.gd, only while choosing a save
var board                       # tablon.gd, shared by pause and its exit confirmation
var libreta
var preferencias                 # wall settings and the separate Premium notices
var minigames                    # one painted row per game, with a level selector
var handset                      # active only while a caller is offering a job
var flyer := 0
var _prog_bar: ProgressBar
## A long page (its "window": how many rows are shown at once) shows only that many, the chosen one always among them,
## with a slider at their side and a line above and below saying how many more there are; the wheel, the stick and
## the keys move through it, and a tap on those lines moves it a row (the user, 28 Nov 2026, of the developer's
## missions: "Pon un deslizador si ocupan demasiado")
var _top := 0
var _win := 0                   # (0: the whole page at once)
var _win_rows: Array = []       # [first row shown, rows shown, rows in all], for the slider
var _prog_lab: Label
var _scroll: ScrollContainer = null   # a page's long text that scrolls (the credits: _scroll_text)
var _scroll_y := 0.0                  # where it was, kept over a rebuild of the same page

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)      # anchors AND offsets, or the control stays 0 x 0 in the corner
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	_box.custom_minimum_size = Vector2(560, 0)
	centre.add_child(_box)
	_crest = TextureRect.new()
	_crest.texture = preload("res://scripts/parts.gd").texture("res://assets/logo.png")
	_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_crest.custom_minimum_size = Vector2(96, 96)
	_box.add_child(_crest)
	if Settings.lite:
		lite_badge(_crest, 30, Vector2(0.15, 0.9))      # (beside the crest, clear of the line under it)
	_sub = _rich(20, INK)
	_sub.add_theme_stylebox_override("normal", _plaque(Color("efe9da"), 2))
	_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(_sub)
	_title = _text(46, INK)
	_title.add_theme_stylebox_override("normal", _plaque(Color("efe9da"), 3))
	_title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(_title)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	_box.add_child(gap)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 3)
	_box.add_child(_list)
	_foot = _rich(15, Color("7a6a58"))
	_box.add_child(_foot)
	resized.connect(_resize_reading_page)
	_box.resized.connect(queue_redraw)
	_box.item_rect_changed.connect(queue_redraw)      # it also moves when its contents change (it is kept centred)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in range(22):             # the stones poking through the lime
		_stones.append([rng.randf(), rng.randf(), rng.randf_range(5.0, 11.0), rng.randf_range(0.7, 1.3)])

## a centred line that can carry the pictures of buttons (Controls.fill)
func _rich(size: int, color: Color) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("normal_font_size", size)
	l.add_theme_color_override("default_color", color)
	l.set_meta("h", int(round(size * 1.45)))
	return l

func _rich_text(l: RichTextLabel, text: String) -> void:
	l.text = text.replace("[img height=%d]" % Controls.ICON_H, "[img height=%d]" % int(l.get_meta("h", 22)))

func _text(size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _plaque(bg: Color, border: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = INK
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 22; sb.content_margin_right = 22; sb.content_margin_top = 2; sb.content_margin_bottom = 3
	return sb

static func draw_touch_close(canvas: CanvasItem, c: Vector2) -> void:
	canvas.draw_circle(c + Vector2(0,3),42,Color("55281038"),true,-1,true)
	canvas.draw_circle(c,42,Color("fffcef"),true,-1,true)
	canvas.draw_circle(c,38,ALMAGRE,true,-1,true)
	for side in [-1,1]:
		var arm := Vector2(15,15*side)
		canvas.draw_line(c-arm,c+arm,Color("fffcef"),7,true)

func open(id: String) -> void:
	page = id
	sel = -1
	_top = 0
	_scroll_y = 0.0
	visible = true
	rebuild()
	if Touch.on:
		Touch._context_tick()

func close() -> void:
	if handset != null:
		handset.hide_offer()
		handset = null
	visible = false
	capture = null
	_drop_book()
	if board != null:
		board.hide()
		board.queue_free()
		board = null
	_drop_libreta()
	_drop_preferencias()
	_drop_minigames()

func _drop_minigames() -> void:
	if minigames != null:
		minigames.hide()
		minigames.queue_free()
		minigames = null

func _drop_preferencias() -> void:
	if preferencias != null:
		preferencias.hide()
		preferencias.queue_free()
		preferencias = null

func _drop_libreta() -> void:
	if libreta != null:
		libreta.hide()
		libreta.queue_free()
		libreta = null

func next_flyer(by := 1) -> void:
	flyer = posmod(flyer + by,Loc.raw("board_ads").size())
	if board != null:
		board.queue_redraw()

func _drop_book() -> void:
	if book != null:
		book.hide()
		book.queue_free()
		book = null
	_box.visible = true

func rebuild() -> void:
	if book != null and book.loading:
		return
	var p: Dictionary = builder.call(page)
	_items = p["items"]
	if p.has("games"):
		if minigames == null:
			minigames = load("res://scripts/minijuegos.gd").new()
			add_child(minigames)
		_items = minigames.group(p.games,_items.back())
	else:
		_drop_minigames()
	_back = p.get("back")
	_title.text = p.get("title", "")
	_title.visible = _title.text != ""
	_rich_text(_sub, p.get("sub", ""))
	_sub.visible = _sub.text != ""
	_crest.visible = p.get("crest", false)
	_skin = p.get("skin", "")
	if handset != null and handset != p.get("handset"):
		handset.hide_offer()
	handset = p.get("handset")
	_rich_text(_foot, p.get("foot", ""))
	_dress_heads()
	# (big rows overlap a little; never where a plain line wraps onto a second line, which then lay over the next: the
	# credits and the how-to, 7 Dec 2026)
	var big_rows := _skin == "" and _items.all(func(it): return it.get("plain", false) or int(it.get("size", 26)) >= 24) \
		and not _items.any(func(it): return it.get("plain", false) and String(it.get("text", "")).length() > 60)
	_list.add_theme_constant_override("separation", 6 if page == "lang_pick" else (-8 if big_rows else 3))
	if sel < 0 or sel >= _items.size() or (_items[sel].get("plain", false) or _items[sel].has("meter") or _items[sel].has("progress")):
		sel = 0
		while sel < _items.size() - 1 and (_items[sel].get("plain", false) or _items[sel].has("meter") or _items[sel].has("progress")):
			sel += 1
	_prog_bar = null
	_prog_lab = null
	_scroll = null
	for c in _list.get_children():
		c.free()
	_win = int(p.get("window", 0))
	var first := 0
	var last := _items.size()
	_win_rows = []
	if board != null:
		board.hide()
	if page in ["settings","graphics","graphics_adv","sound","gameplay","controls","premium"]:
		_drop_book()
		_drop_libreta()
		_box.hide()
		if preferencias == null:
			preferencias = load("res://scripts/preferencias.gd").new()
			add_child(preferencias)
		preferencias.display(p)
		queue_redraw()
		return
	_drop_preferencias()
	if minigames != null:
		_drop_book()
		_drop_libreta()
		_box.hide()
		minigames.display(p)
		queue_redraw()
		return
	if _skin in ["libreta","notebook"]:
		_drop_book()
		_box.hide()
		var path := "res://scripts/agenda.gd" if _skin == "notebook" else "res://scripts/libreta.gd"
		if libreta != null and libreta.get_script().resource_path != path:
			_drop_libreta()
		if libreta == null:
			libreta = load(path).new()
			add_child(libreta)
		libreta.display(p)
		queue_redraw()
		return
	_drop_libreta()
	if handset != null:
		_drop_book()
		_box.hide()
		handset.show_offer(_title.text, _items, sel)
		queue_redraw()
		return
	if _skin == "tablon":
		_drop_book()
		_box.hide()
		if board == null:
			board = load("res://scripts/tablon.gd").new()
			add_child(board)
		board.display(p)
		queue_redraw()
		return
	if _skin == "saves":
		_box.hide()
		if book == null:
			book = load("res://scripts/partidas.gd").new()
			add_child(book)
		book.show_slots(_items, sel)
		queue_redraw()
		return
	_drop_book()
	if _win > 0 and _items.size() > _win:
		_top = clampi(_top, sel - _win + 2, sel - 1)        # (a row of room above and below the chosen one, where there is more)
		_top = clampi(_top, 0, _items.size() - _win)
		first = _top
		last = _top + _win
		_win_rows = [first, _win, _items.size()]
		_list.add_child(_more_row(-1, first))
	for i in range(first, last):
		var it: Dictionary = _items[i]
		var plain: bool = it.get("plain", false)
		if it.has("scroll"):                     # a long text read by scrolling (the credits)
			_list.add_child(_scroll_text(it))
			continue
		if it.has("progress"):                   # an in-place progress bar and its status line (updater)
			_list.add_child(_progress_row(it))
			continue
		if it.has("meter"):                      # a name, a bar and a number (the neighbours' trust)
			_list.add_child(_meter_row(it))
			continue
		if it.has("face"):                       # a saved game: the photo of who it is, and the label beside it
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 16)
			row.add_child(Portrait.framed(it["face"], Vector2i(70, 86)))
			var lab := _text(int(it.get("size", 22)), INK)
			lab.text = it["text"]
			lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if _skin == "":
				_painted(lab, int(it.get("size", 22)))
			if i == sel:
				_mark(lab)
			row.add_child(lab)
			row.set_meta("menu_i", i)
			_list.add_child(row)
			continue
		var l := _text(int(it.get("size", 17 if plain else 26)), Color("5a4a3a") if plain else INK)
		if not plain and _skin == "":
			_painted(l, int(it.get("size", 26)))
		var t: String = it["text"]
		if it.has("value"):
			t += ":   ‹ " + String(it["value"]) + " ›"
		if capture != null and i == sel:
			t = String(it["text"]) + ":   …"
		l.text = t
		if plain:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(640, 0)
		else:
			l.set_meta("menu_i", i)
			l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			if it.get("shine", false):
				_gleam(l, String(it.get("badge", "")))
			if i == sel:
				_mark(l)
		if page == "lang_pick":
			_language_cell(l, i)
		else:
			_list.add_child(l)
	if not _win_rows.is_empty():
		_list.add_child(_more_row(1, _items.size() - last))
	queue_redraw()
	_redraw_when_laid_out()

## Two equal tap targets per row. The label keeps its natural size for the painted underline.
func _language_cell(label: Label, i: int) -> void:
	if i % 2 == 0:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 12)
		_list.add_child(row)
	var cell := CenterContainer.new()
	cell.custom_minimum_size = Vector2(456, 84)
	cell.set_meta("menu_i", i)
	_list.get_child(-1).add_child(cell)
	cell.add_child(label)

func _language_move(dx: int, dy: int) -> void:
	# Wrap within the playable entries of each column.
	var column := sel % 2
	var rows := ceili((_items.size() - column) / 2.0)
	var row := floori(sel / 2.0)
	var target := posmod(row + dy, rows) * 2 + (column if dx == 0 else 1 - column)
	if target < _items.size() and target != sel:
		_move(target - sel)
		if Touch.on:
			Touch._context_tick()

## A long text in a box of its own height that scrolls (the user, 7 Dec 2026, of the credits: "una letra más grande y
## una distribución más legible y organizada estaría mejor, hacemos un scroll y ya está"). A line "Heading: the rest"
## goes as a heading over its text (unless "heads" is false: the how-to), any other line on its own, a blank one leaves
## a gap; the lines carry the pictures of buttons (Controls.fill: a pad player's how-to); the wheel, the stick, the keys
## and a finger move it (_unhandled_input), and a rebuild of the page leaves it where it was.
func _resize_reading_page() -> void:
	if visible and is_instance_valid(_scroll):
		rebuild()

## The box is centred. Reserve the deeper edge (the skirting) on both sides,
## plus room for its shadow. Let the translated title and Back keep their size.
func _fit_reading_page(sc: ScrollContainer, preferred: float) -> void:
	if not is_instance_valid(sc) or sc != _scroll or not visible:
		return
	var fixed := _box.get_combined_minimum_size().y - sc.get_combined_minimum_size().y
	var available := floorf(size.y - 2.0 * (WALL_FOOT + 16.0) - fixed)
	if available >= preferred:
		return
	var col := sc.get_child(0) as VBoxContainer
	var cut := 0.0
	# Finish the first view on a whole gesture page, key row or credit.
	# A heading alone at the bottom looks like another menu choice.
	for block in col.get_children():
		if block.get_script() == preload("res://scripts/tutorial_tactil.gd"):
			cut = block.compact_page()
			break
		if block is GridContainer:
			for i in range(0, block.get_child_count(), 2):
				var bottom: float = block.position.y + maxf(block.get_child(i).get_rect().end.y, block.get_child(i+1).get_rect().end.y)
				if bottom > available:
					break
				cut = bottom
		elif block.get_rect().end.y <= available and not (page == "credits" and block is Label):
			cut = block.get_rect().end.y
	sc.custom_minimum_size.y = maxf(1.0, minf(available, cut + 3.0) if cut > available * 0.68 else available)

func _scroll_text(it: Dictionary) -> Control:
	var wide := int(it.get("width", 800))
	if Touch.on:
		# Keep the centred text and its scrollbar inside the two tap zones.
		var inset := maxf(Touch.MENU_CLEARANCES[0].x, Touch.BACK_CLEARANCE.x) + 8.0
		wide = mini(wide, maxi(300, floori(size.x - 2.0 * inset)))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(wide, int(it.get("height", 390)))
	sc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bar := sc.get_v_scroll_bar()
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.48, 0.42, 0.35, 0.22)
	track.set_corner_radius_all(4)
	track.content_margin_left = 5
	track.content_margin_right = 5
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color("7a6a58")
	grab.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("scroll", track)
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(k, grab)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	sc.add_child(col)
	var w := wide - 36                          # (clear of the bar)
	for line in it["scroll"]:
		if line is Dictionary:                     # a heading of its own (and a line under it), or a table of two columns
			if line.has("gestures"):
				var guide := preload("res://scripts/tutorial_tactil.gd").new()
				guide.configure(line.gestures)
				col.add_child(guide)
			elif line.has("head") and page == "credits":
				var role := _text(22, INK)
				role.text = line.head
				var names := _text(19, Color("5a4a3a"))
				names.text = line.sub
				for label in [role, names]:
					label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					label.custom_minimum_size = Vector2(w, 0)
					col.add_child(label)
			elif line.has("head"):
				var hd := _text(24, INK)
				hd.text = String(line["head"])
				col.add_child(hd)
				if line.has("sub"):
					var sub := _text(16, Color("7a6a58"))
					sub.text = String(line["sub"])
					col.add_child(sub)
			elif line.has("table"):            # the buttons right-aligned on the left, what they do on the right
				var grid := GridContainer.new()
				grid.columns = 2
				grid.add_theme_constant_override("h_separation", 18)
				grid.add_theme_constant_override("v_separation", 8)
				grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				for row in line["table"]:
					var key := _rich(19, INK)
					key.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
					key.custom_minimum_size = Vector2(220, 0)
					key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					_rich_text(key, String(row[0]))
					var what := _text(19, Color("5a4a3a"))
					what.text = String(row[1])
					what.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
					what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					what.custom_minimum_size = Vector2(w - 260, 0)
					what.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					grid.add_child(key)
					grid.add_child(what)
				col.add_child(grid)
			var air := Control.new()
			air.custom_minimum_size = Vector2(0, 8)
			col.add_child(air)
			continue
		var s := String(line)
		if s.strip_edges() == "":
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(0, 22)
			col.add_child(gap)
			continue
		var cut := -1
		var sep_n := 0
		for sep in [": ", "："]:
			var k := s.find(sep)
			if k > 0 and k <= 90 and (cut < 0 or k < cut):
				cut = k
				sep_n = sep.length()
		if not it.get("heads", true):
			cut = -1
		if cut > 0:
			var head := _text(22, INK)
			head.text = s.left(cut)
			head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			head.custom_minimum_size = Vector2(w, 0)
			col.add_child(head)
			s = s.substr(cut + sep_n).strip_edges()
		var body := _rich(19 if cut > 0 else 21, Color("5a4a3a") if cut > 0 else INK)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(w, 0)
		_rich_text(body, s)
		col.add_child(body)
		var after := Control.new()                # (air between one and the next)
		after.custom_minimum_size = Vector2(0, 12)
		col.add_child(after)
	_scroll = sc
	col.sort_children.connect(_fit_reading_page.bind(sc, sc.custom_minimum_size.y), CONNECT_DEFERRED)
	var restore := [_scroll_y]
	bar.changed.connect(func():
		if restore[0] > 0.0 and bar.max_value - bar.page >= restore[0] - 1.0:
			bar.value = restore[0]
			restore[0] = 0.0)
	bar.value_changed.connect(func(v: float):
		if restore[0] == 0.0:
			_scroll_y = v)
	return sc

## the long text moved by `px` (down if more than 0)
func scroll_by(px: float) -> void:
	if _scroll != null and is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.scroll_vertical + px)
		_scroll_y = _scroll.scroll_vertical

## the line over or under a long page's rows: how many more there are that way (blank when none); a tap moves a row
func _more_row(way: int, more: int) -> Label:
	var l := _text(16, Color("7a6a58"))
	l.text = (("▲  " if way < 0 else "▼  ") + (Loc.t("m_more") % more)) if more > 0 else " "
	l.set_meta("menu_scroll", way)
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return l

## the slider at the side of a long page: its track the height of the rows, the thumb where the rows shown are
func _draw_slider() -> void:
	if _win_rows.is_empty() or _list.get_child_count() < 3:
		return
	var a := (_list.get_child(1) as Control).get_global_rect()
	var b := (_list.get_child(_list.get_child_count() - 2) as Control).get_global_rect()
	var x := _box.get_global_rect().end.x + 34.0 - global_position.x
	var y0 := a.position.y - global_position.y
	var y1 := b.end.y - global_position.y
	var track := Rect2(x, y0, 8.0, maxf(8.0, y1 - y0))
	draw_rect(track, Color(0.48, 0.42, 0.35, 0.35))
	var all := float(_win_rows[2])
	var th := track.size.y * float(_win_rows[1]) / all
	var ty := track.position.y + (track.size.y - th) * float(_win_rows[0]) / maxf(1.0, all - float(_win_rows[1]))
	draw_rect(Rect2(x - 2.0, ty, 12.0, th), Color("3f5fae"))


## The wall is painted round the box of text, and the box only takes its new size and place on the next frame:
## paint it again then, or the wall stays where the previous page had it until something else is pressed.
## the title and the line over it: painted on the wall, on plaques in the notebook
func _dress_heads() -> void:
	if _skin == "":
		_title.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_title.add_theme_font_override("font", paint_font())
		_title.add_theme_font_size_override("font_size", 66 if page == "lang_pick" else 52)
		_sub.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_sub.add_theme_font_override("normal_font", paint_font())
		_sub.add_theme_font_size_override("normal_font_size", 22)
		_sub.add_theme_color_override("default_color", MUTED)
	else:
		_title.add_theme_stylebox_override("normal", _plaque(Color("efe9da"), 3))
		_title.remove_theme_font_override("font")
		_title.add_theme_font_size_override("font_size", 46)
		_sub.add_theme_stylebox_override("normal", _plaque(Color("efe9da"), 2))
		_sub.remove_theme_font_override("normal_font")
		_sub.add_theme_font_size_override("normal_font_size", 20)
		_sub.add_theme_color_override("default_color", INK)

## an option painted on the wall: the brush letters, a little bigger (they are smaller than the plain ones), and room
## for the lean and the stroke
func _painted(l: Label, size: int) -> void:
	var small := size < 24                     # (the rows of the long pages: as they were, closer together)
	l.set_meta("dense", small)
	l.add_theme_font_override("font", dense_font() if small else paint_font())
	l.add_theme_font_size_override("font_size", size + 1 if small else int(round(size * 1.18)))
	var sb := StyleBoxEmpty.new()
	sb.content_margin_left = 14; sb.content_margin_right = 14; sb.content_margin_bottom = 0 if small else 4
	l.add_theme_stylebox_override("normal", sb)

## the option selected: on the wall añil, leaning and grown, the stroke under it (_draw); in the notebook, its plaque
func _mark(l: Label) -> void:
	if _skin != "":
		l.add_theme_stylebox_override("normal", _plaque(Color("f3e2b3"), 2))
		return
	l.set_meta("chosen", true)
	l.add_theme_color_override("font_color", ANIL)
	l.rotation = LEAN
	l.scale = Vector2(GROW, GROW)
	l.pivot_offset = l.size * 0.5
	l.resized.connect(func(): l.pivot_offset = l.size * 0.5)

## the chosen option on the wall, if there is one
func chosen() -> Label:
	for c in _list.find_children("*", "Label", true, false):
		if c.has_meta("chosen") and c.is_visible_in_tree():
			return c
	return null

## the empty wall at both sides of the words: where the lime has come away and the brick shows, a few small cracks,
## and Don Quijote and Sancho cut out of black sheet, standing on the skirting
func _draw_wear(r: Rect2, plinth_y: float) -> void:
	var b := _ink_rect()
	var lx0 := r.position.x + 18.0
	var lx1 := b.position.x - 24.0
	var rx0 := b.end.x + 24.0
	var rx1 := r.end.x - 18.0
	var left_w := lx1 - lx0
	var right_w := rx1 - rx0
	var buttons := Touch.on and not Touch._direct_menu(self) and plinth_y > size.y - Touch.BACK_CLEARANCE.y
	if left_w > 70.0:
		var lm := (lx0 + lx1) * 0.5
		_brick_patch(Vector2(lm - left_w * 0.08, r.position.y + (plinth_y - r.position.y) * 0.42), Vector2(minf(68.0, left_w * 0.36), 36.0), 3)
		_crack(Vector2(lx0 + left_w * 0.3, r.position.y + 26.0), PI * 0.5 + 0.25, 70.0, 11)
		if not (over_wall and buttons):
			_brick_patch(Vector2(lx0 + left_w * 0.72, plinth_y - 34.0), Vector2(minf(46.0, left_w * 0.24), 22.0), 8)
			_crack(Vector2(lx0 + left_w * 0.55, plinth_y), -PI * 0.5 - 0.2, 40.0, 5)
	if right_w > 70.0:
		_brick_patch(Vector2(rx0 + right_w * 0.62, r.position.y + 64.0), Vector2(minf(40.0, right_w * 0.22), 22.0), 14)
		_crack(Vector2(rx0 + right_w * 0.2, r.position.y + 30.0), PI * 0.5 - 0.3, 52.0, 21)
	var figures := _figure_rect(r, plinth_y, b, buttons)
	if figures.has_area():
		if _figs == null:
			_figs = load(FIGURES)
		draw_texture_rect(_figs, figures, false)

func _figure_rect(r: Rect2, plinth_y: float, ink: Rect2, buttons: bool) -> Rect2:
	const MAX_W := 300.0
	# quijote_sancho.svg has a 400 × 300 viewBox. The hooves end at y=290.
	const GROUND := 290.0 / 400.0
	var left := ink.end.x + 24.0
	var right := r.end.x - 18.0
	if over_wall and page == "lang_pick":
		# The selector's tap targets extend well past the painted word on its last row.
		left = ink.end.x - 80.0
		if Touch.on and right > size.x - Touch.MENU_CLEARANCES[2].x:
			# The gap between the last two languages leaves room above the plinth.
			left = size.x * 0.5 - 76.0
			right = size.x * 0.5 + 76.0
	if buttons:
		right = minf(right, size.x - Touch.BACK_CLEARANCE.x - 6.0)
		if over_wall:
			# Only rows at the height of the silhouettes take room away from them.
			var low := _ink_rect(plinth_y - MAX_W * GROUND - 8.0)
			left = low.end.x + 12.0
			var beside_pad := Touch.MENU_CLEARANCES[0].x + 6.0
			if right - left < MAX_W and low.position.x - 12.0 - beside_pad > right - left:
				left = beside_pad
				right = low.position.x - 12.0
	var width := minf(MAX_W, right - left - 6.0)
	if width < 104.0:
		return Rect2()
	return Rect2((left + right - width) * 0.5, plinth_y - width * GROUND, width, width * 0.75)

## where there are words (or the crest) on the wall: each line as wide as what it says, not as the column
func _ink_rect(from_y := -INF) -> Rect2:
	var out := Rect2()
	var parts: Array = [_crest, _sub, _title, _foot]
	parts.append_array(_list.get_children())
	for c in parts:
		if not (c is Control) or not (c as Control).is_visible_in_tree():
			continue
		var cr := Rect2((c as Control).global_position - global_position, (c as Control).size)
		if cr.end.y < from_y:
			continue
		var w: float = cr.size.x
		if c is RichTextLabel:
			w = float((c as RichTextLabel).get_content_width())
		elif c is BoxContainer or c is GridContainer:
			w = (c as Control).get_combined_minimum_size().x
		elif c is TextureRect:
			w = (c as Control).custom_minimum_size.x
		var one := Rect2(cr.get_center().x - w * 0.5, cr.position.y, w, cr.size.y)
		out = one if out.size == Vector2.ZERO else out.merge(one)
	if out.has_area():
		return out
	if from_y > -INF:
		return Rect2(size * 0.5, Vector2.ZERO)
	return Rect2(_box.global_position - global_position, _box.size)

## a patch where the lime has fallen off: the mortar showing, the bricks in their courses, the lime's broken edge
func _brick_patch(at: Vector2, size: Vector2, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var hole := PackedVector2Array()
	for i in range(16):
		var t := TAU * i / 16.0
		var k := rng.randf_range(0.7, 1.12)
		hole.append(at + Vector2(cos(t) * size.x * 0.5 * k, sin(t) * size.y * 0.5 * k))
	draw_colored_polygon(hole, Color("cbbca2"))
	var bw := 17.0
	var bh := 7.0
	var y := at.y - size.y * 0.6
	var row := 0
	while y < at.y + size.y * 0.6:
		var x := at.x - size.x * 0.6 - (bw * 0.5 if row % 2 == 1 else 0.0)
		while x < at.x + size.x * 0.6:
			var c := Vector2(x + bw * 0.5, y + bh * 0.5)
			if Geometry2D.is_point_in_polygon(c, hole):
				var tone: Color = [Color("b65e3b"), Color("a8533a"), Color("c26a45"), Color("9e4c34")][rng.randi() % 4]
				draw_rect(Rect2(x + 1.0, y + 1.0, bw - 2.0, bh - 2.0), tone)
			x += bw
		y += bh
		row += 1
	var edge := hole.duplicate()
	edge.append(hole[0])
	draw_polyline(edge, Color("d8d2c3"), 2.0, true)
	for i in range(5, 12):                           # (the shadow under the lime's lip, on the lower side)
		draw_line(hole[i], hole[i + 1], Color(0.45, 0.4, 0.34, 0.45), 1.5, true)

## a hairline crack: a crooked line from `from` that wanders about `heading`, thinning out, with a short branch
func _crack(from: Vector2, heading: float, length: float, seed_n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	var p := from
	var steps := 7
	var ink := Color(0.38, 0.34, 0.3, 0.7)
	for i in range(steps):
		var q := p + Vector2.from_angle(heading + rng.randf_range(-0.6, 0.6)) * (length / steps)
		draw_line(p, q, ink, lerpf(1.8, 0.7, float(i) / steps), true)
		if i == 2:
			var br := q
			for j in range(3):
				var bq := br + Vector2.from_angle(heading + 0.9 + rng.randf_range(-0.4, 0.4)) * (length / steps * 0.7)
				draw_line(br, bq, ink, lerpf(1.1, 0.5, j / 3.0), true)
				br = bq
		p = q

## the stroke of almagre under the chosen option: thick in the middle, thin at both ends, its top edge wavering, and as
## long as the word and a little more, leaning with it
func _draw_stroke() -> void:
	var l := chosen()
	if l == null or l.size.x < 4.0:
		return
	var r := Rect2(l.global_position - global_position, l.size)
	var c := r.get_center()
	var dense: bool = l.get_meta("dense", false)
	var w := (r.size.x - 20.0) * GROW * 1.06
	var y := r.size.y * 0.5 * GROW + (1.0 if dense else -9.0)     # (the close rows' letters hang below their box)
	draw_set_transform(c, LEAN, Vector2.ONE)
	draw_colored_polygon(brush_stroke(w, y, 0.6 if dense else 1.0), Color(ALMAGRE, 0.92))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func brush_stroke(w: float, y: float, k: float) -> PackedVector2Array:
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	var n := 24
	for i in range(n + 1):
		var t := float(i) / n
		var x := -w * 0.5 + w * t
		var th := (3.0 + 6.0 * sin(t * PI) + sin(t * 17.0) * 0.8) * k
		var mid := y + sin(t * 5.0 + 0.6) * 1.6 - t * 2.0
		top.append(Vector2(x, mid - th * 0.5))
		bot.append(Vector2(x + 2.0, mid + th * 0.5))
	bot.reverse()
	return top + bot

func _redraw_when_laid_out() -> void:
	if not is_inside_tree():
		return
	for i in range(2):
		await get_tree().process_frame
		queue_redraw()

## The Premium option (anuncios.gd; the user, 8 Dec 2026: "una nueva opción, quizás con brillo animado para que
## destaque sobre las demás"): its letters in gold, a band of light going over them every three seconds, and a little
## gold disc at its shoulder with the ads left today. The band is worked out where the letters are drawn (the
## shader's vertex: the label's own pixels), so it goes over the letters only, leaning and grown or not.
const GLEAM := "
shader_type canvas_item;
uniform float width = 300.0;
varying vec2 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float sweep = fract(TIME / 3.0) * 3.0 - 0.4;
	float x = (lp.x + lp.y * 0.35) / width;
	float band = smoothstep(0.16, 0.0, abs(x - sweep));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.96, 0.72), band * 0.9);
}
"
static var _gleam_sh: Shader
const GOLD := Color("b8860b")

func _gleam(l: Label, badge: String) -> void:
	if _gleam_sh == null:
		_gleam_sh = Shader.new()
		_gleam_sh.code = GLEAM
	var m := ShaderMaterial.new()
	m.shader = _gleam_sh
	l.material = m
	l.add_theme_color_override("font_color", GOLD)
	l.add_theme_color_override("font_outline_color", Color("fff1c2"))
	l.add_theme_constant_override("outline_size", 3)
	var fit := func() -> void: m.set_shader_parameter("width", maxf(60.0, l.size.x))
	l.resized.connect(fit)
	fit.call()
	if badge == "":
		return
	var disc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("e6b422")
	sb.border_color = Color("7a5a10")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 0; sb.content_margin_bottom = 1
	disc.add_theme_stylebox_override("panel", sb)
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n := _text(17, Color("412402"))
	n.text = badge
	disc.add_child(n)
	l.add_child(disc)
	var place := func() -> void: disc.position = Vector2(l.size.x - 10.0, -2.0)
	l.resized.connect(place)
	place.call()

## the page's containers laid out now, top down: a rebuild in this same frame (the pointer coming back after a finger
## changes the hints at the foot) leaves its new rows heaped at their row's corner until the end of the frame, and a
## click would be measured against that heap (it missed the right card of the Premium window)
func _settle() -> void:
	for c in find_children("*", "Container", true, false):
		if (c as Control).is_visible_in_tree():
			c.notification(Container.NOTIFICATION_SORT_CHILDREN)

## which card of the duo row is under `pos` (-1: none)
func _duo_at(pos: Vector2) -> int:
	return preferencias.duo_at(pos) if preferencias != null else -1

## A band of light sliding across the bar, and a faint sparkle: gold that catches the sun.
const SHINE := "
shader_type canvas_item;
void fragment() {
	float sweep = fract(TIME * 0.42) * 1.7 - 0.35;
	float x = UV.x + (UV.y - 0.5) * 0.12;
	float band = smoothstep(0.13, 0.0, abs(x - sweep));
	float sparkle = pow(0.5 + 0.5 * sin(UV.x * 46.0 + TIME * 5.0), 8.0) * (0.5 + 0.5 * sin(TIME * 2.3 + UV.x * 7.0));
	COLOR = vec4(1.0, 0.98, 0.82, band * 0.85 + sparkle * 0.22);
}
"
static var _shine: ShaderMaterial

## the colour of a trust meter: vermilion up to 24, dull orange to 49, dull yellow to 74, green to 99, gold at 100
static func meter_colour(level: float, gold := false) -> Color:
	var t := int(round(level * 100.0))
	if gold or t >= 100:
		return Color("f2c230")
	if t >= 75:
		return Color("5aa84f")
	if t >= 50:
		return Color("d6bd55")
	if t >= 25:
		return Color("d28a45")
	return Color("e34234")

func _meter_row(it: Dictionary) -> Control:
	var gold: bool = it.get("gold", false)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	var who := _text(17, Color("5a4a3a"))
	who.text = it["text"]
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	who.custom_minimum_size = Vector2(230, 0)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(260, 16)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.value = float(it["meter"])
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("e2d9c6")
	bg.border_color = Color("e6b422") if gold else INK
	bg.set_border_width_all(3 if gold else 2)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = meter_colour(float(it["meter"]), gold)
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	var num := _text(17, Color("b8860b") if gold else Color("5a4a3a"))
	num.text = it.get("value_text", "")
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	num.custom_minimum_size = Vector2(70, 0)
	row.add_child(who); row.add_child(bar); row.add_child(num)
	if gold:                                 # a hundred: it gleams
		if _shine == null:
			var sh := Shader.new()
			sh.code = SHINE
			_shine = ShaderMaterial.new()
			_shine.shader = sh
		bar.clip_contents = true
		var light := ColorRect.new()
		light.material = _shine
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		light.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bar.add_child(light)
		var glow := num.create_tween().set_loops()       # ...and so does the number
		glow.tween_property(num, "modulate", Color(1.45, 1.3, 0.75), 0.7).set_trans(Tween.TRANS_SINE)
		glow.tween_property(num, "modulate", Color.WHITE, 0.7).set_trans(Tween.TRANS_SINE)
	return row

func _progress_row(it: Dictionary) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(420, 18)
	bar.show_percentage = false
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = clampf(float(it["progress"]), 0.0, 1.0)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("e2d9c6")
	bg.border_color = INK
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = ANIL
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	var lab := _text(17, Color("5a4a3a"))
	lab.text = String(it.get("text", ""))
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(bar)
	box.add_child(lab)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	box.add_child(gap)
	_prog_bar = bar
	_prog_lab = lab
	return box

func set_progress(ratio: float, text: String) -> void:
	if _prog_bar != null and is_instance_valid(_prog_bar):
		_prog_bar.value = clampf(ratio, 0.0, 1.0)
	if _prog_lab != null and is_instance_valid(_prog_lab):
		_prog_lab.text = text

func _move(by: int) -> void:
	var n := _items.size()
	for step in range(n):
		sel = (sel + by + n) % n
		if not (_items[sel].get("plain", false) or _items[sel].has("meter") or _items[sel].has("progress")):
			break
	Sfx.beep(520.0, 0.04, 1, -18.0)
	rebuild()

## the row under a finger or the pointer. Big rows overlap (the list's separation is -8 for them): of the rows the point
## is in, the one whose middle is nearest -- not the first, which took a tap on the top of "Volver al menú principal"
## for "Salir del juego" above it
func _row_at(pos: Vector2) -> int:
	if page == "lang_pick":
		for row in _list.get_children():
			for cell in row.get_children():
				if cell.get_global_rect().has_point(pos):
					return cell.get_meta("menu_i")
		return -1
	if minigames != null:
		return minigames.row_at(pos)
	if preferencias != null:
		return preferencias.row_at(pos)
	if handset != null:
		return handset.answer_at(pos,sel)
	if _skin == "tablon" and board != null:
		return board.row_at(pos)
	if book != null:
		return book.row_at(pos, _items)
	var best := -1
	var best_d := INF
	for c in _list.get_children():
		if c is Control and c.has_meta("menu_i"):
			var r: Rect2 = (c as Control).get_global_rect().grow_individual(18.0, 2.0, 18.0, 2.0)
			if r.has_point(pos):
				var d := absf(pos.y - r.get_center().y)
				if d < best_d:
					best_d = d
					best = int(c.get_meta("menu_i"))
	return best

func _unhandled_input(e: InputEvent) -> void:
	if not visible or (book != null and book.loading):
		return
	if book != null and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		var target: int = book.touch_target(e,_items)
		if target == -1:
			return
		if target < 3 and target != book.selected:
			sel = target
			Sfx.beep(520.0, 0.04, 1, -18.0)
			book.show_slots(_items,sel)
		else:
			Sfx.beep(700.0, 0.06, 1, -16.0)
			_items[sel if target == book.CONTINUE else target]["do"].call()
		return
	if e is InputEventScreenTouch and e.pressed and (e.canceled or (Touch.on and Touch.blocks_tap(e.position))):
		return
	if libreta != null:
		if libreta.handle(e):
			get_viewport().set_input_as_handled()
		return
	if handset != null:
		if e.is_action_pressed("m_left",true) or e.is_action_pressed("m_right",true):
			_move(-1 if e.is_action_pressed("m_left",true) else 1)
			get_viewport().set_input_as_handled()
			return
		if e.is_action_pressed("interact") and not e.is_action_pressed("m_accept"):
			_items[sel]["do"].call()
			get_viewport().set_input_as_handled()
			return
	var tap_pos := Vector2(-1.0, -1.0)
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		var panel = minigames if minigames != null else preferencias
		if _skin == "tablon":
			panel = board
		if panel != null:
			get_viewport().set_input_as_handled()
			tap_pos = panel.touch_tap(e)
			if tap_pos.x < 0:
				return
	if capture != null:                           # waiting for a key to bind
		if e is InputEventKey and e.pressed and not e.echo:
			var cb: Callable = capture
			capture = null
			if e.physical_keycode != KEY_ESCAPE:
				cb.call(e.physical_keycode)
			rebuild()
			get_viewport().set_input_as_handled()
		elif e.is_action_pressed("m_back"):
			capture = null
			rebuild()
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			var hi := _row_at(e.position)
			if hi >= 0 and hi < _items.size() and _items[hi].has("duo"):
				var k := _duo_at(e.position)
				if k >= 0 and (k != int(_items[hi].get("pick", 0)) or hi != sel):
					sel = hi
					_items[hi]["pick_at"].call(k)
					Sfx.beep(520.0, 0.04, 1, -18.0)
					rebuild()
				return
			if hi >= 0 and hi != sel:
				sel = hi
				Sfx.beep(520.0, 0.04, 1, -18.0)
				rebuild()
		return
	if _scroll != null and is_instance_valid(_scroll):      # (a page with a long text: up and down move it, not the rows)
		var by := 0.0
		if e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			by = -70.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 70.0
		elif e.is_action_pressed("m_up", true):
			by = -60.0
		elif e.is_action_pressed("m_down", true):
			by = 60.0
		if by != 0.0:
			scroll_by(by)
			get_viewport().set_input_as_handled()
			return
	if not _win_rows.is_empty() and e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var delta := -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
		if preferencias != null:
			preferencias.scroll_rows(delta)
		else:
			_move(delta)
		get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		tap_pos = e.position
	elif e is InputEventScreenTouch and e.pressed:
		tap_pos = e.position
	if tap_pos.x >= 0.0 and not _win_rows.is_empty():
		if preferencias != null:
			var step: int = preferencias.scroll_at(tap_pos)
			if step != 0:
				preferencias.scroll_rows(step)
				get_viewport().set_input_as_handled()
				return
		for c in _list.get_children():
			if c is Control and c.has_meta("menu_scroll") and (c as Control).get_global_rect().grow_individual(60.0, 4.0, 60.0, 4.0).has_point(tap_pos):
				_move(int(c.get_meta("menu_scroll")))
				get_viewport().set_input_as_handled()
				return
	if tap_pos.x >= 0.0:
		if minigames != null and minigames.tap(tap_pos,e is InputEventMouseButton):
			get_viewport().set_input_as_handled()
			return
		if page == "pause" and board != null and board.on_flyer(tap_pos):
			next_flyer()
			get_viewport().set_input_as_handled()
			return
		_settle()
		var ci := _row_at(tap_pos)
		if ci >= 0 and ci < _items.size():
			sel = ci
			var it_c: Dictionary = _items[sel]
			if it_c.has("duo"):                    # (the card under the finger, then what it does)
				var k := _duo_at(tap_pos)
				if k < 0:
					return
				it_c["pick_at"].call(k)
			if it_c.has("do"):
				Sfx.beep(700.0, 0.06, 1, -16.0)
				it_c["do"].call()
				if visible and is_inside_tree():
					rebuild()
			elif it_c.has("left") and it_c.has("right"):
				if preferencias != null:
					preferencias.adjust_at(ci,tap_pos)
				else:
					var mid_x := get_global_rect().get_center().x
					(it_c["left"] if tap_pos.x < mid_x else it_c["right"]).call()
				Sfx.beep(600.0, 0.04, 1, -18.0)
				rebuild()
			elif it_c.has("right"):
				it_c["right"].call()
				Sfx.beep(600.0, 0.04, 1, -18.0)
				rebuild()
			if is_inside_tree():                  # (the main menu reloads the scene: this menu is out of it by now)
				get_viewport().set_input_as_handled()
			return
	var handled := true
	if page == "lang_pick" and (e.is_action_pressed("m_up", true) or e.is_action_pressed("m_down", true)):
		_language_move(0, -1 if e.is_action_pressed("m_up", true) else 1)
	elif page == "lang_pick" and (e.is_action_pressed("m_left", true) or e.is_action_pressed("m_right", true)):
		_language_move(-1 if e.is_action_pressed("m_left", true) else 1, 0)
	elif e.is_action_pressed("m_up", true):
		_move(-1)
	elif e.is_action_pressed("m_down", true):
		_move(1)
	elif e.is_action_pressed("m_left", true) or e.is_action_pressed("m_right", true):
		var it: Dictionary = _items[sel] if sel < _items.size() else {}
		var key := "left" if e.is_action_pressed("m_left", true) else "right"
		if page == "pause" and board != null:
			next_flyer(-1 if key == "left" else 1)
		elif it.has(key):
			it[key].call()
			Sfx.beep(600.0, 0.04, 1, -18.0)
			rebuild()
	elif e.is_action_pressed("m_accept"):
		var it2: Dictionary = _items[sel] if sel < _items.size() else {}
		if it2.has("do"):
			Sfx.beep(700.0, 0.06, 1, -16.0)
			it2["do"].call()
			if visible and is_inside_tree():
				rebuild()
		elif it2.has("right"):
			it2["right"].call()
			rebuild()
	elif e.is_action_pressed("m_back"):
		if _back is String:
			open(_back)
		elif _back is Callable:
			_back.call()
	else:
		handled = false
	if handled and is_inside_tree():
		get_viewport().set_input_as_handled()

func _draw() -> void:
	if not visible or book != null:
		return
	if preferencias != null:
		_draw_wall(preferencias.get_transform() * preferencias.wall,true)
		return
	if minigames != null:
		_draw_wall(minigames.get_transform() * minigames.WALL,true)
		return
	if handset != null:
		return
	if _skin == "tablon" and board != null:
		_draw_wall(board.get_transform() * board.WALL,true)
		return
	if _skin in ["libreta","notebook"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color("351b0c"))
		return
	if over_wall:
		var k := minf(size.x / 1400.0, size.y / 720.0)
		_draw_wear(Rect2(Vector2.ZERO, size), size.y - 62.0 * k)
	else:
		var side := maxf(70.0, (WALL_W - _box.size.x) * 0.5)
		var r := Rect2(_box.global_position - global_position, _box.size).grow_individual(side, 38, side, WALL_FOOT)
		_draw_wall(r)
	_draw_stroke()
	_draw_slider()

func _draw_wall(r: Rect2, pause_wall := false) -> void:
	draw_rect(Rect2(r.position + Vector2(10, 14), r.size), Color(0, 0, 0, 0.28))
	# an uneven top edge, like a wall built by eye
	var top := PackedVector2Array()
	var steps := 40
	for i in range(steps + 1):
		var x := r.position.x + r.size.x * i / steps
		top.append(Vector2(x, r.position.y + sin(i * 0.55) * 7.0 + sin(i * 0.17 + 1.0) * 9.0))
	var wall := top.duplicate()
	wall.append(r.position + r.size)
	wall.append(Vector2(r.position.x, r.position.y + r.size.y))
	draw_colored_polygon(wall, LIME)
	# the skirting: añil blue, as on every whitewashed wall in La Mancha, a little uneven along the top and scuffed
	var plinth := Rect2(r.position.x, r.position.y + r.size.y - PLINTH, r.size.x, PLINTH)
	var skirt := PackedVector2Array()                 # painted by hand: the top line wanders a little
	for i in range(steps + 1):
		skirt.append(Vector2(plinth.position.x + plinth.size.x * i / steps, plinth.position.y + sin(i * 0.9) * 1.8 + sin(i * 0.31 + 2.0) * 1.6))
	skirt.append(plinth.position + plinth.size)
	skirt.append(Vector2(plinth.position.x, plinth.position.y + plinth.size.y))
	draw_colored_polygon(skirt, Color("3f5fae"))
	draw_rect(Rect2(plinth.position.x, plinth.position.y + plinth.size.y - 14.0, plinth.size.x, 14.0), Color("36529a"))      # darker where the mop reaches
	for k in range(9):                                # scuffs: the lime shows through
		var sx := plinth.position.x + plinth.size.x * fposmod(k * 0.371 + 0.08, 1.0)
		var sy := plinth.position.y + 12.0 + fposmod(k * 23.0, PLINTH - 34.0)
		draw_rect(Rect2(sx, sy, 10.0 + fposmod(k * 7.0, 16.0), 3.0), Color(0.93, 0.92, 0.88, 0.5))
	# stones showing through
	var clear_width := r.size.x * 0.42 if pause_wall else _box.size.x * 0.5 + 40.0
	for s in _stones:
		var p := Vector2(r.position.x + 24 + s[0] * (r.size.x - 48), r.position.y + 34 + s[1] * (r.size.y - PLINTH - 72.0))
		if absf(p.x - r.get_center().x) < clear_width and p.y > r.position.y + 20:
			continue                             # keep the lettering clear
		draw_set_transform(p, 0.0, Vector2(s[3], 1.0))
		draw_circle(Vector2.ZERO, s[2], Color("8a6f58"))
		draw_circle(Vector2(-1.5, -1.5), s[2] * 0.6, Color("a58a70"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if pause_wall:
		var s := r.size.x / WALL_W
		for spot in [Vector2(45,228),Vector2(940,106),Vector2(935,390)]:
			_brick_patch(r.position + spot*s, Vector2(53,29)*s, int(spot.x))
		_crack(r.position + Vector2(80,19)*s, PI*0.6, 62*s, 11)
		_crack(r.position + Vector2(812,12)*s, PI*0.44, 32*s, 21)
		if _figs == null:
			_figs = load(FIGURES)
		var fig_size := Vector2(90,67.5)*s
		var left := r.position.x
		if page in ["settings","minijuegos"]:
			var right := r.end.x-94*s
			var w := minf((165 if page=="minijuegos" else 216)*s,right-r.get_center().x-145*s)
			if w >= 100*s:
				left = right-w
				fig_size = Vector2(w,w*0.75)
		draw_texture_rect(_figs, Rect2(Vector2(left,plinth.position.y-fig_size.y), fig_size),false)
	else:
		_draw_wear(r, plinth.position.y)
	# the row of clay tiles along the top
	for i in range(top.size() - 1):
		var a := top[i]
		var b := top[i + 1]
		draw_line(a + Vector2(0, 4), b + Vector2(0, 4), Color("7d3f24"), 12.0)
	for i in range(top.size()):
		var c := top[i]
		draw_circle(c, 11.0, Color("b9552f") if i % 2 == 0 else Color("cf6a3f"))
		draw_arc(c, 11.0, PI, TAU, 10, Color("7d3f24"), 2.0)
	draw_polyline(PackedVector2Array([wall[wall.size() - 2], wall[wall.size() - 1], top[0]]), Color("c9c2b2"), 2.0)
	draw_line(top[top.size() - 1], wall[wall.size() - 2], Color("c9c2b2"), 2.0)
