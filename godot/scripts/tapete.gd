extends "res://scripts/muebles_papel.gd"
## Common drawing surface and clickable bounds, in landscape coordinates.
const Story = preload("res://scripts/hermanos_noria.gd")
const Tute = preload("res://scripts/tute.gd")
const Domino = preload("res://scripts/domino.gd")
const Bingo = preload("res://scripts/bingo.gd")
const FELT := Color("14594d")
const SEA := Color("0d403c")
const DARK := Color("102f30")
const LIGHT := Color("b9e2cd")
const ORANGE := Color("e77846")
const BLACK := Color("241e1a")
const SUITS := [Color("c2821d"),Color("aa352e"),Color("245e85"),Color("288056")]
const KEYS := ["tute","domino","bingo","brisca","parejas","cinquillo","pocha"]
const CARD_GAMES := [0,3,4,5,6]
var screen := ""
var kind := 0
var pending := -1
var hits := {}
var cursor := ""
var notice := ""
var model

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func tr2(es: String,en: String) -> String:
	return es if Loc.lang=="es" else en

func title() -> String:
	return Loc.t("mesa_"+KEYS[kind])

func _btn(id: String,text: String,r: Rect2,px := 24) -> void:
	var on := id==cursor
	hits[id] = r
	_box(Rect2(r.position+Vector2(0,4),r.size),Color("0a222582"),12)
	_box(r,GOLD if on else SEA,12,PAPER if on else Color("86b6a2"),2 if on else 1)
	_pen(text,r.grow(-8),px,DARK if on else PAPER)

func _paragraph(words: String,x: int,y: int,width: int,px: int,colour: Color) -> void:
	var f := ThemeDB.fallback_font
	draw_multiline_string(f,Vector2(x,y+f.get_ascent(px)),words,HORIZONTAL_ALIGNMENT_LEFT,width,px,-1,colour)

func _keys() -> void:
	if not Touch.on:
		if screen in ["select","asun","menu"]:
			_box(Rect2(385,666,510,44),DARK,16)
		var choose: String = Loc.t("key_dpad" if Controls.pad else "key_arrows")
		var accept := Controls.pad_label("a") if Controls.pad else Controls.glyph("interact")
		var back := Controls.pad_label("b") if Controls.pad else "Esc"
		var line := "%s · %s     %s · %s     %s · %s" % [choose, Loc.t("bag_select"), accept, Loc.t("tch_ok"), back, Loc.t("tch_back")]
		_label(line,Rect2(392,671,496,34),18,LIGHT)

func _cap(txt: String,r: Rect2) -> void:
	_box(r,DARK,18)
	_label(txt,r.grow(-6),18,GOLD)

func lobby(wall: Rect2,story: bool,step: int,objective: String,record: Array) -> void:
	draw_rect(wall,Color("071d2294"))
	_box(Rect2(54,48,575,604),PAPER,20)
	_ribbon(Vector2(558,48))
	_label(tr2("CENTRO DE DÍA   /   LA NORIA","DAY CENTRE   /   LA NORIA"),Rect2(92,81,455,34),19,RED,true)
	_pen(Loc.t("mesa_cartas") if kind==0 else title(),Rect2(91,113,480,72),56,BLUE,false,true)
	_label("Tute  ·  Brisca  ·  Cinquillo  ·  La Pocha" if kind==0 else tr2("%d partidas   ·   %d victorias","%d rounds   ·   %d wins")%record,Rect2(94,187,465,39),23,INK,true)
	_rule(94,236,493)
	_label(Loc.t("noria_titulo") if objective!="" else tr2("Partida local","Local game"),Rect2(94,256,498,40),27,RED,true,true)
	_paragraph(objective if objective!="" else tr2("En cooperativo puedes practicar por tu cuenta.","Practise on your own in co-op."),94,306,492,22,INK)
	if story:
		_btn("story",tr2("Hablar con Facundo","Talk to Facundo") if step==0 else (tr2("Resolver el caso","Solve the case") if step==4 else tr2("Seguir la investigación","Continue investigating")),Rect2(92,392,497,62))
	elif step==5 and kind==0:
		_btn("banter",tr2("Escuchar la bronca","Hear them bicker"),Rect2(92,392,497,62))
	_btn("play",tr2("Partida libre","Free play"),Rect2(92,473,258,58))
	_btn("help",tr2("Reglas del tute","Tute rules") if kind==0 else tr2("Cómo jugar","How to play"),Rect2(364,473,225,58))
	_btn("back",tr2("Quedarme","Stay seated"),Rect2(92,550,258,58))
	_btn("up",tr2("Levantarme","Get up"),Rect2(364,550,225,58))
	_keys()

func dialogue(wall: Rect2,chapter: int,page: int,pages: Array) -> void:
	draw_rect(wall,Color("06232955"))
	_cap("%s     /     %d · %d"%[Loc.t("noria_titulo").to_upper(),page+1,pages.size()],Rect2(42,34,425,48))
	var exchange: Array = pages[page]
	for i in 2:
		var x := 44+i*735
		var w := 715 if i==0 else 457
		_box(Rect2(x,344,w,231),PAPER if i==0 else Color("e1f1e7"),16)
		_box(Rect2(x+25,326,w-50,55),BLUE if i==0 else SEA,12)
		_pen(Story.NAMES[i],Rect2(x+35,327,w-70,53),29,PAPER)
		_paragraph(exchange[i],x+27,396,w-55,23 if i==0 else 26,INK)
	_btn("back",tr2("Atrás","Back"),Rect2(45,597,211,61))
	var more := tr2("Siguiente","Next")
	if page+1==pages.size():
		more = [tr2("Repartir","Deal"),tr2("Mover fichas","Play dominoes"),tr2("Coger cartón","Take ticket"),tr2("Ver la libreta","See scorebook"),tr2("Volver","Back"),tr2("Volver","Back")][chapter]
	_btn("more",more,Rect2(924,597,312,61))
	if chapter==4:
		_cap(tr2("CASO RESUELTO   ·   +3 P.C.","CASE CLOSED   ·   +3 CP"),Rect2(450,601,380,54))
	_keys()

func judge(wall: Rect2) -> void:
	draw_rect(wall,Color("0b2729d9"))
	_sheet(Rect2(180,46,920,579))
	_ribbon(Vector2(1036,46))
	_pen(tr2("La libreta de Facundo","Facundo’s scorebook"),Rect2(230,70,820,63),42,BLUE)
	_label(tr2("Última baza de ayer   ·   Ganó Raimundo","Yesterday’s last trick   ·   Raimundo won"),Rect2(210,144,860,36),24,INK)
	for i in 4:
		_card(Vector2(339+i*94,195),[0,1,2,4][i],0.73)
	_pen("0 + 10",Rect2(725,203,214,89),54,RED,true)
	_label(tr2("¿De dónde salen esos diez tantos?","Where did the extra ten come from?"),Rect2(201,306,878,52),26,INK)
	_btn("zero",tr2("Se los ha inventado Raimundo.","Raimundo made them up."),Rect2(277,371,726,60))
	_btn("last",tr2("Son las diez de últimas. La cuenta cuadra.","Ten for the last trick. It adds up."),Rect2(277,444,726,60))
	_btn("seven",tr2("El siete vale diez cuando es triunfo.","A trump seven is worth ten."),Rect2(277,517,726,60))
	_label(notice,Rect2(110,628,1060,42),22,GOLD)
	_btn("back",tr2("Volver","Back"),Rect2(16,54,145,54),20)
	_keys()

func guide(wall: Rect2) -> void:
	draw_rect(wall,DARK)
	_sheet(Rect2(108,54,1064,543))
	_ribbon(Vector2(1072,54))
	_pen(title(),Rect2(166,84,942,70),49,BLUE,false,true)
	var rules := [
		tr2("Juegas con Lola contra los hermanos. Una mano de 10 bazas. Cada cual echa una carta. Solo puedes jugar las que están levantadas.\n\nSigue el palo y supera la carta ganadora si puedes. Si no tienes ese palo, juega triunfo y supera el suyo si es posible. Si no puedes pisarlo, descarta cualquiera.\n\nDe más a menos, as (11), tres (10), rey (4), caballo (3), sota (2), 7, 6, 5, 4 y 2. Al ganar baza, rey y caballo cantan solos 20 o 40 en triunfo. Cuatro reyes o caballos cantan tute y ganan. La última baza suma 10 y desempata.","You and Lola play the brothers for ten tricks. Play a raised card. Follow suit and beat the winning card if possible. If void, trump or overtrump. If you cannot overtrump, discard any card.\n\nHigh to low, ace (11), three (10), king (4), knight (3), jack (2), 7, 6, 5, 4, 2. Win a trick and a king and knight in hand automatically score 20, or 40 in trumps. Four kings or four knights win outright. Last trick scores 10 and breaks a tie."),
		tr2("Tres jugadores. Siete fichas cada uno y siete en el pozo. Abre el doble más alto que se haya repartido o, en su defecto, la ficha con más puntos.\n\nElige una ficha levantada para casar uno de los dos extremos. Si encaja en ambos, elige el lado. Si no puedes jugar, roba hasta que puedas. Sin pozo, pasa.\n\nGana quien se quede sin fichas. Si los tres pasan seguidos, gana quien tenga menos puntos en la mano.","Three players get seven tiles each. Seven remain in the pile. The highest dealt double starts, or the heaviest tile if there are no doubles.\n\nMatch an end with a raised tile. Choose a side if either end works. Draw when stuck, or pass if the pile is empty.\n\nEmpty your hand to win. If all three pass, the fewest pips win."),
		tr2("Un cartón de quince números por persona. Se cantan bolas del 1 al 90 sin repetir. El bombo avanza hasta que sale un número tuyo o alguien puede cantar premio.\n\nTacha en el cartón los números cantados. Puedes recuperar números anteriores. Pulsa «Otra bola» para seguir.\n\nUna fila completa canta línea automáticamente. Gana quien tache primero los quince números. Si coincidís en la misma bola, tienes la primera oportunidad.","One ticket each, fifteen numbers. Balls 1 to 90 are called once. The caller pauses on your numbers and potential prizes.\n\nMark called numbers on your ticket, including any you missed. Choose Next ball to continue.\n\nThe first full row calls a line automatically. First to mark all fifteen wins. You get first claim on a tie.")
	]
	_paragraph((rules[kind] if kind<3 else extra_rules()),166,176,939,24,INK)
	_btn("back",tr2("Volver","Back"),Rect2(480,614,320,58))
	_keys()

func extra_rules() -> String:
	return ""

func results(wall: Rect2,objective: String,pc: bool) -> void:
	draw_rect(wall,Color("062425e6"))
	_sheet(Rect2(166,66,948,537))
	_ribbon(Vector2(1038,66))
	_label(title().to_upper(),Rect2(230,98,820,36),23,RED)
	var text := tr2("Has ganado","You won") if model.winner==0 else tr2("Fin de la partida","Game over")
	if model.winner==-1:
		text = tr2("Empate","Draw")
	if model.winner>0:
		text = [tr2("Ganan los Del Álamo","The Del Álamos win"),tr2("Gana ","Winner · ")+("Petra" if model.winner==1 else "Paco"),tr2("Gana ","Winner · ")+_bname(model.winner)][kind]
	_pen(text,Rect2(210,142,860,86),61,BLUE,true)
	var score := ""
	if kind==0:
		score = tr2("Lola y tú   %d   –   %d   Los Del Álamo","You & Lola   %d   –   %d   The brothers")%model.score
		if model.tute!=-1:
			score = "¡Tute!   ·   "+score
	elif kind==1:
		score = tr2("En mano      Tú  %d     ·     Petra  %d     ·     Paco  %d","Pips left     You  %d     ·     Petra  %d     ·     Paco  %d")%model.totals
	else:
		score = tr2("Línea   %s     ·     Bingo   %s","Line   %s     ·     Bingo   %s")%[_bname(model.line),_bname(model.winner)]
	_label(score,Rect2(205,245,870,54),29,INK)
	if pc and model.winner==0:
		_pen(tr2("+1 P.C.","+1 CP"),Rect2(210,306,860,48),32,OLIVE)
	_rule(253,366,774)
	_label(objective if objective!="" else tr2("¿Echamos otra?","Another round?"),Rect2(217,384,846,64),24,INK)
	_btn("again",tr2("Repetir","Again"),Rect2(225,481,244,67))
	_btn("menu",tr2("Mesa","Table"),Rect2(494,481,245,67))
	_btn("up",tr2("Levantarme","Get up"),Rect2(764,481,292,67))
	_keys()

func popup(wall: Rect2) -> void:
	draw_rect(wall,Color("061f23b9"))
	_sheet(Rect2(269,222,742,268))
	if screen=="quit":
		_pen(tr2("¿Dejar la partida?","Quit the round?"),Rect2(293,244,694,64),39,BLUE)
		_label(tr2("Conservarás las rondas ya terminadas.","Finished rounds are kept."),Rect2(298,315,684,42),23,INK)
		_btn("stay",tr2("Seguir","Resume"),Rect2(324,384,303,63))
		_btn("leave",tr2("Abandonar","Quit"),Rect2(651,384,303,63))
	else:
		_pen(tr2("¿En qué extremo?","Which end?"),Rect2(302,246,676,61),37,BLUE)
		_tile(Vector2(640,343),pending,0.87)
		_btn("left",tr2("Inicio   ·   %d","Start   ·   %d")%(model.chain.front()/10),Rect2(324,388,303,63))
		_btn("right",tr2("Final   ·   %d","End   ·   %d")%(model.chain.back()%10),Rect2(651,388,303,63))

func felt(wall: Rect2) -> void:
	draw_rect(wall,DARK)
	_box(Rect2(15,13,1250,643),FELT,28,Color("be9c62"),3)
	draw_dashed_line(Vector2(43,102),Vector2(1237,102),Color("7dafa0"),1.6,6)
	_pen(title(),Rect2(54,24,268,69),42,PAPER,false,true)
	_btn("help",tr2("Reglas","Rules"),Rect2(956,32,137,51),21)
	_btn("back",tr2("Salir","Leave"),Rect2(1106,32,123,51),21)
	_keys()

func _suit(p: Vector2,s: int,k: float) -> void:
	var c: Color = SUITS[s]
	match s:
		0:
			draw_circle(p,19*k,c)
			draw_circle(p,15*k,GOLD)
			draw_arc(p,10*k,0,TAU,24,c,2*k,true)
			draw_circle(p,4*k,c)
		1:
			draw_colored_polygon(PackedVector2Array([p+Vector2(-19,-18)*k,p+Vector2(19,-18)*k,p+Vector2(12,1)*k,p+Vector2(0,8)*k,p+Vector2(-12,1)*k]),c)
			draw_line(p+Vector2(0,4)*k,p+Vector2(0,18)*k,c,6*k)
			draw_line(p+Vector2(-12,18)*k,p+Vector2(12,18)*k,c,5*k)
			draw_line(p+Vector2(-16,-11)*k,p+Vector2(16,-11)*k,GOLD,4*k)
		2:
			draw_colored_polygon(PackedVector2Array([p+Vector2(-8,8)*k,p+Vector2(11,-22)*k,p+Vector2(14,-10)*k,p+Vector2(-3,12)*k]),c)
			draw_line(p+Vector2(-16,3)*k,p+Vector2(4,17)*k,SUITS[0],5*k)
			draw_line(p+Vector2(-6,10)*k,p+Vector2(-15,22)*k,c,6*k)
		3:
			draw_line(p+Vector2(13,21)*k,p+Vector2(-11,-15)*k,DARK,9*k)
			draw_line(p+Vector2(9,15)*k,p+Vector2(-11,-16)*k,c,12*k)
			for i in 3:
				draw_circle(p+Vector2(2-i*6,-13+i*8)*k,6*k,c)

func _card(p: Vector2,c: int,k: float,on := false) -> void:
	var suit := c/10
	var r := Rect2(p,Vector2(88,125)*k)
	_box(Rect2(p+Vector2(2,5),r.size),Color("08272770"),9)
	_box(r,PAPER,9,GOLD if on else RULE,5 if on else 1)
	var n: int = Tute.RANK[c%10]
	_label(str(n),Rect2(p+Vector2(5,1)*k,Vector2(36,37)*k),int(26*k),SUITS[suit])
	_suit(r.get_center(),suit,1.12*k)
	_label(str(n),Rect2(p+Vector2(47,86)*k,Vector2(36,37)*k),int(26*k),SUITS[suit])
	if n>=10:
		_label(["S","C","R"][n-10],Rect2(p+Vector2(48,4)*k,Vector2(31,31)*k),int(19*k),DARK)

func _tname(i: int) -> String:
	return [tr2("Tú","You"),"Facundo","Lola","Raimundo"][i]

func cards() -> void:
	_label(tr2("Lola y tú    %d    /    %d    Del Álamo","You & Lola    %d    /    %d    Brothers")%model.score,Rect2(321,34,562,50),27,PAPER)
	var suits := [tr2("Oros","Coins"),tr2("Copas","Cups"),tr2("Espadas","Swords"),tr2("Bastos","Clubs")]
	_cap(tr2("BAZA   %d / 10","TRICK   %d / 10")%mini(10,model.round_n+int(model.trick.size()<4)),Rect2(61,131,208,42))
	_box(Rect2(62,202,207,153),SEA,16)
	_label(tr2("Triunfo","Trumps"),Rect2(68,207,195,36),21,LIGHT)
	draw_circle(Vector2(166,276),29,PAPER)
	_suit(Vector2(166,276),model.trump,1.03)
	_pen(suits[model.trump],Rect2(69,309,194,41),25,GOLD)
	_label(tr2("Sales tú","You lead") if model.lead==0 else tr2("Sale %s","Lead · %s")%_tname(model.lead),Rect2(49,370,234,43),20,PAPER)
	var positions := [Vector2(609,317),Vector2(488,242),Vector2(609,155),Vector2(730,242)]
	for i in 4:
		var j: int = (i-model.lead+4)%4
		var p: Vector2 = positions[i]
		var txt: Vector2 = p+[Vector2(-42,107),Vector2(-159,35),Vector2(-42,-39),Vector2(77,35)][i]
		_label(_tname(i),Rect2(txt,Vector2(156,39)),23,GOLD if model.taker==i else PAPER)
		if j<model.trick.size():
			_card(p,model.trick[j],0.84,model.taker==i)
		else:
			_box(Rect2(p,Vector2(74,105)),SEA,9,Color("5d998a"),1)
	if model.trick.size()==4:
		_pen(_tname(model.taker)+"  +"+str(model.taken),Rect2(929,150,297,53),29,GOLD)
		if model.tute!=-1:
			_label(tr2("¡Tute!","Tute!"),Rect2(901,205,323,39),25,PAPER)
		elif model.round_n==10:
			_label(tr2("Incluye 10 de últimas","Includes last 10"),Rect2(907,205,317,39),22,PAPER)
		else:
			for j in model.songs.size():
				var song: Array = model.songs[j]
				_label("%s +%d · %s"%[_tname(song[0]),song[2],suits[song[1]]],Rect2(935,204+j*36,282,36),21,PAPER)
		_btn("score" if model.closed else "take",tr2("Resultado","Score") if model.closed else tr2("Recoger","Collect"),Rect2(950,307,252,65))
	else:
		_pen(tr2("Tu turno","Your turn"),Rect2(924,188,292,56),33,GOLD)
		_label(tr2("Elige una carta levantada","Pick a raised card"),Rect2(922,249,296,49),21,PAPER)
	var hand: Array = model.hands[0]
	var legal: Array = model.legal(hand) if model.trick.size()<4 else []
	for i in hand.size():
		var card: int = hand[i]
		var id := "card"+str(card)
		var p := Vector2(640+(i-hand.size()*0.5)*106+8,508 if card not in legal else (467 if cursor==id else 483))
		_card(p,card,1.03,cursor==id)
		var r := Rect2(p,Vector2(91,129))
		if card in legal:
			hits[id] = r
		else:
			_box(r,Color("09383070"),9)

func _pips(p: Vector2,n: int,k: float) -> void:
	var points := []
	if n%2==1:
		points.append(Vector2.ZERO)
	if n>=2:
		points.append_array([Vector2(-1,-1),Vector2(1,1)])
	if n>=4:
		points.append_array([Vector2(1,-1),Vector2(-1,1)])
	if n==6:
		points.append_array([Vector2(-1,0),Vector2(1,0)])
	for d in points:
		draw_circle(p+d*(14*k),3.79*k,[DARK,RED,BLUE,OLIVE,RED,BLUE,DARK][n])

func _tile(p: Vector2,v: int,k: float,on := false) -> void:
	var r := Rect2(p-Vector2(54,27)*k,Vector2(108,54)*k)
	_box(Rect2(r.position+Vector2(0,4),r.size),Color("132d28"),6)
	_box(r,PAPER,6,GOLD if on else RULE,4 if on else 1)
	draw_line(p-Vector2(0,22)*k,p+Vector2(0,22)*k,DARK,k*1.6)
	draw_circle(p,2.4*k,SUITS[0])
	_pips(p-Vector2(27,0)*k,v/10,k)
	_pips(p+Vector2(27,0)*k,v%10,k)

func dominoes() -> void:
	_label(tr2("Petra  %d     ·     Pozo  %d     ·     Paco  %d","Petra  %d     ·     Pile  %d     ·     Paco  %d")%[model.hands[1].size(),model.pool.size(),model.hands[2].size()],Rect2(317,34,565,52),25,PAPER)
	_cap(tr2("INICIO","START"),Rect2(49,135,150,43))
	_cap(tr2("FINAL","END"),Rect2(1081,135,150,43))
	if not model.chain.is_empty():
		for j in 2:
			var p := Vector2(125+j*1030,237)
			draw_circle(p,42,GOLD)
			_label(str(model.chain.front()/10 if j==0 else model.chain.back()%10),Rect2(p-Vector2(39,39),Vector2(78,78)),47,DARK)
	else:
		_label(tr2("Abre con la ficha destacada","Start with the highlighted tile"),Rect2(298,193,684,52),27,PAPER)
	for i in model.chain.size():
		var row: int = i/7
		var col: int = i%7 if row%2==0 else 6-i%7
		var tile: int = model.chain[i]
		var pos := Vector2(640+(col-3)*109,163+row*73)
		if i>0 and i%7==0:
			var off := 66 if row%2==1 else -66
			var joint := 53 if row%2==1 else -53
			draw_polyline(PackedVector2Array([pos+Vector2(joint,-73),pos+Vector2(off,-73),pos+Vector2(off,0),pos+Vector2(joint,0)]),GOLD,3,true)
		_tile(pos,tile if row%2==0 else (tile%10)*10+tile/10,0.98)
	for i in mini(3,model.moves.size()):
		var move: Array = model.moves[model.moves.size()-1-i]
		var who: String = [tr2("Tú","You"),"Petra","Paco"][move[0]]
		_label(who+"  ·  "+(tr2("pasa","pass") if move[1]<0 else "%d–%d"%[move[1]/10,move[1]%10]),Rect2(415+230*(1-i),421,220,40),21,LIGHT if i else PAPER)
	var hand: Array = model.hands[0]
	var valid: Array = model.legal()
	if valid.is_empty():
		_btn("draw",tr2("Pasar","Pass") if model.pool.is_empty() else tr2("Robar","Draw"),Rect2(1039,359,182,60))
	else:
		_label(tr2("Tu turno","Your turn"),Rect2(1045,347,171,56),25,GOLD)
	for i in hand.size():
		var cmd := "tile"+str(hand[i])
		var pos := Vector2(640+((i%8)-(mini(8,hand.size()-8*(i/8))-1)*0.5)*137,(560 if hand.size()<=8 else 511+(i/8)*77))
		var enabled: bool = hand[i] in valid
		if enabled:
			pos.y -= 10 if cursor==cmd else 6
		_tile(pos,hand[i],1.14,cursor==cmd)
		var r := Rect2(pos-Vector2(62,31),Vector2(124,62))
		if enabled:
			hits[cmd] = r
		else:
			_box(r,Color("103b3975"),6)

func _bname(i: int) -> String:
	return [tr2("Tú","You"),"Facundo","Raimundo"][i] if i>=0 else "—"

func bingo() -> void:
	_label(tr2("Línea   %s       ·       Bolas   %d / 90","Line   %s       ·       Drawn   %d / 90")%[_bname(model.line),model.drawn.size()],Rect2(305,34,610,50),25,PAPER)
	for i in model.last.size():
		var p := Vector2(170+i*124,207)
		var radius := 72 if i==0 else 42
		draw_circle(p+Vector2(0,5),radius,SEA)
		draw_circle(p,radius,GOLD if i==0 else LIGHT)
		draw_circle(p,radius*0.79,PAPER)
		_label(str(model.last[i]),Rect2(p-Vector2(radius,radius),Vector2(2*radius,2*radius)),65 if i==0 else 41,RED if i==0 else DARK)
	_btn("next",tr2("Otra bola","Next ball"),Rect2(795,168,325,72),30)
	_sheet(Rect2(69,304,910,293))
	for i in 3:
		for j in 9:
			var r := Rect2(84+j*98,319+i*88,96,86)
			_box(r,SAND,2)
		for n in model.tickets[0][i]:
			var r := Rect2(84+mini(8,n/10)*98,319+i*88,96,86)
			var cmd := "num"+str(n)
			var marked: bool = n in model.marked
			_box(r,GOLD if cursor==cmd else PAPER,3,SEA,1)
			if marked:
				draw_circle(r.get_center(),35,RED)
			elif n in model.drawn:
				draw_arc(r.get_center(),34,0,TAU,36,ORANGE,4,true)
			_label(str(n),r,38,PAPER if marked else INK)
			if not marked:
				hits[cmd] = r
	_box(Rect2(1002,304,224,293),SEA,15)
	for i in 3:
		_label(_bname(i),Rect2(1022,316+92*i,185,39),21,LIGHT)
		_pen("%d / 15"%model.count_on(i),Rect2(1022,351+92*i,185,42),27,GOLD if i==0 else PAPER)
	_label(notice if notice!="" else tr2("Tacha las bolas cantadas antes de pedir otra.","Mark called numbers before drawing another ball."),Rect2(71,602,1155,47),21,GOLD if notice!="" else LIGHT)
