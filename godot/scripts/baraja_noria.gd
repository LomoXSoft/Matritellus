extends "res://scripts/tapete.gd"
const Brisca = preload("res://scripts/brisca.gd")
const Cinquillo = preload("res://scripts/cinquillo.gd")
const Pocha = preload("res://scripts/pocha.gd")
const NAMES := ["Facundo","Asunción","Raimundo"]
const CHAT := [
	["Anda, reparte tú, que el Facundo dice que hago trampas. ¡Como si me hiciera falta pa ganarle!",
	"Go on, you deal. Facundo says I cheat. As if I’d need to cheat to beat him!"],
	["¿Mi Felipe? Se va al parque por no verme y yo me vengo aquí por no verle. Pa que digan que no nos ponemos de acuerdo.",
	"My Felipe? He goes to the park to get away from me. I come here to get away from him. And they say we never agree."],
	["Lo de la Malfollá me lo puso una que decía que yo tenía mu mal genio. En paz descanse. Que ya venía mala de antes, ¿eh?",
	"A woman who said I had a foul temper gave me that nickname. Rest her soul. She was poorly already, mind."],
	["Le guardo el culo del pan, que es lo que más le gusta. Y si me entero de que le has dicho que te lo he contao, te comes la baraja.",
	"I save him the heel of the loaf. It’s his favourite. Tell him I told you and you’ll be eating this deck."],
	["Ayer le dejé una nota en la nevera. «Felipe, esto no funciona. Me voy con mi hermana». Cuando volví había comprao otra nevera.",
	"I left a note on the fridge. ‘Felipe, this isn’t working. I’m going to my sister’s.’ By the time I got back he’d bought another fridge."]
]
var remark := 0
var cup_question := false
var verbena: Texture2D

func person(seat: int) -> String:
	if seat==0:
		return tr2("Tú","You")
	return "Asunción" if kind==3 else NAMES[seat-1]

func card_menu(wall: Rect2,records: Dictionary) -> void:
	draw_rect(wall,Color("071d2240"))
	_sheet(Rect2(41,32,621,621))
	_ribbon(Vector2(587,32))
	_pen(tr2("¿A qué jugamos?","What shall we play?"),Rect2(78,54,505,62),45,BLUE,false,true)
	_label(tr2("PARTIDA LIBRE","FREE PLAY"),Rect2(81,123,475,30),17,RED,true)
	_rule(80,159,540)
	for j in CARD_GAMES.size():
		var i: int = CARD_GAMES[j]
		var y := 174+j*76
		var rec: Array = records.get(KEYS[i],[0,0])
		_btn("game"+str(i),Loc.t("mesa_"+KEYS[i]),Rect2(73,y,266,61),24)
		_label(tr2("Jugadas  %d","Played  %d")%rec[0],Rect2(353,y,135,28),16,INK)
		_label(tr2("Ganadas  %d","Won  %d")%rec[1],Rect2(353,y+28,135,28),16,OLIVE)
		_btn("rules"+str(i),tr2("Reglas","Rules"),Rect2(499,y+3,126,54),20)
	_rule(80,558,540)
	_btn("asun",tr2("Hablar con Asunción","Talk to Asunción"),Rect2(73,575,324,54),22)
	_btn("back",tr2("Volver","Back"),Rect2(415,575,210,54),22)
	_box(Rect2(750,518,426,100),SEA,14,PAPER,2)
	_pen(Loc.t("n_asuncion"),Rect2(765,520,396,54),31,PAPER)
	_label(tr2("«Corta, que tengo el potaje puesto».","“Cut the cards. I’ve got a stew on.”"),Rect2(760,574,406,31),18,GOLD)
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
	var words: String = Loc.t("arturito_asun") if remark==5 else CHAT[remark][0 if Loc.lang=="es" else 1]
	_paragraph(words,123,446,1025,24,INK)
	var family := remark in [1,3,4]
	var first := 4 if remark==1 else 1
	_btn("chat"+str(first),tr2("¿Y en casa?","At home?") if first==4 else tr2("¿Y Felipe?","And Felipe?"),Rect2(115,560,231,55),23)
	_btn("chat2",tr2("¿El mote?","Nickname?"),Rect2(366,560,231,55),23)
	if cup_question:
		_btn("chat5",tr2("¿La copa?","The cup?"),Rect2(617,560,231,55),23)
	elif family:
		_btn("chat3",tr2("¿Le quieres?","Love him?"),Rect2(617,560,231,55),23)
	_btn("back",tr2("A jugar","Let’s play"),Rect2(870,560,295,55))
	_keys()

func extra_rules() -> String:
	if kind in [3,4]:
		var intro := tr2("Tú contra Asunción.","You against Asunción.") if kind==3 else tr2("Asunción y tú contra los hermanos Del Álamo. Sumáis en pareja.","You and Asunción against the Del Álamos. Partners share points.")
		return intro+" "+tr2("Tres cartas por persona. Puedes echar cualquiera. Gana el triunfo más alto o, si no hay triunfo, la más alta del palo de salida.\n\nDe más a menos, as (11), tres (10), rey (4), caballo (3), sota (2), 7, 6, 5, 4 y 2. Quien gana la baza roba primero y sale. La carta descubierta se roba la última.\n\nCuando ganes una baza puedes cambiar el triunfo antes de robar. Usa el siete si la carta vale puntos o el dos si es baja. Gana quien pase de 60 tantos. Con 60 a 60 hay empate.","Three cards each. Play any card. The highest trump wins, or the highest card of the led suit if no trump is played.\n\nHigh to low, ace (11), three (10), king (4), knight (3), jack (2), 7, 6, 5, 4, 2. Winner draws first and leads. The face-up card is drawn last.\n\nWin a trick to swap the trump before drawing. Use the seven for a scoring card or the two for a low card. Most points wins. 60 each is a draw.")
	if kind==5:
		return tr2("Jugáis los cuatro, cada cual por su cuenta. Gana quien se quede sin cartas antes.\n\nEmpieza el cinco de oros. Abre otro palo con su cinco o alarga una fila por cualquiera de los extremos. Del cinco se baja hasta el as o se sube hasta el rey. Después del siete va la sota.\n\nSolo se pueden jugar las cartas levantadas. Si no tienes jugada, pulsa Pasar. Los demás juegan por turno y verás sus movimientos debajo de las filas.","Four players, every player for themselves. Empty your hand first to win.\n\nThe five of coins opens. Start another suit with its five or extend either end of a row. Go down to the ace or up to the king. The jack follows the seven.\n\nPlay a raised card. You can only pass when you have no move. The other players’ moves appear below the rows.")
	return tr2("Cuatro jugadores, cada cual por su cuenta. Antes de jugar, pide cuántas bazas vas a ganar. Puedes pedir cero. Quien reparte pide al final y no puede hacer que la suma coincida con las bazas en juego.\n\nSigue el palo y supera la carta ganadora si puedes. Si no tienes ese palo, juega triunfo. Si no puedes superar otro triunfo, descarta cualquiera. De mayor a menor, as, tres, rey, caballo, sota, 7, 6, 5, 4 y 2.\n\nSi aciertas, sumas 10 puntos más 5 por baza. Si fallas, pierdes 5 por cada baza de diferencia. Gana quien acumule más puntos.","Four individual players. Before each deal, predict how many tricks you will win. Zero is allowed. The dealer bids last and cannot make the bids add up to the number of tricks available.\n\nFollow suit and beat the winning card if possible. If void, play trump. If you cannot beat a trump already played, discard any card. High to low, ace, three, king, knight, jack, 7, 6, 5, 4, 2.\n\nAn exact bid scores 10 plus 5 per trick. Miss and lose 5 per trick above or below your bid. Highest total wins.")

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
	var us := tr2("Asunción y tú","You & Asunción") if kind==4 else tr2("Tú","You")
	var them := tr2("Los Del Álamo","Del Álamos") if kind==4 else "Asunción"
	return "%s   %d    /    %d   %s"%[us,model.score[0],model.score[1],them]

func brisca() -> void:
	_label(_score_line(),Rect2(337,29,589,61),26,PAPER)
	var n: int = model.seats
	var complete: bool = model.taker>=0
	var num: int = model.round_n+int(not complete)
	_cap(tr2("BAZA   %d / %d","TRICK   %d / %d")%[num,40/n],Rect2(54,118,232,42))
	_box(Rect2(54,177,232,243),SEA,13)
	_label(tr2("Triunfo","Trump"),Rect2(72,185,196,36),21,LIGHT)
	if not model.stock.is_empty():
		_card(Vector2(130,232),model.stock.front(),0.93)
	else:
		draw_circle(Vector2(170,288),37,PAPER)
		_suit(Vector2(170,288),model.trump,1.31)
	_label(tr2("Mazo   %d","Deck   %d")%model.stock.size(),Rect2(65,362,210,42),22,PAPER)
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
	_label(tr2("Sales tú","You lead") if model.lead==0 else tr2("Sale ","Lead · ")+person(model.lead),Rect2(932,125,287,39),21,LIGHT)
	if complete:
		_pen(person(model.taker)+"  +"+str(model.taken),Rect2(930,179,290,56),32,GOLD)
		if model.exchanged:
			_label(tr2("Triunfo cambiado","Trump exchanged"),Rect2(929,262,294,46),20,PAPER)
		elif model.taker==0 and model.offer()>=0:
			_btn("swap",tr2("Cambiar con el %d","Swap with %d")%Tute.RANK[model.offer()%10],Rect2(944,253,264,60),22)
		_btn("score" if model.closed else "take",tr2("Resultado","Score") if model.closed else tr2("Recoger","Collect"),Rect2(944,337,264,66))
	else:
		_pen(tr2("Tu turno","Your turn"),Rect2(932,211,287,54),33,GOLD)
		_label(tr2("Echa cualquier carta","Play any card"),Rect2(932,273,287,40),21,PAPER)
	_hand([] if complete else model.hands[0])

func cinquillo() -> void:
	_label("Facundo  %d   ·   Asunción  %d   ·   Raimundo  %d"%[model.hands[1].size(),model.hands[2].size(),model.hands[3].size()],Rect2(322,32,610,51),21,PAPER)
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
		_btn("pass",tr2("Pasar","Pass"),Rect2(1045,207,181,64))
	else:
		_pen(tr2("Tu turno","Your turn"),Rect2(1036,188,198,62),26,GOLD)
		_label(tr2("Echa el 5 de oros","Lead five of coins") if model.played==0 else tr2("Elige carta","Choose a card"),Rect2(1036,254,198,35),19,LIGHT)
	for j in model.moves.size():
		var item: Array = model.moves[j]
		var x: int = 98+j*293
		_label(person(item[0]),Rect2(x,409,134,42),20,PAPER)
		if item[1]==-1:
			_label(tr2("pasa","pass"),Rect2(x+135,409,101,42),18,LIGHT)
		else:
			_box(Rect2(x+141,410,85,40),PAPER)
			_label(str(Tute.RANK[item[1]%10]),Rect2(x+145,410,40,40),21,INK)
			_suit(Vector2(x+201,430),item[1]/10,0.65)
	_hand(valid)

func pocha() -> void:
	if model.stage=="length":
		_sheet(Rect2(184,143,912,441))
		_ribbon(Vector2(1020,143))
		_pen(tr2("¿Cuánto tiempo tiés?","How long have you got?"),Rect2(224,175,832,69),45,BLUE)
		_label(tr2("Asunción   ·   Facundo   ·   Raimundo   ·   Tú","Asunción   ·   Facundo   ·   Raimundo   ·   You"),Rect2(225,252,830,46),22,INK)
		_rule(254,317,772)
		_btn("short",tr2("Rápida  ·  8 manos","Quick  ·  8 deals"),Rect2(246,354,375,76),29)
		_btn("full",tr2("Completa  ·  22 manos","Full  ·  22 deals"),Rect2(659,354,375,76),29)
		_label("1   2   3   4   4   3   2   1",Rect2(246,447,375,51),21,INK)
		_label("1 … 9   10   10   10   10   9 … 1",Rect2(659,447,375,51),21,INK)
		_label(tr2("Cartas por persona en cada mano","Cards per player in each deal"),Rect2(246,516,788,40),18,MUTED)
		return
	_label(tr2("Mano %d de %d    ·    %s","Deal %d of %d    ·    %s")%[model.hand_no+1,model.schedule.size(),tr2("Repartes tú","You deal") if model.dealer==0 else tr2("Reparte ","Dealer · ")+person(model.dealer)],Rect2(297,30,627,55),25,PAPER)
	if model.stage=="tally":
		_pocha_tally()
		return
	_box(Rect2(53,132,195,286),SEA,14)
	_pen(tr2("Triunfo","Trump"),Rect2(67,145,167,47),28,PAPER)
	_card(Vector2(109,203),model.face,0.94)
	var suits := [tr2("Oros","Coins"),tr2("Copas","Cups"),tr2("Espadas","Swords"),tr2("Bastos","Clubs")]
	_label(suits[model.trump],Rect2(61,330,179,42),22,GOLD)
	if model.count==10:
		_label(tr2("De quien reparte","Dealer’s card"),Rect2(57,369,187,39),16,LIGHT)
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
		_btn("take",tr2("Recuento","Tally") if model.hands[0].is_empty() else tr2("Recoger","Collect"),Rect2(927,365,286,62))
		_hand([])
	else:
		var remaining: int = model.bids[0]-model.won[0]
		var clue := tr2("Evita ganar más bazas","Avoid more tricks") if remaining<=0 else tr2("Te faltan %d","You need %d more")%remaining
		_label(clue,Rect2(890,367,349,57),21,GOLD)
		_hand(model.legal(model.hands[0]))

func _pocha_scores() -> void:
	_box(Rect2(904,128,321,218),SEA,12)
	_label(tr2("Bazas / Pedidas","Won / Bid"),Rect2(1020,139,126,37),15,LIGHT)
	_label(tr2("Ptos.","Pts"),Rect2(1150,139,68,37),16,LIGHT)
	for i in 4:
		var y := 178+i*40
		var color := GOLD if i==model.taker else PAPER
		_label(person(i),Rect2(917,y,107,38),18,color,true)
		var label := "—" if model.bids[i]<0 else "%d / %d"%[model.won[i],model.bids[i]]
		_label(label,Rect2(1027,y,110,38),18,color)
		_label(str(model.score[i]),Rect2(1148,y,72,38),18,color)

func _pocha_bid() -> void:
	_pen(tr2("¿Cuántas bazas pides?","How many tricks?"),Rect2(260,137,629,58),36,PAPER)
	var forbidden: int = model.forbidden() if model.dealer==0 else -1
	var msg := tr2("Pide las que creas que vas a ganar.","Bid the number you expect to win.")
	if forbidden>=0:
		msg = tr2("Cierras tú. Con %d cuadrarían las bazas.","You bid last. %d would balance the bids.")%forbidden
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
	_pen(tr2("La cuenta de la mano","Deal scores"),Rect2(216,155,848,64),40,BLUE)
	var labels := [tr2("Pedidas","Bid"),tr2("Ganadas","Won"),tr2("Mano","Change"),"Total"]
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
	_btn("continue",tr2("Resultado final","Final scores") if last else tr2("Siguiente mano","Next deal"),Rect2(452,513,376,61))

func card_result(wall: Rect2,pc: bool) -> void:
	draw_rect(wall,Color("062425e6"))
	_sheet(Rect2(151,50,978,569))
	_ribbon(Vector2(1038,50))
	_label(title().to_upper(),Rect2(240,78,800,37),23,RED)
	var text := tr2("Has ganado","You won")
	if model.winner==-1:
		text = tr2("Empate","Draw")
	elif model.winner>0:
		text = tr2("Ganan los Del Álamo","The Del Álamos win") if kind==4 else tr2("Gana ","Winner · ")+person(model.winner)
	elif kind==4:
		text = tr2("Ganáis Asunción y tú","You and Asunción win")
	_pen(text,Rect2(180,116,920,78),52,BLUE,true)
	if kind in [5,6]:
		for i in 4:
			_label(person(i),Rect2(200+220*i,223,220,40),21,INK)
			var value: int = model.score[i] if kind==6 else model.hands[i].size()
			_pen(str(value),Rect2(200+220*i,265,220,58),35,OLIVE if i==model.winner else INK)
		var unit := tr2("Puntos totales","Total points") if kind==6 else tr2("Cartas en la mano","Cards left")
		_label(unit,Rect2(200,329,880,34),19,MUTED)
	else:
		_label(_score_line(),Rect2(211,202,858,53),30,INK)
		if model.winner==0:
			_pen(tr2("Asunción — Otra. Y esta vez barajo yo.","Asunción — Again. I’m shuffling this time."),Rect2(201,276,878,74),29,INK)
		else:
			_pen(tr2("Asunción — Felipe también sabe perder. Lleva años ensayando.","Asunción — Felipe knows how to lose too. Years of practice."),Rect2(201,276,878,74),27,INK)
	_rule(220,382,840)
	if model.winner==0 and pc:
		_pen("+1 P.C.",Rect2(226,397,828,59),33,OLIVE)
	_btn("again",tr2("Repetir","Again"),Rect2(213,488,250,66))
	_btn("menu",tr2("Otros juegos","Other games"),Rect2(504,488,274,66))
	_btn("up",tr2("Levantarme","Get up"),Rect2(817,488,250,66))
	_keys()
