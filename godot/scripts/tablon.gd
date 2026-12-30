extends Control
## The pause board shares the main menu's wall, font and painted selection.
## All hit boxes use the same local coordinates and tilt as the papers.
const News = preload("res://scripts/novedades.gd")
const SIZE := Vector2(1032,696)
const WALL := Rect2(16,50,1000,605)
const CLOSE := Vector2(981,65)
const BOARD := Rect2(110,88,808,486)
const SHEET := Rect2(136,113,361,436)
const NOTE := Rect2(522,114,362,185)
const COUNTS := Rect2(518,326,178,209)
const NOTICE := Rect2(711,320,180,218)
const DIALOG := Rect2(218,175,596,330)
const PAPER := Color("fffcef")
const BLUE := Color("3f5fae")
const RED := Color("b0452a")
const INK := Color("2a221c")
const ADS := [0,1,0,2,0,1,3,0,4,0,0,2,0,0,5,0]
const STAT_KEYS := ["board_money","inv_n_azafran","board_pc","pintadas"]
var pen: Font
var print_font: Font = ThemeDB.fallback_font
var foot: RichTextLabel
var photo: Texture2D
var menu
var data := {}
var rows: Array = []
var pins := News.Pins.new()
var previous := 0
var confirm := false
var update_in := 1.0
const NO_TAP := Vector2(-1,-1)
var finger := -1
var touch_start := Vector2.ZERO
var start_row := -1
var start_ad := false
var moved := false

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pen = menu.paint_font()
	foot = menu._rich(18,PAPER)
	foot.size = Vector2(974,43)
	foot.position = Vector2(29,601)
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
	scale = Vector2.ONE * maxf(0.001,minf(area.x/SIZE.x,area.y/SIZE.y))
	position = (area-SIZE*scale)*0.5
	foot.visible = not Touch.on
	menu.queue_redraw()
	queue_redraw()

func display(page: Dictionary) -> void:
	if confirm != (menu.page == "quit_confirm"):
		finger = -1
	confirm = menu.page == "quit_confirm"
	if not confirm or data.is_empty():
		var base: Dictionary = menu.builder.call("pause") if confirm else page
		var facts: Dictionary = base["board"]
		if facts.photo != data.get("photo"):
			photo = load("res://assets/diario/%s.png" % facts.photo)
		data = facts
		rows = base.items
	previous = rows.size()-1 if confirm else menu.sel
	var hints: String = page.foot
	if not confirm and not Touch.on:
		hints += "     " + Controls.fill("<m_left><m_right> ") + Loc.t("board_next")
	menu._rich_text(foot,hints)
	foot.visible = not Touch.on
	set_process(data.live and not confirm)
	if not confirm and rows.any(func(item): return item.get("unread", false)):
		pins.pulse(self)
	show()
	queue_redraw()

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	update_in -= dt
	if update_in <= 0.0:
		update_in = 1.0
		menu.rebuild()

func _tilt(rect: Rect2, degrees: float) -> Transform2D:
	var centre := rect.get_center()
	return Transform2D(deg_to_rad(degrees),centre).translated_local(-centre)

func _row(i: int, dialog: bool) -> Rect2:
	if dialog:
		return Rect2(246,292+i*63,540,62)
	var h := 346.0/maxi(1,rows.size())
	return Rect2(148,185+i*h,337,h)

func _paper(dialog: bool) -> Transform2D:
	return _tilt(DIALOG,-1.0) if dialog else _tilt(SHEET,-0.8)

func row_rect(i: int) -> Rect2:
	return (get_global_transform()*_paper(confirm))*_row(i,confirm)

func close_at() -> Vector2:
	return Vector2(835,157) if confirm else CLOSE

# Keep the original target through the cooperative board's live updates.
func touch_tap(e: InputEvent) -> Vector2:
	var p: Vector2 = get_global_transform().affine_inverse()*e.position
	if e is InputEventScreenTouch and e.pressed and not e.canceled:
		if finger == -1 or finger == e.index:
			finger = e.index
			touch_start = p
			start_row = row_at(e.position)
			start_ad = on_flyer(e.position)
			moved = false
		return NO_TAP
	if e.index != finger:
		return NO_TAP
	var delta := p-touch_start
	moved = moved or delta.length() >= 20
	if e is InputEventScreenDrag:
		return NO_TAP
	finger = -1
	if e.canceled:
		return NO_TAP
	if start_ad:
		if not moved and on_flyer(e.position):
			menu.next_flyer()
		elif absf(delta.x) > maxf(54,absf(delta.y)*1.35):
			menu.next_flyer(1 if delta.x < 0 else -1)
		return NO_TAP
	if moved or start_row < 0 or start_row != row_at(e.position):
		return NO_TAP
	return e.position

func row_at(pos: Vector2) -> int:
	# The first action is Resume on the board and Stay on the exit notice.
	if Touch.on and (get_global_transform().affine_inverse()*pos).distance_to(close_at()) <= 50:
		return 0
	var local := (get_global_transform()*_paper(confirm)).affine_inverse()*pos
	for i in menu._items.size():
		if _row(i,confirm).grow_individual(10,0,10,0).has_point(local):
			return i
	return -1

func on_flyer(pos: Vector2) -> bool:
	return not confirm and NOTICE.has_point((get_global_transform()*_tilt(NOTICE,3)).affine_inverse()*pos)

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
		px = maxi(9,floori(px*r.size.x/w))
	draw_string(font,Vector2(r.position.x,r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5),value,align,r.size.x,px,ink)

static func paper(canvas: Control, r: Rect2, color := PAPER) -> void:
	canvas.draw_rect(Rect2(r.position+Vector2(2,4),r.size),Color("5c361f38"))
	canvas.draw_rect(r,color)

static func frame(canvas: Control, r: Rect2) -> void:
	paper(canvas,r,Color("73462c"))
	canvas.draw_rect(r.grow(-2),Color("895634"))
	canvas.draw_rect(r.grow(-9),Color("d8aa74"))

static func pin(canvas: Control, p: Vector2, color := RED) -> void:
	canvas.draw_circle(p+Vector2(0,2),7.5,Color("68312155"),true,-1,true)
	canvas.draw_circle(p,7.5,color,true,-1,true)

func _card(r: Rect2, color := PAPER) -> void:
	paper(self,r,color)

func _pin(p: Vector2, color := RED) -> void:
	pin(self,p,color)

func _option(item: Dictionary, r: Rect2, active: bool, dialog: bool) -> void:
	var label := String(item.text)
	var premium := bool(item.get("shine",false))
	if premium and not String(item.get("badge","")).is_empty():
		label += "  ("+String(item.badge)+")"
	var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else pen
	var px := mini(30,roundi(r.size.y*0.69))
	if active:
		px = roundi(px*menu.GROW)
	var limit := r.size.x - (48 if premium or item.get("unread", false) else 12)
	while px > 12 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > limit:
		px -= 1
	var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var t := _paper(dialog).translated_local(r.get_center())
	if active:
		t = t.rotated_local(menu.LEAN)
	draw_set_transform_matrix(t)
	var color := BLUE if active else INK
	if premium:
		_text("★",Rect2(-width/2-26,-15,24,30),20,Color("bf831c"),print_font)
	if active:
		var y := minf(r.size.y*0.49,px*0.69)
		draw_colored_polygon(menu.brush_stroke(minf(width*1.14,r.size.x),y,px/55.0),RED)
	_text(label,Rect2(-r.size*0.5,r.size),px,color,font)
	if item.get("unread", false):
		pins.dot(self, Vector2(width * 0.5 + 13, -px * 0.24), 6.3)

func _draw_sheet() -> void:
	draw_set_transform_matrix(_paper(false))
	_card(SHEET)
	_pin(Vector2(162,134))
	_pin(Vector2(471,134))
	_text(String(Loc.t("m_pause")).capitalize(),Rect2(161,121,311,57),44,INK,pen)
	for i in rows.size():
		_option(rows[i],_row(i,false),i==previous,false)

func _draw_note() -> void:
	var note := _tilt(NOTE,-1.3)
	draw_set_transform_matrix(note)
	_card(NOTE,Color("fff9e7"))
	_pin(Vector2(635,126),BLUE)
	_text(String(data.clock).capitalize(),Rect2(537,135,174,26),17,Color("745236"),print_font,true)
	_text(data.title,Rect2(537,162,174,36),27,BLUE,pen,true)
	var task := String(Loc.t("board_live")) if data.live else String(data.task)
	_text(task,Rect2(537,201,173,88),19,INK,pen,true,true)
	var pic := Rect2(721,128,166,155)
	draw_set_transform_matrix(note*_tilt(pic,6))
	_card(pic,Color("fffef7"))
	var target := Rect2(728,135,152,112)
	var crop := target.size*minf(photo.get_width()/target.size.x,photo.get_height()/target.size.y)
	draw_texture_rect_region(photo,target,Rect2((photo.get_size()-crop)/2,crop))
	_text(data.caption,Rect2(727,248,154,31),21,INK,pen)
	_pin(Vector2(804,131),BLUE)

func _counts() -> void:
	draw_set_transform_matrix(_tilt(COUNTS,1.7))
	_card(COUNTS)
	_pin(Vector2(607,339),Color("6b8654"))
	_text(Loc.t("board_inventory"),Rect2(526,349,162,30),22,INK,pen)
	var y: float = 383.0+data.counts.count("")*18
	for i in data.counts.size():
		var value := String(data.counts[i])
		if value.is_empty():
			continue
		var amount := clampf(print_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+4,35,75)
		_text(Loc.t(STAT_KEYS[i]),Rect2(529,y,152-amount,32),18,INK,pen,true)
		_text(value,Rect2(684-amount,y,amount,32),16,BLUE,print_font)
		draw_line(Vector2(529,y+32),Vector2(684,y+32),Color("7e9bc055"),1,true)
		y += 36

func _flyer() -> void:
	draw_set_transform_matrix(_tilt(NOTICE,3))
	var id: int = menu.flyer
	var copy: Array = Loc.raw("board_ads")[id]
	var heading: String = Loc.raw("board_head")[ADS[id]]
	var yellow := Color("ffe58f")
	_card(Rect2(711,320,180,175),yellow)
	_pin(Vector2(801,324),BLUE)
	_text(heading,Rect2(717,335,168,34),24,RED,pen)
	draw_line(Vector2(734,370),Vector2(868,370),RED,1,true)
	_text(copy[0],Rect2(717,374,168,52),17,INK,print_font,false,true)
	_text(copy[1],Rect2(717,429,168,60),17,INK,pen,false,true)
	# Repeated pen marks suggest a phone number without using real digits.
	for i in 8:
		var x := 711.0+i*22.5
		var torn := i == (id*3+1)%8
		draw_rect(Rect2(x,496,21,6 if torn else 42),yellow)
		if torn:
			continue
		for j in 3:
			var p := Vector2(x+6,500+j*12)
			var k := (id+j*3)%5
			draw_polyline(PackedVector2Array([p+Vector2(1,k),p+Vector2(8,0),p+Vector2(4,5),p+Vector2(k,2),p+Vector2(2,8),p+Vector2(9,6+k),p+Vector2(6,10)]),Color("24427c"),1.2,true)

func _dialog() -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(get_transform().affine_inverse()*Rect2(Vector2.ZERO,menu.size),Color("24140aa0"))
	draw_set_transform_matrix(_paper(true))
	_card(DIALOG)
	_pin(Vector2(240,195))
	_pin(Vector2(792,195))
	_text(menu._title.text,Rect2(258,188,516,52),39,INK,pen)
	_text(Loc.t("m_quit_confirm"),Rect2(241,241,550,48),23,INK,pen,false,true)
	for i in menu._items.size():
		_option(menu._items[i],_row(i,true),menu.sel==i,true)

func _draw() -> void:
	if data.is_empty():
		return
	frame(self,BOARD)
	_draw_sheet()
	_draw_note()
	_counts()
	_flyer()
	if confirm:
		_dialog()
	elif not String(data.report).is_empty():
		draw_set_transform_matrix(_tilt(NOTE,-1.3))
		_card(NOTE)
		_text(data.report,NOTE.grow(-15),20,INK,print_font,false,true)
	if Touch.on:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		menu.draw_touch_close(self,close_at())

