extends "res://scripts/muebles_papel.gd"
## The Justi's rosco at Radio Patio's microphone (chapter 20, rosco.gd), and the microphone's menu once it is there.
## Twenty-four letters: she says a village word, three meanings and «paso»; what is passed comes back when the lap is
## over; it ends when every letter is answered, right or wrong. No clock. The word stays in Manchego in every
## language (ro_q_<letter>: [word, right, wrong, wrong]).
const ROSE := Color("a82546")
const TEAL := Color("164758")
const Cards = preload("res://scripts/fichas_rosco.gd")
const LETTERS := Cards.LETTERS
const AIR := Color("193043")
const OK := Color("96efb8")
const PEACH := Color("ffac98")
const Broadcast = preload("res://scripts/directo_rosco.gd")
var live
var icons := {}
var q
var G
var before := ""
var old_mouse := 0
var was_hud := false
var page := ""
var cursor := 0
var hits := {}
var state := []                  # per letter: 0 to ask, 1 right, 2 wrong, 3 passed
var at := 0                      # the letter being asked
var score := 0
var card := ""
var prompt := ""
var example := ""
var words := []
var choices := []
var correct := 0
var answer := -1
var help := ""
var lap := 1
var x_said := false
var paid := false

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
	G.phase = "rosco"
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
	help = ""
	hits.clear()
	if id=="rosco":
		state.clear()
		state.resize(LETTERS.size())
		state.fill(0)
		at = 0
		score = 0
		lap = 1
		x_said = false
		paid = false
		Cards.prepare(G.stats,q.stage()=="radio")
		live = Broadcast.new()
		G.archivo.scene.add_child(live)
		live.setup(self)
		_ask()
	move_to_front()
	show()
	queue_redraw()

func close() -> void:
	if not visible: return
	if is_instance_valid(live):
		live.stop()
		live = null
	G.phase = before
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.2
	Input.mouse_mode = old_mouse
	hide()
	Touch.refresh_activity()
	hits.clear()

func cancel() -> void:
	close()
	G.archivo.release()
	# Keep the draw even when leaving the studio halfway through a game.
	if page in ["rosco","x"]: G._save(G.save_si)

func tick(dt: float) -> void:
	if is_instance_valid(live):
		live.tick(dt)
		queue_redraw()

func left() -> int:
	return state.count(0)+state.count(3)

func _ask() -> void:
	var pile: Dictionary = G.stats.ro_fichas[LETTERS[at]]
	card = pile.stack[0]
	words = Loc.t(card)
	prompt = Loc.t("ro_con" if Cards.starts(words[0],LETTERS[at]) else "ro_contiene")%_letter(at)
	match card:
		"ro_q_m_2": example = Loc.t("ro_ej_medias")
		"ro_q_h_3": example = Loc.t("ro_ej_rancho")
		_: example = ""
	choices.clear()
	for index in pile.order: choices.append(words[int(index)])
	correct = pile.order.find("1")
	answer = -1
	cursor = 0
	help = ""
	live.question()

## the next letter still to ask after this one; -1 when the lap is over
func _after(i: int) -> int:
	for j in range(i+1,LETTERS.size()):
		if state[j]==0: return j
	return -1

func _forward() -> void:
	if not x_said and at>=LETTERS.find("v") and lap==1:       # between the V and the Y there is no X
		x_said = true
		page = "x"
		live.missing_x()
		cursor = 0
		return
	var next := _after(at)
	if next<0:
		var left := false
		for j in state.size():
			if state[j]==3:
				state[j] = 0
				left = true
		if not left:
			paid = q.prize(score)
			page = "result"
			live.finish()
			cursor = 0
			return
		lap += 1
		next = _after(-1)
		at = next
		_ask()
		help = Loc.t("ro_vuelta") if lap==2 else Loc.t("ro_tv_again")
		return
	at = next
	_ask()

func action(i: int) -> void:
	if not visible or i<0: return
	if page=="rosco" and (live.opening or live.quiet>0):
		live.skip()
		hits.clear()
		queue_redraw()
		return
	match page:
		"menu":
			close()
			q.menu(i)
			return
		"result":
			Cards.advance(G.stats)
			close()
			q.finished()
			return
		"x":
			page = "rosco"
			_forward()
		"rosco":
			if answer>=0:
				_forward()
			elif i<choices.size():
				answer = i
				state[at] = 1 if i==correct else 2
				if i==correct: score += 1
				cursor = 0
				help = Loc.t("ro_bien") if i==correct else Loc.t("ro_mal")%choices[correct]
				live.answered()
			else:
				state[at] = 3
				live.pass_letter()
				_forward()
	hits.clear()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		if page=="result": action(0)
		elif page=="menu": action(2)
		else: cancel()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		if not e.pressed or (e is InputEventScreenTouch and e.canceled): return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				if cmd<0: cancel()
				else: action(cmd)
				return
		return
	for k in ["left","right","up","down"]:
		if e.is_action_pressed("m_"+k):
			var count := hits.size()-int(hits.has(-1))
			if count<2: return
			cursor = posmod(cursor+(-1 if k in ["left","up"] else 1),count)
			queue_redraw()
			return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if hits.has(cursor): action(cursor)

func button(i: int,text: String,r: Rect2,px := 25) -> void:
	hits[i] = r
	_box(r,GOLD if cursor==i else PAPER,10,INK,2)
	_label(text,r.grow(-8),px,INK)

func _letter(i: int) -> String:
	return "Ñ" if LETTERS[i]=="nn" else String(LETTERS[i]).to_upper()

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	if page=="menu":
		var a: Array = Loc.t("ro_menu")
		_tray(Rect2(58,461,1164,214))
		_pen(a[0],Rect2(131,474,1018,81),48,PAPER)
		for i in 3: button(i,a[1+i],Rect2(78+378*i,566,365,85),27)
		return
	_box(Rect2(29,23,176,49),ROSE,14,PAPER,2)
	draw_circle(Vector2(51,47),7.8+1.4*sin(live.clock*5),PAPER,true,-1,true)
	_label(Loc.t("ar_patio_live"),Rect2(64,24,133,45),21,PAPER)
	if page!="result": button(-1,"×",Rect2(1184,22,63,60))
	if live.opening:
		hits[0] = Rect2(0,0,1280,720)
		if live.clock>live.title_at:
			_tray(Rect2(213,496,854,170))
			_pen(Loc.t("ro_title"),Rect2(263,500,754,97),58,PAPER)
			_label(Loc.t("ro_tv_intro"),Rect2(259,593,762,56),26,GOLD)
		return
	if live.quiet<=0 and not live.on_air(): _tally()
	if page=="result":
		_result()
		return
	if page=="x":
		_banter("X","")
		return
	if live.quiet>0:
		_tray(Rect2(269,521,742,119))
		_pen(prompt+"…",Rect2(304,537,672,82),46,PAPER)
		hits[0] = Rect2(0,0,1280,720)
		return
	if live.on_air():
		_banter(words[0],help)
		return
	_tray(Rect2(32,479,1216,223))
	_box(Rect2(50,495,209,59),ROSE,12)
	_label(prompt,Rect2(60,498,189,52),26,PAPER)
	if example=="":
		_pen(words[0],Rect2(274,483,706,73),47,PAPER)
	else:
		_pen(words[0],Rect2(274,480,706,48),37,PAPER)
		_label(example,Rect2(274,528,706,32),21,GOLD)
	_box(Rect2(1002,495,224,59),AIR,13)
	_label(Loc.t("ro_tv_count")[3]+" "+str(lap),Rect2(1011,497,206,55),24,GOLD)
	for i in 3: _choice(i,Rect2(51+i*395,566,386,77))
	if answer<0:
		if help!="": _label(help,Rect2(59,647,820,44),23,GOLD,true)
		elif not Touch.on: _controls()
		button(3,Loc.t("ro_paso"),Rect2(934,647,294,49),24)
	else:
		_label(help,Rect2(60,647,839,45),24,OK if answer==correct else PEACH,true)
		button(0,Loc.t("ar_next"),Rect2(934,647,294,49),24)

func _tray(r: Rect2) -> void:
	_box(r,AIR,23)
	_box(r.grow(-6),TEAL,18,Color("619697"),2)

func _tally() -> void:
	var labels: Array = Loc.t("ro_tv_count")
	_box(Rect2(27,82,465,57),AIR,14)
	for i in 3:
		var x := 38+151*i
		_label(str([score,state.count(2),left()][i]),Rect2(x,84,47,51),31,[OK,PEACH,GOLD][i])
		_label(labels[i],Rect2(x+48,84,100,51),18,PAPER,true)

func _choice(i: int,r: Rect2) -> void:
	var selected := answer<0 and cursor==i and not Touch.on
	var fill := GOLD if selected else PAPER
	var ink := AIR
	var badge := "ABC"[i]
	if answer<0:
		hits[i] = r
	elif i==correct:
		fill = Color("14725b")
		ink = PAPER
		badge = "✓"
		r = r.grow(3*maxf(0,1.0-live.verdict*3))
	elif i==answer:
		fill = ROSE
		ink = PAPER
		badge = "×"
		r.position.x += sin(58*live.verdict)*maxf(0,1.0-live.verdict*3)*6
	else:
		fill = Color("b9cec9")
		ink = Color("415561")
	_box(r,fill,13,OK if answer>=0 and i==correct else AIR,3)
	var centre := r.position+Vector2(34,38)
	draw_circle(centre,20,ink,true,-1,true)
	_label(badge,Rect2(centre-Vector2(20,23),Vector2(40,44)),24,fill)
	_lines(choices[i],Rect2(r.position+Vector2(65,4),Vector2(305,68)),24,ink)

func _controls() -> void:
	var x := 63
	for pair in [["m_left",""],["m_right","bag_select"],["interact","tch_ok"]]:
		var path := Controls.icon(pair[0])
		if path!="":
			if not icons.has(path): icons[path] = load(path)
			var tex: Texture2D = icons[path]
			var extent := tex.get_size()*minf(29.0/tex.get_height(),42.0/tex.get_width())
			draw_texture_rect(tex,Rect2(Vector2(x+18,670)-extent*0.5,extent),false)
		else: _label(Controls.glyph(pair[0]),Rect2(x,651,36,37),18,PAPER)
		x += 43
		if pair[1]!="":
			_label(Loc.t(pair[1]),Rect2(x,650,118,41),19,PAPER,true)
			x += 132

func _banter(title: String,feedback: String) -> void:
	_tray(Rect2(72,473,1136,215))
	_box(Rect2(96,449,244,56),ROSE,13)
	_label(Loc.t("n_"+live.speaker),Rect2(104,450,228,53),28,PAPER)
	_lines(live.speech,Rect2(106,507,1073,92),32,PAPER)
	if page=="x":
		_pen(title,Rect2(110,599,85,69),41,GOLD)
	else:
		_pen(title,Rect2(100,610,246,59),30,GOLD)
		_label(feedback,Rect2(367,607,521,62),24,OK if answer==correct else PEACH,true)
	button(0,Loc.t("ar_next"),Rect2(908,607,270,63))

func _result() -> void:
	var won: bool = score>=q.NEED
	var text := "ro_lose"
	if won: text = "ro_win" if paid else "ar_patio_repeat"
	_tray(Rect2(76,483,1128,211))
	_pen("%d / %d"%[score,LETTERS.size()],Rect2(96,513,270,96),62,OK if won else GOLD)
	if live.speech!="":
		_box(Rect2(374,462,232,54),ROSE,11)
		_label(Loc.t("n_"+live.speaker),Rect2(382,464,216,49),25,PAPER)
		_lines(live.speech,Rect2(380,522,790,82),29,PAPER)
	else:
		_pen(Loc.t("ro_title"),Rect2(394,500,720,105),51,PAPER)
	_label(Loc.t(text),Rect2(117,615,767,58),25,GOLD,true)
	button(0,Loc.t("ar_next"),Rect2(911,613,261,64))

func _lines(text: String,r: Rect2,px: int,ink: Color) -> void:
	var f: Font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else ThemeDB.fallback_font
	var h := f.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px).y
	while px>14 and h>r.size.y:
		px -= 1
		h = f.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px).y
	draw_multiline_string(f,r.position+Vector2(0,(r.size.y-h)/2+f.get_ascent(px)),text,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px,-1,ink)
