extends Control
## The town board, close up. Both the rows and their hit tests use the same
## 1280 × 720 sheet. Extend the cork under the touch controls on wide phones.
const SIZE := Vector2(1280,720)
const RED := Color("a83123")
const BLUE := Color("203e61")
const INK := Color("39291b")
const CREAM := Color("fff3d4")
const GOLD := Color("f8d481")
const RULE := Color("cbae79")
const UP := Rect2(1011,163,61,57)
const DOWN := Rect2(1011,571,61,57)
const PAGE_ROWS := 8

var menu
var cork: Texture2D = load("res://assets/tablon/corcho.png")
var art: Texture2D = load("res://assets/tablon/papel.png")
var photo: Texture2D = load("res://assets/diario/plaza.png")
var figures: Texture2D = load("res://assets/menu/quijote_sancho.svg")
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
	_layout()

func _layout() -> void:
	size = SIZE
	var s := maxf(0.001,minf(menu.size.x/SIZE.x,menu.size.y/SIZE.y))
	scale = Vector2.ONE*s
	position = (menu.size-SIZE*s)*0.5
	bounds = Rect2(-position/s,menu.size/s)
	queue_redraw()

func display(data: Dictionary) -> void:
	menu._rich_text(foot,data.get("foot",""))
	foot.visible = not Touch.on and not foot.text.is_empty()
	var subtitle := String(data.get("sub",""))
	if Touch.on and menu.page == "controls":
		# Touch hides pad pictograms. Use the label on the actual button.
		subtitle = String(Loc.raw("k_sub")).replace("<ok>",Loc.t("tch_ok"))
	menu._rich_text(sub,subtitle)
	sub.visible = not sub.text.is_empty()
	rows.clear()
	for card in cards:
		card.free()
	cards.clear()
	var total: int = menu._items.size()
	if total > 0 and menu._items[0].has("duo"):
		_duo(menu._items[0])
		# Privacy is available only when the consent SDK offers it.
		for i in range(1,total):
			rows[i] = Rect2(332,641-(total-i)*54,616,52)
	else:
		# Keep room for readable labels and finger-sized controls on long pages.
		var top := 155.0 if sub.visible else 125.0
		var first := 0
		var count := total
		var width := 858.0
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
			width = 790.0
		var h := minf(110.0,(638.0-top)/maxi(1,count))
		top += (638.0-top-count*h)*0.5
		for i in count:
			rows[first+i] = Rect2(211,top+i*h,width,h)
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
	var picture := Rect2(10,10,w-20,123)
	card.draw_rect(picture,c.bg)
	var pic: Texture2D = c.get("tex")
	if pic != null:
		var ts := pic.get_size()
		var dim := ts*minf((w-32)/ts.x,113.0/ts.y)
		card.draw_texture_rect(pic,Rect2(picture.get_center()-dim*0.5,dim),false)
	_text(c.title,Rect2(14,132,w-28,52),32,ink,pen,false,card)
	var line_h := 102.0/maxi(3,c.lines.size())
	for i in c.lines.size():
		_text(c.lines[i],Rect2(17,184+i*line_h,w-34,line_h),20,INK,serif,false,card)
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

func _background() -> void:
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

func _icon(i: int, centre: Vector2, ink: Color) -> void:
	draw_set_transform(centre)
	match i:
		0:
			draw_rect(Rect2(-22,-17,44,29),ink,false,4,true)
			draw_line(Vector2(0,12),Vector2(0,19),ink,4)
			draw_line(Vector2(-14,19),Vector2(14,19),ink,4)
		1:
			draw_colored_polygon(PackedVector2Array([Vector2(-20,-8),Vector2(-11,-8),Vector2(1,-19),Vector2(1,19),Vector2(-11,8),Vector2(-20,8)]),ink)
			for radius in [12,21]:
				draw_arc(Vector2.ZERO,radius,-0.83,0.83,16,ink,4,true)
		2:
			draw_texture_rect_region(art,Rect2(-27,-27,54,54),Rect2(1120,1186,56,56),ink)
		3:
			draw_polyline(PackedVector2Array([Vector2(-5,-13),Vector2(-20,0),Vector2(-5,13)]),ink,4,true)
			draw_line(Vector2(-20,0),Vector2(20,0),ink,4,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _arrow(centre: Vector2, direction: Vector2, ink: Color) -> void:
	var tip := centre + direction*6.0
	var edge := centre - direction*5.0
	var span := direction.orthogonal()*10.0
	draw_polyline(PackedVector2Array([edge+span,tip,edge-span]),ink,4,true)

func _row(i: int, r: Rect2) -> void:
	var item: Dictionary = menu._items[i]
	var active: bool = menu.sel == i
	var back: bool = item.text == Loc.t("m_back")
	var ink := CREAM if active else (RED if back else BLUE)
	var y := r.get_center().y
	var h := r.size.y
	var w := r.size.x
	if active:
		var start := r.position
		draw_colored_polygon(PackedVector2Array([start+Vector2(-5,4),start+Vector2(w*0.25,2),start+Vector2(w+4,3),
			start+Vector2(w-2,12),start+Vector2(w+5,h-3),start+Vector2(w*0.68,h-2),start+Vector2(-4,h-4),start+Vector2(1,h-12)]),RED)
	elif i+1 < menu._items.size():
		draw_line(Vector2(r.position.x,r.end.y),r.end,RULE,1,true)
	if item.get("plain",false):
		var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
		var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var px := 16
		while px > 12 and font.get_multiline_string_size(item.text,HORIZONTAL_ALIGNMENT_CENTER,w,px,-1,flags).y > h:
			px -= 1
		draw_multiline_string(font,r.position+Vector2(0,font.get_ascent(px)),item.text,HORIZONTAL_ALIGNMENT_CENTER,w,px,-1,INK,flags)
	elif menu.page == "settings":
		_icon(i,Vector2(311,y),ink)
		_text(item.text,Rect2(382,r.position.y,562,h),37,ink,heavy,true)
		if not back:
			_arrow(Vector2(1007,y),Vector2.RIGHT,ink)
	elif item.has("value"):
		var px := 28 if h > 70 else 23
		var x := r.position.x
		var value := "…" if menu.capture != null and active else String(item.value)
		var label_w := 282.0 if menu.page == "sound" else w*0.515
		_text(item.text,Rect2(x+60,r.position.y,label_w,h),px,ink,heavy,true)
		var value_box := Rect2(x+w*0.61,r.position.y,w*0.39-60,h)
		if menu.page == "sound":
			var level := value.get_slice("/",0).to_int()
			for k in 10:
				draw_rect(Rect2(x+354+k*24,y-12,19,24),(GOLD if active else BLUE) if k < level else Color("4c302341"))
			value_box = Rect2(x+607,r.position.y,180,h)
		_text(value,value_box,px,GOLD if active else INK,heavy)
		if item.has("left"):
			_arrow(Vector2(x+29,y),Vector2.LEFT,ink)
			_arrow(Vector2(r.end.x-29,y),Vector2.RIGHT,ink)
	elif item.has("do"):
		_text(item.text,r.grow_individual(-62,0,-62,0),28,ink,heavy)
		if back:
			_icon(3,Vector2(r.position.x+43,y),ink)
		elif menu.page in ["graphics","gameplay"]:
			_arrow(Vector2(r.end.x-39,y),Vector2.RIGHT,ink)
	else:
		_text(item.text,r,22,ink,pen)

func _draw() -> void:
	_background()
	for i in rows:
		_row(i,rows[i])
	if not menu._win_rows.is_empty():
		var track := Rect2(1037,234,9,326)
		var total := float(menu._win_rows[2])
		var unit := track.size.y/total
		draw_rect(track,RULE)
		draw_rect(Rect2(track.position+Vector2(0,menu._top*unit),Vector2(9,PAGE_ROWS*unit)),RED)
		for btn in [UP,DOWN]:
			draw_rect(btn.grow(-5),BLUE)
			_arrow(btn.get_center(),Vector2.UP if btn == UP else Vector2.DOWN,CREAM)
		var count := int(total)-1 if menu._items.back().get("plain",false) else int(total)
		_text("%d/%d" % [menu.sel+1,count],Rect2(965,59,107,48),21,BLUE,heavy)
