extends "res://scripts/indice.gd"
## Paca's address book. The menu owns the actions, inventory and save state.
const Copy = preload("res://scripts/diario_textos.gd")
const WINE := Color("842438")
const GOLD := Color("ffdb88")
const PAPER := Color("fff7de")
const FACES := ["paca","josefa","loli","eusebio","anselmo","ramirez","maruja","venancio","dolores","genaro","kevin","alberto","chiki","vip","henry","luis","alcalde","katakumba","alcaldesa","nino_negro","diurno","nocturno","feliciano","tomasa","edmundo","javi","marciano","maxi","manuela","koke","fatima","pili","ezequiel","frank","foski","pochi","angelus","xandro","ecoletas","cuartos","solteron","divorciado","vasile","rufiano","lucia","estanquera","edut","juani"]
const SHOTS := {"plaza":"plaza","estacion":"estacion","cementerio":"camposanto","recress":"recress"}
const LETTERS := ["paca","eusebio","josefa","alberto","loli","maruja","henry","luis","vip"]
const BAR := Rect2(673,621,506,57)
var desk: Texture2D = load("res://assets/agenda/fondo.png")
var pieces: Texture2D = load("res://assets/agenda/piezas.png")
var skyline: Texture2D = load("res://assets/plano/dibujos.png")
var scene: Texture2D
var summary := ""
var help := ""
var show_trust := false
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
			for cell in item.grid:
				rows.append({"text":cell.name,"locked":not cell.got,"who":cell.id,"tex":cell.tex,"n":cell.n})
		elif item.get("plain",false):
			if tab in [0,1,2,5] and summary == "":
				summary = String(item.text).get_slice("  ·  ",0)
			else:
				help = item.text
	if tab == 0:
		# A callback is independent of meeting someone in person. Keep every
		# number even if the caller is still anonymous in the roster.
		for call_item in calls:
			var idx := rows.find_custom(func(r): return r.get("who") == call_item.caller and not r.locked and not r.has("call_back"))
			if idx >= 0:
				rows[idx].call_back = call_item["do"]
			else:
				rows.push_front({"text":call_item.text,"call_back":call_item["do"],"phone_only":true})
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

func handle(e: InputEvent) -> bool:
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

func _tap(p: Vector2) -> void:
	if p.distance_to(Vector2(1375,53)) < 42:
		menu.open("pause")
	elif Rect2(1214,101,200,576).has_point(p):
		_turn(floori((p.y-101)/72.0))
	elif Rect2(251,664,171,34).has_point(p):
		_scroll(scroll_y+3*row_height)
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
		call_focus = p.x >= BAR.get_center().x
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
	var tint := WINE if i == cursor else INK
	if i == cursor:
		strip.draw_rect(Rect2(105,y,473,76),Color("eac37f77"))
		strip.draw_rect(Rect2(105,y,5,76),WINE)
		_text("›",Rect2(548,y,28,75),29,WINE,heavy,false,false,strip)
	strip.draw_line(Vector2(105,y+75),Vector2(578,y+75),Color("84704b66"))
	var frame := Rect2(117,y+10,49,56)
	strip.draw_rect(Rect2(119,y+13,49,56),Color("62412144"))
	strip.draw_rect(frame,Color("fffdf2"))
	if tab in [0,2]:
		_face(strip,r,frame.grow(-3))
	elif r.get("logo") != null:
		strip.draw_texture_rect(r.logo,frame.grow(-3),false)
	else:
		_text("%03d" % r.number if r.has("number") else "%02d" % (i+1),frame,20,WINE,serif,false,false,strip)
	var value: String = r.get("amount","")
	if r.has("call_back"):
		value = "☎ "+Loc.t("ag_called")
	elif r.get("on",false):
		value = Loc.t("log_radio_on")
	elif r.get("following",false):
		value = "◆"
	elif r.get("n",0) > 1:
		value = "×%d" % r.n
	var space := 0 if value == "" else (126 if tab == 7 else 90)
	var title: String = r.get("headline",r.text)
	var long_title := title.length() > 25 or tab == 6
	_text(title,Rect2(181,y+5,364-space,65),20 if long_title else 25,tint,heavy if long_title else pen,true,true,strip)
	_text(value,Rect2(550-space,y+5,space,65),17,WINE,heavy,false,true,strip)

func _draw() -> void:
	if rows.is_empty():
		return
	_desk.paint(self,position/scale)
	draw_texture_rect(desk,Rect2(Vector2.ZERO,SIZE),false)
	_text(Loc.t("ag_title"),Rect2(163,84,358,56),38,WINE,pen)
	for k in range(sections.size()):
		var sel := k == tab
		var y := 104+k*72
		draw_texture_rect_region(pieces,Rect2(1214,y,198 if sel else 174,70),Rect2(1226 if sel else 1048,8+k*72,177,70))
		_text(labels[k],Rect2(1263 if sel else 1229,y+3,141,56),20,GOLD if sel else CREAM,heavy)
	_text(Loc.t(sections[tab]),Rect2(106,150,210,56),20,WINE,heavy,true)
	_text(summary,Rect2(324,151,251,54),18,BROWN,serif)
	_ribbon()
	if scroll_y+1 < maximum:
		draw_polyline(PackedVector2Array([Vector2(330,676),Vector2(342,687),Vector2(354,676)]),WINE,4,true)
	var r: Dictionary = rows[cursor]
	var heading: String = Loc.t("ag_paper") if tab == 6 else Loc.t(sections[tab])
	var badge := "N.º %02d" % r.get("number",cursor+1)
	if r.get("on",false):
		badge = Loc.t("log_radio_on")
	if r.has("issue"):
		badge = Loc.t("day_tag") % int(r.issue.get("day",0))
	_text(heading.to_upper(),Rect2(670,92,341,42),18,WINE,heavy,true)
	draw_rect(Rect2(1024,94,153,34),Color("f2dda7"))
	_text(badge,Rect2(1029,94,143,34),18,WINE,heavy)
	draw_line(Vector2(670,134),Vector2(1179,134),Color("b79873"))
	if r.has("empty"):
		_note(Loc.t("ag_empty"),help if tab == 6 else Loc.t("ag_empty"),326)
		return
	if tab != 6:
		_text(r.text,Rect2(671,140,504,65),39,INK,pen,true,true)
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
	draw_set_transform(Vector2(673,y),deg_to_rad(1))
	draw_texture_rect_region(pieces,Rect2(-6,-18,516,h+25),Rect2(470,684,516,154))
	_text(title.to_upper(),Rect2(30,8,444,28),16,WINE,heavy,true)
	_text(body,Rect2(30,35,453,h-44),23,INK,pen,true,true)
	draw_set_transform(Vector2.ZERO)

func _button(title: String, box: Rect2, tint: Color, focus := false) -> void:
	draw_rect(Rect2(box.position+Vector2(0,4),box.size),tint.darkened(.4))
	draw_rect(box,tint)
	draw_rect(box.grow(-5),GOLD if focus else Color("ffebb69e"),false,3 if focus else 1)
	_text(title,box.grow(-10),21,CREAM,heavy)

func _big(value: String) -> void:
	for y in [246,250,404,408]:
		draw_line(Vector2(679,y),Vector2(1171,y),Color("bb8753"),1)
	_text(value,Rect2(681,262,486,126),60,INK,pen,false,true)

func _folk(r: Dictionary) -> void:
	var call := r.has("call_back")
	if r.has("phone_only"):
		_big("☎")
		_note(Loc.t("ag_called"),r.text,449)
	else:
		draw_set_transform(Vector2(671,220),deg_to_rad(-4))
		draw_texture_rect_region(pieces,Rect2(-7,-16,220,251),Rect2(1179,678,220,251))
		_face(self,r,Rect2(9,9,166,204))
		draw_set_transform(Vector2.ZERO)
		_text(Loc.t("ag_area").to_upper(),Rect2(895,212,274,28),16,WINE,heavy,true)
		var where: String = r.get("area","")
		if r.locked:
			_text(r.lines[0],Rect2(895,245,275,133),26,INK,pen,true,true)
			_note(Loc.t("ag_note"),Loc.t("ag_unknown"),459)
		else:
			_text(where if where != "" else Loc.t("com_no_hint"),Rect2(895,240,278,55),23,INK,pen,true,true)
			if not r.kin.is_empty():
				_text(Loc.t("ag_kin").to_upper(),Rect2(895,295,280,25),16,WINE,heavy,true)
				_text(" · ".join(r.kin),Rect2(895,319,277,68),21,INK,pen,true,true)
			_text(Loc.t("ag_trust").to_upper(),Rect2(895,386,275,24),16,WINE,heavy,true)
			for k in range(5):
				var color := Color("ceb785")
				if r.gold:
					color = Color("c48c0f")
				elif roundi(r.trust*5) > k:
					color = Color("bb3643")
				_text("♥",Rect2(895+k*28,410,28,32),25,color,serif)
			_text(r.value_text+"/100",Rect2(1045,409,125,34),20,WINE,heavy,true)
			_text("ⓘ",Rect2(1141,386,30,30),20,WINE,serif)
			if show_trust:
				_note(Loc.t("ag_trust"),help,454,145)
			else:
				var key: String = r.who if r.who in LETTERS else ("gold" if r.gold else ("talk" if r.trust >= 0.25 else "hello"))
				_note(Loc.t("ag_note"),Loc.t("ag_"+key),459)
	if choosing:
		draw_rect(Rect2(677,566,502,45),PAPER)
		_text(Loc.t("ag_ask"),Rect2(679,567,498,40),20,WINE,heavy)
	if r.has("do"):
		var label: String = Loc.t("com_following" if r.get("following",false) else "ag_follow")
		_button(label,Rect2(673,621,247,57) if call else BAR,GREEN if r.get("following",false) else INK,choosing and not call_focus)
	if call:
		_button("☎ "+Loc.t("ag_call"),Rect2(932,621,247,57) if r.has("do") else BAR,WINE,choosing and call_focus)

func _place(r: Dictionary) -> void:
	draw_set_transform(Vector2(689,241),deg_to_rad(-2))
	draw_rect(Rect2(4,5,461,223),Color("52351544"))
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
	_note(Loc.t("log_gacha"),help,520,147)

func _radio(r: Dictionary) -> void:
	draw_texture_rect_region(pieces,Rect2(695,219,457,243),Rect2(0,674,457,243))
	var x := 746+350.0*(cursor+0.5)/rows.size()
	draw_line(Vector2(x,248),Vector2(x,304),Color("ef633d"),3)
	if r.logo:
		draw_rect(Rect2(878,326,94,83),PAPER)
		draw_texture_rect(r.logo,Rect2(886,328,78,78),false)
	_note(Loc.t("ag_songs"),r.sub,467,119)
	if songs.size() == 1:
		_text(songs[0],BAR,21,INK,serif,false,true)
	elif songs.size() > 1:
		var count := "%d / %d   " % [song_index+1,songs.size()]
		_button(count+songs[song_index]+"   ›",BAR,INK)

func _event(r: Dictionary) -> void:
	var lines: Array = r.lines
	draw_set_transform(Vector2(724,254),deg_to_rad(-3))
	draw_rect(Rect2(4,7,396,201),Color("4a31184d"))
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
	draw_rect(Rect2(4,5,491,421),Color("56351d55"))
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
	_button(Loc.t("ag_read"),BAR,WINE)

