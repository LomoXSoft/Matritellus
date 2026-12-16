extends Control
## Artwork is local to the 1440 × 810 sheet. Use the same transforms for
## drawing and input, including a rotated row and the tilted confirmation.
const SIZE := Vector2(1440,810)
const INK := Color("39291b")
const BLUE := Color("203e61")
const RED := Color("a83123")
const CREAM := Color("fff3d4")
const CHALK := Color("fff9dd")
const GOLD := Color("f8d481")
const ADS := [0,1,0,2,0,1,3,0,4,0,0,2,0,0,5,0]
const ICONS := ["m_resume","m_log","m_comunidad","m_save","m_settings","m_stuck","m_bug","m_quit","m_minigames","coop_players_btn","coop_chat_btn","coop_cfg_btn"]
const STAT_KEYS := ["board_money","inv_n_azafran","board_pc","pintadas"]
const SHEET := Rect2(83,49,610,673)
const NOTICE := Rect2(1100,466,265,245)
const DIALOG := Rect2(400,216,640,378)
var cork: Texture2D = load("res://assets/tablon/corcho.png")
var art: Texture2D = load("res://assets/tablon/papel.png")
var serif := SystemFont.new()
var heavy := FontVariation.new()
var pen: Font
var foot: RichTextLabel
var photo: Texture2D
var menu
var data := {}
var rows: Array = []
var icons := {}
var previous := 0
var confirm := false
var update_in := 1.0
var _desk := preload("res://scripts/fondo_panoramico.gd").new()

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	heavy.base_font = serif
	heavy.variation_embolden = 0.72
	pen = menu.paint_font()
	foot = menu._rich(20,CREAM)
	foot.size = Vector2(1390,45)
	foot.position = Vector2(25,762)
	foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(foot)
	menu.resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	_layout()

func _layout() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	size = SIZE
	var s := _desk.menu_scale(menu.size)
	scale = Vector2.ONE*s
	position = (menu.size-SIZE*s)*0.5
	foot.visible = not Touch.on
	queue_redraw()

func display(page: Dictionary) -> void:
	confirm = menu.page == "quit_confirm"
	if not confirm or data.is_empty():
		var base: Dictionary = menu.builder.call("pause") if confirm else page
		var facts: Dictionary = base["board"]
		if facts.photo != data.get("photo"):
			photo = load("res://assets/diario/%s.png" % facts.photo)
		data = facts
		rows = base.items
		icons.clear()
		for i in ICONS.size():
			icons[Loc.t(ICONS[i])] = i
		icons[Loc.t("coop_leave")] = 7
		icons[Loc.t("m_dev")] = 4
	previous = rows.size()-1 if confirm else menu.sel
	var hints: String = page.foot
	if not confirm and not Touch.on:
		hints += "     " + Controls.fill("<m_left><m_right> ") + Loc.t("board_next")
	menu._rich_text(foot,hints)
	foot.visible = not Touch.on
	set_process(data.live and not confirm)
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
		return Rect2(448,367+i*67,544,58)
	var h := 456.0/maxi(1,rows.size())
	return Rect2(125,233+i*h,526,h)

func _paper(dialog: bool) -> Transform2D:
	return _tilt(DIALOG,-1.0) if dialog else _tilt(SHEET,-1.1)

func row_rect(i: int) -> Rect2:
	return (get_global_transform()*_paper(confirm))*_row(i,confirm)

func row_at(pos: Vector2) -> int:
	var local := (get_global_transform()*_paper(confirm)).affine_inverse()*pos
	for i in menu._items.size():
		if _row(i,confirm).grow_individual(10,0,10,0).has_point(local):
			return i
	return -1

func on_flyer(pos: Vector2) -> bool:
	return NOTICE.has_point((get_global_transform()*_tilt(NOTICE,3)).affine_inverse()*pos)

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
	draw_string(font,Vector2(r.position.x,r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5),value,align,r.size.x,px,ink)

func _draw_sheet() -> void:
	draw_set_transform_matrix(_paper(false))
	_text(Loc.t("board_council") % data.town.to_upper(),Rect2(150,77,476,25),20,BLUE,heavy)
	_text(Loc.t("m_pause"),Rect2(226,103,324,74),73,INK,heavy)
	var stamp := Rect2(546,124,111,42)
	draw_set_transform_matrix(_paper(false)*_tilt(stamp,-9))
	draw_rect(stamp,RED,false,1.4,true)
	draw_rect(stamp.grow(-4),RED,false,1,true)
	_text(Loc.t("board_online" if data.live else "board_stamp"),stamp.grow(-6),19,RED,heavy)
	draw_set_transform_matrix(_paper(false))
	for y in [182,185,223,226]:
		draw_line(Vector2(125,y),Vector2(651,y),Color("ad794d"),1,true)
	var sub := String(data.sub)
	_text(Loc.t("board_notice") if sub.is_empty() else sub,Rect2(126,185,523,38),23,RED,pen)
	for i in rows.size():
		var item: Dictionary = rows[i]
		var r := _row(i,false)
		var active := i == previous
		var ink := CREAM if active else (RED if i == rows.size()-1 else BLUE)
		if active:
			var start := r.position
			var h := r.size.y
			draw_colored_polygon(PackedVector2Array([start+Vector2(-9,3),start+Vector2(125,1),start+Vector2(273,3),start+Vector2(535,0),start+Vector2(529,9),start+Vector2(537,12),start+Vector2(531,h-9),start+Vector2(536,h-2),start+Vector2(178,h-1),start+Vector2(56,h-2),start+Vector2(-11,h),start+Vector2(-5,h-10),start+Vector2(-9,h-12),start+Vector2(-5,9)]),RED)
			_text("›",Rect2(612,r.position.y,35,h),30,ink,heavy)
		elif i+1 < rows.size():
			draw_line(Vector2(r.position.x,r.end.y),r.end,Color("cbae79"),1,true)
		var label := String(item.text)
		var n := int(icons.get(label,9))
		var dim := minf(32,r.size.y*0.62)
		var pos := Vector2(171,r.get_center().y)
		if item.get("shine",false):
			_text("★",Rect2(pos-Vector2(20,19),Vector2(40,38)),26,Color("d5981e") if not active else GOLD,ThemeDB.fallback_font)
			if not String(item.get("badge","")).is_empty():
				label += "  ("+String(item.badge)+")"
		else:
			draw_texture_rect_region(art,Rect2(pos-Vector2.ONE*dim/2,Vector2.ONE*dim),Rect2(990+n%3*65,1050+n/3*68,56,56),ink)
		_text(label,Rect2(207,r.position.y,401,r.size.y),mini(29,int(r.size.y*0.54)),ink,heavy,true)

func _draw_note() -> void:
	var note := _tilt(Rect2(736,178,596,247),-2.2)
	draw_set_transform_matrix(note)
	_text(String(data.tag).to_upper(),Rect2(765,203,300,26),18,RED,heavy,true)
	draw_line(Vector2(765,229),Vector2(1016,229),RED,1.1,true)
	_text(data.title,Rect2(765,235,304,42),31,BLUE,heavy,true)
	_text(data.task,Rect2(765,279,299,132),27,INK,pen,true,true)
	var paper := Rect2(1078,200,287,222)
	draw_set_transform_matrix(note*_tilt(paper,7.7))
	draw_texture_rect_region(art,Rect2(1068,190,311,245),Rect2(0,1050,311,245))
	var crop := photo.get_size()
	crop.x = minf(crop.x,crop.y*263/155)
	draw_texture_rect_region(photo,Rect2(1090,212,263,155),Rect2((photo.get_size()-crop)/2,crop))
	_text(data.caption,Rect2(1090,368,263,48),24,INK,pen)
	draw_set_transform_matrix(note*_tilt(paper,7.7)*_tilt(Rect2(1152,189,134,38),-7))
	draw_rect(Rect2(1152,189,134,38),Color("ebcc82a6"))

func _slate() -> void:
	draw_set_transform_matrix(_tilt(Rect2(734,470,325,240),1.5))
	_text(Loc.t("board_inventory"),Rect2(748,479,297,44),30,GOLD,pen)
	draw_line(Vector2(754,525),Vector2(1039,525),Color("ffefc19c"),2,true)
	var y: float = 532.0+data.counts.count("")*19.5
	for i in data.counts.size():
		var value := String(data.counts[i])
		if value.is_empty():
			continue
		var label := String(Loc.t(STAT_KEYS[i]))
		var w := minf(194,pen.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+6)
		_text(label,Rect2(753,y,w,37),25,CHALK,pen,true)
		draw_dashed_line(Vector2(756+w,y+26),Vector2(957,y+26),Color("efeac06e"),2,3)
		_text(value,Rect2(957,y,85,37),25,GOLD,pen)
		y += 39

func _flyer() -> void:
	draw_set_transform_matrix(_tilt(NOTICE,3))
	var id: int = menu.flyer
	var copy: Array = Loc.raw("board_ads")[id]
	var heading: String = Loc.raw("board_head")[ADS[id]]
	draw_texture_rect_region(art,Rect2(1084,460,300,260),Rect2(id%4*300,id/4*260,300,260))
	_text(heading,Rect2(1111,484,243,40),31,RED,heavy)
	for y in [523,526]:
		draw_line(Vector2(1130,y),Vector2(1335,y),RED,1,true)
	_text(copy[0],Rect2(1112,530,241,53),20,INK,heavy,false,true)
	_text(copy[1],Rect2(1112,586,241,62),21,INK,pen,false,true)

func _dialog() -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(get_transform().affine_inverse()*Rect2(Vector2.ZERO,menu.size),Color("24140ab0"))
	draw_set_transform_matrix(_paper(true))
	draw_texture_rect_region(art,DIALOG,Rect2(324,1050,640,285))
	_text(menu._title.text,Rect2(446,252,548,47),40,BLUE,heavy)
	_text(Loc.t("m_quit_confirm"),Rect2(432,302,576,58),27,INK,pen,false,true)
	for i in menu._items.size():
		var r := _row(i,true)
		draw_rect(r,RED if menu.sel == i else Color("dfbf89"))
		_text(menu._items[i].text,r.grow(-5),25,CREAM if menu.sel == i else INK,heavy)

func _draw() -> void:
	if data.is_empty():
		return
	_desk.paint(self,position/scale)
	draw_texture(cork,Vector2.ZERO)
	_draw_sheet()
	draw_set_transform_matrix(_tilt(Rect2(752,61,596,85),0.6))
	_text(data.town,Rect2(792,66,210,74),38,CREAM,pen)
	_text("✦",Rect2(1007,66,42,74),23,GOLD,ThemeDB.fallback_font)
	_text(data.clock,Rect2(1057,66,241,74),25,CREAM,heavy)
	_draw_note()
	_slate()
	_flyer()
	if confirm:
		_dialog()
	elif not String(data.report).is_empty():
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(713,309,660,113),CREAM)
		_text(data.report,Rect2(728,314,630,103),20,INK,serif,false,true)

