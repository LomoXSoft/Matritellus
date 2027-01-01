extends "res://scripts/indice.gd"
## Mission book. Keep cursor positions only while this spread is open.
const Inventory = preload("res://scripts/inventario.gd")
const FACES := ["alberto","paca","maruja","josefa","luis","henry","chiki","vip","alcalde","edmundo","koke","faenas","cuartos","juani","eusebio","xandro","ecoletas"]
# Mission id -> photograph (or object from the bag), portrait.
const SCRAPS := {
	"aceite":["aceite","paca"], "velatorio":["camposanto","maruja"], "movil":["movil","josefa"],
	"puente":["puente","alberto"], "herencia":["casa","paca"], "vizum":["movil_propio","josefa"],
	"koke":["plaza","koke"], "xandro":["plaza","xandro"], "eco":["bolsas","ecoletas"],
	"estacion":["estacion","alberto"], "juani":["camposanto","juani"], "careta":["plaza","eusebio"],
	"trapos":["casa","maruja"], "mazo":["agenda","josefa"], "sintrom":["sintrom","paca"], "archivo":["archivo","maruja"], "olivas":["olivas","eusebio"], "autos":["autos","koke"], "coartadas":["plaza","alcalde"], "rosco":["archivo","paca"], "descansemos":["plaza","maruja"], "cierre":["casa","paca"],
	"sencillo":["agenda",""],
	"nadie":["agenda",""],
	"asuntos":["agenda",""],
	"menu":["kebab","josefa"], "luis":["botella","luis"], "recress":["recress","alberto"],
	"ajedrez":["plaza","alcalde"], "jamon":["jamon",""], "bragas":["bragas","josefa"],
	"recao":["movil_propio",""], "trabajos":["plaza","faenas"], "casa":["casa","edmundo"],
	"pintadas":["spray","chiki"], "azafran":["azafran",""], "mg_box":["plaza","vip"],
	"mg_jamon":["motin","henry"], "mg_ajedrez":["plaza","alcalde"], "mg_kokas":["plaza","koke"],
	"mg_apuestas":["plaza","cuartos"], "mg_xandro":["plaza","xandro"]
}
const STAMPS := {"active":"log_now","done":"booklet_done","open":"booklet_pending","again":"booklet_again","ongoing":"booklet_bg","locked":"log_closed","play":"booklet_open"}
const ACTION := Rect2(808,606,464,53)
const OLIVE := Color("41624b")
const TAB_X := 285
const TAB_STEP := 220
const CLOSE := Vector2(1383,40)
var art: Texture2D = load("res://assets/libreta/piezas.png")
var objects: Texture2D = load("res://assets/morral/piezas.png")
var logo: Texture2D = load("res://assets/noche/logo.png")
var photo: Texture2D
var aside := ""

func display(page: Dictionary) -> void:
	tab = page.tab
	sections = page.sections
	labels = [Loc.t("booklet_story"),Loc.t("booklet_side"),Loc.t("booklet_bg"),Loc.t("log_games").capitalize()]
	rows = page.cards.duplicate()
	aside = ""
	if not rows.is_empty() and rows.size() <= 3 and page.tips.size() == 1:
		aside = page.tips[0]
	else:
		for hint in page.tips:
			var heading: String = Loc.t("booklet_tips")
			if page.tips.size() > 1:
				heading += "  ·  " + hint.left(34) + ("…" if hint.length() > 34 else "")
			rows.append({"id":"tip","title":heading,"state":"tip","note":hint})
	if rows.is_empty():
		rows.append({"id":"","title":"???","state":"locked","note":Loc.t("booklet_future")})
	jump = rows.find_custom(func(r): return r.state == "active")
	if jump < 0:
		jump = maxi(0,rows.find_custom(func(r): return r.state in ["open","ongoing","again","play"]))
	_restore(page)

func _select(i: int) -> void:
	super(i)
	var pic: String = SCRAPS.get(rows[cursor].id,[""])[0]
	if rows[cursor].id=="mazo" and rows[cursor].state=="done":
		pic = "costura"
	if rows[cursor].id=="asuntos" and rows[cursor].state=="done":
		pic = "asuntos"
	photo = null
	if pic != "" and pic != "puente" and not pic in Inventory.ART:
		photo = load("res://assets/diario/%s.png" % pic)
	queue_redraw()

func _tap(p: Vector2) -> void:
	if _close_hit(p,CLOSE):
		menu.open("pause")
	elif Rect2(TAB_X,10,4*TAB_STEP,79).has_point(p):
		_turn(floori((p.x-TAB_X)/TAB_STEP))
	elif list_rect.has_point(p):
		super(p)
	elif Rect2(462,615,206,74).has_point(p):
		_select(jump)
	elif Rect2(238,615,180,74).has_point(p):
		_scroll(scroll_y+(-row_height*3 if p.x<328 else row_height*3))
	elif ACTION.grow(6).has_point(p):
		_action()

func _piece(src: Rect2, dst: Rect2) -> void:
	draw_texture_rect_region(art,dst,src)

func _notebook() -> void:
	_draw_book_base()
	_rounded(Rect2(90,79,1266,654),Color("30443633"),17)
	_rounded(Rect2(87,73,1266,654),OLIVE,17)
	for x in [96,1344]:
		draw_dashed_line(Vector2(x,90),Vector2(x,710),Color("b7c8a9"),2,6)
	for y in [82,718]:
		draw_dashed_line(Vector2(105,y),Vector2(1335,y),Color("b7c8a9"),2,6)
	for k in sections.size():
		var active := k==tab
		var y := 18 if active else 27
		var x := TAB_X+k*TAB_STEP
		_rounded(Rect2(x,y,210,100-y),BLUE if active else Color("f1e4c9"),9)
		_text(labels[k],Rect2(x+8,y,194,88-y),25,PAPER if active else TEXT,pen)
		_tab_dot(k, Vector2(x+201,y+8))
	draw_rect(Rect2(104,692,1232,11),Color("d4bd9b"))
	draw_rect(Rect2(104,702,1232,3),Color("fbefd5"))
	for x in [104,720]:
		_rounded(Rect2(x,88,616,610),PAPER,9)
	var grid := Color("6586b41a")
	for x in range(124,1336,20):
		draw_line(Vector2(x,88),Vector2(x,698),grid)
	for y in range(98,698,20):
		draw_line(Vector2(104,y),Vector2(1336,y),grid)
	draw_line(Vector2(172,88),Vector2(172,698),Color("b0452a59"))
	draw_line(Vector2(720,94),Vector2(720,693),Color("c8bda2"),2)
	for i in 12:
		var y := 128+i*48
		var a := Vector2(694,y+1)
		var b := Vector2(746,y-1)
		draw_circle(a,7,Color("67563e"),true,-1,true)
		draw_circle(b,7,Color("67563e"),true,-1,true)
		draw_line(a,b,Color("ac9774"),8,true)
	draw_colored_polygon(PackedVector2Array([Vector2(207,691),Vector2(237,691),Vector2(237,742),Vector2(222,730),Vector2(207,742)]),menu.ALMAGRE)
	_draw_close(CLOSE,OLIVE)

func _draw() -> void:
	if rows.is_empty():
		return
	_notebook()
	_text(Loc.t("booklet_title"),Rect2(178,103,480,63),41,OLIVE,pen)
	draw_line(Vector2(185,183),Vector2(662,183),RULE)
	_text(labels[tab].to_upper(),Rect2(185,184,235,40),17,LABEL,sans,true)
	var count := rows.filter(func(r): return r.state=="done").size()
	var summary := "%s  %d" % [Loc.t("booklet_count"),count] if tab<2 else "%d / %d" % [cursor+1,rows.size()]
	_text(summary,Rect2(460,184,195,40),18,menu.MUTED,sans)
	if aside != "":
		_text(Loc.t("booklet_tips"),Rect2(197,455,428,34),18,LABEL,sans,true)
		_text(aside,Rect2(197,490,428,103),22,NOTE,pen,true,true)
	_ribbon()
	if maximum > 0:
		for dir in [-1,1]:
			if (dir < 0 and scroll_y > 0) or (dir > 0 and scroll_y < maximum):
				var mid := Vector2(328+dir*45,648)
				draw_polyline(PackedVector2Array([mid+Vector2(-13,-dir*6),mid+Vector2(0,dir*6),mid+Vector2(13,-dir*6)]),BLUE,4,true)
	var key := "booklet_jump" if rows[jump].state == "active" else "booklet_first"
	_text(Loc.t(key),Rect2(464,623,198,54),26,BLUE,pen)
	_detail(rows[cursor])

func _row(i: int) -> void:
	var y := 229+i*63
	var row: Dictionary = rows[i]
	var tint := TEXT
	var p := Vector2(153,y+30)
	match row.state:
		"active":
			strip.draw_circle(p,13,RED,false,3,true)
			strip.draw_circle(p,6,RED)
		"done","open":
			strip.draw_rect(Rect2(p-Vector2(13,13),Vector2(26,26)),INK,false,2)
			if row.state == "done":
				strip.draw_polyline(PackedVector2Array([p+Vector2(-9,-5),p+Vector2(1,8),p+Vector2(20,-16)]),GREEN,4,true)
				tint = Color("767467")
		"locked":
			tint = Color("796c5c")
			strip.draw_arc(p,7,PI,TAU,20,tint,3,true)
			strip.draw_rect(Rect2(p.x-10,p.y,20,16),tint)
			strip.draw_circle(p+Vector2(0,7),2,CREAM)
		_:
			_text({"play":"▶","tip":"✎"}.get(row.state,"↻"),Rect2(130,y,46,61),29,BLUE if row.state=="play" else OLIVE,sans,false,false,strip)
	_row_dot(i, Vector2(172,y+15))
	var font: Font = sans if row.state=="tip" else pen
	if Loc.lang=="ja" and Loc.cjk!=null:
		font = Loc.cjk
	var px := 19 if row.state=="tip" else 27
	var w := font.get_string_size(row.title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	while w>453 and px>12:
		px -= 1
		w = font.get_string_size(row.title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if cursor==i:
		tint = BLUE
		var brush: PackedVector2Array = menu.brush_stroke(w+16,0,0.55)
		strip.draw_colored_polygon(Transform2D(-0.02,Vector2(190+w*.5,y+52))*brush,menu.ALMAGRE)
	_text(row.title,Rect2(190,y,453,60),px,tint,font,true,false,strip)
	if row.state=="done":
		strip.draw_line(Vector2(186,y+35),Vector2(194+w,y+28),Color("857b65"),2,true)

func _detail(card: Dictionary) -> void:
	var stamp: String = Loc.t(STAMPS.get(card.state,"booklet_tips"))
	if card.state=="play" and not card.has("do"):
		stamp = Loc.t("booklet_pending")
	var tint := RED if card.state in ["active","open"] else (BROWN if card.state=="locked" else GREEN)
	_text("%s · Nº %02d" % [labels[tab].to_upper(),cursor+1],Rect2(790,112,300,42),17,LABEL,sans,true)
	_text(stamp,Rect2(1119,112,180,42),18,tint,sans)
	draw_line(Vector2(790,156),Vector2(1300,156),RULE)
	_text(card.title,Rect2(788,159,513,68),38,BLUE,pen,true,true)
	var art_keys: Array = SCRAPS.get(card.id,["agenda" if card.state == "tip" else "",""])
	_photo(art_keys[0],art_keys[1],card)
	_info(card,art_keys[1])
	_memo(card)

func _photo(pic: String, who: String, card: Dictionary) -> void:
	draw_set_transform(Vector2(781,245),deg_to_rad(-2))
	var frame := Rect2(0,0,265,210)
	draw_rect(Rect2(2,3,265,210),Color("b395662c"))
	draw_rect(frame.grow(1.5),RULE)
	draw_rect(frame,Color("fffdf2"))
	var box := Rect2(10,10,245,156)
	if card.get("photo") is Texture2D:
		draw_rect(box,Color("f1e6ce"))
		draw_texture_rect(card.photo,Rect2(69,10,126,156),false)
	elif pic == "puente":
		_piece(Rect2(0,0,490,312),box)
	elif photo:
		var w := photo.get_height()*box.size.aspect()
		draw_texture_rect_region(photo,box,Rect2((photo.get_width()-w)/2,0,w,photo.get_height()))
	else:
		draw_rect(box,Color("e4e6d9"))
		if pic == "":
			_text("?",box,93,BROWN,pen)
		else:
			draw_texture_rect_region(objects,Rect2(59,13,147,147),Inventory.art_region(pic))
	var portrait: bool = who != "" and (card.has("signed_count") or card.has("debt") or card.state == "play" or card.has("progress"))
	var caption: String = Loc.t("n_"+who) if portrait else card.title
	if card.id=="pili_diaria":
		caption = Loc.t("n_pili")
	if pic in Inventory.ART and pic != "agenda":
		caption = Loc.t("inv_n_"+pic)
	_text(caption,Rect2(15,166,152 if portrait else 234,43),23,TEXT,pen,true)
	draw_circle(Vector2(133,0),8,menu.ALMAGRE,true,-1,true)
	if portrait:
		draw_set_transform(Vector2(981,347),deg_to_rad(3))
		draw_rect(Rect2(0,0,85,103).grow(1.5),RULE)
		draw_rect(Rect2(0,0,85,103),Color.WHITE)
		var k := FACES.find(who)
		_piece(Rect2(500+k%9*104,floori(k/9.0)*130,100,123),Rect2(4,4,77,95))
	draw_set_transform(Vector2.ZERO)

func _info(card: Dictionary, who: String) -> void:
	draw_set_transform(Vector2(1075,238))
	var title := Rect2(10,10,214,34)
	if card.has("signed_count"):
		_text(Loc.t("inv_n_firmas").to_upper(),title,17,LABEL,sans)
		for i in range(card.need):
			var x := 68 if i == 4 else 14+i%2*104
			var y := 42+floori(i/2.0)*36
			draw_dashed_line(Vector2(x,y+30),Vector2(x+95,y+30),BROWN,1,5)
			if i < card.signed_count:
				_piece(Rect2(926+i%5*90,430,78,35),Rect2(x+6,y,78,35))
		_text(Loc.t("booklet_signed") % [card.signed_count,card.need],Rect2(8,153,218,49),24,RED,pen)
	elif card.has("debt"):
		_text(Loc.t("booklet_debt").to_upper(),title,17,LABEL,sans)
		_text(card.debt,Rect2(12,48,210,77),42,INK,pen)
		_text(Loc.t("n_edmundo"),Rect2(10,128,214,58),23,BROWN,pen)
	elif card.has("progress"):
		_text(Loc.t("booklet_who").to_upper() if card.id=="pili_diaria" else card.title.to_upper(),title,17,LABEL,sans)
		_text(card.progress,Rect2(12,44,210,154),26,INK,pen,false,true)
	elif card.state == "play":
		_text(Loc.t("booklet_record").to_upper(),title,17,LABEL,sans)
		_text(card.get("record",card.title),Rect2(15,44,204,154),21,TEXT,sans,false,true)
	else:
		_text(Loc.t("booklet_who" if who != "" else "booklet_tips").to_upper(),title,17,LABEL,sans)
		if who != "":
			var k := FACES.find(who)
			_piece(Rect2(500+k%9*104,floori(k/9.0)*130,100,123),Rect2(76,45,82,101))
		_text(Loc.t("n_"+who) if who != "" else card.title,Rect2(10,148 if who != "" else 44,214,53 if who != "" else 150),25,INK,pen,false,true)
	draw_set_transform(Vector2.ZERO)

func _memo(card: Dictionary) -> void:
	var reminder: bool = card.state in ["active","open"]
	if reminder:
		draw_texture_rect(logo,Rect2(789,514,84,22),false)
	var header := "booklet_memory" if card.state=="done" else ("booklet_note" if reminder else "booklet_tips")
	_text(Loc.t(header),Rect2(888 if reminder else 788,506,410 if reminder else 510,36),17,LABEL,sans,true)
	draw_line(Vector2(788,544),Vector2(1297,544),RULE)
	if card.has("deadline"):
		var font: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else pen
		var line: String = card.deadline
		var width := minf(509,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x)
		_text(Loc.t("booklet_collect"),Rect2(788,555,509,40),25,NOTE,font,true)
		_text(line,Rect2(788,597,509,40),25,menu.ALMAGRE,font,true)
		draw_line(Vector2(788,635),Vector2(788+width,634),menu.ALMAGRE,2,true)
		return
	var note: String = card.note
	if note=="":
		note = Loc.t(STAMPS.get(card.state,"booklet_note")).capitalize()
	var action := card.has("do")
	_text(note,Rect2(788,549,509,55 if action else 115),22 if action else 25,NOTE,pen,true,true)
	if action:
		draw_line(Vector2(788,608),Vector2(1297,608),RULE)
		_text(Loc.t("booklet_atm" if card.id=="casa" else "booklet_play"),Touch.before_back(self,ACTION),24,BLUE,pen)

