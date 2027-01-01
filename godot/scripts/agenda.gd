extends "res://scripts/indice.gd"
## Paca's address book. The menu owns the actions, inventory and save state.
const Copy = preload("res://scripts/diario_textos.gd")
const WINE := Color("883044")
const FACES := ["paca","josefa","loli","eusebio","anselmo","ramirez","maruja","venancio","dolores","genaro","kevin","alberto","chiki","vip","henry","luis","alcalde","katakumba","alcaldesa","nino_negro","diurno","nocturno","feliciano","tomasa","edmundo","javi","marciano","maxi","manuela","koke","fatima","pili","ezequiel","frank","foski","pochi","angelus","xandro","ecoletas","cuartos","solteron","divorciado","vasile","rufiano","lucia","estanquera","edut","juani"]
const SHOTS := {"plaza":"plaza","estacion":"estacion","cementerio":"camposanto","recress":"recress"}
const LETTERS := ["paca","eusebio","josefa","alberto","loli","maruja","henry","luis","vip"]
const BAR := Rect2(673,621,506,57)
var pieces: Texture2D = load("res://assets/agenda/piezas.png")
var skyline: Texture2D = load("res://assets/plano/dibujos.png")
var scene: Texture2D
var summary := ""
var help := ""
var show_trust := false
var action_bar: Rect2:
	get: return Touch.before_back(self,BAR)
const Gifts = preload("res://scripts/regalos.gd")
const TASTE_BUTTON := Rect2(852,83,166,53)
var taste_page := -1
var choosing := false
var call_focus := false
var songs := PackedStringArray()
var song_index := 0
var day := ""

func _ready() -> void:
	list_rect = Rect2(105,208,473,456)
	track_rect = Rect2(588,208,14,456)
	row_height = 76
	super()

func _layout() -> void:
	super()
	if is_inside_tree() and not is_queued_for_deletion():
		foot.visible = tab==3 or not Touch.on

func display(page: Dictionary) -> void:
	tab = page.tab
	sections = page.sections
	labels = sections.map(func(k): return Loc.t(k).capitalize())
	day = page.sub
	rows = []
	var calls := []
	help = ""
	summary = ""
	jump = 0
	for item in page.items:
		if item.has("caller"):
			calls.append(item)
		elif item.has("card") or item.has("logo") or item.has("issue"):
			if item.get("on",false):
				jump = rows.size()
			rows.append(item)
		elif item.has("pairs"):
			for pair in item.pairs:
				rows.append({"text":pair[0],"amount":str(pair[1])})
		elif item.has("grid"):
			# Start on a figure the player owns. _restore keeps their last selection.
			jump = maxi(0,item.grid.find_custom(func(c): return c.got))
			for cell in item.grid:
				rows.append({"text":cell.name,"locked":not cell.got,"who":cell.id,"tex":cell.tex,"n":cell.n,"number":cell.number})
		elif item.get("plain",false):
			if tab in [0,1,2,5] and summary == "":
				summary = String(item.text).get_slice("  ·  ",0)
			else:
				help = item.text
	if tab == 0:
		# Reserve the card's action first. Other calls (e.g. Eusebio's harvest)
		# then keep their own phone row until the exhibition has enough guests.
		for row in rows:
			if row.has("invite"):
				row.call_back = row.invite
				row.call_label = "expo_dial"
		# A callback is independent of meeting someone in person. Keep every
		# number even if the caller is still anonymous in the roster.
		for call_item in calls:
			var idx := rows.find_custom(func(r): return r.get("who") == call_item.caller and not r.locked and not r.has("call_back"))
			if idx < 0:
				rows.push_front({"text":call_item.text,"phone_only":true})
				idx = 0
			rows[idx].call_back = call_item["do"]
			if call_item.has("call_tag"):
				rows[idx].call_tag = call_item.call_tag
				rows[idx].call_label = call_item.call_label
	elif tab == 6:
		for row in rows:
			row.headline = Copy.headline(row.issue)
	if rows.is_empty():
		rows.append({"text":Loc.t("ag_empty"),"empty":true})
	if summary == "":
		summary = day if tab in [4,7] else str(0 if rows[0].has("empty") else rows.size())
	_restore(page)
	if tab == 3:
		menu._rich_text(foot,help)
		foot.visible = true

func _select(i: int) -> void:
	super(i)
	taste_page = -1
	show_trust = false
	choosing = false
	call_focus = false
	scene = null
	var r: Dictionary = rows[cursor]
	var pic: String = SHOTS.get(r.get("field",""),"") if not r.get("locked",false) else ""
	if r.has("issue"):
		pic = Copy.NEWS[r.issue.id][1]
	if pic != "":
		scene = load("res://assets/diario/%s.png" % pic)
	songs = String(r.get("songs","")).split("  ·  ",false)
	song_index = 0

func _action() -> void:
	var r: Dictionary = rows[cursor]
	if tab == 3 and not songs.is_empty():
		song_index = (song_index+1)%songs.size()
		queue_redraw()
	elif r.has("call_back") and r.has("do") and not choosing:
		choosing = true
		queue_redraw()
	elif r.has("call_back") and (not r.has("do") or call_focus):
		r.call_back.call()
	elif r.has("do"):
		r["do"].call()
		if tab == 0 and menu.visible and menu.libreta == self:
			menu.rebuild()

func _toggle_tastes() -> void:
	taste_page = 0 if taste_page<0 else -1
	show_trust = false
	choosing = false
	queue_redraw()

func _taste_pages() -> int:
	var total := 1
	for group in rows[cursor].tastes.values():
		total = maxi(total,ceili(group.size()/2.0))
	return total

func _taste_turn(step: int) -> void:
	taste_page = posmod(taste_page+step,_taste_pages())
	queue_redraw()

func handle(e: InputEvent) -> bool:
	if tab==0 and rows[cursor].has("tastes"):
		if (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_G) or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_X):
			_toggle_tastes()
			return true
		if taste_page>=0:
			if e.is_action_pressed("m_back") or e.is_action_pressed("m_accept"):
				_toggle_tastes()
				return true
			if e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
				_taste_turn(-1 if e.is_action_pressed("m_left") else 1)
				return true
			if e is InputEventKey and e.keycode in [KEY_L,KEY_T]: return true
	if show_trust and (e.is_action_pressed("m_back") or e.is_action_pressed("m_accept")):
		show_trust = false
		queue_redraw()
		return true
	if tab == 0 and rows[cursor].has("trust") and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_T:
		show_trust = not show_trust
		queue_redraw()
		return true
	if choosing:
		if e.is_action_pressed("m_back"):
			choosing = false
			queue_redraw()
			return true
		if e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
			call_focus = not call_focus
			queue_redraw()
			return true
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_L and rows[cursor].has("call_back"):
		rows[cursor].call_back.call()
		return true
	return super(e)

# Leave the book and its pages in place. Space the tabs above Accept
# when the button would otherwise take the last tab's tap.
func _tab_step() -> float:
	if Touch.on and not sections.is_empty():
		var corner := get_global_transform().affine_inverse() * (Touch._size() - Touch.MENU_CLEARANCES[1] - Vector2.ONE * 6.0)
		if corner.x < 1414:
			return clampf((corner.y-101)/sections.size(), 48.0, 72.0)
	return 72.0

func _tap(p: Vector2) -> void:
	if _close_hit(p,Vector2(1375,53)):
		menu.open("pause")
	elif Rect2(1214,101,200,sections.size()*_tab_step()).has_point(p):
		_turn(floori((p.y-101)/_tab_step()))
	elif Rect2(251,664,171,34).has_point(p):
		_scroll(scroll_y+3*row_height)
	elif tab==0 and rows[cursor].has("tastes") and TASTE_BUTTON.has_point(p):
		_toggle_tastes()
	elif taste_page>=0 and p.x>650:
		if BAR.grow(6).has_point(p):
			if _taste_pages()>1: _taste_turn(-1 if p.x<action_bar.get_center().x else 1)
			else: _toggle_tastes()
	elif tab == 0 and rows[cursor].has("trust") and Rect2(879,383,306,65).has_point(p):
		show_trust = not show_trust
		queue_redraw()
	elif tab == 2 and not rows[0].has("empty") and Rect2(669,209,514,290).has_point(p):
		var idx := floori(cursor/8.0)*8 + floori((p.x-669)/128.5) + 4*floori((p.y-209)/145.0)
		if idx < rows.size():
			_select(idx)
	elif BAR.grow(6).has_point(p):
		var r: Dictionary = rows[cursor]
		choosing = r.has("call_back") and r.has("do")
		call_focus = p.x >= action_bar.get_center().x
		_action()
	else:
		super(p)

func _face(c: Control, r: Dictionary, box: Rect2) -> void:
	var k := FACES.find(r.get("who",""))
	var texture: Texture2D = r.get("tex")
	if r.get("locked",false) or (k < 0 and texture == null):
		var shade := Color("423832")
		c.draw_circle(box.position+box.size*Vector2(.5,.4),box.size.x*.37,shade,true,-1,true)
		var lower := PackedVector2Array()
		for f in [Vector2(.08,.98),Vector2(.14,.81),Vector2(.5,.62),Vector2(.86,.81),Vector2(.92,.98)]:
			lower.append(box.position+box.size*f)
		c.draw_colored_polygon(lower,shade)
	elif k >= 0 and (tab != 2 or texture == null):
		c.draw_texture_rect_region(pieces,box,Rect2(k%10*104,floori(k/10.0)*128,100,123))
	else:
		c.draw_texture_rect(texture,box,false)

func _row(i: int) -> void:
	var r: Dictionary = rows[i]
	var y := 208+76*i
	strip.draw_line(Vector2(105,y+75),Vector2(578,y+75),Color("dbcdb687"))
	var frame := Rect2(111,y+9,48,58)
	if tab in [0,2]:
		_face(strip,r,frame)
	elif r.get("logo") != null:
		strip.draw_texture_rect(r.logo,frame,false)
	else:
		_text("%03d" % r.number if r.has("number") else "%02d" % (i+1),frame,18,menu.MUTED,sans,false,false,strip)
	_row_dot(i, Vector2(158,y+14))
	var value: String = r.get("amount","")
	if r.has("call_back") and r.get("call_label","")!="expo_dial":
		value = "☎ "+Loc.t(r.get("call_tag","ag_called"))
	elif r.get("on",false):
		value = Loc.t("log_radio_on")
	elif r.get("following",false):
		value = "◆"
	elif r.get("n",0) > 1:
		value = "×%d" % r.n
	var space := 0 if value == "" else (132 if tab == 7 else 100)
	var title: String = r.get("headline",r.text)
	var long_title := title.length()>25 or tab==6
	var font: Font = sans if long_title else pen
	if Loc.lang=="ja" and Loc.cjk!=null:
		font = Loc.cjk
	var px := 20 if long_title else 27
	var label := Rect2(178,y+4,388-space,66)
	var w := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if i==cursor:
		var under := Vector2(label.position.x+minf(label.size.x,w)/2,y+(68 if w>label.size.x else 56))
		var brush: PackedVector2Array = menu.brush_stroke(minf(label.size.x,w)+10,0,0.55)
		strip.draw_colored_polygon(Transform2D(menu.LEAN,under)*brush,menu.ALMAGRE)
	_text(title,label,px,BLUE if i==cursor else TEXT,font,true,true,strip)
	_text(value,Rect2(574-space,y+5,space,65),17,WINE,sans,false,true,strip)

func _sprig(at: Vector2, mirror: float) -> void:
	draw_set_transform(at,0,Vector2(mirror,1))
	var green := Color("63794c")
	draw_polyline(PackedVector2Array([Vector2(24,18),Vector2(3,10),Vector2(-5,0),Vector2(-9,-12)]),green,2,true)
	draw_line(Vector2(7,11),Vector2(18,-4),green,2,true)
	for pos in [Vector2(-7,9),Vector2(-16,-1),Vector2(5,-3),Vector2(19,5)]:
		draw_colored_polygon(PackedVector2Array([pos+Vector2(-7,3),pos+Vector2(-3,-3),pos+Vector2(6,-3),pos+Vector2(3,2)]),green)
	for k in 5:
		draw_circle(Vector2(-9,-12)+Vector2.UP.rotated(k*TAU/5)*7,5.5,RED,true,-1,true)
	draw_circle(Vector2(-9,-12),4,Color("edb943"),true,-1,true)
	draw_circle(Vector2(18,-5),5,Color("c85a42"),true,-1,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _book() -> void:
	_draw_book_base()
	_rounded(Rect2(51,50,1189,680),Color("54233233"),20)
	_rounded(Rect2(48,44,1189,680),WINE,20)
	for x in [57,1228]:
		draw_dashed_line(Vector2(x,62),Vector2(x,706),Color("dba89b"),2,6)
	for y in [53,715]:
		draw_dashed_line(Vector2(65,y),Vector2(1220,y),Color("dba89b"),2,6)
	var step := _tab_step()
	for k in sections.size():
		var sel := k==tab
		var box := Rect2(1195+(16 if sel else 0),104+k*step,199,step-8)
		_rounded(Rect2(box.position+Vector2(0,2),box.size),Color("65403126"),8)
		_rounded(box,BLUE if sel else Color("f1e4c9"),8)
		_text(labels[k],box.grow_individual(-33,0,-8,0),24,PAPER if sel else TEXT,pen)
		_tab_dot(k, box.position + Vector2(box.size.x - 7, 7))
	draw_rect(Rect2(72,693,1142,14),Color("d4bd9b"))
	draw_rect(Rect2(72,704,1142,4),Color("fbefd5"))
	_rounded(Rect2(71,63,552,637),PAPER,10)
	_rounded(Rect2(623,63,591,637),PAPER,10)
	draw_dashed_line(Vector2(623,74),Vector2(623,696),Color("c1a17f"),1.8,5)
	draw_colored_polygon(PackedVector2Array([Vector2(123,696),Vector2(153,696),Vector2(153,749),Vector2(138,736),Vector2(123,749)]),menu.ALMAGRE)
	_draw_close(Vector2(1375,53),WINE)
	_sprig(Vector2(139,111),1)
	_sprig(Vector2(542,111),-1)
	_text(Loc.t("ag_title"),Rect2(166,82,349,55),37,WINE,pen)
	draw_line(Vector2(106,141),Vector2(578,141),Color("cca595"))
	_text(Loc.t(sections[tab]),Rect2(106,150,210,56),18,LABEL,sans,true)
	_text(summary,Rect2(319,151,257,54),18,menu.MUTED,sans)
	_ribbon()
	if scroll_y+1 < maximum:
		draw_polyline(PackedVector2Array([Vector2(330,676),Vector2(342,687),Vector2(354,676)]),BLUE,4,true)

func _draw() -> void:
	if rows.is_empty():
		return
	_book()
	var r: Dictionary = rows[cursor]
	var heading: String = Loc.t("ag_paper") if tab == 6 else Loc.t(sections[tab])
	var badge := "N.º %02d" % r.get("number",cursor+1)
	if tab==2 and r.get("number",-1)==0: badge = "N.º 000"
	if r.get("on",false):
		badge = Loc.t("log_radio_on")
	if r.has("issue"):
		badge = Loc.t("day_tag") % int(r.issue.get("day",0))
	_text(heading,Rect2(670,92,341,42),17,LABEL,sans,true)
	_text(badge,Rect2(1029,94,143,34),18,menu.MUTED,sans)
	draw_line(Vector2(670,141),Vector2(1179,141),RULE)
	if r.has("empty"):
		_note(Loc.t("ag_empty"),help if tab == 6 else Loc.t("ag_empty"),326)
		return
	if tab != 6:
		_text(r.text,Rect2(671,140,504,65),39,BLUE,pen,true,true)
	match tab:
		0: _folk(r)
		1: _place(r)
		2: _collection()
		3: _radio(r)
		4: _event(r)
		5: _tale(r)
		6: _news(r)
		7:
			_big(r.amount)
			_note(Loc.t("ag_notes"),Loc.t("ag_tally"),458)

func _note(title: String, body: String, y: int, h := 138) -> void:
	_text(title,Rect2(673,y+1,506,30),17,LABEL,sans,true)
	# Rule the paper according to the final size of the handwriting.
	var f: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else pen
	var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var px := 23
	var end_y := mini(y+h,564) if choosing else y+h
	while px>12 and f.get_multiline_string_size(body,HORIZONTAL_ALIGNMENT_LEFT,506,px,-1,flags).y > end_y-y-34:
		px -= 1
	var baseline := y+34+f.get_ascent(px)
	var rule := baseline+5
	while rule<end_y+2:
		draw_line(Vector2(673,rule),Vector2(1179,rule),Color("6480aa40"))
		rule += f.get_height(px)
	draw_multiline_string(f,Vector2(673,baseline),body,HORIZONTAL_ALIGNMENT_LEFT,506,px,-1,NOTE,flags)

func _button(title: String, box: Rect2, tint: Color, focus := false) -> void:
	draw_line(box.position,Vector2(box.end.x,box.position.y),RULE)
	_text(title,box.grow(-5),24,BLUE if tint==INK else tint,pen)
	if focus:
		draw_colored_polygon(Transform2D(menu.LEAN,box.get_center()+Vector2(0,20))*menu.brush_stroke(box.size.x-20,0,0.5),menu.ALMAGRE)

func _big(value: String) -> void:
	for y in [248,406]:
		draw_line(Vector2(679,y),Vector2(1171,y),Color("bb8753"),1)
	_text(value,Rect2(681,262,486,126),60,INK,pen,false,true)

func _tastes(r: Dictionary) -> void:
	_text(Loc.t("rg_day" if r.gift_today else "rg_limit"),Rect2(673,204,506,38),22,WINE,pen,true)
	var empty := true
	var y := 249
	for tier in Gifts.TASTE_TIERS:
		var group: Array = r.tastes[tier]
		var first := 2*taste_page
		var detail := "???" if group.is_empty() else " · ".join(group.slice(first,first+2))
		if not group.is_empty(): empty = false
		draw_line(Vector2(671,y),Vector2(1178,y),RULE)
		_text(Gifts.label(tier),Rect2(674,y,160,90),20,BLUE if tier<3 else WINE,sans,true)
		_text(detail if detail!="" else "—",Rect2(840,y,336,90),24,TEXT if not group.is_empty() else menu.MUTED,pen,true,true)
		y += 90
	var pages := _taste_pages()
	if empty:
		_text(Loc.t("rg_empty"),action_bar,18,LABEL,sans,true,true)
	elif pages==1:
		_button(Loc.t("rg_card"),action_bar,INK)
	else:
		_button("‹          %d / %d          ›" % [taste_page+1,pages],action_bar,INK)

func _folk(r: Dictionary) -> void:
	if r.has("tastes"):
		var key := "" if Touch.on else ((Controls.pad_label("x") if Controls.pad else "G")+" · ")
		draw_rect(TASTE_BUTTON.grow(-3),WINE)
		_text(key+Loc.t("rg_card" if taste_page>=0 else "rg_tastes"),TASTE_BUTTON.grow(-7),23,Color("fffef6"),pen)
		if taste_page>=0:
			_tastes(r)
			return
	var call := r.has("call_back")
	if r.has("phone_only"):
		_big("☎")
		_note(Loc.t(r.get("call_tag","ag_called")),r.text,449)
	else:
		draw_set_transform(Vector2(671,220),deg_to_rad(-2))
		draw_rect(Rect2(2,4,184,222),Color("b3956633"))
		draw_rect(Rect2(0,0,184,222).grow(1.5),RULE)
		draw_rect(Rect2(0,0,184,222),Color("fffef6"))
		draw_rect(Rect2(58,-7,68,17),Color("dfc795ac"))
		_face(self,r,Rect2(9,9,166,204))
		draw_set_transform(Vector2.ZERO)
		_text(Loc.t("ag_area"),Rect2(895,212,274,28),17,LABEL,sans,true)
		var where: String = r.get("area","")
		if r.locked:
			_text(r.lines[0],Rect2(895,245,275,133),26,TEXT,pen,true,true)
			_note(Loc.t("ag_note"),Loc.t("ag_unknown"),459)
		else:
			_text(where if where != "" else Loc.t("com_no_hint"),Rect2(895,240,278,55),23,TEXT,pen,true,true)
			if not r.kin.is_empty():
				_text(Loc.t("ag_kin"),Rect2(895,295,280,25),17,LABEL,sans,true)
				_text(" · ".join(r.kin),Rect2(895,319,277,68),21,TEXT,pen,true,true)
			var rank: String = Loc.t("amistad_niveles")[int(r.get("bond",0))]
			_text(Loc.t("ag_trust")+" · "+rank,Rect2(895,386,244,24),17,LABEL,sans,true)
			for k in range(5):
				var color := Color("ceb785")
				if r.gold:
					color = Color("c48c0f")
				elif roundi(r.trust*5) > k:
					color = Color("bb3643")
				_text("♥",Rect2(895+k*28,410,28,32),25,color,serif)
			_text(r.value_text+"/100",Rect2(1045,409,125,34),19,WINE,sans,true)
			_text("ⓘ",Rect2(1141,386,30,30),20,WINE,sans)
			if show_trust:
				_note(Loc.t("ag_trust"),help,454,145)
			elif r.get("questions","")!="":
				_note(Loc.t("an_title"),r.questions,459)
			elif r.get("confidence_note","")!="":
				_note(Loc.t("amistad_titulo"),r.confidence_note,459)
			else:
				var key: String = r.who if r.who in LETTERS else ("gold" if r.gold else ("talk" if r.trust >= 0.25 else "hello"))
				_note(Loc.t("ag_note"),Loc.t("ag_"+key),459)
	if choosing:
		draw_rect(Rect2(677,566,502,45),PAPER)
		_text(Loc.t("ag_ask"),Rect2(679,567,498,40),20,WINE,heavy)
	var bar := action_bar
	var half := (bar.size.x - 12) * 0.5
	if r.has("do"):
		var label: String = Loc.t("com_following" if r.get("following",false) else "ag_follow")
		_button(label,Rect2(bar.position,Vector2(half,bar.size.y)) if call else bar,GREEN if r.get("following",false) else INK,choosing and not call_focus)
	if call:
		_button("☎ "+Loc.t(r.get("call_label","ag_call")),Rect2(bar.get_center().x+6,bar.position.y,half,bar.size.y) if r.has("do") else bar,WINE,choosing and call_focus)

func _place(r: Dictionary) -> void:
	draw_set_transform(Vector2(689,241),deg_to_rad(-2))
	draw_rect(Rect2(2,3,461,223),Color("52351524"))
	draw_rect(Rect2(0,0,461,223),Color("fffefa"))
	var box := Rect2(9,9,443,205)
	if r.locked:
		_text("?",box,93,BROWN,pen)
	elif scene != null:
		draw_texture_rect(scene,box,false)
	elif r.field == "bridge":
		draw_texture_rect_region(load("res://assets/libreta/piezas.png"),box,Rect2(0,38,490,227))
	else:
		draw_rect(box,Color("f8eccb"))
		draw_texture_rect_region(skyline,Rect2(18,39,425,126),Rect2(0,0,640,190))
	draw_rect(Rect2(172,-11,123,24),Color("d4ac66a8"))
	draw_set_transform(Vector2.ZERO)
	var near: String = Loc.t("ag_near") % r.lines[0] if r.lines[0] != "" else Loc.t("com_place_how")
	_note(Loc.t("ag_area"),near,502)

func _collection() -> void:
	var first := floori(cursor/8.0)*8
	for i in range(first,mini(first+8,rows.size())):
		var r: Dictionary = rows[i]
		var frame := Rect2(677+128*(i%4),215+144*floori((i-first)/4.0),110,131)
		draw_rect(frame,Color("fffef8"))
		draw_rect(frame,WINE if i == cursor else Color("caa568"),false,4 if i == cursor else 1)
		_face(self,r,frame.grow(-6))
		if r.n > 1:
			var corner := Rect2(frame.end-Vector2(45,28),Vector2(45,28))
			draw_rect(corner,INK)
			_text("×%d" % r.n,corner,17,CREAM,heavy)
	var entry := _collection_note(rows[cursor])
	_note(Loc.t(entry[0]),entry[1],520,147)

# The album borrows a public quip, never a secret or a record of trust.
# The Heredia and Ruz families use conversations instead of single lines.
const FIRST_LINE := ["paca","venancio","ramirez","nocturno","vasile","edut","julito","izan_pre",
	"ruben_macros","toni_pato","asuncion","saturnino","gachitas","viuda","tiburcia","reparto_toti",
	"reparto_miguelangel","primo","maite","nuria","salva","chechu","gaseosas","chema","moda_gruta_juanma","moda_gruta_josemi","moda_tinf_barberia","boyo"]

func _collection_note(row: Dictionary) -> Array:
	if help != "":
		return ["gacha_start",help]
	if row.locked:
		return ["ag_note",Loc.t("gacha_missing")]
	var key := "amistad_voz_"+String(row.who)
	var line: String
	if row.who=="eufrasia":
		line = Loc.t("gacha_eufrasia")
	elif row.who in preload("res://scripts/amistad.gd").DOGS:
		line = Loc.t("gacha_dog" if row.who=="rodolfo" else "gacha_croqueta")
	elif Loc.TX.has(key):
		line = Loc.t(key)[0 if row.who in FIRST_LINE else 1]
	else:
		line = Loc.t("amistad_"+row.who)[0][0]
	return ["gacha_quote","「"+line+"」" if Loc.lang=="ja" else "«"+line+"»"]

func _radio(r: Dictionary) -> void:
	_rounded(Rect2(707,224,435,225),Color("925840"),12)
	draw_rect(Rect2(725,240,399,66),Color("332321"))
	for i in 41:
		var at := 740+i*9.2
		draw_line(Vector2(at,302),Vector2(at,286 if i%4==0 else 295),Color("dfa96b"),1.5)
	for i in 6:
		_text(str(88+i*4),Rect2(728+i*69,245,46,31),18,PAPER,sans)
	draw_rect(Rect2(725,319,399,112),Color("c78d59"))
	for at in [796,1052]:
		draw_circle(Vector2(at,375),34,Color("55382a"),true,-1,true)
	var x := 746+350.0*(cursor+0.5)/rows.size()
	draw_line(Vector2(x,248),Vector2(x,304),Color("ef633d"),3)
	if r.logo:
		draw_rect(Rect2(878,326,94,83),PAPER)
		draw_texture_rect(r.logo,Rect2(886,328,78,78),false)
	_note(Loc.t("ag_songs"),r.sub,467,119)
	if songs.size() == 1:
		_text(songs[0],action_bar,21,INK,serif,false,true)
	elif songs.size() > 1:
		var count := "%d / %d   " % [song_index+1,songs.size()]
		_button(count+songs[song_index]+"   ›",action_bar,INK)

func _event(r: Dictionary) -> void:
	var lines: Array = r.lines
	draw_set_transform(Vector2(724,254),deg_to_rad(-3))
	draw_rect(Rect2(0,0,396,201).grow(1),RULE)
	draw_rect(Rect2(0,0,396,201),Color("fffdf0"))
	draw_rect(Rect2(0,0,396,56),WINE)
	_text(lines[0] if not lines.is_empty() else day,Rect2(10,0,376,56),22,CREAM,heavy)
	_text(lines[1] if lines.size()>1 else r.text,Rect2(12,65,372,124),36,INK,pen,false,true)
	draw_set_transform(Vector2.ZERO)
	_note(Loc.t("booklet_note")," ".join(lines.slice(2)) if lines.size()>2 else help,493,152)

func _tale(r: Dictionary) -> void:
	draw_texture_rect_region(skyline,Rect2(725,242,391,116),Rect2(0,0,640,190))
	_note(Loc.t("ag_tales"),Loc.t("com_motes_how") if r.locked else r.lines[0],392,247)

func _news(r: Dictionary) -> void:
	draw_set_transform(Vector2(675,162),deg_to_rad(-1))
	draw_rect(Rect2(0,0,491,421).grow(1.5),RULE)
	draw_rect(Rect2(0,0,491,421),Color("fffae9"))
	draw_texture_rect_region(pieces,Rect2(61,1,365,79),Rect2(490,850,455,80))
	for y in [84,88,119,123]:
		draw_line(Vector2(17,y),Vector2(474,y),WINE)
	_text("MADRIDEJOS   ·   LA MANCHA    ◆    N.º %03d" % r.number,Rect2(19,87,452,34),16,WINE,serif)
	_text(r.headline.to_upper(),Rect2(19,129,452,85),28,Color("332717"),heavy,true,true)
	if scene:
		var tint := Color("ac9c90") if Copy.failed(r.issue.id) else Color.WHITE
		draw_texture_rect(scene,Rect2(18,218,455,182),false,tint)
	draw_set_transform(Vector2.ZERO)
	_button(Loc.t("ag_read"),action_bar,WINE)

