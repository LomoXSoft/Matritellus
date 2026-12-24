extends "res://scripts/muebles_papel.gd"
const ROSE := Color("a82546")
const TEAL := Color("164758")
const PORTRAITS := ["eusebio","koke","paca","venancio","juani","maruja"]
const IDIOMS := ["medios","frasca","horno","golismeo","afoto","ande"]
const TOWN := ["nico","reme","chechu","salva","maquina","bego"]
const SECRETS := ["marcadas","dentaduras","patio","tarifa"]
const NOTE := ["ESTA NOCHE","AL SALIR DE LAS FIESTAS","CALLE ALEMANIA, 5","QUE NO VENGAN TOS JUNTOS","AVISAR AL KOKE"]
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var page := ""
var cursor := 0
var hits := {}
var step := 0
var score := 0
var deck := []
var words := []
var choices := []
var correct := 0
var help := ""
var used := []
var answer := -1
var photo
var shaded := {}
var pencil := Vector2(640,334)
var held := false
var last_point := Vector2.INF
var ready_note := false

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
	before = G.phase
	G.phase = "archivo"
	if is_instance_valid(G.diario.clipping): G.diario.clipping.hide()
	G.dragging = false
	G.hud.tally_pin("pause",false)
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	page = id
	cursor = 0
	step = 0
	score = 0
	help = ""
	used.clear()
	hits.clear()
	move_to_front()
	show()
	match id:
		"quiz":
			deck.clear()
			var lore := TOWN.duplicate()
			for key in SECRETS:
				if key in G.stats.get("multiusos",{}).get("oidos",[]): lore.append(key)
			for pool in [PORTRAITS,IDIOMS,lore]:
				var batch: Array = pool.duplicate()
				batch.shuffle()
				deck.append_array(batch.slice(0,3))
			question()
		"letter":
			words = Loc.t("ar_l_"+q.post.destination)
			options()
		"rub":
			shaded.clear()
			held = false
			ready_note = false
			last_point = Vector2.INF
			pencil = Vector2(640,334)
	queue_redraw()

func close() -> void:
	if not visible: return
	G.phase = before
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.2
	Input.mouse_mode = old_mouse
	hide()
	Touch.refresh_activity()
	hits.clear()

func cancel() -> void:
	close()
	q.release()
	if page=="letter":
		G.trabajos.abort()
		G._show_step()

func options() -> void:
	choices = words.slice(1)
	choices.shuffle()
	correct = choices.find(words[1])
	cursor = 0
	help = ""
	answer = -1
	hits.clear()
	queue_redraw()

func question() -> void:
	var key: String = deck[step]
	photo = load("res://assets/menu/vecinos/"+key+".png") if key in PORTRAITS else null
	words = Loc.t("ar_q_"+key)
	options()

func tick(dt: float) -> void:
	if page!="rub" or ready_note: return
	var dir := Input.get_vector("m_left","m_right","m_up","m_down")
	if dir.length_squared()>0.01:
		pencil = (pencil+dir*dt*610).clamp(Vector2(195,180),Vector2(1085,502))
		shade(pencil)
	elif not held:
		last_point = Vector2.INF

func shade(p: Vector2) -> void:
	if ready_note: return
	if last_point==Vector2.INF: last_point = p
	var n := maxi(1,ceili(p.distance_to(last_point)/22))
	for i in n:
		var point := last_point.lerp(p,(i+1.0)/n)
		for y in 5:
			for x in 16:
				if point.distance_to(Vector2(265+50*x,208+y*65))<82:
					shaded[y*16+x] = true
	last_point = p
	pencil = p
	ready_note = shaded.size()>=54
	queue_redraw()

func action(i: int) -> void:
	if page=="rub":
		if ready_note:
			close()
			q.found()
		return
	if page=="result":
		close()
		q.result(score)
		return
	if page=="letter":
		if i==correct:
			close()
			q.post.sorted_letter()
			return
		q.post.correct = false
		help = Loc.t("ar_point")%choices[correct]
		cursor = correct
	elif answer>=0:
		step += 1
		if step==9:
			page = "result"
			cursor = 0
		else:
			question()
	elif i<choices.size():
		answer = i
		if answer==correct: score+=1
		cursor = 0
		help = Loc.t("ar_right") if answer==correct else Loc.t("ar_wrong")%choices[correct]
	else:
		var source := i-choices.size()
		if source in used: return
		used.append(source)
		if source==0:
			help = Loc.t("ar_aunt")%choices[correct]
		else:
			var vote := correct if randf()<0.68 else (correct+1)%choices.size()
			help = Loc.t("ar_public")%[randi_range(56,87),choices[vote]]
	hits.clear()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		if page=="result": action(0)
		else: cancel()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		held = false
		last_point = Vector2.INF
		if not e.pressed or (e is InputEventScreenTouch and e.canceled): return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				if cmd<0: cancel()
				else: action(cmd)
				return
		if page=="rub":
			held = true
			shade(point)
		return
	if page=="rub" and held and (e is InputEventMouseMotion or e is InputEventScreenDrag):
		shade(board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position))
		return
	for k in ["left","right","up","down"]:
		if e.is_action_pressed("m_"+k):
			var count := hits.size()-int(hits.has(-1))
			if count<2: return
			for i in count:
				cursor = posmod(cursor+(-1 if k in ["left","up"] else 1),count)
				if page!="quiz" or cursor-choices.size() not in used: break
			queue_redraw()
			return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if hits.has(cursor): action(cursor)

func button(i: int,text: String,r: Rect2,spent := false) -> void:
	hits[i] = r
	_box(r,SHADE if spent else (GOLD if cursor==i else PAPER),10,INK,2)
	_label(text,r.grow(-8),25,MUTED if spent else INK)

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.57))
	_sheet(Rect2(113,58,1054,604))
	if page!="result": button(-1,"×",Rect2(1124,41,68,61))
	match page:
		"rub": _note()
		"letter": _letter()
		"quiz": _quiz()
		"result":
			_pen("RADIO PATIO",Rect2(170,105,940,74),60,ROSE)
			_label(Loc.t("ar_title"),Rect2(200,190,880,75),42,TEAL)
			_pen("%d / 9"%score,Rect2(300,280,680,130),110,TEAL,true)
			_label(Loc.t("ar_win" if score>=6 else "ar_lose"),Rect2(190,447,900,60),32,INK)
			button(0,Loc.t("ar_next"),Rect2(410,548,460,72))

func _letter() -> void:
	for i in 28:
		for y in [70,637]:
			_box(Rect2(128+36*i,y,31,11),RED if i%2 else BLUE,1)
	draw_texture_rect(preload("res://assets/correos/corto.png"),Rect2(176,114,312,69),false)
	_label("%d / 3"%(3-q.post.sequence.size()),Rect2(927,115,148,74),37,BLUE)
	_pen(words[0],Rect2(164,245,952,88),52,INK)
	_rule(183,340,915)
	_label(help if help!="" else Loc.t("ar_sort"),Rect2(180,362,920,58),28,ROSE)
	for i in 3:
		button(i,choices[i],Rect2(167+320*i,443,306,70))
	button(3,Loc.t("ar_hint"),Rect2(376,543,528,63))

func _quiz() -> void:
	_box(Rect2(139,91,957,75),TEAL)
	_box(Rect2(145,97,245,63),ROSE)
	_label("RADIO PATIO",Rect2(155,99,225,59),29,PAPER)
	_pen(Loc.t("ar_round"+str(step/3)),Rect2(408,99,475,58),36,PAPER)
	_label("%d / 9   ·   %d ✓"%[step+1,score],Rect2(902,95,178,65),24,GOLD)
	for i in 9:
		_box(Rect2(164+107*i,180,90,8),ROSE if i<=step else SHADE,2)
	if photo!=null:
		_box(Rect2(170,215,207,191),PAPER,4,SHADE,2)
		var k: float = minf(187/photo.get_size().x,173/photo.get_size().y)
		var dim: Vector2 = photo.get_size()*k
		draw_texture_rect(photo,Rect2(Vector2(273,309)-dim/2,dim),false)
		_label(words[0],Rect2(402,223,702,143),39,INK)
	else:
		_pen(words[0],Rect2(165,216,950,163),52,INK)
	var w := 944.0/choices.size()
	for i in choices.size():
		var r := Rect2(168+w*i,427,w-12,65)
		if answer<0: button(i,choices[i],r)
		else:
			_box(r,OLIVE if i==correct else (ROSE if i==answer else SAND))
			_label(choices[i],r.grow(-8),25,PAPER if i in [correct,answer] else INK)
	_label(help,Rect2(157,502,964,52),25,TEAL)
	if answer<0:
		for i in 2:
			button(choices.size()+i,Loc.t("ar_help"+str(i)),Rect2(199+455*i,567,425,59),i in used)
	else:
		button(0,Loc.t("ar_next"),Rect2(410,566,460,62))

func _note() -> void:
	_pen(Loc.t("ar_token"),Rect2(190,83,900,62),44,ROSE)
	for i in 5:
		var y := 208+65*i
		_rule(165,y+32,950)
		_pen(Loc.own(NOTE[i]),Rect2(241,y-31,798,60),43,INK)
		for j in 16:
			var p := Vector2(240+j*50,y)
			if not ready_note and not shaded.has(16*i+j):
				draw_rect(Rect2(p-Vector2(0,31),Vector2(51,63)),PAPER)
			else:
				for k in 13:
					draw_line(p+Vector2(0,k*4-22),p+Vector2(50,k*4-29),Color(0.18,0.14,0.12,0.085),3)
	if ready_note:
		button(0,Loc.t("ar_home"),Rect2(373,549,534,70))
	else:
		_label(Loc.t("ar_rub"),Rect2(167,538,947,53),26,INK)
		_box(Rect2(208,607,864,12),SHADE)
		_box(Rect2(208,607,16*shaded.size(),12),TEAL)
		draw_line(pencil,pencil+Vector2(53,-53),INK,13)
		draw_line(pencil+Vector2(7,-7),pencil+Vector2(53,-53),GOLD,9)
