extends Control
## Settings use the menu's whitewashed wall and painted selection.
## Premium keeps its own noticeboard and card layout.
const WALL := Rect2(140,72,1000,605)
const VOLUME_X := 652.0
const STEP := 19.5
const SIZE := Vector2(1280,720)
const RED := Color("a83123")
const BLUE := Color("203e61")
const INK := Color("39291b")
const CREAM := Color("fff3d4")
const RULE := Color("cbae79")
const UP := Rect2(994,164,54,49)
const DOWN := Rect2(994,546,54,49)
const PAGE_ROWS := 8
const NO_TAP := Vector2(-1,-1)
var finger := -1
var touch_start := Vector2.ZERO
var start_top := 0
var moved := false
var volume_row := -1
var preview := 0

var menu
var cork: Texture2D
var art: Texture2D
var photo: Texture2D
var figures: Texture2D
var heading := Rect2()
var serif := SystemFont.new()
var heavy := FontVariation.new()
var pen: Font
var foot: RichTextLabel
var sub: RichTextLabel
var rows := {}
var cards: Array[PanelContainer] = []
var bounds: Rect2

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	heavy.base_font = serif
	heavy.variation_embolden = 0.72
	pen = menu.paint_font()
	foot = menu._rich(19,CREAM)
	foot.size = Vector2(1100,43)
	foot.position = Vector2(90,672)
	foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(foot)
	sub = menu._rich(20,INK)
	sub.size = Vector2(840,45)
	sub.position = Vector2(220,110)
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(sub)
	menu.resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	_layout()

func _layout() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	size = SIZE
	var area: Vector2 = menu.size
	scale = Vector2.ONE * maxf(0.001,minf(area.x/SIZE.x,area.y/SIZE.y))
	position = (area-SIZE*scale)*0.5
	bounds = Rect2(-position/scale,menu.size/scale)
	menu.queue_redraw()
	queue_redraw()

func display(data: Dictionary) -> void:
	_layout()
	foot.position.y = 672 if menu.page == "premium" else 622
	sub.position.y = 110 if menu.page == "premium" else 147
	menu._rich_text(foot,data.get("foot",""))
	foot.visible = not Touch.on and not foot.text.is_empty()
	var subtitle := String(data.get("sub",""))
	if Touch.on and menu.page == "controls":
		subtitle = Loc.t("k_touch")
	menu._rich_text(sub,subtitle)
	sub.visible = not sub.text.is_empty()
	rows.clear()
	for card in cards:
		card.free()
	cards.clear()
	var total: int = menu._items.size()
	if menu.page == "premium":
		if cork == null:
			cork = load("res://assets/tablon/corcho.png")
			art = load("res://assets/tablon/papel.png")
			photo = load("res://assets/diario/plaza.png")
			figures = load("res://assets/menu/quijote_sancho.svg")
	if total > 0 and menu._items[0].has("duo"):
		_duo(menu._items[0])
		# Privacy is available only when the consent SDK offers it.
		for i in range(1,total):
			rows[i] = Rect2(332,641-(total-i)*54,616,52)
	else:
		# Keep room for readable labels and finger-sized controls on long pages.
		var top := 190.0 if sub.visible else 166.0
		var first := 0
		var count := total
		var width := 728.0
		if total > PAGE_ROWS:
			menu._win = PAGE_ROWS
			# Hovering a visible row must not shift another row under the click.
			var last_selectable := total-2 if menu._items.back().get("plain",false) else total-1
			first = clampi(clampi(menu._top,menu.sel-PAGE_ROWS+1,menu.sel),0,total-PAGE_ROWS)
			if menu.sel == last_selectable:
				first = total-PAGE_ROWS
			menu._top = first
			menu._win_rows = [first,PAGE_ROWS,total]
			count = PAGE_ROWS
			width = 708.0
		var root: bool = menu.page == "settings"
		var sound: bool = menu.page == "sound"
		var h := minf(82.0 if sound else 64.0,(594.0-top)/maxi(1,count))
		var gap := 23.0 if root else (13.0 if sound else 0.0)
		top += (594.0-top-count*h-gap)*0.5
		heading = Rect2(264,top-(104 if root else 73),752,65)
		if sub.visible:
			heading.position.y = 90
		for i in count:
			var y := top+i*h+(gap if i == count-1 else 0.0)
			rows[first+i] = Rect2(458,y,364,h) if root else Rect2(276,y,width,h)
	queue_redraw()

func row_at(pos: Vector2) -> int:
	if duo_at(pos) >= 0:
		return 0
	var point := get_global_transform().affine_inverse()*pos
	for i in rows:
		if rows[i].has_point(point) and not menu._items[i].get("plain",false):
			return i
	return -1

func duo_at(pos: Vector2) -> int:
	for card in cards:
		if card.get_global_rect().has_point(pos):
			return int(card.get_meta("duo_k"))
	return -1

func scroll_rows(delta: int) -> void:
	var start := clampi(menu._top+delta,0,menu._items.size()-PAGE_ROWS)
	if start == menu._top:
		return
	menu._top = start
	# Keep the focus on the same visible line while the list moves.
	var last: int = menu._items.size()-1
	if menu._items[last].get("plain",false):
		last -= 1
	menu.sel = clampi(menu.sel+delta,start,mini(start+PAGE_ROWS-1,last))
	menu.rebuild()

func scroll_at(pos: Vector2) -> int:
	var point := get_global_transform().affine_inverse()*pos
	if UP.has_point(point):
		return -1
	if DOWN.has_point(point):
		return 1
	return 0

func _text(value: String, r: Rect2, px: int, ink: Color, font: Font, left := false, canvas: Control = self) -> void:
	if value.is_empty():
		return
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var align := HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > r.size.x:
		px = maxi(12,floori(px*r.size.x/w))
	var base := r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5
	canvas.draw_string(font,Vector2(r.position.x,base),value,align,r.size.x,px,ink)

func _duo(item: Dictionary) -> void:
	var pair: Array = item.duo
	for i in pair.size():
		var c: Dictionary = pair[i]
		var active: bool = menu.sel == 0 and item.pick == i
		var card := PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.set_meta("duo_k",i)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("fffaf0")
		style.border_color = RED if active else (Color("ae7318") if c.get("gold",false) else BLUE)
		style.set_border_width_all(5 if active else 2)
		style.set_corner_radius_all(7)
		style.shadow_color = Color("4a1f0955")
		style.shadow_offset = Vector2(3,5)
		style.shadow_size = 4
		card.add_theme_stylebox_override("panel",style)
		card.position = Vector2(208+i*444 if pair.size()>1 else 338,162)
		card.size = Vector2(420 if pair.size()>1 else 604,359)
		card.draw.connect(_draw_card.bind(card,c,active))
		add_child(card)
		cards.append(card)

func _draw_card(card: PanelContainer, c: Dictionary, active: bool) -> void:
	var w := card.size.x
	var ink := Color("845110") if c.get("gold",false) else BLUE
	var extra := 20 if c.lines.size()>5 else 0
	var picture := Rect2(10,10,w-20,123-extra)
	card.draw_rect(picture,c.bg)
	var pic: Texture2D = c.get("tex")
	if pic != null:
		var ts := pic.get_size()
		var dim := ts*minf((w-32)/ts.x,(picture.size.y-10.0)/ts.y)
		card.draw_texture_rect(pic,Rect2(picture.get_center()-dim*0.5,dim),false)
	_text(c.title,Rect2(14,132-extra,w-28,52),32,ink,pen,false,card)
	var line_h := (102.0+extra)/maxi(3,c.lines.size())
	for i in c.lines.size():
		_text(c.lines[i],Rect2(17,184-extra+i*line_h,w-34,line_h),20,INK,serif,false,card)
	if c.has("pips"):
		for i in c.pips.size():
			var at := Vector2(w*0.5+(i-(c.pips.size()-1)*0.5)*29.0,235)
			card.draw_circle(at,10,Color("946c1a"))
			card.draw_circle(at,8,Color("f3bb28") if c.pips[i] else Color("ded7c7"))
		_text(c.pips_text,Rect2(16,250,w-32,32),19,INK,serif,false,card)
	var off: bool = c.get("off",false)
	var btn := Rect2(16,292,w-32,51)
	card.draw_rect(btn,Color("dbd3c4") if off else (RED if active else ink))
	_text(c.btn,btn.grow(-6),23,INK if off else CREAM,heavy,false,card)

func _premium_background() -> void:
	# The blank cork below the board's letter. Repeat at its native density;
	# cropping a single 16:9 board would cut off the controls on wider screens.
	draw_rect(bounds,Color("81451f"))
	var tile := Rect2(1100,484,270,240)
	var flip_x := false
	for x in range(floori(bounds.position.x),ceili(bounds.end.x),270):
		var flip_y := false
		for y in range(floori(bounds.position.y),ceili(bounds.end.y),240):
			var at := Vector2(x+270 if flip_x else x,y+240 if flip_y else y)
			draw_set_transform(at,0,Vector2(-1 if flip_x else 1,-1 if flip_y else 1))
			draw_texture_rect_region(cork,Rect2(Vector2.ZERO,tile.size),tile)
			flip_y = not flip_y
		flip_x = not flip_x
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(bounds,Color("39170335"))
	# Two scraps from the town noticeboard underneath the pinned sheet.
	draw_set_transform(Vector2(14,123),-0.15)
	draw_texture_rect_region(art,Rect2(0,0,290,266),Rect2(0,0,296,260))
	var width := 96.0
	var height := width*figures.get_height()/figures.get_width()
	draw_texture_rect(figures,Rect2(25,149-height,width,height),false,INK)
	draw_set_transform(Vector2(990,57),0.17)
	draw_texture_rect_region(art,Rect2(0,0,302,230),Rect2(0,1050,311,245))
	draw_texture_rect(photo,Rect2(24,43,254,131),false)
	draw_rect(Rect2(87,25,136,35),Color("ebcc82a6"))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_texture_rect_region(cork,Rect2(bounds.position.x,667,bounds.size.x,53),Rect2(66,736,1290,57))
	# Preserve the bottom margin of the stationery at its original height so
	# even the last selection and its back arrow stay inside the double rule.
	draw_texture_rect_region(art,Rect2(158,9,964,584),Rect2(320,1048,648,217))
	draw_texture_rect_region(art,Rect2(158,593,964,76),Rect2(320,1265,648,73))
	draw_texture_rect_region(cork,Rect2(337,24,606,86),Rect2(753,61,594,84))
	_text(menu._title.text,Rect2(388,28,504,77),39,CREAM,heavy)

func _premium_row(i: int,r: Rect2) -> void:
	var item: Dictionary = menu._items[i]
	var active: bool = menu.sel == i
	var back: bool = item.text == Loc.t("m_back")
	var ink := CREAM if active else (RED if back else BLUE)
	var h := r.size.y
	var w := r.size.x
	if active:
		var start := r.position
		draw_colored_polygon(PackedVector2Array([start+Vector2(-5,4),start+Vector2(w*0.25,2),start+Vector2(w+4,3),
			start+Vector2(w-2,12),start+Vector2(w+5,h-3),start+Vector2(w*0.68,h-2),start+Vector2(-4,h-4),start+Vector2(1,h-12)]),RED)
	elif i+1 < menu._items.size():
		draw_line(Vector2(r.position.x,r.end.y),r.end,RULE,1,true)
	_text(item.text,r.grow_individual(-62,0,-62,0),28,ink,heavy)
	if back:
		draw_set_transform(Vector2(r.position.x+43,r.get_center().y))
		draw_polyline(PackedVector2Array([Vector2(-5,-13),Vector2(-20,0),Vector2(-5,13)]),ink,4,true)
		draw_line(Vector2(-20,0),Vector2(20,0),ink,4,true)
		draw_set_transform_matrix(Transform2D.IDENTITY)

func _arrow(p: Vector2, d: Vector2, color: Color) -> void:
	var side := d.orthogonal()*11
	draw_colored_polygon(PackedVector2Array([p+d*11,p-d*9+side,p-d*9-side]),color)

func _left_arrow() -> float:
	return 611.0 if menu.page == "sound" else 656.0

func close_at() -> Vector2:
	return Vector2(1109,55) if menu.page == "premium" else Vector2(1130,85)

func _level(x: float) -> int:
	return clampi(roundi((x-VOLUME_X)/STEP+0.5),0,10)

# Hold actions until release. A swipe through rows must never change a setting.
func touch_tap(e: InputEvent) -> Vector2:
	var point: Vector2 = get_global_transform().affine_inverse()*e.position
	if e is InputEventScreenTouch and e.pressed and not e.canceled and finger == -1:
		finger = e.index
		touch_start = point
		start_top = menu._top
		moved = false
		volume_row = -1
		var i := row_at(e.position)
		if i >= 0 and menu._items[i].has("volume") and point.x >= VOLUME_X-4 and point.x <= VOLUME_X+STEP*10:
			volume_row = i
			preview = _level(point.x)
			queue_redraw()
		return NO_TAP
	if e.index != finger:
		return NO_TAP
	if e is InputEventScreenTouch and e.canceled:
		finger = -1
		volume_row = -1
		queue_redraw()
		return NO_TAP
	var delta := point-touch_start
	moved = moved or delta.length() > 19
	if volume_row >= 0:
		if absf(delta.y) > rows[volume_row].size.y*0.55:
			volume_row = -1
		else:
			preview = _level(point.x)
		queue_redraw()
	elif moved and not menu._win_rows.is_empty() and menu.capture == null and WALL.has_point(touch_start):
		var height: float = rows[menu._top].size.y
		var dest := clampi(start_top-roundi(delta.y/height),0,menu._items.size()-PAGE_ROWS)
		if dest != menu._top:
			scroll_rows(dest-menu._top)
	if e is InputEventScreenDrag:
		return NO_TAP
	finger = -1
	if volume_row >= 0:
		var key: String = menu._items[volume_row].volume
		menu.sel = volume_row
		volume_row = -1
		Settings.step(key,preview-int(Settings.data[key]),11)
		menu.rebuild()
		return NO_TAP
	if moved:
		return NO_TAP
	if touch_start.distance_to(close_at()) <= 50 and point.distance_to(close_at()) <= 50:
		if menu.capture != null:
			menu.capture = null
			menu.rebuild()
		else:
			menu.open(menu._back)
		return NO_TAP
	var pos := get_global_transform()*touch_start
	var index := row_at(pos)
	if index != row_at(e.position) or duo_at(pos) != duo_at(e.position):
		return NO_TAP
	if index >= 0 and menu._items[index].has("left") and not menu._items[index].has("duo") and touch_start.x < _left_arrow()-38:
		menu.sel = index
		queue_redraw()
		return NO_TAP
	return pos

func adjust_at(i: int, pos: Vector2) -> void:
	var item: Dictionary = menu._items[i]
	var x := (get_global_transform().affine_inverse()*pos).x
	if item.has("volume") and x >= VOLUME_X-4 and x <= VOLUME_X+STEP*10:
		var level := _level(x)
		Settings.step(item.volume,level-int(Settings.data[item.volume]),11)
		return
	var mid: float = (_left_arrow()+rows[i].end.x-24)*0.5
	(item.left if x < mid else item.right).call()

func _volume(y: float, level: int) -> void:
	for k in 10:
		var x := VOLUME_X+STEP*k
		var h: float = [12.0,15.0,13.5][k%3]
		var pts := PackedVector2Array([Vector2(x+3,y-h),Vector2(x+17,y-h+1),Vector2(x+12,y+h),Vector2(x-1,y+h-1)])
		draw_colored_polygon(pts,menu.ANIL if k < level else Color("d9d4c7"))

func _paint_label(label: String, rect: Rect2, px: int, active: bool, left: bool) -> void:
	var font: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk != null else pen
	if active:
		px = roundi(px*menu.GROW)
	while px>12 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>rect.size.x:
		px -= 1
	var w := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var centre := rect.get_center()
	if left:
		centre.x = rect.position.x+w*0.5
	draw_set_transform(centre,menu.LEAN if active else 0.0)
	if active:
		var y := minf(rect.size.y*0.47,px*0.67)
		draw_colored_polygon(menu.brush_stroke(w+minf(24,w*0.15),y,px/57.0),menu.ALMAGRE)
	_text(label,Rect2(-rect.size/2,rect.size),px,menu.ANIL if active else menu.INK,font)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _row(i: int, r: Rect2) -> void:
	var item: Dictionary = menu._items[i]
	var active: bool = menu.sel == i
	var y := r.get_center().y
	var h := r.size.y
	var w := r.size.x
	if item.get("plain",false):
		var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
		var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var px := 16
		while px > 12 and font.get_multiline_string_size(item.text,HORIZONTAL_ALIGNMENT_CENTER,w,px,-1,flags).y > h:
			px -= 1
		draw_multiline_string(font,r.position+Vector2(0,font.get_ascent(px)),item.text,HORIZONTAL_ALIGNMENT_CENTER,w,px,-1,menu.INK,flags)
		return
	if not item.has("value"):
		var px := 37 if menu.page=="settings" and item.text!=Loc.t("m_back") else 30
		_paint_label(item.text,r,px,active,false)
		return
	var ax := _left_arrow()
	var bx := r.end.x-24
	var px := 26 if h < 56 else 30
	_paint_label(item.text,Rect2(r.position.x+16,r.position.y,ax-r.position.x-51,h),px,active,true)
	var value := "…" if menu.capture != null and active else String(item.value)
	var value_box := Rect2(ax+27,r.position.y,bx-ax-54,h)
	if item.has("volume"):
		if volume_row == i:
			value = "%d / 10" % preview
		_volume(y,preview if volume_row == i else int(Settings.data[item.volume]))
		value_box = Rect2(851,r.position.y,bx-878,h)
	_text(value,value_box,22 if h<56 else 24,menu.ANIL,ThemeDB.fallback_font)
	if item.has("left"):
		var ink: Color = menu.ANIL if active else menu.MUTED
		_arrow(Vector2(ax,y),Vector2.LEFT,ink)
		_arrow(Vector2(bx,y),Vector2.RIGHT,ink)

func _draw() -> void:
	if menu.page=="premium":
		_premium_background()
		for i in rows:
			_premium_row(i,rows[i])
	elif not rows.is_empty():
		_draw_settings()
	if Touch.on:
		menu.draw_touch_close(self,close_at())

func _draw_settings() -> void:
	_text(menu._title.text.capitalize(),heading,58 if menu.page=="settings" else 46,menu.INK,pen)
	for i in rows:
		_row(i,rows[i])
	if not menu._win_rows.is_empty():
		var track := Rect2(1018,219,6,320)
		var total := float(menu._win_rows[2])
		var unit := track.size.y/total
		draw_rect(track,Color("d9d4c7"))
		draw_rect(Rect2(track.position+Vector2(0,menu._top*unit),Vector2(6,PAGE_ROWS*unit)),menu.ANIL)
		var dim := Color("d9d4c7")
		_arrow(UP.get_center(),Vector2.UP,dim if menu._top==0 else menu.ANIL)
		_arrow(DOWN.get_center(),Vector2.DOWN,dim if menu._top+PAGE_ROWS>=total else menu.ANIL)
