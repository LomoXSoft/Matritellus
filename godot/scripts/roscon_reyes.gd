extends "res://scripts/panel_recuerdos.gd"
## Desayuno en la entrada de casa, libre incluso después de redecorar.
const EAT := Rect2(657,489,358,60)
const LATER := Rect2(657,562,358,49)
var notified := ""
var reply := 3

func delivered() -> bool:
	if q.current!="navidad": return false
	if G.stats.has(q.KEY):
		return q.Parade.kings_in(G,q.today,G.stats[q.KEY])==-1 and q.remaining()>0
	return q.today==106

func ready_at_home() -> bool:
	return G.indoors and G.inside_of==G.casa and G.casa!=null and not G.coop and G.clock>=6 and delivered() and G.stats.get("roscon_reyes","")!=q.invite_id

func near() -> bool:
	return ready_at_home() and G.phase in ["play","free"] and G.dlg==null and G.phone_call==null and G.sitting.is_empty() and not G.cine_lock and G.entradas.exit_here()==null and G.player.p.distance_to(G.casa.in_spawn)<0.79 and not G.muebles.at_editor()

func notify_home() -> void:
	if notified==q.invite_id or not ready_at_home() or G.dlg!=null or G.phone_call!=null or G.cine_lock: return
	notified = q.invite_id
	G.hud.toast(Loc.t("na_cake")[5],4.0)

func open() -> void:
	if not near(): return
	var letter: Dictionary = G.stats.get("carta_reyes",{})
	reply = clampi(int(letter.get("wish",3)),0,3) if letter.get("id","")==q.invite_id else 3
	back = false
	G.hud.toast_slot.hide()
	_open_sheet("roscon")

func act(cancel: bool) -> void:
	if not visible: return
	close()
	if cancel or not ready_at_home(): return
	G.stats["roscon_reyes"] = q.invite_id
	G.stats.erase("carta_reyes")
	G.comida.eat()
	G._save(G.save_si)

func input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") or e.is_action_pressed("m_back"):
		act(true)
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		if e is InputEventScreenTouch and e.canceled: return
		var p := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		if EAT.has_point(p): act(false)
		elif LATER.has_point(p): act(true)
	elif e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		act(back)
	elif e.is_action_pressed("m_up") or e.is_action_pressed("m_down") or e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
		back = not back
		queue_redraw()

func _oval(p: Vector2,rx: float,ry: float,ink: Color,a := 0.0) -> void:
	var shape := PackedVector2Array()
	for i in 40:
		var t := TAU*i/40
		shape.append(p+Vector2(cos(t)*rx,sin(t)*ry).rotated(a))
	draw_colored_polygon(shape,ink)

func _slice() -> void:
	# Plato de loza, nata entre dos capas de bollo, fruta y almendra laminada.
	for ring in [[195,133,Color("d4b68f")],[193,128,BLUE],[188,124,PAPER],[177,115,BLUE],[173,111,PAPER],[148,92,Color("e1e9e9")],[144,89,Color("f7f6e8")]]:
		_oval(Vector2(400,378),ring[0],ring[1],ring[2])
	for i in 30:
		var t := i*TAU/30
		_oval(Vector2(400+161*cos(t),378+101*sin(t)),4.4,3.3,BLUE)
	_oval(Vector2(407,394),131,58,Color("d3c4a8"))
	for j in 17:
		var x := 274.0+j*15.0
		var y := 366.0-0.0028*(x-400)*(x-400)
		_oval(Vector2(x,y+47),24,24,Color("ae5327"))
		_oval(Vector2(x,y+40),23,22,Color("f1ac51"))
	for j in 13:
		var x := 275.0+j*20.0
		var y := 364.0-0.0028*(x-400)*(x-400)
		_oval(Vector2(x,y+21),25,24,Color("f4d49b"))
		_oval(Vector2(x,y+15),26,24,Color("fff9e0"))
	for j in 23:
		var x := 273.0+j*11.0
		var y := 349.0-0.0028*(x-400)*(x-400)
		_oval(Vector2(x,y),30,34,Color("b35126"))
	for j in 23:
		var x := 273.0+j*11.0
		var y := 339.0-0.0028*(x-400)*(x-400)
		_oval(Vector2(x,y),28,32,Color("df7d28"))
		_oval(Vector2(x,y-8),26,23,Color("f2a63b"))
	for j in 40:
		var x := 267.0+fmod(j*85.36,254)
		var y := 334.0-0.0028*(x-400)*(x-400)+sin(j*3.94)*21
		_oval(Vector2(x,y),7 if j%3 else 3,3.3,Color("fff2cb"),j*1.7)
	for p in [Vector2(295,302),Vector2(399,335),Vector2(495,306)]:
		_oval(p,17,14,Color("ae2c26"))
		_oval(p-Vector2(2,3),15,12,Color("da3623"))
		_oval(p-Vector2(6,7),5,3,Color("ffb29a"),-0.4)
	for x in [347,450]:
		_oval(Vector2(x,321),24,11,OLIVE,0.82)
		_oval(Vector2(x,318),21,9,Color("74a148"),0.82)
	# Corona de papel de la pastelería.
	for y in [0,5]:
		var color := GOLD if y else WOOD
		draw_colored_polygon(PackedVector2Array([Vector2(350,257-y),Vector2(336,196-y),Vector2(372,218-y),Vector2(400,180-y),Vector2(428,218-y),Vector2(464,196-y),Vector2(450,257-y)]),color)
	for p in [Vector2(336,192),Vector2(400,175),Vector2(464,192)]:
		draw_circle(p,7,GOLD,true,-1,true)
	_box(Rect2(352,233,96,10),Color("e08f2b"),3)
	draw_circle(Vector2(400,229),11,RED,true,-1,true)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.09,0.055,0.03,0.66))
	draw_set_transform_matrix(board())
	_box(Rect2(157,87,966,557),Color("55291d"),23,WOOD,6)
	_box(Rect2(177,106,926,514),Color("963333"),13)
	for i in 16:
		draw_rect(Rect2(192+i*58,110,24,504),Color("fff3db22"))
	for i in 9:
		draw_rect(Rect2(180,120+i*58,920,24),Color("fff3db22"))
	_sheet(Rect2(609,128,452,339))
	_box(Rect2(619,138,432,319),Color.TRANSPARENT,4,SHADE,1)
	_ribbon(Vector2(988,128))
	var words: Array = Loc.t("na_cake")
	_label(words[1],Rect2(660,155,350,34),19,RED)
	_rule(659,203,353)
	var f: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else ThemeDB.fallback_font
	var text: String = Loc.t("na_reply")[reply]
	var px := 24
	while f.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,364,px).y>150: px -= 1
	var height := f.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,364,px).y
	draw_multiline_string(f,Vector2(653,292-height/2+f.get_ascent(px)),text,HORIZONTAL_ALIGNMENT_CENTER,364,px,-1,INK)
	_pen(words[2],Rect2(642,375,385,57),30,BLUE)
	_slice()
	_pen(words[0],Rect2(209,511,379,76),46,PAPER)
	_box(EAT,OLIVE,10,GOLD if not back else RULE,4 if not back else 1)
	_label(words[3],EAT,24,PAPER)
	_box(LATER,SAND,9,GOLD if back else RULE,4 if back else 1)
	_label(words[4],LATER,21,INK)
