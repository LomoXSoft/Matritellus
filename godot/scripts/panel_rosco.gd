extends "res://scripts/muebles_papel.gd"
## The Justi's rosco at Radio Patio's microphone (chapter 20, rosco.gd), and the microphone's menu once it is there.
## Twenty-four letters: she says a village word, three meanings and «paso»; what is passed comes back when the lap is
## over; it ends when every letter is answered, right or wrong. No clock. The word stays in Manchego in every
## language (ro_q_<letter>: [word, right, wrong, wrong]). NEVER RUN: written before this session's turn with the game.
const ROSE := Color("a82546")
const TEAL := Color("164758")
const LETTERS := ["a","b","c","d","e","f","g","h","i","j","l","m","n","nn","o","p","q","r","s","t","u","v","y","z"]
const HAS := ["i","q","u","y"]                # no village word begins with these: «contiene la»
const MID := Vector2(388,400)
const RADIUS := 204.0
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
		_ask()
	move_to_front()
	show()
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
	G.archivo.release()

func tick(_dt: float) -> void:
	pass

func _ask() -> void:
	words = Loc.t("ro_q_"+LETTERS[at])
	choices = words.slice(1)
	choices.shuffle()
	correct = choices.find(words[1])
	answer = -1
	cursor = 0
	help = ""

## the next letter still to ask after this one; -1 when the lap is over
func _after(i: int) -> int:
	for j in range(i+1,LETTERS.size()):
		if state[j]==0: return j
	return -1

func _forward() -> void:
	if not x_said and at>=LETTERS.find("v") and lap==1:       # between the V and the Y there is no X
		x_said = true
		page = "x"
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
			cursor = 0
			return
		lap += 1
		next = _after(-1)
		at = next
		_ask()
		help = Loc.t("ro_vuelta")
		return
	at = next
	_ask()

func action(i: int) -> void:
	match page:
		"menu":
			close()
			q.menu(i)
			return
		"result":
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
			else:
				state[at] = 3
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
	draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.57))
	_sheet(Rect2(113,58,1054,604))
	if page in ["rosco","x"]: button(-1,"×",Rect2(1124,41,68,61))
	_box(Rect2(139,91,957,75),TEAL)
	_box(Rect2(145,97,245,63),ROSE)
	_label("RADIO PATIO",Rect2(155,99,225,59),29,PAPER)
	_pen(Loc.t("ro_title"),Rect2(408,99,475,58),36,PAPER)
	match page:
		"menu":
			var a: Array = Loc.t("ro_menu")
			_pen(a[0],Rect2(200,215,880,90),54,INK)
			for i in 3:
				button(i,a[1+i],Rect2(330,330+92*i,620,74),29)
		"result":
			_pen("%d / %d" % [score,LETTERS.size()],Rect2(300,220,680,150),116,TEAL,true)
			_label(Loc.t("ro_win" if paid else "ro_lose"),Rect2(170,410,940,90),30,INK)
			button(0,Loc.t("ar_next"),Rect2(410,548,460,72))
		"x":
			_wheel()
			var who := ["n_justi","n_wences","n_justi"]
			var said: Array = Loc.t("ro_x")
			for i in said.size():
				_label(Loc.t(who[i]),Rect2(640,222+104*i,470,30),21,ROSE,true)
				_para(said[i],Rect2(640,252+104*i,470,66),23,INK)
			button(0,Loc.t("ar_next"),Rect2(660,560,430,64))
		"rosco":
			_wheel()
			_label("%d ✓" % score,Rect2(902,95,178,65),26,GOLD)
			var head: String = Loc.t("ro_contiene" if LETTERS[at] in HAS else "ro_con")%_letter(at)
			_label(head,Rect2(640,186,470,40),27,ROSE)
			_pen(words[0],Rect2(640,224,470,86),54,INK)
			_rule(650,314,450)
			for i in choices.size():
				var r := Rect2(640,326+66*i,470,58)
				if answer<0: button(i,choices[i],r,23)
				else:
					_box(r,OLIVE if i==correct else (ROSE if i==answer else SAND))
					_label(choices[i],r.grow(-8),23,PAPER if i in [correct,answer] else INK)
			_label(help,Rect2(640,526,470,40),23,TEAL)
			if answer<0: button(choices.size(),Loc.t("ro_paso"),Rect2(760,572,230,58))
			else: button(0,Loc.t("ar_next"),Rect2(700,572,350,58))

## a line that may take two rows
func _para(words: String,r: Rect2,px: int,ink: Color) -> void:
	var f: Font = ThemeDB.fallback_font
	if Loc.lang=="ja" and Loc.cjk!=null: f = Loc.cjk
	while px>13 and f.get_multiline_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px).y>r.size.y: px -= 1
	draw_multiline_string(f,r.position+Vector2(0,f.get_ascent(px)),words,HORIZONTAL_ALIGNMENT_LEFT,r.size.x,px,-1,ink)

## the rosco itself: the letters in a ring, each in its colour
func _wheel() -> void:
	for i in LETTERS.size():
		var a := TAU*i/LETTERS.size()
		var p := MID+Vector2(sin(a),-cos(a))*RADIUS
		var c: Color = [TEAL,OLIVE,ROSE,SAND][state[i]]
		if i==at and page=="rosco": c = GOLD
		draw_circle(p,24,INK)
		draw_circle(p,21.5,c)
		_label(_letter(i),Rect2(p-Vector2(22,19),Vector2(44,38)),25,INK if c in [GOLD,SAND] else PAPER)
	_pen(str(score),Rect2(MID-Vector2(90,62),Vector2(180,124)),96,TEAL,true)
