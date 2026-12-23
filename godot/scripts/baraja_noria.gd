extends "res://scripts/tapete.gd"
const Brisca = preload("res://scripts/brisca.gd")
const Cinquillo = preload("res://scripts/cinquillo.gd")
const Pocha = preload("res://scripts/pocha.gd")
var remark := 0
var cup_question := false
var fond := 0                                # «¿Le quieres?»: her two answers take turns
var verbena: Texture2D

func person(seat: int) -> String:
	if seat==0:
		return tl("jg_tu")
	return tl("jg_asuncion") if kind==3 else [tl("jg_facundo"),tl("jg_asuncion"),tl("jg_raimundo")][seat-1]

func card_menu(wall: Rect2,records: Dictionary) -> void:
	draw_rect(wall,Color("071d2240"))
	_sheet(Rect2(41,32,621,621))
	_ribbon(Vector2(587,32))
	_pen(tl("jg_a_que_jugamos"),Rect2(78,54,505,62),45,BLUE,false,true)
	_label(tl("jg_partida_libre_free_play"),Rect2(81,123,475,30),17,RED,true)
	_rule(80,159,540)
	for j in CARD_GAMES.size():
		var i: int = CARD_GAMES[j]
		var y := 174+j*76
		var rec: Array = records.get(KEYS[i],[0,0])
		_btn("game"+str(i),Loc.t("mesa_"+KEYS[i]),Rect2(73,y,266,61),24)
		_label(tl("jg_jugadas")%rec[0],Rect2(353,y,135,28),16,INK)
		_label(tl("jg_ganadas")%rec[1],Rect2(353,y+28,135,28),16,OLIVE)
		_btn("rules"+str(i),tl("jg_reglas"),Rect2(499,y+3,126,54),20)
	_rule(80,558,540)
	_btn("asun",tl("jg_hablar_con_asuncion"),Rect2(73,575,324,54),22)
	_btn("back",tl("jg_volver"),Rect2(415,575,210,54),22)
	_box(Rect2(750,518,426,100),SEA,14,PAPER,2)
	_pen(Loc.t("n_asuncion"),Rect2(765,520,396,54),31,PAPER)
	_label(tl("jgv_corta_que_tengo_el_potaje"),Rect2(760,574,406,31),18,GOLD)
	_keys()

func chat(wall: Rect2) -> void:
	draw_rect(wall,Color("071d221e"))
	if remark==5:
		if verbena==null:
			verbena = load("res://assets/diario/verbena.png")
		_sheet(Rect2(326,23,628,333))
		draw_texture_rect(verbena,Rect2(340,37,600,300),false)
	_sheet(Rect2(82,398,1116,245))
	_box(Rect2(110,367,399,59),BLUE,16)
	_pen(Loc.t("n_asuncion"),Rect2(126,368,367,55),30,PAPER)
	var words: String = Loc.t("arturito_asun") if remark==5 else Loc.t("asuncion_charla")[5 if remark==3 and fond%2==1 else remark]
	_paragraph(words,123,446,1025,24,INK)
	var family := remark in [1,3,4]
	var first := 4 if remark==1 else 1
	_btn("chat"+str(first),tl("jg_y_en_casa") if first==4 else tl("jg_y_felipe"),Rect2(115,560,231,55),23)
	_btn("chat2",tl("jg_el_mote"),Rect2(366,560,231,55),23)
	if cup_question:
		_btn("chat5",tl("jg_la_copa"),Rect2(617,560,231,55),23)
	elif family:
		_btn("chat3",tl("jg_le_quieres"),Rect2(617,560,231,55),23)
	_btn("back",tl("jg_a_jugar"),Rect2(870,560,295,55))
	_keys()

func extra_rules() -> String:
	if kind in [3,4]:
		var intro := tl("jg_tu_contra_asuncion") if kind==3 else tl("jg_asuncion_y_tu_contra_los")
		return intro+" "+tl("jg_tres_cartas_por_persona_puedes")
	if kind==5:
		return tl("jg_jugais_los_cuatro_cada_cual")
	return tl("jg_cuatro_jugadores_cada_cual_por")

func _hand(valid: Array,interactive := true) -> void:
	var hand: Array = model.hands[0]
	var stride := 106 if hand.size()>3 else 122
	for i in hand.size():
		var c: int = hand[i]
		var id := "card"+str(c)
		var y := 505 if c not in valid else (467 if cursor==id else 482)
		var p := Vector2(640+(i-(hand.size()-1)*0.5)*stride-45,y)
		_card(p,c,1.03,cursor==id)
		var r := Rect2(p,Vector2(91,129))
		if not interactive:
			continue
		if c in valid:
			hits[id] = r
		else:
			_box(r,Color("09383070"),9)

func _score_line() -> String:
	var us := tl("jg_asuncion_y_tu") if kind==4 else tl("jg_tu")
	var them := tl("jg_los_del_alamo") if kind==4 else tl("jg_asuncion")
	return "%s   %d    /    %d   %s"%[us,model.score[0],model.score[1],them]

func brisca() -> void:
	_label(_score_line(),Rect2(337,29,589,61),26,PAPER)
	var n: int = model.seats
	var complete: bool = model.taker>=0
	var num: int = model.round_n+int(not complete)
	_cap(tl("jg_baza")%[num,40/n],Rect2(54,118,232,42))
	_box(Rect2(54,177,232,243),SEA,13)
	_label(tl("jg_triunfo_trump"),Rect2(72,185,196,36),21,LIGHT)
	if not model.stock.is_empty():
		_card(Vector2(130,232),model.stock.front(),0.93)
	else:
		draw_circle(Vector2(170,288),37,PAPER)
		_suit(Vector2(170,288),model.trump,1.31)
	_label(tl("jg_mazo")%model.stock.size(),Rect2(65,362,210,42),22,PAPER)
	var pos := [Vector2(603,314),Vector2(473,232),Vector2(603,148),Vector2(733,232)]
	for seat in n:
		var place := seat*2 if n==2 else seat
		var index: int = (seat-model.lead+n)%n
		var p: Vector2 = pos[place]
		var label: Vector2 = p+[Vector2(-42,106),Vector2(-159,35),Vector2(-42,-39),Vector2(77,35)][place]
		_label(person(seat),Rect2(label,Vector2(156,39)),23,GOLD if seat==model.taker else PAPER)
		if index<model.trick.size():
			_card(p,model.trick[index],0.84,seat==model.taker)
		else:
			_box(Rect2(p,Vector2(74,105)),SEA,9,LIGHT,1)
	_label(tl("jg_sales_tu") if model.lead==0 else tl("jg_sale")%person(model.lead),Rect2(932,125,287,39),21,LIGHT)
	if complete:
		_pen(person(model.taker)+"  +"+str(model.taken),Rect2(930,179,290,56),32,GOLD)
		if model.exchanged:
			_label(tl("jg_triunfo_cambiado"),Rect2(929,262,294,46),20,PAPER)
		elif model.taker==0 and model.offer()>=0:
			_btn("swap",tl("jg_cambiar_con_el")%Tute.RANK[model.offer()%10],Rect2(944,253,264,60),22)
		_btn("score" if model.closed else "take",tl("jg_resultado") if model.closed else tl("jg_recoger"),Rect2(944,337,264,66))
	else:
		_pen(tl("jg_tu_turno"),Rect2(932,211,287,54),33,GOLD)
		_label(tl("jg_echa_cualquier_carta"),Rect2(932,273,287,40),21,PAPER)
	_hand([] if complete else model.hands[0])

func cinquillo() -> void:
	_label(tl("jg_tres")%[model.hands[1].size(),model.hands[2].size(),model.hands[3].size()],Rect2(322,32,610,51),21,PAPER)
	for suit in 4:
		var y := 113+73*suit
		draw_circle(Vector2(97,y+32),24,PAPER)
		_suit(Vector2(97,y+32),suit,0.82)
		for j in 10:
			var r := Rect2(147+j*88,y,80,65)
			var n: int = Tute.RANK[Cinquillo.ORDER[j]]
			if model.rows[suit].has(j):
				_box(r,PAPER,6)
				_label(str(n),Rect2(r.position+Vector2(2,8),Vector2(41,49)),25,SUITS[suit])
				_suit(r.position+Vector2(56,32),suit,0.76)
			else:
				_box(r,SEA,5,GOLD if j==4 else FELT,1)
				_label(str(n),r,19,LIGHT)
	var valid: Array = model.legal()
	if valid.is_empty():
		_btn("pass",tl("jg_pasar"),Rect2(1045,207,181,64))
	else:
		_pen(tl("jg_tu_turno"),Rect2(1036,188,198,62),26,GOLD)
		_label(tl("jg_echa_el_5_de_oros") if model.played==0 else tl("jg_elige_carta"),Rect2(1036,254,198,35),19,LIGHT)
	for j in model.moves.size():
		var item: Array = model.moves[j]
		var x: int = 98+j*293
		_label(person(item[0]),Rect2(x,409,134,42),20,PAPER)
		if item[1]==-1:
			_label(tl("jg_pasa"),Rect2(x+135,409,101,42),18,LIGHT)
		else:
			_box(Rect2(x+141,410,85,40),PAPER)
			_label(str(Tute.RANK[item[1]%10]),Rect2(x+145,410,40,40),21,INK)
			_suit(Vector2(x+201,430),item[1]/10,0.65)
	_hand(valid)

func pocha() -> void:
	if model.stage=="length":
		_sheet(Rect2(184,143,912,441))
		_ribbon(Vector2(1020,143))
		_pen(tl("jg_cuanto_tiempo_ties"),Rect2(224,175,832,69),45,BLUE)
		_label(tl("jg_asuncion_facundo_raimundo_tu"),Rect2(225,252,830,46),22,INK)
		_rule(254,317,772)
		_btn("short",tl("jg_rapida_8_manos"),Rect2(246,354,375,76),29)
		_btn("full",tl("jg_completa_22_manos"),Rect2(659,354,375,76),29)
		_label("1   2   3   4   4   3   2   1",Rect2(246,447,375,51),21,INK)
		_label("1 … 9   10   10   10   10   9 … 1",Rect2(659,447,375,51),21,INK)
		_label(tl("jg_cartas_por_persona_en_cada"),Rect2(246,516,788,40),18,MUTED)
		return
	_label(tl("jg_mano_de")%[model.hand_no+1,model.schedule.size(),tl("jg_repartes_tu") if model.dealer==0 else tl("jg_reparte")%person(model.dealer)],Rect2(297,30,627,55),25,PAPER)
	if model.stage=="tally":
		_pocha_tally()
		return
	_box(Rect2(53,132,195,286),SEA,14)
	_pen(tl("jg_triunfo_trump"),Rect2(67,145,167,47),28,PAPER)
	_card(Vector2(109,203),model.face,0.94)
	var suits := [tl("jg_oros"),tl("jg_copas"),tl("jg_espadas"),tl("jg_bastos")]
	_label(suits[model.trump],Rect2(61,330,179,42),22,GOLD)
	if model.count==10:
		_label(tl("jg_de_quien_reparte"),Rect2(57,369,187,39),16,LIGHT)
	_pocha_scores()
	if model.stage=="bid":
		_pocha_bid()
		_hand(model.hands[0],false)
		return
	var spots := [Vector2(545,309),Vector2(411,225),Vector2(545,141),Vector2(679,225)]
	for i in 4:
		var j: int = (i-model.lead+4)%4
		var p: Vector2 = spots[i]
		var label: Vector2 = p+[Vector2(-32,104),Vector2(-134,33),Vector2(-32,-34),Vector2(78,33)][i]
		_label(person(i),Rect2(label,Vector2(137,35)),20,GOLD if i==model.taker else PAPER)
		if j<model.trick.size():
			_card(p,model.trick[j],0.82,i==model.taker)
		else:
			_box(Rect2(p,Vector2(72,103)),SEA,8,LIGHT,1)
	if model.stage=="review":
		_btn("take",tl("jg_recuento") if model.hands[0].is_empty() else tl("jg_recoger"),Rect2(927,365,286,62))
		_hand([])
	else:
		var remaining: int = model.bids[0]-model.won[0]
		var clue := tl("jg_evita_ganar_mas_bazas") if remaining<=0 else tl("jg_te_faltan")%remaining
		_label(clue,Rect2(890,367,349,57),21,GOLD)
		_hand(model.legal(model.hands[0]))

func _pocha_scores() -> void:
	_box(Rect2(904,128,321,218),SEA,12)
	_label(tl("jg_bazas_pedidas"),Rect2(1020,139,126,37),15,LIGHT)
	_label(tl("jg_ptos_pts"),Rect2(1150,139,68,37),16,LIGHT)
	for i in 4:
		var y := 178+i*40
		var color := GOLD if i==model.taker else PAPER
		_label(person(i),Rect2(917,y,107,38),18,color,true)
		var label := "—" if model.bids[i]<0 else "%d / %d"%[model.won[i],model.bids[i]]
		_label(label,Rect2(1027,y,110,38),18,color)
		_label(str(model.score[i]),Rect2(1148,y,72,38),18,color)

func _pocha_bid() -> void:
	_pen(tl("jg_cuantas_bazas_pides"),Rect2(260,137,629,58),36,PAPER)
	var forbidden: int = model.forbidden() if model.dealer==0 else -1
	var msg := tl("jg_pide_las_que_creas_que")
	if forbidden>=0:
		msg = tl("jg_cierras_tu_con_cuadrarian_las")%forbidden
	_label(msg,Rect2(260,202,629,40),19,LIGHT)
	var cols := mini(6,model.count+1)
	for i in model.count+1:
		var row: int = i/cols
		var width := mini(cols,model.count+1-row*cols)
		var x: float = 575+(i%cols-width*0.5)*94
		var r := Rect2(x,262+row*80,80,65)
		if i==forbidden:
			_box(r,SEA,12)
			_label(str(i),r,25,LIGHT)
			draw_line(r.position+Vector2(18,53),r.position+Vector2(62,12),ORANGE,4,true)
		else:
			_btn("bid"+str(i),str(i),r,30)

func _pocha_tally() -> void:
	_sheet(Rect2(169,135,942,461))
	_ribbon(Vector2(1036,135))
	_pen(tl("jg_la_cuenta_de_la_mano"),Rect2(216,155,848,64),40,BLUE)
	var labels := [tl("jg_pedidas"),tl("jg_ganadas_won"),tl("jg_mano"),tl("jg_total")]
	for j in 4:
		_label(labels[j],Rect2(446+j*148,233,141,42),19,MUTED)
	_rule(214,282,852)
	for i in 4:
		var y := 288+i*52
		_label(person(i),Rect2(235,y,201,49),23,INK,true)
		var values := [str(model.bids[i]),str(model.won[i]),"%+d"%model.change[i],str(model.score[i])]
		for j in 4:
			var ink := INK if j!=2 else (OLIVE if model.change[i]>0 else RED)
			_label(values[j],Rect2(446+j*148,y,141,49),23,ink)
	var last: bool = model.hand_no+1==model.schedule.size()
	_btn("continue",tl("jg_resultado_final") if last else tl("jg_siguiente_mano"),Rect2(452,513,376,61))

func card_result(wall: Rect2,pc: bool) -> void:
	draw_rect(wall,Color("062425e6"))
	_sheet(Rect2(151,50,978,569))
	_ribbon(Vector2(1038,50))
	_label(title().to_upper(),Rect2(240,78,800,37),23,RED)
	var text := tl("jg_has_ganado")
	if model.winner==-1:
		text = tl("jg_empate")
	elif model.winner>0:
		text = tl("jg_ganan_los_del_alamo") if kind==4 else tl("jg_gana")%person(model.winner)
	elif kind==4:
		text = tl("jg_ganais_asuncion_y_tu")
	_pen(text,Rect2(180,116,920,78),52,BLUE,true)
	if kind in [5,6]:
		for i in 4:
			_label(person(i),Rect2(200+220*i,223,220,40),21,INK)
			var value: int = model.score[i] if kind==6 else model.hands[i].size()
			_pen(str(value),Rect2(200+220*i,265,220,58),35,OLIVE if i==model.winner else INK)
		var unit := tl("jg_puntos_totales") if kind==6 else tl("jg_cartas_en_la_mano")
		_label(unit,Rect2(200,329,880,34),19,MUTED)
	else:
		_label(_score_line(),Rect2(211,202,858,53),30,INK)
		if model.winner==0:
			_pen(tl("jgv_asuncion_otra_y_esta_vez"),Rect2(201,276,878,74),29,INK)
		else:
			_pen(tl("jgv_asuncion_felipe_tambien_sabe_perder"),Rect2(201,276,878,74),27,INK)
	_rule(220,382,840)
	if model.winner==0 and pc:
		_pen("+1 P.C.",Rect2(226,397,828,59),33,OLIVE)
	_btn("again",tl("jg_repetir"),Rect2(213,488,250,66))
	_btn("menu",tl("jg_otros_juegos"),Rect2(504,488,274,66))
	_btn("up",tl("jg_levantarme"),Rect2(817,488,250,66))
	_keys()
