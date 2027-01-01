extends Control
## Settings use the menu's whitewashed wall and painted selection.
## Premium uses the same wall, papers and pins as Pause.
const Board = preload("res://scripts/tablon.gd")
const PREMIUM_BOARD := Rect2(110,148,808,390)
const WALL := Rect2(140,72,1000,605)
const VOLUME_X := 652.0
const STEP := 19.5
const SIZE := Vector2(1280,720)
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
var wall := WALL
var heading := Rect2()
var pen: Font
var foot: RichTextLabel
var sub: RichTextLabel
var rows := {}
var cards: Array[PanelContainer] = []

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pen = menu.paint_font()
	foot = menu._rich(19,Color("fff3d4"))
	foot.size = Vector2(1100,43)
	foot.position = Vector2(90,622)
	foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(foot)
	sub = menu._rich(20,Color("39291b"))
	sub.size = Vector2(840,45)
	sub.position = Vector2(220,147)
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(sub)
	menu.resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	_layout()

func _layout() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	var premium: bool = menu.page == "premium"
	size = Board.SIZE if premium else SIZE
	wall = Board.WALL if premium else WALL
	var area: Vector2 = menu.size
	scale = Vector2.ONE * maxf(0.001,minf(area.x/size.x,area.y/size.y))
	position = (area-size*scale)*0.5
	menu.queue_redraw()
	queue_redraw()

func display(data: Dictionary) -> void:
	_layout()
	foot.position = Vector2(29,601) if menu.page == "premium" else Vector2(90,622)
	foot.size.x = 974 if menu.page == "premium" else 1100
	menu._rich_text(foot,data.get("foot",""))
	foot.visible = not Touch.on and not foot.text.is_empty()
	var subtitle := String(data.get("sub",""))
	if Touch.on and menu.page == "controls":
		subtitle = Loc.t("k_touch")
	menu._rich_text(sub,subtitle)
	sub.visible = menu.page != "premium" and not sub.text.is_empty()
	rows.clear()
	for card in cards:
		card.free()
	cards.clear()
	var total: int = menu._items.size()
	if menu.page == "premium":
		var first := 0
		if total > 0 and menu._items[0].has("duo"):
			_duo(menu._items[0])
			first = 1
		# Privacy is available only when the consent SDK offers it.
		for i in range(first,total):
			var x := 516.0 + (i-first-(total-first-1)*0.5)*298.0
			rows[i] = Rect2(x-140,538,280,52)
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
		if Rect2(Vector2.ZERO,card.size).has_point(card.get_global_transform().affine_inverse()*pos):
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

func down_rect() -> Rect2:
	var arrow := DOWN
	if Touch.on:
		var limit := get_global_transform().affine_inverse() * (Touch._size() - Touch.BACK_CLEARANCE - Vector2.ONE * 8.0)
		if arrow.end.x > limit.x:
			arrow.position.y = minf(arrow.position.y,limit.y-arrow.size.y)
	return arrow

func scroll_at(pos: Vector2) -> int:
	var point := get_global_transform().affine_inverse()*pos
	if UP.has_point(point):
		return -1
	if down_rect().has_point(point):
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
		var card := PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.set_meta("duo_k",i)
		card.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		card.position = Vector2(130+393*i,166)
		card.size = Vector2(375 if pair.size()>1 else 432,352)
		card.pivot_offset = card.size*0.5
		card.rotation_degrees = -0.85 if i==0 else 0.85
		card.draw.connect(_draw_card.bind(card,pair[i],menu.sel==0 and item.pick==i))
		add_child(card)
		cards.append(card)

func _premium_button(canvas: Control, label: String, r: Rect2, active: bool, off := false, px := 29) -> void:
	var font: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else pen
	if active and not off:
		px = roundi(px*menu.GROW)
		var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		var stroke: PackedVector2Array = menu.brush_stroke(minf(r.size.x-6,1.12*width),px*0.64,px/56.0)
		canvas.draw_colored_polygon(Transform2D(0,r.get_center())*stroke,Board.RED)
	var tint := Color("827364") if off else (Board.BLUE if active else Board.INK)
	_text(label,r,px,tint,font,false,canvas)

func _draw_card(card: PanelContainer, c: Dictionary, active: bool) -> void:
	var w := card.size.x
	var gold := bool(c.get("gold",false))
	var hi := Color("805515") if gold else Board.BLUE
	Board.paper(card,Rect2(Vector2.ZERO,card.size))
	Board.pin(card,Vector2(22,18),Board.BLUE if gold else Board.RED)
	_text(c.title,Rect2(22,12,w-44,47),34,Board.INK,pen,false,card)
	var extra := 16 if c.lines.size()>5 else 0
	var pic: Texture2D = c.get("tex")
	if pic != null:
		var dim := pic.get_size()*minf((w-54)/pic.get_width(),(104.0-extra)/pic.get_height())
		card.draw_texture_rect(pic,Rect2(Vector2(w*0.5,110-extra*0.5)-dim*0.5,dim),false)
	if c.has("pips"):
		_text(c.lines[0],Rect2(12,170,w-24,42),27,hi,pen,false,card)
		for i in c.pips.size():
			var at := Vector2(w*0.5+(i-(c.pips.size()-1)*0.5)*29.0,230)
			card.draw_circle(at,9.5,Color("a57322") if c.pips[i] else Color("c9bc9d"),true,-1,true)
			card.draw_circle(at,7.8,Color("fac745") if c.pips[i] else Color("ede5d0"),true,-1,true)
			if c.pips[i]:
				card.draw_arc(at,5.9,3.55,4.90,7,Color("fff0a7"),1.8,true)
		_text(c.pips_text,Rect2(13,244,w-26,32),19,Board.INK,ThemeDB.fallback_font,false,card)
	else:
		var line_h: float = (114.0+extra)/maxi(1,c.lines.size())
		for i in c.lines.size():
			var r := Rect2(10,165-extra+line_h*i,w-20,line_h)
			_text(c.lines[i],r,19,hi if i==3 else Board.INK,ThemeDB.fallback_font,false,card)
	card.draw_line(Vector2(32,288),Vector2(w-32,288),Color("d9cdb7"),1.3,true)
	_premium_button(card,c.btn,Rect2(16,293,w-32,44),active,c.get("off",false))

func _premium_background() -> void:
	_text(menu._title.text.capitalize(),Rect2(265,57,502,60),46,Board.INK,pen)
	_text(sub.get_parsed_text(),Rect2(140,113,752,32),19,Color("65503c"),ThemeDB.fallback_font)
	Board.frame(self,PREMIUM_BOARD)
	if cards.size()==1: # A postcard takes the ad's place once the player is a Vecino de honor.
		var paper := Rect2(598,219,275,239)
		draw_set_transform_matrix(Transform2D(deg_to_rad(5),paper.get_center()).translated_local(-paper.get_center()))
		Board.paper(self,paper,Color("fffef7"))
		var photo := preload("res://assets/diario/plaza.png")
		var target := Rect2(610,231,251,173)
		var crop := target.size*minf(photo.get_width()/target.size.x,photo.get_height()/target.size.y)
		draw_texture_rect_region(photo,target,Rect2((photo.get_size()-crop)/2,crop))
		_text(Loc.t("board_square"),Rect2(600,403,271,47),29,Board.INK,pen)
		Board.pin(self,Vector2(718,227))
		draw_set_transform_matrix(Transform2D.IDENTITY)
	for i in rows:
		_premium_button(self,menu._items[i].text,rows[i],menu.sel==i,false,26)

func _arrow(p: Vector2, d: Vector2, color: Color) -> void:
	var side := d.orthogonal()*11
	draw_colored_polygon(PackedVector2Array([p+d*11,p-d*9+side,p-d*9-side]),color)

func _left_arrow() -> float:
	return 611.0 if menu.page == "sound" else 656.0

func close_at() -> Vector2:
	return Board.CLOSE if menu.page == "premium" else Vector2(1130,85)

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
	var mid: float = (_left_arrow()+Touch.before_back(self,rows[i]).end.x-24)*0.5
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
	var bx := Touch.before_back(self,r).end.x-24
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
	elif not rows.is_empty():
		_draw_settings()
	if Touch.on:
		menu.draw_touch_close(self,close_at())

func _draw_settings() -> void:
	_text(menu._title.text.capitalize(),heading,58 if menu.page=="settings" else 46,menu.INK,pen)
	for i in rows:
		_row(i,rows[i])
	if not menu._win_rows.is_empty():
		var down := down_rect()
		var track := Rect2(1018,219,6,down.position.y-226)
		var total := float(menu._win_rows[2])
		var unit := track.size.y/total
		draw_rect(track,Color("d9d4c7"))
		draw_rect(Rect2(track.position+Vector2(0,menu._top*unit),Vector2(6,PAGE_ROWS*unit)),menu.ANIL)
		var dim := Color("d9d4c7")
		_arrow(UP.get_center(),Vector2.UP,dim if menu._top==0 else menu.ANIL)
		_arrow(down.get_center(),Vector2.DOWN,dim if menu._top+PAGE_ROWS>=total else menu.ANIL)
