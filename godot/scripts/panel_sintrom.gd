extends "res://scripts/muebles_papel.gd"
## The three stations use the same controls. No time passes while reading the instructions.
const NIGHT := Color("20192e")
const WINE := Color("8b2946")
const JADE := Color("17685e")
const CORAL := Color("eb6841")
const CASINGS := [Color("c13b42"),Color("e0972f"),Color("136e82"),Color("5a4379"),Color("2e7053")]
const MOVES := ["←","→","↑","↓"]
const ORDER := ["cola","orange","lime","ice_cube"]
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var page := ""
var station := ""
var cursor := 0
var hits := {}
var mode := 0
var t := 0.0
var step := 0
var score := 0
var streak := 0
var flash := ""
var flash_end := 0.0
var limit := 0.0
var total := 0
var step_move := 0
var last_beat := -10.0
var first := 0.0
var seq := []
var order := []
var glass := []
var stock := []
var rush := false
var coats := []
var clients := []
var hint := false
var review := false
var snapshot_scene
var snapped := false

func setup(service) -> void:
	q = service
	G = q.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func open(id: String) -> void:
	q.release()
	before = G.phase
	G.phase = "sintrom"
	G.dragging = false
	G.hud.tally_pin("pause",false)
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	station = id
	mode = 0
	cursor = 0
	hits.clear()
	move_to_front()
	show()
	page = "intro" if id in q.GAMES else id
	t = 0
	flash_end = 0
	if id=="resguardos":
		portraits = load("res://assets/agenda/piezas.png")
		coats = [2,0,3,1]
		step = 0
		clients.clear()
		flash = ""
	if id=="foto":
		snapped = false
		snapshot_scene = q.rooftop()
	queue_redraw()

func close() -> void:
	if not visible:
		return
	if is_instance_valid(q.scene) and not q.scene.pair.is_empty():
		q.scene.end_dance()
	if is_instance_valid(snapshot_scene):
		snapshot_scene.queue_free()
	snapshot_scene = null
	q.release()
	G.phase = before
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.2
	Input.mouse_mode = old_mouse
	hide()
	portraits = null
	Touch.refresh_activity()
	hits.clear()

func pulse() -> float:
	return t*2.5

func rival_name() -> String:
	var other: String = ["felipe","paca","arturito"][mode]
	if q.PARTNERS[partner_index]==other: other = "asuncion"
	return Loc.t("n_"+other)

func rival() -> int:
	return [82,138,197][mode]

func _spacing() -> float:
	return [2.5,2.0,1.5][mode] if station=="baile" else 1.0

func start() -> void:
	page = "play"
	cursor = 0
	t = 0
	step = 0
	streak = 0
	score = 0
	flash = ""
	flash_end = 0
	hint = false
	hits.clear()
	match station:
		"baile":
			total = [10,14,18][mode]
			step_move = 0
			last_beat = -10
			first = 4.0
			seq.clear()
			for i in total:
				var move: int = i%2 if i<2 else (3 if i%5==4 else randi_range(0,2))
				if partner_index==0 and i>=2 and i%3==0:
					move = 2
				seq.append(move)
			q.scene.dance(q.PARTNERS[partner_index])
		"barra":
			total = [5,7,9][mode]
			stock = [3,3,3,4]
			_order()
		"ropero":
			total = mode+3
			coats = [0,1,2,3,4]
			coats.shuffle()
			coats.resize(total)
			clients = coats.duplicate()
			clients.shuffle()
			clients.insert(randi_range(1,total),-1)
			total += 1
			review = true
			limit = 6.0
	queue_redraw()

var partner_index := 0
var change_at := 0.0
var new_best := false

func _order() -> void:
	order = [randi_range(0,2),3]
	if step%2==1 or mode==2:
		order.insert(1,(order[0]+randi_range(1,2))%3)
	glass.clear()
	rush = step%4==3
	change_at = t+2.4 if step%4==2 else -1.0
	limit = t+(6.0 if rush else 10.0)-mode*0.65

func _flash(text: String) -> void:
	flash = text
	flash_end = t+0.76

func _finish() -> void:
	if page!="play":
		return
	page = "result"
	cursor = 0
	hits.clear()
	if station=="baile":
		q.scene.end_dance()
		q.release()
	var best: int = G.stats.get("sin_records",{}).get(station+str(mode),0)
	new_best = score>best
	q.complete(station,score,mode)
	queue_redraw()

func _next() -> void:
	step += 1
	if step>=total:
		_finish()
	elif station=="barra":
		_order()
	elif station=="ropero":
		hint = false
		limit = t+12.0-mode

func _miss() -> void:
	streak = 0
	if station=="baile" and partner_index==1:
		_flash(Loc.t("sin_trait_1"))
	else:
		_flash(Loc.t("sin_miss") if station=="baile" else "×")
	_next()

func _dance(key: int) -> void:
	var target := first+step*_spacing()
	var off := absf(pulse()-target)
	if pulse()<target-0.8:
		return
	var window := 0.59-mode*0.05
	if partner_index==2: window+=0.12
	if key!=seq[step] or off>window:
		_miss()
		return
	step_move = key
	last_beat = pulse()
	streak += 1
	score += (10 if off<0.24 else 6)+mini(streak-1,4)+(3 if key>=2 else 0)
	_flash(Loc.t("sin_perfect" if off<0.24 else "sin_good"))
	_next()

func _pour(k: int) -> void:
	if k<4:
		if stock[k]==0:
			stock[k] = 4
			_flash(Loc.t("sin_refill"))
		elif glass.size()<3:
			glass.append(k)
			stock[k] -= 1
	elif k==4:
		glass.clear()
	elif k==5:
		var correct: bool = glass==order
		if correct:
			streak += 1
			score += 2+int(rush)+int(limit-t>4)+int(streak>=3)
			_flash(Loc.t("sin_good"))
			_next()
		else:
			_miss()

func _give(k: int) -> void:
	if review:
		review = false
		limit = t+12.0-mode
		cursor = 0
	elif k==coats.size()+1:
		hint = true
	elif (k==coats.size() and clients[step]==-1) or (k<coats.size() and coats[k]==clients[step]):
		score += 5 if hint else 10
		if k<coats.size():
			coats[k] = -2
		_flash(Loc.t("sin_good"))
		_next()
	else:
		_miss()

func tick(dt: float) -> void:
	t += dt
	if page=="play":
		if station=="baile":
			q.scene.animate(dt)
			if pulse()>first+step*_spacing()+0.81:
				_miss()
		elif station=="barra" and change_at>0 and t>=change_at:
			change_at = -1
			order[0] = (order[0]+1)%3
			_flash(Loc.t("sin_change"))
		elif t>=limit:
			if station=="ropero" and review:
				_give(0)
			else:
				_miss()
	queue_redraw()

func action(i: int) -> void:
	if not visible: return
	match page:
		"intro":
			if i==0:
				mode = (mode+1)%3
			elif i==1 and station=="baile":
				partner_index = (partner_index+1)%q.PARTNERS.size()
			else:
				start()
		"play":
			match station:
				"baile": _dance(i)
				"barra": _pour(i)
				"ropero": _give(i)
		"result","apoyos": close()
		"resguardos": _file(i)
		"carreras":
			close()
			G.autos.ticket()
		"list":
			close()
			q.found()
		"abrigo":
			if i==1:
				page = "list"
				cursor = 0
				flash_end = 0
			else:
				_flash(Loc.t("sin_empty"))
		"foto":
			if snapped:
				close()
			else:
				snapped = true
				q.snapshot()
				_flash(Loc.t("sin_snapshot"))
	hits.clear()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT: close()
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				if cmd<0: close()
				else: action(cmd)
				return
		return
	var keys := ["left","right","up","down"]
	for i in 4:
		if e.is_action_pressed("m_"+keys[i]):
			if page=="play" and station=="baile":
				action(i)
			else:
				var change := -1 if i in [0,2] else 1
				cursor = posmod(cursor+change,maxi(1,hits.size()-1))
				if page=="resguardos":
					while cursor in clients: cursor = posmod(cursor+change,4)
				queue_redraw()
			return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if not hits.is_empty() and not (page=="play" and station=="baile"):
			action(cursor)

func _button(i: int,text: String,r: Rect2,lit := false) -> void:
	hits[i] = r
	var chosen := lit or (cursor==i and not (page=="play" and station=="baile"))
	_box(r, GOLD if chosen else PAPER,12,INK,3)
	_label(text,r.grow(-6),25,INK)

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	var live := page=="foto" or (page=="play" and station=="baile")
	if not live:
		draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.7))
		_sheet(Rect2(93,52,1094,614))
		for i in 18:
			var x := 118+i*59
			draw_colored_polygon(PackedVector2Array([Vector2(x,55),Vector2(x+42,55),Vector2(x+21,83)]),CASINGS[i%5])
		_pen(Loc.t("sin_"+station),Rect2(170,93,940,74),58,WINE)
		_rule(160,175,960)
	_button(-1,"×",Rect2(1127,79,67,61))
	match page:
		"resguardos": _old_coats()
		"carreras": _trips()
		"intro": _intro()
		"apoyos":
			var votes: Array = q.supports()
			for i in 5:
				var present: bool = q.VOTES[i] in votes
				_label(Loc.t("sin_vote_"+str(i)),Rect2(180,198+61*i,760,51),28,INK,true)
				_pen("✓" if present else "—",Rect2(964,199+61*i,81,48),35,JADE if present else MUTED)
			_button(0,str(mini(votes.size(),3))+" / 3   ·   "+Loc.t("sin_return" if votes.size()>=3 else "sin_vote"),Rect2(206,538,868,73))
		"play":
			if station=="baile":
				_floor()
			else:
				_label("%02d / %02d   ·   %d%s"%[step+1,total,score," €" if station=="barra" else " pts"],Rect2(157,181,300,43),26,INK,true)
				_box(Rect2(506,194,595,14),SAND)
				_box(Rect2(506,194,595*clampf((limit-t)/12.0,0,1),14),CORAL)
				if station=="barra": _bar()
				else: _rack()
		"result":
			_pen(str(score)+(" €" if station=="barra" else " pts"),Rect2(165,190,950,138),100,JADE)
			_label(Loc.t("sin_record" if new_best else "sin_end"),Rect2(160,332,960,57),32,INK)
			if station=="baile" and q.done():
				_label(rival_name()+"   "+str(rival())+" pts   ·   "+("+1 PC" if score>=rival() else "—"),Rect2(157,386,966,48),26,WINE)
			if station=="baile" and score>=75:
				_label(Loc.t("sin_prize"),Rect2(170,442,940,44),27,WINE)
			elif q.active():
				_label(q.objective(),Rect2(170,412,940,44),27,WINE)
			_button(0,Loc.t("sin_ok"),Rect2(411,530,458,76))
		"list":
			_box(Rect2(163,241,269,192),WINE,12)
			for edge in [163,432]:
				draw_circle(Vector2(edge,336),18,PAPER)
			_label("FIESTAS",Rect2(184,250,226,54),27,GOLD)
			_pen("Nº 42",Rect2(188,303,214,99),65,PAPER)
			_box(Rect2(480,194,617,310),SAND,5)
			for i in 6:
				_rule(504,237+45*i,562)
			for i in 3:
				_pen(["Josefa","Felipe","Paca"][i],Rect2(534,202+45*i,220,43),33,BLUE,false,true)
				_pen(["30.000","15.000","…"][i]+" ptas.",Rect2(763,202+45*i,254,43),31,BLUE)
			_pen(Loc.t("sin_date"),Rect2(510,368,552,74),33,RED)
			_button(0,Loc.t("sin_ok"),Rect2(411,540,458,76))
		"abrigo":
			_coat(Vector2(640,316),Color("764934"),3,1.6)
			_label(Loc.t("sin_search"),Rect2(170,429,940,54),28,INK)
			for i in 3:
				_button(i,Loc.t("sin_pocket_"+str(i)),Rect2(165+i*321,543,302,70))
		"foto":
			draw_rect(Rect2(180,109,920,470),Color.WHITE,false,3)
			_button(0,Loc.t("sin_ok" if snapped else "sin_foto"),Rect2(455,597,370,74))
	if page!="resguardos" and t<flash_end:
		_box(Rect2(386,26,508,62),WINE,10)
		_label(flash,Rect2(399,29,482,55),30,PAPER)

func _intro() -> void:
	_label(Loc.t("sin_rules_"+station),Rect2(155,191,970,61),28,INK)
	_label(Loc.t("sin_tip_"+station),Rect2(155,251,970,53),25,MUTED)
	var best: int = G.stats.get("sin_records",{}).get(station+str(mode),0)
	var competition: bool = station=="baile" and q.done()
	var level: String = Loc.t("sin_level_"+str(mode))
	if competition:
		level += "   ·   "+rival_name()+"   "+str(rival())+" pts"
	_button(0,level+"   ·   "+str(best)+(" €" if station=="barra" else " pts"),Rect2(264,327,752,66))
	if station=="baile":
		_button(1,Loc.t("n_"+q.PARTNERS[partner_index]),Rect2(264,405,752,66))
		_label(Loc.t("sin_trait_"+str(partner_index)),Rect2(179,473,922,48),22,WINE)
	else:
		_pen(Loc.t("sin_line_"+station),Rect2(166,408,948,90),31,JADE)
	_button(2 if station=="baile" else 1,Loc.t("sin_start"),Rect2(410,537,460,79))

func _floor() -> void:
	var now := pulse()
	var shift := first+step*_spacing()-now
	_box(Rect2(158,64,200,76),NIGHT)
	_label("%d pts · ×%d"%[score,streak],Rect2(160,68,196,67),27,PAPER)
	_box(Rect2(239,454,802,85),NIGHT)
	var x := 356.0
	draw_circle(Vector2(x,496),38,GOLD if absf(shift)<0.58 else PAPER,false,5)
	for j in range(step,mini(step+6,total)):
		var p := x+116*(first+j*_spacing()-now)
		if p>1004: continue
		var k: int = seq[j]
		draw_circle(Vector2(p,496),28,CASINGS[k])
		_label(MOVES[k],Rect2(p-27,471,54,49),32,PAPER)
	for i in 4:
		_button(i,["←","→","↑","↓"][i]+"   "+Loc.t("sin_step_"+str(i)),Rect2(126+i*260,562,244,91),seq[step]==i and absf(shift)<0.59)

func _bar() -> void:
	_label(Loc.t("sin_rush" if rush else "sin_order"),Rect2(150,241,970,42),27,INK)
	for i in order.size():
		var p := Vector2(640+(i-(order.size()-1)*0.5)*230,335)
		_box(Rect2(p-Vector2(106,39),Vector2(212,78)),JADE if glass.size()>i and glass[i]==order[i] else NIGHT)
		_label(Loc.t("sin_"+ORDER[order[i]]),Rect2(p-Vector2(100,33),Vector2(200,66)),26,PAPER)
	var words := PackedStringArray()
	for k in glass: words.append(Loc.t("sin_"+ORDER[k]))
	_label("  +  ".join(words) if not glass.is_empty() else "· · ·",Rect2(155,387,970,60),32,WINE)
	for k in 4:
		var name_: String = Loc.t("sin_"+ORDER[k])
		_button(k,name_+"  ×"+str(stock[k]) if stock[k]>0 else "↺ "+name_,Rect2(160+k*244,463,228,70))
		_box(Rect2(182+k*244,467,184,6),[WOOD,CORAL,JADE,BLUE][k])
	_button(4,Loc.t("sin_clear"),Rect2(160,551,470,72))
	_button(5,Loc.t("sin_serve"),Rect2(644,551,474,72))

func _coat(p: Vector2,color: Color,k: int,zoom: float) -> void:
	var pts := PackedVector2Array()
	for a in [Vector2(-19,-56),Vector2(-44,-42),Vector2(-69,24),Vector2(-48,33),Vector2(-31,-2),Vector2(-37,61),Vector2(37,61),Vector2(31,-2),Vector2(48,33),Vector2(69,24),Vector2(44,-42),Vector2(19,-56)]:
		pts.append(p+a*zoom)
	draw_colored_polygon(pts,color)
	draw_line(p+Vector2(0,-25)*zoom,p+Vector2(0,59)*zoom,INK,2)
	for side in [-1,1]:
		draw_line(p+Vector2(side*17,-54)*zoom,p+Vector2(0,-24)*zoom,Color("ffe7b9"),6*zoom)
	for b in k+1: draw_circle(p+Vector2(7,-14+b*14)*zoom,3.8*zoom,GOLD)

func _rack() -> void:
	var ask: int = clients[step]
	var request: String = Loc.t("sin_memory" if review else ("sin_none" if ask==-1 else "sin_coat_"+str(ask)))
	_label(request,Rect2(150,227,978,60),30,WINE)
	for i in coats.size():
		var x := 640.0+(i-(coats.size()-1)*0.5)*192
		var id: int = coats[i]
		var r := Rect2(x-86,310,172,204)
		_box(r,SAND,8,JADE if i==cursor and not review else RULE,3)
		if id!=-2 and (review or hint):
			_coat(Vector2(x,391),CASINGS[id],id,1)
		else:
			_pen("?" if id!=-2 else "—",Rect2(x-60,327,120,119),63,MUTED)
		_label(str(i+41),Rect2(x-54,457,108,49),30,INK)
		if not review: hits[i] = r
	if review:
		_button(0,Loc.t("sin_ready"),Rect2(381,551,518,72))
	else:
		_button(coats.size(),Loc.t("sin_without"),Rect2(160,551,470,72))
		_button(coats.size()+1,Loc.t("sin_hint"),Rect2(644,551,474,72))

# Resguardos de las fiestas. Las fotos y las horas se conservan a la vista.
var portraits: Texture2D         # (5,4 MB: only while the tickets are on the screen)
const OWNERS := ["paca","josefa","alcalde","ecoletas"]
const TAGS := ["20:56","20:58","20:59","21:00"]

func _file(i: int) -> void:
	if i<0 or i>=4 or i in clients: return
	if coats[step]!=i:
		_flash(Loc.t("au_wrong"))
		flash_end = t+2.25
		return
	clients.append(i)
	step += 1
	flash_end = 0
	Sfx.beep(670,0.07)
	if step==4:
		close()
		G.autos.matched()
	else:
		cursor = 0
		while cursor in clients: cursor += 1
		queue_redraw()

func _old_coats() -> void:
	_label(Loc.t("au_match"),Rect2(144,186,992,42),27,INK)
	var id: int = coats[step]
	_box(Rect2(277,246,726,119),SAND,10,RULE,2)
	_pen("N.º "+str(41+step),Rect2(296,252,174,88),41,WINE)
	_coat(Vector2(568,300),CASINGS[id%2],id,0.77)
	_label(Loc.t("au_buttons")%(id+1),Rect2(653,249,320,56),26,INK)
	_label(TAGS[step],Rect2(653,297,320,52),26,JADE)
	for i in 4:
		var r := Rect2(161+i*243,391,225,199)
		var taken := i in clients
		var sel := i==cursor and not taken
		_box(r,Color("d8e6d9") if taken else PAPER,6,JADE if taken else (WINE if sel else RULE),5 if sel else 2)
		if sel: draw_rect(Rect2(r.position+Vector2(7,7),Vector2(211,8)),GOLD)
		var k: int = [0,1,16,38][i]
		draw_texture_rect_region(portraits,Rect2(r.position+Vector2(14,32),Vector2(92,113)),Rect2(k%10*104,k/10*128,100,123))
		if taken:
			_pen("✓",Rect2(r.position+Vector2(114,28),Vector2(99,98)),59,JADE)
			_label(TAGS[clients.find(i)],Rect2(r.position+Vector2(109,108),Vector2(108,43)),22,JADE)
		else:
			_coat(r.position+Vector2(162,91),CASINGS[i%2],i,0.79)
		_label(Loc.t("n_"+OWNERS[i]),Rect2(r.position+Vector2(9,148),Vector2(207,45)),23,INK)
		hits[i] = r
	_label(flash if t<flash_end else str(step)+" / 4",Rect2(130,603,1020,48),24,WINE)

func _trips() -> void:
	_box(Rect2(226,201,828,306),Color("f1e0bb"),7,WINE,3)
	_pen(Loc.t("au_stub"),Rect2(240,212,794,54),34,WINE)
	for i in 4:
		var y := 274+i*55
		_rule(267,y,746)
		_label(G.autos.TIMES[i],Rect2(276,y,161,53),24,JADE)
		_label(Loc.t("au_origins")[i],Rect2(443,y,337,53),25,INK,true)
		_pen(G.autos.AMOUNTS[i]+" €",Rect2(804,y,190,53),31,WINE)
	_button(0,Loc.t("au_keep"),Rect2(346,548,588,72))
