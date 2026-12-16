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
	"menu":["kebab","josefa"], "luis":["botella","luis"], "recress":["recress","alberto"],
	"ajedrez":["plaza","alcalde"], "jamon":["jamon",""], "bragas":["bragas","josefa"],
	"recao":["movil_propio",""], "trabajos":["plaza","faenas"], "casa":["casa","edmundo"],
	"pintadas":["spray","chiki"], "azafran":["azafran",""], "mg_box":["plaza","vip"],
	"mg_jamon":["motin","henry"], "mg_ajedrez":["plaza","alcalde"], "mg_kokas":["plaza","koke"],
	"mg_apuestas":["plaza","cuartos"], "mg_xandro":["plaza","xandro"]
}
const STAMPS := {"active":"log_now","done":"booklet_done","open":"booklet_pending","again":"booklet_again","ongoing":"booklet_bg","locked":"log_closed","play":"booklet_open"}
const ACTION := Rect2(808,606,464,53)
var backdrop: Texture2D = load("res://assets/libreta/fondo.png")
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
	photo = null
	if pic != "" and pic != "puente" and not pic in Inventory.ART:
		photo = load("res://assets/diario/%s.png" % pic)
	queue_redraw()

func _tap(p: Vector2) -> void:
	if p.distance_to(Vector2(1383,56)) < 42:
		menu.open("pause")
	elif Rect2(389,10,880,79).has_point(p):
		_turn(floori((p.x-389)/220.0))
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

func _draw() -> void:
	_desk.paint(self,position/scale)
	draw_texture_rect(backdrop,Rect2(Vector2.ZERO,SIZE),false)
	_text(Loc.t("m_log").to_upper(),Rect2(143,49,208,38),21,CREAM,heavy)
	for k in range(4):
		var x := 392+k*220
		var y := 15 if tab == k else 29
		_piece(Rect2(230*k,415 if tab == k else 325,213,88-y),Rect2(x,y,213,88-y))
		_text(labels[k],Rect2(x+51,y+6,150,49),24,Color("ffe49e") if tab == k else CREAM,heavy)
	_text(Loc.t("booklet_title"),Rect2(138,103,532,56),43,INK,pen)
	_text(labels[tab].to_upper(),Rect2(185,184,235,36),20,RED,heavy,true)
	var count := rows.filter(func(r): return r.state == "done").size()
	var summary := "%s  %d" % [Loc.t("booklet_count"),count] if tab < 2 else "%d / %d" % [cursor+1,rows.size()]
	_text(summary,Rect2(460,184,195,36),20,BROWN,serif)

	if aside != "":
		draw_set_transform(Vector2(201,487),deg_to_rad(-3))
		_piece(Rect2(0,514,534,213),Rect2(-11,-15,448,147))
		_text(Loc.t("booklet_tips").to_upper(),Rect2(18,9,377,27),17,RED,heavy,true)
		_text(aside,Rect2(18,36,390,78),22,INK,pen,true,true)
		draw_set_transform(Vector2.ZERO)
	_ribbon()
	if maximum > 0:
		for dir in [-1,1]:
			if (dir < 0 and scroll_y > 0) or (dir > 0 and scroll_y < maximum):
				var mid := Vector2(328+dir*45,648)
				draw_polyline(PackedVector2Array([mid+Vector2(-13,-dir*6),mid+Vector2(0,dir*6),mid+Vector2(13,-dir*6)]),RED,4,true)
	var key := "booklet_jump" if rows[jump].state == "active" else "booklet_first"
	_text(Loc.t(key),Rect2(464,623,198,54),26,RED,pen)
	draw_line(Vector2(482,677),Vector2(661,673),RED,2)
	_detail(rows[cursor])

func _row(i: int) -> void:
	var y := 229+i*63
	var row: Dictionary = rows[i]
	var tint := INK
	if cursor == i:
		strip.draw_texture_rect_region(art,Rect2(127,y+2,533,56),Rect2(911,340,523,58))
		_text("›",Rect2(615,y,38,61),37,RED,heavy,false,false,strip)
	var p := Vector2(153,y+30)
	match row.state:
		"active":
			strip.draw_circle(p,13,RED,false,3,true)
			strip.draw_circle(p,6,RED)
			tint = RED
		"done","open":
			strip.draw_rect(Rect2(p-Vector2(13,13),Vector2(26,26)),INK,false,2)
			if row.state == "done":
				strip.draw_polyline(PackedVector2Array([p+Vector2(-9,-5),p+Vector2(1,8),p+Vector2(20,-16)]),GREEN,4,true)
				tint = Color("506284")
		"locked":
			tint = Color("957b4e")
			strip.draw_arc(p,7,PI,TAU,20,tint,3,true)
			strip.draw_rect(Rect2(p.x-10,p.y,20,16),tint)
			strip.draw_circle(p+Vector2(0,7),2,CREAM)
		_:
			_text({"play":"▶","tip":"✎"}.get(row.state,"↻"),Rect2(130,y,46,61),29,GREEN,heavy,false,false,strip)
	var font := heavy if row.state == "tip" else pen
	var px := 19 if row.state == "tip" else 28
	_text(row.title,Rect2(190,y,430,60),px,tint,font,true,false,strip)
	if row.state == "done":
		var w := minf(pen.get_string_size(row.title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x,430)
		strip.draw_line(Vector2(186,y+35),Vector2(194+w,y+28),INK,2,true)

func _detail(card: Dictionary) -> void:
	var stamp: String = Loc.t(STAMPS.get(card.state,"booklet_tips")).to_upper()
	if card.state == "play" and not card.has("do"):
		stamp = Loc.t("booklet_pending").to_upper()
	var tint := RED if card.state in ["active","open"] else GREEN
	_text("%s   ·   Nº %02d" % [labels[tab].to_upper(),cursor+1],Rect2(790,112,300,42),18,RED,heavy,true)
	draw_set_transform(Vector2(1119,104),deg_to_rad(5))
	var seal := Rect2(0,0,180,40)
	draw_rect(seal,tint,false,1.5)
	draw_rect(seal.grow(-4),tint,false,1)
	_text(stamp,seal.grow(-7),21,tint,heavy)
	draw_set_transform(Vector2.ZERO)
	_text(card.title,Rect2(788,159,513,68),36,INK,pen,true,true)
	var art_keys: Array = SCRAPS.get(card.id,["agenda" if card.state == "tip" else "",""])
	_photo(art_keys[0],art_keys[1],card)
	_info(card,art_keys[1])
	_memo(card)

func _photo(pic: String, who: String, card: Dictionary) -> void:
	draw_set_transform(Vector2(777,256),deg_to_rad(-5))
	var frame := Rect2(0,0,265,210)
	draw_rect(Rect2(3,5,265,210),Color("40260e44"))
	draw_rect(frame,Color("fffdf2"))
	var box := Rect2(10,10,245,156)
	if pic == "puente":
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
	if pic in Inventory.ART and pic != "agenda":
		caption = Loc.t("inv_n_"+pic)
	_text(caption,Rect2(15,166,152 if portrait else 234,43),23,INK,pen,true)
	draw_circle(Vector2(134,5),13,Color("330c0666"))
	draw_circle(Vector2(133,0),12,Color("9d2215"))
	draw_circle(Vector2(131,-3),8,Color("cc4628"))
	draw_circle(Vector2(128,-6),4,Color("ffb697"))
	if portrait:
		draw_set_transform(Vector2(981,347),deg_to_rad(6))
		draw_rect(Rect2(3,4,85,103),Color("40260e44"))
		draw_rect(Rect2(0,0,85,103),Color.WHITE)
		var k := FACES.find(who)
		_piece(Rect2(500+k%9*104,floori(k/9.0)*130,100,123),Rect2(4,4,77,95))
	draw_set_transform(Vector2.ZERO)

func _info(card: Dictionary, who: String) -> void:
	draw_set_transform(Vector2(1080,235),deg_to_rad(3))
	_piece(Rect2(1109,515,256,248),Rect2(-11,-21,256,248))
	var title := Rect2(10,10,214,34)
	if card.has("signed_count"):
		_text(Loc.t("inv_n_firmas").to_upper(),title,19,INK,heavy)
		for i in range(card.need):
			var x := 68 if i == 4 else 14+i%2*104
			var y := 42+floori(i/2.0)*36
			draw_dashed_line(Vector2(x,y+30),Vector2(x+95,y+30),BROWN,1,5)
			if i < card.signed_count:
				_piece(Rect2(926+i%5*90,430,78,35),Rect2(x+6,y,78,35))
		_text(Loc.t("booklet_signed") % [card.signed_count,card.need],Rect2(8,153,218,49),24,RED,pen)
	elif card.has("debt"):
		_text(Loc.t("booklet_debt").to_upper(),title,19,INK,heavy)
		_text(card.debt,Rect2(12,48,210,77),42,INK,pen)
		_text(Loc.t("n_edmundo"),Rect2(10,128,214,58),23,BROWN,pen)
	elif card.has("progress"):
		_text(card.title.to_upper(),title,19,INK,heavy)
		_text(card.progress,Rect2(12,44,210,154),26,INK,pen,false,true)
	elif card.state == "play":
		_text(Loc.t("booklet_record").to_upper(),title,19,INK,heavy)
		_text(card.get("record",card.title),Rect2(15,44,204,154),23,INK,serif,false,true)
	else:
		_text(Loc.t("booklet_who" if who != "" else "booklet_tips").to_upper(),title,19,INK,heavy)
		if who != "":
			var k := FACES.find(who)
			_piece(Rect2(500+k%9*104,floori(k/9.0)*130,100,123),Rect2(76,45,82,101))
		_text(Loc.t("n_"+who) if who != "" else card.title,Rect2(10,148 if who != "" else 44,214,53 if who != "" else 150),25,INK,pen,false,true)
	draw_set_transform(Vector2.ZERO)

func _memo(card: Dictionary) -> void:
	var yellow: bool = card.state in ["active","open"]
	draw_set_transform(Vector2(783,502) if yellow else Vector2(787,492),deg_to_rad(-1.3 if yellow else 0.9))
	_piece(Rect2(0 if yellow else 537,514,534,213),Rect2(-12,-22,534,213))
	if yellow:
		draw_texture_rect(logo,Rect2(20,13,100,26),false,Color("ffeaad"))
	else:
		_text("✎",Rect2(18,9,38,33),22,RED,heavy)
	var header := "booklet_memory" if card.state == "done" else ("booklet_note" if yellow else "booklet_tips")
	_text(Loc.t(header).to_upper(),Rect2(128 if yellow else 61,10,352,32),18,RED if yellow else INK,heavy,true)
	draw_dashed_line(Vector2(21,46),Vector2(485,46),BROWN,1,4)
	var note: String = card.note
	if note == "":
		note = Loc.t(STAMPS.get(card.state,"booklet_note")).capitalize()
	var action := card.has("do")
	_text(note,Rect2(22,51,464,55 if action else 115),20 if action else 26,INK,serif if action else pen,true,true)
	if action:
		var r := Rect2(22,110,464,49)
		draw_rect(r,INK)
		draw_rect(r.grow(-4),Color("d4b674"),false,1)
		_text(Loc.t("booklet_atm" if card.id == "casa" else "booklet_play"),r,20,CREAM,heavy)
	draw_set_transform(Vector2.ZERO)

