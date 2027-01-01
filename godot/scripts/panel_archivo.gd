extends "res://scripts/muebles_papel.gd"
const ROSE := Color("a82546")
const TEAL := Color("164758")
const PORTRAITS := ["eusebio","koke","paca","venancio","juani","maruja"]
const IDIOMS := ["medios","frasca","horno","golismeo","afoto","ande"]
const TOWN := ["nico","reme","chechu","salva","maquina","bego"]
const SECRETS := ["marcadas","dentaduras","patio","tarifa"]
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
var showtime
var outcomes := []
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
			outcomes.clear()
			showtime = preload("res://scripts/concurso_patio.gd").new()
			q.scene.add_child(showtime)
			showtime.setup(self)
			var lore := TOWN.duplicate()
			for key in SECRETS:
				if key in G.stats.get("multiusos",{}).get("oidos",[]): lore.append(key)
			for pool in [PORTRAITS,IDIOMS,lore]:
				var batch: Array = pool.duplicate()
				batch.shuffle()
				deck.append_array(batch.slice(0,3))
			if not G.stats.has("ar_best") and "maruja" not in deck:
				deck[randi_range(0,2)] = "maruja"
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
	if is_instance_valid(showtime):
		showtime.stop()
		showtime = null
		photo = null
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
	showtime.question()

func tick(dt: float) -> void:
	if is_instance_valid(showtime):
		showtime.tick(dt)
		queue_redraw()
		return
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
	if not visible or i<0: return
	if page=="quiz" and showtime.opening:
		showtime.skip_intro()
		hits.clear()
		queue_redraw()
		return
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
			showtime.finish()
		else:
			question()
	elif i<choices.size():
		answer = i
		outcomes.append(answer==correct)
		if answer==correct: score+=1
		showtime.respond()
		cursor = 0
		help = Loc.t("ar_right") if answer==correct else Loc.t("ar_wrong")%choices[correct]
	else:
		var source := i-choices.size()
		if source>1 or source in used: return
		used.append(source)
		cursor = 0
		if source==0: showtime.aunt()
		else: showtime.public_vote()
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
	if is_instance_valid(showtime):
		_quiz()
		return
	draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.57))
	_sheet(Rect2(113,58,1054,604))
	if page!="result": button(-1,"×",Rect2(1124,41,68,61))
	match page:
		"rub": _note()
		"letter": _letter()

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

const AIR := Color("193043")
const GREEN := Color("14725b")
const LIME_OK := Color("96efb8")
const ROSE_ALERT := Color("f7445f")
var radio_icons := {}

func _quiz() -> void:
	var live := Rect2(34,20,180,48)
	_box(live,ROSE,14,PAPER,2)
	draw_circle(Vector2(55,44),8.0+1.6*sin(showtime.clock*4),PAPER,true,-1,true)
	_label(Loc.t("ar_patio_live"),Rect2(70,23,134,41),21,PAPER)
	if page!="result":
		button(-1,"×",Rect2(1184,22,63,60))
	if showtime.opening or page=="result":
		_broadcast_title()
		return
	# A stable lower third: all three rows keep their position on a camera cut.
	_box(Rect2(36,401,1208,302),AIR,23)
	_box(Rect2(41,407,1198,290),TEAL,19)
	_box(Rect2(48,414,1184,84),PAPER,14)
	_box(Rect2(53,370,392,50),ROSE,11)
	_label(Loc.t("ar_round"+str(step/3)),Rect2(66,371,366,46),25,PAPER)
	_box(Rect2(807,368,418,47),AIR,12)
	for j in 9:
		var x := 829+27*j+10*(j/3)
		var c := Color("586670")
		if j<outcomes.size(): c = LIME_OK if outcomes[j] else ROSE_ALERT
		elif j==step: c = GOLD
		_box(Rect2(x,382,22,18),c,5)
	_label("%d / 9"%score,Rect2(1104,371,105,39),25,GOLD)
	_label(words[0],Rect2(77,421,1126,69),35,INK)
	var w := 1182.0/choices.size()
	for i in choices.size():
		_answer_box(i,Rect2(54+i*w,509,w-10,85))
	if answer<0:
		for i in 2:
			var r := Rect2(54+i*410,610,397,68)
			var spent := i in used
			var id := choices.size()+i
			var chosen := cursor==id and not spent
			hits[id] = r
			_box(r,Color("214352") if spent else (GOLD if chosen else AIR),14,Color("59818b") if spent else (GOLD if chosen else Color("96c4bd")),2)
			_label(Loc.t("ar_help"+str(i)),r.grow(-12),24,Color("94a4a4") if spent else (INK if chosen else PAPER))
			if spent: draw_line(r.position+Vector2(35,38),r.end-Vector2(35,36),Color("bcc8c1"),2,true)
		if not Touch.on: _radio_keys()
	else:
		var ok := answer==correct
		_box(Rect2(54,606,825,73),AIR,13)
		_label(help,Rect2(76,611,780,62),31,LIME_OK if ok else Color("ffaf99"))
		button(0,Loc.t("ar_next"),Rect2(893,606,328,73))
	if showtime.speech!="": _host_bubble()

func _answer_box(i: int,r: Rect2) -> void:
	var vote: bool = not showtime.votes.is_empty()
	var fill := PAPER
	var ink := AIR
	var badge := "ABC"[i]
	var selected := cursor==i and answer<0 and not Touch.on
	if answer>=0:
		if i==correct:
			fill = GREEN
			ink = PAPER
			badge = "✓"
		elif i==answer:
			fill = ROSE
			ink = PAPER
			badge = "×"
		else:
			fill = Color("bed0c9")
			ink = Color("405465")
	else:
		hits[i] = r
		if selected: fill = GOLD
	if answer>=0 and (i==answer or i==correct):
		var pulse := maxf(0,1.0-showtime.verdict*3.0)
		if i!=correct: r.position.x += sin(showtime.verdict*64)*pulse*6
		else: r = r.grow(4*pulse)
	_box(r,fill,13,LIME_OK if answer>=0 and i==correct else AIR,3)
	var cy := r.get_center().y-(9 if vote else 0)
	draw_circle(Vector2(r.position.x+35,cy),21,ink,true,-1,true)
	_label(badge,Rect2(r.position.x+14,cy-24,42,46),25,fill)
	_label(choices[i],Rect2(r.position.x+66,cy-27,r.size.x-82,53),28,ink)
	if vote:
		var ratio := smoothstep(0,0.82,showtime.poll_time)
		var pct: int = showtime.votes[i]
		var y := r.end.y-22
		var width := r.size.x-109
		_box(Rect2(r.position.x+18,y,width,10),Color(ink,0.23))
		var amount := width*pct*ratio/100.0
		if amount>=1: _box(Rect2(r.position.x+18,y,amount,10),ink)
		_label("%d %%"%roundi(pct*ratio),Rect2(r.end.x-85,y-12,76,32),19,ink)

func _host_bubble() -> void:
	# Leave the speaker's eyes and the microphone in frame, even on mobile.
	var left: bool = showtime.speaker=="maruja"
	var x := 92 if left else 624
	var r := Rect2(x,77,544,91)
	var tag := Rect2(x+155 if left else x+20,42,184,45)
	var at := Vector2(x+544 if left else x,133)
	var dir := 1 if left else -1
	_box(r.grow(3),AIR,22)
	draw_colored_polygon(PackedVector2Array([at+Vector2(-dir*9,-26),at+Vector2(dir*57,52),at+Vector2(-dir*8,24)]),AIR)
	_box(r,PAPER,20)
	draw_colored_polygon(PackedVector2Array([at+Vector2(-dir*9,-21),at+Vector2(dir*47,43),at+Vector2(-dir*8,20)]),PAPER)
	_box(tag,ROSE,12)
	_label(Loc.t("n_"+showtime.speaker),tag,25,PAPER)
	_radio_lines(showtime.speech,Rect2(x+23,88,498,78))

func _radio_lines(txt: String,r: Rect2) -> void:
	var f: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else ThemeDB.fallback_font
	for px in range(28,14,-1):
		var h := f.get_multiline_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px).y
		if h<=r.size.y or px==15:
			draw_multiline_string(f,r.position+Vector2(0,(r.size.y-h)/2+f.get_ascent(px)),txt,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px,-1,INK)
			break

func _radio_keys() -> void:
	var i := 0
	for key in ["m_left","m_right","interact"]:
		var x: int = [905,948,1096][i]
		i += 1
		var path := Controls.icon(key)
		if path=="":
			_label(Controls.glyph(key),Rect2(x-21,624,42,40),18,PAPER)
			continue
		if not radio_icons.has(path): radio_icons[path] = load(path)
		var tex: Texture2D = radio_icons[path]
		var extent := tex.get_size()*minf(32.0/tex.get_height(),42.0/tex.get_width())
		draw_texture_rect(tex,Rect2(Vector2(x,644)-extent*0.5,extent),false)
	_label(Loc.t("bag_select"),Rect2(972,623,94,42),18,PAPER,true)
	_label(Loc.t("tch_ok"),Rect2(1122,623,94,42),18,PAPER,true)

func _broadcast_title() -> void:
	var intro: bool = showtime.opening
	var y := 432.0 if intro else 409.0
	_box(Rect2(165,y,950,188),AIR,22)
	_box(Rect2(171,y+6,938,176),TEAL,18,GOLD,3)
	for s in [-1,1]:
		for i in 7:
			var height := 13+48*absf(sin(i*1.68+showtime.clock*5))
			_box(Rect2(635+s*(337+i*16),y+90-height/2,10,height),GOLD,4)
	if intro:
		_pen(Loc.t("ar_title"),Rect2(330,y+18,620,92),54,PAPER)
		_label(Loc.t("ar_patio_rounds"),Rect2(349,y+103,582,57),26,GOLD)
		hits[0] = Rect2(0,0,1280,720)
		return
	_pen("%d / 9"%score,Rect2(330,y+8,620,90),70,LIME_OK if score>=6 else GOLD)
	var text := "ar_lose"
	if score>=6: text = "ar_patio_repeat" if G.stats.get("ar_prize",-1)==G.day_n else "ar_win"
	_label(Loc.t(text),Rect2(310,y+98,660,64),26,PAPER)
	button(0,Loc.t("ar_next"),Rect2(443,612,394,73))

func _note() -> void:
	_pen(Loc.t("ar_token"),Rect2(190,83,900,62),44,ROSE)
	var note: Array = Loc.t("ar_clue_lines")
	for i in note.size():
		var y := 208+65*i
		_rule(165,y+32,950)
		_pen(note[i],Rect2(241,y-31,798,60),43,INK)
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
