extends "res://scripts/muebles_papel.gd"
## The two small screens of chapter 19 (coartadas.gd). «¿Qué le enseñas?»: the papers of your bag laid out, one to be
## picked. And Alberto's sheet with the Maruja's tracing over it: the last lines are rubbed until both hands match.
## Handled like the other paper panels (panel_archivo.gd): arrows or stick, accept, back, mouse and finger.
const Calco = preload("res://scripts/panel_archivo.gd")
const ROSE := Color("a82546")
const TEAL := Color("164758")
const COLS := 4
const ROWS := 2                                  # the lines to rub
const CELLS := 16
const NEED := 26                                 # of ROWS*CELLS
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var page := ""
var stop := ""
var cursor := 0
var hits := {}
var papers := []
var shaded := {}
var pencil := Vector2(640,520)
var held := false
var last_point := Vector2.INF
var ready_note := false
var phase_name := "coartadas"            # (game.gd routes input and tick by this phase: the 21 has its own)
var title_key := "co_show"
var done_key := ""                       # a small word over a paper already read...
var done_ids := []                      # ...and which those are
var cols := COLS
var no_back := false                     # it cannot be left half way: back is accept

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

func open(id: String,at := "") -> void:
	if not visible:
		before = G.phase
		was_hud = G.hud.play_ui.visible
		old_mouse = Input.mouse_mode
	G.phase = phase_name
	if is_instance_valid(G.diario.clipping): G.diario.clipping.hide()
	G.dragging = false
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	page = id
	stop = at
	cursor = 0
	hits.clear()
	papers = q.held()
	shaded.clear()
	held = false
	ready_note = false
	last_point = Vector2.INF
	pencil = Vector2(640,520)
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

func tick(dt: float) -> void:
	if page!="rub" or ready_note: return
	var dir := Input.get_vector("m_left","m_right","m_up","m_down")
	if dir.length_squared()>0.01:
		pencil = (pencil+dir*dt*610).clamp(Vector2(195,455),Vector2(1085,600))
		shade(pencil)
	elif not held:
		last_point = Vector2.INF

func _cell(x: int,y: int) -> Vector2:
	return Vector2(265+50*x,479+58*y)

func shade(p: Vector2) -> void:
	if ready_note: return
	if last_point==Vector2.INF: last_point = p
	var n := maxi(1,ceili(p.distance_to(last_point)/22))
	for i in n:
		var point := last_point.lerp(p,(i+1.0)/n)
		for y in ROWS:
			for x in CELLS:
				if point.distance_to(_cell(x,y))<74:
					shaded[y*CELLS+x] = true
	last_point = p
	pencil = p
	ready_note = shaded.size()>=NEED
	if ready_note:
		cursor = 0
	queue_redraw()

## the sheet as the 19 left it, to be looked at (chapter 21)
func rubbed_all() -> void:
	for i in ROWS*CELLS:
		shaded[i] = true
	ready_note = true
	cursor = 0
	queue_redraw()

func action(i: int) -> void:
	if page=="rub":
		if ready_note:
			close()
			q.rubbed()
		return
	if i>=papers.size():
		close()
		return
	var id: String = papers[i][0]
	close()
	q.shown(stop,id)

func _step(k: String) -> void:
	var n := papers.size()
	if page!="show" or n==0:
		return
	if cursor>=n:
		if k=="up":
			cursor = n-1
	else:
		match k:
			"left": cursor = posmod(cursor-1,n)
			"right": cursor = posmod(cursor+1,n)
			"up":
				if cursor>=cols: cursor -= cols
			"down": cursor = cursor+cols if cursor+cols<n else n
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		if no_back: action(cursor)
		else: close()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		held = false
		last_point = Vector2.INF
		if not e.pressed or (e is InputEventScreenTouch and e.canceled): return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		var point: Vector2 = board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				if cmd<0 and not no_back: close()
				else: action(maxi(cmd,0))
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
			_step(k)
			return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if hits.has(cursor): action(cursor)

func button(i: int,text: String,r: Rect2) -> void:
	hits[i] = r
	_box(r,GOLD if cursor==i else PAPER,10,INK,2)
	_label(text,r.grow(-8),25,INK)

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.57))
	_sheet(Rect2(113,58,1054,604))
	button(-1,"×",Rect2(1124,41,68,61))
	if page=="rub": _sheet_alberto()
	else: _papers()

## a name in two lines when it is long (a label is one line, and shrinks)
func _two(words: String) -> Array:
	if words.length()<=16 or not words.contains(" "):
		return [words]
	var best := -1
	var mid := words.length()/2.0
	for i in words.length():
		if words[i]==" " and (best<0 or absf(i-mid)<absf(best-mid)):
			best = i
	return [words.substr(0,best),words.substr(best+1)]

func _papers() -> void:
	_pen(Loc.t(title_key),Rect2(170,84,940,66),48,ROSE)
	var n := papers.size()
	var step := 964.0/cols                      # (four across as the 19 has them, 241 apart; five for the 21)
	var wide := step-12.0
	for i in n:
		var r := Rect2(163+step*(i%cols),176+186*floori(i/float(cols)),wide,170)
		hits[i] = r
		var was: bool = papers[i][0] in done_ids
		_box(r,GOLD if cursor==i else (SAND if was else PAPER),10,INK,2)
		var leaf := Rect2(r.position+Vector2((wide-63)/2.0,12),Vector2(63,78))
		_box(Rect2(leaf.position+Vector2(2,3),leaf.size),SHADE,3)
		_box(leaf,SAND,3,RULE,1)
		for j in 5:
			draw_line(leaf.position+Vector2(9,14+12*j),leaf.position+Vector2(54 if j<4 else 34,14+12*j),MUTED,2)
		var name: Array = _two(Loc.t(papers[i][1]))
		for j in name.size():
			_label(name[j],Rect2(r.position.x+8,r.position.y+(98 if name.size()==2 else 112)+31*j,r.size.x-16,30),21,MUTED if was else INK)
		if was and done_key!="":
			_box(Rect2(leaf.position.x-44,leaf.position.y+25,151,28),PAPER,6,TEAL,1)
			_label("✓ "+Loc.t(done_key),Rect2(leaf.position.x-40,leaf.position.y+27,143,24),17,TEAL)
	button(n,Loc.t("co_show_back"),Rect2(410,566,460,66))

## Alberto's sheet: his claim and its forty-one signatures, the tracing beside it, and under the signatures the lines
## somebody added afterwards, to be rubbed
func _sheet_alberto() -> void:
	_pen(Loc.t("co_recl_name"),Rect2(170,80,560,58),40,ROSE,false,true)
	for j in 3:
		draw_line(Vector2(176,162+22*j),Vector2(700 if j<2 else 470,162+22*j),MUTED,3)
	for i in 41:                                 # (the signatures: scrawls, each its own)
		var o := Vector2(182+71*(i%8),238+34*floori(i/8.0))
		var pts := PackedVector2Array()
		for j in 7:
			pts.append(o+Vector2(8*j,sin(i*2.3+j*1.9)*7+cos(i*0.7+j)*3))
		draw_polyline(pts,Color(0.13,0.16,0.33,0.78),2)
	# the tracing: the five lines as the pencil left them in the 16
	_box(Rect2(786,92,342,330),Color(0.93,0.9,0.82,0.92),4,SHADE,2)
	_label(Loc.t("ar_token"),Rect2(796,98,322,34),20,TEAL)
	for i in Calco.NOTE.size():
		var y := 150+52*i
		_pen(Loc.own(Calco.NOTE[i]),Rect2(800,y,314,46),26,INK)
		for k in 9:
			draw_line(Vector2(798,y+8+k*4),Vector2(1116,y+2+k*4),Color(0.18,0.14,0.12,0.07),3)
	_rule(165,432,950)
	var text := [Loc.own(Calco.NOTE[0])+". "+Loc.own(Calco.NOTE[1])+". "+Loc.own(Calco.NOTE[2])+".",
		Loc.own(Calco.NOTE[3])+". "+Loc.own(Calco.NOTE[4])+"."]
	for y in ROWS:
		_pen(text[y],Rect2(241,450+58*y,798,58),34,INK)
		for x in CELLS:
			if not ready_note and not shaded.has(y*CELLS+x):
				draw_rect(Rect2(_cell(x,y)-Vector2(25,29),Vector2(51,59)),PAPER)
	if ready_note:
		button(0,Loc.t("co_rub_done"),Rect2(373,578,534,54))
	else:
		_label(Loc.t("co_rub_hint"),Rect2(167,580,947,30),23,INK)
		_box(Rect2(208,622,864,10),SHADE)
		_box(Rect2(208,622,864.0*shaded.size()/NEED,10),TEAL)
		draw_line(pencil,pencil+Vector2(53,-53),INK,13)
		draw_line(pencil+Vector2(7,-7),pencil+Vector2(53,-53),GOLD,9)
