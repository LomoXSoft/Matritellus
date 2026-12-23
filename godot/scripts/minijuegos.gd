extends Control
## The pause menu groups the same level cards used by the mission log.
## Only the highlighted difficulty lives here. Progress belongs to the game.
const SIZE := Vector2(1280,720)
const WALL := Rect2(140,72,1000,605)
const LEFT := Rect2(682,252,60,66)
const RIGHT := Rect2(967,252,60,66)
const FACTS := Rect2(686,206,337,276)
const CLOSE := Vector2(1130,85)
const PLAY := Rect2(458,607,364,82)
const NO_TAP := Vector2(-1,-1)
var finger := -1
var start := Vector2.ZERO
var start_sel := -1
var moved := false
var menu
var pen: Font
var foot: RichTextLabel
var picks := {}
var hint_time := 0.0

func _ready() -> void:
	menu = get_parent()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pen = menu.paint_font()
	foot = menu._rich(18,Color("fffcef"))
	foot.position = Vector2(156,622)
	foot.size = Vector2(968,43)
	foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(foot)
	menu.resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	set_process(false)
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

func group(cards: Array, back: Dictionary) -> Array:
	var result := []
	for c in cards:
		if c.state == "locked":
			result.append({"text":"??? · "+Loc.t("log_closed"),"hint":c.note,"do":_show_hint})
			continue
		if result.is_empty() or result.back().get("game","") != c.game:
			result.append({"game":c.game,"text":c.name,"levels":[]})
		result.back().levels.append(c)
	for row in result:
		if not row.has("levels"):
			continue
		var n: int = row.levels.size()
		var i := posmod(int(picks.get(row.game,0)),n)
		row.pick = i
		var card: Dictionary = row.levels[i]
		if card.has("do"):
			row["do"] = card["do"]
		else:
			row.hint = card.note
			row["do"] = _show_hint
		if n > 1 and card.has("do"):
			row.left = _turn.bind(-1)
			row.right = _turn.bind(1)
	result.append(back)
	return result

func display(page: Dictionary) -> void:
	menu._rich_text(foot,page.foot)
	foot.visible = not Touch.on
	queue_redraw()

func _can_play() -> bool:
	var row: Dictionary = menu._items[menu.sel]
	return row.has("levels") and not row.has("hint")

func _change_level(direction: int) -> void:
	_turn(direction)
	Sfx.beep(600.0,0.04,1,-18.0)
	menu.rebuild()

func touch_tap(e: InputEvent) -> Vector2:
	var p: Vector2 = get_global_transform().affine_inverse()*e.position
	if e is InputEventScreenTouch and e.pressed and not e.canceled and finger == -1:
		finger = e.index
		start = p
		start_sel = menu.sel
		moved = false
		return NO_TAP
	if e.index != finger:
		return NO_TAP
	var delta := p-start
	moved = moved or delta.length() >= 22
	if e is InputEventScreenDrag:
		return NO_TAP
	finger = -1
	if e.canceled or start_sel != menu.sel:
		return NO_TAP
	if moved:
		# A level swipe consumes the whole gesture, even if it ends over Play.
		if FACTS.has_point(start) and menu._items[menu.sel].has("left") and absf(delta.x) > maxf(70,absf(delta.y)*1.35):
			_change_level(1 if delta.x < 0 else -1)
		return NO_TAP
	var pos := get_global_transform()*start
	if row_at(pos) != row_at(e.position):
		return NO_TAP
	return pos

func _turn(direction: int) -> void:
	var row: Dictionary = menu._items[menu.sel]
	picks[row.game] = posmod(row.pick+direction,row.levels.size())

func _show_hint() -> void:
	hint_time = 1.6
	set_process(true)
	queue_redraw()

func _process(dt: float) -> void:
	hint_time -= dt
	if hint_time <= 0.0:
		set_process(false)
		queue_redraw()

func row_rect(i: int) -> Rect2:
	var n: int = menu._items.size()
	var h := 356.0/n
	return Rect2(244,201+i*h+(19 if i==n-1 else 0),398,h)

func row_at(pos: Vector2) -> int:
	var p := get_global_transform().affine_inverse()*pos
	if Touch.on:
		if p.distance_to(CLOSE) <= 50:
			return menu._items.size()-1
		if PLAY.has_point(p) and _can_play():
			return menu.sel
	for i in menu._items.size():
		if row_rect(i).has_point(p):
			return i
	return -1

func tap(pos: Vector2, mouse: bool) -> bool:
	var p := get_global_transform().affine_inverse()*pos
	var row: Dictionary = menu._items[menu.sel]
	if row.has("left") and (LEFT.has_point(p) or RIGHT.has_point(p)):
		_change_level(-1 if LEFT.has_point(p) else 1)
		return true
	var i := row_at(pos)
	if mouse or i < 0 or i == menu.sel or i == menu._items.size()-1:
		return false # Confirm the existing selection, or go back.
	hint_time = 0.0
	Sfx.beep(520.0,0.04,1,-18.0)
	menu.sel = i
	menu.rebuild()
	return true

func _font(f: Font) -> Font:
	return Loc.cjk if Loc.lang=="ja" and Loc.cjk != null else f

func _label(text: String,r: Rect2,px: int,ink: Color,f: Font,align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	f = _font(f)
	while px>12 and f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>r.size.x:
		px -= 1
	var y := r.get_center().y+(f.get_ascent(px)-f.get_descent(px))*0.5
	draw_string(f,Vector2(r.position.x,y),text,align,r.size.x,px,ink)

func _lines(text: String,r: Rect2) -> void:
	var f := _font(ThemeDB.fallback_font)
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var px := 22
	while px>13 and f.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,px,-1,flags).y>r.size.y:
		px -= 1
	draw_multiline_string(f,r.position+Vector2(0,f.get_ascent(px)),text,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,px,-1,menu.INK,flags)

func _row(i: int) -> void:
	var r := row_rect(i)
	var item: Dictionary = menu._items[i]
	var chosen: bool = menu.sel==i
	var px := 27 if menu._items.size()>6 or i==menu._items.size()-1 else 30
	var f := _font(pen)
	if chosen:
		px = roundi(px*menu.GROW)
	while px>14 and f.get_string_size(item.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > r.size.x-22:
		px -= 1
	draw_set_transform(r.get_center(),menu.LEAN if chosen else 0.0)
	var ink: Color = menu.MUTED if item.has("hint") else menu.INK
	if chosen:
		ink = menu.ANIL
		var w := f.get_string_size(item.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		draw_colored_polygon(menu.brush_stroke(w+22,px*0.66,px/55.0),menu.ALMAGRE)
	_label(item.text,Rect2(-r.size/2,r.size),px,ink,f)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _pair(y: float, key: String, value: String) -> void:
	_label(Loc.t(key),Rect2(706,y,157,36),21,menu.INK,ThemeDB.fallback_font,HORIZONTAL_ALIGNMENT_LEFT)
	_label(value,Rect2(865,y,138,36),21,menu.ANIL,ThemeDB.fallback_font,HORIZONTAL_ALIGNMENT_RIGHT)

func _details(row: Dictionary) -> void:
	var heading := ""
	var name := ""
	var body := ""
	var card := {}
	if row.has("hint"):
		name = Loc.t("mg_how") if not row.has("game") else row.text
		body = row.hint
	elif row.has("levels"):
		card = row.levels[row.pick]
		name = card.foe
		if row.levels.size()>1:
			heading = Loc.t("mg_progress") % [row.pick+1,row.levels.size()]
			for d in [-1,1]:
				var c := LEFT.get_center() if d<0 else RIGHT.get_center()
				draw_colored_polygon(PackedVector2Array([c+Vector2(d*10,0),c+Vector2(-d*9,11),c+Vector2(-d*9,-11)]),menu.ANIL)
		elif card.has("match_data"):
			heading = Loc.t("mg_next")
			name = "Madridejos – "+String(card.match_data[3])
		elif card.has("shift_data"):
			heading = Loc.t("mg_daily")
			name = Loc.t("mg_shift")
		elif name!="":
			heading = Loc.t("mg_level") % 1
		else:
			name = row.text
			body = card.get("record",Loc.t("menu_coop"))
	else:
		return
	var f := ThemeDB.fallback_font
	_label(heading,Rect2(686,218,337,34),21,menu.MUTED,f)
	var width := 220 if row.has("left") and not row.has("hint") else 329
	_label(name,Rect2(FACTS.get_center().x-width*0.5,255,width,60),32,menu.ANIL,pen)
	draw_line(Vector2(704,332),Vector2(1005,332),Color("bcaa88"),1,true)
	if card.has("match_data"):
		_pair(341,"mg_bets",str(card.match_data[0]))
		_pair(377,"mg_won_bets",str(card.match_data[1]))
		_pair(413,"mg_balance",card.match_data[2])
	elif card.has("shift_data"):
		_pair(348,"mg_customers",card.shift_data[0])
		_pair(388,"mg_earnings",card.shift_data[1])
	elif card.has("scores"):
		_pair(348,"mg_wins",Loc.t("mg_ratio") % [card.scores[0],card.scores[1]])
		_pair(388,"mg_best",Loc.t("mg_points") % card.scores[2])
	else:
		_lines(body,Rect2(694,349,321,130))
	if hint_time>0 and row.has("hint"):
		draw_colored_polygon(Transform2D(0.0,Vector2(855,314))*menu.brush_stroke(192,0,0.5),menu.ALMAGRE)

func _draw() -> void:
	_label(menu._title.text,Rect2(290,101,700,73),53,menu.INK,pen)
	for i in menu._items.size():
		_row(i)
	_details(menu._items[menu.sel])
	if Touch.on:
		menu.draw_touch_close(self,CLOSE)
		if _can_play():
			_label(Loc.t("mg_play_btn")+"  ›",PLAY,34,Color("fffcef"),pen)
