extends Control
## Shared scroll position, selection and hit testing for the two open books.
const News = preload("res://scripts/novedades.gd")
const SIZE := Vector2(1440,810)
const INK := Color("193e70")
const RED := Color("a83221")
const BROWN := Color("674330")
const GREEN := Color("355e3f")
const CREAM := Color("fff3d4")
var serif := SystemFont.new()
var heavy := FontVariation.new()
var pen: Font
var foot: RichTextLabel
var menu
var news
var pins := News.Pins.new()
var sections: Array
var labels: Array
var tab := 0
var rows: Array
var cursor := 0
var selected := {}
var jump := 0
var list_rect := Rect2(125,229,541,378)
var track_rect := Rect2(665,229,12,378)
var row_height := 63.0
var strip := Control.new()
var offsets := {}
var scroll_y := 0.0
var maximum := 0.0
var drag_from := 0.0
var dragging := false
var moved := false
const TOUCH_CLOSE := Vector2(1374,51)
const CLOSE_HIT := Rect2(TOUCH_CLOSE - Vector2(50,50),Vector2(100,100))
var on_tape := false
var finger := -1
var start := Vector2.ZERO
const PAPER := Color("fffcef")
const CAL := Color("f8f5ec")
const RULE := Color("dbcdb6")
const NOTE := Color("294a83")
const LABEL := Color("88513e")
const TEXT := Color("2a221c")
const BLUE := Color("3f5fae")
var sans: Font = ThemeDB.fallback_font

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	heavy.base_font = serif
	heavy.variation_embolden = 0.72
	pen = menu.paint_font()
	var mask := Control.new()
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.position = list_rect.position
	mask.size = list_rect.size
	mask.clip_contents = true
	add_child(mask)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(strip)
	strip.size = list_rect.size
	strip.draw.connect(_draw_rows)
	foot = menu._rich(20,CREAM)
	foot.size = Vector2(1390,45)
	foot.position.x = 25
	foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(foot)
	menu.resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	_layout()

func _layout() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	size = SIZE
	var area: Vector2 = menu.size
	scale = Vector2.ONE * minf(area.x / SIZE.x,area.y / SIZE.y)
	position = (area-SIZE*scale)*0.5
	foot.position.y = (menu.size.y-position.y)/scale.y-51
	foot.visible = not Touch.on
	queue_redraw()

func _restore(page: Dictionary) -> void:
	news = page.get("news")
	maximum = maxf(0,rows.size()*row_height-list_rect.size.y)
	menu._rich_text(foot,page.foot)
	foot.visible = not Touch.on
	var restore: float = offsets.get(tab,-1.0)
	_select(mini(selected.get(tab,jump),rows.size()-1))
	if restore >= 0:
		_scroll(restore)
	if news != null and not news.pending.is_empty():
		pins.pulse(self, strip)

func _select(i: int) -> void:
	cursor = posmod(i,rows.size())
	selected[tab] = cursor
	if news != null:
		news.read(sections[tab], rows[cursor])
	_scroll(clampf(scroll_y,(cursor+1)*row_height-list_rect.size.y,cursor*row_height))

func _turn(n: int) -> void:
	menu.open(sections[posmod(n,sections.size())])

func _scroll(to: float) -> void:
	scroll_y = clampf(to,0,maximum)
	offsets[tab] = scroll_y
	strip.queue_redraw()
	queue_redraw()

func _thumb_height() -> float:
	return maxf(46,track_rect.size.y*list_rect.size.y/(maximum+list_rect.size.y))

func _drag(pos: Vector2) -> void:
	var delta := pos-start
	moved = moved or delta.length() >= 24
	if on_tape:
		_scroll(drag_from+delta.y*maximum/(track_rect.size.y-_thumb_height()))
	elif list_rect.has_point(start) and (dragging or (absf(delta.y)>12 and absf(delta.y)>absf(delta.x))):
		dragging = true
		_scroll(drag_from-delta.y)

func _begin(pos: Vector2) -> void:
	start = pos
	dragging = false
	moved = false
	on_tape = maximum > 0 and track_rect.grow(10).has_point(pos)
	if on_tape:
		var h := _thumb_height()
		var top := track_rect.position.y+(track_rect.size.y-h)*scroll_y/maximum
		if pos.y < top or pos.y > top+h:
			_scroll((pos.y-track_rect.position.y-h/2)*maximum/(track_rect.size.y-h))
	drag_from = scroll_y

func _action() -> void:
	if rows[cursor].has("do"):
		rows[cursor]["do"].call()

func _tap(p: Vector2) -> void:
	if list_rect.has_point(p):
		var i := floori((p.y-list_rect.position.y+scroll_y)/row_height)
		if i < rows.size():
			_select(i)

func handle(e: InputEvent) -> bool:
	if e is InputEventScreenDrag and e.index == finger:
		_drag(get_global_transform().affine_inverse()*e.position)
	elif e is InputEventScreenTouch:
		var pos: Vector2 = get_global_transform().affine_inverse()*e.position
		if e.pressed and not e.canceled and finger == -1:
			_begin(pos)
			finger = e.index
		elif (not e.pressed or e.canceled) and finger == e.index:
			finger = -1
			if not e.canceled:
				var delta := pos-start
				_drag(pos)
				if not dragging and not on_tape:
					if not moved:
						_tap(start)
					elif absf(delta.x) > maxf(70,1.35*absf(delta.y)):
						_turn(tab-signi(roundi(delta.x)))
	elif e is InputEventMouseMotion and finger == -2:
		_drag(get_global_transform().affine_inverse()*e.position)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION:
		var pos: Vector2 = get_global_transform().affine_inverse()*e.position
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				if maximum > 0 and track_rect.grow(10).has_point(pos):
					finger = -2
					_begin(pos)
				else:
					_tap(pos)
			elif finger == -2:
				finger = -1
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_scroll(scroll_y+(-row_height if e.button_index == MOUSE_BUTTON_WHEEL_UP else row_height)*e.factor)
	elif e.is_action_pressed("m_back"):
		menu.open("pause")
	elif e.is_action_pressed("m_accept"):
		_action()
	elif e.is_action_pressed("m_left",true) or e.is_action_pressed("m_right",true):
		_turn(tab+(-1 if e.is_action_pressed("m_left",true) else 1))
	elif e.is_action_pressed("m_up",true) or e.is_action_pressed("m_down",true):
		_select(cursor+(-1 if e.is_action_pressed("m_up",true) else 1))
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8:
				if e.keycode-KEY_1 >= sections.size():
					return false
				_turn(e.keycode-KEY_1)
			KEY_PAGEUP: _select(maxi(cursor-6,0))
			KEY_PAGEDOWN: _select(mini(cursor+6,rows.size()-1))
			KEY_END: _select(rows.size()-1)
			KEY_HOME: _select(jump)
			_: return false
	else:
		return false
	return true

func _text(value: String, r: Rect2, px: int, ink: Color, font: Font, left := false, wrap := false, canvas: Control = null) -> void:
	if canvas == null:
		canvas = self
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
		var origin := r.position + Vector2(0,(r.size.y-measure.y)*0.5+font.get_ascent(px))
		canvas.draw_multiline_string(font,origin,value,align,r.size.x,px,-1,ink,flags)
		return
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > r.size.x:
		px = maxi(12,floori(px*r.size.x/w))
	canvas.draw_string(font, Vector2(r.position.x,r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5),value,align,r.size.x,px,ink)

func _rounded(box: Rect2, tint: Color, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(radius)
	draw_style_box(style,box)

func _close_hit(p: Vector2, desktop: Vector2) -> bool:
	return CLOSE_HIT.has_point(p) if Touch.on else p.distance_to(desktop) < 42

func _draw_close(desktop: Vector2, ink: Color) -> void:
	if Touch.on:
		menu.draw_touch_close(self,TOUCH_CLOSE)
	else:
		for side in [-1,1]:
			var d := Vector2(11,side*11)
			draw_line(desktop-d,desktop+d,ink,3,true)

func _draw_book_base() -> void:
	# Continue the lime and the blue baseboard out to the viewport on wide phones.
	var bounds := get_transform().affine_inverse()*Rect2(Vector2.ZERO,menu.size)
	draw_rect(bounds,CAL)
	var base := bounds.end.y-55
	draw_rect(Rect2(bounds.position.x,base,bounds.size.x,56),BLUE)

func _ribbon() -> void:
	if maximum>0:
		var h := _thumb_height()
		var top := track_rect.position.y+(track_rect.size.y-h)*scroll_y/maximum
		_rounded(Rect2(track_rect.get_center().x-3,track_rect.position.y,6,track_rect.size.y),RULE,3)
		_rounded(Rect2(track_rect.get_center().x-4,top,8,h),BLUE,4)

func _tab_dot(k: int, at: Vector2) -> void:
	if news != null and news.pending.has(sections[k]):
		pins.dot(self, at)

func _row_dot(i: int, at: Vector2) -> void:
	if news != null and news.has_row(sections[tab], rows[i]):
		pins.dot(strip, at, 7.0)

func _draw_rows() -> void:
	strip.draw_set_transform(-list_rect.position-Vector2(0,scroll_y))
	var first := floori(scroll_y/row_height)
	for i in range(first,mini(first+7,rows.size())):
		_row(i)

func _row(_i: int) -> void:
	pass
